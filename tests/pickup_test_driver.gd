extends Node
## Items lying on the ground (Combat "Lying on the ground"; the designer, 2026-12-11), on Erysichthon's stage, whose belly drops a
## Wildfire Gate Nade the first time it is torn open: once, where the party can get to it; used with Use from beside it - Cyrus's
## secondary action, anybody else's main - there and then, by whoever could throw one out of a bag, with no slot free, at the
## Wildfire's own numbers;
## or kept ready, with something else put down for it when there is no room; nothing spent until then, and nothing lost by calling
## it off, being cancelled or being stopped. Gate Devour has no say in it. What the party put down is theirs again after the
## fight. And what is written down of it (tools/lab_metrics.gd).

var LOG_PATH := HarnessLog.path_for("pickup")
var _log: FileAccess
var _fail = 0
var combat = null
var said: Array = []
var counted: Array = []
const STAGE := "res://data/encounters/boss_erysichthon.tres"
const NADE := "wildfire_gate_nade"


func log_line(t): _log.store_line(t); _log.flush()

func ok(condition: bool, label: String, detail: String = ""):
	if condition:
		log_line("  PASS  %s %s" % [label, detail])
	else:
		_fail += 1
		log_line("  FAIL  %s %s" % [label, detail])


func _ready():
	_log = FileAccess.open(LOG_PATH, FileAccess.WRITE)
	get_tree().create_timer(280.0, true, false, true).timeout.connect(func():
		log_line("DID NOT FINISH"); get_tree().quit(2))
	await get_tree().process_frame
	await falls_out_once()
	await thrown_there_and_then()
	await called_off()
	await whoever_can()
	await kept()
	await swapped()
	await a_stack_put_down()
	await on_the_other_machine()
	await by_his_belly()
	await after_the_fight()
	await written_down()
	await elsewhere_as_before()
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


func heard(words: String) -> bool:
	return said.any(func(line): return words in line)


func open_fresh(stage: String = STAGE) -> Node:
	Campaign.reset()
	Campaign.current_encounter = load(stage)
	var game = load("res://scenes/game.tscn").instantiate()
	get_tree().root.add_child(game)
	await settle(8)
	combat = game.get_node("VisualCombat")
	if combat.deployment_active:
		combat.finish_deployment()
		await settle(1)
	combat.reaction_prompt = null
	said.clear()
	counted.clear()
	combat.update_information.connect(func(line): said.append(line))
	combat.metric.connect(func(kind, data): counted.append([kind, data]))
	for comb in combat.combatants:
		comb.reaction_used = true
	return game


func close(game: Node):
	game.queue_free()
	await settle()
	log_line("")


func turn_of(comb: Dictionary):
	combat.current_combatant = combat.combatants.find(comb)
	comb.skill_used_this_turn = false
	comb.secondary_used_this_turn = false
	combat.controller.set_controlled_combatant(comb)


## His belly grown and torn open, by `by`.
func tear(by: Dictionary):
	var boss := who("glutton")
	combat._feed_belly(boss, 40, {"kind": "meal"})
	combat._break_part(boss, int(boss.belly.index), by)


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


## The player choosing Use and clicking `thing`; left at the question, when there is one.
func use_on(thing: Dictionary, secondary: bool):
	var controller = combat.controller
	controller.set_selected_skill("use", secondary)
	controller.begin_target_selection()
	controller.confirm_skill_target(thing.position)
	await settle(2)


func question() -> Control:
	return combat.game_ui.target_picker()


## The button of the question saying `words`, pressed. False with none such.
func answer(words: String) -> bool:
	var asked := question()
	if asked == null:
		return false
	for i in asked._buttons.size():
		if words in asked._buttons[i].text:
			asked.press(i)
			await settle(3)
			return true
	return false


func texts() -> Array:
	return question()._buttons.map(func(button): return button.text) if question() != null else []


## The six that come up at half his health, up already.
func grove_up():
	var boss := who("glutton")
	combat.lose_hp(boss, boss.hp - int(combat.get_effective_stat(boss, "max_hp") * 0.5), Damage.Type.PHYSICAL, who("cyrus"))


func falls_out_once():
	log_line("======== out of the belly, once ========")
	var game = await open_fresh()
	var boss := who("glutton")
	var cyrus := who("cyrus")
	ok(all_of("lying_item").is_empty(), "nothing on the ground as it begins")
	var bags := {}
	for key in ["enfina", "cyrus", "alithia", "prometheus"]:
		bags[key] = Campaign.inventory_of(key).duplicate()
	tear(cyrus)
	var lying := all_of("lying_item")
	ok(lying.size() == 1 and lying[0].object.lying_item == NADE and lying[0].name == "Wildfire Gate Nade", "torn open the first time: a Wildfire Gate Nade on the ground",
		"%s" % [lying.map(func(thing): return thing.name)])
	ok(heard("Out of the torn belly falls"), "  said so")
	ok(bags.keys().all(func(key): return Campaign.inventory_of(key) == bags[key]), "  and into nobody's bags")
	var nade: Dictionary = lying[0]
	var belly: Array = boss.parts[boss.belly.index].tiles.map(func(cell): return boss.position + cell)
	var off: int = belly.map(func(tile): return combat.get_position_distance(tile, nade.position)).min()
	ok(off <= 4 and not combat.controller.is_tile_blocking(nade.position, 0) and combat.combatants_at(nade.position).size() == 1,
		"  on open ground by the belly, with nobody on it", "%d tiles off, at %s" % [off, nade.position])
	var walked: Dictionary = combat._ground_they_walk(combat.combatants.filter(func(comb): return comb.alive and comb.side == 0))
	ok([Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT].any(func(way): return walked.has(nade.position + way)), "  where the party can walk up to it")
	ok(not nade.object.breakable and nade.object.interactable and not all_of("gnawer").size() > 0, "  nothing hurts it, and no Gnawer comes out of it")
	combat.game_ui.show_unit_card(nade)
	var card: Array = combat.game_ui._unit_card.find_children("*", "Label", true, false).filter(func(label): return not label.is_queued_for_deletion()).map(func(label): return label.text)
	ok(card == ["Wildfire Gate Nade"], "  its card by the pointer is its name, with no health for what nothing hurts", "%s" % [card])
	combat.game_ui.hide_unit_card()
	# Nothing to hit, for a blast over it.
	var wildfire: SkillDefinition = SkillDatabase.skills["wildfire"]
	ok(not combat.get_targets_in_tiles([nade.position], cyrus, false, true).any(func(one): return is_same(one, nade)), "  a blast goes over it", wildfire.name)
	tear(cyrus)
	tear(who("enfina"))
	ok(all_of("lying_item").size() == 1, "torn open twice more: nothing more falls out")
	ok(counted.filter(func(one): return one[0] == "item_fell").size() == 1, "  counted once")
	await close(game)
	# Wherever he stands, and whoever tears it.
	game = await open_fresh()
	boss = who("glutton")
	var wrong := []
	var places := 0
	for anchor in [Vector2i(54, -16), Vector2i(43, -8), Vector2i(54, -7), Vector2i(43, -26), Vector2i(54, -26), Vector2i(47, -20), Vector2i(50, -12)]:
		if not combat.room_for(boss, anchor) and anchor != boss.position:
			continue
		put(boss, anchor)
		places += 1
		var tile: Vector2i = combat._tile_by_the_belly(boss)
		walked = combat._ground_they_walk(combat.combatants.filter(func(comb): return comb.alive and comb.side == 0))
		if combat.controller.is_tile_blocking(tile, 0) or not combat.get_combatant_at(tile).is_empty() \
				or not [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT].any(func(way): return walked.has(tile + way)):
			wrong.append([anchor, tile])
	ok(places >= 4 and wrong.is_empty(), "wherever he stands when it is torn, it is somewhere they can reach", "%d places, %s" % [places, wrong])
	await close(game)


func thrown_there_and_then():
	log_line("======== Cyrus, his baldric full: thrown there and then ========")
	var game = await open_fresh()
	var boss := who("glutton")
	var cyrus := who("cyrus")
	var controller = combat.controller
	grove_up()
	tear(who("enfina"))
	var nade: Dictionary = all_of("lying_item")[0]
	var slots: int = Campaign.combat_slots_of("cyrus")
	var full := []
	for i in slots:
		full.append("cure_potion")
	Campaign.set_inventory("cyrus", full)
	ok(not Campaign.has_room_in("cyrus", "belt"), "nothing more would go on his baldric", "%d slots" % slots)
	# Where the northern three can be thrown at from: the nade moved there with him.
	put(nade, Vector2i(47, -19))
	put(cyrus, Vector2i(47, -20))
	turn_of(cyrus)
	ok(combat.secondary_grants(cyrus).has("use"), "Use is his secondary action")
	# He can react: nothing of a Gate Nade is for Gate Devour.
	boss.reaction_used = false
	boss["reactions_spent"] = 0
	await use_on(nade, true)
	var asked := texts()
	ok(question() != null and controller.a_menu_is_over_the_map(), "clicked: asked what to do with it, the board waiting", "%s" % [asked])
	ok(asked.size() == slots + 1 and "Throw it now" in asked[0] and asked.slice(1).all(func(text): return "put down the Cure Potion" in text),
		"  to throw it now, or to keep it and put one of those he has down")
	ok(await answer("Throw it now"), "throw it now")
	ok(controller._selected_skill == NADE and controller._skill_selected and controller.using_off_the_ground(), "  it is what is being aimed")
	ok(nade.alive and not cyrus.secondary_used_this_turn and not cyrus.skill_used_this_turn, "  nothing spent yet, and it still lies there")
	var item: ItemDefinition = ItemDatabase.item(NADE)
	var wildfire: SkillDefinition = SkillDatabase.skills["wildfire"]
	ok(item.max_range == wildfire.max_range and item.aoe_radius == wildfire.aoe_radius and item.ability_modifier == wildfire.ability_modifier and item.item_power == 40,
		"  Wildfire's own reach, area and damage, at the Gate Nade's power of 40", "%d, %d, %s, power %d" % [item.max_range, item.aoe_radius, item.ability_modifier, item.item_power])
	var north := all_of("sacred_tree").filter(func(tree): return tree.position.y < -22)
	ok(north.size() == 3 and north.all(func(tree): return combat.predict_hit(cyrus, tree, item).lethal), "  enough to destroy a tree", "%s" % [north.map(func(tree): return combat.predict_hit(cyrus, tree, item).damage)])
	var aim: Vector2i = north.filter(func(tree): return tree.position == Vector2i(47, -23))[0].position
	ok(controller.refusal_at(aim, combat.get_combatant_at(aim)) == "", "  aimed at the northern three", controller.refusal_at(aim, combat.get_combatant_at(aim)))
	var bag: Array = Campaign.inventory_of("cyrus").duplicate()
	var standing := all_of("sacred_tree").size()
	said.clear()
	controller.preview_aim_at_combatant(combat.get_combatant_at(aim))
	ok(not controller._aoe_preview_positions.is_empty(), "  where it would land is lit")
	await controller.confirm_skill_target(aim)
	ok(controller._aoe_preview_positions.is_empty(), "  and no longer once it is thrown")
	await settle(3)
	ok(not nade.alive and all_of("lying_item").is_empty(), "thrown: it is gone from the ground")
	ok(north.all(func(tree): return not tree.alive) and all_of("sacred_tree").size() == standing - 3, "  the three of them destroyed, and no other", "%d standing" % all_of("sacred_tree").size())
	ok(all_of("rotten_fruit").size() == 3, "  three Rotten Fruit for it")
	ok(cyrus.secondary_used_this_turn and not cyrus.skill_used_this_turn, "  for his secondary action alone: not Use's and the Gate Nade's both")
	ok(Campaign.inventory_of("cyrus") == bag, "  his bags as they were")
	ok(int(boss.get("reactions_spent", 0)) == 0 and cyrus.get("devoured_spells", {}).is_empty(), "  Gate Devour had nothing to say to it")
	ok(not controller._skill_selected and not controller.using_off_the_ground() and is_same(combat.get_current_combatant(), cyrus), "  aiming over, his main action still his to use")
	var told: Array = counted.filter(func(one): return one[0] == "gate_nade")
	ok(told.size() == 1 and told[0][1].trees == 3 and told[0][1].destroyed == 3 and told[0][1].secondary and told[0][1].from_the_ground, "  counted: three trees, with the secondary action, off the ground",
		"%s" % [told.map(func(one): return [one[1].trees, one[1].destroyed])])
	await close(game)


func called_off():
	log_line("======== called off, cancelled, stopped: it lies there still ========")
	var game = await open_fresh()
	var cyrus := who("cyrus")
	var controller = combat.controller
	tear(cyrus)
	var nade: Dictionary = all_of("lying_item")[0]
	put(nade, Vector2i(47, -19))
	put(cyrus, Vector2i(47, -20))
	turn_of(cyrus)
	var untouched := func(what: String):
		ok(nade.alive and not cyrus.secondary_used_this_turn and not cyrus.skill_used_this_turn and Campaign.count_of("cyrus", NADE) == 0, what)
	await use_on(nade, true)
	question().put_away()
	await settle(3)
	untouched.call("the question put away: nothing spent, and it lies there")
	ok(controller._skill_selected and controller._selected_skill == "use" and question() == null, "  back to aiming Use")
	controller.cancel_skill_selection()
	await use_on(nade, true)
	await answer("Throw it now")
	controller.cancel_skill_selection()
	await settle(2)
	untouched.call("the aim called off: the same")
	ok(not controller.using_off_the_ground(), "  and it is in nobody's hand")
	# Another move chosen instead.
	await use_on(nade, true)
	await answer("Throw it now")
	controller.set_selected_skill("gun", false)
	controller.begin_target_selection()
	ok(not controller.using_off_the_ground(), "another move chosen meanwhile is that move")
	controller.cancel_skill_selection()
	untouched.call("  and the nade as it was")
	# Out of its reach.
	var out := Vector2i(47, -3)
	await combat.use_skill("use", cyrus, nade.position, true, true, out)
	untouched.call("past its reach: refused, nothing spent")
	# From beside it only.
	put(cyrus, Vector2i(47, -16))
	await combat.use_skill("use", cyrus, nade.position, true, true, Vector2i(47, -24))
	untouched.call("from three tiles off: refused, nothing spent")
	put(cyrus, Vector2i(47, -20))
	# Torn apart as it is thrown (an InstaHack).
	cyrus["cast_cancelled"] = true
	said.clear()
	await combat.use_skill("use", cyrus, nade.position, true, true, Vector2i(47, -24))
	ok(nade.alive and nade.sprite.visible and cyrus.secondary_used_this_turn and heard("still lies there"), "torn apart as it is thrown: the action gone, the Gate Nade still there", "%s" % [said])
	await close(game)


func whoever_can():
	log_line("======== thrown by whoever could throw one out of a bag ========")
	var game = await open_fresh()
	var enfina := who("enfina")
	var prometheus := who("prometheus")
	tear(enfina)
	var nade: Dictionary = all_of("lying_item")[0]
	var item: ItemDefinition = ItemDatabase.item(NADE)
	var can: Array = ["enfina", "cyrus", "alithia", "prometheus"].filter(func(key): return combat.can_use_gate_nade(who(key), item))
	ok(can == ["cyrus", "prometheus"], "a Wildfire Gate Nade is for Cyrus and Prometheus", "%s" % [can])
	var lines: Array = combat.ground_said(nade.position)[0].lines
	ok("Cyrus and Prometheus can throw it" in lines[0], "  pointed at, it says so", "%s" % [lines])
	grove_up()
	put(nade, Vector2i(48, -8))
	put(enfina, Vector2i(49, -8))
	turn_of(enfina)
	await use_on(nade, false)
	ok("Throw it now" in texts()[0] and question()._buttons[0].disabled and "Enfina doesn't know Wildfire" in texts()[0], "Enfina cannot throw it, and is told why", "%s" % [texts()])
	ok(not question()._buttons[1].disabled and "Keep it ready" in texts()[1], "  but may keep it")
	question().press(0)
	await settle(2)
	ok(question() != null and nade.alive, "  pressing it anyway does nothing")
	question().put_away()
	await settle(2)
	combat.controller.cancel_skill_selection()
	var aim := Vector2i(49, -6)
	await combat.use_skill("use", enfina, nade.position, true, false, aim)
	ok(nade.alive and nade.sprite.visible and not enfina.skill_used_this_turn and not enfina.secondary_used_this_turn, "  nor however it is asked: refused, nothing spent, and it lies there")
	put(enfina, Vector2i(52, -8))
	put(prometheus, Vector2i(49, -8))
	turn_of(prometheus)
	await use_on(nade, false)
	ok("Throw it now" in texts()[0] and not question()._buttons[0].disabled, "Prometheus can", "%s" % [texts()])
	await answer("Throw it now")
	var south := all_of("sacred_tree").filter(func(tree): return tree.position.y > -8)
	ok(south.size() == 3 and combat.controller.refusal_at(aim, combat.get_combatant_at(aim)) == "", "  at the southern three", combat.controller.refusal_at(aim, combat.get_combatant_at(aim)))
	await combat.controller.confirm_skill_target(aim)
	await settle(3)
	ok(not nade.alive and south.all(func(tree): return not tree.alive), "  all three destroyed")
	ok(prometheus.skill_used_this_turn and not prometheus.secondary_used_this_turn, "  for his main action, as anything he Uses is")
	# How it looks: its own icon.
	var icon: Texture2D = Combat._icon_on_the_ground(item.icon)
	ok(icon != null and icon.get_width() == 2 * icon.get_height() and icon.get_height() == Combat.GROUND_ICON_PIXELS, "on the ground it is its own icon, half a tile big", "%s" % [icon.get_size()])
	await close(game)


func kept():
	log_line("======== kept ready for later ========")
	var game = await open_fresh()
	var cyrus := who("cyrus")
	var alithia := who("alithia")
	tear(cyrus)
	var nade: Dictionary = all_of("lying_item")[0]
	Campaign.set_inventory("cyrus", ["cure_potion"])
	ok(beside(cyrus, nade), "Cyrus beside it")
	turn_of(cyrus)
	await use_on(nade, true)
	ok(texts().size() == 2 and "Keep it ready for later" in texts()[1], "room on his baldric: throw it, or keep it", "%s" % [texts()])
	said.clear()
	await answer("Keep it ready")
	await settle(3)
	ok(not nade.alive and combat.items_of(cyrus).has(NADE) and Campaign.contents_of("cyrus", "belt").has(NADE), "kept: on his baldric, ready", "%s" % [combat.items_of(cyrus)])
	ok(cyrus.secondary_used_this_turn and not cyrus.skill_used_this_turn and heard("keeps it ready"), "  for his secondary action")
	ok(not combat.controller._skill_selected, "  and aiming is over")
	# Thrown later, out of his bag: his secondary action by his Quick Hands, as any Gate Nade.
	turn_of(cyrus)
	put(cyrus, Vector2i(47, -20))
	await combat.use_skill(NADE, cyrus, Vector2i(47, -24), true, true)
	ok(not combat.items_of(cyrus).has(NADE) and cyrus.secondary_used_this_turn and not cyrus.skill_used_this_turn, "another turn: thrown out of his bag, for his secondary action")
	var told: Array = counted.filter(func(one): return one[0] == "gate_nade")
	ok(told.size() == 1 and not told[0][1].from_the_ground, "  counted as one out of the bag")
	await close(game)
	# Somebody who could not throw one: hers to carry.
	game = await open_fresh()
	alithia = who("alithia")
	tear(alithia)
	nade = all_of("lying_item")[0]
	Campaign.set_inventory("alithia", [])
	beside(alithia, nade)
	turn_of(alithia)
	ok(not combat.can_use_gate_nade(alithia, ItemDatabase.item(NADE)), "Alithia could not have thrown one of her own")
	# As it goes over a network: one move, its destination nowhere.
	combat.aim_choice = Combat.KEEP_IT
	await combat.use_skill("use", alithia, nade.position, true, false)
	ok(combat.items_of(alithia).has(NADE) and alithia.skill_used_this_turn, "she keeps it, for her main action")
	ok(not combat.can_use_gate_nade(alithia, ItemDatabase.item(NADE)) and combat.wasted_on(alithia, ItemDatabase.item(NADE)) != "", "  and still cannot throw it, having picked it up", combat.wasted_on(alithia, ItemDatabase.item(NADE)))
	await close(game)


func swapped():
	log_line("======== no room: something else put down for it ========")
	var game = await open_fresh()
	var cyrus := who("cyrus")
	var enfina := who("enfina")
	tear(cyrus)
	var nade: Dictionary = all_of("lying_item")[0]
	var slots: int = Campaign.combat_slots_of("cyrus")
	var full := ["medicine"]
	while full.size() < slots:
		full.append("cure_potion")
	Campaign.set_inventory("cyrus", full)
	beside(cyrus, nade)
	var lay: Vector2i = nade.position
	turn_of(cyrus)
	await use_on(nade, true)
	ok(texts().any(func(text): return "put down the Medicine" in text), "his baldric full: which to put down for it", "%s" % [texts()])
	said.clear()
	await answer("put down the Medicine")
	await settle(3)
	ok(combat.items_of(cyrus).has(NADE) and not combat.items_of(cyrus).has("medicine"), "the Gate Nade ready, his Medicine off the baldric", "%s" % [combat.items_of(cyrus)])
	ok(combat.items_of(cyrus).filter(func(key): return key == "cure_potion").size() == slots - 1, "  and the rest as it was")
	var down := all_of("lying_item")
	ok(down.size() == 1 and down[0].object.lying_item == "medicine" and down[0].position == lay and heard("puts down the"), "  the Medicine lies where the Gate Nade did",
		"%s" % [down.map(func(thing): return [thing.name, thing.position])])
	ok(cyrus.secondary_used_this_turn and not cyrus.skill_used_this_turn, "  one action for all of it")
	# Anybody can pick that up.
	Campaign.set_inventory("enfina", [])
	beside(enfina, down[0])
	turn_of(enfina)
	await use_on(down[0], false)
	ok("Use it now" in texts()[0], "somebody else can have it: to use, or to keep", "%s" % [texts()])
	await answer("Keep it ready")
	await settle(2)
	ok(combat.items_of(enfina).has("medicine") and all_of("lying_item").is_empty(), "  kept by Enfina")
	await close(game)


func a_stack_put_down():
	log_line("======== a stack of bombs put down for it ========")
	var game = await open_fresh()
	var cyrus := who("cyrus")
	# No baldric of the game's stacks bombs yet: his does, for this.
	var belt := EquipmentDefinition.named(Campaign.container_in("cyrus", "belt"))
	var was: int = belt.bombs_per_slot
	belt.bombs_per_slot = 2
	Campaign.set_inventory("cyrus", [])
	var slots: int = Campaign.combat_slots_of("cyrus")
	for i in 2:
		Campaign.stow_item("cyrus", "small_bomb", "belt")
	for i in slots - 1:
		Campaign.stow_item("cyrus", "cure_potion", "belt")
	tear(cyrus)
	var nade: Dictionary = all_of("lying_item")[0]
	beside(cyrus, nade)
	turn_of(cyrus)
	var choices: Array = combat.lying_choices(cyrus, nade)
	ok(Campaign.count_in("cyrus", 0) == 2 and choices.any(func(choice): return choice.id == 0 and "all 2" in choice.text), "two bombs in one slot are put down together, and it says so", "%s" % [choices])
	combat.aim_choice = 0
	await combat.use_skill("use", cyrus, nade.position, true, true)
	var down := all_of("lying_item")
	ok(down.size() == 2 and down.all(func(thing): return thing.object.lying_item == "small_bomb") and combat.items_of(cyrus).has(NADE), "  both on the ground, a tile each", "%s" % [down.map(func(thing): return thing.position)])
	belt.bombs_per_slot = was
	await close(game)


## The fight as it stands before a nade is used off the ground: the same every time.
func set_for_both() -> Dictionary:
	combat.rng.seed = 11
	var cyrus := who("cyrus")
	grove_up()
	tear(cyrus)
	var nade: Dictionary = all_of("lying_item")[0]
	Campaign.set_inventory("cyrus", ["medicine", "cure_potion", "cure_potion", "cure_potion"])
	put(nade, Vector2i(47, -19))
	put(cyrus, Vector2i(47, -20))
	turn_of(cyrus)
	return nade


func on_the_other_machine():
	log_line("======== what one machine sends, played on another ========")
	for how in ["Throw it now", "put down the Medicine"]:
		var game = await open_fresh()
		var nade := set_for_both()
		await use_on(nade, true)
		await answer(how)
		if how == "Throw it now":
			ok(Net._history.is_empty() or Net._history.back()[2] != "skill", "%s: nothing sent while it is only being aimed" % how)
			await combat.controller.confirm_skill_target(Vector2i(47, -24))
		await settle(3)
		var sent: Array = Net._history.back().duplicate(true) if not Net._history.is_empty() else []
		ok(sent.size() == 4 and sent[2] == "skill" and sent[3][0] == "use" and Net.is_plain(sent[3]), "%s: one move, Use at where it lay" % how, "%s" % [sent])
		var here: String = combat.fight_state()
		var bag: Array = Campaign.inventory_of("cyrus").duplicate()
		await close(game)
		if sent.size() != 4:
			continue
		game = await open_fresh()
		set_for_both()
		await Net._make(combat, sent[2], sent[3])
		await settle(3)
		ok(combat.fight_state() == here and Campaign.inventory_of("cyrus") == bag, "  played from that, the same fight and the same bags", "%d characters" % here.length())
		await close(game)


func by_his_belly():
	log_line("======== torn by a Rotten Fruit, and while somebody walks ========")
	var game = await open_fresh()
	var boss := who("glutton")
	var cyrus := who("cyrus")
	combat._feed_belly(boss, 40, {"kind": "meal"})
	boss.parts_hp[boss.belly.index] = 10
	var tree: Dictionary = all_of("sacred_tree")[0]
	tree.hp = 0
	combat.combatant_die(tree)
	var fruit: Dictionary = all_of("rotten_fruit")[0]
	combat._eats_what_is_thrown(boss, fruit, cyrus, true)
	ok(not combat.belly_open(boss) and all_of("lying_item").size() == 1, "torn by a Rotten Fruit: it falls out as it does for any blow")
	await close(game)


func after_the_fight():
	log_line("======== after the fight ========")
	var game = await open_fresh()
	var boss := who("glutton")
	var cyrus := who("cyrus")
	tear(cyrus)
	var nade: Dictionary = all_of("lying_item")[0]
	# Left lying, with something of Cyrus's put down beside it.
	var had: int = Campaign.count_of("cyrus", "medicine")
	Campaign.take_item("cyrus", "medicine")
	var down: Dictionary = combat.lay_item("medicine", Vector2i(47, -19))
	down["put_down_by"] = "cyrus"
	ok(Campaign.count_of("cyrus", "medicine") == had - 1 and all_of("lying_item").size() == 2, "a Gate Nade left there, and Cyrus's Medicine put down")
	boss["lunged"] = true
	boss.hp = 0
	combat.combatant_die(boss)
	await settle(6)
	ok(Campaign.count_of("cyrus", "medicine") == had, "the fight won: his Medicine back in his bag")
	ok(nade.alive and combat.loot_left_on_the_fallen().has("Wildfire Gate Nade"), "  the Gate Nade there for the search", "%s" % [combat.loot_left_on_the_fallen()])
	var taken: Array = combat.loot_the_fallen()
	ok(taken.has("Wildfire Gate Nade") and Campaign.living_party().any(func(key): return Campaign.count_of(key, NADE) == 1), "  and taken by it", "%s" % [taken])
	ok(not var_to_str(Campaign.snapshot("", Vector2.ZERO)).contains("lying_item"), "nothing of the ground in a save")
	await close(game)


func written_down():
	log_line("======== written down ========")
	var game = await open_fresh()
	var boss := who("glutton")
	var cyrus := who("cyrus")
	grove_up()
	combat._metric("action", {"who": boss, "skill": SkillDatabase.skills["feast"], "secondary": false, "landing": false, "aim": boss.position, "from": boss.position})
	tear(cyrus)
	var nade: Dictionary = all_of("lying_item")[0]
	put(nade, Vector2i(47, -19))
	put(cyrus, Vector2i(47, -20))
	turn_of(cyrus)
	await combat.use_skill("use", cyrus, nade.position, true, true, Vector2i(47, -23))
	boss["lunged"] = true
	boss.hp = 0
	combat.combatant_die(boss)
	await settle(8)
	var summary := FileAccess.get_file_as_string(LabMetrics.summary_path())
	for words in ["Came during the fight: 6. Destroyed: 3. Still standing: 5", "Gate Nades: 1 out of a belly; 0 kept for later; 1 thrown, 1 of them off the ground, catching 3 trees and destroying 3",
			"Gate Nades thrown by: Cyrus (secondary action 1)", "falls out of Erysichthon's belly at", "Cyrus uses a Wildfire Gate Nade off the ground (secondary action)",
			"Cyrus's Wildfire Gate Nade goes off (secondary action, off the ground): 3 trees caught, 3 destroyed", "(came up during the fight) destroyed, by Cyrus; 0 rounds, ",
			"s after the last Feast, 0 rounds, ", "s after its belly was last torn open"]:
		ok(summary.contains(words), "  %s" % words)
	if _fail > 0:
		log_line(summary)
	var events := FileAccess.get_file_as_string(LabMetrics.events_path())
	ok(events.contains("item fell") and events.contains("picked up") and events.contains("gate nade") and events.contains("tree destroyed"), "  and each in the events")
	await close(game)


func elsewhere_as_before():
	log_line("======== anywhere else, as it was ========")
	var lab: EncounterDefinition = load("res://data/encounters/lab/lab_c_erysichthon.tres")
	ok(not lab.belly_prize_lies_there and Array(lab.belly_prize) == ["potent_cure_potion"], "the laboratory's stage still puts its Potent Cure Potion in the bag of whoever tore it")
	var stage: EncounterDefinition = load(STAGE)
	ok(stage.belly_prize_lies_there and Array(stage.belly_prize) == [NADE], "Arena Mode's drops the Gate Nade")
	log_line("")
