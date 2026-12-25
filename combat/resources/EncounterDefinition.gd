@icon("res://art/editor_icons/encounter.svg")
extends Resource
class_name EncounterDefinition
## One battle: which map it is fought on, and who starts where.
##
## To add an encounter: right-click in the FileSystem dock -> New Resource ->
## EncounterDefinition, fill it in, and add it to the Encounters list on the
## LevelSelect scene's root node. No new code and no duplicated scene - the
## same scenes/game.tscn plays every encounter.


@export var display_name: String = "Encounter"
## Shown under the name on the level select button. Optional.
@export_multiline var description: String = ""
## The map this is fought on. Its root must be a Node2D with a TileMap child
## named "TileMap" - maps/terrain_template.tscn is the template; duplicate it and
## repaint to make a new map. Instantiated at runtime by GameScene, which is
## what lets every encounter have its own terrain without duplicating the rest
## of the scene.
@export var terrain_scene: PackedScene
@export_group("When it ends")
## A conversation to play the moment this battle is won, before the result
## panel comes up. Leave it empty and the panel comes up straight away.
##
## Written like any other: a .dialogue file in res://dialogue. The result panel
## waits for it to finish, so it can be as long as it needs to be.
@export var victory_dialogue: Resource
## Which title inside that file to start at. "start" unless you say otherwise.
@export var victory_dialogue_title: String = "start"
## The same, for losing it. A defeat is worth a word as much as a win is.
@export var defeat_dialogue: Resource
@export var defeat_dialogue_title: String = "start"
## The Victory Dialogue decides what becomes of whoever was taken alive, and the
## results offer no Question the Prisoners. It can ask how the fight went and
## act on it - Campaign.taken_alive("sellsword"), got_away, fell, question,
## let_go, hand_over (Campaign "The last fight").
@export var dialogue_decides_prisoners: bool = false
## Winning this one is the end of the story it belongs to, so the result panel
## offers the title screen and nothing else - no Back to the battle list, no
## Continue on to the map. For a fight that finishes a demo, or a chapter.
##
## Only on a win. Losing the last fight of a chapter still wants the way back,
## because the player is going to want another go at it.
@export var victory_ends_the_run: bool = false
## A milestone: winning this fight in the story takes the party to this level
## (Campaign.reach_level). 0 for none. Only when the fight was walked into from
## a map - a fight opened from Battle Select is played at its spawns' levels and
## changes nobody.
@export_range(0, 20) var party_reaches_level: int = 0
## Gold the party is given for winning it, in the story or a dungeon
## (Campaign.give_gold). Not from Battle Select, which has no purse to fill.
@export_range(0, 9999) var gold_reward: int = 0
@export var spawns: Array[SpawnDefinition]
## The track this fight opens on, by name - "battle" finds audio/music/battle
## with any supported extension, the same names dialogue uses.
##
## Left empty means "leave the music alone", so an encounter without one keeps
## whatever was already playing rather than dropping into silence. Starting the
## track already playing does nothing, so walking into a second fight with the
## same music does not restart it.
@export var music: String = ""
## Optional. Restricts the playable area to these tile coordinates, for
## fencing off a decorative border that units should not be able to walk into.
## Leave the size at zero to use every tile the map actually has painted,
## which is what you want unless you have a reason otherwise.
@export var playable_region: Rect2i = Rect2i()

@export_group("Title cards")
## What slams in as it opens. Empty: FightCards' "Conflict Endless", or a boss's own.
@export var opening_card: String = ""
## As it is won. Empty: "Will Subdued", or a boss's own.
@export var victory_card: String = ""
## As it is lost, and as somebody who must not get away gets away.
@export var defeat_card: String = ""
@export var fled_card: String = ""
## Light (Light): As The Map takes the ambient light of the map it was walked into from.
@export_enum("As The Map:0", "Outdoors:1", "Interior:2", "Underground:3") var ambient: int = 0
## The hour: As It Stands is the campaign's.
@export_enum("As It Stands:-1", "Day:0", "Dusk:1", "Night:2", "Dawn:3") var time_of_day: int = -1
## A night with no moon, which is Dark and not Dim.
@export var no_moon: bool = false
## Played under them, in place of the stand-in sting.
@export var card_sound: AudioStream
## Opens on whoever Reveal Who names (else the first boss on the field): the view goes to
## them, a silhouette lights up, they do their entrance, their name and portrait come up -
## shorter once it has been seen. A switch of its own, whoever is in the fight.
@export var boss_reveal: bool = false
@export var reveal_who: String = ""
## What somebody says as they fall in this fight, by character key - only those you write.
@export var last_words: Dictionary = {}

@export_group("Who fights")
## Who fills the player tiles, in order, instead of the travelling party. Empty
## - which is every encounter written by hand - means the party. A stealth map
## sets it for the fight it starts: whoever was sneaking, and whatever backup
## that map says comes running (see StealthSetup).
@export var fighters: Array[String] = []
## Starts the fight straight away, everybody on the tile they spawn on, with no
## arranging the party first. For a fight whose starting positions are the
## point - somebody caught exactly where they stood.
@export var skip_deployment: bool = false

@export_group("The arena")
## What the arena does by itself from the start - rocks falling, the floor
## burning (HazardDefinition). A boss's phase can start more.
@export var hazards: Array[HazardDefinition] = []
## The enemy neither sets off the things on the map that go off nor keeps away from them, for a fight
## where they are the players' mechanic.
@export var ai_leaves_hazards: bool = false
## The throwing trial (combat/ThingsTrial.gd, docs/throwing_trial.md): in this fight things on the map are picked up and thrown by
## anybody strong enough, and moved by Prometheus's winds. Off, nothing of it is there. Never in the public build.
@export var things_trial: bool = false
## The ways out, as tiles: somebody broken and running gets away once they stand
## on one, and does all they can to reach one - walking, and their skills for
## getting about (Combat "Getting away"). Place them in the encounter editor.
## Empty, there is no getting away: whoever breaks and runs only keeps their
## distance (runners_with_nowhere_to_run says who that would be).
@export var escape_points: Array[Vector2i] = []

@export_group("Heights")
## Tiles to climb up from, as tiles (Combat "Heights"): from one, a walker can
## step up onto the high ground beside it - a tile that stops a walker but not a
## flier, and is not see-through (barrels, a low wall; not water) - or, under a
## floor above, up onto it (stairs, a ladder). Getting down is from anywhere.
## The TileSet can mark tiles Climb as well. Place them in the encounter editor.
@export var climb_points: Array[Vector2i] = []
## For a map with more than one floor: which area of the terrain is which, and
## how they lie over each other (FloorDefinition). Empty is one floor.
@export var floors: Array[FloorDefinition] = []

@export_group("What falls out")
## What falls out of a belly the first time it is torn open in this fight (Combat "Devouring"), for whoever tore it: one of
## these items, by key, at random if there is more than one. Empty: the creature's own Belly Prize. Erysichthon's stages each
## name theirs (the designer, 2026-12-05: "The item it drops depends on the stage").
@export var belly_prize: Array[String] = []
## It falls onto the ground by the belly and lies there for anybody of the party to Use - to throw there and then, or to keep
## ready for later (Combat "Lying on the ground"; the designer, 2026-12-11) - in place of going into the bag of whoever tore it.
@export var belly_prize_lies_there: bool = false
## What happens in this fight is counted and written down as it ends (tools/lab_metrics.gd), in docs/lab_runs/, a file a fight,
## wherever it is opened from but for the public build - for a fight whose numbers are being tried (Erysichthon's, 2026-12-10). A
## dungeon has its own (DungeonDefinition).
@export var logs_metrics: bool = false

@export_group("Said in the fight")
## A conversation file whose titles are played in the middle of this fight, at the moments Said At names (Combat "Said in the
## fight"; docs/scenes.md): the fight stops at the next moment nothing is under way, the conversation plays, and the fight goes on.
@export var fight_dialogue: Resource
## Which title of Fight Dialogue is said when: a moment -> a title. The moments: "start" (once the opening is over, before the first
## turn), "round:3" (as round 3 begins), "won" and "lost" (before the closing words), and whatever the fight raises as it goes -
## "phase:<a boss's phase>", "fell:<somebody's name>", "broke:<a part broken>" and the rest (Combat.cue). Each once a fight.
@export var said_at: Dictionary = {}
@export_group("")


## The enemies here who run when they break (When Broken: Flee), by name, if
## this map has no ways out for them to run to - for the encounter editor and
## the fight to warn about. Empty when there are ways out. `definitions` is
## key -> CombatantDefinition; left out, they are read from their folders.
func runners_with_nowhere_to_run(definitions: Dictionary = {}) -> Array[String]:
	var names: Array[String] = []
	if not escape_points.is_empty():
		return names
	var everybody: Dictionary = definitions if not definitions.is_empty() else DataFolder.combatants()
	for spawn in spawns:
		if spawn == null or spawn.side != 1:
			continue
		var definition: CombatantDefinition = everybody.get(spawn.combatant_key)
		if runs_when_broken(definition) and not names.has(definition.name):
			names.append(definition.name)
	return names


## Whether `definition` is somebody who breaks and runs - not a thing on the
## map, not immune to breaking, and not one to surrender instead. Immune by a
## passive of theirs too, as Combat.immune_to asks: Erysichthon's Boss
## Immunities, which both his stages warned about at every start, telling the
## designer to give him ways out (the Evergrove pass, 2026-12-17).
static func runs_when_broken(definition: CombatantDefinition) -> bool:
	return definition != null and not definition is BattleObjectDefinition and definition.when_broken == 0 \
		and not definition.immune_to.has(Immunity.Kind.BREAKING) \
		and not definition.passives.any(func(passive): return passive != null and passive.immune_to.has(Immunity.Kind.BREAKING))


## The tiles units are allowed to occupy on this encounter's map: the explicit
## playable_region if one is set, otherwise everything `tile_map` has painted.
## Never a hard-coded size - that is what previously limited every battle to
## the same 36x21 area regardless of the map.
func resolve_playable_region(tile_map: TileMap) -> Rect2i:
	if playable_region.size.x > 0 and playable_region.size.y > 0:
		return playable_region
	return tile_map.get_used_rect()
