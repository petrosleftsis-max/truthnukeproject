extends RefCounted
class_name QuestPage
## The Journal's Quests page (docs/proposals_2026-12-10_quests.md, Q2, Q4 and Q5), built from QuestLog: the list on the left - under way,
## the one followed first and what is part of a quest under it; rumours; settled; come to nothing - and one quest's page on the right. A
## page is a diary: what was known as it began, what was done or found out, dated by the calendar whenever the day changes, what is still
## to do, and how it ended. What turned out not to be so is struck through, with the truth under it. One of the four may have written it
## (the designer's Q6): then it is in their ink and hand, with their name at its foot, the others' notes in the margin, and, once they own
## up to it, what they left out.

const INK := Color("dce8f5")
const MUTED := Color("8296a9")
const GOLD := Color(1.0, 0.84, 0.35)
const RED := Color("e8767a")
const GREEN := Color("8fd6a0")
const VIOLET := Color("c9a2ff")
const FOUND := Color("f0d9a8")
## How wide the margin is, where there is something in it. PROPOSAL.
const MARGIN_WIDTH := 170.0


## --- The list ---


## What stands in the list: [{"heading", "keys": [[key, depth]]}], headings with nothing under them left out.
static func sections() -> Array:
	var quests: QuestLog = Campaign.quests
	var under := []
	var rumours := []
	var settled := []
	var lost := []
	for key in quests.all_begun():
		var quest: QuestDefinition = QuestBook.quest(key)
		if quests.is_over(key):
			# A rumour that became a quest is told of on that quest's page.
			if quests.is_over(key, QuestLog.BECAME):
				continue
			(lost if quests.came_to_nothing(key) else settled).append([key, 0])
		elif quest.kind == QuestDefinition.Kind.RUMOUR:
			rumours.append([key, 0])
		else:
			under.append(key)
	var found := []
	for section in [["Under way", _with_parts(under, quests.followed())], ["Rumours", rumours], ["Settled", settled], ["Come to nothing", lost]]:
		if not section[1].is_empty():
			found.append({"heading": section[0], "keys": section[1]})
	return found


## Those under way, the one followed first, and each with what is part of it under it.
static func _with_parts(keys: Array, followed: String) -> Array:
	var ordered := keys.duplicate()
	if ordered.has(followed) and not ordered.has(QuestBook.quest(followed).part_of):
		ordered.erase(followed)
		ordered.push_front(followed)
	var found := []
	for key in ordered:
		if ordered.has(QuestBook.quest(key).part_of):
			continue
		found.append([key, 0])
		for other in ordered:
			if QuestBook.quest(other).part_of == key:
				found.append([other, 1])
	return found


static func fill_list(list: VBoxContainer, picked: String, news: Dictionary, on_pick: Callable):
	var all := sections()
	if all.is_empty():
		var none := Label.new()
		none.text = "No quests yet."
		none.add_theme_color_override("font_color", MUTED)
		list.add_child(none)
	for section in all:
		var heading := Label.new()
		heading.text = section.heading
		heading.add_theme_color_override("font_color", MUTED)
		list.add_child(heading)
		for entry in section.keys:
			var key: String = entry[0]
			var button := Button.new()
			button.name = key
			button.toggle_mode = true
			button.focus_mode = Control.FOCUS_NONE
			button.alignment = HORIZONTAL_ALIGNMENT_LEFT
			button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			button.button_pressed = key == picked
			button.text = ("      " if entry[1] > 0 else "") + ("•  " if news.has(key) else "") + QuestBook.quest(key).shown_title(key)
			if key == Campaign.quests.followed():
				for state in ["font_color", "font_pressed_color", "font_hover_color", "font_hover_pressed_color"]:
					button.add_theme_color_override(state, GOLD)
				button.tooltip_text = "Followed: the one the map shows"
			button.pressed.connect(on_pick.bind(key))
			list.add_child(button)


## --- A quest's page ---


static func fill(box: VBoxContainer, key: String, picked_clues: Array, on_clue: Callable):
	var quests: QuestLog = Campaign.quests
	var quest: QuestDefinition = QuestBook.quest(key)
	if quest == null:
		return
	var over := quests.is_over(key)
	_line(box, _about(key, quest), MUTED)
	if not over and quest.is_timed():
		_line(box, quests.due_text(key), RED if quests.time_left(key) <= Light.MINUTES_A_DAY else GOLD).name = "Due"
	if quest.kind == QuestDefinition.Kind.WORK:
		for said in work_lines(key):
			_line(box, said, FOUND)
	if quest.kind == QuestDefinition.Kind.RUMOUR and quest.heard_at != "":
		_line(box, quest.heard_at, FOUND)
	if quest.grew_from != "" and quests.is_begun(quest.grew_from):
		var rumour: QuestDefinition = QuestBook.quest(quest.grew_from)
		_line(box, "It began as a rumour: %s %s" % [rumour.text, rumour.heard_at], MUTED)
	# The diary: [minute, the part, its words, its mark].
	var entries := [[quests.began_at(key), quest, quest.text, _Mark.Shape.NONE]]
	for i in quests.done_steps(key):
		entries.append([quests.step_at(key, quest.step_key(i)), quest.steps[i], quest.steps[i].words(true), _Mark.Shape.TICK])
	var dated := -1
	for entry in entries:
		if entry[2] == "":
			continue
		dated = _date(box, entry[0], dated)
		_entry(box, entry[2], entry[1], entry[3], quest.written_by)
	if over:
		_date(box, quests.ended_at(key), dated)
		var lost := quests.came_to_nothing(key)
		var ending := quests.ending_of(key)
		_entry(box, quests.ending_text(key), ending, _Mark.Shape.CROSS if lost else _Mark.Shape.STAR, quest.written_by if ending != null else "")
		var word := quests.word_of(key)
		if word != QuestEnding.Word.NONE:
			_line(box, "Your word was %s." % QuestLog.WORDS[word], GREEN if word == QuestEnding.Word.KEPT else RED)
		var given := given_text(quest, ending)
		if given != "":
			var reward := _line(box, given, GOLD)
			var comparisons := []
			for piece in ending.gear:
				var gear := EquipmentDefinition.named(piece)
				if gear:
					comparisons.append(FieldGuide.compare(gear))
			if not comparisons.is_empty():
				reward.mouse_filter = Control.MOUSE_FILTER_STOP
				reward.tooltip_text = "\n\n".join(comparisons)
	else:
		_still_open(box, key, quest)
	_clues(box, key, quest, picked_clues, on_clue)
	if not quests.owed().is_empty() and over:
		_line(box, "Waiting for room in a bag: %s" % ", ".join(PackedStringArray(quests.owed().map(_item_name))), RED)
	if quest.written_by != "":
		var signed := _line(box, Campaign.display_name_of(quest.written_by), INK)
		signed.name = "WrittenBy"
		signed.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		signed.add_theme_font_size_override("font_size", 20)
		_in_the_hand_of(signed, quest.written_by)


## "Side quest, for Captain Vell. Part of: Where does the oil go?"
static func _about(key: String, quest: QuestDefinition) -> String:
	var said: String = QuestDefinition.KIND_NAMES[quest.kind]
	if quest.word_to() != "" and quest.kind == QuestDefinition.Kind.PROMISE:
		said = "A word given to %s" % Campaign.quests.given_to(key)
	elif quest.for_or_from != "":
		said += ", %s" % quest.who()
	if quest.asks != "" and quest.title != "":
		said = "%s - %s" % [quest.title, said.to_lower() if quest.for_or_from == "" else said]
	var whole := QuestBook.quest(quest.part_of)
	if whole != null:
		said += ". Part of: %s" % whole.shown_title(quest.part_of)
	return said


## What is still to do, or - for a question - that it is still open.
static func _still_open(box: VBoxContainer, key: String, quest: QuestDefinition):
	if quest.asks != "":
		_line(box, "It does not add up yet.", MUTED)
		return
	for i in Campaign.quests.open_steps(key):
		var step: QuestStep = quest.steps[i]
		_entry(box, step.text + ("  [color=#%s](if you like)[/color]" % MUTED.to_html(false) if step.optional else ""), null, _Mark.Shape.RING, quest.written_by)
		if step.map != "" and GameSettings.quest_marks() != GameSettings.QuestMarks.NOTHING:
			var place := QuestLog.place_of(step)
			_line(box, "      %s" % (place.left(1).to_upper() + place.substr(1)), MUTED)
	if quest.kind == QuestDefinition.Kind.WORK and Campaign.quests.is_ready_for_pay(key):
		_entry(box, "Done: the pay is waiting at the board.", null, _Mark.Shape.RING)


## The clues that bear on it, as buttons to pick two of and connect.
static func _clues(box: VBoxContainer, key: String, quest: QuestDefinition, picked: Array, on_clue: Callable):
	var known := clues_known(quest)
	if known.is_empty():
		return
	_line(box, "What bears on it" if known.size() < 2 or Campaign.quests.is_over(key) else "What bears on it - pick two and Connect them", MUTED)
	var flow := HFlowContainer.new()
	flow.name = "Clues"
	flow.add_theme_constant_override("h_separation", 6)
	flow.add_theme_constant_override("v_separation", 6)
	box.add_child(flow)
	for clue_key in known:
		var clue: ClueDefinition = ClueBook.clue(clue_key)
		var button := Button.new()
		button.name = clue_key
		button.toggle_mode = true
		button.focus_mode = Control.FOCUS_NONE
		button.text = clue.title if clue.title != "" else clue_key
		button.icon = clue.icon
		button.add_theme_constant_override("icon_max_width", 22)
		button.tooltip_text = TooltipText.wrap(ClueBook.shown_text(clue.text))
		button.button_pressed = picked.has(clue_key)
		if clue.is_deduction():
			button.add_theme_color_override("font_color", GOLD)
			button.add_theme_color_override("font_pressed_color", GOLD)
		button.pressed.connect(on_clue.bind(clue_key))
		flow.add_child(button)
		# Those picked, written out: what is pinned here is to be read here.
		if picked.has(clue_key):
			_line(box, ClueBook.shown_text(clue.text), INK)


static func clues_known(quest: QuestDefinition) -> Array:
	return quest.clues.filter(func(key): return ClueBook.clue(key) != null and Campaign.clue_in_journal(key)) if quest != null else []


## A work notice's own lines: who is wanted, where, for how much.
static func work_lines(key: String) -> Array:
	var quest: QuestDefinition = QuestBook.quest(key)
	var said := []
	if quest.wanted != "":
		said.append("Wanted: %s" % quest.wanted)
	if quest.where != "":
		said.append("Where: %s" % quest.where)
	said.append("Pays %d gold%s" % [quest.pay, ", %d if brought in alive" % quest.pay_alive if quest.pay_alive > 0 else ""])
	match Campaign.quests.bounty(key):
		"alive":
			said.append("Brought in alive")
		"dead":
			said.append("Brought in dead")
	return said


## "Given: 40 gold, a Healing Potion."
static func given_text(quest: QuestDefinition, ending: QuestEnding) -> String:
	if ending == null:
		return ""
	var given := []
	if ending.gold > 0:
		given.append("%d gold" % ending.gold)
	for item in ending.items:
		given.append(_item_name(item))
	for piece in ending.gear:
		var worn := EquipmentDefinition.named(piece)
		given.append(worn.name if worn != null else piece)
	var who := Campaign.display_name_of(ending.given_to(quest))
	for move in ending.moves:
		given.append("%s for %s" % [SkillDatabase.skills[move].name if SkillDatabase.skills.has(move) else move, who])
	if ending.look != "":
		var look := CharacterLook.named(ending.look)
		given.append("a new look for %s (%s)" % [who, look.name if look != null and look.name != "" else ending.look])
	if ending.party_reaches_level > 0 and quest.kind == QuestDefinition.Kind.STORY:
		given.append("level %d" % ending.party_reaches_level)
	return "Given: %s" % ", ".join(PackedStringArray(given)) if not given.is_empty() else ""


static func _item_name(key: String) -> String:
	var item: ItemDefinition = ItemDatabase.item(key)
	return item.name if item != null else key


## --- Its pieces ---


static func _line(box: Container, text: String, colour: Color) -> Label:
	var label := Label.new()
	label.text = text
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_color_override("font_color", colour)
	box.add_child(label)
	return label


## The day over what happened in it, when it is another than the last one written. The day, to go on from.
static func _date(box: VBoxContainer, minute: int, last: int) -> int:
	var day := minute / Light.MINUTES_A_DAY + 1
	if day == last:
		return last
	var label := _line(box, Campaign.calendar().date_text(day), MUTED)
	label.add_theme_font_size_override("font_size", 14)
	return day


## Puts `words` in `who`'s ink, and in their handwriting once they have one (CombatantDefinition, "The Journal").
static func _in_the_hand_of(words: Control, who: String):
	var definition: CombatantDefinition = CombatantDatabase.combatants.get(who)
	if definition == null:
		return
	words.add_theme_color_override("default_color" if words is RichTextLabel else "font_color", definition.ink)
	if definition.handwriting != null:
		words.add_theme_font_override("normal_font" if words is RichTextLabel else "font", definition.handwriting)


## One entry, its mark beside it, in the hand of `who` ("" for nobody's); what was found out not to be so struck through, the truth under
## it; under that what they had left out, once they own up to it; and beside it the margin.
static func _entry(box: VBoxContainer, text: String, part: QuestPart, shape: int, who: String = ""):
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	box.add_child(row)
	if shape != _Mark.Shape.NONE:
		var mark := _Mark.new()
		mark.shape = shape
		row.add_child(mark)
	var words := RichTextLabel.new()
	words.bbcode_enabled = true
	words.fit_content = true
	words.scroll_active = false
	words.mouse_filter = Control.MOUSE_FILTER_PASS
	words.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	words.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	words.add_theme_color_override("default_color", INK)
	text = ClueBook.shown_text(text)
	if part != null and part.is_found_out():
		words.text = "[color=#%s][s]%s[/s][/color]" % [MUTED.to_html(false), text]
		if part.the_truth != "":
			words.text += "\n[color=#%s]%s[/color]" % [FOUND.to_html(false), ClueBook.shown_text(part.the_truth)]
	else:
		words.text = text
	_in_the_hand_of(words, who)
	row.add_child(words)
	if part == null:
		return
	var notes := part.notes_written()
	if not notes.is_empty():
		row.add_child(_margin(notes))
	if part.has_owned_up():
		var late := HBoxContainer.new()
		late.name = "LeftOut"
		late.add_theme_constant_override("separation", 8)
		box.add_child(late)
		var caret := _Mark.new()
		caret.shape = _Mark.Shape.CARET
		late.add_child(caret)
		var line := _line(late, ClueBook.shown_text(part.left_out), INK)
		line.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_in_the_hand_of(line, who)


## The margin beside an entry: a rule down the page, and each note in the hand of whoever wrote it, their name under it.
static func _margin(notes: Array) -> Control:
	var side := HBoxContainer.new()
	side.name = "Margin"
	side.add_theme_constant_override("separation", 8)
	var rule := ColorRect.new()
	rule.color = Color(MUTED, 0.4)
	rule.custom_minimum_size = Vector2(1, 0)
	rule.mouse_filter = Control.MOUSE_FILTER_IGNORE
	side.add_child(rule)
	var column := VBoxContainer.new()
	column.custom_minimum_size = Vector2(MARGIN_WIDTH, 0)
	column.add_theme_constant_override("separation", 2)
	side.add_child(column)
	for note in notes:
		for said in [note.says, "- " + Campaign.display_name_of(note.who)]:
			var label := _line(column, said, INK)
			label.add_theme_font_size_override("font_size", 15)
			_in_the_hand_of(label, note.who)
			if said != note.says:
				label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	return side


## What the page says, for a test: every line of `box`, struck ones between tildes.
static func text_of(box: Node) -> String:
	var said := []
	for node in box.find_children("*", "Control", true, false):
		if node is Label or node is Button:
			said.append(node.text)
		elif node is RichTextLabel:
			var plain := RegEx.create_from_string("\\[/?[a-z]+[^\\]]*\\]")
			said.append(plain.sub(node.text.replace("[s]", "~").replace("[/s]", "~"), "", true))
	return "\n".join(PackedStringArray(said))


## The mark beside an entry, drawn: done, still to do, settled, come to nothing, put in afterwards.
class _Mark extends Control:
	enum Shape {NONE, TICK, RING, STAR, CROSS, CARET}
	var shape := Shape.NONE

	func _init():
		custom_minimum_size = Vector2(18, 22)
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw():
		var middle := Vector2(9, 13)
		match shape:
			Shape.TICK:
				draw_polyline(PackedVector2Array([middle + Vector2(-6, 0), middle + Vector2(-2, 4), middle + Vector2(6, -6)]), QuestPage.GREEN, 2.5, true)
			Shape.RING:
				draw_arc(middle, 5.0, 0.0, TAU, 24, QuestPage.GOLD, 2.0, true)
			Shape.STAR:
				var points := PackedVector2Array()
				for i in 10:
					points.append(middle + Vector2.UP.rotated(i * PI / 5.0) * (8.0 if i % 2 == 0 else 3.6))
				draw_colored_polygon(points, QuestPage.GOLD)
			Shape.CROSS:
				draw_line(middle - Vector2(5, 5), middle + Vector2(5, 5), QuestPage.RED, 2.5, true)
				draw_line(middle + Vector2(-5, 5), middle + Vector2(5, -5), QuestPage.RED, 2.5, true)
			Shape.CARET:
				draw_polyline(PackedVector2Array([middle + Vector2(-5, 4), middle + Vector2(0, -5), middle + Vector2(5, 4)]), QuestPage.VIOLET, 2.0, true)
