extends Resource
class_name QuestPart
## What a quest, each of its steps and each of its endings have in common: what brings one about, and how the Journal may be wrong
## about it (the designer's picks of 2026-12-10, docs/proposals_2026-12-10_quests.md, Q1 and Q5). docs/quests.md says how to make a
## quest. Nothing here keeps any state: QuestLog works everything out from Campaign's flags.

@export_group("Comes About By")
## What makes a step done, an ending reached, or the quest begin by itself. Everything filled in here has to be so at once; leave the
## rest empty. All empty, only a conversation brings it about (`do Campaign.begin_quest("key")`, `do Campaign.end_quest("key", "kept")`)
## - or, for an ending, one of its own ticks. Once written down it stays, so an item handed over afterwards changes nothing.
##
## A flag set by anything: a conversation, a lever, an Interactable's Sets Flag.
@export var by_flag: String = ""
## A clue learned (data/clues/, its file's name) - a deduction too.
@export var by_clue: String = ""
## An item somebody in the party carries, or a piece of gear they have.
@export var by_item: String = ""
## A fight won: its encounter.
@export_file("*.tres") var by_fight: String = ""
## Another quest over: its file's name, or "name:ending" for one of its endings.
@export var by_quest: String = ""

@export_group("The Journal Can Be Wrong")
## The party believed something that was not so. Once this flag is set ("clue:" and a clue's name works too), the words written for this
## are struck through and The Truth stands under them - on an ending as well, long after it was reached.
@export var found_out_by: String = ""
@export_multiline var the_truth: String = ""
## Said in the chapter's account when that was never found out. Empty: the account says nothing of it.
@export_multiline var never_found_out: String = ""

@export_group("Written By Somebody")
## What the others of the four wrote beside it in the margin (the designer's Q6). It stands there once what it is beside is written: a
## step's once the step is done, an ending's once it has come to that.
@export var margin_notes: Array[MarginNote] = []
## A line whoever wrote it kept back (the quest's Written By). Once Left Out Until is so, it stands under the rest, in their hand.
@export_multiline var left_out: String = ""
## The flag that has them own up to it ("clue:" and a clue's name works too).
@export var left_out_until: String = ""


## Whether anything brings it about by itself.
func has_conditions() -> bool:
	return by_flag != "" or by_clue != "" or by_item != "" or by_fight != "" or by_quest != ""


## Whether everything filled in is so now.
func is_met() -> bool:
	if not has_conditions():
		return false
	return conditions_met(by_flag, by_clue, by_item, by_fight, by_quest)


## Whether everything filled in of these is so now, as a quest's Comes About By reads them - shared with whatever else comes
## about the same way (MapChange, a creature's Routine). Nothing filled in is so.
static func conditions_met(flag: String, clue: String, item: String, fight: String, quest: String) -> bool:
	if flag != "" and not Campaign.flag(flag):
		return false
	if clue != "" and not Campaign.knows_clue(clue):
		return false
	if item != "" and not (Campaign.party_carries(item) or Campaign.has_gear(item)):
		return false
	if fight != "" and not Campaign.flag(fight_flag(fight)):
		return false
	if quest != "" and not Campaign.quests.is_over(quest.get_slice(":", 0), quest.get_slice(":", 1) if ":" in quest else ""):
		return false
	return true


## Whether what was believed here has been found out.
func is_found_out() -> bool:
	return found_out_by != "" and is_so(found_out_by)


## Whether what its writer kept back has been written after all.
func has_owned_up() -> bool:
	return left_out != "" and left_out_until != "" and is_so(left_out_until)


## The margin notes written beside it by now.
func notes_written() -> Array:
	return margin_notes.filter(func(note): return note != null and note.is_written())


## Whether `flag` is set, or - for "clue:" and a clue's name - that clue known.
static func is_so(flag: String) -> bool:
	if flag.begins_with(Campaign.CLUE_PREFIX):
		return Campaign.knows_clue(flag.trim_prefix(Campaign.CLUE_PREFIX))
	return Campaign.flag(flag)


## The flag a fight won leaves (Campaign.note_fight_won): "won:" and its file's name.
static func fight_flag(path: String) -> String:
	return "won:" + path.get_file().get_basename()
