extends "res://FieldHarness.gd"
## Buffeted moves whoever has it five tiles as each of their turns starts (Combat "Buffeted"; the designer, 2026-12-25: "Check if buffeted
## moves someone 5 tiles and if not, make it so it does. Follow the rest of its rules as is"). Cast by a player's own clicks, raised by
## Element Up, with a real turn after it, all eight ways and with nothing in the way of the five. It did, on every turn somebody plays:
## a turn lost to a Stun and a summon's turn began without it, and those are here too. The rest of its rules `upgraded` has.

const TILES := 5
## Where everybody not in it stands: the field's last columns.
const ASIDE := 15

var began := {}
var hit := {}


func suite() -> String:
	return "buffeted"


func time_limit() -> float:
	return 240.0


func run_sections():
	await open_fight(64)
	combat.turn_advanced.connect(func(comb): began[comb.id] = comb.position)
	lay_the_field()
	ok(condition("buffeted").pushed_tiles == TILES, "it says five tiles", str(condition("buffeted").pushed_tiles))
	their_speed()
	await every_way()
	await every_turn_it_lasts()
	await turns_lost()
	await somebodys_summon()
	await one_of_the_party()
	await somebody_big()
	await close_fight()


func condition(key: String) -> ConditionDefinition:
	return load("res://data/conditions/%s.tres" % key)


func entry_of(comb: Dictionary, key: String) -> Dictionary:
	for entry in comb.status_effects:
		if entry.get("condition") == condition(key):
			return entry
	return {}


## Everybody out of the way, `these` to be put where they are wanted.
func clear_field(these: Array):
	bench()
	var at := 0
	for comb in combat.combatants:
		if not comb.get("alive", false) or comb.has("object") or these.any(func(one): return is_same(one, comb)):
			continue
		put(comb, spot(ASIDE + at / FIELD.y, at % FIELD.y))
		comb["reaction_used"] = true
		at += 1


## The turns in this order from here, round after round, the first of them up. Nobody else has one: the Mimic picks its place out of
## the base queue at the top of every round.
func order_of(these: Array):
	combat.turn_queue = these.map(func(comb): return combat.combatants.find(comb))
	combat._base_queue = combat.turn_queue.duplicate()
	combat.turn = 0


## What one tick of the Buffeted on `comb` takes off them.
func tick_of(comb: Dictionary) -> int:
	var entry := entry_of(comb, "buffeted")
	var type: int = condition("buffeted").dot_type
	return combat.resisted_damage(comb, type, combat.dot_tick(comb, entry.get("dot_base", 0.0), 0, 0))


## `comb`, Buffeted by `by`, to be driven `way`.
func buffet(by: Dictionary, comb: Dictionary, way: Vector2i, turns := 3):
	combat.put_condition(comb, condition("buffeted"), turns, by.name, true, by.id)
	entry_of(comb, "buffeted")["way"] = way


## The turn ended by the button, and `comb`'s begun: where they were as it did, or NOWHERE if it never came.
func until_their_turn(comb: Dictionary) -> Vector2i:
	began.clear()
	combat.game_ui._on_end_turn_button_pressed()
	var until := Time.get_ticks_msec() + 15000
	while not began.has(comb.id) and Time.get_ticks_msec() < until:
		await get_tree().process_frame
	return began.get(comb.id, NOWHERE)


## Nothing off how far they walk themselves (the designer, 2026-12-26: "For now have buffeted not cost movement, but it's subject to
## change"). Windswept, which it is the raised form of, still takes its three.
func their_speed():
	var mage := who("prometheus")
	var him := who("barbarian")
	clear_field([mage, him])
	var own: int = combat.get_effective_stat(him, "movement")
	buffet(mage, him, Vector2i.RIGHT)
	ok(combat.get_effective_stat(him, "movement") == own, "it leaves them all of their own speed", "%d from %d" % [combat.get_effective_stat(him, "movement"), own])
	him.status_effects = []
	combat.put_condition(him, condition("windswept"), 3, mage.name, true, mage.id)
	ok(combat.get_effective_stat(him, "movement") == own - 3, "as Windswept does not", "%d from %d" % [combat.get_effective_stat(him, "movement"), own])
	him.status_effects = []


func every_way():
	log_line("======== cast, and driven, each of the eight ways ========")
	var mage := who("prometheus")
	var him := who("barbarian")
	var cyrus := who("cyrus")
	for key in ["element_up", "gust_blast"]:
		if not mage.skill_list.has(key):
			mage.skill_list.append(key)
	for stat in him.stats:
		him.stats[stat] = 1
	for i in Combat.WAYS.size():
		var way: Vector2i = Combat.WAYS[i]
		clear_field([mage, him, cyrus])
		put(cyrus, spot(0, 4))
		# Blown along a row first, onto a tile with the whole of the way before it.
		var row := 0 if way.y > 0 else (6 if way.y < 0 else 3)
		var from_the_right: bool = way == Vector2i.LEFT
		turn_for(mage, spot(13 if from_the_right else 1, row))
		put(him, spot(10 if from_the_right else 4, row))
		for gate in mage.spell_slots.size():
			mage.spell_slots[gate] = 9
		order_of([mage, him, cyrus])
		var said: String = await click_with("element_up", mage.position, true)
		to_answer = [i]
		was_asked.clear()
		said += await click_with("gust_blast", him.position)
		var landed: Vector2i = him.position
		ok(said == "" and entry_of(him, "buffeted").get("way") == way and was_asked.size() == 1, "%s: put on by a raised Gust Blast, its way asked" % Combat.WAY_LABELS[i],
			"%s %s" % [said, was_asked])
		var shown: Dictionary = combat.buffeted_walk(him)
		var hp: int = him.hp
		var tick := tick_of(him)
		var at: Vector2i = await until_their_turn(him)
		ok(at == landed + way * TILES, "  as his turn starts he is five tiles that way", "%s to %s" % [landed - origin, at - origin])
		ok(shown.get("to") == at, "  where the board showed it")
		ok(tick > 0 and hp - him.hp == tick, "  and nothing stopped him, so nothing hurt him but the pressure's own tick", "%d of %d" % [hp - him.hp, tick])
		await board_waits()


func every_turn_it_lasts():
	log_line("======== each turn it lasts ========")
	var mage := who("prometheus")
	var him := who("barbarian")
	clear_field([mage, him])
	turn_for(mage, spot(0, 5))
	put(him, spot(3, 1))
	buffet(mage, him, Vector2i.RIGHT, 3)
	order_of([mage, him])
	var driven := 0
	for i in 5:
		put(him, spot(3, 1))
		him.hp = 900
		var at: Vector2i = await until_their_turn(him)
		if at == spot(3 + TILES, 1):
			driven += 1
		else:
			ok(at == spot(3, 1) and entry_of(him, "buffeted").is_empty(), "turn %d: it is over, and he starts where he stood" % (i + 1), str(at - origin))
		await board_waits()
	ok(driven == 3, "three turns of it, five tiles at the start of each", "%d turns" % driven)


## Stunned, their turn starts and is over: they are driven all the same, and it wears off with it.
func turns_lost():
	log_line("======== a turn lost to a Stun ========")
	var mage := who("prometheus")
	var him := who("barbarian")
	var cyrus := who("cyrus")
	for one in [him, cyrus]:
		clear_field([mage, him, cyrus])
		put(him, spot(12, 5))
		put(cyrus, spot(0, 5))
		turn_for(mage, spot(1, 3))
		put(one, spot(4, 1))
		one.hp = 900
		buffet(mage, one, Vector2i.RIGHT, 2)
		combat.put_condition(one, condition("stunned"), 1, "a thing")
		order_of([mage, one])
		var hp: int = one.hp
		combat.game_ui._on_end_turn_button_pressed()
		await settle(2)
		await board_waits()
		ok(is_same(combat.get_current_combatant(), mage), "%s loses the turn" % one.name)
		ok(one.position == spot(4 + TILES, 1), "  and is driven five tiles as it starts", str(one.position - origin))
		ok(entry_of(one, "stunned").is_empty() and not entry_of(one, "buffeted").is_empty(), "  the Stun over with it, a turn of the Buffeted left")
	log_line("-- and it can be the end of them")
	clear_field([mage, him, cyrus])
	put(cyrus, spot(0, 5))
	turn_for(mage, spot(1, 3))
	var other: Dictionary = foes().filter(func(foe): return not is_same(foe, him))[0]
	put(other, spot(2, 1))
	buffet(mage, other, Vector2i.LEFT, 2)
	entry_of(other, "buffeted")["shoves_for"] = 5000
	combat.put_condition(other, condition("stunned"), 1, "a thing")
	put(him, spot(12, 5))
	order_of([mage, other, cyrus])
	combat.game_ui._on_end_turn_button_pressed()
	await settle(2)
	await board_waits()
	ok(not other.alive, "driven into a wall hard enough, %s falls" % other.name)
	ok(is_same(combat.get_current_combatant(), cyrus), "and the turn goes on to whoever is next", combat.get_current_combatant().name)


## A summon's turn starts with its summoner's.
func somebodys_summon():
	log_line("======== a summon ========")
	var mage := who("prometheus")
	var him := who("barbarian")
	clear_field([mage, him])
	turn_for(mage, spot(1, 5))
	put(him, spot(13, 5))
	var hound: SkillDefinition = SkillDatabase.skills.kindled_hound
	var called: Dictionary = combat.summon(mage, hound.all_effects().filter(func(effect): return effect.type == EffectDefinition.EffectType.SUMMON)[0], spot(3, 1), hound)
	ok(not called.is_empty() and combat.summons_of(mage).size() == 1, "called up", str(called.get("name")))
	put(called, spot(3, 1))
	called.hp = 900
	called.max_hp = 900
	buffet(him, called, Vector2i.RIGHT, 2)
	order_of([him, mage])
	combat.turn = 0
	combat.current_combatant = combat.combatants.find(him)
	began.clear()
	combat.advance_turn()
	var until := Time.get_ticks_msec() + 15000
	while not began.has(mage.id) and Time.get_ticks_msec() < until:
		await get_tree().process_frame
	await board_waits()
	ok(is_same(combat.get_current_combatant(), mage), "its summoner's turn begins")
	ok(called.position == spot(3 + TILES, 1), "and it is driven five tiles", str(called.position - origin))
	combat._unsummon(called, "sent away", true)
	await settle(2)


func one_of_the_party():
	log_line("======== put on one of the party ========")
	var mage := who("prometheus")
	var him := who("barbarian")
	var cyrus := who("cyrus")
	clear_field([mage, him, cyrus])
	put(cyrus, spot(4, 2))
	put(him, spot(12, 5))
	turn_for(mage, spot(1, 5))
	var gust: SkillDefinition = SkillDatabase.skills.gust_blast.duplicate(true)
	gust.uses_stat_contest = false
	him["element_upgraded_cast"] = true
	combat._way_given = await combat._choose_way(him, cyrus, gust)
	ok(Combat.WAYS.has(combat._way_given), "an enemy's cast is the AI's to say", str(combat._way_given))
	him.erase("element_upgraded_cast")
	combat._way_given = Vector2i.ZERO
	buffet(him, cyrus, Vector2i.DOWN + Vector2i.RIGHT, 2)
	put(cyrus, spot(4, 0))
	order_of([mage, cyrus])
	var at: Vector2i = await until_their_turn(cyrus)
	ok(at == spot(4 + TILES, TILES), "his turn starts five tiles down and right", str(at - origin))
	await board_waits()
	log_line("-- Sealed as well, nothing drives him")
	clear_field([mage, him, cyrus])
	put(him, spot(12, 5))
	turn_for(mage, spot(1, 5))
	put(cyrus, spot(4, 1))
	buffet(him, cyrus, Vector2i.RIGHT, 2)
	combat.put_condition(cyrus, condition("sealed"), 2, "a thing")
	ok(combat.buffeted_walk(cyrus).is_empty(), "the board shows no way")
	order_of([mage, cyrus])
	at = await until_their_turn(cyrus)
	ok(at == spot(4, 1), "and he starts where he stood", str(at - origin))
	await board_waits()


func somebody_big():
	log_line("======== somebody big ========")
	var mage := who("prometheus")
	var him := who("barbarian")
	clear_field([mage, him])
	turn_for(mage, spot(0, 6))
	put(him, spot(3, 1))
	ok(combat.resize(him, Sizes.Size.LARGE, true) and combat.footprint(him) == Vector2i(2, 2), "two tiles a side", str(combat.footprint(him)))
	put(him, spot(3, 1))
	him["size_wanted"] = him.size
	buffet(mage, him, Vector2i.RIGHT, 2)
	order_of([mage, him])
	var at: Vector2i = await until_their_turn(him)
	ok(at == spot(3 + TILES, 1), "driven five tiles", str(at - origin))
	await board_waits()
