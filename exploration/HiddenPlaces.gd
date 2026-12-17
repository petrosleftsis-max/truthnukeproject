@icon("res://art/editor_icons/hiding.svg")
extends Node2D
class_name HiddenPlaces
## What the party has not seen on this map, in darkness (the designer, 2026-11-27: "Any place the players 'haven't seen' because
## there is a cover in between them for example, show it with some darkness"). Put one in a map, anywhere.
##
## Each of the party sees as far as Reach, and as far as the walls, shut doors and standing breakable walls let them - the guards'
## own rule for a look (StealthSight.clear). What they have seen stays seen, kept in the flags with the map; what they cannot see
## right now is dimmer than the rest, what they have never seen is dark. A breakable wall that Hides tiles keeps them out of sight
## while it stands; broken, they are seen at once (BreakableWall "What it hides").
##
## Six ways to hide places better (the designer, 2026-11-28), each a switch below:
## 1. Whoever and whatever stands where the party has never seen is not drawn, and offers no prompt or label (`hides`).
## 2. A room - ground walled in by walls, doors and breakable walls - is seen whole once one of the party is in it or in its doorway.
## 3. A room keeps its roof on (a Roof DepthPiece; a placeholder one is put over any room with none) until one of the party is in it
##    or in its doorway, and nothing in it is seen from outside meanwhile, open door or not (`roof_is_off`).
## 4. The darkness is soft, with no tile edges, and drawn as the walls stand in 2.5D: a wall in sight is not darkened by what lies
##    behind it, its lifted top included (`darkness_at`).
## 5. At dusk and at night a lamp-lit place is seen from further off, and an unlit one only from near.
##
## How the dark looks fits the place (the designer, 2026-12-04, all seven of that day's proposals; "The look of the dark" below, the
## looks themselves in DarkLook): its colour by the place and the hour; the weather falling over it, thick weather being the veil
## itself; a grain in it drifting with the wind, or a cave's rock; an edge with a character, torn, billowing or warm by a lamp; frost
## and mist when cold, a wavering edge when hot; a look of the map's own or a part's (Dark Look, AmbientArea's Dark Look and Feels,
## MapSetup's Feels); and, experimental, what was seen drained like a memory (Remembered As Memory). A switch each.
## 6. The map screen (MapMemory) shows only what this has seen.
## And what a breakable wall hides is nothing while it stands (the designer, 2026-12-03: "no roof or anything like that to be there,
## instead to be like nothing actually is there (but the broken wall should of course be visible)"): its tiles, and the whole of any
## room they lie in with that room's own walls, are drawn as the map's background, nothing lifted or standing on them, and no
## placeholder roof is ever put over such a room (`nothing_at`, What A Wall Hides).
## Every number here is a PROPOSAL.

## How far anybody of the party sees, in tiles (by day, and anywhere a light's say does not reach).
@export_range(4, 40, 1, "suffix:tiles") var reach: int = 14
## Over what has never been seen: its alpha is how deep the dark is there, whatever the Look; its colour is the Plain look's.
@export var never_seen: Color = Color(0.0, 0.0, 0.02, 0.93)
## Over what was seen before, out of sight now - and over a room whose roof is on. Its alpha is how deep, its colour the Plain look's.
@export var out_of_sight: Color = Color(0.0, 0.0, 0.03, 0.42)

@export_group("Rooms")
## A room is seen whole as soon as one of the party stands in it or in its doorway.
@export var rooms_seen_whole: bool = true
## A room's roof stays on until one of the party is in it or in its doorway, and the street cannot see in under it.
@export var roofs_stay_on: bool = true
## A placeholder Roof is put over every room no Roof covers yet.
@export var roofs_over_rooms: bool = true
## Ground walled in bigger than this is not a room but outdoors.
@export_range(4, 2000, 1, "suffix:tiles") var room_most_tiles: int = 400

@export_group("Light")
## At dusk and at night, how far a place a lamp lights (or that is Bright) is seen from.
@export_range(4, 60, 1, "suffix:tiles") var lit_reach: int = 26
## At dusk and at night, how near an unlit place has to be to be seen.
@export_range(1, 40, 1, "suffix:tiles") var dark_reach: int = 6

@export_group("Drawn")
## How far the darkness's edge spreads, in quarters of a tile. 0: hard edges.
@export_range(0.0, 4.0, 0.1) var softness: float = 1.5
## Whoever and whatever stands where the party has never seen is not drawn, and offers nothing.
@export var hides_what_is_unseen: bool = true

@export_group("Look")
## How the dark looks (DarkLook). Automatic: by the place, the hour and the weather - under the open sky a haze by day, plum at
## dusk, blue-black at night and the weather's own in thick weather; indoors a warm brown-black; underground a cold slate. Plain:
## one colour, Never Seen's and Out Of Sight's, as it was before. Or a look of its own, the hour still having its say. An
## AmbientArea's Dark Look gives its part of the map one of its own.
@export_enum("Automatic", "Plain", "Street", "Sandstorm", "Fog", "Cold Cave", "Warm Interior") var dark_look: int = 0:
	set(value):
		dark_look = value
		_places_found = false
## What falls - rain, snow, sand, ash - and the rest of the sky (mist, clouds' shadows, birds) is drawn over the dark, so a storm does
## not stop at its edge. Off: the dark is over all of it.
@export var weather_falls_over_it: bool = true:
	set(value):
		weather_falls_over_it = value
		z_index = Z if value else LightView.SKY_Z + 2
## A grain in the dark drifting with the wind - haze, sand, fog, snow, ash, dust indoors - or a cave's rock, still.
@export var it_moves: bool = true
## Its edge has a character: torn downwind in sand and snow, billowing in fog, warm where a lamp's light meets it.
@export var edge_with_character: bool = true
## Cold puts a frosted rim, glints and a low mist curling out on its edge; heat makes its edge waver.
@export var cold_and_heat: bool = true
## Experimental: what was seen and is out of sight now is drained of its colour and tinted, like a memory, under its veil. It reads
## the screen, which costs a copy of it each frame.
@export var remembered_as_memory: bool = false:
	set(value):
		remembered_as_memory = value
		if is_node_ready():
			_make_the_shader()

@export_group("What a wall hides")
## While a breakable wall stands, what it hides is as if nothing were there: its tiles, and the whole of any room they lie in with
## that room's own walls, drawn as the map's background, with nothing lifted or standing on them; and no placeholder roof is put over
## a room a breakable wall hides. The wall itself shows.
@export var nothing_behind_walls: bool = true

## Kept in the flags as "places_seen:" and the map, "x,y" a tile.
const FLAG := "places_seen:%s"
## Every HiddenPlaces in the game joins it, so what stands on a map can ask its own (`of`).
const GROUP := &"hidden_places"
## Anything else to keep out of sight until its place is seen (a figure put down by a conversation, say) joins this group.
const HIDDEN_UNTIL_SEEN := &"hidden_until_seen"
## How many pixels of the darkness's picture to a tile, so a wall's lifted top can be told from the ground behind it.
const SUB := 4
## How often what stands on the map is gathered again, in seconds.
const GATHER_EVERY := 1.0

## The looks, worked out (preloaded: no class_name to be scanned first).
const DarkLook := preload("res://exploration/DarkLook.gd")
## Where the dark is drawn: over every figure and roof, under the weather (LightView.SKY_Z) while Weather Falls Over It.
const Z := ExplorationParty.PARTY_Z_TOP + 5
## How many looks one map's dark can take at once (the map's own and its areas'); any more take the map's own.
const MOST_LOOKS := 4
## How often what the look should be is worked out again from the sky, in seconds. It is eased to meanwhile.
const LOOK_EVERY := 0.5
## How drained a memory is (Remembered As Memory), 0 to 1.
const MEMORY_AMOUNT := 0.85
## Where the grain's noise repeats, in its own cells: what its drift is wrapped by.
const GRAIN_PERIOD := 256.0
## The names of a look's packed numbers in the shader, in DarkLook.packed's order.
const LOOK_UNIFORMS := ["deep", "veil", "grain_tone", "way", "rim", "extras", "more", "memory"]

## The darkness, blurred where it is drawn so no tile's square edge shows, and looking as the place does (DarkLook). Its picture says
## red for never seen, green for seen and out of sight now, blue for nothing at all; `kinds` says which look (a slot a channel) each
## tile takes, `lamps` the lamps' light on each tile in sight. The rest is a look's numbers per slot, mixed by `kinds`.
const DARK_SHADER := """
shader_type canvas_item;
render_mode unshaded;
//MEMORY
#define MIX(A) (A[0] * w.r + A[1] * w.g + A[2] * w.b + A[3] * w.a)
uniform vec2 texel = vec2(0.01);
uniform float spread = 1.0;
uniform float never_a = 0.93;
uniform float out_a = 0.42;
uniform sampler2D kinds : filter_linear, repeat_disable;
uniform sampler2D lamps : filter_linear, repeat_disable;
uniform vec2 tile_texel = vec2(0.05);
uniform vec4 deep[4];
uniform vec4 veil[4];
uniform vec4 grain_tone[4];
uniform vec4 way[4];
uniform vec4 rim[4];
uniform vec4 extras[4];
uniform vec4 more[4];
uniform vec4 memory[4];
uniform float moving = 1.0;
uniform float edged = 1.0;
uniform float weathered = 1.0;
#ifdef MEMORY
uniform sampler2D screen : hint_screen_texture, filter_linear;
#endif
varying vec2 world;

void vertex() {
	world = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy;
}

float hash(vec2 p) {
	p = mod(p, 256.0);
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	vec2 u = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), u.x), mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), u.x), u.y);
}

float fbm(vec2 p) {
	float sum = 0.0;
	float amp = 0.5;
	for (int i = 0; i < 4; i++) {
		sum += noise(p) * amp;
		p = p * 2.0 + vec2(17.0, 31.0);
		amp *= 0.5;
	}
	return sum / 0.9375;
}

void fragment() {
	// Which look each place takes, softly at the borders.
	vec4 w = vec4(0.0);
	for (int x = -1; x <= 1; x++) {
		for (int y = -1; y <= 1; y++) {
			w += texture(kinds, UV + vec2(float(x), float(y)) * tile_texel * 0.6);
		}
	}
	w /= max(w.r + w.g + w.b + w.a, 0.0001);
	vec4 dp = MIX(deep);
	vec4 vl = MIX(veil);
	vec4 gt = MIX(grain_tone);
	vec4 wy = MIX(way);
	vec4 rm = MIX(rim);
	vec4 ex = MIX(extras);
	vec4 mo = MIX(more);
	vec4 mm = MIX(memory);
	// Heat: the edge wavers.
	float shimmer = mo.x * weathered;
	vec2 uv = UV + shimmer * texel * max(spread, 1.0) * 1.5 * vec2(sin(world.y * 0.021 + TIME * 3.1) + 0.5 * sin(world.y * 0.047 - TIME * 4.3), cos(world.x * 0.017 + TIME * 2.3));
	// The dark, softened.
	vec4 m = vec4(0.0);
	float weight = 0.0;
	for (int x = -2; x <= 2; x++) {
		for (int y = -2; y <= 2; y++) {
			float k = exp(-float(x * x + y * y) / 4.0);
			m += texture(TEXTURE, uv + vec2(float(x), float(y)) * texel * spread) * k;
			weight += k;
		}
	}
	m /= weight;
	float cover = clamp(m.r + m.g, 0.0, 1.0);
	float depth = clamp(m.r * never_a + m.g * out_a + m.b * (1.0 - never_a), 0.0, 1.0) / max(cover, 0.0001);
	float remembered = clamp(m.g / max(cover, 0.0001), 0.0, 1.0);
	float band = 4.0 * cover * (1.0 - cover);
	// The grain, along the way and across it, drifting.
	vec2 dir = length(wy.xy) > 0.001 ? normalize(wy.xy) : vec2(1.0, 0.0);
	float scale = max(gt.w, 1.0);
	float stretch = max(wy.w, 1.0);
	vec2 q = vec2((dot(world, dir) - wy.z * moving) / (scale * stretch), dot(world, vec2(-dir.y, dir.x)) / scale);
	float n = fbm(q);
	float fine = noise(q * 5.0 + vec2(3.7, 9.1));
	// The edge: torn along the way, billowing.
	float swell = fbm(world / (scale * 2.6) + vec2(TIME * 0.025, -TIME * 0.018));
	float shaped = clamp(cover + ((n - 0.5) * ex.x * 1.6 + (swell - 0.5) * ex.y * 1.4) * band * edged, 0.0, 1.0);
	float alpha = clamp(shaped * depth, 0.0, 1.0);
	vec3 colour = mix(dp.rgb, vl.rgb, remembered);
	float grain = dp.w * moving * smoothstep(0.38, 0.92, n * 0.8 + fine * 0.2);
	colour = mix(colour, gt.rgb, clamp(grain * 1.6, 0.0, 1.0));
	// A lamp's light, where it meets the dark.
	vec4 lit = vec4(0.0);
	for (int x = -1; x <= 1; x++) {
		for (int y = -1; y <= 1; y++) {
			lit += texture(lamps, uv + vec2(float(x), float(y)) * tile_texel);
		}
	}
	lit /= 9.0;
	float warm = clamp(mo.y * edged * lit.a * band * 1.8, 0.0, 0.75);
	colour = mix(colour, lit.rgb / max(lit.a, 0.0001) * 0.9, warm);
	// Cold: a frosted rim, and glints in it.
	float rim_on = clamp(rm.w * weathered * band * (0.55 + 0.45 * n), 0.0, 1.0);
	colour = mix(colour, rm.rgb, rim_on);
	alpha = max(alpha, rim_on * 0.45);
	vec2 cell = floor(world / 60.0);
	float h = hash(cell);
	vec2 spot = (cell + 0.5 + (vec2(hash(cell + 3.1), hash(cell + 7.7)) - 0.5) * 0.6) * 60.0;
	float spark = step(0.94, h) * pow(max(sin(TIME * (1.4 + h * 2.0) + h * 40.0), 0.0), 14.0) * (1.0 - smoothstep(2.5, 9.0, length(world - spot)));
	spark = clamp(spark * ex.z * weathered * smoothstep(0.05, 0.6, band), 0.0, 1.0);
	colour = mix(colour, vec3(0.92, 0.97, 1.0), spark);
	alpha = max(alpha, spark);
	// Cold: a low mist curling out of it.
	float wide = 0.0;
	for (int x = -1; x <= 1; x++) {
		for (int y = -1; y <= 1; y++) {
			vec4 s = texture(TEXTURE, uv + vec2(float(x), float(y)) * texel * max(spread, 1.0) * 5.0);
			wide += clamp(s.r + s.g, 0.0, 1.0);
		}
	}
	wide /= 9.0;
	float wisps = smoothstep(0.42, 0.8, fbm(world / 300.0 + vec2(TIME * 0.035, -TIME * 0.02)));
	float mist = clamp(ex.w * weathered * clamp(wide * 1.4 - cover * 0.8, 0.0, 1.0) * wisps * 0.6, 0.0, 1.0);
	vec3 laid = rm.rgb * 0.5 * mist + colour * alpha * (1.0 - mist);
	alpha = mist + alpha * (1.0 - mist);
	colour = laid / max(alpha, 0.0001);
#ifdef MEMORY
	// What was seen, drained like a memory under its veil (experimental). Being unshaded, what is drawn here is not given the
	// canvas's tone (CanvasModulate) again, so the screen under it is blended in as it is (measured, 2026-12-04).
	float drained = mm.w * clamp(m.g, 0.0, 1.0);
	if (drained > 0.001) {
		vec3 under = texture(screen, SCREEN_UV).rgb;
		vec3 kept = mix(under, vec3(dot(under, vec3(0.299, 0.587, 0.114))) * mm.rgb, drained);
		COLOR = vec4(colour * alpha + kept * (1.0 - alpha), 1.0);
	} else {
		COLOR = vec4(colour, alpha);
	}
#else
	COLOR = vec4(colour, alpha);
#endif
}
"""

var _scene: Node = null
var _tile_map: TileMap = null
var _sight: StealthSight = null
var _seen := {}
var _in_sight := {}
## What was looked from last, and what the doors and walls were, so a look is only taken again when something changed.
var _looked := ""
## The map's doors, found once.
var _doors: Array = []
## Counts every look, for what keeps a copy of what is seen (MapMemory).
var version := 0

## The rooms: each {tiles: {tile: true}, walls: {tile: true}, own_walls: {tile: true}, doorways: [tiles], rect: Rect2i, roof:
## DepthPiece or null}. Its own walls are those that touch no open ground but its own.
var _rooms: Array = []
var _rooms_found := false
## Tile -> the room it is inside; a doorway's tile -> every room it opens into.
var _room_at := {}
var _doorway_of := {}
## The rooms one of the party is in or in the doorway of, now.
var _inside := {}
## The rooms a breakable wall hides: room -> the wall.
var _hidden_rooms := {}
## What is drawn as if nothing were there now, {tile: true} (What a wall hides), and in what colour: the map's background.
var _nothing := {}
var _nothing_colour := Color.BLACK

## What stands on the map, gathered every GATHER_EVERY, and what of it this has hidden (to show again only what it hid). Doors and
## breakable walls are among it, hidden only where nothing is.
var _things: Array = []
var _gather_in := 0.0
var _hid := {}

var _mask: Image = null
var _texture: ImageTexture = null
var _material: ShaderMaterial = null
## Where nothing is, drawn again over the darkness with no blur: the darkness's soft edge let the ground under it show through, and
## beyond the map's edge there is no ground to show.
var _nothing_layer: _NothingLayer = null

## The looks the dark takes on this map (The look of the dark): each slot {look, ambient, feels}, the map's own first; and each
## ambient area's part, [rect, slot], later ones over earlier as the light has them.
var _slots: Array = []
var _area_slots: Array = []
var _places_found := false
## A pixel a tile: which slot each tile takes, a channel a slot.
var _kinds: ImageTexture = null
var _kinds_image: Image = null
## A pixel a tile: the lamps' light on each tile in sight, its colour by how strong it is, and how strong.
var _lamps: ImageTexture = null
## Each slot's look as wanted now (DarkLook), its numbers packed as the shader takes them, and as shown, eased towards those.
var _looks_now: Array = []
var _wanted: Array = []
var _shown: Array = []
## How far each slot's grain has drifted along its way, in world pixels.
var _flows: Array = []
var _look_in := 0.0
## The copy of the screen a memory reads (Remembered As Memory).
var _copy: BackBufferCopy = null


## What is nothing, unblurred: a pixel of the darkness's picture each, filled where nothing is, as the darkness has it.
class _NothingLayer extends Node2D:
	var texture: ImageTexture = null
	var image: Image = null
	var rect := Rect2()

	func _draw():
		if texture != null:
			draw_texture_rect(texture, rect, false)


func _ready():
	add_to_group(GROUP)
	z_as_relative = false
	z_index = Z if weather_falls_over_it else LightView.SKY_Z + 2
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_scene = _exploration_scene()
	if _scene == null:
		set_process(false)
		return
	_tile_map = _scene.get("_tile_map")
	if _tile_map == null:
		set_process(false)
		return
	_sight = StealthSight.new(_tile_map)
	_doors = get_parent().find_children("*", "StealthDoor", true, false) if get_parent() != null else []
	for each in String(Campaign.flags.get(FLAG % _map(), "")).split(";", false):
		var parts := each.split(",")
		if parts.size() == 2:
			_seen[Vector2i(int(parts[0]), int(parts[1]))] = true
	_make_the_shader()
	_nothing_colour = ProjectSettings.get_setting("rendering/environment/defaults/default_clear_color", Color.BLACK)
	_nothing_colour.a = 1.0


## The dark's shader, with the memory (Remembered As Memory) or without it, and the copy of the screen it reads, drawn just before it.
func _make_the_shader():
	var shader := Shader.new()
	shader.code = DARK_SHADER.replace("//MEMORY", "#define MEMORY" if remembered_as_memory else "")
	if _material == null:
		_material = ShaderMaterial.new()
	_material.shader = shader
	material = _material
	if remembered_as_memory and _copy == null:
		_copy = BackBufferCopy.new()
		_copy.name = "ScreenForMemory"
		_copy.copy_mode = BackBufferCopy.COPY_MODE_VIEWPORT
		_copy.show_behind_parent = true
		add_child(_copy)
	if _copy != null:
		_copy.visible = remembered_as_memory
	if _texture != null:
		_material.set_shader_parameter("kinds", _kinds)
		_material.set_shader_parameter("lamps", _lamps)
	_lay_the_look()


## Whether this is watching a map the party walks (not a map opened for a fight, nor in the editor).
func active() -> bool:
	return _scene != null and _tile_map != null and is_inside_tree()


## The exploration scene this map is open in, or null - a map opened for a fight, or in the editor.
func _exploration_scene() -> Node:
	var at := get_parent()
	while at != null:
		if at.has_method("party_position") and at.get("_tile_map") != null:
			return at
		at = at.get_parent()
	return null


func _map() -> String:
	return _scene.map_path() if _scene != null and _scene.has_method("map_path") else ""


func _process(delta):
	if not _rooms_found:
		_find_rooms()
	var from := _looking_from()
	var key := "%s|%s|%d|%d" % [from, _what_stands(), Campaign.time_of_day, _light().version if _light() != null else 0]
	if key != _looked:
		_looked = key
		look(from)
	_gather_in -= delta
	if _gather_in <= 0.0:
		_gather_in = GATHER_EVERY
		_gather_things()
	keep_out_of_sight()
	_keep_the_look(delta)


## Every tile the party looks from now: each of them on the map.
func _looking_from() -> Array:
	var tiles := []
	var party = _scene.get("party")
	if party == null:
		return tiles
	for member in Campaign.party_members():
		var sprite = party.sprite_for(member.key)
		if sprite != null and is_instance_valid(sprite) and sprite.visible:
			var tile := tile_at(sprite.global_position)
			if not tiles.has(tile):
				tiles.append(tile)
	if tiles.is_empty() and _scene.has_method("party_position"):
		tiles.append(tile_at(_scene.party_position()))
	return tiles


## The doors and breakable walls as they stand, shut or open, for knowing when to look again.
func _what_stands() -> String:
	var said := ""
	for door in _doors:
		said += "1" if door.passable() else "0"
	for wall in _walls():
		said += "1" if wall.broken else "0"
	return said


func _walls() -> Array:
	return _scene.walls() if _scene.has_method("walls") else []


func _light() -> LightMap:
	return _scene.get("light") if _scene != null else null


## The tile at `world`, a point in the world.
func tile_at(world: Vector2) -> Vector2i:
	return _tile_map.local_to_map(_tile_map.to_local(world))


func _tile_of(node: Node2D) -> Vector2i:
	return tile_at(node.global_position)


## --- Looking ---

## Looks from `from` (tiles): whatever is in reach and in sight is seen, for good - but not what a standing wall hides, nor what is
## under a roof that is on.
func look(from: Array):
	if _sight == null:
		return
	if not _rooms_found:
		_find_rooms()
	# What stops a look right now, besides the painted walls: shut doors and standing walls.
	for door in _doors:
		_sight.set_shut(_tile_of(door), not door.passable())
	var kept_hidden := {}
	var nothing := {}
	for wall in _walls():
		if not is_instance_valid(wall):
			continue
		_sight.set_shut(_tile_of(wall), not wall.broken)
		for tile in wall.hidden_tiles():
			if wall.broken:
				_seen[tile] = true
			else:
				kept_hidden[tile] = true
		if not wall.broken and nothing_behind_walls:
			nothing.merge(_nothing_behind(wall))
	# What is nothing is never seen while its wall stands, whatever was seen of it before.
	kept_hidden.merge(nothing)
	for tile in nothing:
		_seen.erase(tile)
	_nothing = nothing
	# Which rooms one of the party is in, or in the doorway of; the rest keep their roofs on, and what is under those is not seen.
	_inside.clear()
	for tile in from:
		if _room_at.has(tile):
			_inside[_room_at[tile]] = true
		for room in _doorway_of.get(tile, []):
			_inside[room] = true
	var roofed := {}
	for i in _rooms.size():
		if not _inside.has(i) and _roof_on(i):
			roofed.merge(_rooms[i].tiles)
	_in_sight.clear()
	var region := _tile_map.get_used_rect()
	var by_light := _by_light()
	var near := mini(dark_reach, reach) if by_light else reach
	var lit := _lit_tiles() if by_light else []
	for tile in from:
		var sees := func(other: Vector2i, most: int) -> void:
			if _in_sight.has(other) or kept_hidden.has(other) or roofed.has(other) or not region.has_point(other):
				return
			var d: Vector2i = other - tile
			if d.x * d.x + d.y * d.y > most * most:
				return
			if other == tile or _sight.clear(tile, other):
				_in_sight[other] = true
				_seen[other] = true
		for dx in range(-near, near + 1):
			for dy in range(-near, near + 1):
				sees.call(tile + Vector2i(dx, dy), near)
		# At dusk and at night, a lit place further off (5).
		for other in lit:
			sees.call(other, lit_reach)
	# A room one of the party is in is seen whole (2).
	if rooms_seen_whole:
		for i in _inside:
			for each in [_rooms[i].tiles, _rooms[i].walls]:
				for tile in each:
					if not kept_hidden.has(tile):
						_in_sight[tile] = true
						_seen[tile] = true
			for tile in _rooms[i].doorways:
				_in_sight[tile] = true
				_seen[tile] = true
	# The face of every wall and door beside what is in sight is in sight too (4).
	var faces := []
	for tile in _in_sight:
		if _sight.stops_sight(tile):
			continue
		for step in [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:
			var beside: Vector2i = tile + step
			if not _in_sight.has(beside) and region.has_point(beside) and _sight.stops_sight(beside) \
					and not roofed.has(beside) and not kept_hidden.has(beside):
				faces.append(beside)
	for tile in faces:
		_in_sight[tile] = true
		_seen[tile] = true
	version += 1
	_remember()
	_build_mask(roofed)
	_tell_the_depth()
	queue_redraw()
	keep_out_of_sight()


## Whether the hour lets light have its say on how far the party sees: dusk and night (5).
func _by_light() -> bool:
	return Campaign.time_of_day == Light.Hour.DUSK or Campaign.time_of_day == Light.Hour.NIGHT


## Whether `tile` is lit for being seen from afar: a lamp or another source lights it, or it is Bright.
func lit(tile: Vector2i) -> bool:
	var light := _light()
	if light == null:
		return false
	return light.glow.has(tile) or light.level_at(tile) == Light.Level.BRIGHT


## Every tile lit for being seen from afar: what the sources light (all the map, if the map itself is Bright).
func _lit_tiles() -> Array:
	var light := _light()
	if light == null:
		return []
	var tiles := {}
	for tile in light.glow:
		tiles[tile] = true
	for tile in light.levels:
		if light.levels[tile] == Light.Level.BRIGHT:
			tiles[tile] = true
	if light.base == Light.Level.BRIGHT:
		for tile in _tile_map.get_used_cells(0):
			tiles[tile] = true
	return tiles.keys()


func _remember():
	var tiles := PackedStringArray()
	for tile in _seen:
		tiles.append("%d,%d" % [tile.x, tile.y])
	Campaign.flags[FLAG % _map()] = ";".join(tiles)


## Whether `tile` has ever been seen by the party, and whether it is in sight now.
func seen(tile: Vector2i) -> bool:
	return _seen.has(tile)


func in_sight(tile: Vector2i) -> bool:
	return _in_sight.has(tile)


## Every tile ever seen, for a copy (MapMemory).
func seen_tiles() -> Array:
	return _seen.keys()


## --- What a wall hides ---

## What standing `wall` makes nothing: the tiles it hides, and every room they lie in with that room's own walls - never the wall.
func _nothing_behind(wall: BreakableWall) -> Dictionary:
	var tiles := {}
	for tile in wall.hidden_tiles():
		tiles[tile] = true
	for i in _hidden_rooms:
		if _hidden_rooms[i] == wall:
			tiles.merge(_rooms[i].tiles)
			tiles.merge(_rooms[i].own_walls)
	tiles.erase(_tile_of(wall))
	return tiles


## Whether `tile` is drawn as if nothing were there now: a standing breakable wall hides it (What a wall hides).
func nothing_at(tile: Vector2i) -> bool:
	return _nothing.has(tile)


## Tells the map's 2.5D view what is nothing, so it lifts nothing there and draws nothing standing there.
func _tell_the_depth():
	var view = _scene.get("depth_view") if _scene != null else null
	if view != null and is_instance_valid(view) and view.has_method("draw_nothing_at"):
		view.draw_nothing_at(_nothing)


## --- Rooms (2, 3) ---

## Finds every room: ground walled in by walls, doors and breakable walls, not reaching the map's edge and no bigger than Room Most
## Tiles. Walls stop it, high ground does not (a hedge in a yard does not make a room). Puts a placeholder roof over any room no Roof
## covers, when Roofs Over Rooms.
func _find_rooms():
	_rooms_found = true
	_rooms.clear()
	_room_at.clear()
	_doorway_of.clear()
	_hidden_rooms.clear()
	var region := _tile_map.get_used_rect()
	var ways := {}
	for door in _doors:
		ways[_tile_of(door)] = true
	var breakables := get_parent().find_children("*", "BreakableWall", true, false)
	for wall in breakables:
		ways[_tile_of(wall)] = true
	var barrier := func(tile: Vector2i) -> bool:
		if ways.has(tile):
			return true
		var kind := Depth.kind_at(_tile_map, tile)
		return kind == Depth.Kind.WALL or kind == Depth.Kind.VOID
	var done := {}
	for start in _tile_map.get_used_cells(0):
		if done.has(start) or barrier.call(start):
			continue
		var tiles := {}
		var edge := false
		var queue := [start]
		done[start] = true
		while not queue.is_empty():
			var tile: Vector2i = queue.pop_back()
			tiles[tile] = true
			if tile.x <= region.position.x or tile.y <= region.position.y or tile.x >= region.end.x - 1 or tile.y >= region.end.y - 1:
				edge = true
			for step in [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:
				var next: Vector2i = tile + step
				if done.has(next) or not region.has_point(next) or barrier.call(next):
					continue
				done[next] = true
				queue.append(next)
		if edge or tiles.size() > room_most_tiles:
			continue
		var walls := {}
		var doorways := []
		var rect := Rect2i(start, Vector2i.ZERO)
		for tile in tiles:
			rect = rect.expand(tile)
			for dx in [-1, 0, 1]:
				for dy in [-1, 0, 1]:
					var beside: Vector2i = tile + Vector2i(dx, dy)
					if tiles.has(beside):
						continue
					walls[beside] = true
					if ways.has(beside) and (dx == 0 or dy == 0) and not doorways.has(beside):
						doorways.append(beside)
		rect.size += Vector2i.ONE
		# Its own walls: none beside open ground but its own, so nothing of them shows from anywhere else.
		var own := {}
		for wall_tile in walls:
			if ways.has(wall_tile):
				continue
			var shared := false
			for dx in [-1, 0, 1]:
				for dy in [-1, 0, 1]:
					var next: Vector2i = wall_tile + Vector2i(dx, dy)
					if not tiles.has(next) and region.has_point(next) and not barrier.call(next):
						shared = true
			if not shared:
				own[wall_tile] = true
		var index := _rooms.size()
		_rooms.append({"tiles": tiles, "walls": walls, "own_walls": own, "doorways": doorways, "rect": rect, "roof": null})
		for tile in tiles:
			_room_at[tile] = index
		for tile in doorways:
			var list: Array = _doorway_of.get(tile, [])
			list.append(index)
			_doorway_of[tile] = list
	# The rooms a breakable wall hides: what it hides lies in them.
	for wall in breakables:
		for tile in wall.hidden_tiles():
			if _room_at.has(tile):
				_hidden_rooms[_room_at[tile]] = wall
	_find_roofs()


## Matches every Roof on the map to the rooms it covers, and puts a placeholder over each room none covers - but a room a breakable
## wall hides (What a wall hides).
func _find_roofs():
	var roofs := get_parent().find_children("*", "DepthPiece", true, false).filter(
		func(piece): return piece.kind == DepthPiece.Kind.ROOF and piece.layer == DepthPiece.Layer.IN_FRONT)
	for i in _rooms.size():
		for roof in roofs:
			if _covers(roof, i):
				_rooms[i].roof = roof
				break
		if _rooms[i].roof == null and roofs_over_rooms and not (nothing_behind_walls and _hidden_rooms.has(i)):
			_rooms[i].roof = _put_up_a_roof(i)


## A placeholder Roof over room `i` and its walls, a DepthPiece like any placed one (the artist's Picture slot empty).
func _put_up_a_roof(i: int) -> DepthPiece:
	var rect: Rect2i = _rooms[i].rect.grow(1)
	var roof := DepthPiece.new()
	roof.name = "RoomRoof%d" % i
	roof.kind = DepthPiece.Kind.ROOF
	roof.size_tiles = rect.size
	roof.position = get_parent().to_local(_tile_map.to_global(_tile_map.map_to_local(rect.position)))
	get_parent().add_child.call_deferred(roof)
	return roof


## Whether `roof` stands over any of room `i`'s ground.
func _covers(roof: DepthPiece, i: int) -> bool:
	var ground := roof.ground_in_world()
	for tile in _rooms[i].tiles:
		if ground.has_point(_tile_map.to_global(_tile_map.map_to_local(tile))):
			return true
	return false


func _roof_on(i: int) -> bool:
	return roofs_stay_on and _rooms[i].roof != null


## The map's ground has changed under it (ExplorationScene.ground_changed: a MapChange): its sight and its rooms are read again and it
## looks again. The placeholder roofs it put up come down, and go up again over whatever rooms there are now; what was seen stays seen.
func ground_changed():
	if _tile_map == null:
		return
	_sight = StealthSight.new(_tile_map)
	_doors = get_parent().find_children("*", "StealthDoor", true, false) if get_parent() != null else []
	for room in _rooms:
		var roof = room.roof
		if roof != null and is_instance_valid(roof) and String(roof.name).begins_with("RoomRoof") and roof.get_parent() != null:
			roof.get_parent().remove_child(roof)
			roof.queue_free()
	_rooms.clear()
	_room_at.clear()
	_doorway_of.clear()
	_hidden_rooms.clear()
	_rooms_found = false
	_looked = ""


## The rooms found, for a test: each its tiles, walls, own walls, doorways, rect and roof.
func rooms() -> Array:
	if not _rooms_found and active():
		_find_rooms()
	return _rooms


## The room `tile` is inside, or -1.
func room_at(tile: Vector2i) -> int:
	return _room_at.get(tile, -1)


## Whether one of the party is in room `i` or its doorway now.
func inside(i: int) -> bool:
	return _inside.has(i)


## Whether Roofs Stay On has a say here, for DepthPiece.
func keeps_roofs_on() -> bool:
	return roofs_stay_on and active()


## Whether `roof` is off now: one of the party is in a room it covers, or in that room's doorway (3).
func roof_is_off(roof: DepthPiece) -> bool:
	for i in _inside:
		if _rooms[i].roof == roof or _covers(roof, i):
			return true
	return false


## The HiddenPlaces watching the map `node` stands on, or null.
static func of(node: Node) -> HiddenPlaces:
	if node == null or not node.is_inside_tree():
		return null
	for one in node.get_tree().get_nodes_in_group(GROUP):
		if one is HiddenPlaces and one.active() and one.get_parent() != null and (one.get_parent() == node or one.get_parent().is_ancestor_of(node)):
			return one
	return null


## --- What stands there (1) ---

## Whether `node` stands where the party has never seen, and so is not drawn and offers nothing: anything that asks (Interactable,
## MapLabel) and whatever this hides.
static func hides(node: Node2D) -> bool:
	var hiding := of(node)
	return hiding != null and hiding.hides_what_is_unseen and not hiding.seen(hiding.tile_at(node.global_position))


## Gathers what stands on the map to keep out of sight: anything to use, the guards, the labels, and the group Hidden Until Seen; and
## the doors and breakable walls, which are walls, hidden only where nothing is (What a wall hides).
func _gather_things():
	if get_parent() == null:
		return
	_things.clear()
	for kind in ["Interactable", "Guard", "MapLabel", "BreakableWall"]:
		for node in get_parent().find_children("*", kind, true, false):
			_things.append(node)
	for node in get_tree().get_nodes_in_group(HIDDEN_UNTIL_SEEN):
		if node is Node2D and get_parent().is_ancestor_of(node) and not _things.has(node):
			_things.append(node)


## Hides whatever stands where the party has never seen, and a door or a wall where nothing is; and shows again what it hid once that
## is seen.
func keep_out_of_sight():
	if not active():
		return
	if _gather_in <= 0.0 or _things.is_empty():
		_gather_in = GATHER_EVERY
		_gather_things()
	for node in _things:
		if not is_instance_valid(node):
			continue
		var tile := tile_at(node.global_position)
		var a_wall: bool = node is StealthDoor or node is BreakableWall
		var unseen: bool = _nothing.has(tile) or (hides_what_is_unseen and not a_wall and not seen(tile))
		var id: int = node.get_instance_id()
		if unseen and node.visible:
			node.visible = false
			_hid[id] = true
		elif not unseen and _hid.has(id):
			_hid.erase(id)
			node.visible = true


## Whether this has `node` out of sight now.
func hiding(node: Node) -> bool:
	return _hid.has(node.get_instance_id())


## --- Drawn (4) ---

## The darkness as a picture, SUB pixels a tile, of what each place is (DARK_SHADER draws it): red never seen, green seen and out of
## sight now or under a roof that is on, blue the map's background wholly where nothing is (What a wall hides), none in sight. A
## wall or door that stands lifted (Depth.lift_at) is drawn over what lies north of it, as high as it is drawn, so a wall in sight
## is not darkened by what is behind it; walls further south over those further north, as they stand. And beside it, a pixel a
## tile, the lamps' light on what is in sight, for the warmth where it meets the dark.
func _build_mask(roofed: Dictionary):
	var region := _tile_map.get_used_rect()
	if region.size.x <= 0 or region.size.y <= 0:
		return
	var small := Image.create(region.size.x, region.size.y, false, Image.FORMAT_RGBA8)
	var lifted := []
	for y in range(region.position.y, region.end.y):
		for x in range(region.position.x, region.end.x):
			var tile := Vector2i(x, y)
			var place := _place_of(tile, roofed)
			small.set_pixel(x - region.position.x, y - region.position.y, place)
			if place.r < 0.5 and _sight.stops_sight(tile):
				lifted.append(tile)
	small.resize(region.size.x * SUB, region.size.y * SUB, Image.INTERPOLATE_NEAREST)
	var hard: Image = null
	if not _nothing.is_empty():
		hard = Image.create(small.get_width(), small.get_height(), false, Image.FORMAT_RGBA8)
		for tile in _nothing:
			if region.has_point(tile):
				hard.fill_rect(Rect2i((tile - region.position) * SUB, Vector2i(SUB, SUB)), _nothing_colour)
	for tile in lifted:
		var lift := maxf(Depth.lift_at(_tile_map, tile), Depth.WALL_LIFT if _is_door(tile) else 0.0)
		if lift <= 0.0:
			continue
		var up := ceili(lift / float(Grid.TILE_SIZE) * SUB)
		var at: Vector2i = (tile - region.position) * SUB
		small.fill_rect(Rect2i(at.x, at.y - up, SUB, up + SUB), _place_of(tile, roofed))
		if hard != null:
			hard.fill_rect(Rect2i(at.x, at.y - up, SUB, up + SUB), Color(0, 0, 0, 0))
	_mask = small
	_show_nothing(hard, region)
	_texture = _picture_into(_texture, small)
	_lamps = _picture_into(_lamps, _lamplight(region))
	if not _places_found:
		_find_places()
	if _material != null:
		_material.set_shader_parameter("texel", Vector2.ONE / Vector2(small.get_size()))
		_material.set_shader_parameter("spread", softness)
		_material.set_shader_parameter("never_a", never_seen.a)
		_material.set_shader_parameter("out_a", out_of_sight.a)
		_material.set_shader_parameter("tile_texel", Vector2.ONE / Vector2(region.size))
		_material.set_shader_parameter("kinds", _kinds)
		_material.set_shader_parameter("lamps", _lamps)


## The lamps' light on each tile in sight in `region`, a pixel a tile: its colour by how strong it is, and how strong.
func _lamplight(region: Rect2i) -> Image:
	var image := Image.create(region.size.x, region.size.y, false, Image.FORMAT_RGBA8)
	var light := _light()
	if light == null:
		return image
	for tile in light.glow:
		if _in_sight.has(tile) and region.has_point(tile):
			var glow: Color = light.glow[tile]
			var strength := clampf(glow.a * 1.8, 0.0, 1.0)
			image.set_pixelv(tile - region.position, Color(glow.r * strength, glow.g * strength, glow.b * strength, strength))
	return image


## `image` into `texture`, made anew only when its size has changed.
static func _picture_into(texture: ImageTexture, image: Image) -> ImageTexture:
	if texture == null or texture.get_size() != Vector2(image.get_size()):
		return ImageTexture.create_from_image(image)
	texture.update(image)
	return texture


## Puts `hard` - what is nothing, as a picture SUB pixels a tile - over the darkness, unblurred; or takes it away, with none.
func _show_nothing(hard: Image, region: Rect2i):
	if hard == null:
		if _nothing_layer != null:
			_nothing_layer.visible = false
		return
	if _nothing_layer == null:
		_nothing_layer = _NothingLayer.new()
		_nothing_layer.name = "Nothing"
		_nothing_layer.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		add_child(_nothing_layer)
	if _nothing_layer.texture == null or _nothing_layer.texture.get_size() != Vector2(hard.get_size()):
		_nothing_layer.texture = ImageTexture.create_from_image(hard)
	else:
		_nothing_layer.texture.update(hard)
	_nothing_layer.image = hard
	var half := Vector2(Grid.TILE_SIZE, Grid.TILE_SIZE) * 0.5
	var corner := to_local(_tile_map.to_global(_tile_map.map_to_local(region.position) - half))
	_nothing_layer.rect = Rect2(corner, Vector2(region.size) * float(Grid.TILE_SIZE))
	_nothing_layer.visible = true
	_nothing_layer.queue_redraw()


## Whether what is nothing is drawn over the darkness, unblurred, at `tile` (for a test): the middle of the tile, as the darkness's
## picture has it.
func nothing_drawn_at(tile: Vector2i) -> bool:
	if _nothing_layer == null or not _nothing_layer.visible or _nothing_layer.image == null:
		return false
	var image := _nothing_layer.image
	var at: Vector2i = (tile - _tile_map.get_used_rect().position) * SUB + Vector2i(SUB / 2, SUB / 2)
	if at.x < 0 or at.y < 0 or at.x >= image.get_width() or at.y >= image.get_height():
		return false
	return image.get_pixelv(at).a >= 0.999


## What `tile` is, as the darkness's picture has it: red never seen, green seen and out of sight now (or roofed), red and blue
## nothing at all, black in sight.
func _place_of(tile: Vector2i, roofed: Dictionary) -> Color:
	if _nothing.has(tile):
		return Color(1, 0, 1, 1)
	if _in_sight.has(tile):
		return Color(0, 0, 0, 1)
	if roofed.has(tile) or _seen.has(tile):
		return Color(0, 1, 0, 1)
	return Color(1, 0, 0, 1)


func _is_door(tile: Vector2i) -> bool:
	for door in _doors:
		if _tile_of(door) == tile:
			return true
	return false


## How dark the darkness is drawn at `within` (0 to 1 across, from the north-west corner) of `tile`, before it is softened: what a
## test can read of it.
func darkness_at(tile: Vector2i, within: Vector2 = Vector2(0.5, 0.5)) -> float:
	if _mask == null:
		return 0.0
	var region := _tile_map.get_used_rect()
	var at := Vector2(tile - region.position) * SUB + within * SUB
	var pixel := Vector2i(clampi(floori(at.x), 0, _mask.get_width() - 1), clampi(floori(at.y), 0, _mask.get_height() - 1))
	var place := _mask.get_pixelv(pixel)
	if place.b >= 0.5:
		return 1.0
	return place.r * never_seen.a + place.g * out_of_sight.a


## --- The look of the dark ---
##
## The designer, 2026-12-04 (DarkLook has the looks). Each place on the map takes a look, a slot each and at most MOST_LOOKS: the
## map's own (Dark Look, Campaign.map_ambient, MapSetup's Feels) and each AmbientArea's (its ambient, Dark Look and Feels; Automatic
## there is by its own place, Plain if the map's is). What each slot's look should be is worked out every LOOK_EVERY from the open
## sky at the minute (Campaign.sky_now, ground_now, wind_now), and what is shown eases to it over LightView.sky_ease_seconds, as the
## sky itself does. Nothing here rolls or decides anything: it is only drawn.

## Finds which look each place takes: the slots, and the picture of them a pixel a tile.
func _find_places():
	_places_found = true
	_slots.clear()
	_area_slots.clear()
	_wanted.clear()
	_looks_now.clear()
	_look_in = 0.0
	if _tile_map == null:
		return
	var setup = _scene._map_setup() if _scene != null and _scene.has_method("_map_setup") else null
	var map_feels: int = int(setup.get("feels")) if setup != null and setup.get("feels") != null else DarkLook.Feels.AUTOMATIC
	_slot_for(dark_look, Campaign.map_ambient, _feels_by_climate(map_feels, Campaign.map_climate))
	var root := get_parent()
	var areas: Array = root.find_children("*", "AmbientArea", true, false) if root != null else []
	for area in areas:
		var own: int = int(area.get("dark_look")) if area.get("dark_look") != null else DarkLook.Look.AUTOMATIC
		if own == DarkLook.Look.AUTOMATIC and dark_look == DarkLook.Look.PLAIN:
			own = DarkLook.Look.PLAIN
		var feels: int = int(area.get("feels")) if area.get("feels") != null else DarkLook.Feels.AUTOMATIC
		_area_slots.append([area.tile_rect(_tile_map), _slot_for(own, area.ambient, _feels_by_climate(feels, area.climate if area.climate >= 0 else Campaign.map_climate))])
	var region := _tile_map.get_used_rect()
	var image := Image.create(maxi(region.size.x, 1), maxi(region.size.y, 1), false, Image.FORMAT_RGBA8)
	image.fill(_slot_colour(0))
	for each in _area_slots:
		var rect: Rect2i = (each[0] as Rect2i).intersection(region)
		if rect.has_area():
			image.fill_rect(Rect2i(rect.position - region.position, rect.size), _slot_colour(each[1]))
	_kinds_image = image
	_kinds = _picture_into(_kinds, image)
	if _material != null:
		_material.set_shader_parameter("kinds", _kinds)


## What a place feels like with nothing said of it but its Climate: Hot is warm, Cold is cold.
func _feels_by_climate(feels: int, climate: int) -> int:
	if feels != DarkLook.Feels.AUTOMATIC:
		return feels
	return {Light.Climate.HOT: DarkLook.Feels.WARM, Light.Climate.COLD: DarkLook.Feels.COLD}.get(climate, feels)


## The slot of the look `look_is` in a place of `ambient` that feels `feels`: one already taken for the same, else a new one, else
## the map's own.
func _slot_for(look_is: int, ambient: int, feels: int) -> int:
	for i in _slots.size():
		if _slots[i].look == look_is and _slots[i].ambient == ambient and _slots[i].feels == feels:
			return i
	if _slots.size() >= MOST_LOOKS:
		return 0
	_slots.append({"look": look_is, "ambient": ambient, "feels": feels})
	return _slots.size() - 1


## A slot as the picture of them has it: a channel each.
static func _slot_colour(slot: int) -> Color:
	return [Color(1, 0, 0, 0), Color(0, 1, 0, 0), Color(0, 0, 1, 0), Color(0, 0, 0, 1)][clampi(slot, 0, MOST_LOOKS - 1)]


## Works out what each slot's look should be now and then, eases what is shown towards it, and drifts each one's grain along its way
## by what is shown, wrapped where its noise repeats.
func _keep_the_look(delta: float):
	if not _places_found:
		_find_places()
	if _slots.is_empty():
		return
	_look_in -= delta
	if _look_in <= 0.0 or _wanted.size() != _slots.size():
		_look_in = LOOK_EVERY
		_want_the_look()
	var at_once := _shown.size() != _wanted.size() or LightView.sky_ease_seconds <= 0.0
	if at_once:
		_shown = _wanted.duplicate(true)
	var k := 1.0 - exp(-delta / maxf(LightView.sky_ease_seconds, 0.001))
	while _flows.size() < _shown.size():
		_flows.append(0.0)
	for i in _shown.size():
		if not at_once:
			for j in _shown[i].size():
				_shown[i][j] = (_shown[i][j] as Vector4).lerp(_wanted[i][j], k)
		var way: Vector4 = _shown[i][3]
		var tone: Vector4 = _shown[i][2]
		_flows[i] = fposmod(_flows[i] + way.z * delta, GRAIN_PERIOD * maxf(tone.w, 1.0) * maxf(way.w, 1.0))
	_lay_the_look()


## What each slot's look should be now: Plain's, or DarkLook's under the open sky as it is this minute.
func _want_the_look():
	var sky := Campaign.sky_now(Light.Ambient.OUTDOORS)
	var lying := Campaign.ground_now(Light.Ambient.OUTDOORS)
	var wind := Campaign.wind_now()
	_looks_now.clear()
	_wanted.clear()
	for slot in _slots:
		var dark: Dictionary
		if slot.look == DarkLook.Look.PLAIN:
			dark = DarkLook.plain(never_seen, out_of_sight)
		else:
			dark = DarkLook.of(slot.look, slot.ambient, slot.feels, sky, lying, wind)
		_looks_now.append(dark)
		_wanted.append(DarkLook.packed(dark))


## Gives the shader each slot's look as shown, its drift and the switches.
func _lay_the_look():
	if _material == null or _shown.is_empty():
		return
	for j in LOOK_UNIFORMS.size():
		var values := PackedVector4Array()
		for i in MOST_LOOKS:
			var value: Vector4 = _shown[i][j] if i < _shown.size() else Vector4.ZERO
			if j == 3:
				value.z = _flows[i] if i < _flows.size() else 0.0
			elif j == 7:
				value.w = MEMORY_AMOUNT if remembered_as_memory else 0.0
			values.append(value)
		_material.set_shader_parameter(LOOK_UNIFORMS[j], values)
	_material.set_shader_parameter("moving", 1.0 if it_moves else 0.0)
	_material.set_shader_parameter("edged", 1.0 if edge_with_character else 0.0)
	_material.set_shader_parameter("weathered", 1.0 if cold_and_heat else 0.0)


## Which slot `tile` takes (later areas over earlier), the look it is given now, and every slot, {look, ambient, feels}: for a test.
func slot_at(tile: Vector2i) -> int:
	var slot := 0
	for each in _area_slots:
		if (each[0] as Rect2i).has_point(tile):
			slot = each[1]
	return slot


func dark_look_at(tile: Vector2i) -> Dictionary:
	if not _places_found:
		_find_places()
	if _looks_now.size() != _slots.size():
		_want_the_look()
	var slot := slot_at(tile)
	return _looks_now[slot] if slot < _looks_now.size() else {}


func dark_slots() -> Array:
	return _slots.duplicate(true)


## The slot the shader is told `tile` takes (the channel lit in the picture of them), or -1: for a test.
func slot_drawn_at(tile: Vector2i) -> int:
	if _kinds_image == null or _tile_map == null:
		return -1
	var at := tile - _tile_map.get_used_rect().position
	if at.x < 0 or at.y < 0 or at.x >= _kinds_image.get_width() or at.y >= _kinds_image.get_height():
		return -1
	var pixel := _kinds_image.get_pixelv(at)
	var channels := [pixel.r, pixel.g, pixel.b, pixel.a]
	return channels.find(1.0)


## Whether the dark reads the screen for its memories (Remembered As Memory): for a test.
func reads_the_screen() -> bool:
	return remembered_as_memory and _copy != null and _copy.visible and _material != null and _material.shader.code.contains("#define MEMORY")


func _draw():
	if _tile_map == null or _texture == null:
		return
	var region := _tile_map.get_used_rect()
	var half := Vector2(Grid.TILE_SIZE, Grid.TILE_SIZE) * 0.5
	var corner := to_local(_tile_map.to_global(_tile_map.map_to_local(region.position) - half))
	draw_texture_rect(_texture, Rect2(corner, Vector2(region.size) * float(Grid.TILE_SIZE)), false)
