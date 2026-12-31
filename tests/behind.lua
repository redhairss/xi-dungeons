-- luajit tests/behind.lua SERVER : squad mates left behind come back, nobody else is moved, and no menu opens by itself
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
local t = 1000; GetSystemTime = function() return t end; os.time = function() return t end
local function who(id, x, human, up, fighting) local p = { x = x, y = 0, z = 0 }; return setmetatable({ getID = function() return id end, getName = function() return 'M' .. id end, getPos = function() return p end, isAlive = function() return up end, isEngaged = function() return fighting end, getRotPos = function() return 0 end, setPos = function(_, a) p.x = a; p.moved = true end, isBot = function() return not human end, moved = function() return p.moved end }, { __index = function() return function() return false end end }) end
local src = io.open('mod/files/dungeons/lua/dungeons.lua'):read('*a')
local body = src:match("(D%.BEHIND = .-\nend\n)\n%-%- how far")
local all; local E = setmetatable({ D = {}, now = function() return t end, present = function() return all end, isHuman = function(m) return not m:isBot() end, flat = function(a, b) return math.abs(a.x - b.x) end, print = function() end }, { __index = _G })
setfenv(assert(loadstring(body)), E)()
local run = { id = 1, behind = {}, zone = { isNavigablePoint = function() return true end } }
local lead, near, far, dead, busy, friend = who(1, 0, true, true), who(2, 20, false, true), who(3, 80, false, true), who(4, 80, false, false), who(5, 80, false, true, true), who(6, 80, true, true)
all = { lead, near, far, dead, busy, friend }
for s = 1, 6 do E.D.gather(run, lead); assert(not far:moved(), 'too soon'); t = t + 1 end
E.D.gather(run, lead); assert(far:moved()); for _, m in ipairs({ lead, near, dead, busy, friend }) do assert(not m:moved(), m:getName()) end
assert(not src:match("askNext%(lead"), 'a menu that opens by itself')
print('behind OK')
