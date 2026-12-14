@tool
extends RefCounted
class_name StealthSight
## What a guard on a stealth map can see: the same walls, and the same rule for
## what stops a look, that combat's line of sight uses - built from the same
## "Blocks" tile data, see-through tiles included.
##
## Its own copy of the walk rather than a call into Combat, which needs a
## battle's controller to ask. The same arithmetic in the same order, though,
## so a wall that hides somebody in a fight hides them here too - the `sneak`
## suite checks the two agree line for line, the way `danger` checks
## Combat._SightGrid. Change the rule in one and the others have to follow.
##
## Bodies are not cover here. In a fight a person in the way stops a shot; out
## here the only people are the guards, and a guard is not going to hide
## Cyrus from another guard.

## How a guard's view is shaped: half of 160 degrees either side of where they
## face, and as far as the walls allow.
const HALF_CONE_DEGREES := 80.0

## The Blocks entry meaning "stops the feet, not the eyes". The same number
## CController reads it as.
const SEE_THROUGH := 3

var _stops_sight := {}
var _terraces := {}
var _low := {}
var _region := Rect2i()
var _tile_map: TileMap = null


func _init(tile_map: TileMap):
	_tile_map = tile_map
	if tile_map == null:
		return
	_region = tile_map.get_used_rect()
	for x in range(_region.position.x, _region.end.x):
		for y in range(_region.position.y, _region.end.y):
			var tile := Vector2i(x, y)
			retile(tile)


## Every tile of the map, for drawing what a guard can see.
func region() -> Rect2i:
	return _region


## Reads `tile` again, its tile changed: something smashed (ExplorationScene "Things that break, on a map").
func retile(tile: Vector2i):
	_stops_sight.erase(tile)
	_terraces.erase(tile)
	_low.erase(tile)
	if _tile_map == null:
		return
	var data = _tile_map.get_cell_tile_data(0, tile)
	if data == null:
		_stops_sight[tile] = true
		return
	var blocks = data.get_custom_data("Blocks")
	if 0 in blocks and not SEE_THROUGH in blocks:
		_stops_sight[tile] = true
		if 1 not in blocks:
			_low[tile] = true
			if Depth.terrace_at(_tile_map, tile):
				_terraces[tile] = true


## Tiles shut off for now - a closed door - on top of the painted walls.
var _shut := {}


## Shuts `tile` off to sight, or opens it again: a door closed or opened. Only
## ever adds to the painted walls; opening a door never sees through a wall.
func set_shut(tile: Vector2i, shut: bool):
	if shut:
		_shut[tile] = true
	else:
		_shut.erase(tile)


func stops_sight(tile: Vector2i) -> bool:
	return _stops_sight.has(tile) or _shut.has(tile) or not _region.has_point(tile)


## Whether a look from `from` reaches `to`. Walked from the lesser end of the
## pair, as Combat.has_line_of_sight does, so two people always agree about
## whether they can see each other.
func clear(from: Vector2i, to: Vector2i, raised := false) -> bool:
	if to.x < from.x or (to.x == from.x and to.y < from.y):
		var swap = from
		from = to
		to = swap
	var dx = absi(to.x - from.x)
	var dy = -absi(to.y - from.y)
	var sx = 1 if from.x < to.x else -1
	var sy = 1 if from.y < to.y else -1
	var err = dx + dy
	var x = from.x
	var y = from.y
	while x != to.x or y != to.y:
		var e2 = 2 * err
		if e2 >= dy:
			err += dy
			x += sx
		if e2 <= dx:
			err += dx
			y += sy
		if x == to.x and y == to.y:
			continue
		var tile := Vector2i(x, y)
		if raised and _low.has(tile) and not _shut.has(tile):
			continue
		if stops_sight(tile):
			return false
	return true


## Whether somebody on `from`, looking along `facing`, sees `to`: inside the
## cone, and with nothing in the way. Their own tile always counts - nobody
## stands on a guard unseen.
func sees(from: Vector2i, facing: Vector2, to: Vector2i, half_cone: float = HALF_CONE_DEGREES) -> bool:
	if from == to:
		return true
	if stops_sight(to) and (not _terraces.has(to) or _shut.has(to)):
		return false
	var towards := Vector2(to - from)
	if facing != Vector2.ZERO and absf(rad_to_deg(facing.angle_to(towards))) > half_cone:
		return false
	# As in Combat.has_line_of_sight, a raised endpoint looks over low cover.
	# Do not change spell targeting, hearing, noses or sensors.
	return terrain_clear(from, to)


func terrain_clear(from: Vector2i, to: Vector2i) -> bool:
	return clear(from, to, _terraces.has(from) or _terraces.has(to))


## Every tile `from` sees looking along `facing` - what is drawn on the map, and
## what spotting is judged by, so the two cannot disagree.
func seen_from(from: Vector2i, facing: Vector2, half_cone: float = HALF_CONE_DEGREES) -> Dictionary:
	var seen := {}
	for x in range(_region.position.x, _region.end.x):
		for y in range(_region.position.y, _region.end.y):
			var tile := Vector2i(x, y)
			if sees(from, facing, tile, half_cone):
				seen[tile] = true
	return seen
