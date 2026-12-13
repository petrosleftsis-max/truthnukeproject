extends Node
class_name MapScreen
## The map you can open (the proposals of 2026-11-19, "A map you can open"; the designer: "Do all"). N opens it, or a pad's View
## among the menus (Pad's ring, after the Journal and the rest). Drawn from the map's own tiles - walls, raised ground, water, doors -
## and only where the party has been (MapMemory); the rest lies under the night. The party, the rest spots, a stealth map's goal and
## the pins are marked, and a place's name fades with Lethe (MapLabel). A click puts a pin down, or takes one up; the newest is what
## the arrow at the screen's edge and the path on the ground lead to (MapMemory.way; WayArrow, WayPath), and the path is drawn here
## too. Over the map stand the choices: how much of the quest followed it shows, and which of those two are on. Holds the game while
## open, as the Journal does. PROPOSAL.

const LAYER := 38
## The map's own colours on the night: what is seen of the floor, raised ground, walls, water and doors.
const FLOOR := Color("8fa7d9")
const RAISED := Color("b7c8ee")
const WALL := Color("1b2a5c")
const WATER := Color("3c7fd1")
const DOOR := Color("e6c36a")
const PIN := Color("e8565a")
const REST := Color("7fe0a2")
const GOAL := Color("ffd84a")
## The quest followed: its neighbourhood, or its spot.
const QUEST := Color("c9a2ff")
const GuideChoice := preload("res://ui/guide_choice.gd")

var memory: MapMemory = null
var _layer: CanvasLayer = null
var _drawing: _Drawing = null
var _secrets: Label = null
var _quest_line: Label = null
var _quest_choice: Control = null


func _ready():
	process_mode = Node.PROCESS_MODE_ALWAYS
	# One of the menus a pad's View goes round (Pad).
	add_to_group(&"pad_menu")


func is_open() -> bool:
	return _layer != null


func open(from_diary := false):
	if is_open() or (not from_diary and not _may_open()):
		return
	MenuPause.hold(self)
	_build()
	if from_diary:
		_layer.layer = 90
	MapFeel.sound(&"mark_seen", -10.0)


func close():
	if _layer == null:
		return
	_layer.queue_free()
	_layer = null
	_drawing = null
	MenuPause.release(self)


func _may_open() -> bool:
	if memory == null or memory.scene == null:
		return false
	if memory.scene.get("_blocking_interaction"):
		return false
	return not MenuPause.holders().any(func(holder): return holder != self)


func _input(event: InputEvent):
	if not is_open():
		return
	if event.is_action_pressed(&"ui_cancel") or event.is_action_pressed(&"map") \
			or (event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_RIGHT):
		get_viewport().set_input_as_handled()
		close()


func _unhandled_input(event: InputEvent):
	if is_open() or not event.is_action_pressed(&"map"):
		return
	get_viewport().set_input_as_handled()
	open()


## --- For a pad's View (see Pad) ---


func pad_menu_order() -> int:
	return 4


func pad_menu_available() -> bool:
	return _may_open()


func pad_menu_is_open() -> bool:
	return is_open()


func pad_menu_open():
	open()


func pad_menu_close():
	close()


## --- Building it ---


func _build():
	_layer = CanvasLayer.new()
	_layer.name = "MapScreen"
	if memory.path != null and not memory.path.found.is_connected(_draw_again):
		memory.path.found.connect(_draw_again)
	_layer.layer = LAYER
	add_child(_layer)
	var dim := ColorRect.new()
	dim.color = Color(0.0, 0.0, 0.0, 0.55)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	_layer.add_child(dim)
	var panel := PanelContainer.new()
	# The look before T, SkyLook (the designer, 2026-11-21): a dark slate panel with a quiet edge, as the journal's.
	var box := StyleBoxFlat.new()
	box.bg_color = Color("19212c")
	box.border_color = Color("2b3947")
	box.set_border_width_all(2)
	box.set_corner_radius_all(8)
	box.content_margin_left = 18
	box.content_margin_right = 18
	box.content_margin_top = 14
	box.content_margin_bottom = 14
	panel.add_theme_stylebox_override("panel", box)
	panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	panel.offset_left = 60
	panel.offset_right = -60
	panel.offset_top = 40
	panel.offset_bottom = -40
	_layer.add_child(panel)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 8)
	panel.add_child(column)
	var top := HBoxContainer.new()
	column.add_child(top)
	var title := Label.new()
	title.text = memory.place_name()
	title.theme_type_variation = GameFonts.HEADER
	title.add_theme_font_size_override("font_size", 26)
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(title)
	_secrets = Label.new()
	top.add_child(_secrets)
	# The quest followed, and how much of it the map shows.
	var quest_row := HBoxContainer.new()
	quest_row.add_theme_constant_override("separation", 16)
	column.add_child(quest_row)
	_quest_line = Label.new()
	_quest_line.name = "QuestLine"
	_quest_line.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_quest_line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_quest_line.add_theme_color_override("font_color", QUEST)
	quest_row.add_child(_quest_line)
	var choices := VBoxContainer.new()
	choices.add_theme_constant_override("separation", 4)
	quest_row.add_child(choices)
	for which in [GuideChoice.What.QUESTS, GuideChoice.What.WAY]:
		var choice := GuideChoice.new(which)
		choice.alignment = BoxContainer.ALIGNMENT_END
		choice.chosen.connect(_refresh)
		choices.add_child(choice)
		if which == GuideChoice.What.QUESTS:
			_quest_choice = choice
	var resume := Button.new()
	resume.text = "Follow quest again"
	resume.tooltip_text = "Remove route pins and return to quest guidance"
	resume.pressed.connect(func():
		memory.pins().clear()
		memory.scout_marks.clear()
		memory.forget_the_way()
		_refresh())
	choices.add_child(resume)
	_resume = resume
	_drawing = _Drawing.new()
	_drawing.screen = self
	_drawing.clip_contents = true
	_drawing.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_drawing.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_drawing.mouse_filter = Control.MOUSE_FILTER_STOP
	column.add_child(_drawing)
	var hint := Label.new()
	hint.text = "Click to put a pin down, again to take it up    %s or %s to close" % [Pad.key(&"map"), Pad.key(&"ui_cancel")]
	hint.add_theme_font_size_override("font_size", 14)
	column.add_child(hint)
	_refresh()


var _resume: Button


func _refresh():
	if _resume != null:
		_resume.visible = not memory.pins().is_empty() and Campaign.quests.followed() != ""
	if _secrets != null:
		var all := memory.secrets()
		_secrets.text = "Secrets found: %d of %d    Seen: %d%%" % [memory.secrets_found(), all.size(), roundi(memory.share_seen() * 100.0)] \
				if not all.is_empty() else "Seen: %d%%" % roundi(memory.share_seen() * 100.0)
	if _quest_line != null:
		_quest_line.text = quest_line()
		if not memory.pins().is_empty():
			_quest_line.text = "Route · " + str(memory.scout_marks.get(memory.pins()[-1], "Latest pin")) + "     " + _quest_line.text
		elif _quest_line.text != "":
			_quest_line.text += "    · Following"
		_quest_choice.visible = Campaign.quests.followed() != ""
	if memory.path != null:
		memory.path.think_again()
	if _drawing != null:
		_drawing.queue_redraw()


func _draw_again():
	if _drawing != null:
		_drawing.queue_redraw()


## What the line over the map says of the quest followed: its name, and where it leads when that is another map.
func quest_line() -> String:
	var key := Campaign.quests.followed()
	if key == "":
		return ""
	var said := QuestBook.quest(key).shown_title(key)
	if memory.quest_marks().is_empty():
		var places := memory.quest_elsewhere().map(func(other): return other.place)
		if not places.is_empty():
			said += "    Elsewhere: %s" % ", ".join(PackedStringArray(places))
	return said


## A click on the map: a pin down or up at that tile.
func pin_at(tile: Vector2i):
	memory.toggle_pin(tile)
	MapFeel.sound(&"secret_found", -14.0, 1.6)
	_refresh()


## The map, drawn: each tile seen a small square in its kind's colour, and the marks over it.
class _Drawing extends Control:
	var screen: MapScreen = null
	var _kinds := {}

	## Where a tile is drawn and how big: the map fitted into this control, centred.
	func _fit() -> Dictionary:
		var mine := screen.memory.record()
		var size_tiles: Vector2i = mine.size
		var cell := minf(size.x / maxf(size_tiles.x, 1.0), size.y / maxf(size_tiles.y, 1.0))
		var corner := (size - Vector2(size_tiles) * cell) * 0.5
		return {"origin": mine.origin, "cell": cell, "corner": corner}

	func tile_at(point: Vector2) -> Vector2i:
		var fit := _fit()
		var at: Vector2 = (point - fit.corner) / fit.cell
		return Vector2i(floori(at.x), floori(at.y)) + fit.origin

	func point_of(tile: Vector2i) -> Vector2:
		var fit := _fit()
		return fit.corner + (Vector2(tile - fit.origin) + Vector2(0.5, 0.5)) * fit.cell

	func _gui_input(event: InputEvent):
		if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
			accept_event()
			screen.pin_at(tile_at(event.position))

	func _kind_of(tile: Vector2i) -> int:
		if _kinds.has(tile):
			return _kinds[tile]
		var scene: Node = screen.memory.scene
		var kind := 0
		var tile_map: TileMap = scene.get("_tile_map")
		var data: TileData = tile_map.get_cell_tile_data(0, tile) if tile_map != null else null
		var lift = data.get_custom_data("Lift") if data != null else 0
		if data == null:
			kind = 2
		elif lift is float and lift < 0.0 or lift is int and lift < 0:
			kind = 3
		elif scene.get("_blocking").has(tile):
			kind = 1 if scene.has_method("climbable") and scene.climbable(tile) else 2
		_kinds[tile] = kind
		return kind

	func _draw():
		var memory := screen.memory
		var scene: Node = memory.scene
		var tile_map: TileMap = scene.get("_tile_map")
		if tile_map == null:
			return
		var fit := _fit()
		var cell: float = fit.cell
		for tile in tile_map.get_used_cells(0):
			if not memory.has_seen(tile):
				continue
			var colour: Color = [MapScreen.FLOOR, MapScreen.RAISED, MapScreen.WALL, MapScreen.WATER][_kind_of(tile)]
			draw_rect(Rect2(point_of(tile) - Vector2.ONE * cell * 0.5, Vector2.ONE * cell), colour)
		var map: Node = scene.get_node_or_null("Map")
		if map != null:
			for door in map.find_children("*", "StealthDoor", true, false):
				var at := tile_map.local_to_map(tile_map.to_local(door.global_position))
				if memory.has_seen(at):
					draw_rect(Rect2(point_of(at) - Vector2.ONE * cell * 0.4, Vector2.ONE * cell * 0.8), MapScreen.DOOR)
			for spot in map.find_children("*", "RestSpot", true, false):
				var at := tile_map.local_to_map(tile_map.to_local(spot.global_position))
				if memory.has_seen(at):
					draw_circle(point_of(at), maxf(cell * 0.7, 5.0), MapScreen.REST)
			for label in map.find_children("*", "MapLabel", true, false):
				var at := tile_map.local_to_map(tile_map.to_local(label.global_position))
				if memory.has_seen(at) and label.has_method("shown_share"):
					var share: float = label.shown_share()
					if share > 0.02:
						var font := get_theme_default_font()
						draw_string_outline(font, point_of(at), label.text, HORIZONTAL_ALIGNMENT_CENTER, -1, 15, 4, Color(0, 0, 0, share))
						draw_string(font, point_of(at), label.text, HORIZONTAL_ALIGNMENT_CENTER, -1, 15, Color(1, 1, 1, share))
		_draw_the_quest(memory, cell)
		_draw_the_path(memory, cell)
		var goal := memory.goal_point()
		if goal.is_finite() and memory.pins().is_empty():
			var at := tile_map.local_to_map(tile_map.to_local(goal))
			_star(point_of(at), maxf(cell * 1.2, 8.0), MapScreen.GOAL)
		for pin in memory.pins():
			var at: Vector2 = point_of(pin)
			if memory.scout_marks.has(pin):
				draw_string(get_theme_default_font(), at + Vector2(8, 0), memory.scout_marks[pin], HORIZONTAL_ALIGNMENT_LEFT, -1, 15, MapScreen.PIN)
			var r := maxf(cell * 0.9, 7.0)
			draw_colored_polygon(PackedVector2Array([at, at + Vector2(-r * 0.6, -r * 1.6), at + Vector2(r * 0.6, -r * 1.6)]), MapScreen.PIN)
			draw_circle(at + Vector2(0, -r * 1.6), r * 0.6, MapScreen.PIN)
		if memory.scene is ExplorationScene:
			for key in memory.scene.staying:
				var spot := point_of(memory.scene._tile_of(memory.scene.staying[key]))
				draw_arc(spot, 6, 0, TAU, 18, MapScreen.PIN, 2)
				draw_string(get_theme_default_font(), spot + Vector2(8, -4), Campaign.display_name_of(key), HORIZONTAL_ALIGNMENT_LEFT, -1, 15, MapScreen.PIN)
		# The party: a bright arrowhead, the way the leader faces.
		var leader := point_of(memory.leader_tile())
		var r := maxf(cell * 1.1, 8.0)
		draw_circle(leader, r * 0.9, Color(0, 0, 0, 0.5))
		draw_circle(leader, r * 0.6, Color.WHITE)

	## The quest followed: the ground about what it has to do, or a star on the spot; and a ring on the door that leads to it.
	func _draw_the_quest(memory: MapMemory, cell: float):
		var font := get_theme_default_font()
		for mark in memory.quest_marks():
			var at := point_of(mark.tile)
			if GameSettings.quest_marks() == GameSettings.QuestMarks.SPOT:
				_star(at, maxf(cell * 1.2, 9.0), MapScreen.QUEST)
			else:
				var ground := MapMemory.neighbourhood(mark)
				var reach: float = ground.reach * cell
				at = point_of(Vector2i.ZERO) + (ground.at - Vector2(0.5, 0.5)) * cell
				draw_circle(at, reach, Color(MapScreen.QUEST, 0.22))
				draw_arc(at, reach, 0.0, TAU, 64, Color(MapScreen.QUEST, 0.6), 1.5, true)
		for other in memory.quest_elsewhere():
			if other.has("door") and memory.has_seen(other.door):
				var at := point_of(other.door)
				draw_arc(at, maxf(cell * 1.1, 8.0), 0.0, TAU, 32, MapScreen.QUEST, 2.5, true)
				draw_string_outline(font, at + Vector2(12, 5), other.place, HORIZONTAL_ALIGNMENT_LEFT, -1, 15, 4, Color(0, 0, 0))
				draw_string(font, at + Vector2(12, 5), other.place, HORIZONTAL_ALIGNMENT_LEFT, -1, 15, MapScreen.QUEST)

	## The path on the ground, as a line of dots (WayPath), while it is on.
	func _draw_the_path(memory: MapMemory, cell: float):
		if memory.path == null or not GameSettings.way_path():
			return
		var colour: Color = WayArrow.COLOURS.get(memory.path.kind, MapScreen.PIN)
		for tile in memory.path.route:
			draw_circle(point_of(tile), maxf(cell * 0.16, 2.0) + 1.0, Color(0, 0, 0, 0.5))
			draw_circle(point_of(tile), maxf(cell * 0.16, 2.0), colour)

	func _star(at: Vector2, r: float, colour: Color):
		var points := PackedVector2Array()
		for i in 10:
			var angle := -PI / 2.0 + i * PI / 5.0
			points.append(at + Vector2(cos(angle), sin(angle)) * (r if i % 2 == 0 else r * 0.45))
		draw_colored_polygon(points, colour)
