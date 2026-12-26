extends Node
## Holding Shift: every tile an enemy the player can see could reach and hit
## next turn, and every tile a player would set off a reaction by leaving.
## Checked against the arithmetic it claims to do rather than against itself -
## what an enemy can strike without moving must all be there, and nothing out of
## reach of a walk and a strike may be.

var LOG_PATH := HarnessLog.path_for("danger")

var _log: FileAccess = null
var _fail = 0


func log_line(t: String):
	if _log:
		_log.store_line(t)
		_log.flush()


func ok(condition: bool, label: String, detail: String = ""):
	if condition:
		log_line("  PASS  %s %s" % [label, detail])
	else:
		_fail += 1
		log_line("  FAIL  %s %s" % [label, detail])


func _ready():
	_log = FileAccess.open(LOG_PATH, FileAccess.WRITE)
	get_tree().create_timer(150.0).timeout.connect(func(): log_line("DID NOT FINISH"); get_tree().quit(2))
	await get_tree().process_frame
	await run_test()


func shift(down: bool):
	var key := InputEventKey.new()
	key.keycode = KEY_SHIFT
	key.physical_keycode = KEY_SHIFT
	key.pressed = down
	Input.parse_input_event(key)
	await get_tree().process_frame
	await get_tree().process_frame


func enemies(combat: Combat) -> Array:
	var found := []
	for comb in combat.combatants:
		if comb.side == 1 and comb.alive:
			found.append(comb)
	return found


func run_test():
	Campaign.reset()
	Campaign.current_encounter = load("res://data/encounters/encounter_02_sappers.tres")
	var game = load("res://scenes/game.tscn").instantiate()
	get_tree().root.add_child(game)
	for i in 4:
		await get_tree().process_frame
	var combat: Combat = game.get_node("VisualCombat")
	var controller = game.get_node("Controller")
	var ui = game.get_node("CanvasLayer/UI")

	log_line("======== while the party is being placed ========")
	await shift(true)
	ok(controller.is_showing_danger(), "Shift shows it before the fight starts, when placing is decided")
	await shift(false)
	ok(not controller.is_showing_danger(), "and letting go puts it away")
	combat.finish_deployment()
	await get_tree().process_frame
	log_line("")

	log_line("======== the quick sight lines agree with the real ones ========")
	var foes = enemies(combat)
	ok(not foes.is_empty(), "there is somebody to be afraid of", "%d" % foes.size())
	var region: Rect2i = controller._astargrid.region
	var sight = Combat._SightGrid.new(controller, combat.combatants)
	var asked = 0
	var disagree := []
	for foe in foes:
		for y in range(region.position.y, region.end.y):
			for x in range(region.position.x, region.end.x):
				var tile = Vector2i(x, y)
				asked += 1
				if sight.clear(foe.position, tile, foe.movement_class) != combat.has_line_of_sight(foe.position, tile, foe.movement_class):
					disagree.append([foe.position, tile])
	ok(disagree.is_empty(), "every line from every enemy to every tile judged the same", "%d asked, %s" % [asked, disagree.slice(0, 3)])
	# And to ground past the board's edge, where a caster once weighed a blast: judged as the real walk judges it, and nothing read
	# past the grid's end (found 2026-12-18 by the dangerplay probe).
	var past := []
	for x in range(region.position.x - 3, region.end.x + 3):
		past.append(Vector2i(x, region.position.y - 2))
		past.append(Vector2i(x, region.end.y + 1))
	for y in range(region.position.y - 3, region.end.y + 3):
		past.append(Vector2i(region.position.x - 2, y))
		past.append(Vector2i(region.end.x + 1, y))
	var off := []
	for foe in foes:
		for tile in past:
			if sight.clear(foe.position, tile, foe.movement_class) != combat.has_line_of_sight(foe.position, tile, foe.movement_class):
				off.append([foe.position, tile])
	ok(off.is_empty(), "  and to ground past the board's edge", "%d asked, %s" % [foes.size() * past.size(), off.slice(0, 3)])
	# A caster weighs a blast at the tiles round whoever is worth hitting: only those on the board, where the player can aim too.
	var wildfire: SkillDefinition = SkillDatabase.skills.get("wildfire")
	var mark: Dictionary = {}
	for comb in combat.combatants:
		if comb.get("alive", false) and comb.get("side", 1) == Combat.Group.PLAYERS and not comb.has("object"):
			mark = comb
			break
	if wildfire != null and not mark.is_empty() and not foes.is_empty():
		var was: Vector2i = mark.position
		mark.position = region.position
		var aims: Dictionary = combat._ai_aim_scores(foes[0], wildfire, {mark.id: 1.0})
		mark.position = was
		var outside: Array = aims.keys().filter(func(tile): return not controller.is_in_bounds(tile))
		ok(not aims.is_empty() and outside.is_empty(), "a blast round somebody in the board's corner is weighed only on the board",
			"%d aims, %d past the edge %s" % [aims.size(), outside.size(), outside.slice(0, 3)])
	else:
		ok(false, "a blast round somebody in the board's corner is weighed only on the board", "no Wildfire, nobody of the party or no enemy")
	log_line("")

	log_line("======== where they could strike ========")
	var started = Time.get_ticks_usec()
	var map: Dictionary = combat.threat_map()
	var took = (Time.get_ticks_usec() - started) / 1000.0
	var threat: Dictionary = map.threat
	log_line("  NOTE  worked out in %.0f ms" % took)
	ok(took < 1500.0, "quickly enough to hold a key for", "%.0f ms" % took)
	ok(not threat.is_empty(), "some of the map is in danger", "%d tiles" % threat.size())
	var open_floor = 0
	var open_marked = 0
	for y in range(region.position.y, region.end.y):
		for x in range(region.position.x, region.end.x):
			if not controller.is_tile_blocking(Vector2i(x, y), 0):
				open_floor += 1
				if threat.has(Vector2i(x, y)):
					open_marked += 1
	log_line("  NOTE  %d of %d open tiles marked" % [open_marked, open_floor])
	# A walk takes diagonal steps as well as straight ones, so a walk of M
	# tiles can end 2M steps away counted the way a skill's reach is.
	for foe in foes:
		log_line("  NOTE  %s: walks %d, strikes %d" % [foe.name, combat.movement_budget_of(foe), combat.threat_reach(foe)])
	var missing := []
	var too_far := []
	var walled_off := []
	for foe in foes:
		for skill in combat.threat_skills(foe):
			var far = maxi(combat.effective_max_range(foe, skill), 0)
			var near = skill.min_range if skill.respects_blocking else 0
			# Everything they could hit without taking a step.
			for x in range(foe.position.x - far, foe.position.x + far + 1):
				for y in range(foe.position.y - far, foe.position.y + far + 1):
					var tile = Vector2i(x, y)
					if not controller.is_in_bounds(tile):
						continue
					var gap = combat.get_position_distance(foe.position, tile)
					if gap > far or gap < near:
						continue
					if skill.respects_blocking:
						if controller.terrain_blocks_sight(tile, foe.movement_class):
							continue
						if not combat.has_line_of_sight(foe.position, tile, foe.movement_class):
							if not threat.has(tile):
								walled_off.append(tile)
							continue
					if not threat.has(tile):
						missing.append(tile)
	for tile in threat:
		var somebody_could = false
		for foe in foes:
			var reach = combat.threat_reach(foe)
			if reach >= 0 and combat.get_position_distance(foe.position, tile) <= 2 * combat.movement_budget_of(foe) + reach:
				somebody_could = true
		if not somebody_could:
			too_far.append(tile)
	ok(missing.is_empty(), "every tile an enemy could hit from where they stand is marked", "%s" % [missing.slice(0, 5)])
	ok(too_far.is_empty(), "and nothing beyond a walk and a strike is", "%s" % [too_far.slice(0, 5)])
	ok(not walled_off.is_empty(), "while tiles in range but behind a wall from everywhere they could stand are left clear",
		"%d such tiles" % walled_off.size())
	ok(open_marked < open_floor, "so the map is not simply all red", "%d of %d" % [open_marked, open_floor])
	log_line("")

	log_line("======== the walls, tile by tile ========")
	# One enemy on their own, worked out the slow way: every tile they could
	# stand on, the game's own line of sight, and the blasts spread by hand.
	var archer = {}
	for foe in foes:
		if archer.is_empty():
			for skill in combat.threat_skills(foe):
				if skill.respects_blocking and combat.effective_max_range(foe, skill) >= 6:
					archer = foe
	ok(not archer.is_empty(), "somebody shoots from range", archer.get("name", "nobody"))
	if not archer.is_empty():
		var others := []
		for foe in foes:
			if foe != archer:
				others.append(foe)
				foe.hidden = true
		var theirs: Dictionary = combat.threat_map().threat
		var standing: Array = controller.get_reachable_tiles(archer.position, archer.movement_class, combat.movement_budget_of(archer)).keys()
		if not standing.has(archer.position):
			standing.append(archer.position)
		var bound = 2 * combat.movement_budget_of(archer) + combat.threat_reach(archer)
		var every := []
		for y in range(region.position.y, region.end.y):
			for x in range(region.position.x, region.end.x):
				var spot = Vector2i(x, y)
				if combat.get_position_distance(archer.position, spot) <= bound:
					every.append(spot)
		var truth := {}
		var by_reach := {}
		for skill in combat.threat_skills(archer):
			var far = maxi(combat.effective_max_range(archer, skill), 0)
			var near = skill.min_range if skill.respects_blocking else 0
			var key = "%d/%d/%s" % [far, near, skill.respects_blocking]
			if not by_reach.has(key):
				var aims := {}
				for tile in every:
					for from in standing:
						var gap = combat.get_position_distance(from, tile)
						if gap > far or gap < near:
							continue
						# A barrel or crate is aimed at as it stands, so a blast can land on it (Combat "Things that break").
						if not skill.respects_blocking or ((not controller.terrain_blocks_sight(tile, archer.movement_class) or combat.is_breakable_tile(tile))
								and _clear_without(combat, controller, archer, from, tile)):
							aims[tile] = true
							break
				by_reach[key] = aims
			var landing: Dictionary = by_reach[key]
			if skill.aoe_radius > 0:
				var spread := {}
				var from_where: Array = landing.keys() if skill.aoe_shape == SkillDefinition.AoEShape.DIAMOND else standing
				for tile in every:
					for centre in from_where:
						if combat.get_position_distance(centre, tile) <= skill.aoe_radius:
							spread[tile] = true
							break
				if skill.aoe_shape == SkillDefinition.AoEShape.DIAMOND:
					landing = spread
				else:
					landing = landing.merged(spread)
			truth.merge(landing)
		var wrong := []
		for tile in every:
			if truth.has(tile) != theirs.has(tile):
				wrong.append(tile)
		for foe in others:
			foe.hidden = false
		ok(wrong.is_empty(), "%s's danger matches the slow way on every tile in reach" % archer.name,
			"%d checked, %d marked, wrong: %s" % [every.size(), truth.size(), wrong.slice(0, 5)])
	log_line("")

	log_line("======== nobody hidden gives themselves away ========")
	for foe in foes:
		combat.set_hidden(foe, true)
	ok(combat.threat_map().threat.is_empty(), "with every enemy hidden, nothing is shown",
		"%d tiles" % combat.threat_map().threat.size())
	combat.set_hidden(foes[0], false)
	var one_seen = combat.threat_map().threat
	var only_theirs = true
	var reach0 = combat.threat_reach(foes[0])
	for tile in one_seen:
		if combat.get_position_distance(foes[0].position, tile) > 2 * combat.movement_budget_of(foes[0]) + reach0:
			only_theirs = false
	ok(not one_seen.is_empty() and only_theirs, "one back in sight shows only what they could reach",
		"%d tiles" % one_seen.size())
	for foe in foes:
		combat.set_hidden(foe, false)
	log_line("")

	log_line("======== what they are suffering ========")
	# One enemy in sight, so whatever is shown is theirs alone: the one with the
	# longest reach, which is the one a Blind takes the most from.
	var sufferer: Dictionary = foes[0]
	for foe in foes:
		if combat.threat_reach(foe) > combat.threat_reach(sufferer):
			sufferer = foe
		combat.set_hidden(foe, true)
	combat.set_hidden(sufferer, false)
	var reach_seeing = combat.threat_reach(sufferer)
	var seeing: Dictionary = combat.threat_map().threat
	log_line("  NOTE  %s strikes %d tiles and threatens %d seeing" % [sufferer.name, reach_seeing, seeing.size()])
	sufferer.status_effects.append({"stat": "condition", "condition": load("res://data/conditions/blind.tres"),
		"duration": 1, "source_name": "Test"})
	var blinded: Dictionary = combat.threat_map().threat
	var reach_blind = combat.threat_reach(sufferer)
	ok(reach_blind < reach_seeing, "Blind shortens how far they could strike", "%d from %d" % [reach_blind, reach_seeing])
	var past_blind := []
	for tile in blinded:
		if combat.get_position_distance(sufferer.position, tile) > 2 * combat.movement_budget_of(sufferer) + reach_blind:
			past_blind.append(tile)
	ok(blinded.size() < seeing.size() and past_blind.is_empty(), "so the danger drawn round them shrinks to a walk and a blind swing",
		"%d tiles, %d past it" % [blinded.size(), past_blind.size()])
	combat.start_of_turn_effects(sufferer)
	ok(combat.threat_map().threat.size() == blinded.size(), "still blind through the turn it lasts - nothing wears off as a turn opens")
	combat.end_of_turn_effects(sufferer)
	ok(combat.conditions_of(sufferer).is_empty(), "and off them the moment that turn ends")
	ok(combat.threat_map().threat.size() == seeing.size(), "so the danger is back as it was before their next turn comes",
		"%d tiles" % combat.threat_map().threat.size())

	sufferer.status_effects.append({"stat": "condition", "condition": load("res://data/conditions/stunned.tres"),
		"duration": 1, "source_name": "Test"})
	ok(combat.threat_map().threat.is_empty(), "a stunned enemy threatens nothing on the turn they will lose",
		"%d tiles" % combat.threat_map().threat.size())
	combat.start_of_turn_effects(sufferer)
	combat.end_of_turn_effects(sufferer)
	ok(combat.threat_map().threat.size() == seeing.size(), "and everything again once that turn is spent")

	# Set to go as their turn starts, and run down to nothing: on them now, and
	# gone before they act.
	sufferer.status_effects.append({"stat": "condition", "condition": load("res://data/conditions/blind.tres"),
		"duration": 0, "ends_at_start": true, "source_name": "Test"})
	ok(combat.threat_map().threat.size() == seeing.size(), "a Blind that lifts as their turn starts does not keep them close",
		"%d tiles" % combat.threat_map().threat.size())
	ok(combat.conditions_of(sufferer).size() == 1 and combat.threat_reach(sufferer) < reach_seeing,
		"though it is on them until then")
	sufferer.status_effects.pop_back()
	sufferer.status_effects.append({"stat": "condition", "condition": load("res://data/conditions/stunned.tres"),
		"duration": 0, "ends_at_start": true, "source_name": "Test"})
	ok(combat.threat_map().threat.size() == seeing.size(), "nor does a Stun that lifts as it starts cost them the turn")
	sufferer.status_effects.pop_back()

	# Fear, on whoever reaches least: a swing, not a spell that carries twenty
	# tiles whichever way they step.
	combat.set_hidden(sufferer, true)
	var frightened: Dictionary = {}
	for foe in foes:
		var reach = combat.threat_reach(foe)
		if reach >= 1 and (frightened.is_empty() or reach < combat.threat_reach(frightened)):
			frightened = foe
	combat.set_hidden(frightened, false)
	var bold: Dictionary = combat.threat_map().threat
	frightened.status_effects.append({"stat": "condition", "condition": load("res://data/conditions/fear.tres"),
		"duration": 1, "source_name": "Test", "source_id": combat.find_nearest_enemy_of(frightened).id})
	var afraid: Dictionary = combat.threat_map().threat
	var allowed := [frightened.position]
	for tile in controller.get_reachable_tiles(frightened.position, frightened.movement_class, combat.movement_budget_of(frightened)):
		if combat.fear_allows(frightened, tile):
			allowed.append(tile)
	var reach_afraid = combat.threat_reach(frightened)
	var from_nowhere := []
	var not_before := []
	for tile in afraid:
		if not bold.has(tile):
			not_before.append(tile)
		var closest = 1 << 30
		for from in allowed:
			closest = mini(closest, combat.get_position_distance(from, tile))
		if closest > reach_afraid:
			from_nowhere.append(tile)
	log_line("  NOTE  %s frightened: reach %d, may stop on %d tiles" % [frightened.name, reach_afraid, allowed.size()])
	ok(afraid.size() < bold.size() and not_before.is_empty(), "a frightened enemy threatens less - only what it could hit without closing in",
		"%d tiles from %d" % [afraid.size(), bold.size()])
	ok(from_nowhere.is_empty(), "every tile marked is in reach of somewhere Fear lets them stop", "%s" % [from_nowhere.slice(0, 5)])
	frightened.status_effects.pop_back()

	# A Run: doubling where they could walk while it holds into their turn, and
	# nothing once it goes as that turn starts.
	frightened.status_effects.append({"stat": "movement", "op": "multiply", "amount": 2.0,
		"duration": 1, "source_name": "Test"})
	var hasted: int = combat.threat_map().threat.size()
	ok(hasted > bold.size(), "a Run still on them for their turn widens it", "%d tiles from %d" % [hasted, bold.size()])
	frightened.status_effects[-1].duration = 0
	frightened.status_effects[-1]["ends_at_start"] = true
	var effects_before: int = frightened.status_effects.size()
	var walks_before: int = combat.movement_budget_of(frightened)
	var left_out: int = combat.threat_map().threat.size()
	ok(left_out == bold.size(), "one that goes as their turn starts does not", "%d tiles" % left_out)
	ok(frightened.status_effects.size() == effects_before and combat.movement_budget_of(frightened) == walks_before,
		"and it is still on them afterwards - left out of the reckoning, not taken off",
		"%d effects, walks %d" % [frightened.status_effects.size(), combat.movement_budget_of(frightened)])
	frightened.status_effects.pop_back()
	for foe in foes:
		combat.set_hidden(foe, false)
	log_line("")

	log_line("======== reactions ========")
	for foe in foes:
		foe.reaction_used = true
	ok(combat.threat_map().reaction.is_empty(), "with every reaction spent, no tile warns of one")
	var guard = foes[0]
	guard.reaction_used = false
	if not guard.skill_list.has("rapier"):
		guard.skill_list.append("rapier")
	guard.stats["physical"] = maxi(guard.stats.get("physical", 0), 5)
	var rapier: SkillDefinition = SkillDatabase.skills["rapier"]
	var reaction: Dictionary = combat.threat_map().reaction
	ok(not reaction.is_empty(), "one ready to react marks the tiles round them", "%d" % reaction.size())
	# Reactions happen now, on the players' turn - so a Poisoned that lifts as
	# the guard's own turn starts still stops them.
	guard.status_effects.append({"stat": "condition", "condition": load("res://data/conditions/poisoned.tres"),
		"duration": 0, "ends_at_start": true, "source_name": "Test"})
	ok(combat.threat_map().reaction.is_empty(), "Poisoned until their turn starts still keeps them from reacting now")
	guard.status_effects.pop_back()
	var beside = guard.position + Vector2i.RIGHT
	if not controller.is_in_bounds(beside):
		beside = guard.position + Vector2i.LEFT
	ok(reaction.has(beside), "including the tile beside them", "%s" % beside)
	var outside := []
	for tile in reaction:
		var gap = combat.get_position_distance(guard.position, tile)
		if gap > combat.effective_max_range(guard, rapier) or gap < rapier.min_range:
			outside.append(tile)
	ok(outside.is_empty(), "and nothing past the reach of what they would react with", "%s" % [outside])
	guard.reaction_used = true
	ok(combat.threat_map().reaction.is_empty(), "once they have reacted this round, the warning goes")
	guard.reaction_used = false
	log_line("")

	log_line("======== what is in their pockets ========")
	# The designer, 2026-12-18: "Keep consumables excluded from the danger view." A bomb in an enemy's pocket is the AI's to
	# throw (Combat.items_of), and still no part of what the view shows.
	var thrower: Dictionary = foes[0]
	var pocket_was: Array = thrower.get("pocket", []).duplicate()
	var before: Dictionary = combat.threat_map().threat.duplicate()
	thrower["pocket"] = pocket_was + ["big_bomb"]
	ok(combat.items_of(thrower).has("big_bomb") and combat._ai_main_keys(thrower).has("big_bomb"),
		"a bomb in an enemy's pocket, in the AI's plans to throw")
	var after: Dictionary = combat.threat_map().threat
	ok(after.size() == before.size() and after.keys().all(func(tile): return before.get(tile, -1) == after[tile]),
		"and the danger view leaves it out: consumables are not counted", "%d tiles, %d before" % [after.size(), before.size()])
	ok(not combat.threat_skills(thrower).any(func(skill): return skill is ItemDefinition), "  nor anything else they carry")
	thrower["pocket"] = pocket_was
	# Nor a move spent until a short rest, which refusal_for turns away and so the AI never plans: Enfina's Stunning Blow, one use a
	# short rest, handed to an enemy (2026-12-18: spent, it was still painted where it would reach).
	var kit_was: Array = thrower.skill_list.duplicate()
	var levels_was = thrower.get("skill_levels", null)
	var uses_was = thrower.get("uses", null)
	var stunning: SkillDefinition = SkillDatabase.skills["stunning_blow"]
	thrower.skill_list = kit_was + ["stunning_blow"]
	thrower["skill_levels"] = {"stunning_blow": 1}
	ok(combat.threat_skills(thrower).has(stunning), "a move of one use a short rest, not yet used, is in the danger view")
	thrower["uses"] = {"stunning_blow": Combat.uses_a_rest(thrower, stunning)}
	ok(combat.uses_left(thrower, stunning) == 0 and not combat.threat_skills(thrower).has(stunning),
		"  used up, it is not, as the AI would not plan it")
	thrower.skill_list = kit_was
	if levels_was == null:
		thrower.erase("skill_levels")
	else:
		thrower["skill_levels"] = levels_was
	if uses_was == null:
		thrower.erase("uses")
	else:
		thrower["uses"] = uses_was
	log_line("")

	log_line("======== holding the key ========")
	await shift(true)
	ok(controller.is_showing_danger(), "Shift down shows it")
	ok(controller.danger().get("threat", {}).size() == combat.threat_map().threat.size(),
		"showing what the threat map says")
	ok(ui._danger_legend.visible, "with the legend saying what the colours mean")
	# The designer's own words, 2026-12-18, exactly: a change to them is a change they make.
	var said: String = (ui._danger_legend.get_child(0) as Label).text
	ok(said.begins_with("The area where an attack is possible by an enemy. This does not include consumables.\n"),
		"  first, in the designer's own words", said.get_slice("\n", 0))
	var screen = ui.get_viewport_rect().size
	var box = Rect2(ui._danger_legend.global_position, ui._danger_legend.size)
	ok(Rect2(Vector2.ZERO, screen).encloses(box), "on the screen", "%s" % box)
	await shift(false)
	ok(not controller.is_showing_danger(), "Shift up hides it")
	ok(not ui._danger_legend.visible, "legend and all")
	await shift(true)
	controller._notification(NOTIFICATION_APPLICATION_FOCUS_OUT)
	ok(not controller.is_showing_danger(), "and switching window away lets go of it too, since the key-up never arrives")
	await shift(false)
	log_line("")

	game.queue_free()
	await get_tree().process_frame
	log_line("FAILURES: %d" % _fail)
	get_tree().quit(0 if _fail == 0 else 1)


## The game's own line of sight from `from` to `to`, with `walker` taken off
## the tile they stand on now - they would have walked to `from` to take it.
func _clear_without(combat: Combat, controller, walker: Dictionary, from: Vector2i, to: Vector2i) -> bool:
	var was = controller._occupied_spaces.has(walker.position)
	controller._occupied_spaces.erase(walker.position)
	var clear = combat.has_line_of_sight(from, to, walker.movement_class)
	if was:
		controller._occupied_spaces[walker.position] = true
	return clear
