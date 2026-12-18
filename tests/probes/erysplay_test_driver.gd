extends Node
## A probe, not a suite (the Evergrove pass, batch 5, 2026-12-17): Erysichthon's fights played out with the AI on both sides,
## watching for what his rules say should never happen (docs/erysichthon.md) - a turn that never ends, a fight that never does,
## health above its most or below nothing, more drained than the floors allow, more than two spells held, more than three reactions
## a round, Starving past its most, a stagger bar past full, anything of his left behind once he has fallen or the fight is over, a
## phase, a lunge or his fall raised twice. It is no stand-in for a player and decides nothing: what it finds is a defect to fix, or a
## question for the designer.
##
## Every roll in his fights is as good as certain - every move's accuracy is 100 and a blow's damage has no spread - so a fight
## played from another seed is the same fight: the probe's first run played each stage's one fight eight times, the party lost it
## in twelve rounds each time and he never reached half his health. So each run starts him lower - a head start, taken off his
## health before the first turn through lose_hp, as a blow would, so his phases and his lunge come as they would - and answers his
## lunge's quick time one way or the other, to play out what comes later: the Gnawers, Famished, Insatiable (both at once from a
## quarter), Feast, his last lunge failed and dodged, his fall and the fight's end.
##
##   tests/run.sh erysplay

var LOG_PATH := HarnessLog.path_for("erysplay")
var _log: FileAccess
var _fail := 0

const FIGHTS := ["res://data/encounters/boss_erysichthon.tres", "res://data/encounters/lab/lab_c_erysichthon.tres"]
## Each run: its seed, his health as the fight begins (a share of his most), and the lunge's quick time (1 dodged, 0 failed).
const STARTS := [
	{"seed": 11, "health": 1.0, "dodge": 0},
	{"seed": 23, "health": 0.74, "dodge": 1},
	{"seed": 37, "health": 0.49, "dodge": 0},
	{"seed": 41, "health": 0.3, "dodge": 1},
	{"seed": 59, "health": 0.24, "dodge": 0},
	{"seed": 67, "health": 0.12, "dodge": 1},
	{"seed": 73, "health": 0.09, "dodge": 0},
	{"seed": 89, "health": 0.04, "dodge": 1},
]
const MOST_ROUNDS := 30
const MOST_SECONDS := 300.0
const STUCK_SECONDS := 45.0
## The fight's own pace is set again at every turn (Combat._pace_turn), so the probe keeps the engine at least this fast: the
## speed a fight joined under way is played through at (Net.CATCH_UP_SPEED), so one the game itself runs at.
const SPEED := 8.0

## What has gone wrong, each once (a message -> how many times it was seen), and what the fight raised (cue -> times).
var _wrong := {}
var _cues := {}
var _events := {}


func log_line(text: String):
	_log.store_line(text)
	_log.flush()


func _ready():
	_log = FileAccess.open(LOG_PATH, FileAccess.WRITE)
	get_tree().create_timer(5400.0, true, false, true).timeout.connect(func(): log_line("DID NOT FINISH"); get_tree().quit(2))
	await settle()
	var booted = get_tree().current_scene
	if booted != null:
		booted.queue_free()
		await settle()
	for path in FIGHTS:
		var encounter: EncounterDefinition = load(path)
		log_line("======== %s ========" % encounter.display_name)
		var wins := 0
		for start in STARTS:
			var run: Dictionary = await play(path, start)
			if run.won:
				wins += 1
			log_line("  seed %d, from %d%% of his health, the lunge %s: %s in %d rounds (%s); his phases %s; %s; torn %d, staggered %d, swallowed %d, feasts %d, lunges %d, spells devoured %d, trees come %d" % [
				start.seed, roundi(float(start.health) * 100.0), "dodged" if int(start.dodge) == 1 else "failed",
				"won" if run.won else "lost", run.rounds, run.why, run.phases, "he fell" if run.fell else "he stood", run.torn,
				run.staggered, run.swallowed, run.feasts, run.lunges, run.spells, run.trees])
			for message in run.wrong:
				_fail += 1
				log_line("    FAIL  %s (x%d)" % [message, run.wrong[message]])
		log_line("  the party won %d of %d" % [wins, STARTS.size()])
	log_line("FAILURES: %d" % _fail)
	QuickTime.answer = -1
	Engine.time_scale = 1.0
	get_tree().quit(0 if _fail == 0 else 1)


func settle(frames: int = 3):
	for i in frames:
		await get_tree().process_frame


func wrong(message: String):
	_wrong[message] = int(_wrong.get(message, 0)) + 1


func play(path: String, start: Dictionary) -> Dictionary:
	Campaign.reset()
	Campaign.asks_to_prepare = false
	_wrong = {}
	_cues = {}
	_events = {}
	QuickTime.answer = int(start.dodge)
	var encounter: EncounterDefinition = load(path).duplicate()
	encounter.set_meta("seed", int(start.seed))
	Campaign.current_encounter = encounter
	var game = load("res://scenes/game.tscn").instantiate()
	get_tree().root.add_child(game)
	await settle(6)
	var combat: Combat = game.get_node("VisualCombat")
	combat.reaction_prompt = null
	combat.metric.connect(_noted)
	for comb in combat.combatants:
		_plays_itself(comb)
	if combat.deployment_active:
		combat.finish_deployment()
	await settle(2)
	var him: Dictionary = {}
	for comb in combat.combatants:
		if comb.get("combatant_key", "") == "glutton":   # Erysichthon (data/enemies/glutton.tres)
			him = comb
	if him.is_empty():
		wrong("no Erysichthon on the stage")
	elif float(start.health) < 1.0:
		# The head start: what the party would have taken off him by now, as one blow.
		var wanted := maxi(ceili(combat.get_effective_stat(him, "max_hp") * float(start.health)), 1)
		if int(him.hp) > wanted:
			combat.lose_hp(him, int(him.hp) - wanted, -1)
			combat.update_combatants.emit(combat.combatants)
	if combat.get_current_combatant().get("side", 1) == 0:
		combat._start_opening_ai_turn()
	var clock := Time.get_ticks_msec()
	var turn_was := -1
	var turn_since := Time.get_ticks_msec()
	var going := false
	var gone_checked := false
	while is_instance_valid(combat) and float(Time.get_ticks_msec() - clock) / 1000.0 < MOST_SECONDS \
			and combat.round_number <= MOST_ROUNDS and not combat.combat_over:
		if Engine.time_scale < SPEED:
			Engine.time_scale = SPEED
		check(combat, him)
		if not him.is_empty() and not him.get("alive", false) and not gone_checked:
			# Fallen: a few frames for the falling, then nothing of his is left anywhere.
			await settle(4)
			if not is_instance_valid(combat):
				break
			check_gone(combat, him)
			gone_checked = true
		if combat.round_number * 1000 + combat.turn != turn_was:
			turn_was = combat.round_number * 1000 + combat.turn
			turn_since = Time.get_ticks_msec()
		elif float(Time.get_ticks_msec() - turn_since) / 1000.0 > STUCK_SECONDS:
			var who: Dictionary = combat.get_current_combatant()
			wrong("stuck on %s's turn (%s), player_turn %s, locked %s" % [who.get("name", "?"), who.get("ai_function", ""),
				combat.controller.player_turn, combat.controller.action_locked])
			break
		# With nobody at the keyboard, a turn the AI is not playing is handed on.
		if not going and combat.controller.player_turn and not combat.get_current_combatant().get("ai_controlled", false):
			going = true
			await combat.advance_turn()
			going = false
		await get_tree().process_frame
	var why := "the clock"
	if not is_instance_valid(combat):
		why = "the fight freed"
	elif combat.combat_over:
		why = "the fight ending"
	elif combat.round_number > MOST_ROUNDS:
		why = "the rounds running out"
		wrong("no end after %d rounds" % MOST_ROUNDS)
	if is_instance_valid(combat) and combat.combat_over:
		await settle(4)
		if is_instance_valid(combat):
			check_after(combat, him)
	var won := false
	var rounds := 0
	if is_instance_valid(combat):
		rounds = combat.round_number
		won = combat.combat_over and combat.lost_because == "" and combat.groups[Combat.Group.PLAYERS].size() > 0 \
			and combat.groups[Combat.Group.ENEMIES].is_empty()
	var phases := []
	for cue in _cues:
		if String(cue).begins_with("phase:"):
			phases.append(cue)
		if String(cue).begins_with("phase:") or String(cue).begins_with("fell:Erysichthon"):
			if int(_cues[cue]) > 1:
				wrong("%s raised %d times" % [cue, _cues[cue]])
	var fell: bool = not him.is_empty() and not him.get("alive", false)
	if fell and int(_cues.get("fell:Erysichthon", 0)) == 0:
		wrong("he fell, and fell:Erysichthon was never raised")
	if int(_events.get("lunge", 0)) > 1:
		wrong("lunged %d times" % _events.lunge)
	# A tenth of his health or under, standing, and his lunge never even due (with nobody to lunge at it is spent unseen).
	if not fell and not him.is_empty() and not him.get("lunged", false) and int(him.get("hp", 0)) > 0 \
			and float(him.hp) <= float(him.get("max_hp", 1)) * 0.1:
		wrong("at %d of %d health and his lunge never due" % [him.hp, him.max_hp])
	var run := {"won": won, "rounds": rounds, "why": why, "phases": phases, "wrong": _wrong.duplicate(), "fell": fell,
		"torn": int(_events.get("belly_broken", 0)), "staggered": int(_events.get("staggered", 0)),
		"swallowed": int(_events.get("swallowed", 0)), "feasts": int(_events.get("feast", 0)), "lunges": int(_events.get("lunge", 0)),
		"spells": int(_events.get("spell_devoured", 0)), "trees": int(_events.get("tree_came", 0))}
	if is_instance_valid(game):
		game.queue_free()
	await settle(4)
	return run


func _noted(event: String, data: Dictionary):
	_events[event] = int(_events.get(event, 0)) + 1
	if event == "cue":
		var what := String(data.get("what", ""))
		_cues[what] = int(_cues.get(what, 0)) + 1
	elif event == "action":
		var skill = data.get("skill")
		var named: String = String(skill.resource_path).get_file() if skill is Resource else str(skill)
		if named.begins_with("feast"):
			_events["feast"] = int(_events.get("feast", 0)) + 1
	elif event == "devoured" and String(data.get("kind", "")) == "spell":
		_events["spell_devoured"] = int(_events.get("spell_devoured", 0)) + 1
	elif event == "thing_came":
		_events["tree_came"] = int(_events.get("tree_came", 0)) + 1


## Every frame: what is so of everybody, by his rules.
func check(combat: Combat, him: Dictionary):
	for comb in combat.combatants:
		if comb.has("object") or not comb.has("stats"):
			continue
		var most: int = combat.get_effective_stat(comb, "max_hp")
		if comb.get("alive", false) and (int(comb.hp) > most or int(comb.hp) < 0):
			wrong("%s at %d of %d health" % [comb.name, comb.hp, most])
		if comb.get("side", 1) == 0 and not comb.has("summoner"):
			var whole: int = combat._undrained_most(comb)
			if most < ceili(whole * 0.25) - 1:
				wrong("%s drained to %d of %d, below a quarter" % [comb.name, most, whole])
			var held: Dictionary = comb.get("devoured_spells", {})
			for key in held:
				var by := combat.combatant_with_id(int(held[key]))
				if by.is_empty() or not by.get("alive", false):
					wrong("%s's %s held by somebody gone" % [comb.name, key])
	if him.is_empty() or not him.get("alive", false):
		return
	var spells := 0
	for comb in combat.combatants:
		for key in comb.get("devoured_spells", {}):
			if int(comb.devoured_spells[key]) == int(him.get("id", -1)):
				spells += 1
	if spells > 2:
		wrong("%d spells held at once" % spells)
	if combat.starving_bonus(him) > 1.0001:
		wrong("Starving at %.2f" % combat.starving_bonus(him))
	if int(him.get("reactions_spent", 0)) > int(him.get("reactions_per_round", 1)):
		wrong("%d reactions spent of %d" % [him.reactions_spent, him.reactions_per_round])
	if him.has("stagger_max") and float(him.get("stagger", 0.0)) > float(him.stagger_max) + 0.001:
		wrong("his stagger bar at %.1f of %.1f" % [float(him.stagger), float(him.stagger_max)])
	var belly: Dictionary = him.get("belly", {})
	if not belly.is_empty():
		var fed := float(belly.get("fed", 0.0))
		if int(belly.most) != ceili(fed - 0.001) and not (int(belly.most) == 0 and fed <= 0.0):
			wrong("belly most %d, fed %.2f" % [belly.most, fed])
		var index := int(belly.get("index", -1))
		if index >= 0 and index < him.get("parts_hp", []).size() and int(him.parts_hp[index]) > int(belly.most):
			wrong("belly at %d of most %d" % [him.parts_hp[index], belly.most])


## Once he has fallen: nobody inside him or on him, nothing held, everything back.
func check_gone(combat: Combat, him: Dictionary):
	for comb in combat.combatants:
		if comb == him:
			continue
		if comb.get("alive", false) and combat.is_inside(comb):
			wrong("%s still inside him after he fell" % comb.name)
		var riding = comb.get("riding", null)
		if riding != null and typeof(riding) == TYPE_DICTIONARY and riding == him and comb.get("alive", false):
			wrong("%s still riding him after he fell" % comb.name)
		for key in comb.get("devoured_spells", {}):
			if int(comb.devoured_spells[key]) == int(him.get("id", -1)):
				wrong("%s's %s not given back as he fell" % [comb.name, key])
		var drained: Dictionary = comb.get("drained", {})
		if comb.get("side", 1) == 0 and not drained.is_empty() and drained.values().any(func(amount): return int(amount) != 0):
			wrong("%s still drained %s after he fell" % [comb.name, drained])
	var belly: Dictionary = him.get("belly", {})
	if not belly.is_empty() and not belly.get("inside", []).is_empty():
		wrong("his belly still holds %d things after he fell" % belly.inside.size())


## Once the fight is over: what the party carries out is whole.
func check_after(combat: Combat, him: Dictionary):
	for comb in combat.combatants:
		if comb.get("side", 1) != 0 or comb.has("object") or comb.has("summoner") or not comb.has("stats"):
			continue
		var drained: Dictionary = comb.get("drained", {})
		if drained.values().any(func(amount): return int(amount) != 0):
			wrong("%s leaves the fight drained %s" % [comb.name, drained])
		if not comb.get("devoured_spells", {}).is_empty():
			wrong("%s leaves the fight with %s devoured" % [comb.name, comb.devoured_spells.keys()])
	if not him.is_empty() and not him.get("belly", {}).get("inside", []).is_empty():
		wrong("his belly holds %d things after the fight" % him.belly.inside.size())


func _plays_itself(comb: Dictionary):
	if comb.get("side", 1) != 0 or comb.has("object"):
		return
	comb["ai_controlled"] = true
	match comb.get("combatant_key", ""):
		"prometheus":
			comb["ai_function"] = "ai_caster"
		"alithia":
			comb["ai_function"] = "ai_healer"
		"cyrus":
			comb["ai_function"] = "ai_ranger"
		_:
			comb["ai_function"] = "ai_melee_rush"
