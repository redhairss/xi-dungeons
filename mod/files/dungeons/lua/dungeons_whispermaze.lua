-----------------------------------
-- Dungeon 7: The Whispering Maze (Periqia)
-- Made by tools/build_places.py from the area's walking map and the doors in the game's own map file. Change it there.
-----------------------------------
xi = xi or {}
xi.dungeons = xi.dungeons or {}
xi.dungeons.places = xi.dungeons.places or {}

xi.dungeons.places.whispermaze =
{
    order    = 7,
    name     = 'The Whispering Maze',
    zone     = xi.zone.PERIQIA,
    script   = 'Periqia',
    instance = 'forever_whispermaze', -- (data/zones/periqia/instances.yaml)
    intro    = 'People hear voices in these tunnels, and walk in after them. Find out what is calling.',
    minutes  = 45,

    doors         = { _1ks = 17006868, _1kr = 17006867 },
    openFromStart = { '_1ks' },

    steps =
    {
        {
            goal  = 'Something giggles in the dark.',
            way   = { { 117.2, -16.5, -298.4 } },
            mobs  =
            {
                { name = 'Maze Imp', from = 'Orderly_Imp', zone = 79, x = 100.3, y = -16.0, z = -296.7 },
                { name = 'Maze Qutrub', from = 'Qutrub_Extortionist', zone = 52, x = 104.3, y = -16.0, z = -296.7 },
                { name = 'Maze Qutrub', from = 'Qutrub_Extortionist', zone = 52, x = 102.3, y = -16.2, z = -293.2 },
            },
            ease  = 0.75,
            opens = '_1kr',
            after = 'The way ahead is open.',
        },
        {
            goal  = 'The lost have become guards.',
            way   = { { 70.1, -16.6, -294.8 }, { 60.0, -16.4, -297.6 }, { 47.1, -16.6, -297.6 } },
            mobs  =
            {
                { name = 'Maze Qutrub', from = 'Qutrub_Extortionist', zone = 52, x = 29.1, y = -16.5, z = -295.6 },
                { name = 'Maze Hexer', from = 'Qutrub_Wastrel', zone = 52, x = 33.1, y = -16.5, z = -295.6 },
                { name = 'Maze Imp', from = 'Orderly_Imp', zone = 79, x = 27.1, y = -16.4, z = -292.2 },
            },
            ease  = 0.8,
        },
        {
            goal  = 'The one who giggles is here.',
            way   = { { 15.4, -16.2, -303.5 }, { -7.8, -16.3, -303.1 }, { -13.6, -15.5, -308.6 } },
            tier  = 'mini',
            mobs  =
            {
                {
                    name = 'Nixwhistle', from = 'Heraldic_Imp_CM', zone = 79, x = -24.8, y = -10.8, z = -294.2, size = 3,
                    hp = 14500, damage = 115, levels = 1, tricks = { { 'ward', 75 }, { 'prayer', 35 } },
                    intro = 'Magic slides off while the imp hums: use weapons then. Silence, stun or plain hard hitting stops the healing song.',
                },
            },
        },
        {
            goal  = 'Hooded figures whisper to each other.',
            way   = { { -19.8, -8.4, -276.1 }, { -13.8, -8.9, -260.8 }, { -17.3, -6.2, -249.0 } },
            mobs  =
            {
                { name = 'Maze Mindreader', from = 'Soulflayer', zone = 79, x = -21.1, y = -5.7, z = -231.7 },
                { name = 'Maze Qutrub', from = 'Qutrub_Extortionist', zone = 52, x = -17.1, y = -5.7, z = -231.7 },
                { name = 'Maze Imp', from = 'Orderly_Imp', zone = 79, x = -19.1, y = -7.3, z = -228.2 },
            },
            ease  = 0.85,
        },
        {
            goal  = 'An old warden never left his post.',
            way   = { { -42.0, -4.3, -223.4 }, { -55.0, -7.0, -220.5 }, { -62.5, -8.9, -210.6 }, { -59.1, -8.3, -205.5 } },
            tier  = 'mini',
            mobs  =
            {
                {
                    name = 'Warden Othmar', from = 'Qutrub', zone = 54, x = -56.0, y = -10.6, z = -186.2, size = 3,
                    hp = 17000, damage = 125, levels = 1, tricks = { { 'flurry', 75 }, { 'shell', 50 }, { 'flurry', 25 } },
                    intro = 'He swings wildly, then tires. In between his bones turn hard: use magic, or wait it out.',
                },
            },
        },
        {
            goal  = 'The voices are close now.',
            way   = { { -54.1, -12.6, -177.0 }, { -70.1, -15.7, -174.1 }, { -91.6, -16.4, -178.6 }, { -98.3, -16.0, -184.2 }, { -106.1, -16.3, -178.1 }, { -99.8, -16.4, -164.5 } },
            mobs  =
            {
                { name = 'Maze Mindreader', from = 'Soulflayer', zone = 79, x = -93.5, y = -16.1, z = -142.5 },
                { name = 'Maze Qutrub', from = 'Qutrub_Extortionist', zone = 52, x = -89.5, y = -16.1, z = -142.5 },
                { name = 'Maze Hexer', from = 'Qutrub_Wastrel', zone = 52, x = -91.5, y = -15.9, z = -139.0 },
                { name = 'Maze Imp', from = 'Orderly_Imp', zone = 79, x = -95.5, y = -15.9, z = -139.0 },
            },
            ease  = 0.9,
        },
        {
            goal  = 'End this: the voice has a face.',
            way   = { { -86.1, -16.1, -141.6 }, { -98.3, -16.2, -132.9 }, { -100.3, -16.5, -112.8 }, { -107.3, -16.8, -107.9 }, { -101.5, -16.5, -99.9 }, { -99.6, -16.4, -79.4 } },
            tier  = 'boss',
            mobs  =
            {
                {
                    name = 'Mindreaper Ulquath', from = 'Soulflayer', zone = 79, x = -94.3, y = -16.1, z = -62.4, size = 3,
                    hp = 22000, damage = 110, levels = 2, tricks = { { 'ward', 85 }, { 'charge', 70 }, { 'helpers', 55 }, { 'shell', 40 }, { 'rage', 25 } },
                    helper = { name = 'Ulquath Thrall', from = 'Qutrub_Extortionist', zone = 52 },
                    intro = 'It guards against magic, then against weapons. Watch which one, and stun it when it gathers its mind.',
                },
            },
        },
    },

    rare = { percent = 5, items = { xi.item.KRAKEN_CLUB, xi.item.ADAMAN_HAUBERK, xi.item.KOENIG_SHIELD } },
}
