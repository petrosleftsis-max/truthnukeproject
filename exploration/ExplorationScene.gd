extends Node
class_name ExplorationScene
## Root of exploration mode: loads a map, puts the party in it, and drives
## walking, interacting and the hand-off to and from battles.
##
## Exploration is the hub - battles start from here and come back to here. The
## map to load and where to stand in it live on Campaign, so they survive the
## scene change into a battle and out again.
##
## Like GameScene, this builds its map in _enter_tree rather than _ready:
## _enter_tree runs top-down but _ready bottom-up, so a parent's _ready fires
## after its children's, and the children need the map already there.


## Loaded when Campaign has no map set - running this scene straight from the
## editor, for instance.
@export_file("*.tscn") var default_map: String = "res://maps/crossroads_explore.tscn"
## Who is in the party at the start of a run, in marching order - the first one
## leads. Edit this to add or remove teammates; they need to exist in
## CombatantDatabase first. Only used to seed Campaign.party_order the first
## time, so it doesn't overwrite a party the player has since reordered.
@export var starting_party: Array[String] = ["enfina", "cyrus", "prometheus"]
## Where an encounter trigger sends the party.
@export_file("*.tscn") var battle_scene: String = "res://scenes/game.tscn"
@export var game_ui: Control
@export var camera: Camera2D

const SluiceWater := preload("res://exploration/SluiceWater.gd")
const RouteSearch := preload("res://exploration/RouteSearch.gd")
const MAP_NODE = "Map"
const PARTY_NODE = "Party"

## The party walking the map - in co-op, the group of whoever's press is being
## handled (Coop.acting), else the first player's: so everything a press does,
## through all the code that has only ever known one party, is done by the
## player who pressed (see "Co-op").
var party: ExplorationParty:
	get:
		return _acting_group()
	set(value):
		_main_party = value
## The first player's group - everybody's, outside co-op.
var _main_party: ExplorationParty = null
var _tile_map: TileMap = null
var _blocking: Dictionary = {}
var _interactables: Array = []
var _current_target: Interactable = null
var _blocking_interaction := false
## The guards' side of a stealth map, or null on any other map.
var stealth: StealthWatch = null
var scouting
var _nearby_choice := {}
## What is remembered of this map: its screen, its pins and secrets, the arrow at the screen's edge (MapMemory).
var memory: MapMemory = null
## What the elements do out here - fire, ice, lamps, sensors, snow underfoot (MapElements).
var elements: MapElements = null
## The window choosing who has prepared what, while it is up.
var preparing: PrepareSpells = null


func _enter_tree():
	_build_map()


func _ready():
	# Walking about, as far as a pad's pointer is concerned - see Pad.
	add_to_group(&"pad_walk")
	Pad.changed.connect(_update_prompt)
	# The map's own cast wins where it has one: a map that names its party is
	# stating who is there at that point in the story, while Starting Party is
	# only a fallback for a map that says nothing (and for running one straight
	# from the editor).
	var setup = _map_setup()
	# In a dungeon the party and what it carries are the dungeon's, from one
	# map to the next: a map's own cast and kit are where its story has them.
	var in_dungeon := Campaign.in_dungeon()
	# Joining a game under way on this map, the party and its bags are the
	# host's as they stand (Net), not set up again as arriving sets them.
	var as_it_stands: bool = Net.arrives_as_it_stands() or Campaign.separated_on_arrival.get("map") == map_path()
	if in_dungeon or as_it_stands:
		pass
	elif setup != null and setup.is_set():
		Campaign.set_party(setup.members, setup.level)
		for key in setup.paths:
			Campaign.choose_subclass(key, setup.paths[key])
		Campaign.knows_every_spell_here = setup.knows_every_spell
	else:
		Campaign.seed_party(starting_party)
	# Back from a fight on this map, the party walks in with what it left with.
	# Emptying the bags and handing the kit out again is for arriving: done on
	# the way back, it took whatever had been picked up or lifted here since.
	var coming_back = Campaign.return_to_position
	var keep_bags = coming_back or in_dungeon or as_it_stands
	if setup != null and setup.empty_handed and not keep_bags:
		# Before the story has given anybody anything. Done after the party is
		# set, so it empties the bags of whoever is actually here.
		for key in Campaign.living_party():
			Campaign.empty_inventory(key)
	if setup != null and setup.hands_kit_out() and not keep_bags:
		# After emptying, so a map that wants the party holding exactly this and
		# nothing else can set both and get it.
		for key in Campaign.living_party():
			for item in setup.kit_for(key):
				Campaign.give_item(key, item)
	if setup != null and setup.music != "":
		# Starting the track already playing does nothing, so stepping out to a
		# fight and back does not restart the map's music from the top.
		Music.play(setup.music)
	# A conversation can recruit someone or send them away mid-map (see
	# Campaign.add_member), so the line and the portraits rebuild themselves
	# whenever the roster changes rather than only on arrival.
	if not Campaign.party_changed.is_connected(_on_party_changed):
		Campaign.party_changed.connect(_on_party_changed)
	if not Campaign.member_joined.is_connected(_on_member_joined):
		Campaign.member_joined.connect(_on_member_joined)
	if not Campaign.look_changed.is_connected(_on_look_changed):
		Campaign.look_changed.connect(_on_look_changed)
	# A level reached, or somebody joining at one, can mean a path to choose.
	if not Campaign.party_leveled.is_connected(_on_party_leveled):
		Campaign.party_leveled.connect(_on_party_leveled)
	_paths_due = true
	if not Campaign.store_requested.is_connected(_on_store_requested):
		Campaign.store_requested.connect(_on_store_requested)
	# Back from a rehearsal's last fight, its blessing is gone (Rehearsal).
	Rehearsal.end_run_if_over()
	_spawn_party()
	# What is remembered of the map, its screen and the arrow at the screen's edge (MapMemory; the proposals of 2026-11-19).
	memory = MapMemory.new()
	memory.name = "MapMemory"
	memory.scene = self
	add_child(memory)
	# The familiar's keeper, on every map (Find Familiar - FamiliarKeeper).
	familiar_keeper = FamiliarKeeper.new()
	familiar_keeper.name = "FamiliarKeeper"
	familiar_keeper.scene = self
	add_child(familiar_keeper)
	# Whatever was cast with some of its time left is here as the map opens: a made cover before the watch begins, which looks for its
	# hiding spots and for the one a body was put in.
	load("res://exploration/GroveMap.gd").in_step(self)
	begin_stealth()
	# What the elements do out here: fire, ice, lamps, sensors (MapElements; the designer, 2026-12-10).
	elements = MapElements.new()
	elements.name = "MapElements"
	elements.scene = self
	add_child(elements)
	# The water levers let out (SluiceKeeper).
	sluices = SluiceKeeper.new()
	sluices.name = "SluiceKeeper"
	sluices.scene = self
	add_child(sluices)
	sluices.begin()
	# Where the view is sent to look (ViewShots: a MapChange seen happening, a conversation's direction).
	shots = ViewShots.new(self)
	# Walked onto a stealth map rather than back onto it from a fight: how
	# things stand now is where Restart Stage goes back to. So too arriving by
	# a load, which comes back with no checkpoint at all.
	if stealth != null and (not coming_back or Campaign.stealth_checkpoint.get("map", "") != map_path()):
		Campaign.save_stealth_checkpoint(map_path(), party.position_of_leader())
	if game_ui != null and game_ui.has_method("set_exploration_mode"):
		game_ui.set_exploration_mode(true)
	if game_ui != null and game_ui.has_method("show_outside_moves"):
		moves_panel = OutsideMovesPanel.new()
		moves_panel.scene = self
		game_ui.show_outside_moves(moves_panel)
	_back_from_the_fight()
	restore_separated(Campaign.separated_on_arrival)
	Campaign.separated_on_arrival = {}
	# Come back over what only a flier crosses, from a fight that ended up there or a save made there: still up, and down as after any flight.
	_landing = _up_over_something()
	scouting = preload("res://exploration/scout_tools.gd").new()
	add_child(scouting)
	_refresh_party_panel()
	_update_prompt()
	# Anything automatic the party has arrived standing on fires now rather than
	# on their first step. "Activates when the player gets in range" has to
	# include arriving already in range, which is exactly where you put the
	# conversation that opens a map.
	#
	# Deferred so the map has finished coming up before a conversation starts
	# over the top of it.
	_check_contact_triggers.call_deferred(party_position())


## Someone joined or left. Rebuild the walking line where the party currently
## stands, so a new recruit falls in behind rather than the party jumping back
## to the map's entry point.
func _on_party_changed():
	if not grove_small.is_empty():
		_draw_the_party_shrunk.call_deferred(true)
	_paths_due = true
	if party == null or not is_inside_tree() or _passing_lead:
		return
	var from := _lead_from if _lead_from != NOWHERE else party_position()
	var leading := party
	var places := _places_kept
	_lead_from = NOWHERE
	_places_kept = {}
	_leave_the_drowned()
	# Nobody left to walk: the line stays as it is until the map goes (_all_lost).
	if Campaign.living_party().is_empty():
		_refresh_party_panel()
		return
	if Coop.on():
		_build_groups(leading, from)
	else:
		_main_party.setup(_party_textures(), from, is_walkable)
	_keep_stayers()
	# The line as it stood, for a lead passed by Stay Here: nobody jumps.
	if not places.is_empty():
		for group in all_groups():
			if places.has("everybody") or group.own_sprite_for(places.get("next", "")) != null:
				group.keep_places(places)
	_refresh_party_panel()


## One of them looks otherwise from now on (Campaign.wear_look), where they stand.
func _on_look_changed(who: String):
	var figure := party.sprite_for(who) if party != null and is_inside_tree() else null
	if figure == null:
		return
	var drawn := Campaign.drawn_as(who)
	figure.change_look(drawn.sprite_frames, drawn.map_sprite, drawn.tint)
	_refresh_party_panel()


## Whether `key` stands within `tiles` of `lead` - anybody not drawn here does.
func is_near_the_lead(key: String, lead: String, tiles: float) -> bool:
	var figure := party.sprite_for(key) if party != null else null
	var leading := party.sprite_for(lead) if party != null else null
	return figure == null or leading == null or figure.global_position.distance_to(leading.global_position) <= Grid.tiles(tiles)


## Redraws the portrait column down the left. Called whenever the party's
## make-up or order changes - on arrival, and after passing the lead.
func _refresh_party_panel():
	if game_ui != null and game_ui.has_method("show_exploration_party"):
		# Over a network this machine's player's own lead comes first and is lit.
		var before := Coop.acting
		if Coop.player_here() != Coop.ANYONE:
			Coop.acting = Coop.player_here()
		game_ui.show_exploration_party(Campaign.party_members())
		Coop.acting = before


func map_path() -> String:
	return Campaign.current_map if Campaign.current_map != "" else default_map


func party_position() -> Vector2:
	return party.position_of_leader() if party != null else Vector2.ZERO


## Sends the current map's message to the shared Information log, so examining
## things reads the same as combat events do.
func log_message(text: String):
	if game_ui != null and game_ui.has_method("update_information"):
		game_ui.update_information(text)


func _build_map():
	var path = map_path()
	if not ResourceLoader.exists(path):
		push_error("Exploration map '%s' doesn't exist." % path)
		return
	var map = load(path).instantiate()
	map.name = MAP_NODE
	# What the party did before changes the map: whatever an OnlyWithFlag under it says goes is never there (the dungeon's threads).
	OnlyWithFlag.apply_in(map)
	# The public build has no minigame but the stealth: nothing on a map only to be looked at closely or hacked
	# (Release.take_minigames_off).
	Release.take_minigames_off(map)
	# What the story has changed here (MapChange): what comes with a change not come about yet is not there, nor what one takes away.
	map_changes().prepare_in(map)
	add_child(map)
	move_child(map, 0)
	_tile_map = map.get_node_or_null("TileMap")
	if _tile_map == null:
		# The map may be a plain wrapper around a terrain scene instance.
		for child in map.get_children():
			var found = child.get_node_or_null("TileMap")
			if found != null:
				_tile_map = found
				break
	# The story's changes to this place, painted before anything reads its ground (MapChange).
	_laid_by_changes.clear()
	for tile in map_changes().lay_in(map, _tile_map, path):
		_laid_by_changes[tile] = true
	# What a fight fought on this same ground shares with it (Campaign.after_fight).
	Campaign.map_ground = own_ground()
	# Drawn smooth, so the view's ease and any zoom do not make its lines blink (CameraController "A smooth floor").
	CameraController.smooth_the_floor(_tile_map)
	# The camera's own path only reaches a TileMap straight under the map.
	if _tile_map != null and camera != null and camera.has_method("use_tile_map"):
		camera.use_tile_map(_tile_map)
	# Most terrain scenes save their grid overlay hidden and the encounter
	# editor turns it on while placing units, but a couple of maps were authored
	# without it switched off and carry a visible grid. Exploration is not
	# played on tiles as far as the player is concerned - they walk about
	# freely - so the mode settles it here rather than every map having to
	# remember. The scene on disk is untouched, so the grid is still there to
	# lay things out against in the editor.
	_hide_grid(map)
	# What was broken here before stays broken (Things that break, on a map).
	_apply_broken_things()
	# Water a lever has let out is floor (Sluice).
	Sluice.lay_all(map, _tile_map)
	_build_blocking()
	_gather_climbing()
	_interactables = []
	_collect_interactables(map)
	# Caltrops left on another map stay behind: he has more by him (StrewnPatch).
	if not Campaign.strewn.is_empty() and Campaign.strewn.map != Campaign.current_map:
		Campaign.strewn = {}
	_collect_walls(map)
	_collect_doors(map)
	# What breaks near the party, marked for whoever sees weak points (Things that break, on a map).
	if _tile_map != null:
		var marks := _WeakMarks.new()
		marks.name = "WeakPoints"
		marks.scene = self
		marks.z_as_relative = false
		marks.z_index = ExplorationParty.PARTY_Z_TOP + 5
		_tile_map.add_child(marks)
	# Gaps placed as nodes, on a map whose tileset paints none (SmallGap): kept, so reading the ground again keeps them.
	if _tile_map != null:
		_placed_gaps = {}
		for gap in map.find_children("*", "SmallGap", true, false):
			var gap_tile := _tile_map.local_to_map(_tile_map.to_local(gap.global_position))
			_placed_gaps[gap_tile] = true
			set_small_gap(gap_tile, true)
	_traps = map.find_children("*", "MagicTrap", true, false)
	for trap in _traps:
		trap.armed = not Campaign.flag(trap.flag_for(map_path()))
	# Dialogue can walk people about this map now, and anything it was walking
	# on the last one is gone with it.
	Actors.use_scene(self, _tile_map)
	_begin_light()


## --- Light ---
##
## How lit the map is (Light, LightMap): MapSetup's ambient light at the hour, what is placed on it,
## what the watch says is lit (lamps and painted torches), and any lantern in a Baldric. StealthWatch
## makes what its guards see of it. Drawn by LightView.

var light := LightMap.new()
var light_view: LightView = null
## The map's depth, drawn (Depth): raised ground and walls with their faces, and everybody sorted by where they stand.
var depth_view: DepthView = null
var _light_sight: StealthSight = null
## Seconds into this time of day, for a map whose hours pass by themselves.
var _hour_clock := 0.0
## Each lantern carrier's tile when last lit, so a step lights it anew only when it has to.
var _lantern_tiles := {}


func _begin_light():
	var setup := _map_setup()
	Campaign.map_ambient = setup.ambient if setup != null else Light.Ambient.OUTDOORS
	Campaign.map_no_moon = setup != null and setup.no_moon
	Campaign.map_climate = setup.climate if setup != null else Light.Climate.NONE
	CombatantSprite.cold_place = Campaign.map_climate == Light.Climate.COLD
	Campaign.map_sky_tint = setup.sky_tint if setup != null else Color.WHITE
	Campaign.map_leaves_out = setup.leaves_out if setup != null else 0
	if setup != null and setup.time_of_day >= 0 and not Net.follows():
		Campaign.set_time_of_day(setup.time_of_day)
	CombatantSprite.forget_the_light()
	CombatantSprite.set_shadows(Campaign.sky_now())
	if _tile_map == null:
		return
	_light_sight = null
	if LightView.shown():
		light_view = LightView.new()
		light_view.frozen_at = _iced
		light_view.wet_floor_at = func(tile: Vector2i) -> bool: return elements != null and is_instance_valid(elements) and elements.wet_floor_at(tile)
		light_view.ice_now = func() -> Dictionary: return elements.ice_shown() if elements != null and is_instance_valid(elements) else {}
		_tile_map.add_child(light_view)
		light_view.start(light, _tile_map, _tile_map.get_used_rect())
		light_view.show_hour(Campaign.map_ambient, Campaign.minute_of_day(), true)
		if depth_view == null or not is_instance_valid(depth_view):
			depth_view = DepthView.new()
			_tile_map.add_child(depth_view)
			# Under the light's own ground and shade, which darken its shadows too.
			_tile_map.move_child(depth_view, 0)
			depth_view.start(_tile_map)
	if not Campaign.time_of_day_changed.is_connected(_hour_changed):
		Campaign.time_of_day_changed.connect(_hour_changed)
	if not Campaign.clock_moved.is_connected(_clock_moved):
		Campaign.clock_moved.connect(_clock_moved)
	relight_map()


## The clock has moved on: how it looks moves with it. What is lit only changes with the part of the day.
func _clock_moved():
	# Shown, the view eases to it, the sun's shadows with it; not, they are simply so.
	if is_inside_tree() and light_view != null:
		light_view.show_hour(Campaign.map_ambient, Campaign.minute_of_day())
	else:
		CombatantSprite.set_shadows(Campaign.sky_now())
	if is_inside_tree():
		_keep_lights_by_the_clock()


## Lights that go by the clock (LightSource.by_the_clock), once one of them changes: what is lit changes, and it isn't the part of the day
## that did it. Only a map with any asks.
var _clock_lights := []
var _clock_lights_found := false
var _clock_lights_were := ""


func _keep_lights_by_the_clock():
	if stealth != null and is_instance_valid(stealth):
		stealth.keep_lamps_by_the_clock()
	var map = get_node_or_null(MAP_NODE)
	if map == null or _tile_map == null:
		return
	if not _clock_lights_found:
		_clock_lights_found = true
		_clock_lights = map.find_children("*", "LightSource", true, false).filter(func(node): return node.by_the_clock)
	if _clock_lights.is_empty():
		return
	var minute: int = Campaign.minute_of_day()
	var shift: int = Campaign.season_shift()
	var now := ""
	for node in _clock_lights:
		now += "1" if is_instance_valid(node) and node.lit_by_the_clock_at(minute, shift) else "0"
	if now == _clock_lights_were:
		return
	_clock_lights_were = now
	relight_map()
	if stealth != null and is_instance_valid(stealth):
		stealth.lights_changed()


func _hour_changed():
	if is_inside_tree() and _tile_map != null:
		relight_map()
		if stealth != null and is_instance_valid(stealth):
			stealth.lights_changed()


## A flare is up over the map, or has gone out (GroveMap.in_step).
func relit_for_a_flare():
	if stealth != null and is_instance_valid(stealth):
		stealth._relight()
	else:
		relight_map()


## Works out afresh what is lit. `watch`, a StealthWatch relighting itself as it starts up.
func relight_map(watch = null):
	if watch == null and stealth != null and is_instance_valid(stealth):
		watch = stealth
	var map = get_node_or_null(MAP_NODE)
	if map == null or _tile_map == null:
		return
	var time: int = Campaign.time_of_day
	var base: int = Light.base_level(Campaign.map_ambient, time, Campaign.no_moon_now())
	if watch != null and watch.setup != null and watch.setup.dark:
		base = Light.Level.DARK
	var gathered := Light.gather(map, _tile_map, time, Campaign.no_moon_now(), Campaign.minute_of_day(), Campaign.season_shift())
	var sources: Array = gathered.sources
	if watch != null:
		sources.append_array(watch.lights_for_the_map())
	sources.append_array(_lanterns_lit())
	if elements != null and is_instance_valid(elements):
		sources.append_array(elements.lights())
	var blocks: Callable
	if watch != null and watch.sight != null:
		blocks = watch.sight.stops_sight
	else:
		if _light_sight == null:
			_light_sight = StealthSight.new(_tile_map)
		blocks = _light_sight.stops_sight
	light.rebuild(base, gathered.areas, sources, [], blocks)
	if party != null:
		load("res://exploration/GroveMap.gd").lights(self,light)
	_light_map_shown()


func _light_map_shown():
	if light_view != null:
		light_view.refresh()


## The light of whoever has a lantern in their Baldric.
func _lanterns_lit() -> Array:
	var found := []
	_lantern_tiles = {}
	for member in Campaign.party_members():
		for key in Campaign.contents_of(member.key, "belt"):
			var item: ItemDefinition = ItemDatabase.item(key)
			if item != null and item.light_tiles > 0.0:
				var sprite = party.sprite_for(member.key) if party != null else null
				if sprite != null:
					var tile := _tile_map.local_to_map(_tile_map.to_local(sprite.global_position))
					_lantern_tiles[member.key] = tile
					found.append({"tile": tile, "bright": item.light_tiles / 2.0, "dim": item.light_tiles,
						"colour": Color(1.0, 0.78, 0.5), "flickers": true})
				break
	return found


## Every frame: whoever carries a light has moved it; the hours pass, on a map where they do;
## figures are drawn as lit as where they stand; whoever leads sees as they see.
func _light_goes_on(delta: float):
	var setup := _map_setup()
	# Each part of the day takes Seconds Per Time Of Day, however long it is by the clock.
	if setup != null and setup.seconds_per_time_of_day > 0.0 and not Net.follows() and not is_holding():
		Campaign.tick_clock(float(Light.hour_length(Campaign.time_of_day)) * delta / setup.seconds_per_time_of_day)
	if not light.varies:
		return
	for key in _lantern_tiles:
		var sprite = party.sprite_for(key) if party != null else null
		if sprite != null and _tile_map.local_to_map(_tile_map.to_local(sprite.global_position)) != _lantern_tiles[key]:
			relight_map()
			break
	# A guard's torch, walking.
	if stealth != null and is_instance_valid(stealth) and stealth.carried_lights_moved():
		relight_map()
		stealth.lights_changed()
	for group in all_groups():
		for sprite in group._members():
			var level := light.level_at(_tile_map.local_to_map(_tile_map.to_local(sprite.global_position)))
			sprite.set_light(Light.FIGURE_TINTS[level])
			sprite.set_in_the_dark(level == Light.Level.DARK)
	if stealth != null and is_instance_valid(stealth):
		for guard in stealth.guards:
			if is_instance_valid(guard) and guard.sprite != null and is_instance_valid(guard.sprite):
				var level := light.level_at(_tile_map.local_to_map(_tile_map.to_local(guard.global_position)))
				guard.sprite.set_light(Light.FIGURE_TINTS[level])
				guard.sprite.set_in_the_dark(level == Light.Level.DARK)
	if light_view != null:
		light_view.night_eyes = Campaign.sees_in_darkness(Campaign.leader())


## Switches off any grid overlay the map brought with it, wherever it sits -
## a map may be a plain wrapper around a terrain scene, so the grid is not
## always a direct child.
func _hide_grid(node: Node):
	for child in node.get_children():
		if child is GridOverlay:
			child.visible = false
		else:
			_hide_grid(child)


## Which tiles the party can't walk on. Built once from the same "Blocks"
## custom data combat reads, so the two modes can never disagree about where a
## wall is. Unpainted cells count as blocked for the same reason they do in
## combat: there's no ground there.
func _build_blocking():
	_blocking.clear()
	_blocking_fliers.clear()
	_small_gaps.clear()
	_climbable.clear()
	if _tile_map == null:
		return
	var used = _tile_map.get_used_rect()
	for x in range(used.position.x, used.position.x + used.size.x):
		for y in range(used.position.y, used.position.y + used.size.y):
			var tile = Vector2i(x, y)
			var data = _tile_map.get_cell_tile_data(0, tile)
			if data == null:
				_blocking[tile] = true
				_blocking_fliers[tile] = true
				continue
			var blocks = data.get_custom_data("Blocks")
			if 0 in blocks:
				_blocking[tile] = true
			if 1 in blocks:
				_blocking_fliers[tile] = true
			if SMALL_GAP in blocks:
				_small_gaps[tile] = true
			# Raised ground, climbed onto (Climbing): what stops walkers but not fliers, not a thing standing, not water.
			if Depth.terrace_at(_tile_map, tile):
				_climbable[tile] = true
	# Gaps placed as nodes stay gaps however often the ground is read (a barrel smashed, a sluice turned, a MapChange).
	for tile in _placed_gaps:
		_small_gaps[tile] = true


## Whether the party may stand at this world position. Outside the map counts
## as blocked, which is what keeps them on the board.
func is_walkable(world_position: Vector2) -> bool:
	if _tile_map == null:
		return true
	var tile = _tile_map.local_to_map(world_position)
	if not _tile_map.get_used_rect().has_point(tile):
		return false
	# Flying (Fly - OutsideMoves), over whatever stops only walkers.
	var walls: Dictionary = _blocking_fliers if flying() else _blocking
	# Ground given over for a while: a frozen pond walked on (WaterPatch), a path the flood has left.
	if grove_walls.has(tile):
		return false
	if tile_opened(tile):
		return true
	# A gap for the small is a wall to anybody else, whatever is painted there: a grate stands in a wall (Small gaps).
	if _small_gaps.has(tile):
		return shrunk() and not _shut.has(tile)
	# Raised ground is stood on, on a map; getting up onto it is may_cross's to say: a ladder, or Cyrus alone (the designer, 2026-11-19).
	if walls.has(tile) and _climbable.has(tile):
		return not _shut.has(tile)
	return not walls.has(tile) and not _shut.has(tile)


## --- Climbing and shortcuts ---
##
## The proposals of 2026-11-19 ("Climbing and shortcuts"; the designer: "Do all"), and the designer's rule of the same day: raised
## ground (`_climbable`: what stops walkers but not fliers, not a thing standing, not water) is climbed only where a Ladder stands,
## by anybody, or anywhere by whoever climbs anywhere (Campaign.climbs_anywhere: Cyrus, once he has Cat Burglar) - and he goes up
## alone, the rest staying below where they stand (_climbs_alone) until he comes back to them or calls them over (call_party).
## Dropped from anywhere. Once up, raised ground is walked like any other. A Ledge is only how a sheer edge looks now. A door barred
## on one side opens only from the other (StealthDoor.opens_only_from). PROPOSAL.

## Raised ground; the tiles a ladder stands on; ground given over a while (_opened).
var _climbable := {}
var _ladder_tiles := {}
var _terrace_steps := {}
var _opened := {}


## Whether `tile` is raised ground: climbed onto by a ladder, or by whoever climbs anywhere.
func climbable(tile: Vector2i) -> bool:
	return _climbable.has(tile)


## Gives `tile` over to walking, or takes it back: a frozen pond, a flood gone down (WaterPatch).
func set_tile_opened(tile: Vector2i, opened: bool):
	if opened:
		_opened[tile] = true
	else:
		_opened.erase(tile)


## Whether `tile` is given over to walking now, whatever is painted there (set_tile_opened).
func tile_opened(tile: Vector2i) -> bool:
	return _opened.has(tile) and not _shut.has(tile)


## Whether the water at `tile` is ice now, for the view (LightView.frozen_at).
func _iced(tile: Vector2i) -> bool:
	return elements != null and is_instance_valid(elements) and elements.water_at(tile) and not elements.wading_at(tile)


## Whether the leader of `group` (the party, when null) may go from `from` to `to` (world points). Up from the floor onto raised
## ground only by a ladder at either end, or by a leader who climbs anywhere, who goes up alone (_climbs_alone). A climb is heard
## (MapFeel "climb").
func may_cross(from: Vector2, to: Vector2, group: ExplorationParty = null) -> bool:
	if _tile_map == null:
		return true
	var a := _tile_map.local_to_map(_tile_map.to_local(from))
	var b := _tile_map.local_to_map(_tile_map.to_local(to))
	if a != b and is_small_gap(b):
		var moving := group if group != null else party
		if moving == null or moving.leader == null:
			return false
		var key: String = moving.leader.get_meta("combatant_key","")
		var charm := Combat.Grove.find("shrink")
		if not grove_small.has(key) or (charm.get("target","") != key and not is_small_gap(a)):
			return false
		_climbs_alone(moving)
	if a == b or not climbs_up(a, b) or flying():
		return true
	if not by_ladder(a, b):
		var walker: ExplorationParty = group if group != null else party
		var key: String = walker.leader.get_meta("combatant_key", "") if walker != null and walker.leader != null else ""
		if not Campaign.climbs_anywhere(key):
			return false
		# Only after a push against the same edge, so brushing one in passing splits nobody off.
		var now := Time.get_ticks_msec()
		if _push_edge != [a, b] or now - _push_last_ms > 150:
			_push_edge = [a, b]
			_push_since_ms = now
		_push_last_ms = now
		if now - _push_since_ms < CLIMB_PUSH_SECONDS * 1000.0:
			return false
		_push_edge = []
		_climbs_alone(walker)
	MapFeel.sound(&"climb", -8.0, 1.0, to)
	return true


## How long a leader who climbs anywhere pushes against raised ground before going up it alone. PROPOSAL.
const CLIMB_PUSH_SECONDS := 0.35
var _push_edge: Array = []
var _push_since_ms := 0
var _push_last_ms := 0


## Whether going from tile `a` to tile `b` beside it is a climb: up from the floor onto raised ground.
func climbs_up(a: Vector2i, b: Vector2i) -> bool:
	return _climbable.has(b) and not _climbable.has(a) and not _opened.has(b)


## Whether a ladder stands at either end of a step from `a` to `b`.
func by_ladder(a: Vector2i, b: Vector2i) -> bool:
	return _ladder_tiles.has(a) or _ladder_tiles.has(b) or TerraceEdge.connects(_terrace_steps, a, b)


## The leader of `walker` climbs up alone: whoever follows stays below where they stand, out of the line as if told to Stay Here,
## until the leader walks back up to them or calls them over (call_party).
func _climbs_alone(walker: ExplorationParty):
	if walker == null or walker.leader == null or walker.followers.is_empty():
		return
	var names := []
	for sprite in walker.followers.duplicate():
		var key: String = sprite.get_meta("combatant_key", "")
		staying[key] = sprite.position
		_left_behind.erase(key)
		walker.stay(sprite, sprite.position)
		names.append("[color=yellow]%s[/color]" % Campaign.display_name_of(key))
	var listed: String = names[0] if names.size() == 1 else ", ".join(names.slice(0, names.size() - 1)) + " and " + names[-1]
	log_message("[color=yellow]%s[/color] climbs up alone; %s %s below.\n" % [
		Campaign.display_name_of(walker.leader.get_meta("combatant_key", "")), listed, "waits" if names.size() == 1 else "wait"])


## Reads the map's ladders (Ladder): the tile each stands on.
func _gather_climbing():
	_ladder_tiles.clear()
	_terrace_steps = TerraceEdge.links(_tile_map)
	var map := get_node_or_null(MAP_NODE)
	if map == null or _tile_map == null:
		return
	for ladder in map.find_children("*", "Ladder", true, false):
		_ladder_tiles[_tile_map.local_to_map(_tile_map.to_local(ladder.global_position))] = true


## --- Small gaps ---
##
## A gap only something Small or smaller fits through - a grate, a drain, a hole
## under a fence: a tile whose Blocks carries SMALL_GAP (4) beside what it stops,
## or one opened by set_small_gap. Nobody in the party gets through one; a
## familiar does (Find Familiar - StealthWatch "Familiar"). A flier goes by what
## stops fliers (Blocks 1) rather than walkers.

## The value a tile's Blocks data carries to say "only Small or smaller fit
## through": [0, 4] is a wall to everybody but the small.
const SMALL_GAP := 4

## Tiles that stop fliers - the 1s in Blocks.
var _blocking_fliers: Dictionary = {}
## The small gaps, as a set.
var _small_gaps: Dictionary = {}


## Makes `tile` a small gap, or a wall to the small again - for a placed
## SmallGap, a map's script or a test; a painted one is in the tile's Blocks.
## The tiles of SmallGap nodes, which every reading of the ground keeps (_build_blocking).
var _placed_gaps := {}


func set_small_gap(tile: Vector2i, gap: bool):
	if gap:
		_small_gaps[tile] = true
	else:
		_small_gaps.erase(tile)


func is_small_gap(tile: Vector2i) -> bool:
	return _small_gaps.has(tile)


## Whether something of `size` getting about by `movement_class` (0 on foot, 1
## flying) may be at this world position: a small gap if it is Small or smaller,
## and otherwise whatever stops its movement class - and a shut door, always.
func is_walkable_for(world_position: Vector2, size: int, movement_class: int = 0) -> bool:
	if _tile_map == null:
		return true
	var tile = _tile_map.local_to_map(world_position)
	if not _tile_map.get_used_rect().has_point(tile) or _shut.has(tile):
		return false
	if _small_gaps.has(tile):
		return size <= Sizes.Size.SMALL
	return not (_blocking_fliers if movement_class == 1 else _blocking).has(tile)


## Tiles shut for now - a closed door - on top of the painted walls. Not in
## _blocking, so the routes worked out for guards and conversations still run
## through them: a guard has the key to his own doors.
var _shut := {}


## Shuts `tile` to the party, or opens it again.
func set_tile_shut(tile: Vector2i, shut: bool):
	_call_checked_ms = -1000000
	if shut:
		_shut[tile] = true
	else:
		_shut.erase(tile)


func _collect_interactables(node: Node):
	if node is Interactable:
		_interactables.append(node)
	for child in node.get_children():
		_collect_interactables(child)


func _spawn_party():
	party = ExplorationParty.new()
	_main_party.name = PARTY_NODE
	add_child(_main_party)
	_main_party.setup(_party_textures(), _standing_start(_start_position()), is_walkable)
	_main_party.moved.connect(_on_party_moved)
	if Coop.on():
		_build_groups(_main_party, _main_party.position_of_leader())
	if not Coop.players_changed.is_connected(_on_players_changed):
		Coop.players_changed.connect(_on_players_changed)
	_follow_camera(_camera_group().position_of_leader())
	_arrive()
	# Back from a fight won on this ground, its picture carried across: the view opens where the board's was (SceneTransition
	# "The map becomes the board"), and the soft view takes it on from there.
	var carried: Dictionary = SceneTransition.take_carried_view()
	if not carried.is_empty() and camera != null:
		camera.position = carried.at


## What everyone still standing looks like, leader first - straight off the
## campaign roster, so the line on the map is exactly the party you would
## field. Each entry carries both the still and the animation set, because the
## party walks with the same SpriteFrames it fights with.
func _party_textures() -> Array:
	if Coop.on():
		return _looks_of(Coop.keys_of(_first_player()))
	var looks = []
	for member in Campaign.party_members():
		looks.append(Campaign.drawn_as(member.key))
	if looks.is_empty():
		# Everyone is down, but there still has to be something to walk with.
		for key in Campaign.party_order:
			if CombatantDatabase.combatants.has(key):
				looks.append(Campaign.drawn_as(key))
				break
	return looks


## `start`, or the nearest tile to it somebody may stand on when the story has walled it over (a MapChange's tiles laid there as the map
## was made). Anywhere else the start is left as it is, a door's own tile among them: an entry placed in a doorway has always been stood
## on, and the nearest open tile might be the door's other side.
func _standing_start(start: Vector2) -> Vector2:
	if _tile_map == null or not _laid_by_changes.has(_tile_map.local_to_map(start)) or _may_stand_at(_tile_map.to_global(start)):
		return start
	var nearest := nearest_standing(_tile_map.to_global(start))
	return _tile_map.to_local(nearest) if nearest != Vector2.INF else start


## Coming back from a battle puts the party exactly where they left; arriving
## through a door uses the entry point that door named; anything else uses the
## map's first entry point.
func _start_position() -> Vector2:
	if Campaign.return_to_position:
		Campaign.return_to_position = false
		return Campaign.return_position
	var entries = []
	_collect_entries(get_node_or_null(MAP_NODE), entries)
	_came_by_entry = not entries.is_empty()
	if entries.is_empty():
		var ground = _first_standable_position()
		push_warning("Exploration map '%s' has no EntryPoint - starting the party on the first ground found, at %s. Add one to say where they should arrive." % [map_path(), ground])
		return ground
	# Come by Iris's rainbow to a rest spot (RestSpot.travel_to): just below it.
	if Campaign.target_entry.begins_with(RestSpot.ENTRY_PREFIX):
		var wanted := Campaign.target_entry.trim_prefix(RestSpot.ENTRY_PREFIX)
		var map := get_node_or_null(MAP_NODE)
		if map != null:
			for spot in map.find_children("*", "RestSpot", true, false):
				if spot.spot_id() == wanted:
					Campaign.target_entry = ""
					return spot.arrival_point()
	if Campaign.target_entry != "":
		for entry in entries:
			if entry.entry_name == Campaign.target_entry:
				Campaign.target_entry = ""
				return entry.position
		push_warning("Map '%s' has no entry point named '%s' - using its first one." % [map_path(), Campaign.target_entry])
		Campaign.target_entry = ""
	return entries[0].position


## Somewhere on this map the party can actually stand, for a map with no
## EntryPoint to fall back to.
##
## The origin used to be that fallback, which only ever worked by luck: it is
## the corner of the coordinate system, not a promise of walkable ground. The
## moment a map gains a border of solid rock, or simply does not start at tile
## zero, the party arrives sealed inside a wall with every direction blocked -
## which looks exactly like movement being broken.
##
## Checked at the same four corners the party itself uses, so a tile picked
## here is one it can genuinely occupy rather than merely the centre of.
func _first_standable_position() -> Vector2:
	if _tile_map == null:
		return Vector2.ZERO
	var used = _tile_map.get_used_rect()
	for y in range(used.position.y, used.position.y + used.size.y):
		for x in range(used.position.x, used.position.x + used.size.x):
			var centre = _tile_map.map_to_local(Vector2i(x, y))
			var clear = true
			for offset in ExplorationParty.body_corners():
				if not is_walkable(centre + offset):
					clear = false
					break
			if clear:
				return centre
	push_error("Exploration map '%s' has nowhere the party can stand at all." % map_path())
	return Vector2.ZERO


func _collect_entries(node: Node, into: Array):
	if node == null:
		return
	if node is EntryPoint:
		into.append(node)
	for child in node.get_children():
		_collect_entries(child, into)


func _on_party_moved(leader_position: Vector2):
	if not groups.is_empty():
		_group_moved(leader_position, _main_party)
		return
	_follow_camera(leader_position)
	_update_prompt()
	_check_contact_triggers(leader_position)
	_pick_up_stayers(leader_position)


func _follow_camera(leader_position: Vector2):
	if camera == null:
		return
	if _frame_groups():
		return
	_aim_camera(leader_position)


## Puts the camera on `at` (at `zoom_level`, when one is given) - or, while it
## glides (The camera in another's conversation), aims the glide there.
func _aim_camera(at: Vector2, zoom_level: float = 0.0):
	if _camera_gliding():
		var keep_zoom: float = _camera_aim[1] if not _camera_aim.is_empty() else camera.zoom.x
		_camera_aim = [at, zoom_level if zoom_level > 0.0 else keep_zoom]
		return
	if zoom_level > 0.0:
		camera.zoom = Vector2.ONE * zoom_level
	if _view_softened():
		# Not put there: eased there, frame by frame (The map's camera, softer).
		_view_want = at
		if _view_has:
			return
		_view_has = true
		_view_was = at
	camera.position = at
	if camera.has_method("clamp_to_map"):
		# The battle camera's clamping: the middle of the view stays on the
		# map, so the leader is kept in the middle of the screen right up to
		# its edge rather than pushed out towards the HUD there.
		camera.clamp_to_map()


## --- The camera in another's conversation ---
##
## Over a network, a conversation begun by the player on the other machine
## draws this machine's camera to them (the designer, 2026-10-31): it glides
## onto their leader at the map's own zoom while it lasts
## (Net.conversation_focus), and back to whatever it would be framing once it is
## over - for CAMERA_BACK_SECONDS, then it follows as ever. On one screen in
## co-op the one camera is drawn the same way to whoever began it
## (_conversation_focus).

## How quickly the camera glides: the share of the way left covered in a second
## is 1 - e^-CAMERA_GLIDE - a PROPOSAL value.
const CAMERA_GLIDE := 4.0
## How long the way back is glided before the camera follows as ever, seconds -
## a PROPOSAL value.
const CAMERA_BACK_SECONDS := 1.0

## The player whose conversation the camera is on, or -1.
var conversation_shot := -1
## Gliding back from one: how long is left of it.
var _gliding_back := 0.0
## Where the camera would be meanwhile, by everything else that moves it:
## [position, zoom] - empty when nothing has said.
var _camera_aim := []


func _camera_gliding() -> bool:
	return conversation_shot >= 0 or _gliding_back > 0.0 or watching_water() or (shots != null and shots.showing())


## Whether the view has gone to see a sluice's water go or come, and everybody is held for it (SluiceKeeper "The view goes there").
func watching_water() -> bool:
	return sluices != null and is_instance_valid(sluices) and sluices.looking()


## Whose conversation the camera is drawn to: over a network, the other machine's
## player's (Net.conversation_focus); on one screen in co-op, whoever began the
## one going on (Coop.conversation_starter; the designer, 2026-10-31) - or -1.
func _conversation_focus() -> int:
	if Net.with_another():
		return Net.conversation_focus()
	if groups.size() > 1 and Coop.talking():
		return Coop.conversation_starter
	return -1


func _glide_camera(delta: float):
	if camera == null:
		return
	var focus := _conversation_focus()
	var group = groups.get(focus) if focus >= 0 else null
	if group != null and is_instance_valid(group) and group.leader != null:
		if conversation_shot < 0:
			_camera_aim = [camera.position, camera.zoom.x]
		conversation_shot = focus
		_gliding_back = 0.0
		_glide(group.leader.position, _coop_zoom if _coop_zoom > 0.0 else camera.zoom.x, delta)
		return
	if conversation_shot >= 0:
		conversation_shot = -1
		_gliding_back = CAMERA_BACK_SECONDS
		# Where it would be now, everybody where they stand.
		if _camera_group() != null and _camera_group().leader != null:
			_follow_camera(_camera_group().position_of_leader())
	if _gliding_back <= 0.0:
		return
	_gliding_back -= delta
	if _camera_aim.is_empty():
		_gliding_back = 0.0
	elif _gliding_back > 0.0:
		_glide(_camera_aim[0], _camera_aim[1], delta)
	else:
		var aim := _camera_aim
		_camera_aim = []
		_aim_camera(aim[0], aim[1])


## The camera a step of the way to `at` at `zoom_level`, by CAMERA_GLIDE.
func _glide(at: Vector2, zoom_level: float, delta: float):
	var share := 1.0 - exp(-CAMERA_GLIDE * delta)
	camera.position = camera.position.lerp(at, share)
	camera.zoom = camera.zoom.lerp(Vector2.ONE * zoom_level, share)
	if camera.has_method("clamp_to_map"):
		camera.clamp_to_map()


## --- Looking at a picture, over a network ---
##
## The other machine's player in a picture (Net.looking_at_a_picture): an eye
## over their leader's head, in their colour, with the picture's name - so this
## player knows to walk up and look too.

var _looking_marks := {}


func _mark_the_looking():
	for id in groups:
		var group = groups[id]
		var mark = _looking_marks.get(id)
		var looking: bool = is_instance_valid(group) and group.puppet and group.leader != null and Net.looking_at_a_picture(id)
		if not looking:
			if mark != null and is_instance_valid(mark):
				mark.visible = false
			continue
		if mark == null or not is_instance_valid(mark):
			mark = _LookingMark.new()
			mark.name = "Looking"
			mark.z_index = ExplorationParty.PARTY_Z_TOP + 5
			group.add_child(mark)
			_looking_marks[id] = mark
		mark.visible = true
		mark.global_position = group.leader.global_position
		var title: String = Net.looking_there.get("title", "")
		if mark.colour != Coop.colour_of(id) or mark.title != title:
			mark.colour = Coop.colour_of(id)
			mark.title = title
			mark.queue_redraw()


## An eye over a head, and what is being looked at.
class _LookingMark extends Node2D:
	var colour := Color.WHITE
	var title := ""

	## Sized by the tile, as the map is drawn: far out, a tile is a hand's
	## breadth on screen.
	func _draw():
		var tile := float(Grid.TILE_SIZE)
		var c := Vector2(0, -tile * 1.2)
		var r := tile * 0.2
		var line := tile * 0.035
		draw_circle(c, r, Color(0.04, 0.05, 0.07, 0.85))
		draw_arc(c, r, 0.0, TAU, 32, colour, line)
		draw_arc(c + Vector2(0, r * 0.4), r * 0.68, PI * 1.2, PI * 1.8, 14, colour, line)
		draw_arc(c - Vector2(0, r * 0.4), r * 0.68, PI * 0.2, PI * 0.8, 14, colour, line)
		draw_circle(c, r * 0.2, colour)
		if title != "":
			var font := ThemeDB.fallback_font
			var size := int(tile * 0.17)
			var width := font.get_string_size(title, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
			var at := c + Vector2(-width / 2.0, -r * 1.35)
			draw_string_outline(font, at, title, HORIZONTAL_ALIGNMENT_LEFT, -1, size, int(tile * 0.04), Color(0, 0, 0, 0.85))
			draw_string(font, at, title, HORIZONTAL_ALIGNMENT_LEFT, -1, size, colour)


## Doors and ambushes marked `automatic` fire by being walked into.
func _check_contact_triggers(leader_position: Vector2):
	# On a joiner what the party walks into is the host's to set off (Net).
	if _blocking_interaction or Net.follows():
		return
	for interactable in _interactables:
		if not is_instance_valid(interactable) or not interactable.is_available():
			continue
		if not interactable.get("automatic"):
			continue
		# Its own reach, the same one the interact key measures against and the
		# same ring drawn around it in the editor. It used to be a single
		# scene-wide radius of barely half a tile, so an automatic trigger only
		# fired if you walked almost exactly onto it - while pressing E worked
		# from a tile and a quarter away. The ring is what it says it is now.
		if interactable.global_position.distance_to(leader_position) > interactable.interaction_radius:
			# Out of it again, so walking back in counts as walking in - unless it
			# only ever fires once, in which case leaving changes nothing.
			if not interactable.get("only_once"):
				interactable.contact_spent = false
			continue
		if interactable.contact_spent:
			continue
		interactable.contact_spent = true
		interactable.use(self)
		return


## The nearest usable thing in range of the leader - or of `group`'s - or null.
func _nearest_interactable(group: ExplorationParty = null) -> Interactable:
	var leader_position = group.position_of_leader() if group != null else party_position()
	var best: Interactable = null
	var best_distance := INF
	var candidates := []
	for interactable in _interactables:
		if not is_instance_valid(interactable) or not interactable.is_available():
			continue
		if interactable.get("automatic"):
			# Nothing to press: it goes off by being walked into, and it has no
			# prompt to offer. Handing it to the interact key as well is how an
			# arrival scene got replayed by standing on the spot and pressing E.
			continue
		var distance = interactable.global_position.distance_to(leader_position)
		if distance <= interactable.interaction_radius:
			candidates.append(interactable)
		if distance <= interactable.interaction_radius and distance < best_distance:
			best_distance = distance
			best = interactable
	var id := group.player if group else party.player
	var current: Dictionary = _nearby_choice.get(id, {})
	if current.get("list", []) != candidates:
		current = {"list": candidates}
		_nearby_choice[id] = current
	return current.get("chosen", best)


## What player `id`'s interact key is for right now, by where it is in the scene, for the host (Net) - or "".
func in_reach_of(id: int) -> String:
	var group = groups.get(id)
	var target := _nearest_interactable(group) if group != null and is_instance_valid(group) else null
	return String(get_path_to(target)) if target != null else ""


## That it is for `called` (in_reach_of, on their own machine), so long as it is in their reach here too.
func choose_in_reach(id: int, called: String):
	var group = groups.get(id)
	if group == null or not is_instance_valid(group) or called == "":
		return
	_nearest_interactable(group)
	for spot in _nearby_choice.get(id, {}).get("list", []):
		if String(get_path_to(spot)) == called:
			_nearby_choice[id]["chosen"] = spot
			return


## --- In reach, it shows ---
##
## What the interact key would use right now is outlined, its prompt beside it (ReachMark; the proposals of 2026-11-16, section 3).
## Not in co-op on one screen, where each player has a prompt of their own in the banner, nor while something holds the map.

var reach_mark: ReachMark = null


func _mark_in_reach():
	if reach_mark == null or not is_instance_valid(reach_mark):
		if not MapFeel.shown():
			return
		reach_mark = ReachMark.new()
		reach_mark.name = "ReachMark"
		add_child(reach_mark)
	var shows: bool = _current_target != null and groups.is_empty() and not _blocking_interaction and not controlling_familiar()
	if shows:
		reach_mark.show_on(_current_target, Pad.key(&"interact"), _current_target.prompt)
	else:
		reach_mark.show_on(null)


func _update_prompt():

	_current_target = _nearest_interactable()
	_mark_in_reach()
	if game_ui == null or not game_ui.has_method("set_interaction_prompt"):
		return
	if not groups.is_empty() and not _blocking_interaction:
		game_ui.set_interaction_prompt(_coop_prompts())
	elif _current_target == null or _blocking_interaction or controlling_familiar():
		game_ui.set_interaction_prompt("")
	else:
		var cycle := "   ·   F3 next" if _nearby_choice.get(party.player, {}).get("list", []).size() > 1 else ""
		game_ui.set_interaction_prompt("Press %s to %s%s" % [Pad.key(&"interact"), _current_target.prompt.to_lower(), cycle])


func _unhandled_input(event):
	if not event.is_pressed() or event.is_echo():
		return
	# Hiding the HUD is the player's at any time on a map, a conversation too.
	if Pad.went_down(event, &"hide_ui"):
		get_viewport().set_input_as_handled()
		set_ui_hidden(not ui_hidden)
		return
	if _blocking_interaction:
		return
	# A press while the view is at the water brings it back.
	if watching_water():
		get_viewport().set_input_as_handled()
		sluices.look_back()
		return
	# Over a network a menu or a picture open here stops nothing - but what its
	# player presses meanwhile is for it, not for the map (Net).
	var pressing = party
	if pressing != null and pressing.in_a_menu:
		return
	# With a familiar out, R goes to it and back (the designer, 2026-10-31: Tab is
	# who leads, always) - in co-op, the other player's asks for it
	# (FamiliarKeeper.swap_for). A pad's is the Outside Spell button, so it is
	# heard first.
	if familiar_keeper != null and familiar_keeper.familiar != null and Pad.went_down(event, &"familiar"):
		get_viewport().set_input_as_handled()
		familiar_keeper.swap_for(Coop.acting if Coop.on() else -1)
		_update_prompt()
		return
	# On a watched map the stealth bar has the key (StealthBar.outside_spell).
	# Here, it lets a familiar go too.
	if stealth == null and Pad.went_down(event, &"outside_spell"):
		get_viewport().set_input_as_handled()
		outside_spell()
		return
	if event is InputEventKey and event.keycode == KEY_F3 and party != null:
		var nearest := _nearest_interactable(party)
		var options: Dictionary = _nearby_choice.get(party.player, {})
		if options.get("list", []).size() > 1:
			options.chosen = options.list[(options.list.find(nearest) + 1) % options.list.size()]
			_update_prompt()
			get_viewport().set_input_as_handled()
			return
	if stealth == null and scouting != null and Pad.went_down(event, &"creep"):
		get_viewport().set_input_as_handled()
		scouting.toggle()
		return
	if Pad.went_down(event, &"stay_here"):
		get_viewport().set_input_as_handled()
		stay_here()
		return
	if Pad.went_down(event, &"call_party"):
		get_viewport().set_input_as_handled()
		call_party()
		return
	if event.is_action_pressed(&"swap_leader"):
		get_viewport().set_input_as_handled()
		# Seeing through the familiar's eyes there is nobody walking to lead.
		if not controlling_familiar():
			swap_leader()
		return
	if not event.is_action_pressed(&"interact"):
		return
	# Seeing through the familiar's eyes, nothing within the party's reach is -
	# and E sends it back to its caster's shoulder.
	if controlling_familiar():
		get_viewport().set_input_as_handled()
		familiar_keeper.perch()
		_update_prompt()
		return
	# In co-op, what is nearest to whoever pressed (`party` is their group).
	var target := _nearest_interactable() if not groups.is_empty() else _current_target
	if target == null or not target.is_available():
		return
	get_viewport().set_input_as_handled()
	target.use(self)
	_update_prompt()


## Passes the lead to the next living party member (Tab).
##
## The line re-forms on the spot the old leader was standing, rather than the
## new leader walking up from wherever they were trailing - swapping who you
## steer shouldn't teleport the party's position, only its order.
func swap_leader():
	if party == null:
		return
	var standing_at = party_position()
	# Round the line, past anybody told to stay: with nobody else in it, the
	# lead stays where it is.
	var new_leader := ""
	var living := _line_keys()
	for i in range(1, living.size()):
		if not staying.has(living[i]):
			new_leader = living[i]
			break
	if new_leader == "":
		return
	_passing_lead = true
	if Coop.on():
		# Round this player's own, the other's line left as it stands.
		Campaign.lead_within(living, new_leader)
	else:
		var guard := Campaign.party_order.size()
		while Campaign.leader() != new_leader and guard > 0:
			Campaign.cycle_leader()
			guard -= 1
	_passing_lead = false
	party.setup(_textures_for(party), standing_at, is_walkable)
	_keep_stayers()
	_refresh_party_panel()
	var definition: CombatantDefinition = CombatantDatabase.combatants.get(new_leader)
	if definition != null:
		log_message("[color=yellow]%s[/color] takes the lead.\n" % definition.name)


## Stops the party walking while something else has control - a conversation,
## most obviously. Interactables that open their own UI call this, then
## end_blocking_interaction when they're finished.
func begin_blocking_interaction():
	_blocking_interaction = true
	for group in all_groups():
		group.frozen = true
	_update_prompt()


func end_blocking_interaction(_arg = null):
	_blocking_interaction = false
	for group in all_groups():
		group.frozen = false
	_update_prompt()


## Walks the party back out of `interactable`'s reach.
##
## For something they were asked about and turned down. An automatic trigger
## fires again the moment it is in range, so leaving them standing on it would
## either loop the conversation or let them stroll past it while it was still
## deciding - they are walked clear instead, and walking back in asks again.
##
## Half a tile past the edge rather than exactly on it, so a single step in any
## direction does not immediately re-offer what they just declined.
func step_party_back_from(interactable: Node) -> void:
	if party == null or interactable == null or not is_instance_valid(interactable):
		return
	await party.retreat_from(interactable.global_position,
		interactable.interaction_radius + Grid.tiles(0.5))
	if is_instance_valid(self):
		_update_prompt()


## Rebuilds the whole scene for whatever map Campaign now points at - how a
## door moves the party between maps. Over a network the joiner comes too
## (Net); on the joiner nothing but the host moves anybody between maps.
func reload_map():
	if not Net.may_change_scene(scene_file_path):
		return
	if stealth != null:
		stealth.leave_the_company()
	Net.scene_changing(scene_file_path)
	get_tree().reload_current_scene()


## Sets the guards watching, on a map with a StealthSetup in it. Public so a
## map can be made a stealth map after it has come up, which is how the tests
## build one.
func begin_stealth():
	if stealth != null:
		stealth.queue_free()
		stealth = null
	var map = get_node_or_null(MAP_NODE)
	if map == null:
		return
	var setups = map.find_children("*", "StealthSetup", true, false)
	if setups.is_empty():
		return
	stealth = StealthWatch.new()
	stealth.name = "StealthWatch"
	add_child(stealth)
	stealth.begin(self, setups[0], _tile_map)


## Whether something else has the party held right now - a conversation, a
## menu. The guards stand still for it too: nobody is caught mid-sentence.
func is_holding() -> bool:
	if _blocking_interaction or Campaign.time_passing or watching_water() or (shots != null and shots.holding()):
		return true
	# A scene being played out by those who live here (Routine "Performances").
	if RoutineScript.holds_party(get_tree()):
		return true
	for group in all_groups():
		if group.frozen:
			return true
	return false


## --- Choosing paths ---
##
## At level 5 each of the party chooses a path (SubclassDefinition). The choice
## is put up here, on the map, for one of them at a time - once nothing else is
## going on, so it never lands in the middle of a conversation that reached the
## level.

## Something happened that could mean a path to choose: arriving, a level, a
## new face in the party.
var _paths_due := false
var _path_layer: CanvasLayer = null
## The choice on screen, or null.
var picker: SubclassPicker = null


## --- The map's camera, softer ---
##
## The proposals of 2026-11-16, section 2 (the designer, 2026-11-17: "Do all"). The view was fixed to the leader. Now:
##
## - A soft follow: it trails the leader by a fraction of a second and settles (FOLLOW_RATE).
## - Looking ahead: it leans the way the party walks, LOOK_AHEAD_TILES at most, and comes back once they have stood a moment.
## - Rooms that frame themselves: in a small enclosed place (ROOM_MOST_TILES of floor or fewer, counted with the roof or the open
##   sky they began under) it eases in by ROOM_ZOOM, and back out in the open. Its share of the zoom goes on and comes off as the
##   stealth map's pressure does, so the wheel and that lean are kept.
## - A look about: holding `look_about` (Left Alt) the walking keys slide the view up to LOOK_ABOUT_TILES and nobody walks; on a
##   pad, the pointer pushed to the screen's edge does it. Let go, it comes back.
## - Arriving: coming onto a map by one of its ways in, the view starts ARRIVE_TILES outside it and glides to the party.
##
## How much of it there is, is the player's (Comfort.SWAY): at nothing the view is fixed to the leader as it was, though they may
## still look about. Only the view: nothing here is a rule, and headless it is fixed as it was unless a suite asks
## (CameraController.moves_headless). With several groups on one screen the view frames them all, softly, and none of the rest.
## All numbers PROPOSAL.

const FOLLOW_RATE := 9.0
const LOOK_AHEAD_TILES := 0.9
const LOOK_AHEAD_RATE := 2.4
## How long they stand before the view stops looking ahead.
const LOOK_AHEAD_HOLD := 0.6
const ROOM_MOST_TILES := 36
const ROOM_ZOOM := 0.1
## How far the camera pushes in over a long conversation, and over how many seconds of it (PROPOSAL).
const TALK_ZOOM := 0.07
const TALK_PUSH_SECONDS := 20.0
var _talk_seconds := 0.0
const ROOM_RATE := 1.6
const LOOK_ABOUT_TILES := 4.0
const LOOK_ABOUT_RATE := 5.0
## The share of the screen at each edge where a pad's pointer slides the view.
const LOOK_ABOUT_EDGE := 0.08
const ARRIVE_TILES := 1.6
const ARRIVE_SECONDS := 1.0
const ARRIVE_RATE := 3.0
## Further than this in one go is not walked: the view is put there (a door, a blink).
const VIEW_JUMP_TILES := 7.0

## Where the view would be put, and whether it has been put anywhere yet.
var _view_want := Vector2.ZERO
var _view_has := false
var _view_was := Vector2.ZERO
var _view_still := 0.0
var _look_ahead := Vector2.ZERO
var _look_about := Vector2.ZERO
var _room_zoom := 0.0
var _room_applied := 0.0
var _room_tile := Vector2i(-99999, -99999)
var _room_small := false
var _arriving := 0.0
## Set by _start_position: the party came by one of the map's ways in.
var _came_by_entry := false


func _view_softened() -> bool:
	return camera != null and CameraController.moves()


## Where the view is aimed apart from the leader: for a suite and the curious. {ahead, about, room}
func view_feel() -> Dictionary:
	return {"ahead": _look_ahead, "about": _look_about, "room": _room_zoom, "want": _view_want, "arriving": _arriving}


## The view starts outside the way in and glides to the party (once, from _spawn_party).
func _arrive():
	if not _view_softened() or not _came_by_entry or Comfort.share(Comfort.SWAY) <= 0.0 or not camera.has_method("get_map_rect"):
		return
	var middle: Vector2 = camera.get_map_rect().get_center()
	var out: Vector2 = _view_want - middle
	if out.length() < 1.0:
		return
	camera.position = _view_want + out.normalized() * Grid.tiles(ARRIVE_TILES) * Comfort.share(Comfort.SWAY)
	camera.clamp_to_map()
	_arriving = ARRIVE_SECONDS


## A frame of the softer view: every frame, held or not, so it settles under a conversation too.
func _soften_view(delta: float):
	if not _view_softened() or not _view_has or _camera_gliding():
		return
	var sway := Comfort.share(Comfort.SWAY)
	var alone: bool = groups.size() <= 1 or Coop.networked
	var walked := _view_want - _view_was
	_view_was = _view_want
	var ahead := Vector2.ZERO
	if alone and walked.length() > 0.01 and walked.length() < Grid.tiles(1.0):
		ahead = walked.normalized() * Grid.tiles(LOOK_AHEAD_TILES) * sway
		_view_still = 0.0
	else:
		_view_still += delta
	if ahead != Vector2.ZERO or _view_still > LOOK_AHEAD_HOLD or sway <= 0.0:
		_look_ahead = _look_ahead.lerp(ahead, 1.0 - exp(-LOOK_AHEAD_RATE * delta))
		if ahead == Vector2.ZERO and _look_ahead.length() < 0.5:
			_look_ahead = Vector2.ZERO
	var about := _look_about_aim() if alone else Vector2.ZERO
	_look_about = _look_about.lerp(about, 1.0 - exp(-LOOK_ABOUT_RATE * delta))
	if about == Vector2.ZERO and _look_about.length() < 0.5:
		_look_about = Vector2.ZERO
	var to := _view_want + _look_ahead + _look_about
	_arriving = maxf(_arriving - delta, 0.0)
	if sway <= 0.0 or camera.position.distance_to(to) > Grid.tiles(VIEW_JUMP_TILES):
		camera.position = to
	else:
		var rate: float = ARRIVE_RATE if _arriving > 0.0 else FOLLOW_RATE / sway
		camera.position = camera.position.lerp(to, 1.0 - exp(-rate * delta))
		if camera.position.distance_to(to) < 0.25:
			camera.position = to
	if camera.has_method("clamp_to_map"):
		camera.clamp_to_map()
	_frame_the_room(delta, alone, sway)


## Which way the player looks about, and how far: the keys while `look_about` is held, or a pad's pointer at the screen's edge.
func _look_about_aim() -> Vector2:
	if is_holding() or picker != null or store_screen != null:
		return Vector2.ZERO
	var way := Vector2.ZERO
	if Pad.using_pad:
		if Pad.pointer_showing():
			var size: Vector2 = get_viewport().get_visible_rect().size
			var at: Vector2 = Pad.pointer() / size
			way.x = -_edge_push(at.x) + _edge_push(1.0 - at.x)
			way.y = -_edge_push(at.y) + _edge_push(1.0 - at.y)
	elif InputMap.has_action(&"look_about") and Input.is_action_pressed(&"look_about"):
		way = Pad.key_direction(&"move_left", &"move_right", &"move_up", &"move_down")
	return way.limit_length(1.0) * Grid.tiles(LOOK_ABOUT_TILES)


## 0 away from an edge to 1 on it, `share` being how far from that edge (0 to 1 of the screen).
static func _edge_push(share: float) -> float:
	return clampf(1.0 - share / LOOK_ABOUT_EDGE, 0.0, 1.0)


## The view eased in a little in a small enclosed place, and back out of one.
func _frame_the_room(delta: float, alone: bool, sway: float):
	var aim := 0.0
	var group := _camera_group()
	if alone and sway > 0.0 and _tile_map != null and group != null and group.leader != null:
		var tile: Vector2i = _tile_map.local_to_map(_tile_map.to_local(group.leader.global_position))
		if tile != _room_tile:
			_room_tile = tile
			_room_small = small_room_at(tile)
		if _room_small:
			aim = ROOM_ZOOM * sway
	# The camera listens (the proposals of 2026-11-16, section 10): over a long exchange it pushes in slowly, and lets go after.
	if alone and sway > 0.0 and Coop.talking():
		_talk_seconds += delta
	else:
		_talk_seconds = 0.0
	aim += TALK_ZOOM * sway * smoothstep(0.0, 1.0, _talk_seconds / TALK_PUSH_SECONDS)
	_room_zoom = lerpf(_room_zoom, aim, 1.0 - exp(-ROOM_RATE * delta))
	if absf(_room_zoom - aim) < 0.0005:
		_room_zoom = aim
	if not is_equal_approx(_room_zoom, _room_applied):
		var chosen: float = camera.zoom.x / (1.0 + _room_applied)
		camera.zoom = Vector2.ONE * chosen * (1.0 + _room_zoom)
		_room_applied = _room_zoom


## Takes the room's share off the zoom at once: before anything sets the zoom outright.
func _drop_room_zoom():
	if camera == null or _room_applied == 0.0:
		return
	camera.zoom = camera.zoom / (1.0 + _room_applied)
	_room_applied = 0.0
	_room_zoom = 0.0


## Whether `tile` is in a small enclosed place: the floor reached from it by walking, without passing from under a roof to the
## open sky or back, is ROOM_MOST_TILES or fewer.
func small_room_at(tile: Vector2i) -> bool:
	if _tile_map == null or not is_walkable(_tile_map.to_global(_tile_map.map_to_local(tile))):
		return false
	var roofed: bool = light != null and not light.under_the_sky(tile)
	var seen := {tile: true}
	var open: Array = [tile]
	while not open.is_empty():
		var at: Vector2i = open.pop_back()
		for step in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
			var next: Vector2i = at + step
			if seen.has(next):
				continue
			if not is_walkable(_tile_map.to_global(_tile_map.map_to_local(next))):
				continue
			if light != null and (not light.under_the_sky(next)) != roofed:
				continue
			seen[next] = true
			if seen.size() > ROOM_MOST_TILES:
				return false
			open.append(next)
	return true


func _on_party_leveled(_level: int):

	_paths_due = true


func _process(delta):
	_soften_view(delta)
	# Over a network: the camera drawn to another's conversation, and the other
	# player marked while they look at a picture - a conversation or not. On one
	# screen in co-op: drawn to whoever began one.
	var at_the_water: bool = sluices != null and sluices.steers_the_view(delta)
	# A shot given (ViewShots) has the view before anything else but the water.
	if not at_the_water and shots != null and shots.steer(delta):
		at_the_water = true
	if Net.with_another():
		if not at_the_water:
			_glide_camera(delta)
		_mark_the_looking()
	elif at_the_water:
		pass
	elif groups.size() > 1:
		_glide_camera(delta)
	elif conversation_shot >= 0:
		conversation_shot = -1
		_gliding_back = 0.0
		_camera_aim = []
	elif _camera_gliding():
		# Back from the water.
		_glide_camera(delta)
	var held_to_look: bool = watching_water() or (shots != null and shots.holding())
	for group in all_groups():
		group.held_to_look = held_to_look
	if picker != null or store_screen != null or is_holding() or get_tree().paused or SceneTransition.is_changing():
		return
	if not is_instance_valid(preparing) and not held_to_look:
		load("res://campaign/Evergrove.gd").map_step(self, delta)
	_light_goes_on(delta)
	# Spells to prepare: a long rest taken, or a dungeon begun (Campaign "Preparing spells").
	if Campaign.prepare_due and Campaign.asks_to_prepare and not is_instance_valid(preparing):
		if not Campaign.preparing_left().is_empty():
			preparing = PrepareSpells.new()
			add_child(preparing)
			return
		# Everybody has, by the time this map came to ask. Over a network that is the host's to say.
		if not Net.follows():
			Campaign.all_prepared()
	_shrink_on(delta)
	# Deep snow slows whoever walks in it.
	if elements != null:
		for group in all_groups():
			group.underfoot = elements.pace_at(group.position_of_leader())
	_bring_the_called(delta)
	_keep_the_strewn()
	# Over a network the host's map springs the traps, whoever steps on them;
	# here, one sprung there goes dark (Net).
	if Net.follows():
		_traps_gone_dark()
		_broken_there()
	else:
		_watch_traps()
	if _share_out_due():
		share_out()
	elif _management_due != "":
		_manage_party()
	elif _paths_due:
		_offer_paths()
	elif _store_due != "":
		_open_store()


const StrewnPatch := preload("res://exploration/StrewnPatch.gd")
## What shows the Caltrops lying on this map, or null, and what it was made from (Campaign.strewn).
var strewn_patch: Interactable = null
var _strewn_key := 0


## What broke on `tile` takes the Caltrops on it with it, as in a fight (Combat "Something strewn, and what breaks under it").
func _strewn_is_destroyed(tile: Vector2i):
	if Campaign.strewn.get("map", "") != Campaign.current_map or not Campaign.strewn.get("tiles", []).has(tile):
		return
	Campaign.strewn.tiles.erase(tile)
	log_message("The caltrops on it are destroyed.\n")
	if Campaign.strewn.tiles.is_empty():
		Campaign.strewn = {}


func _keep_the_strewn():
	var key := hash(Campaign.strewn)
	if key == _strewn_key:
		return
	_strewn_key = key
	if strewn_patch != null and is_instance_valid(strewn_patch):
		_interactables.erase(strewn_patch)
		if _current_target == strewn_patch:
			_current_target = null
		strewn_patch.queue_free()
	strewn_patch = null
	if Campaign.strewn.is_empty() or Campaign.strewn.map != Campaign.current_map or _tile_map == null:
		_update_prompt()
		return
	strewn_patch = StrewnPatch.new()
	strewn_patch.name = "StrewnPatch"
	strewn_patch.scene = self
	strewn_patch.key = Campaign.strewn.key
	strewn_patch.move = Campaign.strewn.move
	strewn_patch.tiles = Campaign.strewn.tiles.duplicate()
	strewn_patch.position = _tile_map.to_global(_tile_map.map_to_local(Campaign.strewn.at))
	add_child(strewn_patch)
	_interactables.append(strewn_patch)
	# In reach as he strews them, without anybody having to take a step.
	_update_prompt()


## Puts the choice up for the first of the party with a path still to choose.
func _offer_paths():
	_paths_due = false
	var setup := _map_setup()
	# Over a network the host's screen asks, for everybody (Net).
	if not Campaign.asks_for_paths or (setup != null and not setup.asks_for_paths) or Net.follows():
		return
	var due := Campaign.choosing_paths()
	if due.is_empty():
		return
	_path_layer = _overlay("PathChoice")
	picker = SubclassPicker.new()
	picker.process_mode = Node.PROCESS_MODE_ALWAYS
	_path_layer.add_child(picker)
	picker.offer(due[0])
	picker.chosen.connect(_on_path_chosen)
	MenuPause.hold(picker)


func _on_path_chosen(_key: String, _subclass: String):
	MenuPause.release(picker)
	_path_layer.queue_free()
	_path_layer = null
	picker = null
	# Whoever else is still to choose goes next.
	_paths_due = true


## A layer over the map, dimmed, for a choice or a store to sit on.
func _overlay(layer_name: String) -> CanvasLayer:
	var layer := CanvasLayer.new()
	layer.name = layer_name
	layer.layer = 60
	layer.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(layer)
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.6)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	layer.add_child(dim)
	return layer


## --- Moves outside a fight ---
##
## The party's moves on a map (OutsideMoves): the panel in the action bar's place
## (OutsideMovesPanel), the Outside Spell key's choice on a map nobody watches
## (on a watched one it is StealthBar.outside_spell), the party's hurry, and the
## Hide UI key.

## The moves panel, while the HUD has one.
var moves_panel: OutsideMovesPanel = null
## The choice the Outside Spell key put up, while it is up.
var spell_choice: Control = null
## Whether the player has the HUD hidden (Hide UI).
var ui_hidden := false
var _hurry_left := 0.0
const OutsideSpellChoice := preload("res://ui/outside_spell_choice.gd")
## What a move has left lying on this map for a while, by the id of its record (GroveMap.in_step).
var left_here := {}


## The party hurries for `seconds` more, by its record's count (Speed - OutsideMoves; GroveMap.in_step): every player's group of it.
func hurry_for(seconds: float):
	var hurried_until_now := hurried()
	_hurry_left = seconds
	for group in all_groups():
		group.hurry = OutsideMoves.HURRY if hurried() else 1.0
	if hurried_until_now and not hurried():
		log_message("The party's hurry wears off.\n")


## Whether the party is hurrying now.
func hurried() -> bool:
	return _hurry_left > 0.0


## Seconds of hurry left.
func hurry_left() -> float:
	return _hurry_left


## Hides the HUD but for the conversation and the log, or puts it back: the
## party portraits, the action bar and the moves, the prompt, and on a watched
## map the stealth bar, the objectives and the prompts over heads.
func set_ui_hidden(on: bool):
	if reach_mark != null and is_instance_valid(reach_mark):
		reach_mark.visible = not on
	ui_hidden = on
	if game_ui != null and game_ui.has_method("set_ui_hidden"):
		game_ui.set_ui_hidden(on)
	if stealth != null:
		stealth.set_ui_hidden(on)
	_update_prompt()


## --- Co-op (Coop) ---
##
## Each player walks a group of their own (Campaign.controllers): the first
## player's is the party node it always was (_main_party), the others' are more
## ExplorationParty nodes beside it, every one walked by its player's own
## device. `party` is whoever's press is being handled (Coop.acting), so E, G,
## Tab, Stay Here and the stealth bar's keys act for them; their characters come
## first in Campaign.living_party() for the moment, so the leader is theirs too.
## Every group knows the others (`companions`), so sprite_for - what the guards,
## a fight built on the spot and a conversation ask - finds everybody. One
## camera frames them all, pulling back as far as COOP_ZOOM_FLOOR, and the
## leash keeps any group from walking further than LEASH_TILES from the middle
## of the others. Anything that holds the party (a conversation, a catch, a
## menu) holds every group.

## How far a group may walk from the middle of the others, in tiles - a
## PROPOSAL value.
const LEASH_TILES := 10.0
## How far the view may pull back to keep everybody in it, as a share of the
## map's own zoom - a PROPOSAL value.
const COOP_ZOOM_FLOOR := 0.6
## Room kept round everybody in the view, in tiles.
const COOP_VIEW_ROOM := 5.0

## Every player's group, by player number - empty outside co-op.
var groups := {}
## The map's own zoom, before co-op pulled the view back.
var _coop_zoom := 0.0


func _acting_group() -> ExplorationParty:
	if not groups.is_empty() and groups.has(Coop.acting) and is_instance_valid(groups[Coop.acting]):
		return groups[Coop.acting]
	return _camera_group()


## The group this machine's camera goes with: over a network its own player's,
## or watching, the first's. On one screen the camera frames them all (_frame_groups).
func _camera_group() -> ExplorationParty:
	var here := Coop.player_here()
	if here != Coop.ANYONE and groups.has(here) and is_instance_valid(groups[here]):
		return groups[here]
	return _main_party


## Every group walking the map - the party alone, outside co-op.
func all_groups() -> Array:
	if groups.is_empty():
		return [_main_party] if _main_party != null else []
	return groups.values().filter(func(group): return is_instance_valid(group))


## The first player with anybody standing: whose group is the party node.
func _first_player() -> int:
	var ids := Coop.players_in_the_party()
	return ids[0] if not ids.is_empty() else 0


## How each of `keys` looks, for a group's setup.
func _looks_of(keys: Array) -> Array:
	var looks := []
	for key in keys:
		if CombatantDatabase.combatants.has(key):
			looks.append(Campaign.drawn_as(key))
	return looks


## What `group` is set up with: its player's characters in co-op.
func _textures_for(group: ExplorationParty) -> Array:
	if groups.is_empty() or group == null or group.player < 0:
		return _party_textures()
	return _looks_of(Coop.keys_of(group.player))


## Who walks in the acting group, in marching order.
func _line_keys() -> Array:
	if groups.is_empty():
		return Campaign.living_party()
	return Coop.keys_of(party.player)


## The group `key` walks in, or null.
func _group_of(key: String) -> ExplorationParty:
	for group in all_groups():
		if group.own_sprite_for(key) != null:
			return group
	return null


## Lays the groups out afresh for who steers whom now: each where its leader
## stood, `leading` from `from`, and anybody new beside the party.
func _build_groups(leading: ExplorationParty, from: Vector2):
	var was := {}
	for id in groups:
		var group = groups[id]
		if is_instance_valid(group) and group.leader != null:
			was[id] = group.position_of_leader()
	for id in groups:
		var group = groups[id]
		if is_instance_valid(group) and group != _main_party:
			group.queue_free()
	groups.clear()
	if not Coop.on():
		_main_party.player = -1
		_main_party.companions = []
		_main_party.leash = Callable()
		_main_party.setup(_party_textures(), from if leading == _main_party else _main_party.position_of_leader(), is_walkable)
		_frame_groups()
		return
	var ids := Coop.players_in_the_party()
	var first := _first_player()
	var main_at := from if leading == _main_party else _main_party.position_of_leader()
	_main_party.player = first
	_main_party.puppet = not Coop.is_local(first)
	_main_party.setup(_looks_of(Coop.keys_of(first)), main_at, is_walkable)
	groups[first] = _main_party
	for id in ids:
		if id == first:
			continue
		var group := ExplorationParty.new()
		group.name = "Party%d" % (id + 1)
		group.player = id
		group.puppet = not Coop.is_local(id)
		add_child(group)
		var at: Vector2 = was.get(id, _beside(main_at, groups.size()))
		if leading != null and leading.player == id:
			at = from
		group.setup(_looks_of(Coop.keys_of(id)), at, is_walkable)
		group.moved.connect(_group_moved.bind(group))
		groups[id] = group
	for group in groups.values():
		group.companions = groups.values()
		# Only on one screen, with one camera to keep them all in (the designer,
		# 2026-11-04: "Still on leash, only want for local co op").
		group.leash = _within_leash if not Coop.networked else Callable()
		_ring(group)
	_frame_groups()


## Somewhere to stand `nth` beside `at` - a tile or so off, on open ground.
func _beside(at: Vector2, nth: int) -> Vector2:
	for step in [Vector2.RIGHT, Vector2.LEFT, Vector2.DOWN, Vector2.UP, Vector2(1, 1), Vector2(-1, 1), Vector2(1, -1), Vector2(-1, -1)]:
		var there: Vector2 = at + step * Grid.tiles(float(nth))
		if is_walkable(there):
			return there
	return at


## Each player's colour round their group's feet.
func _ring(group: ExplorationParty):
	for sprite in group._members():
		var ring = sprite.get_node_or_null("CoopRing")
		if ring == null:
			ring = _CoopRing.new()
			ring.name = "CoopRing"
			ring.show_behind_parent = true
			sprite.add_child(ring)
		ring.colour = Coop.colour_of(group.player)
		ring.queue_redraw()


## A group walked: the camera, what is in reach, its automatic triggers and
## those staying, all as its player.
func _group_moved(leader_position: Vector2, group: ExplorationParty):
	var before := Coop.acting
	Coop.acting = group.player
	# Over a network the camera is this machine's player's, wherever the other walks.
	if not Coop.networked or group == _camera_group():
		_follow_camera(leader_position)
	_check_contact_triggers(leader_position)
	_pick_up_stayers(leader_position, group)
	Coop.acting = before
	_update_prompt()


## Somebody joined or left the game, or changed whom they steer.
func _on_players_changed():
	if _main_party == null or not is_inside_tree():
		return
	_build_groups(_main_party, _main_party.position_of_leader())
	_keep_stayers()
	_refresh_party_panel()
	_update_prompt()


## Keeps everybody in view - true while there is more than one group to frame.
func _frame_groups() -> bool:
	if camera == null:
		return false
	# On one screen, everybody. Over a network each machine has a camera of its
	# own, and the other player may be anywhere.
	if Coop.networked:
		return false
	var leaders := []
	for group in all_groups():
		if group.leader != null:
			leaders.append(group.leader.position)
	# A familiar steered in co-op is kept in the frame too.
	if not groups.is_empty() and familiar_keeper != null and familiar_keeper.controlling and familiar_keeper.familiar != null:
		leaders.append(familiar_keeper.familiar.position)
	if leaders.size() < 2:
		if _coop_zoom > 0.0:
			_aim_camera(_camera_aim[0] if not _camera_aim.is_empty() else camera.position, _coop_zoom)
			_coop_zoom = 0.0
		return false
	var box := Rect2(leaders[0], Vector2.ZERO)
	for at in leaders:
		box = box.expand(at)
	if _coop_zoom <= 0.0:
		_drop_room_zoom()
		_coop_zoom = camera.zoom.x
	var view: Vector2 = camera.get_viewport_rect().size
	var room := box.size + Vector2.ONE * Grid.tiles(COOP_VIEW_ROOM)
	var needed := minf(view.x / room.x, view.y / room.y)
	_aim_camera(box.get_center(), clampf(needed, _coop_zoom * COOP_ZOOM_FLOOR, _coop_zoom))
	return true


## Whether `group` may step to `to`: within LEASH_TILES of the middle of the
## other groups, or at least no further from it than it is now.
func _within_leash(group: ExplorationParty, to: Vector2) -> bool:
	var middle := Vector2.ZERO
	var others := 0
	for other in all_groups():
		if other != group and other.leader != null:
			middle += other.leader.position
			others += 1
	if others == 0 or group.leader == null:
		return true
	middle /= others
	var then := to.distance_to(middle)
	return then <= Grid.tiles(LEASH_TILES) or then <= group.leader.position.distance_to(middle)


## What each player here can do where they stand: "Player 2: Press A to talk".
func _coop_prompts() -> String:
	var lines := []
	var ids := groups.keys()
	ids.sort()
	for id in ids:
		var group = groups[id]
		if not is_instance_valid(group) or group.puppet:
			continue
		# Whoever is seeing through the familiar's eyes has nothing to hand.
		if familiar_keeper != null and familiar_keeper.controlling and familiar_keeper.steerer == id:
			continue
		var target := _nearest_interactable(group)
		if target == null:
			continue
		var pad: bool = Coop.device_of_player(id) >= 0
		lines.append("%s: Press %s to %s" % [Coop.name_of(id), Pad.key_on(pad, &"interact"), target.prompt.to_lower()])
	return "\n".join(lines)


## The Players panel up over the map to share the party out again, or null.
var _sharing: CanvasLayer = null


## Whether to offer to share the party out again: a player steers nobody now
## (theirs left the party, or fell), and this is not what was offered last.
func _share_out_due() -> bool:
	if not Coop.on() or _sharing != null or PlayersPanel.party_now().is_empty():
		return false
	return not _stranded().is_empty() and Coop.party_shape() != Coop.share_out_offered


## The players steering nobody standing - but for one who has just joined over
## a network and is still choosing whom to play (Net.choosing). Over a network,
## only this machine's own: the other player is offered it on their screen, and
## a panel up here for them would only stand this player's party.
func _stranded() -> Array:
	# All following Cyrus (StealthWatch "The Company Unseen"), nobody is left out.
	if stealth != null and is_instance_valid(stealth) and stealth.company_on():
		return []
	return Coop.stranded().filter(func(id): return not Net.choosing(id) and (not Net.with_another() or Coop.is_local(id)))


## Puts the Players panel up, the party as it stands, to share it out again
## (the designer, 2026-10-29). Done leaves it as it is.
func share_out():
	Coop.share_out_offered = Coop.party_shape()
	var names := _stranded().map(func(id): return Coop.name_of(id))
	open_players("%s has nobody left to steer. Share the party out again - or Done to leave it as it is." % " and ".join(names))


## Somebody who has just joined the party, for Party Management to come up for
## once nothing else is going on (the designer, 2026-10-31) - "" when nobody.
var _management_due := ""


func _on_member_joined(key: String):
	# Over a network the host's map says, for both machines (Net).
	if Coop.on() and not Net.follows():
		_management_due = key


## Party Management up, for who steers whoever has just joined - on the other
## machine too, over a network.
func _manage_party():
	var key := _management_due
	_management_due = ""
	if not Coop.on() or not Campaign.party_order.has(key):
		return
	var note := "%s joins the party. Who steers them?" % Campaign.display_name_of(key)
	open_players(note, true)
	Net.manage_party_there(note)


## The Players panel over the map, the party as it stands (the pause menu's
## Party Management - `management` - and share_out), with `note` over it.
func open_players(note: String = "", management: bool = false):
	if _sharing != null:
		if not management:
			return
		# Party Management asked for over an offer to share out: in its place.
		for offered in _sharing.find_children("*", "PlayersPanel", true, false):
			offered.close()
		if _sharing != null:
			_sharing.queue_free()
			_sharing = null
	_sharing = _overlay("ShareOut")
	var panel := PlayersPanel.new()
	panel.only_party = true
	panel.management = management
	panel.note = note
	panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	panel.closed.connect(_shared_out.bind(panel))
	_sharing.add_child(panel)
	MenuPause.hold(panel)


func _shared_out(panel: Node):
	MenuPause.release(panel)
	if _sharing != null:
		_sharing.queue_free()
	_sharing = null
	# What they settled on is not to be offered again.
	Coop.share_out_offered = Coop.party_shape()


## A player's colour under each of their party's feet.
class _CoopRing extends Node2D:
	var colour := Color.WHITE

	func _draw():
		var tile := float(Grid.TILE_SIZE)
		draw_arc(Vector2(0, tile * 0.32), tile * 0.3, 0.0, TAU, 40, Color(colour, 0.85), 8.0)


## --- Staying behind ---
##
## The leader told to stay where they are (Stay Here): they stand there, out of
## the line, and the next of the party not told to stay takes the lead from
## where they were walking. With nobody else to lead, the leader stays the
## leader. Walking the leader back up to somebody staying has them fall in
## behind again; Tab goes round only those in the line. The guards see somebody
## staying where they stand, and a fight places them there (the designer,
## 2026-10-29).

const NOWHERE := Vector2(-99999, -99999)
## How near the leader has to come to somebody staying for them to fall in.
const PICK_UP_TILES := 1.0
## How far the lead has to have gone from somebody staying before coming back picks them up.
const LEFT_BEHIND_TILES := 2.5
## Those staying whom the lead has walked away from since.
var _left_behind := {}
## Where everybody stood as Stay Here passed the lead (key -> place, and "next"), for the
## rebuilt line (ExplorationParty.keep_places).
var _places_kept := {}

## Who is staying, and where: combatant key -> world position.
var staying := {}
## Where the next rebuild of the line starts from, when not the leader's spot.
var _lead_from := NOWHERE
## Set while Tab turns the order round past those staying, so the line is
## rebuilt once at the end rather than at every turn.
var _passing_lead := false


## The leader stays here, and the next of the party not staying leads. False,
## and nothing changed, with nobody else to lead.
func stay_here() -> bool:
	if party == null or is_holding() or controlling_familiar():
		return false
	var leading := Campaign.leader()
	var next := ""
	for key in _line_keys():
		if key != leading and not staying.has(key) and party.own_sprite_for(key) != null:
			next = key
			break
	if next == "":
		# Alone, with somebody waiting who can reach them, it calls them over instead (a pad's only way to: Touchpad). Decided on how
		# things stand now, never on the list the moves panel had made a moment before.
		_call_checked_ms = -1000000
		if can_call_party():
			return call_party()
		log_message("Nobody else to lead - [color=yellow]%s[/color] keeps the lead.\n" % Campaign.display_name_of(leading))
		return false
	staying[leading] = party_position()
	_left_behind.erase(leading)
	_lead_from = party.own_sprite_for(next).global_position
	_places_kept = {"next": next}
	for sprite in party._line():
		_places_kept[sprite.get_meta("combatant_key", "")] = sprite.position
	Campaign.set_leader(next)
	log_message("[color=yellow]%s[/color] stays where they are; [color=yellow]%s[/color] leads.\n" % [
		Campaign.display_name_of(leading), Campaign.display_name_of(next)])
	return true


## --- Through the ice ---
##
## Ice that melts over deep water lets in whoever of the party stands on it, and nobody swims yet (MapElements._gives_way; the designer,
## 2026-12-10: "If it's deep water for now have them simply die"): `keys` are fallen, as they would be in a fight, and are brought back
## as from one - Resuscitate, a rest. The rest stay where they stood, the next of them leading. With nobody left, a stealth map starts
## over and any other goes back to the title screen (_all_lost; PROPOSAL).

## How long after the last of them has gone under before the map goes.
const ALL_LOST_SECONDS := 3.5


func drown(keys: Array):
	if party == null or keys.is_empty():
		return
	var places := {"everybody": true}
	for group in all_groups():
		for sprite in group._line():
			places[sprite.get_meta("combatant_key", "")] = sprite.position
	for key in keys:
		log_message("[color=red]%s[/color] falls through the ice into deep water, and goes under.\n" % Campaign.display_name_of(key))
		staying.erase(key)
		coming.erase(key)
		if familiar_keeper != null and familiar_keeper.familiar != null and familiar_keeper.caster == key:
			familiar_keeper.dismiss()
	var left := Campaign.living_party().filter(func(key): return not keys.has(key))
	# The Hound goes with whoever called it, and goes on without nobody.
	var hound := Combat.Grove.find("kindled_hound")
	if not hound.is_empty() and not left.has(hound.owner):
		left.erase("kindled_hound")
	if not left.is_empty():
		places["next"] = left[0]
		_places_kept = places
		var next = party.sprite_for(left[0])
		if next != null:
			_lead_from = next.global_position
	Campaign.fall_outside(keys)
	load("res://exploration/GroveMap.gd").companion(self)
	if left.is_empty():
		_all_lost()


## Whoever of the party has fallen in the water since the line was last drawn goes under where they stand, out of the line. On a joiner
## too, whose party the host's word has changed.
func _leave_the_drowned():
	if elements == null or not is_instance_valid(elements):
		return
	for group in all_groups():
		for sprite in group._members():
			var key: String = sprite.get_meta("combatant_key", "")
			if key == "" or Campaign.is_alive(key) or sprite.sunk or not elements.wading_at(_tile_of(sprite.global_position)):
				continue
			var at: Vector2 = sprite.global_position
			var deep: int = sprite.z_index
			sprite.get_parent().remove_child(sprite)
			sprite.remove_from_group(Depth.PARTY)
			add_child(sprite)
			sprite.global_position = at
			sprite.z_index = deep
			elements._splash(null, at, 1.0)
			sprite.sink()
			if not Campaign.living_party().is_empty():
				get_tree().create_timer(CombatantSprite.sinking_seconds() + 0.3).timeout.connect(sprite.queue_free)


## Whether the whole party has been lost on the map, which is about to go.
var all_lost := false
## Whether it goes by itself: off for a test.
var leaves_when_lost := true


func _all_lost():
	all_lost = true
	_blocking_interaction = true
	log_message("[color=red]Nobody is left standing.[/color]\n")
	if not leaves_when_lost or Net.follows():
		return
	await get_tree().create_timer(ALL_LOST_SECONDS).timeout
	if not is_inside_tree() or not Campaign.living_party().is_empty():
		return
	if Campaign.can_restart_stealth():
		Campaign.restart_stealth()
	else:
		Campaign.to_main_menu("", "The ice gave way under the whole party.")


## Puts everybody staying back where they stay, after the line is rebuilt.
func separated_positions(live_join := false) -> Dictionary:
	var places := {}
	for group in all_groups():
		if group != _main_party and group.leader != null:
			places[group.leader.get_meta("combatant_key", "")] = group.leader.global_position
		for sprite in group.stayers:
			var key: String = sprite.get_meta("combatant_key", "")
			if staying.has(key):
				places[key] = sprite.global_position
	var state := {"map": map_path(), "positions": places}
	if live_join:
		state["calling"] = coming.keys()
	return state


func restore_separated(state: Dictionary):
	if state.get("map") != map_path() or not state.get("positions") is Dictionary or _tile_map == null:
		return
	for key in Campaign.living_party():
		var point = state.positions.get(key)
		if not point is Vector2 or not point.is_finite():
			continue
		var group := _group_of(key)
		if group == null:
			continue
		var sprite := group.own_sprite_for(key)
		if sprite == null:
			continue
		if not _may_stand_at(point):
			point = nearest_standing(point)
			if point == Vector2.INF:
				continue
		if sprite == group.leader:
			group.teleport(group.to_local(point))
			continue
		staying[key] = group.to_local(point)
		group.stay(sprite, staying[key])
		# Only a live join catches up with a call. On load the designer wants to call again.
		if Net.follows() and state.get("calling") is Array and key in state.calling:
			coming[key] = {"route": [], "next": 0}
			sprite.play_walk()
	_call_checked_ms = -1000000


func _keep_stayers():
	for key in staying.keys():
		var group := _group_of(key)
		var sprite = group.own_sprite_for(key) if group != null else null
		if not Campaign.is_alive(key) or not Campaign.party_order.has(key) or sprite == null or sprite == group.leader:
			staying.erase(key)
			continue
		group.stay(sprite, staying[key])
	# A familiar on its caster's shoulder rides on their new figure.
	if familiar_keeper != null:
		familiar_keeper.keep_perched()


## Somebody staying, with the leader of their group (`group`, or the party)
## come up to them, falls in behind.
func _pick_up_stayers(leader_position: Vector2, group: ExplorationParty = null):
	if group == null:
		group = party
	for key in staying.keys():
		var sprite = group.own_sprite_for(key)
		if sprite == null or not group.stayers.has(sprite):
			continue
		if scouting != null and scouting.waiting.has(key):
			continue
		var gap: float = staying[key].distance_to(leader_position)
		# Whoever took over starts right beside them: only coming back counts, once the
		# lead has been away (the designer, 2026-11-05).
		if not _left_behind.has(key):
			if gap >= Grid.tiles(LEFT_BEHIND_TILES):
				_left_behind[key] = true
			continue
		# Only somebody who could step straight up to the leader: not from below while the leader stands on raised ground.
		if gap <= Grid.tiles(PICK_UP_TILES) and steps_between(_tile_of(staying[key]), _tile_of(leader_position)):
			coming.erase(key)
			staying.erase(key)
			_left_behind.erase(key)
			group.rejoin(sprite)
			# The line laid through where they all stand, so nobody is put back on a trail the leader climbed.
			group.keep_places({})
			log_message("[color=yellow]%s[/color] falls in behind.\n" % Campaign.display_name_of(key))


## --- Called over ---
##
## Somebody staying - told to (Stay Here), or left below as Cyrus climbed - can be called to the leader (call_party: C; Stay Here
## does it too with nobody else in the line, a pad's only way; the moves panel's Call). They walk to the leader by walking_route:
## the shortest and safest way the party knows of, over ground it has seen (MapMemory), up raised ground only by a ladder, round
## every trap it knows of and dearer near a guard or a roamer it can see where they stand. What they do not know of they walk into
## like anybody: a hidden trap on the way goes off (_watch_traps). On reaching the leader they fall in behind (the designer,
## 2026-11-19). PROPOSAL.

## How near a guard or a roamer a way grows dearer, in tiles, and by how much a tile for each tile nearer.
const GAZE_TILES := 4
const GAZE_COST := 3.0
## How often whether anybody can be called is worked out again, in seconds.
const CALL_CHECK_SECONDS := 0.4
## The eight steps, straight ones first.
const STEPS := [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1),
	Vector2i(1, 1), Vector2i(1, -1), Vector2i(-1, 1), Vector2i(-1, -1)]

## Those walking to the leader: key -> {"route": tiles, "next": the index of the tile they are making for}.
var coming := {}
var _callable: Array = []
var _call_checked_ms := -1000000
## What `_callable` was worked out for (_call_state).
var _call_checked_for: Array = []


## The tile a point of the party's (the groups' own space, which is the map's) stands on.
func _tile_of(point: Vector2) -> Vector2i:
	return _tile_map.local_to_map(_tile_map.to_local(point)) if _tile_map != null else Vector2i.ZERO


## The middle of `tile`, in the same space.
func _middle_of(tile: Vector2i) -> Vector2:
	return _tile_map.to_global(_tile_map.map_to_local(tile))


## Whether somebody who does not climb may step from tile `a` onto `b` beside it (or stay on it): ground they may stand on, and not
## up onto raised ground but by a ladder. A step to a corner needs both tiles beside it open and all four at one height, since
## walking cuts no corners.
func steps_between(a: Vector2i, b: Vector2i) -> bool:
	if a == b:
		return true
	# Regroup routes are for those left behind, never borrowed Shrink.
	if (is_small_gap(a) or is_small_gap(b)):
		return false
	if absi(a.x - b.x) > 1 or absi(a.y - b.y) > 1 or not is_walkable(_tile_map.map_to_local(b)):
		return false
	if climbs_up(a, b) and not by_ladder(a, b):
		return false
	if a.x != b.x and a.y != b.y:
		for side in [Vector2i(b.x, a.y), Vector2i(a.x, b.y)]:
			if not is_walkable(_tile_map.map_to_local(side)) or _climbable.has(side) != _climbable.has(a):
				return false
		if _climbable.has(b) != _climbable.has(a):
			return false
	return true


## What the party knows of that a way should keep from: the tiles of the traps it knows of (MagicTrap.known_to_party, on ground it
## has seen), and the tiles guards and roamers stand on where it can see them now. A trap it has not seen, or a hidden one, is not
## here, and is walked over.
func _known_dangers() -> Dictionary:
	var traps := {}
	for trap in _traps:
		if is_instance_valid(trap) and trap.known_to_party():
			var at := _tile_of(trap.global_position)
			if memory == null or memory.has_seen(at):
				traps[at] = true
	var foes: Array = []
	var watchers: Array = stealth.guards.duplicate() if stealth != null else []
	var map := get_node_or_null(MAP_NODE)
	if map != null:
		watchers.append_array(map.find_children("*", "Roamer", true, false))
		# Those who live here and would come for the party (Inhabitant).
		watchers.append_array(get_tree().get_nodes_in_group(INHABITANTS).filter(func(someone): return map.is_ancestor_of(someone) \
			and someone.fights_now()))
	for foe in watchers:
		if not is_instance_valid(foe) or not foe.is_visible_in_tree() or foe.get("knocked_out") == true:
			continue
		var at := _tile_of(foe.global_position)
		if memory == null or memory.has_seen(at):
			foes.append(at)
	return {"traps": traps, "foes": foes}


## What stepping onto `tile` costs a way beyond its length: INF onto a trap the party knows of, more the nearer a foe it can see.
func _danger_at(tile: Vector2i, dangers: Dictionary) -> float:
	if dangers.traps.has(tile):
		return INF
	var cost := 0.0
	for foe in dangers.foes:
		var near: int = maxi(absi(foe.x - tile.x), absi(foe.y - tile.y))
		if near < GAZE_TILES:
			cost += (GAZE_TILES - near) * GAZE_COST
	return cost


## The way somebody of the party who does not climb would walk from tile `from` to tile `to`: the tiles after `from`, ending on
## `to`, or empty with none. Only over ground the party has seen, by steps_between, round the dangers it knows of (_danger_at),
## shortest first (A*).
func walking_route(from: Vector2i, to: Vector2i) -> Array[Vector2i]:
	var search := RouteSearch.new(self, from, to)
	search.run()
	return search.route


## The shut doors the party could open as they stand, for a way that goes through them (WayPath): {tile: StealthDoor}. Not one that leads
## to another map.
func doors_to_open() -> Dictionary:
	var found := {}
	var map := get_node_or_null(MAP_NODE)
	if map == null or _tile_map == null:
		return found
	for door in map.find_children("*", "StealthDoor", true, false):
		if not door.passable() and not door.leads_elsewhere:
			found[_tile_of(door.global_position)] = door
	return found


## Whether the leader of the party has nobody else in the line: Stay Here calls those waiting then.
func leads_alone() -> bool:
	return party != null and party.leader != null and party.followers.is_empty()


## The terrain scene this map is laid on: its TileMap's own scene, or the scene it was made in (as SceneTransition._ground_of).
func own_ground() -> String:
	if _tile_map == null:
		return ""
	if _tile_map.scene_file_path != "":
		return _tile_map.scene_file_path
	return _tile_map.owner.scene_file_path if _tile_map.owner != null else ""


## --- Back from a fight on this ground ---
##
## A fight won on the map's own ground (Campaign.after_fight: a stealth map caught, a fight on the map) does not line the party up
## again where it began: whoever leads stands where they stood as it ended, everybody else where they stood, and they walk over to
## the leader as if called (call_party: by the ways the party knows). Whoever has nowhere to stand here, or no way over, falls in
## behind at once. The party as one line only, not split between players (the designer, 2026-11-20). PROPOSAL.
func _back_from_the_fight():
	var after: Dictionary = Campaign.after_fight
	Campaign.after_fight = {}
	if after.is_empty() or party == null or party.leader == null or _tile_map == null or Coop.on():
		return
	if own_ground() == "" or after.get("ground", "") != own_ground():
		return
	var places: Dictionary = after.get("places", {})
	var leading: String = party.leader.get_meta("combatant_key", "")
	if places.has(leading):
		var at: Vector2 = party.to_local(_middle_of(places[leading]))
		if is_walkable(at):
			party.teleport(at)
			_follow_camera(party.position_of_leader())
	var apart := []
	for sprite in party.followers.duplicate():
		var key: String = sprite.get_meta("combatant_key", "")
		if not places.has(key):
			continue
		var spot: Vector2 = party.to_local(_middle_of(places[key]))
		if not is_walkable(spot) or spot.distance_to(party.position_of_leader()) <= Grid.tiles(PICK_UP_TILES):
			continue
		staying[key] = spot
		_left_behind[key] = true
		party.stay(sprite, spot)
		apart.append(key)
	if apart.is_empty():
		return
	# Over to the leader, as if called; nobody stands about with no way over: they fall in at once.
	var to := _tile_of(party.position_of_leader())
	var fell_in := false
	for key in apart:
		var sprite = party.own_sprite_for(key)
		var route := walking_route(_tile_of(sprite.position), to) if sprite != null else ([] as Array[Vector2i])
		if not route.is_empty():
			coming[key] = {"route": route, "next": 0}
			sprite.play_walk()
			continue
		staying.erase(key)
		_left_behind.erase(key)
		if sprite != null:
			party.rejoin(sprite)
			fell_in = true
	if fell_in:
		party.keep_places({})
	_call_checked_ms = -1000000


## Those staying with the party's leader whom a call would bring: not on their way already, and with a way to the leader. Worked
## out again at most every CALL_CHECK_SECONDS, since the moves panel asks every frame, and at once whenever what it was worked out
## for has changed (_call_state). It once answered from a list made before somebody stayed, so that Stay Here kept the lead or
## called them over by how long ago the panel had last asked (the `outside` suite, 2026-12-18).
func callable_keys() -> Array:
	var now := Time.get_ticks_msec()
	var state := _call_state()
	if state == _call_checked_for and now - _call_checked_ms < CALL_CHECK_SECONDS * 1000.0:
		return _callable
	_call_checked_ms = now
	_call_checked_for = state
	_callable = []
	if party == null or party.leader == null or _tile_map == null:
		return _callable
	var to := _tile_of(party.position_of_leader())
	for key in staying.keys():
		var sprite = party.own_sprite_for(key)
		if sprite != null and party.stayers.has(sprite) and not coming.has(key) and Campaign.is_alive(key) \
				and not walking_route(_tile_of(sprite.position), to).is_empty():
			_callable.append(key)
	return _callable


## What callable_keys' list holds good for: the group asked about (each player's own in co-op), the leader's tile, and each of those
## staying: where they stand, whether they stand there still, whether they are on their way and whether they are up.
func _call_state() -> Array:
	if party == null or party.leader == null or _tile_map == null:
		return []
	var waiting := []
	for key in staying.keys():
		var sprite = party.own_sprite_for(key)
		var at := _tile_of(sprite.position) if sprite != null else Vector2i(-99999, -99999)
		waiting.append([key, at, sprite != null and party.stayers.has(sprite), coming.has(key), Campaign.is_alive(key)])
	return [party.get_instance_id(), _tile_of(party.position_of_leader()), waiting]


func can_call_party() -> bool:
	return not callable_keys().is_empty()


## Calls those staying who can reach the leader over to them (see "Called over"). False, and nobody moved, with nobody to call.
func call_party() -> bool:
	if scouting != null and not scouting.waiting.is_empty() and party == _group_of("cyrus"):
		if not party.puppet:
			scouting.plan("call")
		return true
	if party == null or party.leader == null or is_holding() or controlling_familiar():
		return false
	_call_checked_ms = -1000000
	var to := _tile_of(party.position_of_leader())
	var called := []
	for key in callable_keys():
		var sprite = party.own_sprite_for(key)
		var route := walking_route(_tile_of(sprite.position), to)
		if route.is_empty():
			continue
		coming[key] = {"route": route, "next": 0}
		sprite.play_walk()
		called.append("[color=yellow]%s[/color]" % Campaign.display_name_of(key))
	_call_checked_ms = -1000000
	var leader_name := Campaign.display_name_of(party.leader.get_meta("combatant_key", ""))
	if called.is_empty():
		log_message("Nobody waiting can reach [color=yellow]%s[/color] by a way they know.\n" % leader_name)
		return false
	var listed: String = called[0] if called.size() == 1 else ", ".join(called.slice(0, called.size() - 1)) + " and " + called[-1]
	log_message("%s %s over to [color=yellow]%s[/color].\n" % [listed, "comes" if called.size() == 1 else "come", leader_name])
	return true


## Those called over walk on, at the party's pace, and fall in behind on reaching the leader (as _pick_up_stayers has them). One who
## reaches the end of the way with the leader gone on is given a new way to where the leader is, or waits there with none.
func _bring_the_called(delta: float):
	for key in coming.keys():
		var group := _group_of(key)
		var sprite = group.own_sprite_for(key) if group != null else null
		if sprite == null or not group.stayers.has(sprite) or not Campaign.is_alive(key) or not staying.has(key):
			coming.erase(key)
			continue
		var leader_at: Vector2 = group.position_of_leader()
		if sprite.position.distance_to(leader_at) <= Grid.tiles(PICK_UP_TILES) and steps_between(_tile_of(sprite.position), _tile_of(leader_at)):
			coming.erase(key)
			staying.erase(key)
			_left_behind.erase(key)
			group.rejoin(sprite)
			group.keep_places({})
			sprite.play_idle()
			log_message("[color=yellow]%s[/color] falls in behind.\n" % Campaign.display_name_of(key))
			continue
		var walk: Dictionary = coming[key]
		# A door, flood or MapChange can close the next step after a call was made.
		if walk.next < walk.route.size() and not steps_between(_tile_of(sprite.position), walk.route[walk.next]):
			walk.next = walk.route.size()
		if walk.next >= walk.route.size():
			var here := _tile_of(sprite.position)
			var again := walking_route(here, _tile_of(leader_at))
			if again.is_empty() or (again.size() == 1 and again[0] == here):
				coming.erase(key)
				sprite.play_idle()
				continue
			walk.route = again
			walk.next = 0
		var goal: Vector2 = group.to_local(_middle_of(walk.route[walk.next]))
		var to_go: Vector2 = goal - sprite.position
		var stride: float = group.move_speed * delta
		if to_go.length() <= stride:
			sprite.position = goal
			walk.next += 1
		else:
			sprite.position += to_go.normalized() * stride
		if absf(to_go.x) > 1.0:
			sprite.set_facing(to_go.x < 0.0)
		staying[key] = sprite.position


## --- The familiar, on any map (FamiliarKeeper) ---
##
## On a watched map StealthWatch answers for it (the guards have a say); here
## nobody is watching, so it is only calling, steering, the shoulder and letting
## it go.

var familiar_keeper: FamiliarKeeper = null


## Everybody staying falls in again, wherever they stand (The Company Unseen).
func call_in_stayers():
	for group in all_groups():
		for key in staying.keys():
			var sprite = group.own_sprite_for(key)
			if sprite != null and group.stayers.has(sprite):
				staying.erase(key)
				_left_behind.erase(key)
				group.rejoin(sprite)


## The animal a familiar takes here: the stealth setup's, or the map setup's, or
## the rat.
func familiar_form() -> FamiliarForm:
	if stealth != null and stealth.setup != null and stealth.setup.familiar_form != null:
		return stealth.setup.familiar_form
	var setup := _map_setup()
	if setup != null and setup.familiar_form != null:
		return setup.familiar_form
	return load(FamiliarKeeper.DEFAULT_FORM)


## The spell that calls a familiar and who would cast it, or {}.
func familiar_spell() -> Dictionary:
	if stealth != null:
		return stealth.familiar_spell()
	var walking := Campaign.living_party().filter(func(key): return party != null and party.sprite_for(key) != null)
	return FamiliarKeeper.spell_among(walking)


## Why a familiar could not be called right now, or "".
func familiar_refusal() -> String:
	if stealth != null:
		return stealth.familiar_refusal()
	if familiar_keeper == null or familiar_keeper.familiar != null:
		return "The familiar is out already"
	var spell := familiar_spell()
	if spell.is_empty():
		return "Nobody here knows a spell to call a familiar"
	if is_holding():
		return "Not now"
	return FamiliarKeeper.cannot_pay(spell.caster, SkillDatabase.skills[spell.skill])


## Calls the familiar. False, and nothing spent, when it can't be. On a joiner
## the host's map calls it (Net.do_on_host).
func summon_familiar() -> bool:
	if stealth != null:
		return stealth.summon_familiar()
	if familiar_refusal() != "":
		return false
	if Net.follows():
		Net.do_on_host("summon_familiar", [])
		return true
	var spell := familiar_spell()
	var skill: SkillDefinition = SkillDatabase.skills[spell.skill]
	var paid := FamiliarKeeper.pay(spell.caster, skill)
	if paid.is_empty():
		return false
	familiar_keeper.summon(spell.caster, familiar_form())
	log_message("[color=yellow]%s[/color] casts %s%s: a %s answers, and she sees through its eyes.\n" % [
		Campaign.display_name_of(spell.caster), skill.name, FamiliarKeeper.paid_words(paid), familiar_keeper.familiar.form.name.to_lower()])
	return true


## Lets the familiar go - on a joiner, the host's (Net.do_on_host).
func dismiss_familiar():
	if stealth != null:
		stealth.dismiss_familiar()
	elif Net.follows():
		Net.do_on_host("dismiss_familiar", [])
	elif familiar_keeper != null:
		familiar_keeper.dismiss()


## Whether the player is steering the familiar now.
func controlling_familiar() -> bool:
	return familiar_keeper != null and familiar_keeper.controlling_it()


## --- Flying and blinking ---

var _flying_left := 0.0
## Whether the time is up but they are still over something they cannot stand on.
var _landing := false


## --- Shrink, on a map ---
##
## For so many seconds the party goes through small gaps (OutsideMoves Use.SHRINK). Drawn smaller meanwhile. With its time up in the middle
## of a grate, it waits until they are out of it.
const SHRUNK_SCALE := 0.65

var grove_signature := []
var grove_small := []
var grove_walls := {}
var _shrunk_left := 0.0


func shrink_party(seconds: float):
	Net.shrink_there(seconds)
	var was := shrunk()
	_shrunk_left = seconds
	if shrunk() != was:
		_draw_the_party_shrunk(shrunk())


func shrunk() -> bool:
	return grove_small.has(Campaign.lead_here())


func _draw_the_party_shrunk(on: bool):
	if party == null:
		return
	for key in Campaign.party_order:
		var figure = party.sprite_for(key)
		if figure == null:
			continue
		var chosen := on and (grove_small.has(key))
		if chosen and not figure.has_meta("scale_when_full"):
			figure.set_meta("scale_when_full", figure.scale)
			figure.scale *= SHRUNK_SCALE
		elif not chosen and figure.has_meta("scale_when_full"):
			figure.scale = figure.get_meta("scale_when_full")
			figure.remove_meta("scale_when_full")


func _shrink_on(delta: float):
	if _shrunk_left <= 0.0:
		return
	var left: float = _shrunk_left - delta
	if left <= 0.0:
		var leader = party.sprite_for(Campaign.leader()) if party != null else null
		if leader != null and _tile_map != null and _small_gaps.has(_tile_map.local_to_map(_tile_map.to_local(leader.global_position))):
			return
		shrink_party(0.0)
		return
	_shrunk_left = left


## The party flies for `seconds` more, by its record's count (Fly - OutsideMoves; GroveMap.in_step): over whatever stops only
## walkers - a barrel, a cart - and down once the time is up and they are over
## somewhere they can stand.
func fly_for(seconds: float):
	var up_until_now := flying()
	_flying_left = seconds
	if seconds > 0.0:
		_landing = false
		return
	if not up_until_now:
		return
	# Down only onto open ground - judged as a walker.
	if _up_over_something():
		if not _landing:
			log_message("The party will come down once over open ground.\n")
		_landing = true
		return
	_landing = false
	log_message("The party comes down.\n")


func flying() -> bool:
	return _flying_left > 0.0 or _landing


## Whether any player's group is over what a flier crosses and nobody can stand on: not raised ground, a gap for the small, nor ground
## given over to walking.
func _up_over_something() -> bool:
	for group in all_groups():
		if group.leader == null:
			continue
		var tile := _tile_of(group.leader.global_position)
		if _blocking.has(tile) and not _blocking_fliers.has(tile) and not _climbable.has(tile) and not _small_gaps.has(tile) and not tile_opened(tile):
			return true
	return false


## The leader steps up to `tiles` the way they are going - over anything, onto
## the furthest open ground (Blink - OutsideMoves), the party with them. False
## when there is nowhere to land.
func blink(tiles: int) -> bool:
	if party == null or party.leader == null:
		return false
	var way: Vector2 = party.held_direction()
	if way == Vector2.ZERO:
		way = Vector2.LEFT if party.facing_left() else Vector2.RIGHT
	var from := party_position()
	for step in range(tiles, 0, -1):
		var there := from + way.normalized() * Grid.tiles(step)
		if is_walkable(there):
			var through := party
			through.teleport(there)
			_on_party_moved(there)
			# Another machine's player's: there too (Net).
			if through.puppet:
				Net.set_down(through.player, there)
			return true
	return false


## --- Magical traps (MagicTrap) ---
##
## Somebody of the party stepping onto an armed one sets it off: the casting can
## be answered - a Counter Trap move (InstaHack) and a quick time event - or the
## laser fires (MagicTrap's own words say what it does).

var _traps: Array = []
## The trap going off now, while its quick time event plays.
var springing: MagicTrap = null


func _watch_traps():
	if springing != null or party == null or _tile_map == null:
		return
	for trap in _traps:
		if not is_instance_valid(trap) or not trap.armed:
			continue
		var at := _tile_map.local_to_map(_tile_map.to_local(trap.global_position))
		for member in Campaign.living_party():
			var sprite = party.sprite_for(member)
			if sprite != null and _tile_map.local_to_map(_tile_map.to_local(sprite.global_position)) == at:
				spring_trap(trap, member)
				return


## On a joiner: a trap the host's map has sprung - its flag set - unarmed here.
func _traps_gone_dark():
	for trap in _traps:
		if is_instance_valid(trap) and trap.armed and Campaign.flag(trap.flag_for(map_path())):
			trap.armed = false
			trap.queue_redraw()


## On a joiner: a wall or a door the host's map has seen come down since this one came up - its flag set - down here too.
func _broken_there():
	for wall in _walls:
		if is_instance_valid(wall) and not wall.broken and Campaign.flag(wall.flag_for(map_path())):
			wall.broken = true
			_wall_is_down(wall)
	for thing in _stands_on:
		if thing is StealthDoor and is_instance_valid(thing) and not thing.broken and Campaign.flag(thing.broken_flag_for(map_path())):
			thing.broken = true
			_door_is_down(thing)


## --- The things of a map nobody watches, over a network ---
##
## Doors, lamps and what lies about are the scene's own, not Campaign's. A watched map's watch tells the joiner how they stand
## (StealthWatch.net_state); on any other the host says so itself (Net._say_how_it_stands), or a door opened on one machine stayed
## shut on the other.


func things_state() -> Dictionary:
	var state := {}
	for thing in _interactables:
		if not is_instance_valid(thing):
			continue
		if thing is StealthDoor:
			state[String(get_path_to(thing))] = thing.is_open
		elif thing is Lamp:
			state[String(get_path_to(thing))] = thing.lit
		elif thing is StealthPickup:
			state[String(get_path_to(thing))] = thing.taken
	return {"map": map_path(), "things": state} if not state.is_empty() else {}


func apply_things_state(said: Dictionary):
	var state = said.get("things")
	if stealth != null or said.get("map") != map_path() or not state is Dictionary:
		return
	for thing in _interactables:
		if not is_instance_valid(thing):
			continue
		var how = state.get(String(get_path_to(thing)))
		if typeof(how) != TYPE_BOOL:
			continue
		if thing is StealthDoor and thing.is_open != how:
			thing.set_open(how)
			if _tile_map != null:
				set_tile_shut(_tile_map.local_to_map(_tile_map.to_local(thing.global_position)), not thing.passable())
		elif thing is Lamp and thing.lit != how:
			thing.set_lit(how)
		elif thing is StealthPickup and how and not thing.taken:
			thing.mark_taken()


## Who of the party could answer a trap going off, and with what - {"key",
## "move"} - or {}: somebody walking here with a Counter Trap move they could
## pay for.
func trap_answer() -> Dictionary:
	for key in Campaign.living_party():
		if party != null and party.sprite_for(key) == null:
			continue
		for move in OutsideMoves.moves_of(key):
			var skill: SkillDefinition = SkillDatabase.skills[move]
			if OutsideMoves.use_of(skill) == OutsideMoves.Use.COUNTER_TRAP and OutsideMoves.cannot_pay(key, skill) == "":
				return {"key": key, "move": move}
	return {}


## `who` stepped onto `trap`: answered in time, or the laser.
func spring_trap(trap: MagicTrap, who: String):
	if not trap.armed or springing != null:
		return
	springing = trap
	trap.armed = false
	GameSounds.play_at(&"mechanism_opened", trap.global_position)
	Campaign.set_flag(trap.flag_for(map_path()))
	var answer := trap_answer()
	var hacked := false
	if not answer.is_empty():
		var skill: SkillDefinition = SkillDatabase.skills[answer.move]
		log_message("A glyph flares under [color=yellow]%s[/color] - a laser is being cast! [color=yellow]%s[/color] reaches for %s...\n" % [
			Campaign.display_name_of(who), Campaign.display_name_of(answer.key), skill.name])
		# Played by whoever steers the one answering - over a network, on their
		# own machine (Net.quick_time_by).
		var answering = party.sprite_for(answer.key) if party != null else null
		var about := [answering.global_position] if answering is Node2D else []
		about.append(trap.global_position)
		hacked = await Net.quick_time_by(Coop.controller_of(answer.key), trap.quick_time_event(), about)
		if not is_instance_valid(self):
			return
		if hacked:
			var paid := OutsideMoves.pay(answer.key, skill)
			log_message("[color=yellow]%s[/color] hacks the casting apart%s. The glyph goes dark.\n" % [
				Campaign.display_name_of(answer.key), OutsideMoves.paid_through(paid)])
	if not hacked:
		_laser(trap, who)
	springing = null
	_refresh_party_panel()


## The laser: a share of `who`'s health - never the last point - and, where
## guards watch, the alert up a level and everybody near coming to look.
func _laser(trap: MagicTrap, who: String):
	var most: int = Campaign.party_state.get(who, {}).get("max_hp", 0)
	if most <= 0:
		var definition: CombatantDefinition = CombatantDatabase.combatants.get(who)
		most = definition.hp_at(Campaign.party_level) if definition != null else 1
	var before: int = Campaign.party_state.get(who, {}).get("hp", most)
	Campaign.strain(who, roundi(most * trap.laser_share))
	log_message("A laser lances out of the glyph: [color=red]%s[/color] loses %d health.\n" % [
		Campaign.display_name_of(who), before - Campaign.party_state[who].hp])
	if stealth != null:
		stealth.raise_alert_level()
		stealth.make_noise(trap.global_position, trap.noise_tiles, true)


## --- Breakable walls ---

var _walls: Array = []


## Every breakable wall on the map, standing or not.
func walls() -> Array:
	return _walls


func _collect_walls(map: Node):
	_walls = map.find_children("*", "BreakableWall", true, false)
	for wall in _walls:
		wall.broken = Campaign.flag(wall.flag_for(map_path()))
		if not wall.broken and _tile_map != null:
			var tile := _tile_map.local_to_map(_tile_map.to_local(wall.global_position))
			_stands_on[wall] = tile
			set_tile_shut(tile, true)
			# Not a door: nobody has the key, guards included.
			if Actors._scene == self:
				Actors.refresh_tile(tile)


## The map's doors (StealthDoor): one broken in a fight stays broken (its flag); on a map nobody watches, each shut one shuts its tile
## as it opens - a watched map's StealthWatch keeps its own doors.
func _collect_doors(map: Node):
	for door in map.find_children("*", "StealthDoor", true, false):
		_stands_on[door] = _tile_map.local_to_map(_tile_map.to_local(door.global_position)) if _tile_map != null else Vector2i.ZERO
		door.broken = Campaign.flag(door.broken_flag_for(map_path()))
		if stealth == null and _tile_map != null:
			var tile := _tile_map.local_to_map(_tile_map.to_local(door.global_position))
			set_tile_shut(tile, not door.passable())


## The standing wall nearest the leader within `reach` tiles (the fight's count),
## or null.
func wall_in_reach(reach: int) -> BreakableWall:
	if _tile_map == null or party == null:
		return null
	var from := _tile_map.local_to_map(_tile_map.to_local(party_position()))
	var best: BreakableWall = null
	var best_gap := 1 << 30
	for wall in _walls:
		if not is_instance_valid(wall) or wall.broken:
			continue
		var at := _tile_map.local_to_map(_tile_map.to_local(wall.global_position))
		var gap := absi(at.x - from.x) + absi(at.y - from.y)
		if gap <= maxi(reach, 1) and gap < best_gap:
			best = wall
			best_gap = gap
	return best


## Knocks `wall` down for good: walked and seen through, kept in the flags, and
## heard far and wide on a watched map.
func break_wall(wall: BreakableWall):
	if wall == null or wall.broken:
		return
	wall.broken = true
	Campaign.set_flag(wall.flag_for(map_path()))
	_wall_is_down(wall)
	if stealth != null:
		stealth.make_noise(wall.global_position, WALL_NOISE_TILES, true)


## What a wall come down changes on the map, whoever brought it down: a way through, walked and seen.
func _wall_is_down(wall: BreakableWall):
	if _tile_map == null:
		return
	var tile := _tile_map.local_to_map(_tile_map.to_local(wall.global_position))
	_wall_comes_down(wall)
	set_tile_shut(tile, false)
	# A way through now, for whoever walks a route - guards and conversations.
	Actors.refresh_tile(tile)
	if stealth != null:
		stealth.wall_broken(tile)


## Brings `door` down for good (a MapChange's Breaks): open from now on, kept in its flag as one broken in a fight is.
func break_door(door: StealthDoor):
	if door == null or door.broken or _tile_map == null:
		return
	door.broken = true
	Campaign.set_flag(door.broken_flag_for(map_path()))
	_door_is_down(door)


## What a door broken for good changes on the map, whoever broke it.
func _door_is_down(door: StealthDoor):
	if _tile_map == null:
		return
	var tile := _tile_map.local_to_map(_tile_map.to_local(door.global_position))
	if stealth != null and is_instance_valid(stealth):
		stealth._apply_door(door)
	else:
		set_tile_shut(tile, false)
		map_sight().set_shut(tile, false)
	Actors.refresh_tile(tile)
	MapFeel.spawn(_tile_map, &"rubble", _tile_map.map_to_local(tile), {"toward": Vector2.DOWN, "colour": Color("7a5236")})


## --- The ground, changed ---
##
## The story's changes (MapChange), loaded as first wanted rather than preloaded, since MapChange itself names this script.
## Reached by its path, never its class name: a class the editor has not scanned yet (a game run from the Project Manager after a
## pull) is unknown to every script that names it, and to itself, and the script naming it does not compile (tried 2026-12-17).
static var _map_change_script = null
## Those who live here (Routine, Inhabitant): their routines, and the group they are all in (Inhabitant.GROUP).
const RoutineScript := preload("res://exploration/Routine.gd")
const INHABITANTS := &"inhabitants"


static func map_changes():
	if _map_change_script == null:
		_map_change_script = load("res://exploration/MapChange.gd")
	return _map_change_script


## The map's tiles, or what stands on it, have changed while it is played (MapChange; ShiftingRoom): whatever read them reads them
## again - walking and climbing, water and ice, guards' sight and everybody's routes, the light, the depth, the hidden places - and
## whoever stands where they may not any more goes to the nearest tile they may (_off_what_closed). PROPOSAL.

## Where the view is sent to look, and whether the party is held meanwhile (ViewShots).
const ViewShots := preload("res://exploration/ViewShots.gd")
var shots = null
## The tile each wall and door was found on, so one taken off the map no longer shuts it (things_changed).
var _stands_on := {}
## How far round a tile somebody is moved off is searched for one they may stand on, tiles.
const STAND_SEARCH_TILES := 14
## The main TileMap's tiles the story's changes painted as the map was made (MapChange.lay_in), tile -> true: where the party may have
## to start somewhere else (_standing_start).
var _laid_by_changes := {}
## For a suite: how many have been moved off closed ground, and how often the ground has been read again.
var moved_off_closed := 0
var ground_reads := 0


## `tiles` have changed (painted or erased on any of the map's TileMaps). `things`: what stands on the map changed too.
func ground_changed(tiles: Array, things: bool = false):
	if _tile_map == null:
		return
	ground_reads += 1
	_call_checked_ms = -1000000
	_build_blocking()
	_gather_climbing()
	if things:
		things_changed()
	if elements != null and is_instance_valid(elements):
		elements.look_again()
	var sight := map_sight()
	var grown: bool = sight.region() != _tile_map.get_used_rect()
	if stealth != null and is_instance_valid(stealth):
		stealth.ground_changed(tiles, things or grown)
	elif grown:
		_light_sight = null
	else:
		for tile in tiles:
			sight.retile(tile)
	Actors.reread(tiles)
	if stealth == null or not is_instance_valid(stealth):
		relight_map()
	if depth_view != null and is_instance_valid(depth_view):
		depth_view.build()
	for places in get_tree().get_nodes_in_group(HiddenPlaces.GROUP):
		if is_instance_valid(places) and is_ancestor_of(places):
			places.ground_changed()
	_off_what_closed()


## What stands on the map has changed (a MapChange brought something or took it away): what the map gathered once is gathered again -
## Interactables, breakable walls, doors, traps, grates, the lights that keep the clock - and a wall or a door taken off it shuts nothing.
func things_changed():
	var map = get_node_or_null(MAP_NODE)
	if map == null or _tile_map == null:
		return
	for thing in _stands_on.keys():
		if is_instance_valid(thing) and thing.is_inside_tree():
			continue
		var tile: Vector2i = _stands_on[thing]
		_stands_on.erase(thing)
		set_tile_shut(tile, false)
		map_sight().set_shut(tile, false)
		Actors.refresh_tile(tile)
	_interactables = []
	_collect_interactables(map)
	_collect_walls(map)
	_collect_doors(map)
	var traps: Array = map.find_children("*", "MagicTrap", true, false)
	for trap in traps:
		if not _traps.has(trap):
			trap.armed = not Campaign.flag(trap.flag_for(map_path()))
	_traps = traps
	_placed_gaps = {}
	for gap in map.find_children("*", "SmallGap", true, false):
		_placed_gaps[_tile_map.local_to_map(_tile_map.to_local(gap.global_position))] = true
	for tile in _placed_gaps:
		_small_gaps[tile] = true
	_clock_lights_found = false
	_clock_lights_were = ""


## Whether a door stands on `tile`: Actors leaves its way through as it was, since guards have the keys (Actors.reread).
func door_on(tile: Vector2i) -> bool:
	for thing in _stands_on:
		if thing is StealthDoor and is_instance_valid(thing) and thing.is_inside_tree() and _stands_on[thing] == tile:
			return true
	return false


## Whether somebody may stand at `point` (in the world) on the ground as it is now.
func _may_stand_at(point: Vector2) -> bool:
	return is_walkable(_tile_map.to_local(point))


## The middle of the tile nearest `point` that somebody may stand on, ring by ring out to STAND_SEARCH_TILES; INF with none.
func nearest_standing(point: Vector2) -> Vector2:
	var from := _tile_of(point)
	for ring in range(0, STAND_SEARCH_TILES + 1):
		var best := Vector2.INF
		for dx in range(-ring, ring + 1):
			for dy in range(-ring, ring + 1):
				if maxi(absi(dx), absi(dy)) != ring:
					continue
				var middle := _middle_of(from + Vector2i(dx, dy))
				if _may_stand_at(middle) and (best == Vector2.INF or middle.distance_to(point) < best.distance_to(point)):
					best = middle
		if best != Vector2.INF:
			return best
	return Vector2.INF


## Whoever stands where the ground no longer lets them - the party, whoever stays behind, a guard - goes to the nearest tile they may stand
## on, and every guard on his way somewhere finds his way again, round whatever stands in it now.
func _off_what_closed():
	for group in all_groups():
		if group.leader != null:
			var at: Vector2 = group.to_global(group.position_of_leader())
			if not _may_stand_at(at):
				var to := nearest_standing(at)
				if to != Vector2.INF:
					group.teleport(group.to_local(to))
					moved_off_closed += 1
		for sprite in group.stayers:
			if not is_instance_valid(sprite) or _may_stand_at(sprite.global_position):
				continue
			var to := nearest_standing(sprite.global_position)
			if to == Vector2.INF:
				continue
			sprite.global_position = to
			moved_off_closed += 1
			var key: String = sprite.get_meta("combatant_key", "")
			if staying.has(key):
				staying[key] = group.to_local(to)
	if stealth != null and is_instance_valid(stealth):
		for guard in stealth.guards:
			if not is_instance_valid(guard) or guard.knocked_out:
				continue
			if not _may_stand_at(guard.global_position):
				var to := nearest_standing(guard.global_position)
				if to != Vector2.INF:
					guard.global_position = to
					moved_off_closed += 1
			guard.reroute()
	# Those who live here (Inhabitant), going about their routines.
	for someone in get_tree().get_nodes_in_group(INHABITANTS):
		if not is_instance_valid(someone) or not is_ancestor_of(someone):
			continue
		if not _may_stand_at(someone.global_position):
			var to := nearest_standing(someone.global_position)
			if to != Vector2.INF:
				someone.global_position = to
				moved_off_closed += 1
		someone.reroute()


## --- Things that break, on a map ---
##
## Enfina smashes a barrel or a crate on a map - whatever the TileSet gives Health (Combat "Things that break") - with any move she
## uses at it out here (OutsideMoves.smashes_things), as she brings a Cracked Wall down: floor from then on, kept in the flags, and
## heard on a watched map. Wearing something down by its Health is a fight's rule; out here it is hers alone, at once. Somebody of
## the party who sees weak points marks what breaks near them (_WeakMarks). PROPOSAL.

const BROKEN_THING_FLAG := "broken_thing:%s:%d,%d"
const THING_NOISE_TILES := 6.0
## How near the party what breaks is marked, for somebody who sees weak points.
const WEAK_POINTS_TILES := 6


## The tiles of `tiles` with something on them that breaks.
func things_on(tiles: Array) -> Array:
	if _tile_map == null:
		return []
	return tiles.filter(func(tile): return Combat.health_on(_tile_map, tile) > 0)


## Smashes what stands on `tile`: floor now, for good, and heard.
func break_thing(tile: Vector2i):
	if _tile_map == null or Combat.health_on(_tile_map, tile) <= 0:
		return
	var ground := Combat.floor_around(_tile_map, tile)
	if ground.is_empty():
		return
	_tile_map.set_cell(0, tile, ground.source, ground.atlas, ground.alternative)
	Campaign.set_flag(BROKEN_THING_FLAG % [map_path(), tile.x, tile.y])
	_strewn_is_destroyed(tile)
	_build_blocking()
	map_sight().retile(tile)
	Actors.refresh_tile(tile)
	if depth_view != null and is_instance_valid(depth_view):
		depth_view.build()
	relight_map()
	var at := _tile_map.to_global(_tile_map.map_to_local(tile))
	var way: Vector2 = at - party_position()
	way = way.normalized() if way.length() > 1.0 else Vector2.RIGHT
	MapFeel.spawn(_tile_map, &"rubble", _tile_map.map_to_local(tile), {"toward": way, "colour": Color("7a5236")})
	MapFeel.sound(&"thing_breaks", -3.0, 1.0, at)
	MapLife.blast_at(get_tree(), at, 1.2)
	Rumble.tap(0.5, 0.15)
	if stealth != null:
		stealth.make_noise(at, THING_NOISE_TILES, true)


## A sluice whose flag has changed: its water goes, or comes back - but not onto somebody of the party standing in it, who has to get out
## first (Sluice._process asks again). Guards and Actors walk the new ground too. With somebody to see it, it goes down and comes back
## over a few seconds (SluiceWater): going, what was too deep is given over tile by tile as the water leaves it; coming, it is water
## once it is full, and meanwhile nobody walks in. What it was before is left to finish first.
func turn_sluice(sluice: Sluice):
	if sluices != null:
		sluices.turn(sluice)


## The map's sluices: their water going and coming, and all that comes of it (SluiceKeeper).
const SluiceKeeper := preload("res://exploration/SluiceKeeper.gd")
var sluices: Node = null


## What was smashed on this map before, smashed again as it loads: before its walls are read.
func _apply_broken_things():
	if _tile_map == null:
		return
	for tile in _tile_map.get_used_cells(0):
		if Combat.health_on(_tile_map, tile) > 0 and Campaign.flag(BROKEN_THING_FLAG % [map_path(), tile.x, tile.y]):
			var ground := Combat.floor_around(_tile_map, tile)
			if not ground.is_empty():
				_tile_map.set_cell(0, tile, ground.source, ground.atlas, ground.alternative)


## Whether somebody in the party sees weak points (Enfina's passive), at their level.
func party_sees_weak_points() -> bool:
	for member in Campaign.party_members():
		var key: String = member.get("key", "") if member is Dictionary else str(member)
		var definition: CombatantDefinition = CombatantDatabase.combatants.get(key)
		if definition == null:
			continue
		for passive in definition.passives:
			if passive != null and passive.sees_weak_points and Campaign.party_level >= passive.required_level:
				return true
	return false


## What breaks near the party, marked for somebody who sees weak points: an outline over it.
class _WeakMarks extends Node2D:
	var scene = null
	var _wait := 0.0

	func _process(delta: float):
		_wait -= delta
		if _wait <= 0.0:
			_wait = 0.25
			queue_redraw()

	func _draw():
		if scene == null or not is_instance_valid(scene) or scene._tile_map == null or not scene.party_sees_weak_points():
			return
		var tile_map: TileMap = scene._tile_map
		var near: Vector2i = tile_map.local_to_map(tile_map.to_local(scene.party_position()))
		var reach: int = ExplorationScene.WEAK_POINTS_TILES
		var size := Vector2(Grid.TILE_SIZE, Grid.TILE_SIZE)
		for dx in range(-reach, reach + 1):
			for dy in range(-reach, reach + 1):
				var tile := near + Vector2i(dx, dy)
				if Combat.health_on(tile_map, tile) <= 0:
					continue
				var centre: Vector2 = to_local(tile_map.to_global(tile_map.map_to_local(tile)))
				draw_rect(Rect2(centre - size / 2.0, size), Color(1.0, 0.88, 0.55, 0.75), false, 6.0)


## A wall broken, seen (the proposals of 2026-11-16, section 3): rubble thrown the way of the blow - away from whoever broke it -
## dust hanging where it stood, the view kicked that way and shaken, and it is heard. Only to look at. PROPOSAL.
const WALL_SHAKE := 10.0
const WALL_KICK := 14.0


func _wall_comes_down(wall: BreakableWall):
	var way: Vector2 = wall.global_position - party_position()
	way = way.normalized() if way.length() > 1.0 else Vector2.RIGHT
	MapFeel.spawn(wall.get_parent(), &"rubble", wall.position, {"toward": way, "colour": BreakableWall.STONE})
	MapFeel.spawn(wall.get_parent(), &"hang", wall.position, {"colour": BreakableWall.STONE.lightened(0.2)})
	MapFeel.sound(&"wall_breaks", -3.0, 1.0, wall.global_position)
	MapLife.blast_at(get_tree(), wall.global_position, 1.5)
	Rumble.roll(0.7, 0.6)
	if camera != null and camera.has_method("shake"):
		camera.shake(WALL_SHAKE)
		camera.kick(way, WALL_KICK)


## How far a wall coming down is heard - a PROPOSAL test value.
const WALL_NOISE_TILES := 8.0


## --- Opening a fight with a blow ---
##
## An attacking move used on a map within reach of a placed fight (an
## EncounterInteractable still standing) starts that fight with it: the blow
## lands before anybody moves, wherever the fight puts them (Combat "An ambush's
## opening blow", "anywhere"), and nothing is said first (the designer,
## 2026-10-31: start a combat by hitting someone).


## Off in tests, which want to see the fight set up without the scene changing
## under them (as StealthWatch.leave_for_battle).
var leave_for_battle := true
## The move being aimed (MapAim), or null.
var map_aim: MapAim = null


## `key` takes up `move` to aim it. True: nothing is spent until it goes.
func take_aim(key: String, move: String) -> bool:
	put_aim_away()
	map_aim = MapAim.new()
	map_aim.scene = self
	map_aim.key = key
	map_aim.move = move
	add_child(map_aim)
	return true


func put_aim_away():
	if map_aim != null and is_instance_valid(map_aim):
		map_aim.queue_free()
	map_aim = null


## What says whether a tile stops sight, here.
func map_sight() -> StealthSight:
	if stealth != null and is_instance_valid(stealth) and stealth.sight != null:
		return stealth.sight
	if _light_sight == null:
		_light_sight = StealthSight.new(_tile_map)
	return _light_sight


## Every placed fight still to be had on this map.
func placed_fights() -> Array:
	return _interactables.filter(func(spot): return spot is EncounterInteractable and is_instance_valid(spot) \
		and spot.encounter != null and spot.visible and spot.is_available() and _may_strike(spot))


## Whether a move from the map may start `spot`'s fight: an Inhabitant may be kept from it while not hostile (Struck Starts Fight).
func _may_strike(spot: EncounterInteractable) -> bool:
	return not spot.has_method("may_be_struck") or spot.may_be_struck()


## The placed fight whose marker stands on one of `tiles`, or null.
func placed_fight_on(tiles: Array) -> EncounterInteractable:
	if _tile_map == null:
		return null
	for spot in placed_fights():
		if _tile_map.local_to_map(_tile_map.to_local(spot.global_position)) in tiles:
			return spot
	return null


## The standing walls on `tiles`.
func walls_on(tiles: Array) -> Array:
	if _tile_map == null:
		return []
	return _walls.filter(func(wall): return is_instance_valid(wall) and not wall.broken \
		and _tile_map.local_to_map(_tile_map.to_local(wall.global_position)) in tiles)


## Something going off on `tiles`, for a moment: a placeholder with no say in anything.
func show_burst(tiles: Array, colour: Color):
	if _tile_map == null or not LightView.shown():
		return
	var burst := _Burst.new()
	burst.colour = colour
	for tile in tiles:
		burst.spots.append(_tile_map.to_global(_tile_map.map_to_local(tile)))
	add_child(burst)


class _Burst extends Node2D:
	const SECONDS := 0.4
	var spots: Array = []
	var colour := Color.WHITE
	var _left := SECONDS

	func _ready():
		z_as_relative = false
		z_index = ExplorationParty.PARTY_Z_TOP

	func _process(delta):
		_left -= delta
		queue_redraw()
		if _left <= 0.0:
			queue_free()

	func _draw():
		var size := float(Grid.TILE_SIZE)
		var strength := clampf(_left / SECONDS, 0.0, 1.0)
		for spot in spots:
			var middle := to_local(spot)
			var side := size * (1.0 + 0.2 * (1.0 - strength))
			draw_rect(Rect2(middle - Vector2(side, side) / 2.0, Vector2(side, side)), Color(colour, 0.55 * strength))


## The placed fight nearest the leader within `reach` tiles (the fight's count),
## or null.
func fight_in_reach(reach: int) -> EncounterInteractable:
	if _tile_map == null or party == null:
		return null
	var from := _tile_map.local_to_map(_tile_map.to_local(party_position()))
	var best: EncounterInteractable = null
	var best_gap := 1 << 30
	for spot in _interactables:
		if not (spot is EncounterInteractable) or not is_instance_valid(spot) or spot.encounter == null \
				or not spot.visible or not spot.is_available() or not _may_strike(spot):
			continue
		var at := _tile_map.local_to_map(_tile_map.to_local(spot.global_position))
		var gap := absi(at.x - from.x) + absi(at.y - from.y)
		if gap <= maxi(reach, 1) and gap < best_gap:
			best = spot
			best_gap = gap
	return best


## Starts `spot`'s fight with `key`'s `move` as its opening blow. False, and
## nothing done, when it can't be.
func open_fight_with(spot: EncounterInteractable, key: String, move: String) -> bool:
	if spot == null or spot.encounter == null or not spot.is_available() or is_holding() or SceneTransition.is_changing():
		return false
	var skill: SkillDefinition = SkillDatabase.skills.get(move)
	log_message("[color=yellow]%s[/color] strikes first%s!\n" % [Campaign.display_name_of(key), " with " + skill.name if skill != null else ""])
	Campaign.begin_battle_from_exploration(spot.encounter, map_path(), party_position(), spot.trigger_id)
	# On a copy: the encounter is the map's for every fight after this one.
	var fight: EncounterDefinition = Campaign.current_encounter.duplicate()
	fight.set_meta(&"file", Campaign.fight_file(Campaign.current_encounter))
	for meta in Campaign.current_encounter.get_meta_list():
		fight.set_meta(meta, Campaign.current_encounter.get_meta(meta))
	fight.set_meta("opener", {"key": key, "move": move, "anywhere": true})
	Campaign.current_encounter = fight
	if leave_for_battle:
		SceneTransition.change_scene(battle_scene)
	return true


## The Outside Spell key on a map nobody watches: lets a familiar go while one
## is out; otherwise the one spell to some purpose now cast, or the choice of
## which when there are more. Find Familiar is not among them: it is cast from
## the Spells tab, as the other spells are (the designer, 2026-10-31: "Casting
## the familiar shouldn't have its own key").
func outside_spell():
	if is_instance_valid(spell_choice) or is_holding():
		return
	# Only the caster's player lets it go, in co-op; the other casts their own.
	if familiar_keeper != null and familiar_keeper.familiar != null and familiar_keeper.may_dismiss(Coop.acting):
		dismiss_familiar()
		return
	var ready := OutsideMoves.ready_spells(self)
	if ready.size() == 1:
		OutsideMoves.use(self, ready[0].key, ready[0].move)
		if moves_panel != null:
			moves_panel.refresh()
	elif ready.size() > 1:
		var layer := CanvasLayer.new()
		layer.name = "SpellChoice"
		layer.layer = 60
		layer.process_mode = Node.PROCESS_MODE_ALWAYS
		add_child(layer)
		spell_choice = OutsideSpellChoice.new()
		spell_choice.scene = self
		spell_choice.closed.connect(layer.queue_free)
		layer.add_child(spell_choice)


## --- Stores ---
##
## A store asked for (Campaign.open_store - a StoreInteractable, a conversation)
## goes up once nothing else is going on: a conversation that sends the party
## shopping finishes first.

## The store waiting to be opened, or "".
var _store_due := ""
var _store_layer: CanvasLayer = null
## The store on screen, or null.
var store_screen: StoreScreen = null


func _on_store_requested(store: String):
	# Over a network, one for the other machine's player opens there, on their
	# screen (Net.store_afar).
	var player := Net.player_now()
	if Net.plays_afar(player):
		Net.store_afar(player, store)
		return
	_store_due = store


func _open_store():
	_store_layer = _overlay("Store")
	store_screen = StoreScreen.new()
	store_screen.process_mode = Node.PROCESS_MODE_ALWAYS
	_store_layer.add_child(store_screen)
	store_screen.open_on(_store_due)
	_store_due = ""
	store_screen.closed.connect(_close_store)
	MenuPause.hold(store_screen)


func _close_store():
	MenuPause.release(store_screen)
	_store_layer.queue_free()
	_store_layer = null
	store_screen = null


## The loaded map's MapSetup, if it has one. Searched the whole way down
## rather than only among the map's own children, because a map can be a
## wrapper around an instanced terrain scene - the same reason finding the
## TileMap looks in both places.
func _map_setup() -> MapSetup:
	var map = get_node_or_null(MAP_NODE)
	if map == null:
		return null
	for node in map.find_children("*", "MapSetup", true, false):
		return node
	return null
