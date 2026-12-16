# Carte, coordonnées et identifiants

> Fichier **généré** depuis `build/content.py`.

## Ancres de position

Chaque PNJ, monstre et objet est placé **relativement à une ancre**. Le SQL cherche l'ancre dans ta base
(téléport `game_tele` ou PNJ blizzlike par son nom). S'il ne la trouve pas, il utilise les coordonnées de secours
et le signale dans le rapport. Carte 0 (Royaumes de l'Est).

| Ancre | Source cherchée | Secours (x, y, z) | Rôle |
|---|---|---|---|
| `bourg` | tele `Darkshire` | -10573.0, -1182.51, 28.0148 | Strate 1 : Bourg de Cendre-Lueur (Sombre-Comté) |
| `tour` | PNJ « Commander Althea Ebonlock », PNJ « Lord Ello Ebonlock », PNJ « Clerk Daltry » | bourg + (12, -8) | Tour du Veilleur (Liratsu) |
| `sanctuaire` | PNJ « Madame Eva » | bourg + (-12, -18) | Sanctuaire Reads Records |
| `auberge` | PNJ « Innkeeper Trelayne », PNJ « Tavernkeep Smitts » | bourg + (-5, 25) | Auberge de la Fenêtre Jaune |
| `forge` | PNJ « Gavin Gnarltree », PNJ « Morg Gnarltree », PNJ « Matt Johnson » | bourg + (20, 15) | Forge Paratonnerre |
| `vergers` | tele `TheRottingOrchard` | -11028.6, -883.618, 61.4453 | Strate 2 : Vergers Mourants |
| `cloitre` | tele `RavenHillCemetery`, tele `RavenHill` | -10526.7, 295.889, 31.0954 | Strate 3 : Cloître des Sillons |
| `faille` | tele `DeadwindPass` | -10438.8, -1932.75, 104.617 | Strate 4 : Faille des Éclairs Bleus |
| `colosse` | tele `DeadwindRavine` | -10811.7, -1859.29, 114.868 | Strate 5 : Ascension du Colosse (Vael'Korr) |
| `mistmantle` | tele `ManorMistmantle` | -10342.5, -1250.62, 35.3013 | Silhouette du Colosse à l'horizon |

## Téléports MJ

| Commande | Lieu |
|---|---|
| `.tele MvBourg` | Strate 1 : Bourg de Cendre-Lueur (Sombre-Comté) |
| `.tele MvTour` | Tour du Veilleur (Liratsu) |
| `.tele MvSanctuaire` | Sanctuaire Reads Records |
| `.tele MvVergers` | Strate 2 : Vergers Mourants |
| `.tele MvCloitre` | Strate 3 : Cloître des Sillons |
| `.tele MvFaille` | Strate 4 : Faille des Éclairs Bleus |
| `.tele MvColosse` | Strate 5 : Ascension du Colosse (Vael'Korr) |

## Identifiants réservés

Plage : **900000 à 909999** dans toutes les tables.

| ID | Type | Nom |
|---|---|---|
| 900001 | créature | Veilleur Mareck |
| 900002 | créature | Liratsu |
| 900003 | créature | Archiviste Noctavéda |
| 900004 | créature | Yunnashh |
| 900005 | créature | Oswin Paratonnerre |
| 900006 | créature | Hesla |
| 900007 | créature | Onde |
| 900010 | créature | Éclaireur Halric |
| 900011 | créature | Éclaireuse Vesna |
| 900012 | créature | Éclaireur Tobben |
| 900100 | créature | Loup de Statique |
| 900101 | créature | Épouvantail Animé |
| 900102 | créature | Cultiste de l'Orage Silencieux |
| 900103 | créature | Spectre Acoustique |
| 900104 | créature | Golem de Cire Noire |
| 900105 | créature | Gardien Corrompu du Cloître |
| 900106 | créature | Élémentaire d'Orage Primordial |
| 900107 | créature | Aberration de Mousse-Foudre |
| 900108 | créature | Avant-garde du Colosse |
| 900109 | créature | Ombre Électrique |
| 900200 | créature | Vael'Korr |
| 900201 | créature | Phalange Gauche du Colosse |
| 900202 | créature | Phalange Droite du Colosse |
| 900203 | créature | Fragment d'Orage |
| 900290 | créature | Vael'Korr |
| 900300 | créature | Lecture Interdite menée à son terme |
| 900010 | objet de jeu (cliquable) | Lanterne de la Porte Nord |
| 900011 | objet de jeu (cliquable) | Lanterne du Lavoir |
| 900012 | objet de jeu (cliquable) | Lanterne du Vieux Cimetière |
| 900020 | objet de jeu (cliquable) | Longue-Vue d'Éther |
| 900021 | objet de jeu (cliquable) | Récepteur d'Ondes |
| 900025 | objet de jeu (coffre) | Coffret d'Archives |
| 900026 | objet de jeu (cliquable) | Phonographe Runique |
| 900030 | objet de jeu (cliquable) | Balise Relais des Vergers |
| 900031 | objet de jeu (cliquable) | Balise Relais du Chemin des Lanternes |
| 900032 | objet de jeu (cliquable) | Balise Relais du Lavoir Noir |
| 900040 | objet de jeu (coffre) | Arbre Foudroyé |
| 900050 | objet de jeu (coffre) | Reliquaire des Sillons |
| 900060 | objet de jeu (décor) | Lanterne Chaude |
| 900000 | objet | Cylindre de Cire Fêlé |
| 900001 | objet | Résine d'Éclair Bleu |
| 900002 | objet | Fragment d'Obsidienne |
| 900003 | objet | Cire Noire Résonnante |
| 900004 | objet | Fil de Sillon |
| 900005 | objet | Disque de Cendre |
| 900006 | objet | Disque de Brume |
| 900007 | objet | Disque d'Orage |
| 900100 | objet | Lanterne de Veilleur |
| 900101 | objet | Pendentif des Ondes |
| 900102 | objet | Gants d'Archiviste |
| 900103 | objet | Brassards de Veille |
| 900104 | objet | Ceinture du Sillon |
| 900110 | objet | Disque de Protection de Yunnashh |
| 900111 | objet | Bague de Fréquence Pirate |
| 900116 | objet | Chevalière du Signal Volé |
| 900112 | objet | Capuche du Lecteur Interdit |
| 900113 | objet | Épaulières de l'Orage Muet |
| 900114 | objet | Cape des Sillons Sombres |
| 900115 | objet | Mantelet de Veilleur Nocturne |
| 900120 | objet | Lame Veinée d'Orage |
| 900121 | objet | Bâton des Fréquences Sombres |
| 900122 | objet | Croc d'Éclair |
| 900123 | objet | Marteau Paratonnerre |
| 900130 | objet | Faisceau de Liratsu |
| 900131 | objet | Talisman du Faisceau Violet |
| 900132 | objet | Sceau des Trois Disques |
| 900133 | objet | Anneau du Dernier Sillon |
| 900140 | objet | Lame des Veines d'Orage |
| 900141 | objet | Archive Vivante de Reads Records |
| 900142 | objet | Écho de Vael'Korr |
| 900143 | objet | Écran d'Orage de Yunnashh |
| 900150 | objet | Éclat de Veine d'Orage |
| 900151 | objet | Fiole d'Eau d'Orage |
| 900001 | quête | Tant que brûlent les carreaux |
| 900002 | quête | La Voix dans la Tour |
| 900003 | quête | Les Archives de Reads Records |
| 900004 | quête | Le Sillon de Yunnashh |
| 900005 | quête | Fréquence Pirate dans l'Orage |
| 900006 | quête | La Lecture Interdite |
| 900007 | quête | Veines de Mousse et de Foudre |
| 900008 | quête | L'Écho de Liratsu |
| 900009 | quête | Le Dernier Enregistrement de Noctavéda |
| 900010 | quête | Celui qui Regarde le Bourg |
| 900011 | quête | Contrat de la Vigile : les Vergers |
| 900012 | quête | Contrat de la Vigile : le Cloître |
| 900013 | quête | Contrat de la Vigile : la Faille |
| 900001 | gossip / npc_text | menu de dialogue |
| 900002 | gossip / npc_text | menu de dialogue |
| 900003 | gossip / npc_text | menu de dialogue |
| 900004 | gossip / npc_text | menu de dialogue |
| 900010 | gossip / npc_text | menu de dialogue |
| 900011 | gossip / npc_text | menu de dialogue |
| 900012 | gossip / npc_text | menu de dialogue |
| 900013 | gossip / npc_text | menu de dialogue |
| 900020 | gossip / npc_text | menu de dialogue |
| 900021 | gossip / npc_text | menu de dialogue |
| 900022 | gossip / npc_text | menu de dialogue |
| 900023 | gossip / npc_text | menu de dialogue |
| 900030 | gossip / npc_text | menu de dialogue |
| 900031 | gossip / npc_text | menu de dialogue |
| 900032 | gossip / npc_text | menu de dialogue |
| 900033 | gossip / npc_text | menu de dialogue |
| 900040 | gossip / npc_text | menu de dialogue |
| 900041 | gossip / npc_text | menu de dialogue |
| 900050 | gossip / npc_text | menu de dialogue |
| 900060 | gossip / npc_text | menu de dialogue |

## Placements

| Élément | Ancre | Décalage / dispersion |
|---|---|---|
| Veilleur Mareck | `bourg` | (-30, 10, 0) |
| Liratsu | `tour` | (2, 2, 0) |
| Onde | `tour` | (3.2, 0.8, 1.5) |
| Archiviste Noctavéda | `sanctuaire` | (2, -1.5, 0) |
| Yunnashh | `sanctuaire` | (-2, 2, 0) |
| Oswin Paratonnerre | `forge` | (1.5, 1.5, 0) |
| Hesla | `auberge` | (1.5, 1.5, 0) |
| Éclaireur Halric | `faille` | (18, 10, 0) |
| Éclaireuse Vesna | `faille` | (-14, 20, 0) |
| Éclaireur Tobben | `faille` | (22, -16, 0) |
| Vael'Korr | `colosse` | (0, 0, 0) |
| Phalange Gauche du Colosse | `colosse` | (10, 14, 0) |
| Phalange Droite du Colosse | `colosse` | (10, -14, 0) |
| Vael'Korr | `mistmantle` | (45, -35, 0) |
| Loup de Statique x8 | `vergers` | centre (0, 0), rayon 45 m, respawn 120 s |
| Épouvantail Animé x6 | `vergers` | centre (10, -10), rayon 40 m, respawn 120 s |
| Cultiste de l'Orage Silencieux x8 | `vergers` | centre (-10, 10), rayon 45 m, respawn 120 s |
| Loup de Statique x4 | `bourg` | centre (-125, 82), rayon 20 m, respawn 120 s |
| Ombre Électrique x5 | `bourg` | centre (0, -95), rayon 12 m, respawn 180 s |
| Spectre Acoustique x8 | `cloitre` | centre (0, 0), rayon 40 m, respawn 150 s |
| Golem de Cire Noire x6 | `cloitre` | centre (8, 8), rayon 35 m, respawn 150 s |
| Gardien Corrompu du Cloître x5 | `cloitre` | centre (-8, -8), rayon 30 m, respawn 180 s |
| Élémentaire d'Orage Primordial x8 | `faille` | centre (0, 0), rayon 45 m, respawn 180 s |
| Aberration de Mousse-Foudre x8 | `faille` | centre (10, -10), rayon 45 m, respawn 180 s |
| Avant-garde du Colosse x6 | `faille` | centre (-20, 0), rayon 40 m, respawn 300 s |
| Lanterne de la Porte Nord | `bourg` | (35, 0, 0) |
| Lanterne du Lavoir | `bourg` | (-25, -30, 0) |
| Lanterne du Vieux Cimetière | `bourg` | (5, -45, 0) |
| Longue-Vue d'Éther | `tour` | (3, -1.5, 0) |
| Récepteur d'Ondes | `tour` | (-1.5, 3, 0) |
| Phonographe Runique | `sanctuaire` | (3, 1, 0) |
| Coffret d'Archives | `sanctuaire` | (4, 3, 0) |
| Coffret d'Archives | `sanctuaire` | (-3, 4, 0) |
| Coffret d'Archives | `sanctuaire` | (-4, -3, 0) |
| Coffret d'Archives | `sanctuaire` | (3, -4, 0) |
| Coffret d'Archives | `sanctuaire` | (0, 5, 0) |
| Balise Relais des Vergers | `vergers` | (8, 8, 0) |
| Balise Relais du Chemin des Lanternes | `bourg` | (-125, 82, 8) |
| Balise Relais du Lavoir Noir | `bourg` | (-70, -60, 0) |
| Reliquaire des Sillons | `cloitre` | (4, 4, 0) |
| Arbre Foudroyé x8 | `vergers` | centre (0, 0), rayon 40 m |
| Lanterne Chaude x6 | `bourg` | centre (0, 0), rayon 22 m |
