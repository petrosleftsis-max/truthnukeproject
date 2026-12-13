extends Node
class_name MapMemory
## What the party has seen of a map, the pins put on it and the secrets in it (the proposals of 2026-11-19, section 2: "A map you
## can open", "The way, at the screen's edge", "Secrets worth finding"; the designer: "Do all"). ExplorationScene makes one on every
## map; it keeps Campaign.exploration[map] up to date as the leader walks, and owns the map screen (MapScreen) and the arrow at the
## screen's edge (WayArrow). Every number is PROPOSAL.

## How far round the leader the map fills in as they walk, in tiles; how many pins a map holds (a fourth takes the oldest's place).
const SEEN_TILES := 6
const MOST_PINS := 3
## How near a click to a pin takes it off again, in tiles.
const PIN_REACH := 1

## Group every secret joins (Interactable.secret, HiddenMark); each answers is_found().
const SECRETS := &"secrets"

## The ExplorationScene this belongs to.
var scene: Node = null
var screen: MapScreen = null
var arrow: WayArrow = null
var path: WayPath = null
var _last_tile := Vector2i(-99999, -99999)
## The HiddenPlaces version last copied in (see `hidden_places`).
var _copied := -1
var _hiding: HiddenPlaces = null
var _no_hiding := false


func _ready():
	screen = MapScreen.new()
	screen.name = "MapScreen"
	screen.memory = self
	add_child(screen)
	arrow = WayArrow.new()
	arrow.name = "WayArrow"
	arrow.memory = self
	add_child(arrow)
	path = WayPath.new()
	path.name = "WayPath"
	path.memory = self
	add_child(path)
	note_seen(true)


func _process(_delta: float):
	note_seen(false)


func _tile_map() -> TileMap:
	return scene.get("_tile_map") if scene != null else null


## The map as Campaign keeps it, made on the first visit and made afresh if the map's ground has changed size since.
func record() -> Dictionary:
	var tile_map := _tile_map()
	var rect := tile_map.get_used_rect() if tile_map != null else Rect2i()
	var path: String = scene.map_path()
	var mine: Dictionary = Campaign.exploration.get(path, {})
	if mine.is_empty() or mine.get("origin", Vector2i.ZERO) != rect.position or mine.get("size", Vector2i.ZERO) != rect.size:
		var seen := PackedByteArray()
		seen.resize((rect.size.x * rect.size.y + 7) / 8)
		mine = {"origin": rect.position, "size": rect.size, "seen": seen, "pins": []}
		Campaign.exploration[path] = mine
	return mine


## The tile the leader stands on.
func leader_tile() -> Vector2i:
	var tile_map := _tile_map()
	if tile_map == null:
		return Vector2i.ZERO
	return tile_map.local_to_map(tile_map.to_local(scene.party_position()))


## The map's HiddenPlaces, if it has one: then what the party has really seen is its to say, walls and shut doors and all, and the
## map shows only that (the designer, 2026-11-28).
func hidden_places() -> HiddenPlaces:
	if _hiding != null and is_instance_valid(_hiding) and _hiding.active():
		return _hiding
	if _no_hiding:
		return null
	var map: Node = scene.get_node_or_null("Map") if scene != null else null
	if map == null:
		return null
	_hiding = null
	for node in map.find_children("*", "HiddenPlaces", true, false):
		if node.active():
			_hiding = node
	# Looked for once the map is up: a map with none never gets one.
	_no_hiding = _hiding == null
	return _hiding


## Fills in the map round the leader: every tile within SEEN_TILES of them. Only when they have come onto a new tile, unless `force`.
## On a map with HiddenPlaces, what it has seen is copied in instead, whenever it has looked again.
func note_seen(force: bool):
	if scene == null or _tile_map() == null:
		return
	var hiding := hidden_places()
	if hiding != null:
		if hiding.version != _copied or force:
			_copied = hiding.version
			_copy_from(hiding)
		return
	var at := leader_tile()
	if at == _last_tile and not force:
		return
	_last_tile = at
	var mine := record()
	var seen: PackedByteArray = mine.seen
	var origin: Vector2i = mine.origin
	var size: Vector2i = mine.size
	var changed := false
	for dy in range(-SEEN_TILES, SEEN_TILES + 1):
		for dx in range(-SEEN_TILES, SEEN_TILES + 1):
			if dx * dx + dy * dy > SEEN_TILES * SEEN_TILES:
				continue
			var t := at + Vector2i(dx, dy) - origin
			if t.x < 0 or t.y < 0 or t.x >= size.x or t.y >= size.y:
				continue
			var i := t.y * size.x + t.x
			var bit := 1 << (i % 8)
			if seen[i / 8] & bit == 0:
				seen[i / 8] = seen[i / 8] | bit
				changed = true
	if changed:
		mine.seen = seen


## Every tile HiddenPlaces has seen, into what Campaign keeps.
func _copy_from(hiding: HiddenPlaces):
	var mine := record()
	var seen: PackedByteArray = mine.seen
	var origin: Vector2i = mine.origin
	var size: Vector2i = mine.size
	for tile in hiding.seen_tiles():
		var t: Vector2i = tile - origin
		if t.x < 0 or t.y < 0 or t.x >= size.x or t.y >= size.y:
			continue
		var i := t.y * size.x + t.x
		seen[i / 8] = seen[i / 8] | (1 << (i % 8))
	mine.seen = seen


## Whether the party has seen `tile` of this map: on a map with HiddenPlaces, whether that has.
func has_seen(tile: Vector2i) -> bool:
	var hiding := hidden_places()
	if hiding != null:
		return hiding.seen(tile)
	var mine := record()
	var t: Vector2i = tile - mine.origin
	var size: Vector2i = mine.size
	if t.x < 0 or t.y < 0 or t.x >= size.x or t.y >= size.y:
		return false
	var i := t.y * size.x + t.x
	var seen: PackedByteArray = mine.seen
	return seen[i / 8] & (1 << (i % 8)) != 0


## How much of the map has been seen, 0 to 1, of the ground there is to see (anything that is not solid rock).
func share_seen() -> float:
	var tile_map := _tile_map()
	if tile_map == null:
		return 0.0
	var ground := 0
	var seen := 0
	for tile in tile_map.get_used_cells(0):
		ground += 1
		if has_seen(tile):
			seen += 1
	return float(seen) / float(maxi(ground, 1))


## --- Pins ---


func pins() -> Array:
	return record().pins


## Puts a pin on `tile`, or takes off the one already there or next to it. The newest is what the arrow and the path lead to.
var scout_marks := {}


func mark_scout(tile: Vector2i, label: String):
	if not has_seen(tile):
		return
	forget_the_way()
	var list := pins()
	list.erase(tile)
	list.append(tile)
	while list.size() > MOST_PINS:
		scout_marks.erase(list.pop_front())
	scout_marks[tile] = label


func toggle_pin(tile: Vector2i):
	forget_the_way()
	var mine := record()
	var list: Array = mine.pins
	for pin in list:
		var at: Vector2i = pin
		if absi(at.x - tile.x) <= PIN_REACH and absi(at.y - tile.y) <= PIN_REACH:
			scout_marks.erase(pin)
			list.erase(pin)
			mine.pins = list
			return
	list.append(tile)
	while list.size() > MOST_PINS:
		scout_marks.erase(list.pop_front())
	mine.pins = list


## --- Secrets ---


## Every secret on this map (its own nodes only: in the tests the game's own fight runs behind it).
func secrets() -> Array:
	if scene == null or not is_inside_tree():
		return []
	return get_tree().get_nodes_in_group(SECRETS).filter(func(node): return scene.is_ancestor_of(node) and node.has_method("is_found"))


func secrets_found() -> int:
	return secrets().filter(func(node): return node.is_found()).size()


## --- The way ---


## What the arrow (WayArrow) and the path (WayPath) lead to: the newest pin, else the quest followed - what it has to do here, the
## nearest first, or the door towards it - else a stealth map's goal. {"at" (in tiles, a tile's middle a half past its number),
## "reach" (how near is there, in tiles: 0 for the spot itself), "kind" ("pin", "quest", "goal")}, or {} for nowhere.
##
## While the map shows only a quest's neighbourhood, that is all they lead to: to the shaded ground, and nothing more once inside it.
func way() -> Dictionary:
	var tile_map := _tile_map()
	if tile_map == null:
		return {}
	if not pins().is_empty():
		return {"at": Vector2(pins()[-1]) + Vector2(0.5, 0.5), "reach": 0.0, "kind": "pin"}
	var quest := _way_to_the_quest()
	if not quest.is_empty() or inside_a_neighbourhood():
		return quest
	var goal := goal_point()
	if goal.is_finite():
		return {"at": Vector2(tile_map.local_to_map(tile_map.to_local(goal))) + Vector2(0.5, 0.5), "reach": 0.0, "kind": "goal"}
	return {}


## The same, worked out no more than a few times a second: for what asks it every frame.
var _led := {}
var _led_ms := -100000
const LED_EVERY_MS := 200


func led_to() -> Dictionary:
	if Time.get_ticks_msec() - _led_ms >= LED_EVERY_MS:
		_led_ms = Time.get_ticks_msec()
		_led = way()
	return _led


## What it leads to has changed: asked afresh the next time.
func forget_the_way():
	_led_ms = -100000


## Where that is, in the world, or INF.
func way_target() -> Vector2:
	var to := way()
	return point_at(to.at) if not to.is_empty() else Vector2.INF


## A place given in tiles (way's "at"), in the world.
func point_at(at: Vector2) -> Vector2:
	var tile_map := _tile_map()
	var tile := Vector2i(at.floor())
	var local := tile_map.map_to_local(tile) + (at - Vector2(tile) - Vector2(0.5, 0.5)) * Vector2(tile_map.tile_set.tile_size)
	return tile_map.to_global(local)


## Where this machine's own lead stands, in tiles, as way's "at" is.
func standing_at() -> Vector2:
	var tile_map := _tile_map()
	var group = scene.call("_camera_group") if scene.has_method("_camera_group") else null
	var local := tile_map.to_local(group.position_of_leader() if group != null else scene.party_position())
	return local / Vector2(tile_map.tile_set.tile_size)


## The tile led to last, kept while it is still to do and no other is much nearer, so the way does not turn about between two.
var _led_to := Vector2i(-99999, -99999)
const MUCH_NEARER_TILES := 4.0


func _way_to_the_quest() -> Dictionary:
	var here := standing_at()
	var spot: bool = GameSettings.quest_marks() == GameSettings.QuestMarks.SPOT
	var found: Array = []
	for mark in quest_marks():
		if spot:
			found.append({"tile": mark.tile, "at": Vector2(mark.tile) + Vector2(0.5, 0.5), "reach": 0.0, "kind": "quest"})
		else:
			var ground := neighbourhood(mark)
			# In one of them already: the rest is looking round, and nothing pulls them off to another.
			if here.distance_to(ground.at) <= ground.reach:
				return {}
			found.append({"tile": mark.tile, "at": ground.at, "reach": ground.reach, "kind": "quest"})
	if found.is_empty():
		for other in quest_elsewhere():
			if other.has("door") and (spot or has_seen(other.door)):
				found.append({"tile": other.door, "at": Vector2(other.door) + Vector2(0.5, 0.5), "reach": 0.0, "kind": "quest"})
	if found.is_empty():
		return {}
	var away := func(to: Dictionary) -> float: return here.distance_to(to.at) - to.reach
	var best: Dictionary = found[0]
	for to in found:
		if away.call(to) < away.call(best):
			best = to
	for to in found:
		if to.tile == _led_to and away.call(to) < away.call(best) + MUCH_NEARER_TILES:
			best = to
	_led_to = best.tile
	return best


## The ground the map shades for a quest's mark (QuestLog.marks_on): {"at", "reach"}, in tiles. The spot is somewhere in it, and not in
## its middle, which would be the spot.
static func neighbourhood(mark: Dictionary) -> Dictionary:
	var reach: float = mark.reach + 0.5
	return {"at": Vector2(mark.tile) + Vector2(0.5, 0.5) + Vector2.RIGHT.rotated(hash(mark.tile) % 628 / 100.0) * reach * 0.45, "reach": reach}


## Whether this machine's lead is on ground the map shades for the quest followed.
func inside_a_neighbourhood() -> bool:
	if GameSettings.quest_marks() != GameSettings.QuestMarks.NEIGHBOURHOOD:
		return false
	return quest_marks().any(func(mark):
		var ground := neighbourhood(mark)
		return standing_at().distance_to(ground.at) <= ground.reach)


## A stealth map's goal, in the world, or INF.
func goal_point() -> Vector2:
	var map: Node = scene.get_node_or_null("Map") if scene != null else null
	if map != null:
		for goal in map.find_children("*", "StealthGoal", true, false):
			if goal is Node2D and goal.visible:
				return (goal as Node2D).global_position
	return Vector2.INF


## --- The quest followed, on the map (the proposals of 2026-12-10, A, B and C) ---


## What it has to do on this map (QuestLog.marks_on), with nothing to be shown left out.
func quest_marks() -> Array:
	if scene == null or GameSettings.quest_marks() == GameSettings.QuestMarks.NOTHING:
		return []
	return Campaign.quests.marks_on(scene.map_path())


## And where else it leads (QuestLog.elsewhere), each with the tile of this map's door that goes there as "door", if one does.
func quest_elsewhere() -> Array:
	if scene == null or GameSettings.quest_marks() == GameSettings.QuestMarks.NOTHING:
		return []
	var found := Campaign.quests.elsewhere(scene.map_path())
	var map: Node = scene.get_node_or_null("Map")
	var tile_map := _tile_map()
	if map == null or tile_map == null:
		return found
	for other in found:
		for node in map.find_children("*", "Node2D", true, false):
			for leads in [&"leads_to_map", &"target_map"]:
				if leads in node and str(node.get(leads)) == other.map:
					other["door"] = tile_map.local_to_map(tile_map.to_local(node.global_position))
	return found


## Whether the way is the quest's (way).
func points_at_a_quest() -> bool:
	return way().get("kind", "") == "quest"


## A map's name to show: its MapSetup's Place Name, else its file's own.
func place_name() -> String:
	var setup = scene.call("_map_setup") if scene != null and scene.has_method("_map_setup") else null
	if setup != null and setup.get("place_name") != null and String(setup.place_name) != "":
		return setup.place_name
	return String(scene.map_path()).get_file().get_basename().replace("_", " ").capitalize() if scene != null else ""
