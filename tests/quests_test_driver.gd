extends "res://FieldHarness.gd"
## Quests (the designer's picks of 2026-12-10, docs/proposals_2026-12-10_quests.md): the check that none can get stuck, how QuestLog works
## out what has become of one, the Journal's page, the map's three ways of showing one, the board, talk overheard and the chapter's
## account, on the try-it stage and with quests made up here. Then what one of the four wrote (Q6), and the four's own, begun at a rest (Q11).

const QuestCheck := preload("res://tools/quest_check.gd")
const STAGE := "res://maps/stealth_stages/quests.tscn"
const RATS := "res://maps/stealth_stages/quests_rats.tres"
const TALK := "res://dialogue/quests_stage.dialogue"
var scene: ExplorationScene = null
var told := []


func suite() -> String:
	return "quests"


func run_sections():
	var quests: QuestLog = Campaign.quests
	quests.begun.connect(func(key): told.append("begun " + key))
	quests.moved.connect(func(key, called): told.append("moved %s %s" % [key, called]))
	quests.over.connect(func(key): told.append("over " + key))
	quests.warned.connect(func(key, left): told.append("warned %s %d" % [key, left]))
	quests.added.connect(func(key, who, kept_back): told.append("%s %s %s" % ["owned up" if kept_back else "note", key, who]))
	var marks := GameSettings.quest_marks()
	var arrow := GameSettings.way_arrow()
	var path := GameSettings.way_path()
	_never_chosen()
	ok(not GameSettings.way_arrow() and not GameSettings.way_path(), "as it comes the arrow and the path on the ground are both off")
	none_gets_stuck()
	how_one_goes()
	time_and_words()
	what_it_gives()
	what_stays()
	work_and_bounties()
	await written_by_somebody()
	brought_up_at_a_rest()
	await theirs_alone()
	await on_the_stage()
	await the_fire()
	await on_the_map()
	await the_way_there()
	await the_journal()
	await the_account()
	GameSettings.set_quest_marks(marks)
	GameSettings.set_way_arrow(arrow)
	GameSettings.set_way_path(path)
	QuestBook.reload()


## The arrow and the path as they are for somebody who has never chosen: what an earlier run saved is taken out.
func _never_chosen():
	var config := ConfigFile.new()
	if config.load(GameSettings.PATH) == OK:
		for key in [GameSettings.WAY_ARROW_KEY, GameSettings.WAY_PATH_KEY]:
			if config.has_section_key(GameSettings.SECTION, key):
				config.erase_section_key(GameSettings.SECTION, key)
		config.save(GameSettings.PATH)
	GameSettings._way_read = false
	GameSettings._way_arrow = false
	GameSettings._way_path = false


## --- Made up here ---


func step(called: String, by: Dictionary = {}) -> QuestStep:
	var one := QuestStep.new()
	one.called = called
	one.text = "Do %s." % called
	one.done_text = "Did %s." % called
	for property in by:
		one.set(property, by[property])
	return one


func ending(called: String, by: Dictionary = {}) -> QuestEnding:
	var one := QuestEnding.new()
	one.called = called
	one.text = "It ended %s." % called
	for property in by:
		one.set(property, by[property])
	return one


func make(key: String, kind: QuestDefinition.Kind, steps: Array, endings: Array, also: Dictionary = {}) -> QuestDefinition:
	var quest := QuestDefinition.new()
	quest.title = key.capitalize()
	quest.kind = kind
	quest.text = "How %s begins." % key
	quest.steps.assign(steps)
	quest.endings.assign(endings)
	for property in also:
		quest.set(property, also[property])
	QuestBook.add(key, quest)
	return quest


func fresh():
	Campaign.reset()
	Campaign.set_party(PARTY, 8)
	QuestBook.reload()
	told.clear()


func look():
	Campaign.quests.look()


## --- The check ---


func none_gets_stuck():
	log_line("======== none gets stuck ========")
	QuestBook.reload()
	var began := Time.get_ticks_msec()
	var check := QuestCheck.new()
	var wrong: Array = check.problems()
	log_line("    (%d quests, %d files read, %d ms)" % [QuestBook.all().size(), check.texts.size(), Time.get_ticks_msec() - began])
	ok(QuestBook.all().size() >= 6, "there are quests to check", "%d" % QuestBook.all().size())
	ok(wrong.is_empty(), "every quest there is can be begun, moved on and ended", "\n        ".join(PackedStringArray(wrong)))
	# What it finds, one broken quest at a time.
	var begun := {"by_flag": "quests_hatch_heard"}
	var side := QuestDefinition.Kind.SIDE
	var all_done := {"every_step_done": true}
	var by_hum := {"by_flag": "quests_hum_found"}
	var broken := {
		"nothing begins it": make("a", side, [], [ending("x", by_hum)]),
		"which nothing sets": make("b", side, [step("s", {"by_flag": "never_ever_set"})], [ending("x", all_done)], begun),
		"so it is never done": make("c", side, [step("s")], [ending("x", all_done)], begun),
		"the clue 'no_such_clue', and there is none": make("d", side, [step("s", {"by_clue": "no_such_clue"})], [ending("x", all_done)], begun),
		"no such item or gear": make("e", side, [step("s", {"by_item": "no_such_thing"})], [ending("x", all_done)], begun),
		"no_such.tres, and there is none": make("f", side, [step("s", {"by_fight": "res://data/encounters/no_such.tres"})], [ending("x", all_done)], begun),
		"nothing leads to it": make("g", side, [], [ending("x")], begun),
		"it never ends": make("h", side, [step("s", begun)], [], begun),
		"only a quest of the story does": make("i", side, [], [ending("x", {"by_flag": "quests_hum_found", "party_reaches_level": 9})], begun),
		"Can Be Let Go is off": make("j", side, [], [ending("x", {"let_go": true}), ending("y", by_hum)], begun),
		"it has no time limit": make("k", side, [], [ending("x", {"time_is_up": true}), ending("y", by_hum)], begun),
		"no board called 'nowhere'": make("l", QuestDefinition.Kind.WORK, [step("s", begun)], [], {"board": "nowhere"}),
		"where there is no ground": make("m", side, [step("s", {"by_flag": "quests_hum_found", "map": STAGE, "tile": Vector2i(200, 200)})], [ending("x", all_done)], begun),
		"names the quest 'nobody'": make("n", side, [], [ending("x", by_hum)], {"by_flag": "quests_hatch_heard", "part_of": "nobody"}),
		"two steps are called 's'": make("o", side, [step("s", begun), step("s", begun)], [ending("x", all_done)], begun),
		# Who wrote it, and what is in the margin.
		"written by 'bera'": make("p", side, [], [ending("x", by_hum)], {"by_flag": "quests_hatch_heard", "written_by": "bera"}),
		"a margin note with nothing in it": make("q", side, [], [ending("x", {"by_flag": "quests_hum_found", "margin_notes": notes([["enfina", ""]])})], begun),
		"a margin note by 'vell'": make("r", side, [], [ending("x", {"by_flag": "quests_hum_found", "margin_notes": notes([["vell", "Lies."]])})], begun),
		"margin note waits for the flag 'never_ever_set'": make("s", side, [], [ending("x", {"by_flag": "quests_hum_found", "margin_notes": notes([["enfina", "No.", "never_ever_set"]])})], begun),
		"so it is never shown": make("t", side, [], [ending("x", by_hum)], {"by_flag": "quests_hatch_heard", "left_out": "And one more."}),
		"the line left out of it waits for the flag 'never_ever_set'": make("u", side, [], [ending("x", by_hum)],
			{"by_flag": "quests_hatch_heard", "left_out": "And one more.", "left_out_until": "never_ever_set"}),
		# The four's own.
		"('Bera') is none of the four": make("v", QuestDefinition.Kind.PERSONAL, [], [ending("x", by_hum)], {"rest_talk": load(TALK), "for_or_from": "Bera"}),
		"its conversation at a rest never begins it": make("w", QuestDefinition.Kind.PERSONAL, [], [ending("x", by_hum)],
			{"rest_talk": load(TALK), "rest_talk_title": "cyrus_at_rest", "for_or_from": "cyrus"}),
		"starts at 'no_such_cue'": make("x", QuestDefinition.Kind.PERSONAL, [], [ending("x", by_hum)],
			{"rest_talk": load(TALK), "rest_talk_title": "no_such_cue", "for_or_from": "cyrus"}),
		"the move 'no_such_move', and there is none": gives_wrongly("y", {"moves": ["no_such_move"]}),
		"the move 'steal', which they have anyway": gives_wrongly("z", {"moves": ["steal"]}),
		"no gates to cast it through": gives_wrongly("aa", {"moves": ["wildfire"]}),
		"the look 'no_such_look', and there is none": gives_wrongly("ab", {"look": "no_such_look"}),
		"to 'vell', who is none of the four": gives_wrongly("ac", {"look": "try_mended_scarf", "gives_to": "vell"}),
	}
	for wanted in broken:
		var found: Array = check._of_a_quest("broken", broken[wanted], QuestBook.all())
		ok(found.any(func(said): return wanted in said), "it finds: %s" % wanted, "%s" % [found])
	for call in [["begin_quest", "no_such_quest", ""], ["end_quest", "try_oil", "no_such_end"], ["quest_step_done", "try_oil", "no_such_step"],
			["word_kept", "nobody", ""], ["keep_word", "try_oil", ""], ["leads", "bera", ""], ["is_here", "bera", ""],
			["has_something_to_say", "bera", ""], ["give_move", "cyrus", "no_such_move"], ["wear_look", "cyrus", "no_such_look"]]:
		ok(check._of_a_call(["x", call[0], call[1], call[2]], QuestBook.all()) != "", "and a conversation's %s(\"%s\", \"%s\")" % call)


## Margin notes: [[who, what they say, the flag it waits for]].
func notes(written: Array) -> Array[MarginNote]:
	var found: Array[MarginNote] = []
	for entry in written:
		var note := MarginNote.new()
		note.who = entry[0]
		note.says = entry[1]
		note.shown_once = entry[2] if entry.size() > 2 else ""
		found.append(note)
	return found


func gives_wrongly(key: String, gives: Dictionary) -> QuestDefinition:
	var one := ending("x", {"by_flag": "quests_hum_found"})
	for property in gives:
		if gives[property] is Array:
			one.get(property).assign(gives[property])
		else:
			one.set(property, gives[property])
	return make(key, QuestDefinition.Kind.PERSONAL, [], [one], {"by_flag": "quests_hatch_heard", "for_or_from": "cyrus"})


## --- How one goes ---


func how_one_goes():
	log_line("======== how one goes ========")
	fresh()
	var quests: QuestLog = Campaign.quests
	var side := QuestDefinition.Kind.SIDE
	var two_ends := func() -> Array:
		return [ending("loud", {"every_step_done": true, "by_flag": "t_loud"}), ending("quiet", {"every_step_done": true})]
	make("crates", side, [step("one", {"by_flag": "t_one"}), step("two", {"by_flag": "t_two"}), step("three", {"by_flag": "t_three", "optional": true})],
		two_ends.call(), {"by_flag": "t_begin"})
	look()
	ok(not quests.is_begun("crates") and told.is_empty(), "a quest waits for what begins it")
	# Done before anybody asked.
	Campaign.set_flag("t_two")
	Campaign.set_flag("t_begin")
	look()
	ok(quests.is_under_way("crates"), "its flag set, it begins by itself")
	ok(quests.is_step_done("crates", "two"), "and what was done before it began counts")
	ok(told == ["begun crates"], "told once, as begun and no more", "%s" % [told])
	ok(quests.open_steps("crates") == [0], "in order, only the first still to do is shown", "%s" % [quests.open_steps("crates")])
	QuestBook.quest("crates").in_order = false
	ok(quests.open_steps("crates") == [0, 2], "in any order, all of them are", "%s" % [quests.open_steps("crates")])
	ok(quests.followed() == "crates", "the first one begun is followed")
	told.clear()
	Campaign.set_flag("t_one")
	look()
	ok(quests.is_over("crates", "quiet"), "every step but the optional one done, it ends", "%s" % [Campaign.flags.get("quest_end:crates")])
	ok(told == ["over crates"], "told of as an end, not as a step as well", "%s" % [told])
	ok(not quests.came_to_nothing("crates") and quests.ending_text("crates") == "It ended quiet.", "settled, with the ending's own words")
	ok(quests.followed() == "", "and no longer followed")
	ok(not quests.begin("crates"), "it does not begin twice")
	fresh()
	make("crates", side, [step("one", {"by_flag": "t_one"}), step("two", {"by_flag": "t_two"})], two_ends.call())
	ok(Campaign.begin_quest("crates"), "a conversation begins one")
	Campaign.set_flag("t_one")
	look()
	ok(told == ["begun crates", "moved crates one"], "a step done is told of", "%s" % [told])
	ok(Campaign.quest_step_done("crates", "one") and not Campaign.quest_step_done("crates", "two"), "and a conversation can ask after it")
	Campaign.set_flag("t_loud")
	Campaign.set_flag("t_two")
	ok(Campaign.quest_over("crates", "loud"), "of two endings that could be, the first in the list is the one")
	# One quest waiting on another's ending.
	make("after", side, [], [ending("done", {"by_flag": "t_three"})], {"by_quest": "crates:loud"})
	make("not_after", side, [], [ending("done", {"by_flag": "t_three"})], {"by_quest": "crates:quiet"})
	look()
	ok(quests.is_under_way("after") and not quests.is_begun("not_after"), "another waits for one ending and not the other")
	ok(Campaign.end_quest("after", "done") and quests.is_over("after", "done"), "a conversation ends one by name")
	ok(not Campaign.end_quest("after", "done"), "once")
	# Believed, and found out.
	fresh()
	var lied := step("ask", {"by_flag": "t_one", "found_out_by": "t_truth", "the_truth": "It was a lie.", "never_found_out": "Nobody knew."})
	make("lie", side, [lied], [ending("x", {"by_flag": "t_two"})])
	Campaign.begin_quest("lie")
	Campaign.set_flag("t_one")
	look()
	ok(not lied.is_found_out(), "what was said stands as it was said")
	Campaign.set_flag("t_truth")
	ok(lied.is_found_out(), "until it is found out")
	# A chapter's own.
	fresh()
	make("later", QuestDefinition.Kind.STORY, [], [ending("x", {"by_flag": "t_two"})], {"by_flag": "t_begin", "chapter": 2})
	Campaign.set_flag("t_begin")
	look()
	ok(not quests.is_begun("later"), "one of Chapter II does not begin in the first")
	Campaign.begin_chapter(2)
	look()
	ok(quests.is_under_way("later"), "and does in its own")


## --- Time, promises, rumours ---


func time_and_words():
	log_line("======== time, and words given ========")
	fresh()
	var quests: QuestLog = Campaign.quests
	var side := QuestDefinition.Kind.SIDE
	var promise := QuestDefinition.Kind.PROMISE
	Campaign.calendar_minutes = 720
	make("ring", promise, [step("find", {"by_flag": "t_one"})], [ending("kept", {"word": QuestEnding.Word.KEPT}),
		ending("broken", {"word": QuestEnding.Word.BROKEN, "outcome": 1}), ending("late", {"word": QuestEnding.Word.FORGOTTEN, "outcome": 1, "time_is_up": true})],
		{"days_given": 2.0, "promised_to": "ann"})
	Campaign.give_word("ring")
	ok(quests.due("ring") == 720 + 2 * Light.MINUTES_A_DAY, "two days are two days from when it was given")
	ok(quests.due_text("ring").begins_with("By 12:00, ") and quests.due_text("ring").ends_with("2 days left"), "it always says by when, and how long is left", quests.due_text("ring"))
	Campaign.advance_clock(0.0, 1)
	look()
	ok(told.has("warned ring 1440"), "a day left is told of", "%s" % [told])
	told.clear()
	Campaign.advance_clock(17.0)
	look()
	look()
	ok(told.is_empty(), "nothing more is, with seven hours left", "%s" % [told])
	Campaign.advance_clock(2.0)
	look()
	look()
	ok(told == ["warned ring 300"], "and then once, with six or fewer", "%s" % [told])
	Campaign.advance_clock(6.0)
	look()
	ok(quests.is_over("ring", "late") and quests.came_to_nothing("ring"), "its time up, it ends that way")
	ok(Campaign.word_forgotten("ann") and not Campaign.word_kept("ann"), "and the word was forgotten")
	for how in [["kept", "keep_word", "word_kept"], ["broken", "break_word", "word_broken"]]:
		fresh()
		make("ring", promise, [], [ending("kept", {"word": QuestEnding.Word.KEPT}), ending("broken", {"word": QuestEnding.Word.BROKEN, "outcome": 1})], {"for_or_from": "ann"})
		Campaign.give_word("ring")
		Campaign.call(how[1], "ring")
		ok(Campaign.call(how[2], "ann"), "a word %s is remembered by whoever it was given to" % how[0])
	# No ending for its time: it comes to nothing all the same.
	fresh()
	make("errand", side, [], [ending("x", {"by_flag": "t_one"})], {"due_day": 2, "due_hour": 6})
	Campaign.begin_quest("errand")
	ok(quests.due("errand") == Light.MINUTES_A_DAY + 360, "a day of the story and an hour is a time too")
	Campaign.calendar_minutes = quests.due("errand")
	look()
	ok(quests.is_over("errand", QuestLog.LATE) and quests.ending_text("errand") != "", "with nothing written for it, the Journal has words of its own", quests.ending_text("errand"))
	# The chapter ends.
	fresh()
	make("forgot", promise, [], [ending("kept", {"word": QuestEnding.Word.KEPT})], {"for_or_from": "bea", "chapter": 1})
	make("stays", side, [], [ending("x", {"by_flag": "t_one"})], {"chapter": 1})
	make("goes", side, [], [ending("x", {"by_flag": "t_one"}), ending("gone", {"chapter_ends": true, "outcome": 1})], {"chapter": 1})
	for key in ["forgot", "stays", "goes"]:
		Campaign.begin_quest(key)
	Campaign.begin_chapter(2)
	ok(quests.is_over("forgot") and Campaign.word_forgotten("bea"), "a word neither kept nor broken by its chapter's end is forgotten")
	ok(quests.is_under_way("stays"), "a quest goes on into the next chapter")
	ok(quests.is_over("goes", "gone") and quests.ended_in("goes") == 1, "unless one of its endings is the chapter's, and then it ended in that one")
	# Let go.
	fresh()
	make("walk", side, [], [ending("x", {"by_flag": "t_one"}), ending("walked", {"let_go": true, "outcome": 1})], {"can_be_let_go": true})
	make("hold", side, [], [ending("x", {"by_flag": "t_one"})])
	Campaign.begin_quest("walk")
	Campaign.begin_quest("hold")
	quests.ask("let_go", "walk")
	quests.ask("let_go", "hold")
	ok(quests.is_over("walk", "walked") and quests.is_under_way("hold"), "one that can be is let go, by an ending of its own, and another is not")
	# A rumour, and what comes of it.
	fresh()
	make("hum", QuestDefinition.Kind.RUMOUR, [], [], {"heard_at": "By the well."})
	make("pump", side, [], [ending("x", {"by_flag": "t_two"})], {"by_flag": "t_one", "grew_from": "hum"})
	Campaign.hear_rumour("hum")
	ok(quests.is_under_way("hum") and quests.followed() == "", "a rumour heard is kept, and not followed")
	Campaign.set_flag("t_one")
	look()
	ok(quests.is_over("hum", QuestLog.BECAME) and quests.is_under_way("pump") and quests.followed() == "pump", "and it goes into the quest that grows from it")


func what_it_gives():
	log_line("======== what it gives ========")
	fresh()
	var quests: QuestLog = Campaign.quests
	make("pay", QuestDefinition.Kind.STORY, [], [ending("x", {"by_flag": "t_one", "gold": 25, "sets_flag": "t_given", "party_reaches_level": 10})])
	var small := ending("x", {"by_flag": "t_one", "party_reaches_level": 30})
	small.items.assign(["pebble", "pebble"])
	small.clues.assign(["duty_roster"])
	make("small", QuestDefinition.Kind.SIDE, [], [small])
	Campaign.begin_quest("pay")
	Campaign.begin_quest("small")
	var gold := Campaign.gold
	var pebbles := 0
	var bags := {}
	# Nobody has any room.
	for key in PARTY:
		pebbles += Campaign.count_of(key, "pebble")
		var bag: Array = Campaign.inventory_of(key)
		bags[key] = bag.duplicate()
		for i in bag.size():
			if bag[i] == "":
				bag[i] = "medicine"
	Campaign.set_flag("t_one")
	look()
	ok(Campaign.gold == gold + 25 and Campaign.flag("t_given"), "gold and a flag")
	ok(Campaign.party_level == 10, "a level, from a quest of the story and not from the other", "%d" % Campaign.party_level)
	ok(Campaign.knows_clue("duty_roster"), "a clue")
	ok(quests.owed() == ["pebble", "pebble"], "with no room in any bag, its items wait", "%s" % [quests.owed()])
	for key in PARTY:
		Campaign.inventory_of(key).assign(bags[key])
	look()
	var now := 0
	for key in PARTY:
		now += Campaign.count_of(key, "pebble")
	ok(now == pebbles + 2 and quests.owed().is_empty(), "and are given once there is some", "%d" % now)


## A save, a new game, and what the story keeps.
func what_stays():
	log_line("======== what stays ========")
	fresh()
	var quests: QuestLog = Campaign.quests
	make("long", QuestDefinition.Kind.SIDE, [step("one", {"by_flag": "t_one"}), step("two", {"by_flag": "t_two"})], [ending("x", {"every_step_done": true})])
	Campaign.begin_quest("long")
	Campaign.set_flag("t_one")
	look()
	var save: Dictionary = Campaign.snapshot("", Vector2.ZERO)
	Campaign.reset()
	look()
	ok(not quests.is_begun("long"), "a new game has none of it")
	told.clear()
	# As Campaign.restore puts a save on, without going anywhere.
	Campaign.flags = save.flags.duplicate(true)
	quests.hush()
	look()
	ok(quests.is_under_way("long") and quests.is_step_done("long", "one"), "a save has all of it")
	ok(told.is_empty(), "and none of it is told of as news", "%s" % [told])
	Campaign.set_flag("t_two")
	look()
	ok(told == ["over long"], "what happens after is", "%s" % [told])


func work_and_bounties():
	log_line("======== work for pay ========")
	fresh()
	var quests: QuestLog = Campaign.quests
	var work := QuestDefinition.Kind.WORK
	make("rats", work, [step("kill", {"by_fight": RATS})], [], {"board": "b", "pay": 30})
	make("wait", work, [step("kill", {"by_flag": "t_one"})], [], {"board": "b", "pay": 30, "by_flag": "t_posted"})
	make("rook", work, [], [], {"board": "b", "pay": 40, "pay_alive": 80, "bounty_on": "sellsword"})
	var states := func() -> Dictionary:
		var found := {}
		for notice in quests.work_on("b"):
			found[notice.key] = notice.state
		return found
	ok(states.call() == {"rats": "open", "rook": "open"}, "a board has what is up, and not what waits for something", "%s" % [states.call()])
	Campaign.set_flag("t_posted")
	ok(states.call().has("wait"), "until it is so")
	look()
	ok(not quests.is_begun("wait"), "a notice never begins by itself")
	quests.ask("take_work", "rats")
	quests.ask("take_work", "rook")
	ok(states.call().rats == "taken" and quests.is_under_way("rook"), "one is taken on")
	quests.ask("take_pay", "rats")
	ok(quests.is_under_way("rats"), "and not paid for before it is done")
	# The fight, through a copy of it as an ambush or a network makes one.
	var fight: EncounterDefinition = load(RATS)
	var copy: EncounterDefinition = fight.duplicate()
	copy.set_meta(&"file", Campaign.fight_file(fight))
	ok(Campaign.fight_file(copy) == fight.resource_path, "a copy of a fight is still known by its file")
	Campaign.last_fight = {}
	Campaign.note_fight_won(copy)
	ok(Campaign.flag("won:quests_rats") and quests.is_ready_for_pay("rats"), "a fight won leaves its flag, and the work is done")
	ok(states.call().rats == "ready", "and the pay is waiting")
	var gold := Campaign.gold
	quests.ask("take_pay", "rats")
	ok(Campaign.gold == gold + 30 and quests.is_over("rats", QuestLog.PAID) and not quests.came_to_nothing("rats"), "which is had, and settles it")
	quests.ask("take_pay", "rats")
	ok(Campaign.gold == gold + 30, "once")
	# A bounty.
	Campaign.last_fight = {"fell": {"sellsword": 1}}
	Campaign.note_fight_won(fight)
	ok(quests.bounty("rook") == "dead" and quests.pay_of("rook") == 40, "brought in dead, the one pay", quests.bounty("rook"))
	Campaign.last_fight = {"taken": {"sellsword": 1}}
	Campaign.note_fight_won(fight)
	ok(quests.bounty("rook") == "alive" and quests.pay_of("rook") == 80, "alive, the other", quests.bounty("rook"))
	Campaign.hand_over("sellsword")
	ok(quests.bounty("rook") == "alive", "handed over, still alive")
	Campaign.last_fight = {"taken": {"sellsword": 1}}
	Campaign.note_fight_won(fight)
	Campaign.let_go("sellsword")
	ok(quests.bounty("rook") == "" and not quests.is_ready_for_pay("rook"), "let go, not brought in at all")


## --- On the stage ---


func open_stage():
	Campaign.current_map = STAGE
	scene = load("res://scenes/exploration.tscn").instantiate()
	get_tree().root.add_child(scene)
	await settle(6)
	scene.end_blocking_interaction()


func close_stage():
	scene.queue_free()
	MenuPause.clear(get_tree())
	await settle(3)


func thing(called: String) -> Node2D:
	return scene.get_node(ExplorationScene.MAP_NODE).find_child(called, true, false)


func at_tile(tile: Vector2i) -> Vector2:
	return scene._tile_map.to_global(scene._tile_map.map_to_local(tile))


## A conversation of the stage's, its answers picked by what they begin with; every line it said.
func talk(cue: String, picks: Array = []) -> Array:
	var said := []
	var waiting := picks.duplicate()
	var line = await DialogueManager.get_next_dialogue_line(load(TALK), cue)
	for i in 30:
		if line == null:
			break
		said.append(line.text)
		var next: String = line.next_id
		if not line.responses.is_empty():
			var wanted: String = waiting.pop_front() if not waiting.is_empty() else ""
			var found = null
			for response in line.responses:
				if wanted != "" and response.text.begins_with(wanted) and response.is_allowed:
					found = response
			if found == null:
				said.append("(no answer '%s')" % wanted if wanted != "" else "(asked)")
				break
			next = found.next_id
		line = await DialogueManager.get_next_dialogue_line(load(TALK), next)
	return said


func on_the_stage():
	log_line("======== on the stage ========")
	fresh()
	var quests: QuestLog = Campaign.quests
	await open_stage()
	ok(thing("Board") is WorkBoard and thing("WellTalk") is Overheard, "it has a board and talk to overhear")
	# The question: the ledger, the captain, what they make, the ditch.
	var said: Array = await talk("oda", ["We will find out"])
	ok(quests.is_under_way("try_oil") and quests.followed() == "try_oil", "Oda asks, and the quest is on", "%s" % [said])
	await talk("ledger")
	ok(Campaign.quest_step_done("try_oil", "count"), "the ledger moves it on")
	said = await talk("vell", ["How much", "Nothing"])
	var asked: QuestStep = QuestBook.quest("try_oil").steps[1]
	ok(Campaign.quest_step_done("try_oil", "vell") and not asked.is_found_out(), "the captain's thirty are written down, and believed", "%s" % [said])
	said = await talk("vell", ["Ten crates"])
	ok(said.any(func(line): return "no answer" in line), "nothing to confront him with yet", "%s" % [said])
	Campaign.connect_clues("ledger_count", "captain_claim")
	look()
	ok(Campaign.quest_step_done("try_oil", "missing") and asked.is_found_out(), "the two set side by side give him away")
	await talk("letter")
	await talk("roster")
	Campaign.connect_clues("torn_letter", "duty_roster")
	said = await talk("oda", ["Out by the ditch"])
	ok(quests.is_over("try_oil", "told") and Campaign.flag("quests_vell_named"), "Oda told, it is settled", "%s" % [said])
	ok(Campaign.party_level == 11, "and the party is level 11", "%d" % Campaign.party_level)
	# The word given.
	await talk("ilse", ["You have our word"])
	ok(quests.is_under_way("try_lantern"), "a word given to Ilse")
	thing("LanternStash").use(scene)
	look()
	ok(Campaign.party_carries("lantern") and Campaign.quest_step_done("try_lantern", "find"), "the lantern is where she said")
	await talk("ilse", ["Here it is"])
	ok(Campaign.word_kept("ilse") and not Campaign.party_carries("lantern"), "handed over, the word is kept")
	# The talk by the well.
	var listen: Overheard = thing("WellTalk")
	listen.line_seconds = 0.05
	await settle(20)
	ok(not quests.is_begun("try_hum_rumour"), "nothing heard from across the yard")
	scene.party.teleport(at_tile(Vector2i(10, 9)))
	var waited := 0
	while not quests.is_begun("try_hum_rumour") and waited < 400:
		waited += 1
		await get_tree().process_frame
	ok(quests.is_under_way("try_hum_rumour"), "stood by, it is heard to the end", "%d frames" % waited)
	thing("HatchNote").use(scene)
	look()
	ok(quests.is_under_way("try_hum") and quests.is_over("try_hum_rumour", QuestLog.BECAME), "the hatch makes a quest of it")
	await the_board()
	await a_rest_too_long()
	await close_stage()


## A rest spot's hour, when something is due within it.
func a_rest_too_long():
	var spot := RestSpot.new()
	scene.get_node(ExplorationScene.MAP_NODE).add_child(spot)
	var warned := func() -> Array:
		spot._open_menu()
		var found := spot._menu.find_children("TooLongFor*", "Label", true, false).map(func(label): return label.text)
		spot._close_menu()
		return found
	make("soon", QuestDefinition.Kind.SIDE, [], [ending("x", {"by_flag": "t_never"})], {"days_given": 0.5})
	Campaign.begin_quest("soon")
	ok(warned.call().is_empty(), "a rest says nothing with half a day left", "%s" % [warned.call()])
	Campaign.calendar_minutes += 690
	ok(warned.call() == ["An hour is too long for: Soon"], "and says what its hour is too long for, with half an hour left", "%s" % [warned.call()])
	spot.queue_free()
	await settle()


func the_board():
	var quests: QuestLog = Campaign.quests
	thing("Board").use(scene)
	await settle()
	var panel: WorkBoardPanel = scene.get_node_or_null("WorkBoardPanel")
	ok(panel != null and get_tree().paused, "the board opens, and the game waits")
	if panel == null:
		return
	var notice := func(key: String) -> Node: return panel.find_child(key, true, false)
	var button := func(key: String) -> Button: return notice.call(key).find_child("Do", true, false)
	ok(notice.call("try_rats") != null and notice.call("try_rook") != null, "with its two notices")
	button.call("try_rats").pressed.emit()
	await settle()
	ok(quests.is_under_way("try_rats") and button.call("try_rats") == null, "one is taken on off it")
	Campaign.set_flag("won:quests_rats")
	look()
	await settle()
	var gold := Campaign.gold
	ok(button.call("try_rats") != null and "30" in button.call("try_rats").text, "done, its pay is there to be had")
	button.call("try_rats").pressed.emit()
	ok(Campaign.gold == gold + 30 and quests.is_over("try_rats"), "and is")
	panel.close()
	await settle()
	ok(not get_tree().paused, "closed, the game goes on")


## --- The map ---


func on_the_map():
	log_line("======== how much the map shows ========")
	fresh()
	await open_stage()
	var memory: MapMemory = scene.memory
	Campaign.begin_quest("try_oil")
	GameSettings.set_quest_marks(GameSettings.QuestMarks.NOTHING)
	ok(memory.quest_marks().is_empty() and not memory.points_at_a_quest(), "A: nothing")
	GameSettings.set_quest_marks(GameSettings.QuestMarks.NEIGHBOURHOOD)
	ok(memory.quest_marks().size() == 3, "B: every step still to do here has its ground shaded", "%d" % memory.quest_marks().size())
	GameSettings.set_quest_marks(GameSettings.QuestMarks.SPOT)
	var nearest: Vector2i = memory.quest_marks()[0].tile
	for mark in memory.quest_marks():
		if memory.standing_at().distance_to(Vector2(mark.tile)) < memory.standing_at().distance_to(Vector2(nearest)):
			nearest = mark.tile
	ok(memory.points_at_a_quest() and memory.way_target().is_equal_approx(at_tile(nearest)), "C: the arrow points at the nearest of them", "%s %s" % [nearest, memory.way_target()])
	memory.toggle_pin(Vector2i(5, 5))
	ok(not memory.points_at_a_quest(), "a pin put down comes before it")
	memory.toggle_pin(Vector2i(5, 5))
	Campaign.quests.follow("")
	ok(memory.quest_marks().is_empty() and not memory.points_at_a_quest(), "not followed, it is not shown")
	Campaign.begin_quest("try_hum")
	Campaign.quests.follow("try_hum")
	var other := memory.quest_elsewhere()
	ok(other.size() == 1 and other[0].place == "the cellar under the ditch" and other[0].get("door") == Vector2i(29, 16), "one on another map names it, and rings the door to it", "%s" % [other])
	ok(memory.way_target().is_equal_approx(at_tile(Vector2i(29, 16))), "and the arrow goes to the door")
	# The map screen itself.
	for which in GameSettings.QuestMarks.size():
		GameSettings.set_quest_marks(which)
		memory.screen.open()
		await settle(2)
		var line: Label = scene.find_child("QuestLine", true, false)
		if line == null:
			line = memory.screen.find_child("QuestLine", true, false)
		ok(line != null and line.text.begins_with("What hums under the ditch"), "the map screen names the one followed (%d)" % which, line.text if line != null else "none")
		if line != null:
			ok(("cellar" in line.text) == (which > 0), "and where it leads, but for A", line.text)
			if which == 2:
				var choice: Node = memory.screen.find_child("QuestMarksChoice", true, false)
				ok(choice.buttons.size() == 3 and choice.buttons[2].button_pressed, "all three to pick from stand over the map, the one chosen lit")
				choice.buttons[1].pressed.emit()
				ok(GameSettings.quest_marks() == GameSettings.QuestMarks.NEIGHBOURHOOD, "and a press picks one")
				var way: Node = memory.screen.find_child("WayChoice", true, false)
				ok(way.buttons.size() == 2 and not way.buttons[0].button_pressed and not way.buttons[1].button_pressed, "beside them the arrow and the path, both off")
				way.buttons[0].button_pressed = true
				way.buttons[1].button_pressed = true
				ok(GameSettings.way_path() and GameSettings.way_arrow(), "both may be on")
				way.buttons[0].button_pressed = false
				ok(GameSettings.way_path() and not GameSettings.way_arrow(), "either")
				way.buttons[1].button_pressed = false
				ok(not GameSettings.way_path() and not GameSettings.way_arrow(), "or neither")
		memory.screen.close()
		await settle(2)
	await close_stage()


## The arrow and the path on the ground (the designer, 2026-12-11), to what the map shows of the quest and no further.
func the_way_there():
	log_line("======== the way there: an arrow and a path ========")
	fresh()
	await open_stage()
	var memory: MapMemory = scene.memory
	Campaign.begin_quest("try_oil")
	GameSettings.set_quest_marks(GameSettings.QuestMarks.NEIGHBOURHOOD)
	GameSettings.set_way_arrow(true)
	GameSettings.set_way_path(true)
	scene.party.teleport(at_tile(Vector2i(10, 8)))
	await wait(0.4)
	var to := memory.way()
	ok(to.get("kind", "") == "quest" and to.reach > 1.0, "with the neighbourhood shown, that is what they lead to", "%s" % to)
	ok(not memory.quest_marks().any(func(mark): return (Vector2(mark.tile) + Vector2(0.5, 0.5)).is_equal_approx(to.at)), "and not the spot in it")
	ok(_walks(memory.path.route), "the path goes step by step over ground the party has seen", "%s" % [memory.path.route])
	var grounds: Array = memory.quest_marks().map(func(mark): return MapMemory.neighbourhood(mark))
	scene.party.teleport(at_tile(_tile_inside(grounds[0])))
	await wait(0.4)
	ok(memory.way().is_empty() and memory.path.route.is_empty() and not memory.arrow.shown_at.is_finite(), "inside it, nothing leads on: the rest is looking round", "%s" % memory.way())
	GameSettings.set_quest_marks(GameSettings.QuestMarks.NOTHING)
	ok(memory.way().get("kind", "") != "quest", "with nothing shown of it, nothing leads to it")
	# The whole way, through a door that is shut; and only as far as has been seen.
	GameSettings.set_quest_marks(GameSettings.QuestMarks.SPOT)
	for mark in memory.quest_marks():
		scene.party.teleport(at_tile(Vector2i(10, 8)))
		await settle(2)
		memory.toggle_pin(mark.tile)
		await wait(0.2)
		var route: Array = memory.path.route
		if memory.path.goes_all_the_way:
			ok(_near(route[-1], mark.tile), "to a pin at %s, all the way" % mark.tile, "%s" % [route])
		else:
			var more: Array = [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN].filter(func(side): return not memory.has_seen(route[-1] + side))
			ok(_walks(route) and not more.is_empty(), "to a pin at %s, past ground nobody has been on: as far as there is more to see" % mark.tile, "%s" % [route])
		memory.toggle_pin(mark.tile)
	var seen: PackedByteArray = memory.record().seen
	seen.fill(255)
	memory.record().seen = seen
	for mark in memory.quest_marks():
		scene.party.teleport(at_tile(Vector2i(10, 8)))
		memory.toggle_pin(mark.tile)
		await wait(0.2)
		var route: Array = memory.path.route
		ok(memory.path.goes_all_the_way and _walks(route) and _near(route[-1], mark.tile), "the map known, all the way to %s" % mark.tile, "%s" % [route])
		if route.size() > 4:
			scene.party.teleport(at_tile(route[3]))
			await wait(0.1)
			ok(memory.path.route.size() == route.size() - 3 and memory.path.route[0] == route[3], "and walking along it leaves it behind")
		memory.toggle_pin(mark.tile)
	GameSettings.set_way_path(false)
	await settle(2)
	ok(memory.path.route.is_empty(), "off, there is no path")
	memory.toggle_pin(Vector2i(0, 0))
	memory.toggle_pin(Vector2i(30, 14))
	await wait(0.3)
	ok(memory.arrow.shown_at.is_finite(), "and the arrow is there without it")
	GameSettings.set_way_arrow(false)
	await settle(2)
	ok(not memory.arrow.shown_at.is_finite(), "off, it is not")
	GameSettings.set_way_arrow(true)
	await close_stage()


## Whether every step of `route` is one the party could take, over ground it has seen, a shut door's tile walked into as if open.
func _walks(route: Array) -> bool:
	var doors := scene.doors_to_open()
	for i in range(1, route.size()):
		if not scene.memory.has_seen(route[i]) or not (doors.has(route[i]) or scene.steps_between(route[i - 1], route[i])):
			return false
	return route.size() > 1


func _near(a: Vector2i, b: Vector2i) -> bool:
	return maxi(absi(a.x - b.x), absi(a.y - b.y)) <= 1


func _tile_inside(ground: Dictionary) -> Vector2i:
	var best := Vector2i(ground.at.floor())
	for y in range(-3, 4):
		for x in range(-3, 4):
			var tile := Vector2i(ground.at.floor()) + Vector2i(x, y)
			if scene.is_walkable(scene._tile_map.map_to_local(tile)) and (Vector2(tile) + Vector2(0.5, 0.5)).distance_to(ground.at) < ground.reach - 0.2:
				return tile
	return best


## --- The Journal ---


func the_journal():
	log_line("======== the Journal ========")
	fresh()
	var quests: QuestLog = Campaign.quests
	if Journal._toast_layer != null and is_instance_valid(Journal._toast_layer):
		for note in Journal._toast_layer.get_children():
			note.queue_free()
	await settle()
	Campaign.begin_quest("try_oil")
	ok(Journal.toast_text().begins_with("New quest: Where does the oil go?"), "a quest begun slides in at the corner", Journal.toast_text())
	Campaign.learn_clue("ledger_count")
	look()
	ok(Journal.toasts().size() == 3 and Journal.toast_text().begins_with("Further on:"), "and one moved on, under the clue that did it", "%s" % [Journal.toasts()])
	Journal.open()
	ok(Journal.quests_showing(), "the Journal opens on the quests after that")
	var page := Journal.quest_text()
	ok(Journal._detail_title.text == "Where does the oil go?", "headed by the question it asks", Journal._detail_title.text)
	ok("forty crates in this month" in page and "It does not add up yet." in page, "with what has been found out", page)
	ok(not "Ask the captain" in page, "and not what there still is to find", page)
	Campaign.learn_clue("captain_claim")
	look()
	ok("Connect them" in Journal.quest_text() and Journal._connect.visible, "its clues are under it, to be connected there")
	Journal.pick("ledger_count")
	Journal.pick("captain_claim")
	ok(Journal.connect_picked() == "skimming", "and are")
	look()
	page = Journal.quest_text()
	ok("~Captain Vell says thirty" in page and "Forty came in. Vell said thirty to our faces." in page, "what he said is struck through, with the truth under it", page)
	# A promise under it.
	Campaign.give_word("try_lantern")
	Journal._rebuild()
	var listed := []
	for section in QuestPage.sections():
		for entry in section.keys:
			listed.append([section.heading, entry[0], entry[1]])
	ok(listed == [["Under way", "try_oil", 0], ["Under way", "try_lantern", 1]], "a promise stands under the quest it is part of", "%s" % [listed])
	Journal.show_quest("try_lantern")
	page = Journal.quest_text()
	ok("A word given to Ilse" in page and "left" in page and "Find a lantern." in page, "with who it was given to, by when, and what to do", page)
	# Followed, and let go.
	Journal._follow.pressed.emit()
	ok(quests.followed() == "try_lantern" and Journal._follow.text == "Stop following", "another can be followed")
	ok(not Journal._let_go.visible, "a promise has no Let It Go")
	Journal.show_quest("try_oil")
	Journal._let_go.pressed.emit()
	ok(quests.is_under_way("try_oil") and Journal._let_go.text.begins_with("Sure"), "letting one go asks first")
	Journal._let_go.pressed.emit()
	ok(quests.is_over("try_oil", "walked") and "We let it go." in Journal.quest_text(), "and then does")
	ok(QuestPage.sections().any(func(section): return section.heading == "Come to nothing" and section.keys == [["try_oil", 0]]), "it is under Come To Nothing", "%s" % [QuestPage.sections()])
	# The other pages are where they were.
	Journal.toggle_quests()
	ok(not Journal.quests_showing() and Journal.listed().has("ledger_count"), "the clues are a button away", "%s" % [Journal.listed()])
	Journal.toggle_codex()
	ok(Journal._heading.text == "Enemy Codex", "and so is the codex")
	Journal.toggle_quests()
	ok(Journal.quests_showing() and Journal._heading.text == "Quests", "and back")
	Journal.close()
	await settle()
	Journal.open()
	ok(Journal.quests_showing(), "it opens on the page it was left at")
	Journal.close()
	ok(not get_tree().paused, "and lets the game go on")


func the_account():
	log_line("======== the account ========")
	fresh()
	for key in ["try_oil", "try_lantern", "try_hum", "try_rook"]:
		Campaign.quests.begin(key)
	Campaign.learn_clue("captain_claim")
	look()
	Campaign.end_quest("try_oil", "paid_off")
	Campaign.break_word("try_lantern")
	var account: Dictionary = Campaign.quests.account_of(1)
	ok(account.settled.size() == 1 and "sixty gold" in account.settled[0][1], "how it ended, in the account's own words", "%s" % [account.settled])
	ok(account.words == [["A lantern for the wall", "broken"]], "what became of a word", "%s" % [account.words])
	ok(account.open == ["What hums under the ditch"], "what is still open, of what is in the account", "%s" % [account.open])
	ok(account.never.size() == 1 and "nobody asked him again" in account.never[0], "and what nobody ever found out", "%s" % [account.never])
	var done := [false]
	var show_it := func():
		await Campaign.show_account()
		done[0] = true
	show_it.call()
	await settle()
	var page := get_tree().root.get_node_or_null("ChapterAccount")
	ok(page != null and get_tree().paused and not done[0], "it is a page of its own, and the conversation waits for it")
	if page != null:
		ok(page.find_children("*", "Label", true, false).any(func(label): return "nobody ever found out" in label.text), "with all of that on it")
		page.close()
	await settle(2)
	ok(done[0] and not get_tree().paused, "closed, it goes on")


## --- Written by one of the four (the designer's Q6) ---


func written_by_somebody():
	log_line("======== written by somebody ========")
	fresh()
	for who in ["cyrus", "enfina", "alithia", "prometheus"]:
		var ink: Color = CombatantDatabase.combatants[who].ink
		ok(ink != Color("dce8f5") and ink.get_luminance() > 0.35, "%s has an ink of their own, light enough for the dark page" % who, "%s" % ink.to_html(false))
	make("tale", QuestDefinition.Kind.STORY, [step("one", {"by_flag": "t_one", "margin_notes": notes([["prometheus", "1. It was raining."], ["cyrus", "Not what happened.", "t_cyrus"]])})],
		[ending("x", {"every_step_done": true, "by_flag": "t_end"})],
		{"by_flag": "t_begin", "written_by": "enfina", "left_out": "I was afraid.", "left_out_until": "t_afraid", "margin_notes": notes([["alithia", "So was I.", "t_afraid"]])})
	var box := VBoxContainer.new()
	box.size = Vector2(560, 400)
	get_tree().root.add_child(box)
	var page := func() -> String:
		for child in box.get_children():
			box.remove_child(child)
			child.queue_free()
		QuestPage.fill(box, "tale", [], Callable())
		return QuestPage.text_of(box)
	var label_saying := func(words: String) -> Control:
		for node in box.find_children("*", "Control", true, false):
			if (node is Label or node is RichTextLabel) and words in node.text:
				return node
		return null
	Campaign.set_flag("t_begin")
	look()
	var said: String = page.call()
	ok(said.ends_with("Enfina"), "her name is at the foot of the page", said)
	ok(not "afraid" in said and not "raining" in said, "nothing on it of what was left out, or of a note on what is still to do", said)
	var enfina: CombatantDefinition = CombatantDatabase.combatants["enfina"]
	ok(label_saying.call("How tale begins.").get_theme_color("default_color") == enfina.ink, "what she wrote is in her ink")
	# Her own hand, once there is a font for it.
	var hand := FontVariation.new()
	enfina.handwriting = hand
	page.call()
	ok(label_saying.call("How tale begins.").get_theme_font("normal_font") == hand and label_saying.call("Enfina").get_theme_font("font") == hand, "and in her handwriting, given a font")
	enfina.handwriting = null
	told.clear()
	Campaign.set_flag("t_one")
	look()
	said = page.call()
	ok("It was raining." in said and "- Prometheus" in said and not "Not what happened." in said, "a step done, the note beside it is there, with who wrote it", said)
	ok(told == ["moved tale one"], "told of with the step, not again", "%s" % [told])
	ok(label_saying.call("It was raining.").get_theme_color("font_color") == CombatantDatabase.combatants["prometheus"].ink, "in his ink, not hers")
	ok(box.find_child("Margin", true, false) != null and box.find_child("LeftOut", true, false) == null, "in a margin of its own")
	told.clear()
	Campaign.set_flag("t_cyrus")
	look()
	ok(told == ["note tale cyrus"] and "Not what happened." in page.call(), "a note that comes later is told of", "%s" % [told])
	ok(Journal.toasts().any(func(line): return "Cyrus wrote in the margin: Tale" in line), "in the corner, by who wrote it", "%s" % [Journal.toasts()])
	told.clear()
	Campaign.set_flag("t_afraid")
	look()
	said = page.call()
	ok("I was afraid." in said and "So was I." in said, "what she left out is added, once she owns up to it", said)
	ok(told.has("owned up tale enfina") and told.has("note tale alithia") and told.size() == 2, "and told of", "%s" % [told])
	ok(box.find_child("LeftOut", true, false) != null, "with a mark that it was put in afterwards")
	ok(Journal.toasts().any(func(line): return "Enfina owns up to something: Tale" in line), "the corner says whose it is", "%s" % [Journal.toasts()])
	# A save put back: none of it is news.
	var kept := Campaign.snapshot(STAGE, Vector2.ZERO)
	told.clear()
	Campaign.restore(kept)
	look()
	ok(told.is_empty(), "read from a save, none of it is news", "%s" % [told])
	# Nobody's: as it always was.
	make("plain", QuestDefinition.Kind.SIDE, [], [ending("x", {"by_flag": "t_never"})], {"by_flag": "t_begin"})
	look()
	for child in box.get_children():
		box.remove_child(child)
		child.queue_free()
	QuestPage.fill(box, "plain", [], Callable())
	ok(box.find_child("WrittenBy", true, false) == null and label_saying.call("How plain begins.").get_theme_color("default_color") == QuestPage.INK, "one nobody wrote has no name and the Journal's own ink")
	box.queue_free()
	await settle()


## --- The four's own, begun at a rest (the designer's Q11) ---


func brought_up_at_a_rest():
	log_line("======== brought up at a rest ========")
	fresh()
	var quests: QuestLog = Campaign.quests
	var own := QuestDefinition.Kind.PERSONAL
	var offered := func() -> Array:
		return quests.said_at_a_rest().filter(func(key): return not key.begins_with("try_"))
	make("one", own, [], [ending("x", {"by_flag": "t_never"})], {"rest_talk": load(TALK), "for_or_from": "enfina", "by_flag": "t_ready", "chapter": 2})
	look()
	ok(offered.call().is_empty() and not Campaign.has_something_to_say("enfina"), "nothing to say before its time")
	Campaign.set_flag("t_ready")
	look()
	ok(offered.call().is_empty(), "nor before its chapter")
	Campaign.chapter = 2
	look()
	ok(offered.call() == ["one"] and Campaign.has_something_to_say("enfina"), "in it, she has", "%s" % [offered.call()])
	ok(quests.rest_line("one") == "Enfina has something to say", "and the rest says so", quests.rest_line("one"))
	ok(not quests.is_begun("one"), "and it does not begin by itself")
	make("two", own, [], [ending("x", {"by_flag": "t_never"})], {"rest_talk": load(TALK), "for_or_from": "enfina"})
	make("three", own, [], [ending("x", {"by_flag": "t_never"})], {"rest_talk": load(TALK), "for_or_from": "prometheus"})
	ok(offered.call() == ["one", "three"], "one line each, for whoever has several", "%s" % [offered.call()])
	Campaign.party_state["prometheus"] = {"hp": 0, "alive": false}
	ok(offered.call() == ["one"] and not Campaign.is_here("prometheus"), "nobody fallen has one", "%s" % [offered.call()])
	Campaign.party_state.erase("prometheus")
	Campaign.begin_quest("one")
	ok(offered.call().has("two") and offered.call().has("three"), "begun, it makes way for her next", "%s" % [offered.call()])
	# Put off past its chapter.
	fresh()
	make("one", own, [], [ending("x", {"by_flag": "t_never"})], {"rest_talk": load(TALK), "for_or_from": "enfina", "chapter": 1})
	ok(offered.call() == ["one"], "put off, it is there at the next rest")
	Campaign.chapter = 2
	ok(offered.call().is_empty(), "until its chapter is over")
	QuestBook.quest("one").waits_past_its_chapter = true
	ok(offered.call() == ["one"], "unless it Waits Past Its Chapter")
	# Between a dungeon's fights.
	var panel := RestPanel.new()
	get_tree().root.add_child(panel)
	var line := panel.find_child("HearOut_one", true, false) as Button
	ok(line != null and line.text == "Enfina has something to say", "the rest between fights has the line too")
	Campaign.begin_quest("one")
	panel._heard_out()
	ok(panel.visible and panel.find_child("HearOut_one", true, false) == null, "and not once it has been said")
	panel.queue_free()
	# Who leads.
	ok(Campaign.leads("enfina") and not Campaign.leads("cyrus"), "a conversation can ask who leads", Campaign.leader())
	Campaign.set_leader("cyrus")
	ok(Campaign.leads("Cyrus") and Campaign.is_here("enfina"), "and who is there")
	Campaign.remove_member("enfina")
	ok(not Campaign.is_here("enfina"), "nobody who is not in the party is")


## --- Theirs alone ---


func theirs_alone():
	log_line("======== theirs alone ========")
	fresh()
	var own := QuestDefinition.Kind.PERSONAL
	var cyrus: CombatantDefinition = CombatantDatabase.combatants["cyrus"]
	# What looks at somebody's moves gathers them in a list of its own (it was the character's own list until this day).
	var own_moves := cyrus.skills.duplicate()
	var glossary := func() -> bool:
		return GlossaryPanel.skill_entries().any(func(entry): return entry.key == "loose_knot")
	ok(not OutsideMoves.moves_of("cyrus").has("loose_knot") and not glossary.call(), "nobody has the move, and the glossary does not give it away")
	make("gift", own, [], [ending("x", {"by_flag": "t_end"})], {"by_flag": "t_begin", "for_or_from": "cyrus"})
	var last: QuestEnding = QuestBook.quest("gift").endings[0]
	last.moves.assign(["loose_knot"])
	last.look = "try_mended_scarf"
	var seen := []
	var watching := func(who): seen.append(who)
	Campaign.look_changed.connect(watching)
	Campaign.set_flag("t_begin")
	Campaign.set_flag("t_end")
	look()
	ok(Campaign.given_moves("cyrus") == ["loose_knot"] and Campaign.given_moves("enfina").is_empty(), "an ending gives Cyrus a move", "%s" % [Campaign.given_moves("cyrus")])
	ok(OutsideMoves.moves_of("cyrus").has("loose_knot") and glossary.call(), "he has it on a map, and the glossary lists it")
	var entry: Dictionary = CharacterSheet.map_entry_of({"key": "cyrus", "name": "Cyrus", "hp": 10, "max_hp": 10})
	var sheet := CharacterSheet.new()
	ok(sheet._moves_of(entry).has("loose_knot"), "and it is on his sheet")
	CharacterSheet.levels_of("cyrus", "")
	Campaign.learnable_spells("cyrus")
	sheet.free()
	ok(cyrus.skills == own_moves, "with nothing written into Cyrus himself by any of them", "%s" % [cyrus.skills])
	var text := QuestPage.given_text(QuestBook.quest("gift"), last)
	ok("Loose Knot for Cyrus" in text and "a new look for Cyrus (The Mended Scarf)" in text, "the Journal says what was given", text)
	var scarf := CharacterLook.named("try_mended_scarf")
	ok(seen == ["cyrus"] and cyrus.look() == scarf and cyrus.shown_tint() == scarf.tint, "and he looks otherwise", "%s" % [seen])
	ok(cyrus.frames() == cyrus.sprite_frames and cyrus.portrait() != null, "what the look leaves empty is his own")
	# A look with its own animations and picture.
	var drawn := CharacterLook.new()
	drawn.sprite_frames = CombatantDatabase.combatants["enfina"].sprite_frames
	CharacterLook._all["t_drawn"] = drawn
	Campaign.wear_look("cyrus", "t_drawn")
	ok(cyrus.frames() == drawn.sprite_frames and cyrus.portrait() == cyrus.first_frame(drawn.sprite_frames) and cyrus.map_still() == cyrus.portrait(), "one that is drawn is worn whole")
	ok(Campaign.drawn_as("cyrus").sprite_frames == drawn.sprite_frames, "on a map")
	# The joiner's copy of the party changes with the host's.
	var as_drawn := Campaign.net_state()
	Campaign.wear_look("cyrus", "")
	ok(cyrus.look() == null and cyrus.portrait() != cyrus.first_frame(drawn.sprite_frames), "and taken off")
	seen.clear()
	Campaign.apply(as_drawn)
	ok(seen == ["cyrus"] and cyrus.frames() == drawn.sprite_frames, "another machine's state brings it, and says so", "%s" % [seen])
	Campaign.look_changed.disconnect(watching)
	# Into a fight.
	await open_fight()
	ok(not by_name("Cyrus").skill_list.has("loose_knot"), "a new run has neither")
	ok(combat.combatants.all(func(comb): return not comb.has("immune_to") or not is_same(comb.immune_to, CombatantDatabase.combatants[comb.combatant_key].immune_to)), "and nobody's immunities in a fight are the creature's own list")
	await close_fight()
	Campaign.give_move("cyrus", "loose_knot")
	Campaign.wear_look("cyrus", "t_drawn")
	var keep := Campaign.flags.duplicate(true)
	await fight_with(keep)
	var fighter := by_name("Cyrus")
	ok(fighter.skill_list.has("loose_knot"), "in a fight walked into from a map he has the move", "%s" % [fighter.skill_list])
	ok(fighter.sprite_frames == drawn.sprite_frames, "and the look")
	ok(combat.can_afford_skill(fighter, SkillDatabase.skills["loose_knot"]), "ready to use")
	await close_fight()
	# A spell.
	fresh()
	Campaign.give_move("prometheus", "lightning_bolt")
	ok(Campaign.knows_spell("prometheus", "lightning_bolt") and Campaign.learnable_spells("prometheus").has("lightning_bolt"), "a spell given is known, without a book")
	Campaign.reach_level(24)
	Campaign.set_prepared("prometheus", [], [])
	ok(Campaign.is_prepared("prometheus", "lightning_bolt") and not Campaign.prepare_choices("prometheus").has("lightning_bolt"), "always prepared, and not one of those chosen")
	ok("Lightning Bolt" in Campaign.always_prepared_said("prometheus"), "which the window says", Campaign.always_prepared_said("prometheus"))
	# Arena Mode, from a run.
	Campaign.give_move("cyrus", "loose_knot")
	Campaign.wear_look("cyrus", "t_drawn")
	Campaign._arena_return = {"x": true}
	ok(Campaign.given_moves("cyrus").is_empty() and cyrus.look() == null, "Arena Mode has none of it")
	Campaign.begin_arena_stage(null)
	Campaign._arena_return = {}
	ok(Campaign.given_moves("cyrus") == ["loose_knot"] and cyrus.look() != null, "and the run has it all the same after")
	Campaign.begin_arena_stage(null)
	ok(Campaign.given_moves("cyrus").is_empty() and cyrus.look() == null, "opened from the title screen, nothing of a run before it")
	Campaign.give_move("cyrus", "loose_knot")
	Campaign.reset()
	ok(Campaign.given_moves("cyrus").is_empty() and cyrus.look() == null, "a new game starts without")
	CharacterLook._all.erase("t_drawn")


func by_name(called: String) -> Dictionary:
	for comb in combat.combatants:
		if comb.name == called:
			return comb
	return {}


## open_fight, with `flags` in the run it is walked into from.
func fight_with(flags: Dictionary):
	Campaign.reset()
	Campaign.set_party(PARTY, 8)
	Campaign.flags = flags
	Campaign.current_map = "res://maps/crossroads_explore.tscn"
	Campaign.return_to_position = true
	var encounter: EncounterDefinition = load(WATCHER).duplicate()
	encounter.boss_reveal = false
	Campaign.current_encounter = encounter
	game = load("res://scenes/game.tscn").instantiate()
	get_tree().root.add_child(game)
	await settle(6)
	combat = game.get_node("VisualCombat")


## --- The fire in the yard ---


func balloon() -> Node:
	var found := get_tree().root.find_children("*", "DialogueBalloon", true, false).filter(func(node): return not node.is_queued_for_deletion())
	return found.back() if not found.is_empty() else null


## The balloon closed, as it is at a conversation's end.
func hang_up():
	var open := balloon()
	if open != null:
		open.queue_free()
	DialogueManager.dialogue_ended.emit(null)
	await settle(2)


func the_fire():
	log_line("======== the fire in the yard ========")
	fresh()
	var quests: QuestLog = Campaign.quests
	await open_stage()
	var fire: RestSpot = thing("YardFire")
	var line := func() -> Button:
		return fire._menu.find_child("HearOut_try_cup", true, false) if fire._menu != null else null
	fire.use(scene)
	ok(line.call() != null and line.call().text == "Cyrus has something to say", "the rest spot's menu says Cyrus has something to say")
	line.call().pressed.emit()
	await settle(4)
	ok(balloon() != null and not fire.is_menu_open() and scene.is_holding() and not get_tree().paused, "pressed, he says it, the menu out of the way")
	# Put off.
	await hang_up()
	ok(fire.is_menu_open() and line.call() != null and not quests.is_begun("try_cup"), "put off, the menu is back, and so is the line")
	fire._close_menu()
	ok(not scene.is_holding(), "and nothing holds the party after")
	var said: Array = await talk("cyrus_at_rest", ["Whose cup"])
	ok(quests.is_under_way("try_cup") and said.any(func(words): return "Since when" in words), "heard out, the quest is on, and Enfina has a word to say", "%s" % [said])
	fire.use(scene)
	ok(line.call() == null, "he has nothing more to say at the fire")
	fire._close_menu()
	# The pedlar, and Bera.
	await talk("pedlar")
	await talk("bera")
	look()
	ok(quests.done_steps("try_cup") == [0, 1], "the pedlar and Bera move it on", "%s" % [quests.done_steps("try_cup")])
	ok(told.count("note try_cup enfina") == 1 and told.has("owned up try_cup cyrus"), "what Enfina wrote in two places at once is told of once", "%s" % [told])
	Journal.show_quest("try_cup") if Journal.is_open() else Journal.open()
	Journal.show_quest("try_cup")
	var page := Journal.quest_text()
	ok("The first time it was me." in page and "You could have led with that." in page and "pewter" in page, "Cyrus owns up, and the margin has its say", page)
	Journal.close()
	# Settled by whoever leads.
	var before: Dictionary = Campaign.flags.duplicate(true)
	Campaign.set_leader("alithia")
	said = await talk("pedlar")
	ok(said.any(func(words): return "all of you at once" in words) and quests.is_under_way("try_cup"), "with Alithia leading the pedlar won't deal", "%s" % [said])
	Campaign.set_leader("enfina")
	await settle(2)
	said = await talk("pedlar", ["Pay him"])
	ok(quests.is_over("try_cup", "asked") and said.any(func(words): return "You stole these." in words), "with Enfina leading she asks him", "%s" % [said])
	ok(Campaign.has_gear("try_quiet_bell") and EquipmentDefinition.named("try_quiet_bell").fits("cyrus") and not EquipmentDefinition.named("try_quiet_bell").fits("enfina"), "a charm made for him")
	ok(Campaign.look_of("cyrus") != null and scene.party.sprite_for("cyrus").tint == Campaign.look_of("cyrus").tint, "and a new look, on him where he stands")
	Campaign.wear_look("cyrus", "")
	ok(scene.party.sprite_for("cyrus").tint == Color.WHITE, "and off again")
	Campaign.flags = before
	quests.hush()
	Campaign.set_leader("cyrus")
	await settle(2)
	said = await talk("pedlar", ["Just looking"])
	ok(quests.is_over("try_cup", "his_way") and Campaign.given_moves("cyrus") == ["loose_knot"], "with Cyrus leading it goes his way, and he has the move", "%s" % [said])
	# Somebody left behind is not there.
	scene.party.teleport(at_tile(Vector2i(14, 8)))
	await settle(3)
	ok(Campaign.is_here("enfina"), "Enfina is with them")
	ok(scene.stay_here(), "Cyrus stays by the fire")
	await settle(2)
	ok(Campaign.is_here("cyrus"), "a step away, he is still there to hear it")
	scene.party.teleport(at_tile(Vector2i(2, 11)))
	await settle(2)
	ok(not Campaign.is_here("cyrus") and Campaign.is_here("enfina"), "across the yard he is not", "%s leads" % Campaign.who_leads())
	await close_stage()
