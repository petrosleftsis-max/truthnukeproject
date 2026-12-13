extends CanvasLayer
class_name ChapterAccount
## What came of it all (docs/proposals_2026-12-10_quests.md, Q7): a page at a chapter's end - `do Campaign.show_account()`, before
## `begin_chapter` - with how each quest In The Account ended, what became of each word given, what is still open, and what nobody ever
## found out. Holds the game while open; awaited by the conversation that shows it.

signal closed

const LAYER := 46
const MUTED := Color("8296a9")
const INK := Color("dce8f5")


static func show_over(tree: SceneTree, which: int):
	var page := ChapterAccount.new()
	page.name = "ChapterAccount"
	page.layer = LAYER
	page.process_mode = Node.PROCESS_MODE_ALWAYS
	page._build(which)
	tree.root.add_child(page)
	MenuPause.hold(page)
	await page.closed


func close():
	MenuPause.release(self)
	closed.emit()
	queue_free()


func _build(which: int):
	var dim := ColorRect.new()
	dim.color = Color(0.02, 0.03, 0.05, 0.92)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(dim)
	var centre := CenterContainer.new()
	centre.set_anchors_preset(Control.PRESET_FULL_RECT)
	centre.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(centre)
	var column := VBoxContainer.new()
	column.custom_minimum_size = Vector2(760, 0)
	column.add_theme_constant_override("separation", 12)
	centre.add_child(column)
	var heading := Label.new()
	heading.text = "Chapter %s" % Campaign.CHAPTER_NAMES[clampi(which, 1, Campaign.CHAPTER_NAMES.size()) - 1]
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	heading.theme_type_variation = GameFonts.HEADER
	heading.add_theme_font_size_override("font_size", 40)
	column.add_child(heading)
	var under := Label.new()
	under.text = "What came of it"
	under.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	under.add_theme_color_override("font_color", MUTED)
	column.add_child(under)
	var scroll := ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.custom_minimum_size = Vector2(760, 440)
	column.add_child(scroll)
	var lines := VBoxContainer.new()
	lines.name = "Lines"
	lines.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lines.add_theme_constant_override("separation", 10)
	scroll.add_child(lines)
	var account: Dictionary = Campaign.quests.account_of(which)
	for entry in account.settled:
		_record(lines, entry[0])
		_say(lines, entry[1], INK)
	if not account.words.is_empty():
		_say(lines, "Your word", MUTED)
		for entry in account.words:
			_record(lines, entry[0])
			_say(lines, "%s - %s" % entry, QuestPage.GREEN if entry[1] == "kept" else QuestPage.RED)
	if not account.open.is_empty():
		_say(lines, "Still open", MUTED)
		for title in account.open:
			_record(lines, title)
	if not account.never.is_empty():
		_say(lines, "What nobody ever found out", MUTED)
		for said in account.never:
			_say(lines, said, QuestPage.VIOLET)
	if lines.get_child_count() == 0:
		_say(lines, "Nothing anybody wrote down.", MUTED)
	var on := Button.new()
	on.name = "Close"
	on.text = "Go on"
	on.custom_minimum_size = Vector2(180, 44)
	on.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	on.pressed.connect(close)
	column.add_child(on)
	on.grab_focus.call_deferred()


func _record(lines: VBoxContainer, title: String):
	for key in Campaign.quests.all_begun():
		if QuestBook.quest(key).shown_title(key) == title:
			var link := Button.new()
			link.text = title
			link.alignment = HORIZONTAL_ALIGNMENT_LEFT
			link.pressed.connect(func():
				var box := VBoxContainer.new()
				QuestPage.fill(box, key, [], func(_clue): pass)
				FieldGuide.instance.show_page(link, title, QuestPage.text_of(box))
				box.free())
			lines.add_child(link)
			return
	_say(lines, title, QuestPage.GOLD)


func _say(lines: VBoxContainer, text: String, colour: Color):
	var label := Label.new()
	label.text = text
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_color_override("font_color", colour)
	lines.add_child(label)


func _input(event: InputEvent):
	if event.is_action_pressed(&"ui_cancel"):
		get_viewport().set_input_as_handled()
		close()


func _exit_tree():
	MenuPause.release(self)
