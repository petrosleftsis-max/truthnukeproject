extends "res://FieldHarness.gd"
## A fight played with the players' own controls, and then played again from what this machine says of it and nothing else: how it
## began (Campaign.net_state), its moves in order and what was answered in them (Net: _history, _answers_given) - as the other
## machine plays it, and as somebody does who comes into it later. After every step the two are the same, down to what each has left
## and the rolls still to come. Then on a machine that joined, with what the host says of Campaign meanwhile put on: a move ahead of the
## fight there, far ahead of it, and late. Then whose questions they are, two playing. One process and no sockets: `net` has two machines.
##
## A new thing a player chooses in a fight, or a move that asks something, goes into one of the scripts here - and one that spends
## anything of Campaign's into what_it_spends.

const Trigger := SkillDefinition.Trigger
const Grove := preload("res://campaign/Evergrove.gd")
const TrialSpec := preload("res://combat/EnfinaTrial.gd")
const SEED := 20261224

## Only what is seen of somebody, and what is one machine's own: how deep the next spell is to go, until it is cast (Combat.amplified_by).
const LOOKS := ["sprite", "amplify"]

## How the fight began here, its moves by step, everything answered, and how it stood after each step.
var begun := {}
var moves := {}
var answers := {}
var pictures := {}
var playing_again := false
## What the host says of Campaign as it stands after each step (Net._send_state), and the steps in order; and whether this is a machine
## that joined, hearing it.
var said := {}
var steps: Array = []
var hearing := false
## What was asked on this machine, by title, and what to answer next (0, the first, when nothing is said).
var asked: Array = []
var next_answers: Array = []
## Nothing is answered while this is on: a step of a test does it itself.
var left_open := false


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
	await both_ways("spells carried into the fight", 32, carried_in, carried_on)
	await both_ways("a Wind Shot prepared", 32, func(): Campaign.set_wind_trial(true), wind_prepared)
	await both_ways("what is spent in a fight", 32, with_something_to_spend, what_it_spends, true)
	await what_the_enemy_reads()
	await whose_question()
	await nothing_else_meanwhile()


## --- Played, and played again ---


func both_ways(title: String, level: int, before: Callable, script: Callable, heard := false):
	log_line("======== %s ========" % title)
	playing_again = false
	begun = {}
	moves.clear()
	pictures.clear()
	said.clear()
	steps.clear()
	await open_same(level, before)
	pictures["as it begins"] = picture()
	said["as it begins"] = from_the_host()
	moves["as it begins"] = Net._history.duplicate(true)
	await script.call()
	answers = Net._answers_given.duplicate(true)
	var said_here: Array = Net._history.duplicate(true)
	ok(said_here.all(func(move): return move.size() == 4 and Net.FIGHT_MOVES.has(move[2]) and Net.is_plain(move[3])), "%d moves said, each one the other machine takes" % said_here.size())
	await close_fight()
	playing_again = true
	asked.clear()
	await open_same(level, before)
	compare("as it begins")
	await script.call()
	ok(asked.is_empty(), "and nothing was asked the second time", str(asked))
	await close_fight()
	if heard:
		log_line("-- and on a machine that joined --")
		asked.clear()
		hearing = true
		join_up(true)
		await open_same(level, before)
		compare("as it begins")
		await script.call()
		ok(asked.is_empty(), "and nothing was asked there", str(asked))
		await close_fight()
		join_up(false)
		hearing = false
	playing_again = false
	log_line("")


## This machine as one that joined, with nobody at the other end: Net neither says anything nor looks for anything to do by itself.
func join_up(on: bool):
	Net.role = Net.Role.JOINER if on else Net.Role.NONE
	Net._seated = on
	Net.set_process(not on)


## Campaign as the host sends it (Net._send_state), over the wire as text would be.
func from_the_host() -> Dictionary:
	var state: Dictionary = Net._with_acks(Campaign.net_state())
	state["fight_at"] = Net._fight_stands_at()
	return str_to_var(var_to_str(state))


## What the host said after the step `label`, put on here.
func hears(label: String):
	Net._put_on_state(said[label].duplicate(true))


## The host's moves of the step `label`, each made here once the fight stands waiting for it.
func makes(label: String):
	Net._moves.append_array(moves[label].duplicate(true))
	var until := Time.get_ticks_msec() + 40000
	while not Net._moves.is_empty() and Time.get_ticks_msec() < until:
		Net._play_moves()
		await get_tree().process_frame
	ok(Net._moves.is_empty(), "%s: every move of it is made here" % label, str(Net._moves))
	Net._moves.clear()


func open_same(level: int, before: Callable):
	Campaign.reset()
	if not playing_again:
		Campaign.set_party(PARTY, level)
		Campaign.calendar_minutes = 720
		Campaign.set_weather("clear", 3)
		Campaign.current_map = "res://maps/crossroads_explore.tscn"
		Campaign.return_to_position = true
		var encounter: EncounterDefinition = load(WATCHER).duplicate()
		encounter.time_of_day = -1
		encounter.boss_reveal = false
		encounter.set_meta("seed", SEED)
		Campaign.current_encounter = encounter
		if before.is_valid():
			before.call()
		# As it is sent when a fight begins (Net.scene_changing), over the wire as text would be.
		begun = str_to_var(var_to_str(Campaign.net_state()))
	else:
		Campaign.apply(begun)
	game = load("res://scenes/game.tscn").instantiate()
	get_tree().root.add_child(game)
	await settle(6)
	combat = game.get_node("VisualCombat")
	controller = game.get_node("Controller")
	tile_map = game.get_node("Terrain").get_node("TileMap")
	if playing_again:
		Net._known_answers = answers.duplicate(true)
	if hearing:
		# Its turns counted here: Net would tell the host of each.
		combat.turn_advanced.disconnect(Net._on_turn_advanced)
		combat.turn_advanced.connect(func(_comb): Net.fight_turn += 1)
		await makes("as it begins")
	if combat.deployment_active:
		combat.finish_deployment()
		await settle(2)
	for comb in combat.combatants:
		comb.reaction_used = true
		if comb.has("stats"):
			comb.hp = 900
			comb.max_hp = 900
	combat.weather = {}
	combat.lying = {}
	var on_them := {}
	if before == carried_in:
		for comb in combat.combatants:
			on_them[comb.id] = comb.get("status_effects", []).duplicate()
	ok(lay_the_field(), "a bare field")
	for comb in combat.combatants:
		if on_them.has(comb.id):
			comb.status_effects = on_them[comb.id]


## One step of a script: `staging` sets the board, both times. `acting` is played here the first time, with the player's own
## controls; the second, what was said of it is made instead.
func step(label: String, staging: Callable, acting: Callable):
	await stands()
	if staging.is_valid():
		staging.call()
	if not playing_again:
		var from: int = Net._history.size()
		await acting.call()
		await stands()
		moves[label] = Net._history.slice(from).duplicate(true)
		pictures[label] = picture()
		said[label] = from_the_host()
		steps.append(label)
		ok(not moves[label].is_empty(), "%s: %s" % [label, ", ".join(moves[label].map(func(move): return move[2]))])
		return
	if hearing:
		var at := steps.find(label)
		# The host is done with the whole fight, as for somebody who comes into it late; then done with this step alone.
		hears(steps.back())
		hears(label)
		await makes(label)
		await stands()
		compare(label)
		# What it said before this move comes only now; then what it says standing where this one stands.
		hears(steps[at - 1] if at > 0 else "as it begins")
		compare_again(label, "with what the host said a move ago")
		ok(Net._fight_stands_at() == said[label].fight_at, "%s: both fights stand at the same move" % label, "%s, the host's %s" % [Net._fight_stands_at(), said[label].fight_at])
		hears(label)
		compare_again(label, "with what it says now")
		return
	for move in moves[label]:
		await stands()
		if move[2] == "let_go" and move[3][2] == true:
			continue
		if combat.get_current_combatant().get("id", -1) != move[1]:
			ok(false, "%s: it is the turn of whoever moved" % label, "%s, not %d" % [combat.get_current_combatant().get("name"), move[1]])
			return
		Net._replaying = true
		await Net._make(combat, move[2], move[3])
		Net._replaying = false
	await stands()
	compare(label)


## Until the fight stands waiting for a player's move, as the other machine's moves wait for it (Net._play_moves).
func stands():
	var until := Time.get_ticks_msec() + 40000
	var still := 0
	while Time.get_ticks_msec() < until:
		await get_tree().process_frame
		if combat == null or combat.combat_over:
			return
		var waiting: bool = controller.player_turn and controller.is_idle() and not controller.action_locked and not combat.cards_playing \
			and not combat.reaction_prompt.is_asking() and not controller.is_stepping() and (combat.trial == null or not combat.trial.busy)
		still = still + 1 if waiting else 0
		if still >= 3:
			return
	ok(false, "the fight stands waiting", "%s's turn, player %s, idle %s, locked %s" % [combat.get_current_combatant().get("name"), controller.player_turn, controller.is_idle(), controller.action_locked])


## Whatever is asked of the player here is answered: with what the script says next, else the first there is.
func _process(_delta):
	if left_open or combat == null or not is_instance_valid(combat):
		return
	var prompt = combat.reaction_prompt
	if prompt != null and is_instance_valid(prompt) and prompt._waiting:
		asked.append(prompt.get_node("Panel/VBox/Title").text)
		var at: int = next_answers.pop_front() if not next_answers.is_empty() else 0
		if at < 0:
			prompt._answer_with(false)
		else:
			prompt._choose(at)
	if controller != null and controller.is_stepping():
		asked.append("step")
		controller.step_to(controller._step_tiles.back())
	for picker in get_tree().root.find_children("*", "TechniquePicker", true, false):
		if not picker._closed and picker.is_inside_tree():
			asked.append("technique")
			picker._finish(next_answers.pop_front() if not next_answers.is_empty() else 0)


## --- How a fight stands, to the last thing in it ---


func picture() -> Dictionary:
	var found := {"the rolls to come": str(combat.rng.state), "whose turn": "%d, round %d, turn %d" % [combat.current_combatant, combat.round_number, combat.turn],
		"the order": str(combat.turn_queue), "movement": str(controller.movement), "what is carried": told(Campaign.evergrove, 0),
		"the bags": told(PARTY.map(func(key): return Campaign.inventory_of(key)), 0), "how many of each": told(Campaign.stacks, 0),
		"the gold": str(Campaign.gold), "the flags": told(Campaign.flags, 0)}
	for line in combat.fight_state().split("\n"):
		found["the check: " + line.get_slice(" ", 0) + " " + line.get_slice(" ", 1)] = line
	for i in combat.zones.size():
		found["zone %d" % i] = told(combat.zones[i], 0)
	if combat.trial != null:
		found["the techniques"] = told([combat.trial.run, combat.trial.moved, combat.trial.owes], 0)
	for comb in combat.combatants:
		for key in comb:
			if not LOOKS.has(key):
				found["%s (%d) %s" % [comb.get("name", "?"), comb.get("id", -1), key]] = told(comb[key], 0)
	return found


## Something as text, the same for the same on another machine: a resource by its file, somebody by their id.
func told(value, deep: int) -> String:
	if value is Object:
		if not is_instance_valid(value):
			return "gone"
		if value is Resource and value.resource_path != "":
			return value.resource_path.get_file()
		return value.get("name") if value is Resource and value.get("name") != null else value.get_class()
	if value is Dictionary:
		if deep > 0 and value.has("combatant_key") and value.has("id"):
			return "#%d" % value.id
		if deep > 5:
			return "..."
		var parts := []
		for key in value:
			parts.append("%s: %s" % [told(key, deep + 1), told(value[key], deep + 1)])
		parts.sort()
		return "{%s}" % ", ".join(parts)
	if value is Array:
		return "[%s]" % ", ".join(value.map(func(each): return told(each, deep + 1)))
	return "%.4f" % value if value is float else str(value)


func compare(label: String):
	compare_again(label, "")


func compare_again(label: String, when: String):
	var then: Dictionary = pictures[label]
	var now := picture()
	var apart := []
	for key in then:
		if now.get(key, "nothing") != then[key]:
			apart.append("%s: %s -> %s" % [key, then[key].left(160), str(now.get(key, "nothing")).left(160)])
	for key in now:
		if not then.has(key):
			apart.append("%s: nothing -> %s" % [key, now[key].left(160)])
	ok(apart.is_empty(), "%s: the same fight%s, %d things of it" % [label, " " + when if when != "" else "", then.size()], "\n        ".join(apart.slice(0, 12)))


## --- What a player does, by their own controls ---


func casts(key: String, at: Vector2i, secondary := false, to := NOWHERE):
	controller.set_selected_skill(key, secondary)
	controller.begin_target_selection()
	await controller.confirm_skill_target(at)
	if to != NOWHERE:
		await controller.confirm_skill_target(to)
	await stands()


func ends_turn():
	combat.game_ui._on_end_turn_button_pressed()
	await settle(2)
	await stands()


func striker() -> Dictionary:
	return who("barbarian")


func knows(comb: Dictionary, key: String):
	if not comb.skill_list.has(key):
		comb.skill_list.append(key)
	var gate: int = SkillDatabase.skills[key].spell_slot_level
	if gate > 0:
		while comb.spell_slots.size() <= gate + 3:
			comb.spell_slots.append(0)
		for deeper in range(gate, comb.spell_slots.size()):
			comb.spell_slots[deeper] = 9


func fresh(comb: Dictionary, tile: Vector2i):
	put(comb, tile)
	give_turn(comb)
	controller.movement = int(combat.get_effective_stat(comb, "movement"))


func loses_contests(comb: Dictionary):
	for stat in comb.stats:
		comb.stats[stat] = 1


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


## What a fight takes out of the bags and the purse, and the spells that last on past it.
func with_something_to_spend():
	Campaign.gold = 100
	Campaign.set_inventory("cyrus", ["cure_potion", "cure_potion", "small_bomb", "small_bomb"])
	Campaign.set_inventory("enfina", ["cure_potion"])


func what_it_spends():
	var cyrus := who("cyrus")
	var enfina := who("enfina")
	var alithia := who("alithia")
	var prometheus := who("prometheus")
	var him := striker()
	var others: Array = foes().filter(func(foe): return not is_same(foe, him))
	ok(others.size() >= 2, "two more of the other side to buy off", str(others.map(func(foe): return foe.name)))
	for comb in [cyrus, alithia]:
		knows(comb, "bribe")
	knows(alithia, "detect_magic")
	knows(prometheus, "invisibility")
	# A menu open there all the while the host pays: what the moves spend is not the menu's doing, and is never sent as if it were.
	var menu := Node.new()
	menu.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(menu)
	if hearing:
		MenuPause.hold(menu)
		ok(Net._menu_open, "a menu is open on this machine")
	await step("he drinks a potion", func():
		fresh(cyrus, spot(2, 2))
		put(him, spot(16, 5))
		cyrus.hp = 300, func():
		await casts("cure_potion", cyrus.position))
	await step("somebody is bought off", func():
		fresh(alithia, spot(5, 2))
		put(others[0], spot(7, 2))
		others[0]["bribe_price"] = 60, func():
		await casts("bribe", others[0].position, true))
	ok(others[0].get("taken", "") == "bought", "and is gone", str(others[0].get("taken")))
	if hearing:
		MenuPause.release(menu)
		ok(Net._changes_out.is_empty(), "the menu shut, nothing is sent: it changed nothing", str(Net._changes_out))
		Net._changes_out.clear()
		Net._change_base.clear()
	menu.queue_free()
	await step("she looks for magic", func():
		fresh(alithia, spot(5, 2)), func():
		await casts("detect_magic", alithia.position))
	await step("he turns the other unseen", func():
		fresh(prometheus, spot(4, 3))
		put(enfina, spot(6, 3)), func():
		await casts("invisibility", enfina.position))
	for i in 5:
		await step("turn %d ends" % (i + 1), Callable(), func():
			await ends_turn())
	ok(alithia.status_effects.any(func(entry): return entry.has("shared_uid")), "she sees magic still, a round on")
	# Whoever has not blown himself up meanwhile, as a Bomber will.
	var left: Array = others.filter(func(foe): return foe.get("alive", false) and not foe.has("taken") and not combat.is_hidden(foe))
	ok(not left.is_empty(), "one more is still there", str(others.map(func(foe): return [foe.name, foe.get("alive"), foe.get("taken")])))
	await step("and one more is bought, with what is left", func():
		fresh(cyrus, spot(2, 2))
		put(left[0], spot(4, 2))
		left[0]["bribe_price"] = 40, func():
		await casts("bribe", left[0].position, true))
	ok(left[0].get("taken", "") == "bought" and Campaign.gold == 0, "gone too, and the purse is empty", "%s, %d" % [left[0].get("taken"), Campaign.gold])
	if not hearing:
		return
	# What something else gives on the host's side, a quest's reward: put on where both stand at the same move, and only there.
	var given: Dictionary = said[steps.back()].duplicate(true)
	given.gold = 30
	given.flags["a_quest_paid"] = true
	given.inventories.enfina[1] = "medicine"
	controller.action_locked = true
	Net._put_on_state(given.duplicate(true))
	ok(Campaign.gold == 0 and not Campaign.flag("a_quest_paid"), "in the middle of something, what the host was given waits", str(Campaign.gold))
	controller.action_locked = false
	var ahead: Dictionary = given.duplicate(true)
	ahead.fight_at[1] += 1
	Net._put_on_state(ahead)
	ok(Campaign.gold == 0, "a move ahead of here, it waits too", str(Campaign.gold))
	Net._put_on_state(given.duplicate(true))
	ok(Campaign.gold == 30 and Campaign.flag("a_quest_paid") and Campaign.inventory_of("enfina")[1] == "medicine", "both waiting for the same move, it is here as well",
		"%d, %s, %s" % [Campaign.gold, Campaign.flag("a_quest_paid"), Campaign.inventory_of("enfina")])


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
