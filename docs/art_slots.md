# Art slots: every picture that waits on you, and where it goes

As of 2026-12-11. The other lists of slots (`docs/erysichthon.md`, `docs/depth_on_maps.md`, `docs/feel_built.md`) say how each one is
used; this one is where to look first. Who made the pictures that are there, the artist's or a placeholder: `docs/art_record.csv`.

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
Six have a drawing (`art/enemies/`): Barbarian, Bomber, Caster, Ranger at 192 x 192; Mimic and Priest at 384 x 384. Erysichthon has
**yours** (2026-12-11, placeholders until he is drawn and animated): `art/enemies/erysichthon/erysichthon.png` and, while his belly holds
something to tear, `erysichthon_belly.png` (the creature's Belly Frames), each your 2304 x 2304 drawing made 256 x 256, which a creature
of his size is drawn at four times (1024, his four tiles across); and `erysichthon_reveal.png`, the first made 768 x 768, as his boss
reveal's portrait. Both drawings have to stay the same size and place, his eye where it is (his Glowing Eyes, 0.511, 0.171), and his
torn-open belly is where the belly's tiles are (the left half, the lower two rows). Everybody else borrows one of these:

| Borrows | Who |
| --- | --- |
| Barbarian | Behemoth, Bound Beast, Colossus, Golem, Illusory Dragon, Ogre, Phantom Soldier, Pit Champion, Sellsword |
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
| `powder_keg_*` | Powder Keg, and for want of their own: Brazier, Demolition Charge, Gale Urn, Tar Cauldron, Illusory Cover | **yours** standing (2026-12-11): your flame, as drawn, on the board's own barrel (cut out of `first_area_tiles.png`); so the others show a flame too until they have their own; broken still a placeholder |
| `bait_keg_*` | Bait Keg | placeholder |
| `carrion_heap_*`, `tainted_carrion_*` | Carrion Heap, Tainted Carrion | placeholders |
| `door_*` | a door in a fight | **yours** (2026-12-11): your door, as tall as a tile, standing and broken alike (as the stand-in was), so the public build shows it now |

### Erysichthon's claw marks, teeth, tongue and Feast's shadow
`art/fx/erysichthon/claw_rake.png` is **yours** (2026-12-11): your 96 x 96 drawing put in three times as big, pixel for pixel, 288 x
288, so it is about a tile across as the code's marks were. `chomp_jaws.png` is **yours** too, the same day: your teeth with the empty
rows and columns about them trimmed (the tips have to be on the bottom edge), then three times as big, 270 x 138. `tongue.png` and
`feast_shadow.png` are **yours** as well: you drew them upright, and the slot lays them from him on the left to the tip on the right, so
each is turned a quarter round, clockwise (its foot at the left), trimmed, and made bigger: the tongue twice (192 x 72), the shadow one
and a half times (140 x 112), as thick as the code's were. Save over any of them to change it; drawn at its own size. Keep the jaws' picture from being exactly two (or three...) times as wide as it is tall: that shape
is read as a strip of frames.

### Doors on a map: `art/terrain/depth/`
All yours (2026-12-11): your door (the door itself 60 x 96) and your door's edge (21 x 96), only turned and made bigger, pixel for
pixel; nothing of mine is in them.
- `door_shut.png` (256 x 448): your edge lying on its side as the top (256 x 41) over your door made 256 x 407.
- `door_open.png` (256 x 233): the same top over your door turned over left to right (the ring at the left) and made 256 x 192, as a
  door lying open along a wall is drawn (as high as a wall is lifted).
- `door_edge.png` (41 x 448): your edge made 41 x 256 as its top, seen from above front to back, over your edge made 41 x 192 as its end.
Still yours to draw if you like: the door's top seen from above, if the edge on its side is not it, and a broken door for a fight (the
right half of `art/objects/door_sheet.png`, your whole door for now). Save over any of them.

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
| `drain_thread.png` | the red thread health is drained along, them at the left, his belly at the right; stretched to reach |
| `drain_mote.png` | a mote of light; draw it white, the game tints it |
| `devoured_shard.png` | a shard of a spell he eats; draw it white, the game tints it |
| `eye_glow.png` | one glowing eye on black: the black shows as nothing |
| `belly_burst.png` | his belly torn open: what bursts out of it, its middle on the belly's |

And an animation of his own, when he has frames: `belly_torn` in his Sprite Frames, him doubling over as his belly is torn open,
played once (not looping).

### Walls, doors and raised ground: `art/terrain/depth/`
`<column>_<row>` is the tile's place in `art/terrain/first_area_tiles.png`, counted from 0.

| File | What it is | Size |
| --- | --- | --- |
| `wall_face.png` | a wall seen from the front | 256 x 192; 512, 768... wide to cover two, three... tiles in turn (2026-12-17) |
| `face.png`, or `face_<column>_<row>.png` for one kind of tile | the side of raised ground (or of one kind of wall tile) | 256 x 96 (a wall's 256 x 192), or wider as above |
| `top_<column>_<row>.png` | the top of one kind of wall, seen from above | 256 x 256, or 512 x 512, 768 x 768... over that many tiles each way |
| `object_<column>_<row>.png` | a thing standing alone (a barrel), its foot in the middle of the bottom edge | about 200 x 250 |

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
  backdrop); sizes in `docs/depth_on_maps.md`, part 4. Drawn As Painted (2026-12-17), any size, with the point that goes where it
  stands marked in its Picture Anchor: `docs/depth_art_spec.md`.
- **A building's front, painted as one:** a Facade's Picture, as wide as the run of wall it fronts and as tall as it is, a normal map
  beside it if you like (2026-12-17; `docs/depth_art_spec.md`).
- **A tree in parts:** a DepthPiece Tree's Tree Art: its Canopy, Trunk and Roots, each with the point it is joined by, any of them
  empty for the stand-in's (2026-12-17). What to paint, the sizes and the points: `docs/tree_art_spec.md`.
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
