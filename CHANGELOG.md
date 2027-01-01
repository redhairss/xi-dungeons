# Changelog

## 0.8.0 (31 December 2026)

- **New fight: Marquis Velthaur**, the last boss of the Rimehollow.
  - **He freezes one of you** in a tall crystal with their name on it, like "Frozen Aldric". Attack it and break it within 20 seconds, or it bursts and hurts them badly (it never kills). It's never the tank or a healer, and a squad mate goes before a player. With fewer than three of you he winds up for a big hit instead.
  - **At half health he changes.** For 8 seconds nothing hurts him while his heralds come (kill them first, they hit hard). Then he's back in another body, with a new attack, and hits harder and faster.
  - **He talks**: at the start, during the fight and at the end.

## 0.7.0 (30 December 2026)

- **Three new dungeons**, which makes eight:
  - **The Rimehollow** (Leujaoam Sanctum): demons that froze under the ice, and the marquis who led them.
  - **The Whispering Maze** (Periqia): imps, Qutrub and the Soulflayer that reads your mind.
  - **The Sealed Menagerie** (Arrapago Remnants): escaped test beasts of the old alchemists, and their chimera.
- Each has four groups, two smaller bosses and a last boss, on Normal, Heroic and Mythic, like the others.
- Two bosses in the Menagerie only use some of their kind's special moves. The rest hit a whole squad of six too hard.
- The last bosses of the Rimehollow and the Menagerie have a little less health and hit softer on Mythic. Test squads of six kept losing to them.

## 0.6.1 (29 December 2026)

- **New: the coin shop says how many you need.** Next to its price a monster can say **(hard)** for 6, **(mages)** when weapons barely hurt it, or **(over 6)** when one party is probably not enough. No mark: 6 should do.
- These are estimates from the monsters' health, defense, healing and helpers in the server's own files. They aren't from fights, so tell us when one is wrong.

## 0.6.0 (29 December 2026)

- **New: the Dungeon Guide can take you to the monster.** Carry its pop items, choose **Travel to a monster**, and for a tenth of the item's price (1 to 30 coins) you land a short walk from its ???. Your squad follows a few seconds later.
- It only goes to areas you've been to before, so Sky and Sea still have to be opened the normal way. You pay when you leave, not before.
- Other players in your party who stand at the guide with you are asked if they want to come. It's free for them.
- When you arrive, the chat tells you which way the ??? is and how far, and warns you if other monsters may be close by.
- **New: map squares.** The shop now says "Dragon's Aery, J-7" instead of numbers. `!dungeon where` tells you the same for everything you carry, wherever you are. No add-on needed.
- The ??? of the Jailers of Fortitude and Faith and of Ix'aern moves. You get every square it can be at, and land near one of them.
- New settings: `travel` (on or off) and `travelPrice` (0.1 = a tenth, 0 = free). Your settings file is kept, and without them it's on at a tenth.

## 0.5.3 (29 December 2026)

- **Works on Forever v0.5.9**, next to v0.5.10. Nothing else changed.
- On v0.5.9 it was tested with bots: a squad cleared the Deepvein on Heroic. The other four dungeons were only checked against that version's files.

## 0.5.2 (29 December 2026)

- **Check for mod updates** in the launcher now finds new versions of Dungeons. On 0.5.1 it couldn't: use **Add from GitHub...** with `redhairss/xi-dungeons` once more to get this version.
- The dungeons are unchanged.

## 0.5.1 (29 December 2026): first public test

- Five dungeons with four groups of enemies and three bosses each.
- **Normal, Heroic and Mythic.** A clear opens the next difficulty of that dungeon and pays 15, 30 or 50 coins.
- Heroic and Mythic groups have a leader with boss tricks.
- A Scout who walks ahead, and crystals along the way, for everybody: no add-on needed.
- Squad mates who stay behind on the way are brought back to you.
- `!dungeon report` saves your runs as a file to post.
- A shop with pop items for more than 70 monsters, and mythic weapons.
