extends "res://FieldHarness.gd"
## The upgraded elements' conditions (Combat "The upgraded conditions"; the designer, 2026-12-10): Ionized over Burn, Glaciated over
## Frozen, Buffeted over Windswept, Sealed over Crystallised, Corroded over Poisoned. The upgraded one takes the base one off, the base
## one only renews it, a raised spell puts the upgraded one on, Glaciated slides when shoved or pulled, Buffeted is driven five tiles
## the way its caster chose, frosty ground doubles a shove, and Soaked doubles Frozen and Glaciated.

const PAIRS := {"burn": ["ionized", Damage.Type.PLASMA], "frozen": ["glaciated", Damage.Type.ICE], "windswept": ["buffeted", Damage.Type.PRESSURE],
	"crystallised": ["sealed", Damage.Type.METAL], "poisoned": ["corroded", Damage.Type.ACID]}


func suite() -> String:
	return "upgraded"


func time_limit() -> float:
	return 180.0


func run_sections():
	the_files()
	await open_fight()
	if not lay_the_field():
		ok(false, "open ground to shove somebody about on")
		await close_fight()
		return
	one_at_a_time()
	ionized()
	sealed_and_corroded()
	await raised_by_a_spell()
	glaciated()
	await buffeted()
	slippery_ground()
	soaked()
	deadly_ground()
	immune()
	await close_fight()


func condition(key: String) -> ConditionDefinition:
	return load("res://data/conditions/%s.tres" % key)


func on(comb: Dictionary) -> Array:
	return comb.status_effects.filter(func(entry): return entry.get("stat", "") == "condition").map(func(entry): return entry.condition.display_name)


func entry_of(comb: Dictionary, key: String) -> Dictionary:
	for entry in comb.status_effects:
		if entry.get("condition") == condition(key):
			return entry
	return {}


## A spell's effect putting `key` on, at `share` of a blow for `turns`.
func putting(key: String, share: float = 0.5, turns: int = 4) -> EffectDefinition:
	var effect := EffectDefinition.new()
	effect.type = EffectDefinition.EffectType.CONDITION
	effect.condition = condition(key)
	effect.condition_duration = turns
	effect.condition_dot_modifier = share
	return effect


func the_files():
	log_line("======== the five, as written ========")
	for base in PAIRS:
		var weaker := condition(base)
		var upgraded := condition(PAIRS[base][0])
		ok(weaker.raised_form == upgraded and upgraded.dot_type == PAIRS[base][1], "%s's upgraded form is %s, of %s" % [weaker.display_name,
			upgraded.display_name, Damage.type_name(PAIRS[base][1])])
		ok(Combat.outranks(upgraded, weaker) and not Combat.outranks(weaker, upgraded), "which stands over it, and not the other way")
		ok(Damage.upgraded_form(weaker.dot_type) == upgraded.dot_type, "and its element is that one's, upgraded")
	ok(condition("ionized").movement_factor == 2.0 and condition("ionized").dot_min > condition("burn").dot_max, "Ionized burns harder and doubles movement")
	ok(condition("glaciated").slides_when_shoved and condition("glaciated").prevents_secondary and condition("glaciated").movement_change == condition("frozen").movement_change,
		"Glaciated is Frozen, and slides")
	ok(condition("buffeted").pushed_tiles == 5 and condition("buffeted").drift_tiles == 0, "Buffeted moves them five tiles, and not at random")
	ok(condition("sealed").prevents_movement and condition("sealed").max_range == 1, "Sealed holds them and brings their range down to a tile")
	ok(condition("corroded").prevents_reactions and condition("corroded").defense_change < 0.0 and condition("corroded").dot_max == condition("poisoned").dot_max,
		"Corroded is Poisoned, and eats Defense")


func one_at_a_time():
	log_line("======== never both at once ========")
	var mage := who("prometheus")
	var foe: Dictionary = foes()[0]
	var spell: SkillDefinition = SkillDatabase.skills["burner"]
	for base in PAIRS:
		bench()
		var upgraded: String = PAIRS[base][0]
		combat.apply_effect(mage, foe, putting(base), spell, false)
		ok(on(foe) == [condition(base).display_name], "%s goes on" % condition(base).display_name, str(on(foe)))
		combat.apply_effect(mage, foe, putting(upgraded, 0.5, 5), spell, false)
		ok(on(foe) == [condition(upgraded).display_name], "%s takes it off" % condition(upgraded).display_name, str(on(foe)))
		var had := entry_of(foe, upgraded)
		var was: float = had.dot_base
		combat.apply_effect(who("cyrus"), foe, putting(base, 0.25, 2), spell, false)
		var now := entry_of(foe, upgraded)
		ok(on(foe) == [condition(upgraded).display_name], "%s on top of it leaves it what it is" % condition(base).display_name, str(on(foe)))
		ok(now.duration == 2 and now.dot_base < was and now.source_id == who("cyrus").id, "with the new one's duration and damage",
			"%d turns, %s from %s" % [now.duration, now.dot_base, was])
	bench()
	combat.put_condition(foe, condition("ionized"), 4, "a thing")
	combat.put_condition(foe, condition("burn"), 2, "a keg")
	ok(on(foe) == ["Ionized"] and foe.status_effects[0].duration == 2, "the same from what is no skill: an aura, a keg")
	var before: int = foe.hp
	combat.start_of_turn_effects(foe)
	ok(foe.hp < before, "and it ticks", "%d" % (before - foe.hp))
	bench()
	combat.put_condition(foe, condition("deeply_corroded"), 4, "a thing")
	combat.put_condition(foe, condition("corroded"), 3, "a thing")
	combat.put_condition(foe, condition("poisoned"), 2, "a thing")
	ok(on(foe) == ["Deeply Corroded"] and foe.status_effects[0].duration == 2, "Deeply Corroded stands over Corroded and Poisoned alike", str(on(foe)))


func ionized():
	log_line("======== Ionized ========")
	bench()
	var enfina := who("enfina")
	var own: int = combat.get_effective_stat(enfina, "movement")
	combat.put_condition(enfina, condition("ionized"), 3, "a thing")
	ok(combat.get_effective_stat(enfina, "movement") == own * 2, "movement doubled", "%d from %d" % [combat.get_effective_stat(enfina, "movement"), own])
	ok(Combat.burn_turns_of(enfina) == 3, "and it is burning, to everything that asks")
	combat._after_own_fire(enfina, SkillDatabase.skills["cauterise"])
	ok(Combat.burn_turns_of(enfina) == 0, "Cauterise puts it out as it does a Burn")


func sealed_and_corroded():
	log_line("======== Sealed and Corroded ========")
	bench()
	var cyrus := who("cyrus")
	var gun: SkillDefinition = SkillDatabase.skills["gun"]
	ok(combat.effective_max_range(cyrus, gun) > 1, "Cyrus's gun carries", str(combat.effective_max_range(cyrus, gun)))
	combat.put_condition(cyrus, condition("sealed"), 3, "a thing")
	ok(combat.effective_max_range(cyrus, gun) == 1 and combat.get_effective_stat(cyrus, "movement") == 0, "Sealed, it reaches a tile and he stays where he is")
	bench()
	var defense: int = combat.stat_of(cyrus, Stats.Type.DEFENSE)
	combat.put_condition(cyrus, condition("corroded"), 3, "a thing")
	ok(combat.stat_of(cyrus, Stats.Type.DEFENSE) < defense and combat.has_restriction(cyrus, "prevents_reactions"), "Corroded, less Defense and no reactions")
	combat._lift_conditions(cyrus, [condition("poisoned")])
	ok(on(cyrus).is_empty(), "what lifts Poisoned lifts Corroded")


func raised_by_a_spell():
	log_line("======== a raised spell puts the upgraded one on ========")
	bench()
	var mage := who("prometheus")
	var foe: Dictionary = foes()[0]
	var burner: SkillDefinition = SkillDatabase.skills["burner"]
	combat.apply_effect(mage, foe, putting("burn", 0.5), burner, false)
	var plain: float = entry_of(foe, "burn").dot_base
	foe.status_effects = []
	mage.status_effects.append({"stat": "element_up", "duration": 3, "ends_at_start": false, "source_name": "test"})
	var told: Dictionary = combat.predict_hit(mage, foe, burner)
	ok((told.also + told.dropped).has("Ionized") and not (told.also + told.dropped).has("Burn"), "the prompt names Ionized", str(told.also + told.dropped))
	combat.spend_element_upgrade(mage, burner)
	ok(mage.get("element_upgraded_cast", false), "the raise is spent on it")
	combat.apply_effect(mage, foe, putting("burn", 0.5), burner, false)
	ok(on(foe) == ["Ionized"], "Ionized in Burn's place", str(on(foe)))
	ok(is_equal_approx(entry_of(foe, "ionized").dot_base, plain * 1.5), "half as hard again", "%s from %s" % [entry_of(foe, "ionized").dot_base, plain])
	combat.spend_element_upgrade(mage, burner)
	foe.status_effects = []
	combat.apply_effect(mage, foe, putting("burn", 0.5), burner, false)
	ok(on(foe) == ["Burn"], "and the next is a Burn again")


func shoving(tiles: int, pull: bool = false) -> SkillDefinition:
	var skill: SkillDefinition = SkillDatabase.skills["shoving_strike"].duplicate(true)
	skill.name = "A shove"
	skill.deals_damage = false
	skill.max_range = 20
	skill.respects_blocking = false
	skill.uses_stat_contest = false
	var effect := EffectDefinition.new()
	effect.type = EffectDefinition.EffectType.PULL if pull else EffectDefinition.EffectType.PUSH
	effect.knockback_distance = tiles
	skill.effects = [effect] as Array[EffectDefinition]
	return skill


func glaciated():
	log_line("======== Glaciated slides ========")
	bench()
	var enfina := who("enfina")
	var foe: Dictionary = foes()[0]
	put(enfina, spot(2, 2))
	put(foe, spot(3, 2))
	var shove := shoving(1)
	var extra: int = combat.push_extra_of(enfina)
	combat.apply_knockback(enfina, foe, shove.effects[0], false, shove)
	ok(foe.position == spot(4 + extra, 2) and foe.hp == 900, "a shove of one moves them one", str(foe.position - origin))
	put(foe, spot(3, 2))
	combat.put_condition(foe, condition("glaciated"), 3, "a thing")
	var seen: Array = combat.foresee_shoves(enfina, shove, [foe])
	combat.apply_knockback(enfina, foe, shove.effects[0], false, shove)
	ok(foe.position == spot(FIELD.x - 1, 2), "Glaciated, it carries them to the wall", str(foe.position - origin))
	ok(foe.hp < 900, "which hurts", "%d" % (900 - foe.hp))
	ok(not seen.is_empty() and seen[0].to == foe.position and seen[0].damage == 900 - foe.hp and seen[0].wall, "just as the aim said it would",
		str([seen[0].to - origin, seen[0].damage]))
	log_line("-- pulled")
	foe.hp = 900
	put(foe, spot(12, 2))
	var pull := shoving(3, true)
	seen = combat.foresee_shoves(enfina, pull, [foe])
	var hers: int = enfina.hp
	combat.apply_knockback(enfina, foe, pull.effects[0], true, pull)
	ok(foe.position == spot(3, 2), "pulled three, they slide all the way to whoever pulled", str(foe.position - origin))
	ok(foe.hp < 900 and enfina.hp == hers, "and it hurts them, not the one who pulled", "%d" % (900 - foe.hp))
	ok(seen[0].to == foe.position and seen[0].damage == 900 - foe.hp, "as the aim said")
	foe.hp = 900
	foe.status_effects = []
	put(foe, spot(12, 2))
	combat.apply_knockback(enfina, foe, pull.effects[0], true, pull)
	ok(foe.position == spot(9, 2) and foe.hp == 900, "not Glaciated, three tiles and no harm")
	log_line("-- into somebody")
	var other: Dictionary = foes()[1]
	put(foe, spot(3, 2))
	put(other, spot(9, 2))
	other.hp = 900
	combat.put_condition(foe, condition("glaciated"), 3, "a thing")
	combat.apply_knockback(enfina, foe, shove.effects[0], false, shove)
	ok(foe.position == spot(8, 2) and foe.hp < 900 and other.hp < 900, "into somebody, both are hurt")


func buffeted():
	log_line("======== Buffeted is driven ========")
	bench()
	var mage := who("prometheus")
	var foe: Dictionary = foes()[0]
	var gust: SkillDefinition = SkillDatabase.skills["gust_blast"].duplicate(true)
	gust.uses_stat_contest = false
	gust.effects = [putting("buffeted", 0.1, 4)] as Array[EffectDefinition]
	put(mage, spot(1, 1))
	put(foe, spot(4, 2))
	# The answer the player gives.
	var asked := []
	var prompt = combat.reaction_prompt
	var stand_in := StandIn.new()
	stand_in.answer = Combat.WAYS.find(Vector2i.RIGHT)
	combat.reaction_prompt = stand_in
	combat._way_given = await combat._choose_way(mage, foe, gust)
	asked = stand_in.asked
	ok(asked.size() == 1 and asked[0].size() == 8 and combat._way_given == Vector2i.RIGHT, "whoever puts it on is asked which of eight ways", str(asked))
	combat.apply_effect(mage, foe, gust.effects[0], gust, false)
	combat.reaction_prompt = prompt
	stand_in.free()
	var entry := entry_of(foe, "buffeted")
	ok(entry.get("way") == Vector2i.RIGHT and int(entry.get("shoves_for", 0)) > 0, "kept on them", str(entry.get("way")))
	ok(combat.buffeted_walk(foe).to == spot(9, 2), "the board knows where they will be driven")
	combat._drive_the_buffeted(foe)
	ok(foe.position == spot(9, 2) and foe.hp == 900, "five tiles that way as their turn starts, with nothing in the way", str(foe.position - origin))
	put(foe, spot(FIELD.x - 3, 2))
	combat._drive_the_buffeted(foe)
	ok(foe.position == spot(FIELD.x - 1, 2) and foe.hp < 900, "stopped by a wall, it hurts", "%d" % (900 - foe.hp))
	var hp: int = foe.hp
	combat.apply_effect(mage, foe, putting("windswept", 0.1, 2), gust, false)
	ok(on(foe) == ["Buffeted"] and entry_of(foe, "buffeted").way == Vector2i.RIGHT, "a Windswept on top leaves the way as it was")
	var other: Dictionary = foes()[1]
	put(foe, spot(5, 2))
	put(other, spot(8, 2))
	other.hp = 900
	mage.alive = false
	combat._drive_the_buffeted(foe)
	mage.alive = true
	ok(foe.position == spot(7, 2) and foe.hp < hp and other.hp < 900, "into somebody, both are hurt, whoever did it gone or not")
	log_line("-- the AI's way")
	put(foe, spot(3, 2))
	put(other, spot(16, 4))
	var enfina := who("enfina")
	put(enfina, spot(3, 4))
	ok(combat._ai_way(enfina, 5, 1) != Vector2i.ZERO, "the AI finds one")
	put(who("cyrus"), spot(6, 4))
	ok(combat._ai_way(enfina, 5, 1) == Vector2i.RIGHT, "into one of the other side's, if it can", str(combat._ai_way(enfina, 5, 1)))
	log_line("-- a turn of theirs begins")
	bench()
	put(foe, spot(4, 2))
	combat.apply_effect(mage, foe, putting("buffeted", 0.1, 4), gust, false)
	entry_of(foe, "buffeted")["way"] = Vector2i.DOWN
	foe.hp = 1
	entry_of(foe, "buffeted")["dot_base"] = 0.0
	entry_of(foe, "buffeted")["shoves_for"] = 500
	entry_of(foe, "buffeted")["way"] = Vector2i.UP
	combat._drive_the_buffeted(foe)
	ok(not foe.alive, "and it can be the end of them")


func slippery_ground():
	log_line("======== frost underfoot ========")
	bench()
	var enfina := who("enfina")
	var foe: Dictionary = foes()[0]
	var shove := shoving(2)
	var extra: int = combat.push_extra_of(enfina)
	put(enfina, spot(1, 2))
	put(foe, spot(2, 2))
	ok(not combat.is_slippery(foe.position), "dry ground is not slippery")
	combat.lying = {"frost": 1.0}
	ok(combat.is_slippery(foe.position) == combat.light.under_the_sky(foe.position), "frost under the sky is")
	combat.lying = {}
	combat.iced[foe.position] = Combat.ICE_FOREVER
	ok(combat.is_slippery(foe.position), "and ice is")
	var seen: Array = combat.foresee_shoves(enfina, shove, [foe])
	combat.apply_knockback(enfina, foe, shove.effects[0], false, shove)
	ok(foe.position == spot(2 + (2 + extra) * 2, 2) and seen[0].to == foe.position, "a shove on it goes twice the tiles", str(foe.position - origin))
	var pull := shoving(2, true)
	combat.iced[foe.position] = Combat.ICE_FOREVER
	var at: Vector2i = foe.position
	combat.apply_knockback(enfina, foe, pull.effects[0], true, pull)
	ok(foe.position.x == maxi(at.x - 4, enfina.position.x + 1), "and so does a pull", str(foe.position - origin))
	combat.iced.clear()


func soaked():
	log_line("======== Soaked ========")
	bench()
	var foe: Dictionary = foes()[0]
	var mage := who("prometheus")
	var spell: SkillDefinition = SkillDatabase.skills["burner"]
	var dry := {}
	for key in ["frozen", "glaciated", "burn"]:
		combat.apply_effect(mage, foe, putting(key, 0.1, 3), spell, false)
		dry[key] = entry_of(foe, key).duration
		foe.status_effects = []
	for key in ["frozen", "glaciated", "burn"]:
		combat.put_condition(foe, Combat.SOAKED, 2, "the rain")
		combat.apply_effect(mage, foe, putting(key, 0.1, 3), spell, false)
		var lasts: int = entry_of(foe, key).duration
		ok(lasts == dry[key] * (1 if key == "burn" else 2), "%s on somebody soaked lasts %s" % [condition(key).display_name, "as long as ever" if key == "burn" else "twice as long"],
			"%d from %d" % [lasts, dry[key]])
		foe.status_effects = []
	var plain: int = combat.resisted_damage(foe, Damage.Type.ICE, 100)
	var wet := damage_soaked(foe)
	ok(absi(roundi(float(plain) * 1.25) - wet) <= 1, "and ice does a quarter more", "%d from %d" % [wet, plain])


func damage_soaked(foe: Dictionary) -> int:
	combat.put_condition(foe, Combat.SOAKED, 2, "the rain")
	var took: int = combat.resisted_damage(foe, Damage.Type.ICE, 100)
	foe.status_effects = []
	return took


func deadly_ground():
	log_line("======== deadly ground ========")
	bench()
	var enfina := who("enfina")
	var foe: Dictionary = foes()[0]
	put(enfina, spot(1, 2))
	put(foe, spot(2, 2))
	ok(tile_map.tile_set.get_custom_data_layer_by_name(Combat.DEADLY_LAYER) >= 0, "the TileSet has a Deadly layer")
	var edge := spot(6, 2)
	var data := tile_map.get_cell_tile_data(0, edge)
	# No tile is painted deadly yet: the floor's own data, deadly for a moment, with everybody else's tile spared by looking at one shove only.
	ok(data != null and not Combat.deadly_on(tile_map, edge), "nothing is painted with it")
	data.set_custom_data(Combat.DEADLY_LAYER, true)
	var shove := shoving(1)
	var seen: Array = combat.foresee_shoves(enfina, shove, [foe])
	ok(seen[0].over_the_edge and seen[0].to == foe.position, "shoved onto it, the aim says they are lost")
	combat.apply_knockback(enfina, foe, shove.effects[0], false, shove)
	ok(not foe.alive and foe.position == spot(2, 2), "and so they are, left at its edge")
	data.set_custom_data(Combat.DEADLY_LAYER, false)


func immune():
	log_line("======== immune to the one, immune to the other ========")
	bench()
	var foe: Dictionary = foes()[0]
	foe["immune_conditions"] = [condition("frozen").resource_path]
	ok(combat.immune_to_condition(foe, condition("glaciated")) and not combat.immune_to_condition(foe, condition("ionized")), "immune to Frozen is immune to Glaciated")
	foe["immune_conditions"] = [condition("glaciated").resource_path]
	ok(not combat.immune_to_condition(foe, condition("frozen")), "and not the other way round")
	foe["immune_conditions"] = []


## Answers the question a Buffeted asks, and keeps what was asked.
class StandIn extends ReactionPrompt:
	var answer := 0
	var asked := []

	func pick(_title: String, _detail: String, labels: Array, _whose: Dictionary = {}) -> int:
		asked.append(labels)
		return answer
