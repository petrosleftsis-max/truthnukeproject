@tool
extends TileMapLayer
class_name GroundOverlay
## Transparent 256 px stamps, painted on a child layer of the terrain TileMap.
## Only layer zero of the parent is gameplay. DepthView repeats the stamp on
## a lifted top. A runtime layer with no physics cannot add cover or collisions.


func _ready():
	collision_enabled = false
	navigation_enabled = false
	occlusion_enabled = false


func cell_art(at: Vector2i) -> Dictionary:
	var id := get_cell_source_id(at)
	if not tile_set or not tile_set.has_source(id):
		return {}
	var atlas := tile_set.get_source(id) as TileSetAtlasSource
	if not atlas or not atlas.texture:
		return {}
	return {"texture":atlas.texture, "region":Rect2(atlas.get_tile_texture_region(get_cell_atlas_coords(at))),
		"transform":get_cell_alternative_tile(at), "colour":modulate * self_modulate}


static func paint(canvas: CanvasItem, dest: Rect2, stamp: Dictionary):
	if stamp.transform & TileSetAtlasSource.TRANSFORM_FLIP_H:
		dest.size.x = -dest.size.x
	if stamp.transform & TileSetAtlasSource.TRANSFORM_FLIP_V:
		dest.size.y = -dest.size.y
	canvas.draw_texture_rect_region(stamp.texture, dest, stamp.region, stamp.colour, (stamp.transform & TileSetAtlasSource.TRANSFORM_TRANSPOSE) != 0)
