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
## What the moves only enemies have were at before the enemies' numbers of 25 December, and what they are at now: the designer's, by the
## table in docs/attribute_scaling.md.
const THEIR_OWN := {"claw": [0.8, 0.63], "chomp": [1.2, 0.95], "feast": [2.4, 1.9], "savage_bite": [1.35, 1.0], "ravenous_bite": [0.4, 0.3],
	"ground_pound": [2.0, 1.6], "rockfall": [1.6, 1.25], "self_destruct": [3.0, 2.3], "nail_projectile": [1.35, 1.05], "venomous_shot": [0.8, 0.62],
	"flammable_limb": [1.0, 0.75]}
## And the ones the party has too: the party's number, which stays, and the enemies'.
const SHARED := {"greatsword_attack": [1.0, 0.77], "follow_up_attack": [1.5, 1.1], "sweep_strike": [1.4, 1.05], "hurl": [1.0, 0.75], "rapier": [1.5, 1.2],
	"sass_club": [1.5, 1.3], "water_spike": [0.7, 0.55], "river_flow": [1.4, 1.05], "fire_burst": [0.7, 0.55], "fire_blast": [1.2, 0.93],
	"rock_throw": [1.2, 0.93], "wind_shot": [1.2, 0.93], "burner": [1.7, 1.3], "gust_blast": [1.2, 0.9], "crystalise": [1.0, 0.75],
	"wind_swoon": [1.0, 0.75], "wildfire": [2.6, 1.95]}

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
	the_enemies_numbers()
	what_theirs_leaves()
	the_mimics_share()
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


## Whoever fights for the other side, at the level and with the weapon each fight has them at: [key, level, weapon].
func met_in_fights() -> Array:
	var found := []
	var folders := ["res://data/encounters"]
	while not folders.is_empty():
		var folder: String = folders.pop_back()
		for sub in DirAccess.get_directories_at(folder):
			folders.append(folder.path_join(sub))
		for file in DirAccess.get_files_at(folder):
			if not file.ends_with(".tres"):
				continue
			var encounter = load(folder.path_join(file))
			for spawn in (encounter.spawns if encounter is EncounterDefinition else []):
				if spawn == null or spawn.side != 1 or not CombatantDatabase.combatants.has(spawn.combatant_key) \
						or CombatantDatabase.combatants[spawn.combatant_key] is BattleObjectDefinition:
					continue
				var place := [spawn.combatant_key, spawn.level, spawn.weapon_base]
				for piece in spawn.equipment:
					var worn := EquipmentDefinition.named(piece)
					if worn != null and worn.slot == EquipmentDefinition.Slot.WEAPON:
						place[2] = worn.weapon_base
				if not found.has(place):
					found.append(place)
	return found


## An enemy, as one stands in a fight.
func enemy(key: String, level: int, weapon: int = Stats.WEAPON_BASE) -> Dictionary:
	var comb := made(key, level, weapon)
	comb["side"] = 1
	return comb


## The enemies' numbers (the designer, 2026-12-25: all 28 of them): each gives back about what the move did when it went by 70% of its
## attribute, in every fight there is; the party's own are what they were.
func the_enemies_numbers():
	log_line("======== the enemies' numbers ========")
	var wrong := []
	for key in THEIR_OWN:
		var skill: SkillDefinition = SkillDatabase.skills[key]
		if not is_equal_approx(skill.ability_modifier, THEIR_OWN[key][1]) or skill.enemy_modifier != 0.0:
			wrong.append("%s at %s" % [key, skill.ability_modifier])
	for key in SHARED:
		var skill: SkillDefinition = SkillDatabase.skills[key]
		if not is_equal_approx(skill.ability_modifier, SHARED[key][0]) or not is_equal_approx(skill.enemy_modifier, SHARED[key][1]):
			wrong.append("%s at %s, theirs %s" % [key, skill.ability_modifier, skill.enemy_modifier])
	ok(wrong.is_empty(), "%d moves of theirs, and %d the party has too, at the numbers agreed" % [THEIR_OWN.size(), SHARED.size()], str(wrong))
	# A Gate Nade is a copy of its spell, that number too, and goes by none of it: it is an item (below).
	var others := []
	for key in SkillDatabase.skills:
		var skill: SkillDefinition = SkillDatabase.skills[key]
		if skill.enemy_modifier != 0.0 and not SHARED.has(key) and not skill is ItemDefinition:
			others.append(key)
	ok(others.is_empty(), "and no other move has an Enemy Modifier", str(others))
	# In the party's hands each is what it was: the number written on it, or its rank's.
	var moved := []
	for level in LEVELS:
		for hero in PARTY:
			var comb := made(hero, level)
			for key in SHARED:
				var skill: SkillDefinition = SkillDatabase.skills[key]
				var plain: float = skill.ability_modifier
				for rank in Combat.ranks_reached(comb, skill):
					plain = rank.ability_modifier if rank.ability_modifier > 0.0 else plain
				if not is_equal_approx(Combat.modifier_of(comb, skill), plain) or Combat.enemy_share_of(comb, skill) != 1.0:
					moved.append("%s's %s at %d: %s" % [hero, key, level, Combat.modifier_of(comb, skill)])
	ok(moved.is_empty(), "nothing the party does has changed", str(moved.slice(0, 5)))
	# In every fight there is: what each blow comes to before Defense, by hand from what it did before.
	var far := []
	var asked := 0
	var worst := 0.0
	for place in met_in_fights():
		var comb := enemy(place[0], place[1], place[2])
		if comb.passives.any(func(passive): return passive != null and passive.copies_at_share > 0.0):
			continue
		var definition: CombatantDefinition = CombatantDatabase.combatants[place[0]]
		var theirs: Array = definition.skills.duplicate()
		theirs.append_array(definition.secondary_skills)
		# A phase of his gives him this one.
		if place[0] == "glutton":
			theirs.append("feast")
		for key in theirs:
			var skill: SkillDefinition = SkillDatabase.skills.get(key)
			# Not a spell whose gate they have not opened, nor a move they are not of the level for.
			if skill == null or skill is ItemDefinition or not skill.deals_damage or not combat.meets_level_for(comb, skill):
				continue
			asked += 1
			var before: float = THEIR_OWN[key][0] if THEIR_OWN.has(key) else skill.ability_modifier
			if not THEIR_OWN.has(key):
				for rank in Combat.ranks_reached(comb, skill):
					before = rank.ability_modifier if rank.ability_modifier > 0.0 else before
			var stat: int = comb.stats[Stats.stat_key(combat.scaling_stat_of(comb, skill))]
			var was: float = (place[2] + 0.7 * stat) * before
			var off: float = (place[2] + stat) * Combat.modifier_of(comb, skill) / was - 1.0
			worst = off if absf(off) > absf(worst) else worst
			# One number has to do for every level a move is met at, and the attribute outweighs the weapon more the higher it is: past 50,
			# where only the throwing trial's two late fights are, an Ogre's Ground Pound is 8 and 9% over (docs/attribute_scaling.md).
			if absf(off) > (0.07 if place[1] < 50 else 0.09):
				far.append("%s's %s at %d with %d: %+.1f%%" % [place[0], key, place[1], place[2], off * 100.0])
	ok(asked > 60 and far.is_empty(), "every blow of theirs in every fight there is within 7% of what it was, or 9% past level 50",
		"%d asked, the furthest %+.1f%%, past it: %s" % [asked, worst * 100.0, far.slice(0, 8)])
	# A rank with an Enemy Modifier of its own, and the share before it: Greatsword Attack is x1 up to level 7 and x1.5 from 8.
	var blow: SkillDefinition = SkillDatabase.skills.greatsword_attack
	ok(is_equal_approx(Combat.modifier_of(enemy("barbarian", 7), blow), 0.77) and is_equal_approx(Combat.modifier_of(enemy("barbarian", 8), blow), 1.15)
		and is_equal_approx(Combat.modifier_of(enemy("barbarian", 64), blow), 1.15), "a Barbarian's Greatsword Attack at 7, 8 and 64",
		"%s, %s, %s" % [Combat.modifier_of(enemy("barbarian", 7), blow), Combat.modifier_of(enemy("barbarian", 8), blow), Combat.modifier_of(enemy("barbarian", 64), blow)])
	# By the side somebody fights on: whoever the party calls up is the party's, and an item is the same item.
	var turned := made("barbarian", 18)
	turned["side"] = 0
	ok(is_equal_approx(Combat.modifier_of(turned, blow), 1.5), "one on the party's side has the party's", str(Combat.modifier_of(turned, blow)))
	var nade: ItemDefinition = ItemDatabase.items.wildfire_gate_nade
	ok(is_equal_approx(Combat.modifier_of(enemy("barbarian", 18), nade), nade.ability_modifier) and Combat.enemy_share_of(enemy("barbarian", 18), nade) == 1.0,
		"and a Gate Nade is as strong in an enemy's hand", str(Combat.modifier_of(enemy("barbarian", 18), nade)))
	log_line("")


## What a move of theirs leaves on somebody or on the ground is lowered by the share its blow is, and what says so says the same.
func what_theirs_leaves():
	log_line("======== what theirs leaves ========")
	var hero := made("prometheus", 18)
	var foe := enemy("sorcerer", 18)
	var apart := []
	var asked := 0
	for key in SHARED:
		var skill: SkillDefinition = SkillDatabase.skills[key]
		var share: float = Combat.modifier_of(foe, skill) / Combat.modifier_of(hero, skill)
		for effect in skill.all_effects():
			if effect == null:
				continue
			if effect.type == EffectDefinition.EffectType.CONDITION and effect.condition != null and effect.condition_dot_strength() > 0.0:
				asked += 1
				if not is_equal_approx(Combat.dot_strength_of(foe, skill, effect), Combat.dot_strength_of(hero, skill, effect) * share):
					apart.append("%s's %s" % [key, effect.condition.display_name])
			if effect.type == EffectDefinition.EffectType.ZONE and effect.zone_turn_damage > 0.0:
				asked += 1
				if not is_equal_approx(Combat.ground_modifier_of(foe, skill, effect), effect.zone_turn_damage * share):
					apart.append("%s's ground" % key)
	ok(asked >= 4 and apart.is_empty(), "burns, winds and burning ground by the share of the blow", "%d asked, apart: %s" % [asked, apart])
	# The two whose condition has a number of its own, lowered on the move itself.
	var arrow: SkillDefinition = SkillDatabase.skills.venomous_shot
	var limb: SkillDefinition = SkillDatabase.skills.flammable_limb
	var dials := []
	for skill in [arrow, limb]:
		for effect in skill.all_effects():
			if effect != null and effect.type == EffectDefinition.EffectType.CONDITION and effect.condition_dot_strength() > 0.0:
				dials.append(Combat.dot_strength_of(enemy("ranger", 18), skill, effect))
	ok(dials.size() == 2 and is_equal_approx(dials[0], 0.31) and is_equal_approx(dials[1], 0.375), "Venomous Shot's Poisoned x0.31 and Flammable Limb's Burn x0.375, once each", str(dials))
	# What a trap of theirs bursts for.
	var snare := EffectDefinition.new()
	snare.type = EffectDefinition.EffectType.TRAP
	snare.trap_burst_modifier = 2.0
	combat.traps.clear()
	var setter := who("sorcerer")
	var burner: SkillDefinition = SkillDatabase.skills.burner
	combat.set_trap(setter, snare, spot(9, 3), burner)
	ok(combat.traps.size() == 1 and is_equal_approx(combat.traps[0].burst, 2.0 * 1.3 / 1.7), "and a trap set with such a move bursts by the same share", str(combat.traps.map(func(trap): return trap.burst)))
	combat.traps.clear()
	log_line("")


## The Mimic has no moves of its own to lower: what it copies has 77% of the party's number, or the move's own Enemy Modifier, never both.
func the_mimics_share():
	log_line("======== the Mimic ========")
	var mimic := enemy("mimic", 14)
	var heal: SkillDefinition = SkillDatabase.skills.light_heal
	var wrong := []
	var asked := 0
	for key in SkillDatabase.skills:
		var skill: SkillDefinition = SkillDatabase.skills[key]
		if skill == null or skill is ItemDefinition or not skill.deals_damage:
			continue
		asked += 1
		var hero := made("enfina" if key != "greatsword_attack" and key != "riposte" else "cyrus", 14)
		var full: float = Combat.modifier_of(hero, skill)
		var wanted: float = full * 0.77 if skill.enemy_modifier == 0.0 else Combat.modifier_of(enemy("sorcerer", 14), skill)
		if skill.modifier_per_burn_turn > 0.0:
			continue
		if not is_equal_approx(Combat.modifier_of(mimic, skill), wanted):
			wrong.append("%s: %s, not %s" % [key, Combat.modifier_of(mimic, skill), wanted])
	ok(asked > 60 and wrong.is_empty(), "every blow it could copy, lowered once", "%d asked, wrong: %s" % [asked, wrong.slice(0, 5)])
	var passive: PassiveDefinition = load("res://data/passives/mimicry.tres")
	ok(is_equal_approx(passive.copies_at_share, 0.77) and passive.describe_effects().has("-23% Output Efficiency on what it copies."), "its Mimicry says so", str(passive.describe_effects()))
	ok(heal.ability_modifier == Combat._party_modifier_of(mimic, heal), "the number a heal of the flat rule does not go by stays the party's")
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
		# An enemy's leaves as much less as it hits: x1.3 where the party's is x1.7 (the designer, 2026-12-25).
		var share: float = 1.3 / 1.7 if from.side == 1 else 1.0
		hits.clear()
		combat.start_of_turn_effects(to)
		await settle()
		var tick := wants(from, skill, 0.25 * share, defense_of(to))
		ok(hits_on(to) == [tick], "each turn of it", "%s, %d by hand" % [hits_on(to), tick])
		hits.clear()
		combat._zones_on_their_turn(to)
		await settle()
		var ground := wants(from, skill, 0.5 * share, defense_of(to))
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
