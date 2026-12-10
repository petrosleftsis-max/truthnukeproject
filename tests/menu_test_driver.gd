extends Node
## The front door: every panel, every button, and what each of them leads to.

var LOG_PATH := HarnessLog.path_for("menu")

var _log: FileAccess = null
var _fail = 0
var menu: Control = null


func log_line(t: String):
	if _log:
		_log.store_line(t)
		_log.flush()


func ok(condition: bool, label: String, detail: String = ""):
	if condition:
		log_line("  PASS  %s %s" % [label, detail])
	else:
		_fail += 1
		log_line("  FAIL  %s %s" % [label, detail])


func _ready():
	_log = FileAccess.open(LOG_PATH, FileAccess.WRITE)
	get_tree().create_timer(120.0).timeout.connect(func(): log_line("DID NOT FINISH"); get_tree().quit(2))
	await get_tree().process_frame
	await run_test()


func open_menu() -> Control:
	if menu != null and is_instance_valid(menu):
		menu.queue_free()
		await get_tree().process_frame
	menu = load("res://scenes/main_menu.tscn").instantiate()
	get_tree().root.add_child(menu)
	await get_tree().process_frame
	return menu


## The button reading `text` on whichever panel is open.
func button(text: String) -> Button:
	for key in menu._panels:
		var panel = menu._panels[key]
		if not panel.visible:
			continue
		for node in panel.find_children("*", "Button", true, false):
			if node.text == text:
				return node
	return null


func visible_panel() -> String:
	for key in menu._panels:
		if menu._panels[key].visible:
			return key
	return ""


func run_test():
	await open_menu()
	ok(menu != null, "the menu scene opens")
	ok(menu.theme != null, "wearing the same theme as the rest of the game",
		menu.theme.resource_path if menu.theme else "none")
	# Not asserted: the harness points every suite at the battle scene so it can
	# drive one, so what the project starts on cannot be read from inside it.
	log_line("  NOTE  main scene while under test: %s" % ProjectSettings.get_setting("application/run/main_scene"))

	log_line("======== the front door ========")
	ok(visible_panel() == "root", "opens on the menu itself", visible_panel())
	for wanted in ["Play", "Arena Mode", "Options", "Exit"]:
		ok(button(wanted) != null, "there is a %s button" % wanted)
	# Nothing is lit up until the keyboard is used - see FocusOnDemand - so the
	# menu is asked for it rather than found holding it.
	var claimed := InputEventKey.new()
	claimed.physical_keycode = KEY_DOWN
	claimed.keycode = KEY_DOWN
	claimed.pressed = true
	Input.parse_input_event(claimed)
	await get_tree().process_frame
	await get_tree().process_frame
	var focused = menu.get_viewport().gui_get_focus_owner()
	ok(focused != null and focused is Button, "an arrow key gives it keyboard focus, so it can be played without a mouse",
		focused.text if focused is Button else "nothing")
	log_line("")

	log_line("======== Credits, and the notices it carries ========")
	# The designer, 2026-12-06: the starting demo's last pictures drawn in code, its credit kept, and every notice in the game.
	ok(button("Credits") != null, "there is a Credits button")
	button("Credits").pressed.emit()
	await get_tree().process_frame
	ok(visible_panel() == "credits", "Credits leads to its page", visible_panel())
	var credits_page: Control = menu._panels["credits"]
	var notice: TextEdit = credits_page.find_child("Notice", true, false)
	var about: Label = credits_page.find_child("About", true, false)
	ok(notice != null and not notice.editable, "its notice is in a box that only reads")
	ok(about.text == MainMenu.CREDITS[0].about and notice.text == FileAccess.get_file_as_string("res://LICENSE"),
		"it opens on where the game began, the demo's MIT notice in full")
	for credit in MainMenu.CREDITS:
		var choice: Button = credits_page.find_child(credit.key, true, false)
		choice.pressed.emit()
		await get_tree().process_frame
		var lit := []
		for other in choice.get_parent().get_children():
			if other.button_pressed:
				lit.append(str(other.name))
		ok(about.text == credit.about and lit.size() == 1 and lit[0] == credit.key, "%s: its line, and its button the one lit" % credit.name, "%s" % [lit])
		if MainMenu.CreditsNotices.FILES.has(credit.key):
			var path: String = MainMenu.CreditsNotices.FILES[credit.key]
			var file_text := FileAccess.get_file_as_string(path)
			ok(file_text != "" and notice.text == file_text, "  and its notice word for word as %s, kept in a script so a download carries it" % path)
	# The designer, 2026-12-07: the music and the sound effects credited in the game too, as on the game's page.
	var music := MainMenu.credit_notice("music")
	var every_credit := true
	for track in MainMenu.CreditsNotices.TRACKS:
		every_credit = every_credit and music.contains(track.credit)
	ok(every_credit and music.contains("CC BY 4.0") and music.contains("Scott Buckley"),
		"Music: every track's credit, and the CC BY licence Scott Buckley's are under")
	var tracks_here := []
	var uncredited := []
	for file in DirAccess.get_files_at("res://audio/music"):
		if file.get_extension().to_lower() in ["mp3", "wav", "ogg"]:
			tracks_here.append(file)
			if MainMenu.CreditsNotices.credit_for_track(file.get_basename()) == "":
				uncredited.append(file)
	ok(not tracks_here.is_empty() and uncredited.is_empty(),
		"each of the %d tracks in audio/music has a credit on the page" % tracks_here.size(), "uncredited: %s" % [uncredited])
	ok(MainMenu.credit_notice("sound_effects") == MainMenu.CreditsNotices.SOUNDS and MainMenu.CreditsNotices.SOUNDS.contains("Free Sound Effects"),
		"Sound Effects: where they come from")
	var godot_shown := MainMenu.credit_notice("godot")
	ok(godot_shown == Engine.get_license_text() and godot_shown.contains("Godot Engine contributors"), "Godot's own notice is the engine's")
	var parts := MainMenu.credit_notice("godot_parts")
	var every_part := true
	for part in Engine.get_copyright_info():
		every_part = every_part and parts.contains(str(part.name))
	var every_licence := true
	for licence_name in Engine.get_license_info():
		every_licence = every_licence and parts.contains("-- %s --" % licence_name)
	ok(every_part and every_licence and Engine.get_copyright_info().size() > 5,
		"Godot's parts: each of the %d, and each of the %d licences in full" % [Engine.get_copyright_info().size(), Engine.get_license_info().size()])
	button("Back").pressed.emit()
	await get_tree().process_frame
	ok(visible_panel() == "root", "Back goes back to the menu", visible_panel())
	log_line("")

	log_line("======== Play, and the four ways in ========")
	button("Play").pressed.emit()
	await get_tree().process_frame
	ok(visible_panel() == "play", "Play leads to the four", visible_panel())
	var cards = menu._panels["play"].find_children("*", "Button", true, false)
	var ways = []
	for card in cards:
		if card.text != "Back":
			ways.append(card)
	ok(ways.size() == 4, "four of them", "%d" % ways.size())
	# Left to right, in the order asked for.
	var order = []
	for way in MainMenu.WAYS_IN:
		order.append(way.name)
	ok(order == ["Cyrus", "Prometheus", "Enfina", "Alithia"], "in the right order", "%s" % [order])
	for way in MainMenu.WAYS_IN:
		ok(ResourceLoader.exists(way.icon), "%s has their portrait" % way.name, way.icon)
		ok(way.description != "", "and a description")
		if way.has("dialogue"):
			ok(ResourceLoader.exists(way.dialogue), "%s's dialogue is there" % way.name, way.dialogue)
		if way.has("encounter"):
			ok(ResourceLoader.exists(way.encounter), "%s's encounter is there" % way.name, way.encounter)
		if way.has("then"):
			ok(ResourceLoader.exists(way.then), "and somewhere to go afterwards", way.then)
	# Every description has to fit on its card rather than running off it.
	var overflowing = []
	for card in ways:
		for label in card.find_children("*", "Label", true, false):
			if label.text.length() > 30 and label.autowrap_mode == TextServer.AUTOWRAP_OFF:
				overflowing.append(label.text)
	ok(overflowing.is_empty(), "and each of them wraps rather than running off the card",
		"%s" % [overflowing])
	log_line("")

	log_line("======== what each of the four actually starts ========")
	Campaign.reset()
	menu._start(MainMenu.WAYS_IN[0])
	ok(Campaign.story_dialogue.contains("cyrus_intro"), "Cyrus plays his introduction first",
		Campaign.story_dialogue)
	ok(Campaign.story_next_scene == MainMenu.EXPLORATION, "and then the crossroads",
		Campaign.story_next_scene)
	Campaign.clear_story()
	Campaign.current_map = ""
	menu._start(MainMenu.WAYS_IN[1])
	ok(Campaign.current_map.contains("laboratory_explore"),
		"Prometheus walks the laboratory", Campaign.current_map)
	menu._start(MainMenu.WAYS_IN[2])
	ok(Campaign.current_encounter != null and Campaign.current_encounter.resource_path.contains("watcher"),
		"Enfina to the watcher",
		Campaign.current_encounter.resource_path if Campaign.current_encounter else "none")
	Campaign.clear_story()
	Campaign.current_map = ""
	menu._start(MainMenu.WAYS_IN[3])
	# Her scene happens in the church rather than over black: it opens behind a
	# door and ends with her leaving the room, so she has to be standing in one.
	ok(Campaign.current_map.contains("church"), "Alithia starts at the church", Campaign.current_map)
	var church = load(Campaign.current_map).instantiate()
	var opener = null
	for child in church.get_children():
		if child is DialogueInteractable and child.get("automatic"):
			opener = child
	ok(opener != null and opener.dialogue != null
		and opener.dialogue.resource_path.contains("church_after_reveal_alithia_intro"),
		"and her scene plays on arrival",
		opener.dialogue.resource_path if opener != null and opener.dialogue != null else "nothing there")
	church.free()
	log_line("")

	log_line("======== a story plays over black and then moves on ========")
	Campaign.begin_story("res://dialogue/cyrus_intro.dialogue", "start", MainMenu.EXPLORATION)
	var story = load("res://scenes/story.tscn").instantiate()
	get_tree().root.add_child(story)
	await get_tree().process_frame
	var black = null
	for layer in story.find_children("*", "CanvasLayer", true, false):
		for child in layer.get_children():
			if child is ColorRect:
				black = child
	ok(black != null, "there is a black screen behind the words")
	if black != null:
		ok(black.color == Color.BLACK, "genuinely black", "%s" % black.color)
		ok(black.anchor_right == 1.0 and black.anchor_bottom == 1.0, "covering all of it")
	story.queue_free()
	await get_tree().process_frame
	Campaign.clear_story()
	log_line("")

	log_line("======== Options ========")
	await open_menu()
	button("Options").pressed.emit()
	await get_tree().process_frame
	ok(visible_panel() == "options", "Options opens its own panel", visible_panel())
	ok(button("Resolution") != null and button("Volume") != null, "offering Resolution and Volume")
	var grid = menu._panels["options"].find_child("GridToggle", true, false)
	ok(grid != null and grid.is_visible_in_tree() and not grid.button_pressed, "and whether a fight's grid lines stay up, off to begin with")
	if grid != null:
		grid.button_pressed = true
		GameSettings._grid_always = -1
		ok(GameSettings.grid_always(), "which the next run reads back")
		grid.button_pressed = false
		ok(not GameSettings.grid_always(), "and off again")

	button("Resolution").pressed.emit()
	await get_tree().process_frame
	ok(visible_panel() == "resolution", "Resolution leads to the sizes", visible_panel())
	for size in MainMenu.RESOLUTIONS:
		ok(button("%d x %d" % [size.x, size.y]) != null, "%dx%d is offered" % [size.x, size.y])
	var picker: WindowModePicker = menu._window_mode
	ok(picker != null and picker.is_visible_in_tree(), "and above them, how the game sits on the screen")
	if picker != null:
		var names = picker.buttons.map(func(b): return b.text)
		ok(names == ["Fullscreen", "Fake fullscreen", "Windowed"], "fullscreen, fake fullscreen and windowed", "%s" % [names])
		var was := GameSettings.window_mode()
		picker.buttons[GameSettings.WindowMode.FAKE_FULLSCREEN].pressed.emit()
		ok(GameSettings.window_mode() == GameSettings.WindowMode.FAKE_FULLSCREEN and picker.buttons[GameSettings.WindowMode.FAKE_FULLSCREEN].button_pressed
			and not picker.buttons[GameSettings.WindowMode.WINDOWED].button_pressed,
			"picking fake fullscreen takes it, and lights it", picker.heading())
		ok(picker.heading() == "Display: Fake fullscreen", "and the line above says so", picker.heading())
		var config := ConfigFile.new()
		config.load(GameSettings.PATH)
		ok(config.get_value(GameSettings.DISPLAY_SECTION, GameSettings.WINDOW_MODE_KEY, "") == "fake_fullscreen",
			"saved, as a word", "%s" % config.get_value(GameSettings.DISPLAY_SECTION, GameSettings.WINDOW_MODE_KEY, ""))
		# Forgotten, and read back the way the next run will.
		GameSettings._window_mode = -1
		ok(GameSettings.window_mode() == GameSettings.WindowMode.FAKE_FULLSCREEN, "which the next run reads back")
		picker.buttons[GameSettings.WindowMode.FULLSCREEN].pressed.emit()
		ok(GameSettings.window_mode() == GameSettings.WindowMode.FULLSCREEN and picker.buttons[GameSettings.WindowMode.FULLSCREEN].button_pressed,
			"fullscreen the same", picker.heading())
		button("1280 x 720").pressed.emit()
		await get_tree().process_frame
		ok(GameSettings.window_mode() == GameSettings.WindowMode.WINDOWED and picker.buttons[GameSettings.WindowMode.WINDOWED].button_pressed,
			"a size is a window's, so picking one goes back to a window", picker.heading())
		GameSettings.set_window_mode(was)
	button("Back").pressed.emit()
	await get_tree().process_frame
	ok(visible_panel() == "options", "Back returns to Options rather than the front", visible_panel())

	button("Volume").pressed.emit()
	await get_tree().process_frame
	ok(visible_panel() == "volume", "Volume has a panel of its own", visible_panel())
	var sliders = menu._panels["volume"].find_children("*", "HSlider", true, false)
	ok(sliders.size() == 2, "with a slider each for music and effects", "%d" % sliders.size())
	if sliders.size() == 2:
		var was_music = Music.volume("music")
		var was_sfx = Music.volume("sfx")
		sliders[0].value = 0.3
		await get_tree().process_frame
		ok(is_equal_approx(Music.volume("music"), 0.3), "moving one sets the music level",
			"%s" % Music.volume("music"))
		ok(is_equal_approx(Music.volume("sfx"), was_sfx), "and leaves the effects alone",
			"%s" % Music.volume("sfx"))
		sliders[1].value = 0.6
		await get_tree().process_frame
		ok(is_equal_approx(Music.volume("sfx"), 0.6), "the other sets the effects", "%s" % Music.volume("sfx"))
		# What the mixer is actually doing, not just what was remembered.
		var music_bus = AudioServer.get_bus_index("Music")
		ok(music_bus >= 0 and is_equal_approx(AudioServer.get_bus_volume_db(music_bus), linear_to_db(0.3)),
			"and the mixer is turned down with it",
			"%.2f dB" % AudioServer.get_bus_volume_db(music_bus))
		sliders[0].value = 0.0
		await get_tree().process_frame
		ok(AudioServer.is_bus_mute(music_bus), "all the way down is silence rather than an infinity")
		Music.set_volume("music", was_music)
		Music.set_volume("sfx", was_sfx)
	log_line("")

	log_line("======== the way back out ========")
	await open_menu()
	button("Play").pressed.emit()
	await get_tree().process_frame
	button("Back").pressed.emit()
	await get_tree().process_frame
	ok(visible_panel() == "root", "Back from Play returns to the front door", visible_panel())
	log_line("")

	log_line("======== the battle selector's cards hold their descriptions ========")
	var selector = load("res://scenes/level_select.tscn").instantiate()
	get_tree().root.add_child(selector)
	await get_tree().process_frame
	await get_tree().process_frame
	var loose = []
	for card in selector.find_children("*", "Button", true, false):
		for label in card.find_children("*", "Label", true, false):
			if label.autowrap_mode == TextServer.AUTOWRAP_OFF and label.text.length() > 30:
				loose.append(label.text)
			# The label has to sit inside the card it belongs to.
			if label.size.y > card.size.y:
				loose.append("%s is taller than its card" % label.text)
	ok(loose.is_empty(), "no description runs off its card", "%s" % [loose])
	selector.queue_free()
	log_line("")

	log_line("======== the arena hands you back where you came from ========")
	# It used to be a one-way door: the only way out was the main menu, which
	# threw the run away. Walking into it from the middle of a map and coming
	# back out should put you on the tile you left.
	Campaign.reset()
	ok(not Campaign.can_leave_arena(), "opened from the title screen there is nowhere to go back to")

	var sewer = "res://maps/crossroads_explore.tscn"
	var stood_at = Vector2(1234, 567)
	Campaign.current_map = sewer
	Campaign.party_order.assign(["enfina"])
	Campaign.party_state = {"enfina": {"hp": 7, "max_hp": 20, "alive": true}}
	Campaign.set_inventory("enfina", ["small_bomb"])
	Campaign.enter_arena_from("res://scenes/exploration.tscn", stood_at)
	ok(Campaign.can_leave_arena(), "opened from a map, there is")

	# An arena fight overwrites the live fields, which is why the way back is
	# held as a copy rather than read off them when the button is pressed.
	Campaign.begin_arena_stage(load("res://data/encounters/encounter_01_ambush.tres"))
	ok(Campaign.party_state.is_empty() and Campaign.party_order.is_empty(), "a stage is begun with nobody's wounds")
	Campaign.party_state = {"cyrus": {"hp": 1, "max_hp": 10, "alive": true}}
	Campaign.set_inventory("enfina", [])
	Campaign.leave_arena()
	ok(Campaign.party_state.get("enfina", {}).get("hp", 0) == 7 and not Campaign.party_state.has("cyrus"), "the run's party is as hurt as it was, not as the stage left it")
	ok(Campaign.party_order == ["enfina"] and Campaign.inventory_of("enfina").has("small_bomb"), "and the same people, with the bags they had")
	await get_tree().process_frame
	ok(Campaign.current_map == sewer, "the map is the one they left", Campaign.current_map)
	ok(Campaign.return_to_position, "and they are put back where they stood")
	ok(Campaign.return_position == stood_at, "on the tile itself",
		"%s" % Campaign.return_position)
	ok(not Campaign.can_leave_arena(), "and the way back is spent once used")

	# From a battle there is no tile, only the fight to go back to.
	Campaign.reset()
	var fight = load("res://data/encounters/encounter_01_ambush.tres")
	Campaign.current_encounter = fight
	Campaign.enter_arena_from("res://scenes/game.tscn")
	Campaign.current_encounter = null
	Campaign.leave_arena()
	await get_tree().process_frame
	ok(Campaign.current_encounter == fight, "the fight is the one they left")
	ok(not Campaign.return_to_position, "with no tile to stand on")

	# And starting over forgets it, so a fresh run cannot walk back into an old one.
	Campaign.enter_arena_from("res://scenes/exploration.tscn", Vector2.ZERO)
	Campaign.reset()
	ok(not Campaign.can_leave_arena(), "starting over forgets the way back")
	log_line("")

	log_line("FAILURES: %d" % _fail)
	get_tree().quit(0 if _fail == 0 else 1)
