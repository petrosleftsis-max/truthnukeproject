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
	var run: Dictionary = Campaign.evergrove
	var item := {"uid": run.next, "skill": key, "owner": owner, "target": owner,
		"seconds": seconds, "clock": "turn" if combat else "map", "counted": -1}
	run.next += 1
	run.effects.append(item)
	return item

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
	if item.seconds <= 0.0000001:
		records().erase(item)
		if item.skill == "invisibility" and item.clock == "map":
			var watch = Campaign.stealth_watch
			if is_instance_valid(watch):
				watch._unseen.erase(item.target)

static func advance(seconds: float):
	if seconds <= 0.0:
		return
	for item in records().duplicate():
		if item.clock == "map":
			spend(item, seconds)

static func map_step(scene, delta: float):
	if Net.follows():
		# Replicas rebuild geometry from authoritative records, never advance time.
		load("res://exploration/GroveMap.gd").refresh(scene)
		return
	if Coop.talking() or (scene.stealth != null and scene.stealth.spotted_by != null):
		return
	scene.elapse_effects(delta)
	pulse(scene, delta)
	advance(delta)
	sync_map(scene)
	var map = load("res://exploration/GroveMap.gd")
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
	for item in records().duplicate():
		if only != "" and item.owner != only and item.target != only:
			continue
		if item.clock == "map":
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
			if final and body.has("tether") and body.get("alive", false) and body.side == 0:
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
	var id: int = battle._next_tether_id
	battle._next_tether_id += 1
	item.id = id
	caster.tether = item
	records().erase(item)
	if item.target == "" and item.map != Campaign.current_map:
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
			var at: Vector2i = part.tile if wall or item.map == Campaign.current_map else caster.position
			var previous: bool = battle._quiet_summons
			battle._quiet_summons = true
			var called: Dictionary = battle.summon(caster, skill.effects[0], at, skill, wall)
			battle._quiet_summons = previous
			if called.is_empty():
				continue
			called["tether_of"] = id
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
	if key in AREA:
		for zone in battle.zones:
			if zone.get("tether_of") != held.id:
				continue
			item["centre"] = zone.centre
			item["tiles"] = zone.tiles.duplicate()
			if zone.follows:
				var bearer: Dictionary = battle._combatant_by_id(zone.get("follows_id", caster.id))
				item.target = bearer.get("combatant_key","")
			records().append(item)
			return
	elif key in ["kindled_hound","wall_of_stone"]:
		item["parts"] = []
		for ally in battle.combatants:
			if ally.get("alive",false) and ally.get("tether_of") == held.id:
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
			if not ally.get("alive",false) or ally.side != 0:
				continue
			for eff in ally.get("status_effects",[]):
				if eff.get("tether_of") != held.id:
					continue
				item.target = ally.combatant_key
				item.entry = {}
				for field in ["stat","amount","op","duration","ends_at_start","held_by_tether","source_name","gate"]:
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
	for item in records().duplicate():
		if not Campaign.is_alive(item.owner) or (item.target != "" and not Campaign.is_alive(item.target)):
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
		if not watch.outside_tethers.is_empty():
			watch._show_outside_tethers()
	var keeper = scene.familiar_keeper
	if keeper != null:
		var companion: Dictionary = Campaign.evergrove.get("companion",{})
		if companion.get("eye",false) and find("arcane_eye").is_empty():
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
