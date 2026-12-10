@tool
@icon("res://art/editor_icons/water_patch.svg")
extends Node2D
class_name Sluice
## Water a lever lets out (docs/proposals_2026-12-04_elements.md 1.8; the designer, 2026-12-10: "Sounds cool"): the cistern's choice.
## Placed on the top-left tile of the water it empties, Size Tiles across, as Water is. Once its Flag is set - an Interactable's Sets
## Flag (the lever), a conversation, a hack, anything that sets one - every water tile in it is the floor round about, and every Water
## placed in it is gone; the flag off again, the water is back. Refills turns it round: dry ground that floods once the flag is set.
##
## It belongs in the terrain scene, with the tiles it empties: the map reads it and so does a fight on the same ground (Combat "Water":
## _begin_water), so a cistern drained before the fight is fought in dry. The lever itself belongs on the map. Nothing fills again while
## one of the party stands in it. On a map looked at, the water is seen going down and coming back (SluiceWater).
##
## What every drain does (the designer, 2026-12-10: "i like all"): its lever can be pulled in a fight (Combat "Levers and sluices"), it is
## heard, the view goes there when it is out of sight, the floor it leaves is wet for a minute, and the walls about it keep a line where
## the water stood (SluiceKeeper, DepthView). What only some do is a choice below ("make 1, 2, 8 and 9 a choice"): The Drain, Further.

@export var size_tiles: Vector2i = Vector2i(4, 4):
	set(value):
		size_tiles = Vector2i(maxi(value.x, 1), maxi(value.y, 1))
		queue_redraw()
## The flag that empties it, once set.
@export var flag: String = "":
	set(value):
		flag = value
		update_configuration_warnings()
		queue_redraw()
## The other way round: dry until the flag is set, and water from then on.
@export var refills: bool = false

@export_group("The Drain, Further")
## What stands on these tiles on the map - a chest, a body with a letter, a mark, the way down - is out of sight and out of reach under
## the water, and comes to light as the water leaves it. Anything to use (an Interactable), a MapLabel, or a node in the group
## hidden_until_seen; nothing else is hidden.
@export var hides_what_is_under: bool = false
## The water goes somewhere: another Sluice in this terrain, which floods as this one empties and empties as it fills. That one needs no
## Flag and no Refills of its own; paint its tiles as water, and they are dry ground until then. Fire there goes out, guards posted there
## move to dry ground, and in a fight it is water like any other.
@export var flows_into: NodePath:
	set(value):
		flows_into = value
		update_configuration_warnings()
## How many leaves and planks float on it: they drift to the drain as it empties, and the last goes down in a whirl.
@export_range(0, 24) var things_afloat: int = 0:
	set(value):
		things_afloat = maxi(value, 0)
		queue_redraw()
## How many fish are left flapping on the floor.
@export_range(0, 8) var fish_left: int = 0
## A grate at its deepest place, seen once it is dry, with a gurgle as the last of the water goes and a drip after.
@export var grate: bool = false:
	set(value):
		grate = value
		queue_redraw()
@export_group("")

## On whatever is under its water now (Hides What Is Under): Interactable and HiddenPlaces ask.
const UNDER := &"under_water"
const CHECK_EVERY := 0.25

## Whether it is dry now, as laid.
var dry := false
## What each tile was before it was emptied: tile -> [source, atlas, alternative].
var _was := {}
## The sluice whose water comes here (its Flows Into), as lay_all found it.
var _fed_by: Sluice = null
## Whether water has stood here, so that the walls keep its line; and how much of the line is clear of the water now, 0 to 1.
var stained := false
var line_shown := 0.0
var _pool := {}
var _drain := Vector2i(-99999, -99999)
var _check := 0.0


func _ready():
	if not Engine.is_editor_hint():
		visible = false


func _process(delta: float):
	if Engine.is_editor_hint():
		return
	_check -= delta
	if _check > 0.0:
		return
	_check = CHECK_EVERY
	if dry_now() == dry:
		return
	# Only a map lets it out while it is looked at: a fight reads it as it begins.
	var scene := _scene()
	if scene != null:
		scene.turn_sluice(self)


## Whether it should be dry, as the flags stand.
func dry_now() -> bool:
	if is_fed():
		return not _fed_by.dry_now()
	return flag != "" and Campaign.flag(flag) != refills


## Whether its water comes from another sluice (that one's Flows Into).
func is_fed() -> bool:
	return _fed_by != null and is_instance_valid(_fed_by)


## Whether it is full before anybody has touched anything.
func starts_full() -> bool:
	return not refills and not is_fed()


## The flag that turns it: its own, or that of the one its water comes from.
func turned_by() -> String:
	return _fed_by.turned_by() if is_fed() else flag


## Every sluice under `root` told whose water comes to it.
static func _join(sluices: Array):
	for sluice in sluices:
		var to := sluice.get_node_or_null(sluice.flows_into) as Sluice if not sluice.flows_into.is_empty() else null
		if to == null or to == sluice:
			continue
		# Not round in a ring.
		var up: Sluice = sluice
		while up != null and up != to:
			up = up._fed_by
		if up == null:
			to._fed_by = sluice


## Its water, full or not: tile -> Combat.Water, the TileSet's and any Water placed in it.
func pool(tile_map: TileMap, root: Node) -> Dictionary:
	if not _pool.is_empty():
		return _pool
	var rect := covers(tile_map)
	for y in range(rect.position.y, rect.end.y):
		for x in range(rect.position.x, rect.end.x):
			var tile := Vector2i(x, y)
			var kind := _water_was(tile_map, tile) if _was.has(tile) else Combat.water_on(tile_map, tile)
			if kind != Combat.Water.NONE:
				_pool[tile] = kind
	for patch in patches(tile_map, root):
		for tile in patch.covers(patch.first_tile(tile_map)):
			_pool[tile] = Combat.Water.DEEP if patch.deep else maxi(int(_pool.get(tile, 0)), Combat.Water.SHALLOW)
	return _pool


## Whether `tile`, one of its own, is bare floor now.
func floor_at(tile: Vector2i) -> bool:
	return _was.has(tile) or (dry and _pool.has(tile))


## The water the emptied `tile` had.
func _water_was(tile_map: TileMap, tile: Vector2i) -> int:
	var source := tile_map.tile_set.get_source(_was[tile][0]) as TileSetAtlasSource
	var data := source.get_tile_data(_was[tile][1], _was[tile][2]) if source != null else null
	return clampi(int(data.get_custom_data(Combat.WATER_LAYER)), Combat.Water.NONE, Combat.Water.DEEP) if data != null else Combat.Water.NONE


## Its deepest place, where the water goes: the tile furthest from its rim, the nearest the middle of it all where several are.
func drain_tile(tile_map: TileMap, root: Node) -> Vector2i:
	if _drain.x > -99999:
		return _drain
	var water := pool(tile_map, root)
	var away := rim_distance(water)
	var middle := Vector2.ZERO
	for tile in water:
		middle += Vector2(tile) / water.size()
	var best := -1
	for tile in water:
		var nearer: bool = Vector2(tile).distance_squared_to(middle) < Vector2(_drain).distance_squared_to(middle) - 0.001
		if int(away[tile]) > best or (int(away[tile]) == best and nearer):
			best = away[tile]
			_drain = tile
	return _drain


## How many steps each of `tiles` is from the nearest that is none of them: 1 at the rim.
static func rim_distance(tiles: Dictionary) -> Dictionary:
	var away := {}
	var edge := []
	for tile in tiles:
		for side in MapElements.SIDES:
			if not tiles.has(tile + side):
				away[tile] = 1
				edge.append(tile)
				break
	while not edge.is_empty():
		var next := []
		for tile in edge:
			for side in MapElements.SIDES:
				if tiles.has(tile + side) and not away.has(tile + side):
					away[tile + side] = int(away[tile]) + 1
					next.append(tile + side)
		edge = next
	return away


## Its tiles in the order the water leaves them: the rim first, the drain last. The same on every machine.
func going_order(tile_map: TileMap, root: Node) -> Array:
	var water := pool(tile_map, root)
	var away := rim_distance(water)
	var to := Vector2(drain_tile(tile_map, root))
	var order := water.keys()
	var most := 1.0
	var furthest := 1.0
	for tile in water:
		most = maxf(most, float(away[tile]))
		furthest = maxf(furthest, Vector2(tile).distance_to(to))
	# As deep as SluiceWater draws it.
	var deep := func(tile: Vector2i) -> float: return 0.5 * float(away[tile]) / most + 0.5 * (1.0 - Vector2(tile).distance_to(to) / furthest)
	order.sort_custom(func(a: Vector2i, b: Vector2i) -> bool:
		var left: float = deep.call(a)
		var right: float = deep.call(b)
		if not is_equal_approx(left, right):
			return left < right
		return a.y < b.y or (a.y == b.y and a.x < b.x))
	return order


func first_tile(tile_map: TileMap) -> Vector2i:
	return tile_map.local_to_map(tile_map.to_local(global_position))


## Every tile it covers.
func covers(tile_map: TileMap) -> Rect2i:
	return Rect2i(first_tile(tile_map), size_tiles)


## The Water placed in it, under `root`.
func patches(tile_map: TileMap, root: Node) -> Array:
	var rect := covers(tile_map)
	return root.find_children("*", "WaterPatch", true, false).filter(func(patch): return rect.has_point(patch.first_tile(tile_map)))


## Every sluice under `root`, laid as the flags stand: the tiles that changed. For a map or a fight about to read its tiles.
static func lay_all(root: Node, tile_map: TileMap) -> Array:
	var changed := []
	if root == null or tile_map == null:
		return changed
	var sluices := root.find_children("*", "Sluice", true, false)
	_join(sluices)
	for sluice in sluices:
		changed.append_array(sluice.lay(tile_map, root))
	return changed


## Empties `tile_map` of the water in it, or puts it back, as the flags stand: the tiles that changed. `root` holds the Water placed
## among the tiles.
func lay(tile_map: TileMap, root: Node) -> Array:
	dry = dry_now()
	stained = stained or not dry or starts_full()
	line_shown = 1.0 if dry and stained else 0.0
	for patch in patches(tile_map, root):
		patch.drain(dry)
	return empty(tile_map, pool(tile_map, root).keys()) if dry else fill(tile_map, _was.keys())


## Puts the water back on those of `tiles` that were emptied: the tiles that changed.
func fill(tile_map: TileMap, tiles: Array) -> Array:
	var changed := []
	for tile in tiles:
		if _was.has(tile):
			tile_map.set_cell(0, tile, _was[tile][0], _was[tile][1], _was[tile][2])
			_was.erase(tile)
			changed.append(tile)
	return changed


## Makes floor of the water on `tiles`: the tiles that changed.
func empty(tile_map: TileMap, tiles: Array) -> Array:
	var changed := []
	var wet := tiles.filter(func(tile): return Combat.water_on(tile_map, tile) != Combat.Water.NONE)
	# From its edges inward: the middle of a big pool has no floor near it until what lies round it is floor.
	while not wet.is_empty():
		var laid := []
		for tile in wet:
			var ground := Combat.floor_around(tile_map, tile)
			if ground.is_empty():
				continue
			laid.append([tile, ground])
		if laid.is_empty():
			break
		for each in laid:
			var tile: Vector2i = each[0]
			_was[tile] = [tile_map.get_cell_source_id(0, tile), tile_map.get_cell_atlas_coords(0, tile), tile_map.get_cell_alternative_tile(0, tile)]
			tile_map.set_cell(0, tile, each[1].source, each[1].atlas, each[1].alternative)
			changed.append(tile)
			wet.erase(tile)
	return changed


func _scene() -> Node:
	var up := get_parent()
	while up != null:
		if up.has_method("turn_sluice"):
			return up
		up = up.get_parent()
	return null


func _get_configuration_warnings() -> PackedStringArray:
	var warnings := PackedStringArray()
	if flag == "" and not _has_a_source():
		warnings.append("No Flag: nothing ever empties it. Give it the one its lever sets (an Interactable's Sets Flag), or have another Sluice flow into it.")
	if not flows_into.is_empty() and is_inside_tree() and not get_node_or_null(flows_into) is Sluice:
		warnings.append("Flows Into leads to no Sluice.")
	return warnings


## Whether another sluice beside it in the scene flows into it, for the editor's warning.
func _has_a_source() -> bool:
	if not is_inside_tree() or get_parent() == null:
		return true
	return get_parent().find_children("*", "Sluice", true, false).any(func(other):
		return other != self and not other.flows_into.is_empty() and other.get_node_or_null(other.flows_into) == self)


func _draw():
	if not Engine.is_editor_hint():
		return
	var tile := float(Grid.TILE_SIZE)
	var rect := Rect2(-Vector2.ONE * tile / 2.0, Vector2(size_tiles) * tile)
	draw_rect(rect, Color(0.35, 0.65, 0.75, 0.2))
	draw_rect(rect, Color(0.5, 0.9, 1.0, 0.9), false, 4.0)
	if grate:
		draw_arc(rect.get_center(), tile * 0.3, 0.0, TAU, 24, Color(0.5, 0.9, 1.0, 0.9), 4.0)
	var says := "%s: %s" % ["Floods" if refills else "Drains", flag if flag != "" else "no flag"]
	if flag == "" and _has_a_source():
		says = "Floods from another"
	draw_string(ThemeDB.fallback_font, rect.position + Vector2(8, 28), says,
		HORIZONTAL_ALIGNMENT_LEFT, -1, 26, Color(0.75, 0.95, 1.0))
