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
