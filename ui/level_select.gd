extends Control
## Arena Mode: pick an encounter. Every stage is fought by its own party, whole: nothing is carried from one to the next
## (Campaign.begin_arena_stage; the designer, 2026-12-10), so there is no party to look at here and nothing to reset.
##
## To add an encounter: make a new EncounterDefinition resource (see that
## script's header) and drop it into the Encounters array on this scene's root
## node in the inspector. Nothing else needs changing - the cards, keyboard
## navigation and scene loading are all built from this list at runtime.
##
## The look is built here rather than in the scene because most of it is per
## entry: a card knows how many enemies its encounter has.


## Every encounter offered, in the order they appear on screen.
@export var encounters: Array[EncounterDefinition]
## The battle scene loaded once an encounter is picked. One scene plays them
## all; the choice is passed through Campaign.current_encounter.
@export_file("*.tscn") var battle_scene: String = "res://scenes/game.tscn"

## Fights for trying something out, offered after all the rest, in the order of their file names: the throwing trial's
## (combat/ThingsTrial.gd, docs/throwing_trial.md). Not in the public build, which leaves the folder out.
const TRIALS := "res://data/encounters/trials"

## Palette. Kept in one place so the whole menu can be re-tinted by editing
## these colours rather than hunting through the builders below.
const INK := Color("dce8f5")        ## Headings.
const MUTED := Color("8296a9")      ## Labels, descriptions, counts.
const ACCENT := Color("4a86c8")     ## Focus.
const PANEL := Color("19212c")      ## A card that cannot be picked.
const CARD := Color("1c2531")       ## A card at rest.
const CARD_LIT := Color("24344a")   ## A card under the cursor or focus.
const CARD_EDGE := Color("2b3947")

const ICON_SIZE := 18

@onready var _title: Label = $Center/VBox/Title
# Scrolled rather than stretched, so the list can grow past the screen and the
# buttons under it stay in view. The pad's place is kept in view as it moves.
@onready var _list: VBoxContainer = $Center/VBox/EncounterScroll/EncounterList
@onready var _main_menu_button: Button = $Center/VBox/MainMenuButton


func _ready():
	_title.add_theme_color_override("font_color", INK)
	_style_quiet_button(_main_menu_button)
	# Opened mid-run, this hands you back where you were - the fight, or the
	# map and the tile you were standing on. Opened from the title screen there
	# is nothing to go back to, so it stays what it was.
	if Campaign.can_leave_arena():
		_main_menu_button.text = "Return"
		_main_menu_button.pressed.connect(Campaign.leave_arena)
	else:
		_main_menu_button.pressed.connect(Campaign.to_main_menu)
	_rebuild()


## Builds the cards, afresh each time.
func _rebuild():
	for child in _list.get_children():
		_list.remove_child(child)
		child.queue_free()

	var buttons: Array = []
	# Every one, or in the public build its first few (Release.arena_stages).
	for encounter in Release.arena_stages(encounters):
		var card = _build_encounter_card(encounter)
		_list.add_child(card)
		buttons.append(card)
		if encounter.resource_path == load("res://combat/EnfinaTrial.gd").STAGE and not Release.on() and not Net.follows():
			var trial := Button.new()
			trial.name = "EnfinaTrial"
			trial.text = "Erysichthon · Enfina trial · Level 18"
			trial.pressed.connect(_trial.bind(encounter))
			_list.add_child(trial)
			buttons.append(trial)
	for encounter in _trials():
		var card = _build_encounter_card(encounter)
		card.name = "ThingsTrial%d" % buttons.size()
		_list.add_child(card)
		buttons.append(card)

	# The way out too, or the D-pad goes round the cards and never
	# reaches it - the mouse was the only way back to the menu.
	buttons.append(_main_menu_button)
	FocusLoop.link(buttons)
	# Held back rather than taken: a first card lit up under a mouse that is
	# elsewhere reads as already chosen. See FocusOnDemand.
	FocusOnDemand.attach(self, buttons[0])


func _trials() -> Array:
	if Release.on():
		return []
	return Array(ResourceLoader.list_directory(TRIALS)).filter(func(file): return file.ends_with(".tres")).map(func(file): return load(TRIALS.path_join(file)))


## Escape, or a pad's B, goes back the way the bottom button does: to the menu,
## or to wherever the run was.
func _unhandled_input(event):
	if event.is_action_pressed(&"ui_cancel"):
		get_viewport().set_input_as_handled()
		_main_menu_button.pressed.emit()


## --- Encounter cards ---
##
## Still a Button, so focus, keyboard navigation and the disabled state all
## behave exactly as before. The contents are children that ignore the mouse,
## which lets a click land on the button underneath them.
func _build_encounter_card(encounter: EncounterDefinition) -> Button:
	var card := Button.new()
	# Tall enough for a name, the enemy portraits, and two lines of description.
	card.custom_minimum_size = Vector2(0, 88)
	# The name is the button's own text rather than a label laid over it, so the
	# card still announces what it is to anything that reads buttons - and so
	# hovering, focus and the disabled tint all treat it as one thing.
	card.text = encounter.display_name
	card.alignment = HORIZONTAL_ALIGNMENT_LEFT
	card.add_theme_font_size_override("font_size", 15)
	card.add_theme_color_override("font_color", INK)
	card.add_theme_color_override("font_hover_color", INK)
	card.add_theme_color_override("font_focus_color", INK)
	card.add_theme_color_override("font_pressed_color", INK)
	card.add_theme_color_override("font_disabled_color", MUTED)
	if encounter.description != "":
		card.tooltip_text = TooltipText.wrap(encounter.description)
	var team := []
	for spawn in encounter.spawns:
		if spawn.side == 0:
			team.append(Campaign.display_name_of(spawn.combatant_key))
	card.tooltip_text += "\nArena · " + ", ".join(team) + "\nEach stage starts fresh."
	card.pressed.connect(_on_encounter_pressed.bind(encounter))
	_style_card(card)

	# The enemy portraits, top right. Anchored across the full width with the
	# row pushed to the end, which needs no grow-direction juggling.
	var icons := HBoxContainer.new()
	icons.mouse_filter = Control.MOUSE_FILTER_IGNORE
	icons.add_theme_constant_override("separation", 3)
	icons.alignment = BoxContainer.ALIGNMENT_END
	icons.anchor_right = 1.0
	icons.offset_left = 11
	icons.offset_right = -11
	icons.offset_top = 7
	icons.offset_bottom = 7 + ICON_SIZE
	for enemy_icon in _enemy_icons(encounter):
		icons.add_child(_icon(enemy_icon))
	card.add_child(icons)

	if encounter.description != "":
		var description := Label.new()
		description.text = encounter.description
		description.mouse_filter = Control.MOUSE_FILTER_IGNORE
		# Wrapped, and trimmed with an ellipsis if even two lines will not hold
		# it - a description that runs off the side of its own card reads as a
		# layout fault rather than as text. The whole of it is in the tooltip.
		description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		description.max_lines_visible = 2
		description.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		description.add_theme_font_size_override("font_size", 11)
		description.add_theme_color_override("font_color", MUTED)
		description.anchor_top = 1.0
		description.anchor_right = 1.0
		description.anchor_bottom = 1.0
		description.offset_left = 11
		description.offset_right = -11
		# Room for two lines at this size; a third is trimmed with an ellipsis and
		# the whole of it stays in the tooltip.
		description.offset_top = -40
		description.offset_bottom = -8
		card.add_child(description)
	return card


## The portrait of every enemy in the encounter, in spawn order - how many
## you are walking into, at a glance, without opening the fight.
func _enemy_icons(encounter: EncounterDefinition) -> Array:
	var found: Array = []
	for spawn in encounter.spawns:
		if spawn.side == 0:
			continue
		var definition: CombatantDefinition = CombatantDatabase.combatants.get(spawn.combatant_key)
		if definition != null and definition.portrait() != null:
			found.append(definition.portrait())
	return found


func _style_card(card: Button):
	card.add_theme_stylebox_override("normal", _card_box(CARD, CARD_EDGE))
	card.add_theme_stylebox_override("hover", _card_box(CARD_LIT, ACCENT))
	card.add_theme_stylebox_override("pressed", _card_box(CARD_LIT, ACCENT))
	card.add_theme_stylebox_override("focus", _card_box(CARD_LIT, ACCENT))
	card.add_theme_stylebox_override("disabled", _card_box(PANEL, CARD_EDGE))


func _card_box(fill: Color, edge: Color) -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = fill
	box.set_border_width_all(1)
	box.border_color = edge
	box.set_corner_radius_all(3)
	box.content_margin_left = 11
	box.content_margin_right = 11
	# The button centres its own text inside the content box, so a deep bottom
	# margin is what lifts the name clear of the description underneath it.
	box.content_margin_top = 4
	box.content_margin_bottom = 24
	return box


## The understated look of the button under the list: no fill, a hairline
## above, and the accent only when it is being pointed at. It is the way out of
## the screen rather than a thing to pick, and should not compete with the cards.
func _style_quiet_button(button: Button):
	button.add_theme_color_override("font_color", MUTED)
	button.add_theme_color_override("font_hover_color", INK)
	button.add_theme_color_override("font_focus_color", INK)
	var flat := StyleBoxFlat.new()
	flat.bg_color = Color(0, 0, 0, 0)
	flat.border_width_top = 1
	flat.border_color = CARD_EDGE
	flat.content_margin_top = 8
	flat.content_margin_bottom = 6
	button.add_theme_stylebox_override("normal", flat)
	var lit := flat.duplicate()
	lit.border_color = ACCENT
	button.add_theme_stylebox_override("hover", lit)
	button.add_theme_stylebox_override("pressed", lit)
	button.add_theme_stylebox_override("focus", lit)


## --- Small shared pieces ---


func _icon(texture: Texture2D) -> Control:
	var rect := TextureRect.new()
	rect.custom_minimum_size = Vector2(ICON_SIZE, ICON_SIZE)
	rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rect.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	rect.texture = texture
	return rect


## Arena Mode is a fight picked off a list rather than one walked into, so the
## encounter decides who is in it, and they come to it whole.
func _trial(encounter: EncounterDefinition):
	var picker = load("res://ui/technique_picker.gd").open(self, "")
	var chosen = await picker.edit(Campaign.last_trial_loadout, true)
	if chosen == null or Net.follows():
		return
	Campaign.begin_arena_stage(encounter)
	Campaign.set_wind_trial(picker.wind_enabled)
	if Campaign.choose_techniques(chosen, true):
		SceneTransition.change_scene(battle_scene)


func _on_encounter_pressed(encounter: EncounterDefinition):
	Campaign.begin_arena_stage(encounter)
	SceneTransition.change_scene(battle_scene)
