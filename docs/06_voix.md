# 06. Voix de proximité (Mumble)

Les joueurs entendent seulement ceux dont le personnage est proche du leur. Avec l'appli
Morrowveil Voix, le son est aussi en 3D : la voix baisse avec la distance et vient de la bonne
direction.

## Comment ça marche

```
 Serveur de jeu (Pterodactyl)          VPS (docker)                        PC du joueur
 ┌──────────────────────────┐   ┌──────────────────────────────┐   ┌───────────────────────────┐
 │ morrowveil.lua (mod-ale)  │   │ morrowveil-voix-pont         │   │ WoW + addon MorrowveilVoix │
 │  positions.tsv  ────────────▶ │  regroupe les joueurs proches │   │  (état, clé, lien Mumble)  │
 │  codes.tsv      ────────────▶ │  et les place dans Mumble ────┼──▶│ Mumble (client officiel)   │
 │  statut.tsv  ◀────────────────│  passerelle TCP 64740 ◀───────┼──▶│ MorrowveilVoix.exe         │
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

Côté appli, Mumble est réglé ainsi : son 3D de 2 m à 35 m, volume nul au-delà.

## Joueurs

À fournir, depuis le dossier `client/` du dépôt : **`MorrowveilVoix-joueur.zip`**, qui contient
l'addon, l'appli et le mode d'emploi.

1. Installer **Mumble** (mumble.info).
2. Copier `AddOns/MorrowveilVoix` dans `World of Warcraft/Interface/AddOns`.
3. En jeu, ouvrir le panneau avec le bouton Voix près de la minicarte, ou `/voix`. L'addon active la
   voix du compte tout seul.
4. Son 3D : dans le panneau, copier la clé (Ctrl+C), puis lancer `MorrowveilVoix.exe`.
   L'appli lit la clé dans le presse-papiers. Elle la retrouve aussi seule dans les réglages de
   l'addon après un `/reload`. Ensuite elle configure Mumble et le connecte sous le nom du personnage.
5. Sans l'appli : copier le lien Mumble du panneau, puis Windows+R, Ctrl+V et Entrée. On a la
   proximité, sans le son 3D.

Si Mumble est ouvert quand l'appli démarre, elle demande de le quitter une fois. Mumble réécrit
ses réglages en quittant : il doit donc être fermé pendant qu'elle les modifie. Elle le relance
ensuite toute seule. Une copie des réglages d'origine est gardée (`mumble_settings.json.avant-morrowveil`).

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
- Avec l'appli, la fenêtre de Mumble affiche le message du plugin Link (« Morrowveil linked »).
  Les voix baissent quand on s'éloigne.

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
| `client/MorrowveilVoix.exe` | l'appli compilée (.NET Framework 4, présent dans Windows 10/11) |
