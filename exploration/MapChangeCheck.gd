extends RefCounted

const MapChangeScript := preload("res://exploration/MapChange.gd")
## Whether a map can still be got round in every state its MapChanges can be in (the Evergrove pass, 2026-12-17; PROPOSAL): nothing the
## story changes may leave the party shut away from a way in or out, a goal, or anything the designer marks as having to be reachable.
## The `mapchange` suite runs it on every map with a MapChange (found by reading the scene files as text), and anybody may call it on a
## map that is open: `MapChangeCheck.check(scene)`.
##
## What has to be reachable: every EntryPoint, every StealthGoal, every StealthDoor that leads elsewhere, and every node in the group
## MapChange.MUST_REACH (put a Marker2D in it beside evidence, a lever, a placed fight). Reached means the party could walk to its tile or
## to a tile beside it, from the map's first EntryPoint, through doors (they open) and over raised ground (somebody climbs) but never
## through a wall or a standing BreakableWall. The states tried: as the flags are now, each change the other way round alone, all of
## them come about, and none. A change waiting only on a fight's cue never stands on the map, so it is left as it is. An EntryPoint whose
## own tile is walled over is said apart (`walled_over`): the party arriving there is moved to the nearest open tile, which may not be
## where the designer meant. For a suite or the editor, not for play: what a change breaks stays broken (its flags set), and whoever
## stood where a wall came stays moved.

## Every state tried, and what could not be reached in it: [{state, unreachable: [node names], walled_over: [EntryPoint names]}].
## Leaves every change standing or not as it found it.
static func check(scene: Node) -> Array:
	var map: Node = scene.get_node_or_null(ExplorationScene.MAP_NODE)
	if map == null or scene._tile_map == null:
		return []
	var changes: Array = MapChangeScript.changes_under(map).filter(func(change): return change.has_conditions())
	var was := {}
	for change in changes:
		was[change] = change.applied
		change.set_process(false)
	var states := [["as the flags are", {}]]
	for change in changes:
		states.append(["%s the other way round" % change.name, {change: not was[change]}])
	if changes.size() > 1:
		var all_on := {}
		var all_off := {}
		for change in changes:
			all_on[change] = true
			all_off[change] = false
		states.append(["every change come about", all_on])
		states.append(["no change come about", all_off])
	var results := []
	for state in states:
		for change in changes:
			var wanted: bool = state[1].get(change, was[change])
			if change.applied != wanted:
				change.come_about(scene, wanted)
		results.append({"state": state[0], "unreachable": unreachable(scene), "walled_over": walled_over(scene)})
	for change in changes:
		if change.applied != was[change]:
			change.come_about(scene, was[change])
		change.set_process(true)
	return results


## The names of what has to be reachable and is not, on the map as it is now.
static func unreachable(scene: Node) -> Array:
	var map: Node = scene.get_node_or_null(ExplorationScene.MAP_NODE)
	var tile_map: TileMap = scene._tile_map
	if map == null or tile_map == null:
		return []
	var entries: Array = map.find_children("*", "EntryPoint", true, false)
	if entries.is_empty():
		return []
	var start := tile_map.local_to_map(tile_map.to_local(entries[0].global_position))
	var reached := _walk_from(scene, tile_map, start)
	var missing := []
	for target in _targets(map, entries):
		var at := tile_map.local_to_map(tile_map.to_local(target.global_position))
		var found := false
		for dx in [-1, 0, 1]:
			for dy in [-1, 0, 1]:
				if reached.has(at + Vector2i(dx, dy)):
					found = true
		if not found:
			missing.append(String(target.name))
	return missing


## The names of the EntryPoints whose own tile nobody may stand on, on the map as it is now.
static func walled_over(scene: Node) -> Array:
	var map: Node = scene.get_node_or_null(ExplorationScene.MAP_NODE)
	var tile_map: TileMap = scene._tile_map
	if map == null or tile_map == null:
		return []
	var walled := []
	for entry in map.find_children("*", "EntryPoint", true, false):
		if not scene.is_walkable(tile_map.to_local(entry.global_position)):
			walled.append(String(entry.name))
	return walled


## What has to be reachable on `map`.
static func _targets(map: Node, entries: Array) -> Array:
	var targets := entries.duplicate()
	targets.append_array(map.find_children("*", "StealthGoal", true, false))
	for door in map.find_children("*", "StealthDoor", true, false):
		if door.leads_elsewhere or door.leads_to_map != "":
			targets.append(door)
	if map.is_inside_tree():
		for node in map.get_tree().get_nodes_in_group(MapChangeScript.MUST_REACH):
			if node is Node2D and map.is_ancestor_of(node):
				targets.append(node)
	return targets


## Every tile walked to from `start`, side by side, over ground the party may stand on and through doors.
static func _walk_from(scene: Node, tile_map: TileMap, start: Vector2i) -> Dictionary:
	var region := tile_map.get_used_rect()
	var doors := {}
	for thing in scene._stands_on:
		if thing is StealthDoor and is_instance_valid(thing) and thing.is_inside_tree():
			doors[scene._stands_on[thing]] = true
	var open := func(tile: Vector2i) -> bool:
		if not region.has_point(tile):
			return false
		if doors.has(tile):
			return true
		var middle: Vector2 = tile_map.map_to_local(tile)
		return scene.is_walkable(middle) or (scene.climbable(tile) and not scene._shut.has(tile))
	var reached := {start: true}
	var queue := [start]
	while not queue.is_empty():
		var tile: Vector2i = queue.pop_back()
		for step in [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:
			var next: Vector2i = tile + step
			if reached.has(next) or not open.call(next):
				continue
			reached[next] = true
			queue.append(next)
	return reached
