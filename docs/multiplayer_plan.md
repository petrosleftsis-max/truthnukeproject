# Multiplayer - the build plan

The designer's request of 2026-10-29: each player chooses which characters they
control; everyone moves on the same map at the same time in exploration;
dialogues are synced. Local co-op first, then LAN and online.

This file is the plan to build from. Local co-op is done; everything from
Step 0 on is approved and waiting to be built (the designer, 2026-10-29: "I want
all of these ... like the seeded rng"). Build in the order below - each step
leans on the one before.

## Decisions (2026-10-29)

| What | Decided |
| --- | --- |
| Players | Two at most. |
| Release | **Download only, for Windows, macOS and Linux.** The browser build is dropped: the game has got too heavy for it. |
| Fights over a network | **Replayed on every machine** from the moves made, with a **seeded fight RNG**. |
| LAN | Yes: host / join by address, the host found by broadcast. |
| Online, first | Godot's own networking (ENet) over the internet, the host's router opened by **UPnP**; a **virtual LAN app** (Tailscale, ZeroTier, Radmin VPN) for anybody UPnP fails for. |
| Online, also | **WebRTC** on desktop (needs a signalling server, STUN, TURN - the designer hosts them) and **Steam** (GodotSteam - only once the game is on Steam). |
| Still open, built as defaults (PROPOSAL) | One shared zooming camera with a leash; both players on one map; a conversation chosen by whoever started it; in local co-op a menu holds the game for both, and is the opener's alone. |
| A player leaving mid-fight | **The other player takes their characters** (not the AI). |
| Menus over a network | **An open menu does not stop the world** carrying on for the other player (local co-op still holds the game for both). |
| Whom each plays, over a network (2026-10-30) | **The joiner chooses on joining; after that a change is asked of the other player** (Party Management, in the pause menu, on a map and in a fight), and the choices hold for maps and fights alike. **The host leads** and can kick the joiner out. |
| Conversations over a network (2026-10-30) | **Both pick the answer**; picked differently, both pick again. |
| A joiner mid-fight (2026-10-30) | **Joins the fight at that point.** |

## Where it stands

- **Built: local co-op** (`multiplayer/Coop.gd`, `multiplayer/Pings.gd`,
  `ui/players_panel.gd`, `ui/familiar_request.gd`; CLAUDE.md "Co-op"; suite
  `coop`). Players join on the title screen or from the pause menu and pick
  whom they steer (`Campaign.controllers`, saved); a walking group each, one
  camera, a leash; fight turns, menus, conversations and reaction questions go
  to whoever's they are (`Coop.focus`, the gate); a player left steering nobody
  is offered the party to share out; pings; the other player can ask for
  Alithia's familiar.
- **Ready for the network, already in the code:**
  - `Coop.players[i].peer` (the machine a player is on), `Coop.local_peer`,
    `Coop.networked`, `Coop.is_local(id)`, `Coop.local_players()`.
  - `ExplorationParty.puppet` (no input) and `ExplorationParty.walk_to(at,
    facing_left, walking)` (put where another machine says, the line trailing).
  - `Pings.pinged(player, at, label)` signal and `Pings.show_ping(...)` for a ping
    from another machine.
  - `ReactionPrompt._decider` - who answers a question in a fight.
  - `PlayersPanel` asks `/root/Net` for `make_panel()` and shows it under the
    players: Host / Join go there.
- **Built: Step 0** (download only, 2026-10-29): `tools/release.sh` builds
  Windows, macOS and Linux.
- **Built: Step 1** (the seeded fight RNG, 2026-10-29): `Combat.rng`,
  `seed_rolls`, `_shuffle`, `fight_state`; CLAUDE.md "Rolls in a fight"; suite
  `rolls`.
- **Built: Step 2** (2026-10-30): `multiplayer/Net.gd` hosts, joins, finds
  games by their beacon, and seats players across machines; the joiner joins a
  game under way - a fight too - and follows the host's scene and Campaign; the
  two walk together, the joiner's presses are done on the host and what it aims
  or chooses on its own screen, pings go both ways, the host's guards are the
  joiner's puppets, a menu over a network stops nothing, fights are played on
  both from one seed and the same moves, conversations are the host's and both
  pick their answers, whom each plays is chosen on joining and changed by
  asking, the familiar and hacks go across, and a player leaving mid-fight
  hands their characters to the other (`ui/net_panel.gd`,
  `ui/conversation_mirror.gd`, `ui/character_choice.gd`, `ui/steer_request.gd`;
  suite `net`, which plays the joiner in a second Godot). The point-and-click
  pictures, stores and a dragged body's pace went across on 2026-10-31, and
  then pictures searched together, stores shared and the camera drawn to the
  other's conversation (see "Added after Step 3"). Not yet tried on two real
  machines.
- **Built: Step 3** (2026-10-30): hosting asks the router to open the game to
  the internet (UPnP), and the Players panel points at a virtual LAN app when
  it will not. Not yet tried against a real router.
- **Not built:** Steps 4-5 below (they wait on the designer's servers and on
  Steam).
- **Gone over on 25 December 2026**, for two players at one computer and over a
  line made slow and lossy on purpose (`MOT_TEST_NET_LAG`, `tests/NetRelay.gd`):
  [what was wrong and what happens now](evergrove_pass.md#co-op-what-a-second-player-and-a-slow-line-showed).
  A press goes with where it was made, and the joiner's screen shows and feels
  what the host's does on a stealth map. Protocol 15: both computers need the
  same build. Still not tried on two real computers.

### To try on two computers

About half an hour, with the same build on both. The tests play each of these as
two games on one computer. What they cannot say is how it feels, and what a real
line does.

1. **Join.** One hosts from the Players panel, the other finds the game or types
   the address. The joiner picks whom they play.
2. **Walk about together** on the Light stage. Does the other's group walk
   smoothly, or in jumps?
3. **A stealth map, the joiner leading.** Dash past a guard, throw something to
   turn him round, creep, hide, take one down and drag him off. Does each happen
   when it is pressed? Do both screens show the same guard looking the same way?
4. **Both at once.** One changes into a disguise while the other dashes. One reads
   a notice while the other talks to somebody.
5. **Get caught, and fight.** A round or two with a reaction of the joiner's and
   something thrown. The log says so if the two games ever come apart.
6. **The joiner leaves in the middle of the fight,** and joins again.
7. **Say what lagged,** and what the two of you were connected by (the same
   network, the internet, Tailscale).

## Step 0 - download only (small; done 2026-10-29)

Done as below; the README's "Exporting" says it too, and `encmusic` speaks of
"the build" rather than the web build (it still reads every preset's exclude
filter). The designer then asked for **macOS and Linux** as well (2026-10-29):
`tools/release.sh` builds all three - a Linux x86_64 binary and a universal
macOS `.app` signed ad hoc (not notarized: that needs an Apple developer
account) beside Windows - packs them (Windows `.zip`, Linux `.tar.gz` that keeps
the game runnable, the Mac Godot's own `.zip`) and pushes the channels
`windows`, `linux` and `mac`, the last two with `--fix-permissions`. The presets
are in the README's "Exporting". A Mac and a PC in one fight is the reason for
the floating-point note under "Cost and risk". Two things went otherwise than
planned: the `.gdignore` in `export/` stays (without it the Mac build's own
icon, made in `export/tmp`, went into its pack), and the Mac export makes its
`.app` in `export/tmp` rather than the system's temp folder, where on the
designer's PC it stalled for good writing the 170 MB program.

- `tools/release.sh`: drop the Web export, its zip and its butler push
  (`"$ITCH:web"`); keep Windows. `export/web` and the "keep the web build's
  icons out of the Windows export" step go with it. Keep the itch upload of the
  Windows build.
- CLAUDE.md "Releasing": only the **Windows Desktop** preset is needed now.
- One place in the game checks for the web: `ui/game_settings.gd` skips
  restoring the window mode there. Harmless; it can stay. The single-threaded
  export setting no longer matters.
- Optional, the designer's call: ship the music. The three `.wav` tracks are
  git-ignored (126 MB); converted to Ogg Vorbis they would be a fraction of that
  and could go in the repo and the build. `audio/Music.gd` already plays on in
  silence without them.
- On itch the designer stops showing the browser version (their settings page).
  Players of the browser version keep their saves in the browser; they do not
  carry over to the download.

## Step 1 - the seeded fight RNG (small, do it before LAN; done 2026-10-29)

Done as below. Combat.gd had 16 rolls, not 13; all go through `rng` now, and
`_seed_wanted`'s `randi()` - a fight with no seed picking its own - is the one
global roll left, on purpose. Nothing else the fight calls rolls: CController
has none, and QuickTime's and Hacking's own generators set the player a
challenge - over a network what the player makes of it is sent as an answer
(Step 2, 8). Beside the rolls, `fight_state()` writes the fight down as text
(round, whose turn, everybody's side, health, tile, standing and conditions,
floats to four places) - what the suite compares, and what Step 2's checksum
will hash. The suite is `rolls`: one seed rolls and shuffles the same; a fight
takes its encounter's seed and picks its own without; Combat.gd and
CController.gd are read for global rolls; and one fight (two of the party
against three, everybody's aim 40 worse, since at level 8 every blow lands
and no roll would matter) is played twice from one seed - the global generator
seeded otherwise and the enemies at another speed the second time - and comes
out the same after every turn, while from another seed it does not. Put back on
the global generator, the hit roll failed all three of those checks.

Why: two machines playing the same fight from the same moves roll differently
(each machine's global RNG has its own seed) and drift apart. With one seeded
generator for every roll in a fight, and the same seed on every machine, the
whole fight comes out the same everywhere, so only the moves need sending. For
one player nothing changes - the seed is random each fight.

- In `combat/Combat.gd`, before `_ready`, add a "Rolls" section:

  ```gdscript
  ## --- Rolls ---
  ##
  ## Every roll in a fight - to hit, contests, damage ranges, which way the wind
  ## blows, the AI's choices - comes out of this one generator, so a fight begun
  ## from the same seed rolls the same on every machine (multiplayer/Net.gd).
  ## Nothing in a fight calls randf, randi or shuffle by itself.
  var rng := RandomNumberGenerator.new()
  ## The seed this fight rolls from.
  var fight_seed := 0


  ## The encounter's "seed" meta - a networked fight's - else any.
  func _seed_wanted() -> int:
  	if encounter != null and encounter.has_meta("seed"):
  		return int(encounter.get_meta("seed"))
  	return randi()


  func seed_rolls(value: int):
  	fight_seed = value
  	rng.seed = value


  ## `array` shuffled in place by the fight's own rolls.
  func _shuffle(array: Array):
  	for i in range(array.size() - 1, 0, -1):
  		var j := rng.randi() % (i + 1)
  		var kept = array[i]
  		array[i] = array[j]
  		array[j] = kept
  ```

- In `_ready`, `randomize()` becomes `seed_rolls(_seed_wanted())`.
- Every roll goes through `rng` (13 places in Combat.gd today - find them with
  `grep -n "randf\|randi\|shuffle()\|pick_random" combat/Combat.gd`):
  `randi() % 100` -> `rng.randi() % 100` (hit rolls, chances to break free and
  the like), `randi_range(` -> `rng.randi_range(` (damage, heal and shake
  ranges), `randf()` -> `rng.randf()`, `x[randi() % x.size()]` -> `rng.randi()`
  (a lookup, an enemy's line), and `options.shuffle()` / `open.shuffle()` /
  `standing.shuffle()` -> `_shuffle(...)` (the wind's way, where the late come
  in). Also look in `control/CController.gd` and anything else the fight calls
  (`grep -rn "randf\|randi\|shuffle\|pick_random" combat control`) - a roll that
  changes the fight anywhere breaks the replay. Purely visual randomness can
  stay global: today that is `control/FutureShards.gd` (the shards flying) and
  `control/CameraController.gd` (the shake).
- `tests/enemies_test_driver.gd` calls `seed(7)` before breaking free: make it
  `combat.seed_rolls(7)`.
- A test (in `coop` or a new suite): the same seed gives the same rolls and the
  same shuffles; and a fight played twice from the same seed and the same moves
  ends the same (compare every combatant's hp, position and conditions).

## Step 2 - LAN (the big one)

A `Net` autoload (`multiplayer/Net.gd`, after `Coop` in the autoload list).
Godot's high-level multiplayer (`MultiplayerAPI`, `ENetMultiplayerPeer`, `@rpc`).
**The host decides**: it owns `Campaign`, the guards and the scene; the other
machine sends what its player does and shows what it is told.

Items 1 and 2 are built (2026-10-30). As built: `host(port, bind_ip)` takes an
address to bind to (the test's 127.0.0.1); the beacon reads `MOT-HOST|protocol|
port|name`; the hello carries `PROTOCOL` and `build_key()` (the protocol, the
Godot version and every move, character and item by name), and another version
or a full table is turned away; the joiner's machine seats one player, with the
first device it names. One change from the plan: the Players panel listens for
games only when Look for games is pressed - listening on the network is what
brings up Windows' firewall question, and a game on one screen should never ask.

1. **Hosting and joining.** `host(port := 24700)` / `join(address, port)` /
   `leave()`; `active()`, `is_host()`. Hosting sets `Coop.networked`,
   `Coop.local_peer = 1` and the host's own players' `peer`. LAN discovery: the
   host broadcasts `MOT-HOST|name|port` once a second on UDP 24701
   (`PacketPeerUDP`, broadcast enabled); the Join list listens. Typing an address
   must always work too (virtual LANs often do not pass broadcasts on).
   `make_panel()` gives the Players panel its Host / Join / found games part.
2. **Players across machines.** On connecting, the joiner sends its local
   devices; the host `Coop.join(device, name, peer)` for each and sends the whole
   `Coop.players` and `Campaign.controllers` to everybody, again whenever they
   change. Choosing characters on the joiner is a request to the host. Still two
   players at most - one per machine, as a rule.
Items 3 and 4 are built (2026-10-30). As built: `Campaign.net_state()` is the
live state (a stealth map's too, not its checkpoint) with the map, where the
party is going and the encounter as data; `Campaign.apply` puts it on. A joiner
seated while the host is on a map comes straight there with the party and bags
as they stand and where the host's party stands; one seated during a fight
comes in at the next change of scene rather than into a fight already played
partway (that would need every move so far). After a change the host keeps
sending Campaign - when it changes, and every three seconds anyway - and the
joiner holds what arrives while it is still changing scene, so a map coming up
does to the state what the host's did. On the joiner a map sets off nothing it
is walked into and offers no paths: the host's does. Leaving, or the host
leaving, sends the joiner to the title screen.

3. **Joining a game under way.** The host sends everything `Campaign.snapshot`
   holds plus `current_map`, `party_order`, `return_position` and the encounter if
   in a fight. `Campaign.restore` changes scene by itself - add an `apply(state)`
   that sets the state without, and let the joiner change to the host's scene.
4. **Following the host's scene.** Every scene change goes through
   `SceneTransition.change_scene(path)` except `ExplorationScene.reload_map`
   (`reload_current_scene` - route it through the same hook). On the host, a
   change sends `{path, state}` to the joiner, which applies the state and
   changes too. A joiner never changes scene on its own.
Items 5, 6 and 11 are built (2026-10-30). As built: only the presses that do
something to the world go across (`Net.HOSTS_PRESSES` - E, Tab, G, the stealth
keys - and the number keys on a watched map); the rest are the joiner's own
(walking, menus, the camera, hide UI). The host hands each to the scene with
`Viewport.push_input`, not `Input.parse_input_event`, which would think the
host's own keys were down. Stay Here is done on both, since who stays is the
joiner's own line, and a trigger goes as the action it presses. Still to carry
across: what is aimed with the pointer on a map (where a throw lands, a click
on a guard, a readied cone) and the familiar, which lives on the host.

5. **Presses from the joiner.** Its key and pad presses are sent to the host and
   played there as the joiner's player: give the event `device =
   REMOTE_DEVICE_BASE + player id` (say 9000 + id) and teach
   `Coop.player_of_event` to read it; actions in the input map have device -1
   (all), so they still match. Clicks on the map do not carry over (screen
   positions differ) - send what they mean instead (a tile, a move on the panel:
   `OutsideMoves.use(scene, key, move)` is one call to forward).
6. **Walking.** Each machine walks its own player's group (responsive) and sends
   the leader's position, facing and walking 15-20 times a second (unreliable,
   ordered); the other machine's copy of that group is a `puppet` and
   `walk_to`s it. The host checks positions against `is_walkable` before
   passing them on.
Item 7 is built (2026-10-30), and item 10's rule. As built: guards, doors,
lamps and what is lying about are known by their path under the map
(`StealthWatch._id_of`); the host's watch is sent ten times a second, and the
joiner's guards ease to it. Over a network a menu pauses nothing and takes no
focus - each machine has its own screen - and only that machine's own party
stands while it is open (`ExplorationParty.in_a_menu`); hosting with nobody
joined, a menu holds the game as before. What a menu on the joiner changes -
the bags, gear, gold, spells learned, paths (`Net.MENU_KEYS`) - stays the
joiner's while it is open (the host's Campaign goes on arriving but for those)
and is sent to the host when it closes; whole values, the joiner's latest
winning. Hacking and quick-times still pause their own machine.

7. **Guards (stealth maps).** Only the host runs `StealthWatch`'s brain and the
   guards' `_process`. The joiner gets each guard's position, facing, mood,
   suspicion and the alert level ~10 times a second and draws them; its guards
   are puppets (a `puppet` switch on StealthWatch and Guard that skips the
   deciding and keeps the drawing - `_refresh_seen` can still run, since sight is
   worked out from position and facing alone). Caught: the host builds the
   fight (`build_fight`) and sends it with the scene change. Send resources as
   plain data - script path plus stored properties, loading scripts only from
   `res://` - never `bytes_to_var_with_objects` on what another machine sent.
Items 8, 9 and 12 are built (2026-10-30). As built: the seed goes on a copy
of the encounter, so the file's own never carries one into a fight played
alone. The moves sent are a walk (its path), a skill (key, tile, secondary,
where it is put down, which of several on a tile was meant), the end of a
turn, a step back, a move readied, and the party placed - the host places it,
and the joiner's Begin waits for that. A move is done on the other machine
once its fight is at the same turn (counted by `turn_advanced`) and stands
waiting on that combatant; each machine's enemy speed can differ. Questions,
quick times and hacks are the decider's, by number. In the suite a whole fight
of 29 turns was the same on both machines at the start of every one of them;
the patch for a fight told apart puts hp, tiles and who stands right, not
conditions. A player joining during a fight came in after it (now into it -
"Added after Step 3"). Conversations:
the joiner's copy shows each line as a whole (no typing out) and its answers;
the host's skip button is the host's alone.

8. **Fights - replayed.** The host picks the seed and puts it on the encounter
   (`encounter.set_meta("seed", ...)`) before sending it. On the player's turn
   their machine sends each action - walk to a tile, use a skill at a tile, end
   turn, ready, undo - and **both** machines run it (`@rpc("any_peer",
   "call_local", "reliable")`), queued until that machine's Combat is waiting for
   that combatant's input. Map the choke points in `control/CController.gd` first
   (where a click becomes a move, a `use_skill`, an end of turn). AI turns need
   nothing sent: the seed makes them the same. Questions mid-action
   (`ReactionPrompt` - its `_decider` says whose; the container to steal from,
   the gate to cast through, what to lift) are answered on the decider's machine
   and the answer sent. After every turn each machine checksums every
   combatant's hp, position, alive and conditions; the host compares, and on a
   difference sends its values to patch the joiner's (and logs it - it means
   something rolled outside `rng`).
9. **Conversations.** The host runs Dialogue Manager; each line and its
   responses go to the joiner, shown in a simple balloon there; whoever has the
   focus (whoever started it) advances and chooses, and a choice made on the
   joiner comes back to the host.
10. **Menus.** The inventory, the sheet and the stores change `Campaign`: on the
    joiner they send what they do to the host, or open read-only - decide which
    per menu. Over a network a menu does not hold the game (the designer,
    2026-10-29, Decisions): the world carries on for the other player.
    `MenuPause._apply` is the one place to change.
11. **Pings** go both ways (`Pings.pinged` -> rpc -> `show_ping`).
12. **Leaving.** A dropped joiner's characters go to the host's player
    (`Coop.leave`) - mid-fight too: the other player takes them, not the AI
    (the designer, 2026-10-29); the host leaving ends the game for the joiner, back to the
    title screen with a note (`Campaign.to_main_menu(panel, note)`).

**Testing two machines in one suite:** the driver (an autoload, see
tests/README.md) starts a second headless Godot on the same copy with
`OS.create_process(OS.get_executable_path(), ["--headless", "--path",
ProjectSettings.globalize_path("res://"), "--", "--net-client"])`. The same
driver sees `--net-client` in `OS.get_cmdline_user_args()` and plays the joiner,
writing its own result file; the host waits for it and copies its lines into its
own log, which is what `run.sh` reads. Connect on 127.0.0.1. Check: joining
gives the same `Campaign.snapshot`; walking shows on the other side; a press on
the joiner happens on the host; a fight played from the same moves ends with the
same checksum; a conversation's choice made on the joiner is the one taken.

### Added after Step 3 (the designer, 2026-10-30; built the same day)

- **Choosing whom to play.** The joiner chooses as it first comes into the
  host's game, on a map or into a fight (`ui/character_choice.gd`). The host
  keeps the rest, and at least one of them (PROPOSAL: so two can play). Choosing
  nobody watches.
- **Party Management.** In the pause menu, on a map and in a fight (it was
  Players). Over a network a press there asks the other player - for one of
  their characters, or offering one of yours - and the change is made only if
  they agree (`ui/steer_request.gd`).
- **The host leads.** Kick out on the joiner's row, made sure of first. The
  joiner is told why, on its title screen. The title screen now shows the note
  a network game sends back with (it was dropped before).
- **In a fight, a change is a move.** It waits for one of the host's
  characters' turns, standing idle, since the joiner's fight cannot be past
  that. The character whose turn it is changes hands only before anything is
  done in it. It is sent with the other moves as "steer", and the joiner's
  table and Campaign leave who steers whom to those moves until the fight is
  over. Without this, a change made in the middle of a turn could have the two
  machines each waiting for the other.
- **Joining a fight under way.** Every fight keeps:
  - its beginning (Campaign as it went in);
  - every move in order (the host's, the joiner's, and the changes of who
    steers whom, a player leaving included);
  - every answer.

  A joiner seated mid-fight gets all of it, with the seed. It plays the fight
  through from the beginning at 8 times the speed (PROPOSAL), with the sound
  off, behind a curtain, its own presses held. Then it stands where the host's
  fight stands and is asked whom it plays.

  In the suite this was checked after two players had played some turns and
  one had left: every turn played through was the same as the host's, and the
  rest of the fight ended identically on both. What the host sends while the
  joiner's fight is still on its way is now kept rather than dropped (it could
  have been dropped before, if the host placed the party very fast).
- **Conversations: both pick.** Whoever began it presses on through its lines
  (PROPOSAL). An answer is both players': the same one is taken; two different
  ones are shown to both, with what each picked, and both pick again. Local
  co-op is unchanged: whoever began it chooses (PROPOSAL; the designer's words
  were about a network game).
- **Aimed on the joiner's own screen.** The joiner aims and chooses on its own
  screen, and only the result goes to the host, done there as the joiner's
  player:
  - a throw's landing;
  - a click on a guard (knock out, drag, put down, pick a pocket);
  - which way a readied cone points;
  - the guard a move is used on;
  - who goes unseen;
  - the Outside Spell key's choice.

  The joiner's screen now shows the party's listening, who is unseen and what
  is readied.
- **Alithia's familiar.** The host decides and the joiner shows. Whoever steers
  it walks it on their own machine and sees through its eyes there; on the
  other machine it follows. Asking for it puts the question on the other
  machine.
- **Hacks and quick times on a map.** They are played by whoever they are for,
  on their own screen:
  - a hack set going by the joiner's player, its gates and strain spent on the
    host too;
  - a magic trap's answer;
  - a conversation's quick time, by whoever began it (PROPOSAL).

  Over a network neither pauses: only that machine's own party stands.

- **Pictures and stores** (built 2026-10-31). A point-and-click picture or a
  store is opened for whoever it is for - the player who walked up to it, or
  who began the conversation that opened it - on their own screen; a hotspot
  leading to another map takes the host there. Over a network a picture stops
  nothing: only its own machine's party stands. While a menu or a picture is
  open on a machine, that machine's presses are its own - none goes to the
  world.
- **Pictures searched together, stores shared** (the designer, 2026-10-31:
  "Allow players to interact and see the progress on the same images. That way
  they can search and explore together. Stores can stay independent, giving
  both the ability to see the same store. Update the store on both ends when a
  player buys or sells something. They share the gold."). Built the same day:
  - Both may have the same picture open, each on their own screen; the other
    walks up and opens it too, and an eye over a player's head on the other's
    map says they are looking. What either does in it is the other's at once:
    the joiner's changes go to the host as they are made, each with what it
    changed from, and the host lays them over its own player's - flags and bags
    entry by entry and place by place, gold by how much it went up or down. One
    thing changed on both at the same moment (a seal both reached for) is a
    clash: the first stands, the other is undone and told. The host's state is
    put on the joiner with its changes still on their way laid over it, so
    nothing jumps back meanwhile.
  - On the same picture each sees the other's pointer in their colour, with
    their name, and what the other's clicks say along the top. A dial turned or
    a piece put down turns or moves on the other's copy too, and stays as it
    was left until the party leaves the map; a lock both work on opens once,
    where it was finished.
  - A picture a conversation opens is both players': it opens on both screens,
    and whoever began the conversation leads - their closing it closes the
    other's, and the conversation goes on.
  - A store is each player's own, and both may have the same one open. Every
    deal is the host's to make, out of the party's one purse; both stores redraw
    as it is made. Two reaching for the last of the gold buy once, and the
    second is told there is not enough.
  - What a menu on the joiner changed is now laid over what the host's player
    did meanwhile too, rather than put in its place.
  - A conversation one player begins draws the other's camera to them - a
    glide, at the map's own zoom - and back once it ends (the designer,
    2026-10-31). How fast it glides is a PROPOSAL.
  - `PROTOCOL` is 4.
- **Co-op on one screen under the same rules** (the designer, 2026-10-31:
  "Player 2 (who was on controller) was unable to interact with the
  environment in local co op. It should follow the some of the same rules as
  network, such as the camera going to the player who triggered a
  conversation, both players being able to affect a puzzle and picture
  scene"). Built the same day:
  - A picture is both players' whoever opened it or began its conversation: the
    keyboard and mouse player (on two pads, the first) keeps the mouse, the
    other gets a pointer of their own in their colour - either stick, A to look,
    take, turn a dial or carry a piece, LB/RB to turn a dial, B to put down or
    go back - and a hand of their own for the bag (the buttons to be tried -
    the designer, 2026-10-31: "Sure let's try those buttons").
  - A conversation draws the one camera to whoever began it, as over a network.
  - A conversation cut off by a scene change no longer leaves the focus with
    its starter for good, which dropped the other player's every press.
  - Somebody joining the party puts Party Management up in co-op - on both
    machines over a network ("Whenever a character joins the party, have the
    party go to the party management screen"); each character's button shows
    their portrait ("On party management show the portraits of each player
    character"). Each player has a slot, edged in their colour, and Player 2's
    shows dashed while nobody plays in it, saying how to join ("show the slots
    even when the second player hasn't joined. its a way to show them that it's
    up to two players") - on the title screen's Players panel too. Only in
    multiplayer: playing alone, nobody joining puts it up ("Yup, sounds right,
    party management is only for multiplayer").
  - Hosting shows a Copy button beside each address ("Allow me to be able to
    copy the address when hosting a game by simply clicking a button"); Look
    for games needs no address typed - it hears the hosts on the network.
  - The familiar's key is its own (R; a pad's L3), forwarded to the host while
    one is out. `PROTOCOL` is 5.
- **One player to a machine** (the designer's list of 2026-11-04: "Despite these
  network, lan and local co op play does work"). Built 2026-11-05:
  - Any device on a machine is its one player, so a joiner's own keys, mouse and
    pad all work; zooming, the sheets, the faces and the tabs are open on anybody's
    turn; a menu or a conversation up on a machine takes that machine's every press
    (which is what stopped player 2 answering requests and dialogue, and clicking
    the menu to change members mid-fight).
  - Their own lead, seen, changed and highlighted, whose moves the bar shows; the
    camera their own; no leash over a network ("Still on leash, only want for local
    co op").
  - The other player's character eases to where it is said to be, animated, instead
    of jumping idle every frame ("No walking animation and very jittery").
  - The same conversation on both: the joiner's copy built as the balloon is (portrait,
    colour, typing), and actors and music moved by it on both ("I want them both to see
    the same thing"). The camera is still drawn to whoever began it.
  - Each sees the other's tile in a fight ("It would be cool to show the tiles the other
    player hovers on"); in a fight only so far.
  - Picks on the title screen are made, not asked for ("On network and LAN cannot
    choose character from the main menu"); "No answer" clears on a new attempt; Party
    Management stops clicks reaching the map.
  - **Security** ("Is there any security risk with the current online system?"), fixed:
    paths from the other machine could climb out of res://, a joiner's any key was
    pressed on the host, a shared save could build objects, `_answer` did not check
    its sender. Left as they are, known: no password (first come takes the one seat;
    the host can kick), UPnP opens UDP 24700 while hosting, traffic is unencrypted game
    state, each player sees the other's address (the hosting panel shows the public
    one), the LAN beacon says the computer's name, a modified joiner can cheat and the
    host is trusted. An optional join code is on offer. `PROTOCOL` is 6.
  - Lying down, getting up and taking it back are fight moves ("prone", "undo").
- **A dragged body, and creeping** (built 2026-10-31). Each group has its own
  pace: the one dragging a body walks at a body's pace, on its own machine
  too (the host says who drags), and each creeps on its own player's keys. The
  joiner says whether it creeps with every walk, so the host's guards do not
  hear its steps either. In local co-op the body now follows whoever picked it
  up. `PROTOCOL` is 3.
- **The share-out offer** is made only on the stranded player's own machine.

## Step 3 - online by Godot's own networking (small, after LAN; built 2026-10-30)

The same code as LAN; only reaching the host is new.

Built as below (`Net` "Over the internet"): hosting on every network asks the
router on a thread of its own, since a router can take seconds; the Players
panel says while it asks, then gives the public address and port to send, or
names the virtual LAN apps. A host bound to one address (the suite's
127.0.0.1) never asks, so the suite checks that and the panel's three answers,
not a real router - asking one would open a port on the designer's. The README
tells players what to do.

- Hosting tries **UPnP**: `var upnp := UPNP.new()`, `upnp.discover()`,
  `upnp.add_port_mapping(24700, 24700, "Messengers of Truth", "UDP")`, and
  `upnp.delete_port_mapping(24700, "UDP")` on leaving. Show the host's public
  address (`upnp.query_external_address()`) for them to send their friend.
- It fails on some connections (mobile, providers that share one address among
  many homes). Then the Players panel says so, and points to a **virtual LAN
  app**: Tailscale, ZeroTier or Radmin VPN - both install it, join the same
  network, and use LAN with the address the app shows. Put the same in the
  README for players.

## Step 4 - WebRTC on desktop (after Step 3; needs the designer's servers)

- **webrtc-native**, Godot's official GDExtension, in `addons/` - a build for
  this Godot version (4.7.2). Desktop needs it; it is not built into the engine
  there.
- **A signalling server**: a small WebSocket program that introduces two
  players and hands out a room code (Godot's demo projects have
  `webrtc_signaling` to start from). The designer hosts it (a small rented
  server, or a free tier) and gives its address.
- **STUN**: a free public one (`stun:stun.l.google.com:19302`) - one line of
  settings.
- **TURN**: a relay for the players a direct link fails for - `coturn` on the
  same server, or a paid relay. A turn-based fight sends very little.
- In the game: `WebRTCMultiplayerPeer` in place of `ENetMultiplayerPeer`;
  everything above Step 2's transport stays. Host shows a room code; the friend
  types it.

## Step 5 - Steam (only once the game is on Steam)

- **GodotSteam** (a GDExtension build matching Godot 4.7.2), its
  `SteamMultiplayerPeer` in place of ENet. Steam does lobbies, "join friend"
  invites and relays traffic - nothing to host. Needs the game's Steam app id
  (480, Spacewar, for trying it out) and Steam's fee for listing a game.

## Cost and risk

- Step 0 and Step 1 are small and safe; Step 1 changes no behaviour for one
  player, but a missed roll only shows over a network - the checksum test is
  what catches it.
- With macOS (Apple Silicon is ARM) and Linux builds, the two machines in a
  fight may have different processors and maths libraries. Adding, subtracting,
  multiplying, dividing and square roots round the same everywhere; `sin`,
  `cos`, `atan2`, `pow` and the like may differ in the last bit, so a decision
  resting on them can, rarely, go the other way on the other machine. The
  checksum after every turn (Step 2, 8) catches it, and the host's values patch
  it.
- Step 2 is the biggest change this project has had. Every feature added after
  it has to be network-aware. The hardest part is real-time stealth: the
  joiner's view of who is seen lags the host's by the network's delay.
- Steps 3-5 are each a new way to connect, on top of Step 2.
