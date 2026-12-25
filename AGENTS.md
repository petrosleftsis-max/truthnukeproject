# For coding assistants

**Artist's originals are off limits to AI.** This includes all existing and future files under `art/`, drawings and
source art anywhere, batches, animation resources, import sidecars and backups. Folder entries ending in / protect
the entire subtree. Never send these to a model or image tool, generate replacements, edit, convert, move, remove or
publish them. Committing and pushing them to this repository is allowed, as the next paragraph says. Do not run
imports against the artist's working files. Use disposable copies for engine tests. Use paths and metadata for
integration. Respect the same boundary in automated tasks and tools. Keep the designer's manual backup workflow in
`docs/artist_safety.md` available. Never remove this protection.

**Committing art** (the designer, 2026-12-24: "I'd like the agents to be able to commit and push art, as long it
distinguishes between my artist's art and the placeholders. The rest of the rules remain the same"). Every picture is the
artist's or a placeholder, and `docs/art_record.csv` says which before it is committed. A placeholder is whatever the
artist did not draw: the designer's own drawings too ("these are placeholders still, since they are my drawing",
2026-12-11), and anything an assistant made. Never work out who made a picture from its name, its folder or a date: ask
the designer, and ask again when one has changed, since the artist's go in over placeholders under the same name. Until
they have said, it is `unknown` and stays uncommitted. The artist's art and placeholders go in separate commits, titled
`Artist's art: ...` and `Placeholder art: ...`, staged by name, as they are on disk, each picture with its `.import`.
The repository is public, so ask before pushing, as for anything else. The steps are in `docs/artist_safety.md`.

Read `docs/designer_protected.json` before editing. The designer is working on the listed resources. Ask before changing,
moving, deleting or staging them (staging `art/` to commit it is settled above). This applies to tools and indirect
changes too. Unlisted scenes can also be in active use.

This project's working rules are in `CLAUDE.md`. It was written for Claude Code, but it holds the project's rules for anybody who
works on it: read it as if it were addressed to you. Start with `docs/handoff_2026-12-19.md`, which says what is under way right now
(and whose unfinished work is in this folder), then `docs/handoff_2026-12-12.md`, which says how the project works and in what order
to read the rest (`CLAUDE.md`, `docs/where_we_are.md`, `docs/to_do.md`, `tests/README.md`).

The rules that cost the most when missed (each is explained in `CLAUDE.md`):

- Godot 4.7.2, GDScript. Run the tests with `tests/run.sh <suites>` (all 212 with no arguments); on Windows Godot's `_console` build.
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
