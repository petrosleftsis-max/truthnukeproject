@tool
@icon("res://art/editor_icons/only_with_flag.svg")
extends Node2D
class_name MapChange
## A change the story makes to a place (the designer's Evergrove pass, 2026-12-17: "Narrative-driven environmental transformations";
## PROPOSAL). Once what it waits for is so - a flag, a clue known, a fight won, a quest over, everything filled in at once, as a quest
## step's Comes About By reads them - the place is changed:
##
## - every TileMap under it is a layer of tiles painted over the map's own where it has a tile (walls, floor, roots, rubble, water -
##   whatever the tile says, its Blocks, Lift, Water and the rest with it). It paints onto the map's TileMap that has the same TileSet
##   (by name when several do; the gameplay TileMap when none matches). A TileMap named "Erase..." clears the cells it has any tile on,
##   on the TileMap of its TileSet, instead of painting;
## - everything else under it (a DepthPiece of roots, a light, a ladder, an Interactable with evidence, a fight waiting to happen, a
##   guard) is there only once the change is: until then it is never there at all, as under an OnlyWithFlag saying no;
## - Takes Away goes (an old door, a roof that falls in, a guard who has left), and Breaks comes down (a BreakableWall, a StealthDoor),
##   each kept broken by its own flag.
##
## Nothing is kept in the save but the flags it waits on, so a game loaded, a map come back to and a fight fought on this ground all
## see the same place: the map applies it as it is made (ExplorationScene._build_map), and a fight on this terrain as its ground is
## made (GameScene._build_terrain), before anything reads the ground. Put the ground (tiles, DepthPieces, lights, water) in a MapChange
## inside the terrain scene, so its fights have it too; put what only exploring has (Interactables, guards, placed fights) in one on
## the exploration map, waiting on the same flag.
##
## Coming about while the party is on the map (the flag set in a conversation, by a lever, a quest's step), it is seen happening: the
## view goes to it and holds everybody (Shown), the tiles change from Spreads From outwards over Seconds with dust where each changes,
## what comes fades in and what goes fades out, the ground shakes, Sound plays, and the artist's own Animation Player plays Animation.
## Then the map reads its ground again (ExplorationScene.ground_changed): walking, climbing, guards' sight and routes, light, depth,
## hidden places, and whoever was standing where the ground no longer lets them is moved to the nearest open tile. Until Flag undoes it
## the same way (what was taken away comes back; what was broken stays broken).
##
## In a fight on this ground By Cue makes it come about at a moment of the fight - "phase:Famished" as a boss's phase begins, a part
## broken, a summon's arrival (Combat.cue) - the same on both machines, and the fight reads its ground again (Combat.ground_changed).
## A fight's own changes are the fight's: the map comes back as its flags say.

## The group every MapChange in the tree is in, for a fight's cues and a suite.
const GROUP := &"map_changes"
## Put a Marker2D (or anything placed) in this group to have the `mapchange` suite make sure the party can always get to it, whatever
## the map's changes are (MapChangeCheck): beside evidence, a lever, a placed fight, the way on.
const MUST_REACH := &"must_reach"
## How often a map asks whether its changes have come about, seconds.
const ASK_EVERY := 0.25
## How long after the last tile changes the view stays, seconds.
const SHOWN_AFTER := 0.9
## How long what comes or goes fades, seconds.
const FADE_SECONDS := 0.6

@export_group("When")
## A flag set by anything: a conversation (`do Campaign.set_flag("roots_spread")`), a lever, an Interactable's Sets Flag, a quest.
@export var by_flag: String = ""
## A clue learned (data/clues/, its file's name).
@export var by_clue: String = ""
## A fight won: its encounter.
@export_file("*.tres") var by_fight: String = ""
## Another quest over: its file's name, or "name:ending" for one of its endings.
@export var by_quest: String = ""
## Undone once this flag is set. Empty: it stands for good.
@export var until_flag: String = ""
## In a fight on this ground, the moment it comes about: a cue the fight raises (Combat.cue) - "phase:" and a boss phase's name as
## it begins, and the rest a fight's arrivals wait on. A change with only a cue happens in that fight alone.
@export var by_cue: String = ""

@export_group("What Changes")
## Things already on the map that go as it comes about. They come back if it is undone.
@export var takes_away: Array[NodePath] = []
## BreakableWalls and StealthDoors it brings down, for good.
@export var breaks: Array[NodePath] = []

@export_group("Seen Happening")
## The view goes to it while it happens and holds everybody, as a sluice's water does. Off: it happens wherever the view is.
@export var shown: bool = true
## How long it takes to spread over its tiles, seconds. 0: all at once.
@export_range(0.0, 20.0, 0.1, "suffix:s") var seconds: float = 1.6
## Where it spreads from: a node's position. Empty: this node's own.
@export var spreads_from: NodePath
## Dust where each tile changes.
@export var dust: bool = true
## How hard the view shakes as it happens. 0: not at all.
@export_range(0.0, 40.0, 0.5) var shake: float = 8.0
## The SoundBank slot played as it happens (its stand-in while the slot is empty), unless Sound is given.
@export var sound_slot: StringName = &"map_change"
@export var sound: AudioStream
## The artist's own animation, played as it happens: an AnimationPlayer (anywhere on the map) and the animation's name.
@export var animation_player: NodePath
@export var animation: StringName = &""
## What the log says as it happens. Empty: nothing.
@export_multiline var said: String = ""
@export_group("")

## Whether its change is on the place now.
var applied := false
## Whether its tiles and what it holds have been read (lay_in / _ready).
var laid := false
## Each tile it paints: {target (TileMap), layer, cell, source, atlas, alt, erase, was_source, was_atlas, was_alt}.
var _cells: Array = []
## What comes with it, held off the map until it does: [{node, index}].
var _held: Array = []
## What it takes away, held off the map while it stands: [{node, parent, index}].
var _away: Array = []
var _ask := 0.0
## While it is being seen happening: the tiles still to change, by when ([{at, entries}]), and the clock.
var _timeline: Array = []
var _clock := 0.0
var _playing := false
## For a suite: how many times it has come about and been undone while somebody was there.
var came_about := 0
var undone := 0
## Whether it may be seen happening with no window (a suite's).
static var plays_headless := false


## --- When ---

## Whether anything on a map brings it about.
func has_conditions() -> bool:
	return by_flag != "" or by_clue != "" or by_fight != "" or by_quest != ""


## Whether it should stand now, by the flags as they are.
func is_so() -> bool:
	if not has_conditions():
		return false
	if until_flag != "" and Campaign.flag(until_flag):
		return false
	return QuestPart.conditions_met(by_flag, by_clue, "", by_fight, by_quest)


## --- As the place is made ---

## Before `root` (a map or a fight's terrain, just made) is in the tree: whatever comes with a change not so yet is taken off it, and
## whatever a change so now takes away. Nothing that goes is ever gathered.
static func prepare_in(root: Node):
	for change in changes_under(root):
		change.applied = change.is_so()
		change._hold_back()


## Once `root` is in the tree, before anything reads its ground: every change's tiles read, and those so now painted on `main` (the
## gameplay TileMap) and the rest. `map_path`, on a map: what it breaks is kept broken in that map's flags (a fight's ground breaks
## nothing of the map's). Returns the tiles changed.
static func lay_in(root: Node, main: TileMap, map_path: String = "") -> Array:
	var changes := changes_under(root)
	var maps := _tile_maps_of(root)
	for change in changes:
		change._read_cells(maps, main)
	var tiles := []
	for change in changes:
		if change.applied:
			if map_path != "":
				change._break_by_flags(map_path)
			for entry in change._cells:
				change._paint(entry, true)
				tiles.append(entry.cell)
	return tiles


## Every TileMap of `root` a change may paint onto: none of a change's own, nor a shifting room's layouts.
static func _tile_maps_of(root: Node) -> Array:
	return root.find_children("*", "TileMap", true, false).filter(func(tile_map): return not _is_change(tile_map.get_parent()) \
		and not (tile_map.get_parent() is ShiftingRoom))


## Reached by its path, never its class name: a class the editor has not scanned yet (a game run from the Project Manager after a
## pull) is unknown to every script that names it, and to itself, and the script naming it does not compile (tried 2026-12-17).
const SCRIPT_PATH := "res://exploration/MapChange.gd"


## Every MapChange under `root`, in the tree or not yet.
static func changes_under(root: Node) -> Array:
	return root.find_children("*", "", true, false).filter(_is_change)


static func _is_change(node) -> bool:
	return node != null and node.get_script() != null and node.get_script().resource_path == SCRIPT_PATH


## Off the map until it comes about: what comes with it, if it has not; what it takes away, if it has.
func _hold_back():
	if not applied:
		for child in get_children():
			if child is TileMap:
				continue
			_held.append({"node": child, "index": child.get_index()})
		for each in _held:
			remove_child(each.node)
	else:
		for path in takes_away:
			_take_off(get_node_or_null(path))


## Takes `node` off the map, kept to come back if this is undone.
func _take_off(node: Node):
	if node == null or node == self or node.get_parent() == null:
		return
	_away.append({"node": node, "parent": node.get_parent(), "index": node.get_index()})
	node.get_parent().remove_child(node)


## What it paints, read from its TileMaps into `_cells` (and the TileMaps gone from the tree), with what each cell was before.
func _read_cells(maps: Array, main: TileMap):
	if laid:
		return
	laid = true
	_cells = []
	for layout in get_children().filter(func(child): return child is TileMap):
		var target := _target_for(layout, maps, main)
		if target == null:
			push_warning("MapChange '%s': no TileMap on the map uses the TileSet of '%s', so its tiles are not painted." % [name, layout.name])
		else:
			var erase: bool = String(layout.name).begins_with("Erase")
			for layer in mini(layout.get_layers_count(), target.get_layers_count()):
				for cell in layout.get_used_cells(layer):
					var at := target.local_to_map(target.to_local(layout.to_global(layout.map_to_local(cell))))
					_cells.append({"target": target, "layer": layer, "cell": at, "erase": erase,
						"source": layout.get_cell_source_id(layer, cell), "atlas": layout.get_cell_atlas_coords(layer, cell),
						"alt": layout.get_cell_alternative_tile(layer, cell),
						"was_source": target.get_cell_source_id(layer, at), "was_atlas": target.get_cell_atlas_coords(layer, at),
						"was_alt": target.get_cell_alternative_tile(layer, at)})
		remove_child(layout)
		layout.queue_free()


## The TileMap of the map `layout` paints onto: one with its TileSet (by name among several), else the gameplay one if it has it.
static func _target_for(layout: TileMap, maps: Array, main: TileMap) -> TileMap:
	if layout.has_meta("paints_on"):
		var named = layout.get_node_or_null(layout.get_meta("paints_on"))
		if named is TileMap:
			return named
	var same := maps.filter(func(tile_map): return tile_map.tile_set == layout.tile_set)
	if same.size() == 1:
		return same[0]
	var wanted := String(layout.name).trim_prefix("Erase")
	for tile_map in same:
		if tile_map.name == wanted:
			return tile_map
	if same.has(main):
		return main
	return same[0] if not same.is_empty() else null


## Its tile `entry` painted (`on`) or put back as it was.
func _paint(entry: Dictionary, on: bool):
	var target: TileMap = entry.target
	if not is_instance_valid(target):
		return
	var source: int = entry.source if on else entry.was_source
	if (on and entry.erase) or source < 0:
		target.erase_cell(entry.layer, entry.cell)
	else:
		target.set_cell(entry.layer, entry.cell, source, entry.atlas if on else entry.was_atlas, entry.alt if on else entry.was_alt)


## What it breaks, kept broken in their own flags before the map reads them (ExplorationScene._collect_walls, _collect_doors).
func _break_by_flags(map_path: String):
	for path in breaks:
		var thing = get_node_or_null(path)
		if thing is BreakableWall:
			Campaign.set_flag(thing.flag_for(map_path))
		elif thing is StealthDoor:
			Campaign.set_flag(thing.broken_flag_for(map_path))


## --- On a map ---

func _ready():
	if Engine.is_editor_hint():
		return
	visible = true
	add_to_group(GROUP)
	# Read as the place is made (lay_in, right after this); come in later with something else - inside another change that has
	# come about - it reads itself once that is done.
	if not laid:
		_lay_late.call_deferred()


## Read, and painted if it stands, having come onto a map already made.
func _lay_late():
	if laid or not is_inside_tree():
		return
	var root := _place_root()
	var scene := _scene()
	if root == null:
		return
	var main: TileMap = scene._tile_map if scene != null else root.get_node_or_null("TileMap")
	_read_cells(_tile_maps_of(root), main)
	if not applied:
		return
	var tiles := []
	for entry in _cells:
		_paint(entry, true)
		tiles.append(entry.cell)
	if scene != null:
		scene.ground_changed(tiles, true)


func _notification(what: int):
	if what == NOTIFICATION_PREDELETE:
		# What it held off the map goes with it.
		for each in _held + _away:
			if is_instance_valid(each.node) and each.node.get_parent() == null:
				each.node.free()


## The exploration scene this is on, or null (a fight, the editor).
func _scene() -> Node:
	var up := get_parent()
	while up != null:
		if up.has_method("party_position") and up.get("_tile_map") != null:
			return up
		up = up.get_parent()
	return null


## The map or terrain this belongs to.
func _place_root() -> Node:
	var scene := _scene()
	if scene != null:
		return scene.get_node_or_null(ExplorationScene.MAP_NODE)
	var up := get_parent()
	while up != null:
		if up.name == "Terrain" and up.get_parent() is GameScene:
			return up
		up = up.get_parent()
	return null


func _process(delta: float):
	if Engine.is_editor_hint():
		return
	if _playing:
		_play(delta)
		return
	_ask -= delta
	if _ask > 0.0:
		return
	_ask = ASK_EVERY
	var scene := _scene()
	if scene == null or scene._tile_map == null or SceneTransition.is_changing():
		return
	var wanted := is_so()
	if wanted != applied:
		come_about(scene, wanted)


## Every change under `root` asked at once rather than at its next asking: a scene that has just set a flag (Actors.change_place).
## How many came about or were undone.
static func ask_now(root: Node) -> int:
	var moved := 0
	for change in changes_under(root):
		if not change.is_inside_tree() or change._playing:
			continue
		var scene = change._scene()
		if scene == null or scene._tile_map == null:
			continue
		change._ask = ASK_EVERY
		var wanted: bool = change.is_so()
		if wanted != change.applied:
			change.come_about(scene, wanted)
			moved += 1
	return moved


## Whether any change under `root` is being seen happening now.
static func playing_under(root: Node) -> bool:
	return changes_under(root).any(func(change): return change._playing)


## Comes about (`on`) or is undone on the map, seen happening if Shown and there is a view to see it in.
func come_about(scene: Node, on: bool = true):
	applied = on
	if on:
		came_about += 1
	else:
		undone += 1
	var seen := _seen()
	if on:
		for path in breaks:
			var thing = get_node_or_null(path)
			if thing is BreakableWall:
				scene.break_wall(thing)
			elif thing is StealthDoor:
				scene.break_door(thing)
	var middle := _middle()
	if seen:
		_announce(scene, middle)
	_trade_places(scene, on, seen)
	# Spread over its Seconds only while everybody is held to watch it, so nobody walks on ground that is still changing.
	var staggered := false
	if seen and shown and seconds > 0.0 and not _cells.is_empty() and scene.get("shots") != null:
		scene.shots.show(_rect(), seconds + SHOWN_AFTER, 0.0, true)
		staggered = scene.shots.holding() or plays_headless
	if staggered:
		_lay_timeline(on, middle)
		_playing = true
		return
	var tiles := []
	for entry in _cells:
		_paint(entry, on)
		tiles.append(entry.cell)
		if seen and dust:
			_dust_at(entry)
	scene.ground_changed(tiles, true)
	if seen and shown and scene.get("shots") != null and not scene.shots.showing():
		scene.shots.show(_rect(), SHOWN_AFTER + 0.4, 0.0, true)


## Whether it is seen happening: a window to see it in (or a suite's say-so), and nothing put up in front of it.
func _seen() -> bool:
	return (DisplayServer.get_name() != "headless" or plays_headless) and not Net.catching_up()


## The sound, the shake, the artist's animation and the log's line.
func _announce(scene: Node, middle: Vector2):
	_sound_at(middle)
	var camera = scene.get("camera")
	if shake > 0.0 and camera != null and camera.has_method("shake"):
		camera.shake(shake)
	if shake > 0.0:
		Rumble.roll(clampf(shake / 20.0, 0.2, 0.8), maxf(seconds, 0.4))
		MapLife.blast_at(get_tree(), middle, 1.0 + seconds)
	_play_the_animation()
	if said != "" and scene.has_method("log_message"):
		scene.log_message(said + "\n")


## Its own Sound at `at`, else its SoundBank slot (a stand-in while the slot is empty).
func _sound_at(at: Vector2):
	if sound != null:
		var player := AudioStreamPlayer2D.new()
		player.stream = sound
		player.bus = &"SFX"
		add_child(player)
		player.global_position = at
		player.play()
		player.finished.connect(player.queue_free)
	elif sound_slot != &"":
		MapFeel.sound(sound_slot, -4.0, 1.0, at)


## The artist's own animation, if one is named.
func _play_the_animation():
	if animation_player == NodePath() or animation == &"":
		return
	var player = get_node_or_null(animation_player)
	if player is AnimationPlayer and player.has_animation(animation):
		player.play(animation)


## What comes onto the map as it comes about (`on`: what comes with it; undone: what it took away) and what goes (`on`: what it takes
## away; undone: what came with it). What comes is there at once, faded in when seen; what goes fades out first, and is taken off all
## together once it has, the map reading what stands on it again then (_finish_going).
func _trade_places(scene: Node, on: bool, seen: bool):
	var coming := []
	var going := []
	if on:
		for each in _held:
			if is_instance_valid(each.node) and each.node.get_parent() == null:
				add_child(each.node)
				move_child(each.node, mini(each.index, get_child_count() - 1))
				coming.append(each.node)
		_held = []
		for path in takes_away:
			var node := get_node_or_null(path)
			if node != null and node != self:
				going.append(node)
	else:
		for each in _away:
			var node: Node = each.node
			if is_instance_valid(node) and is_instance_valid(each.parent) and node.get_parent() == null:
				each.parent.add_child(node)
				each.parent.move_child(node, mini(each.index, each.parent.get_child_count() - 1))
				coming.append(node)
		_away = []
		for child in get_children():
			if not child is AudioStreamPlayer2D:
				going.append(child)
	var watch = scene.get("stealth")
	for node in coming:
		if node is Guard and watch != null and is_instance_valid(watch):
			watch.take_on_guard(node)
		if seen and node is CanvasItem:
			var was: float = node.modulate.a
			node.modulate.a = 0.0
			node.create_tween().tween_property(node, "modulate:a", was, FADE_SECONDS)
	for node in going:
		if node is Guard and watch != null and is_instance_valid(watch):
			watch.let_guard_go(node)
	if going.is_empty():
		return
	if not seen:
		_take_all_off(going, on)
		return
	for node in going:
		if node is CanvasItem:
			node.set_meta(&"alpha_before_going", node.modulate.a)
			node.create_tween().tween_property(node, "modulate:a", 0.0, FADE_SECONDS)
	get_tree().create_timer(FADE_SECONDS).timeout.connect(_finish_going.bind(going, on))


## What faded out is taken off the map, and the map reads what stands on it again - unless it was undone again meanwhile.
func _finish_going(nodes: Array, on: bool):
	if applied != on:
		for node in nodes:
			if is_instance_valid(node) and node is CanvasItem and node.has_meta(&"alpha_before_going"):
				node.modulate.a = node.get_meta(&"alpha_before_going")
				node.remove_meta(&"alpha_before_going")
		return
	_take_all_off(nodes, on)
	var scene := _scene()
	if scene != null:
		scene.ground_changed([], true)


## Takes `nodes` off the map: what it took away (`on`) kept to come back if it is undone, what came with it kept for if it comes again.
func _take_all_off(nodes: Array, on: bool):
	for node in nodes:
		if not is_instance_valid(node) or node.get_parent() == null:
			continue
		if node is CanvasItem and node.has_meta(&"alpha_before_going"):
			node.modulate.a = node.get_meta(&"alpha_before_going")
			node.remove_meta(&"alpha_before_going")
		if on:
			_take_off(node)
		elif node.get_parent() == self:
			_held.append({"node": node, "index": node.get_index()})
			remove_child(node)


## The tiles to change, by when: nearest Spreads From first, the furthest at Seconds.
func _lay_timeline(on: bool, from: Vector2):
	_timeline = []
	_clock = 0.0
	var furthest := 0.0
	var by_distance := []
	for entry in _cells:
		var at := _world_of(entry)
		var gap := at.distance_to(from)
		furthest = maxf(furthest, gap)
		by_distance.append([gap, entry])
	by_distance.sort_custom(func(a, b): return a[0] < b[0])
	for pair in by_distance:
		var when: float = seconds * (pair[0] / furthest if furthest > 0.0 else 0.0)
		_timeline.append({"at": when, "entry": pair[1], "on": on})


## A frame of it being seen happening: each tile changed as its time comes, and the ground read again once the last has.
func _play(delta: float):
	_clock += delta
	while not _timeline.is_empty() and _timeline[0].at <= _clock:
		var next: Dictionary = _timeline.pop_front()
		_paint(next.entry, next.on)
		if dust:
			_dust_at(next.entry)
	if not _timeline.is_empty():
		return
	_playing = false
	var scene := _scene()
	if scene != null:
		scene.ground_changed(_cells.map(func(entry): return entry.cell), true)


## Dust where `entry`'s tile changes.
func _dust_at(entry: Dictionary):
	var target: TileMap = entry.target
	if not is_instance_valid(target):
		return
	MapFeel.spawn(target, &"dust", target.map_to_local(entry.cell), {"z": ExplorationParty.PARTY_Z_TOP + 1})


## Where the middle of `entry`'s tile is, in the world.
func _world_of(entry: Dictionary) -> Vector2:
	var target: TileMap = entry.target
	return target.to_global(target.map_to_local(entry.cell)) if is_instance_valid(target) else global_position


## Where it spreads from.
func _middle() -> Vector2:
	var from = get_node_or_null(spreads_from) if spreads_from != NodePath() else null
	return from.global_position if from is Node2D else global_position


## The rectangle of the world it changes, for the view to take in: its tiles, what comes and what goes.
func _rect() -> Rect2:
	var rect := Rect2(_middle(), Vector2.ZERO)
	for entry in _cells:
		rect = rect.expand(_world_of(entry))
	for child in get_children():
		if child is Node2D:
			rect = rect.expand(child.global_position)
	for path in takes_away + breaks:
		var node = get_node_or_null(path)
		if node is Node2D:
			rect = rect.expand(node.global_position)
	return rect.grow(Grid.tiles(1.5))


## --- In a fight ---

## Every change on `tree`'s ground waiting on `what` comes about in `combat`'s fight (Combat.cue).
static func cue_in(tree: SceneTree, what: String, combat: Node):
	if tree == null or what == "":
		return
	for change in tree.get_nodes_in_group(GROUP):
		if change.by_cue == what and not change.applied and change._place_root() != null:
			change.come_about_in_fight(combat)


## Comes about in the middle of a fight: the tiles changed at once (the fight's own rules read them straight away, alike on both
## machines), what comes with it there, what it takes away gone, dust spreading over Seconds and the fight told (Combat.ground_changed).
func come_about_in_fight(combat: Node):
	applied = true
	came_about += 1
	var tiles := []
	for entry in _cells:
		_paint(entry, true)
		tiles.append(entry.cell)
	var seen := _seen()
	for each in _held:
		var node: Node = each.node
		if is_instance_valid(node) and node.get_parent() == null:
			add_child(node)
			if seen and node is CanvasItem:
				var was: float = node.modulate.a
				node.modulate.a = 0.0
				node.create_tween().tween_property(node, "modulate:a", was, FADE_SECONDS)
	_held = []
	for path in takes_away:
		_take_off(get_node_or_null(path))
	if combat != null and combat.has_method("ground_changed"):
		combat.ground_changed(tiles)
	if not seen:
		return
	var from := _middle()
	_sound_at(from)
	if shake > 0.0 and combat != null and combat.has_method("shake_camera"):
		combat.shake_camera(shake)
	_play_the_animation()
	if dust:
		var furthest := 0.0
		for entry in _cells:
			furthest = maxf(furthest, _world_of(entry).distance_to(from))
		for entry in _cells:
			var wait := seconds * (_world_of(entry).distance_to(from) / furthest if furthest > 0.0 else 0.0)
			if wait <= 0.0:
				_dust_at(entry)
			else:
				get_tree().create_timer(wait).timeout.connect(_dust_at.bind(entry))
	if said != "" and combat != null:
		combat.update_information.emit(said + "\n")


## --- In the editor ---

func _get_configuration_warnings() -> PackedStringArray:
	var warnings := PackedStringArray()
	if not has_conditions() and by_cue == "":
		warnings.append("Nothing brings it about: fill in By Flag, By Clue, By Fight, By Quest or By Cue.")
	if get_child_count() == 0 and takes_away.is_empty() and breaks.is_empty():
		warnings.append("It changes nothing: put TileMaps (tiles to paint) or things to appear under it, or fill in Takes Away or Breaks.")
	return warnings


func _draw():
	if not Engine.is_editor_hint():
		return
	var rect := Rect2()
	var first := true
	for layout in get_children():
		if not layout is TileMap:
			continue
		for cell in layout.get_used_cells(0):
			var at: Vector2 = layout.position + layout.map_to_local(cell)
			var tile := Rect2(at - Vector2.ONE * Grid.TILE_SIZE / 2.0, Vector2.ONE * Grid.TILE_SIZE)
			rect = tile if first else rect.merge(tile)
			first = false
	var colour := Color(0.95, 0.55, 0.2)
	if not first:
		draw_rect(rect, Color(colour, 0.08))
		draw_rect(rect, colour, false, 6.0)
	var when := by_flag if by_flag != "" else (("clue " + by_clue) if by_clue != "" else (by_fight.get_file() if by_fight != "" \
		else (("quest " + by_quest) if by_quest != "" else (("cue " + by_cue) if by_cue != "" else "nothing yet"))))
	draw_circle(Vector2.ZERO, 22.0, colour)
	draw_string(ThemeDB.fallback_font, Vector2(30, 10), "Map change: %s" % when, HORIZONTAL_ALIGNMENT_LEFT, -1, 28, colour)
