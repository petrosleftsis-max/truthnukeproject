@icon("res://art/editor_icons/character_look.svg")
extends Resource
class_name CharacterLook
## Another way for one of the four to look, for good or until the next: a mended scarf, a burned sleeve (the designer's Q11 of
## 2026-12-10, "a change in how they look"). Save one in res://data/looks/ - its file's name is its key - and a quest's ending gives it
## (QuestEnding.look), or a conversation: `do Campaign.wear_look("cyrus", "mended_scarf")`, and "" for how they always looked.
##
## Whatever is left empty stays their own (CombatantDefinition). In a conversation their portrait is looked for first with the look's
## name on its end: cyrus_mended_scarf.png, cyrus_angry_mended_scarf.png.

@export var name: String = ""
## Their animations, as their own SpriteFrames: the same names, drawn otherwise.
@export var sprite_frames: SpriteFrames
@export var figure_canvas: FigureCanvas
## The small picture in the turn queue and the party's column. Empty: the first frame of the animations above, else their own.
@export var portrait: Texture2D
## Their picture on a map, for somebody with no animations. Empty: the same.
@export var map_sprite: Texture2D
## A colour over the whole figure. A stand-in until it is drawn.
@export var tint: Color = Color.WHITE

static var _all := {}
static var _read := false


## Every look there is, by key.
static func all() -> Dictionary:
	if not _read:
		_read = true
		_all = DataFolder.looks()
	return _all


## The look called `key`, or null.
static func named(key: String) -> CharacterLook:
	return all().get(key) if key != "" else null
