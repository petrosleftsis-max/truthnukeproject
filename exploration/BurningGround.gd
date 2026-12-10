@tool
@icon("res://art/editor_icons/light_source.svg")
extends Node2D
class_name BurningGround
## Ground on fire as the map opens (MapElements "Fire"): place it on the top-left tile of what burns and say how big it is, as with a
## Water. It lights up what is round it, hurts whoever of the party stands in it, spreads to what burns beside it (the TileSet's
## Burns) and down the wind, and Water Spike, or any move of water, puts it out. Put out once, it stays out. Placed in the terrain, a
## fight on that ground has it as well. The designer, 2026-12-10 (6.1, 2.4).

## How big the fire is, in tiles, reaching right and down from the tile it is placed on.
@export var size_tiles: Vector2i = Vector2i(1, 1) : set = _set_size_tiles
## Burns until somebody puts it out: a furnace's, a brazier's fallen coals. Off, it burns out by itself after a while, as a fire the
## party lights does.
@export var feeds_itself: bool = true


func _set_size_tiles(value: Vector2i):
	size_tiles = Vector2i(maxi(value.x, 1), maxi(value.y, 1))
	queue_redraw()


## Every tile it covers on `tile_map`.
func covers(tile_map: TileMap) -> Array:
	var first := tile_map.local_to_map(tile_map.to_local(global_position))
	var tiles := []
	for x in size_tiles.x:
		for y in size_tiles.y:
			tiles.append(first + Vector2i(x, y))
	return tiles


func _draw():
	if not Engine.is_editor_hint():
		return
	var tile := float(Grid.TILE_SIZE)
	var outline := Rect2(-Vector2.ONE * tile / 2.0, Vector2(size_tiles) * tile)
	draw_rect(outline, Color(0.95, 0.4, 0.1, 0.4))
	draw_rect(outline, Color(1.0, 0.7, 0.25, 0.95), false, 4.0)
	draw_string(ThemeDB.fallback_font, outline.position + Vector2(8, 28), "Fire", HORIZONTAL_ALIGNMENT_LEFT, -1, 26, Color(1.0, 0.88, 0.6, 0.95))
