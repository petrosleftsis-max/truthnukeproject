extends "res://StealthHarness.gd"
## What a frame costs and where it goes, what a place takes to load and what it holds in memory: Evergrove's map, the fight that
## belongs to it, a wood on it, and the busiest stages beside them (docs/performance.md, which says how to read it). A probe:
##
##   MOT_TEST_WINDOW=yes MOT_PERF="evergrove,town" tests/run.sh frametime
##
##   MOT_TEST_WINDOW=yes       in a window, so that what is drawn is paid for too; without it only the rules are
##   MOT_PERF=<places>         those of PLACES, with commas; without it all of them, about two minutes
##   MOT_PERF_SECONDS=<n>      how long each is watched, 5 without it
##
## A frame is told in four parts: the scripts' own turns (_process), what they put off to its end (their drawing code, and the calls
## put off), the drawing, and the rest (physics, the wait for the screen).

const PLACES := {
	"evergrove": {"map": "res://maps/evergrove.tscn"},
	"evergrove walked": {"map": "res://maps/evergrove.tscn", "walk": true},
	"wood": {"map": "res://maps/evergrove.tscn", "trees": [40, 120]},
	"painted wood": {"map": "res://maps/evergrove.tscn", "trees": [40, 120], "painted": true},
	"erysichthon": {"fight": "res://data/encounters/boss_erysichthon.tres"},
	"town": {"map": "res://maps/TownDemo.tscn"},
	"light stage": {"map": "res://maps/stealth_stages/stealth_9.tscn"},
	"sixty-four": {"fight": "res://data/encounters/level_64_showdown.tres"},
}


## The last to have its turn in a frame, to say when the scripts' turns are over.
class Last:
	extends Node
	var at := 0

	func _process(_delta):
		at = Time.get_ticks_usec()


var _last: Last = null
var _frames: Array = []
var _began := 0
var _before_drawing := 0
var _watching := false
## The frames that stood still, each with the time on the clock: to hold beside what the machine was doing.
const LONG_FRAME_USEC := 100000
var _long: Array = []


func suite() -> String:
	return "frametime"


func time_limit() -> float:
	return 280.0


func wanted() -> Array:
	var said := OS.get_environment("MOT_PERF")
	return PLACES.keys() if said == "" else Array(said.split(",")).map(func(one): return String(one).strip_edges())


func seconds_each() -> float:
	var said := OS.get_environment("MOT_PERF_SECONDS")
	return float(said) if said != "" else 5.0


func run_sections():
	if get_tree().current_scene != null:
		get_tree().current_scene.queue_free()
	for leftover in get_tree().root.get_children():
		if leftover is GameScene:
			leftover.queue_free()
	await settle(4)
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Engine.max_fps = 0
	RenderingServer.viewport_set_measure_render_time(get_tree().root.get_viewport_rid(), true)
	_last = Last.new()
	_last.process_priority = 1 << 24
	add_child(_last)
	get_tree().process_frame.connect(_a_frame_begins)
	RenderingServer.frame_pre_draw.connect(func(): _before_drawing = Time.get_ticks_usec())
	RenderingServer.frame_post_draw.connect(_a_frame_is_drawn)
	log_line("%s, %s, %s" % [OS.get_processor_name(), RenderingServer.get_video_adapter_name(), DisplayServer.get_name()])
	for place in wanted():
		if PLACES.has(place):
			await look_at(place, PLACES[place])


func _a_frame_begins():
	var now := Time.get_ticks_usec()
	if _watching and _began > 0 and not _frames.is_empty():
		_frames[-1].whole = now - _began
		if now - _began > LONG_FRAME_USEC:
			_long.append("%s: %.0f ms (scripts %.0f, put off %.0f, drawing %.0f)" % [Time.get_time_string_from_system(),
				(now - _began) / 1000.0, _frames[-1].turns / 1000.0, _frames[-1].put_off / 1000.0, _frames[-1].drawn / 1000.0])
	_began = now
	if _watching:
		_frames.append({"whole": 0, "turns": 0, "put_off": 0, "drawn": 0, "gpu": 0.0})


func _a_frame_is_drawn():
	if not _watching or _frames.is_empty():
		return
	var frame: Dictionary = _frames[-1]
	frame.turns = _last.at - _began
	frame.put_off = _before_drawing - _last.at
	frame.drawn = Time.get_ticks_usec() - _before_drawing
	frame.gpu = RenderingServer.viewport_get_measured_render_time_gpu(get_tree().root.get_viewport_rid())


func ms_since(at: int) -> float:
	return (Time.get_ticks_usec() - at) / 1000.0


func look_at(place: String, how: Dictionary):
	log_line("")
	log_line("======== %s ========" % place)
	Campaign.reset()
	var held := Performance.get_monitor(Performance.MEMORY_STATIC)
	var nodes := Performance.get_monitor(Performance.OBJECT_NODE_COUNT)
	var scene: Node = null
	var at := Time.get_ticks_usec()
	if how.has("map"):
		var packed: PackedScene = load(how.map)
		var read := ms_since(at)
		Campaign.current_map = how.map
		Campaign.set_party(["enfina", "cyrus", "prometheus", "alithia"], 18)
		at = Time.get_ticks_usec()
		scene = load("res://scenes/exploration.tscn").instantiate()
		get_tree().root.add_child(scene)
		log_line("  read from disk in %.0f ms, put up in %.0f ms (%s)" % [read, ms_since(at), packed.resource_path.get_file()])
	else:
		Campaign.current_encounter = load(how.fight)
		var read := ms_since(at)
		at = Time.get_ticks_usec()
		scene = load("res://scenes/game.tscn").instantiate()
		get_tree().root.add_child(scene)
		log_line("  read from disk in %.0f ms, put up in %.0f ms" % [read, ms_since(at)])
	var first := []
	for i in 6:
		at = Time.get_ticks_usec()
		await get_tree().process_frame
		first.append("%.0f" % ms_since(at))
	log_line("  the first frames: %s ms" % ", ".join(first))
	if how.has("fight"):
		await into_the_fight(scene)
	else:
		scene.end_blocking_interaction()
	await wait(2.0)
	await watch("standing still", scene)
	if how.get("walk", false):
		await walked(scene)
	if how.has("trees"):
		await wooded(scene, how.trees, how.get("painted", false))
	spent_by_script(scene)
	log_line("  in memory %.0f MB more than before it (%.0f in all), %d nodes more, video memory %.0f MB (textures %.0f)" % [
		(Performance.get_monitor(Performance.MEMORY_STATIC) - held) / 1048576.0, Performance.get_monitor(Performance.MEMORY_STATIC) / 1048576.0,
		Performance.get_monitor(Performance.OBJECT_NODE_COUNT) - nodes, Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED) / 1048576.0,
		Performance.get_monitor(Performance.RENDER_TEXTURE_MEM_USED) / 1048576.0])
	if how.has("fight"):
		await their_turns(scene)
	scene.queue_free()
	await settle(6)
	log_line("  put away: %d nodes left over, %d orphans" % [Performance.get_monitor(Performance.OBJECT_NODE_COUNT) - nodes,
		Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT)])


## The opening card put away, everybody deployed where they stand, and the first turn that is a player's.
func into_the_fight(scene: Node):
	var combat: Combat = scene.get_node("VisualCombat")
	var until_then := Time.get_ticks_msec() + 20000
	while combat.cards_playing and Time.get_ticks_msec() < until_then:
		for card in combat.find_children("*", "FightCards", false, false):
			card.skip()
		await get_tree().process_frame
	combat.finish_deployment()
	await wait(1.0)


## How long each frame took over the time watched, and what a frame of it is made of.
func watch(doing: String, _scene: Node):
	_frames.clear()
	_watching = true
	await wait(seconds_each())
	_watching = false
	_frames.pop_back()
	tell(doing, _frames)


func tell(doing: String, frames: Array):
	if frames.is_empty():
		return
	for one in _long:
		log_line("  stood still at %s" % one)
	_long.clear()
	var wholes := frames.map(func(frame): return frame.whole)
	wholes.sort()
	log_line("  %s: %.2f ms a frame, one in twenty over %.2f, longest %.1f, over %d: scripts %.2f, put off %.2f, drawing %.2f; graphics card %.2f; %d draw calls" % [
		doing, middle_of(frames, "whole") / 1000.0, wholes[int(wholes.size() * 0.95)] / 1000.0, wholes[-1] / 1000.0, wholes.size(),
		middle_of(frames, "turns") / 1000.0, middle_of(frames, "put_off") / 1000.0, middle_of(frames, "drawn") / 1000.0, middle_of(frames, "gpu"),
		Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)])


## The middle of `part` over `frames`: one frame that stood still does not move it, as it does a mean.
func middle_of(frames: Array, part: String) -> float:
	var all := frames.map(func(frame): return frame[part])
	all.sort()
	return float(all[all.size() / 2]) if not all.is_empty() else 0.0


## The party led round, by the keys as a player would.
func walked(_scene: Node):
	_frames.clear()
	_watching = true
	var ways := ["move_right", "move_down", "move_left", "move_up"]
	var each := seconds_each() / 4.0
	for way in ways:
		if not InputMap.has_action(way):
			continue
		Input.action_press(way)
		await wait(each)
		Input.action_release(way)
	_watching = false
	_frames.pop_back()
	tell("walking", _frames)


## The map with as many trees as each of `many` says, put on its ground always the same way: drawn in code, or painted (blank pictures
## as big as docs/tree_art_spec.md asks). Taken away again at the end.
func wooded(scene: ExplorationScene, many: Array, painted: bool):
	var tile_map: TileMap = scene._tile_map
	var ground := tile_map.get_used_cells(0)
	var dice := RandomNumberGenerator.new()
	dice.seed = 7
	var pictures: Resource = tree_pictures() if painted else null
	var trees := []
	for wanted_now in many:
		while trees.size() < wanted_now:
			var tree := DepthPiece.new()
			tree.kind = DepthPiece.Kind.TREE
			tree.tree_art = pictures
			tile_map.get_parent().add_child(tree)
			tree.global_position = tile_map.to_global(tile_map.map_to_local(ground[dice.randi() % ground.size()]))
			trees.append(tree)
		await wait(1.0)
		var seen := 0
		var view := get_viewport().get_canvas_transform().affine_inverse() * get_viewport().get_visible_rect()
		for tree in trees:
			seen += int(view.intersects(tree.drawn_in_world()))
		await watch("with %d trees%s, %d of them in view" % [trees.size(), ", painted" if painted else "", seen], scene)


func tree_pictures() -> Resource:
	var art: Resource = load("res://exploration/TreeArt.gd").new()
	art.canopy = blank_picture(Vector2i(1024, 900), Color(0.2, 0.5, 0.25))
	art.trunk = blank_picture(Vector2i(220, 900), Color(0.4, 0.3, 0.2))
	art.roots = blank_picture(Vector2i(500, 220), Color(0.35, 0.28, 0.2))
	return art


func blank_picture(size: Vector2i, colour: Color) -> Texture2D:
	var image := Image.create(size.x, size.y, false, Image.FORMAT_RGBA8)
	for y in size.y:
		for x in size.x:
			var from_middle := (Vector2(x, y) / Vector2(size) - Vector2(0.5, 0.5)).length()
			image.set_pixel(x, y, Color(colour, 1.0 if from_middle < 0.48 else 0.0))
	image.generate_mipmaps()
	return ImageTexture.create_from_image(image)


## What each script's own turn costs, called by hand on every node that has one, and summed by script: the dearest first.
func spent_by_script(_scene: Node):
	var spent := {}
	var count := {}
	var nodes := get_tree().root.find_children("*", "", true, false)
	for node in nodes:
		if not node.is_processing() or not node.has_method("_process") or node == _last or node == self or node.get_script() == null \
				or not node.can_process():
			continue
		var script: Script = node.get_script()
		var called: String = script.resource_path.trim_prefix("res://")
		if called == "":
			var owner_script: Script = node.get_parent().get_script() if node.get_parent() != null else null
			called = "%s in %s" % [node.name, owner_script.resource_path.trim_prefix("res://") if owner_script != null else "?"]
		var at := Time.get_ticks_usec()
		for i in 20:
			if not is_instance_valid(node):
				break
			node._process(0.0)
		spent[called] = spent.get(called, 0.0) + (Time.get_ticks_usec() - at) / 20.0
		count[called] = count.get(called, 0) + 1
	var by_cost := spent.keys()
	by_cost.sort_custom(func(a, b): return spent[a] > spent[b])
	log_line("  what the scripts' own turns cost, a frame:")
	for called in by_cost.slice(0, 14):
		log_line("    %7.3f ms  %s%s" % [spent[called] / 1000.0, called, " (%d of them)" % count[called] if count[called] > 1 else ""])


## The other side's turns, as they come: how long the longest frame of each was.
func their_turns(scene: Node):
	var combat: Combat = scene.get_node("VisualCombat")
	var stop := Time.get_ticks_msec() + 20000
	while Time.get_ticks_msec() < stop and combat.still_running():
		if combat.current_combatant < 0:
			await get_tree().process_frame
			continue
		var comb: Dictionary = combat.combatants[combat.current_combatant]
		if comb.side == 0:
			combat.advance_turn()
			await get_tree().process_frame
			continue
		var who: int = combat.current_combatant
		_frames.clear()
		_watching = true
		while combat.still_running() and combat.current_combatant == who and Time.get_ticks_msec() < stop:
			await get_tree().process_frame
		_watching = false
		_frames.pop_back()
		tell("%s's turn" % comb.name, _frames)
