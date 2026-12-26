extends "res://StealthHarness.gd"
## A probe, not a suite: every move by all of its attribute (the designer, 24 December 2026), measured. What each blow in the game came to
## before and comes to now, levels 1 to 64, and the enemy modifiers that would give the enemies back about what they did. Worked out by the
## game's own functions and written as attribute_scaling_levels.md beside its log, for docs/ (docs/attribute_scaling.md is the report).
## Nothing in the game reads it, and no modifier is changed by it.
##
## It measured the game as it was until 25 December 2026, when the enemies' numbers it works out went in (the designer: "yes"). On
## anything later it would work out a second correction on top of the first, so it stops there. To have it again, run it on a copy of
## commit f3a9d92:
##
##   tests/run.sh scalingreport

## What every move but the heroes' weapon attacks added of its attribute until that day.
const FORMER := 0.7
const HEROES := ["prometheus", "cyrus", "alithia", "enfina"]
## Called up by the party, so theirs, not an enemy's.
const PARTYS_OWN := ["kindled_hound", "illusory_dragon", "phantom_soldier"]
## What a phase gives somebody, over what they always have.
const BY_PHASE := {"glutton": ["feast"]}
## The weapon of each of the designer's ten equipment samples (20 December), by level.
const SAMPLE_WEAPONS := {9: 7, 18: 10, 26: 15, 33: 20, 39: 30, 45: 40, 50: 55, 55: 70, 60: 90, 64: 100}
## Rounded to the inspector's step of 0.05 where that is within this of the exact number, else to 0.01: what the designer did with
## Erysichthon's three.
const NEAR := 0.02

var battle: Combat = null
var out: FileAccess = null
var made := {}
## Who is met where: enemy key -> [[level, weapon base, where], ...], one of each.
var met := {}
## enemy key + " " + move key + " " + kind -> the modifier suggested.
var suggested := {}


func suite() -> String:
	return "scalingreport"


func w(line: String = ""):
	out.store_line(line)


func run_sections():
	if not is_equal_approx(SkillDatabase.skills.claw.ability_modifier, 0.8):
		log_line("The numbers it suggested are in the game since 25 December 2026: docs/attribute_scaling.md has them. Run it on a copy of f3a9d92.")
		return
	Campaign.reset()
	Campaign.begin_arena_stage(load("res://data/encounters/boss_erysichthon.tres"))
	var game = load("res://scenes/game.tscn").instantiate()
	get_tree().root.add_child(game)
	await settle(8)
	battle = game.get_node("VisualCombat")
	battle.weather = {}
	battle.lying = {}
	out = FileAccess.open(HarnessLog.path_for(suite()).get_base_dir().path_join("attribute_scaling_levels.md"), FileAccess.WRITE)
	w("# Every move by all of its attribute: the numbers, levels 1 to 64")
	w()
	w("Written by `tests/probes/scalingreport_test_driver.gd` from the game's own functions; `docs/attribute_scaling.md` is the report that reads " +
		"them. \"Before\" is 70% of the attribute, and 100% for the four heroes' moves that take no gate (Batch A). \"Now\" is 100% for every move. " +
		"\"Adjusted\" is now with the suggested enemy modifiers of section 2, which are not in the game.")
	w()
	for part in [where_everybody_is_met, how_much_more, enemy_modifiers, to_down_the_party, one_blow, the_partys_magic, the_partys_spells, what_lingers_and_mends]:
		var began := Time.get_ticks_msec()
		part.call()
		log_line("  (%s, %d ms)" % [part.get_method(), Time.get_ticks_msec() - began])
	out.close()
	game.queue_free()
	await settle(3)


# --- the arithmetic ---

## Somebody of `level` with `weapon` in hand and their own Defense, or `defense`.
func body(key: String, level: int, weapon: int = Stats.WEAPON_BASE, defense: int = 0) -> Dictionary:
	var name_of := "%s %d %d %d" % [key, level, weapon, defense]
	if not made.has(name_of):
		var spawn := SpawnDefinition.new()
		spawn.combatant_key = key
		spawn.level = level
		spawn.weapon_base = weapon
		spawn.defense = defense
		var comb: Dictionary = battle.create_combatant(CombatantDatabase.combatants[key], key, "", spawn)
		comb["side"] = 0 if key in HEROES or key in PARTYS_OWN else 1
		comb["id"] = 90000 + made.size()
		comb["position"] = Vector2i(500 + made.size(), 500)
		made[name_of] = comb
	return made[name_of]


func former_share(comb: Dictionary, skill: SkillDefinition) -> float:
	return 1.0 if comb.combatant_key in HEROES and skill.spell_slot_level == 0 else FORMER


func stat_behind(comb: Dictionary, skill: SkillDefinition) -> int:
	return battle.stat_of(comb, battle.scaling_stat_of(comb, skill))


func base_at(comb: Dictionary, skill: SkillDefinition, share: float) -> float:
	return float(skill.item_power) if skill is ItemDefinition else comb.weapon_base + share * stat_behind(comb, skill)


## How much of what it does now a move did before.
func kept(comb: Dictionary, skill: SkillDefinition) -> float:
	return base_at(comb, skill, former_share(comb, skill)) / base_at(comb, skill, 1.0)


## What a clean hit takes off `target`: through their Defense and what they resist.
func blow(attacker: Dictionary, target: Dictionary, skill: SkillDefinition, share: float, modifier: float = -1.0) -> int:
	var dial := modifier if modifier >= 0.0 else Combat.modifier_of(attacker, skill)
	var raw := Stats.final_damage(base_at(attacker, skill, share), dial * battle.damage_dealt_multiplier(attacker, target, skill, -1),
		battle.defense_against(target, skill))
	return battle.resisted_damage(target, battle.effective_damage_type(attacker, skill.damage_type), raw)


func hits(hp: int, damage: int) -> int:
	return ceili(float(hp) / maxi(damage, 1))


func f(value: float, places: int = 2) -> String:
	return String.num(value, places).pad_decimals(places)


func percent(value: float) -> String:
	return "%+d%%" % roundi(value * 100.0)


func signed(value: float) -> String:
	return ("%+.1f%%" % (value * 100.0)).replace("+0.0%", "0%").replace("-0.0%", "0%")


# --- who is met where ---

func note(key: String, level: int, weapon: int, where: String):
	if not CombatantDatabase.combatants.has(key) or CombatantDatabase.combatants[key] is BattleObjectDefinition or key in HEROES:
		return
	if not met.has(key):
		met[key] = []
	for other in met[key]:
		if other[0] == level and other[1] == weapon:
			return
	met[key].append([level, weapon, where])


func files_under(folder: String, ending: String) -> Array:
	var found := []
	for file in DirAccess.get_files_at(folder):
		if file.trim_suffix(".remap").ends_with(ending):
			found.append(folder.path_join(file.trim_suffix(".remap")))
	for sub in DirAccess.get_directories_at(folder):
		found.append_array(files_under(folder.path_join(sub), ending))
	return found


func where_everybody_is_met():
	for path in files_under("res://data/encounters", ".tres"):
		var encounter: EncounterDefinition = load(path)
		for spawn in encounter.spawns:
			if spawn == null or spawn.side != 1:
				continue
			var weapon: int = spawn.weapon_base
			for piece_key in spawn.equipment:
				var piece := EquipmentDefinition.named(piece_key)
				if piece != null and piece.slot == EquipmentDefinition.Slot.WEAPON:
					weapon = piece.weapon_base
			note(spawn.combatant_key, spawn.level, weapon, encounter.display_name)
			var definition: CombatantDefinition = CombatantDatabase.combatants.get(spawn.combatant_key)
			if definition == null:
				continue
			# Whoever they bring: called out of things (their caller's level, a weapon base of its own), or called up (level, base 6).
			if definition.calls_creature != "":
				note(definition.calls_creature, spawn.level, definition.calls_weapon_base if definition.calls_weapon_base > 0 else Stats.WEAPON_BASE,
					encounter.display_name)
			if definition.summon_at_start != "":
				note(definition.summon_at_start, spawn.level, Stats.WEAPON_BASE, encounter.display_name)
	for folder in ["res://maps", "res://demos"]:
		for path in files_under(folder, ".tscn"):
			guards_in(path)
	for key in met:
		met[key].sort_custom(func(a, b): return a[0] < b[0] or (a[0] == b[0] and a[1] < b[1]))
	ok(met.size() >= 18, "who is met, and where", str(met.size()))


## The guards of a map, read as text: loading every map for them took most of a minute.
func guards_in(path: String):
	var text := FileAccess.get_file_as_string(path)
	var at := text.find("/Guard.gd\"")
	if at < 0:
		return
	var id := text.substr(at).get_slice("id=\"", 1).get_slice("\"", 0)
	for block in text.split("\n[node ").slice(1):
		if not block.contains("script = ExtResource(\"%s\")" % id):
			continue
		var key := "barbarian"
		var level := 1
		for line in block.split("\n"):
			if line.begins_with("combatant_key = "):
				key = line.get_slice("\"", 1)
			elif line.begins_with("level = "):
				level = int(line.trim_prefix("level = "))
		note(key, level, Stats.WEAPON_BASE, path.get_file().get_basename())


func places_of(key: String) -> String:
	var by_weapon := {}
	for place in met.get(key, []):
		if not by_weapon.has(place[1]):
			by_weapon[place[1]] = []
		by_weapon[place[1]].append(str(place[0]))
	var weapons := by_weapon.keys()
	weapons.sort()
	return "; ".join(weapons.map(func(weapon): return "%s with %d" % [", ".join(by_weapon[weapon]), weapon]))


# --- 1 ---

func how_much_more():
	w("## 1. How much more a move does now")
	w()
	w("What was 70% and is 100%, by level and weapon base. A move on somebody's main attribute; one on an attribute they are not built round " +
		"(always 10) is in the last column.")
	w()
	w("|Level|Main attribute|Weapon 6|Weapon 12|Weapon 30|Weapon 100|On an attribute of 10, weapon 6|")
	w("|---|---|---|---|---|---|---|")
	for level in [1, 8, 14, 18, 21, 28, 34, 41, 47, 54, 61, 64]:
		var stat := Stats.main_stat_at(level)
		var row := [str(level), str(stat)]
		for weapon in [6, 12, 30, 100]:
			row.append(percent((weapon + stat) / (weapon + FORMER * stat) - 1.0))
		row.append(percent(16.0 / 13.0 - 1.0))
		w("|" + "|".join(row) + "|")
	w()


# --- 3, worked out first because 2 and 4 use it ---

## Every damaging dial of `skill` in `comb`'s hands: ["blow" / "burn" / "ground", what it is called, its value].
func dials_of(comb: Dictionary, skill: SkillDefinition) -> Array:
	var found := []
	if skill.deals_damage:
		found.append(["blow", skill.name, Combat.modifier_of(comb, skill)])
	for effect in skill.all_effects():
		if effect == null:
			continue
		match effect.type:
			EffectDefinition.EffectType.CONDITION:
				var strength := Combat.dot_strength_of(comb, skill, effect)
				if effect.condition != null and strength > 0.0:
					found.append(["burn " + effect.condition.display_name, "%s, %s each turn" % [skill.name, effect.condition.display_name], strength])
			EffectDefinition.EffectType.DAMAGE_OVER_TIME:
				if effect.damage_modifier > 0.0:
					found.append(["burn " + effect.display_name, "%s, %s each turn" % [skill.name, effect.display_name], effect.damage_modifier])
			EffectDefinition.EffectType.ZONE:
				if effect.zone_turn_damage > 0.0:
					found.append(["ground", "%s, its ground" % skill.name, effect.zone_turn_damage])
	return found


func moves_of(key: String) -> Array:
	var definition: CombatantDefinition = CombatantDatabase.combatants[key]
	var keys: Array = definition.skills.duplicate()
	keys.append_array(definition.secondary_skills)
	keys.append_array(BY_PHASE.get(key, []))
	return keys


## Which of the party (or what they call up) has `key` too, and so the move's own numbers.
func party_users(key: String) -> Array:
	var users := []
	for hero in HEROES:
		var definition: CombatantDefinition = CombatantDatabase.combatants[hero]
		var theirs: Array = definition.skills.duplicate()
		theirs.append_array(definition.secondary_skills)
		theirs.append_array(definition.starting_spells)
		for path in definition.subclasses:
			var subclass = load("res://data/subclasses/%s.tres" % path) if ResourceLoader.exists("res://data/subclasses/%s.tres" % path) else null
			if subclass != null:
				theirs.append_array(subclass.get("skills") if subclass.get("skills") != null else [])
		if theirs.has(key):
			users.append(definition.name)
	return users


func clean(exact: float) -> float:
	var coarse := snappedf(exact, 0.05)
	if absf(coarse / exact - 1.0) <= NEAR:
		return coarse
	# A hundredth is a tenth of a number as small as a Windswept's tick.
	return snappedf(exact, 0.01 if exact >= 0.15 else 0.005)


func enemy_modifiers():
	w("## 2. The enemy modifiers that would give back what was there")
	w()
	w("Exact is what the number would have to be at each level and weapon base they are really met with (their attribute, their weapon). One number " +
		"has to do for all of those, so the suggestion is the middle of them, rounded to 0.05 where that is within 2% and to 0.01 otherwise (0.005 under 0.15), as you did " +
		"with Erysichthon's three. \"Off by, where met\" is how far their damage would then be from what it was in the fights there are now, and the last " +
		"column over every level from 1 to 64 with weapon base 6. A move marked with a name is that hero's too: its number may only change for the enemy.")
	w()
	w("|Enemy|Move|Now|Exact, where met|Suggested|Off by, where met|Off by, levels 1–64|Also the party's|")
	w("|---|---|---|---|---|---|---|---|")
	var keys := met.keys()
	keys.sort()
	if keys.has("glutton"):
		keys.erase("glutton")
		keys.push_front("glutton")
	var rows := 0
	var worst := 0.0
	var listed := []
	for key in keys:
		if key in PARTYS_OWN:
			continue
		var first := true
		for move in moves_of(key):
			var skill: SkillDefinition = SkillDatabase.skills.get(move)
			if skill == null or skill is ItemDefinition:
				continue
			# By what the dial is at each place, since a rank changes it (Greatsword Attack from level 8).
			var by_dial := {}
			for place in met[key]:
				var comb := body(key, place[0], place[1])
				if not battle.meets_level_for(comb, skill) and not BY_PHASE.get(key, []).has(move):
					continue
				for dial in dials_of(comb, skill):
					var id: String = dial[0] + " " + str(dial[2])
					if not by_dial.has(id):
						by_dial[id] = {"kind": dial[0], "named": dial[1], "value": dial[2], "shares": []}
					by_dial[id].shares.append(kept(comb, skill))
			for id in by_dial:
				var dial: Dictionary = by_dial[id]
				var low: float = dial.shares.min()
				var high: float = dial.shares.max()
				var pick := clean(dial.value * (low + high) / 2.0)
				suggested["%s %s %s %s" % [key, move, dial.kind, dial.value]] = pick
				listed.append("%s|%s|%s|%s|%s" % [key, move, dial.kind, dial.value, pick])
				var ratio: float = pick / dial.value
				var off := [ratio / high - 1.0, ratio / low - 1.0]
				var everywhere := []
				for level in range(1, Stats.MAX_LEVEL + 1):
					var at := body(key, level)
					if Combat.modifier_of(at, skill) == dial.value or dial.kind != "blow":
						everywhere.append(ratio / kept(at, skill) - 1.0)
				worst = maxf(worst, maxf(absf(off[0]), absf(off[1])))
				rows += 1
				w("|%s|%s|×%s|%s|**×%s**|%s|%s|%s|" % [
					"**%s**<br>%s" % [CombatantDatabase.combatants[key].name, places_of(key)] if first else "", dial.named, f(dial.value),
					"×%s" % f(dial.value * low, 4) if is_equal_approx(low, high) else "×%s to ×%s" % [f(dial.value * low, 3), f(dial.value * high, 3)],
					f(pick, 2 if is_equal_approx(pick, snappedf(pick, 0.01)) else 3), signed(off[0]) if is_equal_approx(low, high) else "%s to %s" % [signed(off[0]), signed(off[1])],
					"" if everywhere.is_empty() else "%s to %s" % [signed(everywhere.min()), signed(everywhere.max())], ", ".join(party_users(move))])
				first = false
	ok(rows > 30, "every damaging number of theirs has a row", str(rows))
	var his := [suggested.get("glutton claw blow 0.8", 0.0), suggested.get("glutton chomp blow 1.2", 0.0), suggested.get("glutton feast blow 2.4", 0.0)]
	ok(is_equal_approx(his[0], 0.63) and is_equal_approx(his[1], 0.95) and is_equal_approx(his[2], 1.9), "Erysichthon's are the designer's own three", str(his))
	w()
	# The same as plain lines, for whatever puts them in one day: enemy|move|which number|now|suggested.
	var plain := FileAccess.open(HarnessLog.path_for(suite()).get_base_dir().path_join("attribute_scaling_suggested.txt"), FileAccess.WRITE)
	plain.store_string("\n".join(listed) + "\n")
	plain.close()
	one_number_a_move(keys)
	w("Throwing a rider off (the big ones, `SHAKE_OFF_POWER` ×0.50 of their Physical) is the same sum: ×%s keeps it as it was at level 10 to 20." % f(0.5 * kept(body("behemoth", 10, 12), SkillDatabase.skills.ground_pound), 2))
	log_line("worst error where met: %s" % signed(worst))
	w()


## The moves more than one of them has, or one of the party has too: what one number for every enemy would be.
func one_number_a_move(keys: Array):
	w("### One number for each move, whoever of them has it")
	w()
	w("The other way to do it: an enemy's version of the move itself, the same for all of them. Exact over every place any of them is met.")
	w()
	w("|Move|Whose|Now|Exact, where met|One number|Off by, where met|")
	w("|---|---|---|---|---|---|")
	var by_move := {}
	for key in keys:
		if key in PARTYS_OWN:
			continue
		for move in moves_of(key):
			var skill: SkillDefinition = SkillDatabase.skills.get(move)
			if skill == null or skill is ItemDefinition:
				continue
			for place in met[key]:
				var comb := body(key, place[0], place[1])
				if not battle.meets_level_for(comb, skill) and not BY_PHASE.get(key, []).has(move):
					continue
				for dial in dials_of(comb, skill):
					var id: String = "%s %s %s" % [move, dial[0], dial[2]]
					if not by_move.has(id):
						by_move[id] = {"named": dial[1], "value": dial[2], "shares": [], "who": {}}
					by_move[id].shares.append(kept(comb, skill))
					by_move[id].who[CombatantDatabase.combatants[key].name] = true
	var ids := by_move.keys()
	ids.sort()
	for id in ids:
		var row: Dictionary = by_move[id]
		if row.who.size() < 2 and party_users(id.get_slice(" ", 0)).is_empty():
			continue
		var low: float = row.shares.min()
		var high: float = row.shares.max()
		var pick := clean(row.value * (low + high) / 2.0)
		w("|%s|%s|×%s|×%s to ×%s|**×%s**|%s to %s|" % [row.named, ", ".join(row.who.keys()), f(row.value), f(row.value * low, 3), f(row.value * high, 3), f(pick, 2 if is_equal_approx(pick, snappedf(pick, 0.01)) else 3),
			signed(pick / row.value / high - 1.0), signed(pick / row.value / low - 1.0)])
	w()


func modifier_adjusted(key: String, move: String, comb: Dictionary, skill: SkillDefinition) -> float:
	var value := Combat.modifier_of(comb, skill)
	var pick: float = suggested.get("%s %s blow %s" % [key, move, value], -1.0)
	if pick > 0.0:
		return pick
	return value * kept(comb, skill)


# --- 3 ---

func to_down_the_party():
	w("## 3. How many blows down one of the party, levels 1 to 64")
	w()
	w("Clean hits from full health, each hero at their own Defense and the enemy's weapon base 6: before → now → adjusted, one number where all three " +
		"are the same. Greatsword Attack is the hardest ordinary blow (six enemies have it; ×1, ×1.5 from level 8). Wildfire is the Sorcerer's, from level 14.")
	w()
	w("|Level|Greatsword: Prometheus|Cyrus|Alithia|Enfina|Wildfire: Prometheus|Cyrus|Alithia|Enfina|")
	w("|---|---|---|---|---|---|---|---|---|")
	var changed := {}
	for level in range(1, Stats.MAX_LEVEL + 1):
		var row := [str(level)]
		for asked in [["barbarian", "greatsword_attack"], ["sorcerer", "wildfire"]]:
			var skill: SkillDefinition = SkillDatabase.skills[asked[1]]
			var foe := body(asked[0], level)
			for hero in HEROES:
				if not battle.meets_level_for(foe, skill):
					row.append("")
					continue
				var target := body(hero, level)
				var counts := [hits(target.max_hp, blow(foe, target, skill, FORMER)), hits(target.max_hp, blow(foe, target, skill, 1.0)),
					hits(target.max_hp, blow(foe, target, skill, 1.0, modifier_adjusted(asked[0], asked[1], foe, skill)))]
				ok_quiet(blow(foe, target, skill, 1.0) == battle.resisted_damage(target, battle.effective_damage_type(foe, skill.damage_type), battle.skill_damage(foe, target, skill)))
				row.append(str(counts[0]) if counts[0] == counts[1] and counts[1] == counts[2] else "→".join(counts.map(func(n): return str(n))))
				var id: String = "%s %s" % [asked[1], hero]
				if not changed.has(id):
					changed[id] = [0, 0, 0]
				changed[id][2] += 1
				changed[id][0] += int(counts[1] < counts[0])
				changed[id][1] += int(counts[2] != counts[0])
		w("|" + "|".join(row) + "|")
	w()
	for id in changed:
		log_line("  %s: fewer blows at %d of %d levels, adjusted differs at %d" % [id, changed[id][0], changed[id][2], changed[id][1]])
	ok(_quiet_wrong == 0, "every number is what Combat.skill_damage says", str(_quiet_wrong))


var _quiet_wrong := 0


func ok_quiet(right: bool):
	if not right:
		_quiet_wrong += 1


# --- 4 ---

func spans(levels: Array) -> String:
	if levels.is_empty():
		return "never"
	var parts := []
	var from: int = levels[0]
	var last: int = levels[0]
	for level in levels.slice(1) + [999]:
		if level != last + 1:
			parts.append(str(from) if from == last else "%d–%d" % [from, last])
			from = level
		last = level
	return ", ".join(parts)


func one_blow():
	w("## 4. A single blow from full health")
	w()
	w("The levels at which one clean hit downs somebody who is at full health, the enemy at the same level with weapon base 6. Only what changes, or could.")
	w()
	w("|Enemy|Move|Who|Before|Now|Adjusted|")
	w("|---|---|---|---|---|---|")
	var keys := met.keys()
	keys.sort()
	for key in keys:
		if key in PARTYS_OWN:
			continue
		for move in moves_of(key):
			var skill: SkillDefinition = SkillDatabase.skills.get(move)
			if skill == null or skill is ItemDefinition or not skill.deals_damage:
				continue
			for hero in HEROES:
				var found := [[], [], []]
				for level in range(1, Stats.MAX_LEVEL + 1):
					var foe := body(key, level)
					if not battle.meets_level_for(foe, skill) and not BY_PHASE.get(key, []).has(move):
						continue
					var target := body(hero, level)
					var each := [blow(foe, target, skill, FORMER), blow(foe, target, skill, 1.0),
						blow(foe, target, skill, 1.0, modifier_adjusted(key, move, foe, skill))]
					for i in 3:
						if each[i] >= target.max_hp:
							found[i].append(level)
				if found[1] != [] or found[0] != [] or found[2] != []:
					w("|%s|%s|%s|%s|%s|%s|" % [CombatantDatabase.combatants[key].name, skill.name, CombatantDatabase.combatants[hero].name,
						spans(found[0]), spans(found[1]), spans(found[2])])
	w()
	w("### In the fights there are")
	w()
	w("The same, with the levels, weapons and Defense of the fights as they are written. The share of their health one clean hit takes, for whoever " +
		"loses most by it.")
	w()
	w("|Fight|Enemy|Move|Who|Before|Now|Adjusted|")
	w("|---|---|---|---|---|---|---|")
	for path in files_under("res://data/encounters", ".tres"):
		var encounter: EncounterDefinition = load(path)
		var rows := {}
		for spawn in encounter.spawns:
			if spawn == null or spawn.side != 1 or not CombatantDatabase.combatants.has(spawn.combatant_key) \
				or CombatantDatabase.combatants[spawn.combatant_key] is BattleObjectDefinition:
				continue
			for move in moves_of(spawn.combatant_key):
				var skill: SkillDefinition = SkillDatabase.skills.get(move)
				if skill == null or skill is ItemDefinition or not skill.deals_damage:
					continue
				var foe := body(spawn.combatant_key, spawn.level, spawn.weapon_base)
				if not battle.meets_level_for(foe, skill) and not BY_PHASE.get(spawn.combatant_key, []).has(move):
					continue
				for ally in encounter.spawns:
					if ally == null or ally.side != 0 or not ally.combatant_key in HEROES:
						continue
					var target := body(ally.combatant_key, ally.level, ally.weapon_base, worn_defense(ally))
					var most: float = target.max_hp
					var each := [blow(foe, target, skill, FORMER) / most, blow(foe, target, skill, 1.0) / most,
						blow(foe, target, skill, 1.0, modifier_adjusted(spawn.combatant_key, move, foe, skill)) / most]
					if not rows.has("hardest") or each[1] > rows.hardest[4]:
						rows["hardest"] = [CombatantDatabase.combatants[spawn.combatant_key].name, skill.name, target.name, each[0], each[1], each[2]]
		if rows.has("hardest"):
			var row: Array = rows.hardest
			w("|%s|%s|%s|%s|%d%%|%d%%|%d%%|" % [encounter.display_name, row[0], row[1], row[2], roundi(row[3] * 100), roundi(row[4] * 100), roundi(row[5] * 100)])
	w()
	w("### Erysichthon, as he is met (level 18, weapon base 12)")
	w()
	w("|Move|Who|Before|Now|Adjusted|Blows to down, before → now → adjusted|")
	w("|---|---|---|---|---|---|")
	var erysichthon := body("glutton", 18, 12, 20)
	for move in ["claw", "chomp", "feast"]:
		var skill: SkillDefinition = SkillDatabase.skills[move]
		for hero in HEROES:
			var target := body(hero, 18, 12)
			var each := [blow(erysichthon, target, skill, FORMER), blow(erysichthon, target, skill, 1.0),
				blow(erysichthon, target, skill, 1.0, modifier_adjusted("glutton", move, erysichthon, skill))]
			w("|%s|%s (%d health)|%d|%d|%d|%s|" % [skill.name, target.name, target.max_hp, each[0], each[1], each[2],
				" → ".join(each.map(func(n): return str(hits(target.max_hp, n))))])
	w()


func worn_defense(spawn: SpawnDefinition) -> int:
	for key in spawn.equipment:
		var piece := EquipmentDefinition.named(key)
		if piece != null and piece.slot == EquipmentDefinition.Slot.ARMOUR:
			return piece.defense_at(spawn.level)
	return spawn.defense


# --- 5 ---

## Before Defense, as the action panel says it.
func figure(comb: Dictionary, skill: SkillDefinition, share: float) -> int:
	return roundi(base_at(comb, skill, share) * Combat.modifier_of(comb, skill))


func the_partys_magic():
	w("## 5. Prometheus: his cantrips, his World spells, Wildfire and its Gate Nade")
	w()
	w("What the action panel says, before anybody's Defense, with weapon base 6. The cantrips are Fire Burst, Zephyr Dart and Caucasus Shard (×0.7, no " +
		"gate, so at 100% since Batch A). The World spells are Fire Blast, Wind Shot and Rock Throw (×1.2). The Nade is Item Power 40 whoever throws it.")
	w()
	w("|Level|Intellect|Cantrip|World spell, before → now|World ÷ cantrip, before → now|Wildfire, before → now|Wildfire Gate Nade|")
	w("|---|---|---|---|---|---|---|")
	var book := SkillDatabase.skills
	var nade: ItemDefinition = ItemDatabase.items.wildfire_gate_nade
	var passes := {}
	for level in range(1, Stats.MAX_LEVEL + 1):
		var p := body("prometheus", level)
		var cantrip := figure(p, book.fire_burst, 1.0)
		for same in ["zephyr_dart", "caucasus_shard"]:
			ok_quiet(figure(p, book[same], 1.0) == cantrip)
		ok_quiet(cantrip == battle.base_skill_damage(p, book.fire_burst) and figure(p, book.wildfire, 1.0) == battle.base_skill_damage(p, book.wildfire))
		var world := [figure(p, book.fire_blast, FORMER), figure(p, book.fire_blast, 1.0)]
		var fire := [figure(p, book.wildfire, FORMER), figure(p, book.wildfire, 1.0)]
		var sealed := figure(p, nade, 1.0)
		var open: bool = battle.meets_level_for(p, book.wildfire)
		w("|%d|%d|%d|%d → %d|%s → %s|%s|%d|" % [level, stat_behind(p, book.fire_blast), cantrip, world[0], world[1], f(float(world[0]) / cantrip),
			f(float(world[1]) / cantrip), "%d → %d" % fire if open else "", sealed])
	w()
	w("The level from which Prometheus's own Wildfire hits harder than the Nade:")
	w()
	w("|Weapon base|Before|Now|")
	w("|---|---|---|")
	for asked in [["6", func(_level): return 6], ["12", func(_level): return 12], ["your ten samples", weapon_sampled]]:
		var first := [0, 0]
		for level in range(1, Stats.MAX_LEVEL + 1):
			var p := body("prometheus", level, asked[1].call(level))
			if not battle.meets_level_for(p, book.wildfire):
				continue
			for i in 2:
				if first[i] == 0 and figure(p, book.wildfire, [FORMER, 1.0][i]) > figure(p, nade, 1.0):
					first[i] = level
		w("|%s|%s|%s|" % [asked[0], str(first[0]) if first[0] > 0 else "never", str(first[1]) if first[1] > 0 else "never"])
	w()
	w("### With the weapons of your ten samples")
	w()
	w("|Level|Weapon|Cantrip|World spell, before → now|World ÷ cantrip, before → now|Wildfire, before → now|Wildfire Gate Nade|")
	w("|---|---|---|---|---|---|---|")
	for level in SAMPLE_WEAPONS:
		var p := body("prometheus", level, SAMPLE_WEAPONS[level])
		var cantrip := figure(p, book.fire_burst, 1.0)
		var world := [figure(p, book.fire_blast, FORMER), figure(p, book.fire_blast, 1.0)]
		w("|%d|%d|%d|%d → %d|%s → %s|%s|%d|" % [level, SAMPLE_WEAPONS[level], cantrip, world[0], world[1], f(float(world[0]) / cantrip),
			f(float(world[1]) / cantrip), "%d → %d" % [figure(p, book.wildfire, FORMER), figure(p, book.wildfire, 1.0)] if battle.meets_level_for(p, book.wildfire) else "",
			figure(p, nade, 1.0)])
	w()
	w("### Against enemies of his level, in clean hits from full health")
	w()
	w("Weapon base 6. Frail is a Sorcerer, average a Ranger, tough a Barbarian. Before → now.")
	w()
	w("|Level|Cantrip: frail|average|tough|World spell: frail|average|tough|Wildfire: frail|average|tough|")
	w("|---|---|---|---|---|---|---|---|---|---|")
	for level in [1, 8, 14, 18, 21, 28, 34, 41, 47, 54, 61, 64]:
		var p := body("prometheus", level)
		var row := [str(level)]
		for move in ["fire_burst", "fire_blast", "wildfire"]:
			for foe_key in ["sorcerer", "ranger", "barbarian"]:
				if not battle.meets_level_for(p, book[move]):
					row.append("")
					continue
				var foe := body(foe_key, level)
				var counts := [hits(foe.max_hp, blow(p, foe, book[move], former_share(p, book[move]))), hits(foe.max_hp, blow(p, foe, book[move], 1.0))]
				row.append(str(counts[0]) if counts[0] == counts[1] else "%d → %d" % counts)
		w("|" + "|".join(row) + "|")
	w()


func weapon_sampled(level: int) -> int:
	var held := Stats.WEAPON_BASE
	for from in SAMPLE_WEAPONS:
		if from <= level:
			held = SAMPLE_WEAPONS[from]
	return held


# --- 6 ---

## Everybody of the party who can come to cast `key`, as [key, level its gate opens to them].
func casters_of(skill_key: String) -> Array:
	var skill: SkillDefinition = SkillDatabase.skills[skill_key]
	var found := []
	for hero in HEROES:
		var definition: CombatantDefinition = CombatantDatabase.combatants[hero]
		var theirs: Array = definition.skills.duplicate()
		theirs.append_array(definition.secondary_skills)
		var learns: bool = definition.learns_spells and learnable().has(skill_key)
		var by_path := ""
		for path in definition.subclasses:
			var file := "res://data/subclasses/%s.tres" % path
			if ResourceLoader.exists(file):
				var subclass = load(file)
				if subclass.get("skills") != null and subclass.skills.has(skill_key):
					by_path = path
		if not theirs.has(skill_key) and not learns and by_path == "":
			continue
		for level in range(1, Stats.MAX_LEVEL + 1):
			if battle.meets_level_for(body(hero, level), skill):
				found.append([hero, maxi(level, Stats.SUBCLASS_LEVEL) if by_path != "" and not theirs.has(skill_key) else level])
				break
	return found


var _learnable := {}

func learnable() -> Dictionary:
	if _learnable.is_empty():
		for key in ItemDatabase.items:
			var item = ItemDatabase.items[key]
			for named in ["teaches", "spell", "teaches_spell"]:
				var taught = item.get(named)
				if taught is String and taught != "":
					_learnable[taught] = true
				elif taught is SkillDefinition:
					_learnable[Combat.skill_key_of(taught)] = true
		_learnable["?"] = true
	return _learnable


func the_partys_spells():
	w("## 6. The party's other spells that hurt")
	w()
	w("Before Defense, weapon base 6, at the level the caster first has it and at 64: before → now. Weapon attacks and the moves that take no gate are not " +
		"here: they were at 100% already.")
	w()
	w("|Gate|Spell|Caster|×|From level|There|At 64|")
	w("|---|---|---|---|---|---|---|")
	var keys := SkillDatabase.skills.keys()
	keys = keys.filter(func(key): return SkillDatabase.skills[key] != null and not SkillDatabase.skills[key] is ItemDefinition \
		and SkillDatabase.skills[key].spell_slot_level > 0 and SkillDatabase.skills[key].deals_damage)
	keys.sort_custom(func(a, b): return [SkillDatabase.skills[a].spell_slot_level, a] < [SkillDatabase.skills[b].spell_slot_level, b])
	var listed := 0
	for key in keys:
		var skill: SkillDefinition = SkillDatabase.skills[key]
		for caster in casters_of(key):
			var there := body(caster[0], caster[1])
			var top := body(caster[0], Stats.MAX_LEVEL)
			listed += 1
			w("|%s|%s|%s|%s|%d|%d → %d|%d → %d|" % [Stats.short_gate_name(skill.spell_slot_level), skill.name, CombatantDatabase.combatants[caster[0]].name,
				f(Combat.modifier_of(there, skill)), caster[1], figure(there, skill, FORMER), figure(there, skill, 1.0), figure(top, skill, FORMER), figure(top, skill, 1.0)])
	ok(listed > 15, "the party's spells that hurt", str(listed))
	w()


# --- 7 ---

func what_lingers_and_mends():
	w("## 7. What burns, lies on the ground, mends and is called up")
	w()
	w("The party's, before Defense, weapon base 6, at 18 and at 64: before → now. Heals on the flat rule (Light Heal, Heal, Communion, Restoration, " +
		"Restorative Aura, False Life, Cauterise, Mend the Bound) say their own share and have not moved.")
	w()
	w("|What|Whose|At 18|At 64|")
	w("|---|---|---|---|")
	var keys := SkillDatabase.skills.keys()
	keys.sort()
	for key in keys:
		var skill: SkillDefinition = SkillDatabase.skills[key]
		if skill == null or skill is ItemDefinition:
			continue
		var casters := casters_of(key)
		if casters.is_empty():
			continue
		var hero: String = casters[0][0]
		var named: String = CombatantDatabase.combatants[hero].name
		for dial in dials_of(body(hero, 64), skill):
			if dial[0] == "blow" or former_share(body(hero, 64), skill) == 1.0 and not dial[0] == "ground":
				continue
			w("|%s|%s|%s|%s|" % [dial[1], named, at_level(hero, 18, casters[0][1], skill, dial[2]), at_level(hero, 64, casters[0][1], skill, dial[2])])
		for effect in skill.all_effects():
			if effect == null or effect.type != EffectDefinition.EffectType.HEAL or effect.heals_flat() or effect.heals_share_only:
				continue
			var strength: float = effect.heal_modifier if effect.heal_modifier > 0.0 else skill.ability_modifier
			w("|%s, its heal|%s|%s|%s|" % [skill.name, named, at_level(hero, 18, casters[0][1], skill, strength), at_level(hero, 64, casters[0][1], skill, strength)])
	for asked in [["kindled_hound", "kindled_bite", 14], ["illusory_dragon", "fire_breath", 47]]:
		var skill: SkillDefinition = SkillDatabase.skills[asked[1]]
		w("|%s's %s|called up|%s|%s|" % [CombatantDatabase.combatants[asked[0]].name, skill.name, at_level(asked[0], 18, asked[2], skill, skill.ability_modifier),
			at_level(asked[0], 64, asked[2], skill, skill.ability_modifier)])
	w()


func at_level(key: String, level: int, from: int, skill: SkillDefinition, dial: float) -> String:
	if level < from:
		return ""
	var comb := body(key, level)
	return "%d → %d" % [roundi(base_at(comb, skill, FORMER) * dial), roundi(base_at(comb, skill, 1.0) * dial)]
