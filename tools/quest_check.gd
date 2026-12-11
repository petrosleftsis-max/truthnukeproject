extends RefCounted
## Finds the quests that could never move on (docs/proposals_2026-12-10_quests.md, Q3): a step waiting for a flag nothing sets, a clue
## nobody can learn, an ending no way leads to, a conversation asking after a quest there is none of. Reads every conversation, map and
## resource in the project as text, so it says so before anybody has to play it through. Run by the `quests` suite (tests/run.sh quests),
## which prints each as a line. docs/quests.md lists what it looks for.

## Properties that set a flag when something happens, rather than asking for one.
const SETTERS := ["sets_flag", "item_sets_flag", "route_known_flag", "picked_flag", "passed_flag", "overheard_flag", "planted_flag",
	"solved_flag", "completed_flag", "ghost_flag", "taken_flag", "fled_flag"]
## Scripts whose plain `flag` is one they set.
const FLAG_OWNERS := ["BreakableWall.gd", "MagicTrap.gd"]
const LOOKED_IN := ["res://campaign", "res://combat", "res://data", "res://demos", "res://dialogue", "res://exploration", "res://maps",
	"res://pictures", "res://scenes", "res://ui"]

## What the project's files do: flag -> a file that sets it, and the same for clues learned.
var flags := {}
var clues := {}
## Every file's text: path -> text.
var texts := {}
## What conversations (and scripts) call on quests: [file, function, quest, the second thing named or ""].
var calls := []
## Boards there are, and rumours to be overheard.
var boards := {}
var overheard := {}


func _init():
	for folder in LOOKED_IN:
		_read(folder)
	for path in texts:
		_note(path, texts[path])


func _read(folder: String):
	var dir := DirAccess.open(folder)
	if dir == null:
		return
	for sub in dir.get_directories():
		_read(folder.path_join(sub))
	for file in dir.get_files():
		if file.get_extension() in ["dialogue", "tscn", "tres", "gd"]:
			texts[folder.path_join(file)] = FileAccess.get_file_as_string(folder.path_join(file))


func _note(path: String, text: String):
	if path.get_extension() in ["dialogue", "gd"]:
		for line in text.split("\n"):
			if line.strip_edges().begins_with("#"):
				continue
			for found in _all("set_flag\\(\\s*\"([^\"]+)\"", line):
				flags[found.get_string(1)] = path
			for found in _all("learn_clue\\(\\s*\"([^\"]+)\"", line):
				clues[found.get_string(1)] = path
			for found in _all("\\b(begin_quest|end_quest|quest_under_way|quest_over|quest_step_done|hear_rumour|give_word|keep_word|break_word|word_kept|word_broken|word_forgotten|leads|is_here|has_something_to_say|give_move|wear_look)\\(\\s*\"([^\"]*)\"(?:\\s*,\\s*\"([^\"]*)\")?", line):
				calls.append([path, found.get_string(1), found.get_string(2), found.get_string(3)])
		return
	# A scene or a resource: section by section, knowing each one's script.
	var scripts := {}
	for found in _all("\\[ext_resource type=\"Script\"[^\\]]*path=\"([^\"]+)\"[^\\]]*id=\"([^\"]+)\"", text):
		scripts[found.get_string(2)] = found.get_string(1).get_file()
	for section in text.split("\n["):
		var its := ""
		var says := _all("(?m)^script = ExtResource\\(\"([^\"]+)\"\\)", section)
		if not says.is_empty():
			its = scripts.get(says[0].get_string(1), "")
		for found in _all("(?m)^(\\w+) = &?\"([^\"]+)\"", section):
			var property: String = found.get_string(1)
			var value: String = found.get_string(2)
			if SETTERS.has(property) or (property == "flag" and FLAG_OWNERS.has(its)):
				flags[value] = path
			elif property == "gives_clue":
				clues[value] = path
			elif property == "rumour":
				overheard[value] = path
			elif property == "board" and its == "WorkBoard.gd":
				boards[value] = path
		# A clue got by asking somebody held, and what a quest gives.
		for found in _all("(?m)^(interrogation_clues|clues) = Array\\[String\\]\\(\\[([^\\]]*)\\]", section):
			if found.get_string(1) == "clues" and its != "QuestEnding.gd":
				continue
			for one in _all("\"([^\"]+)\"", found.get_string(2)):
				clues[one.get_string(1)] = path


func _all(pattern: String, text: String) -> Array:
	return RegEx.create_from_string(pattern).search_all(text)


## --- What is wrong ---


## Every quest of `quests` (key -> QuestDefinition; QuestBook.all() unless given) that could get stuck, and why: a line each.
func problems(quests: Dictionary = QuestBook.all()) -> Array:
	var found := []
	for key in quests:
		for said in _of_a_quest(key, quests[key], quests):
			found.append("%s: %s" % [key, said])
	for call in calls:
		var said := _of_a_call(call, quests)
		if said != "":
			found.append("%s: %s" % [call[0].trim_prefix("res://"), said])
	for key in overheard:
		if not quests.has(key):
			found.append("%s: an Overheard tells the rumour '%s', and there is none" % [overheard[key].trim_prefix("res://"), key])
	return found


func _of_a_quest(key: String, quest: QuestDefinition, quests: Dictionary) -> Array:
	var found := []
	if quest.title == "" and quest.asks == "":
		found.append("has no title")
	found.append_array(_of_a_part("it", quest, quests))
	if quest.written_by != "" and not _is_one_of_the_four(quest.written_by):
		found.append("is written by '%s', and none of the four is called that" % quest.written_by)
	if quest.is_brought_up_at_a_rest():
		found.append_array(_of_the_rest(key, quest))
	elif not _begins(key, quest):
		found.append("nothing begins it: no conversation, nothing under Comes About By%s" % (
			", and no board called '%s'" % quest.board if quest.kind == QuestDefinition.Kind.WORK else ""))
	var names := {}
	for i in quest.steps.size():
		var step: QuestStep = quest.steps[i]
		if step == null:
			found.append("step %d is empty" % (i + 1))
			continue
		var called := "step '%s'" % quest.step_key(i)
		if names.has(quest.step_key(i)):
			found.append("two steps are called '%s'" % quest.step_key(i))
		names[quest.step_key(i)] = true
		if not step.has_conditions():
			found.append("%s has nothing under Comes About By, so it is never done" % called)
		found.append_array(_of_a_part(called, step, quests))
		if step.map != "":
			found.append_array(_of_a_place(called, step))
	found.append_array(_of_the_endings(key, quest, quests))
	for clue in quest.clues:
		found.append_array(_of_a_clue("it pins", clue))
	for other in [["Part Of", quest.part_of], ["Grew From", quest.grew_from]]:
		if other[1] != "" and not quests.has(other[1]):
			found.append("%s names the quest '%s', and there is none" % other)
	if quest.kind == QuestDefinition.Kind.WORK:
		if quest.board == "":
			found.append("is work for pay with no Board")
		if quest.bounty_on != "" and not CombatantDatabase.combatants.has(quest.bounty_on):
			found.append("its bounty is on '%s', and there is nobody of that name" % quest.bounty_on)
		if quest.bounty_on == "" and quest.steps.is_empty():
			found.append("is work with nothing to do: no steps and no bounty")
	return found


## One of the four's files (data/characters), by its name.
func _is_one_of_the_four(who: String) -> bool:
	var definition: CombatantDefinition = CombatantDatabase.combatants.get(who)
	return definition != null and definition.resource_path.begins_with(DataFolder.CHARACTERS)


## One brought up at a rest: somebody to do it, a conversation that starts somewhere, and that begins it.
func _of_the_rest(key: String, quest: QuestDefinition) -> Array:
	var found := []
	if not _is_one_of_the_four(quest.for_or_from.to_lower()):
		found.append("is brought up at a rest, and For Or From ('%s') is none of the four" % quest.for_or_from)
	if quest.kind == QuestDefinition.Kind.WORK:
		found.append("is work for pay and brought up at a rest, and it cannot be both")
	var file := quest.rest_talk.resource_path
	if not _all("(?m)^~ %s\\s*$" % quest.rest_talk_title, texts.get(file, "")):
		found.append("its conversation at a rest starts at '%s', which %s does not have" % [quest.rest_talk_title, file.get_file()])
	if not calls.any(func(call): return call[0] == file and call[1] == "begin_quest" and call[2] == key):
		found.append("its conversation at a rest never begins it")
	return found


func _begins(key: String, quest: QuestDefinition) -> bool:
	if quest.kind == QuestDefinition.Kind.WORK and boards.has(quest.board):
		return true
	if quest.kind != QuestDefinition.Kind.WORK and quest.has_conditions():
		return true
	if quest.kind == QuestDefinition.Kind.RUMOUR and overheard.has(key):
		return true
	return calls.any(func(call): return call[1] in ["begin_quest", "hear_rumour", "give_word"] and call[2] == key)


func _of_the_endings(key: String, quest: QuestDefinition, quests: Dictionary) -> Array:
	var found := []
	var ended: Array = calls.filter(func(call): return call[1] in ["end_quest", "keep_word", "break_word"] and call[2] == key)
	var names := {}
	for i in quest.endings.size():
		var ending: QuestEnding = quest.endings[i]
		if ending == null:
			found.append("ending %d is empty" % (i + 1))
			continue
		var name := quest.ending_key(i)
		var called := "ending '%s'" % name
		if names.has(name):
			found.append("two endings are called '%s'" % name)
		names[name] = true
		found.append_array(_of_a_part(called, ending, quests))
		if ending.let_go and not quest.can_be_let_go:
			found.append("%s is for letting it go, and Can Be Let Go is off" % called)
		if ending.time_is_up and not quest.is_timed():
			found.append("%s is for when its time is up, and it has no time limit" % called)
		if ending.paid and quest.kind != QuestDefinition.Kind.WORK:
			found.append("%s is for when the pay is taken, and it is not work" % called)
		if ending.every_step_done and quest.steps.is_empty():
			found.append("%s waits on every step, and there are none" % called)
		var by_words := false
		for call in ended:
			by_words = by_words or call[3] == name or (call[1] == "keep_word" and ending.word == QuestEnding.Word.KEPT) \
				or (call[1] == "break_word" and ending.word == QuestEnding.Word.BROKEN)
		if not ending.has_conditions() and not ending.has_a_when() and not by_words:
			found.append("%s: nothing leads to it" % called)
		if ending.party_reaches_level > 0 and quest.kind != QuestDefinition.Kind.STORY:
			found.append("%s gives a level, and only a quest of the story does" % called)
		for item in ending.items:
			if not ItemDatabase.is_item(item):
				found.append("%s gives the item '%s', and there is none" % [called, item])
		for piece in ending.gear:
			if EquipmentDefinition.named(piece) == null:
				found.append("%s gives the gear '%s', and there is none" % [called, piece])
		if not ending.moves.is_empty() or ending.look != "":
			found.append_array(_of_what_is_theirs(called, ending, ending.given_to(quest)))
		for clue in ending.clues:
			if ClueBook.clue(clue) == null:
				found.append("%s gives the clue '%s', and there is none" % [called, clue])
	# A rumour may simply be one, and work is over when it is paid for.
	var may_stay := quest.kind in [QuestDefinition.Kind.RUMOUR, QuestDefinition.Kind.WORK] or quest.is_timed()
	if quest.endings.is_empty() and ended.is_empty() and not may_stay:
		found.append("it never ends: no endings, and no conversation ends it")
	return found


## Moves and a look given to `who`: to one of the four, there are such things, and they have not got the move already.
func _of_what_is_theirs(called: String, ending: QuestEnding, who: String) -> Array:
	if not _is_one_of_the_four(who):
		return ["%s gives a move or a look to '%s', who is none of the four" % [called, who]]
	var found := []
	var definition: CombatantDefinition = CombatantDatabase.combatants[who]
	var has := Array(definition.skills) + Array(definition.secondary_skills)
	for path in SubclassDefinition.for_character(who):
		has.append_array(SubclassDefinition.named(path).skills)
	for move in ending.moves:
		var skill: SkillDefinition = SkillDatabase.skills.get(move)
		if skill == null or skill is ItemDefinition:
			found.append("%s gives the move '%s', and there is none" % [called, move])
		elif has.has(move):
			found.append("%s gives %s the move '%s', which they have anyway" % [called, who, move])
		elif Combat.is_spell(skill) and not definition.casts_spells():
			found.append("%s gives %s the spell '%s', and they have no gates to cast it through" % [called, who, move])
	if ending.look != "" and CharacterLook.named(ending.look) == null:
		found.append("%s gives the look '%s', and there is none" % [called, ending.look])
	return found


## What somebody or something is waiting for, and whether it can ever be.
func _of_a_part(called: String, part: QuestPart, quests: Dictionary) -> Array:
	var found := []
	if part.by_flag != "":
		found.append_array(_of_a_flag(called, part.by_flag))
	if part.by_clue != "":
		found.append_array(_of_a_clue("%s waits for" % called, part.by_clue))
	if part.by_item != "":
		if not ItemDatabase.is_item(part.by_item) and EquipmentDefinition.named(part.by_item) == null:
			found.append("%s waits for '%s', and there is no such item or gear" % [called, part.by_item])
		elif not _is_somewhere(part.by_item):
			found.append("%s waits for '%s', which is nowhere to be had" % [called, part.by_item])
	if part.by_fight != "":
		if not ResourceLoader.exists(part.by_fight):
			found.append("%s waits for the fight %s, and there is none" % [called, part.by_fight])
		elif not _is_fought(part.by_fight):
			found.append("%s waits for the fight %s, which no map or dungeon has" % [called, part.by_fight.get_file()])
	if part.by_quest != "":
		var other: QuestDefinition = quests.get(part.by_quest.get_slice(":", 0))
		if other == null:
			found.append("%s waits for the quest '%s', and there is none" % [called, part.by_quest.get_slice(":", 0)])
		elif ":" in part.by_quest and other.ending_named(part.by_quest.get_slice(":", 1)) == null:
			found.append("%s waits for an ending '%s' that '%s' does not have" % [called, part.by_quest.get_slice(":", 1), part.by_quest.get_slice(":", 0)])
	if part.found_out_by != "":
		found.append_array(_of_a_flag("the truth of %s" % called, part.found_out_by))
	if part.the_truth != "" and part.found_out_by == "":
		found.append("%s has a truth, and nothing under Found Out By" % called)
	for note in part.margin_notes:
		if note == null or note.says == "":
			found.append("%s has a margin note with nothing in it" % called)
		elif not _is_one_of_the_four(note.who):
			found.append("%s has a margin note by '%s', and none of the four is called that" % [called, note.who])
		elif note.shown_once != "":
			found.append_array(_of_a_flag("%s's margin note" % called, note.shown_once))
	if part.left_out != "" and part.left_out_until == "":
		found.append("%s has a line left out, and nothing under Left Out Until, so it is never shown" % called)
	elif part.left_out != "":
		found.append_array(_of_a_flag("the line left out of %s" % called, part.left_out_until))
	return found


func _is_fought(fight: String) -> bool:
	for path in texts:
		if path != fight and path.get_extension() in ["tscn", "tres", "dialogue"] and not path.begins_with(QuestBook.FOLDER) and fight in texts[path]:
			return true
	return false


func _of_a_flag(called: String, flag: String) -> Array:
	if flag.begins_with(Campaign.CLUE_PREFIX):
		return _of_a_clue("%s waits for" % called, flag.trim_prefix(Campaign.CLUE_PREFIX))
	# Those the game makes up as it goes ("hacked:", "won:", "broken:") are not written out anywhere.
	if ":" in flag or flag.ends_with("_solved") or flags.has(flag):
		return []
	# One a clue sets as it is learned counts only if it can be.
	return ["%s waits for the flag '%s', which nothing sets" % [called, flag]]


func _of_a_clue(called: String, key: String) -> Array:
	if ClueBook.clue(key) == null:
		return ["%s the clue '%s', and there is none" % [called, key]]
	if not _is_learnable(key, {}):
		return ["%s the clue '%s', which nothing teaches" % [called, key]]
	return []


func _is_learnable(key: String, asked: Dictionary) -> bool:
	if clues.has(key):
		return true
	var clue: ClueDefinition = ClueBook.clue(key)
	if clue == null or not clue.is_deduction() or asked.has(key):
		return false
	asked[key] = true
	return clue.from_clues.all(func(from): return _is_learnable(from, asked))


## Whether an item is lying, carried, sold or given anywhere but in its own file and the quests.
func _is_somewhere(item: String) -> bool:
	for path in texts:
		if path.get_extension() == "gd" or path.get_file().get_basename() == item or path.begins_with(QuestBook.FOLDER) and not "items = Array[String]" in texts[path]:
			continue
		if "\"%s\"" % item in texts[path]:
			return true
	return false


func _of_a_place(called: String, step: QuestStep) -> Array:
	if not ResourceLoader.exists(step.map):
		return ["%s is on the map %s, and there is none" % [called, step.map]]
	var map: Node = load(step.map).instantiate()
	var on_ground := false
	for tile_map in map.find_children("*", "TileMap", true, false):
		if tile_map.get_cell_source_id(0, step.tile) != -1:
			on_ground = true
	map.free()
	return [] if on_ground else ["%s is at %s of %s, where there is no ground" % [called, step.tile, step.map.get_file()]]


## A conversation asking after a quest, a step, an ending or somebody's word there is none of.
func _of_a_call(call: Array, quests: Dictionary) -> String:
	if call[1].begins_with("word_"):
		if quests.values().any(func(quest): return quest.kind == QuestDefinition.Kind.PROMISE and quest.word_to() == call[2]):
			return ""
		return "%s(\"%s\"), and no promise is made to anybody of that name" % [call[1], call[2]]
	if call[1] in ["leads", "is_here", "has_something_to_say", "give_move", "wear_look"]:
		if not _is_one_of_the_four(call[2].to_lower()):
			return "%s(\"%s\"), and none of the four is called that" % [call[1], call[2]]
		if call[1] == "give_move" and not SkillDatabase.skills.has(call[3]):
			return "give_move(\"%s\", \"%s\"), and there is no such move" % [call[2], call[3]]
		if call[1] == "wear_look" and call[3] != "" and CharacterLook.named(call[3]) == null:
			return "wear_look(\"%s\", \"%s\"), and there is no such look" % [call[2], call[3]]
		return ""
	var quest: QuestDefinition = quests.get(call[2])
	if quest == null:
		return "%s(\"%s\"), and there is no such quest" % [call[1], call[2]]
	match call[1]:
		"end_quest", "quest_over":
			if call[3] != "" and quest.ending_named(call[3]) == null:
				return "%s(\"%s\", \"%s\"), and it has no such ending" % [call[1], call[2], call[3]]
		"quest_step_done":
			if not range(quest.steps.size()).any(func(i): return quest.step_key(i) == call[3]):
				return "quest_step_done(\"%s\", \"%s\"), and it has no such step" % [call[2], call[3]]
		"keep_word", "break_word":
			var wanted := QuestEnding.Word.KEPT if call[1] == "keep_word" else QuestEnding.Word.BROKEN
			if not quest.endings.any(func(ending): return ending.word == wanted):
				return "%s(\"%s\"), and none of its endings is that" % [call[1], call[2]]
	return ""
