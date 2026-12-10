@icon("res://art/editor_icons/quest_step.svg")
extends QuestPart
class_name QuestStep
## One thing to do, or to find out, in a quest (QuestDefinition). In a quest that asks a question it is something to be found out: the
## Journal shows it only once it has been.

## A short name a conversation can ask after: `if Campaign.quest_step_done("oil", "count")`. Give every step one before a save holds
## the quest: without, it is known by its place in the list.
@export var called: String = ""
## What the Journal says while it is still to do: "Find out who signed for the oil."
@export_multiline var text: String = ""
## What it says once done: "The ledger has forty crates, signed for." Empty: the text above, ticked.
@export_multiline var done_text: String = ""
## Need not be done for an ending that waits on every step.
@export var optional: bool = false

@export_group("Where")
## What the place is called, for the map and the Journal: "the cistern". Empty: the map's own name.
@export var place: String = ""
## The map it happens on. Empty: the map screen marks nothing.
@export_file("*.tscn") var map: String = ""
## Where on that map.
@export var tile: Vector2i = Vector2i.ZERO
## How far round it the map screen shades, in tiles, when it shows the neighbourhood rather than the spot.
@export_range(1, 30) var reach_tiles: int = 6


## What the Journal writes for it now.
func words(done: bool) -> String:
	return done_text if done and done_text != "" else text
