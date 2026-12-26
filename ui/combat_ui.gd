extends Control

signal turn_ended()
## Emitted when the player is done arranging the party and wants to fight.
signal deployment_finished()

@export var combat: Combat
@export var controller: CController

@export_group("Put Away For Now")
## The day and the time, by the top of the screen, in a fight and on a map (ClockFace). Off for now (the designer, 2026-12-10: "we might
## choose to reveal it at another point"); tick it on the UI node of ui/ui.tscn and it is back. The clock goes on either way.
@export var shows_the_clock := false
@export_group("")

const TQIcon = preload("res://ui/tq_icon.tscn")
const StatusIcon = preload("res://ui/status_icon.tscn")
const FloorBar = preload("res://ui/floor_bar.gd")

## True while this HUD is being used for exploration rather than a battle.
var exploration_mode := false

## Which list the action panel is showing. Three of them now: the two action
## slots, plus everything that costs a spell slot. Spells are a panel of their
## own rather than part of the main list because they are read against a
## resource - you pick one knowing what it will cost, not just what it does.
enum SkillPanel { MAIN, SECONDARY, ITEMS, TALK }

## Reset to MAIN whenever the turn passes to someone new, so a turn always
## starts on the panel you'd expect.
var showing_panel := SkillPanel.MAIN

## Whether the panel is showing what the current tab casts rather than what it
## swings. Orthogonal to the tab: Main and Spells together are the spells cast
## from the main action, Secondary and Spells the ones cast from the secondary.
##
## It used to be a fourth tab, which meant a list mixing both action slots and
## no way to ask "what can I cast with my secondary". Reset with the panel when
## the turn passes on.
var showing_spells := false

## Kept for anything still asking the old question. A spell is spent from the
## main slot unless it is also marked secondary, so "is this the secondary
## panel" is no longer the same question as "which slot will this spend".
var showing_secondary: bool:
	get: return showing_panel == SkillPanel.SECONDARY

## The node name of each panel's button, in enum order.
const PANEL_TABS := {
	SkillPanel.MAIN: "MainTab",
	SkillPanel.SECONDARY: "SecondaryTab",
	SkillPanel.ITEMS: "ItemsTab",
	# Intimidate, Persuade, Deceive - made at runtime from the Items tab
	# (_build_talk_tab), and shown only when one of them can be used.
	SkillPanel.TALK: "TalkTab",
}

## The tab you are on, so it reads as selected rather than as another thing to
## press. Matching ui/blue_theme.tres.
const TAB_ON := Color("dce8f5")
const TAB_OFF := Color("8296a9")


## Whether the player has tucked the combat log out of the way. Kept for the
## whole battle rather than reset per turn: having to hide it again every time
## somebody else acted would be worse than not being able to hide it at all.
var _log_minimised := false

## The party member whose side of the HUD is on show instead of the one acting,
## after their portrait was clicked. Empty when the HUD shows whoever is acting.
## See view_combatant.
var _viewing: Dictionary = {}

## How the party portraits not being looked at are drawn while one is.
const PORTRAIT_ASIDE := Color(0.62, 0.62, 0.62)


func _ready():
	if shows_the_clock:
		_put_up_the_clock()
	_build_talk_tab()
	for panel in PANEL_TABS:
		var tab := _tab(panel)
		if tab != null:
			tab.pressed.connect(set_skill_panel.bind(panel))
	var spells := _spells_toggle()
	if spells != null:
		spells.pressed.connect(toggle_spells)
		# On the same line as the tabs it belongs with.
		spells.offset_top = $Actions/SkillPanelTabs.offset_top
		spells.offset_bottom = $Actions/SkillPanelTabs.offset_bottom
		# Amplify, beside it: the Demolitionist's (Combat.settle_amplify).
		amplify_toggle = Button.new()
		amplify_toggle.name = "AmplifyToggle"
		amplify_toggle.visible = false
		amplify_toggle.focus_mode = Control.FOCUS_NONE
		amplify_toggle.pressed.connect(cycle_amplify)
		spells.get_parent().add_child(amplify_toggle)
		amplify_toggle.position = spells.position + Vector2(spells.size.x + 8, 0)
	var toggle = $Actions.get_node_or_null("LogToggle")
	if toggle != null:
		toggle.pressed.connect(toggle_log)
		_keep_the_log_clear_of(toggle)
	_apply_log_state()
	_build_undo_button()
	_build_ready_button()
	_build_prone_button()
	_build_flight_button()
	_build_turn_block()
	_style_turn_buttons()
	_pips = ActionPips.new()
	$Actions.add_child(_pips)
	_pips.position = PIPS_AT
	_pips.visible = false
	# Before the grid's buttons are hung with marks: the shelves copy a clean one.
	_build_shelves()
	_build_hotkey_marks()
	_unit_card = UnitCard.new()
	add_child(_unit_card)
	_turn_banner = TurnBanner.new()
	add_child(_turn_banner)
	_boss_bars = BossBars.new()
	add_child(_boss_bars)
	if combat != null:
		combat.metric.connect(_show_metric)
	# Last, so it is over everything else.
	_boss_banner = BossBanner.new()
	add_child(_boss_banner)
	_build_danger_legend()
	_set_up_turn_queue()
	# What anybody may click on somebody else's turn, since it only looks (Coop).
	for open in [$Status, $TurnQueue, $Actions/SkillPanelTabs, $Actions/SpellsToggle, $Actions/LogToggle, $Actions/Information]:
		open.add_to_group(Coop.OPEN_TO_ALL)
	# The label says what the number is, rather than leaving a lone "4" to
	# be worked out.
	$Actions/Movement.offset_left = MOVE_LABEL_LEFT
	$Actions/EndTurnButton.tooltip_text = keys_hint()
	Pad.changed.connect(_on_device_changed)
	# Things that happen to the party rather than in a fight - an item changing
	# hands, somebody joining or leaving - are announced by Campaign, which is
	# the one thing on screen in a battle and on a map alike.
	if not Campaign.announced.is_connected(update_information):
		Campaign.announced.connect(update_information)
	add_to_group(&"ui_scaled")
	if not is_equal_approx(GameSettings.ui_scale(), 1.0):
		apply_ui_scale()


## --- The buttons for a turn, in one block ---
##
## Ready, Go Prone, Undo Move and End Turn were four buttons on their own beside the action panel (the designer's pick of 2026-11-07).
## A panel behind them makes them one thing. The action grid shows only as many slots as are full; more than it holds go on a shelf
## that scrolls, as before.

var _turn_block: Panel = null


func _build_turn_block():
	var end_turn: Button = $Actions/EndTurnButton
	_turn_block = Panel.new()
	_turn_block.name = "TurnBlock"
	# A click on it between the buttons is a click on the panel, not on the board under it (the designer, 2026-11-21: "it doesnt
	# ignore the map and there are times i click through and a character moves").
	_turn_block.mouse_filter = Control.MOUSE_FILTER_STOP
	var style := get_theme_stylebox("panel", "PanelContainer")
	if style != null:
		_turn_block.add_theme_stylebox_override("panel", style)
	var top: float = _prone_button.position.y - 8.0
	_turn_block.position = Vector2(end_turn.position.x - 8.0, top)
	_turn_block.size = Vector2(end_turn.size.x + 16.0, end_turn.position.y + end_turn.size.y + 8.0 - top)
	$Actions.add_child(_turn_block)
	$Actions.move_child(_turn_block, 0)


## --- What is round the turn queue ---
##
## "Round 3" over it, since each round starts at its top, and hovering a figure lights their face as hovering a face lights the figure
## (the designer's pick of 2026-11-07).

var _round_mark: Label = null
var _lit_face_id := -1


func _refresh_round_mark():
	if _round_mark == null:
		_round_mark = Label.new()
		_round_mark.name = "RoundMark"
		_round_mark.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_round_mark.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_round_mark.add_theme_font_size_override("font_size", 11)
		_round_mark.add_theme_color_override("font_color", Color("b8c6d6"))
		add_child(_round_mark)
	var box: Control = $TurnQueue
	_round_mark.visible = combat != null and not exploration_mode and not _deployment_mode and not ui_hidden and box.visible and combat.round_number > 0
	if _round_mark.visible:
		_round_mark.text = "Round %d" % combat.round_number
		_round_mark.size = Vector2(box.size.x * box.scale.x, 14.0)
		_round_mark.position = box.position - Vector2(0.0, 15.0)


## Lights the face of `comb`, or none with an empty one, for the pointer being on them on the map (CController._note_hover).
func light_face_of(comb: Dictionary):
	var id: int = comb.get("id", -1) if not comb.is_empty() else -1
	if id == _lit_face_id:
		return
	_lit_face_id = id
	for face in $TurnQueue/Queue.get_children():
		if face.has_method("set_hovered"):
			face.set_hovered(id >= 0 and face.get_meta("combatant_id", -2) == id)


## --- The moves panel on a map ---
##
## Most walking needs none of it, so it stays out of the way until the pointer is at the bottom of the screen, or the key says
## (`moves_panel`; the designer's pick of 2026-11-07). A pad has no pointer to bring it up with, so while one is in use it stays.
## Headless it is simply there, for what tests press on it.

const MOVES_COMES_UP_BELOW := 0.68
const MOVES_FADE_RATE := 6.0
var moves_held_up := false
var _moves_hint: Label = null


func _tuck_moves_panel(delta: float):
	var panel = outside_moves
	if panel == null or not is_instance_valid(panel) or ui_hidden or not LightView.shown():
		return
	var wanted: bool = moves_held_up or Pad.using_pad or panel.readying or moves_panel_wanted_here(Pad.screen_point().y)
	panel.modulate.a = move_toward(panel.modulate.a, 1.0 if wanted else 0.0, delta * MOVES_FADE_RATE)
	panel.visible = panel.modulate.a > 0.01
	if _moves_hint == null:
		_moves_hint = Label.new()
		_moves_hint.name = "MovesHint"
		_moves_hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_moves_hint.add_theme_font_size_override("font_size", 13)
		_moves_hint.add_theme_color_override("font_color", Color("b8c6d6"))
		$Actions.add_child(_moves_hint)
		_moves_hint.position = OUTSIDE_MOVES_AT + Vector2(4.0, 130.0)
	_moves_hint.visible = not panel.visible
	_moves_hint.text = Pad.hint("Moves", &"moves_panel")


## Whether the pointer is low enough on the screen to bring the panel up.
func moves_panel_wanted_here(pointer_y: float) -> bool:
	return pointer_y > get_viewport_rect().size.y * MOVES_COMES_UP_BELOW


## --- The size of it all ---
##
## GameSettings.ui_scale, from the Options of the title screen and the pause menu: the HUD of a fight and of a map, bigger or smaller,
## for a big screen, a small one or a pad from a sofa. Each part keeps to its own corner, and at the biggest the log gets narrower
## to fit beside the action bar. Conversations and menus keep their size.

var _ui_scale := 1.0
var _ui_defaults := {}
var _clock_face: Control = null
const SCREEN_MARGIN := 8.0


func apply_ui_scale():
	var scale_now: float = GameSettings.ui_scale()
	_ui_scale = scale_now
	var actions: Control = $Actions
	var status: Control = $Status
	var log_panel: Control = actions.get_node_or_null("Information")
	var toggle: Control = actions.get_node_or_null("LogToggle")
	if _ui_defaults.is_empty():
		_ui_defaults = {"actions": actions.position, "status": status.position,
			"log": [log_panel.offset_left, log_panel.offset_right], "toggle": [toggle.offset_left, toggle.offset_right]}
		status.minimum_size_changed.connect(_seat_status)
	actions.scale = Vector2(scale_now, scale_now)
	status.scale = Vector2(scale_now, scale_now)
	if is_equal_approx(scale_now, 1.0):
		actions.position = _ui_defaults.actions
		status.position = _ui_defaults.status
		log_panel.offset_left = _ui_defaults.log[0]
		log_panel.offset_right = _ui_defaults.log[1]
		toggle.offset_left = _ui_defaults.toggle[0]
		toggle.offset_right = _ui_defaults.toggle[1]
	else:
		var screen := get_viewport_rect().size
		var left_edge: float = status.position.x + status.size.x * scale_now + 10.0
		actions.position = Vector2(left_edge - MOVE_LABEL_LEFT * scale_now, screen.y - 10.0 - 191.0 * scale_now)
		var right: float = (screen.x - SCREEN_MARGIN - actions.position.x) / scale_now
		log_panel.offset_right = right
		log_panel.offset_left = maxf(right - (_ui_defaults.log[1] - _ui_defaults.log[0]), 540.0)
		toggle.offset_right = right - 5.0
		toggle.offset_left = right - 31.0
		_seat_status()
	if _clock_face != null:
		_clock_face.pivot_offset = Vector2(ClockFace.SIZE.x / 2.0, 0.0)
		_clock_face.scale = Vector2(scale_now, scale_now)
	if _hit_preview != null:
		_hit_preview.scale = Vector2(scale_now, scale_now)
	if _unit_card != null:
		_unit_card.scale = Vector2(scale_now, scale_now)
	_fit_turn_queue()


func _seat_status():
	if is_equal_approx(_ui_scale, 1.0):
		return
	var status: Control = $Status
	status.position.y = get_viewport_rect().size.y - SCREEN_MARGIN - status.get_combined_minimum_size().y * _ui_scale


## --- Taking a walk back ---
##
## A button over End Turn, and Backspace, walk the player acting back to where
## their turn began - see CController.can_undo_move for when that is allowed.
## Only there once they have walked; greyed out, saying why, once something on
## the way has made it too late.

const UNDO_TIP := "Walk back to where this turn began - or to just after the last skill, item or reaction - with the speed you had there."
const UNDO_TOO_LATE := "Can only undo movement until the last time an action was used, or somebody's state changed."

var _undo_button: Button = null


func _build_undo_button():
	var end_turn = $Actions/EndTurnButton
	# End Turn's own look, without its wiring: copied with no signals.
	_undo_button = end_turn.duplicate(0)
	_undo_button.name = "UndoMoveButton"
	_undo_button.text = "Undo Move"
	_undo_button.tooltip_text = Pad.hint(UNDO_TIP, &"undo_move")
	_undo_button.visible = false
	$Actions.add_child(_undo_button)
	_undo_button.position = end_turn.position - Vector2(0, end_turn.size.y + 5)
	_undo_button.pressed.connect(_on_undo_pressed)


## --- Lying down (Combat "Prone") ---
##
## A button over Ready, and Ctrl: the one acting lies down, for nothing, or gets up,
## for half their movement. Undo Move takes either back.

const PRONE_TIP := "It costs no speed to go Prone, but half your total speed to get back up."
const GET_UP_TIP := "Get up, for %d of your speed, and walk again"

var _prone_button: Button = null


func _build_prone_button():
	var end_turn = $Actions/EndTurnButton
	_prone_button = end_turn.duplicate(0)
	_prone_button.name = "ProneButton"
	_prone_button.text = "Go Prone"
	_prone_button.visible = false
	$Actions.add_child(_prone_button)
	_prone_button.position = end_turn.position - Vector2(0, (end_turn.size.y + 5) * 3)
	_prone_button.pressed.connect(_on_prone_pressed)


const LAND_TIP := "It costs no speed to start walking or flying."
const TAKE_OFF_TIP := LAND_TIP

var _flight_button: Button = null


## Land or Take Off, for a flier (Combat "Weather"; the designer, 2026-11-07: "allow fliers now to walk with no movement cost on
## the switching"), over Go Prone.
func _build_flight_button():
	var end_turn = $Actions/EndTurnButton
	_flight_button = end_turn.duplicate(0)
	_flight_button.name = "FlightButton"
	_flight_button.text = "Land"
	_flight_button.visible = false
	$Actions.add_child(_flight_button)
	_flight_button.position = end_turn.position - Vector2(0, (end_turn.size.y + 5) * 4)
	_flight_button.pressed.connect(func():
		close_pad_panel()
		if controller != null and controller.has_method("toggle_flight"):
			controller.toggle_flight())


func _refresh_flight():
	if _flight_button == null:
		return
	var comb: Dictionary = combat.get_current_combatant() if combat != null else {}
	var can_show: bool = combat != null and controller != null and not exploration_mode and not _deployment_mode \
		and not is_viewing_other() and not comb.is_empty() and combat.plays_for_party(comb) and controller.player_turn \
		and not controller.is_skill_selected() and (not Coop.on() or Coop.is_local(combat.player_of(comb))) and combat.can_fly(comb)
	_flight_button.visible = can_show
	if not can_show:
		return
	var landed: bool = comb.get("landed", false)
	var why: String = combat.take_off_refusal(comb) if landed else combat.land_refusal(comb)
	_flight_button.text = "Take Off" if landed else "Land"
	_flight_button.disabled = why != "" or not controller.can_change_stance()
	_flight_button.tooltip_text = why if why != "" else (TAKE_OFF_TIP if landed else LAND_TIP)


func _on_prone_pressed():
	close_pad_panel()
	if controller != null and controller.has_method("toggle_prone"):
		controller.toggle_prone()


## "Go Prone" or "Get Up (3)", whichever it is, for whoever is acting and whoever
## plays them; greyed out, saying why, when they cannot.
func _refresh_prone():
	if _prone_button == null:
		return
	var comb: Dictionary = combat.get_current_combatant() if combat != null else {}
	var can_show: bool = combat != null and controller != null and not exploration_mode and not _deployment_mode \
		and not is_viewing_other() and not comb.is_empty() and combat.plays_for_party(comb) and controller.player_turn \
		and not controller.is_skill_selected() and (not Coop.on() or Coop.is_local(combat.player_of(comb)))
	_prone_button.visible = can_show
	if not can_show:
		return
	var down: bool = combat.is_prone(comb)
	var why: String = combat.get_up_refusal(comb) if down else combat.lie_down_refusal(comb)
	_prone_button.text = "Get Up (%d)" % combat.get_up_cost(comb) if down else "Go Prone"
	_prone_button.disabled = why != "" or not controller.can_change_stance()
	_prone_button.tooltip_text = why if why != "" else Pad.hint(GET_UP_TIP % combat.get_up_cost(comb) if down else PRONE_TIP, &"prone")


## What the counter says: their movement, and that they are down.
func _movement_text(comb: Dictionary, value: int) -> String:
	if combat != null and not comb.is_empty() and combat.is_prone(comb):
		return "Prone - Speed %d" % value
	return "Speed %d" % value


## --- Ready (Combat "Ready") ---
##
## The player's own: a move held back for a trigger, chosen in a ReadyPicker.
## An area to watch is marked with the next click on the board (mark_ready_area).

var _ready_button: Button = null
var ready_picker: ReadyPicker = null
## What waits for its area to be marked: {comb, skill, by}, or {}.
var _ready_marking := {}


func _build_ready_button():
	var end_turn = $Actions/EndTurnButton
	_ready_button = end_turn.duplicate(0)
	_ready_button.name = "ReadyButton"
	_ready_button.text = "Ready"
	_ready_button.tooltip_text = "Turn a Main Action move into a Reaction."
	_ready_button.visible = false
	$Actions.add_child(_ready_button)
	_ready_button.position = end_turn.position - Vector2(0, (end_turn.size.y + 5) * 2)
	_ready_button.pressed.connect(open_ready_picker)


func _refresh_ready():
	if _ready_button == null:
		return
	var comb: Dictionary = combat.get_current_combatant() if combat != null else {}
	var can_show: bool = combat != null and controller != null and not exploration_mode and not _deployment_mode \
		and not is_viewing_other() and not comb.is_empty() and combat.plays_for_party(comb) and controller.player_turn \
		and not comb.get("skill_used_this_turn", false) and not comb.has("readied")
	if combat != null and combat.wind_trial():
		var held := combat.prepared(comb)
		can_show = (can_show and "wind_shot" in comb.get("skill_list",[]) and not comb.get("reaction_used",false)) or (held and controller.player_turn and not is_viewing_other())
		_ready_button.text = "Cancel preparation" if held else "Prepare Wind Shot"
	else:
		_ready_button.text = "Ready"
	_ready_button.visible = can_show
	_ready_button.disabled = not can_show or (controller.has_method("is_idle") and not controller.is_idle())


## The choice of what to ready, for whoever's turn it is.
func open_ready_picker():
	if combat == null or is_instance_valid(ready_picker):
		return
	if combat.wind_trial():
		var owner: Dictionary = combat.get_current_combatant()
		if combat.prepared(owner):
			if combat.cancel_wind(owner):
				Net.fight_move(combat,"unready",[owner.id])
				refresh_action_buttons()
			return
		var why: String = combat.ready_refusal(owner,"wind_shot",SkillDefinition.Trigger.TARGETED)
		if why != "":
			set_interaction_prompt(why)
			return
		# PROPOSAL flow. Choose radius independently of the fixed blast.
		var size: int = await load("res://ui/technique_picker.gd").open(self,"Wind Shot").choose(["Trigger on one tile","Trigger on five tiles"])
		if size >= 0 and is_same(owner,combat.get_current_combatant()):
			_ready_marking = {"comb":owner,"radius":size}
			set_interaction_prompt("Wind Shot · Choose the impact tile")
		return
	ready_picker = ReadyPicker.new()
	ready_picker.combat = combat
	ready_picker.comb = combat.get_current_combatant()
	ready_picker.hud = self
	add_child(ready_picker)


## The next click on the board marks where `hold`'s area goes.
func _confirm_wind(hold: Dictionary, point: Vector2i):
	if combat.wind_witness(hold.comb,combat.wind_area(point,hold.radius)):
		var answer: int = await load("res://ui/technique_picker.gd").open(self,"Wind Shot").choose(["Fire immediately","Cancel"])
		if answer != 0:
			return
	if not is_same(combat.get_current_combatant(),hold.comb):
		return
	Net.fight_move(combat,"prepare_wind",[hold.aim,point,hold.radius])
	await combat.prepare_wind(hold.comb,hold.aim,point,hold.radius)
	refresh_action_buttons()

func mark_ready_area(hold: Dictionary):
	_ready_marking = hold
	set_interaction_prompt("Click which way the cone points - %s to stop" % Pad.key(&"ui_cancel"))


func _take_ready_click(event: InputEvent) -> bool:
	if _ready_marking.is_empty():
		return false
	if event.is_action_pressed(&"ui_cancel"):
		_ready_marking = {}
		set_interaction_prompt("")
		return true
	if not (event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT):
		return false
	var hold := _ready_marking
	if hold.has("radius"):
		var point: Vector2i = controller.tile_map.local_to_map(controller._pointed_at())
		if not controller.is_on_map(point) or not is_same(hold.comb,combat.get_current_combatant()):
			return true
		if not hold.has("aim"):
			if combat.wind_legal(hold.comb,point):
				hold.aim = point
				set_interaction_prompt("Wind Shot · Choose the trigger area")
			else:
				set_interaction_prompt("Wind Shot · Choose a legal impact tile")
			return true
		if not combat.sees_tile(hold.comb,point):
			set_interaction_prompt("Wind Shot · Choose a visible trigger area")
			return true
		_ready_marking = {}
		set_interaction_prompt("")
		_confirm_wind(hold,point)
		return true
	_ready_marking = {}
	set_interaction_prompt("")
	var tile: Vector2i = controller.tile_map.local_to_map(controller._pointed_at())
	# Over a network the other machine readies it too (Net).
	Net.fight_move(combat, "ready", [hold.comb.get("id", -1), hold.skill, SkillDefinition.Trigger.ENTERS_AREA, tile, hold.by, -1])
	combat.ready_action(hold.comb, hold.skill, SkillDefinition.Trigger.ENTERS_AREA, tile, hold.by)
	refresh_action_buttons()
	return true


## --- The HUD's furniture ---

## Where the main/secondary marks sit: above the big portrait, left of the
## skill tabs.
const PIPS_AT := Vector2(-108, 10)
const MOVE_LABEL_LEFT := -108.0
const HOTKEY_MARK := "Hotkey"

var _pips: ActionPips = null
## The floor buttons (FloorBar), on a map with more than one floor; null otherwise.
var _floor_bar: Control = null


## Puts up the floor buttons, once, if this battle has more than one floor.
func _ensure_floor_bar():
	if _floor_bar != null or combat == null or not combat._floored:
		return
	_floor_bar = FloorBar.new()
	add_child(_floor_bar)
	_floor_bar.setup(combat)
var _unit_card: UnitCard = null
var _turn_banner: TurnBanner = null
## The bosses' bars along the top, and their names across the middle.
var _boss_bars: BossBars = null
var _boss_banner: BossBanner = null
var _danger_legend: PanelContainer = null


## What every key does, on End Turn - the button every turn ends on, and so the
## one most often hovered. For whichever of keyboard or pad is in use.
func keys_hint() -> String:
	if Pad.using_pad:
		return ("End this character's turn (%s)\n%s: the skills, Undo Move and End Turn    %s: next tab\n"
			+ "%s / %s: the skill before / after - aiming, the next target\n"
			+ "%s (hold): see where enemies could strike\n%s: character sheet    %s: menu\n"
			+ "Left stick or D-pad: tile to tile    %s: choose    %s: back") % [
			Pad.key(&"end_turn"), Pad.key(&"skill_panel"), Pad.key(&"skill_tab"),
			Pad.key(&"skill_previous"), Pad.key(&"skill_next"),
			Pad.key(&"danger_view"), Pad.key(&"menus"), Pad.key(&"pause"),
			Pad.key(&"pointer_click"), Pad.key(&"ui_cancel")]
	return ("End this character's turn (%s)\n1-9: pick a skill    %s: next tab\n"
		+ "%s: undo a walk    %s: go prone or get up\n%s: see where enemies could strike\n%s: character sheet    %s: menu") % [
		Pad.key(&"end_turn"), Pad.key(&"skill_tab"), Pad.key(&"undo_move"), Pad.key(&"prone"), Pad.key(&"danger_view"),
		Pad.key(&"character_sheet"), Pad.key(&"pause")]


## What to do while placing the party - with the mouse, or with a pad.
func placing_hint() -> String:
	if Pad.using_pad:
		return "%s on a hero, then on a highlighted tile to move them there. %s, then %s on Begin Battle, to start." % [
			Pad.key(&"pointer_click"), Pad.key(&"skill_panel"), Pad.key(&"pointer_click")]
	return "Click a hero, then a highlighted tile to move them there."


## Keyboard to pad or back: everything on the HUD that names a key says the
## other one now.
func _on_device_changed():
	if combat != null and combat.trial != null and combat.trial.aiming != "":
		technique_hint()
	$Actions/EndTurnButton.tooltip_text = keys_hint()
	if _deployment_mode:
		$Actions/SelectTargetMessage/MarginContainer/Label.text = placing_hint()
	if _undo_button != null and controller != null:
		_refresh_undo()
	# The numbers in the corners are keys; a pad picks skills with LB and RB.
	for action in action_buttons():
		var mark = action.get_node_or_null(HOTKEY_MARK)
		if mark != null:
			mark.visible = not exploration_mode and not Pad.using_pad and action.icon != null
	if not Pad.using_pad:
		close_pad_panel()


## End Turn is what every turn ends on, so it is the one button in the accent;
## Undo Move beside it takes the theme's ordinary look rather than the flat grey
## it was copied with. (The look before T, SkyLook: the designer, 2026-11-21.)
func _style_turn_buttons():
	var end_turn: Button = $Actions/EndTurnButton
	end_turn.add_theme_stylebox_override("normal", _accent_box(Color("2d5a8c"), Color("7fb4ea")))
	end_turn.add_theme_stylebox_override("hover", _accent_box(Color("3a6fa8"), Color("a5ccf2")))
	end_turn.add_theme_stylebox_override("pressed", _accent_box(Color("24496f"), Color("7fb4ea")))
	end_turn.add_theme_color_override("font_color", Color("eef4fb"))
	end_turn.add_theme_color_override("font_hover_color", Color.WHITE)
	end_turn.add_theme_color_override("font_pressed_color", Color.WHITE)
	for button in [_undo_button, _prone_button, _ready_button]:
		if button == null:
			continue
		for style in ["normal", "hover", "pressed", "disabled", "focus"]:
			button.remove_theme_stylebox_override(style)
		for colour in ["font_color", "font_disabled_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
			button.remove_theme_color_override(colour)


func _accent_box(fill: Color, edge: Color) -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = fill
	box.border_color = edge
	box.set_border_width_all(1)
	box.set_corner_radius_all(4)
	box.content_margin_left = 10
	box.content_margin_right = 10
	box.content_margin_top = 5
	box.content_margin_bottom = 5
	return box


## A small number in the corner of each of the first nine action buttons - the
## key that picks it.
func _build_hotkey_marks():
	var slots = $Actions/ActionsPanel/ActionsGrid.get_children()
	for i in mini(slots.size(), 9):
		_hotkey_mark(slots[i], i + 1).visible = false


## The number `key` in the corner of `button`, made the first time it is asked
## for. The grid's are made once; the shelves' each time they are built.
func _hotkey_mark(button: Button, key: int) -> Label:
	var mark: Label = button.get_node_or_null(HOTKEY_MARK)
	if mark == null:
		mark = Label.new()
		mark.name = HOTKEY_MARK
		mark.add_theme_font_size_override("font_size", 11)
		mark.add_theme_color_override("font_color", Color("c2ceda"))
		mark.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.9))
		mark.add_theme_constant_override("outline_size", 3)
		mark.mouse_filter = Control.MOUSE_FILTER_IGNORE
		button.add_child(mark)
		mark.position = Vector2(3, 0)
	mark.text = str(key)
	return mark


## What the danger view is, in the designer's own words (2026-12-18), kept exactly as they wrote it: never reword it. Consumables
## are left out of it, as the view leaves them out (Combat.threat_skills: an enemy's own moves, never what is in its pocket).
const DANGER_SAID := "The area where an attack is possible by an enemy. This does not include consumables."


## Says what the danger view's colours mean while Shift is held. The first line is the designer's (DANGER_SAID); the other two are
## mine (Claude's), waiting on their review (docs/wording_2026-12-10.md, section 24).
func _build_danger_legend():
	_danger_legend = PanelContainer.new()
	_danger_legend.name = "DangerLegend"
	_danger_legend.theme_type_variation = &"TooltipPanel"
	_danger_legend.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_danger_legend.visible = false
	var text := Label.new()
	text.text = DANGER_SAID + "\nDeeper red: more of them\nOrange edge: stepping out of here sets off an enemy's reaction"
	_danger_legend_said = text.text
	text.add_theme_font_size_override("font_size", 14)
	text.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_danger_legend.add_child(text)
	add_child(_danger_legend)


## The legend's line for somebody who could strike everybody wherever they stand (Feast; CController's red wash over the whole
## field): their name and the move's. Mine (Claude's), waiting on the designer's review (docs/wording_2026-12-10.md, section 25).
const DANGER_EVERYWHERE := "Red over everything: %s's %s reaches everyone, wherever they stand"

## The legend as built, before a line for anybody who could strike everybody.
var _danger_legend_said := ""


## Shows or hides the legend. `everywhere`: who could strike everybody wherever they stand, as Combat.threat_map has them
## ({id, name, move}), each given a line.
func set_danger_legend(on: bool, everywhere: Array = []):
	if _danger_legend == null:
		return
	var said := _danger_legend_said
	for entry in everywhere:
		said += "\n" + DANGER_EVERYWHERE % [entry.get("name", ""), entry.get("move", "")]
	(_danger_legend.get_child(0) as Label).text = said
	_danger_legend.visible = on and not exploration_mode
	if _danger_legend.visible:
		_danger_legend.reset_size()
		var screen = get_viewport_rect().size
		_danger_legend.global_position = Vector2((screen.x - _danger_legend.size.x) * 0.5, banner_top() + 56.0)


# PROPOSAL cross-reference the board, party and queue without moving the view.
func link_faces(comb: Dictionary):
	var id: int = comb.get("id", -1)
	if id == _linked:
		return
	_linked = id
	for face in $Status.get_children() + $TurnQueue/Queue.get_children():
		var on: bool = id >= 0 and face.get_meta("combatant_id", -2) == id
		if on or face.has_node("Linked"):
			FieldGuide.badge(face, "Linked", "▼" if on else "", true, FieldGuide.GOLD)


var _linked := -1


func show_unit_card(comb: Dictionary):
	link_faces(comb)
	if _unit_card == null or combat == null:
		return
	if _unit_card.visible and _unit_card.shown_id == comb.get("id", -2):
		_unit_card.place()
	else:
		_unit_card.show_for(comb, combat)


func hide_unit_card():
	link_faces({})
	if _unit_card != null:
		_unit_card.hide_card()


## What hovering a face in the turn queue says.
func _queue_tip(comb: Dictionary) -> String:
	if not comb.get("alive", false):
		return comb.name
	var most = combat.get_effective_stat(comb, "max_hp")
	if combat.unseen_by_party(comb):
		return "%s\nHidden - somewhere you cannot see" % comb.name
	# Something declared, coming down at the start of their next turn.
	var readying := ""
	if comb.has("declared") and SkillDatabase.skills.has(comb.declared.skill):
		var winding: SkillDefinition = SkillDatabase.skills[comb.declared.skill]
		readying = "\nReadying %s - it lands on their next turn%s" % [winding.name, " (hackable)" if winding.can_be_hacked() else ""]
	# What Intuition read of their next turn.
	if comb.has("intent"):
		readying += "\nRead: %s" % combat.intent_text(comb)
	# Fighting for the party for now (bought, rebound), or broken.
	readying += _standing_note(comb)
	return "%s\n%d / %d HP%s\nClick to find them on the map" % [comb.name, comb.hp, most, readying]


## A line for somebody who has changed sides, broken or been taken.
func _standing_note(comb: Dictionary) -> String:
	if comb.has("turncoat"):
		var left: int = comb.turncoat.turns
		return "\nFighting for the other side%s" % ((" - %d more turn%s" % [left, "" if left == 1 else "s"]) if left > 0 else " this fight")
	var notes := ""
	if comb.get("thwarted", false):
		notes += "\nIts foreseen turn was changed - until its next turn"
	if comb.get("fleeing", 0) > 0:
		notes += "\nBroken - running for a way out" if combat != null and not combat.escape_points.is_empty() else "\nBroken - fleeing"
	if Combat.is_inside(comb):
		var left: int = comb.get("digest_left", 1)
		notes += "\nInside %s - digested %s unless they get out" % [combat.swallower_of(comb).get("name", "somebody"),
			"as its next turn begins" if left <= 1 else "in %d of its turns" % left]
	elif comb.has("riding"):
		notes += "\nUp on %s" % combat.mount_of(comb).get("name", "somebody")
	if comb.has("riders") and combat != null and not combat.swallowed_by(comb).is_empty():
		notes += "\nHas %s inside it" % ", ".join(combat.swallowed_by(comb).map(func(rider): return rider.name))
	if comb.has("bound_to") and comb.side == 1:
		notes += "\nBound to %s - a hack could rebind it" % comb.bound_to
	if comb.get("bribe_price", 0) > 0 and comb.side == 1:
		notes += "\nWould walk away for %d gold" % comb.bribe_price
	var readied: Dictionary = comb.get("readied", {})
	if not readied.is_empty() and SkillDatabase.skills.has(readied.skill):
		notes += "\nReady: %s - when %s" % [SkillDatabase.skills[readied.skill].name,
			("enemy in the trigger area" if readied.trigger == Combat.PREPARED_AREA else SkillDefinition.trigger_name(readied.trigger, readied.get("by", 0)))]
	return notes


## --- The turn queue's place on the screen ---
##
## Down the right-hand side, top to bottom in the order turns come, and never
## taller than the room above the combat log: a queue with more faces than fit
## stops there and is dragged (or the wheel rolled over it) to see the rest. The
## top of the screen is the bosses' (BossBars).

## Kept clear between the queue and the edges of the screen, and the log.
const QUEUE_EDGE := 16.0
const QUEUE_TOP := 16.0
## How wide the queue is, its frame included.
const QUEUE_WIDTH := 68.0
## How far a press on the queue has to move before it is a drag rather than a
## click - a click that drifted a few pixels is still a click.
const QUEUE_DRAG_START := 6.0
## How far one notch of the wheel moves it.
const QUEUE_WHEEL_STEP := 60

## A left press on the queue not yet let go of: where it went down, and
## whether it has moved far enough to be a drag. Empty when there is none.
var _queue_press := {}


func _set_up_turn_queue():
	var box: ScrollContainer = $TurnQueue
	# The look the queue had as a plain panel.
	var panel := get_theme_stylebox("panel", "PanelContainer")
	box.add_theme_stylebox_override("panel", panel)
	# A face is as tall as it is wide, and takes its width from the column.
	var frame: Vector2 = panel.get_minimum_size() if panel != null else Vector2.ZERO
	$TurnQueue/Queue.custom_minimum_size.x = QUEUE_WIDTH - frame.x
	box.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	box.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	box.gui_input.connect(_on_queue_input.bind({}))
	$TurnQueue/Queue.minimum_size_changed.connect(_fit_turn_queue)
	get_viewport().size_changed.connect(_fit_turn_queue)
	_fit_turn_queue.call_deferred()


## Sizes the queue to its faces - no taller than the room above the log - and
## puts it against the right-hand edge.
func _fit_turn_queue():
	if not is_inside_tree():
		return
	var box: ScrollContainer = $TurnQueue
	var faces: Vector2 = $TurnQueue/Queue.get_combined_minimum_size()
	var panel := box.get_theme_stylebox("panel")
	var frame: Vector2 = panel.get_minimum_size() if panel != null else Vector2.ZERO
	var screen := get_viewport_rect().size
	var height := minf(faces.y + frame.y, maxf((queue_floor() - QUEUE_TOP) / _ui_scale, QUEUE_WIDTH))
	box.size = Vector2(faces.x + frame.x, height)
	box.scale = Vector2(_ui_scale, _ui_scale)
	box.position = Vector2(screen.x - box.size.x * _ui_scale - QUEUE_EDGE, QUEUE_TOP)


## How far down the queue may reach: to just above where the combat log goes -
## kept clear whether the log is showing or not, so the queue does not grow and
## shrink as it is put away, or as everything steps aside for aiming.
func queue_floor() -> float:
	var floor_at := get_viewport_rect().size.y - QUEUE_EDGE
	for name in ["Information", "LogToggle"]:
		var part = $Actions.get_node_or_null(name)
		if part != null:
			floor_at = minf(floor_at, part.get_global_rect().position.y - QUEUE_EDGE)
	return floor_at


## Whether there are more faces than fit, so it scrolls.
func turn_queue_overflows() -> bool:
	var box: ScrollContainer = $TurnQueue
	var panel := box.get_theme_stylebox("panel")
	var frame: float = panel.get_minimum_size().y if panel != null else 0.0
	return $TurnQueue/Queue.get_combined_minimum_size().y + frame > box.size.y + 0.5


## Scrolls the queue so whoever is acting is in view - a long queue would
## otherwise leave the current face off the edge with nothing to say so. Asked for by its id, since it runs later, and whoever it was may
## have fallen and their face be gone by then.
func _show_current_face(id: int):
	var face := instance_from_id(id) as Control if is_instance_id_valid(id) else null
	if face != null and $TurnQueue.is_ancestor_of(face) and turn_queue_overflows():
		$TurnQueue.ensure_control_visible(face)


## Dragging the queue up and down, and rolling the wheel over it. True when the
## event was one of those and is dealt with.
func _drag_turn_queue(event: InputEvent) -> bool:
	var box: ScrollContainer = $TurnQueue
	if event is InputEventMouseButton and event.pressed and event.button_index in \
			[MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN, MOUSE_BUTTON_WHEEL_LEFT, MOUSE_BUTTON_WHEEL_RIGHT]:
		if not turn_queue_overflows():
			return false
		var back: bool = event.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_LEFT]
		box.scroll_vertical += -QUEUE_WHEEL_STEP if back else QUEUE_WHEEL_STEP
		accept_event()
		return true
	if event is InputEventMouseMotion and not _queue_press.is_empty():
		if not _queue_press.dragged:
			if event.global_position.distance_to(_queue_press.at) < QUEUE_DRAG_START:
				return true
			_queue_press.dragged = true
		box.scroll_vertical -= roundi(event.relative.y)
		accept_event()
		return true
	return false


## A press on a face, or on the queue between faces (`comb` empty): a click
## when it comes up again without having moved - which takes the view to them,
## or, while a skill is being aimed, uses it on them - and a drag of the queue
## when it has. Acting on the press, as it once did, would have aimed a skill
## at whichever face a drag began on.
func _on_queue_input(event: InputEvent, comb: Dictionary):
	if _drag_turn_queue(event):
		return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		accept_event()
		if event.pressed:
			_queue_press = {"at": event.global_position, "dragged": false}
			return
		var press := _queue_press
		_queue_press = {}
		if comb.is_empty() or press.get("dragged", false):
			return
		if _aiming_now():
			controller.aim_at_combatant(comb)
			return
		_find_on_map(comb)
		return
	if not comb.is_empty():
		_aim_through_face(event, comb)


## Takes the view to `comb` - unless they are hidden, or the view is busy
## following somebody's turn.
func _find_on_map(comb: Dictionary):
	if combat == null or combat.camera == null or not comb.get("alive", false):
		return
	if combat.unseen_by_party(comb):
		return
	if combat.camera.is_following():
		return
	combat.camera.position = combat.sprite_point(comb) + combat.drawing_offset(comb)
	combat.camera.clamp_to_map()


func _point_out(comb: Dictionary):
	link_faces(comb)
	if controller != null and controller.has_method("highlight_unit"):
		controller.highlight_unit(comb)
	if _aiming_now():
		controller.preview_aim_at_combatant(comb)
		_face_preview = true


func _stop_pointing():
	link_faces({})
	if controller != null and controller.has_method("clear_highlight"):
		controller.clear_highlight()
	# Taken away even once the aim is over - clicked, the skill went off and
	# left the mark on whoever it was used on.
	if _face_preview:
		_face_preview = false
		if controller != null and controller.has_method("clear_aim_preview"):
			controller.clear_aim_preview()


## --- Aiming at a face ---
##
## While a skill is being aimed, the faces in the party column and the turn
## queue stand in for the bodies on the map: hovered, they show what it would do
## to them; clicked, it is used on them - by the same rules as a click on the
## map, reach included. See CController.aim_refusal. Right-click puts the aim
## away, as it does over the map.

## Whether hovering a face has put marks on the map that leaving it should take
## away.
var _face_preview := false


func _aiming_now() -> bool:
	return controller != null and controller.has_method("aim_at_combatant") and controller.is_skill_selected() \
			and not exploration_mode and not _deployment_mode


## Takes a click on `comb`'s face for the aim, if there is one. True when it
## was the aim's to take, whether it was used or refused: a face clicked while
## aiming is never also a request to go to them or see their side of the HUD.
func _aim_through_face(event: InputEvent, comb: Dictionary) -> bool:
	if not _aiming_now() or not (event is InputEventMouseButton):
		return false
	accept_event()
	if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		controller.aim_at_combatant(comb)
	elif event.button_index == MOUSE_BUTTON_RIGHT and event.is_released():
		controller.cancel_skill_selection()
	return true


## What hovering a face says: why the skill being aimed could not be used on
## them - or nothing when it could, since the prompt beside the cursor says what
## it would do. Its own tooltip the rest of the time.
func _face_tip(face: Control, comb: Dictionary) -> String:
	if not _aiming_now():
		if combat != null and combat.trial != null:
			var protection: String = combat.trial.protection_text(comb)
			if protection != "":
				return face.tooltip_text + "\n" + protection
		return face.tooltip_text
	var refusal: String = controller.aim_refusal(comb)
	if refusal == "":
		return ""
	# The prompt beside the pointer says this one, and what keeps them there (show_held_preview): never one window over another.
	if comb.get("alive", false) and controller.has_method("held_fast_at") and not controller.held_fast_at(controller.face_aim_tile(comb), comb).is_empty():
		return ""
	return "%s\n%s" % [comb.name, refusal]


## Picks the skill in slot `index` the way clicking it would. False, and
## nothing done, when that could not be clicked right now either.
func _press_hotkey(index: int) -> bool:
	if controller == null or not controller.player_turn or controller.is_skill_selected():
		return false
	if controller.action_locked or not controller.is_idle():
		return false
	var slots = action_buttons()
	if index >= slots.size():
		return false
	var slot: Button = slots[index]
	if slot.icon == null or not slot.is_visible_in_tree():
		return false
	if slot.disabled:
		# Greyed out - spent, unaffordable, or a teammate's - so only a look.
		return _look_at(slot.get_meta(SKILL_META, ""))
	slot.pressed.emit()
	return true


## --- Looking at what cannot be used ---
##
## A greyed-out skill can still be pressed, to aim it without using it: its
## reach, where it would land and what it would do, from whoever it belongs to.
## See CController.begin_look.

const SKILL_META := "skill_key"

## Which action buttons already turn a click on them, greyed out, into a look.
var _look_wired := {}


## Takes a look at `skill_key` in the hands of whoever's HUD is on show. False,
## and nothing done, when no aiming could start right now either.
func _look_at(skill_key: String) -> bool:
	if skill_key.begins_with("trial_"):
		return false
	if skill_key == "" or combat == null or controller == null or exploration_mode or _deployment_mode:
		return false
	if not controller.has_method("begin_look") or not controller.player_turn:
		return false
	if controller.action_locked or not controller.is_idle() or controller.is_skill_selected():
		return false
	var owner := shown_combatant()
	if owner.is_empty() or not owner.get("alive", false):
		return false
	controller.begin_look(skill_key, owner)
	return true


func _looking_only() -> bool:
	return controller != null and controller.has_method("is_look_only") and controller.is_look_only()


## A click on a greyed-out button: the button itself will not press, so the
## look is started from here.
func _on_action_gui_input(event: InputEvent, action: Button):
	if not action.disabled or not (event is InputEventMouseButton):
		return
	if event.button_index != MOUSE_BUTTON_LEFT or event.pressed:
		return
	if _look_at(action.get_meta(SKILL_META, "")):
		accept_event()


## Tab moves to the next tab there is - Main, Secondary, Items, and round.
## A pad's LB and RB: the skill before or after the one being aimed, in the
## panel on show - or, aiming nothing, the first or the last. Round and round,
## and through the greyed-out ones too, which are a look, as a click on them
## is. False when a click would be refused.
func cycle_skill(step: int) -> bool:
	if controller == null or not controller.player_turn or controller.action_locked or not controller.is_idle():
		return false
	var slots: Array = action_buttons().filter(func(slot): return slot.icon != null and slot.is_visible_in_tree())
	if slots.is_empty():
		return false
	var at := -1
	if controller.is_skill_selected():
		var aimed: String = controller._selected_skill
		for i in slots.size():
			if slots[i].get_meta(SKILL_META, "") == aimed:
				at = i
		controller.cancel_skill_selection()
	var next := posmod(at + step, slots.size()) if at >= 0 else (0 if step > 0 else slots.size() - 1)
	return _press_hotkey(action_buttons().find(slots[next]))


func _cycle_panel() -> bool:
	if controller != null and controller.is_skill_selected():
		return false
	var order = [SkillPanel.MAIN, SkillPanel.SECONDARY, SkillPanel.ITEMS, SkillPanel.TALK]
	var at = order.find(showing_panel)
	for step in range(1, order.size() + 1):
		var next = order[(at + step) % order.size()]
		var tab := _tab(next)
		if tab == null or tab.visible:
			set_skill_panel(next)
			return true
	return false


## The damage an aimed skill would do, marked on the health bars of everybody it
## would catch - in the turn queue and the party column both.
func _show_ghost(target: Dictionary, change: int):
	for holder in [$TurnQueue/Queue, $Status]:
		var icon = _icon_for(holder, target)
		if icon != null and icon.has_method("show_change"):
			icon.show_change(change)


func _clear_ghosts():
	for holder in [$TurnQueue/Queue, $Status]:
		for icon in holder.get_children():
			if icon.has_method("clear_change"):
				icon.clear_change()


func _announce_turn(comb: Dictionary):
	if _turn_banner == null or exploration_mode or _deployment_mode or comb.is_empty():
		return
	_turn_banner.top = banner_top()
	var colour := Color("e08a8a")
	if comb.side == 0:
		# Fighting for the party without being the player's (bought, rebound).
		colour = Color("a8e0a0") if comb.get("ai_controlled", false) else Color("dce8f5")
	var heading := "%s's Turn" % comb.name
	if Coop.on() and combat != null and combat.plays_for_party(comb):
		# Whose it is, in co-op, in their colour.
		var player: int = combat.player_of(comb)
		heading = "%s's Turn - %s" % [comb.name, Coop.name_of(player)]
		colour = Coop.colour_of(player)
	_turn_banner.announce(heading, colour)


## Where the turn banner goes: under the bosses' bars, when there are any.
func banner_top() -> float:
	if _boss_bars != null and _boss_bars.visible:
		return maxf(TurnBanner.TOP, _boss_bars.get_global_rect().end.y + 8.0)
	return TurnBanner.TOP


## A boss's name across the middle of the screen, with `subtitle` under it -
## as it appears, as a phase begins, as it is staggered (Combat._banner).
func announce_boss(title: String, subtitle: String, colour: Color):
	if exploration_mode or _boss_banner == null:
		return
	_boss_banner.announce(title, subtitle, colour)
	_refresh_boss_bars()


## What the boss banner says now, "" when it is not up - for the tests.
func boss_banner_showing() -> String:
	return _boss_banner.showing() if _boss_banner != null else ""


## A crack across `comb`'s stagger bar: staggered (MoveFeel).
# PROPOSAL P4–P5. Only the phase already entered and arrivals now visible.
func phase_changed(comb: Dictionary, arrivals: Array):
	if not UiFeel.shown() or _boss_bars == null:
		return
	var row := _boss_bars.row_for(comb.id)
	if row and _boss_banner != null and not FieldGuide.still:
		_boss_banner.dock(row)
	for newcomer in arrivals:
		if newcomer.get("alive", false) and not combat.unseen_by_party(newcomer):
			var figure = newcomer.get("sprite")
			if is_instance_valid(figure) and figure.visible:
				var outline := Label.new()
				outline.text = "◆"
				outline.add_theme_font_size_override("font_size", 32)
				outline.modulate = FieldGuide.GOLD
				outline.position = Vector2(0, -Grid.tiles(1))
				outline.mouse_filter = Control.MOUSE_FILTER_IGNORE
				figure.add_child(outline)
				get_tree().create_timer(1.6).timeout.connect(outline.queue_free)


func crack_stagger_bar(comb: Dictionary):
	var figure = comb.get("sprite")
	if is_instance_valid(figure) and not FieldGuide.still and not FieldGuide.steady:
		var original: float = figure.rotation
		var sway: Tween = figure.create_tween()
		sway.tween_property(figure, "rotation", original - 0.09, 0.13)
		sway.tween_property(figure, "rotation", original, 0.12)
		await get_tree().create_timer(0.16).timeout
	if _boss_bars != null:
		_boss_bars.crack(comb.get("id", -1))


## A boss's health bar lit in `colour` a moment (MoveFeel.eaten_from: Erysichthon fed from a tree). Nothing for anybody with none.
func flash_boss_health(comb: Dictionary, colour: Color):
	if _boss_bars != null:
		_boss_bars.flash_health(comb.get("id", -1), colour)


## Where `comb`'s condition marks are on the screen - beside their portrait, or
## on their face in the turn queue - for a mark just put on them to fly to
## (MoveFeel.condition_put). null when neither is up.
func condition_point(comb: Dictionary):
	var holders := []
	if comb.get("side", 1) == 0:
		var status = _icon_for($Status, comb)
		if status != null:
			holders.append(status)
	holders.append_array(_queue_faces_for(comb))
	for holder in holders:
		if not holder.is_visible_in_tree():
			continue
		var anchor: Control = holder.get_node_or_null("Layout/Icon")
		if anchor == null:
			anchor = holder.get_node_or_null("Icon")
		if anchor == null:
			anchor = holder
		var strip: Control = anchor.get_node_or_null("Conditions")
		var there: Control = strip if strip != null and strip.size.x > 0.0 else anchor
		return there.get_global_rect().get_center()
	return null


func _refresh_boss_bars():
	if _boss_bars == null or combat == null:
		return
	_boss_bars.show_for([] if exploration_mode else combat.combatants, combat)
	# A turn banner already up when a boss's bar came is moved down under it.
	if _turn_banner != null and _turn_banner.visible:
		_turn_banner.top = banner_top()
		_turn_banner.global_position.y = _turn_banner.top


func _on_undo_pressed():
	close_pad_panel()
	if controller != null and controller.has_method("undo_move"):
		controller.undo_move()


## Shown once the player acting has walked, pressable while the walk can still
## be taken back.
func _refresh_undo():
	if _undo_button == null:
		return
	var can_show = controller != null and controller.has_method("has_walked") \
			and not exploration_mode and not _deployment_mode and not is_viewing_other() \
			and not controller.is_skill_selected() and controller.has_walked()
	_undo_button.visible = can_show
	if not can_show:
		return
	var allowed = controller.can_undo_move()
	_undo_button.disabled = not allowed
	_undo_button.tooltip_text = Pad.hint(UNDO_TIP, &"undo_move") if allowed else UNDO_TOO_LATE


## Folds the combat log away, or brings it back. The button stays where the
## log's corner was, so there is always something to press to get it back.
func toggle_log():
	_log_minimised = not _log_minimised
	_apply_log_state()


## The log's lines end short of its own button, which stood over the ends of the top ones.
func _keep_the_log_clear_of(toggle: Control):
	var text: RichTextLabel = $Actions.get_node_or_null("Information/Text")
	if text == null:
		return
	var now := text.get_theme_stylebox("normal")
	var clear: StyleBox = now.duplicate() if now != null else StyleBoxEmpty.new()
	clear.content_margin_right = maxf(clear.content_margin_right, 0.0) + toggle.offset_right - toggle.offset_left + 4.0
	text.add_theme_stylebox_override("normal", clear)


func log_minimised() -> bool:
	return _log_minimised


func _apply_log_state():
	var panel = $Actions.get_node_or_null("Information")
	if panel != null:
		# Nothing has happened yet while the party is being placed, and the
		# cluster is meant to be out of the way until the battle starts.
		panel.visible = not _log_minimised and not _deployment_mode
	var toggle = $Actions.get_node_or_null("LogToggle")
	if toggle != null:
		toggle.text = "+" if _log_minimised else "-"
		toggle.tooltip_text = "Show the combat log" if _log_minimised else "Hide the combat log"


func _spells_toggle() -> Button:
	return $Actions.get_node_or_null("SpellsToggle") as Button


## Swaps the panel between what this slot swings and what it casts.
##
## The button says where pressing it takes you rather than where you are, the
## way a light switch does: it reads "Spells" while you are looking at skills,
## and "Skills" while you are looking at spells.
func toggle_spells():
	showing_spells = not showing_spells
	if combat != null and not exploration_mode:
		_show_skills_for(shown_combatant())
	_refocus_pad_panel.call_deferred()
	_refresh_spells_toggle(shown_combatant())


func _refresh_spells_toggle(comb):
	var spells := _spells_toggle()
	if spells == null:
		return
	# Nothing to swap to on the Items tab, which is neither skills nor spells,
	# and nothing to swap to for somebody who casts nothing at all.
	var castable = combat != null and comb != null and not comb.is_empty() \
			and not combat.spell_skills_of(comb).is_empty()
	spells.visible = castable and showing_panel != SkillPanel.ITEMS
	spells.text = "Skills" if showing_spells else "Spells"
	_refresh_amplify(comb)


## --- Amplify ---

## The Amplify button, or null before the HUD is built.
var amplify_toggle: Button = null


## Shown with the spells of somebody who can amplify, saying how far the next
## spell will be.
func _refresh_amplify(comb):
	if amplify_toggle == null:
		return
	var can = combat != null and comb != null and not comb.is_empty() and not is_viewing_other() \
		and showing_spells and showing_panel != SkillPanel.ITEMS and combat.amplifies(comb)
	amplify_toggle.visible = can
	if not can:
		return
	var steps: int = comb.get("amplify", 0)
	amplify_toggle.text = "Amplify: off" if steps == 0 else "Amplify: +%d gate%s" % [steps, "" if steps == 1 else "s"]
	var free_left: int = combat.free_amplifies(comb) - comb.get("free_amplifies_used", 0)
	# How much more, in numbers (the designer, 2026-11-17: Output Efficiency).
	var per_gate := 0.0
	for passive in combat.active_passives(comb):
		if passive.amplifies_spells:
			per_gate = maxf(per_gate, passive.amplify_bonus_per_gate)
	amplify_toggle.tooltip_text = "Cast the next spell through a deeper gate: +%d%% Output Efficiency for each gate deeper.\n%d free until a short rest." % [
		roundi(per_gate * 100.0), maxi(free_left, 0)]


## Off, one gate deeper, two, and off again.
func cycle_amplify():
	var comb = shown_combatant()
	if comb == null or comb.is_empty():
		return
	comb["amplify"] = (comb.get("amplify", 0) + 1) % 3
	_refresh_amplify(comb)


## The Skills tab (SkillPanel.TALK), copied from the Items tab's look.
func _build_talk_tab():
	var items_tab := _tab(SkillPanel.ITEMS)
	if items_tab == null or _tab(SkillPanel.TALK) != null:
		return
	var talk_tab: Button = items_tab.duplicate(0)
	talk_tab.name = "TalkTab"
	talk_tab.text = "Skills"
	talk_tab.tooltip_text = "Intimidate, Persuade and Deceive - for somebody the party has something on."
	talk_tab.visible = false
	$Actions/SkillPanelTabs.add_child(talk_tab)


func _tab(panel: int) -> Button:
	return $Actions/SkillPanelTabs.get_node_or_null(PANEL_TABS[panel]) as Button


## Switches which list the action panel is showing. A button per panel rather
## than one that cycles: with three of them, cycling meant pressing twice to
## reach the last one and remembering the order to know which press got you
## there. Three buttons say where you can go and which one you are on.
func set_skill_panel(panel: int):
	showing_panel = panel
	_refocus_pad_panel.call_deferred()
	_refresh_spells_toggle(shown_combatant())
	for other in PANEL_TABS:
		var tab := _tab(other)
		if tab == null:
			continue
		var selected = other == showing_panel
		tab.add_theme_color_override("font_color", TAB_ON if selected else TAB_OFF)
		tab.add_theme_color_override("font_hover_color", TAB_ON)
		tab.button_pressed = selected
	if combat != null and not exploration_mode:
		_show_skills_for(shown_combatant())


## Hides the Spells tab for anyone who casts nothing, so a swordsman is not
## offered a panel that can only ever be empty. Main and Secondary always
## stand: both are action slots everybody has, and an empty one is worth
## seeing as empty.
func _refresh_tabs(comb):
	var known = combat != null and comb != null and not comb.is_empty()
	# Somebody who casts nothing is shown no way to ask for spells, and a list
	# they are looking at that empties under them drops back to their skills.
	if known and combat.spell_skills_of(comb).is_empty():
		showing_spells = false
	_refresh_spells_toggle(comb)
	var items_tab := _tab(SkillPanel.ITEMS)
	if items_tab != null:
		# Empty hands, no tab - the same rule the Spells tab follows.
		var carrying = known and not combat.items_of(comb).is_empty()
		items_tab.visible = carrying
		if not carrying and showing_panel == SkillPanel.ITEMS:
			set_skill_panel(SkillPanel.MAIN)
	var talk_tab := _tab(SkillPanel.TALK)
	if talk_tab != null:
		# Intimidate, Persuade, Deceive: only when the party has something on
		# somebody in this fight they could be used on.
		var talking = known and not combat.usable_talk_skills(comb).is_empty()
		talk_tab.visible = talking
		if not talking and showing_panel == SkillPanel.TALK:
			set_skill_panel(SkillPanel.MAIN)


## Fills the action panel from whichever list is currently on show, and keeps
## the spell slot readout in step with whoever's turn it is.
func _show_skills_for(comb: Dictionary):
	if combat == null:
		_set_shelved(false)
		set_skill_list([], true)
		_update_spell_slots(null)
		return
	_refresh_tabs(comb)
	var list = []
	var used = false
	match showing_panel:
		SkillPanel.SECONDARY:
			# The spells cast from this slot, or the skills swung from it.
			list = combat.spells_in_slot(comb, true) if showing_spells else combat.secondary_skills_of(comb)
			used = comb.get("secondary_used_this_turn", false)
		SkillPanel.ITEMS:
			list = combat.items_of(comb)
			# Same as the spells: which slot a consumable costs is the item's
			# own business, so the panel dies only when both slots have gone.
			used = comb.get("skill_used_this_turn", false) and comb.get("secondary_used_this_turn", false)
		SkillPanel.TALK:
			# Talking somebody round is a main action.
			list = combat.talk_skills_of(comb)
			used = comb.get("skill_used_this_turn", false)
		_:
			list = combat.spells_in_slot(comb, false) if showing_spells else combat.main_skills_of(comb)
			used = comb.get("skill_used_this_turn", false)
	# Spells go on shelves, one per gate; skills and items stay on the grid -
	# unless there are more than it has buttons, when they go on one shelf of
	# their own, which scrolls, rather than the last few going missing.
	_point_preview = ""
	if combat.trial != null and comb.get("combatant_key") == "enfina" and not showing_spells and showing_panel in [SkillPanel.MAIN, SkillPanel.SECONDARY]:
		var action := "Main" if showing_panel == SkillPanel.MAIN else "Secondary"
		list = list.duplicate()
		for key in combat.trial.run.equipped:
			if combat.trial.ROSTER[key][1] == action:
				list.append("trial_" + key)
	var shelved = showing_spells and showing_panel != SkillPanel.ITEMS
	var overflowing = not shelved and list.size() > $Actions/ActionsPanel/ActionsGrid.get_child_count()
	if (shelved or overflowing) and _shelves == null:
		# Asked for before this HUD's own _ready - the battle shows whoever
		# opens it as it sets itself up.
		_build_shelves()
	_set_shelved(shelved or overflowing)
	_shelved_flat = overflowing
	_update_spell_slots(comb)
	if shelved or overflowing:
		_fill_shelves(comb, list, used, showing_panel == SkillPanel.SECONDARY, overflowing)
	else:
		set_skill_list(list, used, showing_panel == SkillPanel.SECONDARY)
	# Mid-walk, the turn is not theirs to end. The skills already grey out for
	# the duration (see CController.is_idle, which calls this on both ends of a
	# move) but End Turn did not, and a Button press goes through its own
	# pressed signal rather than _unhandled_input - so the keyboard was refusing
	# what the mouse was still allowed to do, and a turn could be ended with
	# somebody halfway between two tiles.
	if controller != null and controller.has_method("is_idle"):
		$Actions/EndTurnButton.disabled = not controller.is_idle() or is_viewing_other()
	_refresh_undo()
	_refresh_ready()
	_refresh_prone()
	_refresh_flight()
	if _pips != null:
		_pips.show_for(comb, combat)


## Switches the HUD between battle and exploration. Exploration keeps the party
## status panel and the message log - both still useful while walking around -
## and hides the three things that only mean anything on a combat turn: the
## turn queue, the movement counter and End Turn. The action buttons are
## emptied rather than hidden, so the panel stays where it is instead of the
## layout shifting between modes; there is no Combat node to resolve a skill
## against out here.
func set_exploration_mode(enabled: bool):
	exploration_mode = enabled
	$TurnQueue.visible = not enabled
	$Actions/Movement.visible = not enabled
	$Actions/EndTurnButton.visible = not enabled
	$Actions/SkillPanelTabs.visible = not enabled
	if _pips != null:
		_pips.visible = not enabled
	if enabled:
		_set_shelved(false)
		set_skill_list([], true)
		_update_spell_slots(null)
		$Actions/SelectTargetMessage.visible = false


## Draws the party portraits down the left while exploring.
##
## The combat path fills this panel from Combat's combatant_added signal, which
## never fires out here - so before this the column simply sat empty. Takes
## plain dictionaries (see Campaign.party_members) rather than combatant
## dictionaries, because there is no Combat to ask for effective stats.
##
## The leader is shown at full brightness and mirrored into the large portrait
## the combat HUD uses for whoever's turn it is, so it always reads as "this is
## the one you're steering".
func show_exploration_party(members: Array):
	for child in $Status.get_children():
		$Status.remove_child(child)
		child.queue_free()
	for member in members:
		var new_status = StatusIcon.instantiate()
		$Status.add_child(new_status)
		new_status.set_meta("map_key", member.get("key", ""))
		new_status.set_icon(member.icon)
		new_status.set_name_text(member.name)
		new_status.set_health(member.hp, member.max_hp)
		new_status.name = member.name
		var key: String = member.get("key", "")
		FieldGuide.portrait(new_status, key, Campaign.party_state.get(key, {}).get("spent_until_rest", {}))
		new_status.modulate = Color.WHITE if member.is_leader else Color(0.62, 0.62, 0.62)
	if members.is_empty():
		return
	$Actions/StatusIcon.set_icon(members[0].icon)
	$Actions/StatusIcon.set_name_text(members[0].name)
	$Actions/StatusIcon.set_health(members[0].hp, members[0].max_hp)


## The clock and the day (ClockFace), by the top of the screen, in a fight and on a map.
const CLOCK_AT := Vector2(0.5, 0.0)


func _put_up_the_clock():
	var clock := ClockFace.new()
	clock.anchor_left = CLOCK_AT.x
	clock.anchor_right = CLOCK_AT.x
	clock.anchor_top = CLOCK_AT.y
	clock.anchor_bottom = CLOCK_AT.y
	clock.offset_left = -ClockFace.SIZE.x / 2.0
	clock.offset_right = ClockFace.SIZE.x / 2.0
	clock.offset_top = ClockFace.TOP_GAP
	add_child(clock)
	_clock_face = clock


## A tether held on a map (StealthWatch "Tethers, out of a fight"): the bar under each
## holder's portrait, as in a fight. `held` is key -> {"bar", "max"}.
func show_outside_tethers(held: Dictionary):
	for member in Campaign.party_members():
		var icon = $Status.get_node_or_null(String(member.name).validate_node_name())
		if icon != null and icon.has_method("set_tether"):
			var tether: Dictionary = held.get(member.key, {})
			icon.set_tether(tether.get("bar", 0.0), tether.get("max", 0.0), tether, false)


## Shows what the party can interact with right now, reusing the same banner
## combat uses to say "select a target". Pass "" to clear it.
func set_interaction_prompt(text: String):
	$Actions/SelectTargetMessage.visible = text != "" and not ui_hidden
	if text != "":
		$Actions/SelectTargetMessage/MarginContainer/Label.text = text


## --- On a map: the moves, and hiding the HUD ---

## Where the moves panel (OutsideMovesPanel) sits in the action bar, over the
## tabs and the grid it stands in for.
const OUTSIDE_MOVES_AT := Vector2(82, 22)
## What hiding the HUD leaves up: the log, and its button.
const SHOWN_WHEN_HIDDEN := ["Information", "LogToggle"]

## The moves panel, on a map.
var outside_moves: OutsideMovesPanel = null
## Whether the player has the HUD hidden (ExplorationScene.set_ui_hidden).
var ui_hidden := false
## What hiding it hid, to be put back.
var _hidden_by_player: Array = []


## Puts `panel` in the action bar's place, on a map.
func show_outside_moves(panel: OutsideMovesPanel):
	if outside_moves != null and is_instance_valid(outside_moves):
		outside_moves.queue_free()
	outside_moves = panel
	panel.name = "OutsideMoves"
	$Actions.add_child(panel)
	panel.position = OUTSIDE_MOVES_AT
	$Actions/ActionsPanel.visible = false
	var spells := _spells_toggle()
	if spells != null:
		spells.visible = false


## Hides everything but the log (and the conversation, which is not the HUD's),
## or puts back what it hid.
func set_ui_hidden(on: bool):
	if on == ui_hidden:
		return
	ui_hidden = on
	if on:
		_hidden_by_player = []
		var nodes: Array = []
		for child in get_children():
			if child != $Actions:
				nodes.append(child)
		nodes.append_array($Actions.get_children())
		for node in nodes:
			if node is CanvasItem and node.visible and not SHOWN_WHEN_HIDDEN.has(String(node.name)):
				node.visible = false
				_hidden_by_player.append(node)
		return
	for node in _hidden_by_player:
		# The prompt is put back by whatever sets it next, not here: what it
		# said may be stale.
		if is_instance_valid(node) and node != $Actions/SelectTargetMessage:
			node.visible = true
	_hidden_by_player = []


func add_turn_queue_icon(combatant: Dictionary, slot: int = -1):
	var new_icon = TQIcon.instantiate()
	# Its height from the column's width, the column being as wide as a face.
	new_icon.expand_mode = TextureRect.EXPAND_FIT_HEIGHT
	# Which turn of the round it stands for: somebody with several turns a round
	# has a face for each.
	new_icon.set_meta("queue_slot", slot)
	# The face acting now is drawn larger - from its middle, so it does not
	# spill onto the face below.
	new_icon.resized.connect(func(): new_icon.pivot_offset = new_icon.size * 0.5)
	$TurnQueue/Queue.add_child(new_icon)
	new_icon.set_max_hp(combat.get_effective_stat(combatant, "max_hp"), Combat.drained_of(combatant, "max_hp"))
	new_icon.set_hp(combatant.hp)
	new_icon.texture = combatant.icon
	# Named for the editor's benefit, found by id: three barbarians share a name,
	# and Godot would quietly make the second one "Barbarian2" anyway.
	new_icon.name = "TQ%d" % combatant.get("id", 0)
	new_icon.set_meta("combatant_id", combatant.get("id", 0))
	new_icon.set_side(combatant.side)
	# Hovered: who it is, and a gold outline on them on the map. Clicked: the
	# view goes to them.
	new_icon.mouse_filter = Control.MOUSE_FILTER_STOP
	new_icon.tooltip_text = _queue_tip(combatant)
	new_icon.tip_source = _face_tip.bind(new_icon, combatant)
	new_icon.mouse_entered.connect(_point_out.bind(combatant))
	new_icon.mouse_exited.connect(_stop_pointing)
	new_icon.gui_input.connect(_on_queue_input.bind(combatant))


func update_turn_queue(combatants: Array, turn_queue: Array):
	# Built afresh: somebody arriving late mid-fight changes the order, and
	# adding to the faces already there would put them in twice.
	for face in $TurnQueue/Queue.get_children():
		$TurnQueue/Queue.remove_child(face)
		face.queue_free()
	for slot in turn_queue.size():
		var comb = combatants[turn_queue[slot]]
		# The dead stay in the order, skipped; their faces went when they fell.
		if not comb.get("alive", true):
			continue
		add_turn_queue_icon(comb, slot)
		var faces: Array = _queue_faces_for(comb)
		if not faces.is_empty():
			_set_crack(faces[-1], comb.get("thwarted", false))
			_set_ready_badge(faces[-1], comb.has("readied"))
	# The faces are new: summons go back beside whoever called them.
	_refresh_summon_faces(combatants)
	mark_hittable_faces(_hittable_faces, _hittable_colour)


var _hittable_faces := {}
var _hittable_colour := Color.WHITE


## Hittable portraits have a light border, strongest on whoever the current aim catches. PROPOSAL weights.
func mark_hittable_faces(marks: Dictionary, colour: Color):
	_hittable_faces = marks
	_hittable_colour = colour
	for face in $TurnQueue/Queue.get_children():
		face.set_aim_mark(marks.get(face.get_meta("combatant_id", -1), 0), colour)


func combatant_died(combatant):
	if combatant == _viewing:
		stop_viewing()
	# Every face of theirs, for somebody with more than one turn a round.
	for turn_queue_icon in _queue_faces_for(combatant):
		turn_queue_icon.queue_free()
	# A boss falling takes its bars with it.
	_refresh_boss_bars()


## Every face `comb` has in the turn queue - one per turn they get a round.
func _queue_faces_for(comb: Dictionary) -> Array:
	var wanted = comb.get("id", -1)
	return $TurnQueue/Queue.get_children().filter(func(face): return face.get_meta("combatant_id", -2) == wanted)


## The icon standing for `comb`, or null. By id rather than by name, so a fight
## with three of the same combatant in it takes the right one off the screen.
func _icon_for(container: Node, comb: Dictionary) -> Node:
	var wanted = comb.get("id", -1)
	for child in container.get_children():
		if child.get_meta("combatant_id", -2) == wanted:
			return child
	return null


func add_combatant_status(comb: Dictionary):
	# An image of somebody (Combat.summon_decoy) is not one of the party, and a
	# summon is drawn small beside whoever called it ("Summons beside their
	# summoner").
	if comb.side == 0 and not comb.get("illusion", false) and not comb.has("summoner"):
		var new_status = StatusIcon.instantiate()
		$Status.add_child(new_status)
		new_status.set_icon(comb.icon)
		FieldGuide.portrait(new_status, comb.get("combatant_key", ""), comb)
		new_status.set_health(comb.hp, combat.get_effective_stat(comb, "max_hp"), comb.get("temp_hp", 0), Combat.drained_of(comb, "max_hp"))
		new_status.name = "Status%d" % comb.get("id", 0)
		new_status.set_meta("combatant_id", comb.get("id", 0))
		# Clicked anywhere on it, the health bar included - which would otherwise
		# take the click for itself.
		for part in new_status.find_children("*", "Control", true, false):
			part.mouse_filter = Control.MOUSE_FILTER_IGNORE
		new_status.mouse_filter = Control.MOUSE_FILTER_STOP
		new_status.tooltip_text = "%s - click to see their side of the HUD" % comb.name
		new_status.tip_source = _face_tip.bind(new_status, comb)
		new_status.gui_input.connect(_on_portrait_input.bind(comb))
		new_status.set_name_text(comb.name)
		new_status.mouse_entered.connect(_point_out.bind(comb))
		new_status.lights_on_hover = true
		new_status.mouse_exited.connect(_stop_pointing)


func _on_portrait_input(event: InputEvent, comb: Dictionary):
	if _aim_through_face(event, comb):
		return
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		accept_event()
		view_combatant(comb)


## --- Looking at somebody else's turn ---
##
## Clicking a party portrait shows that character's side of the HUD as though it
## were their turn - their face, health, movement and gates, and every tab of
## their kit, previewed in their own hands - with each action greyed out, since
## it is not. End Turn greys out with them: the turn it would end is not the one
## on show.
##
## It lasts until the turn it is not moves on: the one acting walks or acts, the
## turn passes, Escape is pressed, or the one acting (or the one being looked
## at) has their portrait clicked.


## Whoever the HUD is showing: the party member being looked at, or whoever is
## acting.
func shown_combatant() -> Dictionary:
	if is_viewing_other():
		return _viewing
	if combat == null or exploration_mode:
		return {}
	return combat.get_current_combatant()


## Whether the HUD is showing somebody other than whoever is acting.
func is_viewing_other() -> bool:
	return not _viewing.is_empty() and _viewing.get("alive", false) and combat != null \
			and _viewing != combat.get_current_combatant()


## Shows `comb`'s side of the HUD - or goes back to whoever is acting, when that
## is who was clicked, or when `comb` is already on show.
func view_combatant(comb: Dictionary):
	if combat == null or exploration_mode or _deployment_mode:
		return
	if comb == combat.get_current_combatant() or comb == _viewing or not comb.get("alive", false):
		stop_viewing()
		return
	_viewing = comb
	_show_whoever_is_shown()


## Back to whoever is acting.
func stop_viewing():
	if _viewing.is_empty():
		return
	_viewing = {}
	_show_whoever_is_shown()


## Redraws everything on the HUD that belongs to one person, for whoever is on
## show now.
func _show_whoever_is_shown():
	var comb = shown_combatant()
	if comb.is_empty():
		return
	if _has_the_big_portrait(comb):
		$Actions/StatusIcon.set_icon(comb.icon)
		FieldGuide.portrait($Actions/StatusIcon, comb.get("combatant_key", ""), comb, true)
		$Actions/StatusIcon.set_name_text(comb.name)
		_big_portrait_health(comb)
	# What they would have to walk with on their turn, or what the one acting
	# has left of theirs.
	if is_viewing_other():
		$Actions/Movement.text = _movement_text(comb, combat.get_effective_stat(comb, "movement"))
	elif controller != null:
		$Actions/Movement.text = _movement_text(comb, controller.movement)
	showing_spells = false
	set_skill_panel(SkillPanel.MAIN)
	_refresh_portraits()
	var banner = $Actions/SelectTargetMessage
	if is_viewing_other():
		$Actions/SelectTargetMessage/MarginContainer/Label.text = "Looking at %s - %s to go back" % [comb.name, Pad.key(&"ui_cancel")]
		banner.visible = true
	else:
		banner.visible = false


## Dims every party portrait but the one being looked at, so the column says
## whose side of the HUD is on show. All of them lit when it is the one acting.
func _refresh_portraits():
	for status in $Status.get_children():
		var lit = not is_viewing_other() or status.get_meta("combatant_id", -1) == _viewing.get("id", -2)
		status.modulate = Color.WHITE if lit else PORTRAIT_ASIDE


## Escape goes back, taken before anything else hears it - the pause menu would
## otherwise open over a HUD still showing somebody else.
func _input(event):
	# Marking a readied move's area: the click is the HUD's, not the board's.
	if _take_ready_click(event):
		get_viewport().set_input_as_handled()
		return
	if not is_viewing_other():
		return
	# Mid-look at a teammate's skill, Escape ends the look first; the view of
	# them stays until it is pressed again.
	if controller != null and controller.is_skill_selected():
		return
	if event.is_action_pressed(&"ui_cancel"):
		get_viewport().set_input_as_handled()
		stop_viewing()


## Whether the big portrait beside the moves is `comb`'s when the moves are: anybody's whose turn it is, the other side's too. It was
## left on whoever of the party went before, so Erysichthon's moves stood beside Alithia's face (the designer's recordings,
## 2026-12-10). Not somebody the party cannot see.
func _has_the_big_portrait(comb: Dictionary) -> bool:
	return comb.side == 0 or combat == null or not combat.unseen_by_party(comb)


## `comb`'s health on it. Whose it is goes with it: what the one before them had left is not health `comb` has lost.
func _big_portrait_health(comb: Dictionary):
	$Actions/StatusIcon.show_whose(comb.get("id", -1))
	$Actions/StatusIcon.set_health(comb.hp, combat.get_effective_stat(comb, "max_hp"), comb.get("temp_hp", 0), Combat.drained_of(comb, "max_hp"))


func show_combatant_status_main(comb: Dictionary):
	# The floor buttons, on a map with more than one floor - put up by the first
	# turn, once the battle knows its floors (Combat "Heights").
	_ensure_floor_bar()
	# Whatever a pad had open along the bottom belonged to the turn before, and
	# so did the skill it was last on - and any choice of action left up.
	close_pad_panel()
	close_slot_picker()
	_pad_panel_last = null
	# A new turn is always shown as the turn it is.
	if is_viewing_other():
		$Actions/SelectTargetMessage.visible = false
	_viewing = {}
	_refresh_portraits()
	hide_unit_card()
	_announce_turn(comb)
	_hold_end_turn(comb)
	if _has_the_big_portrait(comb):
		$Actions/StatusIcon.set_icon(comb.icon)
		FieldGuide.portrait($Actions/StatusIcon, comb.get("combatant_key", ""), comb, true)
		$Actions/StatusIcon.set_name_text(comb.name)
		_big_portrait_health(comb)
	# A new turn always opens on the main panel, showing skills rather than
	# whatever the last turn happened to be looking at.
	showing_spells = false
	set_skill_panel(SkillPanel.MAIN)
	_show_skills_for(comb)
	# Their action bar deals itself in (UiFeel "Whose turn"): once laid out, for a turn the player takes.
	if comb.side == 0 and not exploration_mode and not _deployment_mode:
		UiFeel.deal_in.call_deferred(action_buttons())
	# The queue has to be redrawn on every turn change, not only when someone
	# takes damage, or the ring stays on whoever acted last.
	if combat != null:
		update_combatants(combat.combatants)


## True while the player is placing the party, before the first turn.
var _deployment_mode := false
var _end_turn_default_text := ""


## Switches the HUD into (or out of) the pre-battle deployment step. The End
## Turn button doubles as Begin Battle - it's the one "I'm done" control the
## layout already has, and it means nothing during deployment anyway. Skills
## are locked out so a hero can't act before the fight has started.
## What deployment still needs on screen. Everything else in the Actions
## cluster goes away until the battle starts.
const DEPLOYMENT_KEEP := ["EndTurnButton", "SelectTargetMessage"]


## Clears the HUD for the deployment step, the same way aiming a skill does.
##
## Hiding rather than merely disabling: a disabled skill button was re-enabled
## by any refresh_action_buttons() that happened to run while the party was
## being placed, and pressing one then began target selection - which hid the
## whole cluster and waited for a target that deployment would never deliver,
## leaving the HUD gone for the rest of the battle.
func _apply_deployment_visibility():
	for child in $Actions.get_children():
		child.visible = child.name in DEPLOYMENT_KEEP


func set_deployment_mode(active: bool):
	if _end_turn_default_text == "":
		_end_turn_default_text = $Actions/EndTurnButton.text
	_deployment_mode = active
	$Actions/EndTurnButton.visible = true
	$Actions/EndTurnButton.disabled = false
	$Actions/EndTurnButton.text = "Begin Battle" if active else _end_turn_default_text
	$Actions/SelectTargetMessage.visible = active
	if active:
		if _turn_banner != null:
			_turn_banner.dismiss()
		$Actions/SelectTargetMessage/MarginContainer/Label.text = placing_hint()
		lock_action_buttons()
		$Actions/EndTurnButton.disabled = false
		_apply_deployment_visibility()
	else:
		# Put back everything deployment tucked away, then let the normal rules
		# for whoever is acting decide what is actually pressable.
		_set_aiming(false)
		refresh_action_buttons()
		# The first turn was handed out before the party was placed, when a
		# banner would only have been in the way. Now it is the turn.
		if combat != null and not combat.combatants.is_empty():
			_announce_turn(combat.get_current_combatant())
			_hold_end_turn(combat.get_current_combatant())


## --- A moment before End Turn ---
##
## A turn of the party's opens with End Turn out of reach for a moment, counting
## down on the button, so a press meant for the turn before - Space held on, a
## second click - does not throw this one away (the designer, 2026-11-04: "Give a
## few seconds where the player cannot end turn when a player character turn
## starts"). Everything else is theirs at once. Only for whoever plays it: over a
## network the other machine's End Turn is not a press here.

## How long, in seconds - a PROPOSAL value.
const END_TURN_HOLD_SECONDS := 2.0
## With no screen to see it on it holds nothing, so the suites that play turns
## need not wait - unless a test wants it to.
static var holds_headless := false
var _end_turn_hold := 0.0


func _hold_end_turn(comb: Dictionary):
	_end_turn_hold = 0.0
	if comb.is_empty() or comb.get("side", 1) != 0 or controller == null or not controller.player_turn or combat == null:
		return
	if DisplayServer.get_name() == "headless" and not holds_headless:
		return
	if _deployment_mode or Net.catching_up() or (Net.with_another() and not Coop.is_local(combat.player_of(comb))):
		return
	if _end_turn_default_text == "":
		_end_turn_default_text = $Actions/EndTurnButton.text
	_end_turn_hold = END_TURN_HOLD_SECONDS


## Whether End Turn is out of reach for the moment.
func end_turn_held() -> bool:
	return _end_turn_hold > 0.0


## --- The pad in your hands (the proposals of 2026-11-16, section 7; the designer: "Do all of these but do them last") ---
##
## A press a moment early still counts: End Turn or a skill's key pressed while the last of something plays out (the controller
## locked or not idle, on the player's own turn) is kept EARLY_SECONDS and acted on as it ends; later than that it was too early
## and is dropped. A click let go of meanwhile is the controller's to keep (CController "A press a moment early"). And a heartbeat
## in a pad's hands while one of the party is near death (Rumble.heartbeat).

const EARLY_SECONDS := 0.2
const NEAR_DEATH := 0.2
var _early := {}


## Whether `event` is a press to keep for a moment, and if so keeps it.
func _keep_early(event: InputEvent) -> bool:
	if exploration_mode or _deployment_mode or combat == null or controller == null or not controller.player_turn:
		return false
	var hotkey: bool = event is InputEventKey and event.physical_keycode >= KEY_1 and event.physical_keycode <= KEY_9
	if not hotkey and not Pad.went_down(event, &"end_turn"):
		return false
	if not (controller.action_locked or not controller.is_idle()) or controller.is_skill_selected():
		return false
	if controller.has_method("a_menu_is_over_the_map") and controller.a_menu_is_over_the_map():
		return false
	_early = {"event": event, "at": Time.get_ticks_msec()}
	return true


## Acts on a press kept a moment early, once what was playing is over, or lets it go once it was too early.
func _play_early():
	if _early.is_empty():
		return
	if Time.get_ticks_msec() - int(_early.at) > int(EARLY_SECONDS * 1000.0):
		_early = {}
		return
	if controller == null or not controller.player_turn or controller.action_locked or not controller.is_idle():
		return
	var event: InputEvent = _early.event
	_early = {}
	_unhandled_input(event)


## Whether a press is being kept, for a suite.
func early_kept() -> bool:
	return not _early.is_empty()


## A heartbeat in the hands while anybody of the party standing is at NEAR_DEATH of their health or less.
func _near_death_beats(delta: float):
	if exploration_mode or combat == null or combat.combat_over:
		return
	for comb in combat.combatants:
		if comb.get("side", 1) == 0 and comb.get("alive", false) and not comb.get("illusion", false) and not comb.has("object") \
				and float(comb.hp) <= float(combat.get_effective_stat(comb, "max_hp")) * NEAR_DEATH:
			Rumble.heartbeat(delta / maxf(Engine.time_scale, 0.05))
			return


# PROPOSAL trial HUD and copy. Trial actions never enter the permanent skill database.
const TECH_GOLD := Color("f4c57c")
var _pool: Label
var _point_preview := ""
var _last_points := -1
var _reaction_shield: Control
var _queue_projection := -1


func _draw_reaction_shield():
	var shape := PackedVector2Array([Vector2(1, 1), Vector2(17, 1), Vector2(17, 11), Vector2(9, 18), Vector2(1, 11)])
	_reaction_shield.draw_colored_polygon(shape, Color("172a3d"))
	shape.append(shape[0])
	_reaction_shield.draw_polyline(shape, TECH_GOLD, 2.0, true)
	_reaction_shield.draw_string(ThemeDB.fallback_font, Vector2(5, 12), "R", HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color.WHITE)


func _project_slot(id: int):
	if _queue_projection == id:
		return
	_queue_projection = id
	for face in $TurnQueue/Queue.get_children():
		var marker := face.get_node_or_null("ProjectedSlot")
		if id >= 0 and face.get_meta("combatant_id", -1) == id:
			FieldGuide.badge(face, "ProjectedSlot", "Skip", true, TECH_GOLD)
		elif marker:
			marker.hide()


# Use the ordinary skill preview for both steps. A free-standing, wrapped label
# under the HUD could shrink to one character while the board was still active.
func technique_hint():
	var t = combat.trial
	var key: String = t.aiming
	var spec: Array = t.ROSTER[key]
	_project_slot(t.hover.target.id if key == "initiative" and not t.hover.is_empty() else -1)
	if _hit_preview == null:
		_build_hit_preview()
	for row in _hit_rows.get_children():
		_hit_rows.remove_child(row)
		row.queue_free()
	_clear_ghosts()
	_ground_said_at = NOT_SAID
	_hit_rows.add_child(_hit_label(spec[0], 13, TAB_OFF))
	var before: int = t.run.points
	var after: int = before - t.cost(key)
	var points := "%s %d/%d → %s %d/%d" % [FieldGuide.marks(before, t.POINTS), before, t.POINTS,
		FieldGuide.marks(after, t.POINTS), after, t.POINTS]
	_hit_rows.add_child(_hit_label("%s  ·  %s" % [spec[1], points], 13, FieldGuide.IVORY))
	var instruction := "Choose a target"
	if key in ["rally", "stand", "endure"]:
		instruction = "Select Enfina to confirm"
		var covered: String = t.cells.values()[0].get("covered", "")
		if covered != "":
			_technique_line(covered, HIT_PREVIEW_ALLY)
	elif key == "initiative":
		instruction = "Choose an ally on the field or in the turn order"
		if not t.hover.is_empty():
			_technique_line(t.initiative_forecast(t.hover.target), HIT_PREVIEW_ALLY)
	elif key == "count":
		if not t.hover.is_empty():
			_technique_line(t.hover.target.name, HIT_PREVIEW_ENEMY)
	else:
		var strike: Dictionary = t.first if not t.first.is_empty() else t.hover
		if not strike.is_empty():
			_technique_strike(t, key, strike)
		if not t.first.is_empty():
			instruction = "Choose an ally"
			if not t.hover.is_empty():
				_technique_line(t.hover.ally.name, HIT_PREVIEW_ALLY)
	_technique_line(instruction + "   ·   " + Pad.key(&"ui_cancel") + " Back", HIT_PREVIEW_WINS)
	_show_preview_rows()
	_hit_preview.visible = not ui_hidden
	_hit_preview.reset_size()
	_place_hit_preview()


func _technique_line(words: String, colour: Color):
	var line := _hit_label(words, 13, colour)
	_hit_rows.add_child(line)
	# Give wrapped text the same measure as the other detailed forecasts.
	if line.get_combined_minimum_size().x > GROUND_PREVIEW_WIDTH:
		line.custom_minimum_size.x = GROUND_PREVIEW_WIDTH
		line.size.x = GROUND_PREVIEW_WIDTH
		line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART


func _technique_strike(t, key: String, row: Dictionary):
	var caster: Dictionary = t.hero()
	var target: Dictionary = row.target
	var skill: SkillDefinition = t.skills[key]
	var hit: Dictionary = combat.predict_hit(caster, target, skill)
	_hit_rows.add_child(_hit_row(caster, target, skill, hit))
	if key != "relentless":
		_show_ghost(target, -int(hit.damage))
	if row.part >= 0:
		_technique_line(target.parts[row.part].name, HIT_PREVIEW_THING)
	if key == "destroy":
		_technique_line(t.destruction_forecast(row, hit), HIT_PREVIEW_WINS)
	elif key == "relentless":
		_technique_line("× 3 · %d%% per strike · Stops on loss of target or part" % hit.hit_chance, HIT_PREVIEW_WINS)
	for counter in combat.melee_counters_for(caster, skill, "trial_" + key, [target]):
		_technique_line("Melee reaction possible: %s" % counter, HIT_PREVIEW_LOSES)


func _trial_controls():
	if combat == null or combat.trial == null or combat.combatants.is_empty() or _turn_block == null:
		return
	var t = combat.trial
	if not _pool:
		_pool = Label.new()
		_pool.name = "TechniquePoints"
		_pool.add_theme_color_override("font_color", TECH_GOLD)
		_pool.add_theme_constant_override("outline_size", 5)
		_pool.add_theme_color_override("font_outline_color", Color("07111b"))
		_pool.mouse_filter = Control.MOUSE_FILTER_STOP
		$Actions.add_child(_pool)
		_reaction_shield = Control.new()
		_reaction_shield.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_reaction_shield.draw.connect(_draw_reaction_shield)
		_reaction_shield.size = Vector2(18, 19)
		_pool.add_child(_reaction_shield)
	if _last_points != t.run.points:
		var actor: Dictionary = t.hero()
		if not actor.is_empty():
			var face = _icon_for($Status, actor)
			if face:
				FieldGuide.portrait(face, "enfina", actor)
			if is_same(shown_combatant(), actor):
				FieldGuide.portrait($Actions/StatusIcon, "enfina", actor, true)
	_pool.visible = not ui_hidden and not _deployment_mode and _turn_block.visible and t.aiming == "" and combat.get_current_combatant().get("combatant_key") == "enfina"
	if not _pool.visible:
		# The pointer can move within a tile without changing the forecast.
		if t.aiming != "" and _hit_preview and _hit_preview.visible:
			_place_hit_preview()
		_last_points = t.run.points
		return
	var n: int = t.run.points
	var m: int = t.POINTS
	var key := _point_preview
	var words := "Techniques   %s  %d/%d" % [FieldGuide.marks(n, m), n, m]
	if key != "" and n >= t.cost(key):
		var left: int = n - t.cost(key)
		words += " → %s  %d/%d" % [FieldGuide.marks(left, m), left, m]
	_pool.tooltip_text = "Technique Points return on a short or long rest."
	_reaction_shield.visible = "keep" in t.run.equipped
	if _reaction_shield.visible:
		_reaction_shield.modulate = Color.WHITE if n >= t.cost("keep") and combat._can_react(t.hero()) else Color("878787")
		words += "\n      Keep Fighting   " + "◆".repeat(t.cost("keep"))
		_pool.tooltip_text += "\n" + t.ROSTER.keep[3]
	if words != _pool.text:
		_pool.text = words
		_pool.reset_size()
		_reaction_shield.position = Vector2(0, _pool.size.y - 20)
		_pool.position = _turn_block.position + Vector2(_turn_block.size.x - _pool.size.x, -_pool.size.y - 4)
		if UiFeel.shown() and (key != "" or n < _last_points):
			_pool.modulate = Color(1.3, 1.3, 1.3)
			_pool.create_tween().tween_property(_pool, "modulate", Color.WHITE, 0.32)
	_last_points = n


func _preview_points(b: Button, entering: bool):
	var id: String = b.get_meta(SKILL_META, "")
	if not id.begins_with("trial_"):
		return
	if entering:
		_point_preview = id.trim_prefix("trial_")
	elif _point_preview == id.trim_prefix("trial_"):
		_point_preview = ""
	_trial_controls()


func _fill_technique(action: Button, id: String):
	var t = combat.trial
	var key := id.trim_prefix("trial_")
	var spec: Array = t.ROSTER[key]
	var why: String = t.reason(key)
	if why == "" and t.options(key).is_empty():
		why = "No legal target in reach"
	action.disabled = action.disabled or t.busy or why != ""
	action.icon = SkillDatabase.skills.greatsword_attack.icon
	SkillLook.decorate(action, null)
	var mark := action.get_node_or_null(SkillLook.BADGE) as Label
	if not mark:
		mark = SkillLook.letter_badge(action, "")
	mark.text = SkillLook.initials(spec[0])
	mark.show()
	var ring := TECH_GOLD if not action.disabled else TECH_GOLD.darkened(0.55)
	if action.theme_type_variation == SkyLook.SLOT_BUTTON:
		SkyLook.ring_slot(action, ring)
	else:
		SkyLook.ring_plain_slot(action, ring)
	var number := action.get_node_or_null(HOTKEY_MARK)
	if number:
		number.visible = not Pad.using_pad
	FieldGuide.badge(action, "CostMark", "◆".repeat(spec[2]), false, ring)
	mark.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	mark.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	mark.add_theme_font_size_override("font_size", 17)
	_gate_up(action, {}, null)
	_mark_devoured(action, false)
	action.tooltip_text = TooltipText.wrap((why + "\n" if why != "" else "") + t.label(key) + "\n" + spec[3])
	clear_action_button_connections(action)
	action.set_meta(SKILL_META, id)
	if not action.has_meta("trial_preview"):
		action.set_meta("trial_preview", true)
		action.mouse_entered.connect(_preview_points.bind(action, true))
		action.mouse_exited.connect(_preview_points.bind(action, false))
		action.focus_entered.connect(_preview_points.bind(action, true))
		action.focus_exited.connect(_preview_points.bind(action, false))
	if not action.disabled:
		action.pressed.connect(t.begin.bind(key))


func _process(delta):
	_tuck_moves_panel(delta)
	_trial_controls()
	if _turn_block != null:
		# With the buttons it is behind, so not while a move is aimed: an empty dark box stood over the board meanwhile.
		_turn_block.visible = not exploration_mode and not _deployment_mode and not ui_hidden and $Actions/EndTurnButton.visible
	_refresh_round_mark()
	_play_early()
	_near_death_beats(delta)
	if _end_turn_hold <= 0.0:
		return
	# The button is Begin Battle for now: nothing to hold.
	if _deployment_mode:
		_end_turn_hold = 0.0
		return
	_end_turn_hold -= delta
	var button: Button = $Actions/EndTurnButton
	if _end_turn_hold > 0.0:
		button.disabled = true
		button.text = "%s (%d)" % [_end_turn_default_text, ceili(_end_turn_hold)]
		return
	_end_turn_hold = 0.0
	button.text = _end_turn_default_text
	if controller != null and not _deployment_mode:
		button.disabled = not controller.player_turn or not controller.is_idle() or is_viewing_other()


## Space (Y on a pad) ends the turn, the same as pressing the button.
##
## Its own action rather than ui_accept, which is also Enter and the pad's A:
## those advance dialogue and press whatever button has focus, and a turn
## ending because somebody dismissed a line would be a nasty surprise.
## Everything the button refuses, this refuses too - it is the same press, so
## it cannot end a turn the button would not.
func _unhandled_input(event):
	if not event.is_pressed() or event.is_echo():
		return
	if _keep_early(event):
		get_viewport().set_input_as_handled()
		return
	if event.is_action_pressed(&"moves_panel") and exploration_mode:
		moves_held_up = not moves_held_up
		get_viewport().set_input_as_handled()
		return
	if not exploration_mode and combat != null and controller != null and _pad_input(event):
		get_viewport().set_input_as_handled()
		return
	var hotkey := -1
	if event is InputEventKey and event.physical_keycode >= KEY_1 and event.physical_keycode <= KEY_9:
		hotkey = event.physical_keycode - KEY_1
	var step := 0
	if Pad.went_down(event, &"skill_next"):
		step = 1
	elif Pad.went_down(event, &"skill_previous"):
		step = -1
	if hotkey >= 0 or step != 0 or Pad.went_down(event, &"skill_tab"):
		# 1-9 pick the skill in that slot, LB and RB the one before or after,
		# Tab moves to the next tab - all refusing whatever a click would refuse.
		if exploration_mode or _deployment_mode or combat == null or controller == null:
			return
		if controller.has_method("a_menu_is_over_the_map") and controller.a_menu_is_over_the_map():
			return
		var done: bool
		if hotkey >= 0:
			done = _press_hotkey(hotkey)
		elif step != 0:
			done = cycle_skill(step)
		else:
			done = _cycle_panel()
		if done:
			get_viewport().set_input_as_handled()
		return
	if Pad.went_down(event, &"prone"):
		# Ctrl lies them down or gets them up, where the button would.
		if exploration_mode or _deployment_mode or combat == null or controller == null:
			return
		if controller.has_method("toggle_prone") and controller.toggle_prone():
			get_viewport().set_input_as_handled()
		return
	if Pad.went_down(event, &"undo_move"):
		# Backspace walks back, where the button would - and refuses whatever it
		# would refuse, can_undo_move being the one judge of both.
		if exploration_mode or _deployment_mode or combat == null or controller == null:
			return
		if controller.has_method("a_menu_is_over_the_map") and controller.a_menu_is_over_the_map():
			return
		if controller.has_method("undo_move") and controller.undo_move():
			get_viewport().set_input_as_handled()
		return
	if not Pad.went_down(event, &"end_turn"):
		return
	if exploration_mode or _deployment_mode or combat == null:
		return
	if controller == null or not controller.player_turn:
		return
	# Mid-aim, mid-walk or mid-animation: not now.
	if controller.is_skill_selected() or controller.action_locked or not controller.is_idle():
		return
	if controller.has_method("a_menu_is_over_the_map") and controller.a_menu_is_over_the_map():
		return
	if $Actions/EndTurnButton.disabled or not $Actions/EndTurnButton.visible or end_turn_held():
		return
	get_viewport().set_input_as_handled()
	_on_end_turn_button_pressed()


## A pad's own: Square for the panel, B out of it, A on a greyed-out skill
## for a look at it, and LB and RB through the tiles that would do anything
## while aiming or placing the party. True when it was one of those.
func _pad_input(event: InputEvent) -> bool:
	if Pad.went_down(event, &"skill_panel"):
		if not controller.a_menu_is_over_the_map():
			_toggle_pad_panel()
		return true
	if _pad_panel:
		if event.is_action_pressed(&"ui_cancel"):
			close_pad_panel()
			return true
		if event.is_action_pressed(&"ui_accept"):
			# A greyed-out button does not press, but its skill can still be
			# looked at, as a click on it does.
			var focused = get_viewport().gui_get_focus_owner()
			if focused is BaseButton and focused.disabled and focused.get_meta(SKILL_META, "") != "":
				return _look_at(focused.get_meta(SKILL_META))
		# The panel has the D-pad; LB and RB have nothing to say in it.
		return event.is_action(&"skill_previous") or event.is_action(&"skill_next")
	if not (event is InputEventJoypadButton or event is InputEventJoypadMotion):
		return false
	var step := 0
	if Pad.went_down(event, &"skill_next"):
		step = 1
	elif Pad.went_down(event, &"skill_previous"):
		step = -1
	if step != 0 and (controller.is_skill_selected() or _deployment_mode):
		return controller.pad_cycle(step)
	return false


func _on_end_turn_button_pressed():
	if end_turn_held():
		return
	close_pad_panel()
	# The same refusal the keyboard makes, in the one place every route to
	# ending a turn passes through - greying the button out is what the player
	# sees, and this is what makes it true.
	if not _deployment_mode and controller != null and controller.has_method("is_idle") \
			and not controller.is_idle():
		return
	# Nor while something plays out - a move of theirs, the last of a turn already ended (Combat "Carried off, seen").
	if not _deployment_mode and controller != null and controller.get("action_locked") == true:
		return
	if _deployment_mode:
		deployment_finished.emit()
	else:
		# Over a network the other machine ends it too (Net).
		Net.fight_move(combat, "end_turn", [])
		turn_ended.emit()


# PROPOSAL a searchable history alongside the compact, unchanged battle log.
var _history := []
var _last_actor := ""
var _shares := {}


var _log_links := {}
var _actions_seen := []


func _point_out_action(index: int):
	if not is_instance_valid(combat) or index < 0 or index >= _actions_seen.size():
		return
	var pair: Array = _actions_seen[index]
	for who in combat.combatants:
		if not pair.has(who.get("id", -1)) or combat.unseen_by_party(who):
			continue
		var art = who.get("sprite")
		if is_instance_valid(art) and art.is_visible_in_tree():
			var arrow := Label.new()
			arrow.mouse_filter = Control.MOUSE_FILTER_IGNORE
			arrow.text = "▼ " + who.name
			arrow.position = Vector2(-32, -Grid.tiles(1.0))
			arrow.modulate = FieldGuide.GOLD
			art.add_child(arrow)
			get_tree().create_timer(1.8).timeout.connect(arrow.queue_free)


func _show_metric(event: String, data: Dictionary):
	if event == "action" and data.get("skill") != null and combat != null and not combat.unseen_by_party(data.who):
		var ids := [data.who.get("id", -1)]
		if data.has("aim"):
			for who in combat.combatants:
				if who.has("position") and not combat.unseen_by_party(who) and Combat.tiles_of(who).has(data.aim):
					ids.append(who.get("id", -1))
		var line := "◆ Round %d   ·   %s   ·   %s   #%d" % [combat.round_number, data.who.name, data.skill.name, _actions_seen.size() + 1]
		_log_links[line] = _actions_seen.size()
		_actions_seen.append(ids)
		_history.append(line)
		var log_text := $Actions/Information/Text
		log_text.set_meta("log_links", _log_links)
		log_text.set_meta("go_to_action", _point_out_action)
		log_text.set_meta("history", _history)
	if event == "spare":
		var who: Dictionary = data.who
		var face := _icon_for($Status, who)
		if face != null:
			FieldGuide.portrait(face, who.get("combatant_key", ""), who)
		for button in action_buttons():
			if button.visible and SkillDatabase.skills.get(button.get_meta(SKILL_META, "")) == data.skill and UiFeel.shown():
				UiFeel.pop(button)
	if event != "stagger_gain" or _boss_bars == null:
		return
	var id: int = data.who.get("id", -1)
	var row := _boss_bars.row_for(id)
	if row == null:
		return
	var share := "+%d %s" % [roundi(data.amount), str(data.source).replace("_", " ")]
	if not _shares.has(id):
		_shares[id] = []
	_shares[id].append(share)
	var label := FieldGuide.badge(row.get_node("Stagger/StaggerBar"), "Shares", " · ".join(_shares[id]), false)
	var count: int = _shares[id].size()
	get_tree().create_timer(2.2).timeout.connect(_clear_shares.bind(id, count, weakref(label)), CONNECT_ONE_SHOT)


func _clear_shares(id: int, count: int, ref: WeakRef):
	if _shares.get(id, []).size() == count:
		_shares.erase(id)
		if ref.get_ref() != null:
			ref.get_ref().hide()


func update_information(info: String):
	if combat != null and combat.current_combatant >= 0 and combat.current_combatant < combat.combatants.size():
		var actor: Dictionary = combat.get_current_combatant()
		var section := "Round %d   ·   %s" % [combat.round_number, actor.get("name", "")]
		if _last_actor != section:
			_history.append("◆ " + section)
			_last_actor = section
		var plain := info.strip_edges()
		var tags := RegEx.new()
		tags.compile("\\[/?[^\\]]+\\]")
		_history.append("   " + tags.sub(plain, "", true))
		$Actions/Information/Text.set_meta("history", _history)
	$Actions/Information/Text.append_text(_by_side(info))


## In the log, yellow is the party's side and red the other, whoever is doing what to whom: going by who a name is, not by where
## in the line it fell. Before this, "Cyrus is blessed by Alithia's presence" had Alithia in red.
var _named_in_colour: RegEx = null


func _by_side(info: String) -> String:
	if combat == null or not ("[color=yellow]" in info or "[color=red]" in info):
		return info
	if _named_in_colour == null:
		_named_in_colour = RegEx.create_from_string(r"\[color=(yellow|red)\](.+?)\[/color\]")
	var said := info
	var found := _named_in_colour.search_all(info)
	for i in range(found.size() - 1, -1, -1):
		var hit: RegExMatch = found[i]
		var side := _side_named(hit.get_string(2))
		if side < 0:
			continue
		var colour := "yellow" if side == Combat.Group.PLAYERS else "red"
		if colour != hit.get_string(1):
			said = said.substr(0, hit.get_start()) + "[color=%s]%s[/color]" % [colour, hit.get_string(2)] + said.substr(hit.get_end())
	return said


## The side of whoever is called `who`, the standing first, or -1 for nobody by that name.
func _side_named(who: String) -> int:
	var fallen := -1
	for comb in combat.combatants:
		if comb.get("name", "") != who or comb.has("object"):
			continue
		if comb.get("alive", false):
			return comb.get("side", -1)
		fallen = comb.get("side", -1)
	return fallen


## Force-disables every action button, including End Turn - used right
## before a skill's animation starts playing, since Button presses bypass
## _unhandled_input's action_locked check entirely (they go through their
## own pressed signal instead), so the buttons need locking separately.
func lock_action_buttons():
	for action in $Actions/ActionsPanel/ActionsGrid.get_children():
		action.disabled = true
	if _shelves != null:
		for action in _shelves.buttons():
			action.disabled = true
	$Actions/EndTurnButton.disabled = true


## Re-establishes normal button state for whoever's turn it currently is -
## used right after a skill's animation finishes, to undo lock_action_buttons.
func refresh_action_buttons():
	if combat == null:
		return
	if _deployment_mode:
		# The party is still being placed. Nothing here is anybody's to press
		# yet, and a refresh from elsewhere must not quietly hand it back.
		lock_action_buttons()
		$Actions/EndTurnButton.disabled = false
		_apply_deployment_visibility()
		return
	# Something happened on the turn being played - a step, a skill - so the HUD
	# goes back to showing it rather than someone else's.
	if is_viewing_other():
		stop_viewing()
		return
	_show_skills_for(combat.get_current_combatant())


## Which action a consumable costs whoever is holding it. Its own is_secondary
## decides, except for anyone quick enough to reach for a potion with their off
## hand once the main action has gone - that is Cyrus, and it is why he can
## drink and still swing.
func _consumable_spends_secondary(comb: Dictionary, item: SkillDefinition) -> bool:
	if item.is_secondary:
		return true
	if comb.is_empty():
		return false
	if combat == null:
		return false
	# Any item from the secondary (Quick Hands), or a Gate Nade (Quick Hands too).
	var either_slot: bool = combat.items_as_secondary(comb) \
		or (combat.is_gate_nade(item) and combat.gate_nades_as_secondary(comb))
	if not either_slot:
		return false
	# The secondary first, and the main action only once the secondary is gone.
	#
	# It read the other way round - the main action unless that had already been
	# spent - which meant reaching for a bottle cost the turn's real action
	# while the slot that exists precisely so it would not sat unused. Somebody
	# who can use items from either slot should be spending the cheaper one.
	return not comb.get("secondary_used_this_turn", false)


func set_skill_list(skill_list: Array, skill_used: bool = false, as_secondary: bool = false):
	var actions_grid_children = $Actions/ActionsPanel/ActionsGrid.get_children()
	var skills := skill_list.map(func(key): return SkillDatabase.skills.get(key))
	var tags := SkillLook.tags_for(skills)
	for i in range(actions_grid_children.size()):
		var action = actions_grid_children[i] as Button
		if skill_list.size() > i:
			_fill_action(action, skill_list[i], skill_used, as_secondary, tags[i])
		else:
			_empty_action(action, skill_used)
	_finish_action_panel()


## One action button made to offer `skill_key`: its picture and badge, whether
## it can be pressed right now, what hovering it says, and what pressing it does.
## The grid and the spell shelves both fill their buttons through this, so the
## two can never disagree about when a skill is available.
func _fill_action(action: Button, skill_key: String, skill_used: bool, as_secondary: bool, tag: String = ""):
	_clear_technique_mark(action)
	action.visible = true
	# There is no CController while exploring - no turn is in progress and
	# nothing could resolve a skill - so every action button stays disabled.
	var player_turn = controller.player_turn if controller != null else false
	# Nothing may be picked while a combatant is walking or an animation is
	# resolving: the turn's state is mid-change, and the skill would be aimed
	# from wherever they happened to be standing at the time.
	var busy = controller != null and (controller.action_locked or not controller.is_idle())
	var comb = shown_combatant()
	# Somebody else's kit, on a turn that is not theirs: all of it greyed out,
	# and none of it wired to anything, so no route can pick one of it.
	var looking = is_viewing_other()
	action.disabled = player_turn == false or skill_used or busy or looking
	if skill_key.begins_with("trial_") and combat.trial != null:
		_fill_technique(action, skill_key)
		return
	var skill = SkillDatabase.skills[skill_key]
	# On the Spells panel each entry decides its own slot, since a
	# spell marked secondary is cast from the secondary action while
	# the rest are cast from the main one.
	var spends_secondary = as_secondary
	if showing_panel == SkillPanel.ITEMS:
		spends_secondary = _consumable_spends_secondary(comb, skill)
	if (showing_spells or showing_panel == SkillPanel.ITEMS) and not comb.is_empty() and not action.disabled:
		var slot_spent = comb.get("secondary_used_this_turn", false) if spends_secondary else comb.get("skill_used_this_turn", false)
		# Greyed out for the two separate reasons a spell can be
		# unavailable: the action is gone, or the slots are.
		action.disabled = slot_spent or not combat.can_afford_skill(comb, skill)
	# Pressable, but it would do nothing - Run while Crystallised - so it is
	# greyed out too, and says why at the top of its tooltip.
	var wasted: String = combat.wasted_on(comb, skill) if combat != null and not comb.is_empty() else ""
	if wasted != "":
		action.disabled = true
	action.icon = skill.icon
	SkillLook.decorate(action, skill, tag)
	# Its ring in the colour its icon is painted on, tinted as the icon is (SkyLook "A slot's ring in its icon's colour"; the designer,
	# 2026-11-19, and on the look before T again, 2026-11-21: "I'd like the coloured rings of the skill icons back").
	var tint: Color = action.get_theme_color(&"icon_normal_color") if action.has_theme_color_override(&"icon_normal_color") else Color.WHITE
	var ring := SkyLook.icon_ring(skill.icon, tint)
	if action.theme_type_variation == SkyLook.SLOT_BUTTON:
		SkyLook.ring_slot(action, ring)
	else:
		SkyLook.ring_plain_slot(action, ring)
	var key_mark = action.get_node_or_null(HOTKEY_MARK)
	if key_mark != null:
		key_mark.visible = not exploration_mode and not Pad.using_pad
	# Worked out in the hands of whoever is on show, so looking at a
	# teammate says what they would hit for rather than the one acting.
	var tip := build_skill_tooltip(skill, _viewing if looking else {})
	# PROPOSAL labels for the real action and payment.
	var cost := FieldGuide.payment(combat, comb, skill)
	FieldGuide.skill_mark(action, skill, spends_secondary, cost)
	if not looking and cost != "":
		tip = cost + "\n" + tip
	if not looking and action.disabled and wasted == "":
		var reason := "Another turn" if not player_turn or looking else ("Action resolving" if busy else "Action spent")
		if combat != null and not comb.is_empty() and not combat.can_afford_skill(comb, skill):
			reason = "Forgotten" if combat._is_forgotten(comb, skill) else cost
		if reason != "":
			tip = reason + "\n" + tip
	var paying := _gate_up(action, comb, skill)
	if paying > 0:
		tip = "Your %s is spent - this will use %s.\n\n%s" % [
			Stats.gate_name(skill.spell_slot_level), Stats.gate_name(paying), tip]
	if wasted != "":
		tip = "%s\n\n%s" % [wasted, tip]
	# A spell in somebody's belly (Gate Devour, Combat "Devouring"): an X over it, and that is all it says (the designer,
	# 2026-11-27: "An X appears on the skill's icon and the preview changes into 'Devoured by Erysichthon'").
	var devourer: Dictionary = combat.devoured_by(comb, skill) if combat != null and not comb.is_empty() else {}
	_mark_devoured(action, not devourer.is_empty())
	if not devourer.is_empty():
		tip = "Devoured by %s" % devourer.get("name", "something")
	action.tooltip_text = TooltipText.wrap(tip)
	clear_action_button_connections(action)
	# Pressable or not, it can be looked at: a greyed-out button does not press,
	# so its clicks are caught here and turned into a look. See _look_at.
	action.set_meta(SKILL_META, skill_key)
	# Wired once per button, remembered here by the button itself rather than
	# by a mark on it - a copied button carries the mark but not the wire.
	if not _look_wired.has(action.get_instance_id()):
		action.gui_input.connect(_on_action_gui_input.bind(action))
		_look_wired[action.get_instance_id()] = true
	if not looking:
		action.pressed.connect(func():
			# A Combined Load asks which two loads first (open_ammo_picker).
			if skill.combines_ammo and ammo_of(comb).size() >= 2:
				open_ammo_picker(comb, spends_secondary)
				return
			# An item either action could pay for, with both still there:
			# which one is the player's to say (open_slot_picker).
			if showing_panel == SkillPanel.ITEMS and item_slot_is_a_choice(comb, skill):
				open_slot_picker(comb, skill_key)
				return
			controller.set_selected_skill(skill_key, spends_secondary)
			controller.begin_target_selection()
			)


func _clear_technique_mark(action: Button):
	if str(action.get_meta(SKILL_META, "")).begins_with("trial_"):
		var mark := action.get_node_or_null(SkillLook.BADGE) as Label
		if mark:
			action.remove_child(mark)
			mark.queue_free()


func _empty_action(action: Button, skill_used: bool = true):
	_clear_technique_mark(action)
	if action.has_node("CostMark"):
		action.get_node("CostMark").hide()
	# Pressable-looking or not by the same rule as a filled one, so an empty
	# slot does not stand out from its row; with nothing wired, pressing it
	# does nothing either way.
	var player_turn = controller.player_turn if controller != null else false
	var busy = controller != null and (controller.action_locked or not controller.is_idle())
	action.disabled = player_turn == false or skill_used or busy or is_viewing_other()
	action.icon = null
	action.tooltip_text = ""
	SkillLook.decorate(action, null)
	if action.theme_type_variation == SkyLook.SLOT_BUTTON:
		SkyLook.ring_slot(action, Color.TRANSPARENT)
	else:
		SkyLook.ring_plain_slot(action, Color.TRANSPARENT)
	_gate_up(action, {}, null)
	_mark_devoured(action, false)
	var key_mark = action.get_node_or_null(HOTKEY_MARK)
	if key_mark != null:
		key_mark.visible = false
	clear_action_button_connections(action)
	action.set_meta(SKILL_META, "")
	# Only as many slots as are full: an empty one looks like something missing.
	action.visible = false


## The X over a slot whose spell is in somebody's belly (Gate Devour, Combat "Devouring") - made the first time it is needed.
const DEVOURED_MARK := "DevouredMark"


func _mark_devoured(action: Button, devoured: bool):
	var mark := action.get_node_or_null(DEVOURED_MARK) as Label
	if mark == null:
		if not devoured:
			return
		mark = Label.new()
		mark.name = DEVOURED_MARK
		mark.text = "X"
		mark.mouse_filter = Control.MOUSE_FILTER_IGNORE
		mark.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		mark.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		mark.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		mark.add_theme_font_size_override(&"font_size", 34)
		mark.add_theme_color_override(&"font_color", Color("ff4d4d"))
		mark.add_theme_color_override(&"font_outline_color", Color(0, 0, 0, 0.9))
		mark.add_theme_constant_override(&"outline_size", 8)
		action.add_child(mark)
	mark.visible = devoured


func _finish_action_panel():
	var player_turn = controller.player_turn if controller != null else false
	$Actions/EndTurnButton.disabled = !player_turn or is_viewing_other()


## --- Casting through a higher gate ---
##
## A spell can always be cast through a higher gate than its own once its own
## has run dry - a World spell through Hermes - and that spends the rarer
## casting. Worth knowing before pressing it rather than finding out from the
## counters afterwards, so the button says so: a small arrow and the paying
## gate's initial, in that gate's colour, in the corner.

const GATE_UP := "GateUp"


## Marks `action` if casting `skill` now would take a higher gate than its own,
## and takes the mark off otherwise. Returns the gate it would take, or 0.
func _gate_up(action: Button, comb: Dictionary, skill: SkillDefinition) -> int:
	var paying := 0
	if skill != null and not comb.is_empty() and combat != null and skill.spell_slot_level > 0 \
			and not combat.casts_without_gates(comb) and combat.spares_left(comb, skill) <= 0:
		var through = combat.slot_available_for(comb, skill.spell_slot_level)
		if through > skill.spell_slot_level:
			paying = through
	var mark: Label = action.get_node_or_null(GATE_UP)
	if paying == 0:
		if mark != null:
			mark.visible = false
		return 0
	if mark == null:
		mark = Label.new()
		mark.name = GATE_UP
		mark.add_theme_font_size_override("font_size", 11)
		mark.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.95))
		mark.add_theme_constant_override("outline_size", 4)
		mark.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		mark.mouse_filter = Control.MOUSE_FILTER_IGNORE
		action.add_child(mark)
		mark.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
		mark.offset_left = -30
		mark.offset_right = -3
		mark.offset_top = 0
		mark.offset_bottom = 16
	mark.text = "↑" + Stats.short_gate_name(paying).left(1)
	mark.add_theme_color_override("font_color", Stats.gate_colour(paying))
	mark.visible = true
	return paying


## --- The spell shelves ---

## The Spells panel, one shelf per gate, in place of the grid. See SpellShelves.
var _shelves: SpellShelves = null
## A clean copy of an action button, taken before anything was hung on the
## grid's, for the shelves to make theirs from.
var _slot_template: Button = null
## Whether the shelves are up for skills too many for the grid, all on one
## untagged shelf, rather than for spells.
var _shelved_flat := false


func _build_shelves():
	if _shelves != null:
		return
	var grid: GridContainer = $Actions/ActionsPanel/ActionsGrid
	_slot_template = grid.get_child(0).duplicate(0)
	# The grid can already have been filled by the time this runs - the battle
	# sets itself up around the HUD - and a copy carries whatever was on it:
	# a badge, a number, markers saying it was wired. None of it belongs on a
	# new button.
	for child in _slot_template.get_children():
		_slot_template.remove_child(child)
		child.free()
	for meta in _slot_template.get_meta_list():
		_slot_template.remove_meta(meta)
	SkillLook.decorate(_slot_template, null)
	_slot_template.icon = null
	_slot_template.tooltip_text = ""
	_slot_template.visible = true
	_shelves = SpellShelves.new()
	# Exactly the grid's size, so the panel does not change shape when the
	# switch is pressed; what does not fit scrolls.
	_shelves.custom_minimum_size = grid.get_combined_minimum_size()
	$Actions/ActionsPanel.add_child(_shelves)


## Whether the shelves are what the action panel is showing.
func showing_shelves() -> bool:
	return _shelves != null and _shelves.visible


func _set_shelved(on: bool):
	if not on:
		_shelved_flat = false
	if _shelves == null:
		return
	_shelves.visible = on
	$Actions/ActionsPanel/ActionsGrid.visible = not on


func _fill_shelves(comb: Dictionary, spells: Array, used: bool, as_secondary: bool, flat: bool = false):
	_shelves.build(spells, comb, _slot_template, "%s/%s/%s" % [comb.get("id", -1), as_secondary, flat], flat)
	var shown := _shelves.buttons()
	var keys := _shelves.keys()
	var tags := SkillLook.tags_for(keys.map(func(key): return SkillDatabase.skills.get(key)))
	for i in shown.size():
		if i < 9:
			_hotkey_mark(shown[i], i + 1)
		_fill_action(shown[i], keys[i], used, as_secondary, tags[i])
	_finish_action_panel()


## Every button the action panel is offering right now, in the order the keys
## 1-9 count them: the grid's slots, or the shelves' spells.
func action_buttons() -> Array:
	if showing_shelves():
		return _shelves.buttons()
	return $Actions/ActionsPanel/ActionsGrid.get_children()


## The gate counters beside the skill tabs: one tag per gate the one on show
## can cast through, with the castings left as dots. Hidden for anyone with no
## gates at all, so a swordsman's HUD isn't carrying empty gauges around - and
## while the spell shelves are up, which carry the same tags at their starts.
func _update_spell_slots(comb):
	var row = $Actions/SpellSlots
	if comb == null or comb.is_empty() or exploration_mode:
		row.visible = false
		return
	var slots = comb.get("spell_slots", [])
	var maximums = comb.get("max_spell_slots", [])
	var wanted := []
	for level in range(1, maximums.size()):
		if maximums[level] > 0:
			wanted.append(level)
	# Rebuilt only when the gates themselves change; otherwise each tag is told
	# its new count, so hovering one does not lose its tooltip every refresh.
	var have := row.get_children().filter(func(child): return child is GateTag).map(func(tag): return tag.level)
	if have != wanted:
		for child in row.get_children():
			row.remove_child(child)
			child.queue_free()
		for level in wanted:
			var tag := GateTag.new()
			tag.name = "Gate%d" % level
			# Past a few, a letter and its marks, and the name on hovering: at the top levels the row once ran off behind the log.
			tag.compact = wanted.size() > GATES_NAMED_IN_FULL
			row.add_child(tag)
	for tag in row.get_children():
		if tag is GateTag:
			var level: int = tag.level if tag.level > 0 else int(String(tag.name).trim_prefix("Gate"))
			tag.show_gate(level, slots[level] if level < slots.size() else 0, maximums[level] if level < maximums.size() else 0)
	# A shelf of skills too many for the grid carries no gate tags, so the
	# counters stay.
	row.visible = not wanted.is_empty() and not (showing_shelves() and not _shelved_flat)
	_seat_gate_row.call_deferred()


## How many gates still say their names in full.
const GATES_NAMED_IN_FULL := 5
## Where the row's foot stays, so that a second line goes up rather than down over the tabs.
const GATE_ROW_FOOT := 32.0


func _seat_gate_row():
	if not is_inside_tree():
		return
	var row: Control = $Actions/SpellSlots
	row.offset_top = GATE_ROW_FOOT - row.get_combined_minimum_size().y
	row.offset_bottom = GATE_ROW_FOOT


func clear_action_button_connections(action: Button):
	var connections = action.pressed.get_connections()
	for connection in connections:
		action.pressed.disconnect(connection.callable)


## Builds the full hover tooltip for a skill's action button: its name, the
## author-written description (if any), and an auto-generated stats summary
## read straight from the skill's actual data - so the numbers shown can
## never drift out of sync with what the skill really does.
## What a skill does, as the action panel says it.
##
## `in_the_hands_of` asks what it would be worth for somebody other than whoever
## is currently acting - which is what a character sheet wants, since the whole
## point of reading an enemy's sheet is knowing what *they* hit for rather than
## what you would hit for with their skill.
func build_skill_tooltip(skill: SkillDefinition, in_the_hands_of: Dictionary = {}) -> String:
	var was_subject = _tooltip_subject
	_tooltip_subject = in_the_hands_of
	var built = _build_skill_tooltip(skill)
	_tooltip_subject = was_subject
	return built


## The same, with no fight on - the spells being prepared, a sheet opened on a map (the designer, 2026-11-07: the preview
## "can only see the description not the usual details you can see in fight"). Whatever only a fight knows (uses left, a
## spare casting, a passive's grant) is left out.
static func details_of(skill: SkillDefinition, in_the_hands_of: Dictionary = {}) -> String:
	var builder = (load("res://ui/combat_ui.gd") as GDScript).new()
	var text: String = builder.build_skill_tooltip(skill, in_the_hands_of)
	builder.free()
	return text


func _build_skill_tooltip(skill: SkillDefinition) -> String:
	var lines: Array[String] = [skill.name]
	if skill.description != "":
		lines.append(skill.description)
	lines.append("")
	if skill.declared:
		lines.append("Declared: announcing it is free; it lands where it was aimed at the start of your next turn once the other side have all had one, and spends that turn's action")
		if skill.can_be_hacked():
			lines.append("Hackable: Hack can pick it apart while it is wound up")
	if skill is GateNadeDefinition and skill.cast != null:
		lines.append("Gate Nade: casts %s with no gate opened - for anybody who knows it or could learn it" % skill.cast.name)
	if skill.spell_slot_level > 0:
		lines.append("Costs: %s, or any higher gate" % Stats.short_gate_name(skill.spell_slot_level))
	# Which of the two actions a turn gives you this spends. It decides
	# whether a skill can be used alongside another one, which is worth
	# knowing before choosing it rather than after.
	#
	# For a consumable it depends on who is holding it: somebody with
	# items_as_secondary - Cyrus - can spend a bottle from either slot, where
	# everybody else spends their main action on one. Reading the flag off the
	# skill alone told Cyrus his own bottles cost him his turn.
	#
	# "Main or Secondary" because either is true depending on what is left of
	# the turn; which one it actually takes is decided by
	# _consumable_spends_secondary, and it reaches for the secondary first.
	var action_slot = "Secondary" if skill.is_secondary else "Main"
	# And whose passive says so, when one does - so "or Secondary" on Cyrus's
	# Run is traced to Light Footed on his sheet rather than being a mystery.
	var holder := _caster()
	if not skill.is_secondary and combat != null and not holder.is_empty():
		var granted_by: PassiveDefinition = null
		if skill is ItemDefinition:
			granted_by = combat.items_as_secondary_from(holder)
			if granted_by == null and combat.is_gate_nade(skill):
				granted_by = combat.gate_nades_as_secondary_from(holder)
			if granted_by == null and combat.items_as_secondary(holder):
				action_slot = "Main or Secondary"
		else:
			var key = SkillDatabase.skills.find_key(skill)
			granted_by = combat.secondary_grant_from(holder, key if key != null else "")
		if granted_by != null:
			action_slot = "Main, or Secondary through %s" % granted_by.name
	lines.append("Action: %s" % action_slot)
	# Only so often a short rest: how often at their level, and how many are left.
	if skill.uses_per_short_rest > 0:
		var most := Combat.uses_a_rest(holder, skill) if not holder.is_empty() else skill.uses_per_short_rest
		var left: int = combat.uses_left(holder, skill) if combat != null and not holder.is_empty() else most
		lines.append("Uses: %d of %d left until a short rest" % [left, most])
	# Paid for by a spare casting of theirs before any gate (Devotion).
	if combat != null and not holder.is_empty() and not (skill is ItemDefinition) and combat.spares_most(holder) > 0 \
			and combat.active_passives(holder).any(func(passive): return passive.spare_casting_spells.has(SkillDatabase.skills.find_key(skill))):
		lines.append("%s: %d of %d left, spent before a gate" % [combat.spares_name(holder), combat.spares_left(holder, skill), combat.spares_most(holder)])
	# Reaching only so many (Sleep).
	if skill.up_to_a_total > 0.0:
		lines.append("Those with the least %s first, until theirs adds up to %s times its user's" % [Stats.stat_name(skill.contest_stat), String.num(skill.up_to_a_total, 2)])
	# Held on a tether (Combat "Tethers"): how big, and how fast it goes.
	var tactical: bool = _tooltip_subject.get("in_battle",combat != null and not exploration_mode)
	var detail := Combat.Grove.detail(skill,tactical)
	if detail != "":
		lines.append(detail)
	if skill.tethered:
		lines.append("How long a skill persists if its tether remains unharmed. 1 round = 6 seconds")
	var current: Dictionary = _tooltip_subject.get("tether",{}) if tactical else Combat.Grove.find(Combat.skill_key_of(skill),_tooltip_subject.get("key",""))
	if current.has("clock") and current.skill == Combat.skill_key_of(skill):
		lines.append(Combat.Grove.live_detail(current,tactical))
	lines.append("Range: %d-%d, %s" % [skill.min_range, skill.max_range, "melee" if skill.melee else "ranged"])
	if skill.uses_stat_contest:
		# A graze keeps the damage at half strength and drops everything else,
		# so a skill carrying no damage at all does nothing whatever to whoever
		# shrugs it off - and saying "half damage" of Blind names a number that
		# was never there.
		var hurts := false
		for contested in skill.all_effects():
			if contested != null and contested.type == EffectDefinition.EffectType.DAMAGE:
				hurts = true
		var beaten_by = "the caster's %s" % Stats.stat_name(_scaling_stat(skill))
		if skill is ItemDefinition:
			beaten_by = "%d" % skill.item_power
		lines.append("Lands on anyone with %s below %s. %s" % [
			Stats.stat_name(skill.contest_stat), beaten_by,
			"Everyone else takes it with 50% Damage Mitigation, and none of the rest." if hurts
				else "Everyone else shrugs it off entirely."
		])
	elif not _only_lies_there(skill):
		lines.append("Hit chance: %d%%" % skill.accuracy)
	# Which attribute the numbers on this skill are worked out from, so the
	# panel says why the same Wildfire is worth more in one pair of hands than
	# another - and which stat to raise if you want it to hurt more.
	#
	# Only when something on it actually scales: every skill carries a scaling
	# stat whether it uses one or not, so Blind and Stealth would otherwise
	# advertise a Mystic that does nothing for them.
	if _scales_off_the_caster(skill):
		var moved_by = _scaling_moved_by()
		var through := ""
		if moved_by != null:
			through = ", through %s" % moved_by.name
		elif Combat.is_spell(skill):
			# Every spell of theirs alike (CombatantDefinition.spellcasting_stat).
			through = " - the caster's spellcasting stat"
		lines.append("Scales with: %s%s" % [Stats.stat_name(_scaling_stat(skill)), through])
	if skill.deals_damage and skill.ignores_defense > 0:
		lines.append("Ignores %d%% of the target's Defense" % mini(skill.ignores_defense, 100))
	lines.append("Targets: %s" % ("Things on the map" if skill.throws_only_things else "The ground" if _only_lies_there(skill) else "Everyone caught in it" if skill.affects_both_sides else ("Allies" if skill.targets_ally else "Enemies")))
	# A melee blow's area is as big as whoever swings it (Combat.aoe_radius_of).
	var radius: int = skill.aoe_radius
	var shape: int = skill.aoe_shape
	if combat != null and combat.has_method("aoe_radius_of"):
		radius = combat.aoe_radius_of(_caster(), skill)
		shape = combat.aoe_shape_of(_caster(), skill)
	if radius > 0:
		lines.append("Area: %s" % describe_aoe_shape(skill, radius, shape))
		if radius != skill.aoe_radius:
			lines.append("(%s by their size)" % ("grown" if radius > skill.aoe_radius else "shrunk"))
	# What spreads from whoever it lands on (Combat.splash_reach_of).
	var blast: int = combat.splash_reach_of(_caster(), skill) if combat != null and not _caster().is_empty() else 0
	if blast > 0:
		lines.append("Blast: Radius %d round whoever it lands on" % blast)
	if skill.respects_blocking:
		lines.append("Requires a clear line of sight")
	if skill.is_reactive:
		lines.append("%s: goes off when %s" % ["Reaction only" if skill.reaction_only else "Reactive", skill.describe_triggers()])
	# What it does with the things on the map, in a fight of the throwing trial (ThingsTrial).
	if combat != null and combat.things_trial != null:
		lines.append_array(combat.things_trial.said_of_move(skill, _caster()))
	if skill.all_effects().size() > 0:
		lines.append("")
		lines.append("Effects:")
		for effect in skill.all_effects():
			var line = "- " + describe_effect(effect, skill)
			if effect.applies_to_caster:
				# Otherwise a skill aimed at an enemy reads as though the buff
				# on the end of it lands on them.
				line += " (on yourself)"
			lines.append(line)
	return "\n".join(lines)


## Whether all `skill` does is leave something on the ground, a zone or a trap: aimed at nobody, with nothing to miss. Whom it then
## does it to is said with its effects.
static func _only_lies_there(skill: SkillDefinition) -> bool:
	var effects: Array = skill.all_effects()
	return not skill.deals_damage and not skill.uses_stat_contest and not effects.is_empty() and effects.all(func(effect):
		return effect != null and effect.type in [EffectDefinition.EffectType.ZONE, EffectDefinition.EffectType.TRAP])


## Whether any of `skill`'s numbers are worked out from the caster's scaling
## stat - damage, a heal, a tick, or the slam at the end of a shove.
##
## An item never does: what is written on the bottle is what it is worth
## whoever uncorks it, which is why ItemDefinition hides the field entirely.
func _scales_off_the_caster(skill: SkillDefinition) -> bool:
	if skill == null or skill is ItemDefinition:
		return false
	for effect in skill.all_effects():
		if effect == null:
			continue
		match effect.type:
			EffectDefinition.EffectType.DAMAGE, \
					EffectDefinition.EffectType.HEAL, \
					EffectDefinition.EffectType.DAMAGE_OVER_TIME:
				return true
			EffectDefinition.EffectType.PUSH:
				# A shove that does not hurt is just a shove.
				if effect.damage_modifier > 0.0:
					return true
			EffectDefinition.EffectType.ZONE:
				# Ground that hurts or mends does it by whoever laid it.
				if effect.zone_turn_damage > 0.0 or effect.zone_heals:
					return true
			EffectDefinition.EffectType.CONDITION:
				# Stunned and Blinded burn nobody; Burn and Poisoned do, and
				# what they tick for comes off whoever inflicted them.
				if effect.condition_dot_strength() > 0.0:
					return true
	return false


## `radius` and `shape`, given, in place of the skill's own (a blow grown with its user).
func describe_aoe_shape(skill: SkillDefinition, radius: int = -1, shape: int = -1) -> String:
	if radius < 0:
		radius = skill.aoe_radius
	if shape < 0:
		shape = skill.aoe_shape
	match shape:
		SkillDefinition.AoEShape.LINE:
			return "Line, length %d, width %d" % [radius, skill.aoe_width]
		SkillDefinition.AoEShape.CONE:
			return "Cone, length %d" % radius
		_:
			return "Radius %d" % radius


## How long an effect lasts, as a preview says it: the turns it is on whoever it
## lands on (Combat.turns_stored) - theirs, N of them - and which end of a turn
## it goes at: as the last of them ends, or as the one after starts, which is
## what decides whether it is still there when they next act. On the user
## themselves it has the rest of this turn as well.
func _how_long(duration: int, at_start: bool, on_self: bool = false) -> String:
	var turns = Combat.turns_stored(duration, at_start)
	if at_start:
		if turns <= 0:
			return "until their next turn starts"
		return "for %d of their turns, gone as the next starts" % turns
	if on_self:
		return "for the rest of this turn and %d more" % turns
	return "for %d of their turns, gone as the last ends" % turns


## What a DEVOUR effect takes, in a line (Combat "Devouring"): Chomp's main stat, Feast's maximum health and first item, Gate
## Devour's spell.
func _devour_line(effect: EffectDefinition) -> String:
	if effect.devour_spell:
		return "Swallows the spell they are casting into its belly: they cannot cast it until the belly is torn open"
	var takes: Array[String] = []
	if effect.devour_stat > 0:
		takes.append("%d of their main stat (never below %d, or %d%% of it)" % [effect.devour_stat, effect.devour_stat_floor,
			roundi(effect.devour_stat_floor_share * 100.0)])
	if effect.devour_health > 0:
		takes.append("%d of their maximum health (never below %d%% of it)" % [effect.devour_health, roundi(effect.devour_health_floor_share * 100.0)])
	if effect.devour_item:
		takes.append("the first item they have ready")
	if takes.is_empty():
		return "Devours nothing"
	return "Devours %s, into its belly - until it is torn open, or the fight ends" % (takes[0] if takes.size() == 1 \
		else "%s and %s" % [", ".join(takes.slice(0, takes.size() - 1)), takes[-1]])


func describe_effect(effect: EffectDefinition, skill: SkillDefinition = null) -> String:
	match effect.type:
		EffectDefinition.EffectType.DAMAGE:
			# What it will actually take off, worked out against the enemies
			# standing on the board - "Intellect x1.5" is the rule behind the
			# number, and the number is what the decision is made on.
			# What the skill is worth before any defence is taken off it. It
			# used to be worked out against every enemy on the board and shown
			# as the spread, which read as the skill rolling dice rather than
			# as the targets differing.
			# Turned on the caster, the target is settled - their defence and
			# their resistance are both known - so the panel says what it will
			# cost rather than what it is worth. "Base" is dropped, because it
			# is the word that promises a figure still to be soaked.
			if effect.applies_to_caster:
				var on_self = _damage_to_self(skill, effect)
				if on_self >= 0:
					return "Damage: %d %s" % [on_self, Damage.type_name(effect.damage_type).to_lower()]
			var swing = _base_damage(skill)
			if swing >= 0:
				return "Base Damage: %d %s" % [swing, Damage.type_name(effect.damage_type).to_lower()]
			return "Base Damage: %s" % Damage.type_name(effect.damage_type).to_lower()
		EffectDefinition.EffectType.HEAL:
			# Reads like the damage line, because it is worked out the same way -
			# with any share of their own health on top (heal_share_of_health).
			var mended = 0 if effect.heals_share_only else _heal_amount(skill, effect)
			var share := ""
			var caster = _caster()
			var share_of: float = Combat.heal_share_of(caster, skill, effect) if not caster.is_empty() else effect.heal_share_of_health
			if share_of > 0.0:
				share = "%d%% of %s health" % [roundi(share_of * 100), "their own" if effect.applies_to_caster else "their"]
				if effect.share_doubled_on_wounded:
					share += " (+100% Output Efficiency the first time on a foe at half health)"
				if mended <= 0:
					return "Heal: %s" % share
			if mended >= 0:
				return "Heal: %d%s" % [mended, (" + " + share) if share != "" else ""]
			return "Heal: %d-%d" % [effect.min_amount, effect.max_amount]
		EffectDefinition.EffectType.STAT_MODIFIER:
			var sign_str = "+" if effect.modifier_amount >= 0 else ""
			return "%s%d %s %s" % [sign_str, effect.modifier_amount, Stats.word_for(effect.stat), _how_long(effect.duration, effect.wears_off_at_start, effect.applies_to_caster)]
		EffectDefinition.EffectType.UPGRADE_ELEMENT:
			# Named rather than described in the abstract, because "the upgraded
			# form" means nothing until you know fire becomes plasma.
			var pairs: Array = []
			for base in Damage.UPGRADES:
				pairs.append("%s to %s" % [Damage.type_name(base),
					Damage.type_name(Damage.UPGRADES[base])])
			return "Raises the element of their next damaging spell (%s), %s" % [
				", ".join(pairs), _how_long(effect.duration, effect.wears_off_at_start, effect.applies_to_caster)]
		EffectDefinition.EffectType.RESISTANCE:
			# A resistance raised is Damage Mitigation, one lowered Output Efficiency against them (the designer, 2026-11-17).
			var element_named := Damage.type_name(effect.damage_type).to_lower()
			var lasting := _how_long(effect.duration, effect.wears_off_at_start, effect.applies_to_caster)
			if effect.modifier_amount > 0:
				return "%d%% Damage Mitigation against %s %s" % [effect.modifier_amount, element_named, lasting]
			return "+%d%% Output Efficiency for %s against them %s" % [-effect.modifier_amount, element_named, lasting]
		EffectDefinition.EffectType.MOVEMENT_CLASS:
			var moving_as = Stats.movement_class_name(effect.movement_class).to_lower()
			if effect.movement_class == 1:
				return "Moves as flying %s: over what blocks a walker, and across rough ground as though it were flat" % _how_long(effect.duration, effect.wears_off_at_start, effect.applies_to_caster)
			return "Moves as %s %s" % [moving_as, _how_long(effect.duration, effect.wears_off_at_start, effect.applies_to_caster)]
		EffectDefinition.EffectType.DAMAGE_OVER_TIME:
			# Per turn and in total, because a wound that ticks for 6 over 4 turns
			# is a different decision from one that ticks for 20 once.
			var ticks = _tick_figure(skill, effect.damage_type, effect.damage_modifier * Combat.enemy_share_of(_caster(), skill),
				effect.applies_to_caster)
			if ticks >= 0:
				return "Damage over time: %s%d %s a turn %s" % [
					"" if effect.applies_to_caster else "base ",
					ticks, Damage.type_name(effect.damage_type).to_lower(), _how_long(effect.duration, effect.wears_off_at_start, effect.applies_to_caster)
				]
			return "Damage over time: %d-%d %s %s" % [
				effect.min_amount, effect.max_amount, Damage.type_name(effect.damage_type).to_lower(), _how_long(effect.duration, effect.wears_off_at_start, effect.applies_to_caster)
			]
		EffectDefinition.EffectType.DISPEL:
			var scope_str = "all"
			if effect.dispel_scope == EffectDefinition.DispelScope.BUFFS_ONLY:
				scope_str = "buff"
			elif effect.dispel_scope == EffectDefinition.DispelScope.DEBUFFS_ONLY:
				scope_str = "debuff"
			var stat_str = Stats.word_for(effect.dispel_stat) if effect.dispel_stat != "" else "all"
			return "Dispels %s %s effects" % [scope_str, stat_str]
		EffectDefinition.EffectType.CONDITION:
			if effect.condition == null:
				return "Inflicts a condition (none assigned)"
			# As it lands in these hands, at their level: a rank's stronger condition, its turns and how hard it burns (SkillRank).
			# Burning Shot said its first burn at 32 and Corrosive Round only Corroded at 41 (found 2026-12-25).
			var ranked_turns := 0
			if skill != null:
				effect = Combat.ranked_condition_effect(_caster(), skill, effect)
				ranked_turns = Combat.rank_duration(_caster(), skill)
			# The skill's own duration when it sets one, so the tooltip says what
			# this skill actually lands rather than what the condition says on
			# its own - those are allowed to differ now.
			var how_long = _how_long(ranked_turns if ranked_turns > 0 else (effect.condition_duration if effect.condition_duration > 0 else effect.condition.duration),
				effect.condition.wears_off_at_start, effect.applies_to_caster)
			# No count of its own: the tether's as long as it holds; down till they get up.
			if effect.held_by_tether and skill != null and skill.tethered:
				how_long = "for as long as the tether holds"
			elif effect.condition.getting_up_share > 0.0:
				how_long = "until they get up"
			# A condition describes itself in words - "a strong DOT" - which says
			# how it compares to other conditions but not what it costs you here.
			# The number belongs beside it, worked out from whoever is holding
			# the skill, the same way the skill's own damage line is.
			var says = Combat.condition_said(effect.condition)
			var burning = _condition_tick(effect, skill)
			if burning != "":
				says += " (%s)" % burning
			return "Inflicts %s %s: %s" % [
				effect.condition.display_name, how_long, says
			]
		EffectDefinition.EffectType.PUSH:
			# A collision is worked out from the shover now, the same as any
			# other hit, so it is quoted the same way: the base figure, before
			# whoever lands takes their defence and resistances off it. It used
			# to print the effect's own min-max pair, which since the change is
			# only the fallback for a shove with no skill behind it - and a
			# skill quoting its fallback is quoting a number it will not use.
			var push_str = "Pushes target back %d tile(s)" % effect.knockback_distance
			# Not only a wall: a shove stopped by another body hurts them both,
			# and the map edge counts too.
			var slam = _collision_damage(skill, effect)
			if slam > 0:
				push_str += ", for a base %d %s on collision" % [
					slam, Damage.type_name(effect.damage_type).to_lower()]
			elif effect.max_amount > 0:
				push_str += ", dealing %d-%d damage on collision" % [effect.min_amount, effect.max_amount]
			return push_str
		EffectDefinition.EffectType.PULL:
			return "Pulls target towards caster, up to %d tile(s)" % effect.knockback_distance
		# These three had no words at all, so Run, Guard, Stealth and Study ended
		# their previews on a bare "-".
		EffectDefinition.EffectType.STAT_MULTIPLIER:
			# "x2" rather than the "x2.0" a float prints as.
			var times = effect.stat_multiplier
			var shown = str(int(times)) if is_equal_approx(times, roundf(times)) else str(times)
			return "x%s %s %s" % [shown, Stats.word_for(effect.stat), _how_long(effect.duration, effect.wears_off_at_start, effect.applies_to_caster)]
		EffectDefinition.EffectType.HIDE:
			return "Slips out of sight, if no enemy can see them - until one can"
		EffectDefinition.EffectType.INVISIBLE:
			if effect.unnoticed_until_acting:
				return "Nobody notices them, even in plain view, until they do anything at all - or nobody on their side is left in sight"
			return "Turns them invisible, even in plain view - until they do something to an enemy, or nobody on their side is left in sight"
		EffectDefinition.EffectType.CANCEL_CASTING:
			return "Cancels the spell they are casting: none of it happens, and their action is lost, though not their gate"
		EffectDefinition.EffectType.GROW:
			if effect.shrinks:
				return "Makes them a size smaller, for as long as the tether holds"
			return "Makes them a size bigger %s, if there is room" % ("for the rest of the fight" if effect.duration <= 0 else "for %d turn%s" % [effect.duration, "" if effect.duration == 1 else "s"])
		EffectDefinition.EffectType.SUMMON:
			var called: CombatantDefinition = CombatantDatabase.combatants.get(effect.summons)
			var named: String = called.name if called != null else effect.summons
			if effect.wall_length > 0:
				# Phantom Wall is believed in; Wall of Stone is really there.
				var believed: bool = called is BattleObjectDefinition and (called as BattleObjectDefinition).illusion
				return "Puts up a %s up to %d tiles long, from where you click to where you click next, straight or diagonal: %s" % [named, Combat.wall_length(effect),
					"only the other side believes in it" if believed else "it is really there, and stops both sides"]
			if effect.summon_as_images:
				return "Puts %d images of a %s round where it is aimed: the other side takes them for real, one hit shatters each%s" % [
					effect.summon_count, named, ", and whoever sees them arrive loses some nerve" if effect.summon_shakes > 0 else ""]
			return "Calls up %s on the tile aimed at, to fight on your turn%s" % [
				called.name if called != null else effect.summons, " - as strong as you" if effect.with_summoners_attributes else ""]
		EffectDefinition.EffectType.COMMAND:
			return "Your summon moves and acts now; then the turn is yours again"
		EffectDefinition.EffectType.LOOT:
			return "Takes everything a fallen enemy beside you carried, and whatever they wore into the stash"
		EffectDefinition.EffectType.DRAW:
			return "Takes one thing out of your pouch and puts it on your baldric, ready to use"
		EffectDefinition.EffectType.PULL_LEVER:
			return "Pulls the lever beside you: its water goes, or comes back, over two rounds"
		EffectDefinition.EffectType.TRAP:
			var trap := "A hidden trap" if effect.trap_field_radius == 0 else "Hidden traps on every free tile within %d" % effect.trap_field_radius
			var held := (": whoever of the other side steps in is %s" % effect.trap_holds_with.display_name.to_lower()) if effect.trap_holds_with != null else ""
			var burst := (", and it bursts for x%s within %d" % [String.num(effect.trap_burst_modifier * Combat.enemy_share_of(_caster(), skill), 2), effect.trap_burst_radius]) if effect.trap_burst_modifier > 0.0 else ""
			return trap + held + burst
		EffectDefinition.EffectType.FAMILIAR:
			return "Outside a fight only: a familiar in the shape of the map's animal, steered and seen through while the party waits - through small gaps, unnoticed but close up, felt by magic sensors"
		EffectDefinition.EffectType.DISPEL_MAGIC:
			return "Ends what spells did to the one it lands on, theirs or the other side's - or a spell's zone, aimed at its ground. Cast through any gate from its own down: it reaches only what came through that gate or a shallower one"
		EffectDefinition.EffectType.ZONE:
			var whose: String = ["your side", "the other side", "anybody"][clampi(effect.zone_for, 0, 2)]
			var does := []
			if effect.zone_false_ground:
				does.append("the other side takes it for deadly and will not step on it, though it does nothing")
			if effect.zone_condition != null:
				does.append("%s standing in it is %s" % [whose, effect.zone_condition.display_name.to_lower()])
			if effect.zone_costly:
				does.append("every step in it costs twice" + (", but not for fliers" if effect.zone_cost_spares_fliers else ""))
			# Only walking it hurts (Caltrops).
			if effect.zone_only_steps:
				does.append("%s x%s %s damage at each step onto it%s" % ["anybody takes" if effect.zone_hurts_everybody else "the other side take",
					String.num(Combat.ground_modifier_of(_caster(), skill, effect), 2), Damage.type_name(effect.damage_type).to_lower(), ", but not fliers" if effect.zone_harm_spares_fliers else ""])
			elif effect.zone_turn_damage > 0.0:
				does.append("%s %s damage as their turn starts in it" % ["anybody takes" if effect.zone_hurts_everybody else "the other side take", Damage.type_name(effect.damage_type).to_lower()])
			if effect.zone_heals:
				does.append("your side are mended as their turn starts in it")
			if effect.zone_hurts_each_step and not effect.zone_only_steps:
				does.append("and at every step anybody takes in it")
			if effect.zone_leaves_conditions:
				does.append("what it hurts it leaves burning")
			if effect.zone_melee_sweeps:
				does.append("a melee blow on anybody in it carries them to its edge, and any shove goes that much further")
			if effect.zone_blows_out:
				does.append("anybody who starts or ends a turn in it is blown out")
			if effect.zone_follows_caster:
				does.append("it goes where you go")
			if effect.zone_moves:
				does.append("you can move it with a secondary action")
			if effect.zone_one_at_a_time:
				does.append("only one at a time")
			var how_long := "for as long as the tether holds" if skill != null and skill.tethered else "for %d of your turns" % effect.zone_turns
			return "Stays on the ground %s: %s" % [how_long, ", ".join(does)]
		EffectDefinition.EffectType.UNVEIL:
			return "Whoever it lands on, invisible or hidden, is seen"
		EffectDefinition.EffectType.MOVE_ZONE:
			return "Moves what you laid, up to %d tiles from where it is" % (skill.max_range if skill != null else 0)
		EffectDefinition.EffectType.MOVE_IMAGE:
			return "Sends the double they made there"
		EffectDefinition.EffectType.DISGUISE:
			return "Puts on a disguise that fits, and walks in plain sight"
		EffectDefinition.EffectType.CATALYST:
			return "Every lingering condition of yours, on every enemy, goes off at once - all it had left, with +%d%% Output Efficiency - then starts again" % roundi((effect.catalyst_times - 1.0) * 100.0)
		EffectDefinition.EffectType.SWALLOW:
			return "Swallows whoever it has hold of, whole - digested in %d of its turns unless they get out" % maxi(effect.duration, 1)
		EffectDefinition.EffectType.DEVOUR:
			return _devour_line(effect)
		EffectDefinition.EffectType.REVEAL:
			return "Lays their character sheet open to you for the rest of the battle"
		EffectDefinition.EffectType.REVIVE:
			return "Brings back a fallen ally with %d%% of their health - everything about them but their speed %d%% lower until a long rest, and lower again each time" % [
				roundi(effect.revive_health * 100.0), roundi(effect.revive_weakening * 100.0)]
		EffectDefinition.EffectType.SUMMON_DECOY:
			if effect.image_moves:
				return "Leaves a double of them where you point, which you can send about with a secondary action. It stays until it is hit or dispelled"
			return "Puts an image of them beside them: one point of health, no turns - the enemy goes for it as it would for them"
		EffectDefinition.EffectType.INTERACT:
			return "Uses the thing beside you - rings the bell, pulls the lever, drops the chandelier"
		EffectDefinition.EffectType.HACK:
			return "Hacks apart the spell they are winding up, before it lands - or the binding on a bound creature"
		EffectDefinition.EffectType.READ_INTENT:
			return "Marks what they will do on their next turn - and they are held to it"
		EffectDefinition.EffectType.ARREST:
			return "They give up, and can be questioned afterwards"
		EffectDefinition.EffectType.OVERHEAL:
			return "Health on top of their own, taken first, gone by the end of the fight"
		EffectDefinition.EffectType.SHAKE:
			return "Shakes their nerve (%d-%d), toward fleeing or surrendering" % [effect.min_amount, effect.max_amount]
		EffectDefinition.EffectType.CLIMB:
			return "Climbs onto them, to fight from on top: every blow on them lands, with +%d%% Output Efficiency, until they shake you off" % roundi((Combat.RIDING_BONUS - 1.0) * 100.0)
		EffectDefinition.EffectType.BRIBE:
			return "Pays their price to leave the fight"
		EffectDefinition.EffectType.BREAK_FREE:
			return "Tries to break the grip of whoever is holding you"
		EffectDefinition.EffectType.STEAL:
			if effect.steal_count > 0:
				return "Takes up to %d of the things in one of the target's containers - you choose which - to use yourself" % effect.steal_count
			return "Empties one of the target's containers - you choose which - into your own"
	return ""


func update_combatants(combatants: Array):
	_refresh_boss_bars()
	for comb in combatants:
		var effective_max_hp = combat.get_effective_stat(comb, "max_hp")
		if comb.side == 0:
			var status = _icon_for($Status, comb)
			if status != null:
				status.set_health(comb.hp, effective_max_hp, comb.get("temp_hp", 0), Combat.drained_of(comb, "max_hp"))
				FieldGuide.portrait(status, comb.get("combatant_key", ""), comb)
				# Fallen: a crack across their portrait, until they are stood back up.
				_set_crack(status, not comb.get("alive", true) and not comb.has("taken"))
				# A spell held on a tether (Combat "Tethers").
				var held: Dictionary = comb.get("tether", {})
				status.set_tether(held.get("bar", 0.0), held.get("max", 0.0), held)
				_refresh_conditions(status, comb)
		if not exploration_mode and shown_combatant() == comb and _has_the_big_portrait(comb):
			# The big portrait beside the skill panel belongs to whoever is
			# acting, and used to be written only on a turn change - so healing
			# or being hurt during your own turn left it showing the health you
			# started with, while the party portraits beside it told the truth.
			_big_portrait_health(comb)
			FieldGuide.portrait($Actions/StatusIcon, comb.get("combatant_key", ""), comb, true)
			var held_now: Dictionary = comb.get("tether", {})
			$Actions/StatusIcon.set_tether(held_now.get("bar", 0.0), held_now.get("max", 0.0), held_now)
		var faces := _queue_faces_for(comb)
		for turn_queue_icon in faces:
			turn_queue_icon.tooltip_text = _queue_tip(comb)
			_refresh_conditions(turn_queue_icon, comb)
			_set_crack(turn_queue_icon, comb.get("thwarted", false))
			_set_ready_badge(turn_queue_icon, comb.has("readied"))
			turn_queue_icon.set_max_hp(effective_max_hp, Combat.drained_of(comb, "max_hp"))
			turn_queue_icon.set_hp(comb.hp)
			var acting: bool = combat.get_current_combatant() == comb
			var taken: bool = comb.turn_taken
			if faces.size() > 1:
				# Several turns a round: the face for the turn being taken is the
				# one lit, and those the round has gone past are spent.
				var slot: int = turn_queue_icon.get_meta("queue_slot", -1)
				acting = acting and slot == combat.turn
				taken = slot < combat.turn
			# Order matters: set_current works out the border colour, so it has
			# to run before anything reads it.
			turn_queue_icon.set_current(acting, comb.side)
			turn_queue_icon.set_turn_taken(taken)
			if acting:
				_show_current_face.call_deferred(turn_queue_icon.get_instance_id())
	_refresh_summon_faces(combatants)


## --- Summons beside their summoner ---
##
## A summon has no turn of its own and no place in the party column: it is a
## small portrait by whoever called it - beside their portrait in the party
## column for the party's, and in the corner of their face in the turn queue for
## anybody's - with its health under it. Hung off a Node2D, so the containers
## those sit in leave it alone; in the queue it sits inside the face, since the
## queue scrolls and clips whatever hangs outside it.

## How big a summon's portrait is, beside a party portrait and in a queue face.
const SUMMON_FACE := 30.0
const SUMMON_FACE_IN_QUEUE := 24.0


## Every summon's portrait put up afresh, beside whoever called it.
func _refresh_summon_faces(combatants: Array):
	for holder in $Status.get_children() + $TurnQueue/Queue.get_children():
		var old = holder.get_node_or_null("Summons")
		if old != null:
			holder.remove_child(old)
			old.queue_free()
	if combat == null:
		return
	var by_summoner := {}
	for comb in combatants:
		if comb.get("alive", false) and comb.has("summoner"):
			if not by_summoner.has(comb.summoner):
				by_summoner[comb.summoner] = []
			by_summoner[comb.summoner].append(comb)
	for summoner_id in by_summoner:
		var summoner: Dictionary = combat.combatant_with_id(summoner_id)
		if summoner.is_empty():
			continue
		var status = _icon_for($Status, summoner)
		if status != null:
			_hang_summons(status, by_summoner[summoner_id], SUMMON_FACE, true)
		for face in _queue_faces_for(summoner):
			_hang_summons(face, by_summoner[summoner_id], SUMMON_FACE_IN_QUEUE, false)


## `summons` as small portraits on `holder`: beside it to the right (`beside`),
## or in its bottom-left corner.
func _hang_summons(holder: Control, summons: Array, size: float, beside: bool):
	var rack := Node2D.new()
	rack.name = "Summons"
	holder.add_child(rack)
	for i in summons.size():
		var summon: Dictionary = summons[i]
		var at := Vector2(holder.size.x + 4.0, i * (size + 8.0)) if beside \
			else Vector2(2.0 + i * (size + 2.0), holder.size.y - size - 6.0)
		var face := TextureRect.new()
		face.name = "Summon%d" % summon.get("id", 0)
		face.texture = summon.get("icon")
		face.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		face.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		face.position = at
		face.size = Vector2(size, size)
		face.mouse_filter = Control.MOUSE_FILTER_STOP
		face.tooltip_text = "%s - %s's summon, %d / %d HP" % [summon.name, combat.combatant_with_id(summon.summoner).get("name", "?"),
			summon.hp, combat.get_effective_stat(summon, "max_hp")]
		face.mouse_entered.connect(_point_out.bind(summon))
		face.mouse_exited.connect(_stop_pointing)
		rack.add_child(face)
		var health := ProgressBar.new()
		health.show_percentage = false
		health.mouse_filter = Control.MOUSE_FILTER_IGNORE
		health.position = at + Vector2(0, size + 1.0)
		health.custom_minimum_size = Vector2(size, 4)
		health.size = Vector2(size, 4)
		health.max_value = maxi(combat.get_effective_stat(summon, "max_hp"), 1)
		health.value = summon.hp
		rack.add_child(health)


func set_movement(movement):
	$Actions/Movement.text = _movement_text(combat.get_current_combatant() if combat != null else {}, movement)


## While a skill is being aimed, everything but the party portraits and the
## turn queue gets out of the way, so the map - and the skill's range and area
## preview drawn on it - is unobstructed. The Actions cluster carries the skill
## buttons, movement counter, End Turn and message log, so hiding it as a whole
## clears all of them at once.
##
## The banner goes too. It is only ever given text by deployment and by
## exploration, so aiming a skill brought it back still reading "Click a hero,
## then a highlighted tile to move them there" - advice for a step that ended
## before the battle started.
func _set_aiming(aiming: bool):
	_point_preview = ""
	_project_slot(-1)
	$Actions.visible = true
	for child in $Actions.get_children():
		child.visible = not aiming
	if aiming and _looking_only():
		# Only a look: say so, since nothing on the map does.
		var caster: Dictionary = controller.aiming_caster()
		var skill: SkillDefinition = SkillDatabase.skills.get(controller._selected_skill)
		$Actions/SelectTargetMessage/MarginContainer/Label.text = "Just looking at %s's %s - %s to stop" % [
			caster.get("name", "?"), skill.name if skill != null else "skill",
			Pad.key(&"ui_cancel") if Pad.using_pad else "%s or right-click" % Pad.key(&"ui_cancel")]
		$Actions/SelectTargetMessage.visible = true
	if not aiming:
		# Restore whatever the current mode says these should be, rather than
		# blanket-showing things the mode had deliberately hidden.
		$Actions/Movement.visible = not exploration_mode
		$Actions/EndTurnButton.visible = not exploration_mode
		$Actions/SkillPanelTabs.visible = not exploration_mode
		# Back to saying whose HUD is on show, if it is somebody else's - a look
		# can be taken at a teammate's skill while viewing them.
		if is_viewing_other():
			$Actions/SelectTargetMessage/MarginContainer/Label.text = "Looking at %s - %s to go back" % [_viewing.name, Pad.key(&"ui_cancel")]
			$Actions/SelectTargetMessage.visible = true
		else:
			$Actions/SelectTargetMessage.visible = false
		# The slot row hides itself for anyone with no slots, so it can't just
		# be switched back on with the rest.
		_update_spell_slots(shown_combatant() if combat != null and not exploration_mode else null)
		# Nor can the log, if the player folded it away before aiming.
		_apply_log_state()
		# Nor Undo Move, which is only there once somebody has walked.
		_refresh_undo()
		# Nor Go Prone, which is only there for whoever plays the one acting.
		_refresh_prone()
		_refresh_flight()
		# Nor Spells, which is only there for somebody who casts something -
		# switched back on with the rest, it offered a swordsman a button that
		# vanished the moment it was pressed.
		_refresh_spells_toggle(shown_combatant())
		if _pips != null and combat != null and not exploration_mode:
			_pips.show_for(shown_combatant(), combat)
		if _deployment_mode:
			# Still placing the party - the cluster stays out of the way.
			_apply_deployment_visibility()


func _target_selection_finished():
	hide_hit_preview()
	_set_aiming(false)
	if _pad_aimed_from_panel:
		_pad_aimed_from_panel = false
		# Put away, rather than let go: back to the panel it was picked from.
		if controller.aim_was_called_off and Pad.using_pad:
			open_pad_panel(_pad_panel_last)


func _target_selection_started():
	if _pad_panel:
		_pad_aimed_from_panel = true
		close_pad_panel()
	_set_aiming(true)


## --- A pad's skill panel ---
##
## On a pad, Square goes between the map and the panel along the bottom - the
## skills and their tabs, Undo Move and End Turn - which the D-pad then goes
## round and A presses. Those buttons never take the keyboard otherwise (a
## click on one would leave it lit), so they are made to while the panel is
## open and put back after. A skill picked from it is aimed on the map; put
## away again, with B or Square, and it is the panel that comes back.

## Room left round a pad's cursor inside the part of the screen the HUD leaves
## the map (see map_view_rect).
const PAD_MARGIN := 24.0

var _pad_panel := false
## The button the panel was last on, to come back to.
var _pad_panel_last: Control = null
## Whether what is being aimed was picked from the panel.
var _pad_aimed_from_panel := false


func pad_panel_open() -> bool:
	return _pad_panel


## Opens the panel - on `on`, or wherever it was last, or the first skill.
## False when there is nothing in it to press, or it is not the moment.
func open_pad_panel(on: Control = null) -> bool:
	if combat == null or controller == null or exploration_mode:
		return false
	if not _deployment_mode and (not controller.player_turn or controller.action_locked or not controller.is_idle()):
		return false
	if controller.a_menu_is_over_the_map() or controller.is_skill_selected():
		return false
	var buttons := _pad_panel_buttons()
	if buttons.is_empty():
		return false
	_pad_panel = true
	for button in buttons:
		button.focus_mode = Control.FOCUS_ALL
	_link_pad_panel(buttons)
	var first: Control = buttons[0]
	for button in buttons:
		if button.has_meta(SKILL_META) and button.get_meta(SKILL_META) != "":
			first = button
			break
	if _pad_panel_last != null and is_instance_valid(_pad_panel_last) and buttons.has(_pad_panel_last):
		first = _pad_panel_last
	if on != null and is_instance_valid(on) and buttons.has(on):
		first = on
	first.grab_focus()
	return true


## Back to the map: the buttons let go of the keyboard again.
func close_pad_panel():
	if not _pad_panel:
		return
	_pad_panel = false
	var focused = get_viewport().gui_get_focus_owner()
	if focused != null and $Actions.is_ancestor_of(focused):
		# A skill or a tab is worth coming back to; End Turn and Undo Move,
		# pressed, are done with.
		if focused.get_meta(SKILL_META, "") != "" or $Actions/SkillPanelTabs.is_ancestor_of(focused):
			_pad_panel_last = focused
		focused.release_focus()
	for button in $Actions.find_children("*", "BaseButton", true, false):
		button.focus_mode = Control.FOCUS_NONE
		for side in [SIDE_LEFT, SIDE_TOP, SIDE_RIGHT, SIDE_BOTTOM]:
			button.set_focus_neighbor(side, NodePath())


## Everything along the bottom the panel goes round: whatever a click there
## would do something with. Placing the party, only what starts the fight.
func _pad_panel_buttons() -> Array:
	var found: Array = []
	if not _deployment_mode:
		for tab in $Actions/SkillPanelTabs.get_children():
			if tab is Button and tab.is_visible_in_tree():
				found.append(tab)
		var spells := _spells_toggle()
		if spells != null and spells.is_visible_in_tree():
			found.append(spells)
		for slot in action_buttons():
			if slot.icon != null and slot.is_visible_in_tree():
				found.append(slot)
		if _undo_button != null and _undo_button.is_visible_in_tree() and not _undo_button.disabled:
			found.append(_undo_button)
		if _prone_button != null and _prone_button.is_visible_in_tree() and not _prone_button.disabled:
			found.append(_prone_button)
	var end_turn: Button = $Actions/EndTurnButton
	if end_turn.is_visible_in_tree() and not end_turn.disabled:
		found.append(end_turn)
	return found


## Which button each way of the D-pad goes to from each: the nearest that
## way, straight on counting for more than off to one side - so it goes along
## a row of skills rather than up to the tab that happens to be nearer, and
## off the end of the row to Undo Move and End Turn beside it. Godot works it
## out for itself otherwise, and from the first skill took right to be the
## Secondary tab. Nowhere that way, it stays put.
func _link_pad_panel(buttons: Array):
	var ways := {SIDE_LEFT: Vector2.LEFT, SIDE_TOP: Vector2.UP, SIDE_RIGHT: Vector2.RIGHT, SIDE_BOTTOM: Vector2.DOWN}
	for button in buttons:
		var here: Vector2 = button.get_global_rect().get_center()
		for side in ways:
			var best: Control = button
			var best_score := INF
			for other in buttons:
				if other == button:
					continue
				var gap: Vector2 = other.get_global_rect().get_center() - here
				var ahead: float = gap.dot(ways[side])
				if ahead <= 1.0:
					continue
				var score: float = ahead + absf(gap.cross(ways[side])) * 2.0
				if score < best_score:
					best_score = score
					best = other
			button.set_focus_neighbor(side, button.get_path_to(best))


## A tab or Spells pressed: other buttons along the bottom now, which take the
## keyboard in their turn - and if the one it was on has gone, the first skill.
func _refocus_pad_panel():
	if not _pad_panel:
		return
	var buttons := _pad_panel_buttons()
	for button in buttons:
		button.focus_mode = Control.FOCUS_ALL
	_link_pad_panel(buttons)
	var focused = get_viewport().gui_get_focus_owner()
	if focused == null or not buttons.has(focused):
		_pad_panel = false
		open_pad_panel()


## Square: the panel, or back to the map. Aiming, it puts the aim away - which
## brings the panel back too.
func _toggle_pad_panel():
	if _pad_panel:
		close_pad_panel()
	elif controller.is_skill_selected():
		controller.cancel_skill_selection()
		if not _pad_panel:
			open_pad_panel()
	else:
		open_pad_panel()


## The part of the screen the HUD leaves the map, a little in from its edges:
## below the bosses' bars, left of the turn queue, right of the party column,
## above everything along the bottom. A pad's cursor is kept in it, or its
## click would land on a button.
func map_view_rect() -> Rect2:
	var view := get_viewport().get_visible_rect()
	var top := view.position.y
	var bottom := view.end.y
	var left := view.position.x
	var right := view.end.x
	if $TurnQueue.visible:
		right = minf(right, $TurnQueue.get_global_rect().position.x)
	if _boss_bars != null and _boss_bars.visible:
		top = maxf(top, _boss_bars.get_global_rect().end.y)
	if $Status.visible and $Status.get_child_count() > 0:
		left = maxf(left, $Status.get_global_rect().end.x)
	for child in $Actions.get_children():
		if child is Control and child.visible and child.get_global_rect().position.y > view.get_center().y:
			bottom = minf(bottom, child.get_global_rect().position.y)
	return Rect2(left, top, right - left, bottom - top).grow(-PAD_MARGIN)


## Where words can go over the map for a moment without covering the HUD (FightCards' name plate for somebody arriving): the part
## the HUD leaves the map (map_view_rect), and right of everything beside the party's portraits as well - their condition marks
## and their summons' faces, which stand out past the column (the designer, 2026-11-20: the name sat on the portraits).
func words_room() -> Rect2:
	var room := map_view_rect()
	var left := room.position.x
	if $Status.visible:
		for part in $Status.find_children("*", "Control", true, false):
			if part.is_visible_in_tree() and part.size.x > 0.0:
				left = maxf(left, part.get_global_rect().end.x + PAD_MARGIN)
	return Rect2(left, room.position.y, maxf(room.end.x - left, 0.0), room.size.y)


## --- What a hit will do, while aiming ---
##
## Beside the cursor while a skill is being aimed: everyone the aim would catch,
## what it would do to each of them if it connects - after their own defence and
## resistance - and, for a contested skill, whose number wins, and so whether it
## lands in full or is shrugged off to half its damage and nothing else. The
## figures come from Combat.predict_hit, which takes the same steps the hit
## itself will, so the prompt and the log afterwards agree.

## Out of the cursor's way, below and to the right of it.
const HIT_PREVIEW_OFFSET := Vector2(24, 24)
const HIT_PREVIEW_ENEMY := Color("e08a8a")
const HIT_PREVIEW_ALLY := Color("7fe08a")
const HIT_PREVIEW_WINS := Color("dce8f5")
const HIT_PREVIEW_LOSES := Color("c8913f")
## A thing that breaks - a barrel, a keg, a Cracked Wall - named in the prompt: neither side's.
const HIT_PREVIEW_THING := Color("d9b98a")
## How many things that break the prompt names before "and N more".
const THINGS_LISTED := 4
## The weather's own colours for what it does to a move (Combat.weather_notes): the wind pale, the rain blue, the heat amber, the cold
## ice. PROPOSAL.
const WEATHER_COLOURS := {"wind": Color("d3e2ec"), "rain": Color("6fb3ef"), "heat": Color("f2a24e"), "cold": Color("aee6fb"),
	# Not the weather's, but of the elements themselves: a raised one, a condition taking another's place.
	"element": Color("e8c46a")}
## How wide the ground's lines run before they wrap (show_ground_preview).
const GROUND_PREVIEW_WIDTH := 380.0
const NOT_SAID := Vector2i(-99999, -99999)
## The tile the ground preview last said, or NOT_SAID.
var _ground_said_at := NOT_SAID

var _hit_preview: PanelContainer = null
var _hit_rows: VBoxContainer = null


func _build_hit_preview():
	_hit_preview = PanelContainer.new()
	_hit_preview.name = "HitPreview"
	_hit_preview.scale = Vector2.ONE * _ui_scale
	# Dressed as a tooltip, since it is one - it just cannot wait for a hover.
	_hit_preview.theme_type_variation = &"TooltipPanel"
	_hit_preview.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hit_preview.visible = false
	_hit_preview.add_to_group("aim_inspection")
	_hit_rows = VBoxContainer.new()
	_hit_rows.add_theme_constant_override("separation", 6)
	_hit_rows.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hit_preview.add_child(_hit_rows)
	add_child(_hit_preview)


## Shows what `skill_key`, aimed at `aim` by whoever is acting, would do to
## everyone it would catch. Hidden when it would catch nobody.
##
## `cannot_get_there` is why it cannot reach them, when it cannot (CController
## _preview_hits): what it would do to whoever is on `aim`, under a line saying so.
func show_hit_preview(skill_key: String, aim: Vector2i, cannot_get_there := ""):
	if combat == null or exploration_mode or not SkillDatabase.skills.has(skill_key):
		hide_hit_preview()
		return
	if _hit_preview == null:
		_build_hit_preview()
	# From whoever the aim is from: the one acting, or the teammate whose skill
	# is only being looked at - it is their reach and their numbers.
	var caster = controller.aiming_caster() if controller != null and controller.has_method("aiming_caster") \
			else combat.get_current_combatant()
	var skill: SkillDefinition = SkillDatabase.skills[skill_key]
	var targets = combat.targets_if_aimed(caster, skill, aim) if cannot_get_there == "" else combat.targets_if_reached(caster, skill, aim)
	# A charge (Breakthrough) lands on whoever is in the way, not where it is aimed: the same walk, nobody moved
	# (Combat.charge_outcome) - who is driven aside, who holds against it, who stops it, what it smashes.
	var charge: Dictionary = combat.charge_outcome(caster, skill, aim) if skill.charges_through and cannot_get_there == "" else {}
	if not charge.is_empty():
		targets = charge.aside.duplicate()
		for one in [charge.held, charge.stopper]:
			if not one.is_empty():
				targets.append(one)
		targets = targets.filter(func(one): return one.get("side", -1) == caster.get("side", -2) or not combat.hidden_from(caster, one))
	# A barrel or a crate of the map under the blow or in the blast (Combat "Things that break"), told as somebody is.
	var breakables: Array = combat.breakables_if_aimed(caster, skill, aim) if cannot_get_there == "" and charge.is_empty() else []
	var smashed: Array = charge.get("smashed", [])
	var study_prop: bool = Combat.studies_with(skill) and combat.is_breakable_tile(aim) and cannot_get_there == ""
	# One of their own side whom nothing moves, in a charge's way: it ends before them.
	var kept_friend: Dictionary = charge.get("friend", {})
	if combat.held_fast_by(kept_friend, skill) == null:
		kept_friend = {}
	if targets.is_empty() and breakables.is_empty() and smashed.is_empty() and charge.get("strewn", 0) <= 0 and not study_prop and kept_friend.is_empty():
		hide_hit_preview()
		return
	for row in _hit_rows.get_children():
		_hit_rows.remove_child(row)
		row.queue_free()
	var heading := _hit_label(skill.name + ("  -  Tether %d" % skill.tether_strength if skill.tethered else ""), 13, TAB_OFF)
	_hit_rows.add_child(heading)
	var cost := FieldGuide.payment(combat, caster, skill)
	var secondary: bool = skill.is_secondary or (controller != null and controller.get("_selected_skill_is_secondary") == true)
	var action_name := "Reaction" if skill.reaction_only else ("Secondary" if secondary else "Main")
	_hit_rows.add_child(_hit_label(action_name + ("  ·  " + cost if cost != "" else ""), 13, FieldGuide.IVORY))
	if study_prop:
		_hit_rows.add_child(_hit_label(combat.breakable_name(aim), 13, HIT_PREVIEW_THING))
	if cannot_get_there == "":
		var counter_targets: Array = targets
		if controller != null and combat.lands_on_one(caster, skill) and not skill.charges_through and targets.size() > 1:
			var subject: Dictionary = controller.cue_subject_at(aim)
			counter_targets = [subject] if targets.has(subject) else [targets[0]]
		for counter in combat.melee_counters_for(caster, skill, skill_key, counter_targets):
			# PROPOSAL wording, docs/wording_2026-12-10.md.
			_hit_rows.add_child(_hit_label("Melee reaction possible: %s" % counter, 12, HIT_PREVIEW_LOSES))
	if _looking_only():
		_hit_rows.add_child(_hit_label("%s's - just looking, can't be used now" % caster.name, 12, TAB_OFF))
	if cannot_get_there != "":
		_hit_rows.add_child(_hit_label("%s - if it could get there:" % cannot_get_there, 12, HIT_PREVIEW_LOSES))
	# A blow at one with more than one thing there: it lands on one, asked as it is let go (Combat "Several on one tile").
	var choosing: Array = combat.choices_at(caster, skill, aim) if cannot_get_there == "" and charge.is_empty() else []
	if not choosing.is_empty():
		_hit_rows.add_child(_hit_label("%d here: you choose on who it lands" % choosing.size(), 12, HIT_PREVIEW_WINS))
	_clear_ghosts()
	# What it would shove, and what running into something would cost (Combat "Shoves,
	# foreseen"), however it comes about.
	var shoves: Array = combat.foresee_shoves(caster, skill, targets, aim if cannot_get_there == "" else Combat.NO_AREA)
	# What each has lost by all of it, by id, for what goes off after it, and the row each has.
	var told := {}
	var rows := {}
	var slammed := {}
	# The conditions that keep somebody where this would move them from: each said once, below everybody.
	var keep_them := []
	for shove in shoves:
		if shove.get("held_by") != null and not keep_them.has(shove.held_by):
			keep_them.append(shove.held_by)
	for shove in shoves:
		if not shove.into.is_empty() and shove.bump > 0:
			slammed[shove.into.get("id", -1)] = slammed.get(shove.into.get("id", -1), 0) + shove.bump
	for target in targets:
		# A charge's share of the blow goes in where the blow itself has it (Combat._charge_blow): halved after rounding, the prompt was a
		# point off what landed (found 2026-12-25).
		var driven_aside: bool = not charge.is_empty() and charge.aside.any(func(one): return is_same(one, target))
		var hit = combat.predict_hit(caster, target, skill, skill.charge_aside_share if driven_aside else 1.0)
		# Somebody bigger holds whatever the contest would come to: half the blow.
		if not driven_aside and not charge.is_empty() and is_same(charge.held, target) and hit.wins:
			hit = combat.predict_hit(caster, target, skill, 0.5)
			hit.contested = false
		var shove := _shove_of(shoves, target)
		var row := _hit_row(caster, target, skill, hit, not shove.is_empty())
		_hit_rows.add_child(row)
		rows[target.get("id", -1)] = row
		if hit.has("tether_loss"):
			# PROPOSAL wording. Only this hit, never promises future ticks.
			var message := "Tether −%s · %s left" % [String.num(hit.tether_loss, 2), String.num(hit.tether_left, 2)]
			if hit.tether_loss == 0:
				message = "Tether protected" if hit.damage > 0 else "No tether damage"
			elif hit.tether_left <= 0:
				message += " · breaks"
			if hit.has("tether_note"):
				message += " · " + hit.tether_note
			_hit_rows.add_child(_hit_label(message, 13, TAB_OFF))
		if not charge.is_empty():
			row.add_child(_charge_line(charge, target, caster, driven_aside))
		# Held against a charge by what keeps them there, or taken hold of and not to be dragged along (Grab).
		var fast: ConditionDefinition = combat.held_fast_by(target, skill) if not driven_aside and (not charge.is_empty() or Combat.holding_condition(skill) != null) else null
		if fast != null:
			row.add_child(_hit_label(combat.held_fast_said(target, skill), 12, HIT_PREVIEW_LOSES))
			if not keep_them.has(fast):
				keep_them.append(fast)
		var collided: int = shove.get("damage", 0) + slammed.get(target.get("id", -1), 0)
		told[target.get("id", -1)] = int(hit.heal) - int(hit.damage) - collided
		_show_ghost(target, told[target.get("id", -1)])
		if not shove.is_empty():
			row.add_child(_shove_line(shove, int(hit.damage), target))
		# The parts of somebody big, each in its colour on the board: the one aimed at, and what breaking it does (the designer,
		# 2026-12-10: here, not written on the map). "Aimed at" only the part this blow would strike, if any (Combat.part_struck_by;
		# the designer, 2026-12-12): not under an area, a charge or a throw, and from inside him the belly, whatever is pointed at.
		if hit.deals_damage:
			var struck: int = combat.part_struck_by(caster, target, skill, aim)
			for part in combat.parts_said(target, combat.blow_lands_at(caster, target, aim)):
				var aimed: bool = part.index == struck
				var said: String = ("Aimed at the " if aimed else "") + part.text
				if aimed and not part.broken and int(hit.damage) >= part.left:
					said += " - this breaks it"
				var colour: Color = CController.PART_BROKEN_COLOUR if part.broken else CController.PART_COLOURS.get(part.kind, Color.WHITE)
				var label := _hit_label(said, 12, colour.lightened(0.35) if aimed else colour.darkened(0.15))
				label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
				label.custom_minimum_size.x = GROUND_PREVIEW_WIDTH
				_hit_rows.add_child(label)
	# Whoever else it would move, or who would be run into, not being aimed at.
	for shove in shoves:
		# Thrown a second time by something that goes off, it is told under what is said of them already. A barrel of the map that a
		# wind carries is told of with what breaks, below.
		var again: bool = not is_same(shove, _shove_of(shoves, shove.who))
		if not shove.who.has("of_tile") and (again or not targets.has(shove.who)):
			var whose: int = shove.who.get("id", -1)
			_say_of(rows, caster, shove.who, _shove_line(shove, 0, shove.who))
			told[whose] = (told[whose] if again else -slammed.get(whose, 0)) - shove.damage
			_show_ghost(shove.who, told[whose])
		if not shove.into.is_empty() and shove.bump > 0 and not targets.has(shove.into) and _shove_of(shoves, shove.into).is_empty():
			var into: int = shove.into.get("id", -1)
			_say_of(rows, caster, shove.into, _hit_label("Run into: %d damage" % shove.bump, 12, HIT_PREVIEW_LOSES))
			told[into] = int(told.get(into, 0)) - shove.bump
			_show_ghost(shove.into, told[into])
	if not kept_friend.is_empty():
		_say_of(rows, caster, kept_friend, _hit_label(combat.held_fast_said(kept_friend, skill), 12, HIT_PREVIEW_LOSES))
		var keeps: ConditionDefinition = combat.held_fast_by(kept_friend, skill)
		if not keep_them.has(keeps):
			keep_them.append(keeps)
	# Caltrops along a charge's way: what they do to whoever charges.
	if charge.get("strewn", 0) > 0:
		_hit_rows.add_child(_hit_label("%s treads on the caltrops: %d damage" % [caster.get("name", "?"), charge.strewn], 12, HIT_PREVIEW_LOSES))
		_show_ghost(caster, -int(charge.strewn))
	# What breaks under it: each with its health, and what is left after (the designer, 2026-12-04: "Allow the player to see the
	# hp of breakable objects as well as the damage preview").
	for thing in breakables.slice(0, THINGS_LISTED):
		var broken := _thing_row(thing.name, int(thing.health), int(thing.most), int(thing.blow))
		_hit_rows.add_child(broken)
		# Carried along by a wind, or why not (ThingsTrial).
		for shove in shoves:
			if shove.who.get("of_tile", Combat.NO_AREA) == thing.tile:
				broken.add_child(_shove_line(shove, int(thing.blow), shove.who))
	if breakables.size() > THINGS_LISTED:
		_hit_rows.add_child(_hit_label("and %d more that break" % (breakables.size() - THINGS_LISTED), 12, TAB_OFF))
	if not smashed.is_empty():
		var names := []
		for tile in smashed:
			var thing: Dictionary = combat.breakable_thing_at(tile)
			names.append(thing.name if not thing.is_empty() else combat.breakable_name(tile))
		_hit_rows.add_child(_hit_label("Smashes through in the way: %s" % ", ".join(names), 12, HIT_PREVIEW_THING))
	# What a thing carried along sets off where it comes to (ThingsTrial).
	for shove in shoves:
		if shove.has("sets_off"):
			_say_who_it_goes_off_on(caster, shove.sets_off.hurt, told, rows)
	for condition in keep_them:
		_say_what_it_is(condition)
	# What the weather does to it, each in the weather's own colour (Combat "The weather, said").
	for note in combat.weather_notes(caster, skill, aim, targets):
		_hit_rows.add_child(_hit_label(note.text, 12, WEATHER_COLOURS.get(note.weather, HIT_PREVIEW_WINS)))
	_ground_said_at = NOT_SAID
	_show_preview_rows()
	_hit_preview.reset_size()
	_place_hit_preview()


## The prompt for a move that would have had to move `who`, whom `condition` keeps where they are (CController.held_fast_at): `refusal`, which
## says so, and what the condition is (the designer, 2026-12-25: "show a preview showing the sealed's definition").
func show_held_preview(skill_key: String, who: Dictionary, condition: ConditionDefinition, refusal: String):
	if combat == null or exploration_mode or condition == null or not SkillDatabase.skills.has(skill_key):
		hide_hit_preview()
		return
	if _hit_preview == null:
		_build_hit_preview()
	for row in _hit_rows.get_children():
		_hit_rows.remove_child(row)
		row.queue_free()
	_clear_ghosts()
	_hit_rows.add_child(_hit_label(SkillDatabase.skills[skill_key].name, 13, TAB_OFF))
	if _looking_only():
		_hit_rows.add_child(_hit_label("%s's - just looking, can't be used now" % controller.aiming_caster().name, 12, TAB_OFF))
	_hit_rows.add_child(_hit_label(refusal, 15, HIT_PREVIEW_LOSES))
	# When it comes off them, as its mark says it.
	var lasts := ""
	for effect in who.get("status_effects", []):
		if effect.get("condition") == condition:
			var reader := ConditionStrip.new()
			reader._combat = combat
			lasts = reader._wears_off(who, effect)
			reader.free()
	_say_what_it_is(condition, lasts)
	_ground_said_at = NOT_SAID
	_show_preview_rows()
	_hit_preview.reset_size()
	_place_hit_preview()


## What `condition` is, in the prompt: its name, when it comes off if `lasts` is given, and its definition as written on it.
func _say_what_it_is(condition: ConditionDefinition, lasts := ""):
	_hit_rows.add_child(_hit_label(condition.display_name, 13, WEATHER_COLOURS.element))
	for line in [lasts, Combat.condition_said(condition)]:
		if line == "":
			continue
		var label := _hit_label(line, 12, HIT_PREVIEW_WINS)
		label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		label.custom_minimum_size.x = GROUND_PREVIEW_WIDTH
		_hit_rows.add_child(label)


## What throwing `thing` (a Rotten Fruit, Combat "Thrown to be eaten") at `eater` comes to, beside the pointer: the poison, the
## belly, the stagger, as they would land now (Combat.eaten_lines). `refusal`: why it cannot go there. `holding`: it is in their
## hand, and who it is for is being chosen.
func show_thrown_preview(thing: Dictionary, thrower: Dictionary, eater: Dictionary, refusal: String, holding: bool):
	if combat == null or exploration_mode:
		hide_hit_preview()
		return
	if _hit_preview == null:
		_build_hit_preview()
	for row in _hit_rows.get_children():
		_hit_rows.remove_child(row)
		row.queue_free()
	_clear_ghosts()
	_hit_rows.add_child(_hit_label(thing.object.name, 15, HIT_PREVIEW_THING))
	if _looking_only():
		_hit_rows.add_child(_hit_label("%s's - just looking, can't be used now" % thrower.name, 12, TAB_OFF))
	if refusal != "":
		_hit_rows.add_child(_hit_label(refusal, 12, HIT_PREVIEW_LOSES))
	if not eater.is_empty():
		_hit_rows.add_child(_hit_label(("Thrown at %s:" if holding else "Pick it up and throw it at %s:") % eater.name, 12, HIT_PREVIEW_ENEMY))
		var colours := {"damage": Damage.type_colour(thing.object.swallowed_damage_type).lightened(0.2), "lethal": HIT_PREVIEW_WINS,
			"belly": CController.PART_COLOURS[BodyPartDefinition.Broken.GIVES_BACK], "stagger": CController.PART_COLOURS[BodyPartDefinition.Broken.STAGGERED],
			"staggers": HIT_PREVIEW_WINS}
		for line in combat.eaten_lines(eater, thing):
			var label := _hit_label(line.text, 13, colours.get(line.kind, HIT_PREVIEW_WINS))
			label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			label.custom_minimum_size.x = GROUND_PREVIEW_WIDTH
			_hit_rows.add_child(label)
		_show_ghost(eater, -int(combat.eaten_outcome(eater, thing).damage))
	_ground_said_at = NOT_SAID
	_show_preview_rows()
	_hit_preview.reset_size()
	_place_hit_preview()


## What throwing `thing` with `skill_key` comes to, beside the pointer, in the throwing trial (ThingsTrial): while it is being picked (`at`
## NO_AREA), what it takes, how far it would go and how hard; with the pointer where it would go, whoever it would hit there, whether it
## breaks, and whoever what goes off would catch. `refusal`: why a click would do nothing.
func show_throw_preview(skill_key: String, thing: Dictionary, at: Vector2i, refusal: String):
	if combat == null or exploration_mode or combat.things_trial == null or not SkillDatabase.skills.has(skill_key):
		hide_hit_preview()
		return
	if _hit_preview == null:
		_build_hit_preview()
	for row in _hit_rows.get_children():
		_hit_rows.remove_child(row)
		row.queue_free()
	_clear_ghosts()
	var thrower: Dictionary = controller.aiming_caster() if controller != null and controller.has_method("aiming_caster") \
			else combat.get_current_combatant()
	var skill: SkillDefinition = SkillDatabase.skills[skill_key]
	var secondary: bool = skill.is_secondary or (controller != null and controller.get("_selected_skill_is_secondary") == true)
	_hit_rows.add_child(_hit_label(skill.name, 13, TAB_OFF))
	_hit_rows.add_child(_hit_label("Secondary" if secondary else "Main", 13, FieldGuide.IVORY))
	_hit_rows.add_child(_hit_label(thing.name, 15, HIT_PREVIEW_THING))
	if _looking_only():
		_hit_rows.add_child(_hit_label("%s's - just looking, can't be used now" % thrower.name, 12, TAB_OFF))
	if refusal != "":
		_hit_rows.add_child(_hit_label(refusal, 12, HIT_PREVIEW_LOSES))
	var colours := {"short": HIT_PREVIEW_LOSES, "passive": FieldGuide.GOLD, "breaks": HIT_PREVIEW_THING}
	for line in combat.things_trial.throw_lines(thrower, skill, thing, refusal, at == Combat.NO_AREA):
		_hit_rows.add_child(_hit_label(("◆ " if line.kind == "passive" else "") + line.text, 12, colours.get(line.kind, HIT_PREVIEW_WINS)))
	if at != Combat.NO_AREA and refusal == "":
		var comes: Dictionary = combat.things_trial.outcome(thrower, skill, thing, at)
		var told := {}
		var rows := {}
		for each in comes.struck:
			var who: Dictionary = each.who
			if who.has("of_tile"):
				_hit_rows.add_child(_thing_row(who.name, int(who.hp), int(who.max_hp), int(each.damage)))
				continue
			rows[who.get("id", -1)] = _hit_row(thrower, who, comes.blow, each.hit)
			_hit_rows.add_child(rows[who.get("id", -1)])
			told[who.get("id", -1)] = -int(each.damage)
			_show_ghost(who, -int(each.damage))
		_say_who_it_goes_off_on(thrower, comes.hurt, told, rows)
		for shove in comes.shoves:
			var thrown: int = shove.who.get("id", -1)
			_say_of(rows, thrower, shove.who, _shove_line(shove, -int(told.get(thrown, 0)), shove.who))
			told[thrown] = int(told.get(thrown, 0)) - int(shove.damage)
			_show_ghost(shove.who, told[thrown])
			if shove.bump > 0:
				var struck: int = shove.into.get("id", -1)
				_say_of(rows, thrower, shove.into, _hit_label("Run into: %d damage" % shove.bump, 12, HIT_PREVIEW_LOSES))
				told[struck] = int(told.get(struck, 0)) - int(shove.bump)
				_show_ghost(shove.into, told[struck])
	_ground_said_at = NOT_SAID
	_show_preview_rows()
	_hit_preview.reset_size()
	_place_hit_preview()


## What going off does to each of `hurt` (ThingsTrial's), under what is said of them in `rows` already, else in a row of its own;
## `told` is what each has lost by then. Both by id.
func _say_who_it_goes_off_on(caster: Dictionary, hurt: Array, told: Dictionary, rows: Dictionary):
	for each in hurt:
		var who: Dictionary = each.who
		var lost: int = int(each.damage) - int(told.get(who.get("id", -1), 0))
		var parts: Array = ["%d damage" % each.damage] if each.damage > 0 else []
		var said: String = ", ".join(parts + each.also)
		if lost >= int(who.get("hp", 0)):
			said += THING_BREAKS if who.has("object") else " - lethal"
		var ours: bool = who.get("side", -1) == caster.get("side", -2) and not who.has("object")
		_say_of(rows, caster, who, _hit_label(combat.things_trial.GOES_OFF % said, 12, HIT_PREVIEW_LOSES if ours else HIT_PREVIEW_WINS))
		told[who.get("id", -1)] = -lost
		_show_ghost(who, -lost)


func hide_hit_preview():
	if _hit_preview != null:
		_hit_preview.visible = false
	_ground_said_at = NOT_SAID
	_clear_ghosts()


## --- Which of several on one tile ---
##
## A blow at one let go at a tile with more than one thing on it (Combat.choices_at): who or what it is for, asked near the
## pointer (ui/target_picker.gd; the designer, 2026-12-05). Each choice says what the prompt would: their health and what the
## blow does to them.
const TargetPicker := preload("res://ui/target_picker.gd")
var _target_picker: Control = null


## Asks which of `choices` (Combat.choices_at) `skill_key`, of `caster`'s, is for, `first` lit to begin with. The id chosen
## (Combat.AIM_AT_THE_TILE for the barrel), or TargetPicker.NONE if it was put away.
func pick_target(caster: Dictionary, skill_key: String, choices: Array, first: int) -> int:
	var skill: SkillDefinition = SkillDatabase.skills.get(skill_key)
	if combat == null or skill == null or choices.is_empty():
		return TargetPicker.NONE
	hide_hit_preview()
	var rows := []
	for choice in choices:
		rows.append(_choice_row(caster, skill, choice))
	if _target_picker != null and is_instance_valid(_target_picker):
		_target_picker.queue_free()
	_target_picker = TargetPicker.new()
	add_child(_target_picker)
	# Heard before it is built, which lights the first.
	if controller != null and controller.has_method("light_choice"):
		_target_picker.lit.connect(controller.light_choice)
	_target_picker.build("%s - which one?" % skill.name, rows, first, Pad.screen_point(), get_viewport_rect(), "Escape: back to aiming", _ui_scale)
	var chosen: int = await _target_picker.run()
	if is_instance_valid(_target_picker):
		_target_picker.queue_free()
	_target_picker = null
	if controller != null and is_instance_valid(controller) and controller.has_method("light_choice"):
		controller.light_choice(TargetPicker.NONE)
	return chosen


## Asks what `caster` does with `thing`, an item lying on the ground (Combat "Lying on the ground"): use it there and then, keep
## it ready, or keep it and put something down for it. One of Combat.lying_choices' ids, or TargetPicker.NONE if it was put away.
func pick_from_ground(caster: Dictionary, thing: Dictionary, secondary: bool) -> int:
	if combat == null:
		return TargetPicker.NONE
	hide_hit_preview()
	var rows := []
	for choice in combat.lying_choices(caster, thing):
		rows.append({"id": choice.id, "off": choice.why_not != "", "colour": HIT_PREVIEW_THING if choice.id == Combat.USE_IT_NOW else HIT_PREVIEW_ALLY,
			"text": choice.text if choice.why_not == "" else "%s   -   %s" % [choice.text, choice.why_not]})
	if _target_picker != null and is_instance_valid(_target_picker):
		_target_picker.queue_free()
	_target_picker = TargetPicker.new()
	add_child(_target_picker)
	_target_picker.build("%s, with the %s action" % [thing.name, "secondary" if secondary else "main"], rows, Combat.USE_IT_NOW, Pad.screen_point(),
		get_viewport_rect(), "Escape: leave it there", _ui_scale)
	var chosen: int = await _target_picker.run()
	if is_instance_valid(_target_picker):
		_target_picker.queue_free()
	_target_picker = null
	return chosen


## The picker that is up, or null - for a suite.
func target_picker() -> Control:
	return _target_picker if _target_picker != null and is_instance_valid(_target_picker) else null


## One of the picker's rows: {id, text, colour}.
func _choice_row(caster: Dictionary, skill: SkillDefinition, choice: Dictionary) -> Dictionary:
	if choice.get("terrain_study", false):
		return {"id": choice.id, "colour": HIT_PREVIEW_THING, "text": choice.name}
	if choice.has("thing"):
		var thing: Dictionary = choice.thing
		return {"id": choice.id, "colour": HIT_PREVIEW_THING, "text": "%s   %d / %d   -   %d damage%s" % [thing.name, int(thing.health),
			int(thing.most), int(thing.blow), THING_BREAKS if int(thing.blow) >= int(thing.health) else ""]}
	var target: Dictionary = choice.comb
	var hit = combat.predict_hit(caster, target, skill)
	var does := _what_it_does(hit)
	if target.has("object") and hit.deals_damage:
		does = _harm_to_a_thing(hit, target)
	var colour := HIT_PREVIEW_ALLY if target.get("side", -1) == caster.get("side", -2) else HIT_PREVIEW_ENEMY
	if target.has("object"):
		colour = HIT_PREVIEW_THING
	return {"id": choice.id, "colour": colour, "text": "%s   %d / %d   -   %s" % [target.get("name", "?"), int(target.get("hp", 0)),
		int(target.get("max_hp", 0)), does]}


## What lies on `tile` - a zone, a barrel - said by the pointer with no move chosen, in the aim prompt's place (Combat "The
## ground, said"; the designer, 2026-12-04: "show a preview of what that zone does (for example grease)"). Hidden over bare ground.
## Worked out again only when the pointer comes onto another tile; it follows the pointer meanwhile.
func show_ground_preview(tile: Vector2i):
	if combat == null or exploration_mode:
		hide_hit_preview()
		return
	if tile == _ground_said_at and _hit_preview != null and _hit_preview.visible:
		_place_hit_preview()
		return
	var said: Array = combat.ground_said(tile)
	if said.is_empty():
		hide_hit_preview()
		return
	if _hit_preview == null:
		_build_hit_preview()
	for row in _hit_rows.get_children():
		_hit_rows.remove_child(row)
		row.queue_free()
	_clear_ghosts()
	for one in said:
		var colour: Color = HIT_PREVIEW_THING if one.thing else (HIT_PREVIEW_ENEMY if one.hostile else HIT_PREVIEW_ALLY)
		_hit_rows.add_child(_hit_label(one.title, 15, colour))
		for line in one.lines:
			var label := _hit_label(line, 12, HIT_PREVIEW_WINS)
			label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			label.custom_minimum_size.x = GROUND_PREVIEW_WIDTH
			_hit_rows.add_child(label)
	_ground_said_at = tile
	_show_preview_rows()
	_hit_preview.reset_size()
	_place_hit_preview()


## Keeps the prompt beside the cursor, and on the screen: it flips to the other
## side of the cursor rather than running off an edge.
func _show_preview_rows():
	_hit_preview.visible = true


func _place_hit_preview():
	var screen = get_viewport_rect().size
	var mouse = Pad.screen_point()
	var size = _hit_preview.get_combined_minimum_size() * _ui_scale
	var at = mouse + HIT_PREVIEW_OFFSET
	if at.x + size.x > screen.x:
		at.x = mouse.x - HIT_PREVIEW_OFFSET.x - size.x
	if at.y + size.y > screen.y:
		at.y = mouse.y - HIT_PREVIEW_OFFSET.y - size.y
	# The card of whoever is under the pointer is up as well (what lies on the ground, said with no move chosen, under somebody
	# standing over it): against the card, never over it (the designer, 2026-12-05: "it still shows one window over the other").
	var card := unit_card_rect()
	if card.has_area():
		at = clear_of_the_card(card, size, mouse, screen)
	_hit_preview.global_position = at.clamp(Vector2.ZERO, (screen - size).max(Vector2.ZERO))


## Room between the card of whoever is under the pointer and the prompt put against it.
const CARD_GAP := 6.0


## Where on the screen the card of whoever is under the pointer is (UnitCard), or an empty rect while it is not up.
func unit_card_rect() -> Rect2:
	if _unit_card == null or not _unit_card.visible or not _unit_card.is_inside_tree():
		return Rect2()
	return Rect2(_unit_card.global_position, _unit_card.get_combined_minimum_size() * _unit_card.scale)


## Where something `size` big goes against `card` and not over it: on the side of the card away from the pointer (under it, or
## over it when the card is above the pointer), else the other, else beside it - whichever is on the screen first.
static func clear_of_the_card(card: Rect2, size: Vector2, mouse: Vector2, screen: Vector2) -> Vector2:
	var x := clampf(card.position.x, 0.0, maxf(screen.x - size.x, 0.0))
	var below := Vector2(x, card.end.y + CARD_GAP)
	var above := Vector2(x, card.position.y - CARD_GAP - size.y)
	var tries := [above, below] if card.get_center().y < mouse.y else [below, above]
	for at in tries:
		if at.y >= 0.0 and at.y + size.y <= screen.y:
			return at
	var right := Vector2(card.end.x + CARD_GAP, clampf(card.position.y, 0.0, maxf(screen.y - size.y, 0.0)))
	if right.x + size.x <= screen.x:
		return right
	return Vector2(card.position.x - CARD_GAP - size.x, right.y)


## `target`'s entry among `shoves`, or an empty one.
func _shove_of(shoves: Array, target: Dictionary) -> Dictionary:
	for shove in shoves:
		if is_same(shove.who, target):
			return shove
	return {}


## "Shoved 2 tiles, into a wall: 12 damage" - what the prompt says of one shove (option
## A, the designer's), `already` being what the blow itself does to them.
func _shove_line(shove: Dictionary, already: int, target: Dictionary) -> Label:
	var said := ""
	var colour := HIT_PREVIEW_WINS
	if shove.stays != "":
		said = "Stays put: %s" % shove.stays
		colour = HIT_PREVIEW_LOSES
	elif shove.get("over_the_edge", false):
		said = "Over the edge: lost"
	elif shove.steps > 0:
		said = "%s %d tile%s" % ["Dragged" if shove.pulled else "Shoved", shove.steps, "" if shove.steps == 1 else "s"]
	var ran_into := ""
	if shove.wall:
		ran_into = "a wall"
	elif not shove.into.is_empty():
		ran_into = shove.into.get("name", "somebody")
	if ran_into != "":
		said += (", into %s" % ran_into) if said != "" else "Shoved into %s" % ran_into
		if shove.damage > 0:
			said += ": %d damage" % shove.damage
			if already + shove.damage >= target.get("hp", 0):
				said += THING_BREAKS if target.has("object") else " - lethal"
		if shove.dazes != "":
			said += ", %s" % shove.dazes
	if not shove.drift.is_empty():
		said = (said + "; " if said != "" else "") + "blown off course from their next turn: any of the tiles marked"
	return _hit_label(said, 12, colour)


## `line` said of `who`, under what `rows` (by id) has of them already, else in a row of its own.
func _say_of(rows: Dictionary, caster: Dictionary, who: Dictionary, line: Label):
	var id: int = who.get("id", -1)
	if rows.has(id):
		rows[id].add_child(line)
		return
	var row := VBoxContainer.new()
	row.add_theme_constant_override("separation", 0)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(_bystander_row(caster, who, line))
	_hit_rows.add_child(row)
	rows[id] = row


## Somebody it would move or be run into, though it is not aimed at them.
func _bystander_row(caster: Dictionary, who: Dictionary, line: Label) -> Control:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var whose := HIT_PREVIEW_ALLY if who.get("side", -1) == caster.get("side", -2) else HIT_PREVIEW_ENEMY
	row.add_child(_hit_label(who.get("name", "?"), 13, HIT_PREVIEW_THING if who.has("object") else whose))
	row.add_child(line)
	return row


## One target: who, what it does to them, and - for a contest - how it goes. `shoved`:
## a line about that follows, so "no damage" needs no saying if that is all it does.
func _hit_row(caster: Dictionary, target: Dictionary, skill: SkillDefinition, hit: Dictionary, shoved := false) -> Control:
	var row := VBoxContainer.new()
	row.add_theme_constant_override("separation", 0)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var side_colour = HIT_PREVIEW_ALLY if target.side == caster.side else HIT_PREVIEW_ENEMY
	if target.has("object"):
		side_colour = HIT_PREVIEW_THING
	var line := HBoxContainer.new()
	line.add_theme_constant_override("separation", 10)
	line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	line.add_child(_hit_label(target.name, 15, side_colour))
	if not hit.contested and hit.hit_chance < 100:
		line.add_child(_hit_label("%d%% to hit" % hit.hit_chance, 12, TAB_OFF))
	var does := _what_it_does(hit)
	# A thing: broken, not killed; and one that takes no harm says so (Combat.predict_hit gives it no damage).
	if target.has("object") and hit.deals_damage:
		does = _harm_to_a_thing(hit, target)
	if not (shoved and does == "no damage"):
		line.add_child(_hit_label(does, 15, HIT_PREVIEW_WINS))
	row.add_child(line)
	# PROPOSAL show applicable passives for this target without rolling.
	if caster.get("side", -1) == 0 and not target.has("object") and combat != null:
		var healing := combat.heal_effect_of(skill) != null
		var helped := []
		for passive in combat.active_passives(caster):
			var boosts: bool = healing and (passive.heal_bonus > 0 or passive.heals_lift > 0 or passive.heals_leave != null)
			if passive.blessed_in_bright > 0 and target.has("position") and combat.light_level_of(target) == Light.Level.BRIGHT:
				boosts = boosts or healing or (skill.deals_damage and combat.effective_damage_type(caster, skill.damage_type) == Damage.Type.IDOL)
			if boosts:
				helped.append(passive.name)
		if not helped.is_empty():
			row.add_child(_hit_label("◆ " + " · ".join(helped), 12, FieldGuide.GOLD))
	# Something that breaks: its health, and what is left after.
	if Combat.is_structure(target) and hit.deals_damage and hit.damage > 0:
		row.add_child(_hit_label(_health_after(int(target.get("hp", 0)), int(target.get("max_hp", 0)), int(hit.damage)), 12, HIT_PREVIEW_WINS))
	if hit.contested:
		var verdict: String
		if hit.wins:
			verdict = "lands in full"
		elif hit.deals_damage:
			verdict = "shrugged off - 50% Damage Mitigation, nothing else"
		else:
			verdict = "shrugged off - nothing lands"
		# Whose number is whose: the caster's own attribute, or the bottle's
		# power for a thrown item, which owes nothing to the thrower.
		var ours = hit.our_stat_name if skill is ItemDefinition else "your " + hit.our_stat_name
		row.add_child(_hit_label("Their %s %d vs %s %d: %s" % [
			hit.their_stat_name, hit.their_stat, ours, hit.our_stat, verdict],
			12, HIT_PREVIEW_WINS if hit.wins else HIT_PREVIEW_LOSES))
		if not hit.wins and not hit.dropped.is_empty():
			row.add_child(_hit_label("Loses: %s" % ", ".join(hit.dropped), 12, HIT_PREVIEW_LOSES))

	# Lying down, what that does to this one.
	if hit.prone != "":
		row.add_child(_hit_label(hit.prone, 12, HIT_PREVIEW_WINS))
	# Aiming a Steal: what there is to take.
	if Combat.steals(skill) and target.side != caster.side:
		row.add_child(_carried_line(target))
	return row


## A tile of the map that breaks, caught by the blow (Combat.breakables_if_aimed): what it is, the damage, and what is left.
func _thing_row(name: String, health: int, most: int, blow: int) -> Control:
	var row := VBoxContainer.new()
	row.add_theme_constant_override("separation", 0)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var line := HBoxContainer.new()
	line.add_theme_constant_override("separation", 10)
	line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	line.add_child(_hit_label(name, 15, HIT_PREVIEW_THING))
	line.add_child(_hit_label("%d damage%s" % [blow, THING_BREAKS if blow >= health else ""], 15, HIT_PREVIEW_WINS))
	row.add_child(line)
	row.add_child(_hit_label(_health_after(health, most, blow), 12, HIT_PREVIEW_WINS))
	return row


## After the damage to a thing, when it is enough to break it (the designer's words, 2026-12-10).
const THING_BREAKS := ". It breaks!"


## What a blow does to a thing on the map: the damage, and whether it breaks; or that it takes none.
func _harm_to_a_thing(hit: Dictionary, thing: Dictionary) -> String:
	if hit.damage <= 0:
		return "is immune to damage"
	return "%d damage%s" % [hit.damage, THING_BREAKS if hit.damage >= int(thing.get("hp", 0)) else ""]


## "Health 150 / 150: 102 left after", or "...: breaks".
func _health_after(health: int, most: int, damage: int) -> String:
	if damage >= health:
		return "Health %d / %d: breaks" % [health, maxi(most, health)]
	return "Health %d / %d: %d left after" % [health, maxi(most, health), health - damage]


## What a charge (Breakthrough) does to one in its way (Combat.charge_outcome).
func _charge_line(charge: Dictionary, target: Dictionary, caster: Dictionary, driven_aside: bool) -> Label:
	if driven_aside:
		return _hit_label("%s pushes through %s, setting them aside." % [caster.get("name", "?"), target.get("name", "?")], 12, HIT_PREVIEW_WINS)
	# Whoever holds against it, is bigger, or has nowhere to be pushed to.
	if is_same(charge.held, target) or is_same(charge.stopper, target):
		return _hit_label("%s is too strong to be pushed aside, %s's charge ends here." % [target.get("name", "?"), caster.get("name", "?")], 12, HIT_PREVIEW_LOSES)
	return _hit_label("", 12, HIT_PREVIEW_WINS)


## What `target` carries, container by container, as a Steal would find it - it
## empties one of them, chosen as it lands.
func _carried_line(target: Dictionary) -> Label:
	var lines := []
	for choice in combat.carries_as_seen(target):
		var names := []
		for key in choice.items:
			var item: ItemDefinition = ItemDatabase.item(key)
			names.append(item.name if item != null else key)
		lines.append("%s: %s" % [choice.label, ", ".join(names)])
	var text := "Carries - %s" % "\n".join(lines) if not lines.is_empty() else "Carries nothing"
	return _hit_label(text, 12, HIT_PREVIEW_WINS if not lines.is_empty() else TAB_OFF)


## The prompt for somebody a Steal cannot be let go at right now - out of reach,
## or with nothing on them - still saying what they carry, and why not.
func show_carried(skill_key: String, target: Dictionary, why_not: String):
	if combat == null or exploration_mode or not SkillDatabase.skills.has(skill_key):
		hide_hit_preview()
		return
	if _hit_preview == null:
		_build_hit_preview()
	for row in _hit_rows.get_children():
		_hit_rows.remove_child(row)
		row.queue_free()
	_clear_ghosts()
	_hit_rows.add_child(_hit_label(SkillDatabase.skills[skill_key].name, 13, TAB_OFF))
	var line := HBoxContainer.new()
	line.add_theme_constant_override("separation", 10)
	line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	line.add_child(_hit_label(target.name, 15, HIT_PREVIEW_ENEMY))
	line.add_child(_hit_label(why_not, 13, HIT_PREVIEW_LOSES))
	_hit_rows.add_child(line)
	_hit_rows.add_child(_carried_line(target))
	_show_preview_rows()
	_hit_preview.reset_size()
	_place_hit_preview()


## The headline for one target: damage, a heal, or what else lands.
func _what_it_does(hit: Dictionary) -> String:
	var parts := []
	if hit.deals_damage:
		parts.append("%d damage%s" % [hit.damage, " - lethal" if hit.lethal else ""])
	if hit.heal > 0:
		parts.append("heals %d" % hit.heal)
	if not hit.also.is_empty():
		parts.append("+ " + ", ".join(hit.also))
	if parts.is_empty():
		return "no damage"
	return "  ".join(parts)


func _hit_label(text: String, size: int, colour: Color) -> Label:
	var label := Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_color", colour)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return label


## --- What a skill will actually do ---
##
## The tooltip used to print the rule behind a number - "Intellect x1.5" - and
## leave the arithmetic to the player. These work the number out instead, from
## whoever's turn it is against the enemies actually standing on the board, so
## what the tooltip promises is what the log will report.


## Whoever is choosing a skill right now, or an empty dictionary out of battle.
## Whose hands a tooltip is being worked out for, when it is not the hands of
## whoever is acting. Set only for the length of one build_skill_tooltip call -
## see build_skill_tooltip's `in_the_hands_of`.
var _tooltip_subject: Dictionary = {}


func _caster() -> Dictionary:
	if not _tooltip_subject.is_empty():
		return _tooltip_subject
	if combat == null or not combat.has_method("get_current_combatant"):
		return {}
	var current = combat.get_current_combatant()
	return current if current != null else {}


## The attribute `skill` is worked out from in the hands the tooltip is for -
## its own, unless a passive of theirs says otherwise.
func _scaling_stat(skill: SkillDefinition) -> int:
	var caster = _caster()
	if caster.is_empty() or combat == null or not combat.has_method("scaling_stat_of"):
		return skill.scaling_stat
	return combat.scaling_stat_of(caster, skill)


## The passive putting every skill in those hands on one stat, or null.
func _scaling_moved_by() -> PassiveDefinition:
	var caster = _caster()
	if caster.is_empty() or combat == null or not combat.has_method("scaling_stat_from"):
		return null
	return combat.scaling_stat_from(caster)


## What `skill` swings for in the hands of whoever is acting, before the target
## on the other end of it soaks any. -1 with nobody to ask.
func _base_damage(skill: SkillDefinition) -> int:
	var caster = _caster()
	if skill == null or caster.is_empty():
		return -1
	if combat == null:
		return _base_damage_with_no_fight(caster, skill)
	if not combat.has_method("base_skill_damage"):
		return -1
	return combat.base_skill_damage(caster, skill)


## What `skill` swings for in `entry`'s hands with no fight on (a sheet's entry on a map, the spells being prepared): the
## sheet's own arithmetic (CharacterSheet.expected_damage), power behind it times its multiplier.
static func _base_damage_with_no_fight(entry: Dictionary, skill: SkillDefinition) -> int:
	return CharacterSheet.damage_on_the_map(entry, skill)


## What one tick of a lingering effect is worth, as a number. -1 when there is
## nothing to scale off, which is an item's condition and says to fall back to
## the flat range written on it.
##
## Aimed at somebody else this is the BASE figure, before their defence and
## resistance take their share - the same promise the Base Damage line above it
## makes, and the only honest one while who it lands on is still unsettled. It
## used to be worked out against whichever enemies happened to be standing
## about and shown as a spread, which read as the tick rolling dice rather than
## as the targets differing.
##
## Turned on the caster the target IS settled - Trailblaze sets its own caster
## alight - so there the real figure is known and is what gets shown.
func _tick_figure(skill: SkillDefinition, damage_type: int, modifier: float, on_self: bool) -> int:
	var caster = _caster()
	if skill == null or caster.is_empty() or combat == null:
		return -1
	var base = combat.dot_base_damage(caster, skill, modifier)
	if base <= 0.0:
		return -1
	if on_self:
		return combat.resisted_damage(caster, damage_type, combat.dot_tick(caster, base, 0, 0))
	return maxi(roundi(base), 0)


## What a collision from this skill is worth in the hands of whoever is acting,
## before the one who lands soaks it. -1 with nobody to ask, and 0 for a shove
## that does not hurt.
func _collision_damage(skill: SkillDefinition, effect: EffectDefinition) -> int:
	var caster = _caster()
	if skill == null or caster.is_empty() or combat == null or not combat.has_method("collision_impact"):
		return -1
	return combat.collision_impact(caster, effect, skill)


## What a hit this skill turns on its own caster would actually take off them,
## defence and resistance and all. -1 with nobody to ask.
func _damage_to_self(skill: SkillDefinition, effect: EffectDefinition) -> int:
	var caster = _caster()
	if skill == null or caster.is_empty() or combat == null or not combat.has_method("skill_damage"):
		return -1
	# The same two steps do_damage takes, in the same order.
	var raw = combat.skill_damage(caster, caster, skill)
	return combat.resisted_damage(caster, effect.damage_type, raw)


## What one tick of `condition` would take off whoever is standing opposite,
## inflicted by `skill` in the hands of whoever is acting. Empty for a condition
## that does not burn at all.
func _condition_tick(effect: EffectDefinition, skill: SkillDefinition) -> String:
	var condition: ConditionDefinition = effect.condition
	if condition == null:
		return ""
	var flavour = Damage.type_name(condition.dot_type).to_lower()
	# The effect's own strength when it sets one, so the preview shows what THIS
	# skill's version of the condition costs rather than the condition's.
	# And as strong as it is in these hands: their level's rank, an enemy's share (Combat.dot_strength_of).
	var ticks = _tick_figure(skill, condition.dot_type,
		Combat.dot_strength_of(_caster(), skill, effect) if skill != null else effect.condition_dot_strength(), effect.applies_to_caster)
	if ticks >= 0:
		return "%s%d %s damage a turn" % [
			"" if effect.applies_to_caster else "base ", ticks, flavour]
	# Nothing to scale off at all - a condition applied by hand, with no skill
	# and no item behind it - falls back to the range written on the condition.
	if condition.dot_max > 0:
		return "%d-%d %s damage a turn" % [condition.dot_min, condition.dot_max, flavour]
	return ""


## What a heal from whoever is acting would restore, or -1 with nobody to ask.
func _heal_amount(skill: SkillDefinition, effect: EffectDefinition = null) -> int:
	var caster = _caster()
	if skill == null or caster.is_empty() or combat == null or not combat.has_method("heal_amount"):
		return -1
	# The effect goes with it, because a heal can carry its own dial - the
	# panel showing the skill's instead would promise the wrong number on
	# anything that both cuts and mends.
	return combat.heal_amount(caster, skill, effect)


## --- What is currently on somebody ---


## Hangs a strip of condition marks on `holder` and keeps it in step with what
## `comb` is actually suffering. Built on demand rather than in the scene, since
## the portraits and queue icons are themselves built on demand.
##
## `where` is a layout preset: the party portraits carry theirs beside the face,
## the turn queue underneath it, which is where there is room in each.
## Marks under a face in the turn queue: small enough that three sit side by
## side within the face's own width, then onto the next line.
const QUEUE_MARK_SIZE := Vector2(14, 14)
const QUEUE_MARK_COLUMNS := 3
## Beside a party portrait there is room to the right, but not the whole map's
## worth: four across, then down.
const PORTRAIT_MARK_COLUMNS := 4


func _refresh_conditions(holder: Control, comb: Dictionary):
	# A party portrait keeps its face under Layout; a queue face is the face.
	var anchor: Control = holder.get_node_or_null("Layout/Icon")
	if anchor == null:
		anchor = holder.get_node_or_null("Icon")
	if anchor == null:
		anchor = holder
	var strip: ConditionStrip = anchor.get_node_or_null("Conditions")
	if strip == null:
		strip = ConditionStrip.new()
		strip.name = "Conditions"
		strip.mouse_filter = Control.MOUSE_FILTER_PASS
		# Where the face is decides where its marks go - not whose side they are
		# on. A party member's face in the queue used to take the party column's
		# placement, beside it, and so sat on top of the next face along.
		var in_queue = holder.get_parent() == $TurnQueue/Queue
		strip.set_meta("in_queue", in_queue)
		if in_queue:
			strip.mark_size = QUEUE_MARK_SIZE
			strip.columns = QUEUE_MARK_COLUMNS
		else:
			strip.columns = PORTRAIT_MARK_COLUMNS
		anchor.add_child(strip)
	strip.show_for(comb, combat)
	_place_strip(strip)


## Pins the strip to its face at exactly the size its marks need, every time
## they change. Left to grow on its own it never shrank back when a condition
## wore off, and the marks left behind sat off to one side.
func _place_strip(strip: ConditionStrip):
	var need := strip.get_combined_minimum_size()
	if strip.get_meta("in_queue", false):
		# On the face, from its top-left corner: the queue runs down the
		# screen, so under the face is the next face. Three to a line, three
		# lines, fit the face exactly.
		strip.anchor_left = 0.0
		strip.anchor_right = 0.0
		strip.anchor_top = 0.0
		strip.anchor_bottom = 0.0
		strip.offset_left = 1.0
		strip.offset_right = 1.0 + need.x
		strip.offset_top = 1.0
		strip.offset_bottom = 1.0 + need.y
		# The face acting now is drawn larger; its marks stay everybody else's
		# size, or they grow out past it.
		strip.pivot_offset = Vector2.ZERO
		var face_scale: Vector2 = strip.get_parent().scale
		strip.scale = Vector2.ONE / face_scale if face_scale.x > 0.0 else Vector2.ONE
	else:
		# Beside the portrait, centred on it top to bottom.
		strip.anchor_left = 1.0
		strip.anchor_right = 1.0
		strip.anchor_top = 0.5
		strip.anchor_bottom = 0.5
		strip.offset_left = 8.0
		strip.offset_right = 8.0 + need.x
		strip.offset_top = -need.y * 0.5
		strip.offset_bottom = need.y * 0.5


## --- Combined Load ---
##
## The Gunner's Combined Load (SkillDefinition.combines_ammo): two of the
## caster's loads picked here, then aimed as the one shot they make together
## (SkillDefinition.combined).

## The picker on screen, or null.
var ammo_picker: PanelContainer = null
var _ammo_chosen: Array = []


## The loads `comb` can fire now, by key.
func ammo_of(comb: Dictionary) -> Array:
	var found := []
	if combat == null or comb.is_empty():
		return found
	for key in comb.get("skill_list", []):
		var skill: SkillDefinition = SkillDatabase.skills.get(key)
		if skill != null and skill.is_ammo and combat.meets_level_for(comb, skill) and combat.can_afford_skill(comb, skill):
			found.append(key)
	return found


## Puts up the choice of two loads over the action panel.
func open_ammo_picker(comb: Dictionary, as_secondary: bool):
	close_ammo_picker()
	_ammo_chosen = []
	ammo_picker = PanelContainer.new()
	ammo_picker.name = "AmmoPicker"
	ammo_picker.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	ammo_picker.grow_horizontal = Control.GROW_DIRECTION_BOTH
	ammo_picker.grow_vertical = Control.GROW_DIRECTION_BOTH
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 8)
	ammo_picker.add_child(column)
	var title := Label.new()
	title.text = "Combined Load - pick two"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(title)
	var load_button := Button.new()
	for key in ammo_of(comb):
		var skill: SkillDefinition = SkillDatabase.skills[key]
		var toggle := Button.new()
		toggle.name = "Ammo_" + key
		toggle.toggle_mode = true
		toggle.text = skill.name
		toggle.icon = skill.icon
		toggle.expand_icon = true
		toggle.custom_minimum_size = Vector2(240, 40)
		toggle.toggled.connect(func(on: bool):
			if on and not _ammo_chosen.has(key):
				_ammo_chosen.append(key)
			elif not on:
				_ammo_chosen.erase(key)
			# Two at most: picking a third lets go of the first.
			while _ammo_chosen.size() > 2:
				var dropped = _ammo_chosen.pop_front()
				var other = ammo_picker.find_child("Ammo_" + dropped, true, false)
				if other != null:
					other.set_pressed_no_signal(false)
			load_button.disabled = _ammo_chosen.size() != 2)
		column.add_child(toggle)
	load_button.name = "Load"
	load_button.text = "Load both"
	load_button.disabled = true
	load_button.pressed.connect(func(): _fire_combined(as_secondary))
	column.add_child(load_button)
	var cancel := Button.new()
	cancel.name = "Cancel"
	cancel.text = "Cancel"
	cancel.pressed.connect(close_ammo_picker)
	column.add_child(cancel)
	add_child(ammo_picker)
	FocusOnDemand.attach(ammo_picker, column.get_child(1))


func close_ammo_picker():
	if ammo_picker != null:
		ammo_picker.queue_free()
		ammo_picker = null


## --- Which action an item spends ---
##
## Somebody who can use an item with either action (Cyrus's Quick Hands, or a
## Gate Nade through Gate Nades As Secondary) is asked which, when both are still there -
## the main action to keep the secondary for something else, or the other way
## round. With only one left, that one is spent without asking.

## The choice on screen, or null.
var slot_picker: PanelContainer = null


## Whether using `item` is a choice of actions for `comb` right now.
func item_slot_is_a_choice(comb: Dictionary, item: SkillDefinition) -> bool:
	if combat == null or comb.is_empty() or item.is_secondary:
		return false
	var either_slot: bool = combat.items_as_secondary(comb) \
		or (combat.is_gate_nade(item) and combat.gate_nades_as_secondary(comb))
	return either_slot and not comb.get("skill_used_this_turn", false) and not comb.get("secondary_used_this_turn", false)


## Asks which action `comb` spends on the item `key`.
func open_slot_picker(comb: Dictionary, key: String):
	close_slot_picker()
	var item: SkillDefinition = SkillDatabase.skills[key]
	slot_picker = _SlotPicker.new()
	slot_picker.name = "SlotPicker"
	slot_picker.hud = self
	slot_picker.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	slot_picker.grow_horizontal = Control.GROW_DIRECTION_BOTH
	slot_picker.grow_vertical = Control.GROW_DIRECTION_BOTH
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 8)
	slot_picker.add_child(column)
	var title := Label.new()
	title.text = "%s - with which action?" % item.name
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(title)
	var granted_by: PassiveDefinition = combat.gate_nades_as_secondary_from(comb) if combat.is_gate_nade(item) and not combat.items_as_secondary(comb) \
		else combat.items_as_secondary_from(comb)
	for secondary in [false, true]:
		var button := Button.new()
		button.name = "Secondary" if secondary else "Main"
		button.text = "Secondary action" if secondary else "Main action"
		if secondary and granted_by != null:
			button.text += " (%s)" % granted_by.name
		button.custom_minimum_size = Vector2(260, 40)
		button.pressed.connect(choose_item_slot.bind(key, secondary))
		column.add_child(button)
	var cancel := Button.new()
	cancel.name = "Cancel"
	cancel.text = Pad.hint("Cancel", &"ui_cancel")
	cancel.pressed.connect(close_slot_picker)
	column.add_child(cancel)
	add_child(slot_picker)
	FocusOnDemand.attach(slot_picker, column.get_child(1))


## Uses the item `key` with the secondary action, or the main.
func choose_item_slot(key: String, secondary: bool):
	close_slot_picker()
	controller.set_selected_skill(key, secondary)
	controller.begin_target_selection()


func close_slot_picker():
	if slot_picker != null:
		slot_picker.queue_free()
		slot_picker = null


## The picker itself: Escape, the pad's back button or a right click put it away.
## Cracks `face` in the turn queue, or mends it: somebody whose foreseen turn
## the party changed (Combat._future_changed), until their next turn begins.
func _set_crack(face: Control, on: bool):
	var crack = face.get_node_or_null("Crack")
	if on and crack == null:
		crack = _Crack.new()
		crack.name = "Crack"
		crack.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		crack.mouse_filter = Control.MOUSE_FILTER_IGNORE
		face.add_child(crack)
	elif not on and crack != null:
		face.remove_child(crack)
		crack.queue_free()


## Marks `face` in the turn queue as having something readied (Combat "Ready"),
## in the violet the board draws a readied area in - or takes the mark off.
func _set_ready_badge(face: Control, on: bool):
	var badge = face.get_node_or_null("ReadyBadge")
	if on and badge == null:
		badge = _ReadyBadge.new()
		badge.name = "ReadyBadge"
		badge.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
		face.add_child(badge)
	elif not on and badge != null:
		face.remove_child(badge)
		badge.queue_free()


## A small violet eye in a face's top corner: watching, ready to act.
class _ReadyBadge extends Control:
	const FILL := Color(0.62, 0.42, 1.0, 0.95)
	const EDGE := Color(0.08, 0.04, 0.16, 0.9)
	const PUPIL := Color(1.0, 1.0, 1.0, 0.95)

	func _draw():
		var radius := minf(size.x, size.y) * 0.16
		var centre := Vector2(size.x - radius - 2.0, radius + 2.0)
		draw_circle(centre, radius + 1.5, EDGE)
		draw_circle(centre, radius, FILL)
		draw_circle(centre, radius * 0.38, PUPIL)


## A crack across a face: a jagged line corner to corner with a branch off it,
## pale over a dark edge so it reads on any portrait.
class _Crack extends Control:
	const LINE := Color(0.85, 1.0, 0.98, 0.95)
	const SHADOW := Color(0.02, 0.08, 0.08, 0.85)

	func _draw():
		var s := size
		var main := PackedVector2Array([Vector2(0.18, 0.04) * s, Vector2(0.36, 0.3) * s, Vector2(0.3, 0.46) * s,
			Vector2(0.55, 0.62) * s, Vector2(0.5, 0.78) * s, Vector2(0.78, 0.98) * s])
		var branch := PackedVector2Array([Vector2(0.3, 0.46) * s, Vector2(0.12, 0.6) * s, Vector2(0.06, 0.74) * s])
		var twig := PackedVector2Array([Vector2(0.55, 0.62) * s, Vector2(0.82, 0.52) * s, Vector2(0.94, 0.58) * s])
		for line in [main, branch, twig]:
			draw_polyline(line, SHADOW, 5.0)
		for line in [main, branch, twig]:
			draw_polyline(line, LINE, 2.0)


class _SlotPicker extends PanelContainer:
	var hud = null

	func _input(event: InputEvent):
		if event.is_action_pressed(&"ui_cancel") \
				or (event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_RIGHT):
			get_viewport().set_input_as_handled()
			if hud != null:
				hud.close_slot_picker()


## The two loads picked, aimed as one.
func _fire_combined(as_secondary: bool):
	if _ammo_chosen.size() != 2:
		return
	var key := SkillDefinition.combined(_ammo_chosen[0], _ammo_chosen[1])
	close_ammo_picker()
	if key == "":
		return
	controller.set_selected_skill(key, as_secondary)
	controller.begin_target_selection()
