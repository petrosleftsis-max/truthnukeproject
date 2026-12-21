extends PanelContainer
class_name RestPanel
## The rest between a dungeon's fights (see DungeonDefinition): everyone back to
## full health, and what nobody used still in their bags - then on to the next
## stage.
##
## And, while the dungeon still has one to give, the offer to bring back gates
## spent - Prometheus's, in the demo - with a few points to spend: each casting
## costs its gate's price (World 1, Hermes 2, Pandora 3), and nothing can be
## brought back that was not spent. Only so many rests in a run may do it, and
## the offer says so, so the player knows it is now or a later rest - not both.
##
## A dungeon of short rests (DungeonDefinition.short_rests) gives back half of
## what was lost, and leaves the fallen down - each with a button to bring them
## back with Resuscitate, while somebody standing can cast it
## (Campaign.resuscitate_at_rest). Where the dungeon brings no gates back,
## somebody who meditates (Prometheus) is offered Meditate on the same rows
## instead (Campaign "Meditate").
##
## Whoever of the four has a quest of their own to bring up has a line here (QuestLog "Brought up at a rest"): the panel stands aside while
## they say it.
##
## And the party's bags (InventoryUI), to repack after the fight - who carries
## what, and what is on the baldric for the next one (the designer, 2026-10-25).
##
## Built in code, by ResultUI, once the battle and whatever is said after it are
## over. Campaign does the resting and the recovering; this only asks.

## Continue was pressed: on to the next stage.
signal continued
## Main Menu was pressed: out of the dungeon, to the title screen.
signal left_for_menu

const INK := Color("dce8f5")
const MUTED := Color("8296a9")
const GOLD := Color(1.0, 0.84, 0.35)

## Per gate, of whoever is being offered: how many castings to bring back.
var chosen: Array = []
## The same through the gates opened only outside a fight (Iris), by gate.
var chosen_outside: Array = []
## Whose gates are offered, or "".
var offered_to := ""
## Whether what is offered is their Meditate rather than the dungeon's recovery.
var meditating := false
## Shown at a rest spot on a map (RestSpot) rather than between a dungeon's fights: a short rest's words, Continue reads Done and
## only closes it, and there is no Main Menu or store (the proposals of 2026-11-19, "Rest and travel"). Set before it is added.
var on_a_map := false

var _talk_box: VBoxContainer = null
var _gate_box: VBoxContainer = null
var _party: Label = null
var _fallen_box: VBoxContainer = null
var _rows: Array = []
var _points: Label = null
var _recover: Button = null
var _continue: Button = null


func _ready():
	set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	grow_horizontal = Control.GROW_DIRECTION_BOTH
	grow_vertical = Control.GROW_DIRECTION_BOTH
	custom_minimum_size = Vector2(520, 0)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 14)
	add_child(column)
	var title := Label.new()
	title.theme_type_variation = &"HeaderLabel"
	title.add_theme_font_size_override("font_size", 34)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.text = "Rest"
	column.add_child(title)
	var rested := Label.new()
	rested.name = "Rested"
	rested.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	rested.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	rested.text = _rested_text()
	rested.tooltip_text = FieldGuide.rest_report
	rested.mouse_filter = Control.MOUSE_FILTER_STOP
	if FieldGuide.rest_report != "":
		FieldGuide.inspection_prompt(title, "Rest   ·   {inspect} for recovery")
		title.focus_mode = Control.FOCUS_ALL
		title.tooltip_text = FieldGuide.rest_report
		title.mouse_filter = Control.MOUSE_FILTER_STOP
	column.add_child(rested)
	_party = Label.new()
	_party.name = "Party"
	_party.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_party.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_party.add_theme_color_override("font_color", MUTED)
	_describe_party()
	column.add_child(_party)
	_talk_box = VBoxContainer.new()
	_talk_box.name = "SomethingToSay"
	_talk_box.add_theme_constant_override("separation", 8)
	column.add_child(_talk_box)
	_fallen_box = VBoxContainer.new()
	_fallen_box.name = "Fallen"
	_fallen_box.add_theme_constant_override("separation", 8)
	column.add_child(_fallen_box)
	_gate_box = VBoxContainer.new()
	_gate_box.name = "Gates"
	_gate_box.add_theme_constant_override("separation", 8)
	column.add_child(_gate_box)
	# The bags, to repack before the next fight.
	if on_a_map and not Campaign.enfina_trial.is_empty():
		var techniques = load("res://ui/technique_picker.gd")
		if techniques.at_rest():
			techniques.rest_button(column)
	var bags := Button.new()
	bags.name = "Inventory"
	bags.text = "Inventory"
	bags.pressed.connect(open_inventory)
	column.add_child(bags)
	# A store to visit between fights, when the dungeon has one.
	if not on_a_map and Campaign.dungeon != null and StoreDefinition.named(Campaign.dungeon.store) != null:
		var visit := Button.new()
		visit.name = "Store"
		visit.text = "Visit %s" % StoreDefinition.named(Campaign.dungeon.store).name
		visit.pressed.connect(visit_store)
		column.add_child(visit)
	_continue = Button.new()
	_continue.name = "Continue"
	_continue.text = "Done" if on_a_map else "Continue"
	_continue.pressed.connect(func(): continued.emit())
	column.add_child(_continue)
	# Out of the run - the victory screen's Main Menu, which the rest stands in
	# for between a dungeon's fights. Not at a rest spot on a map.
	if not on_a_map:
		var leave := Button.new()
		leave.name = "MainMenu"
		leave.text = "Main menu"
		leave.pressed.connect(func(): left_for_menu.emit())
		column.add_child(leave)
	_offer_talks()
	_offer_resuscitate()
	_offer_gates()
	FocusOnDemand.attach(self, _first_button())


## --- Something to say ---


## A line for everybody with a quest of their own to bring up now.
func _offer_talks():
	for child in _talk_box.get_children():
		_talk_box.remove_child(child)
		child.queue_free()
	var keys := Campaign.quests.said_at_a_rest()
	_talk_box.visible = not keys.is_empty()
	for key in keys:
		var button := Button.new()
		button.name = "HearOut_%s" % key
		button.text = Campaign.quests.rest_line(key)
		button.add_theme_color_override("font_color", Color("f0d9a8"))
		button.pressed.connect(hear_out.bind(key))
		_talk_box.add_child(button)


## Has the quest `key` brought up, the panel out of sight until it has been.
func hear_out(key: String):
	if Campaign.quests.hear_out(key, _heard_out):
		visible = false


func _heard_out():
	visible = true
	_describe_party()
	_offer_talks()
	if Pad.using_pad:
		_first_button().grab_focus.call_deferred()


## What the rest gave: a full one's, or a short one's.
func _rested_text() -> String:
	if FieldGuide.rest_report != "":
		return FieldGuide.rest_report
	if on_a_map or (Campaign.dungeon != null and Campaign.dungeon.short_rests):
		return "A short rest: everybody standing gets back %d%% of what they lost. Nobody fallen gets up by themselves, and no gates come back. Whatever was not used, they still carry." % roundi(Campaign.SHORT_REST_MENDS * 100.0)
	return "Everyone is back to full health. Whatever was not used, they still carry."


func _describe_party():
	var described := _party_on_a_map() if on_a_map else Campaign.describe_party()
	_party.text = "Party: " + described if described != "" else ""


## On a map somebody may not have been fielded yet, and Campaign.describe_party names only those who have: so everybody in the
## party, with what they were last fielded with, else whole.
func _party_on_a_map() -> String:
	var parts := []
	for key in Campaign.party_order:
		var stored: Dictionary = Campaign.party_state.get(key, {})
		if not stored.get("alive", true):
			parts.append("%s (dead)" % Campaign.display_name_of(key))
			continue
		var most: int = stored.get("max_hp", Campaign._full_health(key))
		parts.append("%s %d/%d" % [Campaign.display_name_of(key), stored.get("hp", most), most])
	return ", ".join(parts)


## --- Resuscitate ---

## Everybody fallen, each with a button to bring them back, while somebody
## standing can cast Resuscitate.
func _offer_resuscitate():
	for child in _fallen_box.get_children():
		child.queue_free()
	var fallen: Array = Campaign.party_order.filter(func(key): return Campaign.party_state.has(key) and not Campaign.party_state[key].get("alive", true))
	if fallen.is_empty():
		return
	var caster := Campaign.resuscitator()
	var heading := Label.new()
	heading.name = "FallenHeading"
	heading.text = "The fallen"
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	heading.add_theme_color_override("font_color", GOLD)
	heading.add_theme_font_size_override("font_size", 20)
	_fallen_box.add_child(heading)
	var terms := Label.new()
	terms.name = "FallenTerms"
	terms.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	terms.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var revive := Campaign.resuscitate_revive()
	if caster == "" or revive == null:
		terms.text = "Nobody standing can cast Resuscitate: they stay down."
	else:
		terms.text = "%s can bring one back with Resuscitate, for a casting through %s (gates: %s). Up with %d%% of their health and rested like everybody else - and %d%% weaker until a long rest." % [
			Campaign.display_name_of(caster), Stats.short_gate_name(Campaign.rest_gate_for(caster)), _gates_now(caster),
			roundi(revive.revive_health * 100.0), roundi(revive.revive_weakening * 100.0)]
	_fallen_box.add_child(terms)
	for key in fallen:
		var button := Button.new()
		button.name = "Resuscitate_%s" % key
		button.text = "Resuscitate %s" % Campaign.display_name_of(key)
		button.disabled = caster == ""
		button.pressed.connect(resuscitate.bind(key))
		_fallen_box.add_child(button)


## Brings `key` back, if somebody can.
func resuscitate(key: String) -> bool:
	var caster := Campaign.resuscitator()
	if caster == "" or not Campaign.resuscitate_at_rest(caster, key):
		return false
	_describe_party()
	_offer_resuscitate()
	if offered_to == caster:
		_offer_gates()
	# The button pressed has gone; the keyboard goes on to Continue.
	if get_viewport().gui_get_focus_owner() != null or Pad.using_pad:
		_continue.grab_focus.call_deferred()
	return true


## Whose gates there are to offer, if anybody's.
func _offer_gates():
	offered_to = ""
	meditating = false
	for key in Campaign.dungeon.gate_recovery_for if Campaign.dungeon != null else []:
		if Campaign.can_recover_gates(key):
			offered_to = key
			break
	if offered_to == "":
		for key in Campaign.party_order:
			if Campaign.can_meditate(key):
				offered_to = key
				meditating = true
				break
	for child in _gate_box.get_children():
		child.queue_free()
	_rows.clear()
	if offered_to == "":
		return
	var who := Campaign.display_name_of(offered_to)
	var question := Label.new()
	question.name = "Question"
	question.text = ("Meditate? %s can bring back gates spent." if meditating else "Recover %s's gates?") % who
	question.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	question.add_theme_color_override("font_color", GOLD)
	question.add_theme_font_size_override("font_size", 20)
	_gate_box.add_child(question)
	var terms := Label.new()
	terms.name = "Terms"
	terms.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	terms.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	terms.text = "%d point%s to spend: %s. %s" % [_points_to_spend(), "" if _points_to_spend() == 1 else "s", _prices(), _how_often()]
	_gate_box.add_child(terms)
	var left := Campaign.gates_left(offered_to)
	var most := Campaign.gates_most(offered_to)
	chosen = []
	chosen.resize(most.size())
	chosen.fill(0)
	for gate in range(1, most.size()):
		if _cost(gate) <= 0 or most[gate] <= 0:
			continue
		_add_row(gate, false, _cost(gate), left[gate], most[gate])
	# Iris and the like, at the price of the gate each matches - the dungeon's
	# recovery only; a long rest brings them back from Meditate's.
	var outside_left := Campaign.outside_gates_left(offered_to)
	var outside_most: Array = Campaign.outside_gates_most(offered_to) if not meditating else []
	chosen_outside = []
	chosen_outside.resize(outside_most.size())
	chosen_outside.fill(0)
	for gate in range(1, outside_most.size()):
		if Campaign.outside_gate_cost(gate) <= 0 or outside_most[gate] <= 0:
			continue
		_add_row(gate, true, Campaign.outside_gate_cost(gate), outside_left[gate], outside_most[gate])
	_points = Label.new()
	_points.name = "Points"
	_points.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_gate_box.add_child(_points)
	_recover = Button.new()
	_recover.name = "Recover"
	_recover.text = "Meditate" if meditating else "Recover gates"
	_recover.pressed.connect(recover)
	_gate_box.add_child(_recover)
	_refresh()


## A row of - and + for one gate: a ladder gate, or one opened only outside a
## fight (`outside`).
func _add_row(gate: int, outside: bool, cost: int, left: int, most: int):
	var row := HBoxContainer.new()
	row.name = ("Outside%d" if outside else "Gate%d") % gate
	row.add_theme_constant_override("separation", 10)
	var label := Label.new()
	label.custom_minimum_size = Vector2(230, 0)
	label.add_theme_color_override("font_color", Stats.outside_gate_colour(gate) if outside else Stats.gate_colour(gate))
	row.add_child(label)
	var price := Label.new()
	price.custom_minimum_size = Vector2(110, 0)
	price.add_theme_color_override("font_color", MUTED)
	price.text = "%d point%s each" % [cost, "" if cost == 1 else "s"]
	row.add_child(price)
	var less := Button.new()
	less.name = "Less"
	less.text = "-"
	less.custom_minimum_size = Vector2(36, 0)
	less.pressed.connect(change.bind(gate, -1, outside))
	row.add_child(less)
	var count := Label.new()
	count.custom_minimum_size = Vector2(28, 0)
	count.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	row.add_child(count)
	var more := Button.new()
	more.name = "More"
	more.text = "+"
	more.custom_minimum_size = Vector2(36, 0)
	more.pressed.connect(change.bind(gate, 1, outside))
	row.add_child(more)
	_gate_box.add_child(row)
	_rows.append({"gate": gate, "outside": outside, "cost": cost, "label": label, "count": count,
		"less": less, "more": more, "left": left, "most": most})


## What one casting through `gate` costs to bring back, in what is offered - 0
## for a gate not offered.
func _cost(gate: int) -> int:
	if meditating:
		return Campaign.meditation_cost(offered_to, gate)
	return Campaign.dungeon.gate_cost(gate) if Campaign.dungeon != null else 0


## What is offered has to spend.
func _points_to_spend() -> int:
	if meditating:
		return Campaign.meditation_points(offered_to)
	return Campaign.dungeon.gate_recovery_points if Campaign.dungeon != null else 0


## "World 1, Hermes 2, Pandora 3" - what each gate's casting costs.
func _prices() -> String:
	var each: Array = []
	for gate in range(1, Stats.GATE_NAMES.size()):
		if _cost(gate) > 0:
			each.append("%s costs %d" % [Stats.short_gate_name(gate), _cost(gate)])
	var outside_most: Array = Campaign.outside_gates_most(offered_to) if offered_to != "" and not meditating else []
	for gate in range(1, outside_most.size()):
		if outside_most[gate] > 0 and Campaign.outside_gate_cost(gate) > 0:
			each.append("%s costs %d" % [Stats.short_outside_gate_name(gate), Campaign.outside_gate_cost(gate)])
	return ", ".join(each)


## What the offer is worth keeping for: how many rests in the run may use it.
func _how_often() -> String:
	if meditating:
		return "Once until the next long rest - this rest, or a later short one."
	var dungeon: DungeonDefinition = Campaign.dungeon
	if dungeon.gate_recoveries == 1:
		return "This can be done at only one rest in the whole dungeon - this one, or a later one."
	return "This can be done at %d rests in the dungeon, and %d %s left." % [
		dungeon.gate_recoveries, Campaign.gate_recoveries_left, "is" if Campaign.gate_recoveries_left == 1 else "are"]


## What is chosen costs, against what there is to spend.
func points_left() -> int:
	return _points_to_spend() - _chosen_cost()


## What is chosen costs.
func _chosen_cost() -> int:
	if not meditating:
		return Campaign.gate_recovery_cost(chosen, chosen_outside)
	var cost := 0
	for gate in chosen.size():
		cost += chosen[gate] * _cost(gate)
	return cost


## One more - or one less - casting through `gate` (one opened only outside a
## fight, if `outside`), if it is affordable and was spent in the first place.
func change(gate: int, by: int, outside: bool = false):
	var counts: Array = chosen_outside if outside else chosen
	if offered_to == "" or gate >= counts.size():
		return
	var row = _row_for(gate, outside)
	if row == null:
		return
	var wanted: int = counts[gate] + by
	if wanted < 0 or row.left + wanted > row.most:
		return
	if by > 0 and row.cost * by > points_left():
		return
	counts[gate] = wanted
	_refresh()


## Brings back what is chosen, if anything is.
func recover() -> bool:
	if offered_to == "":
		return false
	if not (Campaign.meditate(offered_to, chosen) if meditating else Campaign.recover_gates(offered_to, chosen, chosen_outside)):
		return false
	var who := Campaign.display_name_of(offered_to)
	for child in _gate_box.get_children():
		child.queue_free()
	_rows.clear()
	var done := Label.new()
	done.name = "Recovered"
	done.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	done.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	done.add_theme_color_override("font_color", GOLD)
	done.text = "%s's gates: %s." % [who, _gates_now(offered_to)]
	_gate_box.add_child(done)
	offered_to = ""
	# The button pressed has gone with the rest of the offer; the keyboard, if
	# it was being used, goes on to Continue rather than nowhere.
	if get_viewport().gui_get_focus_owner() != null or Pad.using_pad:
		_continue.grab_focus.call_deferred()
	return true


func _gates_now(key: String) -> String:
	var left := Campaign.gates_left(key)
	var most := Campaign.gates_most(key)
	var each: Array = []
	for gate in range(1, most.size()):
		if most[gate] > 0:
			each.append("%s %d/%d" % [Stats.short_gate_name(gate), left[gate], most[gate]])
	var outside_left := Campaign.outside_gates_left(key)
	var outside_most := Campaign.outside_gates_most(key)
	for gate in range(1, outside_most.size()):
		if outside_most[gate] > 0:
			each.append("%s %d/%d" % [Stats.short_outside_gate_name(gate), outside_left[gate], outside_most[gate]])
	return ", ".join(each)


func _refresh():
	var spare := points_left()
	for row in _rows:
		var gate: int = row.gate
		var counts: Array = chosen_outside if row.outside else chosen
		var called := Stats.outside_gate_name(gate) if row.outside else Stats.gate_name(gate)
		row.label.text = "%s   %d / %d" % [called, row.left + counts[gate], row.most]
		row.count.text = str(counts[gate])
		var available := []
		for spell in Campaign.learnable_spells(offered_to):
			var skill: SkillDefinition = SkillDatabase.skills.get(spell)
			if not skill or not Campaign.is_prepared(offered_to, spell) or not Campaign.knows_spell(offered_to, spell) or CharacterSheet.comes_in(skill) > Campaign.party_level:
				continue
			if (row.outside and OutsideMoves.iris_gate_for(skill) == gate) or (not row.outside and skill.spell_slot_level > 0 and skill.spell_slot_level <= gate):
				available.append(skill.name)
		row.label.mouse_filter = Control.MOUSE_FILTER_STOP
		row.label.tooltip_text = "%s   %d → %d\n%s" % [called, row.left, row.left + counts[gate], ", ".join(available)]
		row.more.tooltip_text = row.label.tooltip_text
		row.less.disabled = counts[gate] <= 0
		row.more.disabled = row.cost > spare or row.left + counts[gate] >= row.most
	if _points != null:
		_points.text = "Points left: %d of %d" % [spare, _points_to_spend()]
	if _recover != null:
		_recover.disabled = _chosen_cost() <= 0


func _row_for(gate: int, outside: bool = false):
	for row in _rows:
		if row.gate == gate and row.outside == outside:
			return row
	return null


func _first_button() -> Control:
	for child in _talk_box.get_children() + _fallen_box.get_children():
		if child is Button and not child.disabled:
			return child
	for row in _rows:
		if not row.more.disabled:
			return row.more
	return _continue


## --- The bags ---

## The party's bags, open over the rest, or null.
var inventory_screen: InventoryUI = null


## Opens the bags in place of the rest; closing them comes back here.
func open_inventory():
	if inventory_screen != null:
		return
	inventory_screen = InventoryUI.new()
	inventory_screen.process_mode = Node.PROCESS_MODE_ALWAYS
	get_parent().add_child(inventory_screen)
	inventory_screen.closed.connect(_leave_inventory)
	inventory_screen.open()
	visible = false


## The inventory key opens the bags here too, as it does walking about.
func _unhandled_input(event):
	if visible and inventory_screen == null and store_screen == null and event.is_action_pressed(&"inventory"):
		get_viewport().set_input_as_handled()
		open_inventory()


func _leave_inventory():
	inventory_screen.queue_free()
	inventory_screen = null
	visible = true
	_describe_party()
	var bags := find_child("Inventory", true, false) as Button
	if bags != null and (get_viewport().gui_get_focus_owner() != null or Pad.using_pad):
		bags.grab_focus.call_deferred()


## --- The store ---

## The dungeon's store, open over the rest, or null.
var store_screen: StoreScreen = null


## Opens the dungeon's store in place of the rest; leaving it comes back here.
func visit_store():
	if store_screen != null:
		return
	store_screen = StoreScreen.new()
	store_screen.process_mode = Node.PROCESS_MODE_ALWAYS
	get_parent().add_child(store_screen)
	store_screen.open_on(Campaign.dungeon.store)
	store_screen.closed.connect(_leave_store)
	visible = false


func _leave_store():
	store_screen.queue_free()
	store_screen = null
	visible = true
