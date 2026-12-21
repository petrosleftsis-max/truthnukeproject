extends "res://FieldHarness.gd"
## Compare a walk the HUD promised with the route the player and planner receive.


func suite() -> String:
	return "walks"


func run_sections():
	await open_fight()
	if not lay_the_field():
		ok(false, "field")
		await close_fight()
		return
	var e := who("enfina")
	var c := who("cyrus")
	put(e, spot(2, 2))
	give_turn(e)
	# Only the disposable field's in-memory tile metadata. No texture changes.
	var source: TileSetAtlasSource = tile_map.tile_set.get_source(floor_source)
	var alt := source.create_alternative_tile(floor_atlas)
	var data := source.get_tile_data(floor_atlas, alt)
	data.set_custom_data("Cost", 0)
	var centre := spot(3, 2)
	tile_map.set_cell(0, centre, floor_source, floor_atlas, alt)
	ok(controller.get_tile_cost(centre) == 1 and controller.get_tile_cost_for_class(centre, 0) == 1, "An unset cost still spends a step")
	data.set_custom_data("Cost", 5)
	controller.update_points_weight()
	var goal := spot(4, 2)
	var reach: Dictionary = controller.get_reachable_tiles(e.position, 0, 2, e)
	var path: Array = controller.get_grid_path(e.position, goal)
	ok(reach.get(goal) == 2 and path.size() == 3 and not path.has(centre), "Two diagonals beat the costly middle", str(path))
	controller.find_path(goal)
	ok(controller._path.size() == 3 and tile_map.local_to_map(controller._path[1]) != centre, "Same route under the mouse")
	var wrong := 0
	for tile in controller.get_reachable_tiles(e.position, 0, 5, e):
		var route: Array = controller.get_grid_path(e.position, tile)
		var paid := 0
		for step in route.slice(1):
			paid += controller._step_cost(step)
		if route.is_empty() or route.back() != tile or paid > 5:
			wrong += 1
	ok(wrong == 0, "Every highlighted tile reached on budget", str(wrong))
	e.up = true
	ok(not controller.get_reachable_tiles(e.position, Combat.terrain_class(e), 1, e).has(centre), "Standing high does not make the walker fly")
	e.up = false
	var before: Dictionary = controller.get_reachable_tiles(e.position, 0, 3, e)
	controller._astargrid.set_point_solid(goal, true)
	ok(controller.get_reachable_tiles(e.position, 0, 3, e) == before, "A foreign grid cannot change the outline")
	e.movement_class = 1
	put(c, goal)
	controller.update_points_weight()
	ok(not controller.can_move_to(goal), "A flier cannot land on a companion")
	var saved_size: int = e.size
	e.size = Sizes.Size.MONSTROUS
	e.movement_class = 0
	ok(controller.get_tile_cost(centre) == 1, "Monstrous pays the movement class in its outline")
	e.size = saved_size
	tile_map.set_cell(0, centre, floor_source, floor_atlas, floor_alternative)
	source.remove_alternative_tile(floor_atlas, alt)
	await close_fight()
