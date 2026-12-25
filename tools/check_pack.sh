#!/usr/bin/env bash
# Starts a built game's .pck once, with no window, and says whether it comes up.
#
#   tools/check_pack.sh export/windows/MessengersOfTruth.pck
#
# The tests run the project, not what was built from it, and the exporter rewrites every resource on its way in. What this is for is a
# game that opens on a black screen: its title screen missing, or a script that will not run because a file of its own was left out.
# It runs for ten seconds of the game's time, with a user:// of its own, so nobody's saves or settings are read or written.
#
# Ends 0 when nothing went wrong, 1 when something did.
set -u

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PACK="${1:-}"
if [ ! -s "$PACK" ]; then
	echo "No pack at: $PACK" >&2
	exit 1
fi
. "$HERE/find_godot.sh"
if [ -z "$GODOT" ]; then
	echo "Godot not found. Set GODOT to it, or add where it is unpacked to tools/find_godot.sh." >&2
	exit 1
fi

OWN="$(mktemp -d "${TMPDIR:-/tmp}/mot_pack.XXXXXX")"
trap 'rm -rf "$OWN"' EXIT
FOR_GODOT="$OWN"
command -v cygpath >/dev/null 2>&1 && FOR_GODOT="$(cygpath -w "$OWN")"
# Not in the project's folder: Godot would take the project there over the pack.
PACK="$(cd "$(dirname "$PACK")" && pwd)/$(basename "$PACK")"
(cd "$OWN" && APPDATA="$FOR_GODOT" XDG_DATA_HOME="$OWN" \
	timeout 300 "$GODOT" --headless --main-pack "$PACK" --fixed-fps 60 --quit-after 600 >"$OWN/said.txt" 2>&1)
code=$?
wrong="$(grep -E 'SCRIPT ERROR|Parse Error|Failed loading|Failed to load|Cannot open file|No loader found' "$OWN/said.txt" | sort | uniq -c | sort -rn)"
if [ $code -ne 0 ] || [ -n "$wrong" ]; then
	echo "$(basename "$PACK") does not start as it should (code $code):" >&2
	if [ -n "$wrong" ]; then echo "$wrong" | head -20 >&2; else tail -20 "$OWN/said.txt" >&2; fi
	exit 1
fi
echo "$PACK starts."
