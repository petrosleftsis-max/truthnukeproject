@icon("res://art/editor_icons/quest_ending.svg")
extends QuestPart
class_name QuestEnding
## One way a quest can end (QuestDefinition). The first in the list whose conditions hold is the one that happens. Walking away can be
## an ending too.

## Which part of the Journal it goes to. Stored by number: a new one goes on the end.
enum Outcome {SETTLED, COME_TO_NOTHING}
## What it makes of a word given (a promise). Stored by number.
enum Word {NONE, KEPT, BROKEN, FORGOTTEN}

## A short name for conversations: `do Campaign.end_quest("ring", "kept")`, `if Campaign.quest_over("ring", "kept")`.
@export var called: String = ""
@export var outcome: Outcome = Outcome.SETTLED
## What the Journal says of it afterwards.
@export_multiline var text: String = ""
## For a promise: whether this is keeping it. Left on whoever it was given to, for a conversation: `if Campaign.word_kept("vell")`.
@export var word: Word = Word.NONE

@export_group("Also Comes About When")
## Every step but the optional ones is done. With something under Comes About By filled in too, both have to be so.
@export var every_step_done: bool = false
## The player lets the quest go in the Journal (the quest's Can Be Let Go).
@export var let_go: bool = false
## The quest's time is up (its Days Given, or Due Day).
@export var time_is_up: bool = false
## The chapter it belongs to ends with it still open.
@export var chapter_ends: bool = false
## The pay is taken at the board (work for pay).
@export var paid: bool = false

@export_group("Gives")
@export_range(0, 99999) var gold: int = 0
## Items, by their file's name: into the first bag with room.
@export var items: Array[String] = []
## Pieces of gear, by their file's name.
@export var gear: Array[String] = []
## Clues, by their file's name.
@export var clues: Array[String] = []
## A flag, for whatever this changes later on.
@export var sets_flag: String = ""
## Who the moves and the look below are for, by their file's name: "cyrus". Empty: whoever the quest is For Or From.
@export var gives_to: String = ""
## Moves and spells, by their file's name, theirs for good from here on: ones nobody has otherwise (data/skills/<who>/given/). A move still
## waits for its Required Level and a spell for its gate; a spell given is known, and always prepared.
@export var moves: Array[String] = []
## How they look from here on: a CharacterLook, by its file's name in data/looks.
@export var look: String = ""
## The level the party reaches. Only a quest of the story gives one (the designer, 2026-12-10: a milestone, not experience).
@export_range(0, 64) var party_reaches_level: int = 0

@export_group("The Account")
## Its line in the chapter's account. Empty: the Text above.
@export_multiline var account: String = ""


## Who its moves and its look are for, ending `quest`.
func given_to(quest: QuestDefinition) -> String:
	return (gives_to if gives_to != "" else quest.for_or_from).to_lower()


## Whether one of its own ticks brings it about, rather than a conversation or a condition.
func has_a_when() -> bool:
	return every_step_done or let_go or time_is_up or chapter_ends or paid
