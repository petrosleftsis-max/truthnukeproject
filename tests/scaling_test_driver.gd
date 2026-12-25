extends "res://FieldHarness.gd"
## Every move by the whole of its attribute, whoever makes it (the designer, 2026-12-24; docs/attribute_scaling.md): spells, enemies,
## summons, reactions, what burns, what lies on the ground and the heals that go by a dial. What says otherwise stays as it was: an
## item's own power, the heals on the flat rule, a contest, lightning and the place's own fire.
##
## `wants` works a number out here, from their weapon and their attribute alone, so nothing of Combat's own arithmetic is asked to
## vouch for itself; and what is played is a real blow, a real tick and a real step, against what the prompt and the sheet said first.

const LEVELS := [1, 8, 18, 41, 64]
## Heals that say their own share of the healing attribute (EffectDefinition.heals_flat).
const FLAT_HEALS := ["light_heal", "heal", "restoration", "communion"]

var hits: Array = []


func suite() -> String:
	return "scaling"


func run_sections():
	await open_fight(18)
	combat.reaction_prompt = null
	combat.metric.connect(_note)
	if not lay_the_field():
		ok(false, "a field to stand on")
		return
	every_move()
	what_says_otherwise()
	the_sheet_on_a_map()
	the_places_own_harm()
	await the_six_tethers()
	await a_blow_from_each()
	await a_burn_and_its_ground()
	await a_summons_bite()
	await a_reaction()
	await a_heal_by_the_dial()
	await close_fight()


func _note(event: String, data: Dictionary):
	if event == "damage":
		hits.append({"on": data.target.get("id", -1), "amount": int(data.amount), "lingering": data.get("lingering", false)})


func hits_on(comb: Dictionary) -> Array:
	return hits.filter(func(hit): return hit.on == comb.get("id", -2)).map(func(hit): return hit.amount)


## `dial` times all of what is behind `comb`'s `skill`, on somebody of `defense`: their weapon base and their attribute, nothing asked
## of Combat but which attribute it goes by.
func wants(comb: Dictionary, skill: SkillDefinition, dial: float, defense: int = 0) -> int:
	var stat: int = comb.stats[Stats.stat_key(combat.scaling_stat_of(comb, skill))]
	return maxi(roundi((int(comb.weapon_base) + stat) * dial * 40.0 / (40.0 + defense)), 1)


## Somebody as a fight would make them, at any level.
func made(key: String, level: int, weapon: int = Stats.WEAPON_BASE) -> Dictionary:
	var spawn := SpawnDefinition.new()
	spawn.combatant_key = key
	spawn.level = level
	spawn.weapon_base = weapon
	return combat.create_combatant(CombatantDatabase.combatants[key], key, "", spawn)


## Everybody benched, unhurt, nothing on them, no passives and no wards: what a blow does is then their numbers and no more.
func fresh():
	combat.zones.clear()
	combat.sync_zones()
	for comb in combat.combatants:
		if comb.has("object") or not comb.has("position") or not is_instance_valid(comb.get("sprite")):
			comb.alive = false
			continue
		comb.alive = true
		comb.reaction_used = true
		comb.reactions_suppressed = false
		comb["accuracy"] = 200
		comb["passives"] = []
		comb["resistances"] = {}
		if comb.has("spell_slots"):
			comb.spell_slots = comb.max_spell_slots.duplicate()
	bench()
	hits.clear()


func defense_of(comb: Dictionary) -> int:
	return combat.stat_of(comb, Stats.Type.DEFENSE)


## Every move there is in the hands of whoever has it.
func every_move():
	log_line("======== every move, by the whole attribute ========")
	ok(Stats.STAT_SCALING == 1.0, "the share of an attribute that goes into a move is all of it", str(Stats.STAT_SCALING))
	var wrong := []
	var asked := 0
	for level in LEVELS:
		for key in CombatantDatabase.combatants:
			var definition: CombatantDefinition = CombatantDatabase.combatants[key]
			if definition is BattleObjectDefinition:
				continue
			var comb := made(key, level, 9)
			for move in (SkillDatabase.skills.keys() if key in PARTY else definition.skills):
				var skill: SkillDefinition = SkillDatabase.skills.get(move)
				if skill == null or skill is ItemDefinition:
					continue
				asked += 1
				var stat: int = comb.stats[Stats.stat_key(combat.scaling_stat_of(comb, skill))]
				# A move that says it goes without the weapon (Throw) is the attribute alone, and all of it.
				var behind := stat + (0 if skill.without_weapon else 9)
				if not is_equal_approx(combat.power_behind(comb, skill), behind):
					wrong.append("%s's %s at %d: %.1f, not %d" % [key, move, level, combat.power_behind(comb, skill), behind])
	ok(asked > 1500 and wrong.is_empty(), "a hero's, an enemy's and a summon's, weapon or spell", "%d asked, wrong: %s" % [asked, wrong.slice(0, 5)])
	# What the panel says before anybody's Defense, as numbers to hold it to.
	var prometheus := made("prometheus", 18)
	var said := []
	for move in ["fire_burst", "zephyr_dart", "caucasus_shard", "fire_blast", "wind_shot", "rock_throw", "wildfire"]:
		said.append(combat.base_skill_damage(prometheus, SkillDatabase.skills[move]))
	ok(said == [25, 25, 25, 43, 43, 43, 94], "Prometheus at 18: his cantrips 25, his World spells 43, Wildfire 94", str(said))
	log_line("")


## Items, flat heals and contests.
func what_says_otherwise():
	log_line("======== what says otherwise ========")
	var weak := made("alithia", 1)
	var strong := made("enfina", 64, 100)
	var moved := []
	var items := 0
	for key in ItemDatabase.items:
		var item: ItemDefinition = ItemDatabase.items[key]
		if not item.deals_damage:
			continue
		items += 1
		if combat.power_behind(weak, item) != float(item.item_power) or combat.power_behind(strong, item) != float(item.item_power):
			moved.append(key)
	ok(items > 5 and moved.is_empty(), "an item is worth its own power, whoever throws it", "%d items, moved: %s" % [items, moved])
	ok(combat.base_skill_damage(weak, ItemDatabase.items.wildfire_gate_nade) == 104 and combat.base_skill_damage(strong, ItemDatabase.items.wildfire_gate_nade) == 104,
		"a Wildfire Gate Nade 104 in anybody's hands", str(combat.base_skill_damage(strong, ItemDatabase.items.wildfire_gate_nade)))
	var alithia := made("alithia", 18)
	alithia["passives"] = []
	var flat := []
	for key in FLAT_HEALS:
		var skill: SkillDefinition = SkillDatabase.skills[key]
		var heal: EffectDefinition = combat.heal_effect_of(skill)
		var own := heal.heal_flat + heal.heal_per_stat * float(alithia.stats[Stats.stat_key(combat.scaling_stat_of(alithia, skill))]) + heal.heal_per_weapon * float(alithia.weapon_base)
		if not heal.heals_flat() or combat.heal_amount(alithia, skill, heal) != roundi(own):
			flat.append("%s %d, not %d" % [key, combat.heal_amount(alithia, skill, heal), roundi(own)])
	ok(flat.is_empty(), "a heal on the flat rule says its own share", str(flat))
	fresh()
	var prometheus := who("prometheus")
	var foe := who("barbarian")
	var seen: Dictionary = combat.predict_hit(prometheus, foe, SkillDatabase.skills.burner)
	ok(seen.contested and seen.our_stat == prometheus.stats["intellect"] and seen.their_stat == combat.stat_of(foe, SkillDatabase.skills.burner.contest_stat),
		"a contest weighs the attributes themselves", "%d against %d" % [seen.our_stat, seen.their_stat])
	log_line("")


## The sheet on a map, the glossary and the spells being prepared: the same number as the fight's own panel, at any level.
func the_sheet_on_a_map():
	log_line("======== the sheet on a map and the fight agree ========")
	var was := Campaign.party_level
	var apart := []
	var asked := 0
	for level in LEVELS:
		Campaign.party_level = level
		for member in Campaign.party_members():
			var entry := CharacterSheet.map_entry_of(member)
			var comb := made(member.key, level)
			comb["passives"] = entry.passives
			for key in SkillDatabase.skills:
				var skill: SkillDefinition = SkillDatabase.skills[key]
				if skill == null or skill is ItemDefinition:
					continue
				if skill.deals_damage:
					asked += 1
					if CharacterSheet.damage_on_the_map(entry, skill) != combat.base_skill_damage(comb, skill):
						apart.append("%s's %s at %d: %d and %d" % [member.key, key, level, CharacterSheet.damage_on_the_map(entry, skill), combat.base_skill_damage(comb, skill)])
				for effect in skill.all_effects():
					if effect != null and effect.type == EffectDefinition.EffectType.HEAL and not effect.heals_share_only:
						asked += 1
						if CharacterSheet.heal_on_the_map(entry, skill, effect) != combat.heal_amount(comb, skill, effect):
							apart.append("%s's %s mends at %d: %d and %d" % [member.key, key, level, CharacterSheet.heal_on_the_map(entry, skill, effect), combat.heal_amount(comb, skill, effect)])
	Campaign.party_level = was
	ok(asked > 1000 and apart.is_empty(), "every blow and every heal of all four", "%d asked, apart: %s" % [asked, apart.slice(0, 5)])
	log_line("")


## Lightning and a fire the place has are nobody's move, and hit for what they always did.
func the_places_own_harm():
	log_line("======== lightning, and the place's own fire ========")
	var bolt: HazardDefinition = load("res://data/hazards/lightning.tres")
	var bolts := []
	var fires := []
	for level in [1, 18, 64]:
		var comb := made("cyrus", level)
		bolts.append(combat._hazard_damage(bolt, comb))
		fires.append(combat.place_fire_damage(comb))
	ok(bolts == [16, 32, 79], "lightning at levels 1, 18 and 64 as before", str(bolts))
	ok(fires == [7, 14, 33], "and a burning place", str(fires))
	log_line("")


## The six the designer gave a number of their own, and what they do to a tether.
func the_six_tethers():
	log_line("======== what six of Prometheus's spells take off a tether ========")
	var grove = Combat.Grove
	for asked in [["fire_burst", 6.0], ["zephyr_dart", 6.0], ["caucasus_shard", 6.0], ["fire_blast", 10.0], ["wind_shot", 10.0], ["rock_throw", 10.0]]:
		var skill: SkillDefinition = SkillDatabase.skills[asked[0]]
		ok(skill.tether_damage == asked[1] and grove.impact(skill) == asked[1], "%s: %d" % [skill.name, asked[1]], str(grove.impact(skill)))
	ok(grove.impact(SkillDatabase.skills.greatsword_attack) == 12.0, "a move with no number of its own still takes 12", str(grove.impact(SkillDatabase.skills.greatsword_attack)))
	# They are the Sorcerer's as well, so his wear the party's tethers by as much.
	fresh()
	var prometheus := who("prometheus")
	var sorcerer := who("sorcerer")
	var hound := calls_a_hound(prometheus, spot(4, 2))
	put(prometheus, spot(3, 2))
	put(sorcerer, spot(9, 2))
	if hound.is_empty() or not prometheus.has("tether"):
		ok(false, "Prometheus holds a Kindled Hound on a tether")
		return
	for asked in [["fire_burst", 6.0], ["fire_blast", 10.0]]:
		give_turn(sorcerer)
		var before: float = prometheus.tether.bar
		var seen: Dictionary = combat.predict_hit(sorcerer, prometheus, SkillDatabase.skills[asked[0]])
		await combat.use_skill(asked[0], sorcerer, prometheus.position, false)
		await settle()
		ok(prometheus.has("tether") and is_equal_approx(before - prometheus.tether.bar, asked[1]) and is_equal_approx(seen.get("tether_loss", 0.0), asked[1]),
			"the Sorcerer's %s wears Prometheus's tether by %d, as the prompt said" % [SkillDatabase.skills[asked[0]].name, asked[1]],
			"%.1f to %.1f, promised %.1f" % [before, prometheus.tether.bar if prometheus.has("tether") else 0.0, seen.get("tether_loss", 0.0)])
	combat.snap_tether(prometheus, "the test is over")
	await settle()
	log_line("")


## `caster`'s Kindled Hound, on `tile` and on his tether.
func calls_a_hound(caster: Dictionary, tile: Vector2i) -> Dictionary:
	var skill: SkillDefinition = SkillDatabase.skills.kindled_hound
	var calls: Array = skill.all_effects().filter(func(effect): return effect != null and effect.type == EffectDefinition.EffectType.SUMMON)
	var id: int = combat.tie_tether(caster, "kindled_hound", skill)
	var hound: Dictionary = combat.summon(caster, calls[0], tile, skill)
	if not hound.is_empty():
		hound["tether_of"] = id
		hound["passives"] = []
		hound["accuracy"] = 200
	return hound


## A weapon and a spell, from either side: what lands is what the prompt promised, and what the whole attribute comes to.
func a_blow_from_each():
	log_line("======== real blows ========")
	for asked in [["prometheus", "barbarian", "fire_burst"], ["prometheus", "barbarian", "fire_blast"], ["cyrus", "barbarian", "rapier"],
			["barbarian", "cyrus", "greatsword_attack"], ["sorcerer", "cyrus", "fire_blast"], ["priest", "enfina", "water_spike"], ["ranger", "enfina", "nail_projectile"]]:
		fresh()
		var from := who(asked[0])
		var to := who(asked[1])
		var skill: SkillDefinition = SkillDatabase.skills[asked[2]]
		if from.is_empty() or to.is_empty():
			ok(false, "%s and %s are here" % [asked[0], asked[1]])
			continue
		put(from, spot(5, 2))
		put(to, spot(5 + maxi(skill.min_range, 1), 2))
		var seen: Dictionary = combat.predict_hit(from, to, skill)
		var power: float = Combat.modifier_of(from, skill) * (0.5 if seen.contested and not seen.wins else 1.0)
		var wanted := wants(from, skill, power, defense_of(to))
		give_turn(from)
		await combat.use_skill(asked[2], from, to.position, false)
		await settle()
		ok(hits_on(to).slice(0, 1) == [wanted] and seen.damage == wanted, "%s's %s on %s" % [from.name, skill.name, to.name],
			"%s, promised %d, %d by hand%s" % [hits_on(to), seen.damage, wanted, ", shrugged off" if power != Combat.modifier_of(from, skill) else ""])
	log_line("")


## What burns, and the ground it burns on, whoever lit it.
func a_burn_and_its_ground():
	log_line("======== a burn, and burning ground ========")
	for asked in [["prometheus", "barbarian"], ["sorcerer", "cyrus"]]:
		fresh()
		var from := who(asked[0])
		var to := who(asked[1])
		var skill: SkillDefinition = SkillDatabase.skills.burner
		put(from, spot(3, 2))
		put(to, spot(9, 2))
		# Beaten in the contest, or the burn does not take.
		to.stats["mindfulness"] = 1
		give_turn(from)
		if not from.skill_list.has("burner"):
			from.skill_list = from.skill_list.duplicate()
			from.skill_list.append("burner")
		await combat.use_skill("burner", from, to.position, false)
		await settle()
		ok(combat.burn_turns_of(to) > 0, "%s sets %s burning" % [from.name, to.name])
		hits.clear()
		combat.start_of_turn_effects(to)
		await settle()
		var tick := wants(from, skill, 0.25, defense_of(to))
		ok(hits_on(to) == [tick], "each turn of it", "%s, %d by hand" % [hits_on(to), tick])
		hits.clear()
		combat._zones_on_their_turn(to)
		await settle()
		var ground := wants(from, skill, 0.5, defense_of(to))
		ok(hits_on(to).slice(0, 1) == [ground], "and the ground", "%s, %d by hand" % [hits_on(to), ground])
	log_line("")


## Somebody called up goes by all of their own attribute.
func a_summons_bite():
	log_line("======== a summon's bite ========")
	fresh()
	var prometheus := who("prometheus")
	var foe := who("barbarian")
	var hound := calls_a_hound(prometheus, spot(4, 2))
	if hound.is_empty():
		ok(false, "a Kindled Hound is called")
		return
	put(foe, spot(5, 2))
	var bite: SkillDefinition = SkillDatabase.skills[CombatantDatabase.combatants.kindled_hound.skills[0]]
	var wanted := wants(hound, bite, Combat.modifier_of(hound, bite), defense_of(foe))
	var seen: Dictionary = combat.predict_hit(hound, foe, bite)
	give_turn(hound)
	await combat.use_skill(CombatantDatabase.combatants.kindled_hound.skills[0], hound, foe.position, false)
	await settle()
	ok(hits_on(foe).slice(0, 1) == [wanted] and seen.damage == wanted, "%s's %s" % [hound.name, bite.name], "%s, promised %d, %d by hand" % [hits_on(foe), seen.damage, wanted])
	combat.snap_tether(prometheus, "the test is over")
	await settle()
	log_line("")


## An opportunity attack, either side's.
func a_reaction():
	log_line("======== an opportunity attack ========")
	for asked in [["enfina", "barbarian"], ["barbarian", "cyrus"]]:
		fresh()
		var from := who(asked[0])
		var to := who(asked[1])
		var blow: SkillDefinition = SkillDatabase.skills.greatsword_attack
		from.reaction_used = false
		put(from, spot(4, 2))
		put(to, spot(5, 2))
		give_turn(to)
		put(to, spot(6, 2))
		await combat.check_reactive_skills(to, spot(5, 2), spot(6, 2))
		await settle()
		var wanted := wants(from, blow, Combat.modifier_of(from, blow), defense_of(to))
		ok(hits_on(to).slice(0, 1) == [wanted], "%s's, as %s goes" % [from.name, to.name], "%s, %d by hand" % [hits_on(to), wanted])
	log_line("")


## A heal that is a dial on their power (Purification) goes by all of it.
func a_heal_by_the_dial():
	log_line("======== a heal by the dial ========")
	fresh()
	var alithia := who("alithia")
	var cyrus := who("cyrus")
	var skill: SkillDefinition = SkillDatabase.skills.purification
	put(alithia, spot(4, 2))
	put(cyrus, spot(5, 2))
	cyrus.hp = 100
	var wanted := wants(alithia, skill, skill.ability_modifier)
	var seen: Dictionary = combat.predict_hit(alithia, cyrus, skill)
	combat.do_heal(alithia, cyrus, combat.heal_effect_of(skill), skill, false)
	await settle()
	ok(cyrus.hp == 100 + wanted and seen.heal == wanted, "Purification mends what it says", "%d to %d, promised %d, %d by hand" % [100, cyrus.hp, seen.heal, wanted])
	log_line("")
