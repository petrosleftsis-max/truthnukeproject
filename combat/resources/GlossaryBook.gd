@icon("res://art/editor_icons/glossary.svg")
extends Resource
class_name GlossaryBook
## The written half of the glossary: everything the game cannot work out for
## itself. Open res://data/glossary/glossary_book.tres and type into it.
##
## The other half is generated - a condition's numbers, a gate's allowance per
## level, a skill's range and cost all come from the game's own data, so they
## can never drift out of date with what the game actually does. What lives
## here is the part that needs a person: what these things mean, and why they
## are in the story at all.
##
## A character's own introduction is not here: it sits on their
## CombatantDefinition, next to everything else about them.


@export_group("Openings")
## Shown at the top of the glossary's first screen.
@export_multiline var foreword: String = ""
## Shown above the list of characters.
@export_multiline var cast_intro: String = ""
## Shown above the list of conditions, before any of their numbers.
@export_multiline var conditions_intro: String = ""
## Shown above the list of skills.
@export_multiline var skills_intro: String = ""
## Shown above the list of passive skills.
@export_multiline var passives_intro: String = ""

@export_group("The Gates")
## The whole Gates page, written as one piece. Shown as a page rather than a
## list, because the gates are one idea explained together rather than three
## things to look up separately.
@export_multiline var gates: String = ""

@export_group("The Elements")
## Shown at the top of the Elements page. What each element becomes, the condition each leaves and every number of the rules
## between them are the game's own (GlossaryPanel._elements_page), so they are never out of date; this is the part to write.
@export_multiline var elements_intro: String = ""

@export_group("Terms")
## The Terms page: a word the game uses and what it means, one entry each, the
## word as the key (the designer, 2026-12-06). Each gets a page of its own in the
## glossary's Terms list, and the word is a link to it wherever another page
## names it.
@export var terms: Dictionary[String, String] = {}
