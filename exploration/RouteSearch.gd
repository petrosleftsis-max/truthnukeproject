extends RefCounted
## A way over a map's ground, tile by tile: the shortest (A*) over ground the party has seen, by ExplorationScene.steps_between, round the
## dangers it knows of (_danger_at). ExplorationScene.walking_route runs one to its end for whoever is called over; WayPath, whose ways
## are longer and go to places not seen yet, a little each frame (`run`'s budget), so that no frame waits on it. Preloaded where it is
## used, so no class_name.
##
## `guiding` (WayPath): the party is led, not walked. So it goes through a shut door the party could open, it is enough to come within
## `near` tiles of `at`, and where the ground seen does not go all the way it ends where there is more to see, on the likeliest way
## there (`there` is false then).

## How many tiles one may look at before it gives up.
const MOST := 40000
## The same for one that is guiding, once it knows somewhere to send them to look: a way that long is better looked for from nearer.
const MOST_GUIDING := 6000

var scene: Node = null
var from := Vector2i.ZERO
var to := Vector2i.ZERO
var guiding := false
## Guiding: the place, in tiles (a tile's middle a half past its number), and how near it is near enough.
var at := Vector2.ZERO
var near := 0.0
## Guiding: places it sent them to look at already, with no more to see there after all.
var looked_at := {}

## The tiles after `from`, ending on where it goes, or empty with no way; whether that is the place itself; whether it is done.
var route: Array[Vector2i] = []
var there := false
var finished := false

var _dangers := {}
var _doors := {}
var _best := {}
var _came := {}
var _done := {}
var _open: Array = []
var _left := MOST
var _looks_on := Vector2i.ZERO
var _has_look := false


func _init(of: Node, start: Vector2i, goal: Vector2i):
	scene = of
	from = start
	to = goal
	at = Vector2(goal) + Vector2(0.5, 0.5)


## Guiding, to within `how_near` tiles of `place`; `doors` are the shut ones the party may open (tile -> StealthDoor).
func guide(place: Vector2, how_near: float, doors: Dictionary) -> RefCounted:
	guiding = true
	at = place
	to = Vector2i(place.floor())
	near = how_near
	_doors = doors
	# Somebody to talk to, a chest, a door that leads elsewhere: beside it is there.
	if near <= 0.0 and not scene.is_walkable(scene._tile_map.map_to_local(to)):
		near = 1.5
	return self


func _seen(tile: Vector2i) -> bool:
	return scene.memory == null or scene.memory.has_seen(tile)


func _is_there(tile: Vector2i) -> bool:
	return tile == to or (near > 0.0 and (Vector2(tile) + Vector2(0.5, 0.5)).distance_to(at) <= near)


func _still(tile: Vector2i) -> float:
	var dx := absi(tile.x - to.x)
	var dy := absi(tile.y - to.y)
	return maxf(maxi(dx, dy) + 0.41421 * mini(dx, dy) - near, 0.0)


func _may_step(a: Vector2i, b: Vector2i) -> bool:
	if _doors.has(b):
		return (a.x == b.x or a.y == b.y) and _doors[b].opens_for(scene._middle_of(a))
	return scene.steps_between(a, b)


## Whether there is more to see from `tile`: ground beside it nobody has seen.
func _looks_out(tile: Vector2i) -> bool:
	if looked_at.has(tile) or maxi(absi(tile.x - from.x), absi(tile.y - from.y)) <= 1:
		return false
	for side in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
		if not _seen(tile + side) and scene.is_walkable(scene._tile_map.map_to_local(tile + side)):
			return true
	return false


## Looks on for `milliseconds` (below 0: until it is done). Whether it is done.
func run(milliseconds: float = -1.0) -> bool:
	if finished:
		return true
	if _best.is_empty():
		if scene._tile_map == null or (not guiding and from != to and not _seen(to)):
			return _finish()
		if _is_there(from):
			there = true
			route.append(from)
			return _finish()
		_dangers = scene._known_dangers()
		_best[from] = 0.0
		_push(_open, [_still(from), from])
	var until := Time.get_ticks_usec() + int(milliseconds * 1000.0)
	while not _open.is_empty() and _left > 0:
		if milliseconds >= 0.0 and _left % 8 == 0 and Time.get_ticks_usec() > until:
			_left -= 1
			return false
		_left -= 1
		var here: Vector2i = _pop(_open)[1]
		if _done.has(here):
			continue
		_done[here] = true
		if _is_there(here):
			there = true
			_lay(here)
			return _finish()
		if guiding and not _has_look and _looks_out(here):
			_has_look = true
			_looks_on = here
			_left = mini(_left, MOST_GUIDING)
		for step in scene.STEPS:
			var next: Vector2i = here + step
			if _done.has(next) or not _seen(next) or not _may_step(here, next):
				continue
			var danger: float = scene._danger_at(next, _dangers)
			if is_inf(danger):
				continue
			var cost: float = _best[here] + (1.41421 if step.x != 0 and step.y != 0 else 1.0) + danger
			if cost < _best.get(next, INF):
				_best[next] = cost
				_came[next] = here
				_push(_open, [cost + _still(next), next])
	if _has_look:
		_lay(_looks_on)
	return _finish()


func _finish() -> bool:
	finished = true
	_open = []
	_best = {from: 0.0}
	_came = {}
	_done = {}
	return true


func _lay(end: Vector2i):
	var tile := end
	while tile != from:
		route.push_front(tile)
		tile = _came[tile]


static func _push(heap: Array, item: Array):
	heap.append(item)
	var i := heap.size() - 1
	while i > 0:
		var up := (i - 1) / 2
		if heap[up][0] <= heap[i][0]:
			break
		var swap = heap[up]
		heap[up] = heap[i]
		heap[i] = swap
		i = up


static func _pop(heap: Array) -> Array:
	var top: Array = heap[0]
	var last: Array = heap.pop_back()
	if heap.is_empty():
		return top
	heap[0] = last
	var i := 0
	while true:
		var small := i
		for child in [2 * i + 1, 2 * i + 2]:
			if child < heap.size() and heap[child][0] < heap[small][0]:
				small = child
		if small == i:
			return top
		var swap = heap[small]
		heap[small] = heap[i]
		heap[i] = swap
		i = small
	return top
