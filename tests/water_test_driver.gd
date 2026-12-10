extends "res://StealthHarness.gd"
## Water in a fight (Combat "Water"; the designer's picks of 2026-12-07 from docs/proposals_2026-12-04_elements.md section 1):
## the TileSet's Water (shallow waded at twice the movement, deep shut to walkers and seen over), soaking on contact, plasma
## running through a whole body of water, ice freezing it to walk on for three rounds, fire and the rounds melting it, and a
## WaterPatch in a fight's terrain counting as water too.

const WATCHER := "res://data/encounters/encounter_03_watcher.tres"
const PARTY := ["enfina", "cyrus", "prometheus", "alithia"]
const FROZEN := preload("res://data/conditions/frozen.tres")
const WATER_ATLAS := Vector2i(6, 0)
const PATCH_SIZE := Vector2i(8, 6)
var game = null
var combat: Combat = null
var controller = null
var terrain: Node = null
var tile_map: TileMap = null
## The top-left of the open ground the water is painted on: shallow at 1..4 x 1..3, deep down column 5 beside it, a puddle of its
## own at 7,5.
var origin := Vector2i.ZERO


func suite() -> String:
	return "water"


func time_limit() -> float:
	return 180.0


func run_sections():
	await open_fight()
	if not find_open_ground():
		ok(false, "open ground to paint the water on")
		await close_fight()
		return
	paint()
	the_ground()
	wading()
	soaking()
	await plasma()
	await ice()
	fire_and_time()
	thawed_under_them()
	a_patch()
	await close_fight()


func spot(x: int, y: int) -> Vector2i:
	return origin + Vector2i(x, y)


func shallow_tiles() -> Array:
	var tiles := []
	for x in range(1, 5):
		for y in range(1, 4):
			tiles.append(spot(x, y))
	return tiles


func deep_tiles() -> Array:
	return [spot(5, 1), spot(5, 2), spot(5, 3)]


func open_fight():
	Campaign.reset()
	Campaign.set_party(PARTY, 32)
	Campaign.calendar_minutes = 720
	Campaign.set_weather("clear", 3)
	Campaign.current_map = "res://maps/crossroads_explore.tscn"
	Campaign.return_to_position = true
	var encounter: EncounterDefinition = load(WATCHER).duplicate()
	encounter.time_of_day = -1
	encounter.boss_reveal = false
	Campaign.current_encounter = encounter
	game = load("res://scenes/game.tscn").instantiate()
	get_tree().root.add_child(game)
	await settle(6)
	combat = game.get_node("VisualCombat")
	controller = game.get_node("Controller")
	terrain = game.get_node("Terrain")
	tile_map = terrain.get_node("TileMap")
	if combat.deployment_active:
		combat.finish_deployment()
		await settle(2)
	for comb in combat.combatants:
		comb.reaction_used = true
		if comb.has("stats"):
			comb.hp = 900
			comb.max_hp = 900


func close_fight():
	if game != null and is_instance_valid(game):
		game.queue_free()
		await settle(3)
	game = null
	combat = null


func who(key: String) -> Dictionary:
	for comb in combat.combatants:
		if comb.get("combatant_key", "") == key and not comb.get("illusion", false):
			return comb
	return {}


func foes() -> Array:
	return combat.combatants.filter(func(comb): return comb.side == 1 and comb.alive and not comb.has("object") and not comb.get("illusion", false))


func give_turn(comb: Dictionary):
	combat.current_combatant = combat.combatants.find(comb)
	controller.set_controlled_combatant(comb)
	controller.action_locked = false
	comb.skill_used_this_turn = false
	comb.secondary_used_this_turn = false


func put(comb: Dictionary, tile: Vector2i):
	comb.position = tile
	comb.sprite.position = combat.sprite_point(comb)
	controller.refresh_occupancy()


func soaked(comb: Dictionary) -> bool:
	return combat._carries(comb, Combat.SOAKED)


func dry_everybody():
	for comb in combat.combatants:
		if comb.has("status_effects"):
			comb.status_effects = comb.status_effects.filter(func(entry): return entry.get("condition") != Combat.SOAKED and entry.get("condition") != FROZEN)


## Everybody off the painted ground but those to be placed: the party along a dry row, the foes further off.
func clear_the_patch():
	for comb in combat.combatants:
		if comb.has("object") or not comb.get("alive", false):
			continue
		if Combat.tiles_of(comb).any(func(tile): return Rect2i(origin, PATCH_SIZE).has_point(tile)):
			put(comb, far_tile_for(comb))


func far_tile_for(comb: Dictionary) -> Vector2i:
	var region: Rect2i = controller._astargrid.region
	for y in range(region.position.y, region.end.y):
		for x in range(region.position.x, region.end.x):
			var tile := Vector2i(x, y)
			if Rect2i(origin - Vector2i(2, 2), PATCH_SIZE + Vector2i(4, 4)).has_point(tile):
				continue
			if controller.is_on_map(tile) and combat.can_land_on(comb, tile) and combat.get_combatant_at(tile).is_empty():
				return tile
	return comb.position


## Somewhere PATCH_SIZE on the map with nothing that breaks, as little standing in the way as there is, and none of the map's own
## water about it; laid as plain floor (what the first of the party stands on), everybody moved off it, for the water to be painted on.
func find_open_ground() -> bool:
	var region: Rect2i = controller._astargrid.region
	var best := -1
	for y in range(region.position.y + 1, region.end.y - PATCH_SIZE.y - 1):
		for x in range(region.position.x + 1, region.end.x - PATCH_SIZE.x - 1):
			var blocked := 0
			var fits := true
			for dy in range(-1, PATCH_SIZE.y + 1):
				for dx in range(-1, PATCH_SIZE.x + 1):
					var tile := Vector2i(x + dx, y + dy)
					if not controller.is_on_map(tile) or combat.is_breakable_tile(tile) or combat.water_at(tile) != Combat.Water.NONE \
							or not combat.zones_at(tile).is_empty():
						fits = false
						break
					if controller.is_tile_blocking(tile, 0):
						blocked += 1
				if not fits:
					break
			if fits and (best < 0 or blocked < best):
				best = blocked
				origin = Vector2i(x, y)
	if best < 0:
		return false
	log_line("the water goes at %s, over %d tiles that stood in the way" % [origin, best])
	var floor_at: Vector2i = who("enfina").position
	var atlas: Vector2i = tile_map.get_cell_atlas_coords(0, floor_at)
	var alternative: int = tile_map.get_cell_alternative_tile(0, floor_at)
	var source: int = tile_map.get_cell_source_id(0, floor_at)
	for dy in PATCH_SIZE.y:
		for dx in PATCH_SIZE.x:
			var tile := origin + Vector2i(dx, dy)
			tile_map.set_cell(0, tile, source, atlas, alternative)
			controller.retile(tile)
	clear_the_patch()
	return true


func paint():
	for tile in shallow_tiles() + [spot(7, 5)]:
		tile_map.set_cell(0, tile, 0, WATER_ATLAS, 1)
		controller.retile(tile)
	for tile in deep_tiles():
		tile_map.set_cell(0, tile, 0, WATER_ATLAS, 0)
		controller.retile(tile)
	combat._begin_water(terrain, tile_map)
	controller.refresh_occupancy()


func the_ground():
	log_line("======== the TileSet's Water ========")
	ok(Combat.water_on(tile_map, spot(1, 1)) == Combat.Water.SHALLOW and Combat.water_on(tile_map, spot(5, 1)) == Combat.Water.DEEP
		and Combat.water_on(tile_map, spot(0, 0)) == Combat.Water.NONE, "the TileSet says where the water is, shallow or deep")
	ok(combat.water_at(spot(2, 2)) == Combat.Water.SHALLOW and combat.water_at(spot(5, 2)) == Combat.Water.DEEP and combat.water_at(spot(6, 2)) == Combat.Water.NONE,
		"and the fight reads it")
	ok(not controller.is_tile_blocking(spot(2, 2), 0), "shallow water is walked into")
	ok(controller.is_tile_blocking(spot(5, 2), 0) and not controller.is_tile_blocking(spot(5, 2), 1) and not controller.terrain_blocks_sight(spot(5, 2), 0),
		"deep water stops walkers, not fliers, and is seen over")
	var body := combat.water_body(spot(1, 1))
	ok(body.size() == 15 and body.has(spot(5, 3)) and not body.has(spot(7, 5)), "a body of water is every water tile joined to it side by side, deep or shallow",
		"%d tiles" % body.size())
	ok(combat.water_body(spot(7, 5)).size() == 1 and combat.water_body(spot(0, 0)).is_empty(), "a puddle apart is a body of its own; dry ground none")
	var said: Array = combat.ground_said(spot(2, 2))
	ok(said.any(func(entry): return entry.title == "Shallow water"), "the pointer on it says what it is", "%s" % [said])
	ok(combat.ground_said(spot(5, 2)).any(func(entry): return entry.title == "Deep water"), "and deep water too")
	log_line("")


func wading():
	log_line("======== wading ========")
	clear_the_patch()
	var enfina := who("enfina")
	put(enfina, spot(0, 1))
	give_turn(enfina)
	ok(combat.hem_cost(enfina, spot(1, 1)) == 2 and combat.hem_cost(enfina, spot(0, 2)) == 1, "a step into shallow water costs twice the movement; dry ground once")
	var reach: Dictionary = controller.get_reachable_tiles(enfina.position, 0, 12, enfina)
	ok(int(reach.get(spot(1, 1), -1)) == 2, "and her walk pays it", "%s" % reach.get(spot(1, 1), "not reached"))
	ok(not reach.has(spot(5, 2)), "no walk ends in deep water")
	var flier := enfina.duplicate()
	flier["movement_class"] = 1
	ok(combat.hem_cost(flier, spot(1, 1)) == 1, "a flier pays nothing over it")
	ok(combat.wading_tiles(enfina).has(spot(1, 1)) and combat.wading_tiles(flier).is_empty(), "the walk goes round it where that is no dearer, but not a flier's")
	log_line("")


func soaking():
	log_line("======== soaking ========")
	clear_the_patch()
	dry_everybody()
	var enfina := who("enfina")
	var cyrus := who("cyrus")
	var alithia := who("alithia")
	put(enfina, spot(1, 1))
	ok(not soaked(enfina), "put there by hand, nothing yet")
	combat.sync_zones()
	ok(soaked(enfina) and combat.in_water(enfina), "the moment she is in it - after a step, a move, a turn's start - she is soaked")
	put(enfina, spot(0, 1))
	combat.sync_zones()
	ok(soaked(enfina) and not combat.in_water(enfina), "out of it, she stays soaked till it dries off")
	put(cyrus, spot(2, 1))
	give_turn(cyrus)
	combat.end_of_turn_effects(cyrus)
	var entry: Array = cyrus.status_effects.filter(func(each): return each.get("condition") == Combat.SOAKED)
	ok(not entry.is_empty() and int(entry[0].duration) == Combat.SOAKED.duration, "ending a turn in it soaks him for as long as starting one would",
		"%s" % [entry])
	var was: int = int(entry[0].duration) if not entry.is_empty() else -1
	combat.sync_zones()
	ok(not entry.is_empty() and int(entry[0].duration) >= was, "and standing on in it keeps it on him")
	alithia["movement_class"] = 1
	put(alithia, spot(3, 1))
	combat.sync_zones()
	ok(not soaked(alithia) and not combat.in_water(alithia), "flying over it, nobody is wet")
	alithia["movement_class"] = 0
	put(alithia, spot(0, 3))
	log_line("")


## A plasma blow of `user`'s for the suite: sure to land, from anywhere.
func zap(element: int, radius: int = 0) -> SkillDefinition:
	var skill: SkillDefinition = SkillDatabase.skills["greatsword_attack"].duplicate(true)
	skill.damage_type = element
	skill.deals_damage = true
	skill.effects = []
	skill.max_range = 99
	skill.min_range = 0
	skill.melee = false
	skill.respects_blocking = false
	skill.accuracy = 100
	skill.uses_stat_contest = false
	skill.aoe_radius = radius
	return skill


func use(user: Dictionary, skill: SkillDefinition, aim: Vector2i):
	SkillDatabase.skills["_water_test"] = skill
	user.skill_list.append("_water_test")
	var aim_was = user.get("accuracy", null)
	user["accuracy"] = 200
	give_turn(user)
	await combat.use_skill("_water_test", user, aim, false)
	await settle(3)
	user.skill_list.erase("_water_test")
	if aim_was == null:
		user.erase("accuracy")
	else:
		user["accuracy"] = aim_was
	SkillDatabase.skills.erase("_water_test")


func plasma():
	log_line("======== plasma through the water ========")
	clear_the_patch()
	dry_everybody()
	var enfina := who("enfina")
	var cyrus := who("cyrus")
	var prometheus := who("prometheus")
	var alithia := who("alithia")
	var others: Array = foes()
	var near: Dictionary = others[0]
	var beside: Dictionary = others[1] if others.size() > 1 else {}
	var apart: Dictionary = others[2] if others.size() > 2 else {}
	put(near, spot(3, 2))
	put(enfina, spot(1, 1))
	put(cyrus, spot(4, 3))
	put(prometheus, spot(1, 3))
	put(alithia, spot(6, 1))
	if not beside.is_empty():
		put(beside, spot(2, 1))
	if not apart.is_empty():
		put(apart, spot(7, 5))
	combat.sync_zones()
	var bolt := zap(Damage.Type.PLASMA)
	ok(combat.conducts(prometheus, bolt) and not combat.conducts(prometheus, zap(Damage.Type.FIRE)), "a plasma blow runs through water; a fire one does not")
	var notes: Array = combat.weather_notes(prometheus, bolt, near.position, [near])
	ok(notes.any(func(note): return note.text.begins_with("Plasma through the water")), "the aim prompt says so", "%s" % [notes])
	var before := {}
	for comb in [enfina, cyrus, near, prometheus, alithia, beside, apart]:
		if not comb.is_empty():
			before[comb.id] = comb.hp
	await use(prometheus, bolt, near.position)
	var lost := func(comb: Dictionary) -> int: return int(before.get(comb.id, comb.hp)) - comb.hp
	ok(lost.call(near) > 0, "the blow lands on the one it is aimed at", "%d" % lost.call(near))
	if not beside.is_empty():
		ok(lost.call(beside) > 0, "and runs on through the water to their own side", "%d" % lost.call(beside))
	ok(lost.call(enfina) > 0 and lost.call(cyrus) > 0, "and to the other side, the whole body of water over", "%d, %d" % [lost.call(enfina), lost.call(cyrus)])
	ok(lost.call(prometheus) > 0, "and to its own user, standing in the same water", "%d" % lost.call(prometheus))
	ok(lost.call(alithia) == 0, "not to anybody on dry ground")
	if not apart.is_empty():
		ok(lost.call(apart) == 0, "nor to anybody in another puddle")
	var reached := combat.conducted_to([[enfina, 0.5], [cyrus, 0.25]])
	ok(reached.has(near.id) and is_equal_approx(float(reached[near.id][1]), 0.5) and not reached.has(enfina.id) and not reached.has(cyrus.id),
		"each caught once, at the hardest share that reached them, nobody the blow landed on")
	log_line("")


func ice():
	log_line("======== ice ========")
	clear_the_patch()
	dry_everybody()
	var cyrus := who("cyrus")
	var prometheus := who("prometheus")
	var near: Dictionary = foes()[0]
	put(cyrus, spot(2, 2))
	put(near, spot(3, 2))
	put(prometheus, spot(0, 5))
	combat.sync_zones()
	var frost := zap(Damage.Type.ICE, 1)
	ok(combat.freezes_water(prometheus, frost), "a move of ice freezes water")
	var puts_frozen: SkillDefinition = zap(Damage.Type.PHYSICAL)
	var chill := EffectDefinition.new()
	chill.type = EffectDefinition.EffectType.CONDITION
	chill.condition = FROZEN
	puts_frozen.effects = [chill]
	ok(combat.freezes_water(prometheus, puts_frozen) and not combat.freezes_water(prometheus, zap(Damage.Type.PHYSICAL)), "so does one that puts on Frozen; a plain blow does not")
	var notes: Array = combat.weather_notes(prometheus, frost, spot(3, 2), [cyrus, near])
	ok(notes.any(func(note): return note.text.begins_with("Freezes the water")), "the aim prompt says so", "%s" % [notes])
	await use(prometheus, frost, spot(3, 2))
	var area: Array = combat.get_impact_tiles(frost, prometheus.position, spot(3, 2), 0, Sizes.Size.HUMAN, prometheus)
	var frozen_over: Array = area.filter(func(tile): return combat._water.has(tile))
	ok(not frozen_over.is_empty() and frozen_over.all(func(tile): return combat.iced.has(tile)), "the water it lands on freezes over", "%s" % [frozen_over])
	ok(combat.iced.keys().all(func(tile): return tile in frozen_over), "and none it did not")
	ok(combat.water_at(spot(2, 2)) == Combat.Water.NONE and combat.water_body(spot(1, 1)).size() < 15, "ice is no water: not waded, and no way through for plasma")
	ok(combat.hem_cost(cyrus, spot(2, 2)) == 1, "walked on at a movement a step")
	ok(combat._carries(cyrus, FROZEN) and combat._carries(near, FROZEN), "whoever wades there as it freezes is Frozen into it")
	ok(combat.ground_said(spot(2, 2)).any(func(entry): return entry.title == "Ice"), "the pointer on it says it is ice")
	var thaws_at: int = int(combat.iced[spot(2, 2)])
	ok(thaws_at == combat.round_number + Combat.ICE_ROUNDS, "for three rounds", "%d at round %d" % [thaws_at, combat.round_number])
	# Deep water frozen is walked on.
	put(prometheus, spot(6, 5))
	await use(prometheus, zap(Damage.Type.ICE, 1), spot(5, 2))
	ok(deep_tiles().all(func(tile): return combat.iced.has(tile)), "deep water freezes too")
	ok(not controller.is_tile_blocking(spot(5, 2), 0) and combat.can_land_on(cyrus, spot(5, 2)), "and can be walked on, frozen")
	give_turn(cyrus)
	put(cyrus, spot(6, 2))
	give_turn(cyrus)
	var reach: Dictionary = controller.get_reachable_tiles(cyrus.position, 0, 12, cyrus)
	ok(reach.has(spot(5, 2)), "his walk goes onto it")
	log_line("")


func fire_and_time():
	log_line("======== fire, and time ========")
	var prometheus := who("prometheus")
	ok(combat.melts_ice(prometheus, zap(Damage.Type.FIRE)) and not combat.melts_ice(prometheus, zap(Damage.Type.ICE)), "fire melts ice")
	combat._fire_touches([spot(2, 2)], prometheus)
	ok(not combat.iced.has(spot(2, 2)) and combat.water_at(spot(2, 2)) == Combat.Water.SHALLOW, "fire on it melts it at once")
	var left: Array = combat.iced.keys()
	ok(not left.is_empty(), "and only where it touched", "%d still ice" % left.size())
	combat.round_number = int(combat.iced[left[0]]) - 1
	combat._ice_round_begins()
	ok(combat.iced.has(left[0]), "the ice holds until its time is up")
	combat.round_number += 1
	combat._ice_round_begins()
	ok(combat.iced.is_empty() and controller.is_tile_blocking(spot(5, 2), 0), "then it is water again, the deep shut to walkers again")
	log_line("")


func thawed_under_them():
	log_line("======== the ice gives way under somebody ========")
	clear_the_patch()
	dry_everybody()
	var enfina := who("enfina")
	combat._freeze_water_in(who("prometheus"), deep_tiles())
	ok(not controller.is_tile_blocking(spot(5, 2), 0), "the deep water frozen")
	# Said before it goes, and kept off by whoever thinks.
	for tile in deep_tiles():
		combat.iced[tile] = combat.round_number + 2
	ok(combat.thin_ice().is_empty() and combat.ice_shown().values().all(func(thin): return not thin), "whole, two rounds from going")
	var said := []
	var hear := func(text): said.append(text)
	combat.update_information.connect(hear)
	combat.round_number += 1
	combat._ice_round_begins()
	ok(combat.thin_ice().size() == deep_tiles().size() and combat.ice_shown().values().all(func(thin): return thin), "thin, a round from going")
	ok(said.any(func(text): return text.contains("The ice is cracking")), "and the log says it is cracking", str(said))
	ok(combat.ground_said(spot(5, 2))[0].lines.any(func(line): return line.contains("whoever is on it as it goes is lost")), "the pointer on it says what is under it", str(combat.ground_said(spot(5, 2))))
	var foe: Dictionary = foes()[0]
	ok(float(combat._ai_ground_map(foe).get(spot(5, 2), 0.0)) < 0.0, "an enemy counts it as ground to be off")
	# Whoever stands on it as it goes is lost: one of the party falls, to be brought back; an enemy is killed, not knocked out.
	put(enfina, spot(5, 2))
	put(foe, deep_tiles()[0] if deep_tiles()[0] != spot(5, 2) else deep_tiles()[1])
	var blaze := zap(Damage.Type.FIRE, 1)
	var notes: Array = combat.weather_notes(who("prometheus"), blaze, spot(5, 2), [enfina])
	ok(notes.any(func(note): return note.text.contains("Enfina") and note.text.contains("will fall into deep water")), "aiming fire at it says who will go", str(notes))
	said.clear()
	combat.round_number += 1
	combat._ice_round_begins()
	combat.update_information.disconnect(hear)
	ok(not enfina.alive and enfina.hp <= 0 and enfina.position == spot(5, 2), "the ice going, she goes under where she stood")
	ok(not foe.alive and foe.get("taken", "") == "", "and so does he: dead, not knocked out", str(foe.get("taken", "")))
	ok(said.any(func(text): return text.contains("falls through the ice into deep water")), "the log says so", str(said))
	ok(controller.is_tile_blocking(spot(5, 2), 0), "the deep water shut again")
	ok(is_same(combat.fallen_at(spot(5, 2), 0), enfina), "she can be reached where she went down")
	var up := EffectDefinition.new()
	up.type = EffectDefinition.EffectType.REVIVE
	up.revive_health = 0.5
	combat.revive(who("alithia"), enfina, up)
	ok(enfina.alive and not enfina.has("lost_to") and not controller.is_tile_blocking(enfina.position, 0), "and brought back, onto ground she can stand on", str(enfina.position))
	# Somebody who flies is not on it.
	combat._freeze_water_in(who("prometheus"), deep_tiles())
	put(enfina, spot(5, 2))
	var class_was: int = enfina.movement_class
	enfina.movement_class = 1
	combat._thaw(deep_tiles())
	ok(enfina.alive and enfina.position == spot(5, 2), "a flier over it stays over it")
	enfina.movement_class = class_was
	# And over the shallows it is only a soaking.
	combat._freeze_water_in(who("prometheus"), [spot(2, 2)])
	put(enfina, spot(2, 2))
	dry_everybody()
	combat._thaw([spot(2, 2)])
	ok(enfina.alive and enfina.position == spot(2, 2) and soaked(enfina), "through it into the shallows: wet, and on her feet")
	log_line("")


func a_patch():
	log_line("======== a WaterPatch in the fight's terrain ========")
	clear_the_patch()
	var patch := WaterPatch.new()
	patch.size_tiles = Vector2i(2, 1)
	terrain.add_child(patch)
	patch.global_position = tile_map.to_global(tile_map.map_to_local(spot(0, 5)))
	combat._begin_water(terrain, tile_map)
	ok(combat.water_at(spot(0, 5)) == Combat.Water.SHALLOW and combat.water_at(spot(1, 5)) == Combat.Water.SHALLOW, "a WaterPatch there is shallow water to the rules")
	ok(not controller.is_tile_blocking(spot(0, 5), 0), "and is waded")
	patch.deep = true
	combat._begin_water(terrain, tile_map)
	ok(combat.water_at(spot(0, 5)) == Combat.Water.DEEP and controller.is_tile_blocking(spot(0, 5), 0), "a deep one shuts its tiles to walkers")
	patch.queue_free()
	terrain.remove_child(patch)
	combat._begin_water(terrain, tile_map)
	ok(combat.water_at(spot(0, 5)) == Combat.Water.NONE and not controller.is_tile_blocking(spot(0, 5), 0), "gone, the ground is as painted again")
	ok(combat.water_at(spot(2, 2)) == Combat.Water.SHALLOW, "and the painted water is still water")
	log_line("")
