extends VBoxContainer
class_name ComfortDials
## The comfort group of Options (Comfort): a slider each for screen shake, flashes, camera sway and rumble, and slow motion on or
## off. The same thing on the title screen and in the pause menu, as the volume sliders are.

const KEY_STEP := 0.1
const INK_DIM := Color("c2ceda")
const MUTED := Color("8296a9")

var _slow: CheckButton = null
var _card_fast: CheckButton = null


func _ready():
	add_theme_constant_override("separation", 12)
	for dial in Comfort.DIALS:
		add_child(_row(dial))
	_slow = CheckButton.new()
	_slow.name = "SlowMotion"
	_slow.text = "Slow motion"
	_slow.tooltip_text = "The world slowing for a moment at a last blow, a boss felled, a stagger"
	_slow.button_pressed = Comfort.slow_motion()
	_slow.toggled.connect(func(on: bool): Comfort.set_slow_motion(on))
	_slow.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	add_child(_slow)
	_card_fast = CheckButton.new()
	_card_fast.name = "CardGameFast"
	_card_fast.text = "Card game: fast"
	_card_fast.tooltip_text = "The card game plays its cards and blows out at twice the speed"
	_card_fast.button_pressed = Comfort.card_fast()
	_card_fast.toggled.connect(func(on: bool): Comfort.set_card_fast(on))
	_card_fast.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	add_child(_card_fast)
	# PROPOSAL shared reading and motion preferences.
	var options := HFlowContainer.new()
	options.alignment = FlowContainer.ALIGNMENT_CENTER
	add_child(options)
	for option in [["large", "Large print", FieldGuide.reading], ["contrast", "High contrast", FieldGuide.contrast], ["still", "Still menus", FieldGuide.still], ["steady", "Steady camera", FieldGuide.steady]]:
		var toggle := CheckButton.new()
		toggle.text = option[1]
		toggle.button_pressed = option[2]
		FieldGuide.inspection_prompt(toggle, "Inspect with {inspect}. Back returns to the same selection.", "tooltip_text")
		toggle.toggled.connect(func(on): FieldGuide.setting(option[0], on))
		options.add_child(toggle)
	var sample := Button.new()
	FieldGuide.inspection_prompt(sample, "Preview reading size   ·   {inspect}")
	sample.set_meta("inspection", "Alithia   ◆◇   Devotion\n\nHeal and Dread Visage share these castings.\n\nA spell can be prepared even when its Gate has been spent.")
	sample.pressed.connect(func(): FieldGuide.instance.show_page(sample, "Reading size", sample.get_meta("inspection")))
	add_child(sample)
	var reset := Button.new()
	reset.text = "Restore comfort defaults"
	reset.pressed.connect(func():
		for slider in find_children("*", "HSlider", true, false):
			slider.value = 1.0
		_slow.button_pressed = true
		_card_fast.button_pressed = false
		for option in options.get_children():
			option.button_pressed = false)
	add_child(reset)


func _row(dial: Dictionary) -> Control:
	var row := VBoxContainer.new()
	row.add_theme_constant_override("separation", 4)
	var heading := HBoxContainer.new()
	var label := Label.new()
	label.text = dial.name
	label.add_theme_font_size_override("font_size", 15)
	label.add_theme_color_override("font_color", INK_DIM)
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	heading.add_child(label)
	var readout := Label.new()
	readout.add_theme_font_size_override("font_size", 15)
	readout.add_theme_color_override("font_color", MUTED)
	heading.add_child(readout)
	row.add_child(heading)
	var slider := HSlider.new()
	slider.name = "%sSlider" % String(dial.key).capitalize()
	slider.min_value = 0.0
	slider.max_value = 1.0
	slider.step = 0.01
	slider.value = Comfort.share(dial.key)
	slider.custom_minimum_size = Vector2(0, 20)
	slider.tooltip_text = dial.tip
	readout.text = _said(slider.value)
	slider.value_changed.connect(func(level):
		Comfort.set_share(dial.key, level)
		readout.text = _said(level)
		if dial.key == Comfort.RUMBLE:
			Rumble.tap(0.5, 0.18))
	slider.gui_input.connect(func(event): _nudge(slider, event))
	row.add_child(slider)
	return row


static func _said(level: float) -> String:
	return "Off" if level <= 0.004 else "%d%%" % roundi(level * 100.0)


## Left and right move a slider a tenth at a time; up and down are the menu's own (VolumeSliders has the reasons).
func _nudge(slider: HSlider, event: InputEvent):
	var direction := 0.0
	if event.is_action_pressed("ui_right", true):
		direction = 1.0
	elif event.is_action_pressed("ui_left", true):
		direction = -1.0
	else:
		return
	slider.value = clampf(slider.value + direction * KEY_STEP, slider.min_value, slider.max_value)
	slider.accept_event()


## The sliders and the switch, in order, for a menu's keyboard loop.
func controls() -> Array:
	var found: Array = []
	for child in find_children("*", "HSlider", true, false):
		found.append(child)
	found.append(_slow)
	found.append(_card_fast)
	return found
