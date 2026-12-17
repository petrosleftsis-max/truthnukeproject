extends Node
## Who lives in a place and what they do (Inhabitant, Routine, RoutineStep; the Evergrove pass, 2026-12-17, PROPOSAL). Checked here:
## a routine walked step by step, round and round - poses, lines, flags, what is overheard near enough and not from afar; a door used;
## a meeting, and a step that waits for a flag; the story choosing the routine (By Flag, Until Flag, the hours); what the interact key
## does by disposition and the flags that turn it; noticing the party - watching, fleeing, coming for them and calling others, giving up
## once out of sight; a performance played out (begun by a call and by a flag, holding the party and the bystanders, played once,
## ended when its performers are taken away); a guard keeping a routine as his beat, drawn off it and back; and the ground changing
## under somebody walking one.

var LOG_PATH := HarnessLog.path_for("routines")
var _log: FileAccess
var _fail = 0

const TOWN := "res://maps/TownDemo.tscn"
const STAGE := "res://maps/stealth_stages/stealth_1.tscn"
const ENCOUNTER := "res://data/encounters/encounter_02_sappers.tres"
const TALK := "res://dialogue/oddities.dialogue"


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
	Inhabitant.leaves_for_battle = false
	await run_test()
	log_line("FAILURES: %d" % _fail)
	get_tree().quit(0 if _fail == 0 else 1)


func settle(frames: int = 3):
	for i in frames:
		await get_tree().process_frame


func wait(seconds: float):
	await get_tree().create_timer(seconds).timeout


## Waits until `test` is true, `most` seconds at the most; whether it came true.
func until(test: Callable, most: float) -> bool:
	var left := most
	while left > 0.0:
		if test.call():
			return true
		await get_tree().process_frame
		left -= get_process_delta_time()
	return test.call()


func run_test():
	log_line("======== a routine, step by step ========")
	await walks_its_routine()
	log_line("")
	log_line("======== walked about by a conversation ========")
	await walked_by_a_conversation()
	log_line("")
	log_line("======== using a door ========")
	await uses_a_door()
	log_line("")
	log_line("======== meeting, and waiting for a flag ========")
	await meets_and_waits()
	log_line("")
	log_line("======== the story choosing the routine ========")
	await the_story_chooses()
	log_line("")
	log_line("======== what the interact key does ========")
	await dispositions()
	log_line("")
	log_line("======== noticing the party ========")
	await noticing()
	log_line("")
	log_line("======== a performance ========")
	await a_performance()
	log_line("")
	log_line("======== a guard's routine ========")
	await a_guards_routine()
	log_line("")
	log_line("======== the ground changing under a walk ========")
	await ground_changes()
	log_line("")


func open_map(path: String, flags: Array = []) -> ExplorationScene:
	Campaign.reset()
	for flag in flags:
		Campaign.set_flag(flag)
	Campaign.current_map = path
	Campaign.target_entry = ""
	var scene: ExplorationScene = load("res://scenes/exploration.tscn").instantiate()
	get_tree().root.add_child(scene)
	await settle(8)
	scene.end_blocking_interaction()
	return scene


func close(scene: Node):
	scene.queue_free()
	await settle(3)


func at(scene: ExplorationScene, tile: Vector2i) -> Vector2:
	return scene._tile_map.to_global(scene._tile_map.map_to_local(tile))


func tile_of(scene: ExplorationScene, point: Vector2) -> Vector2i:
	return scene._tile_map.local_to_map(scene._tile_map.to_local(point))


func walkable(scene: ExplorationScene, tile: Vector2i) -> bool:
	return scene.is_walkable(at(scene, tile))


func leader_tile(scene: ExplorationScene) -> Vector2i:
	return tile_of(scene, scene.party_position())


## The open tiles the party can walk to, nearest first (four ways), `most` of them.
func open_tiles(scene: ExplorationScene, most: int = 600) -> Array:
	var start := leader_tile(scene)
	var found: Array = [start]
	var seen := {start: 0}
	var i := 0
	while i < found.size() and found.size() < most:
		var tile: Vector2i = found[i]
		i += 1
		for way in [Vector2i.RIGHT, Vector2i.LEFT, Vector2i.DOWN, Vector2i.UP]:
			var next: Vector2i = tile + way
			if seen.has(next) or not walkable(scene, next):
				continue
			seen[next] = seen[tile] + 1
			found.append(next)
	return found


## The first open tile `steps` walks or more from the party, with a clear line to where they stand if `in_sight`.
func tile_away(scene: ExplorationScene, steps: int, in_sight: bool = false, not_these: Array = []) -> Vector2i:
	var start := leader_tile(scene)
	for tile in open_tiles(scene):
		if not_these.has(tile):
			continue
		var gap: int = absi(tile.x - start.x) + absi(tile.y - start.y)
		if gap < steps:
			continue
		if in_sight and not clear_line(scene, at(scene, tile), scene.party_position()):
			continue
		return tile
	return start


func clear_line(scene: ExplorationScene, from: Vector2, to: Vector2) -> bool:
	var walls: Dictionary = scene._blocking_fliers
	var steps := int(ceil(from.distance_to(to) / Grid.tiles(0.25)))
	for i in range(1, steps):
		if walls.has(tile_of(scene, from.lerp(to, float(i) / float(steps)))):
			return false
	return true


func a_step(name: String, tile: Vector2i, settings: Dictionary = {}) -> RoutineStep:
	var step := RoutineStep.new()
	step.name = name
	step.set_meta("tile", tile)
	step.seconds = 0.2
	for key in settings:
		step.set(key, settings[key])
	return step


func a_routine(name: String, steps: Array, settings: Dictionary = {}) -> Routine:
	var routine := Routine.new()
	routine.name = name
	for key in settings:
		routine.set(key, settings[key])
	for step in steps:
		routine.add_child(step)
	return routine


## Somebody placed on `tile` of the map with `routines` under them, walking quickly.
func an_inhabitant(scene: ExplorationScene, name: String, tile: Vector2i, routines: Array, settings: Dictionary = {}) -> Inhabitant:
	var who := Inhabitant.new()
	who.name = name
	who.walk_speed = 8.0
	who.run_speed = 10.0
	who.notices_tiles = 0.0
	for key in settings:
		who.set(key, settings[key])
	var base := at(scene, tile)
	var map: Node2D = scene.get_node("Map")
	who.position = map.to_local(base)
	for routine in routines:
		who.add_child(routine)
		for step in routine.get_children():
			step.position = at(scene, step.get_meta("tile")) - base
	map.add_child(who)
	return who


func walks_its_routine():
	var scene := await open_map(TOWN)
	var start := leader_tile(scene)
	var near := tile_away(scene, 2)
	var mid := tile_away(scene, 4, false, [near])
	var far := tile_away(scene, 10, false, [near, mid])
	log_line("  (the party at %s; steps at %s, %s and %s)" % [start, near, mid, far])
	var steps := [
		a_step("Pray", mid, {"pose": &"pray", "says": "Morning.", "sets_flag": "prayed"}),
		a_step("Whisper", near, {"says": "Psst.", "heard_flag": "overheard_near", "heard_within_tiles": 4.0}),
		a_step("Mutter", far, {"says": "Hm.", "heard_flag": "overheard_far", "heard_within_tiles": 2.0}),
	]
	var sweeper := an_inhabitant(scene, "Sweeper", far, [a_routine("Rounds", steps)])
	ok(await until(func(): return sweeper.current_routine != null and sweeper.current_routine.arrived_at.size() >= 1, 5.0),
		"somebody with a routine sets out on it")
	ok(await until(func(): return sweeper.current_routine.arrived_at.size() >= 4, 12.0), "  and walks it step by step, round again",
		"%s" % [sweeper.current_routine.arrived_at])
	var arrived: Array = sweeper.current_routine.arrived_at
	ok(arrived.slice(0, 4) == ["Pray", "Whisper", "Mutter", "Pray"], "  in order, from the last back to the first", "%s" % [arrived])
	ok(Campaign.flag("prayed"), "  a step's flag is set as they arrive")
	ok(sweeper.said_lines.has("Morning.") and sweeper.said_lines.has("Psst."), "  its lines are said", "%s" % [sweeper.said_lines])
	ok(Campaign.flag("overheard_near"), "  a line said near the party is overheard")
	ok(not Campaign.flag("overheard_far"), "  one said far from them is not")
	ok(sweeper._figure == null and sweeper.z_index >= ExplorationParty.PARTY_Z_BOTTOM, "  with no art, a placeholder drawn among the figures",
		"z %d" % sweeper.z_index)
	ok(sweeper.current_routine.points().size() == 3, "  its beat is where its steps stand")
	await close(scene)


func walked_by_a_conversation():
	var scene := await open_map(TOWN)
	var a := tile_away(scene, 2)
	var b := tile_away(scene, 6, false, [a])
	var aside := tile_away(scene, 4, false, [a, b])
	var strider := an_inhabitant(scene, "Strider", a, [a_routine("Pace", [a_step("A", a, {"seconds": 0.2}), a_step("B", b, {"seconds": 0.2})])],
		{"walk_speed": 3.0})
	await wait(0.3)
	scene.begin_blocking_interaction()
	var held_at := strider.global_position
	await wait(0.4)
	ok(strider.global_position.distance_to(held_at) < 1.0, "a conversation holds them where they are")
	await Actors.walk("Strider", aside.x, aside.y)
	ok(tile_of(scene, strider.global_position) == aside, "and walks them about by their name", "%s" % tile_of(scene, strider.global_position))
	scene.end_blocking_interaction()
	var count: int = strider.current_routine.arrived_at.size()
	ok(await until(func(): return strider.current_routine.arrived_at.size() >= count + 2, 10.0), "  let go, they find their way back to their routine",
		"%s" % [strider.current_routine.arrived_at])
	await close(scene)


func uses_a_door():
	var scene := await open_map(TOWN)
	var door: StealthDoor = scene.get_node("Map").find_child("DoorWest", true, false)
	ok(door != null and not door.is_open, "the town's west door is shut")
	if door == null:
		await close(scene)
		return
	var door_tile := tile_of(scene, door.global_position)
	ok(scene._shut.has(door_tile), "  and shuts its tile")
	var here := tile_away(scene, 1)
	var steps := [
		a_step("OpenIt", here, {"go_here": false, "uses": NodePath("../../../" + String(scene.get_node("Map").get_path_to(door))),
			"use_as": RoutineStep.UseAs.ON, "seconds": 0.6}),
		a_step("ShutIt", here, {"go_here": false, "uses": NodePath("../../../" + String(scene.get_node("Map").get_path_to(door))),
			"use_as": RoutineStep.UseAs.OFF, "seconds": 5.0}),
	]
	var keeper := an_inhabitant(scene, "DoorKeeper", here, [a_routine("Doors", steps, {"loops": false})])
	ok(await until(func(): return door.is_open, 3.0), "a step that uses the door opens it")
	ok(not scene._shut.has(door_tile), "  and its tile is open to walk through")
	ok(await until(func(): return not door.is_open, 3.0), "the next shuts it")
	ok(scene._shut.has(door_tile), "  and its tile is shut again")
	ok(keeper.current_routine.arrived_at == ["OpenIt", "ShutIt"], "  done where they stood", "%s" % [keeper.current_routine.arrived_at])
	await close(scene)


func meets_and_waits():
	var scene := await open_map(TOWN)
	var near := tile_away(scene, 1)
	var far := tile_away(scene, 12, false, [near])
	var after := tile_away(scene, 3, false, [near, far])
	var waiter := an_inhabitant(scene, "Waiter", near, [a_routine("Gather", [
		a_step("Here", near, {"meets": "gather", "seconds": 0.1}),
		a_step("After", after, {"waits_for_flag": "bell", "seconds": 0.1}),
		a_step("Done", near),
	], {"loops": false})])
	var walker := an_inhabitant(scene, "Walker", far, [a_routine("Gather", [
		a_step("There", near, {"meets": "gather", "seconds": 0.1}),
	], {"loops": false})], {"walk_speed": 2.0})
	ok(await until(func(): return waiter.current_routine != null and waiter.current_routine.phase == Routine.Phase.MEETING, 2.0),
		"the one already there waits at the meeting")
	await wait(0.6)
	ok(waiter.current_routine.phase == Routine.Phase.MEETING and walker.current_routine.phase == Routine.Phase.GOING,
		"  while the other is still on the way")
	ok(await until(func(): return waiter.current_routine.arrived_at.has("After"), 15.0), "  and goes on once they are both there")
	ok(walker.current_routine.arrived_at == ["There"], "  the other with them")
	await wait(0.5)
	ok(waiter.current_routine.phase == Routine.Phase.WAITING and not waiter.current_routine.arrived_at.has("Done"),
		"a step waiting for a flag holds them")
	Campaign.set_flag("bell")
	ok(await until(func(): return waiter.current_routine.arrived_at.has("Done"), 5.0), "  until it is set")
	ok(await until(func(): return waiter.current_routine.finished, 2.0), "  and a routine that does not loop ends at its last step")
	await close(scene)


func the_story_chooses():
	var scene := await open_map(TOWN)
	var a := tile_away(scene, 2)
	var b := tile_away(scene, 4, false, [a])
	var c := tile_away(scene, 6, false, [a, b])
	var night := a_routine("Night", [a_step("Home", c, {"seconds": 0.5})], {"hours": 4})
	var after := a_routine("AfterChapel", [a_step("Grieve", b, {"seconds": 0.5})], {"by_flag": "chapel_done", "until_flag": "roots_gone"})
	var day := a_routine("Day", [a_step("Work", a, {"seconds": 0.5})])
	var villager := an_inhabitant(scene, "Villager", a, [night, after, day])
	ok(await until(func(): return villager.current_routine == day, 1.0), "by day, with nothing come about: the everyday routine",
		"%s" % [villager.current_routine.name if villager.current_routine != null else "none"])
	Campaign.set_flag("chapel_done")
	ok(await until(func(): return villager.current_routine == after, 1.0), "the flag set: the routine waiting on it, first in the list")
	ok(await until(func(): return after.arrived_at.has("Grieve"), 5.0), "  and they go about it")
	Campaign.set_flag("roots_gone")
	ok(await until(func(): return villager.current_routine == day, 1.0), "its until-flag set: back to the everyday one")
	Campaign.set_time_of_day("night")
	ok(await until(func(): return villager.current_routine == night, 1.0), "at night: the routine kept for the night",
		"%s" % [villager.current_routine.name if villager.current_routine != null else "none"])
	await close(scene)
	# Made again with the flags: the same, from the start.
	scene = await open_map(TOWN, ["chapel_done"])
	after = a_routine("AfterChapel", [a_step("Grieve", b)], {"by_flag": "chapel_done"})
	villager = an_inhabitant(scene, "Villager", a, [after, a_routine("Day", [a_step("Work", a)])])
	ok(await until(func(): return villager.current_routine == after, 1.0), "the map come back to with the flag: the same routine")
	await close(scene)


func dispositions():
	var scene := await open_map(TOWN)
	var here := tile_away(scene, 2, true)
	var encounter: EncounterDefinition = load(ENCOUNTER)
	var talk: Resource = load(TALK)
	var nobody := an_inhabitant(scene, "Nobody", here, [])
	var neutral := an_inhabitant(scene, "Neutral", here, [], {"encounter": encounter, "talk": talk,
		"disposition": Inhabitant.Disposition.NEUTRAL, "hostile_with_flag": "turned", "peaceful_with_flag": "calmed"})
	ok(await until(func(): return not HiddenPlaces.hides(neutral), 3.0), "(the party has seen where they stand)")
	ok(not nobody.is_available(), "a peaceful one with nothing to say offers nothing")
	ok(neutral.is_available() and neutral.prompt == "Talk" and not neutral.fights_now(), "a neutral one with a conversation: Talk")
	ok(neutral._figure != null, "  drawn as its encounter's first foe")
	scene.things_changed()
	ok(scene.placed_fights().has(neutral), "  a move from the map at them would start their fight")
	neutral.struck_starts_fight = false
	ok(not scene.placed_fights().has(neutral), "  unless they are kept from it while not hostile")
	Campaign.set_flag("turned")
	await settle(3)
	ok(neutral.fights_now() and neutral.prompt == "Fight" and neutral.is_available(), "its hostile flag set: Fight")
	ok(scene.placed_fights().has(neutral), "  and to be struck at from the map, whatever else")
	Campaign.set_flag("calmed")
	await settle(3)
	ok(not neutral.fights_now() and neutral.prompt == "Talk", "its peaceful flag set too: Talk again, whatever else")
	var hostile := an_inhabitant(scene, "Hostile", here, [], {"disposition": Inhabitant.Disposition.HOSTILE})
	await settle(3)
	ok(not hostile.is_available() and hostile.reaction_now() == Inhabitant.Reaction.WATCHES,
		"a hostile one with no fight offers nothing, and only watches")
	await close(scene)


func noticing():
	var scene := await open_map(TOWN)
	var party_tile := leader_tile(scene)
	var near := tile_away(scene, 3, true)
	var other := tile_away(scene, 2, true, [near])
	var away := tile_away(scene, 8, false, [near, other])
	log_line("  (the party at %s; near %s, away %s)" % [party_tile, near, away])
	# Neutral: stops and watches, and once the party has gone a while, goes on.
	var watcher := an_inhabitant(scene, "Watcher", near, [a_routine("Pace", [a_step("A", near, {"seconds": 0.1}),
		a_step("B", away, {"seconds": 0.1})])], {"disposition": Inhabitant.Disposition.NEUTRAL, "notices_tiles": 6.0,
		"gives_up_seconds": 0.3, "noticing_line": "Who's there?", "walk_speed": 3.0})
	ok(await until(func(): return watcher.reacting == Inhabitant.Reaction.WATCHES, 2.0), "a neutral one seeing the party stops to watch them")
	var held_at := watcher.global_position
	await wait(0.5)
	ok(watcher.global_position.distance_to(held_at) < 1.0, "  and does not go on meanwhile")
	ok(watcher.noticed == 1 and watcher.said_lines.has("Who's there?"), "  its line said once", "%d" % watcher.noticed)
	scene.party.teleport(at(scene, tile_away(scene, 25)))
	ok(await until(func(): return watcher.reacting == Inhabitant.Reaction.NOTHING and watcher.global_position.distance_to(held_at) > 2.0, 4.0),
		"the party gone a while: back to its routine")
	watcher.queue_free()
	scene.party.teleport(at(scene, party_tile))
	await settle(3)
	# Fleeing.
	var timid := an_inhabitant(scene, "Timid", near, [], {"on_noticing": Inhabitant.Reaction.FLEES, "notices_tiles": 6.0})
	var gap := timid.global_position.distance_to(scene.party_position())
	ok(await until(func(): return timid.reacting == Inhabitant.Reaction.FLEES, 2.0), "one that flees, seeing the party, runs")
	await wait(1.0)
	ok(timid.global_position.distance_to(scene.party_position()) > gap + Grid.tiles(1.0), "  away from them",
		"%.1f -> %.1f tiles" % [gap / Grid.TILE_SIZE, timid.global_position.distance_to(scene.party_position()) / Grid.TILE_SIZE])
	timid.queue_free()
	await settle(2)
	# Coming for them, and calling another.
	var encounter: EncounterDefinition = load(ENCOUNTER)
	var hunter := an_inhabitant(scene, "Hunter", near, [], {"encounter": encounter, "disposition": Inhabitant.Disposition.HOSTILE,
		"notices_tiles": 6.0, "calls_others_tiles": 30.0})
	var called := an_inhabitant(scene, "Called", away, [], {"encounter": encounter, "disposition": Inhabitant.Disposition.HOSTILE,
		"notices_tiles": 0.5})
	ok(await until(func(): return hunter.fights_begun == 1, 4.0), "a hostile one with a fight comes for the party, and the fight begins as it reaches them")
	ok(called.noticed >= 1, "  calling another the party never came near")
	await close(scene)


func a_performance():
	var scene := await open_map(TOWN)
	var a := tile_away(scene, 2)
	var b := tile_away(scene, 4, false, [a])
	var c := tile_away(scene, 6, false, [a, b])
	var d := tile_away(scene, 9, false, [a, b, c])
	var priest := an_inhabitant(scene, "Priest", a, [
		a_routine("Rite", [a_step("Altar", b, {"meets": "altar", "pose": &"pray"}), a_step("Raise", c, {"seconds": 0.6, "says": "Behold."})],
			{"performance": "rite"}),
		a_routine("Day", [a_step("Stand", a, {"seconds": 1.0})]),
	])
	var acolyte_rite := a_routine("Rite", [a_step("Altar", b, {"meets": "altar"}), a_step("Kneel", b, {"seconds": 0.4})], {"performance": "rite"})
	var acolyte := an_inhabitant(scene, "Acolyte", d, [acolyte_rite])
	var bystander := an_inhabitant(scene, "Bystander", c, [a_routine("Pace", [a_step("A", c, {"seconds": 0.1}),
		a_step("B", d, {"seconds": 0.1})])], {"walk_speed": 2.0})
	await wait(0.6)
	ok(priest.current_routine != null and priest.current_routine.name == "Day", "a performance waits to be called",
		"%s" % [priest.current_routine.name if priest.current_routine != null else "none"])
	ok(not Routine.playing(get_tree(), "rite") and not Routine.holds_party(get_tree()), "  nothing is held")
	var called := Routine.perform(get_tree(), "rite")
	ok(called == 2, "called, both its routines answer", "%d" % called)
	ok(await until(func(): return priest.current_routine != null and priest.current_routine.is_performing() and acolyte.current_routine != null and acolyte.current_routine.is_performing(), 1.0),
		"  and both performers take it up")
	ok(Routine.holds_party(get_tree()) and scene.is_holding(), "  holding the party")
	var by_at := bystander.global_position
	await wait(0.5)
	ok(bystander.global_position.distance_to(by_at) < 1.0, "  and whoever is not in it")
	ok(await until(func(): return not Routine.playing(get_tree(), "rite"), 15.0), "it plays through")
	ok(Campaign.flag("performed:rite"), "  and once over, its done flag is set")
	ok(priest.said_lines.has("Behold.") and acolyte_rite.arrived_at.has("Kneel"), "  every step of it played")
	ok(not Routine.holds_party(get_tree()) and not scene.is_holding(), "  the party let go")
	by_at = bystander.global_position
	ok(await until(func(): return bystander.global_position.distance_to(by_at) > 1.0, 3.0), "  and the rest go about their business again")
	ok(await until(func(): return priest.current_routine != null and priest.current_routine.name == "Day", 1.0), "  the priest back at his own")
	ok(Routine.perform(get_tree(), "rite") == 0, "called again, it is not played again")
	# By a flag.
	var bell := an_inhabitant(scene, "Ringer", a, [a_routine("Toll", [a_step("Bell", b, {"seconds": 0.3})],
		{"performance": "toll", "by_flag": "bells", "holds_the_party": false})])
	await wait(0.5)
	ok(bell.current_routine == null, "a performance by a flag waits for it")
	Campaign.set_flag("bells")
	ok(await until(func(): return bell.current_routine != null and bell.current_routine.is_performing(), 1.0), "  and begins once it is set")
	ok(not scene.is_holding(), "  one that does not hold the party leaves it free")
	ok(await until(func(): return Campaign.flag("performed:toll"), 5.0), "  played through")
	# From a conversation: `do Actors.perform(...)` waits until it is over.
	var marcher := an_inhabitant(scene, "Marcher", a, [a_routine("March", [a_step("Go", c, {"seconds": 0.3})], {"performance": "march"})])
	await settle(2)
	await Actors.perform("march")
	ok(Campaign.flag("performed:march") and tile_of(scene, marcher.global_position) == c,
		"a conversation's perform waits until it is played out", "%s" % tile_of(scene, marcher.global_position))
	await Actors.perform("march")
	ok(true, "  and asked again, comes straight back")
	# Its performer taken away in the middle of it.
	var lone := an_inhabitant(scene, "Lone", a, [a_routine("Vanish", [a_step("Far", d, {"seconds": 5.0})], {"performance": "vanish"})])
	Routine.perform(get_tree(), "vanish")
	ok(await until(func(): return Routine.holds_party(get_tree()), 1.0), "a performance under way holds the party")
	lone.queue_free()
	await settle(3)
	ok(not Routine.holds_party(get_tree()) and not scene.is_holding(), "  its performer taken away: over, and the party let go")
	ok(Campaign.flag("performed:vanish"), "  and not to be played again")
	# The map left in the middle of one, as a scene change takes it out of the tree: nothing set, to be played from the start.
	var stayer := an_inhabitant(scene, "Stayer", a, [a_routine("Linger", [a_step("Far", d, {"seconds": 5.0})], {"performance": "linger"})])
	Routine.perform(get_tree(), "linger")
	ok(await until(func(): return stayer.current_routine != null and stayer.current_routine.is_performing(), 1.0), "a performance under way")
	scene.get_parent().remove_child(scene)
	await settle(3)
	ok(not Campaign.flag("performed:linger"), "  its map left in the middle of it: not marked played")
	await close(scene)
	# Come back with it played: not played again.
	scene = await open_map(TOWN, ["performed:rite"])
	priest = an_inhabitant(scene, "Priest", a, [a_routine("Rite", [a_step("Altar", b)], {"performance": "rite"}),
		a_routine("Day", [a_step("Stand", a)])])
	ok(Routine.perform(get_tree(), "rite") == 0, "the map come back to: a performance played is not played again")
	await wait(0.5)
	ok(priest.current_routine != null and priest.current_routine.name == "Day", "  they go about their day")
	await close(scene)


func a_guards_routine():
	var scene := await open_map(STAGE)
	var watch: StealthWatch = scene.stealth
	var guard: Guard = scene.get_node("Map").find_child("HallPatrol", true, false)
	ok(watch != null and guard != null, "the stage is watched, and has its hall patrol")
	if guard == null:
		await close(scene)
		return
	var here := tile_of(scene, guard.global_position)
	var places: Array = []
	var seen := {here: true}
	var queue: Array = [here]
	while not queue.is_empty() and places.size() < 2:
		var tile: Vector2i = queue.pop_front()
		for way in [Vector2i.RIGHT, Vector2i.LEFT, Vector2i.DOWN, Vector2i.UP]:
			var next: Vector2i = tile + way
			if seen.has(next) or not walkable(scene, next):
				continue
			seen[next] = true
			queue.append(next)
			var gap: int = absi(next.x - here.x) + absi(next.y - here.y)
			if gap == 3 and places.is_empty() or gap == 5 and places.size() == 1:
				places.append(next)
	log_line("  (the guard at %s; his steps at %s)" % [here, places])
	if places.size() < 2:
		ok(false, "two places for his steps")
		await close(scene)
		return
	var routine := a_routine("Beat", [a_step("First", places[0], {"seconds": 0.3}), a_step("Second", places[1], {"seconds": 0.3})])
	var base := guard.global_position
	for step in routine.get_children():
		step.position = at(scene, step.get_meta("tile")) - base
	guard.add_child(routine)
	ok(await until(func(): return guard.current_routine == routine, 1.0), "a routine under a guard becomes his beat")
	ok(guard.patrol_points().size() == 2, "  his patrol is where its steps stand")
	ok(await until(func(): return routine.arrived_at.size() >= 3, 20.0), "  and he walks it", "%s" % [routine.arrived_at])
	var at_step: RoutineStep = routine.current_step()
	guard.investigate(guard.global_position + Vector2(Grid.tiles(1.0), 0))
	ok(guard.mood == Guard.Mood.INVESTIGATING, "drawn off it to look at something")
	ok(await until(func(): return guard.mood == Guard.Mood.PATROLLING, 30.0), "  back on it once he has looked")
	ok(await until(func(): return routine.arrived_at.size() >= 5, 20.0), "  and on round his routine", "%s" % [routine.arrived_at])
	await close(scene)


func ground_changes():
	var scene := await open_map(TOWN)
	var here := tile_away(scene, 3)
	var far := tile_away(scene, 12, false, [here])
	var walker := an_inhabitant(scene, "Walker", here, [a_routine("Out", [a_step("Far", far, {"seconds": 5.0})], {"loops": false})],
		{"walk_speed": 2.0})
	await wait(0.2)
	var under := tile_of(scene, walker.global_position)
	var wall := Vector2i(-1, -1)
	for tile in scene._tile_map.get_used_cells(0):
		var data := scene._tile_map.get_cell_tile_data(0, tile)
		if data != null and 0 in data.get_custom_data("Blocks") and 1 in data.get_custom_data("Blocks"):
			wall = tile
			break
	scene._tile_map.set_cell(0, under, scene._tile_map.get_cell_source_id(0, wall), scene._tile_map.get_cell_atlas_coords(0, wall),
		scene._tile_map.get_cell_alternative_tile(0, wall))
	scene.ground_changed([under])
	await settle(2)
	var now := tile_of(scene, walker.global_position)
	ok(now != under and walkable(scene, now), "a wall come up where somebody walking stood: moved off it", "%s -> %s" % [under, now])
	ok(await until(func(): return walker.current_routine.arrived_at.has("Far"), 20.0), "  and on their way round it")
	await close(scene)
