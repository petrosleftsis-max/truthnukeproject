extends Node2D
class_name MapElements
## What the elements do on a map, with no fight on (the designer, 2026-12-10, of docs/proposals_2026-12-04_elements.md: 2.4 "Outside
## of combat, they can use Water Spike on a burning tile and extinguish it and any flames connected to it in an aoe of 3 tiles.
## Outside of combat, fire spreads every 10 seconds", and 6 "I like them all do em"). ExplorationScene makes one on every map
## (`elements`). OutsideMoves asks it what a move aimed on the map would do (does) and has it done (lands), for a move that hits
## nobody:
## - **Fire** lights a lamp gone out, sets ground that burns alight (the TileSet's Burns) and melts ice.
## - **Water** puts out a lit lamp, and a fire with every flame joined to it within DOUSE_TILES.
## - **Wind and pressure** whose area touches a fire set all of that area alight.
## - **Ice** freezes the water it lands on, and what is joined to it within FREEZE_TILES, to walk over.
## - **Plasma** stills a magic sensor for SENSOR_SECONDS.
##
## A fire here goes by beats of SPREAD_SECONDS (as a fight's goes by rounds - Combat "Fire on the ground"): on each, it goes onto what
## burns beside it and a tile down a strong wind, and what has burned BURNS_BEATS of them is burnt out. It hurts whoever of the party
## stands in it, gives light, and a guard who sees it comes to beat it out. BurningGround is a fire placed on the map.
##
## - **Ice** is gone in a minute, or under fire, and cracks for its last ten seconds (THIN_BEATS; creaks). Whoever stands on it as it
##   goes falls in, guards and bodies too (_gives_way; the designer, 2026-12-10: "have them fall under. If it's deep water for now have
##   them simply die"): into the shallows with a splash, into deep water for good - one of the party is fallen, as in a fight
##   (ExplorationScene.drown), a guard is gone from the map (StealthWatch.goes_under). Nobody flying is on it.
##
## All of it is kept in Campaign.map_elements by map - {"fire": {tile: {"left", "blown"}}, "burnt": {tile: true}, "ice": {tile: left},
## "placed": true} - so it is saved, sent to whoever joins, and carried into a fight on the map's own ground (Combat._begin_fires).
## Only the host's map moves it on (Net.follows). Every number is PROPOSAL; the flames are drawn here until there is a picture.

## How long between one beat of a fire and the next (the designer's ten seconds), how many beats a tile burns, and how many tiles the
## wind carries a fire past what feeds it.
const SPREAD_SECONDS := 10.0
const BURNS_BEATS := 2
const BLOWN_MOST := 3
## A fire that feeds itself: never counted down.
const FOREVER := -1
## How far from the tile struck water puts out flames joined to it (the designer's three tiles), and how far ice goes.
const DOUSE_TILES := 3
const FREEZE_TILES := 3
## How many beats ice holds on a map - a minute.
const ICE_BEATS := 6
## How long plasma stills a sensor.
const SENSOR_SECONDS := 20.0
## What a fire takes of somebody's health for each second they stand in it, never the last of it.
const HURTS_SHARE := 0.1
const HURTS_EVERY := 1.0
## How far round a burning tile it is bright, and dim.
const BRIGHT_TILES := 1.5
const DIM_TILES := 3.5
## How far off a guard makes out a fire.
const SEEN_TILES := 10.0
## How many beats the floor a sluice leaves is wet - a minute (Wet floor).
const WET_BEATS := 6
## With how many beats left ice is thin: cracked to look at, and creaking.
const THIN_BEATS := 1
## How far off somebody falling through it is heard.
const FALL_NOISE_TILES := 8.0
## The party's pace in snow deep enough to cost a fight's steps twice (Light.DEEP_SNOW; the designer's 70%).
const SNOW_PACE := 0.7

const FIRE_PICTURE := "res://art/fx/ground_fire.png"
const SIDES: Array[Vector2i] = [Vector2i.RIGHT, Vector2i.LEFT, Vector2i.DOWN, Vector2i.UP]

## The map (ExplorationScene) this belongs to.
var scene: Node = null
var _beat := SPREAD_SECONDS
var _hurt_in := 0.0
## What was drawn and lit last, to know when Campaign's has changed (a joiner's comes from the host).
var _shown := 0
## The tiles of ice given over to walking now; the water (tile -> its WaterPatch, or null for the TileSet's own) and the ground that
## burns, as look_again read them.
var _walked_ice := {}
var _water := {}
var _dry := {}
## What stands for each fire a guard could notice: first tile -> Node2D (StealthWatch's "fire" oddity).
var _marks := {}


func _ready():
	z_as_relative = false
	z_index = ExplorationParty.PARTY_Z_BOTTOM - 2
	look_again()
	_light_what_is_placed()
	_show()


func _tile_map() -> TileMap:
	return scene.get("_tile_map") if scene != null else null


## What this map keeps: made as first asked for.
func record() -> Dictionary:
	var path: String = scene.map_path()
	if not Campaign.map_elements.has(path):
		Campaign.map_elements[path] = {"fire": {}, "burnt": {}, "ice": {}, "wet": {}, "placed": false}
	return Campaign.map_elements[path]


func burning(tile: Vector2i) -> bool:
	return record().fire.has(tile)


## The water and the ground that burns there are now, as the map stands: asked again when a sluice has let some of it go, or a room
## has shifted.
func look_again():
	_water = {}
	_dry = {}
	var map: Node = scene.get_node_or_null(ExplorationScene.MAP_NODE)
	var tile_map := _tile_map()
	if map == null or tile_map == null:
		return
	for tile in tile_map.get_used_cells(0):
		if Combat.water_on(tile_map, tile) != Combat.Water.NONE:
			_water[tile] = null
		if Combat.burns_on(tile_map, tile):
			_dry[tile] = true
	for patch in map.find_children("*", "WaterPatch", true, false):
		if not patch.drained:
			for tile in patch.covers(patch.first_tile(tile_map)):
				_water[tile] = patch
	# Fire the water has come up under is out.
	var fires: Dictionary = record().fire
	var drowned := fires.keys().filter(func(tile): return _water.has(tile))
	for tile in drowned:
		fires.erase(tile)
	if not drowned.is_empty():
		sound(&"fire_out", drowned[0])
		if is_inside_tree():
			_show()


## --- Wet floor ---
##
## The floor a sluice's water leaves is wet for WET_BEATS (the designer, 2026-12-10: "i like all"): whoever walks on it leaves wet prints
## for a while after, fire on it burns half as long, and ice freezes it as it does water. Walked on all the same, frozen or not: there is
## nothing under that ice to fall into. A fight on the map's ground has it wet too (Combat "Levers and sluices").

## Tile -> beats left. Not in a map's record from before there was any.
func _wet() -> Dictionary:
	var kept := record()
	if not kept.has("wet"):
		kept["wet"] = {}
	return kept.wet


## The water has been let go from `tiles`: the ice on it gone, the floor wet.
func let_go(tiles: Array):
	var kept := record()
	for tile in tiles:
		kept.ice.erase(tile)
	look_again()
	for tile in tiles:
		if not water_at(tile):
			_wet()[tile] = WET_BEATS
	_show()


## Whether `tile` is floor wet from water let out, and not frozen over.
func wet_floor_at(tile: Vector2i) -> bool:
	return not water_at(tile) and _wet().has(tile) and not record().ice.has(tile)


## How wet the wettest of `tiles` is still, 0 to 1.
func wet_share(tiles: Array) -> float:
	var most := 0
	for tile in tiles:
		most = maxi(most, int(_wet().get(tile, 0)))
	return clampf(float(most) / WET_BEATS, 0.0, 1.0)


## The WaterPatch at `tile`, or null.
func _patch_at(tile: Vector2i) -> WaterPatch:
	var patch = _water.get(tile)
	return patch if patch != null and is_instance_valid(patch) else null


## Whether there is water at `tile`, frozen over or not.
func water_at(tile: Vector2i) -> bool:
	return _water.has(tile)


## Whether somebody at `tile` is wading: water there, not ice.
func wading_at(tile: Vector2i) -> bool:
	if not water_at(tile) or record().ice.has(tile):
		return false
	var patch := _patch_at(tile)
	return patch == null or not patch.frozen


## --- What a move does ---

## The elements `skill` is of here: what its damage lands as, and Ice for anything that leaves them Frozen, as in a fight
## (Combat.freezes_water).
static func elements_of(skill: SkillDefinition) -> Array:
	var found := []
	for effect in skill.all_effects():
		if effect != null and effect.type == EffectDefinition.EffectType.CONDITION and not effect.applies_to_caster and effect.condition != null \
				and (effect.condition == Combat.FROZEN_WATER or effect.condition == Combat.FROZEN_WATER.raised_form) and not Damage.Type.ICE in found:
			found.append(Damage.Type.ICE)
	for effect in skill.all_effects():
		if effect != null and effect.type in [EffectDefinition.EffectType.DAMAGE, EffectDefinition.EffectType.DAMAGE_OVER_TIME, EffectDefinition.EffectType.PUSH] \
				and not effect.damage_type in found:
			found.append(effect.damage_type)
	if skill.deals_damage and found.all(func(type): return type == Damage.Type.ICE) and not skill.damage_type in found:
		found.append(skill.damage_type)
	return found


## What `skill` landing on `tiles`, aimed at `aim`, would do here, by kind: {"lights": [lamps], "douses": [lamps], "puts_out": [tiles],
## "burns": [tiles], "freezes": [tiles], "melts": [tiles], "stills": [sensors]} - only those there are any of.
func does(skill: SkillDefinition, tiles: Array, aim: Vector2i) -> Dictionary:
	var found := {}
	if skill == null or skill.targets_ally:
		return found
	var struck := tiles.duplicate()
	if not aim in struck:
		struck.append(aim)
	var kept := record()
	for element in elements_of(skill):
		match element:
			Damage.Type.FIRE:
				_add(found, "lights", _lamps_at(struck, false))
				_add(found, "burns", struck.filter(func(tile): return _catches(tile)))
				_add(found, "melts", struck.filter(func(tile): return kept.ice.has(tile)))
			Damage.Type.WATER:
				_add(found, "douses", _lamps_at(struck, true))
				_add(found, "puts_out", _joined(struck, DOUSE_TILES, func(tile): return kept.fire.has(tile)))
			Damage.Type.WIND, Damage.Type.PRESSURE:
				if struck.size() > 1 and struck.any(func(tile): return kept.fire.has(tile)):
					_add(found, "burns", struck.filter(func(tile): return not kept.fire.has(tile) and _takes_fire(tile)))
			Damage.Type.ICE:
				# Thin ice is made good again.
				_add(found, "freezes", _joined(struck, FREEZE_TILES, func(tile): return (water_at(tile) or _wet().has(tile)) and int(kept.ice.get(tile, 0)) <= THIN_BEATS))
			Damage.Type.PLASMA:
				_add(found, "stills", _sensors_at(struck))
	return found


static func _add(found: Dictionary, what: String, more: Array):
	if not more.is_empty():
		found[what] = found.get(what, []) + more


## What `does` found, in words, for the one aiming: "Lights the lamp", "Freezes the water".
static func said(found: Dictionary) -> String:
	var parts := []
	for what in found:
		parts.append({
			"lights": "lights what has gone out", "douses": "puts out the light", "puts_out": "puts out the fire", "burns": "sets the ground alight",
			"freezes": "freezes the water to walk on", "melts": "melts the ice", "stills": "stills the sensor for %d seconds" % int(SENSOR_SECONDS),
		}[what])
	return ", ".join(parts)


## Whether a move of `skill`'s elements could do anything at all on this map, wherever it was aimed.
func could_do_something(skill: SkillDefinition) -> bool:
	if skill == null or skill.targets_ally:
		return false
	var kept := record()
	for element in elements_of(skill):
		match element:
			Damage.Type.FIRE:
				if not kept.ice.is_empty() or _any_lamp(false) or _anything_burns():
					return true
			Damage.Type.WATER:
				if not kept.fire.is_empty() or _any_lamp(true):
					return true
			Damage.Type.WIND, Damage.Type.PRESSURE:
				if not kept.fire.is_empty() and skill.aoe_radius > 0:
					return true
			Damage.Type.ICE:
				if _any_water():
					return true
			Damage.Type.PLASMA:
				if not _sensors().is_empty():
					return true
	return false


## `skill` of `key`'s has landed: what does() said is done. Returns the lines for the log.
func lands(key: String, skill: SkillDefinition, tiles: Array, aim: Vector2i) -> Array:
	var found := does(skill, tiles, aim)
	var lines := []
	var watch = scene.get("stealth")
	if watch != null and not is_instance_valid(watch):
		watch = null
	var kept := record()
	for lamp in found.get("lights", []):
		_set_light(lamp, true, watch)
		lines.append("The lamp catches, and burns again.\n")
	for lamp in found.get("douses", []):
		_set_light(lamp, false, watch)
		if not (lamp is Lamp and watch != null):
			lines.append("The light goes out with a hiss.\n")
	if found.has("puts_out"):
		for tile in found.puts_out:
			kept.fire.erase(tile)
		lines.append("The water puts out the fire.\n")
		sound(&"fire_out", found.puts_out[0])
	if found.has("melts"):
		for tile in found.melts:
			kept.ice.erase(tile)
		lines.append("The ice melts.\n")
	if found.has("burns"):
		for tile in found.burns:
			_catch(tile, 0)
		lines.append("The ground catches fire.\n" if not elements_of(skill).has(Damage.Type.WIND) and not elements_of(skill).has(Damage.Type.PRESSURE) \
			else "The wind throws the fire over everything it reached.\n")
		sound(&"fire_catches", found.burns[0])
	if found.has("freezes"):
		for tile in found.freezes:
			kept.ice[tile] = ICE_BEATS
		lines.append("The water freezes over: it will hold for a minute.\n")
		sound(&"water_freezes", found.freezes[0])
	for sensor in found.get("stills", []):
		if watch != null:
			watch.still(sensor, SENSOR_SECONDS)
			lines.append("The plasma runs through the sensor: it goes dark for %d seconds.\n" % int(SENSOR_SECONDS))
	if not found.is_empty():
		_show()
	if found.has("melts"):
		_gives_way(found.melts)
	return lines


## --- Ice ---

## Whether the water at `tile`, under ice or not, is deep.
func deep_at(tile: Vector2i) -> bool:
	if not water_at(tile):
		return false
	var patch := _patch_at(tile)
	return patch.deep if patch != null else Combat.water_on(_tile_map(), tile) == Combat.Water.DEEP


## What is frozen, for the view: tile -> whether it is thin (LightView.ice_now). The season's ice too (WaterPatch).
func ice_shown() -> Dictionary:
	var shown := {}
	var kept := record()
	for tile in kept.ice:
		shown[tile] = int(kept.ice[tile]) <= THIN_BEATS
	for tile in _water:
		if not shown.has(tile):
			var patch := _patch_at(tile)
			if patch != null and patch.frozen:
				shown[tile] = patch.thin()
	return shown


## The ice on `tiles` creaks: it will not hold much longer.
func creaks(tiles: Array):
	if tiles.is_empty():
		return
	sound(&"ice_cracks", tiles[0])
	if not scene.flying() and _of_the_party_on(tiles).any(func(key): return deep_at(_tile_of_key(key))):
		scene.log_message("[color=orange]The ice creaks under you: it will not hold much longer.[/color]\n")


func _tile_of_key(key: String) -> Vector2i:
	var sprite = scene.party.sprite_for(key) if scene.party != null else null
	return Vector2i(-99999, -99999) if sprite == null else _tile_map().local_to_map(_tile_map().to_local(sprite.global_position))


func _of_the_party_on(tiles: Array) -> Array:
	return Campaign.living_party().filter(func(key): return _tile_of_key(key) in tiles)


## The ice on `tiles` has gone, the water there as it was: whoever stood on it falls in.
func _gives_way(tiles: Array):
	var struck := []
	var lost := []
	var watch = scene.get("stealth")
	var tile_map := _tile_map()
	# The season may have that water frozen still.
	var open := tiles.filter(wading_at)
	if watch != null and is_instance_valid(watch):
		for guard in watch.guards.duplicate():
			if is_instance_valid(guard) and not watch.is_stashed(guard):
				var tile := tile_map.local_to_map(tile_map.to_local(guard.global_position))
				if tile in open:
					struck.append(tile)
					if not Net.follows():
						if deep_at(tile):
							watch.goes_under(guard)
						else:
							_splash(guard.sprite, guard.global_position, 0.6)
	if not scene.flying():
		for key in _of_the_party_on(open):
			var tile := _tile_of_key(key)
			struck.append(tile)
			if deep_at(tile):
				lost.append(key)
			else:
				_splash(scene.party.sprite_for(key), tile_map.to_global(tile_map.map_to_local(tile)), 0.6)
				scene.log_message("[color=yellow]%s[/color] falls through the ice into the shallows.\n" % Campaign.display_name_of(key))
	LightView.ice_breaks_at(struck)
	var familiar = scene.familiar_keeper.familiar if scene.familiar_keeper != null else null
	if familiar != null and is_instance_valid(familiar) and familiar.perched_on == null and not Net.follows():
		var tile := tile_map.local_to_map(tile_map.to_local(familiar.global_position))
		if tile in open and deep_at(tile) and not familiar.form.flies():
			_splash(null, familiar.global_position, 0.4)
			scene.familiar_keeper.dismiss("The ice goes from under the %s, and it is gone.\n" % familiar.form.name.to_lower())
	if not lost.is_empty() and not Net.follows():
		scene.drown(lost)


## Somebody goes into the water at `at`: the ice breaking, the splash seen and heard, guards coming to look.
func _splash(sprite, at: Vector2, strength: float):
	MapFeel.sound(&"ice_breaks", lerpf(-12.0, -5.0, strength), 1.0, at)
	MapFeel.spawn(self, &"splash", to_local(at), {"strength": strength})
	LightView.land_in_water(at + Vector2(0.0, Grid.TILE_SIZE * 0.42), strength)
	if sprite != null and is_instance_valid(sprite):
		sprite.drop_in()
	var watch = scene.get("stealth")
	if watch != null and is_instance_valid(watch) and not watch.puppet:
		watch.make_noise(at, FALL_NOISE_TILES * strength, true)


## --- Fire ---

## Whether a fire lit on `tile` by a move takes: ground that burns, not burning and not burnt out.
func _catches(tile: Vector2i) -> bool:
	var kept := record()
	return _dry.has(tile) and not kept.burnt.has(tile) and not kept.fire.has(tile) and _takes_fire(tile)


## Whether fire can lie on `tile` at all: open ground, no water on it.
func _takes_fire(tile: Vector2i) -> bool:
	var tile_map := _tile_map()
	if tile_map == null or tile_map.get_cell_source_id(0, tile) == -1 or water_at(tile):
		return false
	return not scene._blocking.has(tile) and not scene._shut.has(tile)


func _catch(tile: Vector2i, blown: int, left: int = BURNS_BEATS):
	# Half as long on a wet floor.
	if left != FOREVER and wet_floor_at(tile):
		left = maxi(ceili(left / 2.0), 1)
	record().fire[tile] = {"left": left, "blown": blown}


## The fires placed on the map, lit as it is first opened - and never again: put out, they stay out.
func _light_what_is_placed():
	var kept := record()
	if kept.placed or Net.follows():
		return
	kept.placed = true
	var map: Node = scene.get_node_or_null(ExplorationScene.MAP_NODE)
	if map == null:
		return
	for ground in map.find_children("*", "BurningGround", true, false):
		for tile in ground.covers(_tile_map()):
			if _takes_fire(tile):
				_catch(tile, 0, FOREVER if ground.feeds_itself else BURNS_BEATS)


func _under_the_sky(tile: Vector2i) -> bool:
	if Campaign.map_ambient != Light.Ambient.OUTDOORS:
		return false
	var map_light = scene.get("light")
	return map_light == null or map_light.under_the_sky(tile)


func _raining() -> bool:
	return Light.rain_loudness(Campaign.sky_now()) >= Light.SOME_RAIN


## One beat of everything here: fires go on and burn out, ice wears away.
func beat():
	var kept := record()
	# Only a strong wind carries it, as in a fight.
	var windy: bool = Campaign.map_ambient == Light.Ambient.OUTDOORS and float(Campaign.sky_now().get("wind", 0.0)) >= Light.STRONG_WIND
	var wind: Vector2i = Campaign.wind_now() if windy else Vector2i.ZERO
	var rain := _raining()
	var catching := {}
	for tile in kept.fire:
		var fire: Dictionary = kept.fire[tile]
		var rained_on := rain and _under_the_sky(tile)
		if not rained_on:
			for side in SIDES:
				if _catches(tile + side) and not (rain and _under_the_sky(tile + side)):
					catching[tile + side] = 0
			if wind != Vector2i.ZERO and int(fire.blown) < BLOWN_MOST:
				var next: Vector2i = tile + wind
				if not kept.fire.has(next) and not catching.has(next) and _takes_fire(next) and _under_the_sky(tile) and _under_the_sky(next):
					catching[next] = int(fire.blown) + 1
		if int(fire.left) != FOREVER:
			# Rain puts it out twice as fast.
			fire.left = int(fire.left) - (2 if rained_on else 1)
	for tile in kept.fire.keys():
		if int(kept.fire[tile].left) != FOREVER and int(kept.fire[tile].left) <= 0:
			kept.fire.erase(tile)
			if _dry.has(tile):
				kept.burnt[tile] = true
	for tile in catching:
		_catch(tile, catching[tile])
	if not catching.is_empty():
		sound(&"fire_catches", catching.keys()[0])
	for tile in _wet().keys():
		_wet()[tile] = int(_wet()[tile]) - 1
		if int(_wet()[tile]) <= 0:
			_wet().erase(tile)
	var gone := []
	var thin := []
	for tile in kept.ice.keys():
		kept.ice[tile] = int(kept.ice[tile]) - 1
		if int(kept.ice[tile]) <= 0:
			kept.ice.erase(tile)
			gone.append(tile)
		elif int(kept.ice[tile]) == THIN_BEATS:
			thin.append(tile)
	_show()
	creaks(thin)
	_gives_way(gone)


func _process(delta: float):
	if scene == null or _tile_map() == null:
		return
	var kept := record()
	if not kept.fire.is_empty() and DisplayServer.get_name() != "headless":
		queue_redraw()
	# A joiner is told how things stand by the host.
	if Net.follows():
		if _stamp() != _shown:
			_show()
		return
	if kept.fire.is_empty() and kept.ice.is_empty() and _wet().is_empty():
		_beat = SPREAD_SECONDS
		return
	# Nothing goes on while everybody is held: a conversation, a menu, a catch.
	if scene.is_holding():
		return
	_beat -= delta
	if _beat <= 0.0:
		_beat += SPREAD_SECONDS
		beat()
	_hurt_in -= delta
	if _hurt_in <= 0.0 and not kept.fire.is_empty():
		_hurt_in = HURTS_EVERY
		_burn_the_party()


## Whoever of the party stands in a fire loses HURTS_SHARE of their health, never the last of it.
func _burn_the_party():
	var tile_map := _tile_map()
	for key in Campaign.living_party():
		var sprite = scene.party.sprite_for(key) if scene.party != null else null
		if sprite == null or not burning(tile_map.local_to_map(tile_map.to_local(sprite.global_position))):
			continue
		if scene.flying():
			continue
		var most := Campaign._full_health(key)
		Campaign.strain(key, maxi(roundi(most * HURTS_SHARE), 1))
		scene.log_message("The fire burns [color=red]%s[/color].\n" % Campaign.display_name_of(key))
		MapFeel.spawn(self, &"smoke", to_local(sprite.global_position), {})
		scene._refresh_party_panel()


## The flames joined to `tile`, a guard's to beat out: every one within DOUSE_TILES of it.
func beaten_out(tile: Vector2i):
	var kept := record()
	for each in _joined([tile] + SIDES.map(func(side): return tile + side), DOUSE_TILES, func(at): return kept.fire.has(at)):
		kept.fire.erase(each)
	sound(&"fire_out", tile)
	_show()


## What burns, as light (ExplorationScene.relight_map): one for every other tile, so a whole burning field is not a hundred of them.
func lights() -> Array:
	var found := []
	var kept := record()
	for tile in kept.fire:
		if posmod(tile.x + tile.y, 2) == 0 or not SIDES.any(func(side): return kept.fire.has(tile + side)):
			found.append({"tile": tile, "bright": BRIGHT_TILES, "dim": DIM_TILES, "colour": Color(1.0, 0.6, 0.25), "flickers": true})
	return found


## --- Pace ---

## The share of their pace somebody at `at` has for what lies on the ground: deep snow under the open sky, thinner in the lee of a
## wall as in a fight.
func pace_at(at: Vector2) -> float:
	if Campaign.map_ambient != Light.Ambient.OUTDOORS or scene.flying():
		return 1.0
	var lying: Dictionary = Campaign.ground_now()
	if float(lying.get("snow", 0.0)) < Light.DEEP_SNOW:
		return 1.0
	var tile_map := _tile_map()
	var tile := tile_map.local_to_map(tile_map.to_local(at))
	if not _under_the_sky(tile):
		return 1.0
	var walls := func(there: Vector2i) -> bool: return scene._blocking_fliers.has(there)
	return SNOW_PACE if float(Light.lying_on(lying, tile, Campaign.wind_now(), walls).snow) >= Light.DEEP_SNOW else 1.0


## --- Lamps, sensors, and what is joined to what ---

## Every lamp and other flame on `tiles` that is lit, or not (`lit`), and may be changed. One on a wall counts from the tile it
## lights too.
func _lamps_at(tiles: Array, lit: bool) -> Array:
	var tile_map := _tile_map()
	return _flames(lit).filter(func(lamp):
		if tile_map.local_to_map(tile_map.to_local(lamp.global_position)) in tiles:
			return true
		return lamp is LightSource and lamp.light_tile(tile_map) in tiles)


func _any_lamp(lit: bool) -> bool:
	return not _flames(lit).is_empty()


func _flames(lit: bool) -> Array:
	var map: Node = scene.get_node_or_null(ExplorationScene.MAP_NODE)
	if map == null:
		return []
	var found := []
	for lamp in map.find_children("*", "Lamp", true, false):
		if lamp.lit == lit and lamp.can_be_put_out:
			found.append(lamp)
	for light in map.find_children("*", "LightSource", true, false):
		if light.lit == lit and not light.opening:
			found.append(light)
	return found


func _set_light(lamp: Node, lit: bool, watch):
	if lamp is Lamp:
		if lit:
			lamp.set_lit(true)
			if watch != null:
				watch._remove_oddity(lamp)
				watch._relight()
			else:
				scene.relight_map()
		elif watch != null:
			watch.put_out(lamp, true)
		else:
			lamp.set_lit(false)
			scene.relight_map()
		return
	lamp.lit = lit
	lamp.queue_redraw()
	if watch != null:
		watch._relight()
	else:
		scene.relight_map()


func _sensors() -> Array:
	var watch = scene.get("stealth")
	if watch == null or not is_instance_valid(watch):
		return []
	return watch.guards.filter(func(guard): return is_instance_valid(guard) and guard.kind == Guard.Kind.SENSOR and not guard.switched_off())


func _sensors_at(tiles: Array) -> Array:
	var tile_map := _tile_map()
	return _sensors().filter(func(guard): return tile_map.local_to_map(tile_map.to_local(guard.global_position)) in tiles)


func _anything_burns() -> bool:
	return _dry.keys().any(_catches)


func _any_water() -> bool:
	return not _water.is_empty() or not _wet().is_empty()


## Every tile `is_one` says yes to that is joined side by side to one of `from` and within `reach` tiles of it, those among `from`
## that are one included.
func _joined(from: Array, reach: int, is_one: Callable) -> Array:
	var found := {}
	for start in from:
		if not is_one.call(start):
			continue
		var edge := [start]
		var seen := {start: true}
		while not edge.is_empty():
			var tile: Vector2i = edge.pop_back()
			found[tile] = true
			for side in SIDES:
				var next: Vector2i = tile + side
				if seen.has(next) or maxi(absi(next.x - start.x), absi(next.y - start.y)) > reach or not is_one.call(next):
					continue
				seen[next] = true
				edge.append(next)
	return found.keys()


## --- Shown ---

func _stamp() -> int:
	return hash([record().fire.keys(), record().burnt.keys(), record().ice.keys()])


## The map made to match what it keeps: ice walked on, light, what guards could notice, and the drawing.
func _show():
	_shown = _stamp()
	var kept := record()
	for tile in kept.ice:
		if not _walked_ice.has(tile):
			_walked_ice[tile] = true
			scene.set_tile_opened(tile, true)
			if _patch_at(tile) != null and _patch_at(tile).deep:
				scene.set_tile_shut(tile, false)
			# The guards' routes go over it too.
			Actors.refresh_tile(tile)
	for tile in _walked_ice.keys():
		if not kept.ice.has(tile):
			_walked_ice.erase(tile)
			# Frozen by the season as well, it is the patch's to open and shut.
			var patch := _patch_at(tile)
			if patch != null and patch.frozen:
				continue
			scene.set_tile_opened(tile, false)
			if patch != null and patch.deep and water_at(tile):
				scene.set_tile_shut(tile, true)
			Actors.refresh_tile(tile)
	_mark_the_fires()
	scene.relight_map()
	queue_redraw()


## One mark to each fire joined up, for a guard to notice and see to (StealthWatch's oddities). One that feeds itself is meant to be there.
func _mark_the_fires():
	var watch = scene.get("stealth")
	if watch == null or not is_instance_valid(watch) or Net.follows():
		return
	var kept := record()
	for tile in _marks.keys():
		if not kept.fire.has(tile):
			if is_instance_valid(_marks[tile]):
				watch._remove_oddity(_marks[tile])
				_marks[tile].queue_free()
			_marks.erase(tile)
	var taken := {}
	for tile in _marks:
		for each in _joined([tile], 99, func(at): return kept.fire.has(at)):
			taken[each] = true
	for tile in kept.fire:
		if taken.has(tile):
			continue
		var all := _joined([tile], 99, func(at): return kept.fire.has(at))
		for each in all:
			taken[each] = true
		if all.any(func(at): return int(kept.fire[at].left) == FOREVER):
			continue
		var mark := Node2D.new()
		mark.name = "FireMark"
		add_child(mark)
		mark.global_position = _tile_map().to_global(_tile_map().map_to_local(tile))
		_marks[tile] = mark
		watch._add_oddity(mark, "fire", SEEN_TILES)


## What a guard calls put right: the fire marked by `mark` beaten out, and whatever is joined to it near by.
func see_to(mark: Node2D):
	var tile_map := _tile_map()
	beaten_out(tile_map.local_to_map(tile_map.to_local(mark.global_position)))


func sound(slot: StringName, tile: Vector2i):
	var tile_map := _tile_map()
	MapFeel.sound(slot, -8.0, 1.0, tile_map.to_global(tile_map.map_to_local(tile)))


func _draw():
	var tile_map := _tile_map()
	if tile_map == null or scene == null:
		return
	var size := float(Grid.TILE_SIZE)
	var kept := record()
	for tile in kept.burnt:
		var at := to_local(tile_map.to_global(tile_map.map_to_local(tile)))
		draw_rect(Rect2(at - Vector2.ONE * size * 0.5, Vector2.ONE * size), Color(0.07, 0.06, 0.06, 0.55))
	var now := Time.get_ticks_msec() / 1000.0
	for tile in kept.fire:
		var at := to_local(tile_map.to_global(tile_map.map_to_local(tile)))
		draw_rect(Rect2(at - Vector2.ONE * size * 0.5, Vector2.ONE * size), Color(0.95, 0.38, 0.1, 0.3))
		if MoveFeel.draw_picture(self, FIRE_PICTURE, at, 0.0, 1.0, Color.WHITE, fposmod(now + tile.x * 0.37 + tile.y * 0.61, 1.0)):
			continue
		# Until there is a picture: tongues of flame that rise and fall, each at its own time.
		for i in 5:
			var turn: float = now * (5.0 + i * 0.7) + tile.x * 1.7 + tile.y * 2.3 + i * 1.9
			var foot: Vector2 = at + Vector2((i - 2) * size * 0.17, size * (0.36 - 0.13 * (i % 2)))
			var high: float = size * (0.34 + 0.13 * sin(turn) + 0.07 * sin(turn * 2.3))
			var lean: float = sin(turn * 0.7) * size * 0.05
			var half := size * 0.1
			draw_colored_polygon(PackedVector2Array([foot + Vector2(-half, 0), foot + Vector2(lean, -high), foot + Vector2(half, 0)]), Color(1.0, 0.45, 0.12, 0.85))
			draw_colored_polygon(PackedVector2Array([foot + Vector2(-half * 0.5, 0), foot + Vector2(lean * 0.6, -high * 0.55), foot + Vector2(half * 0.5, 0)]), Color(1.0, 0.85, 0.4, 0.9))
