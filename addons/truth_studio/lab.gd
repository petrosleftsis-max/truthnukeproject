@tool
extends RefCounted
## PROPOSAL scratch scenarios, shortcuts, trial defaults and test groups.
## One asynchronous child. Paths and flags are JSON data, never shell commands.
const REQUEST = "res://.godot/truth_request.json"
const LOG = "res://.godot/truth_run.log"
const COVERAGE = "res://.godot/truth_coverage.json"
var host
var start_title := ""
var start_at := []
var at_map := ""
var pid := -1
var timer := 0.0
var report: TextEdit
var last_failures := []
var fields := {}
var last_coverage := ""
const MODES = ["Explore","Scout","Ambush preview","Dialogue","Encounter","Skill","Simulate"]
var mode_picker: OptionButton
var advanced: CheckBox
var run_button: Button
var explanation: Label
var initial := {}

# Mode-specific fields are reset in the request only. Switching back retains drafts.
static func primary(mode: String) -> Array:
	match mode:
		"Dialogue": return ["map","talk","title","party","level"]
		"Skill": return ["fight","skill","caster","target","level"]
		"Encounter": return ["fight","party","level","phase"]
		"Simulate": return ["fight","party","level","runs","limit","seed"]
		_: return ["map","at","party","level"]

static func relevant(mode: String) -> Array:
	var keys := primary(mode) + ["flags","quest","time","weather","items","equipment","spells","clues"]
	if mode in ["Encounter","Skill","Simulate"]:
		keys.append_array(["caster","target","omit","surprise","phase","seed","spawn","aim"])
	elif mode == "Dialogue":
		keys.append("at")
	return keys

func update_form(_value = null):
	var mode := mode_picker.text
	var visible := primary(mode)
	var allowed := relevant(mode)
	var changed := []
	for key in fields:
		fields[key].get_parent().visible = key in visible or (advanced.button_pressed and key in allowed)
		if key in allowed and key not in visible and fields[key].text.strip_edges() != initial[key]:
			changed.append(key)
	run_button.text = "Run simulation" if mode == "Simulate" else "Launch " + mode
	explanation.text = {
		"Explore":"Start on a saved exploration map. Leave the tile blank to use the entry.",
		"Scout":"Start scouting on a saved map. Check the party order first.",
		"Ambush preview":"Inspect the projected encounter with F9 on a watched map.",
		"Dialogue":"Start a conversation on a map. Leave the section blank to start at the beginning.",
		"Skill":"Try a caster and an opponent on the encounter terrain.",
		"Encounter":"The encounter supplies the combatants. Party sets campaign state.",
		"Simulate":"Automated offensive planner. The encounter supplies combatants. Unfinished runs are unresolved. Only human playtests can establish player difficulty."
	}[mode]
	advanced.text = "Advanced settings" + (" · %d changed" % changed.size() if changed else "")
	advanced.tooltip_text = ", ".join(changed)

func request_for(mode: String) -> Dictionary:
	var data := config()
	var allowed := relevant(mode)
	for key in fields:
		if key not in allowed:
			data[key] = initial[key] if key in ["seed","phase","runs","limit","caster","target"] else ""
	data.mode = mode
	return data

func _init(plugin):
	host = plugin

func here(path,p):
	at_map = path
	start_at = [p.x,p.y]
	EditorInterface.set_main_screen_editor("Truth Studio")
	panel()

func field(key,title,value):
	var row = host.box(host.body)
	var caption = host.label(row,title)
	caption.custom_minimum_size.x = 205*EditorInterface.get_editor_scale()
	fields[key] = host.input(row,title,str(value))

func panel():
	var path: String = at_map if at_map else host.selected
	var kind: String = host.catalog.files.get(path,"")
	host.page("Playtest   /   isolated working copy")
	var body = host.body
	host.label(body,"Save edits first. Playtests use saved files and separate user data. F6 reports, F7 saves an exploration checkpoint, F8 restores, F9 inspects, F10 restarts.",false,true)
	fields.clear()
	var start: String = {"skills":"Skill","enemies":"Skill","encounters":"Encounter","dialogue":"Dialogue"}.get(kind,"Explore")
	host.label(body,"What are you testing?",true)
	mode_picker = host.options(body,MODES,start)
	explanation = host.label(body,"",false,true)
	var row = host.box(body)
	var presets: Dictionary = host.catalog.local.get("presets",{})
	var list = host.options(row,["Saved setups…"]+presets.keys())
	var name = host.input(row,"Preset name")
	host.button(row,"Save setup locally",func():
		if name.text.strip_edges():
			presets[name.text] = config()
			presets[name.text]["mode"] = mode_picker.text
			host.catalog.local.presets = presets
			host.catalog.save()
			list.clear()
			list.add_item("Saved setups…")
			for key in presets:
				list.add_item(key))
	list.item_selected.connect(func(i):
		if i:
			name.text = list.text
			var preset: Dictionary = presets[list.text]
			if preset.get("mode") in MODES:
				mode_picker.select(MODES.find(preset.mode))
			for key in fields:
				fields[key].text = str(preset.get(key,initial[key]))
			update_form())
	field("map","Map",path if kind == "maps" and path.ends_with(".tscn") else "res://maps/crossroads_explore.tscn")
	field("at","Tile x,y",("%d,%d" % start_at) if start_at.size() == 2 else "")
	field("party","Party · leader first","cyrus,alithia,enfina,prometheus")
	field("level","Party level","1")
	field("time","Hour · blank for default","")
	field("weather","Weather key","")
	field("flags","True flags","")
	field("quest","Begin quests",path.get_file().get_basename() if kind == "quests" else "")
	field("clues","Clues","")
	field("items","Leader inventory","")
	field("equipment","Party stash","")
	field("spells","Leader prepared spells","")
	field("talk","Dialogue",path if kind == "dialogue" else "")
	field("title","Section",start_title)
	field("fight","Encounter",path if kind == "encounters" else "res://data/encounters/encounter_02_sappers.tres")
	field("skill","Trial skill key",path.get_file().get_basename() if kind == "skills" else "")
	field("caster","Caster key","cyrus")
	field("target","Opponent key",path.get_file().get_basename() if kind == "enemies" else "ranger")
	field("omit","Omit spawn keys","")
	field("surprise","Surprised keys","")
	field("phase","Boss phase index · 0 initial","0")
	field("seed","First combat seed","1")
	field("spawn","Caster tile x,y","")
	field("aim","Target tile x,y","")
	field("runs","Simulation runs","1")
	field("limit","Max player turns","30")
	start_title = ""
	at_map = ""
	start_at.clear()
	initial = config()
	advanced = CheckBox.new()
	body.add_child(advanced)
	body.move_child(advanced,fields["map"].get_parent().get_index())
	var actions = host.flow(body)
	run_button = host.button(actions,"Launch",func(): play(mode_picker.text))
	host.button(actions,"Open reports",func(): OS.shell_open(ProjectSettings.globalize_path("res://.godot")))
	mode_picker.item_selected.connect(update_form)
	advanced.toggled.connect(update_form)
	for field_ui in fields.values():
		field_ui.text_changed.connect(update_form)
	update_form()
	host.label(body,"Automated suites   /   tests/run.sh",true)
	var tests_row = host.box(body)
	var names = host.input(tests_row,"Suite names separated by spaces",related(kind))
	host.button(tests_row,"Run listed",func(): tests(names.text))
	host.button(tests_row,"All",func(): tests(""))
	host.button(tests_row,"Retry failed",func():
		if not last_failures.is_empty():
			tests(" ".join(last_failures)))
	host.button(tests_row,"Show report",read_report)
	report = TextEdit.new()
	report.custom_minimum_size.y = 260
	report.editable = false
	body.add_child(report)
	read_report()

func related(kind):
	match kind:
		"skills","passives": return "skills skillkeys passive everycast"
		"maps","tilesets": return "explore sneak openly heights depth stages mapchange routines scenes"
		"dialogue","quests","clues": return "quests flags sweep"
		"encounters","enemies","characters": return "ai fightcards danger sweep"
		"objects": return "rottenfruit glutton erysichthon"
		_: return "studio"

func config() -> Dictionary:
	var data := {}
	for key in fields:
		data[key] = fields[key].text.strip_edges()
	return data

func play(mode):
	var data: Dictionary = request_for(mode)
	var keys := ["map"] if mode in ["Explore","Scout","Ambush preview","Dialogue"] else ["fight"]
	if mode == "Dialogue":
		keys.append("talk")
	for key in keys:
		var ext: String = {"map":"tscn","talk":"dialogue","fight":"tres"}[key]
		if not data[key].begins_with("res://") or data[key].simplify_path() != data[key] or not FileAccess.file_exists(data[key]) or data[key].get_extension() != ext:
			host.say("Check " + key + " path.")
			return
	if mode != "Skill":
		var members: PackedStringArray = data.party.split(",",false)
		if members.is_empty() or not Array(members).all(func(member): return host.catalog.keys.has("creatures/"+member.strip_edges())):
			host.say("Check each party key.")
			return
	if data.time and (not data.time.is_valid_int() or int(data.time) not in range(24)):
		host.say("Use an hour from 0 to 23, or leave blank.")
		return
	if not data.phase.is_valid_int() or int(data.phase) < 0 or not data.seed.is_valid_int():
		host.say("Check the phase index and seed.")
		return
	if not data.level.is_valid_int() or int(data.level) not in range(1,65) or not data.runs.is_valid_int() or not data.limit.is_valid_int() or int(data.runs) < 1 or int(data.limit) < 1:
		host.say("Check level, runs and turn limit.")
		return
	for field_name in ["at","spawn","aim"]:
		var coords: String = data[field_name]
		if coords and (coords.split(",").size() != 2 or not coords.get_slice(",",0).strip_edges().is_valid_int() or not coords.get_slice(",",1).strip_edges().is_valid_int()):
			host.say("Enter tile x,y or leave blank.")
			return
	if mode == "Skill":
		if not host.catalog.keys.has("skills/"+data.skill) or not host.catalog.keys.has("creatures/"+data.caster) or not host.catalog.keys.has("creatures/"+data.target):
			host.say("Choose a known skill, caster and opponent first.")
			return
	launch(data,["play"])

func tests(names: String):
	var args := ["tests"]
	var available := FileAccess.get_file_as_string("res://tests/suites.txt").split("\n")
	for key in names.split(" ",false):
		if not key.is_valid_identifier() or key not in available and key != "studio":
			host.say("Unknown suite · " + key)
			return
		args.append(key)
	launch({},args)

func launch(data,args):
	if pid > 0 and OS.is_process_running(pid):
		host.say("A studio run is still active.")
		return
	var bash := "bash"
	var binary := OS.get_executable_path()
	if OS.get_name() == "Windows":
		bash = OS.get_environment("ProgramFiles").path_join("Git/bin/bash.exe")
		if not binary.ends_with("_console.exe"):
			binary = binary.get_basename()+"_console.exe"
		if not FileAccess.file_exists(bash) or not FileAccess.file_exists(binary):
			host.say("Install Git Bash and place the Godot console executable beside the editor.")
			return
	if host.catalog.write(REQUEST,JSON.stringify(data)) != OK:
		host.say("Could not write the scratch setup.")
		return
	var parameters := PackedStringArray([ProjectSettings.globalize_path("res://addons/truth_studio/run.sh"),binary])
	parameters.append_array(PackedStringArray(args))
	pid = OS.create_process(bash,parameters)
	host.say("Starting isolated copy · see Playtest for progress." if pid > 0 else "Could not start Git Bash.")

func tick():
	if pid <= 0:
		return
	var now := Time.get_ticks_msec()
	if now < timer:
		return
	timer = now+1500
	if not OS.is_process_running(pid):
		pid = -1
		host.say("Studio run ended · inspect the report.")
	read_report()

func read_report():
	if FileAccess.file_exists(COVERAGE):
		var raw := FileAccess.get_file_as_string(COVERAGE)
		var data = JSON.parse_string(raw) if last_coverage != raw else null
		if data is Dictionary:
			last_coverage = raw
			var coverage = host.catalog.local.get("coverage",{})
			for file in data:
				var seen: Array = coverage.get(file,[])
				for line in data[file]:
					if not line in seen:
						seen.append(line)
				coverage[file] = seen
			host.catalog.local.coverage = coverage
			host.catalog.save()
	if not FileAccess.file_exists(LOG):
		return
	var text := FileAccess.get_file_as_string(LOG)
	last_failures.clear()
	for line in text.split("\n"):
		if " : exit=" in line and ("exit=0 FAILURES: 0 (FAIL lines: 0)" not in line or "SCRIPT ERRORS:" in line):
			last_failures.append(line.get_slice(" ",0))
	if is_instance_valid(report) and report.is_inside_tree():
		report.text = text.right(24000)
		report.scroll_vertical = report.get_line_count()
