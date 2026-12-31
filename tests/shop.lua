-- luajit tests/shop.lua SERVER : the menus and prices without a server. Every page is walked, every item bought once.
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
local vars, items, menu, said = {}, {}, nil, {}
local P = setmetatable({ getCharVar = function(_, k) return vars[k] or 0 end, setCharVar = function(_, k, v) vars[k] = v end, getMainJob = function() return 7 end, getName = function() return 'P' end,
    hasItem = function(_, i) return items[i] or false end, addItem = function(_, i) i = type(i) == 'table' and i.id or i; items[i] = true; return true end, getFreeSlotsCount = function() return 9 end, getInstance = function() end, getID = function() return 1 end, getObjType = function() return 1 end, isPC = function() return true end,
    printToPlayer = function(_, s) said[#said + 1] = s end, customMenu = function(_, m) menu = m end, timer = function(p, _, f) f(p) end }, { __index = function() return function() return 0 end end })
local function walk(open, visit) -- every page of a list
    open(); local n, pagesSeen = 0, 0
    while true do
        pagesSeen = pagesSeen + 1; assert(#menu.options <= 6, 'too many lines'); local more, len = nil, #menu.title
        for _, o in ipairs(menu.options) do len = len + #o[1]; if o[1] == 'More' then more = o[2] end end
        assert(len < 150, 'too long: ' .. len)
        for _, o in ipairs(menu.options) do if o[1] ~= 'More' and o[1] ~= 'Nothing' and o[1] ~= 'Not now' then n = n + 1; visit(o) end end
        if not more then return n, pagesSeen end; more(P)
    end
end
print('dungeons', walk(function() D.list(P) end, function(o) print('  ' .. o[1]) end))
vars['[Dungeons]Coins'] = 999; local first
local C = '[Dungeons]Coins'
P = P; local free = 9; local fail
getmetatable(P); rawset(P, 'getFreeSlotsCount', function() return free end); rawset(P, 'delItem', function(_, i) items[i] = nil; return true end)
rawset(P, 'addItem', function(_, i, q) i = type(i) == 'table' and i.id or i; if i == fail then return false end; items[i] = (items[i] or 0) + (q or 1); return true end)
local function yes() for _, o in ipairs(menu.options) do if o[1] == 'Yes' then return o[2](P) end end error('no Yes') end
local function open(title) return function() D.shop(P); while true do local more; for _, o in ipairs(menu.options) do if o[1] == title then return o[2](P) end; if o[1] == 'More' then more = o[2] end end; assert(more, 'not in the shop: ' .. title); more(P) end end end
local function count() local n = 0; for _, q in pairs(items) do n = n + q end return n end
local first
walk(open('Mythic weapons'), function(o) first = first or o[1]; local price = tonumber(o[1]:match(': (%d+)$')); vars[C] = price - 1; o[2](P); yes(); assert(vars[C] == price - 1); vars[C] = price + 3; o[2](P); yes(); assert(vars[C] == 3) end)
assert(first:find('^PLD Burtgang') and count() == 20, 'mythics')
local total, marks = 0, {}
for _, g in ipairs(D.popGroups()) do
    local at = 0
    local n = walk(open(g.title), function(o)
        at = at + 1; local pop, price = g.stock[at], tonumber(o[1]:match(': (%d+)')); marks[pop[8] or 'fine'] = (marks[pop[8] or 'fine'] or 0) + 1; assert(o[1]:find(D.crews[pop[8] or 'fine'][1], 1, true)); items = {}; assert(#o[1] <= 40, o[1]); assert(o[1]:find(pop[1], 1, true))
        local want = 0; for _, i in ipairs(pop[3]) do assert(type(i[1]) == 'number' and i[1] > 0, pop[1]); want = want + i[2] end
        said = {}; vars[C] = price - 1; o[2](P); assert(said[1]:find('Gear: ', 1, true) and #said[1] < 230 and said[2]:find('Our guess: ', 1, true) and said[2]:find(D.crews[pop[8] or 'fine'][2], 1, true), #said[1] .. said[1]); yes(); assert(vars[C] == price - 1 and count() == 0, 'no coins')
        vars[C] = price + 3; free = #pop[3] - 1; o[2](P); yes(); assert(vars[C] == price + 3 and count() == 0, 'no room'); free = 9
        fail = pop[3][#pop[3]][1]; o[2](P); yes(); fail = nil; assert(vars[C] == price + 3 and count() == 0, 'half a set')
        o[2](P); yes(); assert(vars[C] == 3 and count() == want, 'bought ' .. pop[1])
        if pop[3][1][3] then vars[C] = 999; o[2](P); yes(); assert(vars[C] == 999 and count() == want, 'a second rare one') end
    end)
    assert(n == #g.stock); total = total + n; print(string.format('%-18s %d', g.title, n))
end
print('hard ' .. marks.hard, 'mages ' .. marks.mages, 'over 6 ' .. marks.more, 'fine ' .. marks.fine); assert(marks.more == 2 and marks.mages == 3 and marks.hard == 15)
xi.settings.main.ENABLE_TOAU = 0; xi.settings.main.ENABLE_COP = 0; for _, g in ipairs(D.popGroups()) do assert(g.title == 'Land kings' or g.title == 'Sky' or g.title == 'Old world NMs', g.title) end
D.settings.mythics = false; D.settings.popPrice = 0.5; D.shop(P); assert(menu.options[1][1] == 'Land kings' and D.popPrice(D.pops[1].stock[1]) == 38)
xi.settings.main.LAND_KINGS_TIMED = 1; for _, g in ipairs(D.popGroups()) do assert(g.title ~= 'Land kings', 'timed kings') end; xi.settings.main.LAND_KINGS_TIMED = 0; assert(D.popGroups()[1].title == 'Land kings')
do -- hidden ??? are put back, the others left alone
    local moved, st = 0, {}; xi.status = { NORMAL = 0, DISAPPEAR = 2 }
    GetZone = function(z) return { queryEntitiesByName = function(_, n) local k = z .. n; st[k] = st[k] or (n == 'qm_fafnir' and 0 or 2); return { { getStatus = function() return st[k] end, setStatus = function(_, v) st[k] = v end, setPos = function(_, x, y, w) moved = moved + 1; assert(math.abs(x) + math.abs(w) > 1) end } } end } end
    D.showSpots(); assert(moved > 15 and st['154qm_fafnir'] == 0); for _, v in pairs(st) do assert(v == 0) end
end
xi.settings.main.ENABLE_ROTZ = 0; D.shop(P)
print('shop OK', total)
