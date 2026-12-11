> The text of the artwork audit of 2026-12-11. Its pictures (contact sheets, copies of the art, photographs of the game) are in the ZIP made with it, `artwork_audit_2026-12-11.zip` beside the project folder on the machine it was made on (not in git, 106 MB); paths below under `contact_sheets/` and `references/` are inside that ZIP.

# Artwork audit - Messengers of Truth, 2026-12-11

What the game shows, what it asks for and has not got, and what stands in meanwhile, for the artist and for whoever prepares her
production guide. Made from the project at commit `71e1908` by reading its files and running the game: every picture and slot was
read from the data and the code, the game was played in windows to photograph what it draws in code, and the documentation was
checked against both. No artwork was made or changed for this audit; the art files here are copies.

## What is in here

| File or folder | What it is |
| --- | --- |
| `artwork_inventory.md` | The inventory, readable: scope, how to read it, counts, then every row by priority and category |
| `artwork_inventory.csv` | The same 654 rows with every field in full (UTF-8, comma-separated, one header row) |
| `discrepancies.md` | Where `docs/art_slots.md`, the folders' READMEs and the release check disagree with the game |
| `unverified.md` | What could not be rendered or checked, and who-made-what that git cannot tell |
| `release_report.md` | The game's own release check, run 2026-12-11 (its picture list is incomplete: see `discrepancies.md`) |
| `project_docs/` | The project's own documents about art slots, sizes, shine masks, the Chapter I dungeon's draft and Erysichthon, as they stand |
| `contact_sheets/` | Pictures side by side (below) |
| `references/existing_art/` | Copies of the art files in the project, by kind (PNG, unchanged) |
| `references/screens/` | Photographs of the game running (JPEG), by subject (below) |

## The CSV's columns

`id` (PC party, EN creatures and summons, OB things in a fight, IC icons, CN conditions, FX effects, TR terrain and architecture, MP
things on a map, UI interface), `priority`, `category`, `asset`, `represents`, `where_it_appears`, `current_path` (in the project),
`status` (original, temporary, borrowed, missing, programmatically drawn - see the inventory's "How to read it"), `made_by`,
`size_frames_layout`, `integration` (replace the file / assign in the Inspector / programmer needed), `in_build` (public, playtest,
future), `creature_type` (party, enemy, player summon, object), `uncertain_or_may_change`, `references` (paths inside this ZIP),
`notes`.

## Priorities

| Priority | Meaning |
| --- | --- |
| P1 now: Chapter I dungeon | Shown by the Chapter I dungeon or the public build, with no finished art. The first batch. |
| P2 Chapter I, second wave or optional | Shown in Chapter I but secondary, or waiting on a design question |
| REVIEW | Original art in use; not assumed to need redrawing - the designer decides |
| OPTIONAL | Drawn in code and working; a picture would need a programmer to add a slot, and only if wanted |
| P3 later chapters or future content | Past level 18, or not yet playable (the card game, the pictures) |
| KEEP | Finished and in place, or kept by the designer's decision (the Mimic) |
| LOW / DEFERRED / UNSET | Kindled Hound (awaiting design), Illusory Dragon (endgame), Phantom Soldier (the designer to place) |
| EXCLUDED | Carrion Heap, Tainted Carrion, the experimental enemies, for now the human factions, and the Bait Keg (nothing uses it now) |
| UNUSED / TOOLING | Files nothing shows; the editor's own icons |

## Contact sheets

- `animation_matrix_existing_vs_missing.png` - who has which animation, its frame count and size, and what is missing. Start here.
- `animation_<who>_<animation>.jpg` - every frame of every animation, for the four, the six original creatures, Erysichthon and the sparkle.
- `creatures_stills.jpg`, `portraits_conversation.jpg`, `objects_intact_and_destroyed.jpg` (standing on the left of each sheet, broken
  on the right), `effects_terrain_ui_existing.jpg`, `tileset_numbered.png` (each tile's column_row, for the 2.5D slots and the
  inventory's TR rows).
- `icons_p1.jpg`, `icons_p2.jpg`, `icons_review.jpg`, `icons_p3.jpg`, `icons_unused.jpg` - every move and item icon by priority, with
  its id, status and who uses it; `icons_shared_or_duplicated.jpg`; `icons_all_by_origin.jpg` (grouped by when and how each was made).
- `effects_drawn_in_code_part1.jpg`, `_part2.jpg`, `element_bursts.jpg`, `projectiles.jpg`, `ground_marks.jpg`,
  `conditions_on_the_figure.jpg` - what the code draws for moves and conditions, photographed mid-effect.
- `erysichthon_moments.jpg` and `erysichthon_<moment>_sequence.jpg` - his fight: the opening and reveal, drained health, a devoured
  spell, the tongue, claws on an ally and on a tree, eating from a tree, a gulp, heaving up, the belly torn, reeling, a phase
  beginning, Feast, beside a Gnawer.
- `maps_overview_and_near.jpg`, `map_things_part1-4.jpg` - every map whole and near the party; each kind of placed thing, framed.
- `fight_boards.jpg` - thirteen fight boards: the opening card, deployment, the HUD, near, the whole board, the middle.
- `interface.jpg` - the title screen, its Play and Credits, the map's HUD, Journal, map screen, character sheet (four pages),
  inventory, pause menu, a conversation with Cyrus's face, the calendar (a month, the weathers), a store, the glossary, the fight's
  HUD, the danger view, the skill panel, the quick time, the card game's first screen; dated earlier shots of the work board, the
  chapter account, the quests page, a rest spot, the enemy codex and sheet, a Steal's marks, picking up from the ground.
- `dark_elements_town_earlier_shots.jpg` - earlier shots, dated: the dark's looks (2026-12-04), ice, fire, water draining, wind,
  caltrops (2026-12-10 and 11), the town's cracked wall and lamps (2026-12-03).

## Screens (references/screens)

| Folder | What |
| --- | --- |
| `13_effects_drawn_in_code` | `fx_kind_<kind>_30` and `_65` (each MoveFeel effect at 30% and 65% of its time), `fx_burst_<element>`, `fx_flies_look_<look>`, `fx_flies_style_<style>`, `fx_ground_mark_<mark>`, `fx_condition_<condition>` |
| `14_erysichthon` | `boss_<moment>_<frame>` in order; `earlier_2026-12-11_*` |
| `15_maps` | `map_<map>_overview`, `_near`, `_overview_day` / `_night` (the Town Demo), `map_<map>_thing_<kind>_<n>` |
| `16_interface` | `ui_*` (this run), `earlier_<date>_*` |
| `17_fight_boards` | `fight_<board>_opening_card`, `_deployment`, `_hud`, `_near`, `_overview`, `_mid` |
| `18_dark_looks_2026-12-04`, `19_elements_and_weather_2026-12-10`, `20_town_details_2026-12-03` | Earlier shots, dated; small things may have changed since |

Shots marked `OLD_ERYSICHTHON` show him as the top-hat placeholder he was before the designer's drawing; they are there for the
interface around him.

## Notes for whoever reads this next

- The scope rules and the Chapter I context are at the top of `artwork_inventory.md`. The narrative notes are context only: they
  are not designs, and nothing beyond them is canon.
- Nothing here is a requirement on its own: priorities are this audit's reading of the designer's instructions, and every size the
  code does not enforce says so.
- The windows used to photograph the game were 1280 x 720; the game scales to any window.
