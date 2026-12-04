extends Node
## What the party did before changes what comes later (the dungeon's threads, docs/dungeon_demo_beat_chart.md; built 2026-12-04,
## PROPOSAL): on a map, an OnlyWithFlag under anything keeps it only with a flag, or only without one, and what goes is never there
## at all; in a fight, a spawn comes only with a flag (SpawnDefinition.only_with_flag), never with one (never_with_flag), or fights
## on the party's side with one (sides_with_party_with_flag) - from the start or as it arrives late.

var LOG_PATH := HarnessLog.path_for("threads")
var _log: FileAccess
var _fail = 0

const TOWN := "res://maps/TownDemo.tscn"
const FLAGGED_TOWN := "user://threads_town.tscn"
const ENCOUNTER := "res://data/encounters/encounter_02_sappers.tres"


func log_line(t): _log.store_line(t); _log.flush()

func ok(condition: bool, label: String, detail: String = ""):
	if condition:
		log_line("  PASS  %s %s" % [label, detail])
	else:
		_fail += 1
		log_line("  FAIL  %s %s" % [label, detail])


func _ready():
	_log = FileAccess.open(LOG_PATH, FileAccess.WRITE)
	get_tree().create_timer(240.0, true, false, true).timeout.connect(func():
		log_line("DID NOT FINISH"); get_tree().quit(2))
	await get_tree().process_frame
	await run_test()
	log_line("FAILURES: %d" % _fail)
	get_tree().quit(0 if _fail == 0 else 1)


func settle(frames: int = 3):
	for i in frames:
		await get_tree().process_frame


func run_test():
	log_line("======== OnlyWithFlag, on its own ========")
	gates_alone()
	log_line("")
	log_line("======== on a map ========")
	await on_a_map()
	log_line("")
	log_line("======== in a fight ========")
	await in_a_fight()
	log_line("")


## A gate under a node, with `flag`, kept only without it if `without`.
func gate(under: Node, flag: String, without := false) -> OnlyWithFlag:
	var made := OnlyWithFlag.new()
	made.name = "OnlyWithFlag"
	made.flag = flag
	made.only_without = without
	under.add_child(made)
	return made


func named(name: String) -> Node:
	var node := Node.new()
	node.name = name
	return node


func gates_alone():
	Campaign.reset()
	var root := named("Map")
	var with_it := named("WithIt")
	var without_it := named("WithoutIt")
	var holder := named("Holder")
	var deep := named("Deep")
	var always := named("Always")
	for node in [with_it, without_it, holder, always]:
		root.add_child(node)
	holder.add_child(deep)
	gate(with_it, "alarm_raised")
	gate(without_it, "alarm_raised", true)
	gate(deep, "secret_found")
	gate(always, "")
	gate(root, "alarm_raised")
	var went: Array = OnlyWithFlag.apply_in(root)
	ok(went.has("WithIt") and went.has("Deep") and not went.has("WithoutIt") and not went.has("Always") and not went.has("Holder"),
		"no flags set: what needs one goes, what wants none stays, and no flag named keeps it", "%s" % [went])
	ok(root.get_node_or_null("WithIt") == null and root.get_node_or_null("Holder/Deep") == null and root.get_node_or_null("Holder") != null,
		"  gone from the tree, deep down too, and what held it stays")
	ok(root.get_node_or_null("WithoutIt") != null, "  and the root itself is never taken")
	root.free()

	Campaign.set_flag("alarm_raised")
	root = named("Map")
	with_it = named("WithIt")
	without_it = named("WithoutIt")
	root.add_child(with_it)
	root.add_child(without_it)
	gate(with_it, "alarm_raised")
	gate(without_it, "alarm_raised", true)
	went = OnlyWithFlag.apply_in(root)
	ok(went == ["WithoutIt"], "the flag set, it is the other way round", "%s" % [went])
	root.free()


## The Town Demo with a gate under two of its doors, saved where a map can be opened from.
func flagged_town():
	var town: Node = load(TOWN).instantiate()
	var north := gate(town.get_node("DoorNorth"), "north_way_found")
	north.owner = town
	var west := gate(town.get_node("DoorWest"), "alarm_raised", true)
	west.owner = town
	var packed := PackedScene.new()
	packed.pack(town)
	ResourceSaver.save(packed, FLAGGED_TOWN)
	town.free()


func open_town(flags: Array) -> ExplorationScene:
	Campaign.reset()
	for flag in flags:
		Campaign.set_flag(flag)
	Campaign.current_map = FLAGGED_TOWN
	Campaign.target_entry = ""
	var scene: ExplorationScene = load("res://scenes/exploration.tscn").instantiate()
	get_tree().root.add_child(scene)
	await settle(8)
	scene.end_blocking_interaction()
	return scene


func door_there(scene: Node, door: String) -> bool:
	return not scene.find_children(door, "", true, false).is_empty()


func on_a_map():
	flagged_town()
	var scene := await open_town([])
	ok(not door_there(scene, "DoorNorth") and door_there(scene, "DoorWest") and door_there(scene, "DoorEast"),
		"nothing done yet: the north door is not there, the west one is, and the rest as ever")
	ok(scene._interactables.all(func(thing): return is_instance_valid(thing) and String(thing.name) != "DoorNorth"),
		"  and offers nothing to use")
	scene.queue_free()
	await settle(3)
	scene = await open_town(["north_way_found", "alarm_raised"])
	ok(door_there(scene, "DoorNorth") and not door_there(scene, "DoorWest"), "the way found and the alarm up: the other way round")
	scene.queue_free()
	await settle(3)


## A copy of the sappers' fight, each spawn its own, so the cached one is untouched.
func fight_copy() -> EncounterDefinition:
	var original: EncounterDefinition = load(ENCOUNTER)
	var copy: EncounterDefinition = original.duplicate()
	var spawns: Array[SpawnDefinition] = []
	for spawn in original.spawns:
		spawns.append(spawn.duplicate())
	copy.spawns = spawns
	return copy


func spawn_of(encounter: EncounterDefinition, key: String) -> SpawnDefinition:
	for spawn in encounter.spawns:
		if spawn.combatant_key == key and spawn.side == 1:
			return spawn
	return null


func fighter(combat: Combat, key: String) -> Dictionary:
	for comb in combat.combatants:
		if comb.get("combatant_key", "") == key:
			return comb
	return {}


func in_a_fight():
	Campaign.reset()
	Campaign.set_flag("sellswords_paid")
	Campaign.set_flag("sellswords_spared")
	Campaign.set_flag("door_watched")
	var encounter := fight_copy()
	spawn_of(encounter, "priest").only_with_flag = "alarm_raised"
	spawn_of(encounter, "bomber").never_with_flag = "sellswords_paid"
	spawn_of(encounter, "ranger").sides_with_party_with_flag = "sellswords_spared"
	var sorcerer := spawn_of(encounter, "sorcerer")
	sorcerer.arrives_on_round = 2
	sorcerer.only_with_flag = "door_watched"
	var mimic := spawn_of(encounter, "mimic")
	mimic.arrives_on_round = 2
	mimic.sides_with_party_with_flag = "sellswords_spared"
	ok(not Combat.spawn_wanted(spawn_of(encounter, "priest")) and not Combat.spawn_wanted(spawn_of(encounter, "bomber"))
		and Combat.spawn_wanted(sorcerer) and Combat.sides_with_party(mimic), "Combat.spawn_wanted and sides_with_party read the flags")
	Campaign.current_encounter = encounter
	var game = load("res://scenes/game.tscn").instantiate()
	get_tree().root.add_child(game)
	await settle(4)
	var combat: Combat = game.get_node("VisualCombat")
	combat.finish_deployment()
	await settle(2)
	ok(fighter(combat, "priest").is_empty(), "the alarm never raised: the priest it would have brought is not here")
	ok(fighter(combat, "bomber").is_empty(), "the sellswords paid: the one who would not be is not here")
	var ranger := fighter(combat, "ranger")
	ok(not ranger.is_empty() and ranger.side == 0 and combat.groups[Combat.Group.PLAYERS].has(combat.combatants.find(ranger)),
		"spared, the ranger fights for the party", "%s" % [ranger.get("side", "missing")])
	ok(not fighter(combat, "barbarian").is_empty(), "and the rest as ever")
	var coming: Array = combat.arriving()
	ok(coming.has(sorcerer) and coming.has(mimic), "late arrivals wanted are on their way", "%d coming" % coming.size())
	combat.round_number = 2
	combat._bring_in_arrivals()
	var arrived := fighter(combat, "mimic")
	ok(not arrived.is_empty() and arrived.side == 0, "one arriving late with the flag comes to fight for the party", "%s" % [arrived.get("side", "missing")])
	ok(not fighter(combat, "sorcerer").is_empty() and fighter(combat, "sorcerer").side == 1, "and the other arrives as an enemy")
	game.queue_free()
	await settle(3)

	# The encounter editor carries the three onto its markers and back (the gear suite does this through Save, which refuses on
	# a machine without the music).
	var editor = EncounterEditor.new()
	get_tree().root.add_child(editor)
	await settle(1)
	var marked := fight_copy()
	var flagged := spawn_of(marked, "priest")
	flagged.only_with_flag = "alarm_raised"
	flagged.never_with_flag = "sellswords_paid"
	flagged.sides_with_party_with_flag = "sellswords_spared"
	editor.encounter = marked
	editor.rebuild()
	var marker = null
	for each in editor.markers():
		if each.combatant_key == "priest":
			marker = each
	ok(marker != null and marker.only_with_flag == "alarm_raised" and marker.never_with_flag == "sellswords_paid"
		and marker.sides_with_party_with_flag == "sellswords_spared", "the encounter editor's marker holds all three flags")
	var back: SpawnDefinition = editor._spawn_from(marker) if marker != null else null
	ok(back != null and back.only_with_flag == "alarm_raised" and back.never_with_flag == "sellswords_paid"
		and back.sides_with_party_with_flag == "sellswords_spared", "  and what Save would write from it keeps them")
	editor.queue_free()
	await settle(1)
