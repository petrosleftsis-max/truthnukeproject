extends "res://FieldHarness.gd"
## The throwing trial (combat/ThingsTrial.gd, docs/throwing_trial.md): what it takes to pick a thing up, how far it goes and how hard
## it lands, Anything Is a Weapon, the barrels of the map, and the winds that carry things along. On a bare field, the trial put on it
## by hand; `throwntwice` has the fights made for trying it, two machines, and what is saved.
##
## What each number should be is worked out here from the brief, never asked of the trial.

const BARREL := Vector2i(5, 2)
## Deep water (WATER_ATLAS of `water` and `sluice`).
const WATER := Vector2i(6, 0)
const THINGS := {"gale_urn": 20, "powder_keg": 25, "bait_keg": 25, "wooden_barrel": 30, "tar_cauldron": 40}
## The brief's, for what the game has no object of yet.
const NOT_YET := {"Small debris": 5, "Small crate": 15, "Large crate": 50, "Small boulder": 65, "Large boulder": 100, "Stone statue": 180,
	"Massive stone pillar": 300}
const MODIFIERS := {"gale_urn": 0.5, "powder_keg": 0.6, "bait_keg": 0.5, "wooden_barrel": 0.8, "tar_cauldron": 1.0}
## move -> [times the Physical, tiles, towards the caster].
const WINDS := {"zephyr_dart": [2.0, 3, false], "wind_shot": [1.5, 3, false], "gust_blast": [1.0, 9, false], "wind_vacuum": [1.0, 9, true]}

var trial
var tags := RegEx.create_from_string("\\[/?color[^\\]]*\\]")
var lines: Array = []
var fallen: Array = []
var metrics: Array = []


func suite() -> String:
	return "throwing"


func time_limit() -> float:
	return 280.0


func run_sections():
	for level in [1, 9, 18, 54, 64]:
		await begin(level)
		who_can_throw_what(level)
	await begin(18)
	who_is_offered_it()
	what_cannot_be_thrown()
	await thrown_on_open_ground()
	await thrown_at_somebody()
	await thrown_at_a_thing()
	await what_is_in_the_way()
	await on_this_side_of_it()
	await what_her_passive_does()
	await a_barrel_of_the_map()
	await the_cauldron()
	await hurl_at_a_thing()
	await begin(18)
	await each_wind()
	await too_heavy_for_the_wind()
	await run_into()
	await several_at_once()
	await one_after_another()
	await drawn_in()
	await a_barrel_on_the_wind()
	await what_stays()
	await a_wind_kept_ready()
	await what_the_prompt_says()
	await begin(64)
	await as_foreseen_winds()
	await begin(64)
	await as_foreseen_throws()
	await begin(18)
	await without_the_trial()
	Engine.time_scale = 1.0
	await close_fight()


## --- Setting it up ---


func begin(level: int):
	await close_fight()
	await open_fight(level)
	if not lay_the_field():
		ok(false, "a field to stand on")
		return
	# The crossroads have barrels of their own, further off.
	for tile in combat.breakable_tiles().keys():
		tile_map.set_cell(0, tile, floor_source, floor_atlas, floor_alternative)
		controller.retile(tile)
	combat._breakables_read = false
	# Nobody is played out in real time.
	Engine.time_scale = 10.0
	trial = load("res://combat/ThingsTrial.gd").new(combat)
	combat.things_trial = trial
	combat.update_information.connect(func(text): lines.append(text))
	combat.combatant_died.connect(func(comb): fallen.append(comb))
	combat.metric.connect(func(event, data): metrics.append([event, data]))
	for comb in combat.combatants:
		comb["accuracy"] = 200
		comb["first_blow_missed"] = true
		comb["resistances"] = {}
		if comb.has("stats") and comb.side == 0:
			comb["level"] = level
	clear()


## The field with nobody but those benched, and nothing on it.
func clear():
	for y in FIELD.y:
		for x in FIELD.x:
			if tile_map.get_cell_atlas_coords(0, spot(x, y)) != floor_atlas:
				tile_map.set_cell(0, spot(x, y), floor_source, floor_atlas, floor_alternative)
				controller.retile(spot(x, y))
	combat._breakables_read = false
	combat.tile_health.clear()
	combat.zones.clear()
	for comb in combat.combatants:
		if comb.has("object"):
			comb.alive = false
			comb.position = Vector2i(-500, -500)
	bench()
	lines.clear()
	fallen.clear()
	metrics.clear()


func thing(key: String, at: Vector2i) -> Dictionary:
	var made: Dictionary = combat.create_combatant(load("res://data/objects/%s.tres" % key), key)
	combat.add_combatant(made, 1, at)
	return made


func paint(at: Vector2i, source: int, atlas: Vector2i, alternative: int):
	tile_map.set_cell(0, at, source, atlas, alternative)
	controller.retile(at)
	combat._breakables_read = false
	controller.update_points_weight()


func barrel(at: Vector2i):
	tile_map.set_cell(0, at, 0, BARREL)
	controller.retile(at)
	combat._breakables_read = false
	controller.update_points_weight()


func said(what: String) -> int:
	return lines.filter(func(line): return line.contains(what)).size()


func skill_of(key: String) -> SkillDefinition:
	return SkillDatabase.skills[key]


func physical(comb: Dictionary) -> int:
	return combat.stat_of(comb, Stats.Type.PHYSICAL)


## The brief's: clamp(floor(3 x Physical / requirement), 3, 12), twice that for whoever anything is a weapon to; 0 without the Physical.
func brief_reach(strength: int, need: int, doubled: bool) -> int:
	if strength < need:
		return 0
	return clampi(int(floor(3.0 * strength / need)), 3, 12) * (2 if doubled else 1)


## What a blow of `raw` takes off somebody with `defense`.
func after_defense(raw: float, defense: int) -> int:
	return maxi(roundi(raw * 40.0 / (40.0 + defense)), 1)


func defense_of(comb: Dictionary) -> int:
	return combat.stat_of(comb, Stats.Type.DEFENSE)


## What is left of somebody's health is put back to all of it, and what is on them taken off.
func well_again():
	for comb in combat.combatants:
		if comb.has("stats") and comb.get("alive", false) and not comb.has("object"):
			comb.hp = 900
			comb.status_effects = []


## --- Throwing ---


func who_can_throw_what(level: int):
	log_line("======== Level %d ========" % level)
	var throw := skill_of("throw")
	for key in PARTY:
		var comb := who(key)
		var strength := physical(comb)
		var doubled: bool = key == "enfina" and level >= 16
		var row := []
		var apart := []
		for name in THINGS:
			var it: Dictionary = combat.create_combatant(load("res://data/objects/%s.tres" % name), name)
			var wanted := brief_reach(strength, THINGS[name], doubled)
			if trial.reach_of(comb, it) != wanted or (trial.throw_refusal(comb, throw, it) == "") != (wanted > 0):
				apart.append("%s: %d, not %d" % [it.name, trial.reach_of(comb, it), wanted])
			var hits: float = combat.power_behind(comb, trial.blow_of(comb, throw, it)) * trial.blow_of(comb, throw, it).ability_modifier
			if not is_equal_approx(hits, strength * MODIFIERS[name] * (2.0 if doubled else 1.0)):
				apart.append("%s hits for %s" % [it.name, hits])
			row.append("%s %d" % [it.name, wanted])
		for name in NOT_YET:
			var object := BattleObjectDefinition.new()
			object.name = name
			object.physical_to_move = NOT_YET[name]
			var it: Dictionary = combat.create_combatant(object, name)
			var wanted := brief_reach(strength, NOT_YET[name], doubled)
			if trial.reach_of(comb, it) != wanted:
				apart.append("%s: %d, not %d" % [name, trial.reach_of(comb, it), wanted])
			row.append("%s %d" % [name, wanted])
		ok(apart.is_empty(), "%s, Physical %d: %s" % [comb.name, strength, ", ".join(row)], "; ".join(apart))
	if level == 1:
		ok(PARTY.all(func(key): return trial.reach_of(who(key), combat.create_combatant(load("res://data/objects/gale_urn.tres"), "gale_urn")) == 0),
			"at level 1 nobody can throw even an urn")
	if level == 18:
		ok(is_reach("enfina", [8, 6, 6, 6, 0]), "Enfina at 18: an urn 8 tiles, a keg and a barrel 6, no cauldron")
	if level == 54:
		ok(is_reach("enfina", [20, 16, 16, 14, 10]) and is_reach("cyrus", [5, 4, 4, 3, 0]), "at 54: Enfina 20, 16, 14 and 10 for a cauldron; Cyrus 5, 4 and 3")
	if level == 64:
		ok(is_reach("enfina", [24, 20, 20, 16, 12]) and is_reach("cyrus", [6, 5, 5, 4, 3]), "at 64: Enfina 24, 20, 16 and 12; Cyrus 6, 5, 4 and 3")
	log_line("")


## Whether `key` throws the five THINGS as far as `far` says, in their order.
func is_reach(key: String, far: Array) -> bool:
	var got := THINGS.keys().map(func(name): return trial.reach_of(who(key), combat.create_combatant(load("res://data/objects/%s.tres" % name), name)))
	if got != far:
		log_line("        %s reaches %s" % [key, got])
	return got == far


func who_is_offered_it():
	log_line("======== Offered ========")
	clear()
	for comb in combat.combatants:
		comb.skill_list.erase("throw")
	trial.offer()
	ok(not who("enfina").skill_list.has("throw"), "with nothing about to throw, nobody has Throw")
	var brazier := thing("brazier", spot(8, 2))
	trial.offer()
	ok(not who("enfina").skill_list.has("throw"), "nor with nothing but what is fixed")
	brazier.alive = false
	barrel(spot(8, 2))
	trial.offer()
	ok(PARTY.all(func(key): return who(key).skill_list.has("throw")), "a barrel of the map is enough for all four")
	ok(not foes().any(func(foe): return foe.skill_list.has("throw")), "and the other side has not got it")
	ok(PARTY.all(func(key): return combat.main_skills_of(who(key)).has("throw")), "it is a main action, in the bar")
	trial.offer()
	ok(who("enfina").skill_list.count("throw") == 1, "once, however often it is offered")
	ok(not CombatantDatabase.combatants.enfina.skills.has("throw") and not str(Campaign.party_state).contains("throw"), "and is not kept as one of hers")
	log_line("")


func what_cannot_be_thrown():
	log_line("======== What cannot be thrown ========")
	clear()
	var throw := skill_of("throw")
	var enfina := who("enfina")
	turn_for(enfina, spot(8, 2))
	var cauldron := thing("tar_cauldron", spot(9, 2))
	ok(combat.refusal_for(enfina, throw, cauldron.position) == "The %s takes 40 Physical to throw, and %s has %d" % [cauldron.name, enfina.name, physical(enfina)],
		"too heavy, and by how much", combat.refusal_for(enfina, throw, cauldron.position))
	cauldron.alive = false
	var brazier := thing("brazier", spot(9, 2))
	ok(combat.refusal_for(enfina, throw, brazier.position) == "The %s cannot be moved" % brazier.name, "a brazier is fixed where it stands",
		combat.refusal_for(enfina, throw, brazier.position))
	brazier.alive = false
	ok(combat.refusal_for(enfina, throw, spot(9, 2)) == "Nothing there to throw", "nothing there", combat.refusal_for(enfina, throw, spot(9, 2)))
	put(who("barbarian"), spot(9, 2))
	ok(combat.refusal_for(enfina, throw, spot(9, 2)) == "Nothing there to throw", "nor is somebody a thing", combat.refusal_for(enfina, throw, spot(9, 2)))
	barrel(spot(8, 1))
	ok(combat.refusal_for(enfina, throw, spot(8, 1)) == "", "a barrel beside her can be thrown", combat.refusal_for(enfina, throw, spot(8, 1)))
	put(who("barbarian"), spot(8, 1))
	ok(combat.refusal_for(enfina, throw, spot(8, 1)) == "Somebody is standing on the Barrel", "but not with somebody on it", combat.refusal_for(enfina, throw, spot(8, 1)))
	var far := thing("powder_keg", spot(8, 5))
	controller.set_selected_skill("throw")
	controller.begin_target_selection()
	ok(controller.refusal_at(far.position, far) != "", "nor one that is not beside her", controller.refusal_at(far.position, far))
	controller.cancel_skill_selection(true)
	var wall := thing("breakable_wall", spot(7, 2))
	ok(combat.refusal_for(enfina, throw, wall.position).ends_with("cannot be moved"), "a wall stays a wall", combat.refusal_for(enfina, throw, wall.position))
	# Told nothing of somebody out of sight: the ground they stand on is open to throw to, as any is.
	clear()
	turn_for(enfina, spot(8, 2))
	var keg := thing("powder_keg", spot(9, 2))
	var before: Array = trial.destinations(enfina, throw, keg)
	var foe := who("barbarian")
	put(foe, spot(11, 2))
	combat.set_hidden(foe, true)
	ok(trial.destinations(enfina, throw, keg).has(spot(11, 2)) and trial.destinations(enfina, throw, keg).size() == before.size(), "somebody hidden is not given away by where it can go")
	ok(trial.outcome(enfina, throw, keg, spot(11, 2)).struck.is_empty() and trial.outcome(enfina, throw, keg, spot(11, 2)).hurt.is_empty(), "nor by what it would do there")
	ok(foe.position == spot(11, 2) and keg.position == spot(9, 2), "and everything is where it was")
	combat.set_hidden(foe, false)
	log_line("")


func thrown_on_open_ground():
	log_line("======== Thrown on open ground ========")
	clear()
	var enfina := who("enfina")
	var foe := who("barbarian")
	turn_for(enfina, spot(3, 2))
	put(foe, spot(9, 1))
	var keg := thing("powder_keg", spot(4, 2))
	trial.offer()
	combat.game_ui.refresh_action_buttons()
	var told: String = await click_with("throw", keg.position, false, spot(9, 2))
	ok(told == "", "chosen from the bar, clicked, and clicked again where it goes: six tiles", told)
	ok(not keg.alive and fallen.count(keg) == 1, "it breaks where it lands, once")
	ok(said("The powder keg goes up!") == 1, "and goes up, once", str(said("The powder keg goes up!")))
	ok(900 - foe.hp == after_defense(40.0, defense_of(foe)), "whoever is beside it there is caught by it", "%d, not %d" % [900 - foe.hp, after_defense(40.0, defense_of(foe))])
	ok(enfina.hp == 900, "she is not, where she stands")
	ok(enfina.skill_used_this_turn and not enfina.secondary_used_this_turn, "it was her main action")
	ok(said("throws the") == 1, "the log says it", str(lines.slice(0, 3)))
	turn_for(enfina, spot(3, 2))
	var again := thing("powder_keg", spot(4, 2))
	told = await click_with("throw", again.position, false, spot(10, 2))
	ok(told == "Too far to throw the %s" % again.name and again.alive and not enfina.skill_used_this_turn, "seven tiles is too far, and costs nothing", told)
	log_line("")


func thrown_at_somebody():
	log_line("======== Thrown at somebody ========")
	clear()
	var enfina := who("enfina")
	var foe := who("barbarian")
	turn_for(enfina, spot(3, 2))
	put(foe, spot(8, 2))
	var keg := thing("powder_keg", spot(4, 2))
	var strikes := after_defense(physical(enfina) * 0.6 * 2.0, defense_of(foe))
	var blast := after_defense(40.0, defense_of(foe))
	var told: String = await click_with("throw", keg.position, false, foe.position)
	ok(told == "", "at somebody", told)
	ok(900 - foe.hp == strikes + blast, "the impact, and then it goes off beside them", "%d: %d and %d" % [900 - foe.hp, strikes, blast])
	ok(foe.position == spot(8, 2), "they are where they were")
	clear()
	turn_for(enfina, spot(3, 2))
	put(foe, spot(8, 2))
	foe["accuracy"] = 0
	enfina["accuracy"] = -500
	keg = thing("powder_keg", spot(4, 2))
	await click_with("throw", keg.position, false, foe.position)
	ok(foe.hp < 900, "it is not rolled for")
	enfina["accuracy"] = 200
	# The weapon in the thrower's hand is nothing to it.
	var at_hand: int = enfina.weapon_base
	var with_this := 900 - int(foe.hp)
	enfina["weapon_base"] = at_hand + 40
	clear()
	turn_for(enfina, spot(3, 2))
	put(foe, spot(8, 2))
	keg = thing("powder_keg", spot(4, 2))
	await click_with("throw", keg.position, false, foe.position)
	ok(900 - foe.hp == with_this, "forty more on her weapon, and it lands no harder", "%d, before %d" % [900 - foe.hp, with_this])
	enfina["weapon_base"] = at_hand
	# Nor is what is wrong with her grip on it: Disarmed halves her next weapon attack, and waits for that.
	clear()
	turn_for(enfina, spot(3, 2))
	put(foe, spot(8, 2))
	combat.put_condition(enfina, load("res://data/conditions/disarmed.tres"), 3, "a test", true)
	keg = thing("powder_keg", spot(4, 2))
	told = await click_with("throw", keg.position, false, foe.position)
	ok(told == "" and 900 - foe.hp == with_this, "Disarmed, she throws it as hard", "%s, %d" % [told, 900 - foe.hp])
	ok(enfina.status_effects.any(func(entry): return entry.get("condition") != null and entry.condition.display_name == "Disarmed"), "and is Disarmed still, for her next weapon attack")
	# One of theirs is hurt as much.
	clear()
	turn_for(enfina, spot(3, 2))
	var alithia := who("alithia")
	put(alithia, spot(8, 2))
	keg = thing("powder_keg", spot(4, 2))
	await click_with("throw", keg.position, false, alithia.position)
	ok(900 - alithia.hp == after_defense(physical(enfina) * 1.2, defense_of(alithia)) + after_defense(40.0, defense_of(alithia)), "thrown at a friend, it is as hard on them",
		str(900 - alithia.hp))
	log_line("")


func thrown_at_a_thing():
	log_line("======== Thrown at a thing ========")
	clear()
	var enfina := who("enfina")
	turn_for(enfina, spot(3, 2))
	var keg := thing("powder_keg", spot(4, 2))
	var other := thing("powder_keg", spot(8, 2))
	var foe := who("barbarian")
	put(foe, spot(8, 1))
	await click_with("throw", keg.position, false, other.position)
	ok(not keg.alive and not other.alive and fallen.count(keg) == 1 and fallen.count(other) == 1, "a keg thrown at a keg: both go, once each")
	ok(said("The powder keg goes up!") == 2, "two blasts, not three", str(said("The powder keg goes up!")))
	# The one thrown comes down beside the one it hit, and so beside the foe or not.
	ok(900 - foe.hp in [after_defense(40.0, defense_of(foe)), 2 * after_defense(40.0, defense_of(foe))], "each blast on somebody once", str(900 - foe.hp))
	clear()
	turn_for(enfina, spot(3, 2))
	keg = thing("powder_keg", spot(4, 2))
	barrel(spot(8, 2))
	await click_with("throw", keg.position, false, spot(8, 2))
	ok(combat.tile_health_of(spot(8, 2)) == 150 - roundi(physical(enfina) * 1.2 * combat.structure_factor(enfina)), "at a barrel of the map: the impact is off its health, twice for a Breaker",
		"%d of 150 left" % combat.tile_health_of(spot(8, 2)))
	clear()
	turn_for(enfina, spot(3, 2))
	barrel(spot(4, 2))
	var wall := thing("breakable_wall", spot(8, 2))
	var stands: int = wall.hp
	await click_with("throw", spot(4, 2), false, wall.position)
	ok(wall.hp == stands and wall.alive and not combat.is_breakable_tile(spot(4, 2)), "at a Cracked Wall: Throw is no blow to break one", "%d of %d" % [wall.hp, stands])
	turn_for(enfina, spot(3, 2))
	barrel(spot(4, 2))
	await click_with("hurl", spot(4, 2), false, wall.position)
	ok(wall.hp == stands - roundi(after_defense(physical(enfina) * 1.6, defense_of(wall)) * combat.structure_factor(enfina)), "Hurl is, as it has always been",
		"%d of %d" % [wall.hp, stands])
	log_line("")


## One thing at a time put half way between her and him, five tiles off with a keg in reach: what blocks flying blocks the throw, and
## nothing else does (the designer, 2026-12-25: "Whatever blocks flying should block a throw, nothing else").
func what_is_in_the_way():
	log_line("======== What is in the way ========")
	const REFUSED := "A wall or a shut door is in the way of the Powder Keg"
	var throw := skill_of("throw")
	var enfina := who("enfina")
	var foe := who("barbarian")
	var between := spot(6, 2)
	for case in [["nothing", false], ["a wall of the map's", true], ["a Cracked Wall", true], ["a Wall of Stone of the party's", true], ["a Wall of Stone of theirs", true],
			["a shut door", true], ["a wall of theirs that is not there", true], ["a wall of the party's that is not there", false],
			["a barrel of the map's", false], ["a keg", false], ["somebody", false],
			["raised ground", false], ["deep water", false]]:
		clear()
		turn_for(enfina, spot(3, 2))
		put(foe, spot(8, 2))
		var keg := thing("powder_keg", spot(3, 1))
		# What the refusal calls it is its own name, however it is written.
		var refused: String = REFUSED.replace("Powder Keg", keg.name)
		match case[0]:
			"a wall of the map's":
				paint(between, tile_map.get_cell_source_id(0, spot(-1, 0)), tile_map.get_cell_atlas_coords(0, spot(-1, 0)), 0)
			"a Cracked Wall":
				thing("breakable_wall", between)
			"a Wall of Stone of the party's":
				combat.add_combatant(combat.create_combatant(load("res://data/objects/wall_of_stone.tres"), "wall_of_stone"), 0, between)
			"a Wall of Stone of theirs":
				thing("wall_of_stone", between)
			"a shut door":
				thing("door", between)
			# Taken for a wall, it stops both; what the party calls up itself, they go through.
			"a wall of theirs that is not there":
				thing("phantom_wall", between)
			"a wall of the party's that is not there":
				combat.add_combatant(combat.create_combatant(load("res://data/objects/phantom_wall.tres"), "phantom_wall"), 0, between)
			"a barrel of the map's":
				barrel(between)
			"a keg":
				thing("powder_keg", between)
			"somebody":
				put(who("alithia"), between)
			"raised ground":
				paint(between, 0, StagePainter.FLOOR_ODD, StagePainter.RAISED_ALTERNATIVE)
			"deep water":
				paint(between, 0, WATER, 0)
		controller.refresh_occupancy()
		# Whether it is in a flier's way is asked of the flier's own walk, so the two cannot come apart.
		var flier := who("cyrus")
		put(flier, spot(5, 2))
		flier["movement_class"] = 1
		controller.update_points_weight()
		var crossed: bool = controller._passing_tiles(flier).has(between) if not controller.is_tile_blocking(between, 0) or not combat.combatants_at(between).is_empty() \
			else not controller.is_tile_blocking(between, 1)
		flier["movement_class"] = 0
		put(flier, spot(16, 5))
		if case[0] == "nothing":
			crossed = true
		var open: Array = trial.destinations(enfina, throw, keg)
		ok(open.has(foe.position) != case[1], "%s: %s" % [case[0], "stops it" if case[1] else "stops nothing"], str(open.has(foe.position)))
		ok(crossed != case[1], "  and so it does a flier", str(crossed))
		var told: String = await click_with("throw", keg.position, false, foe.position)
		if case[1]:
			ok(told == refused and keg.alive and not enfina.skill_used_this_turn and foe.hp == 900, "  the board says so, and nothing is spent", told)
			ok(open.has(spot(8, 1)) and open.has(spot(3, 5)), "  what is not behind it is open as before")
		else:
			ok(told == "" and not keg.alive and foe.hp < 900, "  and it is thrown over it", told)
	# Past a corner, as one walks and sees past it; a throw along a wall; and out of reach comes first.
	clear()
	turn_for(enfina, spot(3, 2))
	var stone := [tile_map.get_cell_source_id(0, spot(-1, 0)), tile_map.get_cell_atlas_coords(0, spot(-1, 0))]
	var keg := thing("powder_keg", spot(3, 1))
	paint(spot(4, 2), stone[0], stone[1], 0)
	paint(spot(3, 3), stone[0], stone[1], 0)
	var open: Array = trial.destinations(enfina, throw, keg)
	ok(open.has(spot(4, 3)) and open.has(spot(5, 4)), "between two walls corner to corner it goes, as a step does")
	ok(not open.has(spot(5, 2)) and not open.has(spot(3, 4)), "and not through either")
	ok(open.has(spot(4, 1)) and open.has(spot(5, 1)), "beside a wall it goes as far as past none")
	ok(trial.landing_refusal(enfina, keg, spot(16, 2)) == "Too far to throw the %s" % keg.name, "too far, before what is in the way")
	ok(trial.landing_refusal(enfina, keg, spot(5, 2)) == REFUSED.replace("Powder Keg", keg.name), "what is in the way, before whether there is room")
	log_line("")


## Thrown at the wall itself, it comes down on the side it was thrown from - what goes off there goes off there - and a wall is not
## stepped through by her Hurl either.
func on_this_side_of_it():
	log_line("======== On this side of it ========")
	clear()
	var enfina := who("enfina")
	var foe := who("barbarian")
	# Thrown from the east: the free tile looked for first is the one to the west.
	turn_for(enfina, spot(12, 2))
	var wall := []
	for y in FIELD.y - 1:
		wall.append(thing("wall_of_stone", spot(8, y)))
	controller.refresh_occupancy()
	put(foe, spot(6, 2))
	var keg := thing("powder_keg", spot(12, 1))
	var comes: Dictionary = trial.outcome(enfina, skill_of("throw"), keg, spot(8, 2))
	ok(comes.lands == spot(9, 2), "thrown at a wall, it lands before it", str(comes.lands - origin))
	ok(comes.hurt.all(func(each): return not is_same(each.who, foe)) and comes.struck.size() == 1 and is_same(comes.struck[0].who, wall[2]), "with nobody behind it caught")
	var told: String = await click_with("throw", keg.position, false, spot(8, 2))
	ok(told == "" and not keg.alive and keg.position == spot(9, 2) and foe.hp == 900, "and so it does", "%s %s" % [told, keg.position - origin])
	var foretold: int = int(comes.struck[0].damage)
	for each in comes.hurt:
		if is_same(each.who, wall[2]):
			foretold += int(each.damage)
	ok(foretold > 0 and wall[2].max_hp - wall[2].hp == foretold, "the wall takes what was foretold of it", "%d, %d foretold" % [wall[2].max_hp - wall[2].hp, foretold])
	# Her Hurl throws a thing by the same rule; somebody hurled goes where they went before, which is not this trial's to change.
	keg = thing("powder_keg", spot(12, 1))
	turn_for(enfina, spot(12, 2))
	ok(not combat.throw_destinations(enfina, skill_of("hurl"), keg).has(foe.position) and combat.throw_destinations(enfina, skill_of("hurl"), keg).has(spot(8, 3)), "a thing hurled is stopped as well")
	log_line("")


func what_her_passive_does():
	log_line("======== Anything Is a Weapon ========")
	clear()
	var enfina := who("enfina")
	var foe := who("barbarian")
	var plain: Array = enfina.passives.duplicate()
	turn_for(enfina, spot(3, 2))
	put(foe, spot(6, 2))
	var keg := thing("powder_keg", spot(4, 2))
	var with_it: Dictionary = trial.outcome(enfina, skill_of("throw"), keg, foe.position)
	enfina.passives = plain.filter(func(passive): return not passive.throws_things)
	var without: Dictionary = trial.outcome(enfina, skill_of("throw"), keg, foe.position)
	ok(trial.reach_of(enfina, keg) == 3, "without it her keg goes 3 tiles", str(trial.reach_of(enfina, keg)))
	enfina.passives = plain
	ok(trial.reach_of(enfina, keg) == 6, "with it, 6", str(trial.reach_of(enfina, keg)))
	ok(with_it.struck[0].damage == after_defense(physical(enfina) * 1.2, defense_of(foe)) and without.struck[0].damage == after_defense(physical(enfina) * 0.6, defense_of(foe)),
		"the impact is twice as hard", "%d and %d" % [with_it.struck[0].damage, without.struck[0].damage])
	ok(with_it.hurt.map(func(each): return each.damage) == without.hurt.map(func(each): return each.damage) and with_it.tiles.size() == without.tiles.size(),
		"what goes off is the same", str(with_it.hurt.map(func(each): return each.damage)))
	var urn := thing("gale_urn", spot(3, 1))
	ok(trial.outcome(enfina, skill_of("throw"), urn, spot(8, 3)).tiles.size() == 25, "an urn's wind reaches as far as it always did")
	log_line("")


func a_barrel_of_the_map():
	log_line("======== A barrel of the map ========")
	clear()
	var enfina := who("enfina")
	var foe := who("barbarian")
	turn_for(enfina, spot(3, 2))
	put(foe, spot(8, 2))
	barrel(spot(4, 2))
	combat.hurt_tile(spot(4, 2), 60)
	var count: int = combat.combatants.size()
	var told: String = await click_with("throw", spot(4, 2), false, foe.position)
	ok(told == "", "thrown", told)
	ok(not combat.is_breakable_tile(spot(4, 2)) and not controller.is_tile_blocking(spot(4, 2), 0), "there is floor where it stood")
	ok(combat.combatants.size() == count + 1 and combat.combatants.back().name == "Barrel" and not combat.combatants.back().alive, "it was a thing in the air, and broke")
	ok(900 - foe.hp == after_defense(physical(enfina) * 1.6, defense_of(foe)), "as hard as its staves are", str(900 - foe.hp))
	ok(not metrics.any(func(each): return each[0] == "tile_broken"), "it was not smashed where it stood")
	# The strewn under it, the walk through where it stood.
	turn_for(enfina, spot(3, 2))
	ok(controller.is_tile_blocking(spot(5, 5), 0) == false and combat.get_combatant_at(spot(4, 2)).is_empty(), "nobody stands there now")
	# Two side by side: one goes, the other stays a tile.
	clear()
	turn_for(enfina, spot(3, 2))
	barrel(spot(4, 2))
	barrel(spot(3, 1))
	await click_with("throw", spot(4, 2), false, spot(9, 2))
	ok(combat.is_breakable_tile(spot(3, 1)) and combat.tile_health_of(spot(3, 1)) == 150, "the one beside it is as it was")
	log_line("")


## The tar of a cauldron that broke, or {}.
func tar() -> Dictionary:
	var lying: Array = combat.zones.filter(func(zone): return zone.name == "Tar")
	return lying[0] if lying.size() == 1 else {}


## It breaks as it does what it does (the designer, 2026-12-25), and what it did to the ground round it stays there three rounds.
func the_cauldron():
	log_line("======== The Tar Cauldron ========")
	clear()
	var enfina := who("enfina")
	var foe := who("barbarian")
	var was: int = enfina.stats["physical"]
	enfina.stats["physical"] = 40
	turn_for(enfina, spot(3, 2))
	put(foe, spot(8, 2))
	var cauldron := thing("tar_cauldron", spot(4, 2))
	ok(combat.costly_ground().has(spot(4, 4)) and combat.hem_cost(enfina, spot(4, 4)) == 2, "standing, the ground round it is dear")
	var reads := aimed_at("throw", foe.position, cauldron.position)
	ok(reads.contains("Breaks where it lands, and its tar stays there for 3 rounds"), "the prompt says what becomes of it", reads)
	var comes: Dictionary = trial.outcome(enfina, skill_of("throw"), cauldron, foe.position)
	ok(comes.breaks and comes.tiles.has(foe.position) and not comes.tiles.has(spot(4, 2)), "and the board lights where its tar would lie", "%d tiles" % comes.tiles.size())
	await click_with("throw", cauldron.position, false, foe.position)
	ok(not cauldron.alive and fallen.count(cauldron) == 1, "thrown, it breaks where it lands, once", str(fallen.size()))
	ok(combat.distance_to(foe, cauldron.position) == 1, "beside whoever it hit", str(cauldron.position - origin))
	ok(900 - foe.hp == after_defense(80.0, defense_of(foe)), "with all of her Physical behind it, twice", str(900 - foe.hp))
	var lying := tar()
	ok(not lying.is_empty() and lying.turns == 3 and said("splits, and its tar stays on the ground for 3 rounds") == 1 and said("runs away") == 0,
		"its tar stays there for three rounds, and the log says so and nothing else", str(combat.zones.size()))
	if lying.is_empty():
		enfina.stats["physical"] = was
		return
	var beside: Array = lying.tiles
	ok(beside.size() == comes.tiles.size() and comes.tiles.all(func(tile): return beside.has(tile)), "over the ground the board lit", "%d and %d" % [beside.size(), comes.tiles.size()])
	ok(beside.all(func(tile): return combat.get_position_distance(tile, cauldron.position) <= 2 and controller.is_on_map(tile)), "within two tiles of where it broke")
	ok(combat.hem_cost(foe, foe.position) == 2 and combat.twice_as_dear(foe).has(foe.position), "a step on it costs twice, and the walk's reach counts it as the walk pays it")
	ok(combat.hem_cost(foe, spot(4, 2)) == 1 and combat.costly_ground().is_empty(), "and no longer where it stood")
	foe["movement_class"] = 1
	ok(combat.hem_cost(foe, foe.position) == 1 and not combat.twice_as_dear(foe).has(foe.position), "not for a flier")
	foe["movement_class"] = 0
	var ground: Array = combat.ground_said(cauldron.position)
	ok(ground.any(func(each): return each.title.contains("Tar") and str(each.lines).contains("3 more rounds") and str(each.lines).contains("costs twice")), "the pointer says what lies there", str(ground))
	# Nothing of it hurts, burns or belongs to anybody.
	hits_nobody(foe, lying)
	for round_left in [2, 1]:
		combat._zones_round_begins()
		ok(not tar().is_empty() and tar().turns == round_left, "%d to go" % round_left)
	combat._zones_round_begins()
	ok(tar().is_empty() and combat.hem_cost(foe, foe.position) == 1, "and then the ground is as it was")
	# However it breaks, and wherever it had come to: struck down where it stands, and carried off by a wind strong enough and broken there.
	clear()
	cauldron = thing("tar_cauldron", spot(8, 2))
	combat.lose_hp(cauldron, 999)
	combat.combatant_die(cauldron)
	await settle(2)
	ok(not tar().is_empty() and tar().tiles.has(spot(8, 2)) and not tar().tiles.has(spot(11, 2)), "struck down, its tar stays where it stood")
	clear()
	var prometheus := who("prometheus")
	knows(prometheus, "wind_shot")
	var clever: int = prometheus.stats["intellect"]
	prometheus.stats["intellect"] = 60
	turn_for(prometheus, spot(3, 2))
	cauldron = thing("tar_cauldron", spot(6, 2))
	var shoves: Array = combat.foresee_shoves(prometheus, skill_of("wind_shot"), combat.targets_if_aimed(prometheus, skill_of("wind_shot"), spot(6, 2)), spot(6, 2))
	var seen: Array = shoves.filter(func(shove): return is_same(shove.who, cauldron) and shove.has("sets_off"))
	await combat.use_skill("wind_shot", prometheus, spot(6, 2), false)
	await settle(2)
	ok(not cauldron.alive and cauldron.position == spot(9, 2) and not tar().is_empty() and tar().tiles.has(spot(11, 2)) and not tar().tiles.has(spot(6, 2)),
		"on a wind that breaks it, its tar is where it was carried to", "%s, %d health" % [cauldron.position - origin, cauldron.hp])
	ok(seen.size() == 1 and not tar().is_empty() and seen[0].sets_off.tiles.size() == tar().tiles.size(), "as the board lit it beforehand", str(seen.size()))
	prometheus.stats["intellect"] = clever
	enfina.stats["physical"] = was
	# In one place the ground is dear once, whatever makes it so.
	clear()
	cauldron = thing("tar_cauldron", spot(8, 2))
	var other := thing("tar_cauldron", spot(9, 2))
	combat.lose_hp(cauldron, 999)
	combat.combatant_die(cauldron)
	await settle(2)
	ok(combat.hem_cost(foe, spot(8, 3)) == 2 and other.alive, "beside another that still stands, twice and no more")
	log_line("")


## `zone` does nothing to `comb` standing in it but slow them.
func hits_nobody(comb: Dictionary, zone: Dictionary):
	var hp: int = comb.hp
	var on_them: int = comb.status_effects.size()
	combat._zones_on_their_turn(comb)
	combat.sync_zones()
	ok(comb.hp == hp and comb.status_effects.size() == on_them, "it does them no harm, and leaves nothing on them")
	ok(not combat.is_fire(zone) and combat._combatant_by_id(zone.owner_id).is_empty() and zone.gate == 0, "it is no fire and nobody's magic")


func hurl_at_a_thing():
	log_line("======== Hurl ========")
	clear()
	var enfina := who("enfina")
	var foe := who("barbarian")
	turn_for(enfina, spot(3, 2))
	put(foe, spot(8, 2))
	var keg := thing("powder_keg", spot(4, 2))
	var told: String = await click_with("hurl", keg.position, false, foe.position)
	ok(told == "" and not keg.alive, "her Hurl throws a thing by the same rules", told)
	ok(900 - foe.hp == after_defense(physical(enfina) * 1.2, defense_of(foe)) + after_defense(40.0, defense_of(foe)), "as hard", str(900 - foe.hp))
	# Somebody hurled is hurled as ever.
	clear()
	turn_for(enfina, spot(3, 2))
	put(foe, spot(4, 2))
	var three := combat.throw_destinations(enfina, skill_of("hurl"), foe)
	ok(not three.is_empty() and three.all(func(tile): return combat.distance_to(enfina, tile) <= 12), "somebody hurled goes as far as before", "%d tiles to choose of" % three.size())
	var cauldron := thing("tar_cauldron", spot(3, 1))
	ok(combat.refusal_for(enfina, skill_of("hurl"), cauldron.position).begins_with("The %s takes 40" % cauldron.name), "and what is too heavy is too heavy for Hurl",
		combat.refusal_for(enfina, skill_of("hurl"), cauldron.position))
	var cyrus := who("cyrus")
	put(cyrus, spot(11, 4))
	keg = thing("powder_keg", spot(12, 4))
	ok(combat.refusal_for(cyrus, skill_of("throw"), keg.position) == "The %s takes 25 Physical to throw, and %s has %d" % [keg.name, cyrus.name, physical(cyrus)],
		"Cyrus at 18 has not the Physical for a keg", combat.refusal_for(cyrus, skill_of("throw"), keg.position))
	log_line("")


## --- The winds ---


## `key` let go by Prometheus at `aim`, his to cast.
func casts(key: String, aim: Vector2i, him: Dictionary = {}):
	var prometheus := who("prometheus") if him.is_empty() else him
	knows(prometheus, key)
	give_turn(prometheus)
	await combat.use_skill(key, prometheus, aim, false)
	await settle(2)


func knows(comb: Dictionary, key: String):
	if not comb.skill_list.has(key):
		comb.skill_list.append(key)
	comb["level"] = 64
	comb["spell_slots"] = comb.spell_slots.map(func(_left): return 9)
	while comb.spell_slots.size() < 10:
		comb.spell_slots.append(9)


func each_wind():
	log_line("======== Each of the four ========")
	var prometheus := who("prometheus")
	for key in WINDS:
		clear()
		var skill := skill_of(key)
		var needs := int(ceil(THINGS["powder_keg"] * WINDS[key][0]))
		put(prometheus, spot(1, 2))
		var at := spot(13, 2) if WINDS[key][2] else spot(4, 2)
		var keg := thing("powder_keg", at)
		prometheus.stats["intellect"] = needs - 1
		ok(trial.wind_refusal(prometheus, skill, keg) == "it takes %d Intellect to move, and %s has %d" % [needs, prometheus.name, needs - 1],
			"%s takes %d Intellect for a keg" % [skill.name, needs], trial.wind_refusal(prometheus, skill, keg))
		prometheus.stats["intellect"] = needs
		ok(trial.wind_refusal(prometheus, skill, keg) == "", "  and with it he moves it")
		keg.hp = 900
		keg.max_hp = 900
		await casts(key, at)
		var goes: int = WINDS[key][1] * (-1 if WINDS[key][2] else 1)
		ok(keg.position == at + Vector2i(goes, 0), "  %d tiles %s" % [absi(goes), "closer" if goes < 0 else "away"], "%s to %s" % [at - origin, keg.position - origin])
		ok(keg.hp < 900 or not skill.deals_damage, "  and takes the blow as well", "%d off" % (900 - keg.hp))
		ok(not metrics.any(func(each): return each[0] == "tile_hurt"), "  nothing else is touched")
	prometheus.stats["intellect"] = 30
	log_line("")


func too_heavy_for_the_wind():
	log_line("======== Too heavy ========")
	clear()
	var prometheus := who("prometheus")
	prometheus.stats["intellect"] = 30
	put(prometheus, spot(1, 2))
	var cauldron := thing("tar_cauldron", spot(4, 2))
	cauldron.hp = 400
	cauldron.max_hp = 400
	var blow: int = combat.predict_hit(prometheus, cauldron, skill_of("wind_shot")).damage
	await casts("wind_shot", cauldron.position)
	ok(cauldron.position == spot(4, 2), "it stays where it is")
	ok(400 - cauldron.hp == blow, "and takes the whole of the blow", "%d, not %d" % [400 - cauldron.hp, blow])
	ok(said("stays where it is: it takes 60 Intellect to move, and %s has 30" % prometheus.name) == 1, "the log says why", str(lines))
	log_line("")


func run_into():
	log_line("======== What stops it ========")
	var prometheus := who("prometheus")
	var foe := who("barbarian")
	prometheus.stats["intellect"] = 60
	var strength := float(combat.base_skill_damage(prometheus, skill_of("zephyr_dart")))
	# Somebody in the way: both take it.
	clear()
	put(prometheus, spot(1, 2))
	put(foe, spot(6, 2))
	var cauldron := thing("tar_cauldron", spot(4, 2))
	cauldron.object = cauldron.object.duplicate()
	cauldron.object.physical_to_move = 20
	cauldron.hp = 900
	cauldron.max_hp = 900
	var blow: int = combat.predict_hit(prometheus, cauldron, skill_of("zephyr_dart")).damage
	await casts("zephyr_dart", cauldron.position)
	ok(cauldron.position == spot(5, 2), "it stops beside them", str(cauldron.position - origin))
	ok(900 - foe.hp == after_defense(strength, defense_of(foe)), "they are hurt by it", "%d, not %d" % [900 - foe.hp, after_defense(strength, defense_of(foe))])
	ok(900 - cauldron.hp == blow + after_defense(strength, defense_of(cauldron)), "and it by them, besides the dart", "%d, not %d and %d" % [900 - cauldron.hp, blow, after_defense(strength, defense_of(cauldron))])
	# A wall.
	clear()
	put(prometheus, spot(12, 2))
	cauldron = thing("tar_cauldron", spot(16, 2))
	cauldron.object = cauldron.object.duplicate()
	cauldron.object.physical_to_move = 20
	cauldron.hp = 900
	cauldron.max_hp = 900
	await casts("zephyr_dart", cauldron.position)
	ok(cauldron.position == spot(17, 2) and 900 - cauldron.hp == blow + after_defense(strength, defense_of(cauldron)), "against a wall, it alone", "%d off at %s" % [900 - cauldron.hp, cauldron.position - origin])
	# A keg broken by the dart goes off where it has come to, not where it stood.
	clear()
	put(prometheus, spot(1, 2))
	var alithia := who("alithia")
	put(alithia, spot(5, 1))
	put(foe, spot(8, 1))
	var keg := thing("powder_keg", spot(5, 2))
	await casts("zephyr_dart", keg.position)
	ok(not keg.alive and fallen.count(keg) == 1 and said("The powder keg goes up!") == 1, "a keg the dart breaks goes off once")
	ok(alithia.hp == 900 and foe.hp < 900, "where it has come to: not on her, beside whom it stood, but on them", "%d and %d" % [alithia.hp, foe.hp])
	# A wall, and then another thing into it: once each, the first against the wall and the second against the first.
	clear()
	put(prometheus, spot(9, 2))
	var pair := []
	for x in [15, 16]:
		var it := thing("tar_cauldron", spot(x, 2))
		it.object = it.object.duplicate()
		it.object.physical_to_move = 20
		it.hp = 900
		it.max_hp = 900
		pair.append(it)
	strength = float(combat.base_skill_damage(prometheus, skill_of("wind_shot")))
	blow = combat.predict_hit(prometheus, pair[0], skill_of("wind_shot")).damage
	await casts("wind_shot", spot(15, 2))
	ok(pair[1].position == spot(17, 2) and pair[0].position == spot(16, 2), "two in a line, the first to the wall and the second behind it", str(pair.map(func(it): return it.position - origin)))
	var once := blow + after_defense(strength, defense_of(pair[0]))
	ok(pair.all(func(it): return 900 - it.hp == once), "each hurt by the blow and by one collision", "%s, once %d" % [pair.map(func(it): return 900 - it.hp), once])
	# Ice underfoot, as for anybody shoved: twice as far.
	clear()
	put(prometheus, spot(1, 2))
	var slider := thing("gale_urn", spot(4, 2))
	slider.hp = 900
	slider.max_hp = 900
	combat.iced[spot(4, 2)] = 99
	await casts("zephyr_dart", slider.position)
	ok(slider.position == spot(10, 2), "from ice, six tiles in place of three", str(slider.position - origin))
	combat.iced.clear()
	log_line("")


func several_at_once():
	log_line("======== Several at once ========")
	clear()
	var prometheus := who("prometheus")
	prometheus.stats["intellect"] = 60
	put(prometheus, spot(1, 2))
	var made := []
	for at in [spot(5, 2), spot(4, 2), spot(6, 2), spot(5, 1), spot(5, 3)]:
		var it := thing("tar_cauldron", at)
		it.object = it.object.duplicate()
		it.object.physical_to_move = 20
		it.hp = 900
		it.max_hp = 900
		made.append(it)
	var was := made.map(func(it): return it.position)
	await casts("wind_shot", spot(5, 2))
	var went := made.map(func(it): return it.position)
	ok(range(5).all(func(i): return combat.get_position_distance(was[i], went[i]) == (3 if i < 3 else combat.get_position_distance(was[i], went[i])) and was[i] != went[i]),
		"all five in its area go", str(range(5).map(func(i): return "%s to %s" % [was[i] - origin, went[i] - origin])))
	var tiles := {}
	for at in went:
		tiles[at] = true
	ok(tiles.size() == 5, "no two of them to one tile")
	ok(range(3).all(func(i): return went[i] == was[i] + Vector2i(3, 0)), "those in a line three tiles on, nothing run into on the way")
	ok(made.slice(0, 3).all(func(it): return it.hp == made[0].hp), "each hurt by the blow alone", str(made.map(func(it): return 900 - it.hp)))
	log_line("")


func one_after_another():
	log_line("======== One sets off the next ========")
	clear()
	var prometheus := who("prometheus")
	prometheus.stats["intellect"] = 60
	put(prometheus, spot(1, 2))
	var foe := who("barbarian")
	put(foe, spot(9, 3))
	var kegs := [thing("powder_keg", spot(4, 2)), thing("powder_keg", spot(5, 2)), thing("powder_keg", spot(8, 2)), thing("powder_keg", spot(9, 2))]
	await casts("wind_shot", spot(4, 2))
	ok(kegs.all(func(keg): return not keg.alive and fallen.count(keg) == 1), "two carried into two more: all four go, once each", str(kegs.map(func(keg): return fallen.count(keg))))
	ok(said("The powder keg goes up!") == 4, "four blasts", str(said("The powder keg goes up!")))
	ok(900 - foe.hp == after_defense(40.0, defense_of(foe)), "and whoever stands beside the last is caught by that one, once", str(900 - foe.hp))
	# An urn carried among kegs, and somebody thrown by it.
	clear()
	put(prometheus, spot(1, 2))
	put(foe, spot(8, 1))
	var urn := thing("gale_urn", spot(4, 2))
	var keg := thing("powder_keg", spot(8, 2))
	await casts("zephyr_dart", urn.position)
	ok(not urn.alive and fallen.count(urn) == 1, "an urn bursts where it is carried to")
	ok(said("The urn bursts") == 1 and said("The powder keg goes up!") <= 1, "nothing goes off twice", str(lines))
	log_line("        the keg beside it %s, the foe at %s" % ["stands" if keg.alive else "went off", foe.position - origin])
	log_line("")


func drawn_in():
	log_line("======== Drawn in ========")
	clear()
	var prometheus := who("prometheus")
	prometheus.stats["intellect"] = 60
	put(prometheus, spot(1, 2))
	var keg := thing("powder_keg", spot(8, 2))
	keg.hp = 900
	keg.max_hp = 900
	await casts("wind_vacuum", keg.position)
	ok(keg.position == spot(2, 2), "nine tiles would be past him: it stops beside him", str(keg.position - origin))
	ok(prometheus.hp == 900, "and does him no harm")
	clear()
	put(prometheus, spot(1, 2))
	put(who("alithia"), spot(6, 2))
	keg = thing("powder_keg", spot(9, 2))
	keg.hp = 900
	keg.max_hp = 900
	var blow: int = combat.predict_hit(prometheus, keg, skill_of("wind_vacuum")).damage
	await casts("wind_vacuum", keg.position)
	ok(keg.position == spot(7, 2) and who("alithia").hp == 900 and 900 - keg.hp == blow, "somebody in the way stops it, and a pull hurts nobody",
		"%s, %d and %d" % [keg.position - origin, 900 - who("alithia").hp, 900 - keg.hp])
	log_line("")


func a_barrel_on_the_wind():
	log_line("======== A barrel of the map, carried ========")
	clear()
	var prometheus := who("prometheus")
	prometheus.stats["intellect"] = 60
	put(prometheus, spot(1, 2))
	barrel(spot(4, 2))
	barrel(spot(5, 2))
	var blow: int = combat.tile_blow(prometheus, skill_of("wind_shot"))
	await casts("wind_shot", spot(4, 2))
	var off: Array = combat.combatants.filter(func(comb): return comb.get("combatant_key", "") == "wooden_barrel" and comb.alive)
	ok(off.size() == 2 and not combat.is_breakable_tile(spot(4, 2)) and not combat.is_breakable_tile(spot(5, 2)), "both are off the map", str(off.map(func(comb): return comb.position - origin)))
	ok(off.all(func(comb): return comb.hp == 150 - blow and comb.max_hp == 150), "each took the blow, once", "%s, a blow of %d" % [off.map(func(comb): return comb.hp), blow])
	ok(off.map(func(comb): return comb.position) == [spot(8, 2), spot(7, 2)] or off.map(func(comb): return comb.position) == [spot(7, 2), spot(8, 2)], "three tiles on")
	ok(off.all(func(comb): return comb.id >= 0 and not comb.has("of_tile")), "a thing like any other now")
	# With something solid right behind it, it stays a barrel of the map: the blow, and running into it.
	clear()
	prometheus.stats["intellect"] = 45
	put(prometheus, spot(13, 2))
	barrel(spot(17, 2))
	blow = combat.tile_blow(prometheus, skill_of("wind_shot"))
	await casts("wind_shot", spot(17, 2))
	var strength := float(combat.base_skill_damage(prometheus, skill_of("wind_shot")))
	ok(combat.is_breakable_tile(spot(17, 2)) and combat.tile_health_of(spot(17, 2)) == 150 - blow - after_defense(strength, 0), "against a wall it stands where it was, hurt by both",
		"%d left: %d and %d" % [combat.tile_health_of(spot(17, 2)), blow, after_defense(strength, 0)])
	log_line("")


func what_stays():
	log_line("======== What stays where it is ========")
	clear()
	var prometheus := who("prometheus")
	prometheus.stats["intellect"] = 200
	put(prometheus, spot(1, 2))
	var brazier := thing("brazier", spot(4, 2))
	var wall := thing("breakable_wall", spot(5, 2))
	var stands := [brazier.position, wall.position]
	await casts("wind_shot", spot(4, 2))
	ok([brazier.position, wall.position] == stands, "a brazier and a wall, whatever his Intellect")
	# The one somebody stands on.
	clear()
	prometheus.stats["intellect"] = 60
	put(prometheus, spot(1, 2))
	barrel(spot(4, 2))
	put(who("alithia"), spot(4, 2))
	await casts("wind_shot", spot(5, 2))
	ok(combat.is_breakable_tile(spot(4, 2)), "a barrel with somebody on it")
	# Reinforced: nothing of his touches it, as ever.
	clear()
	put(prometheus, spot(1, 2))
	var keg := thing("powder_keg", spot(4, 2))
	keg.object = keg.object.duplicate()
	keg.object.reinforced = true
	ok(combat.refusal_for(prometheus, skill_of("zephyr_dart"), keg.position) != "", "a reinforced thing refuses the dart as it always has", combat.refusal_for(prometheus, skill_of("zephyr_dart"), keg.position))
	# A Gate Nade of one of them is thrown, and moves nothing.
	var nade = ItemDatabase.items.values().filter(func(item): return item is GateNadeDefinition and item.cast != null and WINDS.has(Combat.skill_key_of(item.cast)))
	ok(nade.all(func(item): return not trial.carries(item)), "%d Gate Nades of theirs move nothing" % nade.size())
	log_line("")


func a_wind_kept_ready():
	log_line("======== Kept ready ========")
	clear()
	var prometheus := who("prometheus")
	var foe := who("barbarian")
	prometheus.stats["intellect"] = 60
	put(prometheus, spot(1, 2))
	put(foe, spot(5, 2))
	knows(prometheus, "wind_shot")
	give_turn(prometheus)
	var keg := thing("powder_keg", spot(6, 2))
	keg.hp = 900
	keg.max_hp = 900
	barrel(spot(5, 1))
	ok(combat.ready_action(prometheus, "wind_shot", SkillDefinition.Trigger.CASTS), "Wind Shot kept ready", str(lines.slice(-1)))
	prometheus.reaction_used = false
	if prometheus.has("readied"):
		await combat._fire_readied(prometheus, foe, "a test")
		await settle(4)
		ok(keg.position == spot(9, 2) and 900 - keg.hp > 0, "let go at somebody beside a keg, it carries the keg", "%s, %d off" % [keg.position - origin, 900 - keg.hp])
		ok(combat.is_breakable_tile(spot(5, 1)) and combat.tile_health_of(spot(5, 1)) == 150, "and leaves the barrels of the map alone, as a readied move has always done")
	log_line("")


## --- What aiming shows ---


## The prompt with the pointer on `tile`, `key` being aimed.
func aimed_at(key: String, tile: Vector2i, picked: Vector2i = NOWHERE) -> String:
	controller.set_selected_skill(key, false)
	controller.begin_target_selection()
	if picked != NOWHERE:
		controller.aim_click(picked)
	controller._preview_hits(tile)
	var reads := prompt_reads()
	controller.cancel_skill_selection(true)
	return reads


func what_the_prompt_says():
	log_line("======== What it says ========")
	clear()
	var enfina := who("enfina")
	var foe := who("barbarian")
	turn_for(enfina, spot(3, 2))
	put(foe, spot(8, 2))
	var keg := thing("powder_keg", spot(4, 2))
	var reads := aimed_at("throw", keg.position)
	ok(reads.contains("Takes 25 Physical to throw: %s has 30" % enfina.name), "what it takes and what she has", reads)
	ok(reads.contains("Goes up to 6 tiles") and reads.contains("Whoever it hits takes 36 Physical damage, before Defense"), "how far and how hard")
	ok(reads.contains("Anything Is a Weapon: twice the distance, twice the impact"), "what her passive makes of it")
	ok(reads.contains("Breaks where it lands, and goes off"), "and that it breaks")
	reads = aimed_at("throw", foe.position, keg.position)
	ok(reads.contains("%d damage" % after_defense(36.0, defense_of(foe))) and reads.contains("As it goes off: %d damage" % after_defense(40.0, defense_of(foe))), "over somebody, the impact and what goes off", reads)
	ok(reads.count(foe.name) == 1, "in one row", reads)
	reads = aimed_at("throw", spot(14, 2), keg.position)
	ok(reads.contains("Too far to throw the %s" % keg.name), "too far, said so", reads)
	# Whoever it could reach from here is marked as for any other move, and whoever it would reach from there the more so.
	var alithia := who("alithia")
	put(alithia, spot(12, 2))
	for key in ["throw", "hurl"]:
		knows(enfina, key)
		var called := skill_of(key).name
		controller.set_selected_skill(key, false)
		controller.begin_target_selection()
		controller._refresh_target_cues()
		ok(controller._target_cues.is_empty(), "%s: nobody marked before the keg is picked up" % called, str(controller._target_cues))
		controller.aim_click(keg.position)
		controller._refresh_target_cues()
		ok(controller._target_cues.get(foe.id, 0) == 1 and not controller._target_cues.has(alithia.id), "%s: then whoever it could be thrown at, and not who is too far" % called,
			str(controller._target_cues))
		controller._preview_hits(spot(8, 3))
		controller._refresh_target_cues()
		ok(controller._target_cues.get(foe.id, 0) == 2, "%s: beside them, they are in what goes off" % called, str(controller._target_cues))
		controller.cancel_skill_selection(true)
	bench()
	turn_for(enfina, spot(3, 2))
	put(foe, spot(8, 2))
	var brazier := thing("brazier", spot(3, 1))
	reads = aimed_at("throw", brazier.position)
	ok(reads.contains("The %s cannot be moved" % brazier.name), "a brazier", reads)
	var cauldron := thing("tar_cauldron", spot(2, 2))
	reads = aimed_at("throw", cauldron.position)
	ok(reads.contains("takes 40 Physical to throw, and") and not reads.contains("Goes up to"), "and what is too heavy", reads)
	# The winds.
	clear()
	var prometheus := who("prometheus")
	prometheus.stats["intellect"] = 60
	put(prometheus, spot(1, 2))
	knows(prometheus, "zephyr_dart")
	put(foe, spot(8, 1))
	turn_for(prometheus, spot(1, 2))
	keg = thing("powder_keg", spot(5, 2))
	reads = aimed_at("zephyr_dart", keg.position)
	ok(reads.contains("Shoved 3 tiles") and reads.contains("As it goes off: %d damage" % after_defense(40.0, defense_of(foe))), "a keg on the wind: how far, and on whom it goes off there", reads)
	prometheus.stats["intellect"] = 30
	reads = aimed_at("zephyr_dart", keg.position)
	ok(reads.contains("Stays put: it takes 50 Intellect to move, and %s has 30" % prometheus.name), "or why it stays", reads)
	prometheus.stats["intellect"] = 60
	turn_for(prometheus, spot(1, 4))
	barrel(spot(5, 4))
	put(who("alithia"), spot(7, 4))
	knows(prometheus, "wind_shot")
	reads = aimed_at("wind_shot", spot(5, 4))
	ok(reads.contains("Barrel") and reads.contains("Shoved 1 tile, into %s" % who("alithia").name) and reads.contains("Run into: %d damage" % after_defense(roundi(66.0 * 1.2), defense_of(who("alithia")))),
		"a barrel of the map: what stops it, and what that costs them", reads)
	# With no move chosen, the pointer; and the sheet; and the tooltips.
	var ground: Array = combat.ground_said(spot(5, 4))
	ok(ground.any(func(each): return each.lines.any(func(line): return line.contains("Thrown with Physical 30 or more: %s, up to 6 tiles" % enfina.name))), "the pointer says who could throw it", str(ground.map(func(each): return each.lines)))
	ok(combat.ground_said(keg.position).any(func(each): return each.title == keg.name and each.lines[0].begins_with("Thrown with Physical 25")), "a keg too")
	var rows: Array = trial.sheet_rows(keg)
	ok(rows[0] == ["Throw", "25 Physical"] and rows[1][1] == "The thrower's Physical x0.6. It breaks." and rows[2][1] == "Gust Blast 25, Wind Vacuum 25, Wind Shot 38, Zephyr Dart 50", "its sheet", str(rows))
	var tip: String = combat.game_ui.build_skill_tooltip(skill_of("throw"), enfina)
	ok(tip.contains("Distance: 3 x your Physical") and tip.contains("twice that distance, from 6 to 24 tiles") and tip.contains("Targets: Things on the map") and not tip.contains("Base Damage"), "Throw's tooltip", tip.replace("\n", " / "))
	tip = combat.game_ui.build_skill_tooltip(skill_of("wind_shot"), prometheus)
	ok(tip.contains("Things on the map go 3 tiles away, if your Intellect is at least 1.5 times what they take to throw"), "Wind Shot's", tip.replace("\n", " / "))
	# What the pointer says of a thing already is added to, not said twice; and what is thrown by being used is left to that.
	clear()
	turn_for(enfina, spot(8, 2))
	var tree := thing("sacred_tree", spot(9, 2))
	var of_it: Array = combat.ground_said(tree.position).filter(func(each): return each.title == tree.name)
	ok(of_it.size() == 1 and of_it[0].lines.size() > 1 and of_it[0].lines.count("Cannot be moved") == 1, "a Sacred Tree: one entry, with what was said of it before", str(of_it))
	var fruit := thing("rotten_fruit", spot(7, 2))
	of_it = combat.ground_said(fruit.position).filter(func(each): return each.title == fruit.name)
	ok(of_it.size() == 1 and of_it[0].lines[0].begins_with("Use it from beside it to throw it") and not str(of_it).contains("Cannot be moved"), "a Rotten Fruit: as before", str(of_it))
	ok(trial.sheet_rows(fruit).is_empty(), "with nothing of this on its sheet")
	ok(combat.refusal_for(enfina, skill_of("throw"), fruit.position) == "The %s is thrown by using it" % fruit.name, "and Throw says how it is thrown", combat.refusal_for(enfina, skill_of("throw"), fruit.position))
	reads = aimed_at("throw", fruit.position)
	ok(reads.count("is thrown by using it") == 1 and not reads.contains("cannot be moved"), "once, in the prompt too", reads)
	log_line("")


## --- What aiming shows is what happens ---


## Everybody and every thing on the field, as they stand: name and id -> [tile, health, alive].
func standing() -> Dictionary:
	var found := {}
	for comb in combat.combatants:
		if comb.get("alive", false) or fallen.any(func(other): return is_same(other, comb)):
			found[comb.id] = [comb.name, comb.position, comb.hp, comb.alive]
	return found


## A board of its own for `seed`: things, barrels, and four people among them, in a corner of the field small enough that they run into
## one another. Returns [things, barrels' tiles].
func scattered(roll: RandomNumberGenerator, caster: Dictionary, caster_at: Vector2i) -> Array:
	clear()
	put(caster, caster_at)
	var open_tiles := []
	for x in range(2, 12):
		for y in range(0, 6):
			if spot(x, y) != caster_at:
				open_tiles.append(spot(x, y))
	var take := func() -> Vector2i: return open_tiles.pop_at(roll.randi() % open_tiles.size())
	var made := []
	for i in roll.randi_range(2, 6):
		made.append(thing(["powder_keg", "powder_keg", "gale_urn", "tar_cauldron", "bait_keg"][roll.randi() % 5], take.call()))
	var barrels := []
	for i in roll.randi_range(0, 4):
		barrels.append(take.call())
		barrel(barrels.back())
	for comb in [who("barbarian"), who("ranger"), who("alithia"), who("cyrus")]:
		if not is_same(comb, caster):
			put(comb, take.call())
	# Now and then one of the other side has little enough left to fall to it, and is no longer there for what comes after.
	for comb in [who("barbarian"), who("ranger")]:
		if roll.randf() < 0.3:
			comb.hp = 60
	return [made, barrels]


## Nobody's nerve, praise or lunge gets in the way of a check of numbers alone.
func compare(label: String, before: Dictionary, barrels: Array, expected: Dictionary, gone: Array) -> Array:
	var apart := []
	for id in before:
		var comb: Dictionary = combat.combatant_with_id(id)
		var lost: int = before[id][2] - comb.hp
		var wanted: Dictionary = expected.get(id, {})
		var falls: bool = gone.has(id) if comb.has("object") else int(wanted.get("lost", 0)) >= int(before[id][2])
		if comb.alive == falls:
			apart.append("%s at %s %s, not foreseen" % [comb.name, before[id][1] - origin, "stands" if comb.alive else "is gone"])
			continue
		if not comb.alive:
			continue
		if lost != int(wanted.get("lost", 0)):
			apart.append("%s lost %d, not %d" % [comb.name, lost, wanted.get("lost", 0)])
		if comb.position != wanted.get("to", before[id][1]):
			apart.append("%s to %s, not %s" % [comb.name, comb.position - origin, wanted.get("to", before[id][1]) - origin])
	return apart


## What `entries` (Combat.foresee_shoves) and the blows foretell, by id: {"lost", "to"}.
func add_to(expected: Dictionary, who_it_is: Dictionary, lost: int, to = null):
	var entry: Dictionary = expected.get(who_it_is.id, {"lost": 0, "to": who_it_is.position})
	entry.lost += lost
	if to != null:
		entry.to = to
	expected[who_it_is.id] = entry


func shoves_foretell(expected: Dictionary, shoves: Array):
	for shove in shoves:
		add_to(expected, shove.who, shove.damage, shove.to if shove.to != shove.from else null)
		if not shove.into.is_empty():
			add_to(expected, shove.into, shove.bump)
		if shove.has("sets_off"):
			for each in shove.sets_off.hurt:
				add_to(expected, each.who, each.damage)


func as_foreseen_winds():
	log_line("======== What aiming shows is what happens: the winds ========")
	var began := Time.get_ticks_msec()
	var prometheus := who("prometheus")
	var played := 0
	var moved := 0
	var broke := 0
	var apart := 0
	for key in WINDS:
		knows(prometheus, key)
	for board in 120:
		var roll := RandomNumberGenerator.new()
		roll.seed = 7000 + board
		var made: Array = scattered(roll, prometheus, spot(roll.randi_range(0, 4), roll.randi_range(0, 5)))
		prometheus.stats["intellect"] = [30, 45, 60, 85][roll.randi() % 4]
		give_turn(prometheus)
		var key: String = WINDS.keys()[board % 4]
		var skill := skill_of(key)
		var aims: Array = made[0].map(func(it): return it.position) + made[1]
		var within: Array = combat.get_range_tiles(skill, prometheus.position, 0, prometheus)
		aims = aims.filter(func(tile): return within.has(tile) and controller_refuses(key, tile) == "")
		if aims.is_empty():
			continue
		var aim: Vector2i = aims[roll.randi() % aims.size()]
		var targets: Array = combat.targets_if_aimed(prometheus, skill, aim)
		var before := standing()
		lines.clear()
		var tiles_before := {}
		for tile in made[1]:
			tiles_before[tile] = combat.tile_health_of(tile)
		var expected := {}
		var foreseen: Array = combat.foresee_shoves(prometheus, skill, targets, aim)
		if standing() != before or combat.combatants.any(func(comb): return comb.has("of_tile")):
			ok(false, "board %d: aiming leaves everything as it was" % board)
		for target in targets:
			add_to(expected, target, int(combat.predict_hit(prometheus, target, skill).damage))
		var tile_lost := {}
		for each in combat.breakables_if_aimed(prometheus, skill, aim):
			if not (combat.lands_on_one(prometheus, skill) and not targets.is_empty()):
				tile_lost[each.tile] = int(each.blow)
		var tile_to := {}
		for shove in foreseen:
			if shove.who.has("of_tile"):
				tile_lost[shove.who.of_tile] = int(tile_lost.get(shove.who.of_tile, 0)) + shove.damage
				if shove.to != shove.from:
					tile_to[shove.who.of_tile] = shove.to
			if shove.into.has("of_tile"):
				tile_lost[shove.into.of_tile] = int(tile_lost.get(shove.into.of_tile, 0)) + shove.bump
			if shove.has("sets_off"):
				for each in shove.sets_off.hurt:
					if each.who.has("of_tile"):
						tile_lost[each.who.of_tile] = int(tile_lost.get(each.who.of_tile, 0)) + each.damage
		shoves_foretell(expected, foreseen)
		var gone := []
		for id in before:
			var it: Dictionary = combat.combatant_with_id(id)
			if it.has("object") and int(expected.get(id, {}).get("lost", 0)) >= it.hp:
				gone.append(id)
		var stands_ins := {}
		for shove in foreseen:
			if shove.who.has("of_tile"):
				stands_ins[shove.who.of_tile] = shove.who
		await combat.use_skill(key, prometheus, aim, false)
		await settle(1)
		played += 1
		moved += foreseen.filter(func(shove): return shove.to != shove.from).size()
		broke += gone.size()
		var wrong := compare("board %d" % board, before, made[1], expected, gone)
		for tile in tiles_before:
			var lost: int = tile_lost.get(tile, 0)
			if tile_to.has(tile):
				var it: Dictionary = stands_ins[tile]
				var is_gone: bool = lost >= tiles_before[tile]
				if combat.is_breakable_tile(tile) or it.alive == is_gone or (it.alive and (it.position != tile_to[tile] or tiles_before[tile] - it.hp != lost)):
					wrong.append("the barrel at %s: %s, %d left; foreseen at %s with %d off" % [tile - origin, it.position - origin, it.hp, tile_to[tile] - origin, lost])
			elif (lost >= tiles_before[tile]) == combat.is_breakable_tile(tile):
				wrong.append("the barrel at %s %s" % [tile - origin, "stands" if combat.is_breakable_tile(tile) else "is gone"])
			elif combat.is_breakable_tile(tile) and tiles_before[tile] - combat.tile_health_of(tile) != lost:
				wrong.append("the barrel at %s lost %d, not %d" % [tile - origin, tiles_before[tile] - combat.tile_health_of(tile), lost])
		if fallen.any(func(comb): return fallen.filter(func(other): return is_same(other, comb)).size() > 1):
			wrong.append("something went twice")
		if not wrong.is_empty():
			apart += 1
			if apart <= 8:
				log_line("        board %d, %s from %s at %s, Intellect %d: %s" % [board, skill.name, prometheus.position - origin, aim - origin, prometheus.stats["intellect"], "; ".join(wrong)])
				log_line("          %s" % "; ".join(before.values().filter(func(each): return each[1].x > -400).map(func(each): return "%s %s" % [each[0], each[1] - origin])))
				log_line("          barrels %s" % str(made[1].map(func(tile): return tile - origin)))
				log_line("          %s" % " | ".join(lines.map(func(line): return tags.sub(line, "", true).strip_edges())))
	log_line("        %.0f s" % ((Time.get_ticks_msec() - began) / 1000.0))
	ok(played >= 60, "%d boards played" % played)
	ok(moved > 60 and broke > 30, "with %d things and people moved and %d things broken" % [moved, broke])
	ok(apart == 0, "every one as aiming showed it", "%d of %d were not" % [apart, played])
	log_line("")


func controller_refuses(key: String, tile: Vector2i) -> String:
	return combat.refusal_for(who("prometheus"), skill_of(key), tile)


func as_foreseen_throws():
	log_line("======== What aiming shows is what happens: throws ========")
	var began := Time.get_ticks_msec()
	var enfina := who("enfina")
	var played := 0
	var struck := 0
	var broke := 0
	var apart := 0
	for board in 120:
		var roll := RandomNumberGenerator.new()
		roll.seed = 9000 + board
		var at := spot(roll.randi_range(2, 6), roll.randi_range(1, 4))
		var made: Array = scattered(roll, enfina, at)
		enfina.stats["physical"] = [40, 55, 85][roll.randi() % 3]
		give_turn(enfina)
		var throw := skill_of(["throw", "hurl"][board % 2])
		var key: String = ["throw", "hurl"][board % 2]
		var near := []
		for way in [Vector2i.RIGHT, Vector2i.LEFT, Vector2i.UP, Vector2i.DOWN]:
			var there: Dictionary = combat.picked_up_at(at + way, throw)
			if not there.is_empty() and there.has("object") and trial.throw_refusal(enfina, throw, there) == "":
				near.append(there)
		if near.is_empty():
			var round_her: Array = [Vector2i.RIGHT, Vector2i.LEFT, Vector2i.UP, Vector2i.DOWN].filter(func(way): return combat.can_land_on(enfina, at + way))
			if round_her.is_empty():
				continue
			near.append(thing(["powder_keg", "gale_urn", "tar_cauldron"][roll.randi() % 3], at + round_her[0]))
			made[0].append(near[0])
		var it: Dictionary = near[roll.randi() % near.size()]
		var where: Array = trial.destinations(enfina, throw, it)
		# Half the time at something, else anywhere at all near the rest of them.
		var hitting: Array = where.filter(func(tile): return not combat.get_combatant_at(tile).is_empty() or combat.is_breakable_tile(tile))
		var to: Vector2i = hitting[roll.randi() % hitting.size()] if roll.randf() < 0.6 and not hitting.is_empty() else where[roll.randi() % where.size()]
		var before := standing()
		lines.clear()
		var tiles_before := {}
		for tile in made[1]:
			tiles_before[tile] = combat.tile_health_of(tile)
		var comes: Dictionary = trial.outcome(enfina, throw, it, to)
		var expected := {}
		var tile_lost := {}
		for each in comes.struck:
			if each.who.has("of_tile"):
				tile_lost[each.who.of_tile] = each.damage
			else:
				add_to(expected, each.who, each.damage)
				struck += 1
		for each in comes.hurt:
			add_to(expected, each.who, each.damage)
		shoves_foretell(expected, comes.shoves)
		if not it.has("of_tile"):
			add_to(expected, it, 0, comes.lands)
		var gone := []
		for id in before:
			var other: Dictionary = combat.combatant_with_id(id)
			if other.has("object") and int(expected.get(id, {}).get("lost", 0)) >= other.hp or (is_same(other, it) and comes.breaks):
				gone.append(id)
		var from_tile: Vector2i = it.get("of_tile", NOWHERE)
		await combat.use_skill(key, enfina, it.position, false, false, to)
		await settle(1)
		played += 1
		broke += gone.size()
		var wrong := compare("board %d" % board, before, made[1], expected, gone)
		for tile in tiles_before:
			if tile == from_tile:
				if combat.is_breakable_tile(tile) or it.alive:
					wrong.append("the barrel she threw from %s is still about" % (tile - origin))
				continue
			var lost: int = tile_lost.get(tile, 0)
			if (lost >= tiles_before[tile]) == combat.is_breakable_tile(tile):
				wrong.append("the barrel at %s %s" % [tile - origin, "stands" if combat.is_breakable_tile(tile) else "is gone"])
			elif combat.is_breakable_tile(tile) and tiles_before[tile] - combat.tile_health_of(tile) != lost:
				wrong.append("the barrel at %s lost %d, not %d" % [tile - origin, tiles_before[tile] - combat.tile_health_of(tile), lost])
		if fallen.any(func(comb): return fallen.filter(func(other): return is_same(other, comb)).size() > 1):
			wrong.append("something went twice")
		if not wrong.is_empty():
			apart += 1
			if apart <= 8:
				log_line("        board %d, %s from %s, a %s to %s: %s" % [board, throw.name, at - origin, it.name, to - origin, "; ".join(wrong)])
				log_line("          %s" % "; ".join(before.values().filter(func(each): return each[1].x > -400).map(func(each): return "%s %s" % [each[0], each[1] - origin])))
				log_line("          barrels %s" % str(made[1].map(func(tile): return tile - origin)))
				log_line("          %s" % " | ".join(lines.map(func(line): return tags.sub(line, "", true).strip_edges())))
	log_line("        %.0f s" % ((Time.get_ticks_msec() - began) / 1000.0))
	ok(played >= 100, "%d boards played" % played)
	ok(struck > 30 and broke > 100, "%d struck and %d things broken" % [struck, broke])
	ok(apart == 0, "every one as aiming showed it", "%d of %d were not" % [apart, played])
	log_line("")


## --- Off ---


func without_the_trial():
	log_line("======== Without it ========")
	clear()
	combat.things_trial = null
	var enfina := who("enfina")
	var prometheus := who("prometheus")
	for comb in combat.combatants:
		comb.skill_list.erase("throw")
	var keg := thing("powder_keg", spot(4, 2))
	keg.hp = 900
	keg.max_hp = 900
	combat._offer_interact()
	ok(not enfina.skill_list.has("throw"), "nobody is offered Throw")
	turn_for(enfina, spot(3, 2))
	ok(combat.refusal_for(enfina, skill_of("throw"), keg.position) != "", "nor could they use it", combat.refusal_for(enfina, skill_of("throw"), keg.position))
	var reaches: Array = combat.throw_destinations(enfina, skill_of("hurl"), keg)
	ok(not reaches.is_empty(), "Hurl picks up a keg as it always has", "%d tiles" % reaches.size())
	prometheus.stats["intellect"] = 85
	put(prometheus, spot(1, 2))
	for key in WINDS:
		await casts(key, keg.position)
		ok(keg.position == spot(4, 2), "%s leaves a keg where it is" % skill_of(key).name)
	ok(not combat.ground_said(keg.position).any(func(each): return each.title == keg.name), "the pointer says no more of it than it did")
	ok(not combat.game_ui.build_skill_tooltip(skill_of("wind_shot"), prometheus).contains("Things on the map"), "nor the tooltip")
	Release.pretend = true
	var made := EncounterDefinition.new()
	made.things_trial = true
	var was = combat.encounter
	combat.encounter = made
	ok(load("res://combat/ThingsTrial.gd").for_fight(combat) == null, "in the public build a fight of the trial's is an ordinary one")
	Release.pretend = false
	ok(load("res://combat/ThingsTrial.gd").for_fight(combat) != null, "and here it is the trial's")
	combat.encounter = EncounterDefinition.new()
	ok(load("res://combat/ThingsTrial.gd").for_fight(combat) == null, "any other fight has none of it")
	combat.encounter = was
	log_line("")
