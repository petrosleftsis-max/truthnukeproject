extends Node2D
## What a Sluice has on its floor and on its water, to look at (docs/proposals_2026-12-04_elements.md, "The drain, further"; the designer,
## 2026-12-10). Loaded by path, no class_name; one to each sluice while there is a view to show it in (dress), on a map and in a fight,
## a child of the TileMap under the water going down (SluiceWater) with what floats over it (`afloat`).
##
## For every sluice: where the water stood, a dark line about the rim once it has gone (on the faces of the walls to the north it is
## DepthView's to draw, higher). By its Sluice's choice: leaves and planks afloat that drift to the drain, fish left flapping while the
## floor is wet, and a grate. Placeholders drawn here until there is a picture in each slot. Nothing in it is a rule; every number
## PROPOSAL.

const GRATE_PICTURE := "res://art/fx/sluice/grate.png"
const LEAF_PICTURE := "res://art/fx/sluice/leaf.png"
const PLANK_PICTURE := "res://art/fx/sluice/plank.png"
const FISH_PICTURE := "res://art/fx/sluice/fish.png"

## How far down the water is when the grate begins to gurgle, and how often it drips after.
const GURGLES_AT := 0.84
const DRIPS_EVERY := Vector2(2.2, 5.0)
## How wide the line about the rim is.
const LINE := 16.0
## One in this many things afloat is a plank.
const PLANK_EVERY := 4

var sluice: Sluice = null
## The water going, coming or only its wet (SluiceWater), while there is any.
var water: Node2D = null
var afloat: Node2D = null
var _tile_map: TileMap = null
var _root: Node = null
var _drain := Vector2.ZERO
## [{"at", "plank", "turn", "size", "share"}] and [{"tile", "at", "turn", "late"}].
var _things: Array = []
var _fish: Array = []
var _furthest := 1.0
var _gurgled := false
var _drip := 1.0
var _shown_line := -1.0
var _clock := 0.0


## One for `of_sluice`, under `tile_map`, whose scene is `root`.
static func dress(of_sluice: Sluice, tile_map: TileMap, root: Node) -> Node2D:
	var bed: Node2D = load("res://exploration/SluiceBed.gd").new()
	bed.name = "SluiceBed"
	bed.start(of_sluice, tile_map, root)
	return bed


func start(of_sluice: Sluice, tile_map: TileMap, root: Node):
	sluice = of_sluice
	_tile_map = tile_map
	_root = root
	var pool := sluice.pool(tile_map, root)
	if pool.is_empty():
		return
	_drain = tile_map.map_to_local(sluice.drain_tile(tile_map, root))
	for tile in pool:
		_furthest = maxf(_furthest, tile_map.map_to_local(tile).distance_to(_drain))
	# The same every time it is looked at.
	var chance := RandomNumberGenerator.new()
	chance.seed = hash([pool.keys()[0], pool.size()])
	var tiles := pool.keys()
	for i in sluice.things_afloat:
		var tile: Vector2i = tiles[chance.randi() % tiles.size()]
		_things.append({"at": tile_map.map_to_local(tile) + Vector2(chance.randf_range(-0.3, 0.3), chance.randf_range(-0.3, 0.3)) * Grid.TILE_SIZE,
			"plank": i % PLANK_EVERY == PLANK_EVERY - 1, "turn": chance.randf_range(0.0, TAU), "size": chance.randf_range(0.75, 1.25),
			"share": chance.randf_range(0.45, 0.9)})
	# The fish are caught where the water goes last, but never on the drain.
	var order := sluice.going_order(tile_map, root)
	var late := order.slice(int(order.size() * 0.55), maxi(order.size() - 1, 1))
	for i in sluice.fish_left:
		var tile: Vector2i = late[chance.randi() % late.size()] if not late.is_empty() else order[0]
		_fish.append({"tile": tile, "at": tile_map.map_to_local(tile) + Vector2(chance.randf_range(-0.3, 0.3), chance.randf_range(-0.3, 0.3)) * Grid.TILE_SIZE,
			"turn": chance.randf_range(0.0, TAU), "late": chance.randf_range(0.0, 1.5)})
	if not _things.is_empty():
		afloat = _Afloat.new()
		afloat.name = "SluiceAfloat"
		afloat.bed = self


func _exit_tree():
	if afloat != null and is_instance_valid(afloat):
		afloat.queue_free()


## How far down its water is now, 0 full to 1 gone.
func level() -> float:
	if water != null and is_instance_valid(water):
		return water.level
	return 1.0 if sluice != null and is_instance_valid(sluice) and sluice.dry else 0.0


func _wet() -> float:
	return water._damp if water != null and is_instance_valid(water) and not water.filling else 0.0


func _process(delta: float):
	if sluice == null or not is_instance_valid(sluice):
		return
	_clock += delta
	var down := level()
	var flapping := not _fish.is_empty() and down > 0.3 and (_wet() > 0.0 or down < 1.0)
	if flapping or not is_equal_approx(_shown_line, sluice.line_shown) or (down > 0.0 and down < 1.0):
		_shown_line = sluice.line_shown
		queue_redraw()
	if afloat != null and is_instance_valid(afloat) and down < 1.0:
		afloat.queue_redraw()
	if not sluice.grate:
		return
	var going: bool = water != null and is_instance_valid(water) and not water.filling
	if not going or down < GURGLES_AT - 0.2:
		_gurgled = false
	elif down >= GURGLES_AT and down < 1.0 and not _gurgled:
		_gurgled = true
		MapFeel.sound(&"gurgle", -7.0, 1.0, _tile_map.to_global(_drain))
	if down >= 1.0 and _wet() > 0.05:
		_drip -= delta
		if _drip <= 0.0:
			_drip = randf_range(DRIPS_EVERY.x, DRIPS_EVERY.y)
			MapFeel.sound(&"drip", lerpf(-20.0, -12.0, _wet()), randf_range(0.9, 1.15), _tile_map.to_global(_drain))


func _draw():
	if sluice == null or _tile_map == null:
		return
	if sluice.line_shown > 0.01:
		_draw_the_line(sluice.line_shown)
	var goes := sluice.drain_tile(_tile_map, _root)
	if sluice.grate and sluice.floor_at(goes):
		_draw_the_grate()
	var wet := _wet()
	if wet > 0.0:
		for fish in _fish:
			if sluice.floor_at(fish.tile) and not _covered(fish.at):
				_draw_fish(fish, wet)


## Whether the water going down is still over `at`.
func _covered(at: Vector2) -> bool:
	return level() < 1.0 and at.distance_to(_drain) < _furthest * (1.0 - level()) * 0.8


## Where the water stood, along each side of the rim but the north, which the wall's own face shows (DepthView).
func _draw_the_line(share: float):
	var pool := sluice.pool(_tile_map, _root)
	var size := float(Grid.TILE_SIZE)
	for tile in pool:
		var middle := _tile_map.map_to_local(tile)
		var strong := 1.0 if pool[tile] == Combat.Water.DEEP else 0.6
		for side in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.DOWN]:
			if pool.has(tile + side):
				continue
			var edge := middle + Vector2(side) * size * 0.5
			var along := Vector2(absi(side.y), absi(side.x)) * size
			var inward := -Vector2(side)
			for band in 3:
				var deep := inward * LINE * float(band)
				var from := edge + deep - along * 0.5
				draw_rect(Rect2(from, along + inward * LINE).abs(), Color(0.05, 0.1, 0.08, [0.42, 0.26, 0.12][band] * share * strong))
			# Weed here and there along it.
			for i in 4:
				var pick := hash([tile, side, i])
				if pick % 3 == 0:
					continue
				var at := edge - along * 0.5 + along * (float(pick % 97) / 97.0)
				draw_line(at, at + inward * (14.0 + float(pick % 23)) + along * 0.05, Color(0.17, 0.3, 0.17, 0.75 * share * strong), 5.0)


func _draw_the_grate():
	var picture := MoveFeel.picture(GRATE_PICTURE)
	var size := Vector2.ONE * Grid.TILE_SIZE
	if picture != null:
		draw_texture_rect(picture, Rect2(_drain - size * 0.5, size), false)
		return
	var r := Grid.TILE_SIZE * 0.34
	draw_circle(_drain, r + 12.0, Color(0.2, 0.21, 0.22))
	draw_circle(_drain, r, Color(0.02, 0.03, 0.04))
	for i in range(-3, 4):
		var x := r * float(i) / 3.6
		var half := sqrt(maxf(r * r - x * x, 0.0))
		draw_line(_drain + Vector2(x, -half), _drain + Vector2(x, half), Color(0.36, 0.37, 0.38), 9.0)
		draw_line(_drain + Vector2(x - 3.0, -half), _drain + Vector2(x - 3.0, half), Color(0.52, 0.53, 0.53, 0.7), 2.5)
	draw_line(_drain + Vector2(-r, 0), _drain + Vector2(r, 0), Color(0.3, 0.31, 0.32), 9.0)
	draw_arc(_drain, r + 5.0, 0.0, TAU, 48, Color(0.42, 0.43, 0.44), 12.0)


## A fish on the wet floor: flapping hard at first, then now and then, then only lying there as the floor dries round it.
func _draw_fish(fish: Dictionary, wet: float):
	var strength := smoothstep(0.35, 0.95, wet)
	var beat := _clock * 9.0 + float(fish.late) * 4.0
	# In bursts, with a rest between.
	var burst := smoothstep(0.1, 0.5, sin(_clock * 1.7 + float(fish.late) * 5.0)) * strength
	var flap := sin(beat) * burst
	var hop := absf(sin(beat * 0.5)) * burst * 16.0
	var fade := smoothstep(0.0, 0.15, wet)
	var turn: float = fish.turn + flap * 0.35
	var shown := Transform2D(turn, fish.at - Vector2(0.0, hop))
	draw_circle(fish.at + Vector2(0, 6), 22.0, Color(0, 0, 0, 0.16 * fade))
	draw_set_transform_matrix(shown)
	var picture := MoveFeel.picture(FISH_PICTURE)
	if picture != null:
		draw_texture_rect(picture, Rect2(Vector2(-40, -24), Vector2(80, 48)), false, Color(1, 1, 1, fade))
	else:
		var body := PackedVector2Array()
		for i in 17:
			var t := float(i) / 16.0
			body.append(Vector2(lerpf(-34.0, 26.0, t), -sin(t * PI) * 12.0 + flap * 5.0 * (1.0 - t)))
		for i in 17:
			var t := 1.0 - float(i) / 16.0
			body.append(Vector2(lerpf(-34.0, 26.0, t), sin(t * PI) * 12.0 + flap * 5.0 * (1.0 - t)))
		# Its two ends are points shared by both sides: once is enough.
		body.remove_at(17)
		body.remove_at(body.size() - 1)
		draw_colored_polygon(body, Color(0.55, 0.66, 0.7, fade))
		draw_colored_polygon(PackedVector2Array([Vector2(-30, flap * 6.0), Vector2(-50, -13 + flap * 14.0), Vector2(-50, 13 + flap * 14.0)]), Color(0.42, 0.54, 0.6, fade))
		draw_line(Vector2(-20, 3), Vector2(16, 4), Color(0.85, 0.9, 0.9, 0.6 * fade), 3.0)
		draw_circle(Vector2(17, -3), 2.6, Color(0.05, 0.05, 0.08, fade))
	draw_set_transform_matrix(Transform2D.IDENTITY)


## What floats on it, over the water: bobbing where it lies, then in towards the drain as the water goes from under it, round and down.
class _Afloat extends Node2D:
	var bed: Node2D = null

	## Where `thing` is now, and how much of it there is left to see: [place, turn, share].
	func where(thing: Dictionary, down: float) -> Array:
		var out: Vector2 = thing.at - bed._drain
		var far := out.length()
		var swing: float = sin(bed._clock * 0.5 + float(thing.turn)) * 7.0
		# No further out than there is water under it.
		var reach: float = bed._furthest * float(thing.share) * pow(1.0 - down, 1.15)
		var now: float = minf(far, reach) if down > 0.0 else far
		var gone_in: float = 1.0 - now / maxf(far, 1.0)
		var turn_in: float = gone_in * gone_in * 4.5 + (bed._clock * 2.4 if now < Grid.TILE_SIZE * 0.7 and down > 0.5 else 0.0)
		var at: Vector2 = bed._drain + (out / maxf(far, 1.0) * now).rotated(turn_in)
		at += Vector2(swing, cos(bed._clock * 0.4 + float(thing.turn) * 2.0) * 5.0) * (1.0 - down)
		var left := 1.0
		# A plank will not go through a grate: it is left lying on it.
		if thing.plank and bed.sluice.grate:
			left = 1.0
		elif down > 0.0:
			left = smoothstep(0.02, 0.3, now / Grid.TILE_SIZE)
		return [at, float(thing.turn) + turn_in * 1.4 + sin(bed._clock * 0.3 + float(thing.turn)) * 0.12, left]

	func _draw():
		if bed == null or not is_instance_valid(bed) or bed.sluice == null or not is_instance_valid(bed.sluice):
			return
		var down: float = bed.level()
		if not bed.sluice.stained and down >= 1.0:
			return
		for thing in bed._things:
			if down >= 1.0 and not (thing.plank and bed.sluice.grate):
				continue
			var now := where(thing, down)
			if now[2] <= 0.01:
				continue
			draw_set_transform(now[0], now[1], Vector2.ONE * float(thing.size) * lerpf(0.4, 1.0, now[2]))
			var fade: float = now[2]
			var picture := MoveFeel.picture(bed.PLANK_PICTURE if thing.plank else bed.LEAF_PICTURE)
			if picture != null:
				draw_texture_rect(picture, Rect2(-picture.get_size() * 0.5, picture.get_size()), false, Color(1, 1, 1, fade))
			elif thing.plank:
				draw_rect(Rect2(-46, -9, 92, 22), Color(0, 0, 0, 0.18 * fade))
				draw_rect(Rect2(-46, -11, 92, 20), Color(0.42, 0.31, 0.2, fade))
				draw_line(Vector2(-42, -4), Vector2(38, -5), Color(0.55, 0.42, 0.28, fade), 2.5)
				draw_line(Vector2(-36, 4), Vector2(43, 3), Color(0.3, 0.21, 0.13, fade), 2.5)
			else:
				var leaf := PackedVector2Array([Vector2(-16, 0), Vector2(-6, -8), Vector2(7, -7), Vector2(17, 0), Vector2(7, 7), Vector2(-6, 8)])
				var tints := [Color(0.55, 0.42, 0.2), Color(0.42, 0.45, 0.22), Color(0.6, 0.33, 0.18)]
				draw_colored_polygon(leaf, Color(tints[hash(thing.at) % 3], fade))
				draw_line(Vector2(-20, 0), Vector2(14, 0), Color(0.3, 0.22, 0.12, fade), 2.0)
		draw_set_transform(Vector2.ZERO)
