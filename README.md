# Morrowveil : « Full Dark Fantasy » pour AzerothCore 3.3.5a

Un pack de contenu pour un serveur AzerothCore installé avec l'egg Pterodactyl **WavesOfNight/pterodactyl-azerothcore**. Il apporte :
- un bourg-refuge sous un orage permanent ;
- l'ordre de **Reads Records** et ses trois hommages : **Liratsu**, **Archiviste Noctavéda** et **Yunnashh** ;
- 5 strates de difficulté, 10 quêtes en 4 actes, plus 3 contrats quotidiens ;
- un world boss, **Vael'Korr, le Colosse aux Veines d'Orage** ;
- en option, une **voix de proximité** : un serveur Mumble où l'on n'entend que les joueurs proches de son personnage, avec un addon et une appli pour le son 3D.

| Document | Contenu |
|---|---|
| [docs/00_vision_et_lore.md](docs/00_vision_et_lore.md) | Vision, lore, strates, chaîne de quêtes, combat du Colosse |
| [docs/01_architecture.md](docs/01_architecture.md) | Fichiers, zones, plage d'IDs, ce qui demande Lua, limites |
| [docs/02_carte_et_ids.md](docs/02_carte_et_ids.md) | Repères, coordonnées, téléports, table de tous les IDs et placements |
| [docs/03_pnj.md](docs/03_pnj.md) | Fiches complètes des PNJ et monstres, arbres de dialogue |
| [docs/04_quetes.md](docs/04_quetes.md) | Textes complets des quêtes et récompenses |
| [docs/05_verification.md](docs/05_verification.md) | Vérification en jeu, raccourcis MJ, ajustements, retour arrière |
| [docs/06_voix.md](docs/06_voix.md) | Voix de proximité : serveur Mumble, pont, addon, appli son 3D |

## Installation (Étape 0 comprise)

### 1. Sur le VPS (Ubuntu), une seule commande

Par SSH ou dans le terminal SSH de Plesk (Outils et paramètres > Terminal SSH), sur la machine où tourne Wings :

```bash
curl -fsSL https://raw.githubusercontent.com/WavesOfNight/Morrowveil/main/install.sh | sudo bash
```

Cette commande installe git si besoin, télécharge (ou met à jour) le pack dans `/opt/morrowveil`, puis lance le script de déploiement. La même commande sert pour les mises à jour.

Le script :
1. liste **tous** les serveurs Pterodactyl du VPS (`/var/lib/pterodactyl/volumes/<uuid>`, `docker ps`), et repère ceux qui utilisent l'egg AzerothCore (royaume, état, base interne ou externe, présence de mod-ale, dossier `lua_scripts`) ;
2. te demande le serveur cible : numéro, ID court (les 8 caractères affichés dans le panel) ou UUID complet ;
3. vérifie la connexion à `acore_world` via les fonctions de l'egg (aucun mot de passe à saisir), la structure de la base et la plage d'IDs 900000-909999 ;
4. propose un menu : vérifier, sauvegarder, **installer**, neutraliser Sombre-Comté, désinstaller, restaurer.

Choisis **3) Installer**, puis le niveau maximum (80 ou 60). Le script fait automatiquement un `mysqldump` de `acore_world` dans `/var/backups/morrowveil/`, applique le SQL dans une transaction, affiche le rapport et copie le script Lua dans `lua_scripts/morrowveil/`.

Le serveur doit être **démarré** dans le panel : la base interne tourne dans le conteneur.

### 2. Redémarrer le worldserver

Dans la console du serveur, dans le panel :

```
server restart 30
```

### 3. Lua (mod-ale)

Si le script indique « mod-ale absent », ajoute `mod-ale` à la variable **MODULES_LIST** du serveur dans le panel, puis lance **Reinstall** (recompilation). Sans Lua, le contenu SQL fonctionne (PNJ, quêtes, objets, monstres), mais l'ambiance, la quête 6, la quête 8, les mécaniques du Colosse et les commandes `.mv` sont inactives.

### Mode non interactif

```bash
MV_SERVER=1a2b3c4d MV_ACTION=install MV_CAP=80 MV_LOCALE=0 MV_YES=1 bash /opt/morrowveil/deploy/morrowveil.sh
```

`MV_ACTION` accepte : `check`, `backup`, `install`, `neutralize`, `uninstall`, `voix-install`, `voix-etat`, `voix-desinstaller`.

### 4. Voix de proximité (optionnel)

Dans le menu du script, choisis **7) Voix de proximité**, puis **1) Installer**. Le script crée le serveur Mumble et le pont dans docker, active la voix en jeu, et affiche ce qu'il faut donner aux joueurs : [client/MorrowveilVoix-joueur.zip](client/MorrowveilVoix-joueur.zip), qui contient l'addon, l'appli (avec son propre Mumble, rien d'autre à installer) et le mode d'emploi. Détails dans [docs/06_voix.md](docs/06_voix.md).

## Modifier le contenu

Tout le contenu est dans `build/content.py` (et `src/lua/*.lua` pour les scripts). Après une modification :

```powershell
python build/build.py
```

Commite et pousse sur GitHub, puis relance la commande d'installation sur le VPS : elle récupère la nouvelle version, et l'action 3 remplace proprement l'installation précédente.

## Arborescence

```
Morrowveil/
├── README.md
├── build/content.py        source du contenu (textes, PNJ, quêtes, objets, placements)
├── build/build.py          générateur SQL + Lua + docs
├── src/lua/*.lua           sources des scripts mod-ale
├── sql/cap80/, sql/cap60/  SQL d'installation générés
├── sql/morrowveil_uninstall.sql, morrowveil_locale_frFR.sql, manifest.tsv
├── lua_scripts/morrowveil/morrowveil.lua   script à copier dans le serveur (le déploiement s'en charge)
├── install.sh              commande d'installation en une ligne (curl | sudo bash)
├── deploy/morrowveil.sh    script SSH : Étape 0, déploiement, voix de proximité
├── voix/pont/              pont Mumble <-> jeu (Python) et ses tests
├── client/                 pour les joueurs : addon MorrowveilVoix, MorrowveilVoix.exe (+ source), zip
└── docs/                   lore, architecture, carte, PNJ, quêtes, vérification, voix
```
