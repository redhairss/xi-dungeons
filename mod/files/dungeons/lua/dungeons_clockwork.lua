-----------------------------------
-- Dungeon 5: The Clockwork Vault (Zhayolm Remnants)
-- Made by tools/build_places.py from the area's walking map and the doors in the game's own map file. Change it there.
-----------------------------------
xi = xi or {}
xi.dungeons = xi.dungeons or {}
xi.dungeons.places = xi.dungeons.places or {}

xi.dungeons.places.clockwork =
{
    order    = 5,
    name     = 'The Clockwork Vault',
    zone     = xi.zone.ZHAYOLM_REMNANTS,
    script   = 'Zhayolm_Remnants',
    instance = 'forever_clockwork', -- (data/zones/zhayolm_remnants/instances.yaml)
    intro    = 'The old machines in this vault have started up again. Shut them down one by one.',
    minutes  = 45,

    doors         = { _210 = 17076950 },
    openFromStart = { '_210' },

    steps =
    {
        {
            goal  = 'Loose cogs are rolling through the hall.',
            way   = { { 336.6, -0.4, -565.1 }, { 336.8, -3.1, -539.0 }, { 339.3, -4.2, -525.6 } },
            mobs  =
            {
                { name = 'Vault Cog', from = 'Archaic_Gear', zone = 73, x = 336.8, y = -5.3, z = -504.3 },
                { name = 'Vault Cog', from = 'Archaic_Gear', zone = 73, x = 338.8, y = -6.6, z = -500.8 },
                { name = 'Vault Blade', from = 'Killing_Weapon_NI', zone = 77, x = 334.8, y = -6.6, z = -500.8 },
            },
            ease  = 0.75,
        },
        {
            goal  = 'A bigger set turns in the next hall.',
            way   = { { 341.2, -7.3, -484.3 }, { 344.6, -8.5, -474.1 } },
            mobs  =
            {
                { name = 'Vault Triad', from = 'Archaic_Gears', zone = 73, x = 354.5, y = -8.5, z = -460.1 },
                { name = 'Vault Cog', from = 'Archaic_Gear', zone = 73, x = 358.5, y = -8.2, z = -460.1 },
                { name = 'Vault Blade', from = 'Killing_Weapon_NI', zone = 77, x = 356.5, y = -8.5, z = -456.7 },
            },
            ease  = 0.8,
        },
        {
            goal  = 'The gatekeeper is running.',
            way   = { { 362.9, -8.2, -464.0 } },
            tier  = 'mini',
            mobs  =
            {
                {
                    name = 'Gatekeeper Engine', from = 'Archaic_Chariot', zone = 73, x = 378.7, y = -8.3, z = -450.2, size = 2,
                    hp = 15000, damage = 120, levels = 1, tricks = { { 'charge', 75 }, { 'charge', 35 } },
                    intro = 'It builds up steam for a big hit. Stun it, or hit it hard, to break the wind-up.',
                },
            },
        },
        {
            goal  = 'The vault sends more cogs.',
            way   = { { 380.0, -8.6, -429.5 }, { 380.1, -8.6, -408.2 } },
            mobs  =
            {
                { name = 'Vault Triad', from = 'Archaic_Gears', zone = 73, x = 379.0, y = -8.5, z = -390.0 },
                { name = 'Vault Blade', from = 'Killing_Weapon_NI', zone = 77, x = 383.0, y = -8.3, z = -390.0 },
                { name = 'Vault Blade', from = 'Killing_Weapon_NI', zone = 77, x = 381.0, y = -8.5, z = -386.6 },
            },
            ease  = 0.85,
        },
        {
            goal  = 'An old jar is humming.',
            way   = { { 367.7, -8.2, -386.4 }, { 354.7, -8.5, -380.5 } },
            tier  = 'mini',
            mobs  =
            {
                {
                    name = 'Humming Reliquary', from = 'Aura_Pot', zone = 178, x = 336.5, y = -8.6, z = -380.5, size = 2,
                    hp = 16000, damage = 120, levels = 1, tricks = { { 'ward', 80 }, { 'shell', 55 }, { 'ward', 30 } },
                    intro = 'It guards against magic, then against weapons. Watch which one, and use the other.',
                },
            },
        },
        {
            goal  = 'Everything that still turns is in your way.',
            way   = { { 319.0, -8.2, -380.1 }, { 305.3, -8.3, -387.5 }, { 300.1, -8.2, -401.2 } },
            mobs  =
            {
                { name = 'Vault Triad', from = 'Archaic_Gears', zone = 73, x = 300.0, y = -8.6, z = -420.0 },
                { name = 'Vault Cog', from = 'Archaic_Gear', zone = 73, x = 304.0, y = -8.6, z = -420.0 },
                { name = 'Vault Cog', from = 'Archaic_Gear', zone = 73, x = 302.0, y = -8.6, z = -416.5 },
                { name = 'Vault Blade', from = 'Killing_Weapon_NI', zone = 77, x = 298.0, y = -8.6, z = -416.5 },
            },
            ease  = 0.9,
        },
        {
            goal  = 'End this: the great engine is awake.',
            way   = { { 299.7, -8.5, -434.9 }, { 299.7, -8.5, -452.8 } },
            tier  = 'boss',
            mobs  =
            {
                {
                    name = 'Grand Engine Arkhavon', from = 'Battleclad_Chariot', zone = 73, x = 293.7, y = -8.2, z = -468.8, size = 3,
                    hp = 21000, damage = 105, levels = 1, tricks = { { 'shell', 85 }, { 'charge', 70 }, { 'helpers', 55 }, { 'flurry', 40 }, { 'rage', 25 } },
                    helper = { name = 'Loose Cog', from = 'Archaic_Gear', zone = 73 },
                    intro = 'Armor, steam and spare parts: answer each trick as you have learned.',
                },
            },
        },
    },

    rare = { percent = 5, items = { xi.item.KRAKEN_CLUB, xi.item.ADAMAN_HAUBERK, xi.item.KOENIG_SHIELD } },
}
