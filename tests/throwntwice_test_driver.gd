extends "res://ReplayHarness.gd"
## The throwing trial's four fights (data/encounters/trials; combat/ThingsTrial.gd), each played with the players' own controls, played
## again from its moves alone, and once more on a machine that joined (ReplayHarness): what is thrown, what the winds carry, the
## barrels lifted off the map, whatever goes off, and the other side's turns in the middle of it all come to the same. And there is
## nothing of the trial anywhere else: not in what is saved, not in a fight without it, not in the public build.
##
## `throwing` has the rules themselves, and what aiming shows.

const TRIALS := "res://data/encounters/trials/throwing_level_%s.tres"
const ROUND := 5

## The file of the fight being played.
var fight := ""
## Whether it is played fast (_process).
var hurried := false


func suite() -> String:
	return "throwntwice"


func time_limit() -> float:
	return 280.0


func run_sections():
	# A question of the techniques' would hold the game (MenuPause), and is answered all the same.
	process_mode = Node.PROCESS_MODE_ALWAYS
	hurried = true
	fight = TRIALS % "09"
	await both_ways("Level 9", 9, Callable(), at_nine, true)
	fight = TRIALS % "18"
	await both_ways("Level 18", 18, Callable(), at_eighteen, true)
	fight = TRIALS % "54"
	await both_ways("Level 54", 54, Callable(), at_fifty_four, true)
	fight = TRIALS % "64"
	await both_ways("Level 64", 64, Callable(), at_sixty_four, true)
	await nowhere_else()
	hurried = false
	Engine.time_scale = 1.0


## Nobody is played out in real time: a fight sets the pace afresh as each turn begins (Combat._pace_turn).
func _process(delta):
	super(delta)
	if hurried:
		Engine.time_scale = 10.0


## One of the trial's fights as Arena Mode begins it, on its own ground: nothing is laid bare.
func open_same(_level: int, before: Callable):
	Campaign.reset()
	if not playing_again:
		Campaign.begin_arena_stage(load(fight))
		# As it is made ready to be sent (Net.scene_changing), and over the wire as text would be.
		var copy: EncounterDefinition = Campaign.current_encounter.duplicate()
		copy.set_meta(&"file", fight)
		copy.set_meta("seed", SEED)
		Campaign.current_encounter = copy
		if before.is_valid():
			before.call()
		begun = str_to_var(var_to_str(Campaign.net_state()))
	else:
		Campaign.apply(begun)
	await open_it()
	if playing_again:
		Net._known_answers = answers.duplicate(true)
	if hearing:
		combat.turn_advanced.disconnect(Net._on_turn_advanced)
		combat.turn_advanced.connect(func(_comb): Net.fight_turn += 1)
		await makes("as it begins")
	for comb in combat.combatants:
		if not comb.has("object"):
			comb.hp = 900
			comb.max_hp = 900
	ok(combat.things_trial != null, "the trial is on in it")
	ok(PARTY.all(func(key): return combat.main_skills_of(who(key)).has("throw")), "and all four of them have Throw")


func open_it():
	game = load("res://scenes/game.tscn").instantiate()
	get_tree().root.add_child(game)
	await settle(6)
	combat = game.get_node("VisualCombat")
	controller = game.get_node("Controller")
	tile_map = game.get_node("Terrain").get_node("TileMap")
	origin = Vector2i.ZERO
	if combat.deployment_active:
		combat.finish_deployment()
		await settle(2)


## --- The scripts ---


func thing_on(x: int, y: int) -> Dictionary:
	for comb in combat.combatants:
		if comb.has("object") and comb.alive and comb.position == Vector2i(x, y):
			return comb
	ok(false, "a thing at %d, %d" % [x, y])
	return {}


## Everybody out of the way in columns of the ground there is: the party's from `ours` down, the others' from `theirs`, two rows apart
## since one is two tiles wide, and on in a column nearer once there is no more room.
func out_of_the_way(ours: Vector2i, theirs: Vector2i):
	var top := theirs.y
	for comb in combat.combatants:
		if comb.has("object") or not comb.alive:
			continue
		if comb.side == 0:
			put(comb, ours)
			ours.y += 1
		else:
			put(comb, theirs)
			theirs.y += 2
			if theirs.y > top + 6:
				theirs = Vector2i(theirs.x - 3, top)


## The round goes in this order from now on, the first of them up.
func in_turn(these: Array):
	combat.turn_queue = these.map(func(comb): return combat.combatants.find(comb))
	combat._base_queue = combat.turn_queue.duplicate()
	combat.turn = 0


## Whether the tar of a cauldron lies on `tile`.
func tar_on(tile: Vector2i) -> bool:
	return combat.zones.any(func(zone): return zone.name == "Tar" and zone.tiles.has(tile))


func some_turns():
	for i in ROUND:
		await step("turn %d ends" % (i + 1), Callable(), func():
			await ends_turn())


func at_nine():
	var enfina := who("enfina")
	var prometheus := who("prometheus")
	var him := striker()
	var urn := thing_on(5, 12)
	var other := thing_on(4, 5)
	var keg := thing_on(4, 13)
	ok(combat.refusal_for(enfina, SkillDatabase.skills.throw, keg.position) != "", "a keg is more than she can lift yet", combat.refusal_for(enfina, SkillDatabase.skills.throw, keg.position))
	await step("she throws an urn", func():
		out_of_the_way(Vector2i(1, 1), Vector2i(19, 2))
		fresh(enfina, Vector2i(4, 12))
		put(him, Vector2i(6, 11)), func():
		await casts("throw", Vector2i(5, 12), false, him.position))
	ok(not urn.alive and him.hp < 900, "at him: it breaks, and he feels it", "%d" % him.hp)
	await step("a Wind Vacuum draws another in", func():
		out_of_the_way(Vector2i(1, 9), Vector2i(19, 2))
		fresh(prometheus, Vector2i(4, 9)), func():
		await casts("wind_vacuum", Vector2i(4, 5)))
	ok(other.alive and other.position == Vector2i(4, 8), "to his side", str(other.position))
	await step("and a Gust Blast sends it off", func():
		fresh(prometheus, Vector2i(4, 9)), func():
		await casts("gust_blast", Vector2i(4, 8)))
	ok(not other.alive, "as far as the wall, where it breaks")
	await some_turns()


func at_eighteen():
	var enfina := who("enfina")
	var prometheus := who("prometheus")
	var him := striker()
	var keg := thing_on(4, 13)
	var urn := thing_on(5, 12)
	var pair := [thing_on(8, 8), thing_on(9, 8)]
	await step("she throws a keg", func():
		out_of_the_way(Vector2i(1, 1), Vector2i(19, 2))
		fresh(enfina, Vector2i(4, 12))
		put(him, Vector2i(8, 11)), func():
		await casts("throw", Vector2i(4, 13), false, him.position))
	ok(not keg.alive, "it goes off on him")
	await step("she hurls an urn", func():
		out_of_the_way(Vector2i(1, 1), Vector2i(19, 2))
		fresh(enfina, Vector2i(4, 12))
		put(him, Vector2i(9, 11)), func():
		await casts("hurl", Vector2i(5, 12), false, him.position))
	ok(not urn.alive, "it bursts on him")
	await step("she throws a barrel of the map's", func():
		out_of_the_way(Vector2i(1, 1), Vector2i(19, 2))
		fresh(enfina, Vector2i(6, 11)), func():
		await casts("throw", Vector2i(7, 11), false, Vector2i(12, 11)))
	ok(not combat.is_breakable_tile(Vector2i(7, 11)) and not controller.is_tile_blocking(Vector2i(7, 11), 0), "there is floor where it stood")
	await step("a Gust Blast sends one keg into the next", func():
		out_of_the_way(Vector2i(1, 1), Vector2i(19, 2))
		fresh(prometheus, Vector2i(4, 8)), func():
		await casts("gust_blast", Vector2i(8, 8)))
	ok(pair.all(func(each): return not each.alive), "and both go off")
	await step("another takes a barrel of the map's along", func():
		out_of_the_way(Vector2i(1, 1), Vector2i(19, 2))
		fresh(prometheus, Vector2i(7, 8)), func():
		await casts("gust_blast", Vector2i(7, 4)))
	var barrel := thing_on(7, 1)
	ok(barrel.get("combatant_key", "") == "wooden_barrel" and barrel.hp < barrel.max_hp, "to the wall, where it still stands", str(barrel.get("hp")))
	await step("a Wind Shot leaves a cauldron where it is", func():
		out_of_the_way(Vector2i(1, 1), Vector2i(19, 2))
		fresh(prometheus, Vector2i(1, 6)), func():
		await casts("wind_shot", Vector2i(6, 6)))
	await some_turns()


func at_fifty_four():
	var enfina := who("enfina")
	var cyrus := who("cyrus")
	var prometheus := who("prometheus")
	var him := striker()
	var far_one := who("sorcerer")
	var cauldron := thing_on(17, 17)
	var another := thing_on(30, 12)
	var urns := [thing_on(17, 12), thing_on(17, 14)]
	var pair := [thing_on(20, 15), thing_on(21, 15)]
	await step("Cyrus throws an urn", func():
		out_of_the_way(Vector2i(14, 11), Vector2i(38, 11))
		put(far_one, Vector2i(28, 6))
		fresh(cyrus, Vector2i(16, 12))
		put(him, Vector2i(20, 11)), func():
		await casts("throw", Vector2i(17, 12), false, him.position))
	ok(not urns[0].alive, "five tiles, at his strength")
	# In the room behind the wall, where the way in lets a throw through, and not where the wall is between them.
	await step("she throws one through the way in", func():
		out_of_the_way(Vector2i(14, 11), Vector2i(38, 11))
		put(far_one, Vector2i(25, 4))
		fresh(enfina, Vector2i(16, 14)), func():
		await casts("throw", Vector2i(17, 14), false, far_one.position))
	ok(not urns[1].alive and far_one.hp < 900, "at somebody in the room behind the wall", str(far_one.hp))
	ok(combat.things_trial.landing_refusal(enfina, pair[0], Vector2i(17, 8)).begins_with("A wall or a shut door is in the way of"), "and not over it",
		combat.things_trial.landing_refusal(enfina, pair[0], Vector2i(17, 8)))
	await step("she throws a cauldron", func():
		out_of_the_way(Vector2i(14, 11), Vector2i(38, 11))
		fresh(enfina, Vector2i(18, 17)), func():
		await casts("throw", Vector2i(17, 17), false, Vector2i(24, 16)))
	ok(not cauldron.alive and cauldron.position == Vector2i(24, 16) and tar_on(Vector2i(24, 16)), "it breaks where it lands, and its tar stays there", str(cauldron.position))
	await step("a Gust Blast carries the other off", func():
		out_of_the_way(Vector2i(14, 11), Vector2i(38, 11))
		fresh(prometheus, Vector2i(26, 12)), func():
		await casts("gust_blast", Vector2i(30, 12)))
	ok(not another.alive and another.position == Vector2i(39, 12) and tar_on(Vector2i(39, 12)), "nine tiles, and there it breaks", str(another.position))
	await step("a Wind Shot carries two kegs into a wall", func():
		out_of_the_way(Vector2i(14, 11), Vector2i(38, 11))
		fresh(prometheus, Vector2i(17, 15)), func():
		await casts("wind_shot", Vector2i(20, 15)))
	ok(pair.all(func(each): return not each.alive), "and both go off there")
	await some_turns()


func at_sixty_four():
	var enfina := who("enfina")
	var prometheus := who("prometheus")
	var him := striker()
	var sorcerer := who("sorcerer")
	var urn := thing_on(17, 14)
	var cauldron := thing_on(17, 17)
	var keg := thing_on(20, 15)
	var watched := thing_on(31, 17)
	await step("the longest throw there is", func():
		out_of_the_way(Vector2i(14, 11), Vector2i(38, 11))
		fresh(enfina, Vector2i(16, 14))
		put(him, Vector2i(36, 18)), func():
		await casts("throw", Vector2i(17, 14), false, him.position))
	ok(not urn.alive and him.hp < 900, "twenty-four tiles, past the end of the walls in the middle", str(him.hp))
	ok(combat.things_trial.landing_refusal(enfina, keg, Vector2i(31, 14)).begins_with("A wall or a shut door is in the way of"), "and not over them",
		combat.things_trial.landing_refusal(enfina, keg, Vector2i(31, 14)))
	await step("a Zephyr Dart nudges a cauldron along", func():
		out_of_the_way(Vector2i(14, 11), Vector2i(38, 11))
		fresh(prometheus, Vector2i(14, 17)), func():
		await casts("zephyr_dart", Vector2i(17, 17)))
	ok(not cauldron.alive or cauldron.position == Vector2i(20, 17), "three tiles", str(cauldron.position))
	await step("a Wind Vacuum draws a keg in", func():
		out_of_the_way(Vector2i(14, 11), Vector2i(38, 11))
		fresh(prometheus, Vector2i(16, 15)), func():
		await casts("wind_vacuum", Vector2i(20, 15)))
	ok(not keg.alive or keg.position == Vector2i(17, 15), "to his side", str(keg.position))
	await step("he keeps a Wind Shot ready for a cast", func():
		out_of_the_way(Vector2i(14, 11), Vector2i(38, 11))
		in_turn([prometheus, sorcerer, enfina, him])
		fresh(prometheus, Vector2i(16, 16))
		put(sorcerer, Vector2i(24, 16))
		# He casts from where he stands.
		sorcerer.movement = 0
		put(watched, Vector2i(24, 17))
		for comb in combat.combatants:
			comb.reaction_used = not is_same(comb, prometheus), func():
		var picker := ReadyPicker.new()
		picker.combat = combat
		picker.comb = prometheus
		picker.hud = combat.game_ui
		combat.game_ui.add_child(picker)
		picker._choose_move("wind_shot")
		picker._choose_trigger(SkillDefinition.Trigger.CASTS, {}))
	await some_turns()
	ok(watched.position != Vector2i(24, 17), "it went off as somebody cast, and the urn beside them went with it", str(watched.position))


## --- And nowhere else ---


func nowhere_else():
	log_line("======== Nowhere else ========")
	playing_again = false
	Campaign.reset()
	Campaign.begin_arena_stage(load(TRIALS % "18"))
	await open_it()
	var enfina := who("enfina")
	fresh(enfina, Vector2i(6, 11))
	await casts("throw", Vector2i(7, 11), false, Vector2i(10, 11))
	var kept := var_to_str(Campaign.snapshot("", Vector2.ZERO))
	ok(["\"throw\"", "wooden_barrel", "things_trial", "encounters/trials"].all(func(word): return not kept.contains(word)), "nothing of it is in what would be saved, in the middle of one of its fights")
	await close_fight()
	await open_fight(18)
	ok(combat.things_trial == null, "a fight without it has none of it")
	ok(combat.combatants.all(func(comb): return not comb.get("skill_list", []).has("throw")), "and nobody has Throw there")
	await close_fight()
	Release.pretend = true
	Campaign.reset()
	Campaign.begin_arena_stage(load(TRIALS % "18"))
	await open_it()
	ok(combat.things_trial == null and combat.combatants.all(func(comb): return not comb.get("skill_list", []).has("throw")), "nor in the public build, even handed one of its fights")
	Release.pretend = false
	await close_fight()
	Campaign.reset()
