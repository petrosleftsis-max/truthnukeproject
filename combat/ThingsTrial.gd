extends RefCounted
## The throwing trial (the designer's brief of 2026-12-24, "a separate playable trial of the newly approved environmental object
## interaction system"; docs/throwing_trial.md): things on the map picked up and thrown by anybody with the Physical for them, and
## carried along by Prometheus's winds. Only in a fight whose encounter has Things Trial on, never in the public build; anywhere
## else Combat.things_trial is null and none of this is asked. Nothing of it is saved.
##
## **What can be moved** has a Physical To Move (BattleObjectDefinition). A barrel of the map is a tile and no thing at all, so it is
## known here by a stand-in made from TILES, one kept for each tile and in nobody's list; only once it is thrown, or really carried
## somewhere, is it lifted off the map (lift) and is a thing like any other from then on.
##
## **A throw** (Throw, everybody's; Hurl, by somebody Anything Is a Weapon lets): reach_of, destinations, blow_of, throw_thing. The
## things a throw does not do are as they are for Hurl at somebody: no roll to hit, nobody reacting, no passive's on-hit.
##
## **A wind** (SkillDefinition.moves_things) carries what it lands on before it does anything else to it, so that whatever it breaks
## goes off where it has come to. One plan (_plan) is made for the move itself (carry) and for what aiming shows of it (foresee,
## from Combat.foresee_shoves), so the two cannot disagree; then the ordinary blow lands, once on each, and what a thing ran into is
## settled last (land), once for each body however much ran into it.
##
## The numbers of reach, of what is needed and of Enfina's doubling are the brief's. What is a PROPOSAL says so.

const THROW := "throw"
## clamp(floor(3 x effective Physical / Object Requirement), 3, 12).
const REACH_PER_TIMES := 3.0
const REACH_LEAST := 3
const REACH_MOST := 12
## Anything Is a Weapon: twice the distance, its least and its most, and twice the damage of the impact.
const WEAPON_TIMES := 2
## What a barrel of the map is once it is off it, by the TileSet's Name for its tile.
const TILES := {"Barrel": "res://data/objects/wooden_barrel.tres"}
## How hard a thing carried by a wind that shoves nobody lands on what stops it, as a share of the spell's own strength: Gust
## Blast's shove has the whole of it, so these have too (PROPOSAL).
const CARRIED_SHARE := 1.0
## What ran out of something broken, on the board: a little darker than the ground round it was while it stood (a placeholder).
const SPILT := Color(0.24, 0.17, 0.08, 0.45)

## Every word of it a player reads (docs/wording_2026-12-10.md, section 35: all of them waiting for the designer).
const NOTHING_THERE := "Nothing there to throw"
const NOT_THINGS := "Nothing there to get hold of"
const FIXED := "The %s cannot be moved"
const ITS_OWN_WAY := "The %s is thrown by using it"
const STOOD_ON := "Somebody is standing on the %s"
const TOO_HEAVY := "The %s takes %d Physical to throw, and %s has %d"
const TOO_FAR := "Too far to throw the %s"
const IN_THE_WAY := "A wall or a shut door is in the way of the %s"
const NO_ROOM := "No room for the %s there"
const NOT_THERE := "[color=yellow]%s[/color] cannot throw the [color=orange]%s[/color] there.\n"
const THROWS := "[color=yellow]%s[/color] throws the [color=orange]%s[/color]!\n"
const THROWS_AT := "[color=yellow]%s[/color] throws the [color=orange]%s[/color] at [color=red]%s[/color]!\n"
const WIND_FIXED := "it cannot be moved"
const WIND_NEEDS := "it takes %d %s to move, and %s has %d"
const HELD_AGAINST := "The [color=orange]%s[/color] stays where it is: %s.\n"
const RAN_INTO := "slammed into [color=red]%s[/color]"
const RUN_INTO := "was slammed into by [color=red]%s[/color]"
const OBSTACLE := "slammed into an obstacle"
## The aiming prompt of a throw (throw_lines, and combat_ui.show_throw_preview for what goes off).
const NEEDS := "Takes %d Physical to throw: %s has %d"
const GOES := "Goes up to %d tiles"
const HITS := "Whoever it hits takes %d Physical damage, before Defense"
const DOUBLED := "%s: twice the distance, twice the impact"
const BREAKS := "Breaks where it lands"
const BREAKS_AND_GOES_OFF := "Breaks where it lands, and goes off"
const BREAKS_AND_SPILLS := "Breaks where it lands, and its %s stays there for %d rounds"
const STAYS_WHOLE := "Stays whole where it lands"
const GOES_OFF := "As it goes off: %s"
## With no move chosen, and on the sheet of a studied one.
const THROWN_BY := "Thrown with Physical %d or more: %s"
const AS_FAR_AS := "%s, up to %d tiles"
const NOBODY := "nobody of yours has it"
const NEVER_MOVED := "Cannot be moved"
const SHEET_THROW := "Throw"
const SHEET_NEEDS := "%d Physical"
const SHEET_IMPACT := "Impact"
const SHEET_IMPACT_SAYS := "The thrower's Physical x%s. %s."
const SHEET_BREAKS := "It breaks"
const SHEET_SPILLS := "It breaks, and its %s stays there for %d rounds"
const SHEET_WHOLE := "It stays whole"
const SHEET_WINDS := "Moved by magic"
## In the tooltips of the moves and of the passive.
const MOVE_DISTANCE := "Distance: 3 x your Physical / the Physical it takes, from 3 to 12 tiles"
const MOVE_IMPACT := "Impact: your Physical x the thing's own modifier, and nothing of your weapon's"
const MOVE_DOUBLED := "%s: twice that distance, from 6 to 24 tiles, and twice that impact"
const WIND_SAYS := "Things on the map go %d tiles %s, if your %s is at least %s they take to throw"
const AWAY := "away"
const CLOSER := "closer"
const AS_MUCH := "what"
const TIMES := "%s times what"
const PASSIVE_SAYS := "In this trial: whatever you throw goes twice as far, from 6 to 24 tiles, and hits twice as hard. What goes off is no stronger for it."
## Into the log, as something runs out of what broke, in place of the thing's own Set Off Line.
const SPILLS := "The [color=orange]%s[/color] splits, and its %s stays on the ground for %d rounds.\n"

var battle: Combat
## Tiles whose barrel is somewhere else for as long as a plan is being played out on the positions: floor meanwhile
## (Combat._shoved_to, blocks_for).
var lifted := {}
## tile -> the stand-in for the barrel on it.
var _stand_ins := {}
## The stand-ins put among the combatants while a plan is played out.
var _standing := []
## Stand-ins are told apart by numbers nobody in the fight has. They are this machine's own: nothing goes by them that both have to
## agree on.
var _next_id := -100


static func for_fight(combat: Combat):
	if Release.on() or combat.encounter == null or not combat.encounter.things_trial:
		return null
	return load("res://combat/ThingsTrial.gd").new(combat)


func _init(combat: Combat):
	battle = combat


## Gives everybody of the party Throw, if there is anything on the map that could be thrown by somebody.
func offer():
	if not SkillDatabase.skills.has(THROW) or not _anything_to_throw():
		return
	for comb in battle.combatants:
		if comb.alive and comb.side == 0 and battle._takes_turns(comb) and not comb.skill_list.has(THROW):
			comb.skill_list.append(THROW)


func _anything_to_throw() -> bool:
	if battle.combatants.any(func(comb): return comb.alive and need_of(comb) > 0 and not comb.get("illusion", false)):
		return true
	return battle.breakable_tiles().keys().any(func(tile): return TILES.has(battle.breakable_name(tile)))


## --- What there is to move ---


## The Physical it takes to pick `thing` up: 0 for what is fixed where it stands, and for anybody who is no thing.
static func need_of(thing: Dictionary) -> int:
	return int(thing.object.physical_to_move) if thing.has("object") else 0


## Whether `thing` is thrown by a way of its own, by using it (Rotten Fruit): the trial leaves it that, and has nothing else to say of it.
static func has_its_own_way(thing: Dictionary) -> bool:
	return thing.has("object") and thing.object.thrown_as != null


## The thing on `tile`: one of the fight's, else the stand-in for a barrel of the map. {} for none, or one that is not there.
func thing_at(tile: Vector2i) -> Dictionary:
	for comb in battle.combatants_at(tile):
		if comb.has("object") and not comb.get("illusion", false) and comb.object.lying_item == "":
			return comb
	return stand_in_at(tile)


## The stand-in for the barrel of the map on `tile`, with the health the tile has left; {} for a tile with none.
func stand_in_at(tile: Vector2i) -> Dictionary:
	if lifted.has(tile) or not battle.is_breakable_tile(tile):
		return {}
	var called := battle.breakable_name(tile)
	if not TILES.has(called):
		return {}
	if not _stand_ins.has(tile):
		var made: Dictionary = battle.create_combatant(load(TILES[called]), TILES[called].get_file().get_basename(), called)
		made["position"] = tile
		made["side"] = 1
		made["of_tile"] = tile
		made["id"] = _next_id
		_next_id -= 1
		_stand_ins[tile] = made
	var barrel: Dictionary = _stand_ins[tile]
	barrel.hp = battle.tile_health_of(tile)
	barrel.max_hp = battle.breakable_health(tile)
	return barrel


## Whoever a throw of `skill`'s would pick up on `tile` (Combat.picked_up_at): for Throw a thing and never anybody, though somebody
## stands on it; for Hurl whoever is there, else a barrel.
func picked_up_at(tile: Vector2i, skill: SkillDefinition) -> Dictionary:
	if skill.throws_only_things:
		return thing_at(tile)
	var who := battle.get_combatant_at(tile)
	return who if not who.is_empty() else stand_in_at(tile)


## Why nobody at all can move `thing`, though it is not fixed: "" for no reason. A barrel somebody stands on, or stands over.
func _kept_down(thing: Dictionary) -> String:
	if not thing.has("of_tile"):
		return ""
	if battle.combatants_at(thing.of_tile).any(func(comb): return not is_same(comb, thing)):
		return STOOD_ON % thing.name
	return FIXED % thing.name if battle._floor_around(thing.of_tile).is_empty() else ""


## --- Throwing ---


## Whether things are twice the weapon in `thrower`'s hands (Anything Is a Weapon).
func a_weapon_to(thrower: Dictionary) -> bool:
	return battle.throws_things(thrower)


## The furthest `thrower` could throw `thing`: 0 without the Physical for it. Doubled once it is worked out, so by whole tiles.
func reach_of(thrower: Dictionary, thing: Dictionary) -> int:
	var need := need_of(thing)
	var physical := battle.stat_of(thrower, Stats.Type.PHYSICAL)
	if need <= 0 or physical < need:
		return 0
	return clampi(floori(REACH_PER_TIMES * physical / float(need)), REACH_LEAST, REACH_MOST) * (WEAPON_TIMES if a_weapon_to(thrower) else 1)


## Why `user` cannot throw `thing` with `skill`, or "". {} is nothing being there.
func throw_refusal(user: Dictionary, skill: SkillDefinition, thing: Dictionary) -> String:
	if not skill.throws_only_things and not a_weapon_to(user):
		return NOT_THINGS
	if thing.is_empty() or not thing.has("object") or thing.get("illusion", false):
		return NOTHING_THERE
	if has_its_own_way(thing):
		return ITS_OWN_WAY % thing.name
	var need := need_of(thing)
	if need <= 0:
		return FIXED % thing.name
	var kept := _kept_down(thing)
	if kept != "":
		return kept
	var physical := battle.stat_of(user, Stats.Type.PHYSICAL)
	return TOO_HEAVY % [thing.name, need, user.name, physical] if physical < need else ""


## Every tile `thrower` could throw `thing` to with `skill`: free ground in reach of where they stand that it could get to
## (_gets_to), or somebody, something or a barrel to throw it at.
func destinations(thrower: Dictionary, skill: SkillDefinition, thing: Dictionary) -> Array:
	var found := []
	if throw_refusal(thrower, skill, thing) != "":
		return found
	# Worked out once for them all: up to twelve hundred tiles.
	var walls := _walls_to(thrower)
	var taken := {}
	for other in battle.combatants:
		if not other.get("alive", false) or is_same(other, thing) or other.has("riding"):
			continue
		var struck: bool = not is_same(other, thrower) and not other.get("illusion", false)
		for tile in battle.tiles_of(other):
			taken[tile] = struck or taken.get(tile, false)
	var reach := reach_of(thrower, thing)
	var from: Vector2i = thrower.position
	for dx in range(-reach, reach + 1):
		var span := reach - absi(dx)
		for dy in range(-span, span + 1):
			var tile := from + Vector2i(dx, dy)
			if tile == thing.position or not battle.controller.is_in_bounds(tile):
				continue
			var open: bool = taken[tile] if taken.has(tile) else (battle.is_breakable_tile(tile) or not battle.blocks_for(thing, tile))
			if open and _gets_to(thrower, tile, walls):
				found.append(tile)
	return found


## Every tile a wall or a shut door stands on in `thrower`'s way, as keys: things, and not the walls of the map itself. One that is not
## there is no wall to whoever knows it, and a wall to anybody else, or where they can throw would give it away.
func _walls_to(thrower: Dictionary) -> Dictionary:
	var found := {}
	var no_walls := battle.illusions_to_pass(thrower)
	for other in battle.combatants:
		if Combat.stops_a_flier(other):
			for tile in battle.tiles_of(other):
				if not no_walls.has(tile):
					found[tile] = true
	return found


## Whether what `thrower` throws at `tile` gets there: along the straight line to it, whatever blocks flying stops it and nothing else
## does (the designer, 2026-12-25: "Whatever blocks flying should block a throw, nothing else"). So it goes over anybody, a barrel and
## raised ground, and not over the map's walls, a wall standing (`walls`, _walls_to) or a shut door - which can be thrown at.
## Walked from the same end whoever throws, as a line of sight is (Combat.has_line_of_sight).
func _gets_to(thrower: Dictionary, tile: Vector2i, walls: Dictionary) -> bool:
	var from := Combat.nearest_tile_of(thrower, tile)
	var backwards := tile.x < from.x or (tile.x == from.x and tile.y < from.y)
	for between in battle.get_tiles_between(tile if backwards else from, from if backwards else tile):
		if walls.has(between) or battle.controller.is_tile_blocking(between, 1):
			return false
	return true


## Why `thrower` cannot throw `thing` to `tile`, once it has been picked up.
func landing_refusal(thrower: Dictionary, thing: Dictionary, tile: Vector2i) -> String:
	if battle.get_position_distance(thrower.position, tile) > reach_of(thrower, thing):
		return TOO_FAR % thing.name
	return (NO_ROOM if _gets_to(thrower, tile, _walls_to(thrower)) else IN_THE_WAY) % thing.name


## The blow `thing` is, thrown by `thrower` with `skill`: their Physical times its Throw Damage Modifier, twice that for whoever
## anything is a weapon to, and nothing of their weapon's. Thrown, it is no melee blow, whatever the hand that lets it go does
## otherwise (PROPOSAL: somebody lying down is hit as from afar).
func blow_of(thrower: Dictionary, skill: SkillDefinition, thing: Dictionary) -> SkillDefinition:
	var blow: SkillDefinition = skill.duplicate()
	blow.set_meta("key", Combat.skill_key_of(skill))
	blow.effects = []
	blow.ranks = []
	blow.quick_time = null
	blow.deals_damage = true
	blow.damage_type = Damage.Type.PHYSICAL
	blow.scaling_stat = Stats.Type.PHYSICAL
	blow.without_weapon = true
	blow.uses_stat_contest = false
	blow.melee = false
	blow.ability_modifier = thing.object.throw_damage_modifier * (WEAPON_TIMES if a_weapon_to(thrower) else 1)
	return blow


## Whoever `thing` strikes, thrown at `tile` by `thrower`: whoever is there, else the barrel of the map on it. Empty for open ground.
func struck_at(thrower: Dictionary, thing: Dictionary, tile: Vector2i) -> Array:
	var struck := battle._thrown_into(thing, thrower, tile)
	if struck.is_empty() and tile != thing.position:
		var barrel := stand_in_at(tile)
		if not barrel.is_empty():
			struck.append(barrel)
	return struck


## Where `thing` comes down, thrown at `tile` by `thrower` with `struck` there: on it, or the free tile nearest whoever it hit, on
## this side of any wall.
func comes_down_at(thrower: Dictionary, thing: Dictionary, tile: Vector2i, struck: Array) -> Vector2i:
	if struck.is_empty():
		return tile
	var walls := _walls_to(thrower)
	return battle._nearest_free_tile(thing, tile, 4, func(each): return _gets_to(thrower, each, walls))


## What throwing `thing` to `tile` would come to, with nothing thrown, rolled or broken: {"lands": where it comes down, "blow": blow_of's,
## "struck": [{"who", "damage", "hit" (Combat.predict_hit's, none for a barrel of the map)}], "breaks": whether it does there, "tiles":
## all the ground anything goes off over, "hurt": [{"who", "damage", "also"}] by what goes off, "shoves": Combat.foresee_shoves' entries}.
## Somebody the thrower cannot see is taken for empty air, so it never gives away where they stand.
func outcome(thrower: Dictionary, skill: SkillDefinition, thing: Dictionary, tile: Vector2i) -> Dictionary:
	var blow := blow_of(thrower, skill, thing)
	var found := {"lands": tile, "blow": blow, "struck": [], "breaks": not thing.object.survives_impact, "tiles": [], "hurt": [], "shoves": []}
	var so_far := _nothing_yet(found.shoves, {})
	for other in battle.combatants:
		if other.get("alive", false) and other.get("side", -1) != thrower.get("side", -2) and not other.has("object") and battle.hidden_from(thrower, other):
			_put_away(other, so_far)
	if thing.has("of_tile"):
		lifted[thing.of_tile] = true
	var struck := struck_at(thrower, thing, tile)
	found.lands = comes_down_at(thrower, thing, tile, struck)
	so_far.moved[thing.id] = [thing, thing.position]
	thing.position = found.lands
	for who in struck:
		if so_far.gone.has(who.id):
			continue
		var told := {"who": who, "damage": battle.tile_blow(thrower, blow) if who.has("of_tile") else 0}
		if not who.has("of_tile"):
			told["hit"] = battle.predict_hit(thrower, who, blow)
			# Thrown at them, it is not rolled for.
			told.hit.hit_chance = 100
			told.damage = int(told.hit.damage)
		found.struck.append(told)
		_loses(who, told.damage, so_far)
	if found.breaks:
		_goes(thing, so_far)
	found.tiles = so_far.tiles.keys()
	found.hurt = _harm_done(so_far)
	for id in so_far.moved:
		so_far.moved[id][0].position = so_far.moved[id][1]
	lifted.clear()
	return found


## Everybody and everything `thing` would strike or go off on, thrown at `tile` by `thrower`.
func caught_if_thrown(thrower: Dictionary, skill: SkillDefinition, thing: Dictionary, tile: Vector2i) -> Array:
	var comes := outcome(thrower, skill, thing, tile)
	var caught: Array = comes.struck.map(func(each): return each.who)
	for each in comes.hurt:
		if not caught.any(func(other): return is_same(other, each.who)):
			caught.append(each.who)
	return caught


## What the prompt says of `thing` before anything of where it goes: what it takes, how far and how hard, whom it is a weapon to, and
## whether it breaks. [{"text", "kind": "plain", "short" (what it lacks), "passive" or "breaks"}]. `refused` is what the prompt says already.
func throw_lines(thrower: Dictionary, skill: SkillDefinition, thing: Dictionary, refused: String, picking: bool) -> Array:
	var need := need_of(thing)
	if has_its_own_way(thing):
		return [] if refused == ITS_OWN_WAY % thing.name else [{"text": ITS_OWN_WAY % thing.name, "kind": "short"}]
	if need <= 0:
		return [] if refused == FIXED % thing.name else [{"text": FIXED % thing.name, "kind": "short"}]
	if not skill.throws_only_things and not a_weapon_to(thrower):
		return []
	var lines := []
	var physical := battle.stat_of(thrower, Stats.Type.PHYSICAL)
	if picking and refused != TOO_HEAVY % [thing.name, need, thrower.name, physical]:
		lines.append({"text": NEEDS % [need, thrower.name, physical], "kind": "plain" if physical >= need else "short"})
	if picking and physical >= need:
		lines.append({"text": GOES % reach_of(thrower, thing), "kind": "plain"})
		lines.append({"text": HITS % roundi(battle.power_behind(thrower, blow_of(thrower, skill, thing)) * blow_of(thrower, skill, thing).ability_modifier), "kind": "plain"})
		var weapon := _what_makes_a_weapon_of_it(thrower)
		if weapon != "":
			lines.append({"text": DOUBLED % weapon, "kind": "passive"})
	var breaks := BREAKS_AND_GOES_OFF if _goes_off(thing) else (_said_of_the_spill(BREAKS_AND_SPILLS, thing) if runs_out(thing) else BREAKS)
	lines.append({"text": STAYS_WHOLE if thing.object.survives_impact else breaks, "kind": "breaks"})
	return lines


## The passive of `thrower`'s that anything is a weapon by, by name, or "".
func _what_makes_a_weapon_of_it(thrower: Dictionary) -> String:
	for passive in battle.active_passives(thrower):
		if passive.throws_things:
			return passive.name
	return ""


## What the pointer says of `thing` with no move chosen (Combat.ground_said): who of the party could throw it, and how far.
func said_of(thing: Dictionary) -> Array:
	var need := need_of(thing)
	if need <= 0 or _kept_down(thing) == FIXED % thing.get("name", ""):
		return [NEVER_MOVED]
	var able := []
	for index in battle.groups[Combat.Group.PLAYERS]:
		var comb: Dictionary = battle.combatants[index]
		if comb.get("alive", false) and comb.skill_list.has(THROW) and reach_of(comb, thing) > 0:
			able.append(AS_FAR_AS % [comb.name, reach_of(comb, thing)])
	return [THROWN_BY % [need, "; ".join(able) if not able.is_empty() else NOBODY]]


## said_of's lines for `thing` among what is `said` already of its tile, under its name if it has one there. Nothing for {}.
func say_too(said: Array, thing: Dictionary):
	if thing.is_empty() or has_its_own_way(thing):
		return
	for entry in said:
		if entry.get("thing", false) and entry.title == thing.name:
			entry.lines.append_array(said_of(thing))
			return
	said.append({"title": thing.name, "hostile": false, "thing": true, "lines": said_of(thing)})


## The rows a studied `thing` has of this on its sheet (CharacterSheet._show_object): [[label, text]].
func sheet_rows(thing: Dictionary) -> Array:
	var need := need_of(thing)
	if has_its_own_way(thing):
		return []
	if need <= 0:
		return [[SHEET_THROW, NEVER_MOVED + "."]]
	var winds := []
	for key in SkillDatabase.skills:
		var skill: SkillDefinition = SkillDatabase.skills[key]
		if carries(skill):
			winds.append([wind_need(skill, thing), skill.name])
	winds.sort_custom(func(a, b): return a[0] < b[0] or (a[0] == b[0] and a[1] < b[1]))
	var breaks := _said_of_the_spill(SHEET_SPILLS, thing) if runs_out(thing) else SHEET_BREAKS
	return [[SHEET_THROW, SHEET_NEEDS % need],
		[SHEET_IMPACT, SHEET_IMPACT_SAYS % [_share(thing.object.throw_damage_modifier), SHEET_WHOLE if thing.object.survives_impact else breaks]],
		[SHEET_WINDS, ", ".join(winds.map(func(wind): return "%s %d" % [wind[1], wind[0]]))]]


## What `skill`'s tooltip has to add of this, in `user`'s hands.
func said_of_move(skill: SkillDefinition, user: Dictionary) -> Array:
	var lines := []
	if carries(skill):
		var main := main_of(user) if not user.is_empty() else int(Stats.Type.INTELLECT)
		lines.append(WIND_SAYS % [skill.moves_things, CLOSER if skill.moves_things_closer else AWAY, Stats.stat_name(main),
			AS_MUCH if is_equal_approx(skill.things_need, 1.0) else TIMES % _share(skill.things_need)])
	var weapon := _what_makes_a_weapon_of_it(user) if not user.is_empty() else ""
	if skill.throws_only_things or (skill.throws and weapon != ""):
		lines.append_array([MOVE_DISTANCE, MOVE_IMPACT])
		if weapon != "":
			lines.append(MOVE_DOUBLED % weapon)
	return lines


## 1.5 as "1.5" and 2.0 as "2".
static func _share(share: float) -> String:
	return String.num(share, 2)


## Whether `thing` breaking where it lands does anything to whoever is round it.
static func _goes_off(thing: Dictionary) -> bool:
	return not thing.object.survives_impact and thing.object.blast_radius > 0


## --- What runs out of it ---


## Whether `thing` leaves something on the ground as it breaks.
static func runs_out(thing: Dictionary) -> bool:
	return thing.object.spill_rounds > 0 and thing.object.costly_radius > 0


static func _said_of_the_spill(words: String, thing: Dictionary) -> String:
	return words % [thing.object.spill_name.to_lower(), thing.object.spill_rounds]


## `thing` has broken, whatever broke it (Combat._broken_up): the ground it made dear to cross stays so for a while, wherever it had come
## to, with nothing leaking any more (the designer, 2026-12-25, of the Tar Cauldron: "When it applies its effect it also breaks").
func spills(thing: Dictionary):
	if not runs_out(thing):
		return
	var ground := battle._tiles_within(thing, thing.object.costly_radius)
	if ground.is_empty():
		return
	var effect := EffectDefinition.new()
	effect.type = EffectDefinition.EffectType.ZONE
	effect.zone_costly = true
	effect.zone_cost_spares_fliers = thing.object.costly_spares_fliers
	effect.zone_colour = SPILT
	battle.lay_zone_of_nobodys(thing.object.spill_name, ground, effect, thing.object.spill_rounds)
	battle.update_information.emit(SPILLS % [thing.name, thing.object.spill_name.to_lower(), thing.object.spill_rounds])
	battle.controller.update_points_weight()
	battle.controller.queue_redraw()


## Whoever `thing` could strike or go off on, thrown to one or other of `tiles`.
func could_catch(thing: Dictionary, tiles: Array) -> Array:
	var open := {}
	for tile in tiles:
		open[tile] = true
	var reach: int = thing.object.blast_radius if _goes_off(thing) else 0
	return battle.combatants.filter(func(other): return other.get("alive", false) and not is_same(other, thing) and battle.tiles_of(other).any(func(tile):
		for dx in range(-reach, reach + 1):
			for dy in range(absi(dx) - reach, reach - absi(dx) + 1):
				if open.has(tile + Vector2i(dx, dy)):
					return true
		return false))


## `thrower` throws `thing` at `destination` (from Combat._hurl, for a thing): it lands, whoever it hits takes the impact, and then
## it breaks where it is and does whatever breaking it does - once - unless it Survives Impact.
func throw_thing(thrower: Dictionary, skill: SkillDefinition, thing: Dictionary, destination: Vector2i, end_turn_after: bool, as_secondary: bool):
	battle.controller.action_locked = true
	battle.game_ui.lock_action_buttons()
	await thrower.sprite.play_skill_and_wait(skill.animation)
	if not battle.still_running():
		return
	battle.play_skill_sound(skill, thrower)
	var blow := blow_of(thrower, skill, thing)
	if thing.has("of_tile"):
		lift([thing])
	var struck := struck_at(thrower, thing, destination)
	battle.update_information.emit(THROWS % [thrower.name, thing.name] if struck.is_empty() \
		else THROWS_AT % [thrower.name, thing.name, ", ".join(struck.map(func(other): return other.name))])
	var landing := comes_down_at(thrower, thing, destination, struck)
	var from: Vector2i = thing.position
	if landing != from:
		var thrown_from: Vector2 = MoveFeel.middle_of(battle, thing)
		thing.position = landing
		thing.sprite.position = battle.sprite_point(thing)
		battle.controller.reposition_combatant(from, landing)
		# Seen to get there before what it does is.
		await MoveFeel.thrown(battle, thing, thrown_from)
		if not battle.still_running():
			return
	battle.controller.action_locked = false
	battle.game_ui.refresh_action_buttons()
	battle._metric("thing_thrown", {"who": thrower, "thing": thing, "at": destination, "lands": landing, "struck": struck.duplicate()})
	for victim in struck:
		if victim.has("of_tile"):
			battle.hurt_tile(victim.of_tile, battle.tile_blow(thrower, blow), thrower, blow)
		elif victim.alive:
			if victim.has("object"):
				victim["broken_by"] = thrower
			for effect in blow.all_effects():
				battle.apply_effect(thrower, victim, effect, blow, false, 1.0)
	# What it hit may have gone off, and taken it along.
	if thing.alive and not thing.object.survives_impact:
		_breaks(thing, thrower)
	battle.sync_zones()
	battle.reveal_anyone_now_seen()
	await battle._hack_spends_action(thrower, as_secondary, end_turn_after)


## `thing` broken by `by`, whatever health it had.
func _breaks(thing: Dictionary, by: Dictionary):
	thing.hp = 0
	thing["broken_by"] = by
	battle.combatant_die(thing)


## --- Off the map ---


## The barrels `barrels` (stand-ins) lifted off the map: floor where they stood, and each a thing like any other from now on, with
## the health it had left, looking as the map drew it.
func lift(barrels: Array):
	if barrels.is_empty():
		return
	for barrel in barrels:
		var picture := picture_of(barrel)
		if picture != null:
			barrel.map_sprite = picture
			barrel.tint = Color.WHITE
	battle._lay_floor(barrels.map(func(barrel): return barrel.of_tile))
	for barrel in barrels:
		var tile: Vector2i = barrel.of_tile
		barrel.erase("of_tile")
		_stand_ins.erase(tile)
		if battle._studied_tiles.erase(tile):
			barrel["studied"] = true
		battle.add_mid_round(barrel, 1, tile)
		battle._strewn_is_destroyed(tile)


## tile -> the picture of the barrel on it.
var _pictures := {}


## The barrel `barrel` stands in for, as the map draws it (DepthView's own cut-out of it, or its slot), in the first of the two
## frames a still has, with nothing in the second. Null where the map is not drawn, and it looks as its definition says.
func picture_of(barrel: Dictionary) -> Texture2D:
	var view := DepthView.showing
	if not barrel.has("of_tile") or view == null or not is_instance_valid(view):
		return null
	var tile: Vector2i = barrel.of_tile
	if _pictures.has(tile):
		return _pictures[tile]
	_pictures[tile] = null
	var drawn: Dictionary = view._object_entry(tile)
	if drawn.is_empty() or drawn.texture == null:
		return null
	var cut: Image = drawn.texture.get_image()
	if cut == null or cut.is_empty():
		return null
	if cut.is_compressed():
		cut.decompress()
	cut = cut.get_region(Rect2i(drawn.source))
	cut.clear_mipmaps()
	cut.convert(Image.FORMAT_RGBA8)
	if drawn.get("flipped", false):
		cut.flip_x()
	var size := Vector2i(drawn.dest.size.round())
	if size.x <= 0 or size.y <= 0:
		return null
	cut.resize(size.x, size.y, Image.INTERPOLATE_BILINEAR)
	# About the middle of its tile, which is where a figure's picture is centred.
	var half := float(Grid.TILE_SIZE) * 0.5
	var at := Vector2(drawn.dest.position.x - drawn.x - half, drawn.dest.position.y - half)
	var frame := Vector2i(ceili(maxf(absf(at.x), absf(at.x + size.x))), ceili(maxf(absf(at.y), absf(at.y + size.y)))) * 2
	var sheet := Image.create(frame.x * 2, frame.y, false, Image.FORMAT_RGBA8)
	sheet.blit_rect(cut, Rect2i(Vector2i.ZERO, size), Vector2i((Vector2(frame) * 0.5 + at).round()))
	_pictures[tile] = ImageTexture.create_from_image(sheet)
	return _pictures[tile]


## --- Carried by a wind ---


## Whether `skill` carries things along. A Gate Nade of one does not (PROPOSAL): it is thrown, and has nobody's attribute behind it.
static func carries(skill: SkillDefinition) -> bool:
	return skill != null and skill.moves_things > 0 and not skill is ItemDefinition


## What `caster`'s main attribute has to reach to carry `thing` along with `skill`.
static func wind_need(skill: SkillDefinition, thing: Dictionary) -> int:
	return ceili(need_of(thing) * skill.things_need - 0.0001)


## `caster`'s main attribute, by Stats.Type: what moves things by magic.
static func main_of(caster: Dictionary) -> int:
	return int(caster.get("main_stat", Stats.Type.INTELLECT))


## Why `skill` of `caster`'s would leave `thing` where it is, or "".
func wind_refusal(caster: Dictionary, skill: SkillDefinition, thing: Dictionary) -> String:
	if need_of(thing) <= 0:
		return WIND_FIXED
	var kept := _kept_down(thing)
	if kept != "":
		return kept.left(1).to_lower() + kept.substr(1)
	var main := main_of(caster)
	var has := battle.stat_of(caster, main)
	var need := wind_need(skill, thing)
	return WIND_NEEDS % [need, Stats.stat_name(main), caster.name, has] if has < need else ""


## The things among `targets`, and the barrels of the map on `tiles`, that `skill` of `caster`'s lands on.
func _under(skill: SkillDefinition, tiles: Array, targets: Array) -> Array:
	if not carries(skill):
		return []
	var found := targets.filter(func(target): return target.has("object") and target.get("alive", false) and not target.get("illusion", false))
	if not skill.deals_damage or skill.targets_ally:
		return found
	for tile in tiles:
		var barrel := stand_in_at(tile)
		if not barrel.is_empty():
			found.append(barrel)
	return found


## Where each of `things` goes, carried by `skill` of `caster`'s, one after another, each finding those before it already gone: the
## furthest first when they are blown away, so nothing runs into what is on its way too, and the nearest first when they are drawn
## in. [{"thing", "from", "walk" (Combat.shove_walk's), "at" (what stopped it stands there), "pulling"}]. Leaves everything where it
## has come to, on the positions alone: put_down ends it.
func _plan(caster: Dictionary, skill: SkillDefinition, things: Array) -> Array:
	var pulling := skill.moves_things_closer
	var order := things.duplicate()
	order.sort_custom(func(a, b):
		var near := battle.distance_to(caster, a.position)
		var far := battle.distance_to(caster, b.position)
		if near != far:
			return near < far if pulling else near > far
		return a.position.y < b.position.y or (a.position.y == b.position.y and a.position.x < b.position.x))
	var moves := []
	for thing in order:
		var from: Vector2i = thing.position
		var walk := battle.shove_walk(caster, thing, skill.moves_things, pulling, skill)
		var at: Vector2i = walk.to + walk.direction
		# A barrel still on the map is hit as anything else in the way is: it is not only a wall to it.
		if walk.wall:
			var barrel := stand_in_at(at)
			if not barrel.is_empty() and not is_same(barrel, thing):
				walk.into = barrel
				walk.wall = false
		moves.append({"thing": thing, "from": from, "walk": walk, "at": at, "pulling": pulling})
		if walk.to != from:
			thing.position = walk.to
			# A barrel is a thing among the others from the moment it leaves its tile, and one that stays is still the map's.
			if thing.has("of_tile"):
				lifted[thing.of_tile] = true
				battle.combatants.append(thing)
				_standing.append(thing)
	return moves


## Takes the stand-ins out from among the combatants again, a plan played out and everybody put back.
func put_down():
	for barrel in _standing:
		barrel.position = barrel.of_tile
		for i in range(battle.combatants.size() - 1, -1, -1):
			if is_same(battle.combatants[i], barrel):
				battle.combatants.remove_at(i)
				break
	_standing.clear()
	lifted.clear()


## `skill` of `attacker`'s, landing on `tiles` and on `targets`, carries along what it can before it does anything else (Combat's
## _use_skill, _fire_readied and _release_wind). The roll to hit each thing that would go is made here, since whatever is missed
## stays, and is kept in `rolled` by id for the blow, which does not roll again; a barrel of the map is never missed, as ever.
## Returns what went, for land.
func carry(attacker: Dictionary, skill: SkillDefinition, tiles: Array, targets: Array, rolled: Dictionary) -> Array:
	if not carries(skill):
		return []
	var going := []
	for thing in _under(skill, tiles, targets):
		var stays := wind_refusal(attacker, skill, thing)
		if stays != "":
			if need_of(thing) > 0:
				battle.update_information.emit(HELD_AGAINST % [thing.name, stays])
			continue
		if not thing.has("of_tile") and not skill.uses_stat_contest:
			rolled[thing.id] = (battle.rng.randi() % 100) < battle.hit_chance(attacker, skill, thing)
			if not rolled[thing.id]:
				continue
		going.append(thing)
	if going.is_empty():
		return []
	var moves := _plan(attacker, skill, going)
	for move in moves:
		move.thing.position = move.from
	put_down()
	var gone := moves.filter(func(move): return move.walk.to != move.from)
	var barrels := gone.filter(func(move): return move.thing.has("of_tile"))
	lift(barrels.map(func(move): return move.thing))
	for move in barrels:
		move["off_the_map"] = true
	var furthest := 0
	for move in gone:
		furthest = maxi(furthest, battle.get_position_distance(move.from, move.walk.to))
		battle._shove_moves(attacker, move.thing, move.pulling, move.walk)
	battle._metric("things_carried", {"by": attacker, "skill": skill, "moves": moves})
	# Seen to get there before what breaks them does, and nothing else begun meanwhile.
	if furthest > 0 and MoveFeel.shown():
		var was_locked: bool = battle.controller.action_locked
		battle.controller.action_locked = true
		await battle.get_tree().create_timer(CombatantSprite.skid_seconds(furthest)).timeout
		if battle.still_running():
			battle.controller.action_locked = was_locked
	return moves


## The blow of `skill` having landed on everybody and everything it caught, what is left of it for what it carried (`moves`): the
## blow itself on each barrel that was a tile of the map as it was aimed, for what it does to one; then, for whatever something
## stopped, what that does to it and to what it was - each once, however many ran into it, and nothing to what is broken already.
func land(attacker: Dictionary, skill: SkillDefinition, moves: Array):
	if skill.deals_damage and not skill.targets_ally:
		var blow := battle.tile_blow(attacker, skill)
		for move in moves:
			if move.get("off_the_map", false) and move.thing.alive:
				var barrel: Dictionary = move.thing
				var element: int = battle.effective_damage_type(attacker, skill.damage_type)
				barrel["broken_by"] = attacker
				battle.lose_hp(barrel, blow, element, attacker)
				battle.show_damage(barrel, blow, element, true)
				battle.update_information.emit(battle.thing_hurt_line(barrel.name, blow, attacker, skill))
				battle.update_combatants.emit(battle.combatants)
				if barrel.hp <= 0:
					battle.combatant_die(barrel)
	var effect := push_of(skill)
	var impact := battle.shove_impact(attacker, effect, skill, skill.moves_things_closer, false)
	var done := []
	for move in moves:
		if not _stopped(move):
			continue
		if not move.pulling:
			MoveFeel.thud(battle, MoveFeel.middle_of(battle, move.thing))
		if impact <= 0:
			continue
		var into: Dictionary = move.walk.into
		_bump(attacker, move.thing, effect, impact, skill, OBSTACLE if into.is_empty() else RAN_INTO % into.name, done)
		if not into.is_empty():
			_bump(attacker, into, effect, impact, skill, RUN_INTO % move.thing.name, done)


static func _stopped(move: Dictionary) -> bool:
	return move.walk.wall or not move.walk.into.is_empty()


## The shove `skill` gives a thing: its own Push, or for a wind that shoves nobody one that lands as hard (CARRIED_SHARE).
func push_of(skill: SkillDefinition) -> EffectDefinition:
	for effect in skill.all_effects():
		if effect != null and effect.type == EffectDefinition.EffectType.PUSH:
			return effect
	var made := EffectDefinition.new()
	made.type = EffectDefinition.EffectType.PUSH
	made.knockback_distance = skill.moves_things
	made.damage_modifier = CARRIED_SHARE
	made.min_amount = 1
	made.max_amount = 1
	return made


## What running into something, or being run into, takes off `who`: nothing off what does not break, or a reinforced thing that
## `skill` of `attacker`'s does nothing to either.
func bump_on(attacker: Dictionary, who: Dictionary, effect: EffectDefinition, impact: int, skill: SkillDefinition) -> int:
	if impact <= 0 or (who.has("object") and (not who.object.breakable or (Combat.reinforced(who) and not battle.breaks_wall(attacker, skill)))):
		return 0
	return battle._collision_hurts(attacker, who, effect, impact)


func _bump(attacker: Dictionary, who: Dictionary, effect: EffectDefinition, impact: int, skill: SkillDefinition, how: String, done: Array):
	if done.any(func(other): return is_same(other, who)):
		return
	done.append(who)
	var hurts := bump_on(attacker, who, effect, impact, skill)
	if hurts <= 0:
		return
	if who.has("of_tile"):
		battle.hurt_tile(who.of_tile, hurts, attacker)
		return
	if not who.get("alive", false):
		return
	if who.has("object"):
		who["broken_by"] = attacker
	battle._take_collision_damage(attacker, who, effect, impact, how)


## --- Foreseen ---
##
## What a move would come to, for whoever is aiming it: played out on the positions alone, in the order the real thing goes in, so
## that whatever breaks goes off there and then, whom that throws may break something else, and nothing is hurt, broken or set off
## twice. Everybody is put back afterwards, by whoever began it (Combat.foresee_shoves, outcome).


## What has been foreseen so far: {"foreseen": the shoves, as Combat.foresee_shoves tells them, "moved": id -> [who, where they
## really are], "taken": id -> what they have lost, "gone": the ids of whoever that is the end of, "tiles": the ground anything goes
## off over, as keys, "hurt": id -> what that does to them}.
static func _nothing_yet(foreseen: Array, moved: Dictionary) -> Dictionary:
	return {"foreseen": foreseen, "moved": moved, "taken": {}, "gone": {}, "tiles": {}, "hurt": {}}


## `who` out of the way of what follows.
static func _put_away(who: Dictionary, so_far: Dictionary):
	if not so_far.moved.has(who.id):
		so_far.moved[who.id] = [who, who.position]
	who.position = Combat.NO_AREA


## `who` loses `amount`: what that is the end of goes, a thing going off first (Combat.combatant_die).
func _loses(who: Dictionary, amount: int, so_far: Dictionary):
	if amount <= 0 or so_far.gone.has(who.id):
		return
	so_far.taken[who.id] = int(so_far.taken.get(who.id, 0)) + amount
	if not Combat.fells(who, so_far.taken[who.id]):
		return
	if who.has("object"):
		_goes(who, so_far)
	else:
		so_far.gone[who.id] = true
		_put_away(who, so_far)


## `thing` broken where it stands now, and whatever it does as it goes, as Combat.set_off has it: each it catches is hurt in turn,
## anything that breaks going off before the next of them is, and then they are thrown, the furthest first.
func _goes(thing: Dictionary, so_far: Dictionary):
	if so_far.gone.has(thing.id):
		return
	so_far.gone[thing.id] = true
	var object: BattleObjectDefinition = thing.object
	if object.blast_radius > 0 and (object.blast_damage > 0 or object.blast_condition != null or object.blast_push > 0):
		for tile in battle._tiles_within(thing, object.blast_radius):
			so_far.tiles[tile] = true
		var caught: Array = battle._caught_by_blast(thing, object.blast_hits).filter(func(who): return not so_far.gone.has(who.id))
		for who in caught:
			if so_far.gone.has(who.id):
				continue
			var told: Dictionary = so_far.hurt.get(who.id, {"who": who, "damage": 0, "also": []})
			so_far.hurt[who.id] = told
			var lost := blast_on(thing, who)
			told.damage += lost
			_loses(who, lost, so_far)
			var leaves := object.blast_condition
			if leaves != null and not so_far.gone.has(who.id) and not battle.immune_to_condition(who, leaves) and not told.also.has(leaves.display_name):
				told.also.append(leaves.display_name)
		if object.blast_push > 0:
			caught.sort_custom(func(a, b): return battle.distance_to(a, Combat.nearest_tile_of(thing, a.position)) > battle.distance_to(b, Combat.nearest_tile_of(thing, b.position)))
			for who in caught:
				# A thing is thrown by no wind but the four that carry things.
				if not so_far.gone.has(who.id) and not who.has("object"):
					foresee_shoved(thing, who, object.blast_push, false, Combat._blast_throw(object), null, so_far)
	if runs_out(thing):
		for tile in battle._tiles_within(thing, object.costly_radius):
			so_far.tiles[tile] = true
	if thing.has("of_tile"):
		lifted[thing.of_tile] = true
	_put_away(thing, so_far)


## What going off does to whom: [{"who", "damage", "also" (the conditions, named)}].
static func _harm_done(so_far: Dictionary) -> Array:
	return so_far.hurt.values().filter(func(told): return told.damage > 0 or not told.also.is_empty())


## What the blast of `thing` does to `who`, as Combat.hit_by_the_arena has it.
func blast_on(thing: Dictionary, who: Dictionary) -> int:
	var object: BattleObjectDefinition = thing.object
	if object.blast_damage <= 0 or (who.has("object") and not who.object.breakable):
		return 0
	return battle.resisted_damage(who, object.blast_damage_type, Stats.final_damage(float(object.blast_damage),
		battle.damage_taken_multiplier(who, object.blast_damage_type), battle.stat_of(who, Stats.Type.DEFENSE)))


## `who` shoved or dragged by `shover`, as Combat.apply_knockback has it: told among the shoves, and what stops them hurting them
## first and then whoever or whatever it was.
func foresee_shoved(shover: Dictionary, who: Dictionary, distance: int, pulling: bool, effect: EffectDefinition, skill: SkillDefinition, so_far: Dictionary):
	var one := []
	battle._foresee_one(shover, who, distance, pulling, effect, skill, one, so_far.moved)
	if one.is_empty():
		return
	var shove: Dictionary = one[0]
	if shove.over_the_edge:
		so_far.gone[who.id] = true
		_put_away(who, so_far)
	else:
		_loses(who, shove.damage, so_far)
		if not shove.into.is_empty():
			if so_far.gone.has(shove.into.id):
				shove.bump = 0
			_loses(shove.into, shove.bump, so_far)
	_tell(shove, so_far.foreseen)


## `shove` told among `foreseen`: with whatever is told of them already, but for one that ended against something, since an entry can
## name only one that was run into.
static func _tell(shove: Dictionary, foreseen: Array):
	var told := {}
	for entry in foreseen:
		if is_same(entry.who, shove.who):
			told = entry
	if told.is_empty() or told.wall or not told.into.is_empty():
		foreseen.append(shove)
		return
	if shove.stays != "":
		if told.steps == 0:
			told.stays = shove.stays
			told.held_by = shove.held_by
		return
	for key in ["pulled", "to", "wall", "into", "at", "damage", "bump", "slid", "over_the_edge"]:
		told[key] = shove[key]
	told.steps += shove.steps
	if shove.dazes != "":
		told.dazes = shove.dazes


## What aiming `skill` at `aim`, and landing on `targets`, would carry along, for Combat.foresee_shoves to play the rest out on: an
## entry each in `foreseen`, everything left where it would come to and noted in `moved`, until foresee_shoves puts it all back and
## calls put_down. Answers what foresee_struck, foresee_shoved and foresee_the_landing go on with.
func foresee(attacker: Dictionary, skill: SkillDefinition, targets: Array, aim: Vector2i, foreseen: Array, moved: Dictionary) -> Dictionary:
	var so_far := _nothing_yet(foreseen, moved)
	var under := _under(skill, _area(attacker, skill, targets, aim), targets)
	var going := []
	for thing in under:
		var stays := wind_refusal(attacker, skill, thing)
		if stays != "":
			battle._entry_for(thing, foreseen)["stays"] = stays
		else:
			going.append(thing)
	var moves := _plan(attacker, skill, going)
	for move in moves:
		var thing: Dictionary = move.thing
		if move.walk.to != move.from and not moved.has(thing.id):
			moved[thing.id] = [thing, move.from]
		var entry := battle._entry_for(thing, foreseen)
		entry.from = move.from
		entry.to = move.walk.to
		entry.steps = battle.get_position_distance(move.from, move.walk.to)
		entry.pulled = move.pulling
		if not move.pulling and _stopped(move):
			entry.wall = move.walk.wall
			entry.into = move.walk.into
			entry.at = move.at
	so_far["moves"] = moves
	so_far["barrels"] = under.filter(func(thing): return thing.has("of_tile"))
	return so_far


## The blow of `skill` landing on `target`, in its turn among whoever it lands on. False once there is nothing left of them to shove:
## felled by it, or by what went off before it got to them.
func foresee_struck(attacker: Dictionary, skill: SkillDefinition, target: Dictionary, so_far: Dictionary) -> bool:
	if not so_far.gone.has(target.id) and skill.deals_damage:
		_loses(target, int(battle.predict_hit(attacker, target, skill).damage), so_far)
	return not so_far.gone.has(target.id)


## The rest of it, the blow having landed on everybody (land): the blow on each barrel of the map it caught, and then what running
## into something does, to each once. Everything that went off by then is kept with the first entry as "sets_off" ({"tiles", "hurt"}).
func foresee_the_landing(attacker: Dictionary, skill: SkillDefinition, so_far: Dictionary):
	if skill.deals_damage and not skill.targets_ally:
		for barrel in so_far.barrels:
			_loses(barrel, battle.tile_blow(attacker, skill), so_far)
	var effect := push_of(skill)
	var impact := battle.shove_impact(attacker, effect, skill, skill.moves_things_closer, false, false)
	var done := []
	for move in so_far.moves:
		if move.pulling or not _stopped(move):
			continue
		var entry := battle._entry_for(move.thing, so_far.foreseen)
		entry.damage = _once(attacker, move.thing, effect, impact, skill, done, so_far)
		if not move.walk.into.is_empty():
			entry.bump = _once(attacker, move.walk.into, effect, impact, skill, done, so_far)
	if not so_far.tiles.is_empty() and not so_far.foreseen.is_empty():
		so_far.foreseen[0]["sets_off"] = {"tiles": so_far.tiles.keys(), "hurt": _harm_done(so_far)}


func _once(attacker: Dictionary, who: Dictionary, effect: EffectDefinition, impact: int, skill: SkillDefinition, done: Array, so_far: Dictionary) -> int:
	if done.any(func(other): return is_same(other, who)):
		return 0
	done.append(who)
	if so_far.gone.has(who.id):
		return 0
	var hurts := bump_on(attacker, who, effect, impact, skill)
	_loses(who, hurts, so_far)
	return hurts


## The tiles `skill` of `attacker`'s would come down on aimed at `aim`: but for the one under whoever a blow at one lands on, whose
## barrel it leaves alone (Combat._use_skill). None without an aim (the AI, weighing whom it shoves).
func _area(attacker: Dictionary, skill: SkillDefinition, targets: Array, aim: Vector2i) -> Array:
	if aim == Combat.NO_AREA or (battle.lands_on_one(attacker, skill) and not targets.is_empty()):
		return []
	return battle.get_impact_tiles(skill, Combat.nearest_tile_of(attacker, aim), aim, Combat.terrain_class(attacker),
		attacker.get("size", Sizes.Size.HUMAN), attacker)
