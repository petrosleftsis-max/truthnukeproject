extends "res://StealthHarness.gd"
## What is carried between a map, a save and a fight (campaign/Evergrove.gd; the reliability brief of 2026-12-24, Phase 2): every
## spell that is carried is cast for real in a fight, taken out of it, written to a save, read back and taken into the next; what
## only holds an enemy ends with its fight; what is laid on other ground than the map's; one Hound; Restart Stage; whoever falls or
## is not there; a map being left as something else happens on it; what lasts by its seconds alone (Quicken, Fly, Seeming, a
## flare, a lure, a double, made cover); and what is on a guard as he comes into a fight. Suite `grovetime` has the numbers of each.

const Grove = preload("res://campaign/Evergrove.gd")
const GroveMap = preload("res://exploration/GroveMap.gd")

## Fought on crossroads_terrain, the crossroads' own ground under another name.
const AMBUSH := "res://data/encounters/encounter_01_ambush.tres"
## Fought in the city: other ground than the crossroads.
const ELSEWHERE := "res://data/encounters/encounter_03_watcher.tres"
## Fought on laboratory_terrain, the laboratory's own ground under another name.
const LABORATORY := "res://maps/laboratory_explore.tscn"
const SAPPERS := "res://data/encounters/encounter_02_sappers.tres"
const SLOT := "carried_suite"
const BOOK := ["kindled_hound", "light_void", "shrink", "wall_of_stone", "blight", "company_unseen", "invisibility"]

var game = null
var battle: Combat = null


func suite() -> String:
	return "carried"


func time_limit() -> float:
	return 420.0


func run_sections():
	await fight_to_fight("kindled_hound", "restorative_aura")
	await fight_to_fight("light_void", "shared_burden")
	await fight_to_fight("shrink", "silence")
	await fight_to_fight("wall_of_stone", "daylight")
	await fight_to_fight("blight", "elemental_ward")
	await with_the_fight()
	await without_a_tether()
	await on_the_hound()
	await somebody_not_of_the_party()
	await dispelled_after()
	await other_ground()
	await what_lies_on_the_same_ground()
	await moved_before_it_starts()
	await caught_with_the_hound()
	await restarted()
	await the_familiars_caster()
	await only_the_hound_left()
	await the_company_cut_short()
	await leaving_as_they_are_seen()
	await off_by_the_rainbow()
	await by_their_seconds()
	await both_players_hurry()
	await a_body_in_made_cover()
	await where_nobody_stands()
	await a_guard_beckoned()
	await a_guard_who_comes_late()
	await what_a_fight_has_no_form_for()
	await a_guard_who_never_came()
	DirAccess.remove_absolute(SaveGame.path_of(SLOT))


## --- What the sections share ---


## A fresh run with nobody on a map: `keys` at level 18, Prometheus knowing what he can learn.
func a_party(keys: Array):
	Campaign.reset()
	Campaign.set_party(keys, 18)
	Campaign.learned_spells = {"prometheus": BOOK}
	Campaign.map_ground = MAP


## Into the fight `path` from the crossroads, or from `map`, with the party as it stands.
func into(path: String, map := MAP):
	Campaign.current_map = map
	Campaign.map_ground = map
	Campaign.return_to_position = true
	var fight: EncounterDefinition = load(path).duplicate(true)
	fight.boss_reveal = false
	# Nobody talks it over after: a conversation holds the map's time.
	fight.victory_dialogue = null
	Campaign.current_encounter = fight
	await fight_on()


func fight_on():
	game = load("res://scenes/game.tscn").instantiate()
	get_tree().root.add_child(game)
	await settle(6)
	battle = game.get_node("VisualCombat")
	for comb in battle.combatants:
		comb.reaction_used = true
		if comb.side == 1 and comb.has("stats"):
			for stat in comb.stats:
				comb.stats[stat] = 1


## The other side falls, and the fight ends as a won one does.
func win():
	if battle.deployment_active:
		battle.finish_deployment()
		await settle(2)
	for comb in battle.combatants.duplicate():
		if comb.side == 1 and comb.get("alive", false) and not comb.has("object"):
			comb.hp = 0
			battle.combatant_die(comb)
	if not battle.combat_over:
		await battle.combat_finish()
	await settle(2)


func away():
	if game != null and is_instance_valid(game):
		game.queue_free()
		await settle(3)
	MenuPause.clear(get_tree())
	Engine.time_scale = 1.0
	Campaign.return_to_position = false
	game = null
	battle = null


func who(key: String) -> Dictionary:
	return Grove.member(battle, key)


## `caster` casts `key` at `tile` as a player's turn does. Whether it holds on a tether of theirs.
func casts(key: String, caster: Dictionary, tile: Vector2i, end: Vector2i = NOWHERE) -> bool:
	if battle.deployment_active:
		battle.finish_deployment()
		await settle(2)
	battle.current_combatant = battle.combatants.find(caster)
	battle.controller.set_controlled_combatant(caster)
	battle.controller.action_locked = false
	battle.reaction_prompt = null
	caster.skill_used_this_turn = false
	caster.secondary_used_this_turn = false
	var gate: int = SkillDatabase.skills[key].spell_slot_level
	caster.spell_slots[gate] = maxi(caster.spell_slots[gate], 1)
	await battle.use_skill(key, caster, tile, false, false, end)
	battle.controller.action_locked = false
	return battle.holds_tether(caster) and caster.tether.skill == key


## Open ground in reach of `caster` for `skill`, nobody on it.
func open_tile(caster: Dictionary, skill: SkillDefinition) -> Vector2i:
	for tile in Grove.diamond(caster.position, mini(skill.max_range, 4)):
		if tile != caster.position and battle.get_combatant_at(tile).is_empty() and battle.can_land_on(caster, tile) \
				and battle.get_range_tiles(skill, caster.position, caster.get("movement_class", 0), caster).has(tile):
			return tile
	return NOWHERE


## Where `key` is aimed by `caster`, with `ally` beside them: [tile, end].
func aim(key: String, caster: Dictionary, ally: Dictionary) -> Array:
	var skill: SkillDefinition = SkillDatabase.skills[key]
	if key == "wall_of_stone":
		for tile in Grove.diamond(caster.position, 6):
			if not battle.get_range_tiles(skill, caster.position, caster.get("movement_class", 0), caster).has(tile):
				continue
			for to in Combat.wall_ends_from(skill.effects[0], tile):
				var line: Array = Combat.wall_line(skill.effects[0], tile, to)
				if line.size() == 3 and line.all(func(at): return battle.can_land_on(caster, at) and battle.get_combatant_at(at).is_empty()):
					return [tile, to]
		return [NOWHERE, NOWHERE]
	if key in ["shrink", "elemental_ward", "shared_burden", "daylight"]:
		return [ally.position, NOWHERE]
	if key == "restorative_aura":
		return [caster.position, NOWHERE]
	return [open_tile(caster, skill), NOWHERE]


## What `caster`'s tether holds in the fight now, as plain data to compare by.
func held_by(caster: Dictionary) -> Dictionary:
	if not battle.holds_tether(caster):
		return {}
	var id: int = caster.tether.id
	var found := {"skill": caster.tether.skill, "zones": [], "called": [], "on": []}
	for zone in battle.zones:
		if zone.get("tether_of") == id:
			var tiles: Array = zone.tiles.duplicate()
			tiles.sort()
			found.zones.append([zone.centre if not zone.follows else "with", tiles.size(), zone.follows])
	for comb in battle.combatants:
		if comb.get("alive", false) and comb.get("tether_of", -1) == id:
			found.called.append([comb.combatant_key, comb.position if comb.has("object") else "beside", comb.hp])
		for entry in comb.get("status_effects", []):
			# What the zone puts on whoever stands in it is the zone's.
			if entry.get("tether_of", -1) == id and not entry.has("zone_id"):
				found.on.append([comb.combatant_key, entry.stat, entry.get("amount", 0),
					entry.condition.resource_path if entry.get("condition") != null else ""])
	return found


func same(a, b) -> bool:
	return var_to_str(a) == var_to_str(b)


## Whether the two casters' records are there once each, on the map's clock and as plain data.
func kept(key: String, owner: String) -> Dictionary:
	var found := Grove.records().filter(func(item): return item.skill == key)
	ok(found.size() == 1, "%s: one record of it after the fight" % key, "%d" % found.size())
	if found.is_empty():
		return {}
	var text := var_to_str(found[0])
	ok(found[0].owner == owner and found[0].clock == "map" and not text.contains("Object(") and not text.contains("Resource("),
		"%s: %s's, by the map's clock, and plain data" % [key, owner])
	return found[0]


## --- Out of a fight, into a save, into the next fight, and out again ---


func fight_to_fight(his: String, hers: String):
	log_line("======== %s and %s ========" % [his, hers])
	a_party(["prometheus", "alithia"])
	await into(AMBUSH)
	var p := who("prometheus")
	var a := who("alithia")
	ok(not p.is_empty() and not a.is_empty(), "both are in the fight")
	var spells := [[his, p, a], [hers, a, p]]
	for each in spells:
		var at: Array = aim(each[0], each[1], each[2])
		ok(await casts(each[0], each[1], at[0], at[1]), "%s is cast, and held on a tether" % each[0], "at %s" % [at])
	var before := {}
	var bars := {}
	for each in spells:
		before[each[0]] = held_by(each[1])
		ok(not before[each[0]].is_empty() and not (before[each[0]].zones + before[each[0]].called + before[each[0]].on).is_empty(),
			"%s holds something" % each[0], str(before[each[0]]))
		# A blow each on whoever holds it.
		battle.lose_hp(each[1], 2)
		bars[each[0]] = each[1].tether.bar - each[1].tether.per_turn
	await win()
	var out := {}
	for each in spells:
		out[each[0]] = kept(each[0], each[1].combatant_key)
		if not out[each[0]].is_empty():
			ok(is_equal_approx(out[each[0]].bar, bars[each[0]]), "%s: the blow and the round are off its bar, once" % each[0],
				"%.2f, wanted %.2f" % [out[each[0]].bar, bars[each[0]]])
	await away()
	# Written, the game closed, and read back.
	var text := var_to_str(Campaign.evergrove)
	ok(SaveGame.write(SLOT, Campaign.snapshot(MAP, Vector2.ZERO), "manual"), "the run is saved")
	Campaign.evergrove = {}
	Campaign.evergrove = SaveGame.read(SLOT).get("state", {}).get("evergrove", {})
	ok(var_to_str(Campaign.evergrove) == text, "and read back the same")
	await into(AMBUSH)
	p = who("prometheus")
	a = who("alithia")
	spells = [[his, p, a], [hers, a, p]]
	for each in spells:
		var now := held_by(each[1])
		ok(same(now, before[each[0]]), "%s: the next fight has it as the last one left it" % each[0], "%s, was %s" % [now, before[each[0]]])
		ok(battle.holds_tether(each[1]) and is_equal_approx(each[1].tether.bar, out[each[0]].get("bar", -1.0)), "%s: with what was left of its tether" % each[0])
	await win()
	for each in spells:
		var last: Dictionary = out[each[0]]
		var again := kept(each[0], each[1].combatant_key)
		if not again.is_empty() and not last.is_empty():
			ok(is_equal_approx(again.bar, maxf(bars[each[0]] - again.per_turn, 0.0)), "%s: a round more off it after that one" % each[0], "%.2f" % again.bar)
	await away()
	log_line("")


## --- What ends with its fight ---


func with_the_fight():
	log_line("======== what only holds an enemy ends with the fight ========")
	for key in ["bewilder", "dread_visage", "ecstasy", "mesmerise", "sleep", "terror"]:
		a_party(["alithia", "prometheus"])
		await into(AMBUSH)
		var a := who("alithia")
		var foe: Dictionary = battle.combatants.filter(func(comb): return comb.side == 1 and comb.get("alive", false) and not comb.has("object"))[0]
		# Beside her, in a line.
		for tile in [a.position + Vector2i(2, 0), a.position + Vector2i(-2, 0), a.position + Vector2i(0, 2), a.position + Vector2i(0, -2)]:
			if battle.can_land_on(foe, tile) and battle.get_combatant_at(tile).is_empty():
				foe.position = tile
				break
		battle.controller.refresh_occupancy()
		if not a.skill_list.has(key):
			a.skill_list.append(key)
		var held: bool = await casts(key, a, foe.position)
		ok(held, "%s takes hold" % key, "at %s from %s" % [foe.position, a.position])
		await win()
		ok(Grove.records().is_empty(), "%s: nothing of it is carried out" % key, str(Grove.records()))
		await away()
	log_line("")


## Detect Magic and Invisibility, which hold no tether.
func without_a_tether():
	log_line("======== Detect Magic and Invisibility ========")
	a_party(["alithia", "prometheus"])
	await into(AMBUSH)
	var a := who("alithia")
	var p := who("prometheus")
	await casts("detect_magic", a, a.position)
	await casts("invisibility", p, a.position)
	ok(battle.party_sees_magic() and battle.is_invisible(a), "both are cast in the fight")
	await win()
	var seen := Grove.find("detect_magic")
	var veil := Grove.find("invisibility", "alithia")
	ok(not seen.is_empty() and seen.seconds == SkillDatabase.skills.detect_magic.outside_seconds - 6.0, "Detect Magic goes on after it, a round older", str(seen.get("seconds")))
	ok(not veil.is_empty() and veil.seconds == 594.0, "so does the invisibility", str(veil.get("seconds")))
	await away()
	SaveGame.write(SLOT, Campaign.snapshot(MAP, Vector2.ZERO), "manual")
	Campaign.evergrove = SaveGame.read(SLOT).get("state", {}).get("evergrove", {})
	await into(AMBUSH)
	ok(battle.party_sees_magic() and battle.is_invisible(who("alithia")), "and both are there in the next, a save between them")
	await win()
	ok(Grove.records().size() == 2 and Grove.find("invisibility", "alithia").get("seconds", 0.0) == 588.0, "one record each", str(Grove.records().map(func(item): return [item.skill, item.get("seconds")])))
	await away()
	log_line("")


## --- On the Hound, which is of the party on a map ---


func on_the_hound():
	log_line("======== a ward on the Hound ========")
	a_party(["alithia", "prometheus"])
	await into(AMBUSH)
	var p := who("prometheus")
	var a := who("alithia")
	ok(await casts("kindled_hound", p, open_tile(p, SkillDatabase.skills.kindled_hound)), "the Hound is called")
	var hound := who("kindled_hound")
	if not hound.is_empty() and Vector2(hound.position - a.position).length() > 5.0:
		for tile in Grove.diamond(a.position, 3):
			if tile != a.position and battle.can_land_on(hound, tile) and battle.get_combatant_at(tile).is_empty():
				hound.position = tile
				break
		battle.controller.refresh_occupancy()
	ok(await casts("elemental_ward", a, hound.position), "and Alithia wards it")
	await win()
	ok(Grove.find("elemental_ward").get("target") == "kindled_hound" and not Grove.find("kindled_hound").is_empty(), "both go on after the fight")
	await away()
	await into(AMBUSH)
	hound = who("kindled_hound")
	ok(not hound.is_empty() and hound.status_effects.any(func(entry): return entry.get("held_by_tether", false)), "the next fight has the Hound with the ward on it",
		str(battle.holds_tether(who("alithia"))))
	await win()
	await away()
	# On a map: the Hound joins the party, and the ward stays on it.
	var m = await open_map()
	var kept_state: Dictionary = {}
	Campaign.set_party(["alithia", "prometheus"], 18)
	Campaign.learned_spells = {"prometheus": BOOK}
	await settle()
	var call := Grove.map_bar("kindled_hound", "prometheus", "prometheus")
	call.parts = [{"tile": m.post, "hp": 20}]
	var ward := Grove.map_bar("elemental_ward", "alithia", "kindled_hound")
	ward.entry = {"stat": Damage.resistance_key(Damage.Type.FIRE), "op": "add", "amount": 50, "duration": Combat.HELD_BY_TETHER, "held_by_tether": true}
	Grove.sync_map(m.scene)
	GroveMap.companion(m.scene)
	Grove.sync_map(m.scene)
	await settle(2)
	ok(Campaign.living_party().has("kindled_hound") and not Grove.find("elemental_ward").is_empty(), "arriving on a map with both, the ward is kept")
	Grove.release("prometheus")
	GroveMap.companion(m.scene)
	Grove.sync_map(m.scene)
	await settle(2)
	ok(not Campaign.party_order.has("kindled_hound") and Grove.find("elemental_ward").is_empty(), "the Hound gone, so is the ward that was on it", str(kept_state))
	await close_map(m)


## --- On somebody who is only there for the fight ---


func somebody_not_of_the_party():
	log_line("======== on somebody who does not go on with them ========")
	for key in ["elemental_ward", "daylight", "shared_burden"]:
		a_party(["alithia", "prometheus"])
		await into(AMBUSH)
		var a := who("alithia")
		var bought: Dictionary = battle.combatants.filter(func(comb): return comb.side == 1 and comb.get("alive", false) and not comb.has("object"))[0]
		battle.switch_sides(bought, 0, "")
		for tile in Grove.diamond(a.position, 3):
			if tile != a.position and battle.can_land_on(bought, tile) and battle.get_combatant_at(tile).is_empty():
				bought.position = tile
				break
		battle.controller.refresh_occupancy()
		ok(await casts(key, a, bought.position), "%s on a %s who fights beside them" % [key, bought.combatant_key])
		await win()
		ok(Grove.records().is_empty(), "%s: with the fight over it is on nobody of the party, and ends" % key, str(Grove.records().map(func(item): return [item.skill, item.target])))
		await away()
	# Kept from an older run: a record on somebody who is not there goes too.
	var m = await open_map()
	Campaign.set_party(["alithia", "prometheus"], 18)
	await settle()
	Grove.map_bar("daylight", "alithia", "ranger")
	Grove.sync_map(m.scene)
	ok(Grove.find("daylight").is_empty(), "a map keeps none on somebody who is not of the party")
	await close_map(m)


## --- Undone after it was carried in ---


func dispelled_after():
	log_line("======== Dispel Magic, on what came in with them ========")
	for case in [["elemental_ward", "alithia", "prometheus"], ["shrink", "prometheus", "alithia"], ["shared_burden", "alithia", "prometheus"]]:
		a_party(["alithia", "prometheus"])
		await into(AMBUSH)
		var caster := who(case[1])
		var bearer := who(case[2])
		ok(await casts(case[0], caster, bearer.position), "%s is cast" % case[0])
		var marked: Array = bearer.status_effects.filter(func(entry): return entry.has("spell_gate"))
		var gate: int = marked[0].spell_gate if not marked.is_empty() else -1
		ok(gate > 0, "%s: marked with the gate it came through" % case[0], str(gate))
		await win()
		await away()
		await into(AMBUSH)
		bearer = who(case[2])
		var foe: Dictionary = battle.combatants.filter(func(comb): return comb.side == 1 and comb.get("alive", false) and not comb.has("object"))[0]
		ok(bearer.status_effects.any(func(entry): return entry.get("spell_gate", -1) == gate), "%s: still marked with it in the next fight" % case[0],
			str(bearer.status_effects.map(func(entry): return entry.get("spell_gate"))))
		var undoing: SkillDefinition = SkillDatabase.skills.dispel_magic.duplicate()
		undoing.spell_slot_level = Stats.no_gates().size() - 1
		battle.dispel_magic(foe, bearer, undoing)
		ok(not bearer.status_effects.any(func(entry): return entry.get("held_by_tether", false)), "%s: and Dispel Magic takes it off" % case[0])
		await away()
	log_line("")


## --- On other ground than the map's ---


func other_ground():
	log_line("======== a fight on other ground ========")
	# Laid on the map: not on the field, and wearing all the same.
	for key in ["light_void", "wall_of_stone"]:
		a_party(["prometheus", "alithia", "enfina", "cyrus"])
		var item := Grove.map_bar(key, "prometheus")
		var at := Vector2i(6, 3)
		item.centre = at
		item.tiles = Grove.diamond(at, 3) if key == "light_void" else [at, at + Vector2i.RIGHT]
		item.parts = [] if key == "light_void" else [{"tile": at, "hp": 20, "max_hp": 47}, {"tile": at + Vector2i.RIGHT, "hp": 47, "max_hp": 47}]
		var was := item.duplicate(true)
		await into(ELSEWHERE)
		var p := who("prometheus")
		var walls: Array = battle.combatants.filter(func(comb): return comb.get("combatant_key") == "wall_of_stone")
		ok(battle.zones.is_empty() and walls.is_empty(), "%s: what lies on the map is not on another field" % key, "%d zones, %d walls" % [battle.zones.size(), walls.size()])
		ok(battle.holds_tether(p) and p.tether.skill == key, "%s: he holds it all the same" % key)
		await win()
		var back := Grove.find(key)
		ok(back.get("tiles") == was.tiles and back.get("parts") == was.parts and back.get("map") == MAP, "%s: and it is where it was on the map" % key, str(back))
		ok(not back.is_empty() and is_equal_approx(back.bar, was.bar - was.per_turn), "%s: a round older" % key, str(back.get("bar")))
		await away()
	# Laid there: it stays there.
	for key in ["light_void", "wall_of_stone"]:
		a_party(["prometheus", "alithia", "enfina", "cyrus"])
		await into(ELSEWHERE)
		var p := who("prometheus")
		var at: Array = aim(key, p, who("alithia"))
		ok(await casts(key, p, at[0], at[1]), "%s laid on the other field" % key, str(at))
		await win()
		ok(Grove.find(key).is_empty(), "%s: does not turn up on the map" % key, str(Grove.find(key)))
		await away()
	# On somebody: with them wherever they go.
	a_party(["prometheus", "alithia", "enfina", "cyrus"])
	var hound := Grove.map_bar("kindled_hound", "prometheus", "prometheus")
	hound.parts = [{"tile": Vector2i(40, -14), "hp": 21}]
	var sun := Grove.map_bar("daylight", "alithia", "enfina")
	await into(ELSEWHERE)
	var pet := who("kindled_hound")
	ok(not pet.is_empty() and pet.hp == 21 and Vector2(pet.position - who("prometheus").position).length() < 3.0, "the Hound is there beside him", str([pet.get("position"), who("prometheus").position]))
	var lit: Array = battle.zones.filter(func(zone): return zone.get("tether_of") == who("alithia").get("tether", {}).get("id", -2))
	ok(lit.size() == 1 and who("enfina").position in lit[0].tiles, "and Daylight goes with whoever bears it")
	await win()
	ok(Grove.find("kindled_hound").get("parts", []).size() == 1 and Grove.find("daylight").get("target") == "enfina", "both go on after it", str(sun))
	await away()
	# Back on the map, the Hound comes to the party and not to a tile of the other field.
	var state := Campaign.evergrove.duplicate(true)
	var m = await open_map()
	Campaign.set_party(["prometheus", "alithia", "enfina", "cyrus"], 18)
	Campaign.evergrove = state
	await settle()
	GroveMap.companion(m.scene)
	await settle(2)
	var figure = m.scene.party.sprite_for("kindled_hound")
	ok(figure != null and figure.global_position.distance_to(m.scene.party_position()) < Grid.tiles(6.0), "back on the map it is with the party",
		"%.1f tiles off" % (figure.global_position.distance_to(m.scene.party_position()) / Grid.TILE_SIZE if figure != null else -1.0))
	await close_map(m)


## --- The map's fires and caltrops, where the fight's ground is the map's under another name ---


## Open floor on the ground of the fight `path`, with open floor all round it, `apart` from the last of them.
func open_floor(path: String, count: int, apart: int) -> Array:
	var ground: Node = load(path).terrain_scene.instantiate()
	var floor_map: TileMap = ground.get_node("TileMap")
	var found := []
	for tile in floor_map.get_used_cells(0):
		if found.size() < count and Grove.diamond(tile, 2).all(func(near): return Depth.kind_at(floor_map, near) == Depth.Kind.FLOOR and Combat.water_on(floor_map, near) == 0) \
				and found.all(func(other): return absi(other.x - tile.x) + absi(other.y - tile.y) >= apart):
			found.append(tile)
	ground.free()
	return found


## The crossroads' and the laboratory's fights have a ground of their own, tile for tile the map's: what burns and lies strewn on the
## map is there. In the city none of it is.
func what_lies_on_the_same_ground():
	log_line("======== the map's fires and caltrops, on the same ground under another name ========")
	for each in [[MAP, AMBUSH, true], [LABORATORY, SAPPERS, true], [MAP, ELSEWHERE, false]]:
		var named: String = "%s from %s" % [each[1].get_file().get_basename(), each[0].get_file().get_basename()]
		var spots := open_floor(each[1] if each[2] else AMBUSH, 3, 6)
		ok(spots.size() == 3, "%s: three bits of open floor" % named, str(spots))
		if spots.size() < 3:
			continue
		a_party(["cyrus", "prometheus", "alithia", "enfina"])
		var strewn: Array = [spots[2], spots[2] + Vector2i.RIGHT]
		Campaign.map_elements[each[0]] = {"fire": {spots[0]: {"left": 3, "blown": 0}}, "burnt": {spots[1]: true}, "ice": {}, "wet": {}, "placed": true}
		Campaign.strewn = {"map": each[0], "key": "cyrus", "move": "caltrops", "at": spots[2], "tiles": strewn.duplicate()}
		await into(each[1], each[0])
		if battle.deployment_active:
			battle.finish_deployment()
			await settle(2)
		var fires: Array = battle.zones.filter(func(zone): return zone.get("of_the_place", false))
		var lying: Array = battle.zones.filter(func(zone): return Combat.strews(zone.skill))
		if each[2]:
			ok(fires.size() == 1 and fires[0].tiles == [spots[0]] and fires[0].until[spots[0]] >= battle.round_number + 2, "%s: what burns on the map burns there" % named, str(fires.map(func(zone): return [zone.tiles, zone.until])))
			ok(battle.burnt_out.has(spots[1]) and not battle.burnt_out.has(spots[0]), "%s: and what has burnt is burnt" % named, str(battle.burnt_out))
			ok(lying.size() == 1 and lying[0].tiles == strewn and lying[0].owner_id == who("cyrus").id, "%s: his caltrops lie where he strewed them" % named, str(lying.map(func(zone): return zone.tiles)))
			# One gone from under somebody meanwhile.
			lying[0].tiles = [spots[2]]
		else:
			ok(fires.is_empty() and battle.burnt_out.is_empty() and lying.is_empty(), "%s: none of it is on another field" % named, "%d, %s, %d" % [fires.size(), battle.burnt_out, lying.size()])
		await win()
		ok(Campaign.strewn.get("tiles", []) == ([spots[2]] if each[2] else strewn) and Campaign.strewn.get("map") == each[0],
			"%s: won, what still lies there lies on the map" % named, str(Campaign.strewn))
		await away()
	Campaign.map_elements = {}
	Campaign.strewn = {}
	log_line("")


## --- Rearranged before the first turn ---


func moved_before_it_starts():
	log_line("======== rearranged as the fight begins ========")
	a_party(["prometheus", "alithia", "enfina", "cyrus"])
	Grove.map_bar("daylight", "alithia", "enfina")
	await into(ELSEWHERE)
	ok(battle.deployment_active, "the party is placed before the first turn")
	var bearer := who("enfina")
	var other := who("cyrus")
	if battle.deployment_active:
		var there: Vector2i = other.position
		other.position = bearer.position
		bearer.position = there
		battle.controller.refresh_occupancy()
		battle.finish_deployment()
		await settle(2)
	var lit: Array = battle.zones.filter(func(zone): return zone.get("tether_of") == who("alithia").get("tether", {}).get("id", -2))
	ok(lit.size() == 1 and lit[0].centre == bearer.position, "Daylight is where its bearer was put", str([lit[0].centre if not lit.is_empty() else null, bearer.position]))
	await win()
	await away()
	log_line("")


## --- Caught on a stealth map ---


## Prometheus calls the Hound on the map, beside him, and it walks with them.
func call_the_hound(m: Dictionary) -> bool:
	var lead: Vector2i = OutsideMoves.member_tile(m.scene, "prometheus")
	var called := false
	for tile in Grove.diamond(lead, 5):
		called = called or (tile != lead and GroveMap.place(m.scene, "prometheus", "kindled_hound", tile, NOWHERE))
	ok(called, "the Hound is called on the map", "'%s', at %s" % [OutsideMoves.refusal(m.scene, "prometheus", "kindled_hound"), lead])
	if called:
		GroveMap.companion(m.scene)
		await settle(3)
		GroveMap.companion(m.scene)
	return called


func caught_with_the_hound():
	log_line("======== caught with the Hound out ========")
	var m = await open_map()
	Campaign.set_party(["enfina", "cyrus", "prometheus", "alithia"], 18)
	Campaign.learned_spells = {"prometheus": BOOK}
	await settle()
	var guard = add_guard(m, "Watch", m.post)
	var watch = await watch_it(m, m.post + Vector2i.LEFT * 2)
	if not await call_the_hound(m):
		await close_map(m)
		return
	var stands: Vector2i = OutsideMoves.member_tile(m.scene, "kindled_hound")
	Campaign.party_state["kindled_hound"].hp = 17
	GroveMap.companion(m.scene)
	watch.spotted_by = guard
	var fight: EncounterDefinition = watch.build_fight()
	ok(not fight.fighters.has("kindled_hound"), "the fight leaves the Hound to the tether that holds it", str(fight.fighters))
	ok(not fight.spawns.any(func(spawn): return spawn.position == stands), "and nobody is put where it stands", str([stands, fight.spawns.map(func(spawn): return spawn.position)]))
	Campaign.current_encounter = fight
	Campaign.return_to_position = true
	await fight_on()
	var hounds: Array = battle.combatants.filter(func(comb): return comb.get("combatant_key", "") == "kindled_hound")
	ok(hounds.size() == 1, "one Hound in the fight", "%d" % hounds.size())
	ok(hounds.size() == 1 and hounds[0].position == stands and hounds[0].hp == 17 and hounds[0].get("tether_of", -1) == who("prometheus").get("tether", {}).get("id", -2),
		"where it stood, as hurt as it was, and held by him", str(hounds.map(func(comb): return [comb.position, comb.hp])))
	await win()
	ok(Grove.records().filter(func(item): return item.skill == "kindled_hound").size() == 1 and Grove.find("kindled_hound").get("parts", []).size() == 1, "and one goes back with them")
	await away()
	await close_map(m)


## --- A stealth map started over, or saved ---


func restarted():
	log_line("======== a stealth map started over, and saved ========")
	var m = await open_map()
	Campaign.set_party(["enfina", "cyrus", "prometheus", "alithia"], 18)
	Campaign.learned_spells = {"prometheus": BOOK}
	await settle()
	add_guard(m, "Watch", m.post)
	await watch_it(m, m.post + Vector2i.LEFT * 2)
	var scene = m.scene
	Campaign.containers = {"cyrus": {"belt": "simple_belt", "pouch": "", "backpack": "travellers_pack"}}
	Campaign.outside_spent = {"prometheus": [0, 0, 1]}
	Campaign.set_flag("pulled_before")
	Campaign.set_inventory("cyrus", ["cure_potion", "small_bomb"])
	Campaign.stacks = {"cyrus": {1: 2}}
	Campaign.map_elements[MAP] = {"fire": {}, "burnt": {}, "ice": {}, "wet": {}, "placed": true}
	Campaign.gold = 40
	Campaign.gear = ["fencers_rapier"]
	Campaign.equipped = {"cyrus": {"weapon": "", "armour": "", "charm": ""}}
	Campaign.calendar_minutes = 720
	Campaign.time_of_day = Light.Hour.DAY
	scene.memory.toggle_pin(m.post)
	Campaign.save_stealth_checkpoint(MAP, scene.party.position_of_leader())
	var as_it_was := {}
	for key in ["gates_spent_outside", "outside_spent", "free_familiar_used", "containers", "stacks", "inventories", "flags", "map_elements",
			"gold", "gear", "equipped", "learned_spells", "party_level", "subclasses", "path_change_open", "gate_recoveries_left", "calendar_minutes",
			"time_of_day", "weather_fixed", "moon_fixed", "lost_clues", "chapter", "rest_spots", "parley"]:
		var value = Campaign.get(key)
		as_it_was[key] = value.duplicate(true) if value is Dictionary or value is Array else value
	var seen_then: PackedByteArray = Campaign.exploration[MAP].seen.duplicate()
	var pins_then: Array = Campaign.exploration[MAP].pins.duplicate()
	ok(seen_then.count(0) < seen_then.size() and pins_then.size() == 1, "some of the map seen on arriving, and a pin on it", str(pins_then))
	var iris: Array = Campaign.gates_left_outside("alithia").duplicate()
	ok(as_it_was.flags.get("pulled_before", false) and as_it_was.inventories.cyrus.has("cure_potion"), "a lever pulled and a potion carried, on arriving", str(as_it_was.inventories.cyrus))
	# A spell paid for, a familiar called for nothing, a pouch put on, a fire lit; another lever, and the potion drunk.
	ok(OutsideMoves.use(scene, "alithia", "detect_magic") and Campaign.gates_left_outside("alithia") != iris, "Detect Magic is cast, and paid for")
	Campaign.outside_spent = {"prometheus": [0, 0, 1], "alithia": [0, 0, 1]}
	Campaign.free_familiar_used = true
	Campaign.containers = {"cyrus": {"belt": "simple_belt", "pouch": "", "backpack": ""}}
	Campaign.stacks = {}
	Campaign.set_flag("pulled_here")
	Campaign.set_inventory("cyrus", ["", "small_bomb", "medicine"])
	Campaign.map_elements[MAP].fire[m.post] = {"left": 3, "blown": false}
	# Gold found, a spell learned, a rapier put on, a level gained, a path taken, a night waited through to rain, a clue lost, and all
	# of the map walked and pinned.
	Campaign.give_gold(25)
	Campaign.learned_spells.prometheus = BOOK + ["element_up"]
	Campaign.gear.clear()
	Campaign.equipped.cyrus.weapon = "fencers_rapier"
	Campaign.party_level = 19
	Campaign.subclasses["cyrus"] = "skirmisher"
	Campaign.path_change_open = true
	Campaign.gate_recoveries_left = 2
	Campaign.advance_clock(9.0)
	Campaign.set_weather("rain", 2)
	Campaign.set_moon("full")
	Campaign.lost_clues["a_clue_of_the_test"] = true
	Campaign.chapter = 2
	Campaign.rest_spots["a_spot_of_the_test"] = {"map": MAP, "at": Vector2.ZERO, "name": "?"}
	Campaign.parley = {"surprised": true}
	Campaign.exploration[MAP].seen.fill(255)
	scene.memory.toggle_pin(m.post + Vector2i(5, 0))
	var pins_since: Array = Campaign.exploration[MAP].pins.duplicate()
	for key in as_it_was:
		ok(not same(Campaign.get(key), as_it_was[key]), "%s has changed since" % key, str(Campaign.get(key)).left(80))
	ok(pins_since.size() == 2 and Campaign.exploration[MAP].seen != seen_then, "and so have the map seen and its pins", str(pins_since))
	var saved: Dictionary = Campaign.snapshot(MAP, scene.party.position_of_leader())
	for key in as_it_was:
		ok(same(saved.get(key), as_it_was[key]), "a save made here has %s as it was on arriving" % key, "%s, was %s" % [saved.get(key), as_it_was[key]])
	ok(saved.evergrove.effects.is_empty(), "and no spell cast since")
	ok(saved.exploration[MAP].seen == seen_then and saved.exploration[MAP].pins == pins_since, "and of the map what they had seen, with the pins put on it since",
		str(saved.exploration[MAP].pins))
	ok(Campaign.exploration[MAP].seen != seen_then, "while what they have seen here is as it was a moment ago")
	# An old checkpoint, from before these were in it, still starts over.
	var whole: Dictionary = Campaign.stealth_checkpoint.duplicate(true)
	Campaign.restart_stealth()
	for key in as_it_was:
		ok(same(Campaign.get(key), as_it_was[key]), "started over, %s is as it was" % key, "%s, was %s" % [Campaign.get(key), as_it_was[key]])
	ok(Grove.records().is_empty() and Campaign.gates_left_outside("alithia") == iris, "the spell is gone and its casting is back")
	ok(Campaign.exploration[MAP].seen == seen_then and Campaign.exploration[MAP].pins == pins_since, "the map is as little seen as it was, and the pins stay",
		str(Campaign.exploration[MAP].pins))
	ok(Campaign.stealth_checkpoint.explored == seen_then and Campaign.stealth_checkpoint.gold == 40, "and it can be started over again")
	await until(func(): return not SceneTransition.is_changing(), 4.0)
	for key in ["gates_spent_outside", "outside_spent", "free_familiar_used", "elements", "gold", "gear", "calendar_minutes", "explored"]:
		whole.erase(key)
	Campaign.stealth_checkpoint = whole
	Campaign.current_map = MAP
	Campaign.outside_spent = {"alithia": [0, 0, 1]}
	Campaign.gold = 70
	Campaign.restart_stealth()
	ok(Campaign.outside_spent.has("alithia") and Campaign.party_order.size() == 4 and Campaign.gold == 70, "a checkpoint from an older save, without them, starts over too")
	await until(func(): return not SceneTransition.is_changing(), 4.0)
	# Come onto the map with their spells still to prepare, they came with what they prepare then, and are not asked again each time.
	Campaign.set_party(["enfina", "cyrus", "prometheus", "alithia"], 18)
	Campaign.learned_spells = {"prometheus": BOOK}
	Campaign.current_map = MAP
	Campaign.prepared_spells = {}
	Campaign.locked_spells = {}
	Campaign.last_prepared = {}
	Campaign.spells_readied = {}
	Campaign.prepare_due = true
	Campaign.save_stealth_checkpoint(MAP, Vector2.ZERO)
	for key in Campaign.casters_to_prepare():
		Campaign.set_prepared(key, Campaign.prepare_choices(key).slice(0, 2), [])
		Campaign.finish_preparing(key)
	var chosen: Dictionary = Campaign.prepared_spells.duplicate(true)
	ok(not Campaign.prepare_due and chosen.has("prometheus") and chosen.prometheus.size() == 2, "spells prepared on arriving", str(chosen))
	Campaign._rest_prepared()
	for key in Campaign.casters_to_prepare():
		Campaign.set_prepared(key, Campaign.prepare_choices(key).slice(2, 4), [])
		Campaign.finish_preparing(key)
	ok(not same(Campaign.prepared_spells, chosen), "and others after a long rest on the map")
	Campaign.restart_stealth()
	ok(same(Campaign.prepared_spells, chosen) and not Campaign.prepare_due and Campaign.preparing_left().is_empty(), "started over, those they prepared on arriving, and nobody is asked",
		str(Campaign.prepared_spells))
	await until(func(): return not SceneTransition.is_changing(), 4.0)
	for node in get_tree().root.get_children():
		if node is ExplorationScene and node != scene:
			node.queue_free()
	if is_instance_valid(scene):
		await close_map(m)
	Campaign.stealth_checkpoint = {}


## --- Whoever called the familiar falls ---


func the_familiars_caster():
	log_line("======== the familiar's caster falls ========")
	for form_path in ["res://data/familiars/rat.tres", OutsideMoves.ARCANE_EYE_FORM]:
		var m = await open_map()
		Campaign.set_party(["enfina", "cyrus", "prometheus", "alithia"], 18)
		await settle()
		await watch_it(m, m.post)
		var keeper = m.scene.familiar_keeper
		keeper.summon("alithia", load(form_path))
		keeper.perch()
		await settle(2)
		# In a fight won without her.
		Campaign.fall_outside(["alithia"])
		await settle(2)
		Grove.sync_map(m.scene)
		await settle(2)
		ok(keeper.familiar == null and not Campaign.evergrove.has("companion"), "%s: it goes with her" % form_path.get_file(), str(Campaign.evergrove.get("companion")))
		ok(not m.scene.all_groups().any(func(group): return group.rooted), "%s: and the party walks" % form_path.get_file())
		await close_map(m)
		# And coming onto a map with it still written down, as after that fight.
		m = await open_map()
		Campaign.set_party(["enfina", "cyrus", "prometheus", "alithia"], 18)
		Campaign.fall_outside(["alithia"])
		await settle()
		Campaign.evergrove["companion"] = {"owner": "alithia", "form": form_path, "eye": false}
		Grove.sync_map(m.scene)
		await settle(2)
		ok(m.scene.familiar_keeper.familiar == null, "%s: nor is it called again without her" % form_path.get_file())
		ok(not m.scene.all_groups().any(func(group): return group.rooted), "%s: nobody is left standing for it" % form_path.get_file())
		await close_map(m)


func only_the_hound_left():
	log_line("======== nobody left but the Hound ========")
	var m = await open_map()
	Campaign.set_party(["prometheus", "alithia"], 18)
	Campaign.learned_spells = {"prometheus": BOOK}
	await settle()
	var scene = m.scene
	scene.leaves_when_lost = false
	var item := Grove.map_bar("kindled_hound", "prometheus", "prometheus")
	item.parts = [{"tile": m.post, "hp": 20}]
	GroveMap.companion(scene)
	await settle(2)
	ok(Campaign.living_party().has("kindled_hound"), "the Hound walks with them")
	scene.drown(["alithia"])
	await settle(2)
	ok(not scene.all_lost, "one of them under, the rest go on")
	scene.drown(["prometheus"])
	await settle(2)
	ok(scene.all_lost, "with only the Hound left there is nobody to go on")
	await close_map(m)


## --- The Company Unseen, cut short ---


func the_company_cut_short():
	log_line("======== the Company Unseen, cut short ========")
	for how in ["caught", "left", "over"]:
		var m = await open_map()
		Campaign.set_party(["prometheus", "cyrus", "alithia"], 32)
		Campaign.learned_spells = {"prometheus": BOOK}
		await settle()
		Coop.join(Coop.KEYBOARD)
		Coop.join(0)
		Campaign.controllers = {"alithia": 1, "prometheus": 1}
		Coop.players_changed.emit()
		await settle(3)
		var guard = add_guard(m, "Watch", m.post)
		var watch = await watch_it(m, m.post + Vector2i.LEFT * 2)
		ok(OutsideMoves.use(m.scene, "prometheus", "company_unseen") and watch.company_on(), "%s: the company is under way" % how)
		await settle(2)
		ok(Coop.keys_of(1).is_empty(), "%s: and all of them follow Cyrus's player" % how)
		var meanwhile: Dictionary = Campaign.snapshot(MAP, m.scene.party.position_of_leader()).controllers
		ok(meanwhile.get("alithia", 0) == 1 and meanwhile.get("prometheus", 0) == 1, "%s: a save made meanwhile has each with their own player" % how, str(meanwhile))
		if how == "over":
			await call_the_hound(m)
			ok(Campaign.party_order.has("kindled_hound") and Coop.controller_of("kindled_hound") == 0, "over: the Hound called meanwhile is with them, and follows too")
			watch._company_goes_on(watch.company_left + 1.0)
			ok(not watch.company_on() and Coop.controller_of("kindled_hound") == 1, "over: and then goes with Prometheus's player", str(Campaign.controllers))
		if how == "caught":
			watch._caught_by(guard)
		await settle(2)
		await close_map(m)
		ok(Coop.controller_of("cyrus") == 0 and Coop.controller_of("alithia") == 1 and Coop.controller_of("prometheus") == 1,
			"%s: whoever steered whom does again" % how, str(Campaign.controllers))
		if how == "caught":
			var saved: Dictionary = SaveGame.read(SaveGame.latest()).get("state", {})
			ok(saved.get("controllers", {}).get("alithia", 0) == 1, "caught: and in the save made as the fight began", str(saved.get("controllers")))
		Campaign.current_encounter = null
		Coop.leave(1)
		Coop.leave(0)
		Campaign.controllers = {}
		await settle(2)
	log_line("")


## --- Off the map, and seen as they go ---


func leaving_as_they_are_seen():
	log_line("======== seen as the map is left ========")
	var m = await open_map()
	Campaign.set_party(["enfina", "cyrus", "prometheus", "alithia"], 18)
	await settle()
	var guard = add_guard(m, "Watch", m.post)
	var watch = await watch_it(m, m.post + Vector2i.RIGHT * 2)
	settle_guard(watch, guard)
	Campaign.travel_to_map("res://maps/stealth_stages/stealth_1.tscn", "")
	SceneTransition._changing = true
	for i in 120:
		watch._process(0.05)
	SceneTransition._changing = false
	ok(watch.spotted_by == null, "a guard is sure of nobody who is already on the way to another map")
	ok(Campaign.current_map == "res://maps/stealth_stages/stealth_1.tscn" and not Campaign.return_to_position, "and that map is where they go", str([Campaign.current_map, Campaign.return_to_position]))
	Campaign.current_encounter = null
	Campaign.current_map = MAP
	await close_map(m)


## A rest spot whose rainbow takes a while with no window, too.
class SlowRainbow extends RestSpot:
	func _rainbow():
		for i in 20:
			await get_tree().process_frame


func off_by_the_rainbow():
	log_line("======== seen as the rainbow takes them ========")
	var m = await open_map()
	Campaign.set_party(["enfina", "cyrus", "prometheus", "alithia"], 18)
	await settle()
	var guard = add_guard(m, "Watch", m.post)
	var watch = await watch_it(m, m.post + Vector2i.RIGHT * 2)
	var spot := SlowRainbow.new()
	place(m, spot, m.post + Vector2i.RIGHT * 2, "Fire")
	await settle(2)
	Campaign.rest_spots["far"] = {"map": "res://maps/stealth_stages/stealth_1.tscn", "at": Vector2.ZERO, "name": "Far Fire"}
	spot.interact(m.scene)
	ok(spot.is_menu_open(), "the rest spot asks where to")
	settle_guard(watch, guard)
	spot.travel_to("far")
	for i in 10:
		await get_tree().process_frame
		watch._process(0.1)
	ok(not spot.is_menu_open() and not SceneTransition.is_changing(), "the menu is shut, and the rainbow not over")
	ok(m.scene.is_holding() and watch.spotted_by == null and watch.suspicion.get(guard, 0.0) == 0.0, "and the guard in front of them has not looked up", str(watch.suspicion.get(guard)))
	SceneTransition._changing = true
	await settle(20)
	SceneTransition._changing = false
	ok(Campaign.current_map == "res://maps/stealth_stages/stealth_1.tscn" and Campaign.target_entry == RestSpot.ENTRY_PREFIX + "far", "and to the other fire they go", str([Campaign.current_map, Campaign.target_entry]))
	Campaign.current_encounter = null
	Campaign.target_entry = ""
	Campaign.current_map = MAP
	await close_map(m)


## --- What lasts by its seconds alone ---


## The four of them, with everything on a map that lasts by its seconds.
func the_quick_and_the_hidden():
	Campaign.reset()
	Campaign.set_party(["prometheus", "alithia", "cyrus", "enfina"], 64)
	Campaign.choose_subclass("alithia", "illusory_shepherd")
	Campaign.learned_spells = {"prometheus": BOOK + ["quicken", "hover", "flare"]}


## The map `path` walked onto with the party and all it carries as they stand, whoever leads at `tile`, watched by `posts` (name -> tile,
## looking right). Its watch begins with it, as a stealth map's does. Nothing on it passes any time but by Evergrove.advance.
func come_onto(path: String, tile: Vector2i, posts := {}) -> Dictionary:
	Campaign.current_map = path
	Campaign.separated_on_arrival = {"map": path}
	Campaign.return_to_position = true
	Campaign.return_position = Grid.tile_to_world(tile)
	var m := {}
	var scene: ExplorationScene = load("res://scenes/exploration.tscn").instantiate()
	scene.leave_for_battle = false
	var furnish := func():
		m.map = scene.get_node("Map")
		m.tile_map = scene._tile_map
		if m.map.find_children("*", "StealthSetup", true, false).is_empty():
			var setup := StealthSetup.new()
			setup.battle_terrain = load(TERRAIN)
			m.map.add_child(setup)
		for called in posts:
			add_guard(m, called, posts[called])
	scene.tree_entered.connect(furnish, CONNECT_ONE_SHOT)
	Engine.time_scale = 0.0
	await settle(1)
	get_tree().root.add_child(scene)
	await settle(4)
	scene.end_blocking_interaction()
	m.scene = scene
	m.party = scene.party
	m.sight = StealthSight.new(m.tile_map)
	m.watch = scene.stealth
	if m.watch != null:
		m.watch.leave_for_battle = false
	return m


## What lies on `m`'s map that a move left there: flares, lures and doubles, hiding spots.
func left_lying(m: Dictionary) -> Array:
	var flares: int = m.map.find_children("*", "LightSource", true, false).filter(func(light): return light.bright_tiles == 5.0 and light.dim_tiles == 10.0 and not light.shows_flame).size()
	var lures: int = m.scene.get_children().filter(func(node): return node is OutsideMoves.Decoy).size()
	return [flares, lures, m.watch._hiding_spots.filter(func(spot): return is_instance_valid(spot)).size()]


## The seconds left of each, by its record.
func seconds_left() -> Dictionary:
	var left := {}
	for item in Grove.records():
		left["%s, %s" % [item.skill, item.owner]] = snappedf(item.get("seconds", -1.0), 0.01)
	return left


func said_on(m: Dictionary) -> String:
	return m.scene.game_ui.get_node("Actions/Information/Text").get_parsed_text()


func by_their_seconds():
	log_line("======== Quicken, Hover, Seeming, Flare, a lure, a double and cover, over maps, a save and a fight ========")
	var m = await open_map()
	var here: Vector2i = m.post
	await close_map(m)
	the_quick_and_the_hidden()
	m = await come_onto(MAP, here, {"Near": here + Vector2i.RIGHT * 8})
	var watch: StealthWatch = m.watch
	var near: Guard = watch.guards[0] if watch.guards.size() == 1 else null
	ok(near != null and left_lying(m) == [0, 0, 0], "a watched map with nothing on it yet", str(left_lying(m)))
	Campaign.set_time_of_day(Light.Hour.NIGHT)
	for each in [["alithia", "phantom_noise"], ["prometheus", "quicken"], ["prometheus", "hover"], ["prometheus", "flare"], ["alithia", "seeming"],
			["alithia", "mislead"], ["cyrus", "stealth"]]:
		ok(OutsideMoves.use(m.scene, each[0], each[1]), "%s is cast" % each[1], OutsideMoves.refusal(m.scene, each[0], each[1]))
	ok(near.mood == Guard.Mood.INVESTIGATING, "the guard near it goes to look", "%d" % near.mood)
	await settle()
	ok(m.scene.hurried() and m.scene.flying() and watch.worn_by("enfina") == watch.SEEMING and watch.unseen("alithia") and not watch.unseen("cyrus"),
		"they hurry, fly and look like the guards, and she is unseen")
	ok(left_lying(m) == [1, 2, 1], "a flare, a lure and a double, and one place to hide", str(left_lying(m)))
	var begun := seconds_left()
	var wanted := {"phantom_noise, alithia": 10.0, "quicken, prometheus": 60.0, "hover, prometheus": 20.0, "flare, prometheus": 20.0,
		"mislead, alithia": 120.0, "invisibility, alithia": 120.0, "stealth, cyrus": 60.0}
	for key in ["prometheus", "alithia", "cyrus", "enfina"]:
		wanted["seeming, %s" % key] = 300.0
	ok(same_marks(begun, wanted), "each by the seconds of its move", str(begun))
	var flare_at: Vector2i = NOWHERE
	for item in Grove.records():
		if item.skill == "flare":
			flare_at = item.get("tile", NOWHERE)
	# The light it gives is the map's to have.
	ok(flare_at != NOWHERE and m.scene.light.level_at(flare_at) == Light.Level.BRIGHT, "the ground under the flare is bright", str(flare_at))
	Grove.advance(4.0)
	await settle()
	await close_map(m)
	# Onto another map: what is on them goes along, what lies on the first does not.
	m = await come_onto(LABORATORY, open_floor(SAPPERS, 1, 1)[0])
	ok(m.scene.hurried() and m.scene.flying() and is_equal_approx(m.scene.hurry_left(), 56.0), "on another map they hurry and fly on, for what is left of it", "%.2f" % m.scene.hurry_left())
	ok(m.scene.all_groups().all(func(group): return is_equal_approx(group.hurry, OutsideMoves.HURRY)), "at the pace of it")
	ok(m.watch.worn_by("cyrus") == m.watch.SEEMING and m.watch.unseen("alithia") and is_equal_approx(m.watch.unseen_left("alithia"), 116.0), "look like the guards, and she is unseen",
		"%.2f" % m.watch.unseen_left("alithia"))
	ok(left_lying(m)[0] == 0 and left_lying(m)[1] == 0 and m.watch._hiding_spots.all(func(spot): return not str(spot.name).begins_with("Cover")), "and what lies on the first map is not here", str(left_lying(m)))
	Grove.advance(4.0)
	await settle()
	# Saved, the game closed, read back.
	var text := var_to_str(Campaign.evergrove)
	ok(not text.contains("Object(") and not text.contains("Resource("), "all of it is plain data")
	ok(SaveGame.write(SLOT, Campaign.snapshot("res://maps/church.tscn", Vector2.ZERO), "manual"), "the run is saved")
	Campaign.evergrove = {}
	Campaign.evergrove = SaveGame.read(SLOT).get("state", {}).get("evergrove", {})
	ok(var_to_str(Campaign.evergrove) == text and seconds_left().get("flare, prometheus") == 12.0, "and read back the same", str(seconds_left()))
	await close_map(m)
	# Back on the first.
	m = await come_onto(MAP, here, {"Near": here + Vector2i.RIGHT * 8})
	ok(left_lying(m) == [1, 2, 1], "back on the first map, all of it still lies there", str(left_lying(m)))
	ok(m.watch.guards[0].mood == Guard.Mood.PATROLLING, "and nobody hears it a second time", "%d" % m.watch.guards[0].mood)
	ok(m.watch.leader_hiding(), "and the cover hides them as before")
	Grove.advance(3.0)
	await settle()
	ok(left_lying(m) == [1, 1, 1] and not seconds_left().has("phantom_noise, alithia"), "the lure goes when its ten seconds are up, wherever they went meanwhile", str(left_lying(m)))
	await close_map(m)
	# A fight on that ground, then one on another.
	Engine.time_scale = 1.0
	var before := seconds_left()
	ok(before.get("flare, prometheus") == 9.0, "nine seconds of the flare left", str(before))
	await into(AMBUSH)
	var up: Array = battle.zones.filter(func(zone): return zone.name == "Flare")
	ok(up.size() == 1 and flare_at in up[0].tiles and up[0].turns == 2 and up[0].owner_id == -1, "the flare hangs over the fight below it, two rounds more", str(up.map(func(zone): return [zone.centre, zone.turns])))
	if not up.is_empty() and battle._light_base != Light.Level.BRIGHT:
		ok(battle.light.level_at(flare_at) == Light.Level.BRIGHT, "and lights it", "%d" % battle.light.level_at(flare_at))
	else:
		log_line("  (this fight is bright without it)")
	ok(who("cyrus").get("movement_class", -1) == 0, "nobody flies for having flown on the map")
	await win()
	var after := seconds_left()
	ok(after.size() == before.size() and after.keys().all(func(key): return is_equal_approx(after[key], before[key] - 6.0)), "a round of it is six seconds of each",
		"%s, was %s" % [after, before])
	await away()
	await into(ELSEWHERE)
	ok(battle.zones.filter(func(zone): return zone.name == "Flare").is_empty(), "over other ground it does not hang")
	await win()
	ok(not seconds_left().has("flare, prometheus") and not seconds_left().has("hover, prometheus"), "and is out by the end of that round", str(seconds_left()))
	await away()
	m = await come_onto(MAP, here, {"Near": here + Vector2i.RIGHT * 8})
	ok(left_lying(m) == [0, 1, 1] and m.scene.hurried() and not m.scene.flying(), "back on the map with what is left", "%s, %s" % [left_lying(m), seconds_left()])
	# An hour gone by at once: all of it is over, and said to be.
	Campaign.advance_clock(1.0)
	await settle()
	ok(Grove.records().is_empty() and left_lying(m) == [0, 0, 0] and not m.scene.hurried() and m.watch.worn_by("cyrus") == "" and not m.watch.unseen("alithia"),
		"an hour later nothing of it is left", "%s, %s" % [left_lying(m), seconds_left()])
	ok(m.scene.all_groups().all(func(group): return is_equal_approx(group.hurry, 1.0)), "and they walk at their own pace")
	var log_text := said_on(m)
	for line in ["The party's hurry wears off.", "The illusory cover fades.", "Cyrus looks like themselves again."]:
		ok(log_text.contains(line), "'%s'" % line)
	await close_map(m)


func same_marks(a: Dictionary, b: Dictionary) -> bool:
	return a.size() == b.size() and a.keys().all(func(key): return b.has(key) and is_equal_approx(a[key], b[key]))


func both_players_hurry():
	log_line("======== two players, and one Quicken ========")
	var m = await open_map()
	var here: Vector2i = m.post
	await close_map(m)
	the_quick_and_the_hidden()
	Coop.join(Coop.KEYBOARD)
	Coop.join(0)
	Campaign.controllers = {"alithia": 1, "enfina": 1}
	Coop.players_changed.emit()
	m = await come_onto(MAP, here)
	var groups: Array = m.scene.all_groups()
	ok(groups.size() == 2, "each walks their own", "%d" % groups.size())
	ok(OutsideMoves.use(m.scene, "prometheus", "quicken") and OutsideMoves.use(m.scene, "prometheus", "hover"), "one of them casts Quicken and Hover")
	await settle()
	ok(groups.all(func(group): return is_equal_approx(group.hurry, OutsideMoves.HURRY)), "everybody hurries", str(groups.map(func(group): return group.hurry)))
	Grove.advance(61.0)
	await settle()
	ok(not m.scene.hurried() and not m.scene.flying() and groups.all(func(group): return is_equal_approx(group.hurry, 1.0)), "and nobody after it", str(groups.map(func(group): return group.hurry)))
	await close_map(m)
	Coop.leave(1)
	Coop.leave(0)
	Campaign.controllers = {}


func a_body_in_made_cover():
	log_line("======== a body in cover a spell made, and a fight ========")
	var m = await open_map()
	var here: Vector2i = m.post
	var hidden := here + Vector2i.LEFT * 2
	await close_map(m)
	the_quick_and_the_hidden()
	var posts := {"Felled": hidden + Vector2i.RIGHT, "Watch": here + Vector2i.RIGHT * 3}
	m = await come_onto(MAP, hidden, posts)
	var watch: StealthWatch = m.watch
	var felled: Guard = m.map.get_node("Felled")
	var other: Guard = m.map.get_node("Watch")
	ok(OutsideMoves.use(m.scene, "cyrus", "stealth"), "cover is made", OutsideMoves.refusal(m.scene, "cyrus", "stealth"))
	await settle()
	felled.knock_out()
	watch._bodies[felled] = false
	watch._dragging = felled
	ok(watch.put_down() and watch.is_stashed(felled) and not felled.visible, "and a guard who is down is put in it")
	await settle()
	watch._caught_by(other)
	var fight: EncounterDefinition = Campaign.current_encounter
	ok(fight != null and fight.spawns.any(func(spawn): return spawn.get_meta("guard", "") == "Watch"), "the other one catches them")
	await close_map(m)
	Engine.time_scale = 1.0
	await fight_on()
	await win()
	await away()
	m = await come_onto(MAP, hidden, posts)
	watch = m.watch
	ok(watch.guards.size() == 1, "won: the one who fought is gone, the one who is down is not", str(watch.guards.map(func(guard): return guard.name)))
	felled = watch.guards[0] if watch.guards.size() == 1 else null
	ok(felled != null and watch.is_stashed(felled) and not felled.visible and not watch._bodies.has(felled), "and he is where he was put, out of sight")
	Grove.advance(200.0)
	await settle()
	ok(left_lying(m)[2] == 1 and felled != null and watch.is_stashed(felled), "long after its time, the cover stays while he is in it", str(left_lying(m)))
	if felled != null:
		watch._woken(felled, felled)
	await settle()
	Grove.advance(0.1)
	await settle()
	ok(left_lying(m)[2] == 0 and said_on(m).contains("The illusory cover fades."), "and fades once he is brought round out of it", str(left_lying(m)))
	await close_map(m)
	Campaign.stealth_state = {}


func where_nobody_stands():
	log_line("======== over a barrel and in a grate, the spell gone ========")
	# Hovering as the fight began, or as the game was saved, and no longer as the map opens.
	var m = await open_map()
	var barrel := NOWHERE
	for tile in m.scene._blocking:
		if not m.scene._blocking_fliers.has(tile) and not m.scene._small_gaps.has(tile) and not m.scene._climbable.has(tile) and standable(m, tile + Vector2i.LEFT):
			barrel = tile
			break
	await close_map(m)
	ok(barrel != NOWHERE, "a barrel with open ground beside it", str(barrel))
	the_quick_and_the_hidden()
	m = await come_onto(MAP, barrel)
	ok(OutsideMoves.member_tile(m.scene, Campaign.leader()) == barrel and standable(m, barrel) and m.scene.flying(), "over a barrel with their flight over, they are still up, and can go")
	m.party.teleport(at(m, barrel + Vector2i.LEFT))
	await settle()
	ok(not m.scene.flying() and not standable(m, barrel), "and come down on open ground")
	ok(said_on(m).contains("The party comes down."), "which is said")
	await close_map(m)
	# In the grate of the familiar's stage, small no longer.
	const STAGE := "res://maps/stealth_stages/stealth_8.tscn"
	const GRATE := Vector2i(7, 2)
	the_quick_and_the_hidden()
	m = await come_onto(STAGE, GRATE)
	ok(m.scene.is_small_gap(GRATE) and standable(m, GRATE) and m.scene.grove_small.has(Campaign.leader()), "in a grate with Shrink over, whoever stands in it is small until out of it", str(m.scene.grove_small))
	var out := NOWHERE
	for way in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
		if standable(m, GRATE + way) and not m.scene.is_small_gap(GRATE + way):
			out = GRATE + way
	ok(out != NOWHERE, "(open ground beside it)", str(out))
	if out != NOWHERE:
		m.party.teleport(at(m, out))
		for follower in m.party.followers:
			follower.position = m.party.to_local(at(m, out))
		await settle()
		ok(m.scene.grove_small.is_empty() and not standable(m, GRATE), "and out of it, their own size", str(m.scene.grove_small))
	await close_map(m)
	Campaign.stealth_state = {}


## --- On the guards ---
##
## Effects on guards carry into a fight (the designer, 2026-12-18): what of the party's is on one goes in with him, at once or as he comes,
## for what it has left, and is not cast, contested or paid for again. Whoever never came is at it still.


## The crossroads with Alithia, Cyrus and the rest at the left end of a long row, Near three tiles from them and Watch, who is to see
## them, eight. `held` puts something on Near.
func with_near(level: int = 18) -> Dictionary:
	var m = await open_map()
	var here: Vector2i = long_row(m)
	await close_map(m)
	Campaign.reset()
	Campaign.set_party(["alithia", "cyrus", "enfina", "prometheus"], level)
	m = await come_onto(MAP, here, {"Near": here + Vector2i.RIGHT * 3, "Watch": here + Vector2i.RIGHT * 8})
	m.here = here
	m.near = m.map.get_node("Near")
	m.seer = m.map.get_node("Watch")
	return m


func on_guards() -> Array:
	return Grove.records().filter(func(item): return item.get("does", "") == "on_guard")


## The fight Watch catches them into, `arrange` told it first, up to whoever `order` says (indices by name) has the first turn.
func caught_by_watch(m: Dictionary, arrange := Callable()):
	m.watch._caught_by(m.seer)
	var fight: EncounterDefinition = Campaign.current_encounter
	fight.skip_deployment = false
	if arrange.is_valid():
		arrange.call(fight)
	await close_map(m)
	Engine.time_scale = 1.0
	await fight_on()
	battle.reaction_prompt = null
	for comb in battle.combatants:
		if comb.has("stats") and not comb.has("object"):
			comb.max_hp = 9000
			comb.hp = 9000


func guard_called(called: String) -> Dictionary:
	for comb in battle.combatants:
		if comb.get("map_guard", "") == called:
			return comb
	return {}


func entry_of(comb: Dictionary, called: String) -> Dictionary:
	for entry in comb.get("status_effects", []):
		if entry.get("condition") != null and entry.condition.display_name == called:
			return entry
	return {}


## `names` have a turn each, in that order, and it stops on Cyrus.
func turns(names: Array):
	battle.turn_queue = names.map(func(called): return battle.combatants.find(who("cyrus") if called == "cyrus" else guard_called(called)))
	battle.turn = 0
	battle.current_combatant = battle.turn_queue[0]


func till_cyrus() -> bool:
	return await until(func(): return is_same(battle.get_current_combatant(), who("cyrus")) and battle.controller.player_turn and not battle.controller.action_locked, 20.0)


## Whose turn it is ends, and the rest of the order is played.
func hand_on() -> bool:
	battle.advance_turn()
	await settle(2)
	return await till_cyrus()


func a_guard_beckoned():
	log_line("======== a guard a light is leading off, and the fight begins ========")
	var m = await with_near()
	var near: Guard = m.near
	ok(on_guards().is_empty() and m.watch.what_is_on(near).is_empty(), "nothing on anybody yet")
	ok(OutsideMoves.use(m.scene, "alithia", "beckoning_light") and near.mood == Guard.Mood.BEWILDERED, "Beckoning Light leads Near off")
	near._errand_left = 13.0
	var light: Vector2i = m.watch.tile_of(near.errand_at())
	var from: Vector2i = m.watch.tile_of(near.global_position)
	var paid: Array = Campaign.gates_left_outside("alithia")
	await caught_by_watch(m)
	ok(on_guards().is_empty(), "what was on him is not left lying about once he is in the fight", str(on_guards()))
	var body := guard_called("Near")
	var entry := entry_of(body, "Beckoned")
	ok(not body.is_empty() and entry.get("duration", 0) == 3 and entry.get("drawn_to", NOWHERE) == light, "in the fight the light still has him: thirteen seconds are three of his turns",
		str([entry.get("duration"), entry.get("drawn_to"), light]))
	ok(entry.get("source_id", -1) == who("alithia").id and entry.get("spell_gate", -1) == SkillDatabase.skills.beckoning_light.spell_slot_level, "hers, and a spell Dispel Magic can take off him", str([entry.get("source_id"), entry.get("spell_gate")]))
	var lit: Array = battle.zones.filter(func(zone): return zone.tiles == [light])
	ok(lit.size() == 1 and lit[0].turns == 3 and lit[0].owner_id == -1, "and the light is there, as long", str(lit.map(func(zone): return [zone.name, zone.turns])))
	ok(who("alithia").spell_slots == paid, "nothing is paid for it a second time", str([who("alithia").spell_slots, paid]))
	ok(entry_of(guard_called("Watch"), "Beckoned").is_empty(), "nobody else has it")
	ok(body.position == from, "(he starts where he stood)", str([body.position, from]))
	var said := []
	# How far he is from it each time it has him off his guard: once he has gone to it, before he does anything of his own.
	var off := []
	battle.update_information.connect(func(line):
		said.append(line)
		if "Near[/color] is off guard" in line:
			off.append(battle.get_position_distance(body.position, light)))
	# With no Run to come straight back by.
	body.skill_list.erase("run")
	turns(["Near", "cyrus"])
	battle.finish_deployment()
	ok(await till_cyrus(), "(his turn is over)")
	var aside := func() -> int: return said.filter(func(line): return "Near[/color] turns aside" in line).size()
	ok(off == [0] and aside.call() == 1, "as the first turn, his, begins he goes after it", str([from, body.position, light, off]))
	ok(battle.has_restriction(body, "prevents_reactions"), "and is off his guard there")
	ok(entry_of(body, "Beckoned").get("duration", 0) == 2, "two turns of it left", str(entry_of(body, "Beckoned").get("duration")))
	for left in [1, 0]:
		if left == 0:
			# By it already, the third time.
			body.position = light
			battle.place_sprites()
		ok(await hand_on() and maxi(int(entry_of(body, "Beckoned").get("duration", 0)), 0) == left, "a round on, %d" % left, str([battle.round_number, entry_of(body, "Beckoned").get("duration")]))
	ok(off == [0, 0, 0], "each of the three began with him by it", str([off, body.position, light]))
	ok(aside.call() == 2, "  (there already, nothing is said of his going)", str(aside.call()))
	ok(battle._noise_they_heard(body) == Combat.NO_AREA and entry_of(body, "Beckoned").is_empty(), "and it has nothing more to say to him")
	await win()
	await away()
	Campaign.stealth_state = {}


func a_guard_who_comes_late():
	log_line("======== the same, for one who comes a round later, and on other ground ========")
	for elsewhere in [false, true]:
		var m = await with_near()
		OutsideMoves.use(m.scene, "alithia", "beckoning_light")
		m.near._errand_left = 13.0
		var light: Vector2i = m.watch.tile_of(m.near.errand_at())
		await caught_by_watch(m, func(fight):
			for spawn in fight.spawns:
				if spawn.get_meta("guard", "") == "Near":
					spawn.arrives_on_round = 2
			if elsewhere:
				Campaign.map_ground = LABORATORY)
		ok(guard_called("Near").is_empty() and on_guards().size() == 1 and on_guards()[0].clock == "round", "not there yet, his time goes by with the rounds", str(on_guards()))
		turns(["cyrus"])
		battle.finish_deployment()
		await till_cyrus()
		battle.advance_turn()
		await until(func(): return not guard_called("Near").is_empty() and is_same(battle.get_current_combatant(), who("cyrus")), 20.0)
		var body := guard_called("Near")
		var entry := entry_of(body, "Beckoned")
		if elsewhere:
			ok(not body.is_empty() and entry.is_empty() and not battle.zones.any(func(zone): return zone.tiles == [light]) and on_guards().is_empty(), "on other ground there is no such light, and nothing to be drawn to")
		else:
			ok(battle.round_number == 2 and entry.get("duration", 0) == 2 and entry.get("drawn_to", NOWHERE) == light, "in the second round he comes with the seven seconds left: two turns", str([battle.round_number, entry.get("duration"), entry.get("drawn_to")]))
			ok(battle.zones.any(func(zone): return zone.tiles == [light] and zone.turns == 2) and on_guards().is_empty(), "and its light with him")
		await win()
		await away()
		Campaign.map_ground = MAP
		Campaign.stealth_state = {}


## The stopped clock is no condition of its own: it had them blind. A word in his ear, and something in his food, are nothing in a fight yet.
func what_a_fight_has_no_form_for():
	log_line("======== a stopped clock, a suggestion and a fever, in a fight ========")
	var m = await with_near()
	Memento.use(m.scene, "cyrus", ItemDatabase.item("stopped_clock"), OutsideMoves.Use.STOP_TIME)
	ok(m.near.mood == Guard.Mood.BLINDED, "the clock holds Near still, his eyes on nothing")
	await caught_by_watch(m)
	var body := guard_called("Near")
	ok(entry_of(body, "Blind").get("duration", 0) == 1 and entry_of(guard_called("Watch"), "Blind").is_empty(), "in the fight he is Blind for the one turn that is, and Watch, too far off for it, is not", str(entry_of(body, "Blind").get("duration")))
	turns(["Near", "cyrus"])
	battle.finish_deployment()
	ok(await till_cyrus() and entry_of(body, "Blind").is_empty(), "and sees again after it")
	await win()
	await away()
	Campaign.stealth_state = {}
	for what in ["suggestion", "fever"]:
		m = await with_near()
		if what == "suggestion":
			ok(OutsideMoves.use(m.scene, "alithia", "suggestion") and m.near.mood == Guard.Mood.REPORTING, "a word sends Near off on some errand", OutsideMoves.refusal(m.scene, "alithia", "suggestion"))
		else:
			m.watch._poison_takes(m.near, ItemDefinition.Poison.DISEASE)
			ok(m.near.mood == Guard.Mood.SICK, "Near lies ill")
		ok(m.watch.what_is_on(m.near).get("seconds", 0.0) == 300.0, "for five minutes", str(m.watch.what_is_on(m.near)))
		await caught_by_watch(m)
		body = guard_called("Near")
		ok(not body.is_empty() and body.status_effects.is_empty() and on_guards().is_empty(), "%s: he is in the fight as anybody is (what it should be there is the designer's to say)" % what, str(body.get("status_effects")))
		await win()
		await away()
		Campaign.stealth_state = {}


func a_guard_who_never_came():
	log_line("======== guards too far off to come, and back on the map ========")
	var m = await open_map()
	var here: Vector2i = long_row(m)
	var far: Vector2i = find_tile(m, func(tile): return gap(tile, here) >= 16.0 and standable(m, tile + Vector2i.RIGHT) and standable(m, tile + Vector2i.RIGHT * 2) and standable(m, tile + Vector2i.RIGHT * 3))
	await close_map(m)
	ok(far != NOWHERE, "(ground far from the party)", str(far))
	Campaign.reset()
	Campaign.set_party(["alithia", "cyrus", "enfina", "prometheus"], 18)
	var posts := {"Near": here + Vector2i.RIGHT * 3, "Watch": here + Vector2i.RIGHT * 8, "Ill": far + Vector2i.RIGHT * 3}
	var nobody_comes := func(map):
		for setup in map.map.find_children("*", "StealthSetup", true, false):
			setup.joins_within_tiles = 8.5
			setup.tiles_per_late_round = 0.0
	m = await come_onto(MAP, here, posts)
	nobody_comes.call(m)
	var near: Guard = m.map.get_node("Near")
	ok(OutsideMoves.use(m.scene, "alithia", "beckoning_light"), "Near is led off")
	near.global_position = at(m, far)
	near._errand_left = 13.0
	var to: Vector2 = near.errand_at()
	m.watch._poison_takes(m.map.get_node("Ill"), ItemDefinition.Poison.DISEASE)
	m.seer = m.map.get_node("Watch")
	m.here = here
	await caught_by_watch(m)
	ok(guard_called("Near").is_empty() and guard_called("Ill").is_empty() and not guard_called("Watch").is_empty(), "neither of them is in the fight")
	ok(on_guards().size() == 2, "and what is on each is kept", str(on_guards()))
	var text := var_to_str(Campaign.evergrove)
	ok(not text.contains("Object(") and not text.contains("Resource("), "as plain data")
	await win()
	ok(battle.round_number == 1 and on_guards().all(func(item): return item.clock == "map" and item.seconds in [7.0, 294.0]), "the round it took is off both", str(on_guards().map(func(item): return [item.guard, item.seconds, item.clock])))
	await away()
	m = await come_onto(MAP, here, posts)
	near = m.map.get_node_or_null("Near")
	var ill: Guard = m.map.get_node_or_null("Ill")
	ok(near != null and ill != null and m.watch.guards.size() == 2, "back on the map, Watch is gone and they are not", str(m.watch.guards.map(func(guard): return guard.name)))
	if near != null and ill != null:
		ok(near.mood == Guard.Mood.BEWILDERED and is_equal_approx(near.errand_left(), 7.0) and near.errand_at() == to and near.global_position.distance_to(at(m, far)) < 1.0, "Near is where he was, still after the light, for seven seconds more", str([near.mood, near.errand_left()]))
		ok(ill.mood == Guard.Mood.SICK and is_equal_approx(ill.errand_left(), 294.0), "and Ill is as ill as he was", str([ill.mood, ill.errand_left()]))
		ok(on_guards().is_empty() and m.watch.what_is_on(near).get("move", "") == "beckoning_light" and is_equal_approx(m.watch.what_is_on(near).seconds, 7.0), "and would take it into the next fight", str(m.watch.what_is_on(near)))
		near.end_errand()
		ok(m.watch.what_is_on(near).is_empty(), "the light out, there is nothing on him")
	await close_map(m)
	Campaign.stealth_state = {}
