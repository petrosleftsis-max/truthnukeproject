extends Node
## The first of the autoloads: says so in the window when this copy of the project is not ready to run (`startup`;
## docs/moving_computers.md). For whoever is making the game, never in a built one.
##
## Godot imports the pictures, the fonts and the conversations, and lists every script's class, when the project is opened in the
## editor. The Project Manager's Run does none of it. So three copies started as a black window, or without a picture in them, and
## only the log said why (each tried 2026-12-25 on a fresh clone): one never imported, one whose import stopped in the middle, and
## one that has had new scripts since the last import.
##
## Nothing here may need what could be missing. No class of the game's is named, nothing is preloaded, no picture or font is asked
## for, and it comes before every autoload that does any of that.

const FOLDER := "res://.godot"
## Written as the scripts are read, and once everything else is imported.
const CLASSES := "global_script_class_cache.cfg"
const IDS := "uid_cache.bin"

const SAID := "This copy of the project is not ready to run.\n%s\n\nOpen it in the Godot editor, wait until it has finished importing, then run it again.\nOr, with the editor closed, run tools/import_project.sh.\n\nPress any key to go on anyway."
const NEVER := "It has never been imported."
const STOPPED := "Its import stopped before the end, so pictures, fonts and conversations are missing."
const UNREAD := "These could not be read: %s. New scripts may have come in since it was last imported. If not, user://logs/godot.log says what is wrong."

var _panel: CanvasLayer = null


func _ready():
	if OS.has_feature("template"):
		return
	var why := not_imported(FOLDER)
	if why == "":
		# The other autoloads come up after this one, and the first scene after them.
		await get_tree().process_frame
		why = not_read(get_tree().root, get_tree().current_scene)
	if why != "":
		say(why)


## What `folder`, where Godot keeps what it imported, is missing. "" when it has it all.
func not_imported(folder: String) -> String:
	if not FileAccess.file_exists(folder.path_join(CLASSES)):
		return NEVER
	if not FileAccess.file_exists(folder.path_join(IDS)):
		return STOPPED
	return ""


## The autoloads that did not come up under `root`, and the first scene's script when it could not be read. "" when all did.
func not_read(root: Node, scene: Node) -> String:
	var missing: Array[String] = []
	for property in ProjectSettings.get_property_list():
		var called: String = property.name
		if called.begins_with("autoload/") and root.get_node_or_null(called.trim_prefix("autoload/")) == null:
			missing.append(called.trim_prefix("autoload/"))
	if scene != null and scene.get_script() == null and _names_a_script(scene.scene_file_path):
		missing.append(scene.scene_file_path.trim_prefix("res://"))
	return UNREAD % ", ".join(missing) if not missing.is_empty() else ""


## Whether the scene's file gives its first node a script.
func _names_a_script(path: String) -> bool:
	return FileAccess.get_file_as_string(path).get_slice("[node ", 1).contains("\nscript = ")


func say(why: String):
	push_error("This copy of the project is not ready to run. %s" % why)
	_panel = CanvasLayer.new()
	_panel.name = "NotReady"
	_panel.layer = 128
	var behind := ColorRect.new()
	behind.color = Color(0.06, 0.08, 0.11)
	behind.set_anchors_preset(Control.PRESET_FULL_RECT)
	_panel.add_child(behind)
	var words := Label.new()
	words.name = "Words"
	words.text = SAID % why
	words.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	words.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	words.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	words.set_anchors_preset(Control.PRESET_FULL_RECT)
	words.offset_left = 160.0
	words.offset_right = -160.0
	words.add_theme_font_size_override("font_size", 28)
	_panel.add_child(words)
	add_child(_panel)


func _input(event: InputEvent):
	if _panel == null or not event.is_pressed() or event is InputEventMouseMotion or event is InputEventJoypadMotion:
		return
	_panel.queue_free()
	_panel = null
	get_viewport().set_input_as_handled()
