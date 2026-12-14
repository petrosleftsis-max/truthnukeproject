@tool
extends RefCounted
## PROPOSAL labels, presentation, review workflow and static link suggestions.
## Narrative sources are read-only here. Insertions go through the clipboard.
var host
const LEDGER = "res://docs/design_status_ledger.csv"
const WORDING = "res://docs/wording_2026-12-10.md"

func _init(plugin):
	host = plugin

static func sections(text: String) -> Dictionary:
	var nodes := {}
	var active := ""
	var ln := 0
	for raw in text.split("\n"):
		ln += 1
		var line := raw.strip_edges()
		if line.begins_with("~ "):
			active = line.substr(2).strip_edges()
			nodes[active] = {"line":ln,"links":[],"lines":[]}
		elif active != "" and line != "" and not line.begins_with("#"):
			nodes[active].lines.append([ln,raw])
			if "=>" in line:
				var to := line.split("=>")[-1].strip_edges().get_slice(" ",0)
				if to != "" and to != "END" and not to in nodes[active].links:
					nodes[active].links.append(to)
	return nodes

func graph(nodes: Dictionary,callback: Callable):
	var graph_view := GraphEdit.new()
	graph_view.custom_minimum_size = Vector2(260,340)
	graph_view.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	graph_view.show_grid = false
	graph_view.minimap_enabled = false
	host.body.add_child(graph_view)
	var keys := nodes.keys()
	for i in keys.size():
		var key = keys[i]
		var card := GraphNode.new()
		card.name = "Card%d" % i
		card.title = str(key).left(32)
		card.position_offset = Vector2(25 + i%3*255,30+i/3*145)
		graph_view.add_child(card)
		host.button(card,"Inspect · "+str(nodes[key].line),callback.bind(key))
		card.set_slot(0,true,0,Color.GOLD,true,0,Color.SKY_BLUE)
	for i in keys.size():
		for to in nodes[keys[i]].links:
			if nodes.has(to):
				graph_view.connect_node("Card%d" % i,0,"Card%d" % keys.find(to),0)
			else:
				host.label(host.body,"Check destination · %s → %s" % [keys[i],to],true,true)

func dialogue(path):
	var nodes := sections(FileAccess.get_file_as_string(path))
	host.label(host.body,"Sections and explicit jumps · inspect conditional routes in the source.",false,true)
	var details := VBoxContainer.new()
	var inspect = func(key):
		host.clear(details)
		host.label(details,str(key),true)
		host.button(details,"Play from this section",func(): host.lab.start_title = key;host.lab.panel())
		var visits: Array = host.catalog.local.get("coverage",{}).get(path,[])
		for line in nodes[key].lines:
			var visited := false
			for words in visits:
				if words != "" and words in line[1]:
					visited = true
			host.label(details,("%d   " % line[0]) + ("✓ " if visited else "")+line[1],false,true)
	graph(nodes,inspect)
	host.body.add_child(details)
	if nodes.size():
		inspect.call(nodes.keys()[0])
	snippets()
	host.reference_rows(path)

func snippets():
	host.label(host.body,"Insert a command · copy into Dialogue Manager",true,true)
	var row = host.box(host.body)
	var commands := {"Set flag":'do Campaign.set_flag("%s")',"Check flag":'if Campaign.flag("%s")',"Give item":'do Campaign.give_item("%s", "%s")',"Check item":'if Campaign.party_carries("%s")',"Find clue":'do Campaign.find_clue("%s")',"Begin quest":'do Campaign.begin_quest("%s")',"End quest":'do Campaign.end_quest("%s", "%s")',"Move actor":'do Actors.walk("%s", "%s")',"Speaker":'%s: ',"Jump":'=> %s'}
	var kind = host.options(row,commands.keys())
	var one = host.input(row,"Key or speaker")
	var two = host.input(row,"Second key")
	host.button(row,"Copy",func():
		var pattern: String = commands[kind.text]
		var values := [one.text,two.text] if pattern.count("%s")==2 else [one.text]
		if not values.all(func(s): return s.is_valid_identifier()):
			host.say("Use identifiers for all required fields.")
			return
		DisplayServer.clipboard_set(pattern % values)
		host.say(pattern % values))

func overview():
	host.page("Story and world")
	var row = host.box(host.body)
	host.button(row,"Quest timeline",timeline)
	host.button(row,"World links",world)
	host.button(row,"Conversations",host.browse.bind("dialogue"))
	host.button(row,"Quest tests",func(): host.lab.tests("quests sweep"))
	snippets()
	host.label(host.body,"Flag references · static candidates",true,true)
	var find = host.input(host.body,"Search flag")
	var list := ItemList.new()
	list.custom_minimum_size.y = 220
	host.body.add_child(list)
	var details = host.box(host.body,true)
	var update = func(q):
		list.clear()
		var flags: Array = host.catalog.flags.keys()
		flags.sort()
		for flag in flags:
			if q.to_lower() in flag.to_lower():
				list.add_item(flag)
	find.text_changed.connect(update)
	update.call("")
	list.item_selected.connect(func(i):
		host.clear(details)
		var flag := list.get_item_text(i)
		for group in ["setters","readers"]:
			host.label(details,group.capitalize(),true)
			for item in host.catalog.flags[flag][group]:
				host.link(details,item[0],item[0]+"  ·  "+str(item[1])))

func world():
	host.page("Map references   /   literal scene links")
	var nodes := {}
	for p in host.catalog.files:
		if p.begins_with("res://maps/") and p.ends_with(".tscn"):
			var links := []
			for target in host.catalog.dependencies(p):
				if target.begins_with("res://maps/") and target.ends_with(".tscn"):
					links.append(target)
			nodes[p] = {"links":links,"line":links.size()}
	graph(nodes,host.select)

func timeline():
	host.page("Quest timeline   /   chapter order")
	var rows := []
	for p in host.catalog.files:
		if p.begins_with("res://data/quests/") and p.ends_with(".tres"):
			var q = load(p)
			if q is QuestDefinition:
				rows.append([q.chapter,p,q.title,q.part_of])
	rows.sort_custom(func(a,b): return a[0]<b[0])
	for row in rows:
		host.link(host.body,row[1],"%d   ·   %s   %s" % [row[0],row[2],row[3]])

func quest(value):
	var body = host.body
	host.label(body,value.title + "   /   " + value.written_by,true,true)
	host.label(body,value.text,false,true)
	var nodes := {"Start":{"links":[],"line":value.chapter,"data":value}}
	var previous := "Start"
	var count := 0
	for step in value.steps:
		if step:
			count += 1
			var key := "%d · %s" % [count,step.called]
			nodes[key] = {"links":[],"line":count,"data":step}
			nodes[previous if value.in_order else "Start"].links.append(key)
			previous = key
	for ending in value.endings:
		if ending:
			var key := "End · "+str(ending.called)
			nodes[key] = {"links":[],"line":ending.called,"data":ending}
			nodes[previous if value.in_order else "Start"].links.append(key)
	host.label(body,"Authored order and possible endings · scripts can branch differently.",false,true)
	graph(nodes,func(key): EditorInterface.edit_resource(nodes[key].data))
	for step in value.steps:
		if step:
			host.label(body,step.called+"  ·  "+step.place,true,true)
			host.label(body,step.text+"\n✓ "+step.done_text,false,true)
			if step.map:
				host.link(body,step.map,step.map+"   "+str(step.tile))
	for ending in value.endings:
		if ending:
			host.label(body,ending.called+"   ·   "+ending.text,false,true)
	var row = host.box(body)
	host.button(row,"Add step",host.workshop.edit_array.bind(value,"steps",-1,"step"))
	host.button(row,"Add ending",host.workshop.edit_array.bind(value,"endings",-1,"ending"))
	host.button(row,"Inspect quest",EditorInterface.edit_resource.bind(value))

func review():
	host.page("Design decisions and wording")
	var source = host.options(host.body,["Design ledger","Wording","Artist delivery","Changed files"])
	var query = host.input(host.body,"Search decision, proposal, status or asset")
	var list := ItemList.new()
	list.custom_minimum_size.y = 275
	host.body.add_child(list)
	var details = host.box(host.body,true)
	var rows := []
	var update = func(q):
		list.clear()
		for entry in rows:
			if q.to_lower() in str(entry).to_lower():
				var id := list.add_item(str(entry[0]).left(160))
				list.set_item_metadata(id,entry)
	var reload = func(i):
		rows.clear()
		host.clear(details)
		if i == 0:
			var file := FileAccess.open(LEDGER,FileAccess.READ)
			var header := file.get_csv_line()
			while not file.eof_reached():
				var line := file.get_csv_line()
				if line.size() != header.size():
					continue
				var parts := PackedStringArray()
				for j in header.size():
					parts.append(header[j] + "   ·   " + line[j])
				rows.push_front([line[0]+"   ·   "+line[2],"\n".join(parts)])
		elif i == 1:
			for line in FileAccess.get_file_as_string(WORDING).split("\n"):
				if "Yours:" in line:
					var decision: Dictionary = host.catalog.local.get("review",{}).get(line,{})
					rows.append([decision.get("status","Pending")+"   "+line,line])
		elif i == 2:
			for line in FileAccess.get_file_as_string("res://docs/art_slots.md").split("\n"):
				if line.strip_edges():
					rows.append([line,line])
			for path in host.catalog.files:
				if host.catalog.files[path] == "art":
					rows.append([host.catalog.local.get("status",{}).get(path,"Unclassified")+"   "+path,path])
		else:
			var output := []
			if OS.execute("git",["-C",ProjectSettings.globalize_path("res://"),"status","--short"],output) == 0:
				for line in "\n".join(output).split("\n",false):
					rows.append([line,line])
			host.label(details,"Working tree only · review mechanics and balance in the diff.",false,true)
		update.call(query.text)
	query.text_changed.connect(update)
	source.item_selected.connect(reload)
	list.item_selected.connect(func(i):
		host.clear(details)
		var text: String = list.get_item_metadata(i)[1]
		host.label(details,text,false,true)
		if source.selected == 2 and text.begins_with("res://"):
			host.link(details,text)
		if source.selected == 1:
			var decisions: Dictionary = host.catalog.local.get("review",{})
			var field = host.input(details,"Your proposed version",decisions.get(text,{}).get("text",""))
			for state in ["Approve","Revise","Pending"]:
				host.button(details,state+" locally",func():
					decisions[text] = {"status":state,"text":field.text}
					host.catalog.local.review = decisions
					host.catalog.save()
					reload.call(1))
			host.button(details,"Copy review",func(): DisplayServer.clipboard_set(text+"\n"+field.text)))
	reload.call(0)
