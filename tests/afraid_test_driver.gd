extends "res://FieldHarness.gd"
## Whom somebody afraid keeps away from (Combat "Afraid of somebody"; the designer, 2026-12-26: "the frightened always avoids the
## source", "if a frighten effect explicitly mentions someone else being the source [...] then that is what happens there"). The source
## is whoever put the Fear on them, however near anybody else stands; until then it was their nearest enemy. A real cast, both sides,
## the walk by the board's own grid, somebody big, the AI's turn, the danger view and what the player is told.

const FEAR: ConditionDefinition = preload("res://data/conditions/fear.tres")
## Where everybody not in it stands: the field's last columns.
const ASIDE := 15


func suite() -> String:
	return "afraid"


func time_limit() -> float:
	return 240.0


func run_sections():
	await open_fight()
	lay_the_field()
	await by_a_real_cast()
	await one_of_the_party()
	somebody_else_named()
	nobody_to_keep_away_from()
	somebody_big()
	await the_ai_goes_for_another()
	the_danger_view()
	what_it_says()
	await close_fight()


## Everybody out of the way with nothing on them, `these` to be put where they are wanted.
func clear_field(these: Array):
	bench()
	var at := 0
	for comb in combat.combatants:
		if not comb.get("alive", false) or comb.has("object") or these.any(func(one): return is_same(one, comb)):
			continue
		put(comb, spot(ASIDE + at / FIELD.y, at % FIELD.y))
		comb["reaction_used"] = true
		at += 1


## `comb` afraid of `by`, as a move of theirs leaves it.
func frighten(comb: Dictionary, by: Dictionary, turns := 4):
	combat.put_condition(comb, FEAR, turns, by.name, true, by.id)


func fear_on(comb: Dictionary) -> Dictionary:
	for entry in comb.status_effects:
		if entry.get("condition") == FEAR:
			return entry
	return {}


## The turns in this order from here, round after round, the first of them up.
func order_of(these: Array):
	combat.turn_queue = these.map(func(comb): return combat.combatants.find(comb))
	combat._base_queue = combat.turn_queue.duplicate()
	combat.turn = 0


func far(one: Dictionary, other: Dictionary) -> int:
	return combat.get_position_distance(one.position, other.position)


func by_a_real_cast():
	log_line("======== frightened by a cast, and by nobody else ========")
	var alithia := who("alithia")
	var enfina := who("enfina")
	var him := who("barbarian")
	clear_field([alithia, enfina, him])
	if not alithia.skill_list.has("dread_visage"):
		alithia.skill_list.append("dread_visage")
	for stat in him.stats:
		him.stats[stat] = 1
	for gate in alithia.spell_slots.size():
		alithia.spell_slots[gate] = 9
	put(enfina, spot(9, 3))
	put(him, spot(7, 3))
	turn_for(alithia, spot(3, 3))
	var said: String = await click_with("dread_visage", him.position)
	ok(said == "" and fear_on(him).get("source_id") == alithia.id, "Dread Visage, by her own clicks, leaves the Fear as hers", said)
	ok(far(him, enfina) < far(him, alithia) and is_same(combat.find_nearest_enemy_of(him), enfina), "with Enfina standing nearer than she does")
	var sources: Array = combat.fear_sources(him)
	ok(sources.size() == 1 and is_same(sources[0], alithia), "she is the one he keeps away from", str(sources.map(func(one): return one.name)))
	ok(combat.fear_allows(him, spot(8, 3)), "he may walk up to Enfina")
	ok(not combat.fear_allows(him, spot(6, 3)), "and no nearer to Alithia")
	ok(combat.fear_allows(him, him.position) and combat.fear_allows(him, spot(7, 5)), "but stay, or go round her no nearer than he is")
	combat.snap_tether(alithia, "test")
	ok(combat.fear_sources(him).is_empty() and combat.fear_allows(him, spot(6, 3)), "her tether gone, so is all of it")


func one_of_the_party():
	log_line("======== one of the party, on the board ========")
	var alithia := who("alithia")
	var enfina := who("enfina")
	var him := who("barbarian")
	var other: Dictionary = foes().filter(func(foe): return not is_same(foe, him))[0]
	clear_field([enfina, him, other])
	put(him, spot(12, 3))
	put(other, spot(5, 3))
	put(enfina, spot(8, 3))
	# (Alithia is not to be asked anything here.)
	alithia["reaction_used"] = true
	frighten(enfina, him)
	turn_for(enfina, spot(8, 3))
	ok(is_same(combat.find_nearest_enemy_of(enfina), other), "%s stands nearer to her than who frightened her" % other.name)
	var shut: Array = controller._fear_blocked
	ok(not shut.is_empty() and shut.all(func(tile): return combat.get_position_distance(tile, him.position) < 4), "the board shuts what is nearer to him", "%d tiles" % shut.size())
	ok(controller.can_move_to(spot(6, 3)) and not controller.can_move_to(spot(9, 3)), "and leaves her the way to the other")
	var reach: Dictionary = controller.get_reachable_tiles(enfina.position, enfina.movement_class, 6, enfina)
	ok(reach.has(spot(6, 3)) and not reach.has(spot(9, 3)), "the ground she is shown is the same")
	controller.find_path(spot(6, 3))
	controller.move_player()
	await board_waits()
	ok(enfina.position == spot(6, 3), "she walks up to the other", str(enfina.position - origin))
	controller.find_path(spot(9, 3))
	ok(controller._path.is_empty() or tile_map.local_to_map(controller._path[-1]) != spot(9, 3), "and finds no way back towards him")


## A move may say whose the fear is: "like for example Alithia using a spell that makes a barbarian scared of Enfina". None does yet.
func somebody_else_named():
	log_line("======== somebody else named ========")
	var alithia := who("alithia")
	var enfina := who("enfina")
	var him := who("barbarian")
	clear_field([alithia, enfina, him])
	put(alithia, spot(3, 3))
	put(him, spot(7, 3))
	put(enfina, spot(11, 3))
	frighten(him, alithia)
	fear_on(him)["afraid_of"] = enfina.id
	ok(combat.is_afraid_of(him, enfina) and not combat.is_afraid_of(him, alithia), "put on by Alithia, afraid of Enfina")
	ok(combat.fear_allows(him, spot(6, 3)) and not combat.fear_allows(him, spot(8, 3)), "it is Enfina he does not go near")


func nobody_to_keep_away_from():
	log_line("======== nobody there to keep away from ========")
	var alithia := who("alithia")
	var him := who("barbarian")
	clear_field([alithia, him])
	put(alithia, spot(3, 3))
	put(him, spot(7, 3))
	var aim: int = combat.get_effective_stat(him, "accuracy")
	frighten(him, alithia)
	var nearer := spot(6, 3)
	ok(not combat.fear_allows(him, nearer), "(she stands there)")
	alithia.alive = false
	ok(combat.fear_allows(him, nearer), "she has fallen: he goes where he likes")
	alithia.alive = true
	combat.set_hidden(alithia, true)
	ok(combat.fear_allows(him, nearer), "he cannot see her: the same")
	combat.set_hidden(alithia, false)
	alithia["illusion"] = true
	ok(not combat.fear_allows(him, nearer), "an image frightens him as she would")
	him["sees_through"] = {combat._illusion_key(alithia): true}
	ok(combat.fear_allows(him, nearer), "until he knows it for one")
	him.erase("sees_through")
	alithia.erase("illusion")
	him.status_effects = []
	combat.put_condition(him, FEAR, 3, "a thing", true)
	ok(combat.fear_sources(him).is_empty() and combat.fear_allows(him, nearer), "put on by nobody, it closes nothing")
	ok(combat.get_effective_stat(him, "accuracy") == aim - 20, "and takes its 20 off his aim all the same", "%d from %d" % [combat.get_effective_stat(him, "accuracy"), aim])


## From the nearest of the one's tiles to the nearest of the other's, whichever of them is big.
func somebody_big():
	log_line("======== somebody big ========")
	var enfina := who("enfina")
	var him := who("barbarian")
	clear_field([enfina, him])
	put(him, spot(10, 2))
	ok(combat.resize(him, Sizes.Size.LARGE, true) and combat.footprint(him) == Vector2i(2, 2), "two tiles a side", str(combat.footprint(him)))
	put(him, spot(10, 2))
	put(enfina, spot(12, 3))
	frighten(enfina, him)
	ok(combat.fear_allows(enfina, spot(9, 2)) and combat.fear_allows(enfina, spot(11, 4)), "beside him, she may go round to any side of him")
	put(enfina, spot(14, 3))
	ok(not combat.fear_allows(enfina, spot(13, 3)) and combat.fear_allows(enfina, spot(15, 3)), "and further off, no nearer to the side she faces")
	enfina.status_effects = []
	frighten(him, enfina)
	put(enfina, spot(14, 3))
	var reach: Dictionary = controller.get_reachable_tiles(him.position, him.movement_class, 6, him)
	var least: int = combat._tiles_between(him, him.position, enfina)
	ok(least == 3 and reach.size() > 1 and reach.keys().all(func(tile): return combat._tiles_between(him, tile, enfina) >= least),
		"afraid himself, he is measured by his own nearest tile", "%d tiles to stop on, %d off" % [reach.size(), least])
	combat.resize(him, Sizes.Size.HUMAN, true)
	put(him, spot(10, 2))


func the_ai_goes_for_another():
	log_line("======== the AI's turn ========")
	var alithia := who("alithia")
	var enfina := who("enfina")
	var him := who("barbarian")
	log_line("-- somebody else in reach")
	clear_field([alithia, enfina, him])
	put(enfina, spot(12, 3))
	put(him, spot(7, 3))
	turn_for(alithia, spot(4, 3))
	frighten(him, enfina)
	order_of([alithia, him])
	combat.game_ui._on_end_turn_button_pressed()
	await settle(2)
	await board_waits()
	ok(far(him, alithia) < 3, "afraid of Enfina, he goes for Alithia, who is nearer", "%s, %d from her" % [him.position - origin, far(him, alithia)])
	ok(far(him, enfina) >= 5, "and no nearer to Enfina", "%d" % far(him, enfina))
	log_line("-- nobody else in reach")
	clear_field([alithia, enfina, him])
	put(enfina, spot(17, 3))
	put(him, spot(5, 3))
	turn_for(alithia, spot(2, 3))
	frighten(him, alithia)
	order_of([alithia, him])
	combat.game_ui._on_end_turn_button_pressed()
	await settle(2)
	await board_waits()
	ok(him.position.x >= spot(9, 0).x, "afraid of the nearest, he sets out for the others", str(him.position - origin))
	log_line("-- a caster with nothing that reaches")
	var caster: Dictionary = foes().filter(func(foe): return foe.get("ai_function", "") == "ai_caster")[0]
	clear_field([alithia, enfina, caster])
	put(enfina, spot(17, 3))
	put(caster, spot(5, 3))
	turn_for(alithia, spot(2, 3))
	frighten(caster, alithia)
	combat.put_condition(caster, load("res://data/conditions/blind.tres"), 4, "a thing", true)
	order_of([alithia, caster])
	combat.game_ui._on_end_turn_button_pressed()
	await settle(2)
	await board_waits()
	ok(caster.position.x >= spot(8, 0).x, "%s the same" % caster.name, str(caster.position - origin))


func the_danger_view():
	log_line("======== the danger view ========")
	var alithia := who("alithia")
	var enfina := who("enfina")
	var him := who("barbarian")
	clear_field([alithia, enfina, him])
	put(enfina, spot(12, 3))
	put(alithia, spot(5, 3))
	put(him, spot(8, 3))
	var others: Array = foes().filter(func(foe): return not is_same(foe, him))
	for one in others:
		one.alive = false
	var bold: Dictionary = combat.threat_map().threat
	ok(bold.has(alithia.position) and bold.has(enfina.position), "unafraid, he could hit either")
	frighten(him, enfina)
	var afraid: Dictionary = combat.threat_map().threat
	ok(afraid.has(alithia.position) and not afraid.has(enfina.position), "afraid of Enfina, only Alithia, though she stands nearer", "%d tiles from %d" % [afraid.size(), bold.size()])
	for one in others:
		one.alive = true


func what_it_says():
	log_line("======== what the player is told ========")
	var alithia := who("alithia")
	var him := who("barbarian")
	clear_field([alithia, him])
	put(alithia, spot(3, 3))
	put(him, spot(7, 3))
	frighten(him, alithia)
	var reader := ConditionStrip.new()
	var said: String = ""
	for mark in reader.states_of(him, combat):
		said += mark.text
	ok(said.contains("cannot approach Alithia"), "the mark on him says who", said.replace("\n", " / "))
	alithia.alive = false
	said = ""
	for mark in reader.states_of(him, combat):
		said += mark.text
	ok(not said.contains("cannot approach Alithia"), "and no longer, once there is nobody", said.replace("\n", " / "))
	alithia.alive = true
	reader.free()
