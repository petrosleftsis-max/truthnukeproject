extends Node2D
## The ice on the water, to look at: growing over it as it freezes, and breaking up into floes that dwindle as it melts (the designer,
## 2026-12-10: "Have ice more smoothly disappear when it melts"). Loaded by path, no class_name. LightView makes one over its water, on a
## map and in a fight alike, and asks whoever has it (`LightView.ice_now`: tile -> whether it is thin) what is frozen, every frame; the
## rules know nothing of this and have the water back at once. Ice that will not hold much longer (thin) shows its cracks first. Where it
## gives way is told by LightView.ice_breaks_at, and the rest goes outward from there. Every number PROPOSAL.

const GROW_SECONDS := 1.1
const MELT_SECONDS := 3.2
## How much later a tile begins to go for each tile it is from where the ice broke, and at most.
const SPREAD_SECONDS := 0.12
const SPREAD_MOST := 1.0
## How whole thin ice is, of 1.
const THIN := 0.95

const SHADER := """
shader_type canvas_item;
uniform sampler2D amount : filter_linear, repeat_disable;
uniform sampler2D covered : filter_nearest, repeat_disable;
uniform sampler2D floes : filter_linear, repeat_enable;
uniform sampler2D uneven : filter_linear, repeat_enable;
uniform vec2 from = vec2(0.0);
uniform vec2 size = vec2(1.0);
uniform float tile = 256.0;
varying vec2 here;
void vertex() {
	here = VERTEX;
}
// How far inside its floe a place is: 0 in the crack between two.
float inside(vec2 at) {
	vec2 bent = at + (vec2(texture(uneven, at / (tile * 5.0)).r, texture(uneven, at / (tile * 5.0) + vec2(0.37, 0.61)).r) - 0.5) * tile * 0.5;
	return texture(floes, bent / (tile * 6.5)).r;
}
void fragment() {
	vec2 at = (here - from) / size;
	float whole = texture(amount, at).r;
	if (texture(covered, at).r < 0.5 || whole < 0.004) {
		COLOR = vec4(0.0);
	} else {
		float going = 1.0 - whole;
		// Loose, the floes rock a little.
		vec2 rock = vec2(sin(TIME * 1.3 + here.y / tile), cos(TIME * 1.1 + here.x / tile)) * 7.0 * smoothstep(0.1, 0.5, going);
		float in_floe = inside(here + rock);
		float lie = texture(uneven, here / (tile * 4.0) + vec2(0.4, 0.1)).r;
		// The crack widens until there is no floe left between.
		float gap = going * 1.12 + (lie - 0.5) * 0.4 * smoothstep(0.0, 0.3, going) * whole;
		float ice = smoothstep(gap - 0.015, gap + 0.025, in_floe);
		ice = mix(ice, 1.0, smoothstep(0.96, 0.995, whole));
		float edge = ice * smoothstep(gap + 0.11, gap + 0.02, in_floe) * (1.0 - smoothstep(0.96, 0.995, whole));
		// Its own shadow in the water beside it.
		float beside = smoothstep(gap - 0.015, gap + 0.03, inside(here + rock - vec2(7.0, 12.0))) * (1.0 - ice);
		float frost = texture(uneven, here / (tile * 0.9)).r;
		float vein = 1.0 - smoothstep(0.0, 0.05, in_floe);
		vec3 colour = mix(vec3(0.68, 0.82, 0.91), vec3(0.88, 0.95, 1.0), smoothstep(0.3, 0.72, frost * 0.6 + lie * 0.4));
		colour += vec3(0.07) * vein + vec3(0.1) * edge;
		// Thinner as it goes, the water showing through.
		float solid = mix(0.5, 0.88, smoothstep(0.1, 0.8, whole));
		float seen = ice * solid * smoothstep(0.0, 0.1, whole);
		float shadow = beside * 0.28 * smoothstep(0.0, 0.15, whole);
		COLOR = vec4(mix(vec3(0.02, 0.07, 0.1), colour, seen / max(seen + shadow, 0.0001)), max(seen, shadow));
	}
}
"""

var view: LightView = null
## tile -> {"now": how whole, "want": what it is going to, "wait": seconds before it does}.
var cells := {}
var _rect := Rect2i()
var _begun := false
var _due := true


func _ready():
	name = "Ice"
	light_mask = 1
	var made := ShaderMaterial.new()
	var shader := Shader.new()
	shader.code = SHADER
	made.shader = shader
	material = made
	made.set_shader_parameter("tile", float(Grid.TILE_SIZE))
	made.set_shader_parameter("floes", _noise(true))
	made.set_shader_parameter("uneven", _noise(false))


func _noise(cells_of_it: bool) -> NoiseTexture2D:
	var noise := NoiseTexture2D.new()
	noise.seamless = true
	noise.width = 512 if cells_of_it else 256
	noise.height = noise.width
	var pattern := FastNoiseLite.new()
	pattern.seed = 47
	if cells_of_it:
		pattern.noise_type = FastNoiseLite.TYPE_CELLULAR
		pattern.fractal_type = FastNoiseLite.FRACTAL_NONE
		pattern.cellular_return_type = FastNoiseLite.RETURN_DISTANCE2_SUB
		pattern.frequency = 0.016
	else:
		pattern.frequency = 0.02
		pattern.fractal_octaves = 3
	noise.noise = pattern
	return noise


func _process(delta: float):
	if view == null or view._tile_map == null:
		return
	_square_up()
	var moved := _due
	for tile in cells.keys():
		var cell: Dictionary = cells[tile]
		if is_equal_approx(cell.now, cell.want):
			if cell.want <= 0.0:
				cells.erase(tile)
				_due = true
			continue
		if cell.wait > 0.0:
			cell.wait -= delta
			continue
		cell.now = move_toward(cell.now, cell.want, delta / (GROW_SECONDS if cell.want > cell.now else MELT_SECONDS))
		moved = true
	visible = not cells.is_empty()
	if moved and visible:
		_lay()


## What is frozen now, set against what is drawn: new ice grows, ice that has gone begins to.
func _square_up():
	var ice: Dictionary = view.ice_now.call() if view.ice_now.is_valid() else {}
	var breaks: Array = view.take_ice_breaks()
	for tile in ice:
		var want := THIN if ice[tile] else 1.0
		if not cells.has(tile):
			# What was there as the place came up is there at once.
			cells[tile] = {"now": 0.0 if _begun else want, "want": want, "wait": 0.25 * _share_of(tile) if _begun else 0.0}
			_due = true
		elif cells[tile].want != want:
			cells[tile].want = want
			cells[tile].wait = 0.0
	for tile in cells:
		if not ice.has(tile) and cells[tile].want > 0.0:
			cells[tile].want = 0.0
			var off := 0.0
			if not breaks.is_empty():
				off = INF
				for at in breaks:
					off = minf(off, Vector2(tile).distance_to(Vector2(at)))
			cells[tile].wait = minf(off * SPREAD_SECONDS, SPREAD_MOST) + 0.3 * _share_of(tile) * minf(off, 1.0)
	_begun = true


## A share of its own for `tile`, 0 to 1, the same each time.
func _share_of(tile: Vector2i) -> float:
	return fposmod(sin(tile.x * 12.9898 + tile.y * 78.233) * 43758.5453, 1.0)


## The pictures the shader reads: a pixel a tile of how whole the ice is there, and whether there was any.
func _lay():
	if _due:
		_due = false
		_rect = Rect2i(cells.keys()[0], Vector2i.ONE)
		for tile in cells:
			_rect = _rect.expand(tile).expand(tile + Vector2i.ONE)
		_rect = _rect.grow(1)
		var half := Vector2.ONE * Grid.TILE_SIZE / 2.0
		var covered := Image.create(_rect.size.x, _rect.size.y, false, Image.FORMAT_R8)
		for tile in cells:
			covered.set_pixelv(tile - _rect.position, Color.WHITE)
		material.set_shader_parameter("covered", ImageTexture.create_from_image(covered))
		material.set_shader_parameter("from", to_local(view._tile_map.to_global(view._tile_map.map_to_local(_rect.position) - half)))
		material.set_shader_parameter("size", Vector2(_rect.size) * Grid.TILE_SIZE)
		queue_redraw()
	var amount := Image.create(_rect.size.x, _rect.size.y, false, Image.FORMAT_RF)
	for y in _rect.size.y:
		for x in _rect.size.x:
			var tile := _rect.position + Vector2i(x, y)
			var whole := 0.0
			if cells.has(tile):
				whole = cells[tile].now
			elif not view.is_water(tile):
				# Against the bank it goes right up to it.
				for dx in [-1, 0, 1]:
					for dy in [-1, 0, 1]:
						whole = maxf(whole, float(cells.get(tile + Vector2i(dx, dy), {}).get("now", 0.0)))
			amount.set_pixel(x, y, Color(whole, 0.0, 0.0))
	material.set_shader_parameter("amount", ImageTexture.create_from_image(amount))


func _draw():
	if not cells.is_empty() and view != null and view._tile_map != null:
		var half := Vector2.ONE * Grid.TILE_SIZE / 2.0
		draw_rect(Rect2(to_local(view._tile_map.to_global(view._tile_map.map_to_local(_rect.position) - half)), Vector2(_rect.size) * Grid.TILE_SIZE), Color.WHITE)
