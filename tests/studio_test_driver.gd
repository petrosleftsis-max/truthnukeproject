extends "res://StealthHarness.gd"
## Behaviour shared with the editor. Only disposable in-memory terrain and files
## inside the isolated test copy. EditorPlugin itself is exercised by smoke().
const Catalog = preload("res://addons/truth_studio/catalog.gd")
const Atlas = preload("res://addons/truth_studio/atlas.gd")
const Stories = preload("res://addons/truth_studio/stories.gd")
const Workshop = preload("res://addons/truth_studio/workshop.gd")
const Migration = preload("res://addons/truth_studio/migration.gd")
var catalog = Catalog.new()

func suite() -> String:
	return "studio"

func run_sections():
	await settle()
	catalog.scan()
	var key := "res://data/skills/cyrus/caltrops.tres"
	ok(key in catalog.search("caltrops","skills"),"Find a skill by folder and filename")
	ok("res://dialogue/quests_stage.dialogue" in catalog.search("Oda","dialogue"),"Find the speaker in dialogue")
	ok(not catalog.safe_new(key).is_empty(),"Reject replacing existing content")
	ok(not catalog.safe_new("res://maps/../override.tres").is_empty(),"Reject traversal")
	ok(not catalog.safe_new("res://.git/trial.tres").is_empty(),"Never create content in internal folders")
	var migration := Migration.file_diff("res://data/skills/trial.tres","old\n","new\n",false,false)
	ok(migration.contains("--- a/data/skills/trial.tres") and migration.ends_with("-old\n+new\n"),"A rename preview contains the exact old and new content")
	var flag = catalog._flag.search('if Campaign.flag("known") and Campaign.party_carries("item")')
	ok(flag != null and flag.get_string(2) == "known" and catalog._flag.search_all('if Campaign.flag("known") and Campaign.party_carries("item")').size() == 1,"Do not record an adjacent item as a flag")
	ok(not catalog.safe_new("res://data/skills/common/caltrops.tres").is_empty(),"Reject duplicate database keys in different folders")
	catalog.protected = ["res://maps/trial.tscn"]
	ok(catalog.locked("res://maps/trial.tscn"),"Protection blocks a listed map")
	ok(catalog.locked("res://ART/new/draft.bin") and catalog.locked("res://art/future/animation.tres"),"Protect current and future artist folders")
	ok(catalog.locked("res://maps/new.kra") and catalog.locked("res://outside/f01.PNG.import"),"Protect drawing sources and sidecars anywhere")
	ok(not catalog.safe_new("res://art/new_frames.tres").is_empty(),"Reject generated files under artist originals")
	ok(not catalog.locked("res://animations/trial.tres"),"Separate animation destination stays available")
	var batch := Workshop.frame_batch("res://art/test/run2.png",PackedStringArray(["run10.png","run2.png","run1.png","idle3.png","run1.jpg","run1.png.import"]))
	ok(batch.paths == PackedStringArray(["res://art/test/run1.png","res://art/test/run2.png","res://art/test/run10.png"]) and batch.gaps == 1,"Numeric order with gap warning and unrelated files filtered out")
	ok(Workshop.frame_batch("res://art/run1.png",PackedStringArray(["run1.png","run01.png"])).has("error"),"Reject ambiguous numbering")
	var known := catalog.dependencies(key)
	ok("res://combat/resources/SkillDefinition.gd" in known,"Find outgoing links")
	ok(catalog.uses("res://combat/resources/SkillDefinition.gd").has(key),"Find incoming links")
	var nodes := Stories.sections("~ a\n- ask\n\t=> b\n~ b\n=> END")
	ok(nodes.a.links == ["b"] and nodes.b.links.is_empty() and nodes.b.line == 4,"Section graph and source line")
	var root := Node2D.new()
	var grid := TileMap.new()
	grid.tile_set = load("res://maps/tilesets/terrain_tileset.tres")
	root.add_child(grid)
	StagePainter.paint(grid,PackedStringArray(["#####","#...#","#.r.#","#...#","#####"]))
	var atlas = Atlas.new()
	atlas.build(root,grid)
	var foot := Vector2i(2,3)
	var top := Vector2i(2,2)
	ok(atlas.path(foot,top,false,false).is_empty(),"No ordinary route up a bare ledge")
	ok(atlas.path(foot,top,false,true) == [foot,top],"Climber route")
	var edge := TerraceEdge.new()
	grid.add_child(edge)
	edge.position = grid.map_to_local(top)
	edge.access = TerraceEdge.Access.RAMP
	atlas.build(root,grid)
	ok(atlas.path(foot,top,false,false) == [foot,top],"Ramp in route preview")
	atlas.seen[top] = true
	ok(atlas.path(foot,top,true,false).is_empty(),"An exposed destination is excluded when avoiding sight")
	var guard := Guard.new()
	guard.walk_speed_tiles = 1
	guard.pause_seconds = 2
	guard.looks_around = false
	var track := [foot,top,foot,top]
	var timing := Atlas.schedule(track,{1:true,2:true,3:true},1,guard)
	ok(Atlas.pose(guard,track,timing,2.9)[0] == top,"Patrol waits at the first waypoint")
	ok(Atlas.pose(guard,track,timing,4.1)[0] == foot,"Patrol returns toward the next waypoint")
	ok(Atlas.pose(guard,track,timing,7.1)[0] == top,"Patrol repeats from the first waypoint")
	guard.kind = Guard.Kind.WARD
	guard.facing_degrees = 0
	guard.ward_turn_degrees = 90
	ok(Atlas.pose(guard,track,timing,1)[1].is_equal_approx(Vector2.DOWN),"Ward turns in place")
	guard.free()
	var cells := Atlas.line(Vector2i.ONE,Vector2i(3,3))
	var floor_data := Atlas.cell(grid,foot)
	var brush := Atlas.brush(grid,cells,[floor_data],42,100)
	ok(brush.size() == 3 and Atlas.brush(grid,cells,[floor_data],42,100) == brush,"Deterministic brush with both endpoints")
	ok(Atlas.brush(grid,cells,[floor_data,Atlas.cell(grid,top)],42,100).is_empty(),"Reject mixed gameplay properties")
	ok(Atlas.cell(grid,top) != floor_data,"A brush preview never paints")
	root.free()
	var draft := SkillDefinition.new()
	draft.min_range = 4
	draft.max_range = 2
	draft.is_reactive = true
	draft.reacts_when = 0
	draft.ranks = [SkillRank.new(),SkillRank.new()]
	var warnings := Workshop.skill_checks(draft)
	ok(warnings.has("Check minimum and maximum range") and warnings.has("Reaction without a trigger"),"Skill authoring flags inconsistent targeting")
	ok(warnings.has("Multiple ranks at level %d" % draft.ranks[0].level),"Conflicting rank levels are visible")
	var desk = Workshop.new(self)
	var dest := "res://studio_test_area.tscn"
	var err := desk.new_map(dest,"res://maps/tilesets/terrain_tileset.tres",true,true,Vector2i(6,4))
	ok(err == OK,"Create an isolated exploration and terrain pair",error_string(err))
	if err == OK:
		var packed = load(dest)
		if packed:
			var map = packed.instantiate()
			ok(map.has_node("TileMap") and map.get_node("EntryPoint") is EntryPoint and map.get_node("StealthSetup").battle_terrain != null,"Map has terrain, entry and watched battle reference")
			map.free()
		else:
			ok(false,"Generated map loads")
		ok(desk.new_map(dest,"res://maps/tilesets/terrain_tileset.tres",true,true,Vector2i.ZERO) != OK,"Refuse overwriting a generated map")
	var copy := "res://studio_skill_trial.tres"
	ok(desk.clone_file(key,copy) == OK,"Create skill from a real template")
	if FileAccess.file_exists(copy):
		var skill = load(copy)
		ok(skill != load(key) and skill.effects[0] != load(key).effects[0],"Local effect resources are independent")
