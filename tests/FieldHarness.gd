extends "res://StealthHarness.gd"
## What the suites of the elements share (`upgraded`, `fire`): a fight on the crossroads with a FIELD of plain floor laid on it, walled
## in all round, at midday under a clear sky with no weather, and everybody benched along its bottom row. A driver extends this as it
## would StealthHarness, calls open_fight() and lay_the_field(), and works in field tiles by spot(x, y).
##
## Copied beside the drivers by the runner, the way StealthHarness is.

const WATCHER := "res://data/encounters/encounter_03_watcher.tres"
const PARTY := ["enfina", "cyrus", "prometheus", "alithia"]
const FIELD := Vector2i(18, 7)
var game = null
var combat: Combat = null
var controller = null
var tile_map: TileMap = null
var origin := Vector2i.ZERO
var floor_source := 0
var floor_atlas := Vector2i.ZERO
var floor_alternative := 0


func spot(x: int, y: int) -> Vector2i:
	return origin + Vector2i(x, y)


func open_fight(level: int = 32):
	Campaign.reset()
	Campaign.set_party(PARTY, level)
	Campaign.calendar_minutes = 720
	Campaign.set_weather("clear", 3)
	Campaign.current_map = "res://maps/crossroads_explore.tscn"
	Campaign.return_to_position = true
	var encounter: EncounterDefinition = load(WATCHER).duplicate()
	encounter.time_of_day = -1
	encounter.boss_reveal = false
	Campaign.current_encounter = encounter
	game = load("res://scenes/game.tscn").instantiate()
	get_tree().root.add_child(game)
	await settle(6)
	combat = game.get_node("VisualCombat")
	controller = game.get_node("Controller")
	tile_map = game.get_node("Terrain").get_node("TileMap")
	if combat.deployment_active:
		combat.finish_deployment()
		await settle(2)
	for comb in combat.combatants:
		comb.reaction_used = true
		if comb.has("stats"):
			comb.hp = 900
			comb.max_hp = 900
	combat.weather = {}
	combat.lying = {}


func close_fight():
	if game != null and is_instance_valid(game):
		game.queue_free()
		await settle(3)
	game = null
	combat = null


func who(key: String) -> Dictionary:
	for comb in combat.combatants:
		if comb.get("combatant_key", "") == key and not comb.get("illusion", false):
			return comb
	return {}


func foes() -> Array:
	return combat.combatants.filter(func(comb): return comb.side == 1 and comb.alive and not comb.has("object") and not comb.get("illusion", false))


func put(comb: Dictionary, tile: Vector2i):
	comb.position = tile
	comb.sprite.position = combat.sprite_point(comb)
	controller.refresh_occupancy()


func give_turn(comb: Dictionary):
	combat.current_combatant = combat.combatants.find(comb)
	controller.set_controlled_combatant(comb)
	controller.action_locked = false
	comb.skill_used_this_turn = false
	comb.secondary_used_this_turn = false


## A FIELD of plain floor on this fight's map with a wall all round it, and everybody off it.
func lay_the_field() -> bool:
	var region: Rect2i = controller._astargrid.region
	var floor_at: Vector2i = who("enfina").position
	floor_source = tile_map.get_cell_source_id(0, floor_at)
	floor_atlas = tile_map.get_cell_atlas_coords(0, floor_at)
	floor_alternative = tile_map.get_cell_alternative_tile(0, floor_at)
	var wall := Vector2i(-1, -1)
	for tile in tile_map.get_used_cells(0):
		if controller.is_tile_blocking(tile, 1):
			wall = tile
			break
	if region.size.x < FIELD.x + 2 or region.size.y < FIELD.y + 2 or wall == Vector2i(-1, -1):
		return false
	origin = region.position + Vector2i(1, 1)
	var wall_source := tile_map.get_cell_source_id(0, wall)
	var wall_atlas := tile_map.get_cell_atlas_coords(0, wall)
	for dy in range(-1, FIELD.y + 1):
		for dx in range(-1, FIELD.x + 1):
			var tile := origin + Vector2i(dx, dy)
			if Rect2i(Vector2i.ZERO, FIELD).has_point(Vector2i(dx, dy)):
				tile_map.set_cell(0, tile, floor_source, floor_atlas, floor_alternative)
			else:
				tile_map.set_cell(0, tile, wall_source, wall_atlas, 0)
			controller.retile(tile)
	combat._begin_water(null, tile_map)
	combat.traps.clear()
	for comb in combat.combatants.duplicate():
		if comb.has("object"):
			comb.alive = false
			comb.position = Vector2i(-500, -500)
	bench()
	return true


## Everybody along the field's bottom row, out of the way, nothing on them.
func bench():
	var x := 0
	for comb in combat.combatants:
		if not comb.get("alive", false) or not comb.has("position") or comb.has("object"):
			continue
		comb.position = spot(x, FIELD.y - 1)
		comb.status_effects = []
		comb.hp = 900
		comb.sprite.position = combat.sprite_point(comb)
		x += 2
	controller.refresh_occupancy()
