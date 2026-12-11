# What could not be rendered or verified - 2026-12-11

## Who made what

- **567 files in the project's first commit (2026-10-08)** carry no author: the four characters' animations and colour pictures,
  Cyrus's conversation faces, the six original enemy figures, the tileset, the title screen's background, the app icon, the sparkle,
  the editor icons and the first 39 icons. Listed as "unknown: in the project's first commit". Presumably the artist's and the
  designer's; only they can say.
- **79 icons added 2026-10-16 and 2026-10-24** are the original icons recoloured or recombined, often with a coloured tab in a corner.
  Listed as "probably derived from the originals by Claude"; git records the commit, not how each picture was made.
- **59 round "medallion" icons added 2026-11-06 and 2026-11-07** are listed as Claude's placeholders, from the commit messages ("A
  placeholder icon of its own for each of the new moves"). Not checked file by file.
- **The objects' placeholders** (Bait Keg, Carrion Heap, Tainted Carrion, Bell, the broken half of the Powder Keg) and
  `art/placeholders/stand_in.png` look like Claude's (plain vector shapes, added while placeholders were being made); the stand-in is
  Claude's by its commit. Not confirmed picture by picture.

## Not rendered

- **Animations that do not exist** (`prone`, `dead`, `dead_<element>`, `belly_torn`, the condition and weather poses, Erysichthon's
  `walk`, `attack`, `skill`) cannot be shown. What stands in for them is partly shown: a condition's tint and ring on a figure
  (`references/screens/13_effects_drawn_in_code/fx_condition_*`), Erysichthon doubling over by squash and stretch
  (`14_erysichthon/boss_belly_torn_*`). A figure lying prone or falling was not captured.
- **Weather and sky effects** were not shot in this run: rain, snow, sleet, hail, sandstorm, blizzard, ash, aurora, rainbow, eclipse,
  lightning, fireflies, birds' shadows, leaves and petals, ground mist, reflections. The earlier shots in
  `19_elements_and_weather_2026-12-10` and `18_dark_looks_2026-12-04` show some of them (fog, snow, night, ice, fire, the wind's
  banners), dated, and may differ in small ways from the game now. The calendar's weather glyphs as the code draws them are in
  `16_interface/ui_calendar_weathers`.
- **Tether threads, Dancing Lights, Daylight and the other zones' tints, the danger view's stripes, illusions (Phantom Wall,
  images), the familiar on a map, False Ground, the target picker (several on one tile), the reaction prompt, a party member's
  fallen card, FightCards' shatter at full size, the stealth bar and guards' meters while hunting, hacking boards, point-and-click
  pictures**: not shot in this run. Some show in passing in the fight-board and map shots.
- **The card game** is shown only at its first screen (choosing who hacks); its fights, map, shop and events were not shot. It is not
  in the public build and is still being designed.
- **Map things**: each placed node of a kind was framed where it stands (`15_maps/map_<map>_thing_<kind>_<n>`), two per kind per map.
  A thing drawn only when found, lit or near the party (a HiddenMark in the dark, a concealed trap, a WallNote's text) may show as
  empty ground there.
- **The title screen** was shot with the playtest build's buttons; the public build shows only Play, the saves, Arena Mode, Options,
  Credits and Exit.
- **Screens** are 1280 x 720 windows saved as JPEG (quality 92) to keep the ZIP small; the art files themselves are copied unchanged.

## Not settled

- **MapLife's CHATTER kind** - the code would look for `art/fx/chatter.png` as it does for the other kinds; whether chatter draws a
  picture at all (rather than speech) was not traced.
- **The 25 GIFs of Prometheus's idle** - probably not in an export (Godot imports no GIF), but no export was made in this audit to
  check.
- **Sizes for things with no art yet** (equipment, path and passive icons, clue pictures, familiar forms, condition figure pictures):
  the size given is what the neighbouring art uses or what the code draws at, not a requirement the code enforces. Pictures are
  scaled to fit everywhere checked.
- **Frame counts** for new animations: the code plays any count; the counts in the inventory are what exists now.
- **The Chapter I dungeon's own maps (1 to 5)** are not built, so their tiles, props and lighting cannot be listed beyond what the
  existing tileset and slots provide. The beat chart is a draft (PROPOSAL).
- **Which moves are Chapter I's**: worked out from the data (skills with Required Level up to 18, spells of the first three gates,
  no path moves, plus the production creatures' moves and the Travelling Merchant's, the laboratory kit's and Erysichthon's stage's
  items). The game's progression sheet names moves differently and was not used.
- **Whether the party's 192 x 192 animations need redrawing or only re-exporting at 384 x 384**: depends on the artist's sources.
- **Whether the original tileset and the first icons are to be redone**: marked REVIEW, the designer's call.
