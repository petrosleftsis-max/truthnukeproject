@tool
extends RefCounted
## PROPOSAL labels and review steps. A migration is a single Git patch, checked
## against the original working files before applying. No staging, no commits.
## Do not guess dynamic strings or touch designer wording, scripts or scenes.
var host
var plan := {}
var details: TextEdit
var action: Button
var checks: CheckBox
var old_path := ""
var new_path := ""
var patch_path := "res://.godot/truth_rename.patch"
var affected := []

func _init(plugin):
	host = plugin

func panel(path: String):
	old_path = path
	host.page("Rename   /   "+path.get_file())
	host.label(host.body,"A filename is a database key. Existing saves and dynamic references may use it. Close edited resources before continuing. Only clean, tracked data resources with literal references are eligible.",false,true)
	var field = host.input(host.body,"New key",path.get_file().get_basename())
	host.button(host.body,"Review exact changes",func(): preview(field.text.strip_edges()))
	details = TextEdit.new()
	details.editable = false
	details.custom_minimum_size.y = 320
	host.body.add_child(details)
	checks = CheckBox.new()
	checks.text = "I reviewed every match and checked save compatibility."
	host.body.add_child(checks)
	action = host.button(host.body,"Apply reviewed patch",apply_plan)
	action.disabled = true
	field.text_changed.connect(func(_s): action.disabled = true;checks.button_pressed=false)
	host.button(host.body,"Open patch folder",func(): OS.shell_open(ProjectSettings.globalize_path("res://.godot")))

func git(args: Array) -> Array:
	var result := []
	var code := OS.execute("git",PackedStringArray(["-C",ProjectSettings.globalize_path("res://")]+args),result,true)
	return [code,"\n".join(result).strip_edges()]

func eligible(path: String) -> bool:
	return path.begins_with("res://data/") and path.ends_with(".tres") and path.simplify_path() == path and not host.catalog.locked(path) and not " " in path and not "\\" in path and path.trim_prefix("res://").replace("/","_").replace(".","_").is_valid_identifier()

func clean(path: String) -> bool:
	var relative := path.trim_prefix("res://")
	var tracked := git(["ls-files","--error-unmatch","--",relative])
	var dirty := git(["status","--porcelain","--",relative])
	return tracked[0] == 0 and dirty[0] == 0 and dirty[1] == ""

static func file_diff(path: String,old: String,next: String,create: bool,remove: bool) -> String:
	var name := path.trim_prefix("res://")
	var before := old.trim_suffix("\n").split("\n")
	var after := next.trim_suffix("\n").split("\n")
	var lines := PackedStringArray(["diff --git a/"+name+" b/"+name])
	if create:
		lines.append("new file mode 100644")
	if remove:
		lines.append("deleted file mode 100644")
	lines.append("--- "+("/dev/null" if create else "a/"+name))
	lines.append("+++ "+("/dev/null" if remove else "b/"+name))
	lines.append("@@ -%s +%s @@" % ["0,0" if create else "1,"+str(before.size()),"0,0" if remove else "1,"+str(after.size())])
	if not create:
		for line in before:
			lines.append("-"+line)
	if not remove:
		for line in after:
			lines.append("+"+line)
	return "\n".join(lines)+"\n"

func preview(key: String):
	action.disabled = true
	checks.button_pressed = false
	plan.clear()
	host.catalog.read_preferences()
	host.catalog.scan()
	if not eligible(old_path) or not key.is_valid_identifier() or key != key.to_lower() or not clean(old_path):
		details.text = "Use an unprotected, tracked, clean data resource and a lowercase identifier."
		return
	new_path = old_path.get_base_dir().path_join(key+".tres")
	var problem: String = host.catalog.safe_new(new_path)
	if problem:
		details.text = problem
		return
	var old := old_path.get_file().get_basename()
	var diff := ""
	var warnings := PackedStringArray()
	var changes := PackedStringArray()
	affected = [old_path]
	var src := FileAccess.get_file_as_string(old_path)
	if not src.ends_with("\n") or "\r" in src:
		details.text = "Check file line endings first."
		return
	diff += file_diff(old_path,src,"",false,true)
	diff += file_diff(new_path,"",src,true,false)
	changes.append(old_path+" → "+new_path)
	for p in host.catalog.files:
		if p.get_extension() not in ["tres","tscn","gd","dialogue"]:
			continue
		var text := FileAccess.get_file_as_string(p)
		if not (old_path in text or '"'+old+'"' in text or "'"+old+"'" in text):
			continue
		if p == old_path or not eligible(p) or "\r" in text or not text.ends_with("\n") or not clean(p):
			warnings.append("Review separately · "+p)
			continue
		var next := text.replace('"'+old_path+'"','"'+new_path+'"').replace('"'+old+'"','"'+key+'"')
		if "'"+old+"'" in text or old_path in next:
			warnings.append("Unresolved reference · "+p)
			continue
		var a := text.split("\n")
		var b := next.split("\n")
		for i in a.size():
			if a[i] != b[i]:
				changes.append("%s:%d\n− %s\n+ %s" % [p,i+1,a[i],b[i]])
		diff += file_diff(p,text,next,false,false)
		affected.append(p)
	details.text = "\n".join(warnings)+"\n"+"\n".join(changes)
	if not warnings.is_empty():
		details.text += "\nBlocked until all references can be reconciled."
		return
	if host.catalog.write(patch_path,diff) != OK:
		return
	plan = {"hash":FileAccess.get_sha256(patch_path),"key":key}
	var check := git(["apply","--check",ProjectSettings.globalize_path(patch_path)])
	action.disabled = check[0] != 0
	if action.disabled:
		details.text += "\n"+check[1]

func apply_plan():
	host.catalog.read_preferences()
	if not checks.button_pressed or plan.is_empty() or plan.hash != FileAccess.get_sha256(patch_path):
		host.say("Review this exact change first.")
		return
	# Repeat the scan to catch new references, including newly created files.
	var reviewed_hash: String = plan.hash
	preview(plan.key)
	if action.disabled or plan.get("hash","") != reviewed_hash:
		action.disabled = true
		host.say("Changed since review. Preview again.")
		return
	action.disabled = true
	for p in affected:
		if not eligible(p) or not clean(p):
			host.say("Changed or protected since preview · "+p)
			return
	if host.catalog.safe_new(new_path) != "":
		host.say("Destination unavailable.")
		return
	var result := git(["apply",ProjectSettings.globalize_path(patch_path)])
	if result[0] != 0:
		details.text += "\n"+result[1]
		return
	EditorInterface.get_resource_filesystem().scan()
	host.selected = new_path
	host.say("Applied locally. Refresh after the editor rescans. Running validation.")
	host.lab.tests("skillkeys sweep")
