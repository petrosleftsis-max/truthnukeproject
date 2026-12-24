@tool
extends EditorPlugin
## Truth Studio. PROPOSAL editor-only copy, palette, key bindings and sizes.
## Main screen owns the library. Map actions only consume clicks while armed.
const Catalog = preload("catalog.gd")
const MapDesk = preload("map_desk.gd")
const Workshop = preload("workshop.gd")
const Stories = preload("stories.gd")
const Lab = preload("lab.gd")
var catalog = Catalog.new()
var desk
var workshop
var migration
var stories
var lab
var screen: VBoxContainer
var category: OptionButton
var query: LineEdit
var results: ItemList
var body: VBoxContainer
var notice: Label
var heading: Label
var collection: LineEdit
var comparison := ""
var selected := ""
var player: AudioStreamPlayer
var _ready_index := false
var _focus_after := false
var _tools: HFlowContainer
var _panel_button
var _last_query := ""
var _search_due := 0

func _get_plugin_name():
	return "Truth Studio"

func _get_plugin_icon():
	return EditorInterface.get_base_control().get_theme_icon("Book","EditorIcons") if EditorInterface.get_base_control().has_theme_icon("Book","EditorIcons") else EditorInterface.get_base_control().get_theme_icon("Node2D","EditorIcons")

func _has_main_screen():
	return true

func _make_visible(on):
	if screen:
		screen.visible = on
		if on and not _ready_index:
			refresh.call_deferred()
		if not on:
			player.stop()

func flow(parent) -> HFlowContainer:
	var node := HFlowContainer.new()
	node.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	parent.add_child(node)
	return node

func box(parent, vertical := false, grow := false):
	var node = VBoxContainer.new() if vertical else HBoxContainer.new()
	parent.add_child(node)
	node.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	if grow:
		node.size_flags_vertical = Control.SIZE_EXPAND_FILL
	return node

func label(parent, words: String, title := false, wrap := false) -> Label:
	var item := Label.new()
	item.text = words
	if title:
		item.add_theme_color_override("font_color",Color("eac889"))
		item.add_theme_font_size_override("font_size",int(17*EditorInterface.get_editor_scale()))
	if wrap:
		item.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		item.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	parent.add_child(item)
	return item

func button(parent, caption: String, action: Callable, tip := "") -> Button:
	var b := Button.new()
	b.text = caption
	b.tooltip_text = tip
	b.pressed.connect(action)
	parent.add_child(b)
	return b

func input(parent, hint: String, value := "") -> LineEdit:
	var field := LineEdit.new()
	field.placeholder_text = hint
	field.text = value
	field.clear_button_enabled = true
	field.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	field.custom_minimum_size.x = 95*EditorInterface.get_editor_scale()
	parent.add_child(field)
	return field

func options(parent, values: Array, value := "") -> OptionButton:
	var field := OptionButton.new()
	for option in values:
		field.add_item(str(option))
	if values.has(value):
		field.select(values.find(value))
	parent.add_child(field)
	return field

func number(parent, first: float, last: float, value: float, step := 1.0) -> SpinBox:
	var field := SpinBox.new()
	field.min_value = first
	field.max_value = last
	field.step = step
	field.value = value
	parent.add_child(field)
	return field

func clear(parent):
	for child in parent.get_children():
		parent.remove_child(child)
		child.queue_free()

func say(text: String):
	notice.text = text
	notice.tooltip_text = text
	if desk and is_instance_valid(desk.status):
		desk.status.text = text
		desk.status.tooltip_text = text

func page(title: String):
	player.stop()
	clear(body)
	body.get_parent().scroll_vertical = 0
	heading.text = title
	heading.tooltip_text = title

func _enter_tree():
	screen = VBoxContainer.new()
	screen.name = "TruthStudio"
	EditorInterface.get_editor_main_screen().add_child(screen)
	screen.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	screen.size_flags_vertical = Control.SIZE_EXPAND_FILL
	player = AudioStreamPlayer.new()
	screen.add_child(player)
	workshop = Workshop.new(self)
	migration = preload("migration.gd").new(self)
	stories = Stories.new(self)
	lab = Lab.new(self)
	desk = MapDesk.new(self)
	_tools = flow(screen)
	label(_tools,"TRUTH   /   STUDIO   ",true)
	button(_tools,"Home",home)
	button(_tools,"New",workshop.create)
	button(_tools,"Map",open_map)
	button(_tools,"Story",stories.overview)
	button(_tools,"Playtest",lab.panel)
	button(_tools,"Review",stories.review)
	button(_tools,"Health",health)
	button(_tools,"Refresh",refresh)
	button(_tools,"Help",help)
	var split := HSplitContainer.new()
	split.size_flags_vertical = Control.SIZE_EXPAND_FILL
	screen.add_child(split)
	var left = box(split,true)
	left.custom_minimum_size.x = 245*EditorInterface.get_editor_scale()
	left.size_flags_horizontal = Control.SIZE_FILL
	category = options(left,["All"])
	category.item_selected.connect(func(_i): filter_list())
	query = input(left,"Find a name, path or speaker")
	query.text_changed.connect(func(_s): _search_due = Time.get_ticks_msec()+150)
	query.text_submitted.connect(func(_s):
		filter_list()
		if results.item_count:
			select(results.get_item_metadata(0)))
	results = ItemList.new()
	results.size_flags_vertical = Control.SIZE_EXPAND_FILL
	results.item_selected.connect(func(i): select(results.get_item_metadata(i)))
	results.item_activated.connect(func(i): open(results.get_item_metadata(i)))
	left.add_child(results)
	collection = input(left,"Collection name")
	var pins = box(left)
	button(pins,"± Collection",pin)
	button(pins,"± Favourite",favourite)
	var right = box(split,true,true)
	heading = label(right,"Library",true,true)
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	right.add_child(scroll)
	body = box(scroll,true)
	notice = label(screen,"Ctrl + Shift + Space   ·   Open studio search",false,true)
	_panel_button = add_control_to_bottom_panel(desk.panel,"Map Studio")
	set_input_event_forwarding_always_enabled()
	_make_visible(false)
	if OS.has_environment("MOT_STUDIO_SMOKE"):
		smoke.call_deferred()

func _exit_tree():
	if desk:
		desk.restore()
		remove_control_from_bottom_panel(desk.panel)
		desk.panel.queue_free()
	if screen:
		screen.queue_free()

func _handles(object):
	return object is Node2D

func _forward_canvas_draw_over_viewport(overlay):
	if desk:
		desk.draw(overlay)

func _input(event):
	# A main-screen plugin may not receive the 2D tool callback. Intercept
	# only armed viewport gestures, before native selection or node dragging.
	if desk and desk.capture(event):
		get_viewport().set_input_as_handled()
		return
	if event is InputEventKey and event.pressed and not event.echo and event.ctrl_pressed and event.shift_pressed and event.keycode == KEY_SPACE:
		EditorInterface.set_main_screen_editor(_get_plugin_name())
		query.grab_focus()
		query.select_all()
		get_viewport().set_input_as_handled()

func _process(delta):
	if desk:
		desk.tick(delta)
	if lab:
		lab.tick()
	if _search_due and Time.get_ticks_msec() >= _search_due:
		_search_due = 0
		filter_list()

func open_map():
	EditorInterface.set_main_screen_editor("2D")
	make_bottom_panel_item_visible(desk.panel)
	desk.refresh()

func refresh():
	catalog.read_preferences()
	catalog.scan()
	_ready_index = true
	categories()
	filter_list()
	home()

func categories():
	var last := category.text
	category.clear()
	var list := ["All","recent","favourites","Protected","Unreferenced"]
	for key in catalog.local:
		if key.begins_with("Collection · "):
			list.append(key)
	for cat in catalog.files.values():
		if cat not in list:
			list.append(cat)
	for state in catalog.STATUS:
		list.append("Status · " + state)
	for item in list:
		category.add_item(item)
	category.select(maxi(0,list.find(last)))

func filter_list():
	var paths: Array = catalog.search(query.text,category.text)
	results.clear()
	for path in paths:
		var id := results.add_item(("★ " if path in catalog.local.get("favourites",[]) else "") + path.get_file())
		results.set_item_metadata(id,path)
		results.set_item_tooltip(id,path)
	say("%d matches   ·   Double-click to open   ·   Refresh after external changes" % paths.size())

func browse(key: String):
	for i in category.item_count:
		if category.get_item_text(i) == key:
			category.select(i)
			query.clear()
			filter_list()
			return

func home():
	page("Designer dashboard")
	label(body,"WORLD     /     COMBAT     /     STORY",true)
	for group in [["maps","tilesets","encounters","objects","hazards"],["characters","enemies","skills","passives","conditions"],["items","equipment","subclasses","stores","factions"],["dialogue","quests","clues","glossary","looks"],["art","audio","docs","tests"]]:
		var row = box(body)
		for cat in group:
			var count: int = catalog.files.values().count(cat)
			if count:
				var b := button(row,"%s   %d" % [cat.capitalize(),count],browse.bind(cat))
				b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	label(body,"In progress",true)
	for key in ["favourites","recent","Protected"]:
		var paths: Array = catalog.protected if key == "Protected" else catalog.local.get(key,[])
		if not paths.is_empty():
			label(body,key.capitalize())
			for path in paths.slice(0,6):
				if catalog.files.has(path):
					link(body,path)
	label(body,"%d static checks to review   ·   %d indexed files" % [catalog.problems.size(),catalog.files.size()],true)

func link(parent,path: String,caption := ""):
	var b := button(parent,path.trim_prefix("res://") if caption == "" else caption,select.bind(path),path)
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.clip_text = true
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return b

func select(path: String):
	if not catalog.files.has(path):
		say("Refresh to index this file.")
		return
	selected = path
	catalog.recent(path)
	page(path.trim_prefix("res://"))
	var row = flow(body)
	button(row,"Open",open.bind(path))
	button(row,"References",references)
	button(row,"Compare",compare)
	button(row,"Create from",workshop.create.bind(path))
	button(row,"Playtest",lab.panel)
	if Catalog.artist_file(path):
		label(row,"Artist protected",true)
	else:
		button(row,"Unprotect" if catalog.locked(path) else "Protect",lock_file.bind(path))
	var state = options(body,["Status…"] + catalog.STATUS,catalog.local.get("status",{}).get(path,""))
	state.item_selected.connect(func(i):
		var states: Dictionary = catalog.local.get("status",{})
		if i:
			states[path] = state.text
		else:
			states.erase(path)
		catalog.local.status = states
		catalog.save())
	var users: Dictionary = catalog.uses(path)
	label(body,"%s   ·   %d possible users%s" % [catalog.files[path],users.size(),"   ·   PROTECTED" if catalog.locked(path) else ""],true,true)
	if users.size() > 1:
		label(body,"Editing a shared resource can affect every user. Check References or choose Create from.",false,true)
	match path.get_extension().to_lower():
		"dialogue": stories.dialogue(path)
		"tscn":
			button(body,"Open in Map Studio",func(): open(path);open_map())
			reference_rows(path)
		"tres","png","jpg","jpeg","webp","svg","mp3","ogg","wav":
			workshop.show(path)
		_:
			label(body,FileAccess.get_file_as_string(path).left(16000),false,true)

func pin():
	if selected == "" or collection.text.strip_edges() == "":
		say("Select a file and enter a collection name.")
		return
	catalog.toggle("Collection · "+collection.text.strip_edges(),selected)
	categories()
	filter_list()

func favourite():
	if selected != "":
		catalog.toggle("favourites",selected)
		filter_list()

func lock_file(path):
	var err = catalog.toggle_lock(path)
	if err == OK:
		select(path)
	else:
		say(error_string(err))

func open(path: String):
	if not FileAccess.file_exists(path):
		return
	if path.ends_with(".tscn"):
		EditorInterface.open_scene_from_path(path)
	elif path.ends_with(".tres") or path.get_extension() in catalog.IMAGES + catalog.SOUND:
		EditorInterface.edit_resource(load(path))
	elif path.ends_with(".gd"):
		EditorInterface.edit_script(load(path))
		EditorInterface.set_main_screen_editor("Script")
	else:
		EditorInterface.get_file_system_dock().navigate_to_path(path)
		say("Selected in FileSystem · double-click there to edit in the associated editor.")

func references():
	page("References   /   " + selected.get_file())
	label(body,"Literal paths and matching string keys. Computed and dynamically loaded references may be absent.",false,true)
	reference_rows(selected)
	button(body,"Rename impact report",workshop.rename_plan.bind(selected))

func reference_rows(path):
	var uses: Dictionary = catalog.uses(path)
	label(body,"Where used",true)
	for p in uses:
		link(body,p,p.trim_prefix("res://") + "   ·   " + str(uses[p]))
	label(body,"Uses",true)
	for p in catalog.dependencies(path):
		link(body,p)

func compare():
	if comparison.is_empty() or comparison == selected:
		comparison = selected
		say("Select another file, then choose Compare again.")
	else:
		workshop.compare(comparison,selected)
		comparison = ""

func health():
	page("Project checks")
	label(body,"Static review · flagged names are candidates. Use Playtest for runtime checks.",false,true)
	var row = box(body)
	button(row,"Potentially unused",browse.bind("Unreferenced"))
	button(row,"Run checks",lab.panel)
	button(row,"Check map",open_map)
	for issue in catalog.problems.slice(0,300):
		link(body,issue[0],issue[1] + "   /   " + issue[0].get_file())

func help():
	page("Authoring guides")
	label(body,"Select a library entry to review, then Open for Godot's full Inspector. Use Map Studio below the 2D viewport. Brush and placement tools are explicit and use editor Undo. Refresh the map after native edits. Save changes before launching an isolated test.",false,true)
	for path in ["res://docs/truth_studio.md","res://docs/artist_safety.md","res://docs/evergrove_editor.md","res://docs/map_changes.md","res://docs/creatures.md","res://docs/scenes.md","res://README.md","res://docs/quests.md","res://docs/depth_on_maps.md","res://docs/light_on_maps.md","res://docs/art_slots.md"]:
		if catalog.files.has(path):
			link(body,path)
	for node in EditorInterface.get_selection().get_selected_nodes():
		if node.get_script():
			var source: String = node.get_script().source_code
			for line in source.split("\n"):
				if line.begins_with("##") or line.begins_with("@export"):
					label(body,line,false,true)

func smoke():
	await get_tree().process_frame
	screen.show()
	refresh()
	print("STUDIO library ",catalog.files.size())
	for p in ["res://data/skills/cyrus/caltrops.tres","res://data/enemies/ranger.tres","res://data/enemies/glutton.tres","res://data/characters/cyrus.tres","res://data/quests/try_oil.tres","res://maps/tilesets/terrain_tileset.tres","res://dialogue/quests_stage.dialogue","res://data/encounters/encounter_02_sappers.tres"]:
		if catalog.files.has(p):
			select(p)
			await get_tree().process_frame
	for p in catalog.files:
		if catalog.files[p] == "art" and p.ends_with(".png") and ResourceLoader.exists(p):
			select(p)
			for control in body.find_children("*","Button",true,false):
				if control.text == "Preview frames":
					control.pressed.emit()
					await get_tree().process_frame
					print("STUDIO SHEET ",p)
					break
			break
	workshop.create()
	stories.overview()
	stories.review()
	lab.panel()
	for i in lab.MODES.size():
		lab.mode_picker.select(i)
		lab.update_form()
		var fields := []
		for key in lab.fields:
			if lab.fields[key].get_parent().visible:
				fields.append(key)
		print("STUDIO setup ",lab.mode_picker.text," ",fields)
	health()
	help()
	stories.world()
	stories.timeline()
	await desk.smoke()
	print("STUDIO SMOKE DONE")
