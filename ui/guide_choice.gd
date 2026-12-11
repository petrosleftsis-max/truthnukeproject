extends HBoxContainer
## What a map shows of where to go, each thing to pick a button of its own so that all there is can be seen: how much of the quest
## followed the map shows, one of three (GameSettings.quest_marks), or how the way is shown while walking, an arrow and a path on the
## ground, each on or off by itself (GameSettings.way_arrow, way_path). On the title screen's Options, the pause menu's and the map
## screen. The designer, 2026-12-11: "I didn't really notice B or C, but i may have missed it" - it was one button that went round the
## three - and "have the choice of arrow and ground path separate, in case somebody wants to have both or either or". Preloaded where it
## is used, so no class_name.

enum What {QUESTS, WAY}

const MUTED := Color("8296a9")
const MARKS := ["Nothing", "Neighbourhood", "The spot"]
const MARKS_SAY := [
	"The Journal's words say where, and the map nothing",
	"The map shades the part of it a step is in, and names the map it is on",
	"The map marks the spot itself",
]
const ARROW_SAYS := "An arrow at the edge of the screen points the way to your newest pin, or else to the quest you follow"
const PATH_SAYS := "A path on the ground leads to your newest pin, or else to the quest you follow, over ground you have seen"

## Something was chosen here.
signal chosen

var what: What = What.QUESTS
var buttons: Array[Button] = []


func _init(which: What = What.QUESTS):
	what = which
	name = "QuestMarksChoice" if what == What.QUESTS else "WayChoice"
	add_theme_constant_override("separation", 6)
	var label := Label.new()
	label.name = "Says"
	label.text = "Quests on the map" if what == What.QUESTS else "Show the way"
	label.add_theme_color_override("font_color", MUTED)
	label.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	add_child(label)
	if what == What.QUESTS:
		var group := ButtonGroup.new()
		for i in MARKS.size():
			var button := _button("Choice%d" % i, MARKS[i], MARKS_SAY[i], i == GameSettings.quest_marks())
			button.button_group = group
			button.pressed.connect(func():
				GameSettings.set_quest_marks(i)
				chosen.emit())
	else:
		_button("Arrow", "An arrow", ARROW_SAYS, GameSettings.way_arrow()).toggled.connect(func(on: bool):
			GameSettings.set_way_arrow(on)
			chosen.emit())
		_button("Path", "A path on the ground", PATH_SAYS, GameSettings.way_path()).toggled.connect(func(on: bool):
			GameSettings.set_way_path(on)
			chosen.emit())


func _button(named: String, text: String, says: String, on: bool) -> Button:
	var button: Button = Button.new() if what == What.QUESTS else CheckButton.new()
	button.name = named
	button.text = text
	button.tooltip_text = says
	button.toggle_mode = true
	button.button_pressed = on
	add_child(button)
	buttons.append(button)
	return button
