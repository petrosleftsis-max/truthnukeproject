@icon("res://art/editor_icons/margin_note.svg")
extends Resource
class_name MarginNote
## A few words one of the four wrote in the Journal's margin, beside somebody else's account of a quest (the designer's Q6 of
## 2026-12-10, docs/proposals_2026-12-10_quests.md): Prometheus's footnotes, Cyrus putting "not what happened". Any quest, step or ending
## has a list of them (QuestPart.margin_notes). Written in their own ink and hand (CombatantDefinition, "The Journal").

## Whose hand it is in, by their file's name: "prometheus".
@export var who: String = ""
@export_multiline var says: String = ""
## The flag that has it written ("clue:" and a clue's name works too). Empty: it is there as soon as what it stands beside is. On a
## step that is once the step is done, on an ending once it has come to that.
@export var shown_once: String = ""


## Whether it is written yet.
func is_written() -> bool:
	return says != "" and (shown_once == "" or QuestPart.is_so(shown_once))
