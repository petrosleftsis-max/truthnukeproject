extends CanvasLayer
class_name WorkBoardPanel
## The notices of a board (WorkBoard), over the map: what each wants, where and for how much, and a button to take it on, or to have the
## pay. Campaign.quests does it all, the host's over a network (QuestLog.ask); this only shows how it stands. Holds the game while open.

const LAYER := 38
const MUTED := Color("8296a9")
const GOLD := Color(1.0, 0.84, 0.35)
const STATES := {"taken": "Taken on", "ready": "Done", "done": "Paid"}

var board := ""
var _title := ""
var _rows: VBoxContainer = null


static func open_over(scene: Node, which: String, title: String) -> WorkBoardPanel:
	var panel := WorkBoardPanel.new()
	panel.board = which
	panel._title = title
	panel.name = "WorkBoardPanel"
	panel.layer = LAYER
	panel.process_mode = Node.PROCESS_MODE_ALWAYS
	scene.add_child(panel)
	MenuPause.hold(panel)
	return panel


func close():
	MenuPause.release(self)
	queue_free()


func _ready():
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.5)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(dim)
	var centre := CenterContainer.new()
	centre.set_anchors_preset(Control.PRESET_FULL_RECT)
	centre.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(centre)
	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(720, 0)
	panel.add_theme_stylebox_override("panel", Journal._box(Color("19212c"), Color("2b3947"), 18))
	centre.add_child(panel)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 12)
	panel.add_child(column)
	var heading := Label.new()
	heading.text = _title
	heading.theme_type_variation = GameFonts.HEADER
	heading.add_theme_font_size_override("font_size", 28)
	column.add_child(heading)
	var scroll := ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.custom_minimum_size = Vector2(0, 380)
	column.add_child(scroll)
	_rows = VBoxContainer.new()
	_rows.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_rows.add_theme_constant_override("separation", 10)
	scroll.add_child(_rows)
	var away := Button.new()
	away.name = "Close"
	away.text = Pad.hint("Close", &"ui_cancel")
	away.custom_minimum_size = Vector2(150, 40)
	away.size_flags_horizontal = Control.SIZE_SHRINK_END
	away.pressed.connect(close)
	column.add_child(away)
	Campaign.quests.changed.connect(_refresh)
	_refresh()
	var first = find_child("Do", true, false)
	(first if first != null else away).grab_focus.call_deferred()


func _refresh():
	for child in _rows.get_children():
		_rows.remove_child(child)
		child.queue_free()
	var notices: Array = Campaign.quests.work_on(board)
	# The pay waiting first, then what can be taken, what is taken, and what is done with.
	var order := ["ready", "open", "taken", "done"]
	notices.sort_custom(func(a, b): return order.find(a.state) < order.find(b.state))
	if notices.is_empty():
		var none := Label.new()
		none.text = "Nothing but old nails."
		none.add_theme_color_override("font_color", MUTED)
		_rows.add_child(none)
	var section := ""
	for notice in notices:
		if section != notice.state:
			section = notice.state
			FieldGuide.note(_rows, {"ready":"Pay to collect", "taken":"In progress", "open":"Offered", "done":"Finished"}[section], 18)
		_rows.add_child(_notice(notice.key, notice.state))


func _notice(key: String, state: String) -> Control:
	var quest: QuestDefinition = QuestBook.quest(key)
	var card := PanelContainer.new()
	card.name = key
	card.add_theme_stylebox_override("panel", Journal._box(Color("1c2531"), Color("2b3947") if state != "ready" else GOLD, 12))
	card.modulate.a = 0.55 if state == "done" else 1.0
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 16)
	card.add_child(row)
	var words := VBoxContainer.new()
	words.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(words)
	for line in [[quest.title, Color("dce8f5"), 20], [quest.text, Color("c2ceda"), 16]]:
		if line[0] == "":
			continue
		var label := Label.new()
		label.text = line[0]
		label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		label.add_theme_color_override("font_color", line[1])
		label.add_theme_font_size_override("font_size", line[2])
		words.add_child(label)
	for said in QuestPage.work_lines(key):
		var label := Label.new()
		label.text = said
		label.add_theme_color_override("font_color", GOLD if String(said).begins_with("Pays") else MUTED)
		words.add_child(label)
	if quest.is_timed():
		var when := Label.new()
		when.text = Campaign.quests.due_text(key) if Campaign.quests.is_under_way(key) else (
			"Within %s" % QuestLog.length_text(roundi(quest.days_given * Light.MINUTES_A_DAY)) if quest.due_day == 0 else Campaign.quests.due_text(key))
		when.add_theme_color_override("font_color", QuestPage.RED)
		words.add_child(when)
	var does := VBoxContainer.new()
	does.alignment = BoxContainer.ALIGNMENT_CENTER
	does.custom_minimum_size = Vector2(150, 0)
	row.add_child(does)
	if state in ["open", "ready"]:
		var button := Button.new()
		button.name = "Do"
		button.text = "Take it on" if state == "open" else "Take the %d gold" % Campaign.quests.pay_of(key)
		button.custom_minimum_size = Vector2(150, 40)
		button.pressed.connect(func(): Campaign.quests.ask("take_work" if state == "open" else "take_pay", key))
		does.add_child(button)
	if state != "open":
		var how := Label.new()
		how.text = STATES[state]
		how.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		how.add_theme_color_override("font_color", MUTED)
		does.add_child(how)
	return card


func _input(event: InputEvent):
	if event.is_action_pressed(&"ui_cancel") or (event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_RIGHT):
		get_viewport().set_input_as_handled()
		close()


func _exit_tree():
	MenuPause.release(self)
