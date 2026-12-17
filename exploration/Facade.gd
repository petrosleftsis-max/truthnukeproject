@tool
@icon("res://art/editor_icons/depth_piece.svg")
extends Node2D
class_name Facade
## One picture over the faces of a run of lifted tiles, painted as one (the designer's Evergrove pass, 2026-12-17: "buildings and
## elevated structures"; docs/depth_art_spec.md): a building's front with its door and windows, a long retaining wall, a cliff. Its
## bottom edge stands on the ground in front of the run and it is as tall as it is painted, so past the top of a wall it rises over
## that wall's top (a gable, a parapet, a sign over a shop). It is drawn tile by tile in place of their faces (DepthView "A front
## painted as one"), so it sorts as the wall does, is seen through about whoever stands behind it, and is lit and shaded as the faces
## are; a normal map beside its picture (its file name with `_n` before `.png`) gives it relief under the lamps. Where the ground in
## front of it is raised, as much of its bottom is hidden. Tiles of the run with no face (the wall going on south) are not drawn.
##
## A child of the gameplay TileMap, as a TerraceEdge is, put on the west end of the run: the lifted tile whose face it starts. It
## changes nothing but what is drawn. Every number a PROPOSAL.
##
## Other scripts reach it by its path (DepthView's FacadeScript), never its class name, so a game run before the editor has scanned
## it (the Project Manager's Run, a fresh pull) still reads them.

## The artist's picture of the whole front, its bottom edge on the ground. 256 pixels a tile at Picture Scale 1.
@export var picture: Texture2D = null:
	set(value):
		picture = value
		_changed()
## How many pixels of the world each pixel of the picture is: 1 for one painted at the game's own size, 2 for one at half of it.
@export_range(0.1, 8.0, 0.05, "or_greater") var picture_scale: float = 1.0:
	set(value):
		picture_scale = maxf(value, 0.01)
		_changed()
## How many tiles of the run it covers, east from its own. 0: as many as its picture is wide.
@export_range(0, 64, 1, "or_greater") var tiles_wide: int = 0:
	set(value):
		tiles_wide = maxi(value, 0)
		_changed()
## Drawn mirrored left to right, so one picture can front two buildings that are not alike.
@export var flip: bool = false:
	set(value):
		flip = value
		_changed()

func _changed():
	queue_redraw()
	update_configuration_warnings()


## The tile it starts on, in `tile_map`'s cells.
func first_tile(tile_map: TileMap) -> Vector2i:
	return tile_map.local_to_map(position)


## How many tiles it covers.
func tiles_covered() -> int:
	if tiles_wide > 0:
		return tiles_wide
	if picture == null:
		return 1
	return maxi(ceili(picture.get_width() * picture_scale / float(Grid.TILE_SIZE) - 0.01), 1)


## How tall it is drawn, in the world.
func drawn_height() -> float:
	return picture.get_height() * picture_scale if picture != null else 0.0


## The part of its picture over the face of the `index`th tile of the run (0 its own), in the picture's pixels: a tile's width of
## it, the whole of its height, cut short where the picture ends. Mirrored, it is read from the picture's right edge, and drawn
## turned over from the tile's west edge (DepthView).
func region_of(index: int) -> Rect2:
	if picture == null:
		return Rect2()
	var across := float(Grid.TILE_SIZE) / picture_scale
	var whole := float(picture.get_width())
	var width := clampf(whole - float(index) * across, 0.0, across)
	var from := maxf(whole - float(index + 1) * across, 0.0) if flip else float(index) * across
	return Rect2(from, 0.0, width, picture.get_height())


## In the editor: its picture where it will stand, its bottom on the ground in front of the run, and the tiles it covers outlined.
func _draw():
	if not Engine.is_editor_hint():
		return
	var tile := float(Grid.TILE_SIZE)
	var map := get_parent() as TileMap
	var first := Vector2(floorf(position.x / tile), floorf(position.y / tile)) * tile - position
	if map != null:
		first = map.map_to_local(first_tile(map)) - Vector2.ONE * tile * 0.5 - position
	var count := tiles_covered()
	var colour := Color(0.95, 0.75, 0.35, 0.8)
	draw_rect(Rect2(first, Vector2(tile * count, tile)), colour, false, 4.0)
	if picture == null:
		return
	var ground := first.y + tile
	for i in count:
		var region := region_of(i)
		if region.size.x <= 0.0:
			continue
		var wide := region.size.x * picture_scale
		var dest := Rect2(first.x + tile * i, ground - drawn_height(), wide, drawn_height())
		if flip:
			dest = Rect2(dest.position, Vector2(-dest.size.x, dest.size.y))
		draw_texture_rect_region(picture, dest, region, Color(1, 1, 1, 0.85))


func _get_configuration_warnings() -> PackedStringArray:
	var found := PackedStringArray()
	if not get_parent() is TileMap:
		found.append("A Facade has to be a child of the TileMap whose faces it paints, as a TerraceEdge is.")
	if picture == null:
		found.append("No picture: nothing is drawn.")
	return found
