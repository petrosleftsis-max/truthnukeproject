@icon("res://art/editor_icons/quest.svg")
extends QuestPart
class_name QuestDefinition
## A quest (the designer's picks of 2026-12-10, docs/proposals_2026-12-10_quests.md). Save one in res://data/quests/ - its file's name is
## its key, as a clue's is - and it is in the game. docs/quests.md walks through one.
##
## It is begun by a conversation (`do Campaign.begin_quest("key")`) or by itself, once what is under Comes About By is so. Its steps are
## written down as they happen, also ones done before anybody asked. It ends the first of its endings whose conditions hold. Everything
## past Steps and Endings is an option, a group each, and does nothing while it is left as it is.

## What it is. Stored by number: a new one goes on the end.
enum Kind {
	STORY,     ## The main story's. The only kind whose endings give levels.
	PERSONAL,  ## One of the four's own (For Or From says whose). The party's all the same. It can begin at a rest (the At A Rest group).
	SIDE,      ## Anybody else's.
	WORK,      ## Work for pay, off a board (the Work For Pay group).
	PROMISE,   ## A word given: kept, broken or forgotten. Give it Part Of to have it stand under a bigger quest.
	RUMOUR,    ## Something overheard, read or dreamt: no steps, only where it was heard. It may be false.
}

## The kinds' names, as the Journal has them.
const KIND_NAMES := ["Story", "Personal", "Side quest", "Work", "Promise", "Rumour"]

@export var title: String = ""
@export var kind: Kind = Kind.SIDE
## Who it is for or from, as the Journal names them: "Captain Vell". A character's key ("enfina") is written as their name.
@export var for_or_from: String = ""
## The chapter it belongs to, 1 to 5; 0 for none. A quest that begins by itself waits for its chapter.
@export_range(0, 5) var chapter: int = 0
## The Journal's first entry: what the party knows as it begins.
@export_multiline var text: String = ""
## Which of the four wrote it down, by their file's name: "cyrus" (the designer's Q6). Their name stands at the foot of its page, which is
## in their ink and hand (their own file's group "The Journal"), and their words are yours to write. Empty: nobody's, in the Journal's
## usual type. For the story's quests and the personal ones; a notice about rats needs no author.
@export var written_by: String = ""
@export var steps: Array[QuestStep] = []
## Only the first step still to do is shown, rather than all of them. One done early counts either way.
@export var in_order: bool = true
@export var endings: Array[QuestEnding] = []

@export_group("At A Rest")
## One of the four brings it up at a rest (the designer's Q11): whoever For Or From names, by their file's name ("cyrus"). The rest then
## has a line, "Cyrus has something to say", once what is under Comes About By is so - at once with nothing there - in its chapter, while
## they are standing and there. This is the conversation, a .dialogue file. It begins the quest (`do Campaign.begin_quest("key")`), or does
## not, and then it is put off: the line is there again until the chapter is over. Empty: not brought up at a rest.
@export var rest_talk: Resource
## Where in that file it starts.
@export var rest_talk_title: String = "start"
## Put off past its chapter, it can still be brought up. Unticked, it is missed for good.
@export var waits_past_its_chapter: bool = false

@export_group("A Question")
## Written as something the party wants to know rather than a list of things to do: "Where does the oil go?" It heads the page, the
## steps show only what has been found out, and its clues are pinned under it, to be connected there.
@export var asks: String = ""
## Clues that bear on it (data/clues/), pinned under it once learned. Any quest can have them.
@export var clues: Array[String] = []

@export_group("Several Ways Out")
## The Journal has a Let It Go button. It ends with the ending whose Let Go is ticked, or comes to nothing.
@export var can_be_let_go: bool = false
## Named in the chapter's account (`do Campaign.show_account()`): how it ended, and what was never found out.
@export var in_the_account: bool = false

@export_group("A Word Given")
## The quest this is a part of, by its file's name: the Journal lists it under that one.
@export var part_of: String = ""
## Who the word was given to, for a conversation to ask after (`Campaign.word_kept("vell")`). Empty: For Or From.
@export var promised_to: String = ""

@export_group("It Goes On Without You")
## Days from when it begins, parts of one allowed. The Journal always says by when, and the corner says when a day and when six hours are
## left. 0: no time limit.
@export_range(0.0, 60.0, 0.25, "or_greater") var days_given: float = 0.0
## Or a day of the story (1 is the first) and the hour of it, whenever it begins. 0: none.
@export_range(0, 400, 1, "or_greater") var due_day: int = 0
@export_range(0, 23) var due_hour: int = 6

@export_group("A Rumour")
## Where it was heard, as the Journal says it: "Overheard by the well."
@export var heard_at: String = ""
## On a quest that came of a rumour: the rumour's file's name. The rumour leaves the list as this begins, and is told of here.
@export var grew_from: String = ""

@export_group("Work For Pay")
## The board it hangs on (WorkBoard's Board). It goes up once what is under Comes About By is so - at once with nothing there - and begins
## when it is taken. Once every step is done, the pay is had at the board.
@export var board: String = ""
## What or who the notice wants: "Rats in the cellar".
@export var wanted: String = ""
## Where, as the notice says it.
@export var where: String = ""
@export_range(0, 99999) var pay: int = 0
## Somebody to be brought in, by their file's name in data/enemies: done once a fight with one of them is won. Empty: the steps say.
@export var bounty_on: String = ""
## The pay for bringing them in alive - surrendered or knocked out, and not let go after. 0: the same as dead.
@export_range(0, 99999) var pay_alive: int = 0


## The key of a step or an ending: its own name, or its place in the list.
static func part_key(parts: Array, i: int) -> String:
	var called: String = parts[i].called
	return called if called != "" else str(i)


func step_key(i: int) -> String:
	return part_key(steps, i)


func ending_key(i: int) -> String:
	return part_key(endings, i)


## The ending known as `called`, or null.
func ending_named(called: String) -> QuestEnding:
	for i in endings.size():
		if ending_key(i) == called:
			return endings[i]
	return null


## What heads its page and stands in the list: the question, for one that asks one, until it is over.
func shown_title(key: String = "") -> String:
	if asks != "":
		return asks
	return title if title != "" else key


## Whoever it is for or from, named.
func who() -> String:
	return Campaign.display_name_of(for_or_from)


## Whether it begins in a conversation at a rest.
func is_brought_up_at_a_rest() -> bool:
	return rest_talk != null


func is_timed() -> bool:
	return days_given > 0.0 or due_day > 0


## Who keeps the word's flag.
func word_to() -> String:
	return promised_to if promised_to != "" else for_or_from
