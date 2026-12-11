extends Node2D
## Caltrops, as they lie about (EffectDefinition.zone_litter; the designer, 2026-12-11): five to a tile, each a little out of place
## and turned its own way, worked out from its tile so it stays where it is. `strew` draws a tile of them on anything that can be
## drawn on: the board draws those on the floor (CController._draw_caltrops), and one of these nodes stands in the figures' layer for
## each tile of raised ground or barrel they lie on, over its top and under whoever is up there ("any walkable area should be able to
## have caltrops on it"). Only to look at.

## The slot for one caltrop, 96 x 96 (the designer's own, 2026-12-11, a placeholder until it is drawn by their artists), and how big
## it is drawn: two of the board's pixels to each of its own. Turned by quarters and flipped, which keeps its pixels square.
const PICTURE := "res://art/fx/caltrops.png"
const PICTURE_SIZE := 2.0 / 3.0
## How many are drawn on a tile, and how big the stand-in's are, as a share of half a tile.
const A_TILE := 5
const STAND_IN_SIZE := 0.17
## How far round its middle they lie on a thing's top, as a share of what they do on a tile; and how many.
const ON_A_THING := Vector2(0.5, 0.14)
const A_THING := 3

var tile := Vector2i.ZERO
## Where their middle is from here, and whether it is a thing's top rather than raised ground.
var above := Vector2.ZERO
var on_a_thing := false


func _process(_delta: float):
	modulate = LightView.lit_colour_at(global_position + above)


func _draw():
	if on_a_thing:
		strew(self, above, tile, ON_A_THING, A_THING)
	else:
		strew(self, above, tile)


## A tile's worth of them on `on`, round `middle`.
static func strew(on: CanvasItem, middle: Vector2, at: Vector2i, spread: Vector2 = Vector2.ONE, count: int = A_TILE):
	for index in count:
		var own: int = absi(hash([at, index]))
		# One in each quarter and one in the middle - three in a row on something narrow -, each a little out of place.
		var about := Vector2.ZERO if index == 4 else Vector2(-0.5 if index % 2 == 0 else 0.5, -0.5 if index < 2 else 0.5)
		if count == A_THING:
			about = Vector2(float(index - 1) * 0.75, -0.5 if index == 1 else 0.4)
		about += Vector2(float(own % 100) / 100.0 - 0.5, float(own / 100 % 100) / 100.0 - 0.5) * 0.36
		var where: Vector2 = (middle + about * spread * Grid.HALF_TILE).round()
		if not MoveFeel.draw_picture(on, PICTURE, where, PI / 2.0 * float(own / 7 % 4), PICTURE_SIZE, Color.WHITE, 0.0, own / 31 % 2 == 1):
			_stand_in(on, where, Grid.HALF_TILE.x * STAND_IN_SIZE, float(own % 628) / 100.0)


## One of them drawn here, for while the slot is empty: three spikes on the ground, one standing up, whichever way it fell.
static func _stand_in(on: CanvasItem, at: Vector2, size: float, turned: float):
	var width := size * 0.26
	var tips: Array = []
	for index in 3:
		var angle := turned + TAU / 3.0 * float(index)
		# Seen from above and in front: flatter than it is wide.
		tips.append(at + Vector2(cos(angle), sin(angle) * 0.62) * size)
	tips.append(at + Vector2(0.0, -size * 1.05))
	for tip in tips:
		on.draw_line(at + Vector2(0.0, size * 0.16), tip + Vector2(0.0, size * 0.16), Color(0.0, 0.0, 0.0, 0.35), width * 1.5)
	for tip in tips:
		on.draw_line(at, tip, Color(0.16, 0.18, 0.22, 0.95), width * 1.7)
	for tip in tips:
		on.draw_line(at, at.lerp(tip, 0.94), Color(0.66, 0.71, 0.79, 1.0), width)
	on.draw_circle(tips[3], width * 0.55, Color(0.95, 0.97, 1.0, 1.0))
