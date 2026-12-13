@tool
extends Node2D
class_name TerraceEdge
## Child of the gameplay TileMap. Put the origin on the UPPER tile.
## PROPOSAL editor symbols, colours and placeholder art. Never changes the cost.
enum Access { NONE, STAIRS, RAMP }
@export var access: Access:
	set(value):
		access = value
		queue_redraw()
## One adjacent cardinal tile. For a northbound staircase choose South.
@export_enum("South", "West", "North", "East") var foot: int:
	set(value):
		foot = value
		queue_redraw()
@export var surface: Texture2D:
	set(value):
		surface = value
		queue_redraw()
@export var retaining_face: Texture2D:
	set(value):
		retaining_face = value
		queue_redraw()
## Drawn over the face. An AnimatedTexture can supply the flow.
@export var cascade: Texture2D:
	set(value):
		cascade = value
		queue_redraw()


func upper(map: TileMap) -> Vector2i:
	return map.local_to_map(map.to_local(global_position))


func lower(map: TileMap) -> Vector2i:
	return upper(map) + [Vector2i.DOWN, Vector2i.LEFT, Vector2i.UP, Vector2i.RIGHT][foot]


func valid(map: TileMap) -> bool:
	if not Depth.terrace_at(map, upper(map)):
		return false
	var base := map.get_cell_tile_data(0, lower(map))
	return base != null and 0 not in base.get_custom_data("Blocks")


static func links(map: TileMap) -> Dictionary:
	var found := {}
	if map:
		for edge in map.get_children():
			if edge is TerraceEdge and edge.access != Access.NONE and edge.valid(map):
				found[Vector4i(edge.lower(map).x, edge.lower(map).y, edge.upper(map).x, edge.upper(map).y)] = true
	return found


static func connects(edges: Dictionary, a: Vector2i, b: Vector2i) -> bool:
	return edges.has(Vector4i(a.x, a.y, b.x, b.y))


func _draw():
	var map := get_parent() as TileMap
	if not map or not map.tile_set:
		return
	var centre := to_local(map.to_global(map.map_to_local(upper(map))))
	if Engine.is_editor_hint():
		var ink := Color.GOLD if valid(map) else Color.SALMON
		draw_rect(Rect2(centre - Grid.HALF_TILE, Vector2(Grid.TILE_VECTOR)), ink, false, 6)
		var front := Rect2(centre + Vector2(-Grid.HALF_TILE.x, Grid.HALF_TILE.y - Depth.RAISED_LIFT), Vector2(Grid.TILE_SIZE, Depth.RAISED_LIFT))
		for picture in [retaining_face, cascade]:
			if picture:
				draw_texture_rect(picture, front, false)
	if access == Access.NONE or not valid(map):
		return
	var base := to_local(map.to_global(map.map_to_local(lower(map))))
	if not Engine.is_editor_hint():
		centre.y -= Depth.lift_at(map, upper(map))
	var way := centre - base
	var width := Grid.tiles(0.56)
	draw_set_transform(base, way.angle() + PI * 0.5)
	var strip := Rect2(-width * 0.5, -way.length(), width, way.length())
	if surface:
		draw_texture_rect(surface, strip, false)
	else:
		draw_rect(strip, Color("968263"))
		draw_rect(strip, Color("493926"), false, 5)
		if access == Access.STAIRS:
			for i in 7:
				var pos := Vector2(-width * 0.5, -way.length() * i / 7.0)
				draw_line(pos, pos + Vector2(width, 0), Color("524839"), 5)
	if Engine.is_editor_hint() or surface == null:
		var tip := Vector2(0, -way.length() * 0.8)
		draw_polyline(PackedVector2Array([tip + Vector2(-28, 32), tip, tip + Vector2(28, 32)]), Color.GOLD, 8)


func _ready():
	if not Engine.is_editor_hint():
		z_as_relative = false
		z_index = ExplorationParty.PARTY_Z_BOTTOM + 1
