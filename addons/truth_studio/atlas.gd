@tool
extends RefCounted
## Editor-only geometry. PROPOSAL overlay colours and sampling controls.
## Sight uses StealthSight. Walking shows the ordinary cardinal grid, without actors.
var grid: TileMap
var root: Node
var tiles := {}
var links := {}
var guards := []
var points := {}
var issues := []
var sight: StealthSight
var seen := {}
var routes := {}
var schedules := {}
var poses := {}
var spots := {}
var objects := {}
var audio := []
var doors := {}
var lamps := []
var cost := {}
var reach := {}
var links_out := []
var route := []
var report := ""

func at(node: Node2D) -> Vector2i:
	return grid.local_to_map(grid.to_local(node.global_position))

func build(scene: Node, map: TileMap):
	root = scene
	grid = map
	for cache in [tiles,points,spots,objects,doors,seen,cost,reach,routes,schedules,poses]:
		cache.clear()
	for rows in [issues,guards,audio,route,lamps,links_out]:
		rows.clear()
	if not map.tile_set or map.tile_set.get_custom_data_layer_by_name("Blocks") < 0:
		issues.append([Vector2i.ZERO,"Choose the gameplay TileMap with Blocks data"])
		return
	links = TerraceEdge.links(grid)
	sight = StealthSight.new(grid)
	var layers := {}
	for i in map.tile_set.get_custom_data_layers_count():
		layers[map.tile_set.get_custom_data_layer_name(i)] = true
	for p in map.get_used_cells(0):
		var d := map.get_cell_tile_data(0,p)
		if not d:
			continue
		var cell := {"blocks":d.get_custom_data("Blocks"),"high":Depth.terrace_at(map,p)}
		for field in ["Cost","Water","Deadly","Burns","Climb","Health","Stands","Name"]:
			if layers.has(field):
				cell[field] = d.get_custom_data(field)
		tiles[p] = cell
		cost[p] = maxi(1,int(cell.get("Cost",1)))
	var entry
	for n in scene.find_children("*","Node2D",true,false):
		var p := at(n)
		if n is Guard:
			guards.append(n)
		if n is Ladder:
			doors[p] = true
		if n is Waypoint:
			if n.point_name == "" or points.has(n.point_name):
				issues.append([p,"Empty or duplicate waypoint · " + str(n.name)])
			points[n.point_name] = p
		if n is TerraceEdge and n.access != TerraceEdge.Access.NONE and not n.valid(grid):
			issues.append([p,"Invalid ascent · " + str(n.name)])
		if n is StealthDoor and not n.starts_open:
			sight.set_shut(p,true)
		if n is HidingSpot:
			spots[p] = true
		if n is Interactable:
			objects[p] = n.name
		if n is AudioStreamPlayer2D:
			audio.append(n)
		if n is PointLight2D:
			lamps.append(n)
		if n is EntryPoint and entry == null:
			entry = p
		if (n is Guard or n is Interactable or n is Waypoint or n is HidingSpot or n is EntryPoint) and not walkable(p):
			issues.append([p,"Check placement · " + str(n.name)])
		if n is Sprite2D and n.texture == null and not n is SpawnMarker:
			issues.append([p,"Check missing image · " + str(n.name)])
		for prop in n.get_property_list():
			if prop.type == TYPE_STRING and prop.name in ["map_path","target_map","destination_map","next_map"]:
				var dest = n.get(prop.name)
				if dest:
					links_out.append(str(n.name) + " → " + dest)
					if not FileAccess.file_exists(dest):
						issues.append([p,"Missing transition · " + dest])
	for g in guards:
		var stops := []
		for key in g.patrol:
			if points.has(key):
				stops.append(points[key])
			else:
				issues.append([at(g),"Missing waypoint · " + key])
		if g.back_and_forth and stops.size() > 1:
			var back := stops.slice(1,-1)
			back.reverse()
			stops.append_array(back)
		var track := [at(g)]
		var pauses := {}
		var loop_from := -1
		if stops.size() > 1:
			stops.append(stops[0])
		for dest in stops:
			var segment := path(track.back(),dest,false,true)
			if segment.is_empty():
				issues.append([dest,"No ordinary patrol path · " + str(g.name)])
			else:
				track.append_array(segment.slice(1))
				var arrival := track.size()-1
				pauses[arrival] = true
				if loop_from < 0:
					loop_from = arrival
		routes[g] = track
		schedules[g] = schedule(track,pauses,loop_from,g)
	if entry != null and walkable(entry):
		var fill := explore(entry,false,false)
		var missing := 0
		for p in tiles:
			if walkable(p) and not fill.has(p):
				missing += 1
				if missing == 1:
					issues.append([p,"Disconnected ground from EntryPoint · check special access"])
		report = "%d accessible cells · %d outside ordinary reach" % [fill.size(),missing]
	else:
		report = "Place EntryPoint to check reachability"
	project(0.0)

func walkable(p: Vector2i) -> bool:
	return tiles.has(p) and (tiles[p].high or 0 not in tiles[p].blocks)

func explore(start: Vector2i, avoid: bool, climber: bool, dest = null) -> Dictionary:
	if not walkable(start):
		return {}
	var frontier := [start]
	var from := {start:start}
	var distances := {start:0}
	var i := 0
	while i < frontier.size():
		var p: Vector2i = frontier[i]
		i += 1
		for delta in [Vector2i.LEFT,Vector2i.RIGHT,Vector2i.UP,Vector2i.DOWN]:
			var q: Vector2i = p + delta
			if not walkable(q) or (avoid and seen.has(q)):
				continue
			if tiles[q].high and not tiles[p].high and not climber and not TerraceEdge.connects(links,p,q) and not doors.has(p) and not doors.has(q):
				continue
			var distance: int = distances[p] + cost[q]
			if distances.get(q,INF) <= distance:
				continue
			distances[q] = distance
			from[q] = p
			frontier.append(q)
	return from

func path(start: Vector2i, finish: Vector2i, avoid: bool, climber: bool) -> Array:
	var from := explore(start,avoid,climber,finish)
	if not from.has(finish):
		return []
	var result := [finish]
	while result.back() != start:
		result.append(from[result.back()])
	result.reverse()
	return result

func measure(start: Vector2i, finish: Vector2i, mode: String) -> String:
	route = path(start,finish,mode == "Avoid sight",mode == "Climber")
	var price := 0
	for p in route.slice(1):
		price += cost[p]
	return "%s → %s   ·   %.1f direct   ·   %d grid   ·   %s   ·   %s" % [start,finish,Vector2(start-finish).length(),absi(start.x-finish.x)+absi(start.y-finish.y),"No route" if route.is_empty() else "%d steps, %d terrain cost" % [route.size()-1,price],"Clear terrain" if sight.terrain_clear(start,finish) else "Obstructed"]

# Timings are illustrative. Do not advance live guards or their random glances.
static func schedule(track: Array,pauses: Dictionary,loop_from: int,g: Guard) -> Dictionary:
	var elapsed := 0.0
	var loop := 0.0
	var rows := []
	var facing := Vector2.RIGHT.rotated(deg_to_rad(g.facing_degrees))
	if g.kind not in [Guard.Kind.WARD,Guard.Kind.SENSOR] and g.walk_speed_tiles > 0:
		for i in track.size():
			if i:
				facing = Vector2(track[i]-track[i-1]).normalized()
				var duration := 1.0 / g.walk_speed_tiles
				rows.append([elapsed,elapsed+duration,track[i-1],track[i],facing])
				elapsed += duration
			if pauses.has(i):
				if i == loop_from:
					loop = elapsed
				elif i == track.size()-1 and track[i] == track[loop_from]:
					break
				rows.append([elapsed,elapsed+g.pause_seconds,track[i],track[i],facing])
				elapsed += g.pause_seconds
	return {"rows":rows,"loop":loop,"duration":elapsed,"repeat":loop_from >= 0 and loop_from < track.size()-1 and track.back() == track[loop_from],"last":facing}

static func pose(g: Guard,track: Array,times: Dictionary,seconds: float) -> Array:
	var facing := Vector2.RIGHT.rotated(deg_to_rad(g.facing_degrees))
	if g.kind == Guard.Kind.WARD:
		return [track[0],facing.rotated(deg_to_rad(seconds*g.ward_turn_degrees))]
	var p: Vector2i = track[0]
	var t := seconds
	if times.repeat and t >= times.duration and times.duration > times.loop:
		t = times.loop + fmod(t-times.loop,times.duration-times.loop)
	if not times.rows.is_empty():
		p = track.back()
		facing = times.last
		var rest := maxf(t-times.duration,0.0)
		for row in times.rows:
			if t >= row[1]:
				continue
			facing = row[4]
			p = row[2]
			rest = t-row[0]
			if p != row[3]:
				return [p if rest < (row[1]-row[0])/2 else row[3],facing]
			break
		t = rest
	if g.looks_around:
		if g.glance_every <= 0:
			facing = facing.rotated(deg_to_rad(Guard.LOOK_AROUND_DEGREES)*sin(t/Guard.LOOK_AROUND_SECONDS*TAU))
		elif t >= g.glance_every and fmod(t,g.glance_every) < g.glance_seconds:
			facing = facing.rotated(deg_to_rad(g.glance_degrees))
	return [p,facing]

func project(seconds: float):
	seen.clear()
	poses.clear()
	for g in guards:
		if not is_instance_valid(g) or g.asleep:
			continue
		poses[g] = pose(g,routes[g],schedules[g],seconds)
		var p: Vector2i = poses[g][0]
		var facing: Vector2 = poses[g][1]
		if g.kind == Guard.Kind.SENSOR or g.kind == Guard.Kind.DOG:
			var sensor: bool = g.kind == Guard.Kind.SENSOR
			var radius: float = g.sense_tiles if sensor else g.smell_tiles
			for tile in tiles:
				if Vector2(tile-p).length() <= radius and (sensor or not sight.stops_sight(tile)):
					seen[tile] = true
		else:
			seen.merge(sight.seen_from(p,facing,g.half_cone()))

func tint(p: Vector2i, mode: String) -> Color:
	var d: Dictionary = tiles[p]
	var ink := Color.TRANSPARENT
	match mode:
		"Movement":
			ink = Color.SEA_GREEN if walkable(p) else Color.INDIAN_RED
		"Elevation":
			if d.get("Climb") or doors.has(p):
				ink = Color.GOLD
			elif d.high:
				ink = Color.DEEP_SKY_BLUE
			elif not walkable(p):
				ink = Color.SLATE_GRAY
		"Cover":
			if 0 in d.blocks:
				ink = Color.AQUAMARINE if 3 in d.blocks else (Color.CRIMSON if 1 in d.blocks else Color.ORANGE)
		"Vision","Patrol":
			if seen.has(p):
				ink = Color.TOMATO
			if spots.has(p):
				ink = Color.MEDIUM_PURPLE
		"Interactions":
			if objects.has(p):
				ink = Color.GOLD
		"Environment":
			if d.get("Water"):
				ink = Color.DODGER_BLUE
			elif d.get("Deadly"):
				ink = Color.CRIMSON
			elif d.get("Burns"):
				ink = Color.GOLD
		"Threat":
			if reach.has(p):
				ink = Color.ORANGE_RED
	if ink.a:
		ink.a = 0.42
	return ink

static func line(a: Vector2i,b: Vector2i) -> Array:
	var steps := maxi(absi(a.x-b.x),absi(a.y-b.y))
	var cells := [a]
	for i in range(1,steps+1):
		cells.append(Vector2i(Vector2(a).lerp(b,float(i)/steps).round()))
	return cells

static func cell(map, p: Vector2i) -> Array:
	if map is TileMap:
		return [map.get_cell_source_id(0,p),map.get_cell_atlas_coords(0,p),map.get_cell_alternative_tile(0,p)]
	return [map.get_cell_source_id(p),map.get_cell_atlas_coords(p),map.get_cell_alternative_tile(p)]

static func put(map, p: Vector2i, value: Array):
	if map is TileMap:
		map.set_cell(0,p,value[0],value[1],value[2])
	else:
		map.set_cell(p,value[0],value[1],value[2])

static func compatible(map, a: Array, b: Array) -> bool:
	for value in [a,b]:
		if value[0] < 0 or not map.tile_set.has_source(value[0]):
			return false
		var atlas = map.tile_set.get_source(value[0])
		if not atlas is TileSetAtlasSource or not atlas.has_tile(value[1]) or not atlas.has_alternative_tile(value[1],value[2] & 4095):
			return false
	if map is GroundOverlay:
		return true
	var x = map.tile_set.get_source(a[0]).get_tile_data(a[1],a[2] & 4095)
	var y = map.tile_set.get_source(b[0]).get_tile_data(b[1],b[2] & 4095)
	for i in map.tile_set.get_custom_data_layers_count():
		if x.get_custom_data_by_layer_id(i) != y.get_custom_data_by_layer_id(i):
			return false
	return true

static func brush(map, cells: Array, samples: Array, seed_value: int, density: int) -> Dictionary:
	var changes := {}
	if samples.is_empty():
		return changes
	for sample in samples:
		if not compatible(map,samples.front(),sample):
			return {}
	var last := []
	for p in cells:
		var h := absi(hash([p,seed_value]))
		if h % 100 >= density:
			continue
		var index := (h / 100) % samples.size()
		if samples[index] == last and samples.size() > 1:
			index = (index+1) % samples.size()
		last = samples[index]
		changes[p] = last
	return changes
