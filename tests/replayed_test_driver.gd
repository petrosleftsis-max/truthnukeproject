extends "res://ReplayHarness.gd"
## A fight played with the players' own controls and then again from what this machine says of it, the same after every step
## (ReplayHarness); then whose questions they are, two playing, and what waits while one is open.
##
## A new thing a player chooses in a fight, or a move that asks something, goes into one of the scripts here - and one that spends
## anything of Campaign's into what_it_spends, in `heard`.

const Trigger := SkillDefinition.Trigger
const Grove := preload("res://campaign/Evergrove.gd")
const TrialSpec := preload("res://combat/EnfinaTrial.gd")


func suite() -> String:
	return "replayed"


func time_limit() -> float:
	return 300.0


func run_sections():
	# A question of the techniques' holds the game (MenuPause), and is answered all the same.
	process_mode = Node.PROCESS_MODE_ALWAYS
	await both_ways("what is chosen as a move lands", 64, Callable(), chosen_as_it_lands)
	await both_ways("a stance, a walk, a way back, and what is readied", 32, Callable(), readied_and_walked)
	await both_ways("Enfina's techniques", 32, Callable(), techniques)
	keeps_what_is_on_them = true
	await both_ways("spells carried into the fight", 32, carried_in, carried_on)
	keeps_what_is_on_them = false
	await both_ways("a Wind Shot prepared", 32, func(): Campaign.set_wind_trial(true), wind_prepared)
	await what_the_enemy_reads()
	await whose_question()
	await nothing_else_meanwhile()


## --- The scripts ---


func chosen_as_it_lands():
	var prometheus := who("prometheus")
	var cyrus := who("cyrus")
	var alithia := who("alithia")
	var him := striker()
	loses_contests(him)
	prometheus["passives"] = load("res://data/subclasses/elemental_conductor.tres").passives.duplicate()
	cyrus["passives"] = load("res://data/subclasses/skirmisher.tres").passives.duplicate()
	for key in ["fire_blast", "wildfire", "dispel_magic", "wind_shot"]:
		knows(prometheus, key)
	knows(alithia, "compel")
	knows(cyrus, "rapier")
	knows(cyrus, "steal")
	await step("a Fire Blast one gate deeper", func():
		fresh(prometheus, spot(3, 2))
		put(him, spot(9, 2)), func():
		combat.game_ui.cycle_amplify()
		ok(prometheus.get("amplify", 0) == 1, "Prometheus chooses to go one gate deeper", str(prometheus.get("amplify", 0)))
		await casts("fire_blast", him.position))
	await step("Wildfire, two deeper asked for", func():
		give_turn(prometheus), func():
		combat.game_ui.cycle_amplify()
		combat.game_ui.cycle_amplify()
		await casts("wildfire", him.position))
	await step("a Rapier, and a step after it", func():
		fresh(cyrus, spot(8, 3))
		put(him, spot(9, 3)), func():
		await casts("rapier", him.position))
	await step("what Compel orders", func():
		fresh(alithia, spot(4, 1))
		put(him, spot(9, 1))
		him.status_effects = [], func():
		next_answers = [2]
		await casts("compel", him.position))
	await step("which gate Dispel Magic goes through", func():
		give_turn(prometheus), func():
		next_answers = [1]
		await casts("dispel_magic", him.position))
	await step("the way a raised Wind Shot drives him", func():
		give_turn(prometheus)
		him.status_effects = []
		prometheus.status_effects.append({"stat": "element_up", "duration": 3, "ends_at_start": false, "source_name": prometheus.name}), func():
		next_answers = [2]
		await casts("wind_shot", him.position))
	await step("the turn ends, one gate deeper still chosen", Callable(), func():
		if combat.get_current_combatant() == prometheus and prometheus.get("amplify", 0) == 0:
			combat.game_ui.cycle_amplify()
		await ends_turn())
	await step("and the next", Callable(), func():
		await ends_turn())


func readied_and_walked():
	var prometheus := who("prometheus")
	var cyrus := who("cyrus")
	var enfina := who("enfina")
	var alithia := who("alithia")
	var him := striker()
	knows(prometheus, "fire_burst")
	knows(prometheus, "fire_blast")
	knows(cyrus, "caltrops")
	await step("he lies down", func(): fresh(cyrus, spot(2, 2)), func():
		ok(controller.toggle_prone(), "down"))
	await step("he gets up", Callable(), func():
		ok(controller.toggle_prone(), "up"))
	await step("he walks", Callable(), func():
		controller.find_path(spot(5, 2))
		controller.move_player()
		await settle(3)
		await stands())
	await step("and goes back", Callable(), func():
		controller.undo_move()
		await settle(3)
		await stands())
	await step("he strews caltrops", Callable(), func():
		await casts("caltrops", spot(5, 3), true))
	await step("one readies a Fire Blast for a cast", func():
		fresh(prometheus, spot(2, 1))
		put(him, spot(7, 1))
		for comb in combat.combatants:
			comb.reaction_used = false, func():
		var picker := ReadyPicker.new()
		picker.combat = combat
		picker.comb = prometheus
		picker.hud = combat.game_ui
		combat.game_ui.add_child(picker)
		picker._choose_move("fire_blast")
		picker._choose_trigger(Trigger.CASTS, {}))
	await step("another, a blow for whoever comes near", func():
		fresh(enfina, spot(4, 4)), func():
		var picker := ReadyPicker.new()
		picker.combat = combat
		picker.comb = enfina
		picker.hud = combat.game_ui
		combat.game_ui.add_child(picker)
		picker._choose_move("greatsword_attack")
		picker._choose_trigger(Trigger.ENTERS_REACH, {}))
	for i in 4:
		await step("turn %d ends, the other side's moves setting them off" % (i + 1), Callable(), func():
			await ends_turn())
	ok(who("alithia") == alithia, "everybody is still who they were")


func techniques():
	var enfina := who("enfina")
	var cyrus := who("cyrus")
	var prometheus := who("prometheus")
	var alithia := who("alithia")
	var him := striker()
	knows(prometheus, "fire_burst")
	combat.trial = TrialSpec.new(combat, {"equipped": TrialSpec.DEFAULTS.duplicate(), "points": TrialSpec.POINTS, "arena": true, "editing": false})
	var by_hers := func():
		put(him, spot(9, 2))
		put(cyrus, spot(9, 1))
		put(prometheus, spot(6, 3))
		put(alithia, spot(7, 1))
		combat.trial.run.points = TrialSpec.POINTS
		for comb in combat.combatants:
			comb.reaction_used = false
		fresh(enfina, spot(8, 2))
	for key in ["coordinate", "rally", "initiative"]:
		await step(TrialSpec.label(key), by_hers, func():
			combat.trial.begin(key)
			ok(combat.trial.aiming == key, "%s is aimed" % key, "%s: %s" % [combat.trial.reason(key), combat.trial.options(key).size()])
			var first: Vector2i = combat.trial.cells.keys()[0] if not combat.trial.cells.is_empty() else NOWHERE
			combat.trial.select(first)
			if combat.trial.aiming == key and not combat.trial.cells.is_empty():
				combat.trial.select(combat.trial.cells.keys()[0])
			await settle(2)
			await stands())
	await step("her turn ends", Callable(), func():
		await ends_turn())
	# A blow that would fell one of them, and Keep Fighting on the way.
	await step("one about to fall keeps fighting", func():
		combat.trial.run.points = TrialSpec.POINTS
		cyrus.hp = 1
		alithia.hp = 1
		prometheus.hp = 1, func():
		await ends_turn())


## What had been cast on the map, or in the last fight.
## Both cast on the map, as GroveMap.party_cast leaves them.
func carried_in():
	for spell in [["shrink", "prometheus", "cyrus"], ["elemental_ward", "alithia", "enfina"]]:
		var skill: SkillDefinition = SkillDatabase.skills[spell[0]]
		var ward: bool = spell[0] == "elemental_ward"
		Grove.map_bar(spell[0], spell[1], spell[2])["entry"] = {"stat": Damage.resistance_key(Damage.Type.FIRE) if ward else "size",
			"amount": 50 if ward else -1, "op": "add", "duration": Combat.HELD_BY_TETHER, "held_by_tether": true,
			"source_name": Campaign.display_name_of(spell[1]), "spell_gate": skill.spell_slot_level}


func carried_on():
	for spell in [["shrink", "prometheus", "cyrus"], ["elemental_ward", "alithia", "enfina"]]:
		var caster := who(spell[1])
		ok(Combat.holds_tether(caster) and caster.tether.skill == spell[0] and who(spell[2]).status_effects.any(func(entry): return entry.get("source_id", -1) == caster.id),
			"%s is held from the start, and on %s" % [spell[0], spell[2]], str(caster.get("tether", {}).get("skill")))
	var alithia := who("alithia")
	knows(alithia, "shared_burden")
	for i in 3:
		await step("turn %d ends" % (i + 1), Callable(), func():
			await ends_turn())
	await step("she takes up another's burden instead", func():
		fresh(alithia, spot(4, 2))
		put(who("cyrus"), spot(5, 2)), func():
		await casts("shared_burden", who("cyrus").position))
	for i in 2:
		await step("turn %d ends after it" % (i + 1), Callable(), func():
			await ends_turn())


func wind_prepared():
	var prometheus := who("prometheus")
	var him := striker()
	knows(prometheus, "wind_shot")
	await step("he prepares one", func():
		fresh(prometheus, spot(3, 2))
		put(him, spot(10, 2))
		prometheus.reaction_used = false, func():
		await combat.game_ui._confirm_wind({"comb": prometheus, "radius": 1, "aim": spot(9, 2)}, spot(13, 3))
		ok(combat.prepared(prometheus), "nobody is in the area yet, so it waits"))
	await step("and lets it go", Callable(), func():
		await combat.game_ui.open_ready_picker()
		ok(not combat.prepared(prometheus), "it waits no more"))
	await step("and prepares another", func():
		give_turn(prometheus)
		prometheus.reaction_used = false, func():
		await combat.game_ui._confirm_wind({"comb": prometheus, "radius": 1, "aim": spot(8, 2)}, spot(8, 2)))
	for i in 3:
		await step("turn %d ends" % (i + 1), Callable(), func():
			await ends_turn())


## --- What is one machine's own ---


## An All Knowing enemy knows what they could cast, not what a player is about to amplify: that is on one machine alone until it is cast.
func what_the_enemy_reads():
	log_line("======== what an enemy knows of a spell not cast yet ========")
	await open_fight(64)
	lay_the_field()
	var prometheus := who("prometheus")
	knows(prometheus, "fire_blast")
	knows(prometheus, "wildfire")
	prometheus["passives"] = load("res://data/subclasses/elemental_conductor.tres").passives.duplicate()
	prometheus["amplify"] = 0
	var plain: Dictionary = combat._ai_read_kit(prometheus, striker())
	prometheus["amplify"] = 2
	var more: float = combat.predict_hit(prometheus, striker(), SkillDatabase.skills.fire_blast).damage
	ok(combat._ai_read_kit(prometheus, striker()) == plain and prometheus.amplify == 2 and more > 0.0, "the same, whatever he has it set to", "%s, %s" % [plain, prometheus.amplify])
	await close_fight()
	log_line("")


## Two playing: each question is asked of whoever plays the one it is about, whatever else is up on this screen - on their own turn,
## and on an enemy's.
func whose_question():
	log_line("======== whose question it is ========")
	Coop.reset()
	Coop.join(Coop.KEYBOARD)
	Coop.join(0)
	await open_fight(64)
	lay_the_field()
	Campaign.controllers = {"prometheus": 1, "alithia": 1}
	var alithia := who("alithia")
	var prometheus := who("prometheus")
	var cyrus := who("cyrus")
	var him := striker()
	loses_contests(him)
	knows(alithia, "compel")
	knows(prometheus, "elemental_ward")
	put(alithia, spot(4, 1))
	put(prometheus, spot(4, 3))
	put(him, spot(9, 1))
	for turn_of in [alithia, him, cyrus]:
		asked.clear()
		give_turn(turn_of)
		Coop.focus = combat.player_of(turn_of) if turn_of.side == 0 else Coop.ANYONE
		var order: int = await combat._choose_order(alithia, him, SkillDatabase.skills.compel)
		ok(order == 0 and asked.size() == 1 and asked[0].begins_with("P2 "), "%s's turn: what Compel orders is asked of whoever plays Alithia" % turn_of.name, str(asked))
	asked.clear()
	Coop.focus = 0
	await combat._choose_element(prometheus, cyrus, SkillDatabase.skills.elemental_ward)
	ok(asked.size() == 1 and asked[0].begins_with("P2 "), "with the other player's menu up too", str(asked))
	# What he called up is his: it answers for itself on his screen.
	var hound: Dictionary = {}
	knows(prometheus, "kindled_hound")
	give_turn(prometheus)
	await combat.use_skill("kindled_hound", prometheus, spot(6, 3), false)
	for comb in combat.combatants:
		if comb.get("summoner", -1) == prometheus.id:
			hound = comb
	ok(not hound.is_empty() and combat.reaction_prompt._asked_of(hound) == 1, "and what the Hound could answer with is asked of him too", str(hound.get("name")))
	Campaign.controllers.clear()
	Coop.reset()
	await close_fight()
	log_line("")


## A question in the middle of a move, on this machine or waited for from the other (Net.decided): the move is not over, so the one
## whose turn it is can begin nothing else until it is answered - no other move, no walk, no lying down, no end to the turn.
func nothing_else_meanwhile():
	log_line("======== a question in the middle of a move, and nothing else begun ========")
	await open_fight(64)
	lay_the_field()
	var alithia := who("alithia")
	var cyrus := who("cyrus")
	var prometheus := who("prometheus")
	var him := striker()
	loses_contests(him)
	knows(alithia, "compel")
	knows(cyrus, "rapier")
	knows(prometheus, "dispel_magic")
	cyrus["passives"] = load("res://data/subclasses/skirmisher.tres").passives.duplicate()
	put(him, spot(9, 2))
	put(alithia, spot(5, 1))
	await meanwhile("what Compel orders", alithia, "compel", him.position, func(): return combat.reaction_prompt._waiting, func(): combat.reaction_prompt._choose(1))
	put(cyrus, spot(8, 2))
	await meanwhile("the step after a Rapier", cyrus, "rapier", him.position, func(): return controller.is_stepping(), func(): controller.stay_put())
	put(prometheus, spot(5, 3))
	await meanwhile("the gate Dispel Magic goes through", prometheus, "dispel_magic", him.position, func(): return combat.reaction_prompt._waiting, func(): combat.reaction_prompt._choose(0))
	await close_fight()
	log_line("")


func meanwhile(label: String, comb: Dictionary, key: String, at: Vector2i, asking: Callable, answer: Callable):
	fresh(comb, comb.position)
	var hud = combat.game_ui
	hud.refresh_action_buttons()
	await settle(2)
	var to_press := func(): return hud.action_buttons().filter(func(slot): return slot.icon != null and slot.is_visible_in_tree() and not slot.disabled)
	ok(not to_press.call().is_empty(), "%s: before it, there are moves to press" % label)
	left_open = true
	controller.set_selected_skill(key)
	controller.begin_target_selection()
	controller.confirm_skill_target(at)
	var until := Time.get_ticks_msec() + 15000
	while not asking.call() and Time.get_ticks_msec() < until:
		await get_tree().process_frame
	ok(asking.call(), "%s: it is asked" % label)
	await settle(2)
	var from: int = Net._history.size()
	var stood: Vector2i = comb.position
	var turn: int = combat.turn
	var open: Array = to_press.call()
	ok(open.is_empty(), "%s: no other move can be pressed" % label, str(open.map(func(slot): return slot.get_meta("skill_key", ""))))
	ok(not hud._press_hotkey(1) and not controller.is_skill_selected(), "%s: nor by its key" % label)
	controller.cancel_skill_selection(true)
	ok(not controller.toggle_prone(), "%s: no lying down" % label)
	# A click on open ground, as the board hears it.
	var click := InputEventMouseButton.new()
	click.button_index = MOUSE_BUTTON_LEFT
	click.pressed = false
	controller.find_path(stood + Vector2i(-2, 0))
	controller._unhandled_input(click)
	await settle(2)
	ok(comb.position == stood and controller.is_idle(), "%s: no walk" % label, str(comb.position - origin))
	hud._on_end_turn_button_pressed()
	await settle(2)
	ok(combat.turn == turn and is_same(combat.get_current_combatant(), comb), "%s: and no end to the turn" % label, "%d, %s" % [combat.turn, combat.get_current_combatant().name])
	ok(Net._history.size() == from, "%s: so the other machine is told of nothing in the middle of it" % label, str(Net._history.slice(from)))
	answer.call()
	left_open = false
	await stands()
	ok(comb.skill_used_this_turn and is_same(combat.get_current_combatant(), comb), "%s: answered, the move goes on to its end" % label)
	ok(controller.toggle_prone(), "%s: and the board is theirs again" % label)
