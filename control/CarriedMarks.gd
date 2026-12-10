extends Control
## What everybody in sight has on them, over their heads, while a Steal is being aimed (the designer, 2026-12-10: "Similar to how when
## a player selects hide they can see lines of sight, I'd like it when players select Steal, they see which enemy has what
## consumable"). Only to look at. Made by the controller the first time a Steal is aimed (CController._show_carried_marks), first in the
## HUD's own layer: over the board, its light and its figures, and under the HUD and the prompt. Somebody with nothing has no mark;
## the prompt says so when the pointer is on them.
##
## `marks`: [{"who", "sprite", "groups", "reach"}] - `groups` a list for each container with anything in it (a Steal empties one),
## each [{"icon", "text"}], and `reach` whether the Steal can be let go at them now: a brighter edge.

## Every number here is PROPOSAL.
const FONT_SIZE := 13
const ICON := 16.0
const PADDING := Vector2(7.0, 5.0)
const GAP := 4.0
## Lines down one column: somebody with more than this has another column beside it, so nothing is left out (the Alchemist has twelve).
const LINES_A_COLUMN := 6
const BACK := Color(0.07, 0.09, 0.12, 0.88)
const EDGE := Color(0.72, 0.78, 0.84, 0.55)
const EDGE_IN_REACH := Color(1.0, 0.86, 0.45)
const INK := Color("eef4fb")

var controller: CController = null
var marks: Array = []


func _ready():
	name = "CarriedMarks"
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_preset(Control.PRESET_FULL_RECT)


func show_marks(those: Array):
	for child in get_children():
		remove_child(child)
		child.queue_free()
	marks = those
	for mark in marks:
		var panel := _Panel.new()
		panel.mark = mark
		add_child(panel)
	visible = not marks.is_empty()
	_place()


func clear():
	if not marks.is_empty() or visible:
		show_marks([])


func _process(_delta: float):
	if marks.is_empty():
		return
	if controller == null or not is_instance_valid(controller) or not controller.aiming_a_steal():
		clear()
		return
	_place()


## Each over its figure's head; one that would lie on another goes up until it is clear of it, its tail that much longer.
func _place():
	var panels := get_children()
	for panel in panels:
		panel.stand()
	# The lowest on the screen first: they are the nearest, and keep their place.
	panels.sort_custom(func(a, b): return a.position.y > b.position.y if a.position.y != b.position.y else a.position.x < b.position.x)
	var placed: Array[Rect2] = []
	for panel in panels:
		if not panel.visible:
			continue
		var rect: Rect2 = panel.drawn_rect()
		for i in panels.size() * 2:
			var on: Array = placed.filter(func(other: Rect2): return other.grow(GAP * 0.5).intersects(rect.grow(GAP * 0.5)))
			if on.is_empty():
				break
			rect.position.y = on[0].position.y - rect.size.y - GAP
		panel.raise_to(rect.position.y)
		placed.append(rect)


## The panels shown now, for a test.
func panels_shown() -> Array:
	return get_children().filter(func(panel): return panel.visible)


class _Panel extends Control:
	var mark := {}
	var _lift := 0.0
	var _rows: VBoxContainer = null

	func _ready():
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		scale = Vector2.ONE * GameSettings.ui_scale()
		_rows = VBoxContainer.new()
		_rows.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_rows.add_theme_constant_override("separation", 3)
		_rows.position = PADDING
		add_child(_rows)
		var all := 0
		for group in mark.groups:
			all += group.size()
		for group in mark.groups:
			if _rows.get_child_count() > 0:
				var line := ColorRect.new()
				line.mouse_filter = Control.MOUSE_FILTER_IGNORE
				line.color = EDGE
				line.custom_minimum_size = Vector2(0.0, 1.0)
				_rows.add_child(line)
			var grid := GridContainer.new()
			grid.mouse_filter = Control.MOUSE_FILTER_IGNORE
			grid.columns = maxi(ceili(float(all) / float(LINES_A_COLUMN)), 1)
			grid.add_theme_constant_override("v_separation", 1)
			grid.add_theme_constant_override("h_separation", 10)
			for thing in group:
				grid.add_child(_row(thing))
			_rows.add_child(grid)

	func _row(thing: Dictionary) -> Control:
		var row := HBoxContainer.new()
		row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.add_theme_constant_override("separation", 5)
		if thing.icon != null:
			var picture := TextureRect.new()
			picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
			picture.texture = thing.icon
			picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			picture.custom_minimum_size = Vector2(ICON, ICON)
			picture.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			row.add_child(picture)
		row.add_child(_words(thing.text, INK))
		return row

	func _words(text: String, colour: Color) -> Label:
		var label := Label.new()
		label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		label.text = text
		label.add_theme_font_size_override("font_size", FONT_SIZE)
		label.add_theme_color_override("font_color", colour)
		return label

	func box() -> Vector2:
		return (_rows.get_combined_minimum_size() if _rows != null else Vector2.ZERO) + PADDING * 2.0

	## Over their head, where the camera has them now; not shown while they are off the screen.
	func stand():
		var figure = mark.get("sprite")
		if figure == null or not is_instance_valid(figure):
			visible = false
			return
		var middle: Vector2 = figure.global_position
		if figure.has_method("drawn_middle"):
			middle += figure.drawn_middle()
		var height: float = figure.head_height() if figure.has_method("head_height") else 0.0
		var to_screen: Transform2D = figure.get_viewport().get_canvas_transform()
		var screen: Vector2 = get_viewport_rect().size
		var body: Vector2 = to_screen * middle
		visible = Rect2(Vector2.ZERO, screen).grow(40.0).has_point(body)
		var head: Vector2 = to_screen * (figure.global_position + Vector2(middle.x - figure.global_position.x, -height - float(Grid.TILE_SIZE) * 0.42))
		var big: Vector2 = box() * scale
		size = box()
		position = Vector2(clampf(head.x - big.x / 2.0, 4.0, maxf(screen.x - big.x - 4.0, 4.0)),
			clampf(head.y - big.y - 7.0 * scale.y, 4.0, maxf(screen.y - big.y - 4.0, 4.0)))
		_lift = 0.0

	func raise_to(y: float):
		_lift = maxf(position.y - y, 0.0)
		position.y = y
		queue_redraw()

	func drawn_rect() -> Rect2:
		return Rect2(position, box() * scale)

	func _draw():
		var whole := box()
		var edge: Color = EDGE_IN_REACH if mark.get("reach", false) else EDGE
		var middle := whole.x / 2.0
		draw_line(Vector2(middle, whole.y), Vector2(middle, whole.y + 6.0 + _lift / maxf(scale.y, 0.01)), edge, 1.5, true)
		var style := StyleBoxFlat.new()
		style.bg_color = BACK
		style.border_color = edge
		style.set_border_width_all(1)
		style.set_corner_radius_all(6)
		draw_style_box(style, Rect2(Vector2.ZERO, whole))
