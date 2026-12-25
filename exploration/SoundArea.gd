@tool
@icon("res://art/editor_icons/interactable.svg")
extends Node2D
class_name SoundArea
## The sound of a place (the proposals of 2026-11-19, "Sound by place"; the designer: "Do all"). A rectangle of the map, placed on
## its top left tile, Size Tiles across: while the party is in it its Ambience plays quietly, looping, faded in and out (the
## SoundBank's ambience_<kind>, a stand-in meanwhile; or a Sound of its own), and their steps sound of its Surface (step_<surface>).
## Every so often one of its Now And Then sounds is heard from somewhere in it. An Hours under it says when it is heard at all, so the
## same ground can sound one way by day and another by night. How to use one: docs/sound_by_place.md. PROPOSAL.

## Appended only: a scene holds the number.
enum Ambience { NONE, WIND, CITY, DRIPS, DREAM, LEAVES, WATER }
enum Surface { AS_IT_IS, STONE, WOOD, GRASS, EARTH, LEAVES }

const AMBIENCE_SLOTS := ["", "ambience_wind", "ambience_city", "ambience_drips", "ambience_dream", "ambience_leaves", "ambience_water"]
const SURFACE_NAMES := ["", "stone", "wood", "grass", "earth", "leaves"]
## The TileSet's custom data layer that says what a tile is underfoot, by one of SURFACE_NAMES, if the TileSet has one.
const SURFACE_LAYER := "Surface"
const GROUP := &"sound_areas"
## How loud the bed is at full, and how long it takes to come in or go.
const BED_DB := -16.0
const FADE_SECONDS := 1.5
## A Now And Then sound: how loud, how far from who hears it at most, in tiles, and the least and the most seconds between two when
## Seconds Between says nothing.
const NOW_AND_THEN_DB := -12.0
const NOW_AND_THEN_TILES := 9.0
const NOW_AND_THEN_SECONDS := Vector2(12.0, 40.0)

@export var size_tiles: Vector2i = Vector2i(6, 4):
	set(value):
		size_tiles = Vector2i(maxi(value.x, 1), maxi(value.y, 1))
		queue_redraw()
@export var ambience: Ambience = Ambience.NONE:
	set(value):
		ambience = value
		queue_redraw()
## A sound of this place's own, looped in place of the Ambience's.
@export var sound: AudioStream:
	set(value):
		sound = value
		queue_redraw()
## How much louder than the others it is, in decibels; below 0, quieter. For recordings that are not all as loud.
@export_range(-30.0, 20.0, 0.5, "suffix:dB") var louder_db: float = 0.0
## How many tiles outside it it can be heard from, louder the nearer: a stream, a fire, a forge. 0: only inside.
@export_range(0, 30) var heard_from_tiles: int = 0
## Whether it goes on in a fight on this map's own ground, heard from the middle of the view.
@export var in_fights_too: bool = false
@export var surface: Surface = Surface.AS_IT_IS:
	set(value):
		surface = value
		queue_redraw()

@export_group("Now And Then")
## Single sounds, one of which is heard every so often from somewhere in it, while the party is in it: a bird, a branch, a far bell.
@export var now_and_then: Array[AudioStream] = []
## The least and the most seconds between two of them. 0 and 0: the usual, 12 to 40.
@export var seconds_between: Vector2 = Vector2.ZERO

var _player: AudioStreamPlayer = null
var _share := 0.0
## How near who hears it is, eased: 1 inside, falling to 0 Heard From Tiles away.
var _near := 0.0
var _wait := -1.0
var _last_heard := -1
## For a suite: whether the party is in it now, how loud its bed is wanted (0 to 1), and how many Now And Then sounds there have been.
var party_inside := false
var wanted_share := 0.0
var heard_now_and_then := 0


func _ready():
	if not Engine.is_editor_hint():
		add_to_group(GROUP)


## The world rectangle it covers.
func covers_rect() -> Rect2:
	var tile := float(Grid.TILE_SIZE)
	return Rect2(global_position - Vector2.ONE * tile / 2.0, Vector2(size_tiles) * tile)


## What is underfoot at `at` (the world): the surface's name of the first area there that says, else what the tile itself says, else
## "".
static func surface_at(at: Vector2) -> String:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null:
		return ""
	for area in tree.get_nodes_in_group(GROUP):
		if area.surface != Surface.AS_IT_IS and area.is_visible_in_tree() and area.covers_rect().has_point(at):
			return SURFACE_NAMES[area.surface]
	return _surface_of_the_tile(at)


## What the tile at `at` is painted as underfoot: its TileSet's Surface, where the TileSet has such a layer (none has to). "" for
## anything that is not one of SURFACE_NAMES.
static func _surface_of_the_tile(at: Vector2) -> String:
	var view: LightView = LightView.showing
	if view == null or not is_instance_valid(view) or view._tile_map == null or view._tile_map.tile_set == null:
		return ""
	var tile_map: TileMap = view._tile_map
	if tile_map.tile_set.get_custom_data_layer_by_name(SURFACE_LAYER) < 0:
		return ""
	var data := tile_map.get_cell_tile_data(0, tile_map.local_to_map(tile_map.to_local(at)))
	var said: String = str(data.get_custom_data(SURFACE_LAYER)).strip_edges().to_lower() if data != null else ""
	return said if SURFACE_NAMES.has(said) else ""


## Whether there is anything of it to hear, but for the steps on it.
func makes_a_sound() -> bool:
	return ambience != Ambience.NONE or sound != null or not now_and_then.is_empty()


## Where it is heard from: the party on a map, the middle of the view in a fight (with In Fights Too). INF: nobody is there to hear it.
func _who_hears() -> Vector2:
	var up := get_parent()
	while up != null:
		if up.has_method("party_position"):
			return up.party_position()
		up = up.get_parent()
	var camera := get_viewport().get_camera_2d() if in_fights_too else null
	if camera == null or not Depth.same_scene(camera, self):
		return Vector2.INF
	return camera.get_screen_center_position() if DisplayServer.get_name() != "headless" else camera.global_position


func _process(delta: float):
	if Engine.is_editor_hint() or not makes_a_sound():
		return
	var from := _who_hears() if is_visible_in_tree() else Vector2.INF
	var covers := covers_rect()
	party_inside = from != Vector2.INF and covers.has_point(from)
	wanted_share = 1.0 if party_inside else 0.0
	if not party_inside and from != Vector2.INF and heard_from_tiles > 0:
		wanted_share = clampf(1.0 - from.distance_to(from.clamp(covers.position, covers.end)) / Grid.tiles(heard_from_tiles), 0.0, 1.0)
	_keep_the_bed(delta)
	_now_and_then(delta, from)


func _keep_the_bed(delta: float):
	if wanted_share > 0.0:
		# At once as it begins, since its whole bed is fading in then.
		_near = move_toward(_near, wanted_share, delta / FADE_SECONDS) if _share > 0.0 else wanted_share
	_share = move_toward(_share, 1.0 if wanted_share > 0.0 else 0.0, delta / FADE_SECONDS)
	if _share > 0.0 and _player == null and (ambience != Ambience.NONE or sound != null) and DisplayServer.get_name() != "headless":
		_player = AudioStreamPlayer.new()
		_player.bus = &"SFX"
		_player.stream = _bed()
		add_child(_player)
		_player.play()
	if _player != null:
		_player.volume_db = lerpf(-60.0, BED_DB, _share) + louder_db + linear_to_db(maxf(_near, 0.001))
		if _share <= 0.0:
			_player.queue_free()
			_player = null


## The bed of sound, looped: its own, else the designer's from the SoundBank, else a stand-in.
func _bed() -> AudioStream:
	if sound != null:
		return GameSounds.looped(sound)
	var slot: String = AMBIENCE_SLOTS[ambience]
	var stream: AudioStream = GameSounds.stream(StringName(slot))
	return GameSounds.looped(stream if stream != null else PlaceholderSounds.make(slot))


## One of the Now And Then sounds, when it is time for one: never the same twice running, from somewhere in the area not far from who
## hears it, and so from its side of the screen (SoundFollows "Sound with a place").
func _now_and_then(delta: float, from: Vector2):
	if now_and_then.is_empty() or not party_inside:
		return
	if _wait < 0.0:
		_wait = _next_wait()
	_wait -= delta
	if _wait > 0.0:
		return
	_wait = _next_wait()
	var which := randi() % now_and_then.size()
	if which == _last_heard and now_and_then.size() > 1:
		which = (which + 1) % now_and_then.size()
	_last_heard = which
	heard_now_and_then += 1
	if now_and_then[which] == null or DisplayServer.get_name() == "headless":
		return
	GameSounds._start_at(now_and_then[which], _somewhere_near(from), NOW_AND_THEN_DB + louder_db)


func _next_wait() -> float:
	var between := seconds_between if seconds_between.y > 0.0 else NOW_AND_THEN_SECONDS
	return randf_range(minf(between.x, between.y), maxf(between.x, between.y))


## Somewhere in the area, no further than NOW_AND_THEN_TILES from `from`, itself in it.
func _somewhere_near(from: Vector2) -> Vector2:
	var reach := Vector2.ONE * Grid.tiles(NOW_AND_THEN_TILES)
	var within := covers_rect().intersection(Rect2(from - reach, reach * 2.0))
	return within.position + Vector2(randf(), randf()) * within.size


func _draw():
	if not Engine.is_editor_hint():
		return
	var tile := float(Grid.TILE_SIZE)
	var rect := Rect2(-Vector2.ONE * tile / 2.0, Vector2(size_tiles) * tile)
	draw_rect(rect, Color(0.6, 0.4, 0.9, 0.12))
	draw_rect(rect, Color(0.75, 0.55, 1.0, 0.8), false, 3.0)
	var heard: String = sound.resource_path.get_file().get_basename() if sound != null and sound.resource_path != "" else Ambience.keys()[ambience].capitalize()
	draw_string(ThemeDB.fallback_font, rect.position + Vector2(8, 28), "Sound: %s / %s" % [heard,
			Surface.keys()[surface].capitalize()], HORIZONTAL_ALIGNMENT_LEFT, -1, 24, Color(0.85, 0.7, 1.0))
