-- Dungeons: your settings. Change a number, then press STOP and PLAY in the launcher. This file is kept on updates.
return
{
    minLevel = 70,     -- lowest level that may go in
    health   = 1.0,    -- how much health the enemies have: 0.8 = shorter fights, 1.2 = longer
    damage   = 1.0,    -- how hard they hit: 0.8 = softer, 1.2 = harder
    payTimes = 1,      -- all coins, times this
    allTiers = false,  -- true: Heroic and Mythic are open from the start
    crystals = true,   -- crystals along the way to the next fight: true or false
    tankHelp = 25,     -- extra Enmity for a Paladin while inside (0 = none)
    grip     = 1.2,    -- how far enemies prefer your tank (Paladin, Rune Fencer, Ninja or Warrior) over the others (0 = off)
    mythics  = true,   -- mythic weapons in the coin shop: true or false
    popPrice = 1.0,    -- the prices of the pop items, times this: 0.5 = half, 2 = double
    mythicPrice = 1500, -- coins for one of them (a clear pays 15, 30 or 50)
}
