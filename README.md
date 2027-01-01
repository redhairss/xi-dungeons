# Dungeons for XI: Forever Offline (public test)

Eight private dungeons for you and your squad, in places nothing else in the game uses. Each run is your own copy, with four groups of enemies and three bosses. Three difficulties, and coins that buy pop items and mythic weapons.

> Version 0.8.0, tested on XI: Forever Offline v0.5.9, v0.5.10. Played live by one player with one squad at level 75. New in 0.7.0: the Rimehollow and the Whispering Maze were cleared live on Normal, the Sealed Menagerie was played live up to its first boss. Everything else in the three new dungeons, Heroic and Mythic too, is only tested with bots.

**This is a public test, and the players decide where it goes.** The difficulties are a first try, balanced around a single squad. Your reports set the numbers, for these eight dungeons and for the ones that come after them. How much more gets made depends on whether people play it. See **Help shape it** below. Back up your world before you turn it on.

## How it works

- Level 70 or higher. Talk to the **Dungeon Guide** in Ru'Lude Gardens, or type `!dungeon` in a city.
- Your squad comes along. You have 45 minutes.
- Each fight opens the way to the next one.
- After each won fight, everybody is healed on the way to the next one, and anyone who is down is offered a Raise.
- If everybody falls, you are all offered a Raise and only that fight starts over. Don't go to your home point. Falling costs no experience in there.
- **Finding the way** needs no add-on. **The Scout** walks ahead of you to the next turn and waits there, and **crystals** called "This way" mark the path in between. They vanish as you pass them. The chat also says how far and which way.
- Lost, or no time to walk? Click the Scout or any crystal, or type `!dungeon next`, and your squad is taken to the next fight. If you get no closer for half a minute, the chat reminds you.
- Squad mates who stay behind on the way are brought back to you after a few seconds.
- Enemies stay on your tank (Paladin, Rune Fencer, Ninja or Warrior) while they are within the tank's reach.
- `!dungeon leave` takes you out.

## Three difficulties

You pick one when you go in. Clearing a dungeon opens the next difficulty of that dungeon, for the player who starts the run.

| | Normal | Heroic | Mythic |
|---|---|---|---|
| Opens after | level 70 | a Normal clear | a Heroic clear |
| Groups | three or four enemies | one more, and a leader with a trick | two more, and a leader with two tricks |
| Bosses | their own tricks | one more trick | two more tricks, in pairs, with less time to stop them |
| If everybody falls | that fight starts over, no limit | the 5th time ends the run | the 3rd time ends the run |
| Coins for a clear | 15 | 30 | 50 |
| Rare item | 5% | 8% | 12% |

Enemies also have more health and hit harder with each step.

## The dungeons

| Dungeon | Where | Who lives there |
|---|---|---|
| The Deepvein | Ruhotz Silvermines | a mine that nobody should have dug |
| The Fangpit | Mamool Ja Training Grounds | Mamool Ja recruits and their beast |
| The Emberforge | Lebros Cavern | troll smiths and a burning moth |
| The Drowned Reef | Ilrusi Atoll | a drowned pirate crew and the witch who woke it |
| The Clockwork Vault | Zhayolm Remnants | ancient machines |
| The Rimehollow | Leujaoam Sanctum | demons that froze under the ice, and the marquis who led them |
| The Whispering Maze | Periqia | imps, Qutrub and the Soulflayer that reads your mind |
| The Sealed Menagerie | Arrapago Remnants | escaped test beasts of the old alchemists, and their chimera |

Each has four groups of enemies, two smaller bosses and a last boss.

| What it says | What to do |
|---|---|
| Stun it now! | A big hit is coming: stun the boss, or hit it hard |
| Stun or silence it! | It prays to heal: stun it, silence it, or hit it hard |
| Use magic! / Use weapons! | It is guarded against the other one |
| Heal the tank! | It attacks much faster for a while, then tires |
| Helpers coming! | Kill them, or hold out |
| Berserk! | It hits harder until it falls |
| Break the ice! | One of you is frozen (Marquis Velthaur): attack the crystal with their name on it and break it within 20 seconds, or it bursts and hurts them badly |
| He changes! | Nothing hurts him for 8 seconds: heal up and take his helpers. Then he's back in a second form, harder and faster |

With the Mistglass add-on (0.31.0 or newer) these show as banners, and so does the way to the next fight.

## Dungeon Coins

A full clear pays **15, 30 or 50 coins** by difficulty. Each boss pays its part right away, so a lost run isn't for nothing. Spend them with the Dungeon Guide or `!dungeon shop`:

- **Pop items**: what you trade to a ??? to make a notorious monster appear, always as a complete set. More than 70 monsters: the land kings, Sky, Sea, the Zeni notorious monsters up to Pandemonium Warden, the ones with crafted items and more. 5 to 300 coins. Before you buy, the chat tells you where it is and what gear it can drop.
- **A trip to the monster**: carry its pop items and choose **Travel to a monster** at the guide. It costs a tenth of the item's price and takes you close to the ???, with your squad following a few seconds later. Only to areas you've been to before. Party members standing at the guide can come along for free.
- The level 75 **mythic weapons**, for 1,500 each.

Rather walk? The shop tells you the area and the map square, and `!dungeon where` repeats it for everything you carry.

Some prices have a mark: **(hard)** for a party of 6, **(mages)** when weapons barely hurt it, **(over 6)** when one party is probably not enough. These are estimates.

Monsters of an expansion that is switched off on your server aren't sold. With the Wayfarer add-on (1.9.0 or newer), the HUNTS tab leads you to each of these spots.

The last boss also has a small chance of a rare item.

## Help shape it

**When you're done playing for the day, type `!dungeon report` before you close the game.** One report holds your last 20 runs, won or lost, so you only need to do it once, after your last run. It saves `dungeon-report.txt` in the game's main folder, where the launcher is. Write what worked and what didn't at the top, and attach the file to your post in Discord or under [Issues](https://github.com/redhairss/xi-dungeons/issues).

What your reports are used for:

- **Heroic and Mythic**: how hard enemies hit, how long fights take, and how often a squad may fall.
- **The tricks**: which ones are fun, which are unfair, and which nobody notices.
- **The coins**: whether a clear pays enough for its trouble.
- **The next dungeons**: they start from the numbers that turn out right here.

Lost runs help as much as clears. So do squads without a Paladin, levels 70 to 74, small squads and co-op groups: those are the least tested.

In the file: the dungeon and difficulty, the jobs in your squad, each squad mate's Gambits, how every fight went, who fell to what, and any settings you changed. Jobs only, **no character names**. The names you gave your Gambits sets are in it, so look it over first. The runs are kept until the server stops. In co-op the file lands on the PC that runs the world. Nothing is sent anywhere by itself.

## Install

Close the game first and back up your world.

**From GitHub (easiest)**
1. Launcher > OPTIONS > Mods > **Add from GitHub...**
2. Type `redhairss/xi-dungeons`, press OK, then PLAY.

**With the zip** (don't unzip it)
1. Download `dungeons-<version>.zip` from the [latest release](https://github.com/redhairss/xi-dungeons/releases/latest).
2. Launcher > OPTIONS > Mods > **Add a mod...** and pick the zip.
3. Answer **No** to "Turn it on now?", then press **Turn on** on Dungeons, then PLAY.

**To check it worked**, type `!dungeon` in a city. The menu should open.

**Updates:** press **Check for mod updates** on the same page.

**To remove it**, turn it off on the Mods page. Your coins stay on your character, and what you bought stays yours.

Playing with any mod on takes the shield off hardcore characters. That's the launcher's own rule.

## Settings

`server/modules/dungeons/lua/dungeons_settings.lua`: lowest level, enemy health, enemy damage, coins, all difficulties open from the start, the crystals on or off, how firmly enemies stay on the tank, the price of the pop items, travel to the monsters and what it costs, and mythic weapons on or off with their price. Updates keep this file.

## Known limits

- The last boss of the Drowned Reef has only been fought by test bots since the difficulties were added, on Heroic, and they lost. If you beat it, I'd love that report.
- One squad has tested it live, with Gambits made for these dungeons that stun by themselves. Heroic and Mythic may be much harder for yours: tell me.

## Credits

Idea and testing by Redhairss. Made with help from Claude. Free and open source, GPL-3.0. Runs on XI: Forever Offline and LandSandBoat.
