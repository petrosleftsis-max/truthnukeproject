@tool
extends Resource
class_name FigureCanvas
## Optional world art at the creature's native size. These are world pixels
## (Grid.TILE_SIZE per tile), independent of the source frame resolution.
## Both zero keeps legacy sizing. One zero preserves the source aspect ratio.
@export var world_size: Vector2
## Normalized point on the source frame, measured from its top left.
## PROPOSAL (0,0) means the existing bottom centre.
@export var ground_anchor: Vector2


func dimensions(source: Vector2) -> Vector2:
	if world_size.x <= 0 and world_size.y <= 0 or source.x <= 0 or source.y <= 0:
		return Vector2.ZERO
	if world_size.x <= 0:
		return source * (world_size.y / source.y)
	if world_size.y <= 0:
		return source * (world_size.x / source.x)
	return world_size


func anchor(flipped: bool) -> Vector2:
	var point := ground_anchor.clamp(Vector2.ZERO, Vector2.ONE)
	if point == Vector2.ZERO:
		point = Vector2(0.5, 1.0)
	if flipped:
		point.x = 1.0 - point.x
	return point


func bounds(source: Vector2, flipped := false) -> Rect2:
	var extent := dimensions(source)
	return Rect2(-extent * anchor(flipped), extent)
