extends Node
## The glossary: every concept reachable, and the numbers on each page read off
## the game rather than typed in beside it.

var LOG_PATH := HarnessLog.path_for("glossary")
var _log: FileAccess
var _fail = 0

func log_line(t): _log.store_line(t); _log.flush()

func ok(condition: bool, label: String, detail: String = ""):
	if condition:
		log_line("  PASS  %s %s" % [label, detail])
	else:
		_fail += 1
		log_line("  FAIL  %s %s" % [label, detail])

func _ready():
	_log = FileAccess.open(LOG_PATH, FileAccess.WRITE)
	get_tree().create_timer(200.0).timeout.connect(func(): log_line("DID NOT FINISH"); get_tree().quit(2))
	await get_tree().process_frame
	await run_test()


## Every button currently offered, by its text.
func offered(panel) -> Array:
	var found := []
	for child in panel._list.get_children():
		if child is Button:
			found.append(child.text)
	return found


## Presses the button reading `text`.
func press(panel, text: String) -> bool:
	for child in panel._list.get_children():
		if child is Button and child.text == text:
			child.pressed.emit()
			return true
	return false


## The button reading `text`, or null.
func button_of(panel, text: String) -> Button:
	for child in panel._list.get_children():
		if child is Button and child.text == text:
			return child
	return null


## A Combat with no battle under it, purely to ask about the rules.
func combat_of(_panel) -> Combat:
	if _combat == null:
		_combat = Combat.new()
	return _combat
var _combat: Combat = null


func run_test():
	# What has been read is this machine's (GlossaryPanel.seen_path): a file of the suite's own, from nothing.
	GlossaryPanel.seen_path = "user://glossary_seen_suite.cfg"
	DirAccess.remove_absolute(ProjectSettings.globalize_path(GlossaryPanel.seen_path))
	for key in Campaign.flags.keys():
		if String(key).begins_with(Campaign.CODEX_PREFIX):
			Campaign.flags.erase(key)
	log_line("======== there is a way in from the title screen ========")
	var menu = load("res://scenes/main_menu.tscn").instantiate()
	get_tree().root.add_child(menu)
	await get_tree().process_frame
	var on_the_menu := []
	for child in menu._panels["root"].get_children():
		if child is VBoxContainer:
			for button in child.get_children():
				if button is Button:
					on_the_menu.append(button.text)
	ok("Glossary" in on_the_menu, "Glossary is one of the choices", "%s" % [on_the_menu])
	ok(menu._panels.has("glossary"), "and it has a panel of its own")
	log_line("")

	var panel = menu._panels["glossary"]
	panel.show_contents()
	await get_tree().process_frame

	log_line("======== the six things it explains ========")
	var contents = offered(panel)
	for wanted in ["Character intros", "Conditions", "Gates", "Skills", "Passive Skills", "Terms"]:
		ok(wanted in contents, "%s is offered" % wanted)
	log_line("")

	log_line("======== the cast ========")
	press(panel, "Character intros")
	await get_tree().process_frame
	var cast = offered(panel)
	for key in ["cyrus", "enfina", "prometheus", "alithia"]:
		var definition: CombatantDefinition = CombatantDatabase.combatants.get(key)
		ok(definition != null and definition.name in cast, "%s has an entry" % key, "%s" % [cast])
	ok("glossary_text" in CombatantDatabase.combatants["cyrus"],
		"and somewhere for you to write it")
	press(panel, CombatantDatabase.combatants["cyrus"].name)
	await get_tree().process_frame
	ok(panel._body_scroll.visible, "opening one shows a page")
	ok(panel._body.text != "", "with something on it", panel._body.text.substr(0, 48))
	panel._go_back()
	await get_tree().process_frame
	ok(not panel._body_scroll.visible and offered(panel).size() == 4,
		"and Back returns to the list", "%s" % [offered(panel)])
	panel._go_back()
	await get_tree().process_frame
	log_line("")

	log_line("======== a condition page carries its real numbers ========")
	press(panel, "Conditions")
	await get_tree().process_frame
	var listed = offered(panel)
	var every := []
	for condition in GlossaryPanel.conditions():
		every.append(condition.display_name)
		if not condition.display_name in listed:
			ok(false, "%s is missing from the list" % condition.display_name)
	ok(every.size() == listed.size(), "every condition has a button",
		"%d of %d" % [listed.size(), every.size()])
	ok(not listed.is_empty(), "and there is a list at all", "%d" % listed.size())

	# The list used to be read by scanning res://data/conditions/ for *.tres, which
	# is a folder that does not survive an export in that shape: the files are
	# converted to binary and renamed on the way into the pack, so the page was
	# blank in the build and perfect in the editor. What a skill points at comes
	# through the conversion intact, so that is what is asked now - and this is
	# the assertion that the folder is no longer what holds it up.
	var without_the_folder := []
	for condition in GlossaryPanel.conditions():
		# Caught off guard comes from an ambush, which Combat itself holds.
		var inflicted: bool = condition == Combat.SURPRISED
		# Or brought by somebody: a stagger, an aura, a boss's hazard, a bell.
		for brought in GlossaryPanel.conditions_from_combatants():
			if brought == condition:
				inflicted = true
		for source in [SkillDatabase.skills, ItemDatabase.items]:
			for key in source:
				for effect in source[key].effects:
					if effect != null and (effect.condition == condition or effect.trap_holds_with == condition or effect.zone_condition == condition):
						inflicted = true
					# Or once what it put on them has run its course (Beckoned's Off Guard, ConditionDefinition.on_arrival).
					if effect != null and effect.condition != null and effect.condition.on_arrival == condition:
						inflicted = true
					# Or once its element is raised (Element Up, ConditionDefinition.raised_form).
					if effect != null and effect.condition != null and effect.condition.raised_form == condition:
						inflicted = true
				# Or by a rank of a skill, in place of its effect's (SkillRank.condition).
				for rank in source[key].ranks:
					if rank != null and rank.condition == condition:
						inflicted = true
		if inflicted:
			without_the_folder.append(condition.display_name)
	ok(without_the_folder.size() == every.size(),
		"every condition is reachable without listing the folder",
		"%d of %d" % [without_the_folder.size(), every.size()])
	var windswept: ConditionDefinition = load("res://data/conditions/windswept.tres")
	press(panel, windswept.display_name)
	await get_tree().process_frame
	var page = panel._body.text
	ok("Lasts %d of" % windswept.duration in page, "its duration is on the page, as the turns it really lasts", "%d turns written" % windswept.duration)
	ok("%+d" % windswept.movement_change in page, "and what it does to movement",
		"%+d" % windswept.movement_change)
	ok("%d" % windswept.drift_tiles in page, "and how far the wind takes them")
	ok("subject to change" in page, "and says the numbers are only the defaults")
	panel._go_back()
	await get_tree().process_frame
	panel._go_back()
	await get_tree().process_frame
	log_line("")

	log_line("======== the elements, as one page ========")
	panel.open_subject("elements")
	await get_tree().process_frame
	var elements_page: String = panel._body.text
	ok(panel._body_scroll.visible and offered(panel).is_empty(), "Elements opens a page")
	for upgraded in ["Ionized", "Glaciated", "Buffeted", "Sealed", "Corroded"]:
		ok(elements_page.contains(">%s<" % upgraded) or elements_page.contains("]%s[" % upgraded), "%s is on it, with a link" % upgraded)
	ok(elements_page.contains("%d%% more damage" % roundi(Combat.SOAKED.damage_taken_of_change * 100.0)), "with the rules' own numbers")
	panel._go_back()
	await get_tree().process_frame
	log_line("")

	log_line("======== the gates, as one written page ========")
	press(panel, "Gates")
	await get_tree().process_frame
	ok(panel._body_scroll.visible, "Gates opens a page rather than a list")
	ok(offered(panel).is_empty(), "with no buttons to pick between", "%s" % [offered(panel)])
	var gates_page = panel._body.text
	for level in [1, 2, 3]:
		ok(Stats.gate_name(level).replace("Gates", "Gate") in gates_page
			or Stats.gate_name(level) in gates_page,
			"%s is named on it" % Stats.gate_name(level))
	var book = load("res://data/glossary/glossary_book.tres")
	ok(book.gates != "", "the text comes out of the book, where you can edit it")
	ok(gates_page == book.gates, "and is exactly what the book says")
	# The page claims a higher gate can pay for a lower skill. The game had
	# better agree.
	ok("higher level ones" in gates_page, "it says a higher gate can pay")
	var caster = {"spell_slots": [0, 0, 0, 1]}
	ok(combat_of(panel).slot_available_for(caster, 1) == 3,
		"and a level 3 gate really does pay for a level 1 skill",
		"%d" % combat_of(panel).slot_available_for(caster, 1))
	var spent_up = {"spell_slots": [0, 0, 0, 0]}
	ok(combat_of(panel).slot_available_for(spent_up, 1) == 0,
		"while nothing left pays for nothing")
	panel._go_back()
	await get_tree().process_frame
	log_line("")

	log_line("======== the skills ========")
	press(panel, "Skills")
	await get_tree().process_frame
	var skills = offered(panel)
	ok(skills.size() > 10, "the whole list is there", "%d skills" % skills.size())
	var carried := []
	for key in ItemDatabase.items:
		if ItemDatabase.items[key].name in skills:
			carried.append(key)
	ok(carried.is_empty(), "consumables are not filed as skills", "%s" % [carried])
	var wildfire: SkillDefinition = SkillDatabase.skills["wildfire"]
	if press(panel, wildfire.name):
		await get_tree().process_frame
		var text = panel._body.text
		ok(Stats.gate_name(wildfire.spell_slot_level) in text,
			"a spell says which gate it costs", Stats.gate_name(wildfire.spell_slot_level))
		ok("Reaches" in text, "and how far it goes")
		ok(wildfire.description == "Cast a large infernal explosion, capable of taking many enemies out at an instant.", "Wildfire uses the designer’s corrected description")
		ok(not "[url=condition:" in text and wildfire.description in text, "Wildfire has its current description and no direct Burn", text.substr(0, 400))
		ok("Who has it" in text and CombatantDatabase.combatants["prometheus"].name in text, "and says who has it")
		panel._go_back()
		await get_tree().process_frame
		ok(press(panel, SkillDatabase.skills.burner.name), "open Burner for a condition link")
		await get_tree().process_frame
		ok("[url=condition:" in panel._body.text, "Burner links to the condition it leaves")
		panel._go_back()
		await get_tree().process_frame
	ok(not "Mimicry" in skills, "a passive is not filed among the skills", "%s" % [skills])
	ok(not "Lightning Bolt" in skills, "nor anything set aside in data/skills/unused/")
	ok(not "Claw" in skills, "an enemy's own move waits until that enemy is studied")
	log_line("")

	log_line("======== the skills, narrowed and sorted ========")
	var search_box: LineEdit = panel._tools.get_node_or_null("Search")
	ok(search_box != null and panel._tools.get_node_or_null("Who") != null and panel._tools.get_node_or_null("Kind") != null
		and panel._tools.get_node_or_null("Gate") != null and panel._tools.get_node_or_null("Role") != null
		and panel._tools.get_node_or_null("Element") != null and panel._tools.get_node_or_null("Order") != null,
		"a search box and filters by who, kind, gate, role and element, and an order")
	if search_box != null:
		# The title menu lets go of a highlight as the mouse moves (FocusOnDemand); a box being typed in is not one.
		search_box.grab_focus()
		var moved := InputEventMouseMotion.new()
		moved.position = Vector2(400, 300)
		moved.relative = Vector2(8, 4)
		Input.parse_input_event(moved)
		await get_tree().process_frame
		await get_tree().process_frame
		ok(get_viewport().gui_get_focus_owner() == search_box, "the search box keeps the keyboard when the mouse moves",
			"%s" % [get_viewport().gui_get_focus_owner()])
		search_box.release_focus()
		search_box.text = "wild"
		search_box.text_changed.emit("wild")
		await get_tree().process_frame
		var found_wild: Array = offered(panel)
		ok(wildfire.name in found_wild and found_wild.size() < skills.size(), "searching narrows the list", "%s" % [found_wild])
		search_box.text = ""
		search_box.text_changed.emit("")
		await get_tree().process_frame
	var spells_only: Array = GlossaryPanel.filtered_skills(panel._skills, {"kind": "Spells"})
	ok(not spells_only.is_empty() and spells_only.all(func(entry): return Combat.is_spell(entry.skill)), "Spells: only spells",
		"%d" % spells_only.size())
	var his_first: Array = GlossaryPanel.filtered_skills(panel._skills, {"who": "prometheus", "gate": 1})
	ok(not his_first.is_empty() and his_first.all(func(entry): return entry.party.has("prometheus") and entry.skill.spell_slot_level == 1),
		"Prometheus's at the first gate: only those", "%s" % [his_first.map(func(entry): return entry.name)])
	var fire: Array = GlossaryPanel.filtered_skills(panel._skills, {"element": Damage.Type.FIRE})
	ok(not fire.is_empty() and fire.all(func(entry): return entry.skill.damage_type == Damage.Type.FIRE), "Fire: only fire")
	var healing: Array = GlossaryPanel.filtered_skills(panel._skills, {"role": "Healing"})
	ok(not healing.is_empty() and healing.all(func(entry): return CharacterSheet.roles_of(entry.skill).has("Healing")),
		"a role: only that role", "%d" % healing.size())
	# By who has it: each of the party, a shelf per gate, a heading per path.
	panel._filter.who = "enfina"
	panel._filter.grouped = true
	panel._refill.call()
	await get_tree().process_frame
	var headings := []
	for child in panel._list.get_children():
		if child is Label:
			headings.append(child.text)
	ok(CombatantDatabase.combatants["enfina"].name in headings and headings.any(func(heading): return heading.begins_with("Path: ")),
		"grouped: her name, then her paths", "%s" % [headings])
	var hers: Array = offered(panel)
	ok(not hers.is_empty() and hers.all(func(name): return panel._skills.any(func(entry): return entry.name == name and entry.party.has("enfina"))),
		"and only hers")
	panel._filter = {"who": "", "kind": "", "gate": 0, "role": "", "element": -1, "grouped": false}
	panel._go_back()
	await get_tree().process_frame
	log_line("")

	log_line("======== the terms ========")
	ok(book.terms.size() >= 15, "the book has its terms", "%d" % book.terms.size())
	ok(book.terms.has("Turn and Round") and book.terms.has("Character Resources"), "Turn and Round and Character Resources among them")
	press(panel, "Terms")
	await get_tree().process_frame
	var words: Array = book.terms.keys()
	words.sort_custom(func(a, b): return String(a).naturalnocasecmp_to(b) < 0)
	ok(offered(panel) == words, "each a button, A to Z", "%s" % [offered(panel)])
	press(panel, "Defense")
	await get_tree().process_frame
	ok("40 / (40 + Defense)" in panel._body.text, "Defense says how it soaks a blow", panel._body.text.substr(0, 120))
	ok(Stats.final_damage(100, 1.0, 40) == 50, "and the game agrees: 40 Defense halves a blow",
		"%d" % Stats.final_damage(100, 1.0, 40))
	panel._go_back()
	await get_tree().process_frame
	panel._go_back()
	await get_tree().process_frame
	log_line("")

	log_line("======== one search over everything ========")
	var everywhere: LineEdit = panel._tools.get_node_or_null("Search")
	ok(everywhere != null, "the contents have a search box")
	if everywhere != null:
		everywhere.text = "burn"
		everywhere.text_changed.emit("burn")
		await get_tree().process_frame
		var found_burn: Array = offered(panel)
		ok("Burn Through" in found_burn and found_burn.any(func(name): return name.begins_with("Burn") and name != "Burn Through"),
			"it finds a passive and a condition alike", "%s" % [found_burn])
		everywhere.text = ""
		everywhere.text_changed.emit("")
		await get_tree().process_frame
	log_line("")

	log_line("======== a page opened by name ========")
	ok(panel.open_subject("term:Defense") and panel._title.text == "Defense", "a term", panel._title.text)
	ok(panel.open_subject("skill:wildfire") and panel._title.text == wildfire.name, "a skill")
	ok(panel.open_subject("condition:" + windswept.resource_path) and panel._title.text == windswept.display_name, "a condition")
	ok(not panel.open_subject("skill:claw"), "but not a move not yet shown")
	ok(not panel.open_subject("nonsense:here"), "nor one that is nothing")
	ok(panel.open_subject("gates") and "Gate" in panel._title.text, "the gates", panel._title.text)
	panel.show_contents()
	await get_tree().process_frame
	log_line("")

	log_line("======== the passive skills ========")
	press(panel, "Passive Skills")
	await get_tree().process_frame
	var passives_listed = offered(panel)
	var every_passive = GlossaryPanel.passives()
	ok(not every_passive.is_empty(), "there are passives to list", "%d" % every_passive.size())
	# A passive in ranks is one entry (the designer, 2026-12-06), the paths' passives among them, and one only enemies have
	# waits for one of them to be studied.
	var families: Array = GlossaryPanel.passive_entries()
	ok(passives_listed.size() == families.size(), "every passive shown has a button, a passive in ranks one",
		"%d of %d" % [passives_listed.size(), families.size()])
	var unbowed: Array = families.filter(func(entry): return entry.name == "Unbowed")
	ok("Unbowed" in passives_listed and not "Unbowed II" in passives_listed and unbowed.size() == 1 and unbowed[0].ranks.size() == 6,
		"Unbowed is one entry, its six ranks under it (Choking Ash gone, 2026-12-07)", "%s" % [unbowed.map(func(entry): return entry.ranks.size())])
	var from_paths := []
	for key in SubclassDefinition.all():
		for passive in SubclassDefinition.all()[key].passives:
			if passive != null and not Combat.passive_family(passive) in passives_listed:
				from_paths.append(passive.name)
	ok(from_paths.is_empty(), "the paths' passives are there too", "missing %s" % [from_paths])
	# The same export trap as the conditions: reached through the characters
	# holding them, their paths, or the dream's blessings that nobody holds
	# (Rehearsal.BLESSINGS, 2026-11-19), not by listing a folder the build reshapes.
	var held := 0
	for passive in every_passive:
		if Rehearsal.BLESSINGS.has(passive):
			held += 1
			continue
		var found := false
		for key in CombatantDatabase.combatants:
			if CombatantDatabase.combatants[key].passives.has(passive):
				found = true
				break
		for key in SubclassDefinition.all():
			if SubclassDefinition.all()[key].passives.has(passive):
				found = true
		if found:
			held += 1
		else:
			log_line("  NOTE  held by nobody, so not shown: %s" % passive.name)
	ok(held >= every_passive.size() - 3, "every passive but a few set aside is reachable without listing the folder",
		"%d of %d" % [held, every_passive.size()])
	var mimicry: PassiveDefinition = CombatantDatabase.combatants["mimic"].passives[0]
	ok(not mimicry.name in passives_listed, "Mimicry, the Mimic's alone, waits until the Mimic is studied")
	ok(button_of(panel, passives_listed[0]) != null and button_of(panel, passives_listed[0]).get_node_or_null("NewMark") == null,
		"what was there the first time the glossary was opened is not new")
	Campaign.flags[Campaign.CODEX_PREFIX + "mimic"] = 1
	panel.show_contents()
	await get_tree().process_frame
	ok(button_of(panel, "Passive Skills").get_node_or_null("NewMark") != null, "studied: the contents mark Passive Skills as having something new")
	press(panel, "Passive Skills")
	await get_tree().process_frame
	passives_listed = offered(panel)
	ok(mimicry.name in passives_listed and button_of(panel, mimicry.name).get_node_or_null("NewMark") != null,
		"Mimicry is one of them, marked new", "%s" % [passives_listed])
	ok(press(panel, mimicry.name), "and can be opened")
	await get_tree().process_frame
	ok(not panel.open_subject("nonsense"), "(nothing opened by a subject that is nothing)")
	var passive_page = panel._body.text
	ok(passive_page.contains(mimicry.description), "its page says what it does, as written")
	ok(passive_page.contains(mimicry.describe_when()), "when it works", mimicry.describe_when())
	ok(passive_page.contains("without opening a gate"), "what its switches do, read off the passive itself")
	ok(passive_page.contains(CombatantDatabase.combatants["mimic"].name), "and who has it")
	log_line("")

	log_line("======== Back all the way out hands the menu back ========")
	var handed_back = [false]
	panel.closed.connect(func(): handed_back[0] = true)
	for i in 6:
		panel._go_back()
		await get_tree().process_frame
	ok(handed_back[0], "the glossary lets go when the reader runs out of Backs")
	log_line("")

	menu.queue_free()
	await get_tree().process_frame
	log_line("FAILURES: %d" % _fail)
	get_tree().quit(0 if _fail == 0 else 1)
