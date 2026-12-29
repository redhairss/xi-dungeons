-----------------------------------
-- Dungeon 3: The Emberforge (Lebros Cavern)
-- Made by tools/build_places.py from the area's walking map and the doors in the game's own map file. Change it there.
-----------------------------------
xi = xi or {}
xi.dungeons = xi.dungeons or {}
xi.dungeons.places = xi.dungeons.places or {}

xi.dungeons.places.emberforge =
{
    order    = 3,
    name     = 'The Emberforge',
    zone     = xi.zone.LEBROS_CAVERN,
    script   = 'Lebros_Cavern',
    instance = 'forever_emberforge', -- (data/zones/lebros_cavern/instances.yaml)
    intro    = 'The trolls have lit an old forge under the volcano. Put it out, and the smiths with it.',
    minutes  = 45,

    doors         = { _1rn = 17035528, _1rm = 17035527, _1rl = 17035526, _1rf = 17035520 },
    openFromStart = { '_1rn' },

    steps =
    {
        {
            goal  = 'Smiths are hauling ore down the tunnel.',
            way   = { { 136.4, -34.2, 27.0 }, { 139.9, -32.0, 39.3 } },
            mobs  =
            {
                { name = 'Forge Bruiser', from = 'Troll_Combatant', zone = 62, x = 132.8, y = -32.3, z = 55.0 },
                { name = 'Forge Bruiser', from = 'Troll_Combatant', zone = 62, x = 136.3, y = -31.2, z = 57.0 },
                { name = 'Forge Slinger', from = 'Troll_Grenadier_H', zone = 62, x = 132.8, y = -31.0, z = 59.0 },
            },
            ease  = 0.75,
        },
        {
            goal  = 'The ore carts are guarded.',
            way   = { { 109.4, -30.7, 63.2 }, { 102.1, -30.6, 70.7 }, { 96.2, -34.0, 92.4 } },
            mobs  =
            {
                { name = 'Forge Plateguard', from = 'Troll_Scrimer', zone = 62, x = 81.3, y = -40.8, z = 100.0 },
                { name = 'Forge Bruiser', from = 'Troll_Combatant', zone = 62, x = 85.3, y = -40.8, z = 100.0 },
                { name = 'Forge Adept', from = 'Troll_Cuirasser_H', zone = 62, x = 77.8, y = -40.8, z = 102.0 },
            },
            ease  = 0.8,
            opens = '_1rm',
            after = 'The way ahead is open.',
        },
        {
            goal  = 'The forge captain stands behind the first gate.',
            way   = { { 60.5, -40.8, 89.8 }, { 60.0, -41.0, 72.1 }, { 52.0, -41.3, 62.1 }, { 37.3, -41.8, 60.2 } },
            tier  = 'mini',
            mobs  =
            {
                {
                    name = 'Captain Gorbrandt', from = 'Chiliarch_Gordarvor', zone = 62, x = 18.6, y = -40.8, z = 57.9, size = 2,
                    hp = 15000, damage = 120, levels = 1, tricks = { { 'shell', 75 }, { 'shell', 35 } },
                    intro = 'He hides behind his plate. Weapons do half damage then: use magic, or wait for it to crack.',
                },
            },
            opens = '_1rl',
            after = 'The way ahead is open.',
        },
        {
            goal  = 'The slingers hold the next cavern.',
            way   = { { -6.2, -40.9, 58.6 }, { -18.1, -41.4, 70.0 }, { -13.8, -42.6, 92.6 } },
            mobs  =
            {
                { name = 'Forge Slinger', from = 'Troll_Grenadier_H', zone = 62, x = 2.3, y = -40.6, z = 99.7 },
                { name = 'Forge Slinger', from = 'Troll_Grenadier_H', zone = 62, x = 6.3, y = -38.8, z = 99.7 },
                { name = 'Forge Plateguard', from = 'Troll_Scrimer', zone = 62, x = 4.3, y = -40.6, z = 103.1 },
            },
            ease  = 0.85,
        },
        {
            goal  = 'Something is feeding on the heat.',
            way   = { { 16.8, -33.9, 109.3 }, { 18.7, -30.9, 122.8 }, { 20.2, -31.6, 139.1 } },
            tier  = 'mini',
            mobs  =
            {
                {
                    name = 'Cinderwing', from = 'Achamoth', zone = 62, x = 18.3, y = -29.8, z = 161.1, size = 2,
                    hp = 17000, damage = 120, levels = 1, tricks = { { 'ward', 75 }, { 'flurry', 50 }, { 'ward', 25 } },
                    intro = 'Her burning dust halves magic: use weapons then. In between she attacks in a flurry.',
                },
            },
        },
        {
            goal  = 'The last shift guards the forge door.',
            way   = { { 21.6, -30.3, 169.2 } },
            mobs  =
            {
                { name = 'Forge Bruiser', from = 'Troll_Combatant', zone = 62, x = 7.5, y = -31.3, z = 178.3 },
                { name = 'Forge Plateguard', from = 'Troll_Scrimer', zone = 62, x = 11.5, y = -31.3, z = 178.3 },
                { name = 'Forge Slinger', from = 'Troll_Grenadier_H', zone = 62, x = 9.5, y = -31.3, z = 181.8 },
                { name = 'Forge Adept', from = 'Troll_Cuirasser_H', zone = 62, x = 5.5, y = -31.3, z = 181.8 },
            },
            ease  = 0.9,
            opens = '_1rf',
            after = 'The way ahead is open.',
        },
        {
            goal  = 'End this: the forge master is at his anvil.',
            way   = { { -8.7, -31.2, 183.9 }, { -17.9, -30.6, 190.7 }, { -22.2, -32.2, 216.1 }, { -17.4, -31.4, 224.6 } },
            tier  = 'boss',
            mobs  =
            {
                {
                    name = 'Forgemaster Brakhurgar', from = 'Gurfurlur_the_Menacing', zone = 62, x = -20.2, y = -29.0, z = 242.5, size = 2,
                    hp = 21000, damage = 105, levels = 1, tricks = { { 'charge', 85 }, { 'shell', 70 }, { 'helpers', 55 }, { 'charge', 40 }, { 'rage', 25 } },
                    helper = { name = 'Forge Apprentice', from = 'Troll_Combatant', zone = 62 },
                    intro = 'He swings the great hammer: stun him before it lands. He has a smith\'s armor, and helpers.',
                },
            },
        },
    },

    rare = { percent = 5, items = { xi.item.KRAKEN_CLUB, xi.item.ADAMAN_HAUBERK, xi.item.KOENIG_SHIELD } },
}
