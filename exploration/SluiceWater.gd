extends Node2D
## A Sluice's water going down, or coming back, to look at (the designer, 2026-12-10: "Have the water that is being drained, disappear
## more smooth"). Loaded by path, no class_name. ExplorationScene "Sluices" makes one over the floor it has already laid: the water that
## was there, drawn from its own tiles (or a WaterPatch's colour), leaves the rim first and goes in towards the deepest place - furthest
## from every edge - paler as it thins, with a line of foam where it ends and a slow turn about the drain. It leaves the stone wet, with
## puddles where the floor lies low, which dry over DRY_SECONDS. Filling is the same the other way round, from the deepest place out.
## In a fight it goes part of the way and waits there for the next round (run_to; Combat "Levers and sluices").
##
## Only a look but for one thing: a tile that was too deep to walk into is given over as the water leaves it (`left`), not before. With
## no view to show it in, none of this is made and the water goes at once. Every number PROPOSAL.

const DRAIN_SECONDS := 4.5
const FILL_SECONDS := 4.5
## As long as the floor is wet for prints, fire and ice too (MapElements.WET_BEATS).
const DRY_SECONDS := 60.0
## How many pixels a tile the picture of how deep it is has, and how uneven the floor is, as a share of the whole depth.
const SUB := 4
const ROUGH := 0.22

## The water has left these tiles.
signal left(tiles: Array)
## It is all gone, or all back.
signal over

const SHADER := """
shader_type canvas_item;
uniform sampler2D deep : filter_linear, repeat_disable;
uniform sampler2D uneven : filter_linear, repeat_enable;
uniform vec2 from = vec2(0.0);
uniform vec2 size = vec2(1.0);
uniform vec2 drain = vec2(0.0);
uniform float level = 0.0;
uniform float rough = 0.22;
uniform float damp = 0.0;
uniform float whirl = 0.0;
uniform float tile = 256.0;
varying vec2 here;
void vertex() {
	here = VERTEX;
}
void fragment() {
	float lie = texture(uneven, here / (tile * 5.0)).r;
	float fine = texture(uneven, here / (tile * 1.7) + vec2(TIME * 0.01, 0.0)).r;
	float depth = texture(deep, (here - from) / size).r;
	// How deep the water is here now: below nothing, it has gone.
	float now = depth + (lie - 0.5) * rough + (fine - 0.5) * 0.04 - mix(-rough * 0.5 - 0.02, 1.0 + rough * 0.5 + 0.02, level);
	float there = smoothstep(0.0, 0.02, now);
	float well_in = smoothstep(0.0, 0.3, now);
	float going = smoothstep(0.0, 0.08, level) * smoothstep(1.0, 0.9, level);
	// A slow turn about the drain, quicker near it.
	vec2 out_from = (here - drain) / tile;
	float far = length(out_from);
	float turn = atan(out_from.y, out_from.x) / 6.2831853;
	float streak = texture(uneven, vec2(turn * 2.0 + TIME * 0.12 + 0.5 / (far + 0.6), far * 0.35 + TIME * 0.22)).r;
	vec4 water = COLOR;
	water.rgb = mix(water.rgb, water.rgb * 0.72 + vec3(0.2), smoothstep(0.52, 0.74, streak) * 0.5 * going);
	water.a *= there * mix(0.42, 1.0, mix(1.0, well_in, smoothstep(0.0, 0.12, level)));
	// The last of it going down in a whirl: arms winding in to a dark eye.
	float eye = whirl * smoothstep(0.35, 0.8, level) * smoothstep(1.0, 0.96, level) * smoothstep(1.5, 0.1, far);
	float arms = smoothstep(0.45, 0.95, sin(turn * 6.2831853 * 3.0 + 5.0 / (far + 0.35) + TIME * 7.0) * 0.5 + 0.5);
	water.rgb = mix(water.rgb, vec3(0.86, 0.94, 0.97), arms * eye * 0.55);
	water.rgb = mix(water.rgb, vec3(0.02, 0.05, 0.08), smoothstep(0.28, 0.06, far) * eye);
	// Foam along the edge that moves.
	float line = smoothstep(0.0, 0.012, now) * smoothstep(0.06, 0.02, now + (fine - 0.5) * 0.05) * going;
	water = mix(water, vec4(0.92, 0.97, 1.0, 0.85), line * 0.8);
	// The floor it leaves: wet, with a few puddles in its hollows, drying slowly from the high places down; the puddles last.
	float low = texture(uneven, here / (tile * 9.0) + vec2(0.37, 0.61)).r;
	float wet = smoothstep(0.0, 0.55, damp * 1.35 - low * 0.8) * (1.0 - there);
	float puddle = smoothstep(0.33, 0.25, low + (fine - 0.5) * 0.05 + (1.0 - damp) * 0.1) * (1.0 - there) * smoothstep(0.0, 0.2, damp);
	vec4 floor_wet = mix(vec4(0.03, 0.06, 0.09, 0.36 * wet), vec4(0.26, 0.42, 0.47, 0.5), puddle);
	floor_wet.a = mix(0.36 * wet, 0.5, puddle);
	COLOR = mix(floor_wet, water, water.a / max(water.a + floor_wet.a * (1.0 - water.a), 0.0001));
	COLOR.a = water.a + floor_wet.a * (1.0 - water.a);
}
"""

var filling := false
## 0 full, 1 all gone.
var level := 0.0
var _tile_map: TileMap = null
## tile -> {"texture", "region", "colour"} to draw, or {"colour"} alone.
var _cells := {}
## [{"tile", "at"}], by the level each is left at, soonest first.
var _leaving: Array = []
var _elapsed := 0.0
var _done := false
var _damp := 0.0
## Where this run of it began, where it goes, and how long it takes (run_to).
var _begun_at := 0.0
var _goal := 1.0
var _takes := DRAIN_SECONDS
## How wet the floor is kept, 0 to 1, for a fight that counts it by the round; below 0 it dries by itself.
var damp_wanted := -1.0
## The Sluice whose water it is, its line on the walls kept in step.
var sluice: Sluice = null
## Where the water goes, in the tile map's coordinates.
var drain_at := Vector2.ZERO


## The water of `tiles` (tile -> [source, atlas, alternative], as Sluice keeps them) and of `patches` (WaterPatch), over `tile_map`.
## Filling, it comes over a floor `still_wet` (0 to 1) from the last time.
func start(tile_map: TileMap, tiles: Dictionary, patches: Array, fills: bool = false, still_wet: float = 0.0):
	_tile_map = tile_map
	filling = fills
	level = 1.0 if filling else 0.0
	run_to(0.0 if filling else 1.0, FILL_SECONDS if filling else DRAIN_SECONDS)
	_damp = still_wet if filling else 1.0
	name = "SluiceWater"
	texture_filter = tile_map.texture_filter
	for tile in tiles:
		var source := tile_map.tile_set.get_source(tiles[tile][0]) as TileSetAtlasSource
		if source == null:
			continue
		var data := source.get_tile_data(tiles[tile][1], tiles[tile][2])
		_cells[tile] = {"texture": source.texture, "region": source.get_tile_texture_region(tiles[tile][1]),
			"colour": data.modulate if data != null else Color.WHITE}
	for patch in patches:
		for tile in patch.covers(patch.first_tile(tile_map)):
			_cells[tile] = {"colour": patch.colour}
	var made := ShaderMaterial.new()
	var shader := Shader.new()
	shader.code = SHADER
	made.shader = shader
	material = made
	_sound_the_depth(made)
	made.set_shader_parameter("rough", ROUGH)
	made.set_shader_parameter("tile", float(Grid.TILE_SIZE))
	made.set_shader_parameter("uneven", _noise())
	made.set_shader_parameter("whirl", 1.0 if sluice != null and (sluice.things_afloat > 0 or sluice.grate) else 0.0)
	_tell()


## Goes on from where it is to `to` (0 full, 1 all gone), over `seconds`, and waits there if that is neither end.
func run_to(to: float, seconds: float):
	_begun_at = level
	_goal = to
	_takes = maxf(seconds, 0.01)
	_elapsed = 0.0
	_done = false


## Whether it is at rest part of the way.
func waits() -> bool:
	return not _done and _elapsed >= _takes and _goal > 0.0 and _goal < 1.0


## Only the wet it left, `share` (0 to 1) of it: for a floor still wet as a map or a fight comes up on it.
func only_wet(share: float):
	filling = false
	level = 1.0
	_done = true
	_damp = share
	_leaving.clear()
	_tell()


## How far down it is once it has left `gone` (a Dictionary by tile).
func level_after(gone: Dictionary) -> float:
	var most := 0.0
	for each in _leaving:
		if gone.has(each.tile):
			most = maxf(most, each.at)
	return clampf(most, 0.02, 0.98)


## Every tile it covers.
func tiles() -> Array:
	return _cells.keys()


## How deep it is all over, as a picture: 0 at the rim, 1 at the drain. Half by how far from the rim, half by how near the drain, so it
## closes in on one place whatever its shape.
func _sound_the_depth(made: ShaderMaterial):
	if _cells.is_empty():
		return
	var rect := Rect2i(_cells.keys()[0], Vector2i.ONE)
	for tile in _cells:
		rect = rect.expand(tile).expand(tile + Vector2i.ONE)
	rect = rect.grow(1)
	var wide := rect.size.x * SUB
	var high := rect.size.y * SUB
	var away := PackedFloat32Array()
	away.resize(wide * high)
	for y in high:
		for x in wide:
			@warning_ignore("integer_division")
			away[y * wide + x] = 9999.0 if _cells.has(rect.position + Vector2i(x / SUB, y / SUB)) else 0.0
	# Twice over the picture, there and back, each place asking those beside it already asked.
	for y in range(1, high - 1):
		for x in range(1, wide - 1):
			var i := y * wide + x
			away[i] = minf(away[i], minf(minf(away[i - 1], away[i - wide]) + 1.0, minf(away[i - wide - 1], away[i - wide + 1]) + 1.414))
	var most := 0.0
	for y in range(high - 2, 0, -1):
		for x in range(wide - 2, 0, -1):
			var i := y * wide + x
			away[i] = minf(away[i], minf(minf(away[i + 1], away[i + wide]) + 1.0, minf(away[i + wide - 1], away[i + wide + 1]) + 1.414))
			most = maxf(most, away[i])
	# The drain: the deepest place, the one nearest the middle of it all if there are several.
	var middle := Vector2(wide, high) / 2.0
	var drain := middle
	var nearest := INF
	var furthest := 1.0
	for y in high:
		for x in wide:
			if away[y * wide + x] >= most - 0.01 and Vector2(x, y).distance_to(middle) < nearest:
				nearest = Vector2(x, y).distance_to(middle)
				drain = Vector2(x, y)
	if sluice != null:
		var goes: Vector2i = sluice.drain_tile(_tile_map, _tile_map.get_parent())
		if rect.has_point(goes):
			drain = Vector2((goes - rect.position) * SUB) + Vector2.ONE * (SUB / 2.0 - 0.5)
	for y in high:
		for x in wide:
			if away[y * wide + x] > 0.0:
				furthest = maxf(furthest, Vector2(x, y).distance_to(drain))
	var picture := Image.create(wide, high, false, Image.FORMAT_R8)
	for y in high:
		for x in wide:
			var far: float = away[y * wide + x]
			var depth := 0.5 * far / maxf(most, 1.0) + 0.5 * (1.0 - Vector2(x, y).distance_to(drain) / furthest) if far > 0.0 else 0.0
			picture.set_pixel(x, y, Color(depth, 0.0, 0.0))
	var half := Vector2.ONE * Grid.TILE_SIZE / 2.0
	var corner := _tile_map.map_to_local(rect.position) - half
	made.set_shader_parameter("deep", ImageTexture.create_from_image(picture))
	made.set_shader_parameter("from", corner)
	made.set_shader_parameter("size", Vector2(rect.size) * Grid.TILE_SIZE)
	drain_at = corner + (drain + Vector2.ONE * 0.5) * Grid.TILE_SIZE / SUB
	made.set_shader_parameter("drain", drain_at)
	for tile in _cells:
		var at: Vector2i = (tile - rect.position) * SUB + Vector2i.ONE * int(SUB / 2.0)
		_leaving.append({"tile": tile, "at": inverse_lerp(-ROUGH * 0.5, 1.0 + ROUGH * 0.5, picture.get_pixelv(at).r + ROUGH * 0.2)})
	_leaving.sort_custom(func(a, b): return a.at < b.at)


func _noise() -> NoiseTexture2D:
	var noise := NoiseTexture2D.new()
	noise.seamless = true
	noise.width = 256
	noise.height = 256
	var pattern := FastNoiseLite.new()
	pattern.frequency = 0.02
	pattern.seed = 31
	noise.noise = pattern
	return noise


func _process(delta: float):
	_elapsed += delta
	if not _done:
		var share := clampf(_elapsed / _takes, 0.0, 1.0)
		# Eased in and out, but never quite still at either end.
		share = lerpf(share, share * share * (3.0 - 2.0 * share), 0.6)
		level = lerpf(_begun_at, _goal, share)
		if not filling:
			_leave()
		if share >= 1.0 and (_goal <= 0.0 or _goal >= 1.0):
			_done = true
			over.emit()
	elif filling:
		queue_free()
		return
	else:
		_damp = maxf(_damp - delta / DRY_SECONDS, 0.0) if damp_wanted < 0.0 else move_toward(_damp, damp_wanted, delta * 0.3)
		if _damp <= 0.0:
			queue_free()
			return
	_tell()


## Says which tiles the water has left since it last did.
func _leave():
	var gone := []
	while not _leaving.is_empty() and (float(_leaving[0].at) <= level or level >= 1.0):
		gone.append(_leaving.pop_front().tile)
	if not gone.is_empty():
		left.emit(gone)


func _tell():
	if is_instance_valid(sluice) and sluice.stained:
		sluice.line_shown = level
	if material == null:
		return
	material.set_shader_parameter("level", level)
	material.set_shader_parameter("damp", _damp)


func _draw():
	if _tile_map == null:
		return
	var size := Vector2.ONE * Grid.TILE_SIZE
	for tile in _cells:
		var rect := Rect2(_tile_map.map_to_local(tile) - size / 2.0, size)
		var cell: Dictionary = _cells[tile]
		if cell.has("texture"):
			draw_texture_rect_region(cell.texture, rect, Rect2(cell.region), cell.colour)
		else:
			draw_rect(rect, cell.colour)
