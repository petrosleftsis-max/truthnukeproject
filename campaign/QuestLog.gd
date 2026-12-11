extends Node
class_name QuestLog
## What has become of every quest (QuestDefinition; the designer's picks of 2026-12-10, docs/proposals_2026-12-10_quests.md): Campaign.quests.
##
## It keeps nothing of its own. What has happened is read off Campaign's flags, which anything may set, and written back as flags, with the
## minute it happened - so it is in every save, crosses a network, and counts what the party did before anybody asked:
##
##     quest:<key>              begun
##     quest_step:<key>:<step>  a step done
##     quest_end:<key>          over: which ending (or one of BUILT_IN), quest_end_at: and quest_end_in: the minute and the chapter
##     word:<who>               what became of the last word given them: "kept", "broken", "forgotten"
##
## Four times a second, and whenever a conversation asks, `look` writes down what has come about (the host's alone, over a network) and
## tells of what is new (both): the signals, which the Journal shows in the corner. Every number is PROPOSAL.

signal begun(key: String)
signal moved(key: String, step: String)
signal over(key: String)
## Time is running out: how many minutes are left.
signal warned(key: String, left: int)
## Something was written into what stood there already, by `who`: a note in the margin, or (`kept_back`) the line its writer had left out.
signal added(key: String, who: String, kept_back: bool)
## Anything at all changed, for whatever is showing it.
signal changed

const BEGUN := "quest:"
const STEP := "quest_step:"
const OVER := "quest_end:"
const OVER_AT := "quest_end_at:"
const OVER_IN := "quest_end_in:"
const WARNED := "quest_warned:"
const BOUNTY := "bounty:"
const WORD := "word:"
const FOLLOWED := "quest_followed"
const OWED := "quest_owed"
const PREFIXES := [BEGUN, STEP, OVER, WARNED]
## Margin notes and lines owned up to, among what has been told of: names of this machine's own, never flags.
const NOTE := "quest_note:"

## Endings nobody wrote: the time ran out, it was let go, the chapter ended, a conversation ended it, a word was forgotten, a rumour
## became a quest, the pay was taken.
const LATE := "!late"
const LET_GO := "!let_go"
const CHAPTER := "!chapter"
const ENDED := "!ended"
const FORGOTTEN := "!forgotten"
const BECAME := "!became"
const PAID := "!paid"
## What the Journal says of each, with nothing written for it.
const BUILT_IN := {LATE: "The time for it went by.", LET_GO: "You let it go.", CHAPTER: "It was never settled.", ENDED: "It is over.",
	FORGOTTEN: "It was never thought of again.", BECAME: "There was something in it.", PAID: "Done, and paid for."}
## The built-in ones that are Settled; the rest come to nothing.
const BUILT_IN_SETTLED := [ENDED, BECAME, PAID]

const LOOK_EVERY := 0.25
## Minutes left at which the corner says so.
const WARN_AT := [1440, 360]
const WORDS := ["", "kept", "broken", "forgotten"]

## Prefix-and-key -> true: what has been told of here already. This machine's own, never saved.
var _told := {}
var _wait := 0.0
var _looking := false
## Whom the last fight left in the party's hands, for a bounty: combatant key -> how many.
var _held := {}
## Over a network, the quest this machine's player follows on a joiner ("-" for none), theirs alone.
var _followed_here := ""
var _heard_from_host := false


func _ready():
	# The Journal and a board hold the game, and quests move on in them.
	process_mode = Node.PROCESS_MODE_ALWAYS


func _process(delta: float):
	_wait -= delta
	if _wait <= 0.0:
		_wait = LOOK_EVERY
		look()


## Everything that has come about, written down, and what is new told of.
func look():
	if _looking or not Campaign._arena_return.is_empty():
		return
	_looking = true
	if not Net.follows():
		_heard_from_host = false
		_followed_here = ""
		# An ending may begin another: round again until nothing comes of it.
		for i in 12:
			if not _write_down():
				break
		_hand_out_what_is_owed()
	_tell()
	_looking = false


## Campaign's flags are others than they were - a new game, a save, the host's: nothing in them is news.
func hush():
	_told = _standing()
	_held.clear()


## The host's flags have come (Campaign.apply): the first time, nothing in them is news.
func heard_from_host():
	if not _heard_from_host:
		_heard_from_host = true
		hush()


## --- What has come about ---


func _write_down() -> bool:
	var any := false
	for key in QuestBook.all():
		var quest: QuestDefinition = QuestBook.quest(key)
		if is_over(key):
			continue
		if not is_begun(key):
			# Work waits to be taken, and what is brought up at a rest to be said.
			if quest.kind != QuestDefinition.Kind.WORK and not quest.is_brought_up_at_a_rest() and quest.is_met() and _in_its_chapter(quest):
				_begin(key)
				any = true
			continue
		for i in quest.steps.size():
			var step: QuestStep = quest.steps[i]
			if not is_step_done(key, quest.step_key(i)) and step.is_met():
				_write(STEP + key + ":" + quest.step_key(i), now())
				any = true
		var ending := _ending_now(key, quest)
		if ending != "":
			_end(key, ending)
			any = true
			continue
		_warn(key, quest)
	return any


func _in_its_chapter(quest: QuestDefinition) -> bool:
	return quest.chapter == 0 or quest.chapter <= Campaign.chapter


## The ending that has come about, or "".
func _ending_now(key: String, quest: QuestDefinition) -> String:
	var done := all_steps_done(key)
	var late := quest.is_timed() and Campaign.calendar_minutes >= due(key)
	for i in quest.endings.size():
		var ending: QuestEnding = quest.endings[i]
		if ending.has_conditions() and not ending.is_met():
			continue
		if (ending.every_step_done and done) or (ending.time_is_up and late) or (ending.has_conditions() and not ending.has_a_when()):
			return quest.ending_key(i)
	return LATE if late else ""


func _begin(key: String):
	var quest: QuestDefinition = QuestBook.quest(key)
	_write(BEGUN + key, now())
	if quest.grew_from != "" and is_under_way(quest.grew_from):
		_end(quest.grew_from, BECAME)
	if followed() == "" and quest.kind != QuestDefinition.Kind.RUMOUR and quest.part_of == "":
		_write(FOLLOWED, key)


func _end(key: String, called: String):
	var quest: QuestDefinition = QuestBook.quest(key)
	_write(OVER + key, called)
	_write(OVER_AT + key, now())
	_write(OVER_IN + key, Campaign.chapter)
	var word := word_of(key)
	if word != QuestEnding.Word.NONE and quest.word_to() != "":
		_write(WORD + quest.word_to(), WORDS[word])
	if followed() == key:
		_follow_another()
	var ending := quest.ending_named(called)
	if ending != null:
		_give(key, quest, ending)


func _give(key: String, quest: QuestDefinition, ending: QuestEnding):
	if ending.sets_flag != "":
		Campaign.set_flag(ending.sets_flag)
	for clue in ending.clues:
		Campaign.learn_clue(clue)
	Campaign.give_gold(ending.gold)
	for piece in ending.gear:
		Campaign.give_gear(piece)
	if not ending.items.is_empty():
		var owed: Array = Campaign.flags.get(OWED, []).duplicate()
		owed.append_array(ending.items)
		_write(OWED, owed)
		_hand_out_what_is_owed()
	for move in ending.moves:
		Campaign.give_move(ending.given_to(quest), move)
	if ending.look != "":
		Campaign.wear_look(ending.given_to(quest), ending.look)
	if ending.party_reaches_level > 0:
		if quest.kind == QuestDefinition.Kind.STORY:
			Campaign.reach_level(ending.party_reaches_level)
		else:
			push_warning("The quest '%s' gives a level, and only a quest of the story does." % key)


## Items given with no room in anybody's bag wait for some.
func _hand_out_what_is_owed():
	var owed: Array = Campaign.flags.get(OWED, [])
	if owed.is_empty():
		return
	owed = owed.duplicate()
	while not owed.is_empty():
		var who := Campaign._who_has_room()
		if who == "":
			break
		Campaign.give_item(who, owed.pop_front())
	if owed.is_empty():
		Campaign.clear_flag(OWED)
	else:
		_write(OWED, owed)


## What is waiting for room in a bag, by name.
func owed() -> Array:
	return Campaign.flags.get(OWED, [])


func _warn(key: String, quest: QuestDefinition):
	if not quest.is_timed():
		return
	var left := time_left(key)
	var told := int(Campaign.flags.get(WARNED + key, 0))
	for i in range(WARN_AT.size(), 0, -1):
		if left <= WARN_AT[i - 1] and told < i:
			# Not said of one given with no more than that to begin with.
			if due(key) - began_at(key) > WARN_AT[i - 1]:
				_write(WARNED + key, i)
			return


func _write(name: String, value):
	Campaign.flags[name] = value


## The minute it is, never nothing.
func now() -> int:
	return Campaign.calendar_minutes + 1


## --- Brought up at a rest ---
##
## A quest of one of the four's own can begin with them saying something at a rest (QuestDefinition "At A Rest"; the designer's Q11). The
## rest spot's menu (RestSpot) and the rest between a dungeon's fights (RestPanel) have a line for each who has something to say; a rest in
## a conversation of the story's asks `if Campaign.has_something_to_say("cyrus")`.


## What is there to be brought up at a rest now: quest keys, one for each person, in the order of the files.
func said_at_a_rest() -> Array:
	var found := []
	var heard := []
	for key in QuestBook.all():
		var quest := QuestBook.quest(key)
		var who := quest.for_or_from.to_lower()
		if quest.is_brought_up_at_a_rest() and not is_begun(key) and not heard.has(who) and _in_time_for(quest) \
				and (not quest.has_conditions() or quest.is_met()) and Campaign.is_here(who):
			heard.append(who)
			found.append(key)
	return found


## Whether its chapter is this one - or was, for one that Waits Past Its Chapter.
func _in_time_for(quest: QuestDefinition) -> bool:
	return quest.chapter == 0 or quest.chapter == Campaign.chapter or (quest.waits_past_its_chapter and quest.chapter < Campaign.chapter)


## The line for it: "Cyrus has something to say".
func rest_line(key: String) -> String:
	return "%s has something to say" % QuestBook.quest(key).who()


## Has it said, and calls `after` once they have finished. False, and `after` not called, with no way to.
func hear_out(key: String, after: Callable) -> bool:
	var quest := QuestBook.quest(key)
	var manager := get_node_or_null("/root/DialogueManager")
	if quest == null or quest.rest_talk == null or manager == null:
		return false
	manager.dialogue_ended.connect(_heard_out.bind(after), CONNECT_ONE_SHOT)
	manager.show_dialogue_balloon_scene(DialogueInteractable.BALLOON_SCENE, quest.rest_talk, quest.rest_talk_title)
	return true


func _heard_out(_resource, after: Callable):
	if after.is_valid():
		after.call()


## --- Telling of it ---


func _standing() -> Dictionary:
	var found := {}
	for flag in Campaign.flags:
		for prefix in PREFIXES:
			if String(flag).begins_with(prefix):
				found[flag if prefix != WARNED else "%s=%s" % [flag, Campaign.flags[flag]]] = true
				break
	found.merge(additions())
	return found


## What of `key` is written down by now, in the Journal's order: [[the flag that had it written, the QuestPart]] - the quest itself, each
## step done, and the ending it came to.
func written_parts(key: String) -> Array:
	var quest := QuestBook.quest(key)
	if quest == null or not is_begun(key):
		return []
	var found := [[BEGUN + key, quest]]
	for i in done_steps(key):
		found.append([STEP + key + ":" + quest.step_key(i), quest.steps[i]])
	if ending_of(key) != null:
		found.append([OVER + key, ending_of(key)])
	return found


## Every margin note there is by now, and every line owned up to, on any quest: a name for each -> {"key", "who", "kept_back", "with": the
## flag that had what it stands beside written}.
func additions() -> Dictionary:
	var found := {}
	for key in QuestBook.all():
		if not is_begun(key):
			continue
		for entry in written_parts(key):
			var part: QuestPart = entry[1]
			for i in part.margin_notes.size():
				if part.margin_notes[i] != null and part.margin_notes[i].is_written():
					found["%s%s:%d" % [NOTE, entry[0], i]] = {"key": key, "who": part.margin_notes[i].who, "kept_back": false, "with": entry[0]}
			if part.has_owned_up():
				found["%s%s" % [NOTE, entry[0]]] = {"key": key, "who": QuestBook.quest(key).written_by, "kept_back": true, "with": entry[0]}
	return found


func _tell():
	var standing := _standing()
	if standing.size() == _told.size() and _told.has_all(standing.keys()):
		return
	var fresh: Array = standing.keys().filter(func(flag): return not _told.has(flag))
	_told = standing
	var said_of := []
	for flag in fresh:
		var said: String = flag
		if said.begins_with(NOTE):
			# One that was there from the start is told of with what it stands beside.
			var addition: Dictionary = standing[flag]
			var about := [addition.key, addition.who, addition.kept_back]
			# Several notes by one of them at once are one thing to hear about.
			if not fresh.has(addition.with) and not said_of.has(about):
				said_of.append(about)
				added.emit(addition.key, addition.who, addition.kept_back)
		elif said.begins_with(BEGUN):
			var key := said.trim_prefix(BEGUN)
			if not fresh.has(OVER + key):
				begun.emit(key)
		elif said.begins_with(STEP):
			var rest := said.trim_prefix(STEP)
			var key := rest.get_slice(":", 0)
			# What was done before it began, and what ended it, is told with that.
			if not fresh.has(BEGUN + key) and not fresh.has(OVER + key):
				moved.emit(key, rest.trim_prefix(key + ":"))
		elif said.begins_with(OVER):
			over.emit(said.trim_prefix(OVER))
		elif said.begins_with(WARNED):
			var key := said.trim_prefix(WARNED).get_slice("=", 0)
			if is_under_way(key):
				warned.emit(key, time_left(key))
	changed.emit()


## --- What a conversation does (Campaign's own, of the same names) ---


## Begins `key`, whatever it waits for. False if there is no such quest or it has begun before.
func begin(key: String) -> bool:
	if QuestBook.quest(key) == null:
		push_warning("There is no quest '%s' in %s." % [key, QuestBook.FOLDER])
		return false
	if Net.follows() or is_begun(key):
		return false
	_begin(key)
	look()
	return true


## Ends `key` by its ending `called` - or, with none named, settled and no more said.
func end(key: String, called: String = "") -> bool:
	var quest := QuestBook.quest(key)
	if quest == null or Net.follows() or is_over(key):
		return false
	if called != "" and quest.ending_named(called) == null:
		push_warning("The quest '%s' has no ending called '%s'." % [key, called])
		return false
	if not is_begun(key):
		_write(BEGUN + key, now())
	_end(key, called if called != "" else ENDED)
	look()
	return true


## A promise ended by its ending with that word.
func end_by_word(key: String, word: QuestEnding.Word) -> bool:
	var quest := QuestBook.quest(key)
	if quest == null:
		push_warning("There is no quest '%s' in %s." % [key, QuestBook.FOLDER])
		return false
	for i in quest.endings.size():
		if quest.endings[i].word == word:
			return end(key, quest.ending_key(i))
	push_warning("The promise '%s' has no ending whose Word is %s." % [key, WORDS[word]])
	return false


## The player lets `key` go (the Journal's button).
func let_go(key: String) -> bool:
	var quest := QuestBook.quest(key)
	if quest == null or not quest.can_be_let_go or not is_under_way(key):
		return false
	return _end_when(key, quest, &"let_go", LET_GO)


## `chapter` is over: whatever says so ends with it, and a word given in it that is neither kept nor broken is forgotten.
func chapter_ends(chapter: int):
	if Net.follows():
		return
	look()
	for key in under_way():
		var quest: QuestDefinition = QuestBook.quest(key)
		if quest.chapter != 0 and quest.chapter != chapter:
			continue
		if quest.endings.any(func(ending): return ending.chapter_ends):
			_end_when(key, quest, &"chapter_ends", CHAPTER)
		elif quest.kind == QuestDefinition.Kind.PROMISE and quest.chapter == chapter:
			_end(key, FORGOTTEN)
	look()


## By the first ending with `tick` ticked, whose conditions, if it has any, are so; else by the built-in one.
func _end_when(key: String, quest: QuestDefinition, tick: StringName, built_in: String) -> bool:
	var called := built_in
	for i in quest.endings.size():
		var ending: QuestEnding = quest.endings[i]
		if ending.get(tick) and (not ending.has_conditions() or ending.is_met()):
			called = quest.ending_key(i)
			break
	_end(key, called)
	look()
	return true


## --- How things stand ---


func is_begun(key: String) -> bool:
	return Campaign.flags.has(BEGUN + key)


func is_over(key: String, called: String = "") -> bool:
	return Campaign.flags.has(OVER + key) and (called == "" or Campaign.flags[OVER + key] == called)


func is_under_way(key: String) -> bool:
	return is_begun(key) and not is_over(key)


func is_step_done(key: String, step: String) -> bool:
	return Campaign.flags.has(STEP + key + ":" + step)


## Every step but the optional ones. A quest with no steps has none to wait for.
func all_steps_done(key: String) -> bool:
	var quest := QuestBook.quest(key)
	for i in quest.steps.size():
		if not quest.steps[i].optional and not is_step_done(key, quest.step_key(i)):
			return false
	return true


## Who the word in `key` was given to, named.
func given_to(key: String) -> String:
	var quest := QuestBook.quest(key)
	return quest.who() if quest.for_or_from != "" else Campaign.display_name_of(quest.promised_to).capitalize()


## The minute it began, one was done, or it ended, as the calendar counts them.
func began_at(key: String) -> int:
	return int(Campaign.flags.get(BEGUN + key, 1)) - 1


func step_at(key: String, step: String) -> int:
	return int(Campaign.flags.get(STEP + key + ":" + step, 1)) - 1


func ended_at(key: String) -> int:
	return int(Campaign.flags.get(OVER_AT + key, 1)) - 1


## The chapter it ended in.
func ended_in(key: String) -> int:
	return int(Campaign.flags.get(OVER_IN + key, 0))


## The ending it came to: a QuestEnding, or null for a built-in one.
func ending_of(key: String) -> QuestEnding:
	var quest := QuestBook.quest(key)
	return quest.ending_named(Campaign.flags.get(OVER + key, "")) if quest != null else null


## What the Journal says of how it ended.
func ending_text(key: String) -> String:
	var ending := ending_of(key)
	if ending != null and ending.text != "":
		return ending.text
	return BUILT_IN.get(Campaign.flags.get(OVER + key, ""), "")


func came_to_nothing(key: String) -> bool:
	if not is_over(key):
		return false
	var ending := ending_of(key)
	if ending != null:
		return ending.outcome == QuestEnding.Outcome.COME_TO_NOTHING
	return not BUILT_IN_SETTLED.has(Campaign.flags[OVER + key])


## What became of the word given in it.
func word_of(key: String) -> QuestEnding.Word:
	var quest := QuestBook.quest(key)
	if quest == null or quest.kind != QuestDefinition.Kind.PROMISE or not is_over(key):
		return QuestEnding.Word.NONE
	var ending := ending_of(key)
	if ending != null:
		return ending.word
	match Campaign.flags[OVER + key]:
		LATE, FORGOTTEN, CHAPTER:
			return QuestEnding.Word.FORGOTTEN
		LET_GO:
			return QuestEnding.Word.BROKEN
	return QuestEnding.Word.KEPT


## What became of the last word given to `who`: "kept", "broken", "forgotten", or "" for none or one still standing.
func word_to(who: String) -> String:
	return str(Campaign.flags.get(WORD + who, ""))


## Every quest begun, in the order they were.
func all_begun() -> Array:
	var keys := []
	for flag in Campaign.flags:
		if String(flag).begins_with(BEGUN) and QuestBook.quest(String(flag).trim_prefix(BEGUN)) != null:
			keys.append(String(flag).trim_prefix(BEGUN))
	# A sort by the minute alone may turn round two begun in the same one.
	var order := {}
	for i in keys.size():
		order[keys[i]] = i
	keys.sort_custom(func(a, b): return began_at(a) < began_at(b) if began_at(a) != began_at(b) else order[a] < order[b])
	return keys


func under_way() -> Array:
	return all_begun().filter(func(key): return not is_over(key))


## The steps still to do, by their place in the list: the first alone for one in order, else all.
func open_steps(key: String) -> Array:
	var quest := QuestBook.quest(key)
	var found := []
	if quest == null or not is_under_way(key):
		return found
	for i in quest.steps.size():
		if is_step_done(key, quest.step_key(i)):
			continue
		found.append(i)
		# An optional one does not hold back what comes after it.
		if quest.in_order and not quest.steps[i].optional:
			break
	return found


## The steps done, in the order they were.
func done_steps(key: String) -> Array:
	var quest := QuestBook.quest(key)
	var found := []
	if quest == null:
		return found
	for i in quest.steps.size():
		if is_step_done(key, quest.step_key(i)):
			found.append(i)
	found.sort_custom(func(a, b):
		var first := step_at(key, quest.step_key(a))
		var second := step_at(key, quest.step_key(b))
		return first < second if first != second else a < b)
	return found


## --- Time ---


## The minute of the calendar its time is up.
func due(key: String) -> int:
	var quest := QuestBook.quest(key)
	if quest.due_day > 0:
		return (quest.due_day - 1) * Light.MINUTES_A_DAY + quest.due_hour * 60
	return began_at(key) + roundi(quest.days_given * Light.MINUTES_A_DAY)


func time_left(key: String) -> int:
	return maxi(due(key) - Campaign.calendar_minutes, 0)


## "06:00, 4 of First Month - 2 days and 3 hours left".
func due_text(key: String) -> String:
	var minutes := due(key)
	var date := Campaign.calendar().date_on(minutes / Light.MINUTES_A_DAY + 1)
	return "By %02d:%02d, %d of %s - %s left" % [minutes % Light.MINUTES_A_DAY / 60, minutes % 60, date.day, date.month_name, length_text(time_left(key))]


## So many minutes, in words: "2 days and 3 hours", "40 minutes".
static func length_text(minutes: int) -> String:
	var days := minutes / Light.MINUTES_A_DAY
	var hours := minutes % Light.MINUTES_A_DAY / 60
	var said := []
	if days > 0:
		said.append("%d day%s" % [days, "" if days == 1 else "s"])
	if hours > 0 and days < 7:
		said.append("%d hour%s" % [hours, "" if hours == 1 else "s"])
	if days == 0 and hours == 0:
		said.append("%d minute%s" % [minutes, "" if minutes == 1 else "s"])
	return " and ".join(PackedStringArray(said))


## Those whose time is up within `minutes`, for a rest to warn of.
func due_within(minutes: int) -> Array:
	return under_way().filter(func(key): return QuestBook.quest(key).is_timed() and time_left(key) <= minutes)


## --- The one followed ---


## The quest at the top of the Journal, which the map shows, or "". Over a network each player follows their own.
func followed() -> String:
	var key: String = _followed_here if Net.follows() and _followed_here != "" else str(Campaign.flags.get(FOLLOWED, ""))
	return key if key != "-" and is_under_way(key) else ""


## Follows `key`, or nothing ("").
func follow(key: String):
	if Net.follows():
		_followed_here = key if key != "" else "-"
	else:
		_write(FOLLOWED, key if key != "" else "-")
	changed.emit()


## The one followed is over: the story's next, else nothing.
func _follow_another():
	_write(FOLLOWED, "")
	for key in under_way():
		if QuestBook.quest(key).kind == QuestDefinition.Kind.STORY:
			_write(FOLLOWED, key)
			return


## --- Where, for the map screen and the arrow ---


## What the one followed has to do on `map`: [{"tile", "reach", "words", "title"}].
func marks_on(map: String) -> Array:
	var key := followed()
	var found := []
	if key == "":
		return found
	var quest := QuestBook.quest(key)
	for i in open_steps(key):
		var step: QuestStep = quest.steps[i]
		if step.map != "" and step.map == map:
			found.append({"tile": step.tile, "reach": step.reach_tiles, "words": step.text, "title": quest.shown_title(key)})
	return found


## And on other maps: [{"map", "place", "title"}], a map once.
func elsewhere(map: String) -> Array:
	var key := followed()
	var found := []
	if key == "":
		return found
	var quest := QuestBook.quest(key)
	for i in open_steps(key):
		var step: QuestStep = quest.steps[i]
		if step.map != "" and step.map != map and not found.any(func(other): return other.map == step.map):
			found.append({"map": step.map, "place": place_of(step), "title": quest.shown_title(key)})
	return found


## What a step's place is called.
static func place_of(step: QuestStep) -> String:
	return step.place if step.place != "" else step.map.get_file().get_basename().replace("_", " ").capitalize()


## --- Work for pay ---


## The notices on `board`: [{"key", "state"}], the state "open", "taken", "ready" (the pay waiting) or "done".
func work_on(board: String) -> Array:
	var found := []
	for key in QuestBook.all():
		var quest: QuestDefinition = QuestBook.quest(key)
		if quest.kind != QuestDefinition.Kind.WORK or quest.board != board:
			continue
		if is_over(key):
			found.append({"key": key, "state": "done"})
		elif is_begun(key):
			found.append({"key": key, "state": "ready" if is_ready_for_pay(key) else "taken"})
		elif _in_its_chapter(quest) and (not quest.has_conditions() or quest.is_met()):
			found.append({"key": key, "state": "open"})
	return found


## A notice taken down and taken on.
func take_work(key: String) -> bool:
	var quest := QuestBook.quest(key)
	if quest == null or not work_on(quest.board).any(func(notice): return notice.key == key and notice.state == "open"):
		return false
	return begin(key)


func is_ready_for_pay(key: String) -> bool:
	var quest := QuestBook.quest(key)
	return quest != null and quest.kind == QuestDefinition.Kind.WORK and is_under_way(key) and all_steps_done(key) \
		and (quest.bounty_on == "" or bounty(key) != "")


## How whoever is wanted was brought in: "alive", "dead", or "" for not yet.
func bounty(key: String) -> String:
	return str(Campaign.flags.get(BOUNTY + key, ""))


## What is to be had at the board for it, as things stand: more for one alive.
func pay_of(key: String) -> int:
	var quest := QuestBook.quest(key)
	return quest.pay_alive if quest.pay_alive > 0 and bounty(key) == "alive" else quest.pay


func take_pay(key: String) -> bool:
	look()
	if not is_ready_for_pay(key) or Net.follows():
		return false
	Campaign.give_gold(pay_of(key))
	return _end_when(key, QuestBook.quest(key), &"paid", PAID)


## A fight was won: whoever was wanted and was in it is brought in.
func fight_won():
	_held = Campaign.last_fight.get("taken", {}).duplicate()
	for key in under_way():
		var wanted: String = QuestBook.quest(key).bounty_on
		if wanted == "" or bounty(key) == "alive":
			continue
		if Campaign.taken_alive(wanted) > 0:
			_write(BOUNTY + key, "alive")
		elif Campaign.fell(wanted) > 0:
			_write(BOUNTY + key, "dead")
	look()


## Prisoners of the last fight let go: with nobody of that kind left, whoever was wanted has not been brought in after all.
func let_off(who: String, how_many: int):
	if not _held.has(who):
		return
	_held[who] = int(_held[who]) - how_many
	if _held[who] > 0:
		return
	_held.erase(who)
	for key in under_way():
		if QuestBook.quest(key).bounty_on == who and bounty(key) == "alive":
			Campaign.clear_flag(BOUNTY + key)


## --- From the other machine ---

## What a player does with a quest in the Journal or at a board.
const ASKED := ["let_go", "take_work", "take_pay"]


## Does `what` (one of ASKED) with `key`: here, or on a joiner asked of the host.
func ask(what: String, key: String):
	if not ASKED.has(what):
		return
	if Net.follows():
		Net.do_on_host("quest", [what, key])
	else:
		call(what, key)
		changed.emit()


## --- The account ---


## What came of everything in chapter `which`: {"settled": [[title, words]], "words": [[title, "kept"]], "never": [words], "open": [title]}.
func account_of(which: int) -> Dictionary:
	var found := {"settled": [], "words": [], "never": [], "open": []}
	for key in all_begun():
		var quest: QuestDefinition = QuestBook.quest(key)
		if not quest.in_the_account:
			continue
		if is_over(key):
			if ended_in(key) != which or Campaign.flags[OVER + key] == BECAME:
				continue
			if quest.kind == QuestDefinition.Kind.PROMISE:
				found.words.append([quest.shown_title(key), WORDS[word_of(key)]])
			else:
				var ending := ending_of(key)
				found.settled.append([quest.shown_title(key), ending.account if ending != null and ending.account != "" else ending_text(key)])
		elif quest.chapter in [0, which]:
			found.open.append(quest.shown_title(key))
		else:
			continue
		# What was believed, and never found out.
		for entry in written_parts(key):
			var part: QuestPart = entry[1]
			if part.never_found_out != "" and not part.is_found_out():
				found.never.append(part.never_found_out)
	return found
