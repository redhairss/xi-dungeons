-----------------------------------
-- Dungeon 2: The Fangpit (Mamool Ja Training Grounds)
-- Made by tools/build_places.py from the area's walking map and the doors in the game's own map file. Change it there.
-----------------------------------
xi = xi or {}
xi.dungeons = xi.dungeons or {}
xi.dungeons.places = xi.dungeons.places or {}

xi.dungeons.places.fangpit =
{
    order    = 2,
    name     = 'The Fangpit',
    zone     = xi.zone.MAMOOL_JA_TRAINING_GROUNDS,
    script   = 'Mamool_Ja_Training_Grounds',
    instance = 'forever_fangpit', -- (data/zones/mamool_ja_training_grounds/instances.yaml)
    intro    = 'The Mamool Ja train their fiercest fighters down here. End the lesson before they march.',
    minutes  = 45,

    doors         = { _1uf = 17047875 },
    openFromStart = { '_1uf' },

    steps =
    {
        {
            goal  = 'Recruits are training past the gate.',
            way   = { { -70.2, -4.0, 19.6 }, { -94.5, -3.8, 18.4 }, { -98.5, -3.6, 37.9 } },
            mobs  =
            {
                { name = 'Fangpit Stalker', from = 'Mamool_Ja_Bounder', zone = 65, x = -98.3, y = -3.9, z = 55.8 },
                { name = 'Fangpit Stalker', from = 'Mamool_Ja_Bounder', zone = 65, x = -94.3, y = -4.3, z = 55.8 },
                { name = 'Fangpit Mystic', from = 'Mamool_Ja_Savant', zone = 65, x = -96.3, y = -4.3, z = 59.3 },
            },
            ease  = 0.75,
        },
        {
            goal  = 'A second class practices with spears.',
            way   = { { -98.5, -3.8, 83.5 }, { -101.3, -3.7, 99.2 }, { -119.9, -3.5, 99.6 } },
            mobs  =
            {
                { name = 'Fangpit Lancer', from = 'Mamool_Ja_Spearman', zone = 65, x = -139.8, y = -3.2, z = 101.6 },
                { name = 'Fangpit Lancer', from = 'Mamool_Ja_Spearman', zone = 65, x = -135.8, y = -3.2, z = 101.6 },
                { name = 'Fangpit Mystic', from = 'Mamool_Ja_Savant', zone = 65, x = -137.8, y = -3.2, z = 105.0 },
            },
            ease  = 0.8,
        },
        {
            goal  = 'The drill sergeant is at the bend.',
            way   = { { -136.3, -2.5, 85.5 }, { -133.9, -3.0, 66.9 }, { -138.2, -3.0, 59.9 }, { -150.1, -2.9, 57.0 } },
            tier  = 'mini',
            mobs  =
            {
                {
                    name = 'Drillmaster Zabuul Ja', from = 'Forbidding_Koheel_Ja', zone = 65, x = -169.2, y = -1.9, z = 56.7, size = 2,
                    hp = 15000, damage = 120, levels = 1, tricks = { { 'flurry', 75 }, { 'flurry', 35 } },
                    intro = 'He attacks in a flurry, then tires. Keep your tank healed until he slows down.',
                },
            },
        },
        {
            goal  = 'The shamans have joined the class.',
            way   = { { -168.0, -1.4, 63.2 }, { -189.0, 5.1, 68.9 } },
            mobs  =
            {
                { name = 'Fangpit Lancer', from = 'Mamool_Ja_Spearman', zone = 65, x = -171.8, y = 5.2, z = 88.1 },
                { name = 'Fangpit Stalker', from = 'Mamool_Ja_Bounder', zone = 65, x = -167.8, y = 5.2, z = 88.1 },
                { name = 'Fangpit Shaman', from = 'Mamool_Ja_Sophist', zone = 65, x = -169.8, y = 5.2, z = 91.6 },
            },
            ease  = 0.85,
        },
        {
            goal  = 'They keep a beast in the pit.',
            way   = { { -179.7, 5.0, 97.4 }, { -180.2, 3.1, 118.6 } },
            tier  = 'mini',
            mobs  =
            {
                {
                    name = 'Pitlord Gnasher', from = 'Tyrannobugard', zone = 65, x = -182.2, y = -0.8, z = 143.7, size = 2,
                    hp = 17000, damage = 125, levels = 1, tricks = { { 'charge', 75 }, { 'charge', 50 }, { 'charge', 25 } },
                    intro = 'The beast rears up before it slams down. Stun it, or hit it hard, to break the wind-up.',
                },
            },
        },
        {
            goal  = 'The honor guard blocks the arena.',
            way   = { { -193.2, -0.7, 153.4 }, { -203.0, -1.0, 150.5 }, { -203.0, -0.6, 161.2 } },
            mobs  =
            {
                { name = 'Fangpit Lancer', from = 'Mamool_Ja_Spearman', zone = 65, x = -206.4, y = -0.9, z = 182.0 },
                { name = 'Fangpit Stalker', from = 'Mamool_Ja_Bounder', zone = 65, x = -202.4, y = -0.9, z = 182.0 },
                { name = 'Fangpit Shaman', from = 'Mamool_Ja_Sophist', zone = 65, x = -204.4, y = -0.9, z = 185.5 },
                { name = 'Fangpit Mystic', from = 'Mamool_Ja_Savant', zone = 65, x = -208.4, y = -0.9, z = 185.5 },
            },
            ease  = 0.9,
        },
        {
            goal  = 'End this: the twin-headed overseer waits in the arena.',
            way   = { { -220.8, -1.2, 176.2 }, { -252.8, 4.7, 178.7 } },
            tier  = 'boss',
            mobs  =
            {
                {
                    name = 'Overseer Gahraal Ja', from = 'Gulool_Ja_Ja', zone = 65, x = -271.6, y = 5.1, z = 182.1, size = 2,
                    hp = 25000, damage = 125, levels = 2, tricks = { { 'flurry', 85 }, { 'ward', 70 }, { 'helpers', 55 }, { 'charge', 40 }, { 'rage', 25 } },
                    helper = { name = 'Overseer Whelp', from = 'Mamool_Ja_Bounder', zone = 65 },
                    intro = 'Two heads, two minds: he strikes in a flurry, wards himself against magic and calls his pupils.',
                },
            },
        },
    },

    rare = { percent = 5, items = { xi.item.KRAKEN_CLUB, xi.item.ADAMAN_HAUBERK, xi.item.KOENIG_SHIELD } },
}
