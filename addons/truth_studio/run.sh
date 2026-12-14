#!/usr/bin/env bash
# Truth Studio · all gameplay and save writes are isolated from the real game.
set -eu
cd "$(dirname "$0")/../.."
ROOT="$PWD"
GODOT="$1"
shift
if command -v cygpath >/dev/null 2>&1; then GODOT="$(cygpath -u "$GODOT")"; fi
export GODOT
exec >"$ROOT/.godot/truth_run.log" 2>&1
if [ "$1" = tests ]; then
    shift
    exec bash tests/run.sh "$@"
fi
[ "$1" = play ] || exit 2
echo 'Preparing a private playtest…'
WORK="$(mktemp -d "${TMPDIR:-/tmp}/mot-studio.XXXXXXXX")"
trap 'if [[ "$WORK" == */mot-studio.???????? && -d "$WORK" ]]; then rm -rf -- "$WORK"; fi' EXIT
set -o pipefail
tar --exclude="./.git" --exclude="./export" --exclude="./tests" --exclude="./.godot" \
    --exclude="./audio/ambience" --exclude="./audio/sfx/New folder" -cf - . | tar -C "$WORK" -xf -
cp "$ROOT/.godot/truth_request.json" "$WORK/request.json"
# No editor plugins are needed to play. Keep Dialogue Manager for its importer.
sed -i 's|, "res://addons/truth_studio/plugin.cfg"||g;s|"res://addons/truth_studio/plugin.cfg", ||g' "$WORK/project.godot"
awk '/^config\/name=/{print; print "config/use_custom_user_dir=true";print "config/custom_user_dir_name=\"Truth Studio sandbox\"";next}
    /^config\/(use_custom_user_dir|custom_user_dir_name)=/{next}
    /^run\/main_scene=/{print "run/main_scene=\"res://studio_start.tscn\"";next}
    {print}' "$WORK/project.godot" >"$WORK/new.godot"
mv "$WORK/new.godot" "$WORK/project.godot"
grep -q '^config/custom_user_dir_name="Truth Studio sandbox"' "$WORK/project.godot"
printf '\n[game]\nasks_for_paths=false\n' >>"$WORK/project.godot"
printf '[gd_scene format=3]\n\n[ext_resource type="Script" path="res://addons/truth_studio/session.gd" id="1"]\n\n[node name="Sandbox" type="Node"]\nscript = ExtResource("1")\n' >"$WORK/studio_start.tscn"
"$GODOT" --headless --path "$WORK" --import >"$WORK/import.log" 2>&1 || { tail -50 "$WORK/import.log"; exit 1; }
args=()
if grep -q '"mode":"Simulate"' "$WORK/request.json"; then args+=(--headless); fi
out="$ROOT/.godot"
if command -v cygpath >/dev/null 2>&1; then out="$(cygpath -m "$out")"; fi
export MOT_STUDIO_OUTPUT="$out"
echo 'Launching the sandbox…'
"$GODOT" "${args[@]}" --path "$WORK"
echo 'Playtest ended.'
