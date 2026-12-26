extends Node2D
class_name CController
##Class for controlling sprites representing combatants on the tile map

signal movement_changed(movement: int)
signal finished_move
signal target_selection_started()
signal target_selection_finished()

@export var controlled_node : Node2D
@export var combat: Combat

var tile_map : TileMap

var movement = 3:
	set = set_movement,
	get = get_movement

# A diagonal costs one step. The small tie break favours a straight path if both cost the same.
class WalkingGrid extends AStarGrid2D:
	var board: CController
	var ground := 0

	func _compute_cost(from: Vector2i, to: Vector2i) -> float:
		var cost := board.get_tile_cost_for_class(to, ground)
		return cost + (0.0001 if from.x != to.x and from.y != to.y else 0.0)


var _astargrid = WalkingGrid.new()

var player_turn = true
## True while a skill's animation (this combatant's own, or a reactive one
## triggered elsewhere) is playing and resolving - blocks all input, since
## the combatant using it (and, per _process's re-entrancy guard, movement
## generally) is meant to be unable to do anything else until it finishes.
var action_locked = false

var _attack_target_position
var _blocked_target_position
var _ally_target_position
var _aoe_preview_positions: Array = []
var _aoe_preview_is_ally: bool = false
var _range_preview_positions: Array = []

## Every tile some living enemy can see, drawn while a hidden player is taking
## their turn so they can plan a route that keeps them hidden.
##
## Worked out once when the turn starts rather than per frame: it is a line of
## sight from every enemy to every tile in the region, which is far too much to
## do sixty times a second, and it cannot change while the player is the one
## moving - the watchers stay where they are.
var _watched_tiles: Array = []

## True while a skill that would hide whoever casts it is being aimed. The enemy
## lines of sight are worth seeing before committing to hiding, not only after -
## choosing where to disappear is the whole decision.
var _previewing_hide := false

var _skill_selected = false
var _technique = null


func begin_technique(trial):
	_technique = trial
	_selected_skill = ""
	_selected_skill_is_secondary = false
	_skill_selected = true
	_look_only = false
	_early_click = {}
	_card_for(null)
	_clear_aim_marks()
	target_selection_started.emit()
	technique_step()


func technique_step():
	_range_preview_positions = _technique.cells.keys()
	_pad_set_key = ""
	_technique.preview(_hover_tile)
	if Pad.using_pad:
		pad_tiles()
		_technique.preview(_pad_cursor)
	queue_redraw()


## Whether `skill` would take whoever casts it out of sight.
func hides_its_caster(skill: SkillDefinition) -> bool:
	if skill == null:
		return false
	for effect in skill.all_effects():
		if effect != null and effect.type == EffectDefinition.EffectType.HIDE:
			return true
	return false


## Whether a skill is currently being aimed (target selection in progress).
## Used by the pause menu to avoid stealing Escape away from cancelling
## that, which takes priority.
func is_skill_selected() -> bool:
	return _skill_selected

## --- Deployment ---
##
## Before the first turn the player arranges the party across the encounter's
## starting tiles: click one of your own, then a highlighted tile to move them
## there, swapping with whoever already has it.

var _deployment_active := false
var _deployment_tiles: Array = []
var _deployment_selection = null


func begin_deployment(tiles: Array):
	_deployment_active = true
	_deployment_tiles = tiles.duplicate()
	_deployment_selection = null
	queue_redraw()


func end_deployment():
	_deployment_active = false
	_deployment_tiles = []
	_deployment_selection = null
	# The first turn was handed out before the party was placed, so where it
	# begins is only known now. Remembered from before, a walk back would put
	# them on whichever tile they stood on before being moved.
	if combat != null and not combat.combatants.is_empty():
		_remember_turn_start(combat.get_current_combatant())
	queue_redraw()


func _handle_deployment_input(event):
	if event is InputEventMouseMotion and _deployment_selection != null:
		_note_hover(tile_map.local_to_map(_pointed_at()))
		queue_redraw()
		return
	if not event is InputEventMouseButton:
		return
	if event.button_index != MOUSE_BUTTON_LEFT or not event.is_released():
		return
	var tile = tile_map.local_to_map(_pointed_at())
	var comb = get_combatant_at_position(tile)
	if _deployment_selection == null:
		if comb != null and comb.side == 0 and not comb.get("ai_controlled", false):
			_deployment_selection = comb
			if combat.game_ui != null and combat.game_ui.has_method("link_faces"):
				combat.game_ui.link_faces(comb)
			_deploy_danger = combat.threat_map().get("threat", {}).keys()
			queue_redraw()
		return
	if tile in _deployment_tiles:
		_swap_deployed(_deployment_selection, tile)
		_deployment_selection = null
	elif comb != null and comb.side == 0 and not comb.get("ai_controlled", false):
		# Clicked a different hero instead - switch who's being moved.
		_deployment_selection = comb
	if combat.game_ui != null and combat.game_ui.has_method("link_faces"):
		combat.game_ui.link_faces(_deployment_selection if _deployment_selection != null else {})
	queue_redraw()


var _deploy_danger := []


## Moves `comb` onto `tile`, trading places with whoever is already standing
## there. Enemies are never displaced - their positions are the encounter's
## design, not the player's to rearrange.
func _swap_deployed(comb: Dictionary, tile: Vector2i):
	if comb.side != 0 or comb.get("ai_controlled", false):
		# Only the party is the player's to arrange. Input can't select an
		# enemy in the first place, but this is the function that actually
		# moves people, so it enforces it rather than trusting the caller.
		return
	var occupant = get_combatant_at_position(tile)
	if occupant == comb:
		return
	if occupant != null and occupant.side != 0:
		return
	var from = comb.position
	# A straight swap with whoever is there, if anybody: both tiles stay taken.
	if occupant != null:
		_set_deployed_position(occupant, from)
	_set_deployed_position(comb, tile)
	update_points_weight()
	# Only shown with them while they are placed: what it does begins with the fight (Combat.finish_deployment).
	combat.zones_go_along()
	combat.relight()
	# Placed with a thump, whoever made way sliding past (MoveFeel "Into a fight").
	MoveFeel.placed(combat, comb, from, tile, occupant if occupant != null else {})


func _set_deployed_position(comb: Dictionary, tile: Vector2i):
	comb.position = tile
	comb.sprite.position = tile_map.map_to_local(tile)
	refresh_occupancy()


## --- A pad's cursor on the board (see Pad) ---
##
## A pad does not point freely here: its cursor sits on a tile, and goes a tile
## at a time - or, where only some tiles would do anything, from one of those
## to the next:
##   placing the party      the tiles they can be placed on
##   aiming at somebody     whoever it can hit - or, with nobody, every tile
##                          in its reach, to see what it covers
##   aiming at an area, or
##   somewhere to land      every tile it could go
##   otherwise              every tile on the map, walkable or not, since a
##                          click further off than a walk reaches still works
## Pressed a way, it goes to the nearest of them that way, jumping whatever is
## in between - tiles cover keeps a skill from, a wall - so one out on its own
## is still reached; LB and RB go through all of them in turn besides.
##
## The tile is the cursor; the pointer (which is the mouse - see Pad) is put on
## it every frame. Whenever the cursor goes somewhere, the view goes along to
## keep it clear of the HUD, where a click would land on a button instead; when
## the view is moved away from it, it comes along onto a tile still in view.

const NO_TILE := Vector2i(-99999, -99999)

var _pad_cursor := NO_TILE
var _pad_set: Array = []
var _pad_set_key := ""
## Goes up whenever the tiles change - what was under the cursor may mean
## something else now, and Pad tells the board so.
var pad_version := 0


## Whether a pad's pointer is pointing at this board: for as long as there is
## one to point at, and the battle is not over - the result panel is a menu,
## its buttons the D-pad's.
func pad_board_active() -> bool:
	if not still_in_a_battle() or not is_visible_in_tree():
		return false
	var result = get_node_or_null("../ResultUI/Panel")
	return result == null or not result.visible


## The tiles the cursor goes between right now - see above - or [] for every
## tile on the map.
func pad_tiles() -> Array:
	var caster = aiming_caster() if _skill_selected else {}
	var key := "%s|%s|%s|%s|%s|%s|%s|%s" % [_deployment_active, _skill_selected, _selected_skill, _teleport_subject,
		_range_preview_positions.size(), caster.get("position", NO_TILE), _deployment_tiles.size(), _step_tiles.size()]
	if key != _pad_set_key:
		_pad_set_key = key
		pad_version += 1
		_pad_set = _work_out_pad_tiles()
		_pad_set_changed()
	return _pad_set


func _work_out_pad_tiles() -> Array:
	if _technique != null:
		return _range_preview_positions.duplicate()
	if _stepping:
		# Where a step could go, and staying put.
		return _step_tiles + [_step_choice]
	if _deployment_active:
		var tiles: Array = _deployment_tiles.duplicate()
		for comb in combat.combatants if combat != null else []:
			if comb.side == 0 and comb.alive and not tiles.has(comb.position):
				tiles.append(comb.position)
		return tiles
	if not _skill_selected:
		return []
	var skill: SkillDefinition = SkillDatabase.skills[_selected_skill]
	if skill.placed_in_reach and not waiting_for_destination():
		# Whose image: any of theirs, in reach or not.
		var allies := []
		for comb in combat.combatants:
			if comb.get("alive", false) and refusal_at(comb.position, comb) == "":
				allies.append(comb.position)
		return allies
	var reach: Array = _range_preview_positions.duplicate()
	var will_do: Array = reach.filter(func(tile): return refusal_at(tile, aim_subject_at(tile)) == "")
	if combat.aoe_radius_of(aiming_caster(), skill) == 0 and not picking_a_landing_tile():
		# Aimed at somebody: whoever it can hit. Nobody, and the reach is
		# still worth going over, to see who is just out of it.
		return will_do if not will_do.is_empty() else reach
	return will_do if not will_do.is_empty() else reach


## A different set of tiles: the cursor goes onto the one that makes most
## sense, unless it is on one of them already.
func _pad_set_changed():
	if _pad_set.is_empty():
		return
	# Somebody before something: a barrel in reach is in the set so a pad can reach it too (Combat "Things that break"), but
	# an aim starts on whoever is nearest, not on the crate beside the caster - nor on one the last aim left the cursor on.
	var start_among: Array = _pad_set
	if _skill_selected:
		var people: Array = _pad_set.filter(func(tile): return combat == null or not combat.is_breakable_tile(tile))
		if not people.is_empty():
			start_among = people
	if start_among.has(_pad_cursor):
		return
	var near := _pad_cursor
	if _skill_selected:
		near = aiming_caster().get("position", near)
	elif _deployment_active:
		for comb in combat.combatants:
			if comb.side == 0 and comb.alive:
				near = comb.position
				break
	_pad_move_cursor(nearest_tile(start_among, near))


## Where the cursor is on the screen, for Pad to put the pointer on - or null
## with no cursor yet. Puts it on the board first if it has never been.
func pad_cursor_screen():
	_fresh_view()
	var tiles := pad_tiles()
	if _pad_cursor == NO_TILE:
		var current = combat.get_current_combatant() if combat != null and not combat.combatants.is_empty() else {}
		var start: Vector2i = current.get("position", tile_map.local_to_map(_pointed_at()))
		_pad_move_cursor(start if tiles.is_empty() else nearest_tile(tiles, start))
		if _pad_cursor == NO_TILE:
			return null
	var screen := _screen_of_tile(_pad_cursor)
	var room := _pad_room()
	var camera = combat.camera if combat != null else null
	if not _in_room(screen, room) and camera != null and not camera.is_following():
		# The view was moved off it: it comes along, onto whatever is nearest
		# the edge it went past.
		var inside := screen.clamp(room.position, room.end)
		var under := tile_map.local_to_map(get_canvas_transform().affine_inverse() * inside)
		var candidates: Array = tiles.filter(func(tile): return _in_room(_screen_of_tile(tile), room))
		# Somebody before something (_pad_set_changed): with anybody to aim at, the cursor does not come along onto a crate.
		if _skill_selected and combat != null and tiles.any(func(tile): return not combat.is_breakable_tile(tile)):
			candidates = candidates.filter(func(tile): return not combat.is_breakable_tile(tile))
		if tiles.is_empty():
			if is_in_bounds(under):
				_pad_cursor = under
		elif not candidates.is_empty():
			_pad_cursor = nearest_tile(candidates, under)
		screen = _screen_of_tile(_pad_cursor)
	return screen


## The D-pad, or the left stick: the cursor `way` - to the next tile that way,
## or to the nearest of the tiles that would do anything that way.
func pad_tile_step(way: Vector2i):
	if _pad_cursor == NO_TILE:
		pad_cursor_screen()
		return
	var tiles := pad_tiles()
	var to := _pad_cursor + way if tiles.is_empty() else next_tile(tiles, _pad_cursor, way)
	if is_in_bounds(to):
		_pad_move_cursor(to)


## LB and RB, aiming or placing the party: the cursor through every tile that
## would do anything, one after another, so none of them is out of reach.
## False with no such tiles to go through.
func pad_cycle(step: int) -> bool:
	var tiles := pad_tiles()
	if tiles.is_empty():
		return false
	var order := tiles.duplicate()
	order.sort_custom(func(a, b): return a.y < b.y or (a.y == b.y and a.x < b.x))
	var at := order.find(_pad_cursor)
	var next := posmod(at + step, order.size()) if at >= 0 else 0
	_pad_move_cursor(order[next])
	return true


## The cursor onto `tile`, the view going along so it is clear of the HUD.
func _pad_move_cursor(tile: Vector2i):
	if tile == NO_TILE:
		return
	_pad_cursor = tile
	_note_hover(tile)
	_say_hover(tile)
	_fresh_view()
	var room := _pad_room()
	var screen := _screen_of_tile(tile)
	var over := screen - screen.clamp(room.position, room.end)
	var camera = combat.camera if combat != null else null
	if over != Vector2.ZERO and camera != null and not camera.is_following():
		camera.position += over / get_canvas_transform().get_scale().x
		camera.clamp_to_map()
		# Now, not at the end of the frame: where the cursor is on the screen is
		# asked straight after, and must be asked of the view as it now is.
		camera.force_update_scroll()


## The view as the camera has it now. The camera only hands its position on to
## the screen at the end of the frame, and anything can have moved it since -
## the turn starting, the right stick - so where a tile is on the screen is
## asked of the view brought up to date first, or it is asked of the old one.
func _fresh_view():
	var camera = combat.camera if combat != null else null
	if camera != null and camera.is_inside_tree():
		camera.force_update_scroll()


## The tile a pad's cursor is on, or NO_TILE.
func pad_cursor() -> Vector2i:
	return _pad_cursor


## Whether `screen` is in `room` - its edges counting, and a pixel either side
## of them, since the view is moved to put the cursor exactly on one.
func _in_room(screen: Vector2, room: Rect2) -> bool:
	return room.grow(2.0).has_point(screen)


## Where the cursor's tile is kept on the screen: the part the HUD leaves the
## map, in from its edges by half a tile as the view has them - so the whole
## tile shows, not just its middle - or as near that as there is room for.
func _pad_room() -> Rect2:
	var hud = combat.game_ui if combat != null else null
	var room: Rect2 = hud.map_view_rect() if hud != null and hud.has_method("map_view_rect") else get_viewport_rect().grow(-24.0)
	var half_tile := Grid.TILE_SIZE * 0.5 * get_canvas_transform().get_scale().x
	return room.grow(-minf(half_tile, minf(room.size.x, room.size.y) * 0.3))


func _screen_of_tile(tile: Vector2i) -> Vector2:
	return get_canvas_transform() * tile_map.map_to_local(tile)


## The tile of `tiles` to go to from `from`, pressing `way`: the nearest one
## that way, those straight on counting as nearer than those off to one side -
## or `from`, with nothing that way at all. Anything level with `from` or
## behind it is for another way to reach; anything ahead is fair game however
## far it is off to the side, so a tile on its own beyond a gap is reached as
## readily as the next one along. (LB and RB go through every one regardless.)
static func next_tile(tiles: Array, from: Vector2i, way: Vector2i) -> Vector2i:
	var heading := Vector2(way).normalized()
	var best := from
	var best_score := INF
	for tile in tiles:
		if tile == from:
			continue
		var gap := Vector2(tile - from)
		var ahead := gap.dot(heading)
		if ahead <= 0.01:
			continue
		var score := ahead + absf(gap.cross(heading)) * 2.0
		if score < best_score:
			best_score = score
			best = tile
	return best


## Whichever of `tiles` is nearest `to` - the first in reading order of any
## that are as near as each other. NO_TILE when there are none.
static func nearest_tile(tiles: Array, to: Vector2i) -> Vector2i:
	var best := NO_TILE
	var best_gap := INF
	for tile in tiles:
		var gap := Vector2(tile - to).length()
		if gap < best_gap - 0.001 or (absf(gap - best_gap) <= 0.001 and (tile.y < best.y or (tile.y == best.y and tile.x < best.x))):
			best_gap = gap
			best = tile
	return best


## Where the mouse is on the map - a pad's pointer, while a pad is in use.
func _pointed_at() -> Vector2:
	return get_canvas_transform().affine_inverse() * Pad.screen_point()


## The cursor onto `comb` - the one whose turn it now is.
func _point_pad_at(comb: Dictionary):
	if not Pad.using_pad or not comb.has("position") or not still_in_a_battle():
		return
	_pad_move_cursor(comb.position)


## Whether the character sheet is up. Reading somebody's sheet should not also
## be ordering the party around behind it: a click meant for the sheet landed
## on the map underneath and walked whoever was acting.
func reading_a_character_sheet() -> bool:
	var sheet = get_node_or_null("../CharacterSheet")
	return sheet != null and sheet.has_method("is_open") and sheet.is_open()


## Whether anything the player is reading or choosing from is over the map -
## the character sheet, or the pause menu and its options. Neither the map nor
## the End Turn key is theirs to drive while one of those is up.
func a_menu_is_over_the_map() -> bool:
	# Choosing which of several on one tile a blow is for.
	if picking_a_target:
		return true
	if reading_a_character_sheet():
		return true
	# Party Management, a question from the other player... Over a network none
	# of them holds the game, and this is what keeps the board out of it.
	if MenuPause.is_held():
		return true
	var pause = get_node_or_null("../PauseUI")
	if pause == null:
		return false
	for panel in ["PausePanel", "OptionsPanel"]:
		var node = pause.get_node_or_null(panel)
		if node != null and node.visible:
			return true
	return false


## --- A press a moment early (the proposals of 2026-11-16, section 7: "a key pressed in the last fifth of a second of an
## animation is acted on as it ends") ---
##
## A click let go of while the controller is locked on the player's own turn is kept for EARLY_SECONDS: if what was playing ends
## within that, the tile it was on is aimed at, or walked to by a path worked out afresh (never the path from before, which the
## lock kept from following the pointer). Later, it was too early and is let go. The keys' own are the HUD's (combat_ui).
const EARLY_SECONDS := 0.2
var _early_click := {}


func _play_early_click():
	if _early_click.is_empty():
		return
	if Time.get_ticks_msec() - int(_early_click.at) > int(EARLY_SECONDS * 1000.0):
		_early_click = {}
		return
	if not player_turn or action_locked or not is_idle() or a_menu_is_over_the_map():
		return
	var tile: Vector2i = _early_click.tile
	_early_click = {}
	if _skill_selected and not _look_only:
		aim_click(tile)
	elif not _skill_selected and _arrived:
		find_path(tile)
		move_player()


## Whether a click is being kept, for a suite.
func early_click_kept() -> bool:
	return not _early_click.is_empty()


func _unhandled_input(event):
	# The pointer on the board, for the other player to see (Net), whoever's turn
	# it is, while the party is being placed too.
	if event is InputEventMouseMotion and not a_menu_is_over_the_map():
		_say_hover(tile_map.local_to_map(_pointed_at()))
	# Held, not toggled: the danger view is a look taken while deciding, and it
	# works while placing the party too, which is when it is most use.
	if event.is_action(&"danger_view") and not event.is_echo():
		set_danger_view(event.is_action_pressed(&"danger_view"))
	# Another floor on the screen (Combat "Heights"), whoever's turn it is.
	if combat != null and combat._floored and not event.is_echo():
		if event.is_action_pressed(&"floor_up") or event.is_action_pressed(&"floor_down"):
			cycle_floor(1 if event.is_action_pressed(&"floor_up") else -1)
			get_viewport().set_input_as_handled()
			return
	if _deployment_active:
		# Over a network the party is the host's to place (Net).
		if Net.may_deploy():
			_handle_deployment_input(event)
		return
	if _stepping:
		_handle_step_input(event)
		return
	if a_menu_is_over_the_map():
		return
	# A right click on what a tether holds, whoever's turn it is (Combat "Letting go of a tether").
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_RIGHT and not _skill_selected \
			and combat != null:
		if event.is_released() and combat.offer_letting_go(tile_map.local_to_map(_pointed_at()), Coop.player_of_event(event), event.position):
			get_viewport().set_input_as_handled()
			return
		if not _board_is_theirs():
			return
	# Somebody else's turn: who is under the pointer, no more - not where the one
	# acting would walk, which is theirs to work out.
	if event is InputEventMouseMotion and not _board_is_theirs():
		var looked_at := tile_map.local_to_map(_pointed_at())
		_note_hover(looked_at)
		_card_for(get_combatant_at_position(looked_at))
		return
	if player_turn == false or action_locked:
		# A click let go of while the last of something plays out on the player's own turn is kept a moment, and acted on as it
		# ends (_play_early_click).
		if player_turn and action_locked and event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.is_released():
			_early_click = {"tile": tile_map.local_to_map(_pointed_at()), "at": Time.get_ticks_msec()}
		return

	if _skill_selected and event.is_action_pressed("ui_cancel"):
		cancel_skill_selection()
		# Spent here: one press puts the aim away and does nothing else. Left
		# unclaimed, anything later in line that also answers Escape - a pause
		# menu that stepped aside only because something was being aimed -
		# acted on it too, now that nothing was.
		get_viewport().set_input_as_handled()
		return

	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_RIGHT and event.is_released():
			if _skill_selected:
				cancel_skill_selection()
			return
		if event.button_index == MOUSE_BUTTON_LEFT:
			if event.is_released():
				if _skill_selected and _look_only:
					# Only looking: a click chooses nothing and spends nothing.
					pass
				elif _skill_selected == true:
					aim_click(tile_map.local_to_map(_pointed_at()))
				elif _arrived == true:
					move_player()
	
	if event is InputEventMouseMotion:
		if _arrived == true:
			var mouse_position = _pointed_at()
			var mouse_position_i = tile_map.local_to_map(mouse_position)
			_note_hover(mouse_position_i)
			if _technique != null:
				return
			find_path(mouse_position_i)
			var comb = get_combatant_at_position(mouse_position_i)
			if _skill_selected:
				# Aimed at the fallen, the tile means the body lying on it.
				var subject := aim_subject_at(mouse_position_i)
				comb = subject if not subject.is_empty() else null
			var local_map = tile_map.map_to_local(mouse_position_i)
			# Who is under the cursor - except while aiming, when the prompt of
			# what the hit would do to them has the space.
			_card_for(comb if not _skill_selected else null)
			# With no move chosen, what lies there - a zone, a barrel - is said by the pointer.
			if not _skill_selected:
				_say_the_ground(mouse_position_i)
			_attack_target_position = null
			_ally_target_position = null
			_blocked_target_position = null
			_aoe_preview_positions = []
			_shove_preview = []
			if _skill_selected:
				var skill = SkillDatabase.skills[_selected_skill]
				var caster = aiming_caster()
				# A wall's far end: the pointer pulled onto the nearest straight line.
				if aiming_a_walls_end():
					mouse_position_i = wall_end_at(mouse_position_i)
					local_map = tile_map.map_to_local(mouse_position_i)
				# A melee blow's area grows and shrinks with its user (Combat.aoe_radius_of).
				var radius: int = combat.aoe_radius_of(caster, skill)
				if refusal_at(mouse_position_i, comb if comb != null else {}) != "":
					# Out of reach, nowhere to arrive, nobody it is for: show no
					# swing and no area either, since this click will do nothing
					# at all. An empty tile stays unmarked, as it always was.
					if comb != null or picking_a_landing_tile() or radius > 0:
						_blocked_target_position = local_map
				elif radius > 0:
					_aoe_preview_positions = combat.get_impact_tiles(skill, Combat.nearest_tile_of(caster, mouse_position_i), mouse_position_i, caster.movement_class, caster.get("size", Sizes.Size.HUMAN), caster)
					_aoe_preview_is_ally = skill.targets_ally
				elif picking_a_landing_tile() or Combat.moves_zone(skill):
					# Where the blink lands, or the image or what is called up
					# stands (the designer, 2026-11-04: "Moves like misty step
					# don't highlight tiles where the mouse hovers on").
					_ally_target_position = local_map
					# A wall: all of it, from where it starts to here (Combat.wall_tiles).
					if aiming_a_walls_end():
						# Only where a piece will stand: nothing goes up on somebody, or on a barrel.
						_aoe_preview_positions = landable_tiles(combat.wall_tiles_of(caster, skill, _teleport_subject, mouse_position_i), combat.summon_probe(skill, caster.get("side", 0)))
						_aoe_preview_is_ally = true
					# A thing thrown there: the ground it goes off over, and whatever it sets off (ThingsTrial).
					elif not thing_thrown(mouse_position_i).is_empty():
						_aoe_preview_positions = combat.things_trial.outcome(caster, skill, thing_thrown(mouse_position_i), mouse_position_i).tiles
						_aoe_preview_is_ally = false
				elif not thing_thrown(mouse_position_i).is_empty():
					# Something to pick up, to which nothing is done where it is.
					_ally_target_position = local_map
				elif comb != null:
					# In reach and the right person - refusal_at has said so.
					if skill.targets_ally or combat.meant_for_a_friend(caster, comb, skill):
						_ally_target_position = local_map
					else:
						_attack_target_position = local_map
						_preview_blast(caster, skill, comb)
				_preview_shoves(caster, skill, mouse_position_i)
				_preview_hits(mouse_position_i)
			elif comb != null and comb.alive and comb.side == 1:
				_attack_target_position = local_map
			elif comb != null:
				_blocked_target_position = local_map
			elif is_tile_blocking(mouse_position_i, combat.get_current_combatant().movement_class):
				_blocked_target_position = local_map
			else:
				_blocked_target_position = null


## Whether a tether of the party's has hold of what is under the pointer (Coop lets that click through,
## whoever's turn it is).
func tether_under_pointer() -> bool:
	return combat != null and not combat.tethers_at(tile_map.local_to_map(_pointed_at())).is_empty()


## Whether the board is this press's to play on: nobody has it alone, or the one
## pressing does (Coop) - otherwise they are only looking.
func _board_is_theirs() -> bool:
	return not Coop.on() or Coop.focus == Coop.ANYONE or Coop.acting == Coop.focus


## The tile the pointer is on, to the other machine (Net "The other player's
## pointer"). Only when it changes tile.
func _say_hover(tile: Vector2i):
	if tile != _hover_said:
		_hover_said = tile
		Net.pointing_on_board(tile)


## The tile this machine's pointer was last said to be on.
var _hover_said := NO_TILE
## Where the other machine's player is pointing, and how much longer that shows
## with no word of it moving - a pointer left somewhere says nothing after that.
var _other_hover := NO_TILE
var _other_hover_player := 0
var _other_hover_left := 0.0
const OTHER_HOVER_SECONDS := 6.0


## The other machine's player's pointer has come onto `tile` (Net).
func show_other_pointing(player: int, tile: Vector2i):
	_other_hover = tile
	_other_hover_player = player
	_other_hover_left = OTHER_HOVER_SECONDS
	queue_redraw()


func _keep_other_pointing(delta: float):
	if _other_hover == NO_TILE:
		return
	_other_hover_left -= delta
	if _other_hover_left <= 0.0:
		_other_hover = NO_TILE
		queue_redraw()


## Their tile in their colour, with their name over it.
func _draw_other_pointing():
	if _other_hover == NO_TILE or not is_on_map(_other_hover):
		return
	var colour: Color = Coop.colour_of(_other_hover_player)
	_draw_area([_other_hover], Color(colour, 0.2), colour)
	var corner := _tile_rect(_other_hover).position + Vector2(4.0, -6.0)
	var font := ThemeDB.fallback_font
	var size := int(Grid.TILE_SIZE * 0.2)
	draw_string_outline(font, corner, Coop.name_of(_other_hover_player), HORIZONTAL_ALIGNMENT_LEFT, -1, size, int(Grid.TILE_SIZE * 0.05), Color(0, 0, 0, 0.85))
	draw_string(font, corner, Coop.name_of(_other_hover_player), HORIZONTAL_ALIGNMENT_LEFT, -1, size, colour)


## Whose blow spreads from whoever it lands on shows how far, around them (the
## designer, 2026-11-04: "Show blast range in Enfina when she has it (and others
## if they ever get it)"; Combat.splash_tiles_of).
func _preview_blast(caster: Dictionary, skill: SkillDefinition, target: Dictionary):
	_aoe_preview_positions = combat.splash_tiles_of(caster, skill, target)
	_aoe_preview_is_ally = false


## What aiming `skill` at `tile` would shove, for the board to show (Combat "Shoves,
## foreseen"; the designer, 2026-11-05, option A): a see-through figure where they would
## land, an arrow there, and a red burst where they would run into something. Only for
## an aim that would go - the prompt says the rest.
func _preview_shoves(caster: Dictionary, skill: SkillDefinition, tile: Vector2i):
	_shove_preview = []
	var comb = get_combatant_at_position(tile)
	# A thing thrown: whoever what goes off there would throw (ThingsTrial).
	if waiting_for_destination() and not thing_thrown(tile).is_empty() and refusal_at(tile, comb if comb != null else {}) == "":
		_shove_preview = combat.things_trial.outcome(caster, skill, thing_thrown(tile), tile).shoves
	if aimed_twice(skill) or skill.is_reactive and skill.reaction_only:
		return
	if refusal_at(tile, comb if comb != null else {}) != "":
		return
	_shove_preview = combat.foresee_shoves(caster, skill, combat.targets_if_aimed(caster, skill, tile), tile)
	# What a thing carried along sets off where it comes to is lit as the blow's own ground is.
	for shove in _shove_preview:
		if shove.has("sets_off"):
			_aoe_preview_positions = _aoe_preview_positions + shove.sets_off.tiles.filter(func(each): return not _aoe_preview_positions.has(each))
			_aoe_preview_is_ally = false


## Asks the HUD to say what the skill being aimed would do to whoever the tile
## under the cursor would catch. A skill that picks somebody up and puts them
## down elsewhere is left out - the first click is choosing who, not hitting -
## and so is anywhere else a click would be refused: it promises nothing there.
##
## Somebody it only cannot get to is told all the same, saying so (the designer,
## 2026-11-05: "not that they can be hit as is. but what damage would they take if
## the player character could have reached them").
func _preview_hits(tile: Vector2i, subject: int = -1):
	if _technique != null:
		_technique.preview(tile)
		return
	_last_cue_aim = tile
	_cue_subject = subject
	queue_redraw()
	var hud = combat.game_ui if combat != null else null
	if hud == null or not hud.has_method("show_hit_preview"):
		return
	var skill: SkillDefinition = SkillDatabase.skills[_selected_skill]
	# Somebody nothing can move, whom this would have had to: that it cannot, and what keeps them there.
	var pointed_at := aim_subject_at(tile)
	var kept := held_fast_at(tile, pointed_at)
	if not kept.is_empty() and hud.has_method("show_held_preview"):
		hud.show_held_preview(_selected_skill, kept.who, kept.condition, refusal_at(tile, pointed_at))
		return
	if aimed_twice(skill):
		# A thing to throw: what it takes, how far it would go, and what it would do there (ThingsTrial).
		var to_throw := thing_thrown(tile)
		if not to_throw.is_empty() and hud.has_method("show_throw_preview"):
			hud.show_throw_preview(_selected_skill, to_throw, tile if waiting_for_destination() else combat.NO_AREA, refusal_at(tile, aim_subject_at(tile)))
		else:
			hud.hide_hit_preview()
		return
	# An item lying there, with Use: what it is and what can be done with it (Combat "Lying on the ground").
	if not combat.lying_at(skill, tile).is_empty() and hud.has_method("show_ground_preview"):
		hud.show_ground_preview(tile)
		return
	var comb = get_combatant_at_position(tile)
	var refusal := refusal_at(tile, comb if comb != null else {})
	# Something thrown to be eaten: what it would do to whoever it is thrown at - the one pointed at, or, still choosing it or
	# pointing elsewhere, the nearest who would eat it (Combat.eaten_lines).
	var thrown := throwing_to_eat()
	var holding := not thrown.is_empty()
	if not holding:
		thrown = combat.thrown_to_eat_at(skill, tile)
	if not thrown.is_empty() and hud.has_method("show_thrown_preview"):
		var thrower := aiming_caster()
		var in_reach: Array = combat.eaters_in_reach(thrower, thrown)
		var at: Dictionary = comb if holding and comb != null and combat.would_eat_from(comb, thrower) else (in_reach[0] if not in_reach.is_empty() else {})
		hud.show_thrown_preview(thrown, thrower, at, "" if holding and comb == null else refusal, holding)
		return
	if refusal != "":
		# Aiming a Steal, anybody on the other side can be looked over for what
		# they carry - out of reach or empty-handed too, saying why it cannot
		# go. Not somebody hidden: that would say where they are.
		if Combat.steals(skill) and comb != null and comb.side != aiming_caster().side \
				and not combat.hidden_from(aiming_caster(), comb) and hud.has_method("show_carried"):
			hud.show_carried(_selected_skill, comb, refusal)
		elif _only_cannot_get_there(refusal, skill, tile):
			hud.show_hit_preview(_selected_skill, tile, refusal)
		else:
			hud.hide_hit_preview()
		return
	hud.show_hit_preview(_selected_skill, tile)


## With no move chosen, what lies on `tile` - a zone, a barrel - is said by the pointer (combat_ui.show_ground_preview; the
## designer, 2026-12-04, for Grease and the rest). Nothing of a zone the other side keeps from the party (Combat.ground_said).
func _say_the_ground(tile: Vector2i):
	var hud = combat.game_ui if combat != null else null
	if hud != null and hud.has_method("show_ground_preview"):
		hud.show_ground_preview(tile)


## Whether `refusal` of `skill` at `tile` is only about getting there: past the end
## of its reach, or no clear line - and not too close for it, which is no matter of
## reaching them. Looting and traps are aimed at the ground and catch nobody.
func _only_cannot_get_there(refusal: String, skill: SkillDefinition, tile: Vector2i) -> bool:
	if refusal != OUT_OF_REACH and not refusal.begins_with(NO_CLEAR_LINE):
		return false
	if Combat.loots(skill) or Combat.sets_traps(skill):
		return false
	return combat.distance_to(aiming_caster(), tile) >= skill.min_range


func get_combatant_at_position(target_position: Vector2i):
	# Whoever covers the tile - somebody bigger than a tile covers several.
	var there: Dictionary = combat.get_combatant_at(target_position)
	return null if there.is_empty() else there

## Every tile somebody is standing on. A Dictionary because line of sight asks
## it once per tile walked, and this is the most-called question in the game -
## an Array answered it by scanning, which is the same trap _blocking_lookup
## was built to get out of.
var _occupied_spaces := {}

var _blocking_spaces = [
	[],#Ground
	[],#Flying
	[]#Mounted
]

## Every tile that blocks at least one movement class, each listed once -
## unlike _blocking_spaces, a tile that blocks multiple classes (e.g.
## Blocks = [0, 2]) only appears here a single time.
var _all_blocking_spaces = []

## The value a tile's Blocks data carries to say "stop movement, but let sight
## through" - a railing, a window, a chest-high wall.
##
## It sits alongside the movement classes rather than beside them because it is
## painted in the same array: [0, 2] is a wall to walkers and riders, and
## [0, 2, 3] is the same wall with a gap at eye height. A tile that does not
## block a class in the first place is already transparent to it, so this only
## ever softens what the other numbers said.
const SEE_THROUGH := 3

## Tiles that stop movement but not sight - the 3s above, as a set.
var _see_through := {}

## The same tiles as _blocking_spaces, as a set, for asking whether one tile is
## in there.
##
## "tile in array" walks the array. There are around fifteen hundred blocking
## tiles on the lab map, and is_tile_blocking is asked on every step of every
## line of sight - which the AI works out tens of thousands of times a turn, and
## which now also draws the enemy's field of view for a hidden player. That made
## the commonest question in the game a fifteen-hundred-element scan.
##
## Kept alongside the arrays rather than replacing them: other code walks them
## in order; a tile that changes in a fight (a barrel broken) is taken out of both and read again by retile, so the two
## cannot drift.
var _blocking_lookup: Array[Dictionary] = [{}, {}, {}]

## Whether `tile` blocks movement for `movement_class` (0=Ground, 1=Flying,
## 2=Mounted).
##
## Movement only. Sight is a separate question since a tile can stop one and
## not the other - see blocks_line_of_sight, which is what a shot asks.
func is_tile_blocking(tile: Vector2i, movement_class: int) -> bool:
	return _blocking_lookup[movement_class].has(tile)


## Whether the ground itself stops a shot at `tile` - blocking for this
## movement class, and not painted see-through.
##
## Separate from the body question below because the two are asked in
## different places. A shot passing THROUGH a tile is stopped by either. A shot
## aimed AT a tile is stopped only by the terrain: somebody standing there is
## the reason to aim at it, not a reason to refuse.
func terrain_blocks_sight(tile: Vector2i, movement_class: int) -> bool:
	return _blocking_lookup[movement_class].has(tile) and not _see_through.has(tile)


## Whether `tile` stops a shot from passing through it: the ground, or somebody
## standing on it.
##
## The one place the whole rule lives, so a line of sight, the field of view
## drawn for a hiding player and the AI all judge it the same way.
func blocks_line_of_sight(tile: Vector2i, movement_class: int, viewer_size: int = Sizes.Size.HUMAN, looking_at: Dictionary = {}) -> bool:
	return terrain_blocks_sight(tile, movement_class) or blocks_sight(tile, viewer_size, looking_at)


## Whether somebody is standing on `tile`, which breaks a line of sight the way
## a wall does.
##
## For every movement class alike: a body is a body, and flying does not see
## over one. Movement was already stopped by an occupied tile; this is what puts
## a person in front of an ally and calls it cover.
##
## Somebody hidden is no cover, though. A line that stopped dead at an empty
## stretch of floor would say exactly where they were standing - the shot that
## mysteriously will not connect is a better tell than seeing them.
##
## By size, too (Sizes): a body is cover only to somebody no more than one size
## bigger than it. A Human sees over a Tiny one, a Large one over the Small - and
## nobody sees past something their own size or bigger.
##
## Except `looking_at`, the one being looked at: somebody bigger than a tile is
## no cover to the rest of themselves.
func blocks_sight(tile: Vector2i, viewer_size: int = Sizes.Size.HUMAN, looking_at: Dictionary = {}) -> bool:
	if not _occupied_spaces.has(tile) or combat == null:
		return false
	for standing in combat.combatants_at(tile):
		if not looking_at.is_empty() and is_same(standing, looking_at):
			continue
		# An illusion stops nothing - save in the mind of the side it fools, as
		# it decides what to do (Combat.believes_illusion, "Images").
		if standing.get("illusion", false) and not combat.believes_illusion(standing):
			continue
		# A breakable wall standing is a wall to anybody, however big.
		if Combat.is_wall(standing):
			return true
		if not combat.is_hidden(standing) and standing.get("size", Sizes.Size.HUMAN) > viewer_size - 2:
			return true
	return false


## Whether `tile` is inside the playable grid at all, regardless of blocking.
func is_in_bounds(tile: Vector2i) -> bool:
	return _astargrid.region.has_point(tile)


## Whether there is any ground at `tile` at all: inside the map, and not one of
## the holes in it.
func is_on_map(tile: Vector2i) -> bool:
	return is_in_bounds(tile) and tile_map.get_cell_tile_data(0, tile) != null


## Instantly moves a combatant to a new tile outside the normal turn-based
## movement flow (used by PUSH/PULL skill effects), keeping the pathfinding
## grid's occupancy tracking in sync so other units' movement/LOS is correct
## immediately afterwards. Call it after `comb.position` has changed: the
## occupancy is worked out afresh from where everybody now is.
func reposition_combatant(_old_position: Vector2i, _new_position: Vector2i):
	refresh_occupancy()
	update_points_weight()


## Every tile anybody stands on, worked out afresh from where they all are:
## several for somebody bigger than a tile (Combat.tiles_of), one shared by
## several small ones. A tile nobody is on any more is let go on the
## pathfinding grid, and the small and the big are drawn where they now belong
## (Combat.place_sprites). Whoever moves somebody calls this, then
## update_points_weight if it is somebody's turn.
func refresh_occupancy():
	if combat == null:
		return
	_occupancy_version += 1
	var now := {}
	var heights: bool = combat.heights_in_play()
	_up_tiles.clear()
	_raised.clear()
	for comb in combat.combatants:
		if comb.alive:
			for tile in combat.tiles_of(comb):
				now[tile] = true
			# Up on high ground, or not (Combat "Heights"); and whoever is up already - put there by a leap (Combat "A last
			# lunge") on a map with no heights - until they come down.
			if heights or combat.climbs_anywhere(comb) or comb.get("up", false):
				var up: bool = Combat.footprint(comb) == Vector2i.ONE and not comb.has("riding") and not comb.has("object") \
					and combat.is_high(comb.position)
				comb["up"] = up
				if up:
					_up_tiles[comb.position] = true
			# And how raised, up there or by their size.
			var raised: int = combat.elevation(comb)
			if raised > 0:
				for tile in combat.tiles_of(comb):
					_raised[tile] = maxi(_raised.get(tile, 0), raised)
	for tile in _occupied_spaces:
		if not now.has(tile):
			release_tile(tile)
	_occupied_spaces = now
	combat.place_sprites()
	# Where everybody stands is drawn on the board (see _draw).
	queue_redraw()


## Lets the pathfinding grid know nobody is standing on `tile` any more.
##
## update_points_weight() only ever visits tiles that are still occupied or are
## blocking terrain, so it can mark a tile solid but never unmark one: the
## releasing is done by whoever moved the body. Walking does it in
## _handle_step_arrival and dying does it in combatant_died; without this, a
## tile somebody was shoved, pulled, blown or teleported off stayed solid for
## the rest of the battle and nobody could ever walk onto it again. A blink
## still could, since teleporting asks Combat.can_land_on rather than this
## grid - which is exactly how the bug showed itself.
func release_tile(tile: Vector2i):
	if not is_in_bounds(tile):
		return
	_astargrid.set_point_solid(tile, false)
	_astargrid.set_point_weight_scale(tile, 1)


## The movement cost of entering `tile` for `movement_class` - the same
## "Cost" tile data get_tile_cost()/get_tile_cost_at_point() already use for
## whoever's turn it currently is, but explicit about which class, so it's
## safe to call for a class other than the current combatant's.
func get_tile_cost_for_class(tile: Vector2i, movement_class: int) -> int:
	if movement_class != 0:
		return 1
	var tile_data = tile_map.get_cell_tile_data(0, tile)
	if tile_data == null:
		return 1
	return maxi(1, int(tile_data.get_custom_data("Cost")))


## Every tile actually reachable from `start` within `movement_budget`
## movement points for `movement_class`, as a Dictionary mapping each
## reachable Vector2i to the movement cost spent getting there (Dijkstra-
## style flood fill over the real per-tile "Cost" data, blocking tiles, and
## other combatants in the way - not a straight-line guess). This is what
## the AI's positioning searches use to know where it can genuinely end up,
## the same way get_tile_cost()-based player movement already works.
func get_reachable_tiles(start: Vector2i, movement_class: int, movement_budget: int, mover: Dictionary = {}) -> Dictionary:
	# Every step twice as dear while dragging somebody (Combat "Dragging"): the
	# same as half the movement, rounded down, since costs are whole.
	if not mover.is_empty() and combat != null:
		movement_budget /= combat.drag_cost(mover)
		movement_class = Combat.walking_class(mover)
	# High ground and floors, and squeezing: up only from a climb tile, down from
	# anywhere, wherever they fit - squeezed, if they can.
	if _height_pathing(movement_class, mover):
		var found: Dictionary = _height_search(start, movement_class, movement_budget, {}, Vector2i(-99999, -99999), mover)
		var through: Dictionary = _passing_tiles(mover) if combat != null else {}
		for anchor in found.keys():
			if anchor != start and _in_an_illusion(mover, anchor, through):
				found.erase(anchor)
		return found
	# Somebody bigger or smaller than a tile: where they fit, not where one
	# tile's worth of floor is free.
	if not mover.is_empty() and (Combat.footprint(mover) != Vector2i.ONE or Sizes.shares(mover.get("size", Sizes.Size.HUMAN))):
		return _reachable_by_size(mover, start, movement_budget)
	const NEIGHBOR_OFFSETS = [
		Vector2i.RIGHT, Vector2i.LEFT, Vector2i.UP, Vector2i.DOWN,
		Vector2i(1, 1), Vector2i(1, -1), Vector2i(-1, 1), Vector2i(-1, -1)
	]
	# Twice as dear wherever the walk pays twice: near anybody hemming them in, wading, deep snow, a costly zone or thing.
	var hemmed: Dictionary = combat.twice_as_dear(mover) if combat != null else {}
	var refused: Dictionary = combat.false_ground_for(mover) if combat != null else {}
	# Walked through, not stopped on (Combat "Seen through, one by one", "Over the small ones").
	var passing: Dictionary = _passing_tiles(mover) if combat != null else {}
	# Walked straight through, broken or shoved as they come (Combat "Things that break").
	var bursts: Dictionary = combat.bursts_for(mover) if combat != null else {}
	var afraid := combat != null and not mover.is_empty() and combat.has_restriction(mover, "prevents_approach")
	var costs = {start: 0}
	var frontier = [start]
	while frontier.size() > 0:
		# Pick the frontier tile with the lowest known cost so far (a plain
		# linear scan rather than a real priority queue - reachable areas
		# here are small enough that this is not worth the complexity).
		var best_index = 0
		for i in range(1, frontier.size()):
			if costs[frontier[i]] < costs[frontier[best_index]]:
				best_index = i
		var current = frontier[best_index]
		frontier.remove_at(best_index)
		var current_cost = costs[current]
		for offset in NEIGHBOR_OFFSETS:
			var neighbor = current + offset
			if not is_in_bounds(neighbor):
				continue
			if is_tile_blocking(neighbor, movement_class) and not bursts.has(neighbor):
				continue
			if neighbor != start and neighbor in _occupied_spaces and not passing.has(neighbor) and not bursts.has(neighbor):
				continue
			if refused.has(neighbor):
				continue
			if afraid and not combat.fear_allows(mover, neighbor):
				continue
			var new_cost = current_cost + get_tile_cost_for_class(neighbor, movement_class) * (2 if hemmed.has(neighbor) else 1)
			if new_cost > movement_budget:
				continue
			if not costs.has(neighbor) or new_cost < costs[neighbor]:
				costs[neighbor] = new_cost
				frontier.append(neighbor)
	for tile in passing:
		if tile != start:
			costs.erase(tile)
	return costs


## Whether `mover` anchored at `anchor` would be standing on any of `passing` (Combat.tiles_to_pass).
# A flier crosses a body but needs a free landing. Never pass through a standing wall or door.
func _passing_tiles(mover: Dictionary) -> Dictionary:
	var passable := combat.tiles_to_pass(mover)
	if mover.get("movement_class", 0) == 1 and Combat.footprint(mover) == Vector2i.ONE:
		for tile in _occupied_spaces:
			if tile != mover.position and not combat.combatants_at(tile).any(Combat.stops_a_flier):
				passable[tile] = true
	return passable


func _in_an_illusion(mover: Dictionary, anchor: Vector2i, passing: Dictionary) -> bool:
	if passing.is_empty():
		return false
	if mover.is_empty():
		return passing.has(anchor)
	return Combat.tiles_of(mover, anchor).any(func(tile): return passing.has(tile))


## A walk that would end on an illusion they are only going through, or under somebody standing over them, or run out of movement
## there, stops at the last tile before it (Combat "Seen through, one by one", "Over the small ones"). Worked out the same on both machines.
func _stop_short_of_illusions():
	if _path.size() < 2 or combat == null:
		return
	var walker: Dictionary = combat.get_current_combatant()
	var passing: Dictionary = _passing_tiles(walker)
	if passing.is_empty():
		return
	var left: int = movement
	var last := 0
	for i in range(1, _path.size()):
		var cost: int = _step_cost(tile_map.local_to_map(_path[i]))
		if cost > left:
			break
		left -= cost
		last = i
	while last > 0 and _in_an_illusion(walker, tile_map.local_to_map(_path[last]), passing):
		last -= 1
	_path = _path.slice(0, last + 1)


## The actual sequence of grid tiles AStarGrid2D would walk to get from
## `from` to `to` - the same pathfinding real movement uses (via
## _astargrid.get_point_path), just converted from the world/local
## positions it returns back into grid coordinates. Exposed so Combat.gd's
## AI safety checks (e.g. avoid_needless_opportunity_attacks) can verify
## every step of a prospective move, not just its start and end - a route
## can dip into and back out of a threat's range partway through while its
## two endpoints look perfectly safe.
func get_grid_path(from: Vector2i, to: Vector2i) -> Array:
	var walker = combat.get_current_combatant() if combat != null else {}
	if _height_pathing(Combat.walking_class(walker), walker):
		return _height_path(from, to, Combat.walking_class(walker), walker)
	var world_path = _astargrid.get_point_path(from, to)
	var grid_path = []
	for point in world_path:
		grid_path.append(tile_map.local_to_map(point))
	return grid_path

## --- Heights ---
##
## Walking where there is high ground or more than one floor (Combat "Heights"):
## onto a high tile only from a climb tile beside it or along other high tiles,
## off one onto the ground anywhere; up a floor from a climb tile under it, down
## a floor off any edge with open air past it. The pathfinding grid cannot say
## "only from there", so these walks are searched here (_height_search,
## _height_path) instead, step by step (_height_steps) - for anybody a tile big,
## and for a flier only where there are floors to go between.

const _EIGHT_WAYS := [Vector2i.RIGHT, Vector2i.LEFT, Vector2i.UP, Vector2i.DOWN,
	Vector2i(1, 1), Vector2i(1, -1), Vector2i(-1, 1), Vector2i(-1, -1)]

## Where somebody stands up on high ground, kept by refresh_occupancy.
var _up_tiles := {}
## The tiles that cost whoever _height_search is walking for twice, hemmed in
## (Combat "Hemmed In and Exposed") - set as it starts, read by _add_step.
var _hemmed := {}
## And what they will not step on at all, read the same way (Combat "False Ground").
var _refused := {}
## And the ones that would hurt them to step on, so that of two ways as dear the one clear of them is taken (Combat.tiles_that_hurt).
var _hurting := {}
## And what they may walk through but not stop on, while a walk is being searched (Combat "Seen through, one by one").
var _passing := {}
## Tiles the walker goes straight through, breaking or shoving what is there (Combat.bursts_for): ground to them.
var _bursts := {}
## How raised whoever stands on each tile is, where it is more than nothing:
## up on high ground counts one, and every size above Human one more (Combat
## "Heights" - somebody bigger than the barrels sees over them, and gets no cover
## from them). Kept by refresh_occupancy, on every map.
var _raised := {}


## Whether somebody stands up on high ground at `tile`.
func up_at(tile: Vector2i) -> bool:
	return _up_tiles.has(tile)


## How raised whoever stands on `tile` is: 0 for nobody, or nobody raised.
func raised_at(tile: Vector2i) -> int:
	return _raised.get(tile, 0)


## Every tile the TileSet marks Climb (its "Climb" custom data), if it has such a layer.
func terrace_steps() -> Dictionary:
	return TerraceEdge.links(tile_map)


func painted_climb_tiles() -> Array:
	var found := []
	if tile_map == null or tile_map.tile_set == null or tile_map.tile_set.get_custom_data_layer_by_name("Climb") < 0:
		return found
	for tile in tile_map.get_used_cells(0):
		var data = tile_map.get_cell_tile_data(0, tile)
		if data != null and data.get_custom_data("Climb"):
			found.append(tile)
	return found


## --- Floors on the screen ---
##
## One floor is on the screen at a time - the one under the middle of the view
## (shown_floor). The floor buttons (FloorBar), Page Up and Page Down and a pad's
## L3 go to another (show_floor, cycle_floor), at the same place over the ground;
## a turn begins on the floor of whoever's turn it is. Anybody on another floor
## is drawn faintly where they are under or over this one - a grey square with an
## arrow up or down (_draw_ghosts), red in the danger view for an enemy who could
## hit this floor from theirs - and a climb tile has a ladder drawn on it.

const GHOST_FILL := Color(0.7, 0.7, 0.75, 0.18)
const GHOST_EDGE := Color(0.85, 0.85, 0.9, 0.55)
const GHOST_DANGER_FILL := Color(0.9, 0.2, 0.2, 0.3)
const GHOST_DANGER_EDGE := Color(1.0, 0.35, 0.35, 0.85)
const LADDER_COLOUR := Color(0.85, 0.7, 0.45, 0.85)

## The floor on the screen when it was last drawn, to draw again on a change.
var _drawn_floor := -1


## The floor under the middle of the view, by index - the nearest, between them.
## -1 on a map of one floor.
func shown_floor() -> int:
	if combat == null or not combat._floored:
		return -1
	# Where the view is going rather than where it has got to: a floor shown is
	# the floor shown at once, not a frame later.
	var camera = combat.camera
	var centre: Vector2 = camera.position if camera != null and is_instance_valid(camera) else Vector2.ZERO
	var tile := tile_map.local_to_map(centre)
	var here: int = combat.floor_of(tile)
	if here >= 0:
		return here
	var best := 0
	var nearest := INF
	for i in combat.floors.size():
		var region: Rect2i = combat.floors[i].region
		var gap := Vector2(region.get_center()).distance_to(Vector2(tile))
		if gap < nearest:
			nearest = gap
			best = i
	return best


## Puts floor `index` on the screen - over the same place on the ground as now,
## or over `at` (a tile, of any floor) when given.
func show_floor(index: int, at = null):
	if combat == null or not combat._floored or index < 0 or index >= combat.floors.size():
		return
	var camera = combat.camera
	if camera == null or not is_instance_valid(camera):
		return
	var from: Vector2i = at if at != null else tile_map.local_to_map(camera.position)
	var real: Vector2i = combat.real_of(from)
	var target: Vector2i = combat.tile_on(index, real)
	if target.x == -99999:
		target = combat.floors[index].region.get_center()
	camera.release()
	camera.position = tile_map.map_to_local(target)
	camera.clamp_to_map()
	queue_redraw()


## The next floor up (`by` 1) or down (-1) on the screen, round to the other end.
func cycle_floor(by: int):
	if combat == null or not combat._floored:
		return
	var order: Array = range(combat.floors.size())
	order.sort_custom(func(a, b): return combat.floors[a].level < combat.floors[b].level)
	var at: int = order.find(shown_floor())
	show_floor(order[posmod(at + by, order.size())])


## Everybody standing on another floor than the one on the screen, drawn faintly
## where they are under or over it; nobody hidden from the player.
func _draw_ghosts():
	var shown := shown_floor()
	_drawn_floor = shown
	for comb in combat.combatants:
		if not comb.get("alive", false) or comb.has("object") or combat.unseen_by_party(comb):
			continue
		var on: int = combat.floor_of(comb.position)
		if on == shown or on < 0:
			continue
		var tile: Vector2i = combat.tile_on(shown, combat.real_of(comb.position))
		if tile.x == -99999:
			continue
		# Red, in the danger view, for an enemy who could hit somebody on this
		# floor from theirs (Combat.threat_map's "across").
		var threatens: bool = _showing_danger and _danger.get("across", {}).get(comb.get("id", -1), {}).has(shown)
		var edge := GHOST_DANGER_EDGE if threatens else GHOST_EDGE
		_draw_area([tile], GHOST_DANGER_FILL if threatens else GHOST_FILL, edge)
		# An arrow, up for somebody above this floor, down for below.
		var r := _tile_rect(tile)
		var mid := r.get_center()
		var size := r.size.x * 0.18
		var above: bool = combat.floors[on].level > combat.floors[shown].level
		var tip := mid + Vector2(0, -size if above else size)
		draw_colored_polygon(PackedVector2Array([tip, mid + Vector2(-size, size if above else -size),
			mid + Vector2(size, size if above else -size)]), edge)


## A ladder on every climb tile (Combat "Heights").
func _draw_ladders():
	for tile in combat.climb_tiles:
		var r := _tile_rect(tile).grow(-Grid.TILE_SIZE * 0.22)
		var left := r.position.x + r.size.x * 0.25
		var right := r.position.x + r.size.x * 0.75
		draw_line(Vector2(left, r.position.y), Vector2(left, r.end.y), LADDER_COLOUR, EDGE_WIDTH)
		draw_line(Vector2(right, r.position.y), Vector2(right, r.end.y), LADDER_COLOUR, EDGE_WIDTH)
		for rung in 4:
			var y := r.position.y + r.size.y * (0.12 + 0.25 * rung)
			draw_line(Vector2(left, y), Vector2(right, y), LADDER_COLOUR, EDGE_WIDTH * 0.7)


## Whether a walk by `mover` (of `movement_class`) goes by these rules rather
## than the grid: on a map with heights - for a flier, only where there are floors
## to go between - and anywhere for somebody who can squeeze (Combat.can_squeeze)
## or climbs anywhere (Combat.climbs_anywhere), barrels on any map; and anybody up on them already (a leap onto a barrel: Combat
## "A last lunge"), who walks along them and steps down anywhere, as anybody up there does.
func _height_pathing(movement_class: int, mover: Dictionary = {}) -> bool:
	if combat == null:
		return false
	if not mover.is_empty() and (combat.can_squeeze(mover) or combat.climbs_anywhere(mover) or mover.get("up", false)):
		return true
	if not combat.heights_in_play():
		return false
	return movement_class != 1 or combat._floored


## The size `mover` walks at: the size they are. Anybody unknown is a Human.
func _full_size(mover: Dictionary) -> int:
	if mover.is_empty():
		return Sizes.Size.HUMAN
	return mover.get("size", Sizes.Size.HUMAN)


## `mover`'s square at `size`, as tiles across and down.
func _square_of(mover: Dictionary, size: int) -> Vector2i:
	var span := Sizes.span(size, mover.get("gigantic_span", 16))
	return Vector2i(span, span)


## The shape `mover` could stand in anchored at `anchor`, as tiles across and
## down: their square - or, for somebody who can squeeze whose square does not
## fit there, the first fold of it that does (Combat.fold_shapes). ZERO for no way
## at all. Where they stand now, the shape they are in. Anybody unknown stands as
## a Human.
func _stance(mover: Dictionary, anchor: Vector2i, start: Vector2i, movement_class: int) -> Vector2i:
	if anchor == start and not mover.is_empty() and mover.get("position", NO_TILE) == start:
		return Combat.footprint(mover)
	var full := _full_size(mover)
	for shape in combat.fold_shapes(mover, full):
		if _fits_as(mover, anchor, full, shape, start, movement_class):
			return shape
	return Vector2i.ZERO


## Whether `mover` at `size`, standing in `shape` (tiles across and down), fits
## anchored at `anchor`: every tile of it on the map and on one floor, ground they
## can stand on - high ground too, for somebody a tile big (who has climbed to it)
## or big enough to step over it - and nobody else there, save small ones of
## their own side with room to share. Nothing Fear has closed off, either; where
## they began always fits.
func _fits_as(mover: Dictionary, anchor: Vector2i, size: int, shape: Vector2i, start: Vector2i, movement_class: int) -> bool:
	var here: int = combat.floor_of(anchor)
	var steps_over: bool = Combat.steps_over_size(size, movement_class)
	for dy in shape.y:
		for dx in shape.x:
			var tile: Vector2i = anchor + Vector2i(dx, dy)
			if not is_on_map(tile) or combat.floor_of(tile) != here:
				return false
			if is_tile_blocking(tile, movement_class) and not (combat.is_high(tile) and (shape == Vector2i.ONE or steps_over)) \
					and not _bursts.has(tile):
				return false
	if anchor == start:
		return true
	if not mover.is_empty() and not combat.fear_allows(mover, anchor):
		return false
	if mover.is_empty() or not Sizes.shares(size):
		for dy in shape.y:
			for dx in shape.x:
				var tile: Vector2i = anchor + Vector2i(dx, dy)
				if _occupied_spaces.has(tile) and (mover.is_empty() or not combat.covers(mover, tile)) and not _passing.has(tile) \
						and not _bursts.has(tile) and not _is_underfoot(mover, tile):
					return false
		return true
	# Small enough to share: as many as fit, of their own side.
	var was_size: int = mover.size
	var was_span: int = mover.get("span", 1)
	mover.size = size
	mover.span = 1
	var room: bool = combat.room_for(mover, anchor, false, _passing)
	mover.size = was_size
	mover.span = was_span
	return room


## The tiles whoever _height_search is walking for treads on with nobody there to stop them (Combat "Over the
## small ones"); null outside a search, when each is asked for itself.
var _underfoot = null


func _is_underfoot(mover: Dictionary, tile: Vector2i) -> bool:
	if _underfoot != null:
		return _underfoot.has(tile)
	return combat != null and not mover.is_empty() and combat.tiles_underfoot(mover).has(tile)


## Whether every tile of `shape` (tiles across and down) anchored at `anchor` is
## a climb tile: stairs as big as whoever would use them, or bigger.
func _stairs_under(anchor: Vector2i, shape: Vector2i) -> bool:
	for dy in shape.y:
		for dx in shape.x:
			if not combat.climb_tiles.has(anchor + Vector2i(dx, dy)):
				return false
	return true


## Whether `shape` (tiles across and down), anchored over the ground at `real`,
## is all open air on floor `index` - somewhere to step off its edge.
func _open_air(index: int, real: Vector2i, shape: Vector2i) -> bool:
	for dy in shape.y:
		for dx in shape.x:
			var tile: Vector2i = combat.tile_on(index, real + Vector2i(dx, dy))
			if tile.x != -99999 and is_on_map(tile):
				return false
	return true


## Every step `mover` (of `movement_class`) can take from anchor `tile`, as
## [anchor, cost]: along their floor where they fit - onto high ground only from
## stairs or along it, for anybody a tile big; up stairs as big as they are; down
## off an edge into open air. A step they have to fold themselves into (Combat
## "Squeezing") costs twice over.
func _height_steps(tile: Vector2i, movement_class: int, start: Vector2i, mover: Dictionary = {}, stances: Dictionary = {}) -> Array:
	var found := []
	var shape_here: Vector2i = stances.get(tile, Vector2i.ZERO)
	if shape_here == Vector2i.ZERO:
		shape_here = _stance(mover, tile, start, movement_class)
	if shape_here == Vector2i.ZERO:
		shape_here = Combat.footprint(mover) if not mover.is_empty() else Vector2i.ONE
	var climbs: bool = _stairs_under(tile, shape_here)
	var from_high: bool = shape_here == Vector2i.ONE and combat.is_high(tile)
	var here: int = combat.floor_of(tile)
	for way in _EIGHT_WAYS:
		_add_step(found, tile + way, mover, start, movement_class, stances, from_high or climbs or combat.crosses_terrace(tile, tile + way))
	if combat._floored and here >= 0:
		var real: Vector2i = combat.real_of(tile)
		# Up the stairs, if they are as big as whoever climbs them.
		if climbs:
			var up: Vector2i = combat.tile_on(combat.floor_beside(here, 1), real)
			if up.x != -99999:
				_add_step(found, up, mover, start, movement_class, stances, true)
		# Up a wall or a pillar onto the floor over it, for somebody who climbs
		# anywhere (Cyrus's Cat Burglar): from open air, beside something solid
		# with standing room above it.
		var above: int = combat.floor_beside(here, 1)
		if above >= 0 and not mover.is_empty() and combat.climbs_anywhere(mover) and _open_air(above, real, shape_here):
			for way in _EIGHT_WAYS:
				var solid: Vector2i = tile + way
				if not is_on_map(solid) or combat.floor_of(solid) != here or not is_tile_blocking(solid, 0):
					continue
				var over: Vector2i = combat.tile_on(above, combat.real_of(solid))
				if over.x != -99999:
					_add_step(found, over, mover, start, movement_class, stances, true)
		# Down off an edge, wherever there is open air the size of them beside them.
		var below: int = combat.floor_beside(here, -1)
		if below >= 0:
			for way in _EIGHT_WAYS:
				var edge: Vector2i = real + way
				if not _open_air(here, edge, shape_here):
					continue
				var down: Vector2i = combat.tile_on(below, edge)
				if down.x != -99999:
					_add_step(found, down, mover, start, movement_class, stances, true)
	return found


## Adds a step onto `next` to `found`, if `mover` can stand there - onto high
## ground, for anybody a tile big who cannot step over it, only `may_climb`. The
## shape they stand in there goes into `stances`.
func _add_step(found: Array, next: Vector2i, mover: Dictionary, start: Vector2i, movement_class: int, stances: Dictionary, may_climb: bool):
	if _refused.has(next):
		return
	var shape := _stance(mover, next, start, movement_class)
	if shape == Vector2i.ZERO:
		return
	var full := _full_size(mover)
	# Something that breaks, she goes straight through rather than up (Combat "Things that break": Burn Through).
	if shape == Vector2i.ONE and movement_class != 1 and not Combat.steps_over_size(full, movement_class) \
			and combat.is_high(next) and not may_climb and not combat.climbs_anywhere(mover) and not _bursts.has(next):
		return
	stances[next] = shape
	var folded: bool = shape != _square_of(mover, full)
	found.append([next, get_tile_cost_for_class(next, movement_class) * (2 if folded else 1) * (2 if _hemmed.has(next) else 1)])


## Every anchor reachable from `start` within `budget`, by these rules, with what
## it costs to get there - get_reachable_tiles' answer. Each one's way in goes
## into `parents`; it stops early once `goal` is settled. Steps cost a few points
## at most, so the anchors wait in a bucket per cost rather than a sorted queue.
##
## A diagonal step costs what a straight one does, so many ways in cost the same;
## of those, the one that is shortest to look at, with the fewest climbs, is kept
## (_looks_longer). Without it the walk took whichever it met first and zig-zagged
## along a straight line.
func _height_search(start: Vector2i, movement_class: int, budget: int, parents: Dictionary = {}, goal: Vector2i = Vector2i(-99999, -99999), mover: Dictionary = {}) -> Dictionary:
	# Twice as dear near anybody hemming them in - read by _add_step.
	_hemmed = combat.twice_as_dear(mover) if combat != null else {}
	_refused = combat.false_ground_for(mover) if combat != null else {}
	_passing = _passing_tiles(mover) if combat != null else {}
	_hurting = combat.tiles_that_hurt(mover) if combat != null else {}
	_underfoot = combat.tiles_underfoot(mover) if combat != null else {}
	# What she walks straight through, burning (Combat "Things that break").
	_bursts = combat.bursts_for(mover) if combat != null else {}
	var costs := {start: 0}
	var lengths := {start: 0.0}
	var high := {}
	var stances := {}
	var buckets: Array = [[start]]
	var settled := {}
	var at := 0
	while at < buckets.size():
		var bucket: Array = buckets[at]
		while not bucket.is_empty():
			var current: Vector2i = bucket.pop_back()
			if settled.has(current) or costs[current] != at:
				continue
			settled[current] = true
			if current == goal:
				_passing = {}
				_underfoot = null
				return costs
			for step in _height_steps(current, movement_class, start, mover, stances):
				var cost: int = at + step[1]
				if cost > budget:
					continue
				var length: float = lengths[current] + _looks_longer(current, step[0], high) + (HURTING_LOOKS if _hurting.has(step[0]) else 0.0)
				if costs.has(step[0]) and (cost > costs[step[0]] or settled.has(step[0])):
					continue
				if costs.has(step[0]) and cost == costs[step[0]]:
					# As dear as the way in already found: only if it looks shorter.
					if length < lengths[step[0]] - 0.001:
						lengths[step[0]] = length
						parents[step[0]] = current
					continue
				costs[step[0]] = cost
				lengths[step[0]] = length
				parents[step[0]] = current
				while buckets.size() <= cost:
					buckets.append([])
				buckets[cost].append(step[0])
		at += 1
	_passing = {}
	_underfoot = null
	return costs


## How much longer a step onto ground that hurts looks (Combat.tiles_that_hurt): more than any way round that costs the same.
const HURTING_LOOKS := 10.0
## And its weight on the walking grid, over one: so little that all of a walk's together never make a longer way look shorter.
const HURTING_WEIGHT := 0.02


## How long a step from `from` to `to` looks, for choosing between ways that cost
## the same (_height_search): a diagonal longer than a straight step, and a climb
## onto or off high ground, or between floors, longer again. `high` keeps what
## is_high said of each tile, for the rest of the search.
func _looks_longer(from: Vector2i, to: Vector2i, high: Dictionary) -> float:
	var way := to - from
	# Further than a step on one floor: up or down to another.
	if absi(way.x) > 1 or absi(way.y) > 1:
		return 1.5
	var length := 1.4142 if way.x != 0 and way.y != 0 else 1.0
	for tile in [from, to]:
		if not high.has(tile):
			high[tile] = combat.is_high(tile)
	if high[from] != high[to]:
		length += 0.5
	return length


## The anchors of a walk by `mover` from `from` to `to`, by these rules, both ends
## included - to the nearest one beside `to` that can be reached, if `to` itself
## cannot be stood on (somebody there). Just [from] when nowhere near can be.
func _height_path(from: Vector2i, to: Vector2i, movement_class: int, mover: Dictionary = {}) -> Array:
	var parents := {}
	# Nobody stops on an illusion they can walk through: as for a tile with somebody on it.
	var through: Dictionary = _passing_tiles(mover) if combat != null else {}
	var stops_there: bool = not _in_an_illusion(mover, to, through)
	var costs := _height_search(from, movement_class, 999, parents, to if stops_there else Vector2i(-99999, -99999), mover)
	var end := to
	if not costs.has(end) or not stops_there:
		end = from
		var cheapest := 999999
		for way in _EIGHT_WAYS:
			var beside: Vector2i = to + way
			if costs.has(beside) and costs[beside] < cheapest and not _in_an_illusion(mover, beside, through):
				cheapest = costs[beside]
				end = beside
	var tiles: Array = [end]
	while tiles.front() != from and parents.has(tiles.front()):
		tiles.push_front(parents[tiles.front()])
	return tiles


## What a step onto `tile` costs whoever is walking: the tile's own cost, twice
## over for somebody who has to squeeze in there.
func _step_cost(tile: Vector2i) -> int:
	var walker = _walking_combatant if not _walking_combatant.is_empty() else combat.get_current_combatant()
	var cost: int = get_tile_cost_for_class(tile, Combat.walking_class(walker))
	if combat.can_squeeze(walker):
		var shape := _stance(walker, tile, walker.position, Combat.walking_class(walker))
		if shape != Vector2i.ZERO and shape != _square_of(walker, _full_size(walker)):
			cost *= 2
	# And twice over again, dragging somebody along (Combat "Dragging").
	return cost * combat.drag_cost(walker) * combat.hem_cost(walker, tile)


func _ready():
	add_to_group(&"tether_board")
	tile_map = get_node("../Terrain/TileMap")
	# Drawn smooth, so zooming does not make its lines blink (CameraController "A smooth floor").
	CameraController.smooth_the_floor(tile_map)
	_set_up_soft_board()
	# The board a pad's pointer moves over - see Pad.
	add_to_group(&"pad_board")
#	controlled_node = tile_map.get_node("Steve")
	# Sized from the map itself (see EncounterDefinition.resolve_playable_region)
	# rather than hard-coded. It used to be a literal Rect2i(0, 0, 36, 21),
	# which silently made everything outside that box unwalkable no matter what
	# the map actually was - already one column and one row short of the 37x22
	# this map paints, and unusable for encounters on differently-sized maps.
	if combat != null and combat.encounter != null:
		_astargrid.region = combat.encounter.resolve_playable_region(tile_map)
	else:
		_astargrid.region = tile_map.get_used_rect()
	_astargrid.cell_size = Grid.TILE_VECTOR
	_astargrid.offset = Grid.HALF_TILE
	_astargrid.board = self
	_astargrid.default_estimate_heuristic = AStarGrid2D.HEURISTIC_CHEBYSHEV
	_astargrid.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ALWAYS
	_astargrid.update()
	
	#build blocking spaces arrays
	for tile in tile_map.get_used_cells(0):
		var tile_blocking = tile_map.get_cell_tile_data(0, tile)
		var blocks = tile_blocking.get_custom_data("Blocks")
		# SEE_THROUGH rides in the same array as the movement classes but is
		# not one, so it is taken out here rather than indexed with them - and
		# a tile carrying nothing else is no obstacle at all, which is why
		# _all_blocking_spaces waits to hear that a class was really listed.
		var stops_somebody = false
		for block in blocks:
			if block == SEE_THROUGH:
				_see_through[tile] = true
				continue
			if block < 0 or block >= _blocking_spaces.size():
				continue
			stops_somebody = true
			_blocking_spaces[block].append(tile)
			_blocking_lookup[block][tile] = true
		if stops_somebody:
			_all_blocking_spaces.append(tile)
	_mark_unpainted_cells_as_blocking()


## Treats every cell inside the grid with no tile painted on it as blocking.
##
## The grid is sized from the TileMap's used *rect*, which is a bounding box -
## so any map that isn't a perfect rectangle leaves holes inside it. Nothing
## builds those cells into _blocking_spaces (that loop only walks cells that
## exist), which left them perfectly walkable: routes were planned straight
## across empty space, and the moment the hover preview asked one of those
## tiles for its movement cost, get_cell_tile_data returned null and
## get_tile_cost crashed on it.
##
## Blocking them fixes that at the source, and does it once here rather than
## needing a null check at every call site: pathfinding, reachability, line of
## sight and area-of-effect all already route through _blocking_spaces, so all
## of them start treating the holes as the edge of the map. Note this includes
## line of sight - you can't see across a gap in the map, which is what you
## want for the outside of a non-rectangular map. If you ever want a hole
## inside the map that units can see across but not walk on, paint it with a
## real tile whose Blocks data lists every movement class instead.
func _mark_unpainted_cells_as_blocking():
	var region = _astargrid.region
	for x in range(region.position.x, region.position.x + region.size.x):
		for y in range(region.position.y, region.position.y + region.size.y):
			var tile = Vector2i(x, y)
			if tile_map.get_cell_tile_data(0, tile) != null:
				continue
			_all_blocking_spaces.append(tile)
			for movement_class in _blocking_spaces.size():
				_blocking_spaces[movement_class].append(tile)
				_blocking_lookup[movement_class][tile] = true


## Reads `tile` of the map again, its tile changed in the fight (Combat.break_tile: a barrel broken, floor now): out of every
## list of what blocks and what is see-through, and back into those its tile now says, and on the walking grid as it is.
func retile(tile: Vector2i):
	for movement_class in _blocking_spaces.size():
		_blocking_spaces[movement_class].erase(tile)
		_blocking_lookup[movement_class].erase(tile)
	_all_blocking_spaces.erase(tile)
	_see_through.erase(tile)
	var data = tile_map.get_cell_tile_data(0, tile)
	var stops_somebody := data == null
	if data == null:
		for movement_class in _blocking_spaces.size():
			_blocking_spaces[movement_class].append(tile)
			_blocking_lookup[movement_class][tile] = true
	else:
		for block in data.get_custom_data("Blocks"):
			if block == SEE_THROUGH:
				_see_through[tile] = true
				continue
			if block < 0 or block >= _blocking_spaces.size():
				continue
			stops_somebody = true
			_blocking_spaces[block].append(tile)
			_blocking_lookup[block][tile] = true
	if stops_somebody:
		_all_blocking_spaces.append(tile)
	elif is_in_bounds(tile) and not _occupied_spaces.has(tile):
		_astargrid.set_point_solid(tile, false)
		_astargrid.set_point_weight_scale(tile, 1)
	queue_redraw()


## Shuts `tile` to whoever walks or rides (Blocks 0 and 2), seen over as water is, or opens it to them: the water's own rules in a
## fight, not the tile's painting (Combat "Water": a deep WaterPatch shut, ice opened). retile reads the painting again. Shut, it is
## in _all_blocking_spaces, so update_points_weight shuts it on the walking grid; opened and stopping nobody, it is out of them, as
## open ground is - left in, that loop would open it on the grid even with somebody standing there.
func shut_to_walkers(tile: Vector2i, shut: bool):
	for movement_class in [0, 2]:
		_blocking_spaces[movement_class].erase(tile)
		_blocking_lookup[movement_class].erase(tile)
		if shut:
			_blocking_spaces[movement_class].append(tile)
			_blocking_lookup[movement_class][tile] = true
	if shut:
		_see_through[tile] = true
		if not _all_blocking_spaces.has(tile):
			_all_blocking_spaces.append(tile)
	elif not _blocking_lookup.any(func(lookup): return lookup.has(tile)):
		_all_blocking_spaces.erase(tile)
		if is_in_bounds(tile) and not _occupied_spaces.has(tile):
			_astargrid.set_point_solid(tile, false)
			_astargrid.set_point_weight_scale(tile, 1)
	queue_redraw()


func combatant_added(_combatant):
	refresh_occupancy()


## Back on their feet (Combat.revive): their tile is taken again.
func combatant_revived(_combatant):
	refresh_occupancy()


## `from` if somebody of `movement_class` could stand there now, or else the
## nearest tile they could - ring by ring outward. For somebody brought back
## where they fell, with somebody else since standing on the spot.
func nearest_free_tile(from: Vector2i, movement_class: int) -> Vector2i:
	for reach in range(0, 12):
		for dx in range(-reach, reach + 1):
			for dy in range(-reach, reach + 1):
				if maxi(absi(dx), absi(dy)) != reach:
					continue
				var tile := from + Vector2i(dx, dy)
				if is_in_bounds(tile) and not _occupied_spaces.has(tile) and not is_tile_blocking(tile, movement_class):
					return tile
	return from


## Whoever a click on `tile` is aimed at while aiming: somebody fallen there,
## for a skill that is aimed at the fallen, or else whoever is standing there.
## {} for nobody.
func aim_subject_at(tile: Vector2i) -> Dictionary:
	if _skill_selected and _technique == null and SkillDatabase.skills[_selected_skill].targets_fallen:
		return combat.fallen_at(tile, aiming_caster().side)
	# Several small ones sharing the tile: whichever the pointer is nearest.
	if combat.combatants_at(tile).size() > 1:
		return combat.nearest_on(tile, _pointed_at())
	var comb = get_combatant_at_position(tile)
	return comb if comb != null else {}


func combatant_died(_combatant):
	refresh_occupancy()


func set_controlled_combatant(combatant: Dictionary):
	# A walk still in the air belongs to a turn that is now over. Left running,
	# _process drags whoever is controlled next along the abandoned path, since
	# there is only one _next_position for everybody.
	end_walk()
	_card_for(null)
	# Somebody fighting for the party but not the player's to command (bought,
	# rebound) is played by the AI, like the other side.
	if combatant.side == 0 and not combatant.get("ai_controlled", false):
		player_turn = true
		_point_pad_at.call_deferred(combatant)
	else:
		player_turn = false
	# In co-op the board is theirs alone whose character this is (Coop).
	Coop.fight_turn(combat.player_of(combatant) if player_turn else Coop.ANYONE)
	controlled_node = combatant.sprite
	# Less a tile for every one owed, run to an ally last round (Combat "Intercept").
	movement = maxi(combat.get_effective_stat(combatant, "movement") + combat.blazed_path_bonus(combatant) - combat.take_walk_owed(combatant), 0)
	if combat.has_restriction(combatant, "prevents_movement") or combat.is_prone(combatant):
		# Crystallised - rooted for the turn, whatever their movement stat says.
		# Lying down, nobody walks, whatever else lets them (Combat "Prone").
		movement = 0
	if _technique != null:
		_technique.clear_aim()
		_technique = null
		combat.game_ui.hide_hit_preview()
	_skill_selected = false
	_off_the_ground_at = NO_TILE
	_attack_target_position = null
	_ally_target_position = null
	_aoe_preview_positions = []
	_range_preview_positions = []
	# Whatever route was drawn under the cursor belonged to whoever was acting a
	# moment ago: it starts on their tile and was checked against their movement
	# class. Left lying around, the next click walks this combatant along it -
	# from the wrong place, through whatever the previous one was allowed to
	# cross. Aim again.
	_path = PackedVector2Array()
	_position_id = 0
	# Their own tile, so a stray frame of _process has nowhere to drag them.
	_next_position = tile_map.map_to_local(combatant.position)
	_previous_position = combatant.position
	update_points_weight()
	refresh_watched_tiles(combatant)
	_remember_turn_start(combatant)
	# The party's turn begins on their own floor (Combat "Heights"); the enemy's
	# is watched wherever they are anyway.
	if player_turn and combat._floored and combat.floor_of(combatant.position) != shown_floor():
		show_floor(combat.floor_of(combatant.position), combatant.position)
	queue_redraw()


## --- Taking a walk back ---
##
## A player can walk back to where their turn began, for as long as the walking
## has changed nothing but where they are standing: no reaction set off on the
## way, no skill or item used, nobody's state touched, no passive switched on or
## off. Combat.board_fingerprint is how "nothing" is measured - taken when the
## turn begins, and compared again before any walk back.
##
## Once something like that has happened it stays happened, but the walking
## after it is as free as the walking before it was. So the point a walk back
## returns to moves up to just after it: walk two tiles, fire the Gun, walk
## three more, and a walk back undoes the three - see settle_undo_point.

var _turn_owner_id := -1
var _turn_start_position := Vector2i.ZERO
var _turn_start_movement := 0
var _turn_start_board := ""
## Whether they were lying down there, and what they kept to get up with (Combat
## "Prone"): a walk back takes lying down or getting up back too.
var _turn_start_prone := false
var _turn_start_kept := -1
## Whether they have lain down or got up since then - down and straight up again
## leaves them as they were, but for the movement it took.
var _stance_changed := false
## How far they had walked there, and whether at all: what asks after a walk (Charge,
## a bonus for standing still) goes by the walk that is left, not one taken back.
var _turn_start_walked := 0
var _turn_start_moved := false
var _prepared_undo := {}

func clear_prepared_undo():
	_prepared_undo = {}


func _remember_turn_start(combatant: Dictionary):
	_turn_owner_id = combatant.get("id", -1)
	_turn_start_position = combatant.position
	_turn_start_movement = movement
	_turn_start_board = combat.board_fingerprint(combatant) if combat != null else ""
	_remember_lying(combatant)


func _remember_lying(combatant: Dictionary):
	_prepared_undo = combatant.readied.duplicate(true) if combat != null and combat.prepared(combatant) else {}
	_turn_start_prone = combat != null and combat.is_prone(combatant)
	_turn_start_kept = combatant.get("movement_left_when_down", -1)
	_stance_changed = false
	_turn_start_walked = combatant.get("walked_this_turn", 0)
	_turn_start_moved = combatant.get("moved_this_turn", false)


## Moves the point a walk back returns to up to here and now, if anything has
## happened since it was set that a walk back cannot take back - a skill or an
## item used, a reaction set off by the step just taken, somebody spotted.
## Called after every step of a walk and after every skill, so it always lands
## just after the thing that happened, with the movement left at that moment.
func settle_undo_point():
	if combat == null or not player_turn:
		return
	var comb = combat.get_current_combatant()
	if comb.get("id", -2) != _turn_owner_id or not comb.get("alive", false):
		return
	var board = combat.board_fingerprint(comb)
	if board == _turn_start_board:
		return
	# Partway through an illusion is no place to walk back to: the next step will do.
	if _passing_tiles(comb).has(comb.position):
		return
	_turn_start_position = comb.position
	_turn_start_movement = movement
	_turn_start_board = board
	_remember_lying(comb)


## Whether the player acting has walked anywhere since the point a walk back
## would return them to - or lain down, or got up.
func has_walked() -> bool:
	if not player_turn or combat == null:
		return false
	var comb = combat.get_current_combatant()
	return comb.get("id", -2) == _turn_owner_id and (comb.position != _turn_start_position or _stance_changed)


## Whether that walk can still be taken back: they are standing still, nothing
## is being aimed or resolved, and the battle is otherwise exactly as it was at
## the point they would go back to.
func can_undo_move() -> bool:
	if not has_walked() or not is_idle() or action_locked or _skill_selected:
		return false
	return combat.board_fingerprint(combat.get_current_combatant()) == _turn_start_board


## Puts the player acting back where their turn began - or just after the last
## thing that cannot be taken back - with the movement they had there. False,
## and nothing done, when it cannot be taken back.
func undo_move() -> bool:
	if not can_undo_move():
		return false
	var comb = combat.get_current_combatant()
	var from: Vector2i = comb.position
	if not _prepared_undo.is_empty():
		comb.readied = _prepared_undo.duplicate(true)
		combat.update_combatants.emit(combat.combatants)
	comb.position = _turn_start_position
	comb.sprite.position = tile_map.map_to_local(_turn_start_position)
	reposition_combatant(from, _turn_start_position)
	# Nothing of the walk left to finish, and no route drawn from where they were.
	_path = PackedVector2Array()
	_position_id = 0
	_previous_position = _turn_start_position
	_next_position = tile_map.map_to_local(_turn_start_position)
	combat.put_back_lying(comb, _turn_start_prone, _turn_start_kept)
	_stance_changed = false
	comb["walked_this_turn"] = _turn_start_walked
	if _turn_start_moved:
		comb["moved_this_turn"] = true
	else:
		comb.erase("moved_this_turn")
	set_movement(_turn_start_movement)
	refresh_watched_tiles(comb)
	combat.update_information.emit("[color=yellow]%s[/color] %s.\n" % [comb.name, "walks back" if from != _turn_start_position else "takes that back"])
	game_ui_refresh()
	queue_redraw()
	# Over a network the other machine walks them back too (Net).
	Net.fight_move(combat, "undo", [])
	return true


## --- Lying down (Combat "Prone") ---


## Whether the player acting can lie down or get up right now: standing still,
## nothing being aimed or resolved.
func can_change_stance() -> bool:
	if combat == null or not player_turn or _skill_selected or action_locked or not is_idle() or a_menu_is_over_the_map():
		return false
	var comb = combat.get_current_combatant()
	return combat.plays_for_party(comb) and (not Coop.on() or Coop.is_local(combat.player_of(comb)))


## The player acting lies down, or gets up. False, and nothing done, when they
## cannot now. Over a network the other machine does the same (Net).
func toggle_prone() -> bool:
	if not can_change_stance():
		return false
	var going_down := not combat.is_prone(combat.get_current_combatant())
	if not change_stance(going_down):
		return false
	Net.fight_move(combat, "prone", [going_down])
	return true


## The one acting lies down or gets up, and everything that shows it follows.
func change_stance(going_down: bool) -> bool:
	var comb = combat.get_current_combatant()
	if not (combat.lie_down(comb) if going_down else combat.get_up(comb)):
		return false
	_stance_changed = true
	_path = PackedVector2Array()
	refresh_watched_tiles(comb)
	game_ui_refresh()
	queue_redraw()
	check_turn_completion.call_deferred()
	return true


## The player acting lands, or takes off again (Combat "Weather"), for nothing. False, and nothing done, when they cannot
## now. Over a network the other machine does the same (Net "land").
func toggle_flight() -> bool:
	if not can_change_stance():
		return false
	var landing: bool = not combat.get_current_combatant().get("landed", false)
	if not change_flight(landing):
		return false
	Net.fight_move(combat, "land", [landing])
	return true


## The one acting lands or takes off, and what shows where they can go follows.
func change_flight(landing: bool) -> bool:
	var comb = combat.get_current_combatant()
	if not (combat.land(comb) if landing else combat.take_off(comb)):
		return false
	_path = PackedVector2Array()
	game_ui_refresh()
	queue_redraw()
	return true


## Recomputes where the enemy can see, for a hidden player about to move - or
## for one deciding whether to hide in the first place.
##
## Only for those two: it is expensive, and it is only worth drawing for
## somebody who has something to lose by stepping into it. Anybody else gets an
## empty list and nothing drawn - somebody invisible too, whom being looked at
## does not find: lost in the dark they are out of sight whatever looks, and seen
## on any tile once they step out of it (the designer, 2026-12-10).
##
## Whoever watches is whoever the rules say can spot them (Combat.is_seen_by_opponents):
## creatures, and never a thing of the other side's - a sacred tree, a keg.
func refresh_watched_tiles(combatant: Dictionary):
	_watched_tiles = []
	if combatant.is_empty() or combatant.side != 0:
		return
	if not _previewing_hide and (not combat.is_hidden(combatant) or combat.is_invisible(combatant)):
		return
	var watchers := []
	for index in combat.groups[Combat.Group.ENEMIES]:
		if combat.combatants[index].alive:
			watchers.append(combat.combatants[index])
	if watchers.is_empty():
		return
	var region: Rect2i = _astargrid.region
	for y in range(region.position.y, region.end.y):
		for x in range(region.position.x, region.end.x):
			var tile := Vector2i(x, y)
			if is_tile_blocking(tile, combatant.movement_class):
				# Nowhere they could stand anyway.
				continue
			for watcher in watchers:
				if combat.sees_tile(watcher, tile):
					_watched_tiles.append(tile)
					break


## Tiles made unwalkable by Fear on the current combatant, so they can be
## released again once the fear passes or someone else's turn begins. Nothing
## else in update_points_weight would clear them, since they're neither
## occupied nor blocking terrain.
var _fear_blocked: Array = []
## The tiles _weigh_hemmed_tiles weighed twice, to weigh once again.
var _hem_weighted: Array = []
## Whether the grid was last fitted to somebody bigger than a tile, whose
## closing of open ground the next update has to undo first.
var _big_fitted := false


func update_points_weight():
	var current_comb = combat.get_current_combatant()
	_astargrid.ground = Combat.walking_class(current_comb)
	# Release last turn's fear tiles before anything else re-decides the grid.
	for tile in _fear_blocked:
		_astargrid.set_point_weight_scale(tile, 1)
		_astargrid.set_point_solid(tile, false)
	_fear_blocked.clear()
	# Somebody bigger than a tile closed every point their square did not fit
	# (_fit_points_to_big) - open ground included, which nothing below revisits.
	# Left closed, whoever came after them could not walk anywhere at all: the
	# party after a golem's turn could only step onto a tile somebody had just
	# left. Opened again here, for the rest of this to re-decide.
	if _big_fitted:
		var region: Rect2i = _astargrid.region
		for y in range(region.position.y, region.end.y):
			for x in range(region.position.x, region.end.x):
				_astargrid.set_point_solid(Vector2i(x, y), false)
				_astargrid.set_point_weight_scale(Vector2i(x, y), 1)
		_big_fitted = false
	# What is nothing to them they walk through (Combat "Seen through, one by one").
	var passing: Dictionary = _passing_tiles(current_comb)
	#Update occupied spaces for flying units
	for point in _occupied_spaces:
		if point == current_comb.position:
			# Never block the active combatant's own tile - that's their
			# pathfinding start point, and a solid start point means no
			# path can ever be found at all.
			_astargrid.set_point_weight_scale(point, 1)
			_astargrid.set_point_solid(point, false)
		elif passing.has(point):
			_astargrid.set_point_weight_scale(point, 1)
			_astargrid.set_point_solid(point, false)
		else:
			_astargrid.set_point_weight_scale(point, INF)
			_astargrid.set_point_solid(point, true)
	#Update point weights for blocking spaces - visit each tile once even if
	#it blocks more than one movement class, using the same is_tile_blocking()
	#check skills use, so movement and skills can never disagree.
	#
	# Never the tile the active combatant stands on, though, even ground they
	# could not walk onto - shoved, thrown or set down there. A solid start
	# point means no path can be found at all: they would plan a step and a
	# swing, take neither, and swing at nothing from where they stood.
	var standing_on: Array = Combat.tiles_of(current_comb)
	for space in _all_blocking_spaces:
		if is_tile_blocking(space, Combat.walking_class(current_comb)) and not space in standing_on:
			_astargrid.set_point_weight_scale(space, INF)
			_astargrid.set_point_solid(space, true)
		else:
			_astargrid.set_point_weight_scale(space, 1)
			_astargrid.set_point_solid(space, false)
	# What they walk straight through, burning, is open to them (Combat "Things that break": Burn Through, Shoulder Through).
	for tile in combat.bursts_for(current_comb):
		if is_in_bounds(tile):
			_astargrid.set_point_weight_scale(tile, 1)
			_astargrid.set_point_solid(tile, false)
	# Somebody bigger or smaller than a tile goes only where they fit.
	if Combat.footprint(current_comb) != Vector2i.ONE:
		_fit_points_to_big(current_comb)
		_big_fitted = true
	elif Sizes.shares(current_comb.get("size", Sizes.Size.HUMAN)):
		_fit_points_to_small(current_comb)
	_apply_fear_restrictions(current_comb)
	_apply_false_ground(current_comb)
	_weigh_hemmed_tiles(current_comb)


## Routes around the ground that costs the current combatant twice where that is
## cheaper - hemmed in (Combat "Hemmed In and Exposed"), costly zones and things,
## deep snow, shallow water (Combat.twice_as_dear) - weighed twice on the
## pathfinding grid, as they are paid for.
func _weigh_hemmed_tiles(current_comb: Dictionary):
	for tile in _hem_weighted:
		if not _astargrid.is_point_solid(tile):
			_astargrid.set_point_weight_scale(tile, 1)
	_hem_weighted.clear()
	for tile in combat.twice_as_dear(current_comb):
		if is_in_bounds(tile) and not _astargrid.is_point_solid(tile):
			_astargrid.set_point_weight_scale(tile, 2)
			_hem_weighted.append(tile)
	# Of two ways as dear, the one clear of fire and spikes: every anchor with a tile of theirs on it.
	var shape: Vector2i = Combat.footprint(current_comb)
	var weighed := {}
	for tile in combat.tiles_that_hurt(current_comb):
		for dy in shape.y:
			for dx in shape.x:
				var anchor: Vector2i = tile - Vector2i(dx, dy)
				if not weighed.has(anchor) and is_in_bounds(anchor) and not _astargrid.is_point_solid(anchor):
					weighed[anchor] = true
					_astargrid.set_point_weight_scale(anchor, _astargrid.get_point_weight_scale(anchor) + HURTING_WEIGHT)
					_hem_weighted.append(anchor)


## Closes off the ground they take for deadly (Combat "False Ground"), as Fear closes tiles off: the
## anchors from which any tile of theirs would be on it.
func _apply_false_ground(current_comb: Dictionary):
	var shape: Vector2i = Combat.footprint(current_comb)
	for tile in combat.false_ground_for(current_comb):
		for dy in shape.y:
			for dx in shape.x:
				var anchor: Vector2i = tile - Vector2i(dx, dy)
				if is_in_bounds(anchor) and anchor != current_comb.position and not _astargrid.is_point_solid(anchor):
					_astargrid.set_point_weight_scale(anchor, INF)
					_astargrid.set_point_solid(anchor, true)
					_fear_blocked.append(anchor)


## Closes off every tile nearer to the current combatant's nearest enemy than
## the one they're standing on, for as long as Fear holds them.
##
## Done on the pathfinding grid rather than by refusing the move afterwards, so
## routes simply go around - and, the real point, the blue movement preview
## only ever offers destinations they're allowed to take. Refusing after the
## click would leave the player guessing which part of the route was the
## problem.
##
## This runs again after every step of a move, so the rule is strictly "never
## reduce the distance": backing away raises the bar behind you rather than
## letting them return to where they started.
func _apply_fear_restrictions(current_comb: Dictionary):
	if combat == null or not combat.has_restriction(current_comb, "prevents_approach"):
		return
	var nearest = combat.find_nearest_enemy_of(current_comb)
	if nearest.is_empty():
		return
	var limit = combat.get_position_distance(current_comb.position, nearest.position)
	var region = _astargrid.region
	for x in range(region.position.x, region.position.x + region.size.x):
		for y in range(region.position.y, region.position.y + region.size.y):
			var tile = Vector2i(x, y)
			if tile == current_comb.position:
				# Never close off the tile they're standing on - a solid start
				# point means no path can be found at all.
				continue
			if combat.get_position_distance(tile, nearest.position) >= limit:
				continue
			if _astargrid.is_point_solid(tile):
				continue # already unwalkable for another reason; leave it be
			_astargrid.set_point_weight_scale(tile, INF)
			_astargrid.set_point_solid(tile, true)
			_fear_blocked.append(tile)

func get_distance(point1: Vector2i, point2: Vector2i):
	return absi(point1.x - point2.x) + absi(point1.y - point2.y)


var _arrived = true

var _path : PackedVector2Array

var _next_position

var _position_id = 0

var move_speed = Grid.tiles(3.0)

var _previous_position : Vector2i

var _processing_step := false

## True while the game is legitimately parked waiting for a person to answer
## something - the reaction prompt, currently. The movement safety timeouts
## stop counting while it is set: they exist to catch a coroutine that has
## genuinely hung, and someone taking thirty seconds over a decision is not
## that. Without this a slow answer would trip the step-arrival timeout and
## orphan the move that is waiting on it.
## True while a reaction prompt is genuinely up and waiting for an answer. The
## movement timeouts below stop counting while it is, since a person taking
## twenty seconds to decide must not look like a hung coroutine.
##
## Asked of the prompt itself rather than kept as a flag Combat sets and clears
## around its await. A flag left true - by an await that never returns, a
## battle ending mid-question, anything - would switch off both safety nets for
## good, turning a recoverable stall into exactly the permanent lockup they
## exist to prevent. Derived state cannot be left behind.
func waiting_on_player() -> bool:
	return combat != null and combat.reaction_prompt != null and combat.reaction_prompt.is_asking()

## Timeout safety net for the _processing_step lock specifically: if
## _handle_step_arrival() (most likely something inside a reactive-skill
## chain it triggers) never actually completes, _processing_step would stay
## true forever - and since _process()'s very first line is "if
## _processing_step: return", that's not just this one move failing, it's
## ALL future movement for EVERY combatant permanently locked out for the
## rest of the game. This force-unlocks it after a generous wait regardless,
## leaving the original hung coroutine as an orphaned no-op rather than a
## permanent lockup.
const STEP_ARRIVAL_TIMEOUT = 15.0

## Set true by _run_step_arrival_and_flag() the moment _handle_step_arrival()
## genuinely returns. Deliberately a member variable rather than a local
## flipped by a captured lambda: GDScript lambdas capture locals BY VALUE, so
## assigning to a captured local inside one only ever writes the lambda's own
## private copy and never reaches the enclosing scope (Godot flags this as the
## CONFUSABLE_CAPTURE_REASSIGNMENT warning). That's exactly what this used to
## do - which meant the timeout below could never observe completion and so
## fired on *every single* movement step, holding _processing_step true for
## its full 15 seconds each time and, since _process()'s first line is
## "if _processing_step: return", freezing all movement for every combatant.
## Only one step arrival is ever in flight at a time (_processing_step itself
## guarantees that), so a single shared flag is safe here.
var _step_arrival_finished := false
## Whether the last step ended with the walker shoved somewhere else by what it set off (_handle_step_arrival).
var _shoved_off_the_way := false

func _process(delta):
	_keep_the_threads()
	_keep_raised_caltrops()
	_keep_other_pointing(delta)
	_fade_the_grid(delta)
	_keep_reach_lines_wide()
	_play_early_click()
	# A bar still showing what its health has just done (_note_health).
	if _bars_changing:
		queue_redraw()
	# The floor on the screen changed (the view moved): who is on another one is
	# drawn afresh.
	if combat != null and combat._floored and shown_floor() != _drawn_floor:
		queue_redraw()
	if _processing_step:
		# A reactive skill triggered by this exact step is still resolving
		# (its animation is playing) - do nothing further until it's done,
		# rather than letting Godot's normal per-frame call re-enter this
		# mid-step and process the same arrival twice.
		return
	if _arrived == false:
		# Hopping up or down a floor: the walk waits for the landing.
		if _hop_hold > 0.0:
			_hop_hold -= delta
			return
		if controlled_node.position.distance_to(_next_position) > Grid.TILE_SIZE * 2.0:
			# Up or down a floor (Combat "Heights"): there at once, and the view
			# with them, rather than walked across the map between the two.
			var camera = combat.camera if combat != null else null
			if camera != null and is_instance_valid(camera) and not camera.is_following():
				camera.position += _next_position - controlled_node.position
				camera.clamp_to_map()
			controlled_node.position = _next_position
			if _floor_hop != CombatantSprite.Hop.NONE and controlled_node.has_method("hop"):
				controlled_node.hop(_floor_hop, FLOOR_HOP_SECONDS)
				_floor_hop = CombatantSprite.Hop.NONE
				_hop_hold = FLOOR_HOP_SECONDS
				return
		_face_along_the_walk()
		_walk_the_step(delta)
		if controlled_node.position.distance_to(_next_position) < 1:
			_processing_step = true
			_run_step_arrival_with_timeout()


## A frame of the walk. Straight along the line from tile to tile, as far as anything that counts is concerned; on the screen, on a
## curve through those tiles (_walk_curve), which comes to each tile as the straight line does. Headless, or catching up, only the line.
var _step_straight := Vector2.ZERO
var _step_began := -1


func _walk_the_step(delta: float):
	var piece: int = _position_id - 1
	if not MoveFeel.shown() or piece < 0 or _position_id >= _path.size() or _path[_position_id] != _next_position:
		controlled_node.position = advance_towards(controlled_node.position, _next_position, delta * move_speed)
		return
	if _step_began != _position_id or _step_straight.distance_to(_path[piece]) > _path[piece].distance_to(_next_position):
		_step_began = _position_id
		_step_straight = _path[piece]
	_step_straight = advance_towards(_step_straight, _next_position, delta * move_speed)
	var whole: float = maxf(_path[piece].distance_to(_next_position), 1.0)
	var t: float = clampf(_path[piece].distance_to(_step_straight) / whole, 0.0, 1.0)
	controlled_node.position = _next_position if t >= 1.0 else _walk_curve(piece, t)


## One frame of walking along the line to the next waypoint, never overshooting
## it: once the waypoint is within a single frame's travel, land exactly on it.
##
## The clamp is what makes arrival certain rather than lucky. Moving a fixed
## step every frame and waiting to be within a pixel only terminates if the
## distance happens to divide nearly evenly by the step - and it doesn't for a
## diagonal. At 60fps a frame covers 9.6px; a straight tile is 192px, which is
## exactly 20 frames, but a diagonal is 271.5px, which leaves 2.7px over. That
## last frame jumps 2.7px past the waypoint, the next jumps 6.9px back, and it
## bounces between the two forever without ever coming within a pixel. Movement
## then hangs mid-step with the walk animation still playing, and because
## _process() bails out while a step is in flight, nobody else can move either.
## Turns the walker to face where they are going.
##
## Exploration has always done this; combat set a sprite's facing once when it
## was built and never again, so a combatant crossing the map leftwards walked
## there backwards. Only a sideways component turns anybody - walking straight
## up or down leaves them facing as they were, rather than snapping to a side.
func _face_along_the_walk():
	if controlled_node == null or not controlled_node.has_method("set_facing"):
		return
	var sideways = _next_position.x - controlled_node.position.x
	if absf(sideways) < 0.5:
		return
	controlled_node.set_facing(sideways < 0.0)


static func advance_towards(from: Vector2, to: Vector2, step: float) -> Vector2:
	var remaining := to - from
	if remaining.length() <= step:
		return to
	return from + remaining.normalized() * step


func _run_step_arrival_with_timeout():
	_step_arrival_finished = false
	_run_step_arrival_and_flag()
	var elapsed = 0.0
	while not _step_arrival_finished and elapsed < STEP_ARRIVAL_TIMEOUT:
		if not still_in_a_battle():
			_processing_step = false
			return
		await get_tree().process_frame
		if not still_in_a_battle():
			_processing_step = false
			return
		if not waiting_on_player():
			elapsed += get_process_delta_time()
	if not _step_arrival_finished:
		push_warning("_handle_step_arrival didn't finish within %s seconds - force-unlocking movement processing anyway. This is a real bug worth reporting, ideally with repro steps." % STEP_ARRIVAL_TIMEOUT)
	_processing_step = false


func _run_step_arrival_and_flag():
	# What a step sets off - reactions, being seen - goes by what is there, even
	# in the middle of an AI's turn (Combat.ai_believes).
	var believed: bool = combat.ai_believes
	combat.ai_believes = false
	await _handle_step_arrival()
	combat.ai_believes = believed
	_step_arrival_finished = true


func _handle_step_arrival():
	if not _walking_combatant.is_empty() \
			and not is_same(_walking_combatant, combat.get_current_combatant()):
		# This step belongs to a turn that has already ended. Writing it now
		# would move whoever is acting instead - they share one _next_position -
		# and leave the original walker stranded between two tiles.
		end_walk()
		return
	var old_position = _previous_position
	controlled_node.position = _next_position
	var new_position: Vector2i = tile_map.local_to_map(_next_position)
	var mover = _walking_combatant if not _walking_combatant.is_empty() \
			else combat.get_current_combatant()
	var was_up: bool = mover.get("up", false)
	# Dragging somebody costs this step twice over (Combat "Dragging") - priced
	# before the drag, for whoever was held as the step began.
	var dragging: int = combat.drag_cost(mover)
	# Twice as dear near anybody hemming them in (Combat "Hemmed In and Exposed").
	var hemmed: int = combat.hem_cost(mover, new_position)
	if combat.prepared(mover) and old_position != new_position:
		combat.drop_readied(mover, "walked")
	mover.position = new_position
	# Burning through what stood there - broken, gone off, or shouldered aside (Combat "Things that break").
	combat.burst_through(mover, new_position, new_position - Vector2i(old_position))
	# Walked this turn (Momentum - Combat "Progression"), and how far (Leading
	# Charge - Combat "The paths").
	mover["moved_this_turn"] = true
	mover["walked_this_turn"] = mover.get("walked_this_turn", 0) + 1
	_previous_position = new_position
	# Squeezed in, or out into room again (Combat "Squeezing").
	var squeezing: bool = combat.fit_to_room(mover)
	# Whoever they have hold of comes after them - said once a walk.
	if combat.drag_held(mover, not _dragged_this_walk):
		_dragged_this_walk = true
	refresh_occupancy()
	# Up onto high ground or down off it, up a floor or down one - said.
	if combat.heights_in_play() or combat.climbs_anywhere(mover):
		combat.note_height_step(mover, old_position, new_position, was_up)
	update_points_weight()
	# Walked away from somebody they had hold of, they let go (Grab).
	combat.check_holds()
	# Where they stand before what the step sets off, which may shove them away from it.
	var stood: Vector2i = mover.position
	await combat.check_reactive_skills(mover, old_position, new_position)
	# Into a zone or out of one (Combat "Zones").
	combat.sync_zones()
	# Through an illusion, in front of whoever is looking (Combat "Seen through, one by one").
	combat.illusions_stepped_through(mover)
	# Onto ground that hurts whoever treads it, each step again.
	combat.blaze_where_they_walk(mover, new_position)
	combat.zones_under_step(mover, new_position, Vector2i(old_position))
	# Somebody who looks dead, walking (Combat "Unnoticed until they act").
	combat.step_gives_away(mover)
	# Onto a trap of the other side's (Combat "Traps"): held fast, and the walk is over - or the end of them, if it bursts.
	var sprung: bool = mover.alive and combat.spring_trap(mover, new_position)
	if combat.wind_trial():
		await combat.check_prepared()
	if not mover.alive:
		# Felled mid-walk: by what the step set off, the ground or a trap. Stop here rather than animating somebody down further
		# along their path. Whoever is waiting on the walk sees to their turn (ai_move; Combat "Felled on their own turn"); walked
		# by the player's own hand, here or on the other machine, nobody is, and it is handed on here. Deferred - see the note below.
		_path = []
		finished_move.emit()
		_arrived = true
		if not _walk_is_awaited:
			combat.hand_on_if_felled.call_deferred(mover)
		return
	if sprung:
		movement = 0
		refresh_occupancy()
		update_points_weight()
		settle_undo_point()
		_path = []
		finished_move.emit()
		_arrived = true
		controlled_node.position = combat.sprite_point(mover)
		controlled_node.play_idle()
		check_turn_completion.call_deferred()
		return
	if combat.is_held(mover):
		# Grabbed on the way out (Grab): dragged back, and the walk is over.
		# What was left of it comes back if they break free this turn.
		mover["movement_left_when_grabbed"] = maxi(movement - get_tile_cost(new_position) * (2 if squeezing else 1) * dragging * hemmed, 0)
		movement = 0
		refresh_occupancy()
		update_points_weight()
		settle_undo_point()
		_path = []
		finished_move.emit()
		_arrived = true
		controlled_node.position = combat.sprite_point(mover)
		controlled_node.play_idle()
		check_turn_completion.call_deferred()
		return
	# Shoved off the way by what the step set off (Tremor, water that sweeps along): the way drawn does not start where they are
	# now, and the next step of it would take them back over whatever lies between, for the price of a tile. The step is paid for
	# and the walk ends there, with the rest of it still theirs: the player says where to go, and the AI goes on from there (ai_move).
	_shoved_off_the_way = mover.position != stood
	if _shoved_off_the_way:
		refresh_occupancy()
		update_points_weight()
		controlled_node.position = combat.sprite_point(mover)
	# Somebody may have just walked into view, or walked into somebody's view.
	# Stopping here is the point of it: the reveal is worth seeing rather than
	# happening somewhere in the middle of a run, and whoever was walking gets
	# to decide what to do now that there is somebody on the map who was not
	# there a moment ago.
	if not combat.reveal_anyone_now_seen().is_empty() or _shoved_off_the_way:
		movement -= get_tile_cost(new_position) * (2 if squeezing else 1) * dragging * hemmed
		settle_undo_point()
		_path = []
		finished_move.emit()
		_arrived = true
		controlled_node.play_idle()
		check_turn_completion.call_deferred()
		return
	# Pay for the tile just entered (not the one left behind), and only
	# continue if the *next* waypoint - not this one again - is actually
	# affordable. Squeezed in, twice over.
	movement -= get_tile_cost(new_position) * (2 if squeezing else 1) * dragging * hemmed
	# A reaction this step set off is behind them now: a walk back stops here.
	settle_undo_point()
	if _position_id < _path.size() - 1 and movement > 0 and _step_cost(tile_map.local_to_map(_path[_position_id + 1])) <= movement:
		_position_id += 1
		_next_position = _path[_position_id]
		_begin_step()
	else:
		finished_move.emit()
		_arrived = true
		controlled_node.play_idle()
		# A run of three tiles or more stopping beside the other side skids (MoveFeel "A rush that stops").
		MoveFeel.charge_stops(combat, mover, _position_id, Vector2(new_position - old_position))
		# Deferred rather than called directly (awaited or not): once
		# _arrived is true, this step's own processing is genuinely
		# finished, and _processing_step (which guards _process() against
		# re-entering mid-step) has nothing left to protect here.
		# advance_turn() can now await an entire subsequent enemy turn
		# (correctly, since a previous fix closed a race where it didn't) -
		# holding this step's lock for that whole duration would block all
		# movement, for everyone, until it's done. call_deferred() genuinely
		# decouples this from _handle_step_arrival's own coroutine, letting
		# it return and release the lock immediately, rather than relying on
		# unawaited-call semantics that may behave unexpectedly when called
		# from a function that's itself mid-coroutine.
		check_turn_completion.call_deferred()


func set_movement(value):
	if value > 0 and combat != null and combat.trial != null and combat.current_combatant >= 0 and combat.current_combatant < combat.combatants.size() and combat.get_current_combatant().has("trial_endure"):
		value = 0
	movement = value
	movement_changed.emit(value)


## Auto-ends the turn once movement AND the one skill for this turn are both
## spent. Only movement can run out here (skill use is handled in
## Combat.use_skill) - this covers the case of moving after already having
## used the skill.
func check_turn_completion():
	if player_turn and not combat.can_still_walk(combat.get_current_combatant()) and not combat.has_action_left(combat.get_current_combatant()):
		await combat.advance_turn()
	elif player_turn:
		# Still something to do, but the walk is over - re-enable the skill
		# buttons that were locked out while the combatant was moving.
		game_ui_refresh()


## Whether the controlled combatant is standing still - not mid-walk. The HUD
## uses this to keep skills unselectable while someone is moving.
func is_idle() -> bool:
	return _arrived and not _processing_step


func game_ui_refresh():
	if combat != null and combat.game_ui != null and combat.game_ui.has_method("refresh_action_buttons"):
		combat.game_ui.refresh_action_buttons()


func get_movement():
	return movement


const tiles_to_check = [
	Vector2i.RIGHT,
	Vector2i.UP,
	Vector2i.LEFT,
	Vector2i.DOWN
]
func ai_process(target_position: Vector2i):
	#find nearest non-solid, unoccupied tile to target_position
	for tile in tiles_to_check:
		var candidate = target_position + tile
		# Off the edge of the map there is nothing to ask the grid about.
		if not is_in_bounds(candidate) or candidate in _occupied_spaces:
			continue
		if !_astargrid.get_point_weight_scale(candidate) > 999999:
			await ai_move(candidate)
			return
	# Every approach tile is occupied or blocked - nothing to move to, so
	# there's nothing to wait for either.


## Timeout safety net: movement getting stuck and never setting _arrived
## true isn't supposed to be possible, but if some edge case manages it
## anyway, this guarantees the AI turn using this can't freeze the whole
## game waiting forever - it just continues regardless, with a warning
## logged for diagnosing what actually happened. Polls _arrived directly
## (the same flag _process()/_handle_step_arrival() themselves set) rather
## than waiting on the finished_move signal, so this can't be affected by
## any signal-connection-timing subtlety - only the actual state matters.
const AI_MOVE_TIMEOUT = 10.0

## Whether whoever is playing the turn waits on the walk under way (ai_move), and so hands the turn on should it be the end of the
## walker; a walk by the player's own hand, here or on the other machine, nobody waits on (Combat "Felled on their own turn").
var _walk_is_awaited := false


func ai_move(target_position: Vector2i):
	# Nobody who is down walks on, whatever whoever plays them still had in mind for them.
	var walker: Dictionary = combat.get_current_combatant()
	if not walker.get("alive", false):
		return
	await _ai_walk_to(target_position)
	# Shoved off the way by what a step set off: on from there by a way of its own, with what is left of their walk. Each time
	# round has paid for a step at the least, so it ends.
	while _shoved_off_the_way and still_in_a_battle() and is_same(walker, combat.get_current_combatant()) and walker.get("alive", false) \
			and movement > 0 and walker.position != target_position and not combat.has_restriction(walker, "prevents_movement"):
		await _ai_walk_to(target_position)


func _ai_walk_to(target_position: Vector2i):
	_shoved_off_the_way = false
	var current_position = tile_map.local_to_map(controlled_node.position)
	find_path(target_position)
	_walk_is_awaited = true
	move_on_path(current_position)
	var elapsed = 0.0
	while not _arrived and elapsed < AI_MOVE_TIMEOUT:
		if not still_in_a_battle():
			return
		await get_tree().process_frame
		if not still_in_a_battle():
			# The battle was left while this enemy was still walking. There is no
			# tree to wait on and nothing to walk to.
			return
		if not waiting_on_player():
			elapsed += get_process_delta_time()
	if not _arrived:
		push_warning("ai_move to %s (from %s) didn't finish within %s seconds - continuing anyway. This is a real bug worth reporting, ideally with repro steps." % [target_position, current_position, AI_MOVE_TIMEOUT])
		push_warning("  diagnostic: _path.size()=%s _path=%s _arrived=%s _position_id=%s _next_position=%s controlled_node.position=%s _processing_step=%s" % [_path.size(), _path, _arrived, _position_id, _next_position, controlled_node.position, _processing_step])


func find_path(tile_position: Vector2i):
	var current_position = tile_map.local_to_map(controlled_node.position)
	if not is_in_bounds(tile_position):
		# The cursor is off the map entirely - easy to do, since at full zoom-out
		# the viewport is larger than the map. There's nowhere to path to, and
		# asking AStarGrid2D about a point outside its region is an error in its
		# own right, so stop before doing either.
		_path = PackedVector2Array()
		queue_redraw()
		return
	# High ground and floors walk by their own rules ("Heights"), which also
	# find the nearest tile they can stand on when the one asked for is not.
	var walker = combat.get_current_combatant() if combat != null else {}
	if _height_pathing(Combat.walking_class(walker), walker):
		_path = PackedVector2Array(_height_path(current_position, tile_position, Combat.walking_class(walker), walker).map(
			func(tile): return tile_map.map_to_local(tile)))
		queue_redraw()
		return
	if _astargrid.get_point_weight_scale(tile_position) > 999999 or (combat != null and _passing_tiles(walker).has(tile_position)):
		# The destination is occupied or blocked (e.g. clicking directly on
		# a combatant to move adjacent to them instead) - step back one tile
		# from it, along the actual direction from current_position, rather
		# than landing on it directly. Previously this used four independent
		# if-checks that overwrote each other, which only ever produced a
		# single cardinal direction (RIGHT/LEFT/UP/DOWN) even for a diagonal
		# move - silently redirecting to the wrong tile entirely whenever
		# both an x and a y check were true.
		var delta = tile_position - current_position
		var step = Vector2i(sign(delta.x), sign(delta.y))
		tile_position -= step
	_path = _astargrid.get_point_path(current_position, tile_position)
	queue_redraw()


func move_player():
	var current_position = tile_map.local_to_map(controlled_node.position)
	var _path_size = _path.size()
	if _path_size > 1 and tile_map.local_to_map(_path[0]) != current_position:
		# A route that does not start where this combatant is standing was drawn
		# for somebody else. Clearing it on every turn change should mean this
		# never happens; it is checked here as well because the cost of being
		# wrong is a combatant walking through walls, and the cost of the check
		# is one comparison per click.
		_path = PackedVector2Array()
		queue_redraw()
		return
	if _path_size > 1 and movement > 0:
		# Over a network the other machine walks the same way (Net).
		Net.fight_move(combat, "walk", [Array(_path).map(func(point): return tile_map.local_to_map(point))])
		_walk_is_awaited = false
		move_on_path(current_position)


## Walks whoever is acting along `tiles` - a walk made on the other machine,
## played here (Net).
func walk_along(tiles: Array):
	_path = PackedVector2Array(tiles.filter(func(tile): return tile is Vector2i).map(func(tile): return tile_map.map_to_local(tile)))
	_walk_is_awaited = false
	move_on_path(tile_map.local_to_map(controlled_node.position))


## Whether whoever is acting may end their move on `tile`.
##
## Fear stops them closing on their nearest enemy - they can hold where they
## are or back away, but not advance. Only the destination is checked, not
## every step of the route, so a path that curves in and back out is allowed;
## that's a deliberate simplification rather than an oversight.
func can_move_to(tile: Vector2i) -> bool:
	var mover = combat.get_current_combatant()
	if mover.movement_class == 1 and tile != mover.position and not combat.room_for(mover, tile):
		return false
	# Walking by the rules of heights, or squeezing: wherever they could stand -
	# squeezed, or up on high ground - as the walk found it.
	if _height_pathing(Combat.walking_class(mover), mover):
		if tile != mover.position and _stance(mover, tile, mover.position, Combat.walking_class(mover)) == Vector2i.ZERO:
			return false
		return combat.fear_allows(mover, tile)
	# Somebody bigger or smaller than a tile ends a move only where they fit -
	# a flier passes over others, and must still come down somewhere clear.
	if (Combat.footprint(mover) != Vector2i.ONE or Sizes.shares(mover.get("size", Sizes.Size.HUMAN))) \
			and tile != mover.position and not combat.room_for(mover, tile):
		return false
	return combat.fear_allows(mover, tile)


## Whoever is mid-walk, so a step that lands after their turn has passed is
## not written onto whoever happens to be acting by then.
var _walking_combatant: Dictionary = {}
## Whether this walk has dragged anybody yet, so the log says it once.
var _dragged_this_walk := false


## Ends whatever walk is in flight and puts the walker down on the tile the
## game says they are on.
##
## Movement slides a sprite between tile centres while position holds the last
## tile actually reached, so a walk abandoned mid-stride leaves a body drawn
## between two tiles. Targeting compares a click against position, never
## against the sprite - so that body is visible, alive, and impossible to
## click, which is exactly how this showed itself.
func end_walk():
	var walker = _walking_combatant
	_walking_combatant = {}
	_path = PackedVector2Array()
	_position_id = 0
	_arrived = true
	_hop_hold = 0.0
	_floor_hop = CombatantSprite.Hop.NONE
	if walker.is_empty() or not walker.get("alive", false):
		return
	var sprite = walker.get("sprite", null)
	if sprite == null or not is_instance_valid(sprite):
		return
	sprite.position = tile_map.map_to_local(walker.position)
	if sprite.has_method("end_hop"):
		sprite.end_hop()
	if sprite.has_method("play_idle"):
		sprite.play_idle()


## --- Hops ---
##
## Up onto high ground or down off it, up a floor or down one, whoever walks
## hops (CombatantSprite.hop): over the step, for one along a floor; in place as
## they arrive, the walk held for it, for one between floors, which is snapped.

const FLOOR_HOP_SECONDS := 0.4

## What is left of the hold for a hop between floors.
var _hop_hold := 0.0
## The hop for the step being walked, if it goes between floors - played once
## the walk has snapped there (_process).
var _floor_hop: int = CombatantSprite.Hop.NONE


## A step from the walker's tile to `_next_position` begins: the hop for it, if
## it is one.
func _begin_step():
	_hop_hold = 0.0
	_floor_hop = CombatantSprite.Hop.NONE
	# Heard, as each step begins (Footsteps): not while a fight is caught up on.
	if controlled_node != null and not Net.catching_up():
		Footsteps.step(controlled_node.global_position, false, controlled_node)
	if _walking_combatant.is_empty() or controlled_node == null or not controlled_node.has_method("hop"):
		return
	var kind := hop_for(_walking_combatant, tile_map.local_to_map(controlled_node.position), tile_map.local_to_map(_next_position))
	var snapped := controlled_node.position.distance_to(_next_position) > Grid.TILE_SIZE * 2.0
	if kind == CombatantSprite.Hop.FLOOR_UP or kind == CombatantSprite.Hop.FLOOR_DOWN:
		if snapped:
			_floor_hop = kind
		else:
			# Floors laid out side by side: walked across, so hopped across.
			controlled_node.hop(CombatantSprite.Hop.UP if kind == CombatantSprite.Hop.FLOOR_UP else CombatantSprite.Hop.DOWN,
				controlled_node.position.distance_to(_next_position) / move_speed)
	elif kind != CombatantSprite.Hop.NONE:
		# Onto raised ground or off it: the drawing goes from the one height to the other (Depth), where anything is drawn.
		var to_lift := -1.0
		if combat.depth_view != null and is_instance_valid(combat.depth_view):
			to_lift = combat.depth_view.height_at(tile_map.local_to_map(_next_position)) if kind == CombatantSprite.Hop.UP else 0.0
		controlled_node.hop(kind, controlled_node.position.distance_to(_next_position) / move_speed, to_lift)


## The hop (CombatantSprite.Hop) `mover` makes stepping from `from` to `to`: up
## or down a floor; onto high ground or off it, for anybody a tile big who walks
## and climbs (a flier flies over it, and the big step over it).
func hop_for(mover: Dictionary, from: Vector2i, to: Vector2i) -> int:
	if combat == null or mover.has("riding") or mover.has("object"):
		return CombatantSprite.Hop.NONE
	var before: int = combat.floor_of(from)
	var after: int = combat.floor_of(to)
	if before != after and before >= 0 and after >= 0:
		return CombatantSprite.Hop.FLOOR_UP if combat.floor_level(to) > combat.floor_level(from) else CombatantSprite.Hop.FLOOR_DOWN
	if mover.get("movement_class", 0) == 1 or Combat.footprint(mover) != Vector2i.ONE:
		return CombatantSprite.Hop.NONE
	if not combat.heights_in_play() and not combat.climbs_anywhere(mover):
		return CombatantSprite.Hop.NONE
	var high_before: bool = combat.is_high(from)
	var high_after: bool = combat.is_high(to)
	if high_after and not high_before:
		return CombatantSprite.Hop.UP
	if high_before and not high_after:
		return CombatantSprite.Hop.DOWN
	return CombatantSprite.Hop.NONE


func move_on_path(current_position):
	_stop_short_of_illusions()
	if _path.size() >= 2 and not can_move_to(tile_map.local_to_map(_path[_path.size() - 1])):
		# Feared, and this move would close the distance. Enforced here rather
		# than at the player's click so the AI is held to it too.
		finished_move.emit()
		_arrived = true
		return
	if _path.size() < 2:
		# No usable path was found (e.g. the destination is unreachable) -
		# stay put rather than crash trying to index into an empty path.
		finished_move.emit()
		_arrived = true
		return
	if movement <= 0 or _step_cost(tile_map.local_to_map(_path[1])) > movement:
		# There is no free first step. move_player() already refuses a click
		# with nothing left to spend, but the AI walks by calling here directly
		# and so skipped that check: a combatant held in place by Crystallised
		# still shifted one tile every turn, and anybody out of movement got
		# one more tile than they had paid for.
		finished_move.emit()
		_arrived = true
		return
	_previous_position = current_position
	_position_id = 1
	_next_position = _path[_position_id]
	_arrived = false
	_walking_combatant = combat.get_current_combatant()
	_dragged_this_walk = false
	_begin_step()
	controlled_node.play_walk()
	# Grey the skills out for the duration of the walk - see is_idle().
	game_ui_refresh()
	queue_redraw()


var _selected_skill: String
## Which action slot the selected skill will be spent from.
var _selected_skill_is_secondary := false

func set_selected_skill(skill: String, as_secondary: bool = false):
	_off_the_ground_at = NO_TILE
	_selected_skill = skill
	_selected_skill_is_secondary = as_secondary


## --- Only looking ---
##
## A skill that cannot be used right now - its action spent, its gate empty, or
## a teammate's on a turn that is not theirs - can still be aimed, to see its
## reach, where it would land and what it would do to whoever it caught. Nothing
## happens on a click: it is a look, from wherever its owner is standing and
## with their numbers, so the question "would Prometheus's Wildfire finish him
## off?" can be answered before Cyrus decides what to do.

var _aim_caster: Dictionary = {}
var _look_only := false


## Aims `skill` from `caster` without being able to use it. See above.
func begin_look(skill: String, caster: Dictionary):
	if _skill_selected:
		cancel_skill_selection()
	_selected_skill = skill
	_selected_skill_is_secondary = false
	_aim_caster = caster
	_look_only = true
	begin_target_selection()


## Whether what is being aimed is only being looked at.
func is_look_only() -> bool:
	return _skill_selected and _look_only


## Who the skill being aimed would come from: the one acting, or whoever's
## skill is only being looked at.
func aiming_caster() -> Dictionary:
	if not _aim_caster.is_empty():
		return _aim_caster
	return combat.get_current_combatant()


func begin_target_selection():
	_skill_selected = true
	_hittable_dirty = true
	_last_cue_aim = NO_HOVER
	_card_for(null)
	var skill = SkillDatabase.skills[_selected_skill]
	var caster = aiming_caster()
	# Aiming something that would hide them: show what the enemy can see, so
	# the choice is made looking at the thing it is about.
	_previewing_hide = hides_its_caster(skill)
	if _previewing_hide:
		refresh_watched_tiles(caster)
	# Passing the caster lets the preview shrink to match anything blinding
	# them, so they're never shown a reach they don't have.
	_range_preview_positions = combat.get_range_tiles(skill, caster.position, caster.movement_class, caster)
	if skill.teleports == SkillDefinition.TeleportWho.CASTER:
		# A blink is aimed at somewhere to stand, so only offer the tiles it
		# could actually stand on.
		_range_preview_positions = landable_tiles(_range_preview_positions, caster)
		if skill.only_in_shadow:
			_range_preview_positions = _range_preview_positions.filter(func(tile): return combat.tile_in_shadow(tile))
	elif Combat.summons_with(skill) != "":
		# So is calling something up: where it would fit (Combat "Summons").
		_range_preview_positions = landable_tiles(_range_preview_positions, combat.summon_probe(skill, caster.get("side", 0)))
	elif Combat.sets_traps(skill) and Combat.trap_field_of(skill) == 0:
		# A trap goes on bare ground (Combat "Traps"); a field anywhere in reach.
		_range_preview_positions = _range_preview_positions.filter(func(tile): return combat.trap_fits(tile))
	elif skill.image_of_self:
		# Of themselves, so there is no asking who: on to where it goes.
		_teleport_subject = caster.position
		_range_preview_positions = landable_tiles(_range_preview_positions, caster)
	_show_carried_marks(skill, caster)
	target_selection_started.emit()
	queue_redraw()


## --- Who has what, while a Steal is aimed ---
##
## The designer, 2026-12-10: "Similar to how when a player selects hide they can see lines of sight, I'd like it when players select
## Steal, they see which enemy has what consumable". What each of them in sight has on them stands over their head
## (control/CarriedMarks.gd), from the moment a Steal is chosen until it is let go or put away; brighter over whoever it can be
## let go at now. Only to look at.

const CarriedMarks := preload("res://control/CarriedMarks.gd")
var _carried_marks: Control = null


## Whether what is being aimed takes things off people.
func aiming_a_steal() -> bool:
	return _skill_selected and SkillDatabase.skills.has(_selected_skill) and Combat.steals(SkillDatabase.skills[_selected_skill])


func _show_carried_marks(skill: SkillDefinition, caster: Dictionary):
	if not Combat.steals(skill):
		if _carried_marks != null and is_instance_valid(_carried_marks):
			_carried_marks.clear()
		return
	var hud = combat.game_ui
	if hud == null or not is_instance_valid(hud) or hud.get_parent() == null:
		return
	if _carried_marks == null or not is_instance_valid(_carried_marks):
		_carried_marks = CarriedMarks.new()
		_carried_marks.controller = self
		# Under the HUD and its prompt, over everything on the board.
		hud.get_parent().add_child(_carried_marks)
		hud.get_parent().move_child(_carried_marks, 0)
	var shown := []
	for one in combat.carried_against(caster):
		var groups := []
		for choice in one.choices:
			groups.append(_counted(choice.items))
		if one.immune:
			groups.append([{"icon": null, "text": "Cannot be stolen from"}])
		shown.append({"who": one.who.get("id", -1), "sprite": one.who.get("sprite"), "groups": groups,
			"reach": not one.immune and refusal_at(one.who.position, one.who) == ""})
	_carried_marks.show_marks(shown)


## Item keys as they are written: each thing once, in the order they come, with how many: [{"icon", "text"}].
func _counted(keys: Array) -> Array:
	var count := {}
	for key in keys:
		count[key] = int(count.get(key, 0)) + 1
	return count.keys().map(func(key):
		var item: ItemDefinition = ItemDatabase.item(key)
		var called: String = item.name if item != null else str(key)
		return {"icon": item.icon if item != null else null, "text": called if count[key] == 1 else "%s x%d" % [called, count[key]]})


## Commits the aimed skill. The HUD stays hidden until the skill has actually
## finished resolving - awaited rather than fired and forgotten - because the
## point of hiding it was to keep the map clear while the skill plays out, and
## putting the panels back the instant the click lands would defeat that.
## Who a two-stage skill has picked up but not yet put down. A teleport that
## moves somebody else needs two answers - who, and where to - and the first
## click only gives the first.
var _teleport_subject = Vector2i(-99999, -99999)


func waiting_for_destination() -> bool:
	return _teleport_subject != Vector2i(-99999, -99999)


## Whether the aimed skill wants somewhere to put a body down rather than a
## body to aim at. True for a blink from the moment it is chosen, and for a
## skill that moves somebody else once it knows who is moving.
func picking_a_landing_tile() -> bool:
	if _selected_skill == "":
		return false
	var skill: SkillDefinition = SkillDatabase.skills[_selected_skill]
	# A blink, or calling something up (Combat "Summons"): somewhere to stand.
	if skill.teleports == SkillDefinition.TeleportWho.CASTER or Combat.summons_with(skill) != "":
		return true
	return aimed_twice(skill) and waiting_for_destination()


## Whether `skill` is aimed twice - at who, then at where: a teleport that moves
## somebody else, or a skill Placed In Reach (an image of an ally, put down
## where the caster likes); or where it starts, then where it ends: a wall.
static func aimed_twice(skill: SkillDefinition) -> bool:
	return skill.teleports == SkillDefinition.TeleportWho.TARGET or skill.placed_in_reach or Combat.places_a_wall(skill) or skill.beckons


## Whether the far end of a wall is what is being aimed now.
func aiming_a_walls_end() -> bool:
	return _skill_selected and waiting_for_destination() and Combat.places_a_wall(SkillDatabase.skills[_selected_skill])


## Where a click on `tile` would end the wall being aimed.
func wall_end_at(tile: Vector2i) -> Vector2i:
	var start: Vector2i = _teleport_subject
	var end: Vector2i = Combat.wall_end_for(Combat.wall_effect_of(SkillDatabase.skills[_selected_skill]), start, tile)
	# Pointing past the edge of the map, it goes as far as the edge.
	var way := Vector2i(signi(end.x - start.x), signi(end.y - start.y))
	while end != start and end not in _range_preview_positions:
		end -= way
	return end


## The thing being thrown to be eaten (Combat "Thrown to be eaten"), once Use has been let go at it and whoever it is thrown at
## is what is being aimed at - or {}.
func throwing_to_eat() -> Dictionary:
	if not _skill_selected or not waiting_for_destination() or combat == null or not SkillDatabase.skills.has(_selected_skill):
		return {}
	return combat.thrown_to_eat_at(SkillDatabase.skills[_selected_skill], _teleport_subject)


## The tiles still to come of a walk under way: nothing is put down on them meanwhile (Combat._free_tile_for).
func path_ahead() -> Array:
	if _arrived or tile_map == null:
		return []
	return Array(_path).slice(maxi(_position_id, 0)).map(func(point): return tile_map.local_to_map(point))


## Whoever the aimed teleport would move - or whoever an image is to be of - so
## we can ask whether they fit.
func travelling_combatant() -> Dictionary:
	var skill: SkillDefinition = SkillDatabase.skills[_selected_skill]
	if aimed_twice(skill) and not Combat.places_a_wall(skill):
		return combat.picked_up_at(_teleport_subject, skill)
	# What it calls up, as big as it is (Combat "Summons").
	if Combat.summons_with(skill) != "":
		return combat.summon_probe(skill, aiming_caster().get("side", 0))
	return aiming_caster()


## The thing a throw being aimed is about in the throwing trial (ThingsTrial): the one picked up, or while none is yet the one on
## `tile`. {} for anybody, and for any other move.
func thing_thrown(tile: Vector2i) -> Dictionary:
	if combat == null or combat.things_trial == null or not _skill_selected or _technique != null:
		return {}
	var skill: SkillDefinition = SkillDatabase.skills.get(_selected_skill)
	if skill == null or not skill.throws:
		return {}
	var there: Dictionary = combat.picked_up_at(_teleport_subject if waiting_for_destination() else tile, skill)
	return there if there.has("object") else {}


## Whether aiming the selected teleport at the traveller's own tile is worth
## doing. A blink that bursts where it lands still bursts if it lands where it
## started, so staying put is a real choice; a skill whose only point is the
## journey would just be a cast thrown away, so it is refused. An image never
## goes where whoever it is of already stands.
func standing_still_does_something() -> bool:
	var skill: SkillDefinition = SkillDatabase.skills[_selected_skill]
	return not skill.placed_in_reach and not skill.all_effects().is_empty()


## Whether a teleport aimed at `tile` would really arrive there - the same
## questions teleport_to() asks before it moves anybody.
##
## A click on an occupied tile used to be accepted and then quietly refused by
## the teleport itself, so the skill went off from where the caster was already
## standing: the damage landed and the move never happened.
func is_valid_landing_tile(tile: Vector2i) -> bool:
	# Where a beckoning light goes: anywhere on open ground in her reach (Beckoning Light).
	if SkillDatabase.skills[_selected_skill].beckons:
		return tile in _range_preview_positions
	var traveller = travelling_combatant()
	if traveller.is_empty():
		return false
	if traveller.position == tile:
		return standing_still_does_something()
	# A throw may land on somebody (Hurl - see Combat "Grappling").
	var skill: SkillDefinition = SkillDatabase.skills[_selected_skill]
	# A thing, over up to twelve hundred tiles: marked as it was picked up, and asked of every one of them.
	if skill.throws and combat.things_trial != null and traveller.has("object"):
		return tile in _range_preview_positions
	# Sealed, they go nowhere (Combat "Nobody can move them").
	if skill.teleports != SkillDefinition.TeleportWho.NOBODY and combat.held_fast(traveller, skill, skill.teleports == SkillDefinition.TeleportWho.CASTER):
		return false
	# And Transposition is only ever on somebody (Combat "Prometheus's other magic").
	if skill.swaps_places:
		return combat.can_transpose(traveller, combat.get_combatant_at(tile), skill)
	if skill.throws:
		return combat.throw_destinations(aiming_caster(), skill, traveller).has(tile)
	return combat.can_land_on(traveller, tile)


## Of `tiles`, the ones `traveller` could really be put down on.
func landable_tiles(tiles: Array, traveller: Dictionary) -> Array:
	var landable: Array = []
	var skill: SkillDefinition = SkillDatabase.skills[_selected_skill]
	if skill.swaps_places:
		return tiles.filter(func(tile): return combat.can_transpose(traveller, combat.get_combatant_at(tile), skill))
	# Sealed, nowhere but where they are (Combat "Nobody can move them").
	var going_nowhere: bool = skill.teleports != SkillDefinition.TeleportWho.NOBODY \
			and combat.held_fast(traveller, skill, skill.teleports == SkillDefinition.TeleportWho.CASTER)
	for tile in tiles:
		if tile == traveller.position:
			if standing_still_does_something():
				landable.append(tile)
			continue
		if going_nowhere:
			continue
		if combat.can_land_on(traveller, tile):
			landable.append(tile)
	return landable


## What confirm_skill_target is given while nobody in particular has been chosen: whoever is on the tile, asked of the player when
## there is more than one (Combat "Several on one tile"). The same as the target picker's own.
const NOBODY_CHOSEN := -99
## Whether the player is choosing which of several on one tile a blow is for (combat_ui.pick_target): the board waits meanwhile.
var picking_a_target := false


func confirm_skill_target(position: Vector2i, chosen: int = NOBODY_CHOSEN):
	# Only looking: nothing is chosen and nothing is spent, whatever asks.
	if _look_only:
		return
	aim_was_called_off = false
	var skill: SkillDefinition = SkillDatabase.skills[_selected_skill]
	# Use, at something thrown to be eaten: it is in their hand now, and the next click is who at - nothing spent until then.
	var throwing := not throwing_to_eat().is_empty()
	# Use, at an item lying there: what to do with it is asked first.
	if not combat.lying_at(skill, position).is_empty():
		await _pick_up(position, combat.lying_at(skill, position))
		return
	if not throwing:
		var picked_up: Dictionary = combat.thrown_to_eat_at(skill, position)
		if not picked_up.is_empty():
			var thrower := aiming_caster()
			_teleport_subject = position
			_range_preview_positions = combat.get_range_tiles(picked_up.object.thrown_as, thrower.position, thrower.get("movement_class", 0), thrower)
			_clear_aim_marks()
			_preview_hits(position)
			queue_redraw()
			return
	if aimed_twice(skill) and not waiting_for_destination():
		# First click chose who travels - or whose image it is. Stay in aiming
		# mode: the next one says where to, and until then nothing has been spent.
		_teleport_subject = position
		# A wall: from there, in a straight line, as far as it goes.
		if Combat.places_a_wall(skill):
			_range_preview_positions = Combat.wall_ends_from(Combat.wall_effect_of(skill), position).filter(is_on_map)
			queue_redraw()
			return
		# Now that we know who is travelling, narrow the marked tiles to the
		# ones they could be set down on.
		var subject_comb = combat.picked_up_at(position, skill)
		# Where the light they will follow goes: open ground in her reach (Beckoning Light).
		if skill.beckons:
			_range_preview_positions = _range_preview_positions.filter(func(tile): return tile != position and combat.trap_fits(tile))
			queue_redraw()
			return
		if not subject_comb.is_empty() and skill.throws:
			# Thrown: anywhere in the throw's reach, somebody to throw them at
			# included - not the reach they were grabbed from.
			_range_preview_positions = combat.throw_destinations(aiming_caster(), skill, subject_comb)
			_hittable_dirty = true
			_last_cue_aim = NO_HOVER
			if not thing_thrown(position).is_empty():
				_clear_aim_marks()
				_preview_hits(position)
		elif not subject_comb.is_empty():
			_range_preview_positions = landable_tiles(_range_preview_positions, subject_comb)
		queue_redraw()
		return
	# More than one thing on the tile for a blow at one - small ones sharing it, somebody over a barrel: the player picks which
	# (Combat "Several on one tile"). Put away, or the aim changed meanwhile, and nothing is spent: aiming goes on.
	if chosen == NOBODY_CHOSEN and not aimed_twice(skill) and not throwing:
		var choices: Array = combat.choices_at(aiming_caster(), skill, position)
		if choices.size() > 1 and combat.game_ui != null and combat.game_ui.has_method("pick_target"):
			var key := _selected_skill
			var acting: Dictionary = combat.get_current_combatant()
			_picking_tile = position
			picking_a_target = true
			chosen = await combat.game_ui.pick_target(aiming_caster(), key, choices, aim_subject_at(position).get("id", -1))
			picking_a_target = false
			if chosen == NOBODY_CHOSEN or not _skill_selected or _selected_skill != key or not is_same(combat.get_current_combatant(), acting):
				if _skill_selected:
					_preview_hits(position)
				return
	# Whoever was picked, or among several small ones sharing the tile the one pointed at.
	combat.aim_choice = chosen if chosen != NOBODY_CHOSEN else aim_subject_at(position).get("id", -1)
	var subject = _teleport_subject
	_teleport_subject = Vector2i(-99999, -99999)
	# Used from where it lies: the move is Use, at the item, and this is where it goes.
	var lies_at := _off_the_ground_at
	_off_the_ground_at = NO_TILE
	# Leave aiming mode immediately so input state is correct, but hold the
	# HUD back until the skill is done.
	_skill_selected = false
	_range_preview_positions = []
	# What the hit would do stops being a question the moment it is thrown.
	if combat.game_ui != null and combat.game_ui.has_method("hide_hit_preview"):
		combat.game_ui.hide_hit_preview()
	# The preview belongs to the aiming, so it ends with it - what it would land on too, which stayed lit till the pointer moved.
	_previewing_hide = false
	_clear_aim_marks()
	refresh_watched_tiles(combat.get_current_combatant())
	queue_redraw()
	# Over a network the other machine uses it too, at the same tiles and as far amplified (Net).
	var amplified: int = combat.get_current_combatant().get("amplify", 0)
	if lies_at != NO_TILE:
		Net.fight_move(combat, "skill", [_using, lies_at, _selected_skill_is_secondary, position, combat.aim_choice, amplified])
		await combat.use_skill(_using, combat.get_current_combatant(), lies_at, true, _selected_skill_is_secondary, position)
	elif aimed_twice(skill) or throwing:
		Net.fight_move(combat, "skill", [_selected_skill, subject, _selected_skill_is_secondary, position, combat.aim_choice, amplified])
		await combat.use_skill(_selected_skill, combat.get_current_combatant(), subject, true, _selected_skill_is_secondary, position)
	else:
		Net.fight_move(combat, "skill", [_selected_skill, position, _selected_skill_is_secondary, Vector2i(-99999, -99999), combat.aim_choice, amplified])
		await combat.use_skill(_selected_skill, combat.get_current_combatant(), position, true, _selected_skill_is_secondary)
	target_selection_finished.emit()
	queue_redraw()


## --- Picking something up off the ground ---
##
## Use, let go at an item lying there (Combat "Lying on the ground"), asks what to do with it (combat_ui.pick_from_ground). To use
## it there and then, it is what is being aimed from now on, with its own reach and prompt, for the action Use was chosen with;
## let go, the move sent is still Use, at where it lies. To keep it, that is the move, and it is done. Put away, at the question
## or while aiming it, and it lies where it did with nothing spent.

## Where the item being aimed lies, while it is being used from there, or NO_TILE.
var _off_the_ground_at := NO_TILE
## What it was picked up with: Use.
var _using := ""


## Whether what is being aimed is lying on the ground rather than in a bag.
func using_off_the_ground() -> bool:
	return _skill_selected and _off_the_ground_at != NO_TILE


func _pick_up(tile: Vector2i, thing: Dictionary):
	var key := _selected_skill
	var acting: Dictionary = combat.get_current_combatant()
	var chose: int = Combat.USE_IT_NOW
	if combat.game_ui != null and combat.game_ui.has_method("pick_from_ground"):
		_picking_tile = tile
		picking_a_target = true
		chose = await combat.game_ui.pick_from_ground(acting, thing, _selected_skill_is_secondary)
		picking_a_target = false
	if not is_inside_tree() or not _skill_selected or _selected_skill != key or not is_same(combat.get_current_combatant(), acting):
		return
	if chose == NOBODY_CHOSEN or not thing.get("alive", false):
		_preview_hits(tile)
		return
	_clear_aim_marks()
	if chose == Combat.USE_IT_NOW:
		_using = key
		_off_the_ground_at = tile
		_selected_skill = thing.object.lying_item
		begin_target_selection()
		return
	# Kept.
	_skill_selected = false
	_range_preview_positions = []
	if combat.game_ui != null and combat.game_ui.has_method("hide_hit_preview"):
		combat.game_ui.hide_hit_preview()
	queue_redraw()
	combat.aim_choice = chose
	Net.fight_move(combat, "skill", [key, tile, _selected_skill_is_secondary, NO_TILE, chose, acting.get("amplify", 0)])
	await combat.use_skill(key, acting, tile, true, _selected_skill_is_secondary)
	target_selection_finished.emit()
	queue_redraw()


## --- What an aim may be let go at ---
##
## One set of rules for a click on the map and a click on a face: the right
## side, a clear line, and the reach - the blue tiles on show. Anything outside
## them is refused and aiming goes on, rather than the skill being thrown and
## falling short, which spent nothing but put the aim away and left the player
## to pick the skill again.


## Why the aimed skill could not be let go at `tile` - at `comb`, whoever stands
## there, or {} for nobody - or "" when it could.
const OUT_OF_REACH := "Out of reach"
const NO_CLEAR_LINE := "No clear line to "


func refusal_at(tile: Vector2i, comb: Dictionary) -> String:
	if _technique != null:
		return "" if _technique.cells.has(tile) else "No legal target in reach"
	if not _skill_selected:
		return "Nothing is being aimed"
	var skill: SkillDefinition = SkillDatabase.skills[_selected_skill]
	var caster = aiming_caster()
	# The far end of a wall: anywhere along a straight line from where it starts.
	if aiming_a_walls_end():
		return "" if tile in _range_preview_positions else "%s goes in a straight line, up to %d tiles" % [skill.name, Combat.wall_length(Combat.wall_effect_of(skill))]
	# Something picked up and thrown to be eaten: at whoever would eat it, in its reach (Combat "Thrown to be eaten").
	if not throwing_to_eat().is_empty():
		if comb.is_empty():
			return "Nobody there"
		if not combat.would_eat_from(comb, caster):
			return "%s would not eat that" % comb.get("name", "That")
		return "" if tile in _range_preview_positions else OUT_OF_REACH
	if picking_a_landing_tile():
		if tile in _range_preview_positions and is_valid_landing_tile(tile):
			return ""
		# Sealed, whoever was to go there or the other one to change places with (Combat "Nobody can move them").
		for held in ([travelling_combatant(), comb] if skill.swaps_places else [travelling_combatant()]):
			if skill.teleports != SkillDefinition.TeleportWho.NOBODY and combat.held_fast(held, skill, skill.teleports == SkillDefinition.TeleportWho.CASTER):
				return combat.held_fast_said(held, skill)
		if skill.swaps_places:
			return "%s needs somebody else there, of the same size" % skill.name
		if skill.beckons:
			return "%s needs open ground in reach for its light" % skill.name
		if not thing_thrown(tile).is_empty():
			return combat.things_trial.landing_refusal(caster, travelling_combatant(), tile)
		if skill.throws:
			return "Too far to throw them"
		if skill.placed_in_reach or Combat.summons_with(skill) != "":
			return "%s needs an empty tile in reach to stand on" % skill.name
		return "%s needs an empty tile to land on" % skill.name
	# Aimed at a body, not anybody standing (Combat "Loot").
	if Combat.loots(skill):
		if tile not in _range_preview_positions:
			return OUT_OF_REACH
		return combat.refusal_for(caster, skill, tile)
	if skill.placed_in_reach:
		# Who it is to be of: anybody of theirs standing, however far off - the
		# reach is for where it goes, asked next.
		if comb.is_empty() or not comb.get("alive", false):
			return "Nobody there"
		if comb.get("side", -1) != caster.get("side", -2):
			return "%s is only for allies" % skill.name
		if comb.get("illusion", false) or comb.has("object"):
			return "%s is not somebody to make an image of" % comb.name
		return ""
	if skill.targets_fallen:
		# Aimed at somebody fallen, of their own side, and nobody else.
		if comb.is_empty():
			return "Nobody fallen there"
		if comb.alive:
			return "%s is still standing" % comb.name
		if comb.side != caster.side:
			return "%s is only for allies" % skill.name
	var radius: int = combat.aoe_radius_of(caster, skill)
	if Combat.studies_with(skill):
		if tile not in _range_preview_positions:
			return OUT_OF_REACH
		return combat.refusal_for(caster, skill, tile)
	# A trap: bare ground in reach, not anybody (Combat "Traps").
	if Combat.sets_traps(skill):
		if tile not in _range_preview_positions:
			return OUT_OF_REACH
		return combat.refusal_for(caster, skill, tile)
	# Dispel Magic at bare ground: a zone there (Combat "Dispelling").
	if Combat.dispels_magic(skill) and comb.is_empty():
		if tile not in _range_preview_positions:
			return OUT_OF_REACH
		return combat.refusal_for(caster, skill, tile)
	# Moving what they laid: any tile in its reach (Combat "Zones").
	if Combat.moves_zone(skill):
		return "" if tile in _range_preview_positions else OUT_OF_REACH
	# A charge (Breakthrough): any tile of a straight line in its reach, whoever is there or nobody (Combat "Breakthrough").
	if skill.charges_through:
		if tile not in _range_preview_positions:
			return OUT_OF_REACH
		return combat.refusal_for(caster, skill, tile)
	# Something to pick up and throw, a barrel with nobody there too (ThingsTrial).
	if skill.throws_only_things or not thing_thrown(tile).is_empty():
		if tile not in _range_preview_positions:
			return OUT_OF_REACH
		return combat.refusal_for(caster, skill, tile)
	if radius == 0:
		# Aimed at a light (Cyrus's Gun): any in reach.
		if skill.shoots_out_lights and not combat.light_to_shoot_at(tile).is_empty():
			if tile in _range_preview_positions:
				return ""
		# Aimed at something that breaks, a barrel or a crate, with a blow (Combat "Things that break").
		if comb.is_empty() and skill.deals_damage and not skill.targets_ally and combat.is_breakable_tile(tile):
			if tile not in _range_preview_positions:
				return OUT_OF_REACH
			return combat.refusal_for(caster, skill, tile)
		# Aimed at somebody, so it is the somebody who has to be right.
		if comb.is_empty():
			return "Nobody there"
		if skill.max_range == 0 and comb != caster:
			return "%s can only be used on %s" % [skill.name, caster.name]
		if not skill.affects_both_sides:
			if skill.targets_ally and comb.side != caster.side:
				return "%s is only for allies" % skill.name
			if not skill.targets_ally and comb.side == caster.side and not combat.meant_for_a_friend(caster, comb, skill):
				return "%s is only for enemies" % skill.name
		if Combat.steals(skill) and combat.carries_as_seen(comb).is_empty():
			return "%s has nothing on them to steal" % comb.name
	# Taunted, out of leverage, too heavy to lift - Combat's rules, asked the
	# same way use_skill asks them.
	var ruled_out: String = combat.refusal_for(caster, skill, tile)
	if ruled_out != "":
		return ruled_out
	var there = comb.name if not comb.is_empty() else "there"
	if tile not in _range_preview_positions:
		var distance = combat.distance_to(caster, tile)
		if distance >= skill.min_range and distance <= combat.effective_max_range(caster, skill):
			return NO_CLEAR_LINE + there
		return OUT_OF_REACH
	if radius == 0 and not is_valid_skill_target(comb, tile):
		return NO_CLEAR_LINE + there
	return ""


## Whoever the aimed move, let go at `tile` (at `comb`, whoever stands there), would have had to move and cannot, and the condition that
## keeps them there (Combat "Nobody can move them"): {"who", "condition"}, or {}. Only when that is why the click is refused, so the prompt
## explains the refusal there is; and never somebody the one aiming cannot see, whom it would give away.
func held_fast_at(tile: Vector2i, comb: Dictionary) -> Dictionary:
	if _technique != null or not _skill_selected or combat == null:
		return {}
	var refusal := refusal_at(tile, comb)
	if refusal == "":
		return {}
	var skill: SkillDefinition = SkillDatabase.skills[_selected_skill]
	var caster := aiming_caster()
	for who in [comb, travelling_combatant() if picking_a_landing_tile() else {}, caster]:
		for own in [false, true]:
			if refusal == combat.held_fast_said(who, skill, own) and (is_same(who, caster) or not combat.hidden_from(caster, who)):
				return {"who": who, "condition": combat.held_fast_by(who, skill, own)}
	return {}


## --- Aiming at a face ---
##
## A face in the party column or the turn queue can be clicked instead of the
## body on the map, by the same rules - see refusal_at.


## A click on `tile` of the map while aiming. Lets the skill go only where it
## can go: somewhere to stand for a teleport, any tile in reach for an area,
## somebody right for it for the rest. Anywhere else, aiming goes on. True when
## it went.
func aim_click(tile: Vector2i) -> bool:
	if _technique != null:
		return _technique.select(tile)
	if aiming_a_walls_end():
		tile = wall_end_at(tile)
	var comb = aim_subject_at(tile)
	if _look_only or refusal_at(tile, comb) != "":
		# Somebody nothing can move: what keeps them there, under the click too, whether or not the pointer has moved (the designer,
		# 2026-12-25: "When someone tries to click on a sealed creature to move it in any way, show a preview showing the sealed's definition").
		if not held_fast_at(tile, comb).is_empty():
			_preview_hits(tile)
		return false
	confirm_skill_target(tile)
	return true


## Why the aimed skill could not be used on `comb` from their face, or "" when
## it could. Said on the face's tooltip.
func aim_refusal(comb: Dictionary) -> String:
	if _technique != null:
		return refusal_at(_technique.face_tile(comb), comb)
	if not _skill_selected or comb.is_empty():
		return "Nothing is being aimed"
	if not comb.get("alive", false):
		return "%s has fallen" % comb.get("name", "They")
	# Their face stays in the queue, but aiming at it would say where they are.
	if comb.side != 0 and combat.hidden_from(aiming_caster(), comb):
		return "Hidden - somewhere you cannot see"
	return refusal_at(face_aim_tile(comb), comb)


## Uses the aimed skill on `comb`, as clicking them on the map would. False,
## and still aiming, when it could not be used on them - or when it is only
## being looked at.
func aim_at_combatant(comb: Dictionary) -> bool:
	if _technique != null:
		return aim_click(_technique.face_tile(comb))
	if not player_turn or action_locked or a_menu_is_over_the_map():
		return false
	if _look_only or aim_refusal(comb) != "":
		if comb.get("alive", false) and not held_fast_at(face_aim_tile(comb), comb).is_empty():
			_preview_hits(face_aim_tile(comb))
		return false
	confirm_skill_target(face_aim_tile(comb), comb.get("id", NOBODY_CHOSEN))
	return true


## Marks on the map what aiming at `comb` would do, and says what it would do to
## whoever it caught - what hovering over them on the map shows.
func preview_aim_at_combatant(comb: Dictionary):
	if _technique != null:
		_technique.preview(_technique.face_tile(comb))
		return
	if not _skill_selected:
		return
	_clear_aim_marks()
	var hud = combat.game_ui
	if comb.is_empty() or not comb.get("alive", false) or combat.unseen_by_party(comb):
		# Nobody to mark - or somebody whose tile must not be.
		if hud != null and hud.has_method("hide_hit_preview"):
			hud.hide_hit_preview()
	elif aim_refusal(comb) != "":
		_blocked_target_position = tile_map.map_to_local(face_aim_tile(comb))
		# Out of reach, still said what it would do - as on the map.
		_preview_hits(face_aim_tile(comb))
	else:
		var skill: SkillDefinition = SkillDatabase.skills[_selected_skill]
		var caster = aiming_caster()
		var aim := face_aim_tile(comb)
		if combat.aoe_radius_of(caster, skill) > 0:
			_aoe_preview_positions = combat.get_impact_tiles(skill, Combat.nearest_tile_of(caster, aim), aim, caster.movement_class, caster.get("size", Sizes.Size.HUMAN), caster)
			_aoe_preview_is_ally = skill.targets_ally
		elif skill.targets_ally or combat.meant_for_a_friend(caster, comb, skill):
			_ally_target_position = tile_map.map_to_local(aim)
		else:
			_attack_target_position = tile_map.map_to_local(aim)
			_preview_blast(caster, skill, comb)
		_preview_shoves(caster, skill, aim)
		_preview_hits(aim, comb.id)
	queue_redraw()


## Takes the marks away again, once the cursor has left the face.
func clear_aim_preview():
	_clear_aim_marks()
	if _technique != null:
		_hover_tile = NO_HOVER
		_technique.preview(NO_HOVER)
		return
	var hud = combat.game_ui if combat != null else null
	if hud != null and hud.has_method("hide_hit_preview"):
		hud.hide_hit_preview()
	queue_redraw()


func _clear_aim_marks():
	_last_cue_aim = NO_HOVER
	_attack_target_position = null
	_ally_target_position = null
	_blocked_target_position = null
	_aoe_preview_positions = []
	_shove_preview = []


## Backs out of target selection (right-click or Escape) without spending
## the skill, returning to normal move mode.
## Whether the last aim ended by being put away rather than let go - so a pad's
## skill panel, which the aim was begun from, can be gone back to.
var aim_was_called_off := false


func cancel_skill_selection(force := false, confirmed := false):
	if _technique != null:
		if not force and _technique.back_step():
			return
		_technique.clear_aim()
		_technique = null
	aim_was_called_off = not confirmed
	_skill_selected = false
	_off_the_ground_at = NO_TILE
	_look_only = false
	_aim_caster = {}
	_previewing_hide = false
	refresh_watched_tiles(combat.get_current_combatant())
	_teleport_subject = Vector2i(-99999, -99999)
	_clear_aim_marks()
	_range_preview_positions = []
	target_selection_finished.emit()
	queue_redraw()


## Whether `target` is a legal thing to select for the currently selected skill:
## enemies for attacks/debuffs, or the caster's own side for heals/buffs
## (SkillDefinition.targets_ally decides which), and - if the skill respects
## blocking - a clear path from the caster to them. Only used for non-area
## skills - area skills can be aimed at any tile, see aoe_radius handling in
## _unhandled_input.
##
## The line is to `tile`, the one aimed at - for somebody bigger than a tile,
## any of theirs, past the rest of them (their own body is no cover to them).
## Left out, the nearest of their tiles.
func is_valid_skill_target(target: Dictionary, tile = null) -> bool:
	if _technique != null:
		return aim_refusal(target) == "" if tile == null else _technique.cells.has(tile)
	var skill = SkillDatabase.skills[_selected_skill]
	var caster = aiming_caster()
	if not skill.affects_both_sides and not (target.has("object") and Combat.studies_with(skill)):
		# A skill that affects both sides can be aimed at anyone; otherwise
		# targets_ally decides which side is legal.
		var right_side = target.side == caster.side if skill.targets_ally else target.side != caster.side
		# A friend to throw or to take hold of (carried along, Combat.drag_cost), or a thing to throw (Combat "Enfina").
		if not right_side and combat.meant_for_a_friend(caster, target, skill):
			right_side = combat._grip_refusal(caster, skill, target) == ""
		if not right_side:
			return false
	var aimed: Vector2i = tile if tile != null else combat.nearest_tile_of(target, caster.position)
	if skill.respects_blocking and not combat.has_line_of_sight(combat.nearest_tile_of(caster, aimed), aimed, caster.movement_class,
			caster.get("size", Sizes.Size.HUMAN), target):
		return false
	return true


## Where a click on `comb`'s face aims: the tile of theirs in reach and in
## sight nearest the caster, for somebody bigger than a tile - their own tile
## for anybody else.
func face_aim_tile(comb: Dictionary) -> Vector2i:
	var tiles: Array = combat.tiles_of(comb)
	if tiles.size() <= 1:
		return comb.position
	var caster = aiming_caster()
	var best: Vector2i = combat.nearest_tile_of(comb, caster.position)
	var best_gap := 999999
	for tile in tiles:
		if tile in _range_preview_positions:
			var gap: int = combat.distance_to(caster, tile)
			if gap < best_gap:
				best_gap = gap
				best = tile
	return best


## The movement cost of `tile` for whoever's turn it is. Unpainted tiles - the
## holes in a non-rectangular map - report a nominal 1: movement can't reach
## one (they're blocking, see _mark_unpainted_cells_as_blocking), but the hover
## preview is free to ask about any tile the cursor crosses, and a null
## TileData here used to be a hard crash.
func get_tile_cost(tile):
	return get_tile_cost_for_class(tile, Combat.walking_class(combat.get_current_combatant()))

## As get_tile_cost, but taking a local/world position rather than a grid tile.
func get_tile_cost_at_point(point):
	return get_tile_cost(tile_map.local_to_map(point))

## Marks one tile, centred on `centre`, tinted by `colour`: a grey square with a
## darker edge and white ticks at its corners and the middle of each side. Drawn
## here rather than from a picture (it was the starting demo's grid_marker.png,
## the designer, 2026-12-06), in 32 steps of the tile so it keeps that look at
## any tile size. Only the plain board's walk path (no SoftAreas, headless) uses it.
const MARKER_STEPS := 32
const MARKER_FILL := Color(0.55, 0.55, 0.55, 0.65)
const MARKER_EDGE := Color(0.4, 0.4, 0.4, 0.65)
const MARKER_TICK := Color(1.0, 1.0, 1.0, 0.65)
## Where the edge is white and where dark, in steps along it: [from, to, white].
const MARKER_RUNS := [[0, 4, true], [4, 14, false], [14, 18, true], [18, 28, false], [28, 32, true]]

func _draw_tile_marker(centre: Vector2, colour: Color = Color.WHITE):
	var whole := Rect2(centre - Grid.HALF_TILE, Grid.HALF_TILE * 2.0)
	var step := whole.size / MARKER_STEPS
	var far := MARKER_STEPS - 1
	# Each part drawn once, never over another, so the see-through edge stays as light as the fill.
	draw_rect(Rect2(whole.position + step, step * (MARKER_STEPS - 2)), MARKER_FILL * colour)
	for run in MARKER_RUNS:
		var shade: Color = (MARKER_TICK if run[2] else MARKER_EDGE) * colour
		var across := Vector2(run[1] - run[0], 1)
		draw_rect(Rect2(whole.position + Vector2(run[0], 0) * step, across * step), shade)
		draw_rect(Rect2(whole.position + Vector2(run[0], far) * step, across * step), shade)
		var from := maxi(run[0], 1)
		var to := mini(run[1], far)
		if to > from:
			draw_rect(Rect2(whole.position + Vector2(0, from) * step, Vector2(1, to - from) * step), shade)
			draw_rect(Rect2(whole.position + Vector2(far, from) * step, Vector2(1, to - from) * step), shade)


## --- How the map is marked ---
##
## An area is a soft fill with its outline drawn, rather than a stack of solid
## markers: the reach of a skill used to be a strong red wash over everything
## it covered, and hid the very map it was being aimed across. Each thing has
## its own colour, so none is mistaken for another - red is kept for danger.

const RANGE_FILL := Color(0.45, 0.68, 1.0, 0.09)
const RANGE_EDGE := Color(0.55, 0.78, 1.0, 0.85)
const DECLARED_ENEMY_FILL := Color(1.0, 0.42, 0.1, 0.26)
const DECLARED_ENEMY_EDGE := Color(1.0, 0.5, 0.15, 0.9)
const DECLARED_ALLY_FILL := Color(1.0, 0.84, 0.3, 0.2)
const DECLARED_ALLY_EDGE := Color(1.0, 0.84, 0.3, 0.8)
const READIED_AREA_FILL := Color(0.62, 0.42, 1.0, 0.18)
const READIED_AREA_EDGE := Color(0.72, 0.55, 1.0, 0.9)
## What Intuition read (Combat "Reading intent"): where the blow will land, and
## where they will stand to throw it.
## What Intuition read: strong enough to stand out over the tint under whoever
## stands there, and outlined thick.
const INTENT_FILL := Color(0.15, 0.95, 0.85, 0.42)
const INTENT_EDGE := Color(0.4, 1.0, 0.95, 1.0)
const INTENT_WIDTH := EDGE_WIDTH * 2.0
## A death in the vision: whoever the read blow would knock out, in red, with a
## skull over them (Combat.foreseen_doom).
const DOOM_FILL := Color(0.95, 0.12, 0.12, 0.45)
const DOOM_EDGE := Color(1.0, 0.25, 0.2, 1.0)
const SKULL_BONE := Color(0.97, 0.95, 0.9, 0.95)
const SKULL_SHADOW := Color(0.12, 0.02, 0.02, 0.95)

const FutureShards := preload("res://control/FutureShards.gd")
## The ways out a broken enemy runs for (Combat "Getting away"): faint all
## fight, bright while somebody is running for one.
const ESCAPE_FILL := Color(0.95, 0.85, 0.3, 0.12)
const ESCAPE_EDGE := Color(0.95, 0.85, 0.3, 0.45)
const ESCAPE_FILL_RUNNING := Color(1.0, 0.85, 0.25, 0.3)
const ESCAPE_EDGE_RUNNING := Color(1.0, 0.85, 0.25, 0.95)
## The parts of somebody big (Combat "Body parts"): each in the colour of what
## breaking it does, so legs and arms side by side read apart; grey once broken.
const PART_COLOURS := {
	BodyPartDefinition.Broken.ROOTED: Color("6fb7ff"),
	BodyPartDefinition.Broken.WEAKENED: Color("ffd166"),
	BodyPartDefinition.Broken.EXPOSED: Color("ff6b6b"),
	BodyPartDefinition.Broken.STAGGERED: Color("c38bff"),
	BodyPartDefinition.Broken.DISARMED: Color("ff9f43"),
	BodyPartDefinition.Broken.GIVES_BACK: Color("c8e06a"),
}
const PART_BROKEN_COLOUR := Color(0.55, 0.5, 0.45)
## The arena's (Combat "The arena"): what comes down next round, and bad ground.
const HAZARD_WARNING_FILL := Color(0.85, 0.25, 0.85, 0.22)
const HAZARD_WARNING_EDGE := Color(0.95, 0.4, 0.95, 0.9)
const BAD_GROUND_FILL := Color(0.75, 0.15, 0.3, 0.32)
const BAD_GROUND_EDGE := Color(0.9, 0.25, 0.35, 0.8)
## The party's traps (Combat "Traps"), seen only by them: a dull bronze.
const TRAP_FILL := Color(0.7, 0.55, 0.25, 0.3)
const TRAP_EDGE := Color(0.85, 0.65, 0.3, 0.85)
## Water frozen over (Combat "Water"): pale ice, PROPOSAL until it is drawn.
const ICE_FILL := Color(0.82, 0.93, 1.0, 0.5)
const ICE_EDGE := Color(0.9, 0.97, 1.0, 0.9)
## Where water a lever has let out, or in, goes from or comes up as the next round begins (Combat "Levers and sluices"). PROPOSAL.
const DRIES_EDGE := Color(0.6, 0.8, 0.9, 0.75)
const FLOODS_FILL := Color(0.25, 0.5, 0.8, 0.2)
const FLOODS_EDGE := Color(0.4, 0.7, 1.0, 0.9)
## Ground that has burned and will not again (Combat "Fire on the ground"): char, PROPOSAL until it is drawn.
const BURNT_FILL := Color(0.06, 0.05, 0.05, 0.5)
const BURNT_EDGE := Color(0.02, 0.02, 0.02, 0.35)
## What breaks, and what goes off as it breaks, to somebody who sees weak points (Combat "Weak Points"). PROPOSAL.
const WEAK_POINT_FILL := Color(0.95, 0.85, 0.55, 0.12)
const WEAK_POINT_EDGE := Color(1.0, 0.88, 0.55, 0.75)
const GOES_OFF_FILL := Color(1.0, 0.42, 0.2, 0.18)
const GOES_OFF_EDGE := Color(1.0, 0.5, 0.25, 0.9)
## Zones on the ground (Combat "Zones"): the party's, and the other side's.
const ZONE_ALLY_FILL := Color(0.95, 0.85, 0.45, 0.16)
const ZONE_ALLY_EDGE := Color(1.0, 0.9, 0.5, 0.7)
const ZONE_FOE_FILL := Color(0.9, 0.3, 0.25, 0.16)
const ZONE_FOE_EDGE := Color(1.0, 0.4, 0.3, 0.7)
## The tiles somebody stands on, lightly, by whose they are: the party's (and
## whoever fights for it), the other side's, and things on the battlefield.
const STANDING_ALLY_FILL := Color(0.35, 0.6, 1.0, 0.14)
const STANDING_ALLY_EDGE := Color(0.45, 0.7, 1.0, 0.35)
const STANDING_FOE_FILL := Color(1.0, 0.3, 0.3, 0.14)
const STANDING_FOE_EDGE := Color(1.0, 0.4, 0.4, 0.35)
## Roughly the colour the Phantom Wall is drawn in, faint: a wall about to go up (_draw_wall_to_be).
const WALL_TO_BE_COLOUR := Color(0.25, 0.32, 0.5, 0.45)
const STANDING_NEUTRAL_FILL := Color(0.9, 0.85, 0.6, 0.12)
const STANDING_NEUTRAL_EDGE := Color(0.95, 0.9, 0.65, 0.3)
## An aura's reach: faint, since it is on the map for the whole fight.
const AURA_FOE_FILL := Color(0.6, 0.3, 0.9, 0.06)
const AURA_FOE_EDGE := Color(0.7, 0.45, 1.0, 0.22)
const AURA_ALLY_FILL := Color(0.35, 0.75, 1.0, 0.04)
const AURA_ALLY_EDGE := Color(0.45, 0.8, 1.0, 0.16)
const BLAST_FILL := Color(1.0, 0.45, 0.2, 0.42)
const BLAST_EDGE := Color(1.0, 0.62, 0.3, 0.95)
const HELP_FILL := Color(0.4, 0.9, 0.45, 0.35)
const HELP_EDGE := Color(0.5, 1.0, 0.55, 0.9)
const WATCHED_FILL := Color(0.62, 0.38, 0.9, 0.22)
const WATCHED_EDGE := Color(0.72, 0.5, 1.0, 0.7)
const DANGER_FILL := Color(0.9, 0.18, 0.15)
const REACTION_EDGE := Color(1.0, 0.62, 0.2, 0.95)
const HIGHLIGHT_EDGE := Color(1.0, 0.84, 0.35, 0.95)
const EDGE_WIDTH := 6.0


func _tile_rect(tile: Vector2i) -> Rect2:
	return Rect2(tile_map.map_to_local(tile) - Grid.HALF_TILE, Grid.HALF_TILE * 2.0)


const StrewnCaltrops := preload("res://control/StrewnCaltrops.gd")
## The caltrops on raised ground and barrels, as {tile: the node that draws them}, and what they were made from.
var _raised_caltrops := {}
var _raised_caltrops_key := 0


## Caltrops over those of `tiles` that are floor: what lies on raised ground or a barrel is drawn over its top (_keep_raised_caltrops).
func _draw_caltrops(tiles: Array):
	for tile in tiles:
		if not _raised_caltrops.has(tile):
			StrewnCaltrops.strew(self, _tile_rect(tile).get_center(), tile)


## Every frame: a node in the figures' layer for each raised tile or barrel with caltrops on it, over its top and under whoever stands
## up there. None with no depth drawn (headless).
func _keep_raised_caltrops():
	if combat == null or combat.depth_view == null or not is_instance_valid(combat.depth_view):
		return
	var wanted := {}
	if combat.zones.any(func(zone): return zone.effect != null and zone.effect.zone_litter == EffectDefinition.ZoneLitter.CALTROPS):
		for zone in combat.zone_tiles():
			if zone.litter == EffectDefinition.ZoneLitter.CALTROPS:
				for tile in zone.tiles:
					var lift: float = combat.depth_view.height_at(tile)
					if lift > 0.0:
						wanted[tile] = lift
	var key := hash(wanted)
	if key == _raised_caltrops_key:
		return
	_raised_caltrops_key = key
	for tile in _raised_caltrops:
		if is_instance_valid(_raised_caltrops[tile]):
			_raised_caltrops[tile].queue_free()
	_raised_caltrops.clear()
	for tile in wanted:
		var strewn := StrewnCaltrops.new()
		strewn.tile = tile
		strewn.on_a_thing = combat.depth_view.objects().has(tile)
		var middle: Vector2 = tile_map.map_to_local(tile)
		# After the row it lies on (DepthView: its north edge), and before whoever stands there (the tile's middle).
		strewn.position = middle - Vector2(0.0, Grid.HALF_TILE.y * 0.5)
		strewn.above = middle - Vector2(0.0, wanted[tile]) - strewn.position
		if strewn.on_a_thing:
			strewn.above.y += (DepthView.FEET_AT - 0.5) * Grid.TILE_SIZE
		strewn.z_index = 1
		combat.combatant_layer().add_child(strewn)
		_raised_caltrops[tile] = strewn
	queue_redraw()


## A skull, `size` across, at `centre` - drawn rather than a picture, so it
## needs nothing shipped.
func _draw_skull(centre: Vector2, size: float):
	var head := size * 0.5
	var top := centre + Vector2(0, -size * 0.12)
	draw_circle(top, head + 4.0, SKULL_SHADOW)
	draw_circle(top, head, SKULL_BONE)
	var jaw := Rect2(centre + Vector2(-head * 0.6, head * 0.45), Vector2(head * 1.2, head * 0.55))
	draw_rect(jaw.grow(4.0), SKULL_SHADOW)
	draw_rect(jaw, SKULL_BONE)
	draw_circle(top + Vector2(-head * 0.38, head * 0.05), head * 0.26, SKULL_SHADOW)
	draw_circle(top + Vector2(head * 0.38, head * 0.05), head * 0.26, SKULL_SHADOW)
	draw_colored_polygon(PackedVector2Array([top + Vector2(0, head * 0.3), top + Vector2(-head * 0.12, head * 0.55),
		top + Vector2(head * 0.12, head * 0.55)]), SKULL_SHADOW)
	for i in 3:
		var x := jaw.position.x + jaw.size.x * (0.25 + 0.25 * i)
		draw_line(Vector2(x, jaw.position.y), Vector2(x, jaw.end.y), SKULL_SHADOW, 3.0)


## The marks of a foreseen turn breaking apart over `tiles` (Combat._future_changed).
func shatter_future(tiles: Array):
	if tiles.is_empty():
		return
	var shards := FutureShards.new()
	shards.name = "FutureShards"
	shards.fill = INTENT_FILL
	shards.edge = INTENT_EDGE
	shards.width = INTENT_WIDTH
	shards.setup(tiles.map(func(tile): return _tile_rect(tile)))
	add_child(shards)


## `tiles` as one area: each filled, and the outline drawn only where the area
## ends, so it reads as a shape rather than a grid of squares.
func _draw_area(tiles: Array, fill: Color, edge: Color, width: float = EDGE_WIDTH, pattern: int = SoftAreas.Pattern.PLAIN):
	if tiles.is_empty():
		return
	if _soft_fills != null:
		_soft_list.append({"tiles": tiles, "fill": fill, "edge": edge, "width": width, "pattern": pattern, "at": _corner_of_tile})
		return
	var inside := {}
	for tile in tiles:
		inside[tile] = true
	for tile in tiles:
		var r = _tile_rect(tile)
		draw_rect(r, fill)
		if not inside.has(tile + Vector2i.UP):
			draw_line(r.position, Vector2(r.end.x, r.position.y), edge, width)
		if not inside.has(tile + Vector2i.DOWN):
			draw_line(Vector2(r.position.x, r.end.y), r.end, edge, width)
		if not inside.has(tile + Vector2i.LEFT):
			draw_line(r.position, Vector2(r.position.x, r.end.y), edge, width)
		if not inside.has(tile + Vector2i.RIGHT):
			draw_line(Vector2(r.end.x, r.position.y), r.end, edge, width)


## The tile the pointer was last over, for the parts it lights (_draw_parts).
var _hover_tile := Vector2i(-99999, -99999)


## The pointer has come onto `tile`: the board is drawn again if a part could
## light up or go dark for it.
func _note_hover(tile: Vector2i):
	if _technique != null and tile != _hover_tile:
		_technique.preview(tile)
	if tile == _hover_tile:
		return
	var was_on_somebody: bool = _hover_tile != NO_HOVER and combat != null and _soft_fills != null \
		and (not combat.combatants_at(_hover_tile).is_empty() or combat.is_breakable_tile(_hover_tile))
	_hover_tile = tile
	# A barrel's health shows while the pointer is on it too (health_bars).
	if combat != null and _soft_fills != null and combat.is_breakable_tile(tile):
		was_on_somebody = true
	_light_their_face(tile)
	# The tile pointed at stays in view through anything lifted in front of it (DepthView's cutaway).
	if combat != null and combat.depth_view != null and is_instance_valid(combat.depth_view):
		combat.depth_view.more_cuts = [] if tile == NO_HOVER else [tile_map.to_global(tile_map.map_to_local(tile))]
	if combat != null and _soft_fills != null and (was_on_somebody or not combat.combatants_at(tile).is_empty()):
		# Their health shows while the pointer is on them (_draw_health).
		queue_redraw()
	elif combat != null and not combat.part_marks().is_empty():
		queue_redraw()
	elif combat != null and combat.game_ui != null and combat.game_ui.get("_ready_marking") is Dictionary \
			and not combat.game_ui.get("_ready_marking").is_empty():
		queue_redraw()


## Under anybody holding a spell on a tether (Combat "Tethers"), what is left
## of it: a thin violet bar along the bottom of their square - for the
## other side's casters too, whose portraits are not on the HUD.
const TETHER_COLOUR := Color("9d7fe0")
## The threads from whoever holds a tether to what it holds are drawn by two of these (_keep_the_threads).
const TetherThreads := preload("res://control/TetherThreads.gd")
var _threads_lit: Node2D = null
var _threads_unlit: Node2D = null

## A wall about to go up: how it will run, over the tiles it will take, up to the far edges of its ends as it is drawn.
func _draw_wall_to_be():
	if not aiming_a_walls_end() or _ally_target_position == null:
		return
	var from: Vector2 = tile_map.map_to_local(_teleport_subject)
	var line: Vector2 = _ally_target_position - from
	if line.length() < 1.0:
		return
	var way := Vector2(signf(line.x), signf(line.y)) * Grid.HALF_TILE
	draw_line(from - way, _ally_target_position + way, WALL_TO_BE_COLOUR, Grid.TILE_SIZE * 0.5)


## The bar under whoever holds a tether. The thread from them to what it holds - who is doing this to whom, and where to
## right click (the designer, 2026-11-07) - is TetherThreads'. Nothing of the other side's shows while they are hidden or
## invisible (the designer, 2026-11-17: "have it also hide if it is an opponent's").
func _draw_tether():
	for comb in combat.combatants:
		if not comb.get("alive", false) or not Combat.holds_tether(comb) or comb.has("riding"):
			continue
		if combat.unseen_by_party(comb) or (comb.get("side", Combat.Group.PLAYERS) != Combat.Group.PLAYERS and combat.out_of_sight(comb)):
			continue
		var square := combat.rect_of(comb)
		var top_left := _tile_rect(square.position).position
		var bottom_right := _tile_rect(square.end - Vector2i.ONE).end
		var width := bottom_right.x - top_left.x
		var under := Rect2(Vector2(top_left.x + width * 0.1, bottom_right.y - 7.0), Vector2(width * 0.8, 6.0))
		draw_rect(under, Color(0.08, 0.06, 0.12, 0.85))
		var held: Dictionary = comb.tether
		var share := clampf(held.bar / maxf(held.max, 1.0), 0.0, 1.0)
		draw_rect(Rect2(under.position, Vector2(under.size.x * share, under.size.y)), TETHER_COLOUR)


## Keeps the two that draw the tethers' threads (TetherThreads): the lit one over the figures, the unlit one with this
## board's own marks, over the floor and its shade and under the figures.
func _keep_the_threads():
	if combat == null or not is_instance_valid(combat) or not TetherThreads.shown():
		return
	if combat.get_node_or_null("../Terrain/TileMap") == null:
		return
	if _threads_lit == null or not is_instance_valid(_threads_lit):
		_threads_lit = TetherThreads.new()
		_threads_lit.combat = combat
		_threads_lit.controller = self
		_threads_lit.z_as_relative = false
		_threads_lit.z_index = TetherThreads.LIT_Z
		combat.combatant_layer().add_child(_threads_lit)
	if _threads_unlit == null or not is_instance_valid(_threads_unlit):
		_threads_unlit = TetherThreads.new()
		_threads_unlit.lit = false
		_threads_unlit.combat = combat
		_threads_unlit.controller = self
		add_child(_threads_unlit)


## A small bar under somebody while they are hurt or the pointer is on them, or all of them while the danger key is held (the
## designer's pick of 2026-11-07). Overhealth in pale on the end of it. Nobody hidden from the player is given away.
const HEALTH_BAR_HEIGHT := 12.0
const HEALTH_BAR_BACK := Color(0.05, 0.05, 0.08, 0.85)
const HEALTH_BAR_ALLY := Color(0.42, 0.85, 0.5)
const HEALTH_BAR_FOE := Color(0.92, 0.36, 0.32)
const HEALTH_BAR_OVER := Color(0.85, 0.92, 1.0)
## The end of the bar that has been devoured (Combat "Devouring"): health no heal reaches until it comes back.
const HEALTH_BAR_DEVOURED := Color(0.55, 0.62, 0.22, 0.95)
## A thing that breaks - a keg, a Cracked Wall, a barrel of the map (Combat "Things that break"): neither side's colour.
const HEALTH_BAR_THING := Color(0.85, 0.68, 0.42)


## Whoever may have a bar: the living, standing on their own, and of the things only those that break (the designer, 2026-12-04:
## "Allow the player to see the hp of breakable objects"), not an image of one.
func combatants_with_bars() -> Array:
	return combat.combatants.filter(func(comb): return comb.get("alive", false) and comb.has("hp") and not comb.has("riding") \
		and (not comb.has("object") or Combat.is_structure(comb)))


## Room between two bars that would otherwise lie on one another (_unstacked).
const HEALTH_BAR_GAP := 6.0


## Every bar on the board now, placed: [{who, rect, share, fill, devoured, over}] - `who` an id, or the tile of a barrel of the
## map; `share` how full, `devoured` and `over` the shares at its end (Combat "Devouring", overhealth). A barrel's while it is
## hurt, the pointer is on it or the danger key is held; somebody's the same (the designer's pick of 2026-11-07), and while it
## still shows what their health has just done (_note_health): mended to full they would otherwise lose it before it had filled.
## Somebody just felled keeps theirs until the last blow has emptied it. Small ones sharing a tile each have theirs under their
## own figure, and no two bars lie on one another: a later one goes up a bar's height until it is clear (the designer,
## 2026-12-05: several on one tile showed "one over the other").
func health_bars() -> Array:
	var bars := []
	for tile in combat.breakable_tiles():
		if not combat.tile_health.has(tile) and not _showing_danger and _hover_tile != tile:
			continue
		var square := _tile_rect(tile)
		bars.append({"who": tile, "rect": Rect2(Vector2(square.position.x + square.size.x * 0.14, square.end.y - 7.0 - HEALTH_BAR_HEIGHT - 2.0),
			Vector2(square.size.x * 0.72, HEALTH_BAR_HEIGHT)),
			"share": clampf(float(combat.tile_health_of(tile)) / maxf(float(combat.breakable_health(tile)), 1.0), 0.0, 1.0),
			"fill": HEALTH_BAR_THING, "devoured": 0.0, "over": 0.0})
	for comb in combatants_with_bars():
		if combat.unseen_by_party(comb):
			continue
		var hurt: bool = comb.hp < comb.get("max_hp", comb.hp)
		if not hurt and not _showing_danger and not _target_cues.has(comb.id) and not _bar_changes.has(comb.id) \
				and not (_hover_tile != NO_HOVER and combat.covers(comb, _hover_tile)):
			continue
		bars.append(_bar_of(comb))
	# The felled last, so theirs are the ones to make room.
	for comb in combat.combatants:
		if not comb.get("alive", false) and _bar_changes.has(comb.get("id", -1)) and comb.hp <= 0 and not comb.has("riding") \
				and not comb.has("object") and not comb.get("illusion", false) and not combat.unseen_by_party(comb):
			bars.append(_bar_of(comb))
	return _unstacked(bars)


func _bar_of(comb: Dictionary) -> Dictionary:
	var most: float = maxf(float(comb.get("max_hp", 1)), 1.0)
	var share: float = clampf(float(comb.hp) / most, 0.0, 1.0)
	var fill := HEALTH_BAR_ALLY if comb.get("side", 0) == 0 else HEALTH_BAR_FOE
	if comb.has("object"):
		fill = HEALTH_BAR_THING
	return {"who": comb.get("id", -1), "rect": _bar_rect_of(comb), "share": share, "fill": fill,
		"devoured": clampf(float(Combat.drained_of(comb, "max_hp")) / most, 0.0, 1.0),
		"over": clampf(float(comb.get("temp_hp", 0)) / most, 0.0, 1.0 - share)}


## Where `comb`'s bar goes: along the bottom of the square they cover, up with them on raised ground (Depth); or, one of several
## small ones on a tile, under their own figure (Combat.drawing_offset), as narrow as they are drawn.
func _bar_rect_of(comb: Dictionary) -> Rect2:
	var lift := 0.0
	var bar_sprite = comb.get("sprite")
	if bar_sprite != null and is_instance_valid(bar_sprite):
		lift = bar_sprite.ground_lift
	var size: int = comb.get("size", Sizes.Size.HUMAN)
	if Sizes.shares(size) and combat.combatants_at(comb.position).size() > 1:
		var scale := Sizes.draw_scale(size)
		var middle: Vector2 = _tile_rect(comb.position).get_center() + combat.drawing_offset(comb) - Vector2(0.0, lift)
		var width := Grid.TILE_SIZE * 0.72 * scale
		var height := HEALTH_BAR_HEIGHT * clampf(scale * 2.0, 0.5, 1.0)
		return Rect2(Vector2(middle.x - width / 2.0, middle.y + Grid.TILE_SIZE * 0.42 * scale + 2.0), Vector2(width, height))
	var square := combat.rect_of(comb)
	# Under their figure, while it is still on its way there (Combat "Carried off, seen").
	var behind := combat.still_to_go(comb)
	var left := _tile_rect(square.position).position.x + behind.x
	var right := _tile_rect(square.end - Vector2i.ONE).end.x + behind.x
	var bottom := _tile_rect(square.end - Vector2i.ONE).end.y - lift + behind.y
	return Rect2(Vector2(left + (right - left) * 0.14, bottom - 7.0 - HEALTH_BAR_HEIGHT - 2.0), Vector2((right - left) * 0.72, HEALTH_BAR_HEIGHT))


## `bars` (anything with a `rect`) with none on another: each, in order, raised by its own height and
## HEALTH_BAR_GAP until it touches none placed before.
static func _unstacked(bars: Array) -> Array:
	var placed: Array[Rect2] = []
	for bar in bars:
		var rect: Rect2 = bar.rect
		for i in 16:
			if not placed.any(func(other: Rect2): return other.grow(HEALTH_BAR_GAP / 2.0).intersects(rect.grow(HEALTH_BAR_GAP / 2.0))):
				break
			rect.position.y -= rect.size.y + HEALTH_BAR_GAP
		bar.rect = rect
		placed.append(rect)
	return bars


## What the bars on the board show of health as it changes, as the portraits' do (HealthBarMarks, whose timings and looks these are):
## what was lost stays a moment and shrinks, what comes back fills, the bar shakes and glows (the designer, 2026-12-24, H1, H2 and
## H6 of docs/handoff_2026-12-12.md). Found by looking: each time the board is drawn, everybody's health is held to what it was
## the last time, so whatever hurt or mended them is shown, by whatever way. By id, or by tile for a barrel of the map.
var _bar_health := {}
## The changes still to be seen, by the same; while there are any the board is drawn every frame (_process), and once more after.
var _bar_changes := {}
var _bars_changing := false
## What a thing's bar has lost, paler than the gold of the rest, which is nearly a thing's own colour.
const HEALTH_BAR_THING_LOST := Color(1.0, 0.95, 0.8, 0.9)


func _note_health():
	for who in _bar_changes.keys():
		if not _bar_changes[who].playing():
			_bar_changes.erase(who)
	for comb in combat.combatants:
		if comb.has("hp") and (not comb.has("object") or Combat.is_structure(comb)):
			_note_bar(comb.get("id", -1), comb.hp, comb.get("max_hp", 1), comb)
	for tile in combat.tile_health:
		# Only a barrel already hurt is in there: until then it had all of it.
		var most: int = combat.breakable_health(tile)
		if not _bar_health.has(tile):
			_bar_health[tile] = most
		_note_bar(tile, combat.tile_health_of(tile), most)
	_bars_changing = not _bar_changes.is_empty()


func _note_bar(who, hp: int, most: int, comb: Dictionary = {}):
	hp = maxi(hp, 0)
	var before: int = _bar_health.get(who, hp)
	_bar_health[who] = hp
	# What happens to somebody the player cannot see is not given away, and a fight being caught up with goes by unshown.
	if before == hp or Net.catching_up() or (not comb.is_empty() and combat.unseen_by_party(comb)):
		return
	if not _bar_changes.has(who):
		_bar_changes[who] = HealthBarMarks.Change.new()
	_bar_changes[who].goes(before, hp, most)


func _draw_health():
	if _soft_fills == null:
		return
	_note_health()
	for bar in health_bars():
		var whole: Rect2 = bar.rect
		var change: HealthBarMarks.Change = _bar_changes.get(bar.who)
		if change != null:
			whole.position.x += change.aside(whole.size.y)
		draw_rect(whole.grow(2.0), HEALTH_BAR_BACK)
		var cue: int = _target_cues.get(bar.who, 0)
		var fill: Color = bar.fill
		if cue > 0:
			fill = fill.lerp(HITTING, 0.65 if cue == 2 else 0.35)
			draw_rect(whole.grow(2.0), HITTING, false, 2.0 if cue == 2 else 1.0)
		draw_rect(Rect2(whole.position, Vector2(whole.size.x * bar.share, whole.size.y)), fill)
		# Lit green a moment, mended by eating (flash_healed), which is its glow then.
		var mended := _healed_flash_now(bar.who)
		if change != null:
			change.draw_on(self, whole, HEALTH_BAR_THING_LOST if bar.fill == HEALTH_BAR_THING else HealthBarMarks.DRAIN, mended <= 0.0)
		if mended > 0.0:
			draw_rect(Rect2(whole.position, Vector2(whole.size.x * bar.share, whole.size.y)).grow(1.5), Color(0.6, 1.0, 0.65, 0.85 * mended))
		# What has been devoured of their maximum health (Combat "Devouring"), at the bar's end: no heal reaches it. Flashing just
		# after it grows (flash_devoured).
		if bar.devoured > 0.0:
			var devoured := Rect2(Vector2(whole.end.x - whole.size.x * bar.devoured, whole.position.y), Vector2(whole.size.x * bar.devoured, whole.size.y))
			draw_rect(devoured, HEALTH_BAR_DEVOURED)
			var flash := _devoured_flash_now(bar.who)
			if flash > 0.0:
				draw_rect(devoured.grow(1.0), Color(1.0, 0.35, 0.3, 0.85 * flash))
		if bar.over > 0.0:
			draw_rect(Rect2(whole.position + Vector2(whole.size.x * bar.share, 0.0), Vector2(whole.size.x * bar.over, whole.size.y)), HEALTH_BAR_OVER)


## How long the devoured end of a bar flashes once it grows (MoveFeel.drained), in seconds. PROPOSAL.
const DEVOURED_FLASH_SECONDS := 0.7
## Whose bar's devoured end is flashing: id -> the time it stops, in msec.
var _devoured_flash := {}


## The devoured end of `comb`'s bar flashing a moment (MoveFeel.drained, which keeps the board drawn meanwhile).
func flash_devoured(comb: Dictionary):
	_devoured_flash[comb.get("id", -1)] = Time.get_ticks_msec() + int(DEVOURED_FLASH_SECONDS * 1000.0)
	queue_redraw()


## How strong the flash on `who`'s bar is now, 1 as it begins to 0 when it is over.
func _devoured_flash_now(who) -> float:
	if typeof(who) != TYPE_INT or not _devoured_flash.has(who):
		return 0.0
	var left := float(int(_devoured_flash[who]) - Time.get_ticks_msec()) / (DEVOURED_FLASH_SECONDS * 1000.0)
	if left <= 0.0:
		_devoured_flash.erase(who)
		return 0.0
	return absf(sin(left * PI * 3.0)) * left


## How long a bar is lit green once it is mended by eating (MoveFeel.eaten_from: Erysichthon fed from a tree; the designer,
## 2026-12-11, T3), in seconds. PROPOSAL.
const HEALED_FLASH_SECONDS := 0.9
## Whose bar is lit green: id -> the time it stops, in msec.
var _healed_flash := {}


## `comb`'s bar lit green a moment (MoveFeel.eaten_from, whose thread keeps the board drawn meanwhile).
func flash_healed(comb: Dictionary):
	_healed_flash[comb.get("id", -1)] = Time.get_ticks_msec() + int(HEALED_FLASH_SECONDS * 1000.0)
	queue_redraw()


## How strongly `who`'s bar is lit green now: pulsing twice, from 1 down to 0 when it is over.
func _healed_flash_now(who) -> float:
	if typeof(who) != TYPE_INT or not _healed_flash.has(who):
		return 0.0
	var left := float(int(_healed_flash[who]) - Time.get_ticks_msec()) / (HEALED_FLASH_SECONDS * 1000.0)
	if left <= 0.0:
		_healed_flash.erase(who)
		return 0.0
	return absf(sin(left * PI * 2.0)) * left


## Which of several on one tile the target picker has lit (combat_ui.pick_target): ringed on the board, so four rats alike are
## told apart. NOBODY_CHOSEN for none, Combat.AIM_AT_THE_TILE for the barrel there.
var _lit_choice := NOBODY_CHOSEN
var _picking_tile := Vector2i.ZERO


func light_choice(id: int):
	_lit_choice = id
	queue_redraw()


func _draw_lit_choice():
	if not picking_a_target or _lit_choice == NOBODY_CHOSEN:
		return
	if _lit_choice == Combat.AIM_AT_THE_TILE:
		draw_rect(_tile_rect(_picking_tile).grow(-Grid.TILE_SIZE * 0.06), HIGHLIGHT_EDGE, false, EDGE_WIDTH)
		return
	var comb: Dictionary = combat.combatant_with_id(_lit_choice)
	if comb.is_empty() or not comb.has("position"):
		return
	var middle: Vector2 = _tile_rect(comb.position).get_center() + combat.drawing_offset(comb)
	var across: float = Grid.TILE_SIZE * float(comb.get("span", 1)) * Sizes.draw_scale(comb.get("size", Sizes.Size.HUMAN), comb.get("span", 1)) / float(maxi(comb.get("span", 1), 1))
	draw_arc(middle, maxf(across * 0.55, Grid.TILE_SIZE * 0.12), 0.0, TAU, 40, HIGHLIGHT_EDGE, EDGE_WIDTH)


## What is in a devourer's belly (Combat "Devouring", belly_marks)), always on show: the spells and items it holds, their icons
## in a row over the belly, so everybody can see what tearing it open gives back.
const BELLY_ICON_SHARE := 0.42


func _draw_bellies():
	for mark in combat.belly_marks():
		if mark.icons.is_empty() or mark.tiles.is_empty():
			continue
		var middle := Vector2.ZERO
		for tile in mark.tiles:
			middle += tile_map.map_to_local(tile)
		middle /= float(mark.tiles.size())
		var side := Grid.TILE_SIZE * BELLY_ICON_SHARE
		var gap := side * 0.12
		var width: float = mark.icons.size() * side + (mark.icons.size() - 1) * gap
		var at := middle - Vector2(width / 2.0, side / 2.0)
		for icon in mark.icons:
			var box := Rect2(at, Vector2(side, side))
			draw_rect(box.grow(side * 0.08), Color(0.08, 0.1, 0.05, 0.75))
			draw_texture_rect(icon, box, false)
			draw_rect(box.grow(side * 0.08), PART_COLOURS[BodyPartDefinition.Broken.GIVES_BACK], false, EDGE_WIDTH)
			at.x += side + gap


## Each part tinted in its colour (PART_COLOURS), the one under the pointer brighter and thicker-edged, a broken one grey and crossed
## out. All of them while aiming; otherwise only those of whoever the pointer is on. What each is and what breaking it does is said in
## the previews, not written here (Combat.parts_said; the designer, 2026-12-10).
func _draw_parts():
	var pointed = get_combatant_at_position(_hover_tile)
	# Aiming, only the part the move would strike is lit (Combat.part_struck_by): none for an area, a charge, a throw or a move
	# that does no damage, and from inside him the belly, whatever is pointed at. They are all shown.
	var struck := -1
	if _technique != null:
		struck = _technique.hover.get("part", -1) if _technique.first.is_empty() else -1
	elif _skill_selected and pointed != null:
		struck = combat.part_struck_by(aiming_caster(), pointed, SkillDatabase.skills.get(_selected_skill), _hover_tile)
	for mark in combat.part_marks():
		if not _skill_selected and (pointed == null or pointed.get("id", -1) != mark.id):
			continue
		var under: bool = _hover_tile in mark.tiles if not _skill_selected \
				else pointed != null and pointed.get("id", -1) == mark.id and mark.index == struck
		var colour: Color = PART_BROKEN_COLOUR if mark.broken else PART_COLOURS.get(mark.kind, Color.WHITE)
		var fill := Color(colour, 0.4 if under else 0.16)
		var edge := Color(colour, 1.0 if under else 0.8)
		_draw_area(mark.tiles, fill, edge, EDGE_WIDTH * (2.0 if under else 1.0))
		if mark.broken:
			for tile in mark.tiles:
				var r := _tile_rect(tile).grow(-Grid.TILE_SIZE * 0.2)
				draw_line(r.position, r.end, edge, EDGE_WIDTH)
				draw_line(Vector2(r.end.x, r.position.y), Vector2(r.position.x, r.end.y), edge, EDGE_WIDTH)

## --- The danger view ---
##
## Held on Shift: every tile an enemy the player can see could reach and hit on
## its next turn, redder where more of them could, and an orange edge on every
## tile a player would set off somebody's reaction by stepping out of. Worked
## out once, when the key goes down - see Combat.threat_map.

var _showing_danger := false
var _danger: Dictionary = {}
## The open ground washed red while somebody could strike everybody wherever they stand (Feast; Combat.threat_map's
## "everywhere"), worked out with the rest as the key goes down. Empty otherwise.
var _danger_wash: Array = []

## How red the whole field is washed for a move that reaches everybody (Feast): fainter than the faintest stripe. PROPOSAL.
const DANGER_WASH := Color(0.9, 0.18, 0.15, 0.12)


func set_danger_view(on: bool):
	if on == _showing_danger:
		return
	_showing_danger = on
	_danger = combat.threat_map() if on and combat != null else {}
	_danger_wash = _open_ground() if not _danger.get("everywhere", []).is_empty() else []
	var hud = combat.game_ui if combat != null else null
	if hud != null and hud.has_method("set_danger_legend"):
		hud.set_danger_legend(on, _danger.get("everywhere", []))
	queue_redraw()


## Every tile of the board somebody could stand on, the walls left out: the ground a move over the whole field reaches.
func _open_ground() -> Array:
	var open := []
	for tile in tile_map.get_used_cells(0):
		if not _blocking_lookup[0].has(tile):
			open.append(tile)
	return open


## The open ground washed red for a move that reaches everybody (empty with none), for a test.
func danger_wash() -> Array:
	return _danger_wash


func is_showing_danger() -> bool:
	return _showing_danger


## What the danger view is showing: {"threat": {tile: count}, "reaction": {tile: true}}.
func danger() -> Dictionary:
	return _danger


func _notification(what):
	# Let go of Shift in another window and the key-up never arrives here.
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		set_danger_view(false)


func _draw_danger():
	var threat: Dictionary = _danger.get("threat", {})
	# Soft, striped, and a touch stronger as more of them could reach it, in steps.
	var by_how_many := {}
	for tile in threat:
		# The walls themselves say nothing - nobody stands in one.
		if _blocking_lookup[0].has(tile):
			continue
		var many: int = mini(threat[tile], 4)
		if not by_how_many.has(many):
			by_how_many[many] = []
		by_how_many[many].append(tile)
	for many in by_how_many:
		if _soft_fills != null:
			_draw_area(by_how_many[many], Color(DANGER_FILL, clampf(0.2 + 0.1 * float(many - 1), 0.2, 0.5)), Color(DANGER_FILL, 0.6), EDGE_WIDTH * 0.7, SoftAreas.Pattern.STRIPES)
		else:
			for tile in by_how_many[many]:
				draw_rect(_tile_rect(tile), Color(DANGER_FILL, clampf(0.16 + 0.1 * float(many - 1), 0.16, 0.5)))
	for tile in _danger.get("reaction", {}):
		if _blocking_lookup[0].has(tile):
			continue
		if _soft_fills != null:
			# A reaction waits there: a ring, not a colour alone.
			draw_arc(_tile_rect(tile).get_center(), float(Grid.TILE_SIZE) * 0.3, 0.0, TAU, 28, REACTION_EDGE, 8.0, true)
		else:
			draw_rect(_tile_rect(tile).grow(-12.0), REACTION_EDGE, false, 8.0)


## --- Pointing somebody out ---
##
## A gold outline on whoever the cursor is over in the turn queue or the party
## column, so a face on the HUD can be found on the map.

var _highlight_tile = null


func highlight_unit(comb: Dictionary):
	var hidden = not comb.is_empty() and combat.unseen_by_party(comb)
	_highlight_tile = null if comb.is_empty() or not comb.get("alive", false) or hidden else combat.rect_of(comb)
	queue_redraw()


func clear_highlight():
	_highlight_tile = null
	queue_redraw()


## Asks the HUD to show the card for whoever `comb` is, or to put it away.
## Nobody hidden from the player is ever shown - it would say where they are.
func _card_for(comb):
	var hud = combat.game_ui if combat != null else null
	if hud == null or not hud.has_method("show_unit_card"):
		return
	if comb == null or comb.is_empty() or not comb.alive or combat.unseen_by_party(comb):
		hud.hide_unit_card()
	else:
		hud.show_unit_card(comb)


## --- The board without its squares ---
##
## The designer's "A" of 2026-11-07 (docs/proposals_2026-11-07.md section 13). The rules stay on tiles. What changes is what shows:
## areas are soft patches (SoftAreas), and how far somebody can walk is one outline, the path a curve of dots that ends on a tile
## and walking follows a curve through the tiles (_walk_curve). The grid lines fade away but near the pointer while moving or aiming
## (_fade_the_grid), and GameSettings.grid_always keeps them up for anybody who likes to count (Options). All numbers PROPOSAL. None of it is
## made headless.

var _soft_fills: SoftAreas = null
var _soft_edges: SoftAreas = null
var _soft_list: Array = []
var _grid: GridOverlay = null


func _set_up_soft_board():
	if not LightView.shown() or _soft_fills != null:
		return
	_soft_fills = SoftAreas.new(false)
	_soft_edges = SoftAreas.new(true)
	_soft_fills.light_mask = light_mask
	_soft_edges.light_mask = light_mask
	add_child(_soft_fills)
	add_child(_soft_edges)
	_grid = _find_grid(get_node_or_null("../Terrain"))
	if _grid != null:
		_grid.fades = true


func _find_grid(node: Node) -> GridOverlay:
	if node == null:
		return null
	for child in node.get_children():
		if child is GridOverlay:
			return child
		var found := _find_grid(child)
		if found != null:
			return found
	return null


## The pointer on somebody lights their face in the turn queue (combat_ui.light_face_of).
func _light_their_face(tile: Vector2i):
	var hud = combat.game_ui if combat != null else null
	if hud == null or not hud.has_method("light_face_of"):
		return
	for comb in combat.combatants_at(tile):
		if comb.get("alive", false) and not comb.has("object") and not combat.unseen_by_party(comb):
			hud.light_face_of(comb)
			return
	hud.light_face_of({})


func _board_changed(_list: Array = []):
	_hittable_dirty = true
	queue_redraw()


func _corner_of_tile(tile: Vector2i) -> Vector2:
	return tile_map.map_to_local(tile) - Grid.HALF_TILE


## How strongly the grid shows now: everywhere, and near the pointer. Eases towards it.
## Where the grid takes the pointer to be, for looking at it without moving the mouse (a screenshot driver).
var grid_pointer_at := Vector2.INF
const GRID_RESTING := [0.0, 0.0]
const GRID_MOVING := [0.06, 0.34]
const GRID_AIMING := [0.12, 0.42]
const GRID_ALWAYS := [0.3, 0.42]
## How far round the pointer it shows, in tiles.
const GRID_NEAR_TILES := 5.0
const GRID_EASE := 6.0


func _fade_the_grid(delta: float):
	if _grid == null or not is_instance_valid(_grid):
		return
	var wanted: Array = GRID_RESTING
	if GameSettings.grid_always():
		wanted = GRID_ALWAYS
	elif player_turn == true and _skill_selected:
		wanted = GRID_AIMING
	elif player_turn == true and (_arrived == false or _hover_tile != NO_HOVER):
		wanted = GRID_MOVING
	var ease_by: float = minf(delta * GRID_EASE, 1.0)
	_grid.whole = lerpf(_grid.whole, wanted[0], ease_by)
	_grid.near = lerpf(_grid.near, wanted[1], ease_by)
	_grid.pointer = grid_pointer_at if grid_pointer_at != Vector2.INF else _grid.get_global_mouse_position()
	_grid.near_reach = GRID_NEAR_TILES * float(Grid.TILE_SIZE)
	_grid.apply()


const NO_HOVER := Vector2i(-99999, -99999)
## Quiet, so what is on the ground still shows through (the designer, 2026-11-07: "a bit too bright"). PROPOSAL.
const MOVE_FILL := Color(0.55, 0.72, 0.9, 0.035)
## Its outline a bit brighter (the designer, 2026-11-21: "make the outline of the blue area that shows where a player can move a
## bit brighter"; it was 0.62, 0.8, 0.95 at 0.45).
const MOVE_EDGE := Color(0.7, 0.87, 1.0, 0.62)
const MOVE_EDGE_WIDTH := 4.0
## How far they can walk from here, worked out only when something it goes by has changed.
var _walk_reach: Array = []
var _walk_reach_key := []
## Goes up whenever who stands where is worked out again.
var _occupancy_version := 0


func _walk_reach_now(walker: Dictionary) -> Array:
	var key := [walker.get("id", -1), walker.position, movement, combat.round_number, _occupancy_version]
	if key != _walk_reach_key:
		_walk_reach_key = key
		_walk_reach = get_reachable_tiles(walker.position, combat.terrain_class(walker), movement, walker).keys()
	return _walk_reach


## Where a walk would go: a curve through the tiles, a dot on each, the last one a ring. Solid while there is movement for it, and
## hollow past that, so it isn't colour alone that tells them apart.
# PROPOSAL first threatened step and its source. Drawing never asks the AI to act.
var _crossings := []


func _draw_walk_path():
	var warned := false
	var walker = combat.get_current_combatant()
	var left: int = movement
	var tile := float(Grid.TILE_SIZE)
	if _path.size() >= 2:
		var line := PackedVector2Array()
		for i in range(_path.size() - 1):
			for step in 8:
				line.append(_walk_curve(i, float(step) / 8.0))
		line.append(_path[_path.size() - 1])
		draw_polyline(line, Color(0.75, 0.88, 1.0, 0.42), tile * 0.016, true)
	for i in range(_path.size()):
		var point: Vector2 = _path[i]
		if i > 0:
			left -= _step_cost(tile_map.local_to_map(point))
		var can: bool = left >= 0
		if i > 0 and can and not warned:
			var before := tile_map.local_to_map(_path[i - 1])
			var after := tile_map.local_to_map(point)
			for area in _crossings:
				if area.tiles.has(before) == area.leaving and area.tiles.has(after) != area.leaving:
					var hue := REACTS_AS_YOU_LEAVE if area.leaving else REACTS_AS_YOU_ENTER
					draw_dashed_line(tile_map.map_to_local(area.at), point, hue, 3.0, 9.0)
					draw_arc(point, tile * 0.32, 0, TAU, 24, hue, 4)
					draw_string_outline(ThemeDB.fallback_font, point + Vector2(8, -9), ("Leave · " if area.leaving else "Enter · ") + area.skill, HORIZONTAL_ALIGNMENT_LEFT, -1, 16, 5, Color.BLACK)
					draw_string(ThemeDB.fallback_font, point + Vector2(8, -9), ("Leave · " if area.leaving else "Enter · ") + area.skill, HORIZONTAL_ALIGNMENT_LEFT, -1, 16, hue)
					warned = true
		if i == _path.size() - 1 and i > 0:
			draw_arc(point, tile * 0.16, 0.0, TAU, 32, Color(0.62, 0.8, 1.0, 0.95) if can else Color(1.0, 1.0, 1.0, 0.85), tile * 0.026, true)
		elif i > 0:
			if can:
				draw_circle(point, tile * 0.05, Color(0.62, 0.8, 1.0, 0.95))
			else:
				draw_arc(point, tile * 0.05, 0.0, TAU, 16, Color(1.0, 1.0, 1.0, 0.8), tile * 0.016, true)


## Point `t` of the way along the walk's piece from `_path[i]` to the next: a curve through every tile on the way, so a walk leans
## round its corners and still stands on each tile as it comes to it. A jump between floors keeps nothing of its neighbours.
func _walk_curve(i: int, t: float) -> Vector2:
	var from: Vector2 = _path[i]
	var to: Vector2 = _path[i + 1]
	var longest: float = float(Grid.TILE_SIZE) * 2.0
	if from.distance_to(to) > longest:
		return from.lerp(to, t)
	var before: Vector2 = _path[i - 1] if i > 0 else from - (to - from)
	var after: Vector2 = _path[i + 2] if i + 2 < _path.size() else to + (to - from)
	if before.distance_to(from) > longest:
		before = from - (to - from)
	if after.distance_to(to) > longest:
		after = to + (to - from)
	# Catmull-Rom, a little tighter than its usual tension, so it doesn't swing wide of a corner.
	var tension := 0.38
	var m0: Vector2 = (to - before) * tension
	var m1: Vector2 = (after - from) * tension
	var t2: float = t * t
	var t3: float = t2 * t
	return from * (2.0 * t3 - 3.0 * t2 + 1.0) + m0 * (t3 - 2.0 * t2 + t) + to * (-2.0 * t3 + 3.0 * t2) + m1 * (t3 - t2)


## A mark on one tile, by what it is for: round, and not told apart by colour alone.
func _draw_aim_mark(centre: Vector2, colour: Color, crossed: bool = false, cross_hairs: bool = false):
	var tile := float(Grid.TILE_SIZE)
	draw_arc(centre, tile * 0.36, 0.0, TAU, 40, colour, tile * 0.024, true)
	if cross_hairs:
		for way in [Vector2.UP, Vector2.DOWN, Vector2.LEFT, Vector2.RIGHT]:
			draw_line(centre + way * tile * 0.26, centre + way * tile * 0.44, colour, tile * 0.024, true)
	if crossed:
		var reach := tile * 0.2
		draw_line(centre + Vector2(-reach, -reach), centre + Vector2(reach, reach), colour, tile * 0.024, true)
		draw_line(centre + Vector2(-reach, reach), centre + Vector2(reach, -reach), colour, tile * 0.024, true)


func _draw():
	_soft_list = []
	# Whoever is hurt shows it as it happens.
	if _soft_fills != null and combat != null and not combat.update_combatants.is_connected(_board_changed):
		combat.update_combatants.connect(_board_changed)
	if _soft_fills != null and combat != null:
		_refresh_target_cues()
	_draw_board()
	if combat is Combat and combat.trial != null:
		combat.trial.draw_cover(self)
	if _soft_fills != null:
		_soft_fills.show_list(_soft_list)
		_soft_edges.show_list(_soft_list)


## The ring, outline and health and queue marks use the same target ids.
## Their colours, line weights and emphasis are PROPOSAL.
const HITTING := Color(0.94, 0.88, 0.57)
const REACTS_AS_YOU_ENTER := Color(1.0, 0.55, 0.28, 1.0)
const REACTS_AS_YOU_LEAVE := Color(0.93, 0.45, 0.61, 1.0)
## Made easier to see (the designer, 2026-12-12, of the dashed edges alone: "the range isn't that easily visible"): a faint striped
## wash over the tiles a reaction reaches, in its colour (`REACH_WASH` of it), and the dashed edge at least `REACH_LINE_PIXELS` of the
## screen wide whatever the zoom, over a dark backing (`REACH_BACKING`, `REACH_BACKING_PIXELS` wider) so it reads on any floor; the
## board is drawn again when the zoom changes by `REACH_REDRAW_SHARE` (_keep_reach_lines_wide). All PROPOSAL.
const REACH_WASH := 0.14
const REACH_LINE_PIXELS := 3.0
const REACH_BACKING := Color(0.05, 0.03, 0.05, 0.62)
const REACH_BACKING_PIXELS := 2.0
const REACH_REDRAW_SHARE := 0.15
var _reach_drawn_scale := 0.0
var _last_cue_aim := NO_HOVER
var _cue_subject := -1
var _hittable_dirty := true
var _hittable := {}
var _target_cues := {}


func _creatures_caught(caster: Dictionary, skill: SkillDefinition, tile: Vector2i) -> Array:
	if skill.throws:
		var thrown: Dictionary = combat.picked_up_at(_teleport_subject if picking_a_landing_tile() else tile, skill)
		if thrown.is_empty() or combat._thrown_as_a_friend(caster, thrown):
			return []
		if combat.things_trial != null and thrown.has("object"):
			return combat.things_trial.caught_if_thrown(caster, skill, thrown, tile) if picking_a_landing_tile() else [thrown]
		if picking_a_landing_tile():
			return [thrown] + combat._thrown_into(thrown, caster, tile)
		return [] if combat.throw_destinations(caster, skill, thrown).is_empty() else [thrown]
	if skill.charges_through:
		var charge: Dictionary = combat.charge_outcome(caster, skill, tile)
		var reached: Array = charge.get("aside", []).duplicate()
		for target in [charge.get("held", {}), charge.get("stopper", {})]:
			if not target.is_empty() and not reached.has(target):
				reached.append(target)
		return reached
	return combat.targets_if_aimed(caster, skill, tile)


func _refresh_target_cues():
	var marks := {}
	if _technique != null:
		marks = _technique.marks()
	elif _skill_selected:
		var skill: SkillDefinition = SkillDatabase.skills.get(_selected_skill)
		var caster := aiming_caster()
		if skill != null and (skill.deals_damage or skill.throws_only_things) and not caster.is_empty() and (not aimed_twice(skill) or skill.throws):
			if _hittable_dirty:
				_hittable.clear()
				if picking_a_landing_tile() and not thing_thrown(_teleport_subject).is_empty():
					# Whoever it could be thrown at, or go off beside: not asked of every tile it could go to.
					for target in combat.things_trial.could_catch(thing_thrown(_teleport_subject), _range_preview_positions):
						if _visible_creature(caster, target):
							_hittable[target.id] = 1
				elif combat.lands_on_one(caster, skill) and not skill.charges_through and not skill.throws:
					for target in combat.combatants:
						if not _visible_creature(caster, target):
							continue
						for tile in combat.tiles_of(target):
							if refusal_at(tile, target) == "" and combat.targets_if_aimed(caster, skill, tile).has(target):
								_hittable[target.id] = 1
								break
				else:
					for tile in _range_preview_positions:
						if refusal_at(tile, aim_subject_at(tile)) != "":
							continue
						for target in _creatures_caught(caster, skill, tile):
							if _visible_creature(caster, target):
								_hittable[target.id] = 1
				_hittable_dirty = false
			marks = _hittable.duplicate()
			var subject := cue_subject_at(_last_cue_aim) if _last_cue_aim != NO_HOVER else {}
			if _last_cue_aim != NO_HOVER and refusal_at(_last_cue_aim, subject) == "":
				var caught := _creatures_caught(caster, skill, _last_cue_aim)
				if combat.lands_on_one(caster, skill) and not skill.charges_through and not skill.throws and caught.size() > 1:
					var target_id: int = _lit_choice if picking_a_target else subject.get("id", -1)
					var chosen := caught.filter(func(target): return target.id == target_id)
					caught = chosen if not chosen.is_empty() else [caught[0]]
				for target in caught:
					if marks.has(target.id):
						marks[target.id] = 2
	if marks != _target_cues:
		_target_cues = marks
		_apply_target_cues.call_deferred()


func cue_subject_at(tile: Vector2i) -> Dictionary:
	if tile == _last_cue_aim and _cue_subject >= 0:
		return combat.combatant_with_id(_cue_subject)
	return aim_subject_at(tile)


func _visible_creature(caster: Dictionary, target: Dictionary) -> bool:
	return target.alive and not target.has("object") and not combat.unseen_by_party(target) \
		and not combat.hidden_from(caster, target)


func _apply_target_cues():
	if not is_instance_valid(combat):
		return
	for target in combat.combatants:
		var figure = target.get("sprite")
		if is_instance_valid(figure) and figure.has_method("set_aim_outline"):
			figure.set_aim_outline(_target_cues.get(target.get("id", -1), 0), HITTING)
	if is_instance_valid(combat.game_ui) and combat.game_ui.has_method("mark_hittable_faces"):
		combat.game_ui.mark_hittable_faces(_target_cues, HITTING)


func _draw_target_cues():
	for target in combat.combatants:
		var cue: int = _target_cues.get(target.get("id", -1), 0)
		if cue <= 0:
			continue
		var bar := _bar_rect_of(target)
		var centre := bar.get_center() - Vector2(0.0, bar.size.y * 1.8)
		var radius := bar.size.x * 0.60
		var ring := PackedVector2Array()
		for i in range(41):
			var angle := TAU * float(i) / 40.0
			ring.append(centre + Vector2(cos(angle) * radius, sin(angle) * radius * 0.36))
		draw_polyline(ring, Color(HITTING, 1.0 if cue == 2 else 0.7), 4.0 if cue == 2 else 2.0, true)


func _draw_melee_reaction_reach():
	if combat.combatants.is_empty() or combat.combat_over:
		return
	var mover: Dictionary = combat.get_current_combatant()
	_crossings.clear()
	var areas: Dictionary = combat.melee_reaction_tiles(mover, _crossings)
	var px := CameraController.pixels_per_unit(combat.camera) if combat.camera != null else 0.0
	_reach_drawn_scale = px
	var width := reach_line_width(px)
	var backing := width + (REACH_BACKING_PIXELS / px if px > 0.0 else REACH_BACKING_PIXELS)
	# The wash: what a reaction meets on entering in its colour, what only one on leaving does in the other.
	var entered: Dictionary = areas.get(SkillDefinition.Trigger.ENTERS_REACH, {})
	var left_only: Array = areas.get(SkillDefinition.Trigger.LEAVES_REACH, {}).keys().filter(func(tile): return not entered.has(tile))
	_draw_area(entered.keys(), Color(REACTS_AS_YOU_ENTER, REACH_WASH), Color(REACTS_AS_YOU_ENTER, 0.0), EDGE_WIDTH, SoftAreas.Pattern.STRIPES)
	_draw_area(left_only, Color(REACTS_AS_YOU_LEAVE, REACH_WASH), Color(REACTS_AS_YOU_LEAVE, 0.0), EDGE_WIDTH, SoftAreas.Pattern.STRIPES)
	for trigger in areas:
		var entering: bool = trigger == SkillDefinition.Trigger.ENTERS_REACH
		var ink := REACTS_AS_YOU_ENTER if entering else REACTS_AS_YOU_LEAVE
		# Entering's edge a line's width further in than leaving's, so the two side by side are both seen.
		var inset := backing * (1.5 if entering else 0.5)
		var tiles: Dictionary = areas[trigger]
		for pass_ink in [REACH_BACKING, ink]:
			for tile in tiles:
				var rect := _tile_rect(tile)
				for side in [Vector2i.UP, Vector2i.RIGHT, Vector2i.DOWN, Vector2i.LEFT]:
					if tiles.has(tile + side):
						continue
					var normal := Vector2(side)
					var centre := rect.get_center() + normal * (rect.size * 0.5 - Vector2.ONE * inset)
					var half := normal.orthogonal() * rect.size * 0.5
					draw_dashed_line(centre - half, centre + half, pass_ink, backing if pass_ink == REACH_BACKING else width,
						Grid.TILE_SIZE * 0.16, false, true)


## How wide the reaches' dashed edges are in the world's units, for the view drawn at `px` screen pixels a unit
## (CameraController.pixels_per_unit): `REACH_LINE_PIXELS` of the screen, never under 2 units. 0 is "not known": 2 units.
static func reach_line_width(px: float) -> float:
	return maxf(REACH_LINE_PIXELS / px, 2.0) if px > 0.0 else 2.0


## The reaches' edges were drawn for another zoom: draw the board again, so they keep their width on the screen.
func _keep_reach_lines_wide():
	if _reach_drawn_scale <= 0.0 or combat == null or combat.camera == null:
		return
	var px := CameraController.pixels_per_unit(combat.camera)
	if px > 0.0 and absf(px - _reach_drawn_scale) > _reach_drawn_scale * REACH_REDRAW_SHARE:
		_reach_drawn_scale = 0.0
		queue_redraw()


func _draw_board():
	# While the danger view is up and somebody could strike everybody wherever they stand (Feast): the whole field washed red,
	# plain, the first fill of all, so the stripes still show the worse ground and the light, Intuition's marks and the rest draw
	# over it (the designer, 2026-12-18). A possibility, as the stripes are: an Intuition read of it stays the prediction.
	if _showing_danger and not _danger_wash.is_empty():
		_draw_area(_danger_wash, DANGER_WASH, Color(DANGER_WASH, 0.0), 0.0)
	# Where everybody stands, under everything: blue for the party's side, red
	# for the other, pale gold for things on the battlefield - each one its own
	# shape, so two side by side, or one big, read as what they are. Nobody
	# hidden from the player is given away.
	if combat != null:
		for comb in combat.combatants:
			if not comb.get("alive", false) or combat.unseen_by_party(comb):
				continue
			var tiles: Array = combat.drawn_tiles_of(comb)
			if tiles.is_empty():
				continue
			if comb.has("object"):
				_draw_area(tiles, STANDING_NEUTRAL_FILL, STANDING_NEUTRAL_EDGE)
			elif comb.get("side", 0) == 0:
				_draw_area(tiles, STANDING_ALLY_FILL, STANDING_ALLY_EDGE)
			else:
				_draw_area(tiles, STANDING_FOE_FILL, STANDING_FOE_EDGE)
	# Auras, faintest and underneath everything else: violet where the other
	# side's reaches, blue for the party's own.
	if combat != null:
		for aura in combat.aura_tiles():
			_draw_area(aura.tiles, AURA_FOE_FILL if aura.hostile else AURA_ALLY_FILL,
				AURA_FOE_EDGE if aura.hostile else AURA_ALLY_EDGE)
		# The arena: bad ground in red, and what is about to happen in magenta.
		_draw_area(combat.bad_ground_tiles(), BAD_GROUND_FILL, BAD_GROUND_EDGE)
		_draw_area(combat.hazard_warning_tiles(), HAZARD_WARNING_FILL, HAZARD_WARNING_EDGE)
		# The party's own traps, which nobody else can see.
		_draw_area(combat.trap_tiles(), TRAP_FILL, TRAP_EDGE)
		# Water frozen over, walked on until it thaws (Combat "Water"; a placeholder look).
		# The ice itself is the view's to draw (IceSheet); with none, the whole area.
		_draw_area(combat.iced.keys(), Color(ICE_FILL, 0.0) if LightView.shown() else ICE_FILL, Color(ICE_EDGE, 0.35) if LightView.shown() else ICE_EDGE)
		# What the water leaves, or comes up on, as the next round begins.
		if combat.sluices != null and not combat.sluices.going.is_empty():
			var changes: Dictionary = combat.sluices.next_to_change()
			_draw_area(changes.dries, Color(DRIES_EDGE, 0.06), DRIES_EDGE)
			_draw_area(changes.floods, FLOODS_FILL, FLOODS_EDGE)
		# What has burned out (Combat "Fire on the ground"; a placeholder look).
		_draw_area(combat.burnt_out.keys(), BURNT_FILL, BURNT_EDGE)
		# What breaks, and hotter what goes off as it does, to somebody who sees weak points (Combat "Weak Points").
		if combat.weak_points_shown():
			_draw_area(combat.weak_point_tiles(), WEAK_POINT_FILL, WEAK_POINT_EDGE)
			_draw_area(combat.goes_off_tiles(), GOES_OFF_FILL, GOES_OFF_EDGE)
		# How lit the ground is, plainly, while the danger view is up (Light).
		if _showing_danger:
			_draw_area(combat.tiles_at_light(Light.Level.DARK), Color(0.1, 0.12, 0.34, 0.42), Color(0.42, 0.5, 0.95, 0.75))
			_draw_area(combat.tiles_at_light(Light.Level.DIM), Color(0.3, 0.3, 0.5, 0.2), Color(0.6, 0.62, 0.85, 0.4))
		# Where somebody will come in, for a party that has been warned.
		_draw_area(combat.arrival_warnings(), HAZARD_WARNING_FILL, HAZARD_WARNING_EDGE)
		# The ground something on the map makes dear to cross (Combat.costly_ground).
		var costly: Array = combat.costly_ground()
		if not costly.is_empty():
			_draw_area(costly, Color(0.35, 0.25, 0.12, 0.38), Color(0.62, 0.48, 0.22, 0.8))
		# Zones left on the ground: the party's in pale gold, the other side's in
		# warning red.
		for zone in combat.zone_tiles():
			# Only its light shows (Flare, Dancing Lights).
			if zone.bare:
				pass
			# One with a look of its own (a placeholder: EffectDefinition.zone_colour).
			elif zone.colour.a > 0.0:
				_draw_area(zone.tiles, zone.colour, Color(zone.colour.lightened(0.35), 0.9))
			else:
				_draw_area(zone.tiles, ZONE_FOE_FILL if zone.hostile else ZONE_ALLY_FILL,
					ZONE_FOE_EDGE if zone.hostile else ZONE_ALLY_EDGE)
			# What lies about on it, over every tint: fire and all may lie there too.
			if zone.litter == EffectDefinition.ZoneLitter.CALTROPS:
				_draw_caltrops(zone.tiles)
			# A cloud that can be moved: a puff over where it hangs.
			if zone.cloud != Combat.NO_AREA:
				var over := _tile_rect(zone.cloud).get_center()
				for puff in [Vector2(-0.3, 0.05), Vector2(0.0, -0.12), Vector2(0.3, 0.05)]:
					draw_circle(over + puff * Grid.HALF_TILE.x * 2.0, Grid.HALF_TILE.x * 0.42, Color(0.28, 0.3, 0.42, 0.95))
			# Lights set dancing: a small orb over each. A placeholder.
			for at in zone.lights:
				var over := _tile_rect(at).get_center()
				draw_circle(over, Grid.HALF_TILE.x * 0.24, Color(1.0, 0.92, 0.65, 0.3))
				draw_circle(over, Grid.HALF_TILE.x * 0.11, Color(1.0, 0.97, 0.85, 0.95))
	# Where declared moves will come down (Combat.declare): the other side's in
	# warning orange, the party's own in gold.
	if combat != null:
		for comb in combat.combatants:
			if comb.alive and comb.has("declared"):
				var hostile: bool = comb.side != 0
				_draw_area(comb.declared.tiles, DECLARED_ENEMY_FILL if hostile else DECLARED_ALLY_FILL,
					DECLARED_ENEMY_EDGE if hostile else DECLARED_ALLY_EDGE)
			# An area a readied move watches (Combat "Ready"), in violet: step in
			# and it goes off.
			if comb.alive and not comb.get("readied", {}).get("area", []).is_empty():
				_draw_area(comb.readied.area, READIED_AREA_FILL, READIED_AREA_EDGE, INTENT_WIDTH)
		# The cone being pointed, while a readied area is marked (the HUD's).
		var marking = combat.game_ui.get("_ready_marking") if combat.game_ui != null else null
		if marking is Dictionary and not marking.is_empty() and _hover_tile != Vector2i(-99999, -99999):
			if marking.has("radius"):
				if marking.has("aim"):
					_draw_area(combat.wind_area(marking.aim,1),READIED_AREA_FILL,Color.GOLD,INTENT_WIDTH)
				_draw_area(combat.wind_area(_hover_tile,marking.radius if marking.has("aim") else 1),READIED_AREA_FILL,READIED_AREA_EDGE,INTENT_WIDTH)
			else:
				_draw_area(combat.ready_area(marking.comb, _hover_tile), READIED_AREA_FILL, READIED_AREA_EDGE, INTENT_WIDTH)
		# What Intuition read: the blow's tiles filled, the tile they will stand
		# on outlined, and a line from where they are to it.
		for mark in combat.intent_marks():
			_draw_area(mark.tiles, INTENT_FILL, INTENT_EDGE, INTENT_WIDTH)
			var square := []
			for dx in mark.shape.x:
				for dy in mark.shape.y:
					square.append(mark.stand + Vector2i(dx, dy))
			if mark.stand != mark.from:
				var half: Vector2 = Vector2(mark.shape - Vector2i.ONE) * Grid.HALF_TILE
				draw_line(tile_map.map_to_local(mark.from) + half, tile_map.map_to_local(mark.stand) + half, INTENT_EDGE, INTENT_WIDTH)
			_draw_area(square, Color(INTENT_FILL, INTENT_FILL.a * 0.5), INTENT_EDGE, INTENT_WIDTH)
			# A death in the vision: red over whoever it would finish, and a skull.
			for victim_tiles in mark.get("doomed", []):
				_draw_area(victim_tiles, DOOM_FILL, DOOM_EDGE, INTENT_WIDTH)
				# In the corner rather than the middle, where whoever stands
				# there would be drawn over it.
				var skull := Grid.HALF_TILE.x * 0.6
				_draw_skull(_tile_rect(victim_tiles[0]).position + Vector2.ONE * (skull * 0.7), skull)
		# The ways out, each its own square: brighter while somebody runs for one.
		if not combat.escape_points.is_empty():
			var running: bool = combat.combatants.any(func(comb): return comb.alive and comb.get("fleeing", 0) > 0)
			for tile in combat.escape_points:
				_draw_area([tile], ESCAPE_FILL_RUNNING if running else ESCAPE_FILL,
					ESCAPE_EDGE_RUNNING if running else ESCAPE_EDGE)
	# The parts of anybody big that can be aimed at and broken (Combat "Body
	# parts"): while aiming, and while the pointer is on whoever has them.
	if combat != null:
		_draw_parts()
		_draw_bellies()
		_draw_tether()
		_draw_health()
		_draw_target_cues()
		_draw_lit_choice()
	# Where to climb, and who is on another floor (Combat "Heights").
	if combat != null and combat.heights_in_play():
		_draw_ladders()
		if combat._floored:
			_draw_ghosts()
	if _showing_danger:
		_draw_danger()
	if _highlight_tile != null:
		var whole := Rect2(_tile_rect(_highlight_tile.position).position, _tile_rect(_highlight_tile.end - Vector2i.ONE).end - _tile_rect(_highlight_tile.position).position)
		draw_rect(whole.grow(-6.0), HIGHLIGHT_EDGE, false, 10.0)
	if _deployment_active:
		# Where the party may stand, and which of them is currently picked up.
		_draw_area(_deployment_tiles, Color(Color.GOLD, 0.14), Color(Color.GOLD, 0.65))
		if _deployment_selection != null:
			var unit: Dictionary = _deployment_selection
			_draw_area(_deploy_danger, WATCHED_FILL, WATCHED_EDGE)
			var start: Vector2i = _hover_tile if _deployment_tiles.has(_hover_tile) else unit.position
			var reach := get_reachable_tiles(start, combat.terrain_class(unit), combat.get_effective_stat(unit, "movement"), unit)
			_draw_area(reach.keys(), MOVE_FILL, MOVE_EDGE, MOVE_EDGE_WIDTH)
			_draw_aim_mark(tile_map.map_to_local(start), Color(Color.WHITE, 0.85))
			_draw_aim_mark(tile_map.map_to_local(unit.position), Color(Color.WHITE, 0.85))
		return
	if _stepping:
		# Where a step after striking could go (choose_step).
		_draw_area(_step_tiles, RANGE_FILL, RANGE_EDGE)
		return
	if _arrived == true and player_turn == true:
		# Where the enemy is looking, for somebody whose turn depends on not
		# being looked at. Drawn under everything else, since it is the ground
		# the rest of the turn is planned on rather than a choice being made.
		if not _watched_tiles.is_empty():
			_draw_area(_watched_tiles, WATCHED_FILL, WATCHED_EDGE)
		if _soft_fills != null:
			_draw_melee_reaction_reach()
		if _skill_selected:
			_draw_area(_range_preview_positions, RANGE_FILL, RANGE_EDGE)
		else:
			var walker = combat.get_current_combatant()
			if _soft_fills != null and movement > 0 and walker != null and not walker.is_empty() and combat.plays_for_party(walker):
				_draw_area(_walk_reach_now(walker), MOVE_FILL, MOVE_EDGE, MOVE_EDGE_WIDTH)
			if _soft_fills != null:
				_draw_walk_path()
			else:
				var path_length = movement
				for i in range(_path.size()):
					var point = _path[i]
					if i > 0:
						path_length -= _step_cost(tile_map.local_to_map(point))
					var draw_color = Color.WHITE
					if path_length >= 0:
						draw_color = Color.ROYAL_BLUE
					_draw_tile_marker(point, draw_color)
		if _attack_target_position != null:
			_draw_aim_mark(_attack_target_position, Color.CRIMSON, false, true)
		if _ally_target_position != null:
			_draw_aim_mark(_ally_target_position, Color.LIME_GREEN)
		if not _aoe_preview_positions.is_empty():
			if _aoe_preview_is_ally:
				_draw_area(_aoe_preview_positions, HELP_FILL, HELP_EDGE, EDGE_WIDTH, SoftAreas.Pattern.CROSSES)
			else:
				_draw_area(_aoe_preview_positions, BLAST_FILL, BLAST_EDGE, EDGE_WIDTH, SoftAreas.Pattern.STRIPES)
		_draw_wall_to_be()
		if _blocked_target_position != null:
			_draw_aim_mark(_blocked_target_position, Color.WHITE, true)
		_draw_shoves()
	_draw_the_buffeted()
	_draw_other_pointing()


## What is shown of a shove while aiming (_preview_shoves).
var _shove_preview: Array = []
const SHOVE_ARROW := Color(1.0, 0.92, 0.55, 0.95)
const SHOVE_ARROW_WIDTH := 5.0
const SHOVE_GHOST_ALPHA := 0.5
const SHOVE_BURST := Color(1.0, 0.2, 0.12, 0.95)
const SHOVE_HOLDS := Color(0.75, 0.85, 1.0, 0.95)
const SHOVE_DRIFT := Color(0.7, 0.9, 1.0, 0.5)


## The middle of the square `comb` would cover with its anchor on `tile`.
func _square_middle(comb: Dictionary, tile: Vector2i) -> Vector2:
	var shape: Vector2i = combat.footprint(comb)
	return (tile_map.map_to_local(tile) + tile_map.map_to_local(tile + shape - Vector2i.ONE)) / 2.0


## Every shove the aim would do: a see-through figure where they would land, an arrow
## from where they stand, a red burst where they would run into something. A faint
## figure on each tile a Windswept might blow them to; a ring round somebody who holds.
func _draw_shoves():
	for entry in _shove_preview:
		var who: Dictionary = entry.who
		var from_point := _square_middle(who, entry.from)
		var to_point := _square_middle(who, entry.to)
		for tile in entry.drift:
			_draw_shove_ghost(who, tile, 0.25)
			draw_arc(_square_middle(who, tile), Grid.HALF_TILE.x * 0.55, 0.0, TAU, 20, SHOVE_DRIFT, 3.0)
		if entry.stays != "":
			draw_arc(from_point, Grid.HALF_TILE.x * 0.85, 0.0, TAU, 24, SHOVE_HOLDS, SHOVE_ARROW_WIDTH)
		if entry.to != entry.from:
			_draw_shove_ghost(who, entry.to, SHOVE_GHOST_ALPHA)
			_draw_shove_arrow(from_point, to_point)
		if entry.at != combat.NO_AREA:
			_draw_shove_burst(to_point.lerp(_square_middle(who, entry.at), 0.5))


## Where everybody Buffeted will be driven as their next turn starts (Combat "The upgraded conditions"), for as long as it is on
## them: an arrow in the element's colour, and a small burst where something stops them.
func _draw_the_buffeted():
	for comb in combat.combatants:
		if not comb.get("alive", false) or combat.unseen_by_party(comb):
			continue
		var walk: Dictionary = combat.buffeted_walk(comb)
		if walk.is_empty():
			continue
		var colour := Color(Damage.type_colour(Damage.Type.PRESSURE), 0.7)
		var from_point := _square_middle(comb, comb.position)
		var to_point := _square_middle(comb, walk.to)
		if walk.to != comb.position:
			_draw_shove_arrow(from_point, to_point, colour)
		if walk.wall or not walk.into.is_empty() or walk.over_the_edge:
			draw_arc(to_point.lerp(_square_middle(comb, walk.to + walk.direction), 0.5), Grid.HALF_TILE.x * 0.35, 0.0, TAU, 20, colour, 4.0)


func _draw_shove_arrow(from_point: Vector2, to_point: Vector2, colour: Color = SHOVE_ARROW):
	var along := (to_point - from_point).normalized()
	var tip := to_point
	var size := Grid.HALF_TILE.x * 0.5
	draw_line(from_point, tip - along * size, colour, SHOVE_ARROW_WIDTH)
	var across := along.orthogonal() * size * 0.65
	draw_colored_polygon(PackedVector2Array([tip, tip - along * size + across, tip - along * size - across]), colour)


## A red star where somebody would run into something.
func _draw_shove_burst(at: Vector2):
	var points := PackedVector2Array()
	var outer := Grid.HALF_TILE.x * 0.6
	for i in 16:
		var angle := TAU * float(i) / 16.0
		points.append(at + Vector2(cos(angle), sin(angle)) * (outer if i % 2 == 0 else outer * 0.45))
	draw_colored_polygon(points, SHOVE_BURST)


## The figure of `who`, see-through, on `tile`.
func _draw_shove_ghost(who: Dictionary, tile: Vector2i, alpha: float):
	var sprite = who.get("sprite")
	# A barrel still on the map is nobody, and has only the picture made of it (ThingsTrial.picture_of).
	if who.has("of_tile"):
		var picture: Texture2D = combat.things_trial.picture_of(who)
		if picture != null:
			var half := Vector2(picture.get_size()) * Vector2(0.5, 1.0)
			draw_texture_rect_region(picture, Rect2(_square_middle(who, tile) - half * 0.5, half), Rect2(Vector2.ZERO, half), Color(1, 1, 1, alpha))
		return
	if sprite == null or not is_instance_valid(sprite) or not sprite.has_method("current_frame"):
		return
	var frame: Dictionary = sprite.current_frame()
	if frame.is_empty() or frame.texture == null:
		return
	var factor: Vector2 = frame.get("art_scale", Vector2.ONE) * Sizes.draw_scale(who.get("size", Sizes.Size.HUMAN), who.get("span", 1))
	var size: Vector2 = frame.region.size * factor
	var offset: Vector2 = frame.offset * factor if sprite._calibrated else Vector2.ZERO
	var rect := Rect2(_square_middle(who, tile) + offset - size / 2.0, size)
	draw_texture_rect_region(frame.texture, rect, frame.region, Color(1, 1, 1, alpha))


## Whether this controller still belongs to a running battle.
##
## Every loop below parks itself on the next frame, and leaving a fight - to
## Arena Mode, to the title screen - changes the scene out from under whichever
## coroutine was mid-await. It resumes into a node that has been taken out of
## the tree, and get_tree() is null by then. Checked on both sides of an await,
## since the scene can change during it.
func still_in_a_battle() -> bool:
	return is_inside_tree() and get_tree() != null


## --- A step after striking ---
##
## A path that steps away after a strike (PassiveDefinition.step_after, the
## Swashbuckler's) asks here, once the strike has landed: the tiles it could
## step to are marked, a click on one steps there - nothing provoked, since
## Combat.teleport_to provokes nothing - and Escape, a right click, or a click
## on their own tile stays put.

var _stepping := false
var _step_tiles: Array = []
var _step_choice = NO_TILE


## Marks `tiles` for `comb` to step to and waits for the choice. Answers the
## tile chosen, or their own to stay.
func choose_step(comb: Dictionary, tiles: Array) -> Vector2i:
	_step_tiles = tiles.duplicate()
	_step_choice = comb.position
	_stepping = true
	combat.update_information.emit("[color=yellow]%s[/color] can step away: pick a marked tile, or press %s to stay.\n" % [
		comb.name, Pad.key(&"ui_cancel", "Escape")])
	queue_redraw()
	while _stepping and is_inside_tree() and combat.still_running():
		await get_tree().process_frame
	_stepping = false
	_step_tiles = []
	queue_redraw()
	return _step_choice


func is_stepping() -> bool:
	return _stepping


## Steps to `tile`, if it is one of those marked; anything else stays put.
func step_to(tile: Vector2i):
	if not _stepping:
		return
	if _step_tiles.has(tile):
		_step_choice = tile
	_stepping = false


## Stays where they are.
func stay_put():
	_stepping = false


func _handle_step_input(event):
	if event.is_action_pressed(&"ui_cancel"):
		stay_put()
		get_viewport().set_input_as_handled()
		return
	if event is InputEventMouseButton and event.is_released():
		if event.button_index == MOUSE_BUTTON_RIGHT:
			stay_put()
		elif event.button_index == MOUSE_BUTTON_LEFT:
			var tile := tile_map.local_to_map(_pointed_at())
			if _step_tiles.has(tile) or tile == _step_choice:
				step_to(tile)


## --- Room to move, by size ---
##
## The pathfinding grid is decided per tile for whoever is acting. Somebody
## bigger than a tile is walked by their anchor - the top left of the square
## they cover - so a tile is open to them only where the whole square would fit:
## nothing in the way under any of it, and nobody but them. Worked out with a
## summed-area table so a Gigantic one does not cost a check per tile of its
## square per tile of the map. Somebody smaller than a tile may step onto a
## tile their own side's small ones share, while there is room.

## Opens and closes every point for `comb`, bigger than a tile, by whether the
## square anchored there fits.
func _fit_points_to_big(comb: Dictionary):
	var region: Rect2i = _astargrid.region
	var width := region.size.x
	var height := region.size.y
	# A flier passes over others; something only too big for the walls does not.
	var flier: bool = comb.movement_class == 1
	var ground: int = Combat.walking_class(comb)
	var passing: Dictionary = _passing_tiles(comb)
	passing.merge(combat.tiles_underfoot(comb))
	# blocked[y][x] in a flat array, then summed so any square's count is four
	# reads.
	var sums := PackedInt32Array()
	sums.resize((width + 1) * (height + 1))
	for y in height:
		var row := 0
		for x in width:
			var tile := region.position + Vector2i(x, y)
			# High ground underfoot is no wall to somebody big enough to step over it.
			var blocked: bool = is_tile_blocking(tile, ground) and combat.blocks_for(comb, tile)
			if not blocked and not flier and _occupied_spaces.has(tile) and not combat.covers(comb, tile) and not passing.has(tile):
				blocked = true
			row += 1 if blocked else 0
			sums[(y + 1) * (width + 1) + x + 1] = sums[y * (width + 1) + x + 1] + row
	var shape := Combat.footprint(comb)
	for y in height:
		for x in width:
			var tile := region.position + Vector2i(x, y)
			var fits := x + shape.x <= width and y + shape.y <= height
			if fits:
				var bottom := (y + shape.y) * (width + 1)
				var top := y * (width + 1)
				var count := sums[bottom + x + shape.x] - sums[bottom + x] - sums[top + x + shape.x] + sums[top + x]
				fits = count == 0
			if tile == comb.position:
				fits = true
			_astargrid.set_point_solid(tile, not fits)
			_astargrid.set_point_weight_scale(tile, 1 if fits else INF)


## Opens the tiles `comb`, smaller than a tile, could share.
func _fit_points_to_small(comb: Dictionary):
	if comb.movement_class == 1:
		return
	var passing: Dictionary = _passing_tiles(comb)
	for tile in _occupied_spaces:
		if tile == comb.position or is_tile_blocking(tile, comb.movement_class):
			continue
		var fits: bool = passing.has(tile) or combat.room_for(comb, tile)
		_astargrid.set_point_solid(tile, not fits)
		_astargrid.set_point_weight_scale(tile, 1 if fits else INF)


## get_reachable_tiles for somebody bigger or smaller than a tile: every anchor
## they could walk to within `budget`, each step one they fit (Combat.room_for),
## costing what the tile they step onto costs.
func _reachable_by_size(mover: Dictionary, start: Vector2i, budget: int) -> Dictionary:
	const NEIGHBOR_OFFSETS = [
		Vector2i.RIGHT, Vector2i.LEFT, Vector2i.UP, Vector2i.DOWN,
		Vector2i(1, 1), Vector2i(1, -1), Vector2i(-1, 1), Vector2i(-1, -1)
	]
	var hemmed: Dictionary = combat.twice_as_dear(mover)
	var refused: Dictionary = combat.false_ground_for(mover)
	var passing: Dictionary = _passing_tiles(mover)
	var costs := {start: 0}
	var frontier := [start]
	while not frontier.is_empty():
		var best := 0
		for i in range(1, frontier.size()):
			if costs[frontier[i]] < costs[frontier[best]]:
				best = i
		var current: Vector2i = frontier[best]
		frontier.remove_at(best)
		for offset in NEIGHBOR_OFFSETS:
			var neighbor: Vector2i = current + offset
			if not combat.fear_allows(mover, neighbor) or not combat.room_for(mover, neighbor, true, passing):
				continue
			if not refused.is_empty() and Combat.tiles_of(mover, neighbor).any(func(tile): return refused.has(tile)):
				continue
			var cost: int = costs[current] + get_tile_cost_for_class(neighbor, Combat.walking_class(mover)) * (2 if hemmed.has(neighbor) else 1)
			if cost > budget:
				continue
			if not costs.has(neighbor) or cost < costs[neighbor]:
				costs[neighbor] = cost
				frontier.append(neighbor)
	for anchor in costs.keys():
		if anchor != start and _in_an_illusion(mover, anchor, passing):
			costs.erase(anchor)
	return costs
