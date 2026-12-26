extends VBoxContainer
class_name GlossaryPanel
## The glossary: what the game's own words mean.
##
## Half of every page is written and half is read off the game itself. The
## prose lives in res://data/glossary/glossary_book.tres and, for the characters, on
## each CombatantDefinition; the numbers - a condition's duration, a gate's
## allowance per level, a skill's reach and cost - are taken from the same data
## the battle uses, so a page here cannot quietly disagree with the game it
## describes.
##
## Its own panel with its own little stack of views, rather than six more
## panels bolted onto the main menu: the menu hands it the screen, and gets it
## back when the reader runs out of Backs.
##
## The designer's picks of 2026-12-06 ("I like all the glossary ideas, do them all"):
## - the Skills list can be narrowed by who has a move, what kind it is, its gate, its role and its element, and shown
##   by who has it (a heading each, their path and a shelf per gate under them) rather than A to Z;
## - a search box on every list, and on the first screen one that searches everything;
## - a move only enemies use is shown once one of them is studied (Campaign.codex_pages), and what nobody has, or what is
##   in data/skills/unused/, not at all;
## - a move's page has its icon, its numbers as the character sheet gives them, what it does in the hands of whoever of the
##   party has it at the party's level, what it leaves on them and who has it, each a link;
## - a condition or a word of the Terms named on a page is a link to its own;
## - a passive in ranks is one entry with its ranks, the paths' passives among them;
## - a Terms page (GlossaryBook.terms);
## - a gold mark on whatever has come since it was last read, on this machine (seen_path), and its tab; and the
##   glossary_lookup key (pause_ui) opens the page of whatever the pointer is on (SUBJECT_META, subject_under_pointer).


## Asked for when Back is pressed on the first screen - the menu takes the
## screen back from there.
signal closed()

const GLOSSARY_BOOK := "res://data/glossary/glossary_book.tres"
## Who the glossary introduces, in the order they turn up in the story.
const CAST := ["cyrus", "enfina", "prometheus", "alithia"]
## Said on every condition page, because the numbers on it are only the default
## ones - a skill is free to inflict the same condition differently.
const DEFAULTS_NOTE := "These are the defaults, and subject to change: a skill that inflicts this can carry its own duration, and any damage it deals scales with whoever inflicted it."

## What looking something up opens, on a Control or any of its parents: "skill:<key>", "condition:<its resource path>",
## "passive:<its family>", "term:<word>", "character:<key>". An action button's skill (combat_ui's "skill_key") is read too.
const SUBJECT_META := &"glossary"
## A skill that two or more of the party use, or a secondary action anybody has (data/skills/common/).
const EVERYONE := "everyone"
## The Who filter's choice for the enemies' moves.
const ENEMIES := "enemies"
const KINDS := ["Skills", "Spells", "Reactions", "Secondary actions"]
## The most a search on the first screen lists.
const MOST_FOUND := 60
## Where what has been read is kept: this machine's, not a run's, so it never goes over a network or into a save.
const SEEN_FILE := "user://glossary_seen.cfg"
## Where it is read from (a suite points it elsewhere).
static var seen_path := SEEN_FILE

const INK := Color("dce8f5")
const INK_DIM := Color("c2ceda")
const MUTED := Color("8296a9")
const ACCENT := Color("4a86c8")
const CARD := Color("1c2531")
const CARD_LIT := Color("24344a")
const CARD_EDGE := Color("2b3947")
## What is new since it was last read: the codex's gold (Journal "What is new in the codex").
const GOLD := Color("e8c25a")
const LINK := Color("8fc1f0")

var _title: Label
var _blurb: Label
## The search box and the filters of the list on show.
var _tools: HFlowContainer
var _list: VBoxContainer
var _body: RichTextLabel
var _body_scroll: ScrollContainer
var _list_scroll: ScrollContainer
## Where Back goes, innermost last. Each entry is a Callable that redraws a view.
var _trail: Array[Callable] = []
## What fills the list on show again, when its search or a filter changes.
var _refill: Callable
## What each list's search box holds, by list, kept while the glossary is open.
var _searches := {}
## The Skills list's filters, kept while the glossary is open.
var _filter := {"who": "", "kind": "", "gate": 0, "role": "", "element": -1, "grouped": false}
## The Passive Skills list's.
var _passive_filter := {"who": "", "grouped": false}
## What the lists are made of, read afresh each time the glossary is opened at its contents.
var _skills: Array = []
var _passives: Array = []
var _conditions: Array = []
## Every subject read, on this machine.
var _seen := {}
## How far down each list on the trail was scrolled, by its place on the trail.
var _scrolled_at := {}


func _ready():
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	alignment = BoxContainer.ALIGNMENT_CENTER
	add_theme_constant_override("separation", 12)

	_title = Label.new()
	_title.theme_type_variation = GameFonts.HEADER
	_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_title.add_theme_font_size_override("font_size", 34)
	_title.add_theme_color_override("font_color", INK)
	add_child(_title)

	_blurb = Label.new()
	_blurb.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_blurb.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_blurb.custom_minimum_size = Vector2(560, 0)
	_blurb.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_blurb.add_theme_font_size_override("font_size", 14)
	_blurb.add_theme_color_override("font_color", MUTED)
	add_child(_blurb)

	_tools = HFlowContainer.new()
	_tools.name = "Tools"
	_tools.alignment = FlowContainer.ALIGNMENT_CENTER
	_tools.custom_minimum_size = Vector2(640, 0)
	_tools.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_tools.add_theme_constant_override("h_separation", 6)
	_tools.add_theme_constant_override("v_separation", 6)
	_tools.visible = false
	add_child(_tools)

	_list_scroll = ScrollContainer.new()
	_list_scroll.custom_minimum_size = Vector2(460, 240)
	_list_scroll.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_list_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_list_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_list = VBoxContainer.new()
	_list.add_theme_constant_override("separation", 6)
	_list.custom_minimum_size = Vector2(440, 0)
	_list_scroll.add_child(_list)
	add_child(_list_scroll)

	_body_scroll = ScrollContainer.new()
	_body_scroll.custom_minimum_size = Vector2(600, 300)
	_body_scroll.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_body_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_body_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_body = RichTextLabel.new()
	_body.bbcode_enabled = true
	_body.fit_content = true
	_body.custom_minimum_size = Vector2(580, 0)
	_body.add_theme_font_size_override("normal_font_size", 15)
	_body.add_theme_color_override("default_color", INK_DIM)
	_body.meta_underlined = true
	_body.meta_clicked.connect(func(meta): open_subject(str(meta)))
	_body_scroll.add_child(_body)
	add_child(_body_scroll)

	# Not remembered: Back is how you leave a view, not a view to arrive at.
	# Routed through _go_to like everything else, it pushed itself onto the
	# trail and then popped itself straight off again, landing exactly where it
	# started - which looked like a button that did nothing at all.
	var back := _button("Back", _go_back, false)
	back.custom_minimum_size = Vector2(180, 36)
	back.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	add_child(back)

	_load_seen()
	show_contents()


## Back to the first screen, for the menu to call when it opens the glossary
## fresh rather than resuming where the last reader left off.
func show_contents():
	_read_the_game()
	_trail.clear()
	_searches.clear()
	_go_to(_view_contents)


## Opens the page `subject` names (SUBJECT_META's kinds, and "gates", "elements", "skills:<who>", "passives:<who>"), from wherever
## the glossary is, so Back comes back. False when there is no such page.
func open_subject(subject: String) -> bool:
	var kind := subject.get_slice(":", 0)
	var id := subject.substr(kind.length() + 1)
	match kind:
		"skill":
			if not _skill_entry(id).is_empty():
				_go_to(_page_for_skill.bind(id))
				return true
		"passive":
			if not _passive_entry(id).is_empty():
				_go_to(_page_for_passive.bind(id))
				return true
		"condition":
			var condition := _condition_at(id)
			if condition != null:
				_go_to(_page_for_condition.bind(condition))
				return true
		"term":
			if _terms().has(id):
				_go_to(_page_for_term.bind(id))
				return true
		"character":
			if CAST.has(id):
				_go_to(_page_for_character.bind(id))
				return true
		"gates":
			_go_to(_view_gates)
			return true
		"elements":
			_go_to(_view_elements)
			return true
		"skills":
			_filter.who = id
			_filter.grouped = true
			_searches.erase("skills")
			_go_to(_view_skills)
			return true
		"passives":
			_passive_filter.who = id
			_searches.erase("passives")
			_go_to(_view_passives)
			return true
	return false


## What looking something up would open: the subject on whatever the pointer is over (or, with no pointer over anything,
## what has the keyboard), or on one of its parents. "" for nothing.
static func subject_under_pointer(viewport: Viewport) -> String:
	for control in [viewport.gui_get_hovered_control(), viewport.gui_get_focus_owner()]:
		var node: Node = control
		while node is Control:
			if node.has_meta(SUBJECT_META) and str(node.get_meta(SUBJECT_META)) != "":
				return str(node.get_meta(SUBJECT_META))
			# An action button on the fight's HUD (combat_ui.SKILL_META) - an item there has no page.
			var skill_key := str(node.get_meta(&"skill_key", ""))
			if skill_key != "" and SkillDatabase.skills.has(skill_key) and not SkillDatabase.skills[skill_key] is ItemDefinition:
				return "skill:" + skill_key
			node = node.get_parent()
	return ""


## --- The views ---


func _view_contents():
	var book := _book()
	var said: String = book.foreword if book != null else ""
	var lookup := "In a fight, point at a move or a condition and press %s to open its page here." % Pad.key(&"glossary_lookup", "F1")
	_heading("Glossary", said + ("\n" if said != "" else "") + lookup)
	_build_tools(["search"], "contents")
	_refill = _fill_contents
	_fill_contents()


func _fill_contents():
	var looked_for := _search_of("contents")
	if looked_for != "":
		_offer(_found_everywhere(looked_for))
		return
	_offer([
		["Character intros", _view_cast, _any_unseen(CAST.map(func(key): return "character:" + key))],
		["Conditions", _view_conditions, _any_unseen(_conditions.map(func(condition): return "condition:" + condition.resource_path))],
		["Gates", _view_gates],
		["Elements", _view_elements],
		["Skills", _view_skills, _any_unseen(_skills.map(func(entry): return "skill:" + entry.key))],
		["Passive Skills", _view_passives, _any_unseen(_passives.map(func(entry): return "passive:" + entry.name))],
		["Terms", _view_terms, _any_unseen(_terms().keys().map(func(word): return "term:" + word))],
	])


func _view_cast():
	var book := _book()
	_heading("Character intros", book.cast_intro if book != null else "")
	_build_tools([], "")
	var entries := []
	for key in CAST:
		var definition: CombatantDefinition = CombatantDatabase.combatants.get(key)
		if definition == null:
			continue
		entries.append([definition.name, _page_for_character.bind(key), _unseen("character:" + key)])
	_offer(entries)


func _view_conditions():
	var book := _book()
	_heading("Conditions", book.conditions_intro if book != null else "")
	_build_tools(["search"], "conditions")
	_refill = _fill_conditions
	_fill_conditions()


func _fill_conditions():
	var looked_for := _search_of("conditions")
	var entries := []
	for condition in _conditions:
		if looked_for != "" and not _matches(looked_for, _condition_name(condition), Combat.condition_said(condition)):
			continue
		entries.append([_condition_name(condition), _page_for_condition.bind(condition), _unseen("condition:" + condition.resource_path)])
	_offer(entries)


## One page rather than three buttons: the gates are a single idea explained
## together - what they are, how they are spent, and how the three of them
## differ - and splitting that across three entries made the reader assemble it.
func _view_gates():
	var book := _book()
	var written = book.gates if book != null else ""
	_read("The Gates", written if written != "" else _unwritten("data/glossary/glossary_book.tres"))


## The elements on one page: what each becomes and leaves, and what they do to the ground, the water and the weather (the designer,
## 2026-12-10, 7.1). The opening is the book's; the rest is worked out here from the game's own rules, so it is never out of date.
func _view_elements():
	var book := _book()
	var written: String = book.elements_intro if book != null else ""
	_read("The Elements", (written + "\n\n" if written != "" else "") + _elements_page())


static func _element_word(type: int) -> String:
	return "[color=%s]%s[/color]" % [Damage.type_colour(type).to_html(false), Damage.type_name(type)]


static func _condition_link(condition: ConditionDefinition) -> String:
	return "[url=condition:%s]%s[/url]" % [condition.resource_path, condition.display_name]


static func _elements_page() -> String:
	var lines := ["[b]Each element, and what it becomes[/b]"]
	# Each with the condition it is known by.
	for pair in [[Damage.Type.FIRE, "burn"], [Damage.Type.WATER, "frozen"], [Damage.Type.WIND, "windswept"], [Damage.Type.EARTH, "crystallised"],
			[Damage.Type.POISON, "poisoned"]]:
		var base: ConditionDefinition = load("res://data/conditions/%s.tres" % pair[1])
		var line := "%s becomes %s" % [_element_word(pair[0]), _element_word(Damage.upgraded_form(pair[0]))]
		if base != null and base.raised_form != null:
			line += ": %s becomes %s" % [_condition_link(base), _condition_link(base.raised_form)]
		lines.append(line + ".")
	lines.append("Nobody has both of a pair. The upgraded one takes the other's place; the other, landing on somebody with the upgraded one, gives it its own turns and damage, and it stays upgraded.")
	lines.append("")
	lines.append("[b]Water[/b]")
	var soaked: ConditionDefinition = Combat.SOAKED
	lines.append("Wading makes somebody %s, and so does rain. Shallow water costs twice the movement; deep water is not walked into." % _condition_link(soaked))
	lines.append("%s: %d%% more damage from %s, and Frozen and Glaciated last twice as long." % [_condition_link(soaked), roundi(soaked.damage_taken_of_change * 100.0),
		" and ".join(soaked.damage_taken_of.map(func(type): return _element_word(type)))])
	lines.append("%s on somebody in water reaches everybody else in that water at %d%%, friends as well." % [_element_word(Damage.Type.PLASMA), roundi(Combat.CONDUCTED_SHARE * 100.0)])
	lines.append("%s freezes the water it lands on for %d rounds, to be walked over. %s melts it. Whoever is on it as it goes falls in, and deep water is the end of them." % [_element_word(Damage.Type.ICE), Combat.ICE_ROUNDS, _element_word(Damage.Type.FIRE)])
	lines.append("")
	lines.append("[b]Fire on the ground[/b]")
	lines.append("It never lies on water. What burns beside it - dry ground, Grease - catches, a tile a round, and burns for %d rounds, once." % Combat.BURNS_ROUNDS)
	lines.append("A %s or %s attack whose area touches fire sets all of that area burning. In windy weather fire goes a tile a round the way the wind blows." % [
		_element_word(Damage.Type.WIND), _element_word(Damage.Type.PRESSURE)])
	lines.append("Rain puts it out twice as fast. On ground still wet after rain it lasts half as long, and in a damp place a round less.")
	lines.append("")
	lines.append("[b]Frost and cold[/b]")
	lines.append("On hard frost and on ice, whatever pushes or pulls somebody moves them twice as far.")
	lines.append("In the heat %s and %s last longer; in the cold, %s and %s." % [_condition_link(load("res://data/conditions/burn.tres")),
		_condition_link(load("res://data/conditions/ionized.tres")), _condition_link(load("res://data/conditions/frozen.tres")), _condition_link(load("res://data/conditions/glaciated.tres"))])
	lines.append("")
	lines.append("[b]Out of a fight[/b]")
	lines.append("Aimed at the map itself, %s lights a lamp gone out, dry ground, or melts ice; %s puts out a lamp, or a fire and every flame joined to it within %d tiles; %s freezes water to walk on for %d seconds; %s stills a magic sensor for %d seconds." % [
		_element_word(Damage.Type.FIRE), _element_word(Damage.Type.WATER), MapElements.DOUSE_TILES, _element_word(Damage.Type.ICE),
		int(MapElements.ICE_BEATS * MapElements.SPREAD_SECONDS), _element_word(Damage.Type.PLASMA), int(MapElements.SENSOR_SECONDS)])
	lines.append("There fire spreads every %d seconds." % int(MapElements.SPREAD_SECONDS))
	return "\n".join(lines)


func _view_skills():
	var book := _book()
	_heading("Skills", book.skills_intro if book != null else "")
	_build_tools(["search", "who", "kind", "gate", "role", "element", "order"], "skills")
	_refill = _fill_skills
	_fill_skills()


func _fill_skills():
	var shown := filtered_skills(_skills, _filter, _search_of("skills"))
	var entries := []
	if not _filter.grouped:
		for entry in shown:
			entries.append([entry.name, _page_for_skill.bind(entry.key), _unseen("skill:" + entry.key), _owners_tag(entry)])
		_offer(entries)
		return
	for section in grouped_skills(shown):
		entries.append({"heading": section.heading, "big": section.get("big", false)})
		for entry in section.entries:
			var gate: String = Stats.short_gate_name(entry.skill.spell_slot_level) if Combat.is_spell(entry.skill) else ""
			entries.append([entry.name, _page_for_skill.bind(entry.key), _unseen("skill:" + entry.key), gate])
	_offer(entries)


## Their own list rather than mixed into Skills: a passive is never pressed, so
## filing it beside the things that are would suggest it could be.
func _view_passives():
	var book := _book()
	_heading("Passive Skills", book.passives_intro if book != null else "")
	_build_tools(["search", "passive_who", "passive_order"], "passives")
	_refill = _fill_passives
	_fill_passives()


func _fill_passives():
	var looked_for := _search_of("passives")
	var shown := []
	for entry in _passives:
		if not _held_by(entry, _passive_filter.who):
			continue
		var top: PassiveDefinition = entry.ranks.back()
		if looked_for != "" and not _matches(looked_for, entry.name, top.description):
			continue
		shown.append(entry)
	var entries := []
	if not _passive_filter.grouped:
		for entry in shown:
			entries.append([entry.name, _page_for_passive.bind(entry.name), _unseen("passive:" + entry.name), _owners_tag(entry)])
		_offer(entries)
		return
	for section in _grouped_by_holder(shown, false):
		entries.append({"heading": section.heading, "big": section.get("big", false)})
		for entry in section.entries:
			entries.append([entry.name, _page_for_passive.bind(entry.name), _unseen("passive:" + entry.name), _ranks_tag(entry)])
	_offer(entries)


func _view_terms():
	_heading("Terms", "Words the game uses, and what each means.")
	_build_tools(["search"], "terms")
	_refill = _fill_terms
	_fill_terms()


func _fill_terms():
	var looked_for := _search_of("terms")
	var terms := _terms()
	var words: Array = terms.keys()
	words.sort_custom(func(a, b): return String(a).naturalnocasecmp_to(b) < 0)
	var entries := []
	for word in words:
		if looked_for != "" and not _matches(looked_for, word, terms[word]):
			continue
		entries.append([word, _page_for_term.bind(word), _unseen("term:" + word)])
	_offer(entries)


## --- The pages ---


func _page_for_character(key: String):
	var definition: CombatantDefinition = CombatantDatabase.combatants.get(key)
	if definition == null:
		return
	_saw("character:" + key)
	var written = definition.glossary_text
	if written == "":
		written = _unwritten("their file in data/characters/ or data/enemies/, under Glossary Text")
	var lines := [_linked(written)]
	lines.append("")
	lines.append("[url=skills:%s]Their moves[/url]    [url=passives:%s]Their passive skills[/url]" % [key, key])
	_read(definition.name, "\n".join(lines))


func _page_for_condition(condition: ConditionDefinition):
	_saw("condition:" + condition.resource_path)
	var lines := []
	if condition.description != "":
		lines.append(_linked(Combat.condition_said(condition), "condition:" + condition.resource_path))
		lines.append("")
	lines.append("[b]Defaults[/b]")
	lines.append("Lasts %d of the afflicted's own turns, and is gone as %s." % [
		Combat.turns_stored(condition.duration, condition.wears_off_at_start),
		"the next one starts" if condition.wears_off_at_start else "the last one ends"])
	# Said in words rather than numbers: what a tick actually takes off depends
	# on who inflicted it, and the book is read long before that is known.
	if condition.describe_dot() != "":
		lines.append("%s." % condition.describe_dot())
	if condition.movement_change != 0:
		lines.append("Movement %+d tile(s)." % condition.movement_change)
	if condition.movement_factor != 1.0:
		lines.append("Movement x%s." % String.num(condition.movement_factor, 2))
	if condition.accuracy_change != 0:
		lines.append("Accuracy %+d." % condition.accuracy_change)
	if condition.defense_change != 0.0:
		lines.append("Defense %+d%%, for as long as it lasts." % roundi(condition.defense_change * 100))
	if condition.max_range > 0:
		lines.append("Every skill they use reaches %d tile(s), however far it normally goes." % condition.max_range)
	if condition.drift_tiles > 0:
		lines.append("Blown up to %d tile(s) across the map at the start of each of their turns." % condition.drift_tiles)
	if condition.pushed_tiles > 0:
		lines.append("Moved %d tiles at the start of each of their turns, the way whoever inflicted it chose, and hurt by whatever stops them." % condition.pushed_tiles)
	if condition.slides_when_shoved:
		lines.append("Pushed or pulled, they go on until something stops them, and it hurts them.")
	# The two forms of one condition, told from each other (the upgraded elements).
	if condition.raised_form != null:
		lines.append("Its upgraded form is [url=condition:%s]%s[/url], which takes its place." % [condition.raised_form.resource_path, condition.raised_form.display_name])
	for weaker in Combat._weaker_paths(condition):
		var base: ConditionDefinition = load(weaker)
		lines.append("The upgraded form of [url=condition:%s]%s[/url]: it takes %s off, and %s only renews it." % [weaker, base.display_name, base.display_name, base.display_name])
	var stops := []
	if condition.skips_turn:
		stops.append("taking their turn at all")
	if condition.prevents_movement:
		stops.append("moving")
	if condition.cannot_be_moved:
		stops.append("being moved by anyone's effects unless the effect says so")
	if condition.prevents_secondary:
		stops.append("secondary actions")
	if condition.prevents_reactions:
		stops.append("reacting")
	if condition.prevents_approach:
		stops.append("approaching the source of their fear")
	if condition.takes_the_main_action:
		stops.append("using the main action of their next turn, which takes it off")
	if not stops.is_empty():
		lines.append("Stops them " + ", ".join(stops) + ".")
	if condition.holds:
		lines.append("Lasts as long as the grip: until they break free with their main action, or whoever holds them lets go, is not beside them, or either of them is teleported, shoved or thrown.")
	# Who puts it on: the moves the glossary shows that leave it.
	var by := []
	for entry in _skills:
		if _leaves(entry.skill, condition):
			by.append("[url=skill:%s]%s[/url]" % [entry.key, entry.name])
	if not by.is_empty():
		lines.append("")
		lines.append("[b]Put on by[/b]")
		lines.append(", ".join(by))
	lines.append("")
	lines.append("[i]%s[/i]" % DEFAULTS_NOTE)
	_read(_condition_name(condition), "\n".join(lines))


func _page_for_skill(key: String):
	var entry := _skill_entry(key)
	if entry.is_empty():
		return
	_saw("skill:" + key)
	var skill: SkillDefinition = entry.skill
	var level: int = Campaign.party_level
	var lines := []
	# Its icon and its numbers, the character sheet's own (facts_of), at the party's level.
	var top := ""
	if skill.icon != null and skill.icon.resource_path != "":
		top = "[img=44x44]%s[/img]  " % skill.icon.resource_path
	top += "[color=#%s]%s[/color]" % [MUTED.to_html(false), "  ·  ".join(CharacterSheet.facts_of(skill, {"level": level}))]
	lines.append(top)
	lines.append("")
	if skill.description != "":
		lines.append(_linked(skill.description, "skill:" + key))
		lines.append("")
	lines.append("[b]How it works[/b]")
	if skill.max_range <= 1 and skill.min_range <= 1:
		lines.append("Reaches the tile beside them.")
	else:
		lines.append("Reaches %d to %d tiles." % [maxi(skill.min_range, 0), skill.max_range])
	lines.append("A melee move." if skill.melee else "A ranged move.")
	if skill.aoe_radius > 0:
		match skill.aoe_shape:
			SkillDefinition.AoEShape.LINE:
				lines.append("Lands along a line %d tile(s) long, out from them." % skill.aoe_radius)
			SkillDefinition.AoEShape.CONE:
				lines.append("Lands in a cone %d tile(s) long, widening out from them." % skill.aoe_radius)
			_:
				lines.append("Catches everything within %d tile(s) of where it lands." % skill.aoe_radius)
	if skill.deals_damage:
		var element := skill.damage_type as int
		lines.append("Deals [color=#%s]%s[/color] damage." % [Damage.type_colour(element).to_html(false), Damage.type_name(element)])
	if skill.spell_slot_level > 0:
		lines.append("Cast through the %s." % Stats.gate_name(skill.spell_slot_level))
	else:
		lines.append("Costs no gate.")
	if skill.reaction_only:
		lines.append("Only ever a reaction: it is never used on your own turn.")
	else:
		lines.append("Spent from the %s action." % ("secondary" if skill.is_secondary else "main"))
	if CharacterSheet.comes_in(skill) > 1:
		lines.append("Comes at level %d." % CharacterSheet.comes_in(skill))
	if skill.uses_stat_contest:
		lines.append("Never misses: it lands in full on anyone whose %s it beats, and as a graze on anyone it does not." % Stats.stat_name(skill.contest_stat))
	else:
		lines.append("Hits %d%% of the time." % skill.accuracy)
	if skill.deals_damage and skill.ignores_defense > 0:
		lines.append("Goes straight through %d%% of the target's Defense." % mini(skill.ignores_defense, 100))
	if skill.is_reactive:
		lines.append("Goes off on its own when %s." % skill.describe_triggers())
	if not skill.can_be_copied:
		lines.append("The Mimic cannot copy it.")
	# What it does in the hands of whoever of the party has it, at the party's level, before anybody's Defense.
	var hands := []
	for who in entry.party:
		var said := _in_the_hands_of(who, skill)
		if said != "":
			hands.append(said)
	if not hands.is_empty():
		lines.append("")
		lines.append("[b]At level %d[/b]" % level)
		lines.append_array(hands)
	# What it leaves on whoever it lands on, each a link.
	var leaves := []
	for effect in skill.all_effects():
		if effect == null:
			continue
		for condition in [effect.condition, effect.zone_condition, effect.trap_holds_with]:
			if condition is ConditionDefinition and not leaves.has(condition):
				leaves.append(condition)
	for rank in skill.ranks:
		if rank != null and rank.condition != null and not leaves.has(rank.condition):
			leaves.append(rank.condition)
	if not leaves.is_empty():
		lines.append("")
		lines.append("[b]What it leaves[/b]")
		lines.append(", ".join(leaves.map(func(condition): return "[url=condition:%s]%s[/url]" % [condition.resource_path, _condition_name(condition)])))
	lines.append("")
	lines.append("[b]Who has it[/b]")
	lines.append(_holders_line(entry))
	_read(entry.name, "\n".join(lines))


func _page_for_passive(family: String):
	var entry := _passive_entry(family)
	if entry.is_empty():
		return
	_saw("passive:" + family)
	var ranks: Array = entry.ranks
	# The highest rank's words: a higher rank's description gives the totals, the lower ranks' included (Combat "Ranks of a passive").
	var passive: PassiveDefinition = ranks.back()
	var lines := []
	if passive.description != "":
		lines.append(_linked(passive.description))
		lines.append("")
	lines.append("[b]How it works[/b]")
	lines.append("%s. Never chosen - it is simply part of who has it." % passive.describe_when())
	lines.append_array(passive.describe_effects())
	if ranks.size() > 1:
		lines.append("")
		lines.append("[b]Ranks[/b]")
		for rank in ranks:
			lines.append("%s - from level %d" % [rank.name, maxi(rank.required_level, 1)])
	lines.append("")
	lines.append("[b]Who has it[/b]")
	lines.append(_holders_line(entry))
	_read(family, "\n".join(lines))


func _studied(key: String, title: String, words: String):
	_saw("codex:" + key)
	_read(title, _linked(words))


func _page_for_term(word: String):
	_saw("term:" + word)
	_read(word, _linked(str(_terms().get(word, "")), "term:" + word))


## "In Cyrus's hands: about 31 damage before Defense", or "" for a move that neither hurts nor mends.
func _in_the_hands_of(who: String, skill: SkillDefinition) -> String:
	var definition: CombatantDefinition = CombatantDatabase.combatants.get(who)
	if definition == null:
		return ""
	var entry := CharacterSheet.map_entry_of({"key": who, "name": definition.name, "hp": 0, "max_hp": 0})
	if entry.is_empty():
		return ""
	var said := []
	var damage := CharacterSheet.damage_on_the_map(entry, skill)
	if damage > 0:
		said.append("about %d damage before Defense" % damage)
	for effect in skill.all_effects():
		if effect != null and effect.type == EffectDefinition.EffectType.HEAL and not effect.heals_share_only:
			var mends := CharacterSheet.heal_on_the_map(entry, skill, effect)
			if mends > 0:
				said.append("mends %d" % mends)
			break
	if said.is_empty():
		return ""
	return "In [url=character:%s]%s[/url]'s hands: %s." % [who, definition.name, ", ".join(said)]


## Who has a skill or a passive, each of the party a link, with their path, and the enemies studied.
func _holders_line(entry: Dictionary) -> String:
	var said := []
	for who in entry.party:
		var definition: CombatantDefinition = CombatantDatabase.combatants.get(who)
		if definition == null:
			continue
		var path: String = entry.paths.get(who, "")
		said.append("[url=character:%s]%s[/url]%s" % [who, definition.name, (" (%s)" % path) if path != "" else ""])
	if entry.everyone:
		said.append("anybody of the party")
	for key in entry.enemies:
		var definition: CombatantDefinition = CombatantDatabase.combatants.get(key)
		if definition != null:
			said.append(definition.name)
	return ", ".join(said) if not said.is_empty() else "Nobody yet."


## --- What the lists are made of ---


## Reads the game's lists again: what has been studied since changes what is shown.
func _read_the_game():
	_skills = skill_entries()
	_passives = passive_entries()
	_conditions = conditions()
	_link_targets_cache = []
	if not _seen_read_before:
		# The first time on this machine: everything there is now has been seen, so only what comes later is marked new.
		_seen_read_before = true
		for subject in _every_subject():
			_seen[subject] = true
		_save_seen()


## Who has which skill and which passive: {"skills": {key: holders}, "passives": {resource path: holders}}, holders
## being {"party": {who: true}, "paths": {who: path name}, "enemies": {key: true}, "everyone": bool, "passive": the
## passive (passives only)}. A creature a party member's move calls up (a summon) counts as theirs.
static func who_has_what() -> Dictionary:
	var skills := {}
	var passives := {}
	var called_by := {}
	for key in SkillDatabase.skills:
		var skill = SkillDatabase.skills[key]
		if skill == null or skill is ItemDefinition:
			continue
		var owner: String = folder_of(skill)[0]
		if not CAST.has(owner):
			continue
		for effect in skill.all_effects():
			if effect != null and effect.summons != "":
				called_by[effect.summons] = owner
	for key in CombatantDatabase.combatants:
		var definition: CombatantDefinition = CombatantDatabase.combatants[key]
		if definition == null:
			continue
		var who: String = key if CAST.has(key) else called_by.get(key, "")
		for skill_key in definition.skills:
			_hold(skills, skill_key, who, key)
		for passive in definition.passives:
			if passive != null:
				_hold(passives, passive.resource_path, who, key, "", passive)
		if CAST.has(key):
			for path_key in SubclassDefinition.for_character(key):
				var path := SubclassDefinition.named(path_key)
				for skill_key in path.skills:
					_hold(skills, skill_key, key, key, path.name)
				for passive in path.passives:
					if passive != null:
						_hold(passives, passive.resource_path, key, key, path.name, passive)
			for skill_key in Campaign.given_moves(key):
				_hold(skills, skill_key, key, key)
	# The dream's blessings (Rehearsal.BLESSINGS) and what gear gives: anybody of the party's.
	var anybody := []
	anybody.append_array(Rehearsal.BLESSINGS)
	for piece in EquipmentDefinition.all().values():
		if piece != null and piece.passive != null:
			anybody.append(piece.passive)
	for passive in anybody:
		if passive != null:
			_hold(passives, passive.resource_path, "", "", "", passive)
			passives[passive.resource_path].everyone = true
	return {"skills": skills, "passives": passives}


static func _no_holders() -> Dictionary:
	return {"party": {}, "paths": {}, "enemies": {}, "everyone": false}


## Notes `id` as held: by `who` of the party (with `path`), or by the creature `key` when `who` is "".
static func _hold(found: Dictionary, id: String, who: String, key: String, path: String = "", passive = null):
	if not found.has(id):
		found[id] = _no_holders()
		if passive != null:
			found[id]["passive"] = passive
	var holders: Dictionary = found[id]
	if who != "":
		holders.party[who] = true
		if path != "":
			holders.paths[who] = path
	elif key != "":
		holders.enemies[key] = true


## Whose folder `skill` is filed in under data/skills/, and the path's key if it is under one: ["cyrus", "saboteur"],
## ["common", ""], ["enemies", ""], ["unused", ""].
static func folder_of(skill: SkillDefinition) -> Array:
	var parts := skill.resource_path.trim_prefix("res://data/skills/").split("/")
	if parts.size() < 2:
		return ["", ""]
	var path := parts[2] if parts.size() > 3 and parts[1] == "paths" else ""
	return [parts[0], path]


## Whether `skill` is one nobody has until they are given it: filed in a folder called given.
static func is_given(skill: SkillDefinition) -> bool:
	return skill.resource_path.get_base_dir().ends_with("/given")


## Every skill the glossary shows, A to Z: {"key", "skill", "name", "party": [who, in CAST's order], "paths": {who: path
## name}, "enemies": [keys studied, by name], "everyone": bool}. Left out: items, two loads fired as one, what is filed in
## data/skills/unused/, what nobody has, and a move only enemies use until one of them is studied.
static func skill_entries() -> Array:
	var held: Dictionary = who_has_what().skills
	var found := []
	for key in SkillDatabase.skills:
		var skill: SkillDefinition = SkillDatabase.skills[key]
		# Consumables are things you carry, not things you know how to do - and
		# two loads fired as one (SkillDefinition.combined) are not a skill of
		# their own.
		if skill == null or skill is ItemDefinition or String(key).begins_with("combined:"):
			continue
		# Nor what this build leaves out (Release.keeps_skill: in the public build, a hack).
		if not Release.keeps_skill(skill):
			continue
		var folder := folder_of(skill)
		if folder[0] == "unused":
			continue
		# A quest's to give (QuestEnding's Moves): not said before somebody has it.
		if is_given(skill) and not held.has(key):
			continue
		var holders: Dictionary = held.get(key, _no_holders()).duplicate(true)
		# Filed under somebody of the party: theirs, a move a passive of theirs grants included (Drills' Riposte).
		if CAST.has(folder[0]):
			holders.party[folder[0]] = true
			if folder[1] != "" and SubclassDefinition.named(folder[1]) != null:
				holders.paths[folder[0]] = SubclassDefinition.named(folder[1]).name
		if folder[0] == "common":
			holders.everyone = true
		var entry := _entry_of(holders)
		if entry.party.is_empty() and not entry.everyone and entry.enemies.is_empty():
			continue
		entry["key"] = key
		entry["skill"] = skill
		entry["name"] = skill.name if skill.name != "" else String(key)
		found.append(entry)
	found.sort_custom(func(a, b): return a.name.naturalnocasecmp_to(b.name) < 0)
	return found


## Every passive the glossary shows, a passive in ranks as one, A to Z: {"name": its family (Combat.passive_family),
## "ranks": [lowest level first], "party", "paths", "enemies", "everyone"} as skill_entries'. Left out: a passive nobody
## has, and one only enemies have until one of them is studied.
static func passive_entries() -> Array:
	var families := {}
	for holders in who_has_what().passives.values():
		var passive: PassiveDefinition = holders.passive
		var family := Combat.passive_family(passive)
		if not families.has(family):
			families[family] = {"ranks": [], "holders": _no_holders()}
		var gathered: Dictionary = families[family]
		if not gathered.ranks.has(passive):
			gathered.ranks.append(passive)
		gathered.holders.party.merge(holders.party)
		gathered.holders.paths.merge(holders.paths)
		gathered.holders.enemies.merge(holders.enemies)
		gathered.holders.everyone = gathered.holders.everyone or holders.everyone
	var found := []
	for family in families:
		var entry := _entry_of(families[family].holders)
		if entry.party.is_empty() and not entry.everyone and entry.enemies.is_empty():
			continue
		var ranks: Array = families[family].ranks
		ranks.sort_custom(func(a, b): return a.required_level < b.required_level)
		entry["name"] = family
		entry["ranks"] = ranks
		found.append(entry)
	found.sort_custom(func(a, b): return a.name.naturalnocasecmp_to(b.name) < 0)
	return found


## Holders as an entry has them: the party in CAST's order, and only the enemies whose codex has a page.
static func _entry_of(holders: Dictionary) -> Dictionary:
	var party := CAST.filter(func(who): return holders.party.has(who))
	var enemies: Array = holders.enemies.keys().filter(func(key): return Campaign.codex_pages(key) >= 1)
	enemies.sort_custom(func(a, b): return _creature_name(a).naturalnocasecmp_to(_creature_name(b)) < 0)
	return {"party": party, "paths": holders.paths, "enemies": enemies, "everyone": holders.everyone}


static func _creature_name(key: String) -> String:
	var definition: CombatantDefinition = CombatantDatabase.combatants.get(key)
	return definition.name if definition != null else key


## `entries` (skill_entries') narrowed by `filter` ({"who", "kind", "gate", "role", "element"}) and by `looked_for` in the
## name or the description.
static func filtered_skills(entries: Array, filter: Dictionary, looked_for: String = "") -> Array:
	var shown := []
	for entry in entries:
		var skill: SkillDefinition = entry.skill
		if not _held_by(entry, filter.get("who", "")):
			continue
		var spell := Combat.is_spell(skill)
		match filter.get("kind", ""):
			"Skills":
				if spell or skill.reaction_only or skill.is_secondary:
					continue
			"Spells":
				if not spell:
					continue
			"Reactions":
				if not skill.is_reactive:
					continue
			"Secondary actions":
				if not skill.is_secondary:
					continue
		var gate: int = filter.get("gate", 0)
		if gate > 0 and (not spell or skill.spell_slot_level != gate):
			continue
		var role: String = filter.get("role", "")
		if role != "" and not CharacterSheet.roles_of(skill).has(role):
			continue
		var element: int = filter.get("element", -1)
		if element >= 0 and (not skill.deals_damage or skill.damage_type != element):
			continue
		if looked_for != "" and not _matches(looked_for, entry.name, skill.description):
			continue
		shown.append(entry)
	return shown


static func _held_by(entry: Dictionary, who: String) -> bool:
	match who:
		"":
			return true
		EVERYONE:
			return entry.everyone
		ENEMIES:
			return not entry.enemies.is_empty()
	return entry.party.has(who)


## `entries` by who has them: {"heading", "big", "entries"} each - each of the party (their own moves, a shelf per gate,
## then each path), everyone's, then each enemy studied.
static func grouped_skills(entries: Array) -> Array:
	return _grouped_by_holder(entries, true)


static func _grouped_by_holder(entries: Array, shelves: bool) -> Array:
	var sections := []
	for who in CAST:
		var theirs := entries.filter(func(entry): return entry.party.has(who) and not entry.everyone)
		if theirs.is_empty():
			continue
		sections.append({"heading": _creature_name(who), "big": true, "entries": []})
		var own := theirs.filter(func(entry): return not entry.paths.has(who) and not (shelves and Combat.is_spell(entry.skill)))
		if not own.is_empty():
			sections.append({"heading": "Their own", "entries": own})
		if shelves:
			for gate in range(1, Stats.GATE_NAMES.size()):
				var shelf := theirs.filter(func(entry): return not entry.paths.has(who) and Combat.is_spell(entry.skill) and entry.skill.spell_slot_level == gate)
				if not shelf.is_empty():
					sections.append({"heading": Stats.gate_name(gate), "entries": shelf})
		var paths := []
		for entry in theirs:
			if entry.paths.has(who) and not paths.has(entry.paths[who]):
				paths.append(entry.paths[who])
		for path in paths:
			sections.append({"heading": "Path: %s" % path, "entries": theirs.filter(func(entry): return entry.paths.get(who, "") == path)})
	var everyones := entries.filter(func(entry): return entry.everyone)
	if not everyones.is_empty():
		sections.append({"heading": "Anybody of the party", "big": true, "entries": everyones})
	var enemies := []
	for entry in entries:
		for key in entry.enemies:
			if not enemies.has(key):
				enemies.append(key)
	enemies.sort_custom(func(a, b): return _creature_name(a).naturalnocasecmp_to(_creature_name(b)) < 0)
	if not enemies.is_empty():
		sections.append({"heading": "Enemies", "big": true, "entries": []})
	for key in enemies:
		sections.append({"heading": _creature_name(key), "entries": entries.filter(func(entry): return entry.enemies.has(key))})
	# A heading with nothing under it (a character's, when all of theirs is on a path) still names whose the paths are.
	return sections


func _skill_entry(key: String) -> Dictionary:
	for entry in _skills:
		if entry.key == key:
			return entry
	return {}


func _passive_entry(family: String) -> Dictionary:
	for entry in _passives:
		if entry.name == family:
			return entry
	return {}


func _condition_at(path: String) -> ConditionDefinition:
	for condition in _conditions:
		if condition.resource_path == path:
			return condition
	return null


## Whether `skill` (its effects, or a rank in place of one) leaves `condition`.
static func _leaves(skill: SkillDefinition, condition: ConditionDefinition) -> bool:
	for effect in skill.all_effects():
		if effect != null and (effect.condition == condition or effect.zone_condition == condition or effect.trap_holds_with == condition):
			return true
	for rank in skill.ranks:
		if rank != null and rank.condition == condition:
			return true
	return false


func _terms() -> Dictionary:
	var book := _book()
	return book.terms if book != null else {}


## The short word beside an entry A to Z: whose it is, and a spell's gate.
func _owners_tag(entry: Dictionary) -> String:
	var who := ""
	if entry.everyone:
		who = "Anybody"
	elif not entry.party.is_empty():
		who = " / ".join(entry.party.map(func(key): return _creature_name(key)))
	elif not entry.enemies.is_empty():
		who = "Enemy"
	if entry.has("skill") and Combat.is_spell(entry.skill):
		who += "  ·  " + Stats.short_gate_name(entry.skill.spell_slot_level)
	return who


func _ranks_tag(entry: Dictionary) -> String:
	return "%d ranks" % entry.ranks.size() if entry.ranks.size() > 1 else ""


## Everything whose name holds `looked_for`, then what only says it: the first screen's search.
func _found_everywhere(looked_for: String) -> Array:
	var by_name := []
	var by_words := []
	var place = func(name: String, words: String, view: Callable, subject: String, kind: String):
		var line := [name, view, _unseen(subject), kind]
		if name.to_lower().contains(looked_for):
			by_name.append(line)
		elif looked_for.length() >= 3 and words.to_lower().contains(looked_for):
			by_words.append(line)
	for key in CAST:
		var definition: CombatantDefinition = CombatantDatabase.combatants.get(key)
		if definition != null:
			place.call(definition.name, definition.glossary_text, _page_for_character.bind(key), "character:" + key, "Character")
	for entry in _skills:
		place.call(entry.name, entry.skill.description, _page_for_skill.bind(entry.key), "skill:" + entry.key, "Skill")
	for entry in _passives:
		place.call(entry.name, entry.ranks.back().description, _page_for_passive.bind(entry.name), "passive:" + entry.name, "Passive")
	for condition in _conditions:
		place.call(_condition_name(condition), Combat.condition_said(condition), _page_for_condition.bind(condition), "condition:" + condition.resource_path, "Condition")
	var terms := _terms()
	for word in terms:
		place.call(word, terms[word], _page_for_term.bind(word), "term:" + word, "Term")
	for key in Campaign.codex_enemies():
		if Campaign.codex_pages(key) > 0:
			var definition: CombatantDefinition = CombatantDatabase.combatants.get(key)
			if definition != null:
				var words := CodexPage.first_page(definition)
				if Campaign.codex_pages(key) > 1:
					words += "\n\n" + CodexPage.second_page(definition, Campaign.codex_phases_seen(key))
				place.call(definition.name, words, _studied.bind(key, definition.name, words), "codex:" + key, "Codex")
	var found := by_name + by_words
	return found.slice(0, MOST_FOUND)


static func _matches(looked_for: String, name: String, words: String) -> bool:
	return name.to_lower().contains(looked_for) or (looked_for.length() >= 3 and words.to_lower().contains(looked_for))


## --- Links ---


var _link_targets_cache: Array = []


## What a page's words link to: every condition by its name and every word of the Terms, the longest first so "Deeply
## Corroded" is found before "Corroded".
func _link_targets() -> Array:
	if _link_targets_cache.is_empty():
		for condition in _conditions:
			_link_targets_cache.append([_condition_name(condition), "condition:" + condition.resource_path])
		for word in _terms():
			_link_targets_cache.append([word, "term:" + word])
		_link_targets_cache.append(["The Gates", "gates"])
		_link_targets_cache.append(["The Elements", "elements"])
		_link_targets_cache.sort_custom(func(a, b): return a[0].length() > b[0].length())
	return _link_targets_cache


## `text` with the first time it names each condition or term made a link to its page - but `own`, the page's own subject.
func _linked(text: String, own: String = "") -> String:
	var spans := []
	for target in _link_targets():
		if target[1] == own:
			continue
		var at := _word_at(text, target[0], spans)
		if at >= 0:
			spans.append([at, at + target[0].length(), target[1]])
	if spans.is_empty():
		return text
	spans.sort_custom(func(a, b): return a[0] < b[0])
	var out := ""
	var from := 0
	for span in spans:
		out += text.substr(from, span[0] - from)
		out += "[url=%s]%s[/url]" % [span[2], text.substr(span[0], span[1] - span[0])]
		from = span[1]
	return out + text.substr(from)


## Where `word` first stands whole in `text` outside every span already taken, or -1.
static func _word_at(text: String, word: String, taken: Array) -> int:
	var at := text.find(word)
	while at >= 0:
		var end := at + word.length()
		var whole := (at == 0 or not _is_word_char(text[at - 1])) and (end >= text.length() or not _is_word_char(text[end]))
		var free := taken.all(func(span): return end <= span[0] or at >= span[1])
		if whole and free:
			return at
		at = text.find(word, at + 1)
	return -1


static func _is_word_char(c: String) -> bool:
	return c.is_valid_identifier() or c.is_valid_int()


## --- What is new ---


var _seen_read_before := false


func _load_seen():
	var file := ConfigFile.new()
	_seen_read_before = file.load(seen_path) == OK and file.has_section_key("glossary", "seen")
	_seen.clear()
	if _seen_read_before:
		for subject in file.get_value("glossary", "seen", PackedStringArray()):
			_seen[subject] = true


func _save_seen():
	var file := ConfigFile.new()
	file.set_value("glossary", "seen", PackedStringArray(_seen.keys()))
	file.save(seen_path)


## `subject` read: no longer marked new.
func _saw(subject: String):
	if not _seen.has(subject):
		_seen[subject] = true
		_save_seen()


func _unseen(subject: String) -> bool:
	return not _seen.has(subject)


func _any_unseen(subjects: Array) -> bool:
	return subjects.any(func(subject): return not _seen.has(subject))


## Every page the glossary has now, as subjects.
func _every_subject() -> Array:
	var found := []
	found.append_array(CAST.map(func(key): return "character:" + key))
	found.append_array(_skills.map(func(entry): return "skill:" + entry.key))
	found.append_array(_passives.map(func(entry): return "passive:" + entry.name))
	found.append_array(_conditions.map(func(condition): return "condition:" + condition.resource_path))
	found.append_array(_terms().keys().map(func(word): return "term:" + word))
	return found


## --- The furniture ---


## Every passive in the game, in alphabetical order.
##
## Asked of the characters, their paths (2026-12-06) and the dream's blessings first, for the reason conditions() asks the skills:
## an exported build has converted res://data/passives/ into something a scan for
## "*.tres" does not find, while what a character points at comes through
## intact. The folder is still scanned, so a passive written but not yet given
## to anybody shows up while it is being worked on.
static func passives() -> Array:
	var found := {}
	for key in CombatantDatabase.combatants:
		var definition: CombatantDefinition = CombatantDatabase.combatants[key]
		if definition == null:
			continue
		for passive in definition.passives:
			if passive != null:
				found[passive.resource_path] = passive
	for key in SubclassDefinition.all():
		for passive in SubclassDefinition.all()[key].passives:
			if passive != null:
				found[passive.resource_path] = passive
	# And the dream's blessings, which nobody holds and a rehearsal gives for a run (Rehearsal.BLESSINGS).
	for passive in Rehearsal.BLESSINGS:
		if passive != null:
			found[passive.resource_path] = passive
	var dir = DirAccess.open("res://data/passives")
	if dir != null:
		for file in dir.get_files():
			if file.ends_with(".remap"):
				file = file.get_basename()
			var path = "res://data/passives/".path_join(file)
			if not ResourceLoader.exists(path):
				continue
			var loaded = load(path)
			if loaded is PassiveDefinition and not found.has(loaded.resource_path):
				found[loaded.resource_path] = loaded
	var listed := found.values()
	listed.sort_custom(func(a, b): return _passive_name(a).naturalnocasecmp_to(_passive_name(b)) < 0)
	return listed


static func _passive_name(passive: PassiveDefinition) -> String:
	if passive.name != "":
		return passive.name
	return passive.resource_path.get_file().get_basename().capitalize()


## Every condition the game can inflict, in alphabetical order.
##
## Read from the skills and items that inflict them rather than by listing
## res://data/conditions/, because an exported build does not have that folder in
## the shape the editor does: the .tres files are converted to binary and
## renamed on the way into the pack, so a scan for "*.tres" came back empty and
## the Conditions page was blank in the export while working perfectly in the
## editor. What a skill points at survives the conversion, so this asks the
## skills.
##
## It still scans the folder as well, so a condition written but not yet given
## to anybody shows up while it is being worked on.
## The conditions combatants bring rather than skills: a full stagger bar, the
## auras on their passives, the hazards their phases start, the blasts of the
## things on the map. Reached through them, so they survive an export too.
static func conditions_from_combatants() -> Array:
	# What Combat puts on itself: a stagger, riding something (Climb), legs broken, the rain (Soaked).
	var found: Array = [Combat.STAGGERED, Combat.REELING, Combat.RIDING, Combat.CRIPPLED, Combat.SOAKED]
	for key in CombatantDatabase.combatants:
		var definition: CombatantDefinition = CombatantDatabase.combatants[key]
		if definition == null:
			continue
		for passive in definition.passives:
			if passive != null:
				found.append_array([passive.aura_on_foes, passive.aura_on_allies, passive.heals_leave, passive.exposes_with])
				# And what a passive guards against, should it name a condition nothing inflicts (Choking Ash was one, until it went
				# on 2026-12-07).
				found.append_array(passive.immune_to_conditions)
		if definition.boss != null:
			for phase in definition.boss.phases:
				if phase == null:
					continue
				for hazard in phase.hazards:
					if hazard != null:
						found.append(hazard.condition)
		if definition is BattleObjectDefinition:
			found.append(definition.blast_condition)
			# Food on the map, on whoever eats it.
			found.append(definition.eaten_condition)
		# Whoever comes out of something that swallowed them (Swallow).
		found.append(definition.spat_out_with)
	# The paths' passives (SubclassDefinition): a veil left by a heal, a stun.
	for key in SubclassDefinition.all():
		var path: SubclassDefinition = SubclassDefinition.all()[key]
		for passive in path.passives:
			if passive != null:
				found.append_array([passive.aura_on_foes, passive.aura_on_allies, passive.heals_leave, passive.exposes_with, passive.tremor_impact_condition])
				found.append_array(passive.immune_to_conditions)
	return found.filter(func(condition): return condition != null)


static func conditions() -> Array:
	var found := {}
	for source in [SkillDatabase.skills, ItemDatabase.items]:
		for key in source:
			var skill: SkillDefinition = source[key]
			if skill == null:
				continue
			for effect in skill.effects:
				if effect != null and effect.condition != null:
					found[effect.condition.resource_path] = effect.condition
				# What a trap holds whoever steps on it with ("Traps"), and what a
				# zone left on the ground gives whoever stands in it ("Zones").
				if effect != null and effect.trap_holds_with != null:
					found[effect.trap_holds_with.resource_path] = effect.trap_holds_with
				if effect != null and effect.zone_condition != null:
					found[effect.zone_condition.resource_path] = effect.zone_condition
			# What a rank puts on in place of the effect's (Deep Corrosion's
			# Deeply Corroded - SkillRank.condition).
			for rank in skill.ranks:
				if rank != null and rank.condition != null:
					found[rank.condition.resource_path] = rank.condition
	# And the one nothing inflicts but an ambush on a stealth map.
	found[Combat.SURPRISED.resource_path] = Combat.SURPRISED
	for condition in conditions_from_combatants():
		found[condition.resource_path] = condition
	# And each one's upgraded form (Element Up; ConditionDefinition.raised_form).
	for condition in found.values():
		if condition.raised_form != null:
			found[condition.raised_form.resource_path] = condition.raised_form
	var dir = DirAccess.open("res://data/conditions")
	if dir != null:
		for file in dir.get_files():
			# What the export leaves in this folder is "blind.tres.remap" and
			# nothing else - the resource itself has been converted to binary
			# and moved. The name it is still known by is underneath.
			if file.ends_with(".remap"):
				file = file.get_basename()
			var path = "res://data/conditions/".path_join(file)
			if not ResourceLoader.exists(path):
				continue
			var loaded = load(path)
			if loaded is ConditionDefinition and not found.has(loaded.resource_path):
				found[loaded.resource_path] = loaded
	var listed := found.values()
	listed.sort_custom(func(a, b): return _condition_name(a).naturalnocasecmp_to(_condition_name(b)) < 0)
	return listed


static func _condition_name(condition: ConditionDefinition) -> String:
	if condition.display_name != "":
		return condition.display_name
	return condition.resource_path.get_file().get_basename().capitalize()


func _book() -> GlossaryBook:
	var book = load(GLOSSARY_BOOK)
	return book if book is GlossaryBook else null


## Text nobody has written yet, said plainly enough to be actionable rather
## than looking like a bug.
func _unwritten(where: String) -> String:
	return "[i]Nothing written here yet. Write it in %s.[/i]" % where


func _heading(text: String, blurb: String):
	_title.text = text
	_blurb.text = blurb
	_blurb.visible = blurb != ""


## The search box and the filters `wanted` above the list, its search kept under `list`.
func _build_tools(wanted: Array, list: String):
	for child in _tools.get_children():
		_tools.remove_child(child)
		child.queue_free()
	_tools.visible = not wanted.is_empty()
	for tool in wanted:
		match tool:
			"search":
				var box := LineEdit.new()
				box.name = "Search"
				box.placeholder_text = "Search everything" if list == "contents" else "Search"
				box.custom_minimum_size = Vector2(220, 0)
				box.clear_button_enabled = true
				box.text = _search_of(list)
				box.add_theme_font_size_override("font_size", 14)
				box.text_changed.connect(func(text: String):
					_searches[list] = text
					_refill.call())
				_tools.add_child(box)
			"who":
				var keys := ["", "cyrus", "enfina", "prometheus", "alithia", EVERYONE, ENEMIES]
				var names := ["Anybody's", "Cyrus's", "Enfina's", "Prometheus's", "Alithia's", "Shared", "Enemies'"]
				for i in range(1, 5):
					names[i] = _creature_name(keys[i]) + "'s"
				_tools.add_child(_choice("Who", names, keys.find(_filter.who), func(i): _filter.who = keys[i]))
			"kind":
				var kinds := [""] + KINDS
				_tools.add_child(_choice("Kind", ["Any kind"] + KINDS, kinds.find(_filter.kind), func(i): _filter.kind = kinds[i]))
			"gate":
				var gates := [0]
				for entry in _skills:
					if Combat.is_spell(entry.skill) and not gates.has(entry.skill.spell_slot_level):
						gates.append(entry.skill.spell_slot_level)
				gates.sort()
				var names := gates.map(func(gate): return "Any gate" if gate == 0 else Stats.gate_name(gate))
				_tools.add_child(_choice("Gate", names, maxi(gates.find(_filter.gate), 0), func(i): _filter.gate = gates[i]))
			"role":
				var roles := [""] + CharacterSheet.ROLES
				_tools.add_child(_choice("Role", ["Any role"] + CharacterSheet.ROLES, roles.find(_filter.role), func(i): _filter.role = roles[i]))
			"element":
				var elements := [-1]
				for entry in _skills:
					if entry.skill.deals_damage and not elements.has(entry.skill.damage_type as int):
						elements.append(entry.skill.damage_type as int)
				elements.sort()
				var names := elements.map(func(element): return "Any element" if element < 0 else Damage.type_name(element))
				_tools.add_child(_choice("Element", names, maxi(elements.find(_filter.element), 0), func(i): _filter.element = elements[i]))
			"order":
				_tools.add_child(_choice("Order", ["A to Z", "By who has it"], 1 if _filter.grouped else 0, func(i): _filter.grouped = i == 1))
			"passive_who":
				var keys := ["", "cyrus", "enfina", "prometheus", "alithia", EVERYONE, ENEMIES]
				var names := ["Anybody's", "", "", "", "", "Shared", "Enemies'"]
				for i in range(1, 5):
					names[i] = _creature_name(keys[i]) + "'s"
				_tools.add_child(_choice("Who", names, keys.find(_passive_filter.who), func(i): _passive_filter.who = keys[i]))
			"passive_order":
				_tools.add_child(_choice("Order", ["A to Z", "By who has it"], 1 if _passive_filter.grouped else 0,
					func(i): _passive_filter.grouped = i == 1))


## A drop-down of `options`, `chosen` picked; `on_pick` takes the index picked, and the list is filled again.
func _choice(name: String, options: Array, chosen: int, on_pick: Callable) -> OptionButton:
	var pick := OptionButton.new()
	pick.name = name
	for option in options:
		pick.add_item(option)
	pick.selected = maxi(chosen, 0)
	pick.add_theme_font_size_override("font_size", 14)
	pick.item_selected.connect(func(index: int):
		on_pick.call(index)
		_refill.call())
	return pick


func _search_of(list: String) -> String:
	return str(_searches.get(list, "")).strip_edges().to_lower()


## Shows a list of places to go, and hides the reading pane. Each entry is [text, where it goes, new, the word beside it]
## (the last two optional), or {"heading": text, "big": bool} for a heading over what follows.
func _offer(entries: Array):
	for child in _list.get_children():
		_list.remove_child(child)
		child.queue_free()
	for entry in entries:
		if entry is Dictionary:
			_list.add_child(_heading_row(entry.heading, entry.get("big", false)))
			continue
		var button := _button(entry[0], entry[1])
		if entry.size() > 2 and entry[2]:
			_mark_new(button)
		if entry.size() > 3 and str(entry[3]) != "":
			_tag(button, str(entry[3]))
		_list.add_child(button)
	if entries.is_empty() and _tools.visible:
		var none := Label.new()
		none.text = "Nothing here fits."
		none.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		none.add_theme_color_override("font_color", MUTED)
		_list.add_child(none)
	_list_scroll.visible = true
	_body_scroll.visible = false


func _heading_row(text: String, big: bool) -> Label:
	var label := Label.new()
	label.text = text
	if big:
		label.theme_type_variation = GameFonts.HEADER
	label.add_theme_font_size_override("font_size", 20 if big else 14)
	label.add_theme_color_override("font_color", INK if big else MUTED)
	return label


## A gold dot at the button's left: new since it was last read.
func _mark_new(button: Button):
	var dot := Label.new()
	dot.name = "NewMark"
	dot.text = "●"
	dot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	dot.add_theme_color_override("font_color", GOLD)
	dot.add_theme_font_size_override("font_size", 12)
	dot.set_anchors_preset(Control.PRESET_CENTER_LEFT)
	dot.offset_left = 5
	dot.offset_top = -9
	dot.offset_bottom = 9
	button.add_child(dot)


## A quiet word at the button's right: whose it is, a gate, how many ranks, what kind.
func _tag(button: Button, text: String):
	var tag := Label.new()
	tag.name = "Tag"
	tag.text = text
	tag.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tag.add_theme_color_override("font_color", MUTED)
	tag.add_theme_font_size_override("font_size", 12)
	tag.set_anchors_preset(Control.PRESET_CENTER_RIGHT)
	tag.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	tag.offset_right = -12
	tag.offset_top = -9
	tag.offset_bottom = 9
	button.add_child(tag)


## Shows one page, and hides the list.
func _read(heading: String, text: String):
	_heading(heading, "")
	_build_tools([], "")
	for child in _list.get_children():
		_list.remove_child(child)
		child.queue_free()
	_list_scroll.visible = false
	# Links in the link colour, underlined (meta_underlined).
	_body.text = text.replace("[url=", "[color=#%s][url=" % LINK.to_html(false)).replace("[/url]", "[/url][/color]")
	_body_scroll.visible = true
	_body_scroll.scroll_vertical = 0


## Goes somewhere and remembers where from, so Back always means "where I was" - down the list as far as it was scrolled.
func _go_to(view: Callable):
	_scrolled_at[_trail.size()] = _list_scroll.scroll_vertical
	_trail.append(view)
	GameSounds.play(&"page")
	view.call()


func _go_back():
	if _trail.size() <= 1:
		closed.emit()
		return
	_trail.pop_back()
	_trail.back().call()
	var depth := _trail.size()
	if _scrolled_at.get(depth, 0) > 0:
		var scrolled: int = _scrolled_at[depth]
		# Once the list is laid out again.
		await get_tree().process_frame
		if is_instance_valid(_list_scroll) and _trail.size() == depth:
			_list_scroll.scroll_vertical = scrolled


func _button(text: String, on_press: Callable, remember: bool = true) -> Button:
	var button := Button.new()
	button.text = text
	button.alignment = HORIZONTAL_ALIGNMENT_LEFT if remember else HORIZONTAL_ALIGNMENT_CENTER
	button.custom_minimum_size = Vector2(0, 40)
	button.add_theme_font_size_override("font_size", 16)
	button.add_theme_color_override("font_color", INK)
	button.add_theme_color_override("font_hover_color", INK)
	button.add_theme_color_override("font_focus_color", INK)
	button.add_theme_stylebox_override("normal", _box(CARD))
	button.add_theme_stylebox_override("hover", _box(CARD_LIT))
	button.add_theme_stylebox_override("focus", _box(CARD_LIT, ACCENT))
	button.add_theme_stylebox_override("pressed", _box(CARD_LIT, ACCENT))
	# A page is one of these too, so going there has to be remembered the same
	# way going to a list is.
	if remember:
		button.pressed.connect(func(): _go_to(on_press))
	else:
		button.pressed.connect(on_press)
	return button


func _box(fill: Color, edge: Color = CARD_EDGE) -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = fill
	box.border_color = edge
	box.set_border_width_all(1)
	box.set_corner_radius_all(6)
	box.content_margin_left = 22
	box.content_margin_right = 14
	box.content_margin_top = 8
	box.content_margin_bottom = 8
	return box
