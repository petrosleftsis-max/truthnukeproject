extends Node
## Autoload. Shows point-and-click pictures (see Picture) over whatever is
## running, and handles what their hotspots do.
##
## Opened from a PictureInteractable on a map, or from a conversation:
##
##     do Pictures.open("res://pictures/<your_picture>.tscn")
##
## which holds the conversation until the pictures are closed again, the same
## way `do Actors.walk(...)` holds it until the walk is done.
##
## Pictures stack: a hotspot can open another (the drawer inside the desk), and
## Back - or Escape - returns to the one before. Backing out of the first
## closes them all. Along the bottom sit the line the last click said, the
## party's bag to use an item from (or put two together, or hold a lens over
## the picture), the journal and Back.
##
## How it all sounds, what the cursor shows and how much moves is
## res://pictures/feedback.tres (see PictureFeedback).
##
## Over a network a picture is both players' to search (Net "Pictures and
## stores", "Looking together"): each on their own screen, and what either does
## in it is the other's at once - Campaign comes back changed (campaign_changed
## -> _on_campaign_changed), a dial or a piece the other moved is laid here
## (lay_part), and on the same picture the other's pointer is drawn in their
## colour and what their clicks say shown along the top (said_there). In co-op
## on one screen it is both players' too, each with a pointer ("Two on one
## screen").

signal closed

## Just under the dialogue balloon's layer (30), so a conversation started from
## a hotspot plays over the picture rather than behind it.
const LAYER := 25
## Near enough opaque that the map's HUD does not ghost through behind the bar.
const DIM := Color(0.02, 0.03, 0.05, 0.98)
## Room kept below the picture for the bar, and above it for the title.
const BAR_ROOM := 150.0
const TITLE_ROOM := 92.0
const BALLOON_SCENE := "res://ui/dialogue_balloon.tscn"
## How far round the pointer a lens shows hidden things, on screen.
const LENS_RADIUS := 90.0
## What the bag says when two things are put together that make nothing.
const NO_COMBINATION := "Those don't go together."

## Off in tests, which want to see where a hotspot would send the party without
## the scene changing under them.
var leave_for_map := true
## Where the pointer is, when something other than the mouse says - tests, which
## have no mouse to move: where a held lens looks, and where the other machine
## is told this player points. null: wherever the mouse is.
var lens_point = null
## How long the other player's line stays up along the top, seconds.
const SAID_SECONDS := 5.0
## How long the other player's pointer stays drawn unheard from, msec.
const OTHER_FRESH_MS := 1500

var _layer: CanvasLayer = null
var _holder: Control = null
var _title: Label = null
var _progress: Label = null
var _caption: Label = null
var _hover_label: Label = null
var _badge: _Badge = null
var _lens_ring: _LensRing = null
var _bag: HBoxContainer = null
var _back: Button = null
var _journal_button: Button = null
var _stack: Array = []
var _hovered: Control = null
## The item picked from the bag to use on the next thing clicked, or "".
var _holding := ""
var _talking := false
var _players: Array = []
var _next_player := 0
## The way into the picture on top: 0 to 1, and where on screen it grows from
## (no area: it only fades in).
var _intro := 1.0
var _intro_from := Rect2()
## Over a network: holding MenuPause, so only this machine's party stands.
var _held_as_a_menu := false
## Over a network: the other player's pointer, and their line along the top.
var _other: _OtherPointer = null
var _said: Label = null
var _said_left := 0.0
## Two on one screen: the second player's pointer and where it is (on the
## screen), what it is over, what their hand holds, and the piece they carry
## with where they took hold of it.
var _second: _OtherPointer = null
var _second_at := Vector2.ZERO
var _second_over: Control = null
var _second_holding := ""
var _second_piece: PuzzlePiece = null
var _second_grab := Vector2.ZERO


func _ready():
	process_mode = Node.PROCESS_MODE_ALWAYS


## Opens `picture` - a path to a Picture scene, or the scene itself - and waits
## until the pictures are closed again. Opening one while another is showing
## stacks it on top, and returns straight away.
func open(picture) -> void:
	var first = _stack.is_empty()
	# Over a network the host plays one for the other machine's player there, on
	# their screen - whatever is open here - and a conversation's on both
	# (Net.picture_there).
	var net = get_node_or_null("/root/Net")
	var there: int = net.picture_there(picture, first) if net != null else -1
	if there >= 0 and not net.picture_shared(there):
		# Theirs alone: waited for, as one here would be.
		await net.picture_closed_there(there)
		return
	var scene: PackedScene = load(picture) if picture is String else picture
	if scene == null:
		push_warning("Pictures: there is no picture at '%s'." % [picture])
		if there >= 0:
			net.close_picture_there(there)
		return
	# Over a network a picture stops nothing: as a menu does, it stands only
	# this machine's own party.
	if first and net != null and net.with_another():
		MenuPause.hold(self)
		_held_as_a_menu = true
	show_picture(scene.instantiate())
	if not first:
		return
	if there >= 0 and net.picture_led_afar(there):
		# A conversation the other player began: theirs closing closes it here,
		# and the conversation goes on.
		await net.picture_closed_there(there)
		if is_open():
			close()
		return
	await closed
	if there >= 0:
		# This player began the conversation: closing theirs closes the other's.
		net.close_picture_there(there)


func is_open() -> bool:
	return not _stack.is_empty()


## The picture on show, or null.
func current() -> Picture:
	return _stack.back() if not _stack.is_empty() else null


## The picture the rest were opened on - the bottom of the stack - or null.
func first() -> Picture:
	return _stack.front() if not _stack.is_empty() else null


## Puts `picture` (a Picture node, not yet in the tree) on top of the stack.
func show_picture(picture: Picture):
	if _layer == null:
		_build()
	var under = current()
	if under != null:
		_let_go_of(under)
		under.visible = false
	_stack.append(picture)
	# The size it was laid out at. A picture anchored to fill the screen in the
	# editor has none until it is in a tree - it was drawn at the window's size.
	var design: Vector2 = picture.size
	if design.x <= 0.0 or design.y <= 0.0:
		design = Vector2(ProjectSettings.get_setting("display/window/size/viewport_width", 1280),
			ProjectSettings.get_setting("display/window/size/viewport_height", 720))
	picture.set_meta("design_size", design)
	picture.set_anchors_preset(Control.PRESET_TOP_LEFT)
	_holder.add_child(picture)
	picture.size = design
	picture.refresh()
	# Over a network, the dials and pieces as either player last left them here.
	var net = get_node_or_null("/root/Net")
	if net != null and net.with_another():
		var left: Dictionary = net.parts_of(picture.picture_id())
		for part_path in left:
			_lay(picture.get_node_or_null(NodePath(part_path)), picture, left[part_path])
	_title.text = picture.title
	_title.visible = picture.title != ""
	_say("")
	_begin_intro()
	_fit()
	_refresh_bag()
	_refresh_progress()


## One picture back. The last one closes the lot.
func back():
	if _stack.is_empty():
		return
	var top: Picture = _stack.pop_back()
	_let_go_of(top)
	top.queue_free()
	if _stack.is_empty():
		close()
		return
	play("back")
	var under = current()
	under.visible = true
	under.refresh()
	_title.text = under.title
	_title.visible = under.title != ""
	_say("")
	_intro_from = Rect2()
	_begin_intro()
	_refresh_progress()
	_refresh_hover()


## Nothing in `picture` is under the mouse any more - it is being covered or
## put away, and the mouse never left anything in it to say so. Without this
## the name and the sign of whatever was clicked stayed up over the next
## picture.
func _let_go_of(picture: Picture):
	for spot in picture.hotspots():
		spot._set_hovered(false)
		spot.pointed_by_other = false
	_hovered = null
	_second_over = null
	if _second_piece != null and is_instance_valid(_second_piece) and picture.is_ancestor_of(_second_piece):
		_second_drop()
	_refresh_hover()


## Closes every picture.
func close():
	for picture in _stack:
		if is_instance_valid(picture):
			picture.queue_free()
	_stack.clear()
	_hovered = null
	_holding = ""
	if _layer != null:
		_layer.queue_free()
		_layer = null
		_players.clear()
	# Gone with the layer.
	_other = null
	_said = null
	_said_left = 0.0
	_bag_drawn = ""
	_second = null
	_second_over = null
	_second_holding = ""
	_second_piece = null
	if _held_as_a_menu:
		_held_as_a_menu = false
		MenuPause.release(self)
	closed.emit()


## What the line along the bottom says right now.
func caption() -> String:
	return _caption.text if _caption != null else ""


## The item being held to use on something, or "".
func holding() -> String:
	return _holding


## Whether a lens is being held over the picture.
func lens_held() -> bool:
	return _is_lens(_holding)


## Picks up `item_key` from the bag to use on the next thing clicked; given the
## one already held, puts it back; given a second while one is held, puts the
## two together.
func hold(item_key: String):
	if _holding == item_key:
		_holding = ""
	elif _holding != "":
		var first = _holding
		_holding = ""
		_combine(first, item_key)
	else:
		_holding = item_key
		if _is_lens(item_key):
			play("lens")
	_refresh_bag()
	_refresh_hover()


func _combine(a: String, b: String):
	var made = Campaign.combine_items(a, b)
	if made == "":
		_say(NO_COMBINATION)
		play("combine_wrong")
		return
	var item: ItemDefinition = ItemDatabase.item(made)
	var said = item.combine_text if item != null and item.combine_text != "" else "Put together: %s." % _item_name(made)
	_tell(said)
	play("combine_right")
	_progressed()


func _is_lens(item_key: String) -> bool:
	var item: ItemDefinition = ItemDatabase.item(item_key) if item_key != "" else null
	return item != null and item.reveals_hidden_details


## --- What the hotspots call ---


## The mouse has moved onto `thing` - a Hotspot, a dial, a piece - or off
## everything (null).
func hover(thing: Control):
	if thing != null and thing != _hovered and _hints() != Picture.HoverHints.NONE:
		play("hover")
	_hovered = thing
	_refresh_hover()


func click(hotspot: Hotspot):
	if _talking or hotspot == null or not hotspot.visible or not hotspot.can_be_pointed_at():
		return
	if _holding != "" and not lens_held():
		_use_item_on(hotspot)
		return
	if hotspot.requires_flag != "" and not Campaign.flag(hotspot.requires_flag):
		Campaign.mark_examined(hotspot.examined_id())
		_tell(hotspot.locked_text)
		play("locked", hotspot.click_sound)
		_refresh_current()
		_progressed()
		return
	if hotspot.gives_item != "" and Campaign.room_for_one() == "":
		_say("There's no room left to carry that.")
		play("use_wrong")
		return
	# Hack-locked: hacked first, and nothing more unless it went through.
	if hotspot.hack != null and not Hacking.succeeded(hotspot.examined_id()):
		var outcome: Dictionary = await Hacking.run(hotspot.hack, hotspot.examined_id())
		if outcome.get("result", "") != "success":
			_refresh_current()
			return
	Campaign.mark_examined(hotspot.examined_id())
	play(hotspot.verb_name(), hotspot.click_sound)
	hotspot.play_click_animation()
	_tell(hotspot.examine_text)
	if hotspot.gives_item != "":
		Campaign.give_item(Campaign.room_for_one(), hotspot.gives_item)
		_refresh_bag()
	if hotspot.gives_clue != "":
		_remember(hotspot, hotspot.gives_clue)
		Campaign.learn_clue(hotspot.gives_clue)
	if hotspot.sets_flag != "":
		Campaign.set_flag(hotspot.sets_flag)
	if hotspot.dialogue != null:
		_talk(hotspot.dialogue, hotspot.dialogue_title)
	# What it changed goes to the other player before anything leaves the picture.
	_progressed()
	if hotspot.opens_picture != "":
		_intro_from = hotspot.get_global_rect()
		open(hotspot.opens_picture)
	elif hotspot.goes_to_map != "":
		_go_to_map(hotspot.goes_to_map, hotspot.arrives_at)
	_refresh_current()


func _use_item_on(hotspot: Hotspot):
	var item_key = _holding
	_holding = ""
	if hotspot.takes_item == "" or hotspot.takes_item != item_key:
		_tell(hotspot.wrong_item_text)
		play("use_wrong")
		_refresh_bag()
		_refresh_hover()
		return
	Campaign.mark_examined(hotspot.examined_id())
	if hotspot.item_is_used_up:
		for key in Campaign.living_party():
			if Campaign.take_item(key, item_key):
				break
	if hotspot.item_sets_flag != "":
		Campaign.set_flag(hotspot.item_sets_flag)
	_tell(hotspot.item_text)
	play("use_right")
	if hotspot.dialogue != null and hotspot.item_dialogue_title != "":
		_talk(hotspot.dialogue, hotspot.item_dialogue_title)
	_refresh_bag()
	_refresh_current()
	_progressed()


## A Puzzle reports it is solved (Puzzle.check). It has set its own flag.
func puzzle_solved(puzzle: Puzzle):
	Campaign.mark_examined(puzzle.examined_id())
	if _hovered != null and is_instance_valid(_hovered) and puzzle.is_ancestor_of(_hovered):
		hover(null)
	play("solved")
	nudge(puzzle, 1.05)
	if puzzle.solved_text != "":
		_tell(puzzle.solved_text)
	if puzzle.gives_item != "":
		var who = Campaign.room_for_one()
		if who != "":
			Campaign.give_item(who, puzzle.gives_item)
		_refresh_bag()
	if puzzle.gives_clue != "":
		_remember(puzzle, puzzle.gives_clue)
		Campaign.learn_clue(puzzle.gives_clue)
	_refresh_current()
	_progressed()


## A quick swell and settle on `thing` - a dial turned, a piece snapped in, a
## puzzle solved. Nothing when animation is off.
func nudge(thing: Control, by: float = 1.08):
	if thing == null or not PictureFeedback.current().animate or not thing.is_inside_tree():
		return
	thing.pivot_offset = thing.size / 2.0
	var swell := thing.create_tween()
	swell.tween_property(thing, "scale", Vector2(by, by), 0.07)
	swell.tween_property(thing, "scale", Vector2.ONE, 0.12)


func _talk(dialogue: Resource, title: String):
	var manager = get_node_or_null("/root/DialogueManager")
	if manager == null:
		push_warning("Pictures: there is no DialogueManager to play '%s' through." % title)
		return
	_talking = true
	manager.dialogue_ended.connect(_on_talk_ended, CONNECT_ONE_SHOT)
	manager.show_dialogue_balloon_scene(BALLOON_SCENE, dialogue, title if title != "" else "start")


func _on_talk_ended(_resource = null):
	_talking = false
	_refresh_bag()
	_refresh_current()
	_progressed()


## Leaves the pictures for a map: the party arrives at `entry` (or the map's
## first entry point).
func _go_to_map(map_path: String, entry: String):
	Campaign.travel_to_map(map_path, entry)
	close()
	if leave_for_map:
		SceneTransition.change_scene("res://scenes/exploration.tscn")


func _refresh_current():
	var picture = current()
	if picture != null:
		picture.refresh()
	_refresh_progress()
	_refresh_hover()


func _say(text: String):
	if _caption != null:
		_caption.text = text
		_caption.visible = text != ""


## --- Over a network ---


## Says `text` along the bottom - what a click came to - and on the other
## player's copy of the same picture too (Net.said_in_picture).
func _tell(text: String):
	_say(text)
	var net = get_node_or_null("/root/Net")
	if net != null and text != "":
		net.said_in_picture(text)


## Something was done here that may have changed Campaign: over a network, to
## the other machine at once (Net.picture_progressed).
func _progressed():
	var net = get_node_or_null("/root/Net")
	if net != null and net.with_another():
		net.picture_progressed()


## Campaign changed on the other machine (Net.campaign_changed) - what the other
## player found, took or used: everything on show worked out again.
func _on_campaign_changed():
	if _layer == null or _stack.is_empty():
		return
	# The item in hand used up there is not in hand here any more.
	if _holding != "" and not _carried(_holding):
		_holding = ""
	# The bag drawn again only when what is in it changed, so a button the
	# mouse is on stays under it.
	var bag := var_to_str([Campaign.living_party().map(func(key): return Campaign.inventory_of(key)), _holding])
	if bag != _bag_drawn:
		_bag_drawn = bag
		_refresh_bag()
	_refresh_current()


## What the bag held when Campaign last came back changed.
var _bag_drawn := ""


func _carried(item_key: String) -> bool:
	for key in Campaign.living_party():
		if Campaign.inventory_of(key).has(item_key):
			return true
	return false


## What the other player's click said in the picture at `path` (Net): along the
## top, in their colour, while this machine shows the same picture.
func said_there(player: int, path: String, text: String):
	var picture = current()
	if not is_instance_valid(_said) or picture == null or picture.picture_id() != path:
		return
	_said.text = "%s: %s" % [Coop.name_of(player), text]
	_said.add_theme_color_override("font_color", Coop.colour_of(player).lightened(0.4))
	_said.get_parent().visible = true
	_said_left = SAID_SECONDS


## What was done here was done first by the other player, and is undone (Net).
func got_there_first(text: String):
	_say(text)
	play("use_wrong")


## Where the pointer is on the picture on show, from 0 to 1 across and down -
## what the other machine is told - or (-1, -1) when it is off it.
func pointer_in_picture() -> Vector2:
	var picture = current()
	if picture == null or not picture.is_inside_tree():
		return Vector2(-1, -1)
	var at: Vector2 = lens_point if lens_point != null else Pad.screen_point()
	var design: Vector2 = picture.get_meta("design_size", picture.size)
	var share: Vector2 = (picture.get_global_transform().affine_inverse() * at) / design
	if share.x < 0.0 or share.y < 0.0 or share.x > 1.0 or share.y > 1.0:
		return Vector2(-1, -1)
	return share


## A dial turned or a piece put down here (PuzzleDial, PuzzlePiece): over a
## network the other machine is told, to lay it on its own copy (Net).
func part_moved(part: Control):
	var net = get_node_or_null("/root/Net")
	var picture := _picture_of(part)
	if net == null or picture == null or not net.with_another():
		return
	var state := {}
	if part is PuzzleDial:
		state = {"value": part.value()}
	elif part is PuzzlePiece:
		state = {"at": part.position, "slot": String(picture.get_path_to(part.sits_in)) if part.sits_in != null else ""}
	var puzzle: Puzzle = part.puzzle()
	net.part_moved(picture.picture_id(), String(picture.get_path_to(part)), state, puzzle != null and puzzle.is_solved())


## The other player turned a dial or put a piece down in the picture at `path`
## (Net): laid on every copy of it here. Where that leaves the puzzle right, it
## was solved where it was finished (`completes`) - its flag and what it gives
## come from there - and here it only settles; with neither machine having
## finished it alone, the host solves it.
func lay_part(path: String, part_path: String, state: Dictionary, completes: bool):
	var net = get_node_or_null("/root/Net")
	for picture in _stack.duplicate():
		if not is_instance_valid(picture) or picture.picture_id() != path:
			continue
		var part = picture.get_node_or_null(NodePath(part_path))
		if not _lay(part, picture, state):
			continue
		nudge(part)
		var puzzle: Puzzle = part.puzzle()
		if puzzle != null and not puzzle.is_solved() and puzzle.all_right():
			if completes or net == null or not net.is_host():
				puzzle.settle()
			else:
				puzzle.check()
	_refresh_current()


## Lays `state` (part_moved's) on `part` in `picture` - nothing for a puzzle
## already solved. Whether it was a part to lay it on.
func _lay(part, picture: Picture, state: Dictionary) -> bool:
	if not (part is PuzzleDial or part is PuzzlePiece) or (part.puzzle() != null and part.puzzle().is_solved()):
		return false
	if part is PuzzleDial and state.get("value") is String:
		part.show_value(state.value)
		return true
	if part is PuzzlePiece and state.get("at") is Vector2 and state.get("slot") is String:
		var slot = picture.get_node_or_null(NodePath(state.slot)) if state.slot != "" else null
		if slot is PuzzleSlot:
			part.place_in(slot, false)
		else:
			part.position = state.at
			part.sits_in = null
		return true
	return false


## The Picture `node` is in, or null.
func _picture_of(node: Node) -> Picture:
	var at = node
	while at != null and not (at is Picture):
		at = at.get_parent()
	return at


## --- Two on one screen ---
##
## In co-op on one screen a picture is both players' as well (the designer,
## 2026-10-31: as over a network): whoever opened it, or began the conversation
## that did, both act in it (Coop.lets_through asks shared_here). The keyboard
## and mouse player - with two pads, the first player - has the pointer as ever
## (first_pointer); the other has one of their own in their colour, their name
## and what it is over beside it, moved by either stick of their pad: A looks,
## takes, turns a dial on or presses a button along the bottom, picks a piece up
## and puts it down where A is let go; LB and RB turn a dial back and on; B puts
## down what their hand holds, or goes back. Each has a hand of their own for
## what they pick from the bag (_second_holding); a lens in theirs looks round
## their pointer.


## Whether the picture up is both players' on this one screen: two players
## here and no network, with nothing over it that is one player's - a
## conversation from a hotspot, a hack, a menu.
func shared_here() -> bool:
	if not is_open() or _talking or Coop.networked or Coop.local_players().size() < 2:
		return false
	return not Hacking.running() and not MenuPause.is_held()


## The player whose pointer is the mouse's (or a pad's, through Pad): the one on
## the keyboard - or, both on pads, the first.
func first_pointer() -> int:
	var here := Coop.local_players()
	for id in here:
		if Coop.device_of_player(id) == Coop.KEYBOARD:
			return id
	return here[0] if not here.is_empty() else 0


## The other player here, on a pad, with a pointer of their own - or -1.
func second_pointer() -> int:
	if not shared_here():
		return -1
	var first := first_pointer()
	for id in Coop.local_players():
		if id != first and Coop.device_of_player(id) >= 0:
			return id
	return -1


## Where the second player's pointer is, on the screen.
func second_at() -> Vector2:
	return _second_at


## Puts the second player's pointer at `at` (on the screen) - for tests, as
## lens_point stands in for the mouse.
func point_second(at: Vector2):
	_second_at = at
	if second_pointer() >= 0 and _second != null and is_instance_valid(_second):
		_second.visible = true
	_hover_second()


## What the second player's hand holds, or "".
func second_holding() -> String:
	return _second_holding


func _move_second(delta: float):
	var id := second_pointer()
	if id < 0 or _second == null or not is_instance_valid(_second):
		if _second != null and is_instance_valid(_second) and _second.visible:
			_second.visible = false
			_set_second_over(null)
		return
	if not _second.visible:
		# Up for the first time: in the middle of the picture.
		_second.visible = true
		var picture := current()
		var design: Vector2 = picture.get_meta("design_size", picture.size) if picture != null else Vector2.ZERO
		_second_at = picture.get_global_transform() * (design / 2.0) if picture != null else _holder.get_viewport_rect().size / 2.0
	var device := Coop.device_of_player(id)
	var push := (Coop.device_vector(device, &"pointer_left", &"pointer_right", &"pointer_up", &"pointer_down")
		+ Coop.device_vector(device, &"look_left", &"look_right", &"look_up", &"look_down")).limit_length(1.0)
	if push != Vector2.ZERO:
		var speed := Pad.SPEED * pow(minf(push.length(), 1.0), Pad.CURVE)
		if _second_over != null:
			speed *= Pad.SLOW_OVER
		var screen: Vector2 = _holder.get_viewport_rect().size
		_second_at = (_second_at + push.normalized() * speed * delta).clamp(Vector2.ZERO, screen - Vector2.ONE)
	if _second_piece != null and is_instance_valid(_second_piece):
		_second_piece.position = _in_parent_of(_second_piece, _second_at) - _second_grab
		_second_piece._keep_inside()
	_hover_second()


## What the second player's pointer is over now, and what it says beside it.
func _hover_second():
	var id := second_pointer()
	if id < 0 or _second == null or not is_instance_valid(_second):
		return
	var over: Control = _thing_at(_second_at) if _second_piece == null else _second_piece
	_set_second_over(over)
	_second.position = _second_at
	_second.colour = Coop.colour_of(id)
	var line := Coop.name_of(id)
	var said := ""
	if _second_holding != "" and not _is_lens(_second_holding):
		said = "Use %s on %s" % [_item_name(_second_holding), _name_of_thing(over)] if over is Hotspot \
			else "%s in hand" % _item_name(_second_holding)
	elif over != null and _hints() == Picture.HoverHints.OUTLINE_AND_NAME:
		said = _name_of_thing(over) + ("  (seen)" if over is Hotspot and over.was_examined() else "")
	_second.label = line + (": " + said if said != "" else "")
	_second.queue_redraw()


func _set_second_over(over: Control):
	if over == _second_over:
		return
	if _second_over is Hotspot and is_instance_valid(_second_over):
		_second_over.pointed_by_other = false
	_second_over = over
	if over is Hotspot:
		over.pointed_by_other = true
	if over != null and _hints() != Picture.HoverHints.NONE:
		play("hover")


func _name_of_thing(thing: Control) -> String:
	if thing == null:
		return ""
	if thing is Button:
		return thing.text
	var called: String = thing.get("display_name") if thing.get("display_name") != null else ""
	return called if called != "" else String(thing.name)


## What a pointer at `at` (on the screen) is over: a button along the bottom, or
## the topmost piece, dial or hotspot it can find in the picture on show - or null.
func _thing_at(at: Vector2) -> Control:
	var buttons: Array = [_back, _journal_button] + (_bag.get_children() if _bag != null else [])
	for button in buttons:
		if is_instance_valid(button) and button.is_visible_in_tree() and button.get_global_rect().has_point(at):
			return button
	var picture := current()
	if picture == null:
		return null
	var found: Control = null
	for node in picture.find_children("*", "Control", true, false):
		if not (node is PuzzlePiece or node is PuzzleDial or (node is Hotspot and node.can_be_pointed_at())):
			continue
		if node.is_visible_in_tree() and node.get_global_rect().has_point(at):
			# Later in the tree is drawn over what came before.
			found = node
	return found


## The second player's pad, while there is one with a pointer here: true when
## `event` was theirs - done here, and for nothing else.
func _second_input(event: InputEvent) -> bool:
	var id := second_pointer()
	if id < 0 or not (event is InputEventJoypadButton or event is InputEventJoypadMotion):
		return false
	if event.device != Coop.device_of_player(id):
		return false
	if event.is_action(&"pointer_click") or event.is_action(&"interact"):
		if event.is_pressed() and not event.is_echo():
			_second_press(id)
		elif not event.is_pressed() and _second_piece != null:
			_second_drop()
	elif Pad.went_down(event, &"menus_previous") or Pad.went_down(event, &"menus_next"):
		var dial := _thing_at(_second_at)
		if dial is PuzzleDial:
			dial.turn(-1 if event.is_action(&"menus_previous") else 1)
	elif event.is_action_pressed(&"ui_cancel"):
		if _second_holding != "":
			_as_second(id, hold.bind(_second_holding))
		else:
			back()
	return true


## A at the second player's pointer.
func _second_press(id: int):
	var over := _thing_at(_second_at)
	if over is PuzzlePiece:
		var owner_puzzle: Puzzle = over.puzzle()
		if over.is_dragging() or (owner_puzzle != null and owner_puzzle.is_solved()):
			return
		_second_piece = over
		_second_grab = _in_parent_of(over, _second_at) - over.position
		over.sits_in = null
		over.move_to_front()
		play("pick_up")
	elif over is PuzzleDial:
		over.turn(1)
	elif over is Hotspot:
		_as_second(id, click.bind(over))
	elif over == _back:
		back()
	elif over == _journal_button:
		_open_journal()
	elif over is Button:
		_as_second(id, hold.bind(String(over.name)))
	elif _second_holding != "":
		# Nothing there: what their hand holds goes down.
		_as_second(id, hold.bind(_second_holding))
	_hover_second()


## Puts down the piece the second player carries, where their pointer is.
func _second_drop():
	var piece := _second_piece
	_second_piece = null
	if piece != null and is_instance_valid(piece):
		piece.drop_at(_in_parent_of(piece, _second_at) - _second_grab + piece.size / 2.0)


## `call` done with the second player's hand and as them - so a conversation a
## hotspot starts is theirs to choose in (Coop.acting).
func _as_second(id: int, call: Callable):
	var mine := _holding
	_holding = _second_holding
	var acting := Coop.acting
	Coop.acting = id
	call.call()
	Coop.acting = acting
	_second_holding = _holding
	_holding = mine
	_refresh_bag()
	_refresh_hover()


## `at` (on the screen) in the terms of `node`'s parent, as PuzzlePiece reads
## the mouse.
func _in_parent_of(node: Control, at: Vector2) -> Vector2:
	var parent := node.get_parent() as CanvasItem
	return parent.get_global_transform_with_canvas().affine_inverse() * at


## --- Sound ---


## Plays the sound for `event` (a PictureFeedback slot: "look", "take",
## "solved"...) - or `instead`, when something has a sound of its own. The
## journal plays through here too.
func play(event: String, instead: AudioStream = null):
	var stream: AudioStream = instead if instead != null else PictureFeedback.current().sound(event)
	if stream == null:
		return
	if _players.is_empty() or not is_instance_valid(_players[0]):
		_players.clear()
		for i in 4:
			var player := AudioStreamPlayer.new()
			player.name = "Sound%d" % i
			if AudioServer.get_bus_index("SFX") >= 0:
				player.bus = "SFX"
			add_child(player)
			_players.append(player)
	var player: AudioStreamPlayer = _players[_next_player]
	_next_player = (_next_player + 1) % _players.size()
	player.stream = stream
	player.play()


## --- The viewer ---


func _build():
	_layer = CanvasLayer.new()
	_layer.name = "Pictures"
	_layer.layer = LAYER
	add_child(_layer)
	var dim := ColorRect.new()
	dim.color = DIM
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	# Nothing behind the pictures can be clicked while they are up.
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	dim.gui_input.connect(_on_background_input)
	_layer.add_child(dim)
	_holder = Control.new()
	_holder.set_anchors_preset(Control.PRESET_FULL_RECT)
	_holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_layer.add_child(_holder)
	_title = Label.new()
	_title.theme_type_variation = GameFonts.HEADER
	_title.add_theme_font_size_override("font_size", 34)
	_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_title.set_anchors_preset(Control.PRESET_TOP_WIDE)
	_title.offset_top = 10
	_layer.add_child(_title)
	_progress = Label.new()
	_progress.name = "Progress"
	_progress.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_progress.set_anchors_preset(Control.PRESET_TOP_WIDE)
	_progress.offset_top = 56
	_progress.add_theme_font_size_override("font_size", 18)
	_progress.add_theme_color_override("font_color", Color(0.78, 0.74, 0.62))
	_progress.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_layer.add_child(_progress)
	var bar := PanelContainer.new()
	bar.name = "Bar"
	bar.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	bar.offset_top = -BAR_ROOM + 20
	bar.offset_bottom = -16
	bar.offset_left = 120
	bar.offset_right = -120
	_layer.add_child(bar)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 8)
	bar.add_child(column)
	_caption = Label.new()
	_caption.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_caption.add_theme_font_size_override("font_size", 22)
	column.add_child(_caption)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	column.add_child(row)
	_bag = HBoxContainer.new()
	_bag.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_bag.add_theme_constant_override("separation", 6)
	row.add_child(_bag)
	_journal_button = Button.new()
	_journal_button.name = "Journal"
	_journal_button.focus_mode = Control.FOCUS_NONE
	_journal_button.pressed.connect(_open_journal)
	row.add_child(_journal_button)
	_back = Button.new()
	_back.focus_mode = Control.FOCUS_NONE
	_back.pressed.connect(back)
	row.add_child(_back)
	_name_keys()
	if not Pad.changed.is_connected(_name_keys):
		Pad.changed.connect(_name_keys)
	_lens_ring = _LensRing.new()
	_lens_ring.name = "Lens"
	_lens_ring.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_lens_ring.visible = false
	_layer.add_child(_lens_ring)
	_badge = _Badge.new()
	_badge.name = "Badge"
	_badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_badge.size = Vector2(34, 34)
	_badge.visible = false
	_layer.add_child(_badge)
	var hover_panel := PanelContainer.new()
	hover_panel.name = "HoverName"
	hover_panel.theme_type_variation = &"TooltipPanel"
	hover_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hover_panel.visible = false
	_hover_label = Label.new()
	_hover_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hover_panel.add_child(_hover_label)
	_layer.add_child(hover_panel)
	# Over a network: the other player's pointer, and what their clicks say.
	_other = _OtherPointer.new()
	_other.name = "OtherPointer"
	_other.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_other.visible = false
	_layer.add_child(_other)
	# Two on one screen: the second player's.
	_second = _OtherPointer.new()
	_second.name = "SecondPointer"
	_second.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_second.visible = false
	_layer.add_child(_second)
	var said_panel := PanelContainer.new()
	said_panel.name = "OtherSaid"
	said_panel.theme_type_variation = &"TooltipPanel"
	said_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	said_panel.set_anchors_preset(Control.PRESET_CENTER_TOP)
	said_panel.grow_horizontal = Control.GROW_DIRECTION_BOTH
	said_panel.offset_top = 84
	said_panel.visible = false
	_said = Label.new()
	_said.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_said.custom_minimum_size = Vector2(420, 0)
	_said.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_said.add_theme_font_size_override("font_size", 18)
	said_panel.add_child(_said)
	_layer.add_child(said_panel)
	var net = get_node_or_null("/root/Net")
	if net != null and not net.campaign_changed.is_connected(_on_campaign_changed):
		net.campaign_changed.connect(_on_campaign_changed)


## What to press for the journal and for Back, on their buttons - the keys, or
## a pad's buttons.
func _name_keys():
	if _journal_button == null or not is_instance_valid(_journal_button):
		return
	_journal_button.text = Pad.hint("Journal", [&"journal", &"menus"])
	_back.text = Pad.hint("Back", &"ui_cancel")


func _open_journal():
	var journal = get_node_or_null("/root/Journal")
	if journal != null:
		journal.open()


## Starts the way into the picture now on top: grown out of `_intro_from` when
## a hotspot opened it, faded in otherwise.
func _begin_intro():
	var feedback := PictureFeedback.current()
	var seconds = feedback.zoom_seconds if _intro_from.has_area() else feedback.fade_seconds
	_intro = 0.0 if feedback.animate and seconds > 0.0 else 1.0
	if _intro >= 1.0:
		_intro_from = Rect2()


## Scales the picture on show to fit above the bar, keeping its shape - part
## of the way there while it is still coming in.
func _fit():
	var picture = current()
	if picture == null or _layer == null:
		return
	var screen = _holder.get_viewport_rect().size
	# Below the title, when there is one, so it is never written over the art.
	var top = TITLE_ROOM if _title.visible else 0.0
	var room = Vector2(screen.x, screen.y - BAR_ROOM - top)
	var picture_size: Vector2 = picture.get_meta("design_size", room)
	var fit = minf(room.x / picture_size.x, room.y / picture_size.y)
	var target_position: Vector2 = ((room - picture_size * fit) / 2.0 + Vector2(0, top)).floor()
	if _intro >= 1.0:
		picture.scale = Vector2(fit, fit)
		picture.position = target_position
		picture.modulate.a = 1.0
		return
	var eased := ease(_intro, 0.4)
	if _intro_from.has_area():
		var from_scale = minf(_intro_from.size.x / picture_size.x, _intro_from.size.y / picture_size.y)
		var from_position = _intro_from.get_center() - picture_size * from_scale / 2.0
		var now_scale = lerpf(from_scale, fit, eased)
		picture.scale = Vector2(now_scale, now_scale)
		picture.position = from_position.lerp(target_position, eased)
	else:
		picture.scale = Vector2(fit, fit)
		picture.position = target_position
	picture.modulate.a = lerpf(0.0, 1.0, eased)


func _process(delta):
	if _layer == null:
		return
	if _intro < 1.0:
		var feedback := PictureFeedback.current()
		var seconds = feedback.zoom_seconds if _intro_from.has_area() else feedback.fade_seconds
		_intro = minf(_intro + delta / maxf(seconds, 0.001), 1.0)
		if _intro >= 1.0:
			_intro_from = Rect2()
	_fit()
	var mouse := Pad.screen_point()
	var screen = _holder.get_viewport_rect().size
	_move_second(delta)
	_update_lens(mouse)
	_show_the_other(delta)
	_badge.position = mouse + Vector2(14, 14)
	var panel: Control = _hover_label.get_parent()
	if panel.visible:
		panel.reset_size()
		var beside = 52.0 if _badge.visible else 22.0
		panel.position = (mouse + Vector2(beside, 18)).clamp(Vector2.ZERO, screen - panel.size)


## The lens, while one is held: drawn round the pointer, lighting up the hidden
## hotspots it covers and drawing the hidden layers just inside it.
func _update_lens(mouse: Vector2):
	var picture = current()
	var on = lens_held() and picture != null
	var at: Vector2 = lens_point if lens_point != null else Pad.screen_point()
	# Two on one screen, the second player's hand holding it: round theirs.
	if not on and picture != null and _is_lens(_second_holding) and second_pointer() >= 0:
		on = true
		at = _second_at
		mouse = _second_at
	_lens_ring.visible = on
	if on:
		_lens_ring.position = mouse - Vector2(LENS_RADIUS, LENS_RADIUS)
		_lens_ring.size = Vector2(LENS_RADIUS, LENS_RADIUS) * 2.0
	if picture == null:
		return
	for spot in picture.hotspots():
		if spot.hidden_detail:
			spot.lens_lit = on and _rect_within(spot.get_global_rect(), at, LENS_RADIUS * 0.8)
	for layer in picture.find_children("*", "PictureLayer", true, false):
		if layer.hidden_detail:
			layer.set_lens(at, LENS_RADIUS if on else 0.0)


## Over a network: the other player's pointer, drawn where they point while
## they look at the same picture, and their last line until it has been up
## SAID_SECONDS.
func _show_the_other(delta: float):
	var net = get_node_or_null("/root/Net")
	var picture = current()
	var there: Dictionary = net.looking_there if net != null and net.with_another() else {}
	var on: bool = picture != null and not there.is_empty() and there.path == picture.picture_id() \
		and Time.get_ticks_msec() - there.msec < OTHER_FRESH_MS and there.at.x >= 0.0
	_other.visible = on
	if on:
		var design: Vector2 = picture.get_meta("design_size", picture.size)
		_other.position = picture.get_global_transform() * (there.at * design)
		_other.colour = Coop.colour_of(there.player)
		_other.label = Coop.name_of(there.player)
		_other.queue_redraw()
	if _said_left > 0.0:
		_said_left -= delta
		if _said_left <= 0.0:
			_said.get_parent().visible = false


## What the other player's pointer shows of them on screen, while it is drawn
## (null when it is not): where, and whose.
func other_pointer():
	return {"at": _other.position, "name": _other.label} if is_instance_valid(_other) and _other.visible else null


## The other player's line along the top, while it is up - or "".
func other_said() -> String:
	return _said.text if is_instance_valid(_said) and _said.get_parent().visible else ""


## Whether any of `box` lies within `radius` of `point`.
func _rect_within(box: Rect2, point: Vector2, radius: float) -> bool:
	var nearest = point.clamp(box.position, box.end)
	return nearest.distance_to(point) <= radius


func _hints() -> int:
	var picture = current()
	return picture.hover_hints if picture != null else Picture.HoverHints.OUTLINE_AND_NAME


## What clicking `thing` would do, as the cursor shows it.
func _verb_of(thing: Control) -> String:
	if thing is Hotspot and _holding != "" and not lens_held():
		return "use"
	if thing.has_method("verb_name"):
		return thing.verb_name()
	return "look"


func _refresh_hover():
	if _hover_label == null:
		return
	var panel: Control = _hover_label.get_parent()
	var quiet = _hints() == Picture.HoverHints.NONE
	var holding_tool = _holding != "" and not lens_held()
	if _hovered == null or not is_instance_valid(_hovered):
		panel.visible = holding_tool
		_hover_label.text = "Use %s on..." % _item_name(_holding) if holding_tool else ""
		_badge.verb = ""
		_badge.visible = false
		return
	var what: String = _hovered.display_name if _hovered.display_name != "" else String(_hovered.name)
	if quiet:
		# A picture meant to be searched gives nothing away: not the name, not
		# what a click would do - only what the item in hand is for.
		panel.visible = holding_tool
		_hover_label.text = "Use %s on..." % _item_name(_holding) if holding_tool else ""
		_badge.visible = false
		return
	if holding_tool:
		_hover_label.text = "Use %s on %s" % [_item_name(_holding), what]
	else:
		var seen = _hovered is Hotspot and _hovered.was_examined()
		_hover_label.text = what + ("  (seen)" if seen else "")
	panel.visible = true
	_badge.verb = _verb_of(_hovered)
	_badge.texture = PictureFeedback.current().cursor(_badge.verb)
	_badge.visible = true
	_badge.queue_redraw()


## "Noticed 3 of 7" under the title.
func _refresh_progress():
	if _progress == null:
		return
	var picture = current()
	if picture == null or not picture.show_progress:
		_progress.visible = false
		return
	var counted: Vector2i = picture.progress()
	_progress.visible = counted.y > 0
	_progress.text = "Noticed %d of %d" % [counted.x, counted.y]
	_progress.offset_top = 56 if _title.visible else 10


## What the progress line under the title says right now.
func progress_text() -> String:
	return _progress.text if _progress != null and _progress.visible else ""


## The party's bag along the bottom: one button per kind of item carried, the
## one being held pressed in.
func _refresh_bag():
	if _bag == null:
		return
	for child in _bag.get_children():
		_bag.remove_child(child)
		child.queue_free()
	var counts := {}
	var order := []
	for key in Campaign.living_party():
		for item_key in Campaign.inventory_of(key):
			if item_key == "":
				continue
			if not counts.has(item_key):
				order.append(item_key)
			counts[item_key] = counts.get(item_key, 0) + 1
	for item_key in order:
		var item: ItemDefinition = ItemDatabase.item(item_key)
		if item == null:
			continue
		var button := Button.new()
		button.name = item_key
		button.toggle_mode = true
		button.focus_mode = Control.FOCUS_NONE
		button.button_pressed = item_key == _holding
		button.icon = item.icon
		button.expand_icon = false
		button.add_theme_constant_override("icon_max_width", 40)
		button.text = "%s%s" % [item.name, " x%d" % counts[item_key] if counts[item_key] > 1 else ""]
		# Two on one screen: in the second player's hand, in their colour.
		var second := second_pointer()
		if second >= 0 and item_key == _second_holding:
			button.modulate = Coop.colour_of(second).lightened(0.35)
			button.text += "  (%s)" % Coop.name_of(second)
		if item.reveals_hidden_details:
			button.tooltip_text = "Hold it over the picture to look closer"
		elif _holding != "" and _holding != item_key:
			button.tooltip_text = "Put %s and this together" % _item_name(_holding)
		else:
			button.tooltip_text = "Pick it up to use on something, or to put with something else"
		button.pressed.connect(hold.bind(item_key))
		_bag.add_child(button)
	_refresh_hover()


func _item_name(item_key: String) -> String:
	var item: ItemDefinition = ItemDatabase.item(item_key)
	return item.name if item != null else item_key


## A click on the picture's background, or the dimmed edge: puts down whatever
## is being held.
func _on_background_input(event):
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		if _holding != "":
			hold(_holding)


## _input rather than _unhandled_input: the pause menu lives in the scene, which
## hears unhandled input before an autoload does, and Escape here means "back",
## not "pause".
# PROPOSAL F3. Remember where the discovery was, never replay the click.
var _review: CanvasLayer
var _views := {}


func _remember(thing: Control, clue: String):
	var page := current()
	if not page or not page.scene_file_path.begins_with("res://pictures/"):
		return
	var local := page.get_global_transform().affine_inverse() * thing.get_global_transform()
	Campaign.flags["picture_clue:" + clue] = {"page": page.scene_file_path, "area": local * Rect2(Vector2.ZERO, thing.size)}


func reviewing() -> bool:
	return is_instance_valid(_review)


func _static_art(node: Node):
	for child in node.get_children():
		if child is Hotspot or child is Puzzle or not child is Control or child.get_script() != null:
			child.free()
		else:
			child.mouse_filter = Control.MOUSE_FILTER_IGNORE
			_static_art(child)


func review(clue: String):
	var entry: Dictionary = Campaign.flags.get("picture_clue:" + clue, {})
	if reviewing() or entry.is_empty() or not str(entry.page).begins_with("res://pictures/") or not ResourceLoader.exists(entry.page):
		return
	var page: Control = load(entry.page).instantiate()
	_static_art(page)
	page.set_script(null)
	page.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_review = CanvasLayer.new()
	_review.layer = 91
	add_child(_review)
	MenuPause.hold(_review)
	var stage := ColorRect.new()
	stage.color = Color("101825")
	stage.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	stage.clip_contents = true
	_review.add_child(stage)
	stage.add_child(page)
	var region: Rect2 = entry.area
	var view: Dictionary = _views.get(clue, {"scale":Vector2.ONE, "position":(stage.size - page.size) * 0.5})
	page.scale = view.scale
	page.position = view.position
	var marker := Control.new()
	marker.mouse_filter = Control.MOUSE_FILTER_IGNORE
	page.add_child(marker)
	marker.draw.connect(func(): marker.draw_rect(region.grow(5), FieldGuide.GOLD, false, 4))
	stage.gui_input.connect(func(event):
		if event is InputEventMouseMotion and event.button_mask & MOUSE_BUTTON_MASK_LEFT:
			page.position += event.relative
		if event is InputEventMouseButton and event.pressed and event.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]:
			var near := page.get_local_mouse_position()
			page.scale = Vector2.ONE * clampf(page.scale.x * (1.2 if event.button_index == MOUSE_BUTTON_WHEEL_UP else 1.0 / 1.2), 0.3, 4.0)
			page.position = event.position - near * page.scale
		_views[clue] = {"scale":page.scale, "position":page.position})
	var back_button := Button.new()
	back_button.text = "Back to journal  ·  Drag to pan, scroll to zoom"
	back_button.pressed.connect(_close_review)
	stage.add_child(back_button)
	back_button.grab_focus()


func _close_review():
	MenuPause.release(_review)
	_review.queue_free()
	_review = null


func _input(event):
	if reviewing():
		if event.is_action_pressed("ui_cancel"):
			get_viewport().set_input_as_handled()
			_close_review()
		return
	if _layer == null or _talking:
		return
	var journal = get_node_or_null("/root/Journal")
	if journal != null and journal.is_open():
		return
	# A hack over the picture takes its own Escape (walking away from it).
	if Hacking.running():
		return
	# Two on one screen: the second player's pad is their own pointer's.
	if _second_input(event):
		get_viewport().set_input_as_handled()
		return
	var cancel = event.is_action_pressed("ui_cancel") \
			or (event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_RIGHT)
	if not cancel:
		return
	get_viewport().set_input_as_handled()
	# The item in hand goes down first; with nothing held, one picture back.
	if _holding != "":
		hold(_holding)
	else:
		back()


## The little sign beside the pointer saying what a click will do: your image
## from PictureFeedback, or a glyph drawn here.
class _Badge extends Control:
	const INK := Color(1.0, 0.84, 0.35)
	const BACKING := Color(0.05, 0.06, 0.08, 0.85)
	var verb := ""
	var texture: Texture2D = null

	func _draw():
		if verb == "":
			return
		if texture != null:
			draw_texture_rect(texture, Rect2(Vector2.ZERO, size), false)
			return
		var c := size / 2.0
		draw_circle(c, 16.0, BACKING)
		draw_arc(c, 16.0, 0.0, TAU, 32, INK, 2.0)
		match verb:
			"look":
				# An eye.
				draw_arc(c + Vector2(0, 6), 10.0, PI * 1.2, PI * 1.8, 12, INK, 2.0)
				draw_arc(c - Vector2(0, 6), 10.0, PI * 0.2, PI * 0.8, 12, INK, 2.0)
				draw_circle(c, 3.0, INK)
			"take":
				# Into the hand: an arrow down onto a tray.
				draw_line(c + Vector2(0, -9), c + Vector2(0, 3), INK, 2.0)
				draw_polyline(PackedVector2Array([c + Vector2(-4, -1), c + Vector2(0, 3), c + Vector2(4, -1)]), INK, 2.0)
				draw_polyline(PackedVector2Array([c + Vector2(-8, 3), c + Vector2(-8, 8), c + Vector2(8, 8), c + Vector2(8, 3)]), INK, 2.0)
			"talk":
				# A speech bubble.
				draw_rect(Rect2(c + Vector2(-9, -8), Vector2(18, 12)), INK, false, 2.0)
				draw_polyline(PackedVector2Array([c + Vector2(-4, 4), c + Vector2(-6, 9), c + Vector2(1, 4)]), INK, 2.0)
			"use":
				# A cog.
				draw_arc(c, 5.0, 0.0, TAU, 16, INK, 2.0)
				for spoke in 6:
					var way := Vector2.RIGHT.rotated(TAU * spoke / 6.0)
					draw_line(c + way * 6.0, c + way * 10.0, INK, 2.5)
			"go":
				# A magnifying glass: a closer look.
				draw_arc(c + Vector2(-2, -2), 6.0, 0.0, TAU, 16, INK, 2.0)
				draw_line(c + Vector2(2.5, 2.5), c + Vector2(8, 8), INK, 3.0)
			"turn":
				# Round and round.
				draw_arc(c, 8.0, -PI * 0.2, PI * 1.4, 20, INK, 2.0)
				var tip := c + Vector2.RIGHT.rotated(-PI * 0.2) * 8.0
				draw_polyline(PackedVector2Array([tip + Vector2(-5, -1), tip, tip + Vector2(1, 5)]), INK, 2.0)
			"move":
				# Four ways.
				draw_line(c + Vector2(-9, 0), c + Vector2(9, 0), INK, 2.0)
				draw_line(c + Vector2(0, -9), c + Vector2(0, 9), INK, 2.0)
				for way in [Vector2.RIGHT, Vector2.LEFT, Vector2.UP, Vector2.DOWN]:
					var tip: Vector2 = c + way * 9.0
					var side: Vector2 = way.orthogonal() * 3.0
					draw_polyline(PackedVector2Array([tip - way * 3.0 + side, tip, tip - way * 3.0 - side]), INK, 2.0)


## The other player's pointer over a network: an arrow in their colour, and
## their name beside it.
class _OtherPointer extends Control:
	var colour := Color.WHITE
	var label := ""

	func _draw():
		var tip := Vector2.ZERO
		var arrow := PackedVector2Array([tip, tip + Vector2(0, 26), tip + Vector2(7, 20), tip + Vector2(12, 31),
			tip + Vector2(17, 29), tip + Vector2(12, 18), tip + Vector2(21, 18)])
		draw_colored_polygon(arrow, colour)
		draw_polyline(arrow + PackedVector2Array([tip]), Color(0, 0, 0, 0.8), 2.0)
		var font := get_theme_default_font()
		draw_string_outline(font, Vector2(24, 34), label, HORIZONTAL_ALIGNMENT_LEFT, -1, 16, 4, Color(0, 0, 0, 0.85))
		draw_string(font, Vector2(24, 34), label, HORIZONTAL_ALIGNMENT_LEFT, -1, 16, colour)


## The ring a lens is drawn as, round the pointer.
class _LensRing extends Control:
	func _draw():
		var c := size / 2.0
		var r := size.x / 2.0
		draw_circle(c, r, Color(0.55, 0.85, 1.0, 0.06))
		draw_arc(c, r, 0.0, TAU, 48, Color(0.55, 0.85, 1.0, 0.7), 3.0)
		draw_arc(c, r - 5.0, 0.0, TAU, 48, Color(0.0, 0.0, 0.0, 0.35), 2.0)
