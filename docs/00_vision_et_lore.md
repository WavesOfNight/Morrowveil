# Morrowveil : vision et lore

## L'image de départ

Un village dont toutes les fenêtres brillent d'un jaune chaud, une tour de pierre allumée, et au-dessus des collines un colosse de mousse noire parcouru d'éclairs bleus et violets. Le ciel est violet et orageux, la brume ne se lève jamais, et la nuit ne finit pas. Le village est un refuge : dehors, tout est dangereux.

Ce qu'on en garde dans le jeu :

| Élément de l'image | Comment il est rendu |
|---|---|
| Nuit permanente | Le script envoie au client une heure de nuit (23 h 30) dans les zones sombres, renvoyée toutes les 5 minutes. |
| Orage, éclairs bleus | Cycle météo forcé : orage avec éclairs, pluie forte, pluie noire (2 minutes par étape), et `game_weather` à 75 % de pluie. |
| Brume violette, murmures | Murmures violets et transmissions de Liratsu, au hasard, dans les zones sombres. |
| Fenêtres jaunes | Lanternes chaudes autour du bourg, lanternes de quête à rallumer, auberge de la Fenêtre Jaune. |
| Tour de pierre allumée | Tour du Veilleur (Liratsu), dans la mairie de Sombre-Comté. |
| Le colosse à l'horizon | Silhouette géante de Vael'Korr (échelle 5, visible de très loin) au manoir Mantebrume, qui « regarde » le bourg. |
| Ciel violet | Impossible côté serveur : il faut un patch client (voir `01_architecture.md`). |

## L'ordre de Reads Records

Reads Records est un label devenu ordre : les **Archives des Sillons Sombres**. Ses membres gravent ce que la nuit voudrait effacer (prophéties, berceuses, noms des disparus) sur des **Cylindres de Cire Noire**, des **Disques d'Obsidienne** et des **Grimoires Sonores**. Une ancienne chapelle du bourg est devenue leur sanctuaire. Chaque nuit, une lecture à voix basse resserre le sceau qui tient le Colosse à distance.

Le secret de l'ordre : le Colosse n'est pas venu détruire le bourg. Il a été endormi, il y a des siècles, par une **berceuse** gravée sur trois disques maîtres (**Cendre**, **Brume**, **Orage**). Il revient pour l'entendre une dernière fois.

## Les trois hommages

### Liratsu, la Vigile des Ondes

Gardienne de la Tour du Veilleur. Elle capte les fréquences de l'orage et le pouls du Colosse, allume les balises et guide les égarés avec sa lanterne. Sa luciole, **Onde**, est née d'un éclair qui a frappé sa lanterne et clignote au rythme du signal. Elle veille pour « ceux qui veillent tard derrière les écrans d'orage ». Ses messages radio passent dans le chat de tous ceux qui sont dans les zones sombres.
Elle donne : *La Voix dans la Tour*, *Fréquence Pirate dans l'Orage*, *L'Écho de Liratsu* et la quête finale.

### Archiviste Noctavéda, Maître des Lectures Nocturnes

Conservateur en chef du sanctuaire aux mille bougies. Il lit les chroniques interdites qui tiennent le sceau. Ses **lectures nocturnes** (toutes les 15 minutes, si quelqu'un écoute) donnent la Bénédiction des rois. C'est lui qui ose la **Lecture Interdite**.
Il donne : *Les Archives de Reads Records*, *La Lecture Interdite*, *Le Dernier Enregistrement de Noctavéda* et la quête finale.

### Yunnashh, le Tisseur d'Échos (le Veilleur du Sillon)

Co-fondateur de Reads Records, alchimiste sonore et chasseur d'ombres. Il récolte la résine des arbres foudroyés, presse les disques de protection et accorde les armes sur la vibration du Colosse.
Il donne : *Le Sillon de Yunnashh*, *Veines de Mousse et de Foudre*, il clôt *La Lecture Interdite*, et il donne aussi la quête finale.

### Les autres habitants

- **Veilleur Mareck** garde la porte. Il enseigne les règles de la nuit et confie les contrats quotidiens de la Vigile.
- **Oswin Paratonnerre** tient la forge. Il trempe l'acier dans l'eau d'orage, vend, répare et propose la Fiole d'Eau d'Orage.
- **Hesla** tient l'Auberge de la Fenêtre Jaune : pierre de foyer, repas et rumeurs (un texte au hasard à chaque visite).
- **Halric, Vesna et Tobben** sont des éclaireurs perdus dans la Faille, à secourir à la quête 8.

## Les cinq strates

| Strate | Lieu (fiction) | Lieu réel (Royaumes de l'Est) | Niveaux | Dangers |
|---|---|---|---|---|
| 1 | **Bourg de Cendre-Lueur** : Tour du Veilleur, Sanctuaire Reads Records, Forge Paratonnerre, Auberge de la Fenêtre Jaune | Sombre-Comté (Bois de la Pénombre) | 1-15 | Aucun dans la lumière |
| 2 | **Vergers Mourants et Chemin des Lanternes** | Verger pourrissant et ses abords | 15-30 | Loups de statique, épouvantails animés, cultistes de l'Orage Silencieux |
| 3 | **Cloître des Sillons** (ruines de l'ancien studio) | Cimetière de la Colline-aux-Corbeaux | 30-45 | Spectres acoustiques, golems de cire noire, gardiens corrompus |
| 4 | **Faille des Éclairs Bleus** | Défilé de Deuillevent | 45-58 | Élémentaires d'orage, aberrations de mousse-foudre, avant-garde du Colosse (élites) |
| 5 | **Ascension du Colosse** | Ravin de Deuillevent | Niveau max (60 ou 80) | **Vael'Korr**, ses deux phalanges et les fragments d'orage |

## La chaîne de quêtes (10 quêtes, 4 actes, plus 3 contrats)

| Acte | Quête | Donneur | En bref |
|---|---|---|---|
| I | 1. Tant que brûlent les carreaux | Mareck | Rallumer 3 lanternes du périmètre |
| I | 2. La Voix dans la Tour | Liratsu | Longue-Vue d'Éther, puis Récepteur d'Ondes |
| I | 3. Les Archives de Reads Records | Noctavéda | 4 cylindres de cire, puis la première lecture au phonographe |
| II | 4. Le Sillon de Yunnashh | Yunnashh | Résine d'éclair et fragments d'obsidienne : disque de protection |
| II | 5. Fréquence Pirate dans l'Orage | Liratsu | 3 balises relais : une mélodie sous le grondement |
| II | 6. La Lecture Interdite | Noctavéda → Yunnashh | Tenir le sanctuaire pendant 3 vagues d'Ombres Électriques |
| III | 7. Veines de Mousse et de Foudre | Yunnashh | Cire noire et fils de sillon : une arme accordée |
| III | 8. L'Écho de Liratsu | Liratsu | Secourir 3 éclaireurs dans la Faille |
| III | 9. Le Dernier Enregistrement de Noctavéda | Noctavéda | Réunir les disques Cendre, Brume et Orage |
| IV | 10. Celui qui Regarde le Bourg | les trois | Briser les phalanges et vaincre Vael'Korr (groupe ou raid) |
| Contrats | Vergers, Cloître, Faille | Mareck | Quotidiennes de chasse |

Textes complets, dialogues et récompenses : [04_quetes.md](04_quetes.md). Fiches des PNJ : [03_pnj.md](03_pnj.md).

## Vael'Korr, le Colosse aux Veines d'Orage

Un géant de pierre et de mousse, enraciné dans la Faille. Ses phalanges agrippent les falaises pour regarder le bourg. Le combat :

1. **Tant qu'une phalange vit**, le Colosse ne subit que 20 % des dégâts. Les deux phalanges sont des élites enracinées (Choc martial, Coup de tonnerre) : il faut les briser d'abord.
2. **Chaîne d'éclairs** toutes les 12 s sur un joueur au hasard.
3. **Nova de foudre** toutes les 30 s, annoncée 3,5 s avant : il faut s'éloigner.
4. **Foudre des veines** : comme il est enraciné, celui qui le garde de loin (plus de 18 m) est foudroyé toutes les 3 s.
5. **À 66 % et à 33 %**, il libère 4 Fragments d'Orage.
6. **À 20 %**, il entre en rage.
7. **À sa mort**, une annonce passe à tout le serveur et le ciel se calme pendant une heure (pluie légère, plus de regard du Colosse).
