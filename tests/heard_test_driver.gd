extends "res://ReplayHarness.gd"
## What a fight spends of Campaign's - the bags, the purse, the flags, the spells that last on past it - played, played again, and
## played on a machine that joined, which hears what the host says of Campaign ahead of the fight there and late (ReplayHarness; Net
## FIGHT_KEYS). Nothing of it is had twice, and nothing lost.
##
## A new move that changes anything of Campaign's goes into what_it_spends.

## The flag of a wall off the map, broken in the fight (StealthWatch.build_fight).
const WALL := "broken:a_wall_of_the_test"


func suite() -> String:
	return "heard"


func time_limit() -> float:
	return 300.0


func run_sections():
	process_mode = Node.PROCESS_MODE_ALWAYS
	await both_ways("what is spent in a fight", 32, with_something_to_spend, what_it_spends, true)


## What a fight takes out of the bags and the purse, and the spells that last on past it.
func with_something_to_spend():
	Campaign.gold = 100
	Campaign.set_inventory("cyrus", ["cure_potion", "cure_potion", "small_bomb", "small_bomb"])
	Campaign.set_inventory("enfina", ["cure_potion"])


func what_it_spends():
	var cyrus := who("cyrus")
	var enfina := who("enfina")
	var alithia := who("alithia")
	var prometheus := who("prometheus")
	var him := striker()
	var others: Array = foes().filter(func(foe): return not is_same(foe, him))
	ok(others.size() >= 2, "two more of the other side to buy off", str(others.map(func(foe): return foe.name)))
	for comb in [cyrus, alithia]:
		knows(comb, "bribe")
	knows(alithia, "detect_magic")
	knows(prometheus, "invisibility")
	knows(prometheus, "fire_blast")
	# A menu open there all the while the host pays: what the moves spend is not the menu's doing, and is never sent as if it were.
	var menu := Node.new()
	menu.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(menu)
	if hearing:
		MenuPause.hold(menu)
		ok(Net._menu_open, "a menu is open on this machine")
	await step("he drinks a potion", func():
		fresh(cyrus, spot(2, 2))
		put(him, spot(16, 5))
		cyrus.hp = 300, func():
		await casts("cure_potion", cyrus.position))
	await step("somebody is bought off", func():
		fresh(alithia, spot(5, 2))
		put(others[0], spot(7, 2))
		others[0]["bribe_price"] = 60, func():
		await casts("bribe", others[0].position, true))
	ok(others[0].get("taken", "") == "bought", "and is gone", str(others[0].get("taken")))
	if hearing:
		MenuPause.release(menu)
		ok(Net._changes_out.is_empty(), "the menu shut, nothing is sent: it changed nothing", str(Net._changes_out))
		Net._changes_out.clear()
		Net._change_base.clear()
	menu.queue_free()
	await step("she looks for magic", func():
		fresh(alithia, spot(5, 2)), func():
		await casts("detect_magic", alithia.position))
	await step("he turns the other unseen", func():
		fresh(prometheus, spot(4, 3))
		put(enfina, spot(6, 3)), func():
		await casts("invisibility", enfina.position))
	for i in 5:
		await step("turn %d ends" % (i + 1), Callable(), func():
			await ends_turn())
	ok(alithia.status_effects.any(func(entry): return entry.has("shared_uid")), "she sees magic still, a round on")
	# Whoever has not blown himself up meanwhile, as a Bomber will.
	var left: Array = others.filter(func(foe): return foe.get("alive", false) and not foe.has("taken") and not combat.is_hidden(foe))
	ok(left.size() >= 2, "two more are still there", str(others.map(func(foe): return [foe.name, foe.get("alive"), foe.get("taken")])))
	await step("a wall of the map's comes down", func():
		bench()
		fresh(prometheus, spot(2, 3))
		var wall: Dictionary = combat.create_combatant(load("res://data/objects/breakable_wall.tres"), "breakable_wall")
		combat.add_combatant(wall, 1, spot(8, 3))
		wall.hp = 1
		wall["wall_flag"] = WALL, func():
		await casts("fire_blast", spot(8, 3)))
	ok(Campaign.flag(WALL), "and the map will know it")
	await step("and one more is bought, with what is left", func():
		bench()
		fresh(cyrus, spot(2, 2))
		put(left[0], spot(4, 2))
		left[0]["bribe_price"] = 40, func():
		await casts("bribe", left[0].position, true))
	ok(left[0].get("taken", "") == "bought" and Campaign.gold == 0, "gone too, and the purse is empty", "%s, %d" % [left[0].get("taken"), Campaign.gold])
	if not hearing:
		return
	# What something else gives on the host's side, a quest's reward: put on where both stand at the same move, and only there.
	var given: Dictionary = said[steps.back()].duplicate(true)
	given.gold = 30
	given.flags["a_quest_paid"] = true
	given.inventories.enfina[1] = "medicine"
	controller.action_locked = true
	Net._put_on_state(given.duplicate(true))
	ok(Campaign.gold == 0 and not Campaign.flag("a_quest_paid"), "in the middle of something, what the host was given waits", str(Campaign.gold))
	controller.action_locked = false
	var ahead: Dictionary = given.duplicate(true)
	ahead.fight_at[1] += 1
	Net._put_on_state(ahead)
	ok(Campaign.gold == 0, "a move ahead of here, it waits too", str(Campaign.gold))
	Net._put_on_state(given.duplicate(true))
	ok(Campaign.gold == 30 and Campaign.flag("a_quest_paid") and Campaign.inventory_of("enfina")[1] == "medicine", "both waiting for the same move, it is here as well",
		"%d, %s, %s" % [Campaign.gold, Campaign.flag("a_quest_paid"), Campaign.inventory_of("enfina")])
	log_line("-- paid there with gold this machine has not heard of --")
	var last: Dictionary = left[1]
	bench()
	fresh(cyrus, spot(2, 2))
	put(last, spot(4, 2))
	last["bribe_price"] = 50
	ok(combat.refusal_for(cyrus, SkillDatabase.skills.bribe, last.position) != "", "with 30 here, nobody here buys one who wants 50",
		combat.refusal_for(cyrus, SkillDatabase.skills.bribe, last.position))
	var bribed: Array = moves["and one more is bought, with what is left"][0].duplicate(true)
	moves["the host's bribe"] = [[Net.fight_turn, cyrus.id, bribed[2], [bribed[3][0], last.position] + bribed[3].slice(2)]]
	await makes("the host's bribe")
	await stands()
	ok(last.get("taken", "") == "bought" and Campaign.gold == 0, "the host's own goes through, and leaves nothing", "%s, %d" % [last.get("taken"), Campaign.gold])
