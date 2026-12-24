extends Marker2D
class_name TeachingPoint
## Designer-placed optional help. Put this under an exploration map, centred on
## a tile. No knowledge, progress or quest state is written. PROPOSAL display
## sizes, labels and replay on returning to the area. Use a short first line.

@export_multiline var hint: String = ""
@export_multiline var explanation: String = ""
## Zero means only the marked tile. Additional tiles use grid distance.
@export_range(0, 64) var radius_tiles: int = 0

var _card: PanelContainer
var _more: Button
var _close: Button
var _scene: ExplorationScene
var _inside := false
var _dismissed := false


func _ready():
	var node := get_parent()
	while node and not node is ExplorationScene:
		node = node.get_parent()
	_scene = node as ExplorationScene
	set_process(_scene != null)
	set_process_input(_scene != null)


func _available(scene: ExplorationScene) -> bool:
	return not scene.ui_hidden and not scene._blocking_interaction and not scene.party.in_a_menu \
		and not MenuPause.is_held() and not SceneTransition.is_changing() and not QuickTime.running()


func _process(_delta):
	var scene := _scene
	if scene == null or scene.party == null or scene._tile_map == null or not scene.is_ancestor_of(self) or hint.strip_edges().is_empty():
		if _card:
			_card.hide()
		return
	var distance := (scene._tile_of(scene.party_position()) - scene._tile_of(global_position)).abs()
	_inside = distance.x + distance.y <= radius_tiles and is_visible_in_tree()
	if not _inside:
		_dismissed = false
	if not _inside or _dismissed or not _available(scene):
		if _card:
			_card.hide()
		return
	if _card and _card.visible:
		return
	for other in get_tree().get_nodes_in_group(&"teaching_cards"):
		if other.is_visible_in_tree():
			return
	if not _card:
		_build()
	_card.show()


func _build():
	var hud := CanvasLayer.new()
	hud.layer = 15
	add_child(hud)
	_card = PanelContainer.new()
	hud.add_child(_card)
	_card.add_to_group(&"teaching_cards")
	_card.anchor_left = 0.25
	_card.anchor_right = 0.75
	_card.anchor_top = 0.16
	_card.anchor_bottom = 0.16
	var background := StyleBoxFlat.new()
	background.bg_color = Color("071221f7")
	background.set_content_margin_all(12)
	_card.add_theme_stylebox_override("panel", background)
	var column := VBoxContainer.new()
	_card.add_child(column)
	FieldGuide.note(column, hint, 24 if FieldGuide.reading else 18)
	var actions := HFlowContainer.new()
	column.add_child(actions)
	_more = Button.new()
	actions.add_child(_more)
	_more.text = "Read more"
	_more.visible = not explanation.strip_edges().is_empty()
	_more.pressed.connect(read_more)
	_close = Button.new()
	actions.add_child(_close)
	_close.pressed.connect(dismiss)
	Pad.changed.connect(_device)
	_device()


func _device():
	_more.text = "Read more · " + FieldGuide.inspect_key()
	_close.text = Pad.hint("Dismiss", &"ui_cancel", "Esc")


func read_more():
	if is_instance_valid(FieldGuide.instance) and _more.visible:
		FieldGuide.instance.show_page(self, "Help", hint + "\n\n" + explanation)
		_card.hide()


func dismiss():
	_dismissed = true
	_card.hide()


func _input(event):
	if not _card or not _card.is_visible_in_tree() or not event.is_pressed() or event.is_echo():
		return
	var scene := _scene
	if not scene or not scene.party or not _available(scene):
		return
	if event.is_action_pressed(&"ui_cancel"):
		dismiss()
	elif FieldGuide.is_inspect_press(event) and _more.visible:
		read_more()
	else:
		return
	get_viewport().set_input_as_handled()
