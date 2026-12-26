extends Node
## Network play (docs/multiplayer_plan.md Step 2; the designer, 2026-10-29): two
## machines on one network, one hosting and the other joining. The host decides
## - it owns Campaign, the scene and the guards - and the joiner sends what its
## player does and shows what it is told. Godot's own high-level multiplayer
## (ENetMultiplayerPeer, @rpc), every call on this node: an autoload's path is
## the one node path the two machines are sure to share.
##
## Hosting and joining: host() / join(address) / leave(); active(), is_host(),
## is_joiner(), joined(). A host says so on the network once a second (BEACON,
## on DISCOVERY_PORT) and look_for_games() hears it; typing an address always
## works too, since a virtual LAN often passes no broadcasts on. Hosting also
## asks the router to open the game to the internet (UPnP; "Over the internet").
##
## Players: the joiner says hello with its devices, and the host seats a player
## for one of them (Coop.join with the joiner's peer) and sends the whole table -
## Coop.players and Campaign.controllers - to the joiner whenever it changes.
## A machine that drops out takes its player with it, and what they steered goes
## to the other player (Coop.leave) - mid-fight too (the designer, 2026-10-29).
##
## Whom each steers (the designer, 2026-10-30): the joiner chooses whom to play
## as it first comes into the host's game (CharacterChoice, choose_characters),
## the host keeping the rest. After that a change is asked of the other player -
## the pause menu's Party Management (PlayersPanel) - and made only if they agree
## (ask_for, SteerRequest). The host is the one who leads: it can send the
## joiner away (kick). In a fight a change waits for a moment both machines'
## fights are sure to be at - one of the host's characters' turns - and goes
## along with the moves (_steer_when_both_can, the "steer" move), so neither
## machine ever plays a turn as the other thinks somebody else should.
##
## Following the host: the joiner never changes scene by itself
## (may_change_scene). Every change on the host is sent with Campaign as it
## stands then (scene_changing -> _follow), and the joiner puts that state on
## and changes too - so the map arriving does to the state what the host's
## arriving did. After that Campaign is kept the host's (_send_state): sent
## whenever it has changed and every few seconds anyway, and held back while
## the joiner is still changing scene. A joiner seated while the host is on a
## map comes straight there (_welcome), and one seated mid-fight into the fight.
## The host leaving sends the joiner back to the title screen.
##
## A fight under way, joined (the designer, 2026-10-30): the host keeps every
## fight's beginning - Campaign as it went in - and everything done in it
## since, in order (_history, _answers_given), alone or not. A joiner seated
## mid-fight is sent all of it with the seed (_join_fight), goes into the same
## fight from the same beginning and plays it through again, fast and behind a
## curtain, its own presses held (catching_up), until it stands where the
## host's does; then it plays on with it, and the characters it chose are
## handed over as soon as the fight allows.
##
## Guards: on a watched map only the host's watch decides anything; the
## joiner's is a puppet (StealthWatch.puppet, Guard.puppet) given how things
## stand there WATCHES_A_SECOND times a second (_watched): each guard's place,
## facing, mood and suspicion, the alert, the doors, the lamps and what is
## still lying about. Caught, the host builds the fight and changes scene, and
## the encounter goes with Campaign to the joiner like any other.
##
## Fights, replayed (docs/multiplayer_plan.md Step 2, 8): a fight is played on
## both machines from one seed and the same moves. The host gives the encounter
## its seed as it goes into the fight (scene_changing). Whoever's character it
## is moves on their own machine as anybody would, and each move - a walk, a
## skill, the end of the turn, a step back, a move readied, the party placed -
## is sent (fight_move) and done on the other machine too, once its fight has
## come to the same turn and stands waiting (_play_moves). The AI needs nothing
## sent: the seed makes its turns the same. A question in the middle of
## something (ReactionPrompt), a quick time or a hack is the decider's, on their
## machine, and what they decide is sent (decided). After every turn the
## joiner's fight_state is checked against the host's (_fight_check); told
## apart - something rolled outside Combat.rng - the host's numbers are put on
## the joiner's fight and the turn is written down (parted).
##
## Walking, presses and pings: on a map each machine walks its own players'
## groups and says where their leaders are WALKS_A_SECOND times a second
## (_walked, unreliable but in order); the other machine's copy of a group is a
## puppet (ExplorationParty.puppet) and walk_to's it there - on the host only
## once it has checked the group could stand there. A press on the joiner that
## does something to the world (HOSTS_PRESSES, and the number keys on a watched
## map) is not acted on there: it goes to the host (forwards), which hands it to
## the map as a press from that player's device - Coop.REMOTE_DEVICE_BASE plus
## their number - so it is done as them (Coop.acting). Stay Here is done on
## both, since who stays is the joiner's own line. A move used from the joiner's
## moves panel goes the same way (use_move). Pings go both ways.
##
## Nothing another machine sends is trusted: every call from the joiner is
## checked for who sent it and what it holds, and objects never travel
## (SceneMultiplayer.allow_object_decoding stays off) - a resource goes as its
## file, or as its script and stored properties (resource_to_data), and only
## the game's own data scripts are made from them (data_to_resource).

## Hosting, joined, left, or a player in or out.
signal changed
## look_for_games heard a host, or one has gone quiet.
signal games_found
## Something to tell whoever is at this machine: joined, turned away, the host gone.
signal told(text: String)
## What a picture or a store on screen shows of Campaign - the bags, the purse,
## the flags - was changed by the other machine: the host's state put on here,
## or on the host what the joiner did (a deal, a picture's or a menu's
## changes). An open store or picture draws itself again.
signal campaign_changed
## Read-only party strip while the joiner's open menu retains its own draft.
signal preparation_status(ready: Dictionary, lists: Dictionary)

const PORT := 24700
const DISCOVERY_PORT := 24701
## What a host's beacon begins with.
const BEACON := "MOT-HOST"
## What the two machines say to each other. Bumped whenever that changes; a
## joiner with another is turned away.
const PROTOCOL := 15
const BEACON_SECONDS := 1.0
## How long a game goes unheard before the Join list forgets it.
const FORGET_SECONDS := 4.0
## How long joining may take before it is given up.
const JOIN_SECONDS := 8.0
## How long a machine that has connected has to say hello.
const HELLO_SECONDS := 6.0
## How often the host looks whether Campaign has changed, and how long it goes
## at most without sending it anyway.
const STATE_SECONDS := 0.25
const STATE_ANYWAY_SECONDS := 3.0
## Where a resource sent as data may take its script from - the game's own
## data, never anything else.
const DATA_SCRIPTS := ["res://combat/resources/", "res://campaign/", "res://data/", "res://hacking/", "res://quicktime/"]
## How often a machine says where its groups' leaders are, walking - and,
## standing still, how long it goes without saying anyway.
const WALKS_A_SECOND := 20.0
const WALK_ANYWAY_SECONDS := 0.5
## How often the host says how its watch stands, on a watched map.
const WATCHES_A_SECOND := 10.0
## The one scene every fight is played in.
const FIGHT_SCENE := "res://scenes/game.tscn"
## The moves a fight sends - and "steer", who steers whom changing at that
## point of the fight (the host's alone to send).
const FIGHT_MOVES := ["walk", "skill", "technique", "end_turn", "undo", "ready", "prepare_wind", "unready", "deployed", "steer", "prone", "let_go", "land"]
## How much faster a fight joined under way is played through, catching up.
const CATCH_UP_SPEED := 8.0
## The presses on a map that do something to the world, which on a joiner are
## the host's to act on. Throwing (T) and the Outside Spell key (G) are not
## among them: their aiming and their choices are the joiner's own, on its own
## screen, and what they come to is done on the host (do_on_host). Nor are the
## dash and the vault: they move the joiner's own line, which walks on its own
## machine - and that it dashed is told (do_on_host, "dash"). Done on the host,
## as until 2026-12-25, they moved a copy that only goes where it is said to be.
const HOSTS_PRESSES: Array[StringName] = [&"interact", &"swap_leader", &"listen",
	&"ambush", &"take_off_disguise", &"next_disguise", &"take_down", &"pick_pocket"]
## Presses acted on by both: what they change is the joiner's own line.
const BOTH_PRESSES: Array[StringName] = [&"stay_here", &"call_party"]

enum Role { NONE, HOST, JOINER }

var role := Role.NONE
## The host's address and port - joining or joined.
var host_address := ""
var host_port := PORT
## Where the beacon is sent: every machine on the network - or, in a test, one.
var beacon_to := "255.255.255.255"
var discovery_port := DISCOVERY_PORT
## The games heard: "address:port" -> {name, address, port, protocol, heard}.
var found := {}
## What this machine calls its game in the other's Join list.
var game_name := ""

var _peer: ENetMultiplayerPeer = null
var _beacon: PacketPeerUDP = null
var _beacon_clock := 0.0
var _listener: PacketPeerUDP = null
## Joining: when it began (msec), to give it up after JOIN_SECONDS; -1 once seated.
var _joining_since := -1
## Joined: whether the host has seated this machine's player yet.
var _seated := false
## Peers connected that have not said hello: peer -> msec.
var _strangers := {}
## Peers whose hello was turned away, cut off once it has gone.
var _turned_away := {}
## The devices this machine's players played with before joining, to sit
## back down with on leaving.
var _own_devices: Array = []
var _table_due := false
var _state_clock := 0.0
var _state_anyway := 0.0
var _state_digest := 0
## Joiner: a change of scene the host has asked for, waiting until a change
## already under way is over - {path, state}.
var _follow_due := {}
## Joiner: Campaign from the host, kept while a change of scene is under way.
var _state_held = null
var _following := false
var _arriving_as_it_stands := false
var _walk_clock := 0.0
## Player id -> [where, facing left, walking, msec] as last said.
var _walk_said := {}
## Where a press was made (_as_they_stood): how many walks each player here has had said for them, how many of another machine's
## player's are heard or passed over by now, and how often each has been set down somewhere by the host (set_down) - by _seat,
## so that whoever sits down there next starts from nothing.
var _walks_said := {}
var _walks_heard := {}
var _set_downs := {}
var _watch_clock := 0.0
## What was last said of a map nobody watches (_say_how_it_stands), and when.
var _things_said := 0
var _things_said_at := 0
## The fight being played here, and how many turns of it have begun.
var _fight: Combat = null
var fight_turn := 0
## Moves from the other machine still to be done here: [turn, combatant id, kind, args].
var _moves: Array = []
var _playing_move := false
var _replaying := false
## Questions asked in this fight here, and the other machine's answers by number.
var _questions := 0
var _answers := {}
## The host: each side's fight_state hash by turn, until both are in.
var _checks_here := {}
var _checks_there := {}
## The turns the two fights were told apart and the joiner's put right, and how
## many turns have been checked and found the same.
var parted: Array = []
var checked_turns := 0
## The host: the balloon showing a conversation now. The joiner: its copy.
var _balloon: Node = null
var _mirror: ConversationMirror = null

## Choosing whom to play: on the joiner, whether its player has, since joining,
## and the panel while it is up; on the host, the machines still choosing.
var _chosen := false
var _choice: Node = null
var _choosing := {}
## A change of who steers whom asked of this machine's player, while it is up.
var _request: Node = null
## The host, in a fight: changes agreed, waiting for a moment both fights are
## sure to be at - key -> player.
var _steering_due := {}
## Whether nothing has been done yet in the turn under way here.
var _turn_fresh := true
## The host: Campaign.controllers as the fight's own record last had them.
var _steering_noted := {}
## The joiner: how many of the fight's moves have been made here, its own and the host's (the host has them all in _history).
var _moves_made := 0
## The joiner: the host's controllers, kept for once its fight is over.
var _controllers_after_fight = null

## A fight's beginning, kept for a joiner who comes in under way: Campaign as
## it went in, caught as the scene changed (_fight_start_due) and taken on as
## the fight began. Empty for a fight begun some other way.
var _fight_start_due := {}
var _fight_start := {}
## The host: everything done in the fight here, in order, as moves - its own,
## the joiner's and the changes of who steers whom - and every answer.
var _history: Array = []
var _answers_given := {}
## The joiner: a fight on its way here - what comes for it is kept, not dropped.
var _fight_coming := false
## The joiner, catching up: the fight's history to come, how much of the moves
## waiting is history still, the turn the host's fight was at, the answers.
var _catch_up_due := {}
var _history_left := 0
var _catch_up_turn := 0
var _known_answers := {}
var _caught_up := true
var _curtain: CanvasLayer = null

## Both choosing an answer (the designer, 2026-10-30), on the host: each
## player's pick for the line up now, and who began the conversation.
var _picks := {}
var _starter := -1


func _ready():
	process_mode = Node.PROCESS_MODE_ALWAYS
	game_name = _machine_name()
	multiplayer.peer_connected.connect(_on_peer_connected)
	multiplayer.peer_disconnected.connect(_on_peer_disconnected)
	multiplayer.connected_to_server.connect(_on_connected)
	multiplayer.connection_failed.connect(_on_connection_failed)
	multiplayer.server_disconnected.connect(_on_host_gone)
	Coop.players_changed.connect(_on_players_changed)
	Pings.pinged.connect(_on_pinged)


func active() -> bool:
	return role != Role.NONE


func is_host() -> bool:
	return role == Role.HOST


func is_joiner() -> bool:
	return role == Role.JOINER


## Joining, and seated at the host's table.
func joined() -> bool:
	return role == Role.JOINER and _seated


## Playing with another machine right now: hosting with a joiner seated, or
## seated at a host's table.
func with_another() -> bool:
	return (is_host() and not _seated_peers().is_empty()) or joined()


## The Players panel's network half (PlayersPanel).
func make_panel() -> Control:
	return NetPanel.new()


## --- Hosting and joining ---


## Opens this machine to another player, on `port` - every network it is on
## with `bind_ip` "*", or only that address (a test: 127.0.0.1).
func host(port: int = PORT, bind_ip: String = "*") -> Error:
	if active():
		return ERR_ALREADY_IN_USE
	var peer := ENetMultiplayerPeer.new()
	peer.set_bind_ip(bind_ip)
	var err := peer.create_server(port, Coop.MAX_PLAYERS - 1)
	if err != OK:
		told.emit("Could not host on port %d: %s." % [port, error_string(err)])
		return err
	_peer = peer
	multiplayer.multiplayer_peer = peer
	role = Role.HOST
	host_address = ""
	host_port = port
	Coop.local_peer = 1
	Coop.networked = true
	if Coop.players.is_empty():
		Coop.join(_device_here())
	for player in Coop.players:
		if player.peer == 0:
			player.peer = 1
	stop_looking()
	_beacon = PacketPeerUDP.new()
	_beacon.set_broadcast_enabled(true)
	_beacon.set_dest_address(beacon_to, discovery_port)
	_beacon_clock = 0.0
	# Open on every network: the router is asked to let the internet in too.
	if bind_ip == "*":
		_open_router(port)
	changed.emit()
	Coop.players_changed.emit()
	return OK


## --- Join codes ---
##
## An address and port packed into something to read out or paste, such as K7QF-2MXA (the
## designer, 2026-11-05). No server: the code is the address, written another way - it
## does not hide it, and the host must be reachable just as for the address. Base 32
## without the letters people misread (I, L, O, U); 32 bits of IPv4, the port if it is not
## the usual one, and a byte to catch a mistyped code. So 8 characters, or 12 with a port.

const CODE_LETTERS := "0123456789ABCDEFGHJKMNPQRSTVWXYZ"


## The code for `address` (IPv4, with or without ":port"), or "" for anything else.
static func code_for(address: String, port: int = PORT) -> String:
	var bits := address.strip_edges()
	if bits.contains(":"):
		var parts := bits.split(":")
		if parts.size() != 2 or not parts[1].is_valid_int():
			return ""
		bits = parts[0]
		port = parts[1].to_int()
	if not bits.is_valid_ip_address() or bits.contains(":") or port < 1 or port > 65535:
		return ""
	var bytes := PackedByteArray()
	for part in bits.split("."):
		bytes.append(part.to_int())
	if port != PORT:
		bytes.append(port >> 8)
		bytes.append(port & 255)
	bytes.append(_code_check(bytes))
	var letters := ""
	var held := 0
	var count := 0
	for byte in bytes:
		held = (held << 8) | byte
		count += 8
		while count >= 5:
			count -= 5
			letters += CODE_LETTERS[(held >> count) & 31]
		held &= (1 << count) - 1
	if count > 0:
		letters += CODE_LETTERS[(held << (5 - count)) & 31]
	return "%s-%s" % [letters.substr(0, letters.length() / 2), letters.substr(letters.length() / 2)]


## What a code comes to: {"address", "port"} - or empty, for anything that is not one
## (an address typed as it is, a mistyped code).
static func read_code(code: String) -> Dictionary:
	var letters := code.strip_edges().to_upper().replace("-", "").replace(" ", "")
	letters = letters.replace("O", "0").replace("I", "1").replace("L", "1")
	if letters.length() != 8 and letters.length() != 12:
		return {}
	var bytes := PackedByteArray()
	var held := 0
	var count := 0
	for i in letters.length():
		var value := CODE_LETTERS.find(letters[i])
		if value < 0:
			return {}
		held = (held << 5) | value
		count += 5
		if count >= 8:
			count -= 8
			bytes.append((held >> count) & 255)
		held &= (1 << count) - 1
	if bytes.size() != 5 and bytes.size() != 7:
		return {}
	var check: int = bytes[bytes.size() - 1]
	bytes.resize(bytes.size() - 1)
	if _code_check(bytes) != check:
		return {}
	var port: int = (bytes[4] << 8) | bytes[5] if bytes.size() == 6 else PORT
	return {"address": "%d.%d.%d.%d" % [bytes[0], bytes[1], bytes[2], bytes[3]], "port": port}


static func _code_check(bytes: PackedByteArray) -> int:
	var sum := 0x5A
	for byte in bytes:
		sum = ((sum * 31) + byte) & 255
	return sum


## Joins the game hosted at `address` ("192.168.1.20", or with ":port", or a join code).
func join(address: String, port: int = PORT) -> Error:
	# A join code, for an address.
	var coded := read_code(address)
	if not coded.is_empty():
		address = coded.address
		port = coded.port
	if active():
		return ERR_ALREADY_IN_USE
	address = address.strip_edges()
	if address.count(":") == 1 and address.get_slice(":", 1).is_valid_int():
		port = int(address.get_slice(":", 1))
		address = address.get_slice(":", 0)
	if address == "":
		told.emit("Type the address of the machine hosting the game.")
		return ERR_INVALID_PARAMETER
	var peer := ENetMultiplayerPeer.new()
	var err := peer.create_client(address, port)
	if err != OK:
		told.emit("Could not join %s: %s." % [address, error_string(err)])
		return err
	_peer = peer
	multiplayer.multiplayer_peer = peer
	role = Role.JOINER
	host_address = address
	host_port = port
	_seated = false
	_joining_since = Time.get_ticks_msec()
	_own_devices = _devices_here()
	stop_looking()
	changed.emit()
	return OK


## Ends hosting, or leaves the game joined - this machine plays on alone. A
## joiner was in the host's story, so it goes back to the title screen.
func leave():
	if not active():
		return
	var was_following := follows()
	if is_host():
		for id in range(Coop.players.size() - 1, -1, -1):
			if not Coop.is_local(id):
				Coop.leave(id)
	_close()
	if was_following:
		_back_to_the_title("You have left the game.")


## The host sends player `id`'s machine away - Kick out on their row (the
## designer, 2026-10-30: the host leads). They are told why, then cut off.
func kick(id: int):
	if not is_host() or Coop.is_local(id):
		return
	var peer: int = Coop.player(id).get("peer", 0)
	if peer > 1 and _peer != null:
		_kicked.rpc_id(peer, "The host sent you out of the game.")
		_kicked_out[peer] = true
		# Long enough for the word to arrive before the line goes.
		_turned_away[peer] = Time.get_ticks_msec()


## The machines kicked out, to say so when they go.
var _kicked_out := {}


@rpc("authority", "reliable")
func _kicked(why):
	if not is_joiner():
		return
	var was_following := follows()
	told.emit(str(why))
	_close()
	if was_following:
		_back_to_the_title(str(why))


func _close():
	if _beacon != null:
		_beacon.close()
		_beacon = null
	if _peer != null:
		_peer.close()
		_peer = null
	multiplayer.multiplayer_peer = OfflineMultiplayerPeer.new()
	var was_joiner := is_joiner()
	if is_host():
		_close_router()
	role = Role.NONE
	_seated = false
	_joining_since = -1
	_strangers.clear()
	_turned_away.clear()
	_follow_due = {}
	_state_held = null
	_state_digest = 0
	_moves.clear()
	_balloon = null
	_close_mirror()
	_chosen = false
	_choosing.clear()
	_steering_due.clear()
	_controllers_after_fight = null
	_fight_coming = false
	_catch_up_due = {}
	_known_answers.clear()
	_picks.clear()
	_walks_said.clear()
	_walks_heard.clear()
	_set_downs.clear()
	_things_said = 0
	_close_choice()
	_close_request()
	_end_catching_up()
	if _picture_asked >= 0:
		_picture_asked = -1
		Pictures.close()
	_scene_wanted = ""
	_pictures_out.clear()
	_changes_out.clear()
	_changes_sent = 0
	_change_base = {}
	_changes_taken.clear()
	_menu_open = false
	looking_there = {}
	_looked_at = ""
	parts_left.clear()
	Coop.networked = false
	Coop.local_peer = 0
	if was_joiner:
		# The host's table was the host's: back to this machine's own players,
		# steering everybody.
		Coop.reset()
		Campaign.controllers.clear()
		for device in _own_devices:
			Coop.join(device)
	else:
		for player in Coop.players:
			player.peer = 0
	changed.emit()
	Coop.players_changed.emit()


func _on_peer_connected(peer: int):
	if is_host():
		_strangers[peer] = Time.get_ticks_msec()


func _on_peer_disconnected(peer: int):
	_strangers.erase(peer)
	_turned_away.erase(peer)
	var kicked: bool = _kicked_out.get(peer, false)
	_kicked_out.erase(peer)
	_choosing.erase(peer)
	_changes_taken.erase(peer)
	looking_there = {}
	if not is_host():
		return
	var gone := false
	for id in range(Coop.players.size() - 1, -1, -1):
		if Coop.players[id].peer == peer:
			_picks.erase(id)
			Coop.leave(id)
			gone = true
	if gone:
		var said := "The other player was sent out of the game. Their characters are yours." if kicked \
			else "The other player has left. Their characters are yours."
		told.emit(said)
		say_in_game(said + "\n")
		# Mid-fight too (the designer, 2026-10-29): the turn under way, if it
		# was theirs, is this machine's player's now, and nothing more of theirs
		# is coming - nor any change of hands agreed with them.
		_moves.clear()
		_steering_due.clear()
		_close_request()
		if _fight != null and is_instance_valid(_fight) and not _fight.combat_over and not _fight.combatants.is_empty():
			Coop.fight_turn(_fight.player_of(_fight.get_current_combatant()) if _fight.controller.player_turn else Coop.ANYONE)
		# A conversation waiting on their answer goes on with this one's.
		_settle_picks()
		changed.emit()


## `text` written where whoever is at this machine reads it: the map's log, or
## the fight's.
func say_in_game(text: String):
	var scene := get_tree().current_scene
	if scene is ExplorationScene:
		scene.log_message(text)
	elif scene is GameScene and scene.combat != null and is_instance_valid(scene.combat):
		scene.combat.update_information.emit(text)


func _on_connected():
	_hello.rpc_id(1, PROTOCOL, build_key(), _own_devices)


func _on_connection_failed():
	told.emit("Could not reach %s." % host_address)
	_close()


func _on_host_gone():
	var was_following := follows()
	told.emit("The host has left the game.")
	_close()
	if was_following:
		_back_to_the_title("The host has left the game.")


## To the title screen's Players, saying `why` - unless already there.
func _back_to_the_title(why: String):
	var scene := get_tree().current_scene
	if scene == null or scene.scene_file_path == Campaign.MAIN_MENU:
		return
	Campaign.to_main_menu("players", why)


## --- Players ---


## A joiner's first words: what it plays, and with what.
@rpc("any_peer", "reliable")
func _hello(protocol, build, devices):
	if not is_host():
		return
	var peer := multiplayer.get_remote_sender_id()
	if not _strangers.has(peer):
		return
	_strangers.erase(peer)
	var refusal := refusal_for(protocol, build, devices)
	if refusal != "":
		_turned_away[peer] = Time.get_ticks_msec()
		_refused.rpc_id(peer, refusal)
		return
	# One player for each machine, as a rule: the first device it named - and
	# whom they play is theirs to choose, coming in (choose_characters).
	_choosing[peer] = true
	Coop.join(int(devices[0]), "", peer)
	told.emit("%s has joined over the network." % Coop.name_of(Coop.players.size() - 1))
	say_in_game("%s has joined over the network, and is choosing whom to play.\n" % Coop.name_of(Coop.players.size() - 1))
	changed.emit()
	# The table first - the joiner follows only once seated - then where the
	# game is.
	_send_table()
	_welcome(peer)


## Why a hello saying `protocol`, `build` and `devices` is turned away, or "".
func refusal_for(protocol, build, devices) -> String:
	if typeof(protocol) != TYPE_INT or protocol != PROTOCOL or typeof(build) != TYPE_STRING or build != build_key():
		return "That game is another version of Messengers of Truth."
	if typeof(devices) != TYPE_ARRAY or devices.is_empty() or typeof(devices[0]) != TYPE_INT \
			or devices[0] < Coop.KEYBOARD or devices[0] > 63:
		return "That game could not tell what you play with."
	if Coop.players.size() >= Coop.MAX_PLAYERS:
		return "That game is full."
	return ""


@rpc("authority", "reliable")
func _refused(why):
	if is_joiner():
		told.emit(str(why))
		_close()


## The whole table - who plays, on which machine, and whom each steers - for
## the joiner. Sent whenever it changes (Coop.players_changed).
func _send_table():
	_table_due = false
	if is_host() and not _seated_peers().is_empty():
		_table.rpc(Coop.players.duplicate(true), Campaign.controllers.duplicate())


@rpc("authority", "reliable")
func _table(players, controllers):
	if not is_joiner() or typeof(players) != TYPE_ARRAY or typeof(controllers) != TYPE_DICTIONARY:
		return
	var seats := []
	for each in players:
		if each is Dictionary and seats.size() < Coop.MAX_PLAYERS:
			seats.append({"id": seats.size(), "device": int(each.get("device", Coop.KEYBOARD)),
				"name": str(each.get("name", "")).left(24), "peer": int(each.get("peer", 0))})
	var steering := _plain_controllers(controllers)
	var first_time := not _seated
	_seated = true
	_joining_since = -1
	Coop.local_peer = multiplayer.get_unique_id()
	Coop.networked = true
	Coop.players = seats
	# In a fight who steers whom changes only with its moves ("steer"): the
	# host's table may be ahead of the fight here.
	if in_a_shared_fight() or _fight_coming:
		_controllers_after_fight = steering
	else:
		Campaign.controllers = steering
	if first_time:
		told.emit("Joined the game at %s." % host_address)
		changed.emit()
	Coop.players_changed.emit()


func _on_players_changed():
	# Another machine come or gone: a menu open holds the game, or no longer.
	MenuPause.reapply(get_tree())
	# Who steers whom changed in the middle of a fight here: at this point of it,
	# for the record - and for the joiner's fight, which changes with it.
	_note_steering()
	# Once for however many changes come in a frame.
	if is_host() and not _table_due:
		_table_due = true
		_send_table.call_deferred()


static func _plain_controllers(controllers) -> Dictionary:
	var steering := {}
	if controllers is Dictionary:
		for key in controllers:
			if typeof(key) == TYPE_STRING and typeof(controllers[key]) == TYPE_INT and controllers[key] > 0:
				steering[key] = controllers[key]
	return steering


## --- Choosing whom to play ---
##
## The joiner's player chooses whom of the party they play as they first come
## into the host's game, on a map or in a fight (the designer, 2026-10-30):
## CharacterChoice, put up once (_chosen). The host keeps the rest, and at
## least one of them. Until they have chosen, nobody offers to share the party
## out on their account (choosing).


## Whether player `id` is still choosing whom to play, having just joined.
func choosing(id: int) -> bool:
	if follows():
		return Coop.is_local(id) and not _chosen
	if is_host() and id >= 0 and id < Coop.players.size():
		return _choosing.has(Coop.players[id].peer)
	return false


## On the joiner, once its map or fight is up: the choice, if not made yet.
func _offer_the_choice():
	if not follows() or _chosen or (_choice != null and is_instance_valid(_choice)) or SceneTransition.is_changing():
		return
	# Into a fight under way, once it is caught up: who steers whom stands as
	# the host's does only then.
	if catching_up() or _fight_coming:
		return
	var scene := get_tree().current_scene
	if not scene is ExplorationScene and not (scene is GameScene and _fight != null and is_instance_valid(_fight)):
		return
	var mine := Coop.local_players()
	if mine.is_empty():
		return
	if not Coop.keys_of(mine[0]).is_empty():
		# Steering somebody already - chosen on the title screen's Players.
		choose_characters(Coop.keys_of(mine[0]))
		return
	_choice = CharacterChoice.new()
	_choice.chosen.connect(choose_characters)
	scene.add_child(_choice)


func _close_choice():
	if _choice != null and is_instance_valid(_choice):
		_choice.queue_free()
	_choice = null


## The joiner's player plays `keys` - asked of the host, which keeps the rest.
func choose_characters(keys: Array):
	_chosen = true
	_close_choice()
	if follows():
		_chose.rpc_id(1, keys.filter(func(key): return typeof(key) == TYPE_STRING))
	# Watching by choice is not to be offered the party to share out for it.
	if keys.is_empty():
		Coop.share_out_offered = Coop.party_shape()


@rpc("any_peer", "reliable")
func _chose(keys):
	var peer := multiplayer.get_remote_sender_id()
	if not is_host() or not _seated_peers().has(peer) or typeof(keys) != TYPE_ARRAY:
		return
	_choosing.erase(peer)
	var id := -1
	for each in Coop.players:
		if each.peer == peer:
			id = each.id
	var standing := PlayersPanel.party_now()
	var changes := {}
	for key in keys:
		if typeof(key) == TYPE_STRING and standing.has(key) and Coop.controller_of(key) != id:
			changes[key] = id
	# The host keeps somebody, while there is anybody to keep.
	var keeps := standing.filter(func(key): return not changes.has(key) and Coop.controller_of(key) != id)
	if keeps.is_empty() and not changes.is_empty():
		changes.erase(changes.keys().back())
	var theirs := standing.filter(func(key): return changes.has(key) or Coop.controller_of(key) == id)
	var names := theirs.map(func(key): return Campaign.display_name_of(key))
	say_in_game("%s plays %s.\n" % [Coop.name_of(id), " and ".join(names)] if not names.is_empty()
		else "%s watches for now.\n" % Coop.name_of(id))
	_change_steering(changes)
	if changes.is_empty():
		Coop.share_out_offered = Coop.party_shape()


## The host: Party Management up on the joiner's screen as well as here, saying
## `note` - somebody has just joined the party (ExplorationScene._manage_party).
func manage_party_there(note: String):
	if is_host():
		for peer in _seated_peers():
			_manage_party.rpc_id(peer, note)


@rpc("authority", "reliable")
func _manage_party(note):
	var scene := _map()
	if follows() and typeof(note) == TYPE_STRING and scene != null:
		scene.open_players(note.left(200), true)


## --- Asking for a change ---
##
## After that, whom each steers changes only if the other player agrees (the
## designer, 2026-10-30): a player asks for one of the other's characters, or
## offers one of their own (PlayersPanel in Party Management), and the other
## answers on their own screen (SteerRequest). The host makes the change - at
## once on a map, as soon as both fights can in a fight (_change_steering).


## This machine's player asks that `key` be steered by player `to` from now on.
func ask_for(key: String, to: int):
	if not with_another() or to < 0 or to >= Coop.players.size():
		return
	var mine := Coop.local_players()
	if mine.is_empty():
		return
	if is_host():
		var peer: int = _seated_peers()[0]
		_asked.rpc_id(peer, key, to, mine[0])
	else:
		_ask.rpc_id(1, key, to)
	say_in_game("You ask %s - %s to %s.\n" % [Coop.name_of(_other_than(mine[0])), Campaign.display_name_of(key), Coop.name_of(to)])


## The other player than `id`, of two.
func _other_than(id: int) -> int:
	for each in Coop.players:
		if each.id != id:
			return each.id
	return id


## The host: the joiner's player asks. Put to the host's player.
@rpc("any_peer", "reliable")
func _ask(key, to):
	var peer := multiplayer.get_remote_sender_id()
	if not is_host() or not _seated_peers().has(peer) or typeof(key) != TYPE_STRING or typeof(to) != TYPE_INT:
		return
	if not PlayersPanel.party_now().has(key) or to < 0 or to >= Coop.players.size():
		return
	var from := -1
	for each in Coop.players:
		if each.peer == peer:
			from = each.id
	_put_request_up(key, to, from, func(yes: bool):
		if yes:
			_change_steering({key: to})
		_answered.rpc_id(peer, key, to, yes))


## The joiner: the host's player asks. Put to this machine's player.
@rpc("authority", "reliable")
func _asked(key, to, from):
	if not follows() or typeof(key) != TYPE_STRING or typeof(to) != TYPE_INT or typeof(from) != TYPE_INT:
		return
	_put_request_up(key, to, from, func(yes: bool): _reply.rpc_id(1, key, to, yes))


## The host: the joiner's player's answer to the host's.
@rpc("any_peer", "reliable")
func _reply(key, to, yes):
	if not is_host() or not _seated_peers().has(multiplayer.get_remote_sender_id()) or typeof(key) != TYPE_STRING \
			or typeof(to) != TYPE_INT or typeof(yes) != TYPE_BOOL:
		return
	var asked := _other_than(Coop.local_players()[0]) if not Coop.local_players().is_empty() else 1
	_say_answer(key, to, asked, yes)
	if yes and PlayersPanel.party_now().has(key) and to >= 0 and to < Coop.players.size():
		_change_steering({key: to})


## The joiner: the host's player's answer to this one's.
@rpc("authority", "reliable")
func _answered(key, to, yes):
	if follows() and typeof(key) == TYPE_STRING and typeof(to) == TYPE_INT and typeof(yes) == TYPE_BOOL:
		_say_answer(key, to, 0, yes)


func _say_answer(key: String, to: int, asked: int, yes: bool):
	var later := in_a_shared_fight() and Coop.controller_of(key) != to
	if yes:
		say_in_game("[color=lightgreen]%s agrees[/color] - %s to %s%s.\n" % [Coop.name_of(asked), Campaign.display_name_of(key),
			Coop.name_of(to), ", as soon as the fight allows" if later else ""])
	else:
		say_in_game("%s would rather not - %s stays with %s.\n" % [Coop.name_of(asked), Campaign.display_name_of(key),
			Coop.name_of(Coop.controller_of(key))])


## The question up on this machine: `from` asks that `key` go to `to`.
## `answer` is called with the answer.
func _put_request_up(key: String, to: int, from: int, answer: Callable):
	_close_request()
	_request = SteerRequest.new()
	_request.key = key
	_request.to = to
	_request.from = from
	_request.answered.connect(func(yes: bool):
		_request = null
		answer.call(yes))
	get_tree().root.add_child(_request)


func _close_request():
	if _request != null and is_instance_valid(_request):
		_request.queue_free()
	_request = null


## Whether the game is under way here - a map or a fight. Before it, on the title
## screen's Players, whom each steers is simply chosen (pick_at_the_table); once
## it is, a change is asked of the other player (ask_for).
func in_the_game() -> bool:
	var scene := get_tree().current_scene
	return scene is ExplorationScene or scene is GameScene


## On the title screen's Players: `key` is player `to`'s to steer (the designer,
## 2026-11-04: "On network and LAN cannot choose character from the main menu,
## but it works on local coop"). The host makes it, and the table goes round.
func pick_at_the_table(key: String, to: int):
	if is_host():
		_change_steering({key: to})
	elif follows():
		_pick_at_the_table.rpc_id(1, key, to)


@rpc("any_peer", "reliable")
func _pick_at_the_table(key, to):
	if not is_host() or in_the_game() or not _seated_peers().has(multiplayer.get_remote_sender_id()):
		return
	if typeof(key) != TYPE_STRING or typeof(to) != TYPE_INT or to < 0 or to >= Coop.players.size():
		return
	if PlayersPanel.characters().has(key):
		_change_steering({key: to})


## The host: `changes` (key -> player) made - at once, or in a fight once both
## fights can take them (_steer_when_both_can).
func _change_steering(changes: Dictionary):
	if changes.is_empty():
		return
	if in_a_shared_fight():
		for key in changes:
			_steering_due[key] = changes[key]
		_steer_when_both_can()
		return
	for key in changes:
		if changes[key] <= 0:
			Campaign.controllers.erase(key)
		else:
			Campaign.controllers[key] = changes[key]
	Coop.players_changed.emit()


## The host, in a fight played on both: the changes agreed, made now if this is
## a moment the joiner's fight is sure to come to as well - one of the host's
## own characters' turns, standing waiting, since the joiner cannot play past
## that without the host's moves. The character whose turn it is changes hands
## only before anything has been done in it. Sent with the moves ("steer"), at
## this point of them (_note_steering).
func _steer_when_both_can():
	if _steering_due.is_empty() or not in_a_shared_fight() or not is_host():
		return
	var combat := _fight
	if combat.deployment_active or _playing_move or not combat.controller.player_turn \
			or not combat.controller.is_idle() or combat.controller.action_locked:
		return
	var current: Dictionary = combat.get_current_combatant()
	if not combat.plays_for_party(current) or not Coop.is_local(combat.player_of(current)):
		return
	var acting_key := _steering_key(combat, current)
	var made := []
	for key in _steering_due.keys():
		if key == acting_key and not _turn_fresh:
			continue
		var to: int = _steering_due[key]
		_steering_due.erase(key)
		if to <= 0:
			Campaign.controllers.erase(key)
		else:
			Campaign.controllers[key] = to
		made.append("%s is %s's now" % [Campaign.display_name_of(key), Coop.name_of(to)])
	if made.is_empty():
		return
	Coop.fight_turn(combat.player_of(current))
	Coop.players_changed.emit()
	say_in_game("%s.\n" % ", ".join(made))


## The key `comb`'s turn is steered by: theirs, or a summon's summoner's.
static func _steering_key(combat: Combat, comb: Dictionary) -> String:
	if comb.has("summoner"):
		return combat._combatant_by_id(comb.summoner).get("combatant_key", "")
	return comb.get("combatant_key", "")


## The host, in a fight: Campaign.controllers changed - written into the
## fight's record at this point of it, and sent with the moves when it is
## played on both.
func _note_steering():
	if follows() or _fight == null or not is_instance_valid(_fight) or not _fight.is_inside_tree() or _fight.combat_over:
		return
	var now := _plain_controllers(Campaign.controllers)
	if now == _steering_noted:
		return
	_steering_noted = now
	var move := [fight_turn, _fight.get_current_combatant().get("id", -1) if not _fight.combatants.is_empty() else -1, "steer", [now.duplicate()]]
	_history.append(move)
	if in_a_shared_fight():
		_fight_move.rpc(move[0], move[1], move[2], move[3])


## --- Following the host ---


## This machine plays another's game - a seated joiner - and goes where it says.
func follows() -> bool:
	return joined()


## Whether SceneTransition may change scene to `path` - never on a joiner, but
## where the host has said.
func may_change_scene(path: String) -> bool:
	if not follows() or _following:
		return true
	# Sent somewhere from a picture played here for the host: the host goes,
	# once it is closed (_picture_done).
	if _picture_asked >= 0:
		_scene_wanted = path
		return false
	told.emit("The host decides where everybody goes.")
	return false


## The host is changing scene to `path` (SceneTransition, ExplorationScene.
## reload_map): the joiner comes too, with Campaign as it stands now. Into a
## fight, the encounter gets its seed first - a copy of it, so the file's own
## encounter never carries one into a fight played alone.
func scene_changing(path: String):
	if follows():
		return
	# The dials and pieces left in this map's pictures stay with this map.
	parts_left.clear()
	var shared := is_host() and not _seated_peers().is_empty()
	if path == FIGHT_SCENE and Campaign.current_encounter != null and shared:
		var fight: EncounterDefinition = Campaign.current_encounter.duplicate()
		fight.set_meta(&"file", Campaign.fight_file(Campaign.current_encounter))
		for meta in Campaign.current_encounter.get_meta_list():
			fight.set_meta(meta, Campaign.current_encounter.get_meta(meta))
		fight.set_meta("seed", randi())
		Campaign.current_encounter = fight
	var into_a_fight := path == FIGHT_SCENE and Campaign.current_encounter != null
	_fight_start_due = {}
	if not shared and not into_a_fight:
		return
	var state := Campaign.net_state()
	# Into a fight, alone or not: how it began, for whoever joins it under way.
	if into_a_fight:
		_fight_start_due = {"state": state}
	if shared:
		_follow.rpc(path, _with_acks(state), false)


## On a joiner, whether the map coming up is one the host is already on, so its
## party and bags are the host's as they stand - not set up again as arriving
## sets them (ExplorationScene._ready). Asked once, as the map comes up.
func arrives_as_it_stands() -> bool:
	var was := _arriving_as_it_stands
	_arriving_as_it_stands = false
	return was


## Where a joiner just seated should be: on the host's map, or wherever else it
## is but the title screen - into a fight under way too, from its beginning
## (_join_fight), when this machine kept how it began.
func _welcome(peer: int):
	var scene := get_tree().current_scene
	var path := scene.scene_file_path if scene != null else ""
	if path == "" or path == Campaign.MAIN_MENU:
		return
	if scene is GameScene and scene.combat != null:
		var combat: Combat = scene.combat
		if combat.combat_over:
			_waiting.rpc_id(peer, "The host is finishing a fight. You come in once it is done.")
		elif combat != _fight or _fight_start.is_empty():
			_waiting.rpc_id(peer, "The host is in a fight. You come in once it is over.")
		else:
			var state: Dictionary = _fight_start.state.duplicate(true)
			# The encounter it began with, and the seed it rolled from, which a
			# fight begun alone never wrote on it.
			var encounter = state.get("encounter")
			if encounter is Dictionary:
				encounter["meta"] = Dictionary(encounter.get("meta", {}))
				encounter.meta["seed"] = combat.fight_seed
			_join_fight.rpc_id(peer, state, _history.duplicate(true), _answers_given.duplicate(true), fight_turn)
		return
	var state := Campaign.net_state()
	if scene is ExplorationScene:
		# Where the host's party stands now, not where it came in.
		state.return_position = scene.party_position()
		state.return_to_position = true
		if not scene.staying.is_empty() or scene.groups.size() > 1:
			state["separated"] = scene.separated_positions(true)
	_follow.rpc_id(peer, path, _with_acks(state), true)


@rpc("authority", "reliable")
func _waiting(why):
	if follows():
		told.emit(str(why))


## Go to `path` with `state` on - `as_it_stands` when the host is already
## there (arrives_as_it_stands).
@rpc("authority", "reliable")
func _follow(path, state, as_it_stands):
	if not follows() or typeof(path) != TYPE_STRING or typeof(state) != TYPE_DICTIONARY:
		return
	if not path.ends_with(".tscn") or not in_the_game_files(path):
		return
	_follow_due = {"path": path, "state": state, "as_it_stands": as_it_stands == true}
	_state_held = null
	_expect_a_fight(path == FIGHT_SCENE)
	_follow_now()


## Into a fight under way: Campaign as the fight began, everything done in it
## since (`history`, `answers`), and the turn the host's has come to - to play
## it through from its beginning until this machine's fight stands there too.
@rpc("authority", "reliable")
func _join_fight(state, history, answers, turn):
	if not follows() or typeof(state) != TYPE_DICTIONARY or typeof(history) != TYPE_ARRAY \
			or typeof(answers) != TYPE_DICTIONARY or typeof(turn) != TYPE_INT:
		return
	var moves := []
	for move in history:
		if move is Array and move.size() == 4 and typeof(move[0]) == TYPE_INT and typeof(move[1]) == TYPE_INT \
				and typeof(move[2]) == TYPE_STRING and FIGHT_MOVES.has(move[2]) and move[3] is Array and is_plain(move[3]):
			moves.append(move)
	var given := {}
	for asked in answers:
		if typeof(asked) == TYPE_INT and is_plain(answers[asked]):
			given[asked] = answers[asked]
	_follow_due = {"path": FIGHT_SCENE, "state": state, "as_it_stands": false}
	_state_held = null
	_expect_a_fight(true)
	_catch_up_due = {"moves": moves, "answers": given, "turn": turn}
	told.emit("The host is in a fight - you come into it.")
	_follow_now()


## The joiner: a fight is on its way here (`coming`), or not. What the host
## sends for it from now on is kept for it rather than dropped, until it is up
## (fight_begins) - and nothing of the last one is played any more.
func _expect_a_fight(coming: bool):
	_fight_coming = coming
	if coming:
		_moves.clear()
		_answers.clear()
		_catch_up_due = {}


func _follow_now():
	if _follow_due.is_empty() or SceneTransition.is_changing():
		return
	var due := _follow_due
	_follow_due = {}
	_close_mirror()
	# A picture played here for the host ends with the scene it was opened on -
	# the last of what it changed sent before the host's Campaign is put on.
	if _picture_asked >= 0:
		_picture_done()
		Pictures.close()
	parts_left.clear()
	_put_on_state(due.state, false)
	_arriving_as_it_stands = due.as_it_stands
	_following = true
	SceneTransition.change_scene(due.path)
	_following = false


@rpc("authority", "reliable")
func _state(state):
	if not follows() or typeof(state) != TYPE_DICTIONARY:
		return
	if SceneTransition.is_changing() or not _follow_due.is_empty():
		_state_held = state
		return
	_put_on_state(state)


## What a fight's own moves change of Campaign, on each machine as it makes them: the bags, the gold, the flags a lever or a broken
## wall sets, the spells that last. The host may be a move ahead of the fight here, a long way ahead of somebody still catching up, or a
## move behind one made here, so what it says of these is put on only where both fights stand at the same move (_in_step_with). By then
## the moves have made them the same on both, and only what something else gave on the host's side is new: a quest's reward, words said in
## the fight. No menu opened in a fight changes any of them, and none sends them (_keep_track).
const FIGHT_KEYS := ["inventories", "containers", "stacks", "gold", "flags", "evergrove"]


## The Campaign keys a state from the host leaves as this machine has them now:
## what a menu open here may change, and in a fight who steers whom, which
## changes there only with the fight's own moves - and what those moves change.
func _kept_here() -> Array:
	var kept: Array = MENU_KEYS.duplicate() if _menu_open else []
	if in_a_shared_fight() or _fight_coming:
		kept.append("controllers")
		# During combat the recorded moves spend these points on both machines.
		# A later state packet must not pay again before the replay does.
		kept.append("enfina_trial")
	if in_a_shared_fight():
		kept.append_array(FIGHT_KEYS.filter(func(key): return not kept.has(key)))
	if not _hack_costs.is_empty():
		kept.append_array(HACK_KEYS)
	return kept


## Campaign to the joiner, when it has changed since last sent - or anyway,
## once in a while. Called straight away too, when what the joiner did has just
## been taken here and it should see so at once.
func _send_state():
	if not is_host() or _seated_peers().is_empty():
		return
	var state := _with_acks(Campaign.net_state())
	var digest := hash(var_to_str(state))
	if digest == _state_digest and _state_anyway > 0.0:
		return
	_state_digest = digest
	_state_anyway = STATE_ANYWAY_SECONDS
	state["fight_at"] = _fight_stands_at()
	_state.rpc(state)


## Where the fight here stands, waiting for a player's next move: its turn and how many moves have been made in it. Empty in the middle
## of anything.
func _fight_stands_at() -> Array:
	if not in_a_fight() or _playing_move or _fight.deployment_active or _fight.cards_playing:
		return []
	var controller := _fight.controller
	if controller == null or not is_instance_valid(controller) or not controller.player_turn or not controller.is_idle() or controller.action_locked:
		return []
	return [fight_turn, _moves_made if follows() else _history.size()]


## The joiner: whether the host said `state` with its fight standing where the one here stands now.
func _in_step_with(state: Dictionary) -> bool:
	var there = state.get("fight_at")
	return there is Array and not there.is_empty() and there == _fight_stands_at()


## `state` with the last change taken from each machine (`acked`, by peer), so
## the joiner knows which of its own the host has.
func _with_acks(state: Dictionary) -> Dictionary:
	state["acked"] = _changes_taken.duplicate()
	return state


## --- Fights, replayed ---


## A fight has come up here (Combat._ready).
func fight_begins(combat: Combat):
	_fight = combat
	fight_turn = 0
	# What the host has sent for this fight since it was on its way is kept.
	if not _fight_coming:
		_moves.clear()
		_answers.clear()
	_fight_coming = false
	_playing_move = false
	_replaying = false
	_questions = 0
	_checks_here.clear()
	_checks_there.clear()
	parted.clear()
	checked_turns = 0
	_turn_fresh = true
	_steering_noted = _plain_controllers(Campaign.controllers)
	_moves_made = 0
	# What a menu still open here has changed goes now: from here on the bags are the fight's.
	send_menu_changes()
	for key in FIGHT_KEYS:
		_change_base.erase(key)
	_history.clear()
	_answers_given.clear()
	_known_answers.clear()
	_fight_start = _fight_start_due if not follows() else {}
	_fight_start_due = {}
	combat.turn_advanced.connect(_on_turn_advanced)
	if follows() and not _catch_up_due.is_empty():
		# Joined under way: everything done in it so far, ahead of what has
		# come since, played through fast until this fight stands where the
		# host's does (catching_up).
		_moves = _catch_up_due.moves + _moves
		_history_left = _catch_up_due.moves.size()
		_known_answers = _catch_up_due.answers
		_catch_up_turn = _catch_up_due.turn
		_catch_up_due = {}
		_begin_catching_up()


## Whether a fight here is being played on the other machine too.
func in_a_shared_fight() -> bool:
	return with_another() and _fight != null and is_instance_valid(_fight) and _fight.is_inside_tree() and not _fight.combat_over


## Whether this machine places the party before a fight - the host does; on the
## joiner only the host's placing, played here, does (Combat.finish_deployment).
func may_deploy() -> bool:
	return not in_a_shared_fight() or not follows() or _replaying


## A move made here in `combat`, for the other machine to make too: `kind` (one
## of FIGHT_MOVES) with `args` - plain data. Nothing while playing the other's.
## Kept in the fight's record whether or not anybody else is playing it.
func fight_move(combat: Combat, kind: String, args: Array):
	if _replaying or combat != _fight:
		return
	if kind == "deployed":
		var places := {}
		for comb in combat.combatants:
			if comb.get("side", 1) == 0 and not comb.has("object"):
				places[comb.get("id", -1)] = comb.position
		args = [places]
	else:
		_turn_fresh = false
	var move := [fight_turn, combat.get_current_combatant().get("id", -1), kind, args]
	if follows():
		_moves_made += 1
	else:
		_history.append(move)
	if in_a_shared_fight():
		_fight_move.rpc(move[0], move[1], move[2], move[3])


@rpc("any_peer", "reliable")
func _fight_move(turn, comb_id, kind, args):
	if typeof(turn) != TYPE_INT or typeof(comb_id) != TYPE_INT or typeof(kind) != TYPE_STRING or typeof(args) != TYPE_ARRAY:
		return
	if not FIGHT_MOVES.has(kind) or not is_plain(args):
		return
	var sender := multiplayer.get_remote_sender_id()
	if follows():
		# The host's every move is taken - kept, too, while the fight is still
		# on its way here.
		if sender != 1 or not (in_a_shared_fight() or _fight_coming):
			return
	else:
		# Only from the machine of whoever steers the one moving - the party's
		# placing and who steers whom never from the joiner.
		if not in_a_shared_fight() or kind == "deployed" or kind == "steer":
			return
		var comb: Dictionary = _fight._combatant_by_id(comb_id)
		var id := _fight.player_of(comb) if not comb.is_empty() else -1
		if id < 0 or id >= Coop.players.size() or Coop.players[id].peer != sender:
			return
	_moves.append([turn, comb_id, kind, args])


## The other machine's moves, each once this fight has come to its turn and
## stands waiting for the one moving.
func _play_moves():
	if _playing_move or _moves.is_empty() or _fight_coming or not in_a_shared_fight():
		return
	var move: Array = _moves[0]
	var combat := _fight
	# Title cards still up on this machine: what follows them waits.
	if combat.cards_playing:
		return
	if move[2] == "deployed":
		if not combat.deployment_active:
			return
	elif move[2] == "steer":
		# Who steers whom changes at that point of the fight: once that turn is
		# here and standing waiting - or straight away in a turn the AI plays,
		# or one this fight has already gone past (a change written down as a
		# player went, in the middle of anything).
		if move[0] > fight_turn or combat.deployment_active:
			return
		if move[0] == fight_turn and combat.controller.player_turn and (not combat.controller.is_idle() or combat.controller.action_locked):
			return
	elif move[2] == "let_go" and move[3].size() == 3 and move[3][2] == true:
		# A tether let go as a turn began, with nobody else playing then (Combat "Letting go of a
		# tether"): played through by whoever joined later, as that turn begins.
		if move[0] > fight_turn or combat.deployment_active:
			return
	else:
		if move[0] != fight_turn or combat.deployment_active:
			return
		var comb: Dictionary = combat.get_current_combatant()
		if comb.get("id", -1) != move[1] or not combat.controller.player_turn \
				or not combat.controller.is_idle() or combat.controller.action_locked:
			return
	_moves.pop_front()
	if _history_left > 0:
		_history_left -= 1
	# The joiner's moves are part of the fight's record as the host plays them.
	if is_host():
		_history.append(move)
	else:
		_moves_made += 1
	_playing_move = true
	_replaying = true
	await _make(combat, move[2], move[3])
	_replaying = false
	_playing_move = false


func _make(combat: Combat, kind: String, args: Array):
	var controller := combat.controller
	var comb: Dictionary = combat.get_current_combatant()
	match kind:
		"walk":
			if args.size() == 1 and args[0] is Array:
				controller.walk_along(args[0])
		"skill":
			if args.size() == 6 and typeof(args[0]) == TYPE_STRING and SkillDatabase.skills.has(args[0]) \
					and typeof(args[1]) == TYPE_VECTOR2I and typeof(args[2]) == TYPE_BOOL \
					and typeof(args[3]) == TYPE_VECTOR2I and typeof(args[4]) == TYPE_INT and typeof(args[5]) == TYPE_INT:
				combat.aim_choice = args[4]
				comb["amplify"] = clampi(args[5], 0, 2)
				await combat.use_skill(args[0], comb, args[1], true, args[2], args[3])
		"technique":
			if combat.trial != null and args.size() == 4 and args[0] is String and args[1] is int and args[2] is Vector2i and args[3] is int:
				await combat.trial.perform(args[0], args[1], args[2], args[3])
		"end_turn":
			await combat.advance_turn()
		"undo":
			controller.undo_move()
		"let_go":
			if args.size() == 3 and typeof(args[0]) == TYPE_INT and typeof(args[1]) == TYPE_INT:
				combat.let_go_now(args[0], args[1])
		"prone":
			if args.size() == 1 and typeof(args[0]) == TYPE_BOOL:
				controller.change_stance(args[0])
		"land":
			if args.size() == 1 and typeof(args[0]) == TYPE_BOOL:
				controller.change_flight(args[0])
		"prepare_wind":
			if args.size() == 3 and args[0] is Vector2i and args[1] is Vector2i and args[2] is int:
				await combat.prepare_wind(comb,args[0],args[1],args[2])
		"unready":
			if args.size() == 1 and args[0] == comb.get("id"):
				combat.cancel_wind(comb)
		"ready":
			if args.size() == 6 and typeof(args[0]) == TYPE_INT and typeof(args[1]) == TYPE_STRING \
					and typeof(args[2]) == TYPE_INT and typeof(args[3]) == TYPE_VECTOR2I and typeof(args[4]) == TYPE_INT \
					and typeof(args[5]) == TYPE_INT:
				combat.ready_action(combat._combatant_by_id(args[0]), args[1], args[2], args[3], args[4],
					combat._combatant_by_id(args[5]))
		"deployed":
			if args.size() == 1 and args[0] is Dictionary:
				for comb_id in args[0]:
					var placed: Dictionary = combat._combatant_by_id(int(comb_id))
					if not placed.is_empty() and placed.get("side", 1) == 0 and typeof(args[0][comb_id]) == TYPE_VECTOR2I:
						controller._set_deployed_position(placed, args[0][comb_id])
				controller.update_points_weight()
				combat.finish_deployment()
		"steer":
			if args.size() == 1 and args[0] is Dictionary:
				Campaign.controllers = _plain_controllers(args[0])
				_steering_noted = Campaign.controllers.duplicate()
				Coop.fight_turn(combat.player_of(comb) if controller.player_turn else Coop.ANYONE)
				Coop.players_changed.emit()


## --- Letting go of a tether ---
##
## Combat "Letting go of a tether" and StealthWatch "Tethers, out of a fight". `what` says which: ["fight",
## holder's id, tether's id] or ["map", key]. Whoever plays it is asked on their own machine, and what
## they agree to goes from there. Once agreed, both fights know it is due, and whichever machine the
## fight next stands waiting on makes it a move.


## Time seen going by on the host (Campaign.watch_time_pass): on the joiner too.
func time_passes(minutes: int, seconds: float):
	if is_host() and with_another():
		_time_passes.rpc(minutes, seconds)


@rpc("authority", "reliable")
func _time_passes(minutes, seconds):
	if follows() and typeof(minutes) == TYPE_INT and typeof(seconds) == TYPE_FLOAT and minutes > 0 and seconds > 0.0 and seconds <= 60.0:
		Campaign.play_time_passing(minutes, seconds)


## The party has shrunk on the host's map, or stopped being: on the joiner's too, whose own feet need to know (ExplorationScene.shrink_party).
func shrink_there(seconds: float):
	if is_host() and with_another():
		_shrink_there.rpc(seconds)


@rpc("authority", "reliable")
func _shrink_there(seconds):
	if not follows() or typeof(seconds) != TYPE_FLOAT or seconds < 0.0 or seconds > 3600.0:
		return
	var scene = get_tree().current_scene
	if scene != null and scene.has_method("shrink_party"):
		scene.shrink_party(seconds)


## A line in a bubble from a conversation, which only the host runs (Campaign.say_bubble): shown on the joiner's screen too.
func bubble_there(key: String, line: String):
	if is_host() and with_another():
		_bubble_there.rpc(key, line)


@rpc("authority", "reliable")
func _bubble_there(key, line):
	if not follows() or typeof(key) != TYPE_STRING or typeof(line) != TYPE_STRING or line.length() > 400:
		return
	Campaign.say_bubble(key, line)


## Whether a move of the other machine's is being played here just now.
func playing_a_move() -> bool:
	return _playing_move


## The other machine's fight: this tether is to go as soon as it can.
func let_go_due(holder_id: int, tether_id: int):
	if in_a_shared_fight() and not _replaying:
		_let_go_told.rpc(holder_id, tether_id)


@rpc("any_peer", "reliable")
func _let_go_told(holder_id, tether_id):
	if typeof(holder_id) != TYPE_INT or typeof(tether_id) != TYPE_INT or not in_a_shared_fight():
		return
	var holder: Dictionary = _fight._combatant_by_id(holder_id)
	if holder.is_empty() or holder.get("side", 1) != 0:
		return
	# Only from the machine of whoever plays them - or anybody, for one the AI plays.
	if _fight.plays_for_party(holder):
		var id: int = _fight.player_of(holder)
		if id < 0 or id >= Coop.players.size() or (Coop.players[id].peer != multiplayer.get_remote_sender_id() and not (follows() and multiplayer.get_remote_sender_id() == 1)):
			return
	_fight.note_let_go(holder_id, tether_id)


## This machine's player `asker` asks player `asked`, on the other machine, to end what `what` says.
func ask_to_let_go(what: Array, holder_name: String, spell: String, asker: int, asked: int):
	if not with_another():
		return
	var to: int = 1 if follows() else Coop.player(asked).peer
	_tether_asked.rpc_id(to, what, holder_name, spell, asker)


@rpc("any_peer", "reliable")
func _tether_asked(what, holder_name, spell, asker):
	if typeof(what) != TYPE_ARRAY or not is_plain(what) or what.is_empty() or typeof(holder_name) != TYPE_STRING \
			or typeof(spell) != TYPE_STRING or typeof(asker) != TYPE_INT or asker < 0 or asker >= Coop.players.size():
		return
	var sender := multiplayer.get_remote_sender_id()
	if (is_host() and not _seated_peers().has(sender)) or (follows() and sender != 1) or Coop.local_players().is_empty():
		return
	var request := TetherRequest.new()
	request.asker = asker
	request.asked = Coop.local_players()[0]
	request.holder_name = holder_name.left(60)
	request.spell_name = spell.left(60)
	var asked: int = request.asked
	request.answered.connect(func(yes: bool):
		if yes:
			_agreed_to_let_go(what)
		_tether_answered.rpc_id(sender, spell, asked, yes))
	get_tree().root.add_child(request)


## What this machine's player has agreed to end.
func _agreed_to_let_go(what: Array):
	if what[0] == "fight" and what.size() == 3 and typeof(what[1]) == TYPE_INT and typeof(what[2]) == TYPE_INT:
		if in_a_shared_fight():
			_fight.let_go_of_tether(what[1], what[2])
	elif what[0] == "map" and what.size() == 2 and typeof(what[1]) == TYPE_STRING:
		var scene := _map()
		if scene == null:
			return
		if follows():
			do_on_host("let_go", [what[1]])
		elif scene.stealth != null and is_instance_valid(scene.stealth):
			scene.stealth.let_go_outside(what[1])


@rpc("any_peer", "reliable")
func _tether_answered(spell, asked, yes):
	if typeof(spell) != TYPE_STRING or typeof(asked) != TYPE_INT or typeof(yes) != TYPE_BOOL:
		return
	var sender := multiplayer.get_remote_sender_id()
	if (is_host() and not _seated_peers().has(sender)) or (follows() and sender != 1):
		return
	say_in_game(("[color=lightgreen]%s agrees[/color] to end %s.\n" if yes else "%s keeps %s up.\n") % [Coop.name_of(asked), spell.left(60)])


## What `who` decides - `deciding` called on their machine (a question put
## up, a quick time played, a hack) and its answer sent, so that on the other
## machine the same call waits for that answer instead. Outside a fight played
## on both machines, simply `deciding` called.
##
## Until it is answered, here or there, what it was asked in the middle of is not over, and whoever has the board begins nothing
## else: no other move, no walk, no end to the turn (_hold_the_board).
func decided(who: int, deciding: Callable):
	if not in_a_fight():
		return await deciding.call()
	_questions += 1
	var asked := _questions
	# Played through again, catching up: answered as it was the first time.
	if _known_answers.has(asked):
		var known = _known_answers[asked]
		_known_answers.erase(asked)
		return known
	if who < 0 or who >= Coop.players.size():
		who = 0
	var held := _hold_the_board()
	var answer = null
	if not in_a_shared_fight() or Coop.is_local(who):
		answer = await deciding.call()
		if in_a_shared_fight():
			_answer.rpc(asked, answer)
	else:
		while not _answers.has(asked):
			if not in_a_shared_fight():
				answer = await deciding.call()
				break
			await get_tree().process_frame
		if _answers.has(asked):
			answer = _answers[asked]
			_answers.erase(asked)
	_give_back_the_board(held)
	if not follows() and is_plain(answer):
		_answers_given[asked] = answer
	return answer


## The controller of the fight being played, locked as while a move's animation plays - or null, when it was locked already or is no
## player's to use just now.
func _hold_the_board() -> CController:
	var controller: CController = _fight.controller
	if controller == null or not is_instance_valid(controller) or controller.action_locked or not controller.player_turn:
		return null
	controller.action_locked = true
	if _fight.game_ui != null:
		_fight.game_ui.lock_action_buttons()
	return controller


func _give_back_the_board(held):
	if held == null or not is_instance_valid(held):
		return
	held.action_locked = false
	if in_a_fight() and _fight.game_ui != null:
		_fight.game_ui.refresh_action_buttons()


## Whether a fight is being played here now.
func in_a_fight() -> bool:
	return _fight != null and is_instance_valid(_fight) and _fight.is_inside_tree() and not _fight.combat_over


@rpc("any_peer", "reliable")
func _answer(asked, answer):
	if typeof(asked) != TYPE_INT or not is_plain(answer):
		return
	var sender := multiplayer.get_remote_sender_id()
	if (is_host() and not _seated_peers().has(sender)) or (follows() and sender != 1):
		return
	if (in_a_shared_fight() or (_fight_coming and sender == 1)):
		_answers[asked] = answer


func _on_turn_advanced(_comb: Dictionary):
	fight_turn += 1
	_turn_fresh = true
	if not in_a_fight():
		return
	if not follows():
		# Kept alone too, for a joiner who comes in later to be checked against.
		_checks_here[fight_turn] = hash(_fight.fight_state())
		_check(fight_turn)
	elif in_a_shared_fight():
		_fight_check.rpc_id(1, fight_turn, hash(_fight.fight_state()))


@rpc("any_peer", "reliable")
func _fight_check(turn, digest):
	if is_host() and typeof(turn) == TYPE_INT and typeof(digest) == TYPE_INT and _seated_peers().has(multiplayer.get_remote_sender_id()):
		_checks_there[turn] = digest
		_check(turn)


## The host: the two fights as each was when `turn` began. Told apart, the
## joiner's is put right from this one, and it is written down.
func _check(turn: int):
	if not _checks_here.has(turn) or not _checks_there.has(turn):
		return
	var same: bool = _checks_here[turn] == _checks_there[turn]
	_checks_here.erase(turn)
	_checks_there.erase(turn)
	if same:
		checked_turns += 1
		return
	parted.append(turn)
	push_warning("Net: the two fights told apart at turn %d - something rolled outside Combat.rng. The joiner's is put right from the host's." % turn)
	# Far behind - a joiner playing the fight through - this fight's numbers
	# now are not the fight as it was then.
	if turn < fight_turn - 1:
		return
	_put_right.rpc(turn, numbers_of(_fight), _fight_stands_at())


@rpc("authority", "reliable")
func _put_right(turn, numbers, stands_at):
	if not follows() or not in_a_shared_fight() or typeof(numbers) != TYPE_DICTIONARY or not is_plain(numbers):
		return
	push_warning("Net: this fight parted from the host's at turn %d; put right from it." % turn)
	put_right_by(_fight, numbers, stands_at is Array and not stands_at.is_empty() and stands_at == _fight_stands_at())


## Everybody in `combat` in numbers, by id: health, tile, up or down, the castings left at each gate, what they have spent until a rest
## (Combat.SPENT_UNTIL_REST) and how much is left of their tether, below 0 with none.
static func numbers_of(combat: Combat) -> Dictionary:
	var numbers := {}
	for comb in combat.combatants:
		var spent := {}
		for key in Combat.SPENT_UNTIL_REST:
			if comb.has(key):
				spent[key] = comb[key]
		numbers[comb.get("id", -1)] = [comb.get("hp", 0), comb.get("position", Vector2i.ZERO), comb.get("alive", false),
			comb.get("spell_slots", []), spent, float(comb.tether.bar) if Combat.holds_tether(comb) else -1.0]
	return numbers


## `combat` put right by those of another machine (numbers_of). What is spent only `in_step`, both fights standing at the same move:
## a casting the other has made and this one has still to be told of would be paid twice.
static func put_right_by(combat: Combat, numbers: Dictionary, in_step: bool):
	for comb_id in numbers:
		var comb: Dictionary = combat._combatant_by_id(int(comb_id))
		var said = numbers[comb_id]
		if comb.is_empty() or not said is Array or said.size() < 6 or typeof(said[1]) != TYPE_VECTOR2I or not said[3] is Array or not said[4] is Dictionary:
			continue
		comb.hp = int(said[0])
		comb.alive = bool(said[2])
		if comb.position != said[1]:
			var was: Vector2i = comb.position
			comb.position = said[1]
			var sprite = comb.get("sprite")
			if sprite != null and is_instance_valid(sprite):
				sprite.position = combat.controller.tile_map.map_to_local(said[1])
			combat.controller.reposition_combatant(was, said[1])
		if not in_step:
			continue
		if comb.has("spell_slots"):
			comb.spell_slots = said[3].duplicate()
		for key in Combat.SPENT_UNTIL_REST:
			if said[4].has(key):
				comb[key] = said[4][key].duplicate() if said[4][key] is Array or said[4][key] is Dictionary else said[4][key]
			else:
				comb.erase(key)
		if Combat.holds_tether(comb):
			if float(said[5]) > 0.0:
				comb.tether.bar = float(said[5])
			else:
				combat.snap_tether(comb, "worn through")
	combat.update_combatants.emit(combat.combatants)


## --- Played afar ---
##
## A hack or a quick time outside a fight is played by whoever it is for, on
## their own screen: on the host, one set going by the joiner's player - their
## press done here - or a magic trap they must answer, or a conversation they
## began, is sent to the joiner to play (Hacking.run asks hack_afar, the rest
## quick_time_by), and what it comes to is waited for and settled here. A hack
## played for the host spends its gates and strain on the joiner as it goes,
## kept from the host's Campaign meanwhile, and says what it spent
## (hack_cost), which the host spends too. In a fight both go through decided.

## How many have been sent to be played afar, and their answers by number.
var _afar_asked := 0
var _afar_answers := {}
## The joiner, playing a hack for the host: what it has cost - {} otherwise.
var _hack_costs := {}
## The keys a hack played for the host may change, kept here while it plays.
const HACK_KEYS := ["gates_spent_outside", "party_state"]


## On the host: whether `player` plays on the other machine, so that what is
## theirs to play is played there.
func plays_afar(player: int) -> bool:
	return is_host() and with_another() and player >= 0 and player < Coop.players.size() and not Coop.is_local(player)


## Who began the conversation on the host's balloon now - the first player
## when there is none.
func conversation_starter() -> int:
	return _starter if is_host() and _balloon != null and is_instance_valid(_balloon) and _starter >= 0 else 0


## The host: `hack` (known by `id`) played by `player` on their machine, as
## `key` - and how it went, its costs spent here.
func hack_afar(player: int, hack: HackDefinition, id: String, key: String) -> Dictionary:
	_afar_asked += 1
	var asked := _afar_asked
	_hack_here.rpc_id(Coop.player(player).peer, asked, resource_to_data(hack), id, key)
	var answer = await _wait_from_afar(asked)
	if not answer is Array or answer.size() != 2 or not answer[0] is Dictionary or not answer[1] is Dictionary:
		return {"result": "walked_away"}
	var costs: Dictionary = answer[1]
	for gate in costs.get("gates", []):
		if typeof(gate) == TYPE_INT:
			Campaign.spend_gate_outside(key, gate)
	if int(costs.get("strain", 0)) > 0:
		Campaign.strain(key, int(costs.strain))
	var watch = Campaign.stealth_watch
	if float(costs.get("alert", 0.0)) > 0.0 and watch != null and is_instance_valid(watch):
		watch.raise_alert(clampf(float(costs.alert), 0.0, 1.0))
	var outcome: Dictionary = answer[0]
	var result := str(outcome.get("result", "walked_away"))
	if not result in ["success", "failed", "walked_away", "locked", "nobody", "busy"]:
		result = "walked_away"
	return {"result": result, "set_off": bool(outcome.get("set_off", false)), "locked_out": bool(outcome.get("locked_out", false))}


## `definition` played by `player`: here, or over a network on their machine -
## and whether it was done in time. `focus` is who it is about, in the world, for
## its wind-up here (QuickTime.run); played there, it winds up about the middle.
func quick_time_by(player: int, definition: QuickTimeDefinition, focus: Array = []) -> bool:
	if not plays_afar(player):
		return await QuickTime.run(definition, focus)
	_afar_asked += 1
	var asked := _afar_asked
	_quick_time_here.rpc_id(Coop.player(player).peer, asked, resource_to_data(definition))
	return await _wait_from_afar(asked) == true


func _wait_from_afar(asked: int):
	while not _afar_answers.has(asked):
		if not with_another():
			return null
		await get_tree().process_frame
	var answer = _afar_answers[asked]
	_afar_answers.erase(asked)
	return answer


## The joiner: a hack to play for the host, as `key`.
@rpc("authority", "reliable")
func _hack_here(asked, data, id, key):
	if not follows() or typeof(asked) != TYPE_INT or typeof(id) != TYPE_STRING or typeof(key) != TYPE_STRING:
		return
	var hack := data_to_resource(data) as HackDefinition
	var answer := [{"result": "busy"}, {}]
	if hack != null and not Hacking.running():
		_hack_costs = {"gates": [], "strain": 0, "alert": 0.0}
		var outcome: Dictionary = await Hacking.run(hack, id, null, {}, key)
		answer = [outcome, _hack_costs]
		_hack_costs = {}
	_from_afar.rpc_id(1, asked, answer)


## The joiner, playing a hack for the host: `what` it has cost - a gate, so much
## strain, so much alert.
func hack_cost(what: String, amount):
	if _hack_costs.is_empty():
		return
	match what:
		"gates":
			_hack_costs.gates.append(int(amount))
		"strain":
			_hack_costs.strain += int(amount)
		"alert":
			_hack_costs.alert += float(amount)


## The joiner: a quick time to play for the host.
@rpc("authority", "reliable")
func _quick_time_here(asked, data):
	if not follows() or typeof(asked) != TYPE_INT:
		return
	var definition := data_to_resource(data) as QuickTimeDefinition
	var done := false
	if definition != null and not QuickTime.running():
		done = await QuickTime.run(definition)
	_from_afar.rpc_id(1, asked, done)


@rpc("any_peer", "reliable")
func _from_afar(asked, answer):
	if is_host() and typeof(asked) == TYPE_INT and asked <= _afar_asked and _seated_peers().has(multiplayer.get_remote_sender_id()) \
			and is_plain(answer):
		_afar_answers[asked] = answer


## The host: the familiar asked for by `asker`, of its caster's player on the
## other machine - put to them there.
func ask_for_the_familiar(asker: int, asked: int):
	if plays_afar(asked):
		_familiar_asked.rpc_id(Coop.player(asked).peer, asker)


@rpc("authority", "reliable")
func _familiar_asked(asker):
	var scene := _map()
	if not follows() or typeof(asker) != TYPE_INT or scene == null or scene.familiar_keeper == null \
			or scene.familiar_keeper.familiar == null or Coop.local_players().is_empty():
		return
	var request := FamiliarRequest.new()
	request.keeper = scene.familiar_keeper
	request.asker = asker
	request.asked = Coop.local_players()[0]
	request.answered.connect(func(yes: bool): _familiar_answer.rpc_id(1, asker, yes))
	var layer := CanvasLayer.new()
	layer.name = "FamiliarRequest"
	layer.layer = 60
	layer.process_mode = Node.PROCESS_MODE_ALWAYS
	scene.add_child(layer)
	layer.add_child(request)
	request.tree_exited.connect(layer.queue_free)


@rpc("any_peer", "reliable")
func _familiar_answer(asker, yes):
	var scene := _map()
	if not is_host() or typeof(asker) != TYPE_INT or typeof(yes) != TYPE_BOOL or scene == null or scene.familiar_keeper == null:
		return
	var keeper: FamiliarKeeper = scene.familiar_keeper
	# Only from the machine of whoever steers its caster.
	if not _sent_by_whoever_plays(keeper.caster_player()):
		return
	keeper._on_answered(yes, asker)


## --- Pictures and stores ---
##
## A point-and-click picture is both players' to search (the designer,
## 2026-10-31): each looks on their own screen, and what either finds, takes,
## turns or solves in it is the other's too, as it happens. One opened for the
## player on the other machine - their press at a PictureInteractable
## (`player_now`) - is played there (picture_there -> _picture_here) and waited
## for, as one here would be. One a conversation opens is both players': played
## on both, and the player who began the conversation leads - their closing it
## closes the other's (_close_picture), and the conversation goes on. What a
## picture played on the joiner changes goes to the host as it is made
## (_send_changes, "What the joiner changes"); where a hotspot in it sent the
## party goes as it closes (_picture_done -> _picture_changes, which takes the
## host there). Over a network a picture stands only its own machine's party,
## as a menu does (Pictures holds MenuPause). How the two see each other in one
## is "Looking together".
##
## A store is each player's own, on their own screen, and both may have the same
## one open at once (the designer, 2026-10-31). The purse is the party's one
## purse, so every deal is the host's to make - the joiner's are sent
## (store_deal -> _store_deal) - and both stores are drawn again as it is made
## (campaign_changed). Two buying the last of the gold at once: the first
## buys, and the second is told there is not enough.

## The joiner: the number of the picture being played here for the host, or -1.
var _picture_asked := -1
## The joiner: the scene something in that picture sent the party to, or "".
var _scene_wanted := ""
## The host: the pictures being played on the other machine, by number -
## {peer, shared (a conversation's, played here too), lead_afar (the player
## there leads it)}.
var _pictures_out := {}
## The joiner: how long until what the picture here has changed goes anyway.
var _picture_clock := 0.0


## On the host: the player what is happening now is for - whoever began the
## conversation on the host's balloon, or else whoever's press is being handled.
func player_now() -> int:
	if is_host() and _balloon != null and is_instance_valid(_balloon) and _starter >= 0:
		return _starter
	return Coop.acting


## On the host, as Pictures.open opens `picture` (a path, or a scene) - `first`
## when no picture is open here: whether it is played on the other machine -
## for the player there alone (their press, whatever is open here), or for both
## (a conversation's, opened first) - and if so, sent there. The number it goes
## by, or -1 when it is this machine's alone.
func picture_there(picture, first: bool) -> int:
	var path: String = picture if picture is String else (picture.resource_path if picture is PackedScene else "")
	if not is_host() or not with_another() or not path.begins_with("res://"):
		return -1
	var lead_afar := plays_afar(player_now())
	var shared := first and _balloon != null and is_instance_valid(_balloon)
	if not lead_afar and not shared:
		return -1
	var peer: int = Coop.player(player_now()).peer if lead_afar else _seated_peers()[0]
	_afar_asked += 1
	var asked := _afar_asked
	_pictures_out[asked] = {"peer": peer, "shared": shared, "lead_afar": lead_afar}
	_picture_here.rpc_id(peer, asked, path)
	return asked


## The host: whether the picture sent as `asked` is played here too - a
## conversation's, both players'.
func picture_shared(asked: int) -> bool:
	return _pictures_out.get(asked, {}).get("shared", false)


## The host: whether the player on the other machine leads the picture sent as
## `asked` - it is theirs, or their conversation's.
func picture_led_afar(asked: int) -> bool:
	return _pictures_out.get(asked, {}).get("lead_afar", false)


## The host: until the picture sent as `asked` is closed on the other machine -
## and where a hotspot in it sent the party, gone to.
func picture_closed_there(asked: int):
	var answer = await _wait_from_afar(asked)
	_pictures_out.erase(asked)
	if answer is Dictionary:
		_picture_changes(answer)


## The host: the player who began the conversation here has closed its picture,
## so the copy on the other machine (sent as `asked`) is closed too.
func close_picture_there(asked: int):
	var peer: int = _pictures_out.get(asked, {}).get("peer", 0)
	if peer > 1:
		_close_picture.rpc_id(peer, asked)
	await picture_closed_there(asked)


## The joiner: a picture to play for the host.
@rpc("authority", "reliable")
func _picture_here(asked, path):
	if not follows() or typeof(asked) != TYPE_INT or typeof(path) != TYPE_STRING:
		return
	if _picture_asked >= 0 or Pictures.is_open() or not in_the_game_files(path):
		_from_afar.rpc_id(1, asked, {})
		return
	_picture_asked = asked
	_scene_wanted = ""
	_picture_clock = STATE_SECONDS
	if _change_base.is_empty():
		_keep_track()
	await Pictures.open(path)
	# Whatever closing it set going - a hotspot sending the party off - has
	# asked for its scene by the next frame.
	await get_tree().process_frame
	_picture_done()


## The joiner: the picture played here as `asked` is closed on the host - by
## the player who began its conversation there.
@rpc("authority", "reliable")
func _close_picture(asked):
	if follows() and typeof(asked) == TYPE_INT and asked == _picture_asked and Pictures.is_open():
		Pictures.close()


## The joiner: what the picture played here has changed since it last went,
## sent anyway now and then - every click sends it at once (picture_progressed).
func _send_picture_changes(delta: float):
	if _picture_asked < 0:
		if not _menu_open and _changes_out.is_empty():
			_change_base = {}
		return
	_picture_clock -= delta
	if _picture_clock <= 0.0:
		_picture_clock = STATE_SECONDS
		_send_changes(_picture_keys())


## A picture here did something - a click, an item used, two put together, a
## puzzle solved: on the joiner what it changed goes to the host at once, and
## on the host its state to the joiner.
func picture_progressed():
	if _picture_asked >= 0:
		_send_changes(_picture_keys())
	else:
		send_now()


## On the host: Campaign to the joiner now, rather than at the next look - after
## something done here the other player should see at once (a store's deal).
func send_now():
	if is_host():
		_send_state()


## What a picture played on the joiner may change: everything saved but who
## steers whom - and but what a menu open here keeps for itself meanwhile.
func _picture_keys() -> Array:
	var kept := _kept_here()
	return Campaign.SAVED.filter(func(key): return key not in ["controllers","evergrove"] and not kept.has(key))


## The joiner: the picture played here for the host is over - the last of what
## it changed, and where it sent the party, to the host.
func _picture_done():
	if _picture_asked < 0:
		return
	var asked := _picture_asked
	_picture_asked = -1
	_send_changes(_picture_keys())
	var answer := {}
	if _scene_wanted != "":
		answer = {"scene": _scene_wanted, "map": Campaign.current_map, "entry": Campaign.target_entry}
		_scene_wanted = ""
	_from_afar.rpc_id(1, asked, answer if is_plain(answer) else {})


## The host: the map a hotspot in a picture played on the other machine sent the
## party to - gone to, and any picture still open here closed first, since the
## party has left what it was of.
func _picture_changes(answer: Dictionary):
	var scene = answer.get("scene")
	var map = answer.get("map")
	if scene is String and scene == Campaign.EXPLORATION_SCENE and map is String and in_the_game_files(map):
		if Pictures.is_open():
			Pictures.close()
		Campaign.travel_to_map(map, str(answer.get("entry", "")))
		SceneTransition.change_scene(scene)


## The host: `store` asked for `player`, who plays on the other machine - opened
## there.
func store_afar(player: int, store: String):
	_store_here.rpc_id(Coop.player(player).peer, store)


@rpc("authority", "reliable")
func _store_here(store):
	if follows() and typeof(store) == TYPE_STRING and _map() != null:
		Campaign.open_store(store)


## The host: the notices of the board `board`, used by `player`, who plays on the other machine - up there (WorkBoard).
func board_afar(player: int, board: String, title: String):
	_board_here.rpc_id(Coop.player(player).peer, board, title)


@rpc("authority", "reliable")
func _board_here(board, title):
	if follows() and typeof(board) == TYPE_STRING and typeof(title) == TYPE_STRING and _map() != null:
		WorkBoardPanel.open_over(_map(), board, title.left(80))


## The host: what came of chapter `which`, up on the joiner's screen as well as here (Campaign.show_account).
func account_there(which: int):
	if is_host():
		_send_state()
		for peer in _seated_peers():
			_account_here.rpc_id(peer, which)


@rpc("authority", "reliable")
func _account_here(which):
	if follows() and typeof(which) == TYPE_INT:
		ChapterAccount.show_over(get_tree(), which)


## The joiner: a deal in a store open here (StoreScreen) - "buy" `key`, or
## "sell" one `key` out of `owner`'s bag ("" for the gear stash) - made on the
## host for this machine's player, out of the party's one purse.
func store_deal(store: String, deal: String, owner: String, key: String):
	var mine := Coop.local_players()
	if follows() and not mine.is_empty():
		_store_deal.rpc_id(1, mine[0], store, deal, owner, key)


@rpc("any_peer", "reliable")
func _store_deal(id, store, deal, owner, key):
	if not is_host() or typeof(id) != TYPE_INT or typeof(store) != TYPE_STRING or typeof(deal) != TYPE_STRING \
			or typeof(owner) != TYPE_STRING or typeof(key) != TYPE_STRING or not _sent_by_whoever_plays(id):
		return
	var definition := StoreDefinition.named(store)
	if definition == null or not deal in ["buy", "sell"]:
		return
	# As their player: what they buy goes into their own characters' bags first.
	var before := Coop.acting
	Coop.acting = id
	var refusal := ""
	if deal == "buy":
		refusal = Campaign.buy(definition, key)
	elif not (Campaign.sell_gear(definition, key) if owner == "" else Campaign.sell_item(definition, owner, key)):
		refusal = "They have none of it left to sell."
	Coop.acting = before
	_send_state()
	campaign_changed.emit()
	if refusal != "":
		_store_refused.rpc_id(multiplayer.get_remote_sender_id(), refusal)


## The joiner: a deal it asked for did not go - the other player had just spent
## the gold, or sold the thing - said on its store.
@rpc("authority", "reliable")
func _store_refused(why):
	if not follows() or typeof(why) != TYPE_STRING:
		return
	for screen in get_tree().root.find_children("*", "StoreScreen", true, false):
		screen.refused(why)


## --- Looking together ---
##
## In a picture each player sees where the other points and what their clicks
## say (the designer, 2026-10-31: so that they search it together). While a
## picture is open on a machine its player's pointer goes to the other
## (_looking, LOOKS_A_SECOND, unreliable): which picture, its title, the one the
## pictures were opened on, and where in it, from 0 to 1 across and down
## (Pictures.pointer_in_picture); out of one, that they are not, every
## LOOK_ANYWAY_SECONDS. A machine showing the same picture draws the other's
## pointer in their colour (Pictures), and its map shows them looking
## (ExplorationScene). What a click says goes too (said_in_picture ->
## _said_there), shown on the same picture there. A dial turned or a piece put
## down (part_moved -> _moved_there) is laid on any copy of the same picture
## open there, and kept on both (parts_left), so one opened later shows it as it
## was left - until the party leaves the map.

const LOOKS_A_SECOND := 15.0
const LOOK_ANYWAY_SECONDS := 0.5
## The other machine's player in a picture - {player, path, title, root, at,
## msec} - or {} while they are in none.
var looking_there := {}
## Dials and pieces as they were last left in this map's pictures, by picture
## and part ("picture::part") - what each shows.
var parts_left := {}
var _look_clock := 0.0
var _looked_at := ""


func _say_what_i_look_at(delta: float):
	_look_clock -= delta
	var picture: Picture = Pictures.current() if Pictures.is_open() else null
	var path := picture.picture_id() if picture != null else ""
	if _look_clock > 0.0 and path == _looked_at:
		return
	_look_clock = 1.0 / LOOKS_A_SECOND if path != "" else LOOK_ANYWAY_SECONDS
	_looked_at = path
	var mine := Coop.local_players()
	if mine.is_empty():
		return
	var root: Picture = Pictures.first() if picture != null else null
	_looking.rpc(mine[0], path, picture.title if picture != null else "", root.picture_id() if root != null else "",
		Pictures.pointer_in_picture())


@rpc("any_peer", "unreliable_ordered")
func _looking(id, path, title, root, at):
	if typeof(id) != TYPE_INT or typeof(path) != TYPE_STRING or typeof(title) != TYPE_STRING \
			or typeof(root) != TYPE_STRING or typeof(at) != TYPE_VECTOR2 or not _sent_by_whoever_plays(id):
		return
	looking_there = {} if path == "" else {"player": id, "path": path, "title": title.left(80), "root": root,
		"at": at, "msec": Time.get_ticks_msec()}


## Whether player `id`, on the other machine, has a picture open - one opened on
## `root`, when that is given.
func looking_at_a_picture(id: int, root: String = "") -> bool:
	return not looking_there.is_empty() and looking_there.player == id \
		and Time.get_ticks_msec() - looking_there.msec < LOOK_ANYWAY_SECONDS * 4000.0 \
		and (root == "" or looking_there.root == root)


## A click in the picture on show here said `text`: to the other machine, for
## the same picture there.
func said_in_picture(text: String):
	var picture: Picture = Pictures.current()
	var mine := Coop.local_players()
	if with_another() and picture != null and text != "" and not mine.is_empty():
		_said_there.rpc(mine[0], picture.picture_id(), text.left(400))


@rpc("any_peer", "reliable")
func _said_there(id, path, text):
	if typeof(id) == TYPE_INT and typeof(path) == TYPE_STRING and typeof(text) == TYPE_STRING and _sent_by_whoever_plays(id):
		Pictures.said_there(id, path, text)


## A dial turned or a piece put down in a picture here (Pictures.part_moved),
## `completes` when that finished its puzzle here: kept, and to the other
## machine, to be laid on its copy.
func part_moved(path: String, part: String, state: Dictionary, completes: bool):
	if not with_another() or not is_plain(state):
		return
	parts_left[path + "::" + part] = state
	_moved_there.rpc(path, part, state, completes)


@rpc("any_peer", "reliable")
func _moved_there(path, part, state, completes):
	var sender := multiplayer.get_remote_sender_id()
	if typeof(path) != TYPE_STRING or typeof(part) != TYPE_STRING or typeof(state) != TYPE_DICTIONARY \
			or typeof(completes) != TYPE_BOOL or not is_plain(state):
		return
	if (is_host() and not _seated_peers().has(sender)) or (not is_host() and (not follows() or sender != 1)):
		return
	parts_left[path + "::" + part] = state
	Pictures.lay_part(path, part, state, completes)


## The dials and pieces last left in the picture at `path` on this map, by
## their place in it.
func parts_of(path: String) -> Dictionary:
	var found := {}
	for key in parts_left:
		if key.begins_with(path + "::"):
			found[key.trim_prefix(path + "::")] = parts_left[key]
	return found


## --- Catching up ---
##
## A joiner come into a fight under way plays everything done in it so far
## through again (fight_begins): Combat paces every turn at CATCH_UP_SPEED
## meanwhile (Combat._pace_turn), the sound is off, a curtain says how far it
## has got, and this machine's own presses are held (drops). Caught up - the
## history played, and its fight at the turn the host's was at - all is as
## ever.


## Whether this machine is playing a fight through to catch up with the host's.
func catching_up() -> bool:
	return not _caught_up


func _begin_catching_up():
	_caught_up = false
	_mute(true)
	if _curtain == null or not is_instance_valid(_curtain):
		_curtain = CanvasLayer.new()
		_curtain.name = "CatchingUp"
		_curtain.layer = 45
		var label := Label.new()
		label.name = "Line"
		label.add_theme_font_size_override("font_size", 22)
		label.add_theme_color_override("font_color", Color("e8c27a"))
		label.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.9))
		label.add_theme_constant_override("outline_size", 8)
		label.position = Vector2(40, 96)
		_curtain.add_child(label)
		get_tree().root.add_child(_curtain)
	Engine.time_scale = CATCH_UP_SPEED
	_keep_catching_up()


func _keep_catching_up():
	if _caught_up:
		return
	if not in_a_shared_fight():
		_end_catching_up()
		return
	if _history_left <= 0 and fight_turn >= _catch_up_turn:
		_end_catching_up()
		told.emit("Caught up with the fight.")
		say_in_game("[color=#e8c27a]Caught up with the fight.[/color]\n")
		return
	if _curtain != null and is_instance_valid(_curtain):
		_curtain.get_node("Line").text = "Catching up with the fight - turn %d of %d..." % [mini(fight_turn + 1, _catch_up_turn + 1), _catch_up_turn + 1]


func _end_catching_up():
	if _caught_up:
		return
	_caught_up = true
	_history_left = 0
	_known_answers.clear()
	_mute(false)
	if _curtain != null and is_instance_valid(_curtain):
		_curtain.queue_free()
	_curtain = null
	# Back to the pace of the turn under way.
	if in_a_fight() and not _fight.combatants.is_empty():
		_fight._pace_turn(_fight.get_current_combatant())
	else:
		Engine.time_scale = 1.0


func _mute(muted: bool):
	var bus := AudioServer.get_bus_index("Master")
	if bus < 0:
		return
	if muted:
		_was_muted = AudioServer.is_bus_mute(bus)
		AudioServer.set_bus_mute(bus, true)
	else:
		AudioServer.set_bus_mute(bus, _was_muted)


var _was_muted := false


## Whether `event` is held back from this machine's game: while catching up,
## every press but the pause menu's and a ping.
func drops(event: InputEvent) -> bool:
	if _caught_up or not event.is_pressed():
		return false
	return not (event.is_action(&"pause") or event.is_action(&"ui_cancel") or event.is_action(&"ping"))


## --- Conversations ---
##
## The host runs every conversation. Each line its balloon shows
## (DialogueBalloon.apply_dialogue_line -> conversation_line) goes to the joiner
## and is shown there in a copy (ConversationMirror), the joiner's own party held
## meanwhile. Whoever began it presses on through its lines: on the joiner that
## is sent back (answer_line) and done on the host's balloon. An answer is both
## players' to choose (the designer, 2026-10-30): each picks on their own screen
## (chose_here, and _converse from the joiner); the same one is taken, and two
## different ones are shown to both, who choose again (_settle_picks). The
## conversation's end closes the copy.


func conversation_line(balloon: Node):
	if not is_host() or _seated_peers().is_empty():
		return
	if balloon != _balloon:
		# Begun just now: by whoever has the focus - or, walked into, the first.
		_starter = Coop.focus if Coop.focus != Coop.ANYONE else 0
	_balloon = balloon
	_picks.clear()
	var line = balloon.dialogue_line
	var answers := []
	for response in line.responses:
		answers.append([str(response.text), bool(response.is_allowed)])
	# Choosing is both players', so neither's presses are kept from the
	# answers; pressing on through a line is whoever began it.
	Coop.focus = Coop.ANYONE if not answers.is_empty() else _starter
	_line.rpc(str(line.character), str(line.text), answers, _starter, Array(line.tags))


func conversation_over(balloon: Node):
	if balloon == _balloon:
		_balloon = null
		_picks.clear()
	if is_host() and not _seated_peers().is_empty():
		_line_over.rpc()


## Over a network: whether an answer picked on `balloon` waits for the other
## player's pick too.
func chooses_together(balloon: Node) -> bool:
	return is_host() and balloon == _balloon and not _seated_peers().is_empty()


## The host's player picked the `index`th answer on `balloon`.
func chose_here(balloon: Node, index: int):
	if not chooses_together(balloon) or index < 0:
		return
	var mine := Coop.local_players()
	_picks[mine[0] if not mine.is_empty() else 0] = index
	_settle_picks()


## Both picked the same: taken. Two different: both shown what each chose, and
## asked again. Somebody still to pick: each told how it stands.
func _settle_picks():
	if _balloon == null or not is_instance_valid(_balloon) or _picks.is_empty():
		return
	var line = _balloon.dialogue_line
	if line == null or line.responses.is_empty():
		_picks.clear()
		return
	var waiting_on := []
	for each in Coop.players:
		if not _picks.has(each.id):
			waiting_on.append(each.id)
	if not waiting_on.is_empty():
		var host_picked := Coop.local_players().any(func(id): return _picks.has(id))
		var other := _other_than(Coop.local_players()[0] if not Coop.local_players().is_empty() else 0)
		_balloon.show_choice_note("Waiting for %s to choose..." % Coop.name_of(other) if host_picked
			else "%s has chosen." % Coop.name_of(other), host_picked)
		_pick_note.rpc("Waiting for %s to choose..." % Coop.name_of(0) if not host_picked
			else "%s has chosen." % Coop.name_of(0), not host_picked)
		return
	var picks := _picks.duplicate()
	_picks.clear()
	var first: int = picks.values()[0]
	if picks.values().all(func(pick): return pick == first):
		_balloon.respond_from_afar(first)
		return
	var said := []
	for id in picks:
		said.append("%s chose \"%s\"" % [Coop.name_of(id), str(line.responses[picks[id]].text)])
	var note := "%s - choose again, the same answer." % ", ".join(said)
	_balloon.choose_again(note)
	_pick_again.rpc(note)


## The joiner: how the choosing stands - `waiting` once its own pick is in.
@rpc("authority", "reliable")
func _pick_note(text, waiting):
	if follows() and _mirror != null and is_instance_valid(_mirror) and typeof(text) == TYPE_STRING:
		_mirror.show_pick_note(text, waiting == true)


## The joiner: the two picks differed - choose again.
@rpc("authority", "reliable")
func _pick_again(text):
	if follows() and _mirror != null and is_instance_valid(_mirror) and typeof(text) == TYPE_STRING:
		_mirror.choose_again(text)


@rpc("authority", "reliable")
func _line(character, text, answers, starter, tags):
	if not follows() or typeof(character) != TYPE_STRING or typeof(text) != TYPE_STRING \
			or typeof(answers) != TYPE_ARRAY or typeof(starter) != TYPE_INT or typeof(tags) != TYPE_ARRAY:
		return
	var shown := []
	for answer in answers:
		if answer is Array and answer.size() == 2 and typeof(answer[0]) == TYPE_STRING:
			shown.append([answer[0], bool(answer[1])])
	if _mirror == null or not is_instance_valid(_mirror):
		_mirror = ConversationMirror.new()
		get_tree().root.add_child(_mirror)
	_mirror_starter = starter
	_mirror.show_line(character, text, shown, Coop.is_local(starter), tags.filter(func(tag): return typeof(tag) == TYPE_STRING))
	_hold_for_conversation(true)


@rpc("authority", "reliable")
func _line_over():
	_close_mirror()


func _close_mirror():
	if _mirror != null and is_instance_valid(_mirror):
		_mirror.queue_free()
	_mirror = null
	_mirror_starter = -1
	_hold_for_conversation(false)
	# The view the host's scene held here, let go with it (Actors "Directing a scene").
	Actors.scene_over()


## The joiner: who began the conversation the mirror shows.
var _mirror_starter := -1


## Whether the conversation's copy is up on this machine's screen - its answers
## this machine's player's, whoever's turn it is (Coop.lets_through).
func conversation_up_here() -> bool:
	return follows() and _mirror != null and is_instance_valid(_mirror) and _mirror.visible


## --- What a conversation does on the map ---
##
## Both players see the same thing (the designer, 2026-11-04: "They also can't
## see things like a character walking in frame. I want them both to see the
## same thing"): what a conversation has people do on the map, and the music it
## calls for, the host's Actors and Music do here and tell the joiner, whose own
## do the same. Only those calls, and only plain arguments.

const ACTORS_DOES := ["walk_behind", "enter_behind", "exit_behind", "place", "face", "perform_behind", "staged"]
const MUSIC_DOES := ["play", "stop", "fade_out"]


## The host: `call` done by Actors just now.
func actors_did(call: String, args: Array):
	if is_host() and not _seated_peers().is_empty():
		_actors_did.rpc(call, args)


@rpc("authority", "reliable")
func _actors_did(call, args):
	if not follows() or typeof(call) != TYPE_STRING or not ACTORS_DOES.has(call) or typeof(args) != TYPE_ARRAY:
		return
	if args.size() < 2 or typeof(args[0]) != TYPE_STRING or not args.all(_plain_argument):
		return
	Actors.callv(call, args)


## The host: `call` done by Music just now, for a conversation.
func music_did(call: String, args: Array):
	if is_host() and not _seated_peers().is_empty() and Coop.talking():
		_music_did.rpc(call, args)


@rpc("authority", "reliable")
func _music_did(call, args):
	if not follows() or typeof(call) != TYPE_STRING or not MUSIC_DOES.has(call) or typeof(args) != TYPE_ARRAY or not args.all(_plain_argument):
		return
	# A track by its name, from the game's own music - nothing that climbs out.
	if call == "play" and (args.is_empty() or String(args[0]).contains("/") or String(args[0]).contains("\\") or String(args[0]).contains("..")):
		return
	Music.callv(call, args)


func _plain_argument(value) -> bool:
	return value == null or typeof(value) in [TYPE_STRING, TYPE_STRING_NAME, TYPE_INT, TYPE_FLOAT, TYPE_BOOL]


## --- The other player's pointer ---
##
## Over a network, in a fight: the tile each player's pointer is on, drawn on the
## other's board in their colour (the designer, 2026-11-04: "It would be cool to
## show the tiles the other player hovers on"; CController.show_other_pointing).


## This machine's pointer has come onto `tile`.
func pointing_on_board(tile: Vector2i):
	if not with_another() or not in_a_shared_fight():
		return
	var here := Coop.player_here()
	if here != Coop.ANYONE:
		_pointed_on_board.rpc(here, tile)


@rpc("any_peer", "unreliable_ordered")
func _pointed_on_board(id, tile):
	if typeof(id) != TYPE_INT or typeof(tile) != TYPE_VECTOR2I or not _sent_by_whoever_plays(id) or not in_a_shared_fight():
		return
	_fight.controller.show_other_pointing(id, tile)


## The player whose conversation is on, when they play on the other machine -
## this machine's map glides its camera to them while it lasts (the designer,
## 2026-10-31; ExplorationScene "The camera in another's conversation") - or -1.
func conversation_focus() -> int:
	var starter := -1
	if is_host() and _balloon != null and is_instance_valid(_balloon) and with_another():
		starter = _starter
	elif follows() and _mirror != null and is_instance_valid(_mirror):
		starter = _mirror_starter
	return starter if starter >= 0 and starter < Coop.players.size() and not Coop.is_local(starter) else -1


## A conversation on the host holds the joiner's own party too.
func _hold_for_conversation(held: bool):
	var scene := _map()
	if scene == null:
		return
	for group in scene.all_groups():
		if is_instance_valid(group) and not group.puppet:
			group.frozen = held


## On the joiner: pressed on (`choice` -1) - whoever began it - or picked the
## `choice`th answer (ConversationMirror).
func answer_line(choice: int):
	if follows():
		_converse.rpc_id(1, choice)


@rpc("any_peer", "reliable")
func _converse(choice):
	if not is_host() or typeof(choice) != TYPE_INT or _balloon == null or not is_instance_valid(_balloon):
		return
	var sender := multiplayer.get_remote_sender_id()
	var from := -1
	for each in Coop.players:
		if each.peer == sender:
			from = each.id
	if from < 0:
		return
	if choice < 0:
		# Pressing on: only the machine of whoever began it.
		if from == _starter:
			_balloon.advance_from_afar()
		return
	var line = _balloon.dialogue_line
	if line == null or choice >= line.responses.size() or not line.responses[choice].is_allowed:
		return
	_picks[from] = choice
	_settle_picks()


## --- Menus ---
##
## Over a network an open menu does not stop the world (the designer,
## 2026-10-29): MenuPause pauses nothing and Coop gives no menu the focus. Only
## this machine's own groups stand where they are while a menu is open here.
##
## What a menu on the joiner changes - the bags, the gear, gold, spells
## learned, paths chosen (MENU_KEYS) - is the joiner's own doing: while one is
## open the host's Campaign goes on arriving but for those, which stay as the
## joiner has them; once it closes, what it changed of them goes to the host
## (_send_changes), laid over whatever the host's player did meanwhile - so
## bags sorted here while a store was bought from there keep both. A menu that
## changes none of them (the Players panel, the journal) sends nothing. Two
## menus keep nothing: a store, whose deals are the host's to make
## (store_deal), and the pictures, whose changes go as they are made
## (_a_menu_keeps). The host trusts the joiner with that much.

const MENU_KEYS := ["inventories", "containers", "stacks", "equipped", "gear", "gold", "learned_spells",
	"subclasses", "path_change_open", "prepared_spells", "locked_spells", "last_prepared", "spells_readied",
	"spell_presets", "seen_spells"]

## The joiner: whether a menu that keeps MENU_KEYS is open here.
var _menu_open := false


## A menu opened or shut here (MenuPause): stood for at once rather than at the
## next frame.
func menus_changed():
	if with_another():
		_stand_for_menus()


func _stand_for_menus():
	var held := MenuPause.is_held()
	var keeping := held and _a_menu_keeps()
	if follows() and keeping != _menu_open:
		if keeping:
			# What the picture here has changed goes first: from now on the menu
			# keeps its keys for itself.
			if _picture_asked >= 0:
				_send_changes(_picture_keys())
			_keep_track(MENU_KEYS if not _change_base.is_empty() else [])
		else:
			_send_changes(MENU_KEYS)
	_menu_open = keeping
	var scene := _map()
	if scene == null:
		return
	for id in Coop.local_players():
		var group = scene.groups.get(id)
		if group != null and is_instance_valid(group):
			group.in_a_menu = held


## Whether a menu open here keeps MENU_KEYS as this machine has them while it
## is open: any but a store (its deals are the host's) and the pictures (their
## changes go as they are made).
func _a_menu_keeps() -> bool:
	for holder in MenuPause.holders():
		if not (holder is StoreScreen or holder == Pictures):
			return true
	return false


## --- What the joiner changes ---
##
## On a joiner Campaign is the host's, but a picture played here and a menu open
## here change it here and at once, so that they answer at once - a picture
## anything saved but who steers whom (_picture_keys), a menu MENU_KEYS. Those
## changes go to the host (_send_changes): a picture's as they are made, a
## menu's as it closes. Each goes with what it changed from, and the host lays
## it over whatever its own player did meanwhile (_merged): a dictionary entry
## by entry, a list place by place, gold by how far it went up or down. Where
## the host's player changed the same thing first, the joiner's whole change is
## dropped (_clashed) - so a seal both reached for at once is taken once. Until
## the host's state says it has a change (`acked`), every state from it is put
## on here with the changes still on their way laid back over it
## (_put_on_state), so nothing done here jumps back meanwhile.

## The joiner: the changes sent to the host that its state does not have yet -
## [number, changes] each.
var _changes_out: Array = []
var _changes_sent := 0
## The joiner: Campaign as the host has it, with the changes on their way laid
## over it - what this machine's own changes are told against, by key. Empty
## while nothing here changes Campaign.
var _change_base := {}
## The host: the last change taken from each machine, by peer.
var _changes_taken := {}
## What a picture or a store on screen shows of Campaign (campaign_changed).
const SHOWN_KEYS := ["flags", "inventories", "stacks", "containers", "gear", "equipped", "gold", "party_state"]


## The joiner: Campaign as it stands now taken as where this machine's changes
## start from - `keys`, or everything saved but who steers whom.
func _keep_track(keys: Array = []):
	var fighting := in_a_shared_fight()
	for key in (keys if not keys.is_empty() else Campaign.SAVED):
		if key == "controllers":
			continue
		# The fight's moves change these, and the host makes them too: sent as well, a bribe would be paid twice.
		if fighting and FIGHT_KEYS.has(key):
			_change_base.erase(key)
			continue
		var value = Campaign.get(key)
		_change_base[key] = value.duplicate(true) if value is Dictionary or value is Array else value


## The joiner: what has changed of `keys` here since _change_base - each
## dictionary by its entries ([there, value] before and now), gold by how much,
## the rest as it was and is.
func _changes_since(keys: Array) -> Dictionary:
	var changes := {}
	if _change_base.is_empty():
		return changes
	for key in keys:
		if not _change_base.has(key):
			continue
		var now = Campaign.get(key)
		var was = _change_base[key]
		if _same_value(now, was):
			continue
		if now is Dictionary and was is Dictionary:
			var entries := {}
			for entry in _keys_of(was, now):
				var before := [was.has(entry), was.get(entry)]
				var after := [now.has(entry), now.get(entry)]
				if not _same(before, after):
					entries[entry] = [before, after]
			changes[key] = {"entries": entries}
		elif key == "gold" and typeof(now) == TYPE_INT and typeof(was) == TYPE_INT:
			changes[key] = {"by": now - was}
		else:
			changes[key] = {"was": was, "now": now}
	return changes


## The joiner: what a menu has changed so far goes now, not only as it closes (PrepareSpells,
## which stays up while one of the two is still choosing).
func send_menu_changes():
	if follows() and not _change_base.is_empty():
		_send_changes(MENU_KEYS)


## The joiner: what has changed of `keys` here, to the host - and from now on
## told against as the host's.
func _send_changes(keys: Array):
	if not follows():
		return
	var changes := _changes_since(keys)
	if changes.is_empty() or not is_plain(changes):
		return
	for key in changes:
		var now = Campaign.get(key)
		_change_base[key] = now.duplicate(true) if now is Dictionary or now is Array else now
	_changes_sent += 1
	_changes_out.append([_changes_sent, changes])
	_changes.rpc_id(1, _changes_sent, changes)


## The host: a change made on the joiner (number `number`), laid over Campaign
## here - all of it, or none of it where the host's player changed the same
## thing first. Either way the joiner hears at once that it is taken.
@rpc("any_peer", "reliable")
func _changes(number, changes):
	var peer := multiplayer.get_remote_sender_id()
	if not is_host() or typeof(number) != TYPE_INT or typeof(changes) != TYPE_DICTIONARY or not _seated_peers().has(peer):
		return
	_changes_taken[peer] = maxi(number, int(_changes_taken.get(peer, 0)))
	# A picture played there may change anything saved but who steers whom; a
	# menu there, only what a menu does.
	var picture_there := _pictures_out.values().any(func(out): return out.peer == peer)
	var merged := {}
	var clashed := false
	for key in changes:
		var allowed: bool = MENU_KEYS.has(key) or (picture_there and Campaign.SAVED.has(key) and key not in ["controllers","evergrove"])
		var result: Array = _merged(Campaign.get(key), changes[key]) if allowed and changes[key] is Dictionary else [false]
		if not result[0]:
			clashed = true
			break
		merged[key] = result[1]
	if clashed:
		_clashed.rpc_id(peer)
	else:
		for key in merged:
			Campaign.set(key, merged[key])
		if merged.has("gold"):
			Campaign.gold_changed.emit(Campaign.gold)
		if merged.has("gear"):
			Campaign.gear_changed.emit()
		if merged.keys().any(func(key): return SHOWN_KEYS.has(key)):
			campaign_changed.emit()
	_send_state()


## The joiner: what it last sent clashed with what the host's player did first,
## and is undone - said where it was done.
@rpc("authority", "reliable")
func _clashed():
	if not follows():
		return
	var mine := Coop.local_players()
	var other := _other_than(mine[0] if not mine.is_empty() else 1)
	var text := "%s got there first." % Coop.name_of(other)
	if Pictures.is_open():
		Pictures.got_there_first(text)
	else:
		told.emit(text)


## `change` (one key's, from _changes_since) laid over `mine` - [true, what
## comes of it], or [false] where the host's side changed the same thing
## meanwhile.
func _merged(mine, change: Dictionary) -> Array:
	if change.has("by"):
		if typeof(mine) != TYPE_INT or typeof(change.by) != TYPE_INT:
			return [false]
		return [true, maxi(mine + change.by, 0)]
	if change.has("entries"):
		if not mine is Dictionary or not change.entries is Dictionary:
			return [false]
		var merged: Dictionary = mine.duplicate(true)
		for entry in change.entries:
			var sides = change.entries[entry]
			if not _two_sides(sides):
				return [false]
			var result := _merged_value([merged.has(entry), merged.get(entry)], sides[0], sides[1])
			if not result[0]:
				return [false]
			if result[1][0]:
				merged[entry] = result[1][1]
			else:
				merged.erase(entry)
		return [true, merged]
	if change.has("now"):
		var result := _merged_value([true, mine], [true, change.get("was")], [true, change.now])
		if not result[0] or not result[1][0] or typeof(result[1][1]) != typeof(mine):
			return [false]
		return [true, result[1][1]]
	return [false]


## Three ways, each [there, value]: what the host has (`mine`), and what the
## joiner had (`was`) and has (`now`). The joiner's stands where the host's
## side is still as the joiner found it; a list or a dictionary both sides
## changed is gone through place by place; one thing both sides changed is a
## clash ([false]) - even to the same, since two hands took it.
func _merged_value(mine: Array, was: Array, now: Array) -> Array:
	if _same(mine, was):
		return [true, now]
	if _same(was, now):
		return [true, mine]
	if not (mine[0] and was[0] and now[0]):
		return [false]
	var a = mine[1]
	var b = was[1]
	var c = now[1]
	if a is Dictionary and b is Dictionary and c is Dictionary:
		var merged: Dictionary = a.duplicate(true)
		for key in _keys_of(b, c):
			var result := _merged_value([a.has(key), a.get(key)], [b.has(key), b.get(key)], [c.has(key), c.get(key)])
			if not result[0]:
				return [false]
			if result[1][0]:
				merged[key] = result[1][1]
			else:
				merged.erase(key)
		return [true, [true, merged]]
	if a is Array and b is Array and c is Array and a.size() == b.size() and b.size() == c.size():
		var merged: Array = a.duplicate(true)
		for i in b.size():
			var result := _merged_value([true, a[i]], [true, b[i]], [true, c[i]])
			if not result[0] or not result[1][0]:
				return [false]
			merged[i] = result[1][1]
		return [true, [true, merged]]
	return [false]


func _two_sides(sides) -> bool:
	return sides is Array and sides.size() == 2 and sides.all(func(side): return side is Array and side.size() == 2 \
		and typeof(side[0]) == TYPE_BOOL)


## Both [there, value] the same: both absent, or both there with the same value.
func _same(a: Array, b: Array) -> bool:
	return a[0] == b[0] and (not a[0] or _same_value(a[1], b[1]))


## The same value - a list typed or not, so long as what is in it is the same.
## Two of different kinds are never the same (and never compared, which for a
## bool and a String is an error).
func _same_value(a, b) -> bool:
	return typeof(a) == typeof(b) and a == b


## Every key in either dictionary, once.
func _keys_of(a: Dictionary, b: Dictionary) -> Array:
	var keys := a.keys()
	for key in b:
		if not a.has(key):
			keys.append(key)
	return keys


## The joiner: `changes` (from _changes_since) laid over Campaign here, as the
## host will lay them - none of them, where one would clash. But for what was
## left as it is here (`kept`), which has them already.
func _lay_over(changes: Dictionary, kept: Array = []):
	var merged := {}
	for key in changes:
		if not Campaign.SAVED.has(key) or key == "controllers" or kept.has(key) or not changes[key] is Dictionary:
			continue
		var result := _merged(Campaign.get(key), changes[key])
		if not result[0]:
			return
		merged[key] = result[1]
	for key in merged:
		Campaign.set(key, merged[key])


## The joiner: Campaign from the host put on here - but for what an open menu
## keeps (`keeping`), with this machine's changes on their way laid back over
## it, and what was changed here since the last of them went laid over that.
func _put_on_state(state: Dictionary, keeping: bool = true):
	if state.has("spells_readied") and preparation_status.has_connections():
		preparation_status.emit(state.spells_readied, state.get("prepared_spells", {}))
	var acked = state.get("acked", {})
	if acked is Dictionary:
		var taken := int(acked.get(multiplayer.get_unique_id(), 0))
		_changes_out = _changes_out.filter(func(out): return out[0] > taken)
	var kept: Array = _kept_here() if keeping else []
	if _in_step_with(state):
		kept = kept.filter(func(key): return not FIGHT_KEYS.has(key))
	var unsent := _changes_since(Campaign.SAVED.filter(func(key): return not kept.has(key)))
	var shown_before := hash(var_to_str(_shown()))
	_take_what_is_new(state, kept)
	Campaign.apply(state, kept)
	for out in _changes_out:
		_lay_over(out[1], kept)
	if not _change_base.is_empty():
		_keep_track(Campaign.SAVED.filter(func(key): return not kept.has(key)))
	_lay_over(unsent)
	if hash(var_to_str(_shown())) != shown_before:
		campaign_changed.emit()


## The joiner: what an open menu keeps stays as it is here, but an entry the host has that
## this machine neither has nor started from - the bags of somebody who has just joined - is
## nobody's change. It comes in now, here and in what changes are told against: left out,
## this machine makes up its own as soon as anything asks after them, and that clashes with
## the host's as the menu closes, and everything the menu changed is lost with it.
func _take_what_is_new(state: Dictionary, kept: Array):
	for key in kept:
		var theirs = state.get(key)
		var here = Campaign.get(key) if MENU_KEYS.has(key) else null
		var started = _change_base.get(key)
		if not (theirs is Dictionary and here is Dictionary and started is Dictionary):
			continue
		for entry in theirs:
			if not here.has(entry) and not started.has(entry):
				var value = theirs[entry]
				here[entry] = value.duplicate(true) if value is Dictionary or value is Array else value
				started[entry] = value.duplicate(true) if value is Dictionary or value is Array else value


func _shown() -> Array:
	return SHOWN_KEYS.map(func(key): return Campaign.get(key))


## --- Guards ---


## How the host's watch stands, to the joiner.
func _say_how_it_stands(delta: float):
	_watch_clock -= delta
	if _watch_clock > 0.0:
		return
	_watch_clock = 1.0 / WATCHES_A_SECOND
	var scene := _map()
	if scene == null:
		return
	if scene.stealth != null:
		if not scene.stealth.puppet:
			var state: Dictionary = scene.stealth.net_state()
			var often := {}
			for part in WATCHED_OFTEN:
				often[part] = state[part]
				state.erase(part)
			_watched.rpc(often)
			state["map"] = often.map
			if _is_news(state):
				_watched.rpc(state)
		return
	# Nobody watches: its doors, its lamps and what has been taken.
	var things := scene.things_state()
	if not things.is_empty() and _is_news(things):
		_things_are.rpc(things)


## What is said of a watched map every time: who is where, and what they make of it. The rest (StealthWatch.net_state) is said as it
## changes. All of it at once outgrows a packet on a map with many guards, lamps and doors, and ENet then holds back whatever comes
## after until every piece has got there.
const WATCHED_OFTEN: Array[String] = ["map", "alert", "floor", "guards", "ears", "ripples"]


## Whether `said` is anything but what was last said of how a map stands - or that was long enough ago to say it again, for one
## lost on the way.
func _is_news(said: Dictionary) -> bool:
	var digest := hash(said)
	var now := Time.get_ticks_msec()
	if digest == _things_said and now - _things_said_at < WALK_ANYWAY_SECONDS * 1000.0:
		return false
	_things_said = digest
	_things_said_at = now
	return true


@rpc("authority", "unreliable_ordered")
func _things_are(state):
	var scene := _map()
	if follows() and typeof(state) == TYPE_DICTIONARY and scene != null and not SceneTransition.is_changing():
		scene.apply_things_state(state)


@rpc("authority", "unreliable_ordered")
func _watched(state):
	if not follows() or typeof(state) != TYPE_DICTIONARY:
		return
	var scene := _map()
	if scene != null and scene.stealth != null and scene.stealth.puppet and not SceneTransition.is_changing():
		scene.stealth.apply_net_state(state)


## --- Walking, presses and pings ---


## The map being walked, or null.
func _map() -> ExplorationScene:
	var scene := get_tree().current_scene
	return scene if scene is ExplorationScene and scene.is_inside_tree() else null


## Where this machine's players' groups are, to the other machine: walking,
## WALKS_A_SECOND times a second; standing, every WALK_ANYWAY_SECONDS.
func _say_where(delta: float):
	_walk_clock -= delta
	if _walk_clock > 0.0:
		return
	_walk_clock = 1.0 / WALKS_A_SECOND
	var scene := _map()
	if scene == null:
		return
	var now := Time.get_ticks_msec()
	for id in Coop.local_players():
		var group = scene.groups.get(id, scene._main_party if scene.groups.is_empty() else null)
		if group == null or not is_instance_valid(group) or group.puppet or group.leader == null:
			continue
		# Creeping too, so its steps are not heard on the other machine either.
		var creeping: bool = scene.stealth != null and scene.stealth.creeping_in(group)
		var said: Array = [group.position_of_leader(), group.facing_left(), group._walking, creeping]
		var last: Array = _walk_said.get(id, [])
		if not last.is_empty() and last.slice(0, 4) == said and now - last[4] < WALK_ANYWAY_SECONDS * 1000.0:
			continue
		_walk_said[id] = said + [now]
		var seat := _seat(id)
		_walks_said[seat] = int(_walks_said.get(seat, 0)) + 1
		_walked.rpc(id, said[0], said[1], said[2], said[3], _walks_said[seat], int(_set_downs.get(seat, 0)))
	_say_where_the_familiar_is(scene, now)


## Player `id` at the machine they are at: what is counted of their walks is counted by it.
func _seat(id: int) -> String:
	return "%d:%d" % [Coop.players[id].peer if id >= 0 and id < Coop.players.size() else -1, id]


## --- Where a press was made ---
##
## A press on the joiner and the walk it says go by different ways (the one is sent again until it gets there, the other is let go
## if it is lost), so over a line that is slow or loses things the host may hear of a throw after a walk that came later, or before
## the steps that led up to it - and judge it from where the player's group is drawn there by then. So each press goes with where
## the group stood as it was made (_stands_here), and is acted out from there (_as_they_stood; the designer's part 4, 2026-12-25).


## Of this machine's player `id`: where their group stands, how many of its walks have been said by now, how often the host has
## set it down, and which way its keys are held - or [].
func _stands_here(id: int) -> Array:
	var scene := _map()
	var group = scene.groups.get(id) if scene != null else null
	if group == null or not is_instance_valid(group) or group.leader == null:
		return []
	var seat := _seat(id)
	return [group.position_of_leader(), int(_walks_said.get(seat, 0)), int(_set_downs.get(seat, 0)), group.held_direction()]


## `doing`, with player `id`'s group where it stood on their own machine as they did it - then back where it is drawn here, unless
## what was done has moved it. A `stands` that makes no sense here, or is of before it was set down somewhere, is passed over.
func _as_they_stood(id: int, stands, doing: Callable):
	var scene := _map()
	var group = scene.groups.get(id) if scene != null else null
	var seat := _seat(id)
	if group == null or not is_instance_valid(group) or not group.puppet or group.leader == null \
			or typeof(stands) != TYPE_ARRAY or stands.size() != 4 or typeof(stands[0]) != TYPE_VECTOR2 or typeof(stands[1]) != TYPE_INT \
			or typeof(stands[2]) != TYPE_INT or typeof(stands[3]) != TYPE_VECTOR2 or not stands[3].is_finite() \
			or stands[2] != int(_set_downs.get(seat, 0)) or not scene.is_walkable(stands[0]) or Actors.is_moving(group.leader):
		doing.call()
		return
	var drawn: Vector2 = group.position_of_leader()
	var leader: Node2D = group.leader
	# Nothing they walked before this press is news any more.
	if stands[1] >= int(_walks_heard.get(seat, 0)):
		_walks_heard[seat] = stands[1]
		group.said_to_be(stands[0])
	group.stand_in(stands[0])
	group.held_there = stands[3].limit_length(1.0)
	doing.call()
	if not is_instance_valid(group):
		return
	group.held_there = Vector2.ZERO
	if group.leader == leader and is_instance_valid(leader) and leader.position == stands[0] and not Actors.is_moving(leader):
		group.stand_in(drawn)


## The host: player `id`'s group has been set down at `at` by something done here (Blink). It goes there on their own machine too,
## which is the one that says where it walks - and whatever that said before it heard is passed over (_walked).
func set_down(id: int, at: Vector2):
	if not is_host() or id < 0 or id >= Coop.players.size() or Coop.is_local(id):
		return
	var seat := _seat(id)
	_set_downs[seat] = int(_set_downs.get(seat, 0)) + 1
	_stand_there.rpc_id(Coop.players[id].peer, id, at, _set_downs[seat])


@rpc("authority", "reliable")
func _stand_there(id, at, times):
	if not follows() or typeof(id) != TYPE_INT or typeof(at) != TYPE_VECTOR2 or typeof(times) != TYPE_INT or not Coop.is_local(id):
		return
	_set_downs[_seat(id)] = times
	var scene := _map()
	var group = scene.groups.get(id) if scene != null else null
	if group == null or not is_instance_valid(group) or group.puppet or not at.is_finite():
		return
	group.teleport(at)
	group.moved.emit(at)


## Alithia's familiar (FamiliarKeeper): the host says how it stands whenever
## that changes, and every WALK_ANYWAY_SECONDS; whichever machine's player
## steers it says where they walk it.
var _familiar_said := ""
var _familiar_said_at := 0


func _say_where_the_familiar_is(scene: ExplorationScene, now: int):
	var keeper: FamiliarKeeper = scene.familiar_keeper
	if keeper == null:
		return
	if is_host():
		var state := keeper.net_state()
		var text := var_to_str(state)
		if text == _familiar_said and now - _familiar_said_at < WALK_ANYWAY_SECONDS * 1000.0:
			return
		_familiar_said = text
		_familiar_said_at = now
		_familiar_is.rpc(state)
	elif keeper.familiar != null and keeper.controlling and keeper.steerer >= 0 and Coop.is_local(keeper.steerer) \
			and not keeper.familiar.puppet:
		_familiar_walked.rpc_id(1, keeper.steerer, keeper.familiar.global_position, keeper.familiar._facing_left)


@rpc("authority", "unreliable_ordered")
func _familiar_is(state):
	var scene := _map()
	if follows() and typeof(state) == TYPE_DICTIONARY and scene != null and scene.familiar_keeper != null \
			and not SceneTransition.is_changing():
		scene.familiar_keeper.apply_net_state(state)


@rpc("any_peer", "unreliable_ordered")
func _familiar_walked(id, at, facing_left):
	if not is_host() or typeof(id) != TYPE_INT or typeof(at) != TYPE_VECTOR2 or typeof(facing_left) != TYPE_BOOL:
		return
	var scene := _map()
	if scene == null or scene.familiar_keeper == null or not _sent_by_whoever_plays(id):
		return
	var keeper: FamiliarKeeper = scene.familiar_keeper
	# Only theirs while they steer it - and only where it can be.
	if keeper.familiar == null or not keeper.controlling or keeper.steerer != id or not keeper.familiar.can_be_at(at):
		return
	keeper.familiar.puppet_to(at, facing_left)


func say_scout(id: int, separate: bool):
	if follows():
		_scout_order.rpc_id(1, id, separate)
	elif is_host() and Coop.on():
		_scout_order.rpc(id, separate)


@rpc("any_peer", "reliable")
func _scout_order(id, separate):
	if typeof(id) != TYPE_INT or typeof(separate) != TYPE_BOOL or not _sent_by_whoever_plays(id):
		return
	var scene := _map()
	if scene != null and scene.scouting != null:
		scene.scouting.remote_order(id, separate)
		if is_host():
			_scout_order.rpc(id, separate)


## `count` is how many this makes of theirs, and `set_downs` how often they had been set down by then: one older than a press
## already acted out (_as_they_stood), or of before the host put them somewhere else, is not where they are.
@rpc("any_peer", "unreliable_ordered")
func _walked(id, at, facing_left, walking, creeping, count, set_downs):
	if typeof(id) != TYPE_INT or typeof(at) != TYPE_VECTOR2 or typeof(facing_left) != TYPE_BOOL or typeof(walking) != TYPE_BOOL \
			or typeof(creeping) != TYPE_BOOL or typeof(count) != TYPE_INT or typeof(set_downs) != TYPE_INT:
		return
	if not _sent_by_whoever_plays(id):
		return
	var seat := _seat(id)
	if count <= int(_walks_heard.get(seat, 0)) or is_host() and set_downs != int(_set_downs.get(seat, 0)):
		return
	_walks_heard[seat] = count
	var scene := _map()
	if scene == null or not scene.groups.has(id):
		return
	var group: ExplorationParty = scene.groups[id]
	if not is_instance_valid(group) or not group.puppet:
		return
	# The host has the last word on where anybody can stand.
	if is_host() and not scene.is_walkable(at):
		return
	group.walk_to(at, facing_left, walking, creeping)


## Whether the call being handled came from the machine player `id` plays on:
## on the host, theirs; on the joiner, the host, for one of the host's players.
func _sent_by_whoever_plays(id: int) -> bool:
	if id < 0 or id >= Coop.players.size() or Coop.is_local(id):
		return false
	var sender := multiplayer.get_remote_sender_id()
	if is_host():
		return Coop.players[id].peer == sender
	return follows() and sender == 1


## On a joiner: whether `event` is a press that does something to the world,
## sent to the host to be done there as its player instead of here (the gate,
## Coop._Gate). Stay Here is sent and done here too.
func forwards(event: InputEvent) -> bool:
	if not follows() or not event.is_pressed() or event.is_echo() or event.device >= Coop.REMOTE_DEVICE_BASE:
		return false
	var scene := _map()
	# A menu, a picture or a conversation open here has its own keys.
	if scene == null or scene.is_holding() or MenuPause.is_held() or Pictures.is_open():
		return false
	var player := Coop.player_of_event(event)
	if player == Coop.ANYONE or not Coop.is_local(player):
		return false
	if event is InputEventJoypadMotion:
		# A trigger: what it presses, by name (Pad.went_down knows a trigger held).
		var pressed := false
		for action in HOSTS_PRESSES:
			if Pad.went_down(event, action):
				_press.rpc_id(1, player, {"kind": "action", "action": String(action), "pointed": _pointed_here(), "stands": _stands_here(player)})
				pressed = true
		return pressed
	var data := _press_data(event)
	if data.is_empty():
		return false
	# What its pointer is on here, for whatever the press asks of a pointer there - and where it was made.
	data["pointed"] = _pointed_here()
	data["stands"] = _stands_here(player)
	# And which of what is in reach it is for, gone through with F3 (or simply nearest) on this screen.
	if event.is_action_pressed(&"interact"):
		data["near"] = scene.in_reach_of(player)
	for action in BOTH_PRESSES:
		if event.is_action_pressed(action):
			_press.rpc_id(1, player, data)
			return false
	var the_hosts := HOSTS_PRESSES.any(func(action): return event.is_action_pressed(action))
	# The familiar's key, while there is one out: a pad's is the Outside Spell
	# button, which otherwise stays here.
	if event.is_action_pressed(&"familiar") and scene.familiar_keeper != null and scene.familiar_keeper.familiar != null:
		the_hosts = true
	# The number keys put a disguise on, on a watched map.
	if event is InputEventKey and event.physical_keycode >= KEY_1 and event.physical_keycode <= KEY_9 and scene.stealth != null:
		the_hosts = true
	if not the_hosts:
		return false
	_press.rpc_id(1, player, data)
	return true


static func _press_data(event: InputEvent) -> Dictionary:
	if event is InputEventKey:
		return {"kind": "key", "keycode": event.keycode, "physical": event.physical_keycode}
	if event is InputEventJoypadButton:
		return {"kind": "button", "button": event.button_index}
	return {}


## A press made on the joiner, by player `id`, done here as theirs.
@rpc("any_peer", "reliable")
func _press(id, data):
	if not is_host() or typeof(id) != TYPE_INT or typeof(data) != TYPE_DICTIONARY or not _sent_by_whoever_plays(id):
		return
	var event: InputEvent = null
	match data.get("kind"):
		"key":
			if typeof(data.get("keycode")) != TYPE_INT or typeof(data.get("physical")) != TYPE_INT:
				return
			var key := InputEventKey.new()
			key.keycode = data.keycode
			key.physical_keycode = data.physical
			event = key
		"button":
			if typeof(data.get("button")) != TYPE_INT:
				return
			var button := InputEventJoypadButton.new()
			button.button_index = data.button
			event = button
		"action":
			var named := StringName(str(data.get("action")))
			if not HOSTS_PRESSES.has(named) and not BOTH_PRESSES.has(named):
				return
			var action := InputEventAction.new()
			action.action = StringName(str(data.action))
			event = action
	if event == null:
		return
	event.pressed = true
	event.device = Coop.REMOTE_DEVICE_BASE + id
	# Only what a joiner's press may be (forwards): a key or a button named by
	# the other machine is never let press anything else here - the pause menu,
	# or whatever button this machine's menu has the focus on.
	if not _may_press_from_afar(event):
		return
	_pointing[id] = str(data.get("pointed", ""))
	# Into the scene as any press is, through the gate - never into Input,
	# which would think this machine's own keys were down.
	_as_they_stood(id, data.get("stands"), func():
		var scene := _map()
		if scene != null and typeof(data.get("near")) == TYPE_STRING:
			scene.choose_in_reach(id, data.near)
		get_viewport().push_input(event))


## Whether `event`, sent by the other machine, is a press it may send: what the
## host acts on for it (HOSTS_PRESSES, BOTH_PRESSES), the number keys on a watched
## map, the familiar's while one is out.
func _may_press_from_afar(event: InputEvent) -> bool:
	for action in HOSTS_PRESSES + BOTH_PRESSES:
		if event.is_action_pressed(action):
			return true
	var scene := _map()
	if scene == null:
		return false
	if event.is_action_pressed(&"familiar") and scene.familiar_keeper != null and scene.familiar_keeper.familiar != null:
		return true
	return event is InputEventKey and event.physical_keycode >= KEY_1 and event.physical_keycode <= KEY_9 and scene.stealth != null


## On a joiner: `action`, done here by player `id` some other way than a press
## (a button on the moves panel), done on the host too.
func pressed_here(action: StringName, id: int):
	if follows() and Coop.is_local(id):
		_press.rpc_id(1, id, {"kind": "action", "action": String(action), "pointed": _pointed_here(), "stands": _stands_here(id)})


## On a joiner: player `key`'s `move`, used on the host (OutsideMoves.use) -
## at the guard this machine's pointer is on, if it is on one.
func use_move(key: String, move: String):
	if follows():
		_use_move.rpc_id(1, key, move, _pointed_here(), _stands_here(Coop.controller_of(key)))


@rpc("any_peer", "reliable")
func _use_move(key, move, pointed, stands):
	if not is_host() or typeof(key) != TYPE_STRING or typeof(move) != TYPE_STRING or typeof(pointed) != TYPE_STRING:
		return
	var id := Coop.controller_of(key)
	var scene := _map()
	if scene == null or not _sent_by_whoever_plays(id):
		return
	var before := Coop.acting
	Coop.acting = id
	_pointing[id] = pointed
	_as_they_stood(id, stands, func(): OutsideMoves.use(scene, key, move))
	Coop.acting = before


## --- Aimed, and chosen, on the joiner's own screen ---
##
## What is pointed at with the pointer on a map - where a throw lands, a click
## on a guard, which way a readied cone points, the guard a move is used on -
## and what is chosen in a little menu (who goes unseen, which spell the Outside
## Spell key casts, the familiar called or let go) is the joiner's player's
## to do on their own screen, against the host's guards as they are shown
## there. Only what it comes to is sent (do_on_host), with the guard their
## pointer is on, and done on the host as their player; anything a press there
## asks of the pointer reads theirs (pointing_afar, pointed_guard), never this
## machine's own.

## What may be done on the host this way.
const DONE_AFAR := ["throw", "click", "ready", "invisible", "summon_familiar", "dismiss_familiar", "strike", "grove", "let_go", "quest", "connect",
	"wear", "dash", "bar"]
## What a button of the stealth bar may have done on the host's watch (do_on_host, "bar"; StealthBar._does).
const BAR_DOES := ["hide_again", "listen", "take_down", "drag", "put_down", "pick_pocket", "ambush"]

## The host: the guard each other machine's player last pointed at, by player.
var _pointing := {}


## On a joiner: `what` (one of DONE_AFAR) with `args`, done on the host as this
## machine's player.
func do_on_host(what: String, args: Array):
	var mine := Coop.local_players()
	if follows() and not mine.is_empty() and DONE_AFAR.has(what):
		var id: int = Coop.acting if Coop.acting != Coop.ANYONE and Coop.is_local(Coop.acting) else mine[0]
		_done_afar.rpc_id(1, id, what, args, _pointed_here(), _stands_here(id))


## The guard this machine's pointer is on, on a watched map, as the host knows
## him - or "".
func _pointed_here() -> String:
	var scene := _map()
	if scene == null or scene.stealth == null or not is_instance_valid(scene.stealth):
		return ""
	var guard = scene.stealth._hovered
	return scene.stealth._id_of(guard) if guard != null and is_instance_valid(guard) else ""


## On the host: whether the press or the doing being handled is another
## machine's player's - so that what it asks of the pointer is theirs.
func pointing_afar() -> bool:
	return is_host() and Coop.acting != Coop.ANYONE and Coop.acting < Coop.players.size() and not Coop.is_local(Coop.acting)


## The guard on `watch`'s map that the player whose press this is pointed at on
## their machine, or null.
func pointed_guard(watch) -> Guard:
	var id := str(_pointing.get(Coop.acting, ""))
	if id == "" or watch == null:
		return null
	for guard in watch.guards:
		if is_instance_valid(guard) and watch._id_of(guard) == id:
			return guard
	return null


@rpc("any_peer", "reliable")
func _done_afar(id, what, args, pointed, stands):
	if not is_host() or typeof(id) != TYPE_INT or typeof(what) != TYPE_STRING or not DONE_AFAR.has(what) \
			or typeof(args) != TYPE_ARRAY or typeof(pointed) != TYPE_STRING or not is_plain(args):
		return
	var scene := _map()
	if scene == null or not _sent_by_whoever_plays(id):
		return
	var before := Coop.acting
	Coop.acting = id
	_pointing[id] = pointed
	_as_they_stood(id, stands, _do_for.bind(id, what, args, scene))
	Coop.acting = before


## What player `id` did on their own screen, done here as theirs (_done_afar).
func _do_for(id: int, what: String, args: Array, scene: ExplorationScene):
	var watch = scene.stealth if scene.stealth != null and is_instance_valid(scene.stealth) else null
	match what:
		"throw":
			if watch != null and args.size() == 2 and typeof(args[0]) == TYPE_STRING and typeof(args[1]) == TYPE_VECTOR2I \
					and watch.throwables().has(args[0]):
				watch.throw_there(args[0], args[1])
		"click":
			# With whoever was on that tile as they clicked, who may have walked on since.
			if watch != null and args.size() == 3 and typeof(args[0]) == TYPE_BOOL and typeof(args[1]) == TYPE_VECTOR2I \
					and typeof(args[2]) == TYPE_STRING:
				watch.click_at(args[1], args[0], args[2])
		"wear":
			if watch != null and args.size() == 1 and typeof(args[0]) == TYPE_STRING:
				watch.wear(args[0])
		"dash":
			if watch != null and args.size() == 1 and typeof(args[0]) == TYPE_VECTOR2 and args[0].is_finite():
				watch.dashed_there(args[0])
		"bar":
			if watch != null and args.size() == 1 and typeof(args[0]) == TYPE_STRING and BAR_DOES.has(args[0]):
				watch.call(args[0])
		"ready":
			if watch != null and args.size() == 5 and typeof(args[0]) == TYPE_STRING and typeof(args[1]) == TYPE_STRING \
					and typeof(args[2]) == TYPE_INT and typeof(args[3]) == TYPE_VECTOR2I and typeof(args[4]) == TYPE_STRING \
					and Coop.controller_of(args[0]) == id:
				var watched: Guard = null
				for guard in watch.guards:
					if is_instance_valid(guard) and watch._id_of(guard) == args[4]:
						watched = guard
				watch.ready_outside(args[0], args[1], args[2], args[3], watched)
		"invisible":
			if watch != null and args.size() == 1 and args[0] is Array:
				watch.go_invisible(args[0].filter(func(key): return typeof(key) == TYPE_STRING))
		"let_go":
			# Theirs to end, or agreed by whoever plays it, who sends this.
			if watch != null and args.size() == 1 and typeof(args[0]) == TYPE_STRING and Coop.controller_of(args[0]) == id:
				watch.let_go_outside(args[0])
		"grove":
			if args.size() == 4 and args[0] is String and args[1] is String and Coop.controller_of(args[0]) == id:
				var actions = load("res://exploration/GroveMap.gd")
				if args[2] is String and args[3] is int:
					actions.party_cast(scene,args[0],args[1],args[2],args[3])
				elif args[2] is Vector2i and args[3] is Vector2i and args[1] == "wall_of_stone":
					actions.place(scene,args[0],args[1],args[2],args[3])
		"strike":
			if args.size() == 3 and typeof(args[0]) == TYPE_STRING and typeof(args[1]) == TYPE_STRING and typeof(args[2]) == TYPE_VECTOR2I \
					and Coop.controller_of(args[0]) == id:
				OutsideMoves.fire_at(scene, args[0], args[1], args[2])
		"quest":
			# What the Journal and a board's notices ask for (QuestLog.ask).
			if args.size() == 2 and typeof(args[0]) == TYPE_STRING and QuestLog.ASKED.has(args[0]) and typeof(args[1]) == TYPE_STRING:
				Campaign.quests.ask(args[0], args[1])
				_send_state()
		"connect":
			if args.size() == 2 and typeof(args[0]) == TYPE_STRING and typeof(args[1]) == TYPE_STRING:
				Campaign.connect_clues(args[0], args[1])
				_send_state()
		"summon_familiar":
			scene.summon_familiar()
		"dismiss_familiar":
			if scene.familiar_keeper != null and scene.familiar_keeper.may_dismiss(id):
				scene.dismiss_familiar()


func _on_pinged(player: int, at: Vector2, label: String):
	if active() and Coop.is_local(player):
		_ping.rpc(player, at, label)


@rpc("any_peer", "reliable")
func _ping(player, at, label):
	if typeof(player) != TYPE_INT or typeof(at) != TYPE_VECTOR2 or typeof(label) != TYPE_STRING:
		return
	if _sent_by_whoever_plays(player):
		Pings.show_ping(player, at, label.left(60))


## --- Paths from the other machine ---


## Whether `path`, sent by the other machine, is one of the game's own files:
## under res://, with nothing that climbs out of it. A scene or a resource can
## carry a script, so one loaded from anywhere else on the disk could run it.
static func in_the_game_files(path: String) -> bool:
	return path.begins_with("res://") and not path.contains("..") and not path.contains("\\") and ResourceLoader.exists(path)


## --- Resources as data ---


## `resource` as plain data for the other machine: its file, when it has one of
## its own, or else its script and stored properties - never the object.
static func resource_to_data(resource: Resource):
	if resource == null:
		return null
	var data := {"meta": {}}
	for meta in resource.get_meta_list():
		data.meta[meta] = value_to_data(resource.get_meta(meta))
	if resource.resource_path.begins_with("res://") and not resource.resource_path.contains("::"):
		data["path"] = resource.resource_path
		return data
	var script: Script = resource.get_script()
	data["script"] = script.resource_path if script != null else ""
	data["props"] = {}
	for property in resource.get_property_list():
		if property.usage & PROPERTY_USAGE_STORAGE and property.name not in ["script", "resource_local_to_scene", "resource_name", "resource_path"]:
			data.props[property.name] = value_to_data(resource.get(property.name))
	return data


static func value_to_data(value):
	if value is Resource:
		return {"__resource": resource_to_data(value)}
	if value is Object:
		return null
	if value is Array:
		var items := []
		for each in value:
			items.append(value_to_data(each))
		return items
	if value is Dictionary:
		var copy := {}
		for key in value:
			copy[value_to_data(key)] = value_to_data(value[key])
		return copy
	return value


## A resource back from resource_to_data: loaded from the game's own files, or
## made from one of its own data scripts - anything else is nothing.
static func data_to_resource(data) -> Resource:
	if not data is Dictionary:
		return null
	var made: Resource = null
	var path := str(data.get("path", ""))
	if path != "":
		if not in_the_game_files(path):
			return null
		made = load(path)
		if made != null and not Dictionary(data.get("meta", {})).is_empty():
			# A file's resource is shared by everything that loaded it: metadata
			# for this one fight goes on a copy.
			made = made.duplicate()
	else:
		var script_path := str(data.get("script", ""))
		var ours := false
		for root in DATA_SCRIPTS:
			ours = ours or script_path.begins_with(root)
		if not ours or not script_path.ends_with(".gd") or not in_the_game_files(script_path):
			return null
		var script = load(script_path)
		# A resource's script, and nothing that is not one is ever made.
		if not script is GDScript or not script.can_instantiate() \
				or not ClassDB.is_parent_class(script.get_instance_base_type(), &"Resource"):
			return null
		made = script.new()
		var stored := {}
		for property in made.get_property_list():
			if property.usage & PROPERTY_USAGE_STORAGE:
				stored[property.name] = true
		var props = data.get("props", {})
		if props is Dictionary:
			for key in props:
				if typeof(key) == TYPE_STRING and stored.has(key) and key != "script":
					var value = data_to_value(props[key])
					var current = made.get(key)
					if current is Array and value is Array:
						var typed: Array = current.duplicate()
						typed.clear()
						for each in value:
							typed.append(each)
						made.set(key, typed)
					else:
						made.set(key, value)
	if made == null:
		return null
	var metas = data.get("meta", {})
	if metas is Dictionary:
		for meta in metas:
			if typeof(meta) == TYPE_STRING or typeof(meta) == TYPE_STRING_NAME:
				made.set_meta(meta, data_to_value(metas[meta]))
	return made


static func data_to_value(value):
	if value is Dictionary and value.size() == 1 and value.has("__resource"):
		return data_to_resource(value.__resource)
	if value is Array:
		var items := []
		for each in value:
			items.append(data_to_value(each))
		return items
	if value is Dictionary:
		var copy := {}
		for key in value:
			copy[data_to_value(key)] = data_to_value(value[key])
		return copy
	return value


## Whether `value` is plain data, with no object anywhere in it - what may go to
## the other machine.
static func is_plain(value) -> bool:
	if value is Object:
		return false
	if value is Array:
		for each in value:
			if not is_plain(each):
				return false
		return true
	if value is Dictionary:
		for key in value:
			if not is_plain(key) or not is_plain(value[key]):
				return false
	return true


## The machines with a player seated at the host's table.
func _seated_peers() -> Array:
	var peers := []
	for player in Coop.players:
		if player.peer > 1 and not peers.has(player.peer):
			peers.append(player.peer)
	return peers


## --- Over the internet (docs/multiplayer_plan.md Step 3) ---
##
## Hosting on every network (bind "*") also asks the router to open the game's
## port to the internet (UPnP), on a thread of its own, since a router can take
## seconds to answer. Opened, the host's public address is shown to send to the
## friend (public_address); not - some providers share one address among many
## homes, some routers will not do it - the Players panel says so and points at
## a virtual LAN app (Tailscale, ZeroTier, Radmin VPN): both join the same one
## and use the address it shows as on a LAN. The port is shut again on leaving,
## and as the game closes. A host bound to one address (a test's 127.0.0.1)
## never asks.

enum Router { UNASKED, ASKING, OPEN, CLOSED }

## What came of asking the router.
var router := Router.UNASKED
## The host's address on the internet, once the router has opened the port.
var public_address := ""
var _upnp: UPNP = null
var _router_thread: Thread = null


func _open_router(port: int):
	if _router_thread != null:
		# Still asking for the last time this hosted.
		_router_thread.wait_to_finish()
	router = Router.ASKING
	_router_thread = Thread.new()
	_router_thread.start(_ask_router.bind(port))


## On its own thread: the router found, the port mapped, the address asked.
func _ask_router(port: int):
	var upnp := UPNP.new()
	var answer := {}
	if upnp.discover(2000, 2, "InternetGatewayDevice") == UPNP.UPNP_RESULT_SUCCESS \
			and upnp.get_gateway() != null and upnp.get_gateway().is_valid_gateway() \
			and upnp.add_port_mapping(port, port, "Messengers of Truth", "UDP") == UPNP.UPNP_RESULT_SUCCESS:
		answer = {"upnp": upnp, "address": upnp.query_external_address(), "port": port}
	_router_answered.call_deferred(answer)


func _router_answered(answer: Dictionary):
	if _router_thread != null:
		_router_thread.wait_to_finish()
		_router_thread = null
	if answer.has("upnp") and is_host() and answer.port == host_port and router == Router.ASKING:
		_upnp = answer.upnp
		public_address = str(answer.address)
		router = Router.OPEN
	else:
		if answer.has("upnp"):
			# Hosting stopped while the router was being asked: shut it again.
			answer.upnp.delete_port_mapping(answer.port, "UDP")
		router = Router.CLOSED if is_host() else Router.UNASKED
	changed.emit()


func _close_router():
	if _upnp != null:
		_upnp.delete_port_mapping(host_port, "UDP")
		_upnp = null
	public_address = ""
	router = Router.UNASKED


func _exit_tree():
	if _router_thread != null:
		_router_thread.wait_to_finish()
		_router_thread = null
	_close_router()


## --- Finding games ---


## Listens for hosts on this network, for the Join list (found, games_found) -
## on every network with `bind_ip` "*", or only that address.
func look_for_games(bind_ip: String = "*") -> Error:
	if _listener != null:
		return OK
	var udp := PacketPeerUDP.new()
	var err := udp.bind(discovery_port, bind_ip)
	if err != OK:
		return err
	_listener = udp
	return OK


func stop_looking():
	if _listener != null:
		_listener.close()
		_listener = null
	if not found.is_empty():
		found.clear()
		games_found.emit()


func looking() -> bool:
	return _listener != null


func _listen():
	var now := Time.get_ticks_msec()
	var heard_new := false
	while _listener.get_available_packet_count() > 0:
		var text := _listener.get_packet().get_string_from_utf8()
		var address := _listener.get_packet_ip()
		var parts := text.split("|", true, 3)
		if parts.size() < 4 or parts[0] != BEACON or not parts[1].is_valid_int() or not parts[2].is_valid_int():
			continue
		var key := "%s:%s" % [address, parts[2]]
		if not found.has(key):
			heard_new = true
		found[key] = {"address": address, "port": int(parts[2]), "protocol": int(parts[1]),
			"name": parts[3].left(40), "heard": now}
	for key in found.keys():
		if now - found[key].heard > FORGET_SECONDS * 1000.0:
			found.erase(key)
			heard_new = true
	if heard_new:
		games_found.emit()


func _process(delta: float):
	if _beacon != null:
		_beacon_clock -= delta
		if _beacon_clock <= 0.0:
			_beacon_clock = BEACON_SECONDS
			_beacon.put_packet(("%s|%d|%d|%s" % [BEACON, PROTOCOL, host_port, game_name.replace("|", " ")]).to_utf8_buffer())
	if _listener != null:
		_listen()
	if is_host() and not _seated_peers().is_empty():
		_state_clock -= delta
		_state_anyway -= delta
		if _state_clock <= 0.0:
			_state_clock = STATE_SECONDS
			_send_state()
	if follows():
		_follow_now()
		if _state_held != null and _follow_due.is_empty() and not SceneTransition.is_changing():
			var held: Dictionary = _state_held
			_state_held = null
			_put_on_state(held)
		_send_picture_changes(delta)
		# Out of the fight: who steers whom is the host's table's again.
		if _controllers_after_fight != null and not in_a_shared_fight() and not _fight_coming:
			Campaign.controllers = _controllers_after_fight
			_controllers_after_fight = null
			Coop.players_changed.emit()
		_offer_the_choice()
		_keep_catching_up()
	if with_another():
		_say_where(delta)
		_say_what_i_look_at(delta)
		_stand_for_menus()
		_play_moves()
	if is_host() and not _seated_peers().is_empty():
		_say_how_it_stands(delta)
		if not _steering_due.is_empty():
			if in_a_shared_fight():
				_steer_when_both_can()
			else:
				# The fight over with changes still waiting: made now.
				var due := _steering_due.duplicate()
				_steering_due.clear()
				_change_steering(due)
	var now := Time.get_ticks_msec()
	if is_joiner() and _joining_since >= 0 and now - _joining_since > JOIN_SECONDS * 1000.0:
		told.emit("No answer from %s." % host_address)
		_close()
	if is_host():
		for peer in _strangers.keys():
			if now - _strangers[peer] > HELLO_SECONDS * 1000.0:
				_strangers.erase(peer)
				_peer.disconnect_peer(peer)
		for peer in _turned_away.keys():
			# Long enough for the refusal to arrive before the line goes.
			if now - _turned_away[peer] > 500:
				_turned_away.erase(peer)
				_peer.disconnect_peer(peer)


## --- What a machine is ---


## What two machines have to share to play one game: this protocol, this Godot,
## and the same moves, characters and things, by name.
static func build_key() -> String:
	var names: Array = SkillDatabase.skills.keys() + CombatantDatabase.combatants.keys() + ItemDatabase.items.keys()
	names.sort()
	return "%d/%s/%x" % [PROTOCOL, Engine.get_version_info().string, hash(",".join(names))]


## This machine's addresses on its networks, to tell a friend.
static func own_addresses() -> Array:
	var addresses := []
	for address in IP.get_local_addresses():
		if address.count(".") == 3 and not address.begins_with("127.") and not address.begins_with("169.254."):
			addresses.append(address)
	addresses.sort()
	return addresses


static func _machine_name() -> String:
	for variable in ["COMPUTERNAME", "HOSTNAME"]:
		var value := OS.get_environment(variable)
		if value != "":
			return value.left(30)
	return "A game"


## What this machine's first player plays with - or whatever was used last.
func _device_here() -> int:
	return Pad.pointer_pad if Pad.using_pad else Coop.KEYBOARD


func _devices_here() -> Array:
	var devices := []
	for id in Coop.local_players():
		devices.append(Coop.device_of_player(id))
	if devices.is_empty():
		devices.append(_device_here())
	return devices


## --- The card game, played together (the designer's "try them all", 2026-11-27) ---
##
## "During a dungeon or story mode, both players still get to play the hacking game together": both machines play the same run of
## the card game (CardGame), from the same setup and seed, by the same rules, every choice a move (CardGame.act -> card_move) that
## goes to the host, is numbered there, and comes back to both in that order (_card_moved -> CardGame.take_move). Each machine
## plays its own player: the host's is the run's first, the joiner's its second. Either machine begins one (begin_card_game: a hack
## there - in a fight, the other's Net.decided waits for how it went - or the title screen's card game, which the joiner follows the
## host into) with a setup the other opens the same game from (_card_begin). A hack begun on the other machine opens here over the
## world as there, held as a menu (only this machine's party standing) while it is open.

## The card game played together open on this machine, and its session.
var card_game_here: CardGame = null
var _card_session := ""
## The host: the last move numbered.
var _card_numbered := 0
## A setup come in before its game is open here (the joiner still following the host into the card game's scene).
var _card_setup_waiting := {}
## The moves there are, by name.
const CARD_MOVES := ["play", "ready", "let_go", "character", "vote", "leave", "challenge", "bless", "take", "skip", "patch", "cover",
	"mend", "upgrade", "remove", "transform", "buy_card", "buy_relic", "buy_removal", "event", "grow", "leave_room"]


## This machine's player's place in a run played together: the host's the first, the joiner's the second.
func card_player_here() -> int:
	return 0 if is_host() else 1


## Begins a card game played together from this machine: `game` is open here; `setup` ({seed}, and a hack's {hack}:
## CardGame.hack_data) goes to the other machine, which opens the same game from it.
func begin_card_game(game: CardGame, setup: Dictionary):
	_card_session = "%d:%d" % [multiplayer.get_unique_id(), Time.get_ticks_usec()]
	_card_numbered = 0
	setup["session"] = _card_session
	card_game_here = game
	game.play_together(setup, card_player_here())
	_card_begin.rpc(setup)


@rpc("any_peer", "reliable")
func _card_begin(setup):
	if typeof(setup) != TYPE_DICTIONARY or not is_plain(setup) or typeof(setup.get("session")) != TYPE_STRING:
		return
	var sender := multiplayer.get_remote_sender_id()
	if (is_host() and not _seated_peers().has(sender)) or (follows() and sender != 1):
		return
	_card_session = str(setup.session)
	_card_numbered = 0
	if setup.get("hack") is Dictionary:
		# The other machine's hack: the same game here, over the world, holding only this machine's party.
		var game := CardGame.open_hack(CardGame.hack_from(setup.hack))
		if game == null:
			return
		MenuPause.hold(game)
		game.hack_done.connect(_card_hack_over.bind(game), CONNECT_ONE_SHOT)
		card_game_here = game
		game.play_together(setup, card_player_here())
		return
	# The title screen's: played once the card game is open here (the joiner follows the host into it).
	if card_game_here != null and is_instance_valid(card_game_here) and card_game_here.net_session == "":
		card_game_here.play_together(setup, card_player_here())
		return
	_card_setup_waiting = setup


func _card_hack_over(_won: bool, _left: bool, game: CardGame):
	MenuPause.release(game)
	card_game_gone(game)


## The joiner's card game open, followed into the host's: played together once the host's setup is here.
func card_game_opened(game: CardGame):
	card_game_here = game
	if not _card_setup_waiting.is_empty():
		var setup := _card_setup_waiting
		_card_setup_waiting = {}
		game.play_together(setup, card_player_here())


## A card game played together gone from this machine.
func card_game_gone(game: CardGame):
	if card_game_here == game:
		card_game_here = null
		_card_session = ""


## A move of this machine's player's in the card game played together (CardGame.act): the host numbers it and has it done on both;
## the joiner sends it to the host. Whether it went.
func card_move(session: String, kind: StringName, player: int, args: Array) -> bool:
	if session == "" or session != _card_session or not is_plain(args) or not CARD_MOVES.has(String(kind)):
		return false
	if is_host():
		_card_numbered += 1
		var number := _card_numbered
		if with_another():
			_card_moved.rpc(session, number, String(kind), player, args)
		_card_moved_here(session, number, String(kind), player, args)
		return true
	if follows():
		_card_move_to_host.rpc_id(1, session, String(kind), player, args)
		return true
	return false


@rpc("any_peer", "reliable")
func _card_move_to_host(session, kind, player, args):
	if not is_host() or typeof(session) != TYPE_STRING or typeof(kind) != TYPE_STRING or typeof(player) != TYPE_INT \
			or typeof(args) != TYPE_ARRAY or not is_plain(args) or not CARD_MOVES.has(kind):
		return
	# The joiner plays only its own player, the run's second.
	if not _seated_peers().has(multiplayer.get_remote_sender_id()) or player != 1:
		return
	card_move(session, StringName(kind), player, args)


@rpc("authority", "reliable")
func _card_moved(session, number, kind, player, args):
	if not follows() or typeof(session) != TYPE_STRING or typeof(number) != TYPE_INT or typeof(kind) != TYPE_STRING \
			or typeof(player) != TYPE_INT or typeof(args) != TYPE_ARRAY or not is_plain(args) or not CARD_MOVES.has(kind):
		return
	_card_moved_here(session, number, kind, player, args)


func _card_moved_here(session: String, number: int, kind: String, player: int, args: Array):
	if card_game_here == null or not is_instance_valid(card_game_here) or session != _card_session or player < 0 or player > 1:
		return
	card_game_here.take_move(number, StringName(kind), player, args)
