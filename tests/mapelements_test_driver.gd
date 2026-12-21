extends "res://FieldHarness.gd"
## What the elements do on a map with no fight on (exploration/MapElements.gd; the designer, 2026-12-10, of
## docs/proposals_2026-12-04_elements.md, 2.4 and 6: "Outside of combat, they can use Water Spike on a burning tile and extinguish it
## and any flames connected to it in an aoe of 3 tiles. Outside of combat, fire spreads every 10 seconds"; "6: I like them all do em"):
## fire that spreads and burns out, put out by water and by a guard; a lamp lit and doused; a pond frozen to walk on; a sensor
## stilled; wet prints after wading; deep snow that slows; and the map's fire and ice in a fight on its ground.

const DRY := [Vector2i(3, 2), 2]
const SHALLOW := [Vector2i(6, 0), 1]
const DEEP := [Vector2i(6, 0), 0]
var m := {}
var elements: MapElements = null


func suite() -> String:
	return "mapelements"


func run_sections():
	await fire()
	await water_and_wind()
	await ice()
	await lamps_and_sensors()
	await a_guard_sees_it()
	await prints()
	await snow()
	await saved()
	await the_stage()
	await wet_feet_seen()
	await water_goes_down()
	await falls_in()
	await ice_seen_to_go()
	await in_the_fight()


func open_ground(weather: String = "clear"):
	m = await open_map()
	Campaign.set_party(["alithia", "prometheus", "enfina", "cyrus"], 18)
	Campaign.calendar_minutes = 720
	Campaign.set_weather(weather, 3)
	Campaign.map_ambient = Light.Ambient.OUTDOORS
	elements = m.scene.elements
	origin = open_rect()


## The top-left of a 12 x 5 stretch of the map, laid with plain floor for the section.
func open_rect() -> Vector2i:
	var used: Rect2i = m.tile_map.get_used_rect()
	var from: Vector2i = used.position + Vector2i(2, 2)
	origin = from
	for y in 7:
		for x in 14:
			m.tile_map.set_cell(0, from + Vector2i(x - 1, y - 1), 0, Vector2i(3, 2), 0)
	read_again()
	return from


func read_again():
	m.scene._build_blocking()
	m.sight = StealthSight.new(m.tile_map)
	# Our temporary floor also replaces the walls cached when the map opened.
	m.scene._light_sight = m.sight
	for y in 7:
		for x in 14:
			Actors.refresh_tile(origin + Vector2i(x - 1, y - 1))
	elements.look_again()


func lay(tiles: Array, what: Array):
	for tile in tiles:
		m.tile_map.set_cell(0, tile, 0, what[0], what[1])
	read_again()


## A move of one element, made up: whatever `type`, over `radius`.
func move_of(type: int, radius: int = 0) -> SkillDefinition:
	var skill := SkillDefinition.new()
	skill.name = Damage.type_name(type)
	skill.max_range = 10
	skill.damage_type = type
	skill.aoe_radius = radius
	skill.effects = [] as Array[EffectDefinition]
	skill.deals_damage = true
	return skill


func fires() -> Dictionary:
	return elements.record().fire


func tiles_in(from_x: int, to_x: int, y: int) -> Array:
	var found := []
	for x in range(from_x, to_x + 1):
		found.append(spot(x, y))
	return found


func party_at(x: int, y: int):
	m.party.teleport(at(m, spot(x, y)))
	await settle()


func fire():
	log_line("======== fire spreads ========")
	await open_ground()
	ok(elements != null and fires().is_empty(), "a map has its elements, and nothing burning")
	ok(MapElements.SPREAD_SECONDS == 10.0, "a beat is the designer's ten seconds")
	var blaze: SkillDefinition = SkillDatabase.skills.wildfire
	ok(MapElements.elements_of(blaze) == [Damage.Type.FIRE] and MapElements.elements_of(ItemDatabase.item("wildfire_gate_nade")) == [Damage.Type.FIRE], "Wildfire and its Gate Nade both interact with the ground as Fire")
	ok(elements.does(blaze, [spot(2, 1)], spot(2, 1)).is_empty(), "fire on plain floor lights nothing")
	lay(tiles_in(2, 6, 1), DRY)
	ok(elements.could_do_something(blaze), "with dry ground about, a fire move has a use")
	var would: Dictionary = elements.does(blaze, [spot(2, 1)], spot(2, 1))
	ok(would.get("burns", []) == [spot(2, 1)], "aimed at dry ground, it would light it", MapElements.said(would))
	elements.lands("prometheus", blaze, [spot(2, 1)], spot(2, 1))
	ok(elements.burning(spot(2, 1)) and fires().size() == 1, "and it does")
	elements._beat = 0.05
	await wait(0.3)
	ok(elements.burning(spot(3, 1)) and not elements.burning(spot(4, 1)), "ten seconds on, what burns beside it has caught")
	elements.beat()
	ok(elements.burning(spot(4, 1)) and not elements.burning(spot(2, 1)), "and on it goes, the first burnt out")
	for i in 6:
		elements.beat()
	ok(fires().is_empty() and elements.record().burnt.size() == 5, "until there is nothing left", "%d burnt out" % elements.record().burnt.size())
	ok(elements.does(blaze, [spot(2, 1)], spot(2, 1)).is_empty(), "and it does not burn twice")
	# It hurts, and is seen by.
	elements._catch(spot(8, 3), 0, MapElements.FOREVER)
	elements._show()
	ok(not elements.lights().is_empty(), "a fire gives light")
	await party_at(8, 3)
	var before: int = Campaign.party_state.get("alithia", {}).get("hp", Campaign._full_health("alithia"))
	elements._burn_the_party()
	var after: int = Campaign.party_state.alithia.hp
	ok(after == before - roundi(Campaign._full_health("alithia") * MapElements.HURTS_SHARE), "whoever stands in it is burned", "%d to %d" % [before, after])
	for i in 30:
		elements._burn_the_party()
	ok(Campaign.party_state.alithia.hp == 1, "but never to nothing")
	for i in 5:
		elements.beat()
	ok(elements.burning(spot(8, 3)), "one that feeds itself goes on")
	# Rain.
	Campaign.set_weather("storm", 3)
	fires().clear()
	lay(tiles_in(2, 6, 3), DRY)
	elements._catch(spot(2, 3), 0)
	elements.beat()
	ok(fires().is_empty(), "rain puts one out twice as fast, and keeps the rest from catching", str(fires().keys()))
	await close_map(m)


func water_and_wind():
	log_line("======== Water Spike, and the wind ========")
	await open_ground()
	for x in range(1, 12):
		elements._catch(spot(x, 2), 0, MapElements.FOREVER)
	elements._catch(spot(3, 4), 0, MapElements.FOREVER)
	elements._show()
	var spike: SkillDefinition = SkillDatabase.skills["water_spike"]
	ok(MapElements.elements_of(spike) == [Damage.Type.WATER], "Water Spike is water")
	await party_at(2, 0)
	var aim := spot(5, 2)
	ok(OutsideMoves.refusal(m.scene, "alithia", "water_spike") == "", "with a fire burning it can be used, nobody about", OutsideMoves.refusal(m.scene, "alithia", "water_spike"))
	ok(OutsideMoves.aim_refusal(m.scene, "alithia", spike, aim) == "", "aimed at a burning tile", OutsideMoves.aim_refusal(m.scene, "alithia", spike, aim))
	ok(OutsideMoves.aim_refusal(m.scene, "alithia", spike, spot(5, 4)) != "", "not at bare floor")
	ok(OutsideMoves.element_said(m.scene, spike, [aim], aim) == "puts out the fire", "and it says what it will do")
	ok(OutsideMoves.fire_at(m.scene, "alithia", "water_spike", aim), "let go")
	ok(tiles_in(2, 8, 2).all(func(tile): return not elements.burning(tile)), "it and every flame joined to it within three tiles is out")
	ok(elements.burning(spot(1, 2)) and elements.burning(spot(9, 2)), "past that it burns on")
	ok(elements.burning(spot(3, 4)), "and so does one not joined to it")
	# The wind's own.
	fires().clear()
	elements._catch(spot(4, 2), 0, MapElements.FOREVER)
	var gust_of := move_of(Damage.Type.WIND, 1)
	var area := [spot(4, 2), spot(5, 2), spot(6, 2), spot(5, 1), spot(5, 3)]
	ok(elements.does(gust_of, area, spot(5, 2)).get("burns", []).size() == 4, "a wind whose area touches a fire sets all of it alight")
	elements.lands("prometheus", gust_of, area, spot(5, 2))
	ok(area.all(elements.burning), "and it burns")
	ok(elements.does(gust_of, [spot(8, 2), spot(9, 2)], spot(8, 2)).is_empty(), "one that touches none does nothing")
	fires().clear()
	elements._catch(spot(6, 2), 0, MapElements.FOREVER)
	Campaign.set_weather("wind", 3)
	var way := Campaign.wind_now()
	if way == Vector2i.ZERO:
		log_line("  ----  no wind to be had")
	else:
		elements.beat()
		ok(elements.burning(spot(6, 2) + way), "in a wind it goes the way it blows", str(way))
		for i in 8:
			elements.beat()
		var furthest := 0
		for tile in fires():
			furthest = maxi(furthest, maxi(absi(tile.x - spot(6, 2).x), absi(tile.y - spot(6, 2).y)))
		ok(furthest <= MapElements.BLOWN_MOST, "but only so far from what feeds it", "%d tiles" % furthest)
	await close_map(m)


func ice():
	log_line("======== ice to walk on ========")
	await open_ground()
	var pond := []
	for y in range(0, 5):
		pond.append_array(tiles_in(4, 6, y))
	lay(pond, DEEP)
	ok(not standable(m, spot(5, 2)), "a deep pond is not walked into")
	var frost := move_of(Damage.Type.ICE)
	ok(elements.could_do_something(frost), "with water about, ice has a use")
	elements.lands("prometheus", frost, [spot(4, 2)], spot(4, 2))
	ok(tiles_in(4, 6, 2).all(func(tile): return standable(m, tile)), "frozen, it is walked across")
	ok(not elements.wading_at(spot(5, 2)), "dry shod")
	await party_at(5, 2)
	var creaked := int(MapFeel.heard.get(&"ice_cracks", 0))
	for i in MapElements.ICE_BEATS - 1:
		elements.beat()
	ok(standable(m, spot(5, 2)) and elements.ice_shown()[spot(5, 2)] and int(MapFeel.heard.get(&"ice_cracks", 0)) == creaked + 1, "its last ten seconds it cracks, and is heard to")
	elements.lands("prometheus", frost, [spot(4, 2)], spot(4, 2))
	ok(not elements.ice_shown()[spot(5, 2)], "frozen again, it holds again")
	await party_at(2, 2)
	for i in MapElements.ICE_BEATS:
		elements.beat()
	ok(not standable(m, spot(5, 2)) and Campaign.fallen_members().is_empty(), "it thaws in a minute, with nobody on it")
	elements.lands("prometheus", frost, [spot(4, 2)], spot(4, 2))
	elements.lands("prometheus", SkillDatabase.skills.wildfire, [spot(5, 2)], spot(5, 2))
	ok(not standable(m, spot(5, 2)) and standable(m, spot(4, 2)), "fire melts it where it lands")
	# A pond placed on the map.
	var patch := WaterPatch.new()
	patch.size_tiles = Vector2i(2, 3)
	patch.deep = true
	place(m, patch, spot(9, 1))
	patch._process(2.0)
	elements.look_again()
	ok(not standable(m, spot(9, 2)), "a deep Water placed on the map keeps them out")
	elements.lands("prometheus", frost, [spot(9, 1)], spot(9, 1))
	ok(standable(m, spot(9, 2)) and standable(m, spot(10, 3)), "until it is frozen")
	await close_map(m)


func lamps_and_sensors():
	log_line("======== lamps and sensors ========")
	await open_ground()
	var lamp := Lamp.new()
	lamp.starts_lit = false
	place(m, lamp, spot(6, 1))
	lamp.set_lit(false)
	var sensor := add_guard(m, "Sensor", spot(9, 3), 0.0, "mimic")
	sensor.kind = Guard.Kind.SENSOR
	sensor.sense_tiles = 1.0
	var watch := await watch_it(m, spot(2, 1))
	elements.look_again()
	elements.lands("prometheus", move_of(Damage.Type.FIRE), [spot(6, 1)], spot(6, 1))
	ok(lamp.lit, "fire lights a lamp gone out")
	ok(OutsideMoves.fire_at(m.scene, "alithia", "water_spike", spot(6, 1)), "Water Spike at a lit one")
	ok(not lamp.lit, "puts it out")
	var bolt := move_of(Damage.Type.PLASMA)
	ok(elements.does(bolt, [spot(9, 3)], spot(9, 3)).get("stills", []) == [sensor], "plasma finds a sensor", MapElements.said(elements.does(bolt, [spot(9, 3)], spot(9, 3))))
	elements.lands("prometheus", bolt, [spot(9, 3)], spot(9, 3))
	ok(sensor.switched_off(), "and it goes dark for a while")
	ok(elements.does(bolt, [spot(9, 3)], spot(9, 3)).is_empty(), "with nothing more to do to it meanwhile")
	var torch := LightSource.new()
	place(m, torch, spot(7, 4))
	ok(elements.does(move_of(Damage.Type.WATER), [spot(7, 4)], spot(7, 4)).get("douses", []) == [torch], "any other light of the map's too")
	ok(watch != null, "on a watched map")
	await close_map(m)


func a_guard_sees_it():
	log_line("======== a guard sees the fire ========")
	await open_ground()
	lay([spot(6, 2)], DRY)
	var guard := add_guard(m, "Warden", spot(2, 2), 0.0)
	var watch := await watch_it(m, spot(11, 4))
	m.party.teleport(at(m, out_of_sight_of(m, [spot(2, 2)])) if out_of_sight_of(m, [spot(2, 2)]) != NOWHERE else at(m, spot(11, 4)))
	settle_guard(watch, guard)
	elements._catch(spot(6, 2), 0, 50)
	elements._show()
	ok(watch._oddities.any(func(odd): return odd.what == "fire"), "a fire is something out of place")
	var looked = await until(func(): return guard.mood == Guard.Mood.INVESTIGATING or guard.mood == Guard.Mood.SEARCHING, 2.0)
	ok(looked, "he goes to it", Guard.Mood.keys()[guard.mood])
	var put_out = await until(func(): return fires().is_empty(), 12.0)
	ok(put_out, "and beats it out", str(fires().keys()))
	ok(not watch._oddities.any(func(odd): return odd.what == "fire"), "with nothing left to see to")
	elements._catch(spot(8, 4), 0, MapElements.FOREVER)
	elements._show()
	ok(not watch._oddities.any(func(odd): return odd.what == "fire"), "one that feeds itself is meant to be there")
	await close_map(m)


func prints():
	log_line("======== wet prints ========")
	await open_ground()
	lay(tiles_in(3, 4, 2), SHALLOW)
	var watch := await watch_it(m, spot(8, 4))
	watch._prints.clear()
	watch._leader_was = Vector2.INF
	watch._since_print = 0.0
	ok(elements.wading_at(spot(3, 2)) and standable(m, spot(3, 2)), "shallow water is waded")
	watch.step_taken(at(m, spot(8, 2)), Vector2(Grid.tiles(2.0), 0))
	ok(watch._prints.is_empty(), "dry feet on dry ground leave none")
	watch.step_taken(at(m, spot(4, 2)), Vector2(Grid.tiles(1.0), 0))
	ok(watch._prints.is_empty(), "nor does the water itself")
	watch.step_taken(at(m, spot(5, 2)), Vector2(Grid.tiles(0.2), 0))
	ok(watch._prints.size() == 1 and watch._oddities.any(func(odd): return odd.what == "prints"), "out of it, the first wet one at once")
	for x in range(6, 12):
		watch.step_taken(at(m, spot(x, 2)), Vector2(Grid.tiles(1.6), 0))
	ok(watch._prints.size() >= 4 and watch._prints.size() <= 6, "and a trail of them until their feet are dry", str(watch._prints.size()))
	await close_map(m)


func snow():
	log_line("======== deep snow ========")
	await open_ground()
	var here: Vector2 = at(m, spot(5, 2))
	ok(is_equal_approx(elements.pace_at(here), 1.0), "on bare ground, their own pace")
	Campaign.calendar_minutes = 1200
	Campaign.set_weather("blizzard", 3)
	var deep: float = Campaign.ground_now().get("snow", 0.0)
	ok(deep < Light.DEEP_SNOW or is_equal_approx(elements.pace_at(here), 0.7), "in deep snow, seven tenths of it", "%.2f of snow" % deep)
	ok(deep >= Light.DEEP_SNOW, "(and it did lie deep)")
	await settle(3)
	ok(is_equal_approx(m.party.underfoot, elements.pace_at(m.party.position_of_leader())), "told to the party")
	Campaign.map_ambient = Light.Ambient.INTERIOR
	ok(is_equal_approx(elements.pace_at(here), 1.0), "never under a roof")
	await close_map(m)


func saved():
	log_line("======== kept ========")
	await open_ground()
	elements._catch(spot(4, 2), 0, MapElements.FOREVER)
	var kept: Dictionary = Campaign.snapshot(MAP, Vector2.ZERO)
	ok(kept.has("map_elements") and kept.map_elements.get(MAP, {}).get("fire", {}).has(spot(4, 2)), "a save keeps the fire where it burns")
	var ground := BurningGround.new()
	ground.size_tiles = Vector2i(2, 1)
	place(m, ground, spot(6, 2))
	elements.record().placed = false
	elements._light_what_is_placed()
	ok(elements.burning(spot(6, 2)) and elements.burning(spot(7, 2)), "a Burning Ground is alight as the map opens")
	fires().clear()
	elements._light_what_is_placed()
	ok(fires().is_empty(), "and put out, stays out")
	await close_map(m)


## The try-it stage of it all (tools/build_stealth_stages.gd, stage_elements), listed on the title screen.
func the_stage():
	log_line("======== the stage ========")
	Campaign.reset()
	Campaign.current_map = "res://maps/stealth_stages/elements.tscn"
	var scene: ExplorationScene = load("res://scenes/exploration.tscn").instantiate()
	get_tree().root.add_child(scene)
	await settle(4)
	scene.end_blocking_interaction()
	ok(scene.elements != null and scene.elements.burning(Vector2i(17, 4)), "its fire is burning")
	ok(scene.elements._dry.size() == 14 and scene.elements.wading_at(Vector2i(5, 8)), "its dry ground and its shallows are there", "%d dry" % scene.elements._dry.size())
	var tiles: TileMap = scene._tile_map
	var centre := func(tile: Vector2i): return tiles.to_global(tiles.map_to_local(tile))
	ok(not scene.is_walkable(centre.call(Vector2i(30, 18))) and not scene.is_walkable(centre.call(Vector2i(5, 10))), "its cistern and its pond keep them out")
	ok(OutsideMoves.items_of("alithia").has("frost_bottle") and OutsideMoves.refusal(scene, "alithia", "frost_bottle") == "", "a Frost Bottle is there to throw at it", OutsideMoves.refusal(scene, "alithia", "frost_bottle"))
	for used in [["prometheus", "burner", Vector2i(10, 4), "burns"], ["prometheus", "wind_swoon", Vector2i(17, 5), "burns"], ["alithia", "water_spike", Vector2i(17, 4), "puts_out"],
			["alithia", "frost_bottle", Vector2i(5, 9), "freezes"], ["prometheus", "storm_cloud", Vector2i(31, 3), "stills"]]:
		var move: SkillDefinition = OutsideMoves.definition_of(used[1])
		var struck: Dictionary = OutsideMoves.struck_at(scene, used[0], move, used[2])
		ok(OutsideMoves.moves_of(used[0]).has(used[1]) or OutsideMoves.items_of(used[0]).has(used[1]), "%s has %s" % [used[0], used[1]])
		ok(scene.elements.does(move, struck.tiles, used[2]).has(used[3]), "%s does what its sign says" % move.name, str(scene.elements.does(move, struck.tiles, used[2]).keys()))
	Campaign.set_flag("elements_cistern_drained")
	await wait(0.6)
	ok(scene.is_walkable(centre.call(Vector2i(30, 18))), "the lever pulled, the cistern is dry")
	scene.queue_free()
	MenuPause.clear(get_tree())
	await settle()
	log_line("")


## The designer, 2026-12-10, on the stage: "when I step on shallow water and walk out, i don't really see any wet prints being left. When I
## freeze it and step on it, it keeps allowing me to vault over every single tile".
func wet_feet_seen():
	log_line("======== wet feet seen, and ice that is no cover ========")
	LightView.plays_headless = true
	Campaign.reset()
	Campaign.current_map = "res://maps/stealth_stages/elements.tscn"
	var scene: ExplorationScene = load("res://scenes/exploration.tscn").instantiate()
	get_tree().root.add_child(scene)
	await settle(6)
	scene.end_blocking_interaction()
	var tiles: TileMap = scene._tile_map
	var centre := func(tile: Vector2i): return tiles.to_global(tiles.map_to_local(tile))
	var view: LightView = scene.light_view
	var marks := func(): return view._prints.marks.filter(func(mark): return mark.has("wet"))
	ok(view != null and LightView.in_water(centre.call(Vector2i(4, 8))) and not LightView.in_water(centre.call(Vector2i(4, 7))), "the stage's shallows are water to the view too")
	# Out of the shallows and along the yard, as keys held would take them.
	scene.party.teleport(centre.call(Vector2i(3, 8)))
	await settle(2)
	marks.call().clear()
	view._prints.marks.clear()
	for way in [Vector2.UP, Vector2.LEFT, Vector2.UP, Vector2.RIGHT]:
		var gone := 0.0
		while gone < Grid.tiles(2.0):
			var before: Vector2 = scene.party.leader.position
			if not scene.party._step(way, 1.0 / 60.0) or before == scene.party.leader.position:
				break
			gone += before.distance_to(scene.party.leader.position)
			await get_tree().process_frame
	scene.party._set_walking(false)
	var left: Array = marks.call()
	ok(left.size() >= 6, "a trail of wet prints to see", "%d prints" % left.size())
	ok(left.size() > 1 and float(left.back().wet) < float(left.front().wet) and float(left.back().wet) >= LightView.WET_FAINTEST, "each fainter, the last still there to see")
	ok(is_equal_approx(LightView._Prints._lasts(left.front()) if not left.is_empty() else 0.0, StealthWatch.PRINT_WET_SECONDS), "for as long as a guard can follow them")
	# The pond frozen, walked out onto.
	scene.elements.lands("alithia", OutsideMoves.definition_of("frost_bottle"), [Vector2i(5, 9), Vector2i(5, 10)], Vector2i(5, 9))
	await settle(2)
	ok(scene.tile_opened(Vector2i(5, 10)) and scene.is_walkable(centre.call(Vector2i(5, 10))), "the pond is walked on")
	ok(not LightView.in_water(centre.call(Vector2i(5, 10))) and not LightView.in_water(centre.call(Vector2i(5, 8))), "dry shod: ice is no water to the view")
	var offered := []
	for tile in [Vector2i(5, 7), Vector2i(5, 8), Vector2i(5, 9), Vector2i(5, 10)]:
		scene.party.teleport(centre.call(tile))
		await settle(2)
		if not scene.stealth.vault_over().is_empty():
			offered.append([tile, scene.stealth.vault_over()])
	ok(offered.is_empty(), "and no vault is offered over the ice", str(offered))
	ok(not scene.stealth.is_cover(Vector2i(5, 10)), "none of it being in the way")
	scene.queue_free()
	MenuPause.clear(get_tree())
	LightView.plays_headless = false
	await settle()
	log_line("")


## The designer, 2026-12-10: "When characters are on the ice when it melts, instead of keeping the ice below them, have them fall
## under. If it's deep water for now have them simply die".
func falls_in():
	log_line("======== the ice goes from under them ========")
	await open_ground()
	m.scene.leaves_when_lost = false
	var frost := move_of(Damage.Type.ICE)
	var blaze := move_of(Damage.Type.FIRE)
	var shallow := tiles_in(1, 3, 4)
	lay(shallow, SHALLOW)
	var pond := []
	for y in range(0, 4):
		pond.append_array(tiles_in(4, 7, y))
	lay(pond, DEEP)
	var guard := add_guard(m, "Warden", spot(9, 4), 180.0)
	var bather := add_guard(m, "Paddler", spot(10, 4), 180.0)
	var watch := await watch_it(m, spot(12, 4))
	# The shallows: a splash, and on their feet.
	elements.lands("prometheus", frost, [spot(2, 4)], spot(2, 4))
	await party_at(2, 4)
	ok(not elements.wading_at(spot(2, 4)), "the shallows are frozen under them")
	elements.lands("prometheus", blaze, [spot(2, 4)], spot(2, 4))
	ok(elements.wading_at(spot(2, 4)) and Campaign.fallen_members().is_empty(), "melted, they are in the shallows, on their feet")
	# Deep water: whoever is on it goes under, and only they.
	elements.lands("prometheus", frost, [spot(4, 2), spot(6, 2)], spot(5, 2))
	m.scene.party.teleport(at(m, spot(2, 2)))
	await settle()
	var line: Array = Campaign.living_party().duplicate()
	var first: String = line[0]
	var rest := {}
	for key in line:
		var sprite = m.scene.party.sprite_for(key)
		sprite.position = at(m, spot(2, 2)) if key != first else at(m, spot(5, 2))
		rest[key] = sprite.global_position
	for i in MapElements.ICE_BEATS:
		elements.beat()
	await settle()
	ok(Campaign.fallen_members() == [first], "whoever was on it goes under", str(Campaign.fallen_members()))
	ok(int(Campaign.party_state[first].hp) == 0, "with no health left")
	ok(m.scene.party.sprite_for(first) == null, "out of the line")
	ok(Campaign.leader() == line[1], "the next of them leads", Campaign.leader())
	ok(line.slice(1).all(func(key): return m.scene.party.sprite_for(key) != null and m.scene.party.sprite_for(key).global_position.distance_to(rest[key]) < Grid.TILE_SIZE * 0.6),
		"and the rest are where they stood")
	ok(not m.scene.all_lost and not standable(m, spot(5, 2)), "the pond open water again")
	# Somebody flying over it is not on it.
	elements.lands("prometheus", frost, [spot(5, 2)], spot(5, 2))
	m.scene.party.teleport(at(m, spot(5, 2)))
	await settle()
	m.scene._flying_left = 5.0
	elements.lands("prometheus", blaze, tiles_in(4, 7, 2), spot(5, 2))
	ok(Campaign.fallen_members().size() == 1, "nobody flying over it falls in")
	m.scene._flying_left = 0.0
	m.scene.party.teleport(at(m, spot(2, 2)))
	await settle()
	# A guard on it is gone for good; a body too.
	elements.lands("prometheus", frost, [spot(5, 1)], spot(5, 1))
	guard.global_position = at(m, spot(5, 1))
	bather.global_position = at(m, spot(6, 1))
	bather.knock_out() if bather.has_method("knock_out") else bather.set("knocked_out", true)
	watch._bodies[bather] = false
	var ids := [watch._id_of(guard), watch._id_of(bather)]
	elements.lands("prometheus", blaze, [spot(5, 1), spot(6, 1)], spot(5, 1))
	ok(not guard in watch.guards and not bather in watch.guards, "a guard on it goes under, and a body left there")
	ok(ids.all(func(id): return id in watch._framed_away) and not watch._bodies.has(bather), "gone for good, with nothing to be found")
	await settle()
	# And the last of them.
	for key in Campaign.living_party():
		m.scene.party.sprite_for(key).position = at(m, spot(5, 2))
	elements.lands("prometheus", frost, [spot(5, 2)], spot(5, 2))
	elements.lands("prometheus", blaze, tiles_in(4, 7, 2), spot(5, 2))
	await settle()
	ok(Campaign.living_party().is_empty() and m.scene.all_lost and m.scene.is_holding(), "all of them on it, all of them are lost, and the map stands still")
	await settle(4)
	ok(is_instance_valid(m.scene.party) and m.scene.is_inside_tree(), "with nothing broken by there being nobody to lead")
	await close_map(m)


## "Have ice more smoothly disappear when it melts."
func ice_seen_to_go():
	log_line("======== ice seen to go ========")
	LightView.plays_headless = true
	Campaign.reset()
	Campaign.current_map = "res://maps/stealth_stages/elements.tscn"
	var scene: ExplorationScene = load("res://scenes/exploration.tscn").instantiate()
	get_tree().root.add_child(scene)
	await settle(6)
	scene.end_blocking_interaction()
	var sheet = scene.light_view._ice
	var pond := [Vector2i(5, 9), Vector2i(5, 10)]
	ok(sheet != null and sheet.cells.is_empty(), "no ice yet, and none drawn")
	var how := func(tile: Vector2i) -> float: return float(sheet.cells.get(tile, {}).get("now", 0.0))
	scene.elements.lands("alithia", OutsideMoves.definition_of("frost_bottle"), pond, pond[0])
	sheet._process(0.1)
	ok(how.call(pond[0]) < 0.5, "it grows over the water", str(how.call(pond[0])))
	for i in 40:
		sheet._process(0.05)
	ok(is_equal_approx(how.call(pond[0]), 1.0), "until it is whole")
	for i in MapElements.ICE_BEATS - 1:
		scene.elements.beat()
	for i in 20:
		sheet._process(0.05)
	ok(is_equal_approx(how.call(pond[0]), sheet.THIN), "cracked, its last ten seconds", str(how.call(pond[0])))
	scene.elements.beat()
	ok(scene.elements.ice_shown().is_empty() and how.call(pond[0]) > 0.5, "gone to the rules, and not yet to the eye")
	sheet._process(1.0)
	sheet._process(1.0)
	var half: float = how.call(pond[0])
	ok(half > 0.0 and half < sheet.THIN, "it dwindles", str(half))
	for i in 30:
		sheet._process(0.2)
	ok(sheet.cells.is_empty() and not sheet.visible, "to nothing")
	# Somebody gone under, and up again.
	var figure: CombatantSprite = scene.party.leader
	figure.sink()
	ok(figure.sunk and not figure._shadow.visible, "somebody going under casts no shadow")
	figure.set_alive()
	ok(not figure.sunk and figure._shadow.visible, "brought back, they are up and dry")
	scene.queue_free()
	MenuPause.clear(get_tree())
	LightView.plays_headless = false
	await settle()
	log_line("")


## The designer, 2026-12-10: "Have the water that is being drained, disappear more smooth as well".
func water_goes_down():
	log_line("======== the water goes down, and comes back ========")
	LightView.plays_headless = true
	Campaign.reset()
	Campaign.current_map = "res://maps/stealth_stages/elements.tscn"
	var scene: ExplorationScene = load("res://scenes/exploration.tscn").instantiate()
	get_tree().root.add_child(scene)
	await settle(6)
	scene.end_blocking_interaction()
	var tiles: TileMap = scene._tile_map
	var open := func(tile: Vector2i) -> bool: return scene.is_walkable(tiles.to_global(tiles.map_to_local(tile)))
	var middle := Vector2i(30, 18)
	var pool := []
	for y in range(13, 24):
		for x in range(27, 35):
			pool.append(Vector2i(x, y))
	var sluice: Sluice = tiles.get_parent().get_node("Sluice")
	# Its two sides are shallow, and waded.
	var deep := pool.filter(func(tile): return tile.x > 27 and tile.x < 34)
	ok(deep.all(func(tile): return not open.call(tile)), "the cistern full, nobody walks into it")
	Campaign.set_flag("elements_cistern_drained")
	scene.turn_sluice(sluice)
	var water = scene.sluices.waters.get(sluice)
	ok(water != null and water.get_parent() == tiles and water.tiles().size() == pool.size() and not water.filling, "the lever pulled, its water is there to see go", "%d tiles" % (water.tiles().size() if water != null else 0))
	ok(Combat.water_on(tiles, middle) == Combat.Water.NONE, "over the floor it leaves")
	ok(deep.all(func(tile): return not open.call(tile)), "which nobody walks on while the water is on it")
	var rim_first := false
	var seconds := 0.0
	while not water._done and seconds < 12.0:
		water._process(0.1)
		seconds += 0.1
		rim_first = rim_first or (open.call(Vector2i(28, 13)) and not open.call(middle))
	ok(rim_first, "it leaves the rim first, and the tiles there are given over first")
	ok(absf(seconds - water.DRAIN_SECONDS) < 0.6, "gone in the time it takes", "%.1f s" % seconds)
	ok(pool.all(open), "and then all of it is walked on")
	ok(water._damp > 0.9, "the floor wet where it was")
	# Let in again while the floor is wet still.
	Campaign.set_flag("elements_cistern_drained", false)
	scene.turn_sluice(sluice)
	var back = scene.sluices.waters.get(sluice)
	ok(back != water and back.filling and Combat.water_on(tiles, middle) == Combat.Water.NONE, "the flag off again, it comes back over the floor")
	ok(back._damp > 0.9, "still wet from the last time")
	ok(pool.all(func(tile): return not open.call(tile)), "with nobody let in meanwhile")
	Campaign.set_flag("elements_cistern_drained")
	scene.turn_sluice(sluice)
	ok(scene.sluices.waters.get(sluice) == back, "a change of mind waits for what is under way")
	Campaign.set_flag("elements_cistern_drained", false)
	seconds = 0.0
	while not back._done and seconds < 12.0:
		back._process(0.1)
		seconds += 0.1
	ok(deep.all(func(tile): return Combat.water_on(tiles, tile) == Combat.Water.DEEP and not open.call(tile)), "full, it is water again")
	ok(scene.elements.water_at(middle), "to freeze, as before")
	Campaign.set_flag("elements_cistern_drained")
	scene.turn_sluice(sluice)
	var last = scene.sluices.waters.get(sluice)
	for i in 700:
		if is_instance_valid(last) and not last.is_queued_for_deletion():
			last._process(0.1)
	await settle(2)
	ok(not is_instance_valid(last) and pool.all(open), "drained for good, the floor dries and nothing is left of it")
	scene.queue_free()
	MenuPause.clear(get_tree())
	LightView.plays_headless = false
	await settle()
	log_line("")


func in_the_fight():
	log_line("======== and in a fight there ========")
	await open_fight()
	lay_the_field()
	var mage := who("prometheus")
	put(mage, spot(1, 2))
	var foe: Dictionary = foes()[0]
	put(foe, spot(6, 2))
	var terrain: Node = game.get_node("Terrain")
	for x in range(10, 13):
		tile_map.set_cell(0, spot(x, 2), 0, DEEP[0], DEEP[1])
		controller.retile(spot(x, 2))
	combat._begin_water(terrain, tile_map)
	Campaign.map_ground = terrain.scene_file_path
	Campaign.map_elements[Campaign.current_map] = {"fire": {spot(6, 2): {"left": -1, "blown": 0}, spot(5, 4): {"left": 1, "blown": 0}},
		"burnt": {spot(3, 4): true}, "ice": {spot(10, 2): 3}, "placed": true}
	combat._begin_fires(terrain, tile_map)
	var zone: Dictionary = combat.zones.back() if not combat.zones.is_empty() else {}
	ok(not zone.is_empty() and zone.tiles.has(spot(6, 2)) and zone.tiles.has(spot(5, 4)), "what burned on the map burns here")
	ok(combat.burnt_out.has(spot(3, 4)), "what has burned out has")
	ok(combat.water_at(spot(10, 2)) == Combat.Water.NONE and combat.water_at(spot(11, 2)) == Combat.Water.DEEP, "and the ice is ice")
	ok(not controller.is_tile_blocking(spot(10, 2), 0), "to walk on")
	ok(combat.zone_lines(zone).any(func(line): return line.contains("feeds itself")), "the pointer says what it is", str(combat.zone_lines(zone)))
	foe.hp = 500
	foe.max_hp = 500
	foe.status_effects.clear()
	combat._zones_on_their_turn(foe)
	ok(foe.hp < 500, "it burns whoever starts a turn in it, with nobody's name on it", str(500 - foe.hp))
	ok(foe.status_effects.any(func(entry): return entry.get("condition") != null and entry.condition.resource_path == Combat.BURN_CONDITION), "and leaves Burn")
	for i in 3:
		combat.round_number += 1
		combat._fire_round_begins()
	ok(zone.tiles == [spot(6, 2)], "the one that feeds itself burns on, the other goes out", str(zone.tiles))
	combat.zones.clear()
	Campaign.map_ground = "res://somewhere_else.tscn"
	combat._begin_fires(terrain, tile_map)
	ok(combat.zones.is_empty(), "and nothing of it on any other ground")
	await close_fight()
