@tool
@icon("res://art/editor_icons/ambient_area.svg")
extends Node2D
class_name AmbientArea
## Part of a map whose ambient light is its own (Light): a roofed building on an outdoor map, a cave
## on a hillside. Everything in it starts from this instead of the map's ambient light. Its corner is
## where the node stands, and it reaches Size Tiles right and down.

@export var size_tiles: Vector2i = Vector2i(8, 8) : set = _set_size
## Interior or Underground, most often. Stored as Light.Ambient.
@export_enum("Outdoors:1", "Interior:2", "Underground:3") var ambient: int = 2
## How the dark over what the party has not seen looks here (HiddenPlaces' Dark Look, DarkLook): Automatic by this area's own ambient and
## Feels (Plain if the map's look is Plain), or a look of its own.
@export_enum("Automatic", "Plain", "Street", "Sandstorm", "Fog", "Cold Cave", "Warm Interior") var dark_look: int = 0
## Whether it is cold or warm here (as MapSetup's Feels). Automatic: by the weather outdoors, warm indoors, cold underground.
@export_enum("Automatic", "Cold", "Warm", "Neither") var feels: int = 0
## What it is like in here of itself (as MapSetup's Climate): a furnace room Hot, an ice cellar Cold, a cistern Damp. As The Map takes
## the map's own.
@export_enum("As The Map:-1", "None:0", "Hot:1", "Cold:2", "Damp:3") var climate: int = -1


func _set_size(value: Vector2i):
	size_tiles = value
	queue_redraw()


## The tiles it covers.
func tile_rect(tile_map: TileMap) -> Rect2i:
	return Rect2i(tile_map.local_to_map(tile_map.to_local(global_position)), size_tiles)


func _draw():
	if Engine.is_editor_hint():
		var tile := float(Grid.TILE_SIZE)
		draw_rect(Rect2(Vector2.ZERO, Vector2(size_tiles) * tile), Color(0.55, 0.65, 1.0, 0.8), false, 4.0)
