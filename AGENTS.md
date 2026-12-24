# For coding assistants

**Artist's originals are off limits to AI.** This includes all existing and future files under `art/`, drawings and
source art anywhere, batches, animation resources, import sidecars and backups. Folder entries ending in / protect
the entire subtree. Never send these to a model or image tool, generate replacements, edit, convert, move, remove,
stage, commit or publish them. Do not run imports against the artist's working files. Use disposable copies for
engine tests. Use paths and metadata for integration. Respect the same boundary in automated tasks and tools.
Keep the designer's manual backup workflow in `docs/artist_safety.md` available. Never remove this protection.

Read `docs/designer_protected.json` before editing. The designer is working on the listed resources. Ask before changing,
moving, deleting or staging them. This applies to tools and indirect changes too. Unlisted scenes can also be in active use.

This project's working rules are in `CLAUDE.md`. It was written for Claude Code, but it holds the project's rules for anybody who
works on it: read it as if it were addressed to you. Start with `docs/handoff_2026-12-19.md`, which says what is under way right now
(and whose unfinished work is in this folder), then `docs/handoff_2026-12-12.md`, which says how the project works and in what order
to read the rest (`CLAUDE.md`, `docs/where_we_are.md`, `docs/to_do.md`, `tests/README.md`).

The rules that cost the most when missed (each is explained in `CLAUDE.md`):

- Godot 4.7.2, GDScript. Run the tests with `tests/run.sh <suites>` (all 189 with no arguments); on Windows Godot's `_console` build.
- Only what the designer approves is built. Every number or word you invent is a PROPOSAL: say so in the code's comment and in
  `docs/design_status_ledger.csv` (13 columns, append only).
- `.tres` files: never give a new `@export` a non-default value, never rename one, append to enums only, and put `script =` first in
  a `[sub_resource]`.
- No byte-order mark in any file, LF line endings. Import after adding a script or a picture and commit the `.uid` / `.import` files.
- Fight code takes every roll from `Combat.rng`; read stats through `Combat.stat_of`; never call anything "Strength" (it is Physical).
- The designer's own wording files are never rewritten; new wording goes into `docs/wording_2026-12-10.md`, each line ending "Yours:".
- Leave `project.godot` uncommitted while it carries the editor's own change. Two assistants share this folder: stage your own files
  by name, never `git add -A`, and ask the designer before pushing.
- Keep `docs/where_we_are.md` and `docs/to_do.md` current at the end of a session.
