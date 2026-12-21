extends Control
## Which of several on one tile a blow at one is for (Combat "Several on one tile"; the designer, 2026-12-05: "if theres more than
## one creature in one tile or objects or both, allow the player to choose what to attack"). Put up by combat_ui.pick_target as the
## aim is let go, near the pointer: a button each - who or what, their health, what the blow does to them - and nothing else is
## pressed meanwhile. A click, Enter or a pad's A on one, or its number key, chooses it; Escape, a right click or a pad's B puts
## it away and aiming goes on. Over the backdrop a click does nothing, so a stray one never spends the move. No class_name:
## preloaded by combat_ui.

signal lit(id: int)

## What `chosen` is while nothing has been, and what it stays if put away.
const NONE := -99

var chosen := NONE
var _waiting := false
var _buttons: Array[Button] = []
var _ids: Array = []
var _at: Vector2
var _room: Rect2
var _zoom := 1.0
var _hint: Label
var _cancel_hint: String
var _column: VBoxContainer
var _scroll: ScrollContainer


## Builds it: `title` over a button for each of `rows` ({id, text, colour}, and "off" for one that cannot be chosen), `first` lit,
## the panel near `at` on the screen and kept inside `room`; `put_away_says` under them.
func build(title: String, rows: Array, first: int, at: Vector2, room: Rect2, put_away_says: String = "Escape: back to aiming", zoom := 1.0):
	_at = at
	_room = room
	_zoom = zoom
	_cancel_hint = put_away_says
	name = "TargetPicker"
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	var panel := PanelContainer.new()
	panel.name = "Panel"
	panel.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(panel)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 4)
	_column = column
	_scroll = ScrollContainer.new()
	_scroll.follow_focus = true
	panel.add_child(_scroll)
	_scroll.add_child(column)
	var heading := Label.new()
	heading.text = title
	heading.add_theme_font_size_override("font_size", 13)
	heading.add_theme_color_override("font_color", Color("97abbf"))
	column.add_child(heading)
	for i in rows.size():
		var row: Dictionary = rows[i]
		var button := Button.new()
		button.name = "Choice%d" % (i + 1)
		button.text = ("%d   " % (i + 1) if i < 9 else "") + row.text
		button.alignment = HORIZONTAL_ALIGNMENT_LEFT
		button.add_theme_color_override("font_color", row.colour)
		button.add_theme_color_override("font_hover_color", row.colour.lightened(0.25))
		button.add_theme_color_override("font_focus_color", row.colour.lightened(0.25))
		button.disabled = row.get("off", false)
		button.tooltip_text = row.text
		button.set_meta("inspection", row.text)
		var id: int = row.id
		button.pressed.connect(func(): _choose(id))
		button.mouse_entered.connect(func(): lit.emit(id))
		button.focus_entered.connect(func(): lit.emit(id))
		column.add_child(button)
		_buttons.append(button)
		_ids.append(id)
	var hint := Label.new()
	_hint = hint
	hint.add_theme_font_size_override("font_size", 12)
	hint.add_theme_color_override("font_color", Color("97abbf"))
	column.add_child(hint)
	FocusLoop.link(_buttons.filter(func(button): return not button.disabled))
	Pad.changed.connect(_device)
	get_viewport().size_changed.connect(_resize)
	_device()
	var lit_first := _ids.find(first)
	if lit_first < 0 or _buttons[lit_first].disabled:
		lit_first = maxi(_buttons.find_custom(func(button): return not button.disabled), 0)
	_lit_button(lit_first)


func _device():
	_hint.text = _cancel_hint.replace("Escape", Pad.key(&"ui_cancel", "Esc"))
	_fit()


func _resize():
	_room = get_viewport_rect()
	_fit()


# Keep the selected text scale. Long lists can scroll without pushing an
# action beyond the bottom or right edge of the usable viewport.
func _fit():
	var panel := get_node("Panel") as PanelContainer
	var padding := panel.get_theme_stylebox("panel").get_minimum_size()
	var bounds := (_room.size / _zoom - padding).floor().max(Vector2.ONE)
	var wanted := _column.get_combined_minimum_size()
	if wanted.y > bounds.y:
		wanted.x += _scroll.get_v_scroll_bar().get_combined_minimum_size().x
	if wanted.x > bounds.x:
		wanted.y += _scroll.get_h_scroll_bar().get_combined_minimum_size().y
	_scroll.custom_minimum_size = wanted.min(bounds)
	panel.scale = Vector2.ONE * _zoom
	panel.size = _scroll.custom_minimum_size + padding
	var far := (_room.end - panel.size * _zoom).floor().max(_room.position)
	panel.position = (_at + Vector2(24, 24)).clamp(_room.position, far)


## Waits for the choice: an id of `rows`, or NONE if it was put away.
func run() -> int:
	_waiting = true
	while _waiting and is_inside_tree():
		await get_tree().process_frame
	return chosen


## The `index`th button pressed, for a suite.
func press(index: int):
	if index >= 0 and index < _buttons.size() and not _buttons[index].disabled:
		_buttons[index].pressed.emit()


## Put away with nothing chosen, as Escape does.
func put_away():
	_waiting = false


func _lit_button(index: int):
	if index >= 0 and index < _buttons.size():
		_buttons[index].grab_focus.call_deferred()
		lit.emit(_ids[index])


func _choose(id: int):
	if not _waiting:
		return
	chosen = id
	_waiting = false


func _input(event: InputEvent):
	if not _waiting or FieldGuide.up():
		return
	# A right click puts it away as it is let go of: let go of later, the board would hear it and put the aim away too.
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_RIGHT:
		get_viewport().set_input_as_handled()
		if event.is_released():
			put_away()
		return
	if not event.is_pressed() or event.is_echo():
		return
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		put_away()
		return
	if event is InputEventKey and event.keycode == KEY_TAB and not _buttons.is_empty():
		var at := _buttons.find(get_viewport().gui_get_focus_owner())
		for step in _buttons.size():
			at = posmod(at + (-1 if event.shift_pressed else 1), _buttons.size())
			if not _buttons[at].disabled:
				_buttons[at].grab_focus()
				break
		get_viewport().set_input_as_handled()
		return
	# Its number, as the skills' own keys are: 1 to 9.
	if event is InputEventKey:
		var number: int = event.keycode - KEY_1
		if number >= 0 and number < mini(_buttons.size(), 9) and not _buttons[number].disabled:
			get_viewport().set_input_as_handled()
			_choose(_ids[number])
