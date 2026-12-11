extends Node
## Builds the stealth test stages and the menu that opens them. Run it from a
## terminal in the project folder:
##
##     godot --headless --path . --import
##     godot --headless --path . res://tools/build_stealth_stages.tscn
##
## A scene rather than a --script, because the stages' nodes lean on the
## autoloads (Campaign and the databases), which --script does not load.
##
## Each stage is two scenes: maps/stealth_stages/stealth_N_terrain
## is only the map, which the fight is played on; maps/stealth_stages/stealth_N is that map
## with the guards, the hiding spots and the rest put on it, which is what the
## party walks. Once built they are ordinary scenes - open them and change
## anything - but running this again rebuilds them from what is written here,
## and any hand edits go with it.
##
## Layouts are carved out of solid rock with room(), one rectangle at a time,
## and painted by StagePainter. Everything placed is placed on a tile.

const TILESET := "res://maps/tilesets/terrain_tileset.tres"
const GRID := "res://maps/grid_overlay.gd"
const SPARKLE := "res://art/interactables/sparkle/sparkle_frames.tres"
const TALK := "res://dialogue/stealth_stages.dialogue"
const LIGHT_TALK := "res://dialogue/light_stage.dialogue"
const ATLAS := "res://art/terrain/first_area_tiles.png"
const OUT := "res://maps/stealth_stages/"


func _ready():
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT))
	# MOT_STAGES names only some to build ("wander,dream"); empty, all of them.
	var only := OS.get_environment("MOT_STAGES").split(",", false)
	var stages := {"tools": stage_tools, "watch": stage_watch, "escort": stage_escort, "disguise": stage_disguise,
		"lights_out": stage_lights_out, "supper": stage_supper, "checkpoint": stage_checkpoint, "familiar": stage_familiar,
		"light": stage_light, "wander": stage_wander, "dream": stage_dream, "elements": stage_elements,
		"quests": stage_quests}
	for key in stages:
		if only.is_empty() or only.has(key):
			stages[key].call()
	print("Stealth stages built.")
	get_tree().quit()


## --- The Wanderer's Quarter and the dream (the proposals of 2026-11-19, sections 2 and 3) ---
##
## An open map, not a watched one, with one of everything built for wandering: the map screen's ground to fill in, pins, secrets
## (notes, stashes, a cracked wall, marks only the dark or a lamp shows), raised ground with a ledge and its ladder, a door barred from
## the far side, a pond that freezes and a lane that floods, people keeping hours and one who forgets you, a foe on the roam, two rest
## spots to travel between and one leading into the dream, sound by place, things that talk, and an archive wing whose room shifts
## and whose corridor loops.
const WANDER_TALK := "res://dialogue/wander.dialogue"
const ODDITIES := "res://dialogue/oddities.dialogue"
const DREAM_MAP := "res://maps/stealth_stages/dream.tscn"
const WANDER_MAP := "res://maps/stealth_stages/wander.tscn"
const SHIFT_LAYOUTS := [
	[".....", ".#.#.", ".#.#.", "....."],
	[".....", "###..", ".....", "..###"],
	["..#..", "..#..", ".....", "#...#"],
]


func stage_wander():
	var c := Carve.new(36, 24)
	c.room(1, 1, 19, 13)
	c.room(8, 2, 12, 3, "r")
	c.room(21, 2, 23, 5)
	c.put(20, 3, ".")
	c.room(20, 8, 24, 9)
	c.room(25, 1, 34, 11)
	c.room(1, 15, 19, 16)
	c.put(10, 14, ".")
	c.room(1, 18, 6, 22)
	c.put(3, 17, ".")
	c.room(21, 14, 34, 19)
	c.room(30, 12, 30, 13)
	c.put(20, 15, ".")
	c.room(22, 21, 33, 21)
	c.put(33, 20, ".")
	for y in SHIFT_LAYOUTS[0].size():
		for x in String(SHIFT_LAYOUTS[0][y]).length():
			c.put(27 + x, 15 + y, String(SHIFT_LAYOUTS[0][y])[x])
	var terrain := make_terrain("wander", c)
	var root := begin_stage(terrain, "WandererQuarter")
	entry(root, Vector2i(6, 6))
	map_setup(root, ["cyrus", "enfina", "alithia", "prometheus"], [], 10)
	root.get_node("MapSetup").set("empty_handed", false)
	root.get_node("MapSetup").set("place_name", "The Wanderer's Quarter")
	# Rest spots: one in the yard leading into the dream, one in the archive to travel to.
	var yard_rest := RestSpot.new()
	yard_rest.spot_name = "Yard fire"
	yard_rest.dream_map = DREAM_MAP
	place(root, yard_rest, "YardFire", Vector2i(4, 4))
	var archive_rest := RestSpot.new()
	archive_rest.spot_name = "Archive bench"
	place(root, archive_rest, "ArchiveBench", Vector2i(33, 15))
	# Secrets: a note, a stash by the well with the bin's button, a cracked wall with a dark room behind it.
	var note := WallNote.new()
	note.text = "Whoever reads this: the archive's corridor only ends when you notice the note that does not belong."
	note.secret = true
	place(root, note, "YardNote", Vector2i(2, 1))
	var by_the_well := Stash.new()
	by_the_well.items = ["shiny_button"]
	place(root, by_the_well, "StashByTheWell", Vector2i(5, 10))
	var cracked := BreakableWall.new()
	cracked.secret = true
	place(root, cracked, "CrackedWall", Vector2i(20, 3))
	ambient_area(root, Vector2i(21, 2), "HiddenRoomDark", Vector2i(3, 4), Light.Ambient.UNDERGROUND)
	var behind := Stash.new()
	behind.items = ["lighthouse_lens"]
	behind.gold = 40
	place(root, behind, "StashInTheDark", Vector2i(23, 2))
	var dark_mark := HiddenMark.new()
	dark_mark.shown_in = HiddenMark.Shown.IN_THE_DARK
	dark_mark.text = "Look up."
	place(root, dark_mark, "MarkInTheDark", Vector2i(22, 4))
	dark_mark.reveals = dark_mark.get_path_to(behind)
	# Raised ground with a sheer south edge, climbed by its ladder.
	var ledge := Ledge.new()
	ledge.size_tiles = Vector2i(5, 1)
	place(root, ledge, "TerraceLedge", Vector2i(8, 3))
	place(root, Ladder.new(), "TerraceLadder", Vector2i(10, 4))
	# The pond freezes in winter and is too deep to wade otherwise; the lane floods after rain.
	var pond := WaterPatch.new()
	pond.size_tiles = Vector2i(3, 2)
	pond.freezes = true
	pond.deep = true
	place(root, pond, "Pond", Vector2i(2, 8))
	var flood := FloodPatch.new()
	flood.size_tiles = Vector2i(3, 2)
	place(root, flood, "LaneFlood", Vector2i(6, 15))
	# A door barred on the lane's side: from the archive it opens, and is a way back.
	var barred := door(root, Vector2i(20, 15), "ArchiveDoor")
	barred.opens_only_from = StealthDoor.DoorSide.EAST
	# People keeping hours, and one who forgets.
	var shop := _wander_talk(root, "Shopkeeper", Vector2i(16, 5), "shopkeeper")
	var shop_hours := Hours.new()
	shop_hours.name = "Hours"
	shop.add_child(shop_hours)
	shop_hours.owner = root
	var home := Marker2D.new()
	place(root, home, "TownsmanHome", Vector2i(4, 20))
	var townsman := _wander_talk(root, "Townsman", Vector2i(8, 12), "townsman")
	var his_hours := Hours.new()
	his_hours.name = "Hours"
	townsman.add_child(his_hours)
	his_hours.owner = root
	his_hours.elsewhere = his_hours.get_path_to(home)
	var neighbour := _wander_talk(root, "Neighbour", Vector2i(12, 8), "neighbour")
	neighbour.forgets_flags = ["met_neighbour"]
	# Light that finds things: a mark only the lamp's light shows.
	var lamp_post_light := lamp(root, Vector2i(15, 14), "LanePostLight", 3.0)
	lamp_post_light.visible = true
	var lit_mark := HiddenMark.new()
	lit_mark.shown_in = HiddenMark.Shown.IN_THE_LIGHT
	lit_mark.text = "Iris was here."
	place(root, lit_mark, "MarkInTheLight", Vector2i(16, 15))
	# Things that talk.
	_oddity(root, "Statue", Vector2i(17, 11), TalkingThing.Kind.STATUE, "statue", ["Hm.", "Your stance is poor.", "I have seen worse. Once."])
	_oddity(root, "Bin", Vector2i(6, 9), TalkingThing.Kind.BIN, "bin", ["Something shiny would be nice.", "Mind where you step."])
	_oddity(root, "LampPost", Vector2i(15, 16), TalkingThing.Kind.LAMP_POST, "lamp_post", ["I know you.", "Evening. Or is it?"])
	# A foe on the roam in the east field.
	var roamer := Roamer.new()
	roamer.encounter = load("res://data/encounters/encounter_03_watcher.tres")
	roamer.trigger_id = "wander_roamer"
	place(root, roamer, "FieldRoamer", Vector2i(30, 6))
	# The archive: a room that shifts while out of sight, a corridor that loops until its odd note is read, and at its end a stash.
	var room := ShiftingRoom.new()
	room.size_tiles = Vector2i(5, 4)
	place(root, room, "ShiftingRoom", Vector2i(27, 15))
	for i in SHIFT_LAYOUTS.size():
		var layout := TileMap.new()
		layout.name = "Layout%d" % (i + 1)
		layout.tile_set = load(TILESET)
		StagePainter.paint(layout, PackedStringArray(SHIFT_LAYOUTS[i]))
		layout.position = -Vector2.ONE * Grid.TILE_SIZE / 2.0
		room.add_child(layout)
		layout.owner = root
	var corridor := LoopingCorridor.new()
	corridor.way = Vector2i(-1, 0)
	corridor.loop_tiles = 5
	corridor.breaks_on_flag = "corridor_noticed"
	place(root, corridor, "LoopingCorridor", Vector2i(32, 21))
	var odd_note := WallNote.new()
	odd_note.text = "This note is upside down. So, you realise, is the corridor."
	odd_note.sets_flag = "corridor_noticed"
	place(root, odd_note, "OddNote", Vector2i(29, 21))
	var at_the_end := Stash.new()
	at_the_end.items = ["stopped_clock", "lethe_water"]
	place(root, at_the_end, "StashAtTheEnd", Vector2i(23, 21))
	# Names on the map, one that Lethe wears away.
	_label(root, "The Yard", Vector2i(9, 6), 0)
	_label(root, "The East Field", Vector2i(29, 3), 0)
	_label(root, "The Archive", Vector2i(27, 14), 3)
	_label(root, "The Lane", Vector2i(12, 16), 0)
	# Sound by place.
	_sound_area(root, Vector2i(1, 1), Vector2i(19, 13), SoundArea.Ambience.WIND, SoundArea.Surface.GRASS)
	_sound_area(root, Vector2i(25, 1), Vector2i(10, 11), SoundArea.Ambience.WIND, SoundArea.Surface.GRASS)
	_sound_area(root, Vector2i(21, 14), Vector2i(14, 9), SoundArea.Ambience.DRIPS, SoundArea.Surface.STONE)
	_sound_area(root, Vector2i(1, 18), Vector2i(6, 5), SoundArea.Ambience.NONE, SoundArea.Surface.WOOD)
	finish_stage(root, WANDER_MAP)


## --- Quests (the designer's picks of 2026-12-10, docs/proposals_2026-12-10_quests.md) ---
##
## A barracks yard with one quest of every kind in it (data/quests/try_*.tres), and a cellar under it for the one that leads to another
## map: a question with a lie in it and three ways out, a word given with a day to keep it, talk by the well that grows into something,
## and a board with two jobs. The sundial lets time go by, and the clerk shows the chapter's account.
const QUEST_TALK := "res://dialogue/quests_stage.dialogue"
const QUEST_MAP := "res://maps/stealth_stages/quests.tscn"
const QUEST_CELLAR := "res://maps/stealth_stages/quests_cellar.tscn"


func stage_quests():
	var c := Carve.new(36, 20)
	c.room(1, 1, 20, 12)             # the yard
	c.put(21, 5, ".")
	c.room(22, 2, 33, 9)             # the stores
	c.put(10, 13, ".")
	c.room(1, 14, 30, 17)            # the ditch
	var terrain := make_terrain("quests", c)
	var root := begin_stage(terrain, "StageQuests")
	entry(root, Vector2i(3, 10))
	var from_cellar := Marker2D.new()
	from_cellar.set_script(load("res://exploration/EntryPoint.gd"))
	from_cellar.set("entry_name", "hatch")
	place(root, from_cellar, "HatchEntry", Vector2i(26, 15))
	_quest_setup(root, "The Barracks Yard")
	var dial := _quest_talk(root, "Sundial", Vector2i(17, 9), "sundial", "Look at the sundial")
	dial.interaction_radius = Grid.tiles(1.5)
	light_sign(root, "SignStart", Vector2i(4, 8), "QUESTS. The Journal (J) has a page for them: what is under way, rumours, what was settled and what came to nothing. A line in the corner says when one begins, moves on or ends. One is followed, and the map (N) shows as much of it as its button says: nothing, the neighbourhood, or the spot. docs/quests.md says how to make one.")
	# The question, with a lie in it and three ways out.
	light_sign(root, "SignQuestion", Vector2i(19, 7), "A QUESTION (try_oil). Talk to Oda in the stores. The page shows only what has been found out, with its clues under it to connect. The captain's word is written down as if it were true, until it is found out. It ends by telling Oda, by taking the captain's gold, or by letting it go in the Journal. Telling Oda takes the party to level 11, as a quest of the story may.")
	_quest_talk(root, "Oda", Vector2i(25, 4), "oda")
	_quest_talk(root, "Ledger", Vector2i(28, 3), "ledger", "Read the ledger")
	_quest_talk(root, "CaptainVell", Vector2i(31, 7), "vell")
	_quest_talk(root, "Roster", Vector2i(23, 8), "roster", "Read the roster")
	_quest_talk(root, "TornLetter", Vector2i(5, 16), "letter", "Pick up the letter")
	# The word given.
	light_sign(root, "SignWord", Vector2i(13, 2), "A WORD GIVEN (try_lantern), with a day to keep it. Promise Ilse a lantern: one lies by the east wall of the yard. The Journal says by when, and the corner says when hours are left. The sundial lets time go by. She remembers whether it was kept, broken to her face, or forgotten.")
	_quest_talk(root, "Ilse", Vector2i(15, 3), "ilse")
	var lantern := Stash.new()
	lantern.items = ["lantern"]
	place(root, lantern, "LanternStash", Vector2i(19, 11))
	# The rumour, and what it grows into.
	light_sign(root, "SignRumour", Vector2i(7, 6), "A RUMOUR (try_hum_rumour). Stand by the well and listen to the end. It goes under Rumours. Look at the hatch at the far end of the ditch, and it becomes a quest (try_hum), whose last step is on another map.")
	var first := _quest_talk(root, "WellWoman", Vector2i(9, 9), "well_woman")
	var second := _quest_talk(root, "WellMan", Vector2i(12, 9), "well_man")
	var talk_there := Overheard.new()
	talk_there.rumour = "try_hum_rumour"
	talk_there.lines = ["There's a hum under the ditch. My teeth ache with it.", "That's the rats.", "Rats don't hum in tune.", "Then leave it be, and keep off the hatch."]
	place(root, talk_there, "WellTalk", Vector2i(10, 8))
	talk_there.speakers = [talk_there.get_path_to(first), talk_there.get_path_to(second)]
	var hatch_note := ExamineInteractable.new()
	hatch_note.text = "The hatch is warm, and it hums."
	hatch_note.prompt = "Listen at the hatch"
	hatch_note.sets_flag = "quests_hatch_heard"
	hatch_note.interaction_radius = Grid.tiles(1.25)
	hatch_note.sprite_frames = load(SPARKLE)
	place(root, hatch_note, "HatchNote", Vector2i(27, 14))
	var hatch := DoorInteractable.new()
	hatch.target_map = QUEST_CELLAR
	hatch.target_entry = "start"
	hatch.prompt = "Go down"
	hatch.interaction_radius = Grid.tiles(1.0)
	hatch.sprite_frames = load(SPARKLE)
	place(root, hatch, "Hatch", Vector2i(29, 16))
	# The board.
	light_sign(root, "SignBoard", Vector2i(8, 2), "WORK FOR PAY. Notices off the board: rats in the cellar under the ditch, and the sellsword Rook, west along it, who pays more brought in alive. The pay is had here.")
	var board := WorkBoard.new()
	board.board = "barracks"
	board.board_title = "Work at the barracks"
	place(root, board, "Board", Vector2i(6, 2))
	var rook := EncounterInteractable.new()
	rook.encounter = _quest_fight("quests_rook", "Rook and a Friend", terrain, [["sellsword", Vector2i(2, 15)], ["hired_bow", Vector2i(1, 17)]],
		[Vector2i(6, 14), Vector2i(6, 15), Vector2i(7, 16), Vector2i(7, 17)], "rook_down")
	rook.trigger_id = "quests_rook"
	rook.prompt = "Fight Rook"
	rook.interaction_radius = Grid.tiles(1.25)
	rook.sprite_frames = load(SPARKLE)
	place(root, rook, "Rook", Vector2i(2, 15))
	# One of the four's own, begun at a rest, and written by him.
	light_sign(root, "SignRest", Vector2i(16, 6), "ONE OF THE FOUR'S OWN (try_cup). Rest at the fire: Cyrus has something to say. Put him off, and he says it again at the next rest. Then the pedlar in the stores, and Bera along the ditch. How the pedlar takes it goes by who leads (Tab): Cyrus, or Enfina with Cyrus beside her. One ending gives Cyrus a move, the other a charm and a look of his own (a colour over him, until it is drawn).")
	light_sign(root, "SignWritten", Vector2i(12, 6), "WRITTEN BY SOMEBODY. Cyrus wrote that quest down himself, and Enfina the question about the oil: each page is in their ink, with their name at its foot. The others write in the margin, and Cyrus leaves something out, until Bera says it for him. Handwriting is a font of each one's own, once there is one.")
	var fire := RestSpot.new()
	fire.spot_name = "The Yard Fire"
	place(root, fire, "YardFire", Vector2i(14, 6))
	_quest_talk(root, "Pedlar", Vector2i(27, 8), "pedlar")
	_quest_talk(root, "Bera", Vector2i(18, 15), "bera")
	# The end of it all.
	light_sign(root, "SignAccount", Vector2i(3, 4), "THE ACCOUNT. The clerk shows what came of it: how each quest marked In The Account ended, what became of the word given, and what nobody ever found out. Try it having taken the captain's gold, and having told Oda.")
	_quest_talk(root, "Clerk", Vector2i(2, 2), "clerk")
	_label(root, "The Yard", Vector2i(11, 5), 0)
	_label(root, "The Stores", Vector2i(28, 6), 0)
	_label(root, "The Ditch", Vector2i(15, 16), 0)
	finish_stage(root, QUEST_MAP)
	# The cellar under the ditch.
	var under := Carve.new(18, 11)
	under.room(1, 1, 16, 9)
	under.room(6, 1, 6, 5, "#")
	var cellar_ground := make_terrain("quests_cellar", under)
	var cellar := begin_stage(cellar_ground, "QuestsCellar")
	entry(cellar, Vector2i(2, 3))
	_quest_setup(cellar, "The Cellar Under the Ditch")
	var up := DoorInteractable.new()
	up.target_map = QUEST_MAP
	up.target_entry = "hatch"
	up.prompt = "Climb back up"
	up.interaction_radius = Grid.tiles(1.0)
	up.sprite_frames = load(SPARKLE)
	place(cellar, up, "WayUp", Vector2i(1, 1))
	var rats := EncounterInteractable.new()
	rats.encounter = _quest_fight("quests_rats", "Rats in the Cellar", cellar_ground, [["rat", Vector2i(12, 3)], ["rat", Vector2i(13, 5)], ["rat", Vector2i(12, 7)]],
		[Vector2i(3, 4), Vector2i(3, 6), Vector2i(4, 7), Vector2i(2, 5)], "")
	rats.trigger_id = "quests_rats"
	rats.prompt = "Fight the rats"
	rats.interaction_radius = Grid.tiles(1.25)
	rats.sprite_frames = load(SPARKLE)
	place(cellar, rats, "Rats", Vector2i(11, 3))
	var humming := ExamineInteractable.new()
	humming.text = "An old pump, still turning over with nothing left to pump. Somebody oils it."
	humming.prompt = "Look at what hums"
	humming.sets_flag = "quests_hum_found"
	humming.interaction_radius = Grid.tiles(1.25)
	humming.sprite_frames = load(SPARKLE)
	place(cellar, humming, "Humming", Vector2i(14, 8))
	finish_stage(cellar, QUEST_CELLAR)


func _quest_setup(root: Node, place_name: String):
	map_setup(root, ["cyrus", "enfina", "alithia", "prometheus"], [], 10)
	root.get_node("MapSetup").set("empty_handed", false)
	root.get_node("MapSetup").set("place_name", place_name)


func _quest_talk(root: Node, called: String, tile: Vector2i, cue: String, prompt: String = "Talk") -> DialogueInteractable:
	var node := DialogueInteractable.new()
	node.dialogue = load(QUEST_TALK)
	node.dialogue_title = cue
	node.prompt = prompt
	node.interaction_radius = Grid.tiles(1.25)
	node.sprite_frames = load(SPARKLE)
	place(root, node, called, tile)
	return node


## A small fight on the stage's own ground, saved beside it.
func _quest_fight(called: String, title: String, terrain: String, foes: Array, ours: Array, after: String) -> EncounterDefinition:
	var fight := EncounterDefinition.new()
	fight.display_name = title
	fight.terrain_scene = load(terrain)
	fight.skip_deployment = true
	var spawns: Array[SpawnDefinition] = []
	var who := ["enfina", "cyrus", "alithia", "prometheus"]
	for i in who.size():
		var one := SpawnDefinition.new()
		one.combatant_key = who[i]
		one.position = ours[i]
		one.level = 10
		spawns.append(one)
	for foe in foes:
		var one := SpawnDefinition.new()
		one.combatant_key = foe[0]
		one.side = 1
		one.position = foe[1]
		one.level = 8
		spawns.append(one)
	fight.spawns = spawns
	fight.fighters.assign(who)
	if after != "":
		fight.victory_dialogue = load(QUEST_TALK)
		fight.victory_dialogue_title = after
		fight.dialogue_decides_prisoners = true
	var path := OUT + called + ".tres"
	ResourceSaver.save(fight, path)
	return load(path)


func stage_dream():
	var c := Carve.new(24, 16)
	c.room(1, 1, 22, 14)
	var terrain := make_terrain("dream", c)
	var root := begin_stage(terrain, "Dream")
	entry(root, Vector2i(3, 12))
	map_setup(root, ["cyrus", "enfina", "alithia", "prometheus"], [], 10)
	root.get_node("MapSetup").set("empty_handed", false)
	root.get_node("MapSetup").set("place_name", "The Dream")
	place(root, DreamPlace.new(), "DreamPlace", Vector2i(1, 1))
	_dream_zone(root, "Bigger", Vector2i(2, 2), Vector2i(5, 4), 1.7, Vector2.ZERO)
	_dream_zone(root, "Smaller", Vector2i(16, 2), Vector2i(5, 4), 0.6, Vector2.ZERO)
	_dream_zone(root, "Tilted", Vector2i(6, 10), Vector2i(10, 3), 1.0, Vector2(2.0, 0.0))
	for lamp_spot in [[Vector2i(12, 4), 1], [Vector2i(7, 7), 2], [Vector2i(17, 8), 3]]:
		var dream_lamp := DreamLamp.new()
		dream_lamp.order = lamp_spot[1]
		place(root, dream_lamp, "DreamLamp%d" % lamp_spot[1], lamp_spot[0])
	var rehearsal := Rehearsal.new()
	rehearsal.requires_flag = "dream_lamps_solved"
	rehearsal.locked_message = "A doorway of light, closed. The lamps, perhaps."
	rehearsal.encounters = [load("res://data/encounters/encounter_01_ambush.tres"), load("res://data/encounters/encounter_02_sappers.tres")]
	place(root, rehearsal, "Rehearsal", Vector2i(12, 9))
	var wake := DreamWake.new()
	wake.fallback_map = WANDER_MAP
	place(root, wake, "Wake", Vector2i(2, 13))
	var echoes := {"cyrus": Vector2i(4, 8), "enfina": Vector2i(10, 13), "alithia": Vector2i(14, 6), "prometheus": Vector2i(20, 12)}
	for key in echoes:
		_wander_talk(root, "Echo" + String(key).capitalize(), echoes[key], "echo_" + key)
	_sound_area(root, Vector2i(1, 1), Vector2i(22, 14), SoundArea.Ambience.DREAM, SoundArea.Surface.AS_IT_IS)
	finish_stage(root, DREAM_MAP)


func _wander_talk(root: Node, called: String, tile: Vector2i, cue: String) -> DialogueInteractable:
	var node := DialogueInteractable.new()
	node.dialogue = load(WANDER_TALK)
	node.dialogue_title = cue
	node.prompt = "Talk"
	node.sprite_frames = load(SPARKLE)
	place(root, node, called, tile)
	return node


func _oddity(root: Node, called: String, tile: Vector2i, kind: int, cue: String, remarks: Array[String]):
	var thing := TalkingThing.new()
	thing.kind = kind
	thing.dialogue = load(ODDITIES)
	thing.dialogue_title = cue
	thing.remarks = remarks
	place(root, thing, called, tile)


func _label(root: Node, text: String, tile: Vector2i, fades: int):
	var label := MapLabel.new()
	label.text = text
	label.fades_after_days = fades
	place(root, label, "Label" + text.replace(" ", "").replace("'", ""), tile)


func _sound_area(root: Node, tile: Vector2i, size: Vector2i, ambience: int, surface: int):
	var area := SoundArea.new()
	area.size_tiles = size
	area.ambience = ambience
	area.surface = surface
	place(root, area, "Sound%d_%d" % [tile.x, tile.y], tile)


func _dream_zone(root: Node, called: String, tile: Vector2i, size: Vector2i, scale_by: float, drift: Vector2):
	var zone := DreamZone.new()
	zone.size_tiles = size
	zone.figure_scale = scale_by
	zone.drift = drift
	place(root, zone, called, tile)


## --- The Elements (docs/proposals_2026-12-04_elements.md, the designer's answers of 2026-12-10) ---
##
## What fire, water, wind, ice and plasma do on a map, and in a fight on the same ground, a sign to each: dry ground and a fire that
## feeds itself, a lamp gone out and one lit, a deep pond to freeze, water to wade, a sensor to still, a cistern with its lever and a
## cold cellar. The fight is on this very map, so what burns and what is frozen is there in it. Not a puzzle.
const ELEMENTS_FLAG := "elements_cistern_drained"


func stage_elements():
	var c := Carve.new(42, 25)
	c.room(1, 1, 20, 13)            # the yard, under the sky
	c.room(8, 4, 14, 5, "d")        # dry ground
	c.room(2, 9, 8, 12, "W")        # a deep pond
	c.room(2, 8, 8, 8, "w")         # its shallow edge
	# Cover from the Keeper's eyes: where they come in, by the pond and by the lamps. With none he had them 1.4 seconds in.
	c.room(6, 2, 6, 6, "#")
	c.room(11, 8, 11, 10, "#")
	c.put(15, 9, "#")
	c.put(21, 7, ".")
	c.room(22, 1, 40, 11)           # the hall
	c.put(24, 12, ".")
	c.room(22, 13, 40, 23)          # the cellar
	c.room(27, 13, 34, 23, "W")     # its cistern, from wall to wall, shallow along its two sides
	c.room(27, 13, 27, 23, "w")
	c.room(34, 13, 34, 23, "w")
	c.room(15, 14, 15, 16)          # steps down from the yard
	c.room(8, 17, 18, 22)           # the low room, where the cistern's water goes
	c.room(10, 18, 17, 22, "w")
	var terrain = make_terrain("elements", c)
	_lay_the_elements(terrain)
	var root = begin_stage(terrain, "StageElements")
	entry(root, Vector2i(3, 3))
	map_setup(root, ["prometheus", "alithia", "cyrus", "enfina"], ["frost_bottle"], 24)
	var party_setup: Node = root.get_node("MapSetup")
	party_setup.set("paths", {"prometheus": "elemental_conductor"})
	party_setup.set("knows_every_spell", true)
	party_setup.set("place_name", "The Elements")
	var setup = stealth_setup(root, terrain, "Caught among the elements")
	setup.guards_seen_only_in_sight = false
	var dial := Node2D.new()
	dial.set_script(load("res://exploration/DialogueInteractable.gd"))
	dial.set("dialogue", load(LIGHT_TALK))
	dial.set("dialogue_title", "sundial")
	dial.set("only_once", false)
	dial.set("prompt", "Look at the sundial")
	dial.set("interaction_radius", Grid.tiles(1.5))
	dial.set("sprite_frames", load(SPARKLE))
	place(root, dial, "Sundial", Vector2i(5, 5))
	light_sign(root, "SignFire", Vector2i(8, 2), "FIRE. The strip south of here is dry ground (a tile whose Burns is ticked in the TileSet). Aim a move of fire at it from the panel, Prometheus's Burner say, and it catches. Every ten seconds it goes on to what burns beside it, and what has burned for twenty is burnt out. It hurts whoever stands in it and lights up what is round it. In a fight it goes a tile a round.")
	light_sign(root, "SignBurning", Vector2i(16, 2), "A FIRE ALREADY BURNING (a BurningGround node), one that feeds itself. Water, Alithia's Water Spike say, puts it out, with every flame joined to it within three tiles. A wind with an area over it, Prometheus's Wind Swoon, sets that whole area burning. Ask the sundial for a windy day and watch it go the way the wind blows.")
	light_sign(root, "SignLamps", Vector2i(14, 8), "LAMPS. Fire lights the one gone out. Water puts out the lit one, and a guard who notices comes to light it again.")
	var gone_out := lamp(root, Vector2i(12, 10), "LampGoneOut", 5.0)
	gone_out.starts_lit = false
	lamp(root, Vector2i(16, 10), "LampLit", 5.0)
	light_sign(root, "SignPond", Vector2i(10, 8), "WATER AND ICE. The pond's near edge is shallow: it is waded, and whoever comes out of it leaves wet prints for a while, which guards follow. The rest is deep. A move of ice, such as the Frost Bottle everybody has, freezes it for a minute to walk over. In a fight, shallow water costs twice the steps and soaks whoever is in it, plasma runs through it to everybody else there, and ice holds three rounds. Be off it before it goes: it cracks first, and whoever is on it falls in, guards too. The shallows only soak them; nobody swims out of the deep.")
	light_sign(root, "SignKeeper", Vector2i(18, 9), "THE KEEPER has his back to the yard, and looks round it every ten seconds or so; the walls hide you from him. He sees to what is out of place: a lamp gone out, a fire (he beats it out, unless it is one that feeds itself), wet prints on dry ground. He will see you as well: caught, the fight is on this same ground, with whatever is burning or frozen.")
	var keeper = guard(root, "Keeper", "barbarian", Vector2i(19, 12), 0.0)
	# At the hall door's wall, his back to the yard, and only now and then a look round it (PROPOSAL): time to try things in.
	keeper.glance_every = 10.0
	keeper.glance_degrees = 150.0
	keeper.glance_seconds = 2.5
	keeper.display_name = "The Keeper"
	door(root, Vector2i(21, 7), "HallDoor")
	# The hall: a sensor to still, and the fight.
	var sensor = guard(root, "Sensor", "mimic", Vector2i(31, 2))
	sensor.kind = Guard.Kind.SENSOR
	sensor.display_name = "A Sensor"
	sensor.sense_tiles = 3.0
	sensor.can_be_taken_down = false
	light_sign(root, "SignSensor", Vector2i(27, 2), "PLASMA. The sensor feels magic near it: somebody Invisible, or the familiar. A move of plasma at it, Prometheus's Storm Cloud say, stills it for twenty seconds.")
	var fight := EncounterDefinition.new()
	fight.display_name = "A Fight Among the Elements"
	fight.terrain_scene = ResourceLoader.load(terrain, "", ResourceLoader.CACHE_MODE_REPLACE)
	fight.skip_deployment = true
	var spawns: Array[SpawnDefinition] = []
	var who := ["enfina", "cyrus", "alithia", "prometheus"]
	for i in who.size():
		var one := SpawnDefinition.new()
		one.combatant_key = who[i]
		one.position = Vector2i(10 + i, 7)
		one.level = 24
		spawns.append(one)
	for foe in [["barbarian", Vector2i(4, 8)], ["rat", Vector2i(6, 8)], ["rat", Vector2i(7, 7)], ["ranger", Vector2i(3, 6)]]:
		var one := SpawnDefinition.new()
		one.combatant_key = foe[0]
		one.side = 1
		one.position = foe[1]
		one.level = 18
		spawns.append(one)
	fight.spawns = spawns
	fight.fighters.assign(who)
	var fight_path := OUT + "elements_fight.tres"
	ResourceSaver.save(fight, fight_path)
	var marker := EncounterInteractable.new()
	marker.encounter = load(fight_path)
	marker.trigger_id = ""
	marker.set("prompt", "Start a fight in the yard")
	marker.set("interaction_radius", Grid.tiles(1.5))
	marker.set("sprite_frames", load(SPARKLE))
	place(root, marker, "FightMarker", Vector2i(36, 6))
	light_sign(root, "SignFight", Vector2i(34, 7), "A FIGHT on this very ground: it is in the yard, by the pond, and whatever you have set burning or frozen there is burning or frozen in it. Prometheus's Element Up, a secondary action, raises his next move to its upgraded element: Burner to plasma, which leaves Ionized.")
	# The cellar: cold, and flooded from wall to wall until its lever is pulled.
	light_sign(root, "SignCellar", Vector2i(24, 14), "A COLD PLACE (an AmbientArea's Climate, or a whole map's MapSetup): Frozen and Glaciated last a turn longer here. Hot and Damp places have their own.")
	var lever := Node2D.new()
	lever.set_script(load("res://exploration/ExamineInteractable.gd"))
	lever.set("text", "The lever goes over with a groan.")
	lever.set("prompt", "Pull the lever")
	lever.set("sets_flag", ELEMENTS_FLAG)
	lever.set("toggles_flag", true)
	lever.set("only_once", false)
	lever.set("interaction_radius", Grid.tiles(1.25))
	lever.set("sprite_frames", load(SPARKLE))
	place(root, lever, "Lever", Vector2i(24, 18))
	light_sign(root, "SignSluice", Vector2i(24, 21), "A SLUICE (a Sluice node, over the water it empties). Pull the lever and the cistern drains; pull it again and it fills. Every drain is heard eight tiles off, leaves the floor wet for a minute (wet prints, short fires, floor to freeze) and a dark line on the walls. This one has all four of the choices on its node ticked: something was hidden under the water, the water comes up again in the low room under the yard, leaves and planks float on it with fish left behind, and there is a grate.")
	# What the water hides (Hides What Is Under).
	var box := Node2D.new()
	box.set_script(load("res://exploration/ExamineInteractable.gd"))
	box.set("text", "An iron box, wedged in here since before the water. Whatever was written on the paper in it, the water has read.")
	box.set("prompt", "Look in the box")
	box.set("only_once", false)
	box.set("interaction_radius", Grid.tiles(1.25))
	box.set("sprite_frames", load(SPARKLE))
	place(root, box, "SunkenBox", Vector2i(32, 20))
	# The low room, which the cistern's water comes up in.
	light_sign(root, "SignLowRoom", Vector2i(9, 17), "WHERE THE WATER GOES (the cistern's Flows Into). Drain the cistern and this room floods: the fire goes out, and the watchman finds somewhere dry to stand. Fill the cistern and it is dry again.")
	var watchman = guard(root, "Watchman", "ranger", Vector2i(16, 21), 0.0)
	watchman.display_name = "The Watchman"
	# A fight with the cistern between the two sides, and the lever to pull in it.
	var cellar_fight := EncounterDefinition.new()
	cellar_fight.display_name = "A Fight Across the Cistern"
	cellar_fight.terrain_scene = fight.terrain_scene
	cellar_fight.skip_deployment = true
	var across: Array[SpawnDefinition] = []
	for i in who.size():
		var one := SpawnDefinition.new()
		one.combatant_key = who[i]
		one.position = [Vector2i(25, 16), Vector2i(24, 17), Vector2i(23, 20), Vector2i(23, 15)][i]
		one.level = 24
		across.append(one)
	for foe in [["barbarian", Vector2i(34, 17)], ["rat", Vector2i(34, 20)], ["rat", Vector2i(26, 22)], ["ranger", Vector2i(37, 18)]]:
		var one := SpawnDefinition.new()
		one.combatant_key = foe[0]
		one.side = 1
		one.position = foe[1]
		one.level = 18
		across.append(one)
	cellar_fight.spawns = across
	cellar_fight.fighters.assign(who)
	var cellar_path := OUT + "elements_cellar_fight.tres"
	ResourceSaver.save(cellar_fight, cellar_path)
	var cellar_marker := EncounterInteractable.new()
	cellar_marker.encounter = load(cellar_path)
	cellar_marker.trigger_id = ""
	cellar_marker.set("prompt", "Start a fight by the lever")
	cellar_marker.set("interaction_radius", Grid.tiles(1.5))
	cellar_marker.set("sprite_frames", load(SPARKLE))
	place(root, cellar_marker, "CellarFight", Vector2i(23, 23))
	light_sign(root, "SignCellarFight", Vector2i(25, 23), "A FIGHT WITH A LEVER IN IT. The cistern lies between the two sides. Whoever stands beside the lever has Pull Lever, a secondary action: the water goes over two rounds, the edges first, and draws whoever is wading a tile towards the drain each time. What changes next round is marked on the board. Pulled again, it comes back, and carries off whoever is standing in the middle.")
	goal(root, Vector2i(39, 18), 10, "s10_goal")
	finish_stage(root, OUT + "elements.tscn")


## What belongs to the ground itself, so a fight on it has it too: the fire that feeds itself, the cistern's sluice, and the roofs.
func _lay_the_elements(terrain_path: String):
	var base: PackedScene = ResourceLoader.load(terrain_path, "", ResourceLoader.CACHE_MODE_REPLACE)
	var root = base.instantiate()
	place(root, BurningGround.new(), "Fire", Vector2i(17, 4))
	var sluice := Sluice.new()
	sluice.size_tiles = Vector2i(8, 11)
	sluice.flag = ELEMENTS_FLAG
	sluice.hides_what_is_under = true
	sluice.flows_into = NodePath("../LowRoom")
	sluice.things_afloat = 8
	sluice.fish_left = 2
	sluice.grate = true
	place(root, sluice, "Sluice", Vector2i(27, 13))
	# Where its water comes up: painted as water, and dry until then.
	var low := Sluice.new()
	low.size_tiles = Vector2i(8, 5)
	place(root, low, "LowRoom", Vector2i(10, 18))
	place(root, BurningGround.new(), "LowFire", Vector2i(12, 20))
	ambient_area(root, Vector2i(7, 14), "LowRoof", Vector2i(13, 10), Light.Ambient.INTERIOR)
	light_source(root, Vector2i(18, 17), "LowLamp", 3.0, 7.0, Color(1.0, 0.86, 0.6), true)
	ambient_area(root, Vector2i(21, 0), "HallRoof", Vector2i(21, 13), Light.Ambient.INTERIOR)
	var cellar := ambient_area(root, Vector2i(21, 13), "Cellar", Vector2i(21, 12), Light.Ambient.INTERIOR)
	cellar.climate = Light.Climate.COLD
	light_source(root, Vector2i(25, 5), "HallLamp", 3.0, 7.0, Color(1.0, 0.86, 0.6), true)
	light_source(root, Vector2i(37, 9), "HallLampEast", 3.0, 7.0, Color(1.0, 0.86, 0.6), true)
	light_source(root, Vector2i(23, 20), "CellarLamp", 3.0, 7.0, Color(0.8, 0.9, 1.0), false)
	light_source(root, Vector2i(38, 15), "CellarLampEast", 3.0, 7.0, Color(0.8, 0.9, 1.0), false)
	_save(root, terrain_path)


## --- Carving ---

class Carve:
	var cells: Array = []
	var width := 0

	func _init(w: int, h: int):
		width = w
		for y in h:
			var row := []
			row.resize(w)
			row.fill("#")
			cells.append(row)

	## Floor - or `ch` - over the rectangle from (x0, y0) to (x1, y1), inclusive.
	func room(x0: int, y0: int, x1: int, y1: int, ch := "."):
		for y in range(y0, y1 + 1):
			for x in range(x0, x1 + 1):
				cells[y][x] = ch

	func put(x: int, y: int, ch: String):
		cells[y][x] = ch

	func rows() -> PackedStringArray:
		var out := PackedStringArray()
		for row in cells:
			out.append("".join(row))
		return out


## --- Scenes ---

func tile_position(tile: Vector2i) -> Vector2:
	return Vector2(tile) * Grid.TILE_SIZE + Grid.HALF_TILE


## Saves the map alone - what the fight is played on.
func make_terrain(stage: String, carve: Carve) -> String:
	var root := Node2D.new()
	root.name = stage.capitalize().replace(" ", "") + "Terrain"
	var tiles := TileMap.new()
	tiles.name = "TileMap"
	tiles.tile_set = load(TILESET)
	root.add_child(tiles)
	tiles.owner = root
	StagePainter.paint(tiles, carve.rows())
	var grid := Node2D.new()
	grid.name = "Grid"
	grid.set_script(load(GRID))
	root.add_child(grid)
	grid.owner = root
	var path = OUT + stage + "_terrain.tscn"
	_save(root, path)
	print("\n%s\n%s" % [path, "\n".join(carve.rows())])
	return path


## The map with everything on it: the terrain placed in it as an instance, so
## the stage and the fight share one map - change the terrain, and both change.
func begin_stage(terrain_path: String, name: String) -> Node2D:
	var root := Node2D.new()
	root.name = name
	var base: PackedScene = ResourceLoader.load(terrain_path, "", ResourceLoader.CACHE_MODE_REPLACE)
	var terrain = base.instantiate()
	terrain.name = "Terrain"
	root.add_child(terrain)
	# Only the instance itself belongs to the stage; what is inside it stays
	# the terrain's, which is what makes it saved as a reference, not a copy.
	terrain.owner = root
	return root


func finish_stage(root: Node, path: String):
	_save(root, path)


func _save(root: Node, path: String):
	var packed := PackedScene.new()
	var err = packed.pack(root)
	if err != OK:
		push_error("Could not pack %s: %d" % [path, err])
	err = ResourceSaver.save(packed, path)
	if err != OK:
		push_error("Could not save %s: %d" % [path, err])
	root.free()


func place(root: Node, node: Node2D, called: String, tile: Vector2i) -> Node2D:
	node.name = called
	node.position = tile_position(tile)
	root.add_child(node)
	node.owner = root
	return node


func entry(root: Node, tile: Vector2i):
	var point := Marker2D.new()
	point.set_script(load("res://exploration/EntryPoint.gd"))
	point.set("entry_name", "start")
	place(root, point, "EntryPoint", tile)


func map_setup(root: Node, members: Array[String], carries: Array[String] = [], level: int = 10, also: Dictionary = {}):
	var setup := Node.new()
	setup.name = "MapSetup"
	setup.set_script(load("res://exploration/MapSetup.gd"))
	setup.set("members", members)
	setup.set("level", level)
	if not also.is_empty():
		setup.set("also_carries", also)
	setup.set("asks_for_paths", false)
	setup.set("empty_handed", true)
	if not carries.is_empty():
		setup.set("everyone_carries", carries)
	root.add_child(setup)
	setup.owner = root


func stealth_setup(root: Node, terrain_path: String, fight_name: String) -> StealthSetup:
	var setup := StealthSetup.new()
	setup.name = "StealthSetup"
	setup.battle_terrain = ResourceLoader.load(terrain_path, "", ResourceLoader.CACHE_MODE_REPLACE)
	setup.fight_name = fight_name
	# Every stage: guards seen only when he could see them, so Cat's Ears (Q)
	# is worth having.
	setup.guards_seen_only_in_sight = true
	root.add_child(setup)
	setup.owner = root
	return setup


func waypoint(root: Node, called: String, tile: Vector2i):
	var point := Waypoint.new()
	point.point_name = called
	place(root, point, "Waypoint_" + called, tile)


func guard(root: Node, called: String, key: String, tile: Vector2i, facing: float = 0.0, patrol: Array[String] = []) -> Guard:
	var watcher := Guard.new()
	watcher.combatant_key = key
	watcher.level = 10
	watcher.facing_degrees = facing
	watcher.patrol = patrol
	watcher.back_and_forth = true
	place(root, watcher, called, tile)
	return watcher


func hiding_spot(root: Node, tile: Vector2i, index: int):
	var spot := HidingSpot.new()
	# A stack of planks from the tileset to crouch behind.
	var crate := AtlasTexture.new()
	crate.atlas = load(ATLAS)
	crate.region = Rect2(4 * Grid.TILE_SIZE, 0, Grid.TILE_SIZE, Grid.TILE_SIZE)
	spot.look = crate
	spot.look_scale = 0.8
	place(root, spot, "HidingSpot%d" % index, tile)


func talk(root: Node, called: String, tile: Vector2i, cue: String, prompt: String, automatic := false) -> Node2D:
	var node := Node2D.new()
	node.set_script(load("res://exploration/DialogueInteractable.gd"))
	node.set("dialogue", load(TALK))
	node.set("dialogue_title", cue)
	node.set("only_once", true)
	node.set("automatic", automatic)
	node.set("prompt", prompt)
	node.set("interaction_radius", Grid.tiles(1.25))
	if not automatic:
		node.set("sprite_frames", load(SPARKLE))
	return place(root, node, called, tile)


func goal(root: Node, tile: Vector2i, stage: int, cue: String) -> StealthGoal:
	var exit := StealthGoal.new()
	exit.completed_flag = "stage%d_done" % stage
	exit.ghost_flag = "stage%d_ghost" % stage
	exit.dialogue = load(TALK)
	exit.dialogue_title = cue
	exit.interaction_radius = Grid.tiles(0.9)
	exit.sprite_frames = load(SPARKLE)
	# Played on their own from the title screen, so they go back to its list.
	exit.ends_at_menu = true
	place(root, exit, "Goal", tile)
	return exit


func door(root: Node, tile: Vector2i, called: String, locked_by: String = "", locked_message: String = "") -> StealthDoor:
	var shut := StealthDoor.new()
	shut.requires_flag = locked_by
	if locked_message != "":
		shut.locked_message = locked_message
	place(root, shut, called, tile)
	return shut


func lamp(root: Node, tile: Vector2i, called: String, reach: float) -> Lamp:
	var light := Lamp.new()
	light.light_tiles = reach
	place(root, light, called, tile)
	return light


func noisy(root: Node, tile: Vector2i, called: String, size: Vector2i, kind: NoisyFloor.Kind) -> NoisyFloor:
	var ground := NoisyFloor.new()
	ground.size_tiles = size
	ground.kind = kind
	place(root, ground, called, tile)
	return ground


## Something to read that says something - a duty roster - setting `flag`.
func notice(root: Node, called: String, tile: Vector2i, text: String, flag: String) -> Node2D:
	var node := Node2D.new()
	node.set_script(load("res://exploration/ExamineInteractable.gd"))
	node.set("text", text)
	node.set("prompt", "Read")
	node.set("sets_flag", flag)
	node.set("interaction_radius", Grid.tiles(1.25))
	node.set("sprite_frames", load(SPARKLE))
	return place(root, node, called, tile)


func pickup(root: Node, tile: Vector2i, called: String, item_key: String, flag: String) -> StealthPickup:
	var thing := StealthPickup.new()
	thing.item_key = item_key
	thing.taken_flag = flag
	place(root, thing, called, tile)
	return thing


func plant_spot(root: Node, tile: Vector2i, called: String, item_key: String, flag: String) -> PlantSpot:
	var spot := PlantSpot.new()
	spot.item_key = item_key
	spot.planted_flag = flag
	place(root, spot, called, tile)
	return spot


func supper(root: Node, tile: Vector2i, called: String, eater: String, after: float) -> Edible:
	var food := Edible.new()
	food.eater = eater
	food.eaten_after_seconds = after
	place(root, food, called, tile)
	return food


func objective(root: Node, called: String, kind: StealthObjective.Kind, description: String, flag: String = "", item_key: String = ""):
	var goal := StealthObjective.new()
	goal.name = called
	goal.kind = kind
	goal.description = description
	goal.flag = flag
	goal.item_key = item_key
	root.add_child(goal)
	goal.owner = root


func light_source(root: Node, tile: Vector2i, called: String, bright: float, dim: float, colour: Color, flickers: bool = true, opening: bool = false) -> LightSource:
	var source := LightSource.new()
	source.bright_tiles = bright
	source.dim_tiles = dim
	source.colour = colour
	source.flickers = flickers
	source.opening = opening
	place(root, source, called, tile)
	return source


func ambient_area(root: Node, tile: Vector2i, called: String, size: Vector2i, ambient: int) -> AmbientArea:
	var area := AmbientArea.new()
	area.size_tiles = size
	area.ambient = ambient
	place(root, area, called, tile)
	# Its corner is the corner of the tile, not the middle of it.
	area.position = Vector2(tile) * Grid.TILE_SIZE
	return area


## A sign that says what something is and how to make one. Read as often as anybody likes.
func light_sign(root: Node, called: String, tile: Vector2i, text: String) -> Node2D:
	var node := Node2D.new()
	node.set_script(load("res://exploration/ExamineInteractable.gd"))
	node.set("text", text)
	node.set("prompt", "Read")
	node.set("repeatable", true)
	node.set("interaction_radius", Grid.tiles(1.25))
	node.set("sprite_frames", load(SPARKLE))
	return place(root, node, called, tile)


## --- The stages ---


## 9. Light (the designer, 2026-11-07: "Make a stage where I can see all the light capabilities and
## feature"): nothing to solve, and nobody who minds being looked at. The yard goes by the sun, and a
## sundial runs the clock; the hall has a roof and windows; the cellar is dark but for what is
## brought into it. A fight down there is for what only happens in a fight.
func stage_light():
	var c := Carve.new(50, 30)
	c.room(1, 8, 17, 22)            # the yard
	c.room(18, 15, 18, 15)          # into the hall
	c.room(19, 8, 31, 22)           # the hall
	c.room(32, 15, 32, 15)          # down to the cellar
	c.room(33, 4, 48, 26)           # the cellar
	# A store off the yard's north wall, for a door that faces us (the designer, 2026-11-14: a door "on the north or south of a
	# building"; the hall's two are in walls we look along).
	c.room(5, 4, 7, 6)
	c.room(6, 7, 6, 7)
	# Raised ground in the yard's corner, to see depth by (Depth): a terrace three by two, which Cyrus climbs in a fight, and a
	# barrel beside it for a thing that only stands on the ground.
	c.room(14, 18, 16, 19, "r")
	c.put(13, 18, "b")
	# A stone planter for the yard's tree to stand in (a DepthPiece: _light_the_stage).
	c.put(9, 11, "r")
	# Two gateposts south of where the party comes in, for an arch over the way between them.
	c.put(2, 17, "#")
	c.put(4, 17, "#")
	for pillar in [[6, 11, "b"], [12, 11, "b"], [6, 19, "b"], [12, 19, "b"],
			[24, 12, "b"], [27, 12, "o"], [24, 18, "o"], [27, 18, "b"],
			[37, 10, "b"], [41, 10, "o"], [45, 10, "b"], [37, 15, "o"], [41, 15, "b"], [45, 15, "o"], [37, 20, "b"], [41, 20, "o"], [45, 20, "b"]]:
		c.put(pillar[0], pillar[1], pillar[2])
	var terrain = make_terrain("stealth_9", c)
	_light_the_stage(terrain)
	var root = begin_stage(terrain, "Stage9Light")
	entry(root, Vector2i(3, 15))
	map_setup(root, ["alithia", "cyrus", "prometheus", "enfina"], [], 64)
	var party_setup: Node = root.get_node("MapSetup")
	party_setup.set("paths", {"alithia": "illusory_shepherd"})
	party_setup.set("knows_every_spell", true)
	var setup = stealth_setup(root, terrain, "A fight on the Light stage")
	setup.guards_seen_only_in_sight = false
	# The yard: the sun, and the clock.
	var dial := Node2D.new()
	dial.set_script(load("res://exploration/DialogueInteractable.gd"))
	dial.set("dialogue", load(LIGHT_TALK))
	dial.set("dialogue_title", "sundial")
	dial.set("only_once", false)
	dial.set("prompt", "Look at the sundial")
	dial.set("interaction_radius", Grid.tiles(1.5))
	dial.set("sprite_frames", load(SPARKLE))
	place(root, dial, "Sundial", Vector2i(9, 15))
	light_sign(root, "SignOutdoors", Vector2i(5, 9), "THE SUN. A map's MapSetup says what it is by itself: its Ambient (Outdoors, Interior, Underground) and, for Outdoors, its Time Of Day and No Moon. By day everything is a Bright Area; at dusk and dawn a Dim Area; at night a Dim Area under a moon and a Dark Area without one. The colour of the whole picture goes round with the clock: gold at dusk, blue at night, grey at dawn. Watch the shadows under the party lean as it does. The sundial runs the clock.")
	light_sign(root, "SignLamp", Vector2i(13, 9), "A LAMP (a Lamp node on a watched map): it can be put out, with E beside it, and guards notice that. Its Light Tiles are how far it reaches. Best seen after dark: ask the sundial for night.")
	lamp(root, Vector2i(14, 12), "YardLamp", 5.0)
	light_sign(root, "SignColours", Vector2i(5, 21), "LIGHT SOURCES (a LightSource node): Bright Tiles and Dim Tiles, a Colour, Flickers or steady, and whether it is lit to begin with. Each is a real light with real shadows: these two, after dark, either side of a post. Walls and barrels stop them, because a tile's Blocks says so.")
	# The hall: a roof, and windows in it.
	light_sign(root, "SignRoof", Vector2i(20, 14), "A ROOF (an AmbientArea node): part of a map with an Ambient of its own. Its corner is where the node stands, and it reaches Size Tiles right and down. This one is Interior: a Dim Area, whatever the hour, unless something lights it.")
	light_sign(root, "SignWindows", Vector2i(21, 9), "WINDOWS (a LightSource with Opening ticked): it lets in only what the sun gives. All of it by day, only enough for a Dim Area at dusk and dawn, nothing at night. Shafts of light slant in from it, leaning with the hour. Ask the sundial for a day going round from in here.")
	light_sign(root, "SignFire", Vector2i(23, 16), "A FLAME: it flickers, embers go up from it, and dust hangs in other light. Stand the party round it and each figure's shadow points away from it. The barrels throw shadows across the floor, and any light eases on and off rather than snapping.")
	# The cellar: dark, but for what is brought into it.
	light_sign(root, "SignDark", Vector2i(34, 15), "THE DARK (an AmbientArea, or a whole map, set Underground). Colours drain away, fog drifts, and whoever stands in it has only a faint rim. Anybody in it is invisible to whoever cannot see in the dark, unless right beside them. Tab to Cyrus, who has Cat Eyes: he sees the dark as a grey half-light, and whoever stands in it.")
	pickup(root, Vector2i(35, 17), "Lantern", "lantern", "stage9_lantern")
	light_sign(root, "SignLantern", Vector2i(34, 18), "A LANTERN, on the floor here: whoever has one in their Baldric lights the way as they go, and is seen coming. It is no item to use in a fight, and it lights up a fight just the same.")
	light_sign(root, "SignColour2", Vector2i(41, 5), "Two more colours among the pillars, to show how the shadows cross: one steady, one flickering.")
	light_sign(root, "SignWater", Vector2i(12, 14), "WATER, WIND AND THE REST. The pond is a WaterPatch: it ripples the way the wind blows, foams at its edges, rings in the rain, and the sun glints on it on the side where the sun stands. It is only to look at; what can be walked on is the tiles' Blocks, as ever. The banner and the washing are WindBanners and the hall's chimney a ChimneySmoke: they stream and lean with the wind, and a flame out here smokes the same way. Ask the sundial for the rest: blossom or leaves on the wind in spring and autumn, birds' shadows by day, lamps mirrored in the wet after rain and glowing after dark, low mist by the pond at night, far lightning on a close summer night before a storm, and at dawn or dusk, now and then, the light stepping into pixels for a moment.")
	light_sign(root, "SignDepth", Vector2i(13, 20), "DEPTH. High ground (a tile whose Blocks stops a walker and not a flier, like this terrace) is drawn raised, with a face under its edge and a shadow off it that leans with the sun; walls stand taller still. A barrel is high ground too, but a thing standing on the floor (its tile's Stands, in the TileSet): it is drawn bigger where it stands, not lifted. Whoever stands behind something raised is seen through it, in a round patch. In a fight, whoever climbs up is drawn up there: Cyrus climbs anywhere. A tile's Lift, in the TileSet, says how high one kind of tile is drawn, or below 0 that it never is. Nothing of it changes who can see, reach or walk where.")
	# A door in each way through the hall's walls, to open and shut (the designer, 2026-11-14).
	door(root, Vector2i(18, 15), "HallDoor")
	door(root, Vector2i(32, 15), "CellarDoor")
	door(root, Vector2i(6, 7), "StoreDoor")
	light_sign(root, "SignLayers", Vector2i(7, 13), "LAYERS (a DepthPiece node, placed on a tile). In Front, it is drawn over everybody, as high as its Height says: the tree here, the balcony on the hall's wall, the arch over the gate south of where you came in, and the hall's roof. Whoever you can see under one is seen through it, in a round patch; a Roof fades away whole when one of the party is under it or within two tiles, so a room reads as indoors until you walk in. Behind, with Everywhere ticked, it is drawn wherever nothing is painted, all round the map and with no end: the town far below. Walk about and watch the tree's crown and the town move against the ground (Moves). Each has a Picture slot for the artist; these are placeholders. The doors are real doors: E opens and shuts them. The store's, north of the yard, faces you; the hall's and the cellar's are in walls you look along, so each is seen edge on shut, and open lies back against the side of its way. Nothing of the layers changes who can see, reach or walk where.")
	for point in [["round_a", Vector2i(35, 12)], ["round_b", Vector2i(47, 12)], ["round_c", Vector2i(47, 24)], ["round_d", Vector2i(35, 24)]]:
		waypoint(root, point[0], point[1])
	var torch = guard(root, "TorchBearer", "barbarian", Vector2i(35, 12), 0.0, ["round_a", "round_b", "round_c", "round_d"])
	torch.display_name = "Torch Bearer"
	torch.back_and_forth = false
	torch.level = 64
	torch.carries_light_tiles = 7.0
	torch.minds_his_own_business = true
	torch.can_be_taken_down = false
	# He talks to himself on his round, a line now and then while the party is near (MapLife, Chatter; the proposals of 2026-11-16,
	# section 11: "a city's people with bubbles of their own"). Placeholder lines, for the designer's own.
	var chatter := map_life(root, "TorchBearerChatter", Vector2i(35, 12), MapLife.Kind.CHATTER, Vector2i(1, 1), 1)
	chatter.lines = PackedStringArray(["Another round, another night.", "Who keeps leaving that door open?", "Cold down by the cellar.", "Quiet. Too quiet."])
	chatter.speaker = NodePath("../TorchBearer")
	light_sign(root, "SignTorch", Vector2i(34, 11), "A GUARD WITH A TORCH (a Guard's Carries Light Tiles): it lights the ground round him as he walks, and the light glides after him. This one is set to Minds His Own Business, so he can be looked at; knock an ordinary one out and it goes out.")
	var ward = guard(root, "Ward", "mimic", Vector2i(46, 25))
	ward.kind = Guard.Kind.WARD
	ward.display_name = "A Ward"
	ward.can_be_taken_down = false
	# Here to be looked at: alone, they would raise an alarm nobody came to.
	ward.minds_his_own_business = true
	var sensor = guard(root, "Sensor", "mimic", Vector2i(44, 25))
	sensor.kind = Guard.Kind.SENSOR
	sensor.display_name = "A Sensor"
	sensor.sense_tiles = 0.5
	sensor.can_be_taken_down = false
	sensor.minds_his_own_business = true
	var trap := MagicTrap.new()
	trap.flag = "stage9_glyph"
	place(root, trap, "Glyph", Vector2i(42, 25))
	light_sign(root, "SignMagic", Vector2i(43, 23), "Alithia's DETECT MAGIC, from the panel (Spells): for five minutes every ward, magic sensor and magical trap on the map has a ring round it, wherever it is. Her ARCANE EYE, through the Gates of Mnemosyne, is an eye to steer that nothing notices. Mind the glyph: it fires.")
	# The fight.
	var fight_ground = make_terrain("stealth_9_fight", _light_fight_layout())
	var fight_terrain := _light_fight_terrain(fight_ground)
	var fight := EncounterDefinition.new()
	fight.display_name = "A Fight in the Dark"
	fight.terrain_scene = fight_terrain
	fight.ambient = Light.Ambient.UNDERGROUND
	fight.skip_deployment = true
	var spawns: Array[SpawnDefinition] = []
	var at := [Vector2i(3, 5), Vector2i(3, 7), Vector2i(4, 9), Vector2i(3, 11)]
	var who := ["cyrus", "alithia", "prometheus", "enfina"]
	for i in who.size():
		var one := SpawnDefinition.new()
		one.combatant_key = who[i]
		one.position = at[i]
		one.level = 64
		spawns.append(one)
	for foe in [["rat", Vector2i(15, 5)], ["rat", Vector2i(16, 6)], ["sorcerer", Vector2i(17, 9)], ["barbarian", Vector2i(15, 12)], ["brazier", Vector2i(10, 8)], ["powder_keg", Vector2i(13, 9)]]:
		var one := SpawnDefinition.new()
		one.combatant_key = foe[0]
		one.side = 1
		one.position = foe[1]
		one.level = 30
		spawns.append(one)
	fight.spawns = spawns
	fight.fighters.assign(who)
	var fight_path := OUT + "stealth_9_fight.tres"
	ResourceSaver.save(fight, fight_path)
	var marker := EncounterInteractable.new()
	marker.encounter = load(fight_path)
	marker.trigger_id = ""
	marker.set("prompt", "Start the fight in the dark")
	marker.set("interaction_radius", Grid.tiles(1.5))
	marker.set("sprite_frames", load(SPARKLE))
	place(root, marker, "FightMarker", Vector2i(47, 5))
	light_sign(root, "SignFight", Vector2i(46, 6), "A FIGHT, Underground, for what only happens in one. Fire and lightning light the way as they fly, and flare where they land. Somebody burning gives light, as does burning ground. Prometheus's Light Void and Alithia's Phantom Wall take it away: a Phantom Wall stops light as a wall does. His Illusory Dragon gives light, though it is not there. Break the brazier and watch its light ease out. Rats will not walk beside fire. Prometheus knows every spell here, and Alithia has the Illusory Shepherd's. Right click what a tether holds to end it.")
	# Shifts (an Hours under each Guard; the designer, 2026-11-19: "Change while I watch"): a day watch and a night watch keep one post
	# by the hall's north wall, facing it, and the shift changes at the cellar door, where they come up from below and go down.
	var changeover := Marker2D.new()
	place(root, changeover, "ShiftChange", Vector2i(31, 15))
	shift_watch(root, "DayWatch", "barbarian", Vector2i(30, 9), true, changeover)
	shift_watch(root, "NightWatch", "ranger", Vector2i(30, 9), false, changeover)
	light_sign(root, "SignShifts", Vector2i(22, 13), "SHIFTS (an Hours under a Guard). Two guards keep the post by the north wall over there, one by day and one by night. At dusk and at dawn the one going off walks to the cellar door - his Hours' Elsewhere, where the shift changes - and is gone, and the other comes up from it to the post. Off his shift a guard is not on the map at all. Run the sundial on to dusk or dawn, and watch.")
	goal(root, Vector2i(2, 9), 9, "s9_goal")
	finish_stage(root, OUT + "stealth_9.tscn")


## A guard keeping a shift at `post`, facing north: by day and dawn, or by dusk and night, changing over at `changeover` (an Hours
## under him, its Elsewhere).
func shift_watch(root: Node, called: String, key: String, post: Vector2i, by_day: bool, changeover: Node2D) -> Guard:
	var watcher := guard(root, called, key, post, -90.0)
	var hours := Hours.new()
	hours.name = "Hours"
	hours.by_day = by_day
	hours.at_dawn = by_day
	hours.at_dusk = not by_day
	hours.at_night = not by_day
	watcher.add_child(hours)
	hours.owner = root
	hours.elsewhere = hours.get_path_to(changeover)
	return watcher


## What lights the stage, on its terrain: the map and a fight walked into from it are lit the same.
func _light_the_stage(terrain_path: String):
	var base: PackedScene = ResourceLoader.load(terrain_path, "", ResourceLoader.CACHE_MODE_REPLACE)
	var root = base.instantiate()
	var flame := Color(1.0, 0.74, 0.42)
	light_source(root, Vector2i(3, 19), "RedLight", 1.5, 5.0, Color(1.0, 0.3, 0.25), true)
	light_source(root, Vector2i(9, 19), "BlueLight", 1.5, 5.0, Color(0.35, 0.55, 1.0), false)
	ambient_area(root, Vector2i(19, 7), "HallRoof", Vector2i(13, 17), Light.Ambient.INTERIOR)
	light_source(root, Vector2i(23, 8), "WindowWest", 2.0, 5.0, Color(1.0, 0.95, 0.82), false, true)
	light_source(root, Vector2i(28, 8), "WindowEast", 2.0, 5.0, Color(1.0, 0.95, 0.82), false, true)
	light_source(root, Vector2i(25, 15), "HallFire", 2.0, 6.0, flame, true)
	ambient_area(root, Vector2i(33, 3), "CellarRock", Vector2i(17, 25), Light.Ambient.UNDERGROUND)
	light_source(root, Vector2i(39, 6), "GreenLight", 1.5, 4.5, Color(0.35, 1.0, 0.5), false)
	light_source(root, Vector2i(43, 6), "VioletLight", 1.5, 4.5, Color(0.72, 0.42, 1.0), true)
	# Water, cloth and smoke in the yard, to see the weather move them (LightView "More to look at").
	var pond := WaterPatch.new()
	pond.size_tiles = Vector2i(4, 2)
	place(root, pond, "Pond", Vector2i(13, 13))
	place(root, WindBanner.new(), "YardBanner", Vector2i(16, 9))
	var washing := WindBanner.new()
	washing.kind = WindBanner.Kind.WASHING_LINE
	washing.cloth = Color(0.62, 0.22, 0.2)
	place(root, washing, "Washing", Vector2i(2, 12))
	place(root, ChimneySmoke.new(), "HallChimney", Vector2i(29, 8))
	# Life about the place (MapLife; the proposals of 2026-11-16, section 11): birds pecking in the yard, grass by the gate and along
	# the pond, and a cat on the yard's north wall.
	map_life(root, "YardBirds", Vector2i(10, 15), MapLife.Kind.BIRDS, Vector2i(3, 2), 5)
	map_life(root, "GrassByTheGate", Vector2i(1, 15), MapLife.Kind.GRASS, Vector2i(2, 2), 9)
	map_life(root, "GrassByThePond", Vector2i(13, 15), MapLife.Kind.GRASS, Vector2i(4, 1), 8)
	map_life(root, "WallCat", Vector2i(11, 7), MapLife.Kind.CAT, Vector2i(1, 1), 1)
	# Layers over and under the ground (DepthPiece; docs/depth_on_maps.md): a roof over the hall, resting on its walls, which fades
	# as the party comes near; an arch over the way between the yard's two gateposts, which faces us (over a way through a wall
	# that runs north to south an arch shows only its top, and the designer took it for a door, 2026-11-14: those two ways have
	# real doors now, stage_light); a tree in the yard's planter; a balcony on the hall's wall; and the town far below, wherever
	# nothing is painted, all round the map.
	depth_piece(root, "RoofOverHall", Vector2i(19, 8), DepthPiece.Kind.ROOF, Vector2i(13, 15))
	depth_piece(root, "YardGate", Vector2i(3, 17), DepthPiece.Kind.ARCH, Vector2i(1, 1))
	var tree := depth_piece(root, "YardTree", Vector2i(9, 11), DepthPiece.Kind.TREE, Vector2i(3, 3))
	tree.height = 300.0
	var balcony := depth_piece(root, "HallBalcony", Vector2i(16, 20), DepthPiece.Kind.BALCONY, Vector2i(2, 3))
	# Three quarters of the way up the hall's wall.
	balcony.height = Depth.WALL_LIFT * 0.75
	# The next steps of depth (the proposals of 2026-11-16, section 4): one of each thing that stands, along the yard's south side,
	# and a bough at the screen's edge over its south-west corner. Placeholders until the artist has pictures for them; they stop
	# nobody, being only to look at.
	depth_piece(root, "YardCrate", Vector2i(6, 21), DepthPiece.Kind.CRATE, Vector2i(1, 1))
	depth_piece(root, "YardPillar", Vector2i(8, 21), DepthPiece.Kind.PILLAR, Vector2i(1, 1))
	depth_piece(root, "YardStatue", Vector2i(10, 21), DepthPiece.Kind.STATUE, Vector2i(1, 1))
	depth_piece(root, "YardLampPost", Vector2i(12, 21), DepthPiece.Kind.LAMP_POST, Vector2i(1, 1))
	depth_piece(root, "YardRailing", Vector2i(5, 19), DepthPiece.Kind.RAILING, Vector2i(2, 1))
	depth_piece(root, "YardBough", Vector2i(0, 20), DepthPiece.Kind.EDGE, Vector2i(4, 4))
	var town := depth_piece(root, "TownBelow", Vector2i(0, 0), DepthPiece.Kind.BACKDROP, Vector2i(1, 1))
	town.layer = DepthPiece.Layer.BEHIND
	town.everywhere = true
	_save(root, terrain_path)


## Life about the place on `tile`: birds, rats, a cat, grass or chatter over a patch `size` tiles.
func map_life(root: Node, called: String, tile: Vector2i, kind: MapLife.Kind, size: Vector2i, many: int) -> MapLife:
	var life := MapLife.new()
	life.kind = kind
	life.size_tiles = size
	life.count = many
	place(root, life, called, tile)
	return life


## A layer over or under the ground, on `tile`.
func depth_piece(root: Node, called: String, tile: Vector2i, kind: DepthPiece.Kind, size: Vector2i) -> DepthPiece:
	var piece := DepthPiece.new()
	piece.kind = kind
	piece.size_tiles = size
	place(root, piece, called, tile)
	return piece


func _light_fight_layout() -> Carve:
	var c := Carve.new(22, 16)
	c.room(1, 1, 20, 14)
	for pillar in [[7, 4, "b"], [7, 11, "b"], [12, 3, "o"], [12, 12, "o"]]:
		c.put(pillar[0], pillar[1], pillar[2])
	return c


## The fight's ground, with something lighting it. Saved over the bare terrain.
func _light_fight_terrain(bare_path: String) -> PackedScene:
	var base: PackedScene = ResourceLoader.load(bare_path, "", ResourceLoader.CACHE_MODE_REPLACE)
	var root = base.instantiate()
	var flame := LightSource.new()
	flame.bright_tiles = 2.0
	flame.dim_tiles = 5.0
	flame.colour = Color(1.0, 0.74, 0.42)
	place(root, flame, "FightFlame", Vector2i(5, 8))
	var cold := LightSource.new()
	cold.bright_tiles = 1.5
	cold.dim_tiles = 4.0
	cold.colour = Color(0.45, 0.65, 1.0)
	cold.flickers = false
	place(root, cold, "ColdLight", Vector2i(18, 3))
	_save(root, bare_path)
	return ResourceLoader.load(bare_path, "", ResourceLoader.CACHE_MODE_REPLACE)


## 1. The tools: pebbles to throw, hiding spots, a guard with the keys in his
## pocket, a sentry to take down and a patrol who will find him if you do - and
## guards you only see when you can see them, so listen (Q).
func stage_tools():
	var c := Carve.new(38, 21)
	c.room(1, 1, 6, 7)              # where he starts
	c.room(7, 3, 21, 4)             # the corridor the key-holder walks
	c.room(10, 1, 10, 2)            # nooks off it, to hide in
	c.room(16, 1, 16, 2)
	c.room(13, 5, 13, 6)
	c.room(22, 1, 36, 12)           # the storage hall
	for barrel in [[25, 6, "b"], [25, 7, "b"], [30, 9, "b"], [31, 9, "o"], [34, 3, "b"], [35, 3, "b"], [28, 5, "o"]]:
		c.put(barrel[0], barrel[1], barrel[2])
	c.room(33, 13, 34, 13)          # into the vault
	c.room(31, 14, 36, 19)          # the vault
	for torch in [[0, 4], [21, 8], [37, 6], [37, 16]]:
		c.put(torch[0], torch[1], "T")
	var terrain = make_terrain("stealth_1", c)
	var root = begin_stage(terrain, "Stage1Tools")
	# Tucked into the corner: the corridor's view through the door stops short
	# of it, so the key-holder coming back does not find him standing there.
	entry(root, Vector2i(2, 7))
	map_setup(root, ["cyrus"], ["pebble", "pebble", "pebble"])
	stealth_setup(root, terrain, "Caught in the storerooms")
	var spots := 0
	for tile in [Vector2i(10, 1), Vector2i(16, 1), Vector2i(13, 6), Vector2i(36, 2), Vector2i(24, 11)]:
		hiding_spot(root, tile, spots)
		spots += 1
	# He turns a few tiles short of the start room's door, so his view back
	# through it is a narrow one.
	waypoint(root, "keys_west", Vector2i(11, 3))
	waypoint(root, "keys_east", Vector2i(21, 4))
	var keys = guard(root, "KeyHolder", "barbarian", Vector2i(11, 3), 0.0, ["keys_west", "keys_east"])
	keys.display_name = "Key Holder"
	keys.pockets.assign(["pebble", "pebble"])
	keys.picked_flag = "stage1_keys"
	keys.picked_message = "a ring of keys"
	var sentry = guard(root, "Sentry", "ranger", Vector2i(27, 2), 90.0)
	sentry.display_name = "Sentry"
	waypoint(root, "hall_west", Vector2i(23, 11))
	waypoint(root, "hall_east", Vector2i(35, 11))
	waypoint(root, "hall_north", Vector2i(35, 6))
	var rounds = guard(root, "HallPatrol", "barbarian", Vector2i(23, 11), 0.0, ["hall_west", "hall_east", "hall_north"])
	rounds.display_name = "Hall Patrol"
	rounds.pause_seconds = 1.0
	var exit = goal(root, Vector2i(34, 17), 1, "s1_goal")
	exit.requires_flag = "stage1_keys"
	exit.locked_message = "The vault is locked. The corridor guard jingled as he walked - he has the keys."
	finish_stage(root, OUT + "stealth_1.tscn")


## 2. The watch: a statue that turns and sees through anything, a hound whose
## nose finds you through walls, a captain whose shout brings the barracks -
## and a fight that only has the nearby guards in it at first.
func stage_watch():
	var c := Carve.new(44, 19)
	c.room(1, 7, 5, 11)             # where he starts
	c.room(6, 9, 6, 9)
	c.room(7, 2, 21, 16)            # the courtyard
	for pillar in [[10, 5, "b"], [18, 5, "b"], [10, 13, "b"], [18, 13, "b"], [14, 3, "o"], [14, 15, "o"]]:
		c.put(pillar[0], pillar[1], pillar[2])
	c.room(22, 9, 22, 9)
	c.room(23, 8, 32, 10)           # the hound's corridor
	c.room(27, 7, 27, 7)
	c.room(25, 1, 29, 6)            # a storeroom to wait in
	c.put(25, 1, "b")
	c.put(29, 1, "b")
	c.room(30, 1, 42, 2)            # the passage round the back
	c.room(37, 3, 37, 3)            # a gap the sentry looks up through
	c.room(33, 9, 33, 9)
	c.room(34, 4, 42, 16)           # the barracks
	for barrel in [[36, 8, "b"], [36, 10, "b"], [39, 13, "o"]]:
		c.put(barrel[0], barrel[1], barrel[2])
	for torch in [[0, 9], [43, 10], [43, 13]]:
		c.put(torch[0], torch[1], "T")
	var terrain = make_terrain("stealth_2", c)
	var root = begin_stage(terrain, "Stage2Watch")
	# Off the line through the one-tile door, which the statue's turning gaze
	# looks straight down every time it comes round.
	entry(root, Vector2i(2, 7))
	map_setup(root, ["cyrus"], ["pebble", "pebble"])
	var setup = stealth_setup(root, terrain, "Caught by the watch")
	setup.joins_within_tiles = 7.0
	setup.tiles_per_late_round = 5.0
	var ward = guard(root, "Statue", "mimic", Vector2i(14, 9))
	ward.kind = Guard.Kind.WARD
	ward.display_name = "Watchful Statue"
	ward.ward_turn_degrees = 35.0
	ward.can_be_taken_down = false
	waypoint(root, "hound_west", Vector2i(24, 9))
	waypoint(root, "hound_east", Vector2i(32, 9))
	var hound = guard(root, "Hound", "bomber", Vector2i(24, 9), 0.0, ["hound_west", "hound_east"])
	hound.kind = Guard.Kind.DOG
	hound.display_name = "Hound"
	hound.walk_speed_tiles = 1.8
	var sentry = guard(root, "Sentry", "barbarian", Vector2i(37, 5), -90.0)
	sentry.display_name = "Sentry"
	sentry.looks_around = false
	var captain = guard(root, "Captain", "barbarian", Vector2i(40, 10), 180.0)
	captain.kind = Guard.Kind.CAPTAIN
	captain.display_name = "Captain"
	captain.shout_tiles = 14.0
	waypoint(root, "barracks_west", Vector2i(35, 15))
	waypoint(root, "barracks_east", Vector2i(41, 15))
	var rounds = guard(root, "BarracksPatrol", "ranger", Vector2i(35, 15), 0.0, ["barracks_west", "barracks_east"])
	rounds.display_name = "Barracks Patrol"
	goal(root, Vector2i(42, 1), 2, "s2_goal")
	finish_stage(root, OUT + "stealth_2.tscn")


## 3. The escort: Enfina follows, and she can be seen as well as he can. Hiding
## spots come in pairs - one for each of them - and there is a bonus for
## getting her out without so much as a "?".
func stage_escort():
	var c := Carve.new(40, 16)
	c.room(1, 2, 5, 6)              # the cell - off the corridor's line, so
	c.room(3, 7, 3, 7)              # nobody down it sees in
	c.room(1, 8, 34, 9)             # the long corridor
	for x in [9, 17, 25]:
		c.room(x, 5, x, 7)          # nooks deep enough for two
	c.room(35, 4, 38, 13)           # the way out
	for torch in [[0, 4], [0, 8], [39, 8], [39, 11]]:
		c.put(torch[0], torch[1], "T")
	var terrain = make_terrain("stealth_3", c)
	var root = begin_stage(terrain, "Stage3Escort")
	entry(root, Vector2i(3, 4))
	map_setup(root, ["cyrus", "enfina"])
	stealth_setup(root, terrain, "Caught with the prisoner")
	talk(root, "Freed", Vector2i(3, 4), "s3_start", "Talk", true)
	var spots := 0
	for x in [9, 17, 25]:
		for y in [5, 6]:
			hiding_spot(root, Vector2i(x, y), spots)
			spots += 1
	# He turns short of the cell door, so the cell is never in his view.
	waypoint(root, "cells_west", Vector2i(8, 9))
	waypoint(root, "cells_east", Vector2i(33, 8))
	var warden = guard(root, "Warden", "barbarian", Vector2i(33, 8), 180.0, ["cells_east", "cells_west"])
	warden.display_name = "Warden"
	warden.walk_speed_tiles = 1.5
	# Still, and watching the south of the way out: a quiet lane along the
	# corridor's far side and up the east wall, for whoever notices it. A guard
	# sweeping about here would see all of the room at one moment or another.
	var door = guard(root, "DoorGuard", "ranger", Vector2i(38, 12), 135.0)
	door.display_name = "Door Guard"
	door.looks_around = false
	goal(root, Vector2i(37, 5), 3, "s3_goal")
	finish_stage(root, OUT + "stealth_3.tscn")


## 4. The disguise: Priest robes from a locker. The priest at the checkpoint
## knows his own and asks questions; the hall guard is fooled by any robe; the
## door guard by none - go round him, and out of the robes first.
func stage_disguise():
	var c := Carve.new(40, 16)
	c.room(1, 5, 6, 10)             # where he starts
	c.room(7, 7, 34, 8)             # the corridor
	c.room(14, 5, 14, 6)            # the checkpoint
	c.room(31, 4, 31, 6)            # the door guard's post
	c.room(27, 9, 27, 11)           # the way round
	c.room(27, 12, 34, 14)
	c.put(30, 13, "b")
	c.put(31, 12, "o")
	c.room(35, 5, 38, 14)           # the way out
	for torch in [[0, 7], [39, 9], [39, 12]]:
		c.put(torch[0], torch[1], "T")
	var terrain = make_terrain("stealth_4", c)
	var root = begin_stage(terrain, "Stage4Disguise")
	# In the corner, out of the line the hall guard looks down.
	entry(root, Vector2i(2, 10))
	map_setup(root, ["cyrus"])
	stealth_setup(root, terrain, "Caught in the chapter house")
	talk(root, "Locker", Vector2i(2, 6), "s4_locker", "Search the locker")
	hiding_spot(root, Vector2i(29, 13), 0)
	var priest = guard(root, "CheckpointPriest", "priest", Vector2i(14, 5), 90.0)
	priest.display_name = "Checkpoint Priest"
	priest.looks_around = false
	priest.recognises = Guard.Recognises.OWN_ROLE
	priest.questions = load(TALK)
	priest.questions_title = "s4_checkpoint"
	priest.passed_flag = "stage4_passed"
	waypoint(root, "hall_west", Vector2i(18, 7))
	waypoint(root, "hall_east", Vector2i(26, 8))
	var hall = guard(root, "HallGuard", "barbarian", Vector2i(18, 7), 0.0, ["hall_west", "hall_east"])
	hall.display_name = "Hall Guard"
	hall.recognises = Guard.Recognises.NO_DISGUISE
	var door = guard(root, "DoorGuard", "barbarian", Vector2i(31, 4), 90.0)
	door.display_name = "Door Guard"
	door.looks_around = false
	door.recognises = Guard.Recognises.ANY_DISGUISE
	goal(root, Vector2i(37, 13), 4, "s4_goal")
	finish_stage(root, OUT + "stealth_4.tscn")


## 5. Lights out: a dark archive. Lamps light it, and a guard makes somebody
## out in the dark only close up - put a lamp out and a guard who sees it comes
## to light it again. Gravel in the yard and glass in the passage give away
## anybody not creeping (Ctrl). The archive door is locked; the key is on the
## night porter, asleep in the guardroom, beside the duty roster that tells
## who walks where. A clerk at the desk runs for the guard if he sees anybody.
func stage_lights_out():
	var c := Carve.new(44, 20)
	c.room(1, 8, 5, 12)             # the coal cellar, where he starts
	c.room(6, 10, 6, 10)            # its door
	c.room(7, 4, 19, 15)            # the yard
	for crate in [[9, 6, "b"], [17, 6, "b"], [9, 13, "o"], [17, 13, "b"]]:
		c.put(crate[0], crate[1], crate[2])
	c.room(11, 3, 11, 3)            # into the guardroom
	c.room(9, 1, 14, 2)             # the guardroom
	c.room(20, 9, 26, 11)           # the passage
	c.room(27, 10, 27, 10)          # the archive door
	c.room(28, 2, 41, 17)           # the archive
	for y in [5, 9, 13]:
		for x in [30, 31, 32, 33, 36, 37, 38, 39]:
			c.put(x, y, "b")          # the shelves
	for torch in [[0, 10], [42, 6], [42, 14]]:
		c.put(torch[0], torch[1], "T")
	var terrain = make_terrain("stealth_5", c)
	var root = begin_stage(terrain, "Stage5LightsOut")
	entry(root, Vector2i(2, 10))
	map_setup(root, ["cyrus"], ["pebble", "pebble"])
	var setup = stealth_setup(root, terrain, "Caught in the archive")
	setup.dark = true
	setup.joins_within_tiles = 8.0
	setup.tiles_per_late_round = 5.0
	door(root, Vector2i(6, 10), "CellarDoor")
	door(root, Vector2i(27, 10), "ArchiveDoor", "stage5_key",
		"Locked. The night porter keeps the archive key - he was snoring in the guardroom.")
	lamp(root, Vector2i(13, 9), "YardLamp", 3.5)
	lamp(root, Vector2i(35, 11), "ArchiveLamp", 3.0)
	lamp(root, Vector2i(39, 3), "DeskLamp", 2.5)
	noisy(root, Vector2i(10, 8), "Gravel", Vector2i(6, 5), NoisyFloor.Kind.GRAVEL)
	noisy(root, Vector2i(15, 13), "Puddles", Vector2i(3, 2), NoisyFloor.Kind.PUDDLE)
	noisy(root, Vector2i(22, 9), "Glass", Vector2i(1, 3), NoisyFloor.Kind.BROKEN_GLASS)
	var spots := 0
	for tile in [Vector2i(7, 15), Vector2i(19, 4), Vector2i(14, 1), Vector2i(28, 17), Vector2i(34, 4)]:
		hiding_spot(root, tile, spots)
		spots += 1
	notice(root, "Roster", Vector2i(10, 2),
		"The duty roster. Yard watch: round the walls, corner to corner. Archivist: round the stacks. Porter: the door, and not to sleep on it.",
		"stage5_roster")
	for point in [["yard_nw", Vector2i(8, 5)], ["yard_ne", Vector2i(18, 5)], ["yard_se", Vector2i(18, 14)], ["yard_sw", Vector2i(8, 14)],
			["stacks_nw", Vector2i(29, 7)], ["stacks_ne", Vector2i(40, 7)], ["stacks_se", Vector2i(40, 15)], ["stacks_sw", Vector2i(29, 15)]]:
		waypoint(root, point[0], point[1])
	var yard = guard(root, "YardWatch", "barbarian", Vector2i(8, 5), 0.0, ["yard_nw", "yard_ne", "yard_se", "yard_sw"])
	yard.display_name = "Yard Watch"
	yard.back_and_forth = false
	yard.route_known_flag = "stage5_roster"
	var porter = guard(root, "NightPorter", "barbarian", Vector2i(12, 1), 90.0)
	porter.display_name = "Night Porter"
	porter.asleep = true
	porter.pockets.assign(["sleep_dart"])
	porter.picked_flag = "stage5_key"
	porter.picked_message = "the archive key"
	var archivist = guard(root, "Archivist", "ranger", Vector2i(29, 7), 0.0, ["stacks_nw", "stacks_ne", "stacks_se", "stacks_sw"])
	archivist.display_name = "Archivist"
	archivist.back_and_forth = false
	archivist.route_known_flag = "stage5_roster"
	var clerk = guard(root, "Clerk", "priest", Vector2i(38, 3), 180.0)
	clerk.display_name = "Clerk"
	clerk.kind = Guard.Kind.CIVILIAN
	clerk.looks_around = false
	pickup(root, Vector2i(41, 2), "Ledger", "archive_ledger", "stage5_ledger")
	objective(root, "StealTheLedger", StealthObjective.Kind.CARRY_ITEM, "Steal the archive ledger", "", "archive_ledger")
	objective(root, "NeverAlarmed", StealthObjective.Kind.NEVER_ALARMED, "Never let them grow Alarmed")
	goal(root, Vector2i(41, 16), 5, "s5_goal")
	finish_stage(root, OUT + "stealth_5.tscn")


## 6. Supper time: the captain's aide comes out to the kitchen for his supper,
## and whatever is in it is what he gets. An emetic sends him off to the latrine
## in the yard and leaves the study empty for the forged letter; a dart does it
## quicker.
## Two guards in the hall meet to talk - overheard from the kitchen, and each
## missed if the other is not there to meet. The cook runs for them if she
## sees anybody.
func stage_supper():
	var c := Carve.new(44, 20)
	c.room(1, 1, 4, 5)              # the pantry, where he starts
	c.room(5, 3, 5, 3)
	c.room(6, 1, 12, 8)             # the kitchen
	c.put(9, 4, "b")
	c.put(10, 4, "b")
	c.room(13, 6, 13, 6)
	c.room(14, 1, 30, 8)            # the hall
	for table in [[19, 4], [20, 4], [24, 5], [25, 5]]:
		c.put(table[0], table[1], "o")  # its tables, to keep behind
	c.room(31, 4, 31, 4)            # the study door
	c.room(32, 1, 40, 8)            # the captain's study
	c.room(20, 9, 21, 10)           # down to the yard
	c.room(14, 11, 41, 18)          # the yard
	for crate in [[18, 13, "b"], [19, 13, "b"], [26, 15, "o"], [27, 15, "o"], [33, 13, "b"], [34, 13, "b"]]:
		c.put(crate[0], crate[1], crate[2])
	for torch in [[0, 3], [42, 14]]:
		c.put(torch[0], torch[1], "T")
	var terrain = make_terrain("stealth_6", c)
	var root = begin_stage(terrain, "Stage6Supper")
	entry(root, Vector2i(1, 5))
	map_setup(root, ["cyrus"], ["emetic_powder", "sleep_dart", "sleep_dart", "retching_dart", "forged_letter", "pebble", "pebble"])
	var setup = stealth_setup(root, terrain, "Caught in the manor")
	setup.joins_within_tiles = 8.0
	setup.tiles_per_late_round = 5.0
	door(root, Vector2i(31, 4), "StudyDoor")
	var spots := 0
	# The one at the kitchen's east end is near enough the hall to hear the
	# guards talk from.
	for tile in [Vector2i(6, 1), Vector2i(12, 2), Vector2i(14, 8), Vector2i(30, 1), Vector2i(32, 8), Vector2i(20, 17), Vector2i(35, 17)]:
		hiding_spot(root, tile, spots)
		spots += 1
	for point in [["kitchen_w", Vector2i(7, 7)], ["kitchen_e", Vector2i(12, 7)], ["hall_nw", Vector2i(15, 2)], ["hall_ne", Vector2i(29, 2)],
			["hall_se", Vector2i(29, 7)], ["hall_sw", Vector2i(15, 7)], ["chat_a", Vector2i(15, 3)], ["chat_b", Vector2i(16, 3)],
			["yard_w", Vector2i(15, 12)], ["yard_e", Vector2i(40, 12)]]:
		waypoint(root, point[0], point[1])
	var cook = guard(root, "Cook", "priest", Vector2i(7, 7), 0.0, ["kitchen_w", "kitchen_e"])
	cook.display_name = "Cook"
	cook.kind = Guard.Kind.CIVILIAN
	var hall = guard(root, "HallGuard", "barbarian", Vector2i(15, 2), 0.0, ["hall_nw", "hall_ne"])
	hall.display_name = "Hall Guard"
	var sergeant = guard(root, "HallSergeant", "barbarian", Vector2i(29, 7), 180.0, ["hall_se", "hall_sw"])
	sergeant.display_name = "Hall Sergeant"
	var talk_node := GuardChat.new()
	talk_node.name = "HallChat"
	talk_node.first_guard = "HallGuard"
	talk_node.second_guard = "HallSergeant"
	talk_node.first_stands_at = "chat_a"
	talk_node.second_stands_at = "chat_b"
	talk_node.first_after_seconds = 20.0
	talk_node.every_seconds = 50.0
	talk_node.lines.assign([
		"The captain's been writing letters again.",
		"To whom? He hasn't a friend in the world.",
		"To the Magistrate. About us - who takes what, and from where.",
		"Then somebody had better lose that letter before morning.",
	])
	talk_node.overheard_flag = "stage6_overheard"
	root.add_child(talk_node)
	talk_node.owner = root
	var aide = guard(root, "CaptainsAide", "ranger", Vector2i(35, 4), 180.0)
	aide.display_name = "Captain's Aide"
	aide.looks_around = false
	# On the kitchen table: he comes out of the study for it, and leaves it
	# empty while he eats - longer, if it disagrees with him.
	supper(root, Vector2i(8, 4), "Supper", "CaptainsAide", 30.0)
	var latrine := RetchSpot.new()
	place(root, latrine, "Latrine", Vector2i(40, 17))
	plant_spot(root, Vector2i(39, 1), "CaptainsDesk", "forged_letter", "stage6_planted")
	var yard = guard(root, "YardGuard", "barbarian", Vector2i(15, 12), 0.0, ["yard_w", "yard_e"])
	yard.display_name = "Yard Guard"
	objective(root, "Overhear", StealthObjective.Kind.FLAG, "Overhear the guards in the hall", "stage6_overheard")
	objective(root, "Plant", StealthObjective.Kind.FLAG, "Leave the forged letter on the captain's desk", "stage6_planted")
	objective(root, "NoTakedowns", StealthObjective.Kind.NO_TAKEDOWNS, "Knock nobody out - a sick stomach is fine")
	goal(root, Vector2i(14, 18), 6, "s6_goal")
	finish_stage(root, OUT + "stealth_6.tscn")


## 7. The checkpoint: the camp is Wary from the start. In the priest's robes,
## a word with the guards they fool (E beside them) settles it - but the camp's own priest
## sees through them. The quartermaster carries bombs, and throws them in a
## fight unless they are lifted first; the barracks turns out if the camp is on
## edge when it comes to one. The gate guards see through anything, and one
## cannot be taken down: spring an ambush (F), or go round by the ditch.
func stage_checkpoint():
	var c := Carve.new(44, 19)
	c.room(1, 2, 4, 5)              # the ditch outside, where he starts - round a
	c.room(2, 6, 2, 9)              # corner from the camp, so nobody in it has a
	c.room(3, 9, 4, 9)              # line to him
	c.room(5, 9, 5, 9)
	c.room(6, 2, 26, 15)            # the camp
	# Rows of tents, cutting it into lanes: cover for whoever is not walking
	# about in a priest's robes.
	for corner in [[9, 4], [15, 3], [21, 5], [9, 12], [15, 10], [21, 12]]:
		for dx in 2:
			for dy in 2:
				c.put(corner[0] + dx, corner[1] + dy, "b")
	# The four across the mouth of the gate lane keep the gate guards, who see
	# through any disguise, looking down their lane and not across the camp.
	for crate in [[13, 8, "o"], [19, 8, "o"], [24, 11, "o"], [25, 7, "b"], [25, 8, "b"], [25, 9, "b"], [25, 10, "b"]]:
		c.put(crate[0], crate[1], crate[2])
	c.room(27, 8, 31, 9)            # the gate: a lane through the palisade
	c.room(32, 6, 42, 11)           # the road beyond
	c.room(24, 16, 38, 16)          # the drainage ditch round the back
	c.room(30, 17, 30, 17)          # a culvert to duck into
	c.room(38, 12, 38, 15)          # up to the road, behind the gate guards
	for torch in [[0, 3], [43, 8]]:
		c.put(torch[0], torch[1], "T")
	var terrain = make_terrain("stealth_7", c)
	var root = begin_stage(terrain, "Stage7Checkpoint")
	entry(root, Vector2i(1, 3))
	map_setup(root, ["cyrus"], ["priest_robes", "pebble", "pebble"])
	var setup = stealth_setup(root, terrain, "Caught at the checkpoint")
	setup.starting_alert = 1
	setup.joins_within_tiles = 6.0
	setup.tiles_per_late_round = 4.0
	setup.reinforcements.assign(["barbarian", "ranger", "barbarian"])
	setup.reinforcements_arrive_at = "barracks"
	talk(root, "Arrival", Vector2i(1, 3), "s7_start", "Talk", true)
	noisy(root, Vector2i(32, 16), "DitchWater", Vector2i(4, 1), NoisyFloor.Kind.PUDDLE)
	var spots := 0
	for tile in [Vector2i(7, 2), Vector2i(13, 15), Vector2i(18, 2), Vector2i(26, 2), Vector2i(19, 15), Vector2i(30, 17), Vector2i(38, 12)]:
		hiding_spot(root, tile, spots)
		spots += 1
	for point in [["stores_n", Vector2i(12, 3)], ["stores_s", Vector2i(12, 14)], ["chapel_w", Vector2i(7, 8)], ["chapel_e", Vector2i(21, 8)],
			["ditch_w", Vector2i(25, 16)], ["ditch_e", Vector2i(37, 16)], ["barracks", Vector2i(7, 3)]]:
		waypoint(root, point[0], point[1])
	var quartermaster = guard(root, "Quartermaster", "barbarian", Vector2i(12, 3), 90.0, ["stores_n", "stores_s"])
	quartermaster.display_name = "Quartermaster"
	quartermaster.recognises = Guard.Recognises.NO_DISGUISE
	quartermaster.pockets.assign(["small_bomb", "small_bomb", "cure_potion"])
	var sergeant = guard(root, "Sergeant", "barbarian", Vector2i(24, 3), 90.0)
	sergeant.display_name = "Sergeant"
	sergeant.kind = Guard.Kind.CAPTAIN
	sergeant.shout_tiles = 10.0
	sergeant.recognises = Guard.Recognises.OWN_ROLE
	var chaplain = guard(root, "Chaplain", "priest", Vector2i(7, 8), 0.0, ["chapel_w", "chapel_e"])
	chaplain.display_name = "Camp Chaplain"
	chaplain.recognises = Guard.Recognises.OWN_ROLE
	# Watching the lane through the palisade, their backs to the road out.
	var gate = guard(root, "GateGuard", "barbarian", Vector2i(32, 8), 180.0)
	gate.display_name = "Gate Guard"
	gate.looks_around = false
	gate.recognises = Guard.Recognises.ANY_DISGUISE
	gate.can_be_taken_down = false
	var gate2 = guard(root, "GateGuard2", "ranger", Vector2i(32, 9), 180.0)
	gate2.display_name = "Gate Guard"
	gate2.looks_around = false
	gate2.recognises = Guard.Recognises.ANY_DISGUISE
	gate2.pockets.assign(["cure_potion"])
	var ditch = guard(root, "DitchWatch", "ranger", Vector2i(25, 16), 0.0, ["ditch_w", "ditch_e"])
	ditch.display_name = "Ditch Watch"
	objective(root, "Calm", StealthObjective.Kind.CALM_AT_THE_END, "Leave the camp Calm")
	objective(root, "Bombs", StealthObjective.Kind.CARRY_ITEM, "Lift the quartermaster's bombs", "", "small_bomb")
	goal(root, Vector2i(42, 8), 7, "s7_goal")
	finish_stage(root, OUT + "stealth_7.tscn")


## 8. The familiar: Alithia, Cyrus and Prometheus at 14, and guards seen only
## in sight. Alithia's familiar (G) slips through the grates nobody else fits
## through - along the crawlspace over the hall and into the archive - to see
## who is where; the archive's arcane ward feels it, or anybody invisible, if it
## comes too close. A breakable wall from the annex is a quicker way in, for a
## spell, a bomb or Enfina - and a loud one. A magical trap guards the archive
## door: Prometheus, once he has learned InstaHack from the book he carries,
## can hack its laser apart as it goes off.
func stage_familiar():
	var c := Carve.new(34, 15)
	c.room(1, 1, 6, 7)              # where they start
	c.room(9, 1, 21, 2)             # the crawlspace, behind grates at (7-8, 2)
	c.room(23, 1, 32, 13)           # the archive, a grate in from it at (22, 2)
	c.room(7, 6, 7, 6)              # out of the start room
	c.room(8, 5, 21, 7)             # the hall the watchman walks
	c.room(14, 8, 21, 11)           # the annex off it
	c.room(22, 6, 22, 6)            # the archive door
	c.room(22, 10, 22, 10)          # the breakable wall's tile
	for barrel in [[26, 4, "b"], [26, 5, "b"], [29, 9, "o"], [30, 9, "b"], [17, 10, "b"]]:
		c.put(barrel[0], barrel[1], barrel[2])
	for torch in [[0, 4], [33, 6], [33, 11]]:
		c.put(torch[0], torch[1], "T")
	var terrain = make_terrain("stealth_8", c)
	var root = begin_stage(terrain, "Stage8Familiar")
	entry(root, Vector2i(2, 2))
	map_setup(root, ["alithia", "cyrus", "prometheus"], ["pebble", "pebble"], 14,
		{"prometheus": ["instahack_spellbook"], "cyrus": ["tiny_bomb"]})
	stealth_setup(root, terrain, "Caught in the archive")
	var trap := MagicTrap.new()
	place(root, trap, "DoorGlyph", Vector2i(21, 6))
	for tile in [Vector2i(7, 2), Vector2i(8, 2), Vector2i(22, 2)]:
		var gap := SmallGap.new()
		place(root, gap, "Grate_%d_%d" % [tile.x, tile.y], tile)
	var wall := BreakableWall.new()
	place(root, wall, "CrackedWall", Vector2i(22, 10))
	door(root, Vector2i(22, 6), "ArchiveDoor")
	var spots := 0
	for tile in [Vector2i(10, 7), Vector2i(19, 11), Vector2i(31, 2), Vector2i(24, 13)]:
		hiding_spot(root, tile, spots)
		spots += 1
	waypoint(root, "hall_west", Vector2i(9, 6))
	waypoint(root, "hall_east", Vector2i(20, 6))
	var rounds = guard(root, "HallWatch", "barbarian", Vector2i(9, 6), 0.0, ["hall_west", "hall_east"])
	rounds.display_name = "Hall Watch"
	rounds.pause_seconds = 1.5
	var ward = guard(root, "ArcaneWard", "mimic", Vector2i(24, 3))
	ward.kind = Guard.Kind.SENSOR
	ward.display_name = "Arcane Ward"
	ward.sense_tiles = 3.0
	ward.can_be_taken_down = false
	var keeper = guard(root, "Archivist", "ranger", Vector2i(30, 11), 180.0)
	keeper.display_name = "Archivist"
	goal(root, Vector2i(32, 1), 8, "s8_goal")
	finish_stage(root, OUT + "stealth_8.tscn")
