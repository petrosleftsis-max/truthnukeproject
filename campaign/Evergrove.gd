extends RefCounted
## Shared campaign and combat effects. Only plain data goes into Campaign.
## An entry is either a timed effect or a tether. The latter never has a second timer.
const ROUND := 6.0
const ORDINARY_HIT := 12.0
const MULTI_HIT := 18.0

# Version 1 stored two opt-in switches. Both rules now apply to every run,
# including old saves. Keep their live records, sequence counter and Wind Shot choice.
static func state(saved: Dictionary) -> Dictionary:
	saved.erase("a")
	saved.erase("b")
	saved.version = 2
	saved.get_or_add("effects", [])
	saved.get_or_add("next", 1)
	saved.get_or_add("ready", false)
	return saved

static func records() -> Array:
	return Campaign.evergrove.get("effects", [])

static func find(key: String, owner: String = "") -> Dictionary:
	for item in records():
		if item.skill == key and (owner.is_empty() or item.owner == owner):
			return item
	return {}

static func begin(key: String, owner: String, seconds: float, combat := false) -> Dictionary:
	var old := find(key, owner)
	if not old.is_empty():
		records().erase(old)
	return _new_record(key, owner, seconds, combat)

static func _new_record(key: String, owner: String, seconds: float, combat := false) -> Dictionary:
	var run: Dictionary = Campaign.evergrove
	var item := {"uid": run.next, "skill": key, "owner": owner, "target": owner,
		"seconds": seconds, "clock": "turn" if combat else "map", "counted": -1}
	run.next += 1
	run.effects.append(item)
	return item

# What a move does on a map for so many seconds with nothing holding it: `does` is one of PARTYS, which is everybody's who walks, or of
# LEFT_HERE, which lies `at` a place on `scene`'s map. Its time is its record's, so it goes on through a door, a fight and a save, and a
# map only shows it (GroveMap.in_step). None of them ends with whoever made it, who may fall. Of these a fight counts its rounds against
# them and nothing more, but for a flare over the ground it is fought on, whose light is up there too: whether being quick, in the air
# or disguised on a map should be worth anything in a fight is the designer's to say.
const PARTYS := ["hurry", "fly"]
const LEFT_HERE := ["flare", "lure", "cover"]

static func lasting(does: String, key: String, owner: String, seconds: float, scene = null, at := Vector2.ZERO) -> Dictionary:
	var item := _new_record(key, owner, seconds)
	item["does"] = does
	item.target = ""
	if does in LEFT_HERE:
		item["map"] = Campaign.current_map
		item["at"] = at
		item["tile"] = scene._tile_of(at)
	return item

# --- What is on a guard ---
# What a move of the party's, or something in his food, is doing to a guard as a fight begins (StealthWatch "What is on a guard as a fight
# begins"): `does` is "on_guard", `guard` who, by his path on `map`. In a fight he is in, it is put on him and the record goes in the same
# step; until he comes, and for one who never does, it loses its rounds as any other does.
static func on_guard(guard: String, map: String, what: Dictionary) -> Dictionary:
	var item := _new_record(what.move, what.by, what.seconds)
	for key in ["mood", "at", "to", "tile", "pace"]:
		item[key] = what[key]
	item["does"] = "on_guard"
	item["guard"] = guard
	item["map"] = map
	item.target = ""
	return item

# `body`, a guard of the map's, comes into the fight with what is on him there.
static func guard_comes(battle, body: Dictionary):
	for item in records().duplicate():
		if item.get("does", "") == "on_guard" and item.guard == body.get("map_guard", "") and item.map == Campaign.current_map:
			records().erase(item)
			_put_on_guard(battle, body, item)

# Each condition of the move that did it, for as many of his turns as it has rounds left; not cast, contested or paid for again. One that draws
# him somewhere goes on drawing him there at the start of each of those turns, its light with it, if the fight is on that ground, and is
# nothing on any other. A thing with no condition of its own goes by what it did to him: the stopped clock had him blind. A move that is
# never for a fight, and something in his food, have nothing to be there: whether they should is the designer's to say.
static func _put_on_guard(battle, body: Dictionary, item: Dictionary):
	var skill: SkillDefinition = OutsideMoves.definition_of(item.skill) if item.skill != "" else null
	var turns := ceili(remaining(item) / ROUND)
	if skill == null or skill.never_in_a_fight or turns <= 0:
		return
	var by: int = member(battle, item.owner).get("id", -1)
	var from := Campaign.display_name_of(item.owner)
	var has_its_own := false
	for effect in skill.all_effects():
		if effect == null:
			continue
		if effect.type == EffectDefinition.EffectType.CONDITION and effect.condition != null and not effect.applies_to_caster:
			has_its_own = true
			if effect.drawn_to_aim and not same_place(battle):
				continue
			if not battle.put_condition(body, effect.condition, turns, from, true, by):
				continue
			for entry in body.status_effects:
				if entry.get("condition") != effect.condition:
					continue
				if battle.is_spell(skill):
					entry["spell_gate"] = battle.spell_gate_of(skill)
				if effect.drawn_to_aim:
					entry["drawn_to"] = item.tile
					entry["draws_on"] = true
		elif effect.type == EffectDefinition.EffectType.ZONE and effect.zone_at_destination and same_place(battle):
			battle.lay_zone_of_nobodys(skill.name, [item.tile], effect, turns)
	if not has_its_own and item.mood == Guard.Mood.BLINDED:
		battle.put_condition(body, load("res://data/conditions/blind.tres"), turns, from, true, by)

# The seconds left of what `does` it, the longest there is, or 0.
static func left_of(does: String) -> float:
	var most := 0.0
	for item in records():
		if item.get("does", "") == does:
			most = maxf(most, remaining(item))
	return most

static func remaining(item: Dictionary) -> float:
	if item.has("bar"):
		return ROUND * item.bar / item.per_turn if item.per_turn > 0.0 else INF
	return item.get("seconds", 0.0)

static func spend(item: Dictionary, seconds: float):
	if item.has("bar"):
		if item.skill == "kindled_hound" and item.clock == "map":
			for part in item.get("parts",[]):
				for state in part.get("conditions",[]).duplicate():
					state.left -= seconds
					if state.left <= 0:
						part.conditions.erase(state)
		item.bar = maxf(0.0, item.bar - seconds * item.per_turn / ROUND)
		if item.bar <= 0.0000001:
			records().erase(item)
		return
	item.seconds = maxf(0.0, item.seconds - seconds)
	# Cover with a body in it stays when its time is up, until the body is out of it (GroveMap.in_step).
	if item.seconds <= 0.0000001 and not item.get("kept", false):
		records().erase(item)
		if item.skill == "invisibility" and item.clock == "map":
			var watch = Campaign.stealth_watch
			if is_instance_valid(watch) and watch._unseen.has(item.target):
				# Seen from now on, which the watch says (_wear_off_invisibility).
				watch._unseen[item.target] = 0.0

static func advance(seconds: float):
	if seconds <= 0.0:
		return
	for item in records().duplicate():
		if item.clock == "map":
			spend(item, seconds)

static func map_step(scene, delta: float):
	var map = load("res://exploration/GroveMap.gd")
	if Net.follows():
		# Replicas rebuild geometry from authoritative records, never advance time.
		map.in_step(scene)
		map.refresh(scene)
		return
	if Coop.talking() or (scene.stealth != null and scene.stealth.spotted_by != null):
		return
	pulse(scene, delta)
	advance(delta)
	sync_map(scene)
	map.in_step(scene)
	map.companion(scene)
	map.refresh(scene)
	map.notice(scene,false)
	var detect := find("detect_magic")
	if not detect.is_empty() and not Campaign.living_party().has(detect.owner):
		records().erase(detect)
		detect = {}
	if scene.stealth != null:
		scene.stealth.detect_magic_left = remaining(detect)
		if not detect.is_empty():
			scene.stealth._show_the_magic()

static func enter(battle):
	battle.grove_closed = false
	arrive(battle)

static func arrive(battle, only := ""):
	# The Hound first: what lies on it (a ward) finds it on the field by then.
	var hounds := records().filter(func(item): return item.skill == "kindled_hound")
	for item in hounds + records().filter(func(item): return item.skill != "kindled_hound"):
		if only != "" and item.owner != only and item.target != only:
			continue
		var comes_in: bool = item.clock == "map"
		if comes_in:
			item.clock = "round"
			item.counted = -1
		if item.has("bar"):
			attach(battle, item)
		elif item.skill == "invisibility":
			var subject := member(battle, item.target)
			if not subject.is_empty():
				subject.invisible = true
				battle.set_hidden(subject, true)
		elif item.skill == "detect_magic":
			for body in battle.combatants:
				if body.get("combatant_key") == item.owner and body.get("alive", false) and body.side == 0:
					body.status_effects.append({"stat":"condition", "condition":load("res://data/conditions/detecting_magic.tres"),
						"duration":ceili(remaining(item) / ROUND), "source_id":body.id, "source_name":body.name, "shared_uid":item.uid})
		elif comes_in and item.get("does", "") == "flare" and item.map == Campaign.current_map and same_place(battle):
			_over_the_field(battle, item)
	if only == "":
		for body in battle.combatants.duplicate():
			if body.has("map_guard"):
				guard_comes(battle, body)

# A flare still up as a fight starts on the ground it hangs over: the light it would have there, for the rounds it has left.
static func _over_the_field(battle, item: Dictionary):
	var skill: SkillDefinition = OutsideMoves.definition_of(item.skill)
	for effect in skill.all_effects() if skill != null else []:
		if effect != null and effect.type == EffectDefinition.EffectType.ZONE and effect.zone_light_tiles > 0.0:
			battle.lay_zone_of_nobodys(skill.name, diamond(item.tile, skill.aoe_radius), effect, ceili(remaining(item) / ROUND))
			return

static func counted(item: Dictionary, n: int):
	if item.counted != n:
		item.counted = n
		spend(item, ROUND)

static func close_round(battle, final := false):
	if battle.grove_closed:
		return
	battle.grove_closed = final
	for item in records().duplicate():
		# An absent owner has no combatant yet. Its record still owes the round.
		if item.skill == "detect_magic":
			var detector := member(battle,item.owner)
			if not detector.is_empty() and not detector.status_effects.any(func(e): return e.get("shared_uid",-1) == item.uid):
				records().erase(item)
				continue
		if item.skill == "invisibility":
			var body := member(battle, item.target)
			if not body.is_empty() and not battle.is_invisible(body):
				records().erase(item)
				continue
		if item.clock == "round" or (final and item.clock == "turn"):
			counted(item, battle.round_number)
			if item.skill == "invisibility" and item.seconds <= 0:
				var body := member(battle, item.target)
				if not body.is_empty():
					battle.set_hidden(body, false)
		if final:
			item.clock = "map"
	for body in battle.combatants.duplicate():
		if body.has("tether") and body.tether.has("clock") and (body.tether.clock == "round" or final):
			if body.tether.counted != battle.round_number:
				body.tether.counted = battle.round_number
				battle.fray_tether(body, body.tether.per_turn, "worn through")
			if final and body.has("tether") and goes_on(body):
				leave(battle, body)
		for effect in body.get("status_effects", []).duplicate():
			if effect.has("shared_uid"):
				var item := find("detect_magic")
				if item.is_empty() or item.uid != effect.shared_uid:
					body.status_effects.erase(effect)
				else:
					effect.duration = ceili(remaining(item) / ROUND)

static func fallen(body: Dictionary):
	var item := find("detect_magic")
	if not item.is_empty() and item.owner == body.get("combatant_key"):
		records().erase(item)

# Spells with persistent exploration state. Numbers live on each SkillDefinition.
const CARRIED := [
	"kindled_hound", "restorative_aura", "shared_burden", "bewilder",
	"dread_visage", "ecstasy", "mesmerise", "sleep",
	"silence", "light_void", "daylight", "shrink",
	"wall_of_stone", "blight", "terror", "elemental_ward",
]

static func rate(skill: SkillDefinition) -> float:
	if skill.tether_until_rest:
		return 0.0
	return skill.tether_strength / skill.tether_seconds if skill.tether_seconds > 0 else skill.tether_per_turn / ROUND

static func bar(key: String, skill: SkillDefinition, id: int) -> Dictionary:
	return {"skill":key, "name":skill.name, "id":id, "bar":float(skill.tether_strength),
		"max":float(skill.tether_strength), "per_turn":ROUND * rate(skill), "per_damage":0.0,
		"rest":skill.tether_until_rest, "clock":"turn", "counted":-1}

static func extend(held: Dictionary, factor: float):
	if factor > 0.0:
		held.per_turn /= factor

static func strengthen(held: Dictionary, factor: float):
	if factor > 0.0:
		held.max *= factor
		held.bar *= factor
		held.per_turn *= factor

# PROPOSAL for recurring hazards without an authored value.
const HAZARD_TICK := 6.0

static func impact(skill: SkillDefinition) -> float:
	if skill == null:
		return ORDINARY_HIT
	if skill.tether_damage > 0.0:
		return skill.tether_damage
	var hits := 0
	for effect in skill.all_effects():
		if effect != null and effect.type == EffectDefinition.EffectType.DAMAGE:
			hits += 1
	return MULTI_HIT / hits if hits > 1 else ORDINARY_HIT

static func tick(skill: SkillDefinition) -> float:
	return skill.tether_tick_damage if skill != null and skill.tether_tick_damage > 0 else HAZARD_TICK

# PROPOSAL inspection labels and ordering. Never round a stored value.
static func duration(seconds: float, tactical: bool) -> String:
	var time := "%d s" % ceili(seconds)
	var rounds := "%d rounds" % ceili(seconds / ROUND)
	return (rounds + " · " + time) if tactical else (time + " · " + rounds)

static func live_detail(item: Dictionary, tactical: bool) -> String:
	var time := "Until the next rest" if item.get("rest",false) else duration(remaining(item),tactical)
	if not item.has("bar"):
		return time
	return "%s · %s/%s" % [time,String.num(item.bar,2),String.num(item.max,2)]

static func detail(skill: SkillDefinition, tactical: bool) -> String:
	var key := Combat.skill_key_of(skill)
	if key in ["detect_magic","invisibility","arcane_eye"]:
		return duration(skill.outside_seconds,tactical)
	if key == "calm":
		return "%d turns" % skill.effects[0].condition_duration
	if key == "catalyst":
		return "Tether damage · remaining damaging ticks, once per condition"
	if skill.tethered:
		var text := "Tether %d · " % skill.tether_strength
		if skill.tether_until_rest:
			return text + "Until the next rest · no natural loss"
		var loss := rate(skill)
		if loss <= 0.0:
			return text + "No natural loss"
		return text + duration(skill.tether_strength / loss, tactical) + " · −%s per round" % String.num(loss * ROUND, 2)
	if skill.deals_damage:
		var text := "Tether damage %s per hit" % String.num(impact(skill), 2)
		var total := skill.all_effects().filter(func(e): return e != null and e.type == EffectDefinition.EffectType.DAMAGE).size()
		if key == "trial_relentless":
			total = 3
		if total > 1:
			text += " · ×%d if all hit" % total
		if skill.tether_tick_damage > 0:
			text += " · %s per damaging tick" % String.num(tick(skill), 2)
		return text
	return ""

const AREA := ["light_void","daylight","blight","silence","restorative_aura"]
const AIM := ["light_void","daylight","wall_of_stone","kindled_hound"]
const ALLY := ["shrink","elemental_ward"]

# Whether `body` goes on with the party once the fight is over, to hold a spell or bear one: its own people, as
# Campaign.record_party has them, and the Hound. Nobody bought or rebound for the fight, no other summon and no image.
static func goes_on(body: Dictionary) -> bool:
	return body.get("alive", false) and body.side == 0 and not body.has("turncoat") and not body.get("illusion", false) \
		and (not body.has("summoner") or body.get("combatant_key") == "kindled_hound")

# Whether `battle` is fought where the map's tiles are its own: on the ground the map is laid on, or on the same ground under another
# name (the crossroads' and the laboratory's fights have terrains of their own). Spells laid on the map lie on no other field, and
# what is laid on another field does not come to the map. A fight with no map before it is always its own ground.
const SAME_GROUND := 0.9

static func same_place(battle) -> bool:
	# Kept with the ground it was asked of: comparing the two reads the map's scene again.
	var asked: Array = battle.get_meta("grove_same_place", [])
	if asked.is_empty() or asked[0] != Campaign.map_ground:
		asked = [Campaign.map_ground, _is_same_place(battle)]
		battle.set_meta("grove_same_place", asked)
	return asked[1]

static func _is_same_place(battle) -> bool:
	var terrain: Node = battle.get_node_or_null("../Terrain")
	if Campaign.map_ground == "" or terrain == null or terrain.scene_file_path == Campaign.map_ground:
		return true
	if not ResourceLoader.exists(Campaign.map_ground):
		return false
	var ground: Node = load(Campaign.map_ground).instantiate()
	var theirs := _tiles_of(terrain)
	var ours := _tiles_of(ground)
	var alike := false
	if theirs != null and ours != null:
		var cells := ours.get_used_cells(0)
		var same := 0
		for cell in cells:
			if theirs.get_cell_source_id(0, cell) == ours.get_cell_source_id(0, cell) \
					and theirs.get_cell_atlas_coords(0, cell) == ours.get_cell_atlas_coords(0, cell) \
					and theirs.get_cell_alternative_tile(0, cell) == ours.get_cell_alternative_tile(0, cell):
				same += 1
		alike = same > 0 and same >= SAME_GROUND * maxi(cells.size(), theirs.get_used_cells(0).size())
	ground.free()
	return alike

static func _tiles_of(place: Node) -> TileMap:
	if place is TileMap:
		return place
	var named := place.get_node_or_null("TileMap")
	if named is TileMap:
		return named
	for child in place.get_children():
		if child is TileMap:
			return child
	return null

static func member(battle, key: String) -> Dictionary:
	for body in battle.combatants:
		if body.get("combatant_key") == key and body.side == 0 and body.get("alive", false):
			return body
	return {}

static func release(owner: String):
	for item in records().duplicate():
		if item.has("bar") and item.owner == owner:
			records().erase(item)

static func map_bar(key: String, owner: String, target: String = "") -> Dictionary:
	var watch = Campaign.stealth_watch
	if is_instance_valid(watch) and watch.outside_tethers.has(owner):
		watch.let_go_outside(owner)
	release(owner)
	var item := begin(key, owner, 0)
	item.erase("seconds")
	item.merge(bar(key, SkillDatabase.skills[key], item.uid))
	item.target = target
	item["map"] = Campaign.current_map
	item["pulse"] = 0.0
	return item

static func diamond(centre: Vector2i, radius: int) -> Array:
	var tiles := [centre]
	for x in range(-radius, radius+1):
		for y in range(-radius+absi(x), radius-absi(x)+1):
			if x != 0 or y != 0:
				tiles.append(centre + Vector2i(x,y))
	return tiles

# Transfer ownership of the live record. Neither a cast nor a hit is replayed.
static func attach(battle, item: Dictionary):
	var caster := member(battle, item.owner)
	if caster.is_empty():
		return
	var skill: SkillDefinition = SkillDatabase.skills[item.skill]
	var target := member(battle, item.target)
	if item.target != "" and target.is_empty():
		return
	# One tether to a caster: whoever comes in late with a spell on them finds its caster holding another by now.
	if battle.holds_tether(caster):
		records().erase(item)
		return
	var id: int = battle._next_tether_id
	battle._next_tether_id += 1
	item.id = id
	caster.tether = item
	records().erase(item)
	var here: bool = item.map == Campaign.current_map and same_place(battle)
	if item.target == "" and not here:
		item["off_map"] = true
		return
	item.erase("off_map")
	if item.skill in AREA:
		var centre: Vector2i = target.position if not target.is_empty() else item.centre
		var tiles: Array = diamond(centre, skill.aoe_radius) if not target.is_empty() else item.tiles
		var old = battle._landing_at
		battle._landing_at = centre
		battle.lay_zone(caster, skill.effects[0], tiles, skill)
		battle._landing_at = old
		for zone in battle._zones_now:
			zone["tether_of"] = id
			zone.gate = item.get("gate", zone.gate)
			if item.skill == "daylight":
				zone.follows = not target.is_empty()
				if zone.follows:
					zone.follows_id = target.id
				else:
					zone.erase("follows_id")
		battle._zones_now.clear()
	elif item.skill in ["kindled_hound","wall_of_stone"]:
		var wall: bool = item.skill == "wall_of_stone"
		for part in item.parts:
			var at: Vector2i = part.tile if here else caster.position
			var previous: bool = battle._quiet_summons
			battle._quiet_summons = true
			var called: Dictionary = battle.summon(caster, skill.effects[0], at, skill, wall)
			# No room for it round where it stood: beside whoever called it.
			if called.is_empty() and not wall and at != caster.position:
				called = battle.summon(caster, skill.effects[0], caster.position, skill)
			battle._quiet_summons = previous
			if called.is_empty():
				continue
			called["tether_of"] = id
			called["spell_gate"] = item.get("gate", called.get("spell_gate", 0))
			called.max_hp = part.get("max_hp",called.max_hp)
			called.hp = mini(called.max_hp, part.get("hp", called.hp))
			if not wall:
				for saved in part.get("conditions",[]):
					var path: String = saved.path
					if not path.begins_with("res://data/conditions/") or path.contains("..") or not path.ends_with(".tres") or not ResourceLoader.exists(path):
						continue
					var condition = load(path)
					if not condition is ConditionDefinition:
						continue
					var entry: Dictionary = saved.duplicate(true)
					entry.condition = condition
					entry.duration = ceili(entry.left / ROUND)
					entry.source_id = member(battle,entry.get("from","")).get("id",-1)
					called.status_effects.append(entry)
		battle._summoned_now.clear()
	elif not target.is_empty():
		var entry: Dictionary = item.entry.duplicate(true)
		entry.tether_of = id
		entry.source_id = caster.id
		# What Dispel Magic asks of it. One cast on a map came through the spell's own gate.
		if not entry.has("spell_gate"):
			entry["spell_gate"] = skill.spell_slot_level
		if item.skill == "shared_burden":
			entry.condition = skill.effects[0].condition
		target.status_effects.append(entry)
		if entry.stat == "size":
			battle.resync_size(target)

static func leave(battle, caster: Dictionary):
	var held: Dictionary = caster.tether
	var key: String = held.skill
	if key not in CARRIED:
		return
	# Copy only the live scalar state and placement data. No Nodes, callables
	# or resources go through the save and network dictionaries.
	if held.get("off_map", false):
		held.clock = "map"
		records().append(held)
		return
	var item := held.duplicate(true)
	item.clock = "map"
	item["owner"] = caster.combatant_key
	item["map"] = Campaign.current_map
	item["target"] = ""
	if not item.has("uid"):
		item.uid = Campaign.evergrove.next
		Campaign.evergrove.next += 1
	var here := same_place(battle)
	if key in AREA:
		for zone in battle.zones:
			if zone.get("tether_of") != held.id:
				continue
			item["centre"] = zone.centre
			item["tiles"] = zone.tiles.duplicate()
			item["gate"] = zone.gate
			if zone.follows:
				var bearer: Dictionary = battle._combatant_by_id(zone.get("follows_id", caster.id))
				if not goes_on(bearer):
					return
				item.target = bearer.get("combatant_key","")
			elif not here:
				return
			records().append(item)
			return
	elif key in ["kindled_hound","wall_of_stone"]:
		if not here:
			# The Hound comes to the map with them, from no tile of this field.
			item["map"] = ""
			if key == "wall_of_stone":
				return
		item["parts"] = []
		for ally in battle.combatants:
			if ally.get("alive",false) and ally.get("tether_of") == held.id:
				item["gate"] = ally.get("spell_gate", 0)
				var part := {"tile":ally.position, "hp":ally.hp, "max_hp":ally.max_hp}
				if key == "kindled_hound":
					part["conditions"] = []
					for state in ally.get("status_effects",[]):
						if state.get("stat") != "condition" or state.get("condition") == null or state.has("tether_of") or state.duration <= 0:
							continue
						var path: String = state.condition.resource_path
						if not path.begins_with("res://data/conditions/"):
							continue
						var source: Dictionary = battle._combatant_by_id(state.get("source_id",-1))
						var saved := {"stat":"condition","path":path, "from":source.get("combatant_key",""),"left":state.duration*ROUND}
						for field in ["dot_base","source_name","ends_when_hit","ends_at_start","tether_tick","full_duration"]:
							if state.has(field):
								saved[field] = state[field]
						part.conditions.append(saved)
				item.parts.append(part)
				if key == "kindled_hound" and Campaign.evergrove.get("walking_hound", false):
					Campaign.party_state[key] = {"alive":true,"hp":ally.hp,"max_hp":ally.max_hp}
		if not item.parts.is_empty():
			if key == "kindled_hound":
				item.target = item.owner
			records().append(item)
	elif key in ["elemental_ward","shrink","shared_burden"]:
		for ally in battle.combatants:
			if not goes_on(ally):
				continue
			for eff in ally.get("status_effects",[]):
				if eff.get("tether_of") != held.id:
					continue
				item.target = ally.combatant_key
				item.entry = {}
				for field in ["stat","amount","op","duration","ends_at_start","held_by_tether","source_name","spell_gate"]:
					if eff.has(field):
						item.entry[field] = eff[field]
				records().append(item)
				return

# PROPOSAL first comparison cadence approved for measurement. Only map_step
# invokes this, never the calendar, transition, load or rest paths.
const PULSE := 6.0
static func pulse(scene, delta: float):
	var aura := find("restorative_aura")
	if aura.is_empty() or aura.clock != "map":
		return
	aura["pulse"] = aura.get("pulse",0.0) + minf(delta,remaining(aura))
	while aura.pulse >= PULSE:
		aura.pulse -= PULSE
		var skill: SkillDefinition = SkillDatabase.skills.restorative_aura
		var entry := OutsideMoves._entry_of(aura.owner)
		if entry.is_empty():
			continue
		var amount := CharacterSheet.heal_on_the_map(entry,skill,skill.effects[0])
		var area := diamond(OutsideMoves.member_tile(scene,aura.owner),skill.aoe_radius)
		for key in Campaign.living_party():
			if OutsideMoves.member_tile(scene,key) in area:
				Campaign.mend(key,amount)

static func sync_map(scene):
	var watch = scene.stealth
	var walking := Campaign.living_party()
	for item in records().duplicate():
		if item.has("does"):
			# On a tether that is gone from this map, it is gone too.
			if item.get("tied", false) and (watch == null or not watch.outside_tethers.has(item.owner)):
				records().erase(item)
		elif not walking.has(item.owner):
			records().erase(item)
	# The Hound, back from a fight, is of the party from `companion` on, a moment after this.
	if not find("kindled_hound").is_empty():
		walking.append("kindled_hound")
	for item in records().duplicate():
		if item.target != "" and not walking.has(item.target):
			records().erase(item)
	if watch != null:
		for key in watch.outside_tethers.keys():
			var held: Dictionary = watch.outside_tethers[key]
			if held.has("uid") and find(held.skill, key).get("uid",-1) != held.uid:
				watch.outside_tethers.erase(key)
				watch._show_outside_tethers()
		for item in records():
			if item.has("bar"):
				watch.outside_tethers[item.owner] = item
			elif item.skill == "invisibility":
				watch._unseen[item.target] = item.seconds
			elif item.skill == watch.SEEMING:
				watch._seeming[item.owner] = item.seconds
		if not watch.outside_tethers.is_empty():
			watch._show_outside_tethers()
	var keeper = scene.familiar_keeper
	if keeper != null:
		var companion: Dictionary = Campaign.evergrove.get("companion",{})
		var gone: bool = not companion.is_empty() and not walking.has(companion.owner)
		if gone or (companion.get("eye",false) and find("arcane_eye").is_empty()):
			Campaign.evergrove.erase("companion")
			companion = {}
		if companion.is_empty():
			if keeper.familiar != null and keeper.familiar.has_meta("grove"):
				keeper.dismiss()
		elif keeper.familiar == null and companion.form.begins_with("res://data/familiars/") and not companion.form.contains(".."):
			var form = load(companion.form)
			if form is FamiliarForm:
				keeper.summon(companion.owner,form,true)
				keeper.perch()

static func at_rest(long_rest: bool):
	for item in records().duplicate():
		if item.get("rest",false):
			records().erase(item)
	if long_rest:
		Campaign.evergrove.erase("companion")
