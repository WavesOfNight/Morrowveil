#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""Tests du pont Morrowveil Voix : python -m unittest test_pont   (openssl requis pour le test complet)."""
import asyncio
import os
import shutil
import socket
import ssl
import struct
import subprocess
import sys
import tempfile
import time
import unittest

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import morrowveil_voix as mv  # noqa: E402


def joueur(guid, nom, x, y=0.0, z=0.0, acc=None, map_=0, inst=0, team=0, mort=0, voix=1):
    j = mv.Joueur()
    j.guid, j.acc, j.nom, j.map, j.inst, j.zone = guid, acc or guid, nom, map_, inst, 10
    j.x, j.y, j.z, j.o, j.team, j.mort, j.voix = x, y, z, 0.0, team, mort, voix
    return j


class Unitaires(unittest.TestCase):
    def setUp(self):
        self.cfg = mv.Config({})

    def test_protobuf(self):
        data = mv.pb_encode([(1, 300), (3, "Élise"), (5, True), (7, 0xCC4), (9, b"\x00\x01")])
        ch = mv.pb_decode(data)
        self.assertEqual(mv.un(ch, 1), 300)
        self.assertEqual(mv.texte(ch, 3), "Élise")
        self.assertEqual(mv.un(ch, 5), 1)
        self.assertEqual(mv.un(ch, 7), 0xCC4)
        self.assertEqual(mv.un(ch, 9), b"\x00\x01")
        self.assertEqual(mv.pb_decode(mv.pb_encode([(5, (1 << 48) | (5 << 32))]))[5][0], (1 << 48) | (5 << 32))

    def test_pliage(self):
        self.assertEqual(mv.plier("Élise"), "elise")
        self.assertEqual(mv.plier("  Cœurnoir "), "coeurnoir")
        self.assertEqual(mv.plier("STRAßE"), "strasse")

    def test_positions(self):
        seq, js = mv.parse_positions("# morrowveil-voix 1 42 1700000000\n"
                                     "P\t7\t3\tÉlise\t0\t0\t10\t-10.5\t20.25\t30.0\t1.571\t1\t0\t1\nbruit\n")
        self.assertEqual(seq, 42)
        self.assertEqual(js[7].nom, "Élise")
        self.assertAlmostEqual(js[7].y, 20.25)
        self.assertEqual((js[7].team, js[7].mort, js[7].voix), (1, 0, 1))

    def test_regroupement_et_hysteresis(self):
        a, b, c = joueur(1, "A", 0), joueur(2, "B", 30), joueur(3, "C", 65)
        lies = {10: a, 11: b, 12: c}
        g = mv.composantes(lies, {}, set(), self.cfg)
        self.assertEqual(g, [[10, 11, 12]], "relié de proche en proche (A-B 30, B-C 35)")
        c.x = 80
        self.assertEqual(sorted(map(sorted, mv.composantes(lies, {}, set(), self.cfg))), [[10, 11], [12]])
        canal = {10: 5, 11: 5, 12: 5}
        self.assertEqual(mv.composantes(lies, canal, {5}, self.cfg), [[10, 11, 12]], "50 yd : reste dans le même salon")
        c.x = 90
        self.assertEqual(len(mv.composantes(lies, canal, {5}, self.cfg)), 2, "60 yd : séparé")
        c.x, c.map = 31, 1
        self.assertEqual(len(mv.composantes(lies, {}, set(), self.cfg)), 2, "autre carte : jamais ensemble")

    def test_attribution_stable(self):
        groupes = [[10, 11], [12]]
        res, manquants = mv.assigner(groupes, {10: 7, 11: 8, 12: 8}, [7, 8, 9])
        self.assertEqual(manquants, 0)
        self.assertEqual(res[10], res[11])
        self.assertNotEqual(res[12], res[10])
        res2, _ = mv.assigner(groupes, {10: res[10], 11: res[11], 12: res[12]}, [7, 8, 9])
        self.assertEqual(res, res2, "aucun déplacement quand rien ne bouge")
        _, manquants = mv.assigner([[1], [2], [3]], {}, [7])
        self.assertEqual(manquants, 2)
        # Séparation sans salon libre : Jaïna (11) ne doit pas atterrir chez Garrosh (13)
        res, manquants = mv.assigner([[10], [11], [13]], {10: 7, 11: 7, 13: 8}, [7, 8])
        self.assertEqual((res, manquants), ({10: 7, 13: 8}, 1))


# =============================================================================
#  Faux serveur Mumble (TLS) pour le test complet
# =============================================================================
class FauxMumble:
    def __init__(self, certfile, keyfile):
        self.ctx = ssl.SSLContext(ssl.PROTOCOL_TLS_SERVER)
        self.ctx.load_cert_chain(certfile, keyfile)
        self.canaux = {0: (None, "Root")}
        self.users = {}          # session -> [nom, canal, hash]
        self.acl = []
        self.textes = []
        self.auth = None
        self.w = None
        self.prochain = 1

    def envoyer(self, typ, corps):
        self.w.write(struct.pack(">HI", typ, len(corps)) + corps)

    def user_state(self, s):
        nom, canal, h = self.users[s]
        return mv.pb_encode([(1, s), (3, nom), (5, canal), (15, h or None)])

    def ajouter(self, s, nom, h, canal=0):
        self.users[s] = [nom, canal, h]
        if self.w:
            self.envoyer(mv.MSG_USERSTATE, self.user_state(s))

    def retirer(self, s):
        del self.users[s]
        self.envoyer(mv.MSG_USERREMOVE, mv.pb_encode([(1, s)]))

    async def gerer(self, r, w):
        self.w = w
        while True:
            try:
                tete = await r.readexactly(6)
            except (asyncio.IncompleteReadError, ConnectionError):
                return
            typ, ln = struct.unpack(">HI", tete)
            ch = mv.pb_decode(await r.readexactly(ln))
            if typ == mv.MSG_AUTH:
                self.auth = (mv.texte(ch, 1), mv.texte(ch, 2))
                self.envoyer(mv.MSG_CHANSTATE, mv.pb_encode([(1, 0), (3, "Root")]))
                self.users[1] = ["SuperUser", 0, ""]
                for s in sorted(self.users):
                    self.envoyer(mv.MSG_USERSTATE, self.user_state(s) + mv.pb_encode([(4, 0)] if s == 1 else []))
                self.envoyer(mv.MSG_SERVERSYNC, mv.pb_encode([(1, 1), (3, "bienvenue")]))
            elif typ == mv.MSG_CHANSTATE and 1 not in ch:
                cid = max(self.canaux) + 1
                self.canaux[cid] = (mv.un(ch, 2), mv.texte(ch, 3))
                self.envoyer(mv.MSG_CHANSTATE, mv.pb_encode([(1, cid), (2, mv.un(ch, 2)), (3, mv.texte(ch, 3))]))
            elif typ == mv.MSG_ACL:
                regles = [mv.pb_decode(a) for a in ch.get(4, [])]
                self.acl.append((mv.un(ch, 1), [(mv.texte(a, 5), mv.un(a, 7)) for a in regles]))
            elif typ == mv.MSG_USERSTATE and 5 in ch:
                s = mv.un(ch, 1)
                if s in self.users:
                    self.users[s][1] = mv.un(ch, 5)
                    self.envoyer(mv.MSG_USERSTATE, mv.pb_encode([(1, s), (5, mv.un(ch, 5))]))
            elif typ == mv.MSG_TEXT:
                self.textes.append((mv.un(ch, 2), mv.texte(ch, 5)))

    def nom_canal(self, s):
        return self.canaux[self.users[s][1]][1]


def port_libre():
    with socket.socket() as s:
        s.bind(("127.0.0.1", 0))
        return s.getsockname()[1]


@unittest.skipUnless(shutil.which("openssl"), "openssl absent")
class Complet(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.mkdtemp(prefix="mv-pont-")
        self.cert, self.cle = os.path.join(self.tmp, "c.pem"), os.path.join(self.tmp, "k.pem")
        subprocess.run(["openssl", "req", "-x509", "-newkey", "rsa:2048", "-nodes", "-days", "1", "-subj", "/CN=test",
                        "-keyout", self.cle, "-out", self.cert], check=True, capture_output=True)
        self.dir = os.path.join(self.tmp, "echange")
        os.makedirs(self.dir)
        with open(os.path.join(self.dir, "config.txt"), "w", encoding="utf-8") as f:
            f.write("actif=1\nhote=jeu.exemple.fr\nport_mumble=64738\nmdp_mumble=Secret42\nport_passerelle=64740\n")
        with open(os.path.join(self.dir, "codes.tsv"), "w", encoding="utf-8") as f:
            f.write("# codes 1\nC\t1\tAAAA-1111\t1\t1\nC\t2\tBBBB-2222\t1\t1\nC\t4\tDDDD-4444\t1\t1\n")

    def tearDown(self):
        shutil.rmtree(self.tmp, ignore_errors=True)

    def positions(self, jaina_x):
        lignes = ["# morrowveil-voix 1 %d %d" % (int(time.time() * 10) % 100000, int(time.time())),
                  "P\t100\t1\tThrall\t0\t0\t10\t0.00\t0.00\t0.00\t0.000\t1\t0\t1",
                  "P\t200\t2\tJaïna\t0\t0\t10\t%.2f\t0.00\t0.00\t0.000\t0\t0\t1" % jaina_x,
                  "P\t400\t4\tGarrosh\t0\t0\t10\t900.00\t0.00\t0.00\t0.000\t1\t0\t1"]
        mv.ecrire_atomique(os.path.join(self.dir, "positions.tsv"), "\n".join(lignes) + "\n")

    def statut(self):
        with open(os.path.join(self.dir, "statut.tsv"), encoding="utf-8") as f:
            return {int(l.split("\t")[1]): l.split("\t")[2:] for l in f.read().splitlines() if l.startswith("U\t")}

    def test_complet(self):
        asyncio.run(self.scenario())

    async def attendre(self, condition, quoi, delai=8.0):
        fin = time.time() + delai
        while time.time() < fin:
            if condition():
                return
            await asyncio.sleep(0.05)
        self.fail("délai dépassé : " + quoi)

    async def scenario(self):
        faux = FauxMumble(self.cert, self.cle)
        faux.ajouter(10, "Thrall", "aaa")
        faux.ajouter(11, "jaina", "bbb")          # casse et accent différents du personnage « Jaïna »
        faux.ajouter(12, "Intrus", "ccc")
        faux.ajouter(13, "Garrosh", "ddd")
        port_m, port_p = port_libre(), port_libre()
        serveur = await asyncio.start_server(faux.gerer, "127.0.0.1", port_m, ssl=faux.ctx)
        cfg = mv.Config({"MV_DIR": self.dir, "MV_DATA": os.path.join(self.tmp, "data"), "MUMBLE_HOST": "127.0.0.1",
                         "MUMBLE_PORT": str(port_m), "MUMBLE_SU_PASSWORD": "su-mdp", "MV_PORT_PASSERELLE": str(port_p),
                         "MV_PERIODE": "0.05"})
        self.positions(10)
        pont = mv.Pont(cfg)
        tache = asyncio.ensure_future(pont.demarrer())
        try:
            await self.attendre(lambda: faux.auth is not None, "authentification")
            self.assertEqual(faux.auth, ("SuperUser", "su-mdp"))
            noms = lambda: {n for _, n in faux.canaux.values()}
            await self.attendre(lambda: {"Accueil", "Proximité"} <= noms(), "salons Accueil et Proximité")
            await self.attendre(lambda: faux.acl, "ACL du salon Proximité")
            prox = [cid for cid, (_, n) in faux.canaux.items() if n == "Proximité"][0]
            self.assertEqual(faux.acl[0], (prox, [("all", 0xCC4)]))

            ensemble = lambda: (faux.nom_canal(10).startswith("Proximité ") and faux.users[10][1] == faux.users[11][1])
            await self.attendre(ensemble, "Thrall et Jaïna dans le même salon")
            await self.attendre(lambda: faux.nom_canal(13).startswith("Proximité ") and faux.users[13][1] != faux.users[10][1],
                                "Garrosh seul dans son salon")
            await self.attendre(lambda: faux.nom_canal(12) == "Accueil", "l'intrus à l'Accueil")
            await self.attendre(lambda: self.statut().get(100, [""])[0] == "lie", "statut de Thrall")
            st = self.statut()
            self.assertEqual(st[100][3], "Jaïna", "Thrall entend Jaïna")
            self.assertEqual(st[400][3], "", "Garrosh n'entend personne")

            # Hystérésis : 50 yd, on reste ensemble ; 70 yd, on se sépare
            self.positions(50)
            await asyncio.sleep(0.6)
            self.assertEqual(faux.users[10][1], faux.users[11][1], "50 yd : toujours ensemble")
            self.positions(70)
            await self.attendre(lambda: len({faux.users[s][1] for s in (10, 11, 13)}) == 3, "70 yd : trois salons distincts")

            # Passerelle de l'appli
            r, w = await asyncio.open_connection("127.0.0.1", port_p)
            w.write("HELLO\t1\tAAAA-1111\ttest\n".encode())
            lignes = [(await asyncio.wait_for(r.readline(), 3)).decode().rstrip("\n") for _ in range(5)]
            self.assertEqual(lignes[0].split("\t")[0], "OK")
            self.assertIn("MUMBLE\tjeu.exemple.fr\t64738\tThrall\tSecret42\tAccueil", lignes)
            self.assertLess(lignes.index("SON3D\t55.0"), lignes.index("MUMBLE\tjeu.exemple.fr\t64738\tThrall\tSecret42\tAccueil"))
            self.assertTrue(any(l.startswith("POS\tMorrowveil:0:0:0:0\t0.00\t0.00\t0.00\t0.000") for l in lignes), lignes)
            self.assertTrue(any(l.startswith("VOIX\tlie\tProximité ") for l in lignes), lignes)
            w.write(b"ETAT\t1\t1\n")
            await self.attendre(lambda: self.statut().get(100, ["", "", "0"])[2] == "1", "son 3D signalé dans le statut")
            w.close()
            r2, w2 = await asyncio.open_connection("127.0.0.1", port_p)
            w2.write(b"HELLO\t1\tZZZZ-9999\ttest\n")
            self.assertEqual((await asyncio.wait_for(r2.readline(), 4)).decode().strip(), "ERR\tcode_inconnu")
            w2.close()

            # Liaison par certificat : un autre ordinateur sous le nom de Jaïna est refusé
            faux.retirer(11)
            faux.ajouter(14, "Jaina", "zzz", canal=0)
            await self.attendre(lambda: self.statut().get(200, [""])[0] == "conflit", "conflit de certificat")
            await self.attendre(lambda: faux.nom_canal(14) == "Accueil", "l'autre ordinateur reste à l'Accueil")
            self.assertTrue(any(s == 14 and ".voix reset" in t for s, t in faux.textes))
            # « .voix reset » en jeu (rv 2) : le nouvel ordinateur est accepté
            with open(os.path.join(self.dir, "codes.tsv"), "w", encoding="utf-8") as f:
                f.write("# codes 1\nC\t1\tAAAA-1111\t1\t1\nC\t2\tNEW0-2222\t2\t1\nC\t4\tDDDD-4444\t1\t1\n")
            await self.attendre(lambda: self.statut().get(200, [""])[0] == "lie", "liaison après reset")
            self.assertEqual(pont.liaisons["2"]["hash"], "zzz")

            # Voix coupée en jeu (.voix off) : Thrall retourne à l'Accueil
            with open(os.path.join(self.dir, "positions.tsv"), encoding="utf-8") as f:
                contenu = f.read()
            mv.ecrire_atomique(os.path.join(self.dir, "positions.tsv"),
                               contenu.replace("0.000\t1\t0\t1\nP\t200", "0.000\t1\t0\t0\nP\t200", 1))
            await self.attendre(lambda: faux.nom_canal(10) == "Accueil", ".voix off")
        finally:
            tache.cancel()
            try:
                await tache
            except (asyncio.CancelledError, Exception):
                pass
            serveur.close()


if __name__ == "__main__":
    unittest.main(verbosity=2)
