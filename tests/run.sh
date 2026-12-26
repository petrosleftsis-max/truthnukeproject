#!/usr/bin/env bash
# Runs the headless suites against a throwaway copy of the project.
#
#   tests/run.sh                 every suite in suites.txt
#   tests/run.sh dot flags       just those two
#   tests/run.sh scale           a probe works the same way
#   tests/run.sh --list          what there is to run
#   MOT_TEST_WINDOW=yes tests/run.sh frametime
#                                in a window, for a probe that measures or
#                                compares what is drawn
#
# Nothing is run against the project folder itself. Every suite drives the real
# game - loading scenes, taking turns, writing settings - and doing that in
# place would leave its fingerprints on the thing being measured.
#
# Godot is found on PATH or named in $GODOT. The working copy lands in the
# system temp folder, or wherever $MOT_TEST_WORK says.
set -u

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SRC="$(cd "$HERE/.." && pwd)"

. "$SRC/tools/find_godot.sh"
if [ ! -x "$GODOT" ]; then
	echo "Godot not found. Put it on PATH, or say where it is:" >&2
	echo "  GODOT=/path/to/godot tests/run.sh" >&2
	echo "On Windows use the _console build - the plain one writes nothing to the terminal." >&2
	exit 1
fi

WORK="${MOT_TEST_WORK:-${TMPDIR:-/tmp}/mot-test-harness}"
# Two runs at once need a work folder (MOT_TEST_WORK) and a user:// of their own
# (MOT_TEST_USER_DIR), and not the net suite in both: it has fixed ports.
USER_DIR="${MOT_TEST_USER_DIR:-Messengers of Truth test harness}"
DST="$WORK/copy"
LOGS="$WORK/logs"

if [ "${1:-}" = "--list" ]; then
	echo "suites:"
	grep -v '^[[:space:]]*#' "$HERE/suites.txt" | grep -v '^[[:space:]]*$' | tr '\n' ' ' | fmt -w 72 | sed 's/^/  /'
	echo "probes:"
	for f in "$HERE"/probes/*_test_driver.gd; do basename "$f" _test_driver.gd; done | tr '\n' ' ' | fmt -w 72 | sed 's/^/  /'
	exit 0
fi

if [ "$#" -gt 0 ]; then
	DRIVERS="$*"
else
	DRIVERS="${SUITES:-$(grep -v '^[[:space:]]*#' "$HERE/suites.txt" | grep -v '^[[:space:]]*$' | tr '\n' ' ')}"
fi

mkdir -p "$WORK"

# One run at a time. Two of these share $DST and the per-suite result files, so
# a second one started while the first is going quietly rewrites the answers the
# first is still producing - which has twice now produced a summary and a log
# that disagreed with each other.
LOCK="$WORK/.run.lock"
if ! mkdir "$LOCK" 2>/dev/null; then
	echo "Another run is already going (remove $LOCK if that is wrong)."
	exit 1
fi
trap 'rmdir "$LOCK" 2>/dev/null' EXIT

# Godot wants a Windows path even when bash hands it a posix one.
LOGS_FOR_GODOT="$LOGS"
if command -v cygpath >/dev/null 2>&1; then
	LOGS_FOR_GODOT="$(cygpath -m "$LOGS")"
fi
export MOT_TEST_LOG_DIR="$LOGS_FOR_GODOT"

rm -rf "$DST"
mkdir -p "$DST" "$LOGS"
# The designer's sounds not wired up yet (docs/sound_plan.md): over 3 GB nothing refers to, to
# copy and import for every run. Take these out as they come into use. And the games tools/release.sh has packed, in the project's
# own folder: a gigabyte and a half of them on one computer.
tar -C "$SRC" --exclude="./.git" --exclude="./export" --exclude="./tests" \
	--exclude="./audio/ambience" --exclude="./audio/sfx/New folder" \
	--no-wildcards-match-slash --exclude="./*.zip" --exclude="./*.tar.gz" -cf - . | tar -C "$DST" -xf -

# The drivers sit at the root of the copy, where an autoload path can reach
# them. In the real project they live under tests/, which carries a .gdignore
# so the editor never parses them and no build ever carries them.
cp "$HERE/HarnessLog.gd" "$DST/HarnessLog.gd"
# What the stealth suites share: a map to sneak about on, and the helpers.
cp "$HERE/StealthHarness.gd" "$DST/StealthHarness.gd"
cp "$HERE/FieldHarness.gd" "$DST/FieldHarness.gd"
# A fight played, and played again from its moves alone: `replayed` and `heard`.
cp "$HERE/ReplayHarness.gd" "$DST/ReplayHarness.gd"
# The slow line `net` can have between its two games (MOT_TEST_NET_LAG).
cp "$HERE/NetRelay.gd" "$DST/NetRelay.gd"
# What only the suites load (tests/fixtures), at res://test_fixtures/: Erysichthon and his stage as they were before the
# designer started him over (2026-11-27), kept for the systems he no longer uses - swallowing, eating, parts growing back.
mkdir -p "$DST/test_fixtures"
cp "$HERE"/fixtures/*.tres "$DST/test_fixtures/" 2>/dev/null || true
missing=""
for d in $DRIVERS; do
	if [ -f "$HERE/${d}_test_driver.gd" ]; then
		cp "$HERE/${d}_test_driver.gd" "$DST/${d}_test_driver.gd"
	elif [ -f "$HERE/probes/${d}_test_driver.gd" ]; then
		cp "$HERE/probes/${d}_test_driver.gd" "$DST/${d}_test_driver.gd"
	else
		missing="$missing $d"
	fi
done
if [ -n "$missing" ]; then
	echo "No driver for:$missing" >&2
	echo "tests/run.sh --list shows what there is." >&2
	exit 1
fi

sed -i 's|run/main_scene="[^"]*"|run/main_scene="res://scenes/game.tscn"|' "$DST/project.godot"

# The copy declares the same project name as the real game, so user:// resolved
# to the player's own save folder: suites were writing settings.cfg and leaving
# files behind in it, and a headless run holding one made the editor fail to
# read its own config. The harness gets a user:// of its own.
awk -v dir="$USER_DIR" '{print} /^config\/name=/{print "config/use_custom_user_dir=true"; print "config/custom_user_dir_name=\"" dir "\""}' "$DST/project.godot" > "$DST/project.godot.new"
mv "$DST/project.godot.new" "$DST/project.godot"

# The copy carries the real project's .godot, whose class cache can still name
# a script that has since been renamed. One scan puts it right. On a fresh
# clone it is the first import there has been, which can stop in the middle:
# the script goes on from there, and says when something was not imported.
bash "$SRC/tools/import_project.sh" "$DST" || { echo "The copy was not imported, so nothing was run." >&2; exit 1; }

# Nothing stops to ask for a path at level 5 (Campaign.asks_for_paths): most
# suites walk maps the party reaches past it, and a choice on screen would hold
# every one of them. The suites about paths turn it back on.
printf '\n[game]\n\nasks_for_paths=false\n' >> "$DST/project.godot"

cp "$DST/project.godot" "$WORK/_project_base.godot"

# Saved games live in the harness's own user:// (see the custom_user_dir
# above), which outlasts a run. Cleared before every suite, so autosaves left
# by one - every fight begun from a map writes one - never put a Continue on
# the title screen of the next.
SAVES_DIRS=("$HOME/.local/share/$USER_DIR/saves")
if command -v cygpath >/dev/null 2>&1 && [ -n "${APPDATA:-}" ]; then
	SAVES_DIRS+=("$(cygpath -u "$APPDATA")/$USER_DIR/saves")
fi

# Without a window, but for a probe that asks for one: 1920 x 1080, no sound.
HOW=(--headless)
[ -n "${MOT_TEST_WINDOW:-}" ] && HOW=(--audio-driver Dummy --resolution 1920x1080 --position 40,40)

overall=0
echo "===== SUMMARY ====="
for d in $DRIVERS; do
	# The driver goes LAST in the autoload list, so every database and autoload
	# it reads is already up before its _ready runs. After whichever autoload is
	# last, found on a first pass - the editor keeps its own order, and a new
	# autoload added after the one this used to look for left it mid-list.
	awk -v drv="$d" 'NR==FNR { l=$0; sub(/\r$/, "", l); if (l ~ /^\[/) sec=l; if (sec=="[autoload]" && l ~ /^[A-Za-z_][A-Za-z0-9_]*="/) last=FNR; next }
		{print} FNR==last {printf "T=\"*res://%s_test_driver.gd\"\n", drv}' "$WORK/_project_base.godot" "$WORK/_project_base.godot" > "$DST/project.godot"
	for saves in "${SAVES_DIRS[@]}"; do rm -rf "$saves"; done
	LOG="$LOGS/${d}_test_result.txt"
	rm -f "$LOG"
	if [ "$d" = "halt" ]; then
		# A conversation with something in the middle of it that has to happen
		# whether it is read or skipped, and a question that a skip must stop at.
		printf '~ start
Cyrus: One.
Cyrus: Two.
do Campaign.add_member("prometheus")
Cyrus: Three.
do Campaign.set_flag("skip_probe_reached_the_end")
Cyrus: Four.
=> END

~ asks
Cyrus: Well?
- Yes
	do Campaign.set_flag("skip_probe_answered")
- No
	do Campaign.set_flag("skip_probe_answered")
=> END
' > "$DST/dialogue/_skip_probe.dialogue"
		"$GODOT" --headless --path "$DST" --import >/dev/null 2>&1
	fi
	if [ "$d" = "bailout" ]; then
		printf '~ start
Somebody: That is enough of that.
do Campaign.to_main_menu()
' > "$DST/dialogue/_bailout_probe.dialogue"
		"$GODOT" --headless --path "$DST" --import >/dev/null 2>&1
	fi
	if [ "$d" = "net" ]; then
		# A line to press on through, then a question with two answers, each
		# leaving its own flag - begun on one machine, chosen on both. And a
		# picture a conversation opens, both players'.
		printf '~ start
Cyrus: Hold on.
Cyrus: Which way?
- Left
	do Campaign.set_flag("net_went_left")
- Right
	do Campaign.set_flag("net_went_right")
=> END
~ look
Cyrus: Look at this.
do Pictures.open("res://pictures/clues_desk.tscn")
Cyrus: Seen enough.
=> END
' > "$DST/dialogue/_net_probe.dialogue"
		"$GODOT" --headless --path "$DST" --import >/dev/null 2>&1
	fi
	if [ "$d" = "glossary" ] || [ "$d" = "bailout" ]; then
		sed -i 's|run/main_scene="[^"]*"|run/main_scene="res://scenes/main_menu.tscn"|' "$DST/project.godot"
	fi
	# The sweep plays every encounter out, and everycast uses every skill there
	# is; the rest are quick by comparison.
	budget=300
	if [ "$d" = "aicompare" ]; then budget=3000; fi
	# A probe playing Erysichthon's two stages out eight times each: about five minutes, each fight stopped at 300 seconds.
	if [ "$d" = "erysplay" ]; then budget=5400; fi
	# A probe playing thirteen fights out with the AI on both sides, each stopped at 90 seconds, holding the danger view to them.
	if [ "$d" = "dangerplay" ]; then budget=1800; fi
	if [ "$d" = "sweep" ]; then budget=1560; fi
	# Every skill and item used once - more of them with every one added.
	if [ "$d" = "everycast" ]; then budget=600; fi
	# Its slow check of the planner against itself takes over four minutes with anything else running.
	if [ "$d" = "castcost" ]; then budget=600; fi
	# Two Godots, playing a map, a stealth stage and a whole fight between them.
	if [ "$d" = "net" ]; then budget=1140; fi
	# Project Manager can run with the script list from before the trial. The scan
	# above would hide broken name lookups. Omit just these two records in this
	# disposable copy for the real Arena launch, then restore it for later suites.
	if [ "$d" = "enfinatrial" ]; then
		cache="$DST/.godot/global_script_class_cache.cfg"
		cp "$cache" "$WORK/_classes_before_trial.cfg" || exit 1
		awk 'BEGIN { RS="}, [{]"; ORS="" }
			/"class": &"(EnfinaTrial|TechniquePicker)"/ { removed++; next }
			{ if (NR > 1) printf "}, {"; print }
			END { if (removed != 2) exit 1 }' "$WORK/_classes_before_trial.cfg" > "$cache" || {
			echo "Could not prepare the Arena script list for enfinatrial." >&2
			exit 1
		}
	fi
	timeout $budget "$GODOT" "${HOW[@]}" --path "$DST" >/dev/null 2>"$LOGS/_err.txt"
	code=$?
	if [ "$d" = "enfinatrial" ]; then
		cp "$WORK/_classes_before_trial.cfg" "$cache" || exit 1
	fi
	# Godot's own errors went to _err.txt and were never looked at, so a script
	# error during a suite was invisible as long as the assertions passed. A
	# coroutine resuming onto a freed scene is exactly that shape.
	errs=$(grep -c "SCRIPT ERROR" "$LOGS/_err.txt" 2>/dev/null || true)
	noise=""
	if [ "${errs:-0}" -gt 0 ]; then
		noise=" [SCRIPT ERRORS: $errs]"
		cp "$LOGS/_err.txt" "$LOGS/${d}_err.txt"
		overall=1
	fi
	if [ -f "$LOG" ]; then
		fails=$(grep -c "FAIL " "$LOG" || true)
		line=$(grep "FAILURES:" "$LOG" | tail -1 || true)
		echo "$d : exit=$code $line (FAIL lines: $fails)$noise"
		if [ "$code" -ne 0 ] || [ "${fails:-0}" -gt 0 ] || [ "$line" != "FAILURES: 0" ]; then
			overall=1
		fi
	else
		echo "$d : exit=$code NO LOG$noise"
		overall=1
	fi
done

echo
if [ "$overall" -eq 0 ]; then
	echo "all clean. logs in $LOGS"
else
	echo "something is wrong above. logs in $LOGS"
fi
exit $overall
