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
