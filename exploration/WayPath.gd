extends Node2D
class_name WayPath
## The way, on the ground: a line of dots from whoever leads here to what MapMemory.way leads to - the newest pin, else the quest
## followed, else a stealth map's goal - when GameSettings.way_path is on (the designer, 2026-12-11: "give the player the option for the
## arrows and maybe even pathfinding", each by itself). The other way of showing it is the arrow at the screen's edge (WayArrow).
##
## It is worked out by RouteSearch, a little each frame: over ground the party has seen, through the doors it could open, round the
## traps and guards it knows of. Where the ground seen does not go all the way, it leads to where there is more to see. To a quest's
## neighbourhood it goes as far as the shaded ground and no further. Nothing here walks anybody, and nothing is drawn headless; the
## route itself is worked out all the same, for a suite. Numbers PROPOSAL.

const RouteSearch := preload("res://exploration/RouteSearch.gd")

## How long a frame may be given to looking for the way, and how soon it is looked for again: after leaving it, and while on it (a
## guard has moved, a door has opened).
const LOOK_MILLISECONDS := 1.5
const AGAIN_MS := 300
const AGAIN_ANYWAY_MS := 2000
## While it leads only to where there is more to see, and more has been seen meanwhile.
const AGAIN_FURTHER_MS := 700
## The dots: how far apart, how big, how fast they drift along, and how far on from the lead they are at their brightest, all in tiles.
const EVERY := 0.5
const DOT := 0.055
const DRIFT := 0.35
const BRIGHT_FOR := 10.0
const SLOWLY := 0.3
## No dots further on than this: past any screen's edge.
const DRAWN_FOR := 40.0

## It has been worked out afresh, for the map screen to draw.
signal found

var memory: MapMemory = null
## What it leads to ("pin", "quest", "goal"), and whether it gets there.
var kind := ""
var goes_all_the_way := false

## The tiles of it from the lead on, for a suite and the map screen.
var route: Array[Vector2i]:
	get:
		return _tiles.slice(_on)

var _tiles: Array[Vector2i] = []
## How far along `_tiles` the lead is.
var _on := 0
var _to := {}
var _search: RefCounted = null
var _asked_ms := -100000
var _asked_from := Vector2i(-99999, -99999)
var _looked_at := {}
## The curve through it, in this node's space, and how long it is up to each point.
var _line := PackedVector2Array()
var _along := PackedFloat32Array()
## And where each point lies on raised ground, the z to draw it at there (0 on the floor); the nodes that draw at them, by z.
var _high := PackedInt32Array()
var _over := {}
var _drift := 0.0
var _shown := 0.0


func _ready():
	# Looked for while the map screen holds the game, too.
	process_mode = Node.PROCESS_MODE_ALWAYS
	z_as_relative = false
	z_index = ExplorationParty.PARTY_Z_BOTTOM - 1
	var plain := CanvasItemMaterial.new()
	plain.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	material = plain


func _process(delta: float):
	if memory == null or not is_instance_valid(memory) or memory.scene == null or memory.scene.get("_tile_map") == null:
		return
	if not GameSettings.way_path():
		_forget()
	else:
		_keep_to_it()
		_look()
	var wanted: bool = _tiles.size() > 1 and not memory.scene.get("ui_hidden") and not memory.scene.is_holding()
	_shown = move_toward(_shown, 1.0 if wanted else 0.0, delta / SLOWLY)
	visible = _shown > 0.0
	if visible and LightView.shown():
		_drift = fposmod(_drift + delta * DRIFT, EVERY)
		_place_the_dots()
		queue_redraw()


## Looks for the way afresh: what it leads to has changed, or what the player chose.
func think_again():
	_asked_ms = -100000
	_asked_from = Vector2i(-99999, -99999)
	_search = null
	if memory != null:
		memory.forget_the_way()
	if GameSettings.way_path() and memory != null and memory.scene != null and memory.scene.get("_tile_map") != null:
		_keep_to_it()
		_look()
	else:
		_forget()


func _forget():
	_tiles = []
	_on = 0
	_to = {}
	_search = null
	_line = PackedVector2Array()
	goes_all_the_way = false
	kind = ""


func _here() -> Vector2i:
	return Vector2i(memory.standing_at().floor())


## Where it leads now, and how far along it the lead has come.
func _keep_to_it():
	var to := memory.led_to()
	if to.is_empty():
		_forget()
		return
	if _to.is_empty() or to.at != _to.at or to.reach != _to.reach:
		_forget()
		_to = to
		_asked_ms = -100000
		_asked_from = Vector2i(-99999, -99999)
		_looked_at = {}
	kind = to.kind
	var here := _here()
	for i in range(_on, mini(_on + 6, _tiles.size())):
		if _tiles[i] == here:
			_on = i
			return


## Whether the lead is on it still, or a tile off it.
func _is_on_it() -> bool:
	var here := _here()
	for i in range(_on, mini(_on + 3, _tiles.size())):
		if maxi(absi(_tiles[i].x - here.x), absi(_tiles[i].y - here.y)) <= 1:
			return true
	return false


## Whether to look for it afresh, `since` milliseconds after the last time.
func _wants_another(here: Vector2i, since: int) -> bool:
	# Standing still: only while it does not get there, in case more has been seen, or a door has opened.
	if here == _asked_from:
		return not goes_all_the_way and since >= AGAIN_ANYWAY_MS
	if not _is_on_it():
		return since >= AGAIN_MS
	return since >= (AGAIN_ANYWAY_MS if goes_all_the_way else AGAIN_FURTHER_MS)


func _look(milliseconds: float = LOOK_MILLISECONDS):
	if _to.is_empty():
		return
	var now := Time.get_ticks_msec()
	if _search == null:
		var here := _here()
		# Come to the end of one that only led to more to see: on from there.
		if not goes_all_the_way and _tiles.size() > 1 and _on >= _tiles.size() - 2:
			_looked_at[_tiles[-1]] = true
			_asked_ms = mini(_asked_ms, now - AGAIN_MS)
			_asked_from = Vector2i(-99999, -99999)
		var since := now - _asked_ms
		if not _wants_another(here, since):
			return
		_asked_ms = now
		_asked_from = here
		_search = RouteSearch.new(memory.scene, here, Vector2i(_to.at.floor())).guide(_to.at, _to.reach, memory.scene.doors_to_open())
		_search.looked_at = _looked_at
	if not _search.run(milliseconds if LightView.shown() else -1.0):
		return
	var done: RefCounted = _search
	_search = null
	goes_all_the_way = done.there
	_tiles = [done.from] as Array[Vector2i]
	_tiles.append_array(done.route.filter(func(tile): return tile != done.from))
	_on = 0
	_keep_to_it()
	_lay_the_line()
	found.emit()


## The curve through the middles of its tiles, corners rounded, as high as the ground is drawn there.
func _lay_the_line():
	_line = PackedVector2Array()
	_along = PackedFloat32Array()
	_high = PackedInt32Array()
	if _tiles.size() < 2:
		return
	var depth = memory.scene.get("depth_view")
	if depth != null and not is_instance_valid(depth):
		depth = null
	var points := PackedVector2Array()
	var high := PackedInt32Array()
	for tile in _tiles:
		var at := memory.point_at(Vector2(tile) + Vector2(0.5, 0.5))
		var lift: float = depth.height_at(tile) if depth != null else 0.0
		points.append(to_local(at - Vector2(0.0, lift)))
		high.append(Depth.z_at(at.y, depth._top) if lift > 0.0 else 0)
	for again in 2:
		var rounder := PackedVector2Array([points[0]])
		var rounder_high := PackedInt32Array([high[0]])
		for i in points.size() - 1:
			rounder.append(points[i].lerp(points[i + 1], 0.25))
			rounder.append(points[i].lerp(points[i + 1], 0.75))
			rounder_high.append_array([high[i], high[i + 1]])
		rounder.append(points[-1])
		rounder_high.append(high[-1])
		points = rounder
		high = rounder_high
	_line = points
	_high = high
	var length := 0.0
	for i in points.size():
		if i > 0:
			length += points[i].distance_to(points[i - 1])
		_along.append(length)


## How far along the curve is nearest to `point`.
func _nearest(point: Vector2) -> float:
	var best := 0.0
	var gap := INF
	for i in _line.size() - 1:
		var on := Geometry2D.get_closest_point_to_segment(point, _line[i], _line[i + 1])
		var away := on.distance_squared_to(point)
		if away < gap:
			gap = away
			best = _along[i] + on.distance_to(_line[i])
	return best


## Every dot and the ring at the end, worked out for this frame: z (0 on the floor) -> [[where, how big, colour, whether a ring]].
var _dots := {}


func _place_the_dots():
	_dots = {}
	if _line.size() >= 2:
		var tile := float(Grid.TILE_SIZE)
		var colour: Color = WayArrow.COLOURS.get(kind, MapScreen.PIN).lightened(0.15)
		var starts := _nearest(to_local(memory.point_at(memory.standing_at())))
		var ends := _along[-1]
		var to_the_spot: bool = goes_all_the_way and _to.get("reach", 0.0) <= 0.0
		var i := 0
		var at := (ceilf(starts / (tile * EVERY)) + _drift / EVERY) * tile * EVERY
		while at < minf(ends, starts + DRAWN_FOR * tile):
			while i < _along.size() - 2 and _along[i + 1] < at:
				i += 1
			var piece := _along[i + 1] - _along[i]
			var share := (at - _along[i]) / piece if piece > 0.0 else 0.0
			var on := (at - starts) / tile
			var strength := clampf((on - 0.35) / 0.6, 0.0, 1.0) * clampf(1.4 - on / (BRIGHT_FOR * 2.0), 0.35, 1.0)
			# One that only leads to more to see, or to the edge of a neighbourhood, goes out as it ends.
			if not to_the_spot:
				strength *= clampf((ends - at) / (tile * 2.0), 0.0, 1.0)
			_dots.get_or_add(_high[i if share < 0.5 else i + 1], []).append([_line[i].lerp(_line[i + 1], share), tile * DOT, Color(colour, strength * _shown), false])
			at += tile * EVERY
		if to_the_spot:
			var pulse := 1.0 + 0.06 * sin(Time.get_ticks_msec() / 260.0)
			_dots.get_or_add(_high[-1], []).append([_line[-1], tile * 0.2 * pulse, Color(colour, _shown), true])
	# What lies on raised ground is drawn over that row of it, each row by a node of its own.
	for z in _dots:
		if z > 0 and not _over.has(z):
			var row := Node2D.new()
			row.z_as_relative = false
			row.z_index = z
			row.material = material
			row.draw.connect(func(): _draw_dots(row, z))
			add_child(row)
			_over[z] = row
	for z in _over:
		_over[z].queue_redraw()


func _draw():
	_draw_dots(self, 0)


func _draw_dots(on: Node2D, z: int):
	var tile := float(Grid.TILE_SIZE)
	for dot in _dots.get(z, []):
		var colour: Color = dot[2]
		if dot[3]:
			on.draw_arc(dot[0], dot[1], 0.0, TAU, 40, Color(0, 0, 0, 0.35 * colour.a), tile * 0.05, true)
			on.draw_arc(dot[0], dot[1], 0.0, TAU, 40, colour, tile * 0.028, true)
		else:
			on.draw_circle(dot[0], dot[1] + tile * 0.02, Color(0, 0, 0, 0.35 * colour.a))
			on.draw_circle(dot[0], dot[1], colour)
