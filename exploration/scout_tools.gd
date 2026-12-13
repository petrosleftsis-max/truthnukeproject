extends Node2D
## PROPOSAL T1–T6. One exploration scene, the existing walking and perception
## rules. Only a deliberate scout detachment opts out of automatic collection.
var scene: ExplorationScene
var waiting := {}
var _route := []
var _going := false
var _kind := ""
var _quiet := {}
var _panel: VBoxContainer
var _mode: Button
var _scout: Button
var _call: Button
var _return: Button
var _mark: OptionButton
var _message: Label
var _tick := 0.0
var _trace := {}
var _risk := {}
var _next_mark := ""


func _ready():
	scene = get_parent()
	z_index = 80
	var layer := CanvasLayer.new()
	layer.layer = 4
	add_child(layer)
	_panel = VBoxContainer.new()
	layer.add_child(_panel)
	_panel.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	_panel.offset_left = -219
	_panel.offset_right = -12
	_panel.offset_top = 124
	_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_mode = _button("Creep", toggle)
	_scout = _button("Scout with Cyrus", scout)
	_return = _button("Return to party", plan.bind("return"))
	_call = _button("Call party here", plan.bind("call"))
	_mark = OptionButton.new()
	for word in ["Mark a location…", "Patrol", "Door", "Ambush"]:
		_mark.add_item(word)
	_mark.item_selected.connect(_arm)
	_panel.add_child(_mark)
	_message = FieldGuide.note(_panel, "")
	_message.add_theme_color_override("font_outline_color", Color.BLACK)
	_message.add_theme_constant_override("outline_size", 4)
	_message.mouse_filter = Control.MOUSE_FILTER_IGNORE


func _button(words: String, action: Callable) -> Button:
	var button := Button.new()
	button.text = words
	button.add_theme_font_size_override("font_size", 15)
	button.pressed.connect(action)
	_panel.add_child(button)
	return button


func _group() -> ExplorationParty:
	return scene._group_of("cyrus") if scene != null else null


func _usable(group: ExplorationParty) -> bool:
	return is_instance_valid(group) and group.leader != null and not group.puppet and not group.rooted and not group.held_to_look and not group._scripted and not group.in_a_menu and not scene.is_holding() and not scene.controlling_familiar() and not scene.ui_hidden


func toggle():
	var group := scene.party
	if not _usable(group):
		return
	if scene.stealth:
		scene.stealth.toggle_creep()
	elif _quiet.has(group.player):
		_quiet.erase(group.player)
		group.pace = 1.0
	else:
		_quiet[group.player] = true
		group.pace = StealthWatch.CREEP_PACE


func scout():
	var group := _group()
	if not _usable(group) or scene.staying.has("cyrus") or not waiting.is_empty():
		return
	if Coop.on() and not Coop.is_local(group.player):
		return
	if group._line().size() < 2:
		return
	var owner := group.player
	_detach(group)
	Net.say_scout(owner, true)


func _detach(group: ExplorationParty):
	var places := {"next": "cyrus"}
	var keys := []
	for sprite in group._line():
		var key: String = sprite.get_meta("combatant_key", "")
		places[key] = sprite.position
		keys.append(key)
	if not keys.has("cyrus"):
		return
	var id := group.player
	if group.leader.get_meta("combatant_key", "") != "cyrus":
		scene._places_kept = places
		scene._lead_from = group.own_sprite_for("cyrus").global_position
		Campaign.lead_within(keys, "cyrus")
		group = _group()
	for sprite in group.followers.duplicate():
		var key: String = sprite.get_meta("combatant_key", "")
		waiting[key] = places[key]
		scene.staying[key] = places[key]
		group.stay(sprite, places[key])
	if scene.stealth:
		scene.stealth._creep_on[id] = true
		scene.stealth._set_pace()
	else:
		_quiet[id] = true
		group.pace = StealthWatch.CREEP_PACE
	scene._refresh_party_panel()
	scene._update_prompt()
	_message.text = "Cyrus scouting. Companions hold position."


# The remote steerer can only give the same order to their own line.
func remote_order(id: int, separate: bool):
	var group := _group()
	if group == null or group.player != id or not group.puppet or scene.is_holding() or scene.staying.has("cyrus"):
		return
	if separate and waiting.is_empty() and group._line().size() > 1:
		_detach(group)
	elif not separate:
		for key in waiting:
			var sprite := group.own_sprite_for(key)
			if sprite == null or not scene.staying.has(key):
				continue
			var path := scene.walking_route(scene._tile_of(sprite.position), scene._tile_of(group.position_of_leader()))
			if not path.is_empty():
				scene.coming[key] = {"route": path, "next": 0}
				sprite.play_walk()


func _stop():
	_route.clear()
	_trace.clear()
	_going = false
	_kind = ""
	_message.text = ""
	queue_redraw()


func plan(kind: String):
	var group := _group()
	if not _usable(group) or waiting.is_empty():
		return
	if _going:
		_stop()
		return
	var start := scene._tile_of(group.position_of_leader())
	var paths := {}
	for key in waiting:
		if not scene.staying.has(key) or not group.own_sprite_for(key) or scene.coming.has(key) or not Campaign.is_alive(key):
			continue
		var finish := scene._tile_of(scene.staying[key])
		var path := scene.walking_route(start, finish) if kind == "return" else scene.walking_route(finish, start)
		if start == finish:
			path = [start] as Array[Vector2i]
		if not path.is_empty():
			paths[key] = path
	if paths.is_empty():
		_stop()
		_message.text = "No known route."
		return
	# Patrols elsewhere on the map should not invalidate a confirmed route.
	var risk := {}
	if scene.stealth:
		var watched := scene.stealth.seen_tiles()
		for path in paths.values():
			for tile in path:
				if watched.has(tile):
					risk[tile] = true
	if _kind != kind or paths != _trace or risk != _risk:
		_trace = paths
		_kind = kind
		_risk = risk
		_message.text = "Gold · known route\nRed · watched ground\nPress again to confirm."
		if scene.stealth:
			var worst := -1
			var exposed := ""
			for key in paths:
				var who: String = key if kind == "call" else "cyrus"
				if scene.stealth.unseen(who):
					continue
				var count: int = paths[key].filter(func(tile): return risk.has(tile)).size()
				if not scene.stealth.stealthing(who):
					count += paths[key].size()
				if count > worst and count > 0:
					worst = count
					exposed = Campaign.display_name_of(who)
			if exposed != "":
				_message.text += "\nMost exposed · " + exposed
		queue_redraw()
		return
	if kind == "return":
		_route = paths.values()[0].duplicate()
		_going = true
		_message.text = "Returning · move to cancel"
	else:
		Net.say_scout(group.player, false)
		for key in paths:
			scene.coming[key] = {"route": paths[key], "next": 0}
			group.own_sprite_for(key).play_walk()
		_stop()


func _walk_back(group: ExplorationParty, delta: float):
	if group.leader.get_meta("combatant_key", "") != "cyrus" or group.held_direction() != Vector2.ZERO or group.dashing or group.vaulting:
		_stop()
		return
	if _route.is_empty():
		_stop()
		# Only those within normal rejoining reach fall in. The rest can be called.
		for key in waiting.keys():
			if scene.staying.has(key) and group.leader.position.distance_to(scene.staying[key]) <= Grid.tiles(scene.PICK_UP_TILES) and scene.steps_between(scene._tile_of(group.leader.position), scene._tile_of(scene.staying[key])):
				group.rejoin(group.own_sprite_for(key))
				scene.staying.erase(key)
				scene._left_behind.erase(key)
				waiting.erase(key)
		group.keep_places({})
		if waiting.is_empty():
			Net.say_scout(group.player, false)
		return
	var destination := group.to_local(scene._middle_of(_route[0]))
	var distance := destination - group.leader.position
	if distance.length() < 1:
		_route.pop_front()
	elif not group._step(distance, delta, minf(group.move_speed * group.pace * group.underfoot, distance.length() / maxf(delta, 0.0001))):
		_stop()
		_message.text = "Route blocked."


func _draw():
	if not _panel.visible:
		return
	for path in _trace.values():
		for tile in path:
			draw_circle(to_local(scene._middle_of(tile)), Grid.tiles(0.13), Color.SALMON if _risk.has(tile) else FieldGuide.GOLD)
	for key in waiting:
		if scene.staying.has(key):
			draw_arc(scene.staying[key], Grid.tiles(0.44), 0, TAU, 24, FieldGuide.IVORY, 3)


func _arm(index: int):
	_next_mark = _mark.get_item_text(index) if index else ""
	_message.text = "Click explored ground · right click cancels" if index else ""


func _input(event):
	if _next_mark == "" or not _usable(_group()) or not event is InputEventMouseButton or not event.pressed or event.button_index not in [MOUSE_BUTTON_LEFT, MOUSE_BUTTON_RIGHT]:
		return
	if event.button_index == MOUSE_BUTTON_LEFT and get_viewport().gui_get_hovered_control() != null:
		return
	get_viewport().set_input_as_handled()
	var tile := scene._tile_of(get_global_mouse_position())
	if event.button_index == MOUSE_BUTTON_LEFT:
		if not scene.memory.has_seen(tile):
			_message.text = "Mark explored ground only."
			return
		var point := scene._middle_of(tile)
		scene.memory.mark_scout(tile, _next_mark)
		if Coop.on():
			Pings.show_ping(_group().player, point, _next_mark)
			Pings.pinged.emit(_group().player, point, _next_mark)
	_mark.select(0)
	_arm(0)


func _process(delta):
	var group := _group()
	var own := scene.party
	if _going and _usable(group):
		_walk_back(group, delta)
	_tick -= delta
	if _tick > 0:
		return
	_tick = 0.18
	for key in waiting.keys():
		if not scene.staying.has(key) or not group or group.own_sprite_for(key) == null:
			waiting.erase(key)
	_panel.visible = _usable(own) and scene._tile_map != null
	visible = _panel.visible
	if not visible:
		return
	var scout_here := _usable(group) and not scene.staying.has("cyrus")
	var separate := scout_here and not waiting.is_empty()
	_mode.visible = scene.stealth == null
	_mode.text = Pad.hint("Creeping ✓" if _quiet.has(own.player) else "Creep", &"creep")
	_scout.visible = scout_here and not separate and group._line().size() > 1
	_return.visible = separate
	_call.visible = separate
	_mark.visible = scout_here and group.leader.get_meta("combatant_key", "") == "cyrus"
	_return.text = "Cancel return" if _going else ("Confirm return" if _kind == "return" else "Return to party")
	_call.text = "Confirm call" if _kind == "call" else "Call party here"
	if not separate and _kind != "":
		_stop()
	_portraits()
	queue_redraw()


func _portraits():
	if not scene.game_ui or not scene.game_ui.has_node("Status"):
		return
	for face in scene.game_ui.get_node("Status").get_children():
		var key: String = face.get_meta("map_key", "")
		if key == "":
			continue
		var group := scene._group_of(key)
		var watched := scene.stealth
		var waiting_here := scene.staying.has(key) and not scene.coming.has(key)
		var quiet: bool = watched.stealthing(key) if watched else (key == "cyrus" and group != null and _quiet.has(group.player))
		var label := "Wait" if waiting_here else ("Quiet" if quiet else ("Exposed" if watched else ""))
		if watched and watched.last_seen_key == key and watched.last_seen_until > Time.get_ticks_msec():
			label = "! " + watched.last_cause
		FieldGuide.badge(face.get_node("Layout/Icon"), "Caution", label, false, Color.SALMON if label.begins_with("!") else FieldGuide.IVORY)
		if key == "cyrus" and _scout.visible and not face.has_meta("scout"):
			face.set_meta("scout", true)
			face.mouse_filter = Control.MOUSE_FILTER_STOP
			face.tooltip_text = "Scout with Cyrus"
			face.gui_input.connect(func(event):
				if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
					scout())
