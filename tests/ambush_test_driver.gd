extends "res://StealthHarness.gd"
## From a stealth map into the fight: springing an ambush (F), guards fighting
## with whatever is still in their pockets, and the more on edge the map, the
## sooner and the more of them come. And a fight's first turn, which opens as any other does.


func suite() -> String:
	return "ambush"


func run_sections():
	await springing_an_ambush()
	await robbed_before_the_fight()
	await caught_off_guard_in_the_fight()
	await off_guard_until_their_turn()
	await off_guard_ai_keeps_its_ways()
	await the_barracks_turn_out()
	await within_a_turn()
	await the_first_turn_is_like_any()


func time_limit() -> float:
	return 420.0


## Beside a guard who has no idea: F starts the fight, and he - and anybody
## else who had not noticed - is caught off guard. Whoever was already growing
## sure is not.
func springing_an_ambush():
	var m = await open_map()
	var post: Vector2i = m.post
	var mark = add_guard(m, "Mark", post, 0.0)
	mark.pockets.assign(["cure_potion", "pebble"])
	var edgy_tile = find_tile(m, func(t): return gap(t, post) >= 2.0 and gap(t, post) <= 3.0 and t.x > post.x)
	var edgy = add_guard(m, "Edgy", edgy_tile, 0.0)
	var watch = await watch_it(m, behind(m, post))
	var bar: StealthBar = watch._bar
	log_line("======== an ambush ========")
	ok(watch.ambush_target() == mark, "behind a guard with no idea, there is somebody to spring on")
	var shown = watch.prompt()
	ok(not shown.is_empty() and shown[1].has(["F", "Ambush", true]), "the prompt says F", "%s" % [shown[1] if not shown.is_empty() else "none"])
	await settle()
	ok(bar._ambush.visible, "and the bar offers it")
	watch.suspicion[edgy] = 0.4
	edgy.mood = Guard.Mood.SUSPICIOUS
	press(bar, KEY_F)
	ok(watch.spotted_by == mark, "F: the fight starts, on him")
	var fight: EncounterDefinition = Campaign.current_encounter
	var by_name := {}
	for spawn in fight.spawns if fight != null else []:
		if spawn.side == 1:
			by_name[spawn.display_name] = spawn
	ok(by_name.has("Mark") and by_name.Mark.surprised, "he is caught off guard")
	ok(by_name.has("Edgy") and not by_name.Edgy.surprised, "the one already wondering about something is not")
	ok(by_name.has("Mark") and Array(by_name.Mark.starting_items) == ["cure_potion"],
		"and he fights with what is in his pockets - the potion, not the pebble", "%s" % [by_name.Mark.starting_items if by_name.has("Mark") else "none"])
	ok(not watch.never_noticed(), "a fight is no ghost's way out")
	await close_map(m)

	log_line("======== nobody to spring on ========")
	m = await open_map()
	var sharp = add_guard(m, "Sharp", m.post, 180.0)
	# At his back, looking the other way.
	watch = await watch_it(m, m.post + Vector2i.RIGHT * 4)
	ok(watch.ambush_target() == null, "four tiles off, too far to spring on him")
	m.party.teleport(at(m, m.post + Vector2i.RIGHT * 2))
	await settle()
	ok(watch.ambush_target() == sharp, "two tiles off, near enough")
	sharp.facing_degrees = 0.0
	await wait(0.2)
	ok(watch.suspicion[sharp] > 0.0 and watch.ambush_target() == null, "but once he has seen him it is no ambush")
	await close_map(m)


## Robbed first, a guard fights with nothing in his pockets.
func robbed_before_the_fight():
	var m = await open_map()
	var post: Vector2i = m.post
	var mark = add_guard(m, "Mark", post, 0.0)
	mark.pockets.assign(["cure_potion"])
	var watch = await watch_it(m, behind(m, post))
	log_line("======== robbed first ========")
	ok(watch.pick_pocket(mark), "(his potion lifted)")
	var spawn: SpawnDefinition = null
	for each in watch.build_fight().spawns:
		if each.display_name == "Mark":
			spawn = each
	ok(spawn != null and spawn.starting_items.is_empty(), "he comes to the fight with nothing to drink",
		"%s" % [spawn.starting_items if spawn != null else "not there"])
	await close_map(m)


## In the fight itself: caught off guard (off_guard_until_their_turn has the rest); a
## potion in the pocket is drunk when he is badly hurt, and a bomb is one more thing to throw.
func caught_off_guard_in_the_fight():
	log_line("======== in the fight ========")
	Campaign.reset()
	var encounter: EncounterDefinition = load("res://data/encounters/encounter_02_sappers.tres").duplicate(true)
	var marked: SpawnDefinition = null
	for spawn in encounter.spawns:
		if spawn.side == 1 and marked == null:
			marked = spawn
	marked.display_name = "Marked"
	marked.surprised = true
	marked.starting_items.assign(["cure_potion", "tiny_bomb", "pebble"])
	Campaign.current_encounter = encounter
	var game = load("res://scenes/game.tscn").instantiate()
	get_tree().root.add_child(game)
	await settle(6)
	var combat: Combat = game.get_node("VisualCombat")
	var enemy: Dictionary = {}
	for comb in combat.combatants:
		if comb.name == "Marked":
			enemy = comb
	ok(not enemy.is_empty(), "(the surprised one is on the field)")
	if enemy.is_empty():
		game.queue_free()
		await settle()
		return
	# No longer a lost turn (the designer, 2026-12-17): no reactions until his first turn, and no main action in it.
	ok(combat.has_restriction(enemy, "prevents_reactions") and combat.has_restriction(enemy, "takes_the_main_action")
		and not combat.has_restriction(enemy, "skips_turn"), "caught off guard: no reactions yet and no main action to come, no turn lost")
	ok(combat.items_of(enemy) == ["cure_potion", "tiny_bomb"], "his pocket: the potion and the bomb - nothing only for sneaking",
		"%s" % [combat.items_of(enemy)])
	ok(combat._ai_main_keys(enemy).has("tiny_bomb"), "the bomb is one more thing he could throw")
	ok(not await combat._ai_drink_from_pocket(enemy), "unhurt, he keeps the potion")
	enemy.hp = int(enemy.max_hp * 0.3)
	var hurt: int = enemy.hp
	ok(await combat._ai_drink_from_pocket(enemy), "badly hurt, he drinks it")
	ok(enemy.hp > hurt and not combat.items_of(enemy).has("cure_potion"), "mended, and it is gone from his pocket",
		"%d -> %d, %s" % [hurt, enemy.hp, combat.items_of(enemy)])
	game.queue_free()
	await settle()
	log_line("")


## Caught off guard (the designer, 2026-12-17, an approved trial - it was a whole lost turn): until their first turn
## begins they cannot react at all, a reaction that would cost them nothing included; as it begins they can again, and
## that turn has no main action, their walk, secondary action and place in the turn order still theirs. Whatever else
## stops reactions goes on doing so by itself, and the turn after is like any other. Whoever was not caught reacts as
## ever; the danger view shows only what the caught could do with a secondary action; Intuition reads no blow coming.
func off_guard_until_their_turn():
	log_line("======== caught off guard: no reactions, then no main action ========")
	Campaign.reset()
	var encounter: EncounterDefinition = load("res://data/encounters/encounter_02_sappers.tres").duplicate(true)
	for spawn in encounter.spawns:
		if spawn.side == 1 and spawn.combatant_key in ["priest", "ranger"]:
			spawn.surprised = true
			spawn.display_name = "Marked" if spawn.combatant_key == "priest" else "Sleepy"
		elif spawn.side == 1 and spawn.combatant_key == "barbarian":
			spawn.display_name = "Alert"
	Campaign.current_encounter = encounter
	var game = load("res://scenes/game.tscn").instantiate()
	get_tree().root.add_child(game)
	await settle(8)
	var combat: Combat = game.get_node("VisualCombat")
	# The AI's way of answering, for the party too: no questions in a headless run.
	combat.reaction_prompt = null
	var said := []
	combat.update_information.connect(func(line): said.append(line))
	var acted := []
	combat.metric.connect(func(event, data):
		if event == "action" and data.get("who") is Dictionary:
			acted.append([data.who.get("name", ""), "reaction" if data.get("reaction", false) else ("secondary" if data.get("secondary", false) else "main")]))
	var marked := _named(combat, "Marked")
	var sleepy := _named(combat, "Sleepy")
	var alert := _named(combat, "Alert")
	var bomber := _keyed(combat, "bomber")
	var cyrus := _keyed(combat, "cyrus")
	var alithia := _keyed(combat, "alithia")
	ok(not (marked.is_empty() or sleepy.is_empty() or alert.is_empty() or bomber.is_empty() or cyrus.is_empty() or alithia.is_empty()),
		"(two caught off guard, one not, and the party)")
	if marked.is_empty() or sleepy.is_empty() or alert.is_empty() or bomber.is_empty() or cyrus.is_empty() or alithia.is_empty():
		game.queue_free()
		await settle()
		return
	for comb in combat.combatants:
		comb.hp = 999
		comb.max_hp = 999

	ok(combat.has_restriction(sleepy, "prevents_reactions") and combat.has_restriction(sleepy, "takes_the_main_action")
		and not combat.has_restriction(sleepy, "skips_turn"), "caught off guard: no reactions for now and no main action to come, but no turn lost")
	sleepy["reactions_per_round"] = 3
	ok(not combat._can_react(sleepy), "  not even with three reactions a round")
	sleepy.erase("reactions_per_round")
	ok(combat._can_react(alert), "whoever was not caught can react")

	# The fight opens on Marked (start_first_turn), then Cyrus, then Sleepy (advance_turn).
	var m: int = combat.combatants.find(marked)
	var c: int = combat.combatants.find(cyrus)
	var s: int = combat.combatants.find(sleepy)
	var initiative_was: int = marked.initiative
	for comb in combat.combatants:
		if comb.side == 0:
			comb.reaction_used = true
	combat.turn_queue = [m, c, s, c]
	combat.turn = 0
	combat.current_combatant = m
	if combat.deployment_active:
		combat.finish_deployment()
	ok(await _until(func(): return combat.current_combatant == c), "(Marked opens the fight, and it comes round to Cyrus)")
	await settle(2)
	ok(not combat.has_restriction(marked, "prevents_reactions") and not combat.has_restriction(marked, "takes_the_main_action"),
		"opening the fight, Marked's first turn took the condition off")
	ok(said.any(func(line): return line.contains("Marked[/color] was caught off guard: no main action this turn")), "  and the log says so")
	ok(not acted.any(func(a): return a[0] == "Marked" and a[1] == "main"), "  that turn had no main action in it", "%s" % [acted])
	ok(marked.initiative == initiative_was, "  and his initiative is as it was")

	# Cyrus steps into the reach of all three: Alert and Marked answer; Sleepy, still caught, cannot - not even with a
	# reaction that would cost him nothing (Reads the Form, at somebody studied).
	var key := _reacts_on_entering()
	for comb in [marked, sleepy, alert]:
		comb.skill_list.append(key)
		comb.reaction_used = false
	var reads: PassiveDefinition = load("res://data/passives/reads_the_form.tres").duplicate()
	reads.required_level = 0
	sleepy.passives.append(reads)
	cyrus["studied"] = true
	var spot := _room_round(combat, [marked, sleepy, alert, cyrus])
	ok(not spot.is_empty(), "(a tile with room round it)")
	if not spot.is_empty():
		_put(combat, marked, spot.inside + Vector2i(2, 0))
		_put(combat, sleepy, spot.inside + Vector2i(-2, 0))
		_put(combat, alert, spot.inside + Vector2i(0, -2))
		_put(combat, cyrus, spot.outside)
		said.clear()
		_put(combat, cyrus, spot.inside)
		await combat.check_reactive_skills(cyrus, spot.outside, spot.inside)
		await settle(2)
		ok(_reacted(said, "Alert") and _reacted(said, "Marked"), "Cyrus steps in: Alert answers, and Marked, his first turn behind him",
			"%s" % [said])
		ok(not _reacted(said, "Sleepy") and not sleepy.reaction_used and not sleepy.get("free_reaction_spent", false),
			"  Sleepy, caught off guard, cannot - not even the reaction that would cost him nothing")
		ok(acted.any(func(a): return a == ["Alert", "reaction"]) and not acted.any(func(a): return a[0] == "Sleepy"),
			"  (what each does is counted)", "%s" % [acted])

	# Whatever else stops reactions does so by itself: Dazed holds as the ambush wears off.
	combat.catch_off_guard(bomber)
	var dazed: ConditionDefinition = load("res://data/conditions/dazed.tres")
	bomber.status_effects.append({"stat": "condition", "condition": dazed, "duration": 2, "ends_at_start": dazed.wears_off_at_start, "source_name": "Test"})
	bomber.skill_used_this_turn = false
	bomber.secondary_used_this_turn = false
	bomber.reaction_used = false
	var walk_was: int = combat.movement_budget_of(bomber)
	combat._off_guard_passes(bomber)
	ok(not combat.has_restriction(bomber, "takes_the_main_action") and bomber.skill_used_this_turn and not bomber.secondary_used_this_turn
		and combat.movement_budget_of(bomber) == walk_was, "as a turn begins: the condition off, the main action gone, the secondary action and the walk still there")
	ok(combat.has_restriction(bomber, "prevents_reactions") and not combat._can_react(bomber), "  Dazed still keeps them from reacting, by itself")
	bomber.status_effects = bomber.status_effects.filter(func(entry): return entry.get("condition") != dazed)
	ok(combat._can_react(bomber), "  and once Dazed is gone, they can")

	# The danger view: caught off guard, only what a secondary action reaches. Everybody else stunned, Sleepy is all of it.
	var stunned: ConditionDefinition = load("res://data/conditions/stunned.tres")
	var stunned_here := []
	for comb in combat.combatants:
		if comb.side == 1 and comb.alive and not is_same(comb, sleepy) and not comb.has("object"):
			var entry := {"stat": "condition", "condition": stunned, "duration": 1, "ends_at_start": stunned.wears_off_at_start, "source_name": "Test"}
			comb.status_effects.append(entry)
			stunned_here.append([comb, entry])
	var caught_reach: int = combat.threat_map(Combat.Group.PLAYERS).get("threat", {}).size()
	var off_guard: Array = sleepy.status_effects.filter(func(entry): return entry.get("condition") == Combat.SURPRISED)
	for entry in off_guard:
		sleepy.status_effects.erase(entry)
	var free_reach: int = combat.threat_map(Combat.Group.PLAYERS).get("threat", {}).size()
	for entry in off_guard:
		sleepy.status_effects.append(entry)
	for pair in stunned_here:
		pair[0].status_effects.erase(pair[1])
	ok(caught_reach < free_reach, "the danger view, caught off guard: only what a secondary action reaches", "%d tiles, %d without" % [caught_reach, free_reach])

	# Intuition: no blow to read.
	said.clear()
	combat.read_intent(alithia, sleepy)
	ok(not sleepy.has("intent") and said.any(func(line): return line.contains("caught off guard, they will have no main action")),
		"Intuition reads that no blow is coming from Sleepy on his next turn", "%s" % [said])

	# Sleepy's first turn, for real (advance_turn): able to react again from its start, and no main action in it.
	for comb in [marked, sleepy, alert]:
		comb.skill_list.erase(key)
	var at_their_turn := []
	combat.turn_advanced.connect(func(comb):
		if is_same(comb, sleepy):
			at_their_turn.append({"main_used": comb.get("skill_used_this_turn", false), "can_react": combat._can_react(comb),
				"caught": combat.has_restriction(comb, "takes_the_main_action")}))
	acted.clear()
	# A burn for one turn, to see the turn's start and end go as ever: it ticks as the turn begins and wears off as it ends.
	var burn: ConditionDefinition = load("res://data/conditions/burn.tres")
	sleepy.status_effects.append({"stat": "condition", "condition": burn, "dot_base": 10.0, "duration": 1, "ends_at_start": false,
		"source_name": "Test", "source_id": -1})
	var hp_was: int = sleepy.hp
	ok(await _sleepy_turn(combat, c, s), "(his turn played, and round to Cyrus again)")
	ok(sleepy.hp < hp_was and not sleepy.status_effects.any(func(entry): return entry.get("condition") == burn),
		"  its start and end went as ever: the burn ticked as it began and wore off as it ended", "%d -> %d" % [hp_was, sleepy.hp])
	ok(at_their_turn.size() == 1 and at_their_turn[0].main_used and at_their_turn[0].can_react and not at_their_turn[0].caught,
		"Sleepy's first turn begins: the condition off, able to react, no main action", "%s" % [at_their_turn])
	ok(not acted.any(func(a): return a[0] == "Sleepy" and a[1] == "main"), "  and none used in it", "%s" % [acted])

	# His first turn behind him, the reaction that costs him nothing is his again.
	sleepy.skill_list.append(key)
	spot = _room_round(combat, [sleepy, cyrus])
	if not spot.is_empty():
		_put(combat, sleepy, spot.inside + Vector2i(-2, 0))
		_put(combat, cyrus, spot.outside)
		said.clear()
		_put(combat, cyrus, spot.inside)
		await combat.check_reactive_skills(cyrus, spot.outside, spot.inside)
		await settle(2)
		ok(_reacted(said, "Sleepy") and sleepy.get("free_reaction_spent", false) and not sleepy.reaction_used,
			"after it, Sleepy answers Cyrus with the reaction that costs him nothing", "%s" % [said])
	sleepy.skill_list.erase(key)

	# And the turn after is like any other.
	ok(await _sleepy_turn(combat, c, s), "(his next turn played too)")
	ok(at_their_turn.size() == 2 and not at_their_turn[1].main_used and at_their_turn[1].can_react,
		"his next turn is like any other: the main action his", "%s" % [at_their_turn])
	game.queue_free()
	await settle()
	log_line("")


## Caught off guard, the AI plays the turn as it would any turn it had nothing to strike with (the designer, 2026-12-18:
## "Preserve ordinary AI positioning priorities while accounting for the unavailable main action. Do not universally force
## ranged creatures to approach the party. Allow creatures to remain in advantageous positions."): a ranger in reach keeps
## its distance, on the safest ground it could still shoot from next turn, where it once walked up to the party; whoever
## fights close closes in; nobody strikes; and a first turn lost to a stun spends the penalty, the turn after it whole.
func off_guard_ai_keeps_its_ways():
	log_line("======== caught off guard: the AI's turn without a main action ========")
	Campaign.reset()
	var encounter: EncounterDefinition = load("res://data/encounters/encounter_02_sappers.tres").duplicate(true)
	var names := {"ranger": "Archer", "barbarian": "Brute", "priest": "Dozer", "sorcerer": "Hexer"}
	for spawn in encounter.spawns:
		if spawn.side == 1 and names.has(spawn.combatant_key):
			spawn.surprised = true
			spawn.display_name = names[spawn.combatant_key]
			names.erase(spawn.combatant_key)
	Campaign.current_encounter = encounter
	var game = load("res://scenes/game.tscn").instantiate()
	get_tree().root.add_child(game)
	await settle(8)
	var combat: Combat = game.get_node("VisualCombat")
	combat.reaction_prompt = null
	var said := []
	combat.update_information.connect(func(line): said.append(line))
	var acted := []
	combat.metric.connect(func(event, data):
		if event == "action" and data.get("who") is Dictionary:
			acted.append([data.who.get("name", ""), "reaction" if data.get("reaction", false) else ("secondary" if data.get("secondary", false) else "main")]))
	var archer := _named(combat, "Archer")
	var brute := _named(combat, "Brute")
	var dozer := _named(combat, "Dozer")
	var hexer := _named(combat, "Hexer")
	var party: Array = ["cyrus", "alithia", "enfina", "prometheus"].map(func(key): return _keyed(combat, key))
	var everybody: Array = party + [archer, brute, dozer, hexer]
	ok(not everybody.any(func(comb): return comb.is_empty()), "(four caught off guard - a ranger, a barbarian, a priest, a sorcerer - and the party)")
	if everybody.any(func(comb): return comb.is_empty()):
		game.queue_free()
		await settle()
		return
	for comb in combat.combatants:
		comb.hp = 999
		comb.max_hp = 999
	var cyrus: Dictionary = party[0]
	var c: int = combat.combatants.find(cyrus)
	combat.turn_queue = [c, c]
	combat.turn = 0
	combat.current_combatant = c
	if combat.deployment_active:
		combat.finish_deployment()
	ok(await _until(func(): return combat.current_combatant == c), "(the fight opens on Cyrus)")
	await settle(2)
	# Open ground for all of it, as wide as there is: the party at its left edge, the four before them.
	var middle := NOWHERE
	var half := 6
	while half >= 3 and middle == NOWHERE:
		middle = _open_square(combat, everybody, half)
		if middle == NOWHERE:
			half -= 1
	ok(middle != NOWHERE, "(open ground at least seven tiles across)", "%d tiles across" % (2 * half + 1))
	if middle == NOWHERE:
		game.queue_free()
		await settle()
		return
	var places := [Vector2i(1 - half, 0), Vector2i(-half, -1), Vector2i(-half, 1), Vector2i(-half, 0), Vector2i(4 - half, 0),
		Vector2i(half - 1, half), Vector2i(half - 1, -half), Vector2i(half, 0)]
	for i in everybody.size():
		everybody[i].position = middle + places[i]
	combat.controller.reposition_combatant(middle, middle)
	# Their figures too: a walk starts from where the figure stands (CController.ai_move).
	for comb in everybody:
		if comb.has("sprite") and is_instance_valid(comb.sprite):
			comb.sprite.position = combat.sprite_point(comb)

	# The ranger, three tiles from the party and well in reach: no step closer (it walked up beside them before), its
	# walk kept short, so that the only ground it can reach off the open square is further from them.
	archer.movement = 3
	var archer_from: int = combat.distance_to_nearest_player(archer.position)
	ok(await _their_turn(combat, c, combat.combatants.find(archer)), "(the ranger's turn played)")
	var archer_to: int = combat.distance_to_nearest_player(archer.position)
	ok(archer_to >= archer_from and archer_to > 1, "a ranger caught off guard keeps its distance: no step closer to the party",
		"%d tiles from them before, %d after" % [archer_from, archer_to])
	ok(archer_to <= 3 + combat._ai_longest_reach(archer, combat._ai_main_keys(archer)), "  still where it could shoot from next turn")
	ok(not acted.any(func(a): return a[0] == "Archer" and a[1] == "main"), "  with no main action", "%s" % [acted])

	# The barbarian, the party within his reach: where he would strike from, and no blow.
	var brute_from: int = combat.distance_to_nearest_player(brute.position)
	var brute_at: Vector2i = brute.position
	ok(await _their_turn(combat, c, combat.combatants.find(brute)), "(the barbarian's turn played)")
	var brute_to: int = combat.distance_to_nearest_player(brute.position)
	ok(brute_to < brute_from, "whoever fights close goes where he would strike from, as ever (no backing off)",
		"%d tiles from them before, %d after: %s -> %s" % [brute_from, brute_to, brute_at, brute.position])
	ok(not acted.any(func(a): return a[0] == "Brute" and a[1] == "main"), "  with no main action", "%s" % [acted])

	# The priest: a healer's turn, no main action in it.
	ok(await _their_turn(combat, c, combat.combatants.find(dozer)), "(the priest's turn played)")
	ok(not acted.any(func(a): return a[0] == "Dozer" and a[1] == "main") and not combat.has_restriction(dozer, "takes_the_main_action"),
		"a healer's turn caught off guard: no main action either", "%s" % [acted])

	# The sorcerer, stunned through his first turn: the turn lost spends the penalty, and the next is whole.
	var stunned: ConditionDefinition = load("res://data/conditions/stunned.tres")
	hexer.status_effects.append({"stat": "condition", "condition": stunned, "duration": 1, "ends_at_start": stunned.wears_off_at_start, "source_name": "Test"})
	var hexer_turns := []
	combat.turn_advanced.connect(func(comb):
		if is_same(comb, hexer):
			hexer_turns.append(comb.get("skill_used_this_turn", false)))
	said.clear()
	var h: int = combat.combatants.find(hexer)
	ok(await _their_turn(combat, c, h), "(the sorcerer's first turn, lost to a stun)")
	ok(said.any(func(line): return line.contains("Hexer[/color] was caught off guard")) and said.any(func(line): return line.contains("Hexer[/color] is ") and line.contains("loses their turn")),
		"stunned through his first turn, the sorcerer spends being caught off guard with it", "%s" % [said])
	ok(not combat.has_restriction(hexer, "takes_the_main_action") and not combat.has_restriction(hexer, "prevents_reactions"),
		"  the condition is off: he can react again")
	ok(await _their_turn(combat, c, h), "(his next turn played)")
	ok(hexer_turns.size() >= 1 and hexer_turns[0] == false, "  and the turn after has its main action", "%s" % [hexer_turns])
	game.queue_free()
	await settle()
	log_line("")


## The middle of a square of open ground `half` tiles each way, with nobody on it but whoever is in `movers`: walkable
## floor, no raised ground. NOWHERE when there is none.
func _open_square(combat: Combat, movers: Array, half: int) -> Vector2i:
	var used: Rect2i = combat.controller.tile_map.get_used_rect()
	var open := func(tile: Vector2i) -> bool:
		if not combat.controller.is_on_map(tile) or combat.controller.is_tile_blocking(tile, 0) or combat.is_high(tile):
			return false
		var there := combat.get_combatant_at(tile)
		return there.is_empty() or movers.any(func(comb): return is_same(comb, there))
	for y in range(used.position.y + half, used.end.y - half):
		for x in range(used.position.x + half, used.end.x - half):
			var fits := true
			for dy in range(-half, half + 1):
				for dx in range(-half, half + 1):
					if not open.call(Vector2i(x + dx, y + dy)):
						fits = false
						break
				if not fits:
					break
			if fits:
				return Vector2i(x, y)
	return NOWHERE


## Sleepy's turn, played for real: Cyrus's ends, his comes up, and it stops again on Cyrus.
func _sleepy_turn(combat: Combat, c: int, s: int) -> bool:
	return await _their_turn(combat, c, s)


## One turn of whoever is at `x`, played for real: Cyrus's ends, theirs comes up, and it stops again on Cyrus. The party's
## reactions are spent first, since one would stop and ask a player who is not there.
func _their_turn(combat: Combat, c: int, x: int) -> bool:
	for comb in combat.combatants:
		if comb.side == 0:
			comb.reaction_used = true
	combat.turn_queue = [c, x, c]
	combat.turn = 0
	combat.current_combatant = c
	await combat.advance_turn()
	await settle(2)
	return await _until(func(): return combat.current_combatant == c and combat.turn == 2)


func _named(combat: Combat, name: String) -> Dictionary:
	for comb in combat.combatants:
		if comb.get("name", "") == name and comb.alive:
			return comb
	return {}


func _keyed(combat: Combat, key: String) -> Dictionary:
	for comb in combat.combatants:
		if comb.get("combatant_key", "") == key and comb.alive and not comb.has("object"):
			return comb
	return {}


func _put(combat: Combat, comb: Dictionary, tile: Vector2i):
	var from: Vector2i = comb.position
	comb.position = tile
	combat.controller.reposition_combatant(from, tile)


## A free tile with free tiles two away to its right, left and above, and one six below to step in from - whoever is in
## `movers` left out of the way, as they are to be put there.
func _room_round(combat: Combat, movers: Array) -> Dictionary:
	var free := func(tile: Vector2i) -> bool:
		if not combat.controller.is_on_map(tile) or combat.controller.is_tile_blocking(tile, 0):
			return false
		var there := combat.get_combatant_at(tile)
		return there.is_empty() or movers.any(func(comb): return is_same(comb, there))
	var around: Vector2i = movers[movers.size() - 1].position
	for radius in range(0, 24):
		for dx in range(-radius, radius + 1):
			for dy in range(-radius, radius + 1):
				if maxi(absi(dx), absi(dy)) != radius:
					continue
				var inside: Vector2i = around + Vector2i(dx, dy)
				var outside: Vector2i = inside + Vector2i(0, 6)
				if [inside, inside + Vector2i(2, 0), inside + Vector2i(-2, 0), inside + Vector2i(0, -2), outside].all(free):
					return {"inside": inside, "outside": outside}
	return {}


## A reaction for whoever steps into reach, three tiles, hurting next to nothing.
func _reacts_on_entering() -> String:
	var skill := SkillDefinition.new()
	skill.name = "Off Guard Test"
	skill.min_range = 1
	skill.max_range = 3
	skill.is_reactive = true
	skill.reacts_when = SkillDefinition.Trigger.ENTERS_REACH
	skill.set_off_by = SkillDefinition.SetOffBy.ENEMIES
	skill.ability_modifier = 0.05
	SkillDatabase.skills["off_guard_test"] = skill
	return "off_guard_test"


func _reacted(said: Array, name: String) -> bool:
	return said.any(func(line): return line.contains("%s[/color] reacts with" % name))


## Waits, frame by frame, until `test` holds or `seconds` have gone.
func _until(test: Callable, seconds: float = 30.0) -> bool:
	var stop := Time.get_ticks_msec() + int(seconds * 1000.0)
	while Time.get_ticks_msec() < stop:
		if test.call():
			return true
		await get_tree().process_frame
	return test.call()


## The more on edge the map when he is caught, the sooner the far guards come
## - and on a Wary or Alarmed map, the barracks turn out.
func the_barracks_turn_out():
	var m = await open_map()
	var post: Vector2i = m.post
	var far_tile = find_tile(m, func(t): return gap(t, post) >= 9.0 and gap(t, post) <= 12.0)
	add_guard(m, "Near", post, 0.0)
	add_guard(m, "Far", far_tile, 0.0)
	m.setup.joins_within_tiles = 3.0
	m.setup.tiles_per_late_round = 3.0
	m.setup.reinforcements.assign(["barbarian", "ranger", "barbarian"])
	var watch = await watch_it(m, post + Vector2i.RIGHT)
	log_line("======== sooner, the more on edge ========")
	ok(far_tile != NOWHERE, "(one guard far off)", "%s" % far_tile)
	var calm = arrivals(watch.build_fight()).get("Far", 0)
	watch.alert = 1.0
	var alarmed = arrivals(watch.build_fight()).get("Far", 0)
	ok(calm > 2 and alarmed < calm, "far off, he comes on round %d of a calm map and %d of an alarmed one" % [calm, alarmed])

	log_line("======== the barracks ========")
	watch.alert = 0.0
	ok(fresh_faces(watch.build_fight()).is_empty(), "calm: nobody sent for")
	watch.alert = 0.5
	var wary = fresh_faces(watch.build_fight())
	ok(wary.size() == 2 and wary.all(func(r): return r == 3), "Wary: half of them, on round 3", "%s" % [wary])
	watch.alert = 0.9
	var all_out = fresh_faces(watch.build_fight())
	ok(all_out.size() == 3 and all_out.all(func(r): return r == 2), "Alarmed: all of them, on round 2", "%s" % [all_out])
	await close_map(m)


## The rounds the enemies nobody saw on the map arrive on - the reinforcements.
func fresh_faces(fight: EncounterDefinition) -> Array:
	var rounds := []
	for spawn in fight.spawns:
		if spawn.side == 1 and not spawn.has_meta("guard"):
			rounds.append(spawn.arrives_on_round)
	return rounds




## Whoever could hit somebody in the party on his first turn is in the fight
## from its start, however far off the map says late arrivals begin.
func within_a_turn():
	var m = await open_map()
	var post: Vector2i = m.post
	m.setup.joins_within_tiles = 0.5
	m.setup.tiles_per_late_round = 3.0
	var beside = add_guard(m, "Beside", post + Vector2i.RIGHT, 0.0)
	var shooter = add_guard(m, "Shooter", post + Vector2i.RIGHT * 2, 0.0, "ranger")
	var faraway = add_guard(m, "Faraway", post + Vector2i.RIGHT * 3, 0.0)
	var watch = await watch_it(m, post)
	log_line("======== within a turn ========")
	var manhattan = func(t: Vector2i) -> int: return absi(t.x - post.x) + absi(t.y - post.y)
	var swing: int = watch.reach_of(faraway)
	var walk: int = CombatantDatabase.combatants["barbarian"].movement
	ok(watch.reach_of(shooter) > 6, "a ranger shoots further than a barbarian swings", "%d against %d" % [watch.reach_of(shooter), swing])
	# In his range with a clear line; and a barbarian too far to walk up and swing.
	var in_his_sights = find_tile(m, func(t): return manhattan.call(t) >= 6 and manhattan.call(t) <= 9 and m.sight.clear(t, post))
	var out_of_it = find_tile(m, func(t): return manhattan.call(t) > walk + swing + 2 and gap(t, post) < 20.0)
	ok(in_his_sights != NOWHERE and out_of_it != NOWHERE, "(a tile in the ranger's sights, and one beyond a turn of a barbarian)",
		"%s, %s" % [in_his_sights, out_of_it])
	shooter.global_position = at(m, in_his_sights)
	faraway.global_position = at(m, out_of_it)
	ok(watch.threatens(beside, [post]) and watch.threatens(shooter, [post]) and not watch.threatens(faraway, [post]),
		"beside him, or with him in his sights, they could hit him; the far one could not")
	var rounds = arrivals(watch.build_fight())
	ok(rounds.get("Beside") == 1 and rounds.get("Shooter") == 1, "so both are there from the start", "%s" % [rounds])
	ok(rounds.get("Faraway", 0) > 1, "and the far one comes late, as the map says", "%s" % [rounds])
	await close_map(m)


## --- A fight's first turn ---
##
## What the blow that opens a fight puts on somebody is on them for exactly its turns, and has its say as each begins, whoever has the
## first turn: until 2026-12-25 that one alone had it a turn longer, and nothing of it in the first.


## The sappers' fight, opened by `by` with `move` at Marked (nobody, and no blow), who has the first turn unless `order` says who does:
## it is told the fight and Marked, before any of it, and gives the indices of whoever has a turn. {game, combat, marked, cyrus, "landed":
## what was put on Marked, [name, turns] each, "said", "took": how often something lingering hurt him, "began": whose turns were}.
func opened_at_the_first(by: String, move: String, order := Callable()) -> Dictionary:
	Campaign.reset()
	Campaign.set_party(["enfina", "cyrus", "prometheus", "alithia"], 64)
	var encounter: EncounterDefinition = load("res://data/encounters/encounter_02_sappers.tres").duplicate(true)
	var at_him: SpawnDefinition = null
	for spawn in encounter.spawns:
		if spawn.side == 0:
			# Opened from no map, a fight goes by its tiles' level.
			spawn.level = 64
		elif spawn.combatant_key == "barbarian" and at_him == null:
			at_him = spawn
	at_him.display_name = "Marked"
	at_him.set_meta("opened_on", true)
	if by != "":
		encounter.set_meta("opener", {"key": by, "move": move, "aim_offset": Vector2i.ZERO})
	Campaign.current_encounter = encounter
	var game = load("res://scenes/game.tscn").instantiate()
	get_tree().root.add_child(game)
	await settle(6)
	var combat: Combat = game.get_node("VisualCombat")
	combat.reaction_prompt = null
	var seen := {"game": game, "combat": combat, "marked": _named(combat, "Marked"), "cyrus": _keyed(combat, "cyrus"),
		"landed": [], "said": [], "took": 0, "began": []}
	for comb in combat.combatants:
		comb.reaction_used = true
		if not comb.has("stats") or comb.has("object"):
			continue
		comb.max_hp = 9000
		comb.hp = 9000
		if comb.side == 1:
			for stat in comb.stats:
				comb.stats[stat] = 1
	combat.update_information.connect(func(line): seen.said.append(line))
	combat.turn_advanced.connect(func(comb): seen.began.append(comb.name))
	combat.metric.connect(func(event, data):
		if event == "condition" and is_same(data.target, seen.marked):
			seen.landed.append([data.condition.display_name, data.turns])
		elif event == "damage" and data.get("lingering", false) and is_same(data.target, seen.marked):
			seen.took += 1)
	var c: int = combat.combatants.find(seen.cyrus)
	combat.turn_queue = [combat.combatants.find(seen.marked), c]
	if order.is_valid():
		combat.turn_queue = order.call(combat, seen.marked)
	combat.turn = 0
	combat.current_combatant = combat.turn_queue[0]
	combat.controller.set_controlled_combatant(combat.get_current_combatant())
	combat.finish_deployment()
	if by != "":
		await _until(func(): return combat._opening_done and not combat._opening_blow, 20.0)
	seen.round = await _until(func(): return combat.current_combatant == c and combat.controller.player_turn and not combat.controller.action_locked, 20.0)
	await settle(2)
	return seen


## How long `comb` has `condition` for still, or -1 without it.
func _turns_of(comb: Dictionary, called: String) -> int:
	for entry in comb.status_effects:
		if entry.get("condition") != null and entry.condition.display_name == called:
			return entry.duration
	return -1


func _over(seen: Dictionary):
	seen.game.queue_free()
	await settle()


func the_first_turn_is_like_any():
	log_line("======== the first turn, after the blow that opens a fight ========")
	# Blind for five turns: five, and four once his first is over.
	var seen: Dictionary = await opened_at_the_first("alithia", "flash")
	ok(seen.round and seen.landed == [["Blind", 5]], "a Flash opens the fight: whoever has the first turn is Blind for five turns, as anybody is", "%s" % [seen.landed])
	ok(_turns_of(seen.marked, "Blind") == 4, "  and four are left after it", "%d" % _turns_of(seen.marked, "Blind"))
	ok(not seen.combat._opening_blow and seen.combat.on_whoever_acts(seen.cyrus) and not seen.combat.on_whoever_acts(seen.marked), "  (and turns are somebody's again)")
	await _over(seen)

	# Confused: that turn is played for him.
	seen = await opened_at_the_first("alithia", "bewilder")
	ok(seen.round and seen.landed.size() == 1 and seen.landed[0][0] == "Confused", "Bewilder opens it, held by her tether", "%s" % [seen.landed])
	ok(seen.said.any(func(line): return "Marked[/color] is confused, and lashes out" in line), "  and his first turn is a confused one")
	ok(seen.began == ["Marked", "Cyrus"], "  begun once, and then the next", "%s" % [seen.began])
	await _over(seen)

	# A burn, four turns of it at this level: a tick as each begins.
	seen = await opened_at_the_first("cyrus", "burning_shot")
	ok(seen.round and seen.landed == [["Burn", 4]] and seen.took == 1, "Burning Shot opens it: the burn hurts him as his first turn begins", "%s, %d ticks" % [seen.landed, seen.took])
	ok(_turns_of(seen.marked, "Burn") == 3, "  and three turns are left of four", "%d" % _turns_of(seen.marked, "Burn"))
	await _over(seen)

	# Stunned for a turn: one turn lost, not two.
	seen = await opened_at_the_first("enfina", "stunning_blow")
	var lost := func() -> int: return seen.said.filter(func(line): return "Marked[/color] is" in line and "loses their turn" in line).size()
	ok(seen.round and seen.landed == [["Stunned", 1]] and lost.call() == 1, "Stunning Blow opens it: his first turn is lost", "%s, %d lost" % [seen.landed, lost.call()])
	await _their_turn(seen.combat, seen.combat.combatants.find(seen.cyrus), seen.combat.combatants.find(seen.marked))
	ok(lost.call() == 1 and _turns_of(seen.marked, "Stunned") == -1, "  and his second is his own", "%d lost" % lost.call())
	await _over(seen)

	# Held where he stands: how far he can walk is worked out again after the blow.
	var stood := [NOWHERE]
	seen = await opened_at_the_first("prometheus", "crystalise", func(combat, marked):
		stood[0] = marked.position
		combat.turn_advanced.connect(func(comb): if is_same(comb, marked): stood.append(combat.controller.movement))
		return [combat.combatants.find(marked), combat.combatants.find(_keyed(combat, "cyrus"))])
	ok(seen.round and seen.landed == [["Crystallised", 5]] and seen.marked.position == stood[0], "Crystalise opens it: he stays where he stands", "%s, %s to %s" % [seen.landed, stood, seen.marked.position])
	ok(stood.size() == 2 and stood[1] == 0, "  with no walk in his first turn", "%s" % [stood])
	await _over(seen)

	log_line("======== the first turn, a player's ========")
	# His own, burning: it hurts him, and then the board is his.
	var before := [0]
	seen = await opened_at_the_first("", "", func(combat, marked):
		var cyrus: Dictionary = _keyed(combat, "cyrus")
		cyrus.status_effects.append({"stat": "dot", "dot_base": 0.0, "min_amount": 40, "max_amount": 40, "duration": 2, "source_name": "Test"})
		before[0] = cyrus.hp
		return [combat.combatants.find(cyrus), combat.combatants.find(marked)])
	var button: Button = seen.combat.game_ui.get_node("Actions/EndTurnButton")
	ok(seen.round and seen.cyrus.hp < before[0] and seen.began == ["Cyrus"], "a wound on whoever goes first hurts him before he does anything", "%d from %d, %s" % [seen.cyrus.hp, before[0], seen.began])
	ok(_any_action_open(seen.combat) and not button.disabled and seen.combat.controller.movement > 0, "  and then the turn is his to play")
	await _over(seen)

	# The one who struck has the first turn: every action his, and shown as his.
	seen = await opened_at_the_first("cyrus", "burning_shot", func(combat, marked): return [combat.combatants.find(_keyed(combat, "cyrus")), combat.combatants.find(marked)])
	ok(seen.round and not seen.cyrus.skill_used_this_turn and _any_action_open(seen.combat), "whoever struck the opening blow has his whole first turn, on the bar too")
	ok(seen.landed == [["Burn", 4]] and seen.took == 0, "  and what it put on the other waits for the other's own turn", "%s, %d ticks" % [seen.landed, seen.took])
	await _over(seen)

	# An ally nobody steers.
	var acted := []
	seen = await opened_at_the_first("", "", func(combat, marked):
		combat.switch_sides(marked, 0, "")
		combat.metric.connect(func(event, data): if event == "action" and is_same(data.get("who"), marked): acted.append(data.skill.name))
		return [combat.combatants.find(marked), combat.combatants.find(_keyed(combat, "cyrus"))])
	ok(seen.round and seen.combat.ai_plays(seen.marked) and seen.marked.side == 0, "somebody fighting for the party with nobody to steer him plays the first turn himself", "%s" % [acted])
	await _over(seen)
	log_line("")


## Whether anything on the action bar can be pressed.
func _any_action_open(combat: Combat) -> bool:
	return combat.game_ui.get_node("Actions/ActionsPanel/ActionsGrid").get_children().any(func(action): return action.visible and not action.disabled)
