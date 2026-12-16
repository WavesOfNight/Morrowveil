-- =============================================================================
--  Morrowveil 1.0.0 : « Full Dark Fantasy » (mod-ale / Eluna, AzerothCore 3.3.5a)
--  Fichier GÉNÉRÉ par build/build.py depuis src/lua/*.lua : modifie les sources.
--  Réglages : section CONFIG ci-dessous (MV.CFG).
-- =============================================================================
MV = MV or {}
MV.VERSION = '1.0.0'

-- ---------------------------------------------------------------------------
--  IDENTIFIANTS (générés depuis build/content.py)
-- ---------------------------------------------------------------------------
MV.NPC = {
    MARECK = 900001,
    LIRATSU = 900002,
    NOCTAVEDA = 900003,
    YUNNASHH = 900004,
    OSWIN = 900005,
    HESLA = 900006,
    ONDE = 900007,
    HALRIC = 900010,
    VESNA = 900011,
    TOBBEN = 900012,
    LOUP = 900100,
    EPOUVANTAIL = 900101,
    CULTISTE = 900102,
    SPECTRE = 900103,
    GOLEM = 900104,
    GARDIEN = 900105,
    ELEMENTAIRE = 900106,
    ABERRATION = 900107,
    AVANTGARDE = 900108,
    OMBRE = 900109,
    VAELKORR = 900200,
    PHALANGE_G = 900201,
    PHALANGE_D = 900202,
    FRAGMENT = 900203,
    SILHOUETTE = 900290,
    CREDIT_LECTURE = 900300,
}
MV.GO = {
    LANTERNE_NORD = 900010,
    LANTERNE_LAVOIR = 900011,
    LANTERNE_CIMETIERE = 900012,
    LONGUEVUE = 900020,
    RECEPTEUR = 900021,
    COFFRET = 900025,
    PHONOGRAPHE = 900026,
    BALISE_VERGERS = 900030,
    BALISE_CHEMIN = 900031,
    BALISE_LAVOIR = 900032,
    ARBRE = 900040,
    RELIQUAIRE = 900050,
    LUMIERE = 900060,
}
MV.Q = {
    CARREAUX = 900001,
    TOUR = 900002,
    ARCHIVES = 900003,
    SILLON = 900004,
    FREQUENCE = 900005,
    LECTURE = 900006,
    VEINES = 900007,
    ECHO = 900008,
    ENREGISTREMENT = 900009,
    COLOSSE = 900010,
    CONTRAT_VERGERS = 900011,
    CONTRAT_CLOITRE = 900012,
    CONTRAT_FAILLE = 900013,
}
MV.TEXT = { SCOUT_HELP = 900060, SCOUT_THANKS = 900061 }
MV.ID_MIN, MV.ID_MAX = 900000, 909999
MV.MOB_SPELLS = {
    [900101] = { { spell = 5782, min = 18000, max = 26000, target = 'victim' } },  -- Épouvantail Animé
    [900102] = { { spell = 915, min = 6000, max = 9000, target = 'victim' }, { spell = 970, min = 15000, max = 20000, target = 'random' } },  -- Cultiste de l'Orage Silencieux
    [900103] = { { spell = 8122, min = 24000, max = 32000, target = 'self' }, { spell = 2767, min = 12000, max = 16000, target = 'random' } },  -- Spectre Acoustique
    [900104] = { { spell = 8205, min = 14000, max = 20000, target = 'self' } },  -- Golem de Cire Noire
    [900105] = { { spell = 7641, min = 7000, max = 10000, target = 'victim' } },  -- Gardien Corrompu du Cloître
    [900106] = { { spell = 10392, min = 6000, max = 8000, target = 'victim' }, { spell = 10605, min = 14000, max = 18000, target = 'random' } },  -- Élémentaire d'Orage Primordial
    [900107] = { { spell = 5196, min = 15000, max = 20000, target = 'victim' } },  -- Aberration de Mousse-Foudre
    [900108] = { { spell = 20549, min = 15000, max = 20000, target = 'self' }, { spell = 12294, min = 9000, max = 12000, target = 'victim' } },  -- Avant-garde du Colosse
    [900109] = { { spell = 915, min = 5000, max = 7000, target = 'victim' } },  -- Ombre Électrique
}
MV.PLACE = {  -- clés utilisables avec .mv place / .mv ajouter
    mareck = { kind = 'npc', entry = 900001, name = "Veilleur Mareck" },
    liratsu = { kind = 'npc', entry = 900002, name = "Liratsu" },
    noctaveda = { kind = 'npc', entry = 900003, name = "Archiviste Noctavéda" },
    yunnashh = { kind = 'npc', entry = 900004, name = "Yunnashh" },
    oswin = { kind = 'npc', entry = 900005, name = "Oswin Paratonnerre" },
    hesla = { kind = 'npc', entry = 900006, name = "Hesla" },
    onde = { kind = 'npc', entry = 900007, name = "Onde" },
    halric = { kind = 'npc', entry = 900010, name = "Éclaireur Halric" },
    vesna = { kind = 'npc', entry = 900011, name = "Éclaireuse Vesna" },
    tobben = { kind = 'npc', entry = 900012, name = "Éclaireur Tobben" },
    loup = { kind = 'npc', entry = 900100, name = "Loup de Statique" },
    epouvantail = { kind = 'npc', entry = 900101, name = "Épouvantail Animé" },
    cultiste = { kind = 'npc', entry = 900102, name = "Cultiste de l'Orage Silencieux" },
    spectre = { kind = 'npc', entry = 900103, name = "Spectre Acoustique" },
    golem = { kind = 'npc', entry = 900104, name = "Golem de Cire Noire" },
    gardien = { kind = 'npc', entry = 900105, name = "Gardien Corrompu du Cloître" },
    elementaire = { kind = 'npc', entry = 900106, name = "Élémentaire d'Orage Primordial" },
    aberration = { kind = 'npc', entry = 900107, name = "Aberration de Mousse-Foudre" },
    avantgarde = { kind = 'npc', entry = 900108, name = "Avant-garde du Colosse" },
    ombre = { kind = 'npc', entry = 900109, name = "Ombre Électrique" },
    vaelkorr = { kind = 'npc', entry = 900200, name = "Vael'Korr" },
    phalange_g = { kind = 'npc', entry = 900201, name = "Phalange Gauche du Colosse" },
    phalange_d = { kind = 'npc', entry = 900202, name = "Phalange Droite du Colosse" },
    fragment = { kind = 'npc', entry = 900203, name = "Fragment d'Orage" },
    silhouette = { kind = 'npc', entry = 900290, name = "Vael'Korr" },
    lanterne_nord = { kind = 'go', entry = 900010, name = "Lanterne de la Porte Nord" },
    lanterne_lavoir = { kind = 'go', entry = 900011, name = "Lanterne du Lavoir" },
    lanterne_cimetiere = { kind = 'go', entry = 900012, name = "Lanterne du Vieux Cimetière" },
    longuevue = { kind = 'go', entry = 900020, name = "Longue-Vue d'Éther" },
    recepteur = { kind = 'go', entry = 900021, name = "Récepteur d'Ondes" },
    coffret = { kind = 'go', entry = 900025, name = "Coffret d'Archives" },
    phonographe = { kind = 'go', entry = 900026, name = "Phonographe Runique" },
    balise_vergers = { kind = 'go', entry = 900030, name = "Balise Relais des Vergers" },
    balise_chemin = { kind = 'go', entry = 900031, name = "Balise Relais du Chemin des Lanternes" },
    balise_lavoir = { kind = 'go', entry = 900032, name = "Balise Relais du Lavoir Noir" },
    arbre = { kind = 'go', entry = 900040, name = "Arbre Foudroyé" },
    reliquaire = { kind = 'go', entry = 900050, name = "Reliquaire des Sillons" },
    lumiere = { kind = 'go', entry = 900060, name = "Lanterne Chaude" },
}

-- ===== 10_config.lua =====
-- ---------------------------------------------------------------------------
--  CONFIG : tout ce qui se règle sans toucher au reste du script
-- ---------------------------------------------------------------------------
MV.CFG = {
    DEBUG = false,
    GM_MIN_RANK = 2,                 -- rang MJ minimum pour les commandes .mv

    -- Accueil
    -- Nouveaux personnages téléportés au bourg (sauf chevaliers de la mort). Désactivé par défaut :
    -- un niveau 1 ne survit pas hors du bourg, et les gardes de Sombre-Comté attaquent la Horde
    -- tant que l'action « neutraliser » du script de déploiement n'a pas été appliquée.
    FIRST_LOGIN_TELEPORT = false,
    WELCOME_MESSAGE = true,

    -- Ambiance Dark Fantasy
    DARK_ZONES = { [10] = true, [41] = true },  -- 10 = Bois de la Pénombre, 41 = Défilé de Deuillevent
    FORCE_NIGHT = true,              -- heure de nuit envoyée au client dans les zones sombres
    NIGHT_HOUR = 23, NIGHT_MINUTE = 30,
    NIGHT_REFRESH = 300000,          -- ms : renvoi de l'heure de nuit (le client avance l'horloge)
    FORCE_WEATHER = true,
    WEATHER_PERIOD = 120000,         -- ms : changement d'étape du cycle d'orage
    -- type : 0 beau, 1 pluie, 2 neige, 3 tempête de sable, 86 orage (éclairs), 90 pluie noire
    WEATHER_CYCLE = {
        { type = 86, grade = 1.0 },
        { type = 1,  grade = 0.9 },
        { type = 86, grade = 1.0 },
        { type = 90, grade = 0.8 },
        { type = 1,  grade = 0.7 },
    },
    WHISPERS = true,
    WHISPER_PERIOD = 240000,         -- ms
    WHISPER_CHANCE = 30,             -- % par joueur et par passage
    GAZE_PERIOD = 600000,            -- ms : « le Colosse tourne la tête vers le bourg »
    CALM_AFTER_KILL = 3600,          -- s de ciel calme après la mort de Vael'Korr

    -- Reads Records
    READING_PERIOD = 900000,         -- ms : lecture nocturne automatique au Sanctuaire
    READING_RANGE = 30,
    READING_BUFFS = { 20217 },       -- Bénédiction des rois
    RITUAL_COOLDOWN = 60,            -- s entre deux Lectures Interdites
    RITUAL_RANGE = 45,
    RITUAL_BUFFS = { 20217, 976 },   -- Bénédiction des rois, Protection contre l'ombre

    -- Vael'Korr (les sorts « HIGH » servent si le Colosse est niveau 75+, « LOW » sinon)
    COLOSSUS = {
        CHAIN_HIGH = 64213, CHAIN_LOW = 10605,    -- Chaîne d'éclairs
        NOVA_HIGH = 64216, NOVA_LOW = 11581,      -- Nova de foudre / Coup de tonnerre
        ARMS_REDUCTION = 0.2,                     -- dégâts subis tant qu'une phalange vit (20 %)
        ARMS_RANGE = 90,
        MELEE_RANGE = 18,                         -- au-delà, la foudre frappe la cible qui le tient
        ENRAGE = 8599, ENRAGE_PCT = 20,
        STOMP = 20549,                            -- Choc martial (phalanges)
        CLAP_HIGH = 47502, CLAP_LOW = 11581,      -- Coup de tonnerre (phalanges)
        FRAG_BOLT_HIGH = 49238, FRAG_BOLT_LOW = 15208,
        CHAIN_TIMER = 12000, NOVA_TIMER = 30000, NOVA_WARNING = 3500,
        FRAGMENTS = 4,
    },

    -- Voix de proximité (Mumble) : s'active seule quand DIR/config.txt existe (menu « Voix » du déploiement)
    VOIX = {
        DIR = "/home/container/morrowveil_voix",  -- dossier partagé avec le pont morrowveil-voix
        EXPORT_MS = 200,                          -- export des positions
        STATUT_MS = 1000,                         -- lecture de l'état renvoyé par le pont
        CONFIG_MS = 30000,                        -- relecture de config.txt
        PREFIXE = "MVVOIX",                       -- préfixe des messages de l'addon MorrowveilVoix
    },
}

MV.COLOR = { VIOLET = "|cff9f7fff", JAUNE = "|cffffd27f", BLEU = "|cff6fb7ff", ROUGE = "|cffff6060", FIN = "|r" }

-- ===== 20_core.lua =====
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

-- ===== 30_ambiance.lua =====
-- ---------------------------------------------------------------------------
--  AMBIANCE DARK FANTASY : nuit permanente, orage, murmures, regard du Colosse
--  Limite : le ciel violet exige un patch client (Light.dbc / LightParams.dbc).
--  Le serveur ne peut changer que l'heure affichée et la météo.
-- ---------------------------------------------------------------------------
MV.weatherStep = 1
MV.calmUntil = 0

local WHISPERS = {
    "Un murmure, tout près de ton oreille : « ...tu l'entends battre, toi aussi ? »",
    "La brume violette s'enroule autour de tes chevilles, puis recule devant une fenêtre jaune.",
    "Quelque part, un cylindre de cire grésille tout seul.",
    "Le tonnerre roule longtemps, beaucoup trop longtemps. Comme une respiration.",
    "Une voix d'enfant fredonne trois notes. Elles s'arrêtent net.",
    "Tu jurerais avoir entendu ton nom dans le vent. Ne réponds pas.",
    "Les carreaux du bourg brillent plus fort, comme pour te rappeler à la lumière.",
}

local RADIO = {
    "[Liratsu, sur la fréquence de la tour] ...ici la Vigile des Ondes. Pouls du géant : stable. Restez près des fenêtres.",
    "[Liratsu, sur la fréquence de la tour] ...grésillements dans les Vergers. Les loups chargent la statique, ce soir.",
    "[Liratsu, sur la fréquence de la tour] ...à ceux qui veillent tard derrière les écrans d'orage : vous n'êtes pas seuls.",
    "[Liratsu, sur la fréquence de la tour] ...la mélodie est revenue. Trois notes. Toujours les mêmes.",
    "[Liratsu, sur la fréquence de la tour] ...Noctavéda commence sa lecture. Le sceau tient.",
}

local GAZE = {
    "Au loin, Vael'Korr tourne lentement la tête vers le bourg. Les fenêtres jaunes tremblent.",
    "Un éclair bleu dessine la silhouette du Colosse au-dessus des collines. Il regarde.",
    "Les veines d'orage du Colosse s'illuminent une à une, comme des yeux qui s'ouvrent.",
}

local function inDarkZone(player)
    return player and MV.CFG.DARK_ZONES[player:GetZoneId()] == true
end
MV.InDarkZone = inDarkZone

local function currentWeather()
    if os.time() < MV.calmUntil then
        return { type = 1, grade = 0.3 }
    end
    return MV.CFG.WEATHER_CYCLE[MV.weatherStep] or { type = 86, grade = 1.0 }
end

-- Applique la météo du cycle aux zones sombres (via la carte si possible, sinon par paquet)
function MV.ApplyWeather()
    if not MV.CFG.FORCE_WEATHER then return end
    local w = currentWeather()
    local done = {}
    for _, p in ipairs(MV.PlayersInZones(MV.CFG.DARK_ZONES)) do
        local zone = p:GetZoneId()
        if not done[zone] then
            local map = p:GetMap()
            if map and MV.Try(map, "SetWeather", zone, w.type, w.grade) then
                done[zone] = true
            else
                MV.SendWeather(p, w.type, w.grade)
            end
        end
    end
end

function MV.EnterDark(player)
    if MV.CFG.FORCE_NIGHT then MV.SendTime(player, true) end
    if MV.CFG.FORCE_WEATHER then
        local w = currentWeather()
        MV.SendWeather(player, w.type, w.grade)
    end
end

function MV.LeaveDark(player)
    if MV.CFG.FORCE_NIGHT then MV.SendTime(player, false) end
end

-- Changement de zone : le cœur envoie d'abord sa météo, on passe après lui
RegisterPlayerEvent(27, function(event, player, newZone, newArea)
    local dark = MV.CFG.DARK_ZONES[newZone] == true
    player:RegisterEvent(function(_, _, _, p)
        if dark then
            if MV.CFG.DARK_ZONES[p:GetZoneId()] then
                MV.EnterDark(p)
                MV.Whisper(p, "La brume violette se referme derrière toi. Ici, la nuit ne finit jamais.")
            end
        elseif not MV.InDarkZone(p) then
            MV.LeaveDark(p)
        end
    end, 1500, 1)
end)

-- Connexion
RegisterPlayerEvent(3, function(event, player)
    player:RegisterEvent(function(_, _, _, p)
        if MV.InDarkZone(p) then MV.EnterDark(p) end
        if MV.CFG.WELCOME_MESSAGE then
            MV.Chat(p, MV.COLOR.VIOLET .. "Morrowveil :" .. MV.COLOR.FIN ..
                " la brume violette recouvre le Bois de la Pénombre. Au Bourg de Cendre-Lueur, les fenêtres brillent encore jaune.")
        end
    end, 3000, 1)
end)

-- Renvoi périodique de l'heure de nuit (le client fait avancer son horloge)
CreateLuaEvent(function()
    if not MV.CFG.FORCE_NIGHT then return end
    for _, p in ipairs(MV.PlayersInZones(MV.CFG.DARK_ZONES)) do
        MV.SendTime(p, true)
    end
end, MV.CFG.NIGHT_REFRESH, 0)

-- Cycle d'orage
CreateLuaEvent(function()
    MV.weatherStep = MV.weatherStep + 1
    if MV.weatherStep > #MV.CFG.WEATHER_CYCLE then MV.weatherStep = 1 end
    MV.ApplyWeather()
end, MV.CFG.WEATHER_PERIOD, 0)

-- Murmures et transmissions de Liratsu
CreateLuaEvent(function()
    if not MV.CFG.WHISPERS then return end
    for _, p in ipairs(MV.PlayersInZones(MV.CFG.DARK_ZONES)) do
        if math.random(1, 100) <= MV.CFG.WHISPER_CHANCE then
            if math.random(1, 3) == 1 then
                MV.Chat(p, MV.COLOR.BLEU .. MV.Pick(RADIO) .. MV.COLOR.FIN)
            else
                MV.Whisper(p, MV.Pick(WHISPERS))
            end
        end
    end
end, MV.CFG.WHISPER_PERIOD, 0)

-- Le Colosse regarde le bourg
CreateLuaEvent(function()
    if os.time() < MV.calmUntil then return end
    local line = MV.Pick(GAZE)
    for _, p in ipairs(MV.PlayersInZones(MV.CFG.DARK_ZONES)) do
        MV.Center(p, MV.COLOR.VIOLET .. line .. MV.COLOR.FIN)
        if MV.CFG.FORCE_WEATHER then MV.SendWeather(p, 86, 1.0) end
    end
end, MV.CFG.GAZE_PERIOD, 0)

-- ===== 40_bourg.lua =====
-- ---------------------------------------------------------------------------
--  LE BOURG : lanternes, Longue-Vue, Récepteur, Phonographe, balises, Onde, accueil
--  Les crédits de quête de ces objets sont donnés par le cœur (goober + quête).
--  Le script n'ajoute que la mise en scène : il ne bloque jamais l'action normale.
-- ---------------------------------------------------------------------------
local function later(player, delay, fn)
    player:RegisterEvent(function(_, _, _, p) fn(p) end, delay, 1)
end

local function lanternUsed(event, go, player)
    if not MV.HasQuestIncomplete(player, MV.Q.CARREAUX) then return end
    MV.Center(player, MV.COLOR.JAUNE .. "La flamme reprend. La brume recule d'un pas." .. MV.COLOR.FIN)
end
RegisterGameObjectEvent(MV.GO.LANTERNE_NORD, 14, lanternUsed)
RegisterGameObjectEvent(MV.GO.LANTERNE_LAVOIR, 14, lanternUsed)
RegisterGameObjectEvent(MV.GO.LANTERNE_CIMETIERE, 14, lanternUsed)

RegisterGameObjectEvent(MV.GO.LONGUEVUE, 14, function(event, go, player)
    if not MV.HasQuestIncomplete(player, MV.Q.TOUR) then return end
    MV.Whisper(player, "À travers la lentille d'éther, la Faille s'ouvre. Des falaises... non. Des doigts.")
    later(player, 2500, function(p)
        MV.Center(p, MV.COLOR.VIOLET .. "Vael'Korr tourne la tête. Il te regarde." .. MV.COLOR.FIN)
        MV.SendWeather(p, 86, 1.0)
    end)
    later(player, 5000, function(p)
        MV.Chat(p, MV.COLOR.BLEU .. "[Liratsu] Recule de la lentille. Doucement. Il ne voit pas : il écoute." .. MV.COLOR.FIN)
    end)
end)

RegisterGameObjectEvent(MV.GO.RECEPTEUR, 14, function(event, go, player)
    if not MV.HasQuestIncomplete(player, MV.Q.TOUR) then return end
    MV.Whisper(player, "Grésillements. Une basse énorme, lente, régulière... puis trois notes, très loin dessous.")
    later(player, 3000, function(p)
        MV.Chat(p, MV.COLOR.BLEU .. "[Liratsu] Tu l'as ? Ce battement, c'est son pouls. Et ces trois notes... je ne sais pas encore." .. MV.COLOR.FIN)
    end)
end)

local READING_1 = {
    "Le cylindre tourne. Une voix ancienne récite les noms des disparus du bourg.",
    "« ...tant qu'une fenêtre reste allumée, la nuit n'a pas gagné... »",
    "Sous la musique, un battement sourd. Il n'est pas sur le sillon. Il est dessous.",
}
RegisterGameObjectEvent(MV.GO.PHONOGRAPHE, 14, function(event, go, player)
    if not MV.HasQuestIncomplete(player, MV.Q.ARCHIVES) then return end
    for i, line in ipairs(READING_1) do
        later(player, (i - 1) * 3000 + 200, function(p) MV.Whisper(p, line) end)
    end
end)

local BEACONS = { MV.GO.BALISE_VERGERS, MV.GO.BALISE_CHEMIN, MV.GO.BALISE_LAVOIR }
local function beaconUsed(event, go, player)
    if not MV.HasQuestIncomplete(player, MV.Q.FREQUENCE) then return end
    local entry = go:GetEntry()
    local lit = 0
    for _, e in ipairs(BEACONS) do
        local ok, n = MV.Try(player, "GetReqKillOrCastCurrentCount", MV.Q.FREQUENCE, -e)
        if ok and type(n) == "number" and n > 0 then lit = lit + 1 end
    end
    local ok0, already = MV.Try(player, "GetReqKillOrCastCurrentCount", MV.Q.FREQUENCE, -entry)
    if not (ok0 and type(already) == "number" and already > 0) then lit = lit + 1 end
    if lit > 3 then lit = 3 end
    MV.Center(player, MV.COLOR.BLEU .. "La balise s'allume : un faisceau violet file vers la tour." .. MV.COLOR.FIN)
    local lines = {
        "[Liratsu] Premier relais ! Le signal pirate sort du bruit... continue.",
        "[Liratsu] Deuxième relais. Je l'entends mieux. C'est... de la musique ?",
        "[Liratsu] Troisième relais. Triangulation terminée. Reviens, vite : il faut que tu entendes ça.",
    }
    later(player, 2000, function(p) MV.Chat(p, MV.COLOR.BLEU .. lines[lit] .. MV.COLOR.FIN) end)
end
for _, e in ipairs(BEACONS) do RegisterGameObjectEvent(e, 14, beaconUsed) end

-- Onde, la luciole de Liratsu
local ONDE_EMOTES = {
    "Onde clignote doucement, au rythme d'un signal lointain.",
    "Onde s'affole un instant, puis se calme près de la lanterne.",
    "Onde tourne autour de Liratsu, comme pour vérifier qu'elle veille encore.",
}
RegisterCreatureEvent(MV.NPC.ONDE, 5, function(event, creature)
    creature:RegisterEvent(function(_, _, _, c)
        if #c:GetPlayersInRange(25) > 0 then c:SendUnitEmote(MV.Pick(ONDE_EMOTES)) end
    end, { 60000, 120000 }, 0)
end)

-- Liratsu accueille ceux qui prennent une de ses quêtes
RegisterCreatureEvent(MV.NPC.LIRATSU, 31, function(event, player, creature, quest)
    local id = quest:GetId()
    if id == MV.Q.FREQUENCE then
        creature:SendUnitSay("Reste dans la lumière tant que tu peux. Et si tu entends ta propre voix dans le vent... ne lui réponds pas.", 0)
    elseif id == MV.Q.ECHO then
        creature:SendUnitSay("Suis le faisceau violet. Je le tiendrai toute la nuit s'il le faut.", 0)
    elseif id == MV.Q.COLOSSE then
        creature:SendUnitYell("À tous ceux qui veillent : rassemblez-vous. Le géant vient écouter la berceuse.", 0)
    end
end)

-- Premier personnage : arrivée au bourg (option, voir MV.CFG.FIRST_LOGIN_TELEPORT)
RegisterPlayerEvent(30, function(event, player)
    if not MV.CFG.FIRST_LOGIN_TELEPORT or player:GetClass() == 6 then return end
    player:RegisterEvent(function(_, _, _, p)
        local t = MV.Tele("MvBourg")
        if t then
            p:Teleport(t.map, t.x, t.y, t.z, t.o)
            MV.Whisper(p, "Tu te réveilles sous une pluie d'orage, devant une fenêtre jaune. Le Veilleur Mareck t'attend à la porte.")
        end
    end, 2000, 1)
end)

-- ===== 50_reads_records.lua =====
-- ---------------------------------------------------------------------------
--  READS RECORDS : lectures nocturnes de Noctavéda et Lecture Interdite (quête 6)
-- ---------------------------------------------------------------------------
local CHRONICLES = {
    "« ...Chronique du Premier Sillon : la nuit où la cire noire a bu le premier éclair... »",
    "« ...et les veilleurs allumèrent chaque fenêtre, pour que le géant croie le bourg éveillé... »",
    "« ...Grimoire Sonore, face B : ce que la brume emporte, le sillon le rend... »",
    "« ...Disque d'Obsidienne n° 7 : berceuse pour un dormeur de pierre... »",
    "« ...qu'aucune voix ne tremble, qu'aucune bougie ne s'éteigne avant l'aube qui ne vient pas... »",
}

-- Lecture nocturne périodique : bénédiction pour ceux qui écoutent
local function nightReading(_, _, _, noct)
    local players = noct:GetPlayersInRange(MV.CFG.READING_RANGE)
    if #players == 0 or MV.ritual then return end
    noct:SendUnitSay(MV.Pick(CHRONICLES), 0)
    noct:SendUnitEmote("Les bougies du sanctuaire vacillent toutes en même temps.")
    for _, p in ipairs(players) do
        MV.Whisper(p, "Les murmures du sillon te traversent. Ta voix ne tremblera pas cette nuit.")
        for _, spell in ipairs(MV.CFG.READING_BUFFS) do noct:AddAura(spell, p) end
    end
end

RegisterCreatureEvent(MV.NPC.NOCTAVEDA, 5, function(event, creature)
    creature:RegisterEvent(nightReading, MV.CFG.READING_PERIOD, 0)
end)

function MV.ReadingNow(noct)
    nightReading(nil, nil, nil, noct)
end

-- -------------------------------------------------------------------------
--  La Lecture Interdite : 3 vagues d'Ombres Électriques (3, 3, 4), ~100 s
-- -------------------------------------------------------------------------
MV.ritual = nil          -- { started = os.time() } pendant le rituel
MV.ritualLast = 0

local RITUAL_STEPS = {
    { t = 0,   say = "Fermez les volets. Yunnashh, la porte. Toi, $N... les fenêtres. Je commence." },
    { t = 6,   read = "« ...Lecture Interdite. Que ceux qui l'entendent ne la répètent jamais... »" },
    { t = 12,  wave = 3, yell = "Elles arrivent ! Les ombres frappent aux carreaux !" },
    { t = 25,  read = "« ...il dormait sous la colline quand les fondateurs l'ont trouvé... »" },
    { t = 40,  wave = 3, read = "« ...ils ont gravé trois disques, et ils lui ont chanté le premier... »" },
    { t = 55,  read = "« ...Cendre pour l'oubli, Brume pour le sommeil, Orage pour le réveil... »" },
    { t = 70,  wave = 4, yell = "Tenez ! Encore une page ! Ne laissez pas la lumière s'éteindre !" },
    { t = 88,  read = "« ...et le géant chantera quand les trois disques seront réunis. »" },
    { t = 100, finish = true },
}

local function participants(noct)
    local out = {}
    for _, p in ipairs(noct:GetPlayersInRange(MV.CFG.RITUAL_RANGE)) do
        if p:IsAlive() and MV.HasQuestIncomplete(p, MV.Q.LECTURE) then table.insert(out, p) end
    end
    return out
end

local function spawnWave(noct, count)
    local targets = participants(noct)
    for i = 1, count do
        local angle = (i / count) * 2 * math.pi + math.random() * 0.6
        local x, y, z = noct:GetRelativePoint(10, angle)
        local shade = noct:SpawnCreature(MV.NPC.OMBRE, x, y, z, angle + math.pi, 1, 150000)
        if shade then
            local t = targets[math.random(1, math.max(1, #targets))]
            if t then MV.Try(shade, "AttackStart", t) end
        end
    end
end

local function finishRitual(noct)
    local list = participants(noct)
    for _, shade in ipairs(noct:GetCreaturesInRange(60, MV.NPC.OMBRE)) do
        if shade:IsInCombat() then shade:DespawnOrUnsummon(0) end
    end
    noct:SendUnitSay("C'est fini. Le sillon s'est tu. Va voir Yunnashh : il a entendu la fin, lui aussi.", 0)
    for _, p in ipairs(list) do
        p:KilledMonsterCredit(MV.NPC.CREDIT_LECTURE)
        for _, spell in ipairs(MV.CFG.RITUAL_BUFFS) do noct:AddAura(spell, p) end
        MV.Center(p, MV.COLOR.VIOLET .. "La Lecture Interdite est terminée. Les fenêtres ont tenu." .. MV.COLOR.FIN)
    end
    if #list == 0 then
        noct:SendUnitSay("Personne n'a tenu les fenêtres jusqu'au bout... Il faudra recommencer.", 0)
    end
    MV.ritual = nil
    MV.ritualLast = os.time()
end

local function ritualStep(noct, step, starterName)
    if step.say then noct:SendUnitSay((step.say:gsub("%$N", starterName)), 0) end
    if step.read then
        noct:SendUnitSay(step.read, 0)
        for _, p in ipairs(noct:GetPlayersInRange(MV.CFG.RITUAL_RANGE)) do
            MV.Whisper(p, "Les mots de la Lecture Interdite résonnent dans ta poitrine.")
        end
    end
    if step.yell then noct:SendUnitYell(step.yell, 0) end
    if step.wave then
        spawnWave(noct, step.wave)
        for _, p in ipairs(noct:GetPlayersInRange(MV.CFG.RITUAL_RANGE)) do
            MV.Center(p, MV.COLOR.ROUGE .. "Des Ombres Électriques frappent aux fenêtres du sanctuaire !" .. MV.COLOR.FIN)
            MV.SendWeather(p, 86, 1.0)
        end
    end
    if step.finish then finishRitual(noct) end
end

function MV.StartRitual(noct, starter)
    if MV.ritual then
        MV.Chat(starter, MV.COLOR.JAUNE .. "La lecture a déjà commencé. Tiens les fenêtres !" .. MV.COLOR.FIN)
        return false
    end
    local wait = MV.CFG.RITUAL_COOLDOWN - (os.time() - MV.ritualLast)
    if wait > 0 then
        noct:SendUnitSay("Laisse la cire refroidir... Reviens me voir dans " .. wait .. " secondes, et je recommencerai.", 0)
        return false
    end
    MV.ritual = { started = os.time() }
    local name = starter and starter:GetName() or "veilleur"
    for _, step in ipairs(RITUAL_STEPS) do
        local s = step
        if s.t == 0 then
            ritualStep(noct, s, name)
        else
            noct:RegisterEvent(function(_, _, _, c) ritualStep(c, s, name) end, s.t * 1000, 1)
        end
    end
    -- Sécurité : si Noctavéda disparaît en plein rituel, on libère l'état
    CreateLuaEvent(function()
        if MV.ritual and os.time() - MV.ritual.started > 150 then MV.ritual = nil end
    end, 160000, 1)
    return true
end

RegisterCreatureEvent(MV.NPC.NOCTAVEDA, 31, function(event, player, creature, quest)
    if quest:GetId() == MV.Q.LECTURE then
        MV.StartRitual(creature, player)
    elseif quest:GetId() == MV.Q.ARCHIVES then
        creature:SendUnitSay("Doucement. Les sillons se fêlent au moindre éclat de voix.", 0)
    end
end)

-- Relancer le rituel : abandonner la quête 6 puis la reprendre auprès de Noctavéda
-- (le texte de la quête le dit). Pas de gossip Lua sur Noctavéda : ses dialogues
-- restent ceux de la base de données.

-- ===== 60_eclaireurs.lua =====
-- ---------------------------------------------------------------------------
--  L'ÉCHO DE LIRATSU (quête 8) : les trois éclaireurs perdus dans la Faille
-- ---------------------------------------------------------------------------
local SCOUT_LINES = {
    [MV.NPC.HALRIC] = { help = "Halric ?", thanks = "Le faisceau... je le vois. Je rentre. Dis à Liratsu que le sol chante." },
    [MV.NPC.VESNA]  = { help = "Vesna ?",  thanks = "Merci. J'ai cru que la nuit m'avait avalée. Je suis la lumière violette." },
    [MV.NPC.TOBBEN] = { help = "Tobben ?", thanks = "Tu l'entends, toi aussi ? Trois notes, sous la terre... Je rentre, je rentre." },
}

local function scoutDone(player, entry)
    local ok, n = MV.Try(player, "GetReqKillOrCastCurrentCount", MV.Q.ECHO, entry)
    return ok and type(n) == "number" and n > 0
end

local function scoutHello(event, player, creature)
    player:GossipClearMenu()
    local entry = creature:GetEntry()
    if MV.HasQuestIncomplete(player, MV.Q.ECHO) and not scoutDone(player, entry) then
        player:GossipMenuAddItem(0, "Lève-toi. Suis le faisceau violet : je te ramène au bourg.", 1, 1)
    end
    player:GossipSendMenu(MV.TEXT.SCOUT_HELP, creature)
    return true
end

local function scoutSelect(event, player, creature, sender, intid, code, menuId)
    player:GossipComplete()
    if sender ~= 1 or intid ~= 1 then return true end
    local entry = creature:GetEntry()
    if not MV.HasQuestIncomplete(player, MV.Q.ECHO) or scoutDone(player, entry) then return true end
    player:KilledMonsterCredit(entry)
    creature:SendUnitSay(SCOUT_LINES[entry].thanks, 0)
    MV.Try(creature, "SetStandState", 0)
    creature:DespawnOrUnsummon(5000)
    player:RegisterEvent(function(_, _, _, p)
        MV.Chat(p, MV.COLOR.BLEU .. "[Liratsu] Je l'ai ! Il est dans le faisceau. Merci, " .. p:GetName() .. "." .. MV.COLOR.FIN)
    end, 3000, 1)
    return true
end

for entry in pairs(SCOUT_LINES) do
    RegisterCreatureGossipEvent(entry, 1, scoutHello)
    RegisterCreatureGossipEvent(entry, 2, scoutSelect)
end

-- ===== 70_monstres.lua =====
-- ---------------------------------------------------------------------------
--  CAPACITÉS DES MONSTRES DES STRATES (table MV.MOB_SPELLS, générée)
--  target : 'victim' = cible actuelle, 'random' = joueur au hasard, 'self' = autour du monstre
-- ---------------------------------------------------------------------------
local function pickTarget(creature, mode)
    if mode == "self" then return creature end
    if mode == "random" then
        local t = creature:GetAITarget(0, true)
        if t then return t end
    end
    return creature:GetVictim()
end

local function makeCaster(spell)
    return function(_, _, _, creature)
        if not creature:IsInCombat() then return end
        local okC, casting = MV.Try(creature, "IsCasting")
        if okC and casting then return end
        local target = pickTarget(creature, spell.target)
        if target then creature:CastSpell(target, spell.spell, false) end
    end
end

local function onEnterCombat(event, creature, target)
    creature:RemoveEvents()
    local spells = MV.MOB_SPELLS[creature:GetEntry()]
    if not spells then return end
    for _, spell in ipairs(spells) do
        creature:RegisterEvent(makeCaster(spell), { spell.min, spell.max }, 0)
    end
end

local function stopAbilities(event, creature)
    creature:RemoveEvents()
end

for entry in pairs(MV.MOB_SPELLS) do
    RegisterCreatureEvent(entry, 1, onEnterCombat)
    RegisterCreatureEvent(entry, 2, stopAbilities)
    RegisterCreatureEvent(entry, 4, stopAbilities)
end

-- Épouvantail : « il bouge quand on ne le regarde pas »
RegisterCreatureEvent(MV.NPC.EPOUVANTAIL, 1, function(event, creature, target)
    if math.random(1, 3) == 1 then creature:SendUnitEmote("L'épouvantail tourne la tête. Tu ne l'as pas vu bouger.") end
end)

-- Cultiste : une phrase en entrant en combat
local CULT = {
    "Le silence ! Le silence avant l'orage !",
    "Il ne t'entend pas. Il n'entend que la berceuse.",
    "Éteins ta lanterne, et il passera son chemin...",
}
RegisterCreatureEvent(MV.NPC.CULTISTE, 1, function(event, creature, target)
    if math.random(1, 2) == 1 then creature:SendUnitSay(MV.Pick(CULT), 0) end
end)

-- ===== 80_colosse.lua =====
-- ---------------------------------------------------------------------------
--  VAEL'KORR, LE COLOSSE AUX VEINES D'ORAGE (world boss, quête finale)
--  Phase 1 : tant qu'une phalange vit, le Colosse ne subit que 20 % des dégâts.
--  66 % et 33 % : il libère des Fragments d'Orage. 20 % : il enrage.
--  En permanence : Chaîne d'éclairs (12 s), Nova annoncée (30 s), foudre sur la cible
--  qui le tient de loin (il est enraciné : rester hors de portée ne protège pas).
-- ---------------------------------------------------------------------------
local CC = MV.CFG.COLOSSUS
local ARMS = { MV.NPC.PHALANGE_G, MV.NPC.PHALANGE_D }
MV.boss = {}

local function high(boss) return boss:GetLevel() >= 75 end
local function pick(boss, hi, lo) if high(boss) then return hi end return lo end

local function nearbyPlayers(boss, range)
    local out = {}
    for _, p in ipairs(boss:GetPlayersInRange(range or 80)) do
        if p:IsAlive() then table.insert(out, p) end
    end
    return out
end

local function announce(boss, text, range)
    for _, p in ipairs(boss:GetPlayersInRange(range or 120)) do MV.Center(p, text) end
end

local function armsAlive(boss)
    local n = 0
    for _, e in ipairs(ARMS) do n = n + #boss:GetCreaturesInRange(CC.ARMS_RANGE, e) end
    return n
end

local function engageArms(boss, target)
    if not target then return end
    for _, e in ipairs(ARMS) do
        for _, arm in ipairs(boss:GetCreaturesInRange(CC.ARMS_RANGE, e)) do
            if not arm:IsInCombat() then MV.Try(arm, "AttackStart", target) end
        end
    end
end

local function cleanup(boss, respawnArms)
    boss:RemoveEvents()
    MV.boss[boss:GetGUIDLow()] = nil
    for _, f in ipairs(boss:GetCreaturesInRange(150, MV.NPC.FRAGMENT)) do f:DespawnOrUnsummon(0) end
    if respawnArms then
        for _, e in ipairs(ARMS) do
            for _, arm in ipairs(boss:GetCreaturesInRange(CC.ARMS_RANGE, e, 0, 2)) do MV.Try(arm, "Respawn") end
        end
    end
end

local function summonFragments(boss)
    local targets = nearbyPlayers(boss, 80)
    for i = 1, CC.FRAGMENTS do
        local angle = (i / CC.FRAGMENTS) * 2 * math.pi
        local x, y, z = boss:GetRelativePoint(14, angle)
        local frag = boss:SpawnCreature(MV.NPC.FRAGMENT, x, y, z, angle, 1, 120000)
        if frag and #targets > 0 then MV.Try(frag, "AttackStart", targets[math.random(1, #targets)]) end
    end
end

-- Toutes les secondes : phases, enrage, état des phalanges
local function tick(_, _, _, boss)
    local st = MV.boss[boss:GetGUIDLow()]
    if not st or not boss:IsInCombat() then return end
    local before = st.arms
    st.arms = armsAlive(boss)
    if before > 0 and st.arms == 0 then
        boss:SendUnitYell("MES... MAINS... ! La falaise... ne me retient plus...", 0)
        announce(boss, MV.COLOR.BLEU .. "Les phalanges sont brisées : les veines d'orage sont à nu ! Frappez !" .. MV.COLOR.FIN)
    end
    st.ticks = st.ticks + 1
    if st.arms > 0 and st.ticks % 15 == 0 then
        boss:SendUnitEmote("Les phalanges de Vael'Korr absorbent les coups. Brisez-les !", nil, true)
    end
    local hp = boss:GetHealthPct()
    if not st.frag66 and hp <= 66 then
        st.frag66 = true
        boss:SendUnitYell("L'orage... se détache... de moi !", 0)
        summonFragments(boss)
    elseif not st.frag33 and hp <= 33 then
        st.frag33 = true
        boss:SendUnitYell("Chantez... CHANTEZ... !", 0)
        summonFragments(boss)
    end
    if not st.enraged and hp <= CC.ENRAGE_PCT then
        st.enraged = true
        boss:AddAura(CC.ENRAGE, boss)
        boss:SendUnitEmote("Vael'Korr entre dans une rage d'orage !", nil, true)
    end
end

local function chainLightning(_, _, _, boss)
    if not boss:IsInCombat() then return end
    local t = boss:GetAITarget(0, true)
    if t then boss:CastSpell(t, pick(boss, CC.CHAIN_HIGH, CC.CHAIN_LOW), false) end
end

local function novaWarning(_, _, _, boss)
    if not boss:IsInCombat() then return end
    boss:SendUnitEmote("Les veines de Vael'Korr s'illuminent : éloignez-vous !", nil, true)
    announce(boss, MV.COLOR.ROUGE .. "NOVA DE FOUDRE IMMINENTE : éloignez-vous du Colosse !" .. MV.COLOR.FIN, 80)
    boss:RegisterEvent(function(_, _, _, b)
        if b:IsInCombat() then b:CastSpell(b, pick(b, CC.NOVA_HIGH, CC.NOVA_LOW), false) end
    end, CC.NOVA_WARNING, 1)
end

-- Enraciné : celui qui le tient hors de portée de mêlée reçoit la foudre
local function veins(_, _, _, boss)
    if not boss:IsInCombat() then return end
    local v = boss:GetVictim()
    if v and boss:GetDistance(v) > CC.MELEE_RANGE then
        boss:CastSpell(v, pick(boss, CC.FRAG_BOLT_HIGH, CC.FRAG_BOLT_LOW), true)
    end
end

RegisterCreatureEvent(MV.NPC.VAELKORR, 1, function(event, boss, target)
    boss:RemoveEvents()
    MV.boss[boss:GetGUIDLow()] = { arms = armsAlive(boss), ticks = 0, frag66 = false, frag33 = false, enraged = false }
    boss:SendUnitYell("QUI... OSE... INTERROMPRE... LA BERCEUSE ?", 0)
    engageArms(boss, target)
    for _, p in ipairs(MV.PlayersInZones(MV.CFG.DARK_ZONES)) do
        MV.Chat(p, MV.COLOR.VIOLET .. "Le sol tremble jusqu'au bourg : quelqu'un affronte Vael'Korr dans la Faille." .. MV.COLOR.FIN)
    end
    boss:RegisterEvent(tick, 1000, 0)
    boss:RegisterEvent(chainLightning, CC.CHAIN_TIMER, 0)
    boss:RegisterEvent(novaWarning, CC.NOVA_TIMER, 0)
    boss:RegisterEvent(veins, 3000, 0)
end)

-- Tant qu'une phalange vit, les dégâts sont réduits (retour : arrêt normal ? , nouveaux dégâts)
RegisterCreatureEvent(MV.NPC.VAELKORR, 9, function(event, boss, attacker, damage)
    local st = MV.boss[boss:GetGUIDLow()]
    if st and st.arms > 0 then
        return false, math.floor(damage * CC.ARMS_REDUCTION)
    end
end)

RegisterCreatureEvent(MV.NPC.VAELKORR, 2, function(event, boss)
    boss:SendUnitYell("La berceuse... encore... je l'entendrai... encore...", 0)
    cleanup(boss, true)
end)

RegisterCreatureEvent(MV.NPC.VAELKORR, 4, function(event, boss, killer)
    cleanup(boss, false)
    boss:SendUnitYell("La... berceuse... enfin... entière...", 0)
    local who = "des veilleurs"
    if killer then
        local okN, name = MV.Try(killer, "GetName")
        if okN and name then who = name .. " et les siens" end
    end
    SendWorldMessage(MV.COLOR.VIOLET .. "[Morrowveil] Vael'Korr, le Colosse aux Veines d'Orage, est tombé sous les coups de "
        .. who .. ". Au Bourg de Cendre-Lueur, on n'entend plus que la pluie." .. MV.COLOR.FIN)
    MV.calmUntil = os.time() + MV.CFG.CALM_AFTER_KILL
    MV.ApplyWeather()
end)

-- Phalanges : Choc martial et Coup de tonnerre ; elles réveillent le Colosse
local function armEnterCombat(event, arm, target)
    arm:RemoveEvents()
    local boss = arm:GetNearestCreature(CC.ARMS_RANGE, MV.NPC.VAELKORR)
    if boss and not boss:IsInCombat() and target then MV.Try(boss, "AttackStart", target) end
    arm:RegisterEvent(function(_, _, _, a)
        if a:IsInCombat() then a:CastSpell(a, CC.STOMP, false) end
    end, { 15000, 20000 }, 0)
    arm:RegisterEvent(function(_, _, _, a)
        if a:IsInCombat() then a:CastSpell(a, pick(a, CC.CLAP_HIGH, CC.CLAP_LOW), false) end
    end, { 9000, 13000 }, 0)
end

local function armStop(event, arm) arm:RemoveEvents() end

for _, e in ipairs(ARMS) do
    RegisterCreatureEvent(e, 1, armEnterCombat)
    RegisterCreatureEvent(e, 2, armStop)
    RegisterCreatureEvent(e, 4, function(event, arm, killer)
        arm:RemoveEvents()
        arm:SendUnitEmote("La phalange se détache de la falaise dans un fracas de pierre et de foudre.", nil, true)
    end)
end

-- Fragments d'Orage
RegisterCreatureEvent(MV.NPC.FRAGMENT, 1, function(event, frag, target)
    frag:RemoveEvents()
    frag:RegisterEvent(function(_, _, _, f)
        local v = f:GetVictim()
        if v and f:IsInCombat() then f:CastSpell(v, pick(f, CC.FRAG_BOLT_HIGH, CC.FRAG_BOLT_LOW), false) end
    end, { 4000, 6000 }, 0)
end)
RegisterCreatureEvent(MV.NPC.FRAGMENT, 2, function(event, frag) frag:RemoveEvents() end)
RegisterCreatureEvent(MV.NPC.FRAGMENT, 4, function(event, frag) frag:RemoveEvents() end)

-- ===== 90_mj.lua =====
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

-- ===== 95_voix.lua =====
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

-- ===== 99_init.lua =====
-- ---------------------------------------------------------------------------
--  DÉMARRAGE
-- ---------------------------------------------------------------------------
math.randomseed(os.time())

do
    local ok, q = pcall(WorldDBQuery, "SELECT v FROM morrowveil_meta WHERE k = 'version'")
    if ok and q then
        MV.Log("script " .. MV.VERSION .. " chargé ; SQL installé : " .. q:GetString(0) .. ".")
    else
        MV.Log("script " .. MV.VERSION .. " chargé, mais le SQL n'est pas installé (table morrowveil_meta absente).")
    end
    if not MV.Tele("MvBourg") then
        MV.Log("attention : téléport MvBourg absent de game_tele.")
    end
end
