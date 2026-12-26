extends RefCounted
## Opt-in map actions. Selection is local. The host checks the actor, move,
## target, area and payment before replacing an older tether.
const Grove = preload("res://campaign/Evergrove.gd")

static func on_party(scene, owner: String, key: String):
	var picker = load("res://ui/technique_picker.gd")
	var skill: SkillDefinition = SkillDatabase.skills[key]
	var options := Campaign.living_party()
	var reasons := []
	for who in options:
		reasons.append("" if OutsideMoves.in_reach(scene, owner, skill, OutsideMoves.member_tile(scene,who)) else "Out of reach")
	var chosen: int = await picker.open(scene,skill.name).choose(options.map(func(k): return Campaign.display_name_of(k)),reasons)
	if chosen < 0 or not is_instance_valid(scene):
		return
	var element := Damage.Type.FIRE
	if key == "elemental_ward":
		var choice: int = await picker.open(scene,skill.name).choose(Combat.BASE_ELEMENTS.map(func(e): return Damage.type_name(e)))
		if choice < 0 or not is_instance_valid(scene):
			return
		element = Combat.BASE_ELEMENTS[choice]
	var args := [owner,key,options[chosen],element]
	if Net.follows():
		Net.do_on_host("grove",args)
	else:
		party_cast(scene, owner,key,options[chosen],element)

static func party_cast(scene, owner: String, key: String, target: String, element: int) -> bool:
	if Net.follows() or key not in Grove.ALLY or element not in Combat.BASE_ELEMENTS:
		return false
	if not Campaign.living_party().has(target) or not OutsideMoves.moves_of(owner).has(key):
		return false
	var skill: SkillDefinition = SkillDatabase.skills[key]
	if not OutsideMoves.in_reach(scene,owner,skill,OutsideMoves.member_tile(scene,target)) or OutsideMoves.refusal(scene,owner,key) != "":
		return false
	var paid := OutsideMoves.pay(owner,skill)
	if paid.is_empty():
		return false
	var item := Grove.map_bar(key,owner,target)
	item.paid = paid
	item.entry = {"stat": Damage.resistance_key(element) if key == "elemental_ward" else "size",
		"amount":50 if key == "elemental_ward" else -1, "op":"add", "duration":Combat.HELD_BY_TETHER,
		"held_by_tether":true, "source_name":Campaign.display_name_of(owner), "spell_gate":skill.spell_slot_level}
	refresh(scene)
	Net.send_now()
	return true

static func place(scene, owner: String, key: String, tile: Vector2i, end: Vector2i) -> bool:
	if Net.follows() or key not in Grove.AIM or key not in OutsideMoves.moves_of(owner):
		return false
	var skill: SkillDefinition = SkillDatabase.skills[key]
	if not OutsideMoves.in_reach(scene,owner,skill,tile) or OutsideMoves.refusal(scene,owner,key) != "":
		return false
	var tiles := Grove.diamond(tile,skill.aoe_radius)
	var target := ""
	if key == "daylight":
		for who in Campaign.living_party():
			if OutsideMoves.member_tile(scene,who) == tile:
				target = who
				break
	if key == "wall_of_stone":
		if end not in Combat.wall_ends_from(skill.effects[0],tile):
			return false
		tiles = Combat.wall_line(skill.effects[0],tile,end)
	if key in ["wall_of_stone","kindled_hound"]:
		for at in tiles:
			if not scene.is_walkable(scene._middle_of(at)) or Campaign.living_party().any(func(k): return OutsideMoves.member_tile(scene,k) == at):
				return false
			if scene.stealth != null and scene.stealth.guards.any(func(g): return is_instance_valid(g) and scene._tile_of(g.global_position) == at):
				return false
	var paid := OutsideMoves.pay(owner,skill)
	if paid.is_empty():
		return false
	var item := Grove.map_bar(key,owner,target)
	item.paid = paid
	item.centre = tile
	item["fresh"] = true
	item.tiles = tiles
	item.parts = []
	if key == "wall_of_stone":
		var hp: int = 15 + 2 * OutsideMoves._entry_of(owner).stats.intellect
		for at in tiles:
			item.parts.append({"tile":at,"hp":hp,"max_hp":hp})
	elif key == "kindled_hound":
		item.target = owner
		item.parts.append({"tile":tile})
		if scene.stealth != null:
			scene.stealth.make_noise(scene._middle_of(tile),OutsideMoves.LURE_TILES,true)
	refresh(scene)
	notice(scene, true)
	item.erase("fresh")
	Net.send_now()
	return true

# --- What lasts by its seconds alone ---
# The time left of the party's hurry and flight, of a flare, of a lure or a double, and of cover where there was none is their record's
# (Evergrove "lasting"). This keeps the map in step with it, on either machine: put there as it begins and as a map opens with some of it
# left, without a sound the second time, and taken away as its time is up.
static func in_step(scene):
	scene.hurry_for(Grove.left_of("hurry"))
	scene.fly_for(Grove.left_of("fly"))
	var here := {}
	for item in Grove.records():
		if item.get("does", "") not in Grove.LEFT_HERE:
			continue
		if item.map != Campaign.current_map:
			item.erase("kept")
			continue
		if item.clock != "map":
			continue
		here[item.uid] = true
		if not is_instance_valid(scene.left_here.get(item.uid)):
			lay(scene, item)
		# The host's to say: a body in it holds the cover there past its time.
		if item.does == "cover" and not Net.follows():
			if scene.left_here[item.uid].is_free():
				item.erase("kept")
			else:
				item["kept"] = true
	for uid in scene.left_here.keys():
		if not here.has(uid):
			take_up(scene, uid)

static func lay(scene, item: Dictionary):
	var node: Node2D = null
	match item.does:
		"flare":
			node = LightSource.new()
			node.bright_tiles = 5.0
			node.dim_tiles = 10.0
			node.colour = Color(1.0, 0.96, 0.85)
			node.flickers = false
			node.shows_flame = false
			scene.get_node(ExplorationScene.MAP_NODE).add_child(node)
		"lure":
			node = OutsideMoves.Decoy.new()
			scene.add_child(node)
		"cover":
			node = HidingSpot.new()
			# The same name each time the map is opened, for a body in it to be put back (StealthWatch._restore).
			node.name = "Cover%d" % item.uid
			scene.get_node(ExplorationScene.MAP_NODE).add_child(node)
			if scene.stealth != null:
				scene.stealth.spot_laid(node)
	node.global_position = item.at
	scene.left_here[item.uid] = node
	if item.does == "flare":
		scene.relit_for_a_flare()

static func take_up(scene, uid: int):
	var node = scene.left_here[uid]
	scene.left_here.erase(uid)
	if not is_instance_valid(node):
		return
	if node is LightSource:
		node.get_parent().remove_child(node)
		scene.relit_for_a_flare()
	elif node is HidingSpot and scene.stealth != null:
		scene.stealth.spot_fades(node)
	node.queue_free()

static func local_items() -> Array:
	return Grove.records().filter(func(item): return item.has("bar") and item.clock == "map" and (item.target != "" or item.map == Campaign.current_map))

static func lights(scene, view):
	var areas := local_items()
	for key in ["light_void","daylight"]:
		for item in areas:
			if item.skill != key:
				continue
			var bright: bool = key == "daylight"
			if item.target != "":
				item.centre = OutsideMoves.member_tile(scene,item.target)
				item.tiles = Grove.diamond(item.centre,SkillDatabase.skills[key].aoe_radius)
			if not bright:
				item["base"] = view.level_at(item.centre)
			for tile in item.tiles:
				view.levels[tile] = Light.Level.BRIGHT if bright else Light.Level.DARK
				view.amounts[tile] = 1.0 if bright else 0.0
				if not bright:
					view.glow.erase(tile)
			view.varies = true

static func notice(scene, witnessed: bool):
	var watch = scene.stealth
	if watch == null or Net.follows():
		return
	for item in local_items():
		if item.skill not in ["light_void","wall_of_stone"]:
			continue
		var wall: bool = item.skill == "wall_of_stone"
		if not wall and not suspicious(item.get("base",Light.Level.DARK),witnessed and item.get("fresh",false)):
			continue
		if not item.has("noticed"):
			item.noticed = []
		for guard in watch.guards:
			if not is_instance_valid(guard) or not guard.moves() or guard.knocked_out or guard.sees_nothing() or guard.kind in [Guard.Kind.SENSOR,Guard.Kind.DOG]:
				continue
			var id := str(guard.get_path())
			if item.noticed.has(id):
				continue
			watch._refresh_seen(guard)
			var seen: Dictionary = watch._seen.get(guard,{})
			var from: Vector2i = scene._tile_of(guard.global_position)
			var edge := Vector2i.ZERO
			var best := INF
			for tile in item.tiles:
				if not seen.has(tile) or (not wall and scene.light.level_at(tile) != Light.Level.DARK):
					continue
				for d in [Vector2i.LEFT,Vector2i.RIGHT,Vector2i.UP,Vector2i.DOWN]:
					var near: Vector2i = tile + d
					if not item.tiles.has(near) and scene.is_walkable(scene._middle_of(near)) and from.distance_squared_to(near) < best:
						best = from.distance_squared_to(near)
						edge = near
			if best < INF:
				item.noticed.append(id)
				if wall:
					watch.raise_alert(watch.ALERT_PER_INVESTIGATION)
				guard.investigate(scene._middle_of(edge))

static func suspicious(base: int, witnessed: bool) -> bool:
	return base == Light.Level.BRIGHT or (base == Light.Level.DIM and witnessed)

static func refresh(scene):
	var walls := {}
	var signature := []
	var small := []
	for item in local_items():
		signature.append(item.uid)
		if item.skill == "shrink":
			small.append(item.target)
		if item.skill == "daylight" and item.target != "":
			signature.append(OutsideMoves.member_tile(scene,item.target))
		if item.skill == "wall_of_stone":
			for part in item.parts:
				walls[part.tile] = part.hp
				signature.append([part.tile,part.hp])
	# Small until out of the gap they are in. As a map opens, whoever stands in one is: the tether went in a fight meanwhile.
	var were: Array = scene.grove_small if scene.has_meta("grove_refreshed") else Campaign.living_party()
	scene.set_meta("grove_refreshed", true)
	for who in were:
		if not small.has(who) and scene.is_small_gap(OutsideMoves.member_tile(scene,who)):
			small.append(who)
	if scene.grove_small != small:
		scene.grove_small = small
		scene._draw_the_party_shrunk(not small.is_empty())
	if scene.grove_signature == signature:
		return
	scene.grove_signature = signature
	var sight = scene.map_sight()
	var changed: Array = scene.grove_walls.keys()
	for tile in scene.grove_walls:
		if not walls.has(tile):
			scene.set_tile_shut(tile,false)
			sight.set_shut(tile,false)
	for child in scene.get_children():
		if child.has_meta("grove_section"):
			child.queue_free()
	for tile in walls:
		scene.set_tile_shut(tile,true)
		sight.set_shut(tile,true)
		var section := Sprite2D.new()
		section.texture = CombatantDatabase.combatants.wall_of_stone.map_still()
		section.set_meta("grove_section",true)
		scene.add_child(section)
		section.global_position = scene._middle_of(tile)
		if section.texture != null:
			section.scale = Vector2.ONE * Grid.TILE_SIZE / section.texture.get_width()
	scene.grove_walls = walls
	for tile in walls:
		if tile not in changed:
			changed.append(tile)
	for tile in changed:
		Actors.refresh_tile(tile)
	scene.relight_map()
	if scene.stealth != null:
		scene.stealth.lights_changed()
		for guard in scene.stealth.guards:
			if is_instance_valid(guard):
				guard.reroute()

# A party member on maps only. Combat.deploy_party leaves a slot for its
# actual owner and attach restores the same wounded summon without spending.
const HOUND := "kindled_hound"
static func companion(scene):
	var item := Grove.find(HOUND)
	var walking: bool = Campaign.evergrove.get("walking_hound",false)
	if not item.is_empty() and (not Campaign.is_alive(item.owner) or (walking and not Campaign.is_alive(HOUND))):
		Grove.release(item.owner)
		item = {}
	if not item.is_empty() and walking:
		var figure = scene.party.sprite_for(HOUND)
		if is_instance_valid(figure):
			item.parts[0].tile = scene._tile_of(figure.global_position)
			item.map = Campaign.current_map
			item.parts[0].hp = Campaign.party_state[HOUND].hp
		return
	if item.is_empty() and not walking:
		return
	var places := {"everybody":true}
	for group in scene.all_groups():
		for sprite in group._line():
			places[sprite.get_meta("combatant_key","")] = sprite.position
	if item.is_empty():
		Campaign.party_order.erase(HOUND)
		Campaign.party_state.erase(HOUND)
		Campaign.controllers.erase(HOUND)
		Campaign.evergrove.erase("walking_hound")
		scene.staying.erase(HOUND)
		scene.coming.erase(HOUND)
		scene._lead_from = places.get(Campaign.lead_here(),scene.party_position())
	else:
		var most: int = CombatantDatabase.combatants[HOUND].hp_at(Campaign.party_level)
		var hp: int = item.parts[0].get("hp",most)
		Campaign.party_state[HOUND] = {"alive":true,"hp":hp,"max_hp":most}
		Campaign.controllers[HOUND] = Coop.controller_of(item.owner)
		Campaign.evergrove.walking_hound = true
		if HOUND not in Campaign.party_order:
			Campaign.party_order.append(HOUND)
		if item.map == Campaign.current_map:
			places[HOUND] = scene._middle_of(item.parts[0].tile)
	scene._places_kept = places
	Campaign.party_changed.emit()

# One landing per section, reusing the normal map skill and Breaker. A
# missing part cannot reappear when the record is attached in a fight.
static func hit_stone(scene, key: String, skill: SkillDefinition, tiles: Array) -> int:
	if not OutsideMoves.breaks_walls(key,skill) or skill.damage_type == Damage.Type.PSYCHIC:
		return 0
	var entry := OutsideMoves._entry_of(key)
	if entry.is_empty():
		return 0
	var factor := 1.0
	for passive in entry.passives:
		if passive != null and entry.level >= passive.required_level:
			factor += passive.structure_damage_bonus
	var damage := roundi(CharacterSheet.damage_on_the_map(entry,skill) * factor)
	return damage_sections(scene,tiles,damage)

static func damage_sections(scene, tiles: Array, damage: int) -> int:
	var total := 0
	for item in local_items():
		if item.skill != "wall_of_stone":
			continue
		for part in item.parts.duplicate():
			if part.tile not in tiles:
				continue
			total += mini(damage,part.hp)
			part.hp -= damage
			if part.hp <= 0:
				item.parts.erase(part)
				item.tiles.erase(part.tile)
		if item.parts.is_empty():
			Grove.records().erase(item)
	refresh(scene)
	return total

# A route has already been sought around the wall. Actors normally falls
# back to a straight line on an unreachable goal. Stop before that crosses
# stone. PROPOSAL one normal, free physical strike per combat interval spent
# trying to cross. No spell slot, invented weapon, automatic monster bypass
# or extra alert. Awareness alone never starts a demolition.
static func blocks_guard(guard: Guard, toward: Vector2, distance: float, delta: float) -> bool:
	var watch = Campaign.stealth_watch
	if not is_instance_valid(watch) or not is_instance_valid(watch.scene) or not watch.scene is ExplorationScene:
		return false
	var scene = watch.scene
	if scene.grove_walls.is_empty() or not watch.guards.has(guard):
		return false
	var from: Vector2 = guard.global_position
	var count := maxi(1,ceili(minf(distance,from.distance_to(toward))/Grid.tiles(0.5)))
	for n in range(1,count+1):
		var tile: Vector2i = scene._tile_of(from.move_toward(toward,distance*n/count))
		if not scene.grove_walls.has(tile):
			continue
		if not Net.follows() and not watch.puppet:
			guard_strike(scene,guard,tile,delta)
		return true
	return false

static func guard_strike(scene,guard: Guard,tile: Vector2i,delta: float):
	var definition: CombatantDefinition = CombatantDatabase.combatants.get(guard.combatant_key)
	if definition == null or guard.knocked_out or guard.sees_nothing():
		return
	var body := {"level":guard.level,"combatant_key":guard.combatant_key}
	for key in definition.skills:
		var skill: SkillDefinition = SkillDatabase.skills.get(key)
		if not Combat.qualifies_for_reinforced(body,skill) or Combat.is_spell(skill) or not skill.melee or skill.reaction_only or skill.is_secondary or skill.uses_per_short_rest > 0 or skill.damage_type != Damage.Type.PHYSICAL:
			continue
		if guard.level < definition.skill_levels.get(key,skill.required_level):
			continue
		var waiting: Dictionary = guard.get_meta("breach",{})
		if waiting.get("tile") != tile:
			waiting = {"tile":tile,"left":Grove.ROUND}
		waiting.left -= delta
		guard.set_meta("breach",waiting)
		if waiting.left <= 0.0:
			waiting.left += Grove.ROUND
			var stats := Stats.stats_for_level(guard.level,definition.main_stat,definition.secondary_stat)
			var power := Stats.base_damage(stats[Stats.KEYS[skill.scaling_stat]])
			var factor := 1.0
			for passive in definition.passives:
				if passive != null and passive.required_level <= guard.level:
					factor += passive.structure_damage_bonus
			damage_sections(scene,[tile],roundi(power*Combat.modifier_of(body,skill)*factor))
		return
