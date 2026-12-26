extends RefCounted
## What lies between two games that are not on one computer, for the `net` suite: with MOT_TEST_NET_LAG set, the joiner's game goes through
## here to the host's, and what either sends is held back on its way, unevenly, so that it may overtake what went before it, and some of
## it never arrives. "60,25,2" is 60 milliseconds each way, 25 more or less of them, and 2 in a hundred lost. A thread of its own carries
## it all, so that neither game's frames are what it waits on.

const ASKED_BY := "MOT_TEST_NET_LAG"

## How many it has carried, and how many it has lost.
var carried := 0
var dropped := 0

var _lag := 0.0
var _uneven := 0.0
var _lost := 0.0
var _to := 0
var _server := UDPServer.new()
var _thread := Thread.new()
var _going := false


## What is asked for, its three numbers, or nothing.
static func asked_for() -> PackedFloat64Array:
	var asked := OS.get_environment(ASKED_BY).split_floats(",", false)
	if asked.is_empty() or asked[0] <= 0.0:
		return PackedFloat64Array()
	while asked.size() < 3:
		asked.append(0.0)
	return asked


## Carries what comes to `from` on to `to`, both on this computer, and back. False if it cannot listen there.
func begin(from: int, to: int, asked: PackedFloat64Array) -> bool:
	_lag = asked[0]
	_uneven = asked[1]
	_lost = asked[2]
	_to = to
	if _server.listen(from, "127.0.0.1") != OK:
		return false
	_going = true
	return _thread.start(_carry) == OK


func stop():
	if not _going:
		return
	_going = false
	_thread.wait_to_finish()
	_server.stop()


func _carry():
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	# Each game that has joined through here, and this end of its way to the host.
	var lines := []
	# [when it is due (usec), who it goes to by, what]
	var on_the_way := []
	while _going:
		_server.poll()
		while _server.is_connection_available():
			var near := _server.take_connection()
			var far := PacketPeerUDP.new()
			far.connect_to_host("127.0.0.1", _to)
			lines.append([near, far])
		var now := Time.get_ticks_usec()
		for line in lines:
			for way in [[line[0], line[1]], [line[1], line[0]]]:
				while way[0].get_available_packet_count() > 0:
					var packet: PackedByteArray = way[0].get_packet()
					if rng.randf() * 100.0 < _lost:
						dropped += 1
						continue
					carried += 1
					on_the_way.append([now + int(maxf(_lag + rng.randf_range(-_uneven, _uneven), 0.0) * 1000.0), way[1], packet])
		var later := []
		for item in on_the_way:
			if item[0] <= now:
				item[1].put_packet(item[2])
			else:
				later.append(item)
		on_the_way = later
		OS.delay_usec(500)
