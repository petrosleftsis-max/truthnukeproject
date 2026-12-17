# Changing a place as the story goes (MapChange)

For changes like these: roots breaking through Evergrove after the chapel, a building caving in, a wall coming down, a way opening or
closing, evidence turning up where there was none. You decide what changes, where and when. Nothing here touches a map by itself:
every change is a node you place, and no map has one yet.

Nothing changes because time passes. A change waits on something the party did (a flag, a clue, a fight, a quest), so nobody is
punished for taking their time.

## 1. Add a change

On the map (or its terrain scene, see section 5), add a **MapChange** node under the map's root. In the editor it outlines what
it paints and says what it waits for. Fill in its **When** group. Everything filled in has to hold:

| Field | It comes about once... |
| --- | --- |
| By Flag | the flag is set, for example `roots_spread` (from a conversation, a lever, a quest; see section 7) |
| By Clue | the party knows the clue (its file name in `data/clues/`) |
| By Fight | the fight in that encounter file has been won |
| By Quest | the quest is over: `quest_key`, or `quest_key:ending` for one ending in particular |
| Until Flag | (optional) and stops being so once this flag is set: the change is undone (section 6) |
| By Cue | only in a fight on this ground: at a moment of the fight (section 5) |

## 2. Say what changes

Put these under the MapChange:

| Under it | What it does |
| --- | --- |
| A **TileMap** | Its tiles are painted over the map's own where it has a tile, and only there. Give it the TileSet of the TileMap it paints onto. A tile brings its rules with it (Blocks, Lift, Water, Burns, Health...), so a wall tile blocks, a floor tile opens, a roots tile is whatever its tile says. Paint only the cells that change. |
| A TileMap named **Erase...** (`Erase`, `EraseRubble`...) | Clears the cells it has any tile on, on the TileMap of its TileSet, instead of painting. For decoration that goes. |
| Anything else (a DepthPiece of roots, a LightSource, a Ladder, an Interactable with evidence, a placed fight, a Guard, a sign) | Is there only once the change is. Until then it is not there at all: not drawn, nothing to use, no guard watching. |

And in its **What Changes** group:

| Field | What it does |
| --- | --- |
| Takes Away | Things on the map that go when it comes about: an old door, a roof that falls in, a guard who leaves. |
| Breaks | BreakableWalls and StealthDoors that come down. Each stays broken by its own flag, even if the change is undone. |

When several TileMaps on the map share one TileSet, name your layer as the TileMap it should paint onto (`EraseDecor` to erase on
`Decor`), or give it the meta `paints_on` with the path from your layer to that TileMap.

## 3. How it is seen

If it comes about while the party is on the map, it is seen happening (the **Seen Happening** group):

| Field | What it does |
| --- | --- |
| Shown | The view goes to it and everybody is held until it is over. Untick it and it happens where it is, the view staying put. |
| Seconds | How long the tiles take to change, spreading out from Spreads From. |
| Spreads From | A node where it starts (a Marker2D where the roots burst out). Empty: from its middle. |
| Dust | A puff of dust where each tile changes. |
| Shake | How hard the ground shakes, in pixels. The player's Comfort settings turn it down or off. |
| Sound Slot, Sound | Its sound: the sound bank's `map_change` slot (a stand-in until it is filled), or one of its own. |
| Animation Player, Animation | The artist's own animation, played as it happens. |
| Said | A line in the log. |

What comes fades in, what goes fades out, then the map reads its ground again: walking, climbing, guards' sight and routes, light,
depth, hidden rooms. Arriving on a map where the change has already happened, it is simply so: nothing is shown.

## 4. Nobody stranded

- Anybody standing where the ground no longer lets them stand is moved to the nearest open tile: the party, whoever was told to
  stay, and guards, who then find their way again.
- An EntryPoint the change walls over: the party arrives on the nearest open tile instead.
- To have the tests make sure a place can always be reached, put a **Marker2D** there and add it to the group `must_reach`
  (Node dock, Groups). Do it beside evidence, a lever, the way on. `tests/run.sh mapchange` opens every map with a change and tries
  it in every state: as the flags are, each change the other way round, every change, none. It fails if an entry, a goal, a door to
  elsewhere or a `must_reach` marker cannot be walked to, and it lists any entry that is walled over.

## 5. Fights on the same ground

A fight walked into from the map takes the ground of its encounter's terrain scene. So:

- **The ground** (tiles, DepthPieces of roots, lights, water): put it in a MapChange inside the terrain scene the encounter uses.
  Then fights there have it too. If the map is itself an instance of that terrain, one change does for both.
- **What only exploring has** (evidence, guards, placed fights): put it in a MapChange on the exploration map, waiting on the same
  flag.
- **By Cue**: a change inside the terrain that happens at a moment of the fight. The fight raises these cues:
  `phase:<phase name>` (a boss's phase begins, `phase:Famished`), `fell:<name>`, `staggered:<name>`, `broke:<part>`,
  `swallowed`, `digested`, `ate:<thing>`, `ate:itself`, `belly:<name>`, `thrown:<thing>`, `lunged:<name>`, `used:<thing>`. It
  happens once the move that raised it is over. Whoever stands where it closes is carried off to the nearest room, and walking,
  heights, sight, light and breakables are read again. It happens the same on both machines in a network game.
- A fight's own changes end with the fight. If one should last, set a flag when the fight is won (its Victory Dialogue, a quest)
  and have a change on the map wait on it.

## 6. Undoing

Set its **Until Flag** and the change is undone the same way, seen if the party is there: the old tiles come back, what it took away
comes back, and what came with it goes. What it broke stays broken.

## 7. Setting the flag

- In a conversation: `do Campaign.set_flag("roots_spread")`.
- An Interactable's **Sets Flag** (a lever, a door, examining something).
- A quest: By Quest waits for it to be over, or wait on the flag a quest step sets.
- A fight: By Fight waits for that encounter to be won.

## For the artist

Roots, rubble and the like can be DepthPieces under the change, each with its own picture. An AnimationPlayer on the map can play
the moment itself (name it in Animation Player and Animation). The sound is the sound bank's `map_change` slot, or a Sound on each
change. None of it is needed: with nothing painted, the placeholders are the tiles themselves and a stand-in sound.

## What it cannot do yet

- Tiles painted outside the part of the map already painted: the light and shade over them are drawn only from the next time the
  map is made (walking and sight read them at once).
- Water painted in the middle of a fight: walking and wading read it, but no WaterPatch or ice comes with it.
- Alithia's familiar is not moved out of new walls.
- On a stealth map, a change in sight of a guard does not alarm him as something out of place.
