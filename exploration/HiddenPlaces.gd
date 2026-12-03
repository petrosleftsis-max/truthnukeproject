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
## 6. The map screen (MapMemory) shows only what this has seen.
## Every number here is a PROPOSAL.

## How far anybody of the party sees, in tiles (by day, and anywhere a light's say does not reach).
@export_range(4, 40, 1, "suffix:tiles") var reach: int = 14
## Over what has never been seen.
@export var never_seen: Color = Color(0.0, 0.0, 0.02, 0.93)
## Over what was seen before, out of sight now - and over a room whose roof is on.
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

## The darkness, blurred where it is drawn: no tile's square edge shows.
const SOFT_SHADER := """
shader_type canvas_item;
uniform vec2 texel = vec2(0.01);
uniform float spread = 1.0;
void fragment() {
	vec4 sum = vec4(0.0);
	float weight = 0.0;
	for (int x = -2; x <= 2; x++) {
		for (int y = -2; y <= 2; y++) {
			float k = exp(-float(x * x + y * y) / 4.0);
			sum += texture(TEXTURE, UV + vec2(float(x), float(y)) * texel * spread) * k;
			weight += k;
		}
	}
	COLOR = sum / weight;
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

## The rooms: each {tiles: {tile: true}, walls: {tile: true}, doorways: [tiles], rect: Rect2i, roof: DepthPiece or null}.
var _rooms: Array = []
var _rooms_found := false
## Tile -> the room it is inside; a doorway's tile -> every room it opens into.
var _room_at := {}
var _doorway_of := {}
## The rooms one of the party is in or in the doorway of, now.
var _inside := {}

## What stands on the map, gathered every GATHER_EVERY, and what of it this has hidden (to show again only what it hid).
var _things: Array = []
var _gather_in := 0.0
var _hid := {}

var _mask: Image = null
var _texture: ImageTexture = null
var _material: ShaderMaterial = null


func _ready():
	add_to_group(GROUP)
	z_as_relative = false
	z_index = ExplorationParty.PARTY_Z_TOP + 5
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
	var shader := Shader.new()
	shader.code = SOFT_SHADER
	_material = ShaderMaterial.new()
	_material.shader = shader
	material = _material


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
	for wall in _walls():
		if not is_instance_valid(wall):
			continue
		_sight.set_shut(_tile_of(wall), not wall.broken)
		for tile in wall.hidden_tiles():
			if wall.broken:
				_seen[tile] = true
			else:
				kept_hidden[tile] = true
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


## --- Rooms (2, 3) ---

## Finds every room: ground walled in by walls, doors and breakable walls, not reaching the map's edge and no bigger than Room Most
## Tiles. Walls stop it, high ground does not (a hedge in a yard does not make a room). Puts a placeholder roof over any room no Roof
## covers, when Roofs Over Rooms.
func _find_rooms():
	_rooms_found = true
	_rooms.clear()
	_room_at.clear()
	_doorway_of.clear()
	var region := _tile_map.get_used_rect()
	var ways := {}
	for door in _doors:
		ways[_tile_of(door)] = true
	for wall in get_parent().find_children("*", "BreakableWall", true, false):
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
		var index := _rooms.size()
		_rooms.append({"tiles": tiles, "walls": walls, "doorways": doorways, "rect": rect, "roof": null})
		for tile in tiles:
			_room_at[tile] = index
		for tile in doorways:
			var list: Array = _doorway_of.get(tile, [])
			list.append(index)
			_doorway_of[tile] = list
	_find_roofs()


## Matches every Roof on the map to the rooms it covers, and puts a placeholder over each room none covers.
func _find_roofs():
	var roofs := get_parent().find_children("*", "DepthPiece", true, false).filter(
		func(piece): return piece.kind == DepthPiece.Kind.ROOF and piece.layer == DepthPiece.Layer.IN_FRONT)
	for i in _rooms.size():
		for roof in roofs:
			if _covers(roof, i):
				_rooms[i].roof = roof
				break
		if _rooms[i].roof == null and roofs_over_rooms:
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


## The rooms found, for a test: each its tiles, walls, doorways, rect and roof.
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


## Gathers what stands on the map to keep out of sight: anything to use (but doors, which are walls), the guards, the labels, and
## the group Hidden Until Seen.
func _gather_things():
	if get_parent() == null:
		return
	_things.clear()
	for kind in ["Interactable", "Guard", "MapLabel"]:
		for node in get_parent().find_children("*", kind, true, false):
			if not node is StealthDoor:
				_things.append(node)
	for node in get_tree().get_nodes_in_group(HIDDEN_UNTIL_SEEN):
		if node is Node2D and get_parent().is_ancestor_of(node) and not _things.has(node):
			_things.append(node)


## Hides whatever stands where the party has never seen, and shows again what it hid once that is seen.
func keep_out_of_sight():
	if not active():
		return
	if _gather_in <= 0.0 or _things.is_empty():
		_gather_in = GATHER_EVERY
		_gather_things()
	for node in _things:
		if not is_instance_valid(node):
			continue
		var unseen: bool = hides_what_is_unseen and not seen(tile_at(node.global_position))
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

## The darkness as a picture, SUB pixels a tile: clear in sight, dim out of sight and under a roof that is on, dark never seen. A
## wall or door that stands lifted (Depth.lift_at) is drawn over what lies north of it, as high as it is drawn, so a wall in sight
## is not darkened by what is behind it; walls further south over those further north, as they stand.
func _build_mask(roofed: Dictionary):
	var region := _tile_map.get_used_rect()
	if region.size.x <= 0 or region.size.y <= 0:
		return
	var small := Image.create(region.size.x, region.size.y, false, Image.FORMAT_RGBA8)
	var clear := Color(never_seen.r, never_seen.g, never_seen.b, 0.0)
	var lifted := []
	for y in range(region.position.y, region.end.y):
		for x in range(region.position.x, region.end.x):
			var tile := Vector2i(x, y)
			var colour := _colour_of(tile, roofed, clear)
			small.set_pixel(x - region.position.x, y - region.position.y, colour)
			if colour.a < never_seen.a and _sight.stops_sight(tile):
				lifted.append(tile)
	small.resize(region.size.x * SUB, region.size.y * SUB, Image.INTERPOLATE_NEAREST)
	for tile in lifted:
		var lift := maxf(Depth.lift_at(_tile_map, tile), Depth.WALL_LIFT if _is_door(tile) else 0.0)
		if lift <= 0.0:
			continue
		var up := ceili(lift / float(Grid.TILE_SIZE) * SUB)
		var at: Vector2i = (tile - region.position) * SUB
		small.fill_rect(Rect2i(at.x, at.y - up, SUB, up + SUB), _colour_of(tile, roofed, clear))
	_mask = small
	if _texture == null or _texture.get_size() != Vector2(small.get_size()):
		_texture = ImageTexture.create_from_image(small)
	else:
		_texture.update(small)
	if _material != null:
		_material.set_shader_parameter("texel", Vector2.ONE / Vector2(small.get_size()))
		_material.set_shader_parameter("spread", softness)


func _colour_of(tile: Vector2i, roofed: Dictionary, clear: Color) -> Color:
	if _in_sight.has(tile):
		return clear
	if roofed.has(tile) or _seen.has(tile):
		return out_of_sight
	return never_seen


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
	return _mask.get_pixelv(pixel).a


func _draw():
	if _tile_map == null or _texture == null:
		return
	var region := _tile_map.get_used_rect()
	var half := Vector2(Grid.TILE_SIZE, Grid.TILE_SIZE) * 0.5
	var corner := to_local(_tile_map.to_global(_tile_map.map_to_local(region.position) - half))
	draw_texture_rect(_texture, Rect2(corner, Vector2(region.size) * float(Grid.TILE_SIZE)), false)
