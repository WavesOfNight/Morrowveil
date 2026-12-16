-- ---------------------------------------------------------------------------
--  OUTILS COMMUNS
-- ---------------------------------------------------------------------------
local QUEST_INCOMPLETE, QUEST_COMPLETE = 3, 1
MV.QUEST_INCOMPLETE, MV.QUEST_COMPLETE = QUEST_INCOMPLETE, QUEST_COMPLETE

function MV.Log(msg)
    print("[Morrowveil] " .. msg)
end

function MV.Debug(msg)
    if MV.CFG.DEBUG then MV.Log(msg) end
end

-- Appel protégé d'une méthode qui peut ne pas exister selon la version du moteur Lua
function MV.Try(obj, method, ...)
    if not obj then return false end
    local okGet, f = pcall(function() return obj[method] end)
    if not okGet or type(f) ~= "function" then return false end
    return pcall(f, obj, ...)
end

function MV.Has(obj, method)
    local okGet, f = pcall(function() return obj[method] end)
    return okGet and type(f) == "function"
end

-- Message au centre de l'écran (repli : fenêtre de discussion)
function MV.Center(player, text)
    if not player then return end
    if not MV.Try(player, "SendAreaTriggerMessage", text) then
        MV.Try(player, "SendBroadcastMessage", text)
    end
end

function MV.Chat(player, text)
    if player then MV.Try(player, "SendBroadcastMessage", text) end
end

function MV.Whisper(player, text)
    MV.Chat(player, MV.COLOR.VIOLET .. text .. MV.COLOR.FIN)
end

function MV.HasQuestIncomplete(player, questId)
    return player and player:GetQuestStatus(questId) == QUEST_INCOMPLETE
end

function MV.Pick(list)
    if not list or #list == 0 then return nil end
    return list[math.random(1, #list)]
end

function MV.Split(text)
    local out = {}
    for w in string.gmatch(text or "", "%S+") do table.insert(out, w) end
    return out
end

function MV.PlayersInWorld()
    local ok, list = pcall(GetPlayersInWorld)
    if ok and list then return list end
    return {}
end

function MV.PlayersInZones(zones)
    local out = {}
    for _, p in ipairs(MV.PlayersInWorld()) do
        if zones[p:GetZoneId()] then table.insert(out, p) end
    end
    return out
end

-- Nom de la colonne d'entrée de la table creature : id1 ou id selon la version d'AzerothCore
MV.CRE_ID = "id1"
do
    local ok, q = pcall(WorldDBQuery, "SELECT COLUMN_NAME FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() "
        .. "AND TABLE_NAME = 'creature' AND COLUMN_NAME IN ('id1', 'id', 'entry') ORDER BY FIELD(COLUMN_NAME, 'id1', 'id', 'entry') LIMIT 1")
    if ok and q then MV.CRE_ID = q:GetString(0) end
end

-- Téléports Morrowveil (lus dans game_tele, mis en cache)
MV._tele = {}
function MV.Tele(name)
    if MV._tele[name] then return MV._tele[name] end
    local q = WorldDBQuery(string.format(
        "SELECT position_x, position_y, position_z, orientation, map FROM game_tele WHERE name = '%s' LIMIT 1", name))
    if not q then return nil end
    local t = { x = q:GetFloat(0), y = q:GetFloat(1), z = q:GetFloat(2), o = q:GetFloat(3), map = q:GetUInt32(4) }
    MV._tele[name] = t
    return t
end

-- Paquets client 3.3.5a (build 12340)
local SMSG_LOGIN_SETTIMESPEED = 0x042
local SMSG_WEATHER = 0x2F4

local function packedTime(t, hour, minute)
    return (t.year - 2000) * 16777216 + (t.month - 1) * 1048576 + (t.day - 1) * 16384
        + (t.wday - 1) * 2048 + hour * 64 + minute
end

-- night = true : heure de nuit forcée ; false : heure réelle du serveur
function MV.SendTime(player, night)
    local now = os.time()
    local okT, gt = pcall(GetGameTime)
    if okT and type(gt) == "number" and gt > 1000000000 then now = gt end
    local t = os.date("*t", now)
    local h, m = t.hour, t.min
    if night then h, m = MV.CFG.NIGHT_HOUR, MV.CFG.NIGHT_MINUTE end
    local p = CreatePacket(SMSG_LOGIN_SETTIMESPEED, 12)
    p:WriteULong(packedTime(t, h, m))
    p:WriteFloat(0.01666667)
    p:WriteULong(0)
    player:SendPacket(p)
end

-- Type de météo -> état client
function MV.WeatherState(wtype, grade)
    if wtype == 1 then
        if grade < 0.25 then return 3 elseif grade < 0.7 then return 4 else return 5 end
    elseif wtype == 2 then
        if grade < 0.25 then return 6 elseif grade < 0.7 then return 7 else return 8 end
    elseif wtype == 3 then
        if grade < 0.25 then return 22 elseif grade < 0.7 then return 41 else return 42 end
    end
    return wtype  -- 0, 86, 90 : identiques
end

function MV.SendWeather(player, wtype, grade)
    local p = CreatePacket(SMSG_WEATHER, 9)
    p:WriteULong(MV.WeatherState(wtype, grade))
    p:WriteFloat(grade)
    p:WriteUByte(0)
    player:SendPacket(p)
end
