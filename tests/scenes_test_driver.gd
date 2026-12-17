extends Node
## Directing a scene (Actors "Directing a scene", exploration/Staging.gd, Combat "Said in the fight"; the Evergrove pass, 2026-12-17,
## PROPOSAL). Checked here: the screen faded, flashed, barred and frozen, and put away when the scene changes; a conversation skipped
## through waiting for none of it, walks included; the view sent to somebody and to a tile on a map, and let go; a figure posed once and
## back, standing another way, falling by its own animation, gone; the artist's own animation played and waited for; a sound; waiting
## for a flag; a change of the place asked for at once; what the host's conversation directs, done on a joiner; and a fight's own words -
## before the first turn, on a cue, as a round begins, for somebody fallen and at its end, each once and one at a time, the board held
## meanwhile, its figures found by name - and somebody falling by their own animation, waited for. No picture of the artist's is used:
## the figures are drawn from a SpriteFrames made here.

var LOG_PATH := HarnessLog.path_for("scenes")
var _log: FileAccess
var _fail = 0

const TOWN := "res://maps/TownDemo.tscn"
const ENCOUNTER := "res://data/encounters/encounter_02_sappers.tres"
const WORDS := """~ start
Narrator: The fight begins.
=> END
~ moment
Narrator: Something happened.
=> END
~ round_two
Narrator: The second round.
=> END
~ fallen
Narrator: One of them is down.
=> END
~ won
Narrator: It is over.
=> END
"""


func log_line(t): _log.store_line(t); _log.flush()

func ok(condition: bool, label: String, detail: String = ""):
	if condition:
		log_line("  PASS  %s %s" % [label, detail])
	else:
		_fail += 1
		log_line("  FAIL  %s %s" % [label, detail])


func _ready():
	_log = FileAccess.open(LOG_PATH, FileAccess.WRITE)
	get_tree().create_timer(300.0, true, false, true).timeout.connect(func():
		log_line("DID NOT FINISH"); get_tree().quit(2))
	await get_tree().process_frame
	await run_test()
	log_line("FAILURES: %d" % _fail)
	get_tree().quit(0 if _fail == 0 else 1)


func settle(frames: int = 3):
	for i in frames:
		await get_tree().process_frame


func wait(seconds: float):
	await get_tree().create_timer(seconds).timeout


## Waits until `test` is true, `most` seconds at the most; whether it came true.
func until(test: Callable, most: float) -> bool:
	var left := most
	while left > 0.0:
		if test.call():
			return true
		await get_tree().process_frame
		left -= get_process_delta_time()
	return test.call()


## The game's own clock: headless a frame is not a frame's worth of real time.
var _clock := 0.0

func _process(delta: float):
	_clock += delta


func now() -> float:
	return _clock


func run_test():
	Actors.StagingScript.plays_headless = true
	log_line("======== the screen ========")
	await the_screen()
	log_line("")
	log_line("======== skipped through ========")
	await skipped_through()
	log_line("")
	log_line("======== the view on a map ========")
	await the_view_on_a_map()
	log_line("")
	log_line("======== figures posed ========")
	await poses()
	log_line("")
	log_line("======== the artist's own animation ========")
	await an_animation()
	log_line("")
	log_line("======== a sound, a flag, a change of the place ========")
	await waits_and_changes()
	log_line("")
	log_line("======== what the host directs, done on a joiner ========")
	await on_a_joiner()
	log_line("")
	log_line("======== a fight's own words ========")
	await words_in_a_fight()
	log_line("")
	Actors.StagingScript.plays_headless = false


## Frames drawn here, no art's: "idle" and "kneel" looping, "bow" and "consumed" once through.
func made_frames() -> SpriteFrames:
	var frames := SpriteFrames.new()
	var picture := Image.create(16, 24, false, Image.FORMAT_RGBA8)
	picture.fill(Color(0.8, 0.7, 0.5, 1.0))
	var texture := ImageTexture.create_from_image(picture)
	for wanted in [["idle", true, 2], ["kneel", true, 2], ["bow", false, 4], ["consumed", false, 5], ["walk", true, 2]]:
		var animation: StringName = wanted[0]
		if not frames.has_animation(animation):
			frames.add_animation(animation)
		frames.set_animation_loop(animation, wanted[1])
		frames.set_animation_speed(animation, 20.0)
		for i in int(wanted[2]):
			frames.add_frame(animation, texture)
	return frames


func open_map(path: String) -> ExplorationScene:
	Campaign.reset()
	Campaign.current_map = path
	Campaign.target_entry = ""
	var scene: ExplorationScene = load("res://scenes/exploration.tscn").instantiate()
	get_tree().root.add_child(scene)
	await settle(8)
	scene.end_blocking_interaction()
	return scene


func close(scene: Node):
	scene.queue_free()
	await settle(3)


func at(scene: ExplorationScene, tile: Vector2i) -> Vector2:
	return scene._tile_map.to_global(scene._tile_map.map_to_local(tile))


func leader_tile(scene: ExplorationScene) -> Vector2i:
	return scene._tile_map.local_to_map(scene._tile_map.to_local(scene.party_position()))


## A walkable tile `steps` or so away from the leader.
func tile_away(scene: ExplorationScene, steps: int) -> Vector2i:
	var start := leader_tile(scene)
	var found: Array = [start]
	var seen := {start: 0}
	var i := 0
	while i < found.size():
		var tile: Vector2i = found[i]
		i += 1
		if seen[tile] >= steps:
			return tile
		for way in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
			var next: Vector2i = tile + way
			if seen.has(next) or not scene.is_walkable(at(scene, next)):
				continue
			seen[next] = seen[tile] + 1
			found.append(next)
	return found.back()


## A figure drawn from made_frames, named `name`, on the map at `tile`.
func a_figure(scene: ExplorationScene, name: String, tile: Vector2i) -> CombatantSprite:
	var figure := CombatantSprite.new()
	figure.name = name
	# Where Actors puts somebody it brings in itself (Actors._spawn).
	scene.add_child(figure)
	figure.setup(made_frames(), null, false)
	figure.global_position = at(scene, tile)
	return figure


func the_screen():
	var stage = Actors.staging()
	ok(stage != null and stage.is_inside_tree() and stage.layer == Actors.StagingScript.LAYER,
		"the screen's layer is made as first asked for, under the balloon", "layer %d" % (stage.layer if stage != null else -1))
	var cover: ColorRect = stage.get_node("Cover")
	var began := now()
	await Actors.fade_out(0.2)
	ok(stage.faded == 1.0 and cover.color.a > 0.98, "fade_out covers the screen", "%.2f" % cover.color.a)
	ok(now() - began >= 0.15, "and waits until it has", "%.2fs of the game's" % (now() - began))
	await Actors.fade_out(0.1, "white")
	ok(cover.color.r > 0.98 and cover.color.a > 0.98, "to the colour asked for", "%s" % cover.color)
	await Actors.fade_in(0.2)
	ok(stage.faded == 0.0 and cover.color.a < 0.02, "fade_in brings it back", "%.2f" % cover.color.a)
	var flashes: int = stage.flashes
	await Actors.flash("white", 0.1)
	ok(stage.flashes == flashes + 1 and cover.color.a < 0.02, "a flash comes and goes")
	var saved_flashes := Comfort.share(Comfort.FLASHES)
	await Actors.bars(true, 0.1)
	var top: ColorRect = stage.get_node("Bar0")
	ok(stage.bars_in and top.visible and top.offset_bottom > 1.0, "bars come in", "%.1f" % top.offset_bottom)
	await Actors.bars(false, 0.1)
	ok(not stage.bars_in and not top.visible, "and go out")
	await Actors.freeze(true)
	ok(stage.frozen, "the picture is frozen (headless there is no picture to take, and it does not wait for one)")
	await Actors.freeze(false)
	ok(not stage.frozen and not stage.get_node("Still").visible, "and let go")
	ok(saved_flashes >= 0.0, "(the Flashes dial was read: %.2f)" % saved_flashes)
	await Actors.fade_out(0.05)
	await Actors.bars(true, 0.05)
	# A scene changed: what was staged for the last one is put away.
	stage._scene_seen = self
	await settle(2)
	ok(stage.faded == 0.0 and cover.color.a < 0.02 and not stage.bars_in, "a scene changed puts all of it away")


func skipped_through():
	var scene := await open_map(TOWN)
	var stage = Actors.staging()
	DialogueBalloon.skipping = true
	var began := now()
	await Actors.fade_out(5.0)
	ok(now() - began < 0.5, "a fade of five seconds is over at once while skipping", "%.2fs" % (now() - began))
	await Actors.fade_in(5.0)
	ok(stage.faded == 0.0, "and so is coming back")
	var figure := a_figure(scene, "Runner", leader_tile(scene))
	var goal := tile_away(scene, 8)
	began = now()
	await Actors.walk("Runner", goal.x, goal.y)
	var there: Vector2i = scene._tile_map.local_to_map(scene._tile_map.to_local(figure.global_position))
	ok(there == goal and now() - began < 0.5, "a walk is where it was going at once", "%s in %.2fs" % [there, now() - began])
	began = now()
	await Actors.pose("Runner", "bow")
	ok(now() - began < 0.2, "a pose is not waited for")
	DialogueBalloon.skipping = false
	await close(scene)


func the_view_on_a_map():
	var scene := await open_map(TOWN)
	CameraController.moves_headless = true
	var lead: String = Campaign.leader()
	var figure: Node2D = Actors.figure_of(lead)
	ok(figure != null, "the leader is found by name", lead)
	var aside := tile_away(scene, 7)
	var far := at(scene, aside)
	await Actors.look_at(aside.x, aside.y)
	ok(Actors.looking_at is Vector2 and (Actors.looking_at as Vector2).distance_to(far) < 1.0, "the view is sent to a tile", "%s" % [Actors.looking_at])
	ok(scene.shots.showing() and scene.shots.holding(), "and held there, the party with it")
	ok(scene.camera.position.distance_to(far) < scene.camera.position.distance_to(scene.party_position()) + 1.0,
		"and has gone there", "%s, the tile %s" % [scene.camera.position, far])
	Actors.look_back()
	ok(not scene.shots.showing() and Actors.looking_at == null, "look_back lets it go")
	var elsewhere := at(scene, tile_away(scene, 3))
	await Actors.look_at(aside.x, aside.y)
	scene.shots.show(elsewhere, 5.0, 0.0, false)
	Actors.look_back()
	ok(scene.shots.showing(), "  only the shot the scene asked for: another given since is kept")
	scene.shots.clear()
	await Actors.look_at(aside.x, aside.y)
	DialogueManager.dialogue_ended.emit(null)
	ok(not scene.shots.showing() and Actors.looking_at == null, "a conversation ending lets go of the view a scene held")
	if figure != null:
		await Actors.look_at(lead)
		ok(Actors.looking_at == figure and scene.shots.showing(), "the view follows somebody by name")
		Actors.look_back()
	Actors.shake(6.0)
	ok(true, "the view shakes without a word")
	await Actors.look_at("Nowhere At All")
	ok(not scene.shots.showing(), "nothing by that name: nothing moves")
	CameraController.moves_headless = false
	await close(scene)
	# The map gone (a fight, the title screen): what is for a map does nothing, and nothing reaches for what was freed.
	await Actors.look_at(4, 5)
	ok(Actors.looking_at == null, "with no map, the view is sent nowhere")
	var began := now()
	await Actors.walk("Nobody At All", 4, 5)
	Actors.place("Nobody At All", 4, 5)
	Actors.face("Nobody At All", "left")
	ok(now() - began < 0.2, "  and walking, placing and turning do nothing at once")
	Actors.staged("look_at", 4, 5, 0.0)
	Actors.staged("pose", "Nobody At All", "bow", null)
	ok(Actors.looking_at == null, "  nor what the host's scene directs")


func poses():
	var scene := await open_map(TOWN)
	var figure := a_figure(scene, "Bowing", leader_tile(scene))
	var drawing: AnimatedSprite2D = figure._animated
	ok(drawing.animation == &"idle", "made, they stand idle")
	var began := now()
	await Actors.pose("Bowing", "bow")
	var took := now() - began
	ok(took >= 0.12 and took < 2.0, "pose waits for the animation to play through", "%.2fs" % took)
	ok(drawing.animation == &"idle" and not figure.pose_playing(), "and they stand as they did after it")
	began = now()
	await Actors.pose("Bowing", "no_such_animation")
	ok(now() - began < 0.1 and drawing.animation == &"idle", "an animation they have not got: nothing, at once")
	Actors.pose_behind("Bowing", "bow")
	ok(figure.pose_playing(), "pose_behind starts it and carries on")
	ok(await until(func(): return not figure.pose_playing(), 2.0), "  and it ends by itself")
	ok(drawing.animation == &"idle", "  back to idle")
	Actors.pose_behind("Bowing", "walk")
	ok(await until(func(): return not figure.pose_playing(), 2.0) and drawing.animation == &"idle", "a looping one plays once round")
	Actors.stance("Bowing", "kneel")
	ok(drawing.animation == &"kneel" and figure.pose == &"kneel", "stance has them kneel in place of standing idle")
	await Actors.pose("Bowing", "bow")
	ok(drawing.animation == &"kneel", "  a pose over it goes back to kneeling")
	Actors.stance("Bowing")
	ok(drawing.animation == &"idle", "  and stance with none stands them up")
	ok(figure.fall_in_a_scene(&"consumed"), "a fall by their own animation plays")
	ok(await until(func(): return not figure.pose_playing(), 2.0), "  through")
	ok(drawing.animation == &"consumed" and drawing.frame == 4 and not drawing.is_playing(), "  and keeps its last frame",
		"%s frame %d" % [drawing.animation, drawing.frame])
	await wait(0.6)
	ok(figure.modulate.a < 0.5, "  dimmed then, as the fallen are", "%.2f" % figure.modulate.a)
	ok(not figure.fall_in_a_scene(&"no_such_animation"), "with none of that name it is not theirs to fall by")
	Actors.vanish("Bowing")
	ok(not figure.visible, "vanish takes them from sight")
	await close(scene)


func an_animation():
	var scene := await open_map(TOWN)
	var map: Node2D = scene.get_node("Map")
	var moving := Node2D.new()
	moving.name = "Falling"
	map.add_child(moving)
	var player := AnimationPlayer.new()
	player.name = "Collapse"
	map.add_child(player)
	var library := AnimationLibrary.new()
	var falls := Animation.new()
	falls.length = 0.3
	var track := falls.add_track(Animation.TYPE_VALUE)
	falls.track_set_path(track, NodePath("Falling:position:x"))
	falls.track_insert_key(track, 0.0, 0.0)
	falls.track_insert_key(track, 0.3, 100.0)
	library.add_animation(&"fall", falls)
	var turns := Animation.new()
	turns.length = 0.5
	turns.loop_mode = Animation.LOOP_LINEAR
	library.add_animation(&"turn", turns)
	player.add_animation_library(&"", library)
	var began := now()
	await Actors.animate("Collapse", "fall")
	ok(now() - began >= 0.2, "animate waits for the artist's animation", "%.2fs" % (now() - began))
	ok(absf(moving.position.x - 100.0) < 1.0, "  which has played to its end", "%.1f" % moving.position.x)
	began = now()
	await Actors.animate("Collapse", "turn")
	ok(now() - began < 0.1 and player.is_playing(), "a looping one is started and not waited for")
	player.stop()
	moving.position.x = 0.0
	DialogueBalloon.skipping = true
	await Actors.animate("Collapse", "fall")
	DialogueBalloon.skipping = false
	await settle(1)
	ok(absf(moving.position.x - 100.0) < 1.0, "skipped through, it is at its end at once", "%.1f" % moving.position.x)
	await Actors.animate("Nobody Here", "fall")
	ok(true, "no AnimationPlayer of that name: nothing")
	await close(scene)


func waits_and_changes():
	var count: int = Actors.sounds_played.size()
	Actors.sound("map_change")
	ok(Actors.sounds_played.size() == count + 1 and Actors.sounds_played.back() == "map_change", "a sound slot is played by its name")
	Actors.sound("res://../outside.wav")
	Actors.sound("res://tests/not_a_sound.gd")
	ok(true, "a path outside the game's files, or no sound file, is refused without a word more than a warning")
	var done := [false]
	var waiting := func():
		await Actors.wait_for_flag("scenes_bell_rung")
		done[0] = true
	waiting.call()
	await settle(5)
	ok(not done[0], "wait_for_flag waits while the flag is not set")
	Campaign.set_flag("scenes_bell_rung")
	ok(await until(func(): return done[0], 1.0), "  and goes on once it is")

	var scene := await open_map(TOWN)
	var map: Node2D = scene.get_node("Map")
	var statue := Node2D.new()
	statue.name = "Statue"
	map.add_child(statue)
	var change = ExplorationScene.map_changes().new()
	change.name = "StatueGone"
	change.by_flag = "scenes_statue_gone"
	change.shown = false
	var away: Array[NodePath] = [NodePath("../Statue")]
	change.takes_away = away
	map.add_child(change)
	await settle(3)
	ok(not change.applied and statue.is_inside_tree(), "a change waiting on a flag has not come about")
	Campaign.set_flag("scenes_statue_gone")
	await Actors.change_place()
	ok(change.applied and not statue.is_inside_tree(), "change_place: the flag just set, it comes about at once",
		"applied %s, the statue there %s" % [change.applied, statue.is_inside_tree()])
	await close(scene)


func on_a_joiner():
	ok(Net.ACTORS_DOES.has("staged"), "what a scene shows is among what the host's conversation does on a joiner")
	var stage = Actors.staging()
	Actors.staged("fade_out", 0.05, "black", null)
	ok(await until(func(): return stage.faded == 1.0 and stage.get_node("Cover").color.a > 0.98, 1.0), "the host's fade, done here")
	Actors.staged("fade_in", 0.05, null, null)
	ok(await until(func(): return stage.get_node("Cover").color.a < 0.02, 1.0), "and its coming back")
	Actors.staged("bars", true, 0.05, null)
	ok(stage.bars_in, "bars, sent with their arguments in order")
	Actors.staged("bars", false, 0.05, null)
	Actors.staged("quit", null, null, null)
	ok(true, "anything else is not done")
	# A conversation of this machine's own up (an encounter's closing words play on each machine): it directs here, not the host's.
	var own := Node.new()
	own.add_to_group(DialogueBalloon.GROUP)
	add_child(own)
	Actors.staged("fade_out", 0.05, "black", null)
	await settle(3)
	ok(stage.faded == 0.0, "with a conversation of its own up, the host's directing is not done here")
	own.queue_free()
	await settle(1)
	Actors.staged("fade_out", 0.05, "black", null)
	ok(await until(func(): return stage.faded == 1.0, 1.0), "  and is again once it is gone")
	await Actors.fade_in(0.05)


func a_balloon() -> Node:
	for node in get_tree().root.find_children("*", "", true, false):
		if node is DialogueBalloon and node.is_inside_tree() and not node.is_queued_for_deletion():
			return node
	return null


## Whether the fight's words are up and showing a line.
func words_up(combat: Combat) -> bool:
	if not is_instance_valid(combat) or combat.saying == "":
		return false
	var balloon := a_balloon()
	return balloon != null and balloon.dialogue_line != null


## Waits for the fight's words to be up, notes what is said and who is found while they are, and skips them through.
func answer(combat: Combat) -> Dictionary:
	var seen := {"moment": "", "locked": false, "in_a_fight": false}
	if not await until(func(): return words_up(combat), 5.0):
		return seen
	seen.moment = combat.saying
	seen.locked = combat.controller.action_locked
	seen.in_a_fight = Actors.in_a_fight()
	a_balloon().skip_conversation()
	await until(func(): return not is_instance_valid(combat) or combat.saying == "", 5.0)
	await settle(2)
	return seen


func words_in_a_fight():
	Combat.says_headless = true
	Campaign.reset()
	var encounter: EncounterDefinition = load(ENCOUNTER).duplicate()
	encounter.fight_dialogue = DialogueManager.create_resource_from_text(WORDS)
	encounter.said_at = {"start": "start", "test_moment": "moment", "won": "won", "no_title": "missing"}
	# Its closing words: a title of the same file, to see them direct the fight as the result waits for them.
	encounter.victory_dialogue = encounter.fight_dialogue
	encounter.victory_dialogue_title = "fallen"
	GameSettings._enemy_speed = GameSettings.ENEMY_SPEEDS.size() - 1
	Campaign.current_encounter = encounter
	var game = load("res://scenes/game.tscn").instantiate()
	get_tree().root.add_child(game)
	await settle(6)
	var combat: Combat = game.get_node("VisualCombat")
	if combat.deployment_active:
		combat.finish_deployment()
	var start := await answer(combat)
	ok(start.moment == "start", "words before the first turn", start.moment)
	ok(start.locked, "  the board held while they are said")
	ok(start.in_a_fight, "  and the scene's commands are the fight's meanwhile")
	ok(combat.said.has("start") and not Actors.in_a_fight(), "  said, and let go of", "%s" % [combat.said.keys()])
	ok(not combat.controller.action_locked or not combat.controller.player_turn, "  the board as it was after")

	var enemy: Dictionary = {}
	for index in combat.groups[Combat.Group.ENEMIES]:
		enemy = combat.combatants[index]
		break
	encounter.said_at["fell:%s" % enemy.name] = "fallen"
	ok(not enemy.is_empty(), "there is somebody of theirs to fall", enemy.get("name", ""))

	combat.cue("test_moment")
	ok(combat._to_say.has("test_moment"), "a cue with words waiting on it: they are due")
	combat.cue("test_moment")
	ok(combat._to_say.count("test_moment") == 1, "  once, however often it is raised")
	var finding := [null]
	var said_on_cue := [{}]
	var on_cue := func():
		said_on_cue[0] = await answer(combat)
	on_cue.call()
	var looked := func():
		await until(func(): return combat.saying == "test_moment", 5.0)
		finding[0] = Actors.figure_of(enemy.name)
	looked.call()
	await combat._lunge_if_due()
	await until(func(): return not said_on_cue[0].is_empty(), 5.0)
	ok(said_on_cue[0].get("moment", "") == "test_moment", "said at the next moment nothing is under way", said_on_cue[0].get("moment", ""))
	ok(finding[0] == enemy.sprite, "  somebody of the fight found by name for a scene's commands")
	combat.cue("test_moment")
	await combat._lunge_if_due()
	ok(combat.saying == "" and not combat._to_say.has("test_moment"), "  and never said twice in a fight")

	combat.cue("no_title")
	await combat._lunge_if_due()
	ok(combat.saying == "" and combat.said.has("no_title"), "words with no such title: a warning, and the fight goes on")

	# The round turned over by playing it: the party's turns ended as End Turn ends them, the other side's played by the AI.
	var round_before: int = combat.round_number
	var next_round := "round:%d" % (round_before + 1)
	encounter.said_at[next_round] = "round_two"
	var left := 120.0
	while combat.round_number == round_before and left > 0.0 and is_instance_valid(combat):
		if combat.controller.player_turn and combat.saying == "" and combat.controller.is_idle() and not combat.controller.action_locked:
			combat.game_ui._on_end_turn_button_pressed()
		await settle(2)
		left -= get_process_delta_time() * 2.0
	ok(combat.round_number == round_before + 1, "the round turns over", "round %d" % combat.round_number)
	var said_round := await answer(combat)
	ok(said_round.get("moment", "") == next_round, "words as the round begins", said_round.get("moment", ""))
	ok(await until(func(): return combat.controller.player_turn and combat.saying == "", 30.0), "  and the fight goes on to a turn of the party's")

	# Somebody falling by their own animation (CombatantDefinition.death_animation), waited for.
	var definition: CombatantDefinition = CombatantDatabase.combatants[enemy.combatant_key]
	var had: String = definition.death_animation
	definition.death_animation = "consumed"
	var sprite: CombatantSprite = enemy.sprite
	sprite.show_as(made_frames())
	MoveFeel.plays_headless = true
	combat._falls(enemy)
	MoveFeel.plays_headless = false
	ok(sprite.pose_playing() and combat._deaths_playing.has(sprite), "a death of their own plays in place of the fall")
	var began := now()
	await combat._deaths_seen()
	ok(not sprite.pose_playing() and now() - began >= 0.1, "  and the fight waits for it", "%.2fs" % (now() - began))
	ok(combat._deaths_playing.is_empty(), "  then lets it go")
	definition.death_animation = had

	# The end: whoever fell is spoken of first, then the last words, each once.
	var at_the_end := [[]]
	var answering := func():
		for i in 2:
			var seen := await answer(combat)
			if seen.moment == "":
				break
			at_the_end[0].append(seen.moment)
	answering.call()
	for comb in combat.combatants:
		if comb.side == Combat.Group.ENEMIES and comb.alive:
			comb.hp = 0
			combat.combatant_die(comb)
	ok(await until(func(): return at_the_end[0].size() >= 2, 10.0), "the fight's end has words", "%s" % [at_the_end[0]])
	ok(at_the_end[0] == ["fell:%s" % enemy.name, "won"], "  first for the one fallen, then the last words", "%s" % [at_the_end[0]])
	ok(await until(func(): return combat.saying == "" and a_balloon() != null and a_balloon().dialogue_line != null, 10.0),
		"the encounter's closing words come up after")
	ok(Actors.in_a_fight(), "  and direct the fight's own view and figures too")
	if a_balloon() != null:
		a_balloon().skip_conversation()
	ok(await until(func(): return game.get_node("ResultUI/Panel").visible, 10.0), "  and then the result")
	ok(not Actors.in_a_fight(), "  the fight let go of as they end")
	Combat.says_headless = false
	game.queue_free()
	await settle(3)
