-- luajit tests/tiers.lua SERVER : the three difficulties, bosses' plans, the crystals' spots and the menus, without a server.
local S = arg[1]
xi = { module = { registerCommand = function() end }, zones = {} }
for _, f in ipairs({ 'item', 'mod.codegen', 'effect.codegen', 'zone.codegen', 'job' }) do local h = io.open(S .. '/scripts/enum/' .. f .. '.lua'); if h then h:close(); dofile(S .. '/scripts/enum/' .. f .. '.lua') end end
xi.job = xi.job or {}; for i, j in ipairs({ 'WAR','MNK','WHM','BLM','RDM','THF','PLD','DRK','BST','BRD','RNG','SAM','NIN','DRG','SMN','BLU','COR','PUP','DNC','SCH','GEO','RUN' }) do xi.job[j] = i end
setmetatable(xi, { __index = function(t, k) local v = setmetatable({}, { __index = function() return 0 end }); rawset(t, k, v); return v end })
package.preload['modules/module_utils'] = function() return true end
Module = { new = function() return { addOverride = function() end } end }
local old = require; require = function(n) local ok, r = pcall(old, n); return ok and r or {} end
xi.pankration = {}; xi.msg = { channel = { SYSTEM_3 = 121, NS_LINKSHELL = 27 } }; xi.dungeons = {}; GetSystemTime = os.time
xi.settings = { main = { ENABLE_ROTZ = 1, ENABLE_COP = 1, ENABLE_TOAU = 1, ENABLE_WOTG = 0 } }
local real = dofile; dofile = function(f) return real((f:gsub('^modules/dungeons/', 'mod/files/dungeons/'))) end
dofile('mod/files/dungeons/lua/dungeons.lua'); for _, k in ipairs({ 'deepvein', 'fangpit', 'emberforge', 'drownedreef', 'clockwork', 'rimehollow', 'whispermaze', 'menagerie' }) do dofile('mod/files/dungeons/lua/dungeons_' .. k .. '.lua') end
local D = xi.dungeons

local tiers = D.tiers
assert(#tiers == 3 and tiers[1].name == 'Normal' and tiers[2].name == 'Heroic' and tiers[3].name == 'Mythic')
for n, want in ipairs({ 15, 30, 50 }) do local p = tiers[n].pay; assert(p.mini * 2 + p.boss + p.finish == want, 'pays ' .. want) end
assert(D.settings.mythicPrice == 1500)
local bosses, marks = 0, 0
for key, place in pairs(D.places) do
    for at, step in ipairs(place.steps) do
        for _, kind in ipairs(step.mobs) do if kind.tricks then
            bosses = bosses + 1
            for n, tier in ipairs(tiers) do
                local plan, t, was = D.planOf(tier, kind), {}, 101
                for k, one in ipairs(plan) do t[k] = one[1] .. one[2]; assert(one[2] <= was and one[2] >= 8 and one[2] <= 95, kind.name); was = one[2]; assert(D.start[one[1]], one[1]) end
                assert(#plan == #kind.tricks + n - 1); print(string.format('%-24s %-7s %s', kind.name, tier.name, table.concat(t, ' ')))
            end
            assert(#kind.tricks == #D.planOf(tiers[1], kind) and kind.tricks[1][2] == D.planOf(tiers[1], kind)[1][2], 'the dungeon itself must not change')
        end end
        -- crystals: from the fight before, 14 apart, none next to the enemies
        local before = place.steps[at - 1]; local first = step.way[1]
        local from = before and before.mobs[1] or { x = first[1] + 5, y = first[2], z = first[3] }
        local m = D.trail({ place = place, at = at }, from, step.mobs[1]); marks = marks + #m
        assert(#m <= 30, key .. at .. ': ' .. #m)
        for n = 2, #m do assert(math.abs(m[n].d - m[n - 1].d - 14) < 0.01) end
        local run = { at = at, tier = tiers[3], zone = { findClosestNavPoint = function(_, p) return p end } }
        local c = D.crowd(run, step); assert(#c == #step.mobs + (step.tier and 0 or 2)); assert(c[#c].name and c[#c].from and c[#c].x)
        if not step.tier then assert(#c[1].chief == 2 and c[1].name:find('Chief') and c[1].from == step.mobs[1].from and c[1].x == step.mobs[1].x and not step.mobs[1].chief and #c[1].name <= 23, c[1].name); print(c[1].name, c[1].chief[1][1], c[1].chief[2][1]) end
        run.tier = tiers[1]; for _, k in ipairs(D.crowd(run, step)) do assert(not k.chief, 'Normal stays as it is') end
    end
end
-- a boss's own numbers count on Mythic only
local own = 0
for key, place in pairs(D.places) do for _, step in ipairs(place.steps) do for _, kind in ipairs(step.mobs) do if kind.mythic then
    own = own + 1; local plain = {}; for k, v in pairs(kind) do plain[k] = v end; plain.mythic = nil
    for n, tier in ipairs(tiers) do
        local run = { count = 6, level = 75, healer = true, tier = tier }; local _, h, d = D.strength(run, kind, 'boss'); local _, h2, d2 = D.strength(run, plain, 'boss')
        local a, b = n == 3 and kind.mythic[1] or 1, n == 3 and kind.mythic[2] or 1; assert(math.abs(h - h2 * a) <= 1 and math.abs(d - d2 * b) <= 1, kind.name .. ' ' .. tier.name)
        if n == 3 then print(kind.name, 'Mythic', h, d) end
    end
end end end end
assert(own == 2)
assert(bosses == 24); print('bosses', bosses, 'crystals in all', marks)
-- the menus: what is locked, what opens
local vars, menu, said, began = {}, nil, {}, nil
local P = setmetatable({ getCharVar = function(_, k) return vars[k] or 0 end, printToPlayer = function(_, x) said[#said + 1] = x end, customMenu = function(_, x) menu = x end, timer = function(p, _, f) f(p) end, getID = function() return 1 end, getMainLvl = function() return 75 end }, { __index = function() return function() return false end end })
D.howHard(P, 'fangpit'); assert(menu.options[1][1] == 'Normal' and menu.options[2][1] == 'Heroic (clear Normal first)' and menu.options[3][1] == 'Mythic (clear Heroic first)')
vars['[Dungeons]Clears_fangpit'] = 1; D.howHard(P, 'fangpit'); assert(menu.options[2][1] == 'Heroic' and menu.options[3][1]:find('first')); local len = #menu.title; for _, o in ipairs(menu.options) do len = len + #o[1] end; assert(len < 150)
vars['[Dungeons]Clears_fangpit_2'] = 1; assert(D.isOpen(P, 'fangpit', 3) and not D.isOpen(P, 'clockwork', 2)); D.settings.allTiers = true; assert(D.isOpen(P, 'clockwork', 3))
print('tiers OK')
