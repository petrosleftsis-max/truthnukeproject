extends "res://StealthHarness.gd"
## A copy of the project that is not ready to run says so in its window (ui/startup_check.gd). The three ways it was met were tried
## by hand on a fresh clone, 2026-12-25: never imported, the import stopped in the middle, new scripts since the last import. Here:
## that each is told apart, that a copy with nothing wrong is left alone, and that the check could itself run in any of them.

const CHECK := "res://ui/startup_check.gd"

var check: Node = null


func suite() -> String:
	return "startup"


func run_sections():
	check = get_tree().root.get_node_or_null("StartupCheck")
	ok(check != null, "the check is one of the game's autoloads")
	if check == null:
		return
	comes_first()
	needs_nothing()
	what_is_not_imported()
	what_is_not_read()
	await said()


func comes_first():
	log_line("")
	log_line("======== first of all ========")
	ok(get_tree().root.get_child(0) == check, "it comes up before anything else", "%s" % get_tree().root.get_child(0).name)
	ok(check._panel == null, "and has nothing to say about this copy, which is imported",
		"" if check._panel == null else check._panel.get_node("Words").text)


## What it names may be what is missing: no class of the game's, and nothing that is imported.
func needs_nothing():
	var lines := []
	for line in FileAccess.get_file_as_string(CHECK).split("\n"):
		lines.append(line.get_slice("##", 0).get_slice("# ", 0))
	var code := "\n".join(lines)
	var named := []
	for listed in ProjectSettings.get_global_class_list():
		if RegEx.create_from_string("\\b%s\\b" % listed["class"]).search(code) != null:
			named.append(listed["class"])
	ok(ProjectSettings.get_global_class_list().size() > 100 and named.is_empty(), "it names no class of the game's", "%s" % [named])
	ok(not code.contains("load(") and not code.contains("class_name"), "loads nothing, and is no class itself")


func what_is_not_imported():
	log_line("")
	log_line("======== what is missing ========")
	var folder := OS.get_user_data_dir().path_join("startup_test")
	DirAccess.make_dir_recursive_absolute(folder)
	for file in DirAccess.get_files_at(folder):
		DirAccess.remove_absolute(folder.path_join(file))
	ok(check.not_imported(folder) == check.NEVER, "a copy with nothing of Godot's was never imported")
	FileAccess.open(folder.path_join(check.CLASSES), FileAccess.WRITE).store_string("list=[]")
	ok(check.not_imported(folder) == check.STOPPED, "with the scripts listed and no more, the import stopped before the end")
	FileAccess.open(folder.path_join(check.IDS), FileAccess.WRITE).store_string("-")
	ok(check.not_imported(folder) == "", "with both, it is imported")
	ok(check.not_imported(check.FOLDER) == "", "as this one is")


func what_is_not_read():
	var autoloads := []
	for property in ProjectSettings.get_property_list():
		if String(property.name).begins_with("autoload/"):
			autoloads.append(String(property.name).trim_prefix("autoload/"))
	ok(autoloads.size() > 10 and check.not_read(get_tree().root, get_tree().current_scene) == "", "every autoload came up here", "%s" % [autoloads])
	var bare := Node.new()
	for called in autoloads:
		if called not in ["Campaign", "Net"]:
			var up := Node.new()
			up.name = called
			bare.add_child(up)
	var why: String = check.not_read(bare, null)
	ok(why == check.UNREAD % "Campaign, Net", "one that did not is named", why)
	bare.free()
	var scene := Node.new()
	scene.scene_file_path = "res://scenes/main_menu.tscn"
	why = check.not_read(get_tree().root, scene)
	ok(why.contains("scenes/main_menu.tscn"), "so is the title screen, when its script could not be read", why)
	scene.scene_file_path = "res://maps/crossroads_terrain.tscn"
	ok(check.not_read(get_tree().root, scene) == "", "but not a scene that has none")
	scene.free()


func said():
	log_line("")
	log_line("======== said in the window ========")
	check.say(check.STOPPED)
	await settle()
	var panel: CanvasLayer = check._panel
	var words: Label = panel.get_node("Words") if panel != null else null
	ok(words != null and words.text.contains(check.STOPPED) and words.text.contains("Press any key"), "it says what is wrong and what to do",
		words.text if words != null else "")
	var view := get_tree().root.get_visible_rect()
	ok(words != null and view.encloses(words.get_global_rect()) and words.get_combined_minimum_size().y <= words.size.y, "all of it in the window",
		"%s in %s" % [words.get_global_rect(), view] if words != null else "")
	var moved := InputEventMouseMotion.new()
	check._input(moved)
	ok(check._panel != null, "the pointer moving does not put it away")
	var key := InputEventKey.new()
	key.keycode = KEY_SPACE
	key.pressed = true
	check._input(key)
	await settle()
	ok(check._panel == null and not is_instance_valid(panel), "a key does")
