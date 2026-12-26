# The headless harness

213 suites that boot the real game without a window, play something out and
write down what happened.

```bash
tests/run.sh                 # every suite in suites.txt
tests/run.sh dot flags       # just those two
tests/run.sh studio          # authoring checks on in-memory terrain and scratch content in the harness copy
tests/run.sh scale           # a probe, run the same way
tests/run.sh grovetime       # standard hero damage, shared timers, tether hits, save migration and optional preparation
tests/run.sh grovewalk grovebalance skillreview   # disposable orchard, level 1–64 report and skill table
tests/run.sh groveready      # walking, Undo, Gate Devour, reactive hits and simultaneous Wind Shots
tests/run.sh --list          # what there is
```

Godot is found by `tools/find_godot.sh`: `$GODOT`, then PATH, then the places
it is unpacked on the machines this is worked on. Use the `_console` build on
Windows. The working copy and the logs land in the system temp folder, or
wherever `$MOT_TEST_WORK` points.

## Why it copies the project

Nothing runs against the project folder. Every suite drives the real game -
loading scenes, taking turns, writing settings - and doing that in place would
leave its fingerprints on the thing being measured. `run.sh` tars a throwaway
copy, drops the drivers into its root and edits *that* `project.godot`.

Three earlier bugs shaped the harness.

**The copy gets a `user://` of its own.** It declares the same project name as
the real game, so `user://` resolved to the player's own save folder: suites
were writing `settings.cfg` into it and leaving files behind, and a headless
run holding one made the editor fail to read its own config.

**The driver goes last in the autoload list.** Every database and autoload it
reads has to be up before its `_ready` runs.

**The Arena trial also has to work before the editor scans.** For
`enfinatrial` only, the runner leaves EnfinaTrial and TechniquePicker out of the
disposable copy’s global script list, then restores the list before the next
suite. Use script paths in the driver and in the game. A fresh import used to
conceal a failure that left only the dim background on screen. The trial driver
checks that the choices and confirmation button are visible and that aiming
text fits at each interface size.

## What a driver is

One file, `<name>_test_driver.gd`, `extends Node`, installed as the autoload
`T`. The shape is the same throughout:

```gdscript
var LOG_PATH := HarnessLog.path_for("dot")

func ok(condition: bool, label: String, detail: String = ""):
	# writes "  PASS  ..." or "  FAIL  ...", counting the failures

func _ready():
	_log = FileAccess.open(LOG_PATH, FileAccess.WRITE)
	get_tree().create_timer(150.0).timeout.connect(func(): log_line("DID NOT FINISH"); get_tree().quit(2))
	await get_tree().process_frame
	await run_test()
```

and it ends by writing `FAILURES: %d` and quitting 0. The runner reads three
things: the exit code, that `FAILURES:` line, and any `FAIL ` lines. It also
counts `SCRIPT ERROR` on stderr - those used to go to a file nobody looked at,
so a script error during a suite was invisible as long as the assertions
passed, which is exactly the shape of a coroutine resuming onto a freed scene.

The timer is not optional. Without it a driver that never reaches its last line
hangs until the runner's own budget kills it, and you lose the log.

`HarnessLog.path_for()` reads `$MOT_TEST_LOG_DIR`, which the runner sets. Run a
driver by hand with no runner around it and the results go to the copy's own
`user://` instead - somewhere rather than nowhere.

The newer stealth suites (`alarm`, `ambush`, `stealthworld`, `guardlife`,
`poisons`, `stagecard`) share `StealthHarness.gd`, which the runner copies
beside the drivers the way it does `HarnessLog.gd`: a driver
`extends "res://StealthHarness.gd"`, returns its name from `suite()` and puts
its sections in `run_sections()`, and gets the crossroads made a stealth map
(`open_map`, `watch_it`), `ok`, `until` and the tile helpers for free. Time in
a headless run passes faster than frames at 60 a second would suggest - walk
the party by `get_process_delta_time()`, not by a fixed sixtieth, when what is
being tested is timed.

`FieldHarness.gd` is the bare field a fight is tried on (`upgraded`, `fire`,
`sealed` and a dozen more): everybody where the test puts them, and a move
clicked on the board as a player clicks it (`turn_for`, `click_with`).
`ReplayHarness.gd` extends it for `replayed` and `heard`: a fight played by a
script of steps, then played again from nothing but its moves and answers, as
the other machine plays it, and compared after every step. `throwntwice` plays
the four fights of the throwing trial that way. Each new turn sets the game's
speed afresh, so a suite that plays whole turns and wants them quick has to set
`Engine.time_scale` every frame, as that one does.

`net` is two machines: it starts a second headless Godot on the same copy
(`--net-client`) for the joiner's half, and the two wait on each other with
`say` / `hear`. It plays a map, a stealth stage and two fights - the second
joined under way and caught up with - so its budget is 1140 seconds. On the
stage the joiner also drags a body while creeping, and searches a picture and
a lock with the host's player, both at one store; a menu left open on the joiner keeps its presses,
so its half puts away any share-out offer (`close_offers`) before it presses
something meant for the map. A driver
that does not parse runs the main scene until that budget is spent, so check a
changed `net_test_driver.gd` parses first (`--check-only --script` on the copy
stops at its first autoload name, past the parse). A run killed by hand leaves
`.run.lock` behind - a folder - in the work directory, and the next run says
another is going until it is removed.

When the only failure is `the joiner's Godot finished by itself`, time another
program before looking in the game (`time cmd //c exit`, a few times). On the
main PC every program is now and then held up as it starts or closes, for
longer than the 40 seconds this check allows: 147 on 26 December. Then it is
the PC, and a second run tells.

The plain run has no line to speak of: both games are on one computer, and what
one says the other has in the same frame. `MOT_TEST_NET_LAG=60,25,2 tests/run.sh
net` puts `NetRelay.gd` between them, which carries each packet 60 ms each way,
25 more or less, and loses 2 in a hundred, so one can overtake another as on the
internet. Run it both ways after any change to what crosses the network. The line
is the same each time (its own seed), the two games are not, so a rare fault takes
more than one run to show. A check that asks for something the other machine has
yet to say waits for it with `until`.

Every suite runs on top of the game's main scene: `scenes/game.tscn` (the Sewer
Intro Fight) is the current scene in each, and stays there behind whatever a
driver adds to the root. Its figures stand in the same world as a map being
tested, so anything that gathers a group across the whole tree has to keep to
its own scene (`Depth.same_scene`): one of that fight's figures, standing where
the Light stage's tree is, once failed `depth` inside a full pass.

Projectiles (`combat/Projectile.gd`) land at once headless, so no suite waits on
them, and how moves are felt (`combat/MoveFeel.gd`) makes nothing headless;
`projectile` sets `Projectile.plays_headless` and `MoveFeel.plays_headless` to
watch both, and checks a fight comes out the same with them on. Headless proves
only that each is made and goes; a look can only be judged in a window: write a
driver that stages a fight and saves `get_viewport().get_texture().get_image()` as
PNGs (with `Pad.warps = false`), and run it with `MOT_TEST_WINDOW=yes tests/run.sh
<suite>`. The artist's pictures are in what such a run shows, so no model may be
shown it (`docs/artist_safety.md`): blank them in a copy first.

## Suites and probes

`suites.txt` lists what a full run covers. One of them, `ai`, asserts nothing -
it traces what each archetype did with its turn and is read by eye. It stays in
the sweep because driving the AI through four turns catches a script error or a
hang, but do not read a green `ai` as the archetypes behaving. `archetypes` is
the suite that asserts the behaviour: it puts a handful of people on open
ground, runs exactly one enemy's turn - the turn order is set to player, that
enemy, player - and checks what that enemy did with it.

Everything in `probes/` is a driver
written to answer one question - why can this combatant see that one, what does
a bottle tick for beside the skill that inflicts the same condition - and kept
because the next question is usually nearby. They are snapshots of an
investigation, not assertions, and one may well have gone stale against content
that has since been renamed. They print rather than judge, so read the log.

Two of them need a window, `MOT_TEST_WINDOW=yes`. `frametime` measures what a
frame costs on the busiest maps and fights (`docs/performance.md`). `treesame`
judges: it holds a tree as it is drawn now beside the same tree drawn the slow
way, picture by picture, and has to be clean after any change to how one is drawn.

## Adding one

Write `tests/<name>_test_driver.gd` on the shape above, add `<name>` to
`suites.txt`, and run `tests/run.sh <name>`. A suite needing a different main
scene or a fixture file is a special case in `run.sh` - `glossary` and
`bailout` start at the menu, `halt` and `bailout` get a dialogue file written
for them first.

**Make the test fail before you believe it.** The `flat_power` bug sat under a
green suite for a day because everything asserted each item did *something* and
nothing asserted the four tiers differed from each other. A guard that has
never been seen to bite is a guard you are guessing about: break the thing on
purpose, watch it go red, put it back.

## Against a real build

```bash
tests/run_packed.sh glossary
```

The exporter turns every `.tres` into binary, moves it into `.godot/exported/`
and leaves a `name.tres.remap` in its place, so a folder looks quite different
from inside a build than it does in the editor. A suite that only ever runs
against the project folder cannot see that. It packs by this computer's
`export_presets.cfg`, or by `tools/export_presets.cfg` where there is none, and
starts the pack from an empty folder, so a file that was left out is missing.

`tools/check_pack.sh <a .pck>` only starts a pack and says whether it comes up.
`tools/release.sh` runs it on everything it builds.
