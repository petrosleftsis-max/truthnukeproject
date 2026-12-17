extends CanvasLayer
## What a scene is staged with (the designer's Evergrove pass, 2026-12-17, brief section 4; PROPOSAL; `docs/scenes.md`): the screen
## faded to a colour and back, a flash, bars at the top and the bottom, and the picture frozen and drained - over the world and its
## interface and under a conversation's balloon, so a line can be read over black or over the frozen picture. Asked through Actors'
## "Directing" commands (`do Actors.fade_out(1.5)`); made by Actors as first needed, one for the game, under the root. A scene changed
## puts all of it away (SceneTransition covers the change with its own black). Only to look at: nothing here decides anything, and
## over a network each machine's goes its own way. Headless nothing is drawn or waited for, unless `plays_headless`, but what it was
## asked is kept for a suite (`faded`, `frozen`, `bars_in`, `flashes`).

const LAYER := 28
## How much of the screen's height each bar takes.
const BAR_SHARE := 0.11
## How much colour the frozen picture keeps, and what it is tinted.
const FREEZE_DRAIN := 0.85
const FREEZE_TINT := Color(0.86, 0.9, 1.0)

const STILL_SHADER := """
shader_type canvas_item;
uniform float drain = 0.85;
uniform vec4 tint : source_color = vec4(0.86, 0.9, 1.0, 1.0);
void fragment() {
	vec4 picture = texture(TEXTURE, UV);
	float grey = dot(picture.rgb, vec3(0.299, 0.587, 0.114));
	COLOR = vec4(mix(picture.rgb, vec3(grey), drain) * tint.rgb, 1.0);
}
"""

static var plays_headless := false

## How covered the screen is now (0 clear, 1 the colour faded to), whether the picture is frozen, whether the bars are in, and how
## many flashes there have been: for a suite.
var faded := 0.0
var frozen := false
var bars_in := false
var flashes := 0

var _cover: ColorRect = null
var _still: TextureRect = null
var _bars: Array = []
var _fade: Tween = null
var _bar_tween: Tween = null
var _scene_seen: Node = null


static func shown() -> bool:
	return plays_headless or DisplayServer.get_name() != "headless"


func _ready():
	layer = LAYER
	process_mode = Node.PROCESS_MODE_ALWAYS
	_still = TextureRect.new()
	_still.name = "Still"
	_still.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_still.set_anchors_preset(Control.PRESET_FULL_RECT)
	_still.stretch_mode = TextureRect.STRETCH_SCALE
	_still.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	var material := ShaderMaterial.new()
	var shader := Shader.new()
	shader.code = STILL_SHADER
	material.shader = shader
	material.set_shader_parameter("drain", FREEZE_DRAIN)
	material.set_shader_parameter("tint", FREEZE_TINT)
	_still.material = material
	_still.visible = false
	add_child(_still)
	_cover = ColorRect.new()
	_cover.name = "Cover"
	_cover.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_cover.set_anchors_preset(Control.PRESET_FULL_RECT)
	_cover.color = Color(0, 0, 0, 0)
	add_child(_cover)
	for i in 2:
		var bar := ColorRect.new()
		bar.name = "Bar%d" % i
		bar.color = Color.BLACK
		bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
		bar.set_anchors_preset(Control.PRESET_TOP_WIDE if i == 0 else Control.PRESET_BOTTOM_WIDE)
		bar.visible = false
		add_child(bar)
		_bars.append(bar)
	_scene_seen = get_tree().current_scene


func _process(_delta: float):
	# A scene changed: whatever was staged for the last one is put away.
	if get_tree().current_scene != _scene_seen:
		_scene_seen = get_tree().current_scene
		clear()


## Fades the screen to `colour` over `seconds`, and waits.
func fade_to(colour: Color, seconds: float) -> void:
	faded = 1.0
	if not shown():
		return
	if _fade != null and _fade.is_valid():
		_fade.kill()
	var from := _cover.color
	if from.a <= 0.01:
		from = Color(colour, 0.0)
	_cover.color = from
	_fade = create_tween()
	_fade.tween_property(_cover, "color", Color(colour, 1.0), maxf(seconds, 0.01))
	await _fade.finished


## Fades the screen back from whatever it was faded to, over `seconds`, and waits.
func fade_back(seconds: float) -> void:
	faded = 0.0
	if not shown():
		return
	if _fade != null and _fade.is_valid():
		_fade.kill()
	_fade = create_tween()
	_fade.tween_property(_cover, "color", Color(_cover.color, 0.0), maxf(seconds, 0.01))
	await _fade.finished


## The screen flashes `colour` and fades back over `seconds` (Comfort's Flashes dial says how strongly), and waits.
func flash(colour: Color, seconds: float) -> void:
	flashes += 1
	if not shown() or faded > 0.0:
		return
	var strength := Comfort.share(Comfort.FLASHES)
	if strength <= 0.0:
		return
	if _fade != null and _fade.is_valid():
		_fade.kill()
	_cover.color = Color(colour, clampf(strength, 0.0, 1.0))
	_fade = create_tween()
	_fade.tween_property(_cover, "color", Color(colour, 0.0), maxf(seconds, 0.01)).set_ease(Tween.EASE_OUT)
	await _fade.finished


## Bars in at the top and the bottom of the screen, or out, over `seconds`.
func letterbox(on: bool, seconds: float) -> void:
	bars_in = on
	if not shown():
		return
	var height := get_viewport().get_visible_rect().size.y * BAR_SHARE
	if _bar_tween != null and _bar_tween.is_valid():
		_bar_tween.kill()
	for bar in _bars:
		bar.visible = true
	_bar_tween = create_tween().set_parallel(true)
	_bar_tween.tween_property(_bars[0], "offset_bottom", height if on else 0.0, maxf(seconds, 0.01))
	_bar_tween.tween_property(_bars[1], "offset_top", -height if on else 0.0, maxf(seconds, 0.01))
	await _bar_tween.finished
	if not on:
		for bar in _bars:
			bar.visible = false


## The picture frozen where it is - drained, and tinted `tint` - or let go. The world goes on underneath, unseen: it is the picture that
## stops, so nothing that keeps time is held. A conversation's balloon is left out of the picture and stays over it.
func freeze(on: bool, tint: Color = FREEZE_TINT) -> void:
	frozen = on
	# Headless nothing is drawn to take a picture of: the frame it would wait for never comes.
	if not shown() or DisplayServer.get_name() == "headless":
		return
	if not on:
		_still.visible = false
		_still.texture = null
		return
	(_still.material as ShaderMaterial).set_shader_parameter("tint", tint)
	var hidden: Array = []
	for layer_node in get_tree().root.find_children("*", "CanvasLayer", true, false):
		if layer_node != self and layer_node.visible and layer_node.layer >= LAYER:
			layer_node.visible = false
			hidden.append(layer_node)
	visible = false
	await RenderingServer.frame_post_draw
	var picture := get_viewport().get_texture().get_image()
	visible = true
	for layer_node in hidden:
		if is_instance_valid(layer_node):
			layer_node.visible = true
	if picture == null or picture.is_empty():
		return
	_still.texture = ImageTexture.create_from_image(picture)
	_still.visible = true


## Everything put away at once: the cover, the bars, the frozen picture.
func clear():
	faded = 0.0
	frozen = false
	bars_in = false
	if _fade != null and _fade.is_valid():
		_fade.kill()
	if _bar_tween != null and _bar_tween.is_valid():
		_bar_tween.kill()
	if _cover != null:
		_cover.color = Color(0, 0, 0, 0)
	if _still != null:
		_still.visible = false
		_still.texture = null
	for bar in _bars:
		bar.visible = false
		bar.offset_top = 0.0
		bar.offset_bottom = 0.0
