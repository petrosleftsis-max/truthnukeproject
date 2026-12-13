@tool
extends Node2D
class_name TerrainKit
## Optional child of TileMap. Editor guide and a non-destructive TileSet
## variant builder. PROPOSAL guide palette and symbols. Nothing runs in play.
enum Variant { RAISED, SOLID_FENCE, OPEN_FENCE, TALL, DECORATION }
@export var guide: bool:
	set(on):
		guide = on
		queue_redraw()
@export var source_id: int
@export var cells: Array[Vector2i] = []
@export var variant: Variant
## Zero leaves a fence intact. Only used for fence alternatives.
@export var health: int
## Optional replacement for the complete atlas, same grid and dimensions.
@export var replacement: Texture2D
@export_custom(PROPERTY_HINT_SAVE_FILE, "*.tres") var new_file: String
@export_tool_button("Write new TileSet copy") var write_copy = _save_copy


func _ready():
	if Engine.is_editor_hint() and get_parent() is TileMap:
		get_parent().changed.connect(queue_redraw)


func _draw():
	if not Engine.is_editor_hint() or not guide or not get_parent() is TileMap:
		return
	var map := get_parent() as TileMap
	if not map.tile_set or map.tile_set.get_custom_data_layer_by_name("Blocks") < 0:
		return
	var climb := map.tile_set.get_custom_data_layer_by_name("Climb") >= 0
	for tile in map.get_used_cells(0):
		var data := map.get_cell_tile_data(0, tile)
		if not data:
			continue
		var blocks: Array = data.get_custom_data("Blocks")
		var tag := ""
		var colour := Color.GOLD
		if climb and data.get_custom_data("Climb"):
			tag = "↑"
		elif Depth.terrace_at(map, tile):
			tag = "▲"
			colour = Color.SKY_BLUE
		elif 0 in blocks:
			tag = "◇" if 3 in blocks else ("■" if 1 in blocks else "▰")
			colour = Color.PALE_GREEN if 3 in blocks else Color.SALMON
		if tag != "":
			var at := to_local(map.to_global(map.map_to_local(tile)))
			draw_rect(Rect2(at - Grid.HALF_TILE, Vector2(Grid.TILE_VECTOR)), colour, false, 4)
			draw_string(ThemeDB.fallback_font, at + Vector2(-32, 24), tag, HORIZONTAL_ALIGNMENT_LEFT, -1, 64, colour)


func _save_copy():
	if not Engine.is_editor_hint() or not get_parent() is TileMap:
		return
	if not new_file.begins_with("res://") or not new_file.ends_with(".tres") or FileAccess.file_exists(new_file):
		push_error("Choose a new .tres file under res://. Existing files are never overwritten.")
		return
	var copy := make_copy(get_parent().tile_set)
	if copy:
		var result := ResourceSaver.save(copy, new_file)
		if result != OK:
			push_error(error_string(result))


func make_copy(original: TileSet) -> TileSet:
	if not original or not original.has_source(source_id) or health < 0:
		return null
	var copy := original.duplicate(true) as TileSet
	var atlas := copy.get_source(source_id) as TileSetAtlasSource
	if not atlas or atlas == original.get_source(source_id):
		push_error("Expected a unique atlas in the TileSet copy.")
		return null
	if replacement:
		if replacement.get_size() != atlas.texture.get_size():
			push_error("The replacement must keep the original atlas dimensions.")
			return null
		atlas.texture = replacement
	for cell in cells:
		if not atlas.has_tile(cell):
			push_error("No atlas tile at " + str(cell))
			return null
		var base := atlas.get_tile_data(cell, 0)
		var id := atlas.create_alternative_tile(cell)
		var alt := atlas.get_tile_data(cell, id)
		for index in copy.get_custom_data_layers_count():
			alt.set_custom_data_by_layer_id(index, base.get_custom_data_by_layer_id(index))
		var blocks: Array = base.get_custom_data("Blocks").duplicate()
		match variant:
			Variant.RAISED:
				if not 0 in blocks:
					blocks.append(0)
				blocks.erase(1)
				blocks.erase(3)
				alt.set_custom_data("Stands", false)
				alt.set_custom_data("Lift", Depth.RAISED_LIFT)
			Variant.SOLID_FENCE, Variant.OPEN_FENCE, Variant.TALL:
				blocks = [0, 3] if variant == Variant.OPEN_FENCE else [0, 1]
				alt.set_custom_data("Stands", false)
				alt.set_custom_data("Lift", -1.0)
				alt.set_custom_data("Climb", false)
				alt.set_custom_data("Health", health if variant != Variant.TALL else 0)
			Variant.DECORATION:
				blocks = []
				for index in copy.get_custom_data_layers_count():
					match copy.get_custom_data_layer_type(index):
						TYPE_BOOL: alt.set_custom_data_by_layer_id(index, false)
						TYPE_INT: alt.set_custom_data_by_layer_id(index, 0)
						TYPE_FLOAT: alt.set_custom_data_by_layer_id(index, 0.0)
						TYPE_STRING: alt.set_custom_data_by_layer_id(index, "")
				alt.set_custom_data("Cost", 1)
		alt.set_custom_data("Blocks", blocks)
	return copy
