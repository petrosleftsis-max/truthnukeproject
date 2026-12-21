extends VBoxContainer
class_name SaveLoadPanel
## The list of saves, to save into or load from (SaveGame). Saving offers the
## three slots; loading offers those and the three automatic saves made before
## fights. Writing over a save, and loading in the middle of a run, ask first.
##
## Built in code, by the pause menu and the title screen.

## Back was pressed.
signal closed

const MUTED := Color("8296a9")
const GOLD := Color(1.0, 0.84, 0.35)

## Saving rather than loading.
var saving := false
## Whether loading asks first - not from the title screen, where nothing is lost.
var asks_before_loading := true
## The slot waiting to be confirmed, or "".
var pending := ""

var _list: VBoxContainer = null
var _note: Label = null
var _confirm_row: HBoxContainer = null
var _confirm_text: Label = null
var _yes: Button = null
var _no: Button = null
var _back: Button = null
var _focus: FocusOnDemand = null


## Builds it for saving or for loading.
func open_as(save: bool, ask_before_loading: bool = true):
	saving = save
	asks_before_loading = ask_before_loading
	alignment = BoxContainer.ALIGNMENT_CENTER
	add_theme_constant_override("separation", 12)
	var title := Label.new()
	title.theme_type_variation = &"HeaderLabel"
	title.add_theme_font_size_override("font_size", 30)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.text = "Save Game" if saving else "Load Game"
	add_child(title)
	_list = VBoxContainer.new()
	_list.add_theme_constant_override("separation", 6)
	add_child(_list)
	_note = Label.new()
	_note.name = "Note"
	_note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_note.add_theme_color_override("font_color", GOLD)
	add_child(_note)
	_confirm_row = HBoxContainer.new()
	_confirm_row.alignment = BoxContainer.ALIGNMENT_CENTER
	_confirm_row.add_theme_constant_override("separation", 10)
	_confirm_row.visible = false
	add_child(_confirm_row)
	_confirm_text = Label.new()
	_confirm_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_confirm_text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_confirm_row.add_child(_confirm_text)
	_yes = Button.new()
	_yes.name = "Yes"
	_yes.text = "Yes"
	_yes.pressed.connect(_on_yes)
	_confirm_row.add_child(_yes)
	_no = Button.new()
	_no.name = "No"
	_no.text = "No"
	_no.pressed.connect(_on_no)
	_confirm_row.add_child(_no)
	_back = Button.new()
	_back.name = "Back"
	_back.text = "Back"
	_back.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_back.pressed.connect(func(): closed.emit())
	add_child(_back)
	redraw()


## The slots as they stand now.
func redraw():
	for child in _list.get_children():
		_list.remove_child(child)
		child.queue_free()
	var slots: Array = SaveGame.MANUAL_SLOTS if saving else SaveGame.AUTO_SLOTS + SaveGame.MANUAL_SLOTS
	var first: Control = null
	for slot in slots:
		if slot == SaveGame.AUTO_SLOTS[0] or slot == SaveGame.MANUAL_SLOTS[0]:
			FieldGuide.note(_list, "Automatic · before combat" if slot in SaveGame.AUTO_SLOTS else "Manual saves")
		var button := Button.new()
		button.name = "Slot_" + slot
		button.text = SaveGame.describe(slot)
		button.tooltip_text = button.text + "\n" + SaveGame.summary(slot).get("party", "")
		button.clip_text = true
		button.alignment = HORIZONTAL_ALIGNMENT_LEFT
		button.custom_minimum_size = Vector2(560, 0)
		# Nothing to load from an empty one.
		button.disabled = not saving and not SaveGame.exists(slot)
		button.pressed.connect(_on_slot.bind(slot))
		_list.add_child(button)
		if first == null and not button.disabled:
			first = button
	if first == null:
		first = _back
	if _focus == null:
		_focus = FocusOnDemand.attach(self, first)
	else:
		_focus.remember(first)


func _on_slot(slot: String):
	if pending != "":
		return
	_note.text = ""
	if saving and SaveGame.exists(slot):
		var old := SaveGame.summary(slot)
		var scene := get_tree().current_scene as ExplorationScene
		var place := SaveGame._place_name(scene.map_path()) if scene else ""
		_ask(slot, "Write over this save?\nSaved · %s · %s · %s\nNow · %s · %s · %s" % [old.get("place", ""), old.get("when", ""), old.get("party", old.get("leader", "")), place, Time.get_datetime_string_from_system(false, true), ", ".join(Campaign.party_order.map(func(key): return Campaign.display_name_of(key)))])
	elif saving:
		_save(slot)
	elif asks_before_loading:
		_ask(slot, "Load it? Anything since the last save is lost.")
	else:
		SaveGame.load_slot(slot)


func _ask(slot: String, question: String):
	pending = slot
	_confirm_text.text = question
	_confirm_row.visible = true
	# PROPOSAL. Prevent a second press from committing a destructive action.
	_list.hide()
	_back.hide()
	_confirm_row.custom_minimum_size.x = _list.get_combined_minimum_size().x
	_focus.remember(_no)
	_no.grab_focus()


func _finish_question():
	pending = ""
	_confirm_row.hide()
	_list.show()
	_back.show()


func _return_to(slot: String):
	var button := _list.get_node_or_null("Slot_" + slot) as Button
	if button != null and not button.disabled:
		_focus.remember(button)
		button.grab_focus()


func _on_yes():
	var slot := pending
	if slot == "":
		return
	_finish_question()
	_return_to(slot)
	if saving:
		_save(slot)
	else:
		SaveGame.load_slot(slot)


func _on_no():
	var slot := pending
	_finish_question()
	_return_to(slot)


func _save(slot: String):
	var why := SaveGame.why_not(get_tree())
	if why != "":
		_note.text = why
		return
	_note.text = "Saved." if SaveGame.save(slot, get_tree()) else "It could not be saved."
	redraw()
	_return_to(slot)
