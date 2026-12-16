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
