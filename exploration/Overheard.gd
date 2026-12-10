@icon("res://art/editor_icons/overheard.svg")
extends Node2D
class_name Overheard
## Talk to be overheard (docs/proposals_2026-12-10_quests.md, Q10): stand near it, and its lines are said in bubbles, one after another,
## over the people given. Heard to the end, its rumour goes into the Journal. Walking off before that, it starts again the next time. Put
## an Hours under it for talk that is only had at some hours, or an OnlyWithFlag for talk about something that has happened.

## The quest it is: a rumour, by its file's name in data/quests.
@export var rumour: String = ""
@export var lines: Array[String] = []
## Who says them, in turn. Empty: they are said over this node itself.
@export var speakers: Array[NodePath] = []
## How near the party's leader has to stay, in tiles.
@export_range(1.0, 12.0, 0.5) var reach_tiles: float = 4.0
## Seconds a line.
@export_range(1.0, 12.0, 0.5) var line_seconds: float = 4.0

var _next := 0
var _wait := 0.0


func is_heard() -> bool:
	return rumour == "" or Campaign.quests.is_begun(rumour)


func _process(delta: float):
	# What the party has heard is the host's to say.
	if is_heard() or Net.follows():
		return
	var scene := _scene()
	if scene == null or scene.is_holding():
		return
	if scene.party_position().distance_to(global_position) > Grid.tiles(reach_tiles) or not _is_here():
		_next = 0
		_wait = 0.0
		return
	_wait -= delta
	if _wait > 0.0:
		return
	if _next >= lines.size():
		Campaign.hear_rumour(rumour)
		return
	var over := get_node_or_null(speakers[_next % speakers.size()]) if not speakers.is_empty() else null
	SpeechBubbles.say_over(get_tree(), over if over is Node2D else self, lines[_next], SpeechBubbles.OTHER_EDGE)
	_next += 1
	_wait = line_seconds


func _is_here() -> bool:
	for child in get_children():
		if child is Hours and not child.here_now():
			return false
	return true


func _scene() -> Node:
	var up := get_parent()
	while up != null and not up.has_method("party_position"):
		up = up.get_parent()
	return up
