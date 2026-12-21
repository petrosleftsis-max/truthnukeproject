extends CanvasLayer
class_name TechniquePicker
const Trial = preload("res://combat/EnfinaTrial.gd")
## PROPOSAL copy and layout. Edit a draft. Only the final button returns a loadout.
## Only follow-up decisions use the short list. Placement, diagram, labels and colours are PROPOSALS.
signal picked(value: Variant)

var _body: VBoxContainer
var _title: Label
var _footer: Button
var _back: Button
var _draft: Array
var _buttons := {}
var _focus: Control
var _closed := false


static func at_rest() -> bool:
	return Trial.in_grove() and not Net.follows() and Campaign.enfina_trial.get("editing", false) and not Campaign.enfina_trial.get("arena", false)


static func rest_button(parent: Control) -> Button:
	var button := Button.new()
	button.text = "Prepare techniques"
	button.name = "PrepareTechniques"
	parent.add_child(button)
	button.pressed.connect(func():
		if not at_rest():
			return
		var chosen = await open(button, "").edit(Campaign.enfina_trial.equipped, false)
		if chosen is Array:
			if chosen.is_empty():
				Campaign.stop_techniques()
				button.hide()
				var done := parent.find_child("Continue", true, false)
				if done is Button:
					done.grab_focus()
			else:
				Campaign.choose_techniques(chosen))
	return button


static func open(parent: Node, title: String):
	var menu = load("res://ui/technique_picker.gd").new()
	menu.layer = maxi(47, parent.layer + 1) if parent is CanvasLayer else 47
	menu.process_mode = Node.PROCESS_MODE_ALWAYS
	parent.add_child(menu)
	menu._focus = parent.get_viewport().gui_get_focus_owner()
	MenuPause.hold(menu)
	var shade := ColorRect.new()
	shade.color = Color(0.02, 0.04, 0.08, 0.83)
	menu.add_child(shade)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", PrepareSpells._style(Color("101d2e"), Color("584d3d")))
	shade.add_child(panel)
	# Set the far edges first. Otherwise Godot clamps left and top to zero.
	panel.set_anchor_and_offset(SIDE_RIGHT, 0.90, 0)
	panel.set_anchor_and_offset(SIDE_BOTTOM, 0.93, 0)
	panel.set_anchor_and_offset(SIDE_LEFT, 0.10, 0)
	panel.set_anchor_and_offset(SIDE_TOP, 0.07, 0)
	var box := VBoxContainer.new()
	panel.add_child(box)
	menu._title = Label.new()
	menu._title.text = title
	menu._title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	menu._title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	menu._title.add_theme_font_size_override("font_size", 21)
	box.add_child(menu._title)
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.follow_focus = true
	box.add_child(scroll)
	menu._body = VBoxContainer.new()
	menu._body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(menu._body)
	var actions := HBoxContainer.new()
	actions.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_child(actions)
	menu._back = PrepareSpells._button("Back", "Back", menu._cancel)
	actions.add_child(menu._back)
	menu._footer = PrepareSpells._button("Confirm", "", Callable())
	menu._footer.hide()
	actions.add_child(menu._footer)
	return menu


func _row(words: String, on_press: Callable, disabled := false) -> Button:
	var button := PrepareSpells._button("Choice", words, on_press)
	button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	button.alignment = HORIZONTAL_ALIGNMENT_LEFT
	button.custom_minimum_size.y = 48
	button.disabled = disabled
	_body.add_child(button)
	return button


const GROUPS := {
	"Assault": ["exploit", "destroy", "over", "relentless"],
	"Protection": ["protect", "endure", "stand", "rally"],
	"Coordination": ["coordinate", "initiative", "count", "keep"],
}
const FILTERS := ["All", "Main", "Secondary", "Reaction"]
const PRESETS := "user://enfina_techniques.json"
const GOLD := Color("f5cb86")
var _locked := false
var _pending := ""
var _initial: Array
var _history := []
var _slots := []
var _headings := {}
var _summary: Label
var _detail: Label
var _description: Label
var _diagram: Diagram
var _undo: Button
var _reset: Button
var _tabs: TabContainer
var _return_to_list: Button
var _columns: HBoxContainer
var _library: ScrollContainer
var _presets := {}
var _presets_button: Button
var _list: ItemList
var _preview: Label
var _name: LineEdit
var _save: Button
var _rename: Button
var _copy: Button
var _load: Button
var _delete: Button
var _deleting := false
var _selected := ""


# Schematic only. Each mark is a role, never a promise of exact reach.
class Diagram extends Control:
	var key := ""
	func _draw():
		if key == "":
			return
		var mid := size / 2
		var step := minf(54.0, size.x / 5)
		var left := mid - Vector2(step, 0)
		var right := mid + Vector2(step, 0)
		var gold := Color("f5cb86")
		var blue := Color("99dfec")
		var red := Color("f89c8a")
		draw_rect(Rect2(Vector2.ZERO, size), Color("17222e"))
		for i in range(-2, 3):
			for j in range(-1, 2):
				draw_rect(Rect2(mid + Vector2(i - 0.5, j - 0.5) * step, Vector2.ONE * step), Color("2c3948"), false)
		var e := left
		var ally := right
		var target := mid
		match key:
			"rally", "keep":
				e = mid
				draw_arc(e, step * 1.3, 0, TAU, 48, gold, 2, true)
				draw_line(e, ally, blue, 3)
			"stand":
				e = mid
				target = left
				draw_line(target, e, red, 3)
				draw_dashed_line(e, ally, blue, 3)
			"initiative":
				draw_line(left, mid, blue, 3)
				ally = mid
				draw_arc(right, 15, 0, TAU, 32, blue, 1)
			"endure":
				e = mid
				draw_arc(mid, 24, 0, TAU, 32, gold, 3, true)
			_:
				draw_line(e, target, gold, 3)
				if key in ["protect", "coordinate", "exploit", "count"]:
					draw_dashed_line(ally, target, blue, 3)
				if key == "relentless":
					for i in range(-1, 2):
						draw_circle(mid + Vector2(i * 12, -30), 4, gold)
				if key == "destroy":
					draw_rect(Rect2(target - Vector2(18, 18), Vector2(36, 36)), red, false, 2)
				if key == "over":
					draw_arc(e, 21, 0, TAU, 32, red, 2)
		draw_circle(e, 13, gold)
		draw_string(ThemeDB.fallback_font, e + Vector2(-5, 6), "E", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color.BLACK)
		if key not in ["endure", "destroy", "over", "relentless"]:
			draw_rect(Rect2(ally - Vector2(11, 11), Vector2(22, 22)), blue)
		if key not in ["endure", "initiative", "keep", "rally"]:
			draw_colored_polygon(PackedVector2Array([target + Vector2.UP * 14, target + Vector2(14, 11), target + Vector2(-14, 11)]), red)


func _text(parent: Control, words: String, heading := false) -> Label:
	var line := Label.new()
	line.text = words
	line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	if heading:
		line.add_theme_color_override("font_color", GOLD)
		line.add_theme_font_size_override("font_size", 20)
	parent.add_child(line)
	return line


func _button(parent: Control, words: String, act: Callable) -> Button:
	var b := PrepareSpells._button("Option", words, act)
	b.custom_minimum_size.y = 36
	parent.add_child(b)
	return b


func _pane(words: String) -> VBoxContainer:
	var scroll := ScrollContainer.new()
	scroll.name = words
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.follow_focus = true
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	if _tabs:
		_tabs.add_child(scroll)
	else:
		_columns.add_child(scroll)
	var section := VBoxContainer.new()
	section.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(section)
	if not _tabs:
		_text(section, words, true)
	return section


func _show_page(index: int):
	if _tabs:
		_tabs.current_tab = index
		if index == 2:
			_return_to_list.grab_focus()
		elif index == 0:
			for b in _buttons.values():
				if b.is_visible_in_tree():
					b.grab_focus()
					break
		elif not _draft.is_empty():
			_slots[0].grab_focus()


func _inspect(b: Button, key: String):
	b.mouse_entered.connect(_describe.bind(key))
	b.focus_entered.connect(_describe.bind(key))


# PROPOSAL preparation switch in Equipped. Draft only until confirmation.
var wind_enabled := false

func edit(previous: Array, arena: bool, locked := false):
	_locked = locked
	_initial = (previous if Trial.valid_loadout(previous) else Trial.DEFAULTS).duplicate()
	_draft = _initial.duplicate()
	_body.get_parent().hide()
	var box = _title.get_parent()
	if FieldGuide.reading or get_viewport().get_visible_rect().size.x < 1150:
		_tabs = TabContainer.new()
		_tabs.size_flags_vertical = Control.SIZE_EXPAND_FILL
		box.add_child(_tabs)
		box.move_child(_tabs, 1)
	else:
		_columns = HBoxContainer.new()
		_columns.size_flags_vertical = Control.SIZE_EXPAND_FILL
		_columns.add_theme_constant_override("separation", 20)
		box.add_child(_columns)
		box.move_child(_columns, 1)
	var available := _pane("Available")
	var filters := HFlowContainer.new()
	available.add_child(filters)
	var group := ButtonGroup.new()
	for f in FILTERS:
		var b := _button(filters, f, _filter.bind(f))
		b.toggle_mode = true
		b.button_group = group
		b.button_pressed = f == "All"
	for category in GROUPS:
		_headings[category] = _text(available, category, true)
		for key in GROUPS[category]:
			var b := _button(available, "", _toggle.bind(key))
			b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			b.alignment = HORIZONTAL_ALIGNMENT_LEFT
			_buttons[key] = b
			_inspect(b, key)
	var equipped := _pane("Equipped")
	for i in Trial.SLOTS:
		var b := _button(equipped, "", _slot.bind(i))
		b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.mouse_entered.connect(_slot_detail.bind(i))
		b.focus_entered.connect(_slot_detail.bind(i))
		_slots.append(b)
	_summary = _text(equipped, "")
	_text(equipped, "Techniques can be used repeatedly. All share one pool of Points, restored on a short or long rest.")
	var tools := HFlowContainer.new()
	equipped.add_child(tools)
	tools.visible = not locked
	_undo = _button(tools, "Undo", _undo_change)
	_reset = _button(tools, "Reset", _change.bind(_initial))
	_presets_button = _button(tools, "Presets", _show_presets)
	if not locked:
		var check := CheckBox.new()
		check.text = "Prepared Wind Shot"
		check.button_pressed = Campaign.evergrove.get("ready", false)
		wind_enabled = check.button_pressed
		check.toggled.connect(func(on): wind_enabled = on)
		equipped.add_child(check)
	var detail := _pane("Details")
	_detail = _text(detail, "", true)
	_description = _text(detail, "")
	_diagram = Diagram.new()
	_diagram.custom_minimum_size.y = 150
	detail.add_child(_diagram)
	_text(detail, "E   Enfina     ■   Ally     ▲   Enemy")
	if _tabs:
		_return_to_list = _button(detail, "Available", _show_page.bind(0))
		_button(detail, "Equipped", _show_page.bind(1))
		for pane in [available, equipped]:
			var inspect := _button(pane, "Details", _show_page.bind(2))
			pane.move_child(inspect, 1)
	_footer.text = "Begin trial" if arena else "Use techniques"
	_footer.visible = not locked
	_footer.pressed.connect(func():
		if not _footer.disabled:
			if not arena:
				Campaign.set_wind_trial(wind_enabled)
			_finish(_draft.duplicate()))
	if not locked and not arena and Trial.valid_loadout(previous):
		_button(_footer.get_parent(), "Turn off trial", _finish.bind([]))
	_refresh()
	_describe(_draft[0])
	_buttons[_draft[0]].grab_focus()
	return await picked


func _filter(f: String):
	for category in GROUPS:
		var any := false
		for k in GROUPS[category]:
			var visible_now: bool = f == "All" or Trial.ROSTER[k][1] == f
			_buttons[k].visible = visible_now
			any = any or visible_now
		_headings[category].visible = any


func _describe(key: String):
	_detail.text = Trial.label(key)
	_description.text = Trial.ROSTER[key][3]
	_diagram.key = key
	_diagram.queue_redraw()


func _slot_detail(i: int):
	if i < _draft.size():
		_describe(_draft[i])


func _slot(i: int):
	if i < _draft.size():
		var replacing := _pending != ""
		_toggle(_draft[i])
		if not replacing and not _locked and _slots[i].disabled:
			if _draft.is_empty():
				_show_page(0)
				_back.grab_focus()
			else:
				_slots[_draft.size() - 1].grab_focus()


func _toggle(key: String):
	_describe(key)
	if _locked:
		_show_page(2)
		return
	var next := _draft.duplicate()
	if key in next:
		if _pending != "":
			next[next.find(key)] = _pending
		else:
			next.erase(key)
	elif next.size() < Trial.SLOTS:
		next.append(key)
	else:
		_pending = key
		_refresh()
		_show_page(1)
		_slots[0].grab_focus()
		return
	var added := _pending
	_change(next)
	if added != "":
		_show_page(0)
		if _buttons[added].is_visible_in_tree():
			_buttons[added].grab_focus()
		else:
			_back.grab_focus()


func _change(next: Array):
	if _locked:
		return
	if next != _draft:
		_history.append(_draft.duplicate())
		_draft = next.duplicate()
	_pending = ""
	_refresh()


func _undo_change():
	if not _history.is_empty():
		_draft = _history.pop_back()
	_pending = ""
	_refresh()


func _short(key: String) -> String:
	var spec: Array = Trial.ROSTER[key]
	return "%s   %s\n%s" % [spec[0], "◆".repeat(spec[2]), spec[1]]


func _refresh():
	_title.text = "Enfina · Equipped %d/%d     ·     %d Technique Points per rest" % [_draft.size(), Trial.SLOTS, Trial.POINTS]
	if _locked:
		_title.text += " · %d left · Change at a short or long rest" % Campaign.enfina_trial.get("points", 0)
	elif _pending != "":
		_title.text = "Replace which technique with %s?" % Trial.ROSTER[_pending][0]
	_back.text = "Cancel swap" if _pending != "" else "Back"
	_footer.disabled = _pending != "" or not Trial.valid_loadout(_draft)
	_undo.disabled = _history.is_empty() or _pending != ""
	_reset.disabled = _initial == _draft or _pending != ""
	_presets_button.disabled = _pending != ""
	var actions := []
	var costs := []
	for key in _buttons:
		_buttons[key].text = ("✓  " if key in _draft else "") + _short(key)
		_buttons[key].tooltip_text = Trial.ROSTER[key][3]
		_buttons[key].add_theme_color_override("font_color", GOLD if key in _draft else PrepareSpells.INK)
	for i in _slots.size():
		var b: Button = _slots[i]
		b.disabled = i >= _draft.size()
		b.text = "—" if b.disabled else ("Replace   " if _pending != "" else "") + _short(_draft[i])
		b.modulate = GOLD if _pending != "" else Color.WHITE
		b.tooltip_text = "" if b.disabled else Trial.ROSTER[_draft[i]][3]
		if not b.disabled:
			actions.append(Trial.ROSTER[_draft[i]][1])
			costs.append(Trial.ROSTER[_draft[i]][2])
	_summary.text = "Main %d   ·   Secondary %d   ·   Reaction %d\n◆  %d     ·     ◆◆  %d" % [actions.count("Main"), actions.count("Secondary"), actions.count("Reaction"), costs.count(1), costs.count(2)]


func _cancel():
	if _library and _library.visible:
		_close_presets()
	elif _pending != "":
		var from := _pending
		_pending = ""
		_refresh()
		_show_page(0)
		if _buttons[from].is_visible_in_tree():
			_buttons[from].grab_focus()
		else:
			_back.grab_focus()
	else:
		_finish(null)


func _show_presets():
	if _pending != "":
		return
	var box = _title.get_parent()
	if not _library:
		_library = ScrollContainer.new()
		_library.size_flags_vertical = Control.SIZE_EXPAND_FILL
		_library.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
		_library.follow_focus = true
		box.add_child(_library)
		box.move_child(_library, 1)
		var pane := VBoxContainer.new()
		pane.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_library.add_child(pane)
		_text(pane, "Presets · saved on this device", true)
		_name = LineEdit.new()
		_name.max_length = 48
		_name.placeholder_text = "Preset name"
		_name.text_changed.connect(func(_value): _preset_buttons())
		pane.add_child(_name)
		_list = ItemList.new()
		_list.custom_minimum_size.y = 152
		pane.add_child(_list)
		_list.item_selected.connect(func(i): _select_preset(_list.get_item_text(i)))
		_preview = _text(pane, "")
		var tools := HFlowContainer.new()
		pane.add_child(tools)
		_save = _button(tools, "Save draft as new", _preset.bind("save"))
		_load = _button(tools, "Load into draft", _preset.bind("load"))
		_rename = _button(tools, "Rename", _preset.bind("rename"))
		_copy = _button(tools, "Duplicate", _preset.bind("copy"))
		_delete = _button(tools, "Delete", _preset.bind("delete"))
		if FileAccess.file_exists(PRESETS):
			var saved = JSON.parse_string(FileAccess.get_file_as_string(PRESETS))
			if saved is Dictionary:
				for k in saved:
					if k is String and k.strip_edges() != "" and saved[k] is Array and Trial.valid_loadout(saved[k]):
						_presets[k] = saved[k]
		_refresh_presets("")
	_library.show()
	(_tabs if _tabs else _columns).hide()
	for b in _back.get_parent().get_children():
		b.visible = b == _back
	_name.grab_focus()


func _close_presets():
	_library.hide()
	(_tabs if _tabs else _columns).show()
	for b in _back.get_parent().get_children():
		b.show()
	_back.grab_focus()


func _refresh_presets(selected: String):
	_list.clear()
	for k in _presets:
		_list.add_item(k)
	if _presets.has(selected):
		_list.select(_presets.keys().find(selected))
	_select_preset(selected)


func _select_preset(k: String):
	_selected = k
	_name.text = k
	_preview.text = "\n".join(_presets.get(k, []).map(func(id): return Trial.label(id)))
	_preset_buttons()


func _preset_buttons():
	_deleting = false
	_delete.text = "Delete"
	var k := _name.text.strip_edges()
	var taken := k == "" or _presets.has(k)
	_save.disabled = taken or not Trial.valid_loadout(_draft)
	_load.disabled = not _presets.has(_selected)
	_rename.disabled = taken or _load.disabled
	_copy.disabled = _rename.disabled
	_delete.disabled = _load.disabled


func _preset(action: String):
	var k := _name.text.strip_edges()
	if action == "load":
		_change(_presets[_selected])
		_close_presets()
		return
	var next := _presets.duplicate()
	if action == "delete":
		if not _deleting:
			_deleting = true
			_delete.text = "Confirm delete"
			return
		next.erase(_selected)
		k = ""
	else:
		if k == "" or next.has(k):
			return
		next[k] = (_draft if action == "save" else next[_selected]).duplicate()
		if action == "rename":
			next.erase(_selected)
	var file := FileAccess.open(PRESETS, FileAccess.WRITE)
	if not file or not file.store_string(JSON.stringify(next)):
		_preview.text = "Could not save presets."
		return
	file.close()
	_presets = next
	_refresh_presets(k)


func choose(labels: Array, reasons: Array = [], groups: Array = []) -> int:
	var first: Button = _back
	for i in labels.size():
		if i < groups.size() and (i == 0 or groups[i] != groups[i - 1]):
			_text(_body, groups[i], true)
		var why: String = reasons[i] if i < reasons.size() else ""
		var button := _row(labels[i] + ("\n" + why if why != "" else ""), _finish.bind(i), why != "")
		if first == _back and not button.disabled:
			first = button
	first.grab_focus()
	var answer = await picked
	return -1 if answer == null else int(answer)


func _input(event: InputEvent):
	if _tabs and _tabs.visible and event.is_pressed() and not event.is_echo() and FieldGuide.is_inspect_press(event):
		get_viewport().set_input_as_handled()
		_show_page(2)
		return
	if event.is_action_pressed(&"ui_cancel"):
		get_viewport().set_input_as_handled()
		_cancel()


func _finish(value):
	if _closed:
		return
	_closed = true
	set_process_input(false)
	hide()
	MenuPause.release(self)
	if is_instance_valid(_focus) and _focus.is_visible_in_tree():
		_focus.grab_focus()
	queue_free()
	picked.emit(value)


func _exit_tree():
	if not _closed:
		MenuPause.release(self)
