extends "res://StealthHarness.gd"
## What is carried between a map, a save and a fight (campaign/Evergrove.gd; the reliability brief of 2026-12-24, Phase 2): every
## spell that is carried is cast for real in a fight, taken out of it, written to a save, read back and taken into the next; what
## only holds an enemy ends with its fight; what is laid on other ground than the map's; one Hound; Restart Stage; whoever falls or
## is not there; and a map being left as something else happens on it. Suite `grovetime` has the numbers of each.

const Grove = preload("res://campaign/Evergrove.gd")
const GroveMap = preload("res://exploration/GroveMap.gd")

## Fought on crossroads_terrain, the crossroads' own ground under another name.
const AMBUSH := "res://data/encounters/encounter_01_ambush.tres"
## Fought in the city: other ground than the crossroads.
const ELSEWHERE := "res://data/encounters/encounter_03_watcher.tres"
const SLOT := "carried_suite"
const BOOK := ["kindled_hound", "light_void", "shrink", "wall_of_stone", "blight", "company_unseen", "invisibility"]

var game = null
var battle: Combat = null


func suite() -> String:
	return "carried"


func time_limit() -> float:
	return 300.0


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
	await moved_before_it_starts()
	await caught_with_the_hound()
	await restarted()
	await the_familiars_caster()
	await only_the_hound_left()
	await the_company_cut_short()
	await leaving_as_they_are_seen()
	await off_by_the_rainbow()
	DirAccess.remove_absolute(SaveGame.path_of(SLOT))


## --- What the sections share ---


## A fresh run with nobody on a map: `keys` at level 18, Prometheus knowing what he can learn.
func a_party(keys: Array):
	Campaign.reset()
	Campaign.set_party(keys, 18)
	Campaign.learned_spells = {"prometheus": BOOK}
	Campaign.map_ground = MAP


## Into the fight `path` from the crossroads, with the party as it stands.
func into(path: String):
	Campaign.current_map = MAP
	Campaign.return_to_position = true
	var fight: EncounterDefinition = load(path).duplicate(true)
	fight.boss_reveal = false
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
	Campaign.stacks = {"cyrus": {1: 2}}
	Campaign.outside_spent = {"prometheus": [0, 0, 1]}
	Campaign.set_flag("pulled_before")
	Campaign.set_inventory("cyrus", ["cure_potion", "small_bomb"])
	Campaign.map_elements[MAP] = {"fire": {}, "burnt": {}, "ice": {}, "wet": {}, "placed": true}
	Campaign.save_stealth_checkpoint(MAP, scene.party.position_of_leader())
	var as_it_was := {}
	for key in ["gates_spent_outside", "outside_spent", "free_familiar_used", "containers", "stacks", "inventories", "flags", "map_elements"]:
		var value = Campaign.get(key)
		as_it_was[key] = value.duplicate(true) if value is Dictionary else value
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
	var saved: Dictionary = Campaign.snapshot(MAP, scene.party.position_of_leader())
	for key in as_it_was:
		ok(same(saved.get(key), as_it_was[key]), "a save made here has %s as it was on arriving" % key, "%s, was %s" % [saved.get(key), as_it_was[key]])
	ok(saved.evergrove.effects.is_empty(), "and no spell cast since")
	# An old checkpoint, from before these were in it, still starts over.
	var whole: Dictionary = Campaign.stealth_checkpoint.duplicate(true)
	Campaign.restart_stealth()
	for key in as_it_was:
		ok(same(Campaign.get(key), as_it_was[key]), "started over, %s is as it was" % key, "%s, was %s" % [Campaign.get(key), as_it_was[key]])
	ok(Grove.records().is_empty() and Campaign.gates_left_outside("alithia") == iris, "the spell is gone and its casting is back")
	await until(func(): return not SceneTransition.is_changing(), 4.0)
	for key in ["gates_spent_outside", "outside_spent", "free_familiar_used", "elements"]:
		whole.erase(key)
	Campaign.stealth_checkpoint = whole
	Campaign.current_map = MAP
	Campaign.outside_spent = {"alithia": [0, 0, 1]}
	Campaign.restart_stealth()
	ok(Campaign.outside_spent.has("alithia") and Campaign.party_order.size() == 4, "a checkpoint from an older save, without them, starts over too")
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
