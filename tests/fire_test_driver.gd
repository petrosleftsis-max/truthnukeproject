extends "res://FieldHarness.gd"
## Fire on the ground, the climates and the sluice in a fight (Combat "Fire on the ground", "The place's climate"; Sluice; the
## designer's answers of 2026-12-10 to docs/proposals_2026-12-04_elements.md 1.7, 1.8, 2.4, 2.5, 5.3 and 5.6): no fire on water and no
## Grease catching on it, a wind's area set burning by the fire it touches, fire going down a strong wind, onto what burns and out
## where it has burnt, half as long on wet ground, a round less in the damp, heat and cold indoors, and a drained cistern.

const DRY_ATLAS := Vector2i(3, 2)
const DRY_ALTERNATIVE := 2
const WATER_ATLAS := Vector2i(6, 0)


func suite() -> String:
	return "fire"


func time_limit() -> float:
	return 180.0


func run_sections():
	await open_fight()
	if not lay_the_field():
		ok(false, "open ground to set alight")
		await close_fight()
		return
	on_water()
	grease()
	await fanned()
	down_the_wind()
	what_burns()
	wet_and_damp()
	raised_ground()
	climates()
	the_prompt()
	sluice()
	await close_fight()


func burner() -> SkillDefinition:
	return SkillDatabase.skills["burner"]


func ground_of(skill: SkillDefinition) -> EffectDefinition:
	for effect in skill.effects:
		if effect != null and effect.type == EffectDefinition.EffectType.ZONE:
			return effect
	return null


## Nothing burning, nothing burnt, no water, no weather, everybody benched.
func clean():
	combat.zones.clear()
	combat.burnt_out.clear()
	combat.weather = {}
	combat.lying = {}
	combat.wind = Vector2i.ZERO
	combat._ambient_areas = []
	Campaign.map_climate = Light.Climate.NONE
	for y in FIELD.y:
		for x in FIELD.x:
			tile_map.set_cell(0, spot(x, y), floor_source, floor_atlas, floor_alternative)
			controller.retile(spot(x, y))
	combat._begin_water(null, tile_map)
	bench()


func paint(tiles: Array, atlas: Vector2i, alternative: int):
	for tile in tiles:
		tile_map.set_cell(0, tile, 0, atlas, alternative)
		controller.retile(tile)
	combat._begin_water(null, tile_map)
	controller.refresh_occupancy()


func fire_on(tiles: Array) -> Dictionary:
	var had: int = combat.zones.size()
	combat.lay_zone(who("prometheus"), ground_of(burner()), tiles, burner())
	return combat.zones.back() if combat.zones.size() > had else {}


func span_of(from: int, to: int, y: int) -> Array:
	var tiles := []
	for x in range(from, to + 1):
		tiles.append(spot(x, y))
	return tiles


func on_water():
	log_line("======== fire and water ========")
	clean()
	paint(span_of(4, 5, 1), WATER_ATLAS, 1)
	var fire := fire_on(span_of(2, 5, 1))
	ok(fire.get("tiles", []) == span_of(2, 3, 1), "fire is laid beside the water, not on it", str(fire.get("tiles", []).size()))
	ok(fire_on(span_of(4, 5, 1)).is_empty(), "and not at all on water alone")
	combat.zones.clear()
	combat._freeze_water_in(who("alithia"), span_of(4, 5, 1))
	ok(combat.iced.size() == 2, "frozen over")
	fire = fire_on(span_of(3, 5, 1))
	ok(combat.iced.is_empty() and fire.tiles == [spot(3, 1)], "fire on ice melts it, and goes out on the water under it", str(fire.get("tiles", []).size()))
	var enfina := who("enfina")
	combat.zones.clear()
	enfina.passives = enfina.passives.duplicate()
	combat.put_condition(enfina, load("res://data/conditions/burn.tres"), 3, "herself")
	give_turn(enfina)
	combat.blaze_where_they_walk(enfina, spot(4, 1))
	ok(combat.zones.is_empty(), "nor does she blaze a path through water")


func grease():
	log_line("======== Grease on water ========")
	clean()
	paint(span_of(4, 6, 1), WATER_ATLAS, 1)
	var skill: SkillDefinition = SkillDatabase.skills["grease"]
	combat.lay_zone(who("prometheus"), ground_of(skill), span_of(2, 6, 1), skill)
	combat._fire_touches([spot(5, 1)], who("prometheus"))
	ok(combat.zones.size() == 1 and combat.zones[0].name == skill.name, "fire on the part of it lying on water lights nothing")
	combat._fire_touches([spot(2, 1)], who("prometheus"))
	var fires: Array = combat.zones.filter(combat.is_fire)
	ok(fires.size() == 1 and fires[0].tiles == span_of(2, 3, 1), "on the dry part, that goes up")
	ok(combat.zones.any(func(zone): return zone.name == skill.name and zone.tiles == span_of(4, 6, 1)), "and what lies on the water stays Grease")


func gust() -> SkillDefinition:
	var skill: SkillDefinition = SkillDatabase.skills["gust_blast"].duplicate(true)
	skill.name = "A gust"
	skill.damage_type = Damage.Type.WIND
	skill.deals_damage = true
	skill.effects = [] as Array[EffectDefinition]
	return skill


func fanned():
	log_line("======== a wind over fire ========")
	clean()
	var mage := who("prometheus")
	var fire := fire_on(span_of(3, 4, 2))
	var area := span_of(4, 9, 2)
	ok(combat.fans_fire(mage, gust()) and not combat.fans_fire(mage, burner()), "a wind attack fans fire, and fire does not")
	ok(combat.fanned_tiles(area) == span_of(5, 9, 2), "the rest of its area would catch")
	ok(combat.fanned_tiles(span_of(6, 9, 2)).is_empty(), "with no fire in it, none of it would")
	combat._fan_the_fire(mage, gust(), area)
	ok(fire.tiles == span_of(3, 9, 2), "all of it burns", str(fire.tiles.size()))
	ok(combat.zones.size() == 1 and fire.turns == ground_of(burner()).zone_turns, "with the fire it caught from, as long as that")
	var foe: Dictionary = foes()[0]
	put(foe, spot(8, 2))
	foe.hp = 900
	combat._zones_strike_at_turn_start(foe) if combat.has_method("_zones_strike_at_turn_start") else combat._zone_strikes(fire, foe)
	ok(foe.hp < 900, "and hurts like it", "%d" % (900 - foe.hp))
	var raised := gust()
	raised.damage_type = Damage.Type.PRESSURE
	ok(combat.fans_fire(mage, raised), "pressure fans it too")
	log_line("-- cast")
	clean()
	fire = fire_on([spot(5, 2)])
	put(mage, spot(1, 2))
	give_turn(mage)
	mage.spell_slots = mage.get("spell_slots", []).map(func(count): return maxi(int(count), 3))
	SkillDatabase.skills["test_gust"] = gust()
	SkillDatabase.skills["test_gust"].aoe_radius = 1
	SkillDatabase.skills["test_gust"].aoe_shape = SkillDefinition.AoEShape.DIAMOND if "DIAMOND" in SkillDefinition.AoEShape.keys() else 0
	SkillDatabase.skills["test_gust"].min_range = 0
	SkillDatabase.skills["test_gust"].max_range = 12
	SkillDatabase.skills["test_gust"].spell_slot_level = 0
	mage.skill_list.append("test_gust")
	await combat.use_skill("test_gust", mage, spot(6, 2), false)
	ok(fire.tiles.size() == 5, "cast beside a fire, its whole area burns", str(fire.tiles.map(func(tile): return tile - origin)))
	SkillDatabase.skills.erase("test_gust")
	mage.skill_list.erase("test_gust")


func down_the_wind():
	log_line("======== down a strong wind ========")
	clean()
	var fire := fire_on(span_of(3, 4, 1))
	combat._fire_round_begins()
	ok(fire.tiles == span_of(3, 4, 1), "with no wind it stays where it is")
	combat.wind = Vector2i.DOWN
	if not combat.light.under_the_sky(spot(3, 1)):
		ok(false, "the field is under the sky")
		return
	combat._fire_round_begins()
	ok(fire.tiles.size() == 4 and spot(3, 2) in fire.tiles and spot(4, 2) in fire.tiles and not spot(3, 0) in fire.tiles,
		"in a strong wind it goes a tile the way the wind blows, a round", str(fire.tiles.map(func(tile): return tile - origin)))
	paint([spot(3, 3)], WATER_ATLAS, 1)
	combat._fire_round_begins()
	ok(spot(4, 3) in fire.tiles and not spot(3, 3) in fire.tiles, "but not onto water")


func what_burns():
	log_line("======== what burns ========")
	clean()
	ok(Combat.burns_on(tile_map, spot(0, 0)) == false, "plain floor does not burn")
	paint(span_of(4, 7, 2) + [spot(6, 3)], DRY_ATLAS, DRY_ALTERNATIVE)
	ok(Combat.burns_on(tile_map, spot(4, 2)), "the TileSet says what does")
	ok(not controller.is_tile_blocking(spot(4, 2), 0), "and it is walked on")
	combat.round_number = 10
	var fire := fire_on([spot(3, 2)])
	combat._fire_round_begins()
	var own: Dictionary = combat.zones.filter(func(zone): return zone.has("until")).front() if combat.zones.any(func(zone): return zone.has("until")) else {}
	ok(own.get("tiles", []) == [spot(4, 2)], "at the top of a round, what burns beside it catches", str(own.get("tiles", []).size()))
	ok(fire.tiles == [spot(3, 2)], "and the fire it caught from is as it was")
	combat.round_number = 11
	combat._fire_round_begins()
	ok(spot(5, 2) in own.tiles and spot(4, 2) in own.tiles, "a tile a round")
	combat.round_number = 12
	combat._fire_round_begins()
	ok(not spot(4, 2) in own.tiles and combat.burnt_out.has(spot(4, 2)) and spot(6, 2) in own.tiles, "burnt out after two rounds")
	var foe: Dictionary = foes()[0]
	put(foe, spot(6, 2))
	foe.hp = 900
	combat._zone_strikes(own, foe)
	ok(foe.hp < 900, "it burns whoever stands in it as the fire it came from does", "%d" % (900 - foe.hp))
	combat._zones_at_turn_start(who("prometheus"))
	ok(combat.zones.has(own), "and its caster's turns do not count it down")
	for round_now in range(13, 18):
		combat.round_number = round_now
		combat._fire_round_begins()
	ok(not combat.zones.has(own), "all of it burns out in the end")
	ok(combat.burnt_out.size() == 5, "every tile that burned, once", str(combat.burnt_out.size()))
	ok(not combat.burns_at(spot(5, 2)) and combat.ground_said(spot(5, 2)).any(func(each): return each.title == "Burnt out"), "and it will not again, as the pointer says")
	log_line("-- in the rain")
	clean()
	paint([spot(4, 2)], DRY_ATLAS, DRY_ALTERNATIVE)
	fire_on([spot(3, 2)])
	combat.weather = {"rain": 1.0}
	combat._fire_round_begins()
	ok(combat.zones.size() == 1, "rain keeps it from catching")


func wet_and_damp():
	log_line("======== wet ground, and a damp place ========")
	clean()
	var most: int = ground_of(burner()).zone_turns
	ok(fire_on(span_of(3, 5, 2)).turns == most, "%d turns on dry ground" % most)
	clean()
	combat.lying = {"wet": 1.0}
	ok(fire_on(span_of(3, 5, 2)).turns == ceili(most / 2.0), "half on ground wet from rain")
	ok(combat.ground_said(spot(3, 2)).size() > 0, "and the pointer still says what it is")
	clean()
	combat.lying = {"wet": 1.0}
	combat.weather = {"rain": 1.0}
	ok(fire_on(span_of(3, 5, 2)).turns == most, "in falling rain it burns out twice as fast instead, as before")
	clean()
	Campaign.map_climate = Light.Climate.DAMP
	ok(fire_on(span_of(3, 5, 2)).turns == most - 1, "a turn less in a damp place")


func raised_ground():
	log_line("======== a raised fire's ground ========")
	clean()
	var mage := who("prometheus")
	mage["element_upgraded_cast"] = true
	var fire := fire_on([spot(5, 2)])
	mage["element_upgraded_cast"] = false
	ok(fire.get("raised", false) and combat.is_fire(fire), "laid by a raised spell, it is fire still, raised")
	var foe: Dictionary = foes()[0]
	put(foe, spot(5, 2))
	foe.hp = 900
	combat._zone_strikes(fire, foe)
	ok(foe.status_effects.any(func(entry): return entry.get("condition") == load("res://data/conditions/ionized.tres")), "and leaves Ionized",
		str(foe.status_effects.map(func(entry): return entry.get("stat"))))
	ok(not mage.get("element_upgraded_cast", false), "with nothing of it left on its caster")


func climates():
	log_line("======== what a place is like ========")
	clean()
	var foe: Dictionary = foes()[0]
	var burn: ConditionDefinition = load("res://data/conditions/burn.tres")
	var frozen: ConditionDefinition = load("res://data/conditions/frozen.tres")
	ok(combat._weather_lengthens(foe, burn, 3) == 0 and combat._weather_lengthens(foe, frozen, 3) == 0, "nowhere in particular, nothing lasts longer")
	Campaign.map_climate = Light.Climate.HOT
	ok(combat._weather_lengthens(foe, burn, 3) == 1 and combat._weather_lengthens(foe, frozen, 3) == 0, "in a hot place Burn lasts a turn longer, under a roof or not")
	Campaign.map_climate = Light.Climate.COLD
	ok(combat._weather_lengthens(foe, burn, 3) == 0 and combat._weather_lengthens(foe, frozen, 3) == 1, "in a cold one, Frozen")
	Campaign.map_climate = Light.Climate.DAMP
	ok(combat._weather_lengthens(foe, Combat.SOAKED, 2) == 1, "in a damp one, Soaked")
	combat._ambient_areas = [{"rect": Rect2i(spot(0, 0), Vector2i(4, FIELD.y)), "level": Light.Level.DIM, "climate": Light.Climate.HOT},
		{"rect": Rect2i(spot(4, 0), Vector2i(4, FIELD.y)), "level": Light.Level.DIM, "climate": -1}]
	ok(combat.climate_at(spot(1, 1)) == Light.Climate.HOT and combat.climate_at(spot(5, 1)) == Light.Climate.DAMP, "a part of the map with its own has that, one with none the map's")
	ok(Campaign.snapshot("res://maps/crossroads_explore.tscn", Vector2.ZERO).has("map_climate") if Campaign.has_method("snapshot") else true, "and a save keeps it")
	Campaign.map_climate = Light.Climate.NONE
	combat._ambient_areas = []


func notes_of(skill: SkillDefinition, aim: Vector2i) -> String:
	return " | ".join(combat.weather_notes(who("prometheus"), skill, aim, []).map(func(note): return note.text))


func the_prompt():
	log_line("======== said while aiming ========")
	clean()
	put(who("prometheus"), spot(1, 2))
	paint([spot(8, 2)], WATER_ATLAS, 1)
	ok(notes_of(burner(), spot(8, 2)).contains("stays off the water"), "fire aimed over water", notes_of(burner(), spot(8, 2)))
	combat.lying = {"wet": 1.0}
	ok(notes_of(burner(), spot(6, 2)).contains("half as long"), "and at wet ground")
	combat.lying = {}
	Campaign.map_climate = Light.Climate.DAMP
	ok(notes_of(burner(), spot(6, 2)).contains("a turn less"), "and in the damp")
	Campaign.map_climate = Light.Climate.NONE
	paint([spot(6, 2)], DRY_ATLAS, DRY_ALTERNATIVE)
	ok(notes_of(burner(), spot(6, 2)).contains("catches"), "and where the ground burns")
	fire_on([spot(5, 2)])
	var wide := gust()
	wide.aoe_radius = 2
	ok(notes_of(wide, spot(5, 2)).contains("its whole area will burn"), "and a wind over a fire", notes_of(wide, spot(5, 2)))


func sluice():
	log_line("======== the sluice ========")
	clean()
	var pool := []
	for y in range(0, 5):
		pool.append_array(span_of(8, 16, y))
	paint(pool, WATER_ATLAS, 0)
	ok(combat.water_at(spot(12, 2)) == Combat.Water.DEEP and controller.is_tile_blocking(spot(12, 2), 0), "a cistern, deep")
	var gate := Sluice.new()
	gate.flag = "cistern_drained"
	gate.size_tiles = Vector2i(9, 5)
	tile_map.add_child(gate)
	gate.position = tile_map.map_to_local(spot(8, 0))
	ok(Sluice.lay_all(tile_map, tile_map).is_empty(), "the lever not pulled, it stays full")
	Campaign.set_flag("cistern_drained")
	combat._begin_water(tile_map, tile_map)
	ok(pool.all(func(tile): return combat.water_at(tile) == Combat.Water.NONE and not controller.is_tile_blocking(tile, 0)),
		"pulled before the fight, all of it is floor to fight on")
	Campaign.set_flag("cistern_drained", false)
	combat._begin_water(tile_map, tile_map)
	ok(pool.all(func(tile): return combat.water_at(tile) == Combat.Water.DEEP and controller.is_tile_blocking(tile, 0)), "and with the flag off again, water")
	gate.refills = true
	ok(gate.dry_now(), "Refills is the other way round: dry until the flag is set")
	Campaign.set_flag("cistern_drained")
	ok(not gate.dry_now(), "and flooded from then on")
	gate.free()
