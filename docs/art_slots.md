# Art slots: every picture that waits on you, and where it goes

As of 2026-12-11. The other lists of slots (`docs/erysichthon.md`, `docs/depth_on_maps.md`, `docs/feel_built.md`) say how each one is
used; this one is where to look first.

**Why you could not find them.** Most of what the docs call a "slot" is not a file yet. The game looks for a picture at a path, and
while nothing is there it draws something in code. So there is nothing to open and replace: you save a new PNG at that path, under
exactly that name. The folders are there now, each with a note inside.

**How to put one in**
1. Save the PNG under the name in the list (transparent background, unless it says otherwise).
2. Open the project in the Godot editor once, so it is imported. Started from the Project Manager's Run without that, the game does
   not see it.
3. Nothing else: no code, no Inspector.

A tile is 256 x 256 pixels. A person is about 330 tall in a 384 x 384 frame (Cyrus's new idle).

## 1. Files that are there now, and wait to be replaced

Save over them: same name, same size.

### The party's other animations, at the new size
Cyrus's idle is 384 x 384. Everything else is still 192 x 192, so he is drawn half as big while he walks, throws or fights, and the
other three are half his size throughout.

| Who | Still at 192 x 192 | Done |
| --- | --- | --- |
| Cyrus | `art/characters/cyrus/walk` (15 frames), `skill` (32), `attack` (50) | `idle` (17) |
| Enfina | `idle` (39), `walk` (15), `skill` (21), `attack` (45) | |
| Alithia | `idle` (13), `walk` (15), `attack` (35); she has no `skill` | |
| Prometheus | `idle` (25), `walk` (15), `skill` (39); he has no `attack` | |

### Creatures
Six have a drawing (`art/enemies/`): Barbarian, Bomber, Caster, Ranger at 192 x 192; Mimic and Priest at 384 x 384. Everybody else
borrows one of those:

| Borrows | Who |
| --- | --- |
| Barbarian | **Erysichthon**, Behemoth, Bound Beast, Colossus, Golem, Illusory Dragon, Ogre, Phantom Soldier, Pit Champion, Sellsword |
| Bomber | Alchemist, **Gnawer**, Kindled Hound, Rat |
| Caster | Sorcerer, Summoner, Imp |
| Ranger | Hired Bow |

A new one needs a SpriteFrames of its own, with an `idle` at least (`walk`, `attack`, `skill`, `prone`, `dead` if you want them), put
in the creature's Sprite Frames (`data/enemies/<name>.tres`). Send me the frames and I can set that up.

### Things in a fight
Each is two files in `art/objects/`: `<name>_icon.png` (256 x 256, its portrait) and `<name>_sheet.png` (512 x 256: standing on the
left, broken on the right).

| Files | Used by | Now |
| --- | --- | --- |
| `sacred_tree_*` | Sacred Tree | **yours** (2026-12-11); broken, a stump cut from your own trunk |
| `rotten_fruit_*` | Rotten Fruit (icon 128 x 128, sheet 1024 x 512: it is drawn at a quarter of its size) | **yours** (2026-12-11) |
| `powder_keg_*` | Powder Keg, and for want of their own: Brazier, Demolition Charge, Gale Urn, Tar Cauldron, Illusory Cover | placeholder |
| `bait_keg_*` | Bait Keg | placeholder |
| `carrion_heap_*`, `tainted_carrion_*` | Carrion Heap, Tainted Carrion | placeholders |
| `door_*` | a door in a fight | placeholder |

### Items
- Caltrops' icon is your own caltrop on a plain square, until the artists draw it: `art/icons/caltrops_skill.png`, 64 x 64.
- Thirty-four of the 88 items share one picture, `art/icons/consumable__skill.png`. An item's own goes in its Icon
  (`data/items/<name>.tres`), 256 x 256. It is also how the item looks lying on the ground in a fight
  (a Gate Nade out of Erysichthon's belly).
- Eight keepsakes show the plain grey stand-in: Archive Ledger, Child's Shoe, Forged Letter, Lighthouse Lens, Magnifying Glass, Sealed
  Requisition, Shiny Button, Stopped Clock.

## 2. Files that are not there yet: save a new one under the name

### Erysichthon's blows: `art/fx/erysichthon/`
Drawn at their own size. A strip of square frames side by side is played through; any other shape is a single picture.

| File | What it is |
| --- | --- |
| `claw_rake.png` | Claw's marks, raking down to the right; turned over when he rakes back |
| `chomp_jaws.png` | the upper jaw, teeth pointing down along the bottom edge; the lower one is the same, upside down |
| `tongue.png` | Gate Devour's tongue, his mouth at the left end, its tip at the right; stretched to reach |
| `feast_shadow.png` | a Feast shadow, him at the left, whoever it crawls to at the right; stretched to reach |
| `drain_thread.png` | the red thread health is drained along, them at the left, his belly at the right; stretched to reach |
| `drain_mote.png` | a mote of light; draw it white, the game tints it |
| `devoured_shard.png` | a shard of a spell he eats; draw it white, the game tints it |
| `eye_glow.png` | one glowing eye on black: the black shows as nothing |

### Walls, doors and raised ground: `art/terrain/depth/`
`<column>_<row>` is the tile's place in `art/terrain/first_area_tiles.png`, counted from 0.

| File | What it is | Size |
| --- | --- | --- |
| `wall_face.png` | a wall seen from the front | 256 x 192 |
| `face.png`, or `face_<column>_<row>.png` for one kind of tile | the side of raised ground | 256 x 96 |
| `top_<column>_<row>.png` | the top of one kind of wall, seen from above | 256 x 256 |
| `object_<column>_<row>.png` | a thing standing alone (a barrel), its foot in the middle of the bottom edge | about 200 x 250 |
| `door_shut.png` | a door from the front: its top edge in the top 41 pixels, its front below | 256 x 448 |
| `door_edge.png` | a door seen edge on: its top edge in the top 256, its end below | 41 x 448 |
| `door_open.png` | a door open in a side wall: its top edge in the top 41, its face below, the ring at the left | 256 x 233 |

### Small effects: `art/fx/`

| File | What it is | Size |
| --- | --- | --- |
| `tether_thread.png` | a tether's thread, running left to right; repeated along it, tinted the gate's colour | any that repeats left to right |
| `caltrops.png` | one caltrop on the ground, strewn five to a tile, turned and flipped (yours is there, a placeholder until the artists draw it) | 96 x 96 |
| `figure_shadow.png` | the dark patch under everybody's feet | drawn 128 x 41 |
| `ground_fire.png` | fire on the ground, a tile of it; a strip of frames is played through | 256 x 256 a frame |
| `water.png` | the surface of water, repeated over it | any that repeats both ways |
| `rubble.png` | a few stones, as a wall comes down | 64 x 64 |
| `light_shaft.png` | a shaft of light through a window, wide at the foot; stretched to fit | about 128 x 256 |
| `smoke.png` | one soft puff | 64 x 64 |
| `petal.png`, `leaf.png` | one on the wind | 12 x 9, 18 x 10 |
| `bird_shadow.png` | a bird's shadow on the ground, flying towards the top | 64 x 64 |
| `moth.png` | a moth by a lamp, pale | 8 x 8 |
| `ember.png`, `dust.png` | one spark, one mote; drawn several times their size | 2 x 2 to 4 x 4 |
| `birds.png`, `rats.png`, `cat.png`, `grass.png` | what lives on a map, facing right, standing on the bottom edge | 48 x 32, 64 x 32, 96 x 128, 64 x 64 |

### The drain: `art/fx/sluice/`

| File | What it is | Size |
| --- | --- | --- |
| `lever.png` | the lever in a fight: up in the left half, pulled in the right | two pictures side by side |
| `grate.png` | the grate in the floor | 256 x 256 |
| `fish.png` | a stranded fish | drawn 80 x 48 |
| `plank.png`, `leaf.png` | what floats | a plank about 92 x 20 |

### The calendar's weathers: `art/ui/weather/`
Square, one each: `clear`, `haze`, `overcast`, `rain`, `fog`, `storm`, `snow`, `sleet`, `thunderstorm`, `wind`, `sandstorm`, `blizzard`,
`heat`, `ash`, `aurora`, `rainbow`, `eclipse` (`.png`).

### Faces in a conversation: `art/portraits/`
Cyrus has his. The other three and everybody else have none, and so show none. The names and sizes are in that folder's own README.

## 3. Pictures set in the Inspector

These have no file name of their own: save the picture anywhere in `art/`, then drag it into the field.

- **The card game:** `data/card_looks.tres` (the card back and faces, the background, the intents, the statuses), and a Picture on each
  card, enemy and relic.
- **What stands on a map:** the Picture of a DepthPiece (arch, roof, balcony, tree, crate, pillar, statue, lamp post, railing, a
  backdrop); sizes in `docs/depth_on_maps.md`, part 4.
- **What is found on a map:** the Picture or Texture of a WallNote, Stash, HiddenMark, Ladder, FloodPatch, RestSpot, TalkingThing,
  DreamLamp, Rehearsal or DreamWake.
- **Another look for one of the four** (`data/looks/`, given by a quest): its Sprite Frames, Portrait and Map Sprite, any of them empty for what they
  always had. Its face in a conversation is a file: `art/portraits/<their name>_<the look's file name>.png`. The only one there is now is the
  try-it quest's, a colour over Cyrus.
- **Each one's handwriting** in the Journal: a font, in their file in `data/characters/`, group The Journal. All four are empty.
- **What flies and what a condition looks like:** a skill's Projectile Texture; a condition's Mark Picture and its "On The Figure" group.

## Not needed now

`art/ui/sky/` in `docs/feel_built.md` belongs to the starry interface, which is put away.

## Which are still empty

`tests/run.sh release` writes the list of what is still missing as `release_report.md`, "Pictures still to draw".
