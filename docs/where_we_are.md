# Where we are

**26 December 2026, morning · Fear, "speed" and corrected texts.** The designer answered the questions at the top of [the to-do list](to_do.md). Fear keeps somebody away from whoever frightened them, where it was whoever stood nearest, and enemies go for the others meanwhile (suite `afraid`). Buffeted no longer slows, for now. What a player reads says "speed" for how far somebody can walk, and seven of the designer's condition texts are corrected ([which lines changed](wording_authorship.md#26-december--speed-and-their-texts-corrected)). Protective Strike's shield and Make It Count's mark stay when Enfina falls. All 213 suites pass ([the run](evergrove_pass.md#test-runs)). Next: a fight with Fear in it, co-op on two real computers, the condition texts still to be written, and section 5 of the 16 December brief once its text is here.

**26 December 2026 · The designer's answers, built.** They answered [the report](report_2026-12-25.md) the day before. The enemies have 28 numbers of their own, so they do what they did before the 100% rule. Breakthrough is one blow of ×1.0, Titanfall's splash comes with Riposte, and Erysichthon breaks a Wall of Stone when there is no way round. In the throwing trial walls stop a throw, and the Tar Cauldron breaks. The report's limits were worked through: Restart Stage takes back gold, gear and all else come by since arriving, what a move does on a map lasts through doors, saves and fights, and what is on a guard goes into the fight with him. Co-op was gone over for two players at one computer, and over a line made slow and lossy on purpose. That showed much, and it is mended ([each fault](evergrove_pass.md#the-designers-answers-and-the-limits-worked-through-25-december-2026)). Whoever has the first turn after an ambush has a whole one now. **26 conditions have the designer's own words,** word for word ([all of them](wording_conditions_2026-12-25.md)), and aiming at somebody Sealed shows theirs. Both computers need the same build for co-op (protocol 15). All 212 suites pass. Next: the questions at the top of [the to-do list](to_do.md), co-op on two real computers, and section 5 of the 16 December brief once its text is here.

**25 December 2026 · Dialogue Manager 4.3.0.** Updated from 4.1.0, as a change of its own. All 31 conversations come out as they did, and all 212 suites pass. A conversation is let go of once it is over, where each one stayed in memory until the game closed. The update refuses a whole file over an `elif:` with no condition. The church door's had one, which is `else:` now and plays the same, and `refs` reads every conversation for it from now on. **Each computer has to open the project in the editor once after this** (or run `tools/import_project.sh`) before the Project Manager's Run.

**25 December 2026 · Two answers, and two updates looked at.** Breakthrough strikes once (the designer: "breakthrough should strike once"). A second blow had been written into its file when it was made, so it does half of what it did. All 212 suites pass with it. Reads the Form is Enfina's, as it was. Godot 4.8 and Dialogue Manager 4.3.0 were looked at: [Godot waits for 4.8.1](to_do.md#updates-looked-at-on-25-december).

**25 December 2026 · All of it tested together, and one report of it.** [The report](report_2026-12-25.md) covers the reliability brief and the four things asked for beside it: what was built, what was mended, the tests, the limits, the questions, what to play first, and what could meet Codex's work. All 212 registered suites pass on it. Each set of changes is a commit of its own. The playtest build on the restricted page has it all.

**25 December 2026 · Throwing and moving things, a trial.** From the designer's brief of the day before. Everybody can throw what they have the Physical for, Enfina twice as far and twice as hard from level 16, and Prometheus's four winds carry things along. A thing goes off where it has come to, and everything once, however long the chain. It works in four fights made for it (Arena Mode's last four cards, levels 9, 18, 54 and 64) and nowhere else: nothing saved, nothing on a map, not in the public build. What aiming shows was held to 239 boards laid out at random, and each fight was played by hand, again from its moves alone and as a second player's computer hears it. New suites `throwing` and `throwntwice`, so there are 212. Found on the way and mended for every fight: the log said a blow at a barrel alone had hit nothing. [The rules, the tables and the questions](throwing_trial.md).

**25 December 2026 · Kegs side by side.** Two Powder Kegs beside each other set each other off without end, some 680 times each, and hurt whoever stood near every time. It was so on `main` too. Each goes off once now, and what goes off in the middle of a move no longer has that move strike somebody already felled. The new suite is `chains`, so there are 210. [The table](evergrove_pass.md#phase-2-what-lasts-moves-in-the-middle-of-others-tethers-walls-and-two-machines).

**25 December 2026 · Speed, starting up, builds, and the sound of a place.** The third phase of the reliability brief. Evergrove with 40 trees took 14.5 ms a frame and takes 1.6, and the Light stage went from 14 to 6.3. A copy of the project that was never imported, or only half, says so in its window, where it used to show a black one. The playtest build no longer carries the editor's own files, and `tools/release.sh` starts each build once before packing it. A place on a map can have sounds of its own, and a map can leave out any of fifteen effects the view adds. The new suite is `startup`, so there are 209. Nothing was built for players or published. [Each fault and each limit](evergrove_pass.md#phase-3-what-a-frame-costs-starting-exports-and-the-sight-and-sound-of-a-place), and [how fast each place runs](performance.md).

**25 December 2026 · Shared systems, checked and mended.** The second phase of the designer's reliability brief of 24 December. What lasts between a map, a save and a fight goes with whom and where it should. A move that comes in the middle of another no longer spoils it. A question in the middle of a move is asked of the player whose character it is, and the board waits for the answer. Enemies go round a wall when there is a way, and big ones can strike a wall on any side. A joiner's bags, purse and flags stay in step with the host's through a fight. No skill's or enemy's number changed. The new suites are `carried`, `interrupted`, `breach`, `replayed`, `heard` and `tethercost`. [Each fault and each limit](evergrove_pass.md#phase-2-what-lasts-moves-in-the-middle-of-others-tethers-walls-and-two-machines).

**25 December 2026 · Hurl and Grab on allies, Sealed, Buffeted.** Three rules the designer asked for that day. Enfina's Hurl and Grab work on an ally beside her and always succeed: the rules had both already, but the board refused every click on her own side. Nobody can be moved while Sealed, by any effect, unless the effect says so (Moves The Unmovable, on a move or a condition; nothing has it yet). Buffeted did move its target five tiles, in all eight ways, except on a turn lost to a Stun and on a summon's turn; now it does there too. The new suites are `onfriends`, `sealed` and `buffeted`. What waits for the designer is at the top of [the to-do list](to_do.md).

**24 December 2026 · Every move by all of its attribute.** The designer's rule: a move uses 100% of its attribute, an enemy's too, unless it says otherwise. It was 70% for everything but the heroes' weapon attacks. With a basic weapon that is 23% more at level 1, 33% at 18 and 39% at 64. Items, the heals that say their own share, contests and shares of health are as they were, and so are lightning and a place's own fire. Fire Burst, Zephyr Dart and Caucasus Shard take 6 off a tether now, and Fire Blast, Wind Shot and Rock Throw 10. **Enemies hit that much harder until the designer decides on the numbers that would give them back what they did.** Those are worked out and compared, not put in. The new suite is `scaling`, so there are 199. All 199 pass, `archetypes` after its setup was given more health: one Wildfire felled its whole party of flattened stats, so the turn it looks at never ended. [The report](attribute_scaling.md), and [all 64 levels](attribute_scaling_levels.md).

**24 December 2026 · Reactions, apart from Prepared Wind Shot.** From the designer's reliability brief of that day, its first phase. Two rules they approved on 18 December had only worked with the Prepared Wind Shot option on. They are ordinary play now. What a hit sets off (Tremor, Titanfall, Vitality Devour and the rest) works on every reaction too, for both sides. Enfina's free reaction (Reads the Form) is apart from her ordinary one, so one studied creature can draw both. Readied moves were found doing less than the same move on a turn, or doing it to the wrong person: fixed. The new suite is `everyhit`, so there are 198. [What changed and what waits for an answer](evergrove_pass.md#the-reliability-brief-24-december-2026).

**24 December 2026 · Health changes are easier to see.** The designer picked H1, H2, H4 and H6 from [the ideas of 12 December](handoff_2026-12-12.md#unfinished-or-waiting), and they are built. What a blow took stays on a health bar for 0.7 seconds before it shrinks (it was 0.25). The board's bars and a boss's show what was lost and what came back, as the portraits already did. A boss's number counts. Every bar shakes as it loses and glows as it gains, by the Screen shake and Flashes dials. When somebody falls, their bar empties before it goes. Two faults went with it: a portrait's number jumped after a blow instead of counting, and the big portrait showed a loss nobody had taken when the turn passed to somebody with less health. The card game's bars share the code, so they changed too. The new suite is `healthbars`. Every number is a proposal until the designer has tried it. All 197 suites passed on 24 December.

**24 December 2026 · Evergrove replaces the planned dungeon demo.** The designer's answer: "yes the dungeon demo will be replaced by the evergrove". [The draft of 4 December](dungeon_demo_beat_chart.md) and [its map brief](dungeon_maps_brief.md) are history now, and none of their questions waits. The Dungeon Demo already on the title screen is left as it is.

**24 December 2026 · The public build's check passes again.** The three "... Release" presets leave the Truth Studio editor plugin out (`tools/release_presets.cfg`, at the designer's word). It named two test files that a release leaves out, so the check failed. `tests/run.sh release` is clean now, and a test export for Windows holds nothing of the plugin and starts without an error. Each computer's own `export_presets.cfg` needs the same addition before a public build is made there. All 196 suites passed on this computer the same day, just before the change. Nothing is published.

**24 December 2026 · Back to the designer's other computer.** Everything that was only in this working copy is on `main`, at the designer's word: Codex's unfinished Inventory Back, menu prompts and Truth Studio work, the Evergrove map and its Auvren tileset, the Rotten Fruit's re-save and three Arena playtest logs. The artist's two new terrain pictures are there too: assistants may commit art now, marked as the artist's or a placeholder in [the art record](art_record.csv). The older pictures it had as unknown are the artist's too, but for the editor's own icons, which are AI-made (the designer, the same day). Still to do by hand: the sounds and music, and the editor's Truth Studio switch in `project.godot`. [Moving computers](moving_computers.md) has the rest; Truth Studio's completion is still to do.

**21 December 2026 · Prometheus.** The designer removed Kindling I, II and III. A spell gains no damage from previous casts in the fight. This includes prepared Wind Shot. The designer subsequently changed Wildfire to ×2.6, Intellect against Physical and 18 tether damage. It no longer applies Burn directly. The Gate Nade uses Item Power 40. Fire still interacts with terrain. All 196 registered suites have passing results across the [full run and focused reruns](evergrove_checkpoint.md).

**20 December 2026 · A and B adopted.** Hero weapon damage and armour permissions, shared spell timers, fixed tether damage and the associated exploration and combat changes now apply in every game. Only Prepared Wind Shot remains optional in the Enfina trial. The designer may revisit the numbers. See the [tuning guide](evergrove_trial.md), [level comparison](evergrove_growth.md) and [verification checkpoint](evergrove_checkpoint.md). The designer requested a restricted playtest. The local orchard and its encounter design stay with the designer. A live two-machine session and visual review remain open.

The two later design notes from 641fb0e were absent locally and are now in [the to-do list](to_do.md). The Cyrus tether multiplier and a boss dependent on its own tether are future work. Alithia’s tether protection and Cyrus concealing an attack’s origin also remain ideas only.

**19 December 2026, follow-up after the designer’s Arena playtest.** The dimmed screen was a failure to load the trial UI before Godot had scanned its new script names. The sheet and rest screens now use paths. With a copy of the designer’s existing script list, a mouse click opened the picker, Escape returned to the Arena, and reopening it started the fight. Technique targeting now uses the standard hit preview and its screen positioning. See the [before and after checks](enfina_trial.md#follow-up-from-the-designers-arena-playtest) and wording section 29. Everything remains uncommitted.

**Earlier on 19 December 2026, technique UI review.** In the [Enfina trial](enfina_trial.md) prepare a five-technique draft, swap, save local presets and inspect diagrams. The Main and Secondary panels now include prepared actions. Use the field or a portrait to choose a legal target and ally. Keep Fighting remains reactive. The reaction preview also applies in ordinary fights. The guide preserves the former flow, decision owners and observation tasks. Read section 28 of the wording review. Art direction remains with the designer and artist. All 195 registered suites passed. After UI refinements all 20 affected suites passed against the final scripts, including 182 trial checks and 31 reaction checks. No script errors were reported. Visual comfort and a live co-op trial remain unverified. Everything is uncommitted.

**Earlier on 19 December 2026, Codex continuation, uncommitted.** [Trial and playtest guide](enfina_trial.md) and [Evergrove batch 6](evergrove_pass.md). The game boots again. In Arena Mode use the extra button under Erysichthon for Enfina’s twelve-technique trial. On Evergrove, opt in through Pause. Loading a map save restores separated positions and ends the old call. The AI movement replay found no unreachable highlighted tiles in 32,265 checks. Inventory Back clears a pending transfer before closing. Wording sections 26 and 27 await review. The handoff lists ownership of the mixed working copy and outstanding checks. All 195 registered suites have passing results across the interrupted run and reruns. Enfina’s 141 trial checks include the real Arena launch. Manual playtesting is still due.

> Another assistant (ChatGPT, Codex) carrying the work on: start with `docs/handoff_2026-12-19.md` (what is under way), then
> `docs/handoff_2026-12-12.md` (how the project works), then this.

A handoff for a new Claude session, local or in the cloud. Read this, then
`CLAUDE.md` (which a session loads by itself) and the plans named below. Last
updated 2026-12-18 for the record of who wrote the game's words (`docs/wording_authorship.md`: the designer's own lines kept
verbatim, sixteen of theirs changed when they went in, all flagged, nothing reworded; everything else the player reads listed in
`docs/wording_the_rest_2026-12-18.md`; the workflow in `CLAUDE.md`), the drain floors and the Feast wash in commits of their own,
and the list of what GitHub does not carry to a new computer (`docs/moving_computers.md`). Before that the same day for the
designer's answers of that day: the danger view's legend opening with their own words, consumables
kept out of it; each effect counting down on the first turn of a round during which it takes place (the time document, a
proposal); the Prepared Actions proposal's five questions answered; Caught Off Guard's AI turn reworked to keep each creature's own
positioning (its own commit after batch 5's, the two going to GitHub together on the designer's approval), the
Prepared Actions first slice revised (`docs/prepared_actions.md`, a proposal) and the time document revised to their
decisions (`docs/time_and_durations.md`, nothing built). Before that the same day for Erysichthon's fight played out and its
technical defects fixed, the fourth built batch of the Evergrove pass (`fc38f0f`), and for the
time-and-durations review and the skill review's table (`docs/skill_review.md`, generated by the probe `skillreview`).
Previously updated 2026-12-17 for Caught Off Guard as a trial (no reactions until their first turn, no main action in it) and the stealth decisions written down. Previously updated the same day for directing a scene and words in a fight, the third built batch of the Evergrove pass, and for those who live in a place (routines, reactions, performances), and for the story changing a place (MapChange), and for trees in parts and tall things as painted. Previously updated 2026-12-14 for Truth Studio. Previously updated 2026-12-13 for Evergrove tools, scouting and interface trials. Previously updated 2026-12-12 for the handoff to other assistants (`docs/handoff_2026-12-12.md`, `AGENTS.md`), Codex's Study of objects, aim
cues and melee reaction reach (made easier to see), and a full run of every suite; before that the same day for each share of
Erysichthon's stagger said apart and "Aimed at" only for what a move strikes; before that the same day for the playtest build `5552fd2` published to the restricted page; before that 2026-12-11 for the artwork audit for the artist (`docs/art_audit_2026-12-11/`); before that the same day for the Rotten Fruit's belly blow and stagger raised to 50 (experimental); before that the same day for Erysichthon's belly torn and his trees eaten made plain, and the designer's claw marks, teeth and drawings of him; before that the same day for Caltrops, Corroded's numbers and Erysichthon finding his way; before that the same day for quests written by one of the four and the four's own (Q6, Q11); before that the same day for the Gate Nade out of Erysichthon's belly and his trees in two groups; before that the same day for the way to a quest, an arrow and a path on the ground; before that the same day for Erysichthon's trees and Rotten Fruit, the mistakes the designer's recordings showed, and one list of every picture still to make (`docs/art_slots.md`); before that 2026-12-10 for quests, the elements, Erysichthon's balance and the designer's wording answers; before that 2026-12-07 for water in a fight (the designer's 1.1, 1.2, 1.5 and 1.6 of the elements proposals); before that the same day for the designer's quick answers (Erysichthon's quick time halved, Choking Ash removed, the rest settled or put after Chapter I); before that the same day for Erysichthon's hop back before a lunge at somebody already beside him and Lappy's terms; before that the same day for the Physical Enfina needs to burst through things, and no "strength" in the game; before that the same day for readying the player for a quick time and the designer's to-do list (`docs/to_do.md`) and the sounds that were never imported; before that the same day for Erysichthon's last lunge, and before that the same day for no minigame but the stealth and the quick times in the public build and for the music and the sound effects on the Credits page; before that 2026-12-06 for the Credits page and the starting demo's last pictures drawn in code; before that the same day for Erysichthon's picture slots and the wording docs brought up to date; before that the same day for Enfina's walk through what she bursts, foresight naming everybody, the Gnawers out of the grove, Erysichthon at three quarters health and devoured health on the portraits; before that the same day for Minor Forcefield warding only its elements, the glossary's search box and a spot of the board that could not be clicked; before that the same day for the glossary (filters, search, links, terms, new marks, a key to look things up), Breakthrough at 20 and Erysichthon's fight set at 18; before that 2026-12-05 for several on one tile, devoured health, a turn ending on a fall and time slowed by it, then for impacts slowing time rather than stopping it, words that no longer lie on each other and a small area on Prometheus's World spells, then for Erysichthon's placeholder looks, bodies let out of him and the hints that his sheet has changed, then for his changes and approval after playing him and Minor Forcefield; before that 2026-12-04 for breaking things, Breakthrough, the prompt and the threads; before that, the same day, for the main and second attributes on the sheet and how the dark over unseen places looks; before that 2026-12-03 for nothing behind a cracked wall; before that 2026-11-28 for hiding places better on maps; before that 2026-11-27 for the card game's "try them all" and as Prometheus's hacking (see "Done recently"); before that 2026-11-07, after the
designer's messages of that day; before that 2026-10-31, after Steps 2 and 3 of the network play (LAN, and online
by UPnP), the designer's additions to it, the pictures, stores and dragging
across the network, the placeholder projectiles, and everything in
`docs/move_feel_proposals.md` but moves coming down from above or up from
below - and then pictures searched together, stores shared, and the camera
drawn to the other player's conversation; then the designer's round of
2026-10-31: co-op on one screen under the network's rules (a picture both
players', a pointer each; the camera drawn to a conversation), Party
Management for whoever joins and with portraits, the host's address copied with
a button, the familiar's own key, attacking moves starting placed fights, the
outside Spells tab as the fight's with the Gates of Iris, Invisibility only
there, and Cover Leap gone. Steps 4 and 5 wait on the designer.

## Prepared Actions, the first slice revised (2026-12-18)

[prepared_actions.md](prepared_actions.md), a proposal: nothing is built until the designer approves it. Prometheus prepares
Wind Shot on a fixed tile with a trigger area marked apart from it ("a creature of the other side his side can perceive stands
in it"). It is paid as a cast when prepared, goes off by itself spending his reaction, waits while he cannot react or reach,
is cancelled by his own walk and brought back by Undo Move, can be cancelled by hand, and lapses at his next turn (slice 1
only). Brought forward: the question to give a preparation up for a paid ordinary reaction (never for a free one), one
initiative order for what a moment sets off, and Reads the Form for prepared moves. The old Ready choices are off for the
player in slice 1, their code kept. The designer answered its five questions later that day: Reads the Form judged by who is
in the impact area before the roll, a casting cut short by InstaHack or Gate Devour given back, the trigger area sized by the
player from one tile to the move's whole area (Wind Shot's is a cross of five), her free reaction apart from her ordinary
one, and on-hit passives on every qualifying hit, reactions included, for both sides. Two questions left, 46 acceptance
tests, nothing built.

## Erysichthon's fight, played out (2026-12-18)

The fourth built batch of the Evergrove pass ([evergrove_pass.md](evergrove_pass.md)): technical defects only, nothing about him
changed (his numbers, moves and behaviour are the designer's). A probe, `erysplay`, plays both his stages out with the AI on both
sides from eight starting points each and checks what his rules say should never happen; in sixteen fights it found nothing wrong.
Fixed: a Resuscitate on somebody he had drained stood them up over their most health, and that most fell below nothing after a third;
"badly hurt" was never said by somebody drained under a third of their health; a belly torn by the blow that fells him stood him back
up at the end of his death; his `belly_torn` animation could never play while his swollen frames were on; both his stages warned at
every start that he could never get away, though he never breaks; and the danger view left out the six tiles his second set of blows
springs, from Famished. The designer answered both on 2026-12-18. **The drain floors win after a weakening**, built in a commit
of its own the same day: the whole drain stays on record (`Combat.drain_recorded`, `comb.drain_floors`), and only what is above
the floor of the weakened figure counts (`drained_of`), so Cyrus drained to 22 of 86 stands up on 20, then 18, 16 and 14, his
Self held at 10; torn open or fallen, the belly gives it all back, and the log says what each figure rose by. A drain is measured
on the figure itself, not on a lift passing over it. **The Feast wash**, built in a commit of its own the same day: while his AI
would Feast as his turn begins, the danger view washes all the open ground red, under every other colour on the board, and the
legend says Feast is why (its words mine, waiting on review); Intuition stays the prediction it is ([to_do.md](to_do.md)). Suite `erysichthon`, the probe `erysplay`. Committed on its own (`fc38f0f`); the designer approved it going to GitHub with
the Caught Off Guard commit after it, once both were verified together with the sounds and music present (2026-12-18).

## Time, and the skill review (2026-12-18)

**Revised the same day to the designer's decisions** (A: six seconds off at each round's end for what is carried in; B: what
begins in a fight counts its creature's first turn in each round, a trial; C: one authority for each effect; guards carry;
the pilot is Detect Magic; rests shown over five and ten seconds with the designer's words, the long rest eight hours; the
skill table flags Wildfire for review). What follows is the first version's summary, which still stands as a review.

The designer's decisions of 2026-12-17 on time (a round is six seconds, provisional; timed abilities keep what is left
between a fight and a map; thinking in a fight uses nothing; a short rest is an hour; time is shown passing at rests and in
the story; no clock on screen by default) are written down with a review of what there is and three proposals in
`docs/time_and_durations.md`. **Nothing is built**: the shared record (`Campaign.timed_effects`), the skip signal and the
round count wait on the designer's yes, as do rests shown through TimePassing and a Duration glossary term. Found on the
way: map effects are the map scene's own, so they are lost on a map change and in a save; a lure, Detect Magic and a hiding
spot go on counting through a conversation, and a flare through a menu; a map's fire and ice beat (ten seconds) is taken as
a round in a fight (`Combat._begin_fires`); Wildfire is Loud at no distance.

`docs/skill_review.md` is every move and passive of the four, by level, in a fight and on a map, what it spends, how long it
lasts, its noise, what carries over, what the ledger and the progression sheet say, and what is open. It is generated:
`tests/run.sh skillreview` writes it beside the logs (`tests/probes/skillreview_test_driver.gd`); copy it over the docs one
after any change. Its "Decided" column takes a ledger row whose Variable begins with the name or whose Source names the file.

## Caught off guard, and the stealth decisions (2026-12-17)

The designer's decisions on ambushes and takedowns ([stealth_design.md](stealth_design.md)). Built, as a trial to play in
Evergrove: being caught off guard no longer costs the whole first turn. Until their own first turn begins they cannot react at
all (a Readied move or a free reaction neither), and as it begins the condition comes off and that turn has no main action; they
walk, use their secondary action and keep their place in the turn order, and a stun through that turn spends it (the designer,
2026-12-18). The AI plays that turn as a turn of its own sort with no blow in it, reworked to the designer's review of
2026-12-18: a ranger or caster keeps its distance on the safest ground it could still strike from next turn, a close fighter
takes the tile it would strike from, a healer stays with its side, nobody is walked in for nothing. The danger view shows only
their secondary action's reach, and Intuition reads no blow coming. Written down only,
nothing built: what takedowns are for (confirmed: a way to shape the coming fight, rarely the whole of it, with no caps and no new
detection), contested takedowns (experimental) and Alithia's read of how open an enemy is to one (a direction, her three lines
kept word for word). Suite `ambush`. Committed on its own after batch 5's, on the designer's approval (2026-12-18), with the
danger view's legend opening with their words. Checked the same day with 43 suites, batch 5's own among them: all pass (`outside` failed one timing-sensitive check once and passed twice more; see batch 6 in `docs/evergrove_pass.md`). The Prepared Actions work (the larger Readying) is a proposal waiting on the designer.

## Directing a scene, and words in a fight (2026-12-17)

The third built batch of the Evergrove pass ([evergrove_pass.md](evergrove_pass.md)), tools only, not a word of the story written
([the guide](scenes.md)). A scene is still a conversation, and its `do` lines can now also fade the screen to a colour and back, flash
it, bring bars in, freeze the picture, send the view to somebody or somewhere and give it back, shake it, have somebody play an
animation once or stand in one (kneeling, say), play the artist's own animations, play a sound, take somebody from sight, wait for a
flag, and have a change of the place come about at once. Skipping a conversation runs all of it to the end at once. A fight can have
words said in it: before the first turn, as a round begins, at any moment the fight raises (a boss's phase, somebody falling, a part
broken) and as it ends, each once, the board held while they are said, and their commands direct the fight's own view and figures.
Somebody can fall by an animation of their own, and the fight waits for it. Fixed on the way: "fell:" was never raised for an enemy
knocked out (the usual way the party fells them), so a late arrival waiting on it never came. Suite `scenes`.

## Those who live here: routines, reactions and performances (2026-12-17)

The second built batch of the Evergrove pass ([evergrove_pass.md](evergrove_pass.md)), tools only, nothing placed on any map
([the guide](creatures.md)). An **Inhabitant** is somebody who lives in a place: peaceful, neutral or hostile (and changed by a
flag), talked to or fought, drawn as their creature's figure or a placeholder. A **Routine** of **RoutineSteps** under an
Inhabitant or a Guard says what they do: go somewhere, face something, pose, say a line (overheard if the party is near), open a
door, light a lamp, set a flag, start a fight, wait for a while, for a flag, or for others to meet them there. Which routine is
followed is the story's to say (a flag, a clue, a fight won, a quest over, the hour). Seeing the party they can watch, greet, flee,
or come for them and call others. A routine marked as a **performance** plays only when called, from a conversation
(`do Actors.perform("rite")`) or a flag: everybody in it begins together, the party is held and the view follows them, and once
over it never plays again. Under a guard a routine is his beat, and he comes back to it after looking into something. Fixed on the
way: an Hours with an Elsewhere moved its node every second (nobody under one could walk), and showed a won fight again. Suite
`routines`. Also: the new classes of this batch and the last are reached by their paths, so a game run from the Project Manager
after a pull, before the editor has scanned them, still opens (CLAUDE.md, "New scripts and pictures").

## The story changing a place (2026-12-17)

The designer's Evergrove technical pass is under way, in batches; where it stands and what comes next is
[evergrove_pass.md](evergrove_pass.md). The first built batch: a **MapChange** node changes a place when the story says so (a flag, a
clue, a fight won, a quest over), and a second flag can undo it. It paints tiles over the map's own, brings what is under it, and takes
things away or breaks them. With the party there it is seen happening: the view goes to it, it spreads out with dust, a shake and a
sound, and everybody is held until it is over. On arrival it is simply so. A fight on the same ground has it too, and a change in the
terrain can happen at a moment of a fight (a boss's phase). Nothing is placed on any map: where Evergrove changes is the designer's
([the guide](map_changes.md)). Anything that changes a map's ground now reads all of it again (guards' sight and routes, hidden rooms,
light, depth) and moves anybody off ground that closed; the shifting archive room does the same now. A grate placed for the familiar was
lost whenever the ground was read again (a barrel smashed, a sluice turned): fixed. A check finds anything a change could make
unreachable. Suite `mapchange`.

## Tall things, as painted (2026-12-17)

The second half of the depth work in the Evergrove pass: what the artist can paint for everything else that stands up
([the artist's spec](depth_art_spec.md); placing it, [depth on maps](depth_on_maps.md)). A DepthPiece's picture can be drawn
As Painted (its own size, placed by a point marked on it, at a scale), flipped, and given Sways in the wind. A thing that stands
(statue, pillar, lamp post, crate, railing) stands on raised ground rather than sunk into it, and with a picture casts it as its
shadow by the figures' own rule. A Facade paints a building's whole front as one picture over a run of walls, its gable or sign
rising over the wall's top and its lintel over a doorway. Wall faces and tile tops can be painted wider than a tile and are laid
over several in turn; a face over raised ground is cropped where it was squashed; a Facade's and a terrace's face take a normal
map. Nothing already placed changes: pieces are Stretched by default and no piece on a map has a picture yet. The `depth` suite
covers it, and art-free frames of a statue and its shadow at noon and in the evening, a hanging sign in wind and a front were
looked at. Not seen yet: any real painted piece or front. What still holds the artist back is the spec's last section. Every
number a PROPOSAL (ledger); editor words, wording section 20.

## Trees in parts (2026-12-17)

A tree's canopy, trunk and roots can each be painted now: Tree Art on a DepthPiece of Kind Tree, each picture joined by a point
marked on it ([the artist's spec](tree_art_spec.md); placing them, [depth on maps](depth_on_maps.md)). The trunk stands among the
figures, sorted by its foot and seen through about whoever is behind it; the roots lie under everybody; the canopy is the crown as
before, held at the trunk's top, so the two never part as the view leans them and the wind sways them. A taller tree leans more
(`Depth.tree_moves`); the Light stage's tree leans and looks as before, its trunk now among the figures. Tree Size and Flip vary one
tree. Two fixes on the way: a thing that stands (crate, pillar, statue, lamp post, railing) is drawn among the fighters in a fight,
where it was under all of them, and a tree's reflection in water is turned over about its foot, crown and all (the crown was
drawn upright, out of place). The `depth` suite covers it. Not seen yet: a real
painted tree, and the things that stand in a fight with real figures. Every number a PROPOSAL (ledger); editor words, wording
section 18.

## Artist protection (2026-12-14)

All artist originals and future batches are off limits to AI. Read [artist safety](artist_safety.md). Since 24 December 2026 assistants may commit and push them, marked as the artist's or a placeholder in [the art record](art_record.csv).
Studio protects the full art tree and known image formats, including import settings. Numbered previews save
new references under animations/. The designer can double-click Save Artist Work.cmd to back up all art or
drop one batch folder onto it. A first local snapshot verified 1,505 files. No originals were changed or staged.
The updated full run passed all 189 suites including 36 Studio checks. The synthetic backup revision test
and isolated editor preview of a numbered sequence also passed.
Studio completion and shutdown warning investigation are scheduled for Saturday 19 December. See to_do.md.

## Truth Studio authoring trial (2026-12-14)

The designer approved the editor proposals A through L. The optional plugin lives in `addons/truth_studio`.
Enable it locally in Project Settings → Plugins. See [the editor guide](truth_studio.md) for the workflows and
limitations, including which previews are illustrative. No scenes or authored values are part of the change.
Read `docs/designer_protected.json` before editing. The designer is building Evergrove. Do not stage the orchard,
the local Rotten Fruit resource or project settings. Editor phrases and trial defaults are proposals (wording §16).

Use `tests/run.sh studio` for the authoring regressions and `tests/run.sh` for all 189 suites. Godot editor and
sandbox checks require a separate project copy with the plugin enabled. The final clean-copy run of tests/run.sh passed all 189 suites on 2026-12-14, including 30 Studio assertions. Isolated headless editor smoke covered a sheet preview,
all map views and a terrain stroke with native Undo. All seven launch modes reached their startup checkpoints.
Godot reported resources still in use during shutdown. The harness does not exercise pointer
input, display scaling or saving from the Inspector. Still to verify by hand are a
complete authoring pass, placement marker saves, art alignment, dialogue branches and live patrol timing.

## Evergrove and interface trials (2026-12-13)

Start with [the editor guide](evergrove_editor.md). No orchard map, encounter, art or scene edits. TerrainKit writes a
new TileSet copy. TerraceEdge connects a single foot and upper cell. GroundOverlay is decorative. OrchardFruit reads the
real throw range. FigureCanvas is opt-in. Test art and patrols on a scratch map first. Raised endpoints look over low
cover in guard vision and the party's view of guards. A valid matching raised start is retained in the encounter.

Try Ctrl, Scout with Cyrus and the two-step Return or Call on a watched map. Waiting companions remain vulnerable.
F3 cycles nearby interactions. F2 or LB + Y inspects information. Try the searchable fight history, payment and
Devotion marks, reaction paths, steady camera, equipment comparisons, quest journal, transcript, rest report,
save and co-op feedback, quick time prompts and card cues. Passive summaries expand inline by source. S2 and H2
were excluded. See the 2026-12-13 ledger entries and wording section 15 for proposals. Presentation needs human review.

Verification on 2026-12-13 with the Windows Godot 4.7.2 console build and `tests/run.sh` passed all 188 suites
in one run after fixes to portraits, stealthkit, stages, net and combatview. The harness copied the working project
including local editor changes. The orchard, project.godot and the local Rotten Fruit resource resave are outside
the commit. No visual acceptance test of the designer's scene or replacement artwork was performed.

## Spell preparation at a long rest (2026-12-12)

The designer approved the whole spellbook proposal, also used at Dungeon Demo entry. In `ui/prepare_spells.gd`, filter
or search on the left, check prepared and always-prepared spells in the middle and inspect the caster's details on the right.
The i button holds a preview. The diagram in `ui/spell_diagram.gd` shows base reach and area on open ground, aimed east.
At capacity, pick a new spell and then the unlocked one it replaces. Undo restores picks and locks. Done asks before
leaving usable space empty. The party strip shows confirmed lists for inspection, keeping drafts with their controller.

Named presets and the choices seen at last confirmation are per character in Campaign saves and Net menu changes.
Loading preserves current locks, skips ineligible spells and stops at the current limit. The star means newly available
since the last confirmation. Old saves start with neither presets nor stars. The limits and casting rules are unchanged.
Wording and appearance are PROPOSAL (wording section 14). Coverage in `preparespells`, `net` and `saves`.

## Study objects and see hits and melee reactions on the board (2026-12-12)

Built by Codex (ChatGPT) while the designer's Claude usage was at its limit, from its own proposals; Claude reviewed it, ran the
suites and committed it the same night. The designer: "they seem to work well, but the range isn't that easily visible" - so the
reactions' reach now has a faint striped wash over its tiles as well, and edges three pixels of the screen wide over a dark backing
at any zoom (`CController.reach_line_width`, `_keep_reach_lines_wide`; PROPOSAL, ledger "Melee reaction reach: easier to see").
CLAUDE.md "Studied things, who an aim can hit, and melee reactions on the board" names the parts. The full run found the cues
reading `id` off combatants that have none (the `light` suite's stand-ins); they ask `get("id", -1)` now.

The designer chose both kinds of object sheets, all three targeting cues, and both reaction displays. **Study** opens a battle
object or a breakable map prop's sheet and keeps it available under **C** for the fight. A barrel under a creature can be chosen
in the existing target picker. The sheet reads health, restrictions and object effects from their current data.

While aiming an attack, a ring, a figure outline, a brighter board health bar and a marked turn-order face show which visible
creatures the skill can catch. The current aim strengthens those marks on who it would hit. Dashed boundaries show where an
enemy can react to entering or leaving its melee reach. The aim prompt warns of a possible melee counter too. Poisoned or a
spent reaction takes the corresponding warning away. The visual values and new words are proposals, recorded in the ledger and
`docs/wording_2026-12-10.md`. Suites `hudlook` and `reaction`.

## Stagger said share by share, and "Aimed at" only for what a move strikes (2026-12-12)

The designer, after two fights with him: the Rotten Fruit "gave weirdly big stagger during his final phase? more than double the
normal amount". Every fruit gave its 50 (`docs/lab_runs/2026-12-12_004945_*`); a fruit that tore his belly also brought the tear's
share, 0.75 of what the belly held at its fullest - 136 in Famished after his Feasts - and the log said only the fruit's 50 with the bar
already full. Now each share is its own line (`Combat._stagger_said`, `stagger_from`) and the tear's floats over him; the numbers are as
they were (the designer chose that over changing the rule). And the aim prompt's "Aimed at the <part>", and the part the board lights,
are only for a move that strikes it (`Combat.part_struck_by`, `strikes_parts`, `blow_lands_at`; the designer: "don't show the 'aimed
at [body part]' if the selected skill doesn't actually aim/hit it"): no charge, throw, hack, area or move without damage, and from inside
him the belly whatever is pointed at. Wording in `docs/wording_2026-12-10.md` section 12. Suites `rottenfruit`, `erysichthon`, `glutton`.

## The artwork audit, for the artist (2026-12-11)

The designer's artist is back, and asked for an inventory of every picture to make, replace or update, with pictures of what stands in
now, to be handed to ChatGPT for an illustrated production guide. Made by reading the files and running the game (no art made or changed):
`docs/art_audit_2026-12-11/` has the text (654 rows, `artwork_inventory.csv` and `.md`, `discrepancies.md`, `unverified.md`); the whole
of it with its pictures (contact sheets, copies of the art, the game photographed - effects mid-flight, Erysichthon's fight frame by
frame, every map and its placed things, thirteen fight boards, the interface) is `../artwork_audit_2026-12-11.zip`, beside the project folder, where `tools/release.sh` (which empties `export/`) cannot reach it (106 MB, not in
git). The drivers that photographed it were scratch files, not suites. Priorities follow the designer's scope of that day: the
production creatures (the six originals, the Mimic's art kept, and Erysichthon, Gnawer, Alchemist, Summoner, Bound Beast), Kindled Hound
low, Illusory Dragon deferred, the carrion and the experimental enemies out; Chapter I's moves worked out from the data (Required Level up
to 18, spells of the first three gates). Found on the way: the release check's "Pictures still to draw" misses every slot named at run
time or set in the Inspector (the 2.5D slots, MapLife, the weathers, portraits, the card game's looks, condition marks, equipment and
passive icons...); `docs/art_slots.md` gives item icons as 256 where all 179 are 64; Alithia's and Prometheus's "attack" plays only
on Break Free; five pairs of icons are the same picture; Phantom Soldier is Alithia's summon in the data and an enemy in the dungeon's
chapel draft. The designer's questions it raised are in `docs/to_do.md`.

On 2026-12-12 the designer asked for the playtest build on the restricted page before anything else: `5552fd2` is there, all three
channels (labelled `-dirty` for the editor's own unsaved change to `project.godot`, the dream stage's quests conversation added to its
translation list). The public page is untouched.

## Erysichthon's belly torn and his trees eaten, made plain (2026-12-11)

The designer picked B1, B2, B4 and T3 of my suggestions and his claw marks on the trees: his belly bursts green as it is torn, the world
slowed a beat, a rip, him doubling over; what it held flies home one thing after another and the log says who has what back; fed from a
tree he shows "+26 eaten", a green thread from the tree, his bars lit green and the heal in the log; a tree he claws flinches as an enemy
does. Their own claw marks and teeth are in (`art/fx/erysichthon/claw_rake.png`, `chomp_jaws.png`, three times their size), and their own
drawings of him, which they call placeholders still: his figure in place of the borrowed Barbarian, swollen while his belly holds
something to tear (`art/enemies/erysichthon/`, `CombatantDefinition.belly_frames`), and the drawing bigger as his boss reveal's portrait.
Their flame is on the Powder Keg, over the barrel the board paints (`art/objects/powder_keg_*`); their door is the door in a fight and
on a map, shut, open and edge on (`art/objects/door_*`, `art/terrain/depth/door_*`, their edge on its side as the top too); and
their tongue and Feast's shadow are in, turned to lie from him to the tip (`art/fx/erysichthon/`). A picture slot for the burst, an
animation slot for doubling over and a sound slot for the rip wait on them (`docs/art_slots.md`, `docs/sound_slots.md`). Everything in
`docs/erysichthon.md`, "His belly torn, and his trees eaten, made plain"; the words in `docs/wording_2026-12-10.md` 11. Suite `erysichthon`.
The next question to them: how to make it clearer how much a bar went up or down (suggestions in this session's last answer).

## Caltrops, Corroded, and Erysichthon finding his way (2026-12-11)

**Corroded** takes 25% of their Defense off and **Deeply Corroded** 40% (they were 10 and 20; the designer picked my suggestion).

**Caltrops** is Cyrus's, a secondary action from level 8: a patch that hurts whoever walks over it at every step, beside any other zone, on any
ground somebody can stand on, barrels included; a barrel broken under them takes those on it with it. On a map he strews them from the moves
panel and picks them up again. What it all does, and which parts are mine: `docs/proposals_2026-12-04_elements.md`. Suites `caltrops`, `aimed`.

**Erysichthon** stood still in the designer's recording because his own Gnawers had walled him in and he made for Cyrus in a straight line. He passes
over them now and stands over them, as over barrels, seen through where they are (the designer's way; my first had them step aside), and whoever closes in takes the way there is (`docs/erysichthon.md`, "Finding his way"). Every creature
does. The Gnawers come out of a tree from its second turn on.

**Two things that changed for everybody besides:** a walk takes the way clear of ground that hurts, when it is no longer than the other; and
somebody bigger than a tile is hurt by burning ground any part of them treads on, where only their corner counted.

**Waiting on the designer:** Caltrops' numbers once they have tried it, and the four other metal moves.

## Quests: written by one of the four, and the four's own (2026-12-11)

"Id like to try out Q6 and Q11." Both are built as they were described (`docs/proposals_2026-12-10_quests.md`), each an option that does nothing left
alone. **Q6**: a quest's page in the ink of whoever wrote it, their name at its foot, the others' notes in the margin, and a line the writer left out
until a flag has them own up. **Q11**: a rest has the line "Cyrus has something to say", and his conversation begins his quest or is put off; a
conversation can ask who leads and who is there; an ending can give one of them a move or spell nobody else can have, gear, or a look of their own.
To try both: "Quests" in Stealth Stages, the fire in the yard, then the pedlar in the stores and Bera along the ditch. It goes one way with Cyrus
leading and another with Enfina. `docs/quests.md` says how to make one; suite `quests`. All of the try-it quest's words, the four inks, the move
(Loose Knot), the charm and the look (a blue wash over Cyrus) are stand-ins.

**A bug found on the way**, older than this: opening somebody's Moves page, or the moves panel on a map, wrote their secondary and path moves into
the character itself until the game was closed, and a boss phase's immunities stayed on the creature for its next fight the same way. `Array(x)` of an
array is that same array in Godot; every such place takes a copy now.

**Waiting on the designer:** one a chapter for each of them, or one each for the whole game; whether one put off too long is gone for good (as
built it is; a tick keeps it); the inks, and handwriting fonts if they want them; and the writing.

## Erysichthon: the next iteration (2026-12-11, experimental)

After playing him with the fruit ("honestly i feel like we are getting there"), the designer's "Next Encounter Iteration": help for a party on
its back foot out of the encounter's layout, with no number of anybody's changed. Built, in **Arena Mode's stage only** ("Do not change ...
other encounters": the laboratory's Stage C keeps its four trees and its Potent Cure Potion, and the `lab` suite expects the difference):
- **A Wildfire Gate Nade** falls out of his belly the first time it is torn open, once a fight, onto the ground by it where the party can walk to.
  Use from beside it asks: throw it there and then, or keep it ready, putting something down for it when there is no room. One action, whoever it is:
  Cyrus's secondary one. Only Cyrus and Prometheus can throw it, as out of a bag (the designer, having read of it: "to throw or otherwise use an
  item, they should still meet the prerequisite"); anybody can keep it. Gate Devour has no say. It lies there as its own icon (theirs too)
  (`docs/erysichthon.md` "What falls out of the belly"; suite `pickup`).
- **Nothing is written under his stagger bar** any more ("The player should be able to learn that intuitively anyways").
- **Six trees** at half his health in place of four, three to the south by the party and three to the north. One Wildfire destroys all of a
  group, and none reaches both (suite `rottenfruit`).
- The fight's file in `docs/lab_runs/` says who threw a Gate Nade, with which action, how many trees it caught and destroyed, and how long after the
  last Feast and the last torn belly each tree went.

**Waiting on the designer:** playing it. With every tree standing he calls eight Gnawers a turn now (one a tree, the rule unchanged; it was six).

## Erysichthon: the trees, the Rotten Fruit and the recordings (2026-12-11)

The designer played him, sent two recordings and a specification, "Rotten Fruit and Environmental Counterplay", approved for trying out. All of
it is built (`docs/erysichthon.md` "The trees, and the fruit they drop" and "A reading of him is his whole turn"; suites `rottenfruit` and
`erysichthon`): two trees at first and four more at half his health, a Rotten Fruit out of every tree destroyed, thrown for one Use (38 poison,
50 to his belly, 50 stagger: both 30 until the designer's further playtest the same evening, experimental). What the recordings showed is put right: read by Alithia he swung at nothing or stopped too far away; Feast
swallowed Enfina at 14 health where it should have felled her; a reading of Feast named one of the party and it took all four.
Arena Mode's fight writes its numbers into `docs/lab_runs/` each time. The pictures of the tree and the fruit are the designer's.
**Waiting on the designer:** playing it, and whether he is still too easy or too hard once the fruit is in use.

## Quests (2026-12-10)

Built from the designer's picks (`docs/proposals_2026-12-10_quests.md`, with their answers): a quest is a file in `data/quests/`, its page is in
the Journal, and `tests/run.sh quests` fails on one that could get stuck. By option, quest by quest: a question to answer, a Journal that was wrong,
several ways out and the chapter's account, a word given, a time limit, a rumour, work off a board. How much the map shows is a switch with
three ways (Options, and on the map screen), since the designer wants to test all three. They tried it on 2026-12-11 and liked the shaded
neighbourhood, but had not noticed the other two, so each of the three is a button of its own now; and they asked for an arrow and a path on the
ground to follow, each on or off by itself, and both off as the game comes (`ui/guide_choice.gd`, `ui/way_arrow.gd`, `exploration/WayPath.gd`). `docs/quests.md` says how to make one; the try-it stage is
"Quests" in Stealth Stages. Q6 and Q11 were built the day after (above). There are
no real quests yet, only `try_*`: the story is the designer's. Every number and every word is a PROPOSAL.

## The ice lets them in (2026-12-10)

"Have ice more smoothly disappear when it melts. When characters are on the ice when it melts, instead of keeping the ice below them, have them fall
under. If it's deep water for now have them simply die, later we'll add swimming mechanics." Built, on maps and in fights: ice grows over the water,
cracks in its last ten seconds (a fight's last round), then breaks into floes that dwindle over about three seconds (`combat/IceSheet.gd`). Whoever is on
it as it goes falls in: the shallows soak them, deep water is the end of them, whatever their side or health - enemies die rather than being knocked
out, bosses too. It is said a round before, and the aim prompt names who a fire move would drop in. On a map a guard is gone for good and one of the
party is fallen, to be brought back as after a fight; with all of them lost the stage starts over (PROPOSAL, as every number is). Suites `water` and
`mapelements`. The AI keeps off ice about to go; it does not try to drown anybody.

## Wet prints, ice and the drain (2026-12-10)

From the designer's try of the Elements stage. **Wet prints** are drawn now: water painted on the map was no water to the view, so whoever
waded it left none to see, though guards followed them. They are soles and heels, for the 8 tiles and 20 seconds a guard can follow.
**Ice** is no longer offered as something to vault. **A drained pool goes down** over 4.5 seconds, from the rim in to its deepest place, and leaves
the floor wet a while; it fills the same way round (`exploration/SluiceWater.gd`; suite `mapelements`; every number PROPOSAL).

**The drain, further**: the designer took all nine, four of them as choices on the Sluice node (`docs/proposals_2026-12-04_elements.md`, "The drain,
further"; suite `sluice`). Every drain is heard by guards, draws the view when it is out of sight, leaves its floor wet for a minute and a line on
the walls, and its lever can be pulled in a fight on that ground (Pull Lever, two rounds). By choice: things hidden under the water, another place
that floods with it, things afloat and fish, a grate. The Elements stage has all of it, with a second fight, by the lever.

## The day and time are put away, and the grid's switch is in Options (2026-12-10)

"We might choose to reveal it at another point but not for now": the day and time are not on the screen, in a fight or on a map. A tick box on the
UI node of `ui/ui.tscn`, **Shows The Clock** under "Put Away For Now", brings them back. The clock itself goes on (light, weather, rests), and a
conversation that shows time passing or opens the calendar still does.

The Grid button is gone from the fight: "Actually just put the grid button in the settings instead". **Grid lines always shown** is in Options, on
the title screen and in the pause menu, and kept between runs. The lines themselves are seen at any window size and any zoom now; in a small
window, or zoomed out, they had fallen between two pixels since the view went on whole ones (2026-11-20) and did not show at all.

The Elements stage's Keeper no longer has the party 1.4 seconds in: there is a wall to come in behind, cover by the pond and the lamps, and he
has his back to the yard but for a look round every ten seconds or so (PROPOSAL).

## Pushed, and seen going; a turn seen out (2026-12-10)

The designer asked for it: whoever Windswept, Buffeted, a wind zone (Wind Swoon) or a strong wind moves between turns is gone to by the view
and followed there, with a moment there before the turn goes on, and what stops a Buffeted one hurts them only once they arrive. A turn
passes on only once its last blow has been seen out, where the next one used to take the view the moment it landed. A shove in the middle of
a blow slides for longer the further it goes. Combat "Carried off, seen"; suite `combatview`; the timings are PROPOSAL.

## Enfina bursts through less (2026-12-10)

The designer: Burn Through no longer works on something an enemy stands on or over (Erysichthon among the barrels), since she cannot
walk through them, and what she breaks hurts and Exposes nobody: **Splinters** is out of her kit (`docs/set_aside/passives/`), and
Firebrand lights only whoever Breakthrough drives aside.

## Who has what, shown while a Steal is aimed (2026-12-10)

The designer asked for it, as Hide shows the lines of sight: choosing Steal puts what each enemy in sight carries over their head
(`control/CarriedMarks.gd`; README "Steal"). Nothing hidden is given away, and an image of theirs seems to carry what its original does.

## Wording answers taken in, and what they changed (2026-12-10)

The designer's answers in `docs/wording_2026-12-04.md` and `docs/wording_interface_2026-12-05.md` are in the game, plain slips of spelling
put right. Since 2026-12-18 that is not done: their words go in as they wrote them, and the sixteen lines changed that day are listed
in `docs/wording_authorship.md` section 2.1, for them to keep or have back. Rules that changed with them: **Breakthrough** smashes objects whether she burns or not, if she has the Physical, and
somebody bigger takes half and ends the charge (`_smashes`, `_charge_wins`); **Erysichthon** is built around Self, Physical second
(PROPOSAL), his blows as hard as before; **Arena Mode** carries nothing between stages (`Campaign.begin_arena_stage`), its party box and
Reset button gone, and a run left for it comes back with its own party, wounds and bags (`ARENA_LEAVES_ALONE`).
A wall is still hurt only by a spell, an item or Enfina's blows, so 16.7's line is in for everything else.

## How the designer works with Claude

- Only what the designer approves is built. Anything else is a PROPOSAL,
  written into `docs/design_status_ledger.csv` (13 columns; add rows as text so
  the other rows are not re-quoted). When asked to "suggest before building",
  answer in chat and build nothing.
- Report mismatches between docs and code; never change code to match a doc.
  Never edit `docs/handoff_0.1/`.
- Files are written without a BOM and with LF line endings. Refer to the
  designer as they/them.
- Commit and push at the end of every piece of work. Kill processes by pid.
  Never shut down or restart the computer.
- Tests: `tests/run.sh` (all 188 suites) or `tests/run.sh outside familiar`.
  In the cloud, five suites fail on untouched code too, for environment
  reasons: audio, encmusic (the music `.wav` files are not in git), gear,
  editor, sweep. Locally, with the music present, audio and encmusic may pass.
- `tools/context/decisions_part.md` and `rules_part.md` feed
  `docs/perplexity_combat_context.md`. Rebuild it with `tests/run.sh refdump`,
  then `perl tools/context/rebuild_context.pl <work>/logs/refdump_data.md`.

## Next to build (approved, 2026-10-29)

The designer wants all of the network play, and is carrying on with it in a
local session. **`docs/multiplayer_plan.md` is the plan** - decisions, then
Steps 0-5 with what to change where and how to test it. In order:

0. **Download only** - done 2026-10-29: `tools/release.sh` builds Windows,
   macOS and Linux (the designer asked for the last two the same day);
   CLAUDE.md "Releasing" and the README's "Exporting" match.
1. **The seeded fight RNG** - done 2026-10-29: every roll in a fight through
   `Combat.rng`, seeded from the encounter's "seed" (CLAUDE.md "Rolls in a
   fight"; suite `rolls`).
2. **LAN** (`multiplayer/Net.gd`) - built 2026-10-30 (CLAUDE.md "Network
   play"; suite `net`, which starts a second headless Godot). What is in it:
   - hosting, joining and finding games, and seating players across machines;
   - joining a game under way, a fight too, and following the host's scene and
     Campaign;
   - walking together, the joiner's presses done on the host, and what it aims
     or chooses on its own screen;
   - pings both ways, and the host's guards shown on the joiner;
   - menus that stop nothing over a network, and what the joiner's menus change
     going to the host;
   - fights replayed from the moves with a checksum;
   - conversations whose answers both pick;
   - whom each plays, chosen on joining and changed by asking (Party
     Management), and the host kicking;
   - the familiar, hacks and quick times across;
   - the point-and-click pictures and stores, opened on the screen of whoever
     they are for, and a dragged body's pace and creeping on the joiner's own
     screen (2026-10-31);
   - pictures both players search together, stores both shop at out of one
     purse, and the camera drawn to the other's conversation (2026-10-31);
   - one player to a machine, on any device; their own lead and camera, no leash;
     zoom, sheets and faces open on anybody's turn; the other's character walking
     smoothly; the same conversation on both; each other's tile in a fight
     (`PROTOCOL` 6, 2026-11-05);
   - leaving mid-fight.

   Still to come: trying it on two real machines (the README's "Two players"
   says how, one PC included).
3. **Online by ENet + UPnP** - built 2026-10-30: hosting asks the router to
   open the game to the internet, and the Players panel names a virtual LAN
   app (Tailscale, ZeroTier, Radmin VPN) when it will not. Not yet tried
   against a real router.
4. **WebRTC on desktop** - once the designer has a signalling server and a TURN
   relay hosted.
5. **Steam** (GodotSteam) - once the game is on Steam.

The designer answered Step 2's two questions (2026-10-29): a player leaving
mid-fight hands their characters to the other player, not the AI; and over a
network an open menu does not stop the world carrying on (local co-op still
holds the game for both).

## Done recently (newest first)

- **The elements, 2026-12-10** (CLAUDE.md "The upgraded conditions", "Fire on the ground", "The elements on a map"; the answers are at the top of
  `docs/proposals_2026-12-04_elements.md`; suites `upgraded`, `fire`, `mapelements`, `elements`, `elementup`; my own numbers PROPOSAL, in the ledger).
  Lightning is Plasma, and Wind's upgraded element is Pressure. Each upgraded element has a condition of its own - Ionized, Glaciated, Buffeted, Sealed,
  Corroded - never on somebody together with its base one. Element Up is Prometheus's again, a secondary action through Hermes, learned from a book
  (which nothing sells or gives yet), and a potion the travelling merchant has. Fire on the ground spreads to what burns and down the wind, stays off
  water and burns half as long on wet ground; a wind over it sets its whole area alight. Frost underfoot doubles shoves. A place has a Climate. A
  Sluice empties water by a flag. Out of a fight, moves do things to the map itself: lamps, fire, ice to walk on, sensors; wading leaves wet prints,
  deep snow slows the party. The glossary has an Elements page and the aim prompt a line for each rule. A try-it stage, "The Elements", is last of the
  Stealth Stages. **No real map has ground that burns, deadly ground or shallow water painted yet**: the TileSet's tiles for them are placeholders.

- **Erysichthon easier, and the small set, 2026-12-10** (`docs/erysichthon.md`; suites `erysichthon`, `enemies`, `steal`, `items`). His health is 285, 750 and
  2010 at levels 1, 18 and 64; his belly gets 0.5 health for each point of a stat he devours and none for an item, so a Feast on all four gives it 140 (300
  before); only a torn belly staggers him, and Reeling he has no reactions. What the parts of somebody big are is said in the prompt and the preview, never on the map. A quick time's buttons are rolled every time. Healing potions heal 30, 50 and 70. Cyrus can
  Steal with his secondary action from level 1.

- **Water in a fight, 2026-12-07** (CLAUDE.md "Water", Combat "Water"; suite `water`; the designer's answers to section 1 of
  `docs/proposals_2026-12-04_elements.md`; every number PROPOSAL). The TileSet has a Water layer (0 none, 1 shallow, 2 deep): the
  water tiles there were are deep, as water was (not walked, seen over), and a paler placeholder - the water tile's alternative 1 -
  is shallow, waded at two movement a step (not by a flier). A WaterPatch in a fight's ground counts too. Whoever is in water is
  Soaked the moment they are ("Soak somebody the moment they come in contact"). A lightning blow on somebody in water runs through
  that whole body of water ("instead it affects the entire body of water") to everybody else in it for half, either side, its user
  too. An ice move, or one putting on Frozen, freezes the water it lands on for 3 rounds: walked on at one a step, deep water
  too, and whoever wades there is Frozen; fire melts it at once, and anybody on deep water as it melts falls in and is lost (2026-12-10; they scrambled out until then). The
  pointer on water says what it does, and the aim prompt says when a move will run through it, freeze it or melt it. Not built:
  1.3 ("Don't let them soak"), 1.4 ("ignore 1.4 for now"); 1.7 onward wait on the designer. A walk that soaks somebody
  cannot be undone, as any walk that changes what is on them.

- **The designer's quick answers, 2026-12-07** (`docs/to_do.md` "Fights and characters"; suites `erysichthon`, `newspells`,
  `bosses`, `items`, `glossary`). Erysichthon's lunge: "Make Erysichton's quick time have half the duration" - four keys in one
  second now (`data/quick_times/erysichthon_lunge.tres`, `time` 1.0; it was 2.0) - and "Alithia and Prometheus simply don't take any
  damage": no answer of theirs, as it was. "Remove choking ash": the condition is a test fixture now
  (`tests/fixtures/choking_ash.tres`, for the `bosses` suite's Ash Warden and falling ash), and Alithia's Unbowed is six ranks - the
  old VII, Stunned at 56, is Unbowed VI, its description without the ash; 46 is no longer one of its levels. Settled with no change:
  the two quick-time suggestions not picked are not to be done; the Gnawer waves stay off his stages ("gnawers work as
  anticipated"); Burn Through stays at level 4 and kegs and doors keep their health ("Kept as is"); my Physical To Burst values stand
  ("Those are fine values"); nobody draws lightning yet ("None yet"); Resuscitate's gate stays as it is, and boss control resistance
  is Boss Immunities' already. After Chapter I: the Juggernaut, Night Hunter and the ledger's other OPEN rows; later, secondary stats.
  The ledger says each (and closes Alithia's growing immunity, built as Unbowed).

- **Erysichthon springs back and in, and Lappy's terms, 2026-12-07** (Combat "A last lunge" `_spring_back_and_in`; `docs/erysichthon.md`
  "His last lunge"; suite `erysichthon`). The designer: "when he does his last ditch lunge and is already next to his target, have
  him jump back and then forth again, without provoking any reactions". Already beside them, he hops a tile back (a third of one
  with no room behind him) and springs in again past where he stands, settling: only a look, his tile never changes, so nothing is
  provoked. 0.24 s back, 0.14 s held, 0.22 s in, a third of a tile high: PROPOSAL. And Lappy says on their YouTube channel that
  anybody may use their songs with credit, not commercially: the Credits page and the README say so; before the game is ever sold,
  their three tracks need Lappy's leave or replacing (`docs/to_do.md`).
- **The Physical Enfina needs to burst through things, 2026-12-07** (Combat "The Physical to burst through"; CLAUDE.md "Through,
  not around"; suite `enfina` "The Physical to burst through"). The designer: "give a strength requirement to different objects for
  them to be instantly broken by Enfina stepping on them. Barrels can have 10 strength, while the sacred trees should have a
  requirement that is reachable at level 25. Give the right path depending on what Enfina can break at the time." Burning, she walks
  through only what her Physical (`stat_of`) is enough for: a barrel's is the TileSet's new Physical layer (10), a thing's is
  `BattleObjectDefinition.physical_to_burst` - a Sacred Tree 39, her Physical at 25 (37 at 24); mine, PROPOSAL, a keg, an urn, a
  brazier and a charge 10, a door and a tar cauldron 18 (her 8), a Cracked Wall 25 (her 14), a Wall of Stone 48 (her 33).
  `bursts_for` leaves out the rest, so her reach, the walk drawn and the AI's plans go round it; a burning Breakthrough stops at it
  as at a wall; a barrel pointed at says what it takes and what she has. Blows still break anything. Burn Through's description and
  the tree's glossary say so (wording section 16). By "strength" they meant Physical, and the word is not the
  game's (the designer: "dont use strength as a term in game"): the lines that used it for an attribute or for Enfina's might
  were reworded too (wording 16.4 to 16.10; CLAUDE.md "Shape of the data").
- **The sounds were silent in the designer's copy, 2026-12-07** (the designer: "the game isn't using the audio files"). Not the
  code: 45 of the 49 sounds (the music, every move's, menu's, fight's and world's) were on disk with their `.import` beside them but
  had never been imported into `.godot/imported`, so a game run from the Project Manager (which imports nothing) failed to load each
  one and played silence - the game's log said so for every one. Imported (`godot --headless --path . --import`); all 49 load, and
  the bank's 25 filled slots. `tools/place_sfx.ps1` now imports what it places (by the editor if it is open on the project, else a
  headless Godot found where `tools/find_godot.sh` looks), and CLAUDE.md's rule on the editor's scan names sounds too.

- **Readying the player for a quick time, 2026-12-07** (QuickTime "The wind-up" and "A wrong key"; `CameraController.lean_in`;
  Combat `quick_time_focus`, `_slows_for_a_quick_time`, `_sound_before_lunging`; SoundBank `quick_time_comes`; suites `enemies`,
  `erysichthon`, `audio`). The designer, of the six suggestions (below, "Waiting on the designer"): "do the 1, 3, 4 (for erysichton
  for now play the growl sfx before it lunges forward) and 5 (ill find a sfx)". Every quick time now winds up for 0.4 s before its
  panel, the same way each time: the world slows to a third (a fight's through its own slow motion), the view leans in 7% about who
  it is about with a 3-pixel shake, the edges of the screen darken, clearest about whoever reacts, a sting plays (the new slot
  `quick_time_comes`, a stand-in until they find a sound; the public build plays none) and a pad rumbles; then the panel comes up
  beside whoever reacts, not in the middle, and the view leans back out once it is gone. Each part asks its Comfort dial. In a
  sequence a wrong key costs 0.4 s off the clock (the key shakes and flushes red) instead of failing the try; "Press these in order -
  a wrong one costs time". Erysichthon growls (his own growl, `last_lunge_sound`) 0.6 s before he springs, and the view frames the
  two of them before the quick time. Every number PROPOSAL. Suggestions 2 and 6 were not picked. Also new: `docs/to_do.md`, the
  designer's to-do list ("make me a to do list or something of what i need to do so i can better organize myself").

- **Erysichthon's last lunge, 2026-12-07** (Combat "A last lunge"; `CombatantDefinition` "A last lunge" and "Answering A Lunge";
  `data/quick_times/erysichthon_lunge.tres`; suite `erysichthon`; `docs/erysichthon.md` "His last lunge"). The designer: "When it
  reaches 10% hp, it lunges onto the closest ally, and that ally has to do a quick time event. If failed, Erysichton hits them twice
  with Chomp. If succeeded, Erysichton deals no damage", Enfina then two greatsword attacks, Cyrus one rapier attack and a leap of
  five tiles away, stopped by a wall, not by barrels, up on a barrel at the fifth. Built as asked, once a fight, as soon as what
  brought him there is done. Mine (PROPOSAL): the quick time (a placeholder sequence: "Dodge the jaws!", four keys in two
  seconds); the nearest being the nearest he can see; he lands right beside them (or as near as Chomp reaches); the answers struck
  wherever he lunged from, each rolled; the bites whole Chomps, so one swallows somebody under a quarter of their health as any
  Chomp does; the leap over anybody and water too, and leaving anybody up on a barrel whether or not they climb (Cyrus has Cat
  Burglar only from 24), walking off it as anybody up there does. Alithia and Prometheus have no answer yet. Its words are the
  wording doc's section 14 (`docs/wording_2026-12-04.md`).
- **No minigame but the stealth and the quick times in the public build, 2026-12-07** (`campaign/Release.gd` `plays_minigames`,
  `take_minigames_off`, `keeps_skill`; `ExplorationScene._build_map`; `Hacking.run`; `tools/release_presets.cfg`; suites `stages`,
  `release`). The designer: "For the public release we are not going to include the point and click stuff since no art for them
  yet", then "don't include any of the minigames (except stealth) into the public release yet either", then, told where the quick
  times are (Enfina's Hurl, Ground Pound, the sellsword contract's bolt, a magic trap on a stealth map), "The quick time event one
  should be fine actually": they stay. In the public build: every
  picture scene is left out of the download (`pictures/*.tscn`, `feedback.tres` kept); the laboratory - Prometheus's way in from
  Play - loses its Workbench (a strongbox with a Wildfire Gate Nade) and its nine things to hack (the Warded Archive, Vault
  Terminal, Humming Seal and the rest; their flags open nothing else) as it is built; Prometheus has no Hack (InstaHack stays: it
  is no minigame); `Hacking.run` walks away if anything still asks, the card game with it (it was off the title screen already).
  The files of the hacks and cards still ride in the download (the lab, a golem and the Hack skill depend on them), reached by
  nothing. The playtest build keeps all of it. And "No stand in sounds": already so since
  2026-11-27 (`STAND_INS_KEPT` empty).

- **The music and the sound effects on the Credits page, 2026-12-07** (`ui/credits_notices.gd` `TRACKS`, `SOUNDS`; README
  "Credits"; `docs/wording_2026-12-04.md` 13.12-13.13; suite `menu`). The designer, having put the audio back on this laptop and
  asked how to credit it on the game's page: "Yes, do both". Two buttons more on the title screen's Credits, Music (a line per
  track, Scott Buckley's four in his own CC BY 4.0 wording, then the licence) and Sound Effects (Free Sound Effects); `menu` fails
  on a track in `audio/music` with no credit. The two copies the audio came back with (`Scott Buckley - Filaments(1).mp3` and
  `bass_drop_and_downer_medium(1).wav`, each the same bytes as its original) are deleted.

- **The Credits page, and the starting demo's last pictures drawn in code, 2026-12-06** (`ui/main_menu.gd` "Credits",
  `ui/credits_notices.gd`; README "Credits"; `docs/wording_2026-12-04.md` section 13; suites `menu`, `stages`). The designer asked
  whether the demo the game began from still needed crediting on the itch page; it did (its code, rewritten as it is, under MIT),
  but none of its art was left but two small pictures, and the designer said "go ahead". The queue face's frame (`ui/tq_icon.tscn`,
  "Border", a Panel with a white border tinted as before) and the plain board's tile marker (`CController._draw_tile_marker`, the same
  grey square, dark edge and white ticks, in 32 steps of the tile) are drawn in code; `art/ui/border.png`, `grid_marker.png`, the
  demo's tileset licence (`art/LICENSE.txt`) and its screenshot (`docs/preview.png`) are gone, and so is the DENZI credit. The title
  screen has Credits in both builds: the demo's MIT notice, Dialogue Manager's, Alegreya Sans's and Cinzel's (kept word for word in
  a script, since an export packs no text files, and checked against their files by `menu`), and Godot's own and its parts', asked
  of the engine. The itch pages' credits are the designer's to change: drop DENZI, keep the demo and Dialogue Manager, add the
  fonts and Godot.

- **Erysichthon's picture slots, and the wording docs brought up to date, 2026-12-06** (`docs/erysichthon.md` "Picture slots";
  CLAUDE.md "His picture slots"; `docs/wording_2026-12-04.md` section 12; suite `erysichthon`). The designer: "yes make the picture
  slots", so that their own scribbles or the artist's pictures drop in with no code. Eight files in `art/fx/erysichthon/` (the claw's
  marks, the jaws, the tongue, a Feast shadow, the drain thread, a mote, a spell's shard, a glowing eye), each drawn in place of the
  code's drawing once it is there, a strip of square frames played through; the release report lists the empty ones. Then "also
  update the wording docs with anything else you have worded instead of me yet": section 12 has the glossary's 20 Terms and its
  rebuilt panel's words, the Gnawers' log line, the bodies let out of him, Foresight's line, and eight effects' names and three card
  relics' "learned from" the companions had missed; the five rows of the big companion changed since are shown as they are now. The
  Gnawer's glossary said they came in waves, wrong since the grove: it says now that they crawl out of the trees, and the Sacred
  Tree's says so too (both in section 12's note, for the designer's own words).

- **Enfina's walk through what she bursts, foresight naming everybody, Gnawers out of the grove, Erysichthon at three quarters
  health, and devoured health on the portraits, 2026-12-06** (`docs/erysichthon.md` "The Gnawers, out of the grove"; CLAUDE.md
  "Through, not around", "Reading intent", "Devouring"; suites `enfina`, `enemies`, `erysichthon`). The walk grid is set again after
  every move, so Enfina lit by Trailblaze in the middle of her turn has her drawn walk go straight through barrels at once (before,
  only after her first step). A reading names everybody the read move would land on, the one it is aimed at first. Erysichthon's
  health is three quarters of what it was: 225 at 1, 1575 at 64, 589 at 18 (786 before). From three quarters of his health a Gnawer
  crawls out of every sacred tree still standing as each of his turns begins (`CombatantDefinition` "Called out of things", anybody's
  to have), their Ravenous Bite at x0.4; the three waves are gone from his stages (see Waiting on the designer). What he has devoured
  of somebody's most health shows at the end of their portrait's bar, the big portrait's and their turn-queue face's, as on the board.

- **Minor Forcefield wards only its elements, the glossary's search box takes typing, and the board can be clicked everywhere,
  2026-12-06** (CLAUDE.md, the reactions' line and the fight's interface; suites `spellstwo`, `glossary`, `hudlook`). The fight's
  `Actions` box (`ui/ui.tscn`), which draws nothing, stopped the pointer over 216 by 168 pixels of the board above the action bar, in
  deployment and on every turn, so whoever stood there could not be clicked (what the designer's playtesters had noticed); it lets the
  pointer through now, and `hudlook` fails on anything unseen that stops it. A sweep of the pointer over a fight in a window found the
  box; headless, the interface takes the pointer too little to show it. The designer, with moves of more than one element to come: Braced
  (`damage_taken_only_from`) halves only the Physical and base-element parts of a blow, lets any other element of it through in
  full, and comes off after the last part it wards in that blow; each part of a blow is worked out at its own element, the prompt
  too. The menus' keeper of keyboard focus (`FocusOnDemand`) no longer lets go of a text box when the mouse moves, which had the
  glossary's search box taking typing only while the click was held.

- **The glossary, Breakthrough at 20, Erysichthon at 18, 2026-12-06** (CLAUDE.md "The glossary"; `docs/erysichthon.md`; suites
  `glossary`, `pause`, `erysichthon`, `enfina`). The designer took all nine glossary ideas: Skills filtered by who, kind, gate,
  role and element and sorted by who has it (a shelf per gate, a heading per path); a search on every list and one over everything;
  an enemy's own moves and passives only once that enemy is studied, `unused/` gone; richer skill pages (icon, area, damage in each
  holder's hands at the party's level, what it leaves as links, who has it); every condition and term named on a page a link; a
  passive in ranks one entry, the paths' passives in; a Terms page (20 terms, my words, PROPOSAL); a gold dot on what is new; F1 (a
  pad's Share in a fight with one player) opens the page of whatever the pointer is on (keys PROPOSAL). Breakthrough comes at 20
  (was 16). Erysichthon's fight is Chapter I's last, so both his stages are at 18 (the arena's was 22) and his numbers are measured
  there, unchanged otherwise: his health 786, Physical 30; Feast 38 / 47 / 44 / 50 on Enfina, Cyrus, Alithia, Prometheus (all but
  Enfina down, starving the most); Claw and Chomp in one turn 42 on Prometheus, whose health is 38; the party's best blows at will
  about 104 a round, about eight rounds for him. The designer may want to tune from those; nothing of his was changed unasked.
- **Erysichthon's placeholder looks, 2026-12-05** (CLAUDE.md "Erysichthon, until he is drawn"; `docs/erysichthon.md` "How he
  looks, until he is drawn"; suite `erysichthon`). Until his artist draws him (about a month), the designer took all the proposals:
  he breathes and leans into his blows; Claw rakes, Chomp's jaws snap; health he drains comes along a red thread with the devoured end
  of the bar flashing, a stat as a mote; whoever he swallows shrinks into him with a gulp and is heaved back out; Gate Devour's tongue
  lashes out and the spell cracks into shards dragged into his belly; Feast darkens the board and sends a shadow crawling to each of
  the party, which all bite at once in one slowed beat; a phase dims the screen and lights his eyes; Reeling tilts and wobbles him.
  View only, every number PROPOSAL. Seen in a windowed run as well as checked by the suite. Asked too: how to hint that a phase put
  new things on his sheet without breaking the flow - suggestions given; the designer chose 3, 5 and 6 (below).
  Then: Claw is a reaction too - whoever walks out of its two tiles is clawed as they go, out of the same three reactions a round
  as Gate Devour (Claw and Chomp already reached two tiles).
  Then (`docs/erysichthon.md` "Swallowed whole" and "What Study does not show"; suites `erysichthon`, `feel`, `impact`, `speed`):
  - Whoever dies inside him (digested, worn down) stays inside, out of reach, and falls out as a body when the belly tears, he is
    heaved up reeling or he falls - in front of him, a tile each - to be Resuscitated (it used to vanish from the fight).
  - Every slow motion lasts twice as long (`Combat.SLOW_MOTION_LENGTH`, 2; the ease back 0.25 s). PROPOSAL, a dial.
  - Hint 3: as a phase begins with him studied (or the codex behind), Prometheus says "I need to study this further..." or Enfina
    "Be careful, I don't recognise this new stance!" - the designer's lines.
  - Hint 5: his sheet shows what came since the last study as "???" (moves on a Not yet read shelf, the phase on the Sheet page);
    studied again, what is new is marked New in gold and a short reveal names it.
  - Hint 6: a gold dot on the journal's Enemy Codex button while anything there is unread, a mark on the name, and what is new on
    the page in gold over its words. An older save shows its codex as unread once (nothing recorded what had been read).
  - The designer will adjust his damage: Claw x0.8, Chomp x1.2, Feast x4.8 (the skills' Ability Modifier), on his Physical (35 at
    level 22) and weapon base 12 - the table is in `docs/erysichthon.md`.
  Then the designer's changes after playing him, and **everything in `docs/erysichthon.md` approved for now** ("subject to change
  with playtesting"; the ledger's rows for him are APPROVED_TRIAL): initiative 7; poison -50; a set is one Claw and a Chomp; Starving
  +30% a round up to +100%; Feast x2.4 (half: at 22 Enfina 41, Cyrus 52, Alithia 49, Prometheus 55, only Prometheus down from full
  health); the Rotten Meal 1 gold, and a Feast that takes it from somebody lands on them at half, damage and drains
  (`ItemDefinition.halves_its_devouring`, `Combat.meal_share`); the trees 100 health at every level; what falls out of his belly is
  the stage's (`EncounterDefinition.belly_prize`: a Big Bomb in Arena Mode, until 2026-12-11 (above), a Potent Cure Potion in the lab's Stage C - my picks,
  PROPOSAL); every boss will have a stagger rule of its own (nothing to build until the next boss); the card game's Ash Warden and
  Bellkeeper elites set aside (`docs/set_aside/card_*`). Still the designer's: Unbowed VI, now that nothing inflicts Choking Ash (one
  turn of -15 Accuracy), and his stages' supporting enemy.
  - Turn Aside is **Minor Forcefield** now, with the designer's description (its key is `minor_forcefield` now and its spellbook's
    `minor_forcefield_spellbook`, since a key is its name; a save from before keeps them, `Campaign.OLD_KEYS`, suite `saves`). It
    already answered Physical blows as well as the base elements; its question now comes only before a blow that would hurt
    Prometheus (`Combat._would_hurt`: not one he is immune to, cannot be hit by, or that would swallow him). Suite `spellstwo`.
  - Asked for every piece of wording Claude wrote (skill descriptions and the like) beside `docs/wording_2026-12-04.md`: gathered by
    a session of its own. Asked, too, how to organise the glossary better, and what levels to give Enfina's Burn Through (in Chapter
    I) and Breakthrough (in Chapter II or III): suggestions given in the reply, nothing built or moved.

- **Several on one tile, devoured health, falling, 2026-12-05** (CLAUDE.md "Several on one tile", "Devouring", show_damage's slow
  motion, "The fallen stay in `combatants`"; suites `hitpreview`, `erysichthon`, `feel`, `selfcast`). The designer's messages of that day:
  - Health bars of several on one tile lay one over the other: each small one's bar is under its own figure now, and no bar lies on
    another (a later one is lifted clear).
    A blow at one let go at a tile with more than one creature or thing on it asks which, near the pointer (`ui/target_picker.gd`):
    each with their health and what it would do; Escape or a right click goes back to aiming with nothing spent. A face clicked
    says who. Over a network the choice goes with the move. The AI still takes the first creature, and leaves a barrel under one be.
  - Devoured maximum health shows at the end of the board's bar and on the sheet (the bar as long as it usually is, "base N: M
    devoured"). Vitality Devour already landed after the blow's damage and only clamps health to the new maximum; a suite says so now.
  - Felled on their own turn by their own move (Cyrus's Medium Bomb at his feet), the turn goes on at once.
  - Anybody felled slows time a moment (0.35 for half a second; a boss or the last of a side 0.25 for 0.8), and a blow that lands a
    little (0.6 for 0.08 to 0.22 seconds by how much it took). Comfort's slow motion switch turns all of it off. All PROPOSAL.
  - Asked: how many of Erysichthon's blows each of the party takes before a Chomp swallows them (under a quarter of their most). At
    level 22, by average damage: only Prometheus is swallowed (the first Chomp, after two Claws); Cyrus and Alithia are downed by the
    fifth blow and Enfina by the tenth before a Chomp finds them low enough.
  - Later that day (suites `hitpreview`, `enfina`, `feel`, `impact`, `speed`, `leave`, `speech`, `fightcards`):
    - With no move chosen, the pointer on a barrel beside somebody showed the ground's prompt over the unit card: the prompt keeps
      clear of the card now, above or below it away from the pointer, else beside it. A big one's part names are laid apart too.
    - A thing hit is logged as a creature is ("dealing 50 physical damage" to the Barrel), not how much is left before it cracks.
    - An impact's beat slows time, never stops it: to 0.2 for twice as long as it used to freeze, and time eases back up after any
      slow motion over 0.15 s (PROPOSAL). Headless and while a network fight is caught up on there is none, as with the other slow
      motions, and Comfort's switch turns it off.
    - A blast on five was timed: one frame of about 60-70 ms of the game's own work (headless), the same on a second cast, spread
      through the move (about 18 ms before the gate is paid, 10 before the first hit, 2-4 ms for each hit, most of that the HUD's
      refresh, 10 after). Nothing changed for it; refreshing the HUD once a move rather than once a hit is the next cut, if wanted.
    - Several falling together: the party's "has fallen" cards are laid one under the other, and speech bubbles over people standing
      close are laid apart, a newer one lifted above the older with a longer tail.
    - The other side's blows at the party slowed time already (Claw, Chomp and Feast all deal their damage as any blow does), but the
      old freeze swallowed it: a heavy blow on one of the party froze for up to 0.13 s, and the slowing (0.22 s at most) ran out
      under it. Slowed beats show it now, and slowed time is never faster than the world's own pace on a sped-up enemy turn.
    - Prometheus's three World elemental spells (Fire Blast, Rock Throw, Wind Shot) have an area of 1 (the plus about where they
      land). The Sorcerer has the same three, so his have it too, as with the spells changed on 2026-10-25 (`csv`, `castcost`).
      An area of damage is worth more to cancel, so a Sorcerer at 64 (cancelling cheap with nine gates open) now tears them apart
      with Instahack; at 14 it still lets them go (`dispel`, which takes Withering Touch for the single World blow it lets go).
    - The designer's word on Chomp and Feast: they do their damage, and only the maximum health they devour is not to take current
      health down with it. So it was already (`drain_health` only brings health down to the new maximum when it is above it); the
      `erysichthon` suite now checks Feast's health lost is its damage alone, as it did for a Claw.

- **Breaking things, Breakthrough, the prompt and the threads, 2026-12-04** (CLAUDE.md "Through, not around", "What aiming shows",
  the AI's note on things, "Threads"; suites `enfina`, `erysichthon`, `hitpreview`, `threads`). The designer's list of that day:
  - Erysichthon kept clawing at a Wall of Stone with the party in reach: things of the other side were in the AI's worth table,
    and a 30-health wall with no Defense scored as an easy kill. They are no target in themselves now; a blast may still catch one.
  - Barrels and Cracked Walls have 150 health, a Wall of Stone 400 a piece (the designer, the same day; kegs and doors keep theirs). On a map nothing has health: what breaks there breaks at one blow, as before (the designer: "the hp is only for combat"). Breaker is now twice the damage to
    anything that breaks (it was one blow breaks anything). Burn Through, already hers from level 4, is the "burning, step on them
    to destroy them" the designer asked for; Breaker is at level 1, so whether to fold Burn Through into it is theirs.
  - Breakthrough at half its multiplier (0.5), contested (her Physical against each foe's): beaten, driven aside for the whole of
    it and she goes on; holding, she stops on the tile before them and they take half; nobody past them is touched.
  - The prompt: what breaks under a move with its health and what is left after; a charge's walk (who is driven aside, who holds,
    who stops her); what the weather does to the move, in the weather's colour (wind reach, Soaked, heat and cold lengthening,
    rain on fire laid on the ground). With no move chosen, the pointer on a zone (Grease and the rest) or a barrel says what it is.
    Breakable things and barrels have health bars.
  - Threads: a spawn comes only with a flag, never with one, or on the party's side with one (from the start or arriving late); on
    a map, an OnlyWithFlag node under anything keeps it only with or without a flag. The beat chart said doors between maps were
    still to build: they were built on 2026-11-27 (StealthDoor's "Leading elsewhere"); only the Town Demo's door has no map yet.
  - `docs/proposals_2026-12-04_elements.md`: the rules on elements, conditions and weather as they stand, what is missing, and
    proposals, for the designer to choose from.
  All numbers PROPOSAL: the weather's colours, four things named before "and N more", the prompt's wording.

- **Main and second attributes on the sheet, 2026-12-04** (CLAUDE.md, the character sheet; suites `sheet`, `enemies`). Of eight
  ways suggested to mark them, the designer chose the plainest for now: on each sheet the attribute a character is built around is
  boxed gold and their second purple (Enfina Physical and Intellect, Cyrus Self and Physical, Prometheus Intellect and Mindfulness,
  Alithia Mindfulness and Self), read from their definitions. The "spells" tag beside the spellcasting attribute is gone; its
  tooltip still says it. "This should also be for enemies": a studied enemy's sheet is boxed the same way, and the Journal's codex
  shows "Built around" with an enemy's two boxed under their name, in place of the line that said it. The other ideas wait, unchosen.

- **How the dark looks, 2026-12-04** (branch `hiding-places`; CLAUDE.md "How the dark looks"; `exploration/DarkLook.gd`; suite
  `towndemo`). The designer asked how the dark hiding unseen places could fit where it is, chose all seven ideas, the sixth as an
  experiment. Under the open sky it is a slate haze by day, plum at dusk (the Town Demo's), blue-black at night; indoors warm
  brown-black with dust; underground cold slate with its rock's grain. Fog, rain, ash, snow and sand colour it, and the weather now
  falls over it (it went under before). A grain drifts in it with the wind; its edge is torn in sand and snow, billows in fog and
  warms where a lamp's light meets it; cold gives a frosted rim, glints and a low mist, heat a waver. HiddenPlaces has Dark Look
  (Automatic, Plain = the old black, Street, Sandstorm, Fog, Cold Cave, Warm Interior) and a switch for each part; an AmbientArea
  has its own Dark Look and Feels, MapSetup has Feels. Experimental and off: Remembered As Memory, what was seen drained to sepia.
  Every number PROPOSAL. Still the designer's: how each looks in the game, the numbers, and whether to keep the memory.

- **Lamps on walls, 2026-12-03** (branch `hiding-places`; CLAUDE.md "A lamp on a wall"; `docs/light_on_maps.md` section 3; suite
  `towndemo`). The designer found that lamps placed on wall tiles vanished: the game draws a wall three quarters of a tile higher
  than it is painted, and a lamp's flame lay flat behind its face. A LightSource now has On The Wall, Wall Side and Height On Wall:
  placed on a wall tile it hangs on one side of it, its flame drawn up the wall (on the face for the south, out from the wall for
  east and west, over the top's far edge for the north), its light from the open tile on that side only. In the editor it shows
  the wall as the game draws it, the tile it lights and its flame. The Town Demo's fourteen wall lamps have it on; five were placed
  nearest the house side of their wall, so they are told the street's side. Numbers PROPOSAL: 120 up the face, the flame 0.18 of a
  tile out from the wall. Still the designer's: how it looks, the height, and a real lamp picture in place of the flame.

- **Nothing behind a cracked wall, 2026-12-03** (branch `hiding-places`; CLAUDE.md "What a wall hides"; suite `towndemo`). The
  designer, having tried the branch: what a standing breakable wall hides should have "no roof or anything like that", and be "like
  nothing actually is there (but the broken wall should of course be visible)". So the Town Demo's path behind the cracked wall at
  34,15 (and any room such a wall hides, with its own walls) is drawn as the black past the map's edge, with no placeholder roof and
  nothing of it standing up in 2.5D; the cracked wall and the street's wall beside it show as before. Broken, the path is there and
  seen at once, still with no roof over it. A switch, `HiddenPlaces.nothing_behind_walls`, on by default. The designer had also
  moved the Town Demo's lamps and added eleven (some on the houses' walls), not committed yet; `towndemo` now checks only that
  they are lit.

- **Hiding places better, 2026-11-28** (branch `hiding-places`; CLAUDE.md "The Town Demo"; suite `towndemo`). The six ways the
  designer approved, all in `exploration/HiddenPlaces.gd` with a switch each, tried on the Town Demo: (1) whoever and whatever stands
  where the party has never seen is not drawn and offers no prompt or label; (2) a room - ground walled in by walls, doors and
  breakable walls - is seen whole the moment one of the party steps into it or its doorway; (3) a room keeps its roof on until then,
  and the street cannot see in under it, open door or not (a placeholder Roof is put over every room with none placed; the Town Demo
  has seven rooms); (4) the darkness is soft (a picture four pixels a tile, blurred) and keeps to the 2.5D walls: a wall in sight and
  its lifted top are never darkened by what lies behind; (5) at dusk and night a lamp-lit place is seen from 26 tiles and an unlit
  one only from 6 (14 by day); (6) the map screen shows only what HiddenPlaces has seen. The seventh way (sounds from hidden places)
  was refused and is not built. Every number PROPOSAL: room size 400 tiles, lit reach 26, dark reach 6, softness 1.5, a kept roof
  dimmed at 0.42. Still the designer's: how soft the darkness looks in the game, real roof pictures, and roofs placed by hand where
  a room is not a rectangle.

- **Two versions and the Town Demo, 2026-11-27 night** (`docs/itch_release_proposals.md` "Two versions"; CLAUDE.md "The Town
  Demo"; suites `stages`, `towndemo`, the `release` probe). The playtest build hid Arena Mode, the demos and the Card Game because
  the game asked Godot's own "release" feature, which every export has; the public build's is `public_build` now. The public build:
  Play, the saves, Arena Mode's first 3 stages, Options and Exit; every stand-in sound silent; my stand-in picture files the plain
  stand-in. The Town Demo walkable from the title screen (playtest only), at dusk with street lamps: four doors and a door to a map
  not made yet, a cracked wall drawn like the walls that hides the path behind it until it breaks, and what the party has not seen
  in darkness (HiddenPlaces). A shut door stands in a fight on its map's own ground as a door object, broken there and broken here.
  Not published yet.

- **Erysichthon started over, 2026-11-27 evening** (`docs/erysichthon.md`; ledger rows from "Erysichthon: started over"; suite
  `erysichthon`). The designer's kit: 4 x 4, movement 8, initiative 6, immune to fire and earth, weak to poison; Hollow Frame kept;
  **Boss Immunities** (a passive for bosses: Prone, Stunned, and never breaking, taken alive or thrown); **Vitality Devour** (10
  maximum health a hit, healing him, never below a quarter); **Claw** and **Chomp** (2 tiles; Chomp takes 5 of the main stat), two
  Claws and a Chomp a turn, a second set at somebody else from half health, lunging from 6 tiles; **Gate Devour** (InstaHack at 20
  tiles, three reactions a round, two spells held, a third pushes the first out, no items); **the belly**, grown by everything he
  devours and giving it all back when torn open (a prize the first time); **Feast** once at half health and every turn from a
  quarter (the whole party, x4.8, 10 main stat, 30 maximum health, the first item ready); the **Rotten Meal** (25 to whoever eats
  it, him too); **Demeter's sacred trees**, eaten from with a Claw and weak to fire. The arena stage is new
  (`boss_erysichthon.tres` in place of `boss_glutton.tres`) and the laboratory's Stage C copies it; the old Erysichthon and stage
  are test fixtures for the systems he no longer uses.
  **The second round, the same night:** no per-hit cap on Vitality Devour (only the quarter floor); the Rotten Meal is poison (31 on
  him); Boss Immunities also Hesitating, Confused, Deceived, Compelled, Fear, Blind, Deafened, Off Guard; Gate Devour's **contest**
  (a trial: only casters whose casting stat is below his Physical); **Starving** (+10% Output Efficiency a round he devours
  nothing, up to +30%); a Chomp or a Feast on somebody under a quarter of their health **swallows** them (out when the belly is torn
  open, he is staggered or he falls; digested in two of his turns); a stagger bar that costs him no turn (**Reeling**: hit harder
  until the next turn of whoever's turn he was staggered in); no phase marks on the boss bar and no unseen phases in the codex.
  **The Ash Warden and the Bellkeeper left the game** (test fixtures for the `bosses` suite; their lab variant set aside). The
  Feast table is at the level-22 party's armour.

- **The card game: "try them all", 2026-11-27 afternoon** (`docs/proposals_2026-11-27_card_hacking.md` section 8; `docs/card_game.md`
  "Hacking"; ledger rows "Card game: Tethers", "the Message", "relics and Blessings", "both hands, own devices, rooms together",
  "played together over a network", "hacks for both"; suites `cards` and `net`). Everything waiting there but the gates' own cards:
  **Tethers** (a card type held on the table, fraying and snapping; Leash, Siphon, Guard Link; the Leech ties one, the Severer cuts);
  **the Message** in every deck, growing by the player's choice among an event's random offers, every word twice at the last boss
  (never a win by itself); **each gate's own starting relic** (placeholders, from the main game's passives), **the Blessings** as the
  run's first choice (three so far; the designer will add more), **the party's passives as rare relics**; **both hands at once**,
  **each on their own device**, **the rooms together** on one screen; **network co-op** (one seed, every choice a move the host
  numbers, done on both in order); **every card hack played by both** (one screen or two machines; in a dungeon or story). Iron
  Buckle's fight-start Block now lasts its first turn (a bug). Not committed yet.
- **The card game as Prometheus's hacking, 2026-11-27** (`docs/proposals_2026-11-27_card_hacking.md`; `docs/card_game.md`
  "Hacking"; ledger rows "Card game: the gates as characters", "the hacking twists", "two players", "Card game as the hacking
  minigame"; suite `cards`). The designer's answers to the twists, co-op and characters. **The ten gates are the characters**
  (`data/card_characters/`), equal in power, World open and the others opened by 3 code fragments each; placeholder decks and
  suggested playstyles. **The twists built:** three layers with their own bosses (the Colossus, the Devourer, the Core), harder and
  darker deeper, the map pixelating; the trace meter and its answers; half-read code; encrypted intents and Scan; Lethe; the Devourer
  (eats cards, chokes on a Status card); short rests and the long rest; six oddities; section 11's hacking juice. **Two players**
  Slay the Spire 2's way, on one screen (Swap, Ready each, votes, rooms in turn); network co-op not built (the plan is in the
  proposals file). **The main hacking minigame:** every hack plays as the card game unless its Minigame is Board (the three boards
  kept); `Hacking.boards_for_tests` keeps the board suites on their boards. Twists 7 (Tethers) and 10 (The Message) are explained
  and 15 suggested there. Not committed yet.
- **The card game's enemies choose, 2026-11-27** (`docs/proposals_2026-11-27_card_ai.md` "Chosen, and built"; `docs/card_game.md`
  "How enemies choose"; ledger row "Card game: how enemies choose"; suite `cards`). All 22 suggestions, no twists: rules before the
  pattern, opening moves, limits, countdowns, leans, phases and splits, traits (Enrage, Curiosity, Overtime, Toll, Reactive,
  Asleep, Mode Shift, Invincible, Command, Pack, Linked), Status cards (Wound, Dazed, Slimed, Burn), Entangled, Confused, cards
  taken, help for allies, summons, hidden intents, the Second Sight relic and a run Challenge. The ten enemies got them, and nine
  new ones in eight fights (`tools/build_card_ai_content.gd`); the doc has an overview of Slay the Spire's decks the designer
  asked for. The designer will make cards for the archetypes later. Not committed yet.

- **Enfina's paths, 2026-11-27** (`docs/proposals_2026-11-26_enfina.md` "Her paths, chosen and built"; ledger rows "Enfina:
  Vanguard path (Firebrand)" to "Grab on the other side"). The Vanguard has Firebrand at 41 (whoever Breakthrough drives aside
  catches fire, and so does anybody her splinters hit) in place of Daunting Roar, which went to the Warden of Cover; the Warden's
  Interceptor now lets Step In reach 3 tiles, burning or not, for no walk. The Juggernaut is unchanged and open. Barrels as
  targets: blasts, aim and the pad's lock-on take them in (an aim starts on somebody, not a crate). The Barbarian's and the
  Glutton's Grab is a secondary action too. Not committed yet.

- **Enfina: through, not around, 2026-11-26** (`docs/proposals_2026-11-26_enfina.md` "Chosen, and built"; ledger rows from
  "Enfina: through, not around"; suite `enfina`). Barrels and crates break: the TileSet's Health (12 for now, the designer's to
  set per tile), worn down by anybody, broken at once by Enfina (Breaker). Burning, she walks straight through what breaks (Burn
  Through; a keg goes off on her), splinters fly (Splinters), smaller foes are shouldered aside (Shoulder Through), and Step In
  reaches two tiles (Intercept). Breakthrough, a charge in a line that leaves fire three tiles wide. Grab is a secondary action that
  carries an ally for free. Weak Points marks what breaks. Blazed Path burns longer and harder. On a map she smashes barrels and
  crates. Momentum (Planted) is out of her kit. Not committed yet.

- **The card game's juice, 2026-11-26** (`docs/proposals_2026-11-26_card_juice.md`, `docs/card_game.md` "How it feels" and
  "Slots"; ledger row "Card game: juice"; suite `cards`). Everything the designer chose ("All" for sections 1 to 10; item 29 as
  the enemies' own idle animations, slower when hurt; every sound, tune and picture a slot). A fight is played back a beat at a
  time over views that stay, with the hand as a fan, cards dealt, played, exhausted and shuffled, an aiming arrow, drag to play,
  blows that knock, flash, stop and shake, statuses as badges, intents as pictures, the enemies as their main-game figures acting
  one at a time, and a victory and a defeat of their own. Around the run: a wipe into each room, the map walked, reward cards
  turned over, gold and relics flying to the bar, a chest, a fire, an event typing out. Options has "Card game: fast". Section 11
  waits on the card game's place in the world. Not committed yet.
- **The card game, 2026-11-26** (`docs/card_game.md`; ledger row "Card game: the baseline"; suite `cards`). A deck-building run in the
  manner of Slay the Spire, the genre's plain baseline with none of the twists: a map to a boss, fights with energy, Block and
  intents, card rewards, upgrades and removals, rests, shops, events and relics, all in data files with placeholder names and
  numbers. On the title screen as "Card Game" until it has its place in the world (Prometheus's hacking or Enfina's game).
  Also that day: the work of 2026-11-17 to 21 committed in two commits (the passives session's and this one's), and the playtest
  build `1cddc90` published to the restricted page.
- **The designer's round of 2026-11-21** (ledger rows "The interface's look" and "Barrels one size, pulled back" to "No step over
  an animation of their own"). The interface is in the look from before T again (the theme's own, End Turn in the accent, each
  screen's own palette; SkyLook kept, not put on, and its coloured rings with it). Barrels are one size however far the view is
  pulled back. A click between the turn's buttons no longer walks anybody. The move area's outline is brighter. A fight opens with
  the shatter, and "Conflict Endless" comes as the view pulls back over the other side. Nobody with an animation of their own for
  a blow steps back and forth on top of it. Later: the opening is slower and cannot be skipped, the view held still for it
  (zooming had cut it short); a turn of the wheel skips no card. The sky's pixels at dawn and dusk are switched off, and the
  skill slots' rings in their icons' colours are back, on the old look.
- **A playtest of the Glutton fight, 2026-11-20** (ledger rows "Arrival name plate" to "Back from a fight on the map's
  ground"; suites `ways`, `explore`, `fightcards`, `sizes`, `figures`). An arrival's name rests right of the portraits and their
  marks, above the bottom HUD; a big creature's condition look, ring, shadow, wading water and weather hang from the middle of
  its drawing; a pack that goes in stays in (the Gnawers took turns hanging back and backed away); back from a fight won on the
  map's own ground, everybody stands where they ended and walks over to the leader. Later that day: Cyrus's four blank slots
  (the pointer crossing the action bar as it dealt in stopped its fade: `UiFeel`'s fade now has a tween of its own; `feel`),
  the dark between two people hiding neither in a fight, only standing in it hiding (`light`, `aimind`; built the other way
  round first by mistake, and undone),
  and the tether drawn as a string of strands that frays, its fibres floating (`figures`; look only). Then the board no longer
  blinking: the view on whole pixels, raised pieces too, and the floor's tiles drawn smooth from their mipmaps for zooming
  (`camera`; measured in a real window).
- **The designer's passive list and armour, 2026-11-17 to 20** (ledger rows from "Elusive" on; suites `passive`, `gear_wear`,
  `dungeon`, `store`). Elusive gone (Light Footed covers it); Nade Juggler into Quick Hands; Low Shot and Night Eyes into Cat Eyes;
  Cat Burglar I, Agile I and Mercy I folded into the next rank and renumbered (Cat Burglar 24, Agile 32, Mercy I 16 and II 41);
  Iron Hide I into heavy armour (Brigandine 27, Plate Harness 36; the old II and III are now Iron Hide I, 16, and II, 41); the
  sheet shows only the passives reached; "a Bright Area", "a Dim Area", "a Dark Area"; player text says "N% Damage Mitigation"
  and "+N% Output Efficiency". Everybody wears a basic armour in place of the Defense bands (Enfina's Basic Heavy Armour 18 / 27 /
  36, Cyrus's and Alithia's Basic Armour 12 / 20 / 28, Prometheus's Basic Cloth Armour 9 / 17 / 24 - cloth, a fourth kind a step
  below light, with secondary effects to come), and only their own kinds of armour (Cyrus light, Alithia light and medium,
  Prometheus cloth, Enfina any). The Dungeon Demo holds everybody's basic armour at its first (Enfina 18, Cyrus and Alithia 12,
  Prometheus 9); its
  store sells no spellbooks, has Studded Leather (light) and a Mail Shirt (medium) beside the Brigandine and Hardened Leather
  (light) and a Scale Coat (medium) beside the Plate Harness; every piece's preview says its kind under its name; it pays 400
  and 800 gold for its first two fights and 200 found in the sewer.
- **Exploring, maps and some weirdness, 2026-11-19** (`docs/wander_built.md`; suite `wander`; the designer on the proposals of that
  day: "2. Do all / 3. Do all except the ones kin to Alan wake and the Sky Slips"). Section 2, all of it: a map to open (N) drawn
  from what the party has seen, with pins and a count of secrets; an arrow at the screen's edge to the newest pin or the goal;
  secrets (notes on walls read by pointing, stashes, cracked walls with light through them); marks only the dark (Cat Eyes) or a
  light shows; climbing (raised ground by a ladder, or by Cyrus alone once he has Cat Burglar, the others called over by the safest
  way they know; doors barred from one side); the hours (a shop
  shut at night, a townsman at home, guards' shifts) and the weather (floods after rain, ponds frozen in winter); foes that roam and
  chase; rest spots (a short rest once a day each, then Meditate or Resuscitate on the rest's own panel) and travel between them
  by Iris's rainbow; a bed of sound per area and steps by what is underfoot. Section 3 but the Alan Wake pieces and the sky slips:
  an archive with a room that changes out of sight and a corridor that loops until noticed; the stopped clock, the lighthouse lens
  and the child's shoe as moves outside a fight; struck-out words in clues and a gate that speaks as it opens; a statue, a bin and
  a lamp post with things to say; a dream-place reached by sleeping at a rest spot (scale and drift zones, a lamp puzzle, fights
  rehearsed with a blessing drawn for the run); Lethe's touch (a neighbour who forgets the party, names fading on the map, a clue
  lost until found again, Lethe Water forgetting a move for two turns). All of it is in The Wanderer's Quarter, the tenth of the
  Stealth Stages, and its dream. Every number is a PROPOSAL; all art, sound and writing are placeholders behind slots.
- **Publishing to itch without the test stages, 2026-11-19** (`docs/itch_release_proposals.md`; the designer: "Go with all five
  suggestions, I like them"). Two builds: `tools/release.sh` is the playtest build, everything in, and `--publish` sends it to
  the restricted page "Messengers of Playtesting" (`eplogos/messengers-of-playtesting`); `--release` is the public build - the
  release check first (`tests/run.sh release`), then the three "... Release" presets (`tools/release_presets.cfg`), whose
  `release` feature (`Release`) hides the stages and demos from the title screen and quiets the stand-in sounds but footsteps,
  and whose Exclude Filter leaves the test content out. One stand-in picture (`art/placeholders/stand_in.png`) for the eight
  items that borrowed Study's icon; a release stops while any shows it unless `--allow-stand-ins`. The playtest build was
  published to the restricted page that evening, as the designer asked; the public page is untouched.
- **How the game feels, the second round, 2026-11-17** (`docs/feel_built.md` "The second round"; suite `feel2`). The proposals
  of that day as the designer chose them: the idle's pace (slower hurt, faster with the nerve broken, slower a while settled), a
  rush that stops (a shove slides and skids; a charge skids beside a foe), the party as a party (a friend falls, a heal answered,
  won together), sound with a place (from its side of the screen, gone well off it, dulled behind a wall; a guard's steps heard;
  voices in a fight, silent until filled), stealth felt (a takedown's beat and fold, a thrown thing that flies and acts where it
  lands, hiding spots that stir, a held breath, a body's scrape and marks), the world shaken (trees and things that stand, lights
  swinging, a blast's light, dust indoors), into a fight (the map becoming the board and back, without merging the scenes; a look
  at what you face; placed with a thump), the view (never quite still; weather near the eye), music in layers (waiting on parts).
  Maps and fights stay two scenes (the designer, 2026-11-17: anybody else on the map would be caught in the fight, or keep to its
  time and wait for their turn, so nothing would go on around it - "proceed as is then"). Felled fighters keep the grey (the
  designer, 2026-11-17, told what else shows somebody down, and that a prone fighter lies on their side much as a body does).
  Fixed the same day, from the designer's play: a tree's shade and wet ground took the day's tone a second time (a tinted square
  under a tree at dawn and dusk, wet ground darker in all rain) - both multiply layers are unshaded now; the look at what you face
  pulls back until all of them fit; UiFeel no longer asks for a meta that is not there (red errors as numbers counted); and a
  skill's icon fills its slot to the slot's ring, which is thicker (`SkyLook.SLOT_RING` 2, `SLOT_EDGE` 2, `SLOT_CORNER` 3; it
  was a ring of 1 with the icon 6 and 5 in, corners 10). Kept as they are (the designer, 2026-11-19): the view's drift
  (`CameraController.drifts`), and the Mimic's turn even when it follows the last of the party, which lands it where its own
  initiative would have.
- **How the game feels, from 2026-11-16** (`docs/feel_built.md`, kept current as each part goes in; suite `feel`). The designer on
  the proposals of 2026-11-16: "in general i love all of these recommendations", and a line for each section. Built so far:
  the Comfort dials (12), walking (1: ease in and out, followers that fan out, wet prints, the dash), the map's camera (2: soft
  follow, looking ahead, rooms, a look about on Left Alt, arriving) and things to use (3: a door that swings, what is in reach
  outlined with its prompt beside it, pick-ups flying to the bag, a lamp put out, a wall broken); depth's next steps (4: a tree's dappled shade and swaying crown, a
  hazier backdrop, the new DepthPiece kinds Edge, Crate, Pillar, Statue, Lamp Post and Railing, hops between heights on a map)
  and water (5: a waterline on whoever wades, depth by colour, the world mirrored, splashes); a blow from the attacker's side (6,
  experiments with a switch each: wind-up and stepping in, facing, a spell's light about its caster, resisted and vulnerable
  felt); the interface in motion (8: buttons that answer, panels that fade in, the action bar dealing itself in, the queue's
  face stepping forward, numbers that count) and **its look, T** ("K, lighter", the designer's pick of 2026-11-17: every panel a
  smooth blue night with stars strewn on it and a few loose pixels at one corner, pill buttons, the menus' and the sheet's cards
  in its colours; `ui/sky_look.gd`, slots in `art/ui/sky/`). Every number is a PROPOSAL. Doors have picture slots too
  (`docs/depth_on_maps.md`). Then sound that follows the picture (9: muffled behind a menu, in slow motion, indoors in the rain
  and in the dark; the music giving way for a bubble, a reveal and a fall; echo by place; a voice tick for each speaker; a bed by
  place and a pulse when a watched map is on edge), conversations (10: the speaker lit and the others dimmed, with a switch; bars
  for a line tagged [#bars]; the camera pushing in over a long exchange; moving words written into the line), life about the
  place (11: `MapLife` birds, rats, a cat on a wall, grass and chatter; moths at a lamp at night; banners brushed and pushed),
  and the pad last (7: rumble for blows, thunder, a wall, a heartbeat near death; a press a moment early kept and acted on;
  a held direction quickening). All twelve sections are built.

- **Walls are 192 tall, 2026-11-16** (`Depth.WALL_LIFT`; it was 160). The designer asked for something between 160 and 256, was
  sent four views at 160, 192, 224 and 256, and chose 192, three quarters of a tile. Doors follow, and so does a `DepthPiece` left
  at its own Height (roofs and arches); the Light stage's balcony is three quarters of the way up, 144. A wall's face for the
  artist is 256 x 192 now (`docs/depth_on_maps.md`). Raised ground is 96, half a wall as it was, their pick the same day from
  pictures of 80 and 96; its face for the artist is 256 x 96.

- **2.5D with the art there is, 2026-11-13 and 14** (Job 1 of `docs/fable_brief.md`; CLAUDE.md "Depth"; `docs/2_5d_plan.md` has the
  whole story; `docs/depth_on_maps.md` is the guide for putting it on a map and the sizes for the artist; suite `depth`; ledger rows
  "Depth A/B/C"). View only.
  - A: raised ground and walls drawn lifted with faces, the cutaway about whoever is behind them, barrels as things that stand,
    whoever climbs drawn up there, doors and breakable walls standing, mist rising over it.
  - C: what is lifted lit by the lamps by the way it faces, never through its own wall; the foot of walls shaded.
  - B: `DepthPiece`, a node for a roof (fades for the party), an arch, a balcony, a tree (its crown slides as the view moves) and a
    backdrop behind the ground (Everywhere: all round the map, no end). The Light stage (stealth stage 9) shows one of each.
  - With it, by the designer's word: the sewer's channel is water to the rules too (see-through, no high ground); the Light stage's
    two ways into the hall have real doors; the weather is over the layers.
  - **The designer's third round, 2026-11-15, approved and committed the same day** (`docs/2_5d_plan.md` has their words): a shut
    door facing us shows its front all the way up, its top only a leaf thick; a door
    in a wall we look along stands at its building's side, meeting the roof, and open has its ring at the end towards the outside.
    Their answers: the thickest fog goes over everything (as built), the town below stays as it is, walls they are still thinking
    over, and they are trying the box at the feet.
  - **The designer's second round, 2026-11-14, built on the 14th and 15th, approved and committed on the 15th**: only a thick
    fog's mist rises over walls, arch and tree; the
    lighter dark for whoever has Night Eyes is back as it was and the glowing eyes are gone instead; a door is as tall as its wall
    and drawn by which way its wall runs (a leaf seen edge on in a wall we look along, flat against the side of the way open),
    with a store on the Light stage for one that faces us; the box that stops the party at walls is small and at their feet
    (`ExplorationParty.body_corners`); the cutaway is as tall as whoever it is about (`Depth.cut_shape`); in a WaterPatch's water
    whoever wades sends rings out, figures are mirrored and the rain's rings are whole. Pictures of walls at 256 sent beside 160.

- **The designer's later message of 2026-11-13** (ledger rows of that date from "An InstaHacked Gate Nade kept"; CLAUDE.md "More to
  look at"; suite `atmos`):
  - All nine of section 21's new atmosphere ideas built: lights mirrored in the wet and in water, leaves and petals on the wind,
    birds' shadows, smoke and cloth in the wind (`WindBanner`, `ChimneySmoke`), a glow round lights and darker edges after dark, low
    mist by night, far lightning before a summer storm, the sky's pixels showing at dawn and dusk, and water that moves (`WaterPatch`).
    The Light stage's yard has a pond, a banner, washing and a chimney.
  - A Gate Nade torn apart by InstaHack stays unused; Enfina's "Mine." is out.
  - The interface page has six more looks from K (O to T), R recommended.

- **The designer's message of 2026-11-13** (ledger rows of that date; CLAUDE.md "Light that moves", "After a fight", "The wind's way,
  seen", the four's lines; suites `speech`, `clock`, `daysky`):
  - The four's lines at new moments (big hits at half health, brought back, a condition lifted, an enemy running, out of castings,
    praise for a kill, Enfina's Step In).
  - Light that moves (flames dancing, lights swaying, fireflies, dust in window shafts) and the field settling after a won fight.
  - The wind shown by what blows and drifts, not an arrow; fog held all day by a scene; the heat calmer and through the day; lightning
    across the whole view; the sundial's weathers held through the hours.
  - The interface page has five sky looks (J to N); a page with the courtyard drawn three ways for 2.5D (proposals 20 and 22).

- **The designer's second message of 2026-11-12** (ledger rows of that date from "InstaHack costs no gate" on; CLAUDE.md "Only under the open
  sky", "Darkness comes on slowly", "The calendar to look at", Night Hunter; suites `dispel`, `triggers`, `ways`, `stealth`, `preparespells`,
  `weather`, `daysky`, `clock`, `figures`):
  - InstaHack costs the hacked caster no gate; the AI's cancel and dispel thresholds fall with the gates its caster has open, and deeper magic
    counts for more to undo.
  - Several Mimics are shared out over the party, nobody with two more behind them than another.
  - Night Hunter is E, Cyrus's from 24. Path spells and Devotion's are always prepared and never counted.
  - Fog, blizzards and sandstorms: checked that whoever is close still sees (3 tiles in a fight, a guard's Dim sight on a map).
  - Rain and everything else of the sky stays out from under roofs. Darkness, however it comes, fades in.
  - The light stage's sundial: the calendar, every weather, a round of them all. Proposals 20 (four looks in blue, for justice) and 23 (the
    sundial and the calendar's look); the interface page has the new looks.

- **The designer's messages of 2026-11-12** (ledger rows of that date; CLAUDE.md "The round of 2026-11-12", "What the weather does",
  "The weather on the ground and on the creatures", "Hunting in the dark", "Dispelling and cancelling, for the AI"; suites `weather`,
  `wallcheck` new, and `dispel`, `speech`, `sheet`, `preparespells`, `triggers`, `ways`, `light`, `blast`):
  - The Sorcerer has Instahack and Dispel Magic, and its mind weighs them: a casting cancelled or magic undone only when worth a casting.
  - The lab's casters threw blasts through walls: the AI only checked a clear line for one-tile blasts. Fixed; `wallcheck` plays the fight.
  - Section 18, all but things that sway: the weather as rules (wind on shots and fliers, Land and Take Off for nothing, deep snow,
    lightning, Soaked, heat and cold, thick weather, steps heard in the rain, prints guards follow) and to look at (puddles, snow, frost, ash,
    sand, prints, splashes; drips, steam, snow and ash on figures, dust, the cold, breath, cloth in the wind, weather poses).
  - Cunning and above hunt in the dark: where somebody went in, an area there, a dispel, a search, the dark's edge as cover.
  - Reactions all go off, by initiative; cones go diagonally; the Mimic takes its turn after one of the party's, a different one each round;
    a pack waits two turns at most; the walking range is quieter.
  - Heal and Dread Visage always prepared (Devotion's); the preparation window shows the fight's details; a reveal the first time a kind
    is studied; a line of Enfina's and one of Prometheus's per monster (to write); Alithia's new lines; the Gun has the torch for now.
  - Proposals 19-22 (more places for lines, the interface's look and art for the artist, atmosphere, 2.5D); `docs/sound_slots.md`.

- **The designer's messages of the evening of 2026-11-07** (ledger rows of that date; CLAUDE.md "Darkness is cover", "Section 17's answers",
  "More weathers, eased", and the figure's shapes; suites `beckon`, `light`, `daysky`, `figures`):
  - The game started at a black screen from the Project Manager: new classes and icons had never been through the editor's scan. Imported
    in place, `.uid` files committed; CLAUDE.md and a memory say to import after adding scripts or pictures.
  - Shadows thrown down the screen (a light above the figure) were mirrored. Fixed, with a test.
  - Beckoning Light (Alithia; Hermes, Iris on a map). Kindled Faith (24). The Gun puts a guard's own light out from afar on a map, in place of
    Lifted Torch, until the designer moves it to a later ranged move. Silhouette and Blessed's numbers on trial.
  - Darkness is cover: nobody sees into or past it but who sees in the dark, in a fight and on a map.
  - Eleven more weathers, by season; changes of sky and light eased; figures soak in the rain and dry; steps louder and splashing in the rain;
    figures lit as a smooth rounded body (a switch in Options; reading the pictures' own edges smeared them, the older side light too, and is
    gone); the shine mask's slot (`docs/shine_masks.md`).
  - Night Hunter's D turned out to be how hiding works already; section 17 has what else it could be.

- **The designer's later messages of 2026-11-07** (ledger rows of that date; CLAUDE.md "Spells that make light", "How light falls on a
  figure", "The board without its squares", "The fight's interface"; suites `lightspells`, `figures`, `hudlook`):
  - Fallen Friend is a reaction only. Unbowed I-VII on Alithia. The Ash Warden is All Knowing.
  - Dancing Lights, Flare in place of Unveil, Votive Flame's mark, Daylight (on the ground or a weapon), Light Void over all but what says it wins.
  - Cyrus: his Gun shoots out lights, Shadow Step, Silhouette, Ink Bottle, In Plain Darkness. Alithia: Calling Out, Blessed in the Light, Nowhere to Hide.
  - What is on somebody shows on them, with no icons over the head. Figures are lit by what is near them, and throw shadows in their own shape.
  - The board hides its tiles (option A). The interface picks of section 11 but "Less over the map" and "End Turn".
  - `docs/chatgpt_party_characters.md`: the four characters, for the designer to give ChatGPT.
  - The day: a curve through about thirteen marks, each day's weather and sunset, clouds, mist, rain, the moon, the seasons, a place's own sky, lamps by the clock. A new moon is No Moon, and the month moves dawn and dusk.
  - Enfina: Blazed Path, Flashover, Cauterise, Share the Fire, Through the Fire, Burning Titanfall, Drills (a passive), Reads the Form, Throw a Friend, Anything Is a Weapon, Arrest, Carries Them.
  - Lines in a bubble over somebody's head, per creature, by what happens in a fight. Only Enfina's placeholders are written.
  - Prometheus: Shrink, Transposition, Grease, Wall of Stone, False Life, Withering Touch, Blight, each with a book.

- **The designer's message of 2026-11-07** (ledger rows of that date; CLAUDE.md "Aimed on a map", "Letting go of a
  tether", "Ways of its own", "All Knowing", "Light", "The clock and the calendar"; `docs/light_on_maps.md`;
  suites `aimed`, `letgo`, `ways`, `newspells`, `clock`; stage 9):
  - Damaging moves and traps on a map are aimed (MapAim). A hit starts the fight and whoever it hit takes it before
    anybody's turn. A wall takes no fight. The Great Snare is aimed, and a trap that bursts starts a fight.
  - A right click on what a tether holds ends it, at any point. Another player's needs them to agree.
  - A fifth level of smarts, All Knowing, reads the party's kits and prepared spells. The Ash Warden has it.
  - Commanders, grudges, hunters, bodyguards, packs, fears, learning, greed, moods by phase, per creature.
  - Alithia: Sleep, Calm, Suggestion, Detect Magic, Arcane Eye. Prometheus can learn Mesmerise.
  - All the light ideas, projectiles giving light, illusions stopping or giving light, a clock and a calendar, time
    seen going by, and a stage to look at all of it.
  - Phantom Wall is placed by two points, along eight directions, up to its length of five, and is drawn along
    the line it was placed on, a diagonal corner to corner.
  - Light spells from the proposals: Dancing Lights with no tether, Flare in place of Unveil, Votive Flame marking whoever it
    hits for 8 of their turns, Daylight on the ground or on a weapon, and Light Void winning over every light but Daylight.
  - Fallen Friend is a reaction now: a blow that would fell an ally never lands, and they go down looking dead.
  - Alithia has Unbowed I-VII: Fear at 1, Confused 8, Compelled 16, Blind and Deafened 24, Dazed 33, Choking Ash 46,
    Stunned 56.
  - Illusions are seen through one by one: her side walks through a Phantom Wall or across False Ground, and whoever
    of the other side sees that, and anybody Trained or smarter, ignores that illusion from then on (Combat "Seen
    through, one by one").
  - A fight with nobody in it no longer starts: a ward that is sure, with nobody left who would fight, raises the
    alert once instead.
  - Going without tiles: three sizes of it in `docs/proposals_2026-11-07.md` section 13. Nothing built.
- **The designer's message of 2026-11-06** (ledger rows of that date; CLAUDE.md "Illusions", "The AI's mind",
  "Light", "Sounds", "Spells have no levels"; suites `illusions`, `aimind`, `light`, `audio`):
  - Sounds: all of `docs/sound_plan.md`, placed as they are and kept off GitHub.
  - Light: Bright, Dim, Dark; Ambient; time of day changing during play; lamps, braziers, lanterns, Burn.
  - Nine illusions on the Illusory Shepherd's path: Phantom Noise, Phantom Wall, Seeming, False Ground, Phantom
    Killer, Fallen Friend, Phantom Company, Mislead, Weird. Cyrus can put on a fitting disguise while hidden.
  - The enemy's mind: all 14 ideas, four levels of smarts, and four dials per creature.
  - Mindfulness contests on Ecstasy and Terror. Fireball gone, Wildfire in its place. Spells have no levels.
- **The designer's lists of 2026-11-05** (ledger rows of that date; CLAUDE.md "Shoves, foreseen",
  "Spells and what they rest on", "Preparing spells", "What opens and closes a fight", "Join
  codes"; suites `enchant`, `spellstwo`, `outsidespells`, `preparespells`, `shoveaim`, `hazards`,
  `fightcards`, `joincode`):
  - Alithia's Compel, Steady Heart, Ecstasy, Silence, Mesmerise, Restorative Aura, Four Reflections
    (Illusory Shepherd), Composure, Clear Sight, Terror, Elemental Ward, Shared Burden. Prometheus's
    Turn Aside, Flame Fan (Elemental Vanguard), Storm Cloud (Elemental Conductor), Light Void, Ravenous
    Dark, Unveil, Great Snare, Company Unseen (the new Gates of Mnemosyne), Cling, each with a book.
    Burner, River Flow, Wind Swoon and Crystalise are areas that leave ground behind. Votive Flame
    reveals. Cyrus's Night Eyes.
  - Tethers: size in every preview, gone when they hold nothing, 5 a second on a map, a tether can hold
    ground. Darkness is a rule now (zones only: map lighting is a proposal), with who sees in it.
  - Preparing spells: 5 to 35 by level, at a long rest and as the Dungeon Demo begins, locks, a window per
    player, and a Prepared page on the sheet.
  - The shove preview (figure, arrow, burst, damage) for every shove. Title cards, the boss reveal in all
    four parts, entrances and warning tiles, falls, the party's falls with an optional last word. Three
    hazards: Demolition Charge, Gale Urn, Tar Cauldron. Packed join codes. `PROTOCOL` 7.
- **The designer's long list of 2026-11-04, and two more on 2026-11-05** (ledger
  rows of those dates; CLAUDE.md "The fight's view", "What aiming shows", "Stealth
  mode", "Find Familiar", "One player to a machine", "What the other machine may
  send"; suites `openly`, `combatview`, and new sections in `coop`, `net`, `saves`,
  `hitpreview`):
  - Cyrus can Interact as a secondary action (Quick Hands).
  - The camera frames a blow, leans after what flies, kicks as it lands and glides
    to the start of a player's own turn; late arrivals are shown one at a time.
  - A blink's tile lights up; a blast's range shows while aiming and on the tooltip
    (Titanfall, Tremor); a prediction shows on anybody a skill only cannot get to.
  - End Turn holds for 2 seconds as a player's turn opens.
  - Stealth mode: only Cyrus creeping, anybody invisible and the familiar slip by
    unseen; anybody else walking within 8 tiles of a guard is noticed. Creep is a
    toggle. The familiar shows its true sight and hides on Cyrus's spots.
  - Every multiplayer error on the list, and a security pass over the network and
    the saves.
  - Prone: free to lie down, half movement to get up; half from ranged moves and
    areas, double from melee; Undo Move takes it back. Cyrus's Low Shot and the
    Saboteur's Kip-Up. The Ranger goes prone (the Goes Prone tick); Erysichthon never
    will: it is immune. Undo Move no longer leaves a walk's bonuses behind.
  - **Suggested, not built, waiting on the designer:** title cards at the start and
    end of a fight, a more impactful entrance for enemies, showing deaths, and a
    shove prediction ("Waiting on the designer", item 9).
- **The designer's round of 2026-10-31** (ledger rows of that date; CLAUDE.md
  "Co-op", "Network play", "Moves outside a fight", "Stealth maps"; suites
  `coop`, `outside`, `invisibility`, `net`, `csv`):
  - **Co-op on one screen follows the network's rules.** A picture or puzzle is
    both players' whoever opened it: the keyboard's player keeps the mouse, the
    other gets a pointer of their own (A, LB/RB, B; their own hand for the bag).
    A conversation draws the one camera to whoever began it. A conversation cut
    off by a scene change no longer leaves its starter with the focus for good -
    likely why player 2's presses went unheard.
  - **Party Management** comes up in co-op whenever somebody joins the party
    (on both machines over a network), and shows each character's portrait.
    Each player has a slot edged in their colour; Player 2's shows dashed
    while nobody plays in it, saying how to join (the pad's button as printed -
    Cross on a DualSense - and, hosting, "or from another machine"), so the
    panel shows it is up to two players. The title screen's Players panel too.
  - **Hosting:** a Copy button beside each address to give. Look for games needs
    nothing typed - it hears hosts on the same network.
  - **The familiar's own key:** R (a pad's L3) to it and back; Tab is who leads.
    **Find Familiar is cast from the Spells tab only**, as the other spells
    are: G no longer casts it, and the stealth bar's button for it shows only
    while one is out, to let it go (the designer: "Casting the familiar
    shouldn't have its own key").
  - **Attacking moves out of a fight** start a placed fight in reach, the move
    its opening blow (walls: still spells, items and Enfina). The blow is free,
    but a spell spends its gate as normal; with none left it cannot strike.
  - **The Spells tab out of a fight** is the fight's (a shelf a gate, castings
    at its start), with a shelf for the Gates of Iris first; Out Of Combat Only
    drops the gates left empty. **Invisibility** is there, not on the stealth
    bar; it is only offered to somebody who knows it (it had been offered to a
    Prometheus who had not learned it), and Prometheus knows it from the start
    for now - not so in story mode.
  - **Cover Leap removed** (it was the progression sheet's "Light Cover Leap"),
    and Lands In Cover with it. `PROTOCOL` 5.
- **Pictures searched together, stores shared, the camera drawn to a
  conversation** (the designer, 2026-10-31; `docs/multiplayer_plan.md` "Added
  after Step 3", CLAUDE.md "Network play"; suite `net`):
  - Both players may have the same point-and-click picture open, each on their
    own screen; the other walks up and opens it too (an eye over a player's
    head on the other's map says they are looking). What either finds, takes,
    turns or solves is the other's at once; each sees the other's pointer and
    what their clicks say; dials and pieces move on both. Two reaching for one
    thing at once: the first gets it, the other is told.
  - A conversation's picture opens on both; whoever began the conversation
    closes it for both.
  - A store is each player's own and both may have the same one open; every
    deal is made on the host out of the one purse, both stores redraw, and the
    last of the gold is bought once.
  - The joiner's changes - a picture's as they are made, a menu's as it closes -
    are laid over the host's player's (flags and bags entry by entry, gold by
    how much), so neither undoes the other. The Journal opens from a picture
    over a network again.
  - A conversation one player begins glides the other's camera to them, and
    back once it ends (`CAMERA_GLIDE`, `CAMERA_BACK_SECONDS`: PROPOSAL).
  - Not yet tried on two real machines.
- **How moves are felt** (the designer, 2026-10-30: everything in
  `docs/move_feel_proposals.md` "except ... moves that come down from above
  (hammers, suns) or up from below (spikes)"; built 2026-10-31):
  `combat/MoveFeel.gd`, the new parts of `combat/Projectile.gd`, CLAUDE.md
  "Projectiles", suite `projectile`. All of it placeholder art and sound,
  drawn or generated in code behind slots - the designer makes the real ones.
  - A flash at the hand as a move leaves (muzzle, glyph, swish, roar, puff),
    and a burst in each element's own way where it lands.
  - Each move's look: SkillDefinition's Projectile Look (tracer, twin tracers,
    dart, rock, nail, burning limb, great orb, swirl, vacuum, code, chain, bag,
    drops, candle, speech bubble, jet), Hand Look, Impact Look (40 of them:
    swooshes, claws, stars over a stunned head, a seal, a column of light, a
    dome, a storm...) and Ground Mark; the proposals' moves have theirs set.
  - Three new styles: Beam, Spray (the breaths, Censure, the roars), Back To
    User.
  - A miss flies on past, a graze bursts dimly, a copy taking the blow
    shatters (`Projectile.verdict`).
  - Weight from the numbers: hit-stop and shake by the share of health taken,
    the longest for a kill, slow motion for the last of a side or a boss.
  - The number says what happened (bigger for a big share, "Graze", cracked
    when resisted, a jagged star when weak to it).
  - Marks on the ground fading over two rounds; a condition's mark flying into
    its strip on the HUD; a mend's motes and the health bar seen filling;
    sound in three (launch, travel, impact - slots, stand-ins while empty).
  - The fight's own moments: a line from a readied move to whoever set it off,
    a "!" and a face for a reaction, a declared move's glyphs turning faster as
    it comes due and landing harder, a crack on a staggered boss's bar, a part
    struck flashing, a zone spreading out from where it landed. Shoves kick up
    dust and thud into walls; a summon bounds out of its caller; a thrown body
    goes over on an arc; a stolen or looted thing flies to its taker.
- **Pictures, stores and dragging, across the network** (2026-10-31;
  `docs/multiplayer_plan.md` "Added after Step 3"): a point-and-click picture or
  a store opened for the joiner's player opens on the joiner's screen, and what
  it changes goes back to the host (a hotspot sending the party to a map sends
  the host there). Over a network a picture stops nothing - only its own
  machine's party stands, as for a menu - and a press made while a menu or a
  picture is open is that menu's. A dragged body slows the dragger's own group
  on its own machine; each group creeps on its own player's keys, and the
  joiner's creeping is told to the host so its steps go unheard there too. The
  share-out offer is only made on the stranded player's own machine.
- **Placeholder projectiles** (the designer, 2026-10-30, "go ahead with what you
  suggested ... add traces following behind"): `combat/Projectile.gd`, CLAUDE.md
  "Projectiles", suite `projectile`. Every move but a melee blow, one at its
  user's own tile or one that moves somebody is seen going from its user to
  where it was aimed:
  - an orb in its element's colour, a trail behind it, a burst where it
    lands;
  - a bolt, an arc over what is in the way, a streak along a line, or a fan of
    three for a cone.

  The blow lands as it arrives. Each move has Projectile Style, Texture, Scene
  and Colour slots. The designer also asked for ways to make moves land
  harder: `docs/move_feel_proposals.md` (all PROPOSAL).
- **The designer's additions to network play** (2026-10-30;
  `docs/multiplayer_plan.md` "Added after Step 3"):
  - The joiner chooses whom to play on joining; the host keeps at least one.
  - Party Management in the pause menu, on a map and in a fight: a change is
    asked of the other player, and made only if they agree. In a fight it
    waits for one of the host's characters' turns and goes with the moves.
  - The host can kick the joiner out.
  - Conversations: both pick the answer; picked differently, both pick again.
  - A joiner seated mid-fight comes into the fight: it plays it through from
    its beginning, fast, until it stands where the host's does.
  - What the joiner aims and chooses on a map is its own, on its own screen,
    and only the result goes to the host: a throw, a click on a guard, a
    readied cone, the guard a move is used on, who goes unseen, the Outside
    Spell's choice.
  - Alithia's familiar is shared.
  - A hack or a quick time on a map is played by whoever it is for. Over a
    network neither pauses.
- **Online by ENet + UPnP** (network play Step 3): hosting asks the router to
  open the game's port (on a thread), the Players panel shows the address to
  send or points at a virtual LAN app, and the port is shut on leaving. The
  suite checks the panel, not a real router.
- **LAN, the first part** (network play Step 2, items 1-2): the `Net` autoload
  hosts and joins over ENet, a host's beacon is heard by Look for games, the
  joiner is seated as the second player on its own machine, whom each steers is
  the host's to set, and a machine leaving takes its player with it. The
  Players panel has the network half. Suite `net` plays the joiner in a second
  Godot. Then the joiner follows the host: it joins a game under way onto the
  host's map, goes wherever the host goes, has the host's Campaign, and goes
  back to the title screen when either leaves. Then the two walk together
  (each group walked on its own machine, the other's a puppet), the joiner's
  E, G, Tab and stealth keys are done on the host as the joiner's player, and
  pings go both ways. Then guards: on a watched map only the host's watch
  decides, and the joiner's guards, doors and lamps show what it says. Over a
  network a menu stops nothing (the designer's answer) - only that machine's
  own party stands. Then fights: played on both machines from one seed, each
  player's moves sent to the other, questions answered on the decider's machine,
  and every turn checked to be the same on both. Conversations run on the host
  and are shown on the joiner, who chooses when it is theirs. A player leaving
  mid-fight hands their characters to the other (the designer's answer).
- **The seeded fight RNG** (network play Step 1): all 16 rolls in Combat.gd
  through `Combat.rng`, seeded from the encounter's "seed" meta or at random;
  `fight_state()` writes a fight down for a replay to be checked by. Suite
  `rolls`. For one player nothing changes.
- **Download only, for Windows, macOS and Linux** (network play Step 0):
  `tools/release.sh` builds the three (no browser build), packs them
  (`.zip`, `.tar.gz`, the Mac's own `.zip`) and pushes the channels `windows`,
  `linux` and `mac` to itch. The Mac build is signed ad hoc, not notarized, so
  macOS asks before it first opens. Neither has been run on a Mac or a Linux
  machine yet.
- **Local co-op, two players** (`multiplayer/Coop.gd`, CLAUDE.md "Co-op",
  suite `coop`): Players on the title screen and the pause menu; a group
  each on a map, one camera, a leash; turns, menus and conversations go to
  whoever's they are; a player left steering nobody is offered the party to
  share out. **Pings** (Z; in co-op a pad's Share). The other player can ask
  Alithia's player for her familiar (Tab) while it is off her shoulder.
  LAN and online are not built.
- **The readied "steps into an area" trigger is a great cone** (12 tiles,
  respects blocking), in fights and on maps.
- **Breakable walls act as walls** until broken (sight for every size, cover,
  guards' routes, nothing aimed at them but a wall-breaking blow).
- **Smarter enemy readies** (PROPOSAL): scored by what they would do; casters
  only within reach; the cone down the party's way in; Protects Its Own on the
  Ranger and the Hired Bow.
- **Stay Here** (X / pad Touchpad) and **moves readied on a map** (lost when
  out of sight).

- **Moves outside a fight, all three phases** (`docs/outside_combat_plan.md`;
  `exploration/OutsideMoves.gd`, `ui/outside_moves_panel.gd`; suite `outside`).
  - The map's action bar shows the leader's moves, gates and noise.
  - Each skill has an Outside Use: mend, revive, speed, blind, scare, confuse,
    read, switch off magic, ambush or break a wall, blink, fly, lure, hiding
    spot, trap.
  - Marks: Out Of Combat (lets the spell pay from Iris first) and Noise.
  - U (pad Share) hides the UI.
- **Find Familiar** works on any map (`exploration/FamiliarKeeper.gd`). E while
  steering sends it to Alithia's shoulder. The first casting after a long rest
  is free.
- **Magic sensors** (`Guard.Kind.SENSOR`) and **small gaps** (Blocks 4) on
  stealth maps.
- **Paths** change only at a long rest. The character sheet was redesigned
  (Sheet / Moves / Levels).
- **Disarm, Deep Corrosion and Light Swing** handoff done.

## Waiting on the designer

**The short version, as a checklist for the designer, is `docs/to_do.md`** - keep it in step with this section.

- **Erysichthon's last lunge, 2026-12-07** (Done recently): answered the same day - its quick time is four keys in one second, half
  what it was, and only Enfina and Cyrus answer it ("Alithia and Prometheus simply don't take any damage"). Still theirs: its words,
  the wording doc's section 14, and the supporting enemy of his stages.

- **Getting the player ready for a quick time, 2026-12-07**: answered the same day - 1, 3, 4 (Erysichthon's growl) and 5 built (Done
  recently); 2 (half a second to read the keys) and 6 (a Quick Times option) are not to be done. Theirs still: the lead-in's sound
  (slot `quick_time_comes`) and the numbers by feel.

- **Lappy's three tracks, 2026-12-07** ("My Gospel Is Gunpowder", "Luce del Desiderio", "Elegy of the End"): answered the same
  day - Lappy says on their YouTube channel that anybody may use their songs with credit, not commercially, and the Credits page and
  the README say so. Before the game is ever sold, they need Lappy's leave or replacing. Still theirs to say: the ambience sounds
  (`audio/ambience`), credited only under the sound effects' line.

- **Erysichthon's Gnawer waves, 2026-12-06**: with the Gnawers now crawling out of the sacred trees from three quarters of his
  health, I took the three waves of two (round 3, his belly's first break, three of his side fallen) off both his stages. Answered
  2026-12-07: they stay off ("nope, gnawers work as anticipated").

- **The glossary's words and key, 2026-12-06**: the 20 Terms are my wording (data/glossary/glossary_book.tres, Terms, editable in
  the inspector), and the lookup key is F1 and a pad's Share in a fight with one player - both PROPOSAL. Erysichthon at 18: his
  numbers measured there (docs/erysichthon.md), for the designer to tune from if they want; Claw and Chomp together down Prometheus.
0. **A dungeon of hand-made maps, 2026-12-04** (`docs/dungeon_demo_beat_chart.md`, a first draft; replaced by Evergrove, the designer,
   2026-12-24, so nothing here waits). The designer means the Town
   Demo to be the first of the hand-made maps of a new dungeon demo, to show a lot in a short time (for a portfolio as much as
   for players). The draft: the town and six maps below it, 35-45 minutes, six things shown well, three ways into the town, five
   threads carried to the boss, and what is still to build (water's own rules; the doors and the threads were built 2026-12-04, or
   were there already). Theirs: the hook, the boss (Erysichthon or someone new), the party, which of the six stay, map 5, the
   card-game hack - the doc's "Questions for the designer" - and the maps themselves.

0. **Elements, conditions and weather, 2026-12-04** (`docs/proposals_2026-12-04_elements.md`): which of the proposals to build -
   water's own rules (wading, soaking, the sluice), elements meeting, upgraded elements, Frozen as Ice's, the weather's further
   effects - and its three questions. (2026-12-05: they want Burn Through in Chapter I and Breakthrough in Chapter II or III;
   Breakthrough at 20 since 2026-12-06. 2026-12-07: Burn Through stays at level 4, apart from Breaker, and kegs and doors keep
   their health - "Kept as is". The same day: 1.1, 1.2, 1.5 and 1.6 built, 1.3 not wanted, 1.4 set aside; 1.7 onward still to
   answer.)

0. **Wording, 2026-12-04** (`docs/wording_2026-12-04.md`): every line of that round a player reads, mine, with a slot for theirs (the
   designer: "send me every single text that isn't mine so that I can replace them with my own wording"). Section 9 lists older
   lines the new health has made wrong in a fight: the Wall of Stone's and the Cracked Wall's glossaries and `WALL_HOLDS`.

0. **Erysichthon, 2026-11-27** (`docs/erysichthon.md`, "Still open"): his stages' supporting enemy. (Answered 2026-12-05: the card
   game's two elites went too; every boss is to have a stagger rule of its own; the doc's values approved for now, with the
   designer's changes; what falls out of his belly is the stage's - which prize on which stage is my pick. 2026-12-07: "Remove
   choking ash" - done, and Unbowed is six ranks.)

0. **Enfina's Juggernaut, 2026-11-27** (`docs/proposals_2026-11-26_enfina.md`, "Her paths, chosen and built"): the Vanguard and
   Warden changes are built; the designer: "i don't want juggernaut to be about her being immovable. ill need to think about it".
   After Chapter I (2026-12-07: "I'll be looking at juggernaut after chapter 1 is finished"), with whether Planted comes back
   anywhere. Also theirs: which tiles break and their Health (the TileSet), and the levels of the new pieces. (Answered 2026-11-27: the Vanguard keeps its name for now; the enemies' Grab is secondary too, built.)

0. **The card game as Prometheus's hacking, 2026-11-27** (`docs/proposals_2026-11-27_card_hacking.md`, sections 7 and 8): built
   (above), twists 7, 10 and 15 and all the co-op ways too ("try them all"). Theirs: the gates' own cards and playstyles ("which I'll
   refine later"; their starting relics are placeholder picks), more Blessings (remind them), which hacks in the world are how long
   and give which gate's fragment (every hack is one easy fight for now), and every number (all PROPOSAL). Every sound, tune and
   picture is a slot (`docs/card_game.md` "Slots").
0. **A dungeon run, and Erysichthon again, 2026-11-20** (`docs/proposals_2026-11-20_dungeon.md`): three maps and three fights,
   the designer making them; ideas for the run's through-line, the maps, fights 1 and 2, four ways to redesign Erysichthon (my pick:
   one Hunger bar), and five questions (level and party, beast or king, carry-over, rests, the demo's place).
0. **The passive list, armour and the Dungeon Demo's store, 2026-11-17 to 20** (ledger rows from "Elusive" on): the name of
   Prometheus's armour kind ("Cloth" for now) and the secondary effects that make it worth wearing, then cloth pieces to buy;
   Hardened Leather (light, 28 Defense, 225 gold) and the Scale Coat (medium, 32, 275 gold) are proposals, names too; in the
   demo the Padded Jacket (12) gives nobody anything (Cyrus's and Alithia's basic armour is 12 there, Enfina's 18, and Prometheus
   cannot wear it). Outside the demo, bought armour hardly beats the basic armour (the Padded Jacket is worse than none from
   level 8).
0. **The proposals of 2026-11-19** (`docs/proposals_2026-11-19.md`, the mock-up `proposals_2026-11-19_interface.png` beside it): the
   interface nearer the artist's style or another theme (four directions), exploring and maps, and some weirdness after Honkai Star
   Rail, Control and Alan Wake. The designer kept T and took only 3's coloured rings (built 2026-11-19: each skill slot's ring in its
   icon's colour, `SkyLook.icon_ring`). Sections 2 and 3 were answered and built the same day (`docs/wander_built.md`), and the
   designer's answers of that evening built too: raised ground by a ladder or by Cyrus alone (from Cat Burglar), the rest called
   over by the safest way they know; rest spots a short rest once a day each, no preparing of spells (only a long rest, from the
   story); rainbow travel free and timeless; the dream with no rest; Forgotten's mark FM; guard shifts that change while the party
   watches (the Light stage's post by the hall's north wall). Theirs now: every number by feel; the writing (the notes, the
   oddities' lines, the ten gate lines, the echoes); sounds for the new slots and pictures for the pieces drawn in code; Lethe Water
   (they are looking at it); and the rest of the proposals, which they will answer later.
0. **Publishing to itch** (`docs/itch_release_proposals.md`, all five built 2026-11-19): when to publish publicly. Answered
   2026-12-07: no minigame but the stealth and the quick times in the public build (no pictures, hacks or cards), and no stand-in sounds
   ("I'll have to look for more sounds to put in"; `Release.STAND_INS_KEPT` has been empty since 2026-11-27). The items on the stand-in picture (the keepsakes, the archive
   ledger, the forged letter, the magnifying glass, the sealed requisition and the rest) are only given by the stealth stages, the
   demos and the pictures, all left out of the public build, so they need icons only for the playtest build. The playtest build
   goes to the restricted page whenever they ask.
0. **How the game feels** (`docs/feel_built.md`): every number in it, by feel; whether the banner at the top should go now that the
   prompt is beside the thing in reach; whether a thing that stands (a crate, a pillar) should stop people by itself (a rule, so
   theirs; raised ground climbable on a map was answered 2026-11-19, "Do all", and built); and the speaker stepping up
   (`DialogueBalloon.speaker_steps_up`), an experiment with a switch (the attacker's motion over the party's own attack animations was
   the other: gone on 2026-11-21, "it looks weird"). All twelve sections of the proposals of 2026-11-16 are built.
0. **The second round of feel** (`docs/feel_built.md` "The second round", built 2026-11-17): every number by feel; the sounds for
   the new slots (a guard's step, a takedown, a clatter, a rustle and a creak, a body dragged, voices in a fight) and the music in
   parts (`<track>_wary`, `<track>_fighting`).
0. **From the 2.5D work, 2026-11-15** (ledger, the rows' NextAction): the box at the party's feet (they are trying it); whether the cutaway reads right now; and
   every depth number by feel, with the water's rings and mirror.
0. **From later on 2026-11-13:** how strong and how often the new atmosphere is, by feel (the interface's look is chosen: T, built
   2026-11-17). 2.5D (A, B and C) is built (above). `docs/fable_brief.md` has three more jobs worth Fable's time.
0. **From 2026-11-13:** the timings and strengths by feel (darkness, lightning indoors, the heat, the after-fight beat, fireflies).
0. **From the second message of 2026-11-12:** painted weathers for the calendar
   (`art/ui/weather/<weather>.png`); Night Hunter's level (24 is PROPOSAL; after Chapter I, 2026-12-07); the
   lightning flash's share under a roof (0.15) and the darkness timings (1.2 s darkening, 0.8 s otherwise).
0. **From 2026-11-12:** Night Hunter (E now recommended, or D+; after Chapter I, the designer, 2026-12-07: "I'll check night hunter
   after chapter 1 is finished"); the two study lines on each monster; which look for the interface
   (proposals 20; a page with the looks and the art list); which of 19, 21 and 22 to do; sounds for the empty slots (`docs/sound_slots.md`);
   who draws lightning (nobody yet: "None yet", 2026-12-07); shine masks with blue for cloth to try the wind on; the weather numbers (all PROPOSAL).

1. **Outside moves, PROPOSAL values** (ledger):
   - durations: blind 12 s, scare 15, confuse 20, switch off 60, fly 20, cover
     60; hurry x1.5 for 20 s (Quicken 60);
   - the 30 s cooldown on gateless moves;
   - Iris paying first for marked spells;
   - heals landing on the worst hurt (no picker);
   - (answered 2026-10-31: the opener is free, but a spell spends its gate);
   - U / Share for Hide UI;
   - lures landing ahead (no aiming yet).
2. **Moves not placed in the outside table yet:** Cleanse, Persuade, Deceive,
   Steal, Hack, Catalyst, Trailblaze, Grab, Slip Past, Sanctuary of Light,
   Recant, Illusory Dragon, Grand Design.
3. **Spells to mark Out Of Combat, and Noise for every move:** 142 moves have
   none set.
4. **Find Familiar values:** learned at level 1; the rat, cat and raven numbers;
   a sensor raising the alert a whole level.
5. **Secondary stats** (asked about earlier, answered in chat, no decision yet):
   more uses for each secondary stat, a table of which stat each contest
   tests, and a stat point system that does not depend on gear. Later (the
   designer, 2026-12-07: "I'll look into secondary stats at a later point").
6. **Multiplayer values:** local co-op is built with the plan's defaults
   (PROPOSAL) for its open questions. Also open: which pad button pings (none
   is free; Share for now in co-op), the 10-tile leash, the 12-tile cone, and
   which enemies Protect Their Own. Over a network (2026-10-31): two players
   changing one thing at the same moment - the first stands, the other is
   undone and told (a PROPOSAL rule, the ledger's "what the joiner changes");
   how fast the camera glides to a conversation (CAMERA_GLIDE 4,
   CAMERA_BACK_SECONDS 1). On one screen (2026-10-31): the keyboard's player
   keeping the mouse; the familiar's to-and-back key (R, a pad's L3). Answered
   2026-10-31: the second pointer's buttons are to be tried (APPROVED_TRIAL);
   Party Management for whoever joins only in multiplayer; an opening blow at
   a placed fight lands wherever the fight puts everybody, free but for a
   spell's gate. The network itself is approved - see "Next to
   build". **Itch is left alone** - nothing published, the page untouched -
   until the designer says (2026-10-30: more work on the game first); then the
   browser version comes off and the Mac and Linux builds go up. Shipping the
   music as Ogg Vorbis, and notarizing the Mac build (an Apple developer
   account), are theirs to decide (`docs/multiplayer_plan.md` Step 0).
   The additions of 2026-10-30 were built with these defaults (PROPOSAL):
   - the host keeps at least one character when the joiner chooses;
   - over a network, whoever began a conversation presses on through its
     lines, and plays any quick time in it;
   - local co-op still lets whoever began a conversation choose (the
     designer's "both pick" was about a network game);
   - a fight joined under way is played through at 8 times the speed;
   - a change of hands in a fight waits for one of the host's characters'
     turns.
7. **Projectiles and how moves feel:** built, but every timing and size is
   PROPOSAL - the projectiles' (0.16-0.5 s by distance, a fifth longer for an
   arc; a beam's hold, a spray's half second), how long each look plays,
   the weight (no stop under 8% of somebody's health, a heavy blow from 25%,
   0.18 s for a kill, slow motion 0.3 s at 40%), a mark lasting two rounds, a
   number up to 1.6 times as big. The Automatic choices too (a glyph for every
   spell, a column for every mend, a scorch for every fire move). Which look
   each move has is the designer's to change in its skill file. Moves coming
   down from above or up from below were left out, as asked.
8. **OPEN rows in the ledger**, all after Chapter I (the designer, 2026-12-07: "I'll look into the open rows of the ledger at a
   later point, but I'm seeing it's all stuff for after chapter 1"), among them:
   - Deep Corrosion's duration (5 vs the handoff's 3);
   - Corrosive Round at 41 equal to the Gun;
   - Venom Fan vs Exposing Shot;
   - Tripwire's burst.
   Settled the same day: Resuscitate's gate stays as it is, and boss control resistance is Boss Immunities'.
9. **Sounds:** the designer's "sword" sound goes on Sweep Strike, Chain Hook and Disarm when it comes.
   Not placed, no answer yet: `frog`, `train_passby`, `funny_boing_1` and `_2`. A place's own ambience is a SoundArea's
   (`docs/sound_by_place.md`).

10. **Waiting on the designer's choices, 2026-11-07:** `docs/proposals_2026-11-07.md`, sections 1 to 17 chosen and built but for: Night Hunter
   (D already happens; D+ recommended, section 17's "Night Hunter, again"), whether Poison Dart is the move to snuff torches, more ways for Alithia in the
   light, how the shapes and the soaking look, whether guards hear the louder steps, and section 18 (weather on the map and on the creatures). Whether Phantom Noise is strong enough for Iris. Every illusion's,
   every AI dial's and every new move's number, to test by feel: Enfina's levels and numbers, Unbowed's levels as given (33 and 56, not the tiers 32 and 54; 46 went with Choking Ash, 2026-12-07), Shrink with no contest and no
   boss immunity. The Great Snare's x1.2 and hold. Which creature has which way of its own. The bubble lines themselves, which are placeholders and only Enfina's.


## Good to know

- **For story mode, when it is made:** Prometheus knows Invisibility from the
  start for now (`starting_spells`; the designer, 2026-10-31: "when we actually
  start making the story mode, he won't know it here yet") - take it out, or
  give it by the story, then. Its book (`invisibility_spellbook`) is no longer sold:
  no store sells spellbooks (the designer, 2026-11-19).
- To try the familiar with guards: Stealth Stages, stage 8, The Familiar
  (Alithia and Cyrus at level 10; grates, an arcane ward, a cracked wall).
  It is built by `tools/build_stealth_stages.gd` (`stage_familiar`). Or use any
  story map she is on; the familiar works there now, without guards.
- A map that is not a stealth map names its familiar's animal in its
  MapSetup's Familiar Form.
- The designer works on Windows. Godot is found by `tools/find_godot.sh`.
  Close Godot before pulling, so the editor does not write old scripts back.
