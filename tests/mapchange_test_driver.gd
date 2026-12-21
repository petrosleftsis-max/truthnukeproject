extends Node
## The story changing a place (MapChange; the Evergrove pass, 2026-12-17, PROPOSAL). A change waits on a flag (or a clue, a fight, a
## quest) and paints its TileMaps over the map's own, brings what is under it, takes away and breaks what it names. Checked here:
## a map made with the flag and without it; the change coming about while the map is played, with whoever stood where a wall comes moved
## off it, and undone; seen happening, the view held on it until it has spread; a guard brought and a guard taken away on a watched map;
## the same ground in a fight, from the start and at a cue, somebody standing there carried off; a grate placed as a SmallGap kept
## when the ground is read again; and MapChangeCheck, on a change that walls a goal in, and on every map of the project with a change.

var LOG_PATH := HarnessLog.path_for("mapchange")
var _log: FileAccess
var _fail = 0

const TOWN := "res://maps/TownDemo.tscn"
const CHANGED_TOWN := "user://mapchange_town.tscn"
const STAGE := "res://maps/stealth_stages/stealth_1.tscn"
const CHANGED_STAGE := "user://mapchange_stage.tscn"
const FAMILIAR_STAGE := "res://maps/stealth_stages/stealth_8.tscn"
const ENCOUNTER := "res://data/encounters/encounter_02_sappers.tres"
const CHANGED_TERRAIN := "user://mapchange_terrain.tscn"
const MapChangeCheck := preload("res://exploration/MapChangeCheck.gd")

## The town's tiles the change works on: where the party arrives (walled over), a wall opened, and a wall's own tile.
var arrive_tile := Vector2i.ZERO
var opened_tile := Vector2i.ZERO
var door_west_tile := Vector2i.ZERO
var wall_cell := {}
var floor_cell := {}


func log_line(t): _log.store_line(t); _log.flush()

func ok(condition: bool, label: String, detail: String = ""):
	if condition:
		log_line("  PASS  %s %s" % [label, detail])
	else:
		_fail += 1
		log_line("  FAIL  %s %s" % [label, detail])


func _ready():
	_log = FileAccess.open(LOG_PATH, FileAccess.WRITE)
	get_tree().create_timer(300.0, true, false, true).timeout.connect(func():
		log_line("DID NOT FINISH"); get_tree().quit(2))
	await get_tree().process_frame
	await run_test()
	log_line("FAILURES: %d" % _fail)
	get_tree().quit(0 if _fail == 0 else 1)


func settle(frames: int = 3):
	for i in frames:
		await get_tree().process_frame


func wait(seconds: float):
	await get_tree().create_timer(seconds).timeout


func run_test():
	log_line("======== a map made with the change and without ========")
	changed_town()
	await made_with_and_without()
	log_line("")
	log_line("======== coming about while the map is played, and undone ========")
	await live_on_the_map()
	log_line("")
	log_line("======== seen happening ========")
	await seen_happening()
	log_line("")
	log_line("======== guards brought and taken away ========")
	await guards_come_and_go()
	log_line("")
	log_line("======== in a fight ========")
	await in_a_fight()
	log_line("")
	log_line("======== grates kept when the ground is read again ========")
	await grates_kept()
	log_line("")
	log_line("======== the reachability check ========")
	await reachability()
	log_line("")


## The first cell of `tile_map` whose Blocks `test` likes: {source, atlas, alt, at}.
func cell_where(tile_map: TileMap, test: Callable) -> Dictionary:
	for tile in tile_map.get_used_cells(0):
		var data := tile_map.get_cell_tile_data(0, tile)
		if data != null and test.call(data.get_custom_data("Blocks")) and data.get_custom_data("Water") == 0:
			return {"source": tile_map.get_cell_source_id(0, tile), "atlas": tile_map.get_cell_atlas_coords(0, tile),
				"alt": tile_map.get_cell_alternative_tile(0, tile), "at": tile}
	return {}


func is_wall(blocks) -> bool:
	return 0 in blocks and 1 in blocks


func is_floor(blocks) -> bool:
	return blocks.is_empty()


## A change of the town's, owned by it so it is packed: a wall over where the party arrives, a wall opened beside the way in, a thing
## to be found, the west door taken away and the cracked wall brought down - by "roots_spread", until "roots_gone".
func changed_town():
	var town: Node = load(TOWN).instantiate()
	var tile_map: TileMap = town.get_node("TileMap")
	wall_cell = cell_where(tile_map, is_wall)
	floor_cell = cell_where(tile_map, is_floor)
	arrive_tile = tile_map.local_to_map(town.get_node("EntryPoint").position)
	door_west_tile = tile_map.local_to_map(town.get_node("DoorWest").position)
	# The nearest wall to the way in, to open.
	var best := 1 << 30
	for tile in tile_map.get_used_cells(0):
		var data := tile_map.get_cell_tile_data(0, tile)
		if data == null or not is_wall(data.get_custom_data("Blocks")):
			continue
		var gap := absi(tile.x - arrive_tile.x) + absi(tile.y - arrive_tile.y)
		if gap < best:
			best = gap
			opened_tile = tile
	var change := MapChange.new()
	change.name = "RootsSpread"
	change.by_flag = "roots_spread"
	change.until_flag = "roots_gone"
	change.said = "Roots break through the street."
	var away: Array[NodePath] = [NodePath("../DoorWest")]
	change.takes_away = away
	var broken: Array[NodePath] = [NodePath("../CrackedWall")]
	change.breaks = broken
	town.add_child(change)
	change.owner = town
	var layout := TileMap.new()
	layout.name = "Roots"
	layout.tile_set = tile_map.tile_set
	layout.set_cell(0, arrive_tile, wall_cell.source, wall_cell.atlas, wall_cell.alt)
	layout.set_cell(0, opened_tile, floor_cell.source, floor_cell.atlas, floor_cell.alt)
	change.add_child(layout)
	layout.owner = town
	var evidence := Interactable.new()
	evidence.name = "RootEvidence"
	evidence.position = tile_map.map_to_local(arrive_tile + Vector2i(2, 0))
	change.add_child(evidence)
	evidence.owner = town
	var packed := PackedScene.new()
	packed.pack(town)
	ResourceSaver.save(packed, CHANGED_TOWN)
	town.free()


func open_map(path: String, flags) -> ExplorationScene:
	Campaign.reset()
	for flag in flags:
		Campaign.set_flag(flag, flags[flag] if flags is Dictionary else true)
	Campaign.current_map = path
	Campaign.target_entry = ""
	var scene: ExplorationScene = load("res://scenes/exploration.tscn").instantiate()
	get_tree().root.add_child(scene)
	await settle(8)
	scene.end_blocking_interaction()
	return scene


func there(scene: Node, name: String) -> bool:
	return not scene.find_children(name, "", true, false).is_empty()


func walkable(scene: ExplorationScene, tile: Vector2i) -> bool:
	return scene.is_walkable(scene._tile_map.map_to_local(tile))


func painted(scene: ExplorationScene, tile: Vector2i, cell: Dictionary) -> bool:
	return scene._tile_map.get_cell_atlas_coords(0, tile) == cell.atlas and scene._tile_map.get_cell_source_id(0, tile) == cell.source


func leader_tile(scene: ExplorationScene) -> Vector2i:
	return scene._tile_of(scene.party.to_global(scene.party_position()))


func wall_of(scene: ExplorationScene) -> BreakableWall:
	var found := scene.find_children("CrackedWall", "BreakableWall", true, false)
	return found[0] if not found.is_empty() else null


func made_with_and_without():
	var scene := await open_map(CHANGED_TOWN, [])
	ok(walkable(scene, arrive_tile) and not walkable(scene, opened_tile), "no flag: the street as it was",
		"%s open, %s a wall" % [arrive_tile, opened_tile])
	ok(not there(scene, "RootEvidence") and there(scene, "DoorWest"), "  what comes with it is not there, what it takes away is")
	ok(scene._interactables.all(func(thing): return String(thing.name) != "RootEvidence"), "  and offers nothing")
	var wall := wall_of(scene)
	ok(wall != null and not wall.broken, "  the cracked wall stands")
	scene.queue_free()
	await settle(3)

	scene = await open_map(CHANGED_TOWN, ["roots_spread"])
	ok(not walkable(scene, arrive_tile) and painted(scene, arrive_tile, wall_cell), "the flag set: a wall where the party would have arrived")
	ok(walkable(scene, opened_tile), "  and the wall beside the way in is open ground")
	ok(walkable(scene, leader_tile(scene)), "  the party is not inside the wall", "%s" % leader_tile(scene))
	ok(there(scene, "RootEvidence") and scene._interactables.any(func(thing): return String(thing.name) == "RootEvidence"),
		"  what came with it is there, and offered")
	ok(not there(scene, "DoorWest"), "  the west door is gone")
	wall = wall_of(scene)
	ok(wall != null and wall.broken and Campaign.flag(wall.flag_for(CHANGED_TOWN)), "  the cracked wall is down, kept in its own flag")
	ok(Actors._grid != null and Actors._grid.is_point_solid(arrive_tile) and not Actors._grid.is_point_solid(opened_tile),
		"  and routes go round the new wall and through the opening")
	scene.queue_free()
	await settle(3)


func live_on_the_map():
	var scene := await open_map(CHANGED_TOWN, [])
	var change: MapChange = scene.find_children("RootsSpread", "MapChange", true, false)[0]
	var start := leader_tile(scene)
	ok(start == arrive_tile, "the party arrived where the wall is to come", "%s" % start)
	var reads := scene.ground_reads
	var door_shut: bool = scene._shut.has(door_west_tile)
	log_line("  (the west door's tile %s shut before: %s)" % [door_west_tile, door_shut])
	Campaign.set_flag("roots_spread")
	await wait(0.6)
	ok(change.applied and change.came_about == 1, "the flag set while the map is played: it comes about", "%d" % change.came_about)
	ok(painted(scene, arrive_tile, wall_cell) and not walkable(scene, arrive_tile) and walkable(scene, opened_tile),
		"  the tiles changed, and walking reads them")
	ok(scene.ground_reads > reads, "  the map read its ground again")
	var now := leader_tile(scene)
	ok(now != arrive_tile and walkable(scene, now) and scene.moved_off_closed >= 1, "  whoever stood where the wall came is moved off it",
		"%s -> %s" % [arrive_tile, now])
	var moved := Vector2(now).distance_to(Vector2(arrive_tile))
	ok(moved <= 2.0, "  to somewhere near", "%.1f tiles" % moved)
	ok(there(scene, "RootEvidence") and scene._interactables.any(func(thing): return String(thing.name) == "RootEvidence"),
		"  what came with it is there and offered")
	ok(not there(scene, "DoorWest"), "  the west door is gone")
	ok(not scene._shut.has(door_west_tile), "  and its tile shuts nothing now")
	var wall := wall_of(scene)
	ok(wall != null and wall.broken, "  the cracked wall came down")
	ok(Actors._grid.is_point_solid(arrive_tile) and not Actors._grid.is_point_solid(opened_tile), "  routes read it too")
	ok(scene.map_sight().stops_sight(arrive_tile) and not scene.map_sight().stops_sight(opened_tile), "  and sight")

	Campaign.set_flag("roots_gone")
	await wait(0.6)
	ok(not change.applied and change.undone == 1, "its until-flag set: undone")
	ok(walkable(scene, arrive_tile) and not walkable(scene, opened_tile), "  the street as it was")
	ok(there(scene, "DoorWest") and not there(scene, "RootEvidence"), "  the door back, the evidence gone with it")
	ok(scene._interactables.all(func(thing): return is_instance_valid(thing) and String(thing.name) != "RootEvidence"),
		"  and no longer offered")
	ok(wall.broken, "  what was broken stays broken")
	scene.queue_free()
	await settle(3)


func seen_happening():
	MapChange.plays_headless = true
	CameraController.moves_headless = true
	var scene := await open_map(CHANGED_TOWN, [])
	var change: MapChange = scene.find_children("RootsSpread", "MapChange", true, false)[0]
	change.seconds = 1.0
	Campaign.set_flag("roots_spread")
	await wait(0.35)
	ok(change._playing and scene.is_holding() and scene.shots.showing(), "seen: it spreads while the view is on it, everybody held")
	await wait(2.6)
	ok(not change._playing and painted(scene, arrive_tile, wall_cell) and walkable(scene, opened_tile), "  then every tile has changed")
	ok(not scene.shots.showing() and not scene.is_holding(), "  and the view goes back, nobody held")
	scene.queue_free()
	await settle()
	scene = await open_map(CHANGED_TOWN, [])
	change = scene.find_children("RootsSpread", "MapChange", true, false)[0]
	change.seconds = 2.0
	Campaign.set_flag("roots_spread")
	await wait(0.3)
	ok(change._playing, "leave halfway through a change")
	var flags := Campaign.flags.duplicate(true)
	scene.queue_free()
	await settle()
	scene = await open_map(CHANGED_TOWN, flags)
	ok(painted(scene, arrive_tile, wall_cell) and walkable(scene, opened_tile) and not scene.is_holding() and not scene.shots.showing(), "flag on arrival finishes the change without replaying the camera")
	MapChange.plays_headless = false
	CameraController.moves_headless = false
	scene.queue_free()
	await settle(3)


## Stage 1 with a change bringing a new guard and taking the hall's patrol away, by "reinforced".
func changed_stage():
	var stage: Node = load(STAGE).instantiate()
	var change := MapChange.new()
	change.name = "Reinforced"
	change.by_flag = "reinforced"
	var away: Array[NodePath] = [NodePath("../HallPatrol")]
	change.takes_away = away
	stage.add_child(change)
	change.owner = stage
	var guard: Node = stage.get_node("Sentry").duplicate()
	guard.name = "Reinforcement"
	change.add_child(guard)
	guard.owner = stage
	for child in guard.get_children():
		child.owner = stage
	var packed := PackedScene.new()
	packed.pack(stage)
	ResourceSaver.save(packed, CHANGED_STAGE)
	stage.free()


func guards_come_and_go():
	changed_stage()
	var scene := await open_map(CHANGED_STAGE, [])
	var watch: StealthWatch = scene.stealth
	ok(watch != null, "the stage is watched")
	if watch == null:
		scene.queue_free()
		return
	var names := guard_names(watch)
	ok(not names.has("Reinforcement") and names.has("HallPatrol"), "no flag: the hall patrol watches, nobody else came", "%s" % [names])
	Campaign.set_flag("reinforced")
	await wait(0.6)
	names = guard_names(watch)
	ok(names.has("Reinforcement") and not names.has("HallPatrol"), "the flag set: the new guard watches, the patrol is gone", "%s" % [names])
	var newcomer: Guard = scene.find_children("Reinforcement", "Guard", true, false)[0]
	ok(newcomer.active and watch.suspicion.has(newcomer), "  started, and his suspicion kept")
	scene.queue_free()
	await settle(3)
	# Come back to the map with the flag: the same.
	scene = await open_map(CHANGED_STAGE, ["reinforced"])
	names = guard_names(scene.stealth)
	ok(names.has("Reinforcement") and not names.has("HallPatrol"), "made with the flag: the same", "%s" % [names])
	scene.queue_free()
	await settle(3)


func guard_names(watch: StealthWatch) -> Array:
	return watch.guards.filter(func(guard): return is_instance_valid(guard)).map(func(guard): return String(guard.name))


## The sappers' own ground with two changes: "roots_spread" walls over a tile beside the first enemy, and the cue "phase:Test" walls
## over the tile the first enemy stands on. An OnlyWithFlag takes a marker away without "marked".
func changed_terrain(encounter: EncounterDefinition) -> Dictionary:
	var terrain: Node = encounter.terrain_scene.instantiate()
	var tile_map: TileMap = terrain.get_node("TileMap")
	var wall := cell_where(tile_map, is_wall)
	var enemy_tile := Vector2i.ZERO
	for spawn in encounter.spawns:
		if spawn.side == 1:
			enemy_tile = spawn.position
			break
	var beside := enemy_tile
	for step in [Vector2i(0, -2), Vector2i(0, 2), Vector2i(-2, 0), Vector2i(2, 0), Vector2i(0, -3), Vector2i(3, 0)]:
		var data := tile_map.get_cell_tile_data(0, enemy_tile + step)
		if data != null and is_floor(data.get_custom_data("Blocks")):
			beside = enemy_tile + step
			break
	var at_start := MapChange.new()
	at_start.name = "AtStart"
	at_start.by_flag = "roots_spread"
	terrain.add_child(at_start)
	at_start.owner = terrain
	var start_layout := TileMap.new()
	start_layout.name = "Walls"
	start_layout.tile_set = tile_map.tile_set
	start_layout.set_cell(0, beside, wall.source, wall.atlas, wall.alt)
	at_start.add_child(start_layout)
	start_layout.owner = terrain
	var at_cue := MapChange.new()
	at_cue.name = "AtCue"
	at_cue.by_cue = "phase:Test"
	terrain.add_child(at_cue)
	at_cue.owner = terrain
	var cue_layout := TileMap.new()
	cue_layout.name = "Walls"
	cue_layout.tile_set = tile_map.tile_set
	cue_layout.set_cell(0, enemy_tile, wall.source, wall.atlas, wall.alt)
	at_cue.add_child(cue_layout)
	cue_layout.owner = terrain
	var marker := Node2D.new()
	marker.name = "FlaggedMarker"
	terrain.add_child(marker)
	marker.owner = terrain
	var gate := OnlyWithFlag.new()
	gate.name = "OnlyWithFlag"
	gate.flag = "marked"
	marker.add_child(gate)
	gate.owner = terrain
	var packed := PackedScene.new()
	packed.pack(terrain)
	ResourceSaver.save(packed, CHANGED_TERRAIN)
	terrain.free()
	return {"beside": beside, "enemy": enemy_tile}


func open_fight(flags: Array) -> Node:
	Campaign.reset()
	for flag in flags:
		Campaign.set_flag(flag)
	var original: EncounterDefinition = load(ENCOUNTER)
	var copy: EncounterDefinition = original.duplicate()
	copy.terrain_scene = load(CHANGED_TERRAIN)
	Campaign.current_encounter = copy
	var game = load("res://scenes/game.tscn").instantiate()
	get_tree().root.add_child(game)
	await settle(4)
	var combat: Combat = game.get_node("VisualCombat")
	combat.finish_deployment()
	await settle(2)
	return game


func in_a_fight():
	var tiles := changed_terrain(load(ENCOUNTER))
	var game := await open_fight([])
	var combat: Combat = game.get_node("VisualCombat")
	ok(not combat.controller.is_tile_blocking(tiles.beside, 0), "no flag: the fight's ground as it was", "%s" % tiles.beside)
	ok(game.find_children("FlaggedMarker", "", true, false).is_empty(), "  and an OnlyWithFlag on the terrain takes its node away in a fight too")
	game.queue_free()
	await settle(3)

	game = await open_fight(["roots_spread", "marked"])
	combat = game.get_node("VisualCombat")
	ok(combat.controller.is_tile_blocking(tiles.beside, 0), "the flag set before the fight: its ground has the change from the start")
	ok(not game.find_children("FlaggedMarker", "", true, false).is_empty(), "  the marker with its flag is there")
	var standing := {}
	for comb in combat.combatants:
		if comb.get("alive", false) and comb.get("position", Vector2i.ZERO) == tiles.enemy and not comb.has("object"):
			standing = comb
	ok(not standing.is_empty(), "somebody stands where the cue's wall will come", "%s" % tiles.enemy)
	var change: MapChange = game.find_children("AtCue", "MapChange", true, false)[0]
	ok(not change.applied, "  the cue's change waits")
	combat.cue("phase:Test")
	ok(not change.applied and not combat.controller.is_tile_blocking(tiles.enemy, 0), "  raised in the middle of something, it waits for the move to end")
	await combat._lunge_if_due()
	ok(change.applied and combat.controller.is_tile_blocking(tiles.enemy, 0), "  then it comes about, and the fight's walking reads it")
	if not standing.is_empty():
		ok(standing.position != tiles.enemy and combat.room_for(standing, standing.position), "  whoever stood there is carried off to room near it",
			"%s -> %s" % [tiles.enemy, standing.position])
	game.queue_free()
	await settle(3)


func grates_kept():
	var scene := await open_map(FAMILIAR_STAGE, [])
	var gaps: Array = scene._placed_gaps.keys()
	ok(not gaps.is_empty(), "the familiar's stage has grates placed as SmallGaps", "%d" % gaps.size())
	scene._build_blocking()
	ok(gaps.all(func(tile): return scene.is_small_gap(tile)), "  still gaps once the ground is read again (a barrel smashed, a sluice turned)")
	scene.queue_free()
	await settle(3)


func reachability():
	# The town's change walls the way in over: in the state where it stands, the party starts beside it, so the check must still pass.
	var scene := await open_map(CHANGED_TOWN, [])
	var results: Array = MapChangeCheck.check(scene)
	ok(results.size() == 2, "the check tries the map as it is and the change the other way round", "%d states" % results.size())
	ok(results.all(func(result): return result.unreachable.is_empty()), "  and nothing that must be reached is shut away in either",
		"%s" % [results])
	ok(results.size() == 2 and results[0].walled_over.is_empty() and results[1].walled_over == ["EntryPoint"],
		"  but with the change, the way in is walled over: said", "%s" % [results])
	var change: MapChange = scene.find_children("RootsSpread", "MapChange", true, false)[0]
	ok(not change.applied and change.is_processing(), "  and it leaves the change as it found it")
	# A must-reach marker on open ground that a second change rings with walls: the check finds it shut away, in that state only.
	var spot := open_spot(scene)
	ok(spot != Vector2i(-999, -999), "an open spot away from the way in, open all round", "%s" % spot)
	var ring := MapChange.new()
	ring.name = "Ring"
	ring.by_flag = "ring_closes"
	var layout := TileMap.new()
	layout.name = "Walls"
	layout.tile_set = scene._tile_map.tile_set
	for dx in [-1, 0, 1]:
		for dy in [-1, 0, 1]:
			if dx != 0 or dy != 0:
				layout.set_cell(0, spot + Vector2i(dx, dy), wall_cell.source, wall_cell.atlas, wall_cell.alt)
	ring.add_child(layout)
	var map: Node = scene.get_node(ExplorationScene.MAP_NODE)
	map.add_child(ring)
	var marker := Marker2D.new()
	marker.name = "MustReachHere"
	marker.add_to_group(MapChange.MUST_REACH)
	map.add_child(marker)
	marker.global_position = scene._tile_map.to_global(scene._tile_map.map_to_local(spot))
	await settle(2)
	ok(ring.laid and not ring.applied and walkable(scene, spot + Vector2i.RIGHT), "a change put on a map already made reads itself, standing or not")
	results = MapChangeCheck.check(scene)
	var flagged: Array = results.filter(func(result): return result.unreachable.has("MustReachHere"))
	ok(flagged.size() == 2 and flagged.all(func(result): return String(result.state).begins_with("Ring") or result.state == "every change come about"),
		"the check names the marker shut away, in each state where the ring stands (alone, and with every change)", "%s" % [results])
	ok(results.size() == 5, "  two changes: as they are, each the other way round, all, none", "%d states" % results.size())
	ok(not ring.applied and walkable(scene, spot + Vector2i.RIGHT), "  and leaves the ring as it found it")
	scene.queue_free()
	await settle(3)
	# Every map of the project with a change: nothing that must be reached shut away, in any state.
	for path in maps_with_changes():
		var map_scene := await open_map(path, [])
		for result in MapChangeCheck.check(map_scene):
			ok(result.unreachable.is_empty(), "%s, %s: everything that must be reached can be" % [path.get_file(), result.state],
				"%s" % [result.unreachable])
			if not result.walled_over.is_empty():
				log_line("  NOTE  %s, %s: walled over, the party arrives beside it: %s" % [path.get_file(), result.state, result.walled_over])
		map_scene.queue_free()
		await settle(3)


## An open tile with open ground all round it, two rings deep, at least four tiles from where the party arrives.
func open_spot(scene: ExplorationScene) -> Vector2i:
	for tile in scene._tile_map.get_used_cells(0):
		if absi(tile.x - arrive_tile.x) + absi(tile.y - arrive_tile.y) < 4:
			continue
		var all_open := true
		for dx in range(-2, 3):
			for dy in range(-2, 3):
				if not walkable(scene, tile + Vector2i(dx, dy)):
					all_open = false
		if all_open:
			return tile
	return Vector2i(-999, -999)


## The project's maps with a MapChange in them (read as text, so no map is opened for nothing).
func maps_with_changes() -> Array:
	var found := []
	var folders := ["res://maps"]
	while not folders.is_empty():
		var folder: String = folders.pop_back()
		for sub in DirAccess.get_directories_at(folder):
			folders.append(folder.path_join(sub))
		for file in DirAccess.get_files_at(folder):
			if not file.ends_with(".tscn"):
				continue
			var path := folder.path_join(file)
			if FileAccess.get_file_as_string(path).contains("res://exploration/MapChange.gd") and _is_a_map(path):
				found.append(path)
	log_line("  maps with a change: %s" % [found])
	return found


## Whether `path` is walked as a map (it has an EntryPoint), not only a fight's terrain.
func _is_a_map(path: String) -> bool:
	return FileAccess.get_file_as_string(path).contains("res://exploration/EntryPoint.gd")
