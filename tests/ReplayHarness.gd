extends "res://FieldHarness.gd"
## A fight played with the players' own controls, and then played again from what this machine says of it and nothing else: how it
## began (Campaign.net_state), its moves in order and what was answered in them (Net: _history, _answers_given) - as the other
## machine plays it, and as somebody does who comes into it later. After every step the two are the same, down to what each has left
## and the rolls still to come. With `heard`, a third time as a machine that joined, with what the host says of Campaign meanwhile put
## on: a move ahead of the fight there, far ahead of it, and late. One process and no sockets: `net` has two machines.
##
## `replayed` and `heard` share it. A script is a function of steps (step), and both_ways plays it.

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
## What the fight begins with on everybody stays, though the field is laid bare: what they were carrying.
var keeps_what_is_on_them := false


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
	if keeps_what_is_on_them:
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
	var refused: String = controller.refusal_at(at, controller.aim_subject_at(at))
	if refused != "":
		ok(false, "%s can be let go at %s" % [key, at - origin], refused)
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
