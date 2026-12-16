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
