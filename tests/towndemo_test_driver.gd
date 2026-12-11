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
	await nothing_behind_the_wall()
	await lamps_on_the_walls()
	await the_dark_fits_the_place()
	await a_door_in_a_fight()
	the_public_build()


func the_town():
	log_line("======== the town ========")
	var scene := await open_map(TOWN)
	var leader := tile_of(scene, scene.party.sprite_for(Campaign.party_members()[0].key))
	ok(leader == Vector2i(10, 12), "the party starts in the hall", "%s" % leader)
	# Dusk, with lamps along its streets (the designer, 2026-11-27: "Towndemo to be dusk and also have some lights on the street").
	ok(Campaign.time_of_day == Light.Hour.DUSK, "dusk", "%d" % Campaign.time_of_day)
	# The designer placed them again by hand (2026-12-03): more of them, some on the houses' walls, so only that they are lit.
	var lamps := scene.find_children("*", "LightSource", true, false)
	var astray := []
	for lamp in lamps:
		if not lamp.lit or scene._tile_map.get_cell_tile_data(0, tile_of(scene, lamp)) == null:
			astray.append("%s %s lit %s" % [lamp.name, tile_of(scene, lamp), lamp.lit])
	ok(lamps.size() >= 13 and astray.is_empty(), "lamps lit along the streets, each on the map", "%d %s" % [lamps.size(), astray])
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
	var roofed := range(rooms.size()).filter(func(i): return i != path)
	ok(roofed.all(func(i): return rooms[i].roof is DepthPiece and rooms[i].roof.kind == DepthPiece.Kind.ROOF and rooms[i].roof.is_inside_tree()),
		"a roof over every room (a placeholder where the map has none)")
	ok(path >= 0 and rooms[path].roof == null, "but the path a breakable wall hides: no roof over it (What a wall hides)")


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


## What a breakable wall hides is nothing while it stands (the designer, 2026-12-03: "no roof or anything like that to be there,
## instead to be like nothing actually is there (but the broken wall should of course be visible)"). With the light shown, so the
## map makes its 2.5D view as in a window.
func nothing_behind_the_wall():
	log_line("======== nothing behind the cracked wall ========")
	LightView.plays_headless = true
	LightView.sky_ease_seconds = 0.0
	var scene := await open_map(TOWN)
	var hidden: HiddenPlaces = scene.find_children("*", "HiddenPlaces", true, false)[0]
	var view: DepthView = scene.depth_view
	var wall: BreakableWall = null
	for each in scene.walls():
		if each.name == "CrackedWall":
			wall = each
	ok(view != null and wall != null and not wall.broken, "the map's 2.5D view, and the cracked wall standing")
	if view == null or wall == null:
		LightView.plays_headless = false
		await close(scene)
		return
	# Something standing in there - a wall is never hidden for not being seen, only where nothing is.
	var map := scene.get_node("Map")
	var stand_in := BreakableWall.new()
	stand_in.position = map.to_local(scene._tile_map.to_global(scene._tile_map.map_to_local(Vector2i(33, 21))))
	map.add_child(stand_in)
	await settle(1)
	hidden._gather_things()
	scene.party.teleport(scene._tile_map.to_global(scene._tile_map.map_to_local(Vector2i(34, 13))))
	hidden.look([Vector2i(34, 13), Vector2i(34, 14)])
	var path := hidden.room_at(Vector2i(34, 20))
	ok(path >= 0 and hidden.rooms()[path].roof == null, "no roof over the path behind it")
	var behind := [Vector2i(34, 16), Vector2i(34, 23), Vector2i(33, 21), Vector2i(35, 20), Vector2i(33, 17), Vector2i(36, 19)]
	ok(behind.all(func(tile): return hidden.nothing_at(tile) and not hidden.seen(tile)),
		"nothing there: the path it hides, the room the path is, that room's own walls", "%s" % [behind.filter(func(tile): return not hidden.nothing_at(tile))])
	ok(behind.all(func(tile): return hidden.darkness_at(tile) == 1.0 and hidden.nothing_drawn_at(tile)),
		"drawn as the map's background, whole, with no soft edge for the ground to show through")
	ok(not hidden.nothing_at(Vector2i(34, 15)) and wall.visible and not hidden.hiding(wall), "the cracked wall itself shows")
	ok(not hidden.nothing_at(Vector2i(33, 15)) and not hidden.nothing_at(Vector2i(35, 15)) and hidden.in_sight(Vector2i(33, 15))
		and not hidden.nothing_drawn_at(Vector2i(33, 15)) and hidden.darkness_at(Vector2i(33, 15)) == 0.0, "and the street's wall beside it")
	ok(not view.lifts().has(Vector2i(33, 17)) and not view.lifts().has(Vector2i(34, 23)) and view.lifts().has(Vector2i(33, 15)),
		"nothing of it stands up in 2.5D")
	var face := Depth.face_under(view.lifts(), Vector2i(33, 15))
	ok(face > 0.0 and face == Depth.face_under(view.lifts(), Vector2i(29, 15)),
		"the street's wall shows its face over it, as it does where the map ends", "%.0f" % face)
	hidden.keep_out_of_sight()
	ok(not stand_in.visible and hidden.hiding(stand_in), "a wall standing in there: not drawn either")
	scene.break_wall(wall)
	hidden.look([Vector2i(34, 13), Vector2i(34, 14)])
	ok(not behind.any(func(tile): return hidden.nothing_at(tile) or hidden.nothing_drawn_at(tile)), "broken: something there after all")
	ok(wall.hidden_tiles().all(func(tile): return hidden.seen(tile)), "the path behind it seen at once")
	ok(view.lifts().has(Vector2i(33, 17)) and view.lifts().has(Vector2i(34, 23)) and Depth.face_under(view.lifts(), Vector2i(33, 15)) == 0.0,
		"its walls stand in 2.5D, the street's wall meeting them")
	ok(stand_in.visible and not hidden.hiding(stand_in), "the wall standing in there, drawn")
	ok(hidden.rooms()[path].roof == null and not scene.find_children("*", "DepthPiece", true, false).any(
		func(piece): return piece.kind == DepthPiece.Kind.ROOF and piece.ground_in_world().has_point(scene._tile_map.to_global(scene._tile_map.map_to_local(Vector2i(34, 20))))),
		"and no roof over it now either")
	stand_in.queue_free()
	LightView.plays_headless = false
	LightView.sky_ease_seconds = 2.5
	await close(scene)
	log_line("")


## How the dark over what has not been seen looks (HiddenPlaces "The look of the dark", DarkLook; the designer, 2026-12-04: all seven
## proposals of that day built, the memory "mostly experimental"): by the place and the hour, the weather over it, a grain that
## drifts, an edge with a character, cold and heat, a look of the map's own or a part's, and the memory, off unless asked for.
func the_dark_fits_the_place():
	log_line("======== the dark fits the place ========")
	var dark = load("res://exploration/DarkLook.gd")
	var outdoors := func(minute: int, weather: String) -> Dictionary:
		var sky := Light.sky(Light.Ambient.OUTDOORS, minute, 1, weather)
		return dark.of(dark.Look.AUTOMATIC, Light.Ambient.OUTDOORS, dark.Feels.AUTOMATIC, sky, Light.ground(minute, weather, weather, 3), Vector2i(1, 0))
	var noon: Dictionary = outdoors.call(720, "clear")
	var golden: Dictionary = outdoors.call(Light.hour_start(Light.Hour.DUSK), "clear")
	var dusk: Dictionary = outdoors.call(1110, "clear")
	var night: Dictionary = outdoors.call(0, "clear")
	ok(noon.deep.get_luminance() > 0.4 and noon.lamp_edge == 0.0, "by day under the open sky, a pale haze, and no lamp's warmth at its edge",
		"%s" % noon.deep)
	ok(golden.deep.get_luminance() < noon.deep.get_luminance() * 0.7 and golden.deep.r > golden.deep.b,
		"from dusk's first minute, darker and warmer than by day", "%s" % golden.deep)
	ok(dusk.deep.r > dusk.deep.b and dusk.deep.r > dusk.deep.g and dusk.deep.get_luminance() < 0.25, "deeper into dusk, plum", "%s" % dusk.deep)
	ok(night.deep.b > night.deep.r and night.deep.get_luminance() < 0.07 and night.lamp_edge > 0.5, "at night, blue-black, warm where a lamp meets it",
		"%s" % night.deep)
	var sand: Dictionary = outdoors.call(720, "sandstorm")
	ok(sand.deep.r > sand.deep.g and sand.deep.g > sand.deep.b and sand.grain >= 0.5 and sand.tear > 0.5 and sand.stretch > 3.0
		and sand.speed > 100.0 and sand.way.is_equal_approx(Vector2.RIGHT), "a sandstorm: ochre, its grain streaming downwind, its edge torn",
		"%s grain %.2f tear %.2f speed %.0f" % [sand.deep, sand.grain, sand.tear, sand.speed])
	var fog: Dictionary = dark.of(dark.Look.FOG, Light.Ambient.OUTDOORS, dark.Feels.AUTOMATIC, Light.sky(Light.Ambient.OUTDOORS, 720, 1, "clear"),
		Light.NOTHING_LYING, Vector2i.RIGHT)
	ok(fog.breathe > 0.5 and fog.deep.get_luminance() > 0.5, "the Fog look: pale and billowing", "%s" % fog.deep)
	var blizzard: Dictionary = outdoors.call(720, "blizzard")
	ok(blizzard.deep.b >= blizzard.deep.r and blizzard.rim_amount > 0.0 and blizzard.glints > 0.0 and blizzard.tear > 0.0,
		"a blizzard: white, frosted at the edge, torn by the wind", "%s" % blizzard.deep)
	ok(outdoors.call(720, "heat").shimmer > 0.5, "the heat: its edge wavers")
	var cave: Dictionary = dark.of(dark.Look.AUTOMATIC, Light.Ambient.UNDERGROUND, dark.Feels.AUTOMATIC, {}, {}, Vector2i.RIGHT)
	ok(cave.deep.b > cave.deep.r and cave.rim_amount > 0.0 and cave.glints > 0.0 and cave.floor_mist > 0.0 and cave.speed == 0.0
		and cave.grain > 0.0 and cave.lamp_edge > 0.5, "underground: cold slate, its rock still, frost, glints and mist at its edge, a torch's warmth",
		"%s" % cave.deep)
	var lava: Dictionary = dark.of(dark.Look.AUTOMATIC, Light.Ambient.UNDERGROUND, dark.Feels.WARM, {}, {}, Vector2i.RIGHT)
	ok(lava.deep.r > lava.deep.b and lava.glints == 0.0 and lava.shimmer > 0.0, "a cave told it is warm: embers, the air wavering, no frost")
	var inside: Dictionary = dark.of(dark.Look.AUTOMATIC, Light.Ambient.INTERIOR, dark.Feels.AUTOMATIC, {}, {}, Vector2i.RIGHT)
	ok(inside.deep.r > inside.deep.b and inside.rim_amount == 0.0 and inside.lamp_edge > 0.5 and inside.grain > 0.0,
		"indoors: warm brown-black, dust drifting, a lamp's warmth", "%s" % inside.deep)
	ok(dark.of(dark.Look.AUTOMATIC, Light.Ambient.INTERIOR, dark.Feels.COLD, {}, {}, Vector2i.RIGHT).rim_amount > 0.0, "indoors told it is cold: frost")
	var plain: Dictionary = dark.plain(Color(0, 0, 0.02, 0.93), Color(0, 0, 0.03, 0.42))
	ok(plain.grain == 0.0 and plain.deep.is_equal_approx(Color(0, 0, 0.02, 1.0)), "Plain: one colour, as before")

	# On the town, at dusk.
	LightView.sky_ease_seconds = 0.0
	var scene := await open_map(TOWN)
	var hidden: HiddenPlaces = scene.find_children("*", "HiddenPlaces", true, false)[0]
	await settle(3)
	ok(hidden.z_index > ExplorationParty.PARTY_Z_TOP and hidden.z_index < LightView.SKY_Z and not hidden.z_as_relative,
		"the dark over every figure and roof, under the weather", "%d, the sky %d" % [hidden.z_index, LightView.SKY_Z])
	hidden.weather_falls_over_it = false
	ok(hidden.z_index > LightView.SKY_Z + 1, "with Weather Falls Over It off, over the weather and the pieces at the view's edge too")
	hidden.weather_falls_over_it = true
	var slots: Array = hidden.dark_slots()
	ok(slots.size() == 1 and slots[0].ambient == Light.Ambient.OUTDOORS and slots[0].look == dark.Look.AUTOMATIC, "the town: one look, the open sky's",
		"%s" % [slots])
	var street := Vector2i(10, 12)
	var here: Dictionary = hidden.dark_look_at(street)
	ok(here.deep.r > here.deep.b and here.deep.get_luminance() < noon.deep.get_luminance(), "at the town's dusk, warm and darker than by day",
		"%s" % here.deep)
	var material: ShaderMaterial = hidden.material
	var given: PackedVector4Array = material.get_shader_parameter("deep")
	ok(given.size() == 4 and is_equal_approx(given[0].x, here.deep.r) and is_equal_approx(given[0].z, here.deep.b),
		"and that is what the shader is given", "%s" % [given])
	var flowed: float = (material.get_shader_parameter("way") as PackedVector4Array)[0].z
	await settle(10)
	ok((material.get_shader_parameter("way") as PackedVector4Array)[0].z != flowed, "its grain drifts")
	Campaign.set_weather("sandstorm")
	await get_tree().create_timer(HiddenPlaces.LOOK_EVERY + 0.3).timeout
	here = hidden.dark_look_at(street)
	ok(here.tear > 0.5 and here.deep.b < here.deep.r * 0.6, "a sandstorm comes: the dark turns to it", "%s tear %.2f" % [here.deep, here.tear])
	Campaign.set_weather()
	# A cave in the town: an ambient area underground is a look of its own, cold by itself; told a look, it takes that.
	var region: Rect2i = scene._tile_map.get_used_rect()
	var cave_tile := region.position + Vector2i(1, 1)
	var area := AmbientArea.new()
	area.ambient = Light.Ambient.UNDERGROUND
	area.size_tiles = Vector2i(3, 3)
	hidden.get_parent().add_child(area)
	area.global_position = scene._tile_map.to_global(scene._tile_map.map_to_local(cave_tile) - Vector2(Grid.TILE_SIZE, Grid.TILE_SIZE) * 0.5)
	hidden.dark_look = 0
	await settle(2)
	ok(hidden.dark_slots().size() == 2 and hidden.slot_at(cave_tile + Vector2i(1, 1)) == 1 and hidden.slot_at(street) == 0,
		"an underground area: a look of its own", "%s" % [hidden.dark_slots()])
	ok(hidden.dark_look_at(cave_tile).glints > 0.0 and hidden.dark_look_at(street).glints == 0.0, "cold by itself, the street not")
	ok(hidden.slot_drawn_at(cave_tile) == 1 and hidden.slot_drawn_at(street) == 0 and material.get_shader_parameter("kinds") != null,
		"and the shader is told which tile takes which", "%d, %d" % [hidden.slot_drawn_at(cave_tile), hidden.slot_drawn_at(street)])
	area.dark_look = dark.Look.WARM_INTERIOR
	hidden.dark_look = 0
	await settle(2)
	var told: Dictionary = hidden.dark_look_at(cave_tile)
	ok(told.deep.r > told.deep.b and told.glints == 0.0, "told Warm Interior, it takes that", "%s" % told.deep)
	area.queue_free()
	await settle(1)
	hidden.dark_look = dark.Look.PLAIN
	await settle(2)
	ok(hidden.dark_look_at(street).grain == 0.0 and hidden.dark_slots().size() == 1, "the map told Plain: one colour, as before")
	hidden.dark_look = 0
	await settle(2)
	# The switches, and the memory (experimental), off unless asked for.
	hidden.it_moves = false
	hidden.cold_and_heat = false
	await settle(2)
	ok(material.get_shader_parameter("moving") == 0.0 and material.get_shader_parameter("weathered") == 0.0
		and material.get_shader_parameter("edged") == 1.0, "each part a switch of its own")
	hidden.it_moves = true
	hidden.cold_and_heat = true
	ok(not hidden.reads_the_screen() and not String(material.shader.code).contains("#define MEMORY"), "the memory: off unless asked for")
	hidden.remembered_as_memory = true
	await settle(2)
	var copy := hidden.get_node_or_null("ScreenForMemory") as BackBufferCopy
	ok(hidden.reads_the_screen() and copy != null and copy.show_behind_parent and copy.copy_mode == BackBufferCopy.COPY_MODE_VIEWPORT
		and is_equal_approx((material.get_shader_parameter("memory") as PackedVector4Array)[0].w, HiddenPlaces.MEMORY_AMOUNT),
		"on: a copy of the screen made just before the dark, which reads it")
	hidden.remembered_as_memory = false
	await settle(2)
	ok(not hidden.reads_the_screen() and not copy.visible and (material.get_shader_parameter("memory") as PackedVector4Array)[0].w == 0.0,
		"and off again")
	LightView.sky_ease_seconds = 2.5
	await close(scene)
	log_line("")


## Lamps hung on walls (LightSource "On a wall"; the designer, 2026-12-03: placed on wall tiles, they were drawn on the ground behind
## the wall's face, and lit both sides of it).
func lamps_on_the_walls():
	log_line("======== lamps on the walls ========")
	LightView.plays_headless = true
	LightView.sky_ease_seconds = 0.0
	var scene := await open_map(TOWN)
	await settle(2)
	var tm: TileMap = scene._tile_map
	var tile := float(Grid.TILE_SIZE)
	var view: DepthView = scene.depth_view
	var lamps := scene.find_children("*", "LightSource", true, false)
	var on_walls := lamps.filter(func(lamp): return lamp.on_the_wall)
	ok(on_walls.size() == 14 and on_walls.all(func(lamp): return not lamp.hang_on(tm).is_empty() and lamp.flame_drawn_at() != null),
		"the designer's fourteen lamps on walls, each hanging on its wall", "%d" % on_walls.size())
	var by_name := {}
	for lamp in lamps:
		by_name[String(lamp.name)] = lamp
	var told := {"StreetLamp_18_12": LightSource.WallSide.SOUTH, "StreetLamp_18_15": LightSource.WallSide.SOUTH,
		"StreetLamp_18_16": LightSource.WallSide.SOUTH, "StreetLamp_18_14": LightSource.WallSide.NORTH, "StreetLamp_18_18": LightSource.WallSide.NORTH}
	var hidden: HiddenPlaces = scene.find_children("*", "HiddenPlaces", true, false)[0]
	ok(told.keys().all(func(key): return by_name[key].hang_on(tm).side == told[key]), "those told a side hang on it")
	ok(on_walls.all(func(lamp): return hidden.room_at(lamp.hang_on(tm).from) == -1), "every one of them facing the street, none into a house")
	# South: on the face, seen.
	var south: LightSource = by_name["StreetLamp_18_16"]
	var hang: Dictionary = south.hang_on(tm)
	var wall_middle: Vector2 = tm.to_global(tm.map_to_local(Vector2i(30, 10)))
	var flame: Vector2 = south.flame_drawn_at()
	ok(hang.wall == Vector2i(30, 10) and hang.from == Vector2i(30, 11), "a lamp on a house's wall at 30,10, hanging on its south face over the street")
	ok(is_equal_approx(flame.y, wall_middle.y + tile * 0.5 - south.height_on_wall) and absf(flame.x - wall_middle.x) < tile * 0.5,
		"its flame up the face, as high as it is told above the wall's foot", "%s" % flame)
	var row_z := Depth.z_at(wall_middle.y - tile * 0.5, view._top) if view != null else 0
	ok(view != null and south.wall_flame().z_index > row_z and not south.wall_flame().z_as_relative,
		"drawn over the wall, not under it", "%s over %d" % [south.wall_flame().z_index if south.wall_flame() else -1, row_z])
	var source: Dictionary = south.source_now(tm, Campaign.time_of_day)
	ok(source.tile == Vector2i(30, 11) and source.has("point") and source.point.y > tm.map_to_local(Vector2i(30, 10)).y + tile * 0.5,
		"it lights the rules from the street, its light seen just out from the wall")
	var entries: Array = scene.light_view._lights.filter(func(each): return each.source.get("node") == south) if scene.light_view != null else []
	var entry = entries[0] if not entries.is_empty() else null
	ok(entry != null and scene.light_view.to_global(entry.at).distance_to(tm.to_global(hang.light)) < 1.0, "the light that is seen, there",
		"%d lights; %s want %s" % [scene.light_view._lights.size() if scene.light_view != null else -1,
		scene.light_view.to_global(entry.at) if entry != null else "none", tm.to_global(hang.light)])
	# By the rules: the street lit, the house behind the wall not.
	var sight := StealthSight.new(tm)
	var alone := LightMap.new()
	alone.rebuild(Light.Level.DARK, [], [source], [], sight.stops_sight)
	ok(alone.level_at(Vector2i(30, 11)) != Light.Level.DARK and alone.level_at(Vector2i(30, 12)) != Light.Level.DARK
		and alone.level_at(Vector2i(30, 9)) == Light.Level.DARK and alone.level_at(Vector2i(29, 9)) == Light.Level.DARK,
		"the street lit, the house behind its wall not")
	south.on_the_wall = false
	var standing: Dictionary = south.source_now(tm, Campaign.time_of_day)
	alone.rebuild(Light.Level.DARK, [], [standing], [], sight.stops_sight)
	ok(standing.tile == Vector2i(30, 10) and not standing.has("point") and alone.level_at(Vector2i(30, 9)) != Light.Level.DARK,
		"not on the wall, as before: from inside the wall, the house lit through it")
	south.on_the_wall = true
	# North: over the far edge of the top, out from it.
	var north: LightSource = by_name["StreetLamp_43_11"]
	hang = north.hang_on(tm)
	var top_edge: float = tm.to_global(tm.map_to_local(Vector2i(41, 15))).y - tile * 0.5 - Depth.lift_at(tm, Vector2i(41, 15))
	ok(hang.side == LightSource.WallSide.NORTH and hang.from == Vector2i(41, 14) and north.flame_drawn_at().y < top_edge,
		"on the street's wall at 41,15, the street to its north: over the far edge of the wall's top", "%s %.0f" % [north.flame_drawn_at(), top_edge])
	# East: out from the wall's side.
	var east: LightSource = by_name["StreetLamp_3_m5"]
	hang = east.hang_on(tm)
	ok(hang.side == LightSource.WallSide.EAST and hang.from == Vector2i(1, -7)
		and east.flame_drawn_at().x > tm.to_global(tm.map_to_local(Vector2i(0, -7))).x + tile * 0.5,
		"on a wall the street runs beside: out from its side")
	var aimed = OutsideMoves._light_to_shoot(scene, Vector2i(30, 11))
	ok(aimed == south, "a shot at the tile it lights puts it out", "%s" % [aimed.name if aimed != null else "nothing"])
	# Told what cannot be: a side with no open ground, and not on a wall.
	var test_lamp := LightSource.new()
	test_lamp.on_the_wall = true
	test_lamp.wall_side = LightSource.WallSide.SOUTH
	test_lamp.position = scene.get_node("Map").to_local(tm.to_global(tm.map_to_local(Vector2i(45, 15))))
	scene.get_node("Map").add_child(test_lamp)
	hang = test_lamp.hang_on(tm)
	var warned := test_lamp._get_configuration_warnings()
	ok(hang.side == LightSource.WallSide.NORTH and hang.fell_back and warned.size() == 1 and "no open ground to the south" in warned[0],
		"told south on a wall with nothing south of it: north instead, and the editor says so", "%s" % [warned])
	test_lamp.position = scene.get_node("Map").to_local(tm.to_global(tm.map_to_local(Vector2i(45, 14))))
	warned = test_lamp._get_configuration_warnings()
	ok(test_lamp.hang_on(tm).is_empty() and test_lamp.light_tile(tm) == Vector2i(45, 14) and warned.size() == 1 and "not on a wall tile" in warned[0],
		"on open ground: it stands as any lamp does, and the editor says why")
	test_lamp.queue_free()
	# In a fight: among the figures, sorted by where it hangs.
	var layer := Node2D.new()
	layer.y_sort_enabled = true
	scene.add_child(layer)
	var fight_view := DepthView.new()
	tm.add_child(fight_view)
	fight_view.start(tm, layer)
	await settle(2)
	var in_fight := south.wall_flame()
	ok(in_fight != null and in_fight.get_parent() == layer and in_fight.z_index == 1
		and is_equal_approx(in_fight.global_position.y, wall_middle.y + tile * 0.5 + 1.0)
		and south.flame_drawn_at().distance_to(flame) < 1.0, "in a fight: in the figures' layer, sorted at the wall's foot, drawn where it was")
	fight_view.queue_free()
	LightView.plays_headless = false
	LightView.sky_ease_seconds = 2.5
	await close(scene)
	log_line("")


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
	ok(door.portrait().resource_path.ends_with("door_icon.png") and door.map_still().resource_path.ends_with("door_sheet.png"),
		"here, the door's pictures")
	Release.pretend = true
	# Any picture of mine still on the list is the plain stand-in there; the door was, until the designer's door replaced it (2026-12-11).
	ok(Release.GENERATED_PICTURES.all(func(path): return Release.picture(load(path)).resource_path == Release.STAND_IN_PICTURE),
		"in the public build, the plain stand-in in place of any of mine", "%d left" % Release.GENERATED_PICTURES.size())
	ok(door.portrait().resource_path.ends_with("door_icon.png") and door.map_still().resource_path.ends_with("door_sheet.png"),
		"  the door the designer's now, as it is")
	var cyrus: CombatantDefinition = CombatantDatabase.combatants.get("cyrus")
	ok(cyrus.portrait() == null or cyrus.portrait().resource_path != Release.STAND_IN_PICTURE, "the designer's own pictures as they are")
	ok(tree.map_still().resource_path.ends_with("sacred_tree_sheet.png") and CombatantDatabase.combatants["rotten_fruit"].portrait().resource_path.ends_with("rotten_fruit_icon.png"),
		"  the Sacred Tree and the Rotten Fruit among them (the designer's, 2026-12-11)")
	Release.pretend = false
