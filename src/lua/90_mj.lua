-- ---------------------------------------------------------------------------
--  COMMANDES MJ : .mv ...  (rang MJ >= MV.CFG.GM_MIN_RANK)
-- ---------------------------------------------------------------------------
local TP = { bourg = "MvBourg", tour = "MvTour", sanctuaire = "MvSanctuaire", vergers = "MvVergers",
             cloitre = "MvCloitre", faille = "MvFaille", colosse = "MvColosse" }

local HELP = {
    ".mv tp <bourg|tour|sanctuaire|vergers|cloitre|faille|colosse> : téléportation",
    ".mv etat : version installée, compteurs, météo, rituel",
    ".mv place <clé> : déplace l'élément le plus proche (100 m) à ta position (enregistré en base)",
    ".mv ajouter <clé> : ajoute un nouvel élément permanent à ta position",
    ".mv cles : liste des clés utilisables avec place / ajouter",
    ".mv sol [rayon] : recale au sol, en base, les monstres et objets d'extérieur autour de toi (défaut 150 m)",
    ".mv meteo <orage|pluie|calme|cycle> : météo des zones sombres",
    ".mv nuit <on|off> : nuit forcée",
    ".mv rituel : lance la Lecture Interdite (près de Noctavéda)",
    ".mv lecture : lecture nocturne immédiate (près de Noctavéda)",
}

-- Monstres et objets d'extérieur concernés par .mv sol (les PNJ d'intérieur ne bougent pas)
local GROUND_NPC = {}
for _, k in ipairs({ "LOUP", "EPOUVANTAIL", "CULTISTE", "SPECTRE", "GOLEM", "GARDIEN", "ELEMENTAIRE", "ABERRATION",
                     "AVANTGARDE", "OMBRE", "HALRIC", "VESNA", "TOBBEN", "MARECK" }) do
    table.insert(GROUND_NPC, MV.NPC[k])
end
local GROUND_GO = {}
for _, k in ipairs({ "ARBRE", "LUMIERE", "LANTERNE_NORD", "LANTERNE_LAVOIR", "LANTERNE_CIMETIERE", "BALISE_VERGERS",
                     "BALISE_CHEMIN", "BALISE_LAVOIR", "RELIQUAIRE" }) do
    table.insert(GROUND_GO, MV.GO[k])
end

local function say(player, text) MV.Chat(player, MV.COLOR.JAUNE .. "[Morrowveil] " .. MV.COLOR.FIN .. text) end

local function runOrTell(player, cmd)
    local ok = MV.Try(player, "RunCommand", cmd)
    if ok then
        say(player, "Commande exécutée : ." .. cmd)
    else
        say(player, "Tape toi-même : ." .. cmd)
    end
end

local function cmdPlace(player, key)
    local def = key and MV.PLACE[key]
    if not def then say(player, "Clé inconnue. Voir .mv cles") return end
    if def.kind == "npc" then
        local c = player:GetNearestCreature(100, def.entry)
        if not c then say(player, def.name .. " introuvable à moins de 100 m.") return end
        local guid = c:GetDBTableGUIDLow()
        if not guid or guid == 0 then say(player, "Cette créature n'est pas enregistrée en base (invocation).") return end
        runOrTell(player, "npc move " .. guid)
    else
        local go = player:GetNearestGameObject(100, def.entry)
        if not go then say(player, def.name .. " introuvable à moins de 100 m.") return end
        local ok, sid = MV.Try(go, "GetSpawnId")
        if not ok or not sid or sid == 0 then say(player, "Identifiant de l'objet introuvable : sélectionne-le et utilise .gobject move.") return end
        runOrTell(player, "gobject move " .. sid)
    end
end

local function cmdAdd(player, key)
    local def = key and MV.PLACE[key]
    if not def then say(player, "Clé inconnue. Voir .mv cles") return end
    local x, y, z, o = player:GetLocation()
    local kind = def.kind == "npc" and 1 or 2
    local respawn = def.kind == "npc" and 180 or 30
    local ok = pcall(PerformIngameSpawn, kind, def.entry, player:GetMapId(), player:GetInstanceId(), x, y, z, o, true, respawn)
    if ok then
        say(player, def.name .. " ajouté(e) à ta position et enregistré(e) en base.")
    else
        runOrTell(player, (def.kind == "npc" and "npc add " or "gobject add ") .. def.entry)
    end
end

local function inList(list, v)
    for _, x in ipairs(list) do if x == v then return true end end
    return false
end

local function cmdGround(player, radius)
    radius = tonumber(radius) or 150
    local map = player:GetMap()
    if not map or not MV.Has(map, "GetHeight") then say(player, "Map:GetHeight indisponible sur ce moteur.") return end
    local px, py = player:GetX(), player:GetY()
    local function near(x, y) return (x - px) * (x - px) + (y - py) * (y - py) <= radius * radius end
    local fixed, skipped = 0, 0
    local function fix(sqlSelect, isCreature)
        local q = WorldDBQuery(sqlSelect)
        if not q then return end
        repeat
            local guid, entry = q:GetUInt32(0), q:GetUInt32(1)
            local x, y, z = q:GetFloat(2), q:GetFloat(3), q:GetFloat(4)
            local wanted = isCreature and inList(GROUND_NPC, entry) or (not isCreature and inList(GROUND_GO, entry))
            if wanted and near(x, y) then
                local okH, h = pcall(function() return map:GetHeight(x, y) end)
                if okH and type(h) == "number" and math.abs(h - z) <= 30 then
                    local nz = h + (isCreature and 0.2 or 0.0)
                    WorldDBExecute(string.format("UPDATE `%s` SET position_z = %.3f WHERE guid = %d",
                        isCreature and "creature" or "gameobject", nz, guid))
                    fixed = fixed + 1
                else
                    skipped = skipped + 1
                end
            end
        until not q:NextRow()
    end
    fix(string.format("SELECT guid, %s, position_x, position_y, position_z FROM creature WHERE map = 0 AND %s BETWEEN %d AND %d",
        MV.CRE_ID, MV.CRE_ID, MV.ID_MIN, MV.ID_MAX), true)
    fix(string.format("SELECT guid, id, position_x, position_y, position_z FROM gameobject WHERE map = 0 AND id BETWEEN %d AND %d",
        MV.ID_MIN, MV.ID_MAX), false)
    say(player, fixed .. " élément(s) recalé(s) au sol en base, " .. skipped .. " ignoré(s) (écart > 30 m ou hauteur inconnue). "
        .. "Redémarre le serveur pour les voir à leur nouvelle place.")
end

local function cmdState(player)
    local version, cap, installed = "?", "?", "?"
    local ok, q = pcall(WorldDBQuery, "SELECT k, v FROM morrowveil_meta")
    if ok and q then
        repeat
            local k, v = q:GetString(0), q:GetString(1)
            if k == "version" then version = v elseif k == "cap" then cap = v elseif k == "installed" then installed = v end
        until not q:NextRow()
    else
        say(player, MV.COLOR.ROUGE .. "Table morrowveil_meta absente : le SQL n'est pas installé." .. MV.COLOR.FIN)
    end
    local function count(sql)
        local okC, r = pcall(WorldDBQuery, sql)
        if okC and r then return r:GetUInt32(0) end
        return 0
    end
    say(player, "SQL " .. version .. " (niveau max " .. cap .. ", installé le " .. installed .. "), script " .. MV.VERSION)
    say(player, count(string.format("SELECT COUNT(*) FROM creature WHERE %s BETWEEN %d AND %d", MV.CRE_ID, MV.ID_MIN, MV.ID_MAX)) .. " créatures, "
        .. count(string.format("SELECT COUNT(*) FROM gameobject WHERE id BETWEEN %d AND %d", MV.ID_MIN, MV.ID_MAX)) .. " objets, "
        .. count(string.format("SELECT COUNT(*) FROM quest_template WHERE ID BETWEEN %d AND %d", MV.ID_MIN, MV.ID_MAX)) .. " quêtes en base.")
    local w = MV.CFG.WEATHER_CYCLE[MV.weatherStep]
    say(player, "Nuit forcée : " .. tostring(MV.CFG.FORCE_NIGHT) .. " | météo : étape " .. MV.weatherStep .. " (type " .. w.type .. ")"
        .. (os.time() < MV.calmUntil and " | CALME après la mort du Colosse" or "")
        .. " | rituel : " .. (MV.ritual and "en cours" or "non")
        .. " | joueurs dans les zones sombres : " .. #MV.PlayersInZones(MV.CFG.DARK_ZONES))
end

local function cmdWeather(player, arg)
    if arg == "calme" then
        MV.calmUntil = os.time() + MV.CFG.CALM_AFTER_KILL
    elseif arg == "cycle" then
        MV.calmUntil = 0
    elseif arg == "orage" or arg == "pluie" then
        MV.calmUntil = 0
        for i, w in ipairs(MV.CFG.WEATHER_CYCLE) do
            if (arg == "orage" and w.type == 86) or (arg == "pluie" and w.type == 1) then MV.weatherStep = i break end
        end
    else
        say(player, "Usage : .mv meteo <orage|pluie|calme|cycle>") return
    end
    MV.ApplyWeather()
    say(player, "Météo appliquée aux zones sombres.")
end

local function cmdNight(player, arg)
    if arg ~= "on" and arg ~= "off" then say(player, "Usage : .mv nuit <on|off>") return end
    MV.CFG.FORCE_NIGHT = (arg == "on")
    for _, p in ipairs(MV.PlayersInZones(MV.CFG.DARK_ZONES)) do MV.SendTime(p, MV.CFG.FORCE_NIGHT) end
    say(player, "Nuit forcée : " .. arg .. " (jusqu'au prochain .reload ale ou redémarrage).")
end

local function cmdKeys(player)
    local keys = {}
    for k in pairs(MV.PLACE) do table.insert(keys, k) end
    table.sort(keys)
    say(player, table.concat(keys, ", "))
end

local function handle(player, words)
    local sub = words[2]
    if not sub or sub == "aide" or sub == "help" then
        for _, line in ipairs(HELP) do say(player, line) end
    elseif sub == "tp" then
        local t = TP[words[3] or ""] and MV.Tele(TP[words[3]])
        if not t then say(player, "Lieu inconnu (ou téléports Mv* absents de game_tele).") return end
        player:Teleport(t.map, t.x, t.y, t.z, t.o)
    elseif sub == "etat" then cmdState(player)
    elseif sub == "place" then cmdPlace(player, words[3])
    elseif sub == "ajouter" then cmdAdd(player, words[3])
    elseif sub == "cles" then cmdKeys(player)
    elseif sub == "sol" then cmdGround(player, words[3])
    elseif sub == "meteo" then cmdWeather(player, words[3])
    elseif sub == "nuit" then cmdNight(player, words[3])
    elseif sub == "rituel" or sub == "lecture" then
        local noct = player:GetNearestCreature(40, MV.NPC.NOCTAVEDA)
        if not noct then say(player, "Noctavéda doit être à moins de 40 m.") return end
        if sub == "rituel" then
            MV.ritualLast = 0
            MV.StartRitual(noct, player)
            say(player, "Lecture Interdite lancée. Seuls les joueurs ayant la quête 900006 en cours reçoivent le crédit.")
        else
            MV.ReadingNow(noct)
        end
    else
        say(player, "Sous-commande inconnue. Tape .mv aide")
    end
end

RegisterPlayerEvent(42, function(event, player, command)
    local text = (command or ""):gsub("^[%.!]+", "")
    local words = MV.Split(text:lower())
    if words[1] ~= "mv" then return end
    if not player then
        MV.Log("Les commandes .mv s'utilisent en jeu (personnage MJ).")
        return false
    end
    if player:GetGMRank() < MV.CFG.GM_MIN_RANK then return end
    local ok, err = pcall(handle, player, words)
    if not ok then
        say(player, MV.COLOR.ROUGE .. "Erreur : " .. tostring(err) .. MV.COLOR.FIN)
        MV.Log("Erreur commande .mv : " .. tostring(err))
    end
    return false
end)
