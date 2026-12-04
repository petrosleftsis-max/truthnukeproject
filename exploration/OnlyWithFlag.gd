@icon("res://art/editor_icons/only_with_flag.svg")
class_name OnlyWithFlag
extends Node
## Placed under anything on a map - a guard, a fight waiting to happen, a door, a sign, a whole room's worth of nodes - it keeps
## what it is under only while a flag (Campaign.flags) is set, or only while it is not: what the party did before changes the map
## (the dungeon's threads, docs/dungeon_demo_beat_chart.md; built 2026-12-04, PROPOSAL). ExplorationScene asks it as the map is
## made, before anything on the map is gathered, so what it takes away is never there at all: no guard to see you, no fight to
## walk into, nothing to use. A fight's own people have the same on their spawns (SpawnDefinition "Only with a flag").

## The flag, as a conversation sets it: do Campaign.set_flag("alarm_raised").
@export var flag: String = ""
## Kept only while the flag is NOT set: the gate guards are gone once the alarm has drawn them inside.
@export var only_without: bool = false


## Whether what it is under stays, by the flags as they stand. No flag named: it always does.
func keeps() -> bool:
	if flag == "":
		return true
	return Campaign.flag(flag) != only_without


## Takes out of `root` - a map just made, not yet in the tree - everything an OnlyWithFlag under it says goes, with all it holds.
## Returns the names of what went, for a test.
static func apply_in(root: Node) -> Array:
	var going := []
	_gather(root, going, true)
	var names := []
	for node in going:
		if not is_instance_valid(node):
			continue
		names.append(String(node.name))
		var parent: Node = node.get_parent()
		if parent != null:
			parent.remove_child(node)
		node.free()
	return names


## Everything under `node` that goes: a node with an OnlyWithFlag under it saying no goes whole, and what is under it is not
## looked at again.
static func _gather(node: Node, going: Array, is_root: bool):
	if not is_root:
		for child in node.get_children():
			if child is OnlyWithFlag and not child.keeps():
				going.append(node)
				return
	for child in node.get_children():
		_gather(child, going, false)
