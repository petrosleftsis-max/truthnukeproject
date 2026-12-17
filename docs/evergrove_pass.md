# The Evergrove technical pass

The designer's brief of 2026-12-16, "Evergrove Demo Technical Development Pass", done by Claude in batches that are each tested and
committed. This document is where it stands: what is done, what is left, what waits on the designer, and the next batch, so the work
can be picked up after a break. Keep it current at the end of every batch.

Roles, from the brief: the designer decides design, story, balance and layouts; the artist makes the art; ChatGPT does design reasoning
and documents; Claude does technical work; Codex does the interface, UX, accessibility presentation and Truth Studio. Nothing in this
pass decides what happens in Evergrove or changes its map (`maps/evergrove.tscn` is the designer's and is not touched). Numbers and
words of Claude's are PROPOSAL, in `docs/design_status_ledger.csv` and `docs/wording_2026-12-10.md`.

## Where it stands

| # | Batch | Brief | State |
| --- | --- | --- | --- |
| 1 | Audit of what exists | all | Done 2026-12-17 (below, "What was there") |
| 2 | The story changing a place | section 2 | Done 2026-12-17 |
| 3 | Creatures' routines, reactions and performances | section 3 | Done 2026-12-17 |
| 4 | Sequences and cinematics, the Evergrove arc's tools | section 4 | **Next** (begun: `exploration/Staging.gd`, untested) |
| 5 | Erysichthon: technical defects fixed, design concerns reported | section 7 | To do |
| 6 | Reliability: previews against what happens, exploration | section 6 | To do |
| 7 | Sight and sound for Evergrove, performance, stability, the export | sections 5 and 8 | To do |
| - | Tall objects, depth and the artist's specs | section 1 | A separate session: trees in parts (`a209f46`), tall things as painted (`f9f6a77`) |

## What was there (the audit)

- **Flags drive the world.** `Campaign.flags` is saved and crosses the network. OnlyWithFlag kept a node only with (or without) a flag,
  on maps only. Spawns have their own flags in fights. Quest steps come about by a flag, a clue, an item, a fight or another quest.
- **Things that changed a map while it was played**, each with its own partial re-read of the ground: BreakableWall and StealthDoor
  (broken by flags), the sluice (SluiceKeeper, which already took the view to look), MapElements (fire, ice), ShiftingRoom (layouts),
  a fight's `break_tile`. No general way to change a place existed.
- **The ground is read in many places**: the map's blocking and climbing, StealthSight's copy for guards, Actors' route grid (built
  once), HiddenPlaces' copy and its rooms (found once), LightMap and LightView, DepthView, and in a fight `_SightGrid`, heights, water
  and breakables. Before this pass most changes re-read only some of them.
- **No hunger clock outside a fight.** Starving is Erysichthon's rule inside his fight. Nothing on a map counts time against the
  party, so the brief's "no hunger timer" needed nothing taken out; every change waits on something the party did.
- **Creatures** (for batch 3): Guard (beats, errands with moods, shifts by Hours, chats, a watch's suspicion and alarm), Roamer,
  MapLife (birds, rats, a cat, grass, chatter), Overheard, TalkingThing, Actors (moved by conversations), SpeechBubbles.
- **Sequences** (for batch 4): Actors' and Campaign's conversation commands (bubbles, time passing, the calendar), FightCards (openings,
  boss reveals, closings), the camera's glides, lean and punch, MoveFeel's slow motion, a fight's cues and phases, the last lunge, the
  result screen.

## Batch 2: the story changing a place (done 2026-12-17)

**Built.** The designer places these; nothing is placed on any map.
- `MapChange` (`exploration/MapChange.gd`): waits on a flag, clue, fight or quest, undone by a flag. Paints its TileMaps over the map's
  tiles, brings what is under it, takes things away and breaks walls and doors. Seen happening with the party there (the view goes
  to it, everybody held, the tiles spreading out with dust, shake, sound, the artist's animation, a line in the log); simply so on
  arrival. A fight on the same terrain has the same ground, and a change in the terrain can come about at a moment of a fight (a
  boss's phase, a part broken).
- `ViewShots` (`exploration/ViewShots.gd`): the map's camera taking shots in turn, holding everybody while it looks. Batch 4's
  camera commands are to use it.
- `ExplorationScene.ground_changed`: one call that reads everything about a map's ground again and moves anybody off ground that
  closed. `Combat.ground_changed` does the same in a fight.
- `MapChangeCheck` (`exploration/MapChangeCheck.gd`): every state a map's changes can be in, checked for anything that could no longer
  be walked to (softlocks).
- `QuestPart.conditions_met`: quests and map changes read "comes about by" the same way.
- The sound bank's `map_change` slot, a stand-in until filled.

**Fixed on the way.**
- A grate placed as a SmallGap (Alithia's familiar's way through) was lost whenever the map read its ground again: a barrel smashed,
  a sluice turned, a room shifted.
- The shifting archive room did not tell guards' sight, routes or the hidden rooms that it had shifted. It uses `ground_changed` now.
- OnlyWithFlag on a fight's terrain was ignored. It is honoured now (no map used one there, so nothing changes yet).

**How to use it:** [map_changes.md](map_changes.md). Technical summary: CLAUDE.md, "The story changing a place".

**Automated results.** Suite `mapchange` (new): a map made with and without the flag; the change coming about with the party there,
whoever stood where a wall came moved off it, and undone; seen happening (everybody held while it spreads, then let go); a guard
brought and one taken away on a watched map, and the same on coming back; a fight's terrain with the change from the start, an
OnlyWithFlag there, and a cue's change landing after the move with whoever stood there carried off; grates kept; and the check
finding a goal shut away in exactly the states that shut it. Also run: every other suite but `net` (see "Test runs" below).

**Manual checks for the designer** (also in `docs/to_do.md`): watch a change happen on a scratch copy of a map, leave and come back,
fight on its ground, undo it.

**Limitations.** Tiles painted beyond the part of the map already painted get their light and shade only from the next time the map is
made. Water painted mid-fight is walked and waded, but brings no WaterPatch or ice. Alithia's familiar is not moved out of new walls.
A change in a guard's sight does not alarm him. A cue raised mid-blow waits for the move to end.

**Waiting on the designer.** Where and when Evergrove changes (their placement). The feel numbers (ledger rows of 2026-12-17). Whether
a change happening in a guard's sight should alarm him.

## Batch 3: those who live here - routines, reactions, performances (done 2026-12-17)

**Reviewed first.** Guard (moods, errands, shifts, chats), Roamer, MapLife, Overheard, TalkingThing, Hours, HiddenPlaces, Actors and
the dialogue commands. Guards keep everything they had; what was missing was somebody who is not a guard, a routine anybody can be
given, and a scene played out by several of them. So two kinds of node were added and the Guard taught to follow the same routine.

**Built.** The designer places these; nothing is placed on any map. [The guide](creatures.md).
- `Inhabitant` (`exploration/Inhabitant.gd`), a placed fight underneath: peaceful, neutral or hostile, changed by flags; talked to or
  fought; drawn as a creature's figure, its encounter's first foe, or a placeholder; reacts to seeing the party (watches, greets,
  flees, comes for them and calls others); can be kept from being attacked from the map (Struck Starts Fight).
- `Routine` and `RoutineStep` (`exploration/Routine.gd`, `RoutineStep.gd`): steps in order (go, face, pose, say and be overheard, use a
  door, lamp, light or animation, a sound, set a flag, start a fight, hide, stay, wait for a flag, meet others), each step and each
  routine by the story's conditions and the hour. Under a guard, his beat.
- **Performances**: a routine played only when called (`do Actors.perform("name")` in a conversation, which waits for it, or a
  flag), everybody in it together, the party held and the view following them, never played twice; both machines play it.

**Fixed on the way.**
- An Hours with an Elsewhere set its node's position every second, so nobody under one could walk anywhere; it moves it only when
  the hour changes now. It also showed a placed fight already won again at its next hour.
- The new classes of batch 2 and this one were named directly by the map, fight and guard scripts. A game run from the Project
  Manager after a pull (before the editor scans) would have failed to compile them and opened no map at all. They are reached by
  their paths now, and the rule is in CLAUDE.md; checked by running a copy with them struck from the class cache.

**Automated results.** Suite `routines` (new): a routine walked step by step and round again, lines said and overheard, a door used,
two meeting and a flag waited for, the story and the hour choosing the routine, the interact key by disposition, each reaction to
the party, a performance (two together, the party and a bystander held, played through, not replayed, by a flag, from a
conversation, a performer taken away, the map left in the middle of it), a guard's routine as his beat, a conversation walking
somebody and letting them go, and somebody moved off ground that closed under them. See "Test runs" for the rest.

**Manual checks for the designer** (also in `docs/to_do.md`): place one with a routine on a scratch copy of a map, try each
reaction, and play a performance from a conversation.

**Limitations.** An inhabitant sees the party by distance and walls only (not light, disguises or stealth, which are the guards'). It
does not react to bodies, noises or a change happening; guards still do all of that. Several performers walk to their marks but do
not keep a formation on the way. A routine's sound is heard only near the party (MapFeel).

**Waiting on the designer.** Who lives in Evergrove and what each does (their placement). The chapel's reenactment, written with
these tools. The feel numbers (ledger rows of 2026-12-17). Whether peaceful inhabitants can be attacked from the map.

## Next: batch 4, sequences and cinematics

Begun: `exploration/Staging.gd` (fades, a flash, letterbox bars and a frozen, drained picture, on a layer under the balloon),
not yet wired or tested. Still to build, on ViewShots and Actors rather than beside them: conversation commands for the camera (to a
node or tile, zoom, follow, shake, back), the Staging layer's commands, poses and animations, sounds, waiting for a MapChange or a
performance; lines in a fight on cues and phases; a boss's own death sequence (self-consumption); the frozen ending with voices whose
speaker is not named. Then interruption, input while a sequence plays, saving and loading in the middle of one, and what plays only
once. Suite and guide as before.

## Later batches

- **5. Erysichthon**: technical defects only, fixed; design concerns written up apart. No redesign or rebalance.
- **6. Reliability**: look for previews that disagree with what happens; exploration's edge cases.
- **7. Sight and sound, performance, stability, export**: the 19 areas of section 5 for Evergrove, visual noise and the artist's
  control; frame time on Evergrove; the export and the release check. Found on the way (2026-12-17): the release check fails
  because the Truth Studio editor plugin (`addons/truth_studio/plugin.gd`, since its own commit) names two files a release leaves
  out (`data/quests/try_oil.tres`, `dialogue/quests_stage.dialogue`). Nothing of this pass caused it; the likely fix is leaving the
  editor plugin out of the release presets, which is Codex's addon and the designer's call.

## Test runs

- 2026-12-17: `mapchange threads wander sluice towndemo stealthkit stages`, all pass. Every suite but `net` (189): 188 pass; `audio`
  failed only because its list of slots left empty on purpose did not have the new `map_change` stand-in, which it has now, and passes.
- 2026-12-17, batch 3: `routines` until it passed (85 checks), with `audio wander guardlife stealthkit stealthworld towndemo mapchange
  sentries alarm`, all pass. After the new classes were reached by their paths: `routines mapchange guardlife stealthkit stealthworld
  wander towndemo sentries alarm stages erysichthon threads sanity`, all pass; `release` fails only as said under "Later batches".
  And a copy run with MapChange, Routine, RoutineStep and Inhabitant struck from its class cache, as a game run from the Project
  Manager after a pull would be: every script compiled, a map opened, a routine was chosen.
