-----------------------------------
-- Dungeon 6: The Rimehollow (Leujaoam Sanctum)
-- Made by tools/build_places.py from the area's walking map and the doors in the game's own map file. Change it there.
-----------------------------------
xi = xi or {}
xi.dungeons = xi.dungeons or {}
xi.dungeons.places = xi.dungeons.places or {}

xi.dungeons.places.rimehollow =
{
    order    = 6,
    name     = 'The Rimehollow',
    zone     = xi.zone.LEUJAOAM_SANCTUM,
    script   = 'Leujaoam_Sanctum',
    instance = 'forever_rimehollow', -- (data/zones/leujaoam_sanctum/instances.yaml)
    intro    = 'Demons were sealed under the ice here. The ice has started to melt.',
    minutes  = 45,

    doors         = { _1xg = 17060136, _1xj = 17060139, _1xk = 17060140, _1xs = 17060148 },
    openFromStart = { '_1xg' },

    steps =
    {
        {
            goal  = 'The first of them have thawed.',
            way   = { { -151.4, -4.1, 40.6 }, { -146.0, -4.8, 54.6 }, { -127.4, -4.8, 62.5 }, { -116.3, -4.6, 59.2 }, { -100.9, -4.3, 60.3 }, { -103.2, -4.7, 46.8 }, { -100.9, -4.6, 31.7 } },
            mobs  =
            {
                { name = 'Rimebound Pawn', from = 'Demon_Pawn', zone = 112, x = -91.8, y = -4.6, z = 17.2 },
                { name = 'Rimebound Pawn', from = 'Demon_Pawn', zone = 112, x = -87.8, y = -4.7, z = 17.2 },
                { name = 'Rimebound Wizard', from = 'Demon_Wizard', zone = 112, x = -89.8, y = -4.5, z = 20.7 },
            },
            ease  = 0.75,
        },
        {
            goal  = 'More demons gather in the tunnel.',
            way   = { { -80.8, -4.8, 20.2 }, { -61.6, -3.9, 21.5 } },
            mobs  =
            {
                { name = 'Rimebound Knight', from = 'Demon_Knight', zone = 112, x = -59.8, y = -3.9, z = -1.1 },
                { name = 'Rimebound Pawn', from = 'Demon_Pawn', zone = 112, x = -57.8, y = -4.0, z = 2.3 },
                { name = 'Rimebound Wizard', from = 'Demon_Wizard', zone = 112, x = -59.8, y = -4.0, z = -5.1 },
            },
            ease  = 0.8,
        },
        {
            goal  = 'Their hound guards the way down.',
            way   = { { -59.2, -4.1, -11.3 }, { -48.9, -4.2, -19.6 }, { -32.5, -5.2, -16.7 }, { -19.8, -4.3, -16.6 } },
            tier  = 'mini',
            mobs  =
            {
                {
                    name = 'Frostjaw', from = 'Boreal_Hound', zone = 112, x = -8.3, y = -4.6, z = -3.0, size = 2,
                    hp = 15000, damage = 120, levels = 1, tricks = { { 'flurry', 75 }, { 'charge', 35 } },
                    intro = 'The hound bites in a flurry, then tires. When it crouches to pounce, stun it or hit it hard.',
                },
            },
            opens = '_1xj',
            after = 'The way ahead is open.',
        },
        {
            goal  = 'Giants haul the ice away.',
            way   = { { -7.3, -4.4, 4.0 }, { 8.4, -4.6, 10.3 }, { 15.8, -4.9, 16.4 }, { 40.9, -5.6, 19.7 }, { 67.1, -5.0, 24.9 } },
            mobs  =
            {
                { name = 'Rimebound Giant', from = 'Graupel_Gigas', zone = 112, x = 76.4, y = -4.1, z = 42.0 },
                { name = 'Rimebound Pawn', from = 'Demon_Pawn', zone = 112, x = 80.4, y = -4.1, z = 42.0 },
                { name = 'Rimebound Wizard', from = 'Demon_Wizard', zone = 112, x = 78.4, y = -4.1, z = 45.5 },
            },
            ease  = 0.85,
        },
        {
            goal  = 'The biggest giant holds the crossing.',
            way   = { { 80.4, -4.0, 57.9 }, { 71.7, -4.0, 65.0 }, { 80.3, -3.8, 65.7 }, { 77.6, -4.5, 80.0 }, { 84.4, -4.2, 94.2 }, { 80.7, -4.5, 99.0 } },
            tier  = 'mini',
            mobs  =
            {
                {
                    name = 'Hoarfist the Glacier', from = 'Blizzard_Gigas', zone = 112, x = 80.5, y = -3.9, z = 117.0, size = 2,
                    hp = 17000, damage = 125, levels = 1, tricks = { { 'shell', 75 }, { 'charge', 50 }, { 'shell', 25 } },
                    intro = 'Ice covers his skin. Weapons do half damage then: use magic, or wait for it to crack. Stun his big swing.',
                },
            },
            opens = '_1xk',
            after = 'The way ahead is open.',
        },
        {
            goal  = 'The marquis keeps his guards close.',
            way   = { { 78.0, -4.1, 125.0 }, { 68.2, -4.8, 133.4 }, { 61.2, -4.5, 142.5 }, { 60.7, -5.6, 160.9 }, { 56.4, -4.5, 170.0 }, { 60.9, -4.4, 182.0 }, { 55.4, -5.0, 187.8 } },
            mobs  =
            {
                { name = 'Rimebound Knight', from = 'Demon_Knight', zone = 112, x = 37.8, y = -4.4, z = 204.4 },
                { name = 'Rimebound Giant', from = 'Graupel_Gigas', zone = 112, x = 41.8, y = -4.6, z = 204.4 },
                { name = 'Rimebound Pawn', from = 'Demon_Pawn', zone = 112, x = 39.8, y = -4.4, z = 207.9 },
                { name = 'Rimebound Wizard', from = 'Demon_Wizard', zone = 112, x = 35.8, y = -4.4, z = 207.9 },
            },
            ease  = 0.9,
            opens = '_1xs',
            after = 'The way ahead is open.',
        },
        {
            goal  = 'End this: the demon marquis is awake.',
            way   = { { 32.4, -4.0, 202.2 }, { 20.2, -4.5, 211.1 }, { 22.0, -4.1, 227.8 }, { 21.2, -4.3, 246.5 }, { 15.2, -4.8, 265.5 }, { 7.7, -4.4, 270.0 } },
            tier  = 'boss',
            mobs  =
            {
                {
                    name = 'Marquis Velthaur', from = 'Marquis_Allocen', zone = 161, x = -8.1, y = -4.2, z = 286.0, size = 3,
                    hp = 23000, damage = 115, levels = 2, mythic = { 0.85, 0.75 }, tricks = { { 'ward', 85 }, { 'freeze', 70 }, { 'form', 50 }, { 'freeze', 35 }, { 'prayer', 20 } },
                    helper = { name = 'Velthaur Herald', from = 'Demon_Pawn', zone = 112, regain = 200, damage = 0.7 },
                    moves = { xi.mobSkill.SOUL_DRAIN, xi.mobSkill.HECATOMB_WAVE, xi.mobSkill.DEMONIC_HOWL },
                    form = { model = 2221, text = 'The ice falls away: red skin, and a scythe in his hands. He hits harder and faster now!',
                        moves = { xi.mobSkill.SOUL_DRAIN, xi.mobSkill.HECATOMB_WAVE, xi.mobSkill.DEMONIC_HOWL, xi.mobSkill.QUADRASTRIKE_1150 } },
                    lines =
                    {
                        start  = 'A thousand winters I slept. You will not last one.',
                        freeze = 'Stay. Become part of my hall.',
                        form   = 'Enough! Heralds, to me!',
                        risen  = 'Now you see what they were so afraid of.',
                        low    = 'The ice... it is melting...',
                        fall   = 'Cold... at last...',
                        win    = 'Another statue for my hall.',
                    },
                    intro = 'He freezes one of you: break the ice. At half health he takes another form, and at the end he prays. Use weapons against his ward.',
                },
            },
        },
    },

    rare = { percent = 5, items = { xi.item.KRAKEN_CLUB, xi.item.ADAMAN_HAUBERK, xi.item.KOENIG_SHIELD } },
}
