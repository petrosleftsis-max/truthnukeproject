extends Node
## Autoload. The journal: every clue the party has learned (see
## ClueDefinition), opened with J or the Journal button under a picture.
##
## Pick two and press Connect to work something out from them - a deduction,
## if they make one. And a conversation can ask the player to show somebody a
## clue or an item, then go on according to what was shown:
##
##     do Journal.present("What do you show the captain?")
##     if Journal.presented == "skimming"
##         Captain: ...where did you get that?
##     elif Journal.presented == ""
##         Captain: Well?
##     else
##         Captain: And what is that supposed to prove?
##
## Journal is a Dialogue Manager state shortcut (project.godot), like Pictures.
## While it is open the game is held (MenuPause) - unless something else, the
## pause menu or the character sheet, is holding it already: then it does not
## open at all.
##
## It has three pages: quests (QuestPage, "Quests" below), clues and the enemy codex.

## Whatever was shown at the last present(): a clue's key, an item's key, or ""
## for nothing (backed out).
var presented := ""
## "clue" or "item" for what was shown, "" for nothing.
var presented_kind := ""

signal _done

## Over the pictures (25) and the dialogue balloon (30), which a conversation
## asking for something to show is still holding.
const LAYER := 40
const TOAST_LAYER := 45
## How far down the corner its notes may stand, in pixels, before they make room.
const TOASTS_DOWN_TO := 320.0
## The scenes J opens it in, besides anywhere a picture is up.
const OPENS_IN := ["res://scenes/exploration.tscn", "res://scenes/game.tscn"]

const INK := Color("dce8f5")
const MUTED := Color("8296a9")
const GOLD := Color(1.0, 0.84, 0.35)
const PANEL := Color("19212c")
const CARD := Color("1c2531")
const CARD_LIT := Color("24344a")
const CARD_EDGE := Color("2b3947")

enum Mode { BROWSE, PRESENT }

var _mode := Mode.BROWSE
var _prompt := ""
var _layer: CanvasLayer = null
var _list: VBoxContainer = null
var _detail_title: Label = null
var _detail_text: Label = null
var _detail_from: Label = null
## Under the title on an enemy's first codex page: the attribute they are built around boxed gold, their second purple
## (`_show_built_around`; the designer, 2026-12-04, as on their sheet).
var _codex_built: HBoxContainer = null
var _result: Label = null
var _connect: Button = null
var _present: Button = null
## What is picked, oldest first: [{"kind": "clue"/"item", "key": ...}].
var _picked: Array = []
var _toast_layer: CanvasLayer = null
var _heading: Label = null
var _hint: Label = null
## The enemy codex (Campaign "The enemy codex"): whether it is the page on show
## rather than the clues, whose page is open, and which of a boss's two.
var _codex := false
var _codex_key := ""
var _codex_page := 1
var _tab_button: Button = null
var _page_button: Button = null
## What is new on an enemy's page since it was last read, in gold over its words (the designer's hint 6 of 2026-12-05), and what
## had been read of the page open when it was opened (Campaign.codex_read_as), so the marks stay while it is open.
var _codex_new: Label = null
var _codex_read_before := {}
## The quests (QuestPage): whether they are the page on show, which quest, its page, the buttons that are only its own, and what is new
## in which since it was last looked at here.
var _quests := false
var _quest_key := ""
var _map: MapScreen
var _read: Button
var _place: Button
var _picture: Button
var _quest_box: VBoxContainer = null
var _quests_button: Button = null
var _follow: Button = null
var _let_go: Button = null
var _let_go_sure := false
var _quest_news := {}
## Which page it opens on: the quests, unless a clue has come since, or another page was left open.
var _opens_on_quests := true


func _ready():
	process_mode = Node.PROCESS_MODE_ALWAYS
	# One of the menus a pad's View opens - see Pad.
	add_to_group(&"pad_menu")
	if not Campaign.clue_learned.is_connected(_on_clue_learned):
		Campaign.clue_learned.connect(_on_clue_learned)
	_listen_for_quests()


func is_open() -> bool:
	return _layer != null


## Opens it to look through, and to connect clues in.
func open():
	if is_open():
		return
	_mode = Mode.BROWSE
	_prompt = ""
	_quests = _opens_on_quests and not QuestPage.sections().is_empty()
	_show()


## Asks the player to show something - a clue, or an item from the bag - and
## waits until they have, or backed out. What was shown is in `presented`.
func present(prompt: String = "") -> void:
	presented = ""
	presented_kind = ""
	if is_open():
		close()
	_mode = Mode.PRESENT
	_prompt = prompt
	_quests = false
	_show()
	await _done


## Whether the last thing shown was any of `keys`.
func presented_any(keys: Array) -> bool:
	return presented != "" and keys.has(presented)


func close():
	if _layer == null:
		return
	_layer.queue_free()
	_layer = null
	_picked.clear()
	_codex = false
	_codex_key = ""
	_codex_read_before = {}
	_quests = false
	MenuPause.release(self)
	if _mode == Mode.PRESENT:
		_mode = Mode.BROWSE
		_done.emit()


## --- What the buttons do, for anybody else to do too ---


## Picks `key` - a clue, or (when showing something) an item - as the button for
## it would.
func pick(key: String):
	var kind = "clue" if Campaign.knows_clue(key) else "item"
	for entry in _picked:
		if entry.key == key:
			_picked.erase(entry)
			_rebuild()
			return
	_picked.append({"kind": kind, "key": key})
	var keep = 1 if _mode == Mode.PRESENT else 2
	while _picked.size() > keep:
		_picked.pop_front()
	_rebuild()


## Connects the two clues picked. The deduction they make (new or not), or "".
func connect_picked() -> String:
	if _picked.size() != 2:
		return ""
	var a: String = _picked[0].key
	var b: String = _picked[1].key
	var deduced = ClueBook.deduced_from(a, b)
	var knew = deduced != "" and Campaign.knows_clue(deduced)
	Campaign.connect_clues(a, b)
	# The party's clues are the host's to keep.
	Net.do_on_host("connect", [a, b])
	_play("no_deduction" if deduced == "" else ("look" if knew else ""))
	if deduced == "":
		_say("These two don't connect.")
	elif knew:
		_say("Already worked out: %s." % _title_of(deduced))
	else:
		_say("Worked out: %s." % _title_of(deduced))
	_picked.clear()
	if deduced != "":
		_picked.append({"kind": "clue", "key": deduced})
	_rebuild()
	return deduced


## Shows the one thing picked, when asked to show something.
func present_picked():
	if _mode != Mode.PRESENT or _picked.size() != 1:
		return
	presented = _picked[0].key
	presented_kind = _picked[0].kind
	_play("present")
	close()


## Picks `key` and shows it, all at once.
func choose(key: String):
	if not (_picked.size() == 1 and _picked[0].key == key):
		_picked.clear()
		pick(key)
	present_picked()


## Backs out: shows nothing.
func cancel():
	presented = ""
	presented_kind = ""
	close()


## The keys listed right now, clues first.
func listed() -> Array:
	var keys: Array = Campaign.known_clues().duplicate()
	if _mode == Mode.PRESENT:
		keys.append_array(_bag_items())
	return keys


## The line under the lists - what Connect said.
func result_text() -> String:
	return _result.text if _result != null else ""


## --- Building it ---


## Whether a menu other than this one holds the game - the pictures aside,
## which over a network hold it too and open this from their bar.
func _another_menu_up() -> bool:
	var pictures = get_node_or_null("/root/Pictures")
	return MenuPause.holders().any(func(holder): return holder != self and holder != pictures)


func _show():
	if _another_menu_up():
		# The pause menu, or the character sheet: not the moment. Asked from a
		# conversation, it still has to answer, so it shows nothing.
		if _mode == Mode.PRESENT:
			_mode = Mode.BROWSE
			_done.emit.call_deferred()
		return
	MenuPause.hold(self)
	_picked.clear()
	_build()
	_rebuild()
	_play("journal")


func _build():
	_layer = CanvasLayer.new()
	_layer.name = "Journal"
	_layer.layer = LAYER
	add_child(_layer)
	var dim := ColorRect.new()
	dim.color = Color(0.0, 0.0, 0.0, 0.6)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	_layer.add_child(dim)
	var centre := CenterContainer.new()
	centre.set_anchors_preset(Control.PRESET_FULL_RECT)
	centre.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_layer.add_child(centre)
	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(1000, 580)
	panel.add_theme_stylebox_override("panel", _box(PANEL, CARD_EDGE, 18))
	centre.add_child(panel)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 10)
	panel.add_child(column)
	var heading := Label.new()
	_heading = heading
	heading.theme_type_variation = GameFonts.HEADER
	heading.add_theme_font_size_override("font_size", 30)
	heading.text = "Show something" if _mode == Mode.PRESENT else "Journal"
	column.add_child(heading)
	var hint := Label.new()
	_hint = hint
	hint.add_theme_color_override("font_color", GOLD if _mode == Mode.PRESENT else MUTED)
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hint.text = _prompt if _mode == Mode.PRESENT and _prompt != "" else \
		("Pick a clue, or something from the bag, and show it." if _mode == Mode.PRESENT \
		else "Pick two clues and Connect them to work something out.")
	column.add_child(hint)
	var middle := HBoxContainer.new()
	middle.size_flags_vertical = Control.SIZE_EXPAND_FILL
	middle.add_theme_constant_override("separation", 16)
	column.add_child(middle)
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(380, 0)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	middle.add_child(scroll)
	_list = VBoxContainer.new()
	_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_list.add_theme_constant_override("separation", 4)
	scroll.add_child(_list)
	var detail_panel := PanelContainer.new()
	detail_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	detail_panel.add_theme_stylebox_override("panel", _box(CARD, CARD_EDGE, 14))
	middle.add_child(detail_panel)
	var detail := VBoxContainer.new()
	detail.add_theme_constant_override("separation", 8)
	var detail_scroll := ScrollContainer.new()
	detail_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	detail_panel.add_child(detail_scroll)
	detail.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	# A little room between what is written to the right edge (a margin note, a name at the foot) and the scroll bar.
	var room := MarginContainer.new()
	room.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	room.add_theme_constant_override("margin_right", 10)
	detail_scroll.add_child(room)
	room.add_child(detail)
	_detail_title = Label.new()
	_detail_title.theme_type_variation = GameFonts.HEADER
	_detail_title.add_theme_font_size_override("font_size", 24)
	_detail_title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	detail.add_child(_detail_title)
	_codex_built = HBoxContainer.new()
	_codex_built.name = "BuiltAround"
	_codex_built.add_theme_constant_override("separation", 8)
	_codex_built.visible = false
	detail.add_child(_codex_built)
	_codex_new = Label.new()
	_codex_new.name = "NewOnPage"
	_codex_new.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_codex_new.add_theme_color_override("font_color", GOLD)
	_codex_new.visible = false
	detail.add_child(_codex_new)
	_detail_text = Label.new()
	_detail_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_detail_text.add_theme_color_override("font_color", INK)
	detail.add_child(_detail_text)
	_detail_from = Label.new()
	_detail_from.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_detail_from.add_theme_color_override("font_color", MUTED)
	detail.add_child(_detail_from)
	_read = _button("Plain text", func(): FieldGuide.instance.show_page(_read, _detail_title.text, quest_text()))
	_read.hide()
	detail.add_child(_read)
	_place = _button("View tracked objective", func(): _map.open(true))
	_place.hide()
	detail.add_child(_place)
	_picture = _button("Revisit picture", func(): Pictures.review(_picked.back().key))
	_picture.hide()
	detail.add_child(_picture)
	_quest_box = VBoxContainer.new()
	_quest_box.name = "Quest"
	_quest_box.add_theme_constant_override("separation", 8)
	_quest_box.visible = false
	detail.add_child(_quest_box)
	_result = Label.new()
	_result.add_theme_color_override("font_color", GOLD)
	_result.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	column.add_child(_result)
	var buttons := HBoxContainer.new()
	buttons.alignment = BoxContainer.ALIGNMENT_END
	buttons.add_theme_constant_override("separation", 10)
	column.add_child(buttons)
	if _mode == Mode.PRESENT:
		_present = _button("Show it", present_picked)
		buttons.add_child(_present)
		buttons.add_child(_button(Pad.hint("Show nothing", &"ui_cancel"), cancel))
		_connect = null
	else:
		_quests_button = _button("Quests", toggle_quests)
		buttons.add_child(_quests_button)
		_tab_button = _button("Enemy Codex", toggle_codex)
		buttons.add_child(_tab_button)
		_follow = _button("Follow", _press_follow)
		buttons.add_child(_follow)
		_let_go = _button("Let it go", _press_let_go)
		buttons.add_child(_let_go)
		_page_button = _button("Next page", turn_page)
		_page_button.visible = false
		buttons.add_child(_page_button)
		_connect = _button("Connect", func(): connect_picked())
		buttons.add_child(_connect)
		buttons.add_child(_button(Pad.hint("Close", [&"journal", &"menus"]), close))
		_present = null


func _rebuild():
	if _list == null or not is_instance_valid(_list):
		return
	_refresh_codex_dot()
	if _codex_new != null and not _codex:
		_codex_new.visible = false
	for child in _list.get_children():
		_list.remove_child(child)
		child.queue_free()
	_dress_for_the_page()
	if _quests:
		_rebuild_quests()
		return
	if _codex:
		_rebuild_codex()
		return
	if _page_button != null:
		_page_button.visible = false
	var clues: Array = Campaign.known_clues()
	if clues.is_empty() and (_mode == Mode.BROWSE or _bag_items().is_empty()):
		var none := Label.new()
		none.text = "Nothing written down yet."
		none.add_theme_color_override("font_color", MUTED)
		_list.add_child(none)
	var lost := 0
	for key in clues:
		var clue: ClueDefinition = ClueBook.clue(key)
		# Lost to Lethe until found again (Campaign.lose_clue).
		if Campaign.lost_clues.has(key):
			lost += 1
			continue
		if clue != null:
			_list.add_child(_entry(key, clue.title if clue.title != "" else key, clue.icon, clue.is_deduction()))
	if lost > 0:
		var gone := Label.new()
		gone.text = "Something you knew is gone." if lost == 1 else "%d things you knew are gone." % lost
		gone.add_theme_color_override("font_color", MUTED)
		_list.add_child(gone)
	if _mode == Mode.PRESENT:
		var items = _bag_items()
		if not items.is_empty():
			var heading := Label.new()
			heading.text = "In the bag"
			heading.add_theme_color_override("font_color", MUTED)
			_list.add_child(heading)
			for key in items:
				var item: ItemDefinition = ItemDatabase.item(key)
				_list.add_child(_entry(key, item.name, item.icon, false))
	_show_detail()
	if _connect != null:
		_connect.disabled = _picked.size() != 2
	if _present != null:
		_present.disabled = _picked.size() != 1


func _entry(key: String, label: String, icon: Texture2D, deduced: bool) -> Button:
	var button := Button.new()
	button.name = key
	button.toggle_mode = true
	button.focus_mode = Control.FOCUS_NONE
	button.alignment = HORIZONTAL_ALIGNMENT_LEFT
	button.text = label
	button.icon = icon
	button.expand_icon = false
	button.add_theme_constant_override("icon_max_width", 28)
	button.button_pressed = _is_picked(key)
	if deduced:
		button.add_theme_color_override("font_color", GOLD)
		button.add_theme_color_override("font_pressed_color", GOLD)
		button.tooltip_text = "Worked out"
	button.pressed.connect(pick.bind(key))
	return button


## The newest thing picked, written out on the right.
func _show_detail():
	_picture.hide()
	_show_built_around(null)
	if _picked.is_empty():
		_detail_title.text = ""
		_detail_text.text = "Pick something to read it."
		_detail_from.text = ""
		return
	var entry: Dictionary = _picked.back()
	if entry.kind == "clue":
		var clue: ClueDefinition = ClueBook.clue(entry.key)
		_picture.visible = Campaign.flags.has("picture_clue:" + entry.key)
		_detail_title.text = clue.title if clue != null else entry.key
		_detail_text.text = ClueBook.shown_text(clue.text) if clue != null else ""
		_detail_from.text = ""
		if clue != null and clue.is_deduction():
			_detail_from.text = "Worked out from: %s and %s" % [_title_of(clue.from_clues[0]), _title_of(clue.from_clues[1])]
	else:
		var item: ItemDefinition = ItemDatabase.item(entry.key)
		_detail_title.text = item.name if item != null else entry.key
		_detail_text.text = item.description if item != null else ""
		_detail_from.text = ""


func _is_picked(key: String) -> bool:
	for entry in _picked:
		if entry.key == key:
			return true
	return false


## One of each kind of item the party carries.
func _bag_items() -> Array:
	var found: Array = []
	for member in Campaign.living_party():
		for key in Campaign.inventory_of(member):
			if key != "" and not found.has(key) and ItemDatabase.item(key) != null:
				found.append(key)
	return found


func _title_of(key: String) -> String:
	var clue: ClueDefinition = ClueBook.clue(key)
	return clue.title if clue != null and clue.title != "" else key


func _say(text: String):
	if _result != null:
		_result.text = text


func _button(text: String, pressed: Callable) -> Button:
	var button := Button.new()
	button.text = text
	button.focus_mode = Control.FOCUS_NONE
	button.custom_minimum_size = Vector2(150, 40)
	button.pressed.connect(pressed)
	return button


func _box(fill: Color, edge: Color, margin: int) -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = fill
	box.border_color = edge
	box.set_border_width_all(2)
	box.set_corner_radius_all(8)
	box.set_content_margin_all(margin)
	return box


func _play(event: String):
	if event == "":
		return
	var viewer = get_node_or_null("/root/Pictures")
	if viewer != null:
		viewer.play(event)


## --- New clues ---


func _on_clue_learned(key: String, deduced: bool):
	_opens_on_quests = false
	_play("deduction" if deduced else "clue")
	toast(("Worked out: %s" if deduced else "New clue: %s") % _title_of(key))
	if is_open():
		_rebuild()


## A note in the top corner for a moment - "New clue: ...". Slides in and fades
## out on its own; nothing waits on it. In the corner rather than the middle,
## where a picture's title is.
func toast(text: String):
	if _toast_layer == null or not is_instance_valid(_toast_layer):
		_toast_layer = CanvasLayer.new()
		_toast_layer.name = "JournalToast"
		_toast_layer.layer = TOAST_LAYER
		add_child(_toast_layer)
	# Under whatever is there already: a clue that moves a quest on says two things at once.
	var below := 18.0
	for old in _toast_layer.get_children():
		if old.is_queued_for_deletion():
			continue
		below = maxf(below, old.get_meta(&"rests", 18.0) + old.size.y + 8.0)
	if below > TOASTS_DOWN_TO:
		for old in _toast_layer.get_children():
			old.queue_free()
		below = 18.0
	var note := PanelContainer.new()
	note.name = "Toast"
	note.mouse_filter = Control.MOUSE_FILTER_IGNORE
	note.add_theme_stylebox_override("panel", _box(PANEL, GOLD, 12))
	var label := Label.new()
	label.text = "%s   (%s)" % [text, Pad.key([&"journal", &"menus"])]
	label.add_theme_color_override("font_color", GOLD)
	label.add_theme_font_size_override("font_size", 22)
	note.add_child(label)
	_toast_layer.add_child(note)
	note.reset_size()
	var screen := note.get_viewport_rect().size
	var resting := Vector2(screen.x - note.size.x - 24.0, below)
	note.set_meta(&"rests", below)
	note.position = resting
	if not PictureFeedback.current().animate:
		var gone := note.create_tween()
		gone.tween_interval(2.6)
		gone.tween_callback(note.queue_free)
		return
	note.position = resting + Vector2(note.size.x + 40.0, 0)
	note.modulate.a = 0.0
	var slide := note.create_tween()
	slide.set_parallel()
	slide.tween_property(note, "position", resting, 0.25).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK)
	slide.tween_property(note, "modulate:a", 1.0, 0.2)
	slide.chain().tween_interval(2.2)
	slide.chain().tween_property(note, "modulate:a", 0.0, 0.4)
	slide.chain().tween_callback(note.queue_free)


## The note showing, or "" - for tests.
func toast_text() -> String:
	if _toast_layer == null or not is_instance_valid(_toast_layer):
		return ""
	var newest := ""
	for note in _toast_layer.get_children():
		if not note.is_queued_for_deletion():
			newest = note.get_child(0).text
	return newest


## Every note showing, the oldest first - for tests.
func toasts() -> Array:
	if _toast_layer == null or not is_instance_valid(_toast_layer):
		return []
	return _toast_layer.get_children().filter(func(note): return not note.is_queued_for_deletion()).map(func(note): return note.get_child(0).text)


## --- Keys ---


func _input(event):
	if Pictures.reviewing() or FieldGuide.up() or (is_instance_valid(_map) and _map.is_open()):
		return
	if not is_open():
		return
	if event.is_action_pressed("ui_cancel") \
			or (event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_RIGHT):
		get_viewport().set_input_as_handled()
		if _mode == Mode.PRESENT:
			cancel()
		else:
			close()
		return
	if event.is_action_pressed(&"journal") and _mode == Mode.BROWSE:
		get_viewport().set_input_as_handled()
		close()


func _unhandled_input(event):
	if is_open() or not event.is_action_pressed(&"journal"):
		return
	if not _can_open_here() or _another_menu_up():
		return
	get_viewport().set_input_as_handled()
	open()


## --- For a pad's View (see Pad) ---


func pad_menu_order() -> int:
	return 1


func pad_menu_available() -> bool:
	return _can_open_here() and not _another_menu_up()


func pad_menu_is_open() -> bool:
	return is_open() and _mode == Mode.BROWSE


func pad_menu_open():
	open()


func pad_menu_close():
	close()


func _can_open_here() -> bool:
	var viewer = get_node_or_null("/root/Pictures")
	if viewer != null and viewer.is_open():
		return true
	var scene = get_tree().current_scene
	return scene != null and OPENS_IN.has(scene.scene_file_path)


## --- Quests ---
##
## The page of what the party has in hand (QuestPage builds it, QuestLog says how it stands), a quest at a time. Its clues are pinned on
## its page and connected there as on their own. One quest is followed, the one the map shows; letting one go asks to be sure. A line
## slides in at the corner as one begins, moves on, ends or runs out of time, and the journal opened after it opens on that quest.


## What the pages have of their own: the heading, the line under it, and the buttons.
func _dress_for_the_page():
	if _mode == Mode.PRESENT:
		return
	if _heading != null:
		_heading.text = "Quests" if _quests else ("Enemy Codex" if _codex else "Journal")
	if _hint != null:
		_hint.text = "What the party has in hand, and what came of it." if _quests else (
			"A page for every enemy - written when Enfina or Prometheus study one. A boss has a second page, once it has shown more of itself." \
			if _codex else "Pick two clues and Connect them to work something out.")
	if _tab_button != null:
		_tab_button.text = "Clues" if _codex else "Enemy Codex"
	if _quests_button != null:
		_quests_button.text = "Clues" if _quests else ("Quests" if _quest_news.is_empty() else "Quests  " + UNREAD_MARK)
	if _connect != null:
		_connect.visible = not _codex and (not _quests or QuestPage.clues_known(QuestBook.quest(_quest_key)).size() >= 2)
	if _follow != null:
		_follow.visible = false
		_let_go.visible = false
	for label in [_detail_text, _detail_from]:
		label.visible = not _quests
	_quest_box.visible = _quests
	_read.visible = _quests
	_place.hide()
	_picture.hide()


## Between the quests and the clues.
func toggle_quests():
	_quests = not _quests
	_opens_on_quests = _quests
	_codex = false
	_codex_key = ""
	_codex_read_before = {}
	_picked.clear()
	_say("")
	_rebuild()


## Opens `key`'s page.
func show_quest(key: String):
	if not Campaign.quests.is_begun(key):
		return
	_quests = true
	_codex = false
	_quest_key = key
	_let_go_sure = false
	_picked.clear()
	_say("")
	_rebuild()


func _rebuild_quests():
	if _page_button != null:
		_page_button.visible = false
	_show_built_around(null)
	var quests: QuestLog = Campaign.quests
	var listed := []
	for section in QuestPage.sections():
		for entry in section.keys:
			listed.append(entry[0])
	if not listed.has(_quest_key):
		_quest_key = quests.followed() if listed.has(quests.followed()) else (listed[0] if not listed.is_empty() else "")
	_quest_news.erase(_quest_key)
	_dress_for_the_page()
	QuestPage.fill_list(_list, _quest_key, _quest_news, show_quest)
	for child in _quest_box.get_children():
		_quest_box.remove_child(child)
		child.queue_free()
	var quest := QuestBook.quest(_quest_key)
	_detail_title.text = quest.shown_title(_quest_key) if quest != null else ""
	if quest == null:
		return
	QuestPage.fill(_quest_box, _quest_key, _picked.map(func(entry): return entry.key), pick)
	if _connect != null:
		_connect.disabled = _picked.size() != 2
	_follow.visible = quests.is_under_way(_quest_key) and quest.kind != QuestDefinition.Kind.RUMOUR
	var scene := get_tree().current_scene as ExplorationScene
	_map = scene.memory.screen if scene and scene.memory else null
	_place.visible = _map != null and quests.followed() == _quest_key and not scene.memory.quest_marks().is_empty()
	_follow.text = "Stop following" if quests.followed() == _quest_key else "Follow"
	_let_go.visible = quests.is_under_way(_quest_key) and quest.can_be_let_go
	_let_go.text = "Sure? Let it go" if _let_go_sure else "Let it go"


func _press_follow():
	Campaign.quests.follow("" if Campaign.quests.followed() == _quest_key else _quest_key)


## Asked twice: there is no taking it back.
func _press_let_go():
	if not _let_go_sure:
		_let_go_sure = true
		_rebuild()
		return
	_let_go_sure = false
	Campaign.quests.ask("let_go", _quest_key)


func _listen_for_quests():
	var quests: QuestLog = Campaign.quests
	if quests.begun.is_connected(_on_quest_begun):
		return
	quests.begun.connect(_on_quest_begun)
	quests.moved.connect(func(key, _step): _quest_note(key, "Further on: %s", &"quest_moved"))
	quests.over.connect(_on_quest_over)
	quests.warned.connect(func(key, left): _quest_note(key, "%s left: %%s" % QuestLog.length_text(left), &"quest_warned"))
	quests.added.connect(func(key, who, kept_back):
		_quest_note(key, ("%s owns up to something: %%s" if kept_back else "%s wrote in the margin: %%s") % Campaign.display_name_of(who), &"quest_moved"))
	quests.changed.connect(func():
		if is_open() and _quests:
			_rebuild())


const BEGUN_WORDS := ["New quest: %s", "New quest: %s", "New quest: %s", "Work taken on: %s", "Your word given: %s", "A rumour: %s"]


func _on_quest_begun(key: String):
	_quest_note(key, BEGUN_WORDS[QuestBook.quest(key).kind], &"quest_begun")


func _on_quest_over(key: String):
	var quests: QuestLog = Campaign.quests
	if quests.is_over(key, QuestLog.BECAME):
		return
	var lost := quests.came_to_nothing(key)
	var word := quests.word_of(key)
	var said := "Come to nothing: %s" if lost else "Settled: %s"
	if word != QuestEnding.Word.NONE:
		said = "Your word %s: %%s" % QuestLog.WORDS[word]
	_quest_note(key, said, &"quest_lost" if lost else &"quest_settled")


func _quest_note(key: String, said: String, sound: StringName):
	MapFeel.sound(sound, -6.0)
	var quest := QuestBook.quest(key)
	toast(said % quest.shown_title(key))
	if quest.is_timed() and Campaign.quests.is_under_way(key) and sound == &"quest_begun":
		toast(Campaign.quests.due_text(key))
	if not (is_open() and _quests and _quest_key == key):
		_quest_news[key] = true
	if not is_open():
		_opens_on_quests = true
		_quest_key = key


## What the quest's page says, for a test (QuestPage.text_of), and whether the quests are the page on show.
func quest_text() -> String:
	return QuestPage.text_of(_quest_box) if _quest_box != null and is_instance_valid(_quest_box) else ""


func quests_showing() -> bool:
	return is_open() and _quests


## --- The enemy codex ---
##
## The Enemy Codex button swaps the clues for a page per enemy - written when
## Enfina or Prometheus study them, a second for a boss (Campaign "The enemy
## codex"; what each says is CodexPage's).


## Swaps between the clues and the codex.
func toggle_codex():
	_codex = not _codex
	_quests = false
	_opens_on_quests = false
	_picked.clear()
	_codex_key = ""
	_codex_read_before = {}
	_codex_page = 1
	_say("")
	_rebuild()


## Opens `key`'s page, if it is written.
func show_codex(key: String):
	if Campaign.codex_pages(key) <= 0:
		return
	_codex_key = key
	_codex_page = 1
	_codex_read_before = Campaign.codex_read_as(key)
	_rebuild()


## A boss's other page.
func turn_page():
	if _codex_key == "" or Campaign.codex_pages(_codex_key) < 2:
		return
	_codex_page = 2 if _codex_page == 1 else 1
	_show_codex()


func _rebuild_codex():
	var written := 0
	for key in Campaign.codex_enemies():
		var definition: CombatantDefinition = CombatantDatabase.combatants.get(key)
		if definition == null:
			continue
		var pages := Campaign.codex_pages(key)
		var button := Button.new()
		button.name = key
		button.toggle_mode = true
		button.focus_mode = Control.FOCUS_NONE
		button.alignment = HORIZONTAL_ALIGNMENT_LEFT
		button.expand_icon = false
		button.add_theme_constant_override("icon_max_width", 28)
		if pages > 0:
			written += 1
			button.text = definition.name
			var all: int = CodexPage.pages_of(definition)
			if all > 1:
				button.text += "   (%d of %d pages)" % [pages, all]
			button.icon = definition.portrait()
			button.button_pressed = key == _codex_key
			button.pressed.connect(show_codex.bind(key))
			button.set_meta("written", button.text)
			_mark_unread(button, key)
		else:
			button.text = "Not yet studied"
			button.disabled = true
		_list.add_child(button)
	_say("%d of %d written up." % [written, Campaign.codex_enemies().size()])
	_show_codex()


func _show_codex():
	_show_built_around(null)
	if _codex_key == "":
		_detail_title.text = ""
		if _codex_new != null:
			_codex_new.visible = false
		_detail_text.text = "Pick an enemy to read their page."
		_detail_from.text = ""
		if _page_button != null:
			_page_button.visible = false
		return
	var definition: CombatantDefinition = CombatantDatabase.combatants.get(_codex_key)
	var pages := Campaign.codex_pages(_codex_key)
	var all: int = CodexPage.pages_of(definition)
	_detail_title.text = definition.name
	_show_built_around(definition if _codex_page != 2 else null)
	_detail_text.text = CodexPage.second_page(definition, Campaign.codex_phases_seen(_codex_key)) if _codex_page == 2 else CodexPage.first_page(definition)
	_detail_from.text = "Page %d of %d" % [_codex_page, all] if all > 1 else ""
	if all > pages:
		_detail_from.text += " - the next is written once they have shown more of themselves"
	_show_what_is_new(definition)
	# Read now, as it is written; its dot in the list goes.
	Campaign.read_codex(_codex_key, _codex_page)
	var listed = _list.get_node_or_null(NodePath(_codex_key)) if _list != null else null
	if listed is Button:
		_mark_unread(listed, _codex_key)
	if _page_button != null:
		_page_button.visible = pages >= 2
		_page_button.text = "First page" if _codex_page == 2 else "Next page"
		# The other page has something unread on it.
		if Campaign.codex_unread(_codex_key):
			_page_button.text += "  " + UNREAD_MARK


## --- What is new in the codex ---
##
## The designer's hint 6 of 2026-12-05. While anything written is unread (Campaign.codex_unread) the Enemy Codex button has a gold
## dot (`_refresh_codex_dot`, a child "Unread"), each such enemy in its list a mark and gold words (`_mark_unread`), and a page
## that has changed since it was read says what is new over its words (`_show_what_is_new`, `codex_new_text`). Opening a page reads it.

const UNREAD_MARK := "•"
const CODEX_DOT := 10


## The dot on the Enemy Codex button: there while anything in the codex is unread, and the clues are on show.
func _refresh_codex_dot():
	if _tab_button == null or not is_instance_valid(_tab_button):
		return
	var dot = _tab_button.get_node_or_null("Unread")
	if dot == null:
		dot = Panel.new()
		dot.name = "Unread"
		var look := StyleBoxFlat.new()
		look.bg_color = GOLD
		look.set_corner_radius_all(CODEX_DOT)
		look.border_color = Color(0, 0, 0, 0.6)
		look.set_border_width_all(1)
		dot.add_theme_stylebox_override("panel", look)
		dot.mouse_filter = Control.MOUSE_FILTER_IGNORE
		dot.anchor_left = 1.0
		dot.anchor_right = 1.0
		dot.offset_left = -CODEX_DOT - 6
		dot.offset_right = -6
		dot.offset_top = 6
		dot.offset_bottom = 6 + CODEX_DOT
		_tab_button.add_child(dot)
	dot.visible = not _codex and Campaign.codex_any_unread()


## Whether the dot on the Enemy Codex button is showing, for a test.
func codex_dot_showing() -> bool:
	var dot = _tab_button.get_node_or_null("Unread") if _tab_button != null and is_instance_valid(_tab_button) else null
	return dot != null and dot.visible


## `button`, `key`'s in the list, marked while anything of theirs is unread.
func _mark_unread(button: Button, key: String):
	var unread := Campaign.codex_unread(key)
	button.text = (UNREAD_MARK + "  " if unread else "") + String(button.get_meta("written", button.text))
	button.set_meta("unread", unread)
	if unread:
		button.add_theme_color_override("font_color", GOLD)
	else:
		button.remove_theme_color_override("font_color")


## Over the page's words, what is new on it since it was last read: all of it, or the phases its second page tells of since.
func _show_what_is_new(definition: CombatantDefinition):
	if _codex_new == null:
		return
	var said := ""
	var read: Dictionary = _codex_read_before if not _codex_read_before.is_empty() else Campaign.codex_read_as(_codex_key)
	if int(read.get("pages", 0)) < _codex_page:
		said = "New - written since you last read the codex."
	elif _codex_page == 2:
		var before := CodexPage.second_page(definition, int(read.get("phases", 0))).split("\n")
		var now := CodexPage.second_page(definition, Campaign.codex_phases_seen(_codex_key)).split("\n")
		var lines := []
		for line in now:
			if line != "" and not before.has(line):
				lines.append(line)
		if not lines.is_empty():
			said = "New since you last read it:\n" + "\n".join(lines)
	_codex_new.text = said
	_codex_new.visible = said != ""


## What the open page says is new on it ("" for nothing), for a test.
func codex_new_text() -> String:
	return _codex_new.text if _codex_new != null and _codex_new.visible else ""


## Fills the row under the title with the two attributes `definition` is built around, boxed as their sheet boxes them
## (CharacterSheet.attribute_style): "Built around", the main one gold, "then", the second purple. Null hides it.
func _show_built_around(definition: CombatantDefinition):
	if _codex_built == null:
		return
	for child in _codex_built.get_children():
		_codex_built.remove_child(child)
		child.queue_free()
	_codex_built.visible = definition != null
	if definition == null:
		return
	_codex_built.add_child(_built_word("Built around"))
	_codex_built.add_child(_built_box(definition.main_stat, CharacterSheet.MAIN_STAT_COLOUR,
		"The attribute they are built around: %d at level 1, climbing to %d at %d." % [Stats.BASE_STAT, Stats.main_stat_at(Stats.MAX_LEVEL), Stats.MAX_LEVEL]))
	_codex_built.add_child(_built_word("then"))
	_codex_built.add_child(_built_box(definition.secondary_stat, CharacterSheet.SECONDARY_STAT_COLOUR,
		"Their second attribute: half their main one, never under %d." % Stats.BASE_STAT))


func _built_word(text: String) -> Label:
	var said := Label.new()
	said.text = text
	said.add_theme_color_override("font_color", MUTED)
	said.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	return said


func _built_box(stat: int, lit: Color, reading: String) -> PanelContainer:
	var box := PanelContainer.new()
	box.name = Stats.stat_name(stat)
	box.add_theme_stylebox_override("panel", CharacterSheet.attribute_style(lit))
	box.set_meta("lit", lit)
	box.mouse_filter = Control.MOUSE_FILTER_STOP
	box.tooltip_text = TooltipText.wrap(reading)
	var called := Label.new()
	called.text = Stats.stat_name(stat)
	called.add_theme_color_override("font_color", lit)
	called.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(called)
	return box


## For a test: whether the codex is the page on show, and what the page says.
func codex_showing() -> bool:
	return is_open() and _codex


func codex_text() -> String:
	return _detail_text.text if _detail_text != null else ""
