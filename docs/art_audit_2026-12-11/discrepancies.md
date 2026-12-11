# Where the documentation and the game disagree - 2026-12-11

Found by reading the project's files and running the game, against `docs/art_slots.md` (the artist's list of slots, in the project),
`docs/depth_on_maps.md` part 4, the folders' own READMEs and `release_report.md` (the release check's list of what is missing,
included here as run on 2026-12-11). Each says which is right, as far as could be checked. Copies of those documents are in
`project_docs/`.

## The release check's list of missing pictures is far from complete

`docs/art_slots.md` ends: "`tests/run.sh release` writes the list of what is still missing". Its "Pictures still to draw" lists 23
files (13 in `art/fx/`, 5 of Erysichthon's, 5 of the drain's). It finds only a path written out in full in a script. Not on it:

- the 2.5D slots the code builds a name for: `wall_face.png`, `face.png`, `face_<column>_<row>.png`, `top_<column>_<row>.png`,
  `object_<column>_<row>.png`, `waterline.png` (art/terrain/depth/);
- what lives on a map, named from MapLife's kinds: `birds.png`, `rats.png`, `cat.png`, `grass.png` (and see `chatter` below);
- the calendar's 17 weather pictures (art/ui/weather/);
- conversation portraits for anybody but Cyrus (named after the speaker);
- every Inspector field: the card game's 84 looks (`data/card_looks.tres`, all empty), the 70 condition marks and their figure pictures,
  70 passive icons, 27 equipment icons, 12 path icons, 8 clues, 4 familiar forms, each DepthPiece's Picture, the pictures of map things;
- missing animations (`prone`, `dead`, `dead_<element>`, `belly_torn`, the condition and weather poses), which a SpriteFrames lacks
  rather than a file.

`artwork_inventory.csv` has all of them. The release check itself is right about what it does check.

## art_slots.md

| What the document says | What the game has | Which is right |
| --- | --- | --- |
| "An item's own [icon] goes in its Icon ... 256 x 256" (section 1, Items) | Every icon in the game is 64 x 64 (179 files), and the same document gives Caltrops' icon as 64 x 64 | 64 x 64 is what exists; a larger picture would also work (it is scaled), but nothing is drawn at 256 |
| "Mimic and Priest at 384 x 384" | Only their `attack` and `skill` frames are 384 x 384; their `idle` and `walk` are one 192 x 192 still | The game: the 384 frames are just two of the four animations |
| "Six have a drawing ... Barbarian, Bomber, Caster, Ranger ... Mimic and Priest" | All six are one top-hat figure ("dapper guy") recoloured: each creature's folder has its own recoloured copy of a 7-frame `dapper_guy_skill` set, used for both `attack` and `skill`, and one still for `idle` and `walk` | Both, but the document does not say they are one figure. Matters for the Mimic, whose art is to be kept: it is that figure in purple |
| Alithia: "she has no `skill`" | Her SpriteFrames has a `skill` animation, which plays her 35 attack frames | The game, in effect: she has no skill frames of her own, but the slot is filled |
| Prometheus: "he has no `attack`" | His SpriteFrames has an `attack` animation, which plays his 39 skill frames | As above |
| (not said) | No move of Alithia's or Prometheus's asks for `attack`; theirs plays only on Break Free, the secondary action of anybody held. Cyrus's plays on Gun; Enfina's on Greatsword Attack, Breakthrough, Grab and Hurl. Every other move asks for `skill` | The game |
| Thirty-four of the 88 items share `consumable__skill.png` | 34 items and 3 skills use it (37) | Both; the document counts items only |
| (not listed) shine masks | `docs/shine_masks.md` describes a `_shine` mask beside each frame (shiny, metal, cloth in the wind); none exist | Missing from the slot list |
| (not listed) the familiar | `data/familiars/` (Rat, Cat, Raven, Arcane Eye) have empty Sprite Frames and Texture; the familiar is drawn in code | Missing from the slot list |
| (not listed) equipment, paths, passives, clues | Each has an Icon field; all are empty | Missing from the slot list |
| "What is found on a map: the Picture or Texture of a WallNote, Stash, HiddenMark, Ladder, FloodPatch, RestSpot, TalkingThing, DreamLamp, Rehearsal or DreamWake" | Also: a HidingSpot's Look, and any Interactable's Texture or Sprite Frames (the sparkle is the only one drawn) | The list is incomplete |
| "Everybody else borrows one of these" (the borrowing table) | Matches the data exactly (checked creature by creature) | Both |

## The slots' other documents

| Where | What it says | What the game has |
| --- | --- | --- |
| `docs/depth_on_maps.md` part 4 and art_slots.md | The 2.5D slots: faces, wall faces, tops, objects, doors | Also `waterline.png` (`combat/DepthView.gd`: the line water leaves on a drained sluice's faces), in neither |
| `art/fx/README.md` | Lists birds, rats, cat, grass | MapLife has a fifth kind, CHATTER, for which the same code would look for `art/fx/chatter.png`; whether it ever draws a picture is in `unverified.md` |
| `art/portraits/README.md` | "named after the speaker exactly as the dialogue writes them" | Right. The dialogue writes "Cyrus Rowe:" 101 times, matching his files; one line each in `dialogue/flag_example.dialogue` and `dialogue/wander.dialogue` writes "Cyrus:" and so shows no face. Lines by "Enfina:", "Alithia:" and "Prometheus:" (one each, in the dream stage's `wander.dialogue`) would want `enfina.png`, `alithia.png`, `prometheus.png` |
| `CLAUDE.md` ("Release.GENERATED_PICTURES - add each new one") | Pictures I made are listed there for the public build to swap for the stand-in | It is empty since 2026-12-11. It only ever covered creature portraits and map stills; Claude's placeholder icons (59, added 2026-11-06 and 07), the broken powder keg's half and the stand-in are still shown in the public build. Not a bug in the list's own terms, but relevant to the question of AI-made art |

## Design and data that disagree

| What | The data | The plan |
| --- | --- | --- |
| Phantom Soldier | An image Alithia calls up (Phantom Company, the Illusory Shepherd's path, from level 24), borrowing the Barbarian's art | The dungeon's lower chapel (`docs/dungeon_demo_beat_chart.md`, map 3) has "phantom soldiers, or an illusion" as what waits in the dark. Either an enemy of that name is to come, or it is the illusion; the designer to say |
| The gatehouse cellars' sellswords and hired bows | Sellsword and Hired Bow exist (borrowing the Barbarian's and the Ranger's art) | Human factions are to be developed separately (the designer, 2026-12-11), so the dungeon's first fight has no creature design yet |
| The Gnawer | One of the four borrowing the Bomber's art | The dungeon's cistern and Erysichthon's grove both use it: a P1 creature with no design of its own |

## Files on disk that nothing uses

- `art/characters/prometheus/idle/*.gif` (25): an older copy of his idle; no file names them.
- `art/icons/cover_leap_skill.png`, `exposing_shot_skill.png`, `finisher_skill.png`: no move or item uses them.
- `art/objects/bell_icon.png`, `bell_sheet.png`: the old Bellkeeper's bell, used only by a test fixture.
- Five pairs of icons are the same picture byte for byte: Detect Magic and Intuition, Calm and Steady Heart, Suggestion and Persuade,
  Sleep and Mesmerise, Arcane Eye and Find Familiar.
- (The Cyrus portraits and the three door pictures are named by code at run time, not by any file, so they look unused to a search but
  are used.)
