extends "res://FieldHarness.gd"
## An enemy with a wall of the party's between it and them (Combat._grove_breach, _ai_way_to): round it or through it, whole sections
## and damaged ones, by how much its mind is worth. The field is 18 by 7 and walled in all round, so seven sections across it shut it.
## One enemy and Cyrus, everybody else off the board, and the enemy's own turn played through (Combat.ai_process).

const Smarts := CombatantDefinition.AiSmarts
const COLUMN := 9
const WHOLE := 400

var him: Dictionary = {}
var cyrus: Dictionary = {}


func suite() -> String:
	return "breach"


func time_limit() -> float:
	return 200.0


func run_sections():
	await open_fight(32)
	if not lay_the_field():
		ok(false, "a field to stand on")
		return
	him = who("barbarian")
	cyrus = who("cyrus")
	for comb in combat.combatants:
		if not is_same(comb, him) and not is_same(comb, cyrus):
			comb.alive = false
			comb.position = Vector2i(-400, -400)
	await a_way_round_and_none()
	await what_a_broken_section_is_worth()
	await through_what_was_broken()
	await what_cannot_hurt_a_wall()
	await somebody_to_hit_comes_first()
	await a_spell_from_further_off()
	await two_tiles_wide()
	await a_wall_only_believed_in()
	await things_are_nobody_to_go_for()
	await erysichthon_breaks_in()
	await close_fight()


## The field with nothing on it but him at `from` and Cyrus at `to`, and `moves` all he knows.
func fresh(from: Vector2i, to: Vector2i, smarts: int, moves: Array):
	for comb in combat.combatants:
		if comb.has("object") and comb.alive:
			comb.alive = false
			comb.position = Vector2i(-500, -500)
			comb.sprite.visible = false
	combat.zones.clear()
	for comb in [him, cyrus]:
		comb.hp = 900
		comb.max_hp = 900
		comb.status_effects = []
		comb["passives"] = []
		comb.reaction_used = true
	him["base_size"] = Sizes.Size.HUMAN
	him.size = Sizes.Size.HUMAN
	him["span"] = 1
	him["ai_smarts"] = smarts
	him["skill_list"] = moves.duplicate()
	him["pocket"] = []
	him["ai_function"] = "ai_melee_rush" if moves != ["fire_blast"] else "ai_caster"
	him["ai_readies"] = 0
	him["spell_slots"] = [9, 9, 9, 9, 9]
	him.erase("sees_through")
	put(him, from)
	put(cyrus, to)


## Sections of a Wall of Stone of the party's down COLUMN, one on each of `rows`, whole but for what `damaged` says is left of them.
func wall_across(rows: Array, damaged := {}) -> Dictionary:
	var pieces := {}
	for y in rows:
		var piece: Dictionary = combat.create_combatant(load("res://data/objects/wall_of_stone.tres"), "wall_of_stone")
		combat.add_combatant(piece, 0, spot(COLUMN, y))
		piece.hp = damaged.get(y, WHOLE)
		pieces[y] = piece
	controller.refresh_occupancy()
	return pieces


## One turn of his, and the next is Cyrus's.
func his_turn():
	combat.turn_queue = [combat.combatants.find(him), combat.combatants.find(cyrus)]
	combat.turn = 0
	give_turn(him)
	controller.player_turn = false
	controller.movement = combat.movement_budget_of(him)
	await combat.ai_process(him)
	await settle(2)


func standing(pieces: Dictionary) -> Array:
	return pieces.keys().filter(func(y): return pieces[y].alive)


func hurt_ones(pieces: Dictionary, damaged := {}) -> Array:
	return pieces.keys().filter(func(y): return not pieces[y].alive or pieces[y].hp < damaged.get(y, WHOLE))


func left_to_go() -> float:
	return combat._ai_way_to(him, cyrus).get(him.position, INF)


## --- Round it, or through it ---


func a_way_round_and_none():
	log_line("======== a way round it, and none ========")
	for smarts in [Smarts.INSTINCT, Smarts.TRAINED]:
		var called: String = "Instinct" if smarts == Smarts.INSTINCT else "Trained"
		fresh(spot(8, 1), spot(13, 1), smarts, ["greatsword_attack"])
		var pieces := wall_across(range(0, 6), {1: 5})
		var before := left_to_go()
		await his_turn()
		ok(hurt_ones(pieces, {1: 5}).is_empty() and him.position != spot(8, 1) and left_to_go() < before, "%s, a way round open: round it, though the section beside him would fall to one blow" % called,
			"%s, %.0f to go and then %.0f" % [him.position - origin, before, left_to_go()])
	fresh(spot(8, 1), spot(13, 1), Smarts.TRAINED, ["greatsword_attack"])
	var pieces := wall_across(range(0, 7))
	await his_turn()
	ok(hurt_ones(pieces) == [1] and him.position == spot(8, 1), "Trained, and no way round: he strikes the section in front of him", "%s %s" % [hurt_ones(pieces), him.position - origin])
	fresh(spot(8, 1), spot(13, 1), Smarts.INSTINCT, ["greatsword_attack"])
	pieces = wall_across(range(0, 7))
	await his_turn()
	ok(hurt_ones(pieces).is_empty(), "Instinct knows nothing of walls", str(hurt_ones(pieces)))
	log_line("")


func what_a_broken_section_is_worth():
	log_line("======== a long way round, and a section that is all but down ========")
	var blow := 0
	for case in [[1, true, "one blow from falling"], [WHOLE, false, "whole"]]:
		fresh(spot(8, 0), spot(10, 0), Smarts.CUNNING, ["greatsword_attack"])
		var damaged := {0: case[0]}
		var pieces := wall_across(range(0, 6), damaged)
		blow = combat.predict_hit(him, pieces[0], SkillDatabase.skills.greatsword_attack).damage
		var round_it: float = combat.breach_cost(him, cyrus, [])
		var through: float = combat.breach_cost(him, cyrus, [pieces[0].id])
		await his_turn()
		ok((not hurt_ones(pieces, damaged).is_empty()) == case[1], "Cunning, the section %s: %s" % [case[2], "through it" if case[1] else "round it"],
			"%.0f round, %.0f through and %d a blow, %d movement; hurt %s" % [round_it, through, blow, combat.movement_budget_of(him), hurt_ones(pieces, damaged)])
	# The same damaged section with a short way round it: not worth a blow.
	fresh(spot(8, 0), spot(13, 0), Smarts.CUNNING, ["greatsword_attack"])
	var short := wall_across([0, 1], {0: 1, 1: 1})
	await his_turn()
	ok(standing(short) == [0, 1] and left_to_go() < 5, "with a short way round, he takes it and leaves even a section that is all but down", "%s, %.0f to go" % [him.position - origin, left_to_go()])
	fresh(spot(8, 3), spot(13, 3), Smarts.CUNNING, ["greatsword_attack"])
	var pieces := wall_across(range(0, 7), {3: 250})
	await his_turn()
	ok(hurt_ones(pieces, {3: 250}) == [3], "shut in altogether, he works on the one in front of him", str(hurt_ones(pieces, {3: 250})))
	log_line("")


## A section gone is ground like any other: walked through, by whoever broke it on his next turn and by the way round it.
func through_what_was_broken():
	log_line("======== through what was broken ========")
	fresh(spot(8, 1), spot(16, 1), Smarts.TRAINED, ["greatsword_attack"])
	var pieces := wall_across(range(0, 7), {1: 1})
	ok(combat.breach_cost(him, cyrus, []) == INF and combat.breach_cost(him, cyrus, [pieces[1].id]) < INF, "shut, and open with that section gone")
	await his_turn()
	ok(standing(pieces).size() == 6 and not pieces[1].alive, "it falls to him")
	ok(combat.breach_cost(him, cyrus, []) < INF, "and there is a way now")
	await his_turn()
	ok(him.position.x - origin.x >= COLUMN, "his next turn takes him through it", str(him.position - origin))
	ok(standing(pieces).size() == 6, "and he strikes no other", str(standing(pieces)))
	# From further along: to the hole, not to the nearest of the wall.
	fresh(spot(8, 5), spot(13, 5), Smarts.TRAINED, ["greatsword_attack"])
	pieces = wall_across([0, 2, 3, 4, 5, 6])
	var before := left_to_go()
	await his_turn()
	ok(standing(pieces).size() == 6 and hurt_ones(pieces).is_empty() and left_to_go() < before, "a hole further along is the way he takes", "%s, %.0f then %.0f" % [him.position - origin, before, left_to_go()])
	log_line("")


## --- What with, and when ---


func what_cannot_hurt_a_wall():
	log_line("======== a move that does nothing to a wall ========")
	fresh(spot(8, 1), spot(13, 1), Smarts.CUNNING, ["rapier"])
	var pieces := wall_across(range(0, 7), {1: 1})
	ok(not combat.breaks_wall(him, SkillDatabase.skills.rapier), "a Rapier does not break walls")
	await his_turn()
	ok(hurt_ones(pieces, {1: 1}).is_empty() and pieces[1].alive, "and he does not try it, one health or not")
	log_line("")


func somebody_to_hit_comes_first():
	log_line("======== somebody he can hit ========")
	for smarts in [Smarts.TRAINED, Smarts.CUNNING, Smarts.MASTERMIND]:
		fresh(spot(8, 1), spot(5, 3), smarts, ["greatsword_attack"])
		var pieces := wall_across(range(0, 7), {1: 1})
		await his_turn()
		ok(cyrus.hp < 900 or combat.get_distance(him, cyrus) == 1, "with Cyrus this side of it he goes for him (mind %d)" % smarts, "%d left, %s" % [cyrus.hp, him.position - origin])
		ok(pieces[1].alive and hurt_ones(pieces, {1: 1}).is_empty(), "  and leaves the wall alone")
	log_line("")


func a_spell_from_further_off():
	log_line("======== a spell, from where he stands ========")
	fresh(spot(4, 1), spot(13, 1), Smarts.CUNNING, ["fire_blast"])
	var pieces := wall_across(range(0, 7), {1: 1})
	ok(combat.breaks_wall(him, SkillDatabase.skills.fire_blast), "a spell breaks walls")
	await his_turn()
	ok(not pieces[1].alive, "the damaged section goes, from five tiles off", "%s" % [standing(pieces)])
	log_line("")


## Two tiles wide, one section gone is no way through: two side by side are, whichever of them falls first.
func two_tiles_wide():
	log_line("======== two tiles wide ========")
	fresh(spot(7, 1), spot(14, 1), Smarts.CUNNING, ["greatsword_attack"])
	big()
	var pieces := wall_across(range(0, 7), {1: 1, 2: 1})
	ok(Combat.footprint(him) == Vector2i(2, 2), "he stands on four tiles", str(Combat.footprint(him)))
	ok(combat.breach_cost(him, cyrus, [pieces[1].id]) == INF and combat.breach_cost(him, cyrus, [pieces[1].id, pieces[2].id]) < INF, "one section down does not let him by, two do")
	await his_turn()
	ok(standing(pieces).size() == 6, "one goes", str(standing(pieces)))
	await his_turn()
	ok(standing(pieces).size() == 5 and not pieces[1].alive and not pieces[2].alive, "then the one beside it", str(standing(pieces)))
	await his_turn()
	ok(him.position.x - origin.x >= COLUMN - 1 and standing(pieces).size() == 5, "and he walks through", "%s, %s" % [him.position - origin, standing(pieces)])
	# A hole one tile wide, somewhere else: no way round for him.
	fresh(spot(7, 1), spot(14, 1), Smarts.TRAINED, ["greatsword_attack"])
	big()
	pieces = wall_across([0, 1, 2, 3, 4, 6], {1: 1, 2: 1})
	ok(combat.breach_cost(him, cyrus, []) == INF, "a hole one tile wide is no way round for him")
	await his_turn()
	ok(standing(pieces).size() == 5, "so, Trained, he breaks his way", str(standing(pieces)))
	log_line("")


func big():
	him["base_size"] = Sizes.Size.LARGE
	him.size = Sizes.Size.LARGE
	him["span"] = Sizes.span(Sizes.Size.LARGE)
	put(him, him.position)


## Erysichthon strikes several times in a turn, and his Claw and his Chomp can break a Wall of Stone (the designer, 2026-12-25): shut out,
## all of a turn's blows go into it. Whoever he can strike comes first, and a way round he fits through, a Feast and a tree to eat from.
func erysichthon_breaks_in():
	log_line("======== Erysichthon, shut out ========")
	var barbarian := him
	fresh(spot(0, 0), spot(16, 2), Smarts.TRAINED, [])
	him.alive = false
	him.position = Vector2i(-400, -400)
	var spawn := SpawnDefinition.new()
	spawn.combatant_key = "glutton"
	spawn.level = 18
	him = combat.create_combatant(CombatantDatabase.combatants.glutton, "glutton", "", spawn)
	combat.add_combatant(him, 1, spot(5, 1))
	him.reaction_used = true
	var said := []
	combat.update_information.connect(func(line): said.append(line))
	ok(Combat.footprint(him) == Vector2i(4, 4), "he stands on sixteen tiles", str(Combat.footprint(him)))
	# Shut out, and all of it whole.
	var pieces := only_the_wall(range(0, 7))
	var claw: int = combat.predict_hit(him, pieces[2], SkillDatabase.skills.claw).damage
	var chomp: int = combat.predict_hit(him, pieces[2], SkillDatabase.skills.chomp).damage
	ok(claw > 1 and chomp > claw, "at 18 a Claw takes %d off a section of %d, and a Chomp %d" % [claw, WHOLE, chomp], "%d turns to a section, and he needs two of them" % ceili(float(WHOLE) / (claw + chomp)))
	await his_turn()
	var hurt := hurt_ones(pieces)
	ok(hurt.size() == 1 and WHOLE - pieces[hurt[0]].hp == claw + chomp and him.position == spot(5, 1), "a Claw and a Chomp, both into one section, from where he stands",
		"%s, %s, %s" % [hurt, pieces[hurt[0]].hp if not hurt.is_empty() else -1, him.position - origin])
	# Read: it is what he does, and nobody has changed anything.
	pieces = only_the_wall(range(0, 7))
	combat.read_intent(cyrus, him)
	var text: String = combat.intent_text(him)
	ok("Wall of Stone" in text, "read, he means to go at the wall", text)
	said.clear()
	await his_turn()
	hurt = hurt_ones(pieces)
	ok(hurt.size() == 1 and WHOLE - pieces[hurt[0]].hp == claw + chomp and not said.any(func(line): return "change the future" in line), "and he does", "%s, %s" % [hurt, said.slice(0, 4)])
	ok(not him.has("intent") and not him.has("reading") and not him.has("acting_foreseen"), "  with the reading spent")
	# Worn down: a section a blow, and once two side by side are gone he is through, folded to half his width (Combat "Squeezing").
	pieces = only_the_wall(range(0, 7), {1: 1, 2: 1, 3: 1, 4: 1})
	await his_turn()
	ok(standing(pieces) == [0, 3, 4, 5, 6], "worn down, a section goes to each blow", str(standing(pieces)))
	var before: Vector2i = him.position
	await his_turn()
	ok(standing(pieces) == [0, 3, 4, 5, 6] and him.position.x > before.x and Combat.footprint(him).y == 2, "his next turn takes him into the gap, folded to go through it",
		"%s to %s, %s" % [before - origin, him.position - origin, Combat.footprint(him)])
	before = him.position
	await his_turn()
	ok(standing(pieces) == [0, 3, 4, 5, 6] and him.position.x > before.x, "and out the other side, the sections he did not need left alone",
		"%s to %s, %s" % [before - origin, him.position - origin, Combat.footprint(him)])
	# What comes before a wall, however little of it is left.
	var worn := {0: 1, 1: 1, 2: 1, 3: 1, 4: 1, 5: 1, 6: 1}
	pieces = only_the_wall([4, 5, 6], worn)
	before = him.position
	await his_turn()
	ok(standing(pieces) == [4, 5, 6] and him.position != before, "a way round as wide as he is: he takes it", "%s to %s, %s" % [before - origin, him.position - origin, standing(pieces)])
	pieces = only_the_wall(range(0, 7), worn)
	put(cyrus, spot(3, 2))
	await his_turn()
	ok(standing(pieces).size() == 7 and cyrus.hp < 900, "Cyrus in his reach: he goes for him", "%d left, %s" % [cyrus.hp, standing(pieces)])
	pieces = only_the_wall(range(0, 7), worn)
	var tree: Dictionary = combat.create_combatant(load("res://data/objects/sacred_tree.tres"), "sacred_tree")
	combat.add_combatant(tree, 1, spot(3, 2))
	controller.refresh_occupancy()
	var sap: int = tree.hp
	await his_turn()
	ok(standing(pieces).size() == 7 and tree.hp < sap, "a tree to eat from in his reach: he eats", "%d of %d left, %s" % [tree.hp, sap, standing(pieces)])
	for comb in combat.combatants:
		if comb.get("combatant_key", "") == "gnawer":
			comb.alive = false
			comb.position = Vector2i(-400, -400)
	# Famished: a Feast is had of everybody, wall or no wall, and past it both of his sets go into the wall.
	pieces = only_the_wall(range(0, 7))
	var most: int = combat.get_effective_stat(him, "max_hp")
	him.hp = roundi(most * 0.55)
	combat.lose_hp(him, roundi(most * 0.06))
	ok(him.get("phase_name", "") == "Famished", "Famished", str(him.get("phase_name", "")))
	await his_turn()
	ok(hurt_ones(pieces).is_empty() and cyrus.hp < 900, "a Feast comes first", "%s, %d left" % [hurt_ones(pieces), cyrus.hp])
	put(cyrus, spot(16, 2))
	him["uses"] = {"feast": 1}
	await his_turn()
	hurt = hurt_ones(pieces)
	ok(hurt.size() == 1 and WHOLE - pieces[hurt[0]].hp == 2 * (claw + chomp), "with that spent and nobody to spring at, both his sets", "%s, %s" % [hurt, pieces[hurt[0]].hp if not hurt.is_empty() else -1])
	him.alive = false
	him.position = Vector2i(-400, -400)
	if is_instance_valid(him.sprite):
		him.sprite.visible = false
	him = barbarian
	log_line("")


## Him in front of the wall and Cyrus behind it, both well, and no wall but the one across `rows`.
func only_the_wall(rows: Array, damaged := {}) -> Dictionary:
	for comb in combat.combatants:
		if comb.has("object") and comb.alive:
			comb.alive = false
			comb.position = Vector2i(-500, -500)
			comb.sprite.visible = false
	for comb in [him, cyrus]:
		comb.status_effects = []
	him.hp = combat.get_effective_stat(him, "max_hp")
	cyrus.hp = 900
	cyrus.max_hp = 900
	him.erase("intent")
	him.erase("reading")
	put(him, spot(5, 1))
	put(cyrus, spot(16, 2))
	return wall_across(rows, damaged)


## A Phantom Wall is nothing to strike at, whoever believes in it, and nobody is stuck in front of it for asking.
func a_wall_only_believed_in():
	log_line("======== a wall that is not there ========")
	fresh(spot(8, 1), spot(13, 1), Smarts.TRAINED, ["greatsword_attack"])
	var pieces := wall_across(range(0, 7), {1: 1})
	for y in pieces:
		pieces[y]["illusion"] = true
	await his_turn()
	ok(hurt_ones(pieces, {1: 1}).is_empty(), "he strikes at nothing", str(hurt_ones(pieces, {1: 1})))
	log_line("")


## Whoever can reach nobody heads for whoever is most worth reaching, and an archer picks whoever is most worth a shot: somebody, never a
## thing of the other side's, however little it would take to break. What a map comes with stands on the enemies' side, so this is what an
## archer talked round to the party's side has in front of them too.
func things_are_nobody_to_go_for():
	log_line("======== a thing is nobody to go for ========")
	fresh(spot(2, 3), spot(16, 3), Smarts.TRAINED, ["greatsword_attack"])
	var section: Dictionary = wall_across([6], {6: 1})[6]
	ok(is_same(combat._ai_most_wanted(him, ["greatsword_attack"]), cyrus), "a section one blow from falling is not who he wants most", str(combat._ai_most_wanted(him, ["greatsword_attack"]).get("name")))
	section.alive = false
	section.position = Vector2i(-500, -500)
	fresh(spot(2, 3), spot(12, 1), Smarts.TRAINED, ["nail_projectile"])
	him["ai_function"] = "ai_ranger"
	him["side"] = 1
	cyrus["side"] = 0
	var keg: Dictionary = combat.create_combatant(load("res://data/objects/powder_keg.tres"), "powder_keg")
	combat.add_combatant(keg, 0, spot(9, 3))
	controller.refresh_occupancy()
	var shot: Dictionary = combat._ai_best_shot(him, 6)
	ok(is_same(shot.target, cyrus), "nor is a keg an archer's best shot", "%s, %s" % [shot.target.get("name"), shot.skill])
	# Up on somebody, nobody can reach them (Climb); and an image seen for what it is.
	cyrus["riding"] = him.id
	ok(not is_same(combat._ai_best_shot(him, 6).target, cyrus) and not is_same(combat._ai_most_wanted(him, ["nail_projectile"]), cyrus), "somebody up on another is not, for as long as they are")
	cyrus.erase("riding")
	cyrus["illusion"] = true
	ok(is_same(combat._ai_best_shot(him, 6).target, cyrus), "an image he believes in is worth a shot")
	him["sees_through"] = {combat._illusion_key(cyrus): true}
	ok(not is_same(combat._ai_best_shot(him, 6).target, cyrus) and not is_same(combat._ai_most_wanted(him, ["nail_projectile"]), cyrus), "one he has seen through is not")
	cyrus.erase("illusion")
	him.erase("sees_through")
	keg.alive = false
	keg.position = Vector2i(-500, -500)
	log_line("")
