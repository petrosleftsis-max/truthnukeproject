extends Node2D
class_name StealthWatch
## The stealth half of an exploration map with a StealthSetup in it: runs the
## guards, draws what they can see, and decides when somebody has been seen.
##
## Not turn based. Every frame each guard looks along their cone (see
## StealthSight), and anybody in the party standing on a tile they can see
## fills that guard's meter - quickly up close, slowly far off. Break the line
## before it fills and the doubt drains away again; let it fill and the fight
## starts where everyone stands: the guards on their tiles, the party on theirs.
##
## What is drawn on the map is what the guards see - the same tiles spotting is
## judged by - so a tile that is not lit up is a tile nobody is watching.

## How long somebody has to stay in view before a guard is sure, in seconds:
## this quick right beside them...
const SURE_WHEN_CLOSE := 0.4
## ...and this slow at FAR_TILES or beyond.
const SURE_WHEN_FAR := 1.6
const FAR_TILES := 10.0
## How fast a guard's doubt fades once nobody is in view: a full meter's worth
## in two seconds.
const DOUBT_FADES := 0.5
## How long the "!" hangs over whoever spotted them before the fight starts.
const CAUGHT_PAUSE := 0.8

## The dash (Shift): this many tiles, over this many seconds, and then not again
## for DASH_COOLDOWN seconds.
const DASH_TILES := 3.0
const DASH_SECONDS := 0.2
const DASH_COOLDOWN := 5.0
## How much faster a guard grows sure of somebody dashing across their view -
## a blur of movement is the one thing a watchman does notice. Meant to be done
## where nobody is looking.
const DASH_NOTICE := 3.0
## The facing is rounded to this many degrees before what a guard sees is
## worked out again, so a sweeping gaze is not recomputed every frame.
const FACING_STEP_DEGREES := 4.0

## The tint on everything a guard can see: combat's colour for where the enemy
## is looking, so it reads the same in both modes.
const SEEN_FILL := Color(0.62, 0.38, 0.9, 0.22)
const SEEN_EDGE := Color(0.72, 0.5, 1.0, 0.7)
const METER_BACK := Color(0.08, 0.1, 0.14, 0.8)
const METER_DOUBT := Color("e0b04a")
const METER_SURE := Color("e05a4a")
## A guard growing sure of the familiar (StealthWatch "Familiar").
const FAMILIAR_DOUBT := Color("b48cf0")

## How see-through anyone sneaking is drawn - combat's look for a hidden ally.
const SNEAKING_ALPHA := 0.55
## How near a guard somebody walking about openly - not in stealth mode, nor
## invisible - is noticed, walls or no walls, as if seen (the designer, 2026-11-04:
## "If the others walk in a big proximity, every guard starts getting alert"), in
## tiles - a PROPOSAL value.
const WALKING_NOTICED_TILES := 8.0

## --- Feeling watched ---
## How solid the amber round the screen's edges gets as the fullest meter fills,
## and the red it turns once a guard is sure.
const VIGNETTE_AT_FULL := 0.6
const VIGNETTE_CAUGHT := 0.85
## How far the camera leans in while somebody is watching: 6% at a full meter.
## Enough to feel, not enough to lose sight of anything.
const PRESSURE_ZOOM := 0.06
## How quickly the camera settles on that - and back out again, the moment
## nobody is looking. Higher is quicker.
const PRESSURE_EASE := 6.0

## The "?" over a guard pulses, faster the surer they are: from this many
## radians a second at the first flicker of doubt to this many at nearly sure,
## by this share of its size.
const PULSE_SLOW := 4.0
const PULSE_FAST := 18.0
const PULSE_SIZE := 0.1
## Cyrus starting at being noticed: a "!" over him for this long, and a flinch.
const STARTLE_SECONDS := 0.7

## --- Caught ---
## Time crawls for a moment when the "!" lands: this fast, for this many real
## seconds. The screen shakes this many pixels, and the "!" grows in from
## CAUGHT_POP_FROM of a "?"'s size, overshoots, and settles at CAUGHT_SIZE.
const CAUGHT_TIME_SCALE := 0.3
const CAUGHT_SLOW_SECONDS := 0.5
const CAUGHT_SHAKE := 26.0
const CAUGHT_POP_FROM := 0.4
const CAUGHT_SIZE := 1.3
const POP_SECONDS := 0.5

## --- Sound ---
## A heartbeat while anyone is growing sure: a beat every HEART_SLOW seconds at
## the first doubt, every HEART_FAST at nearly sure, and louder as it goes.
const HEART_SLOW := 1.0
const HEART_FAST := 0.32
const HEART_QUIET_DB := -22.0
const HEART_LOUD_DB := -4.0
## The music muffles as the fullest meter fills: the cutoff of the low-pass on
## the Music bus with nobody sure, and at a full meter.
const MUSIC_CLEAR_HZ := 20500.0
const MUSIC_MUFFLED_HZ := 650.0

## The prompt over whoever a click is for, and the ring at their feet.
const PROMPT_RING := Color(0.96, 0.84, 0.52, 0.9)
const PROMPT_KEY := Color("f2d38a")
const PROMPT_CANNOT := Color("8a919c")

## Off-screen guards who are growing sure get an arrow at the screen's edge,
## this far in from it.
const ARROW_MARGIN := 36.0
const ARROW_SIZE := 22.0

## --- The tools ---
## A dash is heard this far away: guards within it turn to the sound.
const DASH_NOISE_TILES := 4.0
## How far something can be thrown, in tiles, and it needs a clear line.
const THROW_TILES := 7.0
## Cat's Ears (Q): every guard heard, walls or not, for this long - then not
## again for EARS_COOLDOWN seconds after it wears off.
const EARS_SECONDS := 4.0
const EARS_COOLDOWN := 4.0
## "Right beside": close enough to take a guard down or pick their pockets, and
## close enough for a guard to find somebody in a hiding spot. In tiles.
const REACH_TILES := 1.3
## A guard going to look for somebody he saw looks into every hiding spot this
## many tiles about where he saw them, from anywhere he can see it - a body
## stuffed into one included.
const SEARCH_SPOTS_TILES := 3.0
## How see-through somebody tucked into a hiding spot is drawn.
const HIDDEN_ALPHA := 0.3
## How sure a guard with questions grows before stopping a disguised party.
const QUESTION_AT := 0.5
## How much quicker a guard who sees through a disguise grows sure: whoever is
## in it is walking about openly, not skulking - which is why taking it off
## (Hide) before passing somebody it will not fool is worth doing.
const DISGUISE_EXPOSED := 2.0
## Putting a disguise on takes this long, standing still - and anybody who
## sees him at it knows him at once (see caught_red_handed).
const DISGUISE_SECONDS := 3.0
## A takedown is heard this far off: guards within it come to see what it was.
const TAKEDOWN_NOISE_TILES := 5.0
## Dragging a body, he walks at this share of his usual pace - and a guard who
## sees him at it, or at changing clothes, knows him at once (see
## caught_red_handed).
const DRAG_PACE := 0.5

## --- The map's alert ---
## Raised by every investigation a doubtful guard sets off, a level by a body
## found - pinned there for good - and all the way by a captain's shout. It
## never eases by itself: a word from somebody in a disguise a guard trusts
## (R, see reassure) settles it a level at a time, and never below where a
## found body pinned it. While it is up every guard walks up to ALERT_PACE
## quicker, looks ALERT_CONE degrees wider either side and grows sure up to
## ALERT_FILL quicker.
const ALERT_PER_INVESTIGATION := 0.5
const ALERT_WARY := 0.34
const ALERT_ALARMED := 0.67
## Where each level starts - Calm, Wary, Alarmed - and what each is called.
const ALERT_LEVELS := [0.0, ALERT_WARY, ALERT_ALARMED]
const ALERT_NAMES := ["Calm", "Wary", "Alarmed"]
const ALERT_PACE := 0.4
const ALERT_CONE := 20.0
const ALERT_FILL := 0.6
## How long a guard takes to bring round somebody knocked out, once beside them.
const WAKE_SECONDS := 3.0
## How long a word in a guard's ear takes, standing still.
const REASSURE_SECONDS := 2.0
## How long a noise's ripple is drawn for.
const RIPPLE_SECONDS := 0.7

var scene: Node = null
var setup: StealthSetup = null
## The map's root, which guards and hiding spots are named from.
var _map: Node = null
var sight: StealthSight = null
var guards: Array = []
## Guard -> 0..1, how sure they are.
var suspicion := {}
## Whoever filled their meter, once somebody has.
var spotted_by: Guard = null
## Off in tests, which want the fight built and handed to Campaign without the
## scene changing under them.
var leave_for_battle := true

var _tile_map: TileMap = null
var _seen := {}
var _seen_key := {}
var _meters: Node2D = null
## Party member key -> the disguise they have on (an item key). Nobody listed is
## sneaking in their own clothes.
var _worn := {}
var _bar: StealthBar = null
## Seconds until the dash can be used again: each player's own, in co-op (player -> seconds, -1 alone) - and here, whoever is
## pressing's.
var _dash_rests := {}
var _dash_cooldown: float:
	get:
		return _dash_rests.get(_player_here(), 0.0)
	set(value):
		_dash_rests[_player_here()] = value
var _vignette: PressureVignette = null
## How far the camera is leaning in for being watched, and how much of that is
## on it right now - kept apart from whatever zoom the player chose with the
## wheel, so the two never fight.
var _pressure_zoom := 0.0
var _applied_zoom := 0.0
var _was_watched := false
## When Cyrus last started at being noticed, in seconds since start-up.
var _startled_at := -1000.0
## How much bigger than it settles the "!" is drawn right now.
var _pop := 1.0
## Whether time has been slowed for the catch and not yet put back.
var _slowed := false
var _heart: AudioStreamPlayer = null
var _sting: AudioStreamPlayer = null
var _beat_in := 0.0
var _muffle: AudioEffectLowPassFilter = null
var _music_bus := -1
var _arrows: Control = null
var _prompt: PanelContainer = null
## How on edge the whole map is, 0 to 1. See the constants above.
var alert := 0.0
## How low it can ever be settled again: where a body found pinned it.
var alert_floor := 0.0
## Bodies whose finding has already put the map a level up, so one body found
## twice - dragged off before the finder got to it, and found again - does not
## put it up twice.
var _alarmed_by := {}
## Knocked-out guard -> whoever is on the way to bring them round.
var _waking := {}
## The guard a disguised party is having a word with, while they are at it.
var _reassuring: Guard = null
## Whether any guard has ever so much as begun to notice anybody here.
var _noticed_ever := false
var _ears_left := 0.0
var _ears_cooldown := 0.0
## The group of whoever listened last (listen), for the ring about them.
var _ears_group: ExplorationParty = null
## The item being aimed to throw, or "", and the group of whoever is aiming it.
var _aiming := ""
var _aim_group: ExplorationParty = null
## The last thing thrown, which T picks up again while there is one to throw.
var _last_thrown := ""
var _hiding_spots: Array = []
## Knocked-out guard -> whether another guard has found them yet.
var _bodies := {}
## Guards a captain's shout has brought running: they start the fight with
## him, however far off they were.
var _called := {}
## Noises just made: [where, when], for the ripple.
var _ripples: Array = []
## The body being dragged, and the way the leader has walked since picking it
## up - the body follows along it, a place behind the last of the party.
var _dragging: Guard = null
var _drag_path: Array = []
## The group dragging it - in co-op, whoever's press picked it up.
var _drag_group: ExplorationParty = null
## On a puppet watch: the player whose group drags a body, as the host says,
## or -1.
var _dragged_by := -1
## Knocked-out guard -> the hiding spot they have been stuffed into.
var _stashed := {}
## Stashed bodies a hunting guard has found in their hiding spot anyway.
var _stashed_found := {}
## The disguise being put on, and how long it has left.
var _changing_into := ""
var _change_left := 0.0
var _shuffle: Tween = null
var _shuffle_left := false
## What takes a moment and is under way - &"change" (wear), &"lace" (lace), &"talk" (reassure), or &"" - the group standing
## still for it, and whoever led it as it began. In co-op it is over long after the press that began it was acted out, when
## nobody's is (Coop.acting): ended by whoever leads then, it ended as the first player's (the designer's part 4, 2026-12-25).
var _busy_at := &""
var _busy_group: ExplorationParty = null
var _busy_key := ""


## Starts watching. Called by ExplorationScene once the map and the party are
## up; the guards are whatever Guard nodes the map holds.
func begin(the_scene: Node, the_setup: StealthSetup, tile_map: TileMap):
	scene = the_scene
	# On a joiner the host's watch decides; this one only shows it (Net).
	puppet = Net.follows()
	# Aiming a throw from a pad keeps its pointer up - see wants_pad_pointer.
	add_to_group(&"pad_pointer")
	add_to_group(&"tether_board")
	Campaign.stealth_watch = self
	setup = the_setup
	_tile_map = tile_map
	sight = StealthSight.new(tile_map)
	# Pulling back to see where the guards are looking is part of playing a
	# stealth map, so here the wheel zooms the camera an ordinary map keeps at
	# one framing. It still follows the party - zooming closes in and pulls back
	# around them rather than wandering off towards the pointer.
	var camera = scene.get("camera")
	if camera != null and "allow_zoom" in camera:
		camera.allow_zoom = true
	z_index = 1
	_meters = _Meters.new()
	_meters.watch = self
	_meters.z_as_relative = false
	_meters.z_index = ExplorationParty.PARTY_Z_TOP + 10
	add_child(_meters)
	guards = []
	_map = scene.get_node_or_null("Map")
	if _map != null:
		for node in _map.find_children("*", "Guard", true, false):
			guards.append(node)
		_hiding_spots = _map.find_children("*", "HidingSpot", true, false)
	_collect_floors()
	_collect_world()
	# On edge from the start, if the map says so. A map walked back onto after
	# a fight has the alert it was left with instead - see _restore.
	if setup != null:
		alert = ALERT_LEVELS[clampi(setup.starting_alert, 0, 2)]
	# Back after a fight here: whoever fought and lost is gone, and the rest
	# carry on from where things stood - see snapshot().
	var before = Campaign.stealth_state.get(scene.map_path())
	if before != null:
		for guard in guards.duplicate():
			# Beaten in a fight, or marched off framed (see "Planted evidence").
			var marched: bool = before.get("framed_away", []).has(_id_of(guard))
			if before.defeated.has(_id_of(guard)) or marched:
				if marched:
					_framed_away.append(_id_of(guard))
				guards.erase(guard)
				guard.queue_free()
	elif Campaign.is_trigger_cleared(trigger()):
		# Beaten, with nothing remembered of how: nobody is watching any more.
		for guard in guards:
			guard.queue_free()
		guards = []
		return
	for guard in guards:
		suspicion[guard] = 0.0
		var points := []
		for waypoint in guard.patrol:
			var at = Actors.waypoint_position(waypoint)
			if at == null:
				push_warning("Guard '%s' patrols to a waypoint called '%s', which this map does not have." % [guard.name, waypoint])
				continue
			points.append(at)
		guard.start(points, Actors.route)
		guard.puppet = puppet
	# Off his shift at this hour (Hours): kept off the map until it comes round ("Shifts"). On a puppet every guard stays listed and
	# the host's state shows whoever is on (apply_net_state), so one off his shift starts unseen.
	for guard in guards.duplicate():
		if _off_his_shift(guard):
			if puppet:
				guard.visible = false
			else:
				_take_off_shift(guard)
	_collect_chats()
	_collect_edibles()
	_collect_objectives()
	# The disguises and Hide, on their own strip of the screen.
	var layer := CanvasLayer.new()
	layer.name = "StealthHud"
	add_child(layer)
	# Under the bar, so the bar is never tinted.
	_vignette = PressureVignette.new()
	layer.add_child(_vignette)
	_arrows = _EdgeArrows.new()
	_arrows.watch = self
	layer.add_child(_arrows)
	_prompt = _Prompt.new()
	_prompt.watch = self
	layer.add_child(_prompt)
	_heart = _player("Heartbeat", setup.heartbeat_sound if setup.heartbeat_sound != null else StealthWatch.heartbeat_placeholder())
	_sting = _player("Sting", setup.caught_sound if setup.caught_sound != null else (GameSounds.stream(&"caught") if GameSounds.stream(&"caught") != null else StealthWatch.sting_placeholder()))
	_add_muffle()
	_bar = StealthBar.new()
	_bar.watch = self
	layer.add_child(_bar)
	var listed = _ObjectiveList.new()
	listed.watch = self
	layer.add_child(listed)
	if before != null:
		_restore(before)


## --- Carrying on after a fight ---
##
## Caught, the map is written down before the fight - who is knocked out and
## where, whose pockets are picked, who has been talked round, what he has on,
## how on edge everybody is - and read back when the party walks in again, so
## the stage carries on rather than starting over. Campaign fills in who fought
## and lost once the fight is won; they are not there any more.


## A guard or a hiding spot's name for the record: its path from the map.
func _id_of(node: Node) -> String:
	return String(_map.get_path_to(node)) if _map != null else String(node.name)


## How things stand, with `fight` about to be fought.
func snapshot(fight: EncounterDefinition) -> Dictionary:
	var before = Campaign.stealth_state.get(scene.map_path(), {})
	var state := {
		"fighting": [],
		"defeated": before.get("defeated", []).duplicate(),
		"framed_away": _framed_away.duplicate(),
		"down": {},
		"picked": [],
		"talked_round": [],
		"worn": _worn.duplicate(),
		"alert": alert,
		"alert_floor": alert_floor,
		"noticed": _noticed_ever,
		"reassured": [],
		"lamps_out": _lamps.filter(func(lamp): return is_instance_valid(lamp) and not lamp.lit).map(_id_of),
		"doors_open": _doors.filter(func(door): return is_instance_valid(door) and door.is_open).map(_id_of),
		"taken": _pickups.filter(func(pickup): return is_instance_valid(pickup) and pickup.taken).map(_id_of),
		"stats": stats.duplicate(),
		"ever_alarmed": _ever_alarmed,
		"carried": _carried.keys().filter(func(objective): return is_instance_valid(objective)).map(_id_of),
		"eaten": _edibles.filter(func(edible): return is_instance_valid(edible) and edible.eaten).map(_id_of),
		"laced": {},
	}
	for edible in _edibles:
		if is_instance_valid(edible) and edible.poisoned_with != "" and not edible.eaten:
			state.laced[_id_of(edible)] = edible.poisoned_with
	for spawn in fight.spawns:
		if spawn.side == 1 and spawn.has_meta("guard"):
			state.fighting.append(spawn.get_meta("guard"))
	for guard in guards:
		if not is_instance_valid(guard):
			continue
		var id = _id_of(guard)
		if guard.picked:
			state.picked.append(id)
		if guard.questioned:
			state.talked_round.append([id, guard.fooled])
		if guard.reassured:
			state.reassured.append(id)
		if guard.knocked_out:
			state.down[id] = {
				"at": guard.global_position,
				# Found, somebody was on the way to bring him round - and by the
				# time the fight is over, has.
				"found": _bodies.get(guard, false) or _stashed_found.has(guard),
				"stashed": _id_of(_stashed[guard]) if _stashed.has(guard) else "",
			}
	return state


## --- What is on a guard as a fight begins ---
##
## Effects on guards carry into a fight (the designer, 2026-12-18; docs/time_and_durations.md 2.7). Most moves that do anything to a guard
## begin the fight themselves, as its opening blow, and are on him by that. What begins none - a light that leads him off, the stopped
## clock, a word in his ear, something in his food - is written down as somebody is caught, a record for each guard it is on
## (Evergrove "What is on a guard"): it goes on him in the fight, at once or as he comes, for what it has left. A guard who never fought
## is back at it when the party walks in again, the fight's rounds off it.

## Guard -> the move that holds him, whose it was, and what it had him at, to tell whether he still is.
var _held_by_a_move := {}


## `guard` is at what `by`'s `skill` has just put him to.
func now_held(guard: Guard, skill: SkillDefinition, by: String):
	_held_by_a_move[guard] = {"move": Combat.skill_key_of(skill), "by": by, "mood": guard.mood, "to": guard.errand_at()}


## What of the party's is on `guard`, as plain data: the mood it has him in and the seconds of it left, the move that did it and by whom
## ("" for something in his food), where he is, where it takes him and at what pace. {} with nothing on him.
func what_is_on(guard: Guard) -> Dictionary:
	if not is_instance_valid(guard) or guard.knocked_out or not guard.on_errand() or not is_finite(guard.errand_left()) or guard.errand_left() <= 0.0:
		return {}
	var held: Dictionary = _held_by_a_move.get(guard, {})
	if not held.is_empty() and (held.mood != guard.mood or held.to != guard.errand_at()):
		held = {}
	if held.is_empty() and not guard.mood in [Guard.Mood.RETCHING, Guard.Mood.SICK]:
		return {}
	return {"mood": guard.mood, "seconds": guard.errand_left(), "move": held.get("move", ""), "by": held.get("by", ""),
		"at": guard.global_position, "to": guard.errand_at(), "tile": tile_of(guard.errand_at()), "pace": guard.errand_pace()}


func _write_down_what_is_on_them():
	for guard in guards:
		var on_him := what_is_on(guard)
		if not on_him.is_empty():
			Combat.Grove.on_guard(_id_of(guard), scene.map_path(), on_him)


## Whoever never came to the fight, at what was on him again.
func _back_at_it():
	for item in Combat.Grove.records().duplicate():
		if item.get("does", "") != "on_guard" or item.map != scene.map_path():
			continue
		Combat.Grove.records().erase(item)
		for guard in guards:
			if not is_instance_valid(guard) or guard.knocked_out or _id_of(guard) != item.guard:
				continue
			guard.global_position = item.at
			if item.mood == Guard.Mood.SICK:
				_lies_ill(guard, item.seconds)
				continue
			guard.send_on_errand(item.mood, item.to, item.seconds, Callable(), Callable(), item.pace)
			if item.skill != "":
				_held_by_a_move[guard] = {"move": item.skill, "by": item.owner, "mood": guard.mood, "to": guard.errand_at()}


## The doors, lamps and things lying about as they were left - and anything
## out of place still there to be noticed.
func _restore_world(state: Dictionary):
	for lamp in _lamps:
		if state.get("lamps_out", []).has(_id_of(lamp)):
			lamp.set_lit(false)
			if lamp.starts_lit:
				_add_oddity(lamp, "lamp", INF)
	for door in _doors:
		var open = state.get("doors_open", []).has(_id_of(door))
		if open != door.is_open:
			door.set_open(open)
			_apply_door(door)
		if open != door.starts_open:
			_add_oddity(door, "door", INF)
	for pickup in _pickups:
		if state.get("taken", []).has(_id_of(pickup)):
			pickup.taken = true
			pickup.queue_redraw()
			if pickup.missed_when_taken:
				_add_oddity(pickup, "item", MISSED_TILES)
	for edible in _edibles:
		if state.get("eaten", []).has(_id_of(edible)):
			edible.mark_eaten()
		edible.poisoned_with = state.get("laced", {}).get(_id_of(edible), "")
	_relight()


func _restore(state: Dictionary):
	alert = state.get("alert", 0.0)
	_restore_world(state)
	stats.merge(state.get("stats", {}), true)
	_ever_alarmed = state.get("ever_alarmed", false)
	for objective in _objectives:
		if state.get("carried", []).has(_id_of(objective)):
			_carried[objective] = true
	alert_floor = state.get("alert_floor", 0.0)
	_noticed_ever = state.get("noticed", false)
	_worn = state.get("worn", {}).duplicate()
	var talked := {}
	for pair in state.get("talked_round", []):
		talked[pair[0]] = pair[1]
	for guard in guards:
		var id = _id_of(guard)
		guard.picked = state.get("picked", []).has(id)
		guard.reassured = state.get("reassured", []).has(id)
		if talked.has(id):
			guard.questioned = true
			guard.fooled = talked[id]
		var down = state.get("down", {}).get(id)
		if down == null:
			continue
		# Found before the fight: brought round while it was fought, and back on
		# his beat - the alert already went up for him.
		if down.found:
			_alarmed_by[guard] = true
			continue
		guard.global_position = down.at
		guard.knock_out()
		guard.visible = true
		_bodies[guard] = false
		var spot = _map.get_node_or_null(down.stashed) if down.stashed != "" else null
		if spot is HidingSpot:
			guard.global_position = spot.global_position
			guard.visible = false
			spot.holds_body = guard
			_stashed[guard] = spot
			_bodies.erase(guard)
			_add_oddity(spot, "spot", DISTURBED_TILES)
	# The host's to say over a network, whose guards a joiner's follow.
	if not puppet:
		_back_at_it()


## --- Disguises and hiding ---
##
## Whoever leads can put on a disguise they are carrying and walk about in it
## openly: drawn as whoever it copies, and past any guard it fools (see
## Guard.recognises). Hide takes it off again and puts them back to sneaking -
## but only out of everybody's sight, the rule combat's Stealth goes by.


## Whoever is steering, by combatant key: the first of Campaign.party_members(), asked for by itself, since the watch and its bar
## ask it a dozen times a frame.
func leader_key() -> String:
	var living := Campaign.living_party()
	# On a joiner with nobody pressing, this machine's own player's: the bar and the prompts here are theirs. The first player's
	# come first in Campaign's list, and the joiner was shown the host's disguises and darts.
	if puppet and Coop.acting == Coop.ANYONE:
		var mine := living.filter(func(key): return Coop.controller_of(key) == Coop.player_here())
		living = mine if not mine.is_empty() else living
	for key in living:
		if CombatantDatabase.combatants.has(key):
			return key
	return ""


## Whether `group` is that of whoever is pressing now - alone, always. What one player is at, dragging a body or changing
## clothes, keeps them from a dash or a takedown, and not the other.
func _is_mine(group) -> bool:
	return group == null or not is_instance_valid(group) or scene == null or group == scene.get("party")


## The player whose press is being acted out, or who is first here: -1 alone.
func _player_here() -> int:
	var party = scene.get("party") if scene != null else null
	return party.player if party is ExplorationParty else -1


## Whoever leads `group`, by combatant key - or whoever is steering, given none.
func _leader_of(group) -> String:
	if group != null and is_instance_valid(group) and group.leader != null and is_instance_valid(group.leader):
		var key := String(group.leader.get_meta("combatant_key", ""))
		if key != "":
			return key
	return leader_key()


## `party` stands still for `what` (_busy_at), begun by whoever leads it.
func _busy_with(party, what: StringName):
	_busy_at = what
	_busy_group = party
	_busy_key = leader_key()
	if party != null:
		party.rooted = true


## `what` is over, finished or not: whoever stood still for it walks on.
func _busy_no_more(what: StringName):
	if _busy_at != what:
		return
	if _busy_group != null and is_instance_valid(_busy_group):
		_busy_group.rooted = false
	_busy_at = &""
	_busy_group = null
	_busy_key = ""


## Whether what takes a moment is for the bar on this screen to say. Over a network each player has a bar of their own: the host's said
## "Changing into ..." of the other's disguise.
func busy_is_said_here() -> bool:
	return not Coop.networked or _busy_group == null or not is_instance_valid(_busy_group) or _busy_group.player == Coop.player_here()


## The disguises the leader is carrying.
func disguises() -> Array:
	return Campaign.disguises_of(leader_key())


## What `key` has on, as an item key, or "".
func worn_by(key: String) -> String:
	# A spell's look, over anything they have on (Seeming).
	if _seeming.has(key):
		return SEEMING
	var item_key: String = _worn.get(key, "")
	# Given away or used up since, and so no longer on them.
	if item_key != "" and Campaign.count_of(key, item_key) == 0:
		_worn.erase(key)
		return ""
	return item_key


## What a thing worn by that name is, for a guard to see through or not.
func _worn_item(worn: String) -> ItemDefinition:
	if worn != SEEMING:
		return ItemDatabase.item(worn)
	if _seeming_guise == null:
		_seeming_guise = ItemDefinition.new()
		_seeming_guise.name = "Seeming"
		# Nobody's own role, so it passes whoever knows their own by sight.
		_seeming_guise.disguise_as = SEEMING
	return _seeming_guise


## --- Seeming ---
##
## A spell's disguise (OutsideMoves Use.SEEMING): everybody of the party standing looks like the guards
## here for its Outside Seconds. It passes as a disguise does (Guard.sees_through: not a nose, a charm or
## somebody who sees through any disguise); Hide takes it off the leader, like any other.

const SEEMING := "seeming"
var _seeming_guise: ItemDefinition = null
## Party member key -> seconds they have left looking like somebody else.
var _seeming := {}


func begin_seeming(seconds: int, by: String = ""):
	for someone in _party_standing():
		# The time of each is their record's, wherever they go meanwhile (Evergrove.sync_map).
		var look := Combat.Grove.begin(SEEMING, someone.key, seconds)
		look["source"] = by
		_seeming[someone.key] = float(seconds)


func _wear_off_seeming():
	for key in _seeming.keys():
		_seeming[key] = Combat.Grove.remaining(Combat.Grove.find(SEEMING, key))
		if _seeming[key] <= 0.0:
			_seeming.erase(key)
			if scene.has_method("log_message"):
				scene.log_message("[color=yellow]%s[/color] looks like themselves again.\n" % _display_name(key))


## How somebody under Seeming is drawn: as the first guard here who is anybody.
func _seeming_look() -> SpriteFrames:
	for guard in guards:
		if is_instance_valid(guard):
			var copied = CombatantDatabase.combatants.get(guard.combatant_key)
			if copied != null and copied.sprite_frames != null:
				return copied.sprite_frames
	return null


## `key` is invisible for `seconds`, by no gate of Iris (Mislead paid its own way).
func slip_unseen(key: String, seconds: int):
	# As any invisibility, in a fight and past a door too. One with longer to go stays as it is.
	if Combat.Grove.remaining(Combat.Grove.find("invisibility", key)) < seconds:
		var veil := Combat.Grove.begin("invisibility", key, seconds)
		veil["source"] = key
	_unseen[key] = maxf(unseen_left(key), float(seconds))


## Starts putting on `item_key`, if the leader is carrying it and it is a
## disguise: DISGUISE_SECONDS standing still, shuffling into it, and only then
## is he wearing it. False, and nothing started, when he cannot right now.
func wear(item_key: String) -> bool:
	if wear_refusal() != "" or not disguises().has(item_key) or worn_by(leader_key()) == item_key:
		return false
	_changing_into = item_key
	_change_left = DISGUISE_SECONDS
	var party = scene.get("party")
	_busy_with(party, &"change")
	if party != null:
		_start_shuffle(party)
	return true


## Why the leader could not start putting a disguise on right now, or "".
func wear_refusal() -> String:
	if spotted_by != null:
		return "Too late for that"
	if _changing_into != "":
		return "Already changing"
	if dragging() != null:
		return "Not while dragging a body"
	if _reassuring != null:
		return "Not while talking"
	if _lacing != null:
		return "Not while poisoning"
	return ""


## Whether the leader - or `key`, given one - is doing something nobody innocent
## does - dragging a body, changing into a disguise, or stirring poison into
## somebody's supper - so that any guard who sees him at it is sure of him on the
## spot, rather than growing sure. Only whoever is at it: in co-op, not the other
## player's leader, wherever they are.
func caught_red_handed(key: String = "") -> bool:
	var whose := key if key != "" else leader_key()
	if _dragging != null and whose == _leader_of(_drag_group):
		return true
	return (_changing_into != "" or _lacing != null) and whose == _busy_key


## The disguise being put on right now, or "".
func changing_into() -> String:
	return _changing_into


## Seconds until the disguise being put on is on.
func change_left() -> float:
	return _change_left


## The disguise is on: drawn as whoever it copies from here.
func _finish_change():
	if _changing_into != "":
		_worn[_busy_key] = _changing_into
	_stop_changing()
	# Seen in it from this very frame, so he is drawn in it from this one too.
	_dress_the_party()


## Stops a change part-way - caught at it, say. Nothing is put on.
func _stop_changing():
	_changing_into = ""
	_change_left = 0.0
	if _busy_at == &"change":
		_stop_shuffle(_busy_group)
	_busy_no_more(&"change")


## Shuffling about, turning this way and that, while he changes - a stand-in
## until there is an animation for it.
func _start_shuffle(party):
	var leader: Node2D = party.leader
	if leader == null:
		return
	_stop_shuffle(party)
	_shuffle_left = party.facing_left()
	_shuffle = leader.create_tween().set_loops()
	_shuffle.tween_property(leader, "rotation", deg_to_rad(-7.0), 0.12)
	_shuffle.parallel().tween_property(leader, "scale", Vector2(1.06, 0.94), 0.12)
	_shuffle.tween_property(leader, "rotation", deg_to_rad(6.0), 0.14)
	_shuffle.parallel().tween_property(leader, "scale", Vector2(0.95, 1.05), 0.14)
	_shuffle.tween_callback(_turn_about.bind(leader))
	_shuffle.tween_property(leader, "rotation", 0.0, 0.1)
	_shuffle.parallel().tween_property(leader, "scale", Vector2.ONE, 0.1)


func _turn_about(leader):
	if not is_instance_valid(leader):
		return
	_shuffle_left = not _shuffle_left
	leader.set_facing(_shuffle_left)


func _stop_shuffle(party):
	if _shuffle != null and _shuffle.is_valid():
		_shuffle.kill()
	_shuffle = null
	var leader = party.leader if party != null and is_instance_valid(party) else null
	if leader != null and is_instance_valid(leader):
		leader.rotation = 0.0
		leader.scale = Vector2.ONE
		leader.set_facing(party.facing_left())


## Why the leader could not hide right now, or "" when they could.
func hide_refusal() -> String:
	var key = leader_key()
	if worn_by(key) == "":
		return "Already out of sight"
	var party = scene.get("party")
	var sprite = party.sprite_for(key) if party != null else null
	if sprite != null:
		var tile = tile_of(sprite.global_position)
		for guard in guards:
			if is_instance_valid(guard) and sees(guard, tile):
				return "Can't hide while %s can see him" % _name_of(guard)
	return ""


## Takes the leader's disguise off and puts them back to sneaking, if nobody
## is looking. False, and nothing changed, when somebody is. Not called hide(),
## which is every Node2D's own and means "stop drawing".
func hide_again() -> bool:
	if spotted_by != null or hide_refusal() != "":
		return false
	_worn.erase(leader_key())
	_seeming.erase(leader_key())
	Combat.Grove.records().erase(Combat.Grove.find(SEEMING, leader_key()))
	return true


## --- Invisibility ---
##
## A spell cast through an outside gate (Iris) that hides whoever the caster
## chooses - all of the party or some of it, at one casting each - from every
## eye for its Outside Seconds, each on a clock of their own. A nose is not
## fooled: hounds smell them as ever (can_perceive). Whoever does something to
## a guard - takes him down, lifts from or slips into his pockets, darts him,
## has a word, springs an ambush, which is always whoever leads - is seen again
## (_seen_again); the rest stay hidden.

## Party member key -> seconds they have left unseen.
var _unseen := {}


## The spell the party could go invisible with and who would cast it -
## {"skill", "caster"} - or {} when nobody on the map knows one. Somebody with
## castings enough for `wanted` of them, by preference.
func invisibility_spell(wanted: int = 1) -> Dictionary:
	var found := {}
	for someone in _party_standing():
		for skill_key in Campaign.outside_spells(someone.key):
			var skill: SkillDefinition = SkillDatabase.skills[skill_key]
			if not skill.all_effects().any(func(effect): return effect != null and effect.type == EffectDefinition.EffectType.INVISIBLE):
				continue
			var spell := {"skill": skill_key, "caster": someone.key}
			if Campaign.outside_gates_left(someone.key)[skill.outside_gate] >= wanted:
				return spell
			if found.is_empty():
				found = spell
	return found


## Everybody on the map who is not invisible already, leader first.
func could_go_invisible() -> Array:
	var keys := []
	for someone in _party_standing():
		if not unseen(someone.key):
			keys.append(someone.key)
	return keys


## What hiding `keys` costs - everybody who could be, when none are named: a
## casting each.
func invisibility_cost(keys: Array = []) -> int:
	return (keys if not keys.is_empty() else could_go_invisible()).size()


## Why `keys` - everybody who could be, when none are named - could not be made
## invisible right now, or "" when they could.
func invisibility_refusal(keys: Array = []) -> String:
	var who: Array = keys if not keys.is_empty() else could_go_invisible()
	var spell := invisibility_spell(who.size())
	if spell.is_empty():
		return "Nobody here knows a spell to hide the party"
	if who.is_empty():
		return "Everybody is invisible already"
	for key in who:
		if unseen(key):
			return "%s is invisible already" % _display_name(key)
	var skill: SkillDefinition = SkillDatabase.skills[spell.skill]
	var left: int = Campaign.outside_gates_left(spell.caster)[skill.outside_gate]
	if left < who.size():
		return "%s needs %d castings of %s - one for each of them - and has %d" % [
			_display_name(spell.caster), who.size(), Stats.short_outside_gate_name(skill.outside_gate), left]
	return ""


## Casts it on `keys` - everybody who could be, when none are named - each
## unseen for the spell's Outside Seconds. False, and nothing spent, when it
## can't be.
func go_invisible(keys: Array = []) -> bool:
	var who: Array = keys if not keys.is_empty() else could_go_invisible()
	if spotted_by != null or invisibility_refusal(who) != "":
		return false
	if scene.has_method("is_holding") and scene.is_holding():
		return false
	# Chosen on a puppet's screen, cast on the host's map (Net).
	if puppet:
		Net.do_on_host("invisible", [who])
		return true
	var spell := invisibility_spell(who.size())
	var skill: SkillDefinition = SkillDatabase.skills[spell.skill]
	if not Campaign.spend_outside_gate(spell.caster, skill.outside_gate, who.size()):
		return false
	for key in who:
		_unseen[key] = float(skill.outside_seconds)
		var veil := Combat.Grove.begin("invisibility",key,skill.outside_seconds)
		veil["source"] = spell.caster
	if scene.has_method("log_message"):
		scene.log_message("[color=yellow]%s[/color] casts %s through the %s, and %s fade%s from sight.\n" % [
			_display_name(spell.caster), skill.name, Stats.outside_gate_name(skill.outside_gate),
			" and ".join(who.map(_display_name)), "s" if who.size() == 1 else ""])
	OutsideMoves.sound(scene, spell.caster, skill)
	return true


## Whether `key` - whoever leads, when not named - is invisible right now.
func unseen(key: String = "") -> bool:
	return unseen_left(key) > 0.0


## Seconds `key` - whoever leads, when not named - has left unseen.
func unseen_left(key: String = "") -> float:
	return _unseen.get(key if key != "" else leader_key(), 0.0)


## Whether anybody in the party is invisible right now.
func anyone_unseen() -> bool:
	return not _unseen.is_empty()


## The clock ticking down, a second at a time.
func _wear_off_invisibility(delta: float):
	for key in _unseen.keys():
		if not Combat.Grove.find("invisibility",key).is_empty():
			continue
		_unseen[key] -= delta
		if _unseen[key] <= 0.0:
			_unseen.erase(key)
			if scene.has_method("log_message"):
				scene.log_message("[color=yellow]%s[/color]'s invisibility wears off.\n" % _display_name(key))


## --- Tethers, out of a fight ---
##
## A tethered move used on a map frays by OutsideMoves.TETHER_PER_SECOND a second, and is
## over when it has (the designer, 2026-11-05), which is what OutsideMoves.seconds_of
## makes the move last. One to a character, as in a fight: tying another ends what they
## held. Shown under their portrait (combat_ui.show_outside_tethers). A right click on what it holds, or
## on whoever holds it, ends it, as in a fight (Combat "Letting go of a tether"): another player's only
## if they agree.

## key -> {"name", "bar", "max", "ends", "where"} - on a joiner's map, as the host says, "tile" for "where".
var outside_tethers := {}


## `key` holds `skill` on a tether; `ends` undoes what it did, should they let it go early, and `where`
## is the Node2D it holds on the map.
func tie_outside(key: String, skill: SkillDefinition, ends: Callable, where: Node2D = null):
	var held: Dictionary = outside_tethers.get(key, {})
	if not held.is_empty():
		if held.has("uid"):
			Combat.Grove.release(key)
		if held.get("ends",Callable()).is_valid():
			held.ends.call()
		if scene.has_method("log_message"):
			scene.log_message("[color=yellow]%s[/color] lets go of %s for %s.\n" % [_display_name(key), held.name, skill.name])
	outside_tethers[key] = {"name": skill.name, "bar": float(skill.tether_strength), "max": float(skill.tether_strength), "ends": ends, "where": where}
	_show_outside_tethers()


## The tile what `key` holds is on, or NO_TILE.
func _tether_tile(key: String) -> Vector2i:
	var held: Dictionary = outside_tethers.get(key, {})
	if held.has("tile"):
		return held.tile
	var where = held.get("where")
	return tile_of(where.global_position) if where != null and is_instance_valid(where) else NO_TILE


## Whoever holds something on a tether that is on `tile`, or who stands there themselves.
func tethers_on(tile: Vector2i) -> Array:
	var found := []
	var party = scene.get("party")
	for key in outside_tethers:
		var sprite = party.sprite_for(key) if party != null else null
		if _tether_tile(key) == tile or (sprite != null and tile_of(sprite.global_position) == tile):
			found.append(key)
	return found


## Whether a tether has hold of what the pointer is on (Coop lets that click through).
func tether_under_pointer() -> bool:
	return not tethers_on(tile_of(get_global_mouse_position())).is_empty()


## A right click from `player` on `tile`. True when there was something there to end.
func offer_letting_go(tile: Vector2i, player: int, at: Vector2) -> bool:
	var keys := tethers_on(tile)
	if keys.is_empty():
		return false
	var choice := TetherChoice.new()
	choice.at = at
	choice.player = player if Coop.on() and not Coop.networked else -1
	for key in keys:
		var asks: bool = Coop.on() and player >= 0 and Coop.controller_of(key) != player
		choice.entries.append(("Ask %s to end %s" % [Coop.name_of(Coop.controller_of(key)), outside_tethers[key].name]) if asks else "End %s" % outside_tethers[key].name)
		if outside_tethers[key].get("rest",false):
			choice.entries[-1] += "   ·   " + _display_name(key)
			continue
		var left := Combat.Grove.remaining(outside_tethers[key]) if outside_tethers[key].has("uid") else float(outside_tethers[key].bar) / OutsideMoves.TETHER_PER_SECOND
		choice.entries[-1] += "   ·   %s   ·   %s left" % [_display_name(key), StealthBar.clock(left)]
	choice.chosen.connect(func(index: int): ask_to_let_go_outside(keys[index], player))
	add_child(choice)
	return true


## `player` wants what `key` holds ended: at once if it is theirs, or else put to whoever it is.
func ask_to_let_go_outside(key: String, player: int):
	if not outside_tethers.has(key):
		return
	var asked := Coop.controller_of(key)
	var spell: String = outside_tethers[key].name
	if not Coop.on() or player < 0 or asked == player:
		if puppet:
			Net.do_on_host("let_go", [key])
		else:
			let_go_outside(key)
		return
	if not Coop.is_local(asked):
		Net.ask_to_let_go(["map", key], _display_name(key), spell, player, asked)
		return
	var request := TetherRequest.new()
	request.asker = player
	request.asked = asked
	request.holder_name = _display_name(key)
	request.spell_name = spell
	request.answered.connect(func(yes: bool):
		if scene.has_method("log_message"):
			scene.log_message(("[color=lightgreen]%s agrees[/color] to end %s.\n" if yes else "%s keeps %s up.\n") % [Coop.name_of(asked), spell])
		if yes:
			let_go_outside(key))
	add_child(request)


## What `key` holds on a tether ends now.
func let_go_outside(key: String):
	var held: Dictionary = outside_tethers.get(key, {})
	if held.is_empty():
		return
	outside_tethers.erase(key)
	if held.has("uid"):
		Combat.Grove.release(key)
	if held.get("ends", Callable()).is_valid():
		held.ends.call()
	if scene.has_method("log_message"):
		scene.log_message("[color=yellow]%s[/color] lets go of %s.\n" % [_display_name(key), held.name])
	_show_outside_tethers()


func _fray_outside(delta: float):
	# On a joiner the host says how they stand.
	if outside_tethers.is_empty() or puppet:
		return
	for key in outside_tethers.keys():
		var held: Dictionary = outside_tethers[key]
		if held.has("uid"):
			continue
		held.bar -= OutsideMoves.TETHER_PER_SECOND * delta
		if held.bar <= 0.0:
			outside_tethers.erase(key)
			if scene.has_method("log_message"):
				scene.log_message("[color=yellow]%s[/color]'s tether to %s wears through.\n" % [_display_name(key), held.name])
	_show_outside_tethers()


func _show_outside_tethers():
	var hud = scene.get("game_ui")
	if hud != null and hud.has_method("show_outside_tethers"):
		hud.show_outside_tethers(outside_tethers)


## --- The Company Unseen ---
##
## Prometheus's spell through the Gates of Mnemosyne (the designer, 2026-11-05): for as
## long as it lasts everybody but Cyrus is invisible (_unseen, so only a magic sensor or a
## nose finds them), they all walk in his group, and guards' eyes reach no further than
## COMPANY_SIGHT_TILES. In co-op whoever does not play Cyrus has the familiar, if it is
## out or called meanwhile (FamiliarKeeper.steerer_now); who steers whom goes back as
## it ends. PROPOSAL: the 60 seconds and the reach.

const COMPANY_HEAD := "cyrus"
const COMPANY_SIGHT_TILES := 6.0
var company_left := 0.0
## Who steered whom before it began, and whoever does not play Cyrus - who has the familiar.
var _company_steering := {}
var company_other := -1


## Who steers whom once the company is over, which is what a save has (Campaign.snapshot).
func steering() -> Dictionary:
	return Campaign.controllers if _company_steering.is_empty() else _company_steering


## Whoever steered whom before the company does again. The map left with it under way - caught, through a door, by the menu - it goes
## no further, and nobody here is told, since the map is going: the fight, or wherever they come out, begins with it so.
func leave_the_company():
	if Coop.on() and not _company_steering.is_empty():
		Campaign.controllers = _company_steering
		# The Hound called meanwhile goes with whoever called it.
		var hound := Combat.Grove.find("kindled_hound")
		if Campaign.party_order.has("kindled_hound") and not hound.is_empty() and not Campaign.controllers.has("kindled_hound"):
			Campaign.controllers["kindled_hound"] = Coop.controller_of(hound.owner)
	_company_steering = {}


func company_on() -> bool:
	return company_left > 0.0


## Why it cannot be begun now, or "".
func company_refusal() -> String:
	if company_on():
		return "It holds already"
	if not Campaign.party_order.has(COMPANY_HEAD) or not Campaign.is_alive(COMPANY_HEAD):
		return "They need Cyrus to follow"
	return ""


func begin_company(seconds: float):
	company_left = seconds
	for member in Campaign.party_members():
		if member.key != COMPANY_HEAD:
			_unseen[member.key] = seconds
	# All of them, those told to stay put included.
	if scene.has_method("call_in_stayers"):
		scene.call_in_stayers()
	Campaign.set_leader(COMPANY_HEAD)
	company_other = -1
	if Coop.on():
		var theirs: int = Coop.controller_of(COMPANY_HEAD)
		for id in Coop.players.size():
			if id != theirs:
				company_other = id
		_company_steering = Campaign.controllers.duplicate()
		for key in Campaign.party_order:
			if theirs <= 0:
				Campaign.controllers.erase(key)
			else:
				Campaign.controllers[key] = theirs
		Coop.players_changed.emit()
		# The familiar, if out, is the other player's now.
		var keeper = scene.get("familiar_keeper")
		if keeper != null and keeper.familiar != null and company_other >= 0:
			keeper.take_control(true, company_other)
	_world_version += 1
	_seen_key.clear()


func _company_goes_on(delta: float):
	if company_left <= 0.0:
		return
	company_left -= delta
	if company_left > 0.0:
		return
	company_left = 0.0
	var shared := Coop.on() and not _company_steering.is_empty()
	leave_the_company()
	if shared:
		Coop.players_changed.emit()
	company_other = -1
	_world_version += 1
	_seen_key.clear()
	if scene.has_method("log_message"):
		scene.log_message("[color=yellow]The company[/color] goes its own ways again, and the guards' eyes clear.\n")


## `key` - whoever leads, who is who does things to guards, when not named -
## did something to a guard, and can be seen again.
func _seen_again(key: String = ""):
	if key == "":
		key = leader_key()
	if not unseen(key):
		return
	_unseen.erase(key)
	Combat.Grove.records().erase(Combat.Grove.find("invisibility",key))
	if scene != null and scene.has_method("log_message"):
		scene.log_message("[color=yellow]%s[/color] flickers back into sight.\n" % _display_name(key))


func _display_name(key: String) -> String:
	return Campaign.display_name_of(key)


## The bar along the top, which opens the choice of who to hide.
func stealth_bar() -> StealthBar:
	return _bar


## --- Hiding the HUD ---
##
## The Hide UI key (ExplorationScene.set_ui_hidden): the bar, the objectives and
## the prompts over people's heads go; the guards' cones and meters, drawn in the
## world, the edge arrows and the familiar's frame stay, since play leans on them.

## Whether the player has the HUD hidden.
var ui_hidden := false


func set_ui_hidden(on: bool):
	ui_hidden = on
	if _bar != null and is_instance_valid(_bar):
		_bar.visible = not on


## --- Moves outside a fight, on guards (OutsideMoves) ---
##
## A move used on a map lands on the guard the pointer is on, if it can, or
## else the nearest one it can: on show, in the move's reach by the fight's count
## (across plus along), with a clear line for a move that needs one. Blind, Scare
## and Confuse put him in a spellbound mood (Guard.SPELLBOUND) - seeing nothing,
## drawn off by nothing - for its seconds; Read finds out his round; Switch Off
## Magic stills a ward or a sensor (Guard.switch_off). A damaging move is aimed, and
## if it catches anybody the fight opens with it (strike, build_fight's "opener").
## The designer, 2026-10-26; the numbers are PROPOSAL test values.

## How far a scared guard runs, and how fast; how far a bewildered one wanders,
## and how slowly.
const FLEE_TILES := 6.0
const FLEE_PACE := 1.6
const WANDER_TILES := 3.0
const WANDER_PACE := 0.5

## The opening blow of the ambush being sprung - {key, move, guard} - or {}.
var _opener := {}
## The object a breakable wall is in a fight (data/objects/).
const BREAKABLE_WALL := "breakable_wall"
## What a shut door is in a fight on the map's own ground (data/objects/door.tres).
const DOOR := "door"


## The guard the pointer is on, or null - for another machine's player, their
## press done here, the one their pointer was on there (Net.pointed_guard).
func hovered_guard() -> Guard:
	if Net.pointing_afar():
		return Net.pointed_guard(self)
	return _hovered if is_instance_valid(_hovered) else null


## Whether `guard` is within `skill`'s reach of the leader: on show, near enough
## by the fight's count, and in a clear line for a move that needs one.
func in_reach_of(skill: SkillDefinition, guard) -> bool:
	if not is_instance_valid(guard) or guard.knocked_out or _stashed.has(guard) or not guard_shown(guard):
		return false
	var party = scene.get("party") if scene != null else null
	if party == null or party.leader == null:
		return false
	var from := tile_of(party.leader.global_position)
	var to := tile_of(guard.global_position)
	var gap := absi(to.x - from.x) + absi(to.y - from.y)
	if gap > maxi(skill.max_range, 1) or gap < skill.min_range:
		return false
	return not skill.respects_blocking or gap <= 1 or sight.clear(from, to)


## The guard `skill` would land on: the one pointed at, if `fits` him, or else
## the nearest it can reach who does - or null.
func move_target(skill: SkillDefinition, fits: Callable) -> Guard:
	var pointed := hovered_guard()
	if pointed != null and in_reach_of(skill, pointed) and fits.call(pointed):
		return pointed
	var party = scene.get("party")
	var best: Guard = null
	var best_gap := INF
	for guard in guards:
		if not in_reach_of(skill, guard) or not fits.call(guard):
			continue
		var gap: float = guard.global_position.distance_to(party.leader.global_position)
		if gap < best_gap:
			best = guard
			best_gap = gap
	return best


## Whether a spell could take hold of `guard`: awake, somebody who walks about,
## and not under one already.
func can_spellbind(guard) -> bool:
	return is_instance_valid(guard) and not guard.knocked_out and guard.moves() and not guard.mood in Guard.SPELLBOUND


## Puts `guard` in `mood` (one of Guard.SPELLBOUND) for `seconds` - from `by`,
## who casts it, or the leader: struck blind where he stands, scared off away
## from them, or wandering. The leader is seen again, if invisible.
func spellbind(guard: Guard, mood: Guard.Mood, seconds: float, by: String = ""):
	_seen_again()
	var party = scene.get("party")
	var caster = party.sprite_for(by) if by != "" else null
	var from: Vector2 = (caster if caster != null else party.leader).global_position
	match mood:
		Guard.Mood.FRIGHTENED:
			guard.send_on_errand(mood, _ground_toward(guard.global_position, guard.global_position - from, FLEE_TILES),
				seconds, Callable(), Callable(), FLEE_PACE)
		Guard.Mood.BEWILDERED:
			var way := Vector2.RIGHT.rotated(randf() * TAU)
			guard.send_on_errand(mood, _ground_toward(guard.global_position, way, WANDER_TILES),
				seconds, Callable(), Callable(), WANDER_PACE)
		_:
			guard.send_on_errand(mood, guard.global_position, seconds)
	_seen_key.erase(guard)


## The furthest walkable point up to `tiles` from `at` the way `way` points, or
## `at` itself.
func _ground_toward(at: Vector2, way: Vector2, tiles: float) -> Vector2:
	if way.length() < 0.01:
		way = Vector2.RIGHT
	var step := floori(tiles)
	while step >= 1:
		var there := at + way.normalized() * Grid.tiles(step)
		if scene.has_method("is_walkable") and scene.is_walkable(there):
			return there
		step -= 1
	return at


## How far a beckoning light leads a guard, and how fast he follows it (Beckoning Light; PROPOSAL).
const BECKON_TILES := 6.0
const BECKON_PACE := 0.6


## A light beckons `guard` (Beckoning Light, the designer, 2026-11-07, through the Gates of Iris): he follows it away
## from whoever cast it, his eyes on nothing else, and stands there off his guard until it fades.
func beckon(guard: Guard, seconds: float, by: String = ""):
	_seen_again()
	var party = scene.get("party")
	var caster = party.sprite_for(by) if by != "" else null
	var from: Vector2 = (caster if caster != null else party.leader).global_position
	# Straight away from her, or as near to that as the ground allows: whichever way takes him furthest from her.
	var away: Vector2 = guard.global_position - from
	var best: Vector2 = guard.global_position
	for turn in [0.0, 0.5, -0.5, 1.0, -1.0, 1.5, -1.5]:
		var there := _ground_toward(guard.global_position, away.rotated(turn), BECKON_TILES)
		if there.distance_to(from) > best.distance_to(from) + 1.0:
			best = there
	guard.send_on_errand(Guard.Mood.BEWILDERED, best, seconds, Callable(), Callable(), BECKON_PACE)
	_seen_key.erase(guard)


## A word put into `guard`'s head (Suggestion): off to the far end of the place, his mind on it.
func suggest_to(guard: Guard, seconds: float):
	_seen_again()
	guard.send_on_errand(Guard.Mood.REPORTING, _march_point([guard]), seconds)
	_seen_key.erase(guard)


## --- Detect Magic ---
##
## Alithia's (the designer, 2026-11-07: "detect magic (make the duration 5 minutes)"): for its seconds
## every ward, magic sensor and magical trap on the map is on show, walls or not, with a ring round it.
## In a fight it is the condition's (ConditionDefinition.sees_magic).

const MAGIC_RING := Color(0.72, 0.5, 1.0, 0.85)
var detect_magic_left := 0.0
var _magic_seen: Node2D = null


func begin_detecting(seconds: float):
	detect_magic_left = maxf(detect_magic_left, seconds)
	_show_the_magic()


func _show_the_magic():
	if _magic_seen != null and is_instance_valid(_magic_seen):
		return
	_magic_seen = _MagicSeen.new()
	_magic_seen.watch = self
	add_child(_magic_seen)


class _MagicSeen extends Node2D:
	var watch = null

	func _ready():
		z_as_relative = false
		z_index = ExplorationParty.PARTY_Z_TOP

	func _process(delta):
		if watch == null or not is_instance_valid(watch) or watch.detect_magic_left <= 0.0:
			queue_free()
			return
		queue_redraw()

	func _draw():
		var breath := 0.75 + 0.25 * sin(Time.get_ticks_msec() / 1000.0 * 3.0)
		var colour: Color = Color(MAGIC_RING, MAGIC_RING.a * breath)
		var tile := float(Grid.TILE_SIZE)
		for guard in watch.guards:
			if is_instance_valid(guard) and (guard.kind == Guard.Kind.WARD or guard.kind == Guard.Kind.SENSOR):
				draw_arc(to_local(guard.global_position), tile * 0.5, 0.0, TAU, 32, colour, 5.0)
		var traps = watch.scene.get("_traps")
		if traps != null:
			for trap in traps:
				if is_instance_valid(trap) and trap.armed:
					draw_arc(to_local(trap.global_position), tile * 0.5, 0.0, TAU, 32, colour, 5.0)


## The party has found out `guard`'s round (Read).
func learn_route(guard: Guard):
	Campaign.set_flag(ROUTE_TOLD + _id_of(guard))


## Stills `guard` - a ward, a sensor - for `seconds` (Switch Off Magic).
func still(guard: Guard, seconds: float):
	_seen_again()
	guard.switch_off(seconds)
	_seen_key.erase(guard)


## Whether a readied damaging move could go off at `guard`: one who fights and
## has no idea anybody is about.
func can_open_on(guard) -> bool:
	return can_be_struck(guard) and _unaware(guard)


## Whether something aimed could catch `guard`: somebody who would fight, standing up and to be got at.
func can_be_struck(guard) -> bool:
	return is_instance_valid(guard) and not guard.knocked_out and guard.fights() and not _stashed.has(guard) \
		and CombatantDatabase.combatants.has(guard.combatant_key)


## `key`'s `move`, aimed at `aim`, has caught `struck` (the first of them is who the fight is sprung on):
## the fight starts as an ambush does (F), with every one of them in it from the start, and before the
## first turn it lands on them (Combat "An ambush's opening blow"). Whoever had noticed nothing is caught
## off guard too (Combat "Caught off guard"). False, and nothing done, when it can't be.
func strike(struck: Array, key: String, move: String, aim: Vector2i) -> bool:
	if struck.is_empty() or ambush_refusal() != "" or (scene.has_method("is_holding") and scene.is_holding()):
		return false
	_opener = {"key": key, "move": move, "guard": _id_of(struck[0]), "aim_offset": aim - tile_of(struck[0].global_position), "hit": struck.map(func(guard): return _id_of(guard))}
	_seen_again()
	_caught_by(struck[0], true)
	return true


## A trap that bursts (OutsideMoves.Trap) has gone off under `stepper`. With anybody in the burst who
## fights, the fight starts and it lands on them first. With nobody, whoever stepped on it is only
## down. False if it is too late for anything.
func trap_goes_off(trap, stepper) -> bool:
	if spotted_by != null:
		return false
	var at: Vector2i = tile_of(trap.global_position)
	var caught := []
	if can_be_struck(stepper):
		caught.append(stepper)
	for guard in guards:
		if guard != stepper and can_be_struck(guard):
			var tile: Vector2i = tile_of(guard.global_position)
			if absi(tile.x - at.x) + absi(tile.y - at.y) <= trap.burst_tiles and (not sight.stops_sight(tile)) and sight.clear(at, tile):
				caught.append(guard)
	if caught.is_empty():
		return caught_in_trap(stepper)
	_opener = {"key": trap.key, "move": trap.move, "guard": _id_of(caught[0]), "aim_offset": at - tile_of(caught[0].global_position), "hit": caught.map(func(guard): return _id_of(guard)), "trap": true}
	if scene.has_method("log_message"):
		scene.log_message("[color=yellow]%s[/color] walks on to %s!\n" % [_name_of(stepper), OutsideMoves.definition_of(trap.move).name])
	_caught_by(caught[0], true)
	return true


## The middle of `tile`, on the map.
func _tile_centre_of(tile: Vector2i) -> Vector2:
	return _tile_map.to_global(_tile_map.map_to_local(tile))


## A hiding spot made by a spell (Illusory Cover) is on the map: hidden in like
## any other, gone when the time is up - unless a body is in it (GroveMap.in_step).
func spot_laid(spot: HidingSpot):
	if not _hiding_spots.has(spot):
		_hiding_spots.append(spot)


func spot_fades(spot: HidingSpot):
	_hiding_spots.erase(spot)
	if scene != null and scene.has_method("log_message"):
		scene.log_message("The illusory cover fades.\n")


## --- Caltrops underfoot ---
##
## A guard who walks onto Caltrops lying on the map (Campaign.strewn, StrewnPatch) stops to pull them out: HOBBLE_SECONDS
## of seeing nothing else (Guard.Mood.HOBBLED), and his cry turns whoever is near to him. Once for each time they are strewn: after
## that he knows where they lie. Nobody is hurt by it, since nothing has health on a map. PROPOSAL.
const HOBBLE_SECONDS := 8.0
const HOBBLE_CRY_TILES := 4.0
## Who has trodden on the ones lying there now, and which those are.
var _trodden := {}
var _trodden_of := 0


func _caltrops_underfoot():
	var lying: Dictionary = Campaign.strewn
	if lying.is_empty() or lying.map != Campaign.current_map:
		_trodden_of = 0
		return
	if _trodden_of != hash(lying.at):
		_trodden_of = hash(lying.at)
		_trodden.clear()
	for guard in guards:
		if not is_instance_valid(guard) or _trodden.has(guard) or guard.knocked_out or not guard.moves() or guard.mood in Guard.ABSORBED \
				or not tile_of(guard.global_position) in lying.tiles:
			continue
		_trodden[guard] = true
		guard.send_on_errand(Guard.Mood.HOBBLED, guard.global_position, HOBBLE_SECONDS)
		_seen_key.erase(guard)
		if scene.has_method("log_message"):
			scene.log_message("[color=yellow]%s[/color] treads on the caltrops, and stops to pull them out.\n" % _name_of(guard))
		make_noise(guard.global_position, HOBBLE_CRY_TILES, false)


## A trap laid on a map (OutsideMoves) has `guard`: down where he stands, a body
## like any other - and heard, as a takedown is.
func caught_in_trap(guard) -> bool:
	if not is_instance_valid(guard) or guard.knocked_out or not guard.moves() or spotted_by != null:
		return false
	guard.knock_out()
	guard_hit(guard)
	suspicion[guard] = 0.0
	_bodies[guard] = false
	guard.visible = true
	stats.takedowns += 1
	if scene.has_method("log_message"):
		scene.log_message("[color=yellow]%s[/color] walks into the trap, and is down.\n" % _name_of(guard))
	make_noise(guard.global_position, TAKEDOWN_NOISE_TILES, true)
	_witnesses(guard.global_position)
	return true


## --- Readied, out of a fight (OutsideMoves "Readied, out of a fight") ---

## The violet a readied area is drawn in, as in a fight.
const READIED_EDGE := Color(0.62, 0.45, 0.95, 0.7)
const NO_TILE := Vector2i(-99999, -99999)

## Party key -> {move, trigger, centre, area (tile -> true), watched (Guard),
## near (guards in reach last frame)}.
var readied_outside := {}
## What waits for its area to be marked with a click: {key, move}, or {}.
var marking_ready := {}


## Why `key` could not ready `move` for `trigger` now - around `centre` for an
## area, on `watched` for a guard being hit - or "".
func ready_refusal(key: String, move: String, trigger: int, centre: Vector2i = NO_TILE, watched: Guard = null) -> String:
	var skill: SkillDefinition = OutsideMoves.definition_of(move)
	if skill == null or not OutsideMoves.can_ready(skill):
		return "Only a move that lands on a guard can be readied out here"
	if readied_outside.has(key):
		return "%s has %s readied already" % [_display_name(key), OutsideMoves.definition_of(readied_outside[key].move).name]
	if spotted_by != null:
		return "Too late for that"
	if not trigger in OutsideMoves.READY_TRIGGERS:
		return "Choose what it waits for"
	var party = scene.get("party")
	var sprite = party.sprite_for(key) if party != null else null
	if sprite == null:
		return "%s is not here" % _display_name(key)
	var from := tile_of(sprite.global_position)
	if trigger == SkillDefinition.Trigger.ENTERS_AREA:
		if centre == NO_TILE:
			return "Choose where the area goes"
		if centre == from:
			return "Point it away from %s" % _display_name(key)
		if not sight.clear(from, centre):
			return "%s can't see there" % _display_name(key)
	if trigger == SkillDefinition.Trigger.HIT_IN_SIGHT:
		if watched == null or not is_instance_valid(watched) or watched.knocked_out:
			return "Choose who to watch"
		if not sight.clear(from, tile_of(watched.global_position)):
			return "%s can't see %s" % [_display_name(key), _name_of(watched)]
	if skill.spell_slot_level > 0:
		# An ambush's opener is paid in the fight, out of what that starts with.
		if OutsideMoves.use_of(skill) == OutsideMoves.Use.AMBUSH:
			return OutsideMoves.cannot_open_with(key, skill)
		return OutsideMoves.cannot_pay(key, skill)
	return ""


## Readies it (ready_refusal), the gate spent now - an ambush's opener is paid
## in the fight. False, and nothing spent, when it can't be.
func ready_outside(key: String, move: String, trigger: int, centre: Vector2i = NO_TILE, watched: Guard = null) -> bool:
	if ready_refusal(key, move, trigger, centre, watched) != "":
		return false
	# Pointed and chosen on a puppet's screen, readied on the host's map (Net).
	if puppet:
		Net.do_on_host("ready", [key, move, trigger, centre, _id_of(watched) if watched != null else ""])
		return true
	var skill: SkillDefinition = OutsideMoves.definition_of(move)
	var paid := {}
	if OutsideMoves.use_of(skill) != OutsideMoves.Use.AMBUSH:
		paid = OutsideMoves.pay(key, skill)
	var area := {}
	if trigger == SkillDefinition.Trigger.ENTERS_AREA:
		var party = scene.get("party")
		area = ready_cone(tile_of(party.sprite_for(key).global_position), centre)
	readied_outside[key] = {"move": move, "trigger": trigger, "centre": centre, "area": area, "watched": watched,
		"near": _guards_in_reach(key, skill)}
	readied_outside[key]["inside"] = _guards_in(area)
	var when: String = {SkillDefinition.Trigger.ENTERS_REACH: "a guard steps into its reach",
		SkillDefinition.Trigger.ENTERS_AREA: "a guard steps into the cone",
		SkillDefinition.Trigger.HIT_IN_SIGHT: "%s is hit" % (_name_of(watched) if watched != null else "")}[trigger]
	if scene.has_method("log_message"):
		scene.log_message("[color=yellow]%s[/color] readies %s%s - for when %s.\n" % [_display_name(key), skill.name, OutsideMoves.paid_through(paid), when])
	queue_redraw()
	return true


## A readied area is a great cone out of whoever readied it, towards where they
## pointed, over what they see from there (the designer, 2026-10-29) - as in a
## fight (Combat.READY_CONE_TILES): tile -> true.
func ready_cone(from: Vector2i, towards: Vector2i) -> Dictionary:
	var cone := {}
	var delta := towards - from
	var way := (Vector2i.RIGHT if delta.x >= 0 else Vector2i.LEFT) if absi(delta.x) >= absi(delta.y) \
		else (Vector2i.DOWN if delta.y >= 0 else Vector2i.UP)
	var across := Vector2i(-way.y, way.x)
	for step in range(1, Combat.READY_CONE_TILES + 1):
		for offset in range(-(step - 1), step):
			var tile := from + way * step + across * offset
			if not sight.stops_sight(tile) and sight.clear(from, tile):
				cone[tile] = true
	# Whatever way it leans, the tile pointed at is in it.
	if towards != from and not sight.stops_sight(towards) and sight.clear(from, towards):
		cone[towards] = true
	return cone


## Lets `key`'s readied move go, saying why.
func drop_ready(key: String, why: String):
	if not readied_outside.has(key):
		return
	var skill: SkillDefinition = OutsideMoves.definition_of(readied_outside[key].move)
	readied_outside.erase(key)
	queue_redraw()
	if scene.has_method("log_message"):
		scene.log_message("[color=yellow]%s[/color]'s readied %s comes to nothing - %s.\n" % [_display_name(key), skill.name, why])


## The guards standing in `area` (tile -> true).
func _guards_in(area: Dictionary) -> Array:
	var inside := []
	for guard in guards:
		if is_instance_valid(guard) and not guard.knocked_out and area.has(tile_of(guard.global_position)):
			inside.append(guard)
	return inside


## The guards `key`'s `skill` reaches from where they stand, in sight.
func _guards_in_reach(key: String, skill: SkillDefinition) -> Array:
	var party = scene.get("party")
	var sprite = party.sprite_for(key) if party != null else null
	var near := []
	if sprite == null:
		return near
	var from := tile_of(sprite.global_position)
	for guard in guards:
		if not is_instance_valid(guard) or guard.knocked_out:
			continue
		var at := tile_of(guard.global_position)
		if absi(at.x - from.x) + absi(at.y - from.y) <= maxi(skill.max_range, 1) and (not skill.respects_blocking or sight.clear(from, at)):
			near.append(guard)
	return near


## Every frame: kept in sight of what it waits for, or lost; and set off.
func _watch_readied():
	if readied_outside.is_empty() or spotted_by != null:
		return
	var party = scene.get("party")
	for key in readied_outside.keys():
		var held: Dictionary = readied_outside[key]
		var skill: SkillDefinition = OutsideMoves.definition_of(held.move)
		var kind := OutsideMoves.use_of(skill)
		var sprite = party.sprite_for(key) if party != null else null
		if sprite == null or not Campaign.is_alive(key):
			drop_ready(key, "they are gone")
			continue
		var from := tile_of(sprite.global_position)
		match held.trigger:
			SkillDefinition.Trigger.ENTERS_AREA:
				if not sight.clear(from, held.centre):
					drop_ready(key, "the marked area is out of sight")
					continue
				# Stepping in - not standing there when it was marked.
				var inside := _guards_in(held.area)
				for guard in inside:
					if not held.inside.has(guard) and OutsideMoves.fits(self, skill, kind, guard):
						readied_outside.erase(key)
						queue_redraw()
						OutsideMoves.fire_readied(scene, key, held.move, guard)
						break
				if readied_outside.has(key):
					held.inside = inside
			SkillDefinition.Trigger.HIT_IN_SIGHT:
				var watched = held.watched
				if watched == null or not is_instance_valid(watched) or not sight.clear(from, tile_of(watched.global_position)):
					drop_ready(key, "%s is out of sight" % (_name_of(watched) if watched != null and is_instance_valid(watched) else "the one watched"))
			SkillDefinition.Trigger.ENTERS_REACH:
				var now := _guards_in_reach(key, skill)
				for guard in now:
					if not held.near.has(guard) and OutsideMoves.fits(self, skill, kind, guard):
						readied_outside.erase(key)
						queue_redraw()
						OutsideMoves.fire_readied(scene, key, held.move, guard)
						break
				if readied_outside.has(key):
					held.near = now


## The party did something to `guard` - `by` whoever, or the leader: whoever
## readied something for when he is hit, with him in sight, lets it go at him.
func guard_hit(guard, by: String = ""):
	if not is_instance_valid(guard):
		return
	var party = scene.get("party")
	for key in readied_outside.keys():
		var held: Dictionary = readied_outside[key]
		if held.trigger != SkillDefinition.Trigger.HIT_IN_SIGHT or held.watched != guard or key == by:
			continue
		var sprite = party.sprite_for(key) if party != null else null
		if sprite == null or not sight.clear(tile_of(sprite.global_position), tile_of(guard.global_position)):
			continue
		readied_outside.erase(key)
		queue_redraw()
		OutsideMoves.fire_readied(scene, key, held.move, guard)


## The next click on the map marks where `move`'s area goes, for `key`.
func mark_ready_area(key: String, move: String):
	marking_ready = {"key": key, "move": move}
	if scene.has_method("log_message"):
		scene.log_message("Click which way the cone points - %s to stop.\n" % Pad.key(&"ui_cancel"))


func _draw_readied():
	for key in readied_outside:
		_draw_cone(readied_outside[key].area)
	# The cone being pointed, while the click that marks it is waited for.
	if not marking_ready.is_empty():
		var party = scene.get("party")
		var sprite = party.sprite_for(marking_ready.key) if party != null else null
		if sprite != null:
			var from := tile_of(sprite.global_position)
			var at := tile_of(_world_at(get_viewport().get_mouse_position()))
			if at != from:
				_draw_cone(ready_cone(from, at))


const READIED_FILL := Color(0.62, 0.45, 0.95, 0.16)


func _draw_cone(area: Dictionary):
	var half := Vector2(Grid.HALF_TILE)
	for tile in area:
		var centre = to_local(_tile_map.to_global(_tile_map.map_to_local(tile)))
		draw_rect(Rect2(centre - half, half * 2.0), READIED_FILL)
		draw_rect(Rect2(centre - half, half * 2.0), READIED_EDGE, false, 3.0)


## A breakable wall gone (ExplorationScene.break_wall): seen through again.
func wall_broken(tile: Vector2i):
	sight.set_shut(tile, false)
	_relight()


## --- The ground, changed (MapChange) ---

## The map's ground under `tiles` has changed while it is watched (ExplorationScene.ground_changed): sight read again there - or all of it,
## the map grown - and, `things` changed too, the doors, lamps, hiding spots, chats, meals and objectives found again. Every guard looks
## afresh.
func ground_changed(tiles: Array, things: bool):
	if _tile_map == null:
		return
	if sight == null or sight.region() != _tile_map.get_used_rect():
		sight = StealthSight.new(_tile_map)
		things = true
	else:
		for tile in tiles:
			sight.retile(tile)
	if things and _map != null:
		_hiding_spots = _map.find_children("*", "HidingSpot", true, false)
		# Nothing out of place that is no longer on the map at all.
		_oddities = _oddities.filter(func(odd): return odd.get("node") == null \
			or (is_instance_valid(odd.node) and (not odd.node is Node or odd.node.is_inside_tree())))
		_collect_world()
		_collect_chats()
		_collect_edibles()
		_collect_objectives()
	_seen_key.clear()
	_relight()


## `guard`, come onto the map as a MapChange comes about: watching from now on, and off to his beat (or off his shift, if it is not his).
func take_on_guard(guard: Guard):
	if guard == null or guards.has(guard) or off_shift.has(guard):
		return
	guards.append(guard)
	suspicion[guard] = 0.0
	var points := []
	for waypoint in guard.patrol:
		var at = Actors.waypoint_position(waypoint)
		if at != null:
			points.append(at)
	guard.start(points, Actors.route)
	guard.puppet = puppet
	if _off_his_shift(guard):
		if puppet:
			guard.visible = false
		else:
			_take_off_shift(guard)
	_world_version += 1


## `guard`, taken off the map by a MapChange: watching no longer, and nothing he was about goes on.
func let_guard_go(guard: Guard):
	if guard == null:
		return
	guards.erase(guard)
	off_shift.erase(guard)
	suspicion.erase(guard)
	if spotted_by == guard:
		spotted_by = null
	guard.end_errand()
	_world_version += 1
	if _carried_light_tiles.has(guard):
		_carried_light_tiles.erase(guard)
		_relight()


## --- Familiar ---
##
## Alithia's Find Familiar (EffectType.FAMILIAR), cast only outside a fight: the
## map's animal (StealthSetup.familiar_form - the rat, when it names none)
## appears beside her, and the player steers it and sees through its eyes
## while the party waits where it stands - rooted, the world going on, so a
## guard can still walk up on them. It is paid through a real World gate
## (Campaign.spend_gate_outside: off the next fight's gates, or straight off a
## dungeon's), the first since a long rest free. Calling, steering, the shoulder
## and letting it go are the map's FamiliarKeeper's (any map has one); what
## guards make of it is here. Swap Leader (Tab) hands control to the party and
## back; Interact (E) sends it to her shoulder; Outside Spell (G) lets it go. It fits through small gaps nobody else does
## (ExplorationScene "Small gaps"), and a flying one goes over what stops only
## walkers.
##
## A watchman, a captain or a ward makes it out only within its form's Noticed
## Within, and turns to look at it; a hound smells it as ever; somebody who is
## nobody's guard takes no notice of an animal. Sure of it, a guard shoos or
## kills it: it is gone, he goes to look where it was, and the map is a little
## more on edge. A magic sensor (Guard.Kind.SENSOR) feels it within Sense Tiles,
## walls or not, and sure of it breaks the spell and sounds: the alert rises a
## level and the nearest guard comes to look. The designer, 2026-10-26.

## The animal for a map that names none.
const DEFAULT_FAMILIAR := FamiliarKeeper.DEFAULT_FORM

## The map's keeper of the familiar (ExplorationScene.familiar_keeper).
var keeper: FamiliarKeeper:
	get:
		return scene.get("familiar_keeper") if scene != null and is_instance_valid(scene) else null
## The familiar, while there is one.
var familiar: Familiar:
	get:
		return keeper.familiar if keeper != null else null
## Whether the player is steering it now, rather than the party.
var controlling: bool:
	get:
		return keeper != null and keeper.controlling
## Who called it.
var familiar_caster: String:
	get:
		return keeper.caster if keeper != null else ""
## Guard -> how sure they are of the familiar, 0 to 1.
var familiar_doubt := {}


## The spell that calls a familiar and who would cast it - {"skill", "caster"}
## - or {} when nobody on the map knows one at the party's level.
func familiar_spell() -> Dictionary:
	return FamiliarKeeper.spell_among(_party_standing().map(func(someone): return someone.key))


## The animal a familiar takes here.
func familiar_form() -> FamiliarForm:
	if setup != null and setup.familiar_form != null:
		return setup.familiar_form
	return scene.familiar_form() if scene != null and scene.has_method("familiar_form") else load(DEFAULT_FAMILIAR)


## Why a familiar could not be called right now, or "" when it could.
func familiar_refusal() -> String:
	if familiar != null:
		return "The familiar is out already"
	var spell := familiar_spell()
	if spell.is_empty():
		return "Nobody here knows a spell to call a familiar"
	if spotted_by != null:
		return "Too late for that"
	if scene.has_method("is_holding") and scene.is_holding():
		return "Not now"
	if dragging() != null or (_busy_at != &"" and _is_mine(_busy_group)):
		return "Not in the middle of something"
	return FamiliarKeeper.cannot_pay(spell.caster, SkillDatabase.skills[spell.skill])


## Calls the familiar beside its caster, through a World casting - the first
## since a long rest free - and hands it the player's control. False, and
## nothing spent, when it can't be.
func summon_familiar() -> bool:
	if familiar_refusal() != "" or keeper == null:
		return false
	# A puppet's map is the host's: it is called there (Net).
	if puppet:
		Net.do_on_host("summon_familiar", [])
		return true
	var spell := familiar_spell()
	var skill: SkillDefinition = SkillDatabase.skills[spell.skill]
	var paid := FamiliarKeeper.pay(spell.caster, skill)
	if paid.is_empty():
		return false
	familiar_doubt.clear()
	keeper.summon(spell.caster, familiar_form())
	if scene.has_method("log_message"):
		scene.log_message("[color=yellow]%s[/color] casts %s%s: a %s answers, and she sees through its eyes.\n" % [
			_display_name(spell.caster), skill.name, FamiliarKeeper.paid_words(paid), familiar.form.name.to_lower()])
	OutsideMoves.sound(scene, spell.caster, skill)
	return true


## Hands the player's control to the familiar (`to_it`) or back to the party.
func take_familiar_control(to_it: bool):
	if keeper != null:
		keeper.take_control(to_it)


## Swaps who the player steers, while there is a familiar. False with none.
func toggle_familiar_control() -> bool:
	return keeper != null and keeper.toggle()


## Lets the familiar go - `why` for the log, or a plain parting.
func dismiss_familiar(why: String = ""):
	if familiar == null:
		return
	if puppet:
		Net.do_on_host("dismiss_familiar", [])
		return
	familiar_doubt.clear()
	keeper.dismiss(why)


## Whether the player is steering the familiar now.
func controlling_familiar() -> bool:
	return keeper != null and keeper.controlling_it()


## Whether `guard` makes out the familiar on `tile`, `near` tiles off: a
## sensor feels it within Sense Tiles, walls or not; a hound smells it within
## Smell Tiles; anybody with eyes sees it only within the form's Noticed Within,
## where he can see at all; somebody who is nobody's guard pays an animal no
## mind.
func feels_familiar(guard: Guard, tile: Vector2i, near: float) -> bool:
	if familiar == null or guard.knocked_out or guard.sees_nothing():
		return false
	if familiar.form.nothing_notices and not (guard.kind == Guard.Kind.SENSOR and familiar.form.resource_path == OutsideMoves.ARCANE_EYE_FORM):
		return false
	match guard.kind:
		Guard.Kind.CIVILIAN:
			return false
		Guard.Kind.SENSOR:
			return near <= guard.sense_tiles
		Guard.Kind.DOG:
			return near <= guard.smell_tiles
	# Tucked into a hiding spot, as anybody can be (can_perceive): only from right
	# beside it (the designer, 2026-11-04: "allow them to hide on the same spots
	# Cyrus can").
	if is_hiding_spot(tile) and near > REACH_TILES:
		return false
	return near <= maxf(familiar.form.noticed_within, REACH_TILES) and _seen.get(guard, {}).has(tile)


## Every guard growing sure of the familiar, or forgetting it - once a frame,
## after the guards have looked about.
func _watch_familiar(delta: float):
	if familiar == null:
		return
	# Theirs to steer, not the party's: kept where they stand while it is.
	keeper.keep_party_rooted()
	var tile := tile_of(familiar.global_position)
	familiar.modulate.a = HIDDEN_ALPHA if is_hiding_spot(tile) else 1.0
	for guard in guards:
		if not is_instance_valid(guard):
			continue
		var near := Vector2(tile - tile_of(guard.global_position)).length()
		var was: float = familiar_doubt.get(guard, 0.0)
		if feels_familiar(guard, tile, near):
			familiar_doubt[guard] = minf(1.0, was + delta * fill_rate(near, false) * (1.0 + ALERT_FILL * alert))
			# Something small moved: he stops and looks - not the dead stop of
			# somebody seen, so he takes up his business again once it is gone.
			if suspicion.get(guard, 0.0) <= 0.0:
				if guard.mood == Guard.Mood.LISTENING:
					guard.last_seen = familiar.global_position
				else:
					guard.hear(familiar.global_position, false)
			if familiar_doubt[guard] >= 1.0:
				_familiar_found(guard)
				return
		elif was > 0.0:
			familiar_doubt[guard] = maxf(0.0, was - DOUBT_FADES * delta)


## `guard` is sure of the familiar. A sensor breaks the spell and sounds; any
## other shoos or kills it and goes to look where it was.
func _familiar_found(guard: Guard):
	var at := familiar.global_position
	var what := familiar.form.name.to_lower()
	var why := ""
	if guard.kind == Guard.Kind.SENSOR:
		raise_alert_level()
		var nearest: Guard = null
		for other in guards:
			if is_instance_valid(other) and other.moves() and other.fights() and not other.knocked_out \
					and (nearest == null or other.global_position.distance_to(at) < nearest.global_position.distance_to(at)):
				nearest = other
		if nearest != null:
			nearest.investigate(at)
		why = "[color=yellow]%s[/color] flares: there is magic about. The %s comes apart - and the map is %s.\n" % [
			_name_of(guard), what, alert_level().to_lower()]
	else:
		raise_alert(ALERT_PER_INVESTIGATION)
		guard.investigate(at)
		why = "[color=yellow]%s[/color] %s the %s - and goes to see what it was about.\n" % [
			_name_of(guard), "chases off" if guard.kind == Guard.Kind.DOG else "kicks out at", what]
	dismiss_familiar(why)


## --- The dash ---


## Dashes the leader DASH_TILES the way the keys are held (or the way they
## face), if the dash is ready. False, and nothing done, when it is not.
func dash() -> bool:
	if spotted_by != null or _dash_cooldown > 0.0 or dash_refusal() != "":
		return false
	if scene.has_method("is_holding") and scene.is_holding():
		return false
	var party = scene.get("party")
	if party == null or not party.dash(party.held_direction(), Grid.tiles(DASH_TILES), DASH_SECONDS):
		return false
	_dash_cooldown = DASH_COOLDOWN
	if puppet:
		# This machine's player's own line, dashing here: the guards who might hear or see it are the host's (dashed_there).
		Net.do_on_host("dash", [party._dash_direction])
		return true
	# Heard, if not seen: guards near enough turn to the sound.
	make_noise(party.leader.global_position, DASH_NOISE_TILES * _rain_hearing(party.leader.global_position), false)
	return true


## Another machine's player dashed `way` on their own map (Net): heard here as any dash is, and seen for one while it lasts.
func dashed_there(way: Vector2):
	var party = scene.get("party") if scene != null else null
	if spotted_by != null or party == null or party.leader == null:
		return
	party.dash_there(way, Grid.tiles(DASH_TILES), DASH_SECONDS)
	make_noise(party.leader.global_position, DASH_NOISE_TILES * _rain_hearing(party.leader.global_position), false)


## Seconds until the dash is ready again; zero when it is.
func dash_cooldown() -> float:
	return _dash_cooldown


func _rest_the_dash(delta: float):
	for player in _dash_rests:
		_dash_rests[player] = maxf(0.0, _dash_rests[player] - delta)


## Whether whoever walks `key` dashes this moment.
func _dashes(key: String) -> bool:
	var group = _group_of(key)
	return group != null and is_instance_valid(group) and group.dashing


## --- The vault (V) ---
##
## Over a tile that stops somebody walking but not somebody flying - a barrel,
## a crate, anything waist-high - to the free tile straight across it. A wall
## stops fliers too, and is not vaulted.

const VAULT_SECONDS := 0.35


## Whether `tile` is something to vault: in the way on foot, clear in the air. Deep water frozen over is neither, whatever is painted
## there: it is walked on (the designer, 2026-12-10, offered a vault at every tile of the ice).
func is_cover(tile: Vector2i) -> bool:
	var data = _tile_map.get_cell_tile_data(0, tile) if _tile_map != null else null
	if data == null or (scene != null and scene.has_method("tile_opened") and scene.tile_opened(tile)):
		return false
	var blocks = data.get_custom_data("Blocks")
	return 0 in blocks and not 1 in blocks


## [the cover, the tile beyond it] for the vault the leader could make right
## now - the way the keys are held, or he faces, first - or [] for none.
func vault_over() -> Array:
	var party = scene.get("party") if scene != null else null
	if party == null or party.leader == null or vault_refusal() != "":
		return []
	var at = tile_of(party.leader.global_position)
	var ways := []
	var held: Vector2 = party.held_direction()
	if held != Vector2.ZERO:
		ways.append(Vector2i(roundi(held.x), 0) if absf(held.x) >= absf(held.y) else Vector2i(0, roundi(held.y)))
	ways.append(Vector2i.LEFT if party.facing_left() else Vector2i.RIGHT)
	ways.append_array([Vector2i.RIGHT, Vector2i.LEFT, Vector2i.DOWN, Vector2i.UP])
	for way in ways:
		var cover: Vector2i = at + way
		var landing: Vector2i = at + way * 2
		if is_cover(cover) and _free_to_land(landing):
			return [cover, landing]
	return []


func _free_to_land(tile: Vector2i) -> bool:
	if not scene.has_method("is_walkable") or not scene.is_walkable(_tile_map.to_global(_tile_map.map_to_local(tile))):
		return false
	for guard in guards:
		# Anybody standing or lying there - not one stuffed out of the way.
		if is_instance_valid(guard) and tile_of(guard.global_position) == tile and not _stashed.has(guard):
			return false
	return true


## Why he could not vault right now, or "".
func vault_refusal() -> String:
	if spotted_by != null:
		return "Too late for that"
	if dragging() != null:
		return "Not while dragging a body"
	if _changing_into != "" and _is_mine(_busy_group):
		return "Not while changing"
	if _lacing != null and _is_mine(_busy_group):
		return "Not while poisoning"
	var party = scene.get("party") if scene != null else null
	if party != null and (party.dashing or party.vaulting):
		return "Already moving"
	return ""


## Hops over the cover beside him to the far side. False, and nothing done,
## when there is none to hop.
func vault() -> bool:
	if scene.has_method("is_holding") and scene.is_holding():
		return false
	var over = vault_over()
	var party = scene.get("party")
	if over.is_empty() or party == null:
		return false
	var landing = _tile_map.to_global(_tile_map.map_to_local(over[1]))
	return party.vault(party.to_local(landing), VAULT_SECONDS)


## Why he could not dash right now, cooldown aside, or "".
func dash_refusal() -> String:
	if dragging() != null:
		return "Not while dragging a body"
	if _changing_into != "" and _is_mine(_busy_group):
		return "Not while changing"
	if _lacing != null and _is_mine(_busy_group):
		return "Not while poisoning"
	return ""


## How much of a guard's meter somebody `tiles` away fills in a second -
## quicker up close, and DASH_NOTICE times quicker while they dash.
func fill_rate(tiles: float, dashing: bool) -> float:
	var seconds = lerpf(SURE_WHEN_CLOSE, SURE_WHEN_FAR, clampf(tiles / FAR_TILES, 0.0, 1.0))
	return (1.0 / seconds) * (DASH_NOTICE if dashing else 1.0)


## --- The map's alert ---


## Puts the map `amount` more on edge, up to fully alarmed.
func raise_alert(amount: float):
	alert = clampf(alert + amount, 0.0, 1.0)


## Which level `value` is at: 0 Calm, 1 Wary, 2 Alarmed.
static func level_of(value: float) -> int:
	if value >= ALERT_ALARMED:
		return 2
	if value >= ALERT_WARY:
		return 1
	return 0


## "Calm", "Wary" or "Alarmed", for the bar.
func alert_level() -> String:
	return ALERT_NAMES[level_of(alert)]


## Puts the map a level more on edge - to the top of it, from Alarmed - and,
## `pinned`, never lets it be settled below that level again.
func raise_alert_level(pinned: bool = false):
	var level = level_of(alert)
	alert = 1.0 if level == 2 else maxf(alert, ALERT_LEVELS[level + 1])
	if pinned:
		alert_floor = maxf(alert_floor, ALERT_LEVELS[level_of(alert)])


## Settles the map a level, as far as the floor allows. False, and nothing
## changed, when it will not settle any further.
func lower_alert_level() -> bool:
	var level = level_of(alert)
	if level <= level_of(alert_floor):
		return false
	alert = maxf(ALERT_LEVELS[level - 1], alert_floor)
	return true


## Hands every guard what the alert adds to them right now. The cone's share
## is rounded to whole steps, so a guard's view is not worked out afresh for
## every hair the alert moves.
func _apply_alert():
	if level_of(alert) == 2:
		_ever_alarmed = true
	for guard in guards:
		if is_instance_valid(guard):
			guard.alert_pace = ALERT_PACE * alert
			guard.alert_cone = snappedf(ALERT_CONE * alert, FACING_STEP_DEGREES)


## --- Noise ---


## A noise at `at` (a world position): every guard within `tiles` of it turns
## to it - or, given `go_look`, goes to see what it was. Heard through walls:
## that is what makes it a noise.
func make_noise(at: Vector2, tiles: float, go_look: bool):
	_ripples.append([at, Time.get_ticks_msec() / 1000.0, tiles])
	for guard in guards:
		if not is_instance_valid(guard) or guard.knocked_out:
			continue
		if guard.global_position.distance_to(at) <= Grid.tiles(tiles):
			guard.hear(at, go_look)


## --- Doors, lamps, and things lying about ---
##
## A door (StealthDoor) shut stops walking and sight both; a guard walking
## through holds it open as he goes. A dark map (StealthSetup's Dark) is lit
## only by its lamps (Lamp) and wall torches, and a guard makes somebody out
## in the dark only close up. Things lying about (StealthPickup) can be taken.
##
## And guards notice what has changed: a door left open that should be shut,
## a lamp out that should be lit, something gone that should be there, a
## hiding spot with a body stuffed in it. Seeing one, a guard goes to look -
## the map a little more on edge for it - and puts it right if he can: shuts
## the door, lights the lamp, pulls the body out.

## How dark the dark is drawn, where no light reaches.
## A lamp's Dim reaches this much further than its Bright (Light).
const LAMP_DIM_SHARE := 1.4
## The wall torch in the laboratory tileset - see StagePainter.
const TORCH_TILE := Vector2i(2, 4)
## How near a guard has to be to notice something gone from where it stood,
## and to notice a hiding spot has somebody stuffed in it. A door left open
## or a lamp gone dark is noticed from anywhere it can be seen.
const MISSED_TILES := 5.0
const DISTURBED_TILES := 2.0

var _doors: Array = []
var _lamps: Array = []
var _pickups: Array = []
## Map tile -> how brightly lit, 0 to 1, on a dark map.
var _lit := {}
## Bumped whenever a door or a lamp changes, so every guard's view is worked
## out again.
var _world_version := 0
## Things out of place: [{node, what, near, by, alarmed}] - `by` the guard on
## his way to look, `alarmed` once noticing it has put the map up.
var _oddities: Array = []


func _collect_world():
	_doors = []
	_lamps = []
	_pickups = []
	if _map != null:
		_doors = _map.find_children("*", "StealthDoor", true, false)
		_lamps = _map.find_children("*", "Lamp", true, false)
		_pickups = _map.find_children("*", "StealthPickup", true, false)
	for door in _doors:
		_apply_door(door)
	# A breakable wall standing stops sight, as a shut door does.
	if scene.has_method("walls"):
		for wall in scene.walls():
			if is_instance_valid(wall) and not wall.broken:
				sight.set_shut(tile_of(wall.global_position), true)
	_relight()


## Whether this map is dark but for its lights.
func is_dark() -> bool:
	if setup != null and setup.dark:
		return true
	return scene != null and scene.get("light") != null and scene.light.base == Light.Level.DARK


## How lit `tile` is, 0 to 1. Everywhere is lit on a map that is not dark.
func lit_at(tile: Vector2i) -> float:
	return _lit.get(tile, 0.0) if is_dark() else 1.0


## Whether the leader is standing somewhere no light reaches.
func leader_in_shadow() -> bool:
	var party = scene.get("party") if scene != null else null
	if not is_dark() or party == null or party.leader == null:
		return false
	return lit_at(tile_of(party.leader.global_position)) <= 0.0


## Works out afresh what every lamp and torch lights: the map does (ExplorationScene "Light"), and
## what is left here is which tiles that makes lit for a guard looking.
func _relight():
	_lit = {}
	_world_version += 1
	if scene != null and scene.has_method("relight_map"):
		scene.relight_map(self)
	if not is_dark() or sight == null or scene == null or scene.get("light") == null:
		return
	for tile in scene.light.levels:
		if scene.light.levels[tile] == Light.Level.BRIGHT:
			_lit[tile] = scene.light.amount_at(tile)


## The hour has changed: what guards can see has too.
func lights_changed():
	_world_version += 1
	_seen_key.clear()
	_lit = {}
	if is_dark() and scene != null and scene.get("light") != null:
		for tile in scene.light.levels:
			if scene.light.levels[tile] == Light.Level.BRIGHT:
				_lit[tile] = scene.light.amount_at(tile)


## What each lamp that goes by the clock should last have been.
var _clock_lamps := {}


## Lamps marked to go by the clock come on and go out as it passes their minute (Lamp.by_the_clock). Only when they would change: one
## somebody put out stays out until then. The host's to say.
func keep_lamps_by_the_clock():
	if puppet:
		return
	var minute: int = Campaign.minute_of_day()
	var shift: int = Campaign.season_shift()
	var changed := false
	for lamp in _lamps:
		if not is_instance_valid(lamp) or not lamp.by_the_clock:
			continue
		var at: Vector2i = tile_of(lamp.global_position)
		var wanted: bool = Light.lamp_lit_at(minute, at.x * 37 + at.y * 101, shift)
		if _clock_lamps.get(lamp) != wanted:
			_clock_lamps[lamp] = wanted
			if lamp.lit != wanted:
				lamp.set_lit(wanted)
				changed = true
	if changed:
		_relight()


## How long a guard may take to light his torch again before he gives up and carries on dark (PROPOSAL).
const RELIGHT_SECONDS := 4.0


## The light `guard` carries put out from afar, silently (the dart; the designer, 2026-11-07, in place of Lifted Torch):
## he goes to light it again at the nearest lit lamp, walking dark meanwhile, or carries on dark if there is none.
## False when he carries no light, or it is out already.
func snuff_torch(guard: Guard, by: String = "") -> bool:
	if not is_instance_valid(guard) or guard.knocked_out or guard.carries_light_tiles <= 0.0 or guard.torch_out:
		return false
	guard.torch_out = true
	_relight()
	var lamp = _nearest_lit_lamp(guard.global_position)
	if lamp != null and guard.moves():
		guard.send_on_errand(Guard.Mood.RELIGHTING, lamp.global_position, RELIGHT_SECONDS, Callable(), _torch_lit_again.bind(guard))
	if scene.has_method("log_message"):
		scene.log_message("[color=yellow]%s[/color]'s light goes out.\n" % _name_of(guard))
	return true


## Back at a lamp: his own light lit again.
func _torch_lit_again(guard: Guard):
	if not is_instance_valid(guard) or guard.knocked_out or not guard.torch_out:
		return
	guard.torch_out = false
	_relight()
	if scene.has_method("log_message"):
		scene.log_message("[color=yellow]%s[/color] lights his torch again.\n" % _name_of(guard))


## The lit lamp nearest `at`, or null.
func _nearest_lit_lamp(at: Vector2):
	var best = null
	for lamp in _lamps:
		if is_instance_valid(lamp) and lamp.lit and (best == null or lamp.global_position.distance_to(at) < best.global_position.distance_to(at)):
			best = lamp
	return best


## Every lamp and painted torch, as the map's light wants them.
func lights_for_the_map() -> Array:
	var found := []
	for source in _light_sources():
		found.append({"tile": source[0], "bright": source[1], "dim": source[1] * LAMP_DIM_SHARE,
			"colour": Lamp.GLOW, "flickers": true})
	_carried_light_tiles.clear()
	for guard in guards:
		if is_instance_valid(guard) and not guard.knocked_out and guard.carries_light_tiles > 0.0 and not guard.torch_out:
			var tile: Vector2i = tile_of(guard.global_position)
			_carried_light_tiles[guard] = tile
			found.append({"tile": tile, "bright": guard.carries_light_tiles / 2.0, "dim": guard.carries_light_tiles,
				"colour": Lamp.GLOW, "flickers": true})
	return found


## Where each guard carrying a light last lit the map from.
var _carried_light_tiles := {}


## Whether any guard's light is somewhere else now, or out.
func carried_lights_moved() -> bool:
	for guard in guards:
		if not is_instance_valid(guard) or guard.carries_light_tiles <= 0.0:
			continue
		if guard.knocked_out or guard.torch_out:
			if _carried_light_tiles.has(guard):
				return true
		elif _carried_light_tiles.get(guard) != tile_of(guard.global_position):
			return true
	return false


## [tile, reach] for every lit lamp, and every torch on the walls.
func _light_sources() -> Array:
	var sources := []
	for lamp in _lamps:
		if is_instance_valid(lamp) and lamp.lit and lamp.light_tiles > 0.0:
			sources.append([tile_of(lamp.global_position), lamp.light_tiles])
	if setup != null and setup.torch_light_tiles > 0.0 and _tile_map != null:
		var region = sight.region()
		for x in range(region.position.x, region.end.x):
			for y in range(region.position.y, region.end.y):
				if _tile_map.get_cell_atlas_coords(0, Vector2i(x, y)) == TORCH_TILE:
					sources.append([Vector2i(x, y), setup.torch_light_tiles])
	return sources


## Opens or shuts `door`. `by_hand`: the party did it - so a door meant to be
## shut, left open, is something a guard will notice. False, and nothing
## changed, when somebody is standing in it.
func set_door(door: StealthDoor, open: bool, by_hand: bool = false, shut_by: Node = null) -> bool:
	if not open and _someone_in(door, shut_by):
		if by_hand and scene.has_method("log_message"):
			scene.log_message("Somebody is in the way.\n")
		return false
	door.set_open(open)
	_apply_door(door)
	if by_hand:
		GameSounds.play_at(&"mechanism_opened", door.global_position)
		if open != door.starts_open:
			_add_oddity(door, "door", INF)
		else:
			_remove_oddity(door)
	return true


## Keeps the map's walls - for walking and for sight - in step with the door.
func _apply_door(door: StealthDoor):
	var tile = tile_of(door.global_position)
	var shut = not door.passable()
	sight.set_shut(tile, shut)
	if scene.has_method("set_tile_shut"):
		scene.set_tile_shut(tile, shut)
	door.queue_redraw()
	_relight()


## Whether anybody but `but` is standing in the doorway.
func _someone_in(door: StealthDoor, but: Node = null) -> bool:
	var tile = tile_of(door.global_position)
	for someone in _party_standing():
		if someone.tile == tile:
			return true
	for guard in guards:
		if is_instance_valid(guard) and guard != but and tile_of(guard.global_position) == tile:
			return true
	return false


## A guard coming through a shut door opens it as he gets to it, and it
## swings shut behind him.
func _update_doors():
	for door in _doors:
		if not is_instance_valid(door):
			continue
		var held := false
		for guard in guards:
			if is_instance_valid(guard) and not guard.knocked_out \
					and guard.global_position.distance_to(door.global_position) < Grid.tiles(0.8):
				held = true
				break
		if held != door.held:
			door.held = held
			_apply_door(door)


## Puts out `lamp` - `knocked`: by something thrown, which is not quiet about
## it. False when it was not lit, or cannot be put out.
func put_out(lamp: Lamp, knocked: bool = false) -> bool:
	if not is_instance_valid(lamp) or not lamp.lit or not lamp.can_be_put_out:
		return false
	lamp.set_lit(false)
	_relight()
	if lamp.starts_lit:
		_add_oddity(lamp, "lamp", INF)
	if scene.has_method("log_message"):
		scene.log_message("The lamp goes out.\n" if knocked else "You pinch out the lamp.\n")
	return true


## Takes `pickup` into the leader's bag. False when there is no room.
func take_pickup(pickup: StealthPickup) -> bool:
	if not is_instance_valid(pickup) or pickup.taken:
		return false
	if not Campaign.give_item(leader_key(), pickup.item_key):
		if scene.has_method("log_message"):
			scene.log_message("No room to carry it.\n")
		return false
	pickup.mark_taken()
	if pickup.missed_when_taken:
		_add_oddity(pickup, "item", MISSED_TILES)
	return true


## --- The weather ---
##
## The designer, 2026-11-07 (section 18): steps are heard more in a light rain and less in a hard one, like a storm - whoever walks
## about openly is noticed WALKING_NOTICED_TILES times RAIN_CARRIES off in a light rain and RAIN_DROWNS in a hard one, and so is a
## dash and noisy ground (_rain_hearing: Light.SOME_RAIN, LOUD_RAIN). A step on wet ground open to the sky, or in snow, leaves a
## print every PRINT_EVERY_TILES (step_taken, from ExplorationParty), fresh for PRINT_MUD_SECONDS, or PRINT_SNOW_SECONDS in snow:
## an oddity, "prints", that a guard notices within PRINT_SEEN_TILES and goes to look at - and there, sees the next, so he follows
## the trail; never putting the map up. Fog, a blizzard, a sandstorm: past a guard's Dim sight, out under the sky, he sees nothing
## (_thick_now, in _refresh_seen). PROPOSAL, every number.
const RAIN_CARRIES := 1.5
const RAIN_DROWNS := 0.5
const PRINT_EVERY_TILES := 1.5
const PRINT_MUD_SECONDS := 30.0
const PRINT_SNOW_SECONDS := 90.0
const PRINT_SEEN_TILES := 4.0
## Just out of water they waded through, they leave wet prints on any ground, under a roof or not, for this many tiles, and each is
## dry after this long (the designer, 2026-12-10, 6.2).
const PRINT_WET_TILES := Footsteps.WET_TILES
const PRINT_WET_SECONDS := LightView.PRINT_WET_SECONDS
const PRINTS_KEPT := 40
## How far the leader has walked since the last print, and where they were last frame.
var _since_print := 0.0
## How much further their feet are wet, in pixels.
var _wet_feet := 0.0
var _leader_was := Vector2.INF
## [{node, until}]: the prints still fresh, oldest first.
var _prints: Array = []


## Whether `at`, a place in the world, is out of doors and open to the sky.
func _open_to_the_sky(at: Vector2) -> bool:
	if Campaign.map_ambient != Light.Ambient.OUTDOORS:
		return false
	var map_light = scene.get("light") if scene != null else null
	return map_light == null or map_light.under_the_sky(tile_of(at))


## How much further a step is heard at `at` for the rain: further in a light rain, less in a hard one.
func _rain_hearing(at: Vector2) -> float:
	if not _open_to_the_sky(at):
		return 1.0
	var rain := Light.rain_loudness(Campaign.sky_now())
	if rain >= Light.LOUD_RAIN:
		return RAIN_DROWNS
	if rain >= Light.SOME_RAIN:
		return RAIN_CARRIES
	return 1.0


## Whether the weather is thick enough to hide in, here and now.
func _thick_now() -> bool:
	return Campaign.map_ambient == Light.Ambient.OUTDOORS and Light.thick(Campaign.sky_now())


## A step of the leader's at `at`, `way` walked since the last: a print, now and then, on wet ground or in snow.
func step_taken(at: Vector2, way: Vector2):
	if puppet:
		return
	# A floor a sluice has just left wet wets them as the water did.
	var wading: bool = scene.get("elements") != null and (scene.elements.wading_at(tile_of(at)) or scene.elements.wet_floor_at(tile_of(at)))
	if wading:
		_wet_feet = Grid.tiles(PRINT_WET_TILES)
		# None in the water itself, and the first as soon as they are out of it.
		_since_print = Grid.tiles(PRINT_EVERY_TILES)
		return
	_wet_feet = maxf(_wet_feet - way.length(), 0.0)
	_since_print += way.length()
	if _since_print < Grid.tiles(PRINT_EVERY_TILES):
		return
	_since_print = 0.0
	var ground := Campaign.ground_now() if _open_to_the_sky(at) else {}
	var in_snow: bool = float(ground.get("snow", 0.0)) >= 0.2
	var in_mud: bool = float(ground.get("wet", 0.0)) >= 0.3
	if not in_snow and not in_mud and _wet_feet <= 0.0:
		return
	var mark := Node2D.new()
	mark.name = "Print"
	add_child(mark)
	mark.global_position = at
	var lasts: float = PRINT_SNOW_SECONDS if in_snow else (PRINT_MUD_SECONDS if in_mud else PRINT_WET_SECONDS)
	_prints.append({"node": mark, "until": Time.get_ticks_msec() / 1000.0 + lasts})
	_add_oddity(mark, "prints", PRINT_SEEN_TILES)
	while _prints.size() > PRINTS_KEPT:
		_forget_print(_prints.pop_front())


## The prints gone cold, gone; and the leader's walk since last frame, for the next.
func _age_prints():
	var party = scene.get("party") if scene != null else null
	if party != null and is_instance_valid(party) and party.leader != null and is_instance_valid(party.leader):
		var now_at: Vector2 = party.leader.global_position
		if _leader_was != Vector2.INF and now_at != _leader_was and now_at.distance_to(_leader_was) < Grid.tiles(2.0):
			step_taken(now_at, now_at - _leader_was)
		_leader_was = now_at
	var now := Time.get_ticks_msec() / 1000.0
	while not _prints.is_empty() and float(_prints[0].until) <= now:
		_forget_print(_prints.pop_front())


func _forget_print(print_left: Dictionary):
	var mark = print_left.node
	if is_instance_valid(mark):
		_remove_oddity(mark)
		mark.queue_free()


func _add_oddity(node: Node2D, what: String, near: float):
	for odd in _oddities:
		if odd.node == node:
			return
	_oddities.append({"node": node, "what": what, "near": near, "by": null, "alarmed": false})


func _remove_oddity(node: Node2D):
	_oddities = _oddities.filter(func(odd): return odd.node != node)


## Whether `node`'s tile is in `guard`'s view - light or no light, and a wall
## lamp counting as seen from the floor in front of it.
func _in_view_of(guard: Guard, node: Node2D, near: float) -> bool:
	var from = tile_of(guard.global_position)
	var tile = tile_of(node.global_position)
	var towards = Vector2(tile - from)
	if towards.length() > near:
		return false
	if from != tile and absf(rad_to_deg(guard.facing.angle_to(towards))) > guard.half_cone():
		return false
	return from == tile or sight.clear(from, tile)


## A guard about his business notices what is out of place, and goes to look.
func _notice_oddities(guard: Guard):
	if guard.sees_nothing() or not guard.moves() or guard.kind == Guard.Kind.CIVILIAN:
		return
	if not guard.mood in [Guard.Mood.PATROLLING, Guard.Mood.RETURNING, Guard.Mood.LISTENING, Guard.Mood.SEARCHING]:
		return
	for odd in _oddities:
		if odd.by != null or not is_instance_valid(odd.node) or not _in_view_of(guard, odd.node, odd.near):
			continue
		odd.by = guard
		guard.investigate(odd.node.global_position)
		# One print after another: never the map up for each.
		if odd.what == "prints":
			odd.alarmed = true
		if not odd.alarmed:
			odd.alarmed = true
			raise_alert(ALERT_PER_INVESTIGATION)
		if scene.has_method("log_message"):
			scene.log_message("[color=yellow]%s[/color] %s.\n" % [_name_of(guard), {
				"door": "notices a door left open",
				"lamp": "notices a lamp gone out",
				"item": "notices something gone",
				"prints": "notices fresh prints, and follows them",
				"spot": "notices something odd about a hiding spot",
				"fire": "sees a fire, and runs to put it out",
			}.get(odd.what, "notices something")])
		return


## Whoever went to look at something out of place, once there, puts it right.
func _see_to_oddities():
	for odd in _oddities.duplicate():
		var guard = odd.by
		if guard == null:
			continue
		if not is_instance_valid(guard) or guard.knocked_out or not (guard.mood == Guard.Mood.INVESTIGATING or guard.mood == Guard.Mood.SEARCHING):
			# Drawn off it: there to be noticed again, without putting the map
			# up a second time.
			odd.by = null
			continue
		if guard.mood != Guard.Mood.SEARCHING or guard.global_position.distance_to(odd.node.global_position) > Grid.tiles(1.6):
			continue
		var node = odd.node
		match odd.what:
			"lamp":
				node.set_lit(true)
				_relight()
				_remove_oddity(node)
				if scene.has_method("log_message"):
					scene.log_message("[color=yellow]%s[/color] lights the lamp again.\n" % _name_of(guard))
			"door":
				if set_door(node, node.starts_open, false, guard):
					_remove_oddity(node)
					if scene.has_method("log_message"):
						scene.log_message("[color=yellow]%s[/color] shuts the door.\n" % _name_of(guard))
			"item":
				_remove_oddity(node)
			"prints":
				_remove_oddity(node)
			"pool":
				# The water gone (SluiceKeeper): nothing he can do about it but know.
				_remove_oddity(node)
				if scene.has_method("log_message"):
					scene.log_message("[color=yellow]%s[/color] stares at the empty pool.\n" % _name_of(guard))
			"fire":
				_remove_oddity(node)
				scene.elements.see_to(node)
				if scene.has_method("log_message"):
					scene.log_message("[color=yellow]%s[/color] beats the fire out.\n" % _name_of(guard))
			"spot":
				_remove_oddity(node)
				var body = node.holds_body
				if body is Guard and _stashed.has(body):
					_found(body, guard)


## --- Guards who meet to talk (see GuardChat) ---

## [{node, a, b, clock, phase, line, line_left, heard, missing}] - phase one of
## "waiting", "gathering" or "talking".
var _chats: Array = []
## Guard -> [what they are saying, whether the party can make it out].
var saying := {}


func _collect_chats():
	# Gathered again when what stands on the map changes (ground_changed): a chat already under way goes on as it was.
	var known := {}
	for chat in _chats:
		if is_instance_valid(chat.node) and chat.node.is_inside_tree():
			known[chat.node] = chat
	_chats = []
	if _map == null:
		return
	for chat in _map.find_children("*", "GuardChat", true, false):
		if known.has(chat):
			_chats.append(known[chat])
			continue
		var a = _guard_named(chat.first_guard)
		var b = _guard_named(chat.second_guard)
		if a == null or b == null:
			push_warning("GuardChat '%s' names a guard this map does not have ('%s', '%s')." % [chat.name, chat.first_guard, chat.second_guard])
			continue
		_chats.append({"node": chat, "a": a, "b": b, "clock": chat.first_after_seconds, "phase": "waiting",
			"line": 0, "line_left": 0.0, "heard": [], "missing": null})


func _guard_named(called: String) -> Guard:
	for guard in guards:
		if is_instance_valid(guard) and String(guard.name) == called:
			return guard
	return null


## Whether `guard` is in no state to keep an appointment: out cold, being
## sick, too ill to stand.
func _away(guard) -> bool:
	return not is_instance_valid(guard) or guard.knocked_out or guard.mood == Guard.Mood.RETCHING or guard.mood == Guard.Mood.SICK


func _run_chats(delta: float):
	for chat in _chats:
		var node: GuardChat = chat.node
		match chat.phase:
			"waiting":
				chat.clock -= delta
				if chat.clock > 0.0:
					continue
				var a_away = _away(chat.a)
				var b_away = _away(chat.b)
				if a_away or b_away:
					chat.clock = node.every_seconds
					if node.check_in and not (a_away and b_away):
						var here: Guard = chat.b if a_away else chat.a
						if here.is_free():
							_missed(here, chat.a if a_away else chat.b, chat)
						else:
							chat.clock = 5.0
					continue
				if not chat.a.is_free() or not chat.b.is_free():
					# Busy - on the way back from something. Soon, then.
					chat.clock = 5.0
					continue
				_gather(chat)
			"gathering":
				if not _still_chatting(chat):
					_break_up(chat)
				elif chat.a.errand_arrived() and chat.b.errand_arrived():
					chat.phase = "talking"
					chat.line = 0
					chat.line_left = node.seconds_per_line
					chat.heard = []
					_talk(chat, 0.0)
			"talking":
				if not _still_chatting(chat):
					_break_up(chat)
					continue
				_talk(chat, delta)


## The line being said, heard or not, and on to the next once its time is up.
func _talk(chat: Dictionary, delta: float):
	var node: GuardChat = chat.node
	var lines: Array = node.lines
	var speaker: Guard = chat.a if chat.line % 2 == 0 else chat.b
	var other: Guard = chat.b if speaker == chat.a else chat.a
	var said: String = lines[chat.line] if chat.line < lines.size() else "..."
	var heard = chat.line < lines.size() and _overhears(speaker, node)
	saying[speaker] = [said, heard]
	saying.erase(other)
	if heard and not chat.heard.has(chat.line):
		chat.heard.append(chat.line)
		if scene.has_method("log_message"):
			scene.log_message("[color=yellow]%s[/color]: %s\n" % [_name_of(speaker), said])
	chat.line_left -= delta
	if chat.line_left > 0.0:
		return
	chat.line += 1
	chat.line_left = node.seconds_per_line
	if chat.line < maxi(lines.size(), 2):
		return
	if not lines.is_empty() and chat.heard.size() == lines.size() and node.overheard_flag != "" \
			and not Campaign.flag(node.overheard_flag):
		Campaign.set_flag(node.overheard_flag)
		if scene.has_method("log_message"):
			scene.log_message("[color=lightgreen]You heard every word of it.[/color]\n")
	_break_up(chat)


## Sends the two to their spots to talk.
func _gather(chat: Dictionary):
	var node: GuardChat = chat.node
	var a_at: Vector2 = chat.a.global_position
	if node.first_stands_at != "":
		var at = Actors.waypoint_position(node.first_stands_at)
		if at != null:
			a_at = at
	var b_at = null
	if node.second_stands_at != "":
		b_at = Actors.waypoint_position(node.second_stands_at)
	if b_at == null:
		# Beside the first, on the side he comes from.
		var beside = _free_tile_near(tile_of(a_at) + Vector2i(signi(tile_of(chat.b.global_position).x - tile_of(a_at).x), 0),
			{tile_of(a_at): true})
		b_at = _tile_map.to_global(_tile_map.map_to_local(beside))
	chat.a.send_on_errand(Guard.Mood.CHATTING, a_at, INF, Callable(), Callable(), 1.0, b_at)
	chat.b.send_on_errand(Guard.Mood.CHATTING, b_at, INF, Callable(), Callable(), 1.0, a_at)
	chat.phase = "gathering"


## Whether both are still at it - a noise turning a head does not end it.
func _still_chatting(chat: Dictionary) -> bool:
	for guard in [chat.a, chat.b]:
		if not is_instance_valid(guard) or guard.knocked_out:
			return false
		if guard.mood != Guard.Mood.CHATTING and not (guard.mood == Guard.Mood.LISTENING and guard._before_listening == Guard.Mood.CHATTING):
			return false
	return true


func _break_up(chat: Dictionary):
	for guard in [chat.a, chat.b]:
		saying.erase(guard)
		if is_instance_valid(guard) and guard.mood == Guard.Mood.CHATTING:
			guard.end_errand()
	chat.phase = "waiting"
	chat.clock = chat.node.every_seconds


## Whether the party can make out what `speaker` says: within earshot, or
## twice that listening.
func _overhears(speaker: Guard, chat: GuardChat) -> bool:
	var reach = chat.earshot_tiles * (2.0 if _ears_left > 0.0 else 1.0)
	# In co-op, either player's leader near enough.
	return _groups().any(func(group): return is_instance_valid(group) and group.leader != null \
		and group.leader.global_position.distance_to(speaker.global_position) <= Grid.tiles(reach))


## Time to meet, and `missing` is not there: `here` puts the map on edge -
## once for him - and goes to look where he should be.
func _missed(here: Guard, missing, chat: Dictionary):
	if chat.missing != missing:
		chat.missing = missing
		raise_alert(ALERT_PER_INVESTIGATION)
	var where: Vector2 = here.global_position
	if is_instance_valid(missing):
		where = missing.post() if _stashed.has(missing) else missing.global_position
	here.investigate(where)
	if scene.has_method("log_message"):
		scene.log_message("[color=yellow]%s[/color] waits for [color=yellow]%s[/color], who does not come - and goes looking.\n" % [
			_name_of(here), _name_of(missing) if is_instance_valid(missing) else "somebody"])


## --- Nobody's guards (Guard.Kind.CIVILIAN) ---
##
## Somebody who is nobody's guard never fights. Sure of somebody - or seeing
## him at something no innocent does, or a takedown, or a body - they run to
## the nearest guard and tell him where, and he goes to look, hunting. Stop
## them before they get there, and nobody is told.

## How much quicker than their walk somebody runs to tell a guard.
const RUN_PACE := 1.8

## Civilian -> [where, the guard they are running to].
var _reporting := {}


## Whether `civilian` is off to tell somebody what they saw.
func is_reporting(civilian: Guard) -> bool:
	return _reporting.has(civilian)


func _run_to_tell(civilian: Guard, where: Vector2):
	if _reporting.has(civilian) or civilian.knocked_out:
		return
	suspicion[civilian] = 0.0
	var guard = _nearest_teller(civilian.global_position)
	if guard == null:
		return
	_reporting[civilian] = [where, guard]
	civilian.send_on_errand(Guard.Mood.REPORTING, guard.global_position, INF, Callable(), Callable(), RUN_PACE, guard.global_position)
	if scene.has_method("log_message"):
		scene.log_message("[color=yellow]%s[/color] runs to tell somebody!\n" % _name_of(civilian))


## The nearest guard somebody could run and tell.
func _nearest_teller(from: Vector2) -> Guard:
	var best: Guard = null
	var best_gap := INF
	for guard in guards:
		if not _can_wake(guard):
			continue
		var gap = guard.global_position.distance_to(from)
		if gap < best_gap:
			best = guard
			best_gap = gap
	return best


func _check_on_reporters():
	for civilian in _reporting.keys():
		var where: Vector2 = _reporting[civilian][0]
		var guard = _reporting[civilian][1]
		if not is_instance_valid(civilian) or civilian.knocked_out or civilian.mood != Guard.Mood.REPORTING:
			# Stopped on the way: nobody is told.
			_reporting.erase(civilian)
			continue
		if not _can_wake(guard):
			guard = _nearest_teller(civilian.global_position)
			if guard == null:
				_reporting.erase(civilian)
				civilian.end_errand()
				continue
			_reporting[civilian][1] = guard
		if civilian.global_position.distance_to(guard.global_position) <= Grid.tiles(1.6):
			_reporting.erase(civilian)
			civilian.end_errand()
			raise_alert(ALERT_PER_INVESTIGATION)
			guard.investigate(where)
			guard.hunting = guard.mood == Guard.Mood.INVESTIGATING
			if scene.has_method("log_message"):
				scene.log_message("[color=yellow]%s[/color] tells [color=yellow]%s[/color] what they saw - he goes to look.\n" % [
					_name_of(civilian), _name_of(guard)])
			continue
		# He has moved on since: after him.
		if civilian.errand_arrived() or civilian.errand_at().distance_to(guard.global_position) > Grid.tiles(1.5):
			civilian.send_on_errand(Guard.Mood.REPORTING, guard.global_position, INF, Callable(), Callable(), RUN_PACE, guard.global_position)


## A takedown seen by somebody who is nobody's guard: they run to tell.
func _witnesses(at: Vector2):
	var tile = tile_of(at)
	for guard in guards:
		if is_instance_valid(guard) and guard.kind == Guard.Kind.CIVILIAN and not guard.knocked_out and sees(guard, tile):
			_run_to_tell(guard, at)


## --- How it is going: the tally, and what there is to do ---
##
## Counted as the map is played - and carried through a fight in the
## snapshot - for the card at the way out (see scorecard) and the objectives
## under the bar (StealthObjective).

var stats := {"seconds": 0.0, "noticed": 0, "caught": 0, "ambushes": 0, "takedowns": 0,
	"sedated": 0, "poisoned": 0, "bodies_found": 0, "pockets": 0}
var _objectives: Array = []
## Objective -> true once something carried has made it done for good.
var _carried := {}
var _ever_alarmed := false

## What each rank means, for the card and the stage list.
const RANK_SAYS := {
	"Ghost": "Nobody so much as noticed.",
	"Shadow": "Noticed, but never caught.",
	"Brawler": "It came to blows.",
}


func _collect_objectives():
	_objectives = _map.find_children("*", "StealthObjective", true, false) if _map != null else []


## How an objective stands right now: "done", "lost" for good, or "open".
func objective_state(objective: StealthObjective) -> String:
	match objective.kind:
		StealthObjective.Kind.FLAG:
			return "done" if objective.flag != "" and Campaign.flag(objective.flag) else "open"
		StealthObjective.Kind.CARRY_ITEM:
			if not _carried.has(objective):
				for member in Campaign.party_members():
					if Campaign.count_of(member.key, objective.item_key) > 0:
						_carried[objective] = true
			return "done" if _carried.has(objective) else "open"
		StealthObjective.Kind.NO_TAKEDOWNS:
			return "lost" if stats.takedowns + stats.sedated > 0 else "open"
		StealthObjective.Kind.NEVER_ALARMED:
			return "lost" if _ever_alarmed else "open"
		StealthObjective.Kind.NOBODY_HARMED:
			return "lost" if stats.takedowns + stats.poisoned > 0 else "open"
	return "open"


## Every objective, as [what it says, how it stands] - at the way out, one
## that holds for as long as nothing goes wrong is done if nothing did.
func objectives(at_the_end: bool = false) -> Array:
	var listed := []
	for objective in _objectives:
		if not is_instance_valid(objective):
			continue
		var state = objective_state(objective)
		if at_the_end and state == "open":
			match objective.kind:
				StealthObjective.Kind.CALM_AT_THE_END:
					state = "done" if level_of(alert) == 0 else "lost"
				StealthObjective.Kind.NO_TAKEDOWNS, StealthObjective.Kind.NEVER_ALARMED, StealthObjective.Kind.NOBODY_HARMED:
					state = "done"
		listed.append([objective.description, state])
	return listed


## How it went: Ghost - nobody so much as noticed; Shadow - noticed, never
## caught; Brawler - it came to a fight.
func rank() -> String:
	if never_noticed():
		return "Ghost"
	if stats.caught == 0 and stats.ambushes == 0:
		return "Shadow"
	return "Brawler"


## Everything the card at the way out shows.
func scorecard() -> Dictionary:
	return {
		"rank": rank(),
		"says": RANK_SAYS[rank()],
		"seconds": stats.seconds,
		"noticed": stats.noticed,
		"incidents": incidents.duplicate(),
		"fights": stats.caught + stats.ambushes,
		"takedowns": stats.takedowns,
		"poisoned": stats.poisoned,
		"bodies_found": stats.bodies_found,
		"pockets": stats.pockets,
		"objectives": objectives(true),
	}


## --- Poisons ---
##
## Three kinds (ItemDefinition.Poison): an emetic sends a guard off to be sick
## at the nearest RetchSpot for EMETIC_SECONDS, seeing nothing; a sedative
## drops him where he stands, a body like any other; a disease leaves him too
## unwell to move for DISEASE_SECONDS, and whoever is nearest comes to see to
## him - both of them watching half as wide. Each takes hold the moment it is
## swallowed or lands (Instant), POISON_SOON seconds after (Shortly), or
## POISON_DELAY seconds after (Delayed). Darts land where they are thrown; the
## rest go into something left out for a guard to eat (Edible).

const POISON_SOON := 5.0
const POISON_DELAY := 15.0
## Stirring a poison into somebody's supper takes this long, standing still -
## and anybody who sees him at it knows him at once (see caught_red_handed).
const LACE_SECONDS := 3.0
const EMETIC_SECONDS := 300.0
const DISEASE_SECONDS := 300.0
## How long a guard spends over his supper.
const EAT_SECONDS := 4.0
## How much quicker than his walk somebody who is about to be sick hurries.
const RETCH_PACE := 1.4

var _edibles: Array = []
## The supper being poisoned right now, with what, and how long it has left.
var _lacing: Edible = null
var _lacing_with := ""
var _lace_left := 0.0
var _fidget: Tween = null
## Edible -> seconds until its eater comes for it.
var _meal_clock := {}
## Edible -> the guard on his way to eat it.
var _eating := {}
## Guard -> [poison, seconds until it takes hold].
var _brewing := {}
## Carer -> the sick guard they are seeing to.
var _tending := {}


func _collect_edibles():
	var before := _edibles
	_edibles = _map.find_children("*", "Edible", true, false) if _map != null else []
	for edible in _edibles:
		if not before.has(edible):
			_meal_clock[edible] = edible.eaten_after_seconds


## Stirs `item_key` into `edible` - with nobody looking, or they know him at
## once, the way changing clothes in view does. False when it cannot be done.
func lace(edible: Edible, item_key: String) -> bool:
	var item: ItemDefinition = ItemDatabase.item(item_key) if item_key != "" else null
	if item == null or not item.is_poison() or item.poison_shootable or edible.eaten or edible.poisoned_with != "":
		return false
	if lace_refusal() != "" or Campaign.count_of(leader_key(), item_key) == 0 or _eating.has(edible):
		return false
	var party = scene.get("party")
	if party == null or party.leader == null:
		return false
	_lacing = edible
	_lacing_with = item_key
	_lace_left = LACE_SECONDS
	_busy_with(party, &"lace")
	_start_fidget(party.leader)
	return true


## Why he could not start stirring something into somebody's supper right
## now, or "".
func lace_refusal() -> String:
	if spotted_by != null:
		return "Too late for that"
	if _lacing != null:
		return "Already at it"
	if _changing_into != "":
		return "Not while changing"
	if dragging() != null:
		return "Not while dragging a body"
	if _reassuring != null:
		return "Not while talking"
	return ""


## The poison being stirred in right now, by item key, or "".
func lacing() -> String:
	return _lacing_with if _lacing != null else ""


## Seconds until it is in.
func lace_left() -> float:
	return _lace_left


## Time up: it is in, and out of the bag. Somebody got to it first - it was
## eaten, or its eater has sat down to it - and nothing is used.
func _finish_lacing():
	var edible = _lacing
	var item_key = _lacing_with
	# Out of the bag of whoever stirs it in, whoever leads by now.
	var whose := _busy_key
	_stop_lacing()
	if not is_instance_valid(edible) or edible.eaten or _eating.has(edible) or edible.poisoned_with != "":
		return
	if not Campaign.take_item(whose, item_key):
		return
	edible.poisoned_with = item_key
	if scene.has_method("log_message"):
		var item: ItemDefinition = ItemDatabase.item(item_key)
		scene.log_message("You stir the %s into the %s.\n" % [item.name, edible.called])


## Stops, finished or not - caught at it, say. Nothing is used up.
func _stop_lacing():
	_lacing = null
	_lacing_with = ""
	_lace_left = 0.0
	if _fidget != null and _fidget.is_valid():
		_fidget.kill()
	_fidget = null
	if _busy_at == &"lace" and _busy_group != null and is_instance_valid(_busy_group) and _busy_group.leader != null:
		_busy_group.leader.scale = Vector2.ONE
	_busy_no_more(&"lace")


## Crouched over it, working: a bob up and down - a stand-in until there is an
## animation for it.
func _start_fidget(leader: Node2D):
	if _fidget != null and _fidget.is_valid():
		_fidget.kill()
	_fidget = leader.create_tween().set_loops()
	_fidget.tween_property(leader, "scale", Vector2(1.05, 0.9), 0.18)
	_fidget.tween_property(leader, "scale", Vector2(0.97, 1.02), 0.22)


## Every guard whose supper time has come goes to eat it; whoever has eaten
## it gets whatever was in it.
func _run_meals(delta: float):
	for edible in _edibles:
		if not is_instance_valid(edible) or edible.eaten:
			continue
		if _eating.has(edible):
			var eater = _eating[edible]
			if not is_instance_valid(eater) or eater.mood != Guard.Mood.EATING:
				# Called away from it: he comes back for it later.
				_eating.erase(edible)
				_meal_clock[edible] = 10.0
			continue
		_meal_clock[edible] = _meal_clock.get(edible, 0.0) - delta
		if _meal_clock[edible] > 0.0:
			continue
		var eater = _guard_named(edible.eater)
		if eater == null or eater.knocked_out:
			continue
		if not eater.is_free():
			_meal_clock[edible] = 5.0
			continue
		_eating[edible] = eater
		eater.send_on_errand(Guard.Mood.EATING, edible.global_position, EAT_SECONDS, Callable(), _ate.bind(edible, eater),
			1.0, edible.global_position)


func _ate(edible: Edible, eater: Guard):
	_eating.erase(edible)
	edible.mark_eaten()
	if scene.has_method("log_message"):
		scene.log_message("[color=yellow]%s[/color] has his %s.\n" % [_name_of(eater), edible.called])
	if edible.poisoned_with != "":
		dose(eater, ItemDatabase.item(edible.poisoned_with))


## `guard` has had `item`: it takes hold now, or - delayed - in a while.
func dose(guard: Guard, item: ItemDefinition):
	if item == null or not item.is_poison() or not is_instance_valid(guard) or guard.knocked_out:
		return
	stats.poisoned += 1
	match item.poison_onset:
		ItemDefinition.Onset.INSTANT:
			_poison_takes(guard, item.poison)
		ItemDefinition.Onset.DELAYED:
			_brewing[guard] = [item.poison, POISON_DELAY]
		_:
			_brewing[guard] = [item.poison, POISON_SOON]


func _brew(delta: float):
	for guard in _brewing.keys():
		if not is_instance_valid(guard) or guard.knocked_out:
			_brewing.erase(guard)
			continue
		_brewing[guard][1] -= delta
		if _brewing[guard][1] <= 0.0:
			var poison = _brewing[guard][0]
			_brewing.erase(guard)
			_poison_takes(guard, poison)


## Seconds until a delayed poison in `guard` takes hold, or -1 for none.
func brewing_in(guard: Guard) -> float:
	return _brewing[guard][1] if _brewing.has(guard) else -1.0


func _poison_takes(guard: Guard, poison: int):
	var say := ""
	match poison:
		ItemDefinition.Poison.EMETIC:
			guard.send_on_errand(Guard.Mood.RETCHING, _retch_spot_for(guard), EMETIC_SECONDS, Callable(), Callable(), RETCH_PACE)
			say = "clutches his stomach and hurries off"
		ItemDefinition.Poison.SEDATIVE:
			stats.sedated += 1
			guard.knock_out()
			suspicion[guard] = 0.0
			_bodies[guard] = false
			say = "slumps where he stands, out cold"
		ItemDefinition.Poison.DISEASE:
			_lies_ill(guard, DISEASE_SECONDS)
			say = "sways, and sinks down, too ill to stand"
	if scene.has_method("log_message") and say != "":
		scene.log_message("[color=yellow]%s[/color] %s.\n" % [_name_of(guard), say])


## `guard` too ill to stand for `seconds`, and whoever is nearest off to see to him.
func _lies_ill(guard: Guard, seconds: float):
	guard.send_on_errand(Guard.Mood.SICK, guard.global_position, seconds, Callable(), _recovered.bind(guard))
	var carer = _nearest_carer(guard)
	if carer != null:
		_tending[carer] = guard
		var beside = _tile_map.to_global(_tile_map.map_to_local(
			_free_tile_near(tile_of(guard.global_position) + Vector2i.RIGHT, {tile_of(guard.global_position): true})))
		carer.send_on_errand(Guard.Mood.TENDING, beside, INF, Callable(), Callable(), Guard.INVESTIGATE_PACE, guard.global_position)


## Where `guard` goes to be sick: the nearest RetchSpot, or where he stands.
func _retch_spot_for(guard: Guard) -> Vector2:
	var best := guard.global_position
	var best_gap := INF
	if _map != null:
		for spot in _map.find_children("*", "RetchSpot", true, false):
			var gap = spot.global_position.distance_to(guard.global_position)
			if gap < best_gap:
				best = spot.global_position
				best_gap = gap
	return best


## Whoever is nearest `patient` and free to see to him.
func _nearest_carer(patient: Guard) -> Guard:
	var best: Guard = null
	var best_gap := INF
	for guard in guards:
		if not is_instance_valid(guard) or guard == patient or not guard.is_free() or guard.kind == Guard.Kind.DOG:
			continue
		var gap = guard.global_position.distance_to(patient.global_position)
		if gap < best_gap:
			best = guard
			best_gap = gap
	return best


## Better: and whoever was seeing to him goes back to his round too.
func _recovered(patient: Guard):
	for carer in _tending.keys():
		if _tending[carer] == patient:
			_tending.erase(carer)
			if is_instance_valid(carer) and carer.mood == Guard.Mood.TENDING:
				carer.end_errand()


## Whoever is seeing to somebody no longer sick - knocked out, or better -
## goes back to his round.
func _check_on_carers():
	for carer in _tending.keys():
		var patient = _tending[carer]
		if not is_instance_valid(carer) or carer.mood != Guard.Mood.TENDING:
			_tending.erase(carer)
		elif not is_instance_valid(patient) or patient.mood != Guard.Mood.SICK:
			_tending.erase(carer)
			carer.end_errand()


## Who `guard` is seeing to, or null.
func tending(guard: Guard) -> Guard:
	return _tending.get(guard)


## --- Patience (hold P) ---
##
## Held, time runs PATIENCE_SCALE times as fast - everybody's, his too - for
## waiting out a patrol. Let go, or have anything hold the game (a
## conversation, a menu, a catch), and it is back to normal.

const PATIENCE_SCALE := 2.0

## Whether the bar's Patience button is being held down.
var patience_held := false
## Whether time is running fast for it right now.
var _hurried := false


## Whether Patience is being held: the button, or P (LT on a pad).
func patient() -> bool:
	return patience_held or Input.is_action_pressed(&"patience")


## Whether time is running fast for Patience this moment.
func hurried() -> bool:
	return _hurried


func _hurry(on: bool):
	if on == _hurried:
		return
	_hurried = on
	# The slow moment of a catch has the clock, and gives it back itself.
	if not _slowed:
		Engine.time_scale = PATIENCE_SCALE if on else 1.0


func _notification(what: int):
	# A menu paused everything: nothing is waited out behind it, and the menu
	# is not to run at double speed either.
	if what == NOTIFICATION_PAUSED:
		_hurry(false)


## --- Noisy ground, and creeping (Ctrl turns it on and off) ---
##
## Gravel, puddles and broken glass (see NoisyFloor) give away whoever walks
## across them at an ordinary pace: a noise every STEP_SECONDS, heard as far as
## the ground says. Creeping crosses them without a sound, at CREEP_PACE: just under walking (the designer, 2026-11-19: "Have
## creep be faster, just a bit slower than walking"; it was 0.45). Below 0.9 a step is still heard as soft (Footsteps).

const STEP_SECONDS := 0.5
const CREEP_PACE := 0.85

## Map tile -> the NoisyFloor covering it.
var _noisy := {}
## Party member key -> seconds to their next step being heard.
var _step_in := {}
## Where each of the party stood last frame, to tell walking from standing.
var _stood := {}
## Who has creeping on - by player, -1 alone (toggle_creep).
var _creep_on := {}
var last_seen_key := ""
var last_cause := ""
var last_seen_until := 0
var incidents := []


func _collect_floors():
	_noisy = {}
	if _map == null:
		return
	for patch in _map.find_children("*", "NoisyFloor", true, false):
		for tile in patch.covers(tile_of(patch.global_position)):
			_noisy[tile] = patch


## The noisy ground on `tile`, or null.
func noisy_floor_at(tile: Vector2i) -> NoisyFloor:
	return _noisy.get(tile)


## Whether the party is creeping: turned on, or the stick pushed only a little
## way - in co-op, the group of whoever's press is being handled (creeping_in).
func creeping() -> bool:
	return creeping_in(scene.get("party") if scene != null else null)


## Whether `group` creeps: turned on, by Ctrl or the bar's Creep (toggle_creep) -
## each player's own, in co-op - or its stick pushed only a little way. The other
## machine's group, over a network, creeps as that machine says
## (ExplorationParty.creeping_there).
func creeping_in(group) -> bool:
	if group == null or not is_instance_valid(group):
		return _creep_on.has(-1)
	if group.puppet:
		return group.creeping_there
	if not _can_creep(group):
		return false
	return _creep_on.has(group.player) or group.light_touch()


## --- Stealth mode ---
##
## Only somebody who can (CombatantDefinition.stealths - Cyrus), creeping, and
## anybody invisible, go unnoticed by a guard who cannot see them; the familiar is
## a matter of its own (feels_familiar). Everybody else walking near a guard is
## noticed as if seen, through walls - and so is Cyrus when he is not creeping.
## Standing still, nobody is (the designer, 2026-11-04: "Make only Cyrus and the
## familiar able to go to stealth mode, or any invisible ally. If the others walk
## in a big proximity, every guard starts getting alert similarly to being able
## to see them while the others are walking. This is also true for Cyrus when he
## isn't stealthing").

## Who of the party walked this last frame.
var _walking_now := {}


## Whether `key` is in stealth mode now.
func stealthing(key: String) -> bool:
	if unseen(key):
		return true
	var definition: CombatantDefinition = CombatantDatabase.combatants.get(key)
	if definition == null or not definition.stealths:
		return false
	var group = _group_of(key)
	return creeping_in(group) and not (group != null and is_instance_valid(group) and group.dashing)


## Whether `guard` notices `someone` ({key, tile, hiding}) walking about openly
## near him, whether he can see them or not. Somebody in a disguise walks about
## as they are meant to, and somebody tucked into a hiding spot is not walking.
func notices_walking(guard: Guard, someone: Dictionary) -> bool:
	if guard.kind == Guard.Kind.SENSOR or guard.sees_nothing() or someone.get("hiding", false):
		return false
	if not _walking_now.has(someone.key) or stealthing(someone.key) or worn_by(someone.key) != "":
		return false
	return Vector2(someone.tile - tile_of(guard.global_position)).length() <= WALKING_NOTICED_TILES * _rain_hearing(_tile_centre_of(someone.tile))


## Whether anybody in `group` could go to stealth mode: creeping is for them.
func _can_creep(group) -> bool:
	if group == null or not is_instance_valid(group):
		return true
	for sprite in group._members():
		var key := String(sprite.get_meta("combatant_key", ""))
		var definition: CombatantDefinition = CombatantDatabase.combatants.get(key)
		if unseen(key) or (definition != null and definition.stealths):
			return true
	return false


## Whether the leader's group can creep at all - the bar's Creep.
func can_creep_here() -> bool:
	return _can_creep(scene.get("party") if scene != null else null)


## Creeping on, or off again - Ctrl or the bar's Creep, for whoever pressed it (the
## designer, 2026-11-05: "Make creep instead of holding a key, be toggle"). Not for
## a group with nobody in it who could.
func toggle_creep():
	var group = scene.get("party") if scene != null else null
	if group != null and is_instance_valid(group) and not _can_creep(group):
		return
	var whose: int = group.player if group != null and is_instance_valid(group) else -1
	if _creep_on.has(whose):
		_creep_on.erase(whose)
	else:
		_creep_on[whose] = true
	_set_pace()


## Each group's pace for whatever it is doing: slower dragging a body, slower
## still creeping. Only this machine's own: the other machine's walks there,
## and over a network the host says which group drags (net_state "dragger").
func _set_pace():
	if scene == null:
		return
	for group in _groups():
		if is_instance_valid(group) and not group.puppet:
			group.pace = (DRAG_PACE if _drags(group) and not _carries_at_full_pace(group) else 1.0) * (CREEP_PACE if creeping_in(group) else 1.0)


## Every group walking the map - the party alone outside co-op.
func _groups() -> Array:
	if scene.has_method("all_groups"):
		return scene.all_groups()
	var party = scene.get("party")
	return [party] if party != null else []


## Whether whoever leads `group` has Carries Them (PassiveDefinition.carries_at_full_pace), at their level.
func _carries_at_full_pace(group) -> bool:
	var definition: CombatantDefinition = CombatantDatabase.combatants.get(_leader_of(group))
	if definition == null:
		return false
	return definition.passives.any(func(passive): return passive != null and passive.carries_at_full_pace and Campaign.party_level >= passive.required_level)


## Whether `group` is the one dragging the body: whoever picked it up - or, on a
## puppet watch, whoever the host says.
func _drags(group) -> bool:
	if puppet:
		return _dragged_by >= 0 and group.player == _dragged_by
	if _dragging == null:
		return false
	return group == _drag_group if _drag_group != null and is_instance_valid(_drag_group) else group == scene.get("party")


## The group of whoever plays `key`, or the party.
func _group_of(key: String):
	var groups = scene.get("groups")
	if groups is Dictionary and not groups.is_empty():
		var group = groups.get(Coop.controller_of(key))
		if group != null and is_instance_valid(group):
			return group
	return scene.get("party")


## Every member of the party walking noisy ground at an ordinary pace is heard,
## a step at a time - unless their group creeps, and does not dash.
func _listen_to_feet(delta: float):
	for someone in _party_standing():
		var at: Vector2 = someone.sprite.global_position
		# Walking, not put somewhere: a teleport - arriving on the map - is no step.
		var stride = _stood[someone.key].distance_to(at) if _stood.has(someone.key) else 0.0
		var moved = stride > 0.5 and stride < Grid.tiles(1.0)
		_stood[someone.key] = at
		if moved:
			_walking_now[someone.key] = true
		else:
			_walking_now.erase(someone.key)
		var ground = noisy_floor_at(someone.tile)
		var group = _group_of(someone.key)
		var quiet: bool = creeping_in(group) and not (group != null and group.dashing)
		if Campaign.evergrove.get("walking_hound",false) and someone.key == "kindled_hound":
			quiet = false
		if ground == null or not moved or quiet:
			_step_in[someone.key] = 0.0
			continue
		_step_in[someone.key] = _step_in.get(someone.key, 0.0) - delta
		if _step_in[someone.key] > 0.0:
			continue
		_step_in[someone.key] = STEP_SECONDS
		make_noise(at, ground.noise_tiles() * _rain_hearing(at), ground.brings_them())


## --- Throwing (T) ---


## Everything the leader carries to throw, each once: things to make a noise
## with, then darts.
func throwables() -> Array:
	return Campaign.distractions_of(leader_key()) + Campaign.darts_of(leader_key())


## What T would throw: the last thing thrown, while he still has one, or else
## the first he carries - or "".
func throwable() -> String:
	var carried = throwables()
	if carried.is_empty():
		return ""
	return _last_thrown if carried.has(_last_thrown) else carried[0]


## Starts aiming a throw of `item_key` - or of what T would throw - and the next
## click on the map says where. False when there is nothing to throw.
func begin_throw(item_key: String = "") -> bool:
	if spotted_by != null:
		return false
	if item_key == "":
		item_key = throwable()
	if item_key == "" or not throwables().has(item_key):
		return false
	_aiming = item_key
	_aim_group = scene.get("party")
	_last_thrown = item_key
	if Pad.using_pad:
		# A pad's pointer starts on the likeliest target rather than wherever
		# it was left, which could be across the screen.
		Pad.point_at(get_canvas_transform() * _first_aim())
	return true


## Aiming already: on to the next thing he carries to throw, round and round -
## or, `by` -1, back to the one before.
func next_throwable(by: int = 1):
	var carried = throwables()
	if _aiming == "" or carried.is_empty():
		return
	_aiming = carried[posmod(carried.find(_aiming) + by, carried.size())]
	_last_thrown = _aiming
	queue_redraw()


## The item being aimed, or "".
func aiming() -> String:
	return _aiming


func cancel_throw():
	_aiming = ""
	queue_redraw()


## Whether whoever is pressing is aiming a throw - in co-op, not the other player.
func is_aiming() -> bool:
	return _aiming != "" and _is_mine(_aim_group)


## The group a throw would be from: whoever's aim it is - whoever is pressing, or, only being drawn, whoever began it.
func _thrower():
	if _aiming != "" and Coop.acting == Coop.ANYONE and _aim_group != null and is_instance_valid(_aim_group):
		return _aim_group
	return scene.get("party") if scene != null else null


## For Pad: the pointer stays up while a throw is being aimed, and A throws.
func wants_pad_pointer() -> bool:
	return _aiming != ""


## Throws what is being aimed where the pointer is - a pad's RT, which is the
## mouse's click.
func throw_at_pointer() -> bool:
	return _aiming != "" and throw_at(tile_of(_pointer_world()))


## Where the pointer is on the map: the pad's, while a pad is in use, which is
## the mouse's too except where the real cursor is not to be moved.
func _pointer_world() -> Vector2:
	return _world_at(Pad.screen_point())


## Where a throw begun from a pad starts out aimed: on the nearest guard on
## screen it could land beside, or else a few tiles the way the party is going.
func _first_aim() -> Vector2:
	var party = scene.get("party")
	var from: Vector2 = party.leader.global_position
	var screen := get_viewport_rect()
	var best: Guard = null
	for guard in guards:
		if not is_instance_valid(guard) or not guard.visible or guard.knocked_out:
			continue
		if not can_throw_to(tile_of(guard.global_position)):
			continue
		if not screen.has_point(get_canvas_transform() * guard.global_position):
			continue
		if best == null or from.distance_to(guard.global_position) < from.distance_to(best.global_position):
			best = guard
	if best != null:
		return best.global_position
	var ahead: Vector2 = party.held_direction()
	if ahead == Vector2.ZERO:
		ahead = Vector2.RIGHT
	return from + ahead.normalized() * Grid.tiles(3.0)


## Whether a throw from the leader can land on `tile`: near enough, with a clear
## line, on somewhere a thing can land.
func can_throw_to(tile: Vector2i) -> bool:
	var party = _thrower()
	if party == null or party.leader == null:
		return false
	var from = tile_of(party.leader.global_position)
	return Vector2(tile - from).length() <= THROW_TILES and not sight.stops_sight(tile) and sight.clear(from, tile)


## Whoever a dart landing on `tile` would find: somebody standing - or
## sleeping - on it.
func dart_target(tile: Vector2i) -> Guard:
	for guard in guards:
		if is_instance_valid(guard) and not guard.knocked_out and tile_of(guard.global_position) == tile:
			return guard
	return null


## Throws the item being aimed onto `tile`: gone from the bag, and a noise there
## that the guards within its radius go to look at - or, a dart, whatever its
## poison does to whoever it finds there. False, and nothing thrown, when it
## cannot land there.
func throw_at(tile: Vector2i) -> bool:
	var item_key = _aiming if _aiming != "" else throwable()
	var item: ItemDefinition = ItemDatabase.item(item_key) if item_key != "" else null
	if item == null or not can_throw_to(tile):
		return false
	# What the other player is aiming is not in this one's bag.
	if Campaign.count_of(leader_key(), item_key) == 0:
		return false
	# Aimed on a puppet's screen, thrown on the host's map (Net).
	if puppet:
		_aiming = ""
		_last_thrown = item_key
		queue_redraw()
		# Seen to fly on the thrower's own screen; what it does is the host's.
		_fly(item, tile, Callable())
		Net.do_on_host("throw", [item_key, tile])
		return true
	Campaign.take_item(leader_key(), item_key)
	_aiming = ""
	_last_thrown = item_key
	# Whoever sees the arm go up sees it now, wherever the thrower is by the time it lands.
	var seen_by := throw_watchers()
	var party = scene.get("party")
	var thrown_from: Vector2 = party.leader.global_position if party != null and party.leader != null else Vector2.INF
	# It flies, and what it does happens where it comes down (A thrown thing flies); with nothing shown, at once.
	if not _fly(item, tile, _land.bind(item, tile, seen_by, thrown_from, leader_key())):
		_land(item, tile, seen_by, thrown_from, leader_key())
	return true


## A throw another machine's player aimed and let go on their own screen (Net), made here as theirs. What is being aimed here
## meanwhile goes on.
func throw_there(item_key: String, tile: Vector2i) -> bool:
	var own := [_aiming, _aim_group, _last_thrown]
	_aiming = item_key
	_aim_group = scene.get("party")
	var thrown := throw_at(tile)
	_aiming = own[0]
	_aim_group = own[1]
	_last_thrown = own[2]
	return thrown


## What `item`, thrown at `tile`, does as it comes down there: a dart finds whoever is there, anything else makes its noise and
## puts out a lamp beside it - then whoever saw it thrown (`seen_by`, from `thrown_from`) knows. In the order it always had, only
## after its flight. `thrower`: whose it is, whoever leads by then.
func _land(item: ItemDefinition, tile: Vector2i, seen_by: Array, thrown_from: Vector2, thrower: String):
	if scene == null or not is_inside_tree() or _tile_map == null:
		return
	if item.is_poison():
		var target = dart_target(tile)
		if scene.has_method("log_message"):
			scene.log_message("The dart finds [color=yellow]%s[/color].\n" % _name_of(target) if target != null
				else "The dart misses, and is lost.\n")
		if target != null:
			_seen_again(thrower)
			dose(target, item)
			guard_hit(target, thrower)
		_given_away_by_throwing(seen_by, thrown_from)
		return
	var at: Vector2 = _tile_map.to_global(_tile_map.map_to_local(tile))
	make_noise(at, item.distraction_radius, true)
	# Coming down in water, it is seen to (LightView "Water, the next steps"); on dry ground it clatters and skitters on.
	if not LightView.land_in_water(at, 0.6):
		_clatter(item, at, thrown_from)
	# Landing beside a lamp knocks it out.
	for lamp in _lamps:
		if is_instance_valid(lamp) and lamp.lit and Vector2(tile_of(lamp.global_position) - tile).length() <= 1.0:
			put_out(lamp, true)
	if scene.has_method("log_message"):
		scene.log_message("[color=yellow]%s[/color] lands with a clatter.\n" % item.name)
	_given_away_by_throwing(seen_by, thrown_from)


## --- Stealth, felt ---
##
## The proposals of 2026-11-17, section 5 (the designer: "From section 4 and on do all"). Only to look at and hear: what a guard
## hears and sees is the rules' own (make_noise, the cones), untouched by any of it. PROPOSAL.
## - **A takedown that lands** (take_down): the world still a moment (MapFeel.still), a muffled thump from where he goes down, a
##   tap on the pad, a puff of dust, and the guard folding down (Guard.knock_out, CombatantSprite.fold_down).
## - **A thrown thing flies** (throw_at): from the hand to where it was aimed, its shadow under it (MapFeel's thrown and dart), and
##   what it does there waits for it to land (_land); it clatters and skitters on, or splashes in water. Who saw it thrown is who
##   saw the arm go up, as it went up.
## - **A hiding spot that answers**: going in or coming out stirs it (HidingSpot.stir).
## - **Holding your breath**: a guard's look passing over somebody he does not make out, close by, hushes the world a moment and
##   the heartbeat skips (_near_miss).
## - **A body dragged**: a scrape as it goes and faint marks behind it, fading (_drag_felt).
const TAKEDOWN_STILL_SECONDS := 0.1
const NEAR_MISS_TILES := 6.0
const HELD_BREATH_EVERY := 4.0
const DRAG_SCRAPE_TILES := 0.7
const DRAG_MARK_TILES := 0.3
## How many of each there have been, for a suite.
var takedowns_felt := 0
var held_breaths := 0
var _near := {}
var _held_breath_at := -100.0
var _was_hiding := {}
var _hiding_known := false
var _dragged_from := Vector2.INF
var _scraped := 0.0


func _takedown_lands(guard: Guard):
	takedowns_felt += 1
	MapFeel.still(get_tree(), TAKEDOWN_STILL_SECONDS)
	MapFeel.sound(&"takedown", -5.0, 1.0, guard.global_position)
	Rumble.tap()
	var party = scene.get("party")
	if party != null and party is Node2D:
		MapFeel.spawn(party, &"dust", party.to_local(guard.global_position + Vector2(0.0, Grid.tiles(0.3))), {"strength": 1.2})


## `item` flying from the leader to `tile`, `landed` called as it comes down. False when nothing is shown, and nothing waits.
func _fly(item: ItemDefinition, tile: Vector2i, landed: Callable) -> bool:
	var party = scene.get("party") if scene != null else null
	if not MapFeel.shown() or party == null or not party is Node2D or party.leader == null or _tile_map == null:
		return false
	var from: Vector2 = party.leader.global_position
	var to: Vector2 = _tile_map.to_global(_tile_map.map_to_local(tile))
	var tiles := from.distance_to(to) / float(Grid.TILE_SIZE)
	var dart := item.is_poison()
	var feel := MapFeel.spawn(party, &"dart" if dart else &"thrown", party.to_local(from), {"toward": to - from, "texture": item.icon,
		"seconds": MapFeel.SECONDS[&"dart"] if dart else MapFeel.flight_seconds(tiles), "reach": Grid.tiles(clampf(tiles * 0.12, 0.4, 1.2))})
	if feel == null:
		return false
	feel.landed = landed
	return true


## Something thrown from `from` coming down at `at` on dry ground: a clatter, and on a little.
func _clatter(item: ItemDefinition, at: Vector2, from: Vector2):
	MapFeel.sound(&"clatter", -8.0, 1.0, at)
	var party = scene.get("party")
	if party != null and party is Node2D and from.is_finite():
		MapFeel.spawn(party, &"skitter", party.to_local(at), {"toward": at - from, "texture": item.icon})
		MapFeel.spawn(party, &"dust", party.to_local(at + Vector2(0.0, Grid.tiles(0.1))), {"strength": 0.6})


## Whoever of the party went into a hiding spot or came out of one since last time stirs it.
func _stir_hiding_spots(standing: Array):
	var now := {}
	for someone in standing:
		if someone.hiding:
			now[someone.key] = someone.tile
	if _hiding_known:
		for key in now:
			if _was_hiding.get(key) != now[key]:
				_stir_at(now[key])
		for key in _was_hiding:
			if now.get(key) != _was_hiding[key]:
				_stir_at(_was_hiding[key])
	_was_hiding = now
	_hiding_known = true


func _stir_at(tile: Vector2i):
	for spot in _hiding_spots:
		if is_instance_valid(spot) and tile_of(spot.global_position) == tile:
			spot.stir()
			return


## `guard` does not make `someone` out: if his look is on them all the same, close by, the world holds its breath - once a look.
func _near_miss(guard: Guard, someone: Dictionary):
	var pair := "%d:%s" % [guard.get_instance_id(), someone.key]
	var from := tile_of(guard.global_position)
	var over: bool = guard.kind != Guard.Kind.SENSOR and guard.kind != Guard.Kind.DOG and not guard.sees_nothing() \
		and Vector2(someone.tile - from).length() <= NEAR_MISS_TILES and sight.sees(from, guard.facing, someone.tile, guard.half_cone())
	if not over:
		_near.erase(pair)
		return
	if _near.has(pair):
		return
	_near[pair] = true
	var now := Time.get_ticks_msec() / 1000.0
	if now - _held_breath_at < HELD_BREATH_EVERY:
		return
	_held_breath_at = now
	held_breaths += 1
	SoundFollows.hush_for(SoundFollows.HUSH_SECONDS)
	# A beat skipped; or, with none going, one as the breath comes back.
	if _beat_in > 0.0:
		_beat_in += HEART_SLOW
	elif _heart != null and MapFeel.shown() and DisplayServer.get_name() != "headless":
		get_tree().create_timer(SoundFollows.HUSH_SECONDS, true, false, true).timeout.connect(_one_beat)


func _one_beat():
	if _heart != null and is_instance_valid(_heart) and _beat_in <= 0.0:
		_heart.volume_db = HEART_QUIET_DB
		_heart.play()


## The body being dragged has reached `at`: marks behind it, and a scrape now and then.
func _drag_felt(at: Vector2):
	if _dragged_from == Vector2.INF or at.distance_to(_dragged_from) > Grid.tiles(1.0):
		_dragged_from = at
		return
	var moved := at.distance_to(_dragged_from)
	if moved < Grid.tiles(DRAG_MARK_TILES):
		return
	LightView.leave_drag_mark(at + Vector2(0.0, Grid.tiles(0.3)), at - _dragged_from)
	_dragged_from = at
	_scraped += moved
	if _scraped >= Grid.tiles(DRAG_SCRAPE_TILES):
		_scraped = 0.0
		MapFeel.sound(&"body_drag", -14.0, 1.0, at)


## Who a throw from where the leader is would give him away to: tucked into a
## hiding spot, the arm going up over the barrels is the one thing about him
## that is not hidden - anybody with the spot in view sees it. Nobody, out in
## the open, where he is as seen as he is anyway.
func throw_watchers() -> Array:
	var watchers := []
	var party = _thrower()
	# Invisible, there is no arm to see going up.
	if party == null or party.leader == null or not is_hiding_spot(tile_of(party.leader.global_position)) or unseen(_leader_of(party)):
		return watchers
	var tile = tile_of(party.leader.global_position)
	for guard in guards:
		if is_instance_valid(guard) and not guard.knocked_out and sees(guard, tile):
			watchers.append(guard)
	return watchers


## Thrown from a hiding spot somebody has in view: he is known at once - or,
## by somebody who is nobody's guard, off they run to tell.
## `seen_by` and `at`: who saw it and from where, worked out as it was thrown (it lands later); else as things are now.
func _given_away_by_throwing(seen_by = null, at: Vector2 = Vector2.INF):
	if spotted_by != null:
		return
	var party = scene.get("party")
	if not at.is_finite():
		at = party.leader.global_position
	for guard in (throw_watchers() if seen_by == null else seen_by):
		if not is_instance_valid(guard) or guard.knocked_out:
			continue
		if guard.kind == Guard.Kind.CIVILIAN:
			_run_to_tell(guard, at)
			continue
		if scene.has_method("log_message"):
			scene.log_message("[color=yellow]%s[/color] saw that thrown.\n" % _name_of(guard))
		suspicion[guard] = 1.0
		guard.watching(at)
		_caught_by(guard)
		return


func _unhandled_input(event):
	if scene == null:
		return
	if event is InputEventMouseMotion:
		# Whose round to show, if it is known.
		_hovered = _guard_on(tile_of(_world_at(event.position)))
	if not marking_ready.is_empty():
		if event is InputEventMouseMotion:
			# The cone follows the pointer until the click lays it.
			queue_redraw()
		if event is InputEventMouseButton and event.pressed:
			get_viewport().set_input_as_handled()
			var hold := marking_ready
			marking_ready = {}
			if event.button_index == MOUSE_BUTTON_LEFT:
				var tile := tile_of(_world_at(event.position))
				var refused := ready_refusal(hold.key, hold.move, SkillDefinition.Trigger.ENTERS_AREA, tile)
				if refused != "" and scene.has_method("log_message"):
					scene.log_message(refused + ".\n")
				ready_outside(hold.key, hold.move, SkillDefinition.Trigger.ENTERS_AREA, tile)
		elif event.is_action_pressed("ui_cancel"):
			get_viewport().set_input_as_handled()
			marking_ready = {}
		return
	if not is_aiming():
		# Seeing through the familiar's eyes, nobody is in the party's reach.
		if not controlling_familiar():
			_click_on_guard(event)
		return
	if event is InputEventMouseButton and event.pressed:
		get_viewport().set_input_as_handled()
		if event.button_index == MOUSE_BUTTON_LEFT:
			throw_at(tile_of(_world_at(event.position)))
		else:
			cancel_throw()
	elif event is InputEventMouseMotion:
		queue_redraw()
	elif event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		cancel_throw()


## Where on the map a point on the screen is.
func _world_at(screen_position: Vector2) -> Vector2:
	return get_canvas_transform().affine_inverse() * screen_position


## --- Cat's Ears (Q) ---


## Listens: every guard heard, and so shown, walls or not, for EARS_SECONDS.
## Only on a map that hides guards out of sight - anywhere else they are all on
## show already.
func listen() -> bool:
	if spotted_by != null or _ears_cooldown > 0.0 or not hides_guards():
		return false
	_ears_left = EARS_SECONDS
	_ears_group = scene.get("party")
	# Counted from when it wears off, not from now.
	_ears_cooldown = EARS_SECONDS + EARS_COOLDOWN
	return true


func hides_guards() -> bool:
	return setup != null and setup.guards_seen_only_in_sight


func ears_left() -> float:
	return _ears_left


func ears_cooldown() -> float:
	return _ears_cooldown


## --- Knowing where they walk ---
##
## A guard's round is never shown for free. Found out - a duty roster read, a
## pocket picked, a conversation overheard, whatever sets his Route Known Flag
## - it is drawn while listening (Q), and while the pointer is on him.

## How a known round is drawn: a dotted line along it, a ring at each stop.
const ROUTE_COLOUR := Color(0.55, 0.85, 1.0, 0.75)
const ROUTE_DOT_TILES := 0.18

## The guard the pointer is on, for showing his round.
var _hovered: Guard = null


## Whether the pointer is on the map to point at anybody: the mouse always is,
## a pad's only while it is up.
func _pointing() -> bool:
	return not Pad.using_pad or Pad.pointer_showing()


## Whether the party has found out `guard`'s round.
func route_known(guard: Guard) -> bool:
	if not is_instance_valid(guard):
		return false
	# Or he told them himself, in a disguise he took at face value (tell_patrol).
	return (guard.route_known_flag != "" and Campaign.flag(guard.route_known_flag)) or Campaign.flag(ROUTE_TOLD + _id_of(guard))


## Whether `guard`'s round is drawn right now: known, and listening or pointed at.
func route_shown(guard: Guard) -> bool:
	return route_known(guard) and not guard.knocked_out and (_ears_left > 0.0 or (_hovered == guard and _pointing()))


## Every round drawn right now, as [guard, [positions...], whether it loops].
func shown_routes() -> Array:
	var shown := []
	for guard in guards:
		if is_instance_valid(guard) and route_shown(guard):
			var points: Array = guard.patrol_points()
			shown.append([guard, points if not points.is_empty() else [guard.post()], not guard.back_and_forth])
	return shown


func _draw_routes():
	for route in shown_routes():
		var points: Array = route[1]
		var stops := points.duplicate()
		if route[2] and points.size() > 2:
			stops.append(points[0])
		for i in range(stops.size() - 1):
			_dotted(to_local(stops[i]), to_local(stops[i + 1]))
		for point in points:
			draw_arc(to_local(point), Grid.tiles(0.28), 0.0, TAU, 24, ROUTE_COLOUR, 5.0)


func _dotted(from: Vector2, to: Vector2):
	var length := from.distance_to(to)
	var step: float = Grid.tiles(ROUTE_DOT_TILES * 2.0)
	var along: float = step * 0.5
	while along < length:
		draw_circle(from.lerp(to, along / length), Grid.tiles(0.05), ROUTE_COLOUR)
		along += step


## --- Where they think he is ---
##
## A guard out looking for somebody he saw is looking where he saw them: a
## ghost of the leader stands there, with a ring as far about it as the hiding
## spots he will look into (SEARCH_SPOTS_TILES) - so it is plain why a spot
## close by stopped being safe.

const GHOST_TINT := Color(0.8, 0.85, 1.0, 0.32)
const GHOST_RING := Color(0.8, 0.85, 1.0, 0.45)


## Where guards are looking for him right now, a tile apiece.
func sought_at() -> Array:
	var places := {}
	for guard in guards:
		if is_instance_valid(guard) and not guard.knocked_out and guard.is_hunting():
			places[tile_of(guard.last_seen)] = guard.last_seen
	return places.values()


func _draw_ghosts():
	var places := sought_at()
	if places.is_empty():
		return
	var party = scene.get("party")
	var leader = party.leader if party != null else null
	var frame: Dictionary = leader.current_frame() if leader != null and leader.has_method("current_frame") else {}
	for place in places:
		var centre = to_local(place)
		var segments := 20
		for i in segments:
			if i % 2 == 0:
				var a = TAU * i / segments
				draw_arc(centre, Grid.tiles(SEARCH_SPOTS_TILES), a, a + TAU / segments, 6, GHOST_RING, 5.0)
		if frame.is_empty():
			draw_circle(centre, Grid.tiles(0.3), GHOST_TINT)
			continue
		var size: Vector2 = frame.region.size
		var calibration: Vector2 = frame.get("art_scale", Vector2.ONE)
		draw_set_transform(centre + frame.offset * calibration, 0.0, calibration * Vector2(-1.0 if frame.flip else 1.0, 1.0))
		draw_texture_rect_region(frame.texture, Rect2(-size / 2.0, size), frame.region, GHOST_TINT)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


## --- Shifts ---
##
## A guard with an Hours under him keeps a shift: on the map only in his parts of the day - two on one post, one by day and one by
## night, say. Off it he is kept off the map (`off_shift`): hidden, still, out of `guards`, so he sees nothing, nobody sees him and
## no fight has him. As the hour turns with the party on the map, the shifts change while they watch (the designer, 2026-11-19:
## "Change while I watch"): the one going off walks to where the shift changes - his Hours' Elsewhere, a door or a gate - once his
## beat leaves him free (patrolling, or on his way back to it), and is gone from there; the one coming on walks in from there to
## his beat. Going off, he is still a guard: whatever catches his eye on the way draws him off it, and he goes again after. With no
## Elsewhere he fades off, and on, where he stands. The host keeps the shifts; a puppet shows them as the host's state says.
## PROPOSAL.

## How often the shifts are looked at, in seconds; how long a guard with nowhere to walk to takes to fade.
const SHIFT_CHECK_SECONDS := 1.0
const SHIFT_FADE_SECONDS := 0.8

## Guards off their shift, kept off the map until it comes round.
var off_shift: Array = []
var _shift_check := 0.0


## The Hours `guard` keeps, or null.
func _hours_of(guard: Node) -> Hours:
	for child in guard.get_children():
		if child is Hours:
			return child
	return null


## Whether `guard` keeps hours and this is not one of his.
func _off_his_shift(guard: Node) -> bool:
	var hours := _hours_of(guard)
	return hours != null and not hours.here_now()


## Where `guard`'s shift changes (his Hours' Elsewhere), or INF with nowhere.
func _changeover_of(guard: Node) -> Vector2:
	var hours := _hours_of(guard)
	var spot: Node2D = hours.get_node_or_null(hours.elsewhere) as Node2D if hours != null and hours.elsewhere != NodePath() else null
	return spot.global_position if spot != null else Vector2.INF


## `guard` off the map, his shift over.
func _take_off_shift(guard: Guard):
	guards.erase(guard)
	suspicion.erase(guard)
	if not off_shift.has(guard):
		off_shift.append(guard)
	guard.end_errand()
	guard.visible = false
	guard.modulate.a = 1.0
	guard.process_mode = Node.PROCESS_MODE_DISABLED
	_world_version += 1
	# A light he carried goes with him (carried_lights_moved only looks at those on the map).
	if _carried_light_tiles.has(guard):
		_carried_light_tiles.erase(guard)
		_relight()


## `guard` on his shift: in from where it changes, or faded in where he left off, and off to his beat.
func _bring_on_shift(guard: Guard):
	off_shift.erase(guard)
	if not guards.has(guard):
		guards.append(guard)
	suspicion[guard] = 0.0
	guard.process_mode = Node.PROCESS_MODE_INHERIT
	var changeover := _changeover_of(guard)
	if changeover.is_finite():
		guard.global_position = changeover
	else:
		guard.modulate.a = 0.0
		create_tween().tween_property(guard, "modulate:a", 1.0, SHIFT_FADE_SECONDS)
	guard.visible = guard_shown(guard)
	guard.back_to_beat()
	_world_version += 1


## Every SHIFT_CHECK_SECONDS on the host: whoever's shift is over goes, once free to; whoever's has come round comes on.
func _keep_the_shifts(delta: float):
	_shift_check -= delta
	if _shift_check > 0.0:
		return
	_shift_check = SHIFT_CHECK_SECONDS
	for guard in guards.duplicate():
		if not is_instance_valid(guard) or _hours_of(guard) == null or guard.knocked_out or _stashed.has(guard):
			continue
		var going := _off_his_shift(guard)
		if guard.mood == Guard.Mood.LEAVING_SHIFT:
			if not going:
				guard.end_errand()
			elif guard.errand_arrived():
				_take_off_shift(guard)
		elif going and guard.mood in [Guard.Mood.PATROLLING, Guard.Mood.RETURNING] and guard.modulate.a >= 1.0:
			var changeover := _changeover_of(guard)
			if changeover.is_finite():
				guard.send_on_errand(Guard.Mood.LEAVING_SHIFT, changeover, INF)
			else:
				create_tween().tween_property(guard, "modulate:a", 0.0, SHIFT_FADE_SECONDS).finished.connect(_faded_off.bind(guard))
	for guard in off_shift.duplicate():
		if not is_instance_valid(guard):
			off_shift.erase(guard)
		elif not _off_his_shift(guard):
			_bring_on_shift(guard)


## Faded off with nowhere to walk to: gone, unless something caught his eye meanwhile, or his shift came round again.
func _faded_off(guard: Guard):
	if not is_instance_valid(guard):
		return
	if _off_his_shift(guard) and guard.mood in [Guard.Mood.PATROLLING, Guard.Mood.RETURNING] and guards.has(guard):
		_take_off_shift(guard)
	else:
		guard.modulate.a = 1.0


## --- What the player sees ---


## Whether `guard` is on show to the player: always, unless this map hides
## guards out of sight - then only while the leader can see them, they are
## right beside him, they are growing sure of somebody, or he is listening. In
## co-op, either player's leader: what one of them sees, both are shown.
func guard_shown(guard: Guard) -> bool:
	if _stashed.has(guard):
		return false
	if not hides_guards() or _ears_left > 0.0 or suspicion.get(guard, 0.0) > 0.0 or spotted_by == guard:
		return true
	if detect_magic_left > 0.0 and (guard.kind == Guard.Kind.WARD or guard.kind == Guard.Kind.SENSOR):
		return true
	var party = scene.get("party")
	if party == null or party.leader == null:
		return true
	var to = tile_of(guard.global_position)
	# Or the familiar can - which is what seeing through its eyes is for.
	if familiar != null:
		var eyes := tile_of(familiar.global_position)
		if Vector2(to - eyes).length() <= REACH_TILES or sight.terrain_clear(eyes, to):
			return true
	for group in _groups():
		if not is_instance_valid(group) or group.leader == null:
			continue
		var from = tile_of(group.leader.global_position)
		if Vector2(to - from).length() <= REACH_TILES or sight.terrain_clear(from, to):
			return true
	return false


func _update_what_is_shown():
	for guard in guards:
		if is_instance_valid(guard):
			guard.visible = guard_shown(guard)


## --- Takedowns (left click) and pockets (right click) ---


## Whether `guard` is right beside the leader and has no idea: not watching,
## not wondering, and not looking at the tile he is on. Behind them, in short.
func unaware_beside(guard) -> bool:
	if not is_instance_valid(guard) or guard.knocked_out or not guard.moves():
		return false
	if suspicion.get(guard, 0.0) > 0.0 or guard.mood == Guard.Mood.WATCHING or guard.mood == Guard.Mood.SUSPICIOUS:
		return false
	var party = scene.get("party")
	if party == null or party.leader == null:
		return false
	var at = tile_of(party.leader.global_position)
	if Vector2(at - tile_of(guard.global_position)).length() > REACH_TILES:
		return false
	_refresh_seen(guard)
	return not _seen.get(guard, {}).has(at)


## Whether `guard` is within reach of the leader.
func _in_reach(guard) -> bool:
	var party = scene.get("party")
	if party == null or party.leader == null or not is_instance_valid(guard):
		return false
	return Vector2(tile_of(party.leader.global_position) - tile_of(guard.global_position)).length() <= REACH_TILES


## A left click on the map knocks a guard out, picks up a body beside him, or
## puts down the one he is dragging - into a hiding spot, if there is a free one
## within reach. A right click picks pockets, a body's included. The guard
## clicked on, if that is one it can be done to, or else whoever it can - so
## the click need not land on him exactly.
func _click_on_guard(event):
	if not (event is InputEventMouseButton and event.pressed):
		return
	if event.button_index != MOUSE_BUTTON_LEFT and event.button_index != MOUSE_BUTTON_RIGHT:
		return
	if spotted_by != null or (_lacing != null and _is_mine(_busy_group)) or (scene.has_method("is_holding") and scene.is_holding()):
		return
	var tile = tile_of(_world_at(event.position))
	# A right click on what a tether holds: that first, before anybody's pockets.
	if event.button_index == MOUSE_BUTTON_RIGHT and offer_letting_go(tile, Coop.player_of_event(event), event.position):
		get_viewport().set_input_as_handled()
		return
	# On a puppet the click is the host's to act on, as this machine's player's
	# (Net) - whatever it comes to there.
	if puppet:
		if Coop.player_of_event(event) != Coop.ANYONE or not Coop.on():
			var on_it := _guard_on(tile)
			Net.do_on_host("click", [event.button_index == MOUSE_BUTTON_RIGHT, tile, _id_of(on_it) if on_it != null else ""])
		return
	if click_at(tile, event.button_index == MOUSE_BUTTON_RIGHT):
		get_viewport().set_input_as_handled()


## A click on `tile` - `right`, or left - as _click_on_guard says: true when it
## did something. `called`: who was on it as another machine's player clicked
## (_id_of), who may have walked a step on since.
func click_at(tile: Vector2i, right: bool, called: String = "") -> bool:
	var clicked = _guard_on(tile)
	if called != "":
		for guard in guards:
			if is_instance_valid(guard) and _id_of(guard) == called:
				clicked = guard
	if right:
		return pick_pocket(clicked)
	if dragging() != null:
		return put_down(tile)
	if _can_drag(clicked):
		return drag(clicked)
	return take_down(clicked) or drag()


## Whoever is on `tile` and on show - or stuffed into a hiding spot there -
## or null.
func _guard_on(tile: Vector2i) -> Guard:
	for guard in guards:
		if is_instance_valid(guard) and (guard.visible or _stashed.has(guard)) and tile_of(guard.global_position) == tile:
			return guard
	return null


func _can_take_down(guard) -> bool:
	return is_instance_valid(guard) and guard.can_be_taken_down and unaware_beside(guard)


## Somebody knocked out has no idea of anything, so a body's pockets can be
## picked as well as an unaware guard's - one stuffed into a hiding spot too,
## from beside the spot.
func _can_rob(guard) -> bool:
	if not is_instance_valid(guard) or guard.picked or (guard.pockets.is_empty() and guard.picked_flag == ""):
		return false
	if guard.knocked_out:
		return _in_reach(guard)
	return unaware_beside(guard)


func _can_drag(guard) -> bool:
	return is_instance_valid(guard) and guard.knocked_out and not _stashed.has(guard) and guard != _dragging and _in_reach(guard)


## Who a left click would knock out right now - `preferred`, if he can be -
## or null.
func takedown_target(preferred = null) -> Guard:
	if _lacing != null and _is_mine(_busy_group):
		return null
	if _can_take_down(preferred):
		return preferred
	for guard in guards:
		if _can_take_down(guard):
			return guard
	return null


## Knocks out whoever is unaware beside the leader - `preferred`, if he is.
## They drop where they stand and stay there - until another guard's view
## falls on them.
## Whether `at` is on a Dark tile: a takedown there is not heard, and a body there is not found.
func _in_plain_darkness(at: Vector2) -> bool:
	var light = scene.get("light") if scene != null else null
	return light != null and light.level_at(tile_of(at)) == Light.Level.DARK


func take_down(preferred = null) -> bool:
	var guard = takedown_target(preferred)
	if guard == null or spotted_by != null:
		return false
	_seen_again()
	var taker = scene.get("party")
	guard.knock_out(guard.global_position - (taker.leader.global_position if taker != null and taker.leader != null else guard.global_position))
	_takedown_lands(guard)
	suspicion[guard] = 0.0
	_bodies[guard] = false
	guard.visible = true
	stats.takedowns += 1
	if scene.has_method("log_message"):
		scene.log_message("[color=yellow]%s[/color] is out cold.\n" % _name_of(guard))
	guard_hit(guard, leader_key())
	# Not quietly: anybody near enough comes to see what that was. But for in the dark.
	if not _in_plain_darkness(guard.global_position):
		make_noise(guard.global_position, TAKEDOWN_NOISE_TILES, true)
	# And seen by somebody who is nobody's guard, they run to tell.
	var party = scene.get("party")
	if party != null and party.leader != null:
		_witnesses(party.leader.global_position)
	return true


## --- The prompt ---
##
## What a click would do right now, shown right over whoever it would be done
## to - and, standing behind somebody who cannot be taken down, that he cannot,
## rather than nothing at all.


## [what it hangs over - a node, or a place on the map - [[button, what it
## does, whether it can], ...]], or [] when there is nothing to do.
func prompt() -> Array:
	if scene == null or spotted_by != null or (scene.has_method("is_holding") and scene.is_holding()):
		return []
	if dragging() != null:
		var spot = stash_spot()
		return [spot if spot != null else _dragging,
			[[Pad.key(&"take_down", "Left click"), "Hide the body here" if spot != null else "Put the body down", true]]]
	var over = null
	var lines := []
	var down = takedown_target()
	var body = drag_target()
	var rob = pocket_target()
	if down != null:
		over = down
		lines.append([Pad.key(&"take_down", "Left click"), "Take down", true])
	elif body != null:
		over = body
		lines.append([Pad.key(&"take_down", "Left click"), "Drag the body", true])
	else:
		var tough = _tough_one_behind()
		if tough != null:
			over = tough
			lines.append([Pad.key(&"take_down", "Left click"), "Can't be taken down", false])
	if rob != null:
		if over == null:
			over = rob
		lines.append([Pad.key(&"pick_pocket", "Right click"), "Pick pocket" if rob == over else "Pick %s's pocket" % _name_of(rob), true])
	else:
		# Nothing to lift, and evidence in the bag: the same key plants it.
		var framing = plant_target(over)
		if framing != null:
			if over == null:
				over = framing
			lines.append([Pad.key(&"pick_pocket", "Right click"), "Plant evidence" if framing == over else "Plant evidence on %s" % _name_of(framing), true])
	# Near enough to spring on somebody who has no idea he is there.
	var spring = ambush_target(over)
	if spring != null and ambush_refusal() == "":
		if over == null:
			over = spring
		lines.append([Pad.key(&"ambush"), "Ambush" if spring == over else "Ambush %s" % _name_of(spring), true])
	# In a disguise he takes at face value, beside a guard who could settle the
	# map - or who would, if a body had not been found. E, when E is not for
	# something else in reach.
	var calm = reassure_target()
	var no_word = reassure_refusal(calm)
	if calm != null and no_word != "Nothing to settle" and no_word != "Already talking" and scene.get("_current_target") == null:
		if over == null:
			over = calm
		lines.append([Pad.key(&"interact"), "Have a word" if no_word == "" else no_word, no_word == ""])
	if over == null:
		# Nobody to deal with, but something to hop over.
		var hop = vault_over()
		if not hop.is_empty():
			return [_tile_map.to_global(_tile_map.map_to_local(hop[0])), [[Pad.key(&"vault"), "Vault over", true]]]
	return [] if over == null else [over, lines]


## A guard he is right behind and unseen by who can never be taken down - a
## ward, or one set that way - so the prompt can say so.
func _tough_one_behind() -> Guard:
	var party = scene.get("party")
	if party == null or party.leader == null:
		return null
	var at = tile_of(party.leader.global_position)
	for guard in guards:
		if not is_instance_valid(guard) or guard.knocked_out:
			continue
		if guard.can_be_taken_down and guard.moves():
			continue
		if _in_reach(guard) and not sees(guard, at):
			return guard
	return null


## --- Bodies: dragged, and hidden ---


## The body a left click would pick up right now - `preferred`, if it can be -
## or null.
func drag_target(preferred = null) -> Guard:
	# One body at a time, between the two of them.
	if _dragging != null or ((_changing_into != "" or _lacing != null) and _is_mine(_busy_group)):
		return null
	if _can_drag(preferred):
		return preferred
	for guard in guards:
		if _can_drag(guard):
			return guard
	return null


## Picks up the body beside the leader - `preferred`, if it is one - to drag
## along behind the party at DRAG_PACE.
func drag(preferred = null) -> bool:
	var body = drag_target(preferred)
	var party = scene.get("party")
	if body == null or spotted_by != null or party == null or party.leader == null:
		return false
	_dragging = body
	_drag_group = party
	_drag_path = [body.global_position, party.leader.global_position]
	_set_pace()
	return true


## The body being dragged, or null - in co-op, by whoever is pressing: it is theirs to put down.
func dragging() -> Guard:
	return _dragging if _is_mine(_drag_group) else null


## Where a body would go if put down now: a free hiding spot within reach -
## the one on `tile`, if that is one - or null to leave it where it lies.
func stash_spot(tile: Vector2i = Vector2i(-99999, -99999)) -> HidingSpot:
	var party = scene.get("party")
	if party == null or party.leader == null:
		return null
	var at = tile_of(party.leader.global_position)
	var best: HidingSpot = null
	var best_gap := INF
	for spot in _hiding_spots:
		if not is_instance_valid(spot) or not spot.is_free():
			continue
		var spot_tile = tile_of(spot.global_position)
		var gap = Vector2(spot_tile - at).length()
		if gap > REACH_TILES:
			continue
		if spot_tile == tile:
			return spot
		if gap < best_gap:
			best = spot
			best_gap = gap
	return best


## Puts down the body being dragged: into a free hiding spot within reach -
## the one on `tile`, given one - out of sight of any guard not close by it,
## or else on the ground where it is.
func put_down(tile: Vector2i = Vector2i(-99999, -99999)) -> bool:
	if dragging() == null:
		return false
	var body = _dragging
	var spot = stash_spot(tile)
	_let_go()
	if spot == null:
		return true
	body.global_position = spot.global_position
	body.visible = false
	spot.holds_body = body
	_stashed[body] = spot
	_bodies.erase(body)
	# A body stuffed in never quite fits: a guard close by notices.
	_add_oddity(spot, "spot", DISTURBED_TILES)
	if scene.has_method("log_message"):
		scene.log_message("[color=yellow]%s[/color] is stuffed out of sight.\n" % _name_of(body))
	return true


## Whether `guard` is knocked out and stuffed into a hiding spot.
func is_stashed(guard) -> bool:
	return _stashed.has(guard)


func _let_go():
	_dragging = null
	_drag_path = []
	if scene != null:
		_set_pace()
	_drag_group = null


## Keeps the body being dragged a place behind the last of the party, along the
## way the leader has walked since picking it up - so it follows round corners
## rather than through them, and only moves once he has walked off from it.
func _drag_along():
	# Behind whoever picked it up, in co-op - not whoever pressed last.
	var party = _drag_group if _drag_group != null and is_instance_valid(_drag_group) else scene.get("party")
	if _dragging == null or party == null or party.leader == null:
		return
	if not is_instance_valid(_dragging):
		_let_go()
		return
	var leader_at: Vector2 = party.leader.global_position
	if _drag_path.back().distance_to(leader_at) > 0.5:
		_drag_path.append(leader_at)
	var remaining: float = party.follow_spacing * (party.followers.size() + 1)
	var at: Vector2 = _drag_path[0]
	var i := _drag_path.size() - 1
	while i > 0:
		var span = _drag_path[i].distance_to(_drag_path[i - 1])
		if span >= remaining:
			at = _drag_path[i].lerp(_drag_path[i - 1], remaining / maxf(span, 0.001))
			break
		remaining -= span
		i -= 1
	_dragging.global_position = at
	# A scrape, and marks behind it (Stealth, felt).
	_drag_felt(at)
	# Nothing further back than where the body is will be needed again.
	if i > 1:
		_drag_path = _drag_path.slice(i - 1)


## Whose pockets a right click would pick right now - `preferred`'s, if his
## can be - or null.
func pocket_target(preferred = null) -> Guard:
	if _lacing != null and _is_mine(_busy_group):
		return null
	if _can_rob(preferred):
		return preferred
	for guard in guards:
		if _can_rob(guard):
			return guard
	return null


## Lifts everything in the pockets of whoever is unaware beside the leader -
## `preferred`, if he is.
func pick_pocket(preferred = null) -> bool:
	var guard = pocket_target(preferred)
	# Nothing to lift: the same key slips evidence in instead (plant).
	if guard == null and spotted_by == null:
		return plant(preferred)
	if guard == null or spotted_by != null:
		return false
	_seen_again()
	var names := []
	for item_key in guard.pockets:
		if Campaign.give_item(leader_key(), item_key):
			var item = ItemDatabase.item(item_key)
			names.append(item.name if item != null else item_key)
	if guard.picked_message != "":
		names.append(guard.picked_message)
	guard.picked = true
	stats.pockets += 1
	if guard.picked_flag != "":
		Campaign.set_flag(guard.picked_flag)
	if scene.has_method("log_message"):
		scene.log_message("Lifted from [color=yellow]%s[/color]: %s.\n" % [_name_of(guard), ", ".join(names)])
	return true


## Whether `guard` is lying knocked out where somebody could find them, and
## has not been found yet.
func body_unfound(guard: Guard) -> bool:
	return _bodies.has(guard) and not _bodies[guard]


## A guard whose view falls on somebody knocked out puts the map a level more
## on edge for good, and goes to bring them round - see _found.
func _look_for_bodies(finder: Guard):
	if finder.kind == Guard.Kind.WARD or finder.kind == Guard.Kind.SENSOR or finder.sees_nothing():
		return
	for body in _bodies.keys():
		if _bodies[body] or not is_instance_valid(body):
			continue
		# In plain darkness (the designer, 2026-11-07): nobody finds a body on a Dark tile. A guard's torch lights it.
		if _in_plain_darkness(body.global_position):
			continue
		if _seen.get(finder, {}).has(tile_of(body.global_position)):
			_found(body, finder)
	# Hunting for somebody, he looks into the hiding spots about where he saw
	# them - and a body stuffed into one is as good as found.
	if not finder.is_hunting():
		return
	for body in _stashed.keys():
		if _stashed_found.has(body) or not is_instance_valid(body):
			continue
		var tile = tile_of(_stashed[body].global_position)
		if _seen.get(finder, {}).has(tile) and looks_behind_cover(finder, tile):
			_found(body, finder)


## `finder` has found `body`. A body is the one thing a watch cannot talk
## itself out of: the map goes a level more on edge and stays at least there
## (see raise_alert_level). Then somebody goes to bring him round - the finder,
## or the nearest guard who can when the finder is a dog or nobody's guard -
## and until then, and only then, a knocked-out guard stays down.
func _found(body: Guard, finder: Guard):
	var hidden_away = _stashed.has(body)
	if hidden_away:
		_stashed_found[body] = true
	else:
		_bodies[body] = true
	if not _alarmed_by.has(body):
		stats.bodies_found += 1
		_alarmed_by[body] = true
		raise_alert_level(true)
	if scene.has_method("log_message"):
		scene.log_message("[color=red]%s %s %s%s - the alert goes up, and will not come down below %s![/color]\n" % [
			_name_of(finder), "screams: they have found" if finder.kind == Guard.Kind.CIVILIAN else "has found",
			_name_of(body), ", hidden away" if hidden_away else "", ALERT_NAMES[level_of(alert_floor)]])
	_send_to_wake(body, finder)


## Whether `guard` could bring somebody round: a watchman or captain, on their
## feet and with their wits about them.
func _can_wake(guard) -> bool:
	return is_instance_valid(guard) and (guard.kind == Guard.Kind.WATCHMAN or guard.kind == Guard.Kind.CAPTAIN) \
		and not guard.knocked_out and not guard.mood in Guard.ABSORBED


## The nearest guard who could bring somebody round, leaving out `but`.
func _nearest_waker(to: Vector2, but: Array = []) -> Guard:
	var best: Guard = null
	var best_gap := INF
	for guard in guards:
		if but.has(guard) or not _can_wake(guard):
			continue
		var gap = guard.global_position.distance_to(to)
		if gap < best_gap:
			best = guard
			best_gap = gap
	return best


func _send_to_wake(body: Guard, finder: Guard):
	if _waking.has(body):
		return
	var waker = finder if _can_wake(finder) else _nearest_waker(body.global_position, [body])
	if waker == null:
		return
	_waking[body] = waker
	var at: Vector2 = body.global_position
	waker.send_on_errand(Guard.Mood.WAKING, at, WAKE_SECONDS, Callable(), _woken.bind(body, waker),
		Guard.INVESTIGATE_PACE, at)


## `waker` has spent long enough over `body` to bring him round - if he is
## still there to be brought round.
func _woken(body: Guard, waker: Guard):
	_waking.erase(body)
	if not is_instance_valid(body) or not body.knocked_out:
		return
	if body == _dragging or body.global_position.distance_to(waker.global_position) > Grid.tiles(REACH_TILES):
		# Dragged off while he was on his way: lying somewhere else now, to be
		# found there all over again.
		_bodies[body] = false
		return
	if _stashed.has(body):
		_stashed[body].holds_body = null
		_remove_oddity(_stashed[body])
		_stashed.erase(body)
		_stashed_found.erase(body)
	_bodies.erase(body)
	body.visible = true
	body.wake_up()
	suspicion[body] = 0.0
	if scene.has_method("log_message"):
		scene.log_message("[color=yellow]%s[/color] brings [color=yellow]%s[/color] round.\n" % [_name_of(waker), _name_of(body)])


## Anybody on the way to wake a body who has been drawn off it - knocked out
## themselves, or off after somebody they saw: the body is lying there to be
## found again, without putting the map up a second time.
func _check_on_wakers():
	for body in _waking.keys():
		var waker = _waking[body]
		if is_instance_valid(waker) and waker.mood == Guard.Mood.WAKING and not waker.knocked_out:
			continue
		_waking.erase(body)
		if not is_instance_valid(body) or not body.knocked_out:
			continue
		if _stashed.has(body):
			_stashed_found.erase(body)
		else:
			_bodies[body] = false


## --- A word in the right ear (E, beside a guard) ---
##
## In a disguise a guard takes at face value, a word with him - been round, it
## is nothing - and he passes it on: the map settles a level. E beside him, when
## there is nothing else there to use; once a guard, never below where a found
## body pinned it, and standing still for it where anybody the disguise does
## not fool might be looking. A guard with Small Talk set plays that
## conversation instead, and it is the conversation that settles the map, if
## anything does - `do Campaign.settle_alert()`, as any conversation can.

## What gets said, a line each: his, then the guard's. Picked by the guard, so
## the same guard always says the same thing.
const WORD_SAID := ["All quiet out back.", "Been round the stores - nothing there.", "Rats, that's all it was.",
	"Nothing to worry about out there."]
const WORD_ANSWERED := ["Good. I'll pass it on.", "Thank the gods for that.", "Right. Back to it, then.",
	"Glad to hear it."]

## What the leader is saying this moment, over his head, or "".
var leader_says := ""


## Whether a word with `guard` could be had: beside him, in a disguise he takes
## at face value, and him calm and about his business.
func _can_reassure(guard) -> bool:
	if not is_instance_valid(guard) or guard.reassured or not _in_reach(guard):
		return false
	if guard.kind != Guard.Kind.WATCHMAN and guard.kind != Guard.Kind.CAPTAIN:
		return false
	if guard.sees_nothing() or suspicion.get(guard, 0.0) > 0.0 or not guard.is_free():
		return false
	var worn = worn_by(leader_key())
	return worn != "" and not guard.sees_through(_worn_item(worn))


## Who a word would be had with right now - `preferred`, if it can be - or null.
func reassure_target(preferred = null) -> Guard:
	if _can_reassure(preferred):
		return preferred
	for guard in guards:
		if _can_reassure(guard):
			return guard
	return null


## Why a word would come to nothing right now, or "". A guard with something
## of his own to say is always worth a word.
func reassure_refusal(guard = null) -> String:
	if spotted_by != null:
		return "Too late for that"
	if _reassuring != null:
		return "Already talking"
	if dragging() != null or _changing_into != "" or _lacing != null:
		return "Not now"
	if guard == null:
		guard = reassure_target()
	if is_instance_valid(guard) and guard.small_talk != null:
		return ""
	if level_of(alert) == 0:
		return "Nothing to settle"
	if level_of(alert) <= level_of(alert_floor):
		return "They won't settle - a body was found"
	return ""


## E beside a guard the disguise fools, with nothing else there to use: a word
## with him. True when it was had.
func talk_on_interact() -> bool:
	# In co-op, in reach of whoever pressed: `_current_target` is the first player's.
	var in_reach = scene._nearest_interactable() if Coop.on() and scene.has_method("_nearest_interactable") else scene.get("_current_target")
	if in_reach != null:
		return false
	return reassure()


## Has a word with whoever is beside the leader and fooled by his disguise -
## `preferred`, if that is one: REASSURE_SECONDS standing still, a line each,
## and then the map is a level calmer - or his own conversation, if he has
## one. False, and nothing started, when there is nobody to have one with or
## it would come to nothing.
func reassure(preferred = null) -> bool:
	var guard = reassure_target(preferred)
	var party = scene.get("party")
	if guard == null or reassure_refusal(guard) != "" or party == null or party.leader == null:
		return false
	if scene.has_method("is_holding") and scene.is_holding():
		return false
	_seen_again()
	guard.reassured = true
	if guard.small_talk != null:
		_small_talk(guard)
		return true
	_reassuring = guard
	_busy_with(party, &"talk")
	guard.send_on_errand(Guard.Mood.CHATTING, guard.global_position, REASSURE_SECONDS, Callable(),
		_reassured.bind(guard), 1.0, party.leader.global_position)
	return true


## His own conversation, everything waiting on it.
func _small_talk(guard: Guard):
	var manager = get_node_or_null("/root/DialogueManager")
	if manager == null:
		return
	guard.facing = (scene.party.leader.global_position - guard.global_position).normalized()
	# Who it is with, for whatever the conversation asks of him ("Talking in disguise").
	_talking_to = guard
	if scene.has_method("begin_blocking_interaction"):
		scene.begin_blocking_interaction()
	manager.dialogue_ended.connect(_after_small_talk, CONNECT_ONE_SHOT)
	manager.show_dialogue_balloon_scene("res://ui/dialogue_balloon.tscn", guard.small_talk,
		guard.small_talk_title if guard.small_talk_title != "" else "start")


func _after_small_talk(_resource):
	_talking_to = null
	if scene != null and is_instance_valid(scene) and scene.has_method("end_blocking_interaction"):
		scene.end_blocking_interaction()


func _reassured(guard: Guard):
	_stop_reassuring()
	settle(1, "[color=yellow]%s[/color] passes it on" % _name_of(guard))


## Settles the map `levels` levels, as far as the floor allows, and says so -
## `who` passing it on, given. What a word with a guard does, and what a
## conversation or anything used can do too (see Campaign.settle_alert and
## Interactable's Settles Alert). True when it went down at all.
func settle(levels: int = 1, who: String = "") -> bool:
	var lowered := false
	for i in levels:
		if lower_alert_level():
			lowered = true
	if scene != null and scene.has_method("log_message"):
		if lowered:
			scene.log_message("%s - the guards settle. [color=lightgreen]%s[/color].\n" % [
				who if who != "" else "Word goes round", alert_level()])
		elif level_of(alert) > 0:
			scene.log_message("The guards will not settle below %s - a body was found.\n" % ALERT_NAMES[level_of(alert_floor)])
	return lowered


## The line each while a word is being had: his first, then the guard's.
func _say_the_word():
	if _reassuring == null or not is_instance_valid(_reassuring):
		return
	var pick = absi(hash(String(_reassuring.name))) % WORD_SAID.size()
	var said = REASSURE_SECONDS - _reassuring.errand_left() if _reassuring.errand_arrived() else 0.0
	if said < REASSURE_SECONDS / 2.0:
		leader_says = WORD_SAID[pick]
		saying.erase(_reassuring)
	else:
		leader_says = ""
		saying[_reassuring] = [WORD_ANSWERED[pick], true]


## Lets go of whoever he was talking to, finished or not.
func _stop_reassuring():
	if _reassuring != null and is_instance_valid(_reassuring):
		saying.erase(_reassuring)
	leader_says = ""
	_reassuring = null
	_busy_no_more(&"talk")


## A word cut short - he was knocked out, or saw something - settles nothing.
func _check_on_reassuring():
	if _reassuring == null:
		return
	if not is_instance_valid(_reassuring) or _reassuring.mood != Guard.Mood.CHATTING or _reassuring.knocked_out:
		_stop_reassuring()
		return
	_say_the_word()


## --- Questioning ---


## `guard` stops the party for questions. Everything waits on the answers.
func _question(guard: Guard):
	guard.questioned = true
	var manager = get_node_or_null("/root/DialogueManager")
	if manager == null:
		return
	if scene.has_method("begin_blocking_interaction"):
		scene.begin_blocking_interaction()
	if scene.has_method("log_message"):
		scene.log_message("[color=yellow]%s[/color] stops you.\n" % _name_of(guard))
	manager.dialogue_ended.connect(_after_questions.bind(guard), CONNECT_ONE_SHOT)
	manager.show_dialogue_balloon_scene("res://ui/dialogue_balloon.tscn", guard.questions,
		guard.questions_title if guard.questions_title != "" else "start")


## How the questions went: the passed flag set, the guard is fooled for good and
## goes back to his business; not set, he is sure.
func _after_questions(_resource, guard: Guard):
	answered(guard)


## Settles a questioning by the passed flag - what happens when its
## conversation ends. Public so it can be settled without one, for testing.
func answered(guard: Guard):
	if scene != null and scene.has_method("end_blocking_interaction"):
		scene.end_blocking_interaction()
	if not is_instance_valid(guard):
		return
	if guard.passed_flag != "" and Campaign.flag(guard.passed_flag):
		guard.fooled = true
		suspicion[guard] = 0.0
		guard.mood = Guard.Mood.PATROLLING
		if scene.has_method("log_message"):
			scene.log_message("[color=yellow]%s[/color] waves you on.\n" % _name_of(guard))
	else:
		_caught_by(guard)


## --- A clean run ---


## Whether no guard has so much as begun to notice anybody on this map.
func never_noticed() -> bool:
	return not _noticed_ever


func _name_of(guard: Guard) -> String:
	if guard.display_name != "":
		return guard.display_name
	var definition = CombatantDatabase.combatants.get(guard.combatant_key)
	return definition.name if definition != null else String(guard.name)


## What marks this map's guards as dealt with once the fight is won.
func trigger() -> String:
	if setup != null and setup.trigger_id != "":
		return setup.trigger_id
	return "stealth:%s" % scene.map_path()


func tile_of(world_position: Vector2) -> Vector2i:
	return _tile_map.local_to_map(_tile_map.to_local(world_position))


## Every tile the guards can see between them right now.
func seen_tiles() -> Dictionary:
	var all := {}
	for guard in guards:
		# Only those on show and awake: a map that hides guards out of sight
		# hides what they are looking at too.
		if is_instance_valid(guard) and not guard.knocked_out and guard.visible:
			all.merge(_seen.get(guard, {}))
	return all


## --- Whose gaze matters, in a disguise ---
##
## Out of disguise every guard's view is danger. In one, some take it at face
## value and some see straight through it, and the tint says which: purple for
## a guard who sees through it, amber for one who sees through it but would
## stop him with questions first, a faint grey for one it fools. Hovering a
## disguise on the bar shows the same for that one, before he puts it on.

enum Gaze { SEES, ASKS, FOOLED }
const GAZE_FILL := [SEEN_FILL, Color(0.95, 0.66, 0.2, 0.2), Color(0.75, 0.78, 0.82, 0.1)]
const GAZE_EDGE := [SEEN_EDGE, Color(1.0, 0.75, 0.3, 0.75), Color(0.8, 0.83, 0.88, 0.55)]

## The disguise being looked at on the bar, by item key, or "" - drawn as if
## the leader had it on.
var preview_disguise := ""


## What `guard`'s gaze means to the party as they are dressed - or with the
## leader in `leader_in` instead, given one: SEES somebody for who they are
## (anybody out of disguise, or in one this guard sees through), ASKS if he sees
## through it but has questions to ask first, FOOLED if he takes everybody at
## face value.
func gaze_of(guard: Guard, leader_in: String = "") -> int:
	var standing := _party_standing()
	if standing.is_empty():
		return Gaze.SEES
	# A magic sensor: danger only to a working spell - the familiar, anybody
	# invisible. To everybody else it is nothing.
	if guard.kind == Guard.Kind.SENSOR:
		return Gaze.SEES if (familiar != null and (not familiar.form.nothing_notices or (familiar.form.resource_path == OutsideMoves.ARCANE_EYE_FORM))) or standing.any(func(someone): return unseen(someone.key)) else Gaze.FOOLED
	var asks := false
	for someone in standing:
		# Somebody invisible is nothing to his eyes - though not to a nose.
		if unseen(someone.key) and guard.kind != Guard.Kind.DOG:
			continue
		var worn: String = leader_in if leader_in != "" and someone.key == leader_key() else worn_by(someone.key)
		if worn == "":
			return Gaze.SEES
		if guard.sees_through(_worn_item(worn)):
			if guard.questions != null and not guard.questioned:
				asks = true
			else:
				return Gaze.SEES
	return Gaze.ASKS if asks else Gaze.FOOLED


## Every tile watched right now, by what the gaze on it means - where two
## overlap, the worse of the two: [SEES tiles, ASKS tiles, FOOLED tiles].
func seen_by_gaze() -> Array:
	var sorted := [{}, {}, {}]
	for guard in guards:
		if not is_instance_valid(guard) or guard.knocked_out or not guard.visible:
			continue
		var gaze: int = gaze_of(guard, preview_disguise)
		for tile in _seen.get(guard, {}):
			var worst: int = gaze
			if sorted[Gaze.SEES].has(tile):
				continue
			if sorted[Gaze.ASKS].has(tile):
				worst = mini(worst, Gaze.ASKS)
				sorted[Gaze.ASKS].erase(tile)
			sorted[Gaze.FOOLED].erase(tile)
			sorted[worst][tile] = true
	return sorted


## Whether `guard` can see `tile` right now - the same answer the map draws.
func sees(guard: Guard, tile: Vector2i) -> bool:
	_refresh_seen(guard)
	return _seen.get(guard, {}).has(tile)


## --- A puppet (Net) ---
##
## Over a network only the host's watch decides anything - who is seen, how
## sure each guard is, the alert, who is caught. On the joiner the watch is a
## puppet: its guards are puppets too (Guard.puppet), and it takes how things
## stand from the host (apply_net_state) - each guard's place, facing, mood and
## suspicion, the alert, the doors, the lamps and what is still lying about,
## who wears what, what somebody stands still for, the bodies and what is said -
## and only draws: the party's disguises, what each guard sees, the meters. What
## its own player does goes to the host (Net.HOSTS_PRESSES, do_on_host) - but for
## a dash and a vault, which move their own line, here.

var puppet := false


## How things stand here, for a puppet watch on the other machine.
func net_state() -> Dictionary:
	var state := {"alert": alert, "floor": alert_floor, "guards": {}, "doors": {}, "lamps": {}, "pickups": []}
	for guard in guards:
		if is_instance_valid(guard):
			state.guards[_id_of(guard)] = [guard.global_position, guard.facing, int(guard.mood), guard.knocked_out,
				guard.visible, float(suspicion.get(guard, 0.0)), guard.torch_out]
	for door in _doors:
		if is_instance_valid(door):
			state.doors[_id_of(door)] = door.is_open
	for lamp in _lamps:
		if is_instance_valid(lamp):
			state.lamps[_id_of(lamp)] = lamp.lit
	for pickup in _pickups:
		if is_instance_valid(pickup) and pickup.visible:
			state.pickups.append(_id_of(pickup))
	# What is the party's as a whole: listening, who is unseen, and what is
	# readied - for the joiner's screen to show as this one does.
	state["ears"] = [_ears_left, _ears_cooldown, _ears_group.player if _ears_group != null and is_instance_valid(_ears_group) else -1]
	state["unseen"] = _unseen.duplicate()
	state["seeming"] = _seeming.duplicate()
	state["company"] = company_left
	state["detect"] = detect_magic_left
	var tethers := {}
	for key in outside_tethers:
		tethers[key] = [outside_tethers[key].name, outside_tethers[key].bar, outside_tethers[key].max, _tether_tile(key)]
	state["tethers"] = tethers
	var readied := {}
	for key in readied_outside:
		readied[key] = [readied_outside[key].move, readied_outside[key].trigger, readied_outside[key].area.keys()]
	state["readied"] = readied
	# Whose group drags a body, for the joiner's own group to walk at its pace.
	state["dragger"] = _drag_group.player if _dragging != null and _drag_group != null and is_instance_valid(_drag_group) else -1
	state["dragged"] = _id_of(_dragging) if _dragging != null and is_instance_valid(_dragging) else ""
	# Who wears what; what one of them stands still for, and how much longer; who was noticed last, for what, and whether anybody
	# ever was; and what is being said.
	state["worn"] = _worn.duplicate()
	state["busy"] = _busy_said()
	state["noticed"] = [last_seen_key, last_cause, maxi(last_seen_until - Time.get_ticks_msec(), 0), _noticed_ever]
	var lines := {}
	for guard in saying:
		if is_instance_valid(guard):
			lines[_id_of(guard)] = saying[guard]
	state["saying"] = [lines, leader_says]
	# Bodies out of sight, and where; suppers eaten, or with something stirred in; noises still ringing; and what the goals under the
	# bar go by (objective_state).
	var stashed := {}
	for guard in _stashed:
		if is_instance_valid(guard) and is_instance_valid(_stashed[guard]):
			stashed[_id_of(guard)] = _id_of(_stashed[guard])
	state["stashed"] = stashed
	var suppers := {}
	for edible in _edibles:
		if is_instance_valid(edible) and (edible.eaten or edible.poisoned_with != ""):
			suppers[_id_of(edible)] = [edible.eaten, edible.poisoned_with]
	state["suppers"] = suppers
	var now := Time.get_ticks_msec() / 1000.0
	state["ripples"] = _ripples.filter(func(ripple): return now - ripple[1] < RIPPLE_SECONDS).map(func(ripple): return [ripple[0], now - ripple[1], ripple[2]])
	state["goals"] = [_ever_alarmed, stats.takedowns, stats.sedated, stats.poisoned]
	state["map"] = scene.map_path()
	return state


## What somebody is standing still for (_busy_at), for the joiner: [what, whose player, who, the disguise or the poison, the supper
## or the guard, how much longer] - or [] for nothing.
func _busy_said() -> Array:
	if _busy_at == &"" or _busy_group == null or not is_instance_valid(_busy_group):
		return []
	match _busy_at:
		&"change":
			return ["change", _busy_group.player, _busy_key, _changing_into, "", _change_left]
		&"lace":
			return ["lace", _busy_group.player, _busy_key, _lacing_with, _id_of(_lacing) if is_instance_valid(_lacing) else "", _lace_left]
	return ["talk", _busy_group.player, _busy_key, "", _id_of(_reassuring) if is_instance_valid(_reassuring) else "", 0.0]


## On a puppet: that (_busy_said on the host), shown and kept to here - whoever it is stands still, this machine's own player too.
func _busy_there(said):
	var what := &""
	var group: ExplorationParty = null
	if said is Array and said.size() == 6 and typeof(said[0]) == TYPE_STRING and typeof(said[1]) == TYPE_INT and typeof(said[2]) == TYPE_STRING \
			and typeof(said[3]) == TYPE_STRING and typeof(said[4]) == TYPE_STRING and is_instance_valid(scene.groups.get(said[1])):
		what = StringName(said[0])
		group = scene.groups[said[1]]
	if what != _busy_at or group != _busy_group:
		match _busy_at:
			&"change": _stop_changing()
			&"lace": _stop_lacing()
			&"talk": _stop_reassuring()
		if what in [&"change", &"lace", &"talk"] and is_instance_valid(group) and group.leader != null:
			_busy_at = what
			_busy_group = group
			group.rooted = true
			match what:
				&"change": _start_shuffle(group)
				&"lace": _start_fidget(group.leader)
	if _busy_at == &"" or what != _busy_at:
		return
	_busy_key = said[2]
	match _busy_at:
		&"change":
			_changing_into = said[3]
			_change_left = maxf(float(said[5]), 0.0)
		&"lace":
			_lacing_with = said[3]
			_lace_left = maxf(float(said[5]), 0.0)
			_lacing = _map.get_node_or_null(NodePath(said[4])) as Edible if said[4] != "" else null
		&"talk":
			_reassuring = _guard_called(said[4])


## The guard known by `called` (_id_of), or null.
func _guard_called(called: String) -> Guard:
	for guard in guards:
		if called != "" and is_instance_valid(guard) and _id_of(guard) == called:
			return guard
	return null


## On a puppet: how things stand on the host's map (net_state there) - all of it, or the parts of it that are said this time
## (Net.WATCHED_OFTEN). A part not in it stands as it did.
func apply_net_state(state: Dictionary):
	if not puppet or _map == null or state.get("map", scene.map_path()) != scene.map_path():
		return
	alert = clampf(float(state.get("alert", alert)), 0.0, 1.0)
	alert_floor = clampf(float(state.get("floor", alert_floor)), 0.0, 1.0)
	var theirs = state.get("guards")
	if theirs is Dictionary:
		for guard in guards:
			if not is_instance_valid(guard):
				continue
			var said = theirs.get(_id_of(guard))
			if not said is Array or said.size() < 6 or typeof(said[0]) != TYPE_VECTOR2 or typeof(said[1]) != TYPE_VECTOR2:
				# Gone on the host - beaten, marched off.
				guard.visible = false
				continue
			guard.puppet_to(said[0], said[1], clampi(int(said[2]), 0, Guard.Mood.size() - 1), bool(said[3]), bool(said[4]))
			var sure := clampf(float(said[5]), 0.0, 1.0)
			if sure > suspicion.get(guard, 0.0):
				_growing_there_until = Time.get_ticks_msec() + GROWING_HOLDS_MSEC
			suspicion[guard] = sure
			if said.size() > 6 and bool(said[6]) != guard.torch_out:
				guard.torch_out = bool(said[6])
				_relight()
	var doors = state.get("doors", {})
	if doors is Dictionary:
		for door in _doors:
			if is_instance_valid(door) and doors.has(_id_of(door)) and bool(doors[_id_of(door)]) != door.is_open:
				door.set_open(bool(doors[_id_of(door)]))
				_apply_door(door)
	var lamps = state.get("lamps", {})
	var relit := false
	if lamps is Dictionary:
		for lamp in _lamps:
			if is_instance_valid(lamp) and lamps.has(_id_of(lamp)) and bool(lamps[_id_of(lamp)]) != lamp.lit:
				lamp.set_lit(bool(lamps[_id_of(lamp)]))
				relit = true
	if relit:
		_relight()
	var lying = state.get("pickups")
	if lying is Array:
		for pickup in _pickups:
			if is_instance_valid(pickup) and pickup.visible and not lying.has(_id_of(pickup)):
				pickup.visible = false
	var ears = state.get("ears", [])
	if ears is Array and ears.size() == 3:
		_ears_left = maxf(float(ears[0]), 0.0)
		_ears_cooldown = maxf(float(ears[1]), 0.0)
		_ears_group = scene.groups.get(ears[2])
	var ringing = state.get("ripples")
	if ringing is Array:
		_ripples.clear()
		for ripple in ringing:
			if ripple is Array and ripple.size() == 3 and typeof(ripple[0]) == TYPE_VECTOR2:
				_ripples.append([ripple[0], Time.get_ticks_msec() / 1000.0 - float(ripple[1]), float(ripple[2])])
	var company: float = state.get("company", company_left)
	if (company > 0.0) != (company_left > 0.0):
		_world_version += 1
		_seen_key.clear()
	company_left = company
	var unseen = state.get("unseen")
	if unseen is Dictionary:
		_unseen.clear()
		for key in unseen:
			if typeof(key) == TYPE_STRING:
				_unseen[key] = float(unseen[key])
	detect_magic_left = maxf(float(state.get("detect", detect_magic_left)), 0.0)
	if detect_magic_left > 0.0:
		_show_the_magic()
	var tethers = state.get("tethers")
	if tethers is Dictionary:
		outside_tethers.clear()
		for key in tethers:
			var said = tethers[key]
			if typeof(key) == TYPE_STRING and said is Array and said.size() == 4 and typeof(said[0]) == TYPE_STRING and typeof(said[3]) == TYPE_VECTOR2I:
				outside_tethers[key] = {"name": said[0], "bar": float(said[1]), "max": float(said[2]), "tile": said[3]}
		_show_outside_tethers()
	var seeming = state.get("seeming")
	if seeming is Dictionary:
		_seeming.clear()
		for key in seeming:
			if typeof(key) == TYPE_STRING:
				_seeming[key] = float(seeming[key])
	var readied = state.get("readied")
	if readied is Dictionary:
		var shown := {}
		for key in readied:
			var said = readied[key]
			if typeof(key) == TYPE_STRING and said is Array and said.size() == 3 and said[2] is Array:
				var area := {}
				for tile in said[2]:
					if typeof(tile) == TYPE_VECTOR2I:
						area[tile] = true
				shown[key] = {"move": str(said[0]), "trigger": int(said[1]), "area": area, "centre": NO_TILE, "watched": null,
					"near": [], "inside": []}
		if var_to_str(shown.keys()) != var_to_str(readied_outside.keys()) or shown.size() != readied_outside.size():
			queue_redraw()
		readied_outside = shown
	if state.has("dragger"):
		_dragged_by = state.dragger if typeof(state.dragger) == TYPE_INT else -1
		_dragging = _guard_called(str(state.get("dragged", "")))
		_drag_group = scene.groups.get(_dragged_by) if _dragging != null else null
	_stashed_there(state.get("stashed"))
	var suppers = state.get("suppers")
	if suppers is Dictionary:
		for edible in _edibles:
			var had = suppers.get(_id_of(edible)) if is_instance_valid(edible) else null
			if had is Array and had.size() == 2 and typeof(had[0]) == TYPE_BOOL and typeof(had[1]) == TYPE_STRING:
				edible.poisoned_with = had[1]
				if had[0] and not edible.eaten:
					edible.mark_eaten()
	var goals = state.get("goals")
	if goals is Array and goals.size() == 4 and range(1, 4).all(func(i): return typeof(goals[i]) == TYPE_INT):
		_ever_alarmed = bool(goals[0])
		stats.takedowns = goals[1]
		stats.sedated = goals[2]
		stats.poisoned = goals[3]
	var worn = state.get("worn")
	if worn is Dictionary:
		_worn.clear()
		for key in worn:
			if typeof(key) == TYPE_STRING and typeof(worn[key]) == TYPE_STRING and ItemDatabase.item(worn[key]) != null:
				_worn[key] = worn[key]
	if state.has("busy"):
		_busy_there(state.busy)
	var noticed = state.get("noticed")
	if noticed is Array and noticed.size() == 4 and typeof(noticed[2]) == TYPE_INT:
		last_seen_key = str(noticed[0])
		last_cause = str(noticed[1])
		last_seen_until = Time.get_ticks_msec() + clampi(noticed[2], 0, 10000) if noticed[2] > 0 else 0
		_noticed_ever = bool(noticed[3])
	var talk = state.get("saying")
	if talk is Array and talk.size() == 2 and talk[0] is Dictionary:
		saying.clear()
		leader_says = str(talk[1])
		for called in talk[0]:
			var line = talk[0][called]
			var guard := _guard_called(str(called))
			if guard != null and line is Array and line.size() == 2:
				saying[guard] = [str(line[0]), bool(line[1])]


## On a puppet: the bodies the host has stuffed out of sight, and where - {guard: hiding spot}, by _id_of. Nobody can hide there, nor
## drag them off.
func _stashed_there(said):
	if not said is Dictionary:
		return
	for guard in _stashed.keys():
		if not is_instance_valid(guard) or not said.has(_id_of(guard)):
			if is_instance_valid(_stashed[guard]):
				_stashed[guard].holds_body = null
			_stashed.erase(guard)
	for called in said:
		var guard := _guard_called(str(called))
		var spot = _map.get_node_or_null(NodePath(str(said[called])))
		if guard != null and spot is HidingSpot and _stashed.get(guard) != spot:
			spot.holds_body = guard
			_stashed[guard] = spot


## On a puppet: somebody is being made out for as long as a guard has grown surer of them this short a while ago - longer than the
## host leaves between one word and the next, one lost on the way among them.
const GROWING_HOLDS_MSEC := 350
var _growing_there_until := 0


func _play_puppet(delta: float):
	_dress_the_party()
	# Its own player's dash is this machine's, and how long a change has left runs on between one word of the host's and the next.
	_rest_the_dash(delta)
	_change_left = maxf(_change_left - delta, 0.0)
	_lace_left = maxf(_lace_left - delta, 0.0)
	# This machine's own group walks here: at a body's pace, creeping, as here.
	_set_pace()
	for guard in guards:
		if is_instance_valid(guard) and not guard.knocked_out:
			_refresh_seen(guard)
	# And it is felt here as there: the start as a look falls on somebody, the edges of the screen, the heart; a hiding spot stirring.
	_stir_hiding_spots(_party_standing())
	var watched := Time.get_ticks_msec() < _growing_there_until
	if watched and not _was_watched:
		_startle()
	_was_watched = watched
	_feel_watched(delta, watched)
	# What they see, as they turn, the noises spreading and an aim following the pointer. (Drawn once, as the map came up, it stayed
	# on this screen as it was then, until 2026-12-25.)
	queue_redraw()
	_meters.queue_redraw()


## Whether the map has been seen with no change of scene under way (_process).
var _has_come_up := false


## Whether the map is on its way out, the screen fading: held as it is, and nobody is caught any more - a fight begun now would be
## lost with the map, and wherever they were going with it. The fade the map came up under is no leaving.
func is_going() -> bool:
	return _has_come_up and SceneTransition.is_changing()


func _process(delta):
	if scene == null:
		return
	if puppet:
		_play_puppet(delta)
		return
	_dress_the_party()
	_age_prints()
	if spotted_by != null:
		# Still drawing: the "!" is popping.
		_meters.queue_redraw()
		return
	_has_come_up = _has_come_up or not SceneTransition.is_changing()
	if is_going():
		leave_the_company()
	var holding: bool = is_going() or (scene.has_method("is_holding") and scene.is_holding())
	for guard in guards:
		if is_instance_valid(guard):
			guard.holding = holding
	if familiar != null:
		familiar.holding = holding
	# Waiting things out, while nothing else holds the game.
	_hurry(patient() and not holding)
	if holding:
		return
	stats.seconds += delta
	_rest_the_dash(delta)
	_ears_cooldown = maxf(0.0, _ears_cooldown - delta)
	_ears_left = maxf(0.0, _ears_left - delta)
	_wear_off_invisibility(delta)
	_wear_off_seeming()
	_fray_outside(delta)
	_company_goes_on(delta)
	_keep_the_shifts(delta)
	_watch_readied()
	if _changing_into != "":
		_change_left -= delta
		if _change_left <= 0.0:
			_finish_change()
	if _lacing != null:
		_lace_left -= delta
		if _lace_left <= 0.0:
			_finish_lacing()
	_update_doors()
	_caltrops_underfoot()
	_drag_along()
	_check_framed(delta)
	_set_pace()
	_listen_to_feet(delta)
	_apply_alert()
	var standing := _party_standing()
	# Into a hiding spot or out of one, it stirs (Stealth, felt).
	_stir_hiding_spots(standing)
	var watched := false
	for guard in guards:
		if not is_instance_valid(guard) or guard.knocked_out:
			continue
		_refresh_seen(guard)
		if guard.mood == Guard.Mood.REPORTING:
			# Running to tell somebody: no mind for anything else.
			continue
		var from = tile_of(guard.global_position)
		# Whoever in view they are growing sure of fastest, and where they are.
		var rate := 0.0
		var seen_at := Vector2.ZERO
		var seen_disguised := false
		var caught_at_it := false
		var noticed_key := ""
		var reason := ""
		for someone in standing:
			if not can_perceive(guard, someone) and not notices_walking(guard, someone):
				# His look on them all the same, close by: the world holds its breath (Stealth, felt).
				_near_miss(guard, someone)
				continue
			_near.erase("%d:%s" % [guard.get_instance_id(), someone.key])
			# Seen dragging a body, changing clothes or poisoning a supper, there
			# is no doubt at all who he is - whatever he has on.
			if caught_red_handed(someone.key):
				caught_at_it = true
				noticed_key = someone.key
				reason = "Caught"
				seen_at = someone.sprite.global_position
				break
			# In plain view, but in a disguise this guard takes at face value.
			var worn = worn_by(someone.key)
			if worn != "" and not guard.sees_through(_worn_item(worn)):
				continue
			var this_rate = fill_rate(Vector2(someone.tile - from).length(), _dashes(someone.key)) * (1.0 + ALERT_FILL * alert)
			if worn != "":
				this_rate *= DISGUISE_EXPOSED
			if this_rate > rate:
				rate = this_rate
				noticed_key = someone.key
				reason = "Disguise" if worn != "" else ("Footsteps" if notices_walking(guard, someone) else "Seen")
				seen_at = someone.sprite.global_position
				seen_disguised = worn != ""
		if noticed_key != "":
			last_seen_key = noticed_key
			last_cause = reason
			last_seen_until = Time.get_ticks_msec() + 1800
			if suspicion.get(guard, 0.0) <= 0.0:
				incidents.append("%ds · %s · %s" % [int(stats.seconds), Campaign.display_name_of(noticed_key), reason])
		if caught_at_it:
			if guard.kind == Guard.Kind.CIVILIAN:
				_run_to_tell(guard, seen_at)
				continue
			suspicion[guard] = 1.0
			guard.watching(seen_at)
			_caught_by(guard)
			break
		if rate > 0.0:
			watched = true
			if suspicion[guard] <= 0.0:
				stats.noticed += 1
			_noticed_ever = true
			guard.watching(seen_at)
			suspicion[guard] = minf(1.0, suspicion[guard] + delta * rate)
			# Somebody in a disguise this guard doubts: stopped for questions,
			# if he has any, before he is sure.
			if seen_disguised and guard.questions != null and not guard.questioned \
					and suspicion[guard] >= QUESTION_AT:
				_question(guard)
				return
			if suspicion[guard] >= 1.0:
				if guard.kind == Guard.Kind.CIVILIAN:
					_run_to_tell(guard, seen_at)
					continue
				_caught_by(guard)
				break
		else:
			var was: float = suspicion[guard]
			suspicion[guard] = maxf(0.0, was - DOUBT_FADES * delta)
			if suspicion[guard] > 0.0:
				guard.lost_sight()
			elif was > 0.0:
				# Drained without being sure: they go and look - and the map
				# is the more on edge for it.
				guard.doubt_gone()
				if guard.mood == Guard.Mood.INVESTIGATING:
					raise_alert(ALERT_PER_INVESTIGATION)
		_look_for_bodies(guard)
		_notice_oddities(guard)
	if spotted_by == null:
		_watch_familiar(delta)
	_check_on_wakers()
	_check_on_reassuring()
	_see_to_oddities()
	_run_chats(delta)
	_check_on_reporters()
	_run_meals(delta)
	_brew(delta)
	_check_on_carers()
	_update_what_is_shown()
	if spotted_by == null:
		# The moment somebody first comes into view, rather than every frame
		# they stay there.
		if watched and not _was_watched:
			_startle()
		_was_watched = watched
		_feel_watched(delta, watched)
	queue_redraw()
	_meters.queue_redraw()


## The fullest any guard's meter is right now.
func most_sure() -> float:
	var most := 0.0
	for guard in guards:
		if is_instance_valid(guard):
			most = maxf(most, suspicion.get(guard, 0.0))
	return most


## --- Sound ---


func _player(called: String, stream: AudioStream) -> AudioStreamPlayer:
	var player := AudioStreamPlayer.new()
	player.name = called
	player.stream = stream
	if AudioServer.get_bus_index("SFX") >= 0:
		player.bus = "SFX"
	add_child(player)
	return player


## A heartbeat for as long as anybody is growing sure: slow and quiet at the
## first doubt, quick and loud nearly there.
func _beat(delta: float, sure: float):
	if sure < 0.05:
		_beat_in = 0.0
		return
	_beat_in -= delta
	if _beat_in > 0.0:
		return
	_beat_in = lerpf(HEART_SLOW, HEART_FAST, sure)
	_heart.volume_db = lerpf(HEART_QUIET_DB, HEART_LOUD_DB, sure)
	_heart.play()


## A low-pass on the Music bus, opened right up until somebody is growing sure.
## Taken off again when this map goes - see _exit_tree - or the title screen
## would play muffled too.
func _add_muffle():
	_music_bus = AudioServer.get_bus_index("Music")
	if _music_bus < 0:
		return
	_muffle = AudioEffectLowPassFilter.new()
	_muffle.cutoff_hz = MUSIC_CLEAR_HZ
	AudioServer.add_bus_effect(_music_bus, _muffle)


func _remove_muffle():
	if _muffle == null or _music_bus < 0:
		return
	for i in AudioServer.get_bus_effect_count(_music_bus):
		if AudioServer.get_bus_effect(_music_bus, i) == _muffle:
			AudioServer.remove_bus_effect(_music_bus, i)
			break
	_muffle = null


## Muffles the music by `sure` - by a ratio rather than a straight line, which
## is how an ear hears a cutoff falling.
func _set_muffle(sure: float):
	if _muffle != null:
		_muffle.cutoff_hz = MUSIC_CLEAR_HZ * pow(MUSIC_MUFFLED_HZ / MUSIC_CLEAR_HZ, clampf(sure, 0.0, 1.0))


## How far the music is muffled right now, as the low-pass's cutoff.
func music_cutoff() -> float:
	return _muffle.cutoff_hz if _muffle != null else MUSIC_CLEAR_HZ


## Anything this turned on for the whole game comes off with the map - slowed
## time most of all, which would otherwise carry into the fight and beyond.
func _exit_tree():
	leave_the_company()
	if Campaign.stealth_watch == self:
		Campaign.stealth_watch = null
	if _slowed or _hurried:
		Engine.time_scale = 1.0
		_slowed = false
		_hurried = false
	_remove_muffle()
	# The party outlives a watch that is started again on the same map.
	_stop_changing()
	_let_go()
	_stop_reassuring()
	_stop_lacing()
	if scene != null and is_instance_valid(scene):
		for group in _groups():
			if is_instance_valid(group):
				group.pace = 1.0


## Stand-ins until there are real sounds: a heartbeat's two low thumps, and a
## bright rising sting. Built from sine waves, so nothing has to be shipped.
static func heartbeat_placeholder() -> AudioStreamWAV:
	return _synth(0.45, func(t: float) -> float:
		return _thump(t, 0.0, 0.9) + _thump(t, 0.19, 0.6))


static func sting_placeholder() -> AudioStreamWAV:
	return _synth(0.55, func(t: float) -> float:
		var envelope = minf(t * 200.0, 1.0) * exp(-t * 6.5)
		var glide = 1.0 + t * 0.5
		return envelope * 0.3 * (sin(TAU * 660.0 * glide * t) + sin(TAU * 990.0 * glide * t)
			+ 0.6 * sin(TAU * 1320.0 * glide * t)))


static func _thump(t: float, start: float, loud: float) -> float:
	var since = t - start
	if since < 0.0:
		return 0.0
	return loud * sin(TAU * 55.0 * since) * exp(-since * 26.0)


static func _synth(seconds: float, wave: Callable) -> AudioStreamWAV:
	var rate := 22050
	var count := int(seconds * rate)
	var data := PackedByteArray()
	data.resize(count * 2)
	for i in count:
		data.encode_s16(i * 2, int(clampf(wave.call(float(i) / rate), -1.0, 1.0) * 32767.0))
	var sound := AudioStreamWAV.new()
	sound.format = AudioStreamWAV.FORMAT_16_BITS
	sound.mix_rate = rate
	sound.stereo = false
	sound.data = data
	return sound


## --- Cyrus noticing he has been noticed ---


## A "!" over him for a moment, and a flinch - the instant somebody's view
## first falls on him, not every frame it stays there.
func _startle():
	_startled_at = Time.get_ticks_msec() / 1000.0
	# Whoever leads the group of the one who was seen.
	var party = _group_of(last_seen_key)
	var leader: Node2D = party.leader if party != null else null
	if leader == null:
		return
	var flinch = leader.create_tween()
	flinch.tween_property(leader, "scale", Vector2(1.12, 0.86), 0.07)
	flinch.tween_property(leader, "scale", Vector2.ONE, 0.13)


## Whether Cyrus's "!" is up right now.
func startled() -> bool:
	return Time.get_ticks_msec() / 1000.0 - _startled_at < STARTLE_SECONDS


## How fast the "?" over a guard `sure` of somebody pulses, in radians a second.
static func pulse_rate(sure: float) -> float:
	return lerpf(PULSE_SLOW, PULSE_FAST, clampf(sure, 0.0, 1.0))


## The screen answering how close this is: the amber round the edges follows
## the fullest meter, filling and draining with it, and the camera leans in
## while somebody is actually looking - and eases back out the moment nobody
## is, before the meter has had time to drain.
func _feel_watched(delta: float, watched: bool):
	var sure = most_sure()
	if _vignette != null:
		_vignette.show_pressure(sure * VIGNETTE_AT_FULL, METER_DOUBT)
	var target = PRESSURE_ZOOM * sure if watched else 0.0
	_pressure_zoom = lerpf(_pressure_zoom, target, 1.0 - exp(-PRESSURE_EASE * delta))
	_lean_camera()
	_beat(delta, sure)
	_set_muffle(sure)


## Puts the pressure's share on the camera's zoom, on top of whatever the
## wheel has it at: the share already on it comes off first, so turning the
## wheel mid-lean is kept rather than undone.
func _lean_camera():
	var camera = scene.get("camera")
	if camera == null or not (camera is Camera2D):
		return
	var chosen = camera.zoom.x / (1.0 + _applied_zoom)
	camera.zoom = Vector2.ONE * chosen * (1.0 + _pressure_zoom)
	_applied_zoom = _pressure_zoom


## How far the camera is leaning in right now, as a share of the chosen zoom.
func camera_lean() -> float:
	return _applied_zoom


## Who is on the map and where, leader first: [{key, sprite, tile}].
func _party_standing() -> Array:
	var standing := []
	var party = scene.get("party")
	if party == null:
		return standing
	for member in Campaign.party_members():
		var sprite = party.sprite_for(member.key)
		if sprite != null:
			var tile = tile_of(sprite.global_position)
			standing.append({"key": member.key, "sprite": sprite, "tile": tile, "hiding": is_hiding_spot(tile)})
	return standing


## Whether whoever leads is tucked into a hiding spot.
func leader_hiding() -> bool:
	var party = scene.get("party") if scene != null else null
	if party == null or party.leader == null:
		return false
	return is_hiding_spot(tile_of(party.leader.global_position))


## Whether there is a hiding spot on `tile` with room in it - not one a body
## has been stuffed into.
func is_hiding_spot(tile: Vector2i) -> bool:
	for spot in _hiding_spots:
		if is_instance_valid(spot) and spot.is_free() and tile_of(spot.global_position) == tile:
			return true
	return false


## Whether `guard` can make out `someone` ({key, tile, hiding}) where they are:
## in their view - a dog's nose, for a dog - and not tucked into a hiding spot,
## unless the guard is right beside it, it is a dog, whose nose finds them
## anyway, or the guard is hunting for somebody he saw near there.
func can_perceive(guard: Guard, someone: Dictionary) -> bool:
	if not _seen.get(guard, {}).has(someone.tile):
		return false
	# A magic sensor feels nothing of anybody but a working spell on them.
	if guard.kind == Guard.Kind.SENSOR:
		return unseen(someone.key)
	# Invisible: nothing to see - but a hound's nose is not fooled.
	if unseen(someone.key) and guard.kind != Guard.Kind.DOG:
		return false
	if someone.get("hiding", false) and guard.kind != Guard.Kind.DOG:
		var gap = Vector2(someone.tile - tile_of(guard.global_position)).length()
		if gap > REACH_TILES and not looks_behind_cover(guard, someone.tile):
			return false
	return true


## Whether `guard` sees into a hiding spot on `tile`: he is going to look for
## somebody he saw, and it is within SEARCH_SPOTS_TILES of where he saw them.
## Somebody who ducked out of sight is somebody hiding nearby.
func looks_behind_cover(guard: Guard, tile: Vector2i) -> bool:
	if not guard.is_hunting():
		return false
	return Vector2(tile - tile_of(guard.last_seen)).length() <= SEARCH_SPOTS_TILES


## Anyone in stealth mode is drawn half-there, the way combat draws a hidden ally,
## so it reads at a glance who is going unnoticed - and anybody else is drawn
## solid, walking about openly, in a disguise as whoever it copies. Every frame,
## because the party's sprites are rebuilt whenever the roster changes.
func _dress_the_party():
	for someone in _party_standing():
		var sprite = someone.sprite
		var worn = worn_by(someone.key)
		var looks_like: SpriteFrames = null
		if worn == SEEMING:
			looks_like = _seeming_look()
		elif worn != "":
			var copied = CombatantDatabase.combatants.get(ItemDatabase.item(worn).disguise_as)
			looks_like = copied.sprite_frames if copied != null else null
		if sprite.has_method("show_as"):
			sprite.show_as(looks_like)
		var alpha = SNEAKING_ALPHA if worn == "" and stealthing(someone.key) else 1.0
		if someone.hiding or unseen(someone.key):
			alpha = HIDDEN_ALPHA
		if sprite.has_method("set_hidden_alpha") and sprite.hidden_alpha != alpha:
			sprite.set_hidden_alpha(alpha)


func _refresh_seen(guard: Guard):
	if guard.sees_nothing():
		# Asleep, out cold or being sick: nothing at all.
		if _seen_key.get(guard) != ["nothing"]:
			_seen_key[guard] = ["nothing"]
			_seen[guard] = {}
		return
	var from = tile_of(guard.global_position)
	if guard.kind == Guard.Kind.SENSOR:
		# No eyes: every tile within reach of what it feels, walls or not.
		if _seen_key.get(guard) == [from, "sense"]:
			return
		_seen_key[guard] = [from, "sense"]
		var felt := {}
		var span = ceili(guard.sense_tiles)
		for dx in range(-span, span + 1):
			for dy in range(-span, span + 1):
				if Vector2(dx, dy).length() <= guard.sense_tiles:
					felt[from + Vector2i(dx, dy)] = true
		_seen[guard] = felt
		return
	if guard.kind == Guard.Kind.DOG:
		# A nose: every tile within smell, walls or no walls.
		if _seen_key.get(guard) == [from, _world_version]:
			return
		_seen_key[guard] = [from, _world_version]
		var smelt := {}
		var reach = ceili(guard.smell_tiles)
		for dx in range(-reach, reach + 1):
			for dy in range(-reach, reach + 1):
				var tile = from + Vector2i(dx, dy)
				if Vector2(dx, dy).length() <= guard.smell_tiles and not sight.stops_sight(tile):
					smelt[tile] = true
		_seen[guard] = smelt
		return
	var facing_step = roundi(rad_to_deg(guard.facing.angle()) / FACING_STEP_DEGREES)
	# The width too: a guard investigating sees 340 degrees rather than 160. And
	# the doors and lamps as they stand: a door shut or a lamp out changes it.
	var thick := _thick_now()
	var key = [from, facing_step, guard.half_cone(), _world_version, thick]
	if _seen_key.get(guard) == key:
		return
	_seen_key[guard] = key
	var looking = Vector2.RIGHT.rotated(deg_to_rad(facing_step * FACING_STEP_DEGREES))
	_seen[guard] = sight.seen_from(from, looking, guard.half_cone())
	# The Company Unseen: his eyes reach only so far while it lasts.
	if company_on():
		var close := {}
		for tile in _seen[guard]:
			if Vector2(tile - from).length() <= COMPANY_SIGHT_TILES:
				close[tile] = true
		_seen[guard] = close
	var map_light = scene.get("light") if scene != null else null
	if map_light != null and map_light.varies and setup != null:
		# In the dark he makes somebody out only close up; in Dim light not as far as
		# he sees; on a Bright tile, as far off as he sees anything.
		var made_out := {}
		for tile in _seen[guard]:
			var level: int = map_light.level_at(tile)
			var gap := Vector2(tile - from).length()
			if level == Light.Level.BRIGHT or gap <= (setup.dim_sight_tiles if level == Light.Level.DIM else setup.dark_sight_tiles):
				made_out[tile] = true
		# Nor past the dark: it hides what is behind it as a wall would (the designer, 2026-11-07), unless he sees in it.
		if not _sees_in_the_dark(guard):
			for tile in made_out.keys():
				if _dark_between(map_light, from, tile, setup.dark_sight_tiles):
					made_out.erase(tile)
		_seen[guard] = made_out
	# Fog, a blizzard, a sandstorm: past a few tiles out under the sky, Dim at best ("The weather").
	if thick and setup != null:
		var near: float = setup.dim_sight_tiles
		for tile in _seen[guard].keys():
			if Vector2(tile - from).length() > near and (map_light == null or map_light.under_the_sky(tile)):
				_seen[guard].erase(tile)


## Whether a Dark tile lies on the line from `from` to `to`, past `near` of `from` and short of `to` (Combat.dark_between).
static func _dark_between(map_light: LightMap, from: Vector2i, to: Vector2i, near: float) -> bool:
	if from == to:
		return false
	var a := Vector2(from)
	var b := Vector2(to)
	var steps: int = maxi(ceili(a.distance_to(b) * 4.0), 1)
	var last := from
	for i in range(1, steps):
		var tile := Vector2i((a.lerp(b, float(i) / float(steps)) + Vector2(0.5, 0.5)).floor())
		if tile == last:
			continue
		last = tile
		if tile == to or Vector2(tile - from).length() <= near:
			continue
		if map_light.level_at(tile) == Light.Level.DARK:
			return true
	return false


## Whether `guard` sees in the dark as Cyrus does: his creature's passives say so.
func _sees_in_the_dark(guard: Guard) -> bool:
	var definition = CombatantDatabase.combatants.get(guard.combatant_key)
	return definition != null and definition.passives.any(func(passive): return passive != null and passive.sees_in_darkness)


## Somebody is sure. Everyone stops, the "!" goes up, and the fight is handed to
## Campaign to be fought where everybody stands. `ambushed`: nobody was sure
## of anything - he sprang on `guard` (see ambush), and whoever had not noticed
## him loses their first turn.
func _caught_by(guard: Guard, ambushed: bool = false):
	if is_going():
		return
	# A ward or a sensor fights nobody: with nobody left who would, there is no fight to have.
	if not _anybody_to_fight(guard):
		_nobody_to_answer(guard)
		return
	# No animal in the fight: the familiar is let go, and the party is theirs.
	if familiar != null:
		dismiss_familiar("[color=yellow]%s[/color]'s familiar slips away.\n" % _display_name(familiar_caster))
	spotted_by = guard
	if ambushed:
		stats.ambushes += 1
	else:
		stats.caught += 1
	# Caught is noticed, however it came about - talked into a corner included.
	_noticed_ever = true
	# Whatever he was in the middle of stops where it is.
	_stop_changing()
	_let_go()
	_stop_reassuring()
	_stop_lacing()
	for other in guards:
		if is_instance_valid(other):
			other.holding = true
	var party = scene.get("party")
	if party != null:
		party.frozen = true
	# Red round the edges for the moment before the fight. The camera stays
	# leaning in where it was.
	if _vignette != null:
		_vignette.show_pressure(VIGNETTE_CAUGHT, METER_SURE)
	# The moment lands: time crawls, the screen jolts, the "!" pops in big and
	# the one who saw flashes, a sting plays, and the music is at its most
	# muffled.
	_hurried = false
	Engine.time_scale = CAUGHT_TIME_SCALE
	_slowed = true
	get_tree().create_timer(CAUGHT_SLOW_SECONDS, true, false, true).timeout.connect(_end_slow)
	var camera = scene.get("camera")
	if camera != null and camera.has_method("shake"):
		camera.shake(CAUGHT_SHAKE)
	_pop = CAUGHT_POP_FROM
	var pop = create_tween()
	# Real time, like the slow motion's own timer: slowed, it would still be
	# popping when the fight began. Back-eased, so it overshoots once and
	# settles - a pop, rather than the wobble an elastic ease is over in a
	# few frames.
	pop.set_ignore_time_scale(true)
	pop.tween_property(self, "_pop", CAUGHT_SIZE, POP_SECONDS).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	if guard.sprite != null and guard.sprite.has_method("flash_hit"):
		guard.sprite.flash_hit(true)
	if _sting != null:
		_sting.play()
	if _heart != null:
		_heart.stop()
	_set_muffle(1.0)
	queue_redraw()
	_meters.queue_redraw()
	if scene.has_method("log_message"):
		if ambushed:
			scene.log_message("You spring on [color=yellow]%s[/color]!\n" % _name_of(guard))
		else:
			scene.log_message("[color=yellow]%s[/color] has spotted you!\n" % _name_of(guard))
	# Sprung on, a captain has no time to shout for anybody.
	if guard.kind == Guard.Kind.CAPTAIN and not ambushed:
		_shout(guard)
	leave_the_company()
	var fight = build_fight(ambushed)
	_write_down_what_is_on_them()
	# Written down before the scene goes, for walking back in after the fight.
	Campaign.stealth_state[scene.map_path()] = snapshot(fight)
	Campaign.begin_battle_from_exploration(fight, scene.map_path(), scene.party_position(), trigger())
	if not leave_for_battle:
		return
	await get_tree().create_timer(CAUGHT_PAUSE, true, false, true).timeout
	if is_inside_tree():
		SceneTransition.change_scene(scene.battle_scene)


## Whether a fight now would have anybody in it, as build_fight goes about it: somebody who fights, near
## enough or who will come in time, or anybody sent for.
func _anybody_to_fight(caught_by: Guard) -> bool:
	if setup != null and not setup.reinforcements.is_empty():
		return true
	# Whoever caught them, if they would fight, whether or not the watch has them on its list yet.
	if caught_by != null and caught_by.fights() and not caught_by.knocked_out and caught_by.mood != Guard.Mood.RETCHING:
		return true
	var near: float = setup.joins_within_tiles if setup != null else 0.0
	var per_round: float = setup.tiles_per_late_round if setup != null else 0.0
	var party = scene.get("party")
	var party_at: Vector2i = tile_of(party.leader.global_position) if party != null and party.leader != null else Vector2i.ZERO
	for other in guards:
		if not is_instance_valid(other) or not CombatantDatabase.combatants.has(other.combatant_key) or other.knocked_out \
				or not other.fights() or other.mood == Guard.Mood.RETCHING:
			continue
		if other == caught_by or near <= 0.0 or per_round > 0.0 or _called.has(other):
			return true
		if Vector2(tile_of(other.global_position) - party_at).length() <= near or threatens(other, [party_at]):
			return true
	return false


## `guard` is sure, and there is nobody to fight: the alert goes up, once, and it goes back to looking.
func _nobody_to_answer(guard: Guard):
	suspicion[guard] = 0.0
	if _answered_by_nobody.has(guard):
		return
	_answered_by_nobody[guard] = true
	raise_alert_level()
	if scene.has_method("log_message"):
		scene.log_message("[color=yellow]%s[/color] gives the alarm, and nobody is left to answer it.\n" % _name_of(guard))


## Those who have raised an alarm nobody came to, so that it is said once.
var _answered_by_nobody := {}


## --- An ambush (F) ---
##
## Starting the fight on purpose, on his terms: beside a guard who has no idea
## he is there, the fight begins where everybody stands - and every guard who
## had not noticed anything is caught off guard: no reactions until their first
## turn, and no main action in it (SpawnDefinition.surprised).


## How near a guard who has not noticed him has to be to be sprung on.
const AMBUSH_TILES := 2.5


## Whether `guard` has no idea anybody is about: not growing sure, not
## staring after anybody, not out looking for somebody he saw.
func _unaware(guard: Guard) -> bool:
	if suspicion.get(guard, 0.0) > 0.0 or guard.is_hunting():
		return false
	return guard.mood != Guard.Mood.WATCHING and guard.mood != Guard.Mood.SUSPICIOUS


func _can_ambush(guard) -> bool:
	if not is_instance_valid(guard) or guard.knocked_out or not guard.fights():
		return false
	if not CombatantDatabase.combatants.has(guard.combatant_key) or not _unaware(guard):
		return false
	var party = scene.get("party")
	if party == null or party.leader == null:
		return false
	return Vector2(tile_of(party.leader.global_position) - tile_of(guard.global_position)).length() <= AMBUSH_TILES


## Who F would spring on right now - `preferred`, if he can be - or null.
func ambush_target(preferred = null) -> Guard:
	if _can_ambush(preferred):
		return preferred
	var best: Guard = null
	var best_gap := INF
	var party = scene.get("party")
	for guard in guards:
		if not _can_ambush(guard):
			continue
		var gap = guard.global_position.distance_to(party.leader.global_position)
		if gap < best_gap:
			best = guard
			best_gap = gap
	return best


## Why he could not spring an ambush right now, or "".
func ambush_refusal() -> String:
	if spotted_by != null:
		return "Too late for that"
	if dragging() != null:
		return "Not while dragging a body"
	if _changing_into != "" and _is_mine(_busy_group):
		return "Not while changing"
	if _lacing != null and _is_mine(_busy_group):
		return "Not while poisoning"
	return ""


## Springs on whoever is unaware nearby - `preferred`, if he is: the fight
## starts here, and whoever had not noticed anything loses their first turn.
func ambush(preferred = null) -> bool:
	var guard = ambush_target(preferred)
	if guard == null or ambush_refusal() != "":
		return false
	if scene.has_method("is_holding") and scene.is_holding():
		return false
	_seen_again()
	_caught_by(guard, true)
	return true


## A captain, sure: the whole map on alarm, and every guard within earshot of
## the shout in the fight from its first round, however far off they were.
func _shout(captain: Guard):
	raise_alert(1.0)
	for other in guards:
		if is_instance_valid(other) and other != captain and not other.knocked_out \
				and other.global_position.distance_to(captain.global_position) <= Grid.tiles(captain.shout_tiles):
			_called[other] = true
	if scene.has_method("log_message"):
		scene.log_message("[color=red]%s shouts for the others![/color]\n" % _name_of(captain))


## Time back to normal after the slow moment of being caught.
func _end_slow():
	if _slowed:
		Engine.time_scale = 1.0
		_slowed = false


## How much bigger than it settles the "!" is drawn right now.
func pop_scale() -> float:
	return _pop


## The fight, as things stand: an encounter on the setup's battle terrain with
## the party and every guard on the tile they are standing on, and nobody
## rearranged before it starts - where they were caught is the point. Each
## guard fights with what is still in his pockets. `ambushed`: whoever had
## not noticed anything is caught off guard.
func build_fight(ambushed: bool = false) -> EncounterDefinition:
	# Sprung with a move (ambush_with): who opens, with what, on whom.
	var opener := _opener
	_opener = {}
	var fight := EncounterDefinition.new()
	if not opener.is_empty():
		var said := {"key": opener.key, "move": opener.move}
		if opener.has("aim_offset"):
			said["aim_offset"] = opener.aim_offset
		if opener.get("trap", false):
			said["trap"] = true
		fight.set_meta("opener", said)
	fight.display_name = setup.fight_name if setup != null else "Caught"
	fight.terrain_scene = setup.battle_terrain if setup != null else null
	fight.skip_deployment = true
	var taken := {}
	var spawns: Array[SpawnDefinition] = []
	var fighters: Array[String] = []
	# Everyone walking the map, where they stand, leader first - and the roster
	# fills player tiles in the order they are listed, so each lands on their own.
	var party = scene.get("party")
	for member in Campaign.party_members():
		var definition: CombatantDefinition = CombatantDatabase.combatants.get(member.key)
		if definition == null or not definition.can_fight:
			continue
		var sprite = party.sprite_for(member.key) if party != null else null
		if sprite == null:
			continue
		# The Hound is there already, as Prometheus's tether has it (Campaign.battle_party, Evergrove.attach): only its place is kept.
		if member.key == "kindled_hound" and Campaign.evergrove.get("walking_hound", false):
			taken[tile_of(sprite.global_position)] = true
			continue
		var tile = _free_tile_near(tile_of(sprite.global_position), taken)
		taken[tile] = true
		fighters.append(member.key)
		spawns.append(_spawn(member.key, 0, tile, Campaign.party_level))
		# Still invisible, they start the fight that way (Combat's
		# "Invisibility").
		spawns.back().invisible = unseen(member.key)
	# Where those caught stand: whoever could hit one of them on his first turn
	# is in the fight from the start.
	var party_tiles: Array = taken.keys()
	# Whoever comes running, if this map says anybody does.
	if setup != null and not setup.backup.is_empty():
		var arrive = spawns[0].position if not spawns.is_empty() else Vector2i.ZERO
		if setup.backup_arrives_at != "":
			var at = Actors.waypoint_position(setup.backup_arrives_at)
			if at != null:
				arrive = tile_of(at)
			else:
				push_warning("Stealth backup arrives at '%s', which this map has no waypoint called." % setup.backup_arrives_at)
		for key in setup.backup:
			if fighters.has(key) or not CombatantDatabase.combatants.has(key) or not Campaign.is_alive(key):
				continue
			var tile = _free_tile_near(arrive, taken)
			taken[tile] = true
			fighters.append(key)
			spawns.append(_spawn(key, 0, tile, Campaign.party_level))
	# The guards: whoever caught him and whoever is near enough start the fight;
	# the rest - if this map says they come at all - arrive a round later for
	# every so many tiles further off they were. Nobody knocked out fights, and
	# nor does a ward.
	var caught_at = spawns[0].position if not spawns.is_empty() else Vector2i.ZERO
	var near = setup.joins_within_tiles if setup != null else 0.0
	# The more on edge the map, the quicker the rest get there.
	var per_round = (setup.tiles_per_late_round if setup != null else 0.0) * (1.0 + alert)
	for guard in guards:
		if not is_instance_valid(guard) or not CombatantDatabase.combatants.has(guard.combatant_key):
			continue
		# Nobody knocked out fights, nor a ward, nor anybody who is nobody's
		# guard - and somebody busy being sick is in no state to.
		if guard.knocked_out or not guard.fights() or guard.mood == Guard.Mood.RETCHING:
			continue
		var arrives := 1
		var gap = Vector2(tile_of(guard.global_position) - caught_at).length()
		# Near enough to hit somebody on his first turn, he is there from the
		# start however far that is - nobody within a turn of the party waits.
		if near > 0.0 and gap > near and guard != spotted_by and not _called.has(guard) \
				and not opener.get("hit", []).has(_id_of(guard)) and not threatens(guard, party_tiles):
			if per_round <= 0.0:
				continue
			arrives = 1 + ceili((gap - near) / per_round)
		var tile = _free_tile_near(tile_of(guard.global_position), taken)
		taken[tile] = true
		var spawn = _spawn(guard.combatant_key, 1, tile, guard.level)
		spawn.display_name = guard.display_name
		# Who this is on the map, so the map knows who it lost - see snapshot().
		spawn.set_meta("guard", _id_of(guard))
		spawn.arrives_on_round = arrives
		spawn.starting_items.assign(_pocket_for_fight(guard))
		spawn.surprised = ambushed and arrives == 1 and _unaware(guard)
		if not opener.is_empty() and opener.guard == _id_of(guard):
			spawn.set_meta("opened_on", true)
		if opener.get("hit", []).has(_id_of(guard)):
			spawn.set_meta("struck_first", true)
		spawns.append(spawn)
	_send_for_reinforcements(spawns, taken, caught_at)
	# Breakable walls still standing stand in the fight too, and one broken there
	# stays broken here (Combat._object_gone).
	if scene.has_method("walls"):
		for wall in scene.walls():
			if not is_instance_valid(wall) or wall.broken or not CombatantDatabase.combatants.has(BREAKABLE_WALL):
				continue
			var tile := tile_of(wall.global_position)
			taken[tile] = true
			var standing := _spawn(BREAKABLE_WALL, 1, tile, 1)
			standing.set_meta("wall_flag", wall.flag_for(scene.map_path()))
			spawns.append(standing)
	# A door shut on the map stands in the fight as a door: in the way, cover beside it, broken by anybody - and one broken there
	# stays broken here, by its flag as a wall's (the designer, 2026-11-27: "The doors should stay during combat and be breakable
	# objects that give cover"). An open one is out of the way.
	if CombatantDatabase.combatants.has(DOOR) and scene.has_method("map_path"):
		for door in _doors:
			if not is_instance_valid(door) or door.passable():
				continue
			var tile := tile_of(door.global_position)
			if taken.has(tile):
				continue
			taken[tile] = true
			var shut := _spawn(DOOR, 1, tile, maxi(Campaign.party_level, 1))
			shut.set_meta("wall_flag", door.broken_flag_for(scene.map_path()))
			spawns.append(shut)
	if spawns.any(func(spawn): return _battle_terraces.has(spawn.position)):
		fight.set_meta("terrace_start", true)
	fight.spawns = spawns
	fight.fighters = fighters
	return fight


## Whether `guard` could hit somebody standing on one of `targets` on his first
## turn of the fight: walk his Movement across the battle terrain - its walls in
## the way, nobody else - and have something that reaches from there, a skill
## he knows at his level or a bomb in his pockets, within its least and most
## range and, past arm's length, with a clear line: the walls a shot in the
## fight is stopped by.
func threatens(guard: Guard, targets: Array) -> bool:
	var definition: CombatantDefinition = CombatantDatabase.combatants.get(guard.combatant_key)
	if definition == null or targets.is_empty():
		return false
	var ranges = ranges_of(guard)
	var from = tile_of(guard.global_position)
	var steps_to := {from: 0}
	var frontier := [from]
	while not frontier.is_empty():
		var tile: Vector2i = frontier.pop_front()
		for target in targets:
			var apart = absi(tile.x - target.x) + absi(tile.y - target.y)
			for span in ranges:
				if apart >= span[0] and apart <= span[1] and (apart <= 1 or sight.terrain_clear(tile, target)):
					return true
		if steps_to[tile] >= definition.movement:
			continue
		for step in [Vector2i.RIGHT, Vector2i.LEFT, Vector2i.DOWN, Vector2i.UP]:
			var next: Vector2i = tile + step
			if steps_to.has(next) or not _standable(next):
				continue
			steps_to[next] = steps_to[tile] + 1
			frontier.append(next)
	return false


## Every [least, most] range `guard` can hit somebody at in the fight: anything
## that does damage he knows at his level, or has in his pockets - and a swing
## at somebody beside him, whatever else.
func ranges_of(guard: Guard) -> Array:
	var ranges := [[1, 1]]
	var definition: CombatantDefinition = CombatantDatabase.combatants.get(guard.combatant_key)
	if definition == null:
		return ranges
	var keys: Array = []
	keys.append_array(definition.skills)
	keys.append_array(definition.secondary_skills)
	keys.append_array(_pocket_for_fight(guard))
	for key in keys:
		var skill: SkillDefinition = SkillDatabase.skills.get(key)
		if skill == null or not skill.deals_damage or skill.targets_ally or skill.required_level > guard.level:
			continue
		ranges.append([maxi(skill.min_range, 1), maxi(skill.max_range, 1)])
	return ranges


## The furthest `guard` can hit somebody at in the fight.
func reach_of(guard: Guard) -> int:
	var reach := 1
	for span in ranges_of(guard):
		reach = maxi(reach, span[1])
	return reach


## What `guard` has to hand in the fight: whatever of his pockets is any use
## in one - nothing, once they have been picked.
func _pocket_for_fight(guard: Guard) -> Array:
	var kept := []
	if guard.picked:
		return kept
	for key in guard.pockets:
		var item: ItemDefinition = ItemDatabase.item(key) if key != "" else null
		if item != null and not item.stealth_only():
			kept.append(key)
	return kept


## The barracks turning out, when the map was on edge before the catch: half
## the setup's reinforcements on round 3 of a Wary map, all of them on round 2
## of an Alarmed one, and nobody at all on a Calm one.
func _send_for_reinforcements(spawns: Array, taken: Dictionary, caught_at: Vector2i):
	if setup == null or setup.reinforcements.is_empty():
		return
	var level = level_of(alert)
	if level == 0:
		return
	var coming: Array = setup.reinforcements if level == 2 \
		else setup.reinforcements.slice(0, ceili(setup.reinforcements.size() / 2.0))
	var arrive = caught_at
	if setup.reinforcements_arrive_at != "":
		var at = Actors.waypoint_position(setup.reinforcements_arrive_at)
		if at != null:
			arrive = tile_of(at)
		else:
			push_warning("Stealth reinforcements arrive at '%s', which this map has no waypoint called." % setup.reinforcements_arrive_at)
	for key in coming:
		if not CombatantDatabase.combatants.has(key):
			continue
		var tile = _free_tile_near(arrive, taken)
		taken[tile] = true
		var spawn = _spawn(key, 1, tile, Campaign.party_level)
		spawn.arrives_on_round = 2 if level == 2 else 3
		spawns.append(spawn)


func _spawn(key: String, side: int, tile: Vector2i, level: int) -> SpawnDefinition:
	var spawn := SpawnDefinition.new()
	spawn.combatant_key = key
	spawn.side = side
	spawn.position = tile
	spawn.level = clampi(level, 1, Stats.MAX_LEVEL)
	return spawn


## The nearest tile to `around` somebody can stand on and nobody has claimed.
## Two people caught mid-stride can be on one tile; the fight needs them on two.
func _free_tile_near(around: Vector2i, taken: Dictionary) -> Vector2i:
	# Preserve a raised start only at the occupied position. A search for a
	# replacement must never lift a ground-level character onto a ledge.
	_battle_blocking()
	if not taken.has(around) and _battle_terraces.has(around):
		return around
	var frontier := [around]
	var visited := {around: true}
	while not frontier.is_empty():
		var tile: Vector2i = frontier.pop_front()
		if not taken.has(tile) and _standable(tile):
			return tile
		for step in [Vector2i.RIGHT, Vector2i.LEFT, Vector2i.DOWN, Vector2i.UP]:
			var next: Vector2i = tile + step
			if visited.has(next) or not sight.region().has_point(next):
				continue
			visited[next] = true
			frontier.append(next)
	return around


## Whether somebody can stand on `tile` in the fight. The battle terrain's own
## tiles decide, not the map's: a map can paint over its terrain - the
## crossroads lays planks across channels its battle terrain leaves as water -
## and somebody caught on a plank that is not in the fight has to start it on
## the nearest floor that is.
func _standable(tile: Vector2i) -> bool:
	var blocked = _battle_blocking()
	if blocked != null:
		return not blocked.has(tile) and _battle_region.has_point(tile)
	if not scene.has_method("is_walkable"):
		return true
	return scene.is_walkable(_tile_map.to_global(_tile_map.map_to_local(tile)))


var _battle_blocked = null
var _battle_region := Rect2i()
var _battle_terraces := {}


## The tiles nobody on foot can stand on in the battle terrain, read the way
## combat reads them: "Blocks" listing the ground, or no tile painted at all.
## Null when there is no terrain to read.
func _battle_blocking():
	if _battle_blocked != null:
		return _battle_blocked
	if setup == null or setup.battle_terrain == null:
		return null
	var terrain = setup.battle_terrain.instantiate()
	var tiles: TileMap = terrain.get_node_or_null("TileMap")
	if tiles == null:
		for child in terrain.get_children():
			if child is TileMap:
				tiles = child
	_battle_blocked = {}
	if tiles != null:
		_battle_region = tiles.get_used_rect()
		for x in range(_battle_region.position.x, _battle_region.end.x):
			for y in range(_battle_region.position.y, _battle_region.end.y):
				var data = tiles.get_cell_tile_data(0, Vector2i(x, y))
				var tile := Vector2i(x, y)
				if Depth.terrace_at(tiles, tile):
					_battle_terraces[tile] = true
				if data == null or 0 in data.get_custom_data("Blocks"):
					_battle_blocked[tile] = true
	terrain.free()
	return _battle_blocked


## What the guards can see, as a tint over the ground - coloured, while he is
## in a disguise (or one is being looked at on the bar), by what it means to
## him: see gaze_of.
func _draw():
	_draw_readied()
	var by_gaze := seen_by_gaze()
	var half := Vector2(Grid.HALF_TILE)
	for gaze in [Gaze.FOOLED, Gaze.ASKS, Gaze.SEES]:
		var seen: Dictionary = by_gaze[gaze]
		var fill: Color = GAZE_FILL[gaze]
		var edge: Color = GAZE_EDGE[gaze]
		for tile in seen:
			var centre = to_local(_tile_map.to_global(_tile_map.map_to_local(tile)))
			draw_rect(Rect2(centre - half, half * 2.0), fill)
			# An edge only where this kind of watched ground stops, so each
			# view reads as one shape rather than a grid of boxes.
			for side in [[Vector2i.UP, Vector2(-1, -1), Vector2(1, -1)], [Vector2i.DOWN, Vector2(-1, 1), Vector2(1, 1)],
					[Vector2i.LEFT, Vector2(-1, -1), Vector2(-1, 1)], [Vector2i.RIGHT, Vector2(1, -1), Vector2(1, 1)]]:
				if not seen.has(tile + side[0]):
					draw_line(centre + half * side[1], centre + half * side[2], edge, 6.0)
	_draw_routes()
	_draw_ghosts()
	var now = Time.get_ticks_msec() / 1000.0
	# Noises, as a ring spreading to how far they carry.
	var fresh := []
	for ripple in _ripples:
		var age = (now - ripple[1]) / RIPPLE_SECONDS
		if age >= 1.0:
			continue
		fresh.append(ripple)
		draw_arc(to_local(ripple[0]), Grid.tiles(ripple[2]) * age, 0.0, TAU, 48,
			Color(METER_DOUBT, 0.7 * (1.0 - age)), 8.0)
	_ripples = fresh
	var party = scene.get("party") if scene != null else null
	var leader: Node2D = party.leader if party != null else null
	# Listening: a slow ring about whoever listens, for as long as it lasts.
	var listener: Node2D = _ears_group.leader if _ears_group != null and is_instance_valid(_ears_group) else leader
	if listener != null and _ears_left > 0.0:
		var pulse = fmod(now, 1.0)
		draw_arc(to_local(listener.global_position), Grid.tiles(1.0 + 3.0 * pulse), 0.0, TAU, 48,
			Color(0.55, 0.85, 1.0, 0.5 * (1.0 - pulse)), 6.0)
	# Aiming a throw: where it would land, and how far the noise would carry -
	# green where it can land, red where it cannot.
	var thrower = _thrower()
	leader = thrower.leader if thrower != null else leader
	if _aiming != "" and leader != null:
		var target = tile_of(_pointer_world())
		var at = to_local(_tile_map.to_global(_tile_map.map_to_local(target)))
		var thrown: ItemDefinition = ItemDatabase.item(_aiming)
		# A dart is only any good with somebody there for it to find.
		var ok = can_throw_to(target) and (thrown == null or not thrown.is_poison() or dart_target(target) != null)
		var colour = Color(0.45, 0.95, 0.5, 0.9) if ok else Color(0.95, 0.35, 0.3, 0.9)
		draw_line(to_local(leader.global_position), at, Color(colour, 0.5), 4.0)
		draw_arc(at, Grid.tiles(0.3), 0.0, TAU, 24, colour, 8.0)
		var item: ItemDefinition = ItemDatabase.item(_aiming)
		if ok and item != null:
			draw_arc(at, Grid.tiles(item.distraction_radius), 0.0, TAU, 64, Color(colour, 0.35), 4.0)
		# Hidden, but where somebody has the spot in view: throw, and he is
		# seen. A red ring at his feet says so before he does.
		if not throw_watchers().is_empty():
			var feet = to_local(leader.global_position) + Vector2(0.0, Grid.tiles(0.3))
			draw_set_transform(feet, 0.0, Vector2(1.0, 0.45))
			draw_arc(Vector2.ZERO, Grid.tiles(0.5 + 0.05 * sin(now * 8.0)), 0.0, TAU, 40, METER_SURE, 8.0)
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	# Whoever a click would be for: a ring pulsing at their feet.
	var shown := prompt()
	if not shown.is_empty() and (shown[0] is Vector2 or is_instance_valid(shown[0])) and shown[1].any(func(line): return line[2]):
		var anchor: Vector2 = shown[0] if shown[0] is Vector2 else shown[0].global_position
		var feet = to_local(anchor) + Vector2(0.0, Grid.tiles(0.3))
		var size = Grid.tiles(0.42 + 0.04 * sin(now * 6.0))
		draw_set_transform(feet, 0.0, Vector2(1.0, 0.45))
		draw_arc(Vector2.ZERO, size, 0.0, TAU, 40, PROMPT_RING, 6.0)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


## The meters over the guards' heads, drawn above everybody's sprites.
## Every mark is drawn around a point, at a scale: the "?" pulsing as it fills,
## the "!" popping in when a guard is sure, and the "!" over Cyrus when he is
## first seen.
class _Meters extends Node2D:
	var watch: StealthWatch = null

	func _draw():
		if watch == null:
			return
		var now = Time.get_ticks_msec() / 1000.0
		for guard in watch.guards:
			if not is_instance_valid(guard):
				continue
			var head = to_local(guard.global_position) + Vector2(0, -Grid.tiles(1.05))
			if guard.visible and watch.saying.has(guard):
				var said: Array = watch.saying[guard]
				_bubble(head + Vector2(0, -Grid.tiles(0.45)), said[0] if said[1] else "...")
			if watch.is_reporting(guard):
				# Off to tell somebody.
				_mark(head, 1.0, "!", StealthWatch.METER_DOUBT, 1.0 + StealthWatch.PULSE_SIZE * sin(now * StealthWatch.PULSE_FAST))
				continue
			var sure: float = watch.suspicion.get(guard, 0.0)
			var caught = watch.spotted_by == guard
			# Growing sure of the familiar: a violet "?".
			var animal: float = watch.familiar_doubt.get(guard, 0.0)
			if sure <= 0.0 and not caught and animal > 0.0:
				_mark(head, animal, "?", StealthWatch.FAMILIAR_DOUBT, 1.0 + StealthWatch.PULSE_SIZE * sin(now * StealthWatch.pulse_rate(animal)))
				continue
			if sure <= 0.0 and not caught:
				if guard.visible and not guard.knocked_out:
					_state(head, guard, now)
				continue
			var grow = watch.pop_scale() if caught \
					else 1.0 + StealthWatch.PULSE_SIZE * sin(now * StealthWatch.pulse_rate(sure))
			var colour = StealthWatch.METER_SURE if caught else StealthWatch.METER_DOUBT
			_mark(to_local(guard.global_position) + Vector2(0, -Grid.tiles(1.05)), sure, "!" if caught else "?", colour, grow)
		# What he is saying, when he is having a word with somebody.
		if watch.leader_says != "":
			var talker = watch._busy_group
			if talker != null and is_instance_valid(talker) and talker.leader != null:
				_bubble(to_local(talker.leader.global_position) + Vector2(0, -Grid.tiles(1.5)), watch.leader_says)
		# Cyrus, the moment a guard's view falls on him: a "!" on a dark disc,
		# rising a little - solid for most of its moment, fading at the end.
		if watch.startled():
			var party = watch._group_of(watch.last_seen_key) if watch.scene != null else null
			var leader: Node2D = party.leader if party != null else null
			if leader != null:
				var age = (now - watch._startled_at) / StealthWatch.STARTLE_SECONDS
				var fade = clampf((1.0 - age) / 0.4, 0.0, 1.0)
				var over = to_local(leader.global_position) + Vector2(0, -Grid.tiles(1.05 + 0.2 * age))
				var radius = Grid.tiles(0.2)
				draw_circle(over, radius, Color(StealthWatch.METER_BACK, StealthWatch.METER_BACK.a * fade))
				var font = ThemeDB.fallback_font
				var size = 80
				var width = font.get_string_size("!", HORIZONTAL_ALIGNMENT_CENTER, -1, size).x
				draw_string(font, over + Vector2(-width / 2.0, size * 0.35), "!", HORIZONTAL_ALIGNMENT_LEFT, -1, size,
					Color(StealthWatch.METER_DOUBT, fade))

	## What somebody not watching anybody is up to, when it shows: asleep,
	## being sick, unwell.
	func _state(over: Vector2, guard: Guard, now: float):
		var font = ThemeDB.fallback_font
		match guard.mood:
			Guard.Mood.ASLEEP:
				var rise = fmod(now * 0.6, 1.0)
				draw_string(font, over + Vector2(10, -rise * 60.0), "z", HORIZONTAL_ALIGNMENT_LEFT, -1, 52,
					Color(0.8, 0.88, 1.0, 1.0 - rise))
				draw_string(font, over + Vector2(40, -30 - rise * 60.0), "z", HORIZONTAL_ALIGNMENT_LEFT, -1, 38,
					Color(0.8, 0.88, 1.0, 0.8 - rise * 0.8))
			Guard.Mood.RETCHING:
				draw_string(font, over + Vector2(-16, 20), "~", HORIZONTAL_ALIGNMENT_LEFT, -1, 72, Color(0.55, 0.85, 0.35))
			Guard.Mood.HOBBLED:
				draw_string(font, over + Vector2(-16, 40), "*", HORIZONTAL_ALIGNMENT_LEFT, -1, 84, Color(0.85, 0.87, 0.92))
			Guard.Mood.SICK:
				draw_string(font, over + Vector2(-14, 20), "+", HORIZONTAL_ALIGNMENT_LEFT, -1, 64, Color(0.95, 0.6, 0.6))


	## A speech bubble with `text` in it, its bottom at `over`.
	func _bubble(over: Vector2, text: String):
		var font = ThemeDB.fallback_font
		var size := 40
		var width := minf(font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x, 1100.0)
		var lines := ceili(font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x / 1100.0)
		var box = Rect2(over - Vector2(width / 2.0 + 20.0, lines * size * 1.2 + 24.0), Vector2(width + 40.0, lines * size * 1.2 + 24.0))
		draw_rect(box, Color(0.96, 0.94, 0.88, 0.92))
		draw_colored_polygon(PackedVector2Array([over + Vector2(-14, 0), over + Vector2(14, 0), over + Vector2(0, 22)]),
			Color(0.96, 0.94, 0.88, 0.92))
		draw_multiline_string(font, box.position + Vector2(20.0, size + 6.0), text, HORIZONTAL_ALIGNMENT_LEFT, width, size,
			-1, Color(0.12, 0.1, 0.08))


	## A meter: a ring filled to `sure` round a mark, `grow` times its size.
	func _mark(over: Vector2, sure: float, mark: String, colour: Color, grow: float):
		var radius = Grid.tiles(0.22) * grow
		draw_circle(over, radius + 8.0 * grow, StealthWatch.METER_BACK)
		draw_arc(over, radius, -PI / 2.0, -PI / 2.0 + TAU * clampf(sure, 0.0, 1.0), 32, colour, 14.0 * grow)
		var font = ThemeDB.fallback_font
		var size = int(64 * grow)
		var width = font.get_string_size(mark, HORIZONTAL_ALIGNMENT_CENTER, -1, size).x
		draw_string(font, over + Vector2(-width / 2.0, size * 0.35), mark, HORIZONTAL_ALIGNMENT_LEFT, -1, size, colour)


## Arrows at the edge of the screen for guards growing sure who are off it -
## the one you cannot see is the one that catches you, zoomed in.
class _EdgeArrows extends Control:
	var watch: StealthWatch = null

	func _ready():
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _process(_delta):
		# Sized by hand, as the vignette is: nothing above to anchor to.
		position = Vector2.ZERO
		size = get_viewport_rect().size
		queue_redraw()

	## Where each arrow goes: [{guard, at, towards}] for every guard growing
	## sure whose head is off the screen.
	func arrows() -> Array:
		var found := []
		if watch == null:
			return found
		var inside = Rect2(Vector2.ZERO, size).grow(-StealthWatch.ARROW_MARGIN)
		var middle = size / 2.0
		for guard in watch.guards:
			if not is_instance_valid(guard):
				continue
			var sure: float = watch.suspicion.get(guard, 0.0)
			if sure <= 0.0 and watch.spotted_by != guard:
				continue
			var on_screen: Vector2 = guard.get_global_transform_with_canvas().origin
			if inside.has_point(on_screen):
				continue
			var towards = (on_screen - middle).normalized()
			# Out along that line from the middle until it meets the inset edge.
			var reach = INF
			if absf(towards.x) > 0.0001:
				reach = minf(reach, (inside.size.x / 2.0) / absf(towards.x))
			if absf(towards.y) > 0.0001:
				reach = minf(reach, (inside.size.y / 2.0) / absf(towards.y))
			found.append({"guard": guard, "at": middle + towards * reach, "towards": towards, "sure": sure})
		return found

	func _draw():
		for arrow in arrows():
			var caught = watch.spotted_by == arrow.guard
			var colour = StealthWatch.METER_SURE if caught else StealthWatch.METER_DOUBT
			colour.a = lerpf(0.55, 1.0, arrow.sure)
			var tip: Vector2 = arrow.at
			var back: Vector2 = tip - arrow.towards * StealthWatch.ARROW_SIZE * 1.6
			var side: Vector2 = arrow.towards.orthogonal() * StealthWatch.ARROW_SIZE * 0.8
			draw_colored_polygon(PackedVector2Array([tip, back + side, back - side]), colour)


## What a click would do, in a small panel right over whoever it is for - see
## prompt(). On the HUD rather than the map, so it stays one size however far
## the camera is zoomed.
class _Prompt extends PanelContainer:
	var watch: StealthWatch = null
	var _text: RichTextLabel = null
	## The lines last written, so the text is only rebuilt when it changes.
	var _written: Array = []

	func _ready():
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		var box := StyleBoxFlat.new()
		box.bg_color = Color(0.06, 0.08, 0.11, 0.88)
		box.border_color = StealthWatch.PROMPT_RING
		box.set_border_width_all(2)
		box.set_corner_radius_all(6)
		box.content_margin_left = 12
		box.content_margin_right = 12
		box.content_margin_top = 6
		box.content_margin_bottom = 6
		add_theme_stylebox_override("panel", box)
		_text = RichTextLabel.new()
		_text.bbcode_enabled = true
		_text.fit_content = true
		_text.scroll_active = false
		_text.autowrap_mode = TextServer.AUTOWRAP_OFF
		_text.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_text.add_theme_font_size_override("normal_font_size", 18)
		add_child(_text)
		visible = false

	func _process(_delta):
		var shown: Array = watch.prompt() if watch != null and not watch.ui_hidden else []
		if shown.is_empty() or not (shown[0] is Vector2 or is_instance_valid(shown[0])):
			visible = false
			return
		var lines: Array = shown[1]
		if lines != _written:
			_written = lines.duplicate(true)
			var written := PackedStringArray()
			for line in lines:
				if line[2]:
					written.append("[color=#%s]%s[/color]   %s" % [StealthWatch.PROMPT_KEY.to_html(false), line[0], line[1]])
				else:
					written.append("[color=#%s]%s   %s[/color]" % [StealthWatch.PROMPT_CANNOT.to_html(false), line[0], line[1]])
			_text.text = "\n".join(written)
			reset_size()
		visible = true
		# Just over their head: as high as they stand above their tile, and a
		# little more.
		var head := 0.0
		var anchor: Vector2
		if shown[0] is Vector2:
			anchor = shown[0]
		else:
			anchor = shown[0].global_position
			var sprite = shown[0].get("sprite")
			if sprite != null and is_instance_valid(sprite):
				head = sprite.head_height()
		var world = anchor - Vector2(0.0, Grid.HALF_TILE.y + head + Grid.tiles(0.2))
		var screen = get_viewport().get_canvas_transform() * world
		position = (screen - Vector2(size.x / 2.0, size.y)).round()


## What there is to do besides getting out, under the bar - ticked off as it
## is done, and struck when it can no longer be. Only on a map that has some.
class _ObjectiveList extends PanelContainer:
	var watch: StealthWatch = null
	var _text: RichTextLabel = null
	var _written := []

	func _ready():
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		var box := StyleBoxFlat.new()
		box.bg_color = Color(0.06, 0.08, 0.11, 0.78)
		box.set_corner_radius_all(6)
		box.content_margin_left = 12
		box.content_margin_right = 12
		box.content_margin_top = 6
		box.content_margin_bottom = 6
		add_theme_stylebox_override("panel", box)
		_text = RichTextLabel.new()
		_text.bbcode_enabled = true
		_text.fit_content = true
		_text.scroll_active = false
		_text.autowrap_mode = TextServer.AUTOWRAP_OFF
		_text.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_text.add_theme_font_size_override("normal_font_size", 16)
		add_child(_text)

	func _process(_delta):
		var listed: Array = watch.objectives() if watch != null else []
		visible = not listed.is_empty() and not watch.ui_hidden
		if not visible:
			return
		if listed != _written:
			_written = listed.duplicate(true)
			var lines := PackedStringArray()
			for objective in listed:
				match objective[1]:
					"done":
						lines.append("[color=#9fc7a4]Done: %s[/color]" % objective[0])
					"lost":
						lines.append("[color=#8a919c][s]%s[/s][/color]" % objective[0])
					_:
						lines.append("[color=#e8e2d4]%s[/color]" % objective[0])
			_text.text = "\n".join(lines)
			reset_size()
		var bar = watch._bar
		if bar != null and is_instance_valid(bar):
			position = Vector2(bar.position.x, bar.position.y + bar.size.y + 6.0)


## --- Planted evidence ---
##
## Something that frames whoever has it (ItemDefinition.frames - the Stolen
## Signet) can be slipped into the pockets of a guard who has not noticed the
## party: the pick-pocket key, once there is nothing left to lift (plant). The
## next watchman or captain to get a good look at him - FRAME_NOTICE_SECONDS
## with him in view, within FRAME_NOTICE_TILES - finds it, and marches him off to
## answer for it (_frame_found): both walk off on an errand nothing draws them
## from, to the far end of the watch's beats (_march_point). The framed one is
## gone for good - counted in the snapshot with whoever fought and lost, so he
## is not there when the party walks back in - and the other goes back to his
## beat after FRAME_ESCORT_SECONDS.

const FRAME_NOTICE_SECONDS := 2.0
const FRAME_NOTICE_TILES := 4.0
const FRAME_ESCORT_SECONDS := 12.0
## The flag a guard telling his own round sets (tell_patrol), with his id.
const ROUTE_TOLD := "route_told:"

## Framed guard -> how long somebody has had a good look at him.
var _framed: Dictionary = {}
## Ids of guards marched off for good.
var _framed_away: Array = []


## The first thing in the leader's bag that frames whoever has it, or "".
func evidence_key() -> String:
	for item_key in Campaign.inventory_of(leader_key()):
		var item: ItemDefinition = ItemDatabase.item(item_key) if item_key != "" else null
		if item != null and item.frames:
			return item_key
	return ""


## Whose pockets evidence could be slipped into right now - `preferred`, if
## his - or null.
func plant_target(preferred = null) -> Guard:
	if (_lacing != null and _is_mine(_busy_group)) or evidence_key() == "":
		return null
	if _can_plant(preferred):
		return preferred
	for guard in guards:
		if _can_plant(guard):
			return guard
	return null


func _can_plant(guard) -> bool:
	return is_instance_valid(guard) and not guard.framed and not guard.knocked_out \
		and (guard.kind == Guard.Kind.WATCHMAN or guard.kind == Guard.Kind.CAPTAIN) and unaware_beside(guard)


## Slips the leader's evidence into the pockets of whoever is unaware beside
## him - `preferred`, if he is.
func plant(preferred = null) -> bool:
	var guard = plant_target(preferred)
	var item_key := evidence_key()
	if guard == null or item_key == "" or spotted_by != null:
		return false
	_seen_again()
	Campaign.take_item(leader_key(), item_key)
	guard.framed = true
	_framed[guard] = 0.0
	var item: ItemDefinition = ItemDatabase.item(item_key)
	if scene.has_method("log_message"):
		scene.log_message("Slipped the [color=yellow]%s[/color] into [color=yellow]%s[/color]'s pocket. Now somebody only has to find it.\n" % [
			item.name if item != null else item_key, _name_of(guard)])
	return true


## Whoever has a good look at somebody framed finds what is on him.
func _check_framed(delta: float):
	for framed in _framed.keys():
		if not is_instance_valid(framed) or framed.knocked_out or framed.on_errand():
			continue
		var finder := _framed_seen_by(framed)
		if finder == null:
			continue
		_framed[framed] += delta
		if _framed[framed] >= FRAME_NOTICE_SECONDS:
			_frame_found(framed, finder)
			return


## A watchman or captain near enough to `framed`, with him in view, and free to
## do something about it - or null.
func _framed_seen_by(framed: Guard) -> Guard:
	for other in guards:
		if other == framed or not is_instance_valid(other) or other.knocked_out or other.framed:
			continue
		if other.kind != Guard.Kind.WATCHMAN and other.kind != Guard.Kind.CAPTAIN:
			continue
		if other.mood in Guard.ABSORBED or other.global_position.distance_to(framed.global_position) > Grid.tiles(FRAME_NOTICE_TILES):
			continue
		if _seen.get(other, {}).has(tile_of(framed.global_position)):
			return other
	return null


## `finder` has found the evidence on `framed`: both walk off, `framed` for good.
func _frame_found(framed: Guard, finder: Guard):
	_framed.erase(framed)
	var away := _march_point([framed, finder])
	if scene.has_method("log_message"):
		scene.log_message("[color=yellow]%s finds the evidence on %s - and marches him off to answer for it![/color]\n" % [
			_name_of(finder), _name_of(framed)])
	framed.send_on_errand(Guard.Mood.REPORTING, away, 0.5, Callable(), _marched_off.bind(framed))
	finder.send_on_errand(Guard.Mood.REPORTING, away, FRAME_ESCORT_SECONDS)


## Somewhere far off: of every guard's beat, the waypoint furthest from the
## leader - or, with no beats on the map, the post of the guard furthest from
## him. `leaving_out` are not asked about their posts.
func _march_point(leaving_out: Array = []) -> Vector2:
	var party = scene.get("party")
	var from: Vector2 = party.leader.global_position if party != null and party.leader != null else Vector2.ZERO
	var best := from
	var best_gap := -1.0
	for guard in guards:
		if not is_instance_valid(guard):
			continue
		var places: Array = guard.patrol_points()
		if places.is_empty() and not leaving_out.has(guard):
			places = [guard.post()]
		for at in places:
			var gap: float = from.distance_to(at)
			if gap > best_gap:
				best_gap = gap
				best = at
	return best


## `framed` is gone, marched off: off the watch, and out of the map.
func _marched_off(framed: Guard):
	if not is_instance_valid(framed):
		return
	_framed_away.append(_id_of(framed))
	guards.erase(framed)
	suspicion.erase(framed)
	if scene.has_method("log_message"):
		scene.log_message("[color=yellow]%s[/color] is gone - marched off, and not coming back.\n" % _name_of(framed))
	framed.queue_free()


## The ice has gone from under `guard`, over deep water (MapElements._gives_way): gone for good, what he had on him with him, and a body
## lying or dragged there too - with nothing left to be found.
func goes_under(guard: Guard):
	if not is_instance_valid(guard):
		return
	var was_up := not guard.knocked_out
	if _dragging == guard:
		_let_go()
	_framed_away.append(_id_of(guard))
	guards.erase(guard)
	suspicion.erase(guard)
	_bodies.erase(guard)
	if was_up:
		stats.takedowns += 1
	if scene.has_method("log_message"):
		scene.log_message(("[color=yellow]%s[/color] falls through the ice into deep water, and goes under.\n" if was_up \
			else "[color=yellow]%s[/color] goes under with the ice, and will not be found.\n") % _name_of(guard))
	scene.elements._splash(null, guard.global_position, 1.0)
	guard.set_process(false)
	guard.remove_from_group("guards")
	if guard.sprite == null or not LightView.shown():
		guard.queue_free()
		return
	guard.sprite.sink()
	get_tree().create_timer(CombatantSprite.sinking_seconds() + 0.3).timeout.connect(guard.queue_free)


## Whether `guard` has been marched off (for a test, and the snapshot).
func marched_off(id: String) -> bool:
	return _framed_away.has(id)


## --- Talking in disguise ---
##
## A guard's own small talk (Guard.small_talk) - a conversation E beside him
## plays, in a disguise he takes at face value - can do more than settle the
## map. While it is on, the watch knows who it is with (_talking_to), and a
## conversation can call:
##
##     do Campaign.stealth_watch.send_away(30)   # off to the far end of the beats for 30 s
##     do Campaign.stealth_watch.tell_patrol()   # his round, drawn from now on
##     do Campaign.stealth_watch.hand_over()     # whatever is in his pockets - a key
##
## Each does nothing outside such a conversation.

var _talking_to: Guard = null


## The guard being talked to, sent off on an errand nothing draws him from for
## `seconds`, and back to his beat after.
func send_away(seconds: float = 30.0) -> bool:
	if not is_instance_valid(_talking_to):
		return false
	var guard := _talking_to
	var away := _march_point([guard])
	guard.send_on_errand(Guard.Mood.REPORTING, away, seconds)
	if scene.has_method("log_message"):
		scene.log_message("[color=yellow]%s[/color] goes off where he was sent.\n" % _name_of(guard))
	return true


## The guard being talked to tells his round - or, naming another guard (by
## his node's name), that one's: drawn from now on, as if a roster had been
## read.
func tell_patrol(whose: String = "") -> bool:
	if not is_instance_valid(_talking_to):
		return false
	var told: Guard = _talking_to
	if whose != "":
		told = null
		for guard in guards:
			if is_instance_valid(guard) and String(guard.name) == whose:
				told = guard
		if told == null:
			push_warning("StealthWatch.tell_patrol('%s'): there is no guard of that name on this map." % whose)
			return false
	Campaign.set_flag(ROUTE_TOLD + _id_of(told))
	if told.route_known_flag != "":
		Campaign.set_flag(told.route_known_flag)
	if scene.has_method("log_message"):
		scene.log_message("[color=yellow]%s[/color] tells you %s round.\n" % [_name_of(_talking_to), "his" if told == _talking_to else "%s's" % _name_of(told)])
	return true


## The guard being talked to hands over what is in his pockets - the key he
## was asked for - as if they had been picked.
func hand_over() -> bool:
	if not is_instance_valid(_talking_to) or _talking_to.picked:
		return false
	var guard := _talking_to
	var names := []
	for item_key in guard.pockets:
		if Campaign.give_item(leader_key(), item_key):
			var item = ItemDatabase.item(item_key)
			names.append(item.name if item != null else item_key)
	if guard.picked_message != "":
		names.append(guard.picked_message)
	guard.picked = true
	if guard.picked_flag != "":
		Campaign.set_flag(guard.picked_flag)
	if scene.has_method("log_message"):
		scene.log_message("[color=yellow]%s[/color] hands over %s.\n" % [_name_of(guard), ", ".join(names) if not names.is_empty() else "nothing at all"])
	return true
