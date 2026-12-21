extends CanvasLayer
class_name PrepareSpells
## Which spells somebody goes into the coming fights with (Campaign "Preparing spells";
## the designer, 2026-11-05). Put up by the map whenever Campaign.prepare_due: after a
## long rest, and as a dungeon that says so begins. Each caster in turn, for whoever
## steers them: so many spells by their level, a lock on any that should stay prepared
## through the next long rest, and Done. A window is shown only to the player who
## steers that character (over a network, on their own machine; on one screen, with the
## focus theirs). Somebody with no caster, or done before the other, is told who they
## are waiting for. Everybody can look through the character sheets and the glossary
## meanwhile. Up here only this machine's party stands; nothing else waits for it over a
## network. The spellbook is also used for the dungeon's opening preparation.

signal finished

const INK := Color("dce8f5")
const MUTED := Color("8296a9")
const WARM := Color("e8c27a")
const LOCKED := Color("f0a15a")
const PANEL_SIZE := Vector2(720, 560)

var _panel: PanelContainer = null
var _title: Label = null
var _count: Label = null
var _note: Label = null
var _scroll: ScrollContainer = null
var _rows: VBoxContainer = null
var _same: Button = null
var _done: Button = null
var _sheets: Button = null
var _glossary: Button = null
var _glossary_panel: PanelContainer = null

## Whoever is being prepared for, "" while waiting on somebody else.
var preparing := ""
var _picked: Array = []
var _locks: Array = []
## Spell key -> its button, and its lock.
var _spell_buttons := {}
var _lock_buttons := {}
## Whether this machine has nobody left to prepare for and is waiting on the other's.
var waiting := false
## The groups stood still by waiting, not being a menu by then (Net needs those keys).
var _rooted: Array = []


func _ready():
	name = "PrepareSpells"
	# Under the character sheet, which goes over it (layer 8).
	layer = 7
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build()
	MenuPause.hold(self)
	_next()


func _process(_delta):
	# Centred by hand: anchors resolve against nothing under a bare CanvasLayer.
	_panel.reset_size()
	_panel.position = ((_panel.get_viewport_rect().size - _panel.size) / 2.0).round()
	if _glossary_panel != null and _glossary_panel.visible:
		_glossary_panel.reset_size()
		_glossary_panel.position = ((_glossary_panel.get_viewport_rect().size - _glossary_panel.size) / 2.0).round()
	_refresh_party()
	# Waiting: the other player has finished, or the other machine has gone.
	if waiting:
		if Campaign.preparing_left().is_empty():
			_finish()
		elif not own_left().is_empty():
			_next()
		else:
			_say_who_it_is()


## PROPOSAL throughout this window and spell_diagram.gd: wording, dimensions, timings,
## colours and browsing categories. No category affects who can cast a spell.
const Diagram = preload("res://ui/spell_diagram.gd")
const E = EffectDefinition.EffectType
const GOLD := Color("bd9554")
const ROLES := ["All purposes", "Damage", "Healing", "Protection", "Buffs", "Debuffs", "Control", "Summoning", "Exploration", "Reactions"]
var _party: HBoxContainer
var _work: VBoxContainer
var _search: LineEdit
var _filters := []
var _sort: OptionButton
var _chosen: VBoxContainer
var _fixed: VBoxContainer
var _fold: Button
var _meter: ProgressBar
var _info: RichTextLabel
var _art: TextureRect
var _heading: Label
var _diagram: Diagram
var _legend: Label
var _action: Button
var _pin: Button
var _undo_button: Button
var _clear: Button
var _confirm: HBoxContainer
var _continue: Button
var _presets: HBoxContainer
var _names: OptionButton
var _name: LineEdit
var _book: GlossaryPanel
var _history := []
var _tags := {}
var _entries := {}
var _always := []
var _owner := {}
var _view := ""
var _held := ""
var _swap := ""
var _swap_lock := false
var _remote := {}
var _party_state := []
var _review: HBoxContainer
var _review_list: OptionButton
var _reviewer := ""
var _review_scroll: ScrollContainer
var _review_text: Label


static func _style(fill: Color, edge: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.border_color = edge
	style.set_border_width_all(1)
	style.set_corner_radius_all(5)
	style.content_margin_left = 8
	style.content_margin_right = 8
	style.content_margin_top = 4
	style.content_margin_bottom = 4
	return style


func _label(parent: Control, words: String, colour := INK, height := 15) -> Label:
	var label := Label.new()
	label.text = words
	label.add_theme_font_size_override("font_size", height)
	label.add_theme_color_override("font_color", colour)
	parent.add_child(label)
	return label


static func _button(called: String, words: String, pressed: Callable) -> Button:
	var button := Button.new()
	button.name = called
	button.text = words
	button.custom_minimum_size = Vector2(0, 33)
	button.add_theme_font_size_override("font_size", 15)
	button.add_theme_stylebox_override("normal", _style(Color("192c42"), Color("375069")))
	button.add_theme_stylebox_override("hover", _style(Color("2a425c"), GOLD))
	button.add_theme_stylebox_override("pressed", _style(Color("4a3825"), WARM))
	button.add_theme_stylebox_override("hover_pressed", _style(Color("665034"), WARM))
	button.add_theme_color_override("font_pressed_color", WARM)
	button.add_theme_color_override("font_hover_color", Color.WHITE)
	if pressed.is_valid():
		button.pressed.connect(pressed)
	return button


func _bar(parent: Control) -> HBoxContainer:
	var bar := HBoxContainer.new()
	bar.alignment = BoxContainer.ALIGNMENT_CENTER
	bar.add_theme_constant_override("separation", 7)
	parent.add_child(bar)
	return bar


func _pane(parent: Control, weight: float) -> VBoxContainer:
	var frame := PanelContainer.new()
	frame.add_theme_stylebox_override("panel", _style(Color("101d2e"), Color("584d3d")))
	frame.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	frame.size_flags_stretch_ratio = weight
	parent.add_child(frame)
	var column := VBoxContainer.new()
	frame.add_child(column)
	return column


func _list(parent: Control) -> VBoxContainer:
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.follow_focus = true
	parent.add_child(scroll)
	var rows := VBoxContainer.new()
	rows.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(rows)
	return rows


func _options(parent: Control, items: Array) -> OptionButton:
	var option := OptionButton.new()
	option.fit_to_longest_item = false
	option.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	option.add_theme_font_size_override("font_size", 14)
	for item in items:
		option.add_item(item)
	parent.add_child(option)
	return option


func _build():
	_panel = PanelContainer.new()
	_panel.name = "Panel"
	_panel.add_theme_stylebox_override("panel", _style(Color("091422"), GOLD))
	_panel.custom_minimum_size = Vector2(1240, 682)
	add_child(_panel)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 7)
	_panel.add_child(column)
	_title = _label(column, "", WARM, 23)
	_title.tooltip_text = FieldGuide.rest_report
	_title.mouse_filter = Control.MOUSE_FILTER_STOP
	_title.theme_type_variation = GameFonts.HEADER
	_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	if FieldGuide.rest_report.begins_with("Long rest"):
		var results := _label(column, FieldGuide.rest_report.replace("\n","   ·   "), WARM, 17)
		results.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		results.max_lines_visible = 3
		results.tooltip_text = FieldGuide.rest_report
		results.mouse_filter = Control.MOUSE_FILTER_STOP
	_party = _bar(column)
	_review = _bar(column)
	_review_list = _options(_review, [])
	_review_list.item_selected.connect(_inspect_party)
	_review.add_child(_button("CloseReview", "Close", _close_review))
	_review_scroll = ScrollContainer.new()
	_review_scroll.custom_minimum_size.y = 95
	_review_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	column.add_child(_review_scroll)
	_review_text = _label(_review_scroll, "")
	_review_text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_review_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_close_review()
	_work = VBoxContainer.new()
	_work.size_flags_vertical = Control.SIZE_EXPAND_FILL
	column.add_child(_work)
	var tools := _bar(_work)
	_search = LineEdit.new()
	_search.placeholder_text = "Search spells"
	_search.clear_button_enabled = true
	_search.custom_minimum_size.x = 205
	_search.text_changed.connect(func(_value): _filter())
	tools.add_child(_search)
	for choices in [ROLES, ["All actions", "Main", "Secondary", "Reaction"], ["All Gates"], ["All elements"], ["All spells", "Prepared", "Unprepared", "Locked"]]:
		var filter := _options(tools, choices)
		filter.item_selected.connect(func(_index): _filter())
		_filters.append(filter)
	_sort = _options(tools, ["By Gate", "By name", "Recent first", "By purpose"])
	_sort.item_selected.connect(func(_index): _filter())
	tools.add_child(_button("Reset", "Reset", _reset_filters))
	var pages := _bar(_work)
	pages.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var left := _pane(pages, 1.05)
	_label(left, "◆  Spellbook", WARM, 18)
	_rows = _list(left)
	_scroll = _rows.get_parent()
	var middle := _pane(pages, 0.94)
	_count = _label(middle, "", WARM, 17)
	_meter = ProgressBar.new()
	_meter.show_percentage = false
	_meter.custom_minimum_size.y = 5
	_meter.add_theme_stylebox_override("fill", _style(GOLD, GOLD))
	middle.add_child(_meter)
	_chosen = _list(middle)
	_label(middle, "", FieldGuide.IVORY).name = "Reserve"
	_fold = _button("Always", "", func(): _fixed.get_parent().visible = not _fixed.get_parent().visible; _fold_title())
	middle.add_child(_fold)
	_fixed = _list(middle)
	_fixed.get_parent().size_flags_stretch_ratio = 0.45
	var right := _pane(pages, 1.25)
	var top := _bar(right)
	_art = TextureRect.new()
	_art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_art.custom_minimum_size = Vector2(52, 52)
	top.add_child(_art)
	_heading = _label(top, "", WARM, 19)
	_heading.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_heading.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_diagram = Diagram.new()
	_diagram.custom_minimum_size.y = 132
	right.add_child(_diagram)
	_legend = _label(right, "Open ground     White · caster     Blue · reach     Gold · area", MUTED, 13)
	_info = RichTextLabel.new()
	_info.bbcode_enabled = true
	_info.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_info.add_theme_font_size_override("normal_font_size", 15)
	_info.meta_clicked.connect(func(subject): _open_glossary(); _book.open_subject(str(subject)))
	right.add_child(_info)
	var actions := _bar(right)
	_action = _button("Select", "", _select_current)
	_pin = _button("Pin", "", _lock_current)
	actions.add_child(_action)
	actions.add_child(_pin)
	if FieldGuide.reading or get_viewport().get_visible_rect().size.x < 1150:
		_info.add_theme_font_size_override("normal_font_size", 23)
		var tabs := _bar(_work)
		_work.move_child(tabs, pages.get_index())
		var names := ["Spellbook", "Prepared", "Details"]
		for i in names.size():
			var pick := _button("Pane" + str(i), names[i], func():
				for j in pages.get_child_count():
					pages.get_child(j).visible = i == j
					tabs.get_child(j).set_pressed_no_signal(i == j))
			pick.toggle_mode = true
			tabs.add_child(pick)
			pages.get_child(i).visible = i == 0
			pick.set_pressed_no_signal(i == 0)
	_build_presets(_work)
	_note = _label(column, "", INK)
	_note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_confirm = _bar(column)
	_confirm.add_child(_button("Return", "Return to spellbook", _return_to_book))
	_continue = _button("Continue", "Continue", _commit)
	_confirm.add_child(_continue)
	_confirm.hide()
	# The picker also uses this spellbook’s styles. Resolve it only when needed.
	if not Campaign.enfina_trial.is_empty():
		var techniques = load("res://ui/technique_picker.gd")
		if techniques.at_rest():
			techniques.rest_button(_bar(column))
	var buttons := _bar(column)
	_sheets = _button("Sheets", "Character sheets", _open_sheets)
	_glossary = _button("Glossary", "Glossary", _open_glossary)
	_same = _button("Same", "Same as last time", _same_as_last_time)
	_undo_button = _button("Undo", "Undo", _undo)
	_clear = _button("Clear", "Clear unlocked", _apply.bind([]))
	_done = _button("Done", "Done", _on_done)
	for button in [_sheets, _glossary, _same, _undo_button, _clear, _done]:
		buttons.add_child(button)
	_build_glossary()
	Net.preparation_status.connect(_remote_status)


## Those of the casters still to prepare whom this machine's player steers.
func own_left() -> Array:
	return Campaign.preparing_left().filter(func(key): return not Coop.on() or Coop.is_local(Coop.controller_of(key)))


func _next():
	var mine := own_left()
	if mine.is_empty():
		if Campaign.preparing_left().is_empty():
			_finish()
		else:
			_wait()
		return
	_show_caster(mine[0])


func _show_caster(key: String):
	if waiting:
		waiting = false
		_root_own_groups(false)
		MenuPause.hold(self)
	preparing = key
	_picked = Campaign.prepared_list(key).duplicate()
	_locks = Campaign.locked_spells.get(key, []).duplicate()
	var player := Coop.controller_of(key)
	# On one screen, theirs alone to answer while it is up.
	if Coop.on() and not Net.with_another():
		Coop.take_focus(player, self)
	_title.text = "%s: prepare spells" % Campaign.display_name_of(key)
	if Coop.on():
		_title.text += " - %s" % Coop.name_of(player)
	_view = ""
	_held = ""
	_title.text += "   ·   Level %d" % Campaign.party_level
	_work.show()
	_scroll.show()
	_clear.show()
	_undo_button.show()
	_same.visible = not Campaign.last_prepared.get(key, []).is_empty()
	_done.show()
	_history.clear()
	_close_review()
	_cancel()
	_owner = _preparer()
	_always = Campaign.always_prepared(key)
	_fixed.get_parent().visible = not _always.is_empty()
	_fold.visible = not _always.is_empty()
	_fold_title()
	_fill_rows()
	_reset_filters()
	_refresh_presets()
	_refresh()
	if not _spell_buttons.is_empty():
		_show_details(_spell_buttons.keys()[0])
	_scroll.scroll_vertical = 0


func _empty(box: Control):
	for child in box.get_children():
		box.remove_child(child)
		child.queue_free()


func _fill_rows():
	_empty(_rows)
	_empty(_fixed)
	_spell_buttons.clear()
	_lock_buttons.clear()
	_entries.clear()
	_tags.clear()
	for i in [2, 3]:
		var filter: OptionButton = _filters[i]
		while filter.item_count > 1:
			filter.remove_item(1)
	for spell in Campaign.prepare_choices(preparing):
		var skill: SkillDefinition = SkillDatabase.skills[spell]
		_tags[spell] = _categories(skill)
		_entries[spell] = _row(_rows, spell, true)
		_add_option(_filters[2], Stats.gate_name(skill.spell_slot_level))
		for element in _tags[spell]:
			if not ROLES.has(element):
				_add_option(_filters[3], element)
	_picked = _picked.filter(func(key): return _entries.has(key)).slice(0, Campaign.prepare_limit())
	_locks = _locks.filter(func(key): return _picked.has(key))
	for spell in _always:
		var button := _spell_button(spell)
		button.text = "∞  " + button.text + "  ·  " + _source(preparing, spell)
		button.pressed.connect(_show_details.bind(spell))
		_fixed.add_child(button)


func _source(key: String, spell: String) -> String:
	for passive in CharacterSheet.passives_on_the_map(key, CombatantDatabase.combatants[key]):
		if passive != null and passive.spare_casting_spells.has(spell):
			return passive.name
	if Campaign.path_spells_prepared(key).has(spell):
		var path := SubclassDefinition.named(Campaign.subclass_of(key))
		return path.name if path != null else "Path"
	return "Granted"


func _fold_title():
	var reserve: Label = _fold.get_parent().get_node("Reserve")
	reserve.text = FieldGuide.on_map(preparing)
	reserve.visible = reserve.text != ""
	reserve.tooltip_text = "Shared castings. Spent before a Gate. Both spells stay prepared at zero."
	reserve.mouse_filter = Control.MOUSE_FILTER_STOP
	_fold.text = ("−" if _fixed.get_parent().visible else "+") + "  Always prepared · %d not counted" % _always.size()


func _add_option(option: OptionButton, value: String):
	for i in option.item_count:
		if option.get_item_text(i) == value:
			return
	option.add_item(value)


## Tags can overlap. Element names double as filter keys.
func _categories(skill: SkillDefinition) -> Array:
	var tags := []
	if skill.is_reactive:
		tags.append("Reactions")
	if OutsideMoves.shown_out_of_combat(skill):
		tags.append("Exploration")
	if skill.deals_damage:
		tags.append_array(["Damage", Damage.type_name(skill.damage_type)])
	for effect in skill.all_effects():
		match effect.type:
			E.DAMAGE, E.DAMAGE_OVER_TIME:
				tags.append_array(["Damage", Damage.type_name(effect.damage_type)])
			E.HEAL, E.REVIVE, E.OVERHEAL:
				tags.append("Healing")
			E.RESISTANCE, E.INVISIBLE, E.HIDE, E.CANCEL_CASTING:
				tags.append("Protection")
			E.PUSH, E.PULL, E.TRAP, E.SWALLOW:
				tags.append("Control")
			E.SUMMON, E.SUMMON_DECOY, E.FAMILIAR:
				tags.append("Summoning")
			E.STAT_MODIFIER:
				tags.append("Buffs" if effect.modifier_amount > 0 else "Debuffs")
			E.STAT_MULTIPLIER:
				tags.append("Buffs" if effect.stat_multiplier > 1 else "Debuffs")
			E.ZONE:
				if effect.zone_costly or effect.zone_false_ground:
					tags.append("Control")
				if effect.zone_turn_damage > 0:
					tags.append_array(["Healing"] if effect.zone_heals else ["Damage", Damage.type_name(effect.damage_type)])
			E.DISPEL, E.DISPEL_MAGIC:
				tags.append("Protection" if skill.targets_ally else "Debuffs")
		var condition := effect.zone_condition if effect.type == E.ZONE else effect.condition
		if condition != null:
			var friendly := effect.zone_for == 0 if effect.type == E.ZONE else skill.targets_ally
			tags.append("Buffs" if friendly else "Debuffs")
			if condition.skips_turn or condition.prevents_movement or condition.prevents_approach or condition.prevents_spells or condition.turns_on_own_side or condition.movement_factor < 1:
				tags.append("Control")
			if condition.defense_change > 0 or condition.damage_taken_change < 0:
				tags.append("Protection")
			if condition.mends_share > 0:
				tags.append("Healing")
			if condition.dot_strength != 0 or condition.dot_modifier > 0 or condition.dot_max > 0:
				tags.append_array(["Damage", Damage.type_name(condition.dot_type)])
	return tags


func _reset_filters():
	_search.clear()
	for filter in _filters:
		filter.select(0)
	_sort.select(0)
	_filter()


func _matches(spell: String) -> bool:
	var skill: SkillDefinition = SkillDatabase.skills[spell]
	var query := _search.text.strip_edges()
	if query != "" and (skill.name + " " + skill.description).findn(query) < 0:
		return false
	for i in [0, 3]:
		if _filters[i].selected and not _tags[spell].has(_filters[i].text):
			return false
	var action: int = _filters[1].selected
	if action == 3 and not skill.is_reactive:
		return false
	if action in [1, 2] and (skill.outside_only() or skill.reaction_only or skill.is_secondary != (action == 2)):
		return false
	if _filters[2].selected and _filters[2].text != Stats.gate_name(skill.spell_slot_level):
		return false
	match _filters[4].selected:
		1: return _picked.has(spell)
		2: return not _picked.has(spell)
		3: return _locks.has(spell)
	return true


func _fresh(spell: String) -> bool:
	return Campaign.seen_spells.has(preparing) and not Campaign.seen_spells[preparing].has(spell)


func _group(spell: String) -> String:
	var skill: SkillDefinition = SkillDatabase.skills[spell]
	match _sort.selected:
		0: return Stats.gate_name(skill.spell_slot_level)
		2: return "New" if _fresh(spell) else "Known"
		3:
			for role in ROLES:
				if _tags[spell].has(role):
					return role
			return "Other"
	return ""


func _before(a: String, b: String) -> bool:
	var first: SkillDefinition = SkillDatabase.skills[a]
	var second: SkillDefinition = SkillDatabase.skills[b]
	match _sort.selected:
		0:
			if first.spell_slot_level != second.spell_slot_level:
				return first.spell_slot_level < second.spell_slot_level
		2:
			if _fresh(a) != _fresh(b):
				return _fresh(a)
			var learned: Array = Campaign.learned_spells.get(preparing, [])
			if learned.find(a) != learned.find(b):
				return learned.find(a) > learned.find(b)
			if first.required_level != second.required_level:
				return first.required_level > second.required_level
		3:
			if _group(a) != _group(b):
				return _group(a) < _group(b)
	return first.name.naturalnocasecmp_to(second.name) < 0


func _filter():
	for child in _rows.get_children():
		if child is Label:
			_rows.remove_child(child)
			child.queue_free()
	var spells := _entries.keys()
	spells.sort_custom(_before)
	var last := ""
	var any := false
	for spell in spells:
		var row: Control = _entries[spell]
		row.visible = _matches(spell)
		if not row.visible:
			continue
		any = true
		var group := _group(spell)
		if group != last:
			last = group
			var skill: SkillDefinition = SkillDatabase.skills[spell]
			_label(_rows, group, Stats.gate_colour(skill.spell_slot_level) if _sort.selected == 0 else WARM, 16)
		_rows.move_child(row, -1)
	if not any:
		_label(_rows, "No matching spells", MUTED)


func _spell_button(spell: String) -> Button:
	var skill: SkillDefinition = SkillDatabase.skills[spell]
	var button := _button("Spell_" + spell, skill.name, Callable())
	button.icon = skill.icon
	button.expand_icon = true
	button.add_theme_constant_override("icon_max_width", 26)
	button.alignment = HORIZONTAL_ALIGNMENT_LEFT
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.clip_text = true
	button.mouse_entered.connect(func():
		if _held == "":
			_show_details(spell))
	button.focus_entered.connect(_show_details.bind(spell))
	return button


func _row(parent: Control, spell: String, library: bool) -> HBoxContainer:
	var row := _bar(parent)
	var pick := _spell_button(spell)
	pick.toggle_mode = true
	pick.set_pressed_no_signal(_picked.has(spell))
	pick.toggled.connect(_toggle_spell.bind(spell))
	row.add_child(pick)
	var lock := _button("Lock_" + spell, "", Callable())
	lock.custom_minimum_size.x = 35
	lock.toggle_mode = true
	lock.set_pressed_no_signal(_locks.has(spell))
	lock.tooltip_text = "A locked spell stays prepared through the next long rest."
	lock.toggled.connect(_toggle_lock.bind(spell))
	lock.draw.connect(_draw_lock.bind(lock))
	row.add_child(lock)
	if library:
		var inspect := _button("Inspect", "i", _hold_details.bind(spell))
		inspect.custom_minimum_size.x = 28
		inspect.tooltip_text = "Keep these details open. Press again to follow the pointer."
		inspect.toggle_mode = true
		row.add_child(inspect)
		var skill: SkillDefinition = SkillDatabase.skills[spell]
		pick.tooltip_text = TooltipText.wrap((load("res://ui/combat_ui.gd") as GDScript).details_of(skill, _owner))
		_spell_buttons[spell] = pick
		_lock_buttons[spell] = lock
	else:
		pick.text = "✓  " + pick.text
		if _swap != "" and not _locks.has(spell):
			pick.add_theme_stylebox_override("pressed", _style(Color("68491e"), WARM))
			pick.text = "↔  " + SkillDatabase.skills[spell].name
	return row


func _hold_details(spell: String):
	if _held == spell:
		_held = ""
		return
	_show_details(spell)
	_held = spell


func _draw_lock(button: Button):
	var closed := button.button_pressed
	var colour := WARM if closed else MUTED
	var centre := button.size * 0.5
	button.draw_rect(Rect2(centre + Vector2(-7, -1), Vector2(14, 11)), colour)
	button.draw_arc(centre + Vector2(0 if closed else 9, -1), 5, PI, TAU, 15, colour, 2, true)
	button.draw_circle(centre + Vector2(0, 4), 2, Color("101d2e"))


## Whoever is preparing, as the sheet has them on a map, for what a spell would do in their hands.
func _preparer() -> Dictionary:
	for member in Campaign.party_members():
		if member.get("key", "") == preparing:
			return CharacterSheet.map_entry_of(member)
	return {}


func _show_details(spell: String):
	if preparing == "" or not (_always.has(spell) or _entries.has(spell)):
		return
	if spell != _view:
		if _held != "":
			_entries[_held].get_node("Inspect").set_pressed_no_signal(false)
			_held = ""
		_view = spell
		var skill: SkillDefinition = SkillDatabase.skills[spell]
		_heading.text = skill.name + "\n" + Stats.gate_name(skill.spell_slot_level)
		_heading.add_theme_color_override("font_color", Stats.gate_colour(skill.spell_slot_level))
		_art.texture = skill.icon
		_diagram.show_spell(skill)
		_legend.visible = _diagram.visible
		var details: String = (load("res://ui/combat_ui.gd") as GDScript).details_of(skill, _owner)
		var facts := CharacterSheet.facts_of(skill, _owner)
		if not skill.outside_only():
			facts.append("Also outside a fight" if OutsideMoves.shown_out_of_combat(skill) else "Combat only")
			if skill.targets_fallen:
				facts.append("Fallen ally")
			elif skill.placed_in_reach:
				facts.append("Self then tile" if skill.image_of_self else "Ally then tile")
			elif skill.teleports == SkillDefinition.TeleportWho.CASTER and not skill.swaps_places:
				facts.append("Destination tile")
			elif skill.affects_both_sides:
				facts.append("Both sides")
			elif skill.max_range > 0:
				facts.append("Allies" if skill.targets_ally else "Enemies")
		_info.text = "[color=#e8c27a]" + " · ".join(facts) + "[/color]\n\n" + _book._linked(details.trim_prefix(skill.name).strip_edges())
		_info.scroll_to_line(0)
	var fixed := _always.has(spell)
	_action.disabled = fixed or _locks.has(spell)
	_action.text = "Always prepared" if fixed else ("Remove" if _picked.has(spell) else "Prepare")
	_pin.visible = not fixed
	_pin.text = "Unlock" if _locks.has(spell) else "Lock"


func _select_current():
	_toggle_spell(not _picked.has(_view), _view)


func _lock_current():
	_toggle_lock(not _locks.has(_view), _view)


func _refresh():
	var most := Campaign.prepare_limit()
	_count.text = "Prepared %d of %d" % [_picked.size(), most]
	_meter.max_value = most
	_meter.value = _picked.size()
	_undo_button.disabled = _history.is_empty()
	_clear.disabled = _picked.size() == _locks.size()
	for spell in _entries:
		var button: Button = _spell_buttons[spell]
		var picked := _picked.has(spell)
		button.set_pressed_no_signal(picked)
		_lock_buttons[spell].set_pressed_no_signal(_locks.has(spell))
		button.text = ("✓  " if picked else "") + ("★  " if _fresh(spell) else "") + SkillDatabase.skills[spell].name
		button.self_modulate = Color.WHITE if picked or _picked.size() < most else Color("b0bacc")
	_empty(_chosen)
	for spell in _picked:
		_row(_chosen, spell, false)
	if _picked.size() < most:
		_label(_chosen, "%d open" % (most - _picked.size()), MUTED)
	_filter()
	_show_details(_view)
	_refresh_party()


func _cancel():
	_swap = ""
	_swap_lock = false
	_confirm.hide()
	_note.focus_mode = Control.FOCUS_NONE
	_note.tooltip_text = ""
	_note.text = "%d locked for the next long rest   ·   ★ Newly available" % _locks.size()
	_continue.show()
	_done.disabled = false


func _remember():
	_history.append([_picked.duplicate(), _locks.duplicate()])


func _undo():
	if _history.is_empty():
		return
	var prior: Array = _history.pop_back()
	_picked = prior[0]
	_locks = prior[1]
	_cancel()
	_refresh()


func _toggle_spell(pressed: bool, spell: String):
	if not _entries.has(spell):
		return
	_show_details(spell)
	if pressed:
		_add(spell, false)
	elif _locks.has(spell):
		_refresh()
		_note.text = "Unlock %s first." % SkillDatabase.skills[spell].name
	elif _swap != "":
		var incoming := _swap
		_remember()
		_picked[_picked.find(spell)] = incoming
		if _swap_lock:
			_locks.append(incoming)
		_changed(incoming)
	else:
		_remember()
		_picked.erase(spell)
		_changed()


func _toggle_lock(pressed: bool, spell: String):
	if not _entries.has(spell):
		return
	if pressed and not _picked.has(spell):
		_add(spell, true)
		return
	_remember()
	if pressed:
		_locks.append(spell)
	else:
		_locks.erase(spell)
	_changed()


func _add(spell: String, lock: bool):
	if _picked.size() >= Campaign.prepare_limit():
		_cancel()
		if _locks.size() == _picked.size():
			_note.text = "All %d are locked. Unlock one first." % _picked.size()
		else:
			_swap = spell
			_swap_lock = lock
			_note.text = "All %d prepared. Choose an unlocked spell to replace with %s." % [_picked.size(), SkillDatabase.skills[spell].name]
			_confirm.show()
			_continue.hide()
			_done.disabled = true
		_refresh()
		return
	_remember()
	_picked.append(spell)
	if lock:
		_locks.append(spell)
	_changed(spell)


func _changed(spell := ""):
	_cancel()
	_refresh()
	if spell == "":
		return
	_show_details(spell)
	var target: Button = _chosen.get_child(_picked.find(spell)).get_child(0)
	_arrive.call_deferred(spell, weakref(target))


func _arrive(spell: String, reference: WeakRef):
	if not UiFeel.shown():
		return
	var target = reference.get_ref()
	if target == null or not target.is_visible_in_tree() or not _entries.has(spell):
		return
	_chosen.get_parent().ensure_control_visible(target)
	target.modulate = Color(1.7, 1.5, 1.1)
	target.create_tween().tween_property(target, "modulate", Color.WHITE, 0.4)
	var source: Button = _spell_buttons[spell]
	if source.icon == null or not source.is_visible_in_tree() or not _scroll.get_global_rect().intersects(source.get_global_rect()):
		return
	var icon := TextureRect.new()
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.texture = source.icon
	icon.size = Vector2(26, 26)
	add_child(icon)
	icon.position = source.global_position
	var tween := icon.create_tween()
	tween.tween_property(icon, "position", target.global_position, 0.22).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.tween_callback(icon.queue_free)


func _apply(spells: Array):
	var kept := _locks.duplicate()
	for spell in spells:
		if not kept.has(spell) and _entries.has(spell) and kept.size() < Campaign.prepare_limit():
			kept.append(spell)
	if kept != _picked:
		_remember()
		_picked = kept
	_changed()
	var skipped := []
	for key in spells:
		if kept.has(key):
			continue
		var skill: SkillDefinition = SkillDatabase.skills.get(key)
		skipped.append("%s · %s" % [skill.name if skill != null else key, "full" if _entries.has(key) else "unavailable"])
	if not skipped.is_empty():
		FieldGuide.inspection_prompt(_note, "Skipped   " + ", ".join(skipped.slice(0, 3)) + ("   ·   {inspect} for all" if skipped.size() > 3 else ""))
		_note.focus_mode = Control.FOCUS_ALL
		_note.tooltip_text = "\n".join(skipped)
		_note.mouse_filter = Control.MOUSE_FILTER_STOP


func _same_as_last_time():
	_apply(Campaign.last_prepared.get(preparing, []))


func _on_done():
	if preparing == "" or _swap != "":
		return
	var free := mini(_entries.size(), Campaign.prepare_limit()) - _picked.size()
	if free > 0:
		_note.text = "%s can prepare %d more. Continue with %d prepared and %d locked?" % [Campaign.display_name_of(preparing), free, _picked.size(), _locks.size()]
		_confirm.show()
		_done.disabled = true
	else:
		_commit()


func _commit():
	if preparing == "" or _swap != "":
		return
	_cancel()
	Campaign.seen_spells[preparing] = _entries.keys()
	Campaign.spell_presets[preparing] = _saved.duplicate(true)
	Campaign.set_prepared(preparing, _picked, _locks)
	Campaign.finish_preparing(preparing)
	Net.send_menu_changes()
	Coop.let_go(self)
	preparing = ""
	_next()


## Nobody left for this machine's player to prepare: told who they are waiting for.
func _wait():
	waiting = true
	_work.hide()
	_clear.hide()
	_undo_button.hide()
	_confirm.hide()
	_close_review()
	preparing = ""
	_scroll.visible = false
	_same.visible = false
	_done.visible = false
	_count.text = ""
	_note.text = "You can look through the character sheets and the glossary meanwhile."
	_say_who_it_is()
	# No longer a menu that keeps what it changes, so what the other machine changes
	# reaches here; but the party still stands.
	MenuPause.release(self)
	_root_own_groups(true)


func _say_who_it_is():
	var left: Array = Campaign.preparing_left()
	var players := []
	for key in left:
		var named := Coop.name_of(Coop.controller_of(key))
		if not players.has(named):
			players.append(named)
	_title.text = "Waiting for %s to choose their spells" % " and ".join(players)


func _root_own_groups(on: bool):
	var scene = get_tree().current_scene
	if on:
		_rooted.clear()
		var groups: Dictionary = scene.get("groups") if scene != null and scene.get("groups") != null else {}
		for id in groups:
			if Coop.is_local(id) and is_instance_valid(groups[id]) and not groups[id].rooted:
				groups[id].rooted = true
				_rooted.append(groups[id])
		var alone = scene.get("party") if scene != null else null
		if groups.is_empty() and alone != null and is_instance_valid(alone) and not alone.rooted:
			alone.rooted = true
			_rooted.append(alone)
	else:
		for group in _rooted:
			if is_instance_valid(group):
				group.rooted = false
		_rooted.clear()


func _finish():
	waiting = false
	_root_own_groups(false)
	MenuPause.release(self)
	Coop.let_go(self)
	Campaign.prepare_due = false
	Net.send_menu_changes()
	finished.emit()
	queue_free()


func _exit_tree():
	_root_own_groups(false)
	MenuPause.release(self)
	Coop.let_go(self)


func _open_sheets():
	for node in get_tree().get_nodes_in_group(&"pad_menu"):
		if node is CharacterSheet:
			node.open(true)
			return


func _return_to_book():
	_cancel()
	_refresh()


var _saved := {}


func _build_presets(parent: Control):
	_presets = _bar(parent)
	_label(_presets, "Presets", WARM)
	_names = _options(_presets, [])
	_names.item_selected.connect(func(_i): _name.text = _names.text)
	_presets.add_child(_button("LoadPreset", "Load", _load_preset))
	_name = LineEdit.new()
	_name.placeholder_text = "Preset name"
	_name.max_length = 36
	_name.custom_minimum_size.x = 225
	_presets.add_child(_name)
	_presets.add_child(_button("SavePreset", "Save / update", _save_preset))


func _refresh_presets(selected := ""):
	if selected == "":
		_saved = Campaign.spell_presets.get(preparing, {}).duplicate(true)
		_name.clear()
	_names.clear()
	for key in _saved:
		_names.add_item(key)
		if key == selected:
			_names.select(_names.item_count - 1)
	_names.disabled = _saved.is_empty()
	_presets.get_node("LoadPreset").disabled = _saved.is_empty()


func _save_preset():
	var key := _name.text.strip_edges()
	if key == "":
		_note.text = "Name this preset first."
		return
	_saved[key] = _picked.duplicate()
	_refresh_presets(key)
	_note.text = "Preset saved for this character. Confirm with Done."


func _load_preset():
	if _saved.has(_names.text):
		_apply(_saved[_names.text])


func _remote_status(ready: Dictionary, lists: Dictionary):
	if not Net.follows():
		return
	_remote.clear()
	for key in ready:
		if not Coop.is_local(Coop.controller_of(key)):
			_remote[key] = lists.get(key, []).duplicate()


func _refresh_party():
	var state := []
	for key in Campaign.party_order:
		var list = _remote.get(key, Campaign.prepared_list(key) if Campaign.has_readied(key) else null)
		state.append([key, list, Coop.controller_of(key), preparing == key, _picked.size()])
	if state == _party_state:
		return
	_party_state = state.duplicate(true)
	_empty(_party)
	for data in state:
		var key: String = data[0]
		var list = data[1]
		var status := "Choosing"
		if data[3]:
			status = "%d / %d" % [_picked.size(), Campaign.prepare_limit()]
		elif list != null:
			status = "Ready · %d" % list.size()
		elif Campaign.prepare_choices(key).is_empty():
			status = "—"
		var words := Campaign.display_name_of(key)
		if Coop.on():
			words += " · " + Coop.name_of(data[2])
		if get_viewport().get_visible_rect().size.x < 1150:
			words = words.left(3)
		var face := _button(key, words + "   " + status, _review_party.bind(key))
		face.disabled = list == null
		if data[3]:
			face.add_theme_stylebox_override("disabled", _style(Color("273449"), WARM))
			face.add_theme_color_override("font_disabled_color", WARM)
			face.add_theme_color_override("icon_disabled_color", Color.WHITE)
		face.icon = CombatantDatabase.combatants[key].map_still()
		face.expand_icon = true
		face.clip_text = true
		face.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		face.custom_minimum_size.y = 42
		_party.add_child(face)


func _review_party(key: String):
	_reviewer = key
	_review_list.clear()
	var spells: Array = _remote.get(key, Campaign.prepared_list(key)).duplicate()
	spells.append_array(Campaign.always_prepared(key))
	for spell in spells:
		var skill: SkillDefinition = SkillDatabase.skills.get(spell)
		if skill != null:
			_review_list.add_item(Campaign.display_name_of(key) + "   ·   " + skill.name)
			_review_list.set_item_metadata(_review_list.item_count - 1, spell)
	_review.show()
	_review_scroll.show()
	if _review_list.item_count > 0:
		_inspect_party(0)
	else:
		_review_text.text = "No spells prepared."


func _inspect_party(index: int):
	var skill: SkillDefinition = SkillDatabase.skills[_review_list.get_item_metadata(index)]
	for member in Campaign.party_members():
		if member.key == _reviewer:
			_review_text.text = (load("res://ui/combat_ui.gd") as GDScript).details_of(skill, CharacterSheet.map_entry_of(member))
			_review_scroll.scroll_vertical = 0


func _close_review():
	_review.hide()
	_review_scroll.hide()


func _build_glossary():
	_glossary_panel = PanelContainer.new()
	add_child(_glossary_panel)
	_glossary_panel.hide()
	var column := VBoxContainer.new()
	_glossary_panel.add_child(column)
	_book = GlossaryPanel.new()
	_book.closed.connect(_close_glossary)
	_book.custom_minimum_size = PANEL_SIZE
	column.add_child(_book)
	_book.show_contents()
	column.add_child(_button("BackFromGlossary", "Back", _close_glossary))


func _close_glossary():
	_glossary_panel.hide()
	_panel.show()


func _open_glossary():
	_panel.hide()
	_glossary_panel.show()
