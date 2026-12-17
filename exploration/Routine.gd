@tool
@icon("res://art/editor_icons/objective.svg")
extends Node2D
class_name Routine
## What somebody does, step by step (the designer's Evergrove pass, 2026-12-17, brief section 3: "expressive authoring capabilities,
## not ... the actual behaviours or placement"; PROPOSAL; `docs/creatures.md`). Put it under an Inhabitant or a Guard, and RoutineSteps
## under it, in order: each is a place to go (where the step stands) and what is done there - a pose held, a line said, a door or a
## lamp used, a flag set, a flag or the others waited for, a while spent. Several routines under one creature: the first whose When
## holds is followed, so the story changes what they do (a routine By Flag after the chapel); a performance wanted comes before all
## of them. With none holding, they stand where they are.
##
## A routine with a Performance name is a scene played out: every routine of that name, whoever's, begins together - once its When
## holds, or from a conversation (`do Actors.perform("name")`) - plays through once, holding the party and taking the view to it
## (Holds The Party), and sets its Done Flag ("performed:<name>" by default) when the last of them ends, so it is not played again.
## A step that starts a fight ends the performance there.
##
## A Guard's routine is his beat: the watch's suspicions and errands still take him off it, and he comes back to the step he was at.
## Nothing here is rolled, and nothing is saved but the flags it reads and sets.

## Reached by its path, never its class name: a class the editor has not scanned yet (a game run from the Project Manager after a
## pull) is unknown to every script that names it, and to itself, and the script naming it does not compile (tried 2026-12-17).
const SCRIPT_PATH := "res://exploration/Routine.gd"
const RoutineStepScript := preload("res://exploration/RoutineStep.gd")

const GROUP := &"routines"
## How often a creature asks which of its routines to follow, seconds.
const ASK_EVERY := 0.25
## Every part of the day (Light.Hour, a bit each).
const ALL_HOURS := 15

@export_group("When")
## Followed only once this flag is set (and By Clue, By Fight, By Quest, all that are filled in). None filled in: always.
@export var by_flag: String = ""
@export var by_clue: String = ""
@export_file("*.tres") var by_fight: String = ""
## A quest over: "quest_key", or "quest_key:ending".
@export var by_quest: String = ""
## No longer followed once this flag is set.
@export var until_flag: String = ""
## Followed only in these parts of the day (all of them: whenever).
@export_flags("By Day", "At Dusk", "At Night", "At Dawn") var hours: int = ALL_HOURS
@export_group("Playing")
## Round and round, from its last step back to its first; off, once through, and they stay at the last step.
@export var loops: bool = true:
	set(value):
		loops = value
		queue_redraw()
## A name shared by the routines of one scene played out (see above). Empty: an everyday routine.
@export var performance: String = "":
	set(value):
		performance = value
		queue_redraw()
## While a performance plays, the party (and the guards not in it) are held and the view is on the performers.
@export var holds_the_party: bool = true
## Set once a performance is over. Empty: "performed:<performance>".
@export var done_flag: String = ""
@export_group("")

enum Phase { GOING, MEETING, WAITING, STAYING, DONE }

## The step it is at, among its RoutineStep children; -1 before it begins.
var index := -1
var phase: Phase = Phase.GOING
var _left := 0.0
## Begun, and come to its end (a routine that does not loop, or a performance played through).
var started := false
var finished := false
## A performance: called by a conversation (`do Actors.perform(...)`), and played through on this map already.
var called := false
var played := false
## For a suite: the names of the steps arrived at, in order.
var arrived_at: Array = []

## A performance being played -> {"scene", "focus"}: the map it is played on, and what the view follows.
static var _stages := {}
static var _hold_frame := -1
static var _hold := false


func _ready():
	if Engine.is_editor_hint():
		queue_redraw()
		return
	add_to_group(GROUP)
	# Its steps stay where they were placed on the map, whoever it is under walks about.
	var placed := global_transform
	top_level = true
	global_transform = placed


## --- When it is followed ---


func has_conditions() -> bool:
	return by_flag != "" or by_clue != "" or by_fight != "" or by_quest != ""


## Whether its When holds (with none, always) and its Until Flag is not set.
func is_so() -> bool:
	if until_flag != "" and Campaign.flag(until_flag):
		return false
	if hours != ALL_HOURS and not (hours & (1 << int(Campaign.time_of_day))):
		return false
	if not has_conditions():
		return true
	return QuestPart.conditions_met(by_flag, by_clue, "", by_fight, by_quest)


func is_performance() -> bool:
	return performance != ""


func the_done_flag() -> String:
	return done_flag if done_flag != "" else "performed:" + performance


## Whether its creature should be following it now.
func wanted() -> bool:
	if not is_performance():
		return is_so()
	if started and not finished:
		return true
	if played or Campaign.flag(the_done_flag()):
		return false
	if not called and not has_conditions():
		return false
	return called or is_so()


## Whether it is a performance being played out now.
func is_performing() -> bool:
	return is_performance() and started and not finished


## Whether its creature is following it.
func is_followed() -> bool:
	var who := get_parent()
	return who != null and who.get("current_routine") == self


## Whether its creature is there to play it: on the map, not knocked out, not beaten or away (Inhabitant.can_perform). Being out of
## the party's sight is no matter (HiddenPlaces hides whoever stands where the party has not been).
func can_be_played() -> bool:
	var who := get_parent()
	if who == null or not who.is_inside_tree():
		return false
	if who.get("knocked_out") == true:
		return false
	return who.can_perform() if who.has_method("can_perform") else true


static func _is_routine(node) -> bool:
	return node != null and node.get_script() != null and node.get_script().resource_path == SCRIPT_PATH


## The routine `body` should follow now, among its own: a performance wanted first, else the first whose When holds; null for none.
static func chosen_for(body: Node) -> Node:
	var first = null
	for child in body.get_children():
		if not _is_routine(child) or not child.wanted():
			continue
		if child.is_performance():
			return child
		if first == null:
			first = child
	return first


## --- Following it ---


func steps() -> Array:
	return get_children().filter(func(child): return child is RoutineStepScript)


func current_step() -> RoutineStepScript:
	var all := steps()
	return all[index] if index >= 0 and index < all.size() else null


## Where it is taking its creature now: the step it is at, or null.
func going_to() -> Variant:
	var step := current_step()
	if step == null or not step.go_here:
		return null
	return step.global_position


## Whether its creature is walking to a step now (else standing at one, or done).
func walking() -> bool:
	return started and not finished and phase == Phase.GOING and going_to() != null


## Where its steps stand, in order: the beat it walks, as a Guard's patrol is drawn and read.
func points() -> Array:
	var places: Array = []
	for step in steps():
		if step.go_here and step.applies():
			places.append(step.global_position)
	return places


## Its creature is back at the step it was at, from whatever took them away (a guard's errand): its pose taken up again. Nothing
## done on arriving is done twice.
func resume(body: Node):
	var step := current_step()
	if step != null and started and not finished and phase != Phase.GOING:
		body.routine_pose(step.pose)
		_keep_facing(body, step)


## Begins it from its first step that applies.
func begin(body: Node):
	started = true
	finished = false
	phase = Phase.GOING
	_left = 0.0
	index = _next_applying(-1)
	if is_performance():
		_performance_begins(body)
	if index < 0:
		_finish(body)


## Left for another routine: nothing of it is kept on its creature.
func let_go(body: Node):
	body.routine_pose(&"")
	if body.has_method("routine_hide"):
		body.routine_hide(false)


## One frame of it, for `body` (its Inhabitant or Guard, free to follow it now).
func advance(body: Node, delta: float):
	if not started or finished:
		return
	var step := current_step()
	if step == null:
		_next_step(body)
		return
	match phase:
		Phase.GOING:
			if step.go_here and not body.routine_walk(step.global_position, step.pace, delta):
				_keep_the_stage()
				return
			_arrive(body, step)
		Phase.MEETING:
			_keep_facing(body, step)
			if _meeting_held(step.meets):
				_release_meeting(step.meets)
		Phase.WAITING:
			_keep_facing(body, step)
			if step.waits_for_flag == "" or Campaign.flag(step.waits_for_flag):
				phase = Phase.STAYING
		Phase.STAYING:
			_keep_facing(body, step)
			_left -= delta
			if _left <= 0.0:
				_next_step(body)
	_keep_the_stage()


func _arrive(body: Node, step: RoutineStepScript):
	arrived_at.append(String(step.name))
	_left = step.seconds
	body.routine_pose(step.pose)
	_keep_facing(body, step)
	if step.says != "":
		body.routine_say(step.says)
		if step.heard_flag != "" and _within_earshot(body, step) and not Net.follows():
			Campaign.set_flag(step.heard_flag)
	if step.uses != NodePath():
		_use(body, step)
	if step.sound != null:
		if DisplayServer.get_name() != "headless":
			GameSounds._start_at(step.sound, body.global_position, 0.0)
	elif step.sound_slot != &"":
		MapFeel.sound(step.sound_slot, -6.0, 1.0, body.global_position)
	if step.sets_flag != "" and not Net.follows():
		Campaign.set_flag(step.sets_flag)
	if step.meets != "":
		phase = Phase.MEETING
	elif step.waits_for_flag != "":
		phase = Phase.WAITING
	else:
		phase = Phase.STAYING
	if phase == Phase.MEETING and _meeting_held(step.meets):
		_release_meeting(step.meets)
	if step.out_of_sight_here and body.has_method("routine_hide"):
		body.routine_hide(true)
	if step.starts_fight and body.has_method("routine_fight"):
		# Leaving the map ends the performance: it is not played again on coming back.
		if is_performing():
			_performance_over()
		body.routine_fight()


func _next_step(body: Node):
	var next := _next_applying(index)
	if next < 0 and loops and not is_performance():
		next = _next_applying(-1)
	if next < 0:
		_finish(body)
		return
	body.routine_pose(&"")
	if body.has_method("routine_hide"):
		body.routine_hide(false)
	index = next
	phase = Phase.GOING


## The first step after `after` whose flags let it be done, or -1.
func _next_applying(after: int) -> int:
	var all := steps()
	for i in range(after + 1, all.size()):
		if all[i].applies():
			return i
	return -1


func _finish(body: Node):
	finished = true
	phase = Phase.DONE
	if is_performance():
		played = true
		_performance_check()


func _keep_facing(body: Node, step: RoutineStepScript):
	if step.faces_the_party:
		var scene = body.routine_scene()
		if scene != null:
			body.routine_face(scene.party_position())
	elif step.face != NodePath():
		var thing := step.get_node_or_null(step.face)
		if thing is Node2D:
			body.routine_face(thing.global_position)


func _within_earshot(body: Node, step: RoutineStepScript) -> bool:
	if step.heard_within_tiles <= 0.0:
		return true
	var scene = body.routine_scene()
	return scene != null and scene.party_position().distance_to(body.global_position) <= Grid.tiles(step.heard_within_tiles)


## Uses what the step names: a door opened or shut, a lamp or a light lit or put out, an animation played or stopped.
func _use(body: Node, step: RoutineStepScript):
	var thing := step.get_node_or_null(step.uses)
	if thing == null:
		push_warning("RoutineStep '%s': Uses names nothing (%s)." % [step.name, step.uses])
		return
	var scene = body.routine_scene()
	var watch = scene.get("stealth") if scene != null else null
	if thing.has_method("used_by_routine"):
		thing.used_by_routine(body, step.use_as)
	elif thing is StealthDoor:
		var open: bool = not thing.is_open if step.use_as == RoutineStepScript.UseAs.TOGGLE else step.use_as == RoutineStepScript.UseAs.ON
		if thing.broken or thing.leads_elsewhere:
			return
		if watch != null:
			watch.set_door(thing, open, false, body)
		else:
			thing.set_open(open)
			if scene != null and scene.has_method("set_tile_shut") and scene.get("_tile_map") != null:
				var tile_map: TileMap = scene._tile_map
				scene.set_tile_shut(tile_map.local_to_map(tile_map.to_local(thing.global_position)), not thing.passable())
		GameSounds.play_at(&"mechanism_opened", thing.global_position)
	elif thing is Lamp:
		var lit: bool = not thing.lit if step.use_as == RoutineStepScript.UseAs.TOGGLE else step.use_as == RoutineStepScript.UseAs.ON
		thing.set_lit(lit)
		_relight(scene, watch)
	elif thing is LightSource:
		thing.lit = not thing.lit if step.use_as == RoutineStepScript.UseAs.TOGGLE else step.use_as == RoutineStepScript.UseAs.ON
		_relight(scene, watch)
	elif thing is AnimationPlayer:
		var playing: bool = not thing.is_playing() if step.use_as == RoutineStepScript.UseAs.TOGGLE else step.use_as == RoutineStepScript.UseAs.ON
		if playing and step.use_animation != &"" and thing.has_animation(step.use_animation):
			thing.play(step.use_animation)
		elif not playing:
			thing.stop()
	else:
		push_warning("RoutineStep '%s': '%s' is nothing a routine knows how to use." % [step.name, thing.name])


func _relight(scene: Node, watch):
	if watch != null and watch.has_method("_relight"):
		watch._relight()
	elif scene != null and scene.has_method("relight_map"):
		scene.relight_map()


## --- Meetings ---


## Whether everybody whose routine has a step called `name` (one they follow, or are about to, unfinished) is at it.
func _meeting_held(name: String) -> bool:
	for routine in get_tree().get_nodes_in_group(GROUP):
		if routine.finished or not routine._is_chosen():
			continue
		if not routine.steps().any(func(step): return step.meets == name and step.applies()):
			continue
		var at: RoutineStepScript = routine.current_step()
		if not routine.started or routine.phase != Phase.MEETING or at == null or at.meets != name:
			return false
	return true


## Whether its creature follows it, or will as soon as it next asks (a meeting waits for them too).
func _is_chosen() -> bool:
	if is_followed():
		return true
	var who := get_parent()
	return who != null and can_be_played() and chosen_for(who) == self


## Everybody at the meeting goes on together.
func _release_meeting(name: String):
	for routine in get_tree().get_nodes_in_group(GROUP):
		var at: RoutineStepScript = routine.current_step()
		if routine.phase == Phase.MEETING and at != null and at.meets == name:
			routine.phase = Phase.WAITING if at.waits_for_flag != "" else Phase.STAYING


## --- Performances ---


## Calls every routine of the performance `name` that has not been played: their creatures take them up within ASK_EVERY.
## How many were called.
static func perform(tree: SceneTree, name: String) -> int:
	var count := 0
	for routine in tree.get_nodes_in_group(GROUP):
		if routine.performance == name and not routine.played and not Campaign.flag(routine.the_done_flag()) and routine.can_be_played():
			routine.called = true
			count += 1
	return count


## Whether the performance `name` is being played, or called and about to be.
static func playing(tree: SceneTree, name: String) -> bool:
	for routine in tree.get_nodes_in_group(GROUP):
		if routine.performance == name and routine._still_on():
			return true
	return false


## Whether this routine is playing its part, or called to and about to.
func _still_on() -> bool:
	return can_be_played() and (is_performing() or (called and not played))


## Whether a performance under way holds the party (ExplorationScene.is_holding), worked out once a frame.
static func holds_party(tree: SceneTree) -> bool:
	if tree == null:
		return false
	var frame := Engine.get_process_frames()
	if frame == _hold_frame:
		return _hold
	_hold_frame = frame
	_tidy_stages(tree)
	_hold = false
	for routine in tree.get_nodes_in_group(GROUP):
		if routine.holds_the_party and routine.is_performing():
			_hold = true
			break
	return _hold


## A performance nobody is left to play (its last performer taken off the map in the middle of it) is over; one whose map is gone is
## forgotten, nothing set.
static func _tidy_stages(tree: SceneTree):
	for name in _stages.keys():
		var scene = _stages[name].get("scene")
		if scene == null or not is_instance_valid(scene) or not scene.is_inside_tree() or scene.is_queued_for_deletion():
			_stages.erase(name)
			continue
		var still_on := false
		var anyone = null
		for routine in tree.get_nodes_in_group(GROUP):
			if routine.performance != name:
				continue
			anyone = routine
			if routine._still_on():
				still_on = true
				break
		if still_on:
			continue
		if anyone != null:
			anyone._performance_over()
		else:
			_set_left_done(name)
			_strike_the_stage(name)


## After a performer left in the middle of it: the stages tidied once the frame is over, by when a map that was itself left is gone.
static func _tidy_later(tree: SceneTree):
	if is_instance_valid(tree):
		_tidy_stages(tree)


## The done flags of whoever left `name` in the middle of it, set with the rest's.
static func _set_left_done(name: String):
	if Net.follows():
		return
	for flag in _stages.get(name, {}).get("left", []):
		Campaign.set_flag(flag)


func _performance_begins(body: Node):
	var scene = body.routine_scene()
	var stage: Dictionary = _stages.get(performance, {})
	if not stage.is_empty() and is_instance_valid(stage.get("scene")) and stage.scene == scene:
		return
	stage = {"scene": scene, "focus": null}
	_stages[performance] = stage
	if scene == null or scene.get("shots") == null:
		return
	var focus := Node2D.new()
	focus.name = "PerformanceFocus"
	scene.add_child(focus)
	focus.global_position = body.global_position
	stage.focus = focus
	scene.shots.show(focus, INF, 0.0, holds_the_party)


## The view's focus kept in the middle of everybody playing the performance.
func _keep_the_stage():
	if not is_performing():
		return
	var focus = _stages.get(performance, {}).get("focus")
	if focus == null or not is_instance_valid(focus):
		return
	var sum := Vector2.ZERO
	var count := 0
	for routine in get_tree().get_nodes_in_group(GROUP):
		if routine.performance == performance and routine.is_performing() and routine.get_parent() is Node2D:
			sum += routine.get_parent().global_position
			count += 1
	if count > 0:
		focus.global_position = sum / count


## Once every routine of the performance that began has ended: its done flags set, the view let go.
func _performance_check():
	for routine in get_tree().get_nodes_in_group(GROUP):
		if routine.performance == performance and routine._still_on():
			return
	_performance_over()


func _performance_over():
	for routine in get_tree().get_nodes_in_group(GROUP):
		if routine.performance != performance:
			continue
		routine.called = false
		routine.played = true
		if not Net.follows():
			Campaign.set_flag(routine.the_done_flag())
		if routine.is_performing():
			routine.finished = true
			routine.phase = Phase.DONE
	_set_left_done(performance)
	_strike_the_stage(performance)


static func _strike_the_stage(name: String):
	var stage: Dictionary = _stages.get(name, {})
	_stages.erase(name)
	var focus = stage.get("focus")
	var scene = stage.get("scene")
	if scene != null and is_instance_valid(scene) and scene.get("shots") != null and focus != null:
		scene.shots.let_go(focus)
	if focus != null and is_instance_valid(focus):
		focus.queue_free()


func _exit_tree():
	if Engine.is_editor_hint() or not is_performing():
		return
	# Taken off the map in the middle of it (a MapChange, freed): the others need not wait for it, and with nobody left it is over and
	# not played again. The map itself left: nothing is set, and it is played from the start next time. Which of the two is known only
	# once the frame is over (a scene changed is taken out of the tree from its leaves up, so it is still in it now), so the stages are
	# tidied then (_tidy_later), and this one's done flag kept on the stage for it.
	finished = true
	called = false
	var stage: Dictionary = _stages.get(performance, {})
	if not stage.is_empty():
		stage["left"] = stage.get("left", []) + [the_done_flag()]
	Callable(get_script(), "_tidy_later").call_deferred(get_tree())


## --- In the editor ---


func _get_configuration_warnings() -> PackedStringArray:
	var warnings := PackedStringArray()
	if steps().is_empty():
		warnings.append("It has no steps: put RoutineSteps under it, in order.")
	var who := get_parent()
	if who != null and not who.has_method("routine_walk"):
		warnings.append("A Routine is followed by the Inhabitant or Guard it is under.")
	return warnings


func _draw():
	if not Engine.is_editor_hint():
		return
	var colour := Color(1.0, 0.8, 0.35) if is_performance() else Color(0.55, 0.85, 1.0)
	var points: Array = []
	var who := get_parent()
	if who is Node2D:
		points.append(to_local(who.global_position))
	for step in steps():
		if step.go_here:
			points.append(step.position)
	for i in range(1, points.size()):
		draw_dashed_line(points[i - 1], points[i], colour, 3.0, 18.0)
	if loops and not is_performance() and points.size() > 2:
		draw_dashed_line(points.back(), points[1], Color(colour, 0.45), 2.0, 12.0)
	var label := ("Performance: " + performance) if is_performance() else "Routine"
	if has_conditions():
		label += " (when %s)" % ", ".join([by_flag, by_clue, by_fight.get_file(), by_quest].filter(func(text): return text != ""))
	draw_string(ThemeDB.fallback_font, Vector2(18, 40), label, HORIZONTAL_ALIGNMENT_LEFT, -1, 22, colour)
