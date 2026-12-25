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


## --- Played by hand ---
##
## A move let go as a player lets it go: chosen, clicked at on the board, and clicked again where it has somewhere to go. Whatever is
## asked meanwhile is answered with what `to_answer` says next, else the first there is.

var to_answer: Array = []
var was_asked: Array = []


## `comb`'s turn on `tile`, all of their walk before them.
func turn_for(comb: Dictionary, tile: Vector2i):
	put(comb, tile)
	give_turn(comb)
	controller.movement = int(combat.get_effective_stat(comb, "movement"))


## `key` chosen from the bar and clicked at `at`, then `to` for a move with somewhere to go. What the board said to the click: "" when
## it went.
func click_with(key: String, at: Vector2i, secondary := false, to := NOWHERE) -> String:
	controller.set_selected_skill(key, secondary)
	controller.begin_target_selection()
	var said: String = controller.refusal_at(at, controller.aim_subject_at(at))
	var went: bool = controller.aim_click(at)
	if went and to != NOWHERE:
		said = controller.refusal_at(to, controller.aim_subject_at(to))
		went = controller.aim_click(to)
	await board_waits()
	if controller.is_skill_selected():
		controller.cancel_skill_selection(true)
	return "" if went else (said if said != "" else "nothing happened")


## Until the board stands waiting for the player again, everything asked on the way answered.
func board_waits(seconds := 30.0):
	var by := Time.get_ticks_msec() + int(seconds * 1000.0)
	var still := 0
	while Time.get_ticks_msec() < by:
		await get_tree().process_frame
		if combat == null or not is_instance_valid(combat) or combat.combat_over:
			return
		answer_whatever()
		var waiting: bool = controller.player_turn and controller.is_idle() and not controller.action_locked and not combat.cards_playing \
			and not combat.reaction_prompt.is_asking() and not controller.is_stepping()
		still = still + 1 if waiting else 0
		if still >= 3:
			return
	ok(false, "the board stands waiting for the player", "%s's turn, theirs to play %s, idle %s, locked %s" % [
		combat.get_current_combatant().get("name"), controller.player_turn, controller.is_idle(), controller.action_locked])


func answer_whatever():
	var prompt = combat.reaction_prompt
	if prompt != null and is_instance_valid(prompt) and prompt.get("_waiting") == true:
		was_asked.append(prompt.get_node("Panel/VBox/Title").text)
		prompt._choose(to_answer.pop_front() if not to_answer.is_empty() else 0)
	if controller.is_stepping():
		was_asked.append("where to step")
		controller.step_to(controller._step_tiles.back())


## What the aim prompt says, each line of it, with "" for no prompt up.
func prompt_reads() -> String:
	var ui = combat.game_ui
	if ui == null or ui._hit_preview == null or not ui._hit_preview.visible:
		return ""
	return " / ".join(ui._hit_preview.find_children("*", "Label", true, false).map(func(label): return label.text))
