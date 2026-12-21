extends CanvasLayer
class_name FieldGuide
## PROPOSAL for the interface pass, 2026-12-12. All new copy, colours, keys,
## dimensions and timings here and at the call sites are for the designer to try.
## An inspection is a local overlay. The underlying menu and its selection stay alive.
const GOLD := Color("f4d28a")
const IVORY := Color("fff3cf")
const BLUE := Color("102035")
static var instance: FieldGuide
static var contrast := false
static var reading := false
static var still := false
static var steady := false
var _panel: PanelContainer
var _text: RichTextLabel
var _old: WeakRef
var _hint: Label
var _book: GlossaryPanel
var _return: Button
var _filter: LineEdit
var _lines := []
var _heading := ""
var _owner: WeakRef


func _ready():
	instance = self
	layer = 93
	process_mode = Node.PROCESS_MODE_ALWAYS
	var cfg := ConfigFile.new()
	cfg.load(GameSettings.PATH)
	contrast = cfg.get_value("reading", "contrast", false)
	reading = cfg.get_value("reading", "large", false)
	still = cfg.get_value("reading", "still", false)
	steady = cfg.get_value("reading", "steady", false)
	_panel = PanelContainer.new()
	_panel.hide()
	add_child(_panel)
	_panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var bg := StyleBoxFlat.new()
	bg.bg_color = Color("071221f7")
	bg.set_content_margin_all(34)
	_panel.add_theme_stylebox_override("panel", bg)
	var col := VBoxContainer.new()
	_panel.add_child(col)
	_hint = note(col, "")
	_filter = LineEdit.new()
	_filter.placeholder_text = "Find a name, round or phrase"
	_filter.text_changed.connect(_search)
	col.add_child(_filter)
	_text = RichTextLabel.new()
	_text.bbcode_enabled = true
	_text.meta_clicked.connect(_term)
	_text.size_flags_vertical = Control.SIZE_EXPAND_FILL
	col.add_child(_text)
	_return = Button.new()
	_return.text = "Back"
	_return.pressed.connect(back)
	col.add_child(_return)
	Pad.changed.connect(_device)
	_device()


# PROPOSAL P8. Direction only, for a point the fight has already made public.
func edge(point: Vector2, camera: Camera2D):
	var screen := get_viewport().get_visible_rect().size
	var at := (point - camera.global_position) * camera.zoom + screen * 0.5
	var bounds := Rect2(Vector2(50, 95), screen - Vector2(100, 255))
	if bounds.has_point(at):
		return
	var pointer := Label.new()
	pointer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pointer.text = "➤"
	pointer.add_theme_font_size_override("font_size", 32)
	pointer.add_theme_color_override("font_color", GOLD)
	pointer.add_theme_constant_override("outline_size", 6)
	add_child(pointer)
	pointer.position = at.clamp(bounds.position, bounds.end)
	pointer.rotation = (at - screen * 0.5).angle()
	get_tree().create_timer(1.4).timeout.connect(pointer.queue_free)


static func up() -> bool:
	return is_instance_valid(instance) and instance._panel.visible


# PROPOSAL F2. Only committed lines, local to this conversation.
static func record_line(host: Node, speaker: String, words: String):
	var heard: Array = host.get_meta("heard", [])
	heard.append(("◆ " + speaker + "\n" if speaker != "" else "") + words)
	if heard.size() > 30:
		heard.pop_front()
	host.set_meta("heard", heard)


static func transcript(host: Control):
	var button := Button.new()
	button.text = "Transcript"
	button.focus_mode = Control.FOCUS_NONE
	button.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	button.offset_left = -282
	button.offset_right = -148
	button.offset_top = 18
	button.offset_bottom = 54
	button.pressed.connect(func(): instance.show_page(host, "Transcript", "\n\n".join(host.get_meta("heard", [])), true))
	host.add_child(button)


static func inspect_key() -> String:
	if not Pad.using_pad:
		return "F2"
	var names: Dictionary = Pad.NAMES[Pad.layout]
	return "%s + %s" % [names[JOY_BUTTON_LEFT_SHOULDER], names[JOY_BUTTON_Y]]


# PROPOSAL. Refresh temporary prompts only while their original message remains.
static func inspection_prompt(control: Control, template: String, property := "text"):
	if not control.is_in_group(&"inspection_prompts"):
		control.add_to_group(&"inspection_prompts")
	var rendered := template.replace("{inspect}", inspect_key())
	control.set_meta("inspection_prompt", [template, property, rendered])
	control.set(property, rendered)


func _device():
	for control in get_tree().get_nodes_in_group(&"inspection_prompts"):
		var prompt: Array = control.get_meta("inspection_prompt")
		if control.get(prompt[1]) == prompt[2]:
			inspection_prompt(control, prompt[0], prompt[1])
		else:
			control.remove_from_group(&"inspection_prompts")
	_hint.text = "◆   " + _heading + "     ·     " + inspect_key() + "  Inspect     ·     " + Pad.key(&"ui_cancel", "Esc") + "  Back"


static func note(parent: Control, words: String, height := 15) -> Label:
	var label := Label.new()
	label.text = words
	label.add_theme_font_size_override("font_size", height)
	label.add_theme_color_override("font_color", IVORY if contrast else GOLD)
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	parent.add_child(label)
	return label


static func setting(key: String, on: bool):
	match key:
		"large": reading = on
		"contrast": contrast = on
		"still": still = on
		"steady": steady = on
	var cfg := ConfigFile.new()
	cfg.load(GameSettings.PATH)
	cfg.set_value("reading", key, on)
	cfg.save(GameSettings.PATH)
	if is_instance_valid(instance):
		instance.get_tree().call_group(&"reading_marks", &"queue_redraw")


static func decorate(button: BaseButton):
	button.add_to_group(&"reading_marks")
	button.draw.connect(draw_button.bind(button))


static func draw_button(button: BaseButton):
	var box := Rect2(Vector2.ZERO, button.size).grow(-2)
	if box.size.x < 9 or box.size.y < 9:
		return
	if button.toggle_mode and button.button_pressed:
		button.draw_rect(box, GOLD, false, 1.5)
		var p := Vector2(box.end.x - 12, 7)
		button.draw_polyline(PackedVector2Array([p, p + Vector2(3, 3), p + Vector2(9, -3)]), GOLD, 2)
	elif contrast:
		button.draw_rect(box, Color.SLATE_GRAY if button.disabled else Color.WHITE, false, 1)
	if button.has_focus():
		for corner in [box.position, box.end]:
			var signum := 1 if corner == box.position else -1
			button.draw_polyline(PackedVector2Array([corner + Vector2(0, 9 * signum), corner, corner + Vector2(9 * signum, 0)]), Color.WHITE, 3)


static func is_inspect_press(event: InputEvent) -> bool:
	return (event is InputEventKey and event.keycode == KEY_F2) or (event is InputEventJoypadButton and event.button_index == JOY_BUTTON_Y and Input.is_joy_button_pressed(event.device, JOY_BUTTON_LEFT_SHOULDER))


func _input(event):
	if event.is_echo() or not event.is_pressed():
		return
	var pin := is_inspect_press(event)
	if _panel.visible:
		if event.is_action_pressed("ui_cancel") or pin:
			back()
			get_viewport().set_input_as_handled()
		return
	if not pin or QuickTime.running():
		return
	var view := get_viewport()
	for preview in get_tree().get_nodes_in_group("aim_inspection"):
		if preview.is_visible_in_tree():
			var details := []
			for label in preview.find_children("*", "Label", true, false):
				if label.is_visible_in_tree():
					details.append(label.text)
			show_page(preview, "Aim", "\n".join(details))
			view.set_input_as_handled()
			return
	var control := view.gui_get_focus_owner()
	if control == null or (not Pad.using_pad and control.get_focus_mode() == Control.FOCUS_NONE):
		control = view.gui_get_hovered_control()
	while control != null:
		if control.has_meta("history"):
			show_page(control, "Combat log", "\n".join(control.get_meta("history")), true)
			view.set_input_as_handled()
			return
		var words: String = control.get_meta("inspection", control.get_tooltip(Vector2.ZERO))
		if words == "" and control is RichTextLabel:
			words = control.get_parsed_text()
		if words == "" and control is Label:
			words = control.text
		if words != "":
			show_page(control, "Inspect", words)
			view.set_input_as_handled()
			return
		control = control.get_parent_control()


func show_page(source: Node, title: String, words: String, search := false):
	_owner = weakref(source)
	var focus := get_viewport().gui_get_focus_owner()
	_old = weakref(focus) if focus else null
	_heading = title
	_device()
	_panel.show()
	MenuPause.hold(self)
	if _book == null and not search:
		_book = GlossaryPanel.new()
		_book.hide()
		_text.get_parent().add_child(_book)
		_book.size_flags_vertical = Control.SIZE_EXPAND_FILL
		_book.closed.connect(back)
		_book.show_contents()
	_filter.visible = search
	_filter.clear()
	_lines = Array(words.split("\n"))
	_text.add_theme_font_size_override("normal_font_size", 26 if reading else 19)
	_text.add_theme_color_override("default_color", Color.WHITE if contrast else IVORY)
	_search("")
	_return.grab_focus()
	if search:
		_filter.grab_focus()


func _search(query: String):
	var result := []
	var owner = _owner.get_ref() if _owner else null
	var log_links: Dictionary = owner.get_meta("log_links", {}) if owner and owner.has_meta("history") else {}
	var whole_group := false
	for line in _lines:
		if line.begins_with("◆ "):
			whole_group = line.findn(query) >= 0
		if query == "" or whole_group or line.findn(query) >= 0:
			var safe: String = line.replace("[", "[lb]") if _filter.visible else line
			if log_links.has(line):
				safe = "[url=turn:%s]%s[/url]" % [log_links[line], safe]
			result.append(safe)
	var words := "\n".join(result)
	_text.text = _book._linked(words) if not _filter.visible and _book != null else words
	_text.scroll_to_line(0)


func _process(_delta):
	if _panel.visible and (_owner.get_ref() == null or SceneTransition.is_changing()):
		back()


func _term(subject):
	if str(subject).begins_with("turn:"):
		var owner = _owner.get_ref()
		if owner != null and owner.has_meta("go_to_action"):
			back()
			owner.get_meta("go_to_action").call(int(str(subject).get_slice(":", 1)))
		return
	if _book != null and _book.open_subject(str(subject)):
		_book.show()
		_text.hide()


func back():
	if _book != null and _book.visible:
		_book.hide()
		_text.show()
		return
	_panel.hide()
	MenuPause.release(self)
	var old = _old.get_ref() if _old else null
	if is_instance_valid(old) and old.is_visible_in_tree():
		old.grab_focus()


static func marks(left: int, most: int) -> String:
	return "◆".repeat(clampi(left, 0, most)) + "◇".repeat(clampi(most - left, 0, most))


static func reserve(key: String, spent: Dictionary) -> String:
	# PROPOSAL same portrait language as Devotion, only inside the opt-in trial.
	if key == "enfina" and not Campaign.enfina_trial.is_empty():
		var trial = load("res://combat/EnfinaTrial.gd")
		if Campaign.enfina_trial.get("arena", false) or trial.in_grove():
			return "Techniques " + marks(Campaign.enfina_trial.points, trial.POINTS)
	var definition: CombatantDefinition = CombatantDatabase.combatants.get(key)
	if definition != null:
		for passive in spent.get("passives", definition.passives):
			if passive != null and passive.spare_castings > 0 and passive.required_level <= spent.get("level", Campaign.party_level):
				var most: int = passive.spare_castings
				return passive.name + " " + marks(most - int(spent.get("spare_spent", 0)), most)
	return ""


static func on_map(key: String) -> String:
	return reserve(key, Campaign.party_state.get(key, {}).get("spent_until_rest", {}))


## Reusable non-interactive mark. Never capture the click intended for its parent.
static func badge(host: Control, called: String, words: String, at_top := true, colour := IVORY) -> Label:
	var label := host.get_node_or_null(called) as Label
	if not label:
		label = Label.new()
		label.name = called
		label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		label.add_theme_font_size_override("font_size", 13)
		label.add_theme_constant_override("outline_size", 5)
		label.add_theme_color_override("font_outline_color", Color("070e17"))
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		host.add_child(label)
		label.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP if at_top else Control.PRESET_CENTER_BOTTOM)
		label.grow_horizontal = Control.GROW_DIRECTION_BOTH
		label.grow_vertical = Control.GROW_DIRECTION_END if at_top else Control.GROW_DIRECTION_BEGIN
	label.visible = words != ""
	label.text = words
	label.add_theme_color_override("font_color", colour)
	label.reset_size()
	return label


static func portrait(face: Control, key: String, spent: Dictionary, active := false):
	var icon := face.get_node_or_null("Layout/Icon") as Control
	if icon == null:
		return
	var words := reserve(key, spent)
	if not active:
		words = words.get_slice(" ", 1) if words != "" else ""
	if Coop.on() and Campaign.party_order.has(key):
		words = "P%d  " % (1 + Coop.controller_of(key)) + words
	var old: String = icon.get_meta(&"reserve", "")
	icon.set_meta(&"reserve", words)
	var label := badge(icon, "Reserve", words)
	if old.count("◆") > words.count("◆") and words != "" and UiFeel.shown():
		label.modulate = Color(1.7, 1.4, 0.6)
		label.create_tween().tween_property(label, "modulate", Color.WHITE, 0.45)


static func payment(fight: Combat, caster: Dictionary, skill: SkillDefinition) -> String:
	if not fight or caster.is_empty() or skill is ItemDefinition or skill.spell_slot_level <= 0:
		return ""
	if fight.cannot_cast_here(caster):
		return "Casting blocked"
	if fight.casts_without_gates(caster):
		return "No Gate"
	var left := fight.spares_left(caster, skill)
	if left > 0 and caster.get("cast_through", 0) <= 0:
		var most := fight.spares_most(caster)
		return "%s %s → %s" % [fight.spares_name(caster), marks(left, most), marks(left - 1, most)]
	var gate := int(caster.get("cast_through", 0))
	if gate <= 0:
		gate = fight.slot_available_for(caster, skill.spell_slot_level)
	return Stats.gate_name(gate) if gate > 0 else "No Gate left"


static func skill_mark(action: Button, skill: SkillDefinition, secondary: bool, payment_text: String):
	var tag := "S" if secondary else "M"
	if skill.reaction_only:
		tag = "R"
	elif skill.is_reactive:
		tag += "/R"
	if payment_text.contains("◆"):
		tag += " ◆"
	elif payment_text != "" and skill.spell_slot_level > 0:
		for gate in range(skill.spell_slot_level, 10):
			if Stats.gate_name(gate) == payment_text:
				badge(action, "CostMark", tag + " " + Stats.short_gate_name(gate), false, Stats.gate_colour(gate))
				return
	badge(action, "CostMark", tag, false, Stats.gate_colour(skill.spell_slot_level) if skill.spell_slot_level > 0 else IVORY)



static func compare(piece: EquipmentDefinition, only := "") -> String:
	var rows := []
	for key in Campaign.party_order:
		if (only != "" and only != key) or not Campaign.can_use(key, piece):
			continue
		var slot := piece.slot_key()
		var old := EquipmentDefinition.named(Campaign.equipped_in(key, slot))
		var owner: CombatantDefinition = CombatantDatabase.combatants.get(key)
		var changes := []
		if slot == "weapon":
			changes.append("Weapon base %+d" % (piece.weapon_base - (old.weapon_base if old else Stats.WEAPON_BASE)))
		if slot == "armour" and owner:
			var before := old.defense_at(Campaign.party_level) if old else owner.defense_at(Campaign.basic_armour_level(key, Campaign.party_level))
			changes.append("Defense %+d" % (piece.defense_at(Campaign.party_level) - before))
		if old and old.passive and old.passive != piece.passive:
			changes.append("− " + old.passive.name)
		if piece.passive and (not old or old.passive != piece.passive):
			changes.append("+ " + piece.passive.name)
		if piece.is_container():
			changes.append("%d slots" % piece.slots)
		rows.append("%s   %s → %s   %s" % [Campaign.display_name_of(key), old.name if old else "Basic", piece.name, ", ".join(changes)])
	return "\n".join(rows)


static func slot_name(key: String, slot: int) -> String:
	return "%s · %s %d" % [Campaign.display_name_of(key), "Combat" if slot < Campaign.combat_slots_of(key) else "Bag", slot + 1]


static func transfer(from: String, slot: int, to: String, dest: int) -> String:
	var source := Campaign.inventory_of(from)
	if slot < 0 or slot >= source.size():
		return ""
	var a: String = source[slot]
	var b: String = Campaign.inventory_of(to)[dest]
	var recipe := Campaign.combination_of(a, b)
	var change := "Move" if a == "" or b == "" else "Swap"
	if recipe != "" and Campaign.count_in(to, dest) == 1:
		change = "Combine → " + ItemDatabase.item(recipe).name
	elif a == b and a != "" and Campaign.holds_at(to, dest, a) > 1:
		change = "Stack"
	var left := ItemDatabase.item(a) if a != "" else null
	var right := ItemDatabase.item(b) if b != "" else null
	return "%s\n%s · %s\n%s · %s" % [change, slot_name(from, slot), left.name if left else "Empty", slot_name(to, dest), right.name if right else "Empty"]


static var rest_report := ""
static var before_rest := {}


static func begin_rest():
	before_rest = Campaign.party_state.duplicate(true)


static func end_rest(long_rest: bool):
	var rows := ["Long rest   ·   Prepare spells and review Paths" if long_rest else "Short rest   ·   Prepared spells and Paths stay"]
	rows.append("The party makes it to yet another day" if long_rest else "The party manages to spend some time together and rest.")
	for key in Campaign.party_order:
		var old: Dictionary = before_rest.get(key, {})
		var now: Dictionary = Campaign.party_state.get(key, {})
		if now.is_empty():
			continue
		var was: Dictionary = old.get("spent_until_rest", {})
		var text := "%s   HP %d → %d" % [Campaign.display_name_of(key), old.get("hp", 0), now.get("hp", 0)]
		var prior := reserve(key, was)
		if prior != "":
			text += "   ·   " + (prior + " full" if prior == on_map(key) and not prior.contains("◇") else prior + " → " + on_map(key))
		var slots: Array = now.get("spell_slots", [])
		var earlier: Array = old.get("spell_slots", [])
		for i in range(1, mini(slots.size(), earlier.size())):
			if slots[i] != earlier[i]:
				text += "   ·   %s %d → %d" % [Stats.short_gate_name(i), earlier[i], slots[i]]
		for move in was.get("uses", {}):
			var skill: SkillDefinition = SkillDatabase.skills.get(move)
			if skill:
				text += "   ·   " + skill.name + " restored"
		rows.append(text)
	rest_report = "\n".join(rows)
	before_rest.clear()
	var slot := &"long_rest_result" if long_rest else &"short_rest_result"
	MapFeel.sound(slot if GameSounds.stream(slot) != null else &"rest", -2.0)
