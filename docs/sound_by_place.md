# Giving a place its own sound

A **SoundArea** is a rectangle of a map with a sound of its own: a wood, a stream, a street. Add the node to the map, put it on the
top left tile of the place, and set **Size Tiles**. The editor draws its outline.

## What it can do

| Field | What it does |
| --- | --- |
| Ambience | What plays quietly while the party is inside, fading in and out: Wind, City, Drips, Dream, Leaves or Water. Each is a slot in the sound bank (`audio/sound_bank.tres`, group Wandering), with a stand-in until you fill it. |
| Sound | A sound of this place's own, in place of the Ambience's. Any file: one with no loop set goes round by itself. |
| Louder Db | How much louder than the others. Below 0 is quieter. For recordings that are not all as loud. |
| Heard From Tiles | How many tiles outside it can be heard from, louder the nearer. For a stream, a fire or a forge. 0 is only inside. |
| In Fights Too | It goes on in a fight on this map's own ground. |
| Surface | What steps sound like there: Stone, Wood, Grass, Earth or Leaves. |
| Now And Then | Single sounds, one of which is heard every so often from somewhere in it: a bird, a branch, a far bell. |
| Seconds Between | The least and the most seconds between two of those. 0 and 0 is the usual, 12 to 40. |

**By day and by night.** Put an **Hours** node under a SoundArea and it is only there at those hours. Two on the same ground, one
with Hours for the day and one for the night, make a wood of birds by day and of crickets by night.

**Several at once.** Areas may lie over each other. Their sounds play together, and the first one with a Surface says what is
underfoot.

## What a tile sounds like by itself

Instead of laying areas, a TileSet can say what each tile is underfoot. Add a **Custom Data Layer** to it named `Surface`, of type
String, and write `stone`, `wood`, `grass`, `earth` or `leaves` on a tile. A SoundArea over it still has the last word. No TileSet
has this layer yet, and it changes nothing until one does.

## Using your long recordings

The 39 long files in `audio/ambience/` are kept out of the project on purpose, since they are 3 GB. To use one:

1. Add a line for it to `tools/sfx_list.txt`: `../../ambience/forest_crickets.wav world/forest_crickets.wav`
2. Run `powershell -ExecutionPolicy Bypass -File tools/place_sfx.ps1 -Only forest_crickets` in the project's folder. It copies the
   file and imports it.
3. Choose `audio/sfx/world/forest_crickets.wav` as a SoundArea's Sound.

In the game a recording takes about an eighth of its file: `forest_crickets` is 30 MB on disk and 4 MB in a build. By their names,
some that may suit Evergrove are `mystic_forest`, `forest_crickets`, `body_of_water`, `bonfire` and `windy`.

## What was wrong before

A sound file with no loop of its own was silent, or played once and stopped, in every slot that is meant to go on and on: rain, wind,
birds at dawn, crickets at night, the ambiences, the bed under a roof. Those slots are all still empty, so nobody had heard it.
Fixed on 2026-12-25: `GameSounds.looped` makes any sound go round.

Everything here is an assistant's (2026-12-25), and PROPOSAL: the names, how loud (-16 dB, and -12 for Now And Then), how long the
fade (1.5 seconds), how far (9 tiles at most for a Now And Then sound). In code: `exploration/SoundArea.gd`, `audio/Footsteps.gd`,
`audio/GameSounds.gd`. Suites `wander` and `audio`.
