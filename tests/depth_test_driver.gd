extends "res://StealthHarness.gd"
## 2.5D (Depth, DepthView; docs/2_5d_plan.md; the designer and their artist, 2026-11-13). What it decides, and that it is only a look:
## - which tiles are high ground, walls or neither, from their Blocks, agreeing with Combat.is_high tile for tile;
## - which are drawn lifted and by how much, which get a face under them, which never are (the TileSet's Lift) and which are things
##   standing on the floor (its Stands), on a painted map and on the real ones;
## - on a map, the nearer figure over the further, a lifted row over whoever is behind it and under whoever is on it or in front,
##   what lies on the ground under everybody and what is over everybody still so;
## - the cutaway: opened by somebody seen who stands behind something lifted, not by somebody unseen, nor by anybody in the open;
## - whoever stands up on raised ground is drawn that much higher, and a hop takes the drawing there;
## - a shut door and a wall that can be broken stand as tall as a wall, and drop when opened or broken;
## - thick mist rises over what is lifted, thin mist does not;
## - C: the lamps are told to the rows with where their light reaches, each piece lit its own way, and walls' feet shaded;
## - B: a piece over or under the ground (DepthPiece): how far each kind moves against the ground and which way, a roof fading for
##   the party and not for anybody else, the cutaway about who is under one, nothing of it headless;
## - a tree in parts (Tree Art): its canopy held at its trunk's top, its trunk sorted among the figures by its foot and seen through
##   about whoever is behind it, its roots under everybody, the foot still and no seam between trunk and canopy however it leans and
##   sways, Flip and Tree Size, what the Inspector shows; in a fight, what stands and a tree's trunk among the fighters at their height;
## - a wood is cheap: a tree's crown is moved and its trunk bent by its shader with nothing drawn again, all pieces share their shaders,
##   and what the view does not show rests, and is as it should be once the view comes to it;
## - one seeded fight played with the view and without ends the same.

const STAGE := "res://maps/stealth_stages/stealth_9.tscn"
const STAGE_TERRAIN := "res://maps/stealth_stages/stealth_9_terrain.tscn"
const SAPPERS := "res://data/encounters/encounter_02_sappers.tres"
const HEIGHTS := "res://data/encounters/two_floors.tres"
const SEED := 20261113

var _game: Node = null


func suite() -> String:
	return "depth"


func time_limit() -> float:
	return 360.0


func run_sections():
	what_a_tile_is()
	a_painted_map()
	terrace_tools()
	the_real_maps()
	where_a_figure_is_drawn()
	await as_the_rules_have_it()
	await on_the_stage()
	await layers()
	await up_on_raised_ground()
	await only_a_look()


func what_a_tile_is():
	log_line("======== what a tile is, from its Blocks ========")
	ok(Depth.kind_of_blocks([0, 2]) == Depth.Kind.HIGH, "stops a walker and not a flier: high ground")
	ok(Depth.kind_of_blocks([0, 2, 1]) == Depth.Kind.WALL and Depth.kind_of_blocks([1, 0, 2]) == Depth.Kind.WALL, "stops a flier too: a wall")
	ok(Depth.kind_of_blocks([0, 2, 3]) == Depth.Kind.FLOOR, "see-through (water, a railing): neither, never lifted")
	ok(Depth.kind_of_blocks([1]) == Depth.Kind.FLOOR and Depth.kind_of_blocks([]) == Depth.Kind.FLOOR and Depth.kind_of_blocks(null) == Depth.Kind.FLOOR,
		"stops no walker: floor")
	ok(Depth.lift_of(Depth.Kind.HIGH) == Depth.RAISED_LIFT and Depth.lift_of(Depth.Kind.WALL) == Depth.WALL_LIFT
		and Depth.lift_of(Depth.Kind.FLOOR) == 0.0 and Depth.lift_of(Depth.Kind.VOID) == 0.0, "high ground and walls are lifted, a wall higher; nothing else")
	Depth.walls_lifted = false
	ok(Depth.lift_of(Depth.Kind.WALL) == 0.0 and Depth.lift_of(Depth.Kind.HIGH) == Depth.RAISED_LIFT, "with walls not lifted, only high ground is")
	Depth.walls_lifted = true
	log_line("")


## A map painted for the purpose: a room with a terrace of raised ground, a barrel against it and a channel of the sewer's.
func painted() -> TileMap:
	var tile_map := TileMap.new()
	tile_map.tile_set = load("res://maps/tilesets/terrain_tileset.tres")
	StagePainter.paint(tile_map, PackedStringArray([
		"#######",
		"#.....#",
		"#.rr..#",
		"#.rb..#",
		"#.....#",
		"#######"]))
	# The sewer's channel: water, see-through, so no high ground (the designer, 2026-11-13).
	tile_map.set_cell(0, Vector2i(5, 1), 0, Vector2i(3, 1), 0)
	return tile_map


func terrace_tools():
	var map := painted()
	var edge := TerraceEdge.new()
	edge.position = map.map_to_local(Vector2i(2, 3))
	map.add_child(edge)
	edge.access = TerraceEdge.Access.STAIRS
	var steps := TerraceEdge.links(map)
	ok(TerraceEdge.connects(steps, Vector2i(2, 4), Vector2i(2, 3)), "Stairs ascend at their foot")
	ok(not TerraceEdge.connects(steps, Vector2i(1, 3), Vector2i(2, 3)), "No sideways ascent")
	edge.access = TerraceEdge.Access.RAMP
	edge.foot = 1
	ok(TerraceEdge.connects(TerraceEdge.links(map), Vector2i(1, 3), Vector2i(2, 3)), "Rotating a ramp changes the crossing")
	var terrain := Node2D.new()
	map.name = "TileMap"
	terrain.add_child(map)
	map.owner = terrain
	var packed := PackedScene.new()
	packed.pack(terrain)
	var watch := StealthWatch.new()
	watch.setup = StealthSetup.new()
	watch.setup.battle_terrain = packed
	watch.sight = StealthSight.new(map)
	ok(watch._free_tile_near(Vector2i(2, 3), {}) == Vector2i(2, 3), "A raised starting tile is kept for combat")
	ok(not watch._standable(Vector2i(2, 3)), "A raised start does not turn the terrace into a normal floor for fallback placement")
	ok(not watch._standable(Vector2i(3, 3)), "A standing barrel is not a terrace")
	watch.setup.free()
	watch.free()
	terrain.remove_child(map)
	terrain.free()
	var kit := TerrainKit.new()
	kit.cells.append(StagePainter.FLOOR_ODD)
	var source := map.tile_set.get_source(0) as TileSetAtlasSource
	var count := source.get_alternative_tiles_count(StagePainter.FLOOR_ODD)
	for variant in [TerrainKit.Variant.RAISED, TerrainKit.Variant.OPEN_FENCE, TerrainKit.Variant.SOLID_FENCE, TerrainKit.Variant.TALL]:
		kit.variant = variant
		var copy := kit.make_copy(map.tile_set)
		ok(copy != null, "A new TileSet can be made without editing the original")
		if copy == null:
			continue
		var atlas := copy.get_source(0) as TileSetAtlasSource
		var alt := atlas.get_alternative_tile_id(StagePainter.FLOOR_ODD, count)
		var data := atlas.get_tile_data(StagePainter.FLOOR_ODD, alt)
		var blocks: Array = data.get_custom_data("Blocks")
		ok(0 in blocks and (3 in blocks) == (variant == TerrainKit.Variant.OPEN_FENCE), "Each fence stops walking, only open fencing passes sight")
		ok(data.get_custom_data("Cost") == source.get_tile_data(StagePainter.FLOOR_ODD, 0).get_custom_data("Cost"), "Base movement cost retained")
	ok(source.get_alternative_tiles_count(StagePainter.FLOOR_ODD) == count, "The original atlas is untouched")
	kit.free()
	map.free()


func a_painted_map():
	log_line("======== a painted map: what is lifted, and what gets a face ========")
	var tile_map := painted()
	var lifts := Depth.lifts_of(tile_map)
	ok(lifts.get(Vector2i(2, 2), 0.0) == Depth.RAISED_LIFT and lifts.get(Vector2i(3, 2), 0.0) == Depth.RAISED_LIFT and lifts.get(Vector2i(2, 3), 0.0) == Depth.RAISED_LIFT,
		"raised ground is lifted", "%s" % [lifts.get(Vector2i(2, 2), 0.0)])
	ok(lifts.get(Vector2i(0, 0), 0.0) == Depth.WALL_LIFT and lifts.get(Vector2i(3, 5), 0.0) == Depth.WALL_LIFT, "walls are lifted, higher")
	ok(not lifts.has(Vector2i(1, 1)) and not lifts.has(Vector2i(4, 4)), "the floor is not")
	ok(Depth.kind_at(tile_map, Vector2i(3, 3)) == Depth.Kind.HIGH and Depth.stands_at(tile_map, Vector2i(3, 3)) and not lifts.has(Vector2i(3, 3)),
		"a barrel is high ground, but a thing standing on the floor: its floor is not lifted")
	ok(Depth.standers_of(tile_map) == [Vector2i(3, 3)], "and it is the only thing standing here", "%s" % [Depth.standers_of(tile_map)])
	ok(Depth.kind_at(tile_map, Vector2i(5, 1)) == Depth.Kind.FLOOR and Depth.lift_at(tile_map, Vector2i(5, 1)) == 0.0 and not lifts.has(Vector2i(5, 1)),
		"the sewer's channel is water, no high ground, and never lifted")
	# The TileSet's Lift, on a copy of it: what one kind of tile says for itself.
	var own := TileMap.new()
	own.tile_set = tile_map.tile_set.duplicate(true)
	own.set_cell(0, Vector2i(0, 0), 0, StagePainter.FLOOR_ODD, StagePainter.RAISED_ALTERNATIVE)
	var said: TileData = (own.tile_set.get_source(0) as TileSetAtlasSource).get_tile_data(StagePainter.FLOOR_ODD, StagePainter.RAISED_ALTERNATIVE)
	ok(Depth.lift_at(own, Vector2i(0, 0)) == Depth.RAISED_LIFT, "raised ground that says nothing is lifted as high ground is")
	said.set_custom_data(Depth.LIFT_LAYER, -1.0)
	ok(Depth.kind_at(own, Vector2i(0, 0)) == Depth.Kind.HIGH and Depth.lift_at(own, Vector2i(0, 0)) == 0.0 and Depth.lifts_of(own).is_empty(),
		"a tile whose Lift is below 0 is never lifted, high ground or not", "%s" % [Depth.lift_at(own, Vector2i(0, 0))])
	said.set_custom_data(Depth.LIFT_LAYER, 40.0)
	ok(Depth.lift_at(own, Vector2i(0, 0)) == 40.0, "and one whose Lift is above 0 is lifted that many pixels", "%s" % [Depth.lift_at(own, Vector2i(0, 0))])
	ok(Depth.lift_at(tile_map, Vector2i(2, 2)) == Depth.RAISED_LIFT, "the game's own TileSet is as it was")
	own.free()
	ok(not Depth.stands_at(tile_map, Vector2i(2, 2)) and not Depth.stands_at(tile_map, Vector2i(1, 1)) and not Depth.stands_at(tile_map, Vector2i(0, 0)),
		"raised ground, floor and walls are no such thing")
	# Faces: wherever what lies to the south is lower.
	ok(Depth.face_under(lifts, Vector2i(2, 2)) == 0.0, "no face between two tiles of the same raised ground")
	ok(Depth.face_under(lifts, Vector2i(3, 2)) == Depth.RAISED_LIFT, "a face over a thing standing on the floor: the floor there is low")
	ok(Depth.face_under(lifts, Vector2i(2, 3)) == Depth.RAISED_LIFT, "a face where raised ground has floor to its south")
	ok(Depth.face_under(lifts, Vector2i(3, 0)) == Depth.WALL_LIFT, "a wall with floor to its south has a face as tall as it is lifted")
	ok(Depth.face_under(lifts, Vector2i(0, 2)) == 0.0, "a wall with more wall to its south has none")
	ok(Depth.face_under(lifts, Vector2i(3, 5)) == Depth.WALL_LIFT, "a wall with nothing to its south has one")
	ok(Depth.face_under(lifts, Vector2i(1, 1)) == 0.0 and Depth.face_under(lifts, Vector2i(3, 3)) == 0.0, "and what is not lifted has none")
	ok(Depth.slot("no_such_picture") == null, "an empty slot is no picture: code draws")
	# Raised ground against a wall: only what stands over its neighbour shows.
	tile_map.set_cell(0, Vector2i(3, 1), 0, StagePainter.FLOOR_ODD, StagePainter.RAISED_ALTERNATIVE)
	lifts = Depth.lifts_of(tile_map)
	ok(Depth.face_under(lifts, Vector2i(3, 0)) == Depth.WALL_LIFT - Depth.RAISED_LIFT, "a wall over raised ground shows only what stands over it",
		"%s" % [Depth.face_under(lifts, Vector2i(3, 0))])
	# Nothing to lift, nothing lifted.
	var bare := TileMap.new()
	bare.tile_set = tile_map.tile_set
	for x in 5:
		for y in 4:
			bare.set_cell(0, Vector2i(x, y), 0, StagePainter.FLOOR_ODD, 0)
	ok(Depth.lifts_of(bare).is_empty() and Depth.standers_of(bare).is_empty(), "a map of floor alone has nothing lifted and no faces")
	Depth.walls_lifted = false
	var without := Depth.lifts_of(tile_map)
	ok(not without.has(Vector2i(0, 0)) and without.has(Vector2i(2, 2)), "with walls not lifted, the same map lifts only its raised ground")
	Depth.walls_lifted = true
	bare.free()
	tile_map.free()
	log_line("")


func the_real_maps():
	log_line("======== the real maps ========")
	var stage = load(STAGE_TERRAIN).instantiate()
	var tile_map: TileMap = stage.get_node("TileMap")
	var lifts := Depth.lifts_of(tile_map)
	var terrace := true
	for x in range(14, 17):
		for y in range(18, 20):
			terrace = terrace and lifts.get(Vector2i(x, y), 0.0) == Depth.RAISED_LIFT
	ok(terrace, "the Light stage's yard has a terrace of raised ground, six tiles lifted")
	ok(Depth.face_under(lifts, Vector2i(15, 18)) == 0.0 and Depth.face_under(lifts, Vector2i(15, 19)) == Depth.RAISED_LIFT, "with faces only along its south edge")
	ok(Depth.stands_at(tile_map, Vector2i(13, 18)) and Depth.stands_at(tile_map, Vector2i(6, 11)) and not lifts.has(Vector2i(13, 18)),
		"its barrels stand on the floor, which is not lifted")
	ok(lifts.get(Vector2i(9, 7), 0.0) == Depth.WALL_LIFT and Depth.face_under(lifts, Vector2i(9, 7)) == Depth.WALL_LIFT, "the yard's north wall is lifted and shows its face")
	ok(lifts.get(Vector2i(9, 23), 0.0) == Depth.WALL_LIFT, "and its south wall is lifted over the row behind it")
	stage.free()
	var crossroads = load("res://maps/crossroads_terrain.tscn").instantiate()
	tile_map = crossroads.get_node("TileMap")
	lifts = Depth.lifts_of(tile_map)
	var channel := 0
	var lifted_channel := 0
	var high_channel := 0
	for tile in tile_map.get_used_cells(0):
		var atlas := tile_map.get_cell_atlas_coords(0, tile)
		if atlas == Vector2i(3, 1) or atlas == Vector2i(4, 1) or atlas == Vector2i(3, 0):
			channel += 1
			if lifts.has(tile):
				lifted_channel += 1
			if Depth.kind_at(tile_map, tile) != Depth.Kind.FLOOR:
				high_channel += 1
	ok(channel > 100 and lifted_channel == 0, "the crossroads' channel lies flat, every tile of it", "%d tiles, %d lifted" % [channel, lifted_channel])
	ok(high_channel == 0, "and none of it is high ground: it is water, which nobody climbs and anybody sees across", "%d" % [high_channel])
	crossroads.free()
	log_line("")


func where_a_figure_is_drawn():
	log_line("======== on a map: who is drawn over whom ========")
	var tile := float(Grid.TILE_SIZE)
	var top := 0.0
	ok(Depth.z_at(tile * 9.5, top) > Depth.z_at(tile * 8.5, top), "the nearer of two figures is drawn over the further")
	ok(Depth.z_at(tile * 8.5, top) > Depth.z_at(tile * 8.2, top), "even a quarter of a tile nearer")
	var row := Depth.z_at(tile * 10.0, top)
	ok(Depth.z_at(tile * 9.5, top) < row, "whoever stands behind a lifted row is drawn under it")
	ok(Depth.z_at(tile * 10.5, top) >= row and Depth.z_at(tile * 11.5, top) > row, "whoever stands on it or in front of it is not")
	ok(Depth.stands_behind(tile * 9.5, tile * 10.0) and not Depth.stands_behind(tile * 10.5, tile * 10.0), "and only whoever is behind it is covered by it")
	var least := Depth.z_at(-5000.0, top)
	var most := Depth.z_at(999999.0, top)
	ok(least == ExplorationParty.PARTY_Z_BOTTOM and most == ExplorationParty.PARTY_Z_TOP - 1, "everybody is between the party's bottom and its top", "%d to %d" % [least, most])
	ok(ExplorationParty.PARTY_Z_BOTTOM - 1 < least and ExplorationParty.PARTY_Z_TOP > most, "so what lies on the ground is under everybody, and what is over everybody is still over them")
	ok(Depth.z_at(tile * 60.0, top) < ExplorationParty.PARTY_Z_TOP - 1, "a map sixty rows deep still sorts to its last row")
	ok(Depth.opens_a_cutaway(true, 1.0) and Depth.opens_a_cutaway(true, 0.5), "somebody seen opens a cutaway in what covers them")
	ok(not Depth.opens_a_cutaway(true, 0.0) and not Depth.opens_a_cutaway(false, 1.0), "somebody the player cannot see never does")
	# A cutaway is as tall as whoever it is about (the designer, 2026-11-14).
	var round_patch := Depth.cut_shape(0.0, 100.0)
	var tall := Depth.cut_shape(128.0, 100.0)
	ok(round_patch == Vector2(0.0, 100.0), "about somebody a tile tall a cutaway is the round patch it was", "%s" % round_patch)
	ok(tall.x == 64.0 and tall.y == 164.0 and is_equal_approx(tall.x + tall.y - 128.0, 100.0) and tall.y - tall.x == 100.0,
		"about somebody drawn taller it goes as far over their head, and no further under their feet", "%s" % tall)
	# Mist that rises (LightView): thin, it lies under what is lifted; thick, some of it is over it.
	ok(LightView.high_mist_of(0.3) == 0.0 and LightView.high_mist_of(0.49) == 0.0, "a mist that is not thick stays on the ground, under what is lifted")
	ok(LightView.high_mist_of(0.9) > 0.3 and LightView.high_mist_of(1.0) == LightView.HIGH_MIST_MOST, "a thick fog rises over raised ground",
		"%.2f" % LightView.high_mist_of(0.9))
	ok(not Light.thick({"mist": 0.49}) and Light.thick({"mist": 0.5}) and LightView.high_mist_of(0.5) == 0.0 and LightView.high_mist_of(0.55) > 0.0,
		"from where the rules call the weather thick, and not before")
	log_line("")


## A fight on `path`'s map, deployed, with nobody's question waiting.
func start_fight(encounter: EncounterDefinition) -> Combat:
	Campaign.reset()
	Campaign.current_encounter = encounter
	_game = load("res://scenes/game.tscn").instantiate()
	get_tree().root.add_child(_game)
	await settle(4)
	var combat: Combat = _game.get_node("VisualCombat")
	combat.reaction_prompt = null
	return combat


func end_fight():
	if _game != null:
		_game.queue_free()
		_game = null
	Campaign.current_encounter = null
	await settle(3)


func as_the_rules_have_it():
	log_line("======== high ground is what the rules say it is ========")
	var combat := await start_fight(load(HEIGHTS))
	combat.finish_deployment()
	await settle(2)
	var tile_map: TileMap = combat.controller.tile_map
	var checked := 0
	var differ := []
	var high := 0
	for tile in tile_map.get_used_cells(0):
		checked += 1
		var mine: bool = Depth.kind_at(tile_map, tile) == Depth.Kind.HIGH
		if mine:
			high += 1
		if mine != combat.is_high(tile):
			differ.append(tile)
	ok(differ.is_empty() and high > 0, "every tile of the heights fight: high ground here is high ground to Combat.is_high", "%d tiles, %d high, differing %s" % [checked, high, differ.slice(0, 5)])
	ok(combat.depth_view == null, "and headless nothing of the depth is made")
	await end_fight()
	log_line("")


func on_the_stage():
	log_line("======== on the Light stage ========")
	LightView.plays_headless = true
	LightView.sky_ease_seconds = 0.0
	Campaign.reset()
	Campaign.set_clock(12)
	Campaign.current_map = STAGE
	var scene: ExplorationScene = load("res://scenes/exploration.tscn").instantiate()
	get_tree().root.add_child(scene)
	await settle(5)
	scene.end_blocking_interaction()
	var view: DepthView = scene.depth_view
	ok(view != null, "a view of the depth")
	if view == null:
		LightView.plays_headless = false
		scene.queue_free()
		await settle()
		return
	var tile_map: TileMap = scene._tile_map
	ok(view.lifts().size() == Depth.lifts_of(tile_map).size() and view.lifts().has(Vector2i(15, 19)), "it lifts what Depth says", "%d tiles" % view.lifts().size())
	ok(view.height_at(Vector2i(15, 19)) == Depth.RAISED_LIFT and view.height_at(Vector2i(8, 15)) == 0.0, "whoever stood on the terrace would be drawn its lift higher, and on the floor not at all")
	var rows: Array = view.rows()
	var sorted := not rows.is_empty()
	for i in range(1, rows.size()):
		sorted = sorted and rows[i].z_index >= rows[i - 1].z_index
	ok(sorted and rows[0].z_index >= ExplorationParty.PARTY_Z_BOTTOM and rows.back().z_index < ExplorationParty.PARTY_Z_TOP,
		"its rows are sorted north to south, among the figures", "%d rows" % rows.size())
	ok(view.get_index() == 0, "and it is drawn under the light's own ground and shade")
	# Who is drawn over whom.
	var leader: CombatantSprite = scene.party.leader
	scene.party.teleport(Grid.tile_to_world(Vector2i(8, 12)))
	await settle(2)
	var far := CombatantSprite.new()
	var near := CombatantSprite.new()
	for made in [far, near]:
		scene.add_child(made)
		made.setup(null, load("res://art/terrain/first_area_tiles.png"), false)
		made.z_as_relative = false
		made.z_index = ExplorationParty.PARTY_Z_TOP
	far.global_position = Grid.tile_to_world(Vector2i(8, 10))
	near.global_position = Grid.tile_to_world(Vector2i(8, 14))
	await settle(3)
	ok(far.z_index < leader.z_index and leader.z_index < near.z_index, "figures are sorted by where they stand: the further, the leader, the nearer",
		"%d, %d, %d" % [far.z_index, leader.z_index, near.z_index])
	var lamp = scene.find_children("YardLamp", "", true, false)
	ok(not lamp.is_empty() and lamp[0].z_index < far.z_index, "a lamp on the ground is under them all")
	# Behind the terrace, on its far side; and in front of it.
	var terrace_row = null
	for row in rows:
		if is_equal_approx(tile_map.to_global(row.position).y, Grid.tile_to_world(Vector2i(0, 18)).y - Grid.TILE_SIZE * 0.5):
			terrace_row = row
	far.global_position = Grid.tile_to_world(Vector2i(15, 17))
	near.global_position = Grid.tile_to_world(Vector2i(15, 20))
	await settle(3)
	ok(terrace_row != null and far.z_index < terrace_row.z_index and near.z_index > terrace_row.z_index, "the terrace is drawn over whoever is behind it and under whoever is in front")
	# The cutaway.
	var cuts := view.cuts_now()
	var for_far := false
	var for_near := false
	for cut in cuts:
		for_far = for_far or Vector2(cut.x, cut.y).distance_to(far.global_position) < 2.0
		for_near = for_near or Vector2(cut.x, cut.y).distance_to(near.global_position) < 2.0
	ok(for_far and not for_near, "whoever is behind it is seen through it, and whoever is in front needs no cutaway", "%d cutaways" % cuts.size())
	var shapes := view.cut_shapes_now()
	var shaped := shapes.size() == cuts.size()
	for i in mini(shapes.size(), cuts.size()):
		shaped = shaped and shapes[i].y >= cuts[i].z and shapes[i].x >= 0.0
	ok(shaped and DepthView.cut_shape_of(far, 100.0) == Depth.cut_shape(far.head_height() * absf(far.global_scale.y), 100.0),
		"each cutaway has its shape beside it, by how tall its figure is drawn", "%d shapes" % shapes.size())
	far._shown_alpha = 0.0
	far.hidden_alpha = 0.0
	await settle(2)
	for_far = false
	for cut in view.cuts_now():
		for_far = for_far or Vector2(cut.x, cut.y).distance_to(far.global_position) < 2.0
	ok(not for_far, "but not somebody the player cannot see")
	far._shown_alpha = 1.0
	far.hidden_alpha = 1.0
	far.global_position = Grid.tile_to_world(Vector2i(25, 22))
	await settle(2)
	for_far = false
	for cut in view.cuts_now():
		for_far = for_far or Vector2(cut.x, cut.y).distance_to(far.global_position) < 2.0
	ok(for_far, "against the hall's south wall, they are seen through the wall")
	# Somebody bigger than a tile: two by two, their node on their top-left tile and their drawing over the middle of the four.
	far.scale = Vector2(2.0, 2.0)
	far.set_size_offset(Vector2(Grid.TILE_SIZE, Grid.TILE_SIZE) * 0.5)
	far.global_position = Grid.tile_to_world(Vector2i(24, 21))
	await settle(2)
	var big_cut := Vector3.ZERO
	for cut in view.cuts_now():
		if Vector2(cut.x, cut.y).distance_to(DepthView.body_middle(far)) < 2.0:
			big_cut = cut
	ok(big_cut != Vector3.ZERO, "somebody two tiles by two against the hall's south wall is seen through it too")
	ok(is_equal_approx(big_cut.x, Grid.tile_to_world(Vector2i(24, 21)).x + Grid.TILE_SIZE * 0.5) and is_equal_approx(big_cut.y, Grid.tile_to_world(Vector2i(24, 21)).y + Grid.TILE_SIZE * 0.5),
		"about the middle of the four tiles they cover, not their own top-left one", "%s" % [big_cut])
	ok(is_equal_approx(big_cut.z, Depth.CUT_TILES * Grid.TILE_SIZE * 2.0), "and twice as far round them")
	far.global_position = Grid.tile_to_world(Vector2i(24, 19))
	await settle(2)
	big_cut = Vector3.ZERO
	for cut in view.cuts_now():
		if Vector2(cut.x, cut.y).distance_to(DepthView.body_middle(far)) < 2.0:
			big_cut = cut
	ok(big_cut == Vector3.ZERO, "a row further from the wall, nothing covers them and nothing is cut away")
	far.scale = Vector2.ONE
	far.set_size_offset(Vector2.ZERO)
	far.global_position = Grid.tile_to_world(Vector2i(25, 15))
	await settle(2)
	for_far = false
	for cut in view.cuts_now():
		for_far = for_far or Vector2(cut.x, cut.y).distance_to(far.global_position) < 2.0
	ok(not for_far, "in the middle of the hall, nothing is cut away for them")
	# A door and a wall that can be broken stand as tall as the walls while they are shut and whole.
	var door := StealthDoor.new()
	var wall := BreakableWall.new()
	scene.get_node("Map").add_child(door)
	scene.get_node("Map").add_child(wall)
	door.global_position = Grid.tile_to_world(Vector2i(22, 15))
	wall.global_position = Grid.tile_to_world(Vector2i(28, 15))
	await settle(3)
	var door_up = door.get_node_or_null("DepthUpright")
	var wall_up = wall.get_node_or_null("DepthUpright")
	ok(door_up != null and door_up.visible and door_up.lift == Depth.WALL_LIFT and door_up.face == Depth.WALL_LIFT, "a shut door stands as tall as a wall, its front showing",
		"%s" % [door_up.lift if door_up != null else -1.0])
	ok(wall_up != null and wall_up.visible and wall_up.lift == Depth.WALL_LIFT, "and so does a wall that can be broken, while it stands")
	ok(door_up != null and door_up.z_index > Depth.z_at(Grid.tile_to_world(Vector2i(22, 14)).y, view._top)
		and door_up.z_index <= Depth.z_at(Grid.tile_to_world(Vector2i(22, 15)).y, view._top), "sorted from its north edge, as a wall's row is")
	far.global_position = Grid.tile_to_world(Vector2i(22, 14))
	await settle(2)
	for_far = false
	for cut in view.cuts_now():
		for_far = for_far or Vector2(cut.x, cut.y).distance_to(far.global_position) < 2.0
	ok(for_far, "whoever is behind the door is seen through it")
	door.set_open(true)
	wall.broken = true
	await settle(3)
	ok(door_up != null and door_up.visible and door.depth_lift() == Depth.WALL_LIFT and door_up.foot.size.x < 0.5 and door_up.foot.size.y > 0.99 and door_up.foot.position.x == 0.0,
		"opened, it is a leaf swung back along the west of its frame, as tall as it was", "%s" % [door_up.foot if door_up != null else Rect2()])
	ok(door.depth_stood and not view._upright_rise.has(Vector2i(22, 15)), "its flat drawing off, and covering nobody")
	ok(wall_up != null and not wall_up.visible, "and broken, the wall is rubble on the floor")
	for_far = false
	for cut in view.cuts_now():
		for_far = for_far or Vector2(cut.x, cut.y).distance_to(far.global_position) < 2.0
	ok(not for_far, "with nothing to see through any more")
	door.queue_free()
	wall.queue_free()
	# By night it is still there, darkened by the shade's own picture.
	Campaign.set_clock(23)
	await settle(4)
	ok(view._material.get_shader_parameter("shade_on") == 1.0 and view._material.get_shader_parameter("shade_map") != null, "by night the rows read the shade's own picture")
	# Light that knows height (C): the lamps are told to the rows, and where their light reaches by the light's own rule.
	await settle(3)
	var map: LightMap = scene.light
	ok(map != null and DepthView.lamp_reaches(map, Vector2i(14, 13)), "the yard's lamp reaches the floor beside it, by the light's own rule")
	ok(not DepthView.lamp_reaches(map, Vector2i(2, 2)) and not DepthView.lamp_reaches(null, Vector2i(14, 13)), "and no lamp reaches solid rock, nor anything with no light map")
	ok(int(view._material.get_shader_parameter("lamp_count")) > 0 and view._gate != null, "after dark the rows are told the lamps, and where their light reaches",
		"%s lamps" % [view._material.get_shader_parameter("lamp_count")])
	ok(view._face_material.get_shader_parameter("kind") == 1.0 and view._object_material.get_shader_parameter("kind") == 2.0 and view._material.get_shader_parameter("kind") == null,
		"a face is lit as facing us, a thing standing as round, a top as flat")
	var faces := 0
	var things := 0
	var wrong := 0
	for row in rows:
		if row.what == DepthView._Row.FACES:
			faces += 1
			wrong += 0 if row.material == view._face_material else 1
		elif row.what == DepthView._Row.THINGS:
			things += 1
			wrong += 0 if row.material == view._object_material else 1
		else:
			wrong += 0 if row.material == view._material else 1
	ok(faces > 0 and things > 0 and wrong == 0, "each row's tops, faces and things are drawn by a node of their own, lit its own way", "%d of faces, %d of things" % [faces, things])
	var before: int = map.version
	scene.relight_map()
	ok(map.version > before, "and the light's map counts each time it is worked out anew, for the view to see")
	# The foot of walls.
	ok(view._feet != null and view._feet.visible and view._feet.texture != null, "the foot of every wall and raised edge is shaded on the floor")
	# Raised ground's is its share of a wall's height, whatever the two are: half, at 96 of 192 (the designer's picks, 2026-11-16).
	ok(DepthView.foot_of(Depth.WALL_LIFT) == 1.0 and is_equal_approx(DepthView.foot_of(Depth.RAISED_LIFT), Depth.RAISED_LIFT / Depth.WALL_LIFT)
		and DepthView.foot_of(Depth.RAISED_LIFT) > 0.0 and DepthView.foot_of(Depth.RAISED_LIFT) < 1.0 and DepthView.foot_of(0.0) == 0.0,
		"a wall's wholly, raised ground's by its height, the floor's not at all", "%.2f" % DepthView.foot_of(Depth.RAISED_LIFT))
	LightView.plays_headless = false
	LightView.sky_ease_seconds = 2.5
	far.queue_free()
	near.queue_free()
	scene.queue_free()
	MenuPause.clear(get_tree())
	await settle(3)
	log_line("")


## B: the layers over and under the ground (DepthPiece).
func layers():
	log_line("======== layers: what a piece decides ========")
	ok(Depth.piece_moves(-1.0, false, false) == 0.0, "a piece in front that rests on walls stays where it is")
	ok(Depth.piece_moves(-1.0, false, true) == Depth.PIECE_MOVES_FRONT, "one that stands free, a tree, moves a little")
	ok(Depth.piece_moves(-1.0, true, false) == Depth.PIECE_MOVES_BEHIND and Depth.PIECE_MOVES_BEHIND > Depth.PIECE_MOVES_FRONT, "one behind the ground moves more")
	ok(Depth.piece_moves(0.3, false, false) == 0.3 and Depth.piece_moves(0.0, true, true) == 0.0, "and a piece that says for itself is taken at its word")
	var tile := float(Grid.TILE_SIZE)
	ok(Depth.piece_offset(0.12, false, Vector2(500.0, 500.0), Vector2(500.0, 500.0)) == Vector2.ZERO
		and Depth.piece_offset(0.5, true, Vector2(500.0, 500.0), Vector2(500.0, 500.0)) == Vector2.ZERO, "with the view centred on it, a piece is exactly in its place")
	ok(Depth.piece_offset(0.12, false, Vector2.ZERO, Vector2(1000.0, 0.0)).is_equal_approx(Vector2(-120.0, 0.0)),
		"one in front slides away from the view's middle", "%s" % [Depth.piece_offset(0.12, false, Vector2.ZERO, Vector2(1000.0, 0.0))])
	ok(Depth.piece_offset(0.5, true, Vector2.ZERO, Vector2(1000.0, -200.0)).is_equal_approx(Vector2(500.0, -100.0)), "one behind lags after it")
	ok(Depth.piece_offset(0.5, true, Vector2.ZERO, Vector2(100000.0, 0.0)).x == Depth.BEHIND_MARGIN_TILES * tile, "no further than its picture reaches")
	ok(Depth.piece_offset(0.0, false, Vector2.ZERO, Vector2(1000.0, 0.0)) == Vector2.ZERO, "and one that does not move does not")
	var covered := Rect2(0.0, 0.0, tile * 2.0, tile * 2.0)
	ok(Depth.roof_opens(covered, Vector2(tile, tile)) and Depth.roof_opens(covered, Vector2(tile * 2.0 + Depth.ROOF_NEAR_TILES * tile - 4.0, tile)),
		"a roof opens for somebody under it, or within a few tiles of it")
	ok(not Depth.roof_opens(covered, Vector2(tile * 2.0 + Depth.ROOF_NEAR_TILES * tile + 4.0, tile)), "and not for somebody further off")
	# Headless, a piece draws nothing.
	var bare = load(STAGE_TERRAIN).instantiate()
	add_child(bare)
	var unseen: DepthPiece = bare.get_node_or_null("RoofOverHall")
	ok(unseen != null and not unseen.visible and not unseen.is_processing(), "headless, a piece on a map is neither drawn nor run")
	bare.queue_free()
	await settle(2)
	log_line("")
	log_line("======== layers: on the Light stage ========")
	LightView.plays_headless = true
	LightView.sky_ease_seconds = 0.0
	Campaign.reset()
	Campaign.set_clock(12)
	Campaign.current_map = STAGE
	var scene: ExplorationScene = load("res://scenes/exploration.tscn").instantiate()
	get_tree().root.add_child(scene)
	await settle(5)
	scene.end_blocking_interaction()
	var pieces := {}
	for piece in get_tree().get_nodes_in_group(Depth.PIECES):
		pieces[String(piece.name)] = piece
	var roof: DepthPiece = pieces.get("RoofOverHall")
	var tree: DepthPiece = pieces.get("YardTree")
	var arch: DepthPiece = pieces.get("YardGate")
	var town: DepthPiece = pieces.get("TownBelow")
	ok(roof != null and tree != null and arch != null and town != null and pieces.has("HallBalcony"),
		"the stage has a roof, a tree, an arch over its gate, a balcony and a town below", "%s" % [pieces.keys()])
	ok(not pieces.has("ArchToHall") and not pieces.has("ArchToCellar"), "and no arch over the ways through the hall's walls, where one read as a door")
	if roof == null or tree == null or arch == null or town == null:
		LightView.plays_headless = false
		scene.queue_free()
		await settle()
		return
	ok(roof.visible and roof.z_index == Depth.PIECE_Z_FRONT and not roof.z_as_relative and roof.z_index >= ExplorationParty.PARTY_Z_TOP, "a piece in front is over every figure")
	ok(town.masked() and town.z_index == Depth.PIECE_Z_BEHIND_MASKED and town.z_index < ExplorationParty.PARTY_Z_BOTTOM,
		"one behind is kept off the map's tiles, over the ground's shade and under every figure", "%d" % town.z_index)
	ok(LightView.SKY_Z > Depth.PIECE_Z_FRONT and scene.light_view.get_node("HighMist").z_index == LightView.SKY_Z and scene.light_view.get_node("Clouds").z_index == LightView.SKY_Z,
		"the weather is over a piece in front, as it is over the walls")
	ok(roof.ground_in_world() == Rect2(Vector2(19, 8) * tile, Vector2(13, 15) * tile), "the roof stands over the hall's floor", "%s" % [roof.ground_in_world()])
	ok(roof.drawn_in_world() == Rect2(Vector2(19, 8) * tile - Vector2(0.0, Depth.WALL_LIFT), Vector2(13, 15) * tile), "and is drawn as high as the walls it rests on")
	# The roof, and the party. The hall's shift post (a day watch and a night watch under the roof, 2026-11-19) is set aside, out of
	# the watch's lists and unseen, so the only figure under the roof below is the one placed here.
	var watch: StealthWatch = scene.stealth
	for called in ["DayWatch", "NightWatch"]:
		var keeper: Guard = scene.get_node("Map").find_child(called, true, false)
		if watch != null and keeper != null:
			watch.guards.erase(keeper)
			watch.off_shift.erase(keeper)
			keeper.visible = false
			keeper.process_mode = Node.PROCESS_MODE_DISABLED
	scene.party.teleport(Grid.tile_to_world(Vector2i(8, 15)))
	await wait(0.6)
	await settle(3)
	ok(roof.fade_now() == 1.0, "with the party out in the yard the roof is whole", "%s" % [roof.fade_now()])
	var far := CombatantSprite.new()
	scene.add_child(far)
	far.setup(null, load("res://art/terrain/first_area_tiles.png"), false)
	far.z_as_relative = false
	far.z_index = ExplorationParty.PARTY_Z_BOTTOM
	far.global_position = Grid.tile_to_world(Vector2i(25, 12))
	await settle(3)
	var for_far := false
	for cut in roof.cuts_now():
		for_far = for_far or Vector2(cut.x, cut.y).distance_to(DepthView.body_middle(far)) < 2.0
	ok(for_far, "somebody under it whom the player can see is seen through it", "%d cutaways" % roof.cuts_now().size())
	far._shown_alpha = 0.0
	far.hidden_alpha = 0.0
	await settle(2)
	ok(roof.cuts_now().is_empty(), "and nobody the player cannot see")
	var signs := 0
	for thing in get_tree().get_nodes_in_group(Depth.THINGS):
		if thing is Node2D and thing.is_visible_in_tree() and roof.ground_in_world().has_point(thing.global_position):
			signs += 1
	ok(signs > 0 and roof.cuts_now().is_empty(), "what is to be found in the hall is under the roof until somebody comes near", "%d things under it" % signs)
	scene.party.teleport(Grid.tile_to_world(Vector2i(17, 15)))
	await wait(0.15)
	await settle(3)
	var on_the_way: float = roof.fade_now()
	await wait(0.6)
	await settle(3)
	ok(on_the_way > 0.0 and on_the_way < 1.0 and roof.fade_now() == 0.0, "two tiles from it, it fades away, and not at once", "%.2f on the way, then %.2f" % [on_the_way, roof.fade_now()])
	scene.party.teleport(Grid.tile_to_world(Vector2i(24, 14)))
	await wait(0.3)
	await settle(3)
	ok(roof.fade_now() == 0.0, "and stays away while they are under it")
	scene.party.teleport(Grid.tile_to_world(Vector2i(8, 15)))
	await wait(0.7)
	await settle(3)
	ok(roof.fade_now() == 1.0, "back out in the yard, it is whole again")
	roof.fades = false
	scene.party.teleport(Grid.tile_to_world(Vector2i(24, 14)))
	await wait(0.6)
	await settle(3)
	ok(roof.fade_now() == 1.0 and roof.cuts_now().is_empty(), "a roof that does not fade stays whole, whoever is under it")
	roof.fades = true
	# The arch and the tree.
	ok(arch.moves_now() == 0.0 and arch.offset_for(Vector2(9999.0, 0.0)) == Vector2.ZERO, "an arch rests on its walls: it does not move")
	ok(arch._front_shows(), "over a way that faces us, its front shows")
	scene.party.teleport(Grid.tile_to_world(Vector2i(3, 17)))
	await wait(0.3)
	await settle(3)
	ok(arch.fade_now() == 1.0 and not arch.cuts_now().is_empty(), "whoever walks under it is seen through it, and it stays whole", "%d cutaways" % arch.cuts_now().size())
	ok(tree.moves_now() == Depth.PIECE_MOVES_FRONT, "a tree's crown moves")
	var crown := tree.ground_in_world().get_center()
	ok(tree.offset_for(crown) == Vector2.ZERO and tree.offset_for(crown + Vector2(1000.0, 0.0)).x < 0.0 and tree.offset_for(crown - Vector2(1000.0, 0.0)).x > 0.0,
		"away from the view's middle, whichever side that is")
	ok(tree._raised == Depth.RAISED_LIFT, "and it stands on top of its planter, which is raised ground", "%s" % [tree._raised])
	# Where it is drawn goes by the view's middle, which a headless run does not keep: held in its place for this.
	tree.moves = 0.0
	scene.party.teleport(Grid.tile_to_world(Vector2i(9, 10)))
	await wait(0.3)
	await settle(3)
	ok(not tree.cuts_now().is_empty() and tree.fade_now() == 1.0, "whoever stands under the crown is seen through it", "%d cutaways" % tree.cuts_now().size())
	scene.party.teleport(Grid.tile_to_world(Vector2i(3, 20)))
	# A figure of another scene stands under the crown: in every suite the game's own fight is running behind the map being tested,
	# and inside a full pass one of its figures stood here and opened a cutaway in the tree (2026-11-15). It is nobody of the stage's.
	var stranger := CombatantSprite.new()
	get_tree().root.add_child(stranger)
	stranger.setup(null, load("res://art/terrain/first_area_tiles.png"), false)
	stranger.global_position = Grid.tile_to_world(Vector2i(9, 10))
	await wait(0.3)
	await settle(3)
	# Said with who it is about, if anybody.
	var still_under := []
	for cut in tree.cuts_now():
		var who := "nobody's"
		for figure in get_tree().get_nodes_in_group(Depth.FIGURES):
			if figure is CombatantSprite and DepthView.body_middle(figure).distance_to(Vector2(cut.x, cut.y)) < 2.0:
				who = str(figure.get_path())
		for thing in get_tree().get_nodes_in_group(Depth.THINGS):
			if thing is Node2D and thing.global_position.distance_to(Vector2(cut.x, cut.y)) < 2.0:
				who = str(thing.get_path())
		still_under.append("%s at %s" % [who, scene._tile_map.local_to_map(scene._tile_map.to_local(Vector2(cut.x, cut.y)))])
	ok(tree.cuts_now().is_empty(), "and nothing is cut away with nobody under it, not even for a figure of another scene standing there", ", ".join(still_under))
	stranger.queue_free()
	tree.moves = -1.0
	await a_tree_in_parts(scene, tree)
	await pieces_as_painted(scene, tree)
	# The town below.
	ok(town.moves_now() == Depth.PIECE_MOVES_BEHIND and town.fade_now() == 1.0 and town.cuts_now().is_empty(), "the town below moves, and is never seen through")
	var below := town.global_position
	ok(town.offset_for(below + Vector2(600.0, 0.0)).is_equal_approx(Vector2(300.0, 0.0)), "it lags after the view")
	ok(town.everywhere and town.offset_for(below + Vector2(100000.0, 0.0)).is_equal_approx(Vector2(50000.0, 0.0)), "it is everywhere, so nothing holds it back: it has no end to come to")
	var cells: Rect2i = town._cells_in_view()
	ok(cells.size.x > 0 and cells.size.y > 0 and cells.position.x % DepthPiece.VIEW_STEP_CELLS == 0 and cells.size.x % DepthPiece.VIEW_STEP_CELLS == 0,
		"and is drawn over whatever the view shows, a few cells at a time", "%s" % [cells])
	var windowed := DepthPiece.new()
	windowed.layer = DepthPiece.Layer.BEHIND
	windowed.size_tiles = Vector2i(4, 3)
	ok(windowed.drawn_rect().size == windowed.ground_rect().size + Vector2.ONE * Depth.BEHIND_MARGIN_TILES * tile * 2.0,
		"one that is not everywhere is drawn bigger than the ground it is seen through, by as far as it can move")
	windowed.free()
	# The doors into the hall: real ones, each in a wall that runs north to south.
	var hall_door = scene.find_children("HallDoor", "", true, false)
	ok(not hall_door.is_empty() and hall_door[0] is StealthDoor and not hall_door[0].is_open, "the way into the hall has a door, shut")
	if not hall_door.is_empty():
		var door: StealthDoor = hall_door[0]
		var stood = door.get_node_or_null("DepthUpright")
		ok(stood != null and stood.visible and stood.lift == Depth.WALL_LIFT, "it stands as tall as the wall it is in", "%s" % [stood.lift if stood != null else -1.0])
		# At the side of its tile the hall is on, so it meets the hall's roof (the designer, 2026-11-15: "Put the door closer to the
		# building, to look connected").
		ok(stood != null and stood.foot.size.x < 0.5 and stood.foot.size.y > 0.99 and is_equal_approx(stood.foot.end.x, 1.0) and stood.face == 0.0,
			"in a wall we look along it is a leaf seen edge on, from the wall north of it to the wall south, at the side the hall is on, no front facing us",
			"%s" % [stood.foot if stood != null else Rect2()])
		var seen_through := false
		for cut in scene.depth_view.cuts_now():
			seen_through = seen_through or Vector2(cut.x, cut.y).distance_to(door.global_position) < 2.0
		ok(not seen_through and door.depth_stood and not scene.depth_view._upright_rise.has(Vector2i(18, 15)), "standing, it is not looked for through the wall, and a leaf covers nobody")
		scene.party.teleport(Grid.tile_to_world(Vector2i(17, 15)))
		await settle(2)
		door.interact(scene)
		await settle(2)
		ok(door.is_open and door.prompt == "Close", "it opens")
		ok(stood != null and stood.visible and stood.foot.size.x > 0.99 and stood.foot.size.y < 0.5 and stood.foot.position.y == 0.0 and stood.face == Depth.WALL_LIFT
			and door.depth_handle_west, "open, it lies back flat against the north side of the way, its face to us, the way clear below it and its ring at the end towards the yard",
			"%s, ring west %s" % [stood.foot if stood != null else Rect2(), door.depth_handle_west])
		door.interact(scene)
		await settle(2)
		ok(not door.is_open and door.prompt == "Open" and stood.foot.size.x < 0.5, "shuts")
		door.interact(scene)
		await settle(2)
		ok(door.is_open, "and opens again")
	# The cellar's door has the hall and its roof to its west: it stands at its west side, and its ring is at its east end.
	var cellar_door = scene.find_children("CellarDoor", "", true, false)
	if not cellar_door.is_empty():
		var stood = cellar_door[0].get_node_or_null("DepthUpright")
		ok(stood != null and stood.visible and stood.foot.position.x == 0.0 and stood.foot.size.x < 0.5 and not cellar_door[0].depth_handle_west,
			"the cellar's door, with the hall's roof to its west, stands at its west side", "%s" % [stood.foot if stood != null else Rect2()])
	# The small box at their feet (ExplorationParty; the designer, 2026-11-14): pressed against the yard's north wall, the point
	# they stand on comes within the little there is of the box above it, and is still on the yard's floor.
	scene.party.teleport(Grid.tile_to_world(Vector2i(8, 8)))
	for i in 200:
		if not scene.party._step(Vector2.UP, 0.016):
			break
	var wall_foot: float = Grid.tile_to_world(Vector2i(8, 8)).y - Grid.TILE_SIZE * 0.5
	var gap: float = scene.party.leader.global_position.y - wall_foot
	ok(gap >= Grid.tiles(ExplorationParty.BODY_ABOVE_TILES) - 0.01 and gap < Grid.tiles(ExplorationParty.BODY_ABOVE_TILES) + 20.0 and scene.is_walkable(scene.party.leader.global_position),
		"pressed against a wall to the north, they come right up to it, the point they stand on still on the floor", "%.0f pixels from it" % gap)
	scene.party.teleport(Grid.tile_to_world(Vector2i(3, 16)) + Vector2(Grid.TILE_SIZE * 0.25, 0.0))
	var through := false
	for i in 200:
		scene.party._step(Vector2.DOWN, 0.016)
		through = through or scene.party.leader.global_position.y > Grid.tile_to_world(Vector2i(3, 18)).y
	ok(through, "and a quarter of a tile off the middle of the one-tile way between the gateposts, they still walk straight into it")
	scene.party._set_walking(false)
	# The store's door, in the yard's north wall, faces us.
	var store_door = scene.find_children("StoreDoor", "", true, false)
	ok(not store_door.is_empty() and store_door[0] is StealthDoor and not store_door[0].is_open, "the store off the yard has a door, shut")
	if not store_door.is_empty():
		var door: StealthDoor = store_door[0]
		await settle(2)
		var stood = door.get_node_or_null("DepthUpright")
		# Its front takes over all but a leaf's thickness of what is lifted (the designer, 2026-11-15: "a character would be seeing the
		# door itself, not above it").
		ok(stood != null and stood.visible and stood.foot.size == Vector2.ONE and stood.lift == Depth.WALL_LIFT and stood.face == Depth.WALL_LIFT and scene.depth_view._upright_rise.has(Vector2i(6, 7))
			and is_equal_approx(stood.top_deep, StealthDoor.LEAF_TILES), "in a wall that runs east to west it fills its tile, its whole front facing us and over what is lifted, its top only a leaf thick",
			"%s, top %.2f deep" % [stood.foot if stood != null else Rect2(), stood.top_deep if stood != null else -1.0])
		door.set_open(true)
		await settle(2)
		ok(stood != null and stood.visible and stood.foot.size.x < 0.5 and stood.foot.size.y > 0.99 and stood.face == Depth.WALL_LIFT and not scene.depth_view._upright_rise.has(Vector2i(6, 7))
			and is_equal_approx(stood.top_deep, 1.0), "open, a leaf along the side of its frame, the way through clear beside it")
		door.set_open(false)
		await settle(2)
		# Its pictures (the designer, 2026-11-15: "I'd like doors to have a slot for my artist's pictures"): the slot's (the designer's
		# door, 2026-12-11), drawn in code when that is empty; with one of its own it shows that, its top and its front each their share.
		ok(door.depth_picture() == Depth.slot("door_shut"), "a door shows the picture in its slot, or is drawn in code with none there",
			str(door.depth_picture()))
		var picture := ImageTexture.create_from_image(Image.create(256, 448, false, Image.FORMAT_RGBA8))
		door.own_shut = picture
		ok(door.depth_picture() == picture and not door.depth_side_on, "given a picture of its own, shut and facing us, it shows that")
		var whole := Rect2(-128.0, -192.0, 256.0, 448.0)
		var top := StealthDoor.picture_source(Vector2(256, 448), Rect2(-128.0, -192.0, 256.0, 41.0), whole)
		var front := StealthDoor.picture_source(Vector2(256, 448), Rect2(-128.0, -151.0, 256.0, 407.0), whole)
		ok(top.is_equal_approx(Rect2(0, 0, 256, 41)) and front.is_equal_approx(Rect2(0, 41, 256, 407)), "its top and its front each take their own share of it",
			"%s, %s" % [top, front])
		door.own_shut = null
	if not hall_door.is_empty():
		ok(hall_door[0].depth_side_on, "and a door in a wall we look along is told so, for its pictures seen edge on and open")
	ok(LightView.open_sky_colour() == Color.WHITE, "at noon a roof is as bright as day")
	Campaign.set_clock(23)
	await wait(0.5)
	await settle(3)
	ok(LightView.open_sky_colour().get_luminance() < 0.75, "and at night it darkens with the sky, whatever lights the room under it", "%.2f" % LightView.open_sky_colour().get_luminance())
	Campaign.set_clock(12)
	LightView.plays_headless = false
	LightView.sky_ease_seconds = 2.5
	far.queue_free()
	scene.queue_free()
	MenuPause.clear(get_tree())
	await settle(3)
	log_line("")


## A picture made here, `size` pixels of one colour: a tree's parts and a figure for a test (never saved, never the artist's).
func test_picture(size: Vector2i) -> ImageTexture:
	var image := Image.create(size.x, size.y, false, Image.FORMAT_RGBA8)
	image.fill(Color(0.45, 0.35, 0.25, 1.0))
	return ImageTexture.create_from_image(image)


## A figure of nobody's on `scene`'s map at `tile`, to sort and see through.
func stand_in(scene: Node, tile: Vector2i) -> CombatantSprite:
	var figure := CombatantSprite.new()
	scene.add_child(figure)
	figure.setup(null, test_picture(Vector2i(128, 256)), false)
	figure.z_as_relative = false
	figure.z_index = ExplorationParty.PARTY_Z_BOTTOM
	figure.global_position = Grid.tile_to_world(tile)
	return figure


## A tree's canopy, trunk and roots painted apart (DepthPiece "A tree in parts", TreeArt; docs/tree_art_spec.md; the designer and
## their artist, 2026-12-16), on the Light stage: the stage's own tree, the placeholder, and one made here with pictures of its own.
func a_tree_in_parts(scene: ExplorationScene, tree: DepthPiece):
	log_line("")
	log_line("======== layers: a tree in parts ========")
	var tile := float(Grid.TILE_SIZE)
	ok(Depth.tree_moves(Depth.TREE_MOVES_AT) == Depth.PIECE_MOVES_FRONT and is_equal_approx(Depth.tree_moves(Depth.TREE_MOVES_AT * 2.0), Depth.PIECE_MOVES_FRONT * 2.0)
		and Depth.tree_moves(100000.0) == Depth.TREE_MOVES_MOST and Depth.tree_moves(0.0) == 0.0, "a taller tree's crown leans further as the view moves, up to a most")
	ok(is_equal_approx(tree.crown_height(), tree.height) and tree.moves_now() == Depth.PIECE_MOVES_FRONT, "the stage's tree, as tall as ever, leans as it always did")
	var top: float = scene.depth_view._top
	ok(tree.parts_apart() and tree.trunk_part() != null and tree.roots_part() != null and tree.trunk_part().is_visible_in_tree() and tree.roots_part().is_visible_in_tree(),
		"its trunk and roots are drawn apart from its crown")
	if tree.parts_apart():
		var middle_y: float = tree.global_position.y + tree._tile_middle().y
		ok(not tree.trunk_part().z_as_relative and tree.trunk_part().z_index == Depth.z_at(tree.trunk_sorts_at() - 1.0, top) and tree.trunk_part().z_index < Depth.PIECE_Z_FRONT,
			"its trunk sorts among the figures by its foot, under its crown", "z %d" % tree.trunk_part().z_index)
		ok(not tree.roots_part().z_as_relative and tree.roots_part().z_index == Depth.z_at(middle_y - 1.0, top) and tree.roots_part().z_index < tree.trunk_part().z_index,
			"its roots lie on its planter: over the planter's own row, under its trunk and whoever stands up there", "z %d" % tree.roots_part().z_index)
	# One painted in parts, its Trunk Top a little to the east of its foot.
	var art := TreeArt.new()
	art.canopy = test_picture(Vector2i(400, 300))
	art.canopy_attach = Vector2(100.0, 220.0)
	art.trunk = test_picture(Vector2i(80, 600))
	art.trunk_foot = Vector2(40.0, 590.0)
	art.trunk_top = Vector2(60.0, 60.0)
	art.roots = test_picture(Vector2i(200, 100))
	art.roots_foot = Vector2(100.0, 40.0)
	ok(art.problems().is_empty(), "pictures with their points in order are not warned of", "%s" % [art.problems()])
	var wrong := TreeArt.new()
	wrong.trunk = art.trunk
	wrong.trunk_foot = Vector2(40.0, 60.0)
	wrong.trunk_top = Vector2(40.0, 590.0)
	ok(not wrong.problems().is_empty(), "a Trunk Top under its Trunk Foot is")
	var painted := DepthPiece.new()
	painted.name = "PaintedTree"
	painted.kind = DepthPiece.Kind.TREE
	painted.tree_art = art
	tree.get_parent().add_child(painted)
	painted.position = tree.position + Vector2(-6.0, 0.0) * tile
	await settle(4)
	ok(painted._raised == 0.0 and painted.parts_apart() and painted.trunk_part().is_visible_in_tree(), "a tree painted in parts on the yard's floor draws them apart",
		"raised %s" % [painted._raised])
	var foot := painted.tree_foot()
	ok(foot.is_equal_approx(painted._tile_middle() + Vector2(0.0, DepthPiece.FOOT_BELOW_TILES * tile)) and is_equal_approx(painted.mirror_line(), foot.y),
		"its trunk stands a little below the middle of its tile, where its reflection is turned over")
	ok(painted.attach_point().is_equal_approx(foot + Vector2(20.0, -530.0)), "its canopy is held where the trunk picture's Trunk Top is, seen from its Trunk Foot",
		"%s from %s" % [painted.attach_point(), foot])
	ok(is_equal_approx(painted.crown_height(), 530.0 - DepthPiece.FOOT_BELOW_TILES * tile) and is_equal_approx(painted.moves_now(), Depth.tree_moves(painted.crown_height())),
		"how high it stands is its trunk's, and how far it leans goes by that", "%s, %s" % [painted.crown_height(), painted.moves_now()])
	var crown: Rect2 = painted.drawn_rect()
	ok(crown.position.is_equal_approx(painted.attach_point() - Vector2(100.0, 220.0)) and crown.size.is_equal_approx(Vector2(400.0, 300.0)),
		"its canopy is drawn about its Canopy Attach, at its own size", "%s" % [crown])
	ok(is_equal_approx(painted.ground_rect().position.y + 220.0, painted._tile_middle().y), "and what it is over on the ground is that dropped to its tile")
	ok(painted.roots_part().z_index == DepthPiece.ROOTS_Z and not painted.roots_part().z_as_relative and DepthPiece.ROOTS_Z < ExplorationParty.PARTY_Z_BOTTOM,
		"its roots lie on the floor, under everything that stands or walks")
	ok(painted.trunk_part().texture_filter == CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS and painted.roots_part().texture_filter == CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS,
		"its pictures are drawn smooth, so a swaying canopy does not crawl")
	# Never apart: the foot stays, and where the trunk ends the canopy begins, however the view leans it and the wind sways it.
	painted._offset = Vector2(60.0, -8.0)
	painted._sway = Vector2(14.0, 2.0)
	painted._sway_turn = 0.06
	var held := painted.attach_point()
	var beside := held + Vector2(30.0, 10.0)
	ok(painted._bent(foot, 0.0) == foot and painted._bent(foot + Vector2(25.0, 0.0), 0.0) == foot + Vector2(25.0, 0.0), "its trunk's foot stays where it stands")
	ok(painted._bent(held, 0.9999).distance_to(painted._bent(held, 1.0)) < 0.5 and painted._bent(beside, 0.9999).distance_to(painted._bent(beside, 1.0)) < 0.5,
		"its trunk bends up to where the canopy is held with no seam")
	ok(painted._bent(held, 1.0).is_equal_approx(held + painted._offset + painted._sway)
		and painted._bent(beside, 1.0).is_equal_approx(held + painted._offset + painted._sway + (beside - held).rotated(painted._sway_turn)),
		"and above that its picture moves as the canopy does: held where the canopy is, turned with it")
	# None of it is drawn again for that (2026-12-25; docs/performance.md): the crown's canvas is moved, and the trunk's shader, told the
	# same, bends it. That the two look alike is the probe treesame's to show, which wants a window.
	painted._move_the_tree()
	ok(painted._canvas.transform.is_equal_approx(painted._crown_from(held)) and (painted._canvas.transform * Vector2.ZERO).is_equal_approx(painted._bent(held, 1.0))
		and (painted._canvas.transform * (beside - held)).is_equal_approx(painted._bent(beside, 1.0)), "its crown is moved to where its trunk's top is bent to, and turned with it")
	var told: ShaderMaterial = painted.trunk_part().material
	ok(told.get_shader_parameter("bends") == 1.0 and told.get_shader_parameter("foot") == foot and told.get_shader_parameter("held") == held
		and told.get_shader_parameter("lean") == painted._offset and told.get_shader_parameter("sway") == painted._sway
		and is_equal_approx(told.get_shader_parameter("turn"), painted._sway_turn), "and its trunk's shader is told where its foot and its top are, and how far it leans, sways and turns")
	ok(painted._material.shader == tree._material.shader and told.shader == tree._material.shader and painted._shade.material.shader == tree._shade.material.shader,
		"every piece shares its shaders with the rest")
	# Who is drawn over it and who is seen through it.
	var behind := stand_in(scene, Vector2i(3, 10))
	var in_front := stand_in(scene, Vector2i(3, 12))
	await settle(4)
	ok(behind.z_index < painted.trunk_part().z_index and in_front.z_index > painted.trunk_part().z_index and painted.trunk_part().z_index < Depth.PIECE_Z_FRONT,
		"whoever stands behind its foot is drawn under its trunk, whoever stands in front over it, and its canopy over both",
		"%d, trunk %d, %d" % [behind.z_index, painted.trunk_part().z_index, in_front.z_index])
	# By where they are, not how many: as the view leans it, the trunk's top may be over something to be found too (headless, the
	# view stays east of it and leans it over the stage's Goal), and that is seen through as under a crown.
	var through_trunk := []
	for cut in painted.trunk_cuts_now():
		through_trunk.append(Vector2(cut.x, cut.y))
	var cut_at := func(figure: CombatantSprite) -> bool:
		return through_trunk.any(func(point: Vector2) -> bool: return point.distance_to(DepthView.body_middle(figure)) < 2.0)
	ok(cut_at.call(behind) and not cut_at.call(in_front),
		"the one behind is seen through the trunk, and nothing is cut away for the one in front", "%s" % [through_trunk])
	behind.queue_free()
	in_front.queue_free()
	# In the Inspector, only what a tree painted in parts uses.
	var listed := {}
	for property in painted.get_property_list():
		listed[property.name] = property.usage & PROPERTY_USAGE_EDITOR != 0
	ok(listed.get("tree_art", false) and listed.get("tree_size", false) and listed.get("flip", false) and not listed.get("height", true)
		and not listed.get("size_tiles", true) and not listed.get("picture", true),
		"the Inspector shows its Tree Art, Tree Size and Flip, and not the Height, Size Tiles or Picture its pictures decide")
	var not_a_tree := {}
	for property in scene.find_child("RoofOverHall", true, false).get_property_list():
		not_a_tree[property.name] = property.usage & PROPERTY_USAGE_EDITOR != 0
	ok(not not_a_tree.get("tree_art", true) and not not_a_tree.get("flip", true) and not_a_tree.get("height", false), "and a roof none of a tree's, its Height as always")
	# Mirrored, and bigger.
	painted.flip = true
	ok(painted.attach_point().is_equal_approx(foot + Vector2(-20.0, -530.0)) and is_equal_approx(painted.drawn_rect().position.x, painted.attach_point().x - 300.0),
		"Flip mirrors all of it about its foot", "%s, %s" % [painted.attach_point(), painted.drawn_rect()])
	painted.flip = false
	painted.tree_size = 2.0
	ok(painted.attach_point().is_equal_approx(foot + Vector2(40.0, -1060.0)) and painted.drawn_rect().size.is_equal_approx(Vector2(800.0, 600.0))
		and painted.tree_foot() == foot and painted.moves_now() == Depth.TREE_MOVES_MOST,
		"Tree Size two makes it twice as tall and wide on the same foot, and a landmark's lean is held to the most", "%s, %s" % [painted.attach_point(), painted.moves_now()])
	painted.queue_free()
	await settle(2)
	await out_of_view(scene, tree)
	log_line("")


## What the view does not show rests, but for a look about every RESTS_SECONDS (DepthPiece "Every frame, in the game"): a tree in view
## and one far off, and the far one as it should be when the view comes to it.
func out_of_view(scene: ExplorationScene, tree: DepthPiece):
	log_line("-- what the view does not show")
	var tile := float(Grid.TILE_SIZE)
	var was_at := scene.party_position()
	# A view of the suite's own: the one there is belongs to the game's fight, which runs behind the map.
	var old_view := get_viewport().get_camera_2d()
	var view := Camera2D.new()
	scene.add_child(view)
	view.global_position = was_at
	view.make_current()
	var near := DepthPiece.new()
	var far := DepthPiece.new()
	for one in [near, far]:
		one.kind = DepthPiece.Kind.TREE
		tree.get_parent().add_child(one)
	near.global_position = was_at + Vector2(1.0, 0.0) * tile
	far.global_position = was_at + Vector2(60.0, 0.0) * tile
	await settle(4)
	var frames := [near.kept_up, far.kept_up]
	await settle(20)
	ok(near.kept_up - frames[0] == 20 and far.kept_up - frames[1] == 20, "headless, where nothing is shown, all of them are kept up every frame")
	DepthPiece.rests_headless = true
	await settle(3)
	ok(near._in_view() and not far._in_view(), "of a tree beside the party and one sixty tiles off, the view shows the first", "the view %s" % [DepthPiece._view])
	frames = [near.kept_up, far.kept_up, Engine.get_process_frames()]
	await wait(2.0)
	var passed: int = Engine.get_process_frames() - frames[2]
	ok(absi(near.kept_up - frames[0] - passed) <= 1, "which is kept up every frame", "%d of %d frames" % [near.kept_up - frames[0], passed])
	ok(far.kept_up - frames[1] >= 2 and far.kept_up - frames[1] <= 7, "the other about twice a second", "%d times in two seconds, of %d frames" % [far.kept_up - frames[1], passed])
	# The view comes to it at one jump: from that frame on it is kept up as the rest are, its crown leaning for where the view is.
	view.global_position = far.global_position
	await settle(3)
	frames = [near.kept_up, far.kept_up, Engine.get_process_frames()]
	await settle(20)
	passed = Engine.get_process_frames() - int(frames[2])
	ok(far._in_view() and absi(far.kept_up - int(frames[1]) - passed) <= 1, "as the view comes to it, it is kept up every frame", "%d of %d" % [far.kept_up - int(frames[1]), passed])
	ok(not near._in_view() and near.kept_up - int(frames[0]) <= 2, "and the one left behind rests", "%d" % [near.kept_up - int(frames[0])])
	# All that is drawn of one, wherever it is drawn: at rest, leaning and swaying.
	var reach: Rect2 = far._reach_now()
	ok(reach.encloses(Rect2(far.global_position + far.drawn_rect().position, far.drawn_rect().size)) and reach.has_point(far.global_position + far.tree_foot())
		and reach.has_point(far.global_position + far.attach_point() + Vector2.ONE * tile), "what is asked of the view is all of it: its crown, its trunk and its foot")
	# The town below has no end, so the view always shows some of it.
	var town: DepthPiece = scene.find_child("TownBelow", true, false)
	ok(town._in_view(), "the town below, being everywhere, never rests")
	DepthPiece.rests_headless = false
	near.queue_free()
	far.queue_free()
	view.queue_free()
	if old_view != null:
		old_view.make_current()
	await settle(4)


## Pieces drawn as painted, things that stand on raised ground and cast their own shadows, and a front painted as one (DepthPiece
## "As painted" and "Its own shadow", Facade, DepthView "A front painted as one"; docs/depth_art_spec.md; the designer's Evergrove
## pass, 2026-12-17), on the Light stage.
func pieces_as_painted(scene: ExplorationScene, tree: DepthPiece):
	log_line("")
	log_line("======== layers: as painted ========")
	var tile := float(Grid.TILE_SIZE)
	var top: float = scene.depth_view._top
	var roof: DepthPiece = scene.find_child("RoofOverHall", true, false)
	ok(roof != null and roof.picture_fit == DepthPiece.Fit.STRETCHED and not roof.as_painted() and roof.sways == 0.0,
		"a piece placed before is stretched over what it covers and still, as it always was")
	var statue := DepthPiece.new()
	statue.name = "PaintedStatue"
	statue.kind = DepthPiece.Kind.STATUE
	tree.get_parent().add_child(statue)
	statue.position = tree.position + Vector2(-6.0, 0.0) * tile
	await settle(3)
	var statue_tile := Vector2i((statue.global_position / tile).floor())
	var ground := statue.ground_rect()
	var foot := Vector2(ground.get_center().x, ground.end.y)
	var tall: float = DepthPiece.STAND_HEIGHTS[DepthPiece.Kind.STATUE]
	ok(statue._raised == 0.0 and statue.drawn_rect() == Rect2(ground.position.x, foot.y - tall, tile, tall) and not statue.casts_its_shadow(),
		"a placeholder statue on the floor stands as it always did, and casts no shadow of its own", "%s" % [statue.drawn_rect()])
	statue.picture = test_picture(Vector2i(300, 500))
	ok(statue.drawn_rect() == Rect2(ground.position.x, foot.y - tall, tile, tall), "given a picture, it is stretched to that as pictures always were")
	statue.picture_fit = DepthPiece.Fit.AS_PAINTED
	ok(statue.as_painted() and statue.drawn_rect().is_equal_approx(Rect2(foot - Vector2(150.0, 500.0), Vector2(300.0, 500.0))),
		"as painted, it is its own size, the middle of its bottom edge on its foot", "%s" % [statue.drawn_rect()])
	statue.picture_anchor = Vector2(50.0, 450.0)
	statue.picture_scale = 2.0
	ok(statue.drawn_rect().is_equal_approx(Rect2(foot - Vector2(100.0, 900.0), Vector2(600.0, 1000.0))) and statue.pivot().is_equal_approx(foot),
		"its Picture Anchor goes on its foot and Picture Scale sizes it about that, which is what it turns about", "%s" % [statue.drawn_rect()])
	statue.flip = true
	ok(statue.drawn_rect().is_equal_approx(Rect2(foot - Vector2(500.0, 900.0), Vector2(600.0, 1000.0))) and statue.pivot().is_equal_approx(foot),
		"Flip mirrors it about its anchor, which stays on its foot", "%s" % [statue.drawn_rect()])
	statue.flip = false
	await settle(3)
	ok(statue.z_index == Depth.z_at(statue.foot_in_world() - 1.0, top), "it sorts by its foot as before, however big it is drawn")
	# Seen through about whoever is behind what reaches past its tile: two tiles east, where a stretched picture never reached.
	var behind := stand_in(scene, statue_tile + Vector2i(2, -1))
	var beyond := stand_in(scene, statue_tile + Vector2i(4, -1))
	await settle(4)
	var cut_at := func(figure: CombatantSprite) -> bool:
		return Array(statue.cuts_now()).any(func(cut: Vector3) -> bool: return Vector2(cut.x, cut.y).distance_to(DepthView.body_middle(figure)) < 2.0)
	ok(cut_at.call(behind) and not cut_at.call(beyond), "whoever is behind what it reaches past its tile is seen through it, and nobody past it",
		"%s" % [statue.cuts_now()])
	behind.queue_free()
	beyond.queue_free()
	# Its own shadow.
	var shade: Node2D = statue._shadow_canvas
	var casts := CombatantSprite.shadows_cast_at(statue.global_position + statue.anchor_point())
	ok(statue.casts_its_shadow() and shade != null and shade.is_visible_in_tree() and not shade.z_as_relative and shade.z_index == DepthPiece.ROOTS_Z,
		"with a picture it casts its own shadow, lying on the floor under everybody", "z %s" % [shade.z_index if shade != null else -1])
	ok(not casts.is_empty() and statue.shadows_drawn == casts.size(), "one for each light that throws one, by the figures' own rule: the sun's at noon",
		"%d of %d" % [statue.shadows_drawn, casts.size()])
	ok(shade != null and shade.texture_filter == CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS and statue._canvas.texture_filter == CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		and statue._canvas.texture_repeat == CanvasItem.TEXTURE_REPEAT_DISABLED, "a picture drawn as painted is drawn smooth and never repeated, its shadow too")
	# On raised ground: on top of it.
	statue.position = tree.position
	await settle(3)
	var raised: float = tree._raised
	var planter := statue.ground_rect()
	ok(raised > 0.0 and is_equal_approx(statue._raised, raised) and statue.anchor_point().is_equal_approx(Vector2(planter.get_center().x, planter.end.y - raised)),
		"on the tree's planter it stands on top of the planter, as the tree does", "raised %s, %s" % [statue._raised, statue.anchor_point()])
	var middle_y: float = statue.global_position.y + planter.end.y - tile * 0.5
	ok(shade != null and shade.z_index == Depth.z_at(middle_y - 1.0, top) and shade.z_index > DepthPiece.ROOTS_Z,
		"and its shadow lies on the planter, over the planter's own row", "z %s" % [shade.z_index if shade != null else -1])
	statue.picture_fit = DepthPiece.Fit.STRETCHED
	ok(is_equal_approx(statue.drawn_rect().end.y, planter.end.y - raised), "stretched too: a thing that stands is no longer drawn sunk into raised ground")
	statue.picture_fit = DepthPiece.Fit.AS_PAINTED
	# Swaying.
	statue.sways = 1.0
	statue._sway_clock = 0.0
	await settle(3)
	ok(statue._sway_clock > 0.0, "given Sways, the wind sways it")
	statue._sway_turn = 0.04
	var swayed := statue._turn_now()
	statue.sways = 0.5
	var less := statue._turn_now()
	statue.sways = 0.0
	ok(is_equal_approx(swayed, 0.04) and is_equal_approx(less, 0.02) and statue._turn_now() == 0.0, "as far as its Sways says, and not at all with none",
		"%s, %s" % [swayed, less])
	# In the Inspector.
	var listed := {}
	for property in statue.get_property_list():
		listed[property.name] = property.usage & PROPERTY_USAGE_EDITOR != 0
	ok(listed.get("picture_fit", false) and listed.get("picture_anchor", false) and listed.get("picture_scale", false) and listed.get("flip", false)
		and listed.get("sways", false) and not listed.get("tree_art", true), "the Inspector shows how its picture is drawn, its anchor and scale, Flip and Sways")
	statue.picture_fit = DepthPiece.Fit.STRETCHED
	listed.clear()
	for property in statue.get_property_list():
		listed[property.name] = property.usage & PROPERTY_USAGE_EDITOR != 0
	ok(listed.get("picture_fit", false) and not listed.get("picture_anchor", true) and not listed.get("picture_scale", true),
		"and its anchor and scale only while it is drawn as painted")
	statue.queue_free()
	# One in front: about the point over the middle of its ground, Height up.
	var balcony := DepthPiece.new()
	balcony.kind = DepthPiece.Kind.BALCONY
	balcony.size_tiles = Vector2i(2, 1)
	balcony.picture = test_picture(Vector2i(600, 200))
	balcony.picture_fit = DepthPiece.Fit.AS_PAINTED
	var over_ground := balcony.ground_rect()
	var held := over_ground.get_center() - Vector2(0.0, Depth.WALL_LIFT)
	ok(balcony.drawn_rect().is_equal_approx(Rect2(held - Vector2(300.0, 100.0), Vector2(600.0, 200.0))) and balcony.pivot().is_equal_approx(held),
		"one in front, as painted, is its own size about the point over the middle of its ground, Height up", "%s" % [balcony.drawn_rect()])
	balcony.picture_fit = DepthPiece.Fit.STRETCHED
	var stretched := balcony.drawn_rect()
	ok(balcony.pivot() == Vector2(stretched.get_center().x, stretched.position.y), "stretched, it turns about the middle of its top, where a sign hangs from")
	balcony.free()
	await settle(2)
	log_line("")
	log_line("======== layers: faces and tops wider than a tile, and a front painted as one ========")
	var face := test_picture(Vector2i(256, 192))
	ok(DepthView.part_for(face, Vector2i(5, 3), 1.0, false) == Rect2(0, 0, 256, 192) and DepthView.part_for(face, Vector2i(5, 3), 0.5, false) == Rect2(0, 0, 256, 96),
		"a face's picture is the whole face: over raised ground only its top share is drawn, no longer squashed into what shows")
	var long_wall := test_picture(Vector2i(768, 192))
	ok(Depth.tiles_in(long_wall) == Vector2i(3, 1) and DepthView.part_for(long_wall, Vector2i(4, 3), 1.0, false) == Rect2(256, 0, 256, 192)
		and DepthView.part_for(long_wall, Vector2i(-1, 3), 1.0, false) == Rect2(512, 0, 256, 192),
		"a face painted three tiles wide is laid over three tiles in turn, by their columns")
	var floor_top := test_picture(Vector2i(512, 512))
	ok(DepthView.part_for(floor_top, Vector2i(3, 5), 1.0, true) == Rect2(256, 256, 256, 256) and Depth.tiles_in(test_picture(Vector2i(256, 96))) == Vector2i.ONE,
		"a top two tiles by two, by their columns and rows; a tile's own picture is one tile")
	ok(Depth.with_normal_map(face) == face, "a picture with no normal map beside it is drawn as it is")
	var terrace_face := test_picture(Vector2i(512, 192))
	ok(DepthView.face_part({"face_picture": terrace_face, "face_whole": true, "at": Vector2i(7, 3), "face": 96.0, "lift": 96.0}) == Rect2(0, 0, 512, 192)
		and DepthView.face_part({"face_picture": terrace_face, "face_whole": true, "at": Vector2i(7, 3), "face": 48.0, "lift": 96.0}) == Rect2(0, 0, 512, 96)
		and DepthView.face_part({"face_picture": terrace_face, "at": Vector2i(7, 3), "face": 96.0, "lift": 96.0}) == Rect2(256, 0, 256, 192),
		"a TerraceEdge's face is its own tile's whole picture however big it is painted, a slot's wider one laid across tiles")
	var view: DepthView = scene.depth_view
	var lifts := view.lifts()
	var run := Vector2i(-9999, -9999)
	for at in lifts:
		if Depth.face_under(lifts, at) >= Depth.WALL_LIFT and Depth.face_under(lifts, at + Vector2i.RIGHT) >= Depth.WALL_LIFT:
			run = at
			break
	ok(run.x != -9999, "the stage has two walls side by side with their faces to the yard")
	var map: TileMap = view._tile_map
	var facade: Node2D = load("res://exploration/Facade.gd").new()
	facade.picture = test_picture(Vector2i(512, 300))
	map.add_child(facade)
	facade.position = map.map_to_local(run)
	ok(facade.first_tile(map) == run and facade.tiles_covered() == 2 and facade.drawn_height() == 300.0 and facade._get_configuration_warnings().is_empty(),
		"a Facade on the first of them covers as many tiles as its picture is wide")
	view.build()
	var found := {}
	for row in view.rows():
		# _Row.FACES.
		if is_instance_valid(row) and row.what == 1:
			for entry in row.tiles:
				if entry.has("facade"):
					found[entry.at] = entry.facade
	ok(found.size() == 2 and found.has(run) and found.has(run + Vector2i.RIGHT) and found[run].region == Rect2(0, 0, 256, 300)
		and found[run + Vector2i.RIGHT].region == Rect2(256, 0, 256, 300) and found[run].high == 300.0,
		"its picture is drawn over their faces, a tile's width of it on each and as tall as it is painted", "%s" % [found])
	facade.picture = test_picture(Vector2i(600, 300))
	ok(facade.tiles_covered() == 3 and facade.region_of(2) == Rect2(512, 0, 88, 300), "a picture that ends partway along a tile ends there")
	facade.flip = true
	ok(facade.region_of(0) == Rect2(344, 0, 256, 300) and facade.region_of(2) == Rect2(0, 0, 88, 300), "mirrored, it is read from its other end",
		"%s, %s" % [facade.region_of(0), facade.region_of(2)])
	facade.tiles_wide = 1
	ok(facade.tiles_covered() == 1, "Tiles Wide holds it to fewer tiles")
	# Over a way through the wall: a wall with its face to the yard and, east of it, ground that is not lifted.
	var way_run := Vector2i(-9999, -9999)
	for at in lifts:
		if Depth.face_under(lifts, at) >= Depth.WALL_LIFT and not lifts.has(at + Vector2i.RIGHT) and not view.objects().has(at + Vector2i.RIGHT):
			way_run = at
			break
	ok(way_run.x != -9999, "the stage has a wall with open ground east of it")
	facade.picture = test_picture(Vector2i(512, 300))
	facade.flip = false
	facade.tiles_wide = 0
	facade.position = map.map_to_local(way_run)
	view.build()
	var over_way := {}
	var as_a_top := false
	for row in view.rows():
		if not is_instance_valid(row):
			continue
		for entry in row.tiles:
			if entry.get("over_a_way", false):
				# _Row.FACES is 1, _Row.TOPS 0.
				if row.what == 1:
					over_way[entry.at] = entry
				as_a_top = as_a_top or row.what == 0
	var beside: Dictionary = over_way.get(way_run + Vector2i.RIGHT, {})
	ok(over_way.size() == 1 and not beside.is_empty() and beside.facade.wall == lifts[way_run] and beside.facade.region == Rect2(256, 0, 256, 300) and not as_a_top,
		"over the way beside it, the front goes on over the wall's height, with no top of its own drawn there", "%s" % [over_way.keys()])
	map.remove_child(facade)
	facade.free()
	view.build()
	var left := 0
	for row in view.rows():
		if is_instance_valid(row) and row.what == 1:
			for entry in row.tiles:
				left += 1 if entry.has("facade") else 0
	ok(left == 0, "taken away, the faces are their own again")
	await settle(2)
	log_line("")


func up_on_raised_ground():
	log_line("======== up on raised ground ========")
	LightView.plays_headless = true
	var encounter := EncounterDefinition.new()
	encounter.display_name = "On the terrace"
	encounter.terrain_scene = load(STAGE_TERRAIN)
	encounter.skip_deployment = true
	var spawns: Array[SpawnDefinition] = []
	for who in [["cyrus", 0, Vector2i(15, 17)], ["rat", 1, Vector2i(4, 10)]]:
		var one := SpawnDefinition.new()
		one.combatant_key = who[0]
		one.side = who[1]
		one.position = who[2]
		# Cat Burglar is his from 24.
		one.level = 30
		spawns.append(one)
	encounter.spawns = spawns
	var combat := await start_fight(encounter)
	await settle(3)
	var view: DepthView = combat.depth_view
	ok(view != null and not view.rows().is_empty() and view.rows()[0].get_parent() == combat.combatant_layer(), "in a fight the lifted rows are in the figures' own sorted layer")
	# What stands, and a tree's trunk and roots, are drawn among the fighters too, at their own height: at the layer's z of 0 a crate
	# was drawn under every one of them, in front of it or not (found 2026-12-16).
	var crate: DepthPiece = _game.find_child("YardCrate", true, false)
	ok(crate != null and crate._stand_holder != null and crate._stand_holder.get_parent() == combat.combatant_layer() and crate._stand_holder.z_index == 1,
		"a crate stands in the fighters' own layer at their height, sorted with them by its foot")
	if crate != null:
		crate.picture = test_picture(Vector2i(200, 220))
		await settle(3)
		var shade: Node2D = crate._shadow_canvas
		var on_the_floor := shade != null and crate._raised == 0.0 and shade.get_parent() == crate and not shade.z_as_relative and shade.z_index == 0
		var on_raised := shade != null and crate._raised > 0.0 and shade.get_parent() != crate and shade.get_parent().get_parent() == combat.combatant_layer()
		ok(shade != null and shade.is_visible_in_tree() and (on_the_floor or on_raised) and crate.shadows_drawn > 0,
			"given a picture, its shadow lies on the fight's ground, over it and under the fighters", "raised %s" % [crate._raised])
		crate.picture = null
		await settle(2)
		ok(not crate._shadow_canvas.visible, "and with none it casts none")
	var yard_tree: DepthPiece = _game.find_child("YardTree", true, false)
	var trunk_holder: Node2D = yard_tree.trunk_part().get_parent() if yard_tree != null and yard_tree.trunk_part() != null else null
	ok(yard_tree != null and yard_tree.parts_apart() and trunk_holder != null and trunk_holder.get_parent() == combat.combatant_layer() and trunk_holder.z_index == 1
		and is_equal_approx(trunk_holder.global_position.y, yard_tree.trunk_sorts_at()) and yard_tree.trunk_part().global_position.is_equal_approx(yard_tree.global_position),
		"so does the tree's trunk, sorted by its foot, and drawn where the tree is")
	var roots_holder: Node2D = yard_tree.roots_part().get_parent() if yard_tree != null and yard_tree.roots_part() != null else null
	var planter_north: float = yard_tree.global_position.y + yard_tree._tile_middle().y - Grid.TILE_SIZE * 0.5 if yard_tree != null else 0.0
	ok(roots_holder != null and roots_holder.get_parent() == combat.combatant_layer() and roots_holder.z_index == 1 and roots_holder.global_position.y > planter_north
		and roots_holder.global_position.y < yard_tree.global_position.y + yard_tree._tile_middle().y,
		"and its roots, on the planter, just after the planter's own row and before whoever stands up there")
	var cyrus: Dictionary = {}
	for comb in combat.combatants:
		if comb.get("combatant_key", "") == "cyrus":
			cyrus = comb
	ok(not cyrus.is_empty() and view != null, "Cyrus is here, who climbs anywhere")
	if cyrus.is_empty() or view == null:
		LightView.plays_headless = false
		await end_fight()
		return
	var sprite: CombatantSprite = cyrus.sprite
	ok(sprite.ground_lift == 0.0, "on the floor he is drawn where he stands")
	var terrace_row = null
	for row in view.rows():
		if is_equal_approx(row.position.y, Grid.tile_to_world(Vector2i(0, 18)).y - Grid.TILE_SIZE * 0.5):
			terrace_row = row
	ok(terrace_row != null and sprite.position.y < terrace_row.position.y, "behind the terrace, he sorts under it")
	cyrus.position = Vector2i(15, 18)
	sprite.position = combat.sprite_point(cyrus)
	combat.controller.refresh_occupancy()
	ok(cyrus.get("up", false) and sprite.ground_lift == Depth.RAISED_LIFT, "up on it, he is drawn as much higher as it is lifted", "%s" % [sprite.ground_lift])
	ok(terrace_row != null and sprite.position.y > terrace_row.position.y, "and sorts over it")
	var drawn: Node2D = sprite._drawn()
	ok(drawn != null and is_equal_approx(drawn.position.y, -Depth.RAISED_LIFT / sprite.scale.y), "only the drawing moves: the node stays on its tile", "%s" % [drawn.position])
	ok(sprite.position == combat.sprite_point(cyrus), "which the rules read")
	cyrus.position = Vector2i(15, 20)
	sprite.position = combat.sprite_point(cyrus)
	combat.controller.refresh_occupancy()
	ok(not cyrus.get("up", false) and sprite.ground_lift == 0.0 and drawn.position.y == 0.0, "down again, he is drawn where he stands")
	# A hop carries the drawing from the one height to the other.
	sprite.hop(CombatantSprite.Hop.UP, 0.15, Depth.RAISED_LIFT)
	await wait(0.05)
	var midway: float = drawn.position.y
	await wait(0.3)
	ok(sprite.ground_lift == Depth.RAISED_LIFT and is_equal_approx(drawn.position.y, -Depth.RAISED_LIFT / sprite.scale.y), "a hop up leaves the drawing up there",
		"midway %.1f, landed %.1f" % [midway, drawn.position.y])
	sprite.hop(CombatantSprite.Hop.DOWN, 0.15, 0.0)
	await wait(0.4)
	ok(sprite.ground_lift == 0.0 and is_equal_approx(drawn.position.y, 0.0), "and a hop down brings it down")
	# Somebody bigger than a tile with raised ground among their feet: they sort from their top-left tile, so it would be drawn
	# over their legs.
	ok(sprite.z_index == 1, "a figure in a fight is drawn at the layer's own height")
	sprite.scale = Vector2(3.0, 3.0)
	sprite.position = Grid.tile_to_world(Vector2i(14, 16))
	await settle(2)
	ok(sprite.z_index == 2, "somebody three tiles by three with the terrace among their feet is drawn over it", "%s" % [sprite.z_index])
	sprite.position = Grid.tile_to_world(Vector2i(14, 21))
	await settle(2)
	ok(sprite.z_index == 1, "and as they were once they have stepped off it", "%s" % [sprite.z_index])
	sprite.scale = Vector2.ONE
	sprite.position = combat.sprite_point(cyrus)
	await settle(2)
	LightView.plays_headless = false
	await end_fight()
	log_line("")


## The sappers' fight from SEED, the party passing every turn, for `rounds` of the party's turns: its state after each.
func play(rounds: int) -> Array:
	var source: EncounterDefinition = load(SAPPERS)
	var encounter := EncounterDefinition.new()
	encounter.display_name = "Depth"
	encounter.terrain_scene = source.terrain_scene
	var spawns: Array[SpawnDefinition] = []
	var used := []
	for wanted in [["enfina", 0], ["cyrus", 0], ["barbarian", 1], ["ranger", 1]]:
		for spawn in source.spawns:
			if spawn.combatant_key == wanted[0] and spawn.side == wanted[1] and not used.has(spawn):
				used.append(spawn)
				spawns.append(spawn.duplicate())
				break
	encounter.spawns = spawns
	encounter.set_meta("seed", SEED)
	var combat := await start_fight(encounter)
	combat.finish_deployment()
	var states := []
	var turns := 0
	while not combat.combat_over and turns < rounds:
		while not combat.combat_over and not (combat.controller.player_turn and combat.plays_for_party(combat.get_current_combatant())):
			await get_tree().process_frame
		if combat.combat_over:
			break
		states.append(combat.fight_state())
		await combat.advance_turn()
		turns += 1
	states.append("view" if combat.depth_view != null else "no view")
	await end_fight()
	return states


func only_a_look():
	log_line("======== only a look: the same fight with it and without ========")
	GameSettings._enemy_speed = 2
	var without: Array = await play(8)
	LightView.plays_headless = true
	var with: Array = await play(8)
	LightView.plays_headless = false
	ok(without.back() == "no view" and with.back() == "view", "one fight played headless with nothing drawn, and once with the depth made")
	var same := without.size() == with.size() and without.size() > 4
	var parted := -1
	for i in mini(without.size(), with.size()) - 1:
		if without[i] != with[i]:
			same = false
			parted = i if parted < 0 else parted
	ok(same, "from one seed, the fight is the same after every one of the party's turns", "%d turns, parted at %d" % [without.size() - 1, parted])
	log_line("")
