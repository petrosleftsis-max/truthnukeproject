class_name DialogueBalloon extends CanvasLayer
## A basic dialogue balloon for use with Dialogue Manager.


## The dialogue resource
@export var dialogue_resource: DialogueResource

## Start from a given cue when using balloon as a [Node] in a scene.
@export var start_from_cue: String = ""

## If running as a [Node] in a scene then auto start the dialogue.
@export var auto_start: bool = false

## If all other input is blocked as long as dialogue is shown.
@export var will_block_other_input: bool = true

## The action to use for advancing the dialogue
@export var next_action: StringName = &"ui_accept"

## The action to use to skip typing the dialogue. The same key that advances a
## line, so one key reads the conversation: it finishes the line being typed,
## then moves on. Escape is deliberately not this - it opens the pause menu,
## which has to be reachable in the middle of a conversation.
@export var skip_action: StringName = &"ui_accept"

## A sound player for voice lines (if they exist).
@onready var audio_stream_player: AudioStreamPlayer = %AudioStreamPlayer

## Temporary game states
var temporary_game_states: Array = []

## See if we are waiting for the player
var is_waiting_for_input: bool = false

## See if we are running a long mutation and should hide the balloon
var will_hide_balloon: bool = false

## A dictionary to store any ephemeral variables
var locals: Dictionary = {}

var _locale: String = TranslationServer.get_locale()

## The current line
var dialogue_line: DialogueLine:
	set(value):
		if value:
			dialogue_line = value
			apply_dialogue_line()
		else:
			# Over a network the joiner's copy closes too (Net).
			var net = get_node_or_null("/root/Net")
			if net != null:
				net.conversation_over(self)
			# The dialogue has finished so close the balloon
			if owner == null:
				queue_free()
			else:
				hide()
	get:
		return dialogue_line

## A cooldown timer for delaying the balloon hide when encountering a mutation.
var mutation_cooldown: Timer = Timer.new()

## The base balloon anchor
@onready var balloon: Control = %Balloon

## The label showing the name of the currently speaking character
@onready var character_label: RichTextLabel = %CharacterLabel
## The face beside the line. Hidden whenever there is no portrait to show, so
## a line with none looks exactly like the balloon did before portraits
## existed rather than leaving a gap.
@onready var portrait: TextureRect = %Portrait

## The label showing the currently spoken dialogue
@onready var dialogue_label: DialogueLabel = %DialogueLabel

## The menu of responses
@onready var responses_menu: DialogueResponsesMenu = %ResponsesMenu

## Indicator to show that player can progress dialogue.
@onready var progress: Polygon2D = %Progress

## Gets you out of a conversation you have already read. Built here rather than
## placed in the scene, so the balloon stays as close to the addon's example as
## it can and updating the addon has less to collide with.
var skip_button: Button

## True while the rest of the conversation is being walked through without
## being shown. See skip_conversation().
var _skipping := false
## The "are you sure?" a skip asks first, and its two answers. Built the first
## time it is wanted.
var _skip_ask: Control = null
var _skip_yes: Button = null
var _skip_no: Button = null


## Every balloon up on this machine (Actors.staged: a joiner's own copy of a conversation directs its screen itself).
const GROUP := &"dialogue_balloons"


func _ready() -> void:
	add_to_group(GROUP)
	balloon.hide()
	Engine.get_singleton("DialogueManager").mutated.connect(_on_mutated)
	# The speaker's name in the heading face, like every other name in the game.
	var display := GameFonts.display_font()
	if display != null:
		character_label.add_theme_font_override("normal_font", display)

	# A soft tick as a line types out, pitched for who speaks (SoundFollows.voice); not for a line with a voice of its own.
	dialogue_label.spoke.connect(func(letter: String, letter_index: int, _speed: float):
		if is_instance_valid(dialogue_line) and not dialogue_line.has_tag("voice"):
			SoundFollows.voice(dialogue_line.character, letter, letter_index))

	# If the responses menu doesn't have a next action set, use this one
	if responses_menu.next_action.is_empty():
		responses_menu.next_action = next_action

	mutation_cooldown.timeout.connect(_on_mutation_cooldown_timeout)
	add_child(mutation_cooldown)
	_build_skip_button()
	FieldGuide.transcript(balloon)

	if auto_start:
		if not is_instance_valid(dialogue_resource):
			assert(false, DMConstants.get_error_message(DMConstants.ERR_MISSING_RESOURCE_FOR_AUTOSTART))
		start()



func _process(_delta: float) -> void:
	if is_instance_valid(dialogue_line):
		progress.visible = not dialogue_label.is_typing and dialogue_line.responses.size() == 0 and not dialogue_line.has_tag("voice")
	_place_choice_note()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		# Asked whether to skip: "back" is "no".
		if is_asking_to_skip():
			get_viewport().set_input_as_handled()
			_answer_skip(false)
			return
		# A pad's B, which is only "back": skip - once it is sure.
		if not event.is_action_pressed(&"pause") and can_skip():
			get_viewport().set_input_as_handled()
			ask_to_skip(true)
			return
		# Escape is not ours. Everything else that happens on screen stops
		# while a conversation is up, but the pause menu has to be reachable
		# from inside one - a conversation is exactly where somebody wants to
		# turn the music down or leave - so this is the one key that goes past.
		return
	# Only the balloon is allowed to handle input while it's showing
	if will_block_other_input:
		get_viewport().set_input_as_handled()


func _notification(what: int) -> void:
	# The conversation over: everybody in it as they were, and the bars gone with the balloon.
	if what == NOTIFICATION_EXIT_TREE:
		_step_down()
	## Detect a change of locale and update the current dialogue line to show the new language
	if what == NOTIFICATION_TRANSLATION_CHANGED and _locale != TranslationServer.get_locale() and is_instance_valid(dialogue_label):
		_locale = TranslationServer.get_locale()
		var visible_ratio: float = dialogue_label.visible_ratio
		await dialogue_line.refresh()
		if visible_ratio < 1:
			dialogue_label.skip_typing()


## Start some dialogue
func start(with_dialogue_resource: DialogueResource = null, cue: String = "", extra_game_states: Array = []) -> void:
	temporary_game_states = [self] + extra_game_states
	is_waiting_for_input = false
	if is_instance_valid(with_dialogue_resource):
		dialogue_resource = with_dialogue_resource
	if not cue.is_empty():
		start_from_cue = cue
	dialogue_line = await dialogue_resource.get_next_dialogue_line(start_from_cue, temporary_game_states)
	show()


## Apply any changes to the balloon given a new [DialogueLine].
func apply_dialogue_line() -> void:
	# Being skipped past. Whatever this line does has already been done by the
	# time it arrives here - what is skipped is the reading of it, not the
	# doing. See skip_conversation().
	if _skipping:
		return
	mutation_cooldown.stop()

	progress.hide()
	if skip_button != null:
		skip_button.visible = true
	is_waiting_for_input = false
	balloon.focus_mode = Control.FOCUS_ALL
	if not is_asking_to_skip():
		balloon.grab_focus()

	character_label.visible = not dialogue_line.character.is_empty()
	character_label.text = tr(dialogue_line.character, "dialogue")

	var face = _portrait_for(dialogue_line)
	if face != null and face != portrait.texture:
		_bob(portrait)
	portrait.texture = face
	portrait.visible = face != null
	_step_up(dialogue_line.character)
	_show_bars(dialogue_line.tags.has(BARS_TAG))

	dialogue_label.hide()
	dialogue_label.dialogue_line = dialogue_line

	responses_menu.hide()
	responses_menu.responses = dialogue_line.responses
	show_choice_note("", false)
	# Over a network the joiner is shown the line too (Net).
	var net = get_node_or_null("/root/Net")
	if net != null:
		net.conversation_line(self)

	# Show our balloon
	balloon.show()
	will_hide_balloon = false

	dialogue_label.show()
	if not dialogue_line.text.is_empty():
		dialogue_label.type_out()
		await dialogue_label.finished_typing

	# Skipping began while this line was typing. The skip is walking the
	# conversation now, and this must not walk it as well.
	if _skipping:
		return

	FieldGuide.record_line(balloon, tr(dialogue_line.character, "dialogue"), dialogue_label.get_parsed_text())
	# Wait for next line
	if dialogue_line.has_tag("voice"):
		audio_stream_player.stream = load(dialogue_line.get_tag_value("voice"))
		audio_stream_player.play()
		await audio_stream_player.finished
		next(dialogue_line.next_id)
	elif dialogue_line.responses.size() > 0:
		balloon.focus_mode = Control.FOCUS_NONE
		if skip_button != null:
			skip_button.visible = false
		responses_menu.show()
	elif dialogue_line.time != "":
		var time: float = dialogue_line.text.length() * 0.02 if dialogue_line.time == "auto" else dialogue_line.time.to_float()
		await get_tree().create_timer(time).timeout
		next(dialogue_line.next_id)
	else:
		is_waiting_for_input = true
		balloon.focus_mode = Control.FOCUS_ALL
		if not is_asking_to_skip():
			balloon.grab_focus()


## Go to the next line
func next(next_id: String) -> void:
	# The one place every way of advancing ends up - a click, Enter, a voice
	# line finishing, a timed line running out, an answer being picked. While a
	# skip is walking the conversation it is the only thing allowed to, or two
	# walkers race each other and lines get stepped over twice.
	if _skipping:
		return
	dialogue_line = await dialogue_resource.get_next_dialogue_line(next_id, temporary_game_states)


#region Signals


func _on_mutation_cooldown_timeout() -> void:
	if will_hide_balloon:
		will_hide_balloon = false
		balloon.hide()


func _on_mutated(mutation: Dictionary) -> void:
	if not mutation.is_inline:
		is_waiting_for_input = false
		will_hide_balloon = true
		mutation_cooldown.start(0.1)


func _on_balloon_gui_input(event: InputEvent) -> void:
	# Not while the game is held. A paused Control can still be handed a click,
	# and a conversation advancing behind the pause menu is not what pressing
	# Escape asked for.
	if get_tree().paused:
		return
	# Asked whether to skip: the line waits for the answer.
	if is_asking_to_skip():
		return

	# See if we need to skip typing of the dialogue
	if dialogue_label.is_typing:
		var mouse_was_clicked: bool = event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.is_pressed()
		var skip_button_was_pressed: bool = event.is_action_pressed(skip_action)
		if mouse_was_clicked or skip_button_was_pressed:
			get_viewport().set_input_as_handled()
			dialogue_label.skip_typing()
			return

	if not is_waiting_for_input: return
	if dialogue_line.responses.size() > 0: return

	# Escape is not ours either way round: the balloon holds the keyboard while
	# a line is up, so a key reaches this before it reaches anything else, and
	# swallowing it here is what made the pause menu unreachable during a
	# conversation. See _unhandled_input.
	if event.is_action_pressed("ui_cancel"):
		return

	# When there are no response options the balloon itself is the clickable thing
	get_viewport().set_input_as_handled()

	if event is InputEventMouseButton and event.is_pressed() and event.button_index == MOUSE_BUTTON_LEFT:
		next(dialogue_line.next_id)
	elif event.is_action_pressed(next_action) and get_viewport().gui_get_focus_owner() == balloon:
		next(dialogue_line.next_id)


func _on_responses_menu_response_selected(response: DialogueResponse) -> void:
	FieldGuide.record_line(balloon, "›", response.text)
	# Over a network an answer is both players' to choose, and waits for the
	# other's (Net; the designer, 2026-10-30).
	var net = get_node_or_null("/root/Net")
	if net != null and net.chooses_together(self):
		net.chose_here(self, dialogue_line.responses.find(response))
		return
	next(response.next_id)


## --- Choosing together ---
##
## Over a network both players choose an answer (Net._settle_picks): once this
## machine's player has picked, the answers go while the other's pick is
## waited for, and a line says how it stands; picked differently, the answers
## come back with what each chose.

## The line over the answers, built the first time it is wanted.
var _choice_note: Label = null


## `text` over the answers ("" for none) - `waiting` for the other player, the
## answers put away meanwhile.
func show_choice_note(text: String, waiting: bool) -> void:
	if text == "" and _choice_note == null:
		return
	if _choice_note == null:
		_choice_note = Label.new()
		_choice_note.name = "ChoiceNote"
		_choice_note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_choice_note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		# Wrapped, a label is as wide as it is told to be: told nothing, a letter.
		_choice_note.custom_minimum_size = Vector2(720, 0)
		_choice_note.add_theme_font_size_override("font_size", 18)
		_choice_note.add_theme_color_override("font_color", Color("e8c27a"))
		_choice_note.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.9))
		_choice_note.add_theme_constant_override("outline_size", 6)
		_choice_note.mouse_filter = Control.MOUSE_FILTER_IGNORE
		balloon.add_child(_choice_note)
	_choice_note.text = text
	_choice_note.visible = text != ""
	if is_instance_valid(dialogue_line) and dialogue_line.responses.size() > 0 and not dialogue_label.is_typing:
		responses_menu.visible = not waiting


## The two picks differed: the answers again, and `text` saying what each chose.
func choose_again(text: String) -> void:
	show_choice_note(text, false)
	responses_menu.show()
	# They are set up already, and setting them up twice is an error: only the first is taken hold of again.
	if responses_menu.auto_focus_first_item:
		responses_menu.focus_first_item()


func _place_choice_note() -> void:
	if _choice_note == null or not _choice_note.visible:
		return
	var screen := balloon.size
	_choice_note.reset_size()
	var above: float = responses_menu.global_position.y - balloon.global_position.y - _choice_note.size.y - 12.0 \
		if responses_menu.visible else screen.y * 0.5 - _choice_note.size.y
	_choice_note.position = Vector2(roundf((screen.x - _choice_note.size.x) / 2.0), roundf(above))


## Over a network: the joiner's player, whose conversation this is, pressed on
## (Net) - as a click on the balloon would.
func advance_from_afar() -> void:
	if not is_instance_valid(dialogue_line) or _skipping:
		return
	if dialogue_label.is_typing:
		dialogue_label.skip_typing()
		return
	if is_waiting_for_input and dialogue_line.responses.is_empty():
		next(dialogue_line.next_id)


## ... or chose the `index`th of the answers.
func respond_from_afar(index: int) -> void:
	if not is_instance_valid(dialogue_line) or _skipping or index < 0 or index >= dialogue_line.responses.size():
		return
	var line := dialogue_line
	if dialogue_label.is_typing:
		dialogue_label.skip_typing()
		await get_tree().process_frame
	if dialogue_line != line:
		return
	var response: DialogueResponse = line.responses[index]
	if response.is_allowed:
		next(response.next_id)


#endregion

## --- Skipping ---
##
## A conversation you have read before is a conversation you should be able to
## get out of. What it does is not skippable, though - if a line adds somebody
## to the party, or sets a flag, or lines up the fight that follows, skipping
## has to leave the game in the state reading it would have. So the lines are
## still walked, one after another, exactly as pressing through them would walk
## them: get_next_dialogue_line() runs everything on the way past. Only the
## showing is dropped.


## The button in the corner.
func _build_skip_button() -> void:
	skip_button = Button.new()
	skip_button.name = "SkipButton"
	skip_button.text = "Skip  >>"
	skip_button.tooltip_text = "Skip to the end of the conversation. Everything it does still happens."
	# Never takes the keyboard. Advancing a line is "is the balloon focused",
	# so a button that grabbed focus on click would stop Enter working for the
	# rest of the conversation.
	skip_button.focus_mode = Control.FOCUS_NONE
	skip_button.anchor_left = 1.0
	skip_button.anchor_right = 1.0
	skip_button.offset_left = -136
	skip_button.offset_right = -18
	skip_button.offset_top = 18
	skip_button.offset_bottom = 54
	skip_button.pressed.connect(ask_to_skip)
	_dress(skip_button)
	# Last, so it is over the response menu's full-rect container rather than
	# under it, and gets the click.
	balloon.add_child(skip_button)


## The same dark blue the menus and the glossary are built in, so a button that
## is made here rather than placed in the scene still looks like it belongs to
## the game it sits on top of.
func _dress(button: Button) -> void:
	const INK := Color("dce8f5")
	const CARD := Color("1c2531")
	const CARD_LIT := Color("24344a")
	const CARD_EDGE := Color("2b3947")
	button.add_theme_font_size_override("font_size", 15)
	for role in ["font_color", "font_hover_color", "font_pressed_color"]:
		button.add_theme_color_override(role, INK)
	button.add_theme_color_override("font_disabled_color", INK.darkened(0.45))
	button.add_theme_stylebox_override("normal", _plate(CARD, CARD_EDGE))
	button.add_theme_stylebox_override("hover", _plate(CARD_LIT, CARD_EDGE))
	button.add_theme_stylebox_override("pressed", _plate(CARD_LIT, CARD_EDGE))
	button.add_theme_stylebox_override("disabled", _plate(CARD, CARD_EDGE))


func _plate(fill: Color, edge: Color) -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = fill
	box.border_color = edge
	box.set_border_width_all(1)
	box.set_corner_radius_all(6)
	return box


## Whether the rest of the conversation could be skipped right now: the
## button is up, and there is no question waiting to be answered.
func can_skip() -> bool:
	return not _skipping and is_inside_tree() and not get_tree().paused and is_instance_valid(dialogue_line) \
		and dialogue_line.responses.is_empty() and skip_button != null and skip_button.visible and not skip_button.disabled


## Asks before skipping - the button in the corner, or a pad's B - since a
## conversation skipped by mistake is gone. A pad has the answer under its
## D-pad and A straight away, on Skip; a mouse just clicks one, and the keys
## can take it up as they do any menu's (FocusOnDemand).
func ask_to_skip(from_pad: bool = false) -> void:
	if not can_skip() or is_asking_to_skip():
		return
	if _skip_ask == null:
		_build_skip_ask()
	_skip_ask.visible = true
	if from_pad:
		_skip_yes.grab_focus()
	else:
		var focused = get_viewport().gui_get_focus_owner()
		if focused != null:
			focused.release_focus()


func is_asking_to_skip() -> bool:
	return _skip_ask != null and _skip_ask.visible


func _answer_skip(skip: bool) -> void:
	if not is_asking_to_skip():
		return
	_skip_ask.visible = false
	var focused = get_viewport().gui_get_focus_owner()
	if focused != null and _skip_ask.is_ancestor_of(focused):
		focused.release_focus()
	if skip:
		skip_conversation()
	elif balloon.visible and balloon.focus_mode != Control.FOCUS_NONE:
		balloon.grab_focus()


func _build_skip_ask() -> void:
	var middle := CenterContainer.new()
	middle.name = "SkipAsk"
	middle.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	middle.mouse_filter = Control.MOUSE_FILTER_STOP
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", _plate(Color("19212c"), Color("4a86c8")))
	middle.add_child(panel)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 14)
	panel.add_child(column)
	var question := Label.new()
	question.text = "Skip the rest of this conversation?\nEverything it does still happens."
	question.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	question.add_theme_font_size_override("font_size", 17)
	question.add_theme_color_override("font_color", Color("dce8f5"))
	column.add_child(question)
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 12)
	column.add_child(row)
	_skip_yes = Button.new()
	_skip_yes.name = "SkipYes"
	_skip_yes.text = "Skip"
	_skip_yes.custom_minimum_size = Vector2(130, 36)
	_skip_yes.pressed.connect(_answer_skip.bind(true))
	_dress(_skip_yes)
	row.add_child(_skip_yes)
	_skip_no = Button.new()
	_skip_no.name = "SkipNo"
	_skip_no.text = "Keep reading"
	_skip_no.custom_minimum_size = Vector2(130, 36)
	_skip_no.pressed.connect(_answer_skip.bind(false))
	_dress(_skip_no)
	row.add_child(_skip_no)
	for button in [_skip_yes, _skip_no]:
		button.add_theme_stylebox_override("focus", _plate(Color("24344a"), Color("4a86c8")))
	middle.visible = false
	# Over everything else in the balloon, the button in the corner included.
	add_child(middle)
	_skip_ask = middle
	FocusOnDemand.attach(middle, _skip_yes)


## Walks the rest of the conversation without showing any of it.
##
## Stops at a question: choosing an answer for somebody is not skipping, so the
## conversation comes back to them there and carries on normally.
## Whether a conversation is being skipped through now: what a scene's commands ask, so a skipped scene does not wait on its walks,
## fades and poses (Actors "Directing a scene"; the designer's Evergrove pass, 2026-12-17).
static var skipping := false


func skip_conversation() -> void:
	if _skipping or not is_inside_tree() or get_tree().paused:
		return
	if not is_instance_valid(dialogue_line):
		return
	if dialogue_line.responses.size() > 0:
		return
	_skipping = true
	skipping = true
	skip_button.disabled = true
	dialogue_label.skip_typing()

	# A conversation that loops back on itself would otherwise be skipped for
	# ever. Far more lines than any conversation in the game has.
	var remaining := 5000
	while _skipping and is_instance_valid(dialogue_line) and remaining > 0:
		remaining -= 1
		if dialogue_line.responses.size() > 0:
			break
		var line = await dialogue_resource.get_next_dialogue_line(dialogue_line.next_id, temporary_game_states)
		# One of the lines just walked past may have closed this down - a
		# command that changes scene, for one - and there is nothing left to
		# come back to.
		if not is_inside_tree():
			skipping = false
			return
		# Assigning null is how this balloon closes itself; get_next_dialogue_line
		# has already said the conversation ended.
		dialogue_line = line
		if line == null:
			skipping = false
			return

	_skipping = false
	skipping = false
	skip_button.disabled = false
	# Whatever we stopped at has not been shown yet, so show it now.
	if is_instance_valid(dialogue_line):
		apply_dialogue_line()


## --- Portraits ---
##
## Which face shows is written in the dialogue itself, as a tag on the line:
##
##   Cyrus: I don't like this.              -> art/portraits/cyrus.png
##   Cyrus: [#worried] I really don't.      -> art/portraits/cyrus_worried.png
##   Cyrus: [#portrait=armoured] Ready.     -> art/portraits/cyrus_armoured.png
##   Cyrus: [#noportrait] ...               -> no face at all
##   Narrator: The door creaks open.        -> none, unless narrator.png exists
##
## So a portrait is chosen per line, next to the line it belongs to, rather
## than in a table somewhere else that has to be kept in step with the script.
##
## Anything with no matching file simply shows no portrait. That way the whole
## feature degrades to exactly the old balloon while the art is still being
## drawn, instead of erroring or showing a blank box.

const PORTRAIT_DIR = "res://art/portraits"

## Tags that mean something other than "this is the expression". #noportrait
## suppresses the face for a line; #portrait=x names one explicitly, for an
## expression whose name would read badly as a bare tag.
const NO_PORTRAIT_TAG = "noportrait"
const PORTRAIT_TAG = "portrait"


## --- Conversations, felt (the proposals of 2026-11-16, section 10; the designer: "do all, altho im uncertain if i'll like the
## speaker steps up", so that one has a switch) ---
##
## - **The speaker steps up**: whoever speaks is lit on the map and the others of the conversation (whoever has spoken in it) are
##   dimmed (CombatantSprite.talk_tint), and the portrait bobs as it changes to somebody else's. `speaker_steps_up` turns the
##   lighting off; the bob stays.
## - **The lines that matter**: a line tagged [#bars] brings bars in at the top and the bottom of the screen; the next line
##   without the tag takes them away.
## - Words that move need nothing here: a line's own [shake]...[/shake] and [wave]...[/wave] (the text's own effects) and
##   [speed=0.4] (the conversation's, for words that come slowly) are written into it. The camera's slow push over a long
##   exchange is the map's (ExplorationScene, TALK_ZOOM).
## Only to look at, every number PROPOSAL; headless nothing moves (UiFeel.shown).

static var speaker_steps_up := true
const SPEAKER_LIT := Color(1.14, 1.14, 1.1)
const OTHERS_DIMMED := Color(0.7, 0.7, 0.78)
const STEP_SECONDS := 0.25
const BOB := 1.07
const BARS_TAG := "bars"
const BARS_SHARE := 0.085
const BARS_SECONDS := 0.4

## Whoever has spoken in this conversation and is on the map: their figures, by instance id.
var _in_the_talk := {}
var _bars: Array = []


func _step_up(speaker: String):
	if not speaker_steps_up or not UiFeel.shown():
		return
	var actors = get_node_or_null("/root/Actors")
	var figure = actors.figure_of(speaker) if actors != null and actors.has_method("figure_of") else null
	if figure is CombatantSprite:
		_in_the_talk[figure.get_instance_id()] = figure
	for id in _in_the_talk.keys():
		var one = _in_the_talk[id]
		if not is_instance_valid(one):
			_in_the_talk.erase(id)
			continue
		_tint(one, SPEAKER_LIT if one == figure else OTHERS_DIMMED)


func _step_down():
	for one in _in_the_talk.values():
		if is_instance_valid(one) and one.is_inside_tree():
			_tint(one, Color.WHITE)
	_in_the_talk.clear()


func _tint(figure: CombatantSprite, to: Color):
	var tween := figure.create_tween()
	tween.tween_method(figure.set_talk_tint, figure.talk_tint, to, STEP_SECONDS)


## The portrait bobs: a new face coming up.
func _bob(face: Control):
	if not UiFeel.shown():
		return
	face.pivot_offset = face.size * Vector2(0.5, 1.0)
	var tween := face.create_tween()
	tween.tween_property(face, "scale", Vector2.ONE * BOB, 0.09).set_ease(Tween.EASE_OUT)
	tween.tween_property(face, "scale", Vector2.ONE, 0.16).set_ease(Tween.EASE_IN_OUT)


## The bars at the top and the bottom of the screen, in or out.
func _show_bars(on: bool):
	if _bars.is_empty():
		if not on:
			return
		for top in [true, false]:
			var bar := ColorRect.new()
			bar.name = "BarTop" if top else "BarBottom"
			bar.color = Color(0.0, 0.0, 0.02, 0.94)
			bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
			bar.set_anchors_preset(Control.PRESET_TOP_WIDE if top else Control.PRESET_BOTTOM_WIDE)
			bar.offset_top = 0.0
			bar.offset_bottom = 0.0
			add_child(bar)
			move_child(bar, 0)
			_bars.append(bar)
	var height: float = get_viewport().get_visible_rect().size.y * BARS_SHARE if on else 0.0
	for bar in _bars:
		var top: bool = bar.name == "BarTop"
		if not UiFeel.shown():
			if top:
				bar.offset_bottom = height
			else:
				bar.offset_top = -height
			continue
		var tween: Tween = bar.create_tween()
		tween.tween_property(bar, "offset_bottom" if top else "offset_top", height if top else -height, BARS_SECONDS).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)


## Whether the bars are in, for a suite.
func bars_shown() -> bool:
	return not _bars.is_empty() and (_bars[0].offset_bottom > 0.5 or _bars[0].offset_top < -0.5)


## The portrait for the line being shown, or null for none.
func _portrait_for(line) -> Texture2D:
	if line == null:
		return null
	return portrait_of(line.character, line.tags)


## The portrait of `character` saying a line tagged `tags` - also how the joiner's
## copy of a conversation finds it (ConversationMirror).
static func portrait_of(character: String, tags: Array) -> Texture2D:
	if character.is_empty() or tags.has(NO_PORTRAIT_TAG):
		return null
	var who = _file_safe(character)
	if who == "":
		return null

	# An explicit [#portrait=name] wins, then the first tag that names a file
	# that exists, then the character's plain portrait.
	var wanted: Array[String] = []
	for tag in tags:
		if String(tag).begins_with(PORTRAIT_TAG + "="):
			wanted.append("%s_%s" % [who, _file_safe(String(tag).trim_prefix(PORTRAIT_TAG + "="))])
			break
	for tag in tags:
		if String(tag).contains("="):
			continue
		wanted.append("%s_%s" % [who, _file_safe(tag)])
	wanted.append(who)

	# Each of them first as they look now (Campaign.wear_look): cyrus_angry_mended_scarf.png, then cyrus_angry.png.
	var look := Campaign.look_of(who)
	var endings := [""] if look == null else ["_" + look.resource_path.get_file().get_basename(), ""]
	for name in wanted:
		for ending in endings:
			var path = "%s/%s%s.png" % [PORTRAIT_DIR, name, ending]
			if ResourceLoader.exists(path):
				return load(path)
	return null


## A character or expression name as it appears in a filename: lowercase, and
## spaces joined up, so "Old Man" finds old_man.png. Nothing that would leave the
## folder: over a network the name comes from the other machine.
static func _file_safe(text: String) -> String:
	return text.strip_edges().to_lower().replace(" ", "_").replace("/", "").replace("\\", "").replace("..", "")
