# Messengers of Truth: a brief for designing the dungeon's maps

> **Replaced by Evergrove** (the designer, 2026-12-24: "yes the dungeon demo will be replaced by the evergrove"). No maps are
> to be made from this brief; it is kept as history. See `docs/dungeon_demo_beat_chart.md`.

I'm making a turn-based tactical RPG in Godot, and I want ideas for the maps of a short dungeon. This brief covers what the
game is, how it looks, what a map can hold, and my plan for the dungeon so far. I draw the maps myself; I'm after layouts,
ideas and things I haven't thought of.

## The game in a few lines

- **Fights:** a party of four, turn-based, on a square grid. Positioning matters as much as damage: height, cover, shoves,
  the elements, light and darkness.
- **Between fights:** the party explores maps in real time. They walk, talk to people, find clues and secrets, sneak past
  guards, break walls, pick and hack locks, and rest.
- **Fights happen on the map's own ground.** When a fight breaks out on a map, the battle board is the very tiles the
  party was walking on. When it ends, they walk on from where they stood. So every place a fight can start also has to
  work as a tactical board.
- **Stealth is real-time on maps:**
  - Guards walk beats, have cones of sight and run errands.
  - Lamps make you visible from further off, and the dark hides you.
  - The party has disguises, distractions, takedowns and hiding spots.
  - Being caught starts a fight on the spot, guards and party on the tiles they stood on.
  - An alarm brings more guards later.
- **Tone and setting:** dark fantasy drawn from Greek myth, with an occult edge.
  - Magic comes through "gates", and the gods' and titans' names are everywhere (Mnemosyne, Lethe, Demeter).
  - The planned boss is Erysichthon, the king Demeter cursed with a hunger nothing fills.

## How it looks

**Camera:** the camera looks straight down at a square grid. It is not isometric and never rotates. Like classic top-down
RPGs (the 2D Zeldas, Stardew Valley, old JRPGs), it has a three-quarter lean:

- **The ground** is drawn as if seen from directly above.
- **People and things** stand upright and are seen from the front or side. Characters are upright figures about 1.3
  tiles tall, facing left or right.
- **Walls** are drawn lifted, about three-quarters of a tile tall, showing their south-facing front. Raised ground (a
  ledge, a terrace, a walkway) is lifted half as much.
- **Behind a wall:** anyone standing just north of a wall shows through a see-through cut-out, so nobody is lost behind one.
- **Roofs:** a room under a roof keeps it on while nobody is inside. The roof fades away when the party walks in.
- **Layers:** arches, balconies and tree crowns are drawn in front of everybody. A distant backdrop (the town far below
  the map) shows past the map's edges and through any gaps, with a little parallax.
- **Doors** are as tall as the walls. A door in an east-west wall faces the camera; one in a north-south wall is seen edge on.

**Art style:** hand-drawn, with inked outlines and flat or softly painted colour. The characters have a clean, slightly anime
look. Each tile is 256 pixels. The tiles so far:

- wooden planks;
- cracked grey flagstones and mossy green stone;
- grass and water;
- dark sewer walls with a round barred grate;
- barrels, standing or lying on their side;
- torches on walls and on stands.

**Light is a big part of the look and the rules:**

- **Time of day:** dusk and night are common, with street lamps, lamps hung on walls and torches.
- **Darkness is a rule:** anyone standing in the dark can't be seen, except by Cyrus, who sees in it.
- **Fog of war:**
  - Unexplored places are covered in a soft fog until seen.
  - Stepping into a room shows the whole room.
  - What lies behind a cracked wall is not drawn at all, as if nothing were there, until the wall is broken.
- **Weather and hours:**
  - The weather changes and has effects, both rule effects and things to see. It includes rain, fog, snow, wind,
    sandstorms and thunderstorms.
  - Time passes on a clock.
  - Effects like rain show only under the open sky, never indoors.

## What a map can hold

These are the building blocks a map can use today. Movement goes eight ways, diagonals included. A character walks about 6
tiles a turn. Most ranged moves need a clear line of sight.

| Tile or thing | What it does |
| --- | --- |
| Floor | Walkable |
| Wall | Blocks walking and sight. Standing beside anything that blocks sight counts as cover |
| Raised ground | Blocks walking except where you can climb up. Gives height: you see and shoot down from it, and people can be shoved off its edge |
| See-through blockers (a water channel, a railing) | Block walking, but not sight or shots |
| Barrels and other standing things | Block walking and sight. They can be broken, and some explode (a Gale Urn throws whoever the blast catches) |
| Costly ground (mud, deep snow, tar round a cauldron) | Costs double to walk through |
| Breakable walls and doors | Have health in a fight. On a map they break at one blow, but only by the right person, spell or item. A cracked wall can hide a whole secret area |
| Doors | Shut doors block sight; open ones don't. Some open only from one side. A door can lead to another map |
| Ladders | Let anyone climb onto high ground. Cyrus can climb anywhere |
| Small gaps (grates) | Only something tiny can pass, such as Alithia's familiar (a rat by default) |
| Water | Drawn with ripples and reflections, and people wade in it. Its rules are still being planned: it should soak and slow |
| Hiding spots, traps, hidden marks | Hiding spots for sneaking. Magic traps, some concealed. Marks only seen in the dark (by Cyrus) or only in light |
| Rest spots | A short rest, once a day |
| Guards and roamers | Guards walk beats and can have shifts by the hour. Roamers start a fight on contact |
| Ways out | Enemies who lose their nerve run for these and escape |
| Arrival points | Late arrivals can join a fight a few rounds in, such as reinforcements an alarm brought |

**Sizes:** most creatures take one tile. Small and Tiny ones share tiles. A Large creature covers 2 x 2 tiles and an
Enormous one 4 x 4. The boss is Enormous, so his arena needs wide open ground.

**Things that can change with what the player did** (flags): any object or enemy on a map, or any enemy in a fight, can
appear only if something happened earlier, or only if it didn't. For example, bribed sellswords come back on your side, or
an alarm brings two more guards.

**A good fight area** has:

- cover;
- one or two chokepoints;
- more than one way in;
- some height;
- edges or hard things to shove people off or into;
- places where late arrivals and fleeing enemies come and go.

## The party

- **Cyrus:** a sly cat-folk rogue.
  - He is the only one who can creep unseen in stealth.
  - He sees in the dark and climbs anywhere.
  - He fights with a gun and knives.
- **Alithia:** a proud cleric.
  - She heals and protects.
  - She makes light (Daylight, Votive Flame, and Beckoning Light, which lures guards to a spot).
  - She has a familiar to scout with.
- **Prometheus:** a messy scholar-mage.
  - His spells include Grease, Wall of Stone, Shrink, swapping places, Dancing Lights, Flare and Invisibility.
  - He hacks locks and wards through a card-game minigame.
- **Enfina:** a trained city guard and heavy fighter.
  - She fights with fire.
  - She breaks walls, barrels and doors, charges through crowds, and throws allies and objects.

## The dungeon: the plan so far

This is a first draft and most of it is still open. The town (map 0) is already built. **Maps 1-5 are what I want ideas
for**, plus the boss arena (map 6).

### What it is for

- It is a demo of 35-45 minutes, about 10 of them before the first fight.
- It's for portfolio viewers (a recruiter at a games studio playing for 10-45 minutes) and for my D&D group as the first
  playtesters.
- It should show six things well, not twenty briefly.

### Three rules for every map

1. **More than one way through.** On every map the player can talk, sneak, break, hack or fight, at least two of these
   each time, and all four in the town.
2. **The place explains the system.** Each map's idea comes from what the place is: a flooded cistern is about water. Never
   "here is the room for X".
3. **What you did comes with you.** At least three choices change something later.

### The maps

| # | Map | Its idea | The player's choices | Fights | Minutes |
| --- | --- | --- | --- | --- | --- |
| 0 | The town at dusk (built) | Getting in without being seen | Talk or bribe at the gate, the secret way through a cracked wall, or fight the gate | 0-1 | 8-10 |
| 1 | The gatehouse cellars | High ground, and people who can be paid | Bribe, break their nerve, or fight; ambush them from the secret way | 1 | 5-7 |
| 2 | The cistern | Water changes everything | Fight in the water, or drain it first and lose the cover it gives | 1 | 6-8 |
| 3 | The lower chapel | What you cannot see | Creep through in the dark, or bring light and fight what it shows | 0-1 | 6-8 |
| 4 | The quiet room | A breath, and the party talking | Rest here or push on (the only rest before the boss) | 0 | 2-3 |
| 5 | The storehouse (optional) | Everything breaks | A shortcut through a thin wall, or the long way past barrels and bombers | 0-1 | 4-6 |
| 6 | The boss | The fight the rest prepared for | What came with you from maps 0-5 | 1 | 8-12 |

### Map by map

- **0, the town at dusk:**
  - Street lamps light the streets and the dark hides the rest.
  - A guarded gate leads down. A cracked wall hides a secret path past the gatehouse; a clue in town (a mark only Cyrus
    sees in the dark) points to it.
  - Fighting at the gate raises the alarm.
  - A locked, warded door that Prometheus can hack is optional.
- **1, the gatehouse cellars:**
  - A low hall with a raised walkway round it, held by sellswords and archers on the walkway.
  - The lesson is height and shoving people off edges.
  - The sellswords fight for money. They can be bought off, broken until they surrender, or parleyed with before the fight.
  - Coming in by the secret way lets the party ambush them from behind.
  - If the alarm went up, two more arrive in the second round.
- **2, the cistern:**
  - Knee-deep water with stone islands and a sluice gate.
  - Gnawers attack from the water. They are undead rats that hunt as a pack: they wait for each other, then all go in.
  - Opening the sluice first (a lever, or Enfina breaking it) means fighting on dry stone.
  - Grease on the islands can be set alight.
- **3, the lower chapel:**
  - An old chapel of a holy order, its lamps out.
  - Cyrus can lead the party through in the dark: the others wait, then he calls them over.
  - Bringing light shows what waits there, phantom soldiers or an illusion, and the fight is on.
  - The enemies hunt in the dark: they remember where someone went into it, and follow them in.
- **4, the quiet room:**
  - A rest spot and the party's conversations.
  - With only one rest before the boss, how much was spent in maps 0-3 matters.
- **5, the storehouse (optional):**
  - Barrels, crates and cauldrons, and a thin wall into the boss's room.
  - Breaking the wall is a shortcut.
  - The long way passes bombers and an alchemist who use what's in their pockets, among exploding urns and cauldrons
    that make the ground around them costly.
- **6, the boss:**
  - The planned boss is Erysichthon, an Enormous beast who devours. He eats health, spells and items, swallows people
    whole, and has a belly that gives everything back when broken.
  - His arena is a felled sacred grove of Demeter. He eats from the sacred trees, and rat-like Gnawers crawl out of the
    trees as the fight goes on.

### Threads: what comes with you

| Thread | Set where | Felt where |
| --- | --- | --- |
| The alarm | 0, fighting at the gate | 1 (reinforcements), and guards at the way out |
| The secret way | 0, the cracked wall | 1 (an ambush), and the gatehouse never knows |
| The sellswords | 1, bribed or spared | 6: they hold a door, or come back for more money (not decided) |
| The sluice | 2, opened or not | 6: a flooded or dry edge to the arena |
| What was in the storehouse | 5 | 6: one thing that makes a phase of the boss easier |

### Still open

- The hook: why the party goes below, and who sends them. The story is mine to write, but suggestions are welcome.
- Whether the boss stays Erysichthon.
- The party's level.
- Whether all six things stay.
- Whether map 5 is in.
- Whether the card-game hack is in the town.

## What I'd like from you

For each map (1-5, and ideas for the boss arena), I'd like:

1. **A layout as a text grid**, one character per tile.
   - My map editor paints these letters straight in:
     - `#` wall
     - `T` wall with a torch
     - `b` standing barrel
     - `o` barrel on its side
     - `r` raised ground
     - `.` floor
   - Use other letters for what I place by hand, with a legend, for example:
     - `D` door
     - `L` ladder
     - `w` water
     - `g` grate
     - `H` hiding spot
     - `R` rest spot
     - `P` where the party enters
     - `X` the way on
     - `G` guard
     - `E` an enemy's start
     - `!` a secret or hidden mark
   - Fight areas of roughly 12-20 tiles across work well. The boss needs more room.
2. **How it plays:** the routes through it (talk, sneak, break, hack, fight), where the fight happens and how it unfolds,
   and how the first minute teaches the map's idea without a tutorial screen.
3. **Secrets and threads:** what can be found, and how the threads above change the map.
4. **A note on anything that would need a new rule or system**, so I know what's buildable today and what isn't.
