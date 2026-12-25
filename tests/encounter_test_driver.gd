extends Node
## Headless harness for the encounter system: data validity, per-encounter
## scene bring-up, pathfinding grid sizing, and party carry-over.

var LOG_PATH := HarnessLog.path_for("encounter")
const ENCOUNTERS = [
	"res://data/encounters/encounter_01_ambush.tres",
	"res://data/encounters/encounter_02_sappers.tres",
	"res://data/encounters/encounter_03_watcher.tres",
	"res://data/encounters/level_64_showdown.tres",
]

var _log: FileAccess = null
var _fail = 0
var _game: Node = null


func log_line(t: String):
	if _log:
		_log.store_line(t)
		_log.flush()


func ok(condition: bool, label: String, detail: String = ""):
	if condition:
		log_line("  PASS  %s %s" % [label, detail])
	else:
		_fail += 1
		log_line("  FAIL  %s %s" % [label, detail])


func _ready():
	_log = FileAccess.open(LOG_PATH, FileAccess.WRITE)
	get_tree().create_timer(120.0).timeout.connect(func():
		log_line("WATCHDOG")
		get_tree().quit(2)
	)
	await get_tree().process_frame
	await get_tree().process_frame
	await run_test()


## Brings up game.tscn for `encounter`, exactly the way the level select does.
func load_battle(encounter: EncounterDefinition) -> Node:
	unload_battle()
	Campaign.current_encounter = encounter
	var packed: PackedScene = load("res://scenes/game.tscn")
	_game = packed.instantiate()
	get_tree().root.add_child(_game)
	await get_tree().process_frame
	await get_tree().process_frame
	return _game


func unload_battle():
	if _game != null:
		get_tree().root.remove_child(_game)
		_game.free()
		_game = null


func run_test():
	log_line("======== encounter data ========")
	for path in ENCOUNTERS:
		var enc: EncounterDefinition = load(path)
		log_line("%s -> '%s' (%d spawns)" % [path.get_file(), enc.display_name, enc.spawns.size()])
		ok(enc.terrain_scene != null, "  has a terrain scene")
		var seen := {}
		var players = 0
		var enemies = 0
		for spawn in enc.spawns:
			ok(CombatantDatabase.combatants.has(spawn.combatant_key),
				"  key '%s' exists" % spawn.combatant_key)
			ok(not seen.has(spawn.position),
				"  tile %s used once" % spawn.position)
			seen[spawn.position] = true
			# A name of its own is fine - Striker, Caster - but never
			# the name of a different character: a Priest called "Ranger".
			if spawn.display_name != "":
				var said := _without_number(spawn.display_name)
				for other in CombatantDatabase.combatants:
					var other_def: CombatantDefinition = CombatantDatabase.combatants[other]
					if other != spawn.combatant_key and other_def != null and other_def.name == said:
						ok(false, "  '%s' is a %s, not a %s" % [spawn.display_name, spawn.combatant_key, other])
			if spawn.side == 0:
				players += 1
			else:
				enemies += 1
		ok(players > 0, "  has players", "%d" % players)
		ok(enemies > 0, "  has enemies", "%d" % enemies)
	log_line("")

	log_line("======== bring-up per encounter ========")
	for path in ENCOUNTERS:
		var enc: EncounterDefinition = load(path)
		var game = await load_battle(enc)
		var terrain = game.get_node_or_null("Terrain")
		var tile_map = game.get_node_or_null("Terrain/TileMap")
		var combat = game.get_node_or_null("VisualCombat")
		var controller = game.get_node_or_null("Controller")
		var camera = game.get_node_or_null("Camera2D")
		log_line("'%s':" % enc.display_name)
		ok(terrain != null, "  terrain instantiated as 'Terrain'")
		ok(tile_map != null, "  Terrain/TileMap resolves")
		# Player spawns are tiles the roster fills, not fixed people, so an
		# encounter with more starting tiles than the party has fighters
		# legitimately leaves some empty. Every enemy must appear; the player
		# side is capped by the roster.
		var enemy_spawns = 0
		# A Summoner comes with what it has bound already standing beside it.
		var brought = 0
		for spawn in enc.spawns:
			if spawn.side != 0:
				enemy_spawns += 1
				if CombatantDatabase.combatants[spawn.combatant_key].summon_at_start != "":
					brought += 1
		var player_tiles = enc.spawns.size() - enemy_spawns
		var expected = enemy_spawns + brought + mini(Campaign.battle_party().size(), player_tiles)
		ok(combat != null and combat.combatants.size() == expected,
			"  spawned everyone there was room and roster for",
			"%d of %d (%d enemies + up to %d party)" % [combat.combatants.size() if combat else -1, expected, enemy_spawns, player_tiles])
		# Names the player reads - the queue, the log, the hover card - so no
		# two in one fight may be the same, and one name may not stand for two
		# kinds of character: a Priest and a Barbarian both called Striker.
		if combat != null:
			var named := {}
			var kinds := {}
			for comb in combat.combatants:
				named[comb.name] = named.get(comb.name, 0) + 1
				var base := _without_number(comb.name)
				if not kinds.has(base):
					kinds[base] = {}
				kinds[base][comb.get("combatant_key", "?")] = true
			var twice := named.keys().filter(func(n): return named[n] > 1)
			ok(twice.is_empty(), "  every name in the fight is its own", "%s" % [twice if not twice.is_empty() else named.keys()])
			# Numbering a pair apart is not enough if they are different things:
			# a Striker 1 that is a Barbarian and a Striker 2 that is a Priest.
			var mixed := kinds.keys().filter(func(b): return kinds[b].size() > 1)
			ok(mixed.is_empty(), "  and each name means one kind of character",
				"%s" % [mixed.map(func(b): return "%s: %s" % [b, kinds[b].keys()])])
		# The pathfinding grid must match the map, not a hard-coded size.
		var used = tile_map.get_used_rect()
		ok(controller._astargrid.region == used,
			"  pathfinding grid matches map", "%s" % used)
		ok(camera != null and camera.get_map_rect().size == Vector2(used.size) * Grid.TILE_SIZE,
			"  camera clamped to this map", "%s" % camera.get_map_rect().size)
		# Every spawn must be somewhere a unit could actually stand.
		for spawn in enc.spawns:
			var definition = CombatantDatabase.combatants[spawn.combatant_key]
			ok(controller.is_in_bounds(spawn.position),
				"  %s in bounds at %s" % [spawn.combatant_key, spawn.position])
			ok(not controller.is_tile_blocking(spawn.position, definition.class_m),
				"  %s on a walkable tile at %s" % [spawn.combatant_key, spawn.position])
		log_line("")

	log_line("======== Sixty-Four: everybody at the top ========")
	var top: EncounterDefinition = load("res://data/encounters/level_64_showdown.tres")
	var top_game = await load_battle(top)
	var top_combat = top_game.get_node_or_null("VisualCombat")
	var below := []
	var off_path := []
	var unarmed := []
	for comb in top_combat.combatants:
		if comb.get("level", 0) != Stats.MAX_LEVEL:
			below.append("%s at %s" % [comb.name, comb.get("level", 0)])
		var key: String = comb.get("combatant_key", "")
		if Campaign.battle_party().has(key):
			if comb.get("subclass", "") == "":
				off_path.append(comb.name)
			if comb.get("equipment", []).is_empty():
				unarmed.append(comb.name)
	ok(below.is_empty(), "everybody in it is level %d" % Stats.MAX_LEVEL, "%s" % [below])
	ok(off_path.is_empty(), "the party is on its paths", "%s" % [off_path])
	ok(unarmed.is_empty(), "and wearing its best gear", "%s" % [unarmed])
	var gateless := []
	for comb in top_combat.combatants:
		var slots: Array = comb.get("max_spell_slots", [])
		if comb.get("combatant_key", "") in ["prometheus", "alithia"] and (slots.size() < 2 or slots[-1] <= 0):
			gateless.append(comb.name)
	ok(gateless.is_empty(), "and the casters have their deepest gate open", "%s" % [gateless])
	unload_battle()
	log_line("")

	log_line("======== party carries damage forward ========")
	Campaign.reset()
	var enc1: EncounterDefinition = load(ENCOUNTERS[0])
	var game1 = await load_battle(enc1)
	var combat1 = game1.get_node("VisualCombat")
	var wounded = null
	for comb in combat1.combatants:
		if comb.side == 0:
			wounded = comb
			break
	var wounded_key = wounded.combatant_key
	var full_hp = wounded.hp
	wounded.hp = 3
	ok(wounded_key != "", "player carries its database key", "'%s'" % wounded_key)
	combat1.combat_finish()
	ok(Campaign.party_state.has(wounded_key), "party state recorded on combat end")
	ok(Campaign.party_state[wounded_key].hp == 3, "wounded hp stored", "%s" % Campaign.party_state.get(wounded_key))

	var enc2: EncounterDefinition = load(ENCOUNTERS[1])
	var game2 = await load_battle(enc2)
	var combat2 = game2.get_node("VisualCombat")
	var carried = null
	for comb in combat2.combatants:
		if comb.get("combatant_key", "") == wounded_key:
			carried = comb
			break
	ok(carried != null and carried.hp == 3,
		"next encounter starts them wounded", "hp=%s (full would be %s)" % [carried.hp if carried else "?", full_hp])
	log_line("")

	log_line("======== the dead stay dead, and reset revives ========")
	Campaign.party_state[wounded_key] = {"hp": 0, "alive": false}
	var game3 = await load_battle(load(ENCOUNTERS[2]))
	var combat3 = game3.get_node("VisualCombat")
	var found_dead = false
	for comb in combat3.combatants:
		if comb.get("combatant_key", "") == wounded_key:
			found_dead = true
	ok(not found_dead, "dead party member is left out of the next battle")

	Campaign.reset()
	var game4 = await load_battle(load(ENCOUNTERS[2]))
	var combat4 = game4.get_node("VisualCombat")
	var revived = null
	for comb in combat4.combatants:
		if comb.get("combatant_key", "") == wounded_key:
			revived = comb
	# Full health means full for the level they spawn at HERE, which need not be
	# the level they were in the first encounter - Cyrus is 1 in the ambush and 3
	# in the watcher, and has different HP at each.
	ok(revived != null and revived.hp == revived.max_hp and revived.alive,
		"reset brings them back at full health",
		"hp=%s/%s" % [revived.hp if revived else "absent", revived.max_hp if revived else "?"])
	log_line("")

	log_line("======== level select ========")
	var menu = load("res://scenes/level_select.tscn").instantiate()
	get_tree().root.add_child(menu)
	await get_tree().process_frame
	var list = menu.get_node("Center/VBox/EncounterScroll/EncounterList")
	var trials: Array = list.get_children().filter(func(node): return node.name.begins_with("ThingsTrial"))
	var cards: Array = list.get_children().filter(func(node): return node.name != "EnfinaTrial" and not trials.has(node))
	ok(cards.map(func(card): return card.text) == menu.encounters.map(func(encounter): return encounter.display_name), "one ordinary card per encounter in order")
	var trial = list.get_node_or_null("EnfinaTrial")
	ok(trial != null and trial.get_index() > 0 and list.get_child(trial.get_index() - 1).text == load("res://data/encounters/boss_erysichthon.tres").display_name,
		"the opt-in level 18 trial follows Erysichthon")
	ok(trials.map(func(card): return card.text) == ["Throwing Trial · Level 9", "Throwing Trial · Level 18", "Throwing Trial · Level 54", "Throwing Trial · Level 64"]
		and trials[0].get_index() == list.get_child_count() - 4, "the throwing trial's four fights come last", str(trials.map(func(card): return card.text)))
	Release.pretend = true
	var public_menu = load("res://scenes/level_select.tscn").instantiate()
	get_tree().root.add_child(public_menu)
	await get_tree().process_frame
	ok(public_menu.get_node("Center/VBox/EncounterScroll/EncounterList").get_children().map(func(card): return card.text) \
		== menu.encounters.slice(0, Release.PUBLIC_ARENA_STAGES).map(func(encounter): return encounter.display_name), "and none of it is in the public build")
	Release.pretend = false
	public_menu.queue_free()
	var first_encounter: EncounterDefinition = menu.encounters[0]
	ok(list.get_child(0).text == first_encounter.display_name,
		"first button carries the encounter's own name",
		"'%s' vs '%s'" % [list.get_child(0).text, first_encounter.display_name])
	ok(list.get_child(0).get_node(list.get_child(0).focus_neighbor_bottom) == list.get_child(1),
		"focus cycles between encounter buttons")
	var way_out = menu.get_node("Center/VBox/MainMenuButton")
	var last_card = list.get_child(list.get_child_count() - 1)
	ok(last_card.get_node(last_card.focus_neighbor_bottom) == way_out,
		"focus goes on from the last of them to the way back to the menu")
	ok(way_out.get_node(way_out.focus_neighbor_bottom) == list.get_child(0),
		"and wraps from there to the first encounter")
	ok(menu.get_node_or_null("Center/VBox/PartyPanel") == null and menu.get_node_or_null("Center/VBox/ResetButton") == null,
		"no party to look at and nothing to reset: nothing is carried from one to the next")
	# A stage picked after one they barely came out of (the designer, 2026-12-10): everybody whole.
	Campaign.party_state = {"steve": {"hp": 0, "max_hp": 10, "alive": false}, "enfina": {"hp": 3, "max_hp": 20, "alive": true, "frailty": 0.5}}
	Campaign.gates_spent_outside = {"prometheus": [1]}
	Campaign.begin_arena_stage(load(ENCOUNTERS[2]))
	ok(Campaign.party_state.is_empty() and Campaign.gates_spent_outside.is_empty() and Campaign.party_order.is_empty(),
		"a stage picked forgets the one before it: wounds, the fallen, weakening and castings")
	var game5 = await load_battle(Campaign.current_encounter)
	var ours: Array = game5.get_node("VisualCombat").combatants.filter(func(comb): return comb.side == 0)
	ok(not ours.is_empty() and ours.all(func(comb): return comb.alive and comb.hp == comb.max_hp), "and all of its party come to it whole", "%d of them" % ours.size())
	menu.queue_free()
	log_line("")

	log_line("FAILURES: %d" % _fail)
	get_tree().quit(0 if _fail == 0 else 1)


## "Striker" from "Striker 2" - the name without the number that tells a pair
## apart.
func _without_number(text: String) -> String:
	var words := text.split(" ")
	if words.size() > 1 and words[-1].is_valid_int():
		return " ".join(words.slice(0, words.size() - 1))
	return text
