extends "res://FieldHarness.gd"
## A move in the middle of another (Combat section of that name): the action Keep Fighting gives before the blow that would fell
## somebody, an ally Fallen Friend takes out of a blow, a reaction, a readied move, a prepared Wind Shot, a caster stopped before the
## spell lands. Whatever the first move had worked out for itself is still its own afterwards, and the second one's is not the first's.
## Each is played through what really sets it off.

const TrialSpec := preload("res://combat/EnfinaTrial.gd")
const Trigger := SkillDefinition.Trigger

## Everything that hurt anybody since the last fresh(): {"on", "by", "amount", "element"}.
var hits: Array = []
var said: Array = []


func suite() -> String:
	return "interrupted"


func time_limit() -> float:
	return 240.0


func run_sections():
	await open_fight(64)
	combat.reaction_prompt = null
	combat.metric.connect(_note)
	combat.update_information.connect(func(line): said.append(line))
	if not lay_the_field():
		ok(false, "a field to stand on")
		return
	the_list()
	put_by_and_given_back()
	await the_way_that_was_picked()
	await still_raised()
	await the_cloud_is_still_held()
	await not_the_clouds_to_hold()
	await fallen_friend_under_a_cloud()
	await fallen_friend_answers_a_reaction()
	await nobody_caught()
	await no_longer_raised()
	await element_up_and_the_question()
	await what_the_prompt_says_of_a_raised_one()
	await stopped_before_it_lands()
	await the_gate_it_was_paid_through()
	await amplified_for_the_next_one()
	await no_deeper_than_it_goes()
	await a_grand_design_keeps_its_action()
	await a_use_is_a_use()
	await close_fight()


func _note(event: String, data: Dictionary):
	if event == "damage" and (data.amount > 0 or data.get("absorbed", 0) > 0):
		hits.append({"on": data.target.get("id", -1), "by": data.get("by", {}).get("id", -1), "amount": int(data.amount), "element": int(data.get("element", -1))})


func hits_on(comb: Dictionary) -> Array:
	return hits.filter(func(hit): return hit.on == comb.id)


func heard(words: String) -> bool:
	return said.any(func(line): return line.contains(words))


## Everybody on the bottom row again, whole, with nothing on them, nothing spent and nothing readied, and no techniques.
func fresh():
	combat.trial = null
	combat.zones.clear()
	combat.sync_zones()
	for comb in combat.combatants:
		if comb.has("object") or not comb.has("position") or not is_instance_valid(comb.get("sprite")) or comb.has("summoner"):
			comb.alive = false
			continue
		comb.alive = true
		for key in ["free_reaction_spent", "free_round", "reactions_spent", "readied", "reacting", "off_guard_turn", "struck_this_turn", "opened_on",
				"last_hurt", "tether", "element_upgraded_cast", "amplify", "looks_dead", "invisible", "invisible_gate", "temp_hp", "last_spell_element"]:
			comb.erase(key)
		comb.reaction_used = true
		comb.reactions_suppressed = false
		comb["studied"] = false
		comb["accuracy"] = 200
		comb["passives"] = []
		comb["resistances"] = {}
		comb.max_hp = 900
		if comb.has("spell_slots"):
			for gate in comb.spell_slots.size():
				comb.spell_slots[gate] = 9
	for called in Combat.WORKINGS:
		var plain = Combat.WORKINGS[called]
		combat.set(called, plain.duplicate() if plain is Array or plain is Dictionary else plain)
	bench()
	hits.clear()
	said.clear()


func striker() -> Dictionary:
	return who("barbarian")


func others() -> Array:
	return foes().filter(func(foe): return not is_same(foe, striker()))


func knows(comb: Dictionary, key: String):
	if not comb.skill_list.has(key):
		comb.skill_list = comb.skill_list.duplicate()
		comb.skill_list.append(key)
	if not comb.has("spell_slots") or comb.spell_slots.is_empty():
		comb["spell_slots"] = [9, 9, 9, 9, 9, 9, 9, 9, 9, 9, 9]
	for gate in comb.spell_slots.size():
		comb.spell_slots[gate] = 9


## Nobody holds against `comb`'s contests.
func wins_against(comb: Dictionary, others_: Array):
	for other in others_:
		for key in ["physical", "mindfulness", "intellect", "self_stat"]:
			other.stats[key] = 1
	comb["resistances"] = {}


func condition_on(comb: Dictionary, key: String) -> Dictionary:
	for entry in comb.get("status_effects", []):
		if entry.get("condition") != null and entry.condition.resource_path.get_file().get_basename() == key:
			return entry
	return {}


func raise(comb: Dictionary):
	comb.status_effects.append({"stat": "element_up", "duration": 3, "ends_at_start": false, "source_name": comb.name})


## The techniques on, Enfina able to answer, and Keep Fighting taking the action whose words hold each of `words`.
var offered: Array = []
var taken := ""
func keeps_fighting(words: Array):
	combat.trial = TrialSpec.new(combat, {"equipped": TrialSpec.DEFAULTS.duplicate(), "points": TrialSpec.POINTS, "arena": true, "editing": false})
	offered.clear()
	taken = ""
	combat.trial.choices = func(_title, labels):
		offered.append_array(labels)
		for i in labels.size():
			if labels[i].begins_with(words[0]) and words.all(func(word): return word in labels[i]):
				taken = labels[i]
				return i
		return -1
	who("enfina").reaction_used = false


func acts(comb: Dictionary, key: String, at: Vector2i):
	give_turn(comb)
	await combat.use_skill(key, comb, at, false)
	await settle()


## Every working _use_skill sets for itself is on the list that is put by, or named here with why it need not be. A new one has to be
## put on one or the other.
func the_list():
	log_line("======== the list of what a move keeps ========")
	var not_a_moves := {
		"_areas_shown_by": "what the other side has learned, for good",
		"_studied_tiles": "what has been studied, for good",
		"last_player_skill_used": "what a Mimic copies next, whoever it was made by last",
	}
	var source := FileAccess.get_file_as_string("res://combat/Combat.gd")
	var from := source.find("\nfunc _use_skill(")
	var body := source.substr(from, source.find("\nfunc ", from + 10) - from)
	var sets := RegEx.create_from_string("(?m)^\\t+([a-z_]+)(?:\\[[^\\]]*\\])? = ")
	var forgotten := []
	var listed: Dictionary = Combat.WORKINGS
	for found in sets.search_all(body):
		var called := found.get_string(1)
		if called in combat and not listed.has(called) and not not_a_moves.has(called) and not forgotten.has(called):
			forgotten.append(called)
	ok(from > 0 and body.length() > 10000, "all of a move is read", "%d letters" % body.length())
	ok(forgotten.is_empty(), "everything it sets for itself is on the list", str(forgotten))
	var unknown := listed.keys().filter(func(called): return not called in combat)
	ok(unknown.is_empty(), "and nothing on the list has gone from the fight", str(unknown))
	log_line("")


## Put by, each is as it is with no move under way; given back, each is what it was, whatever was done to it meanwhile.
func put_by_and_given_back():
	log_line("======== put by, and given back ========")
	fresh()
	var prometheus := who("prometheus")
	var him := striker()
	var first := {"_landing_at": spot(1, 1), "_wall_ends_at": spot(2, 1), "_beckoned_to": spot(3, 1), "_placing_at": spot(4, 1), "_aimed_tile": spot(5, 1),
		"_grazing": true, "_dealt_now": 41, "_steal_from": "belt", "_order_given": 2, "_way_given": Vector2i.UP, "_element_given": Damage.Type.WATER,
		"_casting_gate": 5, "aim_choice": 7}
	for called in first:
		combat.set(called, first[called])
	var zone := {"name": "a zone"}
	combat._zones_now = [zone]
	combat._summoned_now = [him]
	var held := {"stat": "condition", "condition": load("res://data/conditions/burn.tres"), "duration": 3, "source_id": prometheus.id}
	him.status_effects = [held]
	combat._carried_before = [[him, []]]
	prometheus["element_upgraded_cast"] = true
	prometheus["amplify"] = 2
	prometheus["action_back"] = true
	him["reacting"] = true
	var kept: Dictionary = combat._put_by()
	var stale := first.keys().filter(func(called): return combat.get(called) == first[called])
	ok(stale.is_empty() and combat._zones_now.is_empty() and combat._summoned_now.is_empty() and combat._carried_before.is_empty(), "all of it is put by", str(stale))
	ok(not prometheus.has("element_upgraded_cast") and not prometheus.has("amplify") and not prometheus.has("action_back") and not him.has("reacting"), "and what it keeps on whoever makes it")
	for called in first:
		combat.set(called, Combat.WORKINGS[called])
	combat._zones_now.append({"name": "another's"})
	prometheus["element_upgraded_cast"] = false
	prometheus["amplify"] = 0
	him["tremor_struck"] = [1]
	var meanwhile := {"stat": "condition", "condition": load("res://data/conditions/poisoned.tres"), "duration": 3, "source_id": prometheus.id}
	him.status_effects.append(meanwhile)
	combat._take_up_again(kept)
	var lost := first.keys().filter(func(called): return combat.get(called) != first[called])
	ok(lost.is_empty() and combat._zones_now == [zone] and combat._summoned_now.size() == 1, "all of it is given back", str(lost))
	ok(prometheus.get("element_upgraded_cast", false) and prometheus.get("amplify", 0) == 2 and prometheus.get("action_back", false) and him.get("reacting", false) and not him.has("tremor_struck"),
		"on whoever makes it too, and nothing of the other's is left on them")
	var before: Array = combat._carried_before[0][1] if not combat._carried_before.is_empty() else []
	ok(before.any(func(entry): return is_same(entry, meanwhile)) and not before.any(func(entry): return is_same(entry, held)),
		"what was put on somebody meanwhile counts as there before, and what the first had put on them does not")
	ok(Combat.WORKINGS["_zones_now"].is_empty() and Combat.WORKINGS["_carried_before"].is_empty(), "the list itself is as it was")
	fresh()
	log_line("")


## Prometheus's Gust Blast, raised, at Cyrus, whom it would fell: the way he is to be driven was picked, and an action of somebody's in
## the middle does not lose it.
func gust_at_cyrus(words: Array):
	fresh()
	var prometheus := who("prometheus")
	var cyrus := who("cyrus")
	var enfina := who("enfina")
	Campaign.set_party(PARTY, 64)
	for key in ["prometheus", "cyrus"]:
		Campaign.give_item(key, "potent_cure_potion")
	knows(prometheus, "gust_blast")
	put(prometheus, spot(4, 3))
	put(cyrus, spot(6, 3))
	put(enfina, spot(6, 4))
	wins_against(prometheus, [cyrus])
	raise(prometheus)
	keeps_fighting(words)
	cyrus.hp = combat.predict_hit(prometheus, cyrus, SkillDatabase.skills.gust_blast).damage
	var answers := PicksUp.new()
	combat.reaction_prompt = answers
	await acts(prometheus, "gust_blast", cyrus.position)
	combat.reaction_prompt = null
	answers.free()


class PicksUp extends ReactionPrompt:
	func pick(_title: String, _detail: String, labels: Array, _whose: Dictionary = {}) -> int:
		return labels.find("Up")


func the_way_that_was_picked():
	log_line("======== the way that was picked, with an action in the middle ========")
	await gust_at_cyrus(["never"])
	ok(not who("cyrus").alive, "with nobody acting, it fells him", str(offered.size()))
	await gust_at_cyrus(["Cyrus", "Cure Potion"])
	var cyrus := who("cyrus")
	ok(taken != "" and cyrus.alive, "his potion saves him", "%s, %d left" % [taken, cyrus.hp])
	ok(cyrus.position == spot(9, 3), "the gust still throws him three tiles from its caster", str(cyrus.position - origin))
	ok(condition_on(cyrus, "buffeted").get("way", Vector2i.ZERO) == Vector2i.UP, "and he is to be driven the way that was picked",
		"%s, %s" % [condition_on(cyrus, "buffeted").get("way"), cyrus.status_effects.size()])
	log_line("")


## The same with Prometheus's own potion: his cast is still raised after it.
func still_raised():
	log_line("======== still raised, though he acted himself in the middle ========")
	await gust_at_cyrus(["Prometheus", "Cure Potion"])
	var cyrus := who("cyrus")
	ok(taken != "" and cyrus.alive, "Prometheus's potion saves Cyrus", "%s, %d left" % [taken, cyrus.hp])
	ok(not condition_on(cyrus, "buffeted").is_empty() and condition_on(cyrus, "windswept").is_empty(), "what the gust leaves on him is still the raised one",
		str(cyrus.status_effects.map(func(entry): return entry.condition.display_name if entry.get("condition") != null else entry.get("stat"))))
	ok(condition_on(cyrus, "buffeted").get("way", Vector2i.ZERO) == Vector2i.UP, "driven the way that was picked")
	log_line("")


## A Storm Cloud of the other side's (a Mimic's, who copied it) that would fell Cyrus.
func cloud_over_cyrus(words: Array) -> Dictionary:
	fresh()
	var him := striker()
	var cyrus := who("cyrus")
	Campaign.set_party(PARTY, 64)
	Campaign.give_item("cyrus", "potent_cure_potion")
	knows(him, "storm_cloud")
	put(him, spot(12, 3))
	put(cyrus, spot(6, 3))
	put(who("enfina"), spot(6, 5))
	if not words.is_empty():
		keeps_fighting(words)
	cyrus.hp = combat.predict_hit(him, cyrus, SkillDatabase.skills.storm_cloud).damage
	await acts(him, "storm_cloud", cyrus.position)
	return him


func the_cloud_is_still_held():
	log_line("======== a cloud still held on its tether ========")
	var him := await cloud_over_cyrus(["Cyrus", "Cure Potion"])
	var cyrus := who("cyrus")
	ok(taken != "" and cyrus.alive, "his potion saves him from the lightning", "%s, %d left" % [taken, cyrus.hp])
	ok(combat.zones.size() == 1 and him.has("tether"), "the cloud lies there, and there is a tether", "%d, %s" % [combat.zones.size(), him.has("tether")])
	ok(combat.zones.size() == 1 and him.has("tether") and combat.zones[0].get("tether_of", -1) == him.tether.id, "that holds it")
	combat.snap_tether(him, "a test")
	ok(combat.zones.is_empty(), "and it goes with the tether")
	log_line("")


## What the action in the middle put on somebody is its own: the cloud's tether going does not take it off.
func not_the_clouds_to_hold():
	log_line("======== what the action in the middle leaves is its own ========")
	knows(who("cyrus"), "poison_dart")
	wins_against(who("cyrus"), [striker()])
	var him := await cloud_over_cyrus(["Cyrus", "Poison Dart", striker().name])
	var poison := condition_on(him, "poisoned")
	ok(taken != "" and not poison.is_empty(), "Cyrus's last act is a dart, and it poisons whoever cast the cloud", "%s, %s" % [taken, offered.slice(0, 6)])
	ok(him.has("tether") and not poison.has("tether_of"), "the poison is not on the cloud's tether", str(poison.get("tether_of", "none")))
	combat.snap_tether(him, "a test")
	ok(not condition_on(him, "poisoned").is_empty(), "so it stays when the tether goes")
	log_line("")


## Fallen Friend takes an ally out of a blow that is itself tethered: her tether holds them, the other holds its cloud.
func fallen_friend_under_a_cloud():
	log_line("======== Fallen Friend under a cloud ========")
	fresh()
	var alithia := who("alithia")
	knows(alithia, "fallen_friend")
	alithia.reaction_used = false
	put(alithia, spot(1, 3))
	var him := striker()
	var cyrus := who("cyrus")
	knows(him, "storm_cloud")
	put(him, spot(12, 3))
	put(cyrus, spot(6, 3))
	cyrus.hp = 5
	await acts(him, "storm_cloud", cyrus.position)
	var down := condition_on(cyrus, "looks_dead")
	if down.is_empty():
		for entry in cyrus.status_effects:
			if entry.get("condition") != null and entry.condition.looks_dead:
				down = entry
	ok(cyrus.alive and cyrus.get("looks_dead", false) and not down.is_empty(), "he goes down looking dead", str(said.slice(-6)))
	ok(alithia.has("tether") and down.get("tether_of", -1) == alithia.tether.id, "held by Alithia's tether", str(alithia.get("tether", {}).get("name", "none")))
	ok(him.has("tether") and combat.zones.size() == 1 and combat.zones[0].get("tether_of", -1) == him.tether.id, "and the cloud by the other's")
	combat.snap_tether(him, "a test")
	ok(cyrus.get("looks_dead", false) and alithia.has("tether"), "the cloud going, he still looks dead and she still holds him")
	combat.snap_tether(alithia, "a test")
	ok(condition_on(cyrus, "looks_dead").is_empty() and not cyrus.status_effects.any(func(entry): return entry.get("condition") != null and entry.condition.looks_dead), "until she lets go")
	log_line("")


## The same where the blow is itself a reaction, a readied tethered spell of the other side's.
func fallen_friend_answers_a_reaction():
	log_line("======== Fallen Friend in the middle of a readied move ========")
	fresh()
	var alithia := who("alithia")
	knows(alithia, "fallen_friend")
	alithia.reaction_used = false
	put(alithia, spot(1, 3))
	var him := striker()
	var cyrus := who("cyrus")
	knows(him, "storm_cloud")
	put(him, spot(16, 3))
	give_turn(him)
	him.reaction_used = false
	ok(combat.ready_action(him, "storm_cloud", Trigger.ENTERS_REACH), "a Storm Cloud, readied", str(said.slice(-1)))
	cyrus.hp = 5
	give_turn(cyrus)
	put(cyrus, spot(3, 3))
	put(cyrus, spot(4, 3))
	await combat.check_reactive_skills(cyrus, spot(3, 3), spot(4, 3))
	await settle()
	ok(not him.has("readied") and cyrus.alive and cyrus.get("looks_dead", false), "it goes off at him, and he goes down looking dead", str(said.slice(-5)))
	ok(alithia.has("tether") and him.has("tether"), "each holds a tether", "%s, %s" % [alithia.has("tether"), him.has("tether")])
	combat.snap_tether(him, "a test")
	ok(cyrus.get("looks_dead", false) and alithia.has("tether"), "and hers is hers")
	log_line("")


## A tethered spell that takes hold of nobody does nothing to what other tethers hold, its caster's own old one either.
func nobody_caught():
	log_line("======== a tethered spell that catches nobody ========")
	fresh()
	var alithia := who("alithia")
	var him := striker()
	var other: Dictionary = others()[0]
	knows(alithia, "sleep")
	knows(other, "sleep")
	wins_against(alithia, [him])
	put(alithia, spot(1, 1))
	put(him, spot(5, 1))
	await acts(alithia, "sleep", him.position)
	var asleep := func() -> bool: return not condition_on(him, "stunned").is_empty() and alithia.has("tether")
	ok(asleep.call(), "Alithia puts him to sleep", str(said.slice(-3)))
	put(other, spot(17, 1))
	await acts(other, "sleep", spot(13, 1))
	ok(heard("hit nothing"), "another's Sleep comes down on empty ground", str(said.slice(-2)))
	ok(asleep.call(), "he sleeps on")
	await acts(alithia, "sleep", spot(9, 1))
	ok(asleep.call(), "and Alithia's own next one, on empty ground, does not wake him either", str(said.slice(-2)))
	log_line("")


## A cast is raised while it lands and no longer: what its caster answers with afterwards is as it is written.
func no_longer_raised():
	log_line("======== a raised cast, and what comes after it ========")
	var prometheus := who("prometheus")
	var him := striker()
	var other: Dictionary = others()[0]
	for readied in [true, false]:
		fresh()
		knows(prometheus, "fire_blast")
		put(prometheus, spot(4, 3))
		put(other, spot(10, 3))
		raise(prometheus)
		await acts(prometheus, "fire_blast", other.position)
		ok(hits_on(other).size() == 1 and hits_on(other)[0].element == Damage.Type.PLASMA, "his Fire Blast lands as plasma", str(hits_on(other)))
		ok(not combat.has_element_upgrade(prometheus) and not prometheus.get("element_upgraded_cast", false), "the charge is gone, and so is the raising", str(prometheus.get("element_upgraded_cast")))
		give_turn(prometheus)
		prometheus.reaction_used = false
		if readied:
			ok(combat.ready_action(prometheus, "fire_burst", Trigger.CASTS), "he readies a Fire Burst", str(said.slice(-1)))
			knows(him, "silence")
			# On his side of the other: somebody in the way is cover.
			put(him, spot(8, 3))
			await acts(him, "silence", spot(16, 3))
		else:
			put(him, prometheus.position + Vector2i(2, 0))
			give_turn(him)
			await combat.use_reactive_skill("fire_burst", prometheus, him, him.position, "a test")
		await settle()
		ok(hits_on(him).size() == 1 and hits_on(him)[0].element == Damage.Type.FIRE, "what he answers with is fire, %s" % ("readied" if readied else "as a reaction"),
			"%s %s" % [hits_on(him), said.slice(-5)])
		ok(condition_on(him, "ionized").is_empty(), "and leaves nothing raised")
	# A raised cast in the middle of landing, and another's reaction to it: each is its own.
	fresh()
	knows(prometheus, "fire_blast")
	put(prometheus, spot(4, 3))
	put(other, spot(10, 3))
	raise(prometheus)
	var raised := []
	var listen := func(event, data):
		if event == "damage":
			raised.append(prometheus.get("element_upgraded_cast", false))
	combat.metric.connect(listen)
	await acts(prometheus, "fire_blast", other.position)
	combat.metric.disconnect(listen)
	ok(raised == [true], "and while it lands it is raised", str(raised))
	log_line("")


## With an Element Up still held: a reaction and a readied move neither use it up nor are raised by it, and the question says so.
func element_up_and_the_question():
	log_line("======== an Element Up held, and what a reaction says it will do ========")
	var prometheus := who("prometheus")
	var him := striker()
	var burst: SkillDefinition = SkillDatabase.skills.fire_burst
	fresh()
	put(prometheus, spot(4, 3))
	put(him, spot(6, 3))
	raise(prometheus)
	him["resistances"] = {Damage.Type.FIRE: 50, Damage.Type.PLASMA: -50}
	prometheus.reaction_used = false
	var words := ReactionPrompt.forecast(combat, prometheus, him, burst)
	give_turn(him)
	await combat.use_reactive_skill("fire_burst", prometheus, him, him.position, "a test")
	await settle()
	ok(hits_on(him).size() == 1 and hits_on(him)[0].element == Damage.Type.FIRE, "it lands as fire", str(hits_on(him)))
	ok(combat.has_element_upgrade(prometheus), "and the charge is still his")
	ok(hits_on(him).size() == 1 and words.begins_with("%d damage" % hits_on(him)[0].amount), "as the question said it would", "%s, %s" % [words, hits_on(him)])
	ok(not prometheus.has("reacting"), "and asking leaves nothing on him")
	log_line("")


## The prompt of a raised cast reckons all of it raised, as it lands: Elemental Affinity asks what they are weak to.
func what_the_prompt_says_of_a_raised_one():
	log_line("======== what the prompt says of a raised cast ========")
	var prometheus := who("prometheus")
	var him := striker()
	var blast: SkillDefinition = SkillDatabase.skills.fire_blast
	for weak in [Damage.Type.PLASMA, Damage.Type.FIRE]:
		fresh()
		knows(prometheus, "fire_blast")
		prometheus["passives"] = [load("res://data/passives/elemental_affinity.tres")]
		put(prometheus, spot(4, 3))
		put(him, spot(8, 3))
		him["resistances"] = {weak: -50}
		raise(prometheus)
		var told: int = combat.predict_hit(prometheus, him, blast).damage
		ok(not prometheus.get("element_upgraded_cast", false), "asking raises nothing")
		await acts(prometheus, "fire_blast", him.position)
		ok(hits_on(him).size() == 1 and hits_on(him)[0].amount == told, "weak to %s: it does what the prompt said" % Damage.type_name(weak).to_lower(), "%d said, %s" % [told, hits_on(him)])
	log_line("")


## Stopped before it lands, nothing of it lands: no ground laid, nobody called up, nothing burnt, no tether.
func stopped_before_it_lands():
	log_line("======== a caster stopped before it lands ========")
	var enfina := who("enfina")
	var him := striker()
	for key in ["fire_blast", "storm_cloud", "silence", "kindled_hound", "wall_of_stone"]:
		fresh()
		knows(enfina, "stunning_blow")
		enfina.erase("uses")
		knows(him, key)
		put(enfina, spot(8, 3))
		put(him, spot(9, 3))
		give_turn(enfina)
		enfina.reaction_used = false
		ok(combat.ready_action(enfina, "stunning_blow", Trigger.CASTS), "Enfina readies a Stunning Blow for when he casts", str(said.slice(-1)))
		var there: int = combat.combatants.size()
		await acts(him, key, spot(13, 3))
		var name_of: String = SkillDatabase.skills[key].name
		ok(not enfina.has("readied") and combat.has_restriction(him, "skips_turn") and heard("is stopped before %s lands" % name_of), "%s: he is stopped before it lands" % name_of, str(said.slice(-4)))
		ok(combat.zones.is_empty() and combat.combatants.size() == there and not him.has("tether"), "so there is nothing on the ground and nobody called up",
			"%d zones, %d more, tether %s" % [combat.zones.size(), combat.combatants.size() - there, him.has("tether")])
		ok(not heard("hit nothing"), "and it is not said to have hit nothing")
	log_line("")


## A spell readied or reacted with through a deeper gate, its own being spent, leaves what that gate leaves, as on a turn.
func the_gate_it_was_paid_through():
	log_line("======== the gate it was paid through ========")
	var alithia := who("alithia")
	var him := striker()
	var own: int = SkillDatabase.skills.sleep.spell_slot_level
	var deeper: int = own + 1
	for readied in [false, true]:
		fresh()
		knows(alithia, "sleep")
		wins_against(alithia, [him])
		alithia.spell_slots[own] = 0
		put(alithia, spot(4, 3))
		put(him, spot(8, 3))
		if readied:
			give_turn(alithia)
			alithia.reaction_used = false
			ok(combat.ready_action(alithia, "sleep", Trigger.ENTERS_REACH), "she readies Sleep through a deeper gate", str(said.slice(-2)))
			var reach: int = combat.effective_max_range(alithia, SkillDatabase.skills.sleep)
			give_turn(him)
			put(him, alithia.position + Vector2i(reach, 0))
			await combat.check_reactive_skills(him, alithia.position + Vector2i(reach + 1, 0), him.position)
			await settle()
		else:
			await acts(alithia, "sleep", him.position)
		ok(alithia.spell_slots[deeper] == 8 and condition_on(him, "stunned").get("spell_gate", -1) == deeper,
			"%s: it came through the gate that was paid" % ("readied" if readied else "on her turn"), "gate %s, %s" % [condition_on(him, "stunned").get("spell_gate", "none"), alithia.spell_slots])
	# And a reaction of hers: Fallen Friend, with nothing left through its own gate.
	fresh()
	var cyrus := who("cyrus")
	var friends: int = SkillDatabase.skills.fallen_friend.spell_slot_level
	knows(alithia, "fallen_friend")
	alithia.spell_slots[friends] = 0
	alithia.reaction_used = false
	knows(him, "storm_cloud")
	put(alithia, spot(1, 3))
	put(cyrus, spot(6, 3))
	put(him, spot(12, 3))
	cyrus.hp = 5
	await acts(him, "storm_cloud", cyrus.position)
	var looks: Array = cyrus.status_effects.filter(func(entry): return entry.get("condition") != null and entry.condition.looks_dead)
	ok(alithia.spell_slots[friends + 1] == 8 and looks.size() == 1 and looks[0].get("spell_gate", -1) == friends + 1, "a reaction too: it came through the gate that was paid",
		"gate %s, %s" % [looks[0].get("spell_gate", "none") if not looks.is_empty() else "nothing on him", alithia.spell_slots])
	log_line("")


func overcharged(comb: Dictionary) -> Array:
	return load("res://data/subclasses/elemental_conductor.tres").passives.filter(func(passive): return passive.amplifies_spells)


## An amplification chosen for his next cast is for that one: a spell he had readied goes off meanwhile as it is, and the choice waits.
func amplified_for_the_next_one():
	log_line("======== an amplification waiting for its cast ========")
	var prometheus := who("prometheus")
	var him := striker()
	var blast: SkillDefinition = SkillDatabase.skills.fire_blast
	fresh()
	knows(prometheus, "fire_blast")
	knows(him, "silence")
	prometheus["passives"] = overcharged(prometheus)
	put(prometheus, spot(4, 3))
	put(him, spot(8, 3))
	var plain: int = combat.predict_hit(prometheus, him, blast).damage
	prometheus.reaction_used = false
	give_turn(prometheus)
	ok(combat.ready_action(prometheus, "fire_blast", Trigger.CASTS), "he readies a Fire Blast", str(said.slice(-1)))
	prometheus["amplify"] = 1
	ok(combat.predict_hit(prometheus, him, blast).damage > plain, "and chooses to amplify the next", "%d, plain %d" % [combat.predict_hit(prometheus, him, blast).damage, plain])
	var words := ReactionPrompt.forecast(combat, prometheus, him, blast)
	ok(("%d damage" % plain) in words, "what he readied is told as it is", words)
	await acts(him, "silence", spot(16, 3))
	ok(hits_on(him).size() == 1 and hits_on(him)[0].amount == plain, "and does what was told", str(hits_on(him)))
	ok(prometheus.get("amplify", 0) == 1, "the choice still his to use", str(prometheus.get("amplify", 0)))
	log_line("")


## Amplified, a spell does what the prompt said it would: no deeper than amplifying goes, and not at all with nothing to pay for it.
func no_deeper_than_it_goes():
	log_line("======== an amplified spell does what the prompt said ========")
	var prometheus := who("prometheus")
	var him := striker()
	for case in [["fire_blast", 1, true], ["fire_blast", 2, true], ["gust_blast", 1, true], ["gust_blast", 2, true], ["wildfire", 1, true], ["fire_blast", 2, false]]:
		fresh()
		var spell: SkillDefinition = SkillDatabase.skills[case[0]]
		knows(prometheus, case[0])
		wins_against(prometheus, [him])
		prometheus["passives"] = overcharged(prometheus)
		prometheus["free_amplifies_used"] = 0 if case[2] else 9
		put(prometheus, spot(2, 3))
		put(him, spot(10, 3))
		if not case[2]:
			# Neither a free one nor a deeper gate: only the spell's own.
			for gate in prometheus.spell_slots.size():
				prometheus.spell_slots[gate] = 9 if gate == spell.spell_slot_level else 0
		prometheus["amplify"] = case[1]
		var told: int = combat.predict_hit(prometheus, him, spell).damage
		await acts(prometheus, case[0], him.position)
		ok(hits_on(him).size() >= 1 and hits_on(him)[0].amount == told, "%s, %d deeper asked for%s" % [spell.name, case[1], "" if case[2] else " with nothing to pay for it"],
			"%d said, %s" % [told, hits_on(him)])
		ok(prometheus.get("amplify", 0) == 0, "and it is spent")
	who("prometheus").erase("free_amplifies_used")
	log_line("")


## An action given is no part of his turn: what a Grand Design gives back is still to come, on the first he casts of his own.
func a_grand_design_keeps_its_action():
	log_line("======== Grand Design, and an action given in the middle ========")
	var prometheus := who("prometheus")
	var him := striker()
	var cyrus := who("cyrus")
	fresh()
	knows(prometheus, "fire_blast")
	knows(him, "storm_cloud")
	put(prometheus, spot(8, 5))
	put(him, spot(12, 3))
	put(cyrus, spot(6, 3))
	put(who("enfina"), spot(6, 5))
	prometheus.erase("designed")
	prometheus.status_effects.append({"stat": "condition", "condition": load("res://data/conditions/grand_design.tres"), "duration": 9, "source_name": "test"})
	keeps_fighting(["Prometheus", "Fire Blast", him.name])
	cyrus.hp = combat.predict_hit(him, cyrus, SkillDatabase.skills.storm_cloud).damage
	await acts(him, "storm_cloud", cyrus.position)
	ok(taken != "" and hits_on(him).size() == 1, "Prometheus is given a Fire Blast", "%s, %s" % [taken, offered.slice(0, 4)])
	combat.trial = null
	await acts(prometheus, "fire_blast", him.position)
	ok(not prometheus.skill_used_this_turn, "and the first he casts on his own turn still leaves him his action")
	await acts(prometheus, "fire_blast", him.position)
	ok(prometheus.skill_used_this_turn, "the next does not")
	prometheus.erase("designed")
	log_line("")


## What can be used only so often a short rest is used as it is readied, as its gate is spent then: not again and again.
func a_use_is_a_use():
	log_line("======== so many uses a short rest, readied ========")
	var enfina := who("enfina")
	var him := striker()
	var blow: SkillDefinition = SkillDatabase.skills.stunning_blow
	fresh()
	knows(enfina, "stunning_blow")
	knows(him, "silence")
	enfina.erase("uses")
	put(enfina, spot(8, 3))
	put(him, spot(9, 3))
	var most: int = combat.uses_a_rest(enfina, blow)
	for i in most:
		give_turn(enfina)
		enfina.erase("readied")
		ok(combat.ready_action(enfina, "stunning_blow", Trigger.CASTS) and combat.uses_left(enfina, blow) == most - i - 1, "readied %d of %d" % [i + 1, most],
			"%d left" % combat.uses_left(enfina, blow))
	give_turn(enfina)
	var last: Dictionary = enfina.readied
	enfina.erase("readied")
	var again: String = combat.ready_refusal(enfina, "stunning_blow", Trigger.CASTS, Combat.NO_AREA)
	ok(again == combat.refusal_for(enfina, blow, him.position) and "until a short rest" in again, "and no more, as on her turn", again)
	enfina["readied"] = last
	enfina.reaction_used = false
	await acts(him, "silence", spot(13, 3))
	ok(not enfina.has("readied") and combat.uses_left(enfina, blow) == 0 and combat.has_restriction(him, "skips_turn"), "the one she had readied goes off, and is not counted again",
		"%s, %s" % [enfina.get("uses"), said.slice(-3)])
	enfina.erase("uses")
	log_line("")
