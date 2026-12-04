@tool
@icon("res://art/editor_icons/light_source.svg")
extends Node2D
class_name LightSource
## A light on a map or a fight's terrain (Light): everything within Bright Tiles that it has a clear
## line to is Bright, and on out to Dim Tiles it is Dim. Walls stop it. Tick Opening for a cave mouth,
## a hole in the roof or a window, which lets in only what the sun gives: all of it by day, only
## the Dim at dusk and dawn, nothing at night.
##
## On a wall (the designer, 2026-12-03): with On The Wall ticked and placed on a wall tile, it hangs on one side of that wall
## instead of standing on the ground. The game draws a wall WALL_LIFT higher than it is painted (Depth), so a lamp left on the
## ground inside a wall tile was hidden behind the wall's face. Hanging, its flame is drawn up the wall where the wall is drawn,
## over it, and it lights the rules from the open tile on that side, so it does not shine through the wall into what is behind.
## In the editor it shows the wall as the game will draw it, where its flame will be and the tile it shines from.

enum WallSide { AUTOMATIC, SOUTH, NORTH, EAST, WEST }

@export var bright_tiles: float = 3.0 : set = _set_bright
@export var dim_tiles: float = 6.0 : set = _set_dim
## The colour of the light on the ground. A placeholder look, like the rest.
@export var colour: Color = Color(1.0, 0.74, 0.42)
## Whether it is giving light to begin with.
@export var lit: bool = true
## Lit around dusk and put out around dawn, each one at a slightly different minute (Light.lamp_lit_at), going by the clock.
@export var by_the_clock: bool = false
## A way in for the sun, not a flame of its own.
@export var opening: bool = false
## Whether it breathes, as a flame does.
@export var flickers: bool = true
## Whether a small flame is drawn where it stands, for one with no art of its own to stand on.
@export var shows_flame: bool = true
@export_group("On a wall")
## Hangs on a side of the wall tile it is placed on, instead of standing on the ground: its flame drawn up the wall, its light
## from the open tile on that side only. Placed anywhere but on a wall tile, it stands as any lamp does.
@export var on_the_wall: bool = false : set = _set_on_the_wall
## Which side of its wall it hangs on. Automatic: of the sides with open ground beside them (not a wall, not off the map), the
## one whose edge it is placed nearest. South is the face that is seen; on the north side it shows over the far edge of the
## wall's top, since any lower it would be behind the wall. A side with no open ground beside it is not used: Automatic instead.
@export var wall_side: WallSide = WallSide.AUTOMATIC : set = _set_wall_side
## How high up the wall it hangs, in pixels of the map above the floor at the wall's foot (a wall is Depth.WALL_LIFT, 192, high).
## PROPOSAL.
@export var height_on_wall: float = 120.0 : set = _set_height_on_wall

## How far from a wall tile's corners a lamp on it keeps, as a share of the tile, so it never hangs off the end of the wall; and
## how far out into the open tile the light that is seen is put, so the wall's own shadow does not swallow it; and how far out
## from the wall its flame stands on its bracket on the north, east and west sides, so a roof over the room behind the wall does
## not cover half of it (on the south it hangs on the face, which is seen). PROPOSAL.
const WALL_CORNER_SHARE := 0.15
const WALL_LIGHT_OUT := 0.2
const WALL_FLAME_OUT := 0.18
const SIDE_WAYS := {WallSide.SOUTH: Vector2i.DOWN, WallSide.NORTH: Vector2i.UP, WallSide.EAST: Vector2i.RIGHT, WallSide.WEST: Vector2i.LEFT}
const SIDE_NAMES := {WallSide.SOUTH: "south", WallSide.NORTH: "north", WallSide.EAST: "east", WallSide.WEST: "west"}

var _tile_map: TileMap = null
var _flame: _Flame = null
var _hanging := false


func _set_bright(value: float):
	bright_tiles = maxf(value, 0.0)
	queue_redraw()


func _set_dim(value: float):
	dim_tiles = maxf(value, 0.0)
	queue_redraw()


func _set_on_the_wall(value: bool):
	on_the_wall = value
	_wall_changed()


func _set_wall_side(value: WallSide):
	wall_side = value
	_wall_changed()


func _set_height_on_wall(value: float):
	height_on_wall = maxf(value, 0.0)
	_wall_changed()


func _wall_changed():
	queue_redraw()
	if Engine.is_editor_hint():
		update_configuration_warnings()
	elif is_inside_tree():
		set_process(on_the_wall)


func _ready():
	if Engine.is_editor_hint():
		set_notify_transform(true)
		return
	set_process(on_the_wall)


func _notification(what: int):
	if what == NOTIFICATION_TRANSFORM_CHANGED and Engine.is_editor_hint():
		queue_redraw()
		update_configuration_warnings()


## What it gives now, as LightMap wants it, or nothing. Hanging on a wall, from the open tile it faces, with "point" where the light
## that is seen goes (in `tile_map`'s own coordinates; LightView).
func source_now(tile_map: TileMap, time: int, minute: int = -1, shift: int = 0) -> Dictionary:
	if not lit or (by_the_clock and minute >= 0 and not lit_by_the_clock_at(minute, shift)):
		return {}
	var bright := bright_tiles
	var dim := dim_tiles
	if opening:
		var shares: Array = Light.opening_shares(time)
		bright *= shares[0]
		dim *= shares[1]
	if dim <= 0.0 and bright <= 0.0:
		return {}
	var source := {"tile": tile_map.local_to_map(tile_map.to_local(global_position)), "bright": bright, "dim": dim,
		"colour": colour, "flickers": flickers and not opening, "opening": opening, "node": self}
	var hang := hang_on(tile_map)
	if not hang.is_empty():
		source.tile = hang.from
		source["point"] = hang.light
	return source


## The tile it lights from: the open tile its wall faces when it hangs on one, else the tile it stands on.
func light_tile(tile_map: TileMap) -> Vector2i:
	var hang := hang_on(tile_map)
	if not hang.is_empty():
		return hang.from
	return tile_map.local_to_map(tile_map.to_local(global_position))


## Whether it is lit at `minute`, going by the clock. Told apart from the others by where it stands, so it is the same on both machines.
func lit_by_the_clock_at(minute: int, shift: int = 0) -> bool:
	var at := Vector2i(global_position / float(Grid.TILE_SIZE))
	return Light.lamp_lit_at(minute, at.x * 37 + at.y * 101, shift)


## --- On a wall ---

## Where it hangs on its wall, or nothing when it stands on the ground: not On The Wall, not on a wall tile, or no open ground
## beside its wall. Points are in `tile_map`'s own coordinates: "wall" (its tile), "side" (a WallSide), "from" (the open tile it
## lights the rules from), "foot" (the point at the bottom of the wall's side it hangs over), "light" (where the light that is
## seen goes), "drawn" (where its flame is drawn), "sorts" (the y it is drawn in front of what lies behind by), "fell_back" (the
## side it was told had no open ground, so Automatic chose).
func hang_on(tile_map: TileMap) -> Dictionary:
	if not on_the_wall or tile_map == null or not is_inside_tree():
		return {}
	var tile := float(Grid.TILE_SIZE)
	var local := tile_map.to_local(global_position)
	var wall := tile_map.local_to_map(local)
	if Depth.kind_at(tile_map, wall) != Depth.Kind.WALL:
		return {}
	var corner := tile_map.map_to_local(wall) - Vector2(tile, tile) * 0.5
	var within := ((local - corner) / tile).clamp(Vector2.ZERO, Vector2.ONE)
	var side := _side_for(tile_map, wall, within)
	if side == WallSide.AUTOMATIC:
		return {}
	var on_edge := within.clamp(Vector2(WALL_CORNER_SHARE, WALL_CORNER_SHARE), Vector2(1.0 - WALL_CORNER_SHARE, 1.0 - WALL_CORNER_SHARE))
	match side:
		WallSide.SOUTH:
			on_edge.y = 1.0
		WallSide.NORTH:
			on_edge.y = 0.0
		WallSide.EAST:
			on_edge.x = 1.0
		WallSide.WEST:
			on_edge.x = 0.0
	var foot := corner + on_edge * tile
	var lift := Depth.lift_at(tile_map, wall)
	var up := lift if side == WallSide.NORTH else minf(height_on_wall, lift)
	var way: Vector2i = SIDE_WAYS[side]
	var sorts := foot.y
	match side:
		WallSide.SOUTH:
			sorts = foot.y + 1.0
		WallSide.NORTH:
			sorts = corner.y + tile - 1.0
	var out := 0.0 if side == WallSide.SOUTH else tile * WALL_FLAME_OUT
	return {"wall": wall, "side": side, "from": wall + way, "foot": foot, "light": foot + Vector2(way) * tile * WALL_LIGHT_OUT,
		"drawn": foot + Vector2(way) * out - Vector2(0.0, up), "sorts": sorts,
		"fell_back": wall_side != WallSide.AUTOMATIC and side != wall_side}


func _side_for(tile_map: TileMap, wall: Vector2i, within: Vector2) -> int:
	if wall_side != WallSide.AUTOMATIC and _open_beside(tile_map, wall, wall_side):
		return wall_side
	var best := WallSide.AUTOMATIC
	var nearest := INF
	for side in [WallSide.SOUTH, WallSide.NORTH, WallSide.EAST, WallSide.WEST]:
		if not _open_beside(tile_map, wall, side):
			continue
		var away: float = [1.0 - within.y, within.y, 1.0 - within.x, within.x][side - 1]
		if away < nearest - 0.0001:
			nearest = away
			best = side
	return best


static func _open_beside(tile_map: TileMap, wall: Vector2i, side: int) -> bool:
	var kind := Depth.kind_at(tile_map, wall + SIDE_WAYS[side])
	return kind == Depth.Kind.FLOOR or kind == Depth.Kind.HIGH


## The TileMap of the map or terrain it is placed on: the first one beside it or beside anything it is under.
func tile_map_here() -> TileMap:
	if _tile_map != null and is_instance_valid(_tile_map) and _tile_map.is_inside_tree():
		return _tile_map
	_tile_map = null
	var at: Node = get_parent()
	while at != null and _tile_map == null:
		for child in at.get_children():
			if child is TileMap:
				_tile_map = child
				break
		at = at.get_parent()
	return _tile_map


## Its flame, hanging: drawn where the wall is drawn, in front of the wall - on a map by the z of where it sorts (Depth.z_at), in
## a fight among the figures' y-sorted layer, as DepthPiece's things that stand are.
func _process(_delta: float):
	if Engine.is_editor_hint():
		return
	_keep_the_flame()


func _keep_the_flame():
	var tile_map := tile_map_here()
	var hang := hang_on(tile_map)
	var hanging := not hang.is_empty()
	if hanging != _hanging:
		_hanging = hanging
		queue_redraw()
	if not hanging:
		if _flame != null:
			_flame.visible = false
		return
	if _flame == null or not is_instance_valid(_flame):
		_flame = _Flame.new()
		_flame.name = "WallFlame"
		_flame.lamp = self
		add_child(_flame, false, Node.INTERNAL_MODE_FRONT)
	var drawn: Vector2 = tile_map.to_global(hang.drawn)
	var sorts: Vector2 = tile_map.to_global(Vector2(hang.foot.x, hang.sorts))
	var view: DepthView = DepthView.showing
	var here := view != null and is_instance_valid(view) and Depth.same_scene(view, self)
	if here and view._layer != null:
		if _flame.get_parent() != view._layer:
			_flame.reparent(view._layer, false)
		_flame.z_as_relative = true
		_flame.z_index = 1
		_flame.global_position = sorts
	else:
		if _flame.get_parent() != self:
			_flame.reparent(self, false)
		_flame.global_position = sorts
		if here:
			_flame.z_as_relative = false
			_flame.z_index = Depth.z_at(sorts.y, view._top)
	var offset := drawn - sorts
	var shown := lit and shows_flame and not opening and is_visible_in_tree()
	if _flame.offset != offset or _flame.colour != colour or _flame.visible != shown:
		_flame.offset = offset
		_flame.colour = colour
		_flame.visible = shown
		_flame.queue_redraw()


## Where its flame is drawn now, in the world, or null when it is not hanging (for a test).
func flame_drawn_at():
	if _flame == null or not is_instance_valid(_flame) or not _hanging:
		return null
	return _flame.global_position + _flame.offset


## The flame's node while it hangs, for a test: its z and where it is in the tree.
func wall_flame() -> Node2D:
	return _flame if _hanging else null


func _exit_tree():
	if _flame != null and is_instance_valid(_flame) and _flame.get_parent() != self:
		_flame.queue_free()
		_flame = null


func _get_configuration_warnings() -> PackedStringArray:
	var warnings := PackedStringArray()
	var tile_map := tile_map_here()
	if not on_the_wall or tile_map == null:
		return warnings
	var wall := tile_map.local_to_map(tile_map.to_local(global_position))
	if Depth.kind_at(tile_map, wall) != Depth.Kind.WALL:
		warnings.append("On The Wall, but not on a wall tile: it stands on the ground as any lamp does. Move it onto the wall it hangs on.")
		return warnings
	var hang := hang_on(tile_map)
	if hang.is_empty():
		warnings.append("Its wall has no open ground beside it on any side: it stands on the ground as any lamp does.")
	elif hang.fell_back:
		warnings.append("Its wall has no open ground to the %s, so it hangs on the %s side." % [SIDE_NAMES[wall_side], SIDE_NAMES[hang.side]])
	return warnings


func _draw():
	var tile := float(Grid.TILE_SIZE)
	var hang := {}
	var tile_map: TileMap = null
	if on_the_wall:
		tile_map = tile_map_here()
		hang = hang_on(tile_map)
	if Engine.is_editor_hint():
		var middle := Vector2.ZERO
		if not hang.is_empty():
			middle = to_local(tile_map.to_global(tile_map.map_to_local(hang.from)))
			_draw_where_it_hangs(tile_map, hang)
		draw_arc(middle, tile * bright_tiles, 0.0, TAU, 48, Color(colour, 0.9), 4.0)
		draw_arc(middle, tile * dim_tiles, 0.0, TAU, 48, Color(colour, 0.45), 3.0)
	if shows_flame and not opening and lit and hang.is_empty():
		var size := tile * 0.16
		draw_circle(Vector2.ZERO, size, Color(colour, 0.95))
		draw_circle(Vector2.ZERO, size * 0.5, Color(1.0, 0.95, 0.8))


## In the editor: the wall it hangs on as the game draws it (its top lifted, its face under), the tile it shines from, and its
## flame where the game will draw it, with a line from where it is placed.
func _draw_where_it_hangs(tile_map: TileMap, hang: Dictionary):
	var tile := float(Grid.TILE_SIZE)
	var half := Vector2(tile, tile) * 0.5
	var wall_at: Vector2 = tile_map.map_to_local(hang.wall) - half
	var lift := Depth.lift_at(tile_map, hang.wall)
	var edge := Color(1.0, 1.0, 1.0, 0.75)
	var top := Rect2(_here(tile_map, wall_at - Vector2(0.0, lift)), Vector2(tile, tile))
	draw_rect(top, Color(1.0, 1.0, 1.0, 0.08), true)
	draw_rect(top, edge, false, 3.0)
	var face := Depth.face_under(Depth.lifts_of(tile_map), hang.wall)
	if face > 0.0:
		var face_rect := Rect2(_here(tile_map, wall_at + Vector2(0.0, tile - face)), Vector2(tile, face))
		draw_rect(face_rect, Color(0.0, 0.0, 0.0, 0.18), true)
		draw_rect(face_rect, edge, false, 3.0)
	var from := Rect2(_here(tile_map, tile_map.map_to_local(hang.from) - half), Vector2(tile, tile)).grow(-8.0)
	draw_rect(from, Color(colour, 0.9), false, 4.0)
	var flame := _here(tile_map, hang.drawn)
	draw_line(Vector2.ZERO, flame, Color(colour, 0.6), 3.0)
	draw_circle(Vector2.ZERO, tile * 0.05, Color(colour, 0.6))
	if shows_flame and not opening:
		draw_circle(flame, tile * 0.16, Color(colour, 0.95 if lit else 0.35))
		draw_circle(flame, tile * 0.08, Color(1.0, 0.95, 0.8, 0.95 if lit else 0.35))


func _here(tile_map: TileMap, point: Vector2) -> Vector2:
	return to_local(tile_map.to_global(point))


## The flame of a lamp hanging on a wall, drawn apart from the lamp so a fight can sort it among its figures.
class _Flame extends Node2D:
	var lamp: Node2D = null
	var offset := Vector2.ZERO
	var colour := Color.WHITE

	func _draw():
		var size := float(Grid.TILE_SIZE) * 0.16
		draw_circle(offset, size, Color(colour, 0.95))
		draw_circle(offset, size * 0.5, Color(1.0, 0.95, 0.8))
