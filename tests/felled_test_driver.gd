extends "res://FieldHarness.gd"
## Somebody felled in the middle of their own turn: it is handed on once (Combat "Felled on their own turn"; found 2026-12-19). Handed
## on twice, two turns ran side by side from then on: whoever was next lost theirs, and a fight played again from its seed no longer
## came out the same. Not handed on at all, the fight stood still on somebody who was down.
##
## Each sort of creature the AI plays, felled on a step of its own walk by ground that hurts and by a trap that bursts; by what
## answers its blow; breaking and running; with what it knows taking its turn over. One of the party under orders, confused, deceived,
## terrified or off to see what a noise was; walking by the player's own hand; felled by what answers a spell of theirs, by what
## answers a declared move as it lands, or by the answer to the blow that opens the fight. And a summon, in its moment of its
## summoner's turn. Then one who is up again before everything between has finished: their new turn is not ended with the old one.

## Whoever the AI plays, by how each goes about its turn.
const SORTS := ["barbarian", "ranger", "sorcerer", "priest", "bomber", "mimic", "alchemist", "summoner", "glutton"]
const LEVEL := 14

## Whoever has been given a turn since it was last emptied, by name.
var _turns: Array = []
var enfina: Dictionary
var cyrus: Dictionary
var prometheus: Dictionary
var alithia: Dictionary
## Another of the other side, so that the fight goes on without whoever falls.
var striker: Dictionary
## What fells people here: a step onto it, or a trap gone off under them.
var _hurting: SkillDefinition
var _bursting: SkillDefinition
var _prompt = null


func suite() -> String:
	return "felled"


func time_limit() -> float:
	return 280.0


func run_sections():
	await open_fight()
	if not lay_the_field():
		ok(false, "open ground to fall on")
		await close_fight()
		return
	enfina = who("enfina")
	cyrus = who("cyrus")
	prometheus = who("prometheus")
	alithia = who("alithia")
	striker = who("barbarian")
	for foe in foes():
		if not is_same(foe, striker):
			retire(foe)
	_make_what_fells()
	# Answers are taken without asking anybody.
	_prompt = combat.reaction_prompt
	combat.reaction_prompt = null
	combat.turn_advanced.connect(_begun)
	await on_a_step()
	await into_a_trap()
	await by_an_answer()
	await running()
	await by_what_it_knows()
	await turns_played_for_them()
	await the_players_own()
	await by_an_answer_to_a_spell()
	await as_it_lands()
	await as_the_fight_opens()
	await a_summon()
	await up_again()
	combat.turn_advanced.disconnect(_begun)
	combat.reaction_prompt = _prompt
	await close_fight()


func _begun(comb: Dictionary):
	_turns.append(comb.get("name", "nobody"))


func _make_what_fells():
	var ground := EffectDefinition.new()
	ground.type = EffectDefinition.EffectType.ZONE
	ground.zone_turns = 20
	ground.zone_turn_damage = 4.0
	ground.zone_hurts_each_step = true
	ground.zone_unseen = true
	_hurting = SkillDefinition.new()
	_hurting.name = "Hurting Ground"
	_hurting.effects.append(ground)
	for key in SkillDatabase.skills:
		var skill: SkillDefinition = SkillDatabase.skills[key]
		if skill.deals_damage and skill.damage_effect() != null and not skill is ItemDefinition and skill.aoe_radius == 0 and skill.melee:
			_bursting = skill
			break


func retire(comb: Dictionary):
	var index: int = combat.combatants.find(comb)
	comb.alive = false
	comb["taken"] = "fled"
	combat.groups[comb.side].erase(index)
	comb.position = Vector2i(-500, -500)
	if comb.get("sprite") != null and is_instance_valid(comb.sprite):
		comb.sprite.position = combat.sprite_point(comb)
	controller.refresh_occupancy()


## One of the other side, of `key`, on `tile`, with a single point of health and nobody to tell it anything.
func make(key: String, tile: Vector2i) -> Dictionary:
	var spawn := SpawnDefinition.new()
	spawn.level = LEVEL
	var comb: Dictionary = combat.create_combatant(CombatantDatabase.combatants[key], key, "", spawn)
	combat.add_combatant(comb, 1, tile)
	comb["ai_knows"] = 0
	comb.reaction_used = true
	controller.refresh_occupancy()
	return comb


## The field as each try begins: nothing on it, the party and the Striker along its bottom row and whole, the order `order`.
func set_out(order: Array):
	combat.zones.clear()
	combat.traps.clear()
	combat.combat_over = false
	combat.last_player_skill_used = "greatsword_attack"
	for comb in [enfina, cyrus, prometheus, alithia, striker]:
		if not comb.alive:
			comb.alive = true
			comb.erase("taken")
			var index: int = combat.combatants.find(comb)
			if not combat.groups[comb.side].has(index):
				combat.groups[comb.side].append(index)
	bench()
	for comb in [enfina, cyrus, prometheus, alithia, striker]:
		comb.hp = 900
		comb.reaction_used = true
		comb.erase("readied")
		comb.erase("fleeing")
	combat.turn_queue.assign(order.map(func(comb): return combat.combatants.find(comb)))
	combat._base_queue.assign(combat.turn_queue)
	combat.turn = 0
	for comb in order:
		comb.turn_taken = false
	give_turn(order[0])
	_turns.clear()


## Every tile round `comb`, `out` tiles out at the most.
func round_about(comb: Dictionary, out: int = 1) -> Array:
	var tiles := []
	var covered: Rect2i = combat.rect_of(comb)
	for x in range(covered.position.x - out, covered.end.x + out):
		for y in range(covered.position.y - out, covered.end.y + out):
			if not covered.has_point(Vector2i(x, y)):
				tiles.append(Vector2i(x, y))
	return tiles


## `tiles` made ground of `by`'s that fells whoever of the other side steps on it, and that nobody can see.
func hurting_ground(by: Dictionary, tiles: Array):
	by.stats.physical = maxi(by.stats.physical, 60)
	combat.lay_zone(by, _hurting.effects[0], tiles, _hurting)


## A trap of `by`'s on each of `tiles`, that holds nobody and bursts.
func bursting_traps(by: Dictionary, tiles: Array):
	for tile in tiles:
		combat.traps.append({"tile": tile, "owner_id": by.id, "side": by.side, "holds": null, "burst": 6.0, "burst_radius": 0, "skill": _bursting})


## `play`s a turn of `walker`'s in which they are felled, and then the turn should be `next`'s, handed on once.
func tried(label: String, walker: Dictionary, next: Dictionary, play: Callable, before: Array = []):
	walker.hp = 1
	await play.call()
	# One turn too many comes at once, and one that never comes has had long enough.
	await until(func(): return _turns.size() > before.size() + 1, 1.2)
	ok(not walker.alive, "%s felled in the middle of the turn" % label, "" if not walker.alive else "still up, %d health, on %s" % [walker.hp, walker.position])
	var wanted: Array = before + [next.name]
	ok(_turns == wanted and is_same(combat.get_current_combatant(), next), "  and the turn goes on to whoever is next, once",
		"turns since: %s; now %s's" % [", ".join(_turns) if not _turns.is_empty() else "none", combat.get_current_combatant().get("name", "nobody")])
	var astray: Array = combat.combatants.filter(func(comb): return comb.get("alive", false) and not comb.has("object") and not comb.has("riding") \
		and comb.sprite != null and comb.sprite.position.distance_to(combat.sprite_point(comb)) > 1.0)
	ok(astray.is_empty(), "  with everybody drawn where they stand", ", ".join(astray.map(func(comb): return "%s on %s" % [comb.name, comb.position])))


## Where the AI's creature stands, and whom it goes for: far enough off that it has to walk.
func far_apart(walker: Dictionary):
	put(walker, spot(4, 2))
	for at in [[enfina, spot(15, 2)], [cyrus, spot(17, 1)], [prometheus, spot(17, 3)], [alithia, spot(17, 5)], [striker, spot(0, 6)]]:
		put(at[0], at[1])


## What gets a creature of `key` walking: somebody of its own to go to, or nothing that reaches as far as anybody stands.
func something_to_walk_for(key: String, walker: Dictionary):
	if key == "priest":
		put(striker, spot(12, 1))
		striker.hp = 300
	elif key == "ranger":
		walker.skill_list = ["kindled_bite"]
		put(enfina, spot(8, 2))


func on_a_step():
	log_line("======== felled on a step of their own walk ========")
	for key in SORTS:
		var walker := make(key, spot(4, 2))
		set_out([walker, enfina, striker, cyrus])
		far_apart(walker)
		something_to_walk_for(key, walker)
		hurting_ground(cyrus, round_about(walker, 2))
		await tried(walker.name, walker, enfina, func(): await combat.ai_process(walker))
		retire(walker)
	# Its shot taken from where it stands, and then stepping back.
	var backing := make("ranger", spot(6, 2))
	set_out([backing, enfina, striker, cyrus])
	far_apart(backing)
	put(backing, spot(6, 2))
	put(enfina, spot(8, 2))
	# Nothing to mend itself with: it would sooner do that, as low as this.
	backing.skill_list = ["nail_projectile"]
	hurting_ground(cyrus, round_about(backing, 1))
	await tried("a ranger stepping back after its shot", backing, enfina, func(): await combat.ai_process(backing))
	retire(backing)
	# Caught off guard, with no main action: a turn played for where it leaves them.
	var surprised := make("barbarian", spot(4, 2))
	set_out([surprised, enfina, striker, cyrus])
	far_apart(surprised)
	surprised.skill_used_this_turn = true
	surprised["off_guard_turn"] = true
	hurting_ground(cyrus, round_about(surprised, 2))
	await tried("a close fighter caught off guard", surprised, enfina, func(): await combat.ai_process(surprised))
	retire(surprised)
	# The main action gone on something declared: their feet, and no more.
	var landed := make("barbarian", spot(4, 2))
	set_out([landed, enfina, striker, cyrus])
	far_apart(landed)
	landed.skill_used_this_turn = true
	hurting_ground(cyrus, round_about(landed, 2))
	await tried("a close fighter with the main action spent", landed, enfina, func(): await combat.ai_process(landed))
	retire(landed)
	log_line("")


func into_a_trap():
	log_line("======== felled by a trap that bursts under them ========")
	for key in SORTS:
		var walker := make(key, spot(4, 2))
		set_out([walker, enfina, striker, cyrus])
		far_apart(walker)
		something_to_walk_for(key, walker)
		bursting_traps(cyrus, round_about(walker, 2))
		await tried(walker.name, walker, enfina, func(): await combat.ai_process(walker))
		retire(walker)
	log_line("")


func by_an_answer():
	log_line("======== felled by what answers their blow ========")
	for key in ["barbarian", "alchemist", "mimic", "glutton"]:
		var striking := make(key, spot(4, 2))
		set_out([striking, enfina, striker, cyrus])
		far_apart(striking)
		# Beside her, with nothing but a blow at her to choose.
		put(enfina, spot(4 + Combat.footprint(striking).x, 2))
		for item in striking.get("pocket", []).duplicate():
			striking.pocket.erase(item)
		enfina.reaction_used = false
		enfina.stats.physical = maxi(enfina.stats.physical, 60)
		enfina["accuracy"] = 100
		await tried(striking.name, striking, enfina, func(): await combat.ai_process(striking))
		retire(striking)
	log_line("")


func running():
	log_line("======== breaking and running ========")
	var away := make("barbarian", spot(8, 2))
	set_out([away, enfina, striker, cyrus])
	far_apart(away)
	put(away, spot(8, 2))
	away["fleeing"] = 3
	hurting_ground(cyrus, round_about(away, 2))
	await tried("one with nowhere to run to", away, enfina, func(): await combat.ai_process(away))
	retire(away)
	var out := make("barbarian", spot(8, 2))
	set_out([out, enfina, striker, cyrus])
	far_apart(out)
	put(out, spot(8, 2))
	out["fleeing"] = 3
	combat.escape_points = [spot(0, 2)]
	hurting_ground(cyrus, round_about(out, 2))
	await tried("one running for a way out", out, enfina, func(): await combat.ai_process(out))
	combat.escape_points = []
	retire(out)
	log_line("")


func by_what_it_knows():
	log_line("======== with what it knows having its say ========")
	var burning := make("barbarian", spot(4, 2))
	set_out([burning, enfina, striker, cyrus])
	far_apart(burning)
	burning["ai_knows"] = CombatantDefinition.AiKnows.GROUND
	var bad: Array = round_about(burning, 1)
	bad.append(burning.position)
	hurting_ground(cyrus, bad)
	for zone in combat.zones:
		zone["unseen"] = false
	await tried("one getting off bad ground", burning, enfina, func(): await combat.ai_process(burning))
	retire(burning)
	var back := make("ranger", spot(8, 2))
	set_out([back, enfina, striker, cyrus])
	far_apart(back)
	put(back, spot(8, 2))
	back["ai_guards"] = "barbarian"
	back["ai_guards_within"] = 1
	hurting_ground(cyrus, round_about(back, 2))
	await tried("a bodyguard going back to its charge", back, enfina, func(): await combat.ai_process(back))
	retire(back)
	log_line("")


## A condition of `which` on `comb` from `by`, with `more` on its entry.
func put_on(comb: Dictionary, which: String, by: Dictionary, more: Dictionary):
	comb.status_effects.clear()
	combat.put_condition(comb, load("res://data/conditions/%s.tres" % which), 4, by.name, true, by.id)
	for key in more:
		comb.status_effects[-1][key] = more[key]


func turns_played_for_them():
	log_line("======== one of the party, their turn played for them ========")
	var cases := {
		"under orders": func(): put_on(enfina, "compelled", striker, {"order": combat.Order.APPROACH, "order_by": striker.id}),
		"confused": func(): put_on(enfina, "confused", striker, {}),
		"deceived": func(): put_on(enfina, "deceived", striker, {}),
		"running from a terror": func(): put_on(enfina, "fear", striker, {"flees_from": striker.id}),
		"off to see what a noise was": func(): put_on(enfina, "beckoned", striker, {"drawn_to": spot(1, 2)}),
	}
	for label in cases:
		set_out([cyrus, enfina, alithia, striker])
		put(enfina, spot(8, 2))
		put(striker, spot(1, 2))
		put(cyrus, spot(14, 5))
		put(prometheus, spot(16, 5))
		put(alithia, spot(17, 1))
		cases[label].call()
		hurting_ground(striker, round_about(enfina, 2))
		await tried(label, enfina, alithia, func(): await combat.advance_turn(), [enfina.name])
	log_line("")


func the_players_own():
	log_line("======== walked by the player's own hand ========")
	for way in ["ground", "trap", "afar"]:
		set_out([enfina, alithia, striker, cyrus])
		put(enfina, spot(4, 2))
		controller.player_turn = true
		controller.set_movement(6)
		if way == "trap":
			bursting_traps(striker, round_about(enfina, 1))
		else:
			hurting_ground(striker, round_about(enfina, 1))
		await tried({"ground": "by ground that hurts", "trap": "by a trap", "afar": "a walk from the other machine"}[way], enfina, alithia, func():
			if way == "afar":
				controller.walk_along([spot(4, 2), spot(5, 2), spot(6, 2), spot(7, 2)])
			else:
				controller.find_path(spot(7, 2))
				controller.move_player()
			await until(func(): return not enfina.alive, 3.0))
	log_line("")


func by_an_answer_to_a_spell():
	log_line("======== felled by what answers a spell, before it is cast ========")
	var watching := make("ranger", spot(10, 2))
	set_out([prometheus, alithia, striker, cyrus])
	put(prometheus, spot(6, 2))
	put(watching, spot(10, 2))
	watching.reaction_used = false
	watching.stats.physical = 80
	watching["accuracy"] = 100
	var shot := ""
	for key in watching.skill_list:
		var skill: SkillDefinition = SkillDatabase.skills[key]
		if skill.deals_damage and skill.aoe_radius == 0 and skill.max_range >= 4 and not combat.is_spell(skill):
			shot = key
			break
	watching["readied"] = {"skill": shot, "trigger": SkillDefinition.Trigger.CASTS, "centre": combat.NO_AREA, "by": SkillDefinition.SetOffBy.ENEMIES, "area": [], "watched": -1}
	controller.player_turn = true
	await tried("a caster of the party's", prometheus, alithia, func(): await combat.use_skill("burner", prometheus, watching.position))
	retire(watching)
	log_line("")


## The Striker, beside Enfina and answering whatever lands on it, hard.
func let_the_striker_answer():
	if not striker.skill_list.has("riposte"):
		striker.skill_list.append("riposte")
	striker.reaction_used = false
	striker.stats.physical = 80
	striker["accuracy"] = 100


func as_it_lands():
	log_line("======== felled by what answers a declared move, as it lands ========")
	set_out([cyrus, enfina, alithia, striker])
	put(enfina, spot(4, 2))
	put(striker, spot(5, 2))
	put(alithia, spot(12, 2))
	let_the_striker_answer()
	enfina["declared"] = {"skill": "greatsword_attack", "aim": striker.position, "tiles": [striker.position], "as_secondary": false,
		"destination": combat.NO_AREA, "waiting": []}
	await tried("a declared move", enfina, alithia, func(): await combat.advance_turn(), [enfina.name])
	striker.skill_list.erase("riposte")
	log_line("")


func as_the_fight_opens():
	log_line("======== felled by the answer to the blow that opens the fight ========")
	set_out([enfina, alithia, striker, cyrus])
	put(enfina, spot(4, 2))
	put(striker, spot(5, 2))
	put(alithia, spot(12, 2))
	let_the_striker_answer()
	combat.encounter.set_meta("opener", {"key": "enfina", "move": "greatsword_attack", "anywhere": true})
	combat._opening_done = false
	combat._opened_on = striker
	await tried("an ambush's first blow", enfina, alithia, func(): await combat._open_the_ambush())
	combat.encounter.remove_meta("opener")
	striker.skill_list.erase("riposte")
	log_line("")


func up_again():
	log_line("======== up again before everything between has finished ========")
	set_out([cyrus, enfina, striker])
	for comb in [prometheus, alithia]:
		retire(comb)
	put(cyrus, spot(17, 5))
	put(enfina, spot(4, 2))
	put(striker, spot(5, 2))
	# Cyrus down, so that Enfina is the only one of hers: after the Striker, it is her again.
	enfina.status_effects.clear()
	combat.put_condition(enfina, load("res://data/conditions/confused.tres"), 1, striker.name, true, striker.id)
	# Confused, and with nothing left once she has struck: that move ends her turn itself (use_skill).
	var once := [true]
	var nothing_left := func(comb: Dictionary):
		if is_same(comb, enfina) and once[0]:
			once[0] = false
			comb.secondary_used_this_turn = true
			controller.set_movement(0)
	combat.turn_advanced.connect(nothing_left)
	cyrus.hp = 0
	combat.combatant_die(cyrus)
	await combat.advance_turn()
	await until(func(): return _turns.size() > 3, 2.5)
	combat.turn_advanced.disconnect(nothing_left)
	ok(_turns == [enfina.name, striker.name, enfina.name] and is_same(combat.get_current_combatant(), enfina) and controller.player_turn,
		"her own turn, when it comes round again, is hers to play", "turns: %s; now %s's" % [", ".join(_turns), combat.get_current_combatant().get("name", "nobody")])
	log_line("")


func a_summon():
	log_line("======== a summon, in its moment of its summoner's turn ========")
	var caller := make("summoner", spot(2, 2))
	set_out([caller, enfina, striker, cyrus])
	far_apart(caller)
	put(caller, spot(2, 2))
	var called := ""
	for key in caller.skill_list:
		if combat.summons_with(SkillDatabase.skills[key]) != "":
			called = combat.summons_with(SkillDatabase.skills[key])
	var effect := EffectDefinition.new()
	effect.type = EffectDefinition.EffectType.SUMMON
	effect.summons = called
	combat.summon(caller, effect, spot(6, 2))
	var beasts: Array = combat.summons_of(caller)
	ok(beasts.size() == 1, "called up", called)
	if beasts.is_empty():
		retire(caller)
		return
	var beast: Dictionary = beasts[0]
	beast["ai_knows"] = 0
	beast.hp = 1
	hurting_ground(cyrus, round_about(beast, 2))
	caller.hp = 900
	_turns.clear()
	await combat.command(caller, beast)
	await settle(4)
	ok(not beast.alive, "felled on a step of its moment")
	ok(is_same(combat.get_current_combatant(), caller) and not combat.is_commanding(), "  and back to its summoner, whose turn is still theirs",
		"now %s's" % combat.get_current_combatant().get("name", "nobody"))
	retire(caller)
	# One of the party's, and what it did was the end of whoever called it.
	set_out([enfina, alithia, striker, cyrus])
	put(enfina, spot(8, 2))
	put(striker, spot(1, 2))
	put(alithia, spot(12, 2))
	combat.summon(enfina, effect, spot(9, 2))
	var hers: Array = combat.summons_of(enfina)
	ok(hers.size() == 1, "one called by the party's", called)
	if not hers.is_empty():
		var its_name: String = hers[0].name
		await tried("its summoner", enfina, alithia, func():
			await combat.command(enfina, hers[0])
			enfina.hp = 0
			combat.combatant_die(enfina)
			await combat.hand_on_if_felled(hers[0]), [its_name])
	log_line("")
