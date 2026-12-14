@tool
extends RefCounted
## Editor-only index. PROPOSAL labels, search order, thresholds and diagnostics.
## Never instantiate content during indexing. Filename keys can also be strings.
const PROTECTION = "res://docs/designer_protected.json"
const SETTINGS = "res://.godot/truth_studio.json"
const TEXT = ["tres","tscn","gd","dialogue","md","csv","json"]
const IMAGES = ["png","svg","jpg","jpeg","webp"]
const SOUND = ["ogg","wav","mp3"]
const STATUS = ["Draft","Planned","Implemented","Needs testing","Needs artwork","Needs wording","Needs balancing","Approved","Retired"]
var files := {}
var protected := []
var local := {}
var problems := []
var names := {}
var indexed := {}
var refs := {}
var words := {}
var flags := {}
var keys := {}
var _tokens := RegEx.new()
var _quoted := RegEx.new()
var _flag := RegEx.new()
var _roll := RegEx.new()

func _init():
	_tokens.compile("[a-z0-9_]+")
	_flag.compile('\\b(set_flag|clear_flag|flag|flag_value|\\w+_flag|\\w+_sets_flag)\\s*(?:\\(|=)\\s*&?["\u0027]([^"\u0027]+)["\u0027]')
	_roll.compile('(?<![.\\w])(randf|randi|randf_range|randi_range|randomize|pick_random|shuffle)\\(')
	_quoted.compile("[\"']([^\"'\\n]+)[\"']")
	read_preferences()

func read_preferences():
	local = {}
	if FileAccess.file_exists(SETTINGS):
		var parsed = JSON.parse_string(FileAccess.get_file_as_string(SETTINGS))
		if parsed is Dictionary:
			local = parsed
	protected = ["*"]
	if FileAccess.file_exists(PROTECTION):
		var listed = JSON.parse_string(FileAccess.get_file_as_string(PROTECTION))
		if listed is Array and listed.all(func(p): return p is String and p.begins_with("res://")):
			protected = listed

func save():
	return write(SETTINGS, JSON.stringify(local,"\t"))

func write(path: String, data: String) -> Error:
	if locked(path):
		return ERR_UNAUTHORIZED
	var stream := FileAccess.open(path,FileAccess.WRITE)
	if not stream:
		return FileAccess.get_open_error()
	stream.store_string(data.replace("\r","").strip_edges(false,true) + "\n")
	stream.flush()
	return stream.get_error()

# Artist files stay protected even if the optional per-file list is reset.
static func artist_file(path: String) -> bool:
	var clean := path.replace("\\","/").simplify_path().to_lower().get_slice("::",0).trim_suffix(".import")
	return clean == "res://art" or clean.begins_with("res://art/") or clean.get_extension() in IMAGES + ["gif","apng","avif","ico","bmp","tga","tif","tiff","exr","hdr","psd","psb","kra","ora","xcf","clip","procreate","aseprite","ase","ai","afdesign","afphoto","svgz","heic","jxl"]

func locked(path: String) -> bool:
	if "*" in protected or artist_file(path):
		return true
	var clean := path.simplify_path().to_lower()
	for item in protected:
		var key: String = item.to_lower()
		if clean == key or (key.ends_with("/") and clean.begins_with(key)):
			return true
	return false

func toggle_lock(path: String) -> Error:
	read_preferences()
	if artist_file(path) or "*" in protected or not path.begins_with("res://"):
		return ERR_INVALID_DATA
	if path in protected:
		protected.erase(path)
	else:
		protected.append(path)
	return write(PROTECTION,JSON.stringify(protected,"\t"))

func toggle(group: String, path: String):
	var items: Array = local.get(group,[])
	if path in items:
		items.erase(path)
	else:
		items.append(path)
	local[group] = items
	save()

func recent(path: String):
	var items: Array = local.get("recent",[])
	items.erase(path)
	items.push_front(path)
	local.recent = items.slice(0,30)
	save()

func scan():
	for table in [files,names,indexed,refs,words,flags,keys]:
		table.clear()
	problems.clear()
	_walk("res://")
	for path in files:
		if path.get_extension() in TEXT:
			_index(path)
	for path in protected:
		if not files.has(path):
			problems.append([path,"Protected entry missing or invalid"])
	for flag in flags:
		var record: Dictionary = flags[flag]
		if record.setters.is_empty() or record.readers.is_empty():
			problems.append([(record.setters + record.readers)[0][0],"Check one-sided flag · " + flag])

func _walk(dir: String):
	for folder in DirAccess.get_directories_at(dir):
		if folder.begins_with(".") or folder in ["addons","export","node_modules"]:
			continue
		var sub := dir.path_join(folder)
		var d := DirAccess.open(dir)
		if d and not d.is_link(folder):
			_walk(sub)
	for file in DirAccess.get_files_at(dir):
		var ext := file.get_extension().to_lower()
		if ext not in TEXT and ext not in IMAGES and ext not in SOUND:
			continue
		var path := dir.path_join(file)
		var cat := path.trim_prefix("res://").get_slice("/",0)
		if cat == "data":
			cat = path.get_slice("/",3)
		if ext in IMAGES:
			cat = "art"
		elif ext in SOUND:
			cat = "audio"
		elif ext == "gd":
			cat = "tests" if cat == "tests" else "scripts"
		var key := file.get_basename()
		files[path] = cat
		names[path] = key
		if ext in IMAGES + SOUND and not FileAccess.file_exists(path+".import"):
			problems.append([path,"Check asset import"])
		if ext == "tres" and cat in ["skills","characters","enemies","objects","items","equipment","quests","passives","conditions","stores","looks","subclasses","factions"]:
			var identity := ("creatures" if cat in ["enemies","characters","objects"] else cat) + "/" + key
			if keys.has(identity):
				problems.append([path,"Duplicate key · " + keys[identity]])
			keys[identity] = path

func _index(path: String):
	var src := FileAccess.get_file_as_string(path)
	var ext := path.get_extension()
	if ext in ["gd","tscn","tres","dialogue"]:
		var f := FileAccess.open(path,FileAccess.READ)
		if f and f.get_buffer(3) == PackedByteArray([239,187,191]):
			problems.append([path,"UTF-8 BOM"])
		if "\r" in src:
			problems.append([path,"CR line endings"])
		if ext == "gd" and not path.begins_with("res://tests/") and not FileAccess.file_exists(path + ".uid"):
			problems.append([path,"Missing script UID"])
	if ext in ["md","csv","json"]:
		return
	var ln := 0
	var seen := {}
	for line in src.split("\n"):
		ln += 1
		if line.length() > 4096 or line.strip_edges().begins_with("#"):
			continue
		if "flag" in line and not path.begins_with("res://tests/"):
			for match_flag in _flag.search_all(line):
				var op: String = match_flag.get_string(1)
				var flag: String = match_flag.get_string(2)
				var rec: Dictionary = flags.get(flag,{"setters":[],"readers":[]})
				var setter := op in ["set_flag","clear_flag","sets_flag","item_sets_flag","route_known_flag","picked_flag","passed_flag","overheard_flag","planted_flag","solved_flag","completed_flag","ghost_flag","taken_flag","fled_flag"]
				rec["setters" if setter else "readers"].append([path,ln])
				flags[flag] = rec
		if path.begins_with("res://combat/") and ext == "gd" and _roll.search(line):
			problems.append([path,"Check RNG source · line "+str(ln)])
		if ext == "dialogue":
			if line.length() > 340:
				problems.append([path,"Long dialogue line " + str(ln)])
			for word in _tokens.search_all(line.to_lower()):
				seen[word.get_string()] = true
		if "flag" in line or "res://" in line or '"' in line:
			for m in _quoted.search_all(line):
				var token: String = m.get_string(1)
				if token.begins_with("res://") and token.get_extension() in TEXT + IMAGES + SOUND and "%" not in token and not FileAccess.file_exists(token) and ext in ["tscn","tres"]:
					problems.append([path,"Missing · " + token])
				if token.length() < 2 or token.length() > 200:
					continue
				if not refs.has(token):
					refs[token] = {}
				if not refs[token].has(path):
					refs[token][path] = ln
	for word in seen:
		if not words.has(word):
			words[word] = {}
		words[word][path] = true
	indexed[path] = true

func uses(path: String) -> Dictionary:
	var users: Dictionary = refs.get(path,{}).duplicate()
	if path.get_extension() == "tres":
		users.merge(refs.get(names.get(path,""),{}))
	users.erase(path)
	return users

func dependencies(path: String) -> Array:
	var result := []
	for p in files:
		if refs.get(p,{}).has(path) or (p.ends_with(".tres") and refs.get(names[p],{}).has(path)):
			result.append(p)
	return result

func search(query: String, category := "All") -> Array:
	var q := query.strip_edges().to_lower()
	var found := []
	var extra := []
	var filter: Array = local.get(category,[])
	var terms := Array(q.split(" ",false))
	var matches: Dictionary = refs.get(q,{})
	for path in files:
		if category == "Protected":
			if not locked(path):
				continue
		elif category == "Unreferenced":
			if path.get_extension() not in IMAGES + SOUND + ["tres","dialogue"] or not uses(path).is_empty():
				continue
		elif category.begins_with("Status · "):
			if local.get("status",{}).get(path,"") != category.trim_prefix("Status · "):
				continue
		elif category != "All" and category != files[path] and path not in filter:
			continue
		var low: String = path.to_lower()
		if terms.all(func(term): return term in low):
			found.append(path)
		elif matches.has(path) or terms.all(func(term): return words.get(term,{}).has(path)):
			extra.append(path)
	found.sort()
	if category == "recent":
		found.sort_custom(func(a,b): return filter.find(a) < filter.find(b))
	return found + extra

func safe_new(path: String) -> String:
	read_preferences()
	if not path.begins_with("res://") or path.simplify_path() != path or "\\" in path or "/." in path or not path.get_file().get_basename().is_valid_identifier():
		return "Use a project path with a unique identifier."
	if locked(path) or FileAccess.file_exists(path):
		return "Protected or already exists · " + path
	if path.ends_with(".tres"):
		for key in keys:
			if key.get_file().to_lower() == path.get_file().get_basename().to_lower():
				return "Check for a duplicate key · " + keys[key]
	return ""

func report(path: String) -> String:
	var rows := PackedStringArray()
	for issue in problems:
		if issue[0] == path:
			rows.append(issue[1])
	for other in uses(path):
		rows.append("← %s  ·  line %d" % [other,uses(path)[other]])
	for other in dependencies(path):
		rows.append("→ " + other)
	return "\n".join(rows)
