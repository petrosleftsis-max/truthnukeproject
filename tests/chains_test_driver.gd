extends "res://FieldHarness.gd"
## Things on the map that set each other off (Combat "Things on the map": set_off, _broken_up, combatant_die for a thing). Each goes up
## once whatever answers it, breaks once, and is gone; and somebody a blast fells in the middle of a move is not there for the rest of
## that move to strike again. Two kegs side by side used to set each other off until the stack ran out (found 2026-12-25).

const KEG := "powder_keg"
const URN := "gale_urn"

var lines: Array = []
var fallen: Array = []


func suite() -> String:
	return "chains"


func time_limit() -> float:
	return 120.0


func run_sections():
	await open_fight(18)
	if not lay_the_field():
		ok(false, "a field to stand on")
		return
	combat.update_information.connect(func(text): lines.append(text))
	combat.combatant_died.connect(func(comb): fallen.append(comb))
	await kegs_in_a_row(1)
	await kegs_in_a_row(2)
	await kegs_in_a_row(4)
	await round_a_corner()
	await an_urn_between_kegs()
	await a_used_keg_beside_another()
	await an_urn_that_throws_somebody_into_a_keg()
	await caught_by_the_move_and_by_the_keg()
	await a_blow_at_a_barrel()
	await close_fight()


## The field with nobody but those benched, and nothing on it.
func clear():
	for comb in combat.combatants:
		if comb.has("object"):
			comb.alive = false
			comb.position = Vector2i(-500, -500)
	bench()
	lines.clear()
	fallen.clear()


func thing(key: String, at: Vector2i) -> Dictionary:
	var made: Dictionary = combat.create_combatant(load("res://data/objects/%s.tres" % key), key)
	combat.add_combatant(made, 1, at)
	return made


func said(what: String) -> int:
	return lines.filter(func(line): return line.contains(what)).size()


## Broken, as a blow that takes the last of its health leaves it.
func break_it(it: Dictionary):
	it.hp = 0
	combat.combatant_die(it)


func kegs_in_a_row(many: int):
	log_line("======== %d in a row ========" % many)
	clear()
	var kegs := []
	for i in many:
		kegs.append(thing(KEG, spot(8 + i, 2)))
	# Beside the first; a keg reaches no corner, so the next one along does not have them.
	var foe := who("barbarian")
	put(foe, spot(8, 1))
	break_it(kegs[0])
	await settle(2)
	ok(said("goes up!") == many, "each goes up once", "%d times" % said("goes up!"))
	ok(said("breaks.") == many, "and breaks once", "%d times" % said("breaks."))
	ok(kegs.all(func(keg): return not keg.alive and not keg.has("going_off")), "and all are gone, with no mark left on them",
		str(kegs.map(func(keg): return [keg.alive, keg.has("going_off")])))
	var one := _one_blast(foe, kegs[0].object)
	ok(one > 0 and 900 - foe.hp == one, "whoever stands beside one is hurt by it once", "lost %d, one takes %d" % [900 - foe.hp, one])


## Three round a corner, and somebody in it: the first and the last reach them, the one between does not.
func round_a_corner():
	log_line("======== three round a corner ========")
	clear()
	var kegs := [thing(KEG, spot(8, 2)), thing(KEG, spot(9, 2)), thing(KEG, spot(9, 1))]
	var foe := who("barbarian")
	put(foe, spot(8, 1))
	break_it(kegs[0])
	await settle(2)
	ok(said("goes up!") == 3 and said("breaks.") == 3, "each goes up once", "up %d, broke %d" % [said("goes up!"), said("breaks.")])
	var one := _one_blast(foe, kegs[0].object)
	ok(900 - foe.hp == one * 2, "and whoever two of them reach is hurt once by each", "lost %d, one takes %d" % [900 - foe.hp, one])


## What one blast of `object`'s takes from `foe`.
func _one_blast(foe: Dictionary, object: BattleObjectDefinition) -> int:
	var type: int = object.blast_damage_type
	return combat.resisted_damage(foe, type, Stats.final_damage(float(object.blast_damage), combat.damage_taken_multiplier(foe, type),
		combat.stat_of(foe, Stats.Type.DEFENSE)))


func an_urn_between_kegs():
	log_line("======== an urn between two kegs ========")
	clear()
	var one := thing(KEG, spot(6, 2))
	var urn := thing(URN, spot(7, 2))
	var two := thing(KEG, spot(8, 2))
	break_it(urn)
	await settle(2)
	ok(not urn.alive and one.alive and two.alive, "the urn's wind breaks neither keg", "%s" % [[urn.alive, one.alive, two.alive]])
	# A keg going up breaks the urn, and the urn's wind finds the keg going off already.
	clear()
	one = thing(KEG, spot(6, 2))
	urn = thing(URN, spot(7, 2))
	urn.hp = 1
	break_it(one)
	await settle(2)
	ok(not urn.alive and not one.alive and said("goes up!") == 1 and said("breaks.") == 2, "a keg breaks the urn beside it, each once",
		"up %d, broke %d" % [said("goes up!"), said("breaks.")])


func a_used_keg_beside_another():
	log_line("======== one Used beside another ========")
	clear()
	var one := thing(KEG, spot(6, 2))
	var two := thing(KEG, spot(7, 2))
	var enfina := who("enfina")
	put(enfina, spot(5, 4))
	combat.use_object(enfina, one)
	await settle(2)
	ok(not one.alive and not two.alive, "both are gone", "%s" % [[one.alive, two.alive]])
	ok(said("goes up!") == 2, "each went up once", "%d times" % said("goes up!"))
	ok(said("breaks.") + said("is spent") == 2, "and each is said to be gone once", "breaks %d, spent %d" % [said("breaks."), said("is spent")])
	# By itself, it is spent as ever.
	clear()
	one = thing(KEG, spot(6, 2))
	combat.use_object(enfina, one)
	await settle(2)
	ok(not one.alive and said("goes up!") == 1 and said("is spent") == 1 and said("breaks.") == 0, "one alone is spent as ever",
		"up %d, spent %d, breaks %d" % [said("goes up!"), said("is spent"), said("breaks.")])


## The urn throws them into a keg, the collision breaks it, and its blast finds the urn going off.
func an_urn_that_throws_somebody_into_a_keg():
	log_line("======== somebody thrown into a keg by an urn ========")
	clear()
	var urn := thing(URN, spot(6, 2))
	var keg := thing(KEG, spot(9, 2))
	var foe := who("barbarian")
	put(foe, spot(7, 2))
	break_it(urn)
	await settle(2)
	ok(foe.position == spot(8, 2), "they go as far as the keg", str(foe.position - origin))
	ok(not keg.alive and said("goes up!") == 1, "which goes up once", "up %d" % said("goes up!"))
	ok(not urn.alive and said("breaks.") == 2, "and each breaks once", "%d" % said("breaks."))


## Wind Shot over a keg and somebody with next to nothing left: the keg, struck first, goes up and fells them; the move goes on to
## whoever it caught, and they are not there to be struck.
func caught_by_the_move_and_by_the_keg():
	log_line("======== felled by a keg in the middle of a move ========")
	clear()
	var prometheus := who("prometheus")
	put(prometheus, spot(2, 2))
	give_turn(prometheus)
	prometheus["level"] = 64
	prometheus.spell_slots = [0, 9, 9, 9, 9, 9, 9, 9, 9, 9]
	prometheus.max_spell_slots = prometheus.spell_slots.duplicate()
	var keg := thing(KEG, spot(10, 2))
	# After the keg among the combatants, so the move comes to the keg first.
	var foe: Dictionary = combat.create_combatant(CombatantDatabase.combatants.barbarian, "barbarian", "The Weak One")
	combat.add_combatant(foe, 1, spot(11, 2))
	foe.hp = 5
	foe["immune_to"] = [Immunity.Kind.TAKEN_ALIVE]
	foe.reaction_used = true
	var order: Array = combat.targets_for_skill([keg.position, foe.position], prometheus, SkillDatabase.skills.wind_shot, true).map(func(comb): return comb.name)
	ok(order == [keg.name, foe.name], "the move comes to the keg first", str(order))
	# Nothing left to the dice.
	var aim: int = prometheus.get("accuracy", 0)
	prometheus["accuracy"] = 200
	ok(combat.hit_chance(prometheus, SkillDatabase.skills.wind_shot, foe) == 100, "and cannot miss")
	await combat.use_skill("wind_shot", prometheus, spot(10, 2), false)
	await settle(2)
	prometheus["accuracy"] = aim
	ok(not keg.alive and said("goes up!") == 1, "the keg goes up", "up %d" % said("goes up!"))
	ok(fallen.filter(func(comb): return is_same(comb, foe)).size() == 1, "they fall once", str(fallen.map(func(comb): return comb.name)))
	ok(said("The Weak One[/color] died.") == 1, "and are said to once", "%d times" % said("The Weak One[/color] died."))
	for line in lines:
		log_line("   " + String(line).strip_edges())


## A blow at a barrel of the map, nobody near it: it is said what that did, and nothing of having hit nothing.
func a_blow_at_a_barrel():
	log_line("======== a blow at a barrel alone ========")
	clear()
	var barrel := Vector2i(-1, -1)
	for tile in tile_map.get_used_cells(0):
		if combat.breakable_health(tile) > 0:
			barrel = tile
			break
	var at := spot(6, 2)
	tile_map.set_cell(0, at, tile_map.get_cell_source_id(0, barrel), tile_map.get_cell_atlas_coords(0, barrel), tile_map.get_cell_alternative_tile(0, barrel))
	controller.retile(at)
	combat._breakables_read = false
	var prometheus := who("prometheus")
	turn_for(prometheus, spot(2, 2))
	if not prometheus.skill_list.has("fire_blast"):
		prometheus.skill_list.append("fire_blast")
	var stood := combat.tile_health_of(at)
	var said_no := await click_with("fire_blast", at)
	ok(said_no == "" and combat.tile_health_of(at) < stood, "the barrel is hurt", "%s, %d of %d" % [said_no, combat.tile_health_of(at), stood])
	ok(said("hit nothing") == 0, "and nobody is said to have hit nothing", " / ".join(lines))
	# At open ground, it still is.
	turn_for(prometheus, spot(2, 2))
	lines.clear()
	said_no = await click_with("fire_blast", spot(12, 4))
	ok(said_no == "" and said("hit nothing") == 1, "at open ground it is", "%s: %s" % [said_no, " / ".join(lines)])
