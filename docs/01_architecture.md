# Architecture technique

## Vue d'ensemble

```
build/content.py   ← SOURCE UNIQUE : PNJ, monstres, objets, quêtes, dialogues, placements, météo
      │
      ▼  python build/build.py
sql/cap80/morrowveil_world.sql     installation (niveau max 80)
sql/cap60/morrowveil_world.sql     installation (niveau max 60)
sql/morrowveil_locale_frFR.sql     facultatif : copie des textes dans les tables *_locale
sql/morrowveil_uninstall.sql       désinstallation
sql/manifest.tsv                   colonnes utilisées (vérifiées sur ta base avant installation)
lua_scripts/morrowveil/morrowveil.lua   = identifiants générés + src/lua/*.lua
docs/02_carte_et_ids.md, 03_pnj.md, 04_quetes.md   (générés)
      │
      ▼  deploy/morrowveil.sh (sur le VPS, en root)
conteneur Pterodactyl (docker exec) → fonctions de l'egg → acore_world
volume /var/lib/pterodactyl/volumes/<uuid>/lua_scripts/morrowveil/
```

Pour modifier un texte, un niveau ou une position : change `build/content.py` (ou `src/lua/*.lua`), relance `python build/build.py`, puis réinstalle avec le script (il remplace proprement l'ancienne version).

## Correspondance des zones

On réutilise des zones existantes du client 3.3.5a, sans patch : le Bois de la Pénombre est déjà sombre en permanence, et le Défilé de Deuillevent est déjà un ravin de pierre sous l'orage.

| Strate | Zone (ID) | Repère de position | Secours si absent |
|---|---|---|---|
| Bourg | Bois de la Pénombre (10) | téléport `Darkshire` | -10573.0, -1182.51, 28.01 |
| Tour, Sanctuaire, Auberge, Forge | (10) | PNJ blizzlike (Commander Althea Ebonlock, Madame Eva, Innkeeper Trelayne, Gavin Gnarltree...) | bourg + décalage |
| Vergers | (10) | téléport `TheRottingOrchard` | -11028.6, -883.62, 61.45 |
| Cloître | (10) | téléport `RavenHillCemetery` | -10526.7, 295.89, 31.10 |
| Faille | Défilé de Deuillevent (41) | téléport `DeadwindPass` | -10438.8, -1932.75, 104.62 |
| Colosse | (41) | téléport `DeadwindRavine` | -10811.7, -1859.29, 114.87 |
| Silhouette | (10) | téléport `ManorMistmantle` | -10342.5, -1250.62, 35.30 |

Les positions exactes sont calculées **dans ta base** au moment de l'installation. Tableau complet de tous les placements : [02_carte_et_ids.md](02_carte_et_ids.md).

## Plage d'identifiants : 900000 à 909999

| Plage | Contenu |
|---|---|
| 900001-900012 | PNJ du bourg et éclaireurs |
| 900100-900109 | Monstres des strates |
| 900200-900290 | Vael'Korr, phalanges, fragments, silhouette |
| 900300 | Crédit invisible de la Lecture Interdite |
| 900000-900007 | Objets de quête |
| 900100-900151 | Objets de récompense, éclat, fiole |
| 900010-900060 | Objets de jeu (`gameobject_template`) |
| 900001-900013 | Quêtes |
| 900001-900061 | Menus de dialogue et `npc_text` |
| 900001-900007 | Téléports `game_tele` (`MvBourg`...) |

Chaque table a sa propre numérotation : 900001 désigne à la fois Mareck (créature), une résine (objet) et la première quête, sans conflit.

## Tables utilisées (acore_world)

`creature_template`, `creature_template_model`, `creature_template_addon`, `creature_template_movement`, `creature_equip_template`, `creature`, `creature_loot_template`, `creature_queststarter`, `creature_questender`, `item_template`, `gameobject_template`, `gameobject`, `gameobject_loot_template`, `npc_vendor`, `npc_text`, `gossip_menu`, `gossip_menu_option`, `quest_template`, `quest_template_addon`, `quest_offer_reward`, `quest_request_items`, `game_tele`, `game_weather`, ainsi que `morrowveil_meta` (créée par le pack). En option : les tables `*_locale`.

**Pourquoi il n'y a pas de displayId fixes :** les modèles 3D, les apparences d'objets et d'objets de jeu sont **empruntés par nom** à des entrées existantes de ta base (par exemple « Emalon the Storm Watcher » ou « Runic Colossus » pour le Colosse). Si aucun nom n'est trouvé, un modèle de secours vérifié est utilisé, et le rapport d'installation le signale. Ça évite les modèles invisibles ou faux d'une version de base à l'autre.

**Sécurité de l'installation :**
- Tout se fait dans une transaction : en cas d'erreur, rien n'est écrit.
- Le script de déploiement fait un `mysqldump` de acore_world avant chaque modification.
- La structure de ta base est vérifiée colonne par colonne avant l'installation (`manifest.tsv`).
- L'installation refuse d'écraser silencieusement un autre contenu qui utiliserait déjà la plage 900000-909999.
- Les colonnes qui diffèrent selon la version d'AzerothCore (`creature.id1` devenu `creature.id`, `item_template.StatsCount` supprimée) sont détectées dans ta base : le SQL est adapté automatiquement avant d'être appliqué, et le script Lua fait de même au démarrage.

## Ce qui marche sans Lua, et ce qui a besoin de mod-ale

| Fonction | Sans Lua (SQL seul) | Avec mod-ale |
|---|---|---|
| PNJ, dialogues, marchands, aubergiste | oui | oui |
| Quêtes 1, 2, 3, 4, 5, 7, 9, contrats (lanternes, balises, coffres, butin) | oui (crédit natif des objets de jeu) | oui, plus la mise en scène |
| Quête 6 (Lecture Interdite) | non : le crédit final vient du rituel | oui |
| Quête 8 (éclaireurs) | non : le crédit vient du dialogue | oui |
| Quête 10 | oui, mais Colosse sans mécaniques | combat complet |
| Nuit forcée, orage, murmures, regard du Colosse | non (seulement la pluie de `game_weather`) | oui |
| Commandes MJ `.mv` | non | oui |

Pour activer Lua avec l'egg : ajoute `mod-ale` à la variable **MODULES_LIST** du serveur, puis lance **Reinstall** (recompilation). L'egg règle automatiquement `ALE.ScriptPath` sur `/home/container/lua_scripts`.

## Scripts Lua (src/lua)

| Fichier | Rôle |
|---|---|
| `10_config.lua` | Réglages : zones sombres, heure de nuit, cycle météo, fréquences, sorts du Colosse, téléportation au premier personnage |
| `20_core.lua` | Outils : messages, paquets client (heure, météo), téléports |
| `30_ambiance.lua` | Nuit, orage, murmures, transmissions de Liratsu, regard du Colosse |
| `40_bourg.lua` | Mise en scène des lanternes, de la Longue-Vue, du Récepteur, du Phonographe et des balises ; Onde ; accueil |
| `50_reads_records.lua` | Lectures nocturnes de Noctavéda, Lecture Interdite (3 vagues : 3, 3, 4 Ombres) |
| `60_eclaireurs.lua` | Dialogue de secours des éclaireurs (quête 8) |
| `70_monstres.lua` | Sorts des monstres de chaque strate |
| `80_colosse.lua` | Combat de Vael'Korr |
| `90_mj.lua` | Commandes `.mv` |
| `99_init.lua` | Vérification au chargement |

Le Lua est écrit pour mod-ale (Lua 5.2 ou LuaJIT) : pas d'opérateurs propres à 5.3, et un appel protégé pour toute méthode dont l'existence dépend de la version.

## Limites connues

1. **Ciel violet.** Le serveur ne peut pas colorer le ciel. Il faut un patch client (`patch-frFR-4.MPQ` ou `patch-4.MPQ`) qui modifie `DBFilesClient\LightParams.dbc` et `LightIntBand.dbc` (couleurs du ciel) pour les lumières du Bois de la Pénombre (carte 0). Outils : MyDbcEditor ou WDBX Editor, puis un éditeur de MPQ (Ladik's MPQ Editor). Le pack fonctionne sans ce patch, avec le ciel d'origine du Bois de la Pénombre (déjà sombre).
2. **Positions approximatives.** Les PNJ du bourg sont placés à côté de PNJ blizzlike (positions fiables). Les lanternes, balises, arbres et monstres sont dispersés autour des repères : certains peuvent tomber dans un mur, sur un toit ou sous le relief. Corrige en jeu avec `.mv place <clé>`, `.mv sol` ou `.gobject move` (voir [05_verification.md](05_verification.md)).
3. **Trous de niveaux.** La chaîne couvre 1-8, 15-26, 33-54 et le niveau max. Entre les actes, on monte de niveau ailleurs (ou avec les contrats). C'est voulu : Morrowveil se greffe sur le monde existant.
4. **Horde à Sombre-Comté.** Les gardes de Sombre-Comté sont de l'Alliance. L'action 4 du script de déploiement les rend amicaux pour tous (réversible).
5. **Téléportation des nouveaux personnages** vers le bourg : désactivée par défaut (`FIRST_LOGIN_TELEPORT` dans `10_config.lua`), parce qu'un niveau 1 ne survit pas hors du bourg.
6. **Niveau maximum** : deux variantes générées, 80 et 60. Pour une autre valeur, change `CAPS` dans `build/build.py`.
