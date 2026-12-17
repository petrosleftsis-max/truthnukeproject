@tool
@icon("res://art/editor_icons/depth_piece.svg")
extends Resource
class_name TreeArt
## A tree in three pictures, for a DepthPiece of Kind Tree (DepthPiece "A tree in parts"; docs/tree_art_spec.md; the designer and
## their artist, 2026-12-16). The canopy is drawn over everybody, the trunk among the figures, sorted by its foot, and the roots on
## the ground under them. Each picture is drawn at its own size times Art Scale (and the piece's Tree Size), and the three are put
## together by the points marked on them, in that picture's own pixels, from its top-left corner. A point left at -1, -1 is the
## picture's own: the bottom middle of the trunk for its foot, its top middle for where it meets the canopy, and the middle of the
## canopy and of the roots. Any picture left empty is drawn by the placeholder. Only to look at; every number a PROPOSAL.

## The leaves, seen from above: drawn over everybody, leaning with the view and swaying with the wind. Its Attach point is held
## to the top of the trunk.
@export var canopy: Texture2D = null : set = _set_canopy
## Where the trunk's top meets the canopy, in the canopy picture's pixels. -1, -1: its middle.
@export var canopy_attach: Vector2 = Vector2(-1.0, -1.0) : set = _set_canopy_attach
## The trunk standing up, as seen from the front and a little above: drawn among the figures, so whoever stands in front of its
## foot is over it and whoever is behind it is under it and seen through it. It bends with the wind from its foot up, and leans
## from its foot to its top as the view moves. What is drawn above Trunk Top (boughs reaching up into the leaves) moves with the
## canopy.
@export var trunk: Texture2D = null : set = _set_trunk
## Where the trunk stands on the ground, in the trunk picture's pixels: the middle of its foot. -1, -1: its bottom middle.
@export var trunk_foot: Vector2 = Vector2(-1.0, -1.0) : set = _set_trunk_foot
## Where the trunk meets the canopy, in the trunk picture's pixels. -1, -1: its top middle.
@export var trunk_top: Vector2 = Vector2(-1.0, -1.0) : set = _set_trunk_top
## What lies on the ground about its foot (roots, moss, fallen leaves): under everybody, never moving.
@export var roots: Texture2D = null : set = _set_roots
## Where the roots are under the trunk's foot, in the roots picture's pixels. -1, -1: its middle.
@export var roots_foot: Vector2 = Vector2(-1.0, -1.0) : set = _set_roots_foot
## How many pixels of the world each pixel of the pictures is: 1 for pictures painted at the game's own size (a tile is 256), 2 for
## ones painted at half of it.
@export_range(0.1, 8.0, 0.05, "or_greater") var art_scale: float = 1.0 : set = _set_art_scale


func _set_canopy(value: Texture2D):
	canopy = value
	emit_changed()


func _set_canopy_attach(value: Vector2):
	canopy_attach = value
	emit_changed()


func _set_trunk(value: Texture2D):
	trunk = value
	emit_changed()


func _set_trunk_foot(value: Vector2):
	trunk_foot = value
	emit_changed()


func _set_trunk_top(value: Vector2):
	trunk_top = value
	emit_changed()


func _set_roots(value: Texture2D):
	roots = value
	emit_changed()


func _set_roots_foot(value: Vector2):
	roots_foot = value
	emit_changed()


func _set_art_scale(value: float):
	art_scale = maxf(value, 0.01)
	emit_changed()


## The canopy's attach point in its own pixels, with -1, -1 read as its middle.
func canopy_point() -> Vector2:
	if canopy == null:
		return Vector2.ZERO
	return _or(canopy_attach, canopy.get_size() * 0.5)


## The trunk's foot and top in its own pixels, with -1, -1 read as its bottom middle and top middle.
func trunk_foot_point() -> Vector2:
	if trunk == null:
		return Vector2.ZERO
	var size := trunk.get_size()
	return _or(trunk_foot, Vector2(size.x * 0.5, size.y))


func trunk_top_point() -> Vector2:
	if trunk == null:
		return Vector2.ZERO
	return _or(trunk_top, Vector2(trunk.get_size().x * 0.5, 0.0))


## The roots' point under the trunk's foot in their own pixels, with -1, -1 read as their middle.
func roots_point() -> Vector2:
	if roots == null:
		return Vector2.ZERO
	return _or(roots_foot, roots.get_size() * 0.5)


## A point as given, or `fallback` where it was left at -1 (each axis on its own).
static func _or(point: Vector2, fallback: Vector2) -> Vector2:
	return Vector2(fallback.x if point.x < 0.0 else point.x, fallback.y if point.y < 0.0 else point.y)


## What is wrong with it, for the piece's warnings in the editor: a trunk whose top is not above its foot.
func problems() -> PackedStringArray:
	var found := PackedStringArray()
	if trunk != null and trunk_top_point().y >= trunk_foot_point().y:
		found.append("Tree Art: Trunk Top has to be above Trunk Foot in the trunk picture (a smaller y).")
	return found
