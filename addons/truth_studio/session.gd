extends Node
## Only the temporary project's main scene instantiates this script.
## PROPOSAL development keys, report layout, limits and trial assumptions.
var data: Dictionary
var out: String
var overlay: RichTextLabel
var scene: Node
var checkpoint := {}
var visited := {}
var totals := {}
var busy := false
var history := []
var last_report := ""
var dry := false

func _ready():
	out = OS.get_environment("MOT_STUDIO_OUTPUT")
	if out.is_empty() or ProjectSettings.get_setting("application/config/custom_user_dir_name","") != "Truth Studio sandbox" or not ProjectSettings.get_setting("application/config/use_custom_user_dir",false):
		push_error("A playtest needs its isolated copy.")
		return
	data = JSON.parse_string(FileAccess.get_file_as_string("res://request.json"))
	dry = OS.has_environment("MOT_STUDIO_VERIFY")
	await get_tree().process_frame
	# Keep the console alive when the campaign restores a checkpoint or changes maps.
	get_tree().current_scene = null
	var layer := CanvasLayer.new()
	layer.layer = 120
	add_child(layer)
	overlay = RichTextLabel.new()
	layer.add_child(overlay)
	overlay.hide()
	overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.anchor_right = 0.54
	overlay.offset_left = 18
	overlay.offset_top = 18
	overlay.offset_bottom = -18
	overlay.selection_enabled = true
	var panel := StyleBoxFlat.new()
	panel.bg_color = Color(0.035,0.045,0.07,0.94)
	panel.set_content_margin_all(14)
	overlay.add_theme_stylebox_override("normal",panel)
	await launch()
	if dry:
		print("STUDIO SESSION DONE ",data.mode)
		get_tree().quit()

func split(key: String) -> Array:
	var result := []
	for value in str(data.get(key,"")).split(",",false):
		if value.strip_edges():
			result.append(value.strip_edges())
	return result

func setup():
	Campaign.reset()
	var party := [data.caster] if data.mode == "Skill" else split("party")
	Campaign.set_party(party,int(data.level))
	for key in split("flags"):
		Campaign.set_flag(key)
	if data.time != "":
		Campaign.set_clock(clampi(int(data.time),0,23))
	if data.weather:
		Campaign.set_weather(data.weather)
	for key in split("quest"):
		if QuestBook.quest(key):
			Campaign.begin_quest(key)
	for key in split("clues"):
		Campaign.find_clue(key)
	if not Campaign.party_order.is_empty():
		var leader: String = Campaign.party_order[0]
		for key in split("items"):
			if ItemDatabase.is_item(key):
				Campaign.give_item(leader,key)
		for key in split("equipment"):
			if EquipmentDefinition.named(key):
				Campaign.give_gear(key)
		if data.spells:
			Campaign.set_prepared(leader,split("spells"),[])
	if data.mode == "Skill" and SkillDatabase.skills.has(data.skill):
		Campaign.give_move(data.caster,data.skill)

func load_board(path):
	scene = load(path).instantiate()
	get_tree().root.add_child(scene)
	get_tree().current_scene = scene
	for i in 5:
		await get_tree().process_frame

func launch():
	busy = true
	setup()
	if data.mode == "Simulate":
		await simulate()
		return
	if data.mode in ["Encounter","Skill"]:
		await fight(0)
	else:
		Campaign.current_map = data.map
		await load_board("res://scenes/exploration.tscn")
		if is_instance_valid(scene) and scene is ExplorationScene:
			if data.at:
				var p := Vector2i(int(split("at")[0]),int(split("at")[1]))
				var place: Vector2 = scene._middle_of(p)
				if scene.is_walkable(place):
					scene.party.teleport(place)
				else:
					print("STUDIO start blocked · using map entry")
			if data.mode == "Dialogue":
				var manager = get_node("/root/DialogueManager")
				if not manager.got_dialogue.is_connected(record):
					manager.got_dialogue.connect(record)
				scene.begin_blocking_interaction()
				manager.dialogue_ended.connect(scene.end_blocking_interaction,CONNECT_ONE_SHOT)
				manager.show_dialogue_balloon_scene("res://ui/dialogue_balloon.tscn",load(data.talk),data.title)
			if data.mode == "Scout" and scene.scouting:
				scene.scouting.scout()
			await get_tree().process_frame
	busy = false
	inspect()

func record(line):
	if not visited.has(data.talk):
		visited[data.talk] = []
	if line.text not in visited[data.talk]:
		visited[data.talk].append(line.text)
	var f := FileAccess.open(out.path_join("truth_coverage.json"),FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(visited))

func fight(index: int):
	var source_encounter = load(data.fight)
	if not source_encounter is EncounterDefinition or not source_encounter.terrain_scene:
		print("STUDIO invalid encounter")
		return null
	var encounter: EncounterDefinition = source_encounter.duplicate(true)
	var kept: Array[SpawnDefinition] = []
	var party := false
	var enemy := false
	for source in encounter.spawns:
		if not source or source.combatant_key in split("omit"):
			continue
		var s: SpawnDefinition = source.duplicate(true)
		if data.mode == "Skill":
			if (s.side == 0 and party) or (s.side == 1 and enemy) or s.arrives_late():
				continue
			s.combatant_key = data.caster if s.side == 0 else data.target
			s.display_name = ""
			s.level = int(data.level)
		if s.combatant_key in split("surprise"):
			s.surprised = true
		for who in ["caster","target"]:
			var coords := split("spawn" if who == "caster" else "aim")
			if data[who] == s.combatant_key and coords.size() == 2:
				s.position = Vector2i(int(coords[0]),int(coords[1]))
		party = party or s.side == 0
		enemy = enemy or s.side == 1
		kept.append(s)
	if not party or not enemy:
		print("STUDIO requires spawns for both sides")
		return null
	encounter.spawns = kept
	encounter.skip_deployment = true
	encounter.set_meta("seed",int(data.get("seed",1))+index)
	Campaign.current_encounter = encounter
	await load_board("res://scenes/game.tscn")
	var combat = scene.get_node("VisualCombat")
	if combat.deployment_active:
		combat.finish_deployment()
	for unit in combat.combatants.duplicate():
		if unit.has("boss") and int(data.phase)>0:
			var phases: Array = unit.boss.phases_in_order()
			if not phases.is_empty():
				var phase = phases[mini(int(data.phase),phases.size())-1]
				unit.hp = maxi(1,int(combat.get_effective_stat(unit,"max_hp")*phase.at_health))
				combat._check_phases(unit)
	return combat

func metric(event,data_row):
	var name := ""
	var amount := 1
	match event:
		"action":
			name = str(data_row.who.name)+" · "+(data_row.skill.name if data_row.skill else "?")
		"damage":
			name = "Damage taken · "+str(data_row.target.name)
			amount = data_row.amount
		"heal":
			name = "Healing · "+str(data_row.who.name)
			amount = data_row.amount
		"gate": name = "Gate spent · "+str(data_row.who.name)
		"turn": name = "Turn · "+str(data_row.who.name)+" · "+str(data_row.outcome)
		"round": name = "Rounds"
		_: return
	totals[name] = totals.get(name,0)+amount

func simulate():
	# Use the game's offensive planner for the party. Enemy turns run normally.
	# Count unfinished runs separately. Never infer player difficulty.
	var wins := 0
	var losses := 0
	var elapsed := 0
	for i in int(data.runs):
		if i:
			setup()
		var combat = await fight(i)
		if not combat:
			print("STUDIO skipped remaining trials · invalid setup")
			break
		combat.metric.connect(metric)
		combat.reaction_prompt = null
		var count := 0
		var started := Time.get_ticks_msec()
		while is_instance_valid(combat) and not combat.combat_over and count < int(data.limit):
			if Time.get_ticks_msec()-started > 300000:
				break
			if not combat.controller.player_turn or combat.controller.action_locked:
				await get_tree().process_frame
				continue
			var who = combat.get_current_combatant()
			if who.is_empty() or not combat.plays_for_party(who):
				await get_tree().process_frame
				continue
			var keys: Array = combat.main_skills_of(who)
			var plan: Dictionary = combat.ai_plan_attack(who,keys,combat.controller.movement)
			if not await combat._ai_carry_out(who,plan,keys):
				totals["No planned action · "+who.name] = totals.get("No planned action · "+who.name,0)+1
			count += 1
			if is_instance_valid(combat) and not combat.combat_over:
				await combat.advance_turn()
			await get_tree().process_frame
		elapsed += count
		var outcome := "Unresolved"
		if is_instance_valid(combat):
			if combat.groups[0].is_empty():
				outcome = "Defeat"
				losses += 1
			elif combat.groups[1].is_empty():
				outcome = "Victory"
				wins += 1
		print("STUDIO trial ",i+1," · ",outcome," · ",count," player turns · ",totals)
		if is_instance_valid(scene):
			scene.queue_free()
		await get_tree().process_frame
	print("STUDIO planner trial · ",wins," wins · ",losses," losses · ",int(data.runs)-wins-losses," unresolved · ",float(elapsed)/maxi(1,int(data.runs))," player turns per requested trial")
	# Release the last trial before the engine tears down the renderer.
	Campaign.reset()
	await get_tree().process_frame
	await get_tree().process_frame
	if not dry:
		get_tree().quit()

func inspect():
	var lines := PackedStringArray(["TRUTH STUDIO   ·   F6 Report   F7 / F8 Checkpoint   F9 Hide   F10 Restart"])
	scene = get_tree().current_scene
	if not scene:
		return
	if scene is ExplorationScene and scene.party:
		var tile = scene._tile_of(scene.party_position())
		lines.append("%s   %s   ·   %s" % [Campaign.current_map,tile,Campaign.clock_text()])
		if scene.stealth:
			var watch = scene.stealth
			var opener: Dictionary = watch._opener
			var draft = watch.build_fight(data.mode == "Ambush preview")
			watch._opener = opener
			lines.append("Projected combat · "+watch.ambush_refusal())
			var standing: Array = watch._party_standing()
			var actual := {}
			for person in standing:
				actual[person.key] = person.tile
			for guard in watch.guards:
				if is_instance_valid(guard):
					actual[watch._id_of(guard)] = watch.tile_of(guard.global_position)
			for s in draft.spawns:
				var before = actual.get(s.get_meta("guard",s.combatant_key),s.position)
				var moved: String = "  ! moved from "+str(before) if before != s.position else ""
				lines.append("%s   %s   round %d   %s%s" % [s.combatant_key,s.position,s.arrives_on_round,"surprised" if s.surprised else "",moved])
			for guard in watch.guards:
				if not is_instance_valid(guard):
					continue
				lines.append("%s   ·   %s   ·   %s" % [guard.name,"out" if guard.knocked_out else "awake",watch.suspicion.get(guard,0)])
				for person in standing:
					if watch.can_perceive(guard,person) or watch.notices_walking(guard,person):
						lines.append("  %s · %s" % [person.key,"footsteps" if watch.notices_walking(guard,person) else "perceived"])
			lines.append("Last detection · "+watch.last_seen_key+" "+watch.last_cause)
	elif scene.has_node("VisualCombat"):
		var c = scene.get_node("VisualCombat")
		var order := []
		for i in c.turn_queue:
			if i >= 0 and i < c.combatants.size():
				order.append(c.combatants[i].name)
		lines.append("Seed %s   ·   %s" % [c.fight_seed," → ".join(order)])
		var danger = c.threat_map()
		lines.append("Threatened cells %d   ·   reactive %d" % [danger.threat.size(),danger.reaction.size()])
		var caster := {}
		var target := {}
		for unit in c.combatants:
			if unit.get("combatant_key") == data.caster:
				caster = unit
			if unit.get("combatant_key") == data.target:
				target = unit
			lines.append("%s   %s   HP %s   ·   %s" % [unit.name,unit.position,unit.hp,", ".join(c.active_passives(unit).map(func(p): return p.name))])
		var skill = SkillDatabase.skills.get(data.skill)
		if skill and caster and target:
			var why: String = c.refusal_for(caster,skill,target.position)
			if not c.can_afford_skill(caster,skill):
				why += " · cost unavailable"
			if not c.is_effectively_in_range(skill,caster.position,target.position,caster.movement_class,caster):
				why += " · outside effective reach"
			if skill.respects_blocking and not c.sees_tile(caster,target.position,target):
				why += " · sight obstructed"
			var impact: Array = c.get_impact_tiles(skill,caster.position,target.position,caster.movement_class,caster.size,caster)
			lines.append("%s   ·   %d impact cells   ·   %s" % [skill.name,impact.size(),why.trim_prefix(" · ") if why else "No refusal reported"])
			if skill.deals_damage:
				lines.append("Base %s   ·   before hit roll %s" % [c.base_skill_damage(caster,skill),c.skill_damage(caster,target,skill)])
			for effect in skill.all_effects():
				if effect.type == EffectDefinition.EffectType.HEAL:
					lines.append("Heal · " + str(c.heal_amount(caster,skill,effect)))
		if data.mode == "Skill":
				lines.append(load("res://ui/combat_ui.gd").details_of(skill,caster))
		if target and target.alive and not target.has("object"):
			var saved: int = c.rng.state
			var plan = c.ai_plan_attack(target,c.main_skills_of(target),c._whole_movement(target))
			c.rng.state = saved
			lines.append("Offensive candidate · "+str(plan))
	lines.append("FPS %d   ·   draw calls %d   ·   texture memory %.1f MiB" % [Engine.get_frames_per_second(),Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME),Performance.get_monitor(Performance.RENDER_TEXTURE_MEM_USED)/1048576.0])
	last_report = "\n".join(lines)
	print(last_report)
	overlay.text = last_report
	overlay.scroll_to_line(0)
	overlay.visible = true

func _input(event):
	if busy or not event is InputEventKey or not event.pressed or event.echo or event.keycode not in [KEY_F6,KEY_F7,KEY_F8,KEY_F9,KEY_F10]:
		return
	get_viewport().set_input_as_handled()
	scene = get_tree().current_scene
	match event.keycode:
		KEY_F6:
			inspect()
			var name := out.path_join("truth_bug_"+str(Time.get_unix_time_from_system()).replace(".","_"))
			var f := FileAccess.open(name+".txt",FileAccess.WRITE)
			if f:
				f.store_string(last_report+"\n"+str(Campaign.flags))
			if DisplayServer.get_name() != "headless":
				get_viewport().get_texture().get_image().save_png(name+".png")
			print("STUDIO report · ",name)
		KEY_F7:
			if scene is ExplorationScene:
				checkpoint = Campaign.snapshot(Campaign.current_map,scene.party_position())
				print("STUDIO exploration checkpoint saved")
		KEY_F8:
			if not checkpoint.is_empty():
				Campaign.restore(checkpoint.duplicate(true))
				overlay.hide()
		KEY_F9:
			if overlay.visible:
				overlay.hide()
			else:
				inspect()
		KEY_F10:
			busy = true
			if is_instance_valid(scene):
				scene.queue_free()
			await get_tree().process_frame
			await launch()
