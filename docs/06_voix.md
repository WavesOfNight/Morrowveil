# 06. Voix de proximité (Mumble)

Les joueurs entendent seulement ceux dont le personnage est proche du leur. Avec l'appli
Morrowveil Voix, qui contient son propre Mumble, le son est aussi en 3D : la voix baisse avec la
distance et vient de la bonne direction.

## Comment ça marche

```
 Serveur de jeu (Pterodactyl)          VPS (docker)                        PC du joueur
 ┌──────────────────────────┐   ┌──────────────────────────────┐   ┌───────────────────────────┐
 │ morrowveil.lua (mod-ale)  │   │ morrowveil-voix-pont         │   │ WoW + addon MorrowveilVoix │
 │  positions.tsv  ────────────▶ │  regroupe les joueurs proches │   │  (état, clé, lien Mumble)  │
 │  codes.tsv      ────────────▶ │  et les place dans Mumble ────┼──▶│ MorrowveilVoix.exe         │
 │  statut.tsv  ◀────────────────│  passerelle TCP 64740 ◀───────┼──▶│  + son Mumble intégré      │
 │  .voix, messages d'addon  │   │ morrowveil-mumble (64738)    │   │  (MumbleLink : son 3D)     │
 └──────────────────────────┘   └──────────────────────────────┘   └───────────────────────────┘
        dossier partagé : /home/container/morrowveil_voix (= volume du serveur sur le VPS)
```

1. Le script Lua écrit 5 fois par seconde la position des joueurs qui ont activé la voix.
2. Le **pont** se connecte à Mumble en SuperUser. Il relie chaque utilisateur Mumble au
   personnage du même nom (sans tenir compte des majuscules ni des accents). Il forme des groupes :
   même carte et même instance, à moins de 40 yards, de proche en proche. Chaque groupe a son salon
   « Proximité NN ». Pour éviter les va-et-vient, on ne quitte un groupe qu'au-delà de 55 yards.
3. Les salons « Proximité » sont verrouillés : personne ne peut y entrer ni les écouter soi-même.
   Hors jeu, ou voix coupée, on est dans le salon **Accueil**.
4. L'appli **Morrowveil Voix** reçoit la position de son personnage par la passerelle. Elle l'écrit
   dans la mémoire partagée MumbleLink : le client Mumble en fait du son 3D. Elle ne lit pas la
   mémoire de WoW et ne touche pas au jeu.
5. L'appli pilote **sa propre copie de Mumble** (voir « Le Mumble intégré » plus bas) : le joueur
   n'installe et ne règle rien.

**Sécurité**
- Le serveur Mumble a un mot de passe, donné seulement en jeu.
- Le premier ordinateur qui se connecte sous un nom est lié au compte : c'est l'empreinte de son
  certificat Mumble.
- Un autre ordinateur sous le même nom reste à l'Accueil, jusqu'à ce que le joueur tape `.voix reset`.

## Installation (VPS)

```bash
curl -fsSL https://raw.githubusercontent.com/WavesOfNight/Morrowveil/main/install.sh | sudo bash
```

Choisis le serveur, puis l'option **7) Voix de proximité**, puis **1) Installer**. Le script :
- demande l'adresse publique (IP ou domaine), les ports et le nombre de places ;
- génère les mots de passe ;
- lance les conteneurs `morrowveil-mumble` (image officielle `mumblevoip/mumble-server`) et
  `morrowveil-voix-pont` (`python:3.12-alpine`) ;
- met à jour le script Lua.

Ensuite, une seule fois, tape dans la console du panel :

```
server restart 30
```

Ports à ouvrir chez l'hébergeur s'il a un pare-feu externe : **64738 TCP + UDP** (Mumble) et
**64740 TCP** (appli).

Réglages et mots de passe : `/opt/morrowveil-voix/voix.env`. Le menu **4) Récapitulatif** les
réaffiche. Pour changer les distances ou séparer factions et fantômes, modifie ce fichier, puis
relance **1) Installer** : les mots de passe sont conservés.

| Réglage | Défaut | Effet |
|---|---|---|
| `V_DIST_ENTREE` | 40 | yards : distance à laquelle on commence à s'entendre |
| `V_DIST_SORTIE` | 55 | yards : distance à laquelle on se perd (hystérésis) |
| `V_SEPARER_FACTIONS` | 0 | 1 : l'Alliance et la Horde ne s'entendent pas |
| `V_SEPARER_MORTS` | 0 | 1 : les fantômes n'entendent que les fantômes |

Côté appli, Mumble est réglé ainsi : voix pleine jusqu'à 3 m, puis baisse régulière (en dB) jusqu'au
silence à `V_DIST_SORTIE` (55 yards = 50 m). La passerelle envoie cette distance à l'appli (ligne
`SON3D`) : la voix s'éteint juste avant que le pont ne sépare les salons, sans coupure. Après un
changement de `V_DIST_SORTIE`, les joueurs relancent l'appli pour en profiter.

## Joueurs

À fournir, depuis le dossier `client/` du dépôt : **`MorrowveilVoix-joueur.zip`**, qui contient
l'addon, l'appli et le mode d'emploi. Il n'y a pas d'autre logiciel à installer.

1. Copier `AddOns/MorrowveilVoix` dans `World of Warcraft/Interface/AddOns`.
2. En jeu, ouvrir le panneau avec le bouton Voix près de la minicarte, ou `/voix`. L'addon active la
   voix du compte tout seul.
3. Dans le panneau, copier la clé (Ctrl+C), puis lancer `MorrowveilVoix.exe`. L'appli lit la clé dans
   le presse-papiers ; elle la retrouve aussi seule dans les réglages de l'addon après un `/reload`.
4. **La première fois** : l'appli prépare Mumble (une minute environ), puis le connecte. Mumble
   demande alors d'accepter le certificat du serveur (il est auto-signé) : répondre **Oui**.
   L'appli affiche une bulle à ce moment-là.
5. Sans l'appli : installer Mumble soi-même (mumble.info), copier le lien Mumble du panneau, puis
   Windows+R, Ctrl+V et Entrée. On a la proximité, sans le son 3D.

### Le Mumble intégré

- **Installation** : l'appli télécharge l'installateur officiel du client Mumble 1.5.939 depuis le
  GitHub de Mumble et vérifie son empreinte SHA-256 (fixée dans l'appli). Elle en extrait les
  fichiers sans rien installer dans Windows, avec `msiexec /a` (installation « administrative »),
  donc sans droits administrateur. Elle pose à côté le runtime Visual C++ (4 DLL tirées du même
  installateur), comme le prévoit Microsoft pour un déploiement « app-local ». Seul le plugin
  `link.dll` est gardé : les autres plugins, dont celui de WoW, lisent la mémoire des jeux.
  Résultat dans `%LOCALAPPDATA%\MorrowveilVoix\Mumble-1.5.939` (environ 49 Mo).
- **Profil séparé** : ce Mumble lit son `mumble_settings.json` et sa base `mumble.sqlite` dans son
  propre dossier. Un Mumble déjà installé par le joueur n'est pas touché, et les deux peuvent tourner
  en même temps (option `-m`).
- **Réglages imposés à chaque lancement** :
  - son 3D et plugin Link : distances suivant le serveur (voir plus haut), volume nul au-delà ;
  - son 3D en **mode casque**, posé une seule fois (le joueur peut le décocher pour des enceintes).
    Sans lui, Mumble place deux enceintes devant l'auditeur : la séparation gauche-droite est faible
    et une voix venant de derrière tombe presque à zéro ;
  - pas d'assistant audio au premier lancement : micro par défaut de Windows ;
  - transmission **continue**, posée une seule fois. Le mode par défaut de Mumble, « détection de
    la voix », garde un seuil que seul son assistant règle (pic à −2 dB) : sans lui, rien ne passe.
    Des seuils raisonnables sont aussi posés pour qui repasse en détection de la voix ;
  - rangement près de l'horloge, et fermeture sans question ;
  - pas de vérification de mises à jour, pas de statistiques d'usage, pas de liste publique de serveurs ;
  - pas de bulle quand le serveur déplace le joueur d'un salon à l'autre.

  Les autres réglages (micro, volume, raccourcis, mode de transmission une fois changé) restent ceux
  que le joueur choisit dans Mumble.
- **Identité** : l'appli crée elle-même le certificat client (RSA 2048, auto-signé, 20 ans) au
  format de Mumble, ce qui évite l'assistant de certificat. Elle le garde dans
  `%APPDATA%\MorrowveilVoix\config.txt` : c'est lui qui lie l'ordinateur au compte (`.voix reset`
  sur un nouveau PC).
- **Pilotage** :
  - Mumble est lancé réduit sans prendre le focus, donc le jeu reste au premier plan.
  - Il est relancé sous le bon nom quand on change de personnage, et fermé avec l'appli.
  - S'il est fermé à la main, l'appli ne le relance pas avant « Reconnecter ».
  - « Afficher Mumble » ouvre sa fenêtre pour régler le micro.

Commandes en jeu, même sans addon :

| Commande | Effet |
|---|---|
| `.voix` | active la voix, affiche adresse, mot de passe, nom et code de l'appli |
| `.voix off` / `.voix on` | coupe / réactive la voix (Mumble ne te déplace plus) |
| `.voix reset` | nouveau code, et le prochain ordinateur connecté sous ton nom devient le tien |

## Vérifier

- `.voix` en jeu affiche l'adresse : le script Lua voit `config.txt`.
- Menu Voix, **2) État** : conteneurs `running`, et « Le serveur de jeu exporte les positions ».
- Deux personnages côte à côte, connectés à Mumble avec leurs noms : ils arrivent dans le même
  salon « Proximité NN ».
  - S'ils s'éloignent à plus de 55 yards, ils passent dans deux salons différents.
  - Le bouton de l'addon passe au vert, et son infobulle liste qui tu entends.
- Avec l'appli, la fenêtre de Mumble (clic droit sur l'icône > Afficher Mumble) affiche le message
  du plugin Link (« Morrowveil linked »). Les voix baissent quand on s'éloigne.

**Son 3D, comment c'est calculé :** l'appli convertit la position du personnage (WoW : x nord, y ouest,
z haut, en yards) dans le repère de Mumble (x est, y haut, z nord, en mètres), avec l'orientation du
personnage comme direction d'écoute, et lisse le tout 20 fois par seconde. Mumble joint cette
position à chaque paquet de voix ; le serveur ne la transmet qu'aux joueurs du même contexte (même
carte, même instance). Ce chemin a été vérifié avec le vrai client Mumble : contexte envoyé, et
position exacte dans chaque paquet. L'écoute suit le personnage, pas la caméra : le serveur de jeu ne
connaît pas la caméra.

**Même salon mais on ne s'entend pas :** quand un joueur parle, l'icône à côté de son nom doit
s'allumer dans Mumble. Si elle reste éteinte, sa transmission ne part pas : dans Mumble, Configurer >
Réglages > Entrée audio > Transmission « Continu », et vérifier le micro choisi.

## Désinstaller

Menu Voix, **5) Désinstaller** :
- supprime les deux conteneurs ;
- coupe la voix en jeu, en moins de 30 s et sans redémarrage ;
- propose d'effacer `/opt/morrowveil-voix`.

La table `mv_voix` (codes) est supprimée avec la désinstallation complète du pack.

## Fichiers

| Fichier | Rôle |
|---|---|
| `src/lua/95_voix.lua` | export des positions, `.voix`, messages de l'addon |
| `voix/pont/morrowveil_voix.py` | le pont (Python, bibliothèque standard seulement) |
| `voix/pont/test_pont.py` | tests : `python -m unittest test_pont` (faux serveur Mumble) |
| `client/AddOns/MorrowveilVoix/` | addon WoW 3.3.5a |
| `client/compagnon/MorrowveilVoix.cs` | source de l'appli ; `compiler.bat` la recompile, `compiler.bat tests` lance ses tests |
| `client/MorrowveilVoix.exe` | l'appli compilée (.NET Framework 4, présent dans Windows 10/11 ; Windows 64 bits pour Mumble) |
