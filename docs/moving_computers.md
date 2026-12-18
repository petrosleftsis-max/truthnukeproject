# Moving to another computer

What GitHub keeps is everything committed and pushed. This list covers everything else the project needs, as it stood on
2026-12-18. Copy things across; don't move them. Keep the old computer's copy until the new one runs the game and the tests.

## 1. Before you leave this computer

- **Pushed commits.** Batch 5 (`fc38f0f`) and Caught Off Guard (`8b83682`) go to GitHub once verified. The drain floors, the
  Feast wash and the wording record came after them, and stay on this computer until you say to push them. Anything not pushed
  shows in `git status` as "ahead of origin/main". The branch `hiding-places` matches GitHub already.
- **Work nobody has committed.** Other sessions and Codex left changes that exist only in this folder. Commit them where they
  are wanted, or carry the folder (below):
  - Codex's interface work: `ui/combat_ui.gd` (the target picker's scaling), `ui/comfort_dials.gd`, `ui/field_guide.gd`,
    `ui/inventory_ui.gd`, `ui/pause_ui.gd`, `ui/prepare_spells.gd`, `ui/rest_panel.gd`, `ui/save_load_panel.gd`,
    `ui/store_screen.gd`, `ui/subclass_picker.gd`, `ui/target_picker.gd`, and `tests/hitpreview_test_driver.gd`,
    `tests/pad_test_driver.gd`, `tests/saves_test_driver.gd`.
  - Truth Studio: `addons/truth_studio/lab.gd`, `map_desk.gd`, `plugin.gd`.
  - `data/objects/rotten_fruit.tres` and `docs/designer_protected.json`.
  - New files Git has never seen: **`maps/evergrove.tscn`** (the Evergrove map), `maps/tilesets/temp_dungeon_tileset.tres`,
    `temp_farm_tileset.tres`, `temp_village_tileset.tres`, `art/temp terrain/`, and `exploration/TeachingPoint.gd` with its
    `.uid`.
  - `project.godot`'s change is the editor turning Truth Studio on. Leave it out of commits, and turn the plugin on again on the
    new computer.
- **The surest way:** copy the whole project folder, `.git` included, as well as cloning. A clone has only what is pushed.
  The folder has everything above.

## 2. What to copy that GitHub does not hold

| What | Where it is now | Size | Why it matters |
|---|---|---|---|
| The designer's sounds and the ambience | `audio/sfx/New folder/`, `audio/ambience/` | 245 MB, 3.0 GB | The sources. `tools/place_sfx.ps1` puts the sounds where the game uses them, and imports them. |
| The placed sound effects | `audio/sfx/moves`, `fights`, `world`, `menus` (`*.wav`) | 208 MB | Without them the game plays silent. Rerunning `place_sfx.ps1` from the sources does the same. |
| The music | `audio/music/*.wav` and their `.wav.import` | 177 MB | Three tracks. Without them fights are quiet, and the `gear` and `editor` suites fail. |
| The artist's backups | `Messengers of Truth - Art Backups` beside the project folder | 17 MB | Verified, dated copies of `art/`, made by `Save Artist Work.cmd`. Keep the second copy on a separate drive too (`docs/artist_safety.md`). |
| The artwork audit | `artwork_audit_2026-12-11.zip` beside the project folder | - | `docs/to_do.md` refers to it. |
| Export settings | `export_presets.cfg` in the project folder | small | Ignored by Git. Copy it, or set the presets up again (README, "Exporting"). The release presets are kept in `tools/release_presets.cfg`. |
| Truth Studio's local data | `.godot/truth_studio.json`, and any `truth_bug_*`, `truth_coverage.json` there | small | Favourites, collections, statuses, review notes, saved setups (`docs/truth_studio.md`). Copy these files only, not the rest of `.godot/`, which the editor rebuilds. |
| A tileset recovery copy | `.godot/terrain-recovery/terrain_tileset-2026-12-15-farm.tres.bak` | 4 KB | A backup of the farm tileset from 2026-12-15. Copy it if you still want it. |
| Saves and settings | `%APPDATA%\Godot\app_userdata\Messengers of Truth\` | 12 KB of saves | `saves/`, `settings.cfg` (Options), `glossary_seen.cfg` (what the glossary marks as read) and `dialogue_manager_user_config.json`. Logs and caches are not needed. |
| Built games | `export/` and the three `messengers-of-truth-playtest-*` archives | 985 MB | Only if you want these exact builds. `tools/release.sh` makes them again. |
| Claude's memory | `C:\Users\ortin\.claude\projects\C--My-work-projects-RPG-games-truthnukeproject-main\memory\` | small | Two notes. The folder's name follows the project's path: on the new computer copy the files into the folder Claude Code makes for the project there. |
| Claude's handoff notes | `AppData\Local\Claude-Data\...\side-session-notes\` | small | Batch 5's report and patches, for reference. The commits themselves are on GitHub. |
| Your other projects | `Little Town Tutorial`, `Sample`, `Untitled`, `Your first and very own rpg` beside this one | - | Not part of this game. Copy them if you want them. |
| Godot's editor settings | `%APPDATA%\Godot\editor_settings-4.7.tres` | small | Optional: your layout and shortcuts. |

## 3. What to install again

- **Godot 4.7.2**, with the `_console` build beside the editor. Then add its path as a line in `tools/find_godot.sh`, or set
  `GODOT`. Without that the tests can't find it.
- **Export templates for 4.7.2** (here in `%APPDATA%\Godot\export_templates\4.7.2.stable`): install them from the editor's
  Export window, or copy that folder.
- **Git, with Git Bash.** The tests and the release script are bash. Sign in to GitHub; the GitHub CLI (`gh auth login`) is
  installed here.
- **Python 3 with the Windows launcher (`py`).** `Save Artist Work.cmd` uses it.
- **The itch app, and sign in to it yourself.** `tools/release.sh` finds butler inside it. Its sign-in belongs to each computer,
  so do it again rather than copying it.

## 4. On the new computer, in order

1. Clone the project, or copy the folder. Check `git status` and `git log` against GitHub.
2. Put the audio back (the copied folders, or `tools/place_sfx.ps1` from the sources).
3. Import once with the editor closed: `godot --headless --path . --import`. Then open the editor and let it finish.
4. Turn Truth Studio on again (Project Settings, Plugins), and keep `project.godot`'s change out of commits.
5. Put `export_presets.cfg` in place, or set the presets up again.
6. Run every suite: `tests/run.sh`. With the music and sounds in place, `gear`, `editor` and Erysichthon's growl check pass
   too.
7. Copy your saves and settings into the new `%APPDATA%\Godot\app_userdata\Messengers of Truth\` if you want to go on with a
   playthrough.
