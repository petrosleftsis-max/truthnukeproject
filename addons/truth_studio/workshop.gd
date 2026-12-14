@tool
extends RefCounted
## PROPOSAL editor labels, initial display settings and scratch file names.
## Writes only new files. Game definitions stay the original script types.
const KINDS = ["Map","Skill","Creature","Object","Passive","Encounter","Quest","Dialogue","Condition","Item","Equipment"]
const FOLDERS = ["maps","data/skills/common","data/enemies","data/objects","data/passives","data/encounters","data/quests","dialogue","data/conditions","data/items","data/equipment"]
const SCRIPTS = ["","SkillDefinition","CombatantDefinition","BattleObjectDefinition","PassiveDefinition","EncounterDefinition","QuestDefinition","","ConditionDefinition","ItemDefinition","EquipmentDefinition"]
var host
var draft: Resource
var draft_path := ""
var reference: Texture2D
var picture: Texture2D
var frame_rect := Rect2()
var anim: AnimatedSprite2D

func _init(plugin):
	host = plugin

func create(source := ""):
	host.page("Create independent copy" if source != "" else "New content")
	var body = host.body
	if source != "":
		host.label(body,"Source · " + source,false,true)
		if source.get_extension() not in ["tres","dialogue","tscn"]:
			host.label(body,"For art, select an image and use its import tools.")
			return
	var kind = host.options(body,KINDS)
	kind.visible = source == ""
	var dest = host.input(body,"New res:// path",source.get_basename()+"_copy."+source.get_extension() if source != "" else "res://maps/new_area.tscn")
	var extras = host.box(body,true)
	var shared := CheckBox.new()
	shared.text = "Generate exploration scene and shared terrain"
	shared.button_pressed = true
	extras.add_child(shared)
	var stealth := CheckBox.new()
	stealth.text = "Include StealthSetup linked to terrain"
	extras.add_child(stealth)
	var size = host.box(extras)
	host.label(size,"Planning rectangle in tiles · 0 leaves unbounded")
	var width = host.number(size,0,500,0)
	var height = host.number(size,0,500,0)
	var set_path = host.input(extras,"TileSet","res://maps/tilesets/terrain_tileset.tres")
	extras.visible = source == ""
	var patterns = host.options(body,["Blank skill","Single target","Area","Reaction","Spell","Outside combat","Tether","Projectile","Heal","Teleport","Summon"])
	patterns.visible = false
	var template = host.options(body,["Select a model…"])
	template.visible = false
	patterns.item_selected.connect(func(i):
		template.clear()
		template.add_item("Select a model…")
		template.visible = i > 0
		if i:
			for p in host.catalog.files:
				if host.catalog.files[p] != "skills" or not p.ends_with(".tres"):
					continue
				var text := FileAccess.get_file_as_string(p)
				var tokens := ["","","aoe_radius =","is_reactive = true","spell_slot_level =","outside_","tethered = true","projectile","heal","teleport","summon"]
				if (i == 1 and not "aoe_radius =" in text) or (i != 1 and tokens[i] in text.to_lower()):
					template.add_item(p))
	kind.item_selected.connect(func(i):
		dest.text = "res://" + FOLDERS[i] + "/new_" + KINDS[i].to_lower() + (".tscn" if i == 0 else (".dialogue" if i == 7 else ".tres"))
		extras.visible = i == 0
		patterns.visible = i == 1
		template.visible = i == 1 and patterns.selected > 0)
	host.label(body,"Copies keep external links shared. Local subresources stay inside the new file. Check inherited values and references before use. New content is never placed on an existing map.",false,true)
	host.button(body,"Create at new path",func():
		var path: String = dest.text.strip_edges()
		var problem: String = host.catalog.safe_new(path)
		if problem:
			host.say(problem)
			return
		var model: String = source
		if source == "" and kind.selected == 1 and patterns.selected:
			if template.selected <= 0:
				host.say("Choose a model to copy.")
				return
			model = template.text
		var err := ERR_INVALID_PARAMETER
		if not DirAccess.dir_exists_absolute(path.get_base_dir()):
			host.say("Use an existing project folder.")
			return
		if model != "":
			err = clone_file(model,path)
		elif kind.selected == 0 and path.ends_with(".tscn"):
			err = new_map(path,set_path.text,shared.button_pressed,stealth.button_pressed,Vector2i(width.value,height.value))
		elif kind.selected == 7 and path.ends_with(".dialogue"):
			err = host.catalog.write(path,"~ start\n=> END")
		elif path.ends_with(".tres") and SCRIPTS[kind.selected] != "":
			for info in ProjectSettings.get_global_class_list():
				if info.class == SCRIPTS[kind.selected]:
					err = host.catalog.write(path,'[gd_resource type="Resource" script_class="%s" format=3]\n\n[ext_resource type="Script" path="%s" id="1_script"]\n\n[resource]\nscript = ExtResource("1_script")' % [info.class,info.path])
					break
		finished(err,path))

func finished(err: int,path: String):
	if err == OK:
		EditorInterface.get_resource_filesystem().scan()
		host.say("Created " + path + " · Refresh after import")
	else:
		host.say("No completed file · " + error_string(err))

func clone_file(source: String,path: String) -> int:
	if source.get_extension() != path.get_extension() or not FileAccess.file_exists(source) or host.catalog.safe_new(path) != "":
		return ERR_INVALID_PARAMETER
	var text := FileAccess.get_file_as_string(source)
	if not source.ends_with(".dialogue"):
		var re := RegEx.new()
		re.compile(' uid="uid://[^"]+"')
		text = re.sub(text.get_slice("\n",0),"") + text.substr(text.find("\n"))
	return host.catalog.write(path,text)

func new_map(path: String,set_path: String,pair: bool,watched: bool,plan: Vector2i) -> int:
	if not ResourceLoader.exists(set_path) or not load(set_path) is TileSet or (watched and not pair):
		return ERR_INVALID_PARAMETER
	var terrain := path.get_basename()+"_terrain.tscn" if pair else path
	if host.catalog.safe_new(terrain) != "" or host.catalog.safe_new(path) != "":
		return ERR_ALREADY_EXISTS
	var root := Node2D.new()
	root.name = "Terrain"
	var map := TileMap.new()
	map.name = "TileMap"
	map.tile_set = load(set_path)
	root.add_child(map)
	map.owner = root
	if plan.x and plan.y:
		map.set_meta("studio_bounds",plan)
	var packed := PackedScene.new()
	var result := packed.pack(root)
	root.free()
	if result != OK:
		return result
	result = ResourceSaver.save(packed,terrain)
	if result != OK or not pair:
		return result
	var text := '[gd_scene format=3]\n\n[ext_resource type="PackedScene" path="%s" id="1_base"]\n[ext_resource type="Script" path="res://exploration/EntryPoint.gd" id="3_entry"]\n' % terrain
	if watched:
		text += '[ext_resource type="Script" path="res://exploration/StealthSetup.gd" id="2_watch"]\n'
	text += '\n[node name="Explore" instance=ExtResource("1_base")]\n\n[node name="EntryPoint" type="Marker2D" parent="."]\nscript = ExtResource("3_entry")\n'
	if watched:
		text += '\n[node name="StealthSetup" type="Node" parent="."]\nscript = ExtResource("2_watch")\nbattle_terrain = ExtResource("1_base")\n'
	return host.catalog.write(path,text)

func show(path: String):
	var value = load(path)
	var body = host.body
	if not value:
		host.say("Import this resource first.")
		return
	if value is AudioStream:
		host.label(body,"%.2f seconds" % value.get_length(),true)
		host.button(body,"Play",func(): host.player.volume_db = 0;host.player.stream = value;host.player.play())
		host.button(body,"Stop",host.player.stop)
		host.reference_rows(path)
		return
	if value is Texture2D:
		image_import(value)
		return
	if value is SpriteFrames:
		animation(value)
		return
	if value is TileSet:
		tileset(value)
		return
	if value is QuestDefinition:
		host.stories.quest(value)
	if value is SkillDefinition or value is PassiveDefinition or value is CombatantDefinition:
		host.label(body,str(value.name),true)
		if value.icon:
			image(body,value.icon,86)
	if value is SkillDefinition:
		skill(value)
	elif value is CombatantDefinition:
		actor(value)
	elif value is EncounterDefinition:
		encounter(value)
	if value.get_script():
		host.label(body,"Inspector sections",true)
		var bar := HFlowContainer.new()
		body.add_child(bar)
		var sections := {}
		for prop in value.get_property_list():
			if prop.usage & PROPERTY_USAGE_GROUP:
				sections[prop.name] = []
			elif prop.usage & PROPERTY_USAGE_SCRIPT_VARIABLE and prop.usage & PROPERTY_USAGE_EDITOR:
				if sections.is_empty():
					sections["General"] = []
				sections.values().back().append(prop.name)
		for title in sections:
			host.button(bar,title,fields.bind(value,sections[title],title))
		host.button(body,"Open full Inspector",host.open.bind(path))
		summary(body,value)

func summary(parent,value):
	var lines := PackedStringArray()
	for prop in value.get_property_list():
		if not (prop.usage & PROPERTY_USAGE_SCRIPT_VARIABLE and prop.usage & PROPERTY_USAGE_EDITOR):
			continue
		var v = value.get(prop.name)
		if v == null or str(v) in ["","[]","{}","false","0","0.0"]:
			continue
		lines.append(prop.name.capitalize()+"    "+describe(v))
	host.label(parent,"\n".join(lines),false,true)

func describe(value) -> String:
	if value is Resource:
		return value.resource_path.get_file() if value.resource_path else str(value.get_class())
	if value is Array:
		return ", ".join(value.map(describe))
	return str(value).left(600)

func fields(value,props,title):
	host.page(title + "   /   " + host.selected.get_file())
	host.button(host.body,"Back to overview",host.select.bind(host.selected))
	host.button(host.body,"Edit in Inspector",host.open.bind(host.selected))
	for key in props:
		host.label(host.body,key.capitalize(),true)
		host.label(host.body,describe(value.get(key)),false,true)
		var v = value.get(key)
		if v is Resource:
			host.button(host.body,"Inspect " + key,EditorInterface.edit_resource.bind(v))
		if v is Array:
			for item in v:
				if item is Resource:
					host.button(host.body,"Inspect " + describe(item),EditorInterface.edit_resource.bind(item))

static func skill_checks(value: SkillDefinition) -> Array:
	var warnings := []
	if value.name.strip_edges().is_empty():
		warnings.append("Missing display name")
	if not value.icon:
		warnings.append("Missing icon")
	if value.min_range < 0 or value.min_range > value.max_range:
		warnings.append("Check minimum and maximum range")
	if value.is_reactive and not value.reacts_when:
		warnings.append("Reaction without a trigger")
	var levels := {}
	for rank in value.ranks:
		if not rank:
			warnings.append("Empty rank")
			continue
		if levels.has(rank.level):
			warnings.append("Multiple ranks at level %d" % rank.level)
		if rank.level < value.required_level:
			warnings.append("Rank precedes skill availability at level %d" % rank.level)
		levels[rank.level] = true
	for effect in value.effects:
		if effect and effect.min_amount > effect.max_amount:
			warnings.append("Check effect amount bounds")
	return warnings

func skill(value):
	var body = host.body
	host.label(body,value.description,false,true)
	host.label(body,"Level %d   ·   %s   ·   range %d–%d   ·   %d%%   ·   area %d" % [value.required_level,"Secondary" if value.is_secondary else "Main",value.min_range,value.max_range,value.accuracy,value.aoe_radius])
	for issue in skill_checks(value):
		host.label(body,issue,true,true)
	host.label(body,"Open ground · move pointer to aim · blue reach / gold area")
	var preview := Control.new()
	preview.custom_minimum_size = Vector2(280,300)
	body.add_child(preview)
	preview.mouse_filter = Control.MOUSE_FILTER_PASS
	preview.gui_input.connect(func(event):
		if event is InputEventMouseMotion:
			preview.set_meta("mouse",event.position)
			preview.queue_redraw())
	preview.draw.connect(draw_skill.bind(preview,value))
	for rank in value.ranks:
		if rank:
			host.button(body,"Level %d   ·   %s" % [rank.level,rank.title],EditorInterface.edit_resource.bind(rank))
	if value.deals_damage:
		host.label(body,"Base hit · stat / weapon / defense · use Playtest for active effects",true,true)
		var bar = host.flow(body)
		host.label(bar,"Level")
		var level = host.number(bar,1,64,value.required_level)
		host.label(bar,"Stat")
		var stat = host.number(bar,0,999,Stats.main_stat_at(value.required_level))
		host.label(bar,"Weapon")
		var weapon = host.number(bar,0,999,Stats.WEAPON_BASE)
		host.label(bar,"Defense")
		var defense = host.number(bar,0,999,0)
		var amount = host.label(body,"",false,true)
		var update = func(_v):
			var base := Stats.base_damage(int(stat.value),int(weapon.value))
			var modifier := Combat.modifier_of({"level":int(level.value)},value)
			amount.text = "%.2f base × %.2f skill · %d after defense, before resistance and special rules" % [base,modifier,Stats.final_damage(base,modifier,int(defense.value))]
		level.value_changed.connect(func(v): stat.value = Stats.main_stat_at(int(v));update.call(v))
		for field in [stat,weapon,defense]:
			field.value_changed.connect(update)
		update.call(0)
	if value.is_reactive:
		host.label(body,value.describe_triggers(),false,true)
	host.label(body,"Effects · choose a block to inspect",true)
	for i in value.effects.size():
		var effect = value.effects[i]
		if effect:
			var row = host.box(body)
			host.button(row,"%d   %s" % [i+1,EffectDefinition.EffectType.keys()[effect.type].capitalize()],EditorInterface.edit_resource.bind(effect))
			host.button(row,"↑",edit_array.bind(value,"effects",i,"up"))
			host.button(row,"↓",edit_array.bind(value,"effects",i,"down"))
			host.button(row,"Duplicate",edit_array.bind(value,"effects",i,"copy"))
		else:
			host.label(body,"Empty effect",true)
	host.button(body,"Add effect",edit_array.bind(value,"effects",-1,"effect"))
	host.button(body,"Add rank",edit_array.bind(value,"ranks",-1,"rank"))
	host.button(body,"Try in isolation",host.lab.panel)

func edit_array(value,field,index,action):
	host.catalog.read_preferences()
	if host.catalog.locked(host.selected) or host.catalog.locked(value.resource_path.get_slice("::",0)):
		host.say("Protected")
		return
	var old: Array = value.get(field).duplicate()
	var list := old.duplicate()
	match action:
		"effect": list.append(EffectDefinition.new())
		"rank": list.append(SkillRank.new())
		"step": list.append(QuestStep.new())
		"ending": list.append(QuestEnding.new())
		"phase": list.append(BossPhase.new())
		"copy": list.insert(index+1,list[index].duplicate(true))
		_:
			var other: int = index + (-1 if action == "up" else 1)
			if other < 0 or other >= list.size():
				return
			list[other] = old[index]
			list[index] = old[other]
	var undo = host.get_undo_redo()
	undo.create_action("Edit " + field,UndoRedo.MERGE_DISABLE,value)
	undo.add_do_property(value,field,list)
	undo.add_undo_property(value,field,old)
	undo.add_do_method(value,"emit_changed")
	undo.add_undo_method(value,"emit_changed")
	undo.commit_action()
	EditorInterface.edit_resource(value)
	host.select(host.selected)
	host.say("In memory · save the parent resource in the Inspector, or Undo.")

func draw_skill(canvas: Control,value):
	var radius := clampi(value.max_range+value.aoe_radius+1,3,80)
	var step := minf(canvas.size.x,canvas.size.y)/(2*radius+1)
	var middle := canvas.size/2
	var aim := Vector2i(((Vector2(canvas.get_meta("mouse",middle+Vector2.RIGHT*step*value.max_range))-middle)/step).round())
	var square := Vector2.ONE*step
	for p in Combat.get_diamond_tiles(Vector2i.ZERO,clampi(value.max_range,0,80)):
		if absi(p.x)+absi(p.y) >= value.min_range:
			canvas.draw_rect(Rect2(middle+Vector2(p)*step-square*0.5,square*0.94),Color("325982"))
	var area: Array = []
	if absi(aim.x)+absi(aim.y) >= value.min_range and absi(aim.x)+absi(aim.y) <= value.max_range:
		var r := clampi(value.aoe_radius,0,80)
		match value.aoe_shape:
			SkillDefinition.AoEShape.LINE: area = Combat.get_line_tiles(Vector2i.ZERO,aim,r,value.aoe_width)
			SkillDefinition.AoEShape.CONE: area = Combat.get_cone_tiles(Vector2i.ZERO,aim,r)
			_: area = Combat.get_diamond_tiles(aim,r)
	for p in area:
		if absi(p.x)<=radius and absi(p.y)<=radius:
			canvas.draw_rect(Rect2(middle+Vector2(p)*step-square*0.5,square*0.94),Color.GOLDENROD)
	canvas.draw_circle(middle,step*0.38,Color.WHITE)

func actor(value):
	var body = host.body
	if value.sprite_frames:
		animation(value.sprite_frames,value)
	elif value.map_sprite:
		image(body,value.map_sprite,180)
	if value.belly_frames:
		host.label(body,"Swollen",true)
		animation(value.belly_frames,value)
	for part in value.parts:
		if part:
			host.button(body,part.name+"   ·   "+str(part.tiles),EditorInterface.edit_resource.bind(part))
	var row = host.box(body)
	host.label(row,"Learned by level")
	var level = host.number(row,1,64,1)
	var reading = host.label(body,"",false,true)
	var update = func(v):
		var all := PackedStringArray()
		var level_now := int(v)
		var stats := Stats.stats_for_level(level_now,value.main_stat,value.secondary_stat)
		all.append("HP %d   ·   Defense %d   ·   Movement %d   ·   Initiative %d" % [value.hp_at(level_now),value.defense_at(level_now),value.movement,value.initiative])
		all.append(str(stats))
		var caster := false
		for key in value.skills+value.secondary_skills:
			var file = host.catalog.keys.get("skills/"+key)
			if file:
				var def = load(file)
				caster = caster or def.spell_slot_level > 0
				var required := maxi(def.required_level,value.skill_levels.get(key,1))
				if required <= v:
					all.append("%d · %s%s%s" % [required,def.name,"  ↺" if def.is_reactive else "","  +" if required == level_now else ""])
		if caster:
			all.append("Gates · " + str(Stats.half_caster_gates(level_now) if value.half_caster else Stats.gates_for_level(level_now)))
		for passive in value.passives:
			if passive and passive.required_level <= v:
				all.append("%d · %s (passive)" % [passive.required_level,passive.name])
		reading.text = "\n".join(all)
	level.value_changed.connect(update)
	update.call(level.value)
	for key in value.subclasses:
		var file = host.catalog.keys.get("subclasses/"+key)
		if file:
			var branch = load(file)
			host.link(body,file,"↳ "+branch.name)
			host.label(body,", ".join(branch.skills)+"   ·   "+", ".join(branch.passives.filter(func(a): return a != null).map(func(a): return a.name)),false,true)
	if value.boss:
		host.label(body,"Boss phases",true)
		for phase in value.boss.phases:
			if phase:
				host.button(body,"%s   ·   %.1f%%" % [phase.name,phase.at_health*100],EditorInterface.edit_resource.bind(phase))
				summary(body,phase)
		if not value.boss.resource_path or "::" in value.boss.resource_path:
			host.button(body,"Add phase",edit_array.bind(value.boss,"phases",-1,"phase"))

func encounter(value):
	var body = host.body
	if value.terrain_scene:
		host.link(body,value.terrain_scene.resource_path)
	host.button(body,"Open placement editor",func():
		EditorInterface.open_scene_from_path("res://tools/encounter_editor.tscn")
		host.say("Assign " + value.resource_path.get_file() + " to Encounter on the root. Save spawns explicitly."))
	var counts := {}
	var team := {}
	var library: Dictionary = DataFolder.combatants()
	var initiative := []
	var timeline := []
	for s in value.spawns:
		if not s:
			continue
		var when := "Round %d" % s.arrives_on_round
		if s.arrives_after_deaths:
			when = "After %d defeats" % s.arrives_after_deaths
		if s.arrives_on_cue:
			when = "Cue · " + s.arrives_on_cue
		counts[s.side] = counts.get(s.side,0)+1
		var creature = library.get(s.combatant_key)
		if creature:
			team[s.side] = team.get(s.side,0) + creature.hp_at(s.level)
			initiative.append([creature.initiative,creature.name])
		timeline.append([s.arrives_on_round,"%s   ·   %s   ·   Lv %d   ·   %s   %s" % [when,s.combatant_key,s.level,s.position,s.only_with_flag],s])
	host.label(body,"%d party   ·   %d opposition   ·   %d escape tiles" % [counts.get(0,0),counts.get(1,0),value.escape_points.size()],true)
	initiative.sort_custom(func(a,b): return a[0]>b[0])
	host.label(body,"Base HP · %d / %d   ·   listed initiative including late arrivals" % [team.get(0,0),team.get(1,0)],false,true)
	host.label(body," → ".join(initiative.map(func(pair): return "%s (%d)" % [pair[1],pair[0]])),false,true)
	timeline.sort_custom(func(a,b): return a[0]<b[0])
	for entry in timeline:
		host.button(body,entry[1],EditorInterface.edit_resource.bind(entry[2]))

func compare(a,b):
	host.page("Compare")
	var row = host.box(host.body)
	for p in [a,b]:
		var col = host.box(row,true)
		host.link(col,p)
		if p.ends_with(".tres"):
			summary(col,load(p))
		elif p.get_extension() in host.catalog.IMAGES:
			var tex = load(p)
			image(col,tex,300)
			host.label(col,str(tex.get_size()))
		else:
			host.label(col,"Use References to inspect text or dependencies.")
	if a.get_extension() in host.catalog.IMAGES and b.get_extension() in host.catalog.IMAGES:
		var base = image(host.body,load(a),280)
		var over = image(base,load(b),0)
		over.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		var slider := HSlider.new()
		host.body.add_child(slider)
		slider.value_changed.connect(func(v): over.modulate.a = v/100)
		slider.value = 50
		if load(a).get_size() != load(b).get_size():
			host.label(host.body,"Dimensions differ · check resolution, canvas anchors and atlas regions.",true,true)

func image(parent,tex,height):
	var shown := TextureRect.new()
	shown.texture = tex
	shown.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	shown.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	shown.custom_minimum_size.y = height
	shown.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	parent.add_child(shown)
	return shown

# Group only the chosen stem and extension. Never rewrite, embed or rename a frame.
static func frame_batch(source: String, candidates: PackedStringArray) -> Dictionary:
	var pattern := RegEx.new()
	pattern.compile("^(.*?)([0-9]+)$")
	var sample := pattern.search(source.get_file().get_basename())
	if not sample:
		return {}
	var stem := sample.get_string(1)
	var numbered := {}
	for file in candidates:
		if file != file.get_file() or file.get_extension().to_lower() != source.get_extension().to_lower():
			continue
		var found := pattern.search(file.get_basename())
		if found and found.get_string(1) == stem:
			var number := int(found.get_string(2))
			if numbered.has(number):
				return {"error":"Duplicate frame number · " + file}
			numbered[number] = source.get_base_dir().path_join(file)
	if numbered.is_empty():
		return {}
	var numbers := numbered.keys()
	numbers.sort()
	var paths := PackedStringArray()
	var gaps := 0
	for i in numbers.size():
		if i > 0 and numbers[i] != numbers[i-1]+1:
			gaps += 1
		paths.append(numbered[numbers[i]])
	return {"paths":paths,"gaps":gaps,"stem":stem}

func image_import(tex):
	var body = host.body
	host.label(body,str(tex.get_size()) + " pixels",true)
	image(body,tex,230)
	host.label(body,"Sprite sheet · frame width / height / first frame / count / FPS",true,true)
	var bar = host.flow(body)
	host.label(bar,"Width")
	var w = host.number(bar,1,tex.get_width(),tex.get_width())
	host.label(bar,"Height")
	var h = host.number(bar,1,tex.get_height(),tex.get_height())
	host.label(bar,"Start")
	var start = host.number(bar,0,10000,0)
	host.label(bar,"Count")
	var count = host.number(bar,1,10000,1)
	host.label(bar,"FPS")
	var speed = host.number(bar,0.1,120,8,0.1)
	var title = host.input(body,"Animation","idle")
	var loops := CheckBox.new()
	loops.text = "Loop"
	body.add_child(loops)
	var sheet_path: String = tex.resource_path
	var batch := frame_batch(sheet_path,DirAccess.get_files_at(sheet_path.get_base_dir()))
	var filename: String = batch.get("stem",sheet_path.get_file().get_basename()).trim_suffix("_").to_snake_case()
	if not filename.is_valid_identifier():
		filename = "new_animation"
	var path = host.input(body,"New SpriteFrames resource","res://animations/"+filename+"_frames.tres")
	var clips := {}
	var controls = host.flow(body)
	var summary_line = host.label(body,"",false,true)
	var preview = host.box(body,true)
	var rebuild = func():
		host.clear(preview)
		summary_line.text = "Clips   ·   "+", ".join(clips.keys())
		if clips.is_empty():
			return
		var combined := SpriteFrames.new()
		combined.remove_animation("default")
		for clip in clips:
			var source: SpriteFrames = clips[clip]
			combined.add_animation(clip)
			combined.set_animation_loop(clip,source.get_animation_loop(clip))
			combined.set_animation_speed(clip,source.get_animation_speed(clip))
			for index in source.get_frame_count(clip):
				combined.add_frame(clip,source.get_frame_texture(clip,index))
		animation(combined,null,preview)
		host.button(preview,"Save this preview as new SpriteFrames",save_new.bind(combined,path))
	if batch.has("error"):
		host.label(body,batch.error,true)
	elif batch.has("paths") and batch.paths.size() > 1:
		host.label(body,"%d frames · %s → %s · %d numbering gaps" % [batch.paths.size(),batch.paths[0].get_file(),batch.paths[-1].get_file(),batch.gaps],true,true)
		host.button(controls,"Preview numbered frames",func():
			if not title.text.is_valid_identifier():
				host.say("Choose an animation name.")
				return
			var sequence := SpriteFrames.new()
			sequence.remove_animation("default")
			sequence.add_animation(title.text)
			sequence.set_animation_loop(title.text,loops.button_pressed)
			sequence.set_animation_speed(title.text,speed.value)
			for file in batch.paths:
				var frame = load(file) if ResourceLoader.exists(file) else null
				if not frame is Texture2D or frame.get_size() != tex.get_size():
					host.say("Import first and check canvas sizes · "+file)
					return
				sequence.add_frame(title.text,frame)
			clips[title.text] = sequence
			rebuild.call())
	host.button(controls,"Remove named clip",func():
		clips.erase(title.text)
		rebuild.call())
	host.button(controls,"Preview frames",func():
		host.clear(preview)
		var cols := int(tex.get_width()/w.value)
		if int(tex.get_width())%int(w.value) or int(tex.get_height())%int(h.value) or not title.text.is_valid_identifier() or start.value+count.value > cols*int(tex.get_height()/h.value):
			host.say("Check sheet dimensions, frame count and animation name.")
			return
		var frames := SpriteFrames.new()
		frames.remove_animation("default")
		frames.add_animation(title.text)
		frames.set_animation_loop(title.text,loops.button_pressed)
		frames.set_animation_speed(title.text,speed.value)
		for i in range(int(start.value),int(start.value+count.value)):
			var region := AtlasTexture.new()
			region.atlas = tex
			region.region = Rect2(i%cols*w.value,int(i/cols)*h.value,w.value,h.value)
			frames.add_frame(title.text,region)
		clips[title.text] = frames
		rebuild.call()
		host.say("Updated preview · change the animation name to add another clip."))

func save_new(value,field):
	var issue: String = host.catalog.safe_new(field.text)
	if issue != "" or not field.text.ends_with(".tres"):
		host.say(issue if issue else "Use a new .tres path.")
		return
	finished(ResourceSaver.save(value,field.text),field.text)

func animation(frames,actor_data = null,parent = null):
	var body = host.body if parent == null else parent
	var names := Array(frames.get_animation_names())
	if names.is_empty():
		return
	var bar = host.box(body)
	var which = host.options(bar,names,"idle")
	var viewer := Control.new()
	viewer.custom_minimum_size.y = 280
	viewer.clip_contents = true
	body.add_child(viewer)
	var sprite := AnimatedSprite2D.new()
	sprite.sprite_frames = frames
	viewer.add_child(sprite)
	var fit = func():
		sprite.position = viewer.size*0.5
		if frames.get_frame_count(which.text) == 0:
			return
		var tex = frames.get_frame_texture(which.text,0)
		if not tex:
			return
		var dims: Vector2 = tex.get_size()
		var anchor := Vector2(0.5,1.0)
		var extent := dims
		if actor_data:
			var profile = actor_data.belly_canvas if frames == actor_data.belly_frames and actor_data.belly_canvas else actor_data.figure_canvas
			if profile and profile.world_size != Vector2.ZERO:
				anchor = profile.anchor(sprite.flip_h)
				extent = profile.dimensions(dims)
			else:
				extent *= Sizes.draw_scale(actor_data.size,actor_data.gigantic_span)
		var factor := minf(225.0/extent.y,viewer.size.x/maxf(1,extent.x))
		sprite.scale = extent/dims*factor
		var feet := sprite.position + (anchor-Vector2.ONE*0.5)*extent*factor
		viewer.set_meta("bounds",Rect2(sprite.position-extent*factor*0.5,extent*factor))
		viewer.set_meta("foot",feet)
		viewer.set_meta("tile",Grid.TILE_SIZE*factor)
		viewer.queue_redraw()
	viewer.draw.connect(func():
		if viewer.has_meta("foot"):
			var foot: Vector2 = viewer.get_meta("foot")
			var px: float = viewer.get_meta("tile")
			viewer.draw_line(Vector2(0,foot.y),Vector2(viewer.size.x,foot.y),Color.GOLD,2)
			viewer.draw_circle(foot,5,Color.GOLD)
			if actor_data:
				var bounds: Rect2 = viewer.get_meta("bounds")
				var span := Sizes.span(actor_data.size,actor_data.gigantic_span)
				var corner := foot - Vector2(px*span/2.0,px*span)
				viewer.draw_rect(Rect2(corner,Vector2.ONE*px*span),Color.SKY_BLUE,false,2)
				for eye in actor_data.glowing_eyes:
					viewer.draw_circle(bounds.position+Vector2(1.0-eye.x if sprite.flip_h else eye.x,eye.y)*bounds.size,4,Color.AQUA)
				for part in actor_data.parts:
					if part:
						for cell in part.tiles:
							viewer.draw_rect(Rect2(corner+Vector2(cell)*px,Vector2.ONE*px),Color.TOMATO,false,2))
	sprite.show_behind_parent = true
	if actor_data:
		var mode = host.options(body,["Preview only","Set ground anchor","Move nearest eye"])
		host.label(body,"Gold · feet    Blue · footprint    Red · body part    Aqua · eyes. Choose a tool and click inside the image. Save the definition in the Inspector.",false,true)
		viewer.gui_input.connect(func(event):
			if mode.selected == 0 or not event is InputEventMouseButton or not event.pressed or event.button_index != MOUSE_BUTTON_LEFT or not viewer.has_meta("bounds"):
				return
			var rect: Rect2 = viewer.get_meta("bounds")
			if not rect.has_point(event.position):
				return
			var point: Vector2 = (event.position-rect.position)/rect.size
			if sprite.flip_h:
				point.x = 1-point.x
			var field := "belly_canvas" if frames == actor_data.belly_frames else "figure_canvas"
			var next
			if mode.selected == 1:
				var source = actor_data.get(field)
				if source == null:
					source = actor_data.figure_canvas
				next = source.duplicate() if source else FigureCanvas.new()
				if next.world_size == Vector2.ZERO:
					next.world_size = frames.get_frame_texture(which.text,0).get_size()*Sizes.draw_scale(actor_data.size,actor_data.gigantic_span)
				next.ground_anchor = point
			else:
				field = "glowing_eyes"
				next = actor_data.glowing_eyes.duplicate()
				if next.is_empty():
					host.say("Define eye points first in the Inspector.")
					return
				var best := 0
				for i in next.size():
					if point.distance_to(next[i]) < point.distance_to(next[best]):
						best = i
				next[best] = point
			host.catalog.read_preferences()
			if host.catalog.locked(actor_data.resource_path):
				host.say("Protected definition")
				return
			var undo = host.get_undo_redo()
			undo.create_action(mode.text,UndoRedo.MERGE_DISABLE,actor_data)
			undo.add_do_property(actor_data,field,next)
			undo.add_undo_property(actor_data,field,actor_data.get(field))
			undo.add_do_method(actor_data,"emit_changed")
			undo.add_undo_method(actor_data,"emit_changed")
			undo.commit_action()
			EditorInterface.edit_resource(actor_data)
			fit.call())
		actor_data.changed.connect(fit)
		viewer.tree_exiting.connect(func():
			if actor_data.changed.is_connected(fit):
				actor_data.changed.disconnect(fit))
	viewer.resized.connect(fit)
	which.item_selected.connect(func(_i): sprite.play(which.text);fit.call())
	host.button(bar,"Play / pause",func():
		if sprite.is_playing():
			sprite.pause()
		else:
			sprite.play())
	host.button(bar,"Step",func(): sprite.pause();sprite.frame = (sprite.frame+1)%maxi(1,frames.get_frame_count(sprite.animation)))
	host.button(bar,"Flip",func(): sprite.flip_h = not sprite.flip_h;fit.call())
	var speed = host.number(bar,0.1,4,1,0.1)
	speed.value_changed.connect(func(v): sprite.speed_scale = v)
	sprite.play(which.text)
	fit.call()

func tileset(value):
	var body = host.body
	host.label(body,"Replace a complete atlas at matching coordinates. The original remains intact.",false,true)
	var sources := []
	for i in value.get_source_count():
		sources.append(value.get_source_id(i))
	if sources.is_empty():
		return
	var which = host.options(body,sources)
	var path = host.input(body,"Replacement texture res://…")
	var dest = host.input(body,"New TileSet path",value.resource_path.get_basename()+"_copy.tres")
	host.button(body,"Preview replacement",func():
		if not path.text.begins_with("res://") or not ResourceLoader.exists(path.text) or not load(path.text) is Texture2D:
			host.say("Choose a texture from the project.")
			return
		var kit := TerrainKit.new()
		kit.source_id = int(which.text)
		kit.replacement = load(path.text)
		var copy = kit.make_copy(value)
		kit.free()
		if copy:
			image(body,copy.get_source(int(which.text)).texture,260)
			host.button(body,"Save new atlas copy",save_new.bind(copy,dest))
		else:
			host.say("Atlas dimensions or layout incompatible."))

func rename_plan(path):
	host.page("Rename review   /   " + path.get_file())
	host.label(host.body,"File keys can be stored in saves and scripts. Check the dependencies below. Use Create from to stage a copy under the new name. The old key remains available until migration is verified.",false,true)
	host.button(host.body,"Create under a new key",create.bind(path))
	if path.begins_with("res://data/") and path.ends_with(".tres"):
		host.button(host.body,"Review a tracked data rename",host.migration.panel.bind(path))
	host.reference_rows(path)
