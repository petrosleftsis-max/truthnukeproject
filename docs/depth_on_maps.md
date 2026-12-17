# Putting depth on a map

To see all of this working, play Stealth Stages, stage 9, Light. The yard has a terrace, a barrel, a tree, a balcony and
a gate with an arch over it; the hall has a roof, and a door in each way in; the town below shows all round the map.
Two signs say what is what ("Depth" by the terrace, "Layers" in the middle of the yard). Below is how to do each of them yourself.

None of it changes who can see, reach or walk where. That is still the tiles' **Blocks**, as ever. Depth only draws
what the rules already say. Every picture is a placeholder until the artist's is put in its slot, and every number here
is a proposal. What the artist paints for each of these, and how, is `docs/depth_art_spec.md` (and `docs/tree_art_spec.md`
for trees).

## 1. Raised ground and walls: nothing to do

A tile is drawn by what its Blocks says:

| Blocks | What it is | How it is drawn |
| --- | --- | --- |
| stops a walker, not a flier, not see-through | High ground | Lifted 96 pixels (half a wall), with a face under its south edge |
| stops a flier too | A wall | Lifted 192 pixels (three quarters of a tile), with a face |
| see-through (water, a railing) | Neither | Flat |
| stops no walker | Floor | Flat |

Whoever stands behind something lifted is seen through it, in a patch as tall as they are drawn. In a fight, whoever
climbs up is drawn up there. A wall that can be broken stands as tall as a wall until it is broken.

A door (a StealthDoor) is as tall as the walls beside it, shut or open, and is drawn by which way its wall runs:

| The door is in | Shut | Open |
| --- | --- | --- |
| a wall running east to west (it faces us) | It fills its tile, its front showing all the way up, its top only a leaf thick | A leaf along the west side of its frame |
| a wall running north to south (we look along it) | A leaf seen edge on, from wall to wall, at the side its building is on | Flat against the north side of the way, its face to us, its ring at the end towards the outside |

Nothing has to be set: a door with a wall to its north and to its south is the second kind. Its building is the side with a
roof (a DepthPiece of Kind Roof) over the tile next to the door; with no roof on either side, the side not under the open
sky. Where neither tells, the leaf stands in the middle of its tile.

To paint raised ground, use the stone floor's **alternative 1** in the TileMap editor (the same picture as the floor, a
step up). In a layout typed for the LayoutPainter or the stage builder it is the letter `r`.

## 2. Say something different for one kind of tile

Open `maps/tilesets/terrain_tileset.tres`, select the tile, and look at its custom data:

| Field | What it does |
| --- | --- |
| Lift | 0: as its Blocks says. Above 0: lifted that many pixels. Below 0: never lifted. |
| Stands | A thing standing on the floor, like a barrel. Its floor stays flat, and the thing is cut out and drawn 1.3 times bigger, standing. |

## 3. Layers: a DepthPiece

Add a **DepthPiece** node on the tile you want, in the terrain scene so it shows in the map and in its fights. The
editor draws the ground it stands over as an outline, and where it will be drawn.

| Field | What it does |
| --- | --- |
| Picture | The artist's picture. Empty: a placeholder drawn in code, by Kind. |
| Picture Fit | In Front, with a Picture: **Stretched** (as pieces always were: over the ground it covers, or for a thing that stands a tile wide and its kind's height) or **As Painted** (its own size, placed by its anchor, so it can reach past its tiles: eaves, a statue's arms). |
| Picture Anchor | As Painted: the point of the picture, in its own pixels from its top-left corner, put where the piece stands: a thing that stands, the middle of its foot; anything else, the point over the middle of its ground at its Height. -1, -1: the picture's bottom middle for a thing that stands, its middle for the rest. |
| Picture Scale | As Painted: 1 for a picture at the game's size (256 a tile), 2 for one painted at half of it. |
| Sways | In Front: how far the wind turns it about its anchor (stretched, a thing's foot or the middle of anything else's top): 0 still, 1 as much as a tree's crown. |
| Kind | Arch, Roof, Balcony, Tree or Backdrop. See below for what each does besides its placeholder. |
| Size Tiles | How much ground it stands over, right and down from its tile. For a Tree: how big its crown is. |
| Layer | In Front: over everybody. Behind: under the ground, seen only where no tile is painted. |
| Height | In Front: how many pixels above the ground it is drawn. 192 rests it on the walls, and is what a new piece has; 96 rests it on raised ground. For a Tree: how tall its trunk is. |
| Moves | How far it slides against the ground as the view moves. Leave it below 0 for "as its kind does": a Tree by how high its crown stands (0.12 at 300 pixels, as the Light stage's, up to 0.36), anything Behind 0.5, the rest stay put because they rest on walls. |
| Fades | Whether it is seen through about whoever is under it. Off: always whole. |
| Everywhere | Behind only: shown wherever no tile is painted, all round the map and however far the view goes. Size Tiles are not used, and a Picture is repeated side by side. |
| Tree Art | Tree only: its canopy, trunk and roots as pictures of their own, each with the point it is joined by (`docs/tree_art_spec.md`). With a canopy picture, Size Tiles and Picture are hidden; with a trunk picture, Height. |
| Tree Size | Tree only: grows or shrinks the whole tree, pictures or stand-ins, on the same foot. |
| Flip | Mirrors it left to right: a Tree all of it, anything else with a Picture its picture, about its anchor. |

What each kind is for:

- **Roof**: put it over a room's floor (not its walls), Height 192. It fades away whole while one of the party is under
  it or within two tiles, and comes back when they leave, so a room reads as indoors from outside. It darkens with the
  sky at night whatever lights the room. It goes well with an AmbientArea set to Interior over the same room
  (`docs/light_on_maps.md`), which is what makes the room Dim to the rules; the roof is only the picture.
- **Arch**: over a way that faces us, through a wall running east to west or between two gateposts, Height 192. Its top
  joins the walls' tops and its front shows over the way. Whoever walks under it is seen through it. Do not put one
  over a way through a wall running north to south: only its top shows there, and it reads as a lid or a shut door.
  Leave such a way open, or put a real door in it (a StealthDoor).
- **Balcony**: a floor jutting from a wall, at whatever Height. Nobody can stand on it; it is only to look at.
- **Tree**: put the node where the trunk stands, ideally on a tile nobody can walk on (raised ground makes a planter:
  the trunk starts on top of it). Its crown is over everybody; its trunk stands among the figures, sorted by its foot, so
  whoever is in front of it is drawn over it and whoever is behind it is under it and seen through it; its roots lie on the
  ground under everybody. As the view moves the trunk leans from its foot to its crown, and a taller tree leans more. With
  no pictures the crown is Size Tiles big and the trunk Height tall; the artist's pictures go in Tree Art, one each for the
  canopy, the trunk and the roots (`docs/tree_art_spec.md` says what to paint and how they are joined).
- **Backdrop**: set Layer to Behind, and tick Everywhere for one that shows all round the map with no end: roofs far
  below, a sky, the sea. It shows wherever no tile is painted and lags after the view, which makes it read as far away.
  Without Everywhere it shows only inside its Size Tiles, for a pit or a window onto something. Keep it after the
  TileMap in the scene tree (where a new node goes anyway), and remember that it shows in every unpainted gap, the rock
  between rooms included.

- **Edge** (2026-11-17): something at the very front of the screen, a bough, a banner, an eave. Drawn dark and soft over
  everything on the map, the weather too; it slides fastest as the view moves and fades while one of the party is under
  it. Put it at the map's border, Size Tiles as big as it should look (four by four is a bough).
- **Crate, Pillar, Statue, Lamp Post, Railing** (2026-11-17): a thing that stands on its tile, among the figures. It is
  drawn standing on the south edge of its tile, as wide as its Size Tiles and as tall as its Height: left at 192 it takes
  its kind's own (210, 400, 340, 400, 110). As Painted, it is its picture's own size with its anchor on that same foot
  (2026-12-17). On raised ground it stands on top of it. Whoever is in front of it is drawn over it; whoever is behind it is under it
  and seen through it, on a map and in a fight. With a Picture it casts that picture as its shadow, as the figures do (away from
  the lamps near it, or by the sun at the hour). **It stops nobody by itself**: put it on a tile that already stops walkers, or where being walked
  past does not matter. Its Layer, Moves and Fades are not used.

### A front painted as one: a Facade (2026-12-17)

A wall's face is the same picture on every tile. To paint a building's front once, with its door, windows and sign where they
belong, add a **Facade** node as a child of the map's **TileMap** (as a TerraceEdge is), on the westmost wall tile of the run.
Give it the Picture: as many tiles wide as the run (256 each), its bottom edge on the ground. It is drawn over those tiles' faces,
sorted, seen through and lit as they are (a normal map beside its picture, `_n` before `.png`, gives it relief under the lamps).
Taller than the wall (192), the rest rises over the wall's top: a gable, a parapet, a sign. Over a doorway in the run, only what is
above the wall's height is drawn, and the door draws itself under it. Fields: Picture Scale, Tiles Wide (0: as many as the picture
is wide) and Flip. The editor draws it where it will be, on a wall 192 high.

A Tree now throws a dappled shade by day and its crown sways with the wind; a piece Behind is a little hazy, more in
mist. Water mirrors the walls to its north and whatever piece stands over it. None of it needs anything done on the map.

Whoever the player can see under a piece In Front is seen through it in a round patch, the same as behind a wall. A
thing to be found (a sparkle) shows through a tree, an arch or a balcony, but not through a roof: a roof hides the
indoors until somebody comes near.

## 4. Sizes for the artist

A tile is 256 pixels. A person is about 330 pixels tall (the size of Cyrus's idle animation).

| Slot | Where | Size |
| --- | --- | --- |
| A face under raised ground | `art/terrain/depth/face_<column>_<row>.png` for one kind of tile, `face.png` for the rest | 256 x 96; 512, 768... wide to cover two, three... tiles in turn |
| A wall's face | `art/terrain/depth/wall_face.png` (or `face_<column>_<row>.png` for one kind of wall tile) | 256 x 192, or wider as above |
| A tile's top, in place of its own picture | `art/terrain/depth/top_<column>_<row>.png` | 256 x 256; 512 x 512, 768 x 768... to cover that many tiles each way |
| A building's front, painted as one | A Facade's Picture | As wide as its run (256 a tile), 192 tall or taller, its bottom edge on the ground |
| A thing that Stands, alone | `art/terrain/depth/object_<column>_<row>.png` | Any; a barrel about 200 x 250, its foot's middle at the bottom |
| A door, shut, facing us | `art/terrain/depth/door_shut.png`, or a door's own Pictures (Own Shut) | 256 x 448: its top edge the top 41 pixels, its front the rest |
| A door seen edge on (open facing us; shut in a wall we look along, where only its top shows) | `art/terrain/depth/door_edge.png`, or Own Edge | 41 x 448: its top edge front to back the top 256, its end the 192 below |
| A door open in a wall we look along, its face to us | `art/terrain/depth/door_open.png`, or Own Open | 256 x 233: its top edge the top 41, its face the rest; its ring at the left (west) end, and it is turned round where the ring belongs at the east |
| A normal map for any of those | The same name with `_n` before `.png` | The same size |
| A roof | The DepthPiece's Picture | 256 a tile, each way; As Painted, as big as it is with its eaves |
| An arch over a one-tile way | Picture | 256 x 256 for the slab; As Painted, the slab and its front under it in one picture, anchored at the middle of the slab's top |
| A balcony | Picture | 256 a tile, each way; As Painted, any |
| A tree's crown, seen from above | Tree Art's Canopy (or the Picture, for a crown alone) | 768 x 700 for a crown three tiles across; see `docs/tree_art_spec.md` |
| A tree's trunk, standing | Tree Art's Trunk | About 160 x 450 for a tree like the Light stage's, its foot and top marked |
| What lies about a tree's foot | Tree Art's Roots | About 420 x 200 |
| Something at the screen's edge (Edge) | Picture | Large, such as 1024 x 1024 for four tiles across; a plain shape with a clear outline |
| A crate, pillar, statue, lamp post, railing | Picture | Stretched: 256 wide a tile, as tall as its Height (210, 400, 340, 400, 110 to begin with), its foot at the bottom. As Painted: any size, its foot's middle marked by Picture Anchor (or at the bottom middle) |
| A backdrop, Everywhere | Picture | Any size that repeats cleanly side by side and top to bottom, such as 1024 x 1024 |
| A backdrop seen through its Size Tiles | Picture | Its Size Tiles plus 4 tiles each way, 256 a tile; it is stretched to fit, so half that size is fine for something far and hazy |

`<column>_<row>` is the tile's place in the tileset picture, counted from 0. A face's picture is the whole face, from
the top of the wall or the raised ground down to the ground: where the ground in front of it is raised, its bottom is behind
that and not drawn (it used to be squashed into what showed). If the wall or raised-ground heights
change, the two face sizes change with them, and so do the doors' heights (each is 256 + the wall's height tall, or 41 +
it for the open one); a picture of another size is stretched to fit. A door's picture is all of it as it stands, from its
top to the ground: the game shares it out over the top and the front it draws. One door can have its own (its Pictures
group in the Inspector: Own Shut, Own Edge, Own Open); the rest take the slot's.

## 5. What it does not do yet

- A tree's canopy is over everybody, even somebody standing south of its trunk; they are seen through it. Its trunk sorts
  as one line (its foot), and a tree stands in the middle of its tile. The rest of what a tree cannot do is in
  `docs/tree_art_spec.md`, "What it does not do".
- Mist, clouds' shadows and the aurora lie over the map's own ground only, not over a backdrop past it. Rain, snow and
  the rest fall everywhere.
- A roof fades by distance alone, so it also fades for somebody standing outside a shut door.
- Nothing here blocks or opens anything. If a roofed room should be dark inside, or a tree should stop a walker, that is
  an AmbientArea and the tile under the trunk.
- A DepthPiece's picture is darkened by the light where it stands, not lit from a direction by the lamps, and takes no normal
  map; walls, faces, tops and Facades are lit by the lamps. The rest of what tall things cannot do yet is in
  `docs/depth_art_spec.md`, "What it does not do yet".
