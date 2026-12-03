extends Node
## The Town Demo (maps/TownDemo.tscn; the designer, 2026-11-27): where the party starts, its doors - shut, opened and shut again by
## hand, the one to another map not made yet - the cracked wall drawn like the walls beside it and hiding the path behind it until
## it breaks, what the party has not seen kept in darkness (HiddenPlaces), a door broken in a fight staying broken, a shut door
## standing in a fight on its map's own ground (StealthWatch.build_fight, on a stealth stage with doors), and the public build
## showing the plain stand-in for my pictures (Release.picture). And the six ways to hide places better (the designer, 2026-11-28):
## what stands unseen not drawn, rooms seen whole from the doorway, roofs kept on until somebody goes in, soft darkness that keeps
## to the 2.5D walls, lit places seen from further off at dusk and night, and the map screen showing only what was really seen.

var LOG_PATH := HarnessLog.path_for("towndemo")
var _log: FileAccess
var _fail = 0

const TOWN := "res://maps/TownDemo.tscn"
const STAGE_WITH_DOORS := "res://maps/stealth_stages/stealth_5.tscn"


func log_line(t): _log.store_line(t); _log.flush()

func ok(condition: bool, label: String, detail: String = ""):
	if condition:
		log_line("  PASS  %s %s" % [label, detail])
	else:
		_fail += 1
		log_line("  FAIL  %s %s" % [label, detail])


func _ready():
	_log = FileAccess.open(LOG_PATH, FileAccess.WRITE)
	get_tree().create_timer(240.0, true, false, true).timeout.connect(func():
		log_line("DID NOT FINISH"); get_tree().quit(2))
	await get_tree().process_frame
	await run_test()
	log_line("FAILURES: %d" % _fail)
	get_tree().quit(0 if _fail == 0 else 1)


func settle(frames: int = 3):
	for i in frames:
		await get_tree().process_frame


func open_map(map: String) -> ExplorationScene:
	Campaign.reset()
	Campaign.current_map = map
	Campaign.target_entry = ""
	var scene: ExplorationScene = load("res://scenes/exploration.tscn").instantiate()
	get_tree().root.add_child(scene)
	await settle(8)
	scene.end_blocking_interaction()
	return scene


func close(scene: Node):
	scene.queue_free()
	await settle(3)


func tile_of(scene: ExplorationScene, node: Node2D) -> Vector2i:
	return scene._tile_map.local_to_map(scene._tile_map.to_local(node.global_position))


func run_test():
	await the_town()
	await a_door_in_a_fight()
	the_public_build()


func the_town():
	log_line("======== the town ========")
	var scene := await open_map(TOWN)
	var leader := tile_of(scene, scene.party.sprite_for(Campaign.party_members()[0].key))
	ok(leader == Vector2i(10, 12), "the party starts in the hall", "%s" % leader)
	# Dusk, with lamps along its streets (the designer, 2026-11-27: "Towndemo to be dusk and also have some lights on the street").
	ok(Campaign.time_of_day == Light.Hour.DUSK, "dusk", "%d" % Campaign.time_of_day)
	var lamps := scene.find_children("*", "LightSource", true, false)
	var astray := []
	for lamp in lamps:
		var data = scene._tile_map.get_cell_tile_data(0, tile_of(scene, lamp))
		if not lamp.lit or data == null or 0 in data.get_custom_data("Blocks"):
			astray.append("%s %s lit %s" % [lamp.name, tile_of(scene, lamp), lamp.lit])
	ok(lamps.size() == 13 and astray.is_empty(), "thirteen lamps lit along the streets, each on open ground", "%d %s" % [lamps.size(), astray])
	var doors := {}
	for door in scene.find_children("*", "StealthDoor", true, false):
		doors[door.name] = door
	ok(doors.size() == 5, "five doors", "%s" % [doors.keys()])
	for key in ["DoorWest", "DoorEast", "DoorHall", "DoorNorth", "DoorElsewhere"]:
		var door = doors.get(key)
		ok(door != null and not door.passable() and scene._shut.has(tile_of(scene, door)), "  %s shut, nobody walks through" % key)
	var west = doors.DoorWest
	west.interact(scene)
	ok(west.passable() and not scene._shut.has(Vector2i(0, 6)), "opened by hand: a way through")
	west.interact(scene)
	ok(not west.passable() and scene._shut.has(Vector2i(0, 6)), "and shut again")
	var elsewhere = doors.DoorElsewhere
	ok(elsewhere.leads_elsewhere and elsewhere.prompt == "Go through" and tile_of(scene, elsewhere) == Vector2i(52, -11),
		"the door at 52,-11 leads to another map")
	elsewhere.interact(scene)
	await settle()
	ok(Campaign.current_map == TOWN and not elsewhere.passable(), "with none made yet, it does not open")
	log_line("")

	log_line("======== the cracked wall ========")
	var wall: BreakableWall = null
	for each in scene.walls():
		if each.name == "CrackedWall":
			wall = each
	ok(wall != null and tile_of(scene, wall) == Vector2i(34, 15) and not wall.broken, "a cracked wall at 34,15, standing")
	if wall == null:
		await close(scene)
		return
	ok(wall.like_the_walls and not wall._wall_beside().is_empty(), "drawn like the wall beside it, with cracks")
	ok(wall.hidden_tiles().size() == 8 and wall.hidden_tiles().has(Vector2i(34, 16)) and wall.hidden_tiles().has(Vector2i(34, 23)),
		"hiding the path, 34,16 to 34,23")
	log_line("")

	log_line("======== what the party has not seen ========")
	var hidden: HiddenPlaces = scene.find_children("*", "HiddenPlaces", true, false)[0] if not scene.find_children("*", "HiddenPlaces", true, false).is_empty() else null
	ok(hidden != null, "darkness over this map")
	if hidden == null:
		await close(scene)
		return
	await settle(2)
	ok(hidden.in_sight(leader) and hidden.seen(Vector2i(12, 13)), "the hall round the party, in sight")
	ok(not hidden.seen(Vector2i(-5, 5)), "a room behind its shut door, never seen")
	the_map_screen(scene, hidden, leader)
	await the_rooms(scene, hidden)
	hidden.look([Vector2i(2, 6)])
	ok(not hidden.seen(Vector2i(-5, 6)), "looking at its shut door from outside, still not")
	west.interact(scene)
	hidden.look([Vector2i(2, 6)])
	ok(not hidden.seen(Vector2i(-5, 6)), "the door opened: its roof keeps the room hidden from the street")
	var west_room := hidden.room_at(Vector2i(-5, 6))
	var west_roof: DepthPiece = hidden.rooms()[west_room].roof if west_room >= 0 else null
	ok(west_roof != null and not west_roof.opens_for_the_party()
		and Depth.roof_opens(west_roof.ground_in_world(), scene._tile_map.to_global(scene._tile_map.map_to_local(Vector2i(2, 6)))),
		"its roof stays on, though the old rule would have opened it this near")
	hidden.look([Vector2i(0, 6)])
	var whole: bool = west_room >= 0 and hidden.rooms()[west_room].tiles.keys().all(func(tile): return hidden.seen(tile) and hidden.in_sight(tile))
	ok(whole, "one step into the doorway: the whole room is seen at once")
	ok(west_roof != null and west_roof.opens_for_the_party(), "and its roof comes off")
	west.interact(scene)
	hidden.look([Vector2i(2, 6)])
	ok(hidden.seen(Vector2i(-5, 6)) and not hidden.in_sight(Vector2i(-5, 6)), "shut again: remembered, but out of sight")
	ok(west_roof != null and not west_roof.opens_for_the_party(), "and the roof back on")
	await what_stands_unseen(scene, hidden)
	soft_darkness(scene, hidden, leader)
	await by_lamplight(scene, hidden, leader)
	hidden.look([Vector2i(34, 14)])
	ok(not hidden.seen(Vector2i(34, 16)) and not hidden.seen(Vector2i(34, 20)), "the path behind the wall: hidden while it stands")
	scene.break_wall(wall)
	hidden.look([Vector2i(34, 14)])
	var revealed := wall.hidden_tiles().all(func(tile): return hidden.seen(tile))
	ok(wall.broken and revealed, "broken: the whole path is seen at once")
	ok(String(Campaign.flags.get(HiddenPlaces.FLAG % TOWN, "")).contains("34,20"), "what was seen kept with the map")
	log_line("")

	log_line("======== a door broken in a fight ========")
	var hall = doors.DoorHall
	Campaign.set_flag(hall.broken_flag_for(scene.map_path()))
	scene._collect_doors(hall.get_parent())
	ok(hall.broken and hall.passable() and not scene._shut.has(Vector2i(26, 10)), "broken there, it stays broken here: a way through")
	hall.interact(scene)
	ok(hall.passable(), "and there is nothing left of it to shut")
	await close(scene)
	log_line("")


## 6: the map screen shows only what HiddenPlaces has really seen.
func the_map_screen(scene: ExplorationScene, hidden: HiddenPlaces, leader: Vector2i):
	log_line("  -- the map screen --")
	var memory: MapMemory = scene.memory
	ok(memory != null and memory.hidden_places() == hidden, "the map screen goes by what the darkness has seen")
	if memory == null:
		return
	memory.note_seen(true)
	var near_unseen := Vector2i(999, 999)
	var far_seen := Vector2i(999, 999)
	for tile in scene._tile_map.get_used_cells(0):
		var d := Vector2(tile - leader).length()
		if d <= MapMemory.SEEN_TILES and not hidden.seen(tile) and near_unseen.x == 999:
			near_unseen = tile
		if d > MapMemory.SEEN_TILES + 2 and hidden.seen(tile) and far_seen.x == 999:
			far_seen = tile
	ok(near_unseen.x != 999 and not memory.has_seen(near_unseen), "a tile beside the party, behind a wall: not on the map", "%s" % near_unseen)
	ok(far_seen.x != 999 and memory.has_seen(far_seen), "a tile far along the street, seen: on the map", "%s" % far_seen)
	var mine: Dictionary = Campaign.exploration.get(TOWN, {})
	var bit := func(tile: Vector2i) -> bool:
		var t: Vector2i = tile - mine.origin
		var i: int = t.y * mine.size.x + t.x
		return mine.seen[i / 8] & (1 << (i % 8)) != 0
	ok(not mine.is_empty() and bit.call(far_seen) and not bit.call(near_unseen), "and kept so with the map")


## 2 and 3: rooms walled in, found; a roof over each.
func the_rooms(scene: ExplorationScene, hidden: HiddenPlaces):
	log_line("  -- rooms --")
	await settle(2)
	var rooms := hidden.rooms()
	var west := hidden.room_at(Vector2i(-5, 6))
	var east := hidden.room_at(Vector2i(8, 6))
	var path := hidden.room_at(Vector2i(34, 20))
	ok(rooms.size() >= 4, "rooms found, walled in by walls and doors", "%d" % rooms.size())
	ok(west >= 0 and rooms[west].doorways.has(Vector2i(0, 6)), "the west room, its doorway the west door")
	ok(east >= 0 and east != west and rooms[east].doorways.has(Vector2i(6, 6)), "the room behind the east door")
	ok(path >= 0 and rooms[path].doorways.has(Vector2i(34, 15)), "the path behind the cracked wall, its doorway the wall")
	ok(hidden.room_at(Vector2i(10, 12)) == -1 and hidden.room_at(Vector2i(3, -15)) == -1, "the streets are not rooms")
	ok(rooms.all(func(room): return room.roof is DepthPiece and room.roof.kind == DepthPiece.Kind.ROOF and room.roof.is_inside_tree()),
		"a roof over every room (a placeholder where the map has none)")


## 1: whoever and whatever stands where the party has never seen is not drawn and offers nothing.
func what_stands_unseen(scene: ExplorationScene, hidden: HiddenPlaces):
	log_line("  -- what stands where nobody has seen --")
	var sealed := -1
	for i in hidden.rooms().size():
		var room: Dictionary = hidden.rooms()[i]
		if room.doorways.is_empty() and not room.tiles.keys().any(func(tile): return hidden.seen(tile)):
			sealed = i
			break
	ok(sealed >= 0, "a room nobody has seen")
	if sealed < 0:
		return
	var tile: Vector2i = hidden.rooms()[sealed].tiles.keys()[0]
	var map := scene.get_node("Map")
	var at: Vector2 = map.to_local(scene._tile_map.to_global(scene._tile_map.map_to_local(tile)))
	var thing := Interactable.new()
	thing.prompt = "Look"
	thing.position = at
	map.add_child(thing)
	var label := MapLabel.new()
	label.text = "Somewhere"
	label.position = at
	map.add_child(label)
	var person := Node2D.new()
	person.position = at
	person.add_to_group(HiddenPlaces.HIDDEN_UNTIL_SEEN)
	map.add_child(person)
	await settle(1)
	hidden._gather_things()
	hidden.keep_out_of_sight()
	ok(not thing.visible and not thing.is_available(), "a thing to use there: not drawn, no prompt")
	ok(not label.visible and HiddenPlaces.hides(label), "a label there: not drawn, not read")
	ok(not person.visible and hidden.hiding(person), "somebody standing there: not drawn")
	hidden.look([tile])
	ok(thing.visible and thing.is_available() and label.visible and person.visible, "once the room is seen, all of them are there")
	for each in [thing, label, person]:
		each.queue_free()
	await settle(1)


## 4: soft darkness, and a wall in sight not darkened by what lies behind it.
func soft_darkness(scene: ExplorationScene, hidden: HiddenPlaces, leader: Vector2i):
	log_line("  -- soft darkness --")
	hidden.look([leader])
	var soft: ShaderMaterial = hidden.material
	ok(soft != null and float(soft.get_shader_parameter("spread")) > 0.0 and hidden.texture_filter == CanvasItem.TEXTURE_FILTER_LINEAR,
		"the darkness is blurred and smoothly drawn: no square tile edges")
	var wall := Vector2i(999, 999)
	for tile in scene._tile_map.get_used_cells(0):
		if hidden.in_sight(tile) and Depth.kind_at(scene._tile_map, tile) == Depth.Kind.WALL and Depth.lift_at(scene._tile_map, tile) > 0.0 \
				and not hidden.in_sight(tile + Vector2i.UP) and hidden.room_at(tile + Vector2i.UP) == -1:
			wall = tile
			break
	if wall.x == 999:
		for tile in scene._tile_map.get_used_cells(0):
			if hidden.in_sight(tile) and Depth.kind_at(scene._tile_map, tile) == Depth.Kind.WALL and Depth.lift_at(scene._tile_map, tile) > 0.0 \
					and not hidden.in_sight(tile + Vector2i.UP):
				wall = tile
				break
	ok(wall.x != 999, "a wall in sight with what is behind it out of sight", "%s" % wall)
	if wall.x == 999:
		return
	ok(hidden.darkness_at(wall) == 0.0, "the wall itself, clear")
	ok(hidden.darkness_at(wall + Vector2i.UP, Vector2(0.5, 0.9)) == 0.0, "its lifted top, drawn over the ground behind it, clear too",
		"%.2f" % hidden.darkness_at(wall + Vector2i.UP, Vector2(0.5, 0.9)))
	ok(hidden.darkness_at(wall + Vector2i.UP, Vector2(0.5, 0.05)) > 0.0, "above its top, what is behind it: dark")


## 5: at dusk and night, a lit place is seen from further off and an unlit one only from near.
func by_lamplight(scene: ExplorationScene, hidden: HiddenPlaces, leader: Vector2i):
	log_line("  -- by lamplight --")
	Campaign.set_time_of_day("night")
	scene.relight_map()
	await settle(1)
	var sight: StealthSight = hidden._sight
	var far_lit := Vector2i(999, 999)
	for tile in scene._tile_map.get_used_cells(0):
		var d := Vector2(tile - leader).length()
		if d > hidden.reach and d <= hidden.lit_reach and hidden.lit(tile) and hidden.room_at(tile) == -1 and sight.clear(leader, tile):
			far_lit = tile
			break
	var dark_from := Vector2i(999, 999)
	var dark := Vector2i(999, 999)
	for from in scene._tile_map.get_used_cells(0):
		if dark.x != 999:
			break
		if from.x % 2 != 0 or from.y % 2 != 0 or hidden.room_at(from) != -1 or Depth.kind_at(scene._tile_map, from) != Depth.Kind.FLOOR:
			continue
		for dx in range(-hidden.reach, hidden.reach + 1):
			var tile: Vector2i = from + Vector2i(dx, 0)
			var d := absi(dx)
			if d > hidden.dark_reach + 1 and d <= hidden.reach and not hidden.lit(tile) and hidden.room_at(tile) == -1 \
					and Depth.kind_at(scene._tile_map, tile) == Depth.Kind.FLOOR and sight.clear(from, tile):
				dark_from = from
				dark = tile
				break
	ok(far_lit.x != 999, "a lamp-lit place along the street, further than the day's reach", "%s" % far_lit)
	ok(dark.x != 999, "an unlit place within the day's reach of somewhere", "%s from %s" % [dark, dark_from])
	if far_lit.x != 999:
		hidden.look([leader])
		ok(hidden.in_sight(far_lit), "at night, the lit place is seen from afar")
	if dark.x != 999:
		hidden.look([dark_from])
		ok(not hidden.in_sight(dark), "at night, the unlit place stays hidden from there")
		hidden.look([dark + Vector2i(signi(dark_from.x - dark.x), 0)])
		ok(hidden.in_sight(dark), "until one of the party is near")
	Campaign.set_time_of_day("day")
	scene.relight_map()
	await settle(1)
	if dark.x != 999:
		hidden.look([dark_from])
		ok(hidden.in_sight(dark), "by day, the same place is seen from where it was not")
	if far_lit.x != 999:
		hidden.look([leader])
		ok(not hidden.in_sight(far_lit), "and the far one is past the day's reach")
	Campaign.set_time_of_day("dusk")
	scene.relight_map()
	await settle(1)


func a_door_in_a_fight():
	log_line("======== a shut door in a fight on its map ========")
	var scene := await open_map(STAGE_WITH_DOORS)
	var watch = scene.stealth
	ok(watch != null, "a watched map with doors")
	if watch == null:
		await close(scene)
		return
	var shut := []
	for door in scene.find_children("*", "StealthDoor", true, false):
		if not door.passable():
			shut.append(tile_of(scene, door))
	var doors_in_fight := watch.build_fight().spawns.filter(func(spawn): return spawn.combatant_key == "door")
	ok(not shut.is_empty() and doors_in_fight.size() == shut.size(), "every shut door stands in the fight", "%d of %d" % [doors_in_fight.size(), shut.size()])
	ok(doors_in_fight.all(func(spawn): return shut.has(spawn.position) and String(spawn.get_meta("wall_flag", "")).begins_with("broken_door:")),
		"on its own tile, and broken there it stays broken")
	var door: BattleObjectDefinition = CombatantDatabase.combatants.get("door")
	ok(door != null and door.breakable and not door.wall and not door.interactable, "a door anybody can break")
	await close(scene)
	log_line("")


func the_public_build():
	log_line("======== my pictures in the public build ========")
	var door: CombatantDefinition = CombatantDatabase.combatants.get("door")
	var tree: CombatantDefinition = CombatantDatabase.combatants.get("sacred_tree")
	ok(door.portrait().resource_path.ends_with("door_icon.png") and tree.map_still().resource_path.ends_with("sacred_tree_sheet.png"),
		"here, my placeholder pictures")
	Release.pretend = true
	ok(door.portrait().resource_path == Release.STAND_IN_PICTURE and tree.map_still().resource_path == Release.STAND_IN_PICTURE,
		"in the public build, the plain stand-in in their place")
	var cyrus: CombatantDefinition = CombatantDatabase.combatants.get("cyrus")
	ok(cyrus.portrait() == null or cyrus.portrait().resource_path != Release.STAND_IN_PICTURE, "the designer's own pictures as they are")
	Release.pretend = false
