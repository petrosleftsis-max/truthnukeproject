@tool
@icon("res://art/editor_icons/waypoint.svg")
extends Node2D
class_name RoutineStep
## One step of a Routine: where it stands is where they go (unless Go Here is off), and what is under Arriving is done once they are
## there, then they stay Seconds (after any meeting or flag waited for) and go on to the next step. The steps of a routine are its
## RoutineStep children, in order; the editor draws them numbered, with the way between them. PROPOSAL.

@export_group("Going")
## Walk to where this step stands first. Off: do it wherever they are.
@export var go_here: bool = true:
	set(value):
		go_here = value
		_redraw_routine()
## How fast they walk here, as a share of their own walking.
@export_range(0.25, 3.0, 0.05) var pace: float = 1.0
@export_group("Arriving")
## Who or what they turn to: anything placed (a lectern, an altar, another inhabitant). Empty: the way they walked in.
@export var face: NodePath
## They turn to the party's leader instead, and keep turned to them while they stay.
@export var faces_the_party: bool = false
## An animation in their own SpriteFrames held while here ("pray", "sweep", "kneel"). With no animation of that name: idle.
@export var pose: StringName = &""
## A line said over them in a bubble as they arrive. Empty: nothing.
@export_multiline var says: String = ""
## Set as they arrive.
@export var sets_flag: String = ""
## Something they use as they arrive: a StealthDoor (opened or shut), a Lamp or LightSource (lit or put out), an AnimationPlayer
## (plays Use Animation), or anything with a used_by_routine(who, on) method.
@export var uses: NodePath
enum UseAs { TOGGLE, ON, OFF }
## Open, light or play (On); shut, put out or stop (Off); or whichever it is not (Toggle).
@export var use_as: UseAs = UseAs.TOGGLE
## For an AnimationPlayer: the animation played.
@export var use_animation: StringName = &""
## A sound from the sound bank, played where they stand ("" for none); Sound, if set, in its place.
@export var sound_slot: StringName = &""
@export var sound: AudioStream
## Only for an Inhabitant: its fight begins as they arrive (its encounter), as if it had met the party.
@export var starts_fight: bool = false
## Only for an Inhabitant: out of sight while at this step (gone in at a door, down a stair), and seen again as they set off for the
## next. Nothing can be done with them meanwhile.
@export var out_of_sight_here: bool = false
@export_group("Overheard")
## Set once the line is said with the party's leader within Heard Within Tiles of them (anywhere, at 0): something learned by listening.
@export var heard_flag: String = ""
@export_range(0.0, 20.0, 0.5) var heard_within_tiles: float = 5.0
@export_group("Staying")
## How long they stay, once there and once whatever they wait for has come about.
@export_range(0.0, 600.0, 0.1, "suffix:s") var seconds: float = 2.0
## They wait here, posed, until this flag is set.
@export var waits_for_flag: String = ""
## A meeting: they wait here until everybody whose routine has a step of this name is at theirs, and then all go on together.
@export var meets: String = ""
@export_group("Only with a flag")
## The step is skipped unless this flag is set.
@export var only_with_flag: String = ""
## The step is skipped once this flag is set.
@export var only_without_flag: String = ""
@export_group("")


## Whether the step is done on this pass, by its flags.
func applies() -> bool:
	if Engine.is_editor_hint():
		return true
	if only_with_flag != "" and not Campaign.flag(only_with_flag):
		return false
	if only_without_flag != "" and Campaign.flag(only_without_flag):
		return false
	return true


func _notification(what: int):
	if what == NOTIFICATION_TRANSFORM_CHANGED or what == NOTIFICATION_PARENTED:
		_redraw_routine()


func _ready():
	set_notify_transform(true)
	queue_redraw()


func _redraw_routine():
	if not Engine.is_editor_hint() or not is_inside_tree():
		return
	queue_redraw()
	var routine := get_parent()
	if routine is CanvasItem:
		routine.queue_redraw()


func _draw():
	if not Engine.is_editor_hint():
		return
	var colour := Color(0.55, 0.85, 1.0) if go_here else Color(0.75, 0.75, 0.75)
	draw_circle(Vector2.ZERO, 14.0, Color(colour, 0.35))
	draw_arc(Vector2.ZERO, 14.0, 0.0, TAU, 24, colour, 2.0)
	var number := get_index() + 1
	var routine := get_parent()
	if routine != null:
		number = routine.get_children().filter(func(child): return child.get_script() == get_script()).find(self) + 1
	var label := str(number)
	if pose != &"":
		label += " " + String(pose)
	if meets != "":
		label += " (meets %s)" % meets
	if waits_for_flag != "":
		label += " (waits: %s)" % waits_for_flag
	draw_string(ThemeDB.fallback_font, Vector2(18, -10), label, HORIZONTAL_ALIGNMENT_LEFT, -1, 22, colour)
