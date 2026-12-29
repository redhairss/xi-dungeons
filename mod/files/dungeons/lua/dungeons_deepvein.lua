-----------------------------------
-- Dungeon 1: The Deepvein (Ruhotz Silvermines)
-- The way in: the mine hall, the round chamber, the great hall, the long gallery and the hall behind the gate.
-- Every spot was checked on the server's own walking map (tools/route.py in the project).
-----------------------------------
xi = xi or {}
xi.dungeons = xi.dungeons or {}
xi.dungeons.places = xi.dungeons.places or {}

local OLD_BEADEAUX = 92 -- Beadeaux [S]: its Quadav are the ones of the Crystal War
local ROMAEVE      = 122

local digger   = { name = 'Deepvein Digger',   from = 'Ancient_Quadav_past', zone = OLD_BEADEAUX }
local guard    = { name = 'Deepvein Guard',    from = 'Steel_Quadav_BS',     zone = OLD_BEADEAUX }
local cutter   = { name = 'Deepvein Cutter',   from = 'Gold_Quadav',         zone = OLD_BEADEAUX }
local blaster  = { name = 'Deepvein Blaster',  from = 'Magnes_Quadav_BS',    zone = OLD_BEADEAUX }
local mender   = { name = 'Deepvein Mender',   from = 'Baetyl_Quadav_BS',    zone = OLD_BEADEAUX }

-- copies a kind and puts it somewhere
local function at(kind, x, y, z)
    local mob = { x = x, y = y, z = z }
    for key, value in pairs(kind) do
        mob[key] = value
    end

    return mob
end

xi.dungeons.places.deepvein =
{
    order    = 1,
    name     = 'The Deepvein',
    zone     = xi.zone.RUHOTZ_SILVERMINES,
    script   = 'Ruhotz_Silvermines',
    instance = 'forever_deepvein', -- (data/zones/ruhotz_silvermines/instances.yaml)
    intro    = 'Quadav are digging under Bastok\'s silver mines. Drive them out and find what they woke up.',
    minutes  = 45, -- to finish it (the copy itself lasts longer, so everybody gets home in peace)

    doors =
    {
        _klk = 17158368, _kln = 17158371, _klp = 17158373, _kl5 = 17158353, _kl4 = 17158352, _kl6 = 17158354,
        _kl7 = 17158355, _kl8 = 17158356, _kl9 = 17158357, _kld = 17158361, _klh = 17158365, _klj = 17158367,
        _kll = 17158369, _klm = 17158370, _klo = 17158372, _klq = 17158374, _kls = 17158376, _2lz = 17158347,
    },

    steps =
    {
        {
            goal = 'Clear the diggers in the east of the hall.',
            way = { { -3.8, -0.4, 55.5 } },
            mobs = { at(digger, 12, -0.3, 44), at(digger, 9, -0.3, 50), at(mender, 15, -0.3, 49) },
            ease = 0.75, -- (health and damage of this group: the fights build up)
        },
        {
            goal  = 'More of them hold the bend in the tunnel.',
            way = { { 14.1, -0.8, 56.2 }, { 34.7, -0.4, 60.2 }, { 57.6, -0.3, 53.3 } },
            mobs  = { at(guard, 59, -0.2, 40), at(blaster, 59, -0.2, 34), at(mender, 62, -0.2, 31) },
            ease  = 0.75,
            opens = '_klk',
            after = 'The door past the bend grinds open.',
        },
        {
            goal  = 'The foreman is in the round chamber.',
            way = { { 61.3, -0.3, 25.6 }, { 79.1, -1.1, 22 } },
            tier  = 'mini',
            mobs  =
            {
                {
                    name = 'Foreman Gu\'Vhar', from = 'GaLhu_Nevermolt', zone = OLD_BEADEAUX, x = 97, y = -0.8, z = 21,
                    hp = 15000, damage = 120, levels = 1, tricks = { { 'shell', 75 }, { 'shell', 35 } },
                    intro = 'Foreman Gu\'Vhar pulls into his shell. Weapons do half damage then: use magic, or wait for it to crack.',
                },
            },
            opens = '_kln',
            after = 'The foreman\'s door is open. The great hall lies west.',
        },
        {
            goal = 'A digging crew blocks the way into the great hall.',
            way = { { 98, -0.9, 9.2 }, { 99.7, -0.8, -14.7 }, { 62.3, -0.8, -28.4 }, { 47.4, -0.9, -19.8 }, { 23, -1.1, -19.7 } },
            mobs = { at(guard, 6, -0.5, -23), at(cutter, 3, -0.5, -29), at(mender, 9, -0.5, -29) },
            ease = 0.85,
        },
        {
            goal  = 'Something big is standing in the great hall.',
            way = { { 4.1, 0.4, -35.1 }, { 6.8, 0.7, -59.5 }, { 2.8, 0.6, -78.1 }, { -1.9, 0.8, -88.4 } },
            tier  = 'mini',
            mobs  =
            {
                {
                    name = 'Silverbound Colossus', from = 'Darksteel_Golem', zone = ROMAEVE, x = -18, y = -0.5, z = -88,
                    hp = 17000, damage = 125, levels = 1, tricks = { { 'charge', 75 }, { 'charge', 50 }, { 'charge', 25 } },
                    intro = 'The Silverbound Colossus winds up for crushing blows. Stun it, or hit it hard, to break the wind-up.',
                },
            },
            opens = '_klp',
            after = 'The south door is open.',
        },
        {
            goal  = 'The last crew guards the long gallery.',
            way = { { -19.6, -0.8, -136.1 }, { 20.2, -0.9, -145.7 }, { 20.5, -0.7, -172 } },
            mobs  = { at(guard, 18, -0.1, -190), at(cutter, 22, -0.1, -194), at(blaster, 18, -0.1, -198), at(mender, 22, -0.1, -199) },
            ease  = 0.9,
            opens = '_kl5',
            after = 'The great gate opens. Get ready before you walk in!',
        },
        {
            goal  = 'End this: Zo\'Dhar Worldcracker waits behind the gate.',
            way = { { 17.8, -0.4, -203.9 }, { 20.2, -0.3, -249.5 }, { 19.7, -0.4, -274.3 } },
            tier  = 'boss',
            mobs  =
            {
                {
                    name = 'Zo\'Dhar Worldcracker', from = 'BoDho_Hundredfist', zone = OLD_BEADEAUX, x = 20, y = -0.3, z = -292,
                    size = 3, hp = 25000, damage = 125, levels = 2,
                    tricks = { { 'shell', 85 }, { 'charge', 70 }, { 'helpers', 55 }, { 'charge', 40 }, { 'rage', 25 } },
                    helper = { name = 'Worldcracker Runt', from = 'Ancient_Quadav_past', zone = OLD_BEADEAUX },
                    intro  = 'Zo\'Dhar Worldcracker knows every trick you have seen so far, and he calls for help.',
                },
            },
        },
    },

    -- One of these, for one player in every so many clears (each player rolls for themselves).
    rare = { percent = 5, items = { xi.item.KRAKEN_CLUB, xi.item.ADAMAN_HAUBERK, xi.item.KOENIG_SHIELD } },
}
