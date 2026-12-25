extends "res://StealthHarness.gd"
## Designer's 20 December experimental comparison only. No changes to resources.
const POINTS := [
	[9,20,7,17,20,23,27], [18,30,10,24,28,32,36],
	[26,42,15,25,29,33,37], [33,53,20,27,31,35,39],
	[39,62,30,28,32,36,40], [45,71,40,30,34,38,42],
	[50,79,55,31,35,39,43], [55,86,70,33,37,41,45],
	[60,94,90,34,38,42,46], [64,100,100,36,40,44,48]]
const GROUPS := [
	["rat","gnawer","imp","summoner","sorcerer","bomber","alchemist"],
	["hired_bow","priest","ranger","mimic","bound_beast","sellsword"],
	["ogre","barbarian","golem"]]
const IDEAL := [
	[[2,3],[2,2],[1,2],[1,2],[1,1]],
	[[4,5],[3,4],[3,3],[2,3],[2,3]],
	[[7,8],[6,7],[5,6],[4,5],[3,4]],
	[[2,3],[2,2],[2,2],[2,2],[2,2]],
	[[4,5],[3,4],[3,4],[2,3],[2,3]],
	[[4,5],[3,4],[3,4],[2,3],[2,3]],
	[[7,9],[6,8],[5,7],[5,6],[4,5]]]
const PARTY := ["prometheus","cyrus","alithia","enfina"]
## What every move but the heroes' weapon attacks added of its attribute until 24 December 2026. Written here so that this comparison
## of 20 December goes on saying what it said. The newer one is tests/probes/scalingreport_test_driver.gd, docs/attribute_scaling.md.
const FORMER := 0.7

func suite() -> String:
	return "grovebalance"

func hits(hp: int, damage: int) -> int:
	return ceili(float(hp) / damage)

func band(n: int, group: int, chapter: int) -> String:
	var goals: Array = IDEAL[group][chapter]
	return str(n) if n >= goals[0] and n <= goals[1] else str(n) + "!"

func run_sections():
	Campaign.reset()
	Campaign.begin_arena_stage(load("res://data/encounters/boss_erysichthon.tres"))
	var trial = load("res://combat/EnfinaTrial.gd")
	Campaign.choose_techniques(trial.DEFAULTS,true)
	var game = load("res://scenes/game.tscn").instantiate()
	get_tree().root.add_child(game)
	await settle(8)
	var battle: Combat = game.get_node("VisualCombat")
	var e := Combat.Grove.member(battle,"enfina")
	ok(e.get("level") == 18 and not battle.wind_trial() and SkillDatabase.skills.kindled_hound.tether_strength == 60,"standard Arena without preparation")
	var assault: SkillDefinition = battle.trial.skills.relentless
	ok(Combat.Grove.impact(assault) == 6 and Combat.Grove.detail(assault,true).contains("×3"),"Relentless budgets three separate sixes")
	var file := FileAccess.open(HarnessLog.path_for(suite()).get_base_dir().path_join("evergrove_growth.md"), FileAccess.WRITE)
	file.store_line("# Level 1–64 comparison · experimental\n")
	file.store_line("Successful hits from full HP through the downing hit. Exclamation marks flag results outside the chapter band, not test failures. Ordinary damage only, with no criticals, passives, mitigation or healing. Each enemy cell compares the former coefficient and HP / current full attribute at identical equipment and HP / experimental growth and Average HP endpoint. Each uses a ×1 Rapier. Pit Champion is excluded.\n")
	file.store_line("The designer’s ten equipment samples use the supplied main stat. Between samples the probe holds the last equipment, using the default weapon and basic armour before level 9. The main stat uses current growth through 18, then a straight line to 100. Incoming hits use Bound Beast’s original Savage Bite and default weapon 6. Armour changes are separate from base Defense.\n")
	var steady := true
	var deviations := []
	var bite: SkillDefinition = SkillDatabase.skills.savage_bite
	var sample := -1
	for level in range(1,65):
		var old := Stats.main_stat_at(level)
		var alternate := old if level <= 18 else roundi(lerpf(30,100,(level-18.0)/46.0))
		var exact := false
		if sample+1 < POINTS.size() and POINTS[sample+1][0] == level:
			sample += 1
			exact = true
			alternate = POINTS[sample][1]
		var weapon: int = POINTS[sample][2] if sample >= 0 else Stats.WEAPON_BASE
		var chapter := [18,33,45,55,64].filter(func(end): return end < level).size()
		var row := [str(level),str(old)+"/"+str(alternate),str(weapon)]
		for group in GROUPS.size():
			var totals := [[],[],[]]
			for key in GROUPS[group]:
				var enemy: CombatantDefinition = CombatantDatabase.combatants[key]
				var hp := enemy.hp_at(level)
				var defense := enemy.defense_at(level)
				var compare := roundi(lerpf(enemy.hp_at(24),enemy.hp_at(64)-50,(level-24.0)/40.0)) if level > 24 and group == 1 else hp
				var damage := Stats.final_damage(weapon + alternate,1,defense)
				totals[0].append(hits(hp,Stats.final_damage(weapon + FORMER * old,1,defense)))
				totals[1].append(hits(hp,Stats.final_damage(weapon+old,1,defense)))
				totals[2].append(hits(compare,damage))
				if exact and band(totals[2].back(),group,chapter).ends_with("!"):
					deviations.append("%s %d (%d)" % [key,level,totals[2].back()])
			var ranges := []
			for list in totals:
				ranges.append(str(list.min()) if list.min() == list.max() else "%d–%d" % [list.min(),list.max()])
			row.append("/".join(ranges))
		var beast: CombatantDefinition = CombatantDatabase.combatants.bound_beast
		var stats := Stats.stats_for_level(level,beast.main_stat,beast.secondary_stat)
		var base: float = SpawnDefinition.new().weapon_base + FORMER * stats[Stats.KEYS[bite.scaling_stat]]
		var rank := Combat.modifier_of({"level":level,"combatant_key":"bound_beast"},bite)
		for index in PARTY.size():
			var hero: CombatantDefinition = CombatantDatabase.combatants[PARTY[index]]
			if level > 1 and hero.defense_at(level) < hero.defense_at(level-1):
				steady = false
			var dr: int = POINTS[sample][3+index] if sample >= 0 else hero.defense_at(level)
			row.append(band(hits(hero.hp_at(level),Stats.final_damage(base,rank,dr)),3+index,chapter))
		if level == 1:
			file.store_line("|Level|Main|Weapon|Frail|Average|Tanky|Prometheus|Cyrus|Alithia|Enfina|\n|---|---|---|---|---|---|---|---|---|---|")
		file.store_line("|" + "|".join(row) + "|")
	file.store_line("\nOutliers at equipment samples, by enemy and level with successful hits in parentheses\n\n" + (", ".join(deviations) if not deviations.is_empty() else "None at the ten equipment samples. Opening levels before the first gear sample fall outside several bands."))
	file.store_line("\n## Actual level 18 Arena equipment\n")
	for key in PARTY:
		var hero := Combat.Grove.member(battle,key)
		file.store_line("- %s · HP %d, Defense %d, weapon %d" % [hero.name,hero.hp,battle.stat_of(hero,Stats.Type.DEFENSE),hero.weapon_base])
	var foe: Dictionary = battle.combatants.filter(func(body): return body.get("combatant_key") == "glutton")[0]
	var attacks := []
	for enable in [false,true]:
		var first := battle.skill_damage(e,foe,SkillDatabase.skills.greatsword_attack)
		var follow := battle.skill_damage(e,foe,SkillDatabase.skills.follow_up_attack)
		if not enable:
			first = former_damage(battle,e,foe,SkillDatabase.skills.greatsword_attack)
			follow = former_damage(battle,e,foe,SkillDatabase.skills.follow_up_attack)
		file.store_line("- %s · Erysichthon at starting Defense, Greatsword %d + Follow Up %d = %d, assuming both land." % ["Current" if enable else "Former",first,follow,first+follow])
	for key in foe.skill_list:
		var move: SkillDefinition = SkillDatabase.skills.get(key)
		if move != null and move.deals_damage:
			attacks.append("%s %d" % [move.name,former_damage(battle,foe,e,move)])
	ok(not attacks.is_empty(),"the boss's attacks, as they were")
	file.store_line("- Boss attacks against Enfina at starting Defense · " + ", ".join(attacks) + ". These are per landing. Belly attacks, drain, Devour and phase changes require separate encounter testing.")
	ok(steady,"base Defense never decreases")
	file.close()
	game.queue_free()
	await settle()

# Historical reference only. The live game has no comparison switch.
func former_damage(battle: Combat, attacker: Dictionary, target: Dictionary, skill: SkillDefinition) -> int:
	var base: float = attacker.weapon_base + FORMER * battle.stat_of(attacker,battle.scaling_stat_of(attacker,skill))
	return Stats.final_damage(base, Combat.modifier_of(attacker,skill) * battle.damage_dealt_multiplier(attacker,target,skill,-1), battle.defense_against(target,skill))
