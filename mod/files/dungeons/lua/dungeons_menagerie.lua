-----------------------------------
-- Dungeon 8: The Sealed Menagerie (Arrapago Remnants)
-- Made by tools/build_places.py from the area's walking map and the doors in the game's own map file. Change it there.
-----------------------------------
xi = xi or {}
xi.dungeons = xi.dungeons or {}
xi.dungeons.places = xi.dungeons.places or {}

xi.dungeons.places.menagerie =
{
    order    = 8,
    name     = 'The Sealed Menagerie',
    zone     = xi.zone.ARRAPAGO_REMNANTS,
    script   = 'Arrapago_Remnants',
    instance = 'forever_menagerie', -- (data/zones/arrapago_remnants/instances.yaml)
    intro    = 'The old alchemists kept their beasts in here. The cages are open.',
    minutes  = 45,

    doors         = { _220 = 17080975 },
    openFromStart = { '_220' },

    steps =
    {
        {
            goal  = 'The small ones got out first.',
            way   = { { 338.7, -0.3, -272.0 }, { 336.8, -0.4, -284.9 } },
            mobs  =
            {
                { name = 'Stray Puk', from = 'Puk_WW', zone = 51, x = 338.7, y = -2.8, z = -305.3 },
                { name = 'Stray Puk', from = 'Puk_WW', zone = 51, x = 342.7, y = -3.0, z = -305.3 },
                { name = 'Stray Raptor', from = 'Hunting_Raptor', zone = 65, x = 340.7, y = -2.8, z = -301.8 },
            },
            ease  = 0.75,
        },
        {
            goal  = 'A pack hunts in the hall.',
            way   = { { 338.7, -6.0, -335.1 }, { 336.9, -8.4, -355.0 }, { 338.7, -8.4, -368.5 } },
            mobs  =
            {
                { name = 'Stray Raptor', from = 'Hunting_Raptor', zone = 65, x = 325.5, y = -8.5, z = -379.7 },
                { name = 'Stray Tiger', from = 'Wajaom_Tiger', zone = 52, x = 329.5, y = -8.5, z = -379.7 },
                { name = 'Stray Puk', from = 'Puk_WW', zone = 51, x = 327.5, y = -8.5, z = -376.2 },
            },
            ease  = 0.8,
        },
        {
            goal  = 'Something big blocks the crossing.',
            way   = { { 314.7, -8.1, -375.6 }, { 312.6, -8.2, -393.1 }, { 294.7, -8.2, -390.8 }, { 304.0, -8.2, -397.5 }, { 300.1, -8.2, -401.1 } },
            tier  = 'mini',
            mobs  =
            {
                {
                    name = 'Specimen Gulper', from = 'Ornery_Orobon', zone = 54, x = 300.0, y = -8.6, z = -422.2, size = 2,
                    hp = 15000, damage = 120, levels = 1, tricks = { { 'charge', 75 }, { 'flurry', 35 } },
                    intro = 'It opens its jaws wide before it snaps them shut. Stun it, or hit it hard, before they close.',
                },
            },
        },
        {
            goal  = 'More cages, more beasts.',
            way   = { { 298.7, -8.0, -444.7 }, { 313.2, -8.0, -445.9 }, { 314.7, -8.1, -460.8 }, { 318.7, -8.2, -460.1 } },
            mobs  =
            {
                { name = 'Stray Bugard', from = 'Battle_Bugard', zone = 65, x = 336.5, y = -8.6, z = -460.0 },
                { name = 'Stray Raptor', from = 'Hunting_Raptor', zone = 65, x = 340.5, y = -8.6, z = -460.0 },
                { name = 'Stray Puk', from = 'Puk_WW', zone = 51, x = 338.5, y = -8.6, z = -456.5 },
            },
            ease  = 0.85,
        },
        {
            goal  = 'Two of its heads are looking at you.',
            way   = { { 354.5, -8.5, -460.1 }, { 367.7, -8.2, -463.2 }, { 365.4, -8.2, -449.4 }, { 382.0, -8.0, -444.7 }, { 380.1, -8.1, -441.2 } },
            tier  = 'mini',
            mobs  =
            {
                {
                    name = 'Specimen Triplemaw', from = 'Cerberus', zone = 61, x = 380.0, y = -8.6, z = -422.2, size = 1,
                    hp = 17000, damage = 120, levels = 1, tricks = { { 'charge', 75 }, { 'ward', 50 }, { 'charge', 25 } },
                    moves = { xi.mobSkill.LAVA_SPIT, xi.mobSkill.SULFUROUS_BREATH, xi.mobSkill.SCORCHING_LASH, xi.mobSkill.ULULATION }, -- (only these: the others are too much for a squad of 6)
                    intro = 'It draws a deep breath before the big one: stun it. Its burning fur halves magic: use weapons then.',
                },
            },
        },
        {
            goal  = 'The rest of the pack is hungry.',
            way   = { { 378.2, -8.2, -397.7 }, { 385.5, -8.2, -391.4 }, { 375.0, -8.1, -373.5 }, { 380.2, -8.2, -359.2 } },
            mobs  =
            {
                { name = 'Stray Bugard', from = 'Battle_Bugard', zone = 65, x = 380.0, y = -10.6, z = -340.0 },
                { name = 'Stray Tiger', from = 'Wajaom_Tiger', zone = 52, x = 384.0, y = -10.6, z = -340.0 },
                { name = 'Stray Raptor', from = 'Hunting_Raptor', zone = 65, x = 382.0, y = -10.6, z = -336.5 },
                { name = 'Stray Puk', from = 'Puk_WW', zone = 51, x = 378.0, y = -10.6, z = -336.5 },
            },
            ease  = 0.9,
        },
        {
            goal  = 'End this: the last cage held their proudest work.',
            way   = { { 380.1, -12.2, -321.5 }, { 380.2, -12.5, -309.5 }, { 389.5, -12.4, -301.2 }, { 407.5, -12.6, -300.0 }, { 428.5, -16.6, -300.0 }, { 441.5, -16.2, -299.9 } },
            tier  = 'boss',
            mobs  =
            {
                {
                    name = 'Specimen Nine', from = 'Khimaira', zone = 79, x = 458.6, y = -16.6, z = -297.9, size = 2,
                    hp = 24000, damage = 115, levels = 2, mythic = { 0.80, 0.68 }, tricks = { { 'shell', 85 }, { 'charge', 70 }, { 'helpers', 55 }, { 'flurry', 40 }, { 'rage', 25 } },
                    moves = { xi.mobSkill.TOURBILLION, xi.mobSkill.PLAGUE_SWIPE, xi.mobSkill.TENEBROUS_MIST }, -- (only these: the others are too much for a squad of 6)
                    helper = { name = 'Stray Raptor', from = 'Hunting_Raptor', zone = 65 },
                    intro = 'The chimera hardens its hide, calls the pack, then goes wild. Save your stuns for its wind-up.',
                },
            },
        },
    },

    rare = { percent = 5, items = { xi.item.KRAKEN_CLUB, xi.item.ADAMAN_HAUBERK, xi.item.KOENIG_SHIELD } },
}
