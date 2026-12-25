#!/usr/bin/env bash
# Imports the project, as a fresh checkout needs before the game or the tests can run, and says whether it is ready.
#
#   tools/import_project.sh             this project (keep the editor closed on it meanwhile)
#   tools/import_project.sh <folder>    a copy of it: the test harness, the export
#
# Why not only `godot --headless --path . --import`: from nothing, Godot 4.7.2 now and then crashes in the middle of it, saving the
# four fonts at the same moment. The laptop did one time in three (24 December 2026), this PC two times in sixteen (25 December, both
# with the computer busy). What it had imported by then is kept, so it is started again until it ends by itself. Then every file that
# is imported is looked for in .godot/imported: a game run from the Project Manager imports nothing by itself, and has no pictures,
# or is silent, for want of one.
#
# Ends 0 when it is ready to run, 1 when it is not.
set -u

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT="$(cd "${1:-$HERE/..}" 2>/dev/null && pwd)" || { echo "No such folder: $1" >&2; exit 1; }
TRIES=5

if [ ! -f "$PROJECT/project.godot" ]; then
	echo "No project.godot in $PROJECT." >&2
	exit 1
fi
. "$HERE/find_godot.sh"
if [ -z "$GODOT" ] || { [ ! -x "$GODOT" ] && ! command -v "$GODOT" >/dev/null 2>&1; }; then
	echo "Godot not found. Set GODOT to it, or add where it is unpacked to tools/find_godot.sh." >&2
	exit 1
fi

LOG="$(mktemp "${TMPDIR:-/tmp}/mot_import.XXXXXX")"
done_with=1
for try in $(seq 1 $TRIES); do
	# In a shell of its own, so that it is this script that says Godot crashed, not bash.
	("$GODOT" --headless --path "$PROJECT" --import >"$LOG" 2>&1; exit $?) 2>/dev/null
	done_with=$?
	[ $done_with -eq 0 ] && break
	echo "Godot stopped in the middle of the import (code $done_with, try $try of $TRIES). Going on from there."
done
if [ $done_with -ne 0 ]; then
	echo "The import did not finish. The last of what it said:" >&2
	tail -20 "$LOG" >&2
	echo "The whole of it: $LOG" >&2
	exit 1
fi

# Each .import file says what was made of its source. One whose source is not here is passed over: the sounds and the music are
# kept off GitHub, and the game plays without them.
missing=0
while IFS=$'\t' read -r from made; do
	if [ -e "$PROJECT/${from%.import}" ] && [ ! -e "$PROJECT/$made" ]; then
		missing=$((missing + 1))
		[ $missing -le 10 ] && echo "Not imported: ${from%.import}" >&2
	fi
done < <(cd "$PROJECT" && find . -name '*.import' -type f -not -path './.godot/*' -not -path './export/*' -not -path './docs/*' \
	-not -path './tests/*' -exec awk '
		/^dest_files=/ {
			line = $0
			while (match(line, /res:\/\/[^"]+/)) {
				printf "%s\t%s\n", substr(FILENAME, 3), substr(line, RSTART + 6, RLENGTH - 6)
				line = substr(line, RSTART + RLENGTH)
			}
		}' {} +)
if [ $missing -gt 0 ]; then
	echo "$missing files were not imported. What the import said: $LOG" >&2
	exit 1
fi
rm -f "$LOG"
echo "Imported: the game and the tests can run."
