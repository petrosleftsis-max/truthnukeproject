extends "res://StealthHarness.gd"
## Exercise a walk through the controller, then actual Gate Devour and
## simultaneous responses. No permanent spell, unlock or equipment changes.

var battle: Combat

func suite() -> String:
	return "groveready"

func turn(body: Dictionary):
	battle.current_combatant = battle.combatants.find(body)
	body.skill_used_this_turn = false
	body.reaction_used = false
	body.reactions_spent = 0
	battle.controller.set_controlled_combatant(body)
	battle.controller.action_locked = false

func nearby(boss: Dictionary, who: Dictionary) -> Vector2i:
	var rect := battle.rect_of(boss)
	for tile in Combat.Grove.diamond(rect.position, 10):
		var gap := battle.rect_gap(rect, Rect2i(tile, Vector2i.ONE))
		if gap != 3 or not battle.room_for(who, tile) or not battle.sees_tile(boss, tile):
			continue
		var old: Vector2i = who.position
		who.position = tile
		battle.controller.reposition_combatant(old, tile)
		who.sprite.position = battle.sprite_point(who)
		return battle.nearest_tile_of(boss, tile)
	return NOWHERE

func run_sections():
	Campaign.reset()
	Campaign.begin_arena_stage(load("res://data/encounters/boss_erysichthon.tres"))
	var trial = load("res://combat/EnfinaTrial.gd")
	Campaign.choose_techniques(trial.DEFAULTS, true)
	Campaign.set_wind_trial(true)
	var game = load("res://scenes/game.tscn").instantiate()
	get_tree().root.add_child(game)
	await settle(8)
	battle = game.get_node("VisualCombat")
	if battle.deployment_active:
		battle.finish_deployment()
		await settle(1)
	battle.reaction_prompt = null
	var p := Combat.Grove.member(battle,"prometheus")
	var e := Combat.Grove.member(battle,"enfina")
	var boss: Dictionary = battle.combatants.filter(func(body): return body.get("combatant_key") == "glutton")[0]
	var c := Combat.Grove.member(battle,"cyrus")
	var controller = battle.controller
	p.spell_slots[1] = 3
	turn(p)
	var origin: Vector2i = p.position
	var step := NOWHERE
	for tile in controller.get_reachable_tiles(origin, p.movement_class, controller.movement):
		if battle.get_position_distance(origin,tile) == 1 and battle.wind_legal(p,tile) and battle.get_combatant_at(tile).is_empty():
			step = tile
			break
	ok(step != NOWHERE, "legal adjacent destination")
	if step != NOWHERE:
		var paid: bool = await battle.prepare_wind(p, step, origin, 0)
		ok(paid and battle.prepared(p), "hold before walking")
		if paid:
			controller.find_path(step)
			controller.move_player()
			await settle(1)
			await until(func(): return controller.is_idle(), 5.0)
			ok(p.position == step and not battle.prepared(p) and p.spell_slots[1] == 2, "one voluntary step cancels without refund")
			ok(controller.undo_move() and p.position == origin and battle.prepared(p) and p.readied.aim == step and p.readied.area == [origin] and p.spell_slots[1] == 2, "undo restores both tiles with original payment")
			ok(battle.cancel_wind(p) and not controller.undo_move(), "manual cancellation stays cancelled")

	var tile := nearby(boss,p)
	turn(p)
	ok(tile != NOWHERE and battle.wind_witness(p,[tile]), "boss is seen")
	if tile == NOWHERE:
		game.queue_free()
		return
	var wind: SkillDefinition = SkillDatabase.skills.wind_shot
	battle.drain_stat(boss,p,5,10,0.25)
	boss.reaction_used = false
	boss.reactions_spent = 0
	var balance: int = p.spell_slots[1]
	ok(await battle.prepare_wind(p,tile,p.position,0) and p.spell_slots[1] == balance-1, "Gate Devour cannot interrupt preparation")
	if battle.prepared(p):
		p.readied.area = [tile]
		var silence := ConditionDefinition.new()
		silence.prevents_spells = true
		var lock := {"stat":"condition","condition":silence,"duration":2}
		p.status_effects.append(lock)
		await battle.check_prepared()
		ok(battle.prepared(p) and not p.reaction_used, "silence delays release")
		p.status_effects.erase(lock)
		await battle.check_prepared()
		ok(not battle.devoured_by(p,wind).is_empty() and not battle.prepared(p), "Gate Devour holds the spell")
		await battle.check_prepared()
		ok(p.spell_slots[1] == balance and p.skill_used_this_turn and p.reaction_used, "one refund, action and reaction spent")

	var most := battle.get_effective_stat(c,"max_hp")
	await battle._land_reaction(boss,SkillDatabase.skills.claw,c,true)
	ok(battle.get_effective_stat(c,"max_hp") == most-10, "reactive Claw drains maximum HP once")
	await battle._land_reaction(e,SkillDatabase.skills.greatsword_attack,boss,true)
	ok(boss.get("studied",false), "Measured Eye on a reactive hit")
	var refresh := PassiveDefinition.new()
	refresh.felling_refreshes = true
	refresh.felling_movement = 3
	e.passives = [refresh]
	var movement: int = controller.movement
	battle._after_felling(e,boss)
	ok(not e.get("action_back",false) and controller.movement == movement, "Rampage restricted to own turn")
	await simultaneous(boss,e,c)
	game.queue_free()
	await settle()

func simultaneous(boss: Dictionary, e: Dictionary, c: Dictionary):
	# Only these two isolated fixture bodies know the extra move. Both see
	# the boss, both target the tile next to them, away from the trigger.
	boss.reaction_used = true
	var order := []
	battle.metric.connect(func(event: String,data: Dictionary):
		if event == "prepared_fired":
			order.append(data.who.id))
	for holder in [e,c]:
		var trigger := nearby(boss,holder)
		holder.skill_list = holder.skill_list.duplicate()
		holder.skill_list.append("wind_shot")
		holder.initiative = 20 if is_same(holder,c) else 10
		holder.reaction_used = false
		holder.reactions_spent = 0
		var aim := NOWHERE
		for at in Combat.Grove.diamond(holder.position,3):
			if battle.wind_legal(holder,at) and battle.rect_gap(battle.rect_of(boss),Rect2i(at,Vector2i.ONE)) >= 3:
				aim = at
				break
		ok(trigger != NOWHERE and aim != NOWHERE and battle.wind_witness(holder,[trigger]),"independent fixed aim and visible trigger",holder.name)
		holder.readied = {"skill":"wind_shot","trigger":Combat.PREPARED_AREA,"aim":aim,"centre":trigger,"area":[trigger],"gate":1,"paid":[],"spare":0}
	var before: int = boss.hp
	await battle.check_prepared()
	await battle.check_prepared()
	ok(order == [c.id,e.id] and c.reaction_used and e.reaction_used, "both fire once in initiative order",str(order))
	ok(boss.hp == before, "no retargeting the trigger occupant")
