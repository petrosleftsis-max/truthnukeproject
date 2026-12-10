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


## Whether anything brings it about by itself.
func has_conditions() -> bool:
	return by_flag != "" or by_clue != "" or by_item != "" or by_fight != "" or by_quest != ""


## Whether everything filled in is so now.
func is_met() -> bool:
	if not has_conditions():
		return false
	if by_flag != "" and not Campaign.flag(by_flag):
		return false
	if by_clue != "" and not Campaign.knows_clue(by_clue):
		return false
	if by_item != "" and not (Campaign.party_carries(by_item) or Campaign.has_gear(by_item)):
		return false
	if by_fight != "" and not Campaign.flag(fight_flag(by_fight)):
		return false
	if by_quest != "" and not Campaign.quests.is_over(by_quest.get_slice(":", 0), by_quest.get_slice(":", 1) if ":" in by_quest else ""):
		return false
	return true


## Whether what was believed here has been found out.
func is_found_out() -> bool:
	if found_out_by == "":
		return false
	if found_out_by.begins_with(Campaign.CLUE_PREFIX):
		return Campaign.knows_clue(found_out_by.trim_prefix(Campaign.CLUE_PREFIX))
	return Campaign.flag(found_out_by)


## The flag a fight won leaves (Campaign.note_fight_won): "won:" and its file's name.
static func fight_flag(path: String) -> String:
	return "won:" + path.get_file().get_basename()
