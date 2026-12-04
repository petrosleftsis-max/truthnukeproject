extends Node
## The prompt shown while aiming: who a skill would catch and what it would do
## to each of them. Above all, that what it promises is what then happens.

var LOG_PATH := HarnessLog.path_for("hitpreview")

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


## Every piece of text in the prompt, or nothing while it is not on screen.
func prompt_text(ui) -> String:
	if ui._hit_preview == null or not ui._hit_preview.visible:
		return ""
	var found = []
	for label in ui.find_children("*", "Label", true, false):
		if ui._hit_preview != null and ui._hit_preview.is_ancestor_of(label):
			found.append(label.text)
	return " / ".join(found)


## Somewhere `mover` can be put that `from` has a clear shot at, `near` tiles
## away.
func open_tile_near(combat: Combat, from: Dictionary, mover: Dictionary, near: int) -> Vector2i:
	for dx in range(-near, near + 1):
		for dy in range(-near, near + 1):
			var tile = from.position + Vector2i(dx, dy)
			if combat.get_position_distance(from.position, tile) != near:
				continue
			if combat.can_land_on(mover, tile) and combat.has_line_of_sight(from.position, tile, from.movement_class):
				return tile
	return Vector2i(-99999, -99999)


## The designer, 2026-11-05: "allow the damage prediciton to be shown even if the
## mouse is hovered on enemies beyond range. not that they can be hit as is. but
## what damage would they take if the player character could have reached them".
func beyond_reach(combat: Combat, ui, controller, shooter: Dictionary, mark: Dictionary):
	combat.current_combatant = combat.combatants.find(shooter)
	shooter.skill_used_this_turn = false
	var gun: SkillDefinition = SkillDatabase.skills["gun"]
	var far = Vector2i(-99999, -99999)
	for tile in controller.get_reachable_tiles(shooter.position, shooter.movement_class, 99):
		if far.x == -99999 and combat.distance_to(shooter, tile) > combat.effective_max_range(shooter, gun) and combat.can_land_on(mark, tile):
			far = tile
	ok(far.x > -99999, "somewhere past the end of Gun's reach", "%s" % far)
	combat.teleport_to(mark, far)
	controller.set_controlled_combatant(shooter)
	controller.set_selected_skill("gun")
	controller.begin_target_selection()
	var said = combat.predict_hit(shooter, mark, gun)
	ok(controller.refusal_at(far, mark) == CController.OUT_OF_REACH, "they cannot be hit from here", controller.refusal_at(far, mark))
	controller._preview_hits(far)
	var text = prompt_text(ui)
	ok(ui._hit_preview.visible and text.contains(mark.name) and text.contains("%d damage" % said.damage),
		"the prompt says what it would do to them all the same", text)
	ok(text.contains("Out of reach"), "and that it cannot get there")
	var hp_before = mark.hp
	ok(not controller.aim_click(far) and not shooter.skill_used_this_turn and mark.hp == hp_before,
		"and a click still does nothing")
	# As from their face.
	controller.clear_aim_preview()
	controller.preview_aim_at_combatant(mark)
	ok(prompt_text(ui).contains("%d damage" % said.damage) and prompt_text(ui).contains("Out of reach"),
		"hovering their face says the same", prompt_text(ui))
	ok(controller._attack_target_position == null and controller._blocked_target_position != null,
		"  and their tile stays marked as one this cannot go to")
	controller.clear_aim_preview()
	# Nobody there, or somebody it is not for: nothing.
	controller._preview_hits(shooter.position + Vector2i(99, 0))
	ok(not ui._hit_preview.visible, "bare ground past its reach: no prompt")
	# Hidden, they are not given away.
	combat.set_hidden(mark, true)
	controller._preview_hits(far)
	ok(not prompt_text(ui).contains(mark.name), "somebody hidden out there is never named", prompt_text(ui))
	combat.set_hidden(mark, false)
	# Too close is not out of reach.
	if gun.min_range > 1:
		var beside = Vector2i(-99999, -99999)
		for step in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
			if beside.x == -99999 and combat.can_land_on(mark, shooter.position + step):
				beside = shooter.position + step
		if beside.x > -99999:
			combat.teleport_to(mark, beside)
			controller._preview_hits(beside)
			ok(not ui._hit_preview.visible, "too close for it: no prompt, as before")
	controller.cancel_skill_selection()
	await get_tree().process_frame
	# In reach, the prompt promises and says nothing about reach.
	var spot = open_tile_near(combat, shooter, mark, 3)
	combat.teleport_to(mark, spot)
	controller.set_selected_skill("gun")
	controller.begin_target_selection()
	controller._preview_hits(spot)
	ok(prompt_text(ui).contains(mark.name) and not prompt_text(ui).contains("Out of reach"), "in reach: the plain prompt", prompt_text(ui))
	controller.cancel_skill_selection()
	await get_tree().process_frame


## An open tile beside `at` nobody stands on, or none.
func open_beside(combat: Combat, controller, at: Vector2i) -> Vector2i:
	for way in [Vector2i.RIGHT, Vector2i.LEFT, Vector2i.UP, Vector2i.DOWN, Vector2i(1, 1), Vector2i(-1, -1), Vector2i(1, -1), Vector2i(-1, 1)]:
		var tile: Vector2i = at + way
		if controller.is_on_map(tile) and combat.combatants_at(tile).is_empty() and not controller.is_tile_blocking(tile, 0) \
				and combat.zones_at(tile).is_empty() and not combat.is_breakable_tile(tile):
			return tile
	return Vector2i(-99999, -99999)


## The label of the prompt saying `part`, or null.
func prompt_label(ui, part: String):
	if ui._hit_preview == null or not ui._hit_preview.visible:
		return null
	for label in ui._hit_preview.find_children("*", "Label", true, false):
		if label.text.contains(part):
			return label
	return null


## The designer, 2026-12-04: "Allow the player to see the hp of breakable objects as well as the damage preview"; "Whenever an
## environmental condition affects the currently selected skill, show it in the damage preview with a colour befitting the
## weather"; "when a player hovers their mouse over a zone without having a skill selected, show a preview of what that zone does
## (for example grease)".
func what_lies_about(combat: Combat, ui, controller, caster: Dictionary, mark: Dictionary):
	combat.current_combatant = combat.combatants.find(caster)
	caster.skill_used_this_turn = false
	var wildfire: SkillDefinition = SkillDatabase.skills["wildfire"]
	# A barrel of the map beside them, in the blast.
	var barrel := open_beside(combat, controller, mark.position)
	ok(barrel.x > -99999, "room for a barrel beside them", "%s" % barrel)
	controller.tile_map.set_cell(0, barrel, 0, Vector2i(5, 2))
	controller.retile(barrel)
	combat._breakables_read = false
	controller.update_points_weight()
	var blow: int = combat.tile_blow(caster, wildfire)
	var things: Array = combat.breakables_if_aimed(caster, wildfire, mark.position)
	ok(things.size() == 1 and things[0].tile == barrel and things[0].name == "Barrel" and things[0].health == 150 and things[0].blow == blow,
		"the blast would catch the barrel: named by the TileSet, its health, the blow on it", "%s" % [things])
	ui.show_hit_preview("wildfire", mark.position)
	var text := prompt_text(ui)
	ok(text.contains("Barrel") and text.contains("Health 150 / 150") and text.contains("%d damage" % blow) and text.contains(mark.name),
		"the prompt names it beside them, its health and what it would take", text)
	combat.hurt_tile(barrel, 149, caster)
	ui.show_hit_preview("wildfire", mark.position)
	text = prompt_text(ui)
	ok(text.contains("Health 1 / 150") and text.contains("breaks"), "worn down, it says it would break", text)
	ok(combat.breakables_if_aimed(caster, SkillDatabase.skills["heal"], mark.position).is_empty(), "a heal hurts no barrel, and says nothing of one")
	ui.hide_hit_preview()

	# The weather's say, each in its colour.
	var gun: SkillDefinition = SkillDatabase.skills["gun"]
	combat.wind = Vector2i.RIGHT
	var notes: Array = combat.weather_notes(caster, gun, caster.position + Vector2i(4, 0), [])
	ok(notes.any(func(note): return note.weather == "wind" and note.text.contains("twice")), "a shot down the wind: twice the reach, said", "%s" % [notes])
	notes = combat.weather_notes(caster, gun, caster.position + Vector2i(0, 4), [])
	ok(notes.any(func(note): return note.weather == "wind" and note.text.contains("half")), "across it: half", "%s" % [notes])
	ok(combat.weather_notes(caster, SkillDatabase.skills["frost_edge"], caster.position + Vector2i(1, 0), []).is_empty(), "a blow the wind does not carry: nothing")
	var way: Vector2i = mark.position - caster.position
	combat.wind = way.sign() if absi(way.x) == absi(way.y) else (Vector2i(signi(way.x), 0) if absi(way.x) > absi(way.y) else Vector2i(0, signi(way.y)))
	ui.show_hit_preview("gun", mark.position)
	var windy = prompt_label(ui, "With the wind")
	ok(windy != null and windy.get_theme_color("font_color") == ui.WEATHER_COLOURS.wind, "the prompt says it, in the wind's colour", prompt_text(ui))
	combat.wind = Vector2i.ZERO
	ok(combat.weather_notes(caster, gun, caster.position + Vector2i(4, 0), []).is_empty(), "no wind, nothing said")
	combat.put_condition(mark, Combat.SOAKED, 2, "the rain", true)
	var frost: SkillDefinition = SkillDatabase.skills["frost_edge"]
	notes = combat.weather_notes(caster, frost, mark.position, [mark])
	ok(notes.any(func(note): return note.weather == "rain" and note.text.contains("+25%") and note.text.contains("ice")),
		"soaked, ice bites harder on them, and it says so", "%s (elements %s)" % [notes, combat.elements_of(frost)])
	var river: SkillDefinition = SkillDatabase.skills["frozen_river"]
	notes = combat.weather_notes(caster, river, mark.position, [mark])
	ok(notes.any(func(note): return note.weather == "rain" and note.text.contains("Frozen holds 1 turn longer")), "and Frozen holds on them longer", "%s" % [notes])
	var had_lying: Dictionary = combat.lying
	combat.lying = {}
	combat.weather = {"snow": 0.6}
	notes = combat.weather_notes(caster, river, mark.position, [mark])
	ok(notes.any(func(note): return note.weather == "cold" and note.text.contains("Frozen lasts 1 turn longer")), "in the cold, Frozen lasts longer", "%s" % [notes])
	combat.weather = {"shimmer": 0.6}
	notes = combat.weather_notes(caster, river, mark.position, [mark])
	ok(not notes.any(func(note): return note.weather == "cold"), "  and not in the heat", "%s" % [notes])
	combat.weather = {}
	combat.lying = had_lying
	mark.status_effects = mark.status_effects.filter(func(entry): return entry.get("condition") != Combat.SOAKED)
	ok(combat.weather_notes(caster, river, mark.position, [mark]).is_empty(), "indoors and dry, nothing")

	# The ground, with no move chosen.
	controller.cancel_skill_selection()
	var grease: SkillDefinition = SkillDatabase.skills["grease"]
	var greasy := open_beside(combat, controller, caster.position)
	ok(greasy.x > -99999, "room for Grease beside the caster", "%s" % greasy)
	for effect in grease.effects:
		if effect != null and effect.type == EffectDefinition.EffectType.ZONE:
			combat.lay_zone(caster, effect, [greasy], grease)
	var said: Array = combat.ground_said(greasy)
	ok(said.size() == 1 and said[0].title == grease.name and said[0].lines.any(func(line): return line.contains("Goes up in flames"))
		and said[0].lines.any(func(line): return line.contains("Prone")), "Grease on the ground, said: who, how long, what it does", "%s" % [said])
	controller._say_the_ground(greasy)
	text = prompt_text(ui)
	ok(text.contains(grease.name) and text.contains("Goes up in flames"), "pointed at with no move chosen, the prompt says it", text)
	controller._say_the_ground(barrel)
	text = prompt_text(ui)
	ok(text.contains("Barrel") and text.contains("Health 1 / 150"), "a barrel says its health", text)
	var bare := open_beside(combat, controller, mark.position)
	controller._say_the_ground(bare)
	ok(not ui._hit_preview.visible, "bare ground says nothing", "%s: %s" % [bare, prompt_text(ui)])
	var laid: Dictionary = combat.zones_at(greasy)[0]
	laid.side = 1
	laid.unseen = true
	ok(combat.ground_said(greasy).is_empty() or combat.party_sees_magic(), "one the other side keeps from the party says nothing")
	combat.zones.erase(laid)


func run_test():
	Campaign.reset()
	Campaign.current_encounter = load("res://data/encounters/encounter_02_sappers.tres")
	var game = load("res://scenes/game.tscn").instantiate()
	get_tree().root.add_child(game)
	for i in 4:
		await get_tree().process_frame
	var combat: Combat = game.get_node("VisualCombat")
	var ui = game.get_node("CanvasLayer/UI")
	var controller = game.get_node("Controller")
	combat.finish_deployment()
	await get_tree().process_frame

	var shooter = combat.get_current_combatant()
	var mark = {}
	for comb in combat.combatants:
		if comb.side == 1 and comb.alive and mark.is_empty():
			mark = comb
	# Nothing reacting to anything, and nobody asking the player about it.
	for comb in combat.combatants:
		comb.reaction_used = true

	log_line("======== a plain shot: what it promises is what it does ========")
	var gun: SkillDefinition = SkillDatabase.skills["gun"]
	var spot = open_tile_near(combat, shooter, mark, 3)
	ok(spot.x > -99999, "found a clear line to put the target on", "%s" % spot)
	combat.teleport_to(mark, spot)
	var caught = combat.targets_if_aimed(shooter, gun, mark.position)
	ok(caught.size() == 1 and caught[0] == mark, "aimed at them, it catches them", "%d caught" % caught.size())
	var said = combat.predict_hit(shooter, mark, gun)
	ok(not said.contested and said.deals_damage and said.damage > 0, "and says it would deal damage", "%d" % said.damage)
	var before = mark.hp
	await combat.use_skill("gun", shooter, mark.position, false)
	ok(before - mark.hp == said.damage, "which is exactly what it then does",
		"promised %d, dealt %d" % [said.damage, before - mark.hp])
	ok(combat.targets_if_aimed(shooter, gun, shooter.position + Vector2i(99, 0)).is_empty(),
		"aimed out of reach, it catches nobody")
	log_line("")

	log_line("======== a contest: who wins, and what that leaves ========")
	# Wildfire is contested, blast and all. Its caster is stood a clear shot away
	# and outside the blast - it catches both sides, its caster included, which
	# is a thing the prompt says too - and given the gates to throw it twice.
	var caster = {}
	for comb in combat.combatants:
		if comb.get("combatant_key", "") == "prometheus":
			caster = comb
	var wildfire: SkillDefinition = SkillDatabase.skills["wildfire"]
	ok(wildfire.uses_stat_contest, "Wildfire is decided by a contest")
	caster.spell_slots = [0, 9, 9, 9]
	# Far enough along to have learned it, whatever level the fight is at.
	caster.level = maxi(caster.level, wildfire.required_level)
	caster.skill_used_this_turn = false
	var clear = open_tile_near(combat, mark, caster, wildfire.aoe_radius + 2)
	ok(clear.x > -99999, "somewhere to throw it from outside its own blast", "%s" % clear)
	combat.teleport_to(caster, clear)
	# Stood inside it, the caster is among those it would catch.
	var catches_all: SkillDefinition = wildfire.duplicate()
	catches_all.affects_both_sides = true
	var inside = combat.targets_if_aimed(caster, catches_all, caster.position + Vector2i(1, 0))
	ok(inside.has(caster), "aimed at their own feet, it would catch the caster too, and says so")
	var contest_key = Stats.stat_key(wildfire.contest_stat)
	# Beaten: their number below the caster's. Enough health to take two of
	# them, since the first has to leave somebody for the second to hit.
	mark.hp = 999
	mark.stats[contest_key] = 1
	said = combat.predict_hit(caster, mark, wildfire)
	ok(said.contested and said.wins, "with their %s at 1, it lands in full" % Stats.stat_name(wildfire.contest_stat),
		"theirs %d vs %d" % [said.their_stat, said.our_stat])
	before = mark.hp
	await combat.use_skill("wildfire", caster, mark.position, false)
	ok(before - mark.hp == said.damage, "for exactly the damage it promised",
		"promised %d, dealt %d" % [said.damage, before - mark.hp])
	var full = said.damage
	# Shrugged off: their number above.
	mark.stats[contest_key] = 99
	caster.skill_used_this_turn = false
	said = combat.predict_hit(caster, mark, wildfire)
	ok(said.contested and not said.wins, "with it at 99, it is shrugged off", "theirs %d vs %d" % [said.their_stat, said.our_stat])
	ok(said.damage < full, "for less than the full hit", "%d against %d" % [said.damage, full])
	ok(said.also.is_empty(), "and nothing else lands with it", "%s" % [said.also])
	var had = mark.status_effects.size()
	before = mark.hp
	await combat.use_skill("wildfire", caster, mark.position, false)
	ok(before - mark.hp == said.damage, "which is again exactly what it does",
		"promised %d, dealt %d" % [said.damage, before - mark.hp])
	ok(mark.status_effects.size() <= had, "and what it said would not land, did not")
	log_line("")

	log_line("======== the prompt itself ========")
	mark.stats[contest_key] = 1
	combat.current_combatant = combat.combatants.find(caster)
	caster.skill_used_this_turn = false
	controller.set_selected_skill("wildfire")
	controller.begin_target_selection()
	controller._preview_hits(mark.position)
	ok(ui._hit_preview != null and ui._hit_preview.visible, "aiming at them brings the prompt up")
	var text = prompt_text(ui)
	said = combat.predict_hit(caster, mark, wildfire)
	ok(text.contains(mark.name) and text.contains("%d damage" % said.damage), "naming them and the damage",
		text)
	ok(text.contains("Their %s %d vs your %s %d" % [said.their_stat_name, said.their_stat, said.our_stat_name, said.our_stat]),
		"and whose number wins the contest")
	ok(text.contains("lands in full"), "and that it lands in full")
	mark.stats[contest_key] = 99
	controller._preview_hits(mark.position)
	text = prompt_text(ui)
	ok(text.contains("shrugged off"), "or that it is shrugged off, when it would be", text)
	mark.stats[contest_key] = 1
	controller._preview_hits(caster.position + Vector2i(99, 0))
	ok(not ui._hit_preview.visible, "aimed at nothing it can reach, the prompt goes away")
	controller._preview_hits(mark.position)
	combat.set_hidden(mark, true)
	controller._preview_hits(mark.position)
	ok(not prompt_text(ui).contains(mark.name), "somebody hidden is never named, which would give them away",
		prompt_text(ui))
	combat.set_hidden(mark, false)
	controller._preview_hits(mark.position)
	ok(ui._hit_preview.visible, "back in sight, back in the prompt")
	controller.cancel_skill_selection()
	await get_tree().process_frame
	ok(not ui._hit_preview.visible, "and putting the skill away takes the prompt with it")
	var screen = ui.get_viewport_rect().size
	var box = Rect2(ui._hit_preview.global_position, ui._hit_preview.get_combined_minimum_size())
	ok(Rect2(Vector2.ZERO, screen).encloses(box), "it was kept on the screen", "%s in %s" % [box, screen])
	log_line("")

	log_line("======== somebody it cannot get to ========")
	await beyond_reach(combat, ui, controller, shooter, mark)
	log_line("")

	log_line("======== what breaks, the weather, and the ground ========")
	what_lies_about(combat, ui, controller, caster, mark)
	log_line("")

	game.queue_free()
	await get_tree().process_frame
	log_line("FAILURES: %d" % _fail)
	get_tree().quit(0 if _fail == 0 else 1)
