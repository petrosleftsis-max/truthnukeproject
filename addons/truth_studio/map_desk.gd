@tool
extends RefCounted
## PROPOSAL editor-only controls, colours, scales and preview sampling.
const Atlas = preload("atlas.gd")
var atlas = Atlas.new()
var host
var panel := VBoxContainer.new()
var status: Label
var layer: OptionButton
var view: OptionButton
var tool: OptionButton
var route_mode: OptionButton
var seed_box: SpinBox
var density: SpinBox
var clock: SpinBox
var selected_guard: Guard
var layers := []
var model
var samples := []
var origin
var clipboard := {}
var ghost: Texture2D
var ghost_size := Vector2.ZERO
var cursor := Vector2i.ZERO
var show_cursor := false
var playing := false
var timer := 0.0
var dirty := false
var solo := {}
var sample_source
var issues: OptionButton
var layers_row
var transform: OptionButton
var pick: LineEdit
var last_guard := {}
var detail: Label

func _init(plugin):
	host = plugin
	panel.name = "TruthMapDesk"
	var row = host.flow(panel)
	host.button(row,"Check map",refresh)
	view = host.options(row,["Artwork","Movement","Elevation","Cover","Vision","Patrol","Interactions","Environment","Lighting","Audio","Threat","Camera","Diagnostics"])
	view.item_selected.connect(func(_i): refresh())
	tool = host.options(row,["Select","Measure","Sample","Line","Rectangle","Scatter","Copy region","Paste","Place scene","Place guard","Patrol point","Spawn","Play here","Listen","Terrain path","Move region","Cut cells"])
	tool.item_selected.connect(reset_stroke)
	route_mode = host.options(row,["Ordinary","Avoid sight","Climber"])
	issues = host.options(row,["Checks"])
	issues.fit_to_longest_item = false
	issues.custom_minimum_size.x = 130
	issues.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	issues.item_selected.connect(focus_issue)
	host.button(row,"Library",func(): EditorInterface.set_main_screen_editor("Truth Studio"))
	host.button(row,"Palette",palette)
	layers_row = host.flow(panel)
	layer = host.options(layers_row,["Layers"])
	layer.item_selected.connect(func(_i):
		tool.select(0)
		reset_stroke()
		host.say("Active layer · " + layer.text + " · choose a tool"))
	layer.fit_to_longest_item = false
	layer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	layer.custom_minimum_size.x = 130
	host.button(layers_row,"Select node",select_layer)
	host.button(layers_row,"Eye",func(): layer_action("visible"))
	host.button(layers_row,"Lock",func(): layer_action("lock"))
	host.button(layers_row,"Solo",func(): layer_action("solo"))
	host.button(layers_row,"Restore",restore)
	host.label(layers_row,"Seed")
	seed_box = host.number(layers_row,0,999999,1)
	host.label(layers_row,"%")
	density = host.number(layers_row,0,100,35)
	transform = host.options(layers_row,["Original","Mirror X","Mirror Y","Rotate 90"])
	host.button(layers_row,"Clear samples",func(): samples.clear(); host.say("Samples cleared"))
	var bar = host.flow(panel)
	pick = host.input(bar,"Guard or spawn key, or res://assembly.tscn","ranger")
	pick.custom_minimum_size.x = 170*EditorInterface.get_editor_scale()
	host.button(bar,"Use library selection",use_selection)
	host.button(bar,"Save assembly",assembly)
	host.button(bar,"Bind selected guard",bind_guard)
	host.button(bar,"Play / pause",func(): playing = not playing;view.select(5))
	clock = host.number(bar,0,3600,0,0.25)
	clock.value_changed.connect(func(t):
		if active():
			atlas.project(t)
			host.update_overlays())
	host.button(bar,"+1s",func(): clock.value += 1)
	host.button(bar,"Reset",func(): playing = false;clock.value = 0)
	detail = host.label(panel,"Select a tool to use left click · Esc returns to Select · Patrol time is illustrative.")
	status = host.label(panel,"Open a terrain or exploration scene and press Check map.")
	status.clip_text = true
	detail.clip_text = true
	panel.visibility_changed.connect(func():
		if not panel.is_visible_in_tree():
			host.player.stop()
			playing = false
			tool.select(0)
			reset_stroke()
			restore()
		host.update_overlays())

func active() -> bool:
	return panel.is_visible_in_tree() and is_instance_valid(atlas.grid) and atlas.root == EditorInterface.get_edited_scene_root() and atlas.sight != null

func refresh():
	restore()
	var root := EditorInterface.get_edited_scene_root()
	var previous = chosen()
	var old = atlas.grid
	atlas = Atlas.new()
	layers.clear()
	layer.clear()
	issues.clear()
	issues.add_item("Checks")
	if not root:
		host.say("Open a 2D map first.")
		return
	var grid: TileMap = root as TileMap
	if root.get_node_or_null("TileMap") is TileMap:
		grid = root.get_node("TileMap")
	elif not grid:
		# Match ExplorationScene's wrapper lookup before considering preview layers.
		for child in root.get_children():
			if child.get_node_or_null("TileMap") is TileMap:
				grid = child.get_node("TileMap")
				break
	for n in root.find_children("*","Node2D",true,false):
		if n is TileMap and not grid:
			grid = n
		if n is TileMap or n is GroundOverlay or n is Guard or n is Interactable or n is DepthPiece or n is TerraceEdge or n.get_parent() == root:
			var role := "Ground · " if n == grid else ("Decoration · " if n is GroundOverlay else ("Other grid · " if n is TileMap else ""))
			layer.add_item(role + str(root.get_path_to(n)))
			layers.append(n)
	if not grid:
		host.say("No gameplay TileMap here.")
		return
	if grid == root:
		layer.add_item(str(root.name))
		layers.append(root)
	if not is_instance_valid(old) or old != grid:
		tool.select(0)
		samples.clear()
		origin = null
		clipboard.clear()
	atlas.build(root,grid)
	if atlas.sight:
		atlas.project(clock.value)
	if is_instance_valid(previous) and previous in layers and is_instance_valid(old) and old == grid:
		layer.select(layers.find(previous))
	else:
		layer.select(layers.find(grid))
		tool.select(0)
	reset_stroke()
	for issue in atlas.issues:
		issues.add_item(str(issue[0]) + " " + issue[1])
	issues.set_item_text(0,"%d checks" % atlas.issues.size())
	host.say("%s   ·   %d guards   ·   %d interactables   ·   %d lights   ·   %d sounds" % [atlas.report,atlas.guards.size(),atlas.objects.size(),atlas.lamps.size(),atlas.audio.size()])
	if view.text == "Threat":
		threat()
	host.update_overlays()

func threat():
	var actors: Dictionary = DataFolder.combatants()
	var skills: Dictionary = DataFolder.read(DataFolder.SKILLS,SkillDefinition)
	var counts := {}
	for n in atlas.root.find_children("*","Node2D",true,false):
		if not (n is SpawnMarker and n.side == 1 or n is Guard):
			continue
		var actor = actors.get(n.combatant_key)
		if not actor:
			continue
		var start: Vector2i = atlas.at(n)
		var union := {}
		for key in actor.skills + actor.secondary_skills:
			var skill = skills.get(key)
			if not skill or skill.required_level > n.level or actor.skill_levels.get(key,1) > n.level:
				continue
			for p in Combat.get_diamond_tiles(start,skill.max_range):
				var gap: int = absi(p.x-start.x)+absi(p.y-start.y)
				if gap >= skill.min_range and (not skill.respects_blocking or atlas.sight.terrain_clear(start,p)):
					union[p] = true
		for p in union:
			counts[p] = counts.get(p,0)+1
	atlas.reach = counts
	host.say("Starting skill envelopes · includes support skills. Run Playtest for actual combat threat.")

func bind_guard():
	for n in EditorInterface.get_selection().get_selected_nodes():
		if n is Guard:
			selected_guard = n
			host.say("Patrol point will append to " + str(n.name))
			return
	host.say("Select a Guard in the scene tree first.")

func use_selection():
	var path: String = host.selected
	if path.ends_with(".tscn"):
		pick.text = path
	elif path.ends_with(".tres") and host.catalog.files.get(path) in ["characters","enemies","objects"]:
		pick.text = path.get_file().get_basename()
		var actor = load(path)
		ghost = actor.first_frame() if actor.sprite_frames else actor.icon
		if ghost:
			ghost_size = ghost.get_size()*Sizes.draw_scale(actor.size,actor.gigantic_span)
			if actor.figure_canvas and actor.figure_canvas.world_size != Vector2.ZERO:
				ghost_size = actor.figure_canvas.dimensions(ghost.get_size())
	else:
		host.say("Choose a creature or a scene in Truth Studio.")

func focus_issue(i):
	if i and active():
		cursor = atlas.issues[i-1][0]
		show_cursor = true
		host.say(issues.text)
		host.update_overlays()

func chosen():
	if layer.selected >= 0 and layer.selected < layers.size() and is_instance_valid(layers[layer.selected]):
		return layers[layer.selected]
	return null

func select_layer():
	var n = chosen()
	if n:
		EditorInterface.get_selection().clear()
		EditorInterface.get_selection().add_node(n)

func editable(n) -> bool:
	if not active() or not is_instance_valid(n) or not atlas.root.is_ancestor_of(n) and atlas.root != n:
		return false
	host.catalog.read_preferences()
	var owner = n
	while owner:
		if host.catalog.locked(owner.scene_file_path) or owner.get_meta("_edit_lock_",false):
			host.say("Protected or locked · " + str(owner.name))
			return false
		owner = owner.get_parent()
	if n != atlas.root and n.owner != atlas.root:
		host.say("Open the source scene before editing inherited content.")
		return false
	return true

func layer_action(kind):
	var n = chosen()
	if not active() or not n or not (atlas.root == n or atlas.root.is_ancestor_of(n)):
		return
	if kind == "solo":
		restore()
		for other in layers:
			if is_instance_valid(other) and other != n and not other.is_ancestor_of(n) and not n.is_ancestor_of(other):
				solo[other] = other.visible
				RenderingServer.canvas_item_set_visible(other.get_canvas_item(),false)
		return
	restore()
	if kind == "visible":
		if editable(n):
			var undo = host.get_undo_redo()
			undo.create_action("Toggle map layer",UndoRedo.MERGE_DISABLE,atlas.root)
			undo.add_do_property(n,"visible",not n.visible)
			undo.add_undo_property(n,"visible",n.visible)
			undo.commit_action()
	elif kind == "lock":
		host.catalog.read_preferences()
		if host.catalog.locked(atlas.root.scene_file_path) or n.owner != atlas.root:
			return
		var undo = host.get_undo_redo()
		undo.create_action("Toggle editor lock",UndoRedo.MERGE_DISABLE,atlas.root)
		var locked: bool = n.has_meta("_edit_lock_")
		undo.add_do_method(n,"set_meta","_edit_lock_",null if locked else true)
		undo.add_undo_method(n,"set_meta","_edit_lock_",true if locked else null)
		undo.commit_action()

func restore():
	for n in solo:
		if is_instance_valid(n):
			RenderingServer.canvas_item_set_visible(n.get_canvas_item(),n.is_visible_in_tree())
	solo.clear()

func tick(delta):
	if not active():
		if not solo.is_empty():
			restore()
		return
	timer += delta
	if timer >= 0.25:
		if playing:
			clock.value += timer
		timer = 0
		for g in atlas.guards:
			if is_instance_valid(g):
				var key := str(g.global_position,g.facing_degrees,g.looks_around,g.asleep,g.patrol,g.kind,g.glance_every,g.walk_speed_tiles,g.pause_seconds,g.back_and_forth)
				if key != last_guard.get(g):
					last_guard[g] = key
					dirty = true
		if dirty:
			dirty = false
			atlas.build(atlas.root,atlas.grid)
			if atlas.sight:
				atlas.project(clock.value)
			host.update_overlays()

func draw(canvas: Control):
	if not active():
		return
	var map: TileMap = atlas.grid
	var t := map.get_viewport_transform()*map.global_transform
	var tile := Vector2(map.tile_set.tile_size)
	canvas.draw_set_transform_matrix(t)
	if map.has_meta("studio_bounds"):
		canvas.draw_rect(Rect2(Vector2.ZERO,Vector2(map.get_meta("studio_bounds"))*tile),Color.GOLD,false,5)
	if view.text != "Artwork":
		for p in atlas.tiles:
			var colour: Color = atlas.tint(p,view.text)
			if colour.a:
				canvas.draw_rect(Rect2(map.map_to_local(p)-tile/2,tile),colour)
			if view.text == "Threat" and atlas.reach.get(p,0)>1:
				canvas.draw_string(ThemeDB.fallback_font,map.map_to_local(p),str(atlas.reach[p]),0,-1,62)
		if view.text in ["Vision","Patrol"]:
			for g in atlas.poses:
				var pos: Array = atlas.poses[g]
				var here := map.map_to_local(pos[0])
				canvas.draw_circle(here,38,Color.GOLD)
				canvas.draw_line(here,here+pos[1]*160,Color.GOLD,12)
				if view.text == "Patrol":
					var previous
					for q in atlas.routes[g]:
						if previous != null:
							canvas.draw_line(previous,map.map_to_local(q),Color.GOLD,8)
						previous = map.map_to_local(q)
		if view.text == "Audio":
			for n in atlas.audio:
				if is_instance_valid(n):
					canvas.draw_arc(map.to_local(n.global_position),n.max_distance,0,TAU,64,Color.CYAN,5)
		if view.text == "Lighting":
			for n in atlas.lamps:
				if is_instance_valid(n) and n.texture:
					canvas.draw_circle(map.to_local(n.global_position),n.texture.get_width()*n.texture_scale*0.5,Color(1,0.85,0.4,0.2))
		if view.text == "Diagnostics":
			for issue in atlas.issues:
				canvas.draw_rect(Rect2(map.map_to_local(issue[0])-tile/2,tile),Color.TOMATO,false,10)
	for p in atlas.route:
		canvas.draw_circle(map.map_to_local(p),32,Color.GOLD)
	if show_cursor:
		var middle := map.map_to_local(cursor)
		canvas.draw_rect(Rect2(middle-tile/2,tile),Color.WHITE,false,7)
		if origin != null:
			var start := map.map_to_local(origin)
			canvas.draw_line(start,middle,Color.WHITE,5)
			canvas.draw_rect(Rect2(start.min(middle)-tile/2,(middle-start).abs()+tile),Color.WHITE,false,3)
		if ghost and tool.text in ["Place guard","Spawn","Measure"]:
			canvas.draw_texture_rect(ghost,Rect2(middle+Vector2(-ghost_size.x/2,tile.y/2-ghost_size.y),ghost_size),false,Color(1,1,1,0.72))
		if view.text == "Camera":
			var size := Vector2(ProjectSettings.get_setting("display/window/size/viewport_width"),ProjectSettings.get_setting("display/window/size/viewport_height"))
			canvas.draw_rect(Rect2(middle-size/2,size),Color.AQUA,false,6)
	canvas.draw_set_transform_matrix(Transform2D.IDENTITY)

func reset_stroke(_index := 0):
	origin = null
	show_cursor = false
	detail.text = "Select · native Godot controls" if tool.selected == 0 else "%s · %s · Left click · Esc returns to Select" % [tool.text,layer.text]
	host.update_overlays()

func capture(event) -> bool:
	if not active() or tool.selected == 0:
		return false
	if event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
		tool.select(0)
		reset_stroke()
		host.say("Studio tool cancelled")
		return true
	if not event is InputEventMouse:
		return false
	var vp := EditorInterface.get_editor_viewport_2d()
	var surface := vp.get_parent() as Control
	var hovered: Control = host.get_viewport().gui_get_hovered_control()
	if not surface or not surface.is_visible_in_tree() or not hovered or hovered.get_class() != "CanvasItemEditorViewport":
		return false
	var point: Vector2 = surface.get_global_transform_with_canvas().affine_inverse()*event.position
	if not Rect2(Vector2.ZERO,surface.size).has_point(point):
		return false
	var map: TileMap = atlas.grid
	cursor = map.local_to_map((map.get_viewport_transform()*map.global_transform).affine_inverse()*point)
	show_cursor = true
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_RIGHT:
			if event.pressed:
				reset_stroke()
				host.say("Stroke cancelled · Esc returns to Select")
			return true
		if event.button_index != MOUSE_BUTTON_LEFT:
			return false
		if event.pressed:
			apply(cursor)
		if tool.selected == 0:
			reset_stroke()
			return true
	var step_hint := "Left click" if origin == null else "From %s · click end or right click to cancel" % origin
	if origin != null and tool.text in ["Rectangle","Cut cells","Move region","Copy region","Scatter"]:
		var size: Vector2i = (cursor - origin).abs() + Vector2i.ONE
		step_hint = "%d × %d · %d cells in region · right click cancels" % [size.x,size.y,size.x*size.y]
	detail.text = "%s · %s · %s · %d samples · %s · Esc to select" % [tool.text,layer.text,cursor,samples.size(),step_hint]
	detail.tooltip_text = str(atlas.tiles.get(cursor,"Void"))
	host.update_overlays()
	return event is InputEventMouseButton or (event is InputEventMouseMotion and (event.button_mask & MOUSE_BUTTON_MASK_LEFT) != 0)

func apply(p: Vector2i):
	var map = chosen()
	var mode := tool.text
	if mode == "Play here":
		if not atlas.walkable(p):
			host.say("Choose a walkable tile.")
			return
		host.lab.here(atlas.root.scene_file_path,p)
		return
	if mode == "Listen":
		listen(p)
		return
	if mode in ["Place scene","Place guard","Patrol point","Spawn"]:
		place(p,mode)
		return
	if mode == "Measure":
		if origin == null:
			origin = p
			return
		host.say(atlas.measure(origin,p,route_mode.text))
		origin = null
		return
	if not is_instance_valid(map) or (map != atlas.grid and not (map is GroundOverlay and map.get_parent() == atlas.grid and map.transform == Transform2D.IDENTITY)):
		host.say("Choose Ground or an aligned decoration. Edit other grids in their source scene.")
		return
	if not map.tile_set:
		host.say("Assign a TileSet first.")
		return
	if mode not in ["Sample","Copy region"] and not can_paint(map):
		return
	if mode == "Sample":
		var value := Atlas.cell(map,p)
		if value[0] >= 0:
			if not is_instance_valid(sample_source) or sample_source != map.tile_set:
				samples.clear()
				sample_source = map.tile_set
			samples.append(value)
			host.say("Sample %d · %s · %s" % [samples.size(),value,layer.text])
		else:
			host.say("Empty cell · choose a painted tile or use Palette")
		return
	if mode == "Paste":
		if clipboard.is_empty() or clipboard.source_set != map.tile_set:
			host.say("Copy cells in the same TileSet first.")
			return
		var edits := {}
		if clipboard.get("move",false):
			if clipboard.source != map:
				host.say("Move within the same layer.")
				return
			for q in clipboard.cells:
				if Atlas.cell(map,clipboard.start+q) != clipboard.cells[q]:
					host.say("Source changed. Select the region again.")
					return
				edits[clipboard.start+q] = [-1,Vector2i(-1,-1),-1]
		for q in clipboard.cells:
			var offset: Vector2i = q
			var data: Array = clipboard.cells[q].duplicate()
			match transform.text:
				"Mirror X":
					offset.x = -offset.x
					data[2] ^= TileSetAtlasSource.TRANSFORM_FLIP_H
				"Mirror Y":
					offset.y = -offset.y
					data[2] ^= TileSetAtlasSource.TRANSFORM_FLIP_V
				"Rotate 90":
					offset = Vector2i(-q.y,q.x)
					var h: int = data[2] & TileSetAtlasSource.TRANSFORM_FLIP_H
					var v: int = data[2] & TileSetAtlasSource.TRANSFORM_FLIP_V
					data[2] = (data[2] & 4095) | ((v >> 1) ^ TileSetAtlasSource.TRANSFORM_FLIP_H) | (h << 1) | ((data[2] ^ TileSetAtlasSource.TRANSFORM_TRANSPOSE) & TileSetAtlasSource.TRANSFORM_TRANSPOSE)
			edits[p+offset] = data
		paint(map,edits)
		if clipboard.get("move",false):
			clipboard.clear()
			tool.select(0)
		return
	if origin == null:
		origin = p
		return
	var start: Vector2i = origin
	origin = null
	var lo := start.min(p)
	var hi := start.max(p)
	if (hi.x-lo.x+1)*(hi.y-lo.y+1) > 65536:
		host.say("Choose a smaller region.")
		return
	var cells := Atlas.line(start,p)
	if mode == "Terrain path":
		terrain_path(map,start,p)
		return
	if mode != "Line":
		cells.clear()
		for x in range(lo.x,hi.x+1):
			for y in range(lo.y,hi.y+1):
				cells.append(Vector2i(x,y))
	if mode in ["Copy region","Move region","Cut cells"]:
		clipboard = {"source_set":map.tile_set,"source":map,"start":lo,"cells":{},"move":mode=="Move region"}
		var erase := {}
		for q in cells:
			var data := Atlas.cell(map,q)
			if data[0] >= 0:
				clipboard.cells[q-lo] = data
				erase[q] = [-1,Vector2i(-1,-1),-1]
		if erase.is_empty():
			clipboard.clear()
			host.say("No occupied cells in this region")
			return
		if mode == "Cut cells":
			paint(map,erase)
		host.say("Selected %d occupied cells · Click to paste · layer only" % clipboard.cells.size())
		tool.select(7)
		return
	if mode == "Scatter" and not map is GroundOverlay:
		host.say("Scatter requires GroundOverlay.")
		return
	if not is_instance_valid(sample_source) or sample_source != map.tile_set or samples.is_empty():
		host.say("Use Sample on a painted cell first.")
		return
	paint(map,Atlas.brush(map,cells,samples,int(seed_box.value),int(density.value) if mode == "Scatter" else 100))

func can_paint(map) -> bool:
	if not editable(map):
		return false
	if atlas.root is EncounterEditor:
		host.say("Open the encounter terrain scene to paint.")
		return false
	if not map.is_visible_in_tree() or solo.has(map):
		host.say("Layer hidden · restore visibility before painting")
		return false
	return true

func paint(map,edits: Dictionary):
	if edits.is_empty():
		host.say("Empty stroke or incompatible gameplay samples.")
		return
	if not can_paint(map):
		return
	var undo = host.get_undo_redo()
	undo.create_action("Paint terrain selection",UndoRedo.MERGE_DISABLE,atlas.root)
	for p in edits:
		var old := Atlas.cell(map,p)
		var data: Array = edits[p]
		if map is TileMap:
			undo.add_do_method(map,"set_cell",0,p,data[0],data[1],data[2])
			undo.add_undo_method(map,"set_cell",0,p,old[0],old[1],old[2])
		else:
			undo.add_do_method(map,"set_cell",p,data[0],data[1],data[2])
			undo.add_undo_method(map,"set_cell",p,old[0],old[1],old[2])
	undo.commit_action()
	dirty = true
	host.say("%d cells · Ctrl+Z to undo" % edits.size())

func place(p: Vector2i,mode: String):
	var parent = atlas.root
	if not editable(parent):
		return
	var n
	var key := pick.text.strip_edges()
	if parent is EncounterEditor and mode != "Spawn":
		host.say("The encounter backdrop is read-only.")
		return
	if mode == "Place scene":
		if not key.begins_with("res://") or not key.ends_with(".tscn") or not ResourceLoader.exists(key) or key == parent.scene_file_path:
			host.say("Choose a different scene in the library.")
			return
		n = load(key).instantiate(PackedScene.GEN_EDIT_STATE_INSTANCE)
		if not n is Node2D:
			n.free()
			host.say("Choose a Node2D assembly.")
			return
	elif mode == "Patrol point":
		if not is_instance_valid(selected_guard) or not editable(selected_guard):
			host.say("Bind a guard first.")
			return
		n = Waypoint.new()
		var i := 1
		while atlas.points.has("patrol_%d" % i):
			i += 1
		n.point_name = "patrol_%d" % i
		n.name = n.point_name
	else:
		if not DataFolder.combatants().has(key):
			host.say("Unknown creature key.")
			return
		if mode == "Spawn":
			if not parent is EncounterEditor or not parent.encounter or host.catalog.locked(parent.encounter.resource_path):
				host.say("Open the encounter editor with an editable encounter.")
				return
			parent = parent.get_node("Spawns")
			n = SpawnMarker.new()
			n.side = 1
		else:
			n = Guard.new()
		n.combatant_key = key
		n.name = key.capitalize()
	n.position = parent.to_local(atlas.grid.to_global(atlas.grid.map_to_local(p)))
	var undo = host.get_undo_redo()
	undo.create_action(mode,UndoRedo.MERGE_DISABLE,atlas.root)
	undo.add_do_method(parent,"add_child",n,true)
	undo.add_do_method(n,"set_owner",atlas.root)
	undo.add_do_reference(n)
	undo.add_undo_method(parent,"remove_child",n)
	if mode == "Patrol point":
		var path: Array[String] = selected_guard.patrol.duplicate()
		path.append(n.point_name)
		undo.add_do_property(selected_guard,"patrol",path)
		undo.add_undo_property(selected_guard,"patrol",selected_guard.patrol.duplicate())
	undo.commit_action()
	refresh()

func listen(p):
	var best = null
	var weight := 0.0
	for n in atlas.audio:
		if is_instance_valid(n) and n.stream and n.max_distance > 0:
			var distance: float = atlas.grid.to_global(atlas.grid.map_to_local(p)).distance_to(n.global_position)
			var strength := db_to_linear(n.volume_db)*pow(maxf(0,1-distance/n.max_distance),n.attenuation)
			if strength > weight:
				weight = strength
				best = n
	host.player.stop()
	if best:
		host.player.stream = best.stream
		host.player.volume_db = linear_to_db(minf(weight,1.0))
		host.player.play()
	host.say("Loudest source · " + str(best.name) if best else "Outside all placed 2D sounds")

func smoke():
	var root = load("res://maps/terrain_template.tscn").instantiate()
	var probe = Atlas.new()
	var g := Guard.new()
	root.add_child(g)
	probe.build(root,root.get_node("TileMap"))
	print("STUDIO MAP ",probe.tiles.size())
	root.free()
	if ProjectSettings.get_setting("application/config/custom_user_dir_name","") != "Truth Studio sandbox":
		return
	EditorInterface.open_scene_from_path("res://maps/terrain_template.tscn")
	for frame in 45:
		await host.get_tree().process_frame
		var edited := EditorInterface.get_edited_scene_root()
		if edited and edited.scene_file_path == "res://maps/terrain_template.tscn":
			host.open_map()
			await host.get_tree().process_frame
			if active():
				break
	if active():
		var canvas := Control.new()
		panel.add_child(canvas)
		canvas.draw.connect(draw.bind(canvas))
		for i in view.item_count:
			view.select(i)
			canvas.queue_redraw()
			await host.get_tree().process_frame
		canvas.queue_free()
		# Only in the disposable editor project. Exercise native editor history
		# on an empty cell and undo the edit without saving the template.
		var sample: Vector2i = atlas.grid.get_used_cells(0).front()
		var spare: Vector2i = atlas.grid.get_used_rect().end + Vector2i.ONE
		var cell := Atlas.cell(atlas.grid,sample)
		paint(atlas.grid,{spare:cell})
		if Atlas.cell(atlas.grid,spare) == cell:
			var manager = host.get_undo_redo()
			var history = manager.get_history_undo_redo(manager.get_object_history_id(atlas.root))
			history.undo()
			if Atlas.cell(atlas.grid,spare)[0] < 0:
				print("STUDIO UNDO OK")
			else:
				push_error("STUDIO Undo failed")
		else:
			push_error("STUDIO brush failed")
		palette()
		print("STUDIO VIEWPORT ",atlas.tiles.size())
	else:
		push_error("STUDIO viewport did not bind · %s · panel visible %s · %s" % [EditorInterface.get_edited_scene_root(),panel.is_visible_in_tree(),status.text])

# Save only explicit selections. Cloning and packing happen off tree.
func assembly():
	var path := pick.text.strip_edges()
	var issue: String = host.catalog.safe_new(path)
	if issue != "" or not path.ends_with(".tscn"):
		host.say("Enter a new res://…tscn path in the placement field. " + issue)
		return
	var all := EditorInterface.get_selection().get_selected_nodes()
	var selection := all.filter(func(node): return not all.any(func(other): return other != node and other.is_ancestor_of(node)))
	if selection.is_empty() or not active():
		host.say("Select the props for one assembly.")
		return
	var group := Node2D.new()
	group.name = path.get_file().get_basename()
	var base: Vector2
	for source in selection:
		if not source is Node2D or source == atlas.root or source is TileMap or source is TileMapLayer or not atlas.root.is_ancestor_of(source):
			group.free()
			host.say("Choose props under the map root.")
			return
		if group.get_child_count() == 0:
			base = source.global_position
		var copy = source.duplicate(Node.DUPLICATE_SCRIPTS | Node.DUPLICATE_GROUPS | Node.DUPLICATE_SIGNALS | Node.DUPLICATE_USE_INSTANTIATION)
		group.add_child(copy,true)
		copy.global_transform = source.global_transform
		copy.position -= base
		own_copy(copy,group)
	var packed := PackedScene.new()
	var result := packed.pack(group)
	group.free()
	if result == OK:
		result = ResourceSaver.save(packed,path)
	host.workshop.finished(result,path)

func own_copy(node,group):
	node.owner = group
	if node.scene_file_path == "":
		for child in node.get_children():
			own_copy(child,group)

func palette():
	var map = chosen()
	if not active() or not is_instance_valid(map) or (map != atlas.grid and not map is GroundOverlay) or not map.tile_set:
		host.say("Choose a terrain or decorative layer first.")
		return
	var library := AcceptDialog.new()
	library.title = "Terrain palette · click to sample"
	library.exclusive = true
	panel.add_child(library)
	var list := VBoxContainer.new()
	library.add_child(list)
	var find = host.input(list,"Filter by name, raised, cost, water, standing, source or coordinate")
	var count_label = host.label(list,"")
	var choices := ItemList.new()
	choices.fixed_icon_size = Vector2i(68,68)
	choices.size_flags_vertical = Control.SIZE_EXPAND_FILL
	list.add_child(choices)
	var entries := []
	var set_value: TileSet = map.tile_set
	for i in set_value.get_source_count():
		var id := set_value.get_source_id(i)
		var source = set_value.get_source(id)
		if not source is TileSetAtlasSource or not source.texture:
			continue
		for j in source.get_tiles_count():
			var coords: Vector2i = source.get_tile_id(j)
			var art := AtlasTexture.new()
			art.atlas = source.texture
			art.region = Rect2(source.get_tile_texture_region(coords))
			for k in source.get_alternative_tiles_count(coords):
				var alt: int = source.get_alternative_tile_id(coords,k)
				var d: TileData = source.get_tile_data(coords,alt)
				var properties := {}
				for layer_index in set_value.get_custom_data_layers_count():
					var key := set_value.get_custom_data_layer_name(layer_index)
					properties[key] = d.get_custom_data_by_layer_id(layer_index)
				var text := "%s  ·  %d %s #%d" % [properties.get("Name",""),id,coords,alt]
				if properties.get("Stands"):
					text += "   Standing"
				elif Depth.kind_of_blocks(properties.get("Blocks",[])) == Depth.Kind.HIGH and properties.get("Lift",0) >= 0:
					text += "   Raised"
				for key in ["Water","Burns","Deadly","Climb"]:
					if properties.get(key):
						text += "   "+key
				text += "   Cost "+str(properties.get("Cost","—"))
				entries.append([text,art,[id,coords,alt],str(properties)])
	var search = func(q):
		choices.clear()
		for value in entries:
			if q.strip_edges().is_empty() or value[0].findn(q.strip_edges()) >= 0:
				var i := choices.add_item(value[0],value[1])
				choices.set_item_metadata(i,value[2])
				choices.set_item_tooltip(i,value[3])
		count_label.text = "%d of %d tiles · %s" % [choices.item_count,entries.size(),layer.text] if choices.item_count else ("No matching tiles · clear the search" if entries.size() else "No atlas tiles on this layer")
	find.clear_button_enabled = true
	find.text_changed.connect(search)
	search.call("")
	choices.item_selected.connect(func(i):
		if not is_instance_valid(sample_source) or sample_source != set_value:
			samples.clear()
			sample_source = set_value
		samples.append(choices.get_item_metadata(i))
		host.say("Sampled %s · %d samples" % [choices.get_item_text(i),samples.size()])
		library.title = "Sampled %d · %s" % [samples.size(),choices.get_item_text(i)])
	library.close_requested.connect(library.queue_free)
	library.confirmed.connect(library.queue_free)
	library.popup_centered(Vector2i(700,520))

func terrain_path(map,start: Vector2i,finish: Vector2i):
	if samples.is_empty() or sample_source != map.tile_set:
		host.say("Sample a tile with a Godot terrain set.")
		return
	var entry: Array = samples.back()
	var source = map.tile_set.get_source(entry[0])
	if not source is TileSetAtlasSource:
		return
	var data: TileData = source.get_tile_data(entry[1],entry[2] & 4095)
	if not data or data.terrain_set < 0 or data.terrain < 0:
		host.say("The sample needs a Godot terrain with matching peering bits. Use Line for plain tiles.")
		return
	var path: Array[Vector2i] = []
	var corner := Vector2i(finish.x,start.y)
	path.assign(Atlas.line(start,corner)+Atlas.line(corner,finish).slice(1))
	# Let Godot solve the connections in a detached layer, then record the
	# complete affected neighbourhood in one native undo action.
	var trial := TileMapLayer.new()
	trial.tile_set = map.tile_set
	var area := {}
	for p in path:
		for x in range(-2,3):
			for y in range(-2,3):
				var q := p+Vector2i(x,y)
				if area.has(q):
					continue
				area[q] = Atlas.cell(map,q)
				Atlas.put(trial,q,area[q])
	trial.set_cells_terrain_path(path,data.terrain_set,data.terrain)
	var edits := {}
	for q in area:
		var next := Atlas.cell(trial,q)
		if next != area[q]:
			if not Atlas.compatible(map,entry,next):
				trial.free()
				host.say("Refused a path that mixes gameplay properties. Check the terrain set.")
				return
			edits[q] = next
	trial.free()
	paint(map,edits)
