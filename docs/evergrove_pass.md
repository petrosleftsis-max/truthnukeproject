# The Evergrove technical pass

## 20 December · superseding assignment

The designer’s new brief authorises the level 18 trial. See [implementation and playtest route](evergrove_trial.md) and [checkpoint](evergrove_checkpoint.md). Earlier release, commitment and approval instructions below refer to their dated passes. After reviewing the comparisons the designer chose A and B for normal play and authorised a restricted playtest. Wind Shot preparation remains opt-in. The checkout already contained the Batch 5, later drain and Feast field work, Caught Off Guard, Enfina, regrouping, inventory and movement changes. No duplicate implementation. Truth Studio and resource cleanup retain their separate assignments.

The first parallel pass had 188 of 196 suites passing. All 196 passed on the final combined build in one unfiltered run. The separate orchard, balance and skill reports also passed. See the checkpoint for the individual failures and the checks still requiring a player.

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
| 4 | Sequences and cinematics, the Evergrove arc's tools | section 4 | Done 2026-12-17 |
| 5 | Erysichthon: technical defects fixed, design concerns reported | section 7 | Done 2026-12-18 |
| 6 | Reliability: previews against what happens, exploration | section 6 | Working copy, Claude and Codex, 19 December |
| 7 | Sight and sound for Evergrove, performance, stability, the export | sections 5 and 8 | What needs no new art, sound or decision is built 2026-12-25 (below, "Phase 3"). The rest waits on pictures, sounds and the designer |
| 8 | The reliability brief of 24 December: reactions as standard play (phase 1), then what lasts, interrupted moves, tethers, walls and two machines (phase 2) | that brief | Built 2026-12-24 and 25 (below, "The reliability brief") |
| - | Tall objects, depth and the artist's specs | section 1 | Done in a separate session: trees in parts (`a209f46`), tall things as painted (`f9f6a77`); its wording is section 20 |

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

## Batch 4: directing a scene, and words in a fight (done 2026-12-17)

**Reviewed first.** Actors (conversations walking people about), the dialogue balloon (Skip, `[#bars]`, speakerless lines, the
speaker lit), ViewShots (batch 2), performances (batch 3), FightCards (openings, reveals, closings), the camera's glides and holds,
MoveFeel's falls, a fight's cues, the last lunge's safe moment, the result screen's closing conversations, and the network's mirrored
conversations. All of it was kept: a scene is still a conversation, and what was missing was added to Actors and to the fight, not
beside them. No new autoload, no new dialogue state.

**Built.** Tools only; not a word of the story. [The guide](scenes.md).
- The screen (`exploration/Staging.gd`, reached by its path): fade to a colour and back, a flash (the Flashes dial), bars, the picture
  frozen and drained; under the balloon, put away as the scene changes.
- Actors' directing commands: `look_at` / `look_back` (somebody, a waypoint or a tile; on a map through ViewShots, in a fight the
  fight's camera), `shake`, `pose` / `pose_behind` / `stance` (`CombatantSprite.play_pose`), `animate` / `animate_behind` (the
  artist's AnimationPlayer), `sound`, `vanish`, `wait_for_flag`, `change_place` (`MapChange.ask_now`). A skipped conversation waits
  for none of it and its walks arrive at once (`DialogueBalloon.skipping`). The view a scene held is let go of when it ends.
- Words said in a fight (`EncounterDefinition` Said In The Fight: Fight Dialogue, Said At): before the first turn, as a round begins,
  on any cue, as it ends; each once, one at a time, at the fight's safe moments, the board held, the fight's own figures and view
  directed. The result screen's closing conversations direct the fight the same way.
- A death of their own (`CombatantDefinition.death_animation`): falls by it, holds the last frame, dims, and the fight waits for it.
- Over a network the screen's staging and the rest go to the joiner (`Net.ACTORS_DOES` "staged"); in a fight only the screen and
  sounds, since the joiner's own fight goes on.

**Fixed on the way.**
- "fell:<name>" was raised only for a death proper, never for an enemy knocked out, which is how the party fells nearly everybody: a
  late arrival or a MapChange waiting on it never came. Raised for both now.
- A conversation's `walk`, `place` or `face` with no map (a fight's words, the title screen) reached for the map that had gone; it is
  warned about and does nothing now.

**Automated results.** Suite `scenes` (new): the screen faded, flashed, barred, frozen and put away on a scene change; a skipped
conversation (fades, a walk and a pose at once); the view on a map to a tile and to somebody, held, let go of by `look_back` (only its
own shot) and by the conversation's end; nothing done and nothing reached for with no map; a pose played through and back, a looping
one once round, a stance, a fall by an animation of its own, `vanish`; the artist's animation waited for, a looping one not, one
skipped to its end; sounds, refused paths, `wait_for_flag`, `change_place` bringing a change about at once; the host's directing done
on a joiner and not while a conversation of its own is up; a fight's words at the start, on a cue, as a round begins, for the fallen
and as it is won, each once and in order, the board held, its figures found by name, a missing title skipped; a death of its own
waited for; the closing conversation directing the fight. See "Test runs" for the rest.

**Manual checks for the designer** (also in `docs/to_do.md`): write a short trial scene and watch it in a window, skip it halfway; put
words on an encounter of your own; see a death of their own with a real animation.

**Limitations.** The frozen picture needs a window (headless there is none to take). Over a network, in a fight, the joiner's view
and figures do not follow the host's words, and the joiner's fight does not wait for them. `walk` and the rest of the moving are for
maps; in a fight its figures move by its rules. Nothing records how far a scene got, so a scene is played again whole after a load
unless its flag says otherwise.

**Waiting on the designer.** The Evergrove arc's scenes themselves, written with these tools. The timings (ledger rows of
2026-12-17). The words of section 22. Whether the joiner's fight should wait for a fight's words. The artist's animation for
Erysichthon consuming himself.

## Batch 5: Erysichthon, technical defects (done 2026-12-18)

**Reviewed first.** His fight end to end, as [his guide](erysichthon.md) says it goes: Vitality Devour and the floors it keeps, Chomp,
Gate Devour and its three reactions, the belly growing and torn (what it gives back, its prize on the ground, his stagger bar), Feast
and whoever it swallows, bodies inside him, Starving, his phases, the grove and the Gnawers out of it, his turn of blows, the Rotten
Fruit, his last lunge and its quick time, what he leaves behind when he falls; the `erysichthon`, `rottenfruit` and `pickup` suites;
the laboratory's runs; and what batch 4 brought to his encounter (words in a fight, a death of his own). Nothing about him was changed
but what is below: his numbers, his moves and what he does are the designer's.

**Built.** A probe, `erysplay` (`tests/probes/erysplay_test_driver.gd`; `tests/run.sh erysplay`, about five minutes, not part of a full
run), that plays both his stages out with the AI on both sides and fails on anything his rules say should never happen: a turn or a fight
that never ends (30 rounds, 300 seconds, 45 seconds with no turn), health above its most or below nothing, more drained than the floors
allow, more than two spells held or three reactions a round, Starving past its most, a stagger bar past full, a phase, a lunge or his
fall raised twice, his fall never raised, his lunge not due at a tenth of his health, anything of his left behind once he has fallen or
the fight is over. Every roll in his fight is as good as certain (every accuracy 100, no spread to damage), so a seed alone does not
change it: the first run played one fight sixteen times, the party losing in twelve rounds with him never at half his health. So each of
a stage's eight runs starts him lower (100, 74, 49, 30, 24, 12, 9 and 4 per cent of his health, taken off as a blow would be, so his
phases and his lunge come as they would) and dodges or fails his lunge in turn.

**Fixed.**
- A Resuscitate on somebody Vitality Devour had drained stood them up on a share of the whole of their most health, not of what the
  drain had left: Cyrus, drained to 22 of 86, stood up on 39 of a most of 13. A share of their most as it stands in the fight now,
  never more than it (`Combat.revive`).
- That most could come to less than nothing: the drain is a number taken off, and each Resuscitate's weakening lowers what it is taken
  off; from the third, Cyrus's was -1. It is never under 1 while they have any (`get_effective_stat`). How the two should meet is the
  designer's (below).
- "Badly hurt", a companion's line as their health falls under a third, went by the whole of their most health: drained under a third
  of it, they never said it. A third of what is left now (`lose_hp`).
- A belly torn by the blow that fells him stood him back up, idle and undimmed, at the end of whatever animation he fell by - a death of
  his own (batch 4) or a "dead" one: doubling over waits to stand him up when an animation ends, and falling did not take that back
  (`CombatantSprite._stop_everything` does now).
- His `belly_torn` animation, whose slot is in his own Sprite Frames, could never play: as the belly tears his swollen frames are on him,
  and only they were asked. Where only his own have it he is drawn as himself at once, as he would be a moment later, and doubles over in
  them (`double_over`).
- Both his stages warned at every start that "Erysichthon - who run when broken - can never get away", telling the designer to add ways
  out or have him surrender, though his Boss Immunities mean he never breaks: the warning read a creature's own immunities and not its
  passives', as the fight does (`EncounterDefinition.runs_when_broken`; the encounter editor's note the same).
- The danger view (the danger key) left out his second set of blows: from Famished it springs up to six tiles at another of the party,
  and the view showed that ground as safe, reaching only the two of Claw and Chomp. It reaches as far as a set does now, from anywhere he
  could walk to (`Combat._reach_in_a_set`, in `threat_map`). The view is only drawn; nothing in the fight or the AI reads it.

**Automated results.** `erysichthon`: Resuscitate four times on somebody drained to the floor, a heal after, "badly hurt" while drained,
the felling blow tearing his belly with a death of his own and with "dead", the warning on both his stages and on a fight of those who
do run, and the danger view in Famished with and without his second set; each check seen to fail without its fix. `erysplay`: no
failures in sixteen fights. Famished came in every run from half his health or under (six trees in Arena Mode, four in the
laboratory), Insatiable from a quarter, his lunge once in every run that brought him to a tenth (those from 12, 9 and 4 per cent),
dodged and failed, and he fell in the two runs of each stage the party won. See "Test runs" for the suites.

**Manual checks for the designer** (also in `docs/to_do.md`): once the artist has made them, his `belly_torn` animation and his death,
seen in a window with the blow that fells him tearing his belly.

**Limitations.** The probe's party is the AI's: it never aims at his belly, throws a Rotten Fruit, casts Resuscitate (no AI plans a
move at the fallen) or readies a move, so in sixteen fights his belly was never torn and his bar never filled; the suites cover those.
It is no stand-in for a player, and says nothing about his balance.

**Waiting on the designer.**
- A Resuscitate's weakening on somebody drained. Answered 2026-12-18 in two steps: the weakening first, the drain kept; and once
  drained to the floor, the floors take precedence after a weakening, the recorded drain preserved. Built in a commit of its own
  (`3c47b92`): Cyrus drained to 22 of 86 stands up on 20, 18, 16 and 14, his Self held at 10, all of it given back as taken.
- Feast and the danger view. Answered 2026-12-18: a faint red wash under the danger stripes while Feast is available, naming Feast,
  Intuition remaining a prediction. Built in a commit of its own the same day (the danger view asks what his AI asks before it
  Feasts). Still open: a read made before a phase that changes his turn is undone only once his turn comes.
- For what it is worth: played by the AI, the party lost his whole fight on both stages, in about twelve rounds, never tearing his belly
  or throwing a fruit. Nothing was changed for it.

## Batch 6, reliability

### Working copy on 19 December 2026

Claude began this pass. The designer asked Codex to pick up the handoff. No map, tileset, balance or release setting changed in this pass. Enfina’s opt-in trial is tracked separately in [the playtest guide](enfina_trial.md).

**Claude’s fixes** cover Stay Here’s stale list, actual healing in the log, spent skills and squeezed shapes in the danger view, off-board AI aim, blocked healing in forecasts and AI plans, and temporary HP when predicting a fall. The routine playing a turn now owns its handover. This prevents a second handover or a stuck turn after a trap, retaliation or forced walk fells someone. The detailed reproductions are in [the handoff](handoff_2026-12-19.md).

**Movement continued by Codex.** The grid, path dots and paid walk use the mover’s own class, painted Cost with a floor of one, diagonal steps of one and double costs on the relevant ground or when squeezing. A tiny preference for straight paths affects route ties only. A raised walker still walks. Monstrous creatures still use their terrain exception. Reach for a non-acting creature uses their own size, fear and clearance. A one-tile flier can pass over a body but cannot land on it or fly through a standing wall. At equal distance the planner can bypass caltrops. The regression forces the hazardous route separately to verify that damage is unchanged.

**Exploration continued by Codex.** The designer chose to restore separated positions and call again. A map save records a waiting or returning ally’s actual position, as well as other co-op leaders. Loading consumes that information once and discards the old route. A live join also carries the active call. Each next step is checked again. A blocked route gets a detour or stops until the way reopens. Existing stealth checkpoints, restrictions during held scenes and travel to another map are unchanged. A stored position which has become impassable uses the existing nearest-standing search.

**Checks.** Before the walk fix, the new walks suite failed all eight checks, including 21 destinations over budget. Claude’s original 13-fight probe found 307 failures in 32,098 tiles. The repeat found **zero in 32,265 tiles over 268 turns**. No unexpected direct blow was reported. A body hurled into somebody is counted separately. The fights diverged after the path changes, so the two totals cover different routes. The tests now interrupt a map change and a draining sluice, rebuild from the flags or network state, reload a save mid-call and close the returning follower’s next step. The routines suite already interrupts a performance and checks that leaving it unfinished does not mark it played. Local co-op checks both group leaders and a separated companion. Joining during every animation on two live machines remains a manual check.

**Read against the code.** Claude compared the guard’s sight to detection, stealth throws to their rings, MapElements to their descriptions, the weather notes, charges, shoves and thrown meals. No change to those rules.

**For the designer.** A dart thrown at empty ground is drawn red and still consumed. Elsewhere red means refused. Should that target be refused, or should the preview warn that the dart will be lost? The AI’s damage estimate also omits some protection from Iron Hide, Last Wall and Shared Burden. Changing the AI’s valuation might change which ally is attacked. Neither behaviour changed here.

### Original scope and findings

Section 6 of the brief, technical defects fixed and tested and design questions written up apart, as in batch 5. First, what a player
is told before they act against what then happens: the aim prompt (`predict_hit`, `charge_outcome`, `foresee_shoves`, `eaten_outcome`,
the weather's notes) against the blow, the danger view (`threat_map`) against the enemies' next turn, the walk drawn against the walk
taken (costly ground, wading, hemmed tiles, somebody big), and on a map MapElements' `said` against what `lands`, a throw's arc and a
guard's sight against what he sees. Then exploration's edges: a map left, reloaded or saved in the middle of something (a performance,
a MapChange coming about, a sluice draining, the party called over), alone, in co-op and with a joiner.

Found on the way (2026-12-18, while checking the Caught Off Guard work): `outside`'s "the last keeps the lead" failed once in
three runs on the same code. `ExplorationScene.callable_keys` keeps who can be called over for `CALL_CHECK_SECONDS` of the wall
clock, so whether Stay Here, with nobody left to lead, calls the others over or keeps the lead depends on when that list was
last worked out. A defect of the kind this batch is for.

Found on the way (2026-12-18, while building the Feast wash), each of this batch's kind:
- The danger view spreads a squeezer's reach (Erysichthon's Hollow Frame) from his whole square even where he would stand only
  folded, so it reaches further than he does there and, in his arena, thirteen striped tiles lie past the board's east edge.
  His own planning already weighs the folded shape (`shape_at`, `_as_if_folded`); `threat_map` does not.
- The danger view's stripes do not count a move's uses (`threat_skills` asks `can_afford_skill`, which leaves uses out), so a move
  with none left still paints where it would reach. The wash asks `uses_left`, as the AI does.
- The log said "Alithia healed Cyrus for 1099" when his health rose from 7 to 14: it says the heal as rolled, not what it did.

## The reliability brief (24 December 2026)

The designer's brief "Evergrove — Gameplay Reliability and Batch 7 Continuation". They have played A and B and Enfina's techniques, and
liked them, so none of their numbers or rules is changed here.

### Phase 1: reactions, apart from Prepared Wind Shot

**What was wrong.** Two rules the designer approved on 18 December only worked with the Prepared Wind Shot option on, since
`Combat.wind_trial()` stood in front of them. Both are standard play now, and the option is only about preparing Wind Shot.

| Rule | What happens now |
| --- | --- |
| On-hit passives on every qualifying hit | Ordinary reactions, opportunity attacks, readied moves and a last lunge set off what a hit on the owner's own turn does, for both sides. Once for each creature hit, never on a miss or a graze |
| Reads the Form | Her free reaction is apart from her ordinary one and is used first. Spending the ordinary one leaves it, and the same studied creature can draw both. It gives no room to prepare anything |

**What each passive does on a reaction**, by its own words:

| Passive | On a reaction |
| --- | --- |
| Tremor | Shoves whoever stands beside the one hit. The step afterwards is only for the owner's own turn |
| Titanfall | Splashes on an opportunity attack made with her greatsword, and on Riposte since 25 December |
| Measured Eye | Studies, as before: it was always part of every hit |
| Vitality Devour | Erysichthon's Claw drains 10 of the most health as somebody walks out of its reach |
| Rampage | Gives an action back only for a felling on the owner's own turn, so never on somebody else's |
| Overload, Spellstrike, Spreads It | Work, once for a hit, and what they deal sets off nothing more |
| Night Hunter | Only for a felling begun from hiding on Cyrus's own turn |

**Faults found while testing it, and fixed.** Each has a check that failed first.

| What was wrong | Where |
| --- | --- |
| A readied move gave its target what it should give its user: a readied Light Swing healed the enemy | `Combat._land_reaction`, `_done_to_its_user` |
| A readied tethered spell (Sleep) left its condition on for good, with no tether | `Combat._hold_reaction_on_tether` |
| A readied spell of the ground, or a summons, spent its casting and left nothing | `Combat._fire_readied`, `_sets_down` |
| Somebody shoved off their way in mid-walk was put back on the old way at once | `CController._shoved_off_the_way` |
| The reaction question left Drills III out of the damage it showed, and called a free readied move paid | `ReactionPrompt.forecast`, `cost_line` |

**One change to a number, to know about.** Drills III says "every reaction of hers has +25% Output Efficiency". A readied move of
Enfina's now counts as one, as a prepared Wind Shot's release already did.

**Checks.** The new suite `everyhit` plays all of this through the real paths, once with the option off and once with it on. The walk,
the queue and the question are played as in a fight. `erysichthon` holds the Claw's drain, `undo` what may not be undone after a free
reaction, `enfinatrial` and `grovetime` the settled rule. The 34 suites that
touch reactions, walks and hits passed on this code, and so did the probe `groveready`.

**Left for the designer** (in the [to-do list](to_do.md), "Reactions"): Riposte and Titanfall's splash (answered: it splashes); whose Reads the Form is (Enfina's:
the designer, 25 December; the brief said Alithia's by mistake); whether anybody's Study counts for it; quick times, a charge and secondary actions when
readied; what a reaction leaves out of a cast. If the party ever has two turns in a round, the free reaction would come back at each of
them: that is reported in the ledger, and no rule was made for it.

### Phase 2: what lasts, moves in the middle of others, tethers, walls and two machines

**How it was done.** Each system the brief names was read through and then played by a suite, on the code as it was and on the code as it
is. Where what was meant was already settled, a fault was fixed, and its check failed first. Where it was not, it is under "Left for the
designer". No number of a skill or an enemy was changed.

**Spells carried between a map, a save and a fight** (suite `carried`)

| What was wrong | What happens now |
| --- | --- |
| Caught on a stealth map with the Hound out, two Hounds stood in the fight | One, where it stood and as hurt as it was |
| Restart Stage, and a save made on a stealth map, took the spells back but not the castings they had cost, nor the free familiar. Fires stayed lit, and a save kept pouches and stacks as they had become | All of it goes back together, as it was on arriving |
| A spell laid on the map turned up on a fight's other ground, and one laid there turned up on the map. The Hound was missing from such a fight | What is laid on one ground stays on it. What is on somebody goes with them. The Hound comes in beside its caller |
| A familiar whose caster had fallen stayed, and came again on the next map, holding the party where it stood | It goes with its caster |
| The Company Unseen cut short (caught, or the map left) left everybody with one player, in the save too | Each is steered by who steered them before |
| A spell on somebody who does not go on with the party (a bought enemy, an image) lived on after the fight | It ends with the fight |
| With everybody drowned but the Hound, the map went on with nobody to lead | That counts as everybody lost |
| A ward, Shrink or Damage Transfer carried into a fight could not be dispelled, and a ward on the Hound was not on it in the next fight | Both work |
| A guard could catch the party while the screen faded to another place, or during a rest spot's rainbow | Nobody is caught on the way out |
| Daylight on somebody stayed where they first stood, when the party was rearranged before the first turn | It goes with them |

**One move in the middle of another** (suites `interrupted`, `enemies`)

| What was wrong | What happens now |
| --- | --- |
| A reaction, a readied move or the action Keep Fighting gives, coming in the middle of somebody's move, wiped what that move had worked out: its gate, its raised element, the end of its wall | Each move keeps its own |
| What came onto somebody meanwhile was tied to the interrupted spell's tether, and left with it | A tether holds only what its own spell put on |
| A tethered spell that came to nothing took every condition of that kind off everybody | Only what it had put on itself |
| A caster stopped before the spell landed still laid its ground, broke barrels and lit fires | Nothing of it lands |
| A move readied through a deeper gate counted as its own gate once it went off | It counts as the gate it was paid through |
| A move with limited uses cost none when readied, and could be readied with none left | Readying counts one, and is refused with none left |
| After a raised cast, its element stayed on the caster | It ends with the cast |
| A reaction's question said the blow would be raised, which a reaction never is | It says what will happen |
| An amplification set for the next spell was used up by a reaction | It waits for the spell |
| The prompt of a raised spell left out what a passive gives to its new element (Elemental Affinity, Resonance, Blessed in the Light) | It counts them |
| Damage over time from a move itself, and being bucked off somebody big, were not shared under Damage Transfer | They are, as any harm |
| The action Keep Fighting gives used up the one Grand Design had given back | They are apart |

**Tethers** (suite `tethercost`)

| What was wrong | What happens now |
| --- | --- |
| The aim prompt said Breakthrough would take 9 off a tether, and it took 18. It landed two blows, and the prompt counted one | It said 18. Since then it lands one, and both say 12 (the designer, 25 December: "breakthrough should strike once") |

**Things that go off** (suite `chains`)

| What was wrong | What happens now |
| --- | --- |
| Two Powder Kegs side by side set each other off without end: some 680 blasts each, every one of them hurting whoever stood near, until the game ran out of room and stopped the move | Each goes off once, however many stand together |
| The same when one of them was Used | Each goes off once |
| A keg that a Gale Urn threw somebody into did not go off | It does |
| Somebody felled by a keg that went off in the middle of a move was struck by the rest of that move, and fell again | A move leaves alone whoever has already fallen |
| The battle log said a blow at a barrel of the map alone had hit nothing, right after the line with the barrel's damage | It says what the barrel took |

**Amplifying, and whose choice it is** (suite `replayed`)

| What was wrong | What happens now |
| --- | --- |
| A spell amplified by one player was cast unamplified on the other's machine: the choice was never sent | It goes with the spell. Both machines need this build (protocol 14) |
| The prompt counted Overcharge for a spell that could not go that deep, or with no casting left to pay for it | It counts what the cast would come to |
| An All Knowing enemy read what a player was about to amplify, which only that player's machine knows | It does not |
| A question in the middle of a move went to whoever sat at the machine: what a Steal takes, which condition comes off, Compel's order, which way a Buffeted is driven, the element of a ward, Dispel Magic's gate, the pouch, a ward's offer, the step after a blow | It is asked of the player whose character it is, by name on one screen and on their own machine over a network |
| With such a question open, the board could still be played | It waits for the answer |

**Who an enemy goes for, and walls** (suite `breach`)

| What was wrong | What happens now |
| --- | --- |
| With nobody in reach, an enemy walked up to a Wall of Stone of the party's and stood there with a way round it open. An archer bought by the party shot at kegs | A thing is nobody to go for, as it already was no target to hit |
| Somebody big never struck a wall to its south or east: it judged its reach from its corner | From the nearest tile it covers |

**Host and joiner** (suites `heard` and `net`)

| What was wrong | What happens now |
| --- | --- |
| In a fight, the host's bags, purse, flags and lasting spells reached the joiner before the move that changed them was played there. A bribe was refused or paid twice, a potion went twice, a lever turned twice, Detect Magic was lost a round later | The joiner puts them on only when both stand at the same move |
| A menu closed on the joiner sent what the fight had spent as if the menu had: 40 gold gone twice | What a fight spends is never the menu's, and what a menu changed before the fight is sent as it begins |
| A bribe paid on the host, with gold the joiner had not heard of yet, was refused there | A move already made is made there too, and gold never goes below nothing |

**Checks.** The suites on the code as it was: `carried` 42 failures, `interrupted` 39, `breach` 9, `replayed` 10 (the board not held) and
`heard` 32, `chains` 12 with 1974 errors. All pass now. `replayed` and `heard` play a fight with the players' own controls and then play it again from its moves alone, as
the other machine does, comparing the two after every step (`tests/ReplayHarness.gd`). A new one, `tethercost`, lets every move in the game
that does damage go at somebody holding a tether: each takes off what its prompt said, also behind temporary health, with Composure, and
with an ally bearing half.

**Read, played and found right:** what each kind of harm takes off a tether, Catalyst, the turn order when somebody joins or an initiative
changes, what comes at a turn's start and end, a lethal blow under each of Enfina's techniques, dismissing and dispelling what a tether
holds, and a rest wherever it is taken.

**Known limits, left as they were.** Each has been worked on since: [what became of them](#the-limits-one-by-one).

- Restart Stage does not take back gold, gear, learned spells, the clock or what has been explored, so gold found on a stealth map can be
  found twice. The `saves` suite holds it to that.
- Fly, Quicken, Seeming, lures and flares end when the map is left or a save is loaded.
- Fire, ice and caltrops do not cross into the fights of the crossroads and the laboratory, whose terrain is a file of its own.
- What two machines compare each turn is health, tiles, standing and conditions. Gates, uses and tethers are not in it.
- Effects on guards do not carry into the fight. That is approved and not built (ledger, "Effects on guards carry into a fight").

**Left for the designer** (in the [to-do list](to_do.md), "Shared systems"): the three-gate limit of amplifying, two of Enfina's techniques
once she has fallen, Element Up with readied moves, a stopped Self Destruct, and Erysichthon at walls (answered: he breaks them).

### Phase 3: what a frame costs, starting, exports, and the sight and sound of a place

**What there was to go by.** The whole text of the brief of 16 December is not in the repository. What is left of its sections 5 and 8
here is row 7 of the table above and the note under "Later batches". The 19 areas of section 5 are not listed anywhere, so what follows
answers the reliability brief's own list for this phase, and nobody guessed at the 19.

**What a frame costs** ([performance.md](performance.md) has every number and how to measure again)

| What was dear | Before | Now |
| --- | --- | --- |
| Trees: every one was worked out and drawn again every frame, wherever it was | Evergrove with 40 trees, one in view: 14.5 ms a frame. With 120: 39.6 | 1.7 and 2.2. Without any it takes 1.4 |
| The town below, behind the Light stage: each roof was two draws of its own | 3137 draw calls, 14 ms a frame | 339 draw calls, 7.0 ms |
| The stealth bar asked who leads and what each key is called again and again in one refresh | 0.8 ms of every frame | 0.2, and the stage takes 6.3 ms |

None of it is meant to look any different. For the trees that is checked: the probe `treesame` draws five kinds of tree both ways, each
at rest and leaning two ways, and finds the same picture every time. A roof's ridge is a rectangle now, of the size its line had.

**Starting, and importing** (suite `startup`)

| What was wrong | What happens now |
| --- | --- |
| A copy that was never imported, or only half, or had new scripts come in since, opened on a black window | It says what is missing and what to do about it. Tried on a fresh clone in each of the three states |
| Godot now and then crashes in the middle of a first import, and what it had not reached was missing without a word | `tools/import_project.sh` starts it again from where it stopped, and names anything still not imported |
| Every test run copied the old builds lying in the project's folder, 1.6 GB of them | They are left out |

**Exports and what they depend on** (the probe `release`, `tools/check_pack.sh`)

| What was wrong | What happens now |
| --- | --- |
| The export settings kept for a new computer had never reached git: the rule for each computer's own file covered them too | They are kept |
| The playtest build carried 50 files made only for the editor, Truth Studio and the encounter editor among them, and a release 28 | They are left out. The release check fails when one of them, or anything new like them, would be in a release |
| A computer with older export settings built with them and said nothing | `tools/release.sh` stops, and shows the line to copy |
| Nobody started a build before it was packed and published | Both packs are started once first, and one that stops at an error is not packed |
| Without the sounds, which are not on GitHub, a silent game was built and nothing said so | It stops and names what is missing, unless told to go on |

Truth Studio's fault in the release check was settled on 24 December, in the export settings and not in Truth Studio (`544ffbb`).

**The sight and sound of a place** (suites `wander`, `audio`, `atmos`)

- A map can leave out any of what the view adds by itself: clouds' shadows, low mist, leaves, birds and so on, fifteen in all.
  [What a map shows](what_a_map_shows.md).
- An area's sound can be heard from outside it, have single sounds now and then, be there only at some hours, and say what steps sound
  like. [Sound by place](sound_by_place.md).
- An ordinary sound file in a slot that goes on and on (rain, wind, crickets) was silent. Every one of those slots is still empty, so
  nobody had heard it. Fixed.

**Known limits**

- All of the frame times are from one computer, with a GeForce GTX 1070. The laptop has not been measured.
- Nobody has listened to the new sound areas or looked at Evergrove with real trees on it. The tests prove that things are made and
  play, not that they are right.
- The import's crash is Godot's own. What causes it was not found: fourteen imports out of sixteen here had none. (It was [counted since](#the-limits-one-by-one).)

**Left for the designer** (in the [to-do list](to_do.md), "Sight, sound and builds"): what Evergrove should leave out, which sounds it should have and where,
and the text of the brief of 16 December, if anything in its section 5 is still wanted.

## The designer's answers, and the limits worked through (25 December 2026)

The designer answered [the report](report_2026-12-25.md) the same day: its questions one by one, and of its limits "Address all of them, let me know if you need my input anywhere".

### The answers

| Asked | Answered | In the game now |
| --- | --- | --- |
| The enemies' 28 numbers, the Mimic, a rider thrown off | Yes | On each move, as Enemy Modifier. The Mimic has one number of its own, and a rider is thrown off for ×0.40 ([all of them](attribute_scaling.md)) |
| Which way Wind Shot sends things | "Straight away from prometheus" | As it was |
| What stops a throw | "Whatever blocks flying should block a throw, nothing else" | Walls, a wall still standing in the fight and a shut door. It still goes over people, barrels and raised ground |
| The Tar Cauldron | "When it applies its effect it also breaks" | It does. Its tar stays where it broke for 3 rounds (PROPOSAL) |
| Breakthrough | "1x" | One blow of ×1.0 |
| Riposte and Titanfall | Yes | The splash comes with Riposte too, at ×0.4 (PROPOSAL) |
| Erysichthon and a Wall of Stone | Yes | His Claw and Chomp break it, and he breaks in when no way round is open |
| Sealed stops their own blinks and charges; Enfina hurls an ally from level 1 | Yes | As they were |
| A keg that goes off | "it also gets destroyed" | It always was, but only after its blast had landed. That is how two of them could go on setting each other off. Nothing hits one that is going off now, so each explodes once and is gone |
| Clicking somebody Sealed with a move that would move them | "show a preview showing the sealed's definition" | The prompt says who cannot be moved, and then Sealed as the condition itself describes it |

### The limits, one by one

| The limit | Now |
| --- | --- |
| Restart Stage left gold, gear, learned spells, the clock and what was explored as they had become | They go back, with the level and path, the clues, the chapter and the rest spots found. A save made on a stealth map holds the same. The pins on the map, who steers whom and what was prepared on arriving stay |
| Fly, Quicken, Seeming, lures and flares ended when the map was left or a save was loaded | They go on through a door, a save and a fight, six seconds off for each round. So does cover a spell has made. A flare still up lights the fight on its own ground |
| Fire, ice and caltrops stayed out of the fights of the crossroads and the laboratory | They go in. Those two fights have a file of their own for their ground, and it is the same ground |
| Effects on guards stayed on the map | They go into the fight with him ([below](#what-is-on-a-guard)) |
| Two computers compared health, tiles, standing and conditions | Gates, uses, tethers and what lies on the ground too. Where they differ, the host's numbers are put on |
| Co-op was tested as two games on one computer | It still is. But the two talk over a line made slow and lossy on purpose now, and what that showed is mended ([below](#co-op-what-a-second-player-and-a-slow-line-showed)) |
| A first import can crash in the middle | Counted: the game's four fonts alone, imported from nothing, stopped it once in 96 tries. With the importer's threads off it never did in 62, too few to say the threads are it. `tools/import_project.sh` goes on from where it stopped, so nothing is lost, and Godot 4.8 mends the crash with fonts ([111039](https://github.com/godotengine/godot/issues/111039)) |
| The laptop was not measured | Asked for in the [handoff](handoff_2026-12-19.md). It has to be done there |
| The brief of 16 December | Its text is not in the project, nor anywhere on this computer. The designer still wants section 5 of it, so it has been asked for |
| Nobody has played, watched or heard any of this | Looked at in a window, with blank pictures in place of the art, by one player and by two. That showed two faults, both mended (the last two rows for two computers, below). The designer's own playing is still to come, and none of it has been heard |

### Co-op: what a second player and a slow line showed

Two players at one computer (suite `coop`; its new checks fail on the code as it was):

| What was wrong | What happens now |
| --- | --- |
| What takes a moment (changing clothes, poisoning a supper, a word with a guard) was over long after the press that began it, and ended as the first player's. When the second player changed, nobody was in the disguise, and their group could not walk on | It ends as whoever began it |
| A guard grew surer of one player because the other was dashing far away, and no surer of the one who did dash in his view | Each by what they do themselves |
| The second player changing clothes in a guard's view was not known at once, and could give the first one away | Whoever is seen at it is known, and nobody else |
| A guard only the second player could see was not drawn | What either of them sees is shown to both |
| Whoever dragged a body went by the other leader's pace | By their own: Enfina's Carries Them is hers alone |
| One player's dash made the other wait for theirs | Each player's rests by itself |

Two computers (suite `net`):

| What was wrong | What happens now |
| --- | --- |
| A press of the joiner's was judged from where their group was drawn on the host by then. With 60 ms each way, a throw was refused in 9 rounds of 60 | It is judged from where they stood, and what they pointed at, as they pressed |
| The joiner's dash and vault did nothing | Their own group does them at once, and the host's guards hear and see it |
| The buttons of the stealth bar (hide, listen, take down, drag, pick a pocket, ambush) and of a disguise only changed the joiner's own copy of the guards | They are done on the host, as their keys are |
| Hermes Step was undone by the joiner's next step | They are set down there on both machines |
| With two things in reach, the host chose which one the joiner's key was for | The joiner does |
| On the joiner's screen, what the guards see was drawn once as the map came up and stood still | It turns with them |
| The joiner did not see disguises, what guards say, a body dragged or stuffed out of sight, a poisoned supper, the noise of a throw or a lost goal, and did not feel a guard growing sure | They do |
| A door opened or a wall broken on a map with no guards stayed as it was on the other computer | Both have it |
| A looping corridor only looped the host's group | Each group |
| The panel "Choose whom you play" showed who was in the party as it opened, and nobody who joined it after that | It follows the party while it is up |
| The host's stealth bar said "Changing into…" while the joiner changed clothes | Each bar tells of its own player |

**What stays between the two players:** only one at a time can change clothes, poison something or talk a guard round, and only one body is dragged at a time. Patience is the host's alone. The card at the end of a stage is shown on the host's screen only.

**How it is tested.** `MOT_TEST_NET_LAG=60,25,2 tests/run.sh net` puts `tests/NetRelay.gd` between the two games: 60 ms each way, 25 more or less, 2 packets in a hundred lost. It carries each packet late, drops some and lets one overtake another. Before the mends, sixty rounds of the stealth stage's part over that line had nine with a throw refused. With the mends all sixty are clean, and the whole of `net` passes over that line and over a much worse one (150 ms each way, 80 more or less, 5 in a hundred lost).

### What is on a guard

The rule is the designer's, of 18 December: "Effects on guards carry into a fight."

| What is on him | In a fight that begins while it lasts |
| --- | --- |
| Blind, Scare, Confuse and every move that hurts | They begin the fight themselves, as its first blow, paid once. That was so already |
| Beckoning Light | He is drawn to the same light for what it has left, up to four of his turns |
| The Stopped Clock | Blind for his first turn |
| Sickness from an Emetic Powder | He stays out of it, as before |
| Suggestion, a fever, caltrops in his foot | Nothing. For the designer to say |

A guard who comes in late has lost the rounds before he came. One who never comes is back at it when the party walks in again, those rounds off it. A torch he carried on the map does not come into a fight, and never has: only what his creature gives off by itself is lit there.

### A fight's first turn

Found on the way. After an ambush, whoever had the first turn missed what every other turn begins with (`Combat._advance_turn` was never run for them). A burn did not burn, confusion was not acted out, a Stun of one turn cost two, somebody held where they stood could walk, and an ally nobody steers stood there with the fight waiting for them. It is a turn like any other now (`_first_turn_opens`, `_turn_goes_on`).

### Two older faults, met while testing this

- **Shrink never let anybody through a grate.** The way was opened only where the ground under it could be walked anyway. Now whoever is shrunk gets through, and nobody else.
- **Under a Seeming the stealth bar stopped with an error in every frame.** It showed nothing new until the disguise ended.

### Left for the designer

All at the top of the [to-do list](to_do.md): what Suggestion, a fever and caltrops should be in a fight, whether up to four turns of being drawn are too many, whether being drawn should rule out Run, whether Fly, Quicken and Seeming should do anything in a fight, the splash's ×0.4, the tar's 3 rounds, the acid inside Erysichthon, and whether his 18 turns at a wall are what was meant.

## Later batches

- **7. Sight and sound, performance, stability, export** (what could be done without new art or decisions: above, "Phase 3"): the 19 areas of section 5 for Evergrove, visual noise and the artist's
  control; frame time on Evergrove; the export and the release check. Found on the way (2026-12-17): the release check fails
  because the Truth Studio editor plugin (`addons/truth_studio/plugin.gd`, since its own commit) names two files a release leaves
  out (`data/quests/try_oil.tres`, `dialogue/quests_stage.dialogue`). Nothing of this pass caused it. Fixed 2026-12-24
  (the designer: "Yes, fix it"): the three "... Release" presets leave the plugin out too, and the check passes.

## Test runs

- 26 December, morning, with Fear going by its source, Buffeted without its slow, "speed" for "movement" and the designer's texts corrected: **213 of 213**.
  206 ran side by side over six copies in 30 minutes, then the seven that go by the clock one at a time in 11. Two of them, and the release check,
  passed only when run again:
  - `release` had found a scratch file of mine in its copy.
  - `hacking` drew a board where every first step meets a sentinel, about one in 1500. The board can still be solved, by waiting first. The test is
    corrected: it takes the first step of the way through, which was never caught on 6000 boards.
  - In `net` the second game was still closing 40 seconds after its last check, all of them passed. It is the PC: now and then it holds up every program
    that starts or closes. Four copies of the game were let go at the same moments, and `cmd /c exit` was held as long as they were, up to two and a
    half minutes. Run again four times, `net` passed each time, its second game gone in 0.3 seconds.

  On the code as it was the new checks fail: `afraid` 11 and `buffeted` 1. The change to the rules was also run without the one to the words, on the
  nine suites it touches. The counter over the actions, the sheet and the glossary were looked at in a window, in a copy with blank pictures.
- 26 December, with the designer's answers, their words for 26 conditions and the limits worked through: **212 of 212**, 205 side by side
  over six copies in 27 minutes, the release check with them, then the seven that go by the clock one at a time in 10. Two tests were behind the work and
  are corrected: `summons` made a Barbarian on nobody's side, so he struck with the party's number, and `enfina` called a function that had
  come to need whose group is meant. `net` also passes over a line of 60 ms each way with 2 packets in a hundred lost, alone. Beside five
  other suites one check failed: the second game's program took over 40 seconds to close, with all of its own checks passed.
  On the code as it was, the new checks fail: `carried` 70, `ambush` 13, and `coop` 24 on the code before the co-op mends.
  Each commit of this work was also run by itself on the suites it can affect, 92 runs, and passes.
- 25 December, later: with Breakthrough striking once, **212 of 212 again**: 205 side by side, then the seven that go by the clock one at a
  time. Its new checks failed on the file as it was: `enfina` (60 damage where one blow is 30) and `tooltips` (a line listed twice).
- 25 December, everything in the working copy together (the reliability brief's three phases, 100% scaling, Hurl and Grab on allies with
  Sealed and Buffeted, the kegs, and the throwing trial): **212 of 212 registered suites pass**. 205 side by side over six copies in 23 minutes,
  then `net castcost impact sneak outside erysichthon cards` one at a time in 6. `scaling` failed once and was corrected: it expected a weapon
  behind every move, and Throw says it has none. What failed on the way, and why, is in [the report](report_2026-12-25.md#3-test-evidence).
- 24 December, the reactions of phase 1 with 100% scaling: 199 of 199, the same way. And with the health bars alone: 197 of 197.
- 2026-12-17: `mapchange threads wander sluice towndemo stealthkit stages`, all pass. Every suite but `net` (189): 188 pass; `audio`
  failed only because its list of slots left empty on purpose did not have the new `map_change` stand-in, which it has now, and passes.
- 2026-12-17, batch 3: `routines` until it passed (85 checks), with `audio wander guardlife stealthkit stealthworld towndemo mapchange
  sentries alarm`, all pass. After the new classes were reached by their paths: `routines mapchange guardlife stealthkit stealthworld
  wander towndemo sentries alarm stages erysichthon threads sanity`, all pass; `release` fails only as said under "Later batches".
  And a copy run with MapChange, Routine, RoutineStep and Inhabitant struck from its class cache, as a game run from the Project
  Manager after a pull would be: every script compiled, a map opened, a routine was chosen.
- 2026-12-17, batch 4: `scenes` until it passed (88 checks). Every suite (192, `net` included) split across two harnesses, all
  pass. After the last fixes (the view let go as a conversation ends, the joiner's guards, the result screen's words directing the
  fight), every suite that touches a conversation or the result screen again (55) and `net`, all pass.
- 2026-12-17 and 18, batch 5: `erysplay` before any fix (no failures, but one fight sixteen times: every roll is certain), then
  widened to eight starting points a stage. On the fixes, split across two harnesses: `erysichthon editor enemies rottenfruit pickup
  glutton growth bosses figures` and `lab restcycle selfcast lift mend saves scenes fightcards water feel2 combatview erysplay`, all
  pass. Each fix seen failing without it: under the committed `Combat.gd` and `EncounterDefinition.gd`, eight failures (the warning,
  "badly hurt", four drained revives, two of the danger view's); under the committed `CombatantSprite.gd`, two; with the sprite
  lacking only its fall fix, three. A ninth failure there was an order dependence in one of this batch's own checks: the `editor`
  suite saves a way out into its copy of the sewer fight and leaves it, so the check of a fight that still warns now works on a copy
  of the encounter with none. Then, on the final code, `editor erysichthon` in that order, both pass (`erysichthon` 0 failures), and
  `erysplay danger heights illusions triggers hitpreview`, all pass, the probe fighting as before (two of eight won on each stage).

- 19 December, batch 6. The first combined run caught two regressions in checking a raised stance. Cyrus could not grow from Small back to Human on high ground and his answer to Erysichthon’s lunge stopped short of a barrel on tile five. Both now pass in `heights` and `erysichthon`. The standing check allows the raised landing only where flying clearance is present. The walker still pays the ground cost. `pad` now verifies real D-pad focus in Inventory and both Back steps. Its independent takedown setup puts the sentry back at his post after investigating a pebble. No guard behaviour was changed.

- Combined verification on 19 December. Godot 4.7.2 console, disposable copies, `tests/run.sh`. The unfiltered run stopped after 151 registered suites plus the separate network joiner log. Continued from `combatview` through `walks` and reran affected suites. The newest complete results cover **195 of 195 registered suites passing**, across snapshots. There was no uninterrupted final run of all 195. The initial snapshots also flagged stale expectations in `encounter` (the additional trial card), `saves` (optional fields), `caltrops` and `hazards`. The latter now checks a cheaper route around the first costly tile for 3 movement and the direct route for 4. No change to damage or movement prices. Final separate `hazards pad dangerplay` run passed, including the 13-fight replay. There are still Godot resource warnings at shutdown. Their separate investigation is scheduled for Saturday 26 December.
