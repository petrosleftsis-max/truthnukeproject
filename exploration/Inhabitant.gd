@tool
@icon("res://art/editor_icons/character.svg")
extends EncounterInteractable
class_name Inhabitant
## Somebody who lives in a place and goes about it (the designer's Evergrove pass, 2026-12-17, brief section 3; PROPOSAL;
## `docs/creatures.md`): a villager, a priest, one of the Unordained. Drawn as Combatant Key's figure (or its encounter's first foe),
## or as a placeholder in code until there is one. Under it:
##
## - **Routines** (Routine, with RoutineSteps): what they do, step by step, the first whose When holds; a performance played out
##   with others. With none, they stand where they were placed.
## - An **Hours** or an **OnlyWithFlag**, as for anybody: here only at some hours, or only once (or until) something has happened.
##
## (With an Elsewhere, an Hours puts them there while away, and their routines wait meanwhile: to have them walk home instead, give
## a routine of theirs At Night and nothing else in its Hours, and a last step at their door that is Out Of Sight Here.)
##
## Its **Disposition** - Peaceful, Neutral or Hostile, and Hostile With Flag / Peaceful With Flag as the story goes - says what the
## interact key does (Talk, its Talk conversation; Fight, its encounter, Asking First if it has one) and, with On Noticing left
## Automatic, what it does on seeing the party: a peaceful one carries on, a neutral one stops and watches them, a hostile one with
## an encounter comes for them and the fight begins when it reaches them (as a Roamer's). A conversation can lead into its fight too
## (`do Campaign.accept_encounter()`), a routine's step can start it, and an ambush move from the map strikes first at one that can be
## talked to or fought. Beaten, it is gone, as any placed fight. On a watched map its routines go on but it comes for nobody: the
## watch's guards do that. Nothing here is rolled from a fight's dice.

## Who they look like, from the combatant database. Empty: their encounter's first foe; with neither, a placeholder.
@export var combatant_key: String = "":
	set(value):
		combatant_key = value
		queue_redraw()

enum Disposition { PEACEFUL, NEUTRAL, HOSTILE }
@export var disposition: Disposition = Disposition.PEACEFUL:
	set(value):
		disposition = value
		queue_redraw()
## Hostile once this flag is set (the story turning them).
@export var hostile_with_flag: String = ""
## Peaceful once this flag is set, whatever else (over Hostile With Flag).
@export var peaceful_with_flag: String = ""
## Off: no move from the map (an ambush, a spell aimed at them) starts their fight while they are not hostile; it is theirs to
## begin. On, any of them with an encounter is a fight to be started, as any placed fight is.
@export var struck_starts_fight: bool = true

@export_group("Talking")
## The conversation the interact key starts while they are not hostile. Empty: nothing to say.
@export var talk: Resource
@export var talk_title: String = "start"

@export_group("Noticing the party")
enum Reaction { AUTOMATIC, NOTHING, WATCHES, GREETS, FLEES, COMES_FOR }
## What they do on seeing the party. Automatic: by their disposition (a peaceful one carries on, a neutral one watches them, a hostile
## one with an encounter comes for them).
@export var on_noticing: Reaction = Reaction.AUTOMATIC
## How far they see the party, along a line no wall cuts, in tiles.
@export_range(0.0, 20.0, 0.5) var notices_tiles: float = 5.0:
	set(value):
		notices_tiles = value
		queue_redraw()
## Said once each time they notice the party. Empty: nothing.
@export var noticing_line: String = ""
## Coming for the party, the others within this many tiles who would come for them too are called to (0: nobody).
@export_range(0.0, 20.0, 0.5) var calls_others_tiles: float = 0.0
## Out of sight this long, they give it up and go back to what they were doing.
@export var gives_up_seconds: float = 3.0
## How near they have to come to start the fight, in tiles.
@export var meets_within: float = 0.75

@export_group("Walking")
## Tiles a second walking, and running (coming for the party, fleeing).
@export var walk_speed: float = 1.4
@export var run_speed: float = 2.8
@export_group("")

const GROUP := &"inhabitants"
## How near a walk's end counts as there, in world units.
const THERE := 6.0
## How far they run from the party, in tiles.
const FLEE_TILES := 6.0
## The placeholder's colours, by disposition.
const PLACEHOLDER := [Color(0.62, 0.78, 0.9), Color(0.82, 0.8, 0.7), Color(0.9, 0.46, 0.4)]

## The routine they follow now (Routine.chosen_for), or null.
## Reached by its path, never its class name: a class the editor has not scanned yet (a game run from the Project Manager after a
## pull) is unknown to every script that names it, and to itself, and the script naming it does not compile (tried 2026-12-17).
const RoutineScript := preload("res://exploration/Routine.gd")
var current_routine: RoutineScript = null
var _ask := 0.0
var _figure: CombatantSprite = null
var _route: Array = []
var _route_end := Vector2.INF
var _met := false
var _noticing := false
var _unseen := 0.0
var _last_seen := Vector2.ZERO
var _flee_to := Vector2.INF
var _shown_disposition := -1
var _hours: Hours = null
var _out_of_sight := false
## Where they were left last frame: moved from there by anything else (a conversation's `do Actors.walk`), the way is found again.
var _left_at := Vector2.INF
## For a suite: how many times they have noticed the party, what they last did about it, the lines they said and the fights they
## began; and off, a fight begun leaves the map alone (a suite stays on it).
var noticed := 0
var reacting: Reaction = Reaction.NOTHING
var said_lines: Array = []
var fights_begun := 0
static var leaves_for_battle := true


func _init():
	prompt = "Talk"


func _ready():
	super()
	if Engine.is_editor_hint():
		queue_redraw()
		return
	add_to_group(GROUP)
	for child in get_children():
		if child is Hours:
			_hours = child
	if _beaten():
		return
	var definition := _looks_like()
	if definition != null:
		_figure = CombatantSprite.new()
		add_child(_figure)
		_figure.setup(definition.sprite_frames, definition.map_sprite, false)
		_figure.set_art_owner(definition)
		# Sorted among the party and the guards by where they stand (DepthView._sort_the_figures), as a guard's figure is.
		_figure.z_as_relative = false
		_figure.z_index = ExplorationParty.PARTY_Z_TOP
		_figure.play_idle()
	_keep_disposition()


func _looks_like() -> CombatantDefinition:
	if combatant_key != "" and CombatantDatabase.combatants.has(combatant_key):
		return CombatantDatabase.combatants[combatant_key]
	if encounter != null:
		for spawn in encounter.spawns:
			if spawn != null and spawn.side != 0 and Combat.spawn_wanted(spawn):
				return CombatantDatabase.combatants.get(spawn.combatant_key)
	return null


## Whether a move from the map at them starts their fight now (ExplorationScene.placed_fights, fight_in_reach).
func may_be_struck() -> bool:
	return encounter != null and (fights_now() or struck_starts_fight)


## Their disposition now, by the story's flags.
func disposition_now() -> Disposition:
	if Engine.is_editor_hint():
		return disposition
	if peaceful_with_flag != "" and Campaign.flag(peaceful_with_flag):
		return Disposition.PEACEFUL
	if hostile_with_flag != "" and Campaign.flag(hostile_with_flag):
		return Disposition.HOSTILE
	return disposition


func is_hostile() -> bool:
	return disposition_now() == Disposition.HOSTILE


## Whether the interact key fights them now (else it talks to them).
func fights_now() -> bool:
	return is_hostile() and encounter != null


## What they do on seeing the party, Automatic worked out.
func reaction_now() -> Reaction:
	if on_noticing != Reaction.AUTOMATIC:
		return on_noticing
	match disposition_now():
		Disposition.NEUTRAL:
			return Reaction.WATCHES
		Disposition.HOSTILE:
			return Reaction.COMES_FOR if encounter != null else Reaction.WATCHES
	return Reaction.NOTHING


func is_available() -> bool:
	if Engine.is_editor_hint():
		return true
	if _out_of_sight or _away() or not super():
		return false
	return fights_now() or talk != null


## Whether an Hours under them has them away from here now.
func _away() -> bool:
	return _hours != null and not _hours.here_now()


## Whether they can play a part in a performance now (Routine.can_be_played).
func can_perform() -> bool:
	return not _met and not _beaten() and not _away()


func interact(scene: Node):
	if fights_now():
		super(scene)
		return
	if talk == null:
		return
	if scene.get_node_or_null("/root/DialogueManager") == null:
		push_warning("Dialogue Manager isn't available - is the addon enabled in Project Settings?")
		return
	# A conversation can lead into the fight: `do Campaign.accept_encounter()`.
	Campaign.forget_encounter_answer()
	scene.begin_blocking_interaction()
	var manager = scene.get_node("/root/DialogueManager")
	if not manager.dialogue_ended.is_connected(scene.end_blocking_interaction):
		manager.dialogue_ended.connect(scene.end_blocking_interaction, CONNECT_ONE_SHOT)
	manager.dialogue_ended.connect(_after_talk.bind(scene), CONNECT_ONE_SHOT)
	manager.show_dialogue_balloon_scene(DialogueInteractable.BALLOON_SCENE, talk, talk_title)


func _after_talk(_resource, scene: Node):
	if not is_instance_valid(scene):
		return
	if Campaign.take_encounter_answer() == Campaign.EncounterAnswer.ACCEPTED and encounter != null:
		_begin_the_fight(scene)
		return
	# Nothing agreed for a fight outlives the conversation.
	Campaign.take_parley()


## The map they are on (the ExplorationScene), or null.
func routine_scene() -> Node:
	var up := get_parent()
	while up != null:
		if up.has_method("is_walkable") and up.has_method("party_position"):
			return up
		up = up.get_parent()
	return null


func _keep_disposition():
	var now := disposition_now()
	if now == _shown_disposition:
		return
	_shown_disposition = now
	prompt = "Fight" if fights_now() else "Talk"
	queue_redraw()


## Whether their fight has been won: gone for good, as any placed fight. (Not merely out of sight: HiddenPlaces hides whatever stands
## where the party has never been, and they go on about their business there.)
func _beaten() -> bool:
	return trigger_id != "" and Campaign.is_trigger_cleared(trigger_id)


func _process(delta: float):
	if Engine.is_editor_hint() or _met or not is_inside_tree():
		return
	if _beaten():
		# Whatever shows them again (an Hours at dawn) does not bring them back.
		visible = false
		return
	var scene := routine_scene()
	if scene == null:
		return
	_keep_disposition()
	if _figure == null:
		_keep_placeholder_sorted(scene)
	if _away():
		_still()
		return
	if _left_at != Vector2.INF and global_position.distance_to(_left_at) > 1.0:
		reroute()
	_keep_routine(delta)
	_act(scene, delta)
	_left_at = global_position


## One frame of whatever they are doing: a performance; nothing while the map is held; the party, if they have noticed them; their
## routine.
func _act(scene: Node, delta: float):
	var performing := current_routine != null and current_routine.is_performing()
	if scene.is_holding() and not performing:
		_still()
		return
	if not performing and _react(scene, delta):
		return
	if current_routine != null:
		current_routine.advance(self, delta)
	else:
		_still()


func _keep_routine(delta: float):
	_ask -= delta
	if _ask > 0.0:
		return
	_ask = RoutineScript.ASK_EVERY
	var wanted := RoutineScript.chosen_for(self)
	if wanted == current_routine:
		return
	if current_routine != null:
		current_routine.let_go(self)
	current_routine = wanted
	_route.clear()
	_route_end = Vector2.INF
	if wanted != null:
		wanted.begin(self)


## --- Noticing the party ---


## True while what they do about the party takes the place of their routine this frame.
func _react(scene: Node, delta: float) -> bool:
	var reaction := reaction_now()
	reacting = Reaction.NOTHING
	if reaction == Reaction.NOTHING or _out_of_sight:
		_noticing = false
		return false
	var watched: bool = scene.get("stealth") != null
	var party: Vector2 = scene.party_position()
	if sees_party(scene):
		_last_seen = party
		_unseen = 0.0
		if not _noticing:
			_noticing = true
			noticed += 1
			_flee_to = Vector2.INF
			if noticing_line != "":
				routine_say(noticing_line)
			if reaction == Reaction.COMES_FOR and not watched:
				_call_others()
	elif _noticing:
		_unseen += delta
		if _unseen >= gives_up_seconds:
			_noticing = false
			_route.clear()
			_route_end = Vector2.INF
	if not _noticing:
		return false
	match reaction:
		Reaction.WATCHES:
			reacting = reaction
			routine_face(_last_seen)
			_still()
			return true
		Reaction.FLEES:
			reacting = reaction
			if _flee_to == Vector2.INF:
				_flee_to = _away_from(scene, _last_seen)
			if routine_walk(_flee_to, run_speed / maxf(walk_speed, 0.1), delta):
				routine_face(_last_seen)
			return true
		Reaction.COMES_FOR:
			if watched or encounter == null or Net.follows():
				reacting = Reaction.WATCHES
				routine_face(_last_seen)
				_still()
				return true
			reacting = reaction
			routine_walk(_last_seen, run_speed / maxf(walk_speed, 0.1), delta)
			if global_position.distance_to(party) <= Grid.tiles(meets_within) and is_available():
				_met = true
				_still()
				use(scene)
			return true
	# Greets: said the line, and carries on.
	return false


## Whether they see the party: near enough, and no wall across the line between.
func sees_party(scene: Node) -> bool:
	var party: Vector2 = scene.party_position()
	if notices_tiles <= 0.0 or global_position.distance_to(party) > Grid.tiles(notices_tiles):
		return false
	var tile_map: TileMap = scene.get("_tile_map")
	if tile_map == null:
		return true
	var walls: Dictionary = scene.get("_blocking_fliers")
	var steps := int(ceil(global_position.distance_to(party) / Grid.tiles(0.25)))
	for i in range(1, steps):
		var at := global_position.lerp(party, float(i) / float(steps))
		if walls.has(tile_map.local_to_map(tile_map.to_local(at))):
			return false
	return true


## Called by another coming for the party: they come too, if they would.
func called_to(at: Vector2):
	if reaction_now() != Reaction.COMES_FOR or _met:
		return
	if not _noticing:
		_noticing = true
		noticed += 1
	_last_seen = at
	_unseen = 0.0


func _call_others():
	if calls_others_tiles <= 0.0:
		return
	for other in get_tree().get_nodes_in_group(GROUP):
		if other != self and other.is_visible_in_tree() and other.global_position.distance_to(global_position) <= Grid.tiles(calls_others_tiles):
			other.called_to(_last_seen)


## Somewhere open FLEE_TILES away from `from`, the way away from it, or as near that as there is.
func _away_from(scene: Node, from: Vector2) -> Vector2:
	var away := (global_position - from).normalized()
	if away == Vector2.ZERO:
		away = Vector2.RIGHT
	for turn in [0.0, 0.5, -0.5, 1.0, -1.0, 1.6, -1.6]:
		var at := global_position + away.rotated(turn) * Grid.tiles(FLEE_TILES)
		if scene.is_walkable(at):
			return at
	return global_position


## --- What a Routine asks of them ---


## Walks towards `to` along the map's routes at `pace` times their walking; true once there.
func routine_walk(to: Vector2, pace: float, delta: float) -> bool:
	if to != _route_end:
		_route = Actors.route(global_position, to)
		_route_end = to
	var budget := Grid.tiles(walk_speed * pace) * delta
	while budget > 0.0 and not _route.is_empty():
		var target: Vector2 = _route[0]
		var offset := target - global_position
		if offset.length() <= budget:
			global_position = target
			budget -= offset.length()
			_route.pop_front()
		else:
			global_position += offset.normalized() * budget
			budget = 0.0
		if absf(offset.x) > 0.5 and _figure != null:
			_figure.set_facing(offset.x < 0.0)
	if _route.is_empty():
		_still()
		return true
	if _figure != null:
		_figure.play_walk()
	return false


func routine_face(at: Vector2):
	if _figure != null and absf(at.x - global_position.x) > 2.0:
		_figure.set_facing(at.x < global_position.x)


func routine_pose(pose: StringName):
	if _figure != null:
		_figure.set_pose(pose)
		_figure.play_idle()


func routine_say(line: String):
	said_lines.append(line)
	SpeechBubbles.say_over(get_tree(), self, line, SpeechBubbles.OTHER_EDGE)


## Out of sight while at a step (RoutineStep.out_of_sight_here), or seen again.
func routine_hide(out: bool):
	if out == _out_of_sight:
		return
	_out_of_sight = out
	if _figure != null:
		_figure.visible = not out
	queue_redraw()


## A routine's step starts their fight (RoutineStep.starts_fight): it begins at once, without Asking First.
func routine_fight():
	var scene := routine_scene()
	if scene == null or encounter == null or _met or Net.follows() or not super.is_available():
		return
	_met = true
	_begin_the_fight(scene)


func _begin_the_fight(scene: Node):
	fights_begun += 1
	if leaves_for_battle:
		super(scene)


## The ground has changed (ExplorationScene.ground_changed): the way under way is found again.
func reroute():
	_route.clear()
	_route_end = Vector2.INF


func _still():
	if _figure != null:
		_figure.play_idle()


## --- For Actors: a conversation walks them about as anybody placed (`do Actors.walk("Priest", ...)`) ---


## Their drawing, for a scene to pose (Actors "Directing a scene"), or null before they are drawn.
func figure() -> CombatantSprite:
	return _figure


func play_walk():
	if _figure != null:
		_figure.play_walk()


func play_idle():
	_still()


func set_facing(flip: bool):
	if _figure != null:
		_figure.set_facing(flip)


## --- Drawn ---


func _draw():
	super()
	if _figure == null and not _out_of_sight:
		_draw_placeholder()
	if not Engine.is_editor_hint():
		return
	draw_arc(Vector2.ZERO, Grid.tiles(notices_tiles), 0.0, TAU, 48, Color(PLACEHOLDER[disposition], 0.4), 2.0)
	var label: String = ["Peaceful", "Neutral", "Hostile"][disposition]
	if hostile_with_flag != "":
		label += ", hostile with " + hostile_with_flag
	draw_string(ThemeDB.fallback_font, Vector2(-60, 46), label, HORIZONTAL_ALIGNMENT_LEFT, -1, 20, PLACEHOLDER[disposition])


## The placeholder sorted among the figures by where they stand, as DepthView sorts a figure (Depth.z_at): with no depth drawn, over
## the ground.
func _keep_placeholder_sorted(scene: Node):
	var view = scene.get("depth_view")
	z_as_relative = false
	z_index = Depth.z_at(global_position.y, view._top) if view != null and is_instance_valid(view) else ExplorationParty.PARTY_Z_BOTTOM


## A figure drawn in code, until there is art: a body and a head in the colour of how they feel about the party.
func _draw_placeholder():
	var colour: Color = PLACEHOLDER[disposition_now()]
	var edge := colour.darkened(0.55)
	var feet := Grid.tiles(0.3)
	var body := PackedVector2Array()
	for i in 20:
		var angle := TAU * i / 20.0
		body.append(Vector2(cos(angle) * 46.0, feet - 85.0 + sin(angle) * 85.0))
	draw_colored_polygon(body, colour)
	body.append(body[0])
	draw_polyline(body, edge, 4.0)
	draw_circle(Vector2(0, feet - 205.0), 38.0, colour)
	draw_arc(Vector2(0, feet - 205.0), 38.0, 0.0, TAU, 24, edge, 4.0)
