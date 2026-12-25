extends "res://FieldHarness.gd"
## What a blow takes off a tether, for every move in the game that does damage: what the aim prompt promises (predict_hit's
## "tether_loss") against what the bar has less of once the move has been let go. Then behind temporary health, with Composure, and
## with an ally bearing half of it (Damage Transfer), whose own tether it spares.
##
## `grovetime` has the figures themselves. Here a move whose prompt and blow part company fails, whatever its figure.

const Grove := preload("res://campaign/Evergrove.gd")
## A bar long enough that nothing here wears it through.
const LONG := 500.0
## Moves of every kind for the second half: a weapon, a cantrip, a World spell, a cone, a line and a blast.
const SOME := ["greatsword_attack", "rapier", "fire_burst", "fire_blast", "wind_shot", "wildfire"]

var him := {}
var holder := {}
var hound := {}
var hits := []


func suite() -> String:
	return "tethercost"


func run_sections():
	await open_fight(32)
	combat.reaction_prompt = null
	combat.metric.connect(_note)
	if not lay_the_field():
		ok(false, "a field to stand on")
		return
	him = who("barbarian")
	holder = who("prometheus")
	if not holds_something():
		ok(false, "Prometheus holds a Kindled Hound on a tether")
		return
	await behind_something()
	await every_blow()
	await close_fight()


func _note(event: String, data: Dictionary):
	if event == "damage" and not data.get("lingering", false):
		hits.append({"on": data.target.get("id", -1), "amount": int(data.amount)})


func hits_on(comb: Dictionary) -> int:
	return hits.filter(func(hit): return hit.on == comb.get("id", -2)).size()


## The Hound far from everything, on his tether, so that it holds something all the while.
func holds_something() -> bool:
	var skill: SkillDefinition = SkillDatabase.skills.kindled_hound
	var calls: Array = skill.all_effects().filter(func(effect): return effect != null and effect.type == EffectDefinition.EffectType.SUMMON)
	var id: int = combat.tie_tether(holder, "kindled_hound", skill)
	hound = combat.summon(holder, calls[0], spot(17, 0), skill)
	if hound.is_empty() or not holder.has("tether"):
		return false
	hound["tether_of"] = id
	hound["passives"] = []
	return true


## Him on one side of the field and Prometheus `apart` tiles from him, both whole, nothing on them and nobody else near.
func fresh(apart: int):
	combat.zones.clear()
	combat.sync_zones()
	for comb in combat.combatants:
		if comb.has("object") or not comb.has("position") or not is_instance_valid(comb.get("sprite")):
			continue
		for key in ["temp_hp", "readied", "casting", "riding", "holding", "held_by", "declared", "invisible"]:
			comb.erase(key)
		comb.reaction_used = true
		comb["accuracy"] = 200
		comb["evasion"] = 0
		comb["passives"] = []
		comb["resistances"] = {}
		comb["spent_until_rest"] = {}
		if comb.get("alive", false):
			combat.set_hidden(comb, false)
	bench()
	# The row they wait in is longer than the ground there is, with the Hound at the end of it.
	put(hound, spot(17, 0))
	# He wins every contest, or half the moves there are would come to nothing.
	for stat in ["physical", "mindfulness", "intellect", "self_stat"]:
		holder.stats[stat] = 1
	him["level"] = 64
	for slots in ["spell_slots", "max_spell_slots"]:
		him[slots] = range(12).map(func(_gate): return 9)
	put(him, spot(3, 2))
	put(holder, spot(3 + apart, 2))
	holder.tether.bar = LONG
	holder.tether.max = LONG
	hits.clear()


## `key` let go by him at Prometheus: [promised, lost, how many hits it was], or [why not] when it cannot be.
func one(key: String, before := Callable()) -> Array:
	var skill: SkillDefinition = SkillDatabase.skills[key]
	fresh(maxi(skill.min_range, 1))
	if before.is_valid():
		before.call()
	him["skill_list"] = [key]
	if skill.needs_read:
		holder["intent"] = {"skill": "", "tile": holder.position, "aim": holder.position, "tiles": [], "target": -1, "reader_id": him.id}
	if skill.needs_own_burn:
		him.status_effects.append({"stat": "condition", "condition": load("res://data/conditions/burn.tres"), "duration": 9, "source_id": him.id})
	give_turn(him)
	# Round himself, for what goes off where he stands. And somewhere to throw him, for what throws.
	var at: Vector2i = him.position if skill.max_range <= 0 else holder.position
	var to: Array = combat.throw_destinations(him, skill, holder) if skill.throws else []
	var refused: String = combat.refusal_for(him, skill, at)
	if refused != "":
		return [refused]
	var seen: Dictionary = combat.predict_hit(him, holder, skill)
	await combat.use_skill(key, him, at, false, false, to.back() if not to.is_empty() else Vector2i(-99999, -99999))
	# What is only announced now comes down as his next turn begins.
	if him.has("declared"):
		await combat.land_declared(him)
	holder.erase("intent")
	await settle(2)
	if not Combat.holds_tether(holder):
		return [seen.get("tether_loss", 0.0), INF, hits_on(holder)]
	return [seen.get("tether_loss", 0.0), LONG - holder.tether.bar, hits_on(holder)]


func every_blow():
	log_line("======== every move that does damage, at somebody holding a tether ========")
	var apart := []
	var refused := []
	var landed := 0
	var keys: Array = SkillDatabase.skills.keys().filter(func(key):
		var skill: SkillDefinition = SkillDatabase.skills[key]
		return skill != null and not skill is ItemDefinition and skill.deals_damage)
	# What takes him with it comes last.
	keys.sort_custom(func(a, b): return not SkillDatabase.skills[a].kills_caster and SkillDatabase.skills[b].kills_caster)
	for key in keys:
		if not him.alive or combat.combat_over:
			break
		var came: Array = await one(key)
		if came.size() == 1 or came[2] == 0:
			refused.append("%s (%s)" % [key, came[0] if came.size() == 1 else "no hit"])
			continue
		landed += 1
		if not is_equal_approx(came[0], came[1]):
			apart.append("%s: promised %s, took %s in %d" % [key, String.num(came[0], 2), String.num(came[1], 2), came[2]])
	log_line("  of %d, not let go at him, or without a hit: %s" % [keys.size(), refused])
	ok(landed >= 80, "moves that landed", str(landed))
	ok(apart.is_empty(), "each took what its prompt said it would", str(apart))
	log_line("")


func behind_something():
	log_line("======== temporary health, Composure and Damage Transfer ========")
	var alithia := who("alithia")
	var composed := ConditionDefinition.new()
	composed.display_name = "Composed"
	composed.keeps_tether_when_hurt = true
	var burden: ConditionDefinition = SkillDatabase.skills.shared_burden.effects[0].condition
	for key in SOME:
		var whole: float = Grove.impact(SkillDatabase.skills[key])
		for asked in [["a little temporary health", 0.0, func(): holder["temp_hp"] = 1],
				["more than the blow", 0.0, func(): holder["temp_hp"] = 5000],
				["Composure", 0.0, func(): holder.status_effects.append({"stat": "condition", "condition": composed, "duration": 9, "source_id": holder.id})],
				["an ally bearing half", whole * (1.0 - burden.source_takes_share), func():
					holder.status_effects.append({"stat": "condition", "condition": burden, "duration": 9, "source_id": alithia.id})]]:
			var came: Array = await one(key, asked[2])
			ok(came.size() == 3 and came[2] > 0 and is_equal_approx(came[0], asked[1]) and is_equal_approx(came[1], asked[1]),
				"%s, with %s: %s off, as the prompt said" % [SkillDatabase.skills[key].name, asked[0], String.num(asked[1], 1)], str(came))
	# And hers, who bears it: her own is not worn by another's hurt.
	var hers: int = combat.tie_tether(alithia, "shared_burden", SkillDatabase.skills.shared_burden)
	alithia.tether.bar = LONG
	var health: int = 900
	var came: Array = await one("greatsword_attack", func():
		holder.status_effects.append({"stat": "condition", "condition": burden, "duration": 9, "source_id": alithia.id, "tether_of": hers}))
	ok(came.size() == 3 and alithia.hp < health and Combat.holds_tether(alithia) and alithia.tether.bar == LONG,
		"whoever bears it is hurt, and her own tether is whole", "%d, %s" % [alithia.hp, alithia.get("tether", {}).get("bar")])
	log_line("")
