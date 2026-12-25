extends Node
## Levers and sluices in a fight (the designer, 2026-12-10: "i like all"; docs/proposals_2026-12-04_elements.md "The drain, further", 3).
## Loaded by path, no class_name; Combat.sluices, made as the fight reads its water (Combat._begin_water). Every number PROPOSAL.
##
## A fight on a map's own ground has that map's levers in it (Campaign.map_levers), where they stand: anybody of the party beside one
## may pull it, a secondary action (Pull Lever, data/skills/common/pull_lever.tres; Combat.secondary_grants, refusal, pull). What it
## turns - the Sluice of its flag, and the one that flows into - goes over ROUNDS rounds, half at the top of each, the rim first, or
## coming back the deepest first. As it goes, whoever stands in what is left is drawn a tile towards the drain. The floor it leaves is
## wet for WET_ROUNDS: fire on it burns half as long, and ice freezes it. Water coming up carries whoever stands where it is too deep to
## the nearest dry ground, soaked; nobody drowns by it. The next round's tiles are marked on the board and said in the prompt.
## Nobody of the other side pulls one, and nothing here rolls.
##
## The ground is made floor all at once as the water begins to go, and water all at once when it has come back: what is still deep
## meanwhile is the fight's own say (Combat._water, _patch_deep), and the view draws the water over it (SluiceWater).

const SluiceWater := preload("res://exploration/SluiceWater.gd")
const SluiceBed := preload("res://exploration/SluiceBed.gd")

const PULL_SKILL := "pull_lever"
const ROUNDS := 2
const WET_ROUNDS := 3
const STEP_SECONDS := 2.2
const LEVER_PICTURE := "res://art/fx/sluice/lever.png"

var combat: Node = null
## tile -> the flag its lever turns.
var levers := {}
## [{"sluice", "fills", "steps": [[tile]]}]: the water on its way, what goes at each round's top, the next first.
var going: Array = []
## Wet floor: tile -> the round it is dry by.
var wet := {}
var _waters := {}
var _beds := {}
var _marks: Node2D = null
var _root: Node = null
var _tile_map: TileMap = null


## The fight's ground is read: its levers found, and the floor still wet from the map.
func begin(terrain: Node, tile_map: TileMap):
	_root = terrain
	_tile_map = tile_map
	levers = {}
	going = []
	wet = {}
	for shown in _waters.values() + _beds.values() + [_marks]:
		if shown != null and is_instance_valid(shown):
			shown.queue_free()
	_waters = {}
	_beds = {}
	_marks = null
	if terrain == null or tile_map == null:
		return
	var sluices := terrain.find_children("*", "Sluice", true, false)
	if sluices.is_empty():
		return
	if combat._on_the_maps_ground(terrain):
		for lever in Campaign.map_levers:
			var met: bool = (lever.needs == "" or Campaign.flag(lever.needs)) and (lever.hacked == "" or Campaign.flag(lever.hacked))
			if met and sluices.any(func(sluice): return not sluice.is_fed() and sluice.flag == lever.flag):
				levers[lever.tile] = lever.flag
		var kept: Dictionary = Campaign.map_elements.get(Campaign.current_map, {}).get("wet", {})
		for tile in kept:
			if combat.water_at(tile) == Combat.Water.NONE:
				wet[tile] = combat.round_number + clampi(ceili(float(kept[tile]) / 2.0), 1, WET_ROUNDS)
	if not LightView.shown():
		return
	for sluice in sluices:
		_beds[sluice] = SluiceBed.dress(sluice, tile_map, terrain)
		tile_map.add_child(_beds[sluice])
		if _beds[sluice].afloat != null:
			tile_map.add_child(_beds[sluice].afloat)
		if sluice.dry and sluice.pool(tile_map, terrain).keys().any(func(tile): return wet.has(tile)):
			_water_of(sluice, false).only_wet(_wetness(sluice))
		_in_order(sluice)
	if not levers.is_empty():
		_marks = _Levers.new()
		_marks.name = "Levers"
		_marks.sluices = self
		tile_map.add_child(_marks)


## --- Pulling one ---

static func pulls(skill: SkillDefinition) -> bool:
	return skill != null and skill.all_effects().any(func(effect): return effect != null and effect.type == EffectDefinition.EffectType.PULL_LEVER)


## Whether `comb` is somebody who could ever pull a lever here: one of the party, with one to pull.
func offers(comb: Dictionary) -> bool:
	return not levers.is_empty() and comb.get("side", 1) == Combat.Group.PLAYERS and not comb.has("summoner") and not comb.has("object") \
		and not comb.get("illusion", false)


## The lever beside `comb`, or null.
func lever_by(comb: Dictionary):
	for tile in levers:
		if combat.rect_gap(combat.rect_of(comb), Rect2i(tile, Vector2i.ONE)) <= 2 and _beside(comb, tile):
			return tile
	return null


## On it or right by it, corners too.
func _beside(comb: Dictionary, tile: Vector2i) -> bool:
	var near: Vector2i = combat.nearest_tile_of(comb, tile)
	return maxi(absi(near.x - tile.x), absi(near.y - tile.y)) <= 1


## Why `comb` cannot pull one now, or "".
func refusal(comb: Dictionary) -> String:
	if levers.is_empty():
		return "There is no lever here"
	if comb.has("riding") or combat.is_inside(comb) or lever_by(comb) == null:
		return "Walk next to the lever first"
	if not going.is_empty():
		return "The water is still going"
	return ""


## `comb` pulls the lever beside them.
func pull(comb: Dictionary):
	var at = lever_by(comb)
	if at == null:
		return
	var flag: String = levers[at]
	combat.update_information.emit("[color=yellow]%s[/color] pulls the lever.\n" % comb.name)
	MapFeel.sound(&"lever", -5.0, 1.0, _tile_map.to_global(_tile_map.map_to_local(at)))
	if Campaign.flag(flag):
		Campaign.clear_flag(flag)
	else:
		Campaign.set_flag(flag)
	for sluice in _root.find_children("*", "Sluice", true, false):
		if sluice.turned_by() == flag and sluice.dry_now() != sluice.dry:
			_sets_going(sluice)
	if _marks != null:
		_marks.queue_redraw()
	combat.controller.queue_redraw()


## The water of `sluice` told to go, or to come back, from the next round's top.
func _sets_going(sluice: Sluice):
	var order: Array = sluice.going_order(_tile_map, _root)
	var fills := not sluice.dry_now()
	if fills:
		order.reverse()
	var steps := []
	var share := ceili(float(order.size()) / ROUNDS)
	for i in ROUNDS:
		steps.append(order.slice(i * share, mini((i + 1) * share, order.size())))
	going.append({"sluice": sluice, "fills": fills, "steps": steps})
	if sluice.is_fed():
		combat.update_information.emit("It %s somewhere else as it does.\n" % ("comes up" if fills else "goes down"))
	else:
		combat.update_information.emit("The water will %s over the next %d rounds, %s.\n" % [
			"come back" if fills else "drain away", ROUNDS, "the deepest place first" if fills else "the edges first, and draw whoever is in it towards the drain"])


## What goes, or floods, as the next round begins: {"dries": [tile], "floods": [tile]}.
func next_to_change() -> Dictionary:
	var next := {"dries": [], "floods": []}
	for water in going:
		next["floods" if water.fills else "dries"].append_array(water.steps[0])
	return next


## --- The water going ---

func round_begins():
	for tile in wet.keys():
		if int(wet[tile]) <= combat.round_number:
			wet.erase(tile)
	_keep_the_floors_wet()
	if going.is_empty():
		return
	# Away before it comes up: nobody is carried onto ground that floods in the same breath.
	for water in going:
		if not water.fills:
			_goes(water)
	for water in going:
		if water.fills:
			_comes(water)
	_frame()
	going = going.filter(func(water): return not water.steps.is_empty())
	if DepthView.showing != null and is_instance_valid(DepthView.showing):
		DepthView.showing.build()
	if combat.light_view != null and is_instance_valid(combat.light_view):
		combat.light_view._gather_the_water()
	combat._fire_off_the_water()
	combat._water_changed()


func _goes(water: Dictionary):
	var sluice: Sluice = water.sluice
	var first: bool = not sluice.dry
	_draw_them_in(sluice)
	var tiles: Array = water.steps.pop_front()
	var was: Dictionary = {}
	if first:
		# Floor, all of it; what has yet to go is still water by the fight's say.
		for tile in sluice.lay(_tile_map, _root):
			combat.controller.retile(tile)
		was = sluice._was
		for later in water.steps:
			for tile in later:
				if int(combat._water.get(tile, 0)) == Combat.Water.DEEP:
					combat._patch_deep[tile] = true
					combat.controller.shut_to_walkers(tile, not combat.iced.has(tile))
	for tile in tiles:
		combat._water.erase(tile)
		combat._patch_deep.erase(tile)
		combat.iced.erase(tile)
		combat.controller.retile(tile)
		combat.controller.shut_to_walkers(tile, false)
		wet[tile] = combat.round_number + WET_ROUNDS
	combat.update_information.emit("The water goes down.\n" if not water.steps.is_empty() else "The last of the water goes.\n")
	MapFeel.sound(&"sluice", -8.0)
	_show(sluice, was, false, water.steps)
	if water.steps.is_empty():
		_remember_it_wet(sluice)


func _comes(water: Dictionary):
	var sluice: Sluice = water.sluice
	var first: bool = water.steps.size() == ROUNDS
	var pool := sluice.pool(_tile_map, _root)
	var tiles: Array = water.steps.pop_front()
	var flooded := []
	for tile in tiles:
		combat._water[tile] = pool[tile]
		wet.erase(tile)
		if pool[tile] == Combat.Water.DEEP:
			combat._patch_deep[tile] = true
			combat.controller.shut_to_walkers(tile, true)
			flooded.append(tile)
	combat.update_information.emit("The water rises.\n" if not water.steps.is_empty() else "The water is back.\n")
	MapFeel.sound(&"sluice", -8.0)
	combat.controller.refresh_occupancy()
	_carry_out(flooded)
	var shown := _show(sluice, sluice._was, true, water.steps) if LightView.shown() else null
	if not water.steps.is_empty():
		return
	if shown == null:
		_is_water_again(sluice)
	else:
		shown.over.connect(_is_water_again.bind(sluice), CONNECT_ONE_SHOT)


## The ground of `sluice` is water to look at and to read again, the last of it back.
func _is_water_again(sluice: Sluice):
	if _tile_map == null or not is_instance_valid(_tile_map) or not is_instance_valid(sluice):
		return
	for tile in sluice.lay(_tile_map, _root):
		combat.controller.retile(tile)
		if combat._patch_deep.has(tile):
			combat.controller.shut_to_walkers(tile, not combat.iced.has(tile))
	if combat.light_view != null and is_instance_valid(combat.light_view):
		combat.light_view._gather_the_water()
	combat.controller.refresh_occupancy()
	if combat.get_current_combatant().get("alive", false):
		combat.controller.update_points_weight()


## Whoever stands in the water of `sluice` drawn a tile towards its drain, the nearest to it first.
func _draw_them_in(sluice: Sluice):
	var to: Vector2i = sluice.drain_tile(_tile_map, _root)
	var pool := sluice.pool(_tile_map, _root)
	var there: Array = combat.combatants.filter(func(comb): return combat.in_water(comb) \
		and combat._wet_tiles(comb).any(func(tile): return pool.has(tile)))
	there.sort_custom(func(a, b):
		var left := Vector2(combat.nearest_tile_of(a, to)).distance_squared_to(Vector2(to))
		var right := Vector2(combat.nearest_tile_of(b, to)).distance_squared_to(Vector2(to))
		return left < right if not is_equal_approx(left, right) else a.get("id", 0) < b.get("id", 0))
	for comb in there:
		if combat.immune_to(comb, Immunity.Kind.SHOVED):
			combat.shrug_off(comb, Immunity.name_of(Immunity.Kind.SHOVED))
			continue
		if combat.stays_put(comb):
			continue
		var near: Vector2i = combat.nearest_tile_of(comb, to)
		if near == to:
			continue
		var way: Vector2i = combat.get_octant_direction(near, to)
		var walk: Dictionary = combat._shoved_to(comb, way, 1)
		# Never over an edge, and nothing hurt by stopping: only drawn along.
		if walk.to == comb.position or walk.get("over_the_edge", false):
			continue
		combat._shove_moves({"name": "The water", "side": -1}, comb, true, walk)


## Whoever stands on `flooded`, too deep now: carried to the nearest ground with room for them, soaked.
func _carry_out(flooded: Array):
	for comb in combat._standing_over(flooded):
		var from: Vector2i = comb.position
		var to: Vector2i = combat._nearest_free_tile(comb, from, 14)
		if to != from:
			comb.position = to
			combat.controller.reposition_combatant(from, to)
			combat._carried_off(comb, from)
			combat._break_holds_on(comb)
		combat.update_information.emit("The water carries [color=yellow]%s[/color] off.\n" % comb.name)
		combat.put_condition(comb, Combat.SOAKED, combat.stored_duration(comb, Combat.SOAKED), "the water", true)


## Drained in a fight on the map's ground, the floor is wet there still as the party comes back to it.
func _remember_it_wet(sluice: Sluice):
	var kept: Dictionary = Campaign.map_elements.get(Campaign.current_map, {})
	if kept.is_empty() or not combat._on_the_maps_ground(_root):
		return
	if not kept.has("wet"):
		kept["wet"] = {}
	for tile in sluice.pool(_tile_map, _root):
		kept.wet[tile] = MapElements.WET_BEATS


## --- To look at ---

## Whether the floor at `tile` is wet from water let out.
func wet_at(tile: Vector2i) -> bool:
	return wet.has(tile) and not combat.iced.has(tile) and combat.water_at(tile) == Combat.Water.NONE


func _wetness(sluice: Sluice) -> float:
	var most := 0
	for tile in sluice.pool(_tile_map, _root):
		most = maxi(most, int(wet.get(tile, 0)) - combat.round_number)
	return clampf(float(most) / WET_ROUNDS, 0.0, 1.0)


func _keep_the_floors_wet():
	for sluice in _waters:
		var water = _waters[sluice]
		if water != null and is_instance_valid(water) and is_instance_valid(sluice):
			water.damp_wanted = _wetness(sluice)


## The drawing of the water of `sluice`, as the ground under it is floor.
func _water_of(sluice: Sluice, fills: bool, was: Dictionary = {}) -> Node2D:
	var before = _waters.get(sluice)
	if before != null and is_instance_valid(before):
		before.queue_free()
	var water: Node2D = SluiceWater.new()
	water.sluice = sluice
	water.start(_tile_map, was if not was.is_empty() else sluice._was, sluice.patches(_tile_map, _root), fills, _wetness(sluice) if fills else 0.0)
	water.damp_wanted = _wetness(sluice)
	_waters[sluice] = water
	_tile_map.add_child(water)
	if _beds.has(sluice):
		_beds[sluice].water = water
	_in_order(sluice)
	return water


## As much of the water of `sluice` gone, or back, as leaves `later` to come.
func _show(sluice: Sluice, was: Dictionary, fills: bool, later: Array) -> Node2D:
	if not LightView.shown():
		return null
	var water = _waters.get(sluice)
	if water == null or not is_instance_valid(water) or water.filling != fills or not water.waits():
		water = _water_of(sluice, fills, was)
	var level := 0.0 if fills else 1.0
	if not later.is_empty():
		# What is dry for now, going or coming, is the rim.
		var dry := {}
		for tile in sluice.pool(_tile_map, _root):
			if combat._water.get(tile, Combat.Water.NONE) == Combat.Water.NONE:
				dry[tile] = true
		level = water.level_after(dry)
	water.damp_wanted = maxf(_wetness(sluice), 0.01)
	water.run_to(level, STEP_SECONDS)
	return water


## Over the floor, under everything that stands: what lies on it, the water, what floats.
func _in_order(sluice: Sluice):
	var bed = _beds.get(sluice)
	if bed != null and bed.afloat != null:
		_tile_map.move_child(bed.afloat, 0)
	var water = _waters.get(sluice)
	if water != null and is_instance_valid(water):
		_tile_map.move_child(water, 0)
	if bed != null:
		_tile_map.move_child(bed, 0)


## The water in view as it goes, the nearest of it to where the view is; the next turn's glide takes the view on.
var _framed := false


func _frame():
	if not LightView.shown() or not combat._view_moves() or combat.game_ui == null or not combat.game_ui.has_method("map_view_rect"):
		return
	var rect := Rect2i()
	var nearest := INF
	for water in going:
		var here: Rect2i = water.sluice.covers(_tile_map)
		var far: float = combat.camera.position.distance_to(Grid.tile_to_world(here.get_center()))
		if far < nearest:
			nearest = far
			rect = here
	combat.camera.frame([Grid.tile_to_world(rect.position), Grid.tile_to_world(rect.end - Vector2i.ONE)], combat.game_ui.map_view_rect())
	_framed = true


## Waited for before the next turn, if the view went to the water: it is seen to go.
func let_it_be_seen():
	if not _framed:
		return
	_framed = false
	combat._nobodys_board()
	await combat.get_tree().create_timer(STEP_SECONDS).timeout
	if is_instance_valid(combat) and combat.still_running():
		combat._end_the_frame()
		if combat.controller != null:
			combat.controller.action_locked = false


## What `tile` has of all this, for the prompt with no move chosen (Combat.ground_said).
func said(tile: Vector2i) -> Array:
	var lines := []
	if levers.has(tile):
		var back: bool = Campaign.flag(levers[tile])
		lines.append({"title": "Lever", "hostile": false, "thing": false, "lines": ["Pulled from beside it, a secondary action",
			"The water is on its way" if not going.is_empty() else ("Lets the water %s over %d rounds" % ["back in" if back else "out", ROUNDS])]})
	for water in going:
		if water.steps[0].has(tile):
			lines.append({"title": "The water", "hostile": false, "thing": false,
				"lines": ["Comes up here as the next round begins" if water.fills else "Is gone from here as the next round begins"]})
	if wet_at(tile):
		var left: int = int(wet[tile]) - combat.round_number
		lines.append({"title": "Wet floor", "hostile": false, "thing": false, "lines": ["Fire on it burns half as long", "Ice freezes it over",
			"Dry in %d round%s" % [left, "" if left == 1 else "s"]]})
	return lines


## The levers, drawn: a placeholder until there is a picture in its slot (a plate with the handle up, then down).
class _Levers extends Node2D:
	var sluices: Node = null

	func _ready():
		z_as_relative = false

	func _draw():
		for tile in sluices.levers:
			var at: Vector2 = sluices._tile_map.map_to_local(tile)
			var down: bool = Campaign.flag(sluices.levers[tile])
			var picture := MoveFeel.picture(LEVER_PICTURE)
			if picture != null:
				var half := Vector2(picture.get_width() / 2.0, picture.get_height())
				draw_texture_rect_region(picture, Rect2(at - Vector2(half.x, half.y) / 2.0, half), Rect2(Vector2(half.x if down else 0.0, 0.0), half))
				continue
			draw_rect(Rect2(at + Vector2(-42, -14), Vector2(84, 40)), Color(0.2, 0.21, 0.24))
			draw_rect(Rect2(at + Vector2(-42, -14), Vector2(84, 40)), Color(0.5, 0.53, 0.58), false, 4.0)
			draw_rect(Rect2(at + Vector2(-26, 0), Vector2(52, 10)), Color(0.07, 0.07, 0.09))
			var tip := at + Vector2(34 if down else -34, -62)
			draw_line(at + Vector2(0, 5), tip, Color(0.62, 0.55, 0.42), 11.0)
			draw_circle(tip, 13.0, Color(0.75, 0.25, 0.2))
