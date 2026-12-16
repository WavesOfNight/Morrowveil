# -*- coding: utf-8 -*-
"""
Morrowveil - "Full Dark Fantasy" pour AzerothCore 3.3.5a
Source unique du contenu : PNJ, monstres, objets, objets de jeu (GO), quêtes, gossip, positions.
build.py lit ce fichier et génère le SQL, les identifiants Lua et la documentation.

Plage d'identifiants réservée : 900000-909999 (créatures, objets, GO, quêtes, gossip, npc_text).
Textes en français dans les colonnes de base : ils s'affichent quel que soit le client (frFR, enUS...).
Variables WoW : $N nom du joueur, $C classe, $R race, $B retour à la ligne, $G masculin:féminin;
"""

ID_MIN, ID_MAX = 900000, 909999

# ---------------------------------------------------------------------------
#  Ancres de position
#  tele : noms dans game_tele (vérifiés dans la base AzerothCore, sauf mention)
#  npc  : créature blizzlike dont la position sert de repère (cherchée par nom)
#  fb   : position de secours (x, y, z, o) si rien n'est trouvé
#  base/off : sinon, ancre parente + décalage (dx, dy, dz)
#  Axe WoW : +x = nord, +y = ouest.
# ---------------------------------------------------------------------------
ANCHORS = [
    # Strate 1 : le Bourg de Cendre-Lueur (Sombre-Comté, Bois de la Pénombre, zone 10)
    dict(key='bourg', tele=['Darkshire'], fb=(-10573.0, -1182.51, 28.0148, 0.309)),
    dict(key='tour', npc=['Commander Althea Ebonlock', 'Lord Ello Ebonlock', 'Clerk Daltry'], base='bourg', off=(12, -8, 0)),
    dict(key='sanctuaire', npc=['Madame Eva'], base='bourg', off=(-12, -18, 0)),
    dict(key='auberge', npc=['Innkeeper Trelayne', 'Tavernkeep Smitts'], base='bourg', off=(-5, 25, 0)),
    dict(key='forge', npc=['Gavin Gnarltree', 'Morg Gnarltree', 'Matt Johnson'], base='bourg', off=(20, 15, 0)),
    # Strate 2 : Vergers Mourants (Verger pourrissant) + Chemin des Lanternes
    dict(key='vergers', tele=['TheRottingOrchard'], fb=(-11028.6, -883.618, 61.4453, 4.145)),
    # Strate 3 : Cloître des Sillons (cimetière de la Colline-aux-Corbeaux)
    dict(key='cloitre', tele=['RavenHillCemetery', 'RavenHill'], fb=(-10526.7, 295.889, 31.0954, 6.277)),
    # Strate 4 : Faille des Éclairs Bleus (Défilé de Deuillevent, zone 41)
    dict(key='faille', tele=['DeadwindPass'], fb=(-10438.8, -1932.75, 104.617, 4.774)),
    # Strate 5 : Ascension du Colosse (ravin de Deuillevent)
    dict(key='colosse', tele=['DeadwindRavine'], fb=(-10811.7, -1859.29, 114.868, 4.267)),
    # Silhouette lointaine du Colosse, visible depuis le bourg (manoir Mantebrume)
    dict(key='mistmantle', tele=['ManorMistmantle'], fb=(-10342.5, -1250.62, 35.3013, 3.568)),
]

# Téléports MJ créés dans game_tele (.tele MvBourg, etc.)
TELES = [
    (900001, 'MvBourg', 'bourg', (0, 0, 0)),
    (900002, 'MvTour', 'tour', (3, 0, 0)),
    (900003, 'MvSanctuaire', 'sanctuaire', (3, 0, 0)),
    (900004, 'MvVergers', 'vergers', (0, 0, 0)),
    (900005, 'MvCloitre', 'cloitre', (0, 0, 0)),
    (900006, 'MvFaille', 'faille', (0, 0, 0)),
    (900007, 'MvColosse', 'colosse', (-40, 0, 0)),
]

# ---------------------------------------------------------------------------
#  Modèles de secours vérifiés dans la base AzerothCore (creature_template_model)
# ---------------------------------------------------------------------------
FB_HUMAN_M = 1288    # Smith Argus
FB_WORGEN = 203      # Nightbane Shadow Weaver
FB_WOLF = 741        # Black Ravager
FB_ABOM = 1693       # Stitches
FB_HUMAN_F = 50      # modèle de base humaine (sans cheveux)
FB_INVIS = 11686     # modèle invisible des déclencheurs

GUARD_MODELS = ['Watcher Ladimore', 'Watcher Dodds', 'Night Watch Guard', 'Darkshire Guard']

# ---------------------------------------------------------------------------
#  Équipement des PNJ : sélecteurs résolus dans item_template au moment de l'installation
# ---------------------------------------------------------------------------
EQUIP = {
    'sword':   dict(like=['Monster - Sword,%', 'Monster - Sword%'], cls=2, sub=[7]),
    'lantern': dict(like=['Monster - Item, Lantern%', 'Monster - Item, Lamp%', 'Monster - Item, Torch%']),
    'book':    dict(like=['Monster - Item, Book%', 'Monster - Item, Tome%']),
    'candle':  dict(like=['Monster - Item, Candle%', 'Monster - Item, Lantern%']),
    'dagger':  dict(like=['Monster - Dagger%'], cls=2, sub=[15]),
    'vial':    dict(like=['Monster - Item, Vial%', 'Monster - Item, Potion%', 'Monster - Item, Flask%']),
    'hammer':  dict(like=['Monster - Item, Hammer%', 'Monster - Item, Blacksmith Hammer%', 'Monster - Mace%Hammer%'], cls=2, sub=[4, 5]),
    'mug':     dict(like=['Monster - Item, Mug%', 'Monster - Item, Tankard%', 'Monster - Item, Bottle%']),
    'torch':   dict(like=['Monster - Item, Torch%', 'Monster - Item, Lantern%']),
}

# ---------------------------------------------------------------------------
#  CRÉATURES
#  models : noms de créatures blizzlike dont on emprunte le modèle (le 1er trouvé)
#  like   : motifs LIKE de secours ; fb : displayId de secours vérifié
#  lvl    : (min, max) ; 'CAP', 'CAP+2', 'CAP+3' = niveau maximum choisi
# ---------------------------------------------------------------------------
NPC_FLAGS = dict(gossip=1, quest=2, vendor=128, repair=4096, inn=65536)

CREATURES = [
    # --- Strate 1 : le bourg -------------------------------------------------
    dict(entry=900001, key='MARECK', name='Veilleur Mareck', sub='Garde de la Porte',
         lvl=(60, 60), rank=1, faction=35, npcflag=3, cls=1, ctype=7, gossip=900001,
         models=GUARD_MODELS, fb=FB_HUMAN_M, equip=('sword', 'lantern', None),
         role="Garde à l'entrée du bourg. Enseigne les règles de la nuit (Acte I) et confie les contrats de la Vigile."),
    dict(entry=900002, key='LIRATSU', name='Liratsu', sub='La Vigile des Ondes',
         lvl=(70, 70), rank=1, faction=35, npcflag=3, cls=8, ctype=7, gossip=900010,
         models=['Vereesa Windrunner', 'Lady Liadrin', 'Archmage Modera', 'Lady Jaina Proudmoore'], fb=FB_HUMAN_F,
         equip=(None, 'lantern', None),
         role="Gardienne de la Tour du Veilleur. Capte les signaux de l'orage, allume les balises, guide les égarés avec sa lanterne spectrale."),
    dict(entry=900003, key='NOCTAVEDA', name='Archiviste Noctavéda', sub='Maître des Lectures Nocturnes',
         lvl=(70, 70), rank=1, faction=35, npcflag=3, cls=8, ctype=7, gossip=900020,
         models=['Medivh', 'Archmage Antonidas', 'Rhonin', 'Khadgar', 'Lord Ello Ebonlock'], fb=FB_HUMAN_M,
         equip=('book', 'candle', None),
         role="Conservateur en chef du Sanctuaire Reads Records. Lit chaque nuit les chroniques interdites qui tiennent le sceau."),
    dict(entry=900004, key='YUNNASHH', name='Yunnashh', sub="Le Tisseur d'Échos",
         lvl=(70, 70), rank=1, faction=35, npcflag=3, cls=4, ctype=7, gossip=900030,
         models=['Koltira Deathweaver', 'Halduron Brightwing', 'Thassarian', 'Nightbane Shadow Weaver'], fb=FB_WORGEN,
         equip=('dagger', 'vial', None),
         role="Co-architecte de Reads Records, alchimiste sonore et chasseur d'ombres. Récolte la résine d'orage, presse les disques et accorde les armes."),
    dict(entry=900005, key='OSWIN', name='Oswin Paratonnerre', sub='La Forge Paratonnerre',
         lvl=(55, 55), rank=0, faction=35, npcflag=1 | 128 | 4096, cls=1, ctype=7, gossip=900040,
         models=['Smith Argus'], fb=FB_HUMAN_M, equip=('hammer', None, None),
         role="Forgeron du bourg. Trempe l'acier dans l'eau d'orage. Vend, répare, et fournit la Fiole d'Eau d'Orage."),
    dict(entry=900006, key='HESLA', name='Hesla', sub="L'Auberge de la Fenêtre Jaune",
         lvl=(45, 45), rank=0, faction=35, npcflag=1 | 128 | 65536, cls=1, ctype=7, gossip=900050,
         models=['Innkeeper Allison', 'Innkeeper Farley', 'Innkeeper Trelayne'], fb=FB_HUMAN_M, equip=('mug', None, None),
         role="Aubergiste. Pierre de foyer, repas chauds, rumeurs (texte aléatoire)."),
    dict(entry=900007, key='ONDE', name='Onde', sub='Luciole de Liratsu',
         lvl=(1, 1), rank=0, faction=35, npcflag=0, cls=1, ctype=8, scale=0.8, gossip=0,
         models=[], like=['%Wisp%'], fb=FB_INVIS, walk=0.6,
         role="Familier lumineux de Liratsu. Clignote au rythme du signal."),
    # Éclaireurs perdus (Acte III, quête 8)
    dict(entry=900010, key='HALRIC', name='Éclaireur Halric', sub='Garde du Bourg',
         lvl=(45, 45), rank=0, faction=35, npcflag=1, cls=1, ctype=7, gossip=900060, kneel=True,
         models=GUARD_MODELS, fb=FB_HUMAN_M, equip=('sword', 'torch', None),
         role="Éclaireur perdu dans la Faille (quête 8)."),
    dict(entry=900011, key='VESNA', name='Éclaireuse Vesna', sub='Garde du Bourg',
         lvl=(45, 45), rank=0, faction=35, npcflag=1, cls=1, ctype=7, gossip=900060, kneel=True,
         models=['Watcher Paige', 'Commander Althea Ebonlock'] + GUARD_MODELS, fb=FB_HUMAN_M, equip=('dagger', 'torch', None),
         role="Éclaireuse perdue dans la Faille (quête 8)."),
    dict(entry=900012, key='TOBBEN', name='Éclaireur Tobben', sub='Garde du Bourg',
         lvl=(45, 45), rank=0, faction=35, npcflag=1, cls=1, ctype=7, gossip=900060, kneel=True,
         models=GUARD_MODELS, fb=FB_HUMAN_M, equip=('sword', 'torch', None),
         role="Éclaireur perdu dans la Faille (quête 8)."),

    # --- Monstres --------------------------------------------------------------
    dict(entry=900100, key='LOUP', name='Loup de Statique', sub=None,
         lvl=(16, 21), faction=14, cls=1, ctype=1, family=1, mob=True, gold=(0, 0),
         models=['Black Ravager'], fb=FB_WOLF, auras='324',
         role="Strate 2. Loup chargé de statique (Bouclier de foudre permanent)."),
    dict(entry=900101, key='EPOUVANTAIL', name='Épouvantail Animé', sub=None,
         lvl=(17, 23), faction=14, cls=1, ctype=10, mob=True, gold=(20, 90),
         models=['Harvest Watcher', 'Rusty Harvest Golem', 'Harvest Golem', 'Harvest Reaper'], fb=FB_ABOM,
         role="Strate 2. Bouge quand on ne le regarde pas. Terrorise sa cible."),
    dict(entry=900102, key='CULTISTE', name="Cultiste de l'Orage Silencieux", sub=None,
         lvl=(19, 26), faction=14, cls=8, ctype=7, mob=True, gold=(60, 200),
         models=['Twilight Disciple', 'Defias Night Blade', 'Nightbane Shadow Weaver'], fb=FB_WORGEN,
         role="Strate 2. Lance la foudre et des sorts d'ombre."),
    dict(entry=900103, key='SPECTRE', name='Spectre Acoustique', sub=None,
         lvl=(31, 37), faction=14, cls=8, ctype=6, mob=True, gold=(120, 400),
         models=['Restless Shade', 'Spectral Tutor', 'Wailing Spirit'], like=['%Spectre%', '%Shade%'], fb=FB_WORGEN,
         role="Strate 3. Écho d'un chant ancien ; hurle et fait fuir."),
    dict(entry=900104, key='GOLEM', name='Golem de Cire Noire', sub=None,
         lvl=(33, 40), faction=14, cls=1, ctype=9, mob=True, gold=(0, 0),
         models=['Obsidian Sentinel', 'Stone Keeper', 'Stone Golem'], like=['%Golem%'], fb=FB_ABOM,
         role="Strate 3. Gardien de cire et de pierre ; coup de tonnerre."),
    dict(entry=900105, key='GARDIEN', name='Gardien Corrompu du Cloître', sub=None,
         lvl=(38, 44), faction=14, cls=2, ctype=6, mob=True, gold=(200, 700),
         models=['Scarlet Monk', 'Skeletal Guardian', 'Scarlet Defender', 'Skeletal Warrior'], fb=FB_WORGEN,
         role="Strate 3. Ancien gardien des presses ; garde le Disque de Cendre."),
    dict(entry=900106, key='ELEMENTAIRE', name="Élémentaire d'Orage Primordial", sub=None,
         lvl=(45, 51), faction=14, cls=8, ctype=4, mob=True, gold=(0, 0),
         models=['Tempest Minion', 'Thundering Exile', 'Lightning Elemental'], like=['%Air Elemental%', '%Storm%'], fb=FB_ABOM,
         auras='324', role="Strate 4. Foudre et chaîne d'éclairs."),
    dict(entry=900107, key='ABERRATION', name='Aberration de Mousse-Foudre', sub=None,
         lvl=(46, 53), faction=14, cls=1, ctype=4, mob=True, gold=(0, 0),
         models=['Bog Lord', 'Bog Beast'], like=['%Bog%', '%Moss%'], fb=FB_ABOM,
         auras='324', role="Strate 4. Mousse vivante parcourue d'éclairs ; enracine ses proies."),
    dict(entry=900108, key='AVANTGARDE', name='Avant-garde du Colosse', sub=None,
         lvl=(52, 57), rank=1, faction=14, cls=1, ctype=5, mob=True, gold=(800, 2500), hp=2.0, dmg=1.6,
         models=['Cliff Giant', 'Mountain Giant', 'Stone Giant'], like=['%Giant%'], fb=FB_ABOM, scale=0.9,
         role="Strate 4 (élite). Garde rapprochée du géant ; porte le Disque d'Orage."),
    dict(entry=900109, key='OMBRE', name='Ombre Électrique', sub=None,
         lvl=(18, 24), faction=14, cls=8, ctype=10, mob=True, gold=(0, 0),
         models=['Voidwalker Minion', 'Restless Shade'], like=['%Voidwalker%', '%Shade%'], fb=FB_WORGEN,
         role="Acte II. Frappe aux fenêtres pendant la Lecture Interdite."),

    # --- Le Colosse --------------------------------------------------------------
    dict(entry=900200, key='VAELKORR', name="Vael'Korr", sub="Le Colosse aux Veines d'Orage",
         lvl=('CAP+3', 'CAP+3'), rank=3, faction=14, cls=1, ctype=5, boss=True, gold=(200000, 400000),
         hp={80: 150, 60: 120}, dmg={80: 25, 60: 12}, rooted=True, visibility=4, type_flags=4,
         models=["Emalon the Storm Watcher", 'Runic Colossus', 'Kologarn', 'Thorim', 'Archavon the Stone Watcher', 'Gruul the Dragonkiller'],
         like=['%Giant%'], fb=FB_ABOM, scale=2.2,
         role="World boss (Acte IV). Enraciné dans la Faille, ses phalanges agrippent les falaises."),
    dict(entry=900201, key='PHALANGE_G', name='Phalange Gauche du Colosse', sub=None,
         lvl=('CAP+2', 'CAP+2'), rank=1, faction=14, cls=1, ctype=5, gold=(0, 0),
         hp={80: 25, 60: 20}, dmg={80: 14, 60: 7}, rooted=True, visibility=3,
         models=['Left Arm', 'Kologarn'], like=['%Giant%'], fb=FB_ABOM, scale=1.4,
         role="Bras gauche du Colosse (élite, enraciné)."),
    dict(entry=900202, key='PHALANGE_D', name='Phalange Droite du Colosse', sub=None,
         lvl=('CAP+2', 'CAP+2'), rank=1, faction=14, cls=1, ctype=5, gold=(0, 0), killcredit=900201,
         hp={80: 25, 60: 20}, dmg={80: 14, 60: 7}, rooted=True, visibility=3,
         models=['Right Arm', 'Kologarn'], like=['%Giant%'], fb=FB_ABOM, scale=1.4,
         role="Bras droit du Colosse (compte comme Phalange pour la quête finale)."),
    dict(entry=900203, key='FRAGMENT', name="Fragment d'Orage", sub=None,
         lvl=('CAP', 'CAP'), faction=14, cls=8, ctype=4, gold=(0, 0), hp={80: 3, 60: 3},
         models=['Tempest Minion'], like=['%Air Elemental%'], fb=FB_WORGEN,
         role="Invoqué par Vael'Korr à 66 % et 33 % de vie."),
    dict(entry=900290, key='SILHOUETTE', name="Vael'Korr", sub='Celui qui Regarde le Bourg',
         lvl=(83, 83), faction=35, cls=1, ctype=5, unit_flags=2 | 256 | 512 | 33554432, rooted=True, visibility=4,
         models=["Emalon the Storm Watcher", 'Runic Colossus', 'Kologarn', 'Thorim', 'Archavon the Stone Watcher', 'Gruul the Dragonkiller'],
         like=['%Giant%'], fb=FB_ABOM, scale=5.0,
         role="Silhouette inattaquable du Colosse à l'horizon, visible depuis le bourg."),

    # --- Crédit invisible --------------------------------------------------------
    dict(entry=900300, key='CREDIT_LECTURE', name='Lecture Interdite menée à son terme', sub=None,
         lvl=(1, 1), faction=35, cls=1, ctype=10, trigger=True, models=[], fb=FB_INVIS,
         role="Crédit de quête (non placé) donné par le script du rituel."),
]

# Capacités des monstres (script Lua) : sort, délai min/max (ms), cible
MOB_SPELLS = {
    'EPOUVANTAIL': [(5782, 18000, 26000, 'victim')],                     # Peur
    'CULTISTE':    [(915, 6000, 9000, 'victim'), (970, 15000, 20000, 'random')],   # Éclair rang 4, Mot de l'ombre : Douleur rang 3
    'SPECTRE':     [(8122, 24000, 32000, 'self'), (2767, 12000, 16000, 'random')], # Cri psychique, Mot de l'ombre : Douleur rang 5
    'GOLEM':       [(8205, 14000, 20000, 'self')],                       # Coup de tonnerre rang 4
    'GARDIEN':     [(7641, 7000, 10000, 'victim')],                      # Trait de l'ombre rang 7
    'ELEMENTAIRE': [(10392, 6000, 8000, 'victim'), (10605, 14000, 18000, 'random')],  # Éclair rang 8, Chaîne d'éclairs rang 4
    'ABERRATION':  [(5196, 15000, 20000, 'victim')],                     # Sarments rang 5
    'AVANTGARDE':  [(20549, 15000, 20000, 'self'), (12294, 9000, 12000, 'victim')],   # Choc martial, Frappe mortelle
    'OMBRE':       [(915, 5000, 7000, 'victim')],
}

# ---------------------------------------------------------------------------
#  OBJETS
#  disp : entrées item_template dont on emprunte l'apparence (la 1re trouvée)
#  dlike : motifs LIKE de secours ; puis un objet quelconque de même classe/emplacement
# ---------------------------------------------------------------------------
Q_ITEM = dict(cls=12, sub=0, inv=0, quality=1, bonding=4)

ITEMS = [
    # Objets de quête
    dict(entry=900000, name='Cylindre de Cire Fêlé', desc='Un sillon fêlé grésille encore sous les doigts.', maxcount=4, stack=4,
         disp=[1180, 955, 3012], dlike=['%Scroll%'], **Q_ITEM),
    dict(entry=900001, name="Résine d'Éclair Bleu", desc="Une sève figée par la foudre. Elle vibre.", maxcount=6, stack=6,
         disp=[7082, 7080, 7079], **Q_ITEM),
    dict(entry=900002, name="Fragment d'Obsidienne", desc='Noir, coupant, étrangement tiède.', maxcount=5, stack=5,
         disp=[22202, 11370, 12363], **Q_ITEM),
    dict(entry=900003, name='Cire Noire Résonnante', desc='Des siècles de fréquences prisonnières de la cire.', maxcount=5, stack=5,
         disp=[7972, 12808, 11370], **Q_ITEM),
    dict(entry=900004, name='Fil de Sillon', desc="Un fil d'argent arraché à une voix spectrale.", maxcount=5, stack=5,
         disp=[14341, 8343, 4291], **Q_ITEM),
    dict(entry=900005, name='Disque de Cendre', desc='Premier disque maître de Reads Records.', maxcount=1, stack=1,
         disp=[7971, 11754], **Q_ITEM),
    dict(entry=900006, name='Disque de Brume', desc='Deuxième disque maître de Reads Records.', maxcount=1, stack=1,
         disp=[13926, 4611, 5498], **Q_ITEM),
    dict(entry=900007, name="Disque d'Orage", desc='Troisième disque maître de Reads Records.', maxcount=1, stack=1,
         disp=[12361, 12800, 7910], **Q_ITEM),

    # Récompenses Acte I
    dict(entry=900100, name='Lanterne de Veilleur', desc='Elle ne chasse pas le Colosse. Elle ramène vers une fenêtre jaune.',
         cls=4, sub=0, inv=23, quality=2, req=1, slot='offhand', stats=[(7, 0.5), (6, 0.5)],
         dlike=['Monster - Item, Lantern%', 'Monster - Item, Lamp%']),
    dict(entry=900101, name='Pendentif des Ondes', desc='Il grésille doucement quand le signal monte.',
         cls=4, sub=0, inv=2, quality=2, req=3, slot='neck', stats=[(5, 0.6), (7, 0.4)]),
    dict(entry=900102, name="Gants d'Archiviste", cls=4, sub=1, inv=10, quality=2, req=6, slot='hands', stats=[(5, 0.6), (6, 0.4)]),
    dict(entry=900103, name='Brassards de Veille', cls=4, sub=2, inv=9, quality=2, req=6, slot='wrist', stats=[(3, 0.6), (7, 0.4)]),
    dict(entry=900104, name='Ceinture du Sillon', cls=4, sub=3, inv=6, quality=2, req=6, slot='waist', stats=[(4, 0.5), (7, 0.5)]),

    # Récompenses Acte II
    dict(entry=900110, name='Disque de Protection de Yunnashh', desc="Il chante sur la fréquence du géant, mais à l'envers.",
         cls=4, sub=0, inv=12, quality=3, req=15, slot='trinket', stats=[(7, 1.0)], spell=(324, 0, 120000)),
    dict(entry=900111, name='Bague de Fréquence Pirate', cls=4, sub=0, inv=11, quality=2, req=17, slot='finger', stats=[(5, 0.6), (6, 0.4)]),
    dict(entry=900116, name='Chevalière du Signal Volé', cls=4, sub=0, inv=11, quality=2, req=17, slot='finger', stats=[(3, 0.5), (4, 0.3), (7, 0.4)]),
    dict(entry=900112, name='Capuche du Lecteur Interdit', cls=4, sub=1, inv=1, quality=3, req=22, slot='head', stats=[(5, 0.6), (6, 0.3), (7, 0.4)]),
    dict(entry=900113, name="Épaulières de l'Orage Muet", cls=4, sub=3, inv=3, quality=3, req=22, slot='shoulder', stats=[(4, 0.5), (3, 0.3), (7, 0.5)]),
    dict(entry=900114, name='Cape des Sillons Sombres', desc='Aux couleurs des Archives des Sillons Sombres.', cls=4, sub=1, inv=16, quality=3, req=22, slot='back', stats=[(7, 0.6), (3, 0.4)]),
    dict(entry=900115, name='Mantelet de Veilleur Nocturne', cls=4, sub=2, inv=3, quality=3, req=22, slot='shoulder', stats=[(3, 0.6), (7, 0.5)]),

    # Récompenses Acte III
    dict(entry=900120, name="Lame Veinée d'Orage", desc='Ses veines bleues battent au rythme du Colosse.',
         cls=2, sub=7, inv=13, quality=3, req=35, slot='1h', weapon='1h', delay=2600, stats=[(4, 0.6), (7, 0.5)],
         disp=[19019], dlike=['Monster - Sword%']),
    dict(entry=900121, name='Bâton des Fréquences Sombres', cls=2, sub=10, inv=17, quality=3, req=35, slot='2h', weapon='2h', delay=3200,
         stats=[(5, 0.6), (6, 0.4), (7, 0.4)], dlike=['Monster - Staff%']),
    dict(entry=900122, name="Croc d'Éclair", cls=2, sub=15, inv=13, quality=3, req=35, slot='1h', weapon='dagger', delay=1800,
         stats=[(3, 0.6), (7, 0.5)], dlike=['Monster - Dagger%']),
    dict(entry=900123, name='Marteau Paratonnerre', desc="Trempé dans l'eau d'orage de la Forge Paratonnerre.",
         cls=2, sub=5, inv=17, quality=3, req=35, slot='2h', weapon='2h', delay=3500, stats=[(4, 0.7), (7, 0.5)],
         dlike=['Monster - Mace2H%', 'Monster - Mace%']),
    dict(entry=900130, name='Faisceau de Liratsu', desc="Un éclat de la tour. Tant que tu le portes, quelqu'un veille.",
         cls=4, sub=0, inv=23, quality=3, req=43, slot='offhand', stats=[(5, 0.6), (6, 0.5)],
         dlike=['Monster - Item, Lantern%', 'Monster - Item, Orb%']),
    dict(entry=900131, name='Talisman du Faisceau Violet', cls=4, sub=0, inv=2, quality=3, req=43, slot='neck', stats=[(4, 0.4), (3, 0.4), (7, 0.5)]),
    dict(entry=900132, name='Sceau des Trois Disques', desc='Cendre, Brume, Orage.', cls=4, sub=0, inv=11, quality=3, req=50, slot='finger',
         stats=[(5, 0.5), (6, 0.3), (45, 0.5)]),
    dict(entry=900133, name='Anneau du Dernier Sillon', cls=4, sub=0, inv=11, quality=3, req=50, slot='finger',
         stats=[(3, 0.4), (4, 0.4), (7, 0.4)]),

    # Récompenses Acte IV (épiques, niveau maximum)
    dict(entry=900140, name="Lame des Veines d'Orage", desc='Forgée pour percer l\'écorce de Vael\'Korr.',
         cls=2, sub=8, inv=17, quality=4, req='CAP', slot='2h', weapon='2h', delay=3600, stats=[(4, 0.7), (7, 0.6), (32, 0.4)],
         disp=[19364], dlike=['Monster - Sword2H%', 'Monster - Sword%']),
    dict(entry=900141, name='Archive Vivante de Reads Records', desc="Un grimoire sonore qui chuchote la berceuse entière.",
         cls=4, sub=0, inv=23, quality=4, req='CAP', slot='offhand', stats=[(5, 0.6), (45, 0.6), (6, 0.4)],
         dlike=['Monster - Item, Book%', 'Monster - Item, Tome%']),
    dict(entry=900142, name="Écho de Vael'Korr", desc="Le dernier battement du géant, pris dans l'obsidienne.",
         cls=4, sub=0, inv=12, quality=4, req='CAP', slot='trinket', stats=[(3, 0.6), (38, 0.8)]),
    dict(entry=900143, name="Écran d'Orage de Yunnashh", cls=4, sub=6, inv=14, quality=4, req='CAP', slot='shield', armortype='shield',
         stats=[(7, 0.8), (12, 0.4), (4, 0.4)], dlike=['Monster - Shield%']),

    # Divers
    dict(entry=900150, name="Éclat de Veine d'Orage", desc="Un éclat bleu-violet tombé du Colosse. Les marchands en offrent une fortune.",
         cls=7, sub=0, inv=0, quality=3, req=0, stack=20, sell={80: 250000, 60: 50000}, disp=[22451, 22572, 7082]),
    dict(entry=900151, name="Fiole d'Eau d'Orage", desc='De la pluie qui a reçu la foudre. Se boit d\'une traite.',
         cls=0, sub=1, inv=0, quality=1, req=1, stack=20, buy=100, sell=25, spell=(324, -1, 0), disp=[2455, 3385, 3827]),
]

# ---------------------------------------------------------------------------
#  OBJETS DE JEU (gameobject_template)
#  type 10 = goober (cliquable, crédite la quête), 3 = coffre (butin de quête), 5 = décor
# ---------------------------------------------------------------------------
GOS = [
    dict(entry=900010, key='LANTERNE_NORD', name='Lanterne de la Porte Nord', type=10, quest=900001, look='lantern', size=1.0),
    dict(entry=900011, key='LANTERNE_LAVOIR', name='Lanterne du Lavoir', type=10, quest=900001, look='lantern', size=1.0),
    dict(entry=900012, key='LANTERNE_CIMETIERE', name='Lanterne du Vieux Cimetière', type=10, quest=900001, look='lantern', size=1.0),
    dict(entry=900020, key='LONGUEVUE', name="Longue-Vue d'Éther", type=10, quest=900002, look='telescope', size=1.0),
    dict(entry=900021, key='RECEPTEUR', name="Récepteur d'Ondes", type=10, quest=900002, look='receiver', size=0.8),
    dict(entry=900025, key='COFFRET', name="Coffret d'Archives", type=3, quest=900003, look='chest', size=0.8, loot=[(900000, 100, 1, 1)]),
    dict(entry=900026, key='PHONOGRAPHE', name='Phonographe Runique', type=10, quest=900003, look='phonograph', size=0.9),
    dict(entry=900030, key='BALISE_VERGERS', name='Balise Relais des Vergers', type=10, quest=900005, look='beacon', size=1.0),
    dict(entry=900031, key='BALISE_CHEMIN', name='Balise Relais du Chemin des Lanternes', type=10, quest=900005, look='beacon', size=1.0),
    dict(entry=900032, key='BALISE_LAVOIR', name='Balise Relais du Lavoir Noir', type=10, quest=900005, look='beacon', size=1.0),
    dict(entry=900040, key='ARBRE', name='Arbre Foudroyé', type=3, quest=900004, look='tree', size=0.7, loot=[(900001, 100, 1, 2)]),
    dict(entry=900050, key='RELIQUAIRE', name='Reliquaire des Sillons', type=3, quest=900009, look='reliquary', size=1.0, loot=[(900006, 100, 1, 1)]),
    dict(entry=900060, key='LUMIERE', name='Lanterne Chaude', type=5, look='warmlight', size=0.9),
]

GO_LOOKS = {
    'lantern':    ['%Lantern%', '%Lamp%', '%Brazier%', '%Campfire%'],
    'telescope':  ['%Telescope%', '%Spyglass%', '%Lantern%', '%Brazier%'],
    'receiver':   ['%Crystal%', '%Rune%', '%Obelisk%', '%Brazier%'],
    'chest':      ['Battered Chest', '%Chest%'],
    'phonograph': ['%Gramophone%', '%Phonograph%', '%Book%', '%Brazier%'],
    'beacon':     ['%Beacon%', '%Signal Fire%', '%Brazier%', '%Campfire%'],
    'tree':       ['%Burnt Tree%', '%Dead Tree%', '%Stump%', '%Mushroom%', '%Chest%'],
    'reliquary':  ['%Reliquary%', '%Altar%', '%Chest%'],
    'warmlight':  ['%Brazier%', '%Lantern%', '%Campfire%'],
}
GO_LOOK_TYPES = {'chest': [3], 'tree': [3, 5, 8], 'reliquary': [3, 5, 8, 10]}

# ---------------------------------------------------------------------------
#  BUTIN DES MONSTRES : (créature, objet, chance %, quête requise, min, max)
# ---------------------------------------------------------------------------
LOOT = [
    ('EPOUVANTAIL', 900002, 40, 1, 1, 1),
    ('CULTISTE', 900002, 60, 1, 1, 1),
    ('CULTISTE', 2592, 30, 0, 1, 2),        # Étoffe de laine
    ('SPECTRE', 900004, 55, 1, 1, 1),
    ('GOLEM', 900003, 55, 1, 1, 1),
    ('GARDIEN', 900005, 30, 1, 1, 1),
    ('GARDIEN', 4306, 30, 0, 1, 2),         # Étoffe de soie
    ('GARDIEN', 4338, 20, 0, 1, 2),         # Tisse-mage
    ('AVANTGARDE', 900007, 25, 1, 1, 1),
    ('AVANTGARDE', 14047, 30, 0, 1, 3),     # Étoffe runique
    ('VAELKORR', 900150, 100, 0, 3, 5),
]

# Marchands : (PNJ, [objets]) ; seuls les objets présents dans la base sont ajoutés
VENDORS = [
    ('OSWIN', [900151, 2880, 3466, 18567, 5956, 2901, 3857]),
    ('HESLA', [159, 1179, 1205, 1708, 1645, 8766, 4540, 4541, 4542, 4544, 4601, 8950]),
]

# ---------------------------------------------------------------------------
#  QUÊTES
#  obj : ('npc'|'go', clé ou entry, nombre, texte affiché ou None)
#  items : (objet, nombre)
# ---------------------------------------------------------------------------
QUESTS = [
    dict(id=900001, act='I', title='Tant que brûlent les carreaux', level=3, min=1, sort=10,
         giver=['MARECK'], ender=['MARECK'], prev=0, xp=5,
         details=("Écoute-moi bien, $N, parce que je ne le répéterai pas quand la brume sera dans ta gorge.$B$B"
                  "Ici, on vit à la lumière des carreaux. Tant que les fenêtres brûlent jaune, la brume violette reste dans les champs. "
                  "Quand une lanterne s'éteint, elle avance. Quand trois s'éteignent... on compte les absents au matin.$B$B"
                  "Le vent d'orage a soufflé les lanternes du périmètre. Va les rallumer : celle de la porte nord, celle du lavoir "
                  "et celle du vieux cimetière. Et ne traîne pas hors de la lumière."),
         objectives="Rallumez les trois lanternes du périmètre du Bourg de Cendre-Lueur avant que la brume n'envahisse la rue.",
         obj=[('go', 'LANTERNE_NORD', 1, 'Lanterne de la Porte Nord rallumée'),
              ('go', 'LANTERNE_LAVOIR', 1, 'Lanterne du Lavoir rallumée'),
              ('go', 'LANTERNE_CIMETIERE', 1, 'Lanterne du Vieux Cimetière rallumée')],
         request="La brume ne dort jamais, $N. Et les lanternes ?",
         reward=("Tu vois ? La rue a reculé d'un pas. La brume aussi.$B$B"
                 "Garde cette lanterne de veilleur. Elle ne chasse pas le Colosse... mais elle te ramènera toujours vers une fenêtre jaune.$B$B"
                 "Monte voir Liratsu, à la tour. Elle t'attend. Elle attend tout le monde. Elle a entendu ton pas avant que tu franchisses la porte."),
         completion="Retournez voir le Veilleur Mareck à la porte du bourg.",
         rewards=[(900100, 1)], choices=[]),

    dict(id=900002, act='I', title='La Voix dans la Tour', level=5, min=2, sort=10,
         giver=['LIRATSU'], ender=['LIRATSU'], prev=900001, xp=5,
         details=("...ici la Vigile des Ondes. Si tu m'entends, c'est que tu veilles encore. Bienvenue, $N.$B$B"
                  "Là-bas, au-delà des Vergers, il y a Vael'Korr. Le Colosse. Il ne dort pas : il écoute. Chaque nuit, ses veines d'orage "
                  "grésillent sur une fréquence que je suis seule à capter. Pour l'instant.$B$B"
                  "Prends la Longue-Vue d'Éther, juste là. Regarde-le, vraiment. Puis calibre le récepteur d'ondes à côté de moi. "
                  "Ensemble, on va apprendre ce qu'il cherche."),
         objectives="Observez le Colosse à travers la Longue-Vue d'Éther, puis calibrez le Récepteur d'Ondes de la Tour du Veilleur.",
         obj=[('go', 'LONGUEVUE', 1, 'Colosse observé'), ('go', 'RECEPTEUR', 1, "Récepteur d'ondes calibré")],
         request="Le signal est faible ce soir. Tu l'as vu ?",
         reward=("Tu as senti le froid, quand il a tourné la tête vers nous ? Ce n'est pas ton imagination. Il nous a entendus, nous aussi.$B$B"
                 "Porte ce pendentif. Il vibre quand le signal monte. À force de veiller tard, on finit par aimer ce petit grésillement.$B$B"
                 "Noctavéda voudra te voir : ce que tu as vu, il faut qu'il le grave avant qu'on l'oublie."),
         completion="Retournez voir Liratsu à la Tour du Veilleur.",
         rewards=[(900101, 1)], choices=[]),

    dict(id=900003, act='I', title='Les Archives de Reads Records', level=8, min=4, sort=10,
         giver=['NOCTAVEDA'], ender=['NOCTAVEDA'], prev=900002, xp=5,
         details=("Chut. Approche, mais doucement : les sillons se fêlent au moindre éclat de voix.$B$B"
                  "Ce sanctuaire est la dernière maison de Reads Records. Nous gravons ici ce que la nuit voudrait effacer : prophéties, "
                  "berceuses, noms des disparus. Et les fréquences qui tiennent le Colosse à distance.$B$B"
                  "La foudre a frappé les archives cette nuit. Quatre cylindres de cire sont tombés de leurs étagères. Rapporte-les-moi, "
                  "puis approche-toi du phonographe runique. Il est temps que tu entendes ta première lecture."),
         objectives="Récupérez 4 Cylindres de Cire Fêlés dans les coffrets d'archives du Sanctuaire, puis écoutez la première lecture au Phonographe Runique.",
         obj=[('go', 'PHONOGRAPHE', 1, 'Première lecture écoutée')], items=[(900000, 4)],
         request="Les cylindres, $N. Chaque minute qui passe, la cire oublie un peu plus.",
         reward=("...Tu as entendu, toi aussi ? Sous la musique, ce battement sourd. Ce n'est pas un défaut du sillon. C'est lui. "
                 "Le Colosse est sur l'enregistrement.$B$B"
                 "Je ne comprends pas encore pourquoi. Prends ceci, et va trouver Yunnashh : il saura quoi presser pour nous protéger."),
         completion="Retournez voir l'Archiviste Noctavéda au Sanctuaire.",
         rewards=[], choices=[(900102, 1), (900103, 1), (900104, 1)]),

    dict(id=900004, act='II', title='Le Sillon de Yunnashh', level=18, min=15, sort=10,
         giver=['YUNNASHH'], ender=['YUNNASHH'], prev=900003, xp=5,
         details=("Tu sens ça ? L'air grésille. Les arbres des Vergers ont été frappés tant de fois qu'ils saignent une résine bleue. "
                  "Une résine qui garde l'éclair... et la mémoire de l'éclair.$B$B"
                  "Noctavéda grave, Liratsu écoute. Moi, je presse. Il me faut six mesures de Résine d'Éclair Bleu, sur les arbres foudroyés, "
                  "et cinq Fragments d'Obsidienne. Les cultistes de l'Orage Silencieux en portent sur eux : ils croient que ça les rend sourds "
                  "au Colosse. Les épouvantails en ont avalé aussi, va savoir pourquoi.$B$B"
                  "Avec ça, je te presse un disque de protection. Pas un talisman de foire. Un vrai sillon."),
         objectives="Récoltez 6 Résines d'Éclair Bleu sur les arbres foudroyés des Vergers Mourants et prenez 5 Fragments d'Obsidienne aux cultistes et aux épouvantails.",
         obj=[], items=[(900001, 6), (900002, 5)],
         request="La résine refroidit vite, et l'obsidienne n'aime pas attendre non plus.",
         reward=("Écoute... Non, pas avec les oreilles. Avec les dents. Tu sens la vibration ? Ce disque chante sur la même fréquence "
                 "que les veines du géant, mais à l'envers. Quand il frappe, le disque répond.$B$B"
                 "Garde-le près du cœur. Et ne le raye pas."),
         completion="Retournez voir Yunnashh au Sanctuaire.",
         rewards=[(900110, 1)], choices=[]),

    dict(id=900005, act='II', title="Fréquence Pirate dans l'Orage", level=22, min=17, sort=10,
         giver=['LIRATSU'], ender=['LIRATSU'], prev=900004, xp=5,
         details=("J'ai un problème, $N. Un bon problème, peut-être. Depuis que Yunnashh a pressé ton disque, je capte une deuxième "
                  "fréquence, cachée sous le grondement du Colosse. Une fréquence pirate.$B$B"
                  "J'ai besoin de relais. Trois balises : une dans les Vergers Mourants, une sur le Chemin des Lanternes, une au bord du "
                  "Lavoir Noir. Active-les, et je pourrai trianguler le signal.$B$B"
                  "Reste dans la lumière tant que tu peux. Et si tu entends ta propre voix dans le vent... ne lui réponds pas."),
         objectives="Activez les trois Balises Relais autour du bourg pour intercepter le signal du Colosse.",
         obj=[('go', 'BALISE_VERGERS', 1, 'Balise des Vergers activée'),
              ('go', 'BALISE_CHEMIN', 1, 'Balise du Chemin des Lanternes activée'),
              ('go', 'BALISE_LAVOIR', 1, 'Balise du Lavoir Noir activée')],
         request="Le signal grésille encore. Il me manque des relais.",
         reward=("Ça y est. Écoute... Ce n'est pas une voix. C'est une mélodie. Brisée, rayée, incomplète, mais c'est une mélodie.$B$B"
                 "Le Colosse ne vient pas pour nous écraser, $N. Il vient vers elle. Elle l'attire comme une lanterne attire les phalènes.$B$B"
                 "Il faut que Noctavéda entende ça. Tout de suite."),
         completion="Retournez voir Liratsu à la Tour du Veilleur.",
         rewards=[], choices=[(900111, 1), (900116, 1)]),

    dict(id=900006, act='II', title='La Lecture Interdite', level=26, min=20, sort=10,
         giver=['NOCTAVEDA'], ender=['YUNNASHH'], prev=900005, xp=6,
         details=("La mélodie de Liratsu... je la connais. Elle est gravée sur un disque que nous n'avons jamais osé lire. "
                  "Les anciens de Reads Records l'appelaient la Lecture Interdite.$B$B"
                  "Si je la lis, le Colosse saura exactement où nous sommes. Ses ombres électriques viendront frapper aux fenêtres. "
                  "Mais si je ne la lis pas, nous ne saurons jamais ce qu'il cherche.$B$B"
                  "Yunnashh tiendra la porte. Toi, tu tiendras les fenêtres. Dès que tu acceptes, je commence la lecture.$B$B"
                  "(Si la lecture est interrompue, abandonnez la quête et reprenez-la auprès de Noctavéda.)"),
         objectives="Protégez le Sanctuaire pendant la Lecture Interdite : détruisez 8 Ombres Électriques et restez jusqu'à la fin du rituel. Parlez ensuite à Yunnashh.",
         obj=[('npc', 'OMBRE', 8, None), ('npc', 'CREDIT_LECTURE', 1, 'Lecture Interdite menée à son terme')],
         request="Les vitres tiennent encore ? Bien. Elles en ont vu d'autres.",
         reward=("Tu as entendu la fin ? « ...et le géant chantera quand les trois disques seront réunis. » Trois disques maîtres. "
                 "Cendre, Brume, Orage. Noctavéda croyait que ce n'était qu'une légende du label.$B$B"
                 "Ils existent. Et le Colosse les cherche aussi.$B$B"
                 "Prends ça. Tu as gagné le droit de porter les couleurs des Sillons Sombres."),
         completion="Parlez à Yunnashh au Sanctuaire.",
         rewards=[], choices=[(900112, 1), (900113, 1), (900114, 1), (900115, 1)]),

    dict(id=900007, act='III', title='Veines de Mousse et de Foudre', level=38, min=33, sort=10,
         giver=['YUNNASHH'], ender=['YUNNASHH'], prev=900006, xp=5,
         details=("Le disque te protège. Maintenant, il te faut quelque chose qui frappe.$B$B"
                  "La peau du Colosse, c'est de la mousse, de la pierre et de la foudre emmêlées. Aucune lame ordinaire n'y entre. "
                  "Mais au Cloître des Sillons, là où l'on pressait les premiers Disques d'Obsidienne, la cire noire a absorbé des siècles "
                  "de fréquences. Les golems qui gardent les ruines en sont faits. Et les spectres acoustiques filent encore du sillon "
                  "dans leurs voix.$B$B"
                  "Rapporte-moi 5 Cires Noires Résonnantes et 5 Fils de Sillon. J'accorderai une arme sur la vibration du géant."),
         objectives="Prenez 5 Cires Noires Résonnantes aux Golems de Cire Noire et 5 Fils de Sillon aux Spectres Acoustiques du Cloître des Sillons.",
         obj=[], items=[(900003, 5), (900004, 5)],
         request="La forge est chaude, l'eau d'orage est tirée. Il ne manque que toi.",
         reward=("Tends le bras. Non, ne regarde pas l'éclair, regarde la lame. Tu vois les veines bleues ? Elles battent au même "
                 "rythme que celles du Colosse.$B$B"
                 "Quand tu frapperas, il sentira enfin quelque chose."),
         completion="Retournez voir Yunnashh au Sanctuaire.",
         rewards=[], choices=[(900120, 1), (900121, 1), (900122, 1), (900123, 1)]),

    dict(id=900008, act='III', title="L'Écho de Liratsu", level=47, min=43, sort=41,
         giver=['LIRATSU'], ender=['LIRATSU'], prev=900007, xp=5,
         details=("J'ai envoyé trois éclaireurs vers la Faille des Éclairs Bleus. Ils devaient suivre le faisceau violet de la tour, "
                  "poser l'oreille au sol et me rapporter le pouls du géant. Le faisceau, je le tiens encore. Eux... je ne les entends plus.$B$B"
                  "Va dans la Faille. Suis la lumière violette. Trouve Halric, Vesna et Tobben, et ramène-les dans le faisceau. "
                  "Les aberrations de mousse rôdent autour d'eux : fais-leur comprendre que la nuit a encore des gardiens."),
         objectives="Retrouvez les trois éclaireurs perdus dans la Faille des Éclairs Bleus et éliminez 6 Aberrations de Mousse-Foudre.",
         obj=[('npc', 'HALRIC', 1, 'Éclaireur Halric secouru'), ('npc', 'VESNA', 1, 'Éclaireuse Vesna secourue'),
              ('npc', 'TOBBEN', 1, 'Éclaireur Tobben secouru'), ('npc', 'ABERRATION', 6, None)],
         request="Je tiens le faisceau, $N. Je le tiendrai toute la nuit s'il le faut.",
         reward=("Ils sont rentrés. Tous les trois. Tobben n'arrête pas de répéter que le sol chantait sous ses pieds... "
                 "la même mélodie brisée.$B$B"
                 "Merci. Prends ce faisceau : c'est un éclat de la tour. Tant que tu le portes, je saurai où tu es. "
                 "Et toi, tu sauras que quelqu'un veille."),
         completion="Retournez voir Liratsu à la Tour du Veilleur.",
         rewards=[], choices=[(900130, 1), (900131, 1)]),

    dict(id=900009, act='III', title='Le Dernier Enregistrement de Noctavéda', level=54, min=45, sort=41,
         giver=['NOCTAVEDA'], ender=['NOCTAVEDA'], prev=900008, xp=6,
         details=("Trois disques maîtres. Cendre, Brume, Orage. Le dernier enregistrement des fondateurs de Reads Records, coupé en "
                  "trois pour que personne ne puisse l'écouter seul.$B$B"
                  "Le Disque de Cendre est resté au Cloître, entre les mains d'un gardien qui a oublié ce qu'il gardait. "
                  "Le Disque de Brume dort dans le reliquaire du Cloître. Le Disque d'Orage... l'avant-garde du Colosse l'a arraché "
                  "aux pieds du géant, dans la Faille.$B$B"
                  "Réunis-les. Je te promets que, cette fois, nous lirons jusqu'au bout."),
         objectives="Réunissez le Disque de Cendre, le Disque de Brume et le Disque d'Orage, puis rapportez-les à l'Archiviste Noctavéda.",
         obj=[], items=[(900005, 1), (900006, 1), (900007, 1)],
         request="Je n'ai jamais aussi peu dormi. Et je n'ai jamais aussi bien entendu.",
         reward=("Les trois sillons s'emboîtent. Écoute... C'est la mélodie brisée, entière. Ce n'est pas une arme, $N. "
                 "C'est une berceuse. Le Colosse a été endormi par elle, il y a des siècles, et il veut l'entendre une dernière fois. "
                 "Pour se rendormir, ou pour tout écraser. Je ne sais pas.$B$B"
                 "Monte à la tour. Liratsu, Yunnashh et moi allons y lire le disque entier. Et tu seras là quand il viendra l'écouter."),
         completion="Retournez voir l'Archiviste Noctavéda au Sanctuaire.",
         rewards=[], choices=[(900132, 1), (900133, 1)]),

    dict(id=900010, act='IV', title='Celui qui Regarde le Bourg', level='CAP', min='CAP-2', sort=41,
         giver=['LIRATSU', 'NOCTAVEDA', 'YUNNASHH'], ender=['LIRATSU', 'NOCTAVEDA', 'YUNNASHH'], prev=900009, xp=8,
         raid=True, group=5,
         details=("Liratsu : « Il arrive. Je n'ai plus besoin du récepteur pour l'entendre : il fait trembler les carreaux. »$B$B"
                  "Noctavéda : « Nous allons lire le disque entier, depuis la tour. La berceuse va l'attirer jusqu'aux falaises. "
                  "Ses phalanges s'y agripperont pour regarder le bourg, comme il l'a toujours fait. »$B$B"
                  "Yunnashh : « Et c'est là que tu frappes. Brise ses phalanges, puis frappe les veines. Rassemble les tiens, $N : "
                  "seul, personne ne tient face à Vael'Korr. »$B$B"
                  "Quand tout sera fini, reviens vers une fenêtre jaune. Nous serons là."),
         objectives="Brisez les deux Phalanges du Colosse et vainquez Vael'Korr, le Colosse aux Veines d'Orage, au fond de la Faille.",
         obj=[('npc', 'VAELKORR', 1, "Vael'Korr vaincu"), ('npc', 'PHALANGE_G', 2, 'Phalange du Colosse brisée')],
         request="Liratsu : « ...ici la Vigile des Ondes. Je capte encore son pouls. Il n'est pas fini. »",
         reward=("Liratsu : « Le signal... il s'est tu. Pour la première fois depuis des années, je n'entends que la pluie. »$B$B"
                 "Noctavéda : « La berceuse a été lue jusqu'au bout. Il dort, ou il est parti. Les archives ne le disent pas encore. »$B$B"
                 "Yunnashh : « Elles le diront. On gravera cette nuit sur un sillon neuf, et ton nom sera dedans. »$B$B"
                 "Choisis, Vigile de l'Orage. Les fenêtres jaunes brillent pour toi ce soir."),
         completion="Retournez auprès de Liratsu, Noctavéda ou Yunnashh, au bourg.",
         rewards=[], choices=[(900140, 1), (900141, 1), (900142, 1), (900143, 1)]),

    # Contrats de la Vigile (quotidiens)
    dict(id=900011, act='Contrat', title='Contrat de la Vigile : les Vergers', level=22, min=17, sort=10,
         giver=['MARECK'], ender=['MARECK'], prev=900003, xp=4, daily=True,
         details=("Les loups ont recommencé à hurler sous les éclairs, et les épouvantails ont encore changé de place. "
                  "La Garde paie bien ceux qui gardent le chemin ouvert.$B$BDix loups, six épouvantails. Reviens avant la relève."),
         objectives="Tuez 10 Loups de Statique et 6 Épouvantails Animés dans les Vergers Mourants.",
         obj=[('npc', 'LOUP', 10, None), ('npc', 'EPOUVANTAIL', 6, None)],
         request="Le chemin est dégagé ?", reward="Bien. La relève passera sans lanterne de rechange, ce soir. Voilà ta paie.",
         completion="Retournez voir le Veilleur Mareck.", rewards=[], choices=[]),
    dict(id=900012, act='Contrat', title='Contrat de la Vigile : le Cloître', level=40, min=33, sort=10,
         giver=['MARECK'], ender=['MARECK'], prev=900006, xp=4, daily=True,
         details=("Le Cloître des Sillons chante encore la nuit. Les spectres descendent jusqu'au chemin et les gardiens corrompus "
                  "ont repris leurs rondes.$B$BHuit spectres, cinq gardiens. Et ne reste pas pour écouter."),
         objectives="Tuez 8 Spectres Acoustiques et 5 Gardiens Corrompus du Cloître.",
         obj=[('npc', 'SPECTRE', 8, None), ('npc', 'GARDIEN', 5, None)],
         request="Tu as encore leurs voix dans la tête ?", reward="Ça passera. Ça passe toujours, au chaud. Voilà ta paie.",
         completion="Retournez voir le Veilleur Mareck.", rewards=[], choices=[]),
    dict(id=900013, act='Contrat', title='Contrat de la Vigile : la Faille', level=54, min=47, sort=41,
         giver=['MARECK'], ender=['MARECK'], prev=900008, xp=4, daily=True,
         details=("L'avant-garde du Colosse avance d'une pierre chaque nuit, et les élémentaires d'orage la précèdent.$B$B"
                  "Huit élémentaires, cinq avant-gardes. Repousse-les dans la Faille."),
         objectives="Tuez 8 Élémentaires d'Orage Primordial et 5 Avant-gardes du Colosse.",
         obj=[('npc', 'ELEMENTAIRE', 8, None), ('npc', 'AVANTGARDE', 5, None)],
         request="La Faille a reculé ?", reward="D'une pierre. C'est tout ce qu'on demande. Voilà ta paie.",
         completion="Retournez voir le Veilleur Mareck.", rewards=[], choices=[]),
]

# ---------------------------------------------------------------------------
#  GOSSIP : menus de dialogue (npc_text + gossip_menu + gossip_menu_option)
#  texts : une ou plusieurs variantes (aléatoires) ; options : (texte, menu cible) ou spéciales
# ---------------------------------------------------------------------------
BACK = 'Revenir.'

GOSSIP = [
    # Veilleur Mareck
    dict(menu=900001, texts=["La brume monte, $N. Tant que les carreaux brûlent jaune, le bourg tient. Quand ils s'éteignent... "
                             "on ferme les volets et on prie la Vigile."],
         options=[('Pourquoi les fenêtres brillent-elles toutes en jaune ?', 900002),
                  ("Qu'y a-t-il au-delà des murs ?", 900003),
                  ('Qui veille sur le bourg ?', 900004)]),
    dict(menu=900002, texts=["Ce n'est pas une mode, $C. C'est une règle. La brume violette déteste la lumière chaude. Les anciens "
                             "disaient que le Colosse confond nos fenêtres avec des yeux ouverts, et qu'il n'ose pas avancer tant qu'on le regarde.$B$B"
                             "Alors on ne dort jamais tous en même temps. Il y a toujours une fenêtre allumée, quelque part dans le bourg."],
         options=[(BACK, 900001)]),
    dict(menu=900003, texts=["D'abord les Vergers Mourants et le Chemin des Lanternes : des loups chargés de statique, des épouvantails "
                             "qui bougent quand on ne les regarde pas, et les cultistes de l'Orage Silencieux.$B$B"
                             "Plus loin, le Cloître des Sillons, noyé dans la brume. Puis la Faille des Éclairs Bleus, aux pieds du géant. "
                             "Et au bout... lui. Vael'Korr.$B$BNe va jamais plus loin que ta lanterne ne peut éclairer."],
         options=[(BACK, 900001)]),
    dict(menu=900004, texts=["Liratsu tient la tour et les ondes. Noctavéda garde les archives de Reads Records, dans le sanctuaire aux "
                             "mille bougies. Yunnashh... Yunnashh est partout où l'air grésille.$B$BMoi, je garde la porte. Chacun sa lumière."],
         options=[(BACK, 900001)]),

    # Liratsu
    dict(menu=900010, texts=["...ici la Vigile des Ondes. Si tu m'entends, c'est que tu veilles encore. Approche : le signal est "
                             "meilleur près de la lanterne."],
         options=[("Que captez-vous dans l'orage ?", 900011), ('Parlez-moi de votre luciole.', 900012),
                  ('Vous ne dormez jamais ?', 900013)]),
    dict(menu=900011, texts=["Des murmures, surtout. Le vent électrique transporte tout : les voix des Vergers, les prières du Cloître, "
                             "et sous tout ça, le pouls du Colosse. Une basse énorme, lente, régulière.$B$B"
                             "Certaines nuits, il y a autre chose. Une mélodie. Je n'ai jamais réussi à la capter en entier."],
         options=[(BACK, 900010)]),
    dict(menu=900012, texts=["Elle s'appelle Onde. Elle est née d'un éclair qui a frappé ma lanterne, il y a trois hivers. Elle ne parle "
                             "pas, mais elle clignote au rythme du signal. Quand elle s'affole, je sais que le géant se rapproche.$B$B"
                             "Elle t'aime bien, je crois. Elle ne clignote comme ça que pour ceux qui reviennent."],
         options=[(BACK, 900010)]),
    dict(menu=900013, texts=["Dormir ? Il y a ceux qui veillent tard dans la nuit, derrière les écrans d'orage, et ceux qui comptent sur "
                             "eux pour se réveiller le matin. J'ai choisi mon camp.$B$B"
                             "Et puis on n'est jamais vraiment seul à veiller. Il y a toujours quelqu'un, quelque part, sur la même fréquence que toi."],
         options=[(BACK, 900010)]),

    # Noctavéda
    dict(menu=900020, texts=["Chut. Chaque sillon de cette pièce est une mémoire, $N. Parle bas, ou parle en musique."],
         options=[("Qu'est-ce que Reads Records ?", 900021), ('Comment le sceau tient-il le Colosse à distance ?', 900022),
                  ('Puis-je assister à une lecture ?', 900023)]),
    dict(menu=900021, texts=["Un label, disaient les fondateurs. Un ordre, disent ceux qui nous craignent. Une bibliothèque qui chante, "
                             "dis-je.$B$BNous gravons sur des Cylindres de Cire Noire, des Disques d'Obsidienne et des Grimoires Sonores tout "
                             "ce que la nuit voudrait effacer. Les Archives des Sillons Sombres.$B$B"
                             "Tant qu'un disque tourne, ce qu'il contient n'est pas tout à fait mort."],
         options=[(BACK, 900020)]),
    dict(menu=900022, texts=["Par la lecture. Chaque nuit, je lis à voix basse les chroniques interdites, et le sceau se resserre d'un "
                             "tour. Si je m'arrête une seule nuit, le Colosse fait un pas. Si je m'arrête trois nuits... tu as vu ses doigts "
                             "sur les falaises ?$B$BC'est pour ça que les bougies sont jaunes. Une lumière chaude, pour une voix qui ne doit pas trembler."],
         options=[(BACK, 900020)]),
    dict(menu=900023, texts=["Les lectures nocturnes ont lieu régulièrement, ici même. Reste près des pupitres quand les bougies "
                             "vacillent : tu entendras les murmures, et le sillon te laissera un peu de sa force.$B$B"
                             "Mais n'écoute jamais un disque fêlé seul. Jamais."],
         options=[(BACK, 900020)]),

    # Yunnashh
    dict(menu=900030, texts=["Tu sens ça ? L'air grésille. Quelque chose cherche la bonne fréquence, ce soir."],
         options=[("Qu'est-ce que la résine d'orage ?", 900031), ('Pouvez-vous accorder mon arme ?', 900032),
                  ('Qui êtes-vous vraiment ?', 900033)]),
    dict(menu=900031, texts=["La sève des arbres foudroyés. L'éclair la traverse, la fige, et elle garde la vibration prisonnière. "
                             "Mélangée à l'obsidienne, elle se presse comme une cire. Le son qu'on y grave ne s'efface plus.$B$B"
                             "C'est avec ça que je fabrique mes reliques. Et mes armes."],
         options=[(BACK, 900030)]),
    dict(menu=900032, texts=["Toute arme a une note, même la tienne. Elle est juste... fausse. Je peux l'accorder sur la vibration du "
                             "Colosse, pour qu'elle morde dans sa peau au lieu de glisser dessus. Mais il me faudra des matériaux qu'on ne "
                             "trouve pas dans le bourg.$B$BGagne d'abord la confiance de Noctavéda. Ensuite, on parlera forge."],
         options=[(BACK, 900030)]),
    dict(menu=900033, texts=["Co-fondateur de Reads Records. Tisseur d'échos. Veilleur du Sillon. Chasseur d'ombres, les mauvaises nuits.$B$B"
                             "Noctavéda lit, Liratsu écoute. Moi, je vais chercher ce qui manque, là où personne ne va. Quelqu'un doit "
                             "marcher sous les éclairs pour que les autres restent à la lumière."],
         options=[(BACK, 900030)]),

    # Oswin Paratonnerre (forge)
    dict(menu=900040, texts=["Bienvenue à la Forge Paratonnerre. Ici, on trempe l'acier dans l'eau d'orage : il en ressort plus dur, "
                             "et il chante un peu quand on frappe."],
         options=[('VENDOR', 'Je voudrais voir vos marchandises.'), ('REPAIR', 'Pouvez-vous réparer mon équipement ?'),
                  ('Pourquoi « Paratonnerre » ?', 900041)]),
    dict(menu=900041, texts=["Regarde le toit. La grande tige de fer, là-haut ? Elle attire la foudre loin des maisons. Chaque éclair qui "
                             "la frappe descend par le câble jusqu'à ma cuve. L'eau d'orage, c'est ça : de la pluie qui a reçu la foudre.$B$B"
                             "Yunnashh vient souvent remplir ses fioles ici. Il dit que mon eau a la meilleure fréquence du bourg. Je le crois sur parole."],
         options=[(BACK, 900040)]),

    # Hesla (auberge) : rumeurs aléatoires
    dict(menu=900050, texts=[
        "Bienvenue à l'Auberge de la Fenêtre Jaune ! La soupe est chaude, la cheminée aussi, et personne ne dort près de la vitre "
        "ouest. Ne demande pas pourquoi.",
        "On raconte que les épouvantails des Vergers changent de place chaque nuit. Le vieux Morris jure qu'il en a vu un regarder vers le bourg.",
        "Un voyageur m'a dit qu'il avait entendu de la musique dans la Faille. De la musique ! Là-bas, où même les corbeaux se taisent.",
        "Liratsu n'est pas descendue de sa tour depuis trois jours. Je lui monte du thé chaque soir. Elle dit toujours « merci, tu "
        "veilles bien », et elle n'a jamais le temps de le boire."],
         options=[('INN', 'Je veux faire de cette auberge mon foyer.'), ('VENDOR', 'Je voudrais à boire et à manger.')]),

    # Éclaireurs (texte de secours si le script Lua est absent)
    dict(menu=900060, texts=["Je... je ne vois plus le faisceau. Le sol chante, il chante sous mes mains..."], options=[]),
]

# Textes utilisés par le script Lua (npc_text)
LUA_TEXTS = [
    (900061, "Merci. Je vois la lumière violette, maintenant. Je rentre au bourg."),
]

# ---------------------------------------------------------------------------
#  PLACEMENTS
#  PNJ / GO : (clé, ancre, (dx, dy, dz), orientation)
#  Groupes de monstres : (clé, ancre, (dx, dy), rayon, nombre, respawn s)
# ---------------------------------------------------------------------------
SPAWN_NPC = [
    ('MARECK', 'bourg', (-30, 10, 0), 0.30),
    ('LIRATSU', 'tour', (2, 2, 0), 3.60),
    ('ONDE', 'tour', (3.2, 0.8, 1.5), 3.60),
    ('NOCTAVEDA', 'sanctuaire', (2, -1.5, 0), 2.40),
    ('YUNNASHH', 'sanctuaire', (-2, 2, 0), 5.50),
    ('OSWIN', 'forge', (1.5, 1.5, 0), 3.90),
    ('HESLA', 'auberge', (1.5, 1.5, 0), 3.90),
    ('HALRIC', 'faille', (18, 10, 0), 2.0),
    ('VESNA', 'faille', (-14, 20, 0), 4.0),
    ('TOBBEN', 'faille', (22, -16, 0), 1.0),
    ('VAELKORR', 'colosse', (0, 0, 0), 3.14),
    ('PHALANGE_G', 'colosse', (10, 14, 0), 3.14),
    ('PHALANGE_D', 'colosse', (10, -14, 0), 3.14),
    ('SILHOUETTE', 'mistmantle', (45, -35, 0), 2.20),
]

SPAWN_GO = [
    ('LANTERNE_NORD', 'bourg', (35, 0, 0), 0.0),
    ('LANTERNE_LAVOIR', 'bourg', (-25, -30, 0), 0.0),
    ('LANTERNE_CIMETIERE', 'bourg', (5, -45, 0), 0.0),
    ('LONGUEVUE', 'tour', (3, -1.5, 0), 3.6),
    ('RECEPTEUR', 'tour', (-1.5, 3, 0), 3.6),
    ('PHONOGRAPHE', 'sanctuaire', (3, 1, 0), 2.4),
    ('COFFRET', 'sanctuaire', (4, 3, 0), 1.0),
    ('COFFRET', 'sanctuaire', (-3, 4, 0), 2.0),
    ('COFFRET', 'sanctuaire', (-4, -3, 0), 4.0),
    ('COFFRET', 'sanctuaire', (3, -4, 0), 5.0),
    ('COFFRET', 'sanctuaire', (0, 5, 0), 0.5),
    ('BALISE_VERGERS', 'vergers', (8, 8, 0), 0.0),
    ('BALISE_CHEMIN', 'bourg', (-125, 82, 8), 0.0),
    ('BALISE_LAVOIR', 'bourg', (-70, -60, 0), 0.0),
    ('RELIQUAIRE', 'cloitre', (4, 4, 0), 0.0),
]
# GO dispersés : (clé, ancre, (dx, dy), rayon, nombre)
SCATTER_GO = [
    ('ARBRE', 'vergers', (0, 0), 40, 8),
    ('LUMIERE', 'bourg', (0, 0), 22, 6),
]
SCATTER_MOB = [
    ('LOUP', 'vergers', (0, 0), 45, 8, 120),
    ('EPOUVANTAIL', 'vergers', (10, -10), 40, 6, 120),
    ('CULTISTE', 'vergers', (-10, 10), 45, 8, 120),
    ('LOUP', 'bourg', (-125, 82), 20, 4, 120),
    ('OMBRE', 'bourg', (0, -95), 12, 5, 180),
    ('SPECTRE', 'cloitre', (0, 0), 40, 8, 150),
    ('GOLEM', 'cloitre', (8, 8), 35, 6, 150),
    ('GARDIEN', 'cloitre', (-8, -8), 30, 5, 180),
    ('ELEMENTAIRE', 'faille', (0, 0), 45, 8, 180),
    ('ABERRATION', 'faille', (10, -10), 45, 8, 180),
    ('AVANTGARDE', 'faille', (-20, 0), 40, 6, 300),
]
RESPAWN = dict(npc=180, boss=14400, phalange=14400, scout=60, silhouette=60, go=30, chest=60)

# Météo : zones assombries (pluie forte ; le script Lua ajoute l'orage)
WEATHER = {10: 75, 41: 75}
WEATHER_ORIG = {  # valeurs d'origine AzerothCore (restaurées à la désinstallation)
    10: (15, 0, 0, 15, 0, 0, 20, 0, 0, 15, 0, 0),
    41: (15, 0, 0, 5, 0, 0, 15, 0, 0, 15, 0, 0),
}
