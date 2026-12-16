-- ---------------------------------------------------------------------------
--  VOIX DE PROXIMITÉ (Mumble)
--
--  Ce script exporte la position des joueurs qui ont activé la voix (fichier
--  positions.tsv, 5 fois par seconde) dans le dossier partagé avec le pont
--  morrowveil-voix, lit en retour leur état (statut.tsv) et le transmet à l'addon
--  MorrowveilVoix (messages d'addon) ou, sans addon, dans la discussion.
--
--  Inactif tant que <DIR>/config.txt n'existe pas avec actif=1 : c'est le menu
--  « Voix de proximité » du script de déploiement qui le crée.
--
--  Joueurs :  .voix  (lien Mumble et clé de l'appli)   .voix on|off   .voix reset
-- ---------------------------------------------------------------------------
local C = MV.CFG.VOIX
local V = { actif = false, cfg = {}, comptes = {}, addon = {}, vu = {}, seq = 0, statut = nil, erreur = nil }
MV.VOIX = V

local ALPHABET = "ABCDEFGHJKMNPQRSTUVWXYZ23456789"
local ETATS_CHAT = {
    lie = "connecté",
    attente = "connexion à Mumble en cours",
    absent = "pas connecté à Mumble",
    conflit = "ce nom Mumble est lié à un autre ordinateur (tape .voix reset si c'est bien toi)",
    mumble_hs = "serveur Mumble injoignable",
    pont = "service vocal hors ligne",
}

local function say(player, text) MV.Chat(player, MV.COLOR.BLEU .. "[Voix] " .. MV.COLOR.FIN .. text) end

local function fichier(nom) return C.DIR .. "/" .. nom end

local function ecrireAtomique(nom, contenu)
    if not io or not io.open then return false end
    local tmp = fichier(nom .. ".tmp")
    local f = io.open(tmp, "w")
    if not f then
        if V.erreur ~= nom then
            V.erreur = nom
            MV.Log("voix : écriture impossible dans " .. C.DIR .. " (" .. nom .. ").")
        end
        return false
    end
    f:write(contenu)
    f:close()
    V.erreur = nil
    return os.rename(tmp, fichier(nom))
end

local function lireConfig()
    local avant = V.actif
    V.actif, V.cfg = false, {}
    if not io or not io.open then return end
    local f = io.open(fichier("config.txt"), "r")
    if not f then
        if avant then MV.Log("voix : config.txt introuvable, voix de proximité désactivée.") end
        return
    end
    for ligne in f:lines() do
        local k, v = ligne:match("^%s*([%w_]+)%s*=%s*(.-)%s*$")
        if k then V.cfg[k] = v end
    end
    f:close()
    V.actif = V.cfg.actif == "1" and (V.cfg.hote or "") ~= ""
    if V.actif and not avant then
        MV.Log("voix de proximité active (Mumble " .. V.cfg.hote .. ":" .. (V.cfg.port_mumble or "64738") .. ").")
    elseif avant and not V.actif then
        MV.Log("voix de proximité désactivée (config.txt).")
    end
end

-- Codes par compte (table créée ici : rien à réinstaller côté SQL)
local function chargerComptes()
    pcall(WorldDBQuery, "CREATE TABLE IF NOT EXISTS mv_voix ("
        .. "compte INT UNSIGNED NOT NULL PRIMARY KEY, code CHAR(9) NOT NULL, "
        .. "actif TINYINT UNSIGNED NOT NULL DEFAULT 1, rv INT UNSIGNED NOT NULL DEFAULT 1, "
        .. "maj TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP"
        .. ") ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='Morrowveil : voix de proximité'")
    V.comptes = {}
    local ok, q = pcall(WorldDBQuery, "SELECT compte, code, actif, rv FROM mv_voix")
    if ok and q then
        repeat
            V.comptes[q:GetUInt32(0)] = { code = q:GetString(1), actif = q:GetUInt32(2), rv = q:GetUInt32(3) }
        until not q:NextRow()
    end
end

local function exporterCodes()
    local lignes = { "# codes 1" }
    for acc, c in pairs(V.comptes) do
        lignes[#lignes + 1] = string.format("C\t%d\t%s\t%d\t%d", acc, c.code, c.rv, c.actif)
    end
    ecrireAtomique("codes.tsv", table.concat(lignes, "\n") .. "\n")
end

local function aleatoire(n)
    local octets
    local f = io and io.open and io.open("/dev/urandom", "rb")
    if f then
        octets = f:read(n)
        f:close()
    end
    local out = {}
    for i = 1, n do
        local b = (octets and octets:byte(i) or 0) + math.random(0, 255)
        local k = (b % #ALPHABET) + 1
        out[i] = ALPHABET:sub(k, k)
    end
    return table.concat(out)
end

local function sauverCompte(acc)
    local c = V.comptes[acc]
    WorldDBExecute(string.format("REPLACE INTO mv_voix (compte, code, actif, rv) VALUES (%d, '%s', %d, %d)",
        acc, c.code, c.actif, c.rv))
    exporterCodes()
end

local function compteDe(player, creer)
    local acc = player:GetAccountId()
    local c = V.comptes[acc]
    if not c and creer then
        local s = aleatoire(8)
        c = { code = s:sub(1, 4) .. "-" .. s:sub(5, 8), actif = 1, rv = 1 }
        V.comptes[acc] = c
        sauverCompte(acc)
    end
    return c, acc
end

-- Liens
local function urlenc(s)
    return (tostring(s):gsub("[^%w%-%._~]", function(ch) return string.format("%%%02X", ch:byte()) end))
end

local function lienMumble(player)
    return string.format("mumble://%s:%s@%s:%s/%s?version=1.2.0&title=Morrowveil",
        urlenc(player:GetName()), urlenc(V.cfg.mdp_mumble or ""), V.cfg.hote, V.cfg.port_mumble or "64738",
        urlenc(V.cfg.canal or "Accueil"))
end

local function cleAppli(c)
    return string.format("mvvoix://%s:%s/%s", V.cfg.hote, V.cfg.port_passerelle or "64740", c.code)
end

-- Export des positions (joueurs dont le compte a un code ; drapeau = voix active)
local function lignePosition(p)
    local c = V.comptes[p:GetAccountId()]
    if not c then return nil end
    local x, y, z, o = p:GetLocation()
    return string.format("P\t%d\t%d\t%s\t%d\t%d\t%d\t%.2f\t%.2f\t%.2f\t%.3f\t%d\t%d\t%d",
        p:GetGUIDLow(), p:GetAccountId(), p:GetName(), p:GetMapId(), p:GetInstanceId(), p:GetZoneId(),
        x, y, z, o, p:GetTeam(), p:IsDead() and 1 or 0, c.actif)
end

local function exporterPositions()
    if not V.actif then return end
    V.seq = V.seq + 1
    local lignes = { string.format("# morrowveil-voix 1 %d %d", V.seq, os.time()) }
    for _, p in ipairs(MV.PlayersInWorld()) do
        local ok, ligne = pcall(lignePosition, p)
        if ok and ligne then lignes[#lignes + 1] = ligne end
    end
    ecrireAtomique("positions.tsv", table.concat(lignes, "\n") .. "\n")
end

-- Retour du pont
local function lireStatut()
    V.statut = nil
    local f = io and io.open and io.open(fichier("statut.tsv"), "r")
    if not f then return end
    local tete = f:read("*l") or ""
    local st = { t = tonumber(tete:match("^# statut %d+ (%d+)")) or 0, mumble = tete:find("mumble=1", 1, true) ~= nil,
                 joueurs = {} }
    for ligne in f:lines() do
        local g, etat, salon, d3, proches = ligne:match("^U\t(%d+)\t([^\t]*)\t([^\t]*)\t([^\t]*)\t?(.*)$")
        if g then st.joueurs[tonumber(g)] = { etat = etat, salon = salon, d3 = d3, proches = proches } end
    end
    f:close()
    V.statut = st
end

local function etatDe(player)
    if not V.actif then return "NV", "", "0", "" end
    local c = V.comptes[player:GetAccountId()]
    if not c then return "SANS", "", "0", "" end
    if c.actif ~= 1 then return "OFF", "", "0", "" end
    local st = V.statut
    if not st or os.time() - st.t > 10 then return "pont", "", "0", "" end
    if not st.mumble then return "mumble_hs", "", "0", "" end
    local j = st.joueurs[player:GetGUIDLow()]
    if not j then return "attente", "", "0", "" end
    return j.etat, j.salon, j.d3, j.proches
end

local function addon(player, msg)
    if #msg > 240 then msg = msg:sub(1, 240) end
    MV.Try(player, "SendAddonMessage", C.PREFIXE, msg, 7, player)
end

local function envoyerConfig(player)
    if not V.actif then addon(player, "NV") return end
    local c = compteDe(player, false)
    if not c then addon(player, "CF\t0\t\t") return end
    addon(player, string.format("CF\t%d\t%s\t%s", c.actif, c.code, cleAppli(c)))
    addon(player, "LK\t" .. lienMumble(player))
end

local function suivreEtats()
    if not V.actif then return end
    lireStatut()
    local maintenant = os.time()
    for _, p in ipairs(MV.PlayersInWorld()) do
        local g = p:GetGUIDLow()
        local etat, salon, d3, proches = etatDe(p)
        local vu = V.vu[g]
        if not vu then
            vu = { depuis = maintenant }
            V.vu[g] = vu
        end
        local cle = etat .. "\t" .. salon .. "\t" .. d3 .. "\t" .. proches
        if V.addon[g] then
            if vu.envoye ~= cle or maintenant - (vu.quand or 0) >= 20 then
                addon(p, "ST\t" .. cle)
                vu.envoye, vu.quand = cle, maintenant
            end
        elseif etat ~= "SANS" and etat ~= "NV" and etat ~= "OFF" and maintenant - vu.depuis >= 6
            and vu.chat ~= etat .. salon then
            -- Joueur sans addon : on ne signale que les changements d'état utiles
            if etat == "lie" then
                say(p, "connecté à Mumble" .. (salon ~= "" and (" (" .. salon .. ")") or "")
                    .. (d3 == "1" and ", son 3D actif." or "."))
            elseif ETATS_CHAT[etat] and (vu.chat or etat ~= "attente") then
                say(p, ETATS_CHAT[etat] .. ".")
            end
            vu.chat = etat .. salon
        end
    end
end

-- Commandes et addon
local function aide(player)
    say(player, ".voix : ton lien Mumble et la clé de l'appli Morrowveil Voix (son 3D)")
    say(player, ".voix on | off : active ou coupe ta voix de proximité")
    say(player, ".voix reset : nouveau code (autre ordinateur, ou code partagé par erreur)")
end

local function infos(player)
    local c = compteDe(player, true)
    if c.actif ~= 1 then
        c.actif = 1
        sauverCompte(player:GetAccountId())
    end
    say(player, "voix de proximité " .. MV.COLOR.VIOLET .. "activée" .. MV.COLOR.FIN .. ". Dans Mumble, ajoute ce serveur :")
    say(player, "Adresse " .. MV.COLOR.JAUNE .. V.cfg.hote .. MV.COLOR.FIN .. "   Port " .. MV.COLOR.JAUNE
        .. (V.cfg.port_mumble or "64738") .. MV.COLOR.FIN .. "   Nom " .. MV.COLOR.JAUNE .. player:GetName()
        .. MV.COLOR.FIN .. "   Mot de passe " .. MV.COLOR.JAUNE .. (V.cfg.mdp_mumble or "") .. MV.COLOR.FIN)
    say(player, "Code de l'appli Morrowveil Voix (son 3D) : " .. MV.COLOR.JAUNE .. c.code .. MV.COLOR.FIN
        .. "  (serveur " .. V.cfg.hote .. ", port " .. (V.cfg.port_passerelle or "64740") .. ")")
    say(player, "Plus simple : l'addon MorrowveilVoix affiche tout ça à copier (/voix).")
    envoyerConfig(player)
end

local function basculer(player, actif)
    local c, acc = compteDe(player, actif)
    if not c then say(player, "voix déjà coupée.") return end
    c.actif = actif and 1 or 0
    sauverCompte(acc)
    say(player, actif and "voix de proximité activée." or "voix de proximité coupée : Mumble ne te déplace plus.")
    envoyerConfig(player)
end

local function reset(player)
    local c, acc = compteDe(player, true)
    local s = aleatoire(8)
    c.code, c.rv, c.actif = s:sub(1, 4) .. "-" .. s:sub(5, 8), c.rv + 1, 1
    sauverCompte(acc)
    say(player, "nouveau code : " .. MV.COLOR.JAUNE .. c.code .. MV.COLOR.FIN
        .. ". Le prochain ordinateur qui se connecte à Mumble sous ton nom sera le tien.")
    envoyerConfig(player)
end

local function commande(player, words)
    if not V.actif then
        say(player, "la voix de proximité n'est pas installée sur ce serveur.")
        return
    end
    local sub = words[2]
    if not sub or sub == "lien" or sub == "code" then infos(player)
    elseif sub == "on" then basculer(player, true)
    elseif sub == "off" then basculer(player, false)
    elseif sub == "reset" then reset(player)
    else aide(player) end
end

RegisterPlayerEvent(42, function(event, player, command)
    local text = (command or ""):gsub("^[%.!]+", "")
    local words = MV.Split(text:lower())
    if words[1] ~= "voix" then return end
    if not player then return false end
    local ok, err = pcall(commande, player, words)
    if not ok then MV.Log("Erreur commande .voix : " .. tostring(err)) end
    return false
end)

RegisterServerEvent(30, function(event, sender, typ, prefix, msg, target)
    if prefix ~= C.PREFIXE then return end
    if not sender or not MV.Has(sender, "GetGUIDLow") then return false end
    local ok, err = pcall(function()
        local cmd = (msg or ""):match("^(%u+)")
        local g = sender:GetGUIDLow()
        if cmd == "HELLO" then
            V.addon[g] = true
            if V.actif then compteDe(sender, true) end   -- installer l'addon = activer la voix
            envoyerConfig(sender)
            if V.vu[g] then V.vu[g].envoye = nil end
        elseif not V.actif then
            addon(sender, "NV")
        elseif cmd == "INFO" then envoyerConfig(sender)
        elseif cmd == "ON" then basculer(sender, true)
        elseif cmd == "OFF" then basculer(sender, false)
        elseif cmd == "RESET" then reset(sender)
        end
        if V.vu[g] then V.vu[g].envoye = nil end
    end)
    if not ok then MV.Log("Erreur message d'addon voix : " .. tostring(err)) end
    return false
end)

RegisterPlayerEvent(4, function(event, player)   -- déconnexion
    local g = player:GetGUIDLow()
    V.addon[g], V.vu[g] = nil, nil
end)

-- Démarrage
lireConfig()
chargerComptes()
if V.actif then exporterCodes() end
CreateLuaEvent(function()
    local avant = V.actif
    lireConfig()
    if V.actif and not avant then exporterCodes() end
end, C.CONFIG_MS, 0)
CreateLuaEvent(function() pcall(exporterPositions) end, C.EXPORT_MS, 0)
CreateLuaEvent(function()
    local ok, err = pcall(suivreEtats)
    if not ok then MV.Debug("voix : " .. tostring(err)) end
end, C.STATUT_MS, 0)
