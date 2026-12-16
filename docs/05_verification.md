# Vérifier l'installation en jeu

À faire avec un compte MJ de rang 2 ou plus (l'egg crée le compte `admin` si `ADMIN_PASSWORD` est rempli).

## 1. Au démarrage du serveur (console du panel ou logs/)

Après `server restart 30`, cherche dans la console ou dans `logs/Server.log` :

```
[Morrowveil] script 1.0.0 chargé ; SQL installé : 1.0.0.
```

| Tu vois | Signification | Que faire |
|---|---|---|
| La ligne ci-dessus | Tout est chargé | Passe à l'étape 2 |
| `...mais le SQL n'est pas installé` | Lua présent, SQL absent | Relance le script, action 3 |
| Aucune ligne `[Morrowveil]` | mod-ale absent, ou script ailleurs | Vérifie `MODULES_LIST` (mod-ale), puis `lua_scripts/morrowveil/morrowveil.lua` |
| Erreur Lua avec numéro de ligne | Incompatibilité de version de mod-ale | Envoie-moi la ligne d'erreur exacte |
| Lignes `9000xx` dans `logs/DBErrors.log` | Une donnée refusée par le cœur | Envoie-moi les lignes |

```
grep -n "Morrowveil\|9000[0-9][0-9]\|9001[0-9][0-9]\|9002[0-9][0-9]" logs/Server.log logs/Errors.log logs/DBErrors.log
```

## 2. Tour du bourg

```
.gm on
.mv etat
.tele MvBourg
```

`.mv etat` doit afficher la version du SQL, environ 86 créatures, 29 objets et 13 quêtes en base.

| Commande | Attendu |
|---|---|
| `.tele MvBourg` | Sombre-Comté, de nuit, sous l'orage |
| `.tele MvTour` | Liratsu et Onde, Longue-Vue, Récepteur |
| `.tele MvSanctuaire` | Noctavéda, Yunnashh, Phonographe, 5 coffrets (visibles seulement avec la quête 3) |
| `.tele MvVergers` | Loups, épouvantails, cultistes, arbres foudroyés |
| `.tele MvCloitre` | Spectres, golems, gardiens, reliquaire |
| `.tele MvFaille` | Élémentaires, aberrations, avant-garde, 3 éclaireurs à genoux |
| `.tele MvColosse` | Vael'Korr et ses deux phalanges, à 40 m |
| `.gobject near 30` | Liste les objets de jeu proches (repère les 9000xx) |

Si un PNJ manque : `.npc add 900002` (Liratsu) à ta position, ou `.mv ajouter liratsu`. La liste des clés s'affiche avec `.mv cles`.

## 3. Parcourir la chaîne de quêtes rapidement

Avec un personnage de test :

```
.character level 10
.quest add 900001
```

| Quête | Test | Raccourci MJ |
|---|---|---|
| 900001 | Clique les 3 lanternes (porte nord, lavoir, cimetière) | `.quest complete 900001` |
| 900002 | Longue-Vue, puis Récepteur, à la tour (messages de Liratsu) | `.quest complete 900002` |
| 900003 | 4 coffrets au sanctuaire, puis le Phonographe | `.quest complete 900003` |
| 900004 | Niveau 15+ : arbres foudroyés (Vergers), cultistes et épouvantails | `.quest complete 900004` |
| 900005 | 3 balises (Vergers, Chemin, Lavoir) | `.quest complete 900005` |
| 900006 | Accepte auprès de Noctavéda : le rituel démarre (3 vagues, environ 100 s). Ou `.mv rituel` à côté de lui. | `.quest complete 900006` |
| 900007 | Golems et spectres au Cloître | `.quest complete 900007` |
| 900008 | Parle aux 3 éclaireurs (option « Lève-toi... »), tue 6 aberrations | `.quest complete 900008` |
| 900009 | Gardien corrompu (Cendre), reliquaire (Brume), avant-garde (Orage) | `.quest complete 900009` |
| 900010 | Phalanges, puis Vael'Korr | `.quest complete 900010` |

Pour ajouter une quête plus loin dans la chaîne, les précédentes doivent être rendues : `.quest reward 900001`, etc. (ou `.quest add` sur chacune, puis `.quest complete` et `.quest reward`).

## 4. Le Colosse

```
.character level 80
.tele MvColosse
.modify hp 500000
```

Ce qu'il faut voir :
- À l'engagement : un cri, et un message « Le sol tremble » dans les zones sombres.
- Tant que les phalanges vivent : dégâts réduits à 20 % et un rappel toutes les 15 s.
- Une nova annoncée toutes les 30 s, une chaîne d'éclairs toutes les 12 s.
- Des fragments à 66 % et 33 %, la rage à 20 %.
- Si tu recules à plus de 18 m : la foudre te frappe.
- À sa mort : une annonce à tout le serveur, et la météo se calme.

Pour remettre le combat à zéro : `.respawn` près du Colosse, ou sors de combat (il réapparaît avec ses phalanges).

## 5. Ambiance

| Commande | Effet |
|---|---|
| `.mv meteo orage` / `pluie` / `calme` / `cycle` | Force l'étape météo |
| `.mv nuit off` puis `.mv nuit on` | Coupe ou rétablit la nuit forcée |
| `.mv lecture` (près de Noctavéda) | Lecture nocturne immédiate, avec Bénédiction des rois |
| Sortir du Bois de la Pénombre | L'heure réelle revient au bout d'environ 1,5 s |

## 6. Ajuster les positions

| Problème | Solution |
|---|---|
| Un PNJ ou un objet est mal placé | Place-toi au bon endroit, puis `.mv place <clé>` (ex. `.mv place balise_chemin`). Ça utilise `.npc move <guid>` ou `.gobject move <guid>` et l'enregistre en base. |
| Des monstres ou objets flottent ou sont sous le sol | Va dans la zone, puis `.mv sol 150` et `server restart 30`. Ça recale au sol, en base, les monstres et objets d'extérieur dans un rayon de 150 m. |
| Ajouter un élément | `.mv ajouter <clé>` (enregistré en base) |
| Modifier le script Lua | Édite `lua_scripts/morrowveil/morrowveil.lua`, puis `.reload ale` |

Les positions corrigées sont en base : une **réinstallation** les recalculerait. Pour les garder durablement, reporte les décalages dans `build/content.py`, ou ne réinstalle pas.

## 7. Revenir en arrière

Le script de déploiement propose :
- l'action 5 (désinstaller), qui supprime tout le contenu 900000-909999, rétablit la météo et les factions, et retire le Lua ;
- l'action 6 (restaurer), qui remet une sauvegarde complète de acore_world prise avant l'installation.

Les sauvegardes sont dans `/var/backups/morrowveil/` sur le VPS.
