extends "res://FieldHarness.gd"
## On-hit passives on every qualifying hit, and Reads the Form's free reaction beside the ordinary one (docs/prepared_actions.md,
## sections 6 and 6a): standard play, whether the Prepared Wind Shot is on or off. So all of it is played twice, once with the
## option off and once with it on, and through what really sets reactions off: a blow that lands and is answered (Riposte), a step
## out of somebody's reach (an opportunity attack), and a readied move going off. `erysichthon` has his Claw and his last lunge.

const Trigger := SkillDefinition.Trigger
const FAR := 14

## Everything that hurt anybody since the last fresh(): {"on", "by", "amount", "lingering"}.
var hits: Array = []
var said: Array = []
## Whether the option is on for this round of sections.
var wind := false


func suite() -> String:
	return "everyhit"


func time_limit() -> float:
	return 280.0


func run_sections():
	for option in [false, true]:
		wind = option
		log_line("######## Prepared Wind Shot %s ########" % ("on" if wind else "off"))
		await open_fight(64)
		Campaign.set_wind_trial(wind)
		ok(combat.wind_trial() == wind, "the option is %s" % ("on" if wind else "off"))
		combat.reaction_prompt = null
		combat.metric.connect(_note)
		combat.update_information.connect(func(line): said.append(line))
		if not lay_the_field():
			ok(false, "a field to stand on")
			return
		await an_opportunity_attack()
		await a_riposte_with_tremor()
		await a_riposte_that_is_titanfall()
		await only_what_lands()
		await the_other_side()
		await overload()
		await spellstrike()
		await adrenaline_and_burning_titanfall()
		await free_first()
		await free_after_the_ordinary()
		await measured_eye_then_free()
		await nothing_else_is_lifted()
		await a_readied_move()
		await readied_and_its_user()
		await readied_on_a_tether()
		await readied_ground()
		await what_the_question_says()
		await back_at_her_turn()
		await what_is_shown()
		await shoved_in_mid_walk()
		# Last: it fells people.
		await rampage()
		await close_fight()
		log_line("")


func _note(event: String, data: Dictionary):
	if event == "damage":
		var by: Dictionary = data.get("by", {})
		hits.append({"on": data.target.get("id", -1), "by": by.get("id", -1), "amount": int(data.amount), "lingering": data.get("lingering", false)})


func hits_on(comb: Dictionary) -> Array:
	return hits.filter(func(hit): return hit.on == comb.get("id", -2))


func heard(words: String) -> bool:
	return said.any(func(line): return words in line)


## A passive out of one of the paths, by the switch it has.
func path_passive(path: String, switch: StringName) -> PassiveDefinition:
	for passive in load("res://data/subclasses/%s.tres" % path).passives:
		if passive.get(switch):
			return passive
	ok(false, "%s has a passive with %s" % [path, switch])
	return null


## The same, for somebody of any level: Tremor alone, without the rank their blows gain at the same level.
func at_any_level(passive: PassiveDefinition) -> PassiveDefinition:
	var mine: PassiveDefinition = passive.duplicate()
	mine.required_level = 1
	return mine


func shared_passive(key: String) -> PassiveDefinition:
	return load("res://data/passives/%s.tres" % key)


## Everybody benched, unhurt and unread, with no passives and no reaction left: each section gives back what it is about.
func fresh():
	combat.zones.clear()
	combat.sync_zones()
	for comb in combat.combatants:
		# Somebody called up and gone again is out of it (Kindled Hound).
		if comb.has("object") or not comb.has("position") or not is_instance_valid(comb.get("sprite")):
			comb.alive = false
			continue
		comb.alive = true
		for key in ["free_reaction_spent", "free_round", "reactions_spent", "readied", "reacting", "tremor_struck", "action_back",
				"off_guard_turn", "struck_this_turn", "opened_on", "last_hurt", "prepared"]:
			comb.erase(key)
		comb.reaction_used = true
		comb.reactions_suppressed = false
		comb["studied"] = false
		comb["studied_by"] = []
		comb["accuracy"] = 200
		comb["passives"] = []
	bench()
	hits.clear()
	said.clear()


## `comb` ready to answer, with these passives and nothing else.
func answers_with(comb: Dictionary, passives: Array):
	comb["passives"] = passives
	comb.reaction_used = false


## The Striker, the one who fights close; and two more of theirs to stand about.
func striker() -> Dictionary:
	return who("barbarian")


func others() -> Array:
	return foes().filter(func(foe): return not is_same(foe, striker()))


## `comb` takes one step of their own from `from` to `to`, and whatever that sets off has happened.
func steps(comb: Dictionary, from: Vector2i, to: Vector2i):
	give_turn(comb)
	put(comb, from)
	put(comb, to)
	await combat.check_reactive_skills(comb, from, to)
	await settle()


## `foe` strikes `target` with his sword, on his own turn, and whatever answers it has.
func strikes(foe: Dictionary, target: Dictionary):
	give_turn(foe)
	await combat.use_skill("greatsword_attack", foe, target.position, false)
	await settle()


## Enfina's opportunity attack at 64 is Titanfall: it catches whoever is within two tiles of the one it lands on, once each, and
## the one it lands on takes what they always did.
func an_opportunity_attack():
	log_line("======== an opportunity attack that is Titanfall ========")
	fresh()
	var enfina := who("enfina")
	var him := striker()
	var close: Dictionary = others()[0]
	var by: Dictionary = others()[1]
	answers_with(enfina, [])
	var blow: SkillDefinition = SkillDatabase.skills.greatsword_attack
	put(enfina, spot(4, 2))
	put(him, spot(6, 2))
	put(close, spot(7, 2))
	put(by, spot(FAR, 2))
	var expected: int = combat.predict_hit(enfina, him, blow).damage
	var caught: Array = combat._splash_caught(enfina, him, blow)
	ok(caught.size() == 1 and is_same(caught[0][0], close), "the shock would catch the one beside him")
	await steps(him, spot(5, 2), spot(6, 2))
	ok(hits_on(him).size() == 1, "he is struck once as he goes", str(hits_on(him)))
	ok(not hits_on(him).is_empty() and hits_on(him)[0].amount == expected, "for what the blow always did", "%s, %d expected" % [hits_on(him), expected])
	ok(hits_on(close).size() == 1, "and the shock of it catches the one beside him, once", str(hits_on(close)))
	ok(hits_on(by).is_empty() and hits.size() == 2, "and nobody else", str(hits))
	ok(enfina.reaction_used and him.position == spot(6, 2) and close.position == spot(7, 2), "her reaction spent, and nobody moved")
	log_line("")


## Riposte with Tremor: half the blow on whoever is beside him, a tile's shove for each, and no step after them out of her turn. Titanfall
## in it is no harder than that (below), and nobody is hurt twice by the two.
func a_riposte_with_tremor():
	log_line("======== a Riposte with Tremor ========")
	fresh()
	var enfina := who("enfina")
	var him := striker()
	var close: Dictionary = others()[0]
	var two_off: Dictionary = others()[1]
	answers_with(enfina, [shared_passive("drills"), path_passive("juggernaut", &"tremor_share")])
	put(enfina, spot(4, 2))
	put(him, spot(5, 2))
	put(close, spot(6, 2))
	put(two_off, spot(7, 4))
	var expected: int = combat.predict_hit(enfina, him, SkillDatabase.skills.riposte).damage
	await strikes(him, enfina)
	ok(hits_on(enfina).size() == 1, "he strikes her", str(hits_on(enfina)))
	ok(hits_on(him).size() == 1 and hits_on(him)[0].amount == expected, "she answers him once, for what a Riposte always did", "%s, %d expected" % [hits_on(him), expected])
	ok(hits_on(close).size() == 1, "whoever is beside him takes a share of it, once", str(hits_on(close)))
	ok(him.position == spot(6, 2) and close.position == spot(7, 2), "and both are shoved a tile", "%s, %s" % [him.position - origin, close.position - origin])
	ok(hits_on(two_off).is_empty(), "nobody four tiles from him")
	ok(enfina.position == spot(4, 2) and not enfina.has("tremor_struck"), "she takes no step after them: it is not her turn")
	ok(enfina.reaction_used and not controller.action_locked, "her reaction spent, and the board let go of")
	log_line("")


## Titanfall's splash comes with Riposte too (the designer, 2026-12-25): at 64, whoever is within two tiles of the one she answers takes
## half of the blow, as with her Greatsword Attack, once each and shoved nowhere. It is hers alone, and burning she leaves the ground
## burning with it (Burning Titanfall).
func a_riposte_that_is_titanfall():
	log_line("======== a Riposte that is Titanfall ========")
	fresh()
	var enfina := who("enfina")
	var him := striker()
	var close: Dictionary = others()[0]
	var by: Dictionary = others()[1]
	var riposte: SkillDefinition = SkillDatabase.skills.riposte
	answers_with(enfina, [shared_passive("drills"), shared_passive("burning_titanfall")])
	put(enfina, spot(4, 2))
	put(him, spot(5, 2))
	put(close, spot(6, 3))
	put(by, spot(8, 2))
	ok(combat.distance_to(close, him.position) == 2 and combat.distance_to(by, him.position) == 3, "one two tiles from him, and one three")
	var expected: int = combat.predict_hit(enfina, him, riposte).damage
	var half: int = combat.predict_hit(enfina, close, riposte, 0.5).damage
	var zones: int = combat.zones.size()
	await strikes(him, enfina)
	ok(hits_on(him).size() == 1 and hits_on(him)[0].amount == expected, "she answers him once, for what a Riposte always did", "%s, %d expected" % [hits_on(him), expected])
	ok(half > 0 and half < expected and hits_on(close).size() == 1 and hits_on(close)[0].amount == half, "whoever is within two tiles of him takes half of it, once",
		"%s, %d expected" % [hits_on(close), half])
	ok(hits_on(by).is_empty(), "nobody three tiles from him", str(hits_on(by)))
	ok(him.position == spot(5, 2) and close.position == spot(6, 3), "and nobody is shoved")
	ok(combat.zones.size() == zones, "not burning, she leaves the ground as it was")
	fresh()
	put(enfina, spot(4, 2))
	put(him, spot(5, 2))
	lights(enfina, enfina)
	answers_with(enfina, [shared_passive("drills"), shared_passive("burning_titanfall")])
	zones = combat.zones.size()
	await strikes(him, enfina)
	ok(hits_on(him).filter(func(hit): return not hit.lingering).size() == 1 and combat.zones.size() == zones + 1 and combat.zones[-1].tiles.has(spot(5, 2)),
		"burning, she leaves the ground round him burning", "%d zones" % combat.zones.size())
	fresh()
	put(him, spot(5, 2))
	put(close, spot(6, 3))
	var level: int = enfina.level
	enfina["level"] = 63
	ok(combat._splash_caught(enfina, him, riposte).is_empty(), "a level short of it there is no splash")
	enfina["level"] = level
	var cyrus := who("cyrus")
	ok(cyrus.level == 64 and combat._splash_caught(cyrus, him, riposte).is_empty() and combat._splash_caught(him, cyrus, riposte).is_empty(),
		"nor in Cyrus's hands, nor in an enemy's")
	log_line("")


## What a passive deals itself sets nothing off, and neither does a blow that misses.
func only_what_lands():
	log_line("======== only a blow that lands ========")
	fresh()
	var enfina := who("enfina")
	var him := striker()
	var close: Dictionary = others()[0]
	answers_with(enfina, [shared_passive("drills"), path_passive("juggernaut", &"tremor_share"), shared_passive("measured_eye")])
	enfina["accuracy"] = -1000
	put(enfina, spot(4, 2))
	put(him, spot(5, 2))
	put(close, spot(6, 2))
	await strikes(him, enfina)
	ok(hits_on(him).is_empty() and hits_on(close).is_empty() and him.position == spot(5, 2), "a Riposte that misses shakes nobody", str(hits))
	ok(enfina.reaction_used and not him.get("studied", false), "her reaction is spent on it, and she learns nothing")
	log_line("")


## The other side's reactions carry what is theirs, too.
func the_other_side():
	log_line("======== the other side's opportunity attack ========")
	fresh()
	var him := striker()
	var cyrus := who("cyrus")
	var alithia := who("alithia")
	answers_with(him, [shared_passive("vitality_devour"), at_any_level(path_passive("juggernaut", &"tremor_share"))])
	him.hp = 500
	put(him, spot(4, 2))
	put(cyrus, spot(6, 2))
	put(alithia, spot(7, 2))
	var most: int = combat.get_effective_stat(cyrus, "max_hp")
	var hers: int = combat.get_effective_stat(alithia, "max_hp")
	await steps(cyrus, spot(5, 2), spot(6, 2))
	ok(hits_on(cyrus).size() == 1, "Cyrus is struck as he goes", str(hits_on(cyrus)))
	ok(combat.get_effective_stat(cyrus, "max_hp") == most - 10, "and his most health drained by 10, once", "%d to %d" % [most, combat.get_effective_stat(cyrus, "max_hp")])
	ok(him.hp == 510, "which the one who drained it has", "%d" % him.hp)
	ok(hits_on(alithia).size() == 1 and combat.get_effective_stat(alithia, "max_hp") == hers, "Tremor catches Alithia beside him, and its share drains nothing",
		"%s, %d to %d" % [hits_on(alithia), hers, combat.get_effective_stat(alithia, "max_hp")])
	ok(cyrus.position == spot(7, 2) and alithia.position == spot(8, 2), "and shoves them both", "%s, %s" % [cyrus.position - origin, alithia.position - origin])
	log_line("")


## Rampage says "on her own turn", and keeps to it.
func rampage():
	log_line("======== Rampage, on her own turn alone ========")
	fresh()
	var enfina := who("enfina")
	var him := striker()
	answers_with(enfina, [shared_passive("drills"), path_passive("vanguard", &"felling_refreshes")])
	put(enfina, spot(4, 2))
	put(him, spot(5, 2))
	him.hp = 1
	give_turn(him)
	var walk: int = controller.movement
	await strikes(him, enfina)
	ok(not him.alive, "a Riposte fells him")
	ok(not enfina.get("action_back", false) and controller.movement <= walk, "and gives her nothing back: it is his turn", "%d to %d" % [walk, controller.movement])
	fresh()
	answers_with(enfina, [path_passive("vanguard", &"felling_refreshes")])
	var close: Dictionary = others()[0]
	put(enfina, spot(4, 2))
	put(close, spot(5, 2))
	close.hp = 1
	give_turn(enfina)
	walk = controller.movement
	await combat.use_skill("greatsword_attack", enfina, close.position, false)
	await settle()
	ok(not close.alive and not enfina.skill_used_this_turn and controller.movement == walk + 3, "felling on her own turn gives the action back, and three tiles",
		"used %s, %d to %d" % [enfina.skill_used_this_turn, walk, controller.movement])
	log_line("")


## A Gun hit of Cyrus's on somebody else's turn sets his own conditions off, once each, and nobody else's.
func overload():
	log_line("======== Overload on a readied shot ========")
	fresh()
	var cyrus := who("cyrus")
	var enfina := who("enfina")
	var him := striker()
	answers_with(cyrus, [path_passive("saboteur", &"overload")])
	put(cyrus, spot(9, 5))
	put(enfina, spot(8, 2))
	put(him, spot(9, 2))
	lights(cyrus, him)
	give_turn(cyrus)
	var held: bool = combat.ready_action(cyrus, "gun", Trigger.HIT_IN_SIGHT, Combat.NO_AREA, SkillDefinition.SetOffBy.ENEMIES, enfina)
	ok(held, "Cyrus readies the Gun for when Enfina is hit", str(said.slice(-1)))
	hits.clear()
	await strikes(him, enfina)
	var shots: Array = hits_on(him).filter(func(hit): return not hit.lingering)
	var ticks: Array = hits_on(him).filter(func(hit): return hit.lingering)
	ok(shots.size() == 1, "one shot", str(hits_on(him)))
	ok(ticks.size() == 1, "and his burn ticks once more with it", str(hits_on(him)))
	fresh()
	answers_with(cyrus, [path_passive("saboteur", &"overload")])
	put(cyrus, spot(9, 5))
	put(enfina, spot(8, 2))
	put(him, spot(9, 2))
	lights(who("prometheus"), him)
	give_turn(cyrus)
	combat.ready_action(cyrus, "gun", Trigger.HIT_IN_SIGHT, Combat.NO_AREA, SkillDefinition.SetOffBy.ENEMIES, enfina)
	hits.clear()
	await strikes(him, enfina)
	ok(hits_on(him).size() == 1 and not hits_on(him)[0].lingering, "somebody else's burn is not his to set off", str(hits_on(him)))
	log_line("")


## `whose` sets `comb` burning, with something behind each tick.
func lights(whose: Dictionary, comb: Dictionary):
	var burn := EffectDefinition.new()
	burn.type = EffectDefinition.EffectType.CONDITION
	burn.condition = load("res://data/conditions/burn.tres")
	burn.duration = 3
	combat.apply_effect(whose, comb, burn, SkillDatabase.skills.gun, false)


## An Edge readied strikes again with its element, once.
func spellstrike():
	log_line("======== Spellstrike on a readied Edge ========")
	fresh()
	var prometheus := who("prometheus")
	var him := striker()
	if not prometheus.skill_list.has("flame_edge"):
		prometheus.skill_list = prometheus.skill_list.duplicate()
		prometheus.skill_list.append("flame_edge")
	prometheus.spell_slots[3] = 3
	answers_with(prometheus, [path_passive("elemental_vanguard", &"spellstrike")])
	put(prometheus, spot(4, 2))
	put(him, spot(6, 2))
	give_turn(prometheus)
	ok(combat.ready_action(prometheus, "flame_edge", Trigger.ENTERS_REACH), "Prometheus readies Flame Edge", str(said.slice(-1)))
	hits.clear()
	await steps(him, spot(6, 2), spot(5, 2))
	var blows: Array = hits_on(him).filter(func(hit): return not hit.lingering)
	ok(blows.size() == 2, "it strikes, and strikes again with the spell in it, and no more", str(hits_on(him)))
	ok(blows.size() == 2 and blows[1].amount < blows[0].amount, "the second the lighter", str(blows))
	log_line("")


## Burning, her opportunity attack sets whoever it lands on burning (Adrenaline) and leaves the ground burning (Burning Titanfall).
func adrenaline_and_burning_titanfall():
	log_line("======== Adrenaline, and Burning Titanfall ========")
	fresh()
	var enfina := who("enfina")
	var him := striker()
	put(enfina, spot(4, 2))
	put(him, spot(6, 2))
	lights(enfina, enfina)
	answers_with(enfina, [path_passive("vanguard", &"spreads_it"), shared_passive("burning_titanfall")])
	ok(combat.burn_turns_of(enfina) > 0 and combat.burn_turns_of(him) == 0, "she burns, and he does not")
	var zones: int = combat.zones.size()
	hits.clear()
	await steps(him, spot(5, 2), spot(6, 2))
	ok(hits_on(him).filter(func(hit): return not hit.lingering).size() == 1, "he is struck once as he goes", str(hits_on(him)))
	ok(combat.burn_turns_of(him) > 0, "and burns too")
	ok(combat.zones.size() == zones + 1 and combat.zones[-1].tiles.has(spot(6, 2)), "with the ground round him burning", "%d zones" % combat.zones.size())
	log_line("")


## Both her reactions, against one she has studied: the free one first, then her own, then none.
func free_first():
	log_line("======== Reads the Form: the free one first ========")
	fresh()
	var enfina := who("enfina")
	var him := striker()
	answers_with(enfina, [shared_passive("drills"), shared_passive("reads_the_form")])
	put(enfina, spot(4, 2))
	put(him, spot(5, 2))
	him["studied"] = true
	await strikes(him, enfina)
	ok(hits_on(him).size() == 1 and not enfina.reaction_used and enfina.get("free_reaction_spent", false), "the first answer is free", str(hits_on(him)))
	await strikes(him, enfina)
	ok(hits_on(him).size() == 2 and enfina.reaction_used, "the second, at the same creature, spends her own", str(hits_on(him)))
	await strikes(him, enfina)
	ok(hits_on(him).size() == 2, "and there is no third", str(hits_on(him)))
	log_line("")


## Her own reaction gone on somebody she has not studied, the free one is still there for one she has - and for nobody else.
func free_after_the_ordinary():
	log_line("======== Reads the Form: after her ordinary reaction ========")
	fresh()
	var enfina := who("enfina")
	var him := striker()
	var other: Dictionary = others()[0]
	answers_with(enfina, [shared_passive("drills"), shared_passive("reads_the_form")])
	put(enfina, spot(4, 2))
	# Three tiles from where the other one goes, or Titanfall's shock would catch him too.
	put(him, spot(4, 3))
	await steps(other, spot(4, 1), spot(4, 0))
	ok(hits_on(other).size() == 1 and enfina.reaction_used and not enfina.get("free_reaction_spent", false), "one she has not studied costs her reaction", str(hits_on(other)))
	await strikes(him, enfina)
	ok(hits_on(him).is_empty(), "another she has not studied goes unanswered", str(hits_on(him)))
	him["studied"] = true
	await strikes(him, enfina)
	ok(hits_on(him).size() == 1 and enfina.get("free_reaction_spent", false), "one she has studied is answered, free", str(hits_on(him)))
	await strikes(him, enfina)
	ok(hits_on(him).size() == 1, "once", str(hits_on(him)))
	# The same, for a step out of her reach.
	fresh()
	answers_with(enfina, [shared_passive("reads_the_form")])
	enfina.reaction_used = true
	put(enfina, spot(4, 2))
	him["studied"] = true
	await steps(him, spot(5, 2), spot(6, 2))
	ok(hits_on(him).size() == 1 and enfina.get("free_reaction_spent", false), "an opportunity attack on one she has studied is free the same way", str(hits_on(him)))
	hits.clear()
	await steps(him, spot(5, 2), spot(6, 2))
	ok(hits_on(him).is_empty(), "and only the first", str(hits_on(him)))
	log_line("")


## Measured Eye studies whoever she hits, so the blow she pays for makes the next one free.
func measured_eye_then_free():
	log_line("======== Measured Eye, then the free one ========")
	fresh()
	var enfina := who("enfina")
	var him := striker()
	answers_with(enfina, [shared_passive("drills"), shared_passive("reads_the_form"), shared_passive("measured_eye")])
	put(enfina, spot(4, 2))
	put(him, spot(5, 2))
	await strikes(him, enfina)
	ok(hits_on(him).size() == 1 and enfina.reaction_used and him.get("studied", false), "she pays for the first, and learns him with it")
	await strikes(him, enfina)
	ok(hits_on(him).size() == 2 and enfina.get("free_reaction_spent", false), "the second is free, her own reaction long spent", str(hits_on(him)))
	await strikes(him, enfina)
	ok(hits_on(him).size() == 2, "and that is all she has", str(hits_on(him)))
	log_line("")


## The free one is a reaction all the same: whatever stops her reacting stops it. And it is hers alone, and never for a friend.
func nothing_else_is_lifted():
	log_line("======== Reads the Form: every other rule stands ========")
	fresh()
	var enfina := who("enfina")
	var cyrus := who("cyrus")
	var him := striker()
	answers_with(enfina, [shared_passive("drills"), shared_passive("reads_the_form")])
	put(enfina, spot(4, 2))
	put(him, spot(5, 2))
	him["studied"] = true
	var dazed: ConditionDefinition = load("res://data/conditions/dazed.tres")
	ok(dazed.prevents_reactions, "Dazed keeps anybody from reacting")
	combat.put_condition(enfina, dazed, 3, "test", false, -1)
	await strikes(him, enfina)
	ok(hits_on(him).is_empty() and not enfina.get("free_reaction_spent", false), "dazed, she answers nobody, studied or not", str(hits_on(him)))
	enfina.status_effects = []
	await strikes(him, enfina)
	ok(hits_on(him).size() == 1, "and once it lifts, she does")
	# Somebody without the passive.
	fresh()
	answers_with(enfina, [shared_passive("drills")])
	put(enfina, spot(4, 2))
	put(him, spot(5, 2))
	him["studied"] = true
	await strikes(him, enfina)
	ok(hits_on(him).size() == 1 and enfina.reaction_used, "without the passive a studied creature costs a reaction as any does")
	# Step In lands on a friend: nothing in it is about whom she has read.
	fresh()
	answers_with(enfina, [shared_passive("drills_ii"), shared_passive("reads_the_form")])
	put(enfina, spot(4, 2))
	put(cyrus, spot(4, 3))
	put(him, spot(5, 3))
	cyrus["studied"] = true
	him["studied"] = true
	await strikes(him, cyrus)
	ok(hits_on(cyrus).is_empty() and hits_on(enfina).size() == 1 and enfina.reaction_used and not enfina.get("free_reaction_spent", false),
		"stepping in for Cyrus is paid for", "%s, used %s" % [str(hits), enfina.reaction_used])
	await strikes(him, cyrus)
	ok(hits_on(cyrus).size() == 1, "and not to be done again with the free one", str(hits))
	log_line("")


## A readied move is a reaction like any other: free at one she has studied, by who is where it lands, whether or not it hits.
func a_readied_move():
	log_line("======== Reads the Form: a readied move ========")
	fresh()
	var enfina := who("enfina")
	var him := striker()
	answers_with(enfina, [shared_passive("drills"), shared_passive("reads_the_form")])
	put(enfina, spot(4, 2))
	put(him, spot(6, 2))
	him["studied"] = true
	give_turn(enfina)
	ok(combat.ready_action(enfina, "shoving_strike", Trigger.ENTERS_REACH), "she readies a Shoving Strike", str(said.slice(-1)))
	hits.clear()
	enfina["accuracy"] = -1000
	await steps(him, spot(6, 2), spot(5, 2))
	ok(not enfina.has("readied") and enfina.get("free_reaction_spent", false) and not enfina.reaction_used, "it goes off at one she has studied, free, though it misses",
		"free %s, used %s" % [enfina.get("free_reaction_spent", false), enfina.reaction_used])
	enfina["accuracy"] = 200
	hits.clear()
	put(him, spot(5, 2))
	await strikes(him, enfina)
	ok(hits_on(him).size() == 1 and enfina.reaction_used, "and she still has her own, for his next blow", str(hits_on(him)))
	# The other way about: with her own reaction spent, what she readied stays where it is, since the free one is no room for it.
	fresh()
	answers_with(enfina, [shared_passive("drills"), shared_passive("reads_the_form")])
	put(enfina, spot(4, 2))
	put(him, spot(6, 2))
	him["studied"] = true
	give_turn(enfina)
	combat.ready_action(enfina, "shoving_strike", Trigger.ENTERS_REACH)
	enfina.reaction_used = true
	hits.clear()
	await steps(him, spot(6, 2), spot(5, 2))
	ok(enfina.has("readied") and hits_on(him).is_empty() and not enfina.get("free_reaction_spent", false), "a readied move waits on her own reaction, never on the free one", str(hits_on(him)))
	log_line("")


## What a move does to its own user it does to them when it was readied, too, and once: Light Swing mends her, not whoever she hit.
func readied_and_its_user():
	log_line("======== readied: what it does to its user ========")
	var enfina := who("enfina")
	var him := striker()
	var mended := []
	for readied in [false, true]:
		for hurt in [false, true]:
			fresh()
			answers_with(enfina, [])
			knows(enfina, "light_swing")
			put(enfina, spot(4, 2))
			put(him, spot(5, 2))
			enfina.hp = 300
			him.hp = 400 if hurt else 900
			enfina.erase("wounded_bonus_on")
			await lets_go(enfina, "light_swing", him, readied)
			ok(hits_on(him).size() == 1 and him.hp == (400 if hurt else 900) - hits_on(him)[0].amount, "%s, he has the blow and nothing else" % ("readied" if readied else "on her turn"),
				"%s, %d left" % [hits_on(him), him.hp])
			mended.append(enfina.hp - 300)
	ok(mended[0] > 0 and mended[1] == 2 * mended[0], "on her turn it mends her, and twice as much for somebody at half their health or less", str(mended))
	ok(mended.slice(2) == mended.slice(0, 2), "and readied, exactly as much", str(mended))
	fresh()
	answers_with(enfina, [])
	put(enfina, spot(4, 2))
	put(him, spot(5, 2))
	enfina.hp = 300
	enfina["accuracy"] = -1000
	await lets_go(enfina, "light_swing", him, true)
	ok(hits_on(him).is_empty() and enfina.hp == 300, "missing, it mends nobody")
	# Drills III: every reaction of hers has more behind it, and a readied move is one.
	var dealt := []
	for passives in [[], [shared_passive("drills_iii")]]:
		fresh()
		answers_with(enfina, passives)
		put(enfina, spot(4, 2))
		put(him, spot(5, 2))
		await lets_go(enfina, "light_swing", him, true)
		dealt.append(hits_on(him)[0].amount if hits_on(him).size() == 1 else 0)
	ok(dealt[0] > 0 and absi(dealt[1] - roundi(dealt[0] * 1.25)) <= 1, "and Drills III counts it among her reactions", str(dealt))
	log_line("")


## A tethered spell is held on a tether when it was readied as well, and comes off when that goes: it never stays for good.
func readied_on_a_tether():
	log_line("======== readied: on a tether ========")
	var alithia := who("alithia")
	var him := striker()
	fresh()
	answers_with(alithia, [])
	put(alithia, spot(4, 2))
	put(him, spot(7, 2))
	alithia["int"] = 900
	alithia["mind"] = 900
	alithia["self"] = 900
	await lets_go(alithia, "sleep", him, true)
	var asleep: Array = him.status_effects.filter(func(entry): return entry.get("held_by_tether", false))
	ok(asleep.size() == 1, "Sleep takes hold of him", "%s, %s" % [him.status_effects.size(), said.slice(-3)])
	ok(alithia.has("tether") and asleep.size() == 1 and asleep[0].get("tether_of", -1) == alithia.tether.id, "on a tether of hers", str(alithia.get("tether", {})))
	combat.snap_tether(alithia, "a test")
	ok(not him.status_effects.any(func(entry): return entry.get("held_by_tether", false)), "and off he comes as it snaps")
	alithia.erase("tether")
	log_line("")


## A spell of the ground lays it where it goes off, and one that calls somebody up calls them: nothing paid for is lost.
func readied_ground():
	log_line("======== readied: the ground, and what is called up ========")
	var alithia := who("alithia")
	var prometheus := who("prometheus")
	var him := striker()
	fresh()
	answers_with(alithia, [])
	put(alithia, spot(4, 2))
	put(him, spot(7, 2))
	await lets_go(alithia, "silence", him, true)
	ok(combat.zones.size() == 1 and combat.zones[0].tiles.has(spot(7, 2)) and combat.zones[0].owner_id == alithia.id, "Silence lies where he stepped", str(combat.zones.size()))
	ok(alithia.has("tether") and combat.zones.size() == 1 and combat.zones[0].get("tether_of", -1) == alithia.tether.id, "held on her tether")
	ok(combat.has_restriction(him, "prevents_spells"), "and he is silenced in it")
	combat.snap_tether(alithia, "a test")
	ok(combat.zones.is_empty(), "until it snaps")
	fresh()
	answers_with(alithia, [])
	put(alithia, spot(4, 2))
	put(him, spot(7, 2))
	await lets_go(alithia, "river_flow", him, true)
	ok(hits_on(him).size() == 1 and combat.zones.size() == 1, "River Flow strikes him, and its water stays", "%s, %d" % [hits_on(him), combat.zones.size()])
	fresh()
	answers_with(prometheus, [])
	put(prometheus, spot(4, 2))
	put(him, spot(7, 2))
	var there: int = combat.combatants.size()
	await lets_go(prometheus, "kindled_hound", him, true)
	var called: Array = combat.combatants.slice(there)
	ok(called.size() == 1 and called[0].get("combatant_key", "") == "kindled_hound" and prometheus.has("tether") and called[0].get("tether_of", -1) == prometheus.tether.id,
		"Kindled Hound is called to him, on a tether", "%d, %s" % [called.size(), prometheus.get("tether", {})])
	combat.snap_tether(prometheus, "a test")
	ok(called.is_empty() or not called[0].alive, "and gone with it")
	log_line("")


## The question put to the player, and what it then costs and does, are the same: free or paid, and how hard it lands.
func what_the_question_says():
	log_line("======== what the question says ========")
	var enfina := who("enfina")
	var cyrus := who("cyrus")
	var him := striker()
	var riposte: SkillDefinition = SkillDatabase.skills.riposte
	var swing: SkillDefinition = SkillDatabase.skills.light_swing
	fresh()
	answers_with(enfina, [shared_passive("reads_the_form"), shared_passive("drills_iii")])
	put(enfina, spot(4, 2))
	put(him, spot(5, 2))
	put(cyrus, spot(4, 3))
	ok(not ReactionPrompt.cost_line(combat, enfina, him, false, riposte).contains("Free"), "a creature she has not studied is paid for")
	him["studied"] = true
	cyrus["studied"] = true
	ok(ReactionPrompt.cost_line(combat, enfina, him, false, riposte).contains("Free"), "one she has is free")
	ok(ReactionPrompt.cost_line(combat, enfina, him, true, swing).contains("Free"), "what she readied, too")
	ok(not ReactionPrompt.cost_line(combat, enfina, cyrus, false, SkillDatabase.skills.step_in).contains("Free"), "stepping in for a friend is paid for, studied or not")
	var words: String = ReactionPrompt.forecast(combat, enfina, him, riposte)
	await lets_go(enfina, "light_swing", him, true)
	hits.clear()
	answers_with(enfina, [shared_passive("drills"), shared_passive("drills_iii")])
	await strikes(him, enfina)
	ok(hits_on(him).size() == 1 and words.begins_with("%d damage" % hits_on(him)[0].amount), "and it says how hard it will land", "%s, %s" % [words, hits_on(him)])
	log_line("")


func knows(comb: Dictionary, key: String):
	if not comb.skill_list.has(key):
		comb.skill_list = comb.skill_list.duplicate()
		comb.skill_list.append(key)
	if comb.has("spell_slots"):
		for i in comb.spell_slots.size():
			comb.spell_slots[i] = 9


## `key` of `comb`'s at `target`, where they stand: on a turn of theirs, or readied and set off by the step that brings them there.
func lets_go(comb: Dictionary, key: String, target: Dictionary, readied: bool):
	knows(comb, key)
	give_turn(comb)
	if not readied:
		await combat.use_skill(key, comb, target.position, false)
		await settle()
		return
	var there: Vector2i = target.position
	ok(combat.ready_action(comb, key, Trigger.ENTERS_REACH), "%s readies %s" % [comb.name, SkillDatabase.skills[key].name], str(said.slice(-1)))
	var beyond: int = combat.effective_max_range(comb, SkillDatabase.skills[key]) + 1
	await steps(target, Vector2i(comb.position.x + beyond, there.y), there)
	ok(not comb.has("readied"), "and it goes off")


## Her free reaction comes back as her turn begins, with her ordinary one, and not as somebody else's does at the top of a round.
func back_at_her_turn():
	log_line("======== Reads the Form: back as her turn begins ========")
	fresh()
	var enfina := who("enfina")
	var him := striker()
	enfina["passives"] = [shared_passive("reads_the_form")]
	enfina.reaction_used = true
	enfina["free_reaction_spent"] = true
	him["studied"] = true
	# The top of a round, by itself.
	var queue: Array = combat.turn_queue.duplicate()
	var at: int = combat.turn
	var round_was: int = combat.round_number
	combat.turn = combat.turn_queue.size() - 1
	combat.set_next_combatant()
	ok(combat.round_number == round_was + 1, "a new round")
	ok(enfina.get("free_reaction_spent", false) and enfina.reaction_used, "brings her nothing back: it is not her turn yet")
	# And her own turn, begun as the fight begins it.
	var place: int = combat.turn_queue.find(combat.combatants.find(enfina))
	ok(place >= 0, "she has a place in the order")
	combat.turn = place - 1
	combat.current_combatant = combat.turn_queue[posmod(place - 1, combat.turn_queue.size())]
	combat.combatants[combat.current_combatant].alive = true
	await combat.advance_turn()
	await settle()
	ok(is_same(combat.get_current_combatant(), enfina), "her turn begins")
	ok(not enfina.reaction_used and not enfina.get("free_reaction_spent", false), "and both are hers again")
	combat.turn_queue = queue
	combat.turn = at
	log_line("")


## What the board, the prompt and the AI say agrees with it: her reach is drawn, and a counter warned of, for as long as the free one is left.
func what_is_shown():
	log_line("======== what is shown of it ========")
	fresh()
	var enfina := who("enfina")
	var him := striker()
	enfina["passives"] = [shared_passive("reads_the_form")]
	put(enfina, spot(4, 2))
	put(him, spot(5, 2))
	give_turn(him)
	var before: int = combat.find_triggering_reactions_along_path(him, [spot(5, 2), spot(6, 2)]).size()
	ok(before == 0 and not combat._can_react_as_they_leave(enfina, him), "her reaction spent, he may walk off")
	him["studied"] = true
	ok(combat._can_react(enfina, him) and combat._can_react_as_they_leave(enfina, him), "studied, he may not")
	ok(combat.find_triggering_reactions_along_path(him, [spot(5, 2), spot(6, 2)]).size() == 1, "and he knows it as he plans his way")
	ok(not combat._can_react(enfina, others()[0]) and not combat._can_react(enfina), "nobody else has it to fear")
	var fingerprint: String = combat.board_fingerprint(him)
	enfina["free_reaction_spent"] = true
	ok(fingerprint != combat.board_fingerprint(him), "spent, it is something a walk cannot be taken back past")
	ok(not combat._can_react(enfina, him), "and then he may walk")
	log_line("")


## Somebody shoved off their way by what their step set off goes on from where the shove put them, a tile at a time and each paid
## for: never straight back to the way they were on, over whatever lies between. The other side plans its way again from there; one
## of the player's stops, to be told where to go, with the rest of their walk still theirs.
func shoved_in_mid_walk():
	log_line("======== shoved off their way in mid-walk ========")
	var enfina := who("enfina")
	var him := striker()
	# Water that sweeps along whoever a melee blow lands on (River Flow): standard play, with no passive in it.
	fresh()
	answers_with(enfina, [])
	put(enfina, spot(5, 4))
	put(him, spot(5, 3))
	flood(who("alithia"), [spot(6, 3), spot(7, 2), spot(8, 1)])
	give_turn(him)
	controller.movement = 9
	var went := await walks(him, func(): await controller.ai_move(spot(12, 3)))
	ok(hits_on(him).size() == 1, "he is struck as he leaves her side", str(hits_on(him)))
	ok(went.slice(0, 3) == [Vector2i(5, 3), Vector2i(6, 3), Vector2i(8, 1)], "and the water takes him off his way", str(went))
	ok(went.size() > 3 and a_tile_at_a_time(went.slice(2)), "from where he walks on, a tile at a time", str(went))
	ok(him.position == spot(12, 3), "to where he was going", str(him.position - origin))
	# The step he was struck on, and one for each tile after the shove.
	ok(controller.movement == 9 - 1 - (went.size() - 3), "each step of it paid for", "%d left after %s" % [controller.movement, went])
	ok(him.sprite.position.distance_to(combat.sprite_point(him)) < 2.0, "and drawn where he is")
	# The same by Tremor, on an opportunity attack.
	fresh()
	answers_with(enfina, [path_passive("juggernaut", &"tremor_share")])
	put(enfina, spot(5, 4))
	put(him, spot(5, 3))
	give_turn(him)
	controller.movement = 9
	went = await walks(him, func(): await controller.ai_move(spot(12, 3)))
	ok(went.slice(0, 3) == [Vector2i(5, 3), Vector2i(6, 3), Vector2i(7, 2)] and a_tile_at_a_time(went.slice(2)) and him.position == spot(12, 3), "Tremor the same way", str(went))
	ok(controller.movement == 9 - 1 - (went.size() - 3), "each step of it paid for", "%d left after %s" % [controller.movement, went])
	# One of the player's: they stop where they were shoved to, and can walk on.
	fresh()
	var cyrus := who("cyrus")
	answers_with(him, [at_any_level(path_passive("juggernaut", &"tremor_share"))])
	put(him, spot(5, 4))
	put(cyrus, spot(5, 3))
	give_turn(cyrus)
	controller.movement = 9
	went = await walks(cyrus, func(): await clicks_to(spot(12, 3)))
	ok(went == [Vector2i(5, 3), Vector2i(6, 3), Vector2i(7, 2)], "Cyrus stops where the shove put him", str(went))
	ok(controller.movement == 8 and controller.is_idle(), "one step paid for, and the rest still his", "%d left" % controller.movement)
	went = await walks(cyrus, func(): await clicks_to(spot(12, 3)))
	ok(cyrus.position == spot(12, 3) and a_tile_at_a_time(went), "and he walks on from there", str(went))
	log_line("")


## Water of River Flow's on these tiles, laid by `by`.
func flood(by: Dictionary, tiles: Array):
	var skill: SkillDefinition = SkillDatabase.skills.river_flow
	for effect in skill.effects:
		if effect.type == EffectDefinition.EffectType.ZONE:
			combat.lay_zone(by, effect, tiles, skill)
			return


## The tiles `comb` is on, in field tiles and in turn, while `walk` goes on: looked at every frame.
func walks(comb: Dictionary, walk: Callable) -> Array:
	var went := [comb.position - origin]
	var look := func(): if went[-1] != comb.position - origin: went.append(comb.position - origin)
	get_tree().process_frame.connect(look)
	await walk.call()
	await settle()
	get_tree().process_frame.disconnect(look)
	return went


## A walk of the player's to `tile`, as a click gives it.
func clicks_to(tile: Vector2i):
	controller.find_path(tile)
	controller.move_player()
	await until(func(): return controller.is_idle(), 600)


## Whether each of these is beside the one before, straight or corner to corner, as a step is.
func a_tile_at_a_time(went: Array) -> bool:
	for i in range(1, went.size()):
		if maxi(absi(went[i].x - went[i - 1].x), absi(went[i].y - went[i - 1].y)) != 1:
			return false
	return true
