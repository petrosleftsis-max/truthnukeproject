extends PanelContainer
class_name BossBars
## The bosses on the field, along the top of the screen (Combat's "Bosses"):
## each one's name and title, its health - no marks where its phases begin
## (2026-11-27) - and, for a boss with one, its stagger bar under that, with the
## fight's hint for filling it. There from the moment a boss is announced, gone
## when it falls, once the last blow has emptied its bar.
##
## Its health changes as a portrait's does (HealthBarMarks): what it lost stays a
## moment, what comes back fills, the bar shakes and glows, and its number counts
## (the designer, 2026-12-24, H2, H4 and H6 of docs/handoff_2026-12-12.md).

const WIDTH := 540.0
const TOP := 10.0
const HEALTH_HEIGHT := 14.0
const STAGGER_HEIGHT := 9.0
const NAME_COLOUR := Color("ff8a5c")
const TITLE_COLOUR := Color("b9c4d0")
const PHASE_COLOUR := Color("ffb38a")
const HEALTH_FILL := Color("c0392b")
const STAGGER_FILL := Color("e8b84a")
const STAGGERED_FILL := Color("fff1b8")

var _rows: VBoxContainer = null
## Each boss's row, by combatant id.
var _by_id := {}
## The rows of bosses just felled, still emptying (_empties).
var _emptying: Array[Control] = []


func _init():
	name = "BossBars"
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	visible = false
	var band := StyleBoxFlat.new()
	band.bg_color = Color(0.06, 0.08, 0.11, 0.9)
	band.border_color = Color("8a3a2a")
	band.set_border_width_all(1)
	band.set_corner_radius_all(4)
	band.content_margin_left = 14
	band.content_margin_right = 14
	band.content_margin_top = 6
	band.content_margin_bottom = 8
	add_theme_stylebox_override("panel", band)
	_rows = VBoxContainer.new()
	_rows.add_theme_constant_override("separation", 8)
	_rows.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_rows)


## Shows a row for every boss in `combatants` that has been announced and is
## standing, and none for anybody else.
func show_for(combatants: Array, combat):
	var wanted := {}
	var fallen := {}
	for comb in combatants:
		if comb.has("boss") and comb.get("announced", false):
			(wanted if comb.get("alive", false) else fallen)[comb.get("id", -1)] = comb
	for id in _by_id.keys():
		if not wanted.has(id):
			var row: Control = _by_id[id]
			_by_id.erase(id)
			if fallen.has(id) and fallen[id].hp <= 0 and UiFeel.shown() and is_visible_in_tree():
				_empties(row, fallen[id], combat)
			else:
				row.queue_free()
	for id in wanted:
		if not _by_id.has(id):
			_by_id[id] = _make_row(wanted[id])
		_fill(_by_id[id], wanted[id], combat)
	_lay_out()


## `comb` has fallen: its row stays while the last blow empties its bar and its number counts down to nothing, and then goes.
func _empties(row: Control, comb: Dictionary, combat):
	_fill(row, comb, combat)
	_emptying.append(row)
	var tween := row.create_tween().set_ignore_time_scale(true)
	tween.tween_interval(HealthBarMarks.DRAIN_HOLD + HealthBarMarks.DRAIN_TIME)
	tween.tween_callback(func():
		_emptying.erase(row)
		_rows.remove_child(row)
		row.queue_free()
		_lay_out())


## Seen while there is a row to show, as wide as ever and in the middle.
func _lay_out():
	visible = not _by_id.is_empty() or not _emptying.is_empty()
	if visible:
		custom_minimum_size.x = WIDTH
		reset_size()
		var screen := get_viewport_rect().size
		position = Vector2(roundf((screen.x - size.x) * 0.5), TOP)


## The row for the boss whose id is `id`, or null.
func row_for(id: int) -> Control:
	return _by_id.get(id)


## A crack across the stagger bar of the boss whose id is `id` - staggered
## (MoveFeel). It splits, flashes and fades.
func crack(id: int):
	var row := row_for(id)
	var bar = row.get_node_or_null("Stagger/StaggerBar") if row != null else null
	if bar == null:
		return
	var split := _Crack.new()
	split.set_anchors_preset(Control.PRESET_FULL_RECT)
	split.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bar.add_child(split)


## The health bar of the boss whose id is `id` lit in `colour` a moment, pulsing and fading: mended by eating (MoveFeel.eaten_from;
## the designer, 2026-12-11, T3).
func flash_health(id: int, colour: Color):
	var row := row_for(id)
	var bar = row.get_node_or_null("HealthBar") if row != null else null
	if bar == null:
		return
	# While it is lit so, the bar does not glow as well for the health that came back (HealthBarMarks._Laid).
	var lit := _Lit.new()
	lit.name = "Lit"
	lit.colour = colour
	lit.set_anchors_preset(Control.PRESET_FULL_RECT)
	lit.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bar.add_child(lit)


class _Lit extends Control:
	const SECONDS := 1.0
	var colour := Color.WHITE
	var _clock := 0.0

	func _process(delta: float):
		_clock += delta
		if _clock >= SECONDS:
			queue_free()
			return
		queue_redraw()

	func _draw():
		var t := _clock / SECONDS
		var pulse := absf(sin(t * PI * 2.0)) * (1.0 - t * 0.6)
		var gauge = get_parent()
		var share: float = clampf(float(gauge.value), 0.0, 1.0) if gauge != null and "value" in gauge else 1.0
		draw_rect(Rect2(Vector2.ZERO, Vector2(size.x * share, size.y)), Color(colour.lerp(Color.WHITE, 0.35), 0.75 * pulse))
		draw_rect(Rect2(Vector2.ZERO, size).grow(2.0), Color(colour, 0.95 * pulse), false, 2.0)


class _Crack extends Control:
	const SECONDS := 1.4
	var _clock := 0.0

	func _process(delta: float):
		_clock += delta
		if _clock >= SECONDS:
			queue_free()
			return
		queue_redraw()

	func _draw():
		var t := _clock / SECONDS
		var fade := 1.0 - maxf(t - 0.5, 0.0) / 0.5
		var w := size.x
		var h := maxf(size.y, 6.0)
		var line := PackedVector2Array([Vector2(w * 0.3, -h * 0.9), Vector2(w * 0.36, h * 0.2), Vector2(w * 0.42, -h * 0.1),
			Vector2(w * 0.5, h * 1.1), Vector2(w * 0.57, h * 0.1), Vector2(w * 0.63, h * 0.6), Vector2(w * 0.7, -h * 0.7)])
		draw_polyline(line, Color(0, 0, 0, 0.9 * fade), 5.0)
		draw_polyline(line, Color(1, 1, 1, fade), 2.0)
		if t < 0.2:
			draw_rect(Rect2(Vector2.ZERO, size), Color(1, 1, 1, 0.7 * (1.0 - t / 0.2)))


func _make_row(comb: Dictionary) -> VBoxContainer:
	var row := VBoxContainer.new()
	row.name = "Boss%d" % comb.get("id", -1)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_theme_constant_override("separation", 3)
	_rows.add_child(row)
	var top := HBoxContainer.new()
	top.name = "Top"
	top.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top.add_theme_constant_override("separation", 10)
	row.add_child(top)
	top.add_child(_label("Name", 19, NAME_COLOUR, true))
	top.add_child(_label("Title", 13, TITLE_COLOUR))
	var gap := Control.new()
	gap.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	gap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top.add_child(gap)
	top.add_child(_label("Phase", 13, PHASE_COLOUR))
	top.add_child(_label("Health", 13, TITLE_COLOUR))
	var health := Gauge.new()
	health.name = "HealthBar"
	health.fill = HEALTH_FILL
	health.custom_minimum_size = Vector2(0, HEALTH_HEIGHT)
	row.add_child(health)
	var stagger_row := HBoxContainer.new()
	stagger_row.name = "Stagger"
	stagger_row.add_theme_constant_override("separation", 8)
	stagger_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(stagger_row)
	stagger_row.add_child(_label("Word", 12, STAGGER_FILL))
	var stagger := Gauge.new()
	stagger.name = "StaggerBar"
	stagger.fill = STAGGER_FILL
	stagger.custom_minimum_size = Vector2(0, STAGGER_HEIGHT)
	stagger.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	stagger.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	# Hovered, it says how it fills and what a full one does.
	stagger.mouse_filter = Control.MOUSE_FILTER_STOP
	stagger_row.add_child(stagger)
	var hint := _label("Hint", 12, TITLE_COLOUR)
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	# Wrapped to the bar's width: left to itself, a wrapping label works out its
	# height at no width at all, a letter a line.
	hint.custom_minimum_size.x = WIDTH - 28.0
	row.add_child(hint)
	return row


func _fill(row: VBoxContainer, comb: Dictionary, combat):
	var boss: BossDefinition = comb.boss
	var top := row.get_node("Top")
	top.get_node("Name").text = comb.name
	top.get_node("Title").text = boss.title
	top.get_node("Phase").text = comb.get("phase_name", "")
	var most: int = combat.get_effective_stat(comb, "max_hp") if combat != null else comb.get("max_hp", 1)
	var hp: int = maxi(comb.hp, 0)
	UiFeel.count_to(top.get_node("Health"), hp, func(shown: int) -> String: return "%d / %d" % [shown, most])
	var health: Gauge = row.get_node("HealthBar")
	var before: int = row.get_meta(&"hp", hp)
	HealthBarMarks.drain(health, before, hp, most)
	HealthBarMarks.fill(health, before, hp, most)
	row.set_meta(&"hp", hp)
	health.value = float(hp) / float(maxi(most, 1))
	# No marks where its phases begin: the bar says neither where nor that there are any (the designer, 2026-11-27, of what
	# Study does not show: "Yes those should be hidden too").
	health.marks = []
	health.queue_redraw()
	var bar: StaggerDefinition = comb.get("stagger_def")
	var stagger_row := row.get_node("Stagger")
	var hint: Label = row.get_node("Hint")
	stagger_row.visible = bar != null
	hint.visible = bar != null and bar.hint != ""
	if bar == null:
		return
	var staggered: bool = combat != null and combat.is_staggered(comb)
	var gauge: Gauge = stagger_row.get_node("StaggerBar")
	if gauge.get_meta("broken", false) and not staggered and not FieldGuide.still and is_inside_tree():
		gauge.modulate = Color.SKY_BLUE
		gauge.create_tween().tween_property(gauge, "modulate", Color.WHITE, 0.75)
	gauge.set_meta("broken", staggered)
	gauge.value = 1.0 if staggered else comb.get("stagger", 0.0) / maxf(comb.get("stagger_max", 1.0), 1.0)
	gauge.fill = STAGGERED_FILL if staggered else STAGGER_FILL
	gauge.tooltip_text = TooltipText.wrap(bar.describe())
	gauge.queue_redraw()
	stagger_row.get_node("Word").text = "STAGGERED" if staggered else "Stagger"
	hint.text = bar.hint


func _label(called: String, font_size: int, colour: Color, heading: bool = false) -> Label:
	var label := Label.new()
	label.name = called
	if heading:
		label.theme_type_variation = GameFonts.HEADER
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", colour)
	label.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.9))
	label.add_theme_constant_override("outline_size", 3)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return label


## A bar: dark, filled from the left to `value` (0 to 1), with a tick at each of
## `marks` - where a boss's phases begin.
class Gauge extends Control:
	var value := 0.0
	var fill := Color.RED
	var marks: Array = []

	func _draw():
		var whole := Rect2(Vector2.ZERO, size)
		draw_rect(whole, Color(0.04, 0.05, 0.07, 0.95))
		draw_rect(Rect2(Vector2.ZERO, Vector2(size.x * clampf(value, 0.0, 1.0), size.y)), fill)
		for mark in marks:
			var x: float = size.x * clampf(mark, 0.0, 1.0)
			draw_line(Vector2(x, -2.0), Vector2(x, size.y + 2.0), Color(1, 1, 1, 0.85), 2.0)
		draw_rect(whole, Color(0.35, 0.42, 0.52, 0.9), false, 1.0)
