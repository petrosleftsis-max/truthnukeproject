extends CanvasLayer
## Simple pause/options overlay, independent of the combat HUD - works no
## matter whose turn it is or what's happening. Escape toggles the Pause
## panel (title "Pause", with "Glossary", "Options", "Arena Mode" and "Main
## Menu"); Options swaps to fullscreen / fake fullscreen / windowed and a
## resolution picker with the volume sliders under them, and Glossary swaps to
## the same book the main menu opens.
## The sliders are the same ones the main menu shows (ui/volume_sliders.gd)
## and are driven with the mouse - the arrow keys belong to the button loop
## here. Picking a resolution just resizes the actual game window - the project's
## canvas_items stretch mode (set up when the game was moved to widescreen
## resolutions) handles rescaling everything else automatically, so nothing
## else needs to happen here.
##
## Whichever panel is showing takes keyboard focus, so the arrow keys (and
## Tab) cycle its buttons and Enter/Space presses the focused one. That focus
## is also what stops CameraController panning the map underneath - it skips
## keyboard panning whenever anything holds focus, which only ever happens
## here, since every combat HUD button is focus_mode = None.
##
## To add another resolution option later: duplicate one of the buttons
## under OptionsPanel/VBox in the editor, give it new text, add it to
## _options_buttons below, and connect its pressed signal in _ready().

@export var controller: CController

## The switch for a fight's grid lines (GameSettings.grid_always).
const GridToggle := preload("res://ui/grid_toggle.gd")
const GuideChoice := preload("res://ui/guide_choice.gd")

@onready var _pause_buttons: Array = [
	$PausePanel/VBox/GlossaryButton,
	$PausePanel/VBox/OptionsButton,
	$PausePanel/VBox/LevelSelectButton,
	$PausePanel/VBox/MainMenuButton,
]
@onready var _options_buttons: Array = [
	$OptionsPanel/VBox/Res1280Button,
	$OptionsPanel/VBox/Res1920Button,
	$OptionsPanel/VBox/Res2560Button,
]

## Built rather than placed, so the sliders and what they do live in one place
## shared with the main menu (see ui/volume_sliders.gd).
var _volume: VolumeSliders = null
## How fast enemy turns play - the same picker as the main menu's Options.
var _speed: BattleSpeedPicker = null
## How the game sits on the screen - the same picker as the main menu's
## Resolution.
var _window_mode: WindowModePicker = null
## Restart Stage, and every Pause button whether shown or not.
var _restart: Button = null
## Party Management (Coop, Net), on a map or in a fight: who steers whom,
## joining - and over a network, asking the other player for a change.
var _players: Button = null
var _all_pause_buttons: Array = []


## Restart Stage shown only while there is a stealth map to start over, and
## the keyboard's loop round whatever is shown. Level Select not in a dungeon,
## whose run a fight picked from the list would step outside of.
var _techniques: Button


func _edit_techniques():
	var run := Campaign.enfina_trial
	var chosen = await load("res://ui/technique_picker.gd").open(self, "").edit(run.get("equipped", []), false, not run.get("editing", true))
	if chosen is Array and chosen.is_empty():
		Campaign.stop_techniques()
	elif chosen != null:
		Campaign.choose_techniques(chosen)


func _offer_restart():
	_techniques.visible = load("res://combat/EnfinaTrial.gd").in_grove() and get_tree().current_scene is ExplorationScene and not Net.follows()
	_restart.visible = Campaign.can_restart_stealth()
	_players.visible = get_tree().current_scene is ExplorationScene or get_tree().current_scene is GameScene
	_save_button.visible = SaveGame.why_not(get_tree()) == ""
	_load_button.visible = SaveGame.latest() != ""
	$PausePanel/VBox/LevelSelectButton.visible = not Campaign.in_dungeon()
	_pause_buttons = _all_pause_buttons.filter(func(button): return button.visible)
	FocusLoop.link(_pause_buttons)


## Party Management: the Players panel over the map (ExplorationScene
## .open_players) or the fight (PlayersPanel.open_over) - a second player
## joining, the party shared out again, a change asked for over a network.
func _on_players_pressed():
	var scene = get_tree().current_scene
	_close()
	if scene is ExplorationScene:
		scene.open_players("", true)
	elif scene is GameScene:
		PlayersPanel.open_over(scene)


func _on_restart_pressed():
	_close()
	Campaign.restart_stealth()

## The same book the main menu opens, built the same way and for the same
## reason: one glossary, read from wherever you happen to be. It wants far more
## room than the other two panels, since it is a list and a page side by side.
var _glossary: GlossaryPanel = null
var _glossary_panel: PanelContainer = null

## Whatever held the keyboard when this opened, handed back when it closes.
var _focus_before: Control = null


func _ready():
	# The whole point of this menu is that nothing happens while it is up, so
	# it has to be the one thing that still runs while the game is held. See
	# MenuPause.
	process_mode = Node.PROCESS_MODE_ALWAYS
	$PausePanel.visible = false
	$OptionsPanel.visible = false
	$PausePanel/VBox/GlossaryButton.pressed.connect(_on_glossary_pressed)
	$PausePanel/VBox/OptionsButton.pressed.connect(_on_options_pressed)
	$PausePanel/VBox/LevelSelectButton.pressed.connect(_on_level_select_pressed)
	$PausePanel/VBox/MainMenuButton.pressed.connect(_on_main_menu_pressed)
	# Start a stealth map over, from the map or the fight a catch started. Only
	# shown while there is one to start over - see _offer_restart.
	_restart = Button.new()
	_restart.name = "RestartButton"
	_restart.text = "Restart Stage"
	_restart.pressed.connect(_on_restart_pressed)
	$PausePanel/VBox.add_child(_restart)
	$PausePanel/VBox.move_child(_restart, $PausePanel/VBox/OptionsButton.get_index() + 1)
	# Save and Load, after Restart Stage. Save only shown where the game can be
	# saved - a map, not a fight or a stealth map (SaveGame.why_not) - and Load
	# only once there is something to load.
	_save_button = Button.new()
	_save_button.name = "SaveButton"
	_save_button.text = "Save Game"
	_save_button.pressed.connect(_open_saves.bind(true))
	$PausePanel/VBox.add_child(_save_button)
	$PausePanel/VBox.move_child(_save_button, _restart.get_index() + 1)
	_load_button = Button.new()
	_load_button.name = "LoadButton"
	_load_button.text = "Load Game"
	_load_button.pressed.connect(_open_saves.bind(false))
	$PausePanel/VBox.add_child(_load_button)
	$PausePanel/VBox.move_child(_load_button, _save_button.get_index() + 1)
	_players = Button.new()
	_players.name = "PlayersButton"
	_players.text = "Party Management"
	_players.pressed.connect(_on_players_pressed)
	$PausePanel/VBox.add_child(_players)
	$PausePanel/VBox.move_child(_players, _load_button.get_index() + 1)
	_all_pause_buttons = _pause_buttons.duplicate()
	_all_pause_buttons.insert(_all_pause_buttons.find($PausePanel/VBox/OptionsButton) + 1, _restart)
	_all_pause_buttons.insert(_all_pause_buttons.find(_restart) + 1, _save_button)
	_all_pause_buttons.insert(_all_pause_buttons.find(_save_button) + 1, _load_button)
	_all_pause_buttons.insert(_all_pause_buttons.find(_load_button) + 1, _players)
	_techniques = Button.new()
	_techniques.text = "Enfina trial · Techniques"
	_techniques.pressed.connect(_edit_techniques)
	$PausePanel/VBox.add_child(_techniques)
	_all_pause_buttons.append(_techniques)
	_offer_restart()
	$OptionsPanel/VBox/Res1280Button.pressed.connect(func(): set_resolution(1280, 720))
	$OptionsPanel/VBox/Res1920Button.pressed.connect(func(): set_resolution(1920, 1080))
	$OptionsPanel/VBox/Res2560Button.pressed.connect(func(): set_resolution(2560, 1440))
	# Fullscreen, fake fullscreen or windowed, above the sizes and first in the
	# keyboard loop.
	_window_mode = WindowModePicker.new()
	$OptionsPanel/VBox.add_child(_window_mode)
	$OptionsPanel/VBox.move_child(_window_mode, $OptionsPanel/VBox/Title.get_index() + 1)
	_options_buttons = _window_mode.buttons + _options_buttons
	# Its three buttons join the keyboard loop after the resolutions, and the
	# sliders below it last - left and right move a slider, so up and down are
	# what reach them, and without them in the loop a pad could not.
	_speed = BattleSpeedPicker.new()
	$OptionsPanel/VBox.add_child(_speed)
	_options_buttons.append_array(_speed.buttons)
	var ui_size := UiScalePicker.new()
	$OptionsPanel/VBox.add_child(ui_size)
	_options_buttons.append_array(ui_size.buttons)
	# Side by side: Options is as tall as it can be already.
	var switches := HBoxContainer.new()
	switches.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	switches.add_theme_constant_override("separation", 24)
	for switch in [FigureShapesToggle.new(), GridToggle.new()]:
		switches.add_child(switch)
		_options_buttons.append(switch)
	$OptionsPanel/VBox.add_child(switches)
	var guides := HBoxContainer.new()
	guides.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	guides.add_theme_constant_override("separation", 24)
	for what in [GuideChoice.What.QUESTS, GuideChoice.What.WAY]:
		var choice := GuideChoice.new(what)
		guides.add_child(choice)
		_options_buttons.append_array(choice.buttons)
	$OptionsPanel/VBox.add_child(guides)
	# Shake, flashes, camera sway, rumble and slow motion, in a panel of their own: Options is as tall as it can be already. Above the
	# volume, so the sliders stay last in the keyboard's loop.
	var comfort := Button.new()
	comfort.name = "ComfortButton"
	comfort.text = "Comfort"
	comfort.pressed.connect(func(): _show_panel(_comfort_panel, _comfort_controls))
	$OptionsPanel/VBox.add_child(comfort)
	_options_buttons.append(comfort)
	_build_comfort()
	_volume = VolumeSliders.new()
	$OptionsPanel/VBox.add_child(_volume)
	_options_buttons.append_array(_volume.sliders())
	_build_glossary()
	FocusLoop.link(_pause_buttons)
	FocusLoop.link(_options_buttons)


## Holds the keyboard's place on the first button of whatever is now visible,
## without lighting it up for somebody using the mouse. See FocusOnDemand.
var _keyboard: FocusOnDemand


## Shows one panel, hides the other, and remembers where the keyboard starts.
##
## Also stops the game. Blocking input was not enough on its own: a click that
## landed beside the panel rather than on it reached the map underneath and
## moved somebody, and whatever was already in flight carried on regardless.
func _show_panel(panel: Control, buttons: Array):
	if panel == $PausePanel:
		_offer_restart()
		buttons = _pause_buttons
	if not $PausePanel.visible and not $OptionsPanel.visible and not _glossary_showing() and not (_comfort_panel != null and _comfort_panel.visible):
		# Who had the keyboard before this opened. A dialogue balloon holds it
		# while a conversation is on, and Enter stops advancing the conversation
		# if it doesn't get it back.
		_focus_before = get_viewport().gui_get_focus_owner()
	MenuPause.hold(self)
	if Coop.on() and panel == $PausePanel:
		var paused := $PausePanel/VBox.get_node_or_null("WhoPaused") as Label
		if paused == null:
			paused = FieldGuide.note($PausePanel/VBox, "")
			paused.name = "WhoPaused"
		paused.text = "P%d · %s" % [Coop.player_here() + 1, "World paused" if get_tree().paused else "Menu open · world running"]
	$PausePanel.visible = panel == $PausePanel
	$OptionsPanel.visible = panel == $OptionsPanel
	if _glossary_panel != null:
		_glossary_panel.visible = panel == _glossary_panel
	if _comfort_panel != null:
		_comfort_panel.visible = panel == _comfort_panel
	if not buttons.is_empty():
		if _keyboard == null:
			_keyboard = FocusOnDemand.attach(self, buttons[0])
		else:
			_keyboard.remember(buttons[0])


## Closes the overlay and hands keyboard control back to the game - without
## the explicit release, the last button keeps focus while invisible and the
## camera stays frozen.
func _close():
	_close_saves()
	_looked_up = false
	$PausePanel.visible = false
	$OptionsPanel.visible = false
	if _glossary_panel != null:
		_glossary_panel.visible = false
	if _comfort_panel != null:
		_comfort_panel.visible = false
	MenuPause.release(self)
	var focused = get_viewport().gui_get_focus_owner()
	if focused != null:
		focused.release_focus()
	if is_instance_valid(_focus_before) and _focus_before.is_visible_in_tree():
		_focus_before.grab_focus()
	_focus_before = null


## Escape opens it and closes it - on a pad, Menu opens it and B or Menu close
## it, B alone being "back" and not "pause".
func _unhandled_input(event):
	if FieldGuide.up():
		return
	if event.is_action_pressed(&"glossary_lookup") and not event.is_echo():
		if _look_it_up(event):
			get_viewport().set_input_as_handled()
		return
	var pause: bool = event.is_action_pressed(&"pause")
	if not pause and not event.is_action_pressed(&"ui_cancel"):
		return
	if controller != null and controller.is_skill_selected():
		# Let CController's own Escape handling cancel the in-progress skill
		# targeting instead - that takes priority over opening this.
		return
	if saves_panel != null:
		var list := saves_panel.get_child(0) as SaveLoadPanel
		if list and list.pending != "":
			list._on_no()
			get_viewport().set_input_as_handled()
			return
		_close_saves()
		_show_panel($PausePanel, _pause_buttons)
	elif _comfort_panel != null and _comfort_panel.visible:
		# Back to Options, where it was opened from.
		_show_panel($OptionsPanel, _options_buttons)
	elif _glossary_showing() and _looked_up:
		# Opened by looking something up: back to the game, where it was looked up from.
		_close()
	elif $OptionsPanel.visible or _glossary_showing():
		# Escape from a sub-panel goes back to Pause rather than closing
		# everything, so one key does not drop you out of the game from three
		# screens deep.
		_show_panel($PausePanel, _pause_buttons)
	elif $PausePanel.visible:
		_close()
	elif pause and not MenuPause.held_by_another(self):
		# Not over another menu: Escape closes that one first, being "back"
		# too, but a pad's Menu is only "pause" and would open on top of it.
		_show_panel($PausePanel, _pause_buttons)
	else:
		return
	get_viewport().set_input_as_handled()


func _on_options_pressed():
	_show_panel($OptionsPanel, _options_buttons)


## --- Comfort ---
##
## How much of what moves the player wants (Comfort, ComfortDials): the same dials as the title screen's.

var _comfort_panel: PanelContainer = null
var _comfort_controls: Array = []


func _build_comfort():
	_comfort_panel = PanelContainer.new()
	_comfort_panel.name = "ComfortPanel"
	_comfort_panel.visible = false
	_comfort_panel.set_anchors_preset(Control.PRESET_CENTER)
	_comfort_panel.offset_left = -190.0
	_comfort_panel.offset_top = -190.0
	_comfort_panel.offset_right = 190.0
	_comfort_panel.offset_bottom = 190.0
	_comfort_panel.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_comfort_panel.grow_vertical = Control.GROW_DIRECTION_BOTH
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 16)
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	var title := Label.new()
	title.theme_type_variation = &"HeaderLabel"
	title.add_theme_font_size_override("font_size", 28)
	title.text = "Comfort"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(title)
	var dials := ComfortDials.new()
	box.add_child(dials)
	var back := Button.new()
	back.name = "BackButton"
	back.text = "Back"
	back.pressed.connect(func(): _show_panel($OptionsPanel, _options_buttons))
	box.add_child(back)
	_comfort_panel.add_child(box)
	add_child(_comfort_panel)
	_comfort_controls = dials.controls()
	_comfort_controls.append(back)
	FocusLoop.link(_comfort_controls)


func _glossary_showing() -> bool:
	return _glossary_panel != null and _glossary_panel.visible


## The book, in a panel of its own. Wide, because it puts a list of entries
## beside the page they open.
func _build_glossary():
	_glossary_panel = PanelContainer.new()
	_glossary_panel.name = "GlossaryPanel"
	_glossary_panel.visible = false
	_glossary_panel.set_anchors_preset(Control.PRESET_CENTER)
	_glossary_panel.offset_left = -420.0
	_glossary_panel.offset_top = -280.0
	_glossary_panel.offset_right = 420.0
	_glossary_panel.offset_bottom = 280.0
	_glossary_panel.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_glossary_panel.grow_vertical = Control.GROW_DIRECTION_BOTH
	_glossary = GlossaryPanel.new()
	# Back inside the book walks its own trail; Back on its first screen is
	# what hands the pause menu back, exactly as it hands the main menu back.
	_glossary.closed.connect(func():
		if _looked_up:
			_close()
		else:
			_show_panel($PausePanel, _pause_buttons))
	_glossary_panel.add_child(_glossary)
	add_child(_glossary_panel)


## Opened at its contents page rather than wherever it was last left, because
## pressing Glossary is starting again - the same as from the main menu.
func _on_glossary_pressed():
	_looked_up = false
	_show_panel(_glossary_panel, [])
	if _glossary != null and _glossary.has_method("show_contents"):
		_glossary.show_contents()


## Whether the glossary is up because something was looked up in it (glossary_lookup), not opened from this menu: then
## Escape, or Back on its first screen, goes straight back to the game.
var _looked_up := false


## Looking something up (the designer, 2026-12-06): the glossary opened at the page of whatever the pointer is on - a move's
## button, a condition's mark (GlossaryPanel.subject_under_pointer) - or at its contents with nothing there. Not over
## another menu. A pad's Share does it only in a fight with one player: on a map it hides the interface, and in co-op it pings.
func _look_it_up(event: InputEvent) -> bool:
	if _glossary == null or _glossary_showing() or $PausePanel.visible or MenuPause.held_by_another(self):
		return false
	if event is InputEventJoypadButton and (Coop.on() or get_tree().get_nodes_in_group(&"pad_board").is_empty()):
		return false
	var subject := GlossaryPanel.subject_under_pointer(get_viewport())
	_on_glossary_pressed()
	_looked_up = true
	if subject != "":
		_glossary.open_subject(subject)
	return true


## Jumps straight to the battle list. Exploration is the hub now, so this is
## the way to reach a fight without walking to it - handy for testing an
## encounter in isolation. It abandons whatever is on screen, so anything
## unresolved in the current battle is simply dropped.
func _on_level_select_pressed():
	# Let go before leaving, or the battle list arrives frozen.
	_close()
	# Remembered before anything is cleared, so the arena can hand the player
	# back to the fight or the map they left - including the tile they were
	# standing on, which only a map has.
	var scene = get_tree().current_scene
	var standing_at = null
	if scene != null and scene.has_method("party_position"):
		standing_at = scene.party_position()
	Campaign.enter_arena_from(scene.scene_file_path if scene != null else "", standing_at)
	Campaign.return_to_position = false
	SceneTransition.change_scene("res://scenes/level_select.tscn")


## Back to the title screen. Abandons the battle, the same way Arena Mode
## above does - and unlike quitting, which in a web build does nothing at all.
func _on_main_menu_pressed():
	_close()
	Campaign.to_main_menu()


## A window of that size, going back to one from fullscreen - see
## GameSettings.set_window_size.
func set_resolution(width: int, height: int):
	GameSettings.set_window_size(Vector2i(width, height))
	# Applying a choice closes the whole overlay and returns to the game,
	# rather than going back to the Pause panel.
	_close()


## --- Saving and loading ---

var _save_button: Button = null
var _load_button: Button = null
## The list of saves, open in place of the Pause panel, or null.
var saves_panel: PanelContainer = null


## Opens the list of saves to save into, or to load from.
func _open_saves(saving: bool):
	_close_saves()
	saves_panel = PanelContainer.new()
	saves_panel.name = "SavesPanel"
	saves_panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	saves_panel.grow_horizontal = Control.GROW_DIRECTION_BOTH
	saves_panel.grow_vertical = Control.GROW_DIRECTION_BOTH
	var list := SaveLoadPanel.new()
	saves_panel.add_child(list)
	add_child(saves_panel)
	list.open_as(saving)
	list.closed.connect(func():
		_close_saves()
		_show_panel($PausePanel, _pause_buttons))
	$PausePanel.visible = false


func _close_saves():
	if saves_panel != null:
		saves_panel.queue_free()
		saves_panel = null
