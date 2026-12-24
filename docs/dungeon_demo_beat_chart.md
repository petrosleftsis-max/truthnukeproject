# A dungeon of hand-made maps - beat chart, draft of 2026-12-04

> **Replaced by Evergrove** (the designer, 2026-12-24: "yes the dungeon demo will be replaced by the evergrove"). Nothing more of
> it is to be built, and its questions no longer wait for an answer. What was built on the way stays: the Town Demo, the threads, the
> doors between maps, water's rules. This is taken to mean the demo planned in this document: the Dungeon Demo already on the title
> screen is left as it is.

A first draft for the designer to tear up: the new dungeon demo, starting from the Town Demo. **Everything here is a
PROPOSAL** - the maps, their order, the fights, the times. The story is left as slots (marked *story slot*): the hook, who is
met, what is found and the factions are the designer's.

## What it is for

- **Who plays it:** a recruiter giving it 10-45 minutes (Larian's combat and systems roles, CD Projekt's quest and open-world
  roles), and the designer's D&D group as its first playtesters.
- **How long:** 35-45 minutes from the town to the boss, about 10 of them before the first fight.
- **Six things shown well, not twenty shown briefly.** A recruiter remembers the three best moments, not the feature list.

**Three rules for every map:**

1. **More than one way through.** Talk, sneak, break, hack or fight - at least two on every map, all four in the town.
2. **The place explains the system.** Each map's idea comes from what the place is (a flooded cistern is about water), never
   "here is the room for X".
3. **What you did comes with you.** At least three choices change something later (below, "Threads").

## The six things it shows

| What | Where it is shown most | Why it earns its place |
| --- | --- | --- |
| Stealth and disguise (guards, errands, the alert) | 0 The town | The game's widest system, and the one most unlike other tactics games |
| Finding things (clues, hidden marks, the cracked wall) | 0 The town | Rewards looking, and sets up a choice later |
| Ending a fight without killing (nerve, bribes, surrender, parley) | 1 The cellars | Quest-design reactivity in the middle of a fight |
| The ground and the elements (water, wading, soaked, fire on grease, the wind) | 2 The cistern | Larian's kind of systemic combat |
| Light and darkness (Cyrus's sight, hunting in the dark, illusions) | 3 The lower chapel | Turns the party's differences into tactics |
| A boss as a designed fight (phases, stagger, parts, devouring) | 6 The boss | The game's deepest single piece of design |

Kept out on purpose, unless the designer wants them: the card-game hack (at most one optional door, see map 0), summons,
the familiar, co-op. Each is good, and each would take minutes the six need.

## The beat chart

| # | Map | Its idea | The player's choices | Fights | Minutes |
| --- | --- | --- | --- | --- | --- |
| 0 | The town at dusk (`TownDemo`) | Getting in without being seen | Three ways in: talk or bribe at the gate, the secret way through the cracked wall, or fight the gate | 0-1 | 8-10 |
| 1 | The gatehouse cellars | High ground, and people who can be paid | Bribe, break their nerve, or fight; ambush from the secret way | 1 | 5-7 |
| 2 | The cistern | Water changes everything | Fight in the water, or drain it first and lose the cover it gives | 1 | 6-8 |
| 3 | The lower chapel | What you cannot see | Creep through in the dark, or bring light and fight what it shows | 0-1 | 6-8 |
| 4 | The quiet room | A breath, and the party talking | Rest here or push on (one short rest in the whole dungeon) | 0 | 2-3 |
| 5 | The storehouse (optional) | Everything breaks | A shortcut through the wall, or the long way past the barrels | 0-1 | 4-6 |
| 6 | The boss | The fight the rest was preparing for | What came with you from 0-5 | 1 | 8-12 |

The total is 35-45 minutes with map 5, 30-40 without it. If it runs long, map 5 goes first, then map 3 becomes a corridor.

## Map by map

### 0 - The town at dusk (`maps/TownDemo.tscn`)

- **Arrive** at the entry point at dusk. The lamps light the streets and the dark hides the rest (HiddenPlaces). *Story slot:*
  who sends the party below, and why tonight.
- **Way in A, the gate:** a guard post with guards on a beat (StealthWatch). Talk past them, bribe them, or put on a disguise
  taken from somewhere in the town.
- **Way in B, the secret:** a clue in town (a note, a `HiddenMark` only Cyrus sees in the dark) points at the cracked wall.
  Enfina, a bomb or a spell breaks it, and the hidden path behind it leads below, past the gatehouse. This uses the
  wall and the hidden places already built.
- **Way in C, force:** fight the gate guards. It works, but the alarm goes up (thread 1).
- **Optional:** a locked door warded with Idols, which Prometheus can hack (the card game), with something useful behind it.
- **Teaches:** how guards see, that lamps make you seen from further off, and that Tab changes who leads.
- **Needs building:** guards and a StealthSetup in the town, two or three people to talk to (*story slot*), and the door to
  the next map pointed at it once the map exists (`DoorElsewhere`: StealthDoor's Leading Elsewhere works, it only has no map yet).

### 1 - The gatehouse cellars

- **Its idea:** a low hall with a raised walkway round it. Sellswords hold it.
- **The fight:** sellswords and hired bows on the walkway. Shoves off the edge, and the foreseen shoves in the aim, are the
  lesson.
- **Not killing:** a sellsword "fights for money" - 50 gold buys them out, and they break at nerve 50 and surrender. A parley
  before the fight is a third way (the lab's `lab_hired_blades_parley` shows how).
- **From the secret way:** the party arrives behind them and opens with an ambush (the surprised and the opener).
- **If the alarm went up:** two more arrive in the second round (`arrives_on_round`).
- **Teaches:** height, shoves, and that enemies can be bargained with.

### 2 - The cistern

- **Its idea:** knee-deep water with stone islands and a sluice gate.
- **The fight:** gnawers that hunt as a pack (they wait for each other, then all go in), from the water.
- **The water's rules, mostly to build:** today Soaked comes only from rain (ice and lightning hurt more, Frozen lasts
  longer), and water in a fight is drawn but changes nothing about walking. This map needs wading that soaks and slows - which
  makes ice and lightning, the party's and the enemies', the danger here. Grease on the islands still burns.
- **The choice:** open the sluice first (a lever, or Enfina breaking it) and fight on dry stone - nobody is soaked, but the
  gnawers no longer come at you from the water, and the islands' grease is all that is left to burn.
- **Teaches:** that the ground is part of every fight.

### 3 - The lower chapel

- **Its idea:** an old chapel of the Holy Order, its lamps out. *Story slot:* what was kept here.
- **Through it unseen:** Cyrus sees in the dark (Cat Eyes) and can lead the others through on Stay Here and Call Party.
- **Or with light:** Alithia's Daylight or Votive Flame, or Prometheus's Dancing Lights or Flare, show what waits there -
  phantom soldiers, or an illusion that is not what it seems - and the fight is on.
- **The enemies:** they hunt in the dark (they remember where someone went into it, and go in after them).
- **Teaches:** light and darkness, and that each of the four is good at something different.

### 4 - The quiet room

- **A rest spot:** one short rest - Meditate, Resuscitate - and the only one before the boss, so how much was spent in
  0-3 matters.
- **The party talks:** one conversation per pair who were in the dungeon together (*story slot*: the designer's writing).
- **Teaches:** that resources are the dungeon's clock.

### 5 - The storehouse (optional)

- **Its idea:** barrels, crates and cauldrons, and a thin wall to the boss's room.
- **The shortcut:** break the wall (Enfina's Breaker, Shoulder Through) and reach the boss early, with something the
  storehouse holds.
- **The long way:** past bombers and an alchemist who use what is in their pockets, among Gale Urns (a blast that throws
  whoever it catches) and Tar Cauldrons (dear ground round them).
- **Teaches:** what breaks, and Weak Points.

### 6 - The boss

- **Who:** Erysichthon, "the hunger that ate itself", has the most finished boss design in the game (phases, a stagger bar,
  parts, devouring, the belly that gives everything back). Using him here may run ahead of the story's own order: *the
  designer's call* - him, or a new boss built on the same systems.
- **The arena:** Demeter's sacred trees, which he eats from.
- **What came with you** (the threads, below) is felt here.

## Threads: what comes with you

| Thread | Set where | Felt where |
| --- | --- | --- |
| 1. The alarm | 0, fighting the gate | 1 (reinforcements), and guards at the way out |
| 2. The secret way | 0, the cracked wall | 1 (an ambush), and the gatehouse never knows |
| 3. The sellswords | 1, bribed or spared | 6: they hold a door, or come back for more money - *the designer's call* |
| 4. The sluice | 2, opened or not | 6: a flooded or dry arena edge |
| 5. What was in the storehouse | 5 | 6: one thing that makes a phase easier |

All of them can be flags (`Campaign.flags`). Conversations read flags already; since 2026-12-04 a fight's spawn can come only
with a flag, never with one, or on the party's side with one (late arrivals too), and anything on a map can be kept only with or
without a flag (an `OnlyWithFlag` node under it).

## How it teaches

No tutorial screens: each map's first minute teaches its idea. The first guard is placed so the player sees his cone before
he sees them; the first fight puts an edge between the party and the sellswords, so a shove is the obvious move; the
cistern's first gnawer comes out of the water. A help line only when somebody is stuck (for example, standing still for a
while in front of the cracked wall).

## What exists, and what needs building

**Exists already:** the six's systems but water's own rules, the Town Demo, Erysichthon and his arena, rest spots, fights
on a map's own ground (the board carried in from the map and back), the flags.
Since 2026-12-04 also: doors between maps (StealthDoor's Leading Elsewhere, built 2026-11-27 - this draft first missed it) and
fights and maps that change with a thread (`SpawnDefinition` "Only with a flag", `OnlyWithFlag`).

**Needs building:**
- Maps 1-5, hand-made by the designer, and their fights.
- Water in a fight: wading that soaks and slows (map 2).
- Guards and people in the town; the conversations (*story slots*).
- How a dungeon of maps is kept: the old `DungeonDefinition` is fights in a row with rests between, not maps. Most likely the
  maps and flags are enough, with a dungeon only for the kit, the rest rules and the spells prepared as it begins.
- Tuning: every fight played and changed, not left at PROPOSAL.

## Playtesting it

- **Who:** the D&D group, then two or three people who have never seen the game.
- **What to watch:** how long each map takes, which way in they chose and why, where they were stuck or confused, which
  fights they lost, what they talked about afterwards.
- **What to keep:** the lab's metrics already write a fight down move by move (`logs_metrics`); a note per playtest of what
  was changed after it. That record is the portfolio's case study.

## Questions for the designer

1. The hook: why the party goes below, and who sends them.
2. The boss: Erysichthon, or someone new?
3. Who is in the party: all four at level 8, as the Town Demo has them?
4. Which of the six to keep, and is anything missing that matters more?
5. Is map 5 in, or kept for later?
6. The card-game hack in the town: in or out?
