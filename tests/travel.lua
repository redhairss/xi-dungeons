-- luajit tests/travel.lua SERVER : the way to the monsters, without a server: every ??? has its place, words and price, and every reason not to go.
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
dofile('mod/files/dungeons/lua/dungeons.lua'); for _, k in ipairs({ 'deepvein', 'fangpit', 'emberforge', 'drownedreef', 'clockwork' }) do dofile('mod/files/dungeons/lua/dungeons_' .. k .. '.lua') end
local D = xi.dungeons

local C = '[Dungeons]Coins'; D.guide = { x = -4, y = 3, z = -9 }; xi.settings.main.ENABLE_WOTG = 1
local TIME = 1000; GetSystemTime = function() return TIME end
-- (now() reads GetSystemTime each time)
local function person(id, name)
    local p = { id = id, vars = {}, items = {}, bag = {}, said = {}, zone = xi.zone.RULUDE_GARDENS, pos = { x = -4, y = 3, z = -7 }, visited = true, moved = 0, frozen = false, party = {} }
    local f = { getID = function() return id end, getName = function() return name end, isPC = function() return true end, getCharVar = function(_, k) return p.vars[k] or 0 end, setCharVar = function(_, k, v) assert(v >= 0); p.vars[k] = v end,
        hasItem = function(_, i, where) return (p.items[i] or 0) > 0 and (where ~= 0 or not p.bag[i]) end, getItemCount = function(_, i) return p.items[i] or 0 end, addItem = function(_, i, q) p.items[i] = (p.items[i] or 0) + (q or 1); return true end, delItem = function() end,
        getFreeSlotsCount = function() return 9 end, getInstance = function() return p.inside end, getBattlefield = function() end, isDead = function() return p.dead or false end, isEngaged = function() return p.fights or false end, hasEnmity = function() return false end,
        getZoneID = function() return p.zone end, getPos = function() return p.pos end, hasVisitedZone = function(_, z) assert(type(z) == 'number'); return p.visited end, getMainJob = function() return 7 end,
        setPos = function(_, x, y, z, r, zone) p.moved = p.moved + 1; p.pos = { x = x, y = y, z = z }; p.zone = zone; assert(r >= 0 and r < 256) end, setFreezeFlag = function(_, v) p.frozen = v end, injectActionPacket = function(_, who) assert(who == id) end,
        printToPlayer = function(_, s) assert(#s < 230, #s .. ' ' .. s); p.said[#p.said + 1] = s end, customMenu = function(_, m) local n = #m.title; for _, o in ipairs(m.options) do n = n + #o[1]; assert(#o[1] <= 45, o[1]) end; assert(#m.options <= 6 and n < 180, n); p.menu = m end,
        getPartyWithTrusts = function() return p.party end, getAlliance = function() return {} end, timer = function(q, ms, fn) p.waits = p.waits or {}; table.insert(p.waits, { ms, fn }) end }
    return setmetatable(p, { __index = f })
end
local function run(p) while p.waits and #p.waits > 0 do local w = table.remove(p.waits, 1); w[2](p) end end
local function pick(p, start) for _, o in ipairs(p.menu.options) do if o[1]:find(start, 1, true) == 1 then p.menu = nil; o[2](p); return run(p) end end error('no ' .. start .. ' in ' .. p.menu.title) end
local function heard(p, t) return table.concat(p.said, '\n'):find(t, 1, true) ~= nil end
local all, unmapped, moving = {}, 0, 0
for _, g in ipairs(D.popGroups()) do for _, pop in ipairs(g.stock) do all[#all + 1] = pop end end
for _, pop in ipairs(all) do
    TIME = TIME + 100
    local w = D.whereIs(pop); local p = person(1, 'Tester'); local spots = D.spots[pop[6][1] .. ':' .. pop[6][2]]; assert(spots and #spots >= 1, pop[1])
    if w:find('X ', 1, true) then unmapped = unmapped + 1 else assert(w:match(', %u%-%d+'), w); for _, s in ipairs(spots) do assert(w:find(s[1], 1, true), w) end end
    if #spots > 1 then moving = moving + 1 end
    for _, s in ipairs(spots) do local a = s[3]; assert(a and #a == 4) end
    if #spots == 1 then local a, b = spots[1][3], pop[6][3]; local d = math.sqrt((a[1] - b[1]) ^ 2 + (a[3] - b[3]) ^ 2); assert(d > 4.5 and d < 86 and math.abs(a[2] - b[2]) < 30, pop[1] .. ' ' .. d) end
    local fare = D.travelPrice(pop); assert(fare >= 1 and fare <= D.popPrice(pop) * 0.1 + 0.5 or fare == 1, fare)
    -- bought at the guide, then taken there; the coins go when they leave
    p.vars[C] = D.popPrice(pop) + fare; assert(D.buyPop(p, pop)); assert(p.vars[C] == fare and heard(p, 'Trade ')); assert(#D.carried(p) >= 1)
    D.menu(p); run(p); pick(p, 'Travel to a monster'); pick(p, pop[1]); pick(p, 'Where is it?'); D.travelList(p); run(p); pick(p, pop[1]); p.menu.options[1][2](p)
    assert(p.frozen and p.vars[C] == fare and p.moved == 0, 'the light first'); assert(D.travel(p, pop) == false, 'not twice'); run(p); assert(not p.frozen and p.vars[C] == 0 and p.moved == 1 and p.zone == pop[6][1] and p.pos.x == spots[1][3][1], pop[1])
    p.said = {}; D.arrived(p); assert(#p.said >= 1 and (#spots > 1 and heard(p, 'moves') or heard(p, 'yalms ')), p.said[1]); D.arrived(p); assert(#p.said <= 2, 'said once')
end
local pop = all[1]; local fare = D.travelPrice(pop)
local function ready(id) TIME = TIME + 100; local p = person(id or 1, 'Tester'); p.vars[C] = 100; for _, i in ipairs(pop[3]) do p.items[i[1]] = i[2] end return p end
local function no(p, text) assert(D.travel(p, pop) == false, text); run(p); assert(p.moved == 0 and p.vars[C] and heard(p, text), text .. ' / ' .. tostring(p.said[1])) end
do local p = ready(); p.visited = false; no(p, 'never been to'); p.menu = nil; D.travelList(p); run(p); pick(p, pop[1]); assert(heard(p, 'I can\'t take you') and p.menu == nil and heard(p, 'Trade it to the ???')) end
do local p = ready(); p.zone = 1; no(p, 'talk to the Dungeon Guide') end
do local p = ready(); p.pos = { x = 40, y = 3, z = 0 }; no(p, 'talk to the Dungeon Guide') end
do local p = ready(); p.dead = true; no(p, 'knocked out') end
do local p = ready(); p.fights = true; no(p, 'in a fight') end
do local p = ready(); p.vars[C] = fare - 1; no(p, 'coins, and you have') end
do local p = ready(); p.items = {}; no(p, 'you don\'t carry'); D.travelList(p); run(p); assert(heard(p, 'Buy or bring') and not p.menu) end
do local p = ready(); p.bag[pop[3][1][1]] = true; no(p, 'you don\'t carry') end                      -- (in storage, not in the inventory)
do local p = ready(); p.inside = {}; no(p, 'on your way into') end
do local p = ready(); assert(D.travel(p, pop)); p.vars[C] = 0; run(p); assert(p.moved == 0 and not p.frozen and heard(p, 'You stay here'), 'coins spent meanwhile') end
do local p = ready(); D.settings.travel = false; no(p, 'I can\'t take you there'); D.menu(p); run(p); assert(#p.menu.options == 3); D.settings.travel = true end
do local p = ready(); D.settings.travelPrice = 0; p.vars[C] = 0; assert(D.travel(p, pop)); run(p); assert(p.moved == 1 and p.vars[C] == 0, 'free'); D.settings.travelPrice = 0.1 end
do -- a set needs every piece; bought far away by command: words, no trip
    local kirin; for _, q in ipairs(all) do if q[1] == 'Kirin' then kirin = q end end
    local p = ready(); p.items = { [kirin[3][1][1]] = 1, [kirin[3][2][1]] = 1, [kirin[3][3][1]] = 1 }; assert(#D.carried(p) == 0); p.items[kirin[3][4][1]] = 1; assert(#D.carried(p) == 1)
    D.where(p); assert(heard(p, 'Kirin: Shrine of Ru\'Avitau, F-9 on map 6.'), p.said[1])
end
do -- friends beside the guide may come along for free; one far away isn't asked, one who has never been there is told
    local p, a, b, c = ready(1), person(2, 'Friend'), person(3, 'Far'), person(4, 'New'); b.zone = 1; c.visited = false; p.party = { p, a, b, c }
    assert(D.travel(p, pop)); run(a); run(b); run(c); assert(a.menu and not b.menu and #b.said == 0 and not c.menu and heard(c, 'never been')); pick(a, 'Yes'); assert(a.moved == 1 and a.zone == pop[6][1] and (a.vars[C] or 0) == 0, 'came along')
    local d = person(5, 'Late'); p = ready(1); p.party = { p, d }; assert(D.travel(p, pop)); run(d); TIME = TIME + 61; pick(d, 'Yes'); assert(d.moved == 0 and heard(d, 'too long ago'))
end
print('travel OK', #all, 'moving ' .. moving, 'on no map ' .. unmapped)
