# Trees in parts: what to paint, and how it goes in

For the designer and their artist (2026-12-17; asked for on 2026-12-16). Every number here is a PROPOSAL and a starting point, not a
rule: change any of them after seeing a real tree in the game. How depth works on a map in general is `docs/depth_on_maps.md`;
everything else that stands up (buildings, roofs, statues, walls) is `docs/depth_art_spec.md`.

## What the game does with a tree

A tree is a **DepthPiece** with Kind **Tree**, placed on the tile where its trunk stands. It is put together from three pictures,
each drawn where it belongs:

| Part | Drawn | Moves |
| --- | --- | --- |
| **Canopy** (the leaves, seen from above) | Over everybody, as the crown always was | Leans away from the middle of the view (more for a taller tree), sways with the wind, and turns a little about the point it is held by. Seen through in a soft round patch about anybody under it. |
| **Trunk** (standing up, seen from the front and a little above) | Among the figures, sorted by its foot: whoever stands south of the foot is drawn over the trunk, whoever stands north of it is under it | Its foot never moves. It leans in a straight line from its foot to its top as the view moves, and bends with the wind from the foot up, more towards the top. What is painted above Trunk Top moves with the canopy as one piece, so the two never come apart. Seen through about whoever stands behind it. |
| **Roots** (what lies flat on the ground about the foot) | On the ground, under everybody | Never moves. |

Any of the three can be left empty: the game draws its own stand-in for that part (green clumps, a bark trunk, a dark patch), so a
tree can go in one picture at a time. The Light stage's tree (Stealth Stages, stage 9) is all stand-ins, drawn the same way, so a map
laid out with stand-ins sorts and leans as the painted tree will.

The game also does, with nothing painted for it: a dappled shade on the ground under the crown by day, darkening at dusk and night
(the whole tree, by the light where it stands), its reflection in water beside it, and leaves shaken loose when a blast goes off
beside it. **Do not paint a shadow on the ground** into any of the pictures.

## The three pictures

| Picture | What to paint | Its point | Left at -1, -1 the point is |
| --- | --- | --- | --- |
| Canopy | The leaves as seen from above and a little from the south, as one picture | **Canopy Attach**: the point over the top of the trunk; the canopy is held there and turns about it | The canopy's middle |
| Trunk | The trunk upright, from the ground up to where it disappears into the leaves, and on above that if you like (boughs reaching up into the canopy) | **Trunk Foot**: the middle of the trunk where it meets the ground. **Trunk Top**: where it goes into the leaves | Foot: the bottom middle. Top: the top middle |
| Roots | Roots spreading on the ground, moss, fallen leaves, a ring of earth: anything flat round the foot | **Roots Foot**: the point under the trunk's foot | The middle |

A point is in that picture's own pixels, counted from its top-left corner, as an image editor shows the pointer's place (Krita's status
bar; Photoshop's Info panel set to pixels). One way to keep them: a small cross on a guide layer at each point, hidden before exporting.

How the points are used:

- **Trunk Foot** is put a fifth of a tile (51 pixels) below the middle of the tile the piece stands on, on top of any raised ground.
  It is the line the trunk sorts by. Anything painted below it (a flare of roots drawn into the trunk picture) stays still.
- **Trunk Top** is where the canopy is held. Between Foot and Top the trunk bends, cut into 12 slices; everything above Top moves
  rigidly with the canopy. The canopy should cover Trunk Top with leaves (or the trunk picture should go on up into them), so the
  top edge of the trunk is never seen.
- **Canopy Attach** sits on Trunk Top. Put it where you would see the trunk go in if the leaves were glass: about the crown's
  middle, or a little south of it.
- **Roots Foot** sits on Trunk Foot.

How high the canopy stands is the distance from Trunk Foot up to Trunk Top, less those 51 pixels. That also decides how far it leans
as the view moves: the Light stage's tree stands 300 pixels high and leans 0.12 of the way; twice as high leans twice as far, up to
0.36 (at 900 pixels and over), so a landmark's crown never strays far from its trunk at the edge of the screen.

## Sizes

A tile is 256 pixels. A person is about 330 pixels tall. Paint at the game's own size (Art Scale 1): at the usual zoom that is already
more detail than the screen shows, so painting bigger only costs memory.

| Tree | Canopy | Trunk (Foot to Top) | Roots | Leans |
| --- | --- | --- | --- | --- |
| An orchard tree, like the Light stage's | 768 x 700, three tiles across | about 350 (picture about 160 x 450) | about 420 x 200 | 0.12 |
| A tall tree, a pine or a poplar | 600 x 1000 | about 500 | about 360 x 180 | 0.18 |
| A great old tree | 1280 x 1100, five tiles across | about 650 | about 800 x 400 | 0.24 |
| A landmark, such as the Sacred Tree | 2560 x 2200, ten tiles across | 1000 or more | 1600 x 800 | 0.36 |

Keep every picture to 4096 pixels or less on its longer side. For a landmark bigger than that, paint it at half size and set **Art
Scale** to 2. **Tree Size** on each piece grows or shrinks one tree without new pictures (0.8 to 1.25 keeps an orchard from looking
stamped out), and **Flip** mirrors it.

## Exporting

- PNG, 8 bits a channel, RGBA, sRGB, straight (not premultiplied) alpha.
- Transparent round the shape. Trim the empty margins but leave 4 pixels of clear border, so the smaller copies the game makes for
  zooming out do not bleed at the edges. Measure the points after trimming.
- Soft light from above, a little from the north-west, as the stand-in is lit; no hard cast shadows, no shadow on the ground. The
  game darkens the whole tree with the hour. A tree that will be flipped should not be lit too strongly from one side.
- Paint the trunk's bark with its lines running up the trunk: where it bends in the wind its slices stretch a little, and lines along
  the trunk hide that best.
- The canopy is one picture that sways as a whole: leaves do not move apart from each other.

## Putting it in

1. Save the three pictures in `art/` (where the designer keeps the artist's work).
2. In the Godot editor, select each picture, and in the **Import** dock set **Mipmaps > Generate** on (leave **Fix Alpha Border** on,
   and **Compress > Mode** Lossless, or VRAM Compressed for a landmark), then **Reimport**. Without mipmaps the game still draws them
   smoothly, but a zoomed-out view shimmers as the canopy sways.
3. On a DepthPiece with Kind Tree, set **Tree Art** to a new TreeArt, drag the pictures into **Canopy**, **Trunk** and **Roots**, and
   type their points. Save the TreeArt as its own file (the arrow beside the field, Save As; `data/trees/<name>.tres` would do), so
   every tree of that kind shares it.
4. Place the pieces where trunks stand, Layer In Front. Set **Tree Size** and **Flip** for variety. With a canopy picture the Inspector
   hides **Size Tiles** and **Picture**, and with a trunk picture it hides **Height**: the pictures decide those.
5. A tree stops nobody by itself. Make the tile under its trunk one that stops walkers (raised ground makes a planter, and the trunk
   then stands on top of it). A trunk wider than a tile: stop the tiles it stands on too.

In the editor the tree is drawn whole and at rest, with an outline of the ground under its canopy, a line up to the canopy and a
cross where its trunk stands. The piece warns (the yellow sign) when Trunk Top is not above Trunk Foot, or when a Tree Art is set on
a piece that is not a Tree.

## What it does not do

- **The canopy is over everybody**, even somebody standing south of the trunk under low branches; they are seen through it. A canopy
  hanging down to the ground in front of people (a willow) would need its lower part as a picture of its own.
- **One canopy picture**: it sways as a whole. Leaves or boughs moving apart would need more parts.
- **The trunk sorts as one line**, its foot. That suits a trunk up to about a tile wide; a wider one should have its tiles stopped, so
  nobody stands beside it inside its picture.
- **A tree stands in the middle of its tile.** To place one off the middle, move all four points the same distance the other way in
  the pictures (a TreeArt of its own); a nudge on the piece could be added if this is needed often.
- **It is lit as a whole** by the light where it stands, not part by part: a lamp beside a big tree lights all of it alike, and no
  normal map is used.
- **The shade on the ground is a pattern**, not the canopy's own outline.

## My judgement of the technique

The canopy over everybody, a trunk sorted by its foot and roots under everybody is the usual way to give a top-down 2D game trees
people walk among and behind, and it fits pictures the artist already paints: three flat PNGs, no rigging. It is cheap: three canvases
a tree, the trunk a dozen slices of its own picture.

The lean is a little perspective on a view that is otherwise drawn at a fixed angle: walls and raised ground are lifted straight up
and do not lean, while trees lean away from the middle of the screen. That is what makes the trees feel tall, and the designer and
the artist liked it on the Light stage's tree; the cost is that a very tall tree at the edge of a wide view leans more than the
walls beside it suggest, which is why the lean is held to 0.36. If that still shows, lower `Depth.TREE_MOVES_MOST`, or give a landmark
its own Moves.

What would do more, at more cost: a trunk with bones (Godot's Polygon2D with a Skeleton2D) for branches that move on their own, or
a canopy in several layers that sway at different rates. Neither is needed for Evergrove's trees as I understand them; both could be
added on top of this without repainting anything.

## Where it is in the code

`exploration/TreeArt.gd` (the three pictures and their points), `exploration/DepthPiece.gd` "A tree in parts" (where each part is drawn
and sorted, `_bent` for the trunk's lean and sway, `_paint_crown`, `_paint_trunk`, `_paint_roots`), `combat/Depth.gd` `tree_moves` (how
far a tree leans by its height). The `depth` suite checks a tree in parts on the Light stage and in a fight on its ground.
