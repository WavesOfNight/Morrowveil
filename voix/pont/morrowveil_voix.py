#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
Morrowveil Voix : pont entre le serveur de jeu et le serveur Mumble.

  Jeu (mod-ale)                 ce pont                               Mumble
  positions.tsv  ──────────▶  regroupe les joueurs proches  ──────▶  déplace chacun dans
  codes.tsv                   (même carte, < DIST_ENTREE)            son salon « Proximité NN »
  statut.tsv     ◀──────────  état de chaque joueur
                              passerelle TCP (port 64740)  ◀──────▶  application Morrowveil Voix
                              position en continu (son 3D)           (MumbleLink sur le PC du joueur)

Le pont se connecte à Mumble en SuperUser (contrôle seulement : il ne parle pas, n'écoute
pas). Il ne dépend que de la bibliothèque standard de Python (3.8 ou plus).

Variables d'environnement : voir la classe Config.
"""
import asyncio
import json
import logging
import math
import os
import ssl
import struct
import time
import unicodedata

VERSION = "1.0.1"
log = logging.getLogger("pont")


# =============================================================================
#  Configuration
# =============================================================================
class Config:
    def __init__(self, env=None):
        e = os.environ if env is None else env
        g = lambda k, d: e.get(k, d)
        self.dir = g("MV_DIR", "/echange")                 # dossier partagé avec le serveur de jeu
        self.data = g("MV_DATA", "/data")                  # liaisons Mumble <-> comptes
        self.mumble_hote = g("MUMBLE_HOST", "morrowveil-mumble")
        self.mumble_port = int(g("MUMBLE_PORT", "64738"))
        self.su_mdp = g("MUMBLE_SU_PASSWORD", "")
        self.port_passerelle = int(g("MV_PORT_PASSERELLE", "64740"))
        self.dist_entree = float(g("MV_DIST_ENTREE", "40"))     # yards : on entend quelqu'un à moins de 40 m
        self.dist_sortie = float(g("MV_DIST_SORTIE", "55"))     # yards : on le perd au-delà de 55 (hystérésis)
        self.separer_factions = g("MV_SEPARER_FACTIONS", "0") == "1"
        self.separer_morts = g("MV_SEPARER_MORTS", "0") == "1"
        self.canal_accueil = g("MV_CANAL_ACCUEIL", "Accueil")
        self.canal_prox = g("MV_CANAL_PROX", "Proximité")
        self.canaux_max = int(g("MV_CANAUX_MAX", "60"))
        self.periode = float(g("MV_PERIODE", "0.25"))
        self.perime = float(g("MV_POSITIONS_PERIMEES", "6"))   # s sans export = serveur de jeu arrêté


# =============================================================================
#  Protobuf minimal (proto2, champs scalaires et chaînes) et types de messages Mumble
# =============================================================================
MSG_VERSION, MSG_UDPTUNNEL, MSG_AUTH, MSG_PING, MSG_REJECT, MSG_SERVERSYNC = 0, 1, 2, 3, 4, 5
MSG_CHANREMOVE, MSG_CHANSTATE, MSG_USERREMOVE, MSG_USERSTATE = 6, 7, 8, 9
MSG_TEXT, MSG_PERMDENIED, MSG_ACL = 11, 12, 13

PERM_ENTER, PERM_MAKECHANNEL, PERM_LINKCHANNEL, PERM_MAKETEMP, PERM_LISTEN = 0x4, 0x40, 0x80, 0x400, 0x800
REFUS_PROX = PERM_ENTER | PERM_LISTEN | PERM_MAKECHANNEL | PERM_MAKETEMP | PERM_LINKCHANNEL


def _varint(n):
    n &= 0xFFFFFFFFFFFFFFFF
    out = bytearray()
    while True:
        b = n & 0x7F
        n >>= 7
        if n:
            out.append(b | 0x80)
        else:
            out.append(b)
            return bytes(out)


def _lire_varint(data, i):
    n, dec = 0, 0
    while True:
        if i >= len(data):
            raise ValueError("varint tronqué")
        b = data[i]
        i += 1
        n |= (b & 0x7F) << dec
        if not b & 0x80:
            return n, i
        dec += 7
        if dec > 63:
            raise ValueError("varint trop long")


def pb_encode(champs):
    out = bytearray()
    for num, val in champs:
        if val is None:
            continue
        if isinstance(val, (bool, int)):
            out += _varint(num << 3) + _varint(int(val))
        elif isinstance(val, float):
            out += _varint(num << 3 | 5) + struct.pack("<f", val)
        else:
            if isinstance(val, str):
                val = val.encode("utf-8")
            out += _varint(num << 3 | 2) + _varint(len(val)) + bytes(val)
    return bytes(out)


def pb_decode(data):
    champs, i = {}, 0
    while i < len(data):
        cle, i = _lire_varint(data, i)
        num, typ = cle >> 3, cle & 7
        if typ == 0:
            val, i = _lire_varint(data, i)
        elif typ == 1:
            val, i = data[i:i + 8], i + 8
        elif typ == 2:
            ln, i = _lire_varint(data, i)
            val, i = data[i:i + ln], i + ln
        elif typ == 5:
            val, i = data[i:i + 4], i + 4
        else:
            raise ValueError("type protobuf %d" % typ)
        champs.setdefault(num, []).append(val)
    return champs


def un(champs, num, defaut=None):
    v = champs.get(num)
    return v[-1] if v else defaut


def texte(champs, num, defaut=""):
    v = un(champs, num)
    return v.decode("utf-8", "replace") if isinstance(v, (bytes, bytearray)) else defaut


# =============================================================================
#  Outils
# =============================================================================
_LIGATURES = str.maketrans({"æ": "ae", "Æ": "ae", "œ": "oe", "Œ": "oe", "ø": "o", "Ø": "o", "ð": "d", "þ": "th"})


def plier(nom):
    """Nom sans accents ni majuscules : « Élise » et « elise » se correspondent."""
    s = unicodedata.normalize("NFKD", (nom or "").strip().translate(_LIGATURES))
    return "".join(c for c in s if not unicodedata.combining(c)).casefold()


def ecrire_atomique(chemin, contenu):
    tmp = chemin + ".tmp"
    with open(tmp, "w", encoding="utf-8", newline="\n") as f:
        f.write(contenu)
    os.replace(tmp, chemin)


def sans_tab(s):
    return str(s).replace("\t", " ").replace("\n", " ").replace("\r", " ")


class Joueur:
    __slots__ = ("guid", "acc", "nom", "map", "inst", "zone", "x", "y", "z", "o", "team", "mort", "voix")

    def cle(self, cfg):
        return (self.map, self.inst, self.team if cfg.separer_factions else 0, self.mort if cfg.separer_morts else 0)

    def contexte(self, cfg):
        a, b, c, d = self.cle(cfg)
        return "Morrowveil:%d:%d:%d:%d" % (a, b, c, d)


def distance(a, b):
    return math.sqrt((a.x - b.x) ** 2 + (a.y - b.y) ** 2 + (a.z - b.z) ** 2)


def parse_positions(texte_fichier):
    seq, joueurs = 0, {}
    for ligne in texte_fichier.splitlines():
        if ligne.startswith("# morrowveil-voix"):
            p = ligne.split()
            if len(p) >= 4 and p[3].isdigit():
                seq = int(p[3])
            continue
        c = ligne.split("\t")
        if c[0] != "P" or len(c) < 14:
            continue
        try:
            j = Joueur()
            j.guid, j.acc, j.nom = int(c[1]), int(c[2]), c[3]
            j.map, j.inst, j.zone = int(c[4]), int(c[5]), int(c[6])
            j.x, j.y, j.z, j.o = float(c[7]), float(c[8]), float(c[9]), float(c[10])
            j.team, j.mort, j.voix = int(c[11]), int(c[12]), int(c[13])
        except ValueError:
            continue
        joueurs[j.guid] = j
    return seq, joueurs


def parse_codes(texte_fichier):
    comptes = {}
    for ligne in texte_fichier.splitlines():
        c = ligne.split("\t")
        if c[0] != "C" or len(c) < 5:
            continue
        try:
            comptes[int(c[1])] = (c[2].strip().upper(), int(c[3]), int(c[4]))
        except ValueError:
            continue
    return comptes


def parse_config(texte_fichier):
    cfg = {}
    for ligne in texte_fichier.splitlines():
        ligne = ligne.strip()
        if not ligne or ligne.startswith("#") or "=" not in ligne:
            continue
        k, v = ligne.split("=", 1)
        cfg[k.strip()] = v.strip()
    return cfg


# =============================================================================
#  Regroupement par proximité
# =============================================================================
def composantes(lies, canal_de, pool, cfg):
    """lies : {session: Joueur}. Deux joueurs sont reliés s'ils sont sur la même carte/instance
    à moins de dist_entree, ou déjà dans le même salon de proximité à moins de dist_sortie.
    Renvoie la liste des groupes (listes de sessions), reliés de proche en proche."""
    items = sorted(lies.items())
    parent = list(range(len(items)))

    def racine(i):
        while parent[i] != i:
            parent[i] = parent[parent[i]]
            i = parent[i]
        return i

    for a in range(len(items)):
        sa, ja = items[a]
        for b in range(a + 1, len(items)):
            sb, jb = items[b]
            if ja.cle(cfg) != jb.cle(cfg):
                continue
            d = distance(ja, jb)
            ca, cb = canal_de.get(sa), canal_de.get(sb)
            if d <= cfg.dist_entree or (ca == cb and ca in pool and d <= cfg.dist_sortie):
                parent[racine(a)] = racine(b)
    groupes = {}
    for i, (s, _) in enumerate(items):
        groupes.setdefault(racine(i), []).append(s)
    return sorted(groupes.values(), key=lambda g: (-len(g), min(g)))


def assigner(groupes, canal_de, ordre_pool):
    """Un salon par groupe. 1er passage : chaque groupe garde le salon où se trouve déjà la
    majorité de ses membres (pas de va-et-vient). 2e passage : les autres prennent un salon
    libre où n'attend aucun autre joueur ; s'il n'y en a pas, ils restent où ils sont le temps
    qu'un salon soit créé. Renvoie ({session: salon}, nombre de salons manquants)."""
    pool = set(ordre_pool)
    pris, res, sans, manquants = set(), {}, [], 0
    for g in groupes:
        votes = {}
        for s in g:
            c = canal_de.get(s)
            if c in pool and c not in pris:
                votes[c] = votes.get(c, 0) + 1
        if not votes:
            sans.append(g)
            continue
        salon = max(votes, key=lambda c: (votes[c], -ordre_pool.index(c)))
        pris.add(salon)
        for s in g:
            res[s] = salon
    for g in sans:
        occupes = {canal_de.get(s) for h in sans if h is not g for s in h if s not in res}
        libres = [c for c in ordre_pool if c not in pris and c not in occupes]
        if not libres:
            manquants += 1
            continue
        pris.add(libres[0])
        for s in g:
            res[s] = libres[0]
    return res, manquants


# =============================================================================
#  Client de contrôle Mumble
# =============================================================================
class Mumble:
    def __init__(self, cfg):
        self.cfg = cfg
        self.w = None
        self.reinit()

    def reinit(self):
        self.connecte = False
        self.session = None
        self.canaux = {0: {"nom": "Root", "parent": None}}
        self.users = {}
        self.acl_envoyee = False
        self.creations = {}         # nom -> heure de la demande
        self.derniere_creation = 0.0
        self.deplacements = {}      # session -> (salon, heure)
        self.messages = {}          # session -> texte déjà envoyé
        self.refus_log = 0.0

    # --- transport ---
    def envoyer(self, typ, corps=b""):
        if self.w is None or self.w.is_closing():
            return
        self.w.write(struct.pack(">HI", typ, len(corps)) + corps)

    async def boucle(self):
        while True:
            try:
                await self._session()
            except asyncio.CancelledError:
                raise
            except Exception as e:  # coupure, refus, serveur absent : on réessaie
                if self.connecte:
                    log.warning("Mumble : connexion perdue (%s)", e)
                else:
                    log.warning("Mumble : connexion impossible à %s:%d (%s)", self.cfg.mumble_hote, self.cfg.mumble_port, e)
            finally:
                if self.w is not None:
                    try:
                        self.w.close()
                    except Exception:
                        pass
                self.w = None
                self.reinit()
            await asyncio.sleep(5)

    async def _session(self):
        ctx = ssl.create_default_context()
        ctx.check_hostname = False
        ctx.verify_mode = ssl.CERT_NONE
        r, self.w = await asyncio.wait_for(
            asyncio.open_connection(self.cfg.mumble_hote, self.cfg.mumble_port, ssl=ctx), 15)
        self.envoyer(MSG_VERSION, pb_encode([
            (1, (1 << 16) | (5 << 8)), (5, (1 << 48) | (5 << 32)),
            (2, "Morrowveil Voix " + VERSION), (3, "Linux"), (4, "pont")]))
        self.envoyer(MSG_AUTH, pb_encode([(1, "SuperUser"), (2, self.cfg.su_mdp), (5, True), (6, 1)]))
        pings = asyncio.ensure_future(self._pings())
        try:
            while True:
                tete = await r.readexactly(6)
                typ, ln = struct.unpack(">HI", tete)
                if ln > 8 * 1024 * 1024:
                    raise ValueError("message de %d octets" % ln)
                corps = await r.readexactly(ln)
                if typ != MSG_UDPTUNNEL:
                    self.recevoir(typ, corps)
        finally:
            pings.cancel()

    async def _pings(self):
        while True:
            await asyncio.sleep(10)
            self.envoyer(MSG_PING, pb_encode([(1, int(time.time() * 1000))]))
            if self.w is not None:
                await self.w.drain()

    # --- réception ---
    def recevoir(self, typ, corps):
        ch = pb_decode(corps)
        if typ == MSG_SERVERSYNC:
            self.session = un(ch, 1)
            self.connecte = True
            log.info("Mumble : connecté en SuperUser (session %s), %d salons, %d utilisateurs.",
                     self.session, len(self.canaux), len(self.users))
            self.envoyer(MSG_USERSTATE, pb_encode([(1, self.session), (14,
                "Pont Morrowveil : place chaque joueur près de ceux qu'il croise en jeu.")]))
            self.preparer_salons()
        elif typ == MSG_CHANSTATE:
            cid = un(ch, 1, 0)
            c = self.canaux.setdefault(cid, {"nom": "", "parent": None})
            if 2 in ch:
                c["parent"] = un(ch, 2)
            if 3 in ch:
                c["nom"] = texte(ch, 3)
                self.creations.pop(c["nom"], None)
            if self.connecte:
                self.preparer_salons()
        elif typ == MSG_CHANREMOVE:
            self.canaux.pop(un(ch, 1), None)
        elif typ == MSG_USERSTATE:
            s = un(ch, 1)
            if s is None:
                return
            u = self.users.get(s)
            if u is None:
                u = self.users[s] = {"nom": "", "canal": 0, "hash": "", "uid": -1}
            if 3 in ch:
                u["nom"] = texte(ch, 3)
            if 5 in ch:
                u["canal"] = un(ch, 5)
            if 15 in ch:
                u["hash"] = texte(ch, 15)
            if 4 in ch:
                u["uid"] = un(ch, 4)
        elif typ == MSG_USERREMOVE:
            s = un(ch, 1)
            self.users.pop(s, None)
            self.deplacements.pop(s, None)
            self.messages.pop(s, None)
        elif typ == MSG_REJECT:
            raise ConnectionError("refusé par Mumble : %s (type %s). Vérifie MUMBLE_SU_PASSWORD."
                                  % (texte(ch, 2), un(ch, 1)))
        elif typ == MSG_PERMDENIED:
            if time.time() - self.refus_log > 30:
                self.refus_log = time.time()
                log.warning("Mumble : action refusée (%s, permission %s, salon %s).",
                            texte(ch, 4) or "permission", un(ch, 1), un(ch, 2))

    # --- salons ---
    def enfant(self, parent, nom):
        for cid, c in self.canaux.items():
            if c["parent"] == parent and c["nom"] == nom and cid != parent:
                return cid
        return None

    def creer(self, parent, nom, description=""):
        maintenant = time.time()
        if maintenant - self.creations.get(nom, 0) < 15 or maintenant - self.derniere_creation < 1.2:
            return False
        if len(self.canaux) >= 900:
            return False
        self.creations[nom] = self.derniere_creation = maintenant
        self.envoyer(MSG_CHANSTATE, pb_encode([(2, parent), (3, nom), (5, description or None)]))
        log.info("Mumble : création du salon « %s ».", nom)
        return True

    def preparer_salons(self):
        accueil = self.enfant(0, self.cfg.canal_accueil)
        prox = self.enfant(0, self.cfg.canal_prox)
        if accueil is None:
            self.creer(0, self.cfg.canal_accueil,
                       "Hors jeu : parle librement ici. Une fois en jeu (voix activée), le serveur te place "
                       "automatiquement avec les joueurs proches de ton personnage.")
        if prox is None:
            self.creer(0, self.cfg.canal_prox,
                       "Salons gérés par le serveur : chacun y entend les joueurs proches de son personnage. "
                       "On ne peut ni y entrer ni les écouter soi-même.")
        elif not self.acl_envoyee:
            regle = pb_encode([(1, True), (2, True), (3, False), (5, "all"), (6, 0), (7, REFUS_PROX)])
            self.envoyer(MSG_ACL, pb_encode([(1, prox), (2, True), (4, regle)]))
            self.acl_envoyee = True
            log.info("Mumble : salon « %s » verrouillé (entrée et écoute réservées au pont).", self.cfg.canal_prox)

    def salons_pool(self, prox):
        pref = self.cfg.canal_prox + " "
        pool = [(c["nom"], cid) for cid, c in self.canaux.items()
                if c["parent"] == prox and c["nom"].startswith(pref)]
        return [cid for _, cid in sorted(pool)]

    def creer_pool(self, prox, combien):
        pref = self.cfg.canal_prox + " "
        pris = {c["nom"] for c in self.canaux.values() if c["parent"] == prox}
        pris |= set(self.creations)
        n = 1
        while combien > 0 and n <= self.cfg.canaux_max:
            nom = "%s%02d" % (pref, n)
            if nom not in pris:
                if not self.creer(prox, nom):
                    return
                combien -= 1
            n += 1

    # --- actions ---
    def deplacer(self, session, salon):
        u = self.users.get(session)
        if u is None or u["canal"] == salon:
            return
        derniere = self.deplacements.get(session)
        if derniere and derniere[0] == salon and time.time() - derniere[1] < 2.5:
            return
        self.deplacements[session] = (salon, time.time())
        self.envoyer(MSG_USERSTATE, pb_encode([(1, session), (5, salon)]))

    def message(self, session, txt):
        if self.messages.get(session) == txt:
            return
        self.messages[session] = txt
        self.envoyer(MSG_TEXT, pb_encode([(2, session), (5, txt)]))


# =============================================================================
#  Le pont
# =============================================================================
class Pont:
    def __init__(self, cfg):
        self.cfg = cfg
        self.mumble = Mumble(cfg)
        self.seq = 0
        self.joueurs = {}            # guid -> Joueur (voix activée, en ligne)
        self.par_compte = {}         # acc -> Joueur
        self.par_nom = {}            # nom casefold -> guid
        self.par_pli = {}            # nom plié -> [guid]
        self.comptes = {}            # acc -> (code, rv, actif)
        self.par_code = {}           # code -> acc
        self.conf = {}               # config.txt
        self.mtimes = {}
        self.positions_perimees = True
        self.liaisons = {}
        self.etats = {}              # guid -> (etat, salon, d3, proches)
        self.clients = set()
        self.dernier_statut = 0.0
        self.charger_liaisons()

    # --- fichiers ---
    def chemin(self, nom):
        return os.path.join(self.cfg.dir, nom)

    def lire_si_change(self, nom):
        try:
            st = os.stat(self.chemin(nom))
        except OSError:
            return None, None
        if self.mtimes.get(nom) == (st.st_mtime_ns, st.st_size):
            return None, st
        try:
            with open(self.chemin(nom), encoding="utf-8", errors="replace") as f:
                contenu = f.read()
        except OSError:
            return None, st
        self.mtimes[nom] = (st.st_mtime_ns, st.st_size)
        return contenu, st

    def lire_fichiers(self):
        contenu, st = self.lire_si_change("config.txt")
        if contenu is not None:
            self.conf = parse_config(contenu)
        contenu, _ = self.lire_si_change("codes.tsv")
        if contenu is not None:
            self.comptes = parse_codes(contenu)
            self.par_code = {v[0]: acc for acc, v in self.comptes.items()}
        contenu, st = self.lire_si_change("positions.tsv")
        if contenu is not None:
            self.seq, joueurs = parse_positions(contenu)
            self.joueurs = {g: j for g, j in joueurs.items() if j.voix}
            self.par_compte = {j.acc: j for j in joueurs.values()}
            self.par_nom, self.par_pli = {}, {}
            for j in self.joueurs.values():
                self.par_nom[j.nom.casefold()] = j.guid
                self.par_pli.setdefault(plier(j.nom), []).append(j.guid)
        perime = st is None or time.time() - st.st_mtime > self.cfg.perime
        if perime != self.positions_perimees:
            self.positions_perimees = perime
            log.info("Serveur de jeu : %s.", "plus d'export de positions (arrêté ou voix coupée)" if perime
                     else "export des positions reçu")
        if perime:
            self.joueurs, self.par_compte, self.par_nom, self.par_pli = {}, {}, {}, {}

    def charger_liaisons(self):
        try:
            with open(os.path.join(self.cfg.data, "liaisons.json"), encoding="utf-8") as f:
                self.liaisons = json.load(f)
        except (OSError, ValueError):
            self.liaisons = {}

    def sauver_liaisons(self):
        try:
            os.makedirs(self.cfg.data, exist_ok=True)
            ecrire_atomique(os.path.join(self.cfg.data, "liaisons.json"), json.dumps(self.liaisons, indent=1))
        except OSError as e:
            log.warning("liaisons.json : écriture impossible (%s)", e)

    # --- correspondance Mumble <-> personnage ---
    def trouver_joueur(self, nom_mumble):
        g = self.par_nom.get((nom_mumble or "").strip().casefold())
        if g is None:
            lst = self.par_pli.get(plier(nom_mumble))
            g = lst[0] if lst and len(lst) == 1 else None
        return self.joueurs.get(g) if g is not None else None

    def verifier_liaison(self, j, u):
        """Premier ordinateur Mumble vu pour ce compte = le bon (empreinte de certificat).
        Un autre ordinateur avec le même nom est refusé jusqu'à « .voix reset » en jeu."""
        compte = self.comptes.get(j.acc)
        if not compte:
            return False
        cle, rv = str(j.acc), compte[1]
        li = self.liaisons.get(cle)
        if li is None or li.get("rv") != rv:
            if not u["hash"]:
                return True
            self.liaisons[cle] = {"rv": rv, "hash": u["hash"], "nom": j.nom, "depuis": int(time.time())}
            self.sauver_liaisons()
            log.info("Compte %s : Mumble de %s lié (certificat %s…).", cle, j.nom, u["hash"][:10])
            return True
        return li.get("hash") == u["hash"]

    # --- placement ---
    def placer(self):
        m = self.mumble
        m.preparer_salons()     # crée ce qui manque (une création par seconde au plus : limite de Mumble)
        accueil = m.enfant(0, self.cfg.canal_accueil)
        prox = m.enfant(0, self.cfg.canal_prox)
        lies, conflits, deja = {}, set(), set()
        for s, u in sorted(m.users.items()):
            if s == m.session or u["uid"] == 0:
                continue
            j = self.trouver_joueur(u["nom"])
            if j is None or j.guid in deja or not self.comptes.get(j.acc) or not self.comptes[j.acc][2]:
                continue
            if self.verifier_liaison(j, u):
                lies[s] = j
                deja.add(j.guid)
            else:
                conflits.add(j.guid)
                m.message(s, "<b>Morrowveil</b> : ce nom est lié à un autre ordinateur. Si c'est bien toi, "
                             "tape <b>.voix reset</b> en jeu puis reconnecte-toi.")
        res, groupes_de = {}, {}
        if accueil is not None and prox is not None:
            ordre = m.salons_pool(prox)
            canal_de = {s: u["canal"] for s, u in m.users.items()}
            groupes = composantes(lies, canal_de, set(ordre), self.cfg)
            res, manquants = assigner(groupes, canal_de, ordre)
            if manquants or len(ordre) <= len(set(res.values())):
                m.creer_pool(prox, max(manquants, 1))      # toujours un salon vide d'avance
            for g in groupes:
                for s in g:
                    groupes_de[s] = g
            for s, salon in res.items():
                m.deplacer(s, salon)
            zone_geree = set(ordre) | {prox}
            for s, u in m.users.items():
                if s == m.session or s in lies or u["uid"] == 0:
                    continue
                if u["canal"] in zone_geree or (u["canal"] == 0 and u["uid"] < 0):
                    m.deplacer(s, accueil)
        return lies, res, groupes_de, conflits

    def calculer_etats(self):
        m = self.mumble
        etats = {}
        if m.connecte:
            lies, res, groupes_de, conflits = self.placer()
        else:
            lies, res, groupes_de, conflits = {}, {}, {}, set()
        session_de = {j.guid: s for s, j in lies.items()}
        d3 = {c.acc for c in self.clients if c.lien}
        for g, j in self.joueurs.items():
            if not m.connecte:
                etat, salon, proches = "mumble_hs", "", []
            elif g in session_de:
                s = session_de[g]
                cible = res.get(s)
                salon = m.canaux.get(cible, {}).get("nom", "") if cible is not None else ""
                etat = "lie" if cible is not None and m.users.get(s, {}).get("canal") == cible else "attente"
                autres = [lies[o] for o in groupes_de.get(s, []) if o != s]
                proches = [o.nom for o in sorted(autres, key=lambda o: distance(j, o))][:8]
            elif g in conflits:
                etat, salon, proches = "conflit", "", []
            else:
                etat, salon, proches = "absent", "", []
            etats[g] = (etat, salon, 1 if j.acc in d3 else 0, proches)
        self.etats = etats

    def ecrire_statut(self):
        lignes = ["# statut 1 %d mumble=%d pont=%s" % (int(time.time()), 1 if self.mumble.connecte else 0, VERSION)]
        for g, (etat, salon, d3, proches) in sorted(self.etats.items()):
            lignes.append("U\t%d\t%s\t%s\t%d\t%s" % (g, etat, sans_tab(salon), d3, ",".join(sans_tab(p) for p in proches)))
        try:
            ecrire_atomique(self.chemin("statut.tsv"), "\n".join(lignes) + "\n")
        except OSError as e:
            if time.time() - self.dernier_statut > 60:
                log.warning("statut.tsv : écriture impossible (%s)", e)
                self.dernier_statut = time.time()

    # --- passerelle (application Morrowveil Voix) ---
    async def client(self, r, w):
        ip = (w.get_extra_info("peername") or ("?",))[0]
        if sum(1 for c in self.clients if c.ip == ip) >= 4 or len(self.clients) >= 500:
            w.close()
            return
        c = ClientAppli(ip, w)
        try:
            ligne = await asyncio.wait_for(r.readline(), 15)
            p = ligne.decode("utf-8", "replace").rstrip("\r\n").split("\t")
            if p[0] != "HELLO" or len(p) < 3:
                return
            code = p[2].strip().upper()
            acc = self.par_code.get(code)
            if acc is None:
                await asyncio.sleep(1.5)
                c.envoyer("ERR\tcode_inconnu")
                await w.drain()
                return
            c.acc, c.code = acc, code
            self.clients.add(c)
            c.envoyer("OK\tMorrowveil Voix %s" % VERSION)
            log.info("Appli connectée : compte %d depuis %s (%s).", acc, ip, p[3] if len(p) > 3 else "?")
            self.pousser(c)
            while not w.is_closing():
                ligne = await asyncio.wait_for(r.readline(), 90)
                if not ligne:
                    break
                p = ligne.decode("utf-8", "replace").rstrip("\r\n").split("\t")
                if p[0] == "PING":
                    c.envoyer("PONG")
                elif p[0] == "ETAT" and len(p) >= 3:
                    c.lien = p[2] == "1"
        except (asyncio.TimeoutError, ConnectionError, OSError):
            pass
        finally:
            if c in self.clients:
                self.clients.discard(c)
                log.info("Appli déconnectée : compte %s.", c.acc)
            try:
                w.close()
            except Exception:
                pass

    def pousser(self, c):
        compte = self.comptes.get(c.acc)
        if not compte or compte[0] != c.code:
            c.envoyer("ERR\tcode_change")
            c.fermer()
            return
        j = self.par_compte.get(c.acc)
        if j is None or not j.voix or not compte[2]:
            if c.vu != "hors":
                c.envoyer("HORS")
                c.vu, c.nom, c.etat = "hors", None, None
            return
        c.vu = "en_jeu"
        hote = self.conf.get("hote", "")
        if j.nom != c.nom and hote:
            # distance où l'on se perd : l'appli y règle le silence du son 3D (avant le MUMBLE qui lance Mumble)
            c.envoyer("SON3D\t%.1f" % self.cfg.dist_sortie)
            c.envoyer("MUMBLE\t%s\t%s\t%s\t%s\t%s" % (hote, self.conf.get("port_mumble", "64738"), j.nom,
                                                     self.conf.get("mdp_mumble", ""), self.cfg.canal_accueil))
            c.nom = j.nom
        if c.seq != self.seq:
            c.seq = self.seq
            c.envoyer("POS\t%s\t%.2f\t%.2f\t%.2f\t%.3f\t%d" % (j.contexte(self.cfg), j.x, j.y, j.z, j.o, self.seq))
        etat = self.etats.get(j.guid)
        if etat and etat[:2] != c.etat:
            c.etat = etat[:2]
            c.envoyer("VOIX\t%s\t%s" % (etat[0], sans_tab(etat[1])))

    # --- boucle principale ---
    def tour(self):
        self.lire_fichiers()
        self.calculer_etats()
        for c in list(self.clients):
            self.pousser(c)
        if time.time() - self.dernier_statut >= 1.0:
            self.dernier_statut = time.time()
            self.ecrire_statut()

    async def demarrer(self):
        serveur = await asyncio.start_server(self.client, "0.0.0.0", self.cfg.port_passerelle)
        log.info("Morrowveil Voix %s : passerelle des applis sur le port %d, échanges dans %s.",
                 VERSION, self.cfg.port_passerelle, self.cfg.dir)
        if not self.cfg.su_mdp:
            log.error("MUMBLE_SU_PASSWORD est vide : le pont ne pourra pas se connecter à Mumble.")
        tache = asyncio.ensure_future(self.mumble.boucle())
        try:
            while True:
                try:
                    self.tour()
                except Exception:
                    log.exception("Erreur dans la boucle du pont")
                await asyncio.sleep(self.cfg.periode)
        finally:
            tache.cancel()
            serveur.close()


class ClientAppli:
    def __init__(self, ip, w):
        self.ip, self.w = ip, w
        self.acc = self.code = self.nom = self.etat = None
        self.seq, self.lien, self.vu = -1, False, None

    def envoyer(self, ligne):
        if self.w.is_closing():
            return
        if self.w.transport.get_write_buffer_size() > 65536:   # appli qui ne lit plus
            self.fermer()
            return
        self.w.write((ligne + "\n").encode("utf-8"))

    def fermer(self):
        try:
            self.w.close()
        except Exception:
            pass


def main():
    logging.basicConfig(level=logging.INFO, format="%(asctime)s [pont] %(message)s", datefmt="%Y-%m-%d %H:%M:%S")
    try:
        asyncio.run(Pont(Config()).demarrer())
    except KeyboardInterrupt:
        pass


if __name__ == "__main__":
    main()
