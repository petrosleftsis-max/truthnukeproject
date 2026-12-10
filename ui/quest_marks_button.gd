extends Button
## How much of the quest followed the map shows (GameSettings.quest_marks): nothing, the neighbourhood or the spot, round and round as it
## is pressed. On the title screen's Options, the pause menu's and the map screen (the designer, 2026-12-10: "I'd frankly like to test all
## three"). Preloaded where it is used, so no class_name.

const SAYS := [
	"The Journal's words say where, and the map nothing",
	"The map screen shades the part of the map a step is in, and names the map it is on",
	"The map screen marks the spot, and an arrow at the screen's edge points to it",
]


func _init():
	name = "QuestMarksButton"
	pressed.connect(func():
		GameSettings.set_quest_marks((GameSettings.quest_marks() + 1) % GameSettings.QUEST_MARKS_NAMES.size())
		_say())
	_say()


func _say():
	text = "Quests on the map: %s" % GameSettings.QUEST_MARKS_NAMES[GameSettings.quest_marks()]
	tooltip_text = SAYS[GameSettings.quest_marks()]
