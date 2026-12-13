extends Node
## Autoload. Plays a quick time event (QuickTimeDefinition) over whatever is on
## screen, and answers whether it was done in time:
##
##     var done_in_time: bool = await QuickTime.run(definition)
##
## In a fight Combat asks it (Combat "Quick time"); a conversation starts one by
## key and reads the answer back:
##
##     do QuickTime.start("dodge_the_bolt")
##     if QuickTime.passed
##
## which also leaves the flag qte:<key> set to how it went.
##
## The world waits while it is up - the tree is paused, unless something else
## already paused it - and it takes every key and button pressed meanwhile, so
## nothing underneath hears them. Over a network nothing stops for it: only
## this machine's own party stands, as for any menu (MenuPause, Net) - and one
## that is the other machine's player's to play is played there
## (Net.quick_time_by).
##
## With nobody to press anything - the headless test harness - it answers at
## once: `answer` if a test has set one, and otherwise false. False is what the
## game did before there were quick time events (a blow taken in full, a throw
## thrown as written), so no suite has to know they exist. A test that wants
## the real thing sets `play_headless` and presses with press().
##
## Before the panel comes up there is a wind-up, the same for every quick time
## (below, "The wind-up"), and in a sequence a wrong key costs time rather than
## the try ("A wrong key").

signal finished(done_in_time: bool)

## Over Hacking's (35), which a quick time event never starts from; under the
## journal (40).
const LAYER := 36
const BUTTONS: Array[StringName] = [&"qte_north", &"qte_east", &"qte_south", &"qte_west"]
const FOLDER := "res://data/quick_times/"
## How long "Done!" or "Too late" stays up.
const RESULT_HOLD := 0.45

const BACK := Color("141019")
const EDGE := Color("f0d060")
const TEXT := Color("f4ecd8")
const DIM := Color("8a8070")
const GOOD := Color("8fe0a0")
const BAD := Color("ff7070")

## Whether the last one start() played was done in time.
var passed := false
## For tests: 1 passes every one, 0 fails every one, -1 plays it.
var answer := -1
## For tests: play it for real even headless, pressed with press().
var play_headless := false

var _def: QuickTimeDefinition = null
var _running := false
var _done := false
var _wanted: Array[StringName] = []
var _at := 0
var _presses := 0
var _elapsed := 0.0
var _zone_centre := 0.5
var _paused_here := false
var _winding := false
var _rng := RandomNumberGenerator.new()

var _layer: CanvasLayer = null
var _root: Control = null
var _edges: ColorRect = null
var _panel: PanelContainer = null
var _faces: Array = []
var _prompt: Label = null
var _row: HBoxContainer = null
var _clock: ProgressBar = null
var _mash: ProgressBar = null
var _track: Control = null
var _zone: ColorRect = null
var _marker: ColorRect = null
var _verdict: Label = null


func _ready():
	process_mode = Node.PROCESS_MODE_ALWAYS


func running() -> bool:
	return _running


## Plays the quick time event saved as `key` in res://data/quick_times/, for a
## conversation: sets `passed`, and the flag qte:<key>.
func start(key: String) -> bool:
	var definition: QuickTimeDefinition = load(FOLDER + key + ".tres") if ResourceLoader.exists(FOLDER + key + ".tres") else null
	if definition == null:
		push_warning("QuickTime.start('%s'): there is no such quick time event in %s." % [key, FOLDER])
		passed = false
		return false
	# Over a network, whoever began the conversation plays it, on their machine.
	passed = await Net.quick_time_by(Net.conversation_starter(), definition)
	Campaign.set_flag("qte:" + key, passed)
	return passed


## Plays `definition`, and answers whether it was done in time. `focus` is who it
## is about, as places in the world - whoever reacts first, then anybody else
## involved - for the wind-up to lean in on and the panel to come up beside; with
## none, the middle of the screen. `slows` slows the world for the wind-up its
## own way, called with (seconds, share) - a fight's (Combat.slow_motion) - else
## the engine's time is slowed when nothing else has it.
func run(definition: QuickTimeDefinition, focus: Array = [], slows: Callable = Callable()) -> bool:
	if definition == null or _running:
		return false
	if answer != -1 or (DisplayServer.get_name() == "headless" and not play_headless):
		await get_tree().process_frame
		return answer == 1
	_def = definition
	_running = true
	_done = false
	_winding = true
	wrong_keys = 0
	_rng.randomize()
	_at = 0
	_presses = 0
	_elapsed = 0.0
	_wanted = []
	match _def.kind:
		QuickTimeDefinition.Kind.SEQUENCE:
			for i in maxi(_def.count, 1):
				_wanted.append(_any_button())
		QuickTimeDefinition.Kind.TIMING:
			_wanted.append(_any_button())
			var half := _def.zone * 0.5
			_zone_centre = _rng.randf_range(0.15 + half, 0.85 - half)
		_:
			_wanted.append(_any_button())
	var net = get_node_or_null("/root/Net")
	var as_a_menu: bool = net != null and net.with_another()
	_make_layer()
	await _wind_up(focus, slows)
	_winding = false
	if as_a_menu:
		MenuPause.hold(self)
	elif not get_tree().paused:
		get_tree().paused = true
		_paused_here = true
	_build()
	GameSounds.loop(&"hack_clock_urgent")
	var done_in_time: bool = await finished
	GameSounds.stop_loop()
	_close()
	if as_a_menu:
		MenuPause.release(self)
	if _paused_here:
		get_tree().paused = false
	_paused_here = false
	_lean_back()
	_running = false
	return done_in_time


## One of the four, never the same order twice: which are asked for is rolled each time, whatever the kind (the designer, 2026-12-10:
## "quick time event inputs should be randomised. I still get to choose the amount and duration" - the definition's Count and Time).
func _any_button() -> StringName:
	return BUTTONS[_rng.randi() % BUTTONS.size()]


## Seconds left on the clock of the one up now - for a test.
func time_left() -> float:
	return maxf(_def.time - _elapsed, 0.0) if _def != null else 0.0


## What has to be pressed now - for a test, and the screen.
func wanted() -> StringName:
	return _wanted[mini(_at, _wanted.size() - 1)] if not _wanted.is_empty() else &""


## Where the Timing marker is, 0 to 1 along the bar.
func marker() -> float:
	if _def == null:
		return 0.0
	var sweep := fmod(_elapsed * _def.speed, 2.0)
	return sweep if sweep <= 1.0 else 2.0 - sweep


## Whether the Timing marker is in the zone now.
func in_zone() -> bool:
	return absf(marker() - _zone_centre) <= _def.zone * 0.5


## The zone's middle, 0 to 1 along the bar - for a test to wait for.
func zone_centre() -> float:
	return _zone_centre


## Presses `action`, as the player would. Nothing while it winds up.
func press(action: StringName):
	if not _running or _done or _winding:
		return
	match _def.kind:
		QuickTimeDefinition.Kind.PRESS:
			_end(action == _wanted[0])
		QuickTimeDefinition.Kind.SEQUENCE:
			if action != _wanted[_at]:
				_wrong_key()
				return
			_at += 1
			_refresh()
			if _at >= _wanted.size():
				_end(true)
		QuickTimeDefinition.Kind.MASH:
			if action != _wanted[0]:
				return
			_presses += 1
			_refresh()
			if _presses >= _def.count:
				_end(true)
		QuickTimeDefinition.Kind.TIMING:
			_end(action == _wanted[0] and in_zone())


## --- A wrong key ---
##
## In a sequence a wrong key costs WRONG_KEY_SECONDS off the clock, not the try (the designer, 2026-12-07, suggestion 3): the key
## wanted shakes and flushes red, a refusal sounds and a pad taps, and the next right one goes on from where it was. The clock run out
## by them is "Too late!" as any other. A single press is still one try, and mashing never minded a wrong one. PROPOSAL.
const WRONG_KEY_SECONDS := 0.4
const WRONG_SHAKE_SECONDS := 0.28
const WRONG_SHAKE_DEGREES := 7.0
## For a test: wrong keys pressed in the one up now.
var wrong_keys := 0


func _wrong_key():
	wrong_keys += 1
	_elapsed += WRONG_KEY_SECONDS
	if _clock != null:
		_clock.value = maxf(_def.time - _elapsed, 0.0)
	if _elapsed >= _def.time:
		_end(false)
		return
	if DisplayServer.get_name() == "headless":
		return
	MapFeel.sound(&"refused")
	Rumble.tap(0.3, 0.08)
	if _at >= _faces.size() or not is_instance_valid(_faces[_at]):
		return
	var face: Control = _faces[_at]
	face.pivot_offset = face.size * 0.5
	face.modulate = Color(BAD, 1.0).lerp(Color.WHITE, 0.25)
	var shake := face.create_tween().set_ignore_time_scale(true)
	var step := WRONG_SHAKE_SECONDS / 4.0
	var swing := WRONG_SHAKE_DEGREES * Comfort.share(Comfort.SHAKE)
	shake.tween_property(face, "rotation_degrees", -swing, step)
	shake.tween_property(face, "rotation_degrees", swing * 0.8, step)
	shake.tween_property(face, "rotation_degrees", -swing * 0.4, step)
	shake.tween_property(face, "rotation_degrees", 0.0, step)
	face.create_tween().set_ignore_time_scale(true).tween_property(face, "modulate", Color.WHITE, WRONG_SHAKE_SECONDS * 1.5)


func _input(event: InputEvent):
	if not _running:
		return
	# Nothing underneath hears anything while it is up.
	if event is InputEventKey or event is InputEventJoypadButton or event is InputEventMouseButton:
		get_viewport().set_input_as_handled()
	if _done or _winding:
		return
	for action in BUTTONS:
		if event.is_action_pressed(action, false, true):
			press(action)
			return


func _process(delta: float):
	if not _running or _done or _winding:
		return
	_elapsed += delta
	if _clock != null:
		_clock.value = maxf(_def.time - _elapsed, 0.0)
	if _marker != null and _track != null:
		_marker.position.x = marker() * (_track.size.x - _marker.size.x)
	if _elapsed >= _def.time:
		_end(false)


func _end(done_in_time: bool):
	if _done:
		return
	_done = true
	if _verdict != null:
		_verdict.text = "Done!" if done_in_time else "Too late!" if _elapsed >= _def.time else "Missed!"
		_verdict.text = ("✓  " if done_in_time else "×  ") + _verdict.text
		_verdict.add_theme_color_override("font_color", GOOD if done_in_time else BAD)
	if DisplayServer.get_name() != "headless":
		await get_tree().create_timer(RESULT_HOLD, true, false, true).timeout
	finished.emit(done_in_time)


## --- The wind-up ---
##
## Before the panel comes up (the designer, 2026-12-07, suggestions 1 and 5 of how to ready a player for one): for WIND_UP_SECONDS
## the world slows (`slows`, else the engine's time when nothing else has it), the view leans in on who it is about
## (CameraController.lean_in about the middle of `focus`) with a small shake, the edges of the screen darken, clearest about whoever
## reacts, a sting plays - SoundBank "quick_time_comes", the same for every quick time, a stand-in while it is empty - and a pad
## rumbles. Then the panel, beside whoever reacts (`panel_place`), and the view leans back out once it is gone. Every part asks
## Comfort first (the shake, the lean, the slowing and the rumble each its own dial); nothing of it is rolled or decides anything.
## Headless none of it happens, though it is counted (`wind_ups`, `last_lead`). `winds_up` is its switch. Every number PROPOSAL.

static var winds_up := true
const WIND_UP_SECONDS := 0.4
## How far the view leans in, as a share of its zoom; how hard it shakes, in screen pixels; how slow the world runs meanwhile; how
## hard a pad rumbles.
const WIND_UP_ZOOM := 0.07
const WIND_UP_SHAKE := 3.0
const WIND_UP_SLOW := 0.33
const WIND_UP_RUMBLE := 0.45
const LEAN_BACK_SECONDS := 0.3
## The darkened edges: how dark at the edges and about whoever reacts, once wound up.
const EDGES_DARK := 0.62
const EDGES_CLEAR := 0.1
## The panel: this far to the side of whoever reacts, and never nearer the screen's edge than this.
const PANEL_GAP := 90.0
const PANEL_MARGIN := 24.0
const SOUND := &"quick_time_comes"

## For a test: how many wind-ups there have been, and the last: {"focus", "beside", "slowed", "leaned"}.
var wind_ups := 0
var last_lead := {}
var _leaned_camera: Camera2D = null
var _slowed_here := false
var _beside := Vector2.INF

const EDGES_SHADER := """
shader_type canvas_item;
uniform float strength = 0.0;
uniform float dark = 0.62;
uniform float clear = 0.1;
uniform vec2 focus = vec2(0.5);
uniform float aspect = 1.78;
void fragment() {
	vec2 away = (UV - focus) * vec2(aspect, 1.0);
	float far = smoothstep(0.18, 0.95, length(away));
	COLOR = vec4(0.0, 0.0, 0.0, mix(clear, dark, far) * strength);
}
"""


func _wind_up(focus: Array, slows: Callable):
	wind_ups += 1
	var points: Array = focus.filter(func(point): return point is Vector2 and (point as Vector2).is_finite())
	_beside = _on_screen(points[0]) if not points.is_empty() else Vector2.INF
	last_lead = {"focus": points, "beside": _beside, "slowed": false, "leaned": false}
	if DisplayServer.get_name() == "headless" or not winds_up:
		_show_edges(1.0, 0.0)
		return
	var sting: AudioStream = GameSounds.stream(SOUND)
	if sting != null:
		GameSounds.play(SOUND)
	else:
		GameSounds.play_stream(PlaceholderSounds.make(String(SOUND)), -6.0)
	Rumble.thump(WIND_UP_RUMBLE, WIND_UP_SECONDS * 0.6)
	var camera := get_viewport().get_camera_2d()
	if camera != null and camera.has_method("lean_in"):
		camera.lean_in(_middle_of(points), WIND_UP_ZOOM, WIND_UP_SECONDS)
		camera.shake(WIND_UP_SHAKE)
		_leaned_camera = camera
		last_lead.leaned = true
	if Comfort.slow_motion():
		if slows.is_valid():
			slows.call(WIND_UP_SECONDS, WIND_UP_SLOW)
			last_lead.slowed = true
		elif is_equal_approx(Engine.time_scale, 1.0):
			Engine.time_scale = WIND_UP_SLOW
			_slowed_here = true
			last_lead.slowed = true
	_show_edges(1.0, WIND_UP_SECONDS)
	await get_tree().create_timer(WIND_UP_SECONDS, true, false, true).timeout
	if _slowed_here and is_equal_approx(Engine.time_scale, WIND_UP_SLOW):
		Engine.time_scale = 1.0
	_slowed_here = false
	if _leaned_camera != null and is_instance_valid(_leaned_camera) and _leaned_camera.has_method("still_the_shake"):
		_leaned_camera.still_the_shake()
	# Leaned in, whoever reacts has moved on the screen: the panel goes beside where they are now.
	if not points.is_empty():
		_beside = _on_screen(points[0])
		last_lead.beside = _beside
		_show_edges(1.0, 0.0)


## The view goes back out, once the panel is gone and the world goes on.
func _lean_back():
	if _leaned_camera != null and is_instance_valid(_leaned_camera) and _leaned_camera.has_method("lean_back"):
		_leaned_camera.lean_back(LEAN_BACK_SECONDS)
	_leaned_camera = null


## A place in the world on the screen, as this layer has it.
func _on_screen(point: Vector2) -> Vector2:
	return get_viewport().get_canvas_transform() * point


func _middle_of(points: Array) -> Vector2:
	if points.is_empty():
		return Vector2.INF
	var box := Rect2(points[0], Vector2.ZERO)
	for point in points:
		box = box.expand(point)
	return box.get_center()


## Where a panel of `size` goes on a screen of `screen` to be beside `beside` (a place on the screen; not finite, the middle): to
## whichever side of them has more room, level with them, kept PANEL_MARGIN from the edges - and above or below them when the
## screen is too narrow for either side.
static func panel_place(beside: Vector2, size: Vector2, screen: Vector2) -> Vector2:
	var centred := ((screen - size) * 0.5).floor()
	if not beside.is_finite():
		return centred
	var low := Vector2(PANEL_MARGIN, PANEL_MARGIN)
	var high := (screen - size - low).max(low)
	var x := beside.x + PANEL_GAP if beside.x < screen.x * 0.5 else beside.x - PANEL_GAP - size.x
	var place := Vector2(x, beside.y - size.y * 0.5).clamp(low, high)
	if Rect2(place, size).grow(PANEL_GAP * 0.5).has_point(beside):
		var y := beside.y + PANEL_GAP if beside.y < screen.y * 0.5 else beside.y - PANEL_GAP - size.y
		place = Vector2(centred.x, y).clamp(low, high)
	return place.floor()


## --- The screen ---

## The layer, with the edges ready to darken: made before the wind-up, which darkens them.
func _make_layer():
	_layer = CanvasLayer.new()
	_layer.layer = LAYER
	_layer.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(_layer)
	_root = Control.new()
	_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	_root.mouse_filter = Control.MOUSE_FILTER_STOP
	_layer.add_child(_root)
	_edges = ColorRect.new()
	_edges.set_anchors_preset(Control.PRESET_FULL_RECT)
	_edges.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_edges)
	if DisplayServer.get_name() == "headless" or not winds_up:
		# Plainly, as it always was.
		_edges.color = Color(0, 0, 0, 0.35)
		return
	var shader := Shader.new()
	shader.code = EDGES_SHADER
	var look := ShaderMaterial.new()
	look.shader = shader
	look.set_shader_parameter("dark", EDGES_DARK)
	look.set_shader_parameter("clear", EDGES_CLEAR)
	_edges.material = look


## The edges darkened to `strength`, over `seconds`, clearest about whoever reacts.
func _show_edges(strength: float, seconds: float):
	var look: ShaderMaterial = _edges.material as ShaderMaterial if _edges != null else null
	if look == null:
		return
	var screen := get_viewport().get_visible_rect().size
	look.set_shader_parameter("aspect", screen.x / maxf(screen.y, 1.0))
	look.set_shader_parameter("focus", (_beside / screen) if _beside.is_finite() else Vector2(0.5, 0.5))
	if seconds <= 0.0:
		look.set_shader_parameter("strength", strength)
		return
	var fade := _edges.create_tween().set_ignore_time_scale(true)
	fade.tween_method(func(value: float): look.set_shader_parameter("strength", value), 0.0, strength, seconds)


func _build():
	var panel := PanelContainer.new()
	_panel = panel
	var style := StyleBoxFlat.new()
	style.bg_color = BACK
	style.border_color = EDGE
	style.set_border_width_all(3)
	style.set_corner_radius_all(8)
	style.set_content_margin_all(20)
	panel.add_theme_stylebox_override("panel", style)
	panel.custom_minimum_size.x = 460
	_root.add_child(panel)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 12)
	column.alignment = BoxContainer.ALIGNMENT_CENTER
	panel.add_child(column)
	_prompt = Label.new()
	_prompt.text = _def.prompt if _def.prompt != "" else _default_prompt()
	_prompt.theme_type_variation = GameFonts.HEADER
	_prompt.add_theme_font_size_override("font_size", 34)
	_prompt.add_theme_color_override("font_color", EDGE)
	_prompt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(_prompt)
	var how := Label.new()
	how.text = _how_text()
	how.add_theme_color_override("font_color", DIM)
	how.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(how)
	_row = HBoxContainer.new()
	_row.alignment = BoxContainer.ALIGNMENT_CENTER
	_row.add_theme_constant_override("separation", 10)
	column.add_child(_row)
	if _def.kind == QuickTimeDefinition.Kind.TIMING:
		_track = Control.new()
		_track.custom_minimum_size = Vector2(420, 28)
		column.add_child(_track)
		var bar := ColorRect.new()
		bar.color = Color(1, 1, 1, 0.12)
		bar.set_anchors_preset(Control.PRESET_FULL_RECT)
		_track.add_child(bar)
		_zone = ColorRect.new()
		_zone.color = Color(GOOD, 0.55)
		_zone.position = Vector2((_zone_centre - _def.zone * 0.5) * 420.0, 0)
		_zone.size = Vector2(_def.zone * 420.0, 28)
		_track.add_child(_zone)
		var bracket := FieldGuide.note(_zone, "⟨ ◆ ⟩", 18)
		bracket.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		bracket.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_marker = ColorRect.new()
		_marker.color = TEXT
		_marker.size = Vector2(6, 28)
		_track.add_child(_marker)
	if _def.kind == QuickTimeDefinition.Kind.MASH:
		_mash = ProgressBar.new()
		_mash.max_value = _def.count
		_mash.show_percentage = false
		_mash.custom_minimum_size = Vector2(420, 14)
		column.add_child(_mash)
	_clock = ProgressBar.new()
	_clock.max_value = _def.time
	_clock.value = _def.time
	_clock.show_percentage = false
	_clock.custom_minimum_size = Vector2(420, 8)
	column.add_child(_clock)
	_verdict = Label.new()
	_verdict.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_verdict.add_theme_font_size_override("font_size", 22)
	column.add_child(_verdict)
	_refresh()
	_place_panel()
	# Once more after the first layout, in case anything in it came out a different size.
	_place_panel.call_deferred()


## The panel beside whoever reacts (panel_place).
func _place_panel():
	if _panel == null or not is_instance_valid(_panel):
		return
	var size := _panel.get_combined_minimum_size()
	_panel.size = size
	_panel.position = panel_place(_beside, size, get_viewport().get_visible_rect().size)


## Where the panel is on the screen now: for a test.
func panel_rect() -> Rect2:
	return _panel.get_rect() if _panel != null and is_instance_valid(_panel) else Rect2()


func _refresh():
	if _row == null:
		return
	for child in _row.get_children():
		_row.remove_child(child)
		child.queue_free()
	_faces = []
	for i in _wanted.size():
		var face := PanelContainer.new()
		var look := StyleBoxFlat.new()
		var current := i == _at or _def.kind != QuickTimeDefinition.Kind.SEQUENCE
		look.bg_color = Color(EDGE, 0.25) if current else (Color(GOOD, 0.2) if i < _at else Color(1, 1, 1, 0.06))
		look.border_color = EDGE if current else DIM
		look.set_border_width_all(2)
		look.set_corner_radius_all(6)
		look.set_content_margin_all(10)
		face.add_theme_stylebox_override("panel", look)
		var label := Label.new()
		label.text = _button_name(_wanted[i])
		label.add_theme_font_size_override("font_size", 24)
		label.add_theme_color_override("font_color", TEXT if current else DIM)
		face.add_child(label)
		_row.add_child(face)
		_faces.append(face)
	if _mash != null:
		_mash.value = _presses


func _close():
	if _layer != null and is_instance_valid(_layer):
		_layer.queue_free()
	_layer = null
	_root = null
	_edges = null
	_panel = null
	_faces = []
	_row = null
	_clock = null
	_mash = null
	_track = null
	_zone = null
	_marker = null
	_verdict = null
	_prompt = null


## The button as whatever was used last names it - the arrow key, or the pad's.
func _button_name(action: StringName) -> String:
	var pad = get_node_or_null("/root/Pad")
	var named: String = pad.key(action) if pad != null else ""
	return named if named != "" else String(action).trim_prefix("qte_").capitalize()


func _default_prompt() -> String:
	match _def.kind:
		QuickTimeDefinition.Kind.MASH:
			return "Keep pressing!"
		QuickTimeDefinition.Kind.TIMING:
			return "Now!"
	return "Quick!"


func _how_text() -> String:
	match _def.kind:
		QuickTimeDefinition.Kind.SEQUENCE:
			return "Press quickly"
		QuickTimeDefinition.Kind.MASH:
			return "Tap %s × %d · release between presses" % [_button_name(wanted()), _def.count]
		QuickTimeDefinition.Kind.TIMING:
			return "Press %s as the marker crosses ◆" % _button_name(wanted())
	return "Press it"
