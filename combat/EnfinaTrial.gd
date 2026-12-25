class_name EnfinaTrial extends RefCounted
## Opt-in December trial only. Slot count and action costs from the designer's brief.
## PROPOSAL names, copy, tuning, ordinary attack keys and unresolved defaults. No permanent skills.
const STAGE := "res://data/encounters/boss_erysichthon.tres"
const SLOTS := 5
const POINTS := 3
const RADIUS := 3
const COVER := 0.5
const SHARE := 0.25
const CONTEST := 10
const PART := 2.5
const DEFAULTS := ["coordinate", "destroy", "rally", "initiative", "keep"]
const ORDINARY := {"cyrus": ["rapier", "gun"], "alithia": ["sass_club"], "prometheus": ["fire_burst"]}
# Name, action, point cost, explanation, unranked ability modifier (zero for support).
const ROSTER := {
	"coordinate": ["Coordinated Strike", "Main", 1, "100% strike. Invite a willing ally to react with an ordinary attack on the same target.", 1.0],
	"exploit": ["Exploit an Opening", "Main", 1, "125% against a Studied enemy. Another ally’s next direct hit on them gains +50% Output Efficiency.", 1.25],
	"destroy": ["Destructive Strike", "Main", 1, "100% to a creature. 250% to a destructible object or body part. The host takes only 100%.", 1.0],
	"over": ["Overexertion", "Main", 1, "225% strike. Take 25% more damage until your next turn.", 2.25],
	"relentless": ["Relentless Assault", "Main", 2, "Three separate 75% strikes. Stop if the target or part is lost.", 0.75],
	"protect": ["Protective Strike", "Main", 1, "100% strike. Give one ally 50% Damage Mitigation against this enemy’s next hit before your next turn.", 1.0],
	"endure": ["Endure", "Secondary", 1, "50% Damage Mitigation until your next turn. Give up movement for the rest of this turn.", 0.0],
	"stand": ["Stand Behind Me", "Main", 2, "50% Damage Mitigation for allies when the line of attack crosses you, until your next turn.", 0.0],
	"rally": ["Rally", "Secondary", 1, "Take 25% of the next hit to each ally now within 3 tiles, until your next turn.", 0.0],
	"initiative": ["Take the Initiative", "Secondary", 2, "Move an ally’s next turn to immediately after yours. Their original slot is skipped.", 0.0],
	"count": ["Make It Count", "Secondary", 1, "Choose a Studied enemy. Add 10 to the party’s next contest against them before your next turn.", 0.0],
	"keep": ["Keep Fighting", "Reaction", 2, "When an ally within 3 tiles would fall, give them or another ally one action before the hit.", 0.0],
}

var battle: Combat
var run: Dictionary
var skills := {}
var busy := false
var moved := {}
var owes := {} # combatant index -> round of the vacated slot
var choices: Callable # deterministic test decisions, never installed by the game


static func in_grove() -> bool:
	return not Release.on() and Campaign.current_map.get_file().get_basename().to_lower() == "evergrove"


static func valid_loadout(keys: Array) -> bool:
	return keys.size() == SLOTS and keys.all(func(k): return k is String and ROSTER.has(k) and keys.count(k) == 1)


static func validated(value) -> Dictionary:
	if not value is Dictionary or not value.get("equipped") is Array or not valid_loadout(value.equipped):
		return {}
	return {"equipped": value.equipped.duplicate(), "points": clampi(int(value.get("points", 0)), 0, POINTS),
		"arena": bool(value.get("arena", false)), "editing": bool(value.get("editing", false))}


static func label(key: String) -> String:
	var spec: Array = ROSTER[key]
	return "%s · %s · %d %s" % [spec[0], spec[1], spec[2], "Point" if spec[2] == 1 else "Points"]


static func for_fight(combat: Combat):
	var state := Campaign.enfina_trial
	if Release.on() or state.is_empty() or combat.encounter == null:
		return null
	if state.arena:
		if Campaign.fight_file(combat.encounter) != STAGE:
			return null
	elif not in_grove():
		return null
	return load("res://combat/EnfinaTrial.gd").new(combat, state)


func _init(combat: Combat, state: Dictionary):
	battle = combat
	run = state
	run.editing = false
	for key in ROSTER:
		var spec: Array = ROSTER[key]
		if spec[4] <= 0:
			continue
		var skill: SkillDefinition = SkillDatabase.skills.greatsword_attack.duplicate()
		skill.ranks = []
		skill.name = spec[0]
		skill.description = spec[3]
		skill.ability_modifier = spec[4]
		skill.is_reactive = false
		skill.can_be_copied = false
		if key == "relentless":
			# Three independent blows. A missed or skipped component spends nothing.
			skill.tether_damage = Combat.Grove.MULTI_HIT / 3.0
		skill.set_meta("key", "trial_" + key)
		skills[key] = skill


func hero() -> Dictionary:
	for comb in battle.combatants:
		if comb.get("combatant_key") == "enfina" and party(comb):
			return comb
	return {}


func party(comb: Dictionary) -> bool:
	return comb.get("side", -1) == 0 and comb.get("alive", false) and not comb.has("object") \
		and not comb.has("summoner") and not comb.get("illusion", false) and not combat_inside(comb)


func combat_inside(comb: Dictionary) -> bool:
	return Combat.is_inside(comb)


func allies() -> Array:
	return battle.combatants.filter(func(c): return party(c) and c.get("combatant_key") != "enfina")


func close_to(a: Dictionary, b: Dictionary) -> bool:
	return not a.is_empty() and battle.rect_gap(battle.rect_of(a), battle.rect_of(b)) <= RADIUS


func say(words: String):
	battle.update_information.emit(words + "\n")


func cost(key: String) -> int:
	return ROSTER[key][2]


func reason(key: String) -> String:
	if not key in run.equipped:
		return "Not equipped"
	if run.points < cost(key):
		return "Not enough Points"
	var e := hero()
	if e.is_empty() or battle.combat_over or not is_same(e, battle.get_current_combatant()):
		return "Enfina’s turn only"
	if key == "keep":
		return "Offered when an ally would fall" if battle._can_react(e) else "Reaction unavailable"
	if battle.has_restriction(e, "skips_turn") or battle.has_restriction(e, "confuses") or battle.has_restriction(e, "turns_on_own_side"):
		return "Cannot act"
	if ROSTER[key][1] == "Secondary":
		if e.secondary_used_this_turn or battle.has_restriction(e, "prevents_secondary"):
			return "Secondary action unavailable"
	elif e.skill_used_this_turn or e.get("off_guard_turn", false):
		return "Main action unavailable"
	return ""


func _legal(user: Dictionary, target: Dictionary, skill: SkillDefinition, tile: Vector2i) -> bool:
	if not target.get("alive", false) or not battle.covers(target, tile) or combat_inside(target):
		return false
	if target.has("object") and (not target.object.breakable or (Combat.reinforced(target) and not battle.breaks_wall(user, skill))):
		return false
	if not battle.meets_level_for(user, skill) or not battle.can_afford_skill(user, skill) or battle.wasted_on(user, skill) != "":
		return false
	if battle.refusal_for(user, skill, tile) != "" or not battle._reaches_through_floors(user, target):
		return false
	if skill.respects_blocking and not battle.sees_tile(user, tile, target):
		return false
	return battle.targets_if_aimed(user, skill, tile).has(target)


func _hits(user: Dictionary, skill: SkillDefinition, target: Dictionary) -> Array:
	var hits := []
	var parts := []
	if not target.get("alive", false) or target.get("side") == user.side or target.get("illusion", false):
		return hits
	for tile in battle.tiles_of(target):
		if battle.distance_to(user, tile) > battle.effective_max_range(user, skill):
			continue
		var part := battle.part_struck_by(user, target, skill, tile)
		if parts.has(part) or (part >= 0 and battle.part_broken(target, part)) or not _legal(user, target, skill, tile):
			continue
		parts.append(part)
		hits.append({"target": target, "tile": tile, "part": part})
	return hits


func _ordinary(ally: Dictionary, t: Dictionary, part: int) -> Array:
	var found := []
	if not party(ally) or not battle._can_react(ally, t) or battle.hidden_from(ally, t):
		return found
	for key in ORDINARY.get(ally.combatant_key, []):
		if not key in ally.skill_list:
			continue
		var skill: SkillDefinition = SkillDatabase.skills[key]
		if battle._reaction_target(ally, skill, t, ally).is_empty():
			continue
		for hit in _hits(ally, skill, t):
			if hit.part == part or hit.part == -1:
				hit["key"] = key
				found.append(hit)
	return found


func _target_name(hit: Dictionary) -> String:
	var title: String = hit.target.name
	if hit.part >= 0:
		title += " / " + hit.target.parts[hit.part].name
	return title + " " + str(hit.tile)


func options(key: String) -> Array:
	var rows := []
	if reason(key) != "":
		return rows
	var e := hero()
	if key in ["rally", "stand", "endure"]:
		var names := []
		if key == "stand":
			for enemy in battle.combatants:
				if enemy.get("side") != 1 or not enemy.alive or enemy.has("object") or battle.hidden_from(e, enemy):
					continue
				for ally in allies():
					if behind(e, enemy, ally):
						names.append("%s → %s" % [enemy.name, ally.name])
		elif key == "rally":
			for ally in allies():
				if close_to(e, ally):
					names.append(ally.name)
			if names.is_empty():
				return []
		var covered := "" if key == "endure" else (", ".join(names) if not names.is_empty() else "Nobody covered yet")
		var preview := "" if covered.is_empty() else " · " + covered
		return [{"title": "Use " + ROSTER[key][0] + preview, "target": e, "tile": e.position, "covered": covered}]
	if key == "initiative":
		for ally in allies():
			var i := battle.combatants.find(ally)
			if not can_move(i):
				continue
			var r := battle.round_number + int(_slot_passed(i))
			rows.append({"title": "%s next · skip normal slot in round %d" % [ally.name, r], "target": ally, "tile": ally.position})
		return rows
	for t in battle.combatants:
		if t.get("side") != 1 or not t.alive or combat_inside(t) or battle.hidden_from(e, t):
			continue
		if key in ["count", "exploit"] and not t.get("studied", false):
			continue
		if key == "count":
			if not t.has("object") and not t.get("illusion", false):
				rows.append({"title": t.name + " " + str(t.position), "target": t, "tile": t.position})
			continue
		if t.has("object") and key != "destroy":
			continue
		var skill: SkillDefinition = skills[key]
		for hit in _hits(e, skill, t):
			var forecast := battle.predict_hit(e, t, skill)
			var amount := str(forecast.damage)
			if key == "destroy" and hit.part >= 0:
				amount += " HP · %d part" % part_damage(e, t, skill, 1.0)
			elif key == "relentless":
				amount += " × 3"
			hit["title"] = "%s · %s · %d%%" % [_target_name(hit), amount, forecast.hit_chance]
			if key in ["coordinate", "protect"]:
				for ally in allies():
					if key == "coordinate" and _ordinary(ally, t, hit.part).is_empty():
						continue
					var pair: Dictionary = hit.duplicate()
					pair["ally"] = ally
					pair.title += " · " + ally.name
					rows.append(pair)
			else:
				rows.append(hit)
	return rows

func _pick(actor: Dictionary, title: String, labels: Array, groups: Array = []) -> int:
	if labels.is_empty():
		return -1
	if choices.is_valid():
		return choices.call(title, labels)
	var result = await Net.decided(battle.player_of(actor), func():
		return await load("res://ui/technique_picker.gd").open(battle, title).choose(labels, [], groups))
	return result if result is int and result >= 0 and result < labels.size() else -1


# PROPOSAL targeting copy, forecast presentation and overlay geometry.
# Map each legal square back to a canonical row, keeping the existing network command.
var aiming := ""
var first := {}
var cells := {}
var hover := {}
var _redirect := {}


func begin(key: String):
	var c = battle.controller
	if busy or not c.player_turn or c.action_locked or not c.is_idle() or c.is_skill_selected() or battle.deployment_active:
		return
	var rows := options(key)
	if rows.is_empty():
		return
	aiming = key
	_targets(rows)
	c.begin_technique(self)


func _targets(rows: Array):
	cells.clear()
	hover = {}
	for row in rows:
		var t: Dictionary = row.target
		if not first.is_empty() and (first.target.id != t.id or first.tile != row.tile):
			continue
		var subject: Dictionary = row.ally if not first.is_empty() else t
		for tile in battle.tiles_of(subject):
			if cells.has(tile):
				continue
			if first.is_empty() and row.has("part") and tile != row.tile:
				var skill: SkillDefinition = skills[aiming]
				if battle.distance_to(hero(), tile) > battle.effective_max_range(hero(), skill) or battle.part_struck_by(hero(), t, skill, tile) != row.part or not _legal(hero(), t, skill, tile):
					continue
			cells[tile] = row


func subject_of(row: Dictionary) -> Dictionary:
	return row.target if first.is_empty() else row.ally


func face_tile(comb: Dictionary) -> Vector2i:
	for tile in cells:
		if subject_of(cells[tile]).id == comb.get("id", -1):
			return tile
	return Combat.NO_AREA


func back_step() -> bool:
	if first.is_empty():
		return false
	first = {}
	_targets(options(aiming))
	if cells.is_empty():
		return false
	battle.controller.technique_step()
	return true


func clear_aim():
	aiming = ""
	first = {}
	cells.clear()
	hover = {}


func select(tile: Vector2i) -> bool:
	var c = battle.controller
	if busy or not cells.has(tile) or not c.player_turn or c.action_locked or c.a_menu_is_over_the_map():
		return false
	var row: Dictionary = cells[tile]
	if row.has("ally") and first.is_empty():
		first = row
		_targets(options(aiming))
		if cells.is_empty():
			c.cancel_skill_selection(true)
			return false
		c.technique_step()
		return true
	var args := [aiming, row.target.id, row.tile, row.get("ally", {}).get("id", -1)]
	c.cancel_skill_selection(true, true)
	Net.fight_move(battle, "technique", args)
	perform(args[0], args[1], args[2], args[3])
	return true


func preview(tile: Vector2i):
	hover = cells.get(tile, {})
	battle.game_ui.technique_hint()
	battle.controller.queue_redraw()


func initiative_forecast(t: Dictionary) -> String:
	var i := battle.combatants.find(t)
	var before := "Round %d · slot %d" % [battle.round_number + int(_slot_passed(i)), battle.turn_queue.find(i) + 1]
	return "%s   %s     →     Enfina → %s next · original slot skipped" % [t.name, before, t.name]


func destruction_forecast(row: Dictionary, hit: Dictionary) -> String:
	var t: Dictionary = row.target
	var skill: SkillDefinition = skills.destroy
	var absorbed := mini(hit.damage, t.get("temp_hp", 0))
	var loss := maxi(0, hit.damage - absorbed)
	var words := "HP %d → ≈%d on hit" % [t.hp, maxi(0, t.hp - loss)]
	if absorbed > 0:
		words += " · %d temporary HP" % absorbed
	if row.part >= 0:
		var hp: int = t.parts_hp[row.part]
		var left := maxi(0, hp - part_damage(hero(), t, skill, 1.0))
		words += " · Part %d → %d" % [hp, left]
		if left == 0 and loss < t.hp:
			var part: BodyPartDefinition = t.parts[row.part]
			var gain := 0.0
			if part.when_broken == BodyPartDefinition.Broken.GIVES_BACK:
				words += " · Rupture"
				gain = battle.belly_stagger(t, battle.belly_fed(t))
			elif part.when_broken == BodyPartDefinition.Broken.STAGGERED and t.has("stagger_max"):
				gain = part.stagger
			if gain > 0:
				words += " · +%d Stagger" % roundi(battle.stagger_from(t, gain))
	return words


func marks() -> Dictionary:
	var result := {}
	for row in cells.values():
		var id: int = subject_of(row).id
		result[id] = 2 if not hover.is_empty() and id == subject_of(hover).id else 1
	return result


func redirected(ally: Dictionary):
	_redirect = ally
	battle.controller.queue_redraw()
	await battle.get_tree().create_timer(0.65).timeout
	if is_instance_valid(battle) and battle.still_running() and is_same(_redirect, ally):
		_redirect = {}
		battle.controller.queue_redraw()


func protection_text(ally: Dictionary) -> String:
	var e := hero()
	if e.is_empty() or not party(ally):
		return ""
	var lines := []
	if ally.has("trial_rally"):
		lines.append("Rally · " + ROSTER.rally[3])
	if e.has("trial_stand") or ally.has("trial_protect"):
		for source in battle.combatants:
			if source.get("side") != 1 or not source.alive or source.has("object") or battle.hidden_from(e, source):
				continue
			if ally.get("trial_protect", -1) == source.id:
				lines.append("Protective Strike · " + source.name)
			if e.has("trial_stand") and behind(e, source, ally):
				lines.append("Stand Behind Me · " + source.name)
	return "\n".join(lines)


func draw_cover(c):
	var e := hero()
	if e.is_empty() or battle.combat_over:
		return
	if aiming == "" and _redirect.is_empty() and not e.has("trial_stand") and not battle.combatants.any(func(v): return v.has("trial_protect") or v.has("trial_rally")):
		return
	var blue := Color("87ddeb")
	var gold := Color("ffd686")
	if aiming == "rally":
		var area := []
		for x in range(-RADIUS, RADIUS + 1):
			for y in range(-RADIUS, RADIUS + 1):
				var tile: Vector2i = e.position + Vector2i(x, y)
				if c.is_on_map(tile) and battle.rect_gap(battle.rect_of(e), Rect2i(tile, Vector2i.ONE)) <= RADIUS:
					area.append(tile)
		c._draw_area(area, Color(blue, 0.13), blue, 2.0)
	for ally in allies():
		var shield: bool = ally.has("trial_rally") or (aiming == "rally" and close_to(e, ally))
		var at: Vector2 = c.tile_map.map_to_local(ally.position)
		if is_same(ally, _redirect):
			c.draw_line(at, c.tile_map.map_to_local(e.position), gold, 8.0, true)
		if not first.is_empty() and not hover.is_empty() and hover.ally.id == ally.id:
			c.draw_dashed_line(at, c.tile_map.map_to_local(first.tile), gold, 4.0)
			shield = shield or aiming == "protect"
		if ally.has("trial_protect") or e.has("trial_stand") or aiming == "stand":
			for source in battle.combatants:
				if source.get("side") != 1 or not source.alive or source.has("object") or battle.hidden_from(e, source):
					continue
				var covered: bool = (aiming == "stand" or e.has("trial_stand")) and behind(e, source, ally)
				if covered or ally.get("trial_protect", -1) == source.id:
					var start: Vector2i = battle.nearest_tile_of(source, ally.position)
					c.draw_dashed_line(c.tile_map.map_to_local(start), at, blue, 4.0)
					shield = true
		if shield:
			var p := at + Vector2(0.34, -0.3) * Grid.TILE_SIZE
			var outline := PackedVector2Array()
			for v in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 0.3), Vector2(0, 1.2), Vector2(-1, 0.3), Vector2(-1, -1)]:
				outline.append(p + v * Grid.TILE_SIZE * 0.14)
			c.draw_colored_polygon(outline.slice(0, 5), Color("173951"))
			c.draw_polyline(outline, blue, 3.0, true)


func perform(key: String, id: int, tile: Vector2i, ally_id := -1) -> bool:
	if busy or not battle.still_running() or battle.deployment_active or reason(key) != "":
		return false
	for row in options(key):
		if row.target.id != id or row.tile != tile or row.get("ally", {}).get("id", -1) != ally_id:
			continue
		busy = true
		var e := hero()
		var secondary: bool = ROSTER[key][1] == "Secondary"
		run.points -= cost(key)
		say("%s · %d Points left" % [ROSTER[key][0], run.points])
		if secondary:
			e.secondary_used_this_turn = true
		else:
			e.skill_used_this_turn = true
		if skills.has(key):
			battle.aim_choice = id
			await battle._use_skill("trial_" + key, e, tile, false, false, Combat.NO_AREA, false, row)
			await battle._lunge_if_due()
			battle._end_the_frame()
		else:
			match key:
				"initiative": move_turn(battle.combatants.find(row.target))
				"count": row.target["trial_count"] = true
				"stand": e["trial_stand"] = true
				"endure":
					e["trial_endure"] = true
					battle.controller.movement = 0
				"rally":
					for ally in allies():
						if close_to(e, ally):
							ally["trial_rally"] = true
			battle._metric("action", {"who": e, "skill": support(key), "secondary": secondary, "landing": false})
		if not battle.still_running() or battle.combat_over:
			return true
		battle.controller.settle_undo_point()
		battle.controller.update_points_weight()
		busy = false
		battle.game_ui.refresh_action_buttons()
		if is_same(e, battle.get_current_combatant()) and (not e.alive or (not battle.can_still_walk(e) and not battle.has_action_left(e))):
			await battle.advance_turn()
		return true
	return false


func support(key: String) -> SkillDefinition:
	var skill := SkillDefinition.new()
	skill.name = ROSTER[key][0]
	skill.deals_damage = false
	skill.is_secondary = ROSTER[key][1] == "Secondary"
	return skill


func struck(key: String, row: Dictionary, target: Dictionary):
	if not is_same(row.target, target):
		return
	match key:
		"exploit": target["trial_open"] = true
		"protect": row.ally["trial_protect"] = target.id


func coordinate(row: Dictionary):
	var ally: Dictionary = row.ally
	var hits := _ordinary(ally, row.target, row.part)
	if hits.is_empty():
		return
	var labels := hits.map(func(h):
		var skill: SkillDefinition = SkillDatabase.skills[h.key]
		return "%s · %s · %s" % [skill.name, _target_name(h), ReactionPrompt.forecast(battle, ally, h.target, skill)])
	var title := "Coordinated Strike · %s → %s\n%s · Back to decline" % [ReactionPrompt.health(ally), ReactionPrompt.health(row.target), ReactionPrompt.cost_line(battle, ally, row.target)]
	if ally.has("readied") and not battle.reaction_is_free(ally, row.target) and _last_reaction(ally):
		title += " Give up " + SkillDatabase.skills[ally.readied.skill].name + " if the reaction is spent."
	var pick := await _pick(ally, title, labels)
	if pick < 0 or not battle.still_running():
		return
	var h: Dictionary = hits[pick]
	if _ordinary(ally, row.target, row.part).any(func(v): return v.key == h.key and v.tile == h.tile):
		await battle.use_reactive_skill(h.key, ally, row.target, h.tile, ROSTER.coordinate[0], h.tile)
		if ally.reaction_used:
			battle.drop_readied(ally, ROSTER.coordinate[0])


func still_legal(e: Dictionary, row: Dictionary) -> bool:
	var t: Dictionary = row.target
	return e.alive and t.alive and not battle.combat_over and not battle.has_restriction(e, "skips_turn") \
		and _legal(e, t, skills.relentless, row.tile) and battle.part_struck_by(e, t, skills.relentless, row.tile) == row.part \
		and (row.part < 0 or not battle.part_broken(t, row.part))


func part_damage(e: Dictionary, target: Dictionary, skill: SkillDefinition, power: float) -> int:
	var element := battle.effective_damage_type(e, skill.damage_type)
	return battle.resisted_damage(target, element, battle.skill_damage(e, target, skill, power * PART, element))


func can_move(index: int) -> bool:
	return index >= 0 and index in battle.turn_queue and not owes.has(index) and moved.is_empty() \
		and battle.combatants[index].get("turns_per_round", 1) == 1


# A stunned ally spent their slot without reaching the ordinary end-turn hook.
func _slot_passed(index: int) -> bool:
	return battle.combatants[index].turn_taken or battle.turn_queue.find(index) < battle.turn


func move_turn(index: int):
	var ally: Dictionary = battle.combatants[index]
	var borrowed := _slot_passed(index)
	moved = {"index": index, "round": battle.round_number, "after": battle.current_combatant, "borrowed": borrowed}
	if borrowed:
		owes[index] = battle.round_number + 1
	apply_order()
	say("%s next · skip normal slot in round %d" % [ally.name, battle.round_number + int(borrowed)])
	battle.update_turn_queue.emit(battle.combatants, battle.turn_queue)


# Reapply after a rebuild. The canonical initiative list is never edited.
func apply_order():
	var q: Array = battle.turn_queue
	for i in owes.keys():
		if owes[i] < battle.round_number:
			owes.erase(i)
		elif owes[i] == battle.round_number:
			q.erase(i)
	if moved.is_empty():
		return
	if moved.round != battle.round_number:
		moved.clear()
		return
	var i: int = moved.index
	if q.has(i) and (not moved.borrowed or q.count(i) > 1):
		q.remove_at(q.rfind(i))
	var at := q.find(moved.after)
	if at >= 0:
		q.insert(at + 1, i)


func next_round():
	if moved.is_empty() and owes.is_empty():
		return
	battle._spread_turn_queue()
	for i in owes:
		if owes[i] == battle.round_number:
			say("%s already took this turn · returns in round %d" % [battle.combatants[i].name, battle.round_number + 1])
	battle.update_turn_queue.emit(battle.combatants, battle.turn_queue)


func begin_turn(comb: Dictionary):
	if comb.get("combatant_key") != "enfina":
		return
	for t in battle.combatants:
		for key in ["trial_over", "trial_endure", "trial_stand", "trial_rally", "trial_protect", "trial_count"]:
			t.erase(key)


func behind(e: Dictionary, source: Dictionary, ally: Dictionary) -> bool:
	if e.is_empty() or is_same(e, ally) or not source.has("position") or not party(ally) or source.get("side") == 0:
		return false
	var start := battle.nearest_tile_of(source, ally.position)
	var end := battle.nearest_tile_of(ally, start)
	for tile in Combat._real_line(start, end):
		if Combat.covers(ally, tile):
			break
		if Combat.covers(e, tile):
			return true
	return false


func opens(a: Dictionary, t: Dictionary, skill: SkillDefinition) -> bool:
	return t.has("trial_open") and a.get("side") == 0 and a.get("combatant_key") != "enfina" and skill != null and skill.deals_damage


func contest(a: Dictionary, t: Dictionary) -> int:
	return CONTEST if a.get("side") == 0 and t.has("trial_count") else 0


func mitigation(a: Dictionary, t: Dictionary, skill: SkillDefinition) -> float:
	if skill == null or not skill.deals_damage or not t.has("position"):
		return 0.0
	var change := 0.0
	if t.get("trial_protect", -1) == a.get("id", -2):
		change += COVER
	var e := hero()
	if e.has("trial_stand") and not skill.whole_field and behind(e, a, t):
		change += COVER
	return change

# Delay only the lethal HP change. Fall, shields, tether, metrics and death all use lose_hp exactly once.
# This is after Fallen Friend, sharing and Last Wall. Only one intervention can be in flight.
var pending: Array = []
var intervening := false
var finishing := false
var settling := false
signal resolved


func eligible(t: Dictionary) -> bool:
	var e := hero()
	return "keep" in run.equipped and run.points >= cost("keep") and party(t) and t.get("combatant_key") != "enfina" \
		and close_to(e, t) and battle._can_react(e)


func reserve(t: Dictionary, amount: int, element: int, by: Dictionary, lingering: String, tether_points := Combat.Grove.ORDINARY_HIT) -> bool:
	if intervening or settling or amount <= 0 or t.hp <= 0 or amount < t.hp + t.get("temp_hp", 0):
		return false
	if not eligible(t):
		return false
	pending.append([t, amount, element, by, lingering, tether_points])
	# Arena hazards and movement can deal damage outside a skill or turn coroutine.
	if pending.size() == 1:
		flush.call_deferred()
	return true


func last_actions(t: Dictionary) -> Array:
	var rows := []
	for actor in allies():
		if battle.has_restriction(actor, "skips_turn") or battle.has_restriction(actor, "turns_on_own_side") or battle.has_restriction(actor, "confuses"):
			continue
		var available: Array = battle.main_skills_of(actor) + battle.secondary_skills_of(actor) + battle.spell_skills_of(actor) + battle.items_of(actor)
		var seen := {}
		for key in available:
			if seen.has(key):
				continue
			seen[key] = true
			var skill: SkillDefinition = SkillDatabase.skills.get(key)
			if skill == null or skill.reaction_only or skill.whole_turn or skill.declared or skill.charges_through or skill.throws \
				or skill.teleports != SkillDefinition.TeleportWho.NOBODY or skill.placed_in_reach or skill.beckons or skill.targets_fallen \
				or skill.chooses_gate or skill.kills_caster or skill.whole_field or skill is GateNadeDefinition:
				continue
			var secondary: bool = skill.is_secondary or (skill is ItemDefinition and battle.items_as_secondary(actor))
			if secondary and battle.has_restriction(actor, "prevents_secondary"):
				continue
			if not secondary and actor.get("off_guard_turn", false):
				continue
			# Direct attacks, healing and Catalyst. No ground targeting, second destination or movement.
			# One choice must describe the entire action, with no second prompt
			# or voluntary movement. Include blasts centred on a legal combatant.
			if battle.draws(skill) or battle.loots(skill) or battle.moves_zone(skill) or battle.commands(skill) or battle._hacks(skill) or battle._interacts(skill):
				continue
			if skill.targets_ally:
				for patient in [t, actor, hero()] + allies():
					if patient.is_empty() or not _legal(actor, patient, skill, patient.position):
						continue
					if rows.any(func(r): return is_same(r.actor, actor) and r.key == key and is_same(r.target, patient)):
						continue
					var row := _last_row(actor, key, {"target": patient, "tile": patient.position, "part": -1}, secondary)
					if is_same(patient, t) and skill.all_effects().any(func(effect): return effect != null and effect.type == EffectDefinition.EffectType.HEAL):
						rows.push_front(row)
					else:
						rows.append(row)
			else:
				for target in battle.combatants:
					for hit in _hits(actor, skill, target):
						rows.append(_last_row(actor, key, hit, secondary))
	return rows


func _last_row(actor: Dictionary, key: String, hit: Dictionary, secondary: bool) -> Dictionary:
	var skill: SkillDefinition = SkillDatabase.skills[key]
	var forecast := battle.predict_hit(actor, hit.target, skill)
	var title := "%s · %s → %s" % [actor.name, skill.name, _target_name(hit)]
	if forecast.heal > 0:
		title += " · +%d HP" % forecast.heal
	elif forecast.deals_damage:
		title += " · %d damage · %d%%" % [forecast.damage, forecast.hit_chance]
	title += " · " + ("Secondary" if secondary else "Main")
	if skill.spell_slot_level > 0:
		title += " · " + FieldGuide.payment(battle, actor, skill)
	if skill is ItemDefinition and skill.consumed_on_use:
		title += " · 1 free use" if battle.free_items_of(actor).has(key) else " · 1 item"
	return {"actor": actor, "key": key, "title": title, "tile": hit.tile, "target": hit.target, "secondary": secondary, "heal": forecast.heal}


func _last_reaction(actor: Dictionary) -> bool:
	return int(actor.get("reactions_spent", 0)) + 1 >= int(actor.get("reactions_per_round", 1))


func _intervene(t: Dictionary, amount: int):
	var e := hero()
	var rows := last_actions(t)
	var title := "Enfina · Keep Fighting · %s faces %d damage\n%d → %d Points · %s · Back to decline" % [ReactionPrompt.health(t), amount, run.points, run.points - cost("keep"), ReactionPrompt.cost_line(battle, e, t)]
	if e.has("readied") and not battle.reaction_is_free(e, t) and _last_reaction(e):
		title += " · Give up " + SkillDatabase.skills[e.readied.skill].name
	# Keep healing choices first within each actor. Group order is stable across peers.
	var grouped := []
	var actors := []
	for r in rows:
		if not actors.has(r.actor.id):
			actors.append(r.actor.id)
			grouped.append_array(rows.filter(func(v): return v.actor.id == r.actor.id))
		if is_same(r.target, t) and r.heal > 0:
			var after := mini(battle.get_effective_stat(t, "max_hp"), t.hp + r.heal) + int(t.get("temp_hp", 0)) - amount
			r.title += " · After hit ≈ %d HP" % after if after > 0 else " · Heal alone may not save them"
	rows = grouped
	var pick := await _pick(e, title, rows.map(func(r): return r.title), rows.map(func(r): return ReactionPrompt.health(r.actor)))
	if pick < 0 or not battle.still_running() or not eligible(t):
		return
	var row: Dictionary = rows[pick]
	var actor: Dictionary = row.actor
	if not is_same(actor, e) and battle.player_of(actor) != battle.player_of(e):
		if await _pick(actor, title, [row.title]) < 0:
			return
	if not battle.still_running() or not eligible(t) or not party(actor) or not _legal(actor, row.target, SkillDatabase.skills[row.key], row.tile):
		return
	run.points -= cost("keep")
	battle._spend_the_reaction(e, t)
	if e.reaction_used:
		battle.drop_readied(e, ROSTER.keep[0])
	say(row.title)
	var saved := [actor.skill_used_this_turn, actor.secondary_used_this_turn, battle.controller.movement,
		battle.aim_choice, battle._aimed_tile, battle._dealt_now, battle._landing_at, battle._grazing, battle._casting_skill, battle._casting_gate, battle._wall_ends_at, battle._off_the_ground]
	battle.aim_choice = row.target.id
	await battle._use_skill(row.key, actor, row.tile, false, row.secondary, Combat.NO_AREA, false)
	if not battle.still_running():
		return
	actor.skill_used_this_turn = saved[0]
	actor.secondary_used_this_turn = saved[1]
	battle.controller.movement = saved[2]
	battle.aim_choice = saved[3]
	battle._aimed_tile = saved[4]
	battle._dealt_now = saved[5]
	battle._landing_at = saved[6]
	battle._grazing = saved[7]
	battle._casting_skill = saved[8]
	battle._casting_gate = saved[9]
	battle._wall_ends_at = saved[10]
	battle._off_the_ground = saved[11]


func flush():
	if intervening or pending.is_empty() or not is_instance_valid(battle) or not battle.still_running():
		return
	intervening = true
	var locked: bool = battle.controller.action_locked
	battle.controller.action_locked = true
	while not pending.is_empty():
		var hit: Array = pending.pop_front()
		var t: Dictionary = hit[0]
		if eligible(t):
			await _intervene(t, hit[1])
		if not is_instance_valid(battle) or not battle.still_running():
			return
		if t.alive:
			settling = true
			battle.lose_hp(t, hit[1], hit[2], hit[3], hit[4], hit[5])
			settling = false
			if t.hp <= 0 and t.alive:
				battle.combatant_die(t)
				if hit[3].has("id"):
					battle._after_felling(hit[3], t)
			battle.update_combatants.emit(battle.combatants)
	intervening = false
	battle.controller.action_locked = locked
	if finishing:
		finishing = false
		battle.combat_finish()
	resolved.emit()
