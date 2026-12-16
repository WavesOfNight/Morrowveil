#!/usr/bin/env bash
# =============================================================================
#  Morrowveil : déploiement sur un serveur AzerothCore hébergé par Pterodactyl
#  (egg WavesOfNight/pterodactyl-azerothcore). À lancer en root sur le VPS (Wings).
#
#    sudo bash deploy/morrowveil.sh
#
#  Installé avec git (git clone https://github.com/WavesOfNight/Morrowveil.git), le script
#  vérifie au lancement s'il existe une version plus récente sur GitHub et propose de
#  se mettre à jour (désactivable avec MV_NO_UPDATE=1).
#
#  Étape 0 : liste les serveurs Pterodactyl, repère les serveurs AzerothCore,
#  te fait choisir la cible, vérifie la connexion à acore_world, sauvegarde
#  automatiquement la base avant toute modification, puis applique SQL + Lua.
#
#  Tout passe par « docker exec » dans le conteneur du serveur, avec les fonctions
#  de l'egg (scripts/common.sh) : base interne ou externe, mot de passe compris,
#  sans rien saisir.
#
#  Variables facultatives (mode non interactif) :
#    MV_SERVER=<uuid | 8 premiers caractères | numéro>  MV_ACTION=<check|backup|install|neutralize|uninstall>
#    MV_CAP=<80|60>  MV_LOCALE=<0|1>  MV_YES=1  MV_FORCE=1  MV_NO_UPDATE=1
#    VOLUMES_DIR=/var/lib/pterodactyl/volumes  BACKUP_DIR=/var/backups/morrowveil
# =============================================================================
set -uo pipefail

PACK_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
VOLUMES_DIR="${VOLUMES_DIR:-/var/lib/pterodactyl/volumes}"
BACKUP_DIR="${BACKUP_DIR:-/var/backups/morrowveil}"
MANIFEST="$PACK_DIR/sql/manifest.tsv"
LUA_FILE="$PACK_DIR/lua_scripts/morrowveil/morrowveil.lua"
ID_MIN=900000
ID_MAX=909999
DARKSHIRE_RADIUS=150

if [ -t 1 ]; then
    R=$'\033[0m'; B=$'\033[1m'; DIM=$'\033[2m'; RED=$'\033[31m'; GRN=$'\033[32m'
    YEL=$'\033[33m'; BLU=$'\033[34m'; MAG=$'\033[35m'; CYA=$'\033[36m'
else
    R=""; B=""; DIM=""; RED=""; GRN=""; YEL=""; BLU=""; MAG=""; CYA=""
fi
info()  { printf '%s[Morrowveil]%s %s\n' "$MAG$B" "$R" "$*"; }
good()  { printf '%s[Morrowveil]%s %s%s%s\n' "$MAG$B" "$R" "$GRN" "$*" "$R"; }
warn()  { printf '%s[Morrowveil]%s %s%s%s\n' "$MAG$B" "$R" "$YEL" "$*" "$R"; }
fail()  { printf '%s[Morrowveil] ERREUR :%s %s%s%s\n' "$MAG$B" "$R" "$RED" "$*" "$R" >&2; }
title() { printf '\n%s━━━━━━━━━━ %s ━━━━━━━━━━%s\n' "$MAG$B" "$*" "$R"; }

ask() {   # ask "question" "défaut" -> REPLY
    local q="$1" def="${2:-}"
    if [ "${MV_YES:-0}" = "1" ] && [ -n "$def" ]; then REPLY="$def"; return; fi
    read -r -p "$(printf '%s?%s %s %s' "$CYA$B" "$R" "$q" "${def:+[$def] }")" REPLY || REPLY=""
    [ -z "$REPLY" ] && REPLY="$def"
}

confirm() {   # confirm "question" -> 0 si oui
    if [ "${MV_YES:-0}" = "1" ]; then return 0; fi
    local a
    read -r -p "$(printf '%s?%s %s [o/N] ' "$CYA$B" "$R" "$1")" a || a=""
    [[ "${a,,}" =~ ^(o|oui|y|yes)$ ]]
}

# -----------------------------------------------------------------------------
#  Prérequis
# -----------------------------------------------------------------------------
require() {
    if [ "$(id -u)" -ne 0 ]; then
        fail "Lance ce script en root (sudo) : il doit lire $VOLUMES_DIR et utiliser docker."
        exit 1
    fi
    command -v docker > /dev/null || { fail "docker introuvable : ce script tourne sur le VPS où Wings est installé."; exit 1; }
    docker info > /dev/null 2>&1 || { fail "docker ne répond pas (le service est-il démarré ?)."; exit 1; }
    [ -d "$VOLUMES_DIR" ] || { fail "$VOLUMES_DIR introuvable. Indique le bon dossier : VOLUMES_DIR=/chemin bash $0"; exit 1; }
    local f
    for f in "$MANIFEST" "$LUA_FILE" "$PACK_DIR/sql/cap80/morrowveil_world.sql" "$PACK_DIR/sql/cap60/morrowveil_world.sql" \
             "$PACK_DIR/sql/morrowveil_uninstall.sql"; do
        [ -f "$f" ] || { fail "Fichier manquant : $f (envoie le dossier Morrowveil complet sur le VPS)."; exit 1; }
    done
    mkdir -p "$BACKUP_DIR" && chmod 700 "$BACKUP_DIR"
}

# -----------------------------------------------------------------------------
#  Mise à jour depuis GitHub (si le dossier est un clone git)
# -----------------------------------------------------------------------------
self_update() {
    [ "${MV_NO_UPDATE:-0}" = "1" ] && return 0
    [ -d "$PACK_DIR/.git" ] || return 0
    command -v git > /dev/null || return 0
    local branch behind
    branch=$(git -C "$PACK_DIR" rev-parse --abbrev-ref HEAD 2> /dev/null) || return 0
    if ! git -C "$PACK_DIR" fetch --quiet origin "$branch" 2> /dev/null; then
        warn "Impossible de vérifier les mises à jour sur GitHub : on continue avec la version locale."
        return 0
    fi
    behind=$(git -C "$PACK_DIR" rev-list --count "HEAD..origin/$branch" 2> /dev/null || echo 0)
    if [ "${behind:-0}" -eq 0 ]; then
        good "Morrowveil à jour (version $(git -C "$PACK_DIR" log -1 --format='%h du %cd' --date=short))."
        return 0
    fi
    info "$behind mise(s) à jour disponible(s) sur GitHub :"
    git -C "$PACK_DIR" log --format='    %h %s' "HEAD..origin/$branch" | head -n 10
    if confirm "Mettre à jour maintenant ?"; then
        if git -C "$PACK_DIR" merge --ff-only --quiet "origin/$branch"; then
            good "Mis à jour. Relance du script..."
            exec bash "$PACK_DIR/deploy/morrowveil.sh" "$@"
        fi
        warn "Mise à jour impossible (fichiers modifiés sur le VPS ?). Pour revenir à la version GitHub :"
        warn "  git -C $PACK_DIR reset --hard origin/$branch"
    fi
}

# -----------------------------------------------------------------------------
#  Étape 0 : inventaire des serveurs Pterodactyl
# -----------------------------------------------------------------------------
declare -a S_UUID=() S_STATE=() S_REALM=() S_DB=() S_ALE=() S_LUA=() S_IMAGE=()
declare -a OTHER_UUID=() OTHER_STATE=() OTHER_IMAGE=()

container_env() {   # container_env <uuid> <VAR>
    docker inspect --format '{{range .Config.Env}}{{println .}}{{end}}' "$1" 2> /dev/null | sed -n "s/^$2=//p" | head -n1
}

is_azerothcore_volume() {
    local vol="$1" img="$2"
    [ -f "$vol/scripts/common.sh" ] && grep -q "resolve_db_settings" "$vol/scripts/common.sh" 2> /dev/null && return 0
    [[ "$img" == *pterodactyl-azerothcore* ]] && return 0
    [ -x "$vol/server/bin/worldserver" ] && return 0
    return 1
}

ale_status() {
    local vol="$1" uuid="$2" mods re='(^|[ ,/])(ale|eluna)($|[ ,#])'
    if [ -f "$vol/server/etc/modules/mod_ale.conf" ] || [ -f "$vol/server/etc/modules/mod_ale.conf.dist" ] \
       || grep -qixF "mod-ale" "$vol/.egg/modules.managed" 2> /dev/null; then
        echo "compilé"; return
    fi
    mods=$(container_env "$uuid" MODULES_LIST)
    if [[ "${mods,,}" == *mod-ale* || "${mods,,}" == *mod-eluna* || "${mods,,}" =~ $re ]]; then
        echo "demandé (Reinstall requis)"; return
    fi
    echo "absent"
}

scan_servers() {
    S_UUID=(); S_STATE=(); S_REALM=(); S_DB=(); S_ALE=(); S_LUA=(); S_IMAGE=()
    OTHER_UUID=(); OTHER_STATE=(); OTHER_IMAGE=()
    local vol uuid state img realm db
    for vol in "$VOLUMES_DIR"/*/; do
        [ -d "$vol" ] || continue
        vol="${vol%/}"
        uuid="$(basename "$vol")"
        [[ "$uuid" =~ ^[0-9a-f-]{36}$ ]] || continue
        state=$(docker inspect --format '{{.State.Status}}' "$uuid" 2> /dev/null || echo "absent")
        img=$(docker inspect --format '{{.Config.Image}}' "$uuid" 2> /dev/null || echo "-")
        if is_azerothcore_volume "$vol" "$img"; then
            realm=$(container_env "$uuid" REALM_NAME); db=$(container_env "$uuid" DB_MODE)
            S_UUID+=("$uuid"); S_STATE+=("$state"); S_IMAGE+=("$img")
            S_REALM+=("${realm:-AzerothCore}"); S_DB+=("${db:-internal}")
            S_ALE+=("$(ale_status "$vol" "$uuid")")
            if [ -d "$vol/lua_scripts" ]; then S_LUA+=("oui"); else S_LUA+=("non"); fi
        else
            OTHER_UUID+=("$uuid"); OTHER_STATE+=("$state"); OTHER_IMAGE+=("$img")
        fi
    done
}

print_servers() {
    title "Étape 0 : serveurs Pterodactyl sur ce VPS"
    info "Volumes : $VOLUMES_DIR ($(( ${#S_UUID[@]} + ${#OTHER_UUID[@]} )) serveur(s))"
    if [ "${#S_UUID[@]}" -eq 0 ]; then
        warn "Aucun serveur AzerothCore détecté."
    else
        printf '\n  %s%-3s %-10s %-36s %-9s %-20s %-9s %-26s %s%s\n' "$B" "N°" "ID court" "UUID" "État" "Royaume" "Base" "mod-ale (Lua)" "lua_scripts" "$R"
        local i st col
        for i in "${!S_UUID[@]}"; do
            st="${S_STATE[$i]}"; col="$YEL"
            [ "$st" = "running" ] && col="$GRN"
            [ "$st" = "absent" ] && col="$RED"
            printf '  %-3s %-10s %-36s %s%-9s%s %-20.20s %-9s %-26s %s\n' "$((i + 1))" "${S_UUID[$i]:0:8}" "${S_UUID[$i]}" \
                "$col" "$st" "$R" "${S_REALM[$i]}" "${S_DB[$i]}" "${S_ALE[$i]}" "${S_LUA[$i]}"
        done
    fi
    if [ "${#OTHER_UUID[@]}" -gt 0 ]; then
        printf '\n  %sAutres serveurs (pas AzerothCore) :%s\n' "$DIM" "$R"
        local j
        for j in "${!OTHER_UUID[@]}"; do
            printf '  %s    %-10s %-36s %-9s %s%s\n' "$DIM" "${OTHER_UUID[$j]:0:8}" "${OTHER_UUID[$j]}" "${OTHER_STATE[$j]}" "${OTHER_IMAGE[$j]}" "$R"
        done
    fi
    printf '\n  %sConteneurs actifs (docker ps) :%s\n' "$DIM" "$R"
    docker ps --format '    {{.Names}}  {{.Status}}  {{.Image}}' 2> /dev/null | sed "s/^/$DIM/;s/\$/$R/"
    echo
}

UUID=""; VOL=""; IDX=-1
select_server() {
    local choice="${1:-}" i matches=()
    if [ "${#S_UUID[@]}" -eq 0 ]; then
        fail "Aucun serveur AzerothCore : installe d'abord l'egg pterodactyl-azerothcore."
        exit 1
    fi
    while :; do
        if [ -z "$choice" ]; then
            if [ "${#S_UUID[@]}" -eq 1 ]; then ask "Serveur cible (numéro, ID court ou UUID)" "1"
            else ask "Serveur cible (numéro, ID court ou UUID)" ""; fi
            choice="$REPLY"
        fi
        matches=()
        if [[ "$choice" =~ ^[0-9]+$ ]] && [ "$choice" -ge 1 ] && [ "$choice" -le "${#S_UUID[@]}" ]; then
            matches=("$((choice - 1))")
        elif [ -n "$choice" ]; then
            for i in "${!S_UUID[@]}"; do
                [[ "${S_UUID[$i]}" == "${choice,,}"* ]] && matches+=("$i")
            done
        fi
        if [ "${#matches[@]}" -eq 1 ]; then
            IDX="${matches[0]}"; UUID="${S_UUID[$IDX]}"; VOL="$VOLUMES_DIR/$UUID"
            good "Cible : ${S_REALM[$IDX]} (${UUID:0:8}, $UUID)"
            return 0
        fi
        [ "${#matches[@]}" -gt 1 ] && warn "Plusieurs serveurs correspondent à « $choice » : précise." || warn "Aucun serveur ne correspond à « $choice »."
        [ "${MV_YES:-0}" = "1" ] && exit 1
        choice=""
    done
}

# -----------------------------------------------------------------------------
#  Accès à la base, via les fonctions de l'egg, dans le conteneur
# -----------------------------------------------------------------------------
owner_of_volume() { stat -c '%u:%g' "$VOL"; }

in_container() {   # in_container '<commande bash>'  (stdin transmis)
    docker exec -i -u "$(owner_of_volume)" -w /home/container "$UUID" bash -c \
        'source /home/container/scripts/common.sh > /dev/null 2>&1 && resolve_db_settings > /dev/null 2>&1 && '"$1"
}
wsql() { in_container 'mysql_q "$WORLD_INFO"'; }               # SQL sur stdin -> acore_world
wscalar() { printf '%s\n' "$1" | wsql 2> /dev/null | head -n1; }

container_running() {
    [ "$(docker inspect --format '{{.State.Status}}' "$UUID" 2> /dev/null)" = "running" ]
}

require_db() {
    if ! container_running; then
        fail "Le serveur ${UUID:0:8} n'est pas démarré. Démarre-le dans le panel (la base interne tourne dans le conteneur), puis relance."
        return 1
    fi
    if [ ! -f "$VOL/scripts/common.sh" ]; then
        fail "scripts/common.sh absent du volume : l'egg n'est pas installé sur ce serveur."
        return 1
    fi
    local v
    v=$(wscalar "SELECT CONCAT(VERSION(), ' / ', DATABASE())")
    if [ -z "$v" ]; then
        fail "Connexion à acore_world impossible. Le worldserver a-t-il fini son premier démarrage ? Voir logs/DBErrors.log."
        return 1
    fi
    good "Connexion acore_world OK (MySQL $v)"
}

# -----------------------------------------------------------------------------
#  Vérifications (pré-vol)
# -----------------------------------------------------------------------------
manifest_query() {   # manifest_query <world|locale> -> colonnes manquantes
    local part
    part=$(awk -F'\t' -v f="$1" '$1 == f { printf "%s SELECT \x27%s\x27 AS t, \x27%s\x27 AS c\n", (n++ ? "UNION ALL" : ""), $2, $3 }' "$MANIFEST")
    [ -z "$part" ] && return 0
    printf 'SELECT CONCAT(x.t, %s, x.c) FROM (%s) x LEFT JOIN information_schema.COLUMNS i ON i.TABLE_SCHEMA = DATABASE() AND i.TABLE_NAME = x.t AND i.COLUMN_NAME = x.c WHERE i.COLUMN_NAME IS NULL;\n' "'.'" "$part" | wsql
}

# Colonnes qui changent selon la version d'AzerothCore (lignes variant/optional du manifest).
# Le SQL du pack est écrit avec creature.`id1` et item_template.`StatsCount` ; adapt_sql le
# réécrit pour ta base avant de l'appliquer.
CRE_ID_COL=""
HAS_STATSCOUNT=""
detect_schema() {
    local names n list="" arr=()
    names=$(awk -F'\t' '$1 == "variant" && $2 == "creature" { print $3 }' "$MANIFEST")
    names="${names:-id1|id|entry}"
    IFS='|' read -r -a arr <<< "$names"
    for n in "${arr[@]}"; do list+="${list:+, }'$n'"; done
    CRE_ID_COL=$(wscalar "SELECT COLUMN_NAME FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'creature' AND COLUMN_NAME IN ($list) ORDER BY FIELD(COLUMN_NAME, $list) LIMIT 1")
    HAS_STATSCOUNT=$(wscalar "SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'item_template' AND COLUMN_NAME = 'StatsCount'")
    if [ -z "$CRE_ID_COL" ]; then
        fail "Table creature : aucune colonne d'entrée trouvée parmi ${names//|/, }."
        return 1
    fi
    good "Schéma détecté : creature.$CRE_ID_COL, item_template.StatsCount $([ "$HAS_STATSCOUNT" = "1" ] && echo présent || echo "absent (lignes retirées)") : SQL adapté automatiquement."
}

adapt_sql() {   # stdin -> stdout, selon detect_schema
    local col="${CRE_ID_COL:-id1}"
    if [ "$HAS_STATSCOUNT" = "1" ]; then
        sed -e "s/\`id1\`/\`$col\`/g"
    else
        sed -e "s/\`id1\`/\`$col\`/g" -e '/^UPDATE `item_template` SET `StatsCount`/d'
    fi
}

INSTALLED_VERSION=""
CONFLICTS=0
preflight() {
    title "Vérifications : ${S_REALM[$IDX]} (${UUID:0:8})"
    require_db || return 1
    local missing rc=0
    detect_schema || rc=1
    missing=$(manifest_query world)
    if [ -n "$missing" ]; then
        fail "Colonnes absentes de ta base (schéma AzerothCore différent de celui attendu) :"
        printf '    %s\n' $missing
        fail "Installation impossible : envoie ces noms de colonnes au développeur du pack pour l'adapter à ta version d'AzerothCore."
        rc=1
    else
        good "Schéma acore_world compatible ($(awk -F'\t' '$1 == "world"' "$MANIFEST" | wc -l) colonnes vérifiées)."
    fi
    missing=$(manifest_query locale)
    [ -n "$missing" ] && warn "Tables *_locale incomplètes : le fichier optionnel frFR sera ignoré." || good "Tables *_locale compatibles."

    INSTALLED_VERSION=$(wscalar "SELECT v FROM morrowveil_meta WHERE k = 'version'" 2> /dev/null)
    local counts
    counts=$(wscalar "SELECT CONCAT_WS(' ', (SELECT COUNT(*) FROM creature_template WHERE entry BETWEEN $ID_MIN AND $ID_MAX), (SELECT COUNT(*) FROM item_template WHERE entry BETWEEN $ID_MIN AND $ID_MAX), (SELECT COUNT(*) FROM quest_template WHERE ID BETWEEN $ID_MIN AND $ID_MAX), (SELECT COUNT(*) FROM gameobject_template WHERE entry BETWEEN $ID_MIN AND $ID_MAX))")
    read -r c_cre c_item c_quest c_go <<< "${counts:-0 0 0 0}"
    if [ -n "$INSTALLED_VERSION" ]; then
        good "Morrowveil $INSTALLED_VERSION déjà installé (créatures $c_cre, objets $c_item, quêtes $c_quest, GO $c_go) : l'installation le remplacera."
        CONFLICTS=0
    elif [ "$((c_cre + c_item + c_quest + c_go))" -gt 0 ]; then
        warn "La plage $ID_MIN-$ID_MAX est DÉJÀ utilisée par un autre contenu : créatures $c_cre, objets $c_item, quêtes $c_quest, GO $c_go."
        warn "Installer Morrowveil SUPPRIMERAIT ces entrées. Exemples :"
        wscalar "SELECT GROUP_CONCAT(CONCAT(entry, ' ', name) SEPARATOR ' | ') FROM (SELECT entry, name FROM creature_template WHERE entry BETWEEN $ID_MIN AND $ID_MAX LIMIT 5) z" | sed 's/^/    /'
        CONFLICTS=1
    else
        good "Plage d'identifiants $ID_MIN-$ID_MAX libre."
        CONFLICTS=0
    fi

    case "${S_ALE[$IDX]}" in
        compilé) good "mod-ale (Lua) : compilé. Scripts lus dans /home/container/lua_scripts." ;;
        demandé*) warn "mod-ale est dans MODULES_LIST mais pas encore compilé : lance « Reinstall » dans le panel." ;;
        *) warn "mod-ale absent : ajoute « mod-ale » à la variable MODULES_LIST du serveur, puis « Reinstall » (recompilation)."
           warn "Sans Lua, le contenu SQL fonctionne, mais pas : ambiance, rituel (quête 6), éclaireurs (quête 8), mécaniques du Colosse, commandes .mv." ;;
    esac
    local tele
    tele=$(wscalar "SELECT COUNT(*) FROM game_tele WHERE name IN ('Darkshire','TheRottingOrchard','RavenHillCemetery','RavenHill','DeadwindPass','DeadwindRavine','ManorMistmantle')")
    info "Repères game_tele trouvés : ${tele:-0}/7 (les absents utilisent des coordonnées de secours, signalées dans le rapport)."
    df -h "$VOL" 2> /dev/null | awk 'NR == 2 { printf "\033[0m[Morrowveil] Espace libre sur le volume : %s\n", $4 }'
    return $rc
}

# -----------------------------------------------------------------------------
#  Sauvegarde / restauration
# -----------------------------------------------------------------------------
LAST_BACKUP=""
backup_world() {
    title "Sauvegarde de acore_world"
    require_db || return 1
    local f tmp
    f="$BACKUP_DIR/${UUID:0:8}_acore_world_$(date +%Y%m%d_%H%M%S).sql.gz"
    tmp="$f.part"
    info "mysqldump en cours (quelques dizaines de secondes)..."
    if in_container 'dump_database "$WORLD_INFO"' 2> "$tmp.err" | gzip -c > "$tmp" && [ "$(gzip -dc "$tmp" | head -c 4096 | wc -c)" -gt 1000 ]; then
        mv "$tmp" "$f"; rm -f "$tmp.err"; chmod 600 "$f"
        LAST_BACKUP="$f"
        good "Sauvegarde : $f ($(du -h "$f" | cut -f1))"
        return 0
    fi
    fail "Sauvegarde échouée : $(tail -n 3 "$tmp.err" 2> /dev/null)"
    rm -f "$tmp" "$tmp.err"
    return 1
}

restore_world() {
    title "Restauration de acore_world"
    require_db || return 1
    local files=() i
    mapfile -t files < <(ls -1t "$BACKUP_DIR/${UUID:0:8}"_acore_world_*.sql.gz 2> /dev/null)
    if [ "${#files[@]}" -eq 0 ]; then warn "Aucune sauvegarde pour ce serveur dans $BACKUP_DIR."; return 1; fi
    for i in "${!files[@]}"; do printf '  %s) %s (%s)\n' "$((i + 1))" "$(basename "${files[$i]}")" "$(du -h "${files[$i]}" | cut -f1)"; done
    ask "Sauvegarde à restaurer (numéro)" "1"
    [[ "$REPLY" =~ ^[0-9]+$ ]] && [ "$REPLY" -ge 1 ] && [ "$REPLY" -le "${#files[@]}" ] || { warn "Choix invalide."; return 1; }
    local f="${files[$((REPLY - 1))]}"
    warn "acore_world sera ENTIÈREMENT remplacée par $(basename "$f")."
    local a
    read -r -p "Tape RESTAURER pour confirmer : " a || a=""
    [ "$a" = "RESTAURER" ] || { info "Annulé."; return 1; }
    if gzip -dc "$f" | wsql; then
        good "Restauration terminée. Redémarre le worldserver : tape « server restart 30 » dans la console du panel."
    else
        fail "La restauration a échoué (voir le message MySQL ci-dessus)."
        return 1
    fi
}

# -----------------------------------------------------------------------------
#  Installation
# -----------------------------------------------------------------------------
install_lua() {
    local owner dest
    owner=$(owner_of_volume)
    dest="$VOL/lua_scripts/morrowveil"
    install -d -o "${owner%%:*}" -g "${owner##*:}" -m 755 "$VOL/lua_scripts" "$dest"
    install -o "${owner%%:*}" -g "${owner##*:}" -m 644 "$LUA_FILE" "$dest/morrowveil.lua"
    good "Script Lua copié : lua_scripts/morrowveil/morrowveil.lua"
}

do_install() {
    preflight || { fail "Vérifications en échec : installation annulée."; return 1; }
    if [ "$CONFLICTS" = "1" ]; then
        if [ "${MV_YES:-0}" = "1" ] && [ "${MV_FORCE:-0}" != "1" ]; then
            fail "Plage d'IDs occupée : relance en interactif, ou avec MV_FORCE=1 si tu acceptes de supprimer ces entrées."
            return 1
        fi
        confirm "Supprimer ces entrées existantes et installer quand même ?" || { info "Annulé."; return 1; }
    fi
    local cap="${MV_CAP:-}"
    if [ -z "$cap" ]; then
        ask "Niveau maximum de ton serveur (80 ou 60)" "80"; cap="$REPLY"
    fi
    [ "$cap" = "80" ] || [ "$cap" = "60" ] || { fail "Niveau maximum $cap non géré (80 ou 60)."; return 1; }
    local sqlf="$PACK_DIR/sql/cap$cap/morrowveil_world.sql"
    info "Fichier : sql/cap$cap/morrowveil_world.sql"
    confirm "Installer Morrowveil (niveau max $cap) sur ${S_REALM[$IDX]} (${UUID:0:8}) ?" || { info "Annulé."; return 1; }

    backup_world || { fail "Pas de sauvegarde, pas d'installation."; return 1; }

    title "Application du SQL"
    local log="$BACKUP_DIR/${UUID:0:8}_install_$(date +%Y%m%d_%H%M%S).log"
    if adapt_sql < "$sqlf" | wsql > "$log" 2>&1; then
        good "SQL appliqué (transaction validée)."
    else
        fail "Le SQL a échoué : la transaction a été annulée, la base est inchangée (sauf la petite table morrowveil_meta)."
        tail -n 5 "$log" | sed 's/^/    /'
        fail "Journal complet : $log ; sauvegarde : $LAST_BACKUP"
        return 1
    fi
    if grep -q '^\[' "$log"; then
        warn "Rapport (valeurs de secours utilisées, rien de bloquant) :"
        grep '^\[' "$log" | sed 's/^/    /'
    else
        good "Rapport : tous les modèles, apparences et repères ont été trouvés dans ta base."
    fi
    grep -E '^(PNJ|Objets de jeu|Quetes)' "$log" | sed 's/^/    /'

    local loc="${MV_LOCALE:-}"
    if [ -z "$loc" ]; then
        if confirm "Copier aussi les textes dans les tables *_locale (frFR) ? (facultatif, inutile pour l'affichage)"; then loc=1; else loc=0; fi
    fi
    if [ "$loc" = "1" ]; then
        if [ -n "$(manifest_query locale)" ]; then warn "Tables *_locale incompatibles : étape ignorée."
        elif wsql < "$PACK_DIR/sql/morrowveil_locale_frFR.sql" >> "$log" 2>&1; then good "Textes frFR copiés."
        else warn "Copie frFR échouée (sans conséquence) : voir $log"; fi
    fi

    install_lua

    title "Terminé"
    good "Morrowveil est installé. Il reste à redémarrer le worldserver pour charger le contenu :"
    printf '    %sserver restart 30%s   (à taper dans la console du serveur, dans le panel Pterodactyl)\n' "$B" "$R"
    case "${S_ALE[$IDX]}" in
        compilé) info "Après le redémarrage, le journal doit afficher : [Morrowveil] script 1.0.0 chargé ; SQL installé." ;;
        *) warn "mod-ale n'est pas compilé : ajoute « mod-ale » à MODULES_LIST puis « Reinstall » pour activer la partie Lua." ;;
    esac
    info "Guide de vérification en jeu : docs/05_verification.md (commandes .tele MvBourg, .quest add 900001, .mv etat...)."
    info "Journal : $log"
}

# -----------------------------------------------------------------------------
#  Neutraliser Sombre-Comté (gardes et PNJ de l'Alliance amicaux pour tous)
# -----------------------------------------------------------------------------
do_neutralize() {
    title "Neutraliser Sombre-Comté (optionnel)"
    require_db || return 1
    detect_schema || return 1
    info "Les gardes et PNJ de Sombre-Comté appartiennent à l'Alliance : ils attaquent les joueurs de la Horde."
    info "Cette action rend AMICAUX POUR TOUS (faction 35) les PNJ de l'Alliance à moins de $DARKSHIRE_RADIUS m du bourg."
    info "Les factions d'origine sont gardées dans la table mv_backup_faction (restaurées à la désinstallation)."
    local where list
    where="c.map = 0 AND t.entry < $ID_MIN AND t.faction NOT IN (35, 7, 14, 16, 17, 21, 22, 24, 31, 32, 48, 54, 90, 188, 189) AND (t.npcflag > 0 OR t.type = 7) AND POW(c.position_x - @x, 2) + POW(c.position_y - @y, 2) <= POW($DARKSHIRE_RADIUS, 2)"
    list=$(printf '%s\n' "SET @x := (SELECT position_x FROM game_tele WHERE name = 'Darkshire' LIMIT 1), @y := (SELECT position_y FROM game_tele WHERE name = 'Darkshire' LIMIT 1);
SELECT t.entry, t.faction, COUNT(*), t.name FROM creature c JOIN creature_template t ON t.entry = c.$CRE_ID_COL WHERE $where GROUP BY t.entry, t.faction, t.name ORDER BY t.name;" | wsql)
    if [ -z "$list" ]; then warn "Aucun PNJ concerné (téléport Darkshire absent, ou déjà neutralisé)."; return 0; fi
    printf '  %sentrée  faction  nb  nom%s\n' "$B" "$R"
    printf '%s\n' "$list" | awk -F'\t' '{ printf "  %-7s %-8s %-3s %s\n", $1, $2, $3, $4 }'
    warn "Ces modèles de PNJ deviennent amicaux PARTOUT où ils apparaissent (en pratique : à Sombre-Comté)."
    confirm "Appliquer ?" || { info "Annulé."; return 1; }
    backup_world || return 1
    printf '%s\n' "SET @x := (SELECT position_x FROM game_tele WHERE name = 'Darkshire' LIMIT 1), @y := (SELECT position_y FROM game_tele WHERE name = 'Darkshire' LIMIT 1);
CREATE TABLE IF NOT EXISTS mv_backup_faction (entry INT UNSIGNED NOT NULL PRIMARY KEY, faction INT UNSIGNED NOT NULL) ENGINE=InnoDB;
INSERT IGNORE INTO mv_backup_faction (entry, faction) SELECT DISTINCT t.entry, t.faction FROM creature c JOIN creature_template t ON t.entry = c.$CRE_ID_COL WHERE $where;
UPDATE creature_template SET faction = 35 WHERE entry IN (SELECT entry FROM mv_backup_faction);
SELECT CONCAT('PNJ neutralises : ', COUNT(*)) FROM mv_backup_faction;" | wsql \
        && good "Fait. Redémarre le worldserver (server restart 30) pour l'appliquer." \
        || fail "Échec : base inchangée pour la partie non appliquée (voir le message MySQL)."
}

# -----------------------------------------------------------------------------
#  Désinstallation
# -----------------------------------------------------------------------------
do_uninstall() {
    title "Désinstallation de Morrowveil"
    require_db || return 1
    detect_schema || return 1
    local v
    v=$(wscalar "SELECT v FROM morrowveil_meta WHERE k = 'version'" 2> /dev/null)
    [ -n "$v" ] && info "Version installée : $v" || warn "morrowveil_meta absente : désinstallation quand même (nettoyage de la plage $ID_MIN-$ID_MAX)."
    warn "Tout le contenu de la plage $ID_MIN-$ID_MAX sera supprimé de acore_world, et la météo d'origine restaurée."
    confirm "Désinstaller Morrowveil de ${S_REALM[$IDX]} (${UUID:0:8}) ?" || { info "Annulé."; return 1; }
    backup_world || return 1
    if [ "$(wscalar "SELECT COUNT(*) FROM information_schema.tables WHERE table_schema = DATABASE() AND table_name = 'mv_backup_faction'")" = "1" ]; then
        printf '%s\n' "UPDATE creature_template t JOIN mv_backup_faction b ON b.entry = t.entry SET t.faction = b.faction; DROP TABLE mv_backup_faction;" | wsql \
            && good "Factions de Sombre-Comté restaurées." || warn "Restauration des factions échouée (table mv_backup_faction conservée)."
    fi
    if adapt_sql < "$PACK_DIR/sql/morrowveil_uninstall.sql" | wsql; then good "SQL retiré."; else fail "Échec du SQL de désinstallation."; return 1; fi
    if [ -d "$VOL/lua_scripts/morrowveil" ]; then rm -rf -- "$VOL/lua_scripts/morrowveil" && good "Script Lua retiré."; fi
    good "Désinstallé. Redémarre le worldserver : server restart 30"
}

# -----------------------------------------------------------------------------
#  Menu
# -----------------------------------------------------------------------------
menu() {
    while :; do
        title "Morrowveil : ${S_REALM[$IDX]} (${UUID:0:8})"
        cat << EOF
  1) Vérifier (connexion, schéma, plage d'IDs, mod-ale)
  2) Sauvegarder acore_world maintenant
  3) Installer / mettre à jour Morrowveil (sauvegarde automatique avant)
  4) Neutraliser Sombre-Comté pour la Horde (optionnel)
  5) Désinstaller Morrowveil
  6) Restaurer une sauvegarde de acore_world
  7) Changer de serveur
  0) Quitter
EOF
        ask "Action" "1"
        case "$REPLY" in
            1) preflight ;;
            2) backup_world ;;
            3) do_install ;;
            4) do_neutralize ;;
            5) do_uninstall ;;
            6) restore_world ;;
            7) scan_servers; print_servers; select_server "" ;;
            0|q|Q) exit 0 ;;
            *) warn "Choix inconnu." ;;
        esac
    done
}

main() {
    require
    self_update "$@"
    scan_servers
    print_servers
    select_server "${MV_SERVER:-}"
    case "${MV_ACTION:-}" in
        "") menu ;;
        check) preflight ;;
        backup) backup_world ;;
        install) do_install ;;
        neutralize) do_neutralize ;;
        uninstall) do_uninstall ;;
        *) fail "MV_ACTION inconnue : ${MV_ACTION}"; exit 1 ;;
    esac
}

main "$@"
