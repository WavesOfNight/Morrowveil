#!/usr/bin/env bash
# =============================================================================
#  Morrowveil : installation ou mise à jour sur le VPS (Ubuntu / Debian), en une ligne :
#
#    curl -fsSL https://raw.githubusercontent.com/WavesOfNight/Morrowveil/main/install.sh | sudo bash
#
#  Installe git si besoin, clone (ou met à jour) le dépôt dans /opt/morrowveil,
#  puis lance le script de déploiement (choix du serveur Pterodactyl, sauvegarde,
#  installation). À lancer sur la machine où tourne Wings (les serveurs de jeu).
# =============================================================================
set -euo pipefail

REPO="${MV_REPO:-https://github.com/WavesOfNight/Morrowveil.git}"
DIR="${MV_DIR:-/opt/morrowveil}"

if [ "$(id -u)" -ne 0 ]; then
    echo "[Morrowveil] Lance la commande en root : ... | sudo bash" >&2
    exit 1
fi

if ! command -v git > /dev/null; then
    echo "[Morrowveil] Installation de git..."
    apt-get update -qq
    DEBIAN_FRONTEND=noninteractive apt-get install -y -qq git > /dev/null
fi

if [ -d "$DIR/.git" ]; then
    echo "[Morrowveil] Mise à jour de $DIR..."
    git -C "$DIR" fetch -q origin
    git -C "$DIR" reset -q --hard "origin/$(git -C "$DIR" rev-parse --abbrev-ref HEAD)"
else
    echo "[Morrowveil] Téléchargement dans $DIR..."
    git clone -q "$REPO" "$DIR"
fi
echo "[Morrowveil] Version : $(git -C "$DIR" log -1 --format='%h du %cd' --date=short)"

export MV_NO_UPDATE=1
# Avec « curl | bash », l'entrée standard est le script lui-même : les questions
# sont donc lues au clavier (/dev/tty).
if [ -t 0 ]; then
    exec bash "$DIR/deploy/morrowveil.sh" "$@"
elif (: < /dev/tty) 2> /dev/null; then
    exec bash "$DIR/deploy/morrowveil.sh" "$@" < /dev/tty
else
    echo "[Morrowveil] Pas de terminal : lance ensuite « sudo bash $DIR/deploy/morrowveil.sh »." >&2
fi
