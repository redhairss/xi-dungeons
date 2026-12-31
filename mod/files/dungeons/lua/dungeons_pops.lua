-- Written by tools/build_pops.py from the server's own files: the pop items of the coin shop. Prices here, or all of them at
-- once with popPrice in dungeons_settings.lua. A group shows only where its expansion (tag) is switched on.
-- { monster, price, { { item, how many, can only hold one }, ... }, where, gear, { zone, the ???, its place }, monster, how hard }
return
{
    { title = 'Land kings', tag = 'ROTZ', stock =
    {
        { 'Fafnir', 75, { { xi.item.JUG_OF_HONEY_WINE, 1, true } }, 'Dragon\'s Aery (X 82, Z 42)', 'Aegishjalmr, Balmung, Hrotti, Andvaranauts, Ridill, abjurations', { 154, 'qm_fafnir', { 82.326, 6.870, 42.042, 0.000 } }, 'Fafnir', 'hard' },
        { 'Nidhogg', 60, { { xi.item.CUP_OF_SWEET_TEA, 1, true } }, 'Dragon\'s Aery (X 82, Z 42)', 'abjurations', { 154, 'qm_fafnir', { 82.326, 6.870, 42.042, 0.000 } }, 'Nidhogg', 'hard' },
        { 'Adamantoise', 45, { { xi.item.CLUMP_OF_BLUE_PONDWEED, 1, true } }, 'Valley of Sorrows (X 1, Z -36)', 'Sipar, Heavy Cuirass', { 128, 'qm_adamantoise', { 0.895, 0.019, -35.588, 0.000 } }, 'Adamantoise', 'mages' },
        { 'Aspidochelone', 90, { { xi.item.CLUMP_OF_RED_PONDWEED, 1, true } }, 'Valley of Sorrows (X 1, Z -36)', 'Sipar, Heavy Cuirass, abjurations', { 128, 'qm_adamantoise', { 0.895, 0.019, -35.588, 0.000 } }, 'Aspidochelone', 'mages' },
        { 'Behemoth', 45, { { xi.item.BEASTLY_SHANK, 1, true } }, 'Behemoth\'s Dominion (X -269, Z 74)', 'Thundercloud, Comet Tail', { 127, 'qm_behemoth', { -269.350, -19.778, 74.269, 0.000 } }, 'Behemoth' },
        { 'King Behemoth', 120, { { xi.item.SAVORY_SHANK, 1, true } }, 'Behemoth\'s Dominion (X -269, Z 74)', 'Pixie Earring, Defending Ring, abjurations', { 127, 'qm_behemoth', { -269.350, -19.778, 74.269, 0.000 } }, 'King_Behemoth', 'hard' },
    } },
    { title = 'Sky', tag = 'ROTZ', stock =
    {
        { 'Genbu', 45, { { xi.item.GEM_OF_THE_NORTH, 1, true }, { xi.item.WINTERSTONE, 1, true } }, 'Ru\'Aun Gardens (X 254, Z 517)', 'Arctic Wind, Genbu\'s Shield, Genbu\'s Kabuto, abjurations', { 130, 'qm1', { 253.992, -70.019, 517.001, 0.000 } }, 'Genbu' },
        { 'Seiryu', 45, { { xi.item.GEM_OF_THE_EAST, 1, true }, { xi.item.SPRINGSTONE, 1, true } }, 'Ru\'Aun Gardens (X 569, Z -82)', 'East Wind, Seiryu\'s Sword, Seiryu\'s Kote, abjurations', { 130, 'qm2', { 569.416, -70.019, -82.270, 0.000 } }, 'Seiryu' },
        { 'Byakko', 45, { { xi.item.GEM_OF_THE_WEST, 1, true }, { xi.item.AUTUMNSTONE, 1, true } }, 'Ru\'Aun Gardens (X -411, Z 400)', 'Zephyr, Byakko\'s Axe, Byakko\'s Haidate, abjurations', { 130, 'qm3', { -411.208, -70.019, 400.170, 0.000 } }, 'Byakko' },
        { 'Suzaku', 45, { { xi.item.GEM_OF_THE_SOUTH, 1, true }, { xi.item.SUMMERSTONE, 1, true } }, 'Ru\'Aun Gardens (X -511, Z -269)', 'Antarctic Wind, Suzaku\'s Sune-ate, Suzaku\'s Scythe, abjurations', { 130, 'qm4', { -510.641, -70.019, -269.123, 0.000 } }, 'Suzaku' },
        { 'Kirin', 150, { { xi.item.SEAL_OF_GENBU, 1, true }, { xi.item.SEAL_OF_SEIRYU, 1, true }, { xi.item.SEAL_OF_BYAKKO, 1, true }, { xi.item.SEAL_OF_SUZAKU, 1, true } }, 'Shrine of Ru\'Avitau (X -79, Z 0)', 'Kirin\'s Pole, Kirin\'s Osode, abjurations', { 178, 'qm2', { -79.066, 32.574, 0.000, 0.000 } }, 'Kirin', 'hard' },
        { 'Ullikummi', 15, { { xi.item.CHUNK_OF_DIORITE, 1, true } }, 'Shrine of Ru\'Avitau (X 740, Z -580)', 'Ulfhedinn Axe, abjurations', { 178, 'qm3', { 740.000, -99.924, -580.000, 0.000 } }, 'Ullikummi' },
        { 'Olla Grande', 15, { { xi.item.FLASK_OF_ROMAEVE_SPRING_WATER, 1, true } }, 'Shrine of Ru\'Avitau (X 850, Z 90)', 'Skofnung, abjurations', { 178, 'qm1', { 849.743, 0.000, 90.460, 0.000 } }, 'Olla_Grande' },
    } },
    { title = 'Sea', tag = 'COP', stock =
    {
        { 'Ix\'aern', 20, { { xi.item.HIGH_QUALITY_AERN_ORGAN, 3 } }, 'Grand Palace of Hu\'Xzoi, one of 2 spots', 'Vice of Antipathy', { 34, 'qm_ixaern_mnk', { 460.000, 0.000, 540.000, 128.000 } }, 'Ixaern_MNK' },
        { 'Jailer of Fortitude', 30, { { xi.item.GHRAH_M_CHIP, 12 } }, 'Garden of Ru\'Hmet, one of 5 spots', 'Fortitude Axe, Fortitude Torque', { 35, 'qm_jailer_of_fortitude', { -260.000, 0.000, 45.000, 192.000 } }, 'Jailer_of_Fortitude', 'mages' },
        { 'Jailer of Faith', 30, { { xi.item.HIGH_QUALITY_EUVHI_ORGAN, 1 } }, 'Garden of Ru\'Hmet, one of 5 spots', 'Faith Baghnakhs, Faith Torque', { 35, 'qm_jailer_of_faith', { -580.000, 0.000, -645.000, 64.000 } }, 'Jailer_of_Faith' },
        { 'Jailer of Hope', 75, { { xi.item.FIRST_VIRTUE, 1 }, { xi.item.DEED_OF_PLACIDITY, 1 }, { xi.item.HIGH_QUALITY_PHUABO_ORGAN, 1 } }, 'Al\'Taieu (X -693, Z -62)', 'Hope Staff, Hope Torque', { 33, 'qm_jailer_of_hope', { -693.430, -1.696, -62.040, 0.000 } }, 'Jailer_of_Hope', 'hard' },
        { 'Jailer of Justice', 75, { { xi.item.SECOND_VIRTUE, 1 }, { xi.item.DEED_OF_MODERATION, 1 }, { xi.item.HIGH_QUALITY_XZOMIT_ORGAN, 1 } }, 'Al\'Taieu (X -278, Z -463)', 'Justice Sword, Justice Torque', { 33, 'qm_jailer_of_justice', { -278.387, 0.000, -463.111, 0.000 } }, 'Jailer_of_Justice', 'hard' },
        { 'Jailer of Prudence', 75, { { xi.item.THIRD_VIRTUE, 1 }, { xi.item.DEED_OF_SENSIBILITY, 1 }, { xi.item.HIGH_QUALITY_HPEMDE_ORGAN, 1 } }, 'Al\'Taieu (X 707, Z 22)', 'Prudence Rod, Prudence Torque', { 33, 'qm_jailer_of_prudence', { 706.881, -1.037, 22.059, 0.000 } }, 'Jailer_of_Prudence', 'hard' },
        { 'Jailer of Love', 240, { { xi.item.FOURTH_VIRTUE, 1 }, { xi.item.FIFTH_VIRTUE, 1 }, { xi.item.SIXTH_VIRTUE, 1 } }, 'Al\'Taieu (X 432, Z -604)', 'Love Halberd, Love Torque', { 33, 'qm_jailer_of_love', { 431.522, -0.912, -603.503, 0.000 } }, 'Jailer_of_Love', 'more' },
    } },
    { title = 'Zeni NMs, tier 1', tag = 'TOAU', stock =
    {
        { 'Vulpangue', 15, { { xi.item.HELLCAGE_BUTTERFLY, 1, true } }, 'Wajaom Woodlands (X -696, Z -127)', 'Karura Hachigane, Sylphid Epee', { 51, 'qm1', { -695.558, -7.500, -126.721, 252.000 } }, 'Vulpangue' },
        { 'Chamrosh', 15, { { xi.item.JUG_OF_FLORAL_NECTAR, 1, true } }, 'Mamook (X 209, Z -285)', 'Erato\'s Cape, Dragoon\'s Earring', { 65, 'qm1', { 208.856, 14.878, -285.450, 124.000 } }, 'Chamrosh' },
        { 'Cheese Hoarder Gigiroon', 15, { { xi.item.WEDGE_OF_RODENT_CHEESE, 1, true } }, 'Alzadaal Undersea Ruins (X -185, Z 20)', 'Armadillo Cuisses, Beast Slayer', { 72, 'qm_cheese_hoarder_gigiroon', { -184.600, -8.398, 20.000, 0.000 } }, 'Cheese_Hoarder_Gigiroon' },
        { 'Brass Borer', 15, { { xi.item.CLUMP_OF_SHADELEAVES, 1, true } }, 'Mount Zhayolm (X 403, Z 122)', 'Ritterhentzes, Lion Tamer', { 61, 'qm1', { 402.600, -27.513, 121.544, 162.000 } }, 'Brass_Borer' },
        { 'Claret', 15, { { xi.item.BEAKER_OF_PECTIN, 1, true } }, 'Mount Zhayolm (X 501, Z 53)', 'Kerykeion, Almah Torque', { 61, 'qm2', { 501.415, -8.768, 52.986, 238.000 } }, 'Claret' },
        { 'Ob', 15, { { xi.item.FLASK_OF_COG_LUBRICANT, 1, true } }, 'Alzadaal Undersea Ruins (X 549, Z -140)', 'Guignol Earring', { 72, 'qm_ob', { 548.991, 0.000, -139.976, 126.000 } }, 'Ob' },
        { 'Velionis', 15, { { xi.item.GOLDEN_TEETH, 1, true } }, 'Arrapago Reef (X 313, Z 26)', 'White Joker, Corsair\'s Belt', { 54, 'qm2', { 313.172, -3.602, 26.211, 0.000 } }, 'Velionis' },
        { 'Chigre', 15, { { xi.item.BOTTLE_OF_SPOILT_BLOOD, 1, true } }, 'Aydeewa Subterrane (X -218, Z 14)', 'Insect Ring, Blood Ring', { 68, 'qm3', { -217.510, 35.363, 13.689, 0.000 } }, 'Chigre' },
        { 'Lil\' Apkallu', 15, { { xi.item.GREENLING, 1, true } }, 'Arrapago Reef (X 491, Z 167)', 'Numerist Pumps, Hakke Habaki', { 54, 'qm1', { 490.819, -2.370, 167.028, 0.000 } }, 'Lil_Apkallu' },
    } },
    { title = 'Zeni NMs, tier 2', tag = 'TOAU', stock =
    {
        { 'Iriz Ima', 30, { { xi.item.BUNCH_OF_SENORITA_PAMAMAS, 1, true } }, 'Wajaom Woodlands (X 257, Z 121)', 'Ferrara, Avocat Pigaches', { 51, 'qm2', { 257.462, -23.433, 120.741, 187.000 } }, 'Iriz_Ima' },
        { 'Lividroot Amooshah', 30, { { xi.item.JAR_OF_OILY_BLOOD, 1, true } }, 'Bhaflau Thickets (X 331, Z 183)', 'Nobushi Kyahan, Reikyo Hairpin', { 52, 'qm1', { 331.456, -10.000, 182.845, 104.000 } }, 'Lividroot_Amooshah' },
        { 'Iriri Samariri', 30, { { xi.item.STRAND_OF_SAMARIRI_CORPSEHAIR, 1, true } }, 'Mamook (X -119, Z -79)', 'Toad Mittens, Paddock Trousers', { 65, 'qm2', { -119.000, 7.100, -79.000, 192.000 } }, 'Iriri_Samariri' },
        { 'Anantaboga', 30, { { xi.item.SLAB_OF_RAW_BUFFALO, 1, true } }, 'Mount Zhayolm (X -364, Z 362)', 'Trilling Dagger, Hacchonenbutsu Dangozashi', { 61, 'qm3', { -363.610, -14.000, 361.898, 89.000 } }, 'Anantaboga' },
        { 'Dextrose', 30, { { xi.item.PINCH_OF_GRANULATED_SUGAR, 1, true } }, 'Halvung (X -140, Z 464)', 'Achilles Spear, Ruby Seraweels', { 62, 'qm2', { -140.350, 10.222, 464.194, 95.000 } }, 'Dextrose' },
        { 'Reacton', 30, { { xi.item.LUMP_OF_BONE_CHARCOAL, 1, true } }, 'Halvung (X 19, Z 216)', 'Magic Strap, Reacton Arm', { 62, 'qm3', { 19.145, -9.780, 216.458, 32.000 } }, 'Reacton' },
        { 'Wulgaru', 30, { { xi.item.OPALUS_GEM, 1, true } }, 'Alzadaal Undersea Ruins (X -20, Z 207)', 'Riot Shield, Hissho Hachimaki', { 72, 'qm_wulgaru', { -20.081, -3.949, 206.628, 0.000 } }, 'Wulgaru' },
        { 'Zareehkl the Jubilant', 30, { { xi.item.MERROW_NO_11_MOLTING, 1, true } }, 'Arrapago Reef (X 178, Z 181)', 'Zareehkl Scythe, Zareehkl Jambiya', { 54, 'qm3', { 177.644, -4.668, 181.400, 0.000 } }, 'Zareehkl_the_Jubilant' },
        { 'Verdelet', 30, { { xi.item.MINT_DROP, 1, true } }, 'Caedarva Mire (X 418, Z -74)', 'Solitaire Cape, Muse Tariqah', { 79, 'qm1', { 417.795, -19.631, -74.338, 0.000 } }, 'Verdelet' },
    } },
    { title = 'Zeni NMs, tier 3', tag = 'TOAU', stock =
    {
        { 'Armed Gears', 45, { { xi.item.BAR_OF_FERRITE, 1, true } }, 'Alzadaal Undersea Ruins (X -20, Z -183)', 'Earth Grip, Thunder Grip, Tomoe, Oracle\'s Gloves, Aurum Sabatons', { 72, 'qm_armed_gears', { -19.957, -4.000, -182.656, 0.000 } }, 'Armed_Gears' },
        { 'Gotoh Zha the Redolent', 45, { { xi.item.BAGGED_SHEEP_BOTFLY, 1, true } }, 'Wajaom Woodlands (X -340, Z 675)', 'Water Grip, Light Grip, Naglering, Enkidu\'s Mittens, Aurum Cuisses', { 51, 'qm3', { -339.551, -31.525, 675.203, 186.000 } }, 'Gotoh_Zha_the_Redolent' },
        { 'Dea', 45, { { xi.item.OLZHIRYAN_CACTUS_PADDLE, 1, true } }, 'Bhaflau Thickets (X -32, Z 485)', 'Fire Grip, Dark Grip, Cletine, Enkidu\'s Subligar, Oracle\'s Pigaches', { 52, 'qm2', { -32.405, -32.529, 484.546, 208.000 } }, 'Dea' },
        { 'Nosferatu', 45, { { xi.item.VIAL_OF_PURE_BLOOD, 1, true } }, 'Aydeewa Subterrane (X -199, Z -62)', 'Earth Grip, Wind Grip, Labrys, Aurum Gauntlets, Enkidu\'s Leggings', { 68, 'qm1', { -199.448, 8.760, -61.712, 198.000 } }, 'Nosferatu' },
        { 'Khromasoul Bhurborlor', 45, { { xi.item.VINEGAR_PIE, 1, true } }, 'Mount Zhayolm (X 88, Z 72)', 'Ice Grip, Dark Grip, Simba Buckler, Oracle\'s Gloves, Enkidu\'s Subligar', { 61, 'qm4', { 88.290, -21.999, 71.916, 128.000 } }, 'Khromasoul_Bhurborlor' },
        { 'Achamoth', 45, { { xi.item.JAR_OF_ROCK_JUICE, 1, true } }, 'Halvung (X -34, Z 339)', 'Ice Grip, Thunder Grip, Organics, Aurum Sabatons, Oracle\'s Braconi', { 62, 'qm4', { -34.486, 9.999, 339.257, 250.000 } }, 'Achamoth' },
        { 'Mahjlaef the Paintorn', 45, { { xi.item.BOUND_EXORCISM_TREATISE, 1, true } }, 'Caedarva Mire (X 697, Z 526)', 'Fire Grip, Thunder Grip, Legion Scutum, Aurum Gauntlets, Oracle\'s Braconi', { 79, 'qm3', { 697.491, -7.000, 526.015, 0.000 } }, 'Mahjlaef_the_Paintorn' },
        { 'Nuhn', 45, { { xi.item.WHOLE_ROSE_SCAMPI, 1, true } }, 'Arrapago Reef (X -453, Z 388)', 'Light Grip, Wind Grip, Oninohocho, Enkidu\'s Mittens, Oracle\'s Pigaches', { 54, 'qm4', { -453.103, -7.308, 387.904, 0.000 } }, 'Nuhn' },
        { 'Experimental Lamia', 45, { { xi.item.CLUMP_OF_MYRRH, 1, true } }, 'Caedarva Mire (X -771, Z 322)', 'Water Grip, Earth Grip, Mekki Shakki, Aurum Cuisses, Enkidu\'s Leggings', { 79, 'qm2', { -771.466, -11.750, 322.087, 0.000 } }, 'Experimental_Lamia' },
    } },
    { title = 'Zeni NMs, the top', tag = 'TOAU', stock =
    {
        { 'Tinnin', 90, { { xi.item.JUG_OF_MONKEY_WINE, 1, true } }, 'Wajaom Woodlands (X 276, Z -695)', 'Enkidu\'s Harness, Enkidu\'s Cap, Oracle\'s Cap, Shusui, Alkalurops, Hachiryu Sune-ate', { 51, 'qm4', { 276.116, -0.085, -694.632, 162.000 } }, 'Tinnin', 'hard' },
        { 'Sarameya', 90, { { xi.item.CHUNK_OF_BUFFALO_CORPSE, 1, true } }, 'Mount Zhayolm (X 323, Z -602)', 'Aurum Armet, Oracle\'s Cap, Oracle\'s Robe, Pachipachio, Foolkiller, Hachiryu Haidate', { 61, 'qm5', { 323.299, -13.999, -601.701, 159.000 } }, 'Sarameya', 'hard' },
        { 'Tyger', 90, { { xi.item.CHUNK_OF_SINGED_BUFFALO, 1, true } }, 'Caedarva Mire (X -756, Z 633)', 'Aurum Armet, Enkidu\'s Cap, Aurum Cuirass, Hachiryu Kote, Enforcer, Antares', { 79, 'qm4', { -756.499, -12.413, 632.740, 0.000 } }, 'Tyger', 'hard' },
        { 'Pandemonium Warden', 300, { { xi.item.PANDEMONIUM_KEY, 1, true } }, 'Aydeewa Subterrane (X 200, Z -140)', 'Hachiryu Haramaki, Nanatsusayanotachi, Shenlongs Baghnakhs, Dorje', { 68, 'qm2', { 200.000, 33.991, -140.000, 70.000 } }, 'Pandemonium_Lamp_Avatar', 'more' },
    } },
    { title = 'Crafted pops', tag = 'COP', stock =
    {
        { 'Goblin Wolfman', 10, { { xi.item.BOTTLE_OF_GOBLIN_DRINK, 1 } }, 'Oldton Movalpolos (X -18, Z -118)', 'Parade Gorget', { 11, 'Scrawled_Writing', { -17.522, 11.791, -118.417, 128.000 } }, 'Goblin_Wolfman' },
        { 'Goblin Collector', 20, { { xi.item.PREMIUM_BAG, 1 } }, 'Newton Movalpolos (X 152, Z 102)', 'Barbarian Mittens', { 12, 'qm_collector', { 152.010, 19.507, 101.512, 0.000 } }, 'Goblin_Collector', 'hard' },
        { 'Gration', 30, { { xi.item.PICAROONS_SHIELD, 1 } }, 'Misareaux Coast (X 114, Z 39)', 'Tatami Shield', { 25, 'qm_gration', { 113.563, -16.302, 38.912, 0.000 } }, 'Gration' },
        { 'Shen', 45, { { xi.item.SHRIMP_LANTERN, 1 } }, 'Bibiki Bay (X -115, Z -725)', 'Reverend Mail', { 4, 'qm_shen', { -115.108, 0.300, -724.664, 0.000 } }, 'Shen', 'hard' },
        { 'Golden-Tongued Culberry', 45, { { xi.item.ODOROUS_KNIFE_P1, 1 } }, 'Pso\'Xja (X -270, Z 257)', 'Uggalepih Pendant', { 9, 'qm_culberry', { -270.063, 31.395, 256.812, 0.000 } }, 'Golden-Tongued_Culberry', 'hard' },
        { 'Geush Urvan', 45, { { xi.item.HAUNTED_MULETA, 1 } }, 'Uleguerand Range (X 576, Z 125)', 'Toreador\'s Cape', { 5, 'qm_geush_urvan', { 575.768, -38.418, 124.751, 0.000 } }, 'Geush_Urvan' },
        { 'Kurrea', 60, { { xi.item.BOWL_OF_ADAMANTOISE_SOUP, 1 } }, 'Lufaise Meadows (X -249, Z 41)', 'Galliard Trousers', { 24, 'qm_kurrea', { -249.320, -16.189, 41.497, 0.000 } }, 'Kurrea' },
    } },
    { title = 'Old world NMs', tag = 'ROTZ', stock =
    {
        { 'Death from Above', 5, { { xi.item.BAG_OF_BEE_LARVAE, 1, true } }, 'Temple of Uggalepih (X 50, Z -71)', 'Hornetneedle', { 159, 'qm7', { 50.273, -1.176, -71.042, 0.000 } }, 'Death_from_Above' },
        { 'Crimson-toothed Pawberry', 10, { { xi.item.OFFERING_TO_UGGALEPIH, 1, true } }, 'Temple of Uggalepih (X -40, Z 29)', 'Carbuncle Mitts', { 159, 'qm_crimson_pawberry', { -39.975, -24.499, 29.037, 0.000 } }, 'Crimson-toothed_Pawberry' },
        { 'Beryl-footed Molberry', 10, { { xi.item.TONBERRY_RATTLE, 1, true } }, 'Temple of Uggalepih (X -60, Z 5)', 'Hototogisu', { 159, 'qm4', { -60.173, -0.937, 5.107, 0.000 } }, 'Beryl-footed_Molberry' },
        { 'Tribunus VII-I', 10, { { xi.item.ANTICAN_TAG, 1, true } }, 'Quicksand Caves (X -50, Z -139)', 'Tungi', { 208, 'qm2', { -49.944, -0.891, -139.485, 0.000 } }, 'Tribunus_VII-I' },
        { 'Sacrificial Goblet', 15, { { xi.item.UGGALEPIH_WHISTLE, 1, true } }, 'Temple of Uggalepih (X 300, Z 258)', 'Charging Shield', { 159, 'qm6', { 300.188, 1.495, 258.202, 0.000 } }, 'Sacrificial_Goblet' },
        { 'Tarasque', 15, { { xi.item.RATTLING_EGG, 1, true } }, 'Ifrit\'s Cauldron (X 126, Z 166)', 'Ascention', { 205, 'qm1', { 125.983, 18.000, 166.093, 0.000 } }, 'Tarasque' },
        { 'Alkyoneus', 15, { { xi.item.MOLDY_BUCKLER, 1, true } }, 'Upper Delkfutt\'s Tower (X -300, Z 20)', 'Mahogany Shield, Alkyoneus\'s Bracelets', { 158, 'qm1', { -300.000, -175.924, 20.000, 0.000 } }, 'Alkyoneus' },
        { 'Pallas', 15, { { xi.item.HOARY_BATTLE_HORN, 1, true } }, 'Upper Delkfutt\'s Tower (X -300, Z 20)', 'Mahogany Shield, Pallas\'s Bracelets', { 158, 'qm2', { -300.000, -159.924, 20.000, 0.000 } }, 'Pallas' },
        { 'Bomb Queen', 20, { { 1186, 1 }, { 1187, 3 } }, 'Ifrit\'s Cauldron (X 19, Z -100)', 'Bomb Queen Ring, Bomb Arm, Avengers', { 205, 'qm2', { 19.395, 23.000, -99.967, 0.000 } }, 'Bomb_Queen', 'hard' },
        { 'Sozu Rogberry', 30, { { xi.item.FLICKERING_LANTERN, 1, true } }, 'Temple of Uggalepih (X 221, Z 260)', 'Thief\'s Knife', { 159, 'qm_sozu_rogberry', { 220.570, -8.691, 259.923, 0.000 } }, 'Sozu_Rogberry' },
        { 'Hakutaku', 45, { { xi.item.HAKUTAKU_EYE_CLUSTER, 1 } }, 'Den of Rancor (X 26, Z -310)', 'Optical Hat', { 160, 'qm_hakutaku', { 26.024, 23.037, -309.989, 0.000 } }, 'Hakutaku', 'hard' },
    } },
    { title = 'More NMs', tag = 'COP', stock =
    {
        { 'Unstable Cluster', 10, { { xi.item.POT_OF_CLUSTERED_TAR, 1, true } }, 'Riverne Site B01 (X 310, Z -706)', 'Soboro Sukehiro, Cluster Arm', { 29, 'qm_unstable_cluster', { 309.500, -1.500, -706.500, 0.000 } }, 'Unstable_Cluster' },
        { 'Bugbear Matman', 15, { { xi.item.AIR_TANK, 1, true } }, 'Newton Movalpolos (X 125, Z -61)', 'Rutter Sabatons', { 12, 'Moblin_Showman', { 124.544, 19.988, -60.670, 0.000 } }, 'Bugbear_Matman' },
    } },
    { title = 'More NMs', tag = 'TOAU', stock =
    {
        { 'Big Bomb', 15, { { xi.item.SMOKE_FILLED_FLASK, 1, true } }, 'Halvung (X -234, Z 287)', 'Horrent Mace, Fire Bomblet', { 62, 'qm1', { -233.830, 13.613, 286.714, 0.000 } }, 'Big_Bomb' },
    } },
    { title = 'More NMs', tag = 'WOTG', stock =
    {
        { 'Vulkodlac', 20, { { xi.item.JAR_OF_GNOLE_PELLETS, 1, true } }, 'Jugner Forest [S] (X 11, Z -510)', 'Sothic Rope', { 82, 'qm1', { 10.949, -12.659, -510.149, 0.000 } }, 'Vulkodlac' },
        { 'Bloodlapper', 20, { { xi.item.JAR_OF_GNAT_PELLETS, 1, true } }, 'Meriphataud Mountains [S] (X 758, Z -449)', 'Vicious Mufflers', { 97, 'qm1', { 758.242, -17.106, -448.821, 0.000 } }, 'Bloodlapper' },
        { 'Kinepikwa', 20, { { xi.item.JAR_OF_PEISTE_PELLETS, 1, true } }, 'Pashhow Marshlands [S] (X -105, Z -256)', 'Poison Taster\'s Cape', { 90, 'qm1', { -105.147, 24.999, -255.986, 0.000 } }, 'Kinepikwa' },
    } },
}
