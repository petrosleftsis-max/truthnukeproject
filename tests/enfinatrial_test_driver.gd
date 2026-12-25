extends Node
## Opt-in trial against the actual Arena stage. No changes to the encounter.

# This suite also runs against the script list from before the trial was added.
const TrialSpec = preload("res://combat/EnfinaTrial.gd")
const PickerScript = preload("res://ui/technique_picker.gd")
var LOG_PATH := preload("res://HarnessLog.gd").path_for("enfinatrial")
var _log: FileAccess
var _fail = 0
var combat = null
var said: Array = []


func log_line(t): _log.store_line(t); _log.flush()

func ok(condition: bool, label: String, detail: String = ""):
	if condition:
		log_line("  PASS  %s %s" % [label, detail])
	else:
		_fail += 1
		log_line("  FAIL  %s %s" % [label, detail])


func _ready():
	_log = FileAccess.open(LOG_PATH, FileAccess.WRITE)
	get_tree().create_timer(300.0, true, false, true).timeout.connect(func():
		log_line("DID NOT FINISH"); get_tree().quit(2))
	await get_tree().process_frame
	await run_test()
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


func put(comb: Dictionary, tile: Vector2i):
	var from: Vector2i = comb.position
	comb.position = tile
	combat.controller.reposition_combatant(from, tile)
	var sprite = comb.get("sprite")
	if sprite != null and is_instance_valid(sprite):
		sprite.position = combat.sprite_point(comb)


func near(boss: Dictionary, comb: Dictionary, gap: int = 1) -> Vector2i:
	var rect: Rect2i = combat.rect_of(boss)
	for y in range(rect.position.y - gap, rect.end.y + gap):
		for x in range(rect.position.x - gap, rect.end.x + gap):
			var tile := Vector2i(x, y)
			if combat.rect_gap(rect, Rect2i(tile, Vector2i.ONE)) != gap:
				continue
			if combat.room_for(comb, tile) and combat.get_combatant_at(tile).is_empty():
				return tile
	return Vector2i(-99999, -99999)


func open_fresh() -> Node:
	Campaign.reset()
	Campaign.begin_arena_stage(load(TrialSpec.STAGE))
	ok(Campaign.choose_techniques(TrialSpec.DEFAULTS, true), "Equip trial")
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
	return game

func acting(e: Dictionary):
	combat.current_combatant = combat.combatants.find(e)
	combat.turn = combat.turn_queue.find(combat.current_combatant)
	e.skill_used_this_turn = false
	e.secondary_used_this_turn = false
	combat.controller.movement = 6

var trial: TrialSpec
var e: Dictionary
var boss: Dictionary
var c: Dictionary
var p: Dictionary
var a: Dictionary
var scene: Node
var events := []


func start():
	scene = await open_fresh()
	trial = combat.trial
	e = who("enfina")
	boss = who("glutton")
	c = who("cyrus")
	p = who("prometheus")
	a = who("alithia")
	combat.rng.seed = 4201
	for comb in combat.combatants:
		comb.reaction_used = true
	put(e, near(boss, e))
	acting(e)
	combat.controller.set_controlled_combatant(e)
	combat.controller.action_locked = false
	combat.controller.update_points_weight()
	trial.choices = func(_title, _labels): return -1
	events.clear()
	combat.metric.connect(func(event, data):
		if event == "damage":
			events.append([data.target.id, data.amount, data.absorbed]))


func close():
	scene.queue_free()
	await settle()


func equip(keys: Array):
	var list := keys.duplicate()
	for key in TrialSpec.ROSTER:
		if not key in list and list.size() < 5:
			list.append(key)
	trial.run.equipped = list
	trial.run.points = 3
	acting(e)


func use(key: String, victim: Dictionary = {}, friend: Dictionary = {}, part := -2) -> bool:
	for row in trial.options(key):
		if not victim.is_empty() and not is_same(victim, row.target):
			continue
		if not friend.is_empty() and not is_same(friend, row.get("ally")):
			continue
		if part != -2 and row.get("part", -1) != part:
			continue
		return await trial.perform(key, row.target.id, row.tile, row.get("ally", {}).get("id", -1))
	log_line("No target for " + key + " · " + trial.reason(key))
	return false


func run_test():
	await selection()
	await economy()
	await interactions()
	await board_controls()
	await attacks()
	await belly()
	await defence()
	await order()
	await rescue()
	await overlapping_protections()
	await launch_from_card()


func selection():
	Campaign.reset()
	var list = load("res://scenes/level_select.tscn").instantiate()
	add_child(list)
	await settle()
	var card = list.find_child("EnfinaTrial", true, false)
	ok(card is Button, "Real Arena list includes the trial")
	if card != null:
		card.pressed.emit()
		await settle()
		var panel = list.get_children().filter(func(node): return node is PickerScript)
		ok(panel.size() == 1 and panel[0]._buttons.size() == 12, "Card opens twelve choices")
		if not panel.is_empty():
			panel[0]._back.pressed.emit()
	list.queue_free()
	await settle()
	var path := "res://maps/evergrove.tscn"
	Campaign.current_map = path
	ok(not Campaign.snapshot(path, Vector2.ZERO).has("enfina_trial"), "Stock saves unchanged")
	ok(not Campaign.choose_techniques(TrialSpec.DEFAULTS + ["over"]), "Sixth rejected")
	ok(not Campaign.choose_techniques(["over", "over", "count", "keep", "protect"]), "Duplicate rejected")
	var pause = load("res://ui/pause_ui.tscn").instantiate()
	add_child(pause)
	var picker = PickerScript.open(pause, "")
	ok(picker.layer > pause.layer, "The Evergrove picker is above the pause menu")
	picker.edit([], false)
	await settle()
	var frame = picker._title.get_parent().get_parent()
	ok(picker.get_viewport().get_visible_rect().encloses(frame.get_global_rect()) and picker._footer.size.x > 0, "Draft and confirm controls fit the viewport", str(frame.get_global_rect()))
	ok(frame.get_global_rect().get_center().distance_to(picker.get_viewport().get_visible_rect().get_center()) < 2.0, "Draft is centred", str(frame.get_global_rect()))
	if picker._columns:
		ok(picker._columns.get_child_count() == 3 and picker._diagram.size.x > 0, "Wide preparation has three working columns")
	picker._toggle("over")
	ok(picker._buttons.size() == 12 and picker._draft == TrialSpec.DEFAULTS, "Picker blocks a sixth slot")
	picker._cancel()
	ok(picker._pending == "" and picker._draft == TrialSpec.DEFAULTS, "Back cancels the replacement first")
	picker._toggle("over")
	picker._toggle("keep")
	ok("over" in picker._draft and not "keep" in picker._draft and not picker._footer.disabled, "Swap preserves five")
	picker._undo_change()
	ok(picker._draft == TrialSpec.DEFAULTS, "Undo replacement")
	picker._filter("Reaction")
	ok(picker._buttons.keep.visible and not picker._buttons.over.visible, "Action filter")
	picker._filter("All")
	picker._toggle("keep")
	ok(picker._footer.disabled, "Four is incomplete")
	picker._toggle("over")
	picker._show_presets()
	picker._name.text = "Test draft"
	picker._preset("save")
	picker._name.text = "Second"
	picker._preset("copy")
	picker._name.text = "Renamed"
	picker._preset("rename")
	ok(picker._presets.has("Test draft") and picker._presets.has("Renamed") and not picker._presets.has("Second"), "Save, duplicate and rename presets")
	picker._preset("delete")
	ok(picker._presets.has("Renamed"), "Delete requires confirmation")
	picker._preset("delete")
	picker._select_preset("Test draft")
	picker._change(TrialSpec.DEFAULTS)
	picker._preset("load")
	ok("over" in picker._draft and Campaign.enfina_trial.is_empty(), "Load preset into draft only")
	picker._show_presets()
	picker._select_preset("Test draft")
	picker._preset("delete")
	picker._preset("delete")
	picker._cancel()
	picker._finish(null)
	pause.queue_free()
	ok(Campaign.enfina_trial.is_empty(), "Back discards the entire draft")
	ok(Campaign.choose_techniques(TrialSpec.DEFAULTS), "Opt in on the map")
	Campaign.enfina_trial.points = 1
	Campaign.enfina_trial.editing = false
	Campaign.stop_techniques()
	ok(not Campaign.enfina_trial.is_empty(), "No reset between rests")
	var snap := Campaign.snapshot(path, Vector2.ZERO)
	var net := Campaign.net_state()
	Campaign.reset()
	Campaign.apply(net)
	ok(Campaign.enfina_trial.points == 1, "Network carries trial state")
	# Same restore path as a game load, without opening the designer’s map.
	snap.map = "res://maps/crossroads_explore.tscn"
	Campaign.restore(snap)
	await settle(12)
	ok(Campaign.enfina_trial.points == 1 and not Campaign.enfina_trial.editing, "Load preserves spent points and lock")
	Campaign.current_map = path
	ok(not PickerScript.at_rest(), "Locked preparation stays closed")
	var at := Campaign.calendar_minutes
	Campaign.short_rest()
	ok(Campaign.enfina_trial.points == 3 and Campaign.calendar_minutes - at == Campaign.SHORT_REST_HOURS * 60, "Short rest once")
	ok(PickerScript.at_rest(), "Preparation available after resting")
	var rest := RestPanel.new()
	rest.on_a_map = true
	add_child(rest)
	await settle()
	var button = rest.find_child("PrepareTechniques", true, false)
	ok(button is Button, "Active trial offers techniques on the rest panel")
	if button:
		button.pressed.emit()
		await settle()
		var menu = button.get_children().filter(func(node): return node is PickerScript)
		ok(menu.size() == 1, "Rest opens a draft without closing the rest panel")
		if not menu.is_empty():
			menu[0]._toggle("over")
			menu[0]._toggle("keep")
			menu[0]._footer.pressed.emit()
			ok("over" in Campaign.enfina_trial.equipped and Campaign.enfina_trial.points == 3, "Rest applies the draft without spending")
	rest.queue_free()
	await settle()
	var other := ["over", "stand", "protect", "endure", "exploit"]
	ok(Campaign.choose_techniques(other), "Swap at short rest")
	Campaign.enfina_trial.points = 0
	Campaign.enfina_trial.editing = false
	Campaign.long_rest()
	ok(Campaign.enfina_trial.points == 3 and Campaign.enfina_trial.equipped == other and Campaign.choose_techniques(TrialSpec.DEFAULTS), "Long rest keeps choices and offers changes")
	Campaign.stop_techniques()
	ok(Campaign.enfina_trial.is_empty() and Campaign.choose_techniques(other), "Can return to an ordinary run at rest")
	Campaign.begin_arena_stage(load(TrialSpec.STAGE))
	ok(Campaign.enfina_trial.is_empty(), "Ordinary Arena stage opts out")


func economy():
	await start()
	ok(trial != null and e.level == 18 and trial.run.points == 3 and trial.run.equipped.size() == 5, "Arena level 18, five slots and three points")
	ok(not await trial.perform("destroy", boss.id, e.position) and trial.options("over").is_empty(), "Illegal tile and unequipped move")
	ok(not e.skill_used_this_turn and trial.run.points == 3, "Browsing and rejection spend nothing")
	for i in 3:
		acting(e)
		ok(await use("destroy", boss) and trial.run.points == 2 - i and e.skill_used_this_turn and not e.secondary_used_this_turn, "Spend one repeatedly")
	acting(e)
	ok(trial.options("destroy").is_empty() and not e.skill_used_this_turn, "At zero no techniques")
	var before: int = boss.hp
	await combat.use_skill("greatsword_attack", e, combat.nearest_tile_of(boss, e.position), false)
	ok(boss.hp < before and e.skill_used_this_turn and trial.run.points == 0, "Greatsword still works at zero")
	var original = combat.encounter
	combat.encounter = original.duplicate()
	combat.encounter.set_meta("file", original.resource_path)
	var next = TrialSpec.for_fight(combat)
	combat.encounter = original
	ok(next != null, "A seeded network copy keeps the Arena trial")
	ok(next.run.points == 0, "A new combat controller cannot refill points")
	e.level = 32
	equip(["endure", "stand", "over"])
	ok("follow_up_attack" in combat.secondary_skills_of(e), "At 32 Follow Up Attack is available")
	ok(await use("stand") and not e.secondary_used_this_turn and trial.run.points == 1, "A main leaves the secondary")
	ok(await use("endure") and e.secondary_used_this_turn and trial.run.points == 0, "2 + 1 and no Follow Up Attack slot")
	await close()


func preview_words(ui) -> String:
	if not ui._hit_preview or not ui._hit_preview.is_visible_in_tree():
		return ""
	var lines := []
	for label in ui._hit_rows.find_children("*", "Label", true, false):
		lines.append(label.text)
	return " / ".join(lines)


# An anchor preset once kept a zero-width label. Its text was correct but it
# wrapped every letter onto a separate line. Check actual layout after sorting.
func check_preview_layout(ui, expected: String):
	await settle()
	var panel: PanelContainer = ui._hit_preview
	var visible := panel != null and panel.is_visible_in_tree()
	ok(visible and expected in preview_words(ui), "Standard preview shows " + expected, preview_words(ui))
	if not visible:
		return
	var bounds := panel.get_global_rect()
	ok(ui.get_viewport_rect().grow(1.0).encloses(bounds) and panel.scale.is_equal_approx(Vector2.ONE * GameSettings.ui_scale()), "Scaled preview stays on screen", str(bounds))
	var lines := 0
	var readable := true
	for label in panel.find_children("*", "Label", true, false):
		if label is Label and expected in label.text:
			lines = label.get_line_count()
			readable = label.size.x >= 90 and lines > 0 and lines <= 3 and label.get_visible_line_count() >= lines
			break
	ok(readable and lines > 0, "Horizontal, unclipped text for " + expected, "%d lines" % lines)


func interactions():
	await start()
	var ui = combat.game_ui
	var ctrl = combat.controller
	ctrl.player_turn = true
	ui.showing_spells = false
	ui.showing_panel = ui.SkillPanel.MAIN
	ui._show_skills_for(e)
	ui._turn_block.show()
	ui._trial_controls()
	ok(ui._pool != null and ui._pool.text.contains("3/3"), "HUD reports the shared pool")
	var slots = ui.action_buttons().filter(func(b): return b.get_meta("skill_key", "") == "trial_destroy")
	ok(slots.size() == 1, "Main includes prepared attacks")
	if not slots.is_empty():
		slots[0].focus_entered.emit()
		ok(ui._pool.text.contains("2/3"), "Focus previews remaining Points")
		slots[0].pressed.emit()
		await settle()
		ok(ctrl.is_skill_selected() and not ctrl.pad_tiles().is_empty(), "Skill starts board targeting with legal pad tiles")
		if ctrl.is_skill_selected():
			var saved_scale := GameSettings.ui_scale_index()
			for index in GameSettings.UI_SCALES.size():
				GameSettings._ui_scale = index
				ui.apply_ui_scale()
				ctrl.clear_aim_preview()
				await check_preview_layout(ui, "Choose a target")
				ctrl.preview_aim_at_combatant(boss)
				await check_preview_layout(ui, "HP")
				ok("3/3" in preview_words(ui) and "2/3" in preview_words(ui), "Technique cost stays in the targeting panel")
			# The controller cursor also exercises the right/bottom viewport clamps
			# in headless mode, where moving the hardware mouse is unavailable.
			var old_pad := Pad.using_pad
			var old_point := Pad._point
			Pad.using_pad = true
			var screen := get_viewport().get_visible_rect()
			for corner in [screen.position, screen.end, Vector2(screen.end.x, 0), Vector2(0, screen.end.y)]:
				Pad._point = corner.clamp(screen.position, screen.end - Vector2.ONE)
				ui._trial_controls()
				var rect: Rect2 = ui._hit_preview.get_global_rect()
				ok(screen.grow(1.0).encloses(rect) and not rect.has_point(Pad._point), "Preview avoids the controller cursor at the screen edge", str([Pad._point, rect]))
			Pad._point = old_point
			Pad.using_pad = old_pad
			GameSettings._ui_scale = saved_scale
			ui.apply_ui_scale()
			ctrl.cancel_skill_selection()
			ok(not ui._hit_preview.visible, "Back clears the technique forecast")
		ok(trial.run.points == 3 and not e.skill_used_this_turn, "Cancelling is free")
	ui.showing_panel = ui.SkillPanel.SECONDARY
	ui._show_skills_for(e)
	ok(ui.action_buttons().any(func(b): return b.get_meta("skill_key", "") == "trial_initiative"), "Secondary lists Initiative")
	ok(not ui.action_buttons().any(func(b): return b.get_meta("skill_key", "") == "trial_keep"), "Keep Fighting never becomes a manual skill")
	var order = combat.turn_queue.duplicate()
	trial.begin("initiative")
	ctrl.preview_aim_at_combatant(c)
	ok(trial.aiming == "initiative" and preview_words(ui).contains("skipped") and combat.turn_queue == order, "Initiative previews the vacated slot without changing the order")
	ctrl.cancel_skill_selection()
	var tree: Dictionary = combat.create_combatant(load("res://data/objects/sacred_tree.tres"), "sacred_tree")
	combat.add_combatant(tree, 1, near(e, tree))
	var before: int = tree.hp
	var damage: int = combat.predict_hit(e, tree, trial.skills.destroy).damage
	ok(await use("destroy", tree) and before - tree.hp == damage and damage > combat.predict_hit(e, boss, trial.skills.destroy).damage, "Destructive Strike on an object", str([before, tree.hp, damage]))
	acting(e)
	put(c, near(e, c))
	c.reaction_used = false
	c["readied"] = {"skill": "gun", "trigger": -1, "centre": Combat.NO_AREA, "by": 0, "watched": {}}
	ctrl.player_turn = true
	ctrl.action_locked = false
	trial.begin("coordinate")
	ok(ctrl.aim_at_combatant(boss) and not trial.first.is_empty() and ctrl.pad_tiles().has(c.position), "After choosing the enemy only eligible allies remain")
	ctrl.cancel_skill_selection()
	ok(trial.first.is_empty() and trial.aiming == "coordinate", "First Back returns to enemy selection")
	ctrl.cancel_skill_selection()
	ok(trial.aiming == "" and trial.run.points == 2, "Second Back exits without payment")
	var offered := []
	trial.choices = func(title, _labels):
		offered.append(title)
		return -1
	before = boss.hp
	ok(await use("coordinate", boss, c) and not offered.is_empty() and c.has("readied") and not c.reaction_used and boss.hp < before and trial.run.points == 1, "Declining preserves Ready and the completed strike")
	c.reaction_used = true
	acting(e)
	ok(trial.options("coordinate").is_empty(), "No invitation without a reaction")
	await Net._make(combat, "technique", ["destroy", boss.id, e.position, -1])
	ok(trial.run.points == 1, "Invalid remote target refused")
	var hit = trial.options("destroy").filter(func(row): return is_same(row.target, boss))[0]
	await Net._make(combat, "technique", ["destroy", boss.id, hit.tile, -1])
	ok(trial.run.points == 0 and e.skill_used_this_turn, "Remote move spends once on replay")
	await close()


func board_controls():
	await start()
	var ui = combat.game_ui
	var ctrl = combat.controller
	ctrl.player_turn = true
	equip(["endure", "protect", "stand", "rally", "keep"])
	ui.show_combatant_status_main(e)
	await settle()
	var read_before := FieldGuide.reading
	FieldGuide.reading = true
	var sheet = scene.get_node("CharacterSheet")
	sheet.open_on(e.name)
	await settle()
	var view = sheet.find_child("ViewTechniques", true, false)
	ok(view is Button, "Sheet offers technique review")
	if view:
		view.pressed.emit()
		await settle()
		var review = sheet.get_children().filter(func(node): return node is PickerScript)
		ok(review.size() == 1, "Sheet opens read-only review")
		if not review.is_empty():
			var picker = review[0]
			picker._buttons.keep.pressed.emit()
			ok(picker._tabs != null and picker._tabs.current_tab == 2 and not picker._footer.visible and picker._draft == trial.run.equipped, "Large text uses tabs and read-only buttons inspect")
			picker._cancel()
	sheet.close()
	FieldGuide.reading = read_before
	await settle()
	ctrl.player_turn = true
	ctrl.action_locked = false
	put(c, near(e, c))
	trial.begin("rally")
	await settle()
	ok(trial.aiming == "rally" and preview_words(ui).contains(c.name) and not c.has("trial_rally"), "Rally previews without granting protection")
	ctrl.cancel_skill_selection()
	trial.begin("protect")
	var row = trial.options("protect").filter(func(v): return v.target.id == boss.id and v.ally.id == c.id)
	ok(not row.is_empty() and ctrl.aim_click(row[0].tile) and not trial.first.is_empty(), "Choose a strike on the field")
	ctrl.preview_aim_at_combatant(c)
	await check_preview_layout(ui, "Choose an ally")
	ok(c.name in preview_words(ui) and boss.name in preview_words(ui), "Protective Strike retains both sides of the choice")
	ok(ctrl.aim_at_combatant(c), "Confirm ally using their portrait")
	var limit := Time.get_ticks_msec() + 15000
	while trial.busy and Time.get_ticks_msec() < limit:
		await get_tree().process_frame
	ok(c.get("trial_protect", -1) == boss.id and trial.run.points == 2 and not ctrl.is_skill_selected() and not trial.busy, "Board confirmation resolves once", str([c.get("trial_protect", -1), boss.id, trial.run.points, ctrl.is_skill_selected(), trial.busy, events]))
	ok(trial.protection_text(c).contains(boss.name), "Protection names the source")
	var state = [ctrl.is_idle(), ctrl.action_locked, ctrl.player_turn, trial.reason("endure")]
	trial.begin("endure")
	ok(trial.cells.has(e.position) and ctrl.aim_click(e.position) and trial.run.points == 1 and e.secondary_used_this_turn, "Self confirmation spends only the secondary", str(state))
	await close()


func attacks():
	await start()
	equip(["exploit", "count", "over", "relentless", "protect"])
	ok(trial.options("count").is_empty() and trial.options("exploit").is_empty(), "Requires Study")
	boss.studied = true
	ok(await use("count", boss), "Make It Count")
	var test: SkillDefinition = SkillDatabase.skills.rapier.duplicate()
	test.uses_stat_contest = true
	var forecast: Dictionary = combat.predict_hit(c, boss, test)
	ok(trial.contest(c, boss) == 10 and trial.contest(c, e) == 0 and forecast.our_stat >= 10, "Contest forecast leaves the designated mark")
	ok(not combat.resolve_contest(c, boss, test, 999) and trial.contest(c, boss) == 0, "Failed attempt consumes mark")
	var plain: int = combat.predict_hit(c, boss, SkillDatabase.skills.rapier).damage
	ok(await use("exploit", boss), "Exploit an Opening")
	ok(combat.predict_hit(c, boss, SkillDatabase.skills.rapier).damage > plain and not trial.opens(e, boss, trial.skills.over), "Only another ally benefits")
	await combat._land_reaction(c, SkillDatabase.skills.rapier, boss, true)
	ok(not boss.has("trial_open"), "First hit spends the opening")
	acting(e)
	var taken: float = combat.damage_taken_multiplier(e)
	ok(await use("over", boss) and is_equal_approx(combat.damage_taken_multiplier(e), taken * 1.25), "Overexertion")
	trial.begin_turn(e)
	ok(is_equal_approx(combat.damage_taken_multiplier(e), taken), "Exposure expires")
	equip(["relentless", "over"])
	boss.hp = roundi(combat.get_effective_stat(boss, "max_hp") * 0.5) + 1
	boss.temp_hp = 1
	var tether: SkillDefinition = SkillDatabase.skills.rapier.duplicate()
	tether.tether_strength = 100
	var thread: int = combat.tie_tether(boss, "rapier", tether)
	c.status_effects.append({"stat": "physical", "amount": 1, "duration": 3, "tether_of": thread})
	events.clear()
	ok(await use("relentless", boss) and trial.run.points == 1, "Relentless Assault pays once")
	var blows := events.filter(func(h): return h[0] == boss.id)
	ok(blows.size() == 3 and blows[0][2] == 1 and boss.phase_name == "Famished", "Three separate hits through temp HP and phase", str(blows))
	ok(boss.has("tether") and is_equal_approx(boss.tether.bar, 88.0), "the first strike begins shielded, two six-point hits reach the tether")
	acting(e)
	ok(trial.options("relentless").is_empty(), "Insufficient for a second triple")
	trial.skills.over.accuracy = 0
	var hp: int = boss.hp
	ok(await use("over", boss) and e.skill_used_this_turn and trial.run.points == 0 and hp == boss.hp, "A missed attack still costs")
	await close()


func belly():
	for key in ["destroy", "coordinate", "relentless"]:
		await start()
		equip([key])
		var most: int = combat.get_effective_stat(c, "max_hp")
		combat.drain_health(boss, c, 5, 0.25)
		var aim: Vector2i = boss.position + Vector2i(0, 2)
		put(e, aim + Vector2i.LEFT)
		put(c, aim + Vector2i.LEFT * 3 + Vector2i.DOWN)
		c.reaction_used = false
		var amount: int = combat.predict_hit(e, boss, trial.skills[key]).damage
		if key == "coordinate":
			combat._feed_belly(boss, amount, {"kind": "meal"})
			var shots := trial._ordinary(c, boss, boss.belly.index)
			log_line("Cyrus can react " + str(combat._can_react(c)) + " · " + str(shots.map(func(h): return [h.key, h.part, h.tile])))
			trial.choices = func(_title, labels):
				for i in labels.size():
					if "Belly" in labels[i]:
						return i
				return -1
		if key == "destroy":
			combat._feed_belly(boss, amount, {"kind": "meal"})
		var hp: int = boss.hp
		var fed: int = boss.belly.most
		combat.controller.player_turn = true
		trial.begin(key)
		var choices := trial.cells.keys().filter(func(tile): return trial.cells[tile].get("part", -1) == boss.belly.index)
		ok(not choices.is_empty(), key + " offers the belly on the board")
		if not choices.is_empty():
			trial.preview(choices[0])
			var hint := preview_words(combat.game_ui)
			if key == "destroy":
				await check_preview_layout(combat.game_ui, "Rupture")
				ok("Part" in hint and "Rupture" in hint and "Stagger" in hint, "Destruction previews belly, rupture and stagger", hint)
			if key == "relentless":
				ok("× 3" in hint and "per strike" in hint, "Separate rolls in the triple forecast")
		combat.controller.cancel_skill_selection()
		ok(await use(key, boss, c if key == "coordinate" else {}, boss.belly.index), key + " targets the belly")
		ok(not combat.belly_open(boss) and combat.get_effective_stat(c, "max_hp") == most, "Rupture returns health")
		ok(is_equal_approx(boss.stagger, fed * 0.75), "Stagger from actual belly", str(boss.stagger))
		if key == "coordinate":
			ok(c.reaction_used and boss.hp < hp - amount, "Cyrus reacted against the same part")
			ok(c.get("first_blow_said", false), "The coordinated ordinary hit reaches the landing hook")
		else:
			ok(hp - boss.hp == amount, "Ordinary portion once, no retarget", str([hp - boss.hp, amount]))
		await close()


func defence():
	await start()
	equip(["rally", "stand", "endure", "protect", "over"])
	var tile: Vector2i = boss.position + Vector2i(-1, 2)
	put(e, tile)
	put(c, tile + Vector2i.LEFT)
	put(a, tile + Vector2i.LEFT * 2)
	put(p, tile + Vector2i.LEFT * 3)
	var claw: SkillDefinition = SkillDatabase.skills.claw
	var normal: int = combat.predict_hit(boss, c, claw).damage
	ok(await use("stand") and combat.predict_hit(boss, c, claw).damage < normal, "Shelter behind Enfina")
	ok("Stand Behind Me" in trial.protection_text(c), "The shield follows the same line as the hit")
	ok(trial.mitigation(boss, c, SkillDatabase.skills.feast) == 0 and trial.mitigation(boss, e, claw) == 0, "No shelter from Feast or for herself")
	put(c, tile + Vector2i.UP * 3)
	ok(trial.mitigation(boss, c, claw) == 0 and not "Stand Behind Me" in trial.protection_text(c), "Leaving the line removes protection and its marker")
	put(c, tile + Vector2i.LEFT)
	trial.begin_turn(e)
	acting(e)
	ok(await use("protect", boss, c), "Protect one ally")
	ok(trial.mitigation(boss, c, SkillDatabase.skills.feast) == 0.5 and trial.mitigation(p, c, claw) == 0, "Includes area, only that attacker")
	combat.do_damage(boss, c, claw.all_effects()[0], claw)
	ok(not c.has("trial_protect"), "One hit only")
	acting(e)
	trial.run.points = 1
	ok(await use("endure") and combat.controller.movement == 0, "Movement surrendered")
	var at: Vector2i = e.position
	combat.controller.movement = 2
	ok(combat.controller.movement == 0 and combat.teleport_to(e, at + Vector2i.UP), "Forced displacement remains possible")
	put(e, tile)
	trial.begin_turn(e)
	equip(["rally"])
	ok(await use("rally") and c.has("trial_rally") and p.has("trial_rally"), "Rally snapshots three tiles")
	var hp: int = e.hp
	ok(combat._guard_share(c, 40) == 30 and e.hp == hp - 10 and combat._guard_share(c, 40) == 40, "Rally once")
	e.level = 41
	c.trial_rally = true
	ok(combat._guard_share(c, 40) == 20, "Only the larger Iron Hide II share")
	e.level = 18
	for member in [e, c, a, p]:
		member.hp = 150
		member.max_hp = 300
	acting(e)
	await use("rally")
	var first: String = combat.items_of(c)[0]
	var main: int = combat.stat_of(c, c.main_stat)
	acting(boss)
	combat.controller.set_controlled_combatant(boss)
	events.clear()
	await combat.use_skill("feast", boss, boss.position, false)
	ok(not c.has("trial_rally") and not a.has("trial_rally") and not p.has("trial_rally") and events.filter(func(h): return h[0] == e.id).size() == 4, "Feast hits Enfina and redirects each ally once", str(events))
	ok(Combat.drained_of(c, "max_hp") > 0 and combat.stat_of(c, c.main_stat) < main and first not in combat.items_of(c), "Drain and theft stay on Cyrus")
	e.hp = 1
	c.trial_rally = true
	combat._guard_share(c, 20)
	ok(not e.alive and c.alive, "Redirection can fell Enfina")
	await close()


func order():
	for acted in [false, true]:
		await start()
		var i: int = combat.combatants.find(p)
		var j: int = combat.combatants.find(e)
		var original: int = p.initiative
		combat.round_number = 2
		combat.turn_queue = [i, j] if acted else [j, i]
		combat.turn = combat.turn_queue.find(j)
		p.turn_taken = acted
		ok(await use("initiative", p) and trial.run.points == 1, "Move the next normal turn")
		ok(not trial.can_move(i) and combat.turn_queue[combat.turn + 1] == i, "Immediately after Enfina, no second loan")
		p.reaction_used = true
		p.status_effects.append({"stat": "dot", "duration": 3, "min_amount": 1, "max_amount": 1, "damage_type": 0, "source_name": "trial"})
		var hp: int = p.hp
		await combat.advance_turn()
		ok(combat.current_combatant == i and p.hp == hp - 1 and not p.reaction_used, "Full start, tick and reaction refresh", str([p.hp, hp]))
		p.reaction_used = true
		combat._turn_order_dirty = true
		combat.turn = combat.turn_queue.size() - 1
		combat.set_next_combatant()
		ok(combat.round_number == 3 and combat.turn_queue.count(i) == (0 if acted else 1) and p.reaction_used and p.hp == hp - 1, "Round three rebuild, no phantom start")
		combat.turn = combat.turn_queue.size() - 1
		combat.set_next_combatant()
		ok(combat.round_number == 4 and combat.turn_queue.count(i) == 1 and p.initiative == original, "Ordinary place returns")
		await close()

	await start()
	var index: int = combat.combatants.find(p)
	var leader: int = combat.combatants.find(e)
	combat.round_number = 2
	combat.turn_queue = [index, leader, combat.combatants.find(c)]
	combat.turn = 1
	p.turn_taken = false
	p.status_effects.append({"stat": "condition", "condition": load("res://data/conditions/stunned.tres"), "duration": 1, "source_name": "test"})
	var lost := []
	combat.metric.connect(func(event, data):
		if event == "turn" and data.get("outcome") == "lost":
			lost.append(data.who.id))
	ok(await use("initiative", p) and trial.owes.get(index) == 3, "Already passed, even if the earlier slot was lost")
	await combat.advance_turn()
	ok(lost.count(p.id) == 1 and combat.get_current_combatant().id == c.id, "A stunned moved turn is spent exactly once")
	combat.set_next_combatant()
	ok(not combat.turn_queue.has(index), "No refund at the skipped slot")
	await close()

	# Somebody joining in the middle of a round: a turn that was moved, or borrowed, stays where it was put.
	for borrowed in [false, true]:
		await start()
		index = combat.combatants.find(p)
		leader = combat.combatants.find(e)
		combat._base_queue = [index, leader] if borrowed else [leader, combat.combatants.find(c), index]
		combat.turn_queue = combat._base_queue.duplicate()
		combat.turn = combat.turn_queue.find(leader)
		combat.current_combatant = leader
		p.turn_taken = borrowed
		ok(await use("initiative", p) and trial.moved.borrowed == borrowed, "Prometheus next, %s" % ("a turn borrowed" if borrowed else "his own turn moved"))
		for when in ["on her turn", "on his", "in the round after"]:
			if when == "on his":
				await combat.advance_turn()
				ok(combat.current_combatant == index, "His turn comes right after hers", combat.get_current_combatant().name)
			elif when == "in the round after":
				combat.turn = combat.turn_queue.size() - 1
				combat.set_next_combatant()
			var acting: int = combat.current_combatant
			var helper: Dictionary = combat.create_combatant(CombatantDatabase.combatants["sellsword"], "sellsword")
			combat.add_mid_round(helper, 1, combat._free_tile_for(helper, boss.position))
			var joined: int = combat.combatants.size() - 1
			var due: int = combat.turn_queue.slice(combat.turn + 1).count(index)
			var wanted := {"on her turn": 1, "on his": 0, "in the round after": 0 if borrowed else 1}
			if when == "in the round after" and acting == index:
				wanted[when] = 0
			ok(combat.turn_queue[combat.turn] == acting and combat.turn_queue.has(joined) and due == wanted[when],
				"Somebody joins %s, and he has %s to come this round" % [when, "no turn" if wanted[when] == 0 else "one turn"], "%s, at %d, %d" % [combat.turn_queue, combat.turn, due])
			if when == "on her turn":
				ok(combat.turn_queue[combat.turn + 1] == index, "  and he is still next")
		await close()


func rescue():
	for mode in ["Cyrus · Cure Potion", "Alithia · Heal", "Cyrus · Gun", "Cyrus · Catalyst", "decline", "empty"]:
		await start()
		put(c, near(e, c))
		put(a, near(e, a))
		c.hp = 2
		e.reaction_used = false
		var saves: bool = mode in ["Cyrus · Cure Potion", "Alithia · Heal"]
		var accepted: bool = saves or mode in ["Cyrus · Gun", "Cyrus · Catalyst"]
		if mode == "Cyrus · Catalyst":
			c.level = 64
			if not "catalyst" in c.skill_list:
				c.skill_list.append("catalyst")
		if mode == "empty":
			trial.run.points = 1
		var offered := []
		trial.choices = func(_title, labels):
			offered.append_array(labels)
			for i in labels.size():
				if mode in labels[i]:
					return i
			return -1
		var deaths := []
		combat.combatant_died.connect(func(t): deaths.append(t.id))
		var before: int = Campaign.count_of("cyrus", "cure_potion")
		var gates: Array = a.spell_slots.duplicate()
		var spare: int = combat.spares_left(a, SkillDatabase.skills.heal)
		var movement: int = combat.controller.movement
		combat.lose_hp(c, 3, Damage.Type.PHYSICAL, boss)
		if c.hp <= 0:
			combat.combatant_die(c)
		await trial.flush()
		ok(c.alive == saves and deaths.count(c.id) == int(not saves), mode + " · survives or falls once", str(offered.slice(0, 5)))
		ok(e.reaction_used == accepted and trial.run.points == (1 if accepted or mode == "empty" else 3), "Single reaction and payment")
		ok(combat.controller.movement == movement and not c.skill_used_this_turn and not a.skill_used_this_turn, "No extra turn or movement")
		if mode == "Cyrus · Cure Potion":
			ok(Campaign.count_of("cyrus", "cure_potion") == before - 1, "Potion actually consumed")
		if mode == "Cyrus · Catalyst":
			ok(c.get("uses", {}).get("catalyst", 0) == 1, "Catalyst spent its normal use")
		if mode == "Alithia · Heal":
			ok(a.spell_slots != gates or combat.spares_left(a, SkillDatabase.skills.heal) < spare, "Heal pays a real casting")
		await close()
	await start()
	put(c, near(e, c))
	put(a, near(e, a))
	c.hp = 2
	a.hp = 2
	e.reaction_used = false
	var offers := []
	trial.choices = func(_title, labels):
		offers.append(true)
		for i in labels.size():
			if "Cyrus · Cure Potion" in labels[i]:
				return i
		return -1
	combat.lose_hp(c, 3, Damage.Type.PHYSICAL, boss)
	combat.lose_hp(a, 3, Damage.Type.PHYSICAL, boss)
	ok(trial.pending.size() == 2, "Two falls reserved")
	combat.combat_finish()
	ok(not combat.combat_over, "Combat waits for an answer")
	# The test requested a synthetic finish. Real battles request it when a side is gone.
	trial.finishing = false
	await trial.flush()
	ok(c.alive and not a.alive and offers.size() == 1 and trial.run.points == 1, "Simultaneous lethal hits get one paid intervention")
	await close()


func overlapping_protections():
	await start()
	put(c, near(e, c))
	put(a, near(e, a))
	e.reaction_used = false
	e.hp = 200
	c.hp = 2
	e.level = 64
	e.passives.append(load("res://data/subclasses/warden_of_cover.tres").passives.back())
	var protected: int = combat._last_wall(c, 9)
	combat.lose_hp(c, protected)
	ok(c.hp == 1 and e.hp == 192 and trial.pending.is_empty(), "Last Wall prevents the lethal offer")
	e.passives.pop_back()
	e.level = 18
	c.hp = 60
	a.hp = 50
	c.trial_rally = true
	c.status_effects.append({"stat": "condition", "condition": load("res://data/conditions/burden_shared.tres"), "source_id": a.id, "duration": 3})
	var share: int = combat._burden_share(c, combat._guard_share(c, 40), Damage.Type.PHYSICAL, boss)
	ok(e.hp == 182 and a.hp == 35 and share == 15, "Rally first, then Shared Burden halves what remains")
	c.status_effects.clear()
	c.hp = 1
	a.level = 64
	a.skill_list.append("fallen_friend")
	a.reaction_used = false
	for gate in a.spell_slots.size():
		a.spell_slots[gate] = 5
	await combat._land_reaction(boss, SkillDatabase.skills.greatsword_attack, c, true)
	ok(c.get("looks_dead", false) and c.hp == 1 and not e.reaction_used and trial.run.points == 3 and trial.pending.is_empty(), "Fallen Friend prevents the blow before Keep Fighting", str([c.hp, a.reaction_used]))
	await close()

	await start()
	put(c, boss.position + Vector2i(-3, 3))
	c.level = 32
	c.passives.append(load("res://data/passives/reads_the_form.tres"))
	c.reaction_used = false
	boss.studied = true
	# A readied move as well, since 2026-12-24: the designer's rule of 2026-12-18, "prepared or ordinary" (the ledger, Reads the Form).
	ok("Free" in ReactionPrompt.cost_line(combat, c, boss) and "Free" in ReactionPrompt.cost_line(combat, c, boss, true), "Reads the Form applies to ordinary reactions, and to a readied move")
	trial.choices = func(_title, _labels): return 0
	ok(await use("coordinate", boss, c) and c.get("free_reaction_spent", false) and not c.reaction_used, "An eligible Reads the Form keeps the paid reaction")
	await close()


func launch_from_card():
	Campaign.reset()
	get_tree().change_scene_to_file("res://scenes/level_select.tscn")
	await settle(5)
	var menu = get_tree().current_scene
	var card = menu.find_child("EnfinaTrial", true, false)
	if card == null:
		ok(false, "Trial launch button")
		return
	card.pressed.emit()
	await settle()
	var panels = menu.get_children().filter(func(node): return node is PickerScript)
	if panels.size() != 1 or panels[0]._footer == null:
		ok(false, "Trial opens a complete picker above the Arena")
		return
	var picker = panels[0]
	var panel = picker._title.get_parent().get_parent()
	ok(panel.is_visible_in_tree() and panel.modulate.a > 0.9 and picker._footer.is_visible_in_tree() \
		and not picker._footer.disabled and picker._buttons.size() == TrialSpec.ROSTER.size(),
		"Arena shows the choices and an enabled Begin trial above the shade")
	picker._buttons.keep.pressed.emit()
	picker._buttons.over.pressed.emit()
	picker._footer.pressed.emit()
	for frame in 400:
		await get_tree().process_frame
		if get_tree().current_scene is GameScene and not SceneTransition.is_changing():
			break
	var game = get_tree().current_scene
	ok(game is GameScene and game.combat.trial != null and game.combat.trial.hero().level == 18 and "over" in game.combat.trial.run.equipped and "keep" not in game.combat.trial.run.equipped, "Begin trial reaches level 18 Erysichthon with the chosen five")
