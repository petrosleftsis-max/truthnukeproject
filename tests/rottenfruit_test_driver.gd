extends Node
## Rotten Fruit and Environmental Counterplay, the designer's trial of 2026-12-10 for Erysichthon's stage
## (docs/erysichthon.md "The trees, and the fruit they drop"; Combat "Thrown to be eaten"): two Sacred Trees at first and six
## more the moment he is Famished, once, three to the south and three to the north; a Rotten Fruit out of every tree destroyed, however it goes; thrown for the one action
## Use costs (Cyrus's secondary one); 25 poison by his resistance, 50 off his belly and none of it off his health, 50 stagger
## (both 30 until the designer's playtest of 2026-12-11),
## in that order; his bar filled by a fruit and a torn belly at once; Reeling with the belly whole; Gate Devour with nothing to
## say to it; nothing of it left after the fight; what the player is told; and what is counted (tools/lab_metrics.gd).

var LOG_PATH := HarnessLog.path_for("rottenfruit")
var _log: FileAccess
var _fail = 0
var combat = null
var said: Array = []
const STAGE := "res://data/encounters/boss_erysichthon.tres"


func log_line(t): _log.store_line(t); _log.flush()

func ok(condition: bool, label: String, detail: String = ""):
	if condition:
		log_line("  PASS  %s %s" % [label, detail])
	else:
		_fail += 1
		log_line("  FAIL  %s %s" % [label, detail])


var _orchard_line := ""


func log_message(line: String):
	_orchard_line = line


func _ready():
	_log = FileAccess.open(LOG_PATH, FileAccess.WRITE)
	get_tree().create_timer(280.0, true, false, true).timeout.connect(func():
		log_line("DID NOT FINISH"); get_tree().quit(2))
	await get_tree().process_frame
	var fruit := preload("res://exploration/OrchardFruit.gd").new()
	var expected := "Nobody within %d tiles seems willing to eat this." % fruit.FRUIT.thrown_as.max_range
	fruit.interact(self)
	ok(_orchard_line.strip_edges() == expected and not fruit.only_once, "A reusable orchard clue reads the actual reach without a combat hint")
	fruit.free()
	await the_trees_come()
	await before_his_first_feast()
	await dropped()
	await thrown()
	await what_it_does()
	await tearing_it_open()
	await reeling_with_it_whole()
	await no_devouring_it()
	await felled_by_it()
	await what_is_said()
	await nothing_left_of_it()
	await counted()
	log_line("FAILURES: %d" % _fail)
	get_tree().quit(0 if _fail == 0 else 1)


func settle(frames: int = 3):
	for i in frames:
		await get_tree().process_frame


func who(key: String) -> Dictionary:
	for comb in combat.combatants:
		if comb.get("combatant_key", "") == key and comb.alive:
			return comb
	return {}


func all_of(key: String) -> Array:
	return combat.combatants.filter(func(comb): return comb.get("combatant_key", "") == key and comb.alive)


func put(comb: Dictionary, tile: Vector2i):
	var from: Vector2i = comb.position
	comb.position = tile
	combat.controller.reposition_combatant(from, tile)
	var sprite = comb.get("sprite")
	if sprite != null and is_instance_valid(sprite):
		sprite.position = combat.sprite_point(comb)


func heard(words: String) -> bool:
	return said.any(func(line): return words in line)


func open_fresh() -> Node:
	Campaign.reset()
	Campaign.current_encounter = load(STAGE)
	var game = load("res://scenes/game.tscn").instantiate()
	get_tree().root.add_child(game)
	await settle(8)
	combat = game.get_node("VisualCombat")
	if combat.deployment_active:
		combat.finish_deployment()
		await settle(1)
	combat.reaction_prompt = null
	said.clear()
	combat.update_information.connect(func(line): said.append(line))
	for comb in combat.combatants:
		comb.reaction_used = true
	return game


func close(game: Node):
	game.queue_free()
	await settle()
	log_line("")


## `comb`'s turn, with everything still to spend.
func turn_of(comb: Dictionary):
	combat.current_combatant = combat.combatants.find(comb)
	comb.skill_used_this_turn = false
	comb.secondary_used_this_turn = false
	combat.controller.set_controlled_combatant(comb)


## The tree standing at `index`, broken by `by`, and the fruit it drops.
func fruit_from(index: int, by: Dictionary) -> Dictionary:
	var tree: Dictionary = all_of("sacred_tree")[index]
	var had := all_of("rotten_fruit")
	tree.hp = 0
	tree["broken_by"] = by
	combat.combatant_die(tree)
	for fruit in all_of("rotten_fruit"):
		if not had.any(func(old): return is_same(old, fruit)):
			return fruit
	return {}


## `comb` stood beside `thing`, where there is room.
func beside(comb: Dictionary, thing: Dictionary) -> bool:
	for way in [Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP]:
		var tile: Vector2i = thing.position + way
		if tile == comb.position:
			return true
		if combat.room_for(comb, tile) and combat.get_combatant_at(tile).is_empty():
			put(comb, tile)
			return true
	return false


## A fruit put down where `comb` can throw it at `boss` from beside it: moved there, whatever tree it came from.
func within_reach(fruit: Dictionary, comb: Dictionary, boss: Dictionary) -> bool:
	var rect: Rect2i = combat.rect_of(boss)
	for gap in [3, 4, 5, 2]:
		for y in range(rect.position.y - gap, rect.end.y + gap):
			for x in range(rect.position.x - gap, rect.end.x + gap):
				var tile := Vector2i(x, y)
				if combat.rect_gap(rect, Rect2i(tile, Vector2i.ONE)) != gap or not combat.get_combatant_at(tile).is_empty() or not combat.room_for(fruit, tile):
					continue
				put(fruit, tile)
				if beside(comb, fruit) and not combat.eaters_in_reach(comb, fruit).is_empty():
					return true
	return false


## A belly on `boss` holding `most`, with `left` of it left.
func belly(boss: Dictionary, most: int, left: int):
	combat._feed_belly(boss, most, {"kind": "meal"})
	boss.parts_hp[boss.belly.index] = left


func the_trees_come():
	log_line("======== two trees, and six more once he is Famished ========")
	var game = await open_fresh()
	var boss := who("glutton")
	var most: int = combat.get_effective_stat(boss, "max_hp")
	var first := all_of("sacred_tree")
	ok(first.size() == 2, "two Sacred Trees as it begins", "%s" % [first.map(func(tree): return tree.position)])
	ok(combat.arriving().size() == 6 and combat.arriving().all(func(spawn): return spawn.combatant_key == "sacred_tree"), "six more to come",
		"%d" % combat.arriving().size())
	ok(all_of("rotten_fruit").is_empty(), "no fruit lying about yet")
	ok(first.all(func(tree): return tree.hp == 100 and combat.resistance_of(tree, Damage.Type.FIRE) == combat.resistance_of(first[0], Damage.Type.FIRE)),
		"100 health each still")
	# Somebody on one of the tiles they come up on: that one comes up beside them.
	var cyrus := who("cyrus")
	var wanted: Vector2i = combat.arriving()[0].position
	put(cyrus, wanted)
	boss.hp = int(most * 0.5) + 1
	await combat.advance_turn()
	ok(all_of("sacred_tree").size() == 2, "a health over half: no more yet", "%d of %d" % [boss.hp, most])
	said.clear()
	combat.lose_hp(boss, 1, Damage.Type.PHYSICAL, cyrus)
	ok(boss.phase_name == "Famished", "half his health: Famished", "%d, %s" % [boss.hp, boss.phase_name])
	var trees := all_of("sacred_tree")
	ok(trees.size() == 8 and combat.arriving().is_empty(), "  and six more at once, before anything else is done", "%d" % trees.size())
	ok(said.filter(func(line): return "push up through the ground" in line).size() == 1 and not heard("joins the fight"), "  said once, not six times",
		"%s" % [said])
	var new_ones := trees.filter(func(tree): return not first.any(func(old): return is_same(old, tree)))
	var open := new_ones.all(func(tree): return not combat.controller.is_tile_blocking(tree.position, 0))
	var alone := trees.all(func(tree): return combat.combatants_at(tree.position).size() == 1)
	ok(open and alone, "  each on open ground, with nobody else on it", "%s" % [new_ones.map(func(tree): return tree.position)])
	ok(cyrus.position == wanted and new_ones.any(func(tree): return tree.position != wanted and combat.get_position_distance(tree.position, wanted) <= 2),
		"  the one that would have come up under Cyrus beside him instead")
	# The designer, 2026-12-11: "two groups of three trees", near and far; "a single well-aimed Wildfire can affect all three trees in
	# that group", "a single Wildfire cannot affect both groups". One of them was shifted a tile just now, off Cyrus.
	var south := new_ones.filter(func(tree): return tree.position.y > -10)
	var north := new_ones.filter(func(tree): return tree.position.y < -20)
	ok(south.size() == 3 and north.size() == 3, "  three to the south, by the party, and three to the north", "%s / %s" % [south.map(func(tree): return tree.position), north.map(func(tree): return tree.position)])
	for nade in [SkillDatabase.skills["wildfire"], ItemDatabase.item("wildfire_gate_nade")]:
		var whole := {"south": {}, "north": {}}
		var both := 0
		for y in range(-30, 0):
			for x in range(38, 62):
				var aim := Vector2i(x, y)
				if combat.controller.is_tile_blocking(aim, 0):
					continue
				var lit: Array = combat.get_impact_tiles(nade, cyrus.position, aim, 0, cyrus.size, cyrus)
				var near_ones: int = south.filter(func(tree): return tree.position in lit).size()
				var far_ones: int = north.filter(func(tree): return tree.position in lit).size()
				if near_ones == 3:
					whole.south[aim] = true
				if far_ones == 3:
					whole.north[aim] = true
				if near_ones > 0 and far_ones > 0:
					both += 1
		ok(whole.south.size() >= 3 and whole.north.size() >= 3 and both == 0, "  one %s catches all three of either, and none catches any of both" % nade.name,
			"%d places for the south, %d for the north, %d for both" % [whole.south.size(), whole.north.size(), both])
	ok(new_ones.all(func(tree): return tree.side == boss.side and tree.object.fed_on and tree.max_hp == 100), "  trees like the first two")
	# Once.
	boss.hp = most
	combat.lose_hp(boss, int(most * 0.6), Damage.Type.PHYSICAL, cyrus)
	combat.lose_hp(boss, int(most * 0.2), Damage.Type.PHYSICAL, cyrus)
	for i in 3:
		combat._bring_in_arrivals(true)
	ok(all_of("sacred_tree").size() == 8, "healed and hurt past half again, and past a quarter: no more of them", "%d, %s" % [all_of("sacred_tree").size(), boss.phase_name])
	# The Gnawers: one out of every tree standing at his turns from three quarters down, but not at the first since it came up (the
	# designer, 2026-12-11).
	for tree in all_of("sacred_tree"):
		if not new_ones.any(func(other): return is_same(other, tree)):
			tree["turns_stood"] = 3
	combat._called_out_of_things(boss)
	ok(all_of("gnawer").size() == 2, "his first turn with the six up: a Gnawer out of the first two only", "%d" % all_of("gnawer").size())
	combat._called_out_of_things(boss)
	ok(all_of("gnawer").size() == 10, "  and his next, one out of all eight", "%d" % all_of("gnawer").size())
	await close(game)


func before_his_first_feast():
	log_line("======== up before his first Feast, even when his own turn brings it on ========")
	var game = await open_fresh()
	var boss := who("glutton")
	var cyrus := who("cyrus")
	var most: int = combat.get_effective_stat(boss, "max_hp")
	for comb in combat.combatants:
		if comb.side == 0:
			comb.max_hp = 900
			comb.hp = 900
	# Poison ticking as his turn begins takes him past half: Famished, trees, and then he Feasts.
	boss.hp = int(most * 0.5) + 2
	combat.apply_effect(cyrus, boss, SkillDatabase.skills["poison_bottle"].effects[0] if SkillDatabase.skills.has("poison_bottle") else ItemDatabase.items["poison_bottle"].effects[0],
		ItemDatabase.items["poison_bottle"], false)
	ok(boss.status_effects.any(func(entry): return entry.get("condition") != null and entry.condition.display_name == "Poisoned"), "he is Poisoned, two points over half")
	var order := []
	combat.metric.connect(func(kind, data):
		if kind == "thing_came":
			order.append("tree")
		elif kind == "action" and data.get("skill") == SkillDatabase.skills.feast:
			order.append("feast"))
	var p: int = combat.combatants.find(cyrus)
	combat.turn_queue = [p, combat.combatants.find(boss), p]
	combat.turn = 0
	combat.current_combatant = p
	await combat.advance_turn()
	await settle(4)
	ok(order.has("feast") and order.find("feast") == 6 and order.slice(0, 6).all(func(what): return what == "tree"), "six trees up, then Feast",
		"%s (%s)" % [order, boss.phase_name])
	await close(game)


func dropped():
	log_line("======== a fruit from every tree destroyed ========")
	var game = await open_fresh()
	var boss := who("glutton")
	var enfina := who("enfina")
	var prometheus := who("prometheus")
	var trees := all_of("sacred_tree")
	# By a blow.
	var tree: Dictionary = trees[0]
	var stood: Vector2i = tree.position
	tree.hp = 1
	said.clear()
	var blow: SkillDefinition = SkillDatabase.skills["greatsword_attack"]
	combat.do_damage(enfina, tree, blow.all_effects()[0], blow)
	var fruit := who("rotten_fruit")
	ok(not tree.alive and all_of("rotten_fruit").size() == 1 and fruit.get("position", Vector2i.ZERO) == stood, "struck down: a Rotten Fruit where it stood",
		"%s" % fruit.get("position", "none"))
	ok(heard("drops a [color=orange]Rotten Fruit[/color]"), "  said so")
	ok(not fruit.object.breakable and not fruit.object.fed_on and fruit.object.icon != tree.object.icon,
		"  a thing of its own, with a picture of its own")
	# Nothing hurts it.
	combat.do_damage(prometheus, fruit, blow.all_effects()[0], blow)
	ok(fruit.alive and fruit.hp == fruit.max_hp, "  and nothing hurts it: it lies there till it is thrown")
	ok(enfina.skill_list.has("use") and who("cyrus").skill_list.has("use") and who("alithia").skill_list.has("use") and prometheus.skill_list.has("use"),
		"  everybody in the party can Use it")
	# By him, eating it down.
	var second: Dictionary = trees[1]
	second.hp = 5
	var his_hp: int = boss.hp
	var claw: SkillDefinition = SkillDatabase.skills["claw"]
	combat.do_damage(boss, second, claw.all_effects()[0], claw)
	ok(not second.alive and all_of("rotten_fruit").size() == 2, "eaten down by Erysichthon himself: one too", "%d" % all_of("rotten_fruit").size())
	ok(boss.hp <= his_hp + 5, "  and the fruit is none of what he ate")
	# By the fire of the arena's own, or anything else that brings it to nothing.
	combat.lose_hp(boss, int(combat.get_effective_stat(boss, "max_hp") * 0.5) + 1, Damage.Type.PHYSICAL, enfina)
	var more := all_of("sacred_tree")
	ok(more.size() == 6, "six more come up", "%d" % more.size())
	var last: Dictionary = more[0]
	last.hp = 0
	combat.combatant_die(last)
	ok(all_of("rotten_fruit").size() == 3, "burnt down by nobody in particular: one as well")
	# Enfina, alight and smashing straight through one: off the line she walks along.
	var through: Dictionary = more[1]
	var line := [through.position, through.position + Vector2i.RIGHT, through.position + Vector2i(2, 0)]
	combat._kept_clear = line
	through.hp = 0
	combat.combatant_die(through)
	combat._kept_clear = []
	var off: Dictionary = all_of("rotten_fruit").back()
	ok(all_of("rotten_fruit").size() == 4 and not off.position in line, "one broken by somebody going through it: its fruit lies out of their way",
		"%s, going along %s" % [off.position, line])
	ok(all_of("sacred_tree").size() == 4 and all_of("gnawer").is_empty(), "and no Gnawer comes out of a fruit")
	await close(game)


func thrown():
	log_line("======== picked up and thrown, for the one action ========")
	var game = await open_fresh()
	var boss := who("glutton")
	var cyrus := who("cyrus")
	var alithia := who("alithia")
	var controller = combat.controller
	var use: SkillDefinition = SkillDatabase.skills["use"]
	ok(combat.secondary_grants(cyrus).has("use") and not combat.secondary_grants(alithia).has("use"), "Use is a secondary action for Cyrus (Quick Hands), and for nobody else here")
	var fruit := fruit_from(0, cyrus)
	ok(within_reach(fruit, cyrus, boss), "Cyrus beside a fruit, Erysichthon in its reach", "fruit %s, him %s, Erysichthon %s" % [fruit.position, cyrus.position, boss.position])
	turn_of(cyrus)
	var bag: Array = Campaign.inventory_of("cyrus").duplicate()
	var his_hp: int = boss.hp
	# The two clicks of the player.
	controller._selected_skill = "use"
	controller._selected_skill_is_secondary = true
	controller.begin_target_selection()
	ok(controller.refusal_at(fruit.position, fruit) == "", "the fruit can be clicked", controller.refusal_at(fruit.position, fruit))
	await controller.confirm_skill_target(fruit.position)
	ok(is_same(controller.throwing_to_eat(), fruit) and fruit.alive and not cyrus.secondary_used_this_turn and not cyrus.skill_used_this_turn and boss.hp == his_hp,
		"the first click picks it up: nothing spent, and it is still there")
	var aim: Vector2i = combat.nearest_tile_of(boss, cyrus.position)
	ok(controller.refusal_at(aim, boss) == "", "  now it is aimed at him", controller.refusal_at(aim, boss))
	ok(controller.refusal_at(alithia.position, alithia) != "", "  not at a friend", controller.refusal_at(alithia.position, alithia))
	var gnawers: Array = all_of("sacred_tree")
	ok(controller.refusal_at(gnawers[0].position, gnawers[0]) != "", "  nor at a tree", controller.refusal_at(gnawers[0].position, gnawers[0]))
	said.clear()
	await controller.confirm_skill_target(aim)
	await settle()
	ok(not fruit.alive and boss.hp == his_hp - 38, "the second throws it: 38 damage, and it is gone", "%d off" % [his_hp - boss.hp])
	ok(cyrus.secondary_used_this_turn and not cyrus.skill_used_this_turn, "  for his secondary action, and nothing else")
	ok(is_same(combat.get_current_combatant(), cyrus) and combat.has_action_left(cyrus), "  his main action still his to use, the turn going on")
	ok(Campaign.inventory_of("cyrus") == bag, "  his bags as they were")
	ok(controller.throwing_to_eat().is_empty() and not controller._skill_selected, "  aiming is over")
	# Called off between the two.
	fruit = fruit_from(0, cyrus)
	within_reach(fruit, alithia, boss)
	turn_of(alithia)
	controller._selected_skill = "use"
	controller._selected_skill_is_secondary = false
	controller.begin_target_selection()
	await controller.confirm_skill_target(fruit.position)
	controller.cancel_skill_selection()
	ok(fruit.alive and not alithia.skill_used_this_turn, "called off between the clicks: nothing spent, the fruit where it was")
	# Anybody else's main action - as it goes over a network too, in one move with both tiles.
	his_hp = boss.hp
	await combat.use_skill("use", alithia, fruit.position, true, false, combat.nearest_tile_of(boss, alithia.position))
	await settle()
	ok(not fruit.alive and boss.hp == his_hp - 38 and alithia.skill_used_this_turn and not alithia.secondary_used_this_turn, "Alithia throws one for her main action")
	# Too far from him, and from beside it only.
	combat.lose_hp(boss, 400, Damage.Type.PHYSICAL, cyrus)
	fruit = fruit_from(0, cyrus)
	var far := Vector2i(-99999, -99999)
	# Sixteen tiles, twice the eight it was (the designer, 2026-12-11: "double the range that the fruits can be thrown").
	ok(fruit.object.thrown_as.max_range == 16, "it goes 16 tiles", "%d" % fruit.object.thrown_as.max_range)
	for y in range(-60, 30):
		for x in range(10, 90):
			var tile := Vector2i(x, y)
			if far.x == -99999 and combat.rect_gap(combat.rect_of(boss), Rect2i(tile, Vector2i.ONE)) >= 19 and combat.room_for(cyrus, tile) and combat.get_combatant_at(tile).is_empty() \
					and [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN].any(func(way): return combat.room_for(cyrus, tile + way) and combat.get_combatant_at(tile + way).is_empty()):
				far = tile
	ok(far.x != -99999, "somewhere on the field nineteen tiles from him")
	if far.x == -99999:
		pass
	else:
		put(fruit, far)
		beside(cyrus, fruit)
		turn_of(cyrus)
		ok("within 16 tiles" in combat.refusal_for(cyrus, use, fruit.position), "out of its reach: refused, and why", combat.refusal_for(cyrus, use, fruit.position))
		await combat.use_skill("use", cyrus, fruit.position, true, true)
		ok(fruit.alive and not cyrus.secondary_used_this_turn, "  nothing spent")
	await close(game)


func what_it_does():
	log_line("======== 25 poison by his resistance, 50 off the belly, 50 stagger ========")
	var game = await open_fresh()
	var boss := who("glutton")
	var cyrus := who("cyrus")
	var fruit := fruit_from(0, cyrus)
	within_reach(fruit, cyrus, boss)
	turn_of(cyrus)
	# No belly.
	ok(not combat.belly_open(boss), "no belly yet")
	var comes_to: Dictionary = combat.eaten_outcome(boss, fruit)
	ok(comes_to.damage == 38 and not comes_to.belly and is_equal_approx(comes_to.stagger, 50.0), "foreseen: 38 poison, 50 stagger", "%s" % comes_to)
	var his_hp: int = boss.hp
	said.clear()
	await combat.use_skill("use", cyrus, fruit.position, true, true)
	ok(boss.hp == his_hp - 38, "25 poison comes to 38 with his weakness to it, his Defense no help", "%d" % [his_hp - boss.hp])
	ok(is_equal_approx(boss.stagger, 50.0), "50 on his stagger bar, with no belly at all", "%s of %s" % [boss.stagger, boss.stagger_max])
	ok(not combat.belly_open(boss), "  and it starts no belly")
	ok(heard("swallows it whole") and heard("38 poison damage (vulnerable)") and heard("by 50 (50 of 150)"), "the log says all of it", "%s" % [said])
	# The same from anybody: nothing of the thrower's in it.
	combat.lose_hp(boss, 1, Damage.Type.PHYSICAL, cyrus)
	fruit = fruit_from(0, cyrus)
	var prometheus := who("prometheus")
	within_reach(fruit, prometheus, boss)
	turn_of(prometheus)
	# A belly of 100, and somebody's Self and health in it.
	belly(boss, 100, 100)
	his_hp = boss.hp
	var bar: float = boss.stagger
	var held: int = boss.belly.get("items", []).size()
	said.clear()
	await combat.use_skill("use", prometheus, fruit.position, true, false)
	ok(boss.hp == his_hp - 38, "a belly of 100, thrown by Prometheus: 38 off his health, and not a point more", "%d" % [his_hp - boss.hp])
	ok(int(boss.parts_hp[boss.belly.index]) == 50 and int(boss.belly.most) == 100, "  50 off his belly: 50 of 100 left", "%d of %d" % [boss.parts_hp[boss.belly.index], boss.belly.most])
	ok(is_equal_approx(boss.stagger, bar + 50.0) and boss.get("staggers", 0) == 0, "  50 more on the bar, and the belly still whole adds none")
	ok(boss.belly.get("items", []).size() == held and combat.belly_fed(boss) == 100.0, "  nothing of it kept among what he devoured")
	ok(heard("from the inside: 50 damage to it (50 of 100 left)"), "  said so", "%s" % [said])
	await close(game)


func tearing_it_open():
	log_line("======== a fruit that tears the belly open: both staggers, one rupture ========")
	var game = await open_fresh()
	var boss := who("glutton")
	var cyrus := who("cyrus")
	var tears := [0]
	combat.metric.connect(func(kind, _data):
		if kind == "belly_broken":
			tears[0] += 1)
	var fruit := fruit_from(0, cyrus)
	within_reach(fruit, cyrus, boss)
	turn_of(cyrus)
	# What it holds: a spell and some of Prometheus's Intellect, to see it come back.
	var prometheus := who("prometheus")
	var before: int = combat.stat_of(prometheus, prometheus.main_stat)
	combat.drain_stat(boss, prometheus, 10, 1, 0.1)
	belly(boss, 40, 25)
	var most := int(boss.belly.most)
	var his_hp: int = boss.hp
	var comes_to: Dictionary = combat.eaten_outcome(boss, fruit)
	var share: float = combat.belly_stagger(boss, combat.belly_fed(boss))
	ok(comes_to.tears and is_equal_approx(comes_to.belly_stagger, share) and is_equal_approx(comes_to.bar_after, 50.0 + share), "foreseen: torn open, %.1f from it and 50 of its own" % share)
	said.clear()
	await combat.use_skill("use", cyrus, fruit.position, true, true)
	await settle()
	ok(tears[0] == 1 and not combat.belly_open(boss), "25 left of a belly of %d: torn open, once" % most, "%d" % tears[0])
	ok(boss.hp == his_hp - 38, "  38 off his health still, the 25 not told twice", "%d" % [his_hp - boss.hp])
	ok(combat.stat_of(prometheus, prometheus.main_stat) == before, "  Prometheus has back what was devoured", "%d, %d" % [before, combat.stat_of(prometheus, prometheus.main_stat)])
	ok(is_equal_approx(boss.stagger, 50.0 + share), "  the bar has both: three quarters of the belly and the fruit's 50", "%s" % boss.stagger)
	# Each said on its own line (the designer, 2026-12-12: the tear's share was said nowhere, so the fruit seemed to stagger by it all).
	var torn_at := -1
	var fruit_at := -1
	for i in said.size():
		if "Tearing its belly open staggers" in said[i]:
			torn_at = i
		if "Rotten Fruit[/color] staggers" in said[i]:
			fruit_at = i
	ok(torn_at >= 0 and ("by %d (%d of %d)" % [roundi(share), roundi(share), roundi(boss.stagger_max)]) in said[torn_at],
		"  the log says the tear's share on a line of its own", "%s" % [said])
	ok(fruit_at > torn_at and ("by 50 (%d of %d)" % [roundi(50.0 + share), roundi(boss.stagger_max)]) in said[fruit_at],
		"  then the fruit's line, with only its own 50", "%s" % [said])
	# Both at once, the bar filled only by the two together: staggered once, and nothing over.
	combat.lose_hp(boss, 1, Damage.Type.PHYSICAL, cyrus)
	fruit = fruit_from(0, cyrus)
	within_reach(fruit, cyrus, boss)
	turn_of(cyrus)
	belly(boss, 40, 10)
	share = combat.belly_stagger(boss, combat.belly_fed(boss))
	boss.stagger = 150.0 - share - 20.0
	ok(combat.eaten_outcome(boss, fruit).staggers, "20 short of full with the belly's alone: foreseen to stagger him")
	await combat.use_skill("use", cyrus, fruit.position, true, true)
	await settle()
	ok(tears[0] == 2 and boss.get("staggers", 0) == 1 and combat.is_staggered(boss), "  the belly's share, then the fruit's: staggered, once")
	ok(heard("by 50 - that fills the bar"), "  and the fruit's line says it fills the bar", "%s" % [said])
	ok(is_zero_approx(boss.stagger) and boss.get("reeling_until", -1) == cyrus.id, "  the bar empty, Reeling until Cyrus's next turn", "%s" % boss.stagger)
	ok(not combat.has_restriction(boss, "skips_turn"), "  and he keeps his turn")
	await close(game)


func reeling_with_it_whole():
	log_line("======== staggered with the belly whole ========")
	var game = await open_fresh()
	var boss := who("glutton")
	var cyrus := who("cyrus")
	var enfina := who("enfina")
	var alithia := who("alithia")
	var prometheus := who("prometheus")
	var fruit := fruit_from(0, cyrus)
	within_reach(fruit, cyrus, boss)
	# Swallowed: Alithia. Devoured: Prometheus's main attribute, some of Enfina's health, a spell.
	var chomp: SkillDefinition = SkillDatabase.skills["chomp"]
	alithia.hp = 40
	combat.swallow_whole(boss, alithia, chomp.effects[0], chomp)
	combat.drain_stat(boss, prometheus, 10, 1, 0.1)
	combat.drain_health(boss, enfina, 12, 0.5)
	var stat_now: int = combat.stat_of(prometheus, prometheus.main_stat)
	var drained: Dictionary = prometheus.get("drained", {}).duplicate()
	var max_now: int = combat.get_effective_stat(enfina, "max_hp")
	belly(boss, 100, int(combat.belly_fed(boss)) + 100)
	var most := int(boss.belly.most)
	boss.parts_hp[boss.belly.index] = most
	var his_hp: int = boss.hp
	boss.stagger = 100.0
	turn_of(cyrus)
	ok(combat.is_inside(alithia) and not drained.is_empty(), "Alithia in his belly, and some of Prometheus", "belly %d, %s" % [most, drained])
	said.clear()
	await combat.use_skill("use", cyrus, fruit.position, true, true)
	await settle()
	ok(combat.is_staggered(boss) and boss.get("staggers", 0) == 1 and is_zero_approx(boss.stagger), "100 and the fruit's 50: staggered", "%s" % boss.stagger)
	ok(combat.belly_open(boss) and int(boss.belly.most) >= 1 and int(boss.parts_hp[boss.belly.index]) > 0, "  his belly is not torn", "%d of %d" % [boss.parts_hp[boss.belly.index], boss.belly.most])
	ok(prometheus.get("drained", {}) == drained and combat.stat_of(prometheus, prometheus.main_stat) == stat_now and combat.get_effective_stat(enfina, "max_hp") == max_now,
		"  what he devoured is still his", "%s" % prometheus.get("drained", {}))
	ok(not combat.is_inside(alithia) and alithia.alive, "  whoever was swallowed is heaved up, as any stagger does")
	ok(not combat._can_react(boss), "  he cannot react")
	ok(boss.hp == his_hp - 38, "  38 off his health, no more", "%d" % [his_hp - boss.hp])
	# +50% on a blow at the belly, on it and on him.
	var blow: SkillDefinition = SkillDatabase.skills["greatsword_attack"]
	var part: Vector2i = belly_tile(boss)
	var at_belly := {}
	for reeling in [true, false]:
		if not reeling:
			combat._reeling_ends_for(cyrus)
		boss.parts_hp[boss.belly.index] = most
		var left: int = boss.parts_hp[boss.belly.index]
		var health: int = boss.hp
		combat._aimed_tile = part
		combat.do_damage(enfina, boss, blow.all_effects()[0], blow)
		combat._aimed_tile = Combat.NO_AREA
		at_belly[reeling] = [left - int(boss.parts_hp[boss.belly.index]) if combat.belly_open(boss) else left, health - boss.hp]
	ok(at_belly[false][0] > 0 and absf(float(at_belly[true][0]) / float(at_belly[false][0]) - 1.5) < 0.06, "Enfina's Greatsword at the belly: half as much again while he reels",
		"%d against %d on it; %d against %d on him" % [at_belly[true][0], at_belly[false][0], at_belly[true][1], at_belly[false][1]])
	# A fruit while he reels: the poison is harder, the belly's 50 the same, no stagger.
	combat.lose_hp(boss, 1, Damage.Type.PHYSICAL, cyrus)
	boss.stagger = 149.0
	combat.add_stagger(boss, 1.0, "a test")
	ok(combat.is_staggered(boss), "reeling again")
	fruit = fruit_from(0, cyrus)
	within_reach(fruit, cyrus, boss)
	turn_of(cyrus)
	boss.parts_hp[boss.belly.index] = most
	his_hp = boss.hp
	var staggers: int = boss.staggers
	said.clear()
	await combat.use_skill("use", cyrus, fruit.position, true, true)
	ok(his_hp - boss.hp in [56, 57], "a fruit while he reels: 38 and half as much again", "%d" % [his_hp - boss.hp])
	ok(most - int(boss.parts_hp[boss.belly.index]) == 50, "  his belly's 50 is 50: nothing adds to it", "%d" % [most - int(boss.parts_hp[boss.belly.index])])
	ok(is_zero_approx(boss.stagger) and boss.staggers == staggers and heard("staggered already"), "  and no stagger, and the log says why", "%s" % boss.stagger)
	await close(game)


## A tile of his that is his belly.
func belly_tile(boss: Dictionary) -> Vector2i:
	for tile in combat.tiles_of(boss):
		if combat.part_index_at(boss, tile) == int(boss.belly.index):
			return tile
	return boss.position


func no_devouring_it():
	log_line("======== Gate Devour has nothing to say to it ========")
	var game = await open_fresh()
	var boss := who("glutton")
	var prometheus := who("prometheus")
	var fruit := fruit_from(0, prometheus)
	within_reach(fruit, prometheus, boss)
	boss.reaction_used = false
	boss["reactions_spent"] = 0
	combat.drain_stat(boss, prometheus, 10, 1, 0.1)
	turn_of(prometheus)
	ok(combat._can_react(boss) and combat.sees_tile(boss, prometheus.position, prometheus), "he can react, and sees Prometheus")
	var his_hp: int = boss.hp
	var main: bool = prometheus.skill_used_this_turn
	await combat.use_skill("use", prometheus, fruit.position, true, false)
	ok(not main and not fruit.alive and boss.hp == his_hp - 38, "thrown, and it lands", "%d" % [his_hp - boss.hp])
	ok(int(boss.get("reactions_spent", 0)) == 0 and not boss.reaction_used and prometheus.get("devoured_spells", {}).is_empty(), "  no reaction of his spent on it, and nothing devoured")
	await close(game)


func felled_by_it():
	log_line("======== the last of him ========")
	var game = await open_fresh()
	var boss := who("glutton")
	var cyrus := who("cyrus")
	var prometheus := who("prometheus")
	var fruit := fruit_from(0, cyrus)
	within_reach(fruit, cyrus, boss)
	turn_of(cyrus)
	boss["lunged"] = true
	combat.drain_stat(boss, prometheus, 10, 1, 0.1)
	belly(boss, 40, 20)
	boss.hp = 30
	ok(combat.eaten_outcome(boss, fruit).lethal, "30 health left: foreseen to fell him")
	await combat.use_skill("use", cyrus, fruit.position, true, true)
	await settle()
	ok(not boss.alive and boss.get("staggers", 0) == 0, "felled by the poison, with no stagger first")
	ok(prometheus.get("drained", {}).values().all(func(gone): return gone == 0) or prometheus.get("drained", {}).is_empty(), "  and what he devoured comes back, as ever", "%s" % prometheus.get("drained", {}))
	await close(game)


func what_is_said():
	log_line("======== what the player is told ========")
	var game = await open_fresh()
	var boss := who("glutton")
	var cyrus := who("cyrus")
	var hud = combat.game_ui
	var tree: Dictionary = all_of("sacred_tree")[0]
	var of_tree: Array = combat.ground_said(tree.position)
	ok(of_tree.any(func(part): return part.title.begins_with("Sacred Tree") and part.lines.any(func(line): return "drops a Rotten Fruit" in line)), "a tree pointed at says what it drops", "%s" % [of_tree])
	var fruit := fruit_from(0, cyrus)
	within_reach(fruit, cyrus, boss)
	belly(boss, 100, 100)
	var of_fruit: Array = combat.ground_said(fruit.position)
	var lines := []
	for part in of_fruit:
		lines.append_array(part.lines)
	ok(lines.any(func(line): return "38 poison damage" in line) and lines.any(func(line): return "50 to its belly" in line) and lines.any(func(line): return "50 stagger" in line),
		"a fruit says what it does to him", "%s" % [lines])
	ok(not CombatantDatabase.combatants["sacred_tree"].glossary_text.is_empty() and "Rotten Fruit" in CombatantDatabase.combatants["sacred_tree"].glossary_text
		and not CombatantDatabase.combatants["rotten_fruit"].glossary_text.is_empty(), "so does the glossary")
	# The designer, 2026-12-11: "Remove the explanation under the stagger bar. The player should be able to learn that intuitively".
	var under: Array = hud._boss_bars.find_children("Hint", "Label", true, false)
	ok(boss.stagger_def.hint == "" and under.size() == 1 and not under[0].visible, "nothing is explained under his stagger bar")
	ok(heard("Rotten Fruit"), "the log says it was dropped")
	# The prompt, at both clicks.
	turn_of(cyrus)
	var controller = combat.controller
	controller._selected_skill = "use"
	controller._selected_skill_is_secondary = true
	controller.begin_target_selection()
	controller._preview_hits(fruit.position)
	var first := prompt(hud)
	ok(hud._hit_preview != null and hud._hit_preview.visible and first.any(func(line): return "Pick it up and throw it at Erysichthon" in line) and first.any(func(line): return "38 poison damage" in line),
		"over the fruit: what throwing it would come to", "%s" % [first])
	await controller.confirm_skill_target(fruit.position)
	controller._preview_hits(combat.nearest_tile_of(boss, cyrus.position))
	var second := prompt(hud)
	ok(second.any(func(line): return "Thrown at Erysichthon" in line) and second.any(func(line): return "50 of 100 left" in line) and second.any(func(line): return "50 of 150" in line),
		"over him, with it in hand: the poison, the belly and the stagger", "%s" % [second])
	boss.stagger = 130.0
	boss.parts_hp[boss.belly.index] = 20
	controller._preview_hits(combat.nearest_tile_of(boss, cyrus.position))
	second = prompt(hud)
	ok(second.any(func(line): return "tears it open" in line) and second.any(func(line): return "this staggers it" in line), "  and when it would tear it open, or stagger him", "%s" % [second])
	await close(game)


## What the aim prompt says now, line by line.
func prompt(hud) -> Array:
	var lines := []
	if hud._hit_rows == null:
		return lines
	for label in hud._hit_rows.find_children("*", "Label", true, false):
		lines.append(label.text)
	return lines


func nothing_left_of_it():
	log_line("======== nothing left of it after the fight ========")
	var game = await open_fresh()
	var boss := who("glutton")
	var cyrus := who("cyrus")
	var bags := {}
	for key in ["enfina", "cyrus", "alithia", "prometheus"]:
		bags[key] = Campaign.inventory_of(key).duplicate()
	fruit_from(0, cyrus)
	fruit_from(0, cyrus)
	ok(all_of("rotten_fruit").size() == 2, "two lying there")
	boss["lunged"] = true
	var won := [false]
	combat.combat_finished.connect(func(): won[0] = true)
	boss.hp = 0
	combat.combatant_die(boss)
	await settle(6)
	ok(won[0], "Erysichthon down: the fight is won, with two fruit still lying there")
	ok(bags.keys().all(func(key): return Campaign.inventory_of(key).filter(func(item): return "fruit" in str(item)).is_empty()), "none of it in anybody's bags")
	ok(not var_to_str(Campaign.snapshot("", Vector2.ZERO)).contains("rotten_fruit"), "nor anywhere in what a save keeps")
	game.queue_free()
	await settle()
	game = await open_fresh()
	ok(all_of("rotten_fruit").is_empty() and all_of("sacred_tree").size() == 2 and combat.arriving().size() == 6, "the fight again: two trees, six to come, and no fruit")
	await close(game)


func counted():
	log_line("======== counted ========")
	var stage: EncounterDefinition = load(STAGE)
	ok(stage.logs_metrics, "his Arena Mode stage is written down, in a file of its own")
	var game = await open_fresh()
	ok(combat.get_children().any(func(child): return child is LabMetrics), "  it is being counted now")
	var boss := who("glutton")
	var cyrus := who("cyrus")
	var alithia := who("alithia")
	var fruit := fruit_from(0, cyrus)
	belly(boss, 100, 100)
	within_reach(fruit, cyrus, boss)
	turn_of(cyrus)
	boss.stagger = 100.0
	await combat.use_skill("use", cyrus, fruit.position, true, true)
	combat._reeling_ends_for(cyrus)
	fruit = fruit_from(0, boss)
	within_reach(fruit, alithia, boss)
	boss.parts_hp[boss.belly.index] = 12
	turn_of(alithia)
	await combat.use_skill("use", alithia, fruit.position, true, false)
	combat.lose_hp(boss, 350, Damage.Type.PHYSICAL, cyrus)
	fruit_from(0, cyrus)
	boss["lunged"] = true
	boss.hp = 0
	combat.combatant_die(boss)
	await settle(8)
	var summary := FileAccess.get_file_as_string(LabMetrics.summary_path())
	ok(LabMetrics.summary_path().contains("arena-erysichthon"), "  named for the stage", LabMetrics.summary_path())
	for words in ["Came during the fight: 6. Destroyed: 3. Still standing: 5", "Dropped: 3. Thrown and eaten: 2. Left lying: 1", "76 damage, 62 to the belly, 100 stagger",
			"Sacred Tree 1 destroyed, by Cyrus", "Sacred Tree 2 destroyed, by Erysichthon", "Cyrus throws a Rotten Fruit at Erysichthon (secondary action): 38 damage; 50 to its belly (100 before, 50 after); 50 stagger, staggering it",
			"Alithia throws a Rotten Fruit at Erysichthon (main action): 38 damage; 12 to its belly (12 before, 0 after), tearing it open; 50 stagger",
			"Staggered with its belly whole: 1 of 1"]:
		ok(summary.contains(words), "  %s" % words)
	ok(summary.contains("Round 1, "), "  with the round and the second of each")
	if _fail > 0:
		log_line(summary)
	var events := FileAccess.get_file_as_string(LabMetrics.events_path())
	ok(events.contains("thrown and eaten") and events.contains("thing destroyed") and events.contains("thing dropped"), "  and each in the events")
	ok(summary.contains("torn open") or summary.contains("Belly"), "  his belly torn open, counted as before")
	await close(game)
