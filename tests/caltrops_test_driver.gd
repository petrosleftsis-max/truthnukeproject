extends "res://FieldHarness.gd"
## Caltrops (the designer, 2026-12-11: "do caltrops too, they can co exist with other zones like elemental ones"): a secondary action of
## Cyrus's, a patch that hurts anybody at each step taken on it and nobody standing or flying there, one at a time, lying beside fire,
## grease and whatever else is there; what is said of it, how a walk and the AI go round it, and somebody big treading on it.

const CALTROPS := "caltrops"
## A barrel's tile in the TileSet.
const BARREL := Vector2i(5, 2)


func suite() -> String:
	return "caltrops"


func time_limit() -> float:
	return 180.0


func run_sections():
	await open_fight()
	if not lay_the_field():
		ok(false, "open ground to strew")
		await close_fight()
		return
	the_move()
	await strewn()
	await walked()
	await beside_fire()
	await one_at_a_time()
	somebody_big()
	await broken_under_them()
	await round_them()
	the_ai()
	said()
	await close_fight()


func skill() -> SkillDefinition:
	return SkillDatabase.skills[CALTROPS]


func clean():
	combat.zones.clear()
	combat.burnt_out.clear()
	bench()
	for comb in combat.combatants:
		if comb.has("stats"):
			comb.hp = 900


## `comb` up, with plenty of walking in them.
func up(comb: Dictionary, tile: Vector2i):
	put(comb, tile)
	give_turn(comb)
	controller.controlled_node.position = combat.sprite_point(comb)
	controller.set_movement(40)
	controller.update_points_weight()


func lay(key: String, at: Vector2i, by: Dictionary):
	var what: SkillDefinition = SkillDatabase.skills[key]
	for effect in what.effects:
		if effect != null and effect.type == EffectDefinition.EffectType.ZONE:
			combat.lay_zone(by, effect, Combat.get_diamond_tiles(at, what.aoe_radius), what)


## What one step on them costs `comb`.
func a_step(by: Dictionary, comb: Dictionary) -> int:
	return maxi(roundi(Stats.final_damage(combat.power_behind(by, skill()) * skill().effects[0].zone_turn_damage,
		combat.damage_taken_multiplier(comb, Damage.Type.METAL), combat.stat_of(comb, Stats.Type.DEFENSE))), 1)


func the_move():
	log_line("======== the move ========")
	var cyrus := who("cyrus")
	ok(cyrus.skill_list.has(CALTROPS) and skill().is_secondary and not skill().deals_damage, "Cyrus's, a secondary action")
	ok(skill().required_level == 8, "from level 8", "%d" % skill().required_level)
	for level in [8, 14, 18, 32, 64]:
		log_line("  at level %d, a step against Defense 15: %d" % [level,
			roundi(Stats.final_damage(Stats.base_damage(Stats.main_stat_at(level)) * skill().effects[0].zone_turn_damage, 1.0, 15))])


func strewn():
	log_line("======== strewn over the ground ========")
	clean()
	var cyrus := who("cyrus")
	var foe: Dictionary = foes()[0]
	put(cyrus, spot(4, 3))
	put(foe, spot(8, 3))
	give_turn(cyrus)
	# Somewhere still to walk, or his turn would be over with it.
	controller.set_movement(5)
	var said := []
	var hears := func(text): said.append(text)
	combat.update_information.connect(hears)
	await combat.use_skill(CALTROPS, cyrus, spot(8, 3), false, true)
	combat.update_information.disconnect(hears)
	ok(combat.zones.size() == 1 and combat.zones[0].tiles.size() == 5, "five tiles of it", "%s" % [combat.zones.map(func(zone): return zone.tiles)])
	ok(foe.hp == 900 and foe.status_effects.is_empty(), "whoever it lands round is not hurt by it landing")
	ok(not said.any(func(line): return "miss" in line.to_lower()), "nor missed", "%s" % [said])
	ok(cyrus.secondary_used_this_turn and not cyrus.skill_used_this_turn, "his secondary action, and not his main one")
	ok(said.any(func(line): return "Caltrops stay on the ground" in line), "said as several", "%s" % [said])
	var held: Array = controller.combat.zone_tiles()
	ok(held.size() == 1 and held[0].litter == EffectDefinition.ZoneLitter.CALTROPS, "and the board is told what lies there")
	# Wherever somebody can stand: at the field's edge, none on the wall; on walls alone, not at all; on a barrel, yes.
	combat.zones.clear()
	lay(CALTROPS, spot(8, 0), cyrus)
	ok(combat.zones.size() == 1 and combat.zones[0].tiles.size() == 4 and not combat.zones[0].tiles.has(spot(8, -1)), "none of it on a wall",
		"%s" % [combat.zones.map(func(zone): return zone.tiles)])
	var walls := [spot(8, -1), spot(7, -1)]
	ok(combat.floor_to_strew(walls).is_empty() and combat.refusal_for(cyrus, skill(), spot(8, 0)) == "", "  and walls alone are no place for it",
		"%s" % combat.refusal_for(cyrus, skill(), spot(8, 0)))
	tile_map.set_cell(0, spot(8, 1), floor_source, BARREL, 0)
	controller.retile(spot(8, 1))
	ok(combat.is_high(spot(8, 1)) and combat.floor_to_strew([spot(8, 1)]).size() == 1, "  a barrel is one, since somebody can climb it")
	combat.zones.clear()
	lay(CALTROPS, spot(8, 1), cyrus)
	ok(combat.zones[0].tiles.has(spot(8, 1)), "  and some lie on it")
	foe.hp = 900
	combat.zones_under_step(foe, spot(8, 1), spot(8, 2))
	ok(foe.hp < 900, "  which whoever gets up there treads on", "%d" % (900 - foe.hp))
	foe.hp = 900
	# Getting up there is still a climb: not for anybody on foot, for Cyrus.
	var enfina := who("enfina")
	var from: Vector2i = enfina.position
	put(enfina, spot(7, 1))
	var afoot: Dictionary = controller.get_reachable_tiles(spot(7, 1), enfina.get("movement_class", 0), 3, enfina)
	put(enfina, from)
	put(cyrus, spot(7, 1))
	var climbing: Dictionary = controller.get_reachable_tiles(spot(7, 1), cyrus.get("movement_class", 0), 3, cyrus)
	put(cyrus, spot(4, 3))
	ok(not afoot.has(spot(8, 1)) and climbing.has(spot(8, 1)), "  and it still has to be climbed: not by Enfina, by Cyrus")
	tile_map.set_cell(0, spot(8, 1), floor_source, floor_atlas, floor_alternative)
	controller.retile(spot(8, 1))
	# As they were, for what comes next.
	combat.zones.clear()
	lay(CALTROPS, spot(8, 3), cyrus)


func walked():
	log_line("======== walked over ========")
	var cyrus := who("cyrus")
	var foe: Dictionary = foes()[0]
	var each := a_step(cyrus, foe)
	# Standing in the middle of it, its turn begins and ends.
	combat._zones_on_their_turn(foe)
	combat._zones_at_turn_end(foe)
	ok(foe.hp == 900, "standing on them does nothing")
	up(foe, spot(8, 3))
	await controller.ai_move(spot(11, 3))
	# The two diagonal steps around the last patch cost the same as walking straight.
	ok(foe.position == spot(11, 3) and foe.hp == 900, "out by the clear route at equal cost")
	# Still test the original damage expectation when the straight route is taken.
	up(foe, spot(8, 3))
	controller.walk_along(range(8, 12).map(func(x): return spot(x, 3)))
	while not controller._arrived:
		await settle(1)
	ok(foe.position == spot(11, 3) and 900 - foe.hp == each, "out of the middle: one step on them, one off", "%d of %d at %s" % [900 - foe.hp, each, foe.position])
	foe.hp = 900
	# Straight through, with walls of nothing to go round by: told to take that way.
	up(foe, spot(11, 3))
	controller.walk_along(range(0, 7).map(func(step): return spot(11 - step, 3)))
	while not controller._arrived:
		await settle(1)
	ok(900 - foe.hp == each * 3, "straight across, three steps on them", "%d of %d" % [900 - foe.hp, each])
	var enfina := who("enfina")
	enfina.hp = 900
	combat.zones_under_step(enfina, spot(8, 3), spot(8, 2))
	ok(900 - enfina.hp == a_step(cyrus, enfina), "a friend is hurt as well")
	combat.zones_under_step(cyrus, spot(8, 3), spot(8, 2))
	ok(cyrus.hp < 900, "and so is he")
	var class_before = foe.get("movement_class", 0)
	foe.movement_class = 1
	foe.hp = 900
	combat.zones_under_step(foe, spot(8, 3), spot(8, 2))
	ok(foe.hp == 900, "somebody flying over them is not")
	foe.movement_class = class_before


func beside_fire():
	log_line("======== beside other zones ========")
	clean()
	var cyrus := who("cyrus")
	var prometheus := who("prometheus")
	var foe: Dictionary = foes()[0]
	put(cyrus, spot(3, 3))
	lay(CALTROPS, spot(8, 3), cyrus)
	lay("burner", spot(8, 3), prometheus)
	ok(combat.zones_at(spot(8, 3)).size() == 2, "fire and caltrops on the same tile", "%s" % [combat.zones.map(func(zone): return zone.name)])
	var titles: Array = combat.ground_said(spot(8, 3)).map(func(one): return one.title)
	ok(titles.has("Caltrops") and titles.has("Burner"), "the pointer says both", "%s" % [titles])
	foe.hp = 900
	var metal := a_step(cyrus, foe)
	var hurts := []
	var hears := func(text): hurts.append(text)
	combat.update_information.connect(hears)
	combat.zones_under_step(foe, spot(8, 3), spot(8, 2))
	combat.update_information.disconnect(hears)
	ok(900 - foe.hp > metal and hurts.any(func(line): return "Caltrops deal" in line) and hurts.any(func(line): return "Burner deals" in line),
		"one step, and each of them hurts", "%d, %d of it metal" % [900 - foe.hp, metal])
	# Grease under them goes up, and they lie on in the fire.
	clean()
	lay("grease", spot(8, 3), prometheus)
	lay(CALTROPS, spot(8, 3), cyrus)
	ok(combat.zones.size() == 2, "strewn over grease, both are there")
	combat._fire_touches([spot(8, 3)], prometheus)
	var now: Array = combat.zones.map(func(zone): return zone.name)
	ok(now.has("Caltrops") and now.has("Burner") and not now.has("Grease"), "the grease goes up, and they stay", "%s" % [now])
	# Water, wind, the dark.
	for key in ["river_flow", "wind_swoon", "crystalise", "storm_cloud", "light_void"]:
		clean()
		lay(CALTROPS, spot(8, 3), cyrus)
		lay(key, spot(8, 3), prometheus)
		ok(combat.zones_at(spot(8, 3)).size() == 2, "and with %s" % SkillDatabase.skills[key].name)
	# No spell made them.
	clean()
	lay(CALTROPS, spot(8, 3), cyrus)
	lay("burner", spot(8, 3), prometheus)
	combat.dispel_zones_at(foe, spot(8, 3), SkillDatabase.skills["dispel_magic"])
	ok(combat.zones.map(func(zone): return zone.name) == ["Caltrops"], "Dispel Magic takes the fire and leaves them", "%s" % [combat.zones.map(func(zone): return zone.name)])
	# Three of his turns.
	for turn in 2:
		combat._zones_at_turn_start(cyrus)
	ok(combat.zones.size() == 1, "there on his third turn")
	combat._zones_at_turn_start(cyrus)
	ok(combat.zones.is_empty(), "and gone as the next begins")
	await settle(1)


func one_at_a_time():
	log_line("======== one patch at a time ========")
	clean()
	var cyrus := who("cyrus")
	put(cyrus, spot(4, 3))
	lay("burner", spot(6, 5), who("prometheus"))
	for at in [spot(7, 2), spot(4, 5)]:
		give_turn(cyrus)
		await combat.use_skill(CALTROPS, cyrus, at, false, true)
	var his: Array = combat.zones.filter(func(zone): return zone.name == "Caltrops")
	ok(his.size() == 1 and spot(4, 5) in his[0].tiles, "a second takes the first one's place")
	ok(combat.zones.size() == 2, "and nobody else's")


func somebody_big():
	log_line("======== somebody big ========")
	clean()
	var cyrus := who("cyrus")
	var foe: Dictionary = foes()[0]
	lay(CALTROPS, spot(8, 3), cyrus)
	var each := a_step(cyrus, foe)
	foe["span"] = 2
	foe.hp = 900
	# The square comes on with its right-hand side: never its own corner.
	combat.zones_under_step(foe, spot(6, 3), spot(5, 3))
	ok(900 - foe.hp == each, "any part of them treading on it counts, once a step", "%d of %d" % [900 - foe.hp, each])
	foe.hp = 900
	combat.zones_under_step(foe, spot(9, 3), spot(8, 3))
	ok(foe.hp == 900, "and what they already stood on does not", "%d" % (900 - foe.hp))
	foe["span"] = 1


## The designer, 2026-12-11: "If for example there are caltrops on a barrel and then enfina breaks it, then in this example she takes
## the damage but then destroys the caltrops on the same tile as the barrel she just destroyed."
func broken_under_them():
	log_line("======== a barrel broken under them ========")
	var cyrus := who("cyrus")
	var enfina := who("enfina")
	var barrel := spot(8, 3)
	var ways := ["walked through", "charged through", "broken from beside it"]
	for way in ways.size():
		log_line("  -- " + ways[way])
		clean()
		put(cyrus, spot(2, 5))
		put(foes()[0], spot(13, 0))
		put(enfina, spot(7, 3))
		enfina.max_hp = 900
		enfina.hp = 900
		enfina.stats[Stats.Type.PHYSICAL] = 60
		tile_map.set_cell(0, barrel, floor_source, BARREL, 0)
		controller.retile(barrel)
		combat._breakables_read = false
		ok(combat.is_breakable_tile(barrel), "a barrel stands there")
		lay(CALTROPS, barrel, cyrus)
		var each := a_step(cyrus, enfina)
		var said := []
		var hears := func(text): said.append(text)
		combat.update_information.connect(hears)
		match way:
			0:
				combat.put_condition(enfina, load(Combat.BURN_CONDITION), 3, "")
				enfina.position = barrel
				combat.burst_through(enfina, barrel, Vector2i.RIGHT)
				combat.zones_under_step(enfina, barrel, spot(7, 3))
				enfina.position = spot(7, 3)
			1:
				give_turn(enfina)
				var charge: SkillDefinition = SkillDatabase.skills.breakthrough
				var foreseen: Dictionary = combat.charge_outcome(enfina, charge, spot(8, 3))
				ok(foreseen.strewn == each and foreseen.smashed == [barrel], "the prompt knows what it will cost her", "%s" % foreseen)
				await combat.use_skill("breakthrough", enfina, spot(8, 3), false)
			2:
				combat.hurt_tile(barrel, 9999, enfina)
		combat.update_information.disconnect(hears)
		ok(not combat.is_breakable_tile(barrel), "the barrel is broken", "%s" % [said])
		ok(900 - enfina.hp == (0 if way == 2 else each), "she is %s" % ("not hurt, not having trodden on them" if way == 2 else "hurt by those on it, once"), "%d, %d a step" % [900 - enfina.hp, each])
		ok(combat.zones.size() == 1 and combat.zones[0].tiles.size() == 4 and not barrel in combat.zones[0].tiles, "and they are destroyed, the rest lying where they were",
			"%s" % [combat.zones.map(func(zone): return zone.tiles)])
		ok(said.any(func(line): return line.contains("Caltrops on it are destroyed")), "which is said", "%s" % [said])
		tile_map.set_cell(0, barrel, floor_source, floor_atlas, floor_alternative)
		controller.retile(barrel)
	enfina.status_effects.clear()


func round_them():
	log_line("======== going round ========")
	clean()
	var cyrus := who("cyrus")
	var enfina := who("enfina")
	lay(CALTROPS, spot(8, 2), cyrus)
	for walker in [enfina, cyrus]:
		walker.hp = 900
		up(walker, spot(5, 1))
		# A corner's worth of ways as long as each other, through them and round.
		controller.find_path(spot(11, 5))
		var tiles: Array = Array(controller._path).map(func(point): return tile_map.local_to_map(point))
		var length: int = tiles.size()
		ok(tiles.size() > 1 and not tiles.any(func(tile): return tile in combat.zones[0].tiles), "%s keeps off them" % walker.name, "%s" % [tiles])
		var kept: Array = combat.zones.duplicate()
		combat.zones.clear()
		controller.update_points_weight()
		controller.find_path(spot(11, 5))
		ok(controller._path.size() == length, "by a way no longer than the one without them", "%d, %d" % [length, controller._path.size()])
		combat.zones.assign(kept)
		put(walker, spot(0 if walker == enfina else 2, FIELD.y - 1))
	# Straight across, round them is longer: the walk goes as it always did.
	up(enfina, spot(5, 2))
	controller.find_path(spot(11, 2))
	ok(controller._path.size() == 7, "and never by a longer one", "%d" % controller._path.size())


func the_ai():
	log_line("======== whoever the AI plays ========")
	clean()
	var cyrus := who("cyrus")
	var foe: Dictionary = foes()[0]
	var knew = foe.get("ai_knows", 0)
	lay(CALTROPS, spot(8, 3), cyrus)
	put(foe, spot(8, 3))
	foe["ai_knows"] = CombatantDefinition.AiKnows.GROUND
	var ground: Dictionary = combat._ai_ground_map(foe)
	ok(ground.get(spot(8, 3), 0.0) == 0.0, "standing on them it is in no hurry to leave")
	ok(ground.get(spot(8, 2), 0.0) < 0.0, "and it would rather not tread on more", "%s" % ground)
	ok(combat.tiles_that_hurt(foe).size() == 5, "it looks where it walks")
	put(foe, spot(12, 3))
	ok(combat._ai_ground_map(foe).get(spot(8, 3), 0.0) < 0.0, "nor come to stand there")
	foe["ai_knows"] = 0
	ok(combat.tiles_that_hurt(foe).is_empty(), "one that knows nothing of its ground walks straight in")
	foe["ai_knows"] = knew


func said():
	log_line("======== what is said of them ========")
	clean()
	var cyrus := who("cyrus")
	lay(CALTROPS, spot(8, 3), cyrus)
	var lines: Array = combat.zone_lines(combat.zones[0])
	log_line("  on the ground: %s" % [lines])
	ok(lines.any(func(line): return line.begins_with("At each step onto it, anybody not flying") and "metal damage" in line), "the pointer says when and how much")
	ok(not lines.any(func(line): return "Starting a turn" in line), "and nothing of starting a turn there")
	var facts: Array = CharacterSheet.facts_of(skill(), cyrus)
	log_line("  on the sheet: %s" % [facts])
	ok(facts.has("x0.3 Metal a step"), "the sheet says what a step does")
	var details: String = combat.game_ui.details_of(skill(), cyrus)
	log_line("  the tooltip: %s" % details.replace("\n", " / "))
	ok("at each step onto it, but not fliers" in details and "Scales with: Self" in details and "Targets: The ground" in details and not "Hit chance" in details, "and the tooltip")
