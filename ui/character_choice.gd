extends CanvasLayer
class_name CharacterChoice
## Whom the joiner's player plays, chosen as they first come into the host's
## game over a network - on a map, or into a fight under way (Net; the
## designer, 2026-10-30): a button for each of the party standing, pressed for
## theirs. The host keeps the rest, and at least one of them while there is
## anybody to keep. Done says so (chosen); choosing nobody watches for now. Over
## a network nothing waits for it - only this machine's own party stands while
## it is up (MenuPause). Later changes are asked for in the pause menu's Party
## Management.

signal chosen(keys: Array)

const INK := Color("dce8f5")
const MUTED := Color("8296a9")
const WARM := Color("e8c27a")

var _panel: PanelContainer = null
## Key -> its button, and the row they are in.
var _buttons := {}
var _row: HBoxContainer = null
var _note: Label = null
var _done_button: Button = null
var _keyboard: FocusOnDemand = null
var _gone := false


func _ready():
	name = "CharacterChoice"
	layer = 50
	process_mode = Node.PROCESS_MODE_ALWAYS
	_panel = PanelContainer.new()
	_panel.name = "Panel"
	add_child(_panel)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 12)
	_panel.add_child(column)
	var title := Label.new()
	title.name = "Title"
	title.theme_type_variation = GameFonts.HEADER
	title.text = "Choose whom you play"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 28)
	title.add_theme_color_override("font_color", INK)
	column.add_child(title)
	var hint := Label.new()
	hint.name = "Hint"
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hint.custom_minimum_size = Vector2(560, 0)
	hint.add_theme_font_size_override("font_size", 15)
	hint.add_theme_color_override("font_color", MUTED)
	hint.text = "You have joined %s's game. Pick who you play; %s keeps the rest. To change it later, ask in the pause menu's Party Management." % [
		Coop.name_of(0), Coop.name_of(0)]
	column.add_child(hint)
	var row := HBoxContainer.new()
	row.name = "Party"
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 10)
	column.add_child(row)
	_row = row
	_note = Label.new()
	_note.name = "Note"
	_note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_note.custom_minimum_size = Vector2(560, 0)
	_note.add_theme_font_size_override("font_size", 14)
	_note.add_theme_color_override("font_color", WARM)
	column.add_child(_note)
	var done := Button.new()
	done.name = "Done"
	done.text = "Done"
	done.custom_minimum_size = Vector2(220, 42)
	done.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	done.pressed.connect(_done)
	column.add_child(done)
	_done_button = done
	MenuPause.hold(self)
	_keyboard = FocusOnDemand.attach(self, done)
	_fill()
	Campaign.party_changed.connect(_fill)
	Coop.players_changed.connect(_fill)


## A button for each of the party standing, made again when somebody joins it or falls out of it while this is up: the host plays on
## meanwhile (2026-12-25: it went on offering who there was as it opened). Whoever was pressed stays so, and whoever the host has
## handed over by then is pressed too.
func _fill():
	var standing := PlayersPanel.party_now()
	if _gone or (not _buttons.is_empty() and _buttons.keys() == standing):
		return
	var pressed := picked()
	for key in _buttons:
		_row.remove_child(_buttons[key])
		_buttons[key].queue_free()
	_buttons.clear()
	for key in standing:
		var pick := Button.new()
		pick.name = key
		pick.toggle_mode = true
		pick.text = Campaign.display_name_of(key)
		pick.tooltip_text = "P1 · %s → P%d · %s" % [Coop.name_of(0), Coop.player_here() + 1, Coop.name_of(Coop.player_here())]
		pick.custom_minimum_size = Vector2(120, 40)
		pick.disabled = standing.size() < 2
		pick.set_pressed_no_signal(not pick.disabled and (pressed.has(key) or Coop.controller_of(key) == Coop.player_here()))
		pick.toggled.connect(_on_toggled.bind(key))
		_row.add_child(pick)
		_buttons[key] = pick
	_note.text = "" if standing.size() > 1 else "There is only %s in the party - %s plays them for now." % [
		Campaign.display_name_of(standing[0]) if not standing.is_empty() else "nobody", Coop.name_of(0)]
	_keyboard.remember(_buttons[standing[0]] if standing.size() > 1 else _done_button)


func _process(_delta):
	# Centred by hand: anchors resolve against nothing under a bare CanvasLayer.
	_panel.reset_size()
	_panel.position = ((_panel.get_viewport_rect().size - _panel.size) / 2.0).round()


## The keys pressed, in marching order.
func picked() -> Array:
	return _buttons.keys().filter(func(key): return _buttons[key].button_pressed)


func _on_toggled(pressed: bool, key: String):
	# The host keeps somebody.
	if pressed and picked().size() >= _buttons.size():
		_buttons[key].set_pressed_no_signal(false)
		_note.text = "%s keeps at least one of the party." % Coop.name_of(0)
		return
	_note.text = ""


func _done():
	if _gone:
		return
	_gone = true
	MenuPause.release(self)
	chosen.emit(picked())
	queue_free()


func _exit_tree():
	MenuPause.release(self)
