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

const CHECK_EVERY := 0.25

## Whether it is dry now, as laid.
var dry := false
## What each tile was before it was emptied: tile -> [source, atlas, alternative].
var _was := {}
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
	return flag != "" and Campaign.flag(flag) != refills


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
	for sluice in root.find_children("*", "Sluice", true, false):
		changed.append_array(sluice.lay(tile_map, root))
	return changed


## Empties `tile_map` of the water in it, or puts it back, as the flags stand: the tiles that changed. `root` holds the Water placed
## among the tiles.
func lay(tile_map: TileMap, root: Node) -> Array:
	dry = dry_now()
	var rect := covers(tile_map)
	for patch in patches(tile_map, root):
		patch.drain(dry)
	var changed := []
	if not dry:
		for tile in _was:
			tile_map.set_cell(0, tile, _was[tile][0], _was[tile][1], _was[tile][2])
			changed.append(tile)
		_was = {}
		return changed
	var wet := []
	for y in range(rect.position.y, rect.end.y):
		for x in range(rect.position.x, rect.end.x):
			if Combat.water_on(tile_map, Vector2i(x, y)) != Combat.Water.NONE:
				wet.append(Vector2i(x, y))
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
	if flag == "":
		return ["No Flag: nothing ever empties it. Give it the one its lever sets (an Interactable's Sets Flag)."]
	return []


func _draw():
	if not Engine.is_editor_hint():
		return
	var tile := float(Grid.TILE_SIZE)
	var rect := Rect2(-Vector2.ONE * tile / 2.0, Vector2(size_tiles) * tile)
	draw_rect(rect, Color(0.35, 0.65, 0.75, 0.2))
	draw_rect(rect, Color(0.5, 0.9, 1.0, 0.9), false, 4.0)
	draw_string(ThemeDB.fallback_font, rect.position + Vector2(8, 28), "%s: %s" % ["Floods" if refills else "Drains", flag if flag != "" else "no flag"],
		HORIZONTAL_ALIGNMENT_LEFT, -1, 26, Color(0.75, 0.95, 1.0))
