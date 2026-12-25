@tool
@icon("res://art/editor_icons/map_setup.svg")
extends Node
class_name MapSetup
## How an exploration map starts: who is walking it, how far along they are,
## and what is playing.
##
## Drop one into a map scene, the same way a map carries its EntryPoint. The map
## is the thing that knows its own opening: the crossroads is Cyrus alone at the
## start of everything, the laboratory is the whole party mid-way through, the
## church is Alithia by herself much later, and each of them sounds different.
##
## Every field is optional, and each is ignored when left empty - a map that
## only wants to set its music says nothing about the party, and keeps whatever
## roster walked in.


@export_group("Party")
## The party, in marching order - the first one leads and is the one you steer.
## Keys index CombatantDatabase, the same way encounter spawns do.
##
## Left empty, whoever is already travelling carries on, which is what running a
## map straight from the editor needs.
@export var members: Array[String] = []

## How far along the party is by here, 1 to 20 - at least: a party that has
## already reached a higher level keeps it (see Campaign.reach_level). Decides
## the health they walk around with, the attributes, gates and level the
## character sheet shows, and the level they fight at in a battle started from
## this map.
@export_range(1, 64) var level: int = 1
## Whether a party at level 5 or past it is asked here to choose their paths
## (SubclassDefinition). Off for a map played on its own rather than as part of
## the story - a stealth stage - where a path chosen would be forgotten by the
## next one.
@export var asks_for_paths: bool = true

## The animal a familiar takes on this map (Find Familiar - FamiliarKeeper);
## the rat when empty. A stealth map's StealthSetup says it there.
@export var familiar_form: FamiliarForm
## Whose path is whose on this map, by key: for a map played on its own (a stage). Empty leaves them be.
@export var paths: Dictionary = {}
## Whoever learns their spells knows every one of theirs while here: for a map played on its own.
@export var knows_every_spell: bool = false

@export_group("Light")
## How lit the map is by itself (Light). Outdoors goes by the sun; Interior is Dim; Underground is Dark,
## with only what is placed on it for light (LightSource, Lamp).
@export_enum("Outdoors:1", "Interior:2", "Underground:3") var ambient: int = 1
## The hour on arriving. As It Stands is whatever it is by now; it can change while here too
## (`do Campaign.set_time_of_day("night")`, or Seconds Per Time Of Day).
@export_enum("As It Stands:-1", "Day:0", "Dusk:1", "Night:2", "Dawn:3") var time_of_day: int = -1
## A night with no moon, which is Dark and not Dim.
@export var no_moon: bool = false
## This place's own sky, as a tint over the day's: green under trees, warm in a desert, grey-blue by the sea, brown under a city's smoke.
@export var sky_tint: Color = Color.WHITE
## Whether the place is cold or warm, for how the dark over what the party has not seen looks (HiddenPlaces, DarkLook). Automatic:
## by the weather outdoors, warm indoors, cold underground. Cold gives that dark frost, glints and a low mist at its edge; warm, an
## edge that wavers (and embers, underground).
@export_enum("Automatic", "Cold", "Warm", "Neither") var feels: int = 0
## What the place is like of itself, under a roof as well as under the sky. Hot: Burn and Ionized last a turn longer. Cold: Frozen and
## Glaciated do. Damp: Soaked lasts a turn longer, and fire on the ground a round less. None goes by the weather, and so by nothing
## indoors. An AmbientArea can have its own. Stored as Light.Climate.
@export_enum("None:0", "Hot:1", "Cold:2", "Damp:3") var climate: int = 0
## How long each of day, dusk, night and dawn lasts while walking here. Zero: it stays until told.
@export var seconds_per_time_of_day: float = 0.0
## What the game puts on a map by itself, by the hour, the season and the weather, and not on this one or in its fights: tick what this
## place's own pictures have already, or are better without. Rain, snow, sand and a fog thick enough to hide in are rules too, and
## always show. In the order of LightView.Shows; docs/what_a_map_shows.md says what each is.
@export_flags("Clouds' Shadows", "Thin Mist", "Low Mist At Night", "Leaves And Petals", "Birds' Shadows", "Insects And Dust", "Fireflies",
	"Moths", "Glow Round Lights", "Embers And Smoke", "Darker Edges At Night", "Far Lightning", "Reflections Of Lights",
	"Drops And Leaves Near The View", "Dappled Shade Under Trees") var leaves_out: int = 0

@export_group("Sound")
## What plays while the party is here. Named rather than a path - the file's own
## name without its extension, so "Scott Buckley - Filaments" finds
## audio/music/Scott Buckley - Filaments.mp3. These are the same names dialogue
## uses in `do Music.play(...)`.
##
## Left empty means "leave the music alone", exactly as an encounter's does, so
## a map with nothing set keeps whatever was already playing rather than
## dropping into silence. Arriving on a map already playing its track does not
## restart it.
@export var music: String = ""

## The place's name, at the top of the map screen (MapScreen). Empty: the map's file name, tidied.
@export var place_name: String = ""

## Whether the party arrives carrying nothing, whatever their database entry
## says they start with. For a map that opens before the story has handed
## anybody anything.
@export var empty_handed: bool = false

@export_group("Kit")
## One of each of these for every member of the party, handed out on arrival.
##
## Added to what they are already carrying, so a map that wants a party to hold
## exactly this and nothing else sets Empty Handed as well - the two compose,
## rather than this quietly meaning "and throw the rest away".
@export var everyone_carries: Array[String] = []

## Extra items for particular people, keyed by combatant key, e.g.
## {"cyrus": ["bomb"]}. Handed out on top of Everyone Carries.
@export var also_carries: Dictionary = {}


## What `key` should be given on arrival - the common kit plus anything named
## for them in particular.
func kit_for(key: String) -> Array:
	var kit: Array = []
	kit.append_array(everyone_carries)
	var theirs = also_carries.get(key, [])
	if theirs is Array:
		kit.append_array(theirs)
	elif theirs is String and theirs != "":
		# One item written without the brackets, which is the easy mistake to
		# make in the inspector and harmless to allow.
		kit.append(theirs)
	return kit


## Whether this map hands anything out at all.
func hands_kit_out() -> bool:
	return not everyone_carries.is_empty() or not also_carries.is_empty()


## Whether a party is actually named here. An empty list is "not set" rather
## than "nobody", because a map that meant nobody would have no exploration.
func is_set() -> bool:
	return not members.is_empty()
