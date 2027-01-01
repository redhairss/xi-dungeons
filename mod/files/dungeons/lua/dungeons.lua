-----------------------------------
-- Dungeons for XI: Forever Offline
-- Private copies of areas, with our own enemies: small groups, two minibosses, a boss, doors that open as you win.
--
-- One file for each dungeon beside this one (dungeons_<name>.lua) and its entry in data/zones/<area>/instances.yaml.
-- This file is the part they share: going in and out, the fights, falling, the coins and the shop.
-----------------------------------
require('modules/module_utils')
-----------------------------------
local m = Module:new('dungeons')

xi.dungeons = xi.dungeons or {}
local D = xi.dungeons
D.places  = D.places or {}
D.runs    = {} -- by number
D.pending = {} -- by player id: the run that is being made for them
D.fallen  = {}

D.settings = { minLevel = 70, health = 1, damage = 1, payTimes = 1, tankHelp = 25, grip = 1.2, allTiers = false, crystals = true, mythics = true, mythicPrice = 1500, popPrice = 1, travel = true, travelPrice = 0.1 }
D.VERSION  = '0.8.0'
D.standard = {}
for key, value in pairs(D.settings) do
    D.standard[key] = value -- (a report says what somebody changed)
end

do
    local ok, own = pcall(dofile, 'modules/dungeons/lua/dungeons_settings.lua')
    if ok and type(own) == 'table' and own.grip == nil and own.mythicPrice == 1000 then
        own.mythicPrice = nil -- (a file from before the three difficulties, with a price nobody had changed)
    end

    for key, value in pairs(ok and type(own) == 'table' and own or {}) do
        if type(D.settings[key]) == type(value) then
            D.settings[key] = value
        end
    end
end

-----------------------------------
-- Balance. The numbers for squads of one to six and what a boss's hits get come from Boss Rush, where they were tuned live.
-----------------------------------
D.healthFor = { 0.20, 0.36, 0.52, 0.68, 0.84, 1.00 }
D.damageFor = { 0.45, 0.55, 0.66, 0.78, 0.90, 1.00 }
D.bossHealth, D.bossDamage = 0.5, 1.2
D.might =
{
    pack   = { attack = 330, accuracy = 350, double = 0,  haste = 0,  weapon = 0,  regain = 0 },
    helper = { attack = 320, accuracy = 340, double = 0,  haste = 0,  weapon = 0,  regain = 0 },
    mini   = { attack = 460, accuracy = 380, double = 10, haste = 20, weapon = 70, regain = 30 },
    boss   = { attack = 510, accuracy = 400, double = 10, haste = 20, weapon = 95, regain = 40 },
}
D.packHealth, D.packDamage = 1800, 85

-- THE THREE DIFFICULTIES. health and damage: times the numbers of each enemy. moves: the same for the special moves of bosses,
-- which hit a whole squad at once and grow slower, so nobody in full health falls to a single one.
--   more    enemies added to each group        tricks  how many more a boss gets         overlap  their tricks come in pairs
--   hurry   the time to stop one, times this   breakAt  how much of its health breaks a wind-up or prayer
--   chief   each group has a leader who knows this many tricks
--   wipes   how often everybody may fall (nil: no limit)      pay, rare   coins, and percent for the last boss's rare item
D.tiers =
{
    { name = 'Normal', health = 1.25, damage = 1.15, moves = 1.05, more = 0, hurry = 1.00, breakAt = 0.10, rare = 5,
        pay = { mini = 2, boss = 6, finish = 5 } },
    { name = 'Heroic', health = 1.60, damage = 1.55, moves = 1.15, more = 1, hurry = 1.00, breakAt = 0.08, rare = 8, tricks = 1, chief = 1, wipes = 5,
        pay = { mini = 4, boss = 12, finish = 10 } },
    { name = 'Mythic', health = 2.10, damage = 2.00, moves = 1.25, more = 2, hurry = 0.75, breakAt = 0.07, rare = 12, tricks = 2, chief = 2, overlap = true, wipes = 3,
        pay = { mini = 7, boss = 21, finish = 15 } },
}
-- Enemies stay on the tank: whoever comes first in this list of jobs, kept this far (settings: grip) ahead of everybody else in
-- an enemy's anger while he is within reach of it. From Boss Rush, where it was tuned live.
D.tanks = { xi.job.PLD, xi.job.RUN, xi.job.NIN, xi.job.WAR }
D.tricks =
{
    shell   = { last = 15, crack = 12 },
    charge  = { last = 8 },
    helpers = { last = 45, health = 0.08, damage = 0.45 },
    ward    = { last = 15 },
    flurry  = { last = 12, tired = 12 },
    prayer  = { last = 9, heal = 0.10 },
    -- ice around one of you: health of the ice (part of the boss's), and what it costs that one when it bursts by itself
    freeze  = { last = 20, health = 0.05, hurts = 0.35 },
    -- a second form: nothing hurts him while he changes, then he hits this much harder and faster (haste: 100 = 1%)
    form    = { last = 8, damage = 1.10, haste = 1000 },
}
-- (model: a tall crystal, big enough to hide somebody inside)
D.ice = { name = 'Living Ice', from = 'Snoll', zone = xi.zone.ULEGUERAND_RANGE, size = 1, model = 2351 }
D.healers = { [xi.job.WHM] = true, [xi.job.RDM] = true, [xi.job.SCH] = true }
D.armor = { xi.mod.UDMGPHYS, xi.mod.UDMGRANGE, xi.mod.UDMGMAGIC, xi.mod.UDMGBREATH }
-- Effects that do nothing on a monster but can be read by the squad's Gambits, as in Boss Rush: "stun it now"
D.sign = xi.effect.COMMITMENT
D.prays = xi.effect.DEDICATION

D.wipeRest, D.homeSeconds = 8, 60

-----------------------------------
-- The coins (D.tiers says how many: a clear pays 15, 30 or 50), and the shop
-----------------------------------
-- The level 75 mythic weapons, one for each job; all at the settings' mythicPrice.
D.mythics =
{
    { 'Conqueror',     xi.item.CONQUEROR_75,     'WAR' }, { 'Glanzfaust',    xi.item.GLANZFAUST_75,    'MNK' },
    { 'Yagrush',       xi.item.YAGRUSH_75,       'WHM' }, { 'Laevateinn',    xi.item.LAEVATEINN_75,    'BLM' },
    { 'Murgleis',      xi.item.MURGLEIS_75,      'RDM' }, { 'Vajra',         xi.item.VAJRA_75,         'THF' },
    { 'Burtgang',      xi.item.BURTGANG_75,      'PLD' }, { 'Liberator',     xi.item.LIBERATOR_75,     'DRK' },
    { 'Aymur',         xi.item.AYMUR_75,         'BST' }, { 'Carnwenhan',    xi.item.CARNWENHAN_75,    'BRD' },
    { 'Gastraphetes',  xi.item.GASTRAPHETES_75,  'RNG' }, { 'Kogarasumaru',  xi.item.KOGARASUMARU_75,  'SAM' },
    { 'Nagi',          xi.item.NAGI_75,          'NIN' }, { 'Ryunohige',     xi.item.RYUNOHIGE_75,     'DRG' },
    { 'Nirvana',       xi.item.NIRVANA_75,       'SMN' }, { 'Tizona',        xi.item.TIZONA_75,        'BLU' },
    { 'Death Penalty', xi.item.DEATH_PENALTY_75, 'COR' }, { 'Kenkonken',     xi.item.KENKONKEN_75,     'PUP' },
    { 'Terpsichore',   xi.item.TERPSICHORE_75,   'DNC' }, { 'Tupsimati',     xi.item.TUPSIMATI_75,     'SCH' },
}

-----------------------------------
-- Small helpers
-----------------------------------
-- the pop items: what makes a notorious monster appear (dungeons_pops.lua)
D.pops = {}
do
    local fine, list = pcall(dofile, 'modules/dungeons/lua/dungeons_pops.lua')
    if fine and type(list) == 'table' then
        D.pops = list
    else
        print('[dungeons] no pop items in the shop: ' .. tostring(list))
    end
end

-- where their ??? are: the square on the map, and a quiet place near it (dungeons_spots.lua)
D.spots = {}
do
    local fine, list = pcall(dofile, 'modules/dungeons/lua/dungeons_spots.lua')
    if fine and type(list) == 'table' then
        D.spots = list
    else
        print('[dungeons] no map squares and no travel in the shop: ' .. tostring(list))
    end
end

local COINS  = '[Dungeons]Coins'
local BACK   = { ZONE = '[Dungeons]Zone', X = '[Dungeons]X', Y = '[Dungeons]Y', Z = '[Dungeons]Z', ROT = '[Dungeons]Rot' }
local HOME   = { zone = xi.zone.RULUDE_GARDENS, x = 0, y = 3, z = -9, rot = 192 }
local ID_VAR = 'DUNGEON_RUN'

local function now()
    return GetSystemTime()
end

local function isBot(id)
    return type(BotIsBot) == 'function' and BotIsBot(id) == true
end

-- (D.asPlayer: for tests, ids of bots that count as players)
local function isHuman(entity)
    return entity:isPC() and (not isBot(entity:getID()) or (D.asPlayer ~= nil and D.asPlayer[entity:getID()] == true))
end

local function say(player, text, ...)
    player:printToPlayer('[Dungeon] ' .. string.format(text, ...), xi.msg.channel.SYSTEM_3)
end

local function show(player, menu)
    player:timer(100, function(p) -- one menu closes before the next opens
        local fit = xi.pankration and xi.pankration.fitMenu -- splits a menu that is too long for one packet
        p:customMenu(fit and fit(p, menu) or menu)
    end)
end

local function clamp(value, low, high)
    return math.max(low, math.min(high, value))
end

local function share(list, count)
    return count <= #list and list[math.max(1, count)] or list[#list] + (count - #list) * 0.12
end

-- how often a player has cleared a dungeon on a difficulty (the first has the name it had before there were three)
local function clearsVar(key, tier)
    return string.format('[Dungeons]Clears_%s%s', key, tier > 1 and '_' .. tier or '')
end

D.isOpen = function(player, key, tier)
    return tier <= 1 or D.settings.allTiers == true or player:getCharVar(clearsVar(key, tier - 1)) > 0
end

-- Everyone in the player's party and alliance, squad mates included, each once.
local function companyOf(player)
    local seen, list = {}, {}
    for _, group in ipairs({ { player }, player:getPartyWithTrusts() or {}, player:getAlliance() or {} }) do
        for _, member in pairs(group) do
            if not seen[member:getID()] then
                seen[member:getID()] = true
                list[#list + 1] = member
            end
        end
    end

    return list
end

local function placeOfZone(zoneId)
    for _, place in pairs(D.places) do
        if place.zone == zoneId then
            return place
        end
    end
end

-- Those who are in this copy now.
local function present(run)
    local list = {}
    for _, member in pairs(run.object:getChars()) do
        if member:getZoneID() == run.place.zone then
            list[#list + 1] = member
        end
    end

    return list
end

local function humansIn(run)
    local list = {}
    for _, member in ipairs(present(run)) do
        if isHuman(member) then
            list[#list + 1] = member
        end
    end

    return list
end

local function tellAll(run, text, ...)
    for _, player in ipairs(humansIn(run)) do
        say(player, text, ...)
    end
end

-- Urgent ones also in the linkshell's color, for those who only watch that tab. It never reaches the linkshell itself.
local function alert(run, text, ...)
    for _, player in ipairs(humansIn(run)) do
        player:printToPlayer('[Dungeon] ' .. string.format(text, ...), xi.msg.channel.NS_LINKSHELL)
    end
end

-----------------------------------
-- What a boss says (kind.lines), in the chat
local function speak(run, foe, what)
    local line = foe.kind.lines and foe.kind.lines[what]
    if line then
        tellAll(run, '%s: "%s"', foe.kind.name, line)
    end
end

-----------------------------------
-- The way back
-----------------------------------
local function keepBack(player)
    local pos = player:getPos()
    player:setCharVar(BACK.X, math.floor(pos.x * 100))
    player:setCharVar(BACK.Y, math.floor(pos.y * 100))
    player:setCharVar(BACK.Z, math.floor(pos.z * 100))
    player:setCharVar(BACK.ROT, pos.rot or 0)
    player:setCharVar(BACK.ZONE, player:getZoneID())
end

local function clearBack(player)
    for _, name in pairs(BACK) do
        player:setCharVar(name, 0)
    end
end

local function wayBack(player)
    local zone = player:getCharVar(BACK.ZONE)
    if zone == 0 then
        return HOME
    end

    return { zone = zone, x = player:getCharVar(BACK.X) / 100, y = player:getCharVar(BACK.Y) / 100,
        z = player:getCharVar(BACK.Z) / 100, rot = player:getCharVar(BACK.ROT) }
end

-- "Experience kept" goes up to all of it while somebody is inside, and comes off again on the way out.
local function keepExp(run, member)
    local missing = 100 - member:getMod(xi.mod.EXPERIENCE_RETAINED)
    if not run.kept[member:getID()] and missing > 0 then
        member:addMod(xi.mod.EXPERIENCE_RETAINED, missing)
        run.kept[member:getID()] = missing
    end
end

-- A Paladin holds enemies more easily in here: squads hit harder than one tank can shout (settings: tankHelp).
-- (written down with the run: the character's own local variables are gone after a fall, and it was given twice)
local function helpTank(run, member)
    local more = math.floor(D.settings.tankHelp)
    if more > 0 and member:getMainJob() == xi.job.PLD and not run.tanks[member:getID()] then
        member:addMod(xi.mod.ENMITY, more)
        run.tanks[member:getID()] = more
    end
end

local function sendHome(run, player, to)
    local more = run and run.tanks[player:getID()]
    if more then
        run.tanks[player:getID()] = nil
        player:delMod(xi.mod.ENMITY, more)
    end

    local added = run and run.kept[player:getID()]
    if added then
        run.kept[player:getID()] = nil
        if player:getMod(xi.mod.EXPERIENCE_RETAINED) >= 100 then
            player:delMod(xi.mod.EXPERIENCE_RETAINED, added)
        end
    end

    to = to or wayBack(player)
    if isHuman(player) then
        clearBack(player)
    end

    player:setPos(to.x, to.y, to.z, to.rot, to.zone)
end

-----------------------------------
-- Enemies
-----------------------------------
local function setHealth(mob, health)
    local mods = { xi.mod.HP, xi.mod.BASE_HP, xi.mod.FOOD_HP } -- (one holds 16 bits, so three share it)
    for _, mod in ipairs(mods) do
        mob:setMod(mod, 0)
    end

    mob:setMod(xi.mod.HPP, 0)
    mob:updateHealth()
    local missing = health - mob:getMaxHP()
    if missing < 0 then -- (the three above only add: less than it was born with goes by percent)
        mob:setMod(xi.mod.HPP, math.floor(missing * 100 / mob:getMaxHP()))
        missing = 0
    end

    for _, mod in ipairs(mods) do
        local part = clamp(missing, -32000, 32000)
        mob:setMod(mod, part)
        missing = missing - part
    end

    mob:updateHealth()
    mob:setHP(mob:getMaxHP())
end

-- extra weapon damage; special moves go without it
local function setWeapon(foe, on)
    local extra = on and math.floor(D.might[foe.tier].weapon * math.min(1, foe.level / 75) * foe.damage / 150) or 0
    foe.mob:setMobMod(xi.mobMod.BASE_DAMAGE_MODIFIER, extra)
    foe.mob:setMobMod(xi.mobMod.BASE_DAMAGE_MULTIPLIER, on and foe.damage or math.floor(foe.damage * foe.soft))
end

-- the level, health and damage of an enemy for the squad that came
D.strength = function(run, kind, tier)
    local count, level = run.count, clamp(run.level, 50, 75)
    local byLvl        = (level / 75) ^ 1.8
    local health, damage
    if tier == 'pack' then
        health, damage = D.packHealth, D.packDamage
    else
        health, damage = kind.hp * D.bossHealth, kind.damage * D.bossDamage
    end

    health, damage = health * run.tier.health, damage * run.tier.damage
    if kind.mythic and run.tier == D.tiers[#D.tiers] then -- (a boss with numbers of its own on the hardest: mythic = { health, damage }, times the rest)
        health, damage = health * kind.mythic[1], damage * kind.mythic[2]
    end

    health = health * D.settings.health * share(D.healthFor, count) * byLvl
    damage = damage * D.settings.damage * share(D.damageFor, count) * (run.healer and 1 or 0.8)

    return math.floor(level + 0.5) + (kind.levels or 0), math.max(1, math.floor(health)), math.floor(damage)
end

-- When a boss does what. Harder: one or two tricks more, of the kinds it does not know yet, each in the longest quiet stretch of the fight.
-- Hardest: every second one comes right on top of the one before it.
D.extra = { 'charge', 'flurry', 'prayer', 'ward', 'shell' }
D.planOf = function(tier, kind)
    local plan, knows = {}, {}
    for _, trick in ipairs(kind.tricks or {}) do
        plan[#plan + 1] = { trick[1], trick[2] }
        knows[trick[1]] = true
    end

    for _ = 1, #plan > 0 and tier.tricks or 0 do
        local new
        for _, name in ipairs(D.extra) do
            new = new or (not knows[name] and name)
        end

        local most, at, before = 0, 50, 100
        for n = 1, #plan + 1 do
            local after = plan[n] and plan[n][2] or 8
            if before - after >= most then
                most, at = before - after, math.floor((before + after) / 2)
            end

            before = after
        end

        plan[#plan + 1] = { new or 'charge', at }
        knows[new or 'charge'] = true
        table.sort(plan, function(a, b) return a[2] > b[2] end)
    end

    if tier.overlap then
        for n = 2, #plan, 2 do
            plan[n][2] = math.max(plan[n][2], plan[n - 1][2] - 4)
        end
    end

    return plan
end

-- The leader of a group: the first enemy, with tricks of its own. Each group of a dungeon gets another one to begin with.
D.chiefTricks = { 'charge', 'shell', 'flurry', 'ward' }
D.chief = function(run, kind)
    local plan = {}
    for n = 1, run.tier.chief do
        plan[n] = { D.chiefTricks[(run.at + n - 2) % #D.chiefTricks + 1], n == 1 and 80 or 40 }
    end

    return setmetatable({ name = #kind.name <= 17 and kind.name .. ' Chief' or kind.name, chief = plan }, { __index = kind })
end

-- The enemies of a step: the harder ones add some more of the group's own kind, a few steps beside it.
D.crowd = function(run, step)
    local list = {}
    for n, kind in ipairs(step.mobs) do
        list[n] = kind
    end

    if not step.tier then
        for n = 1, run.tier.more do
            local kind = step.mobs[(n - 1) % #step.mobs + 1]
            local at   = { x = kind.x + (n % 2 == 1 and 2.5 or -2.5), y = kind.y, z = kind.z + (n % 2 == 1 and -2.5 or 2.5) }
            at = run.zone:findClosestNavPoint(at) or at
            list[#list + 1] = setmetatable({ x = at.x, y = at.y, z = at.z }, { __index = kind })
        end

        if run.tier.chief then
            list[1] = D.chief(run, list[1])
        end
    end

    return list
end

D.newMoves = {} -- [a boss's id] = its moves in its second form
local function makeFoe(run, kind, tier, spot, level, health, damage)
    local mob = run.object:insertDynamicEntity({
        objtype               = xi.objType.MOB,
        name                  = kind.name,
        packetName            = kind.name,
        template              = kind.from,
        templateZone          = kind.zone,
        modelSize             = kind.size,
        x                     = spot.x,
        y                     = spot.y,
        z                     = spot.z,
        rotation              = 128,
        allegiance            = xi.allegiance.MOB,
        minLevel              = level,
        maxLevel              = level,
        releaseIdOnDisappear  = true,
        onMobMobskillChoose   = kind.moves and function(mob)
            local moves = D.newMoves[mob:getID()] or kind.moves -- (another list in a second form)
            return moves[math.random(1, #moves)]
        end or nil,
        specialSpawnAnimation = false,
    })
    if not mob then
        error('no body for ' .. kind.name)
    end

    D.newMoves[mob:getID()] = nil -- (ids are used again)
    mob:setSpawn(spot.x, spot.y, spot.z, 128)
    mob:spawn()

    local foe    = { mob = mob, id = mob:getID(), kind = kind, tier = tier, level = level, damage = damage, soft = run.tier.moves / run.tier.damage, plan = {} }
    local might  = D.might[tier]
    local byLvl  = math.min(1, level / 75)
    local boss   = tier == 'mini' or tier == 'boss'
    mob:setMobMod(xi.mobMod.NO_DROPS, 1)
    mob:setMobMod(xi.mobMod.GIL_MAX, -1)
    mob:setMobMod(xi.mobMod.NO_DESPAWN, 1)
    mob:setMobMod(xi.mobMod.NO_REST, 1)
    mob:setMobMod(xi.mobMod.ROAM_DISTANCE, 3)
    mob:setMobMod(xi.mobMod.CLAIM_TYPE, xi.claimType.NON_EXCLUSIVE)
    mob:setMobMod(xi.mobMod.BASE_DAMAGE_MULTIPLIER, damage)
    if boss then
        mob:setMobMod(xi.mobMod.CHECK_AS_NM, 1)
        mob:setMobMod(xi.mobMod.NO_AGGRO, 1) -- it waits for your first hit
        mob:setMobMod(xi.mobMod.NO_LINK, 1)
    else
        mob:setMobMod(xi.mobMod.SUPERLINK, run.at) -- a group fights together
    end

    mob:setMod(xi.mod.ATT, math.floor(might.attack * byLvl))
    mob:setMod(xi.mod.ACC, math.floor(might.accuracy * byLvl))
    mob:setMod(xi.mod.DOUBLE_ATTACK, might.double)
    mob:setMod(xi.mod.HASTE_MAGIC, might.haste * 100)
    mob:setMod(xi.mod.REGAIN, might.regain)
    setHealth(mob, health)
    setWeapon(foe, true)

    mob:addListener('DEATH', 'DUNGEON_DEATH', function()
        foe.dead = true
    end)

    if boss then
        foe.plan = D.planOf(run.tier, kind)
    elseif kind.chief then
        for n, trick in ipairs(kind.chief) do
            foe.plan[n] = { trick[1], trick[2] }
        end
    end

    if #foe.plan > 0 then
        mob:addListener('WEAPONSKILL_STATE_ENTER', 'DUNGEON_SKILL', function()
            foe.bareTill = now() + 10
            setWeapon(foe, false)
        end)
        mob:addListener('WEAPONSKILL_STATE_EXIT', 'DUNGEON_SKILL_END', function()
            foe.bareTill = nil
            setWeapon(foe, true)
        end)
        -- a short stun can come and go between two looks, so it is noted the moment it lands
        mob:addListener('EFFECT_GAIN', 'DUNGEON_EFFECT', function(_, effect)
            local kind = effect:getEffectType()
            if foe.charge and kind == xi.effect.STUN then
                foe.charge.stopped = true
            elseif foe.prayer and (kind == xi.effect.STUN or kind == xi.effect.SILENCE) then
                foe.prayer.stopped = true
            end
        end)
    end

    return foe
end

-----------------------------------
-- The fight report: three lines in log/map-server.log for every fight, to balance the dungeons with. It only looks: whatever
-- goes wrong in here never touches the run.
-----------------------------------
local JOBS = {}
for name, id in pairs(xi.job) do
    JOBS[id] = name
end

local function quietly(what, ...)
    local ok, err = pcall(what, ...)
    if not ok and now() >= (D.reportErrorAt or 0) then
        D.reportErrorAt = now() + 60
        print('[dungeons] report: ' .. tostring(err))
    end
end

local function event(run, text, ...)
    local rec = run.rec
    if rec and rec.since and #rec.events < 40 then
        rec.events[#rec.events + 1] = string.format('%ds ', now() - rec.since) .. string.format(text, ...)
    end
end

local function listenTo(run, foe)
    foe.mob:addListener('TAKE_DAMAGE', 'DUNGEON_REPORT', function(_, amount, attacker)
        quietly(function()
            local rec = run.rec
            if rec and attacker and type(amount) == 'number' and amount > 0 then
                local owner = not attacker:isPC() and attacker:getMaster() or attacker
                local name  = owner:getName()
                rec.dealt[name] = (rec.dealt[name] or 0) + amount
                rec.total       = rec.total + amount
            end
        end)
    end)
    foe.mob:addListener('WEAPONSKILL_STATE_ENTER', 'DUNGEON_REPORT_MOVE', function(_, skill)
        if run.rec then
            run.rec.move = { name = string.format('%s move %s', foe.kind.name, tostring(skill)), till = now() + 6 }
        end
    end)
end

local function startReport(run)
    run.rec = { who = {}, on = {}, looks = 0, dealt = {}, total = 0, events = {}, falls = 0, foes = {} }
    for n, foe in ipairs(run.foes) do
        run.rec.foes[n] = foe
        foe.left = 100
        listenTo(run, foe)
    end
end

-- once a second while they fight: who the first enemy is after, and how everybody is
local function lookAround(run)
    local rec = run.rec
    if not rec then
        return
    end

    if not rec.since then
        rec.since = now()
        quietly(D.meet, run)
    end

    for _, foe in ipairs(rec.foes) do
        foe.left = foe.dead and 0 or foe.mob:isSpawned() and foe.mob:getHPP() or foe.left
    end

    for _, foe in ipairs(run.foes) do
        if not foe.dead and foe.mob:isSpawned() and foe.mob:getHP() > 0 then
            local target = foe.mob:getTarget()
            if target then
                rec.on[target:getName()] = (rec.on[target:getName()] or 0) + 1
                rec.looks                = rec.looks + 1
            end

            break
        end
    end

    for _, member in ipairs(present(run)) do
        local name, hp = member:getName(), member:getHPP()
        local one = rec.who[name]
        if not one then
            one = { job = string.format('%s%d', JOBS[member:getMainJob()] or '?', member:getMainLvl()), low = 100, last = hp, drop = 0, mp = member:getMaxMP() > 0 and 100 or nil }
            rec.who[name] = one
        end

        one.low = math.min(one.low, hp)
        one.mp  = one.mp and math.min(one.mp, member:getMPP())
        if one.last - hp > one.drop then
            one.drop = one.last - hp
            one.why  = rec.move and now() <= rec.move.till and rec.move.name or nil
        end

        one.last = hp
        if member:isAlive() then
            one.down = nil
        elseif not one.down then
            one.down  = true
            rec.falls = rec.falls + 1
            event(run, '%s fell%s', name, rec.move and now() <= rec.move.till and ' (' .. rec.move.name .. ')' or '')
        end
    end
end

-- What a Gambits rule says, in words short enough to read: who it looks at, when, and what it does
local function wordsOf(value)
    if type(value) ~= 'table' then
        return tostring(value)
    end

    local t = {}
    for _, one in ipairs(value) do
        t[#t + 1] = wordsOf(one)
    end

    for key, one in pairs(value) do
        if type(key) ~= 'number' then
            t[#t + 1] = tostring(key) .. '=' .. wordsOf(one)
        end
    end

    return table.concat(t, ' ')
end

local function ruleWords(rule)
    local when = {}
    for _, cond in ipairs(rule.conds or { rule.cond, rule.cond2 }) do
        when[#when + 1] = wordsOf(cond)
    end

    return string.format('%s%s: if %s, do %s', rule.on == false and '(off) ' or '', wordsOf(rule.target), table.concat(when, ' + '), wordsOf(rule.action))
end

-- Who is in the squad: jobs, never names, and the Gambits each squad mate goes by. Written down once for everybody who fights.
D.meet = function(run)
    for _, member in ipairs(present(run)) do
        local name = member:getName()
        if not run.team[name] then
            local job   = JOBS[member:getMainJob()] or '?'
            local label = isHuman(member) and job .. ' (player)' or job
            run.jobs[label] = (run.jobs[label] or 0) + 1
            if run.jobs[label] > 1 then
                label = label .. ' ' .. run.jobs[label]
            end

            local one = { label = label, order = #run.order + 1, job = job .. member:getMainLvl() .. (member:getSubLvl() > 0 and '/' .. (JOBS[member:getSubJob()] or '?') .. member:getSubLvl() or '') }
            run.team[name]            = one
            run.order[#run.order + 1] = one
            if isHuman(member) then
                one.gambits = 'played by a person'
            else
                quietly(D.gambitsOf, run, member, one)
            end
        end
    end
end

D.gambitsOf = function(run, member, one)
    one.gambits = 'not found'
    if type(GetSquad) ~= 'function' then
        return
    end

    local R = require('modules/custom/lua/squad_rulesets')
    local G = require('modules/custom/lua/gambits_squad')
    for _, player in ipairs(humansIn(run)) do
        for _, mate in ipairs(GetSquad(player:getID()) or {}) do
            if mate.name == member:getName() then
                local job  = member:getMainJob()
                local pick = R.choice(player, member, mate.id, job)
                local set  = R.findChosen(pick.num, pick.hash, job, R.load(), true, mate.id)
                one.gambits = set and string.format('"%s" (%d rules)', set.name, #set.rules) or 'the job\'s own rules (no set chosen)'
                one.rules, one.wire = {}, {}
                for n, rule in ipairs(set and set.rules or {}) do
                    one.rules[n] = ruleWords(rule)
                    one.wire[n]  = tostring(type(G) == 'table' and G.encodeRule and G.encodeRule(rule, n) or '?')
                end

                return
            end
        end
    end
end

-- names out, jobs in
local function masked(run, text)
    for name, one in pairs(run.team) do
        text = text:gsub('%f[%a]' .. name .. '%f[%A]', (one.label:gsub('%%', '%%%%')))
    end

    return text
end

-- One run as text, for a file somebody can post.
D.storyOf = function(run)
    local t = {}
    local function add(text, ...)
        t[#t + 1] = select('#', ...) > 0 and string.format(text, ...) or text
    end

    local took = (run.endedAt or now()) - (run.startedAt or now())
    add('=== %s, %s: %s, %d:%02d, %s ===', run.place.name, run.tier.name, run.result or 'not finished', math.floor(took / 60), took % 60,
        os.date('%d %b %Y %H:%M', run.startedAt or now()))
    add('Squad of %d, average level %d. Everybody fell %d time%s. Wind-ups and prayers stopped %d, missed %d.', run.count, run.level, run.wipes, run.wipes == 1 and '' or 's',
        run.note.broken or 0, run.note.missed or 0)
    local changed = {}
    for key, value in pairs(D.settings) do
        if value ~= D.standard[key] then
            changed[#changed + 1] = string.format('%s = %s', key, tostring(value))
        end
    end

    table.sort(changed)
    add('Changed settings: ' .. (#changed > 0 and table.concat(changed, ', ') or 'none'))
    add('')
    add('THE SQUAD')
    for _, one in ipairs(run.order) do
        add('- %s: %s. Gambits: %s', one.label, one.job, one.gambits)
        for n, rule in ipairs(one.rules or {}) do
            add('    %d. %s', n, rule)
        end
    end

    add('')
    add('THE FIGHTS')
    for _, line in ipairs(run.story) do
        add('%s', line)
    end

    local wired
    for _, one in ipairs(run.order) do
        if one.wire and #one.wire > 0 then
            if not wired then
                wired = true
                add('')
                add('THE SAME GAMBITS FOR THE MAKER OF THE MOD (to load them exactly)')
            end

            add('[%s] %s', one.label, one.gambits)
            for _, line in ipairs(one.wire) do
                add('%s', line)
            end
        end
    end

    return table.concat(t, '\n')
end

D.KEEP    = 20 -- runs in one report
D.reports = {} -- by player id: their last runs as text, newest first, until the server stops
D.keepReport = function(run)
    if #run.story == 0 then
        return
    end

    local text = D.storyOf(run)
    for id in pairs(run.humans) do
        local list = D.reports[id] or {}
        D.reports[id] = list
        table.insert(list, 1, text)
        list[D.KEEP + 1] = nil
    end
end

D.REPORT = 'dungeon-report.txt' -- (beside the launcher: the server runs one folder deeper)
D.saveReport = function(player)
    local list = {}
    local run  = D.runs[player:getInstance() and player:getInstance():getLocalVar(ID_VAR) or 0]
    if run and #run.story > 0 then
        list[1] = D.storyOf(run)
    end

    for _, text in ipairs(D.reports[player:getID()] or {}) do
        list[#list + 1] = text
    end

    if #list == 0 then
        say(player, 'No run to report yet. (Runs are kept until the server stops.)')
        return
    end

    local file, why = io.open('../' .. D.REPORT, 'w')
    if not file then
        print('[dungeons] the report could not be written: ' .. tostring(why))
        say(player, 'The report could not be written (see the server log).')
        return
    end

    file:write('Dungeons ', D.VERSION, ' report. No names in it, only jobs. Attach this file to your post.\n\n',
        'Please fill in:\n  What worked: \n  What did not work: \n  Too easy, right or too hard: \n  Anything unclear on the way: \n\n',
        table.concat(list, '\n\n\n'), '\n')
    file:close()
    say(player, 'Saved your last %s as %s, in the game\'s main folder (where the launcher is).', #list == 1 and 'run' or #list .. ' runs', D.REPORT)
    say(player, 'Write what worked and what did not at the top, and attach the file to your post.')
end

local function shares(list, total)
    local t = {}
    for name, n in pairs(list) do
        t[#t + 1] = { name = name, n = n }
    end

    table.sort(t, function(a, b)
        return a.n > b.n
    end)
    for n, one in ipairs(t) do
        t[n] = string.format('%s %d%%', one.name, math.floor(one.n * 100 / math.max(1, total) + 0.5))
    end

    return #t > 0 and table.concat(t, ', ') or 'nobody'
end

local function report(run, how)
    local rec = run.rec
    run.rec = nil
    if not rec or not rec.since then
        return -- (nobody fought)
    end

    local foes, squad, bare = {}, {}, {}
    for _, foe in ipairs(rec.foes) do -- (by now their bodies may be gone: only what was written down)
        foes[#foes + 1] = string.format('%s lv%d %s', foe.kind.name, foe.level, (how == 'won' or foe.dead or foe.left <= 0) and 'down' or foe.left .. '%')
    end

    for name, one in pairs(rec.who) do
        squad[#squad + 1] = string.format('%s %s %d%%%s (-%d%s)', name, one.job, one.low, one.mp and string.format(' mp %d%%', one.mp) or '', one.drop, one.why and ' ' .. one.why or '')
        bare[#bare + 1] = squad[#squad]:gsub(' ' .. one.job, '', 1)
    end

    table.sort(squad)
    local head = string.format('[dungeons] fight %s (%s) %d/%d', run.place.name, run.tier.name, run.at, #run.place.steps)
    print(string.format('%s: %s after %d s, falls %d, squad of %d. Enemies: %s. After: %s. Damage: %s', head, how, now() - rec.since, rec.falls, run.count,
        table.concat(foes, ', '), shares(rec.on, rec.looks), shares(rec.dealt, rec.total)))
    print(string.format('%s lowest HP, lowest MP (biggest loss in a second): %s', head, table.concat(squad, ', ')))
    print(string.format('%s events: %s', head, #rec.events > 0 and table.concat(rec.events, ', ') or 'none'))

    local tell = run.story
    if #tell < 200 then
        tell[#tell + 1] = string.format('%d/%d %s after %d s: %s', run.at, #run.place.steps, how, now() - rec.since, table.concat(foes, ', '))
        tell[#tell + 1] = masked(run, '    enemies went after: ' .. shares(rec.on, rec.looks))
        tell[#tell + 1] = masked(run, '    damage: ' .. shares(rec.dealt, rec.total))
        tell[#tell + 1] = masked(run, '    lowest HP and MP (biggest loss in a second): ' .. table.concat(bare, ', '))
        tell[#tell + 1] = masked(run, '    events: ' .. (#rec.events > 0 and table.concat(rec.events, ', ') or 'none'))
    end
end

-- The one in the ice is free again. hurt: the ice burst by itself, that costs health but never kills.
local function thaw(run, hurt)
    local ice = run.ice
    if not ice then
        return
    end

    run.ice = nil
    for _, member in ipairs(present(run)) do
        if member:getID() == ice.who then
            member:delStatusEffectSilent(xi.effect.TERROR)
            if hurt and member:isAlive() then
                member:setHP(math.max(1, member:getHP() - math.floor(member:getMaxHP() * D.tricks.freeze.hurts)))
            end
        end
    end

    if not ice.foe.dead then
        ice.foe.dead = true
        pcall(DespawnMob, ice.foe.id, run.object)
    end
end

local function removeFoes(run)
    thaw(run)
    for _, foe in ipairs(run.foes) do
        if not foe.dead then
            pcall(DespawnMob, foe.id, run.object)
        end
    end

    run.foes = {}
end

-- who helpers go for: the tank, or without one the first who stands
local function preyOf(run)
    local members = present(run)
    local tank    = D.tankOf(members)
    for _, member in ipairs(tank and {} or members) do
        if member:isAlive() then
            return member
        end
    end

    return tank
end

-----------------------------------
-- What bosses do. One at a time, and every one can be answered.
-----------------------------------
D.start =
{
    shell = function(run, foe)
        foe.shell = { step = 'shut', till = now() + D.tricks.shell.last }
        foe.mob:setMod(xi.mod.UDMGPHYS, -5000)
        foe.mob:setMod(xi.mod.UDMGRANGE, -5000)
        tellAll(run, '%s is guarded! Weapons do half damage for %d seconds. Magic goes through.', foe.kind.name, D.tricks.shell.last)
        alert(run, 'Use magic! (%s)', foe.kind.name)
    end,

    charge = function(run, foe)
        local last = math.floor(D.tricks.charge.last * run.tier.hurry + 0.5)
        foe.charge = { till = now() + last, hp = foe.mob:getHP() }
        foe.mob:addStatusEffect(D.sign, { power = 1, duration = last + 5, origin = foe.mob, icon = 0, silent = true })
        tellAll(run, '%s winds up for something big! Stun it or hit it hard within %d seconds.', foe.kind.name, last)
        alert(run, 'Stun it now! (%s)', foe.kind.name)
    end,

    helpers = function(run, foe)
        local pos    = foe.mob:getPos()
        local target = foe.mob:getTarget() or preyOf(run)
        local count  = run.count >= 4 and 2 or 1
        for n = 1, count do
            local spot = { x = pos.x + (n == 1 and 3 or -3), y = pos.y, z = pos.z + 2 }
            spot = run.zone:findClosestNavPoint(spot) or spot
            local helper = makeFoe(run, foe.kind.helper, 'helper', spot, math.max(1, foe.level - 6),
                math.floor(foe.mob:getMaxHP() * D.tricks.helpers.health), math.floor(foe.damage * (foe.kind.helper.damage or D.tricks.helpers.damage)))
            helper.till = now() + D.tricks.helpers.last
            if foe.kind.helper.regain then
                helper.mob:setMod(xi.mod.REGAIN, foe.kind.helper.regain)
            end

            run.foes[#run.foes + 1] = helper
            if target then
                helper.mob:updateEnmity(target)
            end
        end

        tellAll(run, '%s calls for help! The helpers run off after %d seconds.', foe.kind.name, D.tricks.helpers.last)
        alert(run, 'Helpers coming!')
    end,

    ward = function(run, foe)
        foe.wardTill = now() + D.tricks.ward.last
        foe.mob:setMod(xi.mod.UDMGMAGIC, -5000)
        tellAll(run, '%s is warded! Magic does half damage for %d seconds. Weapons go through.', foe.kind.name, D.tricks.ward.last)
        alert(run, 'Use weapons! (%s)', foe.kind.name)
    end,

    flurry = function(run, foe)
        foe.flurry = { step = 'fast', till = now() + D.tricks.flurry.last }
        foe.mob:setMod(xi.mod.DOUBLE_ATTACK, 50)
        tellAll(run, '%s attacks in a flurry for %d seconds!', foe.kind.name, D.tricks.flurry.last)
        alert(run, 'Heal the tank! (%s)', foe.kind.name)
    end,

    prayer = function(run, foe)
        local last = math.floor(D.tricks.prayer.last * run.tier.hurry + 0.5)
        foe.prayer = { till = now() + last, hp = foe.mob:getHP() }
        foe.mob:addStatusEffect(D.prays, { power = 1, duration = last + 5, origin = foe.mob, icon = 0, silent = true })
        tellAll(run, '%s begins to pray! Silence it, stun it or hit it hard within %d seconds.', foe.kind.name, last)
        alert(run, 'Stun or silence it! (%s)', foe.kind.name)
    end,

    -- One of the squad freezes: never the tank or a healer, and a squad mate rather than a player. Break the ice to free them.
    freeze = function(run, foe)
        local members = present(run)
        local tank    = D.tankOf(members)
        local mates, players = {}, {}
        for _, member in ipairs(members) do
            if member:isAlive() and not (tank and member:getID() == tank:getID()) and not D.healers[member:getMainJob()] then
                local list = isHuman(member) and players or mates
                list[#list + 1] = member
            end
        end

        local list = #mates > 0 and mates or players
        if #list == 0 or run.count < 3 or run.ice then -- (too few to spare one)
            D.start.charge(run, foe)
            return
        end

        local who  = list[math.random(1, #list)]
        -- the crystal closes around them, where they stand, and carries their name
        local kind = setmetatable({ name = 'Frozen ' .. who:getName() }, { __index = D.ice })
        local ice  = makeFoe(run, kind, 'helper', who:getPos(), math.max(1, foe.level - 6), math.max(1, math.floor(foe.mob:getMaxHP() * D.tricks.freeze.health)), 1)
        ice.mob:setModelId(kind.model)
        ice.mob:setAutoAttackEnabled(false)
        ice.mob:setMobAbilityEnabled(false)
        ice.mob:setMagicCastingEnabled(false)
        ice.mob:setMobMod(xi.mobMod.NO_MOVE, 1)
        local last = D.tricks.freeze.last
        who:addStatusEffect(xi.effect.TERROR, { power = 1, duration = last + 5, origin = foe.mob })
        run.foes[#run.foes + 1] = ice
        run.ice = { who = who:getID(), name = who:getName(), foe = ice, till = now() + last }
        speak(run, foe, 'freeze')
        tellAll(run, '%s freezes %s! Attack the crystal around them: it has to break within %d seconds.', foe.kind.name, who:getName(), last)
        alert(run, 'Break the ice! (%s)', who:getName())
        local target = foe.mob:getTarget()
        if target then
            ice.mob:updateEnmity(target)
        end
    end,

    -- At half health: he closes up, his helpers come, and he gets up in another body (kind.form).
    form = function(run, foe)
        foe.form = { till = now() + D.tricks.form.last }
        for _, mod in ipairs(D.armor) do
            foe.mob:setMod(mod, -10000)
        end

        foe.mob:setTP(0)
        foe.mob:setAutoAttackEnabled(false)
        foe.mob:setMobAbilityEnabled(false)
        speak(run, foe, 'form')
        tellAll(run, '%s changes! Nothing hurts him for %d seconds. Heal up and deal with his helpers.', foe.kind.name, D.tricks.form.last)
        alert(run, 'He changes! Heal up. (%s)', foe.kind.name)
        if foe.kind.helper then
            D.start.helpers(run, foe)
        end
    end,

    rage = function(run, foe)
        foe.rage = 1500
        foe.mob:setMod(xi.mod.ATTP, 20)
        foe.mob:setMod(xi.mod.HASTE_ABILITY, foe.flurry and foe.flurry.step == 'tired' and -2500 or foe.rage)
        tellAll(run, '%s goes berserk! It hits harder and faster until it falls.', foe.kind.name)
        alert(run, 'Berserk! (%s)', foe.kind.name)
    end,
}

-- Helpers that stand around get sent at the tank again.
local function wakeHelpers(run)
    for _, foe in ipairs(run.foes) do
        if foe.tier == 'helper' and foe.till and not foe.dead and foe.mob:isSpawned() and foe.mob:getHP() > 0 and not foe.mob:isEngaged() and now() >= (foe.wakeAt or 0) then
            foe.wakeAt = now() + 3
            local target = preyOf(run)
            if target then
                foe.mob:updateEnmity(target)
                foe.woken = (foe.woken or 0) + 1
                if foe.woken == 2 then -- (the first look may come before it has started)
                    quietly(event, run, 'an idle helper was sent in')
                end
            end
        end
    end
end

-- The ice around somebody: broken, burst by itself, or not needed any more.
local function watchIce(run)
    local ice = run.ice
    if not ice then
        return
    end

    local held
    for _, member in ipairs(present(run)) do
        held = held or (member:getID() == ice.who and member:isAlive())
    end

    if not held then
        thaw(run)
    elseif ice.foe.dead or not ice.foe.mob:isSpawned() or ice.foe.mob:getHP() <= 0 then
        ice.foe.dead = true
        thaw(run)
        tellAll(run, 'The ice breaks! %s is free.', ice.name)
        quietly(event, run, 'ice broken')
    elseif not ice.warned and now() >= ice.till - D.tricks.freeze.last / 2 and now() < ice.till then
        ice.warned = true
        tellAll(run, '%s is still frozen! Target "Frozen %s" and break it: %d seconds left.', ice.name, ice.name, ice.till - now())
        alert(run, 'Break the ice! (%s)', ice.name)
    elseif now() >= ice.till then
        thaw(run, true)
        tellAll(run, 'The ice bursts! %s is free, but badly hurt.', ice.name)
        alert(run, 'Heal %s!', ice.name)
        quietly(event, run, 'ice burst')
    end
end

local function rise(run, foe)
    local mob, new = foe.mob, foe.kind.form
    foe.form = nil
    for _, mod in ipairs(D.armor) do
        mob:setMod(mod, 0)
    end

    if new.model then
        mob:setModelId(new.model)
    end

    D.newMoves[foe.id] = new.moves
    foe.damage = math.floor(foe.damage * D.tricks.form.damage)
    foe.rage   = math.max(foe.rage or 0, D.tricks.form.haste)
    mob:setMod(xi.mod.HASTE_ABILITY, foe.rage)
    setWeapon(foe, true)
    mob:setAutoAttackEnabled(true)
    mob:setMobAbilityEnabled(true)
    speak(run, foe, 'risen')
    tellAll(run, '%s', new.text)
    alert(run, 'Second form! (%s)', foe.kind.name)
end

local function watchBoss(run, foe)
    local mob, t = foe.mob, now()
    if foe.kind.lines then
        if not foe.greeted and mob:isEngaged() then
            foe.greeted = true
            speak(run, foe, 'start')
        elseif not foe.warned and mob:getHPP() <= 10 then
            foe.warned = true
            speak(run, foe, 'low')
        end
    end

    if foe.form then
        if t >= foe.form.till then
            rise(run, foe)
        end

        return -- (nothing else happens while he changes)
    end

    if foe.bareTill and t >= foe.bareTill then
        foe.bareTill = nil -- a move that never said it ended
        setWeapon(foe, true)
    end

    if foe.shell and t >= foe.shell.till then
        local cracks = foe.shell.step == 'shut'
        foe.shell = cracks and { step = 'cracked', till = t + D.tricks.shell.crack } or nil
        mob:setMod(xi.mod.UDMGPHYS, cracks and 2500 or 0)
        mob:setMod(xi.mod.UDMGRANGE, cracks and 2500 or 0)
        if cracks then
            tellAll(run, 'The guard cracks! Weapons do 25%% more to %s for %d seconds.', foe.kind.name, D.tricks.shell.crack)
            alert(run, 'Weapons now!')
        end
    end

    if foe.charge then
        local lost   = (foe.charge.hp - mob:getHP()) / mob:getMaxHP()
        local broken = foe.charge.stopped or lost >= run.tier.breakAt or mob:hasStatusEffect(xi.effect.STUN)
        if broken or t >= foe.charge.till then
            foe.charge = nil
            mob:delStatusEffectSilent(D.sign)
            mob:setTP(broken and 0 or 3000)
            tellAll(run, broken and 'The wind-up is broken!' or '%s lets loose!', foe.kind.name)
            run.note[broken and 'broken' or 'missed'] = (run.note[broken and 'broken' or 'missed'] or 0) + 1
            quietly(event, run, broken and 'broken' or 'not broken')
        end
    end

    if foe.prayer then
        local lost   = (foe.prayer.hp - mob:getHP()) / mob:getMaxHP()
        local broken = foe.prayer.stopped or lost >= run.tier.breakAt or mob:hasStatusEffect(xi.effect.STUN) or mob:hasStatusEffect(xi.effect.SILENCE)
        if broken or t >= foe.prayer.till then
            foe.prayer = nil
            mob:delStatusEffectSilent(D.prays)
            if broken then
                tellAll(run, 'The prayer is broken!')
            else
                mob:setHP(math.min(mob:getMaxHP(), mob:getHP() + math.floor(mob:getMaxHP() * D.tricks.prayer.heal)))
                tellAll(run, '%s finishes the prayer and heals.', foe.kind.name)
            end

            run.note[broken and 'broken' or 'missed'] = (run.note[broken and 'broken' or 'missed'] or 0) + 1
            quietly(event, run, broken and 'broken' or 'not broken')
        end
    end

    if foe.wardTill and t >= foe.wardTill then
        foe.wardTill = nil
        mob:setMod(xi.mod.UDMGMAGIC, 0)
        tellAll(run, 'The ward fades.')
    end

    if foe.flurry and t >= foe.flurry.till then
        local tires = foe.flurry.step == 'fast'
        foe.flurry = tires and { step = 'tired', till = t + D.tricks.flurry.tired } or nil
        mob:setMod(xi.mod.DOUBLE_ATTACK, tires and 0 or D.might[foe.tier].double)
        mob:setMod(xi.mod.HASTE_ABILITY, tires and -2500 or foe.rage or 0)
        if tires then
            tellAll(run, '%s is worn out and slows down. Go!', foe.kind.name)
            alert(run, 'Tired: attack! (%s)', foe.kind.name)
        end
    end

    local coming = foe.plan[1]
    local busy   = (foe.charge or foe.prayer) and not (run.tier.overlap and coming and coming[1] ~= 'charge' and coming[1] ~= 'prayer')
    if coming and coming[1] == 'form' then -- (it waits until he is done with everything else)
        busy = foe.charge or foe.prayer or foe.shell or foe.wardTill or foe.flurry
    end

    if coming and mob:getHPP() <= coming[2] and not busy and not (coming[1] == 'shell' and (foe.shell or foe.wardTill)) and not (coming[1] == 'ward' and foe.shell) and not (coming[1] == 'flurry' and foe.flurry) then
        table.remove(foe.plan, 1)
        D.start[coming[1]](run, foe)
        quietly(event, run, '%s at %d%%', coming[1], mob:getHPP())
    end
end

D.watchBoss, D.watchIce, D.wakeHelpers = watchBoss, watchIce, wakeHelpers -- (for the tests)

-----------------------------------
-- The tank
-----------------------------------
D.tankOf = function(members)
    for _, job in ipairs(D.tanks) do
        local found
        for _, member in ipairs(members) do
            if member:isAlive() and member:getMainJob() == job and (not found or (isHuman(member) and not isHuman(found))) then
                found = member
            end
        end

        if found then
            return found
        end
    end
end

local function holdTank(run)
    local members = present(run)
    local tank    = D.settings.grip > 0 and D.tankOf(members)
    if not tank then
        return
    end

    local fights = tank:isEngaged()

    for _, foe in ipairs(run.foes) do
        local mob = foe.mob
        if not foe.dead and mob:isSpawned() and mob:getHP() > 0 and tank:checkDistance(mob) <= 20 then
            local most = 0
            for _, member in ipairs(members) do
                if member:getID() ~= tank:getID() then
                    most = math.max(most, mob:getCE(member) + mob:getVE(member))
                end
            end

            local ce, ve = mob:getCE(tank), mob:getVE(tank)
            -- (an enemy that only just noticed somebody is hardly angry at anyone yet, but goes for them all the same: so at least 300)
            local want   = math.max(most + 300, math.floor(most * D.settings.grip))
            if mob:isEngaged() and ce + ve < want and (fights or ce + ve > 0) then -- (he has to be in the fight himself)
                if ce + ve <= 0 then
                    mob:updateEnmity(tank)
                    ve = mob:getVE(tank)
                end

                mob:setCE(tank, math.min(30000, want - ve)) -- 30000 is the most there is
                if want - ve > 30000 then
                    for _, member in ipairs(members) do
                        if member:getID() ~= tank:getID() and mob:getCE(member) + mob:getVE(member) > 0 then
                            mob:lowerEnmity(member, 20)
                        end
                    end
                end
            end
        end
    end
end

-----------------------------------
-- The run, step by step
-----------------------------------
local function setDoor(run, name, open)
    local door = GetNPCByID(run.place.doors[name], run.object)
    if door then
        door:setAnimation(open and xi.animation.OPEN_DOOR or xi.animation.CLOSE_DOOR)
    else
        print(string.format('[dungeons] %s: door %s is missing', run.place.name, name))
        return
    end

    if door:getStatus() == xi.status.DISAPPEAR then -- (hidden by the server: the game would show it shut for good)
        print(string.format('[dungeons] %s: door %s is hidden, players cannot see it open', run.place.name, name))
    end
end

-----------------------------------
-- The way to the next fight: a scout stands at the next turn, the chat says how far and which way, and he can take everybody there
-----------------------------------
local POINTS = { [0] = 'east', 'northeast', 'north', 'northwest', 'west', 'southwest', 'south', 'southeast' }
local function flat(a, b)
    return math.sqrt((a.x - b.x) ^ 2 + (a.z - b.z) ^ 2)
end

local function direction(from, to)
    return POINTS[math.floor(math.atan2(to.z - from.z, to.x - from.x) / (math.pi / 4) + 0.5) % 8]
end

local function spot(run, n)
    local at = (run.place.steps[run.at].way or {})[n]
    return at and { x = at[1], y = at[2], z = at[3] } or nil
end

local function fightIsOn(run)
    for _, foe in ipairs(run.foes) do
        if not foe.dead and foe.mob:isSpawned() and (foe.mob:isEngaged() or foe.mob:getHPP() < 100) then
            return true
        end
    end

    return false
end

local function dropCrystals(run, upTo)
    for n, light in pairs(run.lights) do
        if not upTo or n <= upTo then
            pcall(light.npc.setStatus, light.npc, xi.status.DISAPPEAR)
            run.lights[n] = nil
        end
    end
end

local function dropScout(run)
    if run.scout then
        pcall(run.scout.setStatus, run.scout, xi.status.DISAPPEAR)
        run.scout, run.scoutTo = nil, nil
    end
end

local function askNext(player, title)
    show(player, { title = title, options = { { 'Yes, all of us', function(p) D.next(p) end }, { 'We will walk', function() end } } })
end

local function signpost(run, name, packetName, look, at)
    local ok, npc = pcall(run.object.insertDynamicEntity, run.object, {
        objtype              = xi.objType.NPC,
        name                 = name,
        packetName           = packetName,
        look                 = look,
        x                    = at.x,
        y                    = at.y,
        z                    = at.z,
        rotation             = 192,
        widescan             = 1,
        releaseIdOnDisappear = true,
        onTrigger            = function(player)
            askNext(player, 'Go straight to the next fight?')
        end,
    })
    if ok and npc then
        return npc
    end

    print(string.format('[dungeons] no %s: %s', packetName, tostring(npc)))
end

-- The Scout stands at the next turn. He walks there in front of everybody; one who gets stuck is put there.
local SCOUT = '0x0100080300101120003000400050006000700000'
local function putScout(run, at)
    dropScout(run)
    run.scout = signpost(run, 'DeepScout', 'Scout', SCOUT, at)
    if run.scout then
        pcall(function()
            run.scout:initNpcAi()
            run.scout:setBaseSpeed(70)
        end)
    end
end

local function placeScout(run)
    local at = spot(run, run.wayAt)
    if not at then
        return -- (past the last turn he waits there until the fight begins)
    end

    if not run.scout then
        putScout(run, at)
        return
    end

    local far = flat(run.scout:getPos(), at)
    if far > 90 or not pcall(run.scout.pathTo, run.scout, at.x, at.y, at.z, xi.pathflag.SCRIPT) then
        putScout(run, at)
        return
    end

    run.scoutTo = { at = at, till = now() + 5 + far / 5 }
end

local function watchScout(run)
    local to = run.scoutTo
    if not to or not run.scout then
        return
    end

    if flat(run.scout:getPos(), to.at) < 3 then
        run.scoutTo = nil
    elseif now() >= to.till then
        print(string.format('[dungeons] run %d: the Scout did not get to turn %d by himself', run.id, run.wayAt))
        putScout(run, to.at)
    end
end

-- Crystals all along the way, one every 14 steps, in the game itself: everybody sees them, with or without add-ons. Their model is
-- the one of the Home Points, which every version of the game has.
D.crystal = '0x0000330000000000000000000000000000000000'
D.trail = function(run, from, goal)
    local points, marks = { from }, {}
    for n = 1, #(run.place.steps[run.at].way or {}) do
        points[#points + 1] = spot(run, n)
    end

    points[#points + 1] = goal
    local gone, nextAt = 0, 12
    for n = 2, #points do
        local a, b = points[n - 1], points[n]
        local long = flat(a, b)
        while nextAt <= gone + long do
            local part = (nextAt - gone) / math.max(0.1, long)
            marks[#marks + 1] = { x = a.x + (b.x - a.x) * part, y = a.y + (b.y - a.y) * part, z = a.z + (b.z - a.z) * part, d = nextAt }
            nextAt = nextAt + 14
        end

        gone = gone + long
    end

    while #marks > 0 and marks[#marks].d > gone - 14 do
        marks[#marks] = nil -- (not in the middle of the enemies)
    end

    return marks
end

local function placeCrystals(run, from, goal)
    dropCrystals(run)
    if not D.settings.crystals then
        return
    end

    for n, at in ipairs(D.trail(run, from, goal)) do
        local on = run.zone:findClosestNavPoint(at)
        if on and flat(on, at) < 4 then -- (else that spot is inside a wall)
            local npc = signpost(run, 'DeepCrystal', 'This way', D.crystal, on)
            if npc then
                run.lights[n] = { npc = npc, x = on.x, y = on.y, z = on.z }
            end
        end
    end
end

-- Squad mates who stay behind on the way (the game's own check for walls can stop them) are put beside the player again.
D.BEHIND = { far = 35, seconds = 6 }
D.gather = function(run, lead)
    local at = lead:getPos()
    if not lead:isAlive() or not run.zone:isNavigablePoint(at) then
        return
    end

    for _, member in ipairs(present(run)) do
        local id = member:getID()
        if not isHuman(member) and member:isAlive() and not member:isEngaged() and flat(member:getPos(), at) > D.BEHIND.far then
            run.behind[id] = run.behind[id] or now()
            if now() - run.behind[id] >= D.BEHIND.seconds then
                run.behind[id] = nil
                member:setPos(at.x, at.y, at.z, lead:getRotPos())
                print(string.format('[dungeons] run %d: %s was left behind and is put beside the player', run.id, member:getName()))
            end
        else
            run.behind[id] = nil
        end
    end
end

-- how far it still is, along the way
local function farToGo(run, me, goal)
    local far, at = 0, me
    for n = run.wayAt, #(run.place.steps[run.at].way or {}) do
        local turn = spot(run, n)
        far, at = far + flat(at, turn), turn
    end

    return far + flat(at, goal)
end

-- once a second while a fight waits for the squad
local function guide(run)
    if run.there then
        return
    end

    local lead = humansIn(run)[1]
    local foe  = run.foes[1]
    if not lead or not foe then
        return
    end

    local me, goal = lead:getPos(), foe.mob:getPos()
    if fightIsOn(run) or (flat(me, goal) < 22 and math.abs(me.y - goal.y) < 8) then
        run.there = true
        dropScout(run)
        dropCrystals(run)
        return
    end

    watchScout(run)
    quietly(D.gather, run, lead)
    for n, light in pairs(run.lights) do
        if flat(me, light) < 6 and math.abs(me.y - light.y) < 6 then
            dropCrystals(run, n)
            break
        end
    end

    local last = #(run.place.steps[run.at].way or {})
    for n = last, run.wayAt, -1 do
        if flat(me, spot(run, n)) < 9 then
            run.wayAt = n + 1
            placeScout(run)
            run.hintAt = 0
            break
        end
    end

    if now() >= run.hintAt then
        run.hintAt = now() + 15
        local to = spot(run, run.wayAt)
        if to then
            say(lead, next(run.lights) and 'Follow the Scout: %d steps %s. Crystals mark the way.' or 'Follow the Scout: %d steps %s.', math.floor(flat(me, to)), direction(me, to))
        else
            say(lead, '%s: %d steps %s.', foe.kind.name, math.floor(flat(me, goal)), direction(me, goal))
        end

        if not run.told then
            run.told = true
            say(lead, 'Lost? Click the Scout or a crystal, or type !dungeon next, and your squad is taken to the next fight.')
        end
    end

    -- half a minute without getting any closer: a hint, once for each fight. Never a menu here: one that opens by itself
    -- holds the player in place, also behind other windows.
    local far = farToGo(run, me, goal)
    if not run.far or far < run.far - 4 then
        run.far, run.closerAt = far, now()
    elseif now() - run.closerAt >= 30 and not run.asked and lead:isAlive() then
        run.asked = true
        say(lead, 'Lost? Type !dungeon next, or click the Scout or a crystal, and your squad is taken to the next fight.')
    end
end

-- everybody who stands goes to the last turn before the next fight
D.next = function(player)
    local run = D.runs[player:getInstance() and player:getInstance():getLocalVar(ID_VAR) or 0]
    if not run then
        say(player, 'You are not in a dungeon.')
        return
    elseif run.phase ~= 'fight' or fightIsOn(run) then
        say(player, 'Not in the middle of a fight.')
        return
    end

    -- the doors opened so far, once more: a player's game may have missed one
    for _, name in ipairs(run.place.openFromStart or {}) do
        setDoor(run, name, true)
    end

    for n = 1, run.at - 1 do
        if run.place.steps[n].opens then
            setDoor(run, run.place.steps[n].opens, true)
        end
    end

    local at, moved = spot(run, #(run.place.steps[run.at].way or {})), 0
    local foe = run.foes[1] and run.foes[1].mob:getPos()
    if at and foe and run.tookTo == run.at then -- (asked again for the same fight: something is in the way, so right up to it)
        local far = flat(at, foe)
        local part = far > 9 and (far - 9) / far or 0
        at = { x = at.x + (foe.x - at.x) * part, y = at.y + (foe.y - at.y) * part, z = at.z + (foe.z - at.z) * part }
    end

    run.tookTo = run.at
    for _, member in ipairs(at and present(run) or {}) do
        if member:isAlive() then
            member:setPos(at.x + (moved % 3 - 1) * 0.8, at.y, at.z + (math.floor(moved / 3) - 0.5) * 0.8, player:getRotPos())
            moved = moved + 1
        else
            say(player, '%s is down and stays here. Raise them first if you can.', member:getName())
        end
    end

    run.wayAt, run.hintAt = 99, 0
    dropScout(run)
    dropCrystals(run)
    print(string.format('[dungeons] run %d: %d taken to step %d', run.id, moved, run.at))
end

local function startStep(run)
    local step = run.place.steps[run.at]
    local again = run.wipedAt == run.at and run.there -- (they fell right there: no walk this time)
    run.foes, run.there, run.lying = {}, false, {}
    run.wayAt, run.hintAt = 1, now() + 3
    run.far, run.asked = nil, false
    for _, kind in ipairs(D.crowd(run, step)) do
        local tier = step.tier or 'pack'
        local level, health, damage = D.strength(run, kind, tier)
        local ease = step.ease or 1
        run.foes[#run.foes + 1] = makeFoe(run, kind, tier, kind, level, math.max(1, math.floor(health * ease)), math.floor(damage * ease))
    end

    quietly(startReport, run)
    tellAll(run, '(%d of %d) %s', run.at, #run.place.steps, step.goal)
    for _, kind in ipairs(step.mobs) do
        if kind.intro then -- (Mistglass makes banners of this and other lines here: keep their words, or change mist/rush.lua too)
            tellAll(run, 'Boss ahead: %s! %s', kind.name, kind.intro)
        end
    end

    alert(run, '%s', step.goal)
    dropScout(run)
    dropCrystals(run)
    if again then
        run.wayAt = 99
    else
        local lead = humansIn(run)[1]
        if lead then
            local from, first = lead:getPos(), spot(run, 1) or step.mobs[1]
            local far  = flat(from, first)
            local part = math.min(1, 4 / math.max(0.1, far))
            local near = { x = from.x + (first.x - from.x) * part, y = from.y, z = from.z + (first.z - from.z) * part }
            putScout(run, run.zone:findClosestNavPoint(near) or near)
            quietly(placeCrystals, run, from, step.mobs[1])
        end

        placeScout(run)
    end

    print(string.format('[dungeons] run %d: step %d of %d begins', run.id, run.at, #run.place.steps))
end

-- everybody on their feet, healed and without weakness
local function restore(run)
    local down = 0
    for _, member in ipairs(present(run)) do
        if member:isAlive() then
            member:delStatusEffect(xi.effect.WEAKNESS)
            if member:getHP() < member:getMaxHP() then
                member:setHP(member:getMaxHP())
            end

            if member:getMP() < member:getMaxMP() then
                member:setMP(member:getMaxMP())
            end
        else
            down = down + 1
            if not member:hasRaiseTractorMenu() then
                member:sendRaise(3)
            end
        end
    end

    return down
end

local function give(player, coins)
    coins = math.floor(coins * math.max(0, D.settings.payTimes) + 0.5)
    local total = player:getCharVar(COINS) + coins
    player:setCharVar(COINS, total)
    say(player, 'You get %d dungeon coin%s. You have %d now.', coins, coins == 1 and '' or 's', total)
end

local function rollRare(run, player)
    local rare = run.place.rare
    if not rare or math.random() * 100 >= run.tier.rare then
        return
    end

    local item = rare.items[math.random(1, #rare.items)]
    if player:hasItem(item) or player:getFreeSlotsCount() < 1 or not player:addItem(item) then
        say(player, 'A rare find, but you have no room for it or own it already. You get 20 coins for it.')
        give(player, 20)
        return
    end

    say(player, 'A RARE FIND! Look in your inventory.')
    alert(run, '%s found something rare!', player:getName())
end

local function finishStep(run)
    quietly(report, run, 'won')
    local step = run.place.steps[run.at]
    local last  = run.at == #run.place.steps
    local coins = (run.tier.pay[step.tier or 'pack'] or 0) + (last and run.tier.pay.finish or 0)
    if coins > 0 then
        for _, player in ipairs(humansIn(run)) do
            give(player, coins)
        end
    end

    if step.opens then
        setDoor(run, step.opens, true)
    end

    if step.after then
        tellAll(run, '%s', step.after)
    end

    run.foes = {}
    if run.at < #run.place.steps then
        for _, member in ipairs(present(run)) do
            if not member:isAlive() and not member:hasRaiseTractorMenu() then
                member:sendRaise(3) -- nobody is left behind
            end
        end

        run.at = run.at + 1
        startStep(run)
        return
    end

    local took = now() - run.startedAt
    run.phase, run.till = 'won', now() + D.homeSeconds
    run.result, run.endedAt = 'CLEARED', now()
    for _, player in ipairs(humansIn(run)) do
        local name   = clearsVar(run.key, run.tierNo)
        local before = player:getCharVar(name)
        player:setCharVar(name, before + 1)
        if before == 0 and D.tiers[run.tierNo + 1] then
            say(player, '%s is open for you now in %s!', D.tiers[run.tierNo + 1].name, run.place.name)
        end

        rollRare(run, player)
    end

    tellAll(run, 'Want to help tune this? !dungeon report saves your squad, its Gambits and every fight as a file to post.')
    tellAll(run, '%s is cleared in %d:%02d! You go home in %d seconds, or type !dungeon leave.', run.place.name, math.floor(took / 60), took % 60, D.homeSeconds)
    print(string.format('[dungeons] %s (%s) cleared: %d s, squad of %d, level %d, wiped %d times, wind-ups broken %d, missed %d', run.place.name, run.tier.name, took, run.count,
        run.level, run.wipes, run.note.broken or 0, run.note.missed or 0))
end

local function close(run, why)
    if run.phase == 'closed' then
        return
    end

    run.phase = 'closed'
    quietly(report, run, 'left')
    print(string.format('[dungeons] run %d: closed at step %d of %d', run.id, run.at, #run.place.steps))
    pcall(removeFoes, run)
    dropScout(run)
    dropCrystals(run)
    quietly(D.keepReport, run)
    D.runs[run.id] = nil
    if why then
        tellAll(run, '%s', why)
    end

    -- Where the player goes, the squad goes.
    local to
    for _, player in ipairs(humansIn(run)) do
        to = to or wayBack(player)
    end

    for _, member in ipairs(present(run)) do
        sendHome(run, member, not isHuman(member) and to or nil)
    end
end

local function tick(run)
    local t = now()
    if run.phase == 'arrive' then
        if #humansIn(run) > 0 then
            run.arrivedAt = run.arrivedAt or t
            if t - run.arrivedAt >= 5 then -- (the screen is black for a moment)
                run.phase, run.startedAt = 'fight', t
                run.till = t + run.place.minutes * 60
                tellAll(run, 'Welcome to %s (%s). %s', run.place.name, run.tier.name, run.place.intro)
                tellAll(run, 'If all of you fall, you get up at the start of that fight. You have %d minutes. !dungeon leave takes you out.', run.place.minutes)
                if run.tier.wipes then
                    tellAll(run, '%s: if everybody falls %d times, the run is over.', run.tier.name, run.tier.wipes)
                end

                startStep(run)
            end
        elseif t - run.madeAt > 90 then
            run.object:fail()
        end

        return
    end

    local humans = humansIn(run)
    if #humans == 0 then
        run.emptyAt = run.emptyAt or t
        if t - run.emptyAt > 180 then -- somebody whose game dropped has three minutes to come back
            run.object:fail()
        end

        return
    end

    run.emptyAt = nil
    local standing = 0
    for _, member in ipairs(present(run)) do
        run.humans[member:getID()] = isHuman(member) or nil
        keepExp(run, member)
        helpTank(run, member)
        if member:isAlive() then
            standing = standing + 1
        end
    end

    if run.phase == 'won' then
        local down = restore(run)
        if t >= run.till and (down == 0 or t >= run.till + 60) then
            run.object:complete()
        end
    elseif run.phase == 'wiped' then
        local down = restore(run)
        if t >= run.till and down == 0 then
            run.phase, run.till = 'fight', run.ends
            tellAll(run, 'Everyone is up. Try again!')
            startStep(run)
        end
    elseif run.phase == 'fight' then
        if t >= run.till then
            quietly(report, run, 'time ran out')
            run.result, run.endedAt = 'time ran out', t
            tellAll(run, 'Time is up.')
            run.phase, run.till = 'won', t + 5 -- (home without the prize: that is only given in finishStep)
            removeFoes(run)
            return
        end

        if fightIsOn(run) or run.rec and run.rec.since then
            quietly(lookAround, run)
        end

        if standing == 0 then
            quietly(report, run, 'LOST')
            if run.foes[1] and not run.foes[1].dead then
                speak(run, run.foes[1], 'win')
            end

            run.wipes, run.wipedAt = run.wipes + 1, run.at
            print(string.format('[dungeons] run %d: everybody fell at step %d', run.id, run.at))
            run.phase, run.ends, run.till = 'wiped', run.till, t + D.wipeRest
            removeFoes(run)
            if run.tier.wipes and run.wipes >= run.tier.wipes then
                run.result, run.endedAt = 'lost: everybody fell too often', t
                run.phase, run.till = 'won', t + 20 -- (up again, and home without the prize)
                tellAll(run, 'That was the last try in %s. Accept the Raise: you go home, and keep the coins you earned.', run.tier.name)
                tellAll(run, '!dungeon report saves what happened as a file to post. That helps to tune it.')
                return
            end

            tellAll(run, 'Your squad has fallen. Accept the Raise: this fight starts over. Do not go to your home point.')
            return
        end

        if fightIsOn(run) then
            holdTank(run)
        end

        if not run.there and not fightIsOn(run) then
            restore(run) -- on the way to a fight everybody is healed, and gets up without weakness
        else
            for _, player in ipairs(humansIn(run)) do
                if player:isAlive() then
                    run.lying[player:getID()] = nil
                elseif not run.lying[player:getID()] then
                    run.lying[player:getID()] = true
                    say(player, 'You are down. Stay here, do not go to your home point: you get up when your squad wins, or when the fight starts over.')
                end
            end
        end

        wakeHelpers(run)
        watchIce(run)
        local left = 0
        for _, foe in ipairs(run.foes) do
            if not foe.dead and foe.mob:isSpawned() and foe.mob:getHP() > 0 then
                if foe.till and t >= foe.till then
                    foe.dead = true
                    pcall(DespawnMob, foe.id, run.object)
                else
                    left = left + 1
                    if foe.tier == 'mini' or foe.tier == 'boss' or foe.kind.chief then
                        watchBoss(run, foe)
                    end
                end
            end
        end

        -- the boss is down: his helpers go with him
        local main = run.foes[1]
        if main and (main.tier == 'mini' or main.tier == 'boss') and (main.dead or main.mob:getHP() <= 0) then
            speak(run, main, 'fall')
            removeFoes(run)
            left = 0
        end

        if left == 0 then
            finishStep(run)
        else
            guide(run)
        end
    end
end

-----------------------------------
-- What the server asks of an instance
-----------------------------------
local function runOf(object)
    return object and D.runs[object:getLocalVar(ID_VAR)]
end

local nextRun = 0
D.script = function(place)
    local yes = function()
        return true
    end

    return
    {
        registryRequirements      = yes,
        entryRequirements         = yes,
        onInstanceCreated         = function() end,
        afterInstanceRegister     = function() end,
        onInstanceProgressUpdate  = function() end,
        onEventUpdate             = function() end,
        onEventFinish             = function() end,

        onInstanceCreatedCallback = function(player, object)
            local run = D.pending[player:getID()]
            D.pending[player:getID()] = nil
            if not object or not run then
                say(player, 'The dungeon could not be opened. Try again in a moment.')
                return
            end

            nextRun = nextRun + 1
            run.id, run.object, run.madeAt, run.phase = nextRun, object, now(), 'arrive'
            run.zone = GetZone(place.zone)
            object:setLocalVar(ID_VAR, run.id)
            D.runs[run.id] = run
            D.hookAreas()

            for name in pairs(place.doors) do
                setDoor(run, name, false)
            end

            for _, name in ipairs(place.openFromStart or {}) do
                setDoor(run, name, true)
            end

            local count, levels = 0, 0
            for _, member in ipairs(companyOf(player)) do
                local human = isHuman(member)
                if
                    member:isPC() and
                    member:getZoneID() == player:getZoneID() and
                    (not human or not D.whyNot(member))
                then
                    count, levels = count + 1, levels + member:getMainLvl()
                    local job = member:getMainJob()
                    run.healer = run.healer or job == xi.job.WHM or job == xi.job.RDM or job == xi.job.SCH
                    if human then
                        keepBack(member)
                    end

                    member:setInstance(object)
                    member:setPos(0, 0, 0, 0, place.zone) -- (the area puts everybody at its start)
                elseif human then
                    say(player, '%s stays behind: they must be in this city, level %d or higher and free to go.', member:getName(), D.settings.minLevel)
                end
            end

            run.count, run.level = math.max(1, count), count > 0 and levels / count or 75
        end,

        onInstanceTimeUpdate = function(object, elapsed)
            local run = runOf(object)
            if not run then
                return
            end

            local ok, err = pcall(tick, run)
            if not ok and now() >= (D.errorAt or 0) then
                D.errorAt = now() + 30
                print('[dungeons] ' .. tostring(err))
            end
        end,

        onInstanceFailure = function(object)
            local run = runOf(object)
            if run then
                close(run)
            end
        end,

        onInstanceComplete = function(object)
            local run = runOf(object)
            if run then
                close(run)
            end
        end,
    }
end

-----------------------------------
-- Going in and out
-----------------------------------
D.whyNot = function(player)
    if player:isDead() then
        return 'you are knocked out'
    elseif player:getMainLvl() < D.settings.minLevel then
        return string.format('you must be level %d or higher', D.settings.minLevel)
    elseif player:isInEvent() then
        return 'finish the conversation you are in first'
    elseif player:isEngaged() or player:hasEnmity() then
        return 'you are in a fight'
    elseif player:getBattlefield() or player:getInstance() then
        return 'finish the battle you are in first'
    elseif player:inMogHouse() or bit.band(player:getZone():getTypeMask(), xi.zoneType.CITY) == 0 then
        return 'start from a city, outside your Mog House'
    end
end

D.begin = function(player, key, tierNo)
    tierNo = D.tiers[tierNo] and tierNo or 1
    local place = D.places[key]
    local why   = not place and 'there is no such dungeon' or D.whyNot(player)
    local asked = D.pending[player:getID()]
    if not why and not D.isOpen(player, key, tierNo) then
        why = string.format('clear %s in %s first', place.name, D.tiers[tierNo - 1].name)
    end

    if not why and asked and now() - asked.askedAt < 20 then
        why = 'your dungeon is already being opened'
    end

    if why then
        say(player, 'Not now: %s.', why)
        return false
    end

    D.pending[player:getID()] = { key = key, place = place, askedAt = now(), at = 1, wipes = 0, foes = {}, kept = {}, tanks = {}, note = {},
        tierNo = tierNo, tier = D.tiers[tierNo], lights = {}, behind = {}, humans = {}, team = {}, order = {}, jobs = {}, story = {} }
    say(player, 'Off to %s (%s)...', place.name, D.tiers[tierNo].name)
    player:createInstance(place.zone, place.instance)
    return true
end

D.leave = function(player)
    local run = runOf(player:getInstance())
    if not run then
        say(player, 'You are not in a dungeon.')
    elseif player:isDead() then
        say(player, 'Accept a Raise first, or return to your home point.')
    elseif #humansIn(run) > 1 then
        sendHome(run, player)
    else
        run.object:fail() -- the last one out closes it, and the squad comes along
    end
end

-----------------------------------
-- The guide and the shop
-----------------------------------
local function nothing()
end

D.buy = function(player, offer)
    local coins = player:getCharVar(COINS)
    if coins < offer[3] then
        say(player, 'That takes %d coins. You have %d.', offer[3], coins)
    elseif player:hasItem(offer[2]) then
        say(player, 'You already have the %s.', offer[1])
    elseif player:getFreeSlotsCount() < 1 then
        say(player, 'You need one free inventory slot.')
    elseif not player:addItem(offer[2]) then
        say(player, 'The %s could not be given. No coins were used.', offer[1])
    else
        player:setCharVar(COINS, coins - offer[3])
        say(player, 'Here is your %s! You have %d coins left.', offer[1], coins - offer[3])
        return true
    end

    return false
end

-- a list in pages of four: each entry { what it says, what it does }
local pages
pages = function(player, title, list, page, none)
    page = page or 1
    local options = {}
    for n = (page - 1) * 4 + 1, math.min(#list, page * 4) do
        options[#options + 1] = list[n]
    end

    if page * 4 < #list then
        options[#options + 1] = { 'More', function(p) pages(p, title, list, page + 1, none) end }
    end

    options[#options + 1] = { none, nothing }
    show(player, { title = title, options = options })
end

local function offers(player, stock)
    local list = {}
    for _, offer in ipairs(stock) do
        list[#list + 1] = { string.format('%s: %d', offer[4] or offer[1], offer[3]), function(p)
            show(p, { title = string.format('%s for %d coins?', offer[1], offer[3]),
                options = { { 'Yes', function(buyer) D.buy(buyer, offer) end }, { 'No', nothing } } })
        end }
    end

    pages(player, string.format('You have %d coins', player:getCharVar(COINS)), list, 1, 'Nothing')
end

-- your own job's weapon comes first
D.mythicStock = function(player)
    local own, stock = player:getMainJob(), {}
    for _, weapon in ipairs(D.mythics) do
        local offer = { weapon[1], weapon[2], math.max(1, math.floor(D.settings.mythicPrice)), weapon[3] .. ' ' .. weapon[1] }
        if weapon[2] then
            table.insert(stock, xi.job[weapon[3]] == own and 1 or #stock + 1, offer)
        end
    end

    return stock
end

-- the groups whose expansion is on here, those with one title put together
D.popGroups = function()
    local groups, byTitle = {}, {}
    for _, group in ipairs(D.pops) do
        local on = xi.settings.main['ENABLE_' .. group.tag]
        local timed = xi.settings.main.LAND_KINGS_TIMED -- (kings that come by themselves have no ???)
        if (on == true or on == 1) and not (group.title == 'Land kings' and (timed == true or (tonumber(timed) or 0) ~= 0)) then
            local into = byTitle[group.title]
            if not into then
                into = { title = group.title, stock = {} }
                byTitle[group.title] = into
                groups[#groups + 1] = into
            end

            for _, pop in ipairs(group.stock) do
                into.stock[#into.stock + 1] = pop
            end
        end
    end

    return groups
end

-- Some servers hide the ??? of monsters they don't use, such as the Zeni ones, and may have cleared its place. What the
-- shop sells has to work, so those are put back: when the world starts, before anybody can have called one.
D.showSpots = function()
    local shown = 0
    for _, group in ipairs(D.popGroups()) do
        for _, pop in ipairs(group.stock) do
            local spot = pop[6]
            local zone = GetZone(spot[1])
            for _, npc in ipairs(zone and zone:queryEntitiesByName(spot[2]) or {}) do
                if npc:getStatus() == xi.status.DISAPPEAR then
                    npc:setPos(spot[3][1], spot[3][2], spot[3][3], spot[3][4])
                    npc:setStatus(xi.status.NORMAL)
                    shown = shown + 1
                end
            end
        end
    end

    if shown > 0 then
        print(string.format('[dungeons] %d hidden ??? put back for the pop items', shown))
    end
end

D.popPrice = function(pop)
    return math.max(1, math.floor(pop[2] * D.settings.popPrice + 0.5))
end

-- everything one monster takes, or nothing at all
D.buyPop = function(player, pop)
    local coins, price = player:getCharVar(COINS), D.popPrice(pop)
    if coins < price then
        say(player, 'That takes %d coins. You have %d.', price, coins)
        return false
    end

    for _, item in ipairs(pop[3]) do
        if item[3] and player:hasItem(item[1]) then
            say(player, 'You already have %s for %s, and can only hold one.', #pop[3] > 1 and 'part of the set' or 'the item', pop[1])
            return false
        end
    end

    if player:getFreeSlotsCount() < #pop[3] then
        say(player, 'You need %d free inventory slot%s.', #pop[3], #pop[3] == 1 and '' or 's')
        return false
    end

    for n, item in ipairs(pop[3]) do
        if not player:addItem(item[1], item[2]) then
            for back = 1, n - 1 do
                player:delItem(pop[3][back][1], pop[3][back][2])
            end

            say(player, 'The items could not be given. No coins were used.')
            return false
        end
    end

    player:setCharVar(COINS, coins - price)
    say(player, 'Here is what %s wants! You have %d coins left.', pop[1], coins - price)
    D.tellWhere(player, pop)
    return true
end

-----------------------------------
-- The way to a monster
-----------------------------------
local function spotsOf(pop)
    return D.spots[string.format('%d:%s', pop[6][1], pop[6][2])] or {}
end

local function areaOf(pop)
    return (string.gsub(string.gsub(pop[4], ' %(X .*$', ''), ', one of .*$', ''))
end

-- "Dragon's Aery, J-7", with every square for a ??? that moves
D.whereIs = function(pop)
    local squares, map = {}, nil
    for _, spot in ipairs(spotsOf(pop)) do
        if spot[1] then
            squares[#squares + 1] = spot[1]
            map = spot[2]
        end
    end

    if #squares == 0 then
        return pop[4] -- (a room no map shows: its place in numbers)
    end

    return string.format('%s, %s%s', areaOf(pop), table.concat(squares, #squares > 2 and ', ' or ' or '), map and ' on map ' .. map or '')
end

D.tellWhere = function(player, pop)
    say(player, 'Trade %s to the ??? in %s.%s', (#pop[3] > 1 or pop[3][1][2] > 1) and 'all of it at once' or 'it', D.whereIs(pop),
        #spotsOf(pop) > 1 and ' It moves between those places.' or '')
end

D.travelPrice = function(pop)
    local share = D.settings.travelPrice
    return share <= 0 and 0 or math.max(1, math.floor(D.popPrice(pop) * share + 0.5))
end

-- the monsters whose items the player carries, all of them
D.carried = function(player)
    local list = {}
    for _, group in ipairs(D.popGroups()) do
        for _, pop in ipairs(group.stock) do
            local all = true
            for _, item in ipairs(pop[3]) do
                all = all and player:hasItem(item[1], 0) and player:getItemCount(item[1]) >= item[2] -- (0: the inventory, to trade from)
            end

            if all then
                list[#list + 1] = pop
            end
        end
    end

    return list
end

-- Near the guide only: the shop also opens with a command, and that must not be a way out of anywhere.
D.guide = { x = -4, y = 3, z = -9 }
local function atGuide(player)
    return player:getZoneID() == xi.zone.RULUDE_GARDENS and flat(player:getPos(), D.guide) <= 15
end

local function landing(pop)
    local spot = spotsOf(pop)[1]
    return spot and spot[3], spot
end

-- why this player can't be taken there now; nil: they can
D.noTravel = function(player, pop)
    if not D.settings.travel or not landing(pop) then
        return 'I can\'t take you there'
    elseif not atGuide(player) then
        return 'talk to the Dungeon Guide in Ru\'Lude Gardens for that'
    elseif player:isDead() then
        return 'you are knocked out'
    elseif player:isEngaged() or player:hasEnmity() then
        return 'you are in a fight'
    elseif player:getInstance() or player:getBattlefield() or D.pending[player:getID()] then
        return 'you are on your way into a battle'
    elseif not player:hasVisitedZone(pop[6][1]) then
        return string.format('you have never been to %s. Find your own way there once, then I can take you', areaOf(pop))
    end
end

D.going    = {} -- by player id: on their way since
D.arriving = {} -- by player id: the monster they were taken to

-- off they go, with the warp's light; coins are taken as they leave, so nothing is lost if they don't
local function depart(player, pop, price)
    local id = player:getID()
    if now() - (D.going[id] or 0) < 10 then
        return false
    end

    D.going[id] = now()
    player:setFreezeFlag(true)
    player:injectActionPacket(id, 4, 261, 0, 0, 0, 0, 0)
    player:timer(2500, function(p)
        p:setFreezeFlag(false)
        p:timer(800, function(q)
            D.going[id] = nil
            local why = D.noTravel(q, pop)
            local coins = q:getCharVar(COINS)
            if why or coins < price then
                say(q, 'You stay here: %s.', why or 'you don\'t have the coins any more')
                return
            end

            if price > 0 then
                q:setCharVar(COINS, coins - price)
            end

            local at = landing(pop)
            D.arriving[id] = pop
            q:setPos(at[1], at[2], at[3], at[4], pop[6][1])
        end)
    end)
    return true
end

-- the other players of the party who stand here too may come along, for free
local function askParty(player, pop)
    for _, member in ipairs(companyOf(player)) do
        if member:getID() ~= player:getID() and isHuman(member) and atGuide(member) then
            local why = D.noTravel(member, pop)
            if why then
                say(member, '%s goes to %s. You can\'t come along: %s.', player:getName(), areaOf(pop), why)
            else
                local asked = now()
                show(member, { title = string.format('Go with %s to %s?', player:getName(), areaOf(pop)), options =
                {
                    { 'Yes', function(p)
                        if now() - asked > 60 then
                            say(p, 'That was too long ago.')
                            return
                        end

                        local no = D.noTravel(p, pop)
                        if no then
                            say(p, 'You can\'t go there: %s.', no)
                        else
                            depart(p, pop, 0)
                        end
                    end },
                    { 'No', nothing },
                } })
            end
        end
    end
end

D.travel = function(player, pop)
    local why, price = D.noTravel(player, pop), D.travelPrice(pop)
    local has = false
    for _, mine in ipairs(D.carried(player)) do
        has = has or mine == pop
    end

    if not why and not has then
        why = string.format('you don\'t carry what %s wants', pop[1])
    end

    if not why and player:getCharVar(COINS) < price then
        why = string.format('that takes %d coins, and you have %d', price, player:getCharVar(COINS))
    end

    if why then
        say(player, 'Not now: %s.', why)
        return false
    end

    if not depart(player, pop, price) then
        return false
    end

    askParty(player, pop)
    return true
end

-- where the ??? is from where they stand
D.arrived = function(player)
    local pop = D.arriving[player:getID()]
    if not pop then
        return
    end

    D.arriving[player:getID()] = nil
    if player:getZoneID() ~= pop[6][1] then
        return
    end

    local at, spot = landing(pop)
    if #spotsOf(pop) > 1 then
        say(player, '%s: the ??? moves. Look in %s.', pop[1], D.whereIs(pop))
    else
        local to  = pop[6][3]
        local dx, dy = to[1] - at[1], to[3] - at[3]
        local way = ({ 'east', 'north-east', 'north', 'north-west', 'west', 'south-west', 'south', 'south-east' })[math.floor(math.atan2(dy, dx) / (math.pi / 4) + 0.5) % 8 + 1]
        say(player, 'The ??? for %s is about %d yalms %s of here%s.', pop[1], math.floor(math.sqrt(dx * dx + dy * dy) + 0.5), way, spot[1] and ', at ' .. spot[1] or '')
    end

    if spot[4] then
        say(player, 'Careful: monsters may be close by.')
    end
end

local function askTravel(player, pop)
    local price = D.travelPrice(pop)
    show(player, { title = string.format('Go to %s?', pop[1]), options =
    {
        { price > 0 and string.format('Take me there: %d coin%s', price, price == 1 and '' or 's') or 'Take me there', function(p) D.travel(p, pop) end },
        { 'Where is it?', function(p) D.tellWhere(p, pop) end },
        { 'Not now', nothing },
    } })
end

D.travelList = function(player)
    local list = {}
    for _, pop in ipairs(D.carried(player)) do
        list[#list + 1] = { string.format('%s: %d', pop[1], D.travelPrice(pop)), function(p)
            local why = D.noTravel(p, pop)
            if why then
                D.tellWhere(p, pop)
                say(p, 'I can\'t take you: %s.', why)
            else
                askTravel(p, pop)
            end
        end }
    end

    if #list == 0 then
        say(player, 'Buy or bring what a monster wants first, all of it, in your inventory. Then I can take you to its ???.')
        return
    end

    pages(player, string.format('You have %d coins', player:getCharVar(COINS)), list, 1, 'Not now')
end

-- !dungeon where: the same in words, from anywhere
D.where = function(player)
    local list = D.carried(player)
    for n = 1, math.min(#list, 8) do
        say(player, '%s: %s.', list[n][1], D.whereIs(list[n]))
    end

    if #list == 0 then
        say(player, 'You carry nothing a monster of the coin shop wants.')
    elseif #list > 8 then
        say(player, 'And %d more.', #list - 8)
    end
end

-- how many it takes: { behind its price in the list, said when you pick it }. An estimate from the server's own numbers
D.crews =
{
    hard  = { ' (hard)', 'With 6 it should be hard, so bring a good squad.' },
    mages = { ' (mages)', '6 should be enough, but bring mages: weapons barely hurt it.' },
    more  = { ' (over 6)', 'Bring more than 6: it is probably too much for one party.' },
    fine  = { '', '6 should be enough.' },
}
local function crewOf(pop) return D.crews[pop[8] or 'fine'] or D.crews.fine end

local popList
popList = function(player, group)
    local list = {}
    for _, pop in ipairs(group.stock) do
        list[#list + 1] = { string.format('%s: %d%s', pop[1], D.popPrice(pop), crewOf(pop)[1]), function(p)
            say(p, '%s, in %s. Gear: %s.', pop[1], D.whereIs(pop), pop[5])
            say(p, 'Our guess: %s', crewOf(pop)[2])
            show(p, { title = string.format('%s for %d coins?', pop[1], D.popPrice(pop)),
                options = { { 'Yes', function(buyer)
                    if D.buyPop(buyer, pop) and not D.noTravel(buyer, pop) then
                        askTravel(buyer, pop)
                    end
                end }, { 'No', function(q) popList(q, group) end } } })
        end }
    end

    pages(player, string.format('You have %d coins', player:getCharVar(COINS)), list, 1, 'Nothing')
end

D.shop = function(player)
    local list = {}
    for _, group in ipairs(D.popGroups()) do
        list[#list + 1] = { group.title, function(p) popList(p, group) end }
    end

    if D.settings.mythics then
        table.insert(list, 1, { 'Mythic weapons', function(p) offers(p, D.mythicStock(p)) end })
    end

    if #list == 0 then
        say(player, 'The shop is empty on this server.')
        return
    end

    pages(player, string.format('You have %d coins', player:getCharVar(COINS)), list, 1, 'Nothing')
end

D.howHard = function(player, key)
    local options = {}
    for n, tier in ipairs(D.tiers) do
        local open = D.isOpen(player, key, n)
        options[n] = { open and tier.name or string.format('%s (clear %s first)', tier.name, D.tiers[n - 1].name), function(p) D.begin(p, key, n) end }
    end

    options[#options + 1] = { 'Back', function(p) D.list(p) end }
    show(player, { title = D.places[key].name, options = options })
end

D.list = function(player)
    local keys, list = {}, {}
    for key in pairs(D.places) do
        keys[#keys + 1] = key
    end

    table.sort(keys, function(a, b) return (D.places[a].order or 99) < (D.places[b].order or 99) end)
    for _, key in ipairs(keys) do
        list[#list + 1] = { D.places[key].name, function(p) D.howHard(p, key) end }
    end

    pages(player, 'Which dungeon?', list, 1, 'Not now')
end

D.menu = function(player)
    if runOf(player:getInstance()) then
        show(player, { title = 'What now?', options = { { 'Next fight', function(p) D.next(p) end }, { 'Stay', nothing }, { 'Leave', D.leave } } })
        return
    end

    local options =
    {
        { 'Enter a dungeon', function(p) D.list(p) end },
        { 'Spend coins', function(p) D.shop(p) end },
        D.settings.travel and { 'Travel to a monster', function(p) D.travelList(p) end } or nil,
    }
    options[#options + 1] = { 'Not now', nothing }
    show(player, { title = 'Dungeons', options = options })
end

xi.module.registerCommand('dungeon', {
    cmdprops  = { permission = 0, parameters = 's' },
    onTrigger = function(player, word)
        local act = ({ leave = D.leave, next = D.next, shop = D.shop, where = D.where, report = D.saveReport, coins = function(p) say(p, 'You have %d dungeon coins.', p:getCharVar(COINS)) end })[string.lower(tostring(word or ''))]
        local ok, err = pcall(act or D.menu, player)
        if not ok then
            print('[dungeons] command failed: ' .. tostring(err))
            say(player, 'That did not work (see the server log).')
        end
    end,
})

-----------------------------------
-- Hooks
-----------------------------------
-- What an instance does, for its file in scripts/zones/<Area>/instances (the server wants one for each).
D.scripts = {}
D.scriptOf = function(name)
    if not D.scripts[name] then
        for _, place in pairs(D.places) do
            if place.instance == name then
                D.scripts[name] = D.script(place)
            end
        end
    end

    return D.scripts[name]
end

-- Since Forever v0.5.10 the server leaves many areas out until somebody goes in, so this is asked again until each is there.
local ready = {}
D.hookAreas = function()
    for key, place in pairs(D.places) do
        local area = not ready[key] and xi.zones[place.script]
        if area and area.Zone then
            ready[key] = true
            -- Somebody who logs in after their copy is gone: the area itself would send them to its own entrance.
            local zoneIn = area.Zone and area.Zone.onInstanceZoneIn
            if zoneIn then
                area.Zone.onInstanceZoneIn = function(player, object)
                    if player:getInstance() == nil and isHuman(player) and player:getCharVar(BACK.ZONE) ~= 0 then
                        sendHome(nil, player)
                        return
                    end

                    if runOf(object) then -- ours: only to the start (some areas play their own scene here)
                        local pos, at = player:getPos(), object:getEntryPos()
                        if pos.x == 0 and pos.y == 0 and pos.z == 0 then
                            player:setPos(at.x, at.y, at.z, at.rot)
                        end

                        return
                    end

                    return zoneIn(player, object)
                end
            end

            -- A shut door says so. Without this the game opens any door that is clicked.
            area.npcs = area.npcs or {}
            for name in pairs(place.doors) do
                area.npcs[name] = area.npcs[name] or {}
                local before = area.npcs[name].onTrigger
                area.npcs[name].onTrigger = function(player, npc)
                    if not runOf(player:getInstance()) then
                        return before and before(player, npc) or -1
                    end

                    say(player, 'It won\'t open yet. Finish the fight before it first.')
                    return 0
                end
            end
            print(string.format('[dungeons] %s: doors and way home are ready', place.name))
        end
    end
end

m:addOverride('xi.server.onServerStart', function()
    super()
    D.hookAreas()
    local ok, err = pcall(D.showSpots)
    if not ok then
        print('[dungeons] the ??? could not be checked: ' .. tostring(err))
    end
end)

m:addOverride('xi.server.onTimeServerTick', function()
    super()
    D.hookAreas()
end)

m:addOverride('xi.zones.RuLude_Gardens.Zone.onInitialize', function(zone)
    super(zone)

    local ok, err = pcall(function()
        local at = zone:findClosestNavPoint({ x = -4, y = 3, z = -9 }) or { x = -4, y = 3, z = -9 }
        D.guide = at
        zone:insertDynamicEntity({
            objtype    = xi.objType.NPC,
            name       = 'DungeonGuide',
            packetName = 'Dungeon Guide',
            look       = '0x0100080300101120003000400050006000700000',
            x          = at.x,
            y          = at.y,
            z          = at.z,
            rotation   = 192,
            widescan   = 1,
            onTrigger  = function(player, npc)
                D.menu(player)
            end,
        })
    end)
    if not ok then
        print('[dungeons] the Dungeon Guide could not be placed: ' .. tostring(err))
    end
end)

m:addOverride('xi.player.onGameIn', function(player, firstLogin, zoning)
    D.hookAreas()
    super(player, firstLogin, zoning)

    if D.arriving[player:getID()] then
        player:timer(4000, function(p) D.arrived(p) end) -- (once they can read it)
    end

    if not isHuman(player) or player:getCharVar(BACK.ZONE) == 0 then
        return
    end

    if not placeOfZone(player:getZoneID()) then
        if D.pending[player:getID()] == nil and not runOf(player:getInstance()) then
            clearBack(player) -- went home another way
        end
    elseif not runOf(player:getInstance()) then
        player:timer(5000, function(p) -- left inside by a restart
            if placeOfZone(p:getZoneID()) and not runOf(p:getInstance()) then
                sendHome(nil, p)
            end
        end)
    end
end)

return m
