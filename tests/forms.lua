-- luajit tests/forms.lua SERVER : freeze, second form and boss lines, with a pretend boss and squad (tiers.lua sets up the world)
local real = print; print = function() end
arg[1] = arg[1] or ''; dofile('tests/tiers.lua'); print = real
local D, clock = xi.dungeons, 1000; GetSystemTime = function() return clock end
D.asPlayer = {}; BotIsBot = function(id) return id > 1 end
xi.effect.TERROR = 28; local nid, said, gone = 100, {}, {}
DespawnMob = function(id) gone[id] = true end
local function thing(o)
    o.mods, o.fx, o.on = {}, {}, {}; local q = o
    return setmetatable(o, { __index = function(_, k)
        local f = ({
            getID = function() return q.id end, getName = function() return q.name end, isAlive = function() return q.hp > 0 end, isPC = function() return q.pc end,
            getHP = function() return q.hp end, getMaxHP = function() return q.max end, getHPP = function() return math.ceil(q.hp * 100 / q.max) end, setHP = function(_, v) q.hp = v end,
            getMainJob = function() return q.job end, getPos = function() return { x = 0, y = 0, z = 0 } end, getZoneID = function() return 69 end, isSpawned = function() return true end,
            isEngaged = function() return q.idle ~= true end, updateEnmity = function(_, o) q.after = o.id; q.sent = (rawget(q, 'sent') or 0) + 1 end, addStatusEffect = function(_, e) q.fx[e] = true end, delStatusEffectSilent = function(_, e) q.fx[e] = nil end, hasStatusEffect = function(_, e) return q.fx[e] == true end,
            setMod = function(_, m, v) q.mods[m] = v end, getMod = function(_, m) return q.mods[m] or 0 end, setModelId = function(_, m) q.model = m end,
            setAutoAttackEnabled = function(_, v) q.swings = v end, setMobAbilityEnabled = function(_, v) q.skills = v end, printToPlayer = function(_, s) said[#said + 1] = s end,
            updateHealth = function() q.max = q.max0 + (q.mods[xi.mod.HP] or 0) end,
        })[k]
        return f or function() end end })
end
local XI = xi.job
local function squad(jobs) local l = {}; for n, j in ipairs(jobs) do l[n] = thing({ id = n, name = 'P' .. n, job = j, hp = 1000, max = 1000, max0 = 1000, pc = true }) end return l end
local kind; for _, s in ipairs(D.places.rimehollow.steps) do for _, k in ipairs(s.mobs) do if k.name == 'Marquis Velthaur' then kind = k end end end
D.places.rimehollow.zone = 69
local function run(jobs, tier)
    local l = squad(jobs)
    local r = { place = D.places.rimehollow, at = 7, tier = D.tiers[tier or 1], count = #jobs, level = 75, note = {}, zone = { findClosestNavPoint = function(_, p) return p end } }
    r.object = { getChars = function() return l end, insertDynamicEntity = function(_, w) nid = nid + 1; local m = thing({ id = nid, name = w.name, hp = 500, max = 500, max0 = 500 }); m.born = w; return m end }
    local boss = { mob = thing({ id = 50, name = kind.name, hp = 10000, max = 10000, max0 = 10000 }), id = 50, kind = kind, tier = 'boss', level = 77, damage = 200, soft = 1, plan = D.planOf(r.tier, kind) }
    r.foes = { boss }; said = {}; return r, boss, l
end
local function saw(t) for _, s in ipairs(said) do if s:find(t, 1, true) then return true end end return false end
local function at(boss, p) boss.mob.hp = p * 100 end
local n = 0; local function ok(c, w) n = n + 1; assert(c, w) end
local function frozen(l) local f; for _, m in ipairs(l) do if m.fx[28] then ok(not f, 'only one'); f = m end end return f end

-- he greets, freezes a squad mate (not the tank, not the healer, not the player), and breaking the ice frees them for nothing
for _ = 1, 40 do
    local r, b, l = run({ XI.MNK, XI.PLD, XI.WHM, XI.BLM, XI.WAR, XI.RDM }); D.watchBoss(r, b); ok(saw('A thousand winters'), 'greets')
    at(b, 84); D.watchBoss(r, b); ok(b.wardTill, 'ward'); clock = clock + 20; D.watchBoss(r, b); at(b, 69); D.watchBoss(r, b)
    local f = frozen(l); ok(f and (f.id == 4 or f.id == 5), 'who: ' .. tostring(f and f.id)); ok(r.ice and #r.foes == 2 and r.foes[2].mob.swings == false, 'the ice does nothing'); ok(saw('Break the ice!'), 'alert')
    D.watchIce(r); ok(f.fx[28], 'still frozen'); r.foes[2].mob.hp = 0; D.watchIce(r); ok(not frozen(l) and f.hp == 1000 and not r.ice, 'free'); ok(saw('is free.'), 'told')
end
-- left alone it bursts: a third of the health, never the last bit
do local r, b, l = run({ XI.PLD, XI.WHM, XI.BLM }); b.plan = { { 'freeze', 70 } }; at(b, 60); D.watchBoss(r, b); local f = frozen(l); ok(f.id == 3); local ice = r.ice.foe
    clock = clock + 21; D.watchIce(r); ok(f.hp == 650 and not f.fx[28] and gone[ice.id] and ice.dead, 'burst'); f.hp = 100; b.plan = { { 'freeze', 70 } }; D.watchBoss(r, b); clock = clock + 21; D.watchIce(r); ok(f.hp == 1, 'never kills') end
-- the frozen one falls: the ice goes too
do local r, b, l = run({ XI.PLD, XI.WHM, XI.BLM }); b.plan = { { 'freeze', 70 } }; at(b, 60); D.watchBoss(r, b); l[3].hp = 0; D.watchIce(r); ok(not r.ice and r.foes[2].dead, 'gone with him') end
-- alone, as two, or with nobody to spare: a wind-up instead
for _, jobs in ipairs({ { XI.MNK }, { XI.PLD, XI.BLM }, { XI.PLD, XI.WHM, XI.RDM } }) do local r, b, l = run(jobs); b.plan = { { 'freeze', 70 } }; at(b, 60); D.watchBoss(r, b); ok(b.charge and not r.ice and not frozen(l), 'wind-up instead') end
-- the second form: waits for the ward, nothing hurts him, helpers, then another body, harder, and all the armor off again
do local r, b = run({ XI.PLD, XI.WHM, XI.BLM, XI.WAR }); b.plan = { { 'form', 50 }, { 'prayer', 45 } }; b.wardTill = clock + 5; at(b, 44); D.watchBoss(r, b); ok(not b.form, 'waits for the ward'); clock = clock + 6; D.watchBoss(r, b)
    ok(b.form and b.mob.swings == false and b.mob.skills == false and #r.foes == 3, 'changes'); for _, m in ipairs(D.armor) do ok(b.mob.mods[m] == -10000) end
    clock = clock + 3; D.watchBoss(r, b); ok(b.form and not b.prayer, 'nothing else meanwhile'); clock = clock + 6; D.watchBoss(r, b)
    ok(not b.form and b.mob.model == 2221 and b.damage == 220 and b.rage == 1000 and b.mob.swings and b.mob.skills, 'risen'); for _, m in ipairs(D.armor) do ok(b.mob.mods[m] == 0) end
    ok(D.newMoves[50] == kind.form.moves and saw('what they were so afraid of') and saw('red skin'), 'moves and lines'); D.watchBoss(r, b); ok(b.prayer, 'and on it goes'); at(b, 9); D.watchBoss(r, b); ok(saw('melting'), 'last words') end
-- each difficulty: played from 100 to 1 percent, every trick comes, nobody stays frozen, nothing stays on
for t = 1, 3 do for _ = 1, 10 do local r, b, l = run({ XI.PLD, XI.WHM, XI.BLM, XI.WAR, XI.MNK, XI.RDM }, t)
    for p = 100, 1, -1 do at(b, p); for _ = 1, 5 do clock = clock + 1; D.watchIce(r); D.watchBoss(r, b); if b.form then ok(not b.shell and not b.wardTill and not b.flurry) end end end
    for _ = 1, 60 do clock = clock + 1; D.watchIce(r); D.watchBoss(r, b) end
    ok(#b.plan == 0, 'all played'); ok(not r.ice and not frozen(l) and b.mob.model == 2221); for _, m in ipairs(D.armor) do ok((b.mob.mods[m] or 0) == 0, 'armor left on') end end end
-- the crystal: where they stand, with their name on it, and a reminder halfway
do local r, b, l = run({ XI.PLD, XI.WHM, XI.BLM }); b.plan = { { 'freeze', 70 } }; at(b, 60); D.watchBoss(r, b); local ice = r.ice.foe; ok(ice.mob.born.packetName == 'Frozen P3' and ice.mob.model == 2351 and ice.mob.born.x == 0, 'the crystal')
    said = {}; clock = clock + 9; D.watchIce(r); ok(not saw('still frozen'), 'not yet'); clock = clock + 1; D.watchIce(r); ok(saw('P3 is still frozen! Target "Frozen P3" and break it: 10 seconds left.'), 'reminder'); said = {}; clock = clock + 1; D.watchIce(r); ok(not saw('still'), 'once'); ice.mob.hp = 0; D.watchIce(r) end
-- helpers: a target even when he has none himself, and sent in again when they idle; the ice is left alone
do local r, b = run({ XI.WHM, XI.PLD, XI.BLM, XI.WAR }); b.plan = { { 'form', 50 } }; at(b, 49); D.watchBoss(r, b); local h = r.foes[2]; ok(#r.foes == 3 and h.mob.after == 2 and h.mob.mods[xi.mod.REGAIN] == 200, 'at the tank')
    D.wakeHelpers(r); ok(h.mob.sent == 1, 'busy: left alone'); h.mob.idle = true; D.wakeHelpers(r); D.wakeHelpers(r); ok(h.mob.sent == 2, 'sent again'); clock = clock + 3; D.wakeHelpers(r); ok(h.mob.sent == 3 and h.mob.after == 2); h.mob.hp = 0; clock = clock + 3; D.wakeHelpers(r); ok(h.mob.sent == 3, 'not when it is down')
    local r2, b2 = run({ XI.BLM, XI.WHM }); b2.plan = { { 'form', 50 } }; at(b2, 49); D.watchBoss(r2, b2); ok(r2.foes[2].mob.after == 1, 'no tank: the first who stands')
    b.plan = { { 'freeze', 40 } }; b.form = nil; at(b, 39); D.watchBoss(r, b); local ice = r.ice.foe.mob; ice.idle = true; local n0 = rawget(ice, 'sent'); clock = clock + 9; D.wakeHelpers(r); ok(rawget(ice, 'sent') == n0, 'not the ice') end
print('forms: ' .. n .. ' checks passed')
