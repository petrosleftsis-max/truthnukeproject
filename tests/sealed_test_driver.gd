extends "res://FieldHarness.gd"
## Whoever is Sealed cannot be moved (Combat "Nobody can move them"; the designer, 2026-12-25: "whoever has the Sealed condition cannot
## be moved by anyone's effects, except if the effect specifies so"). Everything that moves somebody is done to somebody Sealed and then
## to the same one without it, staged alike, so nothing passes by standing still for another reason. What the aim says beforehand has to
## agree, a click that would do nothing is refused, and what Moves The Unmovable moves them.

const SEALED := preload("res://data/conditions/sealed.tres")
const SAID := "cannot be moved while Sealed"

## Every function of Combat.gd that puts somebody on another tile. One that is on neither list fails who_moves_anybody: a new way of
## moving somebody asks held_fast (or stays_put) and goes on the first, unless it is nobody's effect.
const ASKS := ["_shove_moves", "apply_drift", "transpose", "shoulder_aside", "_charge_through", "_move_aside", "teleport_to", "_hurl", "climb_onto",
	"dismount", "_drag_back", "drag_held", "_blow_out_of_zone", "_blown_by_the_wind", "_take_inside", "leap_clear", "lunge_at"]
const NOBODYS := {
	"add_combatant": "coming into the fight", "move_double": "an image", "_off_ground_that_closed": "ground that closed under them",
	"revive": "back from the dead, beside where they fell", "_intercept_to": "a run, which nobody rooted has",
	"_carry_riders": "up on somebody who moves", "resize": "growing, where there is room", "_fall_through": "ice gone from under them",
	"_got_away": "gone from the fight", "_bring_back_the_fled": "back in the fight",
	"foresee_shoves": "only foreseen, and put back", "_foresee_one": "only foreseen", "_ai_shove_worth": "only thought of",
	"_plan_attack_sets": "only thought of", "_under_the_read_blow": "only thought of",
}

var lines: Array = []


func suite() -> String:
	return "sealed"


func time_limit() -> float:
	return 200.0


func run_sections():
	who_moves_anybody()
	who_says_so()
	await open_fight(64)
	combat.update_information.connect(func(text): lines.append(text))
	lay_the_field()
	await shoved_and_pulled()
	await blown_and_driven()
	await sent_and_swapped()
	await thrown_and_dragged()
	await charged_and_shouldered()
	await springs_and_swallowing()
	await in_the_water()
	their_own_feet()
	await unless_it_says_so()
	await by_hand()
	await what_keeps_them()
	await the_ais_turn()
	the_words()
	await close_fight()


## `doing` to `comb`, Sealed and then not, everybody staged afresh by `staging` each time: they stay, and then they go. Whatever it says
## of it goes through the log; `says` whether it says that they stay.
func both(title: String, comb: Dictionary, staging: Callable, doing: Callable, says := true):
	for sealed in [true, false]:
		bench()
		for body in combat.combatants:
			body.erase("riding")
			body.erase("riders")
			body.erase("inside")
			body.erase("ride_offset")
		staging.call()
		if sealed:
			seal(comb)
		controller.refresh_occupancy()
		var at: Vector2i = comb.position
		lines.clear()
		await doing.call()
		await settle(1)
		var told: bool = lines.any(func(line): return line.contains(SAID))
		if sealed:
			ok(comb.position == at, "%s: Sealed, %s stays" % [title, comb.name], "%s to %s" % [at - origin, comb.position - origin])
			if says:
				ok(told, "  and the log says so", " | ".join(lines).left(160))
		else:
			ok(comb.position != at, "%s: without it, %s goes" % [title, comb.name], "still at %s" % (at - origin))
			ok(not told, "  with no word of it") if told else null


func seal(comb: Dictionary):
	combat.put_condition(comb, SEALED, 5, "a thing", true)


func condition(key: String) -> ConditionDefinition:
	return load("res://data/conditions/%s.tres" % key)


func entry_of(comb: Dictionary, key: String) -> Dictionary:
	for entry in comb.status_effects:
		if entry.get("condition") == condition(key):
			return entry
	return {}


## `key`'s move, that moves even somebody nobody can.
func moving_anybody(key: String) -> SkillDefinition:
	var skill: SkillDefinition = SkillDatabase.skills[key].duplicate(true)
	skill.moves_the_unmovable = true
	return skill


func who_moves_anybody():
	log_line("======== who puts anybody on another tile ========")
	var text := FileAccess.get_file_as_string("res://combat/Combat.gd")
	var setting := RegEx.create_from_string("(?m)^\\t+[\\w.\\[\\]]*(?:\\.position|\\[\"position\"\\]) = ")
	var drawn := RegEx.create_from_string("(sprite|camera|node|label|light|view|picture|gate)\\w*\\.position = ")
	var found := []
	for block in text.split("\nfunc ").slice(1):
		var name: String = block.get_slice("(", 0)
		for hit in setting.search_all(block):
			if drawn.search(hit.get_string()) == null and not found.has(name):
				found.append(name)
	var unknown := found.filter(func(name): return not ASKS.has(name) and not NOBODYS.has(name))
	ok(unknown.is_empty(), "each of them asks whether they can be moved, or is nobody's effect", str(unknown))
	ok(ASKS.all(func(name): return found.has(name)), "and none of those that ask has gone", str(ASKS.filter(func(name): return not found.has(name))))


func who_says_so():
	log_line("======== who cannot be moved, and what moves them anyway ========")
	var fast := []
	var anyway := []
	for file in DirAccess.get_files_at("res://data/conditions"):
		var each = load("res://data/conditions/" + file) if file.ends_with(".tres") else null
		if each is ConditionDefinition and each.cannot_be_moved:
			fast.append(each.display_name)
		if each is ConditionDefinition and each.moves_the_unmovable:
			anyway.append(each.display_name)
	ok(fast == ["Sealed"], "nobody moves the Sealed, and only them", str(fast))
	for key in SkillDatabase.skills:
		if SkillDatabase.skills[key].moves_the_unmovable:
			anyway.append(key)
	for key in ItemDatabase.items:
		if ItemDatabase.items[key].moves_the_unmovable:
			anyway.append(key)
	ok(anyway.is_empty(), "nothing in the game moves them anyway, so far", str(anyway))


func shoved_and_pulled():
	log_line("======== every move that shoves or pulls ========")
	var enfina := who("enfina")
	var foe := who("barbarian")
	var tried := 0
	for key in SkillDatabase.skills:
		var skill: SkillDefinition = SkillDatabase.skills[key]
		for effect in skill.all_effects():
			if effect == null or not effect.type in [EffectDefinition.EffectType.PUSH, EffectDefinition.EffectType.PULL]:
				continue
			tried += 1
			var pull: bool = effect.type == EffectDefinition.EffectType.PULL
			var stood := func():
				put(enfina, spot(5, 2))
				put(foe, spot(9, 2))
			await both(skill.name, foe, stood, func(): combat.apply_knockback(enfina, foe, effect, pull, skill))
			bench()
			stood.call()
			seal(foe)
			var seen: Array = combat.foresee_shoves(enfina, skill, [foe])
			ok(seen.size() == 1 and seen[0].stays == "Sealed" and seen[0].to == foe.position and seen[0].steps == 0, "  and the aim says so",
				str(seen.map(func(each): return [each.stays, each.to - origin])))
	ok(tried >= 8, "all of them", str(tried))
	log_line("-- what a blast throws")
	await both("A Gale Urn beside them", foe, func():
		put(foe, spot(9, 2))
		var urn: Dictionary = combat.create_combatant(load("res://data/objects/gale_urn.tres"), "gale_urn")
		combat.add_combatant(urn, 1, spot(8, 2)),
		func():
			var urn: Dictionary = combat.combatants[-1]
			urn.hp = 0
			combat.combatant_die(urn)
			await settle(3))
	log_line("-- Crystallised, the base form, is moved as ever")
	bench()
	put(enfina, spot(5, 2))
	put(foe, spot(6, 2))
	combat.put_condition(foe, condition("crystallised"), 3, "a thing")
	combat.apply_knockback(enfina, foe, SkillDatabase.skills.shoving_strike.effects[0], false, SkillDatabase.skills.shoving_strike)
	ok(foe.position.x > spot(6, 2).x, "shoved", str(foe.position - origin))


func blown_and_driven():
	log_line("======== winds ========")
	var foe := who("barbarian")
	var mage := who("prometheus")
	await both("Windswept", foe, func():
		put(foe, spot(9, 3))
		combat.put_condition(foe, condition("windswept"), 3, "a thing"), func(): combat.apply_drift(foe))
	await both("Buffeted", foe, func():
		put(foe, spot(5, 3))
		combat.put_condition(foe, condition("buffeted"), 3, "a thing")
		entry_of(foe, "buffeted")["way"] = Vector2i.RIGHT, func():
			ok(combat.buffeted_walk(foe).is_empty() == combat.held_fast(foe), "  the board shows a way they are driven only if they will be")
			await combat._drive_the_buffeted(foe))
	log_line("-- the aim, for a spell that leaves one of them")
	bench()
	put(mage, spot(3, 3))
	put(foe, spot(6, 3))
	var swoon: SkillDefinition = SkillDatabase.skills.wind_swoon
	ok(combat.foresee_shoves(mage, swoon, [foe]).any(func(each): return not each.drift.is_empty()), "Windswept would blow them about")
	seal(foe)
	ok(combat.foresee_shoves(mage, swoon, [foe]).all(func(each): return each.drift.is_empty() and each.stays == "Sealed"), "Sealed, it says they stay put")
	log_line("-- a ground that throws them out")
	await both("Wind Swoon's ground", foe, func():
		put(mage, spot(1, 1))
		put(foe, spot(8, 3)), func():
			combat.lay_zone(mage, swoon.all_effects()[-1], [spot(8, 3), spot(7, 3), spot(9, 3)], swoon)
			combat._blow_out_of_zone(foe, combat.zones[-1])
			combat.zones.pop_back(), false)
	log_line("-- the weather's, on somebody flying")
	await both("A strong wind", foe, func():
		put(foe, spot(5, 3))
		foe.movement_class = 1, func():
			combat.wind = Vector2i.RIGHT
			ok(combat.light.under_the_sky(foe.position), "  under the open sky")
			combat._blown_by_the_wind(foe)
			combat.wind = Vector2i.ZERO
			foe.movement_class = 0, false)


func sent_and_swapped():
	log_line("======== sent and swapped ========")
	var mage := who("prometheus")
	var friend := who("cyrus")
	var foe := who("barbarian")
	foe.stats[Stats.stat_key(Stats.Type.SELF)] = 0
	var stood := func():
		turn_for(mage, spot(3, 3))
		mage.spell_slots[2] = 9
		mage.spell_slots[1] = 9
		put(friend, spot(4, 3))
		put(foe, spot(4, 1))
	await both("Hermes Step", friend, stood, func(): await combat.use_skill("hermes_step", mage, friend.position, false, false, spot(6, 4)), false)
	await both("Transposition, first aimed at", friend, stood, func(): await combat.use_skill("transposition", mage, friend.position, false, false, foe.position), false)
	await both("Transposition, aimed at next", foe, stood, func(): await combat.use_skill("transposition", mage, friend.position, false, false, foe.position))
	bench()
	stood.call()
	seal(foe)
	ok(not combat.can_transpose(friend, foe) and not combat.can_transpose(foe, friend), "they change places with nobody")
	await both("Sent by anything at all", foe, stood, func(): combat.transpose(mage, SkillDatabase.skills.transposition, foe, friend))


func thrown_and_dragged():
	log_line("======== thrown and dragged ========")
	var enfina := who("enfina")
	var foe := who("barbarian")
	var friend := who("cyrus")
	foe.stats["physical"] = 1
	for one in [foe, friend]:
		await both("Hurl", one, func():
			turn_for(enfina, spot(5, 3))
			put(one, spot(6, 3)), func(): await combat.use_skill("hurl", enfina, one.position, false, false, spot(5, 1)), false)
	log_line("-- held, and walked away from")
	for one in [foe, friend]:
		await both("A walk with %s in her grip" % one.name, one, func():
			turn_for(enfina, spot(5, 3))
			put(one, spot(6, 3))
			combat.apply_effect(enfina, one, SkillDatabase.skills.grab.effects[0], SkillDatabase.skills.grab, false), func():
				ok(combat.holder_of(one).get("id", -1) == enfina.id, "  taken hold of")
				if combat.held_fast(one):
					ok(combat.drag_cost(enfina) == 1, "  costing her nothing: she takes nobody along")
				enfina.position = spot(3, 3)
				controller.refresh_occupancy()
				combat.drag_held(enfina, true)
				combat.check_holds()
				ok(combat.is_held(one) == (one.position != spot(6, 3)), "  let go of where they stay, held where they come along"), false)
	await both("Dragged back by whoever holds them", foe, func():
		put(enfina, spot(5, 3))
		put(foe, spot(8, 3)), func(): combat._drag_back(foe, enfina, spot(6, 3)))
	log_line("-- up on somebody who bucks")
	var held_on := 0
	var fell := 0
	var rolled := {}
	for sealed in [true, false]:
		for i in 12:
			bench()
			put(foe, spot(8, 3))
			put(friend, spot(8, 2))
			foe["size"] = Sizes.Size.MONSTROUS
			combat.climb_onto(friend, foe)
			ok(friend.has("riding"), "up on it") if not friend.has("riding") else null
			if sealed:
				seal(friend)
			combat.rng.seed = 40 + i
			combat._ai_shake_off(foe)
			ok(rolled.get(i, combat.rng.state) == combat.rng.state, "  as many rolls either way") if rolled.has(i) and rolled[i] != combat.rng.state else null
			rolled[i] = combat.rng.state
			if sealed:
				held_on += 1 if friend.has("riding") else 0
			else:
				fell += 0 if friend.has("riding") else 1
			if friend.has("riding"):
				combat.dismount(friend)
	foe["size"] = foe.get("base_size", Sizes.Size.HUMAN)
	ok(held_on == 12, "Sealed, twelve times of twelve he is not thrown off", str(held_on))
	ok(fell > 0, "without it, now and then he is", str(fell))


func charged_and_shouldered():
	log_line("======== charged at, and shouldered ========")
	var enfina := who("enfina")
	var foe := who("barbarian")
	var friend := who("cyrus")
	foe.stats["physical"] = 1
	var charge: SkillDefinition = SkillDatabase.skills.breakthrough
	for one in [foe, friend]:
		await both("Breakthrough", one, func():
			turn_for(enfina, spot(3, 3))
			put(one, spot(5, 3)), func():
				var sealed: bool = combat.held_fast(one)
				var told: Dictionary = combat.charge_outcome(enfina, charge, spot(8, 3))
				var hp: int = one.hp
				await combat.use_skill("breakthrough", enfina, spot(8, 3), false)
				await board_waits()
				ok(told.ends == enfina.position and enfina.position == (spot(4, 3) if sealed else spot(8, 3)), "  she ends where the aim said, %s" % (
					"stopped before them" if sealed else "past them"), "%s, said %s" % [enfina.position - origin, told.ends - origin])
				if one == foe:
					ok(one.hp < hp and is_same(told.stopper, foe) == sealed, "  and they take the blow%s" % (" as somebody with nowhere to go does" if sealed else ""))
				else:
					ok(one.hp == hp, "  and no friend is hurt"), false)
	log_line("-- alight, going through somebody smaller")
	foe["size"] = Sizes.Size.SMALL
	await both("Shoulder Through", foe, func():
		turn_for(enfina, spot(3, 3))
		combat.put_condition(enfina, condition("burn"), 3, "a thing")
		put(foe, spot(5, 3)), func():
			ok(combat.shouldered_at(enfina, foe.position).is_empty() == combat.held_fast(foe), "  she can walk through them, or she cannot")
			ok(combat.bursts_for(enfina).has(foe.position) != combat.held_fast(foe), "  and her walk goes by it")
			if not combat.shouldered_at(enfina, foe.position).is_empty():
				combat.shoulder_aside(enfina, foe, Vector2i.RIGHT), false)
	foe["size"] = foe.get("base_size", Sizes.Size.HUMAN)


func springs_and_swallowing():
	log_line("======== springs, leaps, and being swallowed ========")
	var foe := who("barbarian")
	var cyrus := who("cyrus")
	var apart := func():
		put(foe, spot(9, 3))
		put(cyrus, spot(4, 3))
	await both("Its last lunge", foe, apart, func(): await combat.lunge_at(foe, cyrus, SkillDatabase.skills.savage_bite), false)
	await both("His leap clear", cyrus, func():
		put(foe, spot(5, 3))
		put(cyrus, spot(6, 3)), func(): await combat.leap_clear(cyrus, foe, 5))
	var devour: SkillDefinition = SkillDatabase.skills.devour
	var takes_in: EffectDefinition = devour.all_effects().filter(func(effect): return effect.type == EffectDefinition.EffectType.SWALLOW)[0]
	foe["size"] = Sizes.Size.LARGE
	await both("Swallowed", cyrus, func():
		put(foe, spot(5, 3))
		put(cyrus, spot(6, 3))
		combat.apply_effect(foe, cyrus, SkillDatabase.skills.grab.effects[0], SkillDatabase.skills.grab, false), func():
			var said: String = combat.refusal_for(foe, devour, cyrus.position)
			ok(said.contains(SAID) == combat.held_fast(cyrus), "  and whoever would is told", said)
			combat.swallow(foe, cyrus, takes_in, devour)
			ok(combat.is_inside(cyrus) != combat.held_fast(cyrus), "  taken inside, or not"))
	if cyrus.has("riding"):
		combat.dismount(cyrus)
	bench()
	cyrus.erase("inside")
	cyrus.sprite.visible = true
	log_line("-- a Chomp, on somebody nearly gone")
	put(foe, spot(5, 3))
	put(cyrus, spot(6, 3))
	var chomp: SkillDefinition = SkillDatabase.skills.chomp
	ok(combat._swallowing_effect(foe, cyrus, chomp, 1) != null, "takes them whole")
	seal(cyrus)
	ok(combat._swallowing_effect(foe, cyrus, chomp, 1) == null, "Sealed, it only bites them")
	foe["size"] = foe.get("base_size", Sizes.Size.HUMAN)


func in_the_water():
	log_line("======== a sluice drawing them in ========")
	var foe := who("barbarian")
	bench()
	for y in 5:
		for x in range(8, 13):
			tile_map.set_cell(0, spot(x, y), 0, Vector2i(6, 0), 1)
			controller.retile(spot(x, y))
	var gate := Sluice.new()
	gate.flag = "sealed_suite_gate"
	gate.size_tiles = Vector2i(5, 5)
	tile_map.add_child(gate)
	gate.position = tile_map.map_to_local(spot(8, 0))
	combat._begin_water(tile_map, tile_map)
	await both("The water", foe, func(): put(foe, spot(12, 2)), func(): combat.sluices._draw_them_in(gate))
	gate.queue_free()
	for y in 5:
		for x in range(8, 13):
			tile_map.set_cell(0, spot(x, y), floor_source, floor_atlas, floor_alternative)
			controller.retile(spot(x, y))
	await settle(2)
	combat._begin_water(null, tile_map)


## Their own moves are effects like anybody's.
func their_own_feet():
	log_line("======== their own moves ========")
	bench()
	var cyrus := who("cyrus")
	var mage := who("prometheus")
	var enfina := who("enfina")
	put(cyrus, spot(5, 3))
	var foe := who("barbarian")
	put(foe, spot(6, 3))
	for pair in [[mage, "mist_step"], [cyrus, "shadow_step"], [cyrus, "blink_strike"], [enfina, "breakthrough"]]:
		var one: Dictionary = pair[0]
		var skill: SkillDefinition = SkillDatabase.skills[pair[1]]
		bench()
		put(one, spot(9, 3))
		# Out of the light, where Shadow Step goes from.
		combat.light.levels[spot(9, 3)] = Light.Level.DARK
		var free: String = combat._unmoved_refusal(one, skill, spot(9, 2), {})
		ok(free == "" and combat.wasted_on(one, skill) == "", "%s: as ever" % skill.name, free + combat.wasted_on(one, skill))
		seal(one)
		var said: String = combat._unmoved_refusal(one, skill, spot(9, 2), {})
		ok(said == "%s %s" % [one.name, SAID] and combat.refusal_for(one, skill, spot(9, 2)) != "", "  Sealed, it takes %s nowhere" % one.name, said)
		var does_more: bool = pair[1] == "blink_strike"
		ok((combat.wasted_on(one, skill) == "") == does_more, "  and is %s" % ("still a blow where he stands" if does_more else "greyed for doing nothing"),
			combat.wasted_on(one, skill))
	ok(combat._unmoved_refusal(cyrus, SkillDatabase.skills.blink_strike, cyrus.position, {}) == "", "struck where he stands, nothing is refused him")
	log_line("-- somebody Unstoppable, whom nothing roots")
	var hers: Array = enfina.passives
	var nothing_stops_her: PassiveDefinition = load("res://data/subclasses/vanguard.tres").passives.filter(func(passive): return passive.unstoppable)[0]
	enfina.passives = hers + [nothing_stops_her]
	bench()
	put(enfina, spot(9, 3))
	seal(enfina)
	var charge: SkillDefinition = SkillDatabase.skills.breakthrough
	ok(combat.refusal_for(enfina, charge, spot(12, 3)) == "" and combat.wasted_on(enfina, charge) == "", "goes where she will, Sealed or not",
		combat.refusal_for(enfina, charge, spot(12, 3)))
	combat.apply_knockback(foe, enfina, SkillDatabase.skills.shoving_strike.effects[0], false, SkillDatabase.skills.shoving_strike)
	ok(enfina.position == spot(9, 3), "and nobody else moves her", str(enfina.position - origin))
	enfina.passives = hers
	log_line("-- a step after a blow")
	var stepping: PassiveDefinition = load("res://data/subclasses/skirmisher.tres").passives.filter(func(passive): return passive.step_tiles > 0)[0]
	var kept: Array = cyrus.passives
	cyrus.passives = kept + [stepping]
	for sealed in [false, true]:
		bench()
		put(cyrus, spot(9, 3))
		if sealed:
			seal(cyrus)
		ok(combat.step_tiles_after(cyrus, SkillDatabase.skills[stepping.step_after[0]]).is_empty() == sealed, "Sealed, no %s" % stepping.name if sealed else "%s, as ever" % stepping.name)
	cyrus.passives = kept


func unless_it_says_so():
	log_line("======== unless the effect says so ========")
	var enfina := who("enfina")
	var foe := who("barbarian")
	var friend := who("cyrus")
	bench()
	put(enfina, spot(5, 3))
	put(foe, spot(6, 3))
	seal(foe)
	var shove := moving_anybody("shoving_strike")
	var seen: Array = combat.foresee_shoves(enfina, shove, [foe])
	combat.apply_knockback(enfina, foe, shove.effects[0], false, shove)
	ok(foe.position.x > spot(6, 3).x and seen[0].to == foe.position and seen[0].stays == "", "a shove that says so shoves them, as the aim said", str(foe.position - origin))
	put(friend, spot(5, 4))
	seal(friend)
	var throw := moving_anybody("hurl")
	ok(combat._grip_refusal(enfina, throw, friend) == "" and combat._unmoved_refusal(enfina, throw, friend.position, friend) == "", "so does a throw")
	ok(combat.can_transpose(friend, foe, moving_anybody("transposition")), "a swap")
	ok(combat._aside_tile(foe, foe.position, Vector2i.RIGHT, enfina, moving_anybody("breakthrough")).x != -99999, "a charge")
	ok(combat._unmoved_refusal(friend, moving_anybody("mist_step"), spot(9, 1), {}) == "", "a blink of their own")
	log_line("-- a condition that says so")
	bench()
	put(foe, spot(5, 3))
	var driving: ConditionDefinition = condition("buffeted").duplicate()
	driving.moves_the_unmovable = true
	combat.put_condition(foe, driving, 3, "a thing")
	foe.status_effects[-1]["way"] = Vector2i.RIGHT
	seal(foe)
	ok(combat.buffeted_walk(foe).get("to") == spot(10, 3), "is shown driving them")
	await combat._drive_the_buffeted(foe)
	ok(foe.position == spot(10, 3), "and drives them", str(foe.position - origin))


func by_hand():
	log_line("======== with the player's own controls ========")
	var enfina := who("enfina")
	var mage := who("prometheus")
	var foe := who("barbarian")
	var friend := who("cyrus")
	for stat in foe.stats:
		foe.stats[stat] = 1
	for one in [friend, foe]:
		bench()
		turn_for(enfina, spot(5, 3))
		put(one, spot(6, 3))
		seal(one)
		var said: String = await click_with("hurl", one.position)
		ok(said == "%s %s" % [one.name, SAID] and one.position == spot(6, 3) and not enfina.skill_used_this_turn, "Hurl, clicked at %s Sealed, is refused and costs nothing" % one.name, said)
		said = await click_with("grab", one.position, true)
		ok(said == "" and combat.is_held(one), "Grab still takes hold of them", said)
	log_line("-- a Gust Blast")
	bench()
	turn_for(mage, spot(3, 3))
	mage.spell_slots[1] = 9
	put(foe, spot(8, 3))
	seal(foe)
	controller.set_selected_skill("gust_blast")
	controller.begin_target_selection()
	controller.preview_aim_at_combatant(foe)
	var prompt := prompt_reads()
	ok(prompt.contains("Stays put: Sealed") and not prompt.contains("Shoved"), "the prompt says they stay put, and why", prompt)
	controller.cancel_skill_selection(true)
	var hp: int = foe.hp
	var went: String = await click_with("gust_blast", foe.position)
	ok(went == "" and foe.position == spot(8, 3) and foe.hp < hp, "it hurts them where they stand", "%s; %s, %d of %d" % [went, foe.position - origin, foe.hp, hp])
	ok(not entry_of(foe, "windswept").is_empty(), "and leaves its Windswept on them")
	log_line("-- a blink of his own")
	bench()
	turn_for(mage, spot(5, 3))
	mage.spell_slots[1] = 9
	seal(mage)
	went = await click_with("mist_step", spot(6, 3))
	ok(went.contains(SAID) and mage.position == spot(5, 3), "Mist Step, Sealed, is refused", went)
	bench()
	turn_for(friend, spot(5, 3))
	put(foe, spot(6, 3))
	seal(friend)
	if not friend.skill_list.has("blink_strike"):
		friend.skill_list.append("blink_strike")
	went = await click_with("blink_strike", spot(5, 2))
	ok(went.contains(SAID) and friend.position == spot(5, 3), "Blink Strike at another tile is refused too", went)
	hp = foe.hp
	went = await click_with("blink_strike", spot(5, 3))
	ok(went == "" and friend.position == spot(5, 3) and foe.hp <= hp, "let go where he stands, it is still a blow", "%s; %d of %d" % [went, foe.hp, hp])


## Aimed at somebody Sealed, whatever would move them says that it cannot and what Sealed is (the designer, 2026-12-25: "When someone tries to
## click on a sealed creature to move it in any way, show a preview showing the sealed's definition"): pointed at, clicked, or from their face.
func what_keeps_them():
	log_line("======== what it is, where a move is aimed ========")
	var enfina := who("enfina")
	var mage := who("prometheus")
	var foe := who("barbarian")
	var other := who("sorcerer")
	var friend := who("cyrus")
	for one in [foe, other]:
		for stat in one.stats:
			one.stats[stat] = 1
	log_line("-- a throw")
	for one in [friend, foe]:
		for sealed in [false, true]:
			bench()
			turn_for(enfina, spot(5, 3))
			put(one, spot(6, 3))
			if sealed:
				seal(one)
			aim("hurl")
			controller._preview_hits(one.position)
			ok(tells(one) == sealed, "Hurl, pointed at %s %s" % [one.name, "Sealed: that they cannot be moved, and what Sealed is" if sealed else "as ever: no word of it"], prompt_reads())
			if sealed:
				ok(prompt_reads().contains("wears off"), "  and when it comes off", prompt_reads())
				combat.game_ui.hide_hit_preview()
				ok(not controller.aim_click(one.position) and tells(one), "  a click says it again, with the pointer still where it was", prompt_reads())
				combat.game_ui.hide_hit_preview()
				ok(not controller.aim_at_combatant(one) and tells(one), "  and so does a click on their face", prompt_reads())
				ok(combat.game_ui._face_tip(combat.game_ui, one) == "", "  whose own tooltip leaves it to the prompt", combat.game_ui._face_tip(combat.game_ui, one))
			controller.cancel_skill_selection(true)
	log_line("-- a sending, a swap and a blink")
	bench()
	turn_for(mage, spot(3, 3))
	mage.spell_slots[1] = 9
	mage.spell_slots[2] = 9
	put(friend, spot(4, 3))
	put(foe, spot(4, 1))
	seal(foe)
	seal(friend)
	aim("hermes_step")
	controller._preview_hits(friend.position)
	ok(tells(friend), "Hermes Step, choosing who goes", prompt_reads())
	controller.cancel_skill_selection(true)
	bench()
	turn_for(mage, spot(3, 3))
	put(friend, spot(4, 3))
	put(foe, spot(4, 1))
	seal(foe)
	aim("transposition")
	ok(controller.aim_click(friend.position), "Transposition, one chosen")
	controller._preview_hits(foe.position)
	ok(tells(foe), "  and the one to change places with", prompt_reads())
	controller.cancel_skill_selection(true)
	bench()
	turn_for(mage, spot(5, 3))
	seal(mage)
	aim("mist_step")
	controller._preview_hits(spot(6, 3))
	ok(tells(mage), "a blink of his own", prompt_reads())
	controller.cancel_skill_selection(true)
	log_line("-- a blow that would shove")
	bench()
	turn_for(mage, spot(3, 3))
	mage.spell_slots[1] = 9
	put(foe, spot(8, 3))
	seal(foe)
	aim("gust_blast")
	controller._preview_hits(foe.position)
	ok(prompt_reads().count("Stays put: Sealed") == 1 and prompt_reads().count(SEALED.description) == 1, "Gust Blast, which hurts them where they stand", prompt_reads())
	foe.status_effects = []
	controller._preview_hits(foe.position)
	ok(not prompt_reads().contains(SEALED.description) and prompt_reads().contains("Shoved"), "  without it, no word of it", prompt_reads())
	controller.cancel_skill_selection(true)
	bench()
	turn_for(enfina, spot(5, 3))
	put(foe, spot(6, 3))
	put(other, spot(6, 2))
	seal(foe)
	seal(other)
	aim("sweep_strike")
	controller._preview_hits(foe.position)
	ok(prompt_reads().count("Stays put: Sealed") == 2 and prompt_reads().count(SEALED.description) == 1, "Sweep Strike at two of them: each stays put, and what it is once", prompt_reads())
	other.status_effects = []
	controller._preview_hits(foe.position)
	ok(prompt_reads().count("Stays put: Sealed") == 1 and prompt_reads().count("Shoved") == 1 and prompt_reads().count(SEALED.description) == 1, "  one of the two: one stays, one goes", prompt_reads())
	controller.cancel_skill_selection(true)
	log_line("-- a charge")
	for one in [foe, friend]:
		bench()
		turn_for(enfina, spot(3, 3))
		put(one, spot(5, 3))
		seal(one)
		aim("breakthrough")
		controller._preview_hits(spot(8, 3))
		ok(tells(one), "Breakthrough at %s" % one.name, prompt_reads())
		one.status_effects = []
		controller._preview_hits(spot(8, 3))
		ok(not prompt_reads().contains(SEALED.description), "  without it, no word of it", prompt_reads())
		controller.cancel_skill_selection(true)
	log_line("-- a grip, to drag them by")
	bench()
	turn_for(enfina, spot(5, 3))
	put(foe, spot(6, 3))
	seal(foe)
	aim("grab", true)
	controller._preview_hits(foe.position)
	ok(tells(foe), "Grab, which takes hold of them and drags them nowhere", prompt_reads())
	controller.cancel_skill_selection(true)
	log_line("-- nobody is given away")
	bench()
	turn_for(enfina, spot(5, 3))
	put(foe, spot(6, 3))
	seal(foe)
	combat.set_hidden(foe, true)
	ok(combat.hidden_from(enfina, foe), "somebody she cannot see")
	aim("hurl")
	controller._preview_hits(foe.position)
	ok(not prompt_reads().contains("Sealed"), "  is not told of", prompt_reads())
	controller.cancel_skill_selection(true)
	combat.set_hidden(foe, false)
	log_line("-- in the words written on it")
	bench()
	turn_for(enfina, spot(5, 3))
	put(foe, spot(6, 3))
	seal(foe)
	var itself: ConditionDefinition = SEALED
	var kept: String = itself.description
	itself.description = "Words of the designer's own."
	aim("hurl")
	controller._preview_hits(foe.position)
	ok(prompt_reads().contains("Words of the designer's own.") and not prompt_reads().contains(kept), "whatever they come to be", prompt_reads())
	itself.description = kept
	controller.cancel_skill_selection(true)


func aim(key: String, secondary := false):
	controller.set_selected_skill(key, secondary)
	controller.begin_target_selection()


## Whether the prompt says that `one` cannot be moved, and what Sealed is.
func tells(one: Dictionary) -> bool:
	return prompt_reads().contains("%s %s" % [one.name, SAID]) and prompt_reads().contains(SEALED.description)


## An enemy that is Sealed plays its turn out, and plans no move that would be refused.
func the_ais_turn():
	log_line("======== an enemy, Sealed ========")
	var foe := who("barbarian")
	var enfina := who("enfina")
	var blink: SkillDefinition = SkillDatabase.skills.blink_strike
	bench()
	put(foe, spot(6, 3))
	put(enfina, spot(8, 3))
	ok(combat.aim_for_copied_skill(foe, blink, enfina) != foe.position, "it would blink at her")
	seal(foe)
	ok(combat.aim_for_copied_skill(foe, blink, enfina) == foe.position, "Sealed, it strikes where it stands", str(combat.aim_for_copied_skill(foe, blink, enfina) - origin))
	put(enfina, spot(7, 3))
	var kept: Array = foe.skill_list.duplicate()
	foe.skill_list = ["blink_strike"]
	combat.turn_queue = [combat.combatants.find(foe), combat.combatants.find(enfina)]
	combat.turn = 0
	give_turn(foe)
	var begun := []
	var note := func(comb): begun.append(comb.name)
	combat.turn_advanced.connect(note)
	combat.ai_process(foe)
	await board_waits()
	combat.turn_advanced.disconnect(note)
	ok(not begun.is_empty() and is_same(combat.get_current_combatant(), enfina), "its turn is played and over", str(begun))
	ok(foe.position == spot(6, 3), "and it is where it was", str(foe.position - origin))
	foe.skill_list = kept


func the_words():
	log_line("======== what it says ========")
	ok(SEALED.description.contains("unable to be moved by any means"), "its description, the designer's", SEALED.description)
	var bare: ConditionDefinition = SEALED.duplicate()
	bare.description = ""
	ok(bare.describe().to_lower().contains("cannot move or be moved"), "its working line", bare.describe())
	bare.prevents_movement = false
	ok(bare.describe().to_lower().contains("cannot be moved"), "for one that could still walk", bare.describe())
