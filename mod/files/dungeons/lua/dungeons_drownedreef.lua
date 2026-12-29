-----------------------------------
-- Dungeon 4: The Drowned Reef (Ilrusi Atoll)
-- Made by tools/build_places.py from the area's walking map and the doors in the game's own map file. Change it there.
-----------------------------------
xi = xi or {}
xi.dungeons = xi.dungeons or {}
xi.dungeons.places = xi.dungeons.places or {}

xi.dungeons.places.drownedreef =
{
    order    = 4,
    name     = 'The Drowned Reef',
    zone     = xi.zone.ILRUSI_ATOLL,
    script   = 'Ilrusi_Atoll',
    instance = 'forever_drownedreef', -- (data/zones/ilrusi_atoll/instances.yaml)
    intro    = 'A pirate crew went down here long ago. Something has called them back to work.',
    minutes  = 45,

    doors         = { _1je = 17002721 },
    openFromStart = {  },

    steps =
    {
        {
            goal  = 'The dead are walking on the beach.',
            way   = { { 380.8, -10.6, 26.1 } },
            mobs  =
            {
                { name = 'Drowned Corsair', from = 'Draugar_Servant_thf', zone = 54, x = 369.8, y = -16.0, z = 12.6 },
                { name = 'Drowned Corsair', from = 'Draugar_Servant_thf', zone = 54, x = 373.8, y = -16.0, z = 12.6 },
                { name = 'Drowned Reaver', from = 'Draugar_Servant_drk', zone = 54, x = 369.8, y = -16.4, z = 16.6 },
            },
            ease  = 0.75,
        },
        {
            goal  = 'The Merrow sing for them.',
            way   = { { 367.0, -16.4, 20.8 }, { 350.6, -16.2, 19.3 }, { 342.4, -16.2, 27.6 }, { 335.6, -15.9, 18.8 }, { 340.8, -16.2, 4.6 } },
            mobs  =
            {
                { name = 'Drowned Corsair', from = 'Draugar_Servant_thf', zone = 54, x = 339.7, y = -15.6, z = -13.0 },
                { name = 'Drowned Reaver', from = 'Draugar_Servant_drk', zone = 54, x = 343.7, y = -15.6, z = -13.0 },
                { name = 'Reef Songstress', from = 'Merrow_Chantress', zone = 54, x = 341.7, y = -15.6, z = -9.5 },
            },
            ease  = 0.8,
        },
        {
            goal  = 'The first mate still keeps his watch.',
            way   = { { 339.7, -13.2, -34.0 }, { 341.5, -10.3, -42.7 } },
            tier  = 'mini',
            mobs  =
            {
                {
                    name = 'First Mate Hollowjaw', from = 'Bloody_Bones', zone = 54, x = 323.1, y = -10.2, z = -51.0, size = 2,
                    hp = 15000, damage = 120, levels = 1, tricks = { { 'prayer', 65 }, { 'prayer', 30 } },
                    intro = 'He calls on the deep to mend his bones. Silence, stun or plain hard hitting breaks the prayer.',
                },
            },
        },
        {
            goal  = 'More of the crew crawl out of the sand.',
            way   = { { 323.9, -10.2, -57.0 }, { 313.7, -8.9, -57.3 }, { 301.4, -10.9, -79.2 } },
            mobs  =
            {
                { name = 'Drowned Reaver', from = 'Draugar_Servant_drk', zone = 54, x = 301.2, y = -14.9, z = -97.1 },
                { name = 'Drowned Seer', from = 'Draugar_Servant_blm', zone = 54, x = 305.2, y = -14.9, z = -97.1 },
                { name = 'Drowned Corsair', from = 'Draugar_Servant_thf', zone = 54, x = 303.2, y = -14.9, z = -93.7 },
            },
            ease  = 0.85,
        },
        {
            goal  = 'Something with many arms is in the shallows.',
            way   = { { 294.2, -15.5, -106.8 }, { 299.7, -16.2, -127.0 }, { 292.2, -16.3, -138.4 }, { 301.3, -16.0, -144.4 }, { 309.1, -16.6, -140.0 } },
            tier  = 'mini',
            mobs  =
            {
                {
                    name = 'Old Tanglearm', from = 'Lahama', zone = 54, x = 327.7, y = -16.5, z = -142.0, size = 2,
                    hp = 17000, damage = 125, levels = 1, tricks = { { 'flurry', 75 }, { 'charge', 50 }, { 'flurry', 25 } },
                    intro = 'It lashes out with every arm, then tires. When it gathers itself, stun it.',
                },
            },
        },
        {
            goal  = 'The boarding party guards the rocks.',
            way   = { { 338.0, -16.3, -151.7 }, { 339.2, -16.3, -162.1 } },
            mobs  =
            {
                { name = 'Drowned Corsair', from = 'Draugar_Servant_thf', zone = 54, x = 331.5, y = -16.1, z = -179.0 },
                { name = 'Drowned Reaver', from = 'Draugar_Servant_drk', zone = 54, x = 333.5, y = -16.2, z = -175.6 },
                { name = 'Drowned Seer', from = 'Draugar_Servant_blm', zone = 54, x = 329.5, y = -16.1, z = -175.6 },
                { name = 'Reef Songstress', from = 'Merrow_Chantress', zone = 54, x = 327.5, y = -15.9, z = -179.0 },
            },
            ease  = 0.9,
            opens = '_1je',
            after = 'The way ahead is open.',
        },
        {
            goal  = 'End this: the one who called them is behind the rocks.',
            way   = { { 335.9, -16.4, -187.8 }, { 340.0, -16.4, -205.2 }, { 337.8, -16.6, -214.5 }, { 328.0, -16.5, -221.2 }, { 339.5, -16.8, -230.7 }, { 339.4, -16.1, -241.3 }, { 342.9, -16.2, -257.3 }, { 350.3, -15.8, -260.1 } },
            tier  = 'boss',
            mobs  =
            {
                {
                    name = 'Saltwitch Nerissande', from = 'Lamia_Necromancer_AR', zone = 54, x = 372.7, y = -15.4, z = -257.0, size = 3,
                    hp = 24000, damage = 120, levels = 2, tricks = { { 'ward', 85 }, { 'prayer', 70 }, { 'helpers', 55 }, { 'prayer', 40 }, { 'rage', 25 } },
                    helper = { name = 'Drowned Thrall', from = 'Draugar_Servant_thf', zone = 54 },
                    intro = 'The witch who woke the dead. Break her prayers, and do not let her thralls pile up.',
                },
            },
        },
    },

    rare = { percent = 5, items = { xi.item.KRAKEN_CLUB, xi.item.ADAMAN_HAUBERK, xi.item.KOENIG_SHIELD } },
}
