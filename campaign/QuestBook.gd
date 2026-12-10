extends RefCounted
class_name QuestBook
## Every quest in the game, keyed by file name: everything in res://data/quests/, read from the folder as clues are (ClueBook). What has
## become of them is QuestLog's (Campaign.quests).

const FOLDER := "res://data/quests/"

static var _quests: Dictionary = {}
static var _loaded := false


## key -> QuestDefinition.
static func all() -> Dictionary:
	if not _loaded:
		reload()
	return _quests


static func quest(key: String) -> QuestDefinition:
	return all().get(key)


## Puts a quest in by hand - for tests, and anything building quests in code.
static func add(key: String, definition: QuestDefinition):
	all()[key] = definition


## Reads the folder again, dropping anything added by hand.
static func reload():
	_loaded = true
	_quests = {}
	if not DirAccess.dir_exists_absolute(FOLDER):
		return
	for file in ResourceLoader.list_directory(FOLDER):
		if not (file.ends_with(".tres") or file.ends_with(".res")):
			continue
		var found = load(FOLDER + file)
		if found is QuestDefinition:
			_quests[file.get_basename()] = found
		else:
			push_warning("QuestBook: %s is not a QuestDefinition." % (FOLDER + file))
