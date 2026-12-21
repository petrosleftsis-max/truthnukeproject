extends Node
## A probe, not a suite (the Evergrove pass, batch 6, 2026-12-18): fights played out with the AI on both sides, holding the danger
## view (Combat.threat_map, what holding Shift shows) to what the other side then does. As each turn of theirs begins, the view is
## taken as the player would see it; every blow of theirs in that turn that lands on one of the party is checked against it: on a
## tile it marked, or by a move over the whole field it named. A blow it did not foresee is a defect to fix, or a question for the
## designer. Apart, as the view leaves them out on purpose: a blow from somebody hidden as the turn began, one on somebody inside or
## riding another, who stands on no ground, and somebody else hurled or shoved into them (the view is where an attack can land, not
## where a body can). Reactions in the party's own turns are the orange edge's, not looked at here.
##
## And, as each turn of either side begins, the walk drawn is held to the walk taken ("Walks", below): the outline of how far they can
## walk, the dots of the route to a tile and where that walk would stop. The AI chooses its ground from the same outline and walks the
## same routes, so a tile the outline has and the walk does not reach is a plan of its that stops short.
##
## And, with nobody on the move, everybody's figure is on the tile the rules have them on ("Figures", below): a route is drawn from the
## figure, and a blow is aimed at the tile.
##
##   tests/run.sh dangerplay
##   MOT_DANGERPLAY=hired tests/run.sh dangerplay    (only the fights whose file names that)

var LOG_PATH := HarnessLog.path_for("dangerplay")
var _log: FileAccess
var _fail := 0

const FIGHTS := [
	"res://data/encounters/encounter_01_ambush.tres",
	"res://data/encounters/encounter_02_sappers.tres",
	"res://data/encounters/encounter_03_watcher.tres",
	"res://data/encounters/encounter_hired_blades.tres",
	"res://data/encounters/alchemist_den.tres",
	"res://data/encounters/summoner_den.tres",
	"res://data/encounters/encounter_bound_golem.tres",
	"res://data/encounters/sizes_big_and_small.tres",
	"res://data/encounters/sizes_colossus.tres",
	"res://data/encounters/two_floors.tres",
	"res://data/encounters/lab/lab_a_city.tres",
	"res://data/encounters/boss_erysichthon.tres",
	"res://data/encounters/level_64_showdown.tres",
]
const SEEDS := [7]
const MOST_ROUNDS := 10
const MOST_SECONDS := 90.0
const STUCK_SECONDS := 30.0
## As erysplay: the fight's pace is set again every turn, so the probe keeps the engine at least this fast.
const SPEED := 8.0

var _combat: Combat = null
## The view as the turn under way began: {"who", "name", "threat", "everywhere": ids, "hidden": ids, "from": tile, "walk": budget}.
var _view := {}
## Blows not foreseen, waiting for their move's name: a move is reported once it has landed ("action"), so each waits for the next
## report of its user's, or the turn's end ("?": a blow that was no move of theirs). [{"by", "into", "key", "example"}]
var _pending := []
## The fight's last lines, for what a blow was.
var _said: Array = []
## Blows the view did not foresee, by "who: move" -> {"count", "example"}; and the rest counted.
var _unforeseen := {}
var _apart := {}
var _blows := 0
var _turns := 0
## The fight being played, for an example.
var _fight_name := ""
## What the checks themselves took, given back to the fight's clock.
var _spent_ms := 0


func log_line(text: String):
	_log.store_line(text)
	_log.flush()


func _ready():
	_log = FileAccess.open(LOG_PATH, FileAccess.WRITE)
	get_tree().create_timer(1800.0, true, false, true).timeout.connect(func(): log_line("DID NOT FINISH"); get_tree().quit(2))
	await settle()
	var booted = get_tree().current_scene
	if booted != null:
		booted.queue_free()
		await settle()
	var only := OS.get_environment("MOT_DANGERPLAY")
	for path in FIGHTS:
		if only != "" and not path.get_file().contains(only):
			continue
		for fight_seed in SEEDS:
			var run: Dictionary = await play(path, fight_seed)
			log_line("%s, seed %d: %s after %d rounds; %d turns of theirs, %d blows on the party checked" % [
				path.get_file().get_basename(), fight_seed, run.why, run.rounds, run.turns, run.blows])
			if run.stuck != "":
				log_line("    stuck: %s" % run.stuck)
	log_line("")
	log_line("======== blows the danger view did not foresee ========")
	if _unforeseen.is_empty():
		log_line("  none")
	for key in _unforeseen:
		_fail += 1
		log_line("  FAIL  %s: %d times; for one, %s" % [key, _unforeseen[key].count, _unforeseen[key].example])
	log_line("")
	log_line("======== apart, as the view leaves them out on purpose ========")
	if _apart.is_empty():
		log_line("  none")
	for key in _apart:
		log_line("  %s: %d times; for one, %s" % [key, _apart[key].count, _apart[key].example])
	log_line("")
	log_line("======== walks that are not what was shown (%d tiles, at the start of %d turns) ========" % [_walk_tiles, _walk_turns])
	if _walk_odd.is_empty():
		log_line("  none")
	for key in _walk_odd:
		_fail += 1
		log_line("  FAIL  %s: %d tiles, in %d turns; for one, %s" % [key, _walk_odd[key].count, _walk_odd[key].turns.size(), _walk_odd[key].example])
	log_line("")
	log_line("======== figures not where the rules have them ========")
	if _misplaced.is_empty():
		log_line("  none")
	for key in _misplaced:
		_fail += 1
		log_line("  FAIL  %s: %d times; for one, %s" % [key, _misplaced[key].count, _misplaced[key].example])
	log_line("FAILURES: %d" % _fail)
	Engine.time_scale = 1.0
	get_tree().quit(0 if _fail == 0 else 1)


func settle(frames: int = 3):
	for i in frames:
		await get_tree().process_frame


func play(path: String, fight_seed: int) -> Dictionary:
	Campaign.reset()
	Campaign.asks_to_prepare = false
	_view = {}
	_pending = []
	_said = []
	_astray = {}
	_fight_name = path.get_file().get_basename()
	var encounter: EncounterDefinition = load(path).duplicate()
	encounter.set_meta("seed", fight_seed)
	Campaign.current_encounter = encounter
	var game = load("res://scenes/game.tscn").instantiate()
	get_tree().root.add_child(game)
	await settle(6)
	var combat: Combat = game.get_node("VisualCombat")
	_combat = combat
	combat.reaction_prompt = null
	var turns_were := _turns
	var blows_were := _blows
	combat.metric.connect(_noted)
	combat.update_information.connect(_heard)
	# After the controller, which the scene connects first and which sets up the walker and their movement.
	combat.turn_advanced.connect(_check_walks)
	_spent_ms = 0
	for comb in combat.combatants:
		_plays_itself(comb)
	if combat.deployment_active:
		combat.finish_deployment()
	await settle(2)
	for comb in combat.combatants:
		_plays_itself(comb)
	if combat.get_current_combatant().get("side", 1) == 0:
		combat._start_opening_ai_turn()
	var clock := Time.get_ticks_msec()
	var turn_was := -1
	var turn_since := Time.get_ticks_msec()
	var going := false
	var stuck := ""
	while is_instance_valid(combat) and float(Time.get_ticks_msec() - clock - _spent_ms) / 1000.0 < MOST_SECONDS \
			and combat.round_number <= MOST_ROUNDS and not combat.combat_over:
		if Engine.time_scale < SPEED:
			Engine.time_scale = SPEED
		if combat.round_number * 1000 + combat.turn != turn_was:
			turn_was = combat.round_number * 1000 + combat.turn
			turn_since = Time.get_ticks_msec()
		elif float(Time.get_ticks_msec() - turn_since) / 1000.0 > STUCK_SECONDS:
			var who: Dictionary = combat.get_current_combatant()
			stuck = "%s's turn (%s), player_turn %s, locked %s" % [who.get("name", "?"), who.get("ai_function", ""),
				combat.controller.player_turn, combat.controller.action_locked]
			break
		_check_figures()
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
		why = "the fight's end"
	elif combat.round_number > MOST_ROUNDS:
		why = "the rounds out"
	var rounds: int = combat.round_number if is_instance_valid(combat) else 0
	_settle_pending("?")
	_combat = null
	if is_instance_valid(combat) and combat.metric.is_connected(_noted):
		combat.metric.disconnect(_noted)
		combat.turn_advanced.disconnect(_check_walks)
	if is_instance_valid(game):
		game.queue_free()
	await settle(4)
	return {"why": why, "rounds": rounds, "turns": _turns - turns_were, "blows": _blows - blows_were, "stuck": stuck}


## The party plays itself, as erysplay has it.
func _plays_itself(comb: Dictionary):
	if comb.get("side", 1) != 0 or comb.has("object"):
		return
	comb["ai_controlled"] = true
	if comb.has("summoner"):
		return
	match comb.get("combatant_key", ""):
		"prometheus":
			comb["ai_function"] = "ai_caster"
		"alithia":
			comb["ai_function"] = "ai_healer"
		"cyrus":
			comb["ai_function"] = "ai_ranger"
		_:
			comb["ai_function"] = "ai_melee_rush"


func _heard(text: String):
	_said.append(text.strip_edges().replace("\n", " "))
	if _said.size() > 8:
		_said.pop_front()


## Each blow waiting on `id`'s move (all of them, for -1) is put down under it.
func _settle_pending(move: String, id: int = -1):
	var left := []
	for blow in _pending:
		if id != -1 and blow.by != id:
			left.append(blow)
			continue
		_note(blow.into, blow.key % move, blow.example)
	_pending = left


func _noted(event: String, data: Dictionary):
	if _combat == null:
		return
	match event:
		"turn":
			_settle_pending("?")
			var who: Dictionary = data.get("who", {})
			if who.get("side", 0) == Combat.Group.PLAYERS or who.has("object") or String(data.get("outcome", "")) == "lost":
				_view = {}
				return
			var began := Time.get_ticks_msec()
			var seen: Dictionary = _combat.threat_map(Combat.Group.PLAYERS)
			_spent_ms += Time.get_ticks_msec() - began
			var hidden := []
			for comb in _combat.combatants:
				if comb.get("alive", false) and comb.get("side", 0) != Combat.Group.PLAYERS and _combat.is_hidden(comb):
					hidden.append(comb.get("id", -1))
			_view = {"who": who.get("id", -1), "name": who.get("name", "?"), "threat": seen.get("threat", {}),
				"everywhere": seen.get("everywhere", []).map(func(one): return one.get("id", -1)), "hidden": hidden,
				"from": who.get("position", Vector2i.ZERO), "walk": _combat.movement_budget_of(who), "round": _combat.round_number}
			_turns += 1
		"action":
			var who: Dictionary = data.get("who", {})
			var skill = data.get("skill")
			_settle_pending(skill.name if skill is SkillDefinition else str(skill), who.get("id", -1))
		"damage":
			_check_blow(data)


func _check_blow(data: Dictionary):
	if _view.is_empty() or String(data.get("lingering", "")) != "":
		return
	var by: Dictionary = data.get("by", {})
	var target: Dictionary = data.get("target", {})
	if by.is_empty() or target.is_empty() or int(data.get("amount", 0)) + int(data.get("absorbed", 0)) <= 0:
		return
	if by.get("side", 0) == Combat.Group.PLAYERS or target.get("side", 1) != Combat.Group.PLAYERS or target.has("object") \
			or target.get("illusion", false):
		return
	_blows += 1
	if _view.everywhere.has(by.get("id", -1)):
		return
	var tiles: Array = Combat.tiles_of(target)
	for tile in tiles:
		if _view.threat.has(tile):
			return
	# "%s" is the move, filled in once it is known (_settle_pending).
	var who_key: String = String(by.get("name", "?")).replace("%", "%%") + ": %s"
	var gap: int = Combat.rect_gap(Combat.rect_of(by), Rect2i(target.position, Vector2i.ONE)) if target.has("position") else -1
	var started: Vector2i = _view.from
	var example := "round %d, %s's turn (begun on %s, %d to walk): %s hit %s on %s, %d tiles from where %s stands now" % [
		_view.round, _view.name, started, _view.walk, by.get("name", "?"), target.get("name", "?"), target.get("position", "?"), gap,
		by.get("name", "?")]
	example += "; the fight's last lines: " + " / ".join(_said.slice(maxi(_said.size() - 5, 0)))
	var into := _unforeseen
	if tiles.is_empty():
		into = _apart
		who_key = "on somebody inside or riding another (" + who_key + ")"
	elif _view.hidden.has(by.get("id", -1)):
		into = _apart
		who_key = "from somebody hidden as the turn began (" + who_key + ")"
	elif _said.slice(maxi(_said.size() - 4, 0)).any(func(line): return line.contains("] into [") and line.get_slice("] into [", 1).contains(target.get("name", "?"))):
		into = _apart
		who_key = "somebody else hurled or shoved into them (" + who_key + ")"
	_pending.append({"by": by.get("id", -1), "into": into, "key": who_key, "example": example})


func _note(into: Dictionary, key: String, example: String):
	if not into.has(key):
		into[key] = {"count": 0, "example": example, "turns": {}}
	into[key].count += 1
	into[key].turns[_walk_turns] = true


## --- Figures ---
##
## Asked every frame, and noted once it has held a few frames with nobody walking or waiting to be shown going: somebody whose
## figure's node is on another tile than theirs, and what the fight last said as it first was.
const FIGURE_FRAMES := 6

var _misplaced := {}
## Who is misplaced now, by id -> {"frames": held so far, "since": how it began}.
var _astray := {}


func _check_figures():
	var controller = _combat.controller
	if controller == null or _combat.combat_over:
		return
	for comb in _combat.combatants:
		var id: int = comb.get("id", -1)
		var sprite = comb.get("sprite")
		if not comb.get("alive", false) or comb.has("object") or comb.has("riding") or sprite == null or not is_instance_valid(sprite) \
				or _combat.still_to_go(comb) != Vector2.ZERO or controller.tile_map.local_to_map(sprite.position) == comb.position:
			_astray.erase(id)
			continue
		if not _astray.has(id):
			_astray[id] = {"frames": 0, "since": "%s, round %d, %s's turn%s: on %s, drawn on %s; the fight's last lines: %s" % [
				_fight_name, _combat.round_number, _combat.get_current_combatant().get("name", "?"), "" if controller.is_idle() else " (on the move)",
				comb.position, controller.tile_map.local_to_map(sprite.position), " / ".join(_said)]}
		if controller.is_idle():
			_astray[id].frames += 1
			if _astray[id].frames == FIGURE_FRAMES:
				_note(_misplaced, "%s" % comb.get("name", "?"), _astray[id].since)


## --- Walks: the outline, the dots and the walk ---
##
## As a turn begins, every tile within the outline of how far its walker can go, and a ring round it, is held to what the board would
## show and what a walk there would do: the outline (get_reachable_tiles, as _walk_reach_now asks it), the dots of the route drawn to it
## (find_path; solid while there is movement for it, as _draw_walk_path counts) and where the walk would stop (as move_on_path and
## _handle_step_arrival take it: short of what is only gone through, refused by Fear, the first step and then each next one only while
## there is movement for it). Nothing walks, and the route is put away after. Dots are drawn for the party alone.
const WALK_ROUNDS := 4
## Somebody walking by the rules of heights is asked about this many tiles at most: each is a search of its own.
const HEIGHT_TILES := 60

var _walk_odd := {}
var _walk_tiles := 0
var _walk_turns := 0


func _check_walks(comb: Dictionary):
	if _combat == null or not is_instance_valid(_combat) or comb.has("object") or comb.has("summoner") or comb.has("riding") \
			or not comb.get("alive", false) or _combat.round_number > WALK_ROUNDS:
		return
	var controller = _combat.controller
	if not is_same(_combat.get_current_combatant(), comb) or controller.movement <= 0:
		return
	var began := Time.get_ticks_msec()
	_walk_turns += 1
	var party: bool = comb.get("side", 1) == Combat.Group.PLAYERS
	var budget: int = controller.movement
	var heights: bool = controller._height_pathing(Combat.walking_class(comb), comb)
	var whose := "%s, walking by %s" % ["the party" if party else "the other side", "the rules of heights" if heights else "the grid"]
	var reach: Dictionary = controller.get_reachable_tiles(comb.position, _combat.terrain_class(comb), budget, comb)
	var asked := {}
	for tile in reach:
		asked[tile] = true
		if not heights:
			for step in [Vector2i.RIGHT, Vector2i.LEFT, Vector2i.UP, Vector2i.DOWN]:
				if controller.is_in_bounds(tile + step):
					asked[tile + step] = true
	asked.erase(comb.position)
	var tiles: Array = asked.keys()
	if heights and tiles.size() > HEIGHT_TILES:
		var every: int = ceili(float(tiles.size()) / HEIGHT_TILES)
		tiles = range(0, tiles.size(), every).map(func(i): return tiles[i])
	# What a step onto a tile costs, as the dots count it and as the walk pays it: alike for the whole of a turn's start.
	var dots := {}
	var paid := {}
	var cost_of := func(at: Vector2i) -> Array:
		if not dots.has(at):
			dots[at] = controller._step_cost(at)
			# Independently price the arrival including the shape actually assumed.
			var shape: Vector2i = _combat.shape_at(comb, at)
			var folded := _combat.can_squeeze(comb) and shape != Vector2i.ZERO and shape != controller._square_of(comb, comb.size)
			paid[at] = controller.get_tile_cost(at) * _combat.drag_cost(comb) * _combat.hem_cost(comb, at) * (2 if folded else 1)
		return [dots[at], paid[at]]
	for tile in tiles:
		_walk_tiles += 1
		controller.find_path(tile)
		var route: Array = Array(controller._path).map(func(point): return controller.tile_map.local_to_map(point))
		var outline: bool = reach.has(tile)
		if route.size() < 2 or route.back() != tile:
			if outline:
				_walk_note(whose, "the outline has the tile, and no route leads there", comb, tile, budget, route, reach, dots)
			continue
		var left := budget
		for i in range(1, route.size()):
			left -= cost_of.call(route[i])[0]
		var solid: bool = left >= 0
		controller._stop_short_of_illusions()
		var walk: Array = Array(controller._path).map(func(point): return controller.tile_map.local_to_map(point))
		var stops: Vector2i = comb.position
		if walk.size() >= 2 and controller.can_move_to(walk.back()) and cost_of.call(walk[1])[0] <= budget:
			var still := budget
			for i in range(1, walk.size()):
				if i > 1 and (still <= 0 or cost_of.call(walk[i])[1] > still):
					break
				still -= cost_of.call(walk[i])[1]
				stops = walk[i]
		if outline and stops != tile:
			_walk_note(whose, "the outline has the tile, and the walk stops short of it", comb, tile, budget, route, reach, dots)
		if not party:
			continue
		if solid and not outline:
			_walk_note(whose, "the dots are solid all the way, and the outline leaves the tile out", comb, tile, budget, route, reach, dots)
		if solid and stops != tile:
			_walk_note(whose, "the dots are solid all the way, and the walk stops short", comb, tile, budget, route, reach, dots)
	controller._path = PackedVector2Array()
	controller.queue_redraw()
	_spent_ms += Time.get_ticks_msec() - began


func _walk_note(whose: String, what: String, comb: Dictionary, tile: Vector2i, budget: int, route: Array, reach: Dictionary, dots: Dictionary):
	var steps := []
	var spent := 0
	for i in range(1, route.size()):
		spent += int(dots.get(route[i], 0))
		steps.append("%s %d" % [route[i], dots.get(route[i], 0)])
	_note(_walk_odd, "%s: %s" % [whose, what], "%s, round %d: %s from %s to %s with %d to spend; the outline gets there for %s, the route costs %d (%s)" % [
		_fight_name, _combat.round_number, comb.get("name", "?"), comb.position, tile, budget, str(reach.get(tile, "no price")), spent,
		", ".join(steps)])
