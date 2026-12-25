# How fast the game runs

Every place measured takes well under the time a frame may take. A screen at 60 pictures a second leaves 16.7 milliseconds (ms) for
each, and one at 144 leaves 6.9. Measured on 25 December 2026 in a window of 1920 x 1080, on the designer's main PC (Core Ultra 5 225F, GeForce
GTX 1070), with blank pictures of the same size in place of the art.

| Place | A frame | One in twenty is over | Graphics card | Draw calls |
| --- | --- | --- | --- | --- |
| Evergrove, walking | 1.5 ms | 1.8 | 1.0 | 109 |
| Evergrove with 40 trees | 1.6 ms | 2.1 | 1.0 | 137 |
| Evergrove with 120 trees | 2.1 ms | 2.9 | 1.1 | 154 |
| Sixty-Four, fourteen figures | 3.3 ms | 3.7 | 3.2 | 296 |
| Erysichthon's fight | 3.7 ms | 3.9 | 3.5 | 271 |
| The Town Demo | 4.0 ms | 4.7 | 3.8 | 356 |
| The Light stage, which has one of everything | 6.3 ms | 11.5 | 2.9 | 338 |

A map or a fight opens in about a third of a second, and is gone from memory when it is left. The game holds 300 to 350 MB, and 250 to
340 MB of the graphics card's.

**The laptop has not been measured.** Its graphics card is the part to watch, since drawing is most of a fight's frame. To know, run the
measurement below there.

## What was slow, and why

**Trees and other pieces of depth.** Each was worked out and drawn again on every frame, wherever it was on the map. Evergrove took 1.8 ms
a frame with none, 14.5 with 40 trees and 39.6 with 120, though one or two of them were in view. Now:

- A piece the view shows nothing of is brought up to date about twice a second, and not every frame.
- A tree is drawn once. The wind and the view move its crown and bend its trunk without drawing them again.
- All pieces share one shader, where each used to have its own built as it was first seen.

**The town below, behind the Light stage.** It was 2,800 draws of the stage's 3,137, because each roof's ridge was a line among
rectangles. Rectangles that follow one another go to the graphics card together, and a line between them breaks that up. The ridge is a
rectangle now. The stage went from 14 ms a frame to 7.

**The stealth bar.** Each time it was brought up to date, it built the whole party to see who leads it, and looked up the names of about
fourteen keys in the settings. Now it looks only for the leader, and keeps the names for a second. 0.8 ms of every frame became 0.2, and
the stage takes 6.3.

## Making maps

- 120 trees cost under a millisecond, so a wood can be as thick as it should be.
- A lamp costs more than a tree. The town's fourteen take as much of the scripts' time as those 120 trees.
- What is drawn by code should keep to one kind of shape for as long as it can, rectangles best of all. One picture is cheaper still.

## Measuring again

```bash
MOT_TEST_WINDOW=yes tests/run.sh frametime
MOT_TEST_WINDOW=yes MOT_PERF="town,wood" MOT_PERF_SECONDS=10 tests/run.sh frametime
```

A window opens and goes through the places by itself, for about two minutes. Leave the computer alone meanwhile. The report is
`frametime_test_result.txt`, in the folder the run names at its end. The places are in `tests/probes/frametime_test_driver.gd`: add one there.

| In the report | What it is |
| --- | --- |
| scripts | The game's own work: every node's `_process` |
| put off | What scripts leave to the end of the frame: their drawing code, and deferred calls |
| drawing | Handing the picture to the graphics card, and waiting for it |
| graphics card | How long the card itself took |
| one in twenty over | What a rough frame costs. If this is much more than the middle one, something comes in bursts |
| stood still at | A frame of more than a tenth of a second, with the time on the clock |
| what the scripts' own turns cost | Which script to look at first |

Every number is the middle one of all the frames, so a frame that stood still does not move it.

**A frame that stands still for seconds may be the computer's.** On this one, starting any program can stall for up to a minute, and a
running game freezes with it. Those frames show 0 to 5 ms for two of the three parts and all the rest in the third, a different one each
time. A slow script is slow in the same place every time.

## Keeping it so

- After any change to how a tree is drawn, run `MOT_TEST_WINDOW=yes tests/run.sh treesame`. It draws trees the quick way and the slow way
  and compares the pictures.
- `depth` checks that a piece out of view rests, that it is as it should be when the view jumps to it, and that leaning and swaying
  draw nothing again.
- `castcost` times how long an enemy caster takes to think.
