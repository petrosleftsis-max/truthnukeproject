# Your to-do list

Everything built on 24 and 25 December is in one place: [the report](report_2026-12-25.md). Its part 5 has the questions that matter most with your answers, and part 6 what to play, in order.

## 26 December · Your answers of that morning, built

- [x] **If Enfina falls,** Protective Strike's shield and Make It Count's mark stay. They did already.
- [x] **Windswept** keeps its slow and your words. **Buffeted no longer slows,** for now.
- [x] **Fear:** they cannot get nearer to whoever frightened them. Until now it was whoever stood nearest. An effect that names somebody else as the source will count that one. None does yet.
- [x] **Hesitating** ends with its turn or when they are hurt, whichever comes first. It did already.
- [x] **Your texts, corrected:** Burn says "powerful", Prone says "+100%", the spelling is right in 7, 15, 22 and 24, and 16 has its full stop. Erysichthon is the right spelling: the Greek is [Ἐρυσίχθων](https://www.theoi.com/Heros/Erysikhthon.html).
- [x] **"Speed"** is the word everywhere for how far somebody can walk. Lines of yours changed with it: Undo's, Go Prone's, the one for landing and taking off, and most likely Cyrus's page and Run. "Movement type" (walking, flying) and undoing a walk keep "movement".
- [x] **Beckoning Light** for maps only: kept for later.
- [ ] **Play a fight with Fear in it.** Your rule frees frightened enemies too. They could not get nearer to whoever stood nearest. Now they may walk up to anybody but the one who frightened them, and they look for somebody else to go for. After Enfina's Daunting Roar that can be Alithia.
- [ ] **Three choices of mine in Fear.** It closes no ground once its source has fallen, while they cannot see them, or when they know it for an illusion. The 20 less accuracy stays. Right?
- [ ] Review my few new words, 37.1 to 37.6 in [the wording document](wording_2026-12-10.md).

## 25 December, evening · Your answers, built

Everything you answered is in, and part 4 of the report was worked through. What came of it that needs you:

- [x] **Your words for 26 conditions** are in the game, word for word (1 to 24, 28 and 29).
- [x] **Where your words and the rule differed,** the typos, "speed" or "movement", and Beckoning Light: answered, above.
- [ ] **Reeling (22) names Erysichthon.** Only he has it. Another boss with a stagger bar will need words of its own, once there is one.
- [ ] **The conditions that still wait for your words:** 25, 26 and 27 (Disarmed, Forgotten, Off Guard) and Overcharge when you come back to them, then 30 to 67. [The document](wording_conditions_2026-12-25.md) has them all, with the rule beside each.
- [ ] Review my few new words, 35.33 to 35.37, 36.1 and 36.2 in [the wording document](wording_2026-12-10.md).
- [x] **If Enfina falls:** answered, above.
- [ ] **Riposte's splash.** Titanfall comes with it now. I gave it ×0.4, half of Riposte's own ×0.8, as Titanfall's ×1.5 is half of its ×3.0. Titanfall's own ×1.5 would hit whoever stands by nearly twice as hard as the one she struck. Keep ×0.4?
- [ ] **Erysichthon breaks into a Wall of Stone** when it is the only way. At level 18 that takes him about 18 turns, 9 once he is Famished, so he goes round whenever he can. Is that what you want?
- [ ] **The acid inside Erysichthon** is the one number of his that still does more than before. ×0.50 → ×0.39 would give it back what it did. Yes?
- [ ] **Effects on a guard go into the fight with him.** So one drawn by Beckoning Light walks to the light for up to four of his turns, where the spell cast in a fight lasts one. Too strong?
- [ ] **What should these be in a fight?** Nothing now: a guard sent off by Suggestion, a guard ill from Fever Tincture, a guard pulling caltrops out of his foot. I would leave the ill one out of the fight, as one being sick already is, and the caltrops as they are.
- [ ] **Beckoning Light and Phantom Noise, in any fight:** whoever has Run walks to the light, then Runs back in the same turn. Should being drawn rule out Run that turn?
- [ ] **Fly, Quicken and Seeming** go on through a door, a save and a fight now, but do nothing in the fight itself. I would leave it so: on a map they are on everybody, in a fight on one ally. Yes?
- [ ] **Play one map and one fight in co-op on two computers,** with [this checklist](multiplayer_plan.md#to-try-on-two-computers). Both need the same build (protocol 15).

## Updates, looked at on 25 December

The project is on Godot 4.7.2 and Dialogue Manager 4.3.0.

- [x] **Dialogue Manager 4.3.0** is in. Every conversation plays as it did, and all 212 suites pass with it. A conversation no longer stays in memory once it is over.
  - One line had to change: the `elif:` with no condition near the end of [the church door's conversation](../dialogue/church_after_reveal_door_blocked.dialogue) is `else:` now. It plays the same. The update refuses a whole file over that, so a last branch is always `else:`. The suite `refs` says which file and line if it happens again.
- [ ] **Open the project in the editor once, on each computer,** before pressing Run in the Project Manager. The update has two scripts the editor has to see first.
- [ ] **Godot 4.8** (10 December), once 4.8.1 is out. Nothing here needs it yet.
  - It brings: the crash when several fonts are imported at once is mended ([111039](https://github.com/godotengine/godot/issues/111039)). That is most likely the one `tools/import_project.sh` works round.
  - Why wait: faults new in 4.8, still open, touch what this game does all the time. A pad can go to the wrong button when two are equally near ([126346](https://github.com/godotengine/godot/issues/126346)), and a panel of wrapped text can be put in the wrong place ([126714](https://github.com/godotengine/godot/issues/126714)).
  - It takes: both computers on the same day, since 4.8 writes `project.godot` in a new form. On each, the editor and 1.4 GB of export templates. A new import, which can add lines to the pictures' `.import` files, the artist's too. Its path in `tools/find_godot.sh`, and every suite again.

## 25 December · Throwing and moving things (a trial)

[The rules, the tables and how to try it](throwing_trial.md). Four fights, the last cards in Arena Mode.

- [x] Built: Throw for everybody, twice the distance and impact for Enfina, and Prometheus's four winds moving things. Only in those four fights.
- [ ] Play the one at level 18 first, then 54. Is it clear what can be thrown and why the rest cannot?
- [x] Your four answers (25 December): Wind Shot sends things straight away from Prometheus, whatever blocks flying stops a throw, lighter things come later, and the Tar Cauldron breaks.
- [ ] A broken cauldron's tar stays on the ground for 3 rounds, a number of mine. Right?
- [ ] Hurl at somebody still goes over walls, as it always has. Should what stops a throw stop that too?
- [ ] My numbers for how hard each thing lands: urn and Meat-Wrapped Keg ×0.5, keg ×0.6, barrel ×0.8, cauldron ×1.0.
- [ ] The smaller questions are at the end of [the document](throwing_trial.md#questions-for-you).
- [ ] Review the words in [section 35](wording_2026-12-10.md).
- [ ] Then say: keep it for good, change it or take it out.

## 25 December · Hurl and Grab on allies, Sealed, Buffeted

- [x] Built: Enfina hurls and grabs allies and always succeeds. Nobody moves somebody Sealed. Buffeted moves them five tiles in all eight ways.
- [x] Sealed also stops their own blinks, charges and leaps, and they cannot be swallowed (you, 25 December: yes).
- [x] She can hurl an ally from level 1 (you, 25 December: yes).
- [x] Clicking somebody Sealed with a move that would move them shows what Sealed means. It says it in your words.
- [ ] Buffeted now also moves them when the turn is lost to a Stun, and moves a summon. Windswept (blown about 3 tiles) still does neither. Should it?
- [ ] To let one effect move the Sealed all the same, tick Moves The Unmovable on that move or condition. Nothing has it yet. Which should?
- [ ] Review the words in [section 33](wording_2026-12-10.md).

## 25 December · Shared systems (the reliability brief, its second phase)

[What was wrong and what happens now](evergrove_pass.md#phase-2-what-lasts-moves-in-the-middle-of-others-tethers-walls-and-two-machines).

- [x] Built: spells carried between maps, saves and fights, moves in the middle of other moves, whose choice a question is, enemies at walls, and what the joiner hears during a fight.
- [x] Breakthrough strikes once, for ×1.0 (you, 25 December). At level 20 with a basic weapon a Barbarian of the same level takes 22 from it, as from the two blows before. It takes 12 off a tether, where the two took 18.
- [ ] Element Up is not used by a readied move or a reaction. It waits for the next move of a turn. Is that right?
- [ ] A Self Destruct that is stopped before it goes off still takes its user. Should it?
- [x] Erysichthon's Claw and Chomp break a Wall of Stone (you, 25 December).
- [ ] Spells laid on a map stay on that map now, and a fight on other ground starts without them. Is that what you want?

## 25 December · Sight, sound and builds (the reliability brief, its third phase)

[What was wrong and what happens now](evergrove_pass.md#phase-3-what-a-frame-costs-starting-exports-and-the-sight-and-sound-of-a-place).

- [x] Built: cheaper trees and backdrops, a copy of the project that says why it will not start, builds without the editor's own files, sounds that belong to a place, and maps that can leave out effects.
- [ ] Which of the view's own effects should Evergrove leave out? [The fifteen](what_a_map_shows.md) are ticks in its MapSetup. All are on now. Low mist and leaves are the ones most likely to clash with painted ones.
- [ ] What should Evergrove sound like? [How to give a place its sound](sound_by_place.md). By their names, `mystic_forest`, `forest_crickets`, `body_of_water`, `bonfire` and `windy` among your recordings may suit it. I have not heard them.
- [ ] Listen to a map with a sound of its own. The tests only prove that it plays.
- [ ] **Send me section 5 of your brief of 16 December,** "Evergrove Demo Technical Development Pass". You still want it (25 December), and its text is not in the project or anywhere on the main PC. It is in the conversation of 16 and 17 December on the laptop, or with you.
- [ ] Run `MOT_TEST_WINDOW=yes tests/run.sh frametime` on the laptop once, with nothing else open. That says whether Evergrove will run there.
- [ ] Review the words in [section 34](wording_2026-12-10.md): what the project says when a copy of it is not ready.

## 24 December · Every move by all of its attribute

[The report](attribute_scaling.md) has the numbers behind each of these.

- [x] Your rule and your six tether numbers are in.
- [x] The 28 numbers are in (you, 25 December), your ×0.63, ×0.95 and ×1.90 for Erysichthon among them. Enemies hit about as hard as before.
- [x] A move the party has too keeps its own number for them, and has a second one, **Enemy Modifier**, for the other side.
- [x] The Mimic is corrected too (you): what it copies does 23% less in its hands, unless the move has an Enemy Modifier.
- [x] The big ones throw a rider off for ×0.40 (you).
- [ ] Three enemies are still off by more than a few points. [Which, and by how much](attribute_scaling.md#for-you-to-decide).
- [ ] Flame Edge's Burn and Weird's Dread do 91 a turn at 64 before Defense (66 before), since they have no number of their own. Burner's Burn is ×0.25. Is ×1 what you meant for those two?
- [ ] Play Prometheus: is a World spell worth its gate now, at 1.7 times a cantrip? His own Wildfire passes the Gate Nade at 22, where it was 34.
- [ ] Play the Sorcerer and the Imp: their fire also takes only 6 or 10 off a tether now.
- [ ] Review the words in [section 32](wording_2026-12-10.md) (the weapon base, on the character sheet).
- [ ] `docs/perplexity_combat_context.md` has the new formula, but its lists are from November. Say if you want it built again.

## 24 December · Health bars, and the dungeon demo

- [x] Your picks H1, H2, H4 and H6 are built. What a hit took stays longer on every health bar, and the board's bars and the boss's show it too. The boss's number counts. A bar shakes as it loses and glows as it gains.
- [ ] Try them in a fight. Does the gold stretch stay long enough (0.7 seconds, it was 0.25)? Is the shake right for a scratch and for a heavy blow, and on the turn queue's small faces? Is the green glow too strong?
- [ ] The card game's health bars share the same code, so they changed too. Keep that, or have them as they were?
- [ ] H3, H5, H7, H8 and H9 are still only ideas ([the list](handoff_2026-12-12.md#unfinished-or-waiting)). Say if you want any of them.
- [x] Evergrove replaces the planned dungeon demo, so its questions and its maps are off this list. The Dungeon Demo already on the title screen is left as it is.

## 24 December · What you said about A, B and Enfina's techniques

- [x] You have played Batches A and B and Enfina's techniques, and liked them. They stay as they are, but for the attribute scaling you then
  asked for.

## 24 December · Moving to your good PC

- [x] Everything else is on GitHub's main, as you asked: Codex's unfinished work, your Evergrove map and its Auvren tileset, the Rotten Fruit's re-save and three Arena playtest logs.
- [x] Your artist's two new terrain pictures are on GitHub too. Assistants may commit art now, marked as the artist's or a placeholder ([how](artist_safety.md#put-art-on-github)).
- [ ] On the good PC, follow [moving computers](moving_computers.md), section 4: pull, put the audio in place, import once, turn Truth Studio on again. Pull before you open the Evergrove map.
- [x] Say who made the pictures still marked unknown in [the art record](art_record.csv). The title screen's background, the app icon, the sparkle on a map and Find Familiar's icon are the artist's. The editor's own icons are AI-made.

## 21 December · Adopted rules and remaining playtest work

- [x] Check the release candidate with all 196 registered suites. See the [complete run and reruns](evergrove_checkpoint.md).
- [x] Apply the designer’s Wildfire damage, contest, tether damage, description, direct Burn removal and Gate Nade tuning. Keep the existing Fire interactions and gate costs.
- [x] Remove Kindling I, II and III before publishing. Retain the original progression sheet as history.

- [x] Start with the shared clock, Detect Magic and reviewed Batch B settings. The designer chose 30 minutes and carried effects count at round end. These decisions supersede the December 18 approval questions below.
- [x] After comparing A and B separately, make both standard. Keep Prepared Wind Shot an opt-in experiment. See [the trial guide](evergrove_trial.md), [checkpoint](evergrove_checkpoint.md) and [comparison](evergrove_growth.md).
- [x] Run all 196 registered suites and four extra probes for the comparison build. See the [verification record](evergrove_checkpoint.md) for the initial failures, final results and coverage limits.
- [ ] Tune preparation with the designer. Record where a player expects the shot to land, what they expect will trigger it and how often they cancel by mistake. Keep the current costs and timing until reviewed.
- [ ] Complete the manual checks in the guide. Review the opening levels, Enfina’s full turn, wall route choices, guard reaction, six-second healing cadence and sections 30–31 wording. Supply the two optional result sounds when ready. Wildfire remains Loud with no Noise Tiles.
- [ ] Later, design a Cyrus passive multiplying damage to enemy tethers. Decide level, multiplier and which attacks and poison or burn ticks qualify. See 641fb0e.
- [ ] Later, design a boss whose sustained effect or summon leaves it vulnerable when the player breaks its tether. Test how players recognise and exploit the link with and without Cyrus. See 641fb0e.
- [ ] Keep Alithia’s protection for tethers and Cyrus’s passive hiding a projectile’s origin for a later design pass. No values or unlocks assigned.

## 19 December, working copy for review

- [x] Repair the dimmed Arena trial screen and verify the actual click, Escape and launch sequence with the older Godot script list.
- [x] Move the vertical targeting text into the ordinary hit preview. Check line wrapping, panel bounds and every HUD size.
- [ ] Review the technique preview wording in section 29 and the feel of aiming during a live fight.

- [x] Integrate the prepared trial techniques into Main and Secondary, choose targets on the field, add preview and protection feedback, and show reaction forecasts outside the trial.
- [x] Prepare and compare the five choices, swap, undo, reset, manage local presets and review from the sheet.
- [x] All 195 registered suites passed on the first integrated UI build. All 20 affected suites also passed on the final UI files. See the [verification record](enfina_trial.md#verification-of-the-interface).
- [ ] Use the [comparison exercise](enfina_trial.md#technique-ui-comparison-19-december-2026) with mouse and controller. Review section 28 wording and placeholder labels. The designer will discuss art direction with the artist.

- [x] Resume Claude’s [reliability pass](evergrove_pass.md). Walks, save during regrouping, interrupted terrain changes and local group checks are included.
- [x] [Enfina trial](enfina_trial.md) available in Arena and through the Evergrove pause menu. Review the action picker limits, especially Keep Fighting.
- [x] Inventory Back clears a pending transfer first. The inventory shortcut closes immediately.
- [ ] Compare the three trial loadouts with the ordinary fight. Record what you gave up to spend each point. Check the actual map, controller comfort and a live network trial.
- [ ] Review the trial’s provisional values and wording sections 26 and 27. Empty-ground darts and AI valuation of damage sharing still need design decisions.
- [x] Before the technique UI pass, combined results cover 195 of 195 suites. The reliability pass lists the failed checks and their reruns.
- [x] Keep the mixed changes uncommitted for review (until 24 December, when they went onto main for the move). Batch 7 is separate. Truth Studio completion and the cleanup warning investigation are scheduled for 26 December at 09:00 Athens time.

## Who wrote the game's words (2026-12-18)

- [x] The record you asked for: `docs/wording_authorship.md`. Nothing in the game or in your answers has been reworded.
- [x] Everything else the player reads, listed with who wrote it: `docs/wording_the_rest_2026-12-18.md` (2795 rows: the
  conversations, words on maps, the log and the rest of what the code writes). A Yours line under each file, whenever you like.
- [x] The way of working is in `CLAUDE.md`: your words kept as you wrote them, new words recorded as they are written.
- [ ] The nine questions in section 8 of the record. The first: the glossary's Reaction says `Bosses tend to have three
  reactions.` where you wrote `three actions.` Which do you mean?
- [ ] Sixteen of your lines were corrected when they went in, before this rule (section 2.1): keep the corrections, or have
  your own words back?
- [ ] Which lines recorded as yours are yours (section 3): the September lines, the bubbles' and Alithia's lines (section O),
  the story's conversations, the credits.

## Time and how long things last (2026-12-18)

- [x] The open points and the three proposals: answered 2026-12-18 (six seconds off at each round's end for what is carried
  in, the fight's end ending its round; what begins in a fight counts its creature's first turn in each round, a trial; one
  authority for each effect; effects on guards carry; rests shown; durations said by where they are read).
  `docs/time_and_durations.md` is revised to it. Nothing is built.
- [x] Each effect counts down on the first turn of a round during which it takes place (2026-12-18, later): written into the
  time document (section 2.3) and its acceptance tests (section 8). What is carried in now counts on its bearer's first turn
  of each round, not at the round's end.
- [ ] Is my reading of it right (question 10): the relevant creature's first turn (the bearer's, the caster's, the holder's),
  not the round's first turn whoever takes it? Read so, 2 s of invisibility carried in goes at the end of its bearer's first
  turn, before the enemies after them act.
- [ ] Go through the skill review's table (`docs/skill_review.md`): which moves keep their time between a map and a fight
  ("Open for the designer" column). Quicken waits on your decision about its use outside a fight.
- [x] Pilot, counting and rest decisions superseded by the 20 December handoff. Detect Magic is 30 minutes. See the updated time document.
- [ ] The two rest sounds: yours to pick once the rests are built (empty slots until then).
- [ ] Wildfire is marked Loud with no Noise Tiles, so on a map nobody hears it. It is in the skill review's "For review"
  list: a distance, or leave it so.

## Prepared Actions (2026-12-18)

- [x] The designer approved the first Wind Shot slice in the 20 December handoff. See the trial guide for outstanding checks.
- [x] Its five questions (section 17): who a prepared move is "against" for Reads the Form; the gate of a spell cancelled as
  it goes off; the trigger area's size; Reads the Form once her reaction is spent on somebody she has not studied;
  after-landing passives for ordinary reactions. Answered 2026-12-18 and written into the proposal, its ledger rows and its
  acceptance tests (now 46).
- [ ] The two they leave open (section 17): Rampage's action back when a prepared move fells somebody during its owner's own
  turn; and the gates spent amplifying a casting cut short, given back with it?
- [x] On-hit passives on every qualifying hit (section 6a), and Reads the Form's free reaction apart from the ordinary one: built
  2026-12-24, in every game. What they left open is in the 24 December section below.
- [ ] Reads the Form's "once per round": it comes back at each of her turns, which is once a round while nobody of the party
  has a second turn (section 6). Nothing changed; to decide if extra turns ever come to the party.

## Reactions (2026-12-24)

To play:

- [ ] Enfina at 32 or more against somebody studied: let them walk off twice in one round. The first swing is free, the second
  spends her reaction. Is it clear on the screen which one you are being asked for?
- [ ] Erysichthon at 18: walk out of his reach. His Claw now drains 10 of your most health as well as hitting, as on his own turn.
  Fair, or too much on top of the hit?
- [ ] Ready a Light Swing, a Silence and a Sleep. The mend, the zone and the tether should come as on a turn of your own.

To decide (nothing was changed for these):

- [x] Titanfall's splash comes with Riposte too, from level 64 (you, 25 December).
- [x] Reads the Form is Enfina's, from level 32 (you, 25 December).
- [ ] Reads the Form counts a creature anybody has studied, not only one she has. Keep it?
- [ ] Moves with a quick time (Intimidate, Persuade, Deceive, Accusation) have none when readied, and land in full. A readied
  Breakthrough strikes without charging. Secondary actions can be readied, though the button says "Main Action". Which of these
  are as you want them?
- [ ] A reaction leaves out what a cast does as a cast: plasma through water, fire fanned by wind, barrels broken, chains and
  repeated castings, the offer of a ward. These are not on-hit passives, so they were left out. Should any come with a reaction?

## Ambush and stealth (2026-12-17)

- [ ] Play an ambush in Evergrove with Caught Off Guard as a trial: no reactions until their first turn, and no main action in
  it (it was the whole turn). Is sneaking up still worth it, and is it not too much beside Readying? (ledger, 2026-12-17)
- [x] Say whether what I decided while building it is right (`docs/stealth_design.md`, section 1). Answered 2026-12-18: a
  stun through the first turn spends the penalty; the AI keeps its ordinary positioning, with no ranged creature forced in
  (reworked so, `ambush` checks it).
- [ ] Still the builder's choice in it, if you want them otherwise: the danger view shows only what their secondary action
  reaches on that turn; Intuition says there is no blow to read; no readying on that turn. Consumables stay out of the danger
  view (answered 2026-12-18), and its legend now opens with your words.
- [ ] The words for it are wording section 23.
- [ ] Contested takedowns and Alithia's read of a takedown are written down, nothing built (`docs/stealth_design.md`, 3 and
  4): when you want them, the open points listed there.

## Saturday 19 December 2026 · Truth Studio

- [ ] Resume all partially implemented Studio proposals A–L from the guide and ledger. Finish remaining approved work, including multi-layer operations, conditional story coverage, AI explanations, atlas migration and preview parity. Verify the workflows in Godot.
- [ ] Investigate editor and sandbox shutdown warnings about resources, ObjectDB and RIDs. Compare identical isolated runs with Studio disabled and enabled, then reproduce, fix and test any leaks. Respect artist protection throughout.

## Truth Studio trial (2026-12-14)

- [ ] Try the [practice map walkthrough](truth_studio.md) in the optional plugin. Check Undo, save and reopen the new terrain, set an entry and compare guard previews with Scout.
- [ ] Copy a skill under a new key, inspect its effects and ranks, then test it against a real encounter. Check the sprite alignment preview at your usual editor scale.
- [ ] Try a conversation from two sections and check the quest journal and flag links. Review editor wording in section 16. Local review choices stay in the Godot cache.

## Erysichthon, played out (2026-12-18)

- [x] A Resuscitate on somebody he has drained: its weakening (a tenth each time) comes off the whole of their most health, and the
      drain off what is left, so Cyrus drained to 22 of 86 stands up with a most of 13 (under the quarter the drain keeps), 6 after a
      second, and 1 from the third (held at 1 now; it went below nothing). As it is, or never under the drain's own floor, a quarter of
      the weakened most (20, then 18, then 16)? Answered 2026-12-18: the weakening first, the drain kept and never cleansed, half of
      what results. That is what the code does now (13, 6, 1).
- [x] Then, once somebody is drained to the floor: which wins after a weakening, the whole drain (as now: 13, 6, 1) or the quarter
      floor (20, 18, 16, with part of the drain no longer counting)? Your answer keeps both, and after a weakening both cannot hold.
      And the same for the attribute Feast drains, which can go below nothing (40 drained to 10 comes to 6, 2, then -1 after three
      Resuscitates): at the least, hold it above nothing? Answered 2026-12-18: the floors take precedence after weakening, the
      recorded drain preserved. Built: 20, 18, 16 and 14 (health 10, 9, 8 and 7), the attribute held at its floor (10), all of it
      given back as taken. The log line for what comes back now says what each figure rose by (42, not the 64 on record).
- [ ] Try it in play: Cyrus drained to the floor by Vitality Devour, felled and Resuscitated, then his belly torn.
- [x] Feast and the danger view: Feast lands on all of the party wherever they stand, but the danger view (the danger key) shows only
      where his Claw and Chomp reach, so while he can Feast it marks ground safe that is not. Leave it, or say he can Feast (in the danger
      view, or over the turn queue)? Painting the whole field red would say nothing about where to stand. Answered 2026-12-18: a
      faint red wash over the whole field while Feast is a valid threat, under the danger stripes, which still show the worse ground,
      saying Feast is why, gone when he cannot Feast. Built the same day, in a commit of its own: the wash goes on exactly when his AI
      would Feast as his turn begins (none before Famished, none in Famished once his one Feast is used, every turn in Insatiable,
      none while he is stunned or hidden), under every other colour on the board.
- [x] "Possible" and "guaranteed": answered 2026-12-18, "Feast availability receives the translucent red background, while Intuition
      remains a prediction". Intuition is unchanged.
- [ ] Still open from it: should a read of his turn be undone as a phase that changes his turn begins (Famished bringing Feast), not
      only once his turn comes? Until then a read made before Famished still shows Claw and Chomp while the wash says he can Feast.
- [ ] Review the legend's new line, mine: "Red over everything: Erysichthon's Feast reaches everyone, wherever they stand"
      (`docs/wording_2026-12-10.md`, 25.1).
- [ ] See the wash in play: hold the danger key with Erysichthon in Famished, before and after his Feast, and in Insatiable.
- [ ] Once the artist has made them, a `belly_torn` animation in his Sprite Frames and his death in **Death Animation**: tear his belly
      with the blow that fells him, in a window, and see him double over, fall by his death and stay down.
- [ ] For what it is worth: played by the AI, the party lost his whole fight on both stages in about twelve rounds, never tearing his
      belly or throwing a fruit. That is the AI, not a player, so nothing was changed; say if you want the probe (`tests/run.sh
      erysplay`) to play the party better.

## Directing a scene (2026-12-17)

- [ ] Write a short trial scene on a copy of a map (a conversation file of your own): `fade_out`, `place` somebody, `fade_in`,
      `look_at` them, a `pose`, a `sound`, `bars`, `freeze` and a line with no speaker, then Skip it halfway and see the world end up as
      the whole scene would have left it. [The guide](scenes.md).
- [ ] Say whether the timings feel right: the view's 1.2 seconds to get there, the bars' size, the frozen picture's colour (ledger,
      2026-12-17).
- [ ] On an encounter of your own, fill in **Said In The Fight** (a conversation file and which title at which moment: `start`,
      `round:2`, `fell:<a name>`, `won`) and play it: are the moments the ones you need for the grove fight?
- [ ] For Erysichthon consuming himself: the artist makes the animation in his Sprite Frames, and you name it in his **Death
      Animation**. Should the fight wait the whole of it (at most 15 seconds) before his last words?
- [ ] Over a network, in a fight, only the screen and the sounds follow the host's words on the joiner (its own fight goes on). Is that
      enough, or should the joiner's fight wait for the words too?
- [ ] The editor's words for all of it are wording section 22.

## Those who live here (2026-12-17)

- [ ] On a copy of a map (not Evergrove until you choose), place an **Inhabitant** with a **Routine** of three or four
      **RoutineSteps** (walk, say a line, open a door, wait), and watch them go about it by day and at night. [The guide](creatures.md).
- [ ] Try each way of noticing the party (watches, greets, flees, comes for them) and say whether 5 tiles, 3 seconds and the
      placeholder's look feel right (ledger, 2026-12-17).
- [ ] Make a performance of two people meeting at a step, call it from a conversation (`do Actors.perform("...")`), and say
      whether holding the party and following them with the view is how you want the chapel's scene to play.
- [ ] Should a peaceful inhabitant with a fight be attackable from the map (Struck Starts Fight, on now, as any placed fight)?
- [ ] The editor's words for all of it are wording section 21.

## The story changing a place (2026-12-17)

- [ ] On a copy of a map (not Evergrove until you choose), add a **MapChange** waiting on a flag, paint a few tiles in a TileMap under
      it, put an Interactable under it too, and set the flag from a conversation (`do Campaign.set_flag("...")`). Watch it happen,
      leave the map and come back, fight on its ground, then undo it with its Until Flag. [The guide](map_changes.md).
- [ ] Decide where Evergrove changes after the chapel, and place the changes yourself. Mark what must always be reachable with a
      `must_reach` Marker2D and run `tests/run.sh mapchange`.
- [ ] Say whether it feels right: 1.6 seconds to spread, a shake of 8, the view held 0.9 seconds after (ledger, 2026-12-17).
- [ ] Should a change happening where a guard can see it alarm him? (It does not now.)
- [ ] The sound bank's `map_change` slot is a stand-in until there is a sound for it.

## Tall things, as painted (2026-12-17)

- [ ] Have the artist paint a few tall things to [the depth art spec](depth_art_spec.md): a statue or lamp post (As Painted, its
      foot marked), a roof whose eaves overhang, and a building's front for a Facade with a door in it. Tick Mipmaps in each
      picture's Import, put them on a copy of a map (or on Evergrove, when you choose) and look at them by day and night, in wind,
      and with somebody in front of and behind each.
- [ ] Look at a thing's shadow (its own picture, cast as the figures' are) at noon and in the evening, near a lamp and in the open.
- [ ] Say how much a hanging sign should swing in the wind (Sways 1 is a tree crown's turn; 1.5 was tried).
- [ ] The editor's words for it are wording section 20.

## Trees in parts (2026-12-17)

- [ ] Have the artist paint one tree as three pictures (canopy, trunk, roots) to [the tree art spec](tree_art_spec.md), tick Mipmaps
      in each picture's Import, and put it on a DepthPiece in Evergrove. Look at it with the view moving, in wind, at night, and with
      somebody in front of it, behind it and under it.
- [ ] In a fight on the Light stage's ground, look at the crate, pillar and statue with fighters in front of and behind them: they are
      now drawn among the fighters (they were under all of them).
- [ ] Say whether a tall tree at the edge of a wide view leans too far (at most 0.36, `Depth.TREE_MOVES_MOST`), and whether the
      Light stage's tree still looks as you liked it.
- [ ] The editor's words for it are wording section 18.

## Earlier requests

Everything that waits on you, as of 2026-12-11, sorted by the kind of work, so you can pick by mood and time. Tick a box (`[x]`)
when it is done, or tell me and I will. The long version, with the reasons, is `docs/where_we_are.md` "Waiting on the designer";
this is the short one. Nothing here is urgent: the game builds and every suite passes without any of it.

## Start here (my suggestion of what unblocks the most)

- [ ] Try the [Evergrove tools](evergrove_editor.md) on spare terrain. Check a side approach to stairs, a
      raised guard behind low and tall cover, a separated party entering combat and the fruit message.
- [ ] Review the interface and camera on keyboard and pad, especially F2, passive summaries, Devotion,
      scouting and regrouping, boss cues, steady camera and co-op. See wording section 15.
- [ ] When replacement art arrives, compare feet, eyes, belly, effects, shadow and outline in both facings
      and both forms before assigning a FigureCanvas to production content.

- [ ] Try the new spellbook at a long rest or at Dungeon Demo entry. Check the categories, open-ground preview,
      swapping a spell at capacity, loading a preset after locking a spell, and reviewing a co-op partner's choices.
      New wording is in section 14 of `docs/wording_2026-12-10.md`.

- [ ] Try Study on a battlefield object and on a breakable terrain prop, the three ways a hittable creature is marked, and the
      boundaries and aim warnings for melee reactions. The new words are in `docs/wording_2026-12-10.md`, section 13.
- [x] Play Erysichthon with the Rotten Fruit (Arena Mode): "honestly i feel like we are getting there" (2026-12-11).
- [ ] Play him again with the Rotten Fruit at 50 to his belly and 50 stagger (it was 30 and 30; the poison 25 and the 16 tiles as they
      were): does the party now recover after a Feast, or is it too easy? Experimental until you say (`docs/erysichthon.md`).
- [ ] Play him again with the Wildfire Gate Nade out of his belly and the six trees in two groups (Arena Mode), and say: does the nade turn a
      bad fight round or is it too much, can you get to both groups, are eight Gnawers a turn too many with every tree standing (one a tree,
      as it was), does only Cyrus and Prometheus throwing it leave the party stuck when neither is near, and should the laboratory's Stage C have
      the same. Each fight writes its numbers into `docs/lab_runs/`.
      (`docs/erysichthon.md` "The trees, and the fruit they drop" and "What falls out of the belly".)
- [x] Play Erysichthon at 18 once more and feel the new quick time, then say whether his lunge's quick time stays as it is, and
      whether Alithia and Prometheus answer it: half as long, and they don't, they just take no damage (2026-12-07; below).
- [x] Say where Lappy's three tracks came from and on what terms: Lappy says on their YouTube channel that anybody may use their
      songs with credit, not commercially (2026-12-07). The Credits page says so now.
- [ ] Find a sound for the quick time's lead-in (the slot `quick_time_comes`), and any others you have to hand
      (`docs/sound_slots.md` lists every slot).
- [x] The dungeon demo's questions (`docs/dungeon_demo_beat_chart.md`, "Questions for the designer") need no answer: Evergrove replaces it
      (2026-12-24).
- [ ] Set your name and email for git on this machine, so commits are yours without me passing them each time (see the end).

## Quick answers (a word from you is enough)

**Fights and characters**
- [x] Erysichthon's last lunge: four keys in one second now, half what it was ("Make Erysichton's quick time have half the
      duration"); Alithia and Prometheus have no answer, they simply take no damage (2026-12-07).
- [x] Quick times: the two suggestions you did not pick are not to be done (2026-12-07).
- [x] The Gnawer waves taken off Erysichthon's stages: they stay off, the Gnawers out of the trees work as you meant (2026-12-07).
- [x] Alithia's Unbowed VI: Choking Ash is removed (2026-12-07). Unbowed is six ranks now; the old VII, Stunned at 56, is Unbowed VI.
- [ ] The supporting enemy of Erysichthon's stages (or none beside the Gnawers out of the trees?).
- [x] Burn Through: kept at level 4, and kegs and doors keep their health (2026-12-07: "Kept as is").
- [x] The Physical Burn Through needs: a keg, an urn, a brazier and a charge 10, a door and a tar cauldron 18, a Cracked Wall 25, a
      Wall of Stone 48 - "Those are fine values" (2026-12-07).
- [ ] After Chapter I: Enfina's Juggernaut path, and whether Planted comes back anywhere (2026-12-07: "I'll be looking at
      juggernaut after chapter 1 is finished").
- [ ] After Chapter I: Night Hunter (D+ is my recommendation; its level, 24, is mine too).
- [x] Who draws lightning in a storm: nobody yet (2026-12-07: "None yet").
- [ ] Later, all after Chapter I: the OPEN rows of the ledger - Deep Corrosion's duration (5 or the handoff's 3), Corrosive Round at
      41 equal to the Gun, Venom Fan or Exposing Shot, Tripwire's burst. Resuscitate's gate stays as it is, and boss control
      resistance is Boss Immunities' already (2026-12-07).
- [ ] Later: secondary stats - more uses for each, which stat each contest tests, a stat point system apart from gear.

**Gear and the store**
- [ ] The name of Prometheus's armour kind ("Cloth" for now) and what would make it worth wearing.
- [ ] Hardened Leather and the Scale Coat (names and numbers mine); in the Dungeon Demo the Padded Jacket gives nobody anything.

**Outside fights**
- [ ] The outside moves' numbers (blind 12 s, scare 15, confuse 20 and the rest; the 30 s cooldown; heals landing on the worst hurt).
- [ ] Where Cleanse, Persuade, Deceive, Steal, Hack, Catalyst, Trailblaze, Grab, Slip Past, Sanctuary of Light, Recant, Illusory
      Dragon and Grand Design go in the outside table; which spells are Out Of Combat, and each move's Noise (142 have none).
- [ ] Poison Dart as the move that snuffs torches? More ways for Alithia in the light? Is Phantom Noise strong enough for Iris?

**Proposals waiting for a pick** (each doc has its own questions)
- [x] Elements, conditions and weather: all answered, and built where wanted (2026-12-10). To try it: Stealth Stages, "The Elements".
- [x] Corroded's numbers (25% and 40% of their Defense off) and Caltrops, one of the five metal moves (2026-12-11).
- [ ] Try Caltrops (Cyrus from level 8, a secondary action; on a map from the moves panel) and say whether its numbers stay: three turns, 0.3 of
      his damage a step, five tiles, one patch at a time, friends hurt too; and on a map, whether a guard stopped for 8 seconds is right.
- [ ] The elements' leftovers: the other four metal moves (`docs/proposals_2026-12-04_elements.md`, "Metal moves still to pick"); where Prometheus
      finds the Element Up book; the numbers that are mine (the ledger's rows of 2026-12-10).
- [ ] Paint them on real maps: ground that burns (the TileSet's Burns), a cliff or lava that kills whoever is shoved on to it (Deadly), shallow
      water (Water). The TileSet's tiles for the first and the last are placeholders of mine, and there is none for the second.
- [x] A quest system: built (2026-12-10), and Q6 and Q11 (2026-12-11). To try it: Stealth Stages, "Quests". To make one: `docs/quests.md`.
- [x] Quests: an arrow and a path on the ground for the player to turn on, each by itself, both off as the game comes (2026-12-11). Options or the map (N), "Show the way".
- [ ] Quests written by one of the four (Q6) and the four's own, from a rest (Q11): try both at the yard's fire. Then yours: one a chapter for each
      of them, or one each for the whole game; whether one put off too long is missed for good (as built, yes; a tick on the quest says no);
      each one's ink, and a handwriting font for each if you want one; every word of the try-it quest, its move (Loose Knot), charm and look.
- [ ] Quests: which of the map's three ways stay,
      now that they are three buttons side by side (Options or the map, "Quests on the map"); whether the path should be on as the game comes;
      and the real quests themselves. Five sound slots, `quest_*`, have stand-ins.
- [ ] The dungeon run: `docs/proposals_2026-11-20_dungeon.md` (its five questions).
- [ ] The card game as hacking: the gates' own cards, more Blessings, which hacks are how long and give which fragment.
- [ ] The rest of `docs/proposals_2026-11-19.md` (you said later), and section 18 of `docs/proposals_2026-11-07.md`.
- [ ] How the game feels: does the banner at the top go, now the prompt sits beside things? Should a thing that stands (a crate, a
      pillar) stop people? Keep the speaker stepping up in conversations?

**Words and keys**
- [ ] The glossary's 20 Terms (mine, editable in `data/glossary/glossary_book.tres`) and its key (F1, a pad's Share).
- [ ] Multiplayer's open values: the ping button, the 10-tile leash, the 12-tile cone, which enemies Protect Their Own, the camera's
      glide to a conversation.

## From the artwork audit (2026-12-11; `docs/art_audit_2026-12-11/`, the ZIP beside the project folder, `../artwork_audit_2026-12-11.zip`)

- [ ] Hand the ZIP on (to ChatGPT for the artist's guide, or to the artist).
- [x] Phantom Soldier stays Alithia's image, as the data has it. The question came from the dungeon's draft, which had it as an enemy
      in its lower chapel, and Evergrove replaces that (2026-12-24).
- [ ] The original tileset and the first icons are marked REVIEW: keep them, or have them redone?
- [ ] The party's other animations are 192 x 192 beside Cyrus's 384 x 384 idle: redrawn, or re-exported bigger from the artist's
      sources if she has them?
- [ ] Your own drawings (Erysichthon, the tree, the fruit, the door, the claws, teeth, tongue and shadow, the flame, the caltrop) are
      marked as placeholders by your word: for the artist to redraw, or to keep?
- [ ] The 25 GIFs of Prometheus's idle, three icons nothing uses and five icons that are another's exact copy: delete, or keep?

## Things to make (yours)

**Sounds** (`docs/sound_slots.md` has every one and what fills it now)
- [ ] The quick time's lead-in, `quick_time_comes` (new today; a stand-in plays until it is filled).
- [ ] The 16 silent slots (the day's own birds, insects, crickets, rain, wind and thunder among them).
- [ ] The stand-ins, about a hundred: the map's doors, steps, a takedown, a clatter, voices in a fight, the card game's, each move's
      travel and impact. The public build plays none of them, so these matter before it goes out.
- [ ] Your "sword" sound, for Sweep Strike, Chain Hook and Disarm; and where `frog`, `train_passby` and `funny_boing` go, if anywhere.
- [ ] The music in layers, if you want them: `<track>_wary` and `<track>_fighting` beside a track.

**Pictures** (`docs/art_slots.md` has every one: the file's name, its folder, its size, and what shows now. Most are files that do
not exist yet, so there is nothing to find until you save one there.)
- [x] The Sacred Tree and the Rotten Fruit (2026-12-11: yours, in the game).
- [x] The Powder Keg: your flame on a barrel (2026-12-11, in the game; broken it is still a placeholder, and the Brazier, Demolition
      Charge, Gale Urn, Tar Cauldron and Illusory Cover borrow it until they have their own).
- [ ] Cyrus's walk, throw and fight at his new idle's size (384 x 384 a frame); then the other three.
- [x] Erysichthon himself, as a placeholder: your two drawings, as he is and swollen with a belly to tear (2026-12-11, in the game).
- [ ] Erysichthon drawn and animated for good (`art/enemies/erysichthon/`; `docs/art_slots.md` "Creatures").
- [ ] Erysichthon's picture slots in `art/fx/erysichthon/`: the rake, the jaws, the tongue and Feast's shadow are yours (2026-12-11);
      the thread, a mote, a shard, his eyes and the belly's burst wait: `docs/erysichthon.md` "Picture slots".
- [x] A door: yours, in a fight and on a map, shut and open (2026-12-11).
- [x] The door's edge: yours (2026-12-11), also its top edge on its side.
- [ ] If you like: a broken door for a fight (it is your door whole for now; `docs/art_slots.md` "Doors on a map").
- [ ] The 2.5D slots in `art/terrain/depth/` (faces, tops, things standing): `docs/2_5d_plan.md`.
- [ ] The card game's looks (`data/card_looks.tres`; `docs/card_game.md` "Slots").
- [ ] The weathers for the calendar (`art/ui/weather/<weather>.png`), petals, leaves, a bird's shadow, a tether's thread
      (`art/fx/`), and shine masks if you want to try cloth in the wind (`docs/shine_masks.md`).
- [ ] Shallow water's own tile: a paler copy of the water tile (its alternative 1) stands in for it, and the TileSet's Water
      data (1 shallow, 2 deep) says which is which for anything you paint.
- [ ] What still shows the plain stand-in picture: the release check lists it (`tests/run.sh release`, then
      `release_report.md`).

**Words** (each of mine has a "Yours:" slot beside it)
- [x] `docs/wording_2026-12-04.md`: answered, and in the game (2026-12-10), but for the effects' names and card relics (12.48 to 12.58).
- [ ] `docs/wording_interface_2026-12-05.md`: M1.1 to M1.19 answered and in the game (2026-12-10); from M1.20 on it is yours. M3.47 and
      M3.48 (the Arena's party box) are gone from the game.
- [ ] `docs/wording_everything_2026-12-05.md`.
- [ ] `docs/wording_2026-12-10.md`: the new conditions, the moves, the quests, and (section 8) the trees and the Rotten Fruit.
- [ ] Does "her" read right on the Sacred Tree's page (your 16.3), where the line before it speaks of Demeter?
- [ ] Walls: still only a spell, an item or Enfina's blows hurt one, and everything else is told "Only a blow powerful enough can
      damage this." Should any blow hurt a wall instead?
- [ ] The bubble lines (placeholders, only Enfina's), the notes, the oddities' lines, the ten gate lines and the echoes on maps.

**Maps**
- [x] The dungeon demo's (the town and the six below it) are not to be made: Evergrove replaces it (2026-12-24).
- [ ] Water to paint where you want it in a fight's ground: shallow is waded and soaks, deep stops walkers, and both carry
      lightning and freeze under ice (CLAUDE.md "Water").

## Try by playing (every number is a proposal until you have felt it)

- [ ] The quick time's wind-up: 0.4 s, the view in by 7%, a 3-pixel shake, the world at a third of its pace, the edges darkening, the
      panel beside whoever reacts. And a wrong key costing 0.4 s. All on the Comfort dials in Options.
- [ ] Erysichthon at 18 (`docs/erysichthon.md` has the numbers measured there), the lunge (its quick time one second now), his
      growl and his hop back when he is already beside whoever he lunges at.
- [ ] How the game feels (`docs/feel_built.md`, both rounds), the depth numbers, the box at the party's feet, the water's rings.
- [ ] Water in a fight: twice the movement to wade, lightning through the whole body of water at half, ice for 3 rounds.
- [ ] The atmosphere: darkness timings, lightning indoors, the heat, fireflies, the after-fight beat, the weathers.
- [ ] Two players on two real machines, and once through a real router (the README's "Two players" says how, one PC included).

## Releasing and the house

- [ ] When to publish publicly on itch. The playtest build goes to the restricted page whenever you ask (`tools/release.sh --publish`).
- [ ] Before a public release: what to say about AI-made content on itch (graphics, sound, text, code) and, later, Steam. My answer of
      2026-12-11 is in `docs/handoff_2026-12-12.md` "Context that is written down nowhere else"; nothing is decided. It counts about 59
      icons of Claude's. With the 79 you confirmed on 24 December it is 138 of the game's 179 ([the art record](art_record.csv)).
      The stores' own pages, read on 24 December: [Steam's survey](https://partner.steamgames.com/doc/gettingstarted/contentsurvey) has
      to be filled in. It asks about what ships with the game and players meet (pictures, sound, story, translation), not about tools
      that save work. [itch's form](https://itch.io/t/4309690/generative-ai-disclosure-tagging) is required for asset packs and optional
      for games. It asks about graphics, sound, text and code, and its staff count code an AI wrote. The editor's own icons are not for
      players, but their 79 files ride in the public download: leave them out of it before saying anywhere that it has no AI art.
- [ ] Before the game is ever sold (a price, maybe even pay-what-you-want): Lappy's three tracks are free only when it isn't
      commercial, so ask Lappy then, or replace them. A free download, as now, fits their terms.
- [ ] Whether to ship the music as Ogg Vorbis (smaller), and whether to notarize the Mac build (needs an Apple developer account).
- [ ] Network Steps 4 and 5, when you are ready: a signalling server and a TURN relay for WebRTC; Steam once the game is there.
- [ ] Git on this machine has no name or email, so I pass yours on each commit. To set it once, in a terminal in the project:

```powershell
git config --global user.name "petrosleftsis-max"
```

```powershell
git config --global user.email "your-github-email"
```
