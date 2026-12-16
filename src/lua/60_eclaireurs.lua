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
