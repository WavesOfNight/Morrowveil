# Fiches des PNJ, des monstres et du Colosse

> Fichier **généré** depuis `build/content.py`. Les dialogues sont ceux du SQL (`npc_text`, `gossip_menu_option`).
> Les modèles 3D sont **empruntés** à des créatures existantes du client 3.3.5a : le premier nom trouvé dans ta base est utilisé.

## PNJ du bourg et alliés

### Veilleur Mareck ‹Garde de la Porte› (900001)

Garde à l'entrée du bourg. Enseigne les règles de la nuit (Acte I) et confie les contrats de la Vigile.

| | |
|---|---|
| Niveau | 60 |
| Rang | élite |
| Faction | 35 (amical) |
| Modèle (ordre d'essai) | Watcher Ladimore, Watcher Dodds, Night Watch Guard, Darkshire Guard ; secours : displayId 1288 |
| Équipement | sword, lantern, - (objets « Monster - ... » du client) |
| Position | ancre `bourg` + (-30, 10, 0), orientation 0.3 |

**Dialogue :**

- *Texte :* « La brume monte, <nom>. Tant que les carreaux brûlent jaune, le bourg tient. Quand ils s'éteignent... on ferme les volets et on prie la Vigile. »
- 🔘 « Pourquoi les fenêtres brillent-elles toutes en jaune ? »
  - *Texte :* « Ce n'est pas une mode, <classe>. C'est une règle. La brume violette déteste la lumière chaude. Les anciens disaient que le Colosse confond nos fenêtres avec des yeux ouverts, et qu'il n'ose pas avancer tant qu'on le regarde. Alors on ne dort jamais tous en même temps. Il y a toujours une fenêtre allumée, quelque part dans le bourg. »
  - 🔘 « Revenir. » → menu précédent
- 🔘 « Qu'y a-t-il au-delà des murs ? »
  - *Texte :* « D'abord les Vergers Mourants et le Chemin des Lanternes : des loups chargés de statique, des épouvantails qui bougent quand on ne les regarde pas, et les cultistes de l'Orage Silencieux. Plus loin, le Cloître des Sillons, noyé dans la brume. Puis la Faille des Éclairs Bleus, aux pieds du géant. Et au bout... lui. Vael'Korr. Ne va jamais plus loin que ta lanterne ne peut éclairer. »
  - 🔘 « Revenir. » → menu précédent
- 🔘 « Qui veille sur le bourg ? »
  - *Texte :* « Liratsu tient la tour et les ondes. Noctavéda garde les archives de Reads Records, dans le sanctuaire aux mille bougies. Yunnashh... Yunnashh est partout où l'air grésille. Moi, je garde la porte. Chacun sa lumière. »
  - 🔘 « Revenir. » → menu précédent

### Liratsu ‹La Vigile des Ondes› (900002)

Gardienne de la Tour du Veilleur. Capte les signaux de l'orage, allume les balises, guide les égarés avec sa lanterne spectrale.

| | |
|---|---|
| Niveau | 70 |
| Rang | élite |
| Faction | 35 (amical) |
| Modèle (ordre d'essai) | Vereesa Windrunner, Lady Liadrin, Archmage Modera, Lady Jaina Proudmoore ; secours : displayId 50 |
| Équipement | -, lantern, - (objets « Monster - ... » du client) |
| Position | ancre `tour` + (2, 2, 0), orientation 3.6 |

**Dialogue :**

- *Texte :* « ...ici la Vigile des Ondes. Si tu m'entends, c'est que tu veilles encore. Approche : le signal est meilleur près de la lanterne. »
- 🔘 « Que captez-vous dans l'orage ? »
  - *Texte :* « Des murmures, surtout. Le vent électrique transporte tout : les voix des Vergers, les prières du Cloître, et sous tout ça, le pouls du Colosse. Une basse énorme, lente, régulière. Certaines nuits, il y a autre chose. Une mélodie. Je n'ai jamais réussi à la capter en entier. »
  - 🔘 « Revenir. » → menu précédent
- 🔘 « Parlez-moi de votre luciole. »
  - *Texte :* « Elle s'appelle Onde. Elle est née d'un éclair qui a frappé ma lanterne, il y a trois hivers. Elle ne parle pas, mais elle clignote au rythme du signal. Quand elle s'affole, je sais que le géant se rapproche. Elle t'aime bien, je crois. Elle ne clignote comme ça que pour ceux qui reviennent. »
  - 🔘 « Revenir. » → menu précédent
- 🔘 « Vous ne dormez jamais ? »
  - *Texte :* « Dormir ? Il y a ceux qui veillent tard dans la nuit, derrière les écrans d'orage, et ceux qui comptent sur eux pour se réveiller le matin. J'ai choisi mon camp. Et puis on n'est jamais vraiment seul à veiller. Il y a toujours quelqu'un, quelque part, sur la même fréquence que toi. »
  - 🔘 « Revenir. » → menu précédent

### Archiviste Noctavéda ‹Maître des Lectures Nocturnes› (900003)

Conservateur en chef du Sanctuaire Reads Records. Lit chaque nuit les chroniques interdites qui tiennent le sceau.

| | |
|---|---|
| Niveau | 70 |
| Rang | élite |
| Faction | 35 (amical) |
| Modèle (ordre d'essai) | Medivh, Archmage Antonidas, Rhonin, Khadgar, Lord Ello Ebonlock ; secours : displayId 1288 |
| Équipement | book, candle, - (objets « Monster - ... » du client) |
| Position | ancre `sanctuaire` + (2, -1.5, 0), orientation 2.4 |

**Dialogue :**

- *Texte :* « Chut. Chaque sillon de cette pièce est une mémoire, <nom>. Parle bas, ou parle en musique. »
- 🔘 « Qu'est-ce que Reads Records ? »
  - *Texte :* « Un label, disaient les fondateurs. Un ordre, disent ceux qui nous craignent. Une bibliothèque qui chante, dis-je. Nous gravons sur des Cylindres de Cire Noire, des Disques d'Obsidienne et des Grimoires Sonores tout ce que la nuit voudrait effacer. Les Archives des Sillons Sombres. Tant qu'un disque tourne, ce qu'il contient n'est pas tout à fait mort. »
  - 🔘 « Revenir. » → menu précédent
- 🔘 « Comment le sceau tient-il le Colosse à distance ? »
  - *Texte :* « Par la lecture. Chaque nuit, je lis à voix basse les chroniques interdites, et le sceau se resserre d'un tour. Si je m'arrête une seule nuit, le Colosse fait un pas. Si je m'arrête trois nuits... tu as vu ses doigts sur les falaises ? C'est pour ça que les bougies sont jaunes. Une lumière chaude, pour une voix qui ne doit pas trembler. »
  - 🔘 « Revenir. » → menu précédent
- 🔘 « Puis-je assister à une lecture ? »
  - *Texte :* « Les lectures nocturnes ont lieu régulièrement, ici même. Reste près des pupitres quand les bougies vacillent : tu entendras les murmures, et le sillon te laissera un peu de sa force. Mais n'écoute jamais un disque fêlé seul. Jamais. »
  - 🔘 « Revenir. » → menu précédent

### Yunnashh ‹Le Tisseur d'Échos› (900004)

Co-architecte de Reads Records, alchimiste sonore et chasseur d'ombres. Récolte la résine d'orage, presse les disques et accorde les armes.

| | |
|---|---|
| Niveau | 70 |
| Rang | élite |
| Faction | 35 (amical) |
| Modèle (ordre d'essai) | Koltira Deathweaver, Halduron Brightwing, Thassarian, Nightbane Shadow Weaver ; secours : displayId 203 |
| Équipement | dagger, vial, - (objets « Monster - ... » du client) |
| Position | ancre `sanctuaire` + (-2, 2, 0), orientation 5.5 |

**Dialogue :**

- *Texte :* « Tu sens ça ? L'air grésille. Quelque chose cherche la bonne fréquence, ce soir. »
- 🔘 « Qu'est-ce que la résine d'orage ? »
  - *Texte :* « La sève des arbres foudroyés. L'éclair la traverse, la fige, et elle garde la vibration prisonnière. Mélangée à l'obsidienne, elle se presse comme une cire. Le son qu'on y grave ne s'efface plus. C'est avec ça que je fabrique mes reliques. Et mes armes. »
  - 🔘 « Revenir. » → menu précédent
- 🔘 « Pouvez-vous accorder mon arme ? »
  - *Texte :* « Toute arme a une note, même la tienne. Elle est juste... fausse. Je peux l'accorder sur la vibration du Colosse, pour qu'elle morde dans sa peau au lieu de glisser dessus. Mais il me faudra des matériaux qu'on ne trouve pas dans le bourg. Gagne d'abord la confiance de Noctavéda. Ensuite, on parlera forge. »
  - 🔘 « Revenir. » → menu précédent
- 🔘 « Qui êtes-vous vraiment ? »
  - *Texte :* « Co-fondateur de Reads Records. Tisseur d'échos. Veilleur du Sillon. Chasseur d'ombres, les mauvaises nuits. Noctavéda lit, Liratsu écoute. Moi, je vais chercher ce qui manque, là où personne ne va. Quelqu'un doit marcher sous les éclairs pour que les autres restent à la lumière. »
  - 🔘 « Revenir. » → menu précédent

### Oswin Paratonnerre ‹La Forge Paratonnerre› (900005)

Forgeron du bourg. Trempe l'acier dans l'eau d'orage. Vend, répare, et fournit la Fiole d'Eau d'Orage.

| | |
|---|---|
| Niveau | 55 |
| Rang | normal |
| Faction | 35 (amical) |
| Modèle (ordre d'essai) | Smith Argus ; secours : displayId 1288 |
| Équipement | hammer, -, - (objets « Monster - ... » du client) |
| Position | ancre `forge` + (1.5, 1.5, 0), orientation 3.9 |

**Dialogue :**

- *Texte :* « Bienvenue à la Forge Paratonnerre. Ici, on trempe l'acier dans l'eau d'orage : il en ressort plus dur, et il chante un peu quand on frappe. »
- 🔘 « Je voudrais voir vos marchandises. » → marchand
- 🔘 « Pouvez-vous réparer mon équipement ? » → réparation
- 🔘 « Pourquoi « Paratonnerre » ? »
  - *Texte :* « Regarde le toit. La grande tige de fer, là-haut ? Elle attire la foudre loin des maisons. Chaque éclair qui la frappe descend par le câble jusqu'à ma cuve. L'eau d'orage, c'est ça : de la pluie qui a reçu la foudre. Yunnashh vient souvent remplir ses fioles ici. Il dit que mon eau a la meilleure fréquence du bourg. Je le crois sur parole. »
  - 🔘 « Revenir. » → menu précédent

### Hesla ‹L'Auberge de la Fenêtre Jaune› (900006)

Aubergiste. Pierre de foyer, repas chauds, rumeurs (texte aléatoire).

| | |
|---|---|
| Niveau | 45 |
| Rang | normal |
| Faction | 35 (amical) |
| Modèle (ordre d'essai) | Innkeeper Allison, Innkeeper Farley, Innkeeper Trelayne ; secours : displayId 1288 |
| Équipement | mug, -, - (objets « Monster - ... » du client) |
| Position | ancre `auberge` + (1.5, 1.5, 0), orientation 3.9 |

**Dialogue :**

- *Texte (variante 1/4) :* « Bienvenue à l'Auberge de la Fenêtre Jaune ! La soupe est chaude, la cheminée aussi, et personne ne dort près de la vitre ouest. Ne demande pas pourquoi. »
- *Texte (variante 2/4) :* « On raconte que les épouvantails des Vergers changent de place chaque nuit. Le vieux Morris jure qu'il en a vu un regarder vers le bourg. »
- *Texte (variante 3/4) :* « Un voyageur m'a dit qu'il avait entendu de la musique dans la Faille. De la musique ! Là-bas, où même les corbeaux se taisent. »
- *Texte (variante 4/4) :* « Liratsu n'est pas descendue de sa tour depuis trois jours. Je lui monte du thé chaque soir. Elle dit toujours « merci, tu veilles bien », et elle n'a jamais le temps de le boire. »
- 🔘 « Je veux faire de cette auberge mon foyer. » → lier la pierre de foyer
- 🔘 « Je voudrais à boire et à manger. » → marchand

### Onde ‹Luciole de Liratsu› (900007)

Familier lumineux de Liratsu. Clignote au rythme du signal.

| | |
|---|---|
| Niveau | 1 |
| Rang | normal |
| Faction | 35 (amical) |
| Modèle (ordre d'essai) | %Wisp% ; secours : displayId 11686 |
| Échelle | 0.8 |
| Position | ancre `tour` + (3.2, 0.8, 1.5), orientation 3.6 |

### Éclaireur Halric ‹Garde du Bourg› (900010)

Éclaireur perdu dans la Faille (quête 8).

| | |
|---|---|
| Niveau | 45 |
| Rang | normal |
| Faction | 35 (amical) |
| Modèle (ordre d'essai) | Watcher Ladimore, Watcher Dodds, Night Watch Guard, Darkshire Guard ; secours : displayId 1288 |
| Équipement | sword, torch, - (objets « Monster - ... » du client) |
| Position | ancre `faille` + (18, 10, 0), orientation 2.0 |

**Dialogue :**

- *Texte :* « Je... je ne vois plus le faisceau. Le sol chante, il chante sous mes mains... »

### Éclaireuse Vesna ‹Garde du Bourg› (900011)

Éclaireuse perdue dans la Faille (quête 8).

| | |
|---|---|
| Niveau | 45 |
| Rang | normal |
| Faction | 35 (amical) |
| Modèle (ordre d'essai) | Watcher Paige, Commander Althea Ebonlock, Watcher Ladimore, Watcher Dodds, Night Watch Guard, Darkshire Guard ; secours : displayId 1288 |
| Équipement | dagger, torch, - (objets « Monster - ... » du client) |
| Position | ancre `faille` + (-14, 20, 0), orientation 4.0 |

**Dialogue :**

- *Texte :* « Je... je ne vois plus le faisceau. Le sol chante, il chante sous mes mains... »

### Éclaireur Tobben ‹Garde du Bourg› (900012)

Éclaireur perdu dans la Faille (quête 8).

| | |
|---|---|
| Niveau | 45 |
| Rang | normal |
| Faction | 35 (amical) |
| Modèle (ordre d'essai) | Watcher Ladimore, Watcher Dodds, Night Watch Guard, Darkshire Guard ; secours : displayId 1288 |
| Équipement | sword, torch, - (objets « Monster - ... » du client) |
| Position | ancre `faille` + (22, -16, 0), orientation 1.0 |

**Dialogue :**

- *Texte :* « Je... je ne vois plus le faisceau. Le sol chante, il chante sous mes mains... »

## Monstres des strates

### Loup de Statique (900100)

Strate 2. Loup chargé de statique (Bouclier de foudre permanent).

| | |
|---|---|
| Niveau | 16-21 |
| Rang | normal |
| Faction | 14 (hostile) |
| Modèle (ordre d'essai) | Black Ravager ; secours : displayId 741 |
| Aura permanente | sort 324 (Bouclier de foudre) |

### Épouvantail Animé (900101)

Strate 2. Bouge quand on ne le regarde pas. Terrorise sa cible.

| | |
|---|---|
| Niveau | 17-23 |
| Rang | normal |
| Faction | 14 (hostile) |
| Modèle (ordre d'essai) | Harvest Watcher, Rusty Harvest Golem, Harvest Golem, Harvest Reaper ; secours : displayId 1693 |
| Capacités (Lua) | sort 5782 toutes les 18-26 s (victim) |

### Cultiste de l'Orage Silencieux (900102)

Strate 2. Lance la foudre et des sorts d'ombre.

| | |
|---|---|
| Niveau | 19-26 |
| Rang | normal |
| Faction | 14 (hostile) |
| Modèle (ordre d'essai) | Twilight Disciple, Defias Night Blade, Nightbane Shadow Weaver ; secours : displayId 203 |
| Capacités (Lua) | sort 915 toutes les 6-9 s (victim), sort 970 toutes les 15-20 s (random) |

### Spectre Acoustique (900103)

Strate 3. Écho d'un chant ancien ; hurle et fait fuir.

| | |
|---|---|
| Niveau | 31-37 |
| Rang | normal |
| Faction | 14 (hostile) |
| Modèle (ordre d'essai) | Restless Shade, Spectral Tutor, Wailing Spirit, %Spectre%, %Shade% ; secours : displayId 203 |
| Capacités (Lua) | sort 8122 toutes les 24-32 s (self), sort 2767 toutes les 12-16 s (random) |

### Golem de Cire Noire (900104)

Strate 3. Gardien de cire et de pierre ; coup de tonnerre.

| | |
|---|---|
| Niveau | 33-40 |
| Rang | normal |
| Faction | 14 (hostile) |
| Modèle (ordre d'essai) | Obsidian Sentinel, Stone Keeper, Stone Golem, %Golem% ; secours : displayId 1693 |
| Capacités (Lua) | sort 8205 toutes les 14-20 s (self) |

### Gardien Corrompu du Cloître (900105)

Strate 3. Ancien gardien des presses ; garde le Disque de Cendre.

| | |
|---|---|
| Niveau | 38-44 |
| Rang | normal |
| Faction | 14 (hostile) |
| Modèle (ordre d'essai) | Scarlet Monk, Skeletal Guardian, Scarlet Defender, Skeletal Warrior ; secours : displayId 203 |
| Capacités (Lua) | sort 7641 toutes les 7-10 s (victim) |

### Élémentaire d'Orage Primordial (900106)

Strate 4. Foudre et chaîne d'éclairs.

| | |
|---|---|
| Niveau | 45-51 |
| Rang | normal |
| Faction | 14 (hostile) |
| Modèle (ordre d'essai) | Tempest Minion, Thundering Exile, Lightning Elemental, %Air Elemental%, %Storm% ; secours : displayId 1693 |
| Capacités (Lua) | sort 10392 toutes les 6-8 s (victim), sort 10605 toutes les 14-18 s (random) |
| Aura permanente | sort 324 (Bouclier de foudre) |

### Aberration de Mousse-Foudre (900107)

Strate 4. Mousse vivante parcourue d'éclairs ; enracine ses proies.

| | |
|---|---|
| Niveau | 46-53 |
| Rang | normal |
| Faction | 14 (hostile) |
| Modèle (ordre d'essai) | Bog Lord, Bog Beast, %Bog%, %Moss% ; secours : displayId 1693 |
| Capacités (Lua) | sort 5196 toutes les 15-20 s (victim) |
| Aura permanente | sort 324 (Bouclier de foudre) |

### Avant-garde du Colosse (900108)

Strate 4 (élite). Garde rapprochée du géant ; porte le Disque d'Orage.

| | |
|---|---|
| Niveau | 52-57 |
| Rang | élite |
| Faction | 14 (hostile) |
| Modèle (ordre d'essai) | Cliff Giant, Mountain Giant, Stone Giant, %Giant% ; secours : displayId 1693 |
| Échelle | 0.9 |
| Capacités (Lua) | sort 20549 toutes les 15-20 s (self), sort 12294 toutes les 9-12 s (victim) |

### Ombre Électrique (900109)

Acte II. Frappe aux fenêtres pendant la Lecture Interdite.

| | |
|---|---|
| Niveau | 18-24 |
| Rang | normal |
| Faction | 14 (hostile) |
| Modèle (ordre d'essai) | Voidwalker Minion, Restless Shade, %Voidwalker%, %Shade% ; secours : displayId 203 |
| Capacités (Lua) | sort 915 toutes les 5-7 s (victim) |

## Le Colosse

### Vael'Korr ‹Le Colosse aux Veines d'Orage› (900200)

World boss (Acte IV). Enraciné dans la Faille, ses phalanges agrippent les falaises.

| | |
|---|---|
| Niveau | 83 (niveau max + 3) |
| Rang | boss |
| Faction | 14 (hostile) |
| Modèle (ordre d'essai) | Emalon the Storm Watcher, Runic Colossus, Kologarn, Thorim, Archavon the Stone Watcher, Gruul the Dragonkiller, %Giant% ; secours : displayId 1693 |
| Échelle | 2.2 |
| Position | ancre `colosse` + (0, 0, 0), orientation 3.14 |

### Phalange Gauche du Colosse (900201)

Bras gauche du Colosse (élite, enraciné).

| | |
|---|---|
| Niveau | 82 (niveau max + 2) |
| Rang | élite |
| Faction | 14 (hostile) |
| Modèle (ordre d'essai) | Left Arm, Kologarn, %Giant% ; secours : displayId 1693 |
| Échelle | 1.4 |
| Position | ancre `colosse` + (10, 14, 0), orientation 3.14 |

### Phalange Droite du Colosse (900202)

Bras droit du Colosse (compte comme Phalange pour la quête finale).

| | |
|---|---|
| Niveau | 82 (niveau max + 2) |
| Rang | élite |
| Faction | 14 (hostile) |
| Modèle (ordre d'essai) | Right Arm, Kologarn, %Giant% ; secours : displayId 1693 |
| Échelle | 1.4 |
| Position | ancre `colosse` + (10, -14, 0), orientation 3.14 |

### Fragment d'Orage (900203)

Invoqué par Vael'Korr à 66 % et 33 % de vie.

| | |
|---|---|
| Niveau | 80 |
| Rang | normal |
| Faction | 14 (hostile) |
| Modèle (ordre d'essai) | Tempest Minion, %Air Elemental% ; secours : displayId 203 |

### Vael'Korr ‹Celui qui Regarde le Bourg› (900290)

Silhouette inattaquable du Colosse à l'horizon, visible depuis le bourg.

| | |
|---|---|
| Niveau | 83 |
| Rang | normal |
| Faction | 35 (amical) |
| Modèle (ordre d'essai) | Emalon the Storm Watcher, Runic Colossus, Kologarn, Thorim, Archavon the Stone Watcher, Gruul the Dragonkiller, %Giant% ; secours : displayId 1693 |
| Échelle | 5.0 |
| Position | ancre `mistmantle` + (45, -35, 0), orientation 2.2 |
