#!/usr/bin/env bash
# Runs one suite against an actual exported pack rather than the project folder.
#
#   tests/run_packed.sh glossary
#
# The difference matters: the exporter converts every .tres to binary, moves it
# into .godot/exported/ and leaves a "name.tres.remap" in its place, so a folder
# looks quite different from the inside of a build than it does in the editor.
# A suite that only ever runs against the project folder cannot see that.
#
# It packs by the export preset "Windows Desktop", which lives in
# export_presets.cfg - a file git ignores, so a fresh clone has none, and the
# copy is given the one kept beside the tools (tools/export_presets.cfg).
set -u

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SRC="$(cd "$HERE/.." && pwd)"
SUITE="${1:-glossary}"

. "$SRC/tools/find_godot.sh"
if [ ! -x "$GODOT" ]; then
	echo "Godot not found. GODOT=/path/to/godot tests/run_packed.sh $SUITE" >&2
	exit 1
fi

DRIVER="$HERE/${SUITE}_test_driver.gd"
if [ ! -f "$DRIVER" ]; then DRIVER="$HERE/probes/${SUITE}_test_driver.gd"; fi
if [ ! -f "$DRIVER" ]; then
	echo "No driver for $SUITE. tests/run.sh --list shows what there is." >&2
	exit 1
fi

WORK="${MOT_TEST_WORK:-${TMPDIR:-/tmp}/mot-test-harness}"
mkdir -p "$WORK"
WORK="$(cd "$WORK" && pwd)"
DST="$WORK/packed"
LOGS="$WORK/logs"
mkdir -p "$DST" "$LOGS"

LOGS_FOR_GODOT="$LOGS"
if command -v cygpath >/dev/null 2>&1; then
	LOGS_FOR_GODOT="$(cygpath -m "$LOGS")"
fi
export MOT_TEST_LOG_DIR="$LOGS_FOR_GODOT"

rm -rf "$DST"
mkdir -p "$DST"
# As run.sh copies it, and for the same reasons.
tar -C "$SRC" --exclude="./.git" --exclude="./export" --exclude="./tests" \
	--exclude="./audio/ambience" --exclude="./audio/sfx/New folder" \
	--no-wildcards-match-slash --exclude="./*.zip" --exclude="./*.tar.gz" -cf - . | tar -C "$DST" -xf -
# What the suites share, as run.sh gives it to them.
cp "$HERE/HarnessLog.gd" "$HERE/StealthHarness.gd" "$HERE/FieldHarness.gd" "$HERE/ReplayHarness.gd" "$DST/"
mkdir -p "$DST/test_fixtures"
cp "$HERE"/fixtures/*.tres "$DST/test_fixtures/" 2>/dev/null || true
cp "$DRIVER" "$DST/${SUITE}_test_driver.gd"

[ -f "$DST/export_presets.cfg" ] || cp "$SRC/tools/export_presets.cfg" "$DST/export_presets.cfg"

sed -i 's|run/main_scene="[^"]*"|run/main_scene="res://scenes/main_menu.tscn"|' "$DST/project.godot"

# A user:// of its own, so a packed test run never touches the player's saves.
awk '{print} /^config\/name=/{print "config/use_custom_user_dir=true"; print "config/custom_user_dir_name=\"Messengers of Truth test harness\""}' "$DST/project.godot" > "$DST/project.godot.new"
mv "$DST/project.godot.new" "$DST/project.godot"
# The driver after whichever autoload is last - see run.sh.
awk -v drv="$SUITE" 'NR==FNR { l=$0; sub(/\r$/, "", l); if (l ~ /^\[/) sec=l; if (sec=="[autoload]" && l ~ /^[A-Za-z_][A-Za-z0-9_]*="/) last=FNR; next }
	{print} FNR==last {printf "T=\"*res://%s_test_driver.gd\"\n", drv}' "$DST/project.godot" "$DST/project.godot" > "$DST/project.godot.new"
mv "$DST/project.godot.new" "$DST/project.godot"

bash "$SRC/tools/import_project.sh" "$DST" || { echo "The copy was not imported, so nothing was run." >&2; exit 1; }
# Nothing stops to ask for a path at level 5 - see run.sh.
printf '\n[game]\n\nasks_for_paths=false\n' >> "$DST/project.godot"
rm -f "$LOGS/${SUITE}_test_result.txt"
mkdir -p "$DST/_pack"
"$GODOT" --headless --path "$DST" --export-pack "Windows Desktop" "$DST/_pack/out.pck" 2>&1 | tail -5
ls -la "$DST/_pack/out.pck" || exit 1
# From an empty folder. Run in the project's, a game that lacks a file finds it there, and what the pack left out would not show.
rm -rf "$WORK/empty"
mkdir -p "$WORK/empty"
(cd "$WORK/empty" && timeout 300 "$GODOT" --headless --main-pack "$DST/_pack/out.pck" >/dev/null 2>"$LOGS/_pack_err.txt")
code=$?
errs=$(grep -c "SCRIPT ERROR" "$LOGS/_pack_err.txt" 2>/dev/null || true)
line=$(grep "FAILURES:" "$LOGS/${SUITE}_test_result.txt" 2>/dev/null | tail -1)
echo "$SUITE, packed : exit=$code ${line:-NO LOG}$([ "${errs:-0}" -gt 0 ] && echo " [SCRIPT ERRORS: $errs, in $LOGS/_pack_err.txt]")"
[ "$code" -eq 0 ] && [ "$line" = "FAILURES: 0" ] && [ "${errs:-0}" -eq 0 ]
