extends "res://StealthHarness.gd"
## Whether a tree in parts looks as it did when it was drawn again every frame: its crown moved by its canvas and its trunk bent by its
## shader, beside the same tree drawn by the code that bends it point by point (what its reflection in water is drawn by). A probe, and
## it needs a window: MOT_TEST_WINDOW=yes tests/run.sh treesame

const BIG := Vector2i(1500, 1500)


class Drawn:
	extends Node2D
	var piece: DepthPiece = null
	func _draw():
		piece._paint(self)


func suite() -> String:
	return "treesame"


func time_limit() -> float:
	return 280.0


func run_sections():
	if get_tree().current_scene != null:
		get_tree().current_scene.queue_free()
	for leftover in get_tree().root.get_children():
		if leftover is GameScene:
			leftover.queue_free()
	await settle(4)
	if DisplayServer.get_name() == "headless":
		ok(false, "it needs a window: MOT_TEST_WINDOW=yes tests/run.sh treesame")
		return
	var painted := {"tree_size": 1.0, "art": art()}
	for how in [{"tree_size": 1.0}, {"tree_size": 1.7}, painted, {"tree_size": 0.8, "art": art(), "flip": true},
			{"tree_size": 1.0, "picture": pattern(Vector2i(500, 400))}]:
		for bent in [[Vector2.ZERO, Vector2.ZERO, 0.0], [Vector2(90.0, -40.0), Vector2(20.0, 4.0), 0.07], [Vector2(-160.0, 60.0), Vector2(-28.0, 9.0), -0.13]]:
			await compared(how, bent)


func compared(how: Dictionary, bent: Array):
	var pictures := []
	var piece := DepthPiece.new()
	piece.kind = DepthPiece.Kind.TREE
	piece.size_tiles = Vector2i(3, 3)
	piece.height = 420.0
	piece.tree_size = how.tree_size
	piece.tree_art = how.get("art")
	piece.picture = how.get("picture")
	piece.flip = how.get("flip", false)
	var first := a_stage()
	first.add_child(piece)
	piece.position = Vector2(BIG) * Vector2(0.5, 0.75)
	await settle(3)
	piece.set_process(false)
	var second := a_stage()
	var drawn := Drawn.new()
	drawn.piece = piece
	drawn.position = piece.position
	var plain := ShaderMaterial.new()
	plain.shader = piece._material.shader
	drawn.material = plain
	drawn.texture_filter = piece._canvas.texture_filter
	second.add_child(drawn)
	piece._offset = bent[0]
	piece._sway = bent[1]
	piece._sway_turn = bent[2]
	piece._move_the_tree()
	piece._canvas.modulate = Color.WHITE
	for part in [piece.trunk_part(), piece.roots_part()]:
		part.modulate = Color.WHITE
		part.z_as_relative = false
		part.visible = true
	piece.z_index = 10
	piece.trunk_part().z_index = 5
	piece.roots_part().z_index = 1
	if piece._shade != null:
		piece._shade.visible = false
	drawn.queue_redraw()
	for view in [first, second]:
		view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	await settle(4)
	await RenderingServer.frame_post_draw
	for view in [first, second]:
		pictures.append(view.get_texture().get_image())
	var differs := 0
	var most := 0.0
	var shown := 0
	var same: bool = pictures[0].get_data() == pictures[1].get_data()
	for y in range(0, BIG.y, 12 if same else 3):
		for x in range(0, BIG.x, 12 if same else 3):
			var one: Color = pictures[0].get_pixel(x, y)
			var other: Color = pictures[1].get_pixel(x, y)
			shown += int(other.a > 0.5)
			var by := maxf(maxf(absf(one.r - other.r), absf(one.g - other.g)), maxf(absf(one.b - other.b), absf(one.a - other.a)))
			most = maxf(most, by)
			differs += int(by > 0.03)
	var said := "%s, leaning %s, swaying %s, turned %s" % [", ".join(how.keys().map(func(key): return "%s %s" % [key, how[key] if how[key] is float or how[key] is bool else "yes"])), bent[0], bent[1], bent[2]]
	ok(shown > 1000 and differs < shown * 0.002, "the same: " + said, "%d of %d points differ, the most by %.2f%s" % [differs, shown, most, ", every byte the same" if same else ""])
	if differs >= shown * 0.002:
		pictures[0].save_png("%s/tree_new.png" % OS.get_environment("MOT_TEST_LOG_DIR"))
		pictures[1].save_png("%s/tree_old.png" % OS.get_environment("MOT_TEST_LOG_DIR"))
	first.queue_free()
	second.queue_free()
	await settle(2)


func a_stage() -> SubViewport:
	var view := SubViewport.new()
	view.size = BIG
	view.transparent_bg = true
	view.world_2d = World2D.new()
	view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	get_tree().root.add_child(view)
	return view


var _art: Resource = null


func art() -> Resource:
	if _art == null:
		_art = load("res://exploration/TreeArt.gd").new()
		_art.canopy = pattern(Vector2i(700, 520))
		_art.canopy_attach = Vector2(300.0, 400.0)
		_art.trunk = pattern(Vector2i(160, 760))
		_art.trunk_foot = Vector2(80.0, 740.0)
		_art.trunk_top = Vector2(110.0, 90.0)
		_art.roots = pattern(Vector2i(320, 120))
		_art.roots_foot = Vector2(140.0, 50.0)
	return _art


## Squares and slopes of colour, so that whatever is out of its place shows.
func pattern(size: Vector2i) -> Texture2D:
	var image := Image.create(size.x, size.y, false, Image.FORMAT_RGBA8)
	for y in size.y:
		for x in size.x:
			var square := ((x / 40) + (y / 40)) % 2 == 0
			image.set_pixel(x, y, Color(float(x) / size.x, float(y) / size.y, 0.8 if square else 0.2, 1.0))
	image.generate_mipmaps()
	return ImageTexture.create_from_image(image)
