@tool
@icon("res://art/editor_icons/depth_piece.svg")
extends Node2D
class_name DepthPiece
## A layer over or under the ground (Depth "B. Layers and parallax"; docs/depth_on_maps.md; the designer and their artist,
## 2026-11-13). Placed on a tile; in a terrain scene it shows in the map and in its fights. Only to look at: nothing here says who
## can see, reach or walk where, and headless none of it is drawn (LightView.shown). Every number is a PROPOSAL.
##
## In Front, it is drawn over everybody, Height pixels above the ground it stands over: an arch over a way, a roof over a room, a
## balcony, a tree's crown. Whoever the player can see under it is seen through it, in a round patch about them - the cutaway, as
## for walls - and a Roof fades away whole while one of the party is under it or near it (Depth.ROOF_NEAR_TILES), so a room reads
## as indoors from outside and opens as they walk in (the designer: "roofs that fade when the player walks under and close to
## them... if it would be a good way to show what area is indoors").
##
## Behind, it is drawn under the ground and seen only where no tile is painted, and only through the ground it stands over (its
## Size Tiles are a window): roofs far below, a sky.
##
## Moves: what stands free slides against the ground as the view moves (Depth.piece_offset) - a tree's crown away from the view's
## middle, as the top of something tall does seen from above; what is behind lags after the view. Exactly in place when the view is
## centred on it.
##
## The Picture is the artist's slot. Empty, a placeholder is drawn in code by Kind. Stretched over what it covers, or drawn as
## painted, at its own size and placed by a point marked on it (Picture Fit; "As painted" below; docs/depth_art_spec.md). A Tree has
## three slots of its own instead, in a TreeArt (Tree Art: canopy, trunk and roots; "A tree in parts" below; docs/tree_art_spec.md).

enum Kind { ARCH, ROOF, BALCONY, TREE, BACKDROP, EDGE, CRATE, PILLAR, STATUE, LAMP_POST, RAILING }
enum Layer { IN_FRONT, BEHIND }
## How its Picture is drawn: stretched over what it covers, or at its own size, placed by its Picture Anchor.
enum Fit { STRETCHED, AS_PAINTED }
## What a drawing is of: all of it (a piece that is not a tree, or a tree in the editor or mirrored in water), a tree's crown, its
## trunk or its roots, or the shadow a thing that stands casts from its Picture.
enum Part { MAIN, TRUNK, ROOTS, WHOLE, SHADOW }
## TreeArt, by its path rather than its class name: a game run before the editor has scanned a new class_name (the Project
## Manager's Run, a fresh pull on another machine) would otherwise fail to read this script, and every map with a piece on it.
const TreeArtScript := preload("res://exploration/TreeArt.gd")

## The artist's picture, stretched over what the piece covers (a tree's over its crown), or drawn as painted (Picture Fit). Empty:
## a placeholder, by Kind.
@export var picture: Texture2D = null : set = _set_picture
## What it is. It decides what the placeholder looks like, and two things more: a Roof fades away whole for the party, and a Tree
## stands on its own tile with its crown, Size Tiles big, over the top of its trunk.
@export var kind: Kind = Kind.ARCH : set = _set_kind
## How much ground it stands over, right and down from the tile it is on (a Tree: how big its crown is).
@export var size_tiles: Vector2i = Vector2i.ONE : set = _set_size
## In Front: over everybody. Behind: under the ground, seen where no tile is painted.
@export var layer: Layer = Layer.IN_FRONT : set = _set_layer
## In Front: how many pixels above the ground it is drawn. A wall's top is 192 up (Depth.WALL_LIFT) and raised ground's 96, so
## 192, as it is to begin with, rests it on the walls. A Tree: how tall its trunk is. A piece left at this is not written into
## its scene, so it follows the walls if their height is ever changed again; one given a height of its own keeps it.
@export var height: float = Depth.WALL_LIFT : set = _set_height
## How far it moves against the ground as the view moves, as a share of how far the view's middle is from it. Below 0: as its kind
## does (a Tree 0.12, anything Behind 0.5, the rest stay where they are, since they rest on walls).
@export_range(-1.0, 1.0, 0.01) var moves: float = -1.0
## In Front: whether it is seen through about whoever is under it, and a Roof whether it fades for the party. Off: always whole.
@export var fades: bool = true
## Behind: shown wherever no tile is painted, all round the map and as far as the view goes, with no end to it; Size Tiles are
## not used, and a Picture is repeated. Off: only through the ground it stands over.
@export var everywhere: bool = false : set = _set_everywhere
## A Tree drawn from the artist's pictures, in three parts: the canopy over everybody, the trunk among the figures (sorted by its
## foot, so whoever is in front of it is over it) and the roots on the ground under them. A part left empty in it is drawn by the
## placeholder. Empty: the placeholder tree, with the Picture as its crown if there is one.
@export var tree_art: TreeArtScript = null : set = _set_tree_art
## A Tree: how big all of it is drawn, as a share of its pictures' own size (or of the placeholder's).
@export_range(0.25, 4.0, 0.05, "or_greater") var tree_size: float = 1.0 : set = _set_tree_size
## Drawn mirrored left to right: a Tree all of it, anything else its Picture. One set of pictures makes an orchard or a street
## that is not all alike.
@export var flip: bool = false : set = _set_flip
## How its Picture is drawn, on any kind but a Tree (whose pictures are its Tree Art). Stretched: over what it covers, as pieces
## always were. As Painted: at its own size times Picture Scale, with its Picture Anchor put where the piece stands, so its shape is
## the artist's: a roof's eaves past its walls, a statue's arms past its tile, never squashed to fit.
@export var picture_fit: Fit = Fit.STRETCHED : set = _set_picture_fit
## As Painted: the point of the Picture, in its own pixels from its top-left corner, put where the piece stands. A thing that stands:
## the middle of its foot, where it meets the ground (-1, -1: the picture's bottom middle). Anything else: the point over the middle
## of the ground it covers, Height up (-1, -1: the picture's middle). It turns about this point as it sways.
@export var picture_anchor: Vector2 = Vector2(-1.0, -1.0) : set = _set_picture_anchor
## As Painted: how many pixels of the world each pixel of the Picture is: 1 for one painted at the game's own size (a tile is 256),
## 2 for one painted at half of it, a little more or less to make one piece unlike the next.
@export_range(0.1, 8.0, 0.05, "or_greater") var picture_scale: float = 1.0 : set = _set_picture_scale
## How far it sways with the wind, turning about its Picture Anchor (stretched: about its foot, or for one In Front the middle of its
## top): 0 still, 1 as much as a tree's crown does. A Tree's crown always sways.
@export_range(0.0, 2.0, 0.05) var sways: float = 0.0

## See-through about whoever it covers, faded whole, and - behind the ground - seen only through its own window.
const PIECE_SHADER := """
shader_type canvas_item;
uniform vec3 cuts[24];
uniform vec2 cut_shapes[24];
uniform int cut_count = 0;
uniform float cut_alpha = 0.16;
uniform float cut_soft = 0.3;
uniform float fade = 1.0;
uniform vec4 window = vec4(0.0);
uniform float windowed = 0.0;
// Where the map has a tile, a pixel a tile: a piece behind the ground is kept off them.
uniform sampler2D painted : filter_nearest, repeat_disable;
uniform vec4 painted_rect = vec4(0.0, 0.0, 1.0, 1.0);
uniform float masked = 0.0;
// The far away, hazier: mixed towards `haze`'s colour by its alpha, and a picture softened over `soft` of its own pixels.
uniform vec4 haze = vec4(0.0);
uniform float soft = 0.0;
// A tree's trunk is drawn once, at rest, and bent here as `_bent` says: where its foot and the canopy's hold are in it, how far the
// view leans it, how far the wind has moved its top, and how far that is turned.
uniform float bends = 0.0;
uniform vec2 foot = vec2(0.0);
uniform vec2 held = vec2(0.0);
uniform vec2 lean = vec2(0.0);
uniform vec2 sway = vec2(0.0);
uniform float turn = 0.0;
varying vec2 world;
vec2 turned(vec2 v, float by) {
	return vec2(v.x * cos(by) - v.y * sin(by), v.x * sin(by) + v.y * cos(by));
}
void vertex() {
	if (bends > 0.5 && foot.y > held.y) {
		float t = (foot.y - VERTEX.y) / (foot.y - held.y);
		if (t >= 1.0) {
			VERTEX = held + lean + sway + turned(VERTEX - held, turn);
		} else if (t > 0.0) {
			vec2 axis = mix(foot, held, t);
			VERTEX = axis + lean * t + sway * t * t + turned(VERTEX - axis, turn * t * t);
		}
	}
	world = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy;
}
void fragment() {
	vec4 colour = COLOR;
	if (soft > 0.0) {
		vec2 step_by = TEXTURE_PIXEL_SIZE * soft;
		vec4 about = texture(TEXTURE, UV + vec2(step_by.x, 0.0)) + texture(TEXTURE, UV - vec2(step_by.x, 0.0))
			+ texture(TEXTURE, UV + vec2(0.0, step_by.y)) + texture(TEXTURE, UV - vec2(0.0, step_by.y));
		vec4 own = texture(TEXTURE, UV);
		colour *= (own + about) / 5.0 / max(own, vec4(0.0001));
	}
	colour.rgb = mix(colour.rgb, haze.rgb, haze.a);
	float left = fade;
	for (int i = 0; i < cut_count; i++) {
		float far = length((world - cuts[i].xy + vec2(0.0, cut_shapes[i].x)) / vec2(max(cuts[i].z, 1.0), max(cut_shapes[i].y, 1.0)));
		left = min(left, mix(cut_alpha * fade, fade, smoothstep(1.0 - cut_soft, 1.0, far)));
	}
	if (windowed > 0.5 && (world.x < window.x || world.y < window.y || world.x > window.x + window.z || world.y > window.y + window.w)) {
		left = 0.0;
	}
	if (masked > 0.5) {
		vec2 on_map = (world - painted_rect.xy) / painted_rect.zw;
		if (on_map.x >= 0.0 && on_map.y >= 0.0 && on_map.x < 1.0 && on_map.y < 1.0 && texture(painted, on_map).r > 0.5) {
			left = 0.0;
		}
	}
	colour.a *= left;
	COLOR = colour;
}
"""

## The placeholders' colours.
const ROOF_TILE := Color(0.56, 0.29, 0.22)
const STONE := Color(0.27, 0.28, 0.27)
const WOOD := Color(0.45, 0.31, 0.2)
const BARK := Color(0.31, 0.22, 0.15)
const LEAF := Color(0.16, 0.36, 0.2)
const HAZE := Color(0.33, 0.39, 0.5)
## How big a far roof of the Backdrop's placeholder is, in pixels, and how thick the haze over them.
const FAR_ROOF := Vector2(176.0, 128.0)
const FAR_HAZE := 0.5
## How see-through a piece behind the ground is drawn in the editor, so the map under it can still be worked on.
const EDITOR_BEHIND_ALPHA := 0.5


## The shaders, each made once for every piece: one apiece was built apiece, the first time each tree of a wood was drawn.
static var _shaders := {}


static func _shader_of(code: String) -> Shader:
	if not _shaders.has(code):
		var shader := Shader.new()
		shader.code = code
		_shaders[code] = shader
	return _shaders[code]


## What is drawn of it: a child, so it can move against the ground. A tree has three, one for each Part.
class _Canvas extends Node2D:
	var piece: Node2D = null
	var part := 0

	func _draw():
		if piece != null:
			piece._paint_part(self, part)


var _canvas: _Canvas = null
var _material: ShaderMaterial = null
## How solid it is now, 1 whole and 0 gone, and whether that has been settled once (the first time, at once).
var _fade := 1.0
var _settled := false
var _offset := Vector2.ZERO
var _cuts := PackedVector3Array()
var _shapes := PackedVector2Array()
var _raised := 0.0


func _set_picture(value: Texture2D):
	picture = value
	notify_property_list_changed()
	_again()


func _set_picture_fit(value: Fit):
	picture_fit = value
	notify_property_list_changed()
	_again()


func _set_picture_anchor(value: Vector2):
	picture_anchor = value
	_again()


func _set_picture_scale(value: float):
	picture_scale = maxf(value, 0.01)
	_again()


func _set_kind(value: Kind):
	kind = value
	notify_property_list_changed()
	_again()


func _set_tree_art(value: TreeArtScript):
	if tree_art != null and tree_art.changed.is_connected(_tree_art_changed):
		tree_art.changed.disconnect(_tree_art_changed)
	tree_art = value
	if tree_art != null and not tree_art.changed.is_connected(_tree_art_changed):
		tree_art.changed.connect(_tree_art_changed)
	_tree_art_changed()


func _tree_art_changed():
	notify_property_list_changed()
	if Engine.is_editor_hint() and is_inside_tree():
		update_configuration_warnings()
	_again()


func _set_tree_size(value: float):
	tree_size = maxf(value, 0.05)
	_again()


func _set_flip(value: bool):
	flip = value
	_again()


## In the Inspector, only what does something: a tree's own fields for a Tree, and not what its pictures decide instead (Height,
## by the trunk's; Size Tiles and Picture, by the canopy's); how a Picture is drawn only where there is one to draw, and its anchor
## and scale only drawn as painted. Hidden, they are still kept.
func _validate_property(property: Dictionary):
	var tree := kind == Kind.TREE
	var drawn_whole := _drawn_whole()
	var hidden := false
	match String(property.name):
		"tree_art", "tree_size":
			hidden = not tree
		"flip":
			hidden = not tree and not (drawn_whole and picture != null)
		"picture_fit":
			hidden = not drawn_whole or picture == null
		"picture_anchor", "picture_scale":
			hidden = not drawn_whole or picture == null or picture_fit != Fit.AS_PAINTED
		"sways":
			hidden = not drawn_whole
		"height":
			hidden = tree and tree_art != null and tree_art.trunk != null
		"size_tiles", "picture":
			hidden = tree and tree_art != null and tree_art.canopy != null
	if hidden:
		property.usage &= ~PROPERTY_USAGE_EDITOR


func _get_configuration_warnings() -> PackedStringArray:
	var found := PackedStringArray()
	if tree_art != null:
		if kind != Kind.TREE:
			found.append("Tree Art is only drawn for Kind Tree.")
		found.append_array(tree_art.problems())
	return found


func _set_size(value: Vector2i):
	size_tiles = Vector2i(maxi(value.x, 1), maxi(value.y, 1))
	_again()


func _set_layer(value: Layer):
	layer = value
	notify_property_list_changed()
	_again()


func _set_everywhere(value: bool):
	everywhere = value
	_again()


func _set_height(value: float):
	height = maxf(value, 0.0)
	_again()


func _again():
	_rests = 0.0
	queue_redraw()
	if _canvas != null:
		_canvas.modulate.a = EDITOR_BEHIND_ALPHA if Engine.is_editor_hint() and layer == Layer.BEHIND else 1.0
		_canvas.queue_redraw()
		# A tree's crown, or a picture drawn as painted, is one picture, never repeated: repeating, its smooth edge would take a line
		# from the far side of it.
		var whole_picture := kind == Kind.TREE or as_painted()
		_canvas.texture_repeat = CanvasItem.TEXTURE_REPEAT_DISABLED if whole_picture else CanvasItem.TEXTURE_REPEAT_ENABLED
		_canvas.texture_filter = _filter_for(_canopy_picture() if kind == Kind.TREE else (picture if as_painted() else null))
	if _shadow_canvas != null and is_instance_valid(_shadow_canvas):
		_shadow_canvas.texture_filter = _filter_for(picture)
		_shadow_canvas.queue_redraw()
	for part in [_trunk_canvas, _roots_canvas]:
		if part != null and is_instance_valid(part):
			part.texture_filter = _filter_for(_trunk_picture() if part == _trunk_canvas else _roots_picture())
			part.queue_redraw()


## How a painted part is drawn: smooth, and from smaller copies of itself when the view is out (its import's Mipmaps > Generate
## ticked; without them, smooth alone). The terrain scene's own nearest-pixel drawing made a painted crown crawl as it swayed at
## the zooms a map is seen at. Nothing painted: as its parent is.
static func _filter_for(painted: Texture2D) -> CanvasItem.TextureFilter:
	return CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS if painted != null else CanvasItem.TEXTURE_FILTER_PARENT_NODE


## --- The next steps of depth (the proposals of 2026-11-16, section 4; the designer, 2026-11-17) ---
##
## - **Dappled shade under a tree** (`_Shade`): the crown's shadow on the ground and on whoever stands under it, with gaps of
##   light that drift with the wind. By day and under a clear sky; none at night. Where the sun's shadows lean, it leans.
## - **A crown that sways**: it leans and rocks the way the wind blows, harder in a wind, and in a gale leaves are shaken loose.
## - **The far away, hazier**: a piece Behind is mixed towards a pale haze, more in mist, and its Picture a little softened.
## - **Things at the screen's edge** (Kind Edge): drawn dark and soft at the very front, over the weather, sliding fastest as the
##   view moves (Depth.PIECE_MOVES_EDGE), and faded while one of the party is under it. A slot for the artist: until then, a
##   bough.
## - **More that stands** (Kinds Crate, Pillar, Statue, Lamp Post, Railing): a thing standing on its tile, among the figures -
##   whoever is in front of it is over it, whoever is behind it under it and seen through it. Drawn standing on the south edge of
##   its tile, as wide as its ground and Height tall (left at the walls' 192, its kind's own: STAND_HEIGHTS; a person is about 330). A slot each for the artist: until then, a drawing in
##   code. It stops nobody by itself: that is the tile's to say.
##
## All of it only to look at, and every number a PROPOSAL.

const SHADE_MOST := 0.34
const SHADE_GROWS := 1.25
const SWAY_STILL_TILES := 0.012
const SWAY_TILES := 0.085
const SWAY_TURN := 0.05
const LEAVES_FROM_WIND := 0.6
const LEAVES_EVERY := [0.9, 2.4]
const HAZE_PALE := Color(0.74, 0.8, 0.88)
const HAZE_ALWAYS := 0.14
const HAZE_IN_MIST := 0.5
const HAZE_SOFT := 1.5
const EDGE_DARK := 0.6
const EDGE_FADED := 0.22
const EDGE_SOFT := 2.5
## How tall each kind of thing that stands is drawn, in pixels, while its Height is left at the walls'.
const STAND_HEIGHTS := {Kind.CRATE: 210.0, Kind.PILLAR: 400.0, Kind.STATUE: 340.0, Kind.LAMP_POST: 400.0, Kind.RAILING: 110.0}
const IRON := Color(0.2, 0.2, 0.23)
const PALE_STONE := Color(0.62, 0.62, 0.6)

## Unshaded, so what it multiplies the ground by is its own dark alone. Shaded, the day's tone (LightView's CanvasModulate) went
## into it too and was laid over the ground a second time: a tinted square about the tree at dawn and dusk (the designer, 2026-11-17).
const SHADE_SHADER := """
shader_type canvas_item;
render_mode blend_mul, unshaded;
uniform sampler2D dapple : repeat_enable, filter_linear;
uniform vec2 drift = vec2(0.0);
uniform float strength = 0.3;
void fragment() {
	vec2 from_middle = UV * 2.0 - 1.0;
	float inside = 1.0 - smoothstep(0.55, 1.0, length(from_middle));
	float gaps = texture(dapple, UV * 1.7 + drift).r * 0.6 + texture(dapple, UV * 3.3 - drift * 1.6).r * 0.4;
	float light = smoothstep(0.5, 0.64, gaps);
	float dark = strength * inside * (1.0 - light * 0.85);
	COLOR = vec4(vec3(1.0 - dark), 1.0);
}
"""

static var _dapple: NoiseTexture2D = null

var _shade: ColorRect = null
var _shade_drift := Vector2.ZERO
var _sway := Vector2.ZERO
var _sway_turn := 0.0
var _sway_clock := 0.0
var _next_leaves := 1.5
## A fight's own layer holds what is drawn of a thing that stands, so it sorts with the fighters (`_stand_in_a_fight`).
var _stand_holder: Node2D = null


## Whether it is a thing that stands on its tile among the figures.
func stands() -> bool:
	return STAND_HEIGHTS.has(kind)


## How tall a thing that stands is drawn.
func stand_height() -> float:
	return float(STAND_HEIGHTS.get(kind, height)) if is_equal_approx(height, Depth.WALL_LIFT) else height


## The south edge of the ground a thing that stands is on, in the world: where it sorts from.
func foot_in_world() -> float:
	return global_position.y + ground_rect().end.y


static func _dapple_noise() -> NoiseTexture2D:
	if _dapple == null:
		var noise := FastNoiseLite.new()
		noise.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
		noise.frequency = 0.02
		noise.seed = 4117
		_dapple = NoiseTexture2D.new()
		_dapple.width = 128
		_dapple.height = 128
		_dapple.seamless = true
		_dapple.noise = noise
	return _dapple


func _make_the_shade():
	_shade = ColorRect.new()
	_shade.name = "Shade"
	_shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var material := ShaderMaterial.new()
	material.shader = _shader_of(SHADE_SHADER)
	material.set_shader_parameter("dapple", _dapple_noise())
	_shade.material = material
	_shade.light_mask = 0
	# Before what is drawn of the piece: over the ground and everybody, under the crown.
	add_child(_shade, false, Node.INTERNAL_MODE_FRONT)
	move_child(_shade, 0)


## How dark the dappled shade is now (0: none): by the sun, as the figures' shadows are.
func shade_now() -> float:
	if kind != Kind.TREE or layer != Layer.IN_FRONT or LightView.leaves_out(LightView.Shows.DAPPLES):
		return 0.0
	return SHADE_MOST * clampf(1.0 - LightView.night_now(), 0.0, 1.0) * clampf(CombatantSprite.shadow_strength / 0.35, 0.0, 1.0)


func _keep_the_shade(delta: float):
	if kind != Kind.TREE or layer != Layer.IN_FRONT:
		if _shade != null:
			_shade.visible = false
		return
	if _shade == null:
		_make_the_shade()
	var strength := shade_now()
	_shade.visible = strength > 0.01
	if not _shade.visible:
		return
	var wind := LightView.wind_over()
	_shade_drift += (wind * 0.09 + Vector2(0.004, 0.002)) * delta
	var ground := ground_rect().grow(float(Grid.TILE_SIZE) * 0.15)
	ground.size *= SHADE_GROWS
	ground.position -= ground.size * (1.0 - 1.0 / SHADE_GROWS) * 0.5
	# Where the sun throws it: the way the figures' shadows lean, as far as the crown is high.
	ground.position += Vector2(CombatantSprite.shadow_lean, 0.2) * crown_height() * 0.6 - Vector2(0.0, _raised)
	_shade.position = ground.position
	_shade.size = ground.size
	_shade.material.set_shader_parameter("strength", strength)
	_shade.material.set_shader_parameter("drift", _shade_drift + _sway / float(Grid.TILE_SIZE) * 0.2)


## A tree's crown, leaning and rocking with the wind; and in a gale, leaves shaken loose.
func _sway_the_crown(delta: float):
	if kind != Kind.TREE and (sways <= 0.0 or not _drawn_whole()):
		return
	var wind := LightView.wind_over()
	var strong := wind.length()
	_sway_clock += delta * (0.9 + strong * 2.2)
	var tile := float(Grid.TILE_SIZE)
	var rock := sin(_sway_clock + position.x * 0.01) * 0.6 + sin(_sway_clock * 2.3 + position.y * 0.013) * 0.4
	if kind != Kind.TREE:
		# Anything else that sways only turns, about its pivot (_turn_now): a sign on its hook, a reed on its foot.
		_sway_turn = SWAY_TURN * (0.25 + strong) * rock
		_canvas.queue_redraw()
		return
	var way := wind.normalized() if strong > 0.01 else Vector2.RIGHT
	_sway = way * tile * (SWAY_STILL_TILES * rock + SWAY_TILES * strong * (0.55 + 0.45 * rock))
	_sway_turn = SWAY_TURN * (0.25 + strong) * rock
	# Shaken by a blast beside it, dying away.
	var shake := shaken_now()
	_sway += _shaken_way * tile * SHAKEN_TILES * shake
	_sway_turn += SHAKEN_TURN * shake * (1.0 if _shaken_way.x >= 0.0 else -1.0)
	_move_the_tree()
	if strong >= LEAVES_FROM_WIND:
		_next_leaves -= delta
		if _next_leaves <= 0.0:
			_next_leaves = randf_range(LEAVES_EVERY[0], LEAVES_EVERY[1])
			var crown := drawn_rect().get_center() + _offset
			MapFeel.spawn(self, &"leaf", crown, {"toward": way, "colour": LEAF.lightened(0.15), "z": Depth.PIECE_Z_FRONT + 1})


## How hazy something behind the ground is now, 0 to 1.
func haze_now() -> float:
	if layer != Layer.BEHIND:
		return 0.0
	return clampf(HAZE_ALWAYS + HAZE_IN_MIST * LightView.mist_now(), 0.0, 0.8)


func _keep_the_haze():
	if layer != Layer.BEHIND:
		return
	var lit := LightView.open_sky_colour()
	var haze := haze_now()
	_material.set_shader_parameter("haze", Color(HAZE_PALE.r * lit.r, HAZE_PALE.g * lit.g, HAZE_PALE.b * lit.b, haze))
	_material.set_shader_parameter("soft", HAZE_SOFT if picture != null else 0.0)


## Where a thing that stands is in the draw order: on a map, by its foot; in a fight, what is drawn of it is handed to the
## fighters' own layer, which sorts by where each stands.
func _stand_among_the_figures():
	if not stands():
		return
	var view: DepthView = DepthView.showing
	if view == null or not is_instance_valid(view) or not Depth.same_scene(view, self):
		return
	if view._layer != null:
		_stand_in_a_fight(view._layer)
		return
	z_index = Depth.z_at(foot_in_world() - 1.0, view._top)


func _stand_in_a_fight(among: Node2D):
	if _stand_holder == null or not is_instance_valid(_stand_holder):
		_stand_holder = Node2D.new()
		_stand_holder.name = "Stands_%s" % name
		# At the fighters' own z (CombatantSprite, DepthView's rows): at 0 it was drawn under every one of them, in front or not.
		_stand_holder.z_index = 1
		among.add_child(_stand_holder)
		_canvas.reparent(_stand_holder, false)
	var foot := Vector2(global_position.x, foot_in_world() - 1.0)
	_stand_holder.global_position = foot
	_canvas.position = global_position - foot


func _exit_tree():
	if _stand_holder != null and is_instance_valid(_stand_holder):
		_stand_holder.queue_free()
		_stand_holder = null
	# A tree's parts, and a thing's shadow, held in a fight's layer go with their holders; made again if it comes back.
	for holder in [_trunk_holder, _roots_holder, _shadow_holder]:
		if holder != null and is_instance_valid(holder):
			if _trunk_canvas != null and is_instance_valid(_trunk_canvas) and _trunk_canvas.get_parent() == holder:
				_trunk_canvas = null
			if _roots_canvas != null and is_instance_valid(_roots_canvas) and _roots_canvas.get_parent() == holder:
				_roots_canvas = null
			if _shadow_canvas != null and is_instance_valid(_shadow_canvas) and _shadow_canvas.get_parent() == holder:
				_shadow_canvas = null
			holder.queue_free()
	_trunk_holder = null
	_roots_holder = null
	_shadow_holder = null


func _ready():
	_canvas = _Canvas.new()

	_canvas.name = "Drawn"
	_canvas.piece = self
	# The lamps under a roof do not light its top.
	_canvas.light_mask = 0
	_canvas.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	_material = ShaderMaterial.new()
	_material.shader = _shader_of(PIECE_SHADER)
	_material.set_shader_parameter("cut_alpha", Depth.CUT_ALPHA)
	_material.set_shader_parameter("cut_soft", Depth.CUT_SOFT)
	_canvas.material = _material
	add_child(_canvas, false, Node.INTERNAL_MODE_FRONT)
	_again()
	if Engine.is_editor_hint():
		return
	add_to_group(Depth.PIECES)
	if not LightView.shown():
		visible = false
		set_process(false)
		return
	z_as_relative = false
	z_index = Depth.PIECE_Z_BEHIND if layer == Layer.BEHIND else Depth.PIECE_Z_FRONT
	if kind == Kind.EDGE:
		# The very front: over the weather too.
		z_index = LightView.SKY_Z + 1
		_material.set_shader_parameter("soft", EDGE_SOFT if picture != null else 0.0)
	_keep_the_parts()
	if kind == Kind.TREE:
		_move_the_tree()


## --- A tree in parts ---
##
## The designer and their artist, 2026-12-16 (docs/tree_art_spec.md): a tree's canopy, trunk and roots painted apart (Tree Art),
## each drawn where it belongs. The canopy is the crown it always was: over everybody at Depth.PIECE_Z_FRONT, leaning with the
## view, swaying, seen through about whoever is under it. The trunk is drawn among the figures, sorted by its foot as a thing that
## stands is (on a map by Depth.z_at, in a fight from a holder in the fighters' own layer), so whoever stands in front of its foot
## is over it and whoever is behind it is under it and seen through it (a cutaway of its own). It leans in a straight line from
## its foot to its top as the view moves, bends with the wind from its foot up (by the square of how far up) and turns with the
## canopy towards its top, so the two never come apart: whatever of its picture is above Trunk Top moves with the canopy as one.
## The roots lie on the ground under everybody and never move: on a map at ROOTS_Z, or just over raised ground it stands on; in a
## fight at the ground's own z, or in the fighters' layer just after a raised row's. The placeholder is drawn the same way, so a
## map laid out with it sorts as the artist's tree will. A taller tree leans more (Depth.tree_moves). Only to look at; every
## number a PROPOSAL.
##
## Leaning and swaying are every frame's, and drawing is dear, so neither is drawn again for it (_move_the_tree): the crown's canvas
## is moved and turned, and the trunk, drawn at rest, is bent by its own shader as _bent says. Its reflection in water, and a tree
## that is not in parts, are drawn as they stand.

## How far below the middle of its tile a tree's foot is, in tiles: where its trunk stands, and the line it sorts by.
const FOOT_BELOW_TILES := 0.2
## How many pieces the trunk is cut into between its foot and its top, to bend.
const TRUNK_SLICES := 12
## How far from where it is drawn at rest a trunk may be bent to, in tiles: a landmark at the edge of a view far out.
const TRUNK_LEANS_TILES := 5.0
## The placeholder's trunk: how wide each way at its foot, in tiles, and as a share of that at its top.
const TRUNK_WIDE_TILES := 0.11
const TRUNK_TOP_SHARE := 0.6
## Where the roots lie on a map's floor: under whatever else lies on it (water, traps, what is strewn), over the ground and its shade.
const ROOTS_Z := ExplorationParty.PARTY_Z_BOTTOM - 4

var _trunk_canvas: _Canvas = null
var _roots_canvas: _Canvas = null
var _trunk_material: ShaderMaterial = null
## In a fight, what holds the trunk (and roots on raised ground) in the fighters' layer, sorted with them.
var _trunk_holder: Node2D = null
var _roots_holder: Node2D = null
## Whether its parts are drawn apart now (in the game, a tree in front); otherwise its one canvas draws all of it.
var _apart := false
var _trunk_cuts := PackedVector3Array()


## The pictures a tree is drawn from: the canopy's (Tree Art's, else the Picture), the trunk's and the roots'; null for the
## placeholder's.
func _canopy_picture() -> Texture2D:
	if tree_art != null and tree_art.canopy != null:
		return tree_art.canopy
	return picture


func _trunk_picture() -> Texture2D:
	return tree_art.trunk if tree_art != null else null


func _roots_picture() -> Texture2D:
	return tree_art.roots if tree_art != null else null


## How many pixels of the world one pixel of its pictures is.
func _art_scale() -> float:
	return (tree_art.art_scale if tree_art != null else 1.0) * tree_size


## 1 as painted, -1 mirrored.
func _facing() -> float:
	return -1.0 if flip else 1.0


## The middle of the tile it is on, from the node.
func _tile_middle() -> Vector2:
	return _corner() + Vector2.ONE * float(Grid.TILE_SIZE) * 0.5


## Where a tree's trunk stands, from the node: a little below the middle of its tile, on top of any raised ground there.
func tree_foot() -> Vector2:
	return _tile_middle() + Vector2(0.0, FOOT_BELOW_TILES * float(Grid.TILE_SIZE) - _raised)


## From the trunk's foot to where the canopy is held, as drawn (up is negative): the trunk picture's Trunk Foot to its Trunk Top,
## or the placeholder's Height and the little its foot is below the middle of its tile.
func _trunk_reach() -> Vector2:
	if _trunk_picture() == null:
		return Vector2(0.0, -(height * tree_size + FOOT_BELOW_TILES * float(Grid.TILE_SIZE)))
	var rise := (tree_art.trunk_top_point() - tree_art.trunk_foot_point()) * _art_scale()
	return Vector2(rise.x * _facing(), rise.y)


## Where a tree's canopy is held at rest (no lean, no sway), from the node: the top of its trunk.
func attach_point() -> Vector2:
	return tree_foot() + _trunk_reach()


## How high a tree's crown stands over the middle of its tile: its Height (times Tree Size) for the placeholder, its trunk picture's
## height otherwise. It decides how far the crown leans (Depth.tree_moves) and where its shade falls.
func crown_height() -> float:
	if kind != Kind.TREE:
		return height
	if _trunk_picture() != null:
		return -_trunk_reach().y - FOOT_BELOW_TILES * float(Grid.TILE_SIZE)
	return height * tree_size


## Where a tree's crown is drawn at rest, from the node: the canopy picture about the point held to the trunk's top, or the
## placeholder's (and a Picture's) Size Tiles about it.
func _crown_rest() -> Rect2:
	var held := attach_point()
	if tree_art != null and tree_art.canopy != null:
		var s := _art_scale()
		var size := tree_art.canopy.get_size() * s
		var point := tree_art.canopy_point() * s
		if flip:
			point.x = size.x - point.x
		return Rect2(held - point, size)
	var size := Vector2(size_tiles) * float(Grid.TILE_SIZE) * tree_size
	return Rect2(held - size * 0.5, size)


## Where the roots picture lies, from the node.
func _roots_rest() -> Rect2:
	var s := _art_scale()
	var size := _roots_picture().get_size() * s
	var point := tree_art.roots_point() * s
	if flip:
		point.x = size.x - point.x
	return Rect2(tree_foot() - point, size)


## A point of the trunk picture, in its own pixels, where it is at rest, from the node.
func _trunk_local(pixel: Vector2) -> Vector2:
	var from_foot := (pixel - tree_art.trunk_foot_point()) * _art_scale()
	return tree_foot() + Vector2(from_foot.x * _facing(), from_foot.y)


## Where the trunk is drawn at rest, from the node.
func _trunk_rest() -> Rect2:
	var trunk := _trunk_picture()
	if trunk == null:
		var foot := tree_foot()
		var held := attach_point()
		var wide := float(Grid.TILE_SIZE) * TRUNK_WIDE_TILES * tree_size * 1.25
		return Rect2(foot.x - wide, held.y, wide * 2.0, foot.y - held.y + wide)
	return Rect2(_trunk_local(Vector2.ZERO), Vector2.ZERO).expand(_trunk_local(trunk.get_size()))


## Where the trunk is drawn now, in the world: at rest, and as far as the view's lean and the wind have moved its top.
func trunk_in_world() -> Rect2:
	var rest := _trunk_rest()
	var moved := Rect2(rest.position + _offset + _sway, rest.size)
	return Rect2(global_position + rest.position, rest.size).merge(Rect2(global_position + moved.position, moved.size))


## The line a tree's trunk sorts by among the figures, a y in the world: its foot, on the ground (raised or not).
func trunk_sorts_at() -> float:
	return global_position.y + _tile_middle().y + FOOT_BELOW_TILES * float(Grid.TILE_SIZE)


## Where a point of the trunk `t` of the way up from its foot (0) to its top (1) is drawn now, from where it is at rest: leaning
## with the view in a straight line from the foot, bent with the wind's sway from the foot up, and turned with the crown towards
## its top. At its top and above, it is where the crown has it: the two are one there. PIECE_SHADER's vertex() does the same.
func _bent(point: Vector2, t: float) -> Vector2:
	return _bent_between(point, t, tree_foot(), attach_point())


## The same, with the foot and the canopy's hold told, for many points of one trunk.
func _bent_between(point: Vector2, t: float, foot: Vector2, held: Vector2) -> Vector2:
	if t <= 0.0:
		return point
	if t >= 1.0:
		return held + _offset + _sway + (point - held).rotated(_sway_turn)
	var axis := foot.lerp(held, t)
	return axis + _offset * t + _sway * t * t + (point - axis).rotated(_sway_turn * t * t)


## Where a tree's crown is drawn from, from the node: the point it is held by, leaning with the view and swaying, turned as it
## rocks. Mirrored only as painted: the placeholder's light stays on the side it comes from.
func _crown_from(held: Vector2) -> Transform2D:
	var facing := _facing() if _canopy_picture() != null else 1.0
	return Transform2D(_sway_turn, Vector2(facing, 1.0), 0.0, held + _offset + _sway)


## A tree's crown and trunk put where the view and the wind have them now, with nothing drawn again but one that is not in parts.
func _move_the_tree():
	if not _apart:
		_canvas.queue_redraw()
		return
	var held := attach_point()
	_canvas.transform = _crown_from(held)
	_trunk_material.set_shader_parameter("foot", tree_foot())
	_trunk_material.set_shader_parameter("held", held)
	_trunk_material.set_shader_parameter("lean", _offset)
	_trunk_material.set_shader_parameter("sway", _sway)
	_trunk_material.set_shader_parameter("turn", _sway_turn)


## Whether its trunk and roots are drawn apart from its crown now, and their cutaways (each (x, y, reach) in the world), for a test.
func parts_apart() -> bool:
	return _apart


func trunk_cuts_now() -> PackedVector3Array:
	return _trunk_cuts


## The canvases of its trunk and roots, for a test.
func trunk_part() -> CanvasItem:
	return _trunk_canvas


func roots_part() -> CanvasItem:
	return _roots_canvas


func _make_part(part: int, called: String) -> _Canvas:
	var made := _Canvas.new()
	made.name = called
	made.piece = self
	made.part = part
	made.light_mask = 0
	made.texture_repeat = CanvasItem.TEXTURE_REPEAT_DISABLED
	add_child(made, false, Node.INTERNAL_MODE_FRONT)
	return made


## A tree in front, in the game: its trunk and roots each where it sorts, made the first time.
func _keep_the_parts():
	var apart := kind == Kind.TREE and layer == Layer.IN_FRONT and _canvas != null
	if apart != _apart:
		_apart = apart
		_canvas.transform = Transform2D.IDENTITY
		_canvas.queue_redraw()
	if not apart:
		for part in [_trunk_canvas, _roots_canvas]:
			if part != null and is_instance_valid(part):
				part.visible = false
		return
	if _trunk_canvas == null or not is_instance_valid(_trunk_canvas):
		_trunk_canvas = _make_part(Part.TRUNK, "Trunk")
		_trunk_material = ShaderMaterial.new()
		_trunk_material.shader = _material.shader
		_trunk_material.set_shader_parameter("cut_alpha", Depth.CUT_ALPHA)
		_trunk_material.set_shader_parameter("cut_soft", Depth.CUT_SOFT)
		_trunk_material.set_shader_parameter("bends", 1.0)
		_trunk_canvas.material = _trunk_material
		_again()
	if _roots_canvas == null or not is_instance_valid(_roots_canvas):
		_roots_canvas = _make_part(Part.ROOTS, "Roots")
		_again()
	var tile := float(Grid.TILE_SIZE)
	var middle := global_position + _tile_middle()
	var sorts := trunk_sorts_at()
	var view: DepthView = DepthView.showing
	var here := view != null and is_instance_valid(view) and Depth.same_scene(view, self)
	if here and view._layer != null:
		_trunk_holder = _hold(_trunk_canvas, _trunk_holder, view._layer, Vector2(middle.x, sorts))
	else:
		_trunk_holder = _let_go(_trunk_canvas, _trunk_holder)
		_trunk_canvas.z_as_relative = false
		_trunk_canvas.z_index = Depth.z_at(sorts - 1.0, view._top) if here else Depth.PIECE_Z_FRONT
	_roots_holder = _lay_on_the_ground(_roots_canvas, _roots_holder, middle)
	var shown := is_visible_in_tree()
	_trunk_canvas.visible = shown
	_roots_canvas.visible = shown


## `canvas` lying on the ground about `middle` (in the world, the middle of the tile it lies on), under everybody: on a map's floor
## at ROOTS_Z, over the ground and its shade; on raised ground just over that ground's own row, before whoever stands up there; in a
## fight at the ground's own z, or on raised ground in the fighters' layer just after that row. Its holder, if it needs one.
func _lay_on_the_ground(canvas: _Canvas, holder: Node2D, middle: Vector2) -> Node2D:
	var view: DepthView = DepthView.showing
	var here := view != null and is_instance_valid(view) and Depth.same_scene(view, self)
	var tile := float(Grid.TILE_SIZE)
	if here and view._layer != null and _raised > 0.0:
		return _hold(canvas, holder, view._layer, Vector2(middle.x, middle.y - tile * 0.5 + 1.0))
	holder = _let_go(canvas, holder)
	canvas.z_as_relative = false
	if here and view._layer != null:
		# The ground's own z: over it and its shade, under the fighters and the board's marks.
		canvas.z_index = 0
	else:
		canvas.z_index = Depth.z_at(middle.y - 1.0, view._top) if here and _raised > 0.0 else ROOTS_Z
	return holder


## `canvas` drawn from `among`, the fighters' own layer, sorted there at `at` in the world, and still drawn where the piece is.
func _hold(canvas: _Canvas, holder: Node2D, among: Node2D, at: Vector2) -> Node2D:
	if holder == null or not is_instance_valid(holder):
		holder = Node2D.new()
		holder.name = "%s_%s" % [canvas.name, name]
		# At the fighters' own z: the layer sorts by z before it sorts by where each stands.
		holder.z_index = 1
		among.add_child(holder)
	if canvas.get_parent() != holder:
		if canvas.get_parent() != null:
			canvas.get_parent().remove_child(canvas)
		holder.add_child(canvas)
		canvas.z_as_relative = true
		canvas.z_index = 0
	holder.global_position = at
	canvas.global_position = global_position
	return holder


## `canvas` back under the piece, and `holder` gone.
func _let_go(canvas: _Canvas, holder: Node2D) -> Node2D:
	if canvas.get_parent() != self:
		if canvas.get_parent() != null:
			canvas.get_parent().remove_child(canvas)
		add_child(canvas, false, Node.INTERNAL_MODE_FRONT)
		canvas.position = Vector2.ZERO
	if holder != null and is_instance_valid(holder):
		holder.queue_free()
	return null


func _redraw_the_tree():
	_canvas.queue_redraw()
	if _trunk_canvas != null and is_instance_valid(_trunk_canvas):
		_trunk_canvas.queue_redraw()


## --- As painted ---
##
## The designer's Evergrove pass, 2026-12-17 ("ensure that our artist can take full advantage of the game's depth and perspective
## systems ... identify any unnecessary artistic restrictions"; docs/depth_art_spec.md). A piece's Picture was always stretched over
## what it covers: a roof to its ground, a statue to its tile's width and its kind's height, so nothing could reach past its tiles
## and every picture had to be painted to that box. As Painted (Picture Fit) draws it at its own size times Picture Scale, its
## Picture Anchor put where the piece stands: a thing that stands by the middle of its foot (on top of any raised ground there),
## anything else by the point over the middle of its ground, Height up. Flip mirrors it and Sways turns it in the wind, both about
## that point. Stretched is still what a piece is unless it is told otherwise, so nothing placed before changes. Only to look at;
## every number a PROPOSAL.

## Whether it is one picture drawn over the world, which Picture Fit, Flip and Sways are for: anything In Front but a Tree.
func _drawn_whole() -> bool:
	return kind != Kind.TREE and layer == Layer.IN_FRONT


## Whether its Picture is drawn as painted now.
func as_painted() -> bool:
	return picture != null and picture_fit == Fit.AS_PAINTED and _drawn_whole()


## The Picture Anchor, in the picture's own pixels: as set, or by its kind (the middle of its bottom edge for a thing that stands,
## its middle for anything else).
func anchor_pixel() -> Vector2:
	var size := picture.get_size() if picture != null else Vector2.ZERO
	var by_kind := Vector2(size.x * 0.5, size.y if stands() else size.y * 0.5)
	return Vector2(picture_anchor.x if picture_anchor.x >= 0.0 else by_kind.x, picture_anchor.y if picture_anchor.y >= 0.0 else by_kind.y)


## Where its Picture Anchor goes, from the node: the middle of a thing's foot, on top of any raised ground there; anything else,
## over the middle of the ground it covers, Height up.
func anchor_point() -> Vector2:
	var ground := ground_rect()
	if stands():
		return Vector2(ground.get_center().x, ground.end.y - _raised)
	return ground.get_center() - Vector2(0.0, height + _raised)


## Where a picture drawn as painted lies, from the node: its own size times Picture Scale about its anchor, mirrored with Flip (its
## anchor too, so it stays where it stands).
func painted_rect() -> Rect2:
	var size := picture.get_size() * picture_scale
	var point := anchor_pixel() * picture_scale
	if flip:
		point.x = size.x - point.x
	return Rect2(anchor_point() - point, size)


## The point it turns about as the wind sways it or a blast rocks it, from the node, before the view's lean: its anchor as painted;
## stretched, a thing's foot, or the middle of the top of anything else (where a sign hangs from).
func pivot() -> Vector2:
	if as_painted():
		return anchor_point()
	var over := drawn_rect()
	return Vector2(over.get_center().x, over.end.y if stands() else over.position.y)


## How far it is turned now, in radians: rocked by a blast if it stands, and swayed by the wind if it sways.
func _turn_now() -> float:
	var turn := 0.0
	if stands():
		turn += ROCK_TURN * shaken_now() * (1.0 if _shaken_way.x >= 0.0 else -1.0)
	if sways > 0.0 and _drawn_whole():
		turn += _sway_turn * sways
	return turn


## The tile a tree or a thing that stands stands on: a tree's own; a thing's, where the middle of its foot is.
func standing_tile() -> Vector2i:
	var tile := float(Grid.TILE_SIZE)
	if kind == Kind.TREE:
		return Vector2i((global_position / tile).floor())
	var ground := ground_rect()
	return Vector2i(((global_position + Vector2(ground.get_center().x, ground.end.y - 1.0)) / tile).floor())


## --- Its own shadow ---
##
## A thing that stands with a Picture casts it on the ground as a figure casts its frame (CombatantSprite.shadows_cast_at, the same
## rule for both): along the ground away from each of the nearest lamps, or by the sun's or the moon's lean and length at the hour,
## as soft and as dark as theirs, and stopped at a wall. The picture's own shape from its foot line up (Picture Anchor's height, or
## its bottom edge), mirrored as it is. It lies on the ground the thing stands on, as a tree's roots do (_lay_on_the_ground). A
## placeholder casts none. Only to look at; PROPOSAL.

var _shadow_canvas: _Canvas = null
var _shadow_holder: Node2D = null
var _shadow_material: ShaderMaterial = null
var _shadow_seen := -1
## How many shadows it drew the last time (for a test).
var shadows_drawn := 0


## Whether it casts a shadow of its own.
func casts_its_shadow() -> bool:
	return stands() and layer == Layer.IN_FRONT and picture != null


func _keep_the_shadow():
	if not casts_its_shadow():
		if _shadow_canvas != null and is_instance_valid(_shadow_canvas):
			_shadow_canvas.visible = false
		return
	if _shadow_canvas == null or not is_instance_valid(_shadow_canvas):
		_shadow_canvas = _make_part(Part.SHADOW, "Shadow")
		if CombatantSprite._shadow_shader == null:
			CombatantSprite._shadow_shader = Shader.new()
			CombatantSprite._shadow_shader.code = CombatantSprite.SHADOW_SHADER
		_shadow_material = ShaderMaterial.new()
		_shadow_material.shader = CombatantSprite._shadow_shader
		_shadow_canvas.material = _shadow_material
		_shadow_canvas.texture_filter = _filter_for(picture)
		_shadow_seen = -1
	var ground := ground_rect()
	var middle := global_position + Vector2(ground.get_center().x, ground.end.y - float(Grid.TILE_SIZE) * 0.5)
	_shadow_holder = _lay_on_the_ground(_shadow_canvas, _shadow_holder, middle)
	_shadow_canvas.visible = is_visible_in_tree()
	# The sun moves with the hour; a lamp flickers and is carried about.
	if _shadow_seen != CombatantSprite.shadow_version or not CombatantSprite.light_points.is_empty():
		_shadow_seen = CombatantSprite.shadow_version
		_shadow_canvas.queue_redraw()


## Its picture laid along the ground, once for each light that throws a shadow from it.
func _paint_shadow(canvas: CanvasItem):
	shadows_drawn = 0
	if not casts_its_shadow() or _shadow_material == null:
		return
	var over := drawn_rect()
	# Where its foot is, from the node, and where on the picture that is, as shares of it.
	var foot := Vector2(over.get_center().x, over.end.y)
	var share := Vector2(0.5, 1.0)
	if as_painted():
		foot = anchor_point()
		share = anchor_pixel() / picture.get_size()
	if flip:
		share.x = 1.0 - share.x
	var height_cast := over.size.y * share.y
	var width := over.size.x
	if height_cast <= 1.0 or width <= 1.0:
		return
	var left := 1.0 if flip else 0.0
	var right := 0.0 if flip else 1.0
	_shadow_material.set_shader_parameter("sharp", Vector2.ONE * CombatantSprite.SHADOW_SHARP)
	for cast in CombatantSprite.shadows_cast_at(global_position + foot):
		var way: Vector2 = cast.way
		var across := Vector2(-way.y, way.x * CombatantSprite.FLOOR_SLANT) * (-1.0 if way.y > 0.0 else 1.0)
		# An off-centre foot stays on the ground as the shadow turns, as a figure's does.
		var start := foot + across * width * (0.5 - share.x)
		var whole := height_cast * float(cast.length) * lerpf(1.0, CombatantSprite.FLOOR_SLANT, absf(way.y))
		var length := CombatantSprite.shadow_stopped_at(global_position + start, way, whole)
		if length <= 1.0:
			continue
		var cut := length / whole
		var far_v := lerpf(share.y, 0.0, cut)
		var uvs := PackedVector2Array([Vector2(left, share.y), Vector2(right, share.y), Vector2(right, far_v), Vector2(left, far_v)])
		var c: Color = cast.colour
		_shadow_material.set_shader_parameter("shade_colour", Vector3(c.r, c.g, c.b))
		_shadow_material.set_shader_parameter("soft", Vector2.ONE * CombatantSprite.SHADOW_SOFT * float(cast.get("soft", 1.0)))
		var strength: float = cast.strength
		var near := Color(0.0, 0.0, 0.0, strength)
		var far := Color(cut, 0.0, 0.0, strength * lerpf(1.0, 0.2, cut))
		canvas.draw_polygon(CombatantSprite.cast_corners(start, way, length, width), PackedColorArray([near, near, far, far]), uvs, picture)
		shadows_drawn += 1


## --- Where it is ---

## The north-west corner of the tile it is on, from where the node stands.
func _corner() -> Vector2:
	var tile := float(Grid.TILE_SIZE)
	return Vector2(floorf(position.x / tile), floorf(position.y / tile)) * tile - position


## The ground it stands over, from the node: right and down from its tile, or for a Tree what its crown is over - round its trunk
## for the placeholder, the canopy dropped to the ground (the point it is held by over the middle of its tile) for a picture's.
func ground_rect() -> Rect2:
	var tile := float(Grid.TILE_SIZE)
	var size := Vector2(size_tiles) * tile
	if kind == Kind.TREE:
		if tree_art == null or (tree_art.canopy == null and tree_art.trunk == null):
			size *= tree_size
			return Rect2(_corner() + Vector2(tile, tile) * 0.5 - size * 0.5, size)
		var crown := _crown_rest()
		crown.position.y += _tile_middle().y - attach_point().y
		return crown
	return Rect2(_corner(), size)


## Where it is drawn with the view centred on it, from the node: over its ground, Height higher; behind the ground, its ground and
## as much round it as it can move. A Tree: its crown.
func drawn_rect() -> Rect2:
	if layer == Layer.BEHIND:
		return ground_rect().grow(Depth.BEHIND_MARGIN_TILES * float(Grid.TILE_SIZE))
	if kind == Kind.TREE:
		return _crown_rest()
	if as_painted():
		return painted_rect()
	if stands():
		# Standing on the south edge of its ground, on top of any raised ground there, as wide as that and as tall as it is.
		var on := ground_rect()
		return Rect2(on.position.x, on.end.y - _raised - stand_height(), on.size.x, stand_height())
	var over := ground_rect()
	over.position.y -= height + _raised
	return over


## The ground it stands over, in the world.
func ground_in_world() -> Rect2:
	var ground := ground_rect()
	return Rect2(global_position + ground.position, ground.size)


## Where it is drawn now, in the world: moved as the view has it.
func drawn_in_world() -> Rect2:
	var drawn := drawn_rect()
	return Rect2(global_position + drawn.position + _offset, drawn.size)


## How far it moves against the ground (Depth.piece_moves).
func moves_now() -> float:
	if stands():
		return 0.0
	if kind == Kind.EDGE and moves < 0.0:
		return Depth.PIECE_MOVES_EDGE
	if kind == Kind.TREE and moves < 0.0 and layer == Layer.IN_FRONT:
		# As far as its crown stands high: a taller tree leans more.
		return Depth.tree_moves(crown_height())
	return Depth.piece_moves(moves, layer == Layer.BEHIND, kind == Kind.TREE)


## How far it is drawn off its own place with the view's middle at `view`, in the world.
func offset_for(view: Vector2) -> Vector2:
	if layer == Layer.BEHIND and everywhere:
		# With no end to it, nothing holds it back.
		return (view - global_position) * moves_now()
	var middle := ground_in_world().get_center()
	if kind == Kind.TREE and layer == Layer.IN_FRONT:
		# A tree leans from where it stands: exactly as painted with the view's middle over the middle of its tile.
		middle = global_position + _tile_middle()
	return Depth.piece_offset(moves_now(), layer == Layer.BEHIND, middle, view)


## How far off its place it is drawn now, how solid (1 whole, 0 gone), and the cutaways open in it, each (x, y, reach) in the
## world (for a test).
func offset_now() -> Vector2:
	return _offset


func fade_now() -> float:
	return _fade


func cuts_now() -> PackedVector3Array:
	return _cuts


## --- Every frame, in the game ---

## Kept up every frame while the view shows any of it, and otherwise about every RESTS_SECONDS, so that it is as it should be
## whenever the view comes to it, by walking or at one jump. Every piece used to be kept up and drawn again every frame wherever it
## was: forty trees, one of them in view, took a frame of Evergrove from 1.8 ms to 14.5 (2026-12-25; docs/performance.md).
const RESTS_SECONDS := 0.5
## How far past what is drawn of it the view may come before it is kept up every frame, in tiles: more than it leans, sways and is
## lifted by, and than the view goes in a frame.
const KEPT_ROUND_TILES := 1.5
## Headless there is no view to speak of, and all of them are kept up every frame, unless a suite says otherwise.
static var rests_headless := false
static var _headless := DisplayServer.get_name() == "headless"
## What the view shows, worked out once a frame for all of them.
static var _view := Rect2()
static var _view_frame := -1
static var _view_canvas := RID()
## All of the world that what is drawn of it may lie on, how long it rests yet, and how long it has been since it was kept up.
var _reach := Rect2()
var _rests := 0.0
var _waited := 0.0
## How many times it has been kept up, for a suite.
var kept_up := 0


func _process(delta: float):
	if Engine.is_editor_hint() or _canvas == null:
		return
	_waited += delta
	_rests -= delta
	if _rests > 0.0 and not _in_view():
		return
	_keep_up(_waited)
	_waited = 0.0
	if _rests <= 0.0:
		# Not all of a wood in the same frame.
		_rests = RESTS_SECONDS * randf_range(0.7, 1.3)
		_reach = _reach_now()


## Whether the view shows any of it, or is about to.
func _in_view() -> bool:
	if (_headless and not rests_headless) or (layer == Layer.BEHIND and everywhere):
		return true
	var frame := Engine.get_process_frames()
	if frame != _view_frame or get_canvas() != _view_canvas:
		_view_frame = frame
		_view_canvas = get_canvas()
		var inverse := get_canvas_transform().affine_inverse()
		_view = Rect2(inverse * Vector2.ZERO, inverse.basis_xform(get_viewport_rect().size)).abs()
	return _view.intersects(_reach)


## All of the world that what is drawn of it may lie on: where it is at rest, the shade and the shadow it throws, and where water
## near it would show it turned over.
func _reach_now() -> Rect2:
	var all := ground_rect()
	if layer == Layer.IN_FRONT:
		all = all.merge(drawn_rect())
		if kind == Kind.TREE:
			all = all.merge(_trunk_rest())
			if _roots_picture() != null:
				all = all.merge(_roots_rest())
		if _shade != null and _shade.visible:
			all = all.merge(Rect2(_shade.position, _shade.size))
		if casts_its_shadow():
			all = all.grow(drawn_rect().size.y * maxf(CombatantSprite.SHADOW_FAR, CombatantSprite.SUN_SHADOW_MOST))
		if LightView.showing != null and is_instance_valid(LightView.showing) and not LightView.showing._water_tiles.is_empty():
			var line := mirror_line()
			all = all.merge(Rect2(all.position.x, line, all.size.x, maxf(line - all.position.y, 0.0) * LightView.MIRROR_LENGTH))
	return Rect2(global_position + all.position, all.size).grow(float(Grid.TILE_SIZE) * KEPT_ROUND_TILES)


func _keep_up(delta: float):
	kept_up += 1
	_move_with_the_view()
	_keep_the_parts()
	_darken_with_the_hour()
	_be_seen_through(delta)
	_keep_the_shade(delta)
	_keep_shaking(delta)
	_sway_the_crown(delta)
	_keep_the_haze()
	_stand_among_the_figures()
	_keep_the_shadow()


## --- Shaken by a blast ---
##
## The proposals of 2026-11-17, section 6 ("Trees and things that stand, shaken"): a blast beside it (MapLife.blast_at) shakes a
## tree's crown and knocks a few leaves loose, and rocks a thing that stands about its foot; both settle as the shaking dies away.
## Only to look at. PROPOSAL.
const SHAKEN_SECONDS := 0.9
const SHAKEN_TILES := 0.12
const SHAKEN_TURN := 0.09
const ROCK_TURN := 0.06
const SHAKEN_LEAVES := 3
var _shaken_way := Vector2.ZERO
var _shaken_left := 0.0
## How many times it has been shaken, for a suite.
var shaken := 0


## Shaken by a blast from beside it, `away` the way it was pushed and `strength` 0 to 1 of how hard.
func shake(away: Vector2, strength: float):
	if kind != Kind.TREE and not stands():
		return
	shaken += 1
	_shaken_way = (away.normalized() if away != Vector2.ZERO else Vector2.RIGHT) * clampf(strength, 0.2, 1.0)
	_shaken_left = SHAKEN_SECONDS
	if kind == Kind.TREE and _canvas != null:
		var crown := drawn_rect().get_center() + _offset
		for i in SHAKEN_LEAVES:
			MapFeel.spawn(self, &"leaf", crown + Vector2(randf_range(-1.0, 1.0), randf_range(-0.5, 0.5)) * Grid.tiles(0.45),
				{"toward": _shaken_way, "colour": LEAF.lightened(0.15), "z": Depth.PIECE_Z_FRONT + 1})


## How far through its shaking it is now: a wobble dying away, -1 to 1; 0 at rest.
func shaken_now() -> float:
	if _shaken_left <= 0.0:
		return 0.0
	var t := 1.0 - _shaken_left / SHAKEN_SECONDS
	return sin(t * PI * 6.0) * (1.0 - t) * (1.0 - t) * _shaken_way.length()


func _keep_shaking(delta: float):
	if _shaken_left <= 0.0:
		return
	_shaken_left = maxf(_shaken_left - delta, 0.0)
	# A tree's shaking is in its sway.
	if kind != Kind.TREE:
		_canvas.queue_redraw()


func _move_with_the_view():
	var camera := get_viewport().get_camera_2d()
	var offset := offset_for(camera.get_screen_center_position()) if camera != null else Vector2.ZERO
	# By whole pixels of the screen, as the view itself is (CameraController "On whole pixels"): a piece moved by part of one
	# would blink as the board did.
	offset = CameraController.on_whole_pixels(camera, offset)
	# A tree, or a thing that stands, stands on ground that may itself be raised: it starts on top of that.
	var raised := 0.0
	if (kind == Kind.TREE or stands()) and DepthView.showing != null and is_instance_valid(DepthView.showing):
		raised = DepthView.showing.height_at(standing_tile())
	if layer == Layer.BEHIND:
		_mask_by_the_map()
	var windowed := layer == Layer.BEHIND and not everywhere
	if windowed or _windowed:
		_windowed = windowed
		var seen := ground_in_world()
		_material.set_shader_parameter("windowed", 1.0 if windowed else 0.0)
		_material.set_shader_parameter("window", Vector4(seen.position.x, seen.position.y, seen.size.x, seen.size.y))
	if offset.distance_to(_offset) >= 0.25 or not is_equal_approx(raised, _raised):
		var raised_again := not is_equal_approx(raised, _raised)
		_offset = offset
		_raised = raised
		if kind == Kind.TREE:
			# Its trunk and its roots stand and lie on whatever is there. How far it leans is told with the wind (_move_the_tree).
			if raised_again:
				_redraw_the_tree()
				if _roots_canvas != null and is_instance_valid(_roots_canvas):
					_roots_canvas.queue_redraw()
		else:
			_canvas.position = offset
			if raised_again:
				_canvas.queue_redraw()
				if _shadow_canvas != null and is_instance_valid(_shadow_canvas):
					_shadow_canvas.queue_redraw()
	if layer == Layer.BEHIND and everywhere:
		# Drawn wherever the view is: again whenever the view comes to ground not drawn yet.
		var cells := _cells_in_view()
		if cells != _cells_drawn:
			_cells_drawn = cells
			_canvas.queue_redraw()
	if kind == Kind.ARCH and layer == Layer.IN_FRONT:
		var front := _front_shows()
		if front != _front_shown:
			_front_shown = front
			_canvas.queue_redraw()


## --- Behind the ground ---
##
## A piece behind is seen wherever no tile is painted (the designer, 2026-11-14: "the town below doesnt show all around the map and
## even from the top, if i go high enough on the map, i can still see the end of the background"). It is drawn over the ground's
## shade, not under the tiles, so that it darkens the same inside the map and far outside it, where there is no shade: `painted`,
## a pixel a tile of where the map has a tile, keeps it off them. So it wants to come after the TileMap in the scene, as a node
## added to a terrain does. Everywhere, it has no end: it is drawn over whatever the view shows (_cells_in_view), in cells that
## are the same wherever they are met.

## How many cells round the view an endless piece is drawn at a time, so that it is not drawn again at every step.
const VIEW_STEP_CELLS := 4

var _masked := false
var _windowed := false
var _cells_drawn := Rect2i()
var _front_shown := true


## The map this piece is on: the TileMap beside it in its scene, or the one the depth is drawn for.
func _map_under() -> TileMap:
	var beside = get_parent().get_node_or_null("TileMap") if get_parent() != null else null
	if beside is TileMap:
		return beside
	if DepthView.showing != null and is_instance_valid(DepthView.showing):
		return DepthView.showing._tile_map
	return null


func _mask_by_the_map():
	if _masked:
		return
	var tile_map := _map_under()
	if tile_map == null:
		return
	var region := tile_map.get_used_rect()
	if region.size.x <= 0 or region.size.y <= 0:
		return
	var image := Image.create(region.size.x, region.size.y, false, Image.FORMAT_R8)
	image.fill(Color.BLACK)
	for cell in tile_map.get_used_cells(0):
		image.set_pixelv(cell - region.position, Color.WHITE)
	var tile := float(Grid.TILE_SIZE)
	var corner: Vector2 = tile_map.to_global(tile_map.map_to_local(region.position)) - Vector2(tile, tile) * 0.5
	_material.set_shader_parameter("painted", ImageTexture.create_from_image(image))
	_material.set_shader_parameter("painted_rect", Vector4(corner.x, corner.y, region.size.x * tile, region.size.y * tile))
	_material.set_shader_parameter("masked", 1.0)
	_masked = true
	z_index = Depth.PIECE_Z_BEHIND_MASKED


## Whether it is kept off the map's tiles and drawn over the shade (for a test).
func masked() -> bool:
	return _masked


## How big one cell of an endless piece is: its picture, repeated, or one far roof of the placeholder.
func _cell_size() -> Vector2:
	return picture.get_size() if picture != null else FAR_ROOF


## The cells of an endless piece that the view shows now, and a few round them, from where the piece is drawn.
func _cells_in_view() -> Rect2i:
	var inverse := get_canvas_transform().affine_inverse()
	var view := Rect2(inverse * Vector2.ZERO - global_position - _offset, inverse.basis_xform(get_viewport_rect().size)).abs()
	var cell := _cell_size()
	var step := float(VIEW_STEP_CELLS)
	var first := Vector2i(floori(view.position.x / cell.x / step) - 1, floori(view.position.y / cell.y / step) - 1) * VIEW_STEP_CELLS
	var last := Vector2i(ceili(view.end.x / cell.x / step) + 1, ceili(view.end.y / cell.y / step) + 1) * VIEW_STEP_CELLS
	return Rect2i(first, last - first)


## Whether an arch's front shows: whether what stands to its south is lower than it. Over a way through a wall that runs north
## to south it does not, and only its top is drawn.
func _front_shows() -> bool:
	if Engine.is_editor_hint() or DepthView.showing == null or not is_instance_valid(DepthView.showing):
		return true
	var lifts: Dictionary = DepthView.showing.lifts()
	var first := Vector2i((ground_in_world().position / float(Grid.TILE_SIZE)).round())
	for dx in size_tiles.x:
		if float(lifts.get(first + Vector2i(dx, size_tiles.y), 0.0)) < height:
			return true
	return false


## Darker after dark, as everything is: a roof by the open sky over it, whatever is under it; the rest by the ground they stand
## on. What is behind the ground is far off under the same sky (and, with no map to keep it off, under the ground's own shade).
func _darken_with_the_hour():
	var lit := Color.WHITE
	if layer == Layer.IN_FRONT:
		lit = LightView.open_sky_colour() if kind == Kind.ROOF else LightView.lit_colour_at(global_position)
	elif _masked:
		lit = LightView.open_sky_colour()
	if kind == Kind.EDGE:
		# Nearest of all, against the light: all but a shape.
		lit = LightView.open_sky_colour() * EDGE_DARK
	if stands():
		lit = LightView.lit_colour_at(Vector2(global_position.x, foot_in_world() - float(Grid.TILE_SIZE) * 0.5))
	_canvas.modulate = Color(lit.r, lit.g, lit.b, 1.0)
	# A tree's trunk and roots as its crown: by the ground it stands on.
	for part in [_trunk_canvas, _roots_canvas]:
		if part != null and is_instance_valid(part):
			part.modulate = _canvas.modulate


## The cutaways, and a roof's fading for the party; a tree's trunk has its own.
func _be_seen_through(delta: float):
	_see_through_the_trunk()
	var wanted := 1.0
	var cuts := PackedVector3Array()
	if fades and layer == Layer.IN_FRONT:
		var kept_on := false
		if kind == Kind.ROOF:
			if opens_for_the_party():
				wanted = 0.0
			else:
				# A roof a map's HiddenPlaces keeps on hides what is under it whole, with no cutaway (HiddenPlaces "Rooms").
				var hiding := HiddenPlaces.of(self)
				kept_on = hiding != null and hiding.keeps_roofs_on()
		if kind == Kind.EDGE:
			# Never in the party's way: faded while one of them is under where it is drawn.
			wanted = EDGE_FADED if _the_party_is_under() else 1.0
		elif (wanted > 0.0 or _fade > 0.01) and not kept_on:
			cuts = _who_it_covers()
	_fade = wanted if not _settled else move_toward(_fade, wanted, delta / Depth.PIECE_FADE_SECONDS)
	_settled = true
	_cuts = cuts.duplicate()
	_tell_the_cuts(_material, cuts, _shapes, _fade)


## A tree's trunk, seen through about whoever stands behind its foot: whoever stands in front of it is drawn over it.
func _see_through_the_trunk():
	if not _apart or _trunk_material == null:
		_trunk_cuts = PackedVector3Array()
		return
	var found := _covering(trunk_in_world(), trunk_sorts_at(), true, true) if fades else [PackedVector3Array(), PackedVector2Array()]
	_trunk_cuts = found[0].duplicate()
	_tell_the_cuts(_trunk_material, found[0], found[1], 1.0)


## What a material is told of the cutaways in it, padded out to the shader's whole length (copies: `cuts` and `shapes` are left).
static func _tell_the_cuts(material: ShaderMaterial, cuts: PackedVector3Array, shapes: PackedVector2Array, fade: float):
	var count := cuts.size()
	material.set_shader_parameter("fade", fade)
	material.set_shader_parameter("cut_count", count)
	if count > 0:
		var padded_cuts := cuts.duplicate()
		var padded_shapes := shapes.duplicate()
		padded_cuts.resize(Depth.MOST_CUTS)
		padded_shapes.resize(Depth.MOST_CUTS)
		material.set_shader_parameter("cuts", padded_cuts)
		material.set_shader_parameter("cut_shapes", padded_shapes)


## Whether a Roof fades away for the party now: on a map whose HiddenPlaces keeps roofs on, only once one of them is inside the
## room under it or in its doorway (the designer, 2026-11-28: "buildings keep their roofs on until someone goes inside, so the
## street cannot see in"); anywhere else, when one of them is under it or near it (Depth.roof_opens).
func opens_for_the_party() -> bool:
	if kind != Kind.ROOF:
		return false
	var hiding := HiddenPlaces.of(self)
	if hiding != null and hiding.keeps_roofs_on():
		return hiding.roof_is_off(self)
	return _the_party_is_near()


func _the_party_is_under() -> bool:
	var drawn := drawn_in_world().grow(float(Grid.TILE_SIZE) * 0.5)
	for one in get_tree().get_nodes_in_group(Depth.PARTY):
		if is_instance_valid(one) and one is Node2D and one.is_inside_tree() and Depth.same_scene(one, self) and drawn.has_point(one.global_position):
			return true
	return false


func _the_party_is_near() -> bool:
	var covered := ground_in_world()
	for one in get_tree().get_nodes_in_group(Depth.PARTY):
		if is_instance_valid(one) and one is Node2D and one.is_inside_tree() and Depth.same_scene(one, self) and Depth.roof_opens(covered, one.global_position):
			return true
	return false


## A cutaway about everybody drawn under it whom the player can see, about a thing to be found under it (not under a roof, which
## is there to hide the indoors until somebody comes near), and about the tile a fight's pointer is on.
func _who_it_covers() -> PackedVector3Array:
	var in_front_from := foot_in_world() - float(Grid.TILE_SIZE) * 0.5 if stands() else INF
	var found := _covering(drawn_in_world(), in_front_from, kind != Kind.ROOF, false)
	_shapes = found[1]
	return found[0]


## The cutaways about what `drawn` (in the world) covers: [cuts, their shapes]. A figure standing at `in_front_from` or further
## south is drawn over it, so none is opened for them (nor, with `things_sorted`, for a thing lying there); `things`: things to be
## found are seen through too.
func _covering(drawn: Rect2, in_front_from: float, things: bool, things_sorted: bool) -> Array:
	var cuts := PackedVector3Array()
	var shapes := PackedVector2Array()
	var tile := float(Grid.TILE_SIZE)
	for figure in get_tree().get_nodes_in_group(Depth.FIGURES):
		if cuts.size() >= Depth.MOST_CUTS:
			return [cuts, shapes]
		if not is_instance_valid(figure) or not figure.is_inside_tree() or not figure is CombatantSprite:
			continue
		if figure.global_position.y >= in_front_from:
			# On its own tile's row or in front of it: drawn over it, nothing to see through.
			continue
		# Where they are before what they are: hardly anybody is under any one tree.
		var reach: float = Depth.CUT_TILES * tile * maxf(absf(figure.global_scale.x), absf(figure.global_scale.y))
		var middle := DepthView.body_middle(figure)
		if not drawn.grow(reach).has_point(middle):
			continue
		if not Depth.opens_a_cutaway(figure.is_visible_in_tree(), figure._shown_alpha) or not Depth.same_scene(figure, self):
			continue
		cuts.append(Vector3(middle.x, middle.y, reach))
		shapes.append(DepthView.cut_shape_of(figure, reach))
	if things:
		for thing in get_tree().get_nodes_in_group(Depth.THINGS):
			if cuts.size() >= Depth.MOST_CUTS:
				return [cuts, shapes]
			if not is_instance_valid(thing) or not thing is Node2D or not thing.is_inside_tree() or not drawn.has_point(thing.global_position):
				continue
			if things_sorted and thing.global_position.y >= in_front_from:
				continue
			if not thing.is_visible_in_tree() or thing.is_in_group(Depth.UPRIGHTS) or not Depth.same_scene(thing, self):
				continue
			cuts.append(Vector3(thing.global_position.x, thing.global_position.y, DepthView.THING_CUT_TILES * tile))
			shapes.append(Vector2(0.0, DepthView.THING_CUT_TILES * tile))
	if DepthView.showing != null and is_instance_valid(DepthView.showing):
		for point in DepthView.showing.more_cuts:
			if cuts.size() < Depth.MOST_CUTS and drawn.has_point(point):
				cuts.append(Vector3(point.x, point.y, Depth.CUT_TILES * tile))
				shapes.append(Vector2(0.0, Depth.CUT_TILES * tile))
	return [cuts, shapes]


## --- What it looks like ---

## In the editor, the ground it stands over, and a line up to where it is drawn; for a Tree, a cross where its trunk stands (on
## raised ground, it is drawn that much higher in the game).
func _draw():
	if not Engine.is_editor_hint():
		return
	var colour := Color(0.55, 0.65, 1.0, 0.8)
	var ground := ground_rect()
	draw_rect(ground, colour, false, 4.0)
	if layer == Layer.IN_FRONT and (height > 0.0 or kind == Kind.TREE):
		draw_line(ground.get_center(), drawn_rect().get_center(), colour, 3.0)
	if kind == Kind.TREE:
		var foot := tree_foot()
		var arm := float(Grid.TILE_SIZE) * 0.12
		draw_line(foot - Vector2(arm, 0.0), foot + Vector2(arm, 0.0), colour, 4.0)
		draw_line(foot - Vector2(0.0, arm), foot + Vector2(0.0, arm), colour, 4.0)


## A number from 0 to 1 that is always the same for the same `i` in the same place.
func _chance(i: int) -> float:
	return fposmod(sin(float(i) * 12.9898 + position.x * 0.0131 + position.y * 0.0717) * 43758.5453, 1.0)


## All of it, drawn on `canvas` under `base` (the canvas's own transform for it): what a reflection in water asks for (LightView).
func _paint(canvas: CanvasItem, base: Transform2D = Transform2D.IDENTITY):
	_paint_part(canvas, Part.WHOLE, base)


## Where its reflection in water is turned over, a y from the node: a tree's foot on the ground, else the south edge of what it
## stands over.
func mirror_line() -> float:
	if kind == Kind.TREE:
		return _tile_middle().y + FOOT_BELOW_TILES * float(Grid.TILE_SIZE)
	return ground_rect().end.y


## What `part` of it is drawn on `canvas`. Nothing here sets the canvas's transform but on top of `base`, and back to it.
func _paint_part(canvas: CanvasItem, part: int, base: Transform2D = Transform2D.IDENTITY):
	var over := drawn_rect()
	if layer == Layer.BEHIND and everywhere and not Engine.is_editor_hint() and _cells_drawn.size != Vector2i.ZERO:
		# With no end: whatever the view shows, in whole cells.
		var cell := _cell_size()
		var shown := Rect2(Vector2(_cells_drawn.position) * cell, Vector2(_cells_drawn.size) * cell)
		if picture != null:
			canvas.draw_texture_rect(picture, shown, true)
		else:
			_paint_backdrop(canvas, shown)
		return
	if kind == Kind.TREE:
		# Apart, each part on its own canvas; otherwise (the editor, a reflection) all of it here, roots first.
		var all_of_it := part == Part.WHOLE or (part == Part.MAIN and not _apart)
		if part == Part.ROOTS or all_of_it:
			_paint_roots(canvas, base)
		if part == Part.TRUNK:
			# At rest, and bent by its shader (_move_the_tree), which may take it well past where it is drawn: not left out for that.
			_paint_trunk(canvas, base, false)
			RenderingServer.canvas_item_set_custom_rect(canvas.get_canvas_item(), true, _trunk_rest().grow(float(Grid.TILE_SIZE) * TRUNK_LEANS_TILES))
		elif all_of_it:
			_paint_trunk(canvas, base, true)
		if part == Part.MAIN and _apart:
			_paint_crown(canvas)
		elif part == Part.MAIN or part == Part.WHOLE:
			canvas.draw_set_transform_matrix(base * _crown_from(attach_point()))
			_paint_crown(canvas)
			canvas.draw_set_transform_matrix(base)
		return
	if part == Part.SHADOW:
		_paint_shadow(canvas)
		return
	if part == Part.TRUNK or part == Part.ROOTS:
		return
	# Rocked about its foot by a blast beside it (Shaken by a blast), turned by the wind if it sways, and mirrored with Flip: its
	# Picture only, as a tree's crown is, so a placeholder's light stays on the side it comes from.
	var turn := _turn_now()
	var mirrored := flip and picture != null and _drawn_whole()
	var drawn := base
	if turn != 0.0:
		var about := pivot()
		drawn = drawn * Transform2D(turn, about - about.rotated(turn))
	if mirrored:
		drawn = drawn * Transform2D(Vector2(-1.0, 0.0), Vector2(0.0, 1.0), Vector2(over.get_center().x * 2.0, 0.0))
	if turn != 0.0 or mirrored:
		canvas.draw_set_transform_matrix(drawn)
	_paint_body(canvas, over)
	if turn != 0.0 or mirrored:
		canvas.draw_set_transform_matrix(base)


## What it is, drawn over `over`: the artist's picture, or the drawing in code for its kind.
func _paint_body(canvas: CanvasItem, over: Rect2):
	if picture != null:
		if kind == Kind.ARCH and as_painted() and not _front_shown:
			# Over a way through a wall that runs north to south, only its top: what of the picture is south of the top's south edge
			# is its front, as the placeholder's band is.
			var edge := ground_rect().end.y - height
			if edge > over.position.y:
				var shown := minf(edge, over.end.y) - over.position.y
				canvas.draw_texture_rect_region(picture, Rect2(over.position, Vector2(over.size.x, shown)),
					Rect2(Vector2.ZERO, Vector2(picture.get_width(), shown / maxf(picture_scale, 0.01))))
			return
		canvas.draw_texture_rect(picture, over, false)
		return
	match kind:
		Kind.EDGE:
			_paint_edge(canvas, over)
		Kind.CRATE:
			_paint_crate(canvas, over)
		Kind.PILLAR:
			_paint_pillar(canvas, over)
		Kind.STATUE:
			_paint_statue(canvas, over)
		Kind.LAMP_POST:
			_paint_lamp_post(canvas, over)
		Kind.RAILING:
			_paint_railing(canvas, over)
		Kind.ROOF:
			_paint_roof(canvas, over)
		Kind.BALCONY:
			_paint_balcony(canvas, over)
		Kind.BACKDROP:
			_paint_backdrop(canvas, over)
		_:
			_paint_arch(canvas, over)


## Tiles in courses down two slopes, a ridge along the longer way, and a dark eave.
func _paint_roof(canvas: CanvasItem, over: Rect2):
	var course := float(Grid.TILE_SIZE) * 0.25
	var line := Color(ROOF_TILE.darkened(0.45), 0.5)
	if over.size.x >= over.size.y:
		canvas.draw_rect(Rect2(over.position, Vector2(over.size.x, over.size.y * 0.5)), ROOF_TILE.darkened(0.2))
		canvas.draw_rect(Rect2(over.position + Vector2(0.0, over.size.y * 0.5), Vector2(over.size.x, over.size.y * 0.5)), ROOF_TILE)
		var y := over.position.y + course
		while y < over.end.y:
			canvas.draw_line(Vector2(over.position.x, y), Vector2(over.end.x, y), line, 3.0)
			y += course
		canvas.draw_line(Vector2(over.position.x, over.get_center().y), Vector2(over.end.x, over.get_center().y), ROOF_TILE.lightened(0.3), 12.0)
	else:
		canvas.draw_rect(Rect2(over.position, Vector2(over.size.x * 0.5, over.size.y)), ROOF_TILE.darkened(0.2))
		canvas.draw_rect(Rect2(over.position + Vector2(over.size.x * 0.5, 0.0), Vector2(over.size.x * 0.5, over.size.y)), ROOF_TILE)
		var x := over.position.x + course
		while x < over.end.x:
			canvas.draw_line(Vector2(x, over.position.y), Vector2(x, over.end.y), line, 3.0)
			x += course
		canvas.draw_line(Vector2(over.get_center().x, over.position.y), Vector2(over.get_center().x, over.end.y), ROOF_TILE.lightened(0.3), 12.0)
	canvas.draw_rect(over.grow(-6.0), ROOF_TILE.darkened(0.5), false, 12.0)


## A slab of dressed stone, its stones marked across it, and its front over the way where that faces us.
func _paint_arch(canvas: CanvasItem, over: Rect2):
	canvas.draw_rect(over, STONE)
	var step := float(Grid.TILE_SIZE) * 0.25
	var joint := Color(STONE.darkened(0.4), 0.6)
	if over.size.x >= over.size.y:
		var x := over.position.x + step
		while x < over.end.x - 1.0:
			canvas.draw_line(Vector2(x, over.position.y), Vector2(x, over.end.y), joint, 3.0)
			x += step
	else:
		var y := over.position.y + step
		while y < over.end.y - 1.0:
			canvas.draw_line(Vector2(over.position.x, y), Vector2(over.end.x, y), joint, 3.0)
			y += step
	canvas.draw_rect(over.grow(-4.0), STONE.darkened(0.45), false, 8.0)
	if _front_shown:
		# Its front, over the way under it: a band of stone, and the dark under that.
		var band := Rect2(over.position.x, over.end.y, over.size.x, minf(height * 0.35, float(Grid.TILE_SIZE) * 0.25))
		canvas.draw_rect(band, STONE.lightened(0.12))
		var joint_x := band.position.x + step
		while joint_x < band.end.x - 1.0:
			canvas.draw_line(Vector2(joint_x, band.position.y), Vector2(joint_x, band.end.y), joint, 3.0)
			joint_x += step
		canvas.draw_rect(Rect2(band.position.x, band.end.y, band.size.x, 10.0), Color(0, 0, 0, 0.3))


## Planks, and a rail along its south edge and its sides.
func _paint_balcony(canvas: CanvasItem, over: Rect2):
	canvas.draw_rect(over, WOOD)
	var plank := float(Grid.TILE_SIZE) * 0.2
	var x := over.position.x + plank
	while x < over.end.x - 1.0:
		canvas.draw_line(Vector2(x, over.position.y), Vector2(x, over.end.y), Color(WOOD.darkened(0.4), 0.7), 3.0)
		x += plank
	var rail := WOOD.darkened(0.35)
	var up := float(Grid.TILE_SIZE) * 0.28
	var post := over.position.x
	while post <= over.end.x + 0.5:
		canvas.draw_line(Vector2(post, over.end.y), Vector2(post, over.end.y - up), rail, 6.0)
		post += plank * 1.5
	canvas.draw_line(Vector2(over.position.x, over.end.y - up), Vector2(over.end.x, over.end.y - up), rail.lightened(0.15), 9.0)
	canvas.draw_rect(over.grow(-4.0), rail, false, 8.0)


## A tree's crown, about the point it is held by: the canopy picture by its Canopy Attach, or a Picture stretched over Size Tiles,
## or leaves in clumps. Whoever draws it puts that point where it leans and sways to, and turns it as it rocks (_crown_from).
func _paint_crown(canvas: CanvasItem):
	var over := _crown_rest()
	if tree_art != null and tree_art.canopy != null:
		var s := _art_scale()
		canvas.draw_texture_rect(tree_art.canopy, Rect2(-tree_art.canopy_point() * s, tree_art.canopy.get_size() * s), false)
		return
	if picture != null:
		canvas.draw_texture_rect(picture, Rect2(-over.size * 0.5, over.size), false)
		return
	var crown := Vector2.ZERO
	var reach := minf(over.size.x, over.size.y) * 0.5
	canvas.draw_circle(crown, reach * 0.8, LEAF.darkened(0.3))
	for i in 9:
		var turn := TAU * float(i) / 9.0 + _chance(i) * 0.6
		var at := crown + Vector2(cos(turn), sin(turn) * 0.85) * reach * (0.42 + _chance(i + 20) * 0.14)
		canvas.draw_circle(at, reach * (0.36 + _chance(i + 40) * 0.12), LEAF.darkened(_chance(i + 60) * 0.22))
	# The side the light comes from.
	for i in 6:
		var turn := TAU * float(i) / 6.0 + _chance(i + 80)
		var at := crown + Vector2(-0.16, -0.22) * reach + Vector2(cos(turn), sin(turn)) * reach * 0.3
		canvas.draw_circle(at, reach * (0.2 + _chance(i + 100) * 0.1), LEAF.lightened(0.12 + _chance(i + 120) * 0.14))


## A tree's trunk: its picture cut into rows, each row drawn where `_bent` has it (one piece above Trunk Top, moving with the
## canopy; TRUNK_SLICES pieces between its top and its foot, bending; one below its foot, still); or the placeholder's bark. Not
## `bent`: the same pieces at rest, for its shader to bend.
func _paint_trunk(canvas: CanvasItem, base: Transform2D, bent: bool):
	canvas.draw_set_transform_matrix(base)
	var trunk := _trunk_picture()
	if trunk == null:
		_paint_bark(canvas, bent)
		return
	var size := trunk.get_size()
	var foot := tree_art.trunk_foot_point()
	var span := foot.y - tree_art.trunk_top_point().y
	var rows := PackedFloat32Array([0.0, size.y])
	if span > 0.0:
		for i in TRUNK_SLICES + 1:
			rows.append(clampf(lerpf(foot.y - span, foot.y, float(i) / float(TRUNK_SLICES)), 0.0, size.y))
	rows.sort()
	var white := PackedColorArray([Color.WHITE, Color.WHITE, Color.WHITE, Color.WHITE])
	var stands_at := tree_foot()
	var held := attach_point()
	var across := Vector2(_facing(), 1.0) * _art_scale()
	# The west and the east end of the row above.
	var west_above := Vector2.ZERO
	var east_above := Vector2.ZERO
	for i in rows.size():
		var y := rows[i]
		var west := stands_at + (Vector2(0.0, y) - foot) * across
		var east := stands_at + (Vector2(size.x, y) - foot) * across
		if bent:
			var up := (foot.y - y) / span if span > 0.0 else 0.0
			west = _bent_between(west, up, stands_at, held)
			east = _bent_between(east, up, stands_at, held)
		if i > 0 and y - rows[i - 1] >= 0.01:
			var v_above := rows[i - 1] / size.y
			var v := y / size.y
			canvas.draw_primitive(PackedVector2Array([west_above, east_above, east, west]), white,
				PackedVector2Array([Vector2(0.0, v_above), Vector2(1.0, v_above), Vector2(1.0, v), Vector2(0.0, v)]), trunk)
		west_above = west
		east_above = east


## The placeholder's trunk: bark narrowing from its foot to its top, bending as a picture's would.
func _paint_bark(canvas: CanvasItem, bent: bool):
	var foot := tree_foot()
	var held := attach_point()
	var wide := float(Grid.TILE_SIZE) * TRUNK_WIDE_TILES * tree_size
	var bark := PackedColorArray([BARK, BARK, BARK, BARK])
	var none := PackedVector2Array([Vector2.ZERO, Vector2.ZERO, Vector2.ZERO, Vector2.ZERO])
	for i in TRUNK_SLICES:
		var low := float(i) / float(TRUNK_SLICES)
		var high := float(i + 1) / float(TRUNK_SLICES)
		var low_at := foot.lerp(held, low)
		var high_at := foot.lerp(held, high)
		var low_wide := Vector2(wide * lerpf(1.0, TRUNK_TOP_SHARE, low), 0.0)
		var high_wide := Vector2(wide * lerpf(1.0, TRUNK_TOP_SHARE, high), 0.0)
		var points := PackedVector2Array([low_at - low_wide, low_at + low_wide, high_at + high_wide, high_at - high_wide])
		if bent:
			for corner in 4:
				points[corner] = _bent_between(points[corner], low if corner < 2 else high, foot, held)
		canvas.draw_primitive(points, bark, none)


## What lies on the ground about a tree's foot: the roots picture, its Roots Foot under the trunk's foot, never moving; or, for the
## placeholder's trunk, a dark patch where it stands.
func _paint_roots(canvas: CanvasItem, base: Transform2D):
	var roots := _roots_picture()
	var foot := tree_foot()
	if roots != null:
		var s := _art_scale()
		canvas.draw_set_transform_matrix(base * Transform2D(0.0, Vector2(_facing(), 1.0), 0.0, foot))
		canvas.draw_texture_rect(roots, Rect2(-tree_art.roots_point() * s, roots.get_size() * s), false)
		canvas.draw_set_transform_matrix(base)
		return
	if _trunk_picture() == null:
		canvas.draw_set_transform_matrix(base)
		canvas.draw_circle(foot, float(Grid.TILE_SIZE) * TRUNK_WIDE_TILES * tree_size * 1.25, BARK.darkened(0.25))


## Roofs far below, in rows with streets between, pale under a haze. Each is the same wherever it is met, so the town has no end.
func _paint_backdrop(canvas: CanvasItem, over: Rect2):
	canvas.draw_rect(over, HAZE.darkened(0.25))
	var colours := [Color(0.5, 0.36, 0.33), Color(0.4, 0.43, 0.5), Color(0.44, 0.45, 0.4), Color(0.52, 0.42, 0.34)]
	for row in range(floori(over.position.y / FAR_ROOF.y), ceili(over.end.y / FAR_ROOF.y)):
		for column in range(floori(over.position.x / FAR_ROOF.x), ceili(over.end.x / FAR_ROOF.x) + 1):
			var i := row * 131 + column * 17
			# A street, or a yard.
			if _chance(i) < 0.14:
				continue
			# Each street's houses stand a little off the next street's.
			var cell := Rect2(Vector2(float(column) - _chance(row + 900), row) * FAR_ROOF, FAR_ROOF)
			var roof := cell.grow_individual(-8.0 - _chance(i + 1) * 14.0, -8.0 - _chance(i + 2) * 12.0, -8.0 - _chance(i + 3) * 14.0, -8.0 - _chance(i + 4) * 12.0)
			var colour: Color = colours[int(_chance(i + 5) * colours.size()) % colours.size()]
			canvas.draw_rect(Rect2(roof.position, Vector2(roof.size.x, roof.size.y * 0.5)), colour.darkened(0.18))
			canvas.draw_rect(Rect2(roof.position + Vector2(0.0, roof.size.y * 0.5), Vector2(roof.size.x, roof.size.y * 0.5)), colour)
			# Its ridge: a rectangle as the rest are, since the graphics card draws those all together, and a line between them made
			# two draws of every roof (2803 of the Light stage's 3137; docs/performance.md).
			canvas.draw_rect(Rect2(roof.position.x, roof.get_center().y - 2.0, roof.size.x, 4.0), colour.lightened(0.2))
	canvas.draw_rect(over, Color(HAZE, FAR_HAZE))


## --- Placeholders for the new kinds ---

## A bough reaching in from the nearest corner of what it covers, thick with leaves: dark, its edges soft.
func _paint_edge(canvas: CanvasItem, over: Rect2):
	var from := over.position + Vector2(0.0, over.size.y)
	var to := over.position + over.size * Vector2(0.9, 0.15)
	var across := (to - from).orthogonal().normalized()
	var thick := minf(over.size.x, over.size.y) * 0.035
	canvas.draw_colored_polygon(PackedVector2Array([from - across * thick, from + across * thick, to + across * thick * 0.25, to - across * thick * 0.25]), BARK.darkened(0.2))
	for i in 16:
		# Clusters of leaves along its outer half, to either side of it.
		var along := 0.35 + 0.65 * _chance(i + 300)
		var at := from.lerp(to, along) + across * (over.size.y * 0.16) * (_chance(i + 320) - 0.5) * 2.0
		var reach := minf(over.size.x, over.size.y) * (0.045 + 0.04 * _chance(i + 340))
		# Soft: a few rings, fainter outwards.
		for ring in 3:
			canvas.draw_circle(at, reach * (1.0 + 0.3 * float(ring)), Color(LEAF.darkened(0.1 + 0.25 * _chance(i + 360)), 0.6 - 0.18 * float(ring)))


## The top of a block `deep` pixels from front to back, and its front under it, in `over`: [top, front].
func _block(over: Rect2) -> Array:
	var deep := minf(ground_rect().size.y, over.size.y * 0.5)
	return [Rect2(over.position, Vector2(over.size.x, deep)), Rect2(over.position + Vector2(0.0, deep), Vector2(over.size.x, over.size.y - deep))]


func _paint_crate(canvas: CanvasItem, over: Rect2):
	var box := over.grow_individual(-over.size.x * 0.1, 0.0, -over.size.x * 0.1, -over.size.y * 0.04)
	var parts := _block(box)
	var top: Rect2 = parts[0]
	var front: Rect2 = parts[1]
	canvas.draw_rect(top, WOOD.lightened(0.14))
	canvas.draw_rect(front, WOOD)
	var plank := front.size.x / 4.0
	for i in range(1, 4):
		canvas.draw_line(Vector2(front.position.x + plank * i, front.position.y), Vector2(front.position.x + plank * i, front.end.y), WOOD.darkened(0.4), 4.0)
		canvas.draw_line(Vector2(top.position.x + plank * i, top.position.y), Vector2(top.position.x + plank * i, top.end.y), WOOD.darkened(0.25), 3.0)
	canvas.draw_line(front.position, front.end, WOOD.darkened(0.3), 10.0)
	canvas.draw_rect(front.grow(-5.0), WOOD.darkened(0.45), false, 10.0)
	canvas.draw_rect(top.grow(-4.0), WOOD.darkened(0.3), false, 6.0)


func _paint_pillar(canvas: CanvasItem, over: Rect2):
	var middle := over.get_center().x
	var wide := over.size.x * 0.34
	var cap := over.size.x * 0.48
	var tile := float(Grid.TILE_SIZE)
	# Its base on the ground, its shaft, and its capital seen a little from above.
	canvas.draw_rect(Rect2(middle - cap * 0.5, over.end.y - tile * 0.24, cap, tile * 0.2), PALE_STONE.darkened(0.25))
	canvas.draw_rect(Rect2(middle - wide * 0.5, over.position.y + tile * 0.18, wide, over.size.y - tile * 0.4), PALE_STONE)
	for i in range(1, 4):
		var x := middle - wide * 0.5 + wide * float(i) / 4.0
		canvas.draw_line(Vector2(x, over.position.y + tile * 0.2), Vector2(x, over.end.y - tile * 0.24), PALE_STONE.darkened(0.2), 4.0)
	canvas.draw_rect(Rect2(middle - wide * 0.5, over.position.y + tile * 0.18, wide * 0.22, over.size.y - tile * 0.4), PALE_STONE.lightened(0.18))
	canvas.draw_rect(Rect2(middle - cap * 0.5, over.position.y, cap, tile * 0.22), PALE_STONE.lightened(0.1))
	canvas.draw_rect(Rect2(middle - cap * 0.5, over.position.y + tile * 0.16, cap, tile * 0.06), PALE_STONE.darkened(0.3))


func _paint_statue(canvas: CanvasItem, over: Rect2):
	var middle := over.get_center().x
	var tile := float(Grid.TILE_SIZE)
	var plinth := Rect2(middle - over.size.x * 0.3, over.end.y - tile * 0.34, over.size.x * 0.6, tile * 0.3)
	canvas.draw_rect(plinth, PALE_STONE.darkened(0.2))
	canvas.draw_rect(Rect2(plinth.position, Vector2(plinth.size.x, tile * 0.07)), PALE_STONE.lightened(0.1))
	# A robed figure: a body widening to its hem, shoulders, a head.
	var hem := plinth.position.y
	var shoulders := over.position.y + (hem - over.position.y) * 0.3
	canvas.draw_colored_polygon(PackedVector2Array([Vector2(middle - over.size.x * 0.2, hem), Vector2(middle + over.size.x * 0.2, hem),
		Vector2(middle + over.size.x * 0.13, shoulders), Vector2(middle - over.size.x * 0.13, shoulders)]), PALE_STONE)
	canvas.draw_colored_polygon(PackedVector2Array([Vector2(middle - over.size.x * 0.2, hem), Vector2(middle - over.size.x * 0.06, hem),
		Vector2(middle - over.size.x * 0.05, shoulders), Vector2(middle - over.size.x * 0.13, shoulders)]), PALE_STONE.lightened(0.16))
	canvas.draw_circle(Vector2(middle, shoulders - over.size.x * 0.1), over.size.x * 0.1, PALE_STONE.lightened(0.05))


func _paint_lamp_post(canvas: CanvasItem, over: Rect2):
	var middle := over.get_center().x
	var tile := float(Grid.TILE_SIZE)
	canvas.draw_rect(Rect2(middle - tile * 0.09, over.end.y - tile * 0.2, tile * 0.18, tile * 0.16), IRON.darkened(0.2))
	canvas.draw_rect(Rect2(middle - tile * 0.03, over.position.y + tile * 0.3, tile * 0.06, over.size.y - tile * 0.46), IRON)
	var head := Rect2(middle - tile * 0.11, over.position.y + tile * 0.04, tile * 0.22, tile * 0.26)
	canvas.draw_rect(head, IRON)
	canvas.draw_rect(head.grow(-tile * 0.035), Color(1.0, 0.8, 0.42))
	canvas.draw_colored_polygon(PackedVector2Array([Vector2(head.position.x - tile * 0.03, head.position.y), Vector2(head.end.x + tile * 0.03, head.position.y),
		Vector2(middle, over.position.y - tile * 0.04)]), IRON)


func _paint_railing(canvas: CanvasItem, over: Rect2):
	var tile := float(Grid.TILE_SIZE)
	var top := over.position.y + tile * 0.04
	var post := over.position.x
	while post <= over.end.x + 0.5:
		canvas.draw_line(Vector2(post, over.end.y - tile * 0.04), Vector2(post, top), IRON, 8.0)
		post += tile * 0.25
	canvas.draw_line(Vector2(over.position.x, top), Vector2(over.end.x, top), IRON.lightened(0.15), 12.0)
	canvas.draw_line(Vector2(over.position.x, over.end.y - tile * 0.08), Vector2(over.end.x, over.end.y - tile * 0.08), IRON, 8.0)
