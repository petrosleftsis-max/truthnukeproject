# Moving to another computer

What GitHub keeps is everything committed and pushed. This list covers everything else the project needs. It was written on
2026-12-18 and brought up to date on 2026-12-24, for the move back to the designer's other computer. Copy things across; don't
move them. Keep the old computer's copy until the new one runs the game and the tests.

## 1. Before you leave this computer

On 2026-12-24 everything in the working copy went onto GitHub's `main`, at the designer's word: Codex's unfinished interface and
Truth Studio work, the Evergrove map and its Auvren tileset, the Rotten Fruit's re-save and three Arena playtest logs. Later that
day the artist's two terrain pictures went too, `art/terrain/auvren.png` and `art/terrain/tile map overlay evergrove.png`: assistants
may commit art now, marked as the artist's or a placeholder (`docs/artist_safety.md`). The branch `hiding-places` matches GitHub.
**Pull before opening the Evergrove map or its Auvren tileset.** Without `auvren.png` the tileset does not load. Saving the map then
drops its link to the tileset, and saving the tileset drops its link to the picture. `git restore` brings back either file.

Two things stay off GitHub:

- **`project.godot`'s change**: the editor turning Truth Studio on, and listing the quests stage's dialogue. Leave it out of
  commits, and turn the plugin on again on the new computer (Project Settings, Plugins).
- **`.codex-attachments/`**: the prompt the designer gave Codex for Evergrove. Git ignores it, since the repository is public.
  Copy it across if it is wanted there.

Codex planned to finish Truth Studio and look into Godot's cleanup warnings on 26 December. If that is set up in Codex on this
computer, it runs here, not on the other one.

## 2. What to copy that GitHub does not hold

| What | Where it is now | Size | Why it matters |
|---|---|---|---|
| The designer's sounds and the ambience | `audio/sfx/New folder/`, `audio/ambience/` | 245 MB, 3.0 GB | The sources. `tools/place_sfx.ps1` puts the sounds where the game uses them, and imports them. |
| The placed sound effects | `audio/sfx/moves`, `fights`, `world`, `menus` (`*.wav`) | 208 MB | Without them the game plays silent. Rerunning `place_sfx.ps1` from the sources does the same. |
| The music | `audio/music/*.wav` and their `.wav.import` | 120 MB | Three tracks. Without them fights are quiet, and the `gear` and `editor` suites fail. |
| The artist's backups | `Messengers of Truth - Art Backups` beside the project folder | 17 MB | Verified, dated copies of `art/`, made by `Save Artist Work.cmd`. Keep the second copy on a separate drive too (`docs/artist_safety.md`). |
| The artwork audit | `artwork_audit_2026-12-11.zip` beside the project folder | - | `docs/to_do.md` refers to it. |
| Export settings | `export_presets.cfg` in the project folder | small | Ignored by Git. No need to copy it: the same presets are kept in `tools/export_presets.cfg`, and `tools/release.sh` takes them from there. |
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

1. On a computer that has the project already, look at `git status` there first: commit or set aside anything left from
   before, then `git pull`. Anywhere else, clone it. Check `git log` against GitHub.
2. Put the audio back (the copied folders, or `tools/place_sfx.ps1` from the sources).
3. Import once with the editor closed: `tools/import_project.sh`, in Git Bash. Then open the editor and let it finish.
   Godot itself can crash in the middle of a first import, while it saves the fonts (one try in three on the laptop, two in
   sixteen on the other computer). The script starts it again until it is done, and says if anything was left out.
   If you run the game too early, its window now says that this copy is not ready to run, in place of a black screen.
4. Turn Truth Studio on again (Project Settings, Plugins), and keep `project.godot`'s change out of commits.
5. To build, copy `tools/export_presets.cfg` to the project folder as `export_presets.cfg`. `tools/release.sh` does it by itself.
6. Run every suite: `tests/run.sh`. With the music and sounds in place, `gear`, `editor` and Erysichthon's growl check pass
   too. `net` now waits up to four minutes for the second game to start, which took 45 seconds on the laptop.
7. Copy your saves and settings into the new `%APPDATA%\Godot\app_userdata\Messengers of Truth\` if you want to go on with a
   playthrough.
