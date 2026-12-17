extends RefCounted
## Shots the map's view is given (the designer's Evergrove pass, 2026-12-17; PROPOSAL): somewhere to look - a place, a rectangle or
## somebody to follow - for a while, at a zoom, the party held meanwhile when the shot says so, and glided back to whoever leads
## after the last. A MapChange seen happening asks for one, a performance (Routine) follows its performers in one, and the
## conversations' camera commands are to (docs/evergrove_pass.md).
## The ExplorationScene owns one (`shots`) and asks `steer` every frame before anything else moves its view; while it steers, the
## camera's other masters only note where they would aim (ExplorationScene._camera_gliding). Only to look at: nothing here decides
## anything, and over a network each machine's view goes its own way. Headless the view does not move and nothing is held, unless
## CameraController.moves_headless.

## How quickly the view glides to a shot: the share of the way left covered in a second is 1 - e^-GLIDE.
const GLIDE := 3.2
## The least zoom a shot pulls back to, to take a whole place in.
const LEAST_ZOOM := 0.22
## How much of the view a place framed takes up.
const FILLS_THE_VIEW := 0.8

var scene: Node = null
## [{at (Vector2), follow (Node2D or null), rect (Rect2 or null), zoom, left, holds, forever}]
var _shots: Array = []
var _back_to := []


func _init(the_scene: Node):
	scene = the_scene


## Whether the view can be moved at all here.
func moves() -> bool:
	return scene != null and scene.camera != null and (DisplayServer.get_name() != "headless" or CameraController.moves_headless)


## A shot of `what` - a point in the world, a Rect2 to take in whole, or a Node2D to follow - for `seconds` (INF: until let go by
## `clear`), at `zoom` (0: the zoom it has, pulled back only as far as a rect needs). `holds` keeps the party and the guards where
## they are meanwhile. Queued after any shot already given unless `at_once`.
func show(what, seconds: float, zoom: float = 0.0, holds: bool = true, at_once: bool = false):
	if not moves():
		return
	var shot := {"at": Vector2.ZERO, "follow": null, "rect": null, "zoom": zoom, "left": seconds, "holds": holds}
	if what is Node2D:
		shot.follow = what
		shot.at = what.global_position
	elif what is Rect2:
		shot.rect = what
		shot.at = what.get_center()
	elif what is Vector2:
		shot.at = what
	else:
		return
	if _shots.is_empty():
		_back_to = [scene.camera.position, scene.camera.zoom.x]
	if at_once:
		_shots.clear()
	_shots.append(shot)


## Whether a shot is being shown.
func showing() -> bool:
	return not _shots.is_empty()


## Whether the shot being shown holds the party.
func holding() -> bool:
	return not _shots.is_empty() and _shots[0].holds


## Lets every shot go and glides back.
func clear():
	if _shots.is_empty():
		return
	_shots.clear()
	_glide_back()


## Lets go of every shot of `what` (a Node2D followed, or a place), the rest kept; back to whoever leads once none is left.
func let_go(what):
	if _shots.is_empty():
		return
	_shots = _shots.filter(func(shot): return not _of(shot, what))
	if _shots.is_empty():
		_glide_back()


func _of(shot: Dictionary, what) -> bool:
	if what is Node2D:
		return typeof(shot.follow) == TYPE_OBJECT and is_instance_valid(shot.follow) and shot.follow == what
	return shot.follow == null and shot.rect == null and what is Vector2 and shot.at == what


## Ends the shot being shown (its seconds spent), going on to the next or back.
func next():
	if _shots.is_empty():
		return
	_shots.pop_front()
	if _shots.is_empty():
		_glide_back()


## One frame: whether a shot has the view now.
func steer(delta: float) -> bool:
	if _shots.is_empty():
		return false
	if not moves():
		_shots.clear()
		return false
	var shot: Dictionary = _shots[0]
	var at: Vector2 = shot.at
	if typeof(shot.follow) == TYPE_OBJECT:
		if is_instance_valid(shot.follow):
			at = shot.follow.global_position
			shot.at = at
		elif shot.left == INF:
			# Following somebody gone, until let go: nothing is left to look at.
			next()
			return true
	var zoom: float = shot.zoom if shot.zoom > 0.0 else _zoom_for(shot)
	var share := 1.0 - exp(-GLIDE * delta)
	scene.camera.position = scene.camera.position.lerp(at, share)
	scene.camera.zoom = scene.camera.zoom.lerp(Vector2.ONE * zoom, share)
	if scene.camera.has_method("clamp_to_map"):
		scene.camera.clamp_to_map()
	shot.left -= delta
	if shot.left <= 0.0:
		next()
	return true


## The zoom a shot is taken at: the zoom the view had as the shots began, pulled back as far as a rect needs to be seen whole.
func _zoom_for(shot: Dictionary) -> float:
	var had: float = _back_to[1] if _back_to.size() > 1 else scene.camera.zoom.x
	if shot.rect == null:
		return had
	var rect: Rect2 = shot.rect
	var view: Vector2 = scene.get_viewport().get_visible_rect().size
	if rect.size.x <= 0.0 or rect.size.y <= 0.0:
		return had
	var fits := minf(view.x / rect.size.x, view.y / rect.size.y) * FILLS_THE_VIEW
	return clampf(minf(had, fits), LEAST_ZOOM, had)


## Back to whoever leads, as a conversation's glide comes back (ExplorationScene._glide_camera).
func _glide_back():
	if scene == null or scene.camera == null:
		return
	scene._gliding_back = scene.CAMERA_BACK_SECONDS
	var group = scene._camera_group()
	if group != null and group.leader != null:
		scene._camera_aim = [group.position_of_leader(), _back_to[1] if _back_to.size() > 1 else scene.camera.zoom.x]
	elif not _back_to.is_empty():
		scene._camera_aim = _back_to.duplicate()
	_back_to = []
