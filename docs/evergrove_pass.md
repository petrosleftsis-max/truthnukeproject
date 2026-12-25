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
| 7 | Sight and sound for Evergrove, performance, stability, the export | sections 5 and 8 | To do |
| 8 | Reactions as standard play, the first phase of the reliability brief of 24 December | that brief | Built 2026-12-24 (below, "The reliability brief") |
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
| Titanfall | Splashes on an opportunity attack made with her greatsword. Not on Riposte, which has no Titanfall rank |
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

**Left for the designer** (in the [to-do list](to_do.md), "Reactions"): Riposte and Titanfall's splash; whose Reads the Form is (the brief
says Alithia's, the game has it as Enfina's); whether anybody's Study counts for it; quick times, a charge and secondary actions when
readied; what a reaction leaves out of a cast. If the party ever has two turns in a round, the free reaction would come back at each of
them: that is reported in the ledger, and no rule was made for it.

## Later batches

- **7. Sight and sound, performance, stability, export**: the 19 areas of section 5 for Evergrove, visual noise and the artist's
  control; frame time on Evergrove; the export and the release check. Found on the way (2026-12-17): the release check fails
  because the Truth Studio editor plugin (`addons/truth_studio/plugin.gd`, since its own commit) names two files a release leaves
  out (`data/quests/try_oil.tres`, `dialogue/quests_stage.dialogue`). Nothing of this pass caused it. Fixed 2026-12-24
  (the designer: "Yes, fix it"): the three "... Release" presets leave the plugin out too, and the check passes.

## Test runs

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
