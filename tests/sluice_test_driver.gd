extends "res://FieldHarness.gd"
## Water a lever lets out, further (the designer, 2026-12-10, of docs/proposals_2026-12-04_elements.md "The drain, further": "i like all,
## but make 1, 2, 8 and 9 a choice"): what it hid, where it goes, the lever in a fight, guards who hear it, the view going there, the
## wet floor, the line on the walls, things carried along and the grate. SluiceKeeper on a map, FightSluices in a fight. How the water
## looks as it goes is `mapelements`.

const STAGE := "res://maps/stealth_stages/elements.tscn"
const DRAINED := "elements_cistern_drained"
const WATER_ATLAS := Vector2i(6, 0)
const PULLED := "test_lever"
var scene: ExplorationScene = null
var tiles: TileMap = null


func suite() -> String:
	return "sluice"


func run_sections():
	await on_a_map()
	await the_view_goes()
	await to_look_at()
	await leave_while_draining()
	await the_lever_in_a_fight()


func open_stage():
	Campaign.reset()
	Campaign.current_map = STAGE
	scene = load("res://scenes/exploration.tscn").instantiate()
	get_tree().root.add_child(scene)
	await settle(6)
	scene.end_blocking_interaction()
	tiles = scene._tile_map


func close_stage():
	scene.queue_free()
	MenuPause.clear(get_tree())
	LightView.plays_headless = false
	CameraController.moves_headless = false
	await settle()
	log_line("")


func here(tile: Vector2i) -> Vector2:
	return tiles.to_global(tiles.map_to_local(tile))


func sluice_called(called: String) -> Sluice:
	return tiles.get_parent().get_node(called)


func thing(called: String) -> Node2D:
	return scene.get_node(ExplorationScene.MAP_NODE).find_child(called, true, false)


func on_a_map():
	log_line("======== on a map ========")
	await open_stage()
	var cistern := sluice_called("Sluice")
	var low := sluice_called("LowRoom")
	var watch: StealthWatch = scene.stealth
	var box = thing("SunkenBox")
	var watchman: Guard = thing("Watchman")
	ok(not cistern.dry and low.dry and low.is_fed(), "the cistern full, and the room its water goes to dry")
	ok(Combat.water_on(tiles, Vector2i(12, 20)) == Combat.Water.NONE and scene.is_walkable(here(Vector2i(12, 20))), "painted as water, that room is floor until then")
	ok(box.has_meta(Sluice.UNDER) and not box.visible and not box.is_available(), "what is under the water is neither seen nor used")
	box.visible = true
	scene.sluices._process(0.1)
	ok(not box.visible, "whatever else would show it")
	ok(Campaign.map_levers.size() == 1 and Campaign.map_levers[0].tile == Vector2i(24, 18) and Campaign.map_levers[0].flag == DRAINED,
		"its lever is noted, for a fight on this ground", str(Campaign.map_levers))
	ok(scene.elements.record().fire.has(Vector2i(12, 20)), "a fire burns in the low room")
	var post: Vector2 = watchman._post
	ok(watch.tile_of(post) == Vector2i(16, 21), "and a guard stands in it")
	# The lever pulled.
	var lever = thing("Lever")
	MapFeel.heard.clear()
	lever.use(scene)
	scene.turn_sluice(cistern)
	ok(cistern.dry and not low.dry, "pulled, the one empties and the other floods")
	ok(MapFeel.heard.get(&"lever", 0) == 1 and MapFeel.heard.get(&"sluice", 0) >= 2, "the lever is heard, and the water", str(MapFeel.heard))
	ok(not box.has_meta(Sluice.UNDER) and box.visible and box.is_available(), "what was under it is there to see and to use")
	ok(not scene.elements.record().fire.has(Vector2i(12, 20)), "the fire it came up under is out")
	ok(Combat.water_on(tiles, Vector2i(12, 20)) == Combat.Water.SHALLOW, "water there now")
	ok(low.turned_by() == DRAINED and not low.starts_full(), "turned by the same lever")
	ok(scene.sluices.pool_of(low).has(watch.tile_of(post)) and not scene.sluices.pool_of(low).has(watch.tile_of(watchman._post)),
		"the guard's post is on dry ground", str(watch.tile_of(watchman._post)))
	ok(scene.sluices._dry_marks.has(cistern), "the pool gone dry is out of place, for a guard to come and look at")
	# The floor it left.
	var bare := Vector2i(30, 18)
	ok(scene.elements.wet_floor_at(bare), "the floor it left is wet")
	ok(is_equal_approx(scene.elements.wet_share([bare]), 1.0), "through and through")
	ok(scene.elements._any_water(), "enough for a move of ice to be let go at it")
	scene.elements._catch(bare, 0, 4)
	ok(int(scene.elements.record().fire[bare].left) == 2, "fire on it burns half as long", str(scene.elements.record().fire[bare]))
	scene.elements.record().fire.erase(bare)
	scene.elements.record().ice[bare] = 3
	ok(not scene.elements.wet_floor_at(bare) and scene.is_walkable(here(bare)), "frozen over it is ice, walked on as before")
	scene.elements.record().ice.clear()
	for i in MapElements.WET_BEATS - 1:
		scene.elements.beat()
	ok(scene.elements.wet_floor_at(bare), "wet for fifty seconds")
	scene.elements.beat()
	ok(not scene.elements.wet_floor_at(bare) and scene.elements._wet().is_empty(), "and dry after a minute")
	# Back again.
	lever.use(scene)
	ok(not Campaign.flag(DRAINED), "the lever pulled again takes the flag off")
	scene.turn_sluice(cistern)
	ok(not cistern.dry and low.dry and not box.visible and not box.is_available(), "the water is back over what it hides, and gone from the low room")
	ok(watchman._post == post, "where the guard stands again")
	ok(scene.sluices._dry_marks.is_empty(), "and nothing is out of place")
	await close_stage()


func the_view_goes():
	log_line("======== the view goes there ========")
	CameraController.moves_headless = true
	await open_stage()
	# Far from both: the yard.
	var cistern := sluice_called("Sluice")
	Campaign.set_flag(DRAINED)
	scene.turn_sluice(cistern)
	ok(scene.watching_water() and scene.is_holding(), "out of sight, it is gone to see, and everybody is held")
	ok(scene.sluices._looks.size() == 2, "then where it comes up again")
	var aim: Vector2 = scene.sluices._looks[0].at
	var began: float = scene.camera.position.distance_to(aim)
	for i in 10:
		scene.sluices.steers_the_view(0.1)
	ok(scene.camera.position.distance_to(aim) < began * 0.3, "the view is on its way")
	var press := InputEventAction.new()
	press.action = "interact"
	press.pressed = true
	scene._unhandled_input(press)
	ok(not scene.watching_water() and not scene.is_holding(), "any press comes back")
	ok(scene._gliding_back > 0.0, "gliding")
	for i in 40:
		scene._glide_camera(0.1)
	ok(not scene._camera_gliding(), "to whoever leads")
	var middle: Vector2 = scene.camera.get_screen_center_position()
	ok(scene.sluices.in_view(middle) and not scene.sluices.in_view(middle + Vector2(100000, 0)), "what is in view already needs no going to")
	await close_stage()


func to_look_at():
	log_line("======== what it leaves to look at ========")
	LightView.plays_headless = true
	await open_stage()
	var cistern := sluice_called("Sluice")
	var bed = scene.sluices.beds.get(cistern)
	ok(bed != null and bed.get_parent() == tiles and bed.afloat != null, "the cistern has a bed, and things on its water")
	ok(bed._things.size() == 8 and bed._fish.size() == 2, "as many as it was told")
	ok(scene.sluices.beds[sluice_called("LowRoom")].afloat == null, "the one with none ticked has none")
	ok(is_equal_approx(cistern.line_shown, 0.0) and cistern.stained, "full, the line on the walls is under water")
	var rows: Array = scene.depth_view._stained_rows.keys()
	ok(not rows.is_empty(), "the walls over it will show one")
	Campaign.set_flag(DRAINED)
	scene.turn_sluice(cistern)
	var water = scene.sluices.waters[cistern]
	for i in 20:
		water._process(0.1)
		bed._process(0.1)
	ok(cistern.line_shown > 0.1 and cistern.line_shown < 0.95, "uncovered as it goes", str(cistern.line_shown))
	var box = thing("SunkenBox")
	var early: bool = box.visible
	for i in 40:
		water._process(0.1)
		bed._process(0.1)
	ok(not early and box.visible, "what was under it seen only once the water has left it")
	ok(is_equal_approx(cistern.line_shown, 1.0) and bed._gurgled, "all of it at the end, the last going down the grate")
	await close_stage()


func leave_while_draining():
	LightView.plays_headless = true
	CameraController.moves_headless = true
	await open_stage()
	var cistern := sluice_called("Sluice")
	Campaign.set_flag(DRAINED)
	scene.turn_sluice(cistern)
	for i in 20:
		scene.sluices.waters[cistern]._process(0.1)
	ok(cistern.line_shown > 0.1 and cistern.line_shown < 0.95, "leave while the water falls")
	var sent := Campaign.net_state()
	await close_stage()
	Campaign.reset()
	Campaign.apply(sent)
	scene = load("res://scenes/exploration.tscn").instantiate()
	get_tree().root.add_child(scene)
	await settle(6)
	tiles = scene._tile_map
	ok(thing("SunkenBox").visible and not scene.watching_water() and not scene.is_holding(), "joining from the host state shows the drained bed and releases the view")
	await close_stage()


func round_goes_by():
	combat.round_number += 1
	combat.sluices.round_begins()


func the_lever_in_a_fight():
	log_line("======== the lever, in a fight ========")
	await open_fight()
	lay_the_field()
	Campaign.clear_flag(PULLED)
	# Five by five: shallow all round, deep in the middle.
	var pool := []
	for y in 5:
		for x in range(8, 13):
			pool.append(spot(x, y))
			var deep := x > 8 and x < 12 and y > 0 and y < 4
			tile_map.set_cell(0, spot(x, y), 0, WATER_ATLAS, 0 if deep else 1)
			controller.retile(spot(x, y))
	var gate := Sluice.new()
	gate.flag = PULLED
	gate.size_tiles = Vector2i(5, 5)
	tile_map.add_child(gate)
	gate.position = tile_map.map_to_local(spot(8, 0))
	combat._begin_water(tile_map, tile_map)
	var puller := who("enfina")
	ok(not combat.secondary_grants(puller).has("pull_lever"), "with no lever in the fight, nobody has Pull Lever")
	combat.sluices.levers[spot(3, 2)] = PULLED
	var skill: SkillDefinition = SkillDatabase.skills["pull_lever"]
	put(puller, spot(6, 2))
	ok(combat.secondary_grants(puller).has("pull_lever") and skill.is_secondary, "with one, everybody of the party has it, a secondary action")
	ok(not combat.secondary_grants(foes()[0]).has("pull_lever"), "and nobody of the other side")
	ok(combat.wasted_on(puller, skill) == "Walk next to the lever first", "greyed until they are beside it", combat.wasted_on(puller, skill))
	ok(combat.ground_said(spot(3, 2)).any(func(one): return one.title == "Lever"), "pointed at, the lever says what it is")
	put(puller, spot(4, 1))
	ok(combat.wasted_on(puller, skill) == "", "beside it, corners too, they may")
	var wader: Dictionary = foes()[0]
	var other: Dictionary = foes()[1]
	put(wader, spot(12, 2))
	put(other, spot(8, 4))
	for foe in [wader, other]:
		foe.movement_class = 0
	give_turn(puller)
	await combat.use_skill("pull_lever", puller, puller.position, false, true)
	ok(Campaign.flag(PULLED) and puller.secondary_used_this_turn and not puller.skill_used_this_turn, "pulled, for the secondary action")
	ok(combat.sluices.going.size() == 1 and combat.water_at(spot(8, 0)) == Combat.Water.SHALLOW, "nothing goes before the next round")
	var next: Dictionary = combat.sluices.next_to_change()
	ok(next.dries.size() == 13 and next.dries.has(spot(8, 0)) and not next.dries.has(spot(10, 2)), "half of it will, the edges first", "%d tiles" % next.dries.size())
	ok(combat.ground_said(spot(8, 0)).any(func(one): return one.title == "The water"), "which the ground says")
	ok(combat.wasted_on(puller, skill) == "The water is still going", "and nobody pulls it again meanwhile")
	round_goes_by()
	ok(combat.water_at(spot(8, 0)) == Combat.Water.NONE and combat.water_at(spot(10, 2)) == Combat.Water.DEEP, "the rim is gone, the middle still deep")
	ok(controller.is_tile_blocking(spot(10, 2), 0) and not controller.is_tile_blocking(spot(8, 0), 0), "nobody walks into that")
	ok(wader.position == spot(12, 2), "somebody at the deep's edge is drawn no further", str(wader.position - origin))
	ok(other.position == spot(8, 4), "nor into it corner on", str(other.position - origin))
	ok(combat.wet_floor_at(spot(8, 0)) and combat.ground_said(spot(8, 0)).any(func(one): return one.title == "Wet floor"), "the floor is wet where it was")
	ok(combat.fire_turns(4, [spot(8, 0)]) == 2, "fire on it burns half as long")
	combat._freeze_water_in(who("prometheus"), [spot(8, 0)])
	ok(combat.iced.has(spot(8, 0)) and combat.is_slippery(spot(8, 0)), "ice freezes it")
	var health: int = other.hp
	put(other, spot(8, 0))
	combat._thaw([spot(8, 0)])
	ok(other.alive and other.hp == health and other.position == spot(8, 0), "and nobody falls through it: it is only floor")
	round_goes_by()
	ok(pool.all(func(tile): return combat.water_at(tile) == Combat.Water.NONE and not controller.is_tile_blocking(tile, 0)), "a round later all of it is floor")
	ok(combat.sluices.going.is_empty() and combat.wasted_on(puller, skill) == "", "and the lever can be pulled again")
	for i in 3:
		round_goes_by()
	ok(not combat.wet_floor_at(spot(10, 2)), "three rounds on it is dry")
	# In again, with somebody in the middle.
	put(wader, spot(10, 2))
	put(other, spot(8, 2))
	puller.secondary_used_this_turn = false
	give_turn(puller)
	await combat.use_skill("pull_lever", puller, puller.position, false, true)
	ok(not Campaign.flag(PULLED) and combat.sluices.next_to_change().floods.has(spot(10, 2)), "pulled back, the middle floods first")
	round_goes_by()
	ok(wader.alive and combat.water_at(wader.position) != Combat.Water.DEEP and wader.position != spot(10, 2), "whoever stands there is carried off to dry ground", str(wader.position - origin))
	ok(combat._carries(wader, Combat.SOAKED), "soaked")
	ok(controller.is_tile_blocking(spot(10, 2), 0) and combat.water_at(spot(8, 0)) == Combat.Water.NONE, "deep there, dry still at the rim")
	round_goes_by()
	ok(combat.water_at(spot(8, 2)) == Combat.Water.SHALLOW and combat.in_water(other), "then all of it is water")
	ok(Combat.water_on(tile_map, spot(10, 2)) == Combat.Water.DEEP, "painted as it was")
	# Shallow all the way: drawn along.
	gate.free()
	bench()
	for tile in pool:
		tile_map.set_cell(0, tile, 0, WATER_ATLAS, 1)
		controller.retile(tile)
	gate = Sluice.new()
	gate.flag = PULLED
	gate.size_tiles = Vector2i(5, 5)
	tile_map.add_child(gate)
	gate.position = tile_map.map_to_local(spot(8, 0))
	combat._begin_water(tile_map, tile_map)
	combat.sluices.levers[spot(3, 2)] = PULLED
	put(puller, spot(4, 2))
	put(wader, spot(12, 2))
	put(other, spot(8, 0))
	for foe in [wader, other]:
		foe.status_effects = []
	combat.sluices.pull(puller)
	round_goes_by()
	ok(wader.position == spot(11, 2) and other.position == spot(9, 1), "whoever is wading is drawn a tile towards the drain", "%s %s" % [wader.position - origin, other.position - origin])
	round_goes_by()
	ok(wader.position == spot(10, 2) and other.position != spot(10, 2), "and another the round after, one to a tile", "%s %s" % [wader.position - origin, other.position - origin])
	ok(wader.alive and other.alive, "hurt by none of it")
	gate.free()
	await close_fight()
	log_line("")
