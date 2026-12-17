# Tall things: what to paint, and how it goes in

For the designer and their artist (2026-12-17, the Evergrove pass: "ensure that our artist can take full advantage of the game's depth
and perspective systems, particularly with trees, tall objects, buildings and elevated structures"). Trees have their own sheet,
`docs/tree_art_spec.md`; this one is everything else that stands up: buildings and their fronts, walls and raised ground, roofs,
arches, balconies, things that stand (statues, pillars, lamp posts, crates, railings), what hangs at the screen's edge, backdrops and
doors. How depth works on a map, field by field, is `docs/depth_on_maps.md`. Every number here is a PROPOSAL and a starting point:
change any of it after seeing the real picture in the game.

## How the game sees the world

The map is seen from above and a little from the south, and everything is drawn at one size: **a tile is 256 pixels**, on the ground
and up a wall alike. So:

- The ground and the tops of things are seen from straight above: a tile's top is 256 x 256, not squashed.
- Anything standing up shows its south side, face on, one pixel up the screen for each pixel of height. A wall is 192 high (three
  quarters of a tile), raised ground 96, a person about 330 (the size of Cyrus's idle animation).
- Its east and west sides are not seen; its north side never is.
- Nothing is drawn in true perspective. A wall's face is a flat front, its lines straight up and down. Paint with no vanishing points.

Sorting, which is in front of what, goes by **where things stand on the ground**: whatever stands further south (lower on the screen)
is drawn over whatever stands further north. A building's wall sorts by its own row of tiles, a thing that stands by its foot, a
figure by its feet. Whoever is behind something drawn over them is **seen through it** in a soft patch as tall as they are, so nothing
has to be kept short to keep the characters in view.

**What the game does for you, so do not paint it:**

- **Shadows on the ground.** Walls and raised ground cast them off their edges; a thing that stands casts its own picture along the
  ground, away from each lamp near it or by the sun's lean at the hour, as the characters do. Shading on the thing itself (its own
  folds, the dark under its eaves, ambient occlusion) is yours and is welcome.
- **The time of day.** Everything is darkened and tinted by the light where it stands: night, dusk, a room's dim. Paint in plain,
  even daylight, with no strong light from any one side.
- **Lamplight.** Walls, faces, tops and fronts painted as one are lit by the lamps near them; a normal map makes their relief catch it.
- **Wind, reflections, weather.** Trees and anything given Sways move with the wind; water mirrors what stands by it; rain and snow
  fall over all of it.

## The pictures

Every picture is a PNG with a clear background (transparent wherever there is nothing), straight alpha, at the game's own size (256 a
tile). Painting at half size and setting a scale of 2 also works, for something far off or soft. A picture that is to be drawn smooth
when the view zooms out wants its import's **Mipmaps > Generate** ticked (the designer does that in the editor's Import tab).

**A normal map** for any picture lit by the lamps (faces, tops, fronts) goes beside it with the same name and `_n` before `.png`, the
same size: red right, green up, the usual tangent-space colours. Without one, the game lights the picture as a flat surface.

| What | Where it goes | Size | Its point (where it stands) |
| --- | --- | --- | --- |
| **A building's front, painted as one** | A **Facade** node's Picture (any file) | As many tiles wide as the front (256 each), as tall as it is: 192 for a plain wall, taller for a gable, a parapet or a sign that rises over the wall's top | Its bottom edge on the ground in front of the wall |
| A wall's face, the same all along | `art/terrain/depth/wall_face.png` | 256 x 192, or 512, 768... wide to repeat every two, three... tiles | Its top edge is the wall's top, its bottom the ground |
| A face under raised ground | `art/terrain/depth/face.png` | 256 x 96, or wider to repeat less often | The same |
| The face of one kind of tile | `art/terrain/depth/face_<column>_<row>.png` | 256 x the tile's height (96 or 192), or wider | The same |
| A tile's top, in place of its own picture | `art/terrain/depth/top_<column>_<row>.png` | 256 x 256, or 512 x 512, 768 x 768... to spread over two or three tiles each way | - |
| A terrace's retaining wall, one tile | A TerraceEdge's Retaining Face | 256 x 96, or the same shape bigger (512 x 192): it is that one tile's face, never laid across tiles | As a face |
| **A roof** | A DepthPiece (Kind Roof): its Picture | Over the room's floor, 256 a tile; bigger if the eaves overhang (with Picture Fit set to As Painted) | Over the middle of the ground it covers (its Size Tiles), at its Height: 192, the walls' tops |
| **An arch** over a way | A DepthPiece (Arch): its Picture | The slab over the way (256 deep a tile) and, below that, the front of it over the way, in one picture | The middle of the slab's top |
| **A balcony**, an awning, anything jutting from a wall above heads | A DepthPiece (Balcony): its Picture | Any | Over the middle of the ground it covers, at its Height |
| **A thing that stands**: statue, pillar, lamp post, crate, railing, signpost, well | A DepthPiece (Statue, Pillar, Lamp Post, Crate or Railing): its Picture | Any: a statue about 300 x 500, a lamp post 120 x 420 | **The middle of its foot**, where it meets the ground |
| A hanging sign, a lantern on a bracket | A DepthPiece (Balcony, with Sways): its Picture | Any | Its hook: it swings about that |
| Something at the screen's edge: a bough, an eave, a banner | A DepthPiece (Edge): its Picture | Large: 1024 x 1024 is four tiles across | Its middle, or where it is held (with Sways) |
| A backdrop, all round the map | A DepthPiece (Backdrop, Behind, Everywhere): its Picture | Any size that repeats cleanly side by side and top to bottom, such as 1024 x 1024 | - |
| A backdrop through a window or a pit | A DepthPiece (Backdrop, Behind): its Picture | Its Size Tiles and 4 tiles more each way; it is stretched to fit | - |
| A door | `art/terrain/depth/door_shut.png`, `door_edge.png`, `door_open.png`, or a door's own | As in `docs/depth_on_maps.md`, section 4 | - |
| A thing standing on its tile in the tileset (a barrel) | `art/terrain/depth/object_<column>_<row>.png` | Any; a barrel about 200 x 250 | The middle of its bottom edge |

`<column>_<row>` is the tile's place in the tileset picture, counted from 0.

### A building's front, painted as one (Facade)

The walls of a building are tiles; each has a face, and on its own each face would be the same picture. A **Facade** puts one
picture over the faces of a run of wall tiles side by side, so a front can have its door, its windows, a shop sign, a crack, a
creeper, each once and where it belongs.

- Paint the front as seen face on: as wide as the run (three tiles is 768), its bottom edge on the ground. Its height is the wall's,
  192, or more: whatever is painted above 192 rises over the top of the wall, drawn over the wall's top and over whatever is behind
  the building, as a gable or a parapet would be. Leave the wall's top itself to the tiles (or a top picture).
- It is lit as the faces are: by the lamps near it, through its normal map if it has one, and darkened by the light of the ground in
  front of it.
- Where the ground in front of it is raised (a terrace against the wall), the bottom of it is behind that and not drawn.
- Whoever stands behind the building is seen through it; whoever is in front of it is drawn over it.
- A door in the front: the doorway is a tile of floor in the run, and the StealthDoor in it draws itself, as tall as the wall. Over
  the doorway the game draws only what of the front is above the wall's height (a lintel, a gable, a sign), so the part of the
  picture in the doorway below that may be left clear or painted as you like: it is not shown. An open way with no door shows the
  ground through it.
- Over a tile of the run whose wall goes on south (no face of its own there), only what rises above the wall's top is drawn. A front
  is a straight run: make one Facade for each.

### A thing that stands

A statue, a pillar, a well, a cart, a lamp post. It is drawn standing on its foot, sorted among the characters by that foot: whoever
is south of it is drawn over it, whoever is north of it under it and seen through it.

- **Mark its foot:** the middle of where it meets the ground, in the picture's own pixels from its top-left corner. Left alone, it is
  the middle of the picture's bottom edge, so a picture cropped to the thing's foot needs nothing marked.
- It can be any size and reach past its tile: arms, a wide base, a cart's shafts. Only its foot sorts.
- On raised ground (a plinth, a terrace) it stands on top of it.
- It casts its own picture as a shadow, so its outline should be clean: a soft glow or a painted ground shadow round it would be cast
  too.
- Wind: given Sways it rocks about its foot (reeds, a banner on a pole, a signpost). A blast beside it rocks it too.

### Roofs, arches, balconies and the screen's edge

These are drawn **over everybody** (In Front), at their Height above the ground: 192 rests them on the walls, 96 on raised ground.

- A **roof** fades away whole while one of the party is under it or near it, so a room reads as indoors from outside. Paint it as seen
  from above: tiles, ridge, chimneys. Given **As Painted** its eaves can overhang the walls on every side; mark the point that goes
  over the middle of the ground the roof covers, its Size Tiles (left alone, the picture's middle).
- An **arch** joins the walls' tops over a way that faces us. Paint the slab seen from above and, under it, its front over the way, in
  one picture, and mark the middle of the slab's top. Over a way through a wall we look along, only the slab is drawn (its front would
  read as a shut door there).
- A **balcony**, an awning, a hanging sign: anything above heads. Mark the point it hangs from or rests on; with Sways it swings about
  that.
- **Edge**: something at the very front of the screen, a bough or an eave, dark and soft over everything, the weather too. A plain
  shape with a clear outline reads best.

## Putting it in the game

1. Put the picture where the designer keeps pictures (under `art/`). A slot's picture (a face, a top, a door) goes at the slot's own
   path and is picked up by itself.
2. Anything else is a node in the map's terrain scene, so it shows on the map and in its fights:
   - **A Facade**: add a Facade as a child of the map's TileMap, on the westmost wall tile of the run whose faces it covers. Give it
     the Picture. The editor draws it over the run, on a wall 192 high.
   - **A DepthPiece**: add one on the tile it stands on (a thing that stands) or the first tile of the ground it covers (a roof,
     right and down from there by its Size Tiles). Choose its Kind and give it the Picture.
3. In the Inspector, for a DepthPiece with a Picture:
   - **Picture Fit**: Stretched (what pieces always were: the picture stretched over the ground it covers, or a thing that stands to a
     tile wide and its kind's height) or **As Painted** (its own size, placed by its anchor).
   - **Picture Anchor** (As Painted): the point in the picture, in its pixels, put where the piece stands. -1, -1 is the middle of its
     bottom edge for a thing that stands and its middle for anything else.
   - **Picture Scale** (As Painted): 1 for a picture at the game's size, 2 for one at half of it, a little more or less to make one
     piece unlike the next.
   - **Flip**: mirrored left to right, about its anchor.
   - **Sways**: how much the wind turns it, about its anchor (0 still; 1 as much as a tree's crown).
4. For a Facade: **Picture Scale**, **Tiles Wide** (0: as many as its picture is wide), **Flip**.
5. Play the map, walk round it and behind it, and look at it by day and night (the Light stage's sundial changes the hour).

## What was lifted (2026-12-17)

What used to hold the artist back, and is gone:

- Every picture on a DepthPiece was **stretched to its tiles**: a roof could not overhang, a statue was squashed to one tile wide and
  its kind's height. Now As Painted draws it at its own size from a point the artist marks.
- **Flip** was a tree's only. Now any piece with a picture.
- A thing that stands on **raised ground** was drawn at the floor's level, sunk into it. Now it stands on top.
- A wall's face over raised ground was **squashed** into what showed. Now its bottom is hidden behind the raised ground instead.
- Every wall face and tile top was **one tile's picture**, repeated every tile. Now a picture two, three or more tiles wide (and a top
  as many tall) is laid over that many tiles in turn, and a Facade puts one picture over a whole front.
- Things that stand **cast no shadow**. Now they cast their own picture, by the same rule as the characters.
- Only trees **swayed**. Now anything In Front can, as much as its Sways says.
- Only slot pictures took a **normal map**. Now a Facade's and a TerraceEdge's retaining face do too.

## What it does not do yet

- A DepthPiece's picture (a roof, a statue) is not lit from a direction by the lamps and takes no normal map: it is darkened by the
  light where it stands, a thing that stands by its foot's tile and a roof by the open sky. Only walls, faces, tops and Facades are.
- A thing that stands sorts by one line, its foot. Something deep (a cart two tiles long, north to south) is drawn over whoever stands
  beside its northern half; give it the tile under it as its own, or make it two things.
- A Facade's part above the wall's top casts no shadow of its own, and the see-through patch opens for whoever is behind the wall
  itself, not for somebody further north whom only that part covers.
- A thing's shadow does not sway with it, and a placeholder casts none. On top of a wall (a statue on a parapet) its shadow is cut
  short at the wall's edge; on raised ground it lies on the raised ground as it should.
- Roofs, arches, balconies and Edges are over everybody, even somebody standing south of the wall they rest on (they are seen through
  them). Only things that stand, a tree's trunk and the walls sort among the characters.
- Doors and backdrops are still stretched to their slots' sizes.
- Nothing here blocks or opens anything: the tiles' Blocks still decides who can walk, see and reach where.
