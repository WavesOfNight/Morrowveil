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
