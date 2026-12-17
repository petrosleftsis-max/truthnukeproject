extends Node
## Characters walking about the map during a conversation, driven from the
## dialogue itself.
##
## Registered as a Dialogue Manager state autoload, so a .dialogue file steers
## the scene with `do` lines next to the words they belong with:
##
##     ~ village_gate
##     do Actors.enter("guard", "gate")
##     Guard: Halt. State your business.
##     do Actors.walk("cyrus", "gate")
##     Cyrus: We're only passing through.
##     do Actors.face("guard", "cyrus")
##     do Actors.walk_behind("alithia", 3, 9)
##     Guard: ...go on, then.
##     do Actors.exit("guard", "gate")
##
## A `do` line waits for what it started: the addon awaits the call, so `walk`
## holds the conversation until the walk finishes and the next line lands as
## the character arrives. The `_behind` variants return straight away, for
## someone crossing the scene while the talking carries on.
##
## Destinations are a waypoint name or a tile - walk("cyrus", "gate") and
## walk("cyrus", 12, 7) both work.
##
## Actors are found in this order: a party member by their combatant key, a
## node already in the map with that name, someone this spawned earlier in the
## scene, and failing all of those, a fresh character built from the combatant
## database - so a guard who exists only for one conversation needs nothing
## placed in advance.
##
## Exploration only. Combat moves its units through the turn loop rather than
## by walking them, so a scripted walk there would be arguing with whoever's
## turn it is. What only directs how a scene is seen - the view, the screen,
## poses, sounds - works in a fight's own words too ("Directing a scene").

## How fast a scripted walk moves, in world units per second. The party's own
## walking speed, so someone crossing a scene moves like a character rather
## than like a cursor.
const WALK_SPEED := Grid.TILE_SIZE * 3.4375

## How far outside the map someone entering starts, and someone leaving ends.
const OFF_MAP_TILES := 2

## The scene being talked over. Set by ExplorationScene itself, so nothing here
## goes looking for it, and everything here is harmlessly inert when the
## current scene is not an exploration map at all.
var _scene: Node = null
var _tile_map: TileMap = null
var _grid: AStarGrid2D = null
## Lowercased actor name -> {sprite, path, index, remove_when_done}
var _jobs := {}
## Characters spawned for this scene, by name, so a second mention of the same
## guard is the same guard.
var _spawned := {}


func _ready():
	process_mode = Node.PROCESS_MODE_ALWAYS
	# Once every autoload is there (Directing a scene: scene_over).
	_listen_for_ends.call_deferred()


## Called by ExplorationScene once its map exists, and again whenever the map
## is rebuilt. Everything in flight is dropped at that point: the characters it
## was moving belonged to the map that has just gone.
func use_scene(scene: Node, tile_map: TileMap):
	_scene = scene
	_tile_map = tile_map
	_jobs.clear()
	_spawned.clear()
	# Whatever a scene looked at was on the map that has gone.
	looking_at = null
	_grid = null
	if tile_map != null:
		_build_grid()


func _build_grid():
	_grid = AStarGrid2D.new()
	_grid.region = _tile_map.get_used_rect()
	_grid.cell_size = Vector2(Grid.TILE_VECTOR)
	# Points sit at tile centres, which is where characters stand.
	_grid.offset = Grid.HALF_TILE
	# Corners are not squeezed through, so nobody clips through a wall corner.
	_grid.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	_grid.update()
	var region = _grid.region
	for x in range(region.position.x, region.position.x + region.size.x):
		for y in range(region.position.y, region.position.y + region.size.y):
			var tile = Vector2i(x, y)
			# The same test the party walks by, so a scripted character can go
			# exactly where a played one could.
			_grid.set_point_solid(tile, not _walkable(tile))


## Looks at `tile` again - a breakable wall knocked down there opens it to
## everybody's routes, the guards' included.
func refresh_tile(tile: Vector2i):
	if _grid != null and _grid.region.has_point(tile):
		_grid.set_point_solid(tile, not _walkable(tile))


## The ground under `tiles` has changed (MapChange, ExplorationScene.ground_changed): looked at again. With the map grown past its grid,
## the grid is made again, and every tile it had keeps what it was - so a door a guard has the key to stays a way through for him.
func reread(tiles: Array):
	if _tile_map == null:
		return
	if _grid == null:
		_build_grid()
		return
	if _grid.region != _tile_map.get_used_rect():
		var old := _grid
		var kept := {}
		for x in range(old.region.position.x, old.region.end.x):
			for y in range(old.region.position.y, old.region.end.y):
				kept[Vector2i(x, y)] = old.is_point_solid(Vector2i(x, y))
		_build_grid()
		for tile in kept:
			if _grid.region.has_point(tile):
				_grid.set_point_solid(tile, kept[tile])
	for tile in tiles:
		if _scene != null and _scene.has_method("door_on") and _scene.door_on(tile):
			continue
		refresh_tile(tile)


func _walkable(tile: Vector2i) -> bool:
	if _scene == null or not _scene.has_method("is_walkable"):
		return true
	return _scene.is_walkable(_tile_map.map_to_local(tile))


# --- What dialogue calls ---


## Walks `actor` to `where`, holding the conversation until they arrive.
func walk(actor: String, where, y = null) -> void:
	walk_behind(actor, where, y)
	await finished(actor)


## Starts the walk and lets the conversation carry on over it. Two characters
## can cross the scene at once this way, and a line can be spoken while someone
## is still on their way.
func walk_behind(actor: String, where, y = null) -> void:
	Net.actors_did("walk_behind", [actor, where, y])
	var sprite = _actor(actor)
	if sprite == null:
		return
	var to = _point(where, y)
	if to == null:
		push_warning("Actors.walk('%s', ...): no waypoint or tile called '%s' on this map." % [actor, where])
		return
	sprite.visible = true
	_start(actor, sprite, _route(sprite.position, to), false)


## Walks `actor` in from off the map and leaves them at `where` - someone
## arriving mid-scene, genuinely walking in rather than appearing and then
## moving.
func enter(actor: String, where, y = null) -> void:
	enter_behind(actor, where, y)
	await finished(actor)


func enter_behind(actor: String, where, y = null) -> void:
	Net.actors_did("enter_behind", [actor, where, y])
	var to = _point(where, y)
	if to == null:
		push_warning("Actors.enter('%s', ...): no waypoint or tile called '%s' on this map." % [actor, where])
		return
	var sprite = _actor(actor)
	if sprite == null:
		return
	var way_in = _edge_towards(_tile(to))
	sprite.position = _off_map_point(way_in)
	sprite.visible = true
	var path: Array[Vector2] = [_tile_map.map_to_local(way_in.tile)]
	path.append_array(_route(_tile_map.map_to_local(way_in.tile), to))
	_start(actor, sprite, path, false)


## Walks `actor` off the map and out of the scene. Anyone this spawned is
## removed outright; a party member is only walked off and hidden, since the
## party they belong to is still the player's.
func exit(actor: String, where = null, y = null) -> void:
	exit_behind(actor, where, y)
	await finished(actor)


func exit_behind(actor: String, where = null, y = null) -> void:
	Net.actors_did("exit_behind", [actor, where, y])
	var sprite = _actor(actor, false)
	if sprite == null:
		return
	var leaving_from = sprite.position
	var path: Array[Vector2] = []
	if where != null:
		var to = _point(where, y)
		if to != null:
			path = _route(sprite.position, to)
			leaving_from = to
	var way_out = _edge_towards(_tile(leaving_from))
	path.append_array(_route(leaving_from, _tile_map.map_to_local(way_out.tile)))
	path.append(_off_map_point(way_out))
	_start(actor, sprite, path, true)


## Puts `actor` somewhere with no walking, for setting a scene up rather than
## playing it out.
func place(actor: String, where, y = null) -> void:
	Net.actors_did("place", [actor, where, y])
	var sprite = _actor(actor)
	var to = _point(where, y)
	if sprite == null or to == null:
		return
	_jobs.erase(actor.to_lower())
	sprite.position = to
	sprite.visible = true
	sprite.play_idle()


## Turns `actor` to face "left", "right", another actor, or a waypoint.
func face(actor: String, towards) -> void:
	Net.actors_did("face", [actor, towards])
	var sprite = _actor(actor, false)
	if sprite == null:
		return
	if typeof(towards) == TYPE_STRING:
		match String(towards).to_lower():
			"left":
				sprite.set_facing(true)
				return
			"right":
				sprite.set_facing(false)
				return
	var to = null
	if typeof(towards) == TYPE_STRING:
		var other = _actor(String(towards), false)
		if other != null:
			to = other.position
	if to == null:
		to = _point(towards)
	if to == null:
		return
	sprite.set_facing(to.x < sprite.position.x)


## Whether `actor` is still on their way somewhere.
func is_walking(actor: String) -> bool:
	return _jobs.has(actor.to_lower())


## Whether `sprite` is being walked somewhere now, whoever it is.
func is_moving(sprite: Node2D) -> bool:
	if _jobs.is_empty():
		return false
	for key in _jobs:
		if _jobs[key].sprite == sprite:
			return true
	return false


## Waits for a walk started with one of the `_behind` calls, so a scene can
## start two people moving and then wait for both.
func finished(actor: String) -> void:
	var key = actor.to_lower()
	while _jobs.has(key):
		await get_tree().process_frame


## Reached by its path, never its class name: a class the editor has not scanned yet (a game run from the Project Manager after a
## pull) is unknown to every script that names it, and to itself, and the script naming it does not compile (tried 2026-12-17).
const RoutineScript := preload("res://exploration/Routine.gd")


## Plays the performance `name` out (Routine "Performances"): every routine of that name, whoever's, begins together, and the
## conversation waits until it is over. Played already, or with nobody here to play it: nothing, at once.
func perform(name: String) -> void:
	Net.actors_did("perform_behind", [name, Campaign.current_map])
	if RoutineScript.perform(get_tree(), name) == 0:
		return
	while RoutineScript.playing(get_tree(), name):
		await get_tree().process_frame


## The same begun without waiting for it: on a joiner, as the host's conversation plays it (Net.ACTORS_DOES), on the same map only.
func perform_behind(name: String, on_map: String = "") -> void:
	if on_map != "" and on_map != Campaign.current_map:
		return
	RoutineScript.perform(get_tree(), name)


# --- Directing a scene ---
#
# The designer's Evergrove pass, 2026-12-17 (brief section 4; "Do not write the final narrative or dialogue for me"; docs/scenes.md):
# what a conversation directs a scene with, on a map and in a fight's own words (Combat "Said in the fight"). The view sent somewhere
# and back, and shaken; the screen faded, flashed, barred and frozen (exploration/Staging.gd); somebody playing an animation of theirs,
# or standing another way; the artist's own animation played; a sound; somebody gone; waiting for a flag; a change of the place
# (MapChange) asked for at once. Each waits for what it starts, as walk does, but for the `_behind` ones. A conversation skipped through
# (DialogueBalloon.skipping) waits for none of it: what is only seen is over at once, and what is done is still done. Nothing here
# changes a fight. Over a network what is seen is done on both machines (`staged`, Net.ACTORS_DOES), each machine's view its own.
# Every number PROPOSAL.

## What a joiner does of the host's directing with no map of its own being directed and no fight's words of its own: what is on the
## screen, and sounds. In a fight the host's words reach neither the joiner's view nor its figures, which its own fight goes on playing.
const STAGED_ANYWHERE := ["fade_out", "fade_in", "flash", "bars", "freeze", "sound"]

## The screen's layer, reached by its path (CLAUDE.md, "New scripts and pictures"), made as first needed.
const StagingScript := preload("res://exploration/Staging.gd")
## How long the view takes to reach where it is sent, in seconds.
const LOOK_SECONDS := 1.2
## The longest an animation is waited for, should it never end.
const LONGEST_WAIT_SECONDS := 12.0
## What the host's conversation may have done here too (staged).
const STAGED := ["fade_out", "fade_in", "flash", "bars", "freeze", "look_at", "look_back", "shake", "pose", "stance", "animate",
	"sound", "vanish"]
## Sound files a scene may name, by their ending.
const SOUND_FILES := ["wav", "ogg", "mp3"]

var _stage = null
## The fight whose words are being said, or null (Combat "Said in the fight").
var _fight = null
## Where the view was sent last (somebody, or a point in the world), or null once let go; every sound a scene played: for a suite.
var looking_at = null
var sounds_played: Array = []


## The fight whose words are said now, or null once they are over (Combat._say).
func use_fight(combat: Node) -> void:
	_fight = combat


func in_a_fight() -> bool:
	return _fight != null and is_instance_valid(_fight) and _fight.is_inside_tree()


## The words of `combat` over (Combat._say, ResultUI): directing reaches the map again.
func fight_words_over(combat: Node) -> void:
	if _fight == combat:
		_fight = null


## Whether a map is being directed: one opened and still there.
func _directing_a_map() -> bool:
	return _scene != null and is_instance_valid(_scene)


## A conversation over - this machine's own (DialogueManager.dialogue_ended) or, on a joiner, the host's it was reading
## (Net._close_mirror): the view a scene held is let go, so nobody is left held by one that did not look back. What it left showing or
## standing stays, the scene's to undo: a stance, the bars, a fade (which carries on into a journey) or a freeze (into the title screen).
func scene_over(_resource = null) -> void:
	if looking_at != null:
		_let_go_of_the_view()


func _listen_for_ends():
	var manager = get_node_or_null("/root/DialogueManager")
	if manager != null and not manager.dialogue_ended.is_connected(scene_over):
		manager.dialogue_ended.connect(scene_over)


## The screen's layer (exploration/Staging.gd).
func staging() -> Node:
	if _stage == null or not is_instance_valid(_stage):
		_stage = StagingScript.new()
		_stage.name = "Staging"
		get_tree().root.add_child(_stage)
	return _stage


## Fades the screen to `colour` - "black", "white", a colour's name or "#rrggbb" - over `seconds`, and waits: a line can be read over
## it, and the world goes on unseen until fade_in.
func fade_out(seconds: float = 1.0, colour: String = "black") -> void:
	_tell("fade_out", seconds, colour)
	await staging().fade_to(_colour(colour), _for(seconds))


## The screen back from what it was faded to, over `seconds`.
func fade_in(seconds: float = 1.0) -> void:
	_tell("fade_in", seconds)
	await staging().fade_back(_for(seconds))


## A flash of `colour` over the screen, fading over `seconds`, as strong as the Flashes dial lets it be (Comfort).
func flash(colour: String = "white", seconds: float = 0.35) -> void:
	_tell("flash", colour, seconds)
	await staging().flash(_colour(colour), _for(seconds))


## Bars in at the top and the bottom of the screen for as long as the scene wants them, or out (`on` false); a line's own [#bars] is
## only while that line is up.
func bars(on: bool = true, seconds: float = 0.5) -> void:
	_tell("bars", on, seconds)
	await staging().letterbox(on, _for(seconds))


## The picture frozen where it is and drained, the world going on unseen under it, until freeze(false). The conversation's balloon
## stays over it, so a line - a voice with no name, say - is read over the frozen picture.
func freeze(on: bool = true) -> void:
	_tell("freeze", on)
	await staging().freeze(on)


## Sends the view to `where` - somebody (by name, followed on a map as they move), a waypoint, or the tile `where`, `y` - at `zoom` (0:
## as it is), holds it there until look_back, and waits until it has got there.
func look_at(where, y = null, zoom: float = 0.0) -> void:
	_tell("look_at", where, y, zoom)
	var at = _seen_there(where, y)
	if at == null:
		push_warning("Actors.look_at: nobody, no waypoint and no tile '%s' here." % [where])
		return
	looking_at = at
	if _send_the_view(at, zoom):
		await _wait(LOOK_SECONDS)


## The view let go of, back to whoever leads (on a map) or left for the next turn's (in a fight).
func look_back() -> void:
	_tell("look_back")
	_let_go_of_the_view()


## Only the shot a scene asked for is let go of: a change of the place or a performance shown since keeps its own.
func _let_go_of_the_view() -> void:
	var was = looking_at
	looking_at = null
	if in_a_fight():
		if _fight.camera != null:
			_fight.camera.held = false
		return
	if was == null or not _directing_a_map() or _scene.get("shots") == null:
		return
	if typeof(was) == TYPE_OBJECT and not is_instance_valid(was):
		_scene.shots.clear()
	else:
		_scene.shots.let_go(was)


## The view shaken, `strength` pixels at its strongest, as much as the Shake dial lets it be (Comfort).
func shake(strength: float = 8.0) -> void:
	_tell("shake", strength)
	var camera = _fight.camera if in_a_fight() else (_scene.get("camera") if _scene != null and is_instance_valid(_scene) else null)
	if camera != null and camera.has_method("shake"):
		camera.shake(strength)


## `actor` plays their own animation `animation` once - a gesture, a blow, a fall - and the conversation waits for its end; then they
## stand as they did. With no animation of that name: nothing, at once.
func pose(actor: String, animation: String) -> void:
	_tell("pose", actor, animation)
	var drawing = _drawing_of(figure_of(actor))
	if drawing == null or not drawing.play_pose(StringName(animation)):
		return
	await _wait_while(func(): return is_instance_valid(drawing) and drawing.pose_playing(), LONGEST_WAIT_SECONDS)


## The same, the conversation carrying on over it.
func pose_behind(actor: String, animation: String) -> void:
	_tell("pose", actor, animation)
	var drawing = _drawing_of(figure_of(actor))
	if drawing != null:
		drawing.play_pose(StringName(animation))


## `actor` stands in their animation `animation` in place of standing idle - kneeling, praying, hunched - until stance(actor) with none.
func stance(actor: String, animation: String = "") -> void:
	_tell("stance", actor, animation)
	var drawing = _drawing_of(figure_of(actor))
	if drawing == null:
		return
	drawing.set_pose(StringName(animation))
	drawing.play_idle()


## Plays `animation` of the AnimationPlayer called `player` in this scene - the artist's own: a door, a collapse, light through a
## window - or the one it plays by itself when none is named, and waits for its end (not for one that loops).
func animate(player: String, animation: String = "") -> void:
	_tell("animate", player, animation)
	var node = _animation_player(player)
	if node == null:
		return
	var wanted := StringName(animation) if animation != "" else StringName(node.autoplay)
	if wanted == &"" or not node.has_animation(wanted):
		push_warning("Actors.animate: '%s' has no animation '%s'." % [player, wanted])
		return
	node.play(wanted)
	if DialogueBalloon.skipping:
		node.seek(node.current_animation_length, true)
		return
	if node.get_animation(wanted).loop_mode != Animation.LOOP_NONE:
		return
	await _wait_while(func(): return is_instance_valid(node) and node.is_playing() and node.current_animation == wanted, LONGEST_WAIT_SECONDS)


## The same, the conversation carrying on over it.
func animate_behind(player: String, animation: String = "") -> void:
	_tell("animate", player, animation)
	var node = _animation_player(player)
	var wanted := StringName(animation) if animation != "" else (StringName(node.autoplay) if node != null else &"")
	if node != null and wanted != &"" and node.has_animation(wanted):
		node.play(wanted)


## A sound: a slot of the sound bank by its name (docs/sound_slots.md), or a sound file of the game's by its res:// path.
func sound(what: String) -> void:
	_tell("sound", what)
	sounds_played.append(what)
	if not what.begins_with("res://"):
		GameSounds.play(StringName(what))
		return
	if not Net.in_the_game_files(what) or not SOUND_FILES.has(what.get_extension().to_lower()) or not ResourceLoader.exists(what):
		push_warning("Actors.sound: '%s' is no sound file of the game's." % what)
		return
	var stream = load(what)
	if not stream is AudioStream:
		return
	var player := AudioStreamPlayer.new()
	player.stream = stream
	player.bus = &"SFX"
	add_child(player)
	player.finished.connect(player.queue_free)
	player.play()


## `actor` gone from sight at once, on a map: somebody a scene brought in is taken away, anybody else hidden.
func vanish(actor: String) -> void:
	_tell("vanish", actor)
	var key := actor.to_lower()
	_jobs.erase(key)
	if _spawned.has(key) and is_instance_valid(_spawned[key]):
		_spawned[key].queue_free()
		_spawned.erase(key)
		return
	if in_a_fight():
		return
	var who = figure_of(actor)
	if who != null:
		who.visible = false


## Waits until the flag `flag` is set - by a routine, a fight, the other player - if it is not already. A skipped conversation waits
## too: what sets it is the world's.
func wait_for_flag(flag: String) -> void:
	while not Campaign.flag(flag):
		await get_tree().process_frame


## Every change of this place (MapChange) asked at once, so one a conversation has just set a flag for comes about now rather than at
## its next asking, and waits while any is seen happening. Nothing in a fight, where the ground changes on a cue (MapChange By Cue).
func change_place() -> void:
	if in_a_fight() or _scene == null or not is_instance_valid(_scene):
		return
	var changes = ExplorationScene.map_changes()
	changes.ask_now(_scene)
	await _wait_while(func(): return is_instance_valid(_scene) and changes.playing_under(_scene), LONGEST_WAIT_SECONDS * 5.0)


## What the host's conversation directed, seen here too (Net.ACTORS_DOES): nothing waited for.
func staged(what: String, a = null, b = null, c = null) -> void:
	if not STAGED.has(what):
		return
	# A conversation of this machine's own (an encounter's closing words, played on each machine) directs it here itself.
	if not get_tree().get_nodes_in_group(DialogueBalloon.GROUP).is_empty():
		return
	if not in_a_fight() and not _directing_a_map() and not STAGED_ANYWHERE.has(what):
		return
	match what:
		"fade_out":
			fade_out(_number(a, 1.0), str(b) if b != null else "black")
		"fade_in":
			fade_in(_number(a, 1.0))
		"flash":
			flash(str(a) if a != null else "white", _number(b, 0.35))
		"bars":
			bars(bool(a) if a != null else true, _number(b, 0.5))
		"freeze":
			freeze(bool(a) if a != null else true)
		"look_at":
			look_at(a, b, _number(c, 0.0))
		"look_back":
			look_back()
		"shake":
			shake(_number(a, 8.0))
		"pose":
			pose_behind(str(a), str(b))
		"stance":
			stance(str(a), str(b) if b != null else "")
		"animate":
			animate_behind(str(a), str(b) if b != null else "")
		"sound":
			sound(str(a))
		"vanish":
			vanish(str(a))


func _tell(what: String, a = null, b = null, c = null):
	Net.actors_did("staged", [what, a, b, c])


static func _number(value, otherwise: float) -> float:
	return float(value) if typeof(value) in [TYPE_INT, TYPE_FLOAT] else otherwise


static func _colour(text: String) -> Color:
	return Color.from_string(text, Color.BLACK)


## `seconds`, or next to nothing while a conversation is skipped through.
static func _for(seconds: float) -> float:
	return 0.01 if DialogueBalloon.skipping else seconds


func _wait(seconds: float) -> void:
	var left := seconds
	while left > 0.0 and not DialogueBalloon.skipping:
		await get_tree().process_frame
		left -= get_process_delta_time()


func _wait_while(still: Callable, most: float) -> void:
	var waited := 0.0
	while waited < most and not DialogueBalloon.skipping and still.call():
		await get_tree().process_frame
		waited += get_process_delta_time()


## What `where` (and `y`) names for the view: somebody's figure, or a point in the world; null for nothing.
func _seen_there(where, y = null):
	if y == null and typeof(where) in [TYPE_STRING, TYPE_STRING_NAME]:
		var who = figure_of(String(where))
		if who != null:
			return who
	if in_a_fight():
		if y == null:
			return null
		return _fight._world_at(Vector2i(int(where), int(y)))
	return _point(where, y)


## The view sent to `at` (a figure or a point), held there; false where it cannot move (headless, no camera).
func _send_the_view(at, zoom: float) -> bool:
	if in_a_fight():
		var camera = _fight.camera
		if camera == null or not CameraController.moves():
			return false
		camera.held = true
		camera.glide_over(_middle_of(at), zoom if zoom > 0.0 else camera.zoom.x, _for(LOOK_SECONDS))
		return true
	if _scene == null or not is_instance_valid(_scene) or _scene.get("shots") == null or not _scene.shots.moves():
		return false
	_scene.shots.show(at, INF, zoom, true, true)
	return true


static func _middle_of(at) -> Vector2:
	if at is Node2D:
		return at.global_position + (at.drawn_middle() if at.has_method("drawn_middle") else Vector2.ZERO)
	return at


## The drawing of a figure found by name: a CombatantSprite itself, an Inhabitant's (figure), a Guard's (sprite); or null.
static func _drawing_of(node):
	if node == null:
		return null
	if node is CombatantSprite:
		return node
	if node.has_method("figure"):
		return node.figure()
	var sprite = node.get("sprite")
	return sprite if sprite is CombatantSprite else null


## The AnimationPlayer called `wanted` in the scene directed: the fight's terrain and all, or the map.
func _animation_player(wanted: String) -> AnimationPlayer:
	var root: Node = _fight.get_parent() if in_a_fight() else _scene
	if root == null or not is_instance_valid(root):
		return null
	var found = root.find_child(wanted, true, false)
	if not found is AnimationPlayer:
		push_warning("Actors.animate: no AnimationPlayer called '%s' here." % wanted)
		return null
	return found


## Somebody of the fight's by name or key, as drawn: the standing first, else the fallen (a death of their own).
func _fighter_drawn(actor: String) -> Node2D:
	var wanted := actor.to_lower()
	var fallen = null
	for comb in _fight.combatants:
		if String(comb.get("name", "")).to_lower() != wanted and String(comb.get("combatant_key", "")).to_lower() != wanted:
			continue
		var sprite = comb.get("sprite")
		if sprite == null or not is_instance_valid(sprite):
			continue
		if comb.get("alive", false):
			return sprite
		fallen = sprite
	return fallen


# --- Doing the walking ---


func _start(actor: String, sprite: Node2D, path: Array, remove_when_done: bool):
	if path.is_empty():
		return
	_jobs[actor.to_lower()] = {
		"sprite": sprite,
		"path": path,
		"index": 0,
		"remove_when_done": remove_when_done
	}
	sprite.play_walk()


func _process(delta):
	if _jobs.is_empty():
		return
	for key in _jobs.keys():
		var job = _jobs[key]
		if not is_instance_valid(job.sprite):
			_jobs.erase(key)
			continue
		# A conversation skipped through: whoever is walking is where they were going (Directing a scene).
		var budget = INF if DialogueBalloon.skipping else WALK_SPEED * delta
		while budget > 0.0 and job.index < job.path.size():
			var target: Vector2 = job.path[job.index]
			var offset = target - job.sprite.position
			var distance = offset.length()
			if absf(offset.x) > 0.01:
				# Only a sideways run turns them, the same rule the party walks
				# by: heading straight up should not snap them back to facing
				# right.
				job.sprite.set_facing(offset.x < 0.0)
			if distance <= budget:
				# Clamped rather than stepped: a fixed step only lands on the
				# target when the distance happens to divide by it, and
				# otherwise walks past it and comes back, forever.
				job.sprite.position = target
				budget -= distance
				job.index += 1
			else:
				job.sprite.position += offset / distance * budget
				budget = 0.0
		if job.index >= job.path.size():
			_arrive(key, job)


func _arrive(key: String, job: Dictionary):
	_jobs.erase(key)
	if job.remove_when_done:
		if _spawned.has(key):
			_spawned.erase(key)
			job.sprite.queue_free()
		else:
			# Not ours to remove - the party is the player's. Out of sight is as
			# far as this goes.
			job.sprite.visible = false
		return
	job.sprite.play_idle()


# --- Finding things ---


## The character called `actor`, building one from the database if nothing on
## the map answers to the name.
func _actor(actor: String, may_spawn: bool = true) -> Node2D:
	# Nobody is walked, placed or turned but on a map: a fight's figures are the fight's to move (Directing a scene).
	if in_a_fight() or not _directing_a_map():
		push_warning("Actors: '%s' is walked, placed and turned only on a map." % actor)
		return null
	var key = actor.to_lower()
	if _spawned.has(key) and is_instance_valid(_spawned[key]):
		return _spawned[key]
	if _scene != null:
		var party = _scene.get("party")
		if party != null and party.has_method("sprite_for"):
			var member = party.sprite_for(actor)
			if member != null:
				return member
		var named = _find_named(_scene, actor)
		if named != null:
			return named
	if not may_spawn:
		push_warning("Actors: nobody called '%s' is in this scene." % actor)
		return null
	return _spawn(actor)


## The figure of `actor` on the map now, or null - never building one, and saying nothing if there is none: for what only looks
## (DialogueBalloon's speaker stepping up), where a speaker who is not on the map is no mistake.
func figure_of(actor: String) -> Node2D:
	if actor.is_empty():
		return null
	# In a fight's own words: somebody of the fight (Directing a scene).
	if in_a_fight():
		return _fighter_drawn(actor)
	var key = actor.to_lower()
	if _spawned.has(key) and is_instance_valid(_spawned[key]):
		return _spawned[key]
	if _scene == null or not is_instance_valid(_scene):
		return null
	var party = _scene.get("party")
	if party != null and party.has_method("sprite_for"):
		var member = party.sprite_for(actor)
		if member != null:
			return member
	return _find_named(_scene, actor)


## Any Node2D in the scene answering to `wanted`, so an NPC placed on the map by
## hand can be walked about without being in the party or the database.
func _find_named(node: Node, wanted: String) -> Node2D:
	for child in node.get_children():
		if child is Node2D and not (child is Waypoint) and child.name.to_lower() == wanted.to_lower():
			return child
		var found = _find_named(child, wanted)
		if found != null:
			return found
	return null


## A character built from the combatant database for this scene only - what
## makes a guard who exists for one conversation possible with nothing placed
## in advance.
func _spawn(actor: String) -> Node2D:
	if _scene == null or not CombatantDatabase.combatants.has(actor.to_lower()):
		push_warning("Actors: nobody called '%s' is in this scene, and the combatant database has no such key." % actor)
		return null
	var definition = CombatantDatabase.combatants[actor.to_lower()]
	var sprite = CombatantSprite.new()
	_scene.add_child(sprite)
	sprite.setup(definition.frames(), definition.map_still(), false)
	sprite.set_tint(definition.shown_tint())
	sprite.z_as_relative = false
	# Level with the party rather than above or below it, so a scene reads as
	# one group of people rather than two layers.
	sprite.z_index = ExplorationParty.PARTY_Z_TOP
	sprite.visible = false
	_spawned[actor.to_lower()] = sprite
	return sprite


## A world position from either a waypoint name or a tile.
func _point(where, y = null):
	if not is_instance_valid(_tile_map):
		return null
	if y != null:
		return _tile_map.map_to_local(Vector2i(int(where), int(y)))
	if typeof(where) == TYPE_VECTOR2I:
		return _tile_map.map_to_local(where)
	if typeof(where) == TYPE_VECTOR2:
		return where
	var found = _waypoint(String(where))
	return found.global_position if found != null else null


func _waypoint(wanted: String) -> Waypoint:
	return _find_waypoint(_scene, wanted) if _scene != null else null


func _find_waypoint(node: Node, wanted: String) -> Waypoint:
	for child in node.get_children():
		if child is Waypoint and child.matches(wanted):
			return child
		var found = _find_waypoint(child, wanted)
		if found != null:
			return found
	return null


func _tile(point: Vector2) -> Vector2i:
	return _tile_map.local_to_map(point)


## The route a scripted walk would take from one position to another. Guards on
## a stealth map patrol by it, so they go exactly where a scripted character
## could.
func route(from: Vector2, to: Vector2) -> Array:
	return _route(from, to)


## Where the waypoint called `wanted` stands in this scene, or null.
func waypoint_position(wanted: String):
	var found = _waypoint(wanted)
	return found.global_position if found != null else null


## The way there, as world positions. Straight there when there is no grid to
## think with, which is also what happens on a map with no tiles painted.
func _route(from: Vector2, to: Vector2) -> Array:
	var path: Array[Vector2] = []
	if _grid == null:
		path.append(to)
		return path
	var from_tile = _clamped_tile(_tile(from))
	var to_tile = _clamped_tile(_tile(to))
	if _grid.is_point_solid(to_tile):
		# Asked to stand where nobody can stand. Walking to the nearest place
		# they can is friendlier than refusing, and reads the same in the scene.
		to_tile = _nearest_open_tile(to_tile)
	if _grid.is_point_solid(from_tile):
		# Standing somewhere unwalkable - just off the map, mid-entrance. The
		# route starts wherever they can first legally be.
		from_tile = _nearest_open_tile(from_tile)
	for point in _grid.get_point_path(from_tile, to_tile):
		path.append(point)
	if path.is_empty():
		path.append(to)
	return path


func _clamped_tile(tile: Vector2i) -> Vector2i:
	var region = _grid.region
	return Vector2i(
		clampi(tile.x, region.position.x, region.position.x + region.size.x - 1),
		clampi(tile.y, region.position.y, region.position.y + region.size.y - 1)
	)


## The closest tile anyone can stand on, searched outward. Used when a scene
## names a spot that turns out to be a wall.
func _nearest_open_tile(around: Vector2i) -> Vector2i:
	var region = _grid.region
	var reach = maxi(region.size.x, region.size.y)
	for radius in range(1, reach):
		for x in range(around.x - radius, around.x + radius + 1):
			for y in range(around.y - radius, around.y + radius + 1):
				if maxi(absi(x - around.x), absi(y - around.y)) != radius:
					continue
				var tile = Vector2i(x, y)
				if region.has_point(tile) and not _grid.is_point_solid(tile):
					return tile
	return around


## The way out of the map nearest `from`: the tile to walk to, and which side
## of the map lies beyond it.
##
## Both, rather than just the tile, because the tile can be nudged inland when
## the edge itself is a cliff or a wall - and a nudged tile no longer says which
## way "out" was, which is how someone walking in once started from a tile in
## the middle of the map.
func _edge_towards(from: Vector2i) -> Dictionary:
	var region = _tile_map.get_used_rect()
	var left = from.x - region.position.x
	var right = region.position.x + region.size.x - 1 - from.x
	var top = from.y - region.position.y
	var bottom = region.position.y + region.size.y - 1 - from.y
	var nearest = mini(mini(left, right), mini(top, bottom))
	var edge = from
	var outward = Vector2i.DOWN
	if nearest == left:
		edge = Vector2i(region.position.x, from.y)
		outward = Vector2i.LEFT
	elif nearest == right:
		edge = Vector2i(region.position.x + region.size.x - 1, from.y)
		outward = Vector2i.RIGHT
	elif nearest == top:
		edge = Vector2i(from.x, region.position.y)
		outward = Vector2i.UP
	else:
		edge = Vector2i(from.x, region.position.y + region.size.y - 1)
	if _grid != null and _grid.is_point_solid(edge):
		edge = _nearest_open_tile(edge)
	return {"tile": edge, "outward": outward}


## Genuinely outside the map, off the side `way_out` names - where someone
## entering starts and someone leaving ends up.
##
## Measured from the map's own boundary rather than from the tile they walk in
## to, since that tile may be some way inland on a map with a ragged edge.
func _off_map_point(way_out: Dictionary) -> Vector2:
	var region = _tile_map.get_used_rect()
	var tile: Vector2i = way_out.tile
	var outward: Vector2i = way_out.outward
	var beyond = tile
	if outward == Vector2i.LEFT:
		beyond = Vector2i(region.position.x - OFF_MAP_TILES, tile.y)
	elif outward == Vector2i.RIGHT:
		beyond = Vector2i(region.position.x + region.size.x - 1 + OFF_MAP_TILES, tile.y)
	elif outward == Vector2i.UP:
		beyond = Vector2i(tile.x, region.position.y - OFF_MAP_TILES)
	else:
		beyond = Vector2i(tile.x, region.position.y + region.size.y - 1 + OFF_MAP_TILES)
	return _tile_map.map_to_local(beyond)
