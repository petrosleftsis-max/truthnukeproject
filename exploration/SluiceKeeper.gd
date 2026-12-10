extends Node
## A map's sluices (Sluice), kept: what happens as one is let out or let in again while the map is looked at. Loaded by path, no
## class_name; the map's is ExplorationScene.sluices (the designer, 2026-12-10: all nine of "The drain, further",
## docs/proposals_2026-12-04_elements.md). Every number PROPOSAL.
##
## Every one of them, as its flag changes (turn):
##  - its water is seen to go or come back (SluiceWater), a tile too deep to walk given over as the water leaves it;
##  - it is heard HEARD_TILES off, and a pool gone dry is out of place: a guard comes to look (StealthWatch's oddity "pool");
##  - out of sight of whoever pulled the lever, the view goes to it while it does, everybody held meanwhile (The view goes there);
##  - the floor it leaves is wet for a minute (MapElements "Wet floor");
##  - the walls keep a line where the water stood (DepthView, SluiceBed).
## By its own choice: what stood under the water comes to light (What the water hid), the water comes up in another place (Flows Into),
## leaves and fish and a grate (SluiceBed).

const SluiceWater := preload("res://exploration/SluiceWater.gd")
const SluiceBed := preload("res://exploration/SluiceBed.gd")

const HEARD_TILES := 8.0
## How far off a guard makes out a pool with no water in it.
const DRY_SEEN_TILES := 8.0
## How long the view stays on the water once there, and on where it comes up again, and how much of the view it may fill.
const LOOKS_SECONDS := 4.0
const LOOKS_ON_SECONDS := 2.6
const LOOKS_FIRST_SECONDS := 1.6
const FILLS_THE_VIEW := 0.7
const LEAST_ZOOM := 0.32
## How far in from the view's edge the middle of the water has to be to count as seen already, as a share of the view.
const IN_VIEW := 0.12
const UNCOVERS_SECONDS := 0.9

## The map (ExplorationScene) this belongs to.
var scene: Node = null
## The water of each sluice that is going or coming, or the wet it left: Sluice -> SluiceWater.
var waters := {}
## What lies on each one's floor, while there is a view: Sluice -> SluiceBed.
var beds := {}
## What each has under its water now: node -> {"sluice", "shown"}.
var under := {}
## The pools gone dry that a guard may notice: Sluice -> Node2D.
var _dry_marks := {}
## Where the view goes, in turn: [{"at", "zoom", "left"}].
var _looks: Array = []
var _sluices: Array = []


func _map() -> Node:
	return scene.get_node_or_null(ExplorationScene.MAP_NODE) if scene != null else null


func _tile_map() -> TileMap:
	return scene.get("_tile_map") if scene != null else null


func _world(tile: Vector2i) -> Vector2:
	return _tile_map().to_global(_tile_map().map_to_local(tile))


func pool_of(sluice: Sluice) -> Dictionary:
	return sluice.pool(_tile_map(), _map())


## The map has come up, its sluices laid as their flags stand: what is under them put out of sight, what lies on their floors drawn,
## and the levers a fight here can pull written down (Campaign.map_levers).
func begin():
	Campaign.map_levers = []
	var map := _map()
	if map == null or _tile_map() == null:
		return
	_sluices = map.find_children("*", "Sluice", true, false)
	if _sluices.is_empty():
		return
	for lever in map.find_children("*", "Interactable", true, false):
		if lever.sets_flag != "" and _sluices.any(func(sluice): return sluice.flag == lever.sets_flag):
			Campaign.map_levers.append({"tile": _tile_map().local_to_map(_tile_map().to_local(lever.global_position)), "flag": lever.sets_flag,
				"needs": lever.requires_flag, "hacked": "hacked:" + lever.hack_id() if lever.hack != null else ""})
	for sluice in _sluices:
		if LightView.shown():
			beds[sluice] = SluiceBed.dress(sluice, _tile_map(), map)
			_tile_map().add_child(beds[sluice])
			if beds[sluice].afloat != null:
				_tile_map().add_child(beds[sluice].afloat)
			# Wet still from before a fight, or the last time the map was open.
			var still_wet: float = scene.elements.wet_share(pool_of(sluice).keys()) if sluice.dry else 0.0
			if still_wet > 0.0:
				_show_water(sluice, _emptied(sluice), false, 0.0).only_wet(still_wet)
			_in_order(sluice)
		if not sluice.dry:
			_cover(sluice, pool_of(sluice).keys())
	_keep_guards_dry()


## What a sluice's tiles were before they were let out, for SluiceWater to draw.
func _emptied(sluice: Sluice) -> Dictionary:
	return sluice._was


func _process(_delta: float):
	# Whatever else shows things (a mark seen, a place seen), what is under the water stays there.
	for node in under.keys():
		if not is_instance_valid(node):
			under.erase(node)
		elif node.visible:
			under[node].shown = true
			node.visible = false


## `sluice` let out, or in again, as its flag has it now (Sluice asks, four times a second) - or not yet: while the water is still going
## or coming, or while one of the party stands where it would come.
func turn(sluice: Sluice):
	var tile_map := _tile_map()
	if tile_map == null or sluice.dry_now() == sluice.dry:
		return
	var before = waters.get(sluice)
	if before != null and is_instance_valid(before) and not before._done:
		return
	var fills := not sluice.dry_now()
	var pool := pool_of(sluice)
	if fills:
		for group in scene.all_groups():
			for member in group._members():
				if pool.has(tile_map.local_to_map(tile_map.to_local(member.global_position))):
					return
	var at := _world(sluice.drain_tile(tile_map, _map()))
	MapFeel.sound(&"sluice", -4.0 if not sluice.is_fed() else -9.0, 1.0, at)
	if not sluice.is_fed():
		var lever := _lever_of(sluice)
		if lever != null and lever.use_sound == null:
			MapFeel.sound(&"lever", -5.0, 1.0, lever.global_position)
		scene.log_message("%s\n" % ("The water comes back." if fills else "The water drains away."))
	elif fills:
		scene.log_message("It comes up again somewhere else.\n")
	_look_there(sluice, at)
	_heard(sluice, fills)
	if fills:
		_cover(sluice, pool.keys())
	if not LightView.shown():
		lay(sluice)
		_gone_from(sluice, pool.keys())
	else:
		_flow(sluice, fills, before)
	_keep_guards_dry()
	# Where it goes to, at once.
	var to := sluice.get_node_or_null(sluice.flows_into) as Sluice if not sluice.flows_into.is_empty() else null
	if to != null and to._fed_by == sluice:
		turn(to)


## The water of `sluice` seen to go, or to come back.
func _flow(sluice: Sluice, fills: bool, before):
	var pool := pool_of(sluice)
	var still_wet := 0.0
	if before != null and is_instance_valid(before):
		still_wet = before._damp
		before.queue_free()
	if fills:
		var water := _show_water(sluice, _emptied(sluice), true, still_wet)
		for tile in pool:
			scene.set_tile_shut(tile, true)
		water.over.connect(func():
			for tile in pool:
				scene.set_tile_shut(tile, false)
			lay(sluice)
			_gone_from(sluice, []))
		return
	var deep := pool.keys().filter(func(tile): return not scene.is_walkable(_world(tile)))
	lay(sluice)
	var water := _show_water(sluice, _emptied(sluice), false, 0.0)
	for tile in deep:
		scene.set_tile_shut(tile, true)
	water.left.connect(func(tiles: Array):
		for tile in tiles:
			if deep.has(tile):
				scene.set_tile_shut(tile, false)
		_gone_from(sluice, tiles))


## The drawing of it, over the floor.
func _show_water(sluice: Sluice, tiles: Dictionary, fills: bool, still_wet: float) -> Node2D:
	var water: Node2D = SluiceWater.new()
	waters[sluice] = water
	water.sluice = sluice
	water.start(_tile_map(), tiles, sluice.patches(_tile_map(), _map()), fills, still_wet)
	_tile_map().add_child(water)
	if beds.has(sluice):
		beds[sluice].water = water
	_in_order(sluice)
	return water


## Straight over the floor, under the light's own ground and shade and whoever walks there: what lies on it, the water, what floats.
func _in_order(sluice: Sluice):
	var bed = beds.get(sluice)
	if bed != null and bed.afloat != null:
		_tile_map().move_child(bed.afloat, 0)
	var water = waters.get(sluice)
	if water != null and is_instance_valid(water) and water.get_parent() == _tile_map():
		_tile_map().move_child(water, 0)
	if bed != null:
		_tile_map().move_child(bed, 0)


## The water of `sluice` has left `tiles` - or come back, with none.
func _gone_from(sluice: Sluice, tiles: Array):
	if sluice.dry:
		_uncover(sluice, tiles)
	if beds.has(sluice) and is_instance_valid(beds[sluice]):
		beds[sluice].queue_redraw()


## The ground of `sluice` as its flag has it, at once, and all that reads the ground told.
func lay(sluice: Sluice):
	var tile_map := _tile_map()
	var changed := sluice.lay(tile_map, _map())
	scene._build_blocking()
	scene._gather_climbing()
	for tile in changed:
		scene.map_sight().retile(tile)
		Actors.refresh_tile(tile)
	if scene.depth_view != null and is_instance_valid(scene.depth_view):
		scene.depth_view.build()
	if scene.light_view != null and is_instance_valid(scene.light_view):
		scene.light_view._gather_the_water()
	if scene.elements != null:
		if sluice.dry:
			scene.elements.let_go(pool_of(sluice).keys())
		else:
			scene.elements.look_again()
	scene.relight_map()


## --- Heard, and out of place (4) ---

## The lever that turns `sluice`, if it is somebody's to use on this map.
func _lever_of(sluice: Sluice) -> Interactable:
	for lever in _map().find_children("*", "Interactable", true, false):
		if lever.sets_flag != "" and lever.sets_flag == sluice.turned_by():
			return lever
	return null


## Where somebody could stand beside the water of `sluice`, the nearest its drain: where a guard goes to see what that was.
func beside(sluice: Sluice) -> Vector2:
	var pool := pool_of(sluice)
	var drain := sluice.drain_tile(_tile_map(), _map())
	var best := drain
	var nearest := INF
	for tile in pool:
		for side in MapElements.SIDES:
			var next: Vector2i = tile + side
			var far := Vector2(next).distance_to(Vector2(drain))
			if not pool.has(next) and far < nearest and scene.is_walkable(_world(next)):
				nearest = far
				best = next
	return _world(best)


func _heard(sluice: Sluice, fills: bool):
	var watch = scene.get("stealth")
	if watch == null or not is_instance_valid(watch) or watch.puppet:
		return
	var at := beside(sluice)
	watch.make_noise(at, HEARD_TILES, true)
	var mark = _dry_marks.get(sluice)
	if mark != null and is_instance_valid(mark):
		watch._remove_oddity(mark)
		mark.queue_free()
	_dry_marks.erase(sluice)
	# Only water that should be there: one let out of the place it had flooded is as it was.
	if fills or not sluice.starts_full():
		return
	var gone := Node2D.new()
	gone.name = "PoolGoneDry"
	add_child(gone)
	gone.global_position = at
	_dry_marks[sluice] = gone
	watch._add_oddity(gone, "pool", DRY_SEEN_TILES)


## Guards posted where it has flooded stand on dry ground until it goes down (Guard.keep_off).
func _keep_guards_dry():
	var watch = scene.get("stealth")
	if watch == null or not is_instance_valid(watch) or watch.puppet:
		return
	var flooded := {}
	for sluice in _sluices:
		if not sluice.starts_full() and not sluice.dry_now():
			flooded.merge(pool_of(sluice))
	var wet := func(at: Vector2) -> bool: return flooded.has(watch.tile_of(at))
	var dry := func(at: Vector2) -> Vector2: return _dry_ground_near(watch.tile_of(at), flooded)
	for guard in watch.guards:
		if is_instance_valid(guard) and guard.moves() and not guard.knocked_out:
			guard.keep_off(wet, dry)


## The nearest open ground to `from` that is not `flooded`, as they would walk to it.
func _dry_ground_near(from: Vector2i, flooded: Dictionary) -> Vector2:
	var edge := [from]
	var seen := {from: true}
	while not edge.is_empty():
		var next := []
		for tile in edge:
			if not flooded.has(tile) and scene.is_walkable(_world(tile)):
				return _world(tile)
			for side in MapElements.SIDES:
				var beside_it: Vector2i = tile + side
				if not seen.has(beside_it) and (flooded.has(beside_it) or scene.is_walkable(_world(beside_it))):
					seen[beside_it] = true
					next.append(beside_it)
		edge = next
	return _world(from)


## --- What the water hid (1) ---

## Everything standing on `tiles` of `sluice` put under its water, if it hides what is.
func _cover(sluice: Sluice, tiles: Array):
	if not sluice.hides_what_is_under:
		return
	var tile_map := _tile_map()
	var there := _map().find_children("*", "Interactable", true, false) + _map().find_children("*", "MapLabel", true, false)
	for node in get_tree().get_nodes_in_group(HiddenPlaces.HIDDEN_UNTIL_SEEN):
		if node is Node2D and _map().is_ancestor_of(node) and not there.has(node):
			there.append(node)
	for node in there:
		if under.has(node) or not node is Node2D or not tile_map.local_to_map(tile_map.to_local(node.global_position)) in tiles:
			continue
		under[node] = {"sluice": sluice, "shown": node.visible}
		node.set_meta(Sluice.UNDER, true)
		node.visible = false
	scene._update_prompt()


## The water has left `tiles` of `sluice`: what stood on them is there to see, and to use.
func _uncover(sluice: Sluice, tiles: Array):
	var tile_map := _tile_map()
	var found := 0
	for node in under.keys():
		if not is_instance_valid(node) or under[node].sluice != sluice or not tile_map.local_to_map(tile_map.to_local(node.global_position)) in tiles:
			continue
		var shown: bool = under[node].shown
		under.erase(node)
		node.remove_meta(Sluice.UNDER)
		# A place nobody has seen hides it still (HiddenPlaces, which puts it away again itself).
		node.visible = shown
		if not shown or HiddenPlaces.hides(node):
			continue
		found += 1
		MapFeel.spawn(node.get_parent(), &"ring", node.position, {"strength": 1.4})
		if LightView.shown():
			node.modulate.a = 0.0
			node.create_tween().tween_property(node, "modulate:a", 1.0, UNCOVERS_SECONDS)
	if found > 0:
		MapFeel.sound(&"mark_seen", -6.0)
		scene.log_message("[color=yellow]There was something under the water.[/color]\n")
		scene._update_prompt()


## --- The view goes there (5) ---
##
## The water out of sight of its lever, the view goes to it while it goes down, then to where it comes up again, and comes back. Nobody
## walks meanwhile, the guards no more than the party, so nothing is lost by looking. Any press comes back at once. Over a network both
## machines hold for it, and each one's view goes only if the water is out of its own sight. Somewhere nobody has seen (HiddenPlaces)
## stays unseen. With no view to move (headless), nothing is held.

func looking() -> bool:
	return not _looks.is_empty()


func _look_there(sluice: Sluice, at: Vector2):
	if scene.camera == null or (DisplayServer.get_name() == "headless" and not CameraController.moves_headless):
		return
	var hiding := HiddenPlaces.of(_tile_map())
	if hiding != null and not pool_of(sluice).keys().any(func(tile): return hiding.seen(tile)):
		return
	var goes := not in_view(at)
	if not goes and not Net.with_another():
		return
	var rect := Rect2(_world(pool_of(sluice).keys()[0]), Vector2.ZERO)
	for tile in pool_of(sluice):
		rect = rect.expand(_world(tile))
	rect = rect.grow(Grid.TILE_SIZE)
	var view: Vector2 = scene.get_viewport().get_visible_rect().size
	var zoom: float = scene.camera.zoom.x
	zoom = maxf(minf(zoom, minf(view.x / rect.size.x, view.y / rect.size.y) * FILLS_THE_VIEW), minf(LEAST_ZOOM, zoom))
	if _looks.is_empty():
		scene._camera_aim = [scene.camera.position, scene.camera.zoom.x]
		# The one it comes from is right here: seen to go for a moment first.
		if sluice.is_fed():
			_looks.append({"at": scene.camera.position, "zoom": scene.camera.zoom.x, "left": LOOKS_FIRST_SECONDS, "goes": false})
	_looks.append({"at": rect.get_center(), "zoom": zoom, "left": LOOKS_ON_SECONDS if sluice.is_fed() else LOOKS_SECONDS, "goes": goes})


## Whether `at` is well within what this machine's player sees now.
func in_view(at: Vector2) -> bool:
	var view: Vector2 = scene.get_viewport().get_visible_rect().size / scene.camera.zoom
	return Rect2(scene.camera.get_screen_center_position() - view * 0.5, view).grow_individual(-view.x * IN_VIEW, -view.y * IN_VIEW,
		-view.x * IN_VIEW, -view.y * IN_VIEW).has_point(at)


## One frame of it: whether the view is this one's to move now.
func steers_the_view(delta: float) -> bool:
	if _looks.is_empty():
		return false
	var now: Dictionary = _looks[0]
	if now.goes:
		scene._glide(now.at, now.zoom, delta)
	now.left -= delta
	if now.left <= 0.0:
		_looks.pop_front()
		if _looks.is_empty():
			look_back()
	return true


## Back to whoever leads here.
func look_back():
	_looks.clear()
	scene._gliding_back = scene.CAMERA_BACK_SECONDS
	var group = scene._camera_group()
	if group != null and group.leader != null:
		scene._follow_camera(group.position_of_leader())
