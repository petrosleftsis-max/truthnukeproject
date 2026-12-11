extends Interactable
## Caltrops lying on a map (the designer, 2026-12-11: "Allow cyrus to pick up his caltrops outside of combat"). Cyrus strews his one lot
## of them from the moves panel (OutsideMoves.Use.STREW), or a fight won on the map's own ground leaves there what still lay on it
## (Combat "Caltrops, on the map and back"); either way they are in Campaign.strewn, which this only shows - so they are in a save,
## through a fight and on the other machine over a network. The interact key beside them picks them up, with whoever strewed them
## there: out of a fight he has only the one lot, and until then the move is greyed. A guard who walks onto them stops to
## pull them out (StealthWatch "Caltrops underfoot"); the party knows where they lie and steps between. Made and taken away by
## ExplorationScene._keep_the_strewn. PROPOSAL: everything but that they can be picked up.

const StrewnCaltrops := preload("res://control/StrewnCaltrops.gd")
## How near he has to be himself to pick them up, and whoever leads to be offered it.
const WITHIN_TILES := 3.0
const REACH_TILES := 2.0

## The map they lie on, whose they are, the tiles with any on.
var scene: Node = null
var key := ""
var move := ""
var tiles: Array = []
var _raised := {}


func _ready():
	super()
	z_as_relative = false
	z_index = ExplorationParty.PARTY_Z_BOTTOM - 3
	interaction_radius = Grid.tiles(REACH_TILES)
	var skill := OutsideMoves.definition_of(move)
	prompt = "Pick up the %s" % (skill.name if skill != null else "caltrops")
	_lay_on_raised_ground()


## On raised ground or a barrel, over its top: a node each, as high as whoever stands there (DepthView).
func _lay_on_raised_ground():
	var depth = scene.get("depth_view") if scene != null else null
	if depth == null or not is_instance_valid(depth):
		return
	for tile in tiles:
		var lift: float = depth.height_at(tile)
		if lift <= 0.0:
			continue
		var strewn := StrewnCaltrops.new()
		strewn.tile = tile
		strewn.on_a_thing = depth.objects().has(tile)
		strewn.above = Vector2(0.0, -lift + ((DepthView.FEET_AT - 0.5) * Grid.TILE_SIZE if strewn.on_a_thing else 0.0))
		add_child(strewn)
		strewn.global_position = _middle_of(tile)
		strewn.z_as_relative = false
		strewn.z_index = Depth.z_at(_middle_of(tile).y, depth._top)
		_raised[tile] = strewn


func _middle_of(tile: Vector2i) -> Vector2:
	var tile_map: TileMap = scene.get("_tile_map")
	return tile_map.to_global(tile_map.map_to_local(tile))


func _draw():
	if scene == null or not is_instance_valid(scene):
		return
	for tile in tiles:
		if not _raised.has(tile):
			StrewnCaltrops.strew(self, to_local(_middle_of(tile)), tile)


## With whoever strewed them standing, and near.
func is_available() -> bool:
	if not super() or scene == null or not is_instance_valid(scene) or not Campaign.living_party().has(key) or scene.staying.has(key):
		return false
	var party = scene.get("party")
	var sprite = party.sprite_for(key) if party != null else null
	return sprite != null and tiles.any(func(tile): return _middle_of(tile).distance_to(sprite.global_position) <= Grid.tiles(WITHIN_TILES))


func interact(on: Node):
	OutsideMoves.pick_up_the_strewn(on)
