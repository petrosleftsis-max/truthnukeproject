extends RefCounted
class_name GameSounds
## Plays the sounds in audio/sound_bank.tres (SoundBank). Static, so a tool script and anything
## else can ask without an autoload; the players live under the root, made as first needed, and
## carry on through a pause and a change of scene. Nothing here touches a fight's rolls.

const BANK := "res://audio/sound_bank.tres"
const VOICES := 6
## The same sound asked for again within this long is the one sound.
const SAME_MS := 70
const SLICE_FADE_SECONDS := 0.25

static var _bank: SoundBank = null
static var _holder: Node = null
static var _players: Array = []
static var _next := 0
static var _looping: AudioStreamPlayer = null
static var _looping_slot: StringName = &""
static var _last_at := {}


## The bank.
static func bank() -> SoundBank:
	if _bank == null:
		_bank = load(BANK)
	return _bank


## What fills `slot`, or null.
static func stream(slot: StringName) -> AudioStream:
	return bank().get(slot) if bank() != null else null


## Plays what fills `slot`, if anything does.
static func play(slot: StringName, volume_db: float = 0.0) -> AudioStreamPlayer:
	var sound := stream(slot)
	if sound == null:
		return null
	var now := Time.get_ticks_msec()
	if now - int(_last_at.get(slot, -SAME_MS - 1)) <= SAME_MS:
		return null
	_last_at[slot] = now
	return _start(sound, volume_db)


## Plays `sound`, whatever it is, on the bank's players.
static func play_stream(sound: AudioStream, volume_db: float = 0.0):
	if sound != null:
		_start(sound, volume_db)


## `seconds` of what fills `slot`, from anywhere in it, fading out: for a long sound where a
## moment of it is all that happened (rummaging through a bag).
static func play_slice(slot: StringName, seconds: float, volume_db: float = 0.0):
	var sound := stream(slot)
	if sound == null:
		return
	var player := _start(sound, volume_db, randf() * maxf(sound.get_length() - seconds, 0.0))
	if player == null:
		return
	var fade := player.create_tween()
	fade.tween_interval(maxf(seconds - SLICE_FADE_SECONDS, 0.0))
	fade.tween_property(player, "volume_db", volume_db - 40.0, SLICE_FADE_SECONDS)
	fade.tween_callback(player.stop)


## Loops what fills `slot` until stop_loop: one at a time, a new one in its place.
static func loop(slot: StringName, volume_db: float = 0.0):
	if _looping_slot == slot and _looping != null and is_instance_valid(_looping) and _looping.playing:
		return
	stop_loop()
	var sound := looped(stream(slot))
	if sound == null:
		return
	_looping = _start(sound, volume_db)
	_looping_slot = slot


## `sound` made to go round and round: itself when it already does, else a copy that does, since the same file may be played once
## somewhere else. A WAV imported with no loop of its own has one from 0 to 0, and only told to loop it plays silence (as Music
## found out): the whole of it is the loop then. Null for null.
static func looped(sound: AudioStream) -> AudioStream:
	if sound is AudioStreamWAV:
		if sound.loop_mode != AudioStreamWAV.LOOP_DISABLED and sound.loop_end > sound.loop_begin:
			return sound
		var wave: AudioStreamWAV = sound.duplicate()
		wave.loop_mode = AudioStreamWAV.LOOP_FORWARD
		wave.loop_begin = 0
		wave.loop_end = int(wave.get_length() * wave.mix_rate)
		return wave
	if sound != null and "loop" in sound and not sound.loop:
		var copy: AudioStream = sound.duplicate()
		copy.loop = true
		return copy
	return sound


static func stop_loop():
	if _looping != null and is_instance_valid(_looping):
		_looping.stop()
	_looping = null
	_looping_slot = &""


## What is looping now, for a test.
static func looping() -> StringName:
	return _looping_slot


## Whether it was the last slot asked for, within `ms`: for a test.
static func heard(slot: StringName, ms: int = 2000) -> bool:
	return Time.get_ticks_msec() - int(_last_at.get(slot, -ms - 1)) <= ms


## Keeps `button` from clicking: it makes a sound of its own, or none is wanted.
static func quiet(button: BaseButton):
	button.set_meta(&"quiet_press", true)


## Every button in the game clicks from now on, and gold makes its sound. Once, from an autoload.
static func listen(tree: SceneTree):
	if not tree.node_added.is_connected(_on_node_added):
		tree.node_added.connect(_on_node_added)


static func _on_node_added(node: Node):
	if node is BaseButton:
		node.pressed.connect(_pressed.bind(node))


static func _pressed(button: BaseButton):
	if not button.has_meta(&"quiet_press"):
		play(&"menu_press")


static func _start(sound: AudioStream, volume_db: float, from: float = 0.0) -> AudioStreamPlayer:
	var player := _free_player()
	if player == null:
		return null
	player.stream = sound
	player.volume_db = volume_db
	# Whoever pitched it last (MapFeel.sound) does not pitch this one.
	player.pitch_scale = 1.0
	player.play(from)
	return player


## --- Sound with a place (SoundFollows) ---
##
## The same, heard from `at` in the world: from its side of the screen, quieter off it, gone well past it, dulled behind a wall
## (SoundFollows.place). For what happens somewhere - a door, a splash, a lamp put out; the interface's own sounds stay in the
## middle.
const VOICES_PLACED := 6
static var _players_placed: Array = []
static var _next_placed := 0


## Plays what fills `slot` from `at`. Nothing when nothing fills it, or it is too far off the screen to be heard.
static func play_at(slot: StringName, at: Vector2, volume_db: float = 0.0) -> AudioStreamPlayer2D:
	var sound := stream(slot)
	if sound == null:
		return null
	var now := Time.get_ticks_msec()
	if now - int(_last_at.get(slot, -SAME_MS - 1)) <= SAME_MS:
		return null
	_last_at[slot] = now
	return _start_at(sound, at, volume_db)


static func _start_at(sound: AudioStream, at: Vector2, volume_db: float, from: float = 0.0) -> AudioStreamPlayer2D:
	if not _holder_ready():
		return null
	var player: AudioStreamPlayer2D = null
	for each in _players_placed:
		if not each.playing:
			player = each
			break
	if player == null:
		_next_placed = (_next_placed + 1) % _players_placed.size()
		player = _players_placed[_next_placed]
	if not SoundFollows.place(player, at, volume_db):
		return null
	player.stream = sound
	player.pitch_scale = 1.0
	player.play(from)
	return player


## The players' holder under the root, made the first time: true once it is in the tree to play from.
static func _holder_ready() -> bool:
	if _holder == null or not is_instance_valid(_holder):
		var tree := Engine.get_main_loop() as SceneTree
		if tree == null or tree.root == null:
			return false
		_holder = Node.new()
		_holder.name = "GameSounds"
		_holder.process_mode = Node.PROCESS_MODE_ALWAYS
		tree.root.add_child.call_deferred(_holder)
		_players = []
		for i in VOICES:
			var made := AudioStreamPlayer.new()
			if AudioServer.get_bus_index(&"SFX") >= 0:
				made.bus = &"SFX"
			_holder.add_child(made)
			_players.append(made)
		_players_placed = []
		for i in VOICES_PLACED:
			var placed := AudioStreamPlayer2D.new()
			_holder.add_child(placed)
			_players_placed.append(placed)
	return _holder.is_inside_tree()


static func _free_player() -> AudioStreamPlayer:
	if not _holder_ready():
		return null
	for player in _players:
		if not player.playing:
			return player
	_next = (_next + 1) % _players.size()
	var oldest: AudioStreamPlayer = _players[_next]
	return null if oldest == _looping else oldest
