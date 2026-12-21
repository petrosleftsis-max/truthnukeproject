# Enfina’s Evergrove trial

20 December update. [Hero weapon damage, armour and shared spell timers](evergrove_trial.md) also apply in the comparison fight. Prepared Wind Shot is optional. A level 18 playtest from the designer’s 18 December brief. All names, copy, costs and tuning are proposals. There is no permanent progression change.

## Play it

1. In a development build, open **Arena Mode**. Under Erysichthon choose **Erysichthon · Enfina trial · Level 18**. The regular Erysichthon card is the comparison fight.
2. Choose five techniques. Use **All**, **Main**, **Secondary** or **Reaction** to filter. Point at a technique or move focus to it for details. Small screens and large text use tabs. On these, use **Details** or Inspect for the diagram. A circle marked E is Enfina, a square an ally and a triangle an enemy. Diagrams explain relationships. Use the battlefield for actual reach.
3. Selecting a sixth choice starts a swap. Pick the one to replace or use **Back** to cancel the swap. Selecting an equipped technique directly removes it. Undo reverses the most recent draft change. Reset restores the five you opened with. **Back** from the main view discards the draft. **Begin trial** starts the encounter with three Points. The Arena remembers the last confirmed five this session.
4. **Presets** lives under Equipped. Type a name to save a complete draft. Select a saved name to preview its five. Change the name in the field to rename or duplicate the selected preset. Loading changes the draft and can be undone. Delete asks for a second press. Presets are local to this device in `user://enfina_techniques.json`. Saving or deleting a preset is independent of confirming the current draft. Presets contain names and technique IDs only.
5. On Enfina’s turn, open **Main** or **Secondary**. Look for warm borders, initials and diamond costs alongside ordinary skills. Focus or point for a Points preview. Choose a legal creature, object or body part on the map. A self action commits when you select Enfina. Take the Initiative also works from the turn order. Coordinated Strike and Protective Strike ask for an ally after the enemy or part. **Back** returns to the enemy choice, then exits targeting. Cancelling beforehand is free. The first strike still costs its point if the invited ally declines.
6. **Keep Fighting** appears automatically on a qualifying lethal hit. The shield on the HUD marks a reaction. Choose an action and target under the actor’s name. Back declines. In multiplayer a different player can decline the action for their character. Forecasts describe the current situation. A heal estimate alone cannot guarantee survival.
7. On the existing Evergrove map the host can use **Pause → Enfina trial · Techniques → Use techniques**. This only equips the trial. It leaves the map’s roster, level and encounters as authored. A short or long rest restores all Points and reopens editing. Use **Prepare techniques** on the map rest panel or when the spellbook opens for preparation. The pause entry remains available even when nobody prepares spells. Use **View techniques** on Enfina’s sheet for a read-only review. **Turn off trial** is available before fighting or after resting. The normal Arena card starts a fresh ordinary fight. The public release offers neither entry.

## Three comparisons

- Start with Coordinated Strike, Destructive Strike, Rally, Take the Initiative and Keep Fighting. Compare the belly with Cyrus in gun range and out of range. Try protecting several allies through Feast. Hold two points to see which opportunities compete with saving someone.
- Try Exploit an Opening, Make It Count, Overexertion, Protective Strike and Endure. Study the boss first. Compare the next ally’s preview before and after the strike, then move them to test the protection.
- Try Relentless Assault, Stand Behind Me, Destructive Strike, Rally and Endure. Change the angle of attack. Try three blows on a nearly broken belly. Compare with the regular card under the same conditions.

Record what you expected before choosing, what you gave up, and what you chose next. A repeated technique can be a good result. Look for a reason to hold a point as well as a reason to spend one. If players spend by mistake, ask them to point to the cost, the part and the ally before another attempt. If they can explain the cost but always choose the same move, investigate the encounter and incentives separately from how clearly the choice is presented.

## Technique status and review points

Each row describes an implemented trial behaviour. M means main, S secondary and R reaction. These are working values from the brief.

| Technique | Action and points | Behaviour to check |
| --- | --- | --- |
| Coordinated Strike | M 1 | 100%. A willing ally can react with a legal ordinary attack against the same target. Choose the same part where reachable. Declining keeps Ready. |
| Exploit an Opening | M 1 | 125% on a Studied enemy. Another ally’s first positive direct hit gets +50% Output Efficiency once. |
| Destructive Strike | M 1 | 100% on the host once, 250% on the chosen part or breakable object. Normal structure rules and belly rupture still apply. |
| Overexertion | M 1 | 225%. Incoming damage multiplier ×1.25 until Enfina starts her next turn. |
| Relentless Assault | M 2 | Three separate 75% hits with separate rolls. Rechecks the same tile and part. Stops on a lost target. |
| Protective Strike | M 1 | 100%. One ally gains 50% mitigation against the struck enemy’s next damaging hit, including an area hit. |
| Endure | S 1 | 50% mitigation and no more walk this turn. Forced displacement still works. |
| Stand Behind Me | M 2 | 50% when the line to an ally crosses Enfina first. Lists current enemy → ally pairs. Movement changes the result. No shelter from a whole-field Feast. |
| Rally | S 1 | Once per other ally within three tiles at activation. After mitigation take the larger of 25% or Iron Hide II, then Shared Burden, then Last Wall. No recursive sharing or transfer of theft or drain. |
| Take the Initiative | S 2 | Move the pending slot or borrow the next one after Enfina. The log names the vacated round. Start and end effects run on the moved turn. Reaction priority stays on ordinary initiative. |
| Make It Count | S 1 | +10 on the next contest against one Studied enemy. A failed attempt uses the mark. A forecast does not. No immunity bypass. |
| Keep Fighting | R 2 | Within three tiles. One offered main or secondary action resolves before the hit is applied once. Includes a potion, Heal and Catalyst if available, or an offensive action. See limits below. |

The protection effects and contest mark end at Enfina’s next turn. The opening lasts until spent in that combat. Ordinary abilities and their uses, cooldowns and ranks remain separate. A 100% technique uses modifier 1.0 regardless of Greatsword Attack’s current rank.

## Ownership and limits

- **Designer** chose the twelve mechanics, five of twelve at level 18, a shared pool with repeat spending, full recovery and optional reselection at either rest, the timing of the moved turn, the rescue choice, and isolation from permanent progression. Three points is the provisional baseline.
- **Brief author’s proposals** include the first-hit opening, directional 50% shelter, Rally’s largest share, +10 to a contest, and a three-tile intervention. No learning system, Iron Hide II revision, global scaling, tether overhaul or Shoulder the Burden.
- **Designer’s interaction decisions** put techniques beside ordinary skills, keep resource trade-offs implicit and extend reaction previews to all reaction skills. The separate tab, a second divider within Main or Secondary, extra warnings, synergy tips and cost tutorials are outside this pass. Art direction awaits the designer and artist. The comparison plan below records the design discussion.
- **Codex proposals** include presentation details, diagram geometry, button wording, the Arena card, pause controls and the ordinary attack list (Cyrus’s Rapier or Gun, Alithia’s Sass Club, Prometheus’s Fire Burst). Named parts and a reachable ordinary body hit are separate options. No automatic substitution after commitment. Copy is tracked in sections 26 and 28 of the wording review.
- Keep Fighting covers actions that resolve from the current position through a creature or self target, including an area aimed at a creature. It does not expose every special targeting mode. Ground-only placement, several destinations, movement, commands, whole-turn and declared actions, special items requiring another choice and whole-field casts are outside the current picker. It cannot grant walking, refresh a spent reaction or start a full turn. Fallen Friend gets its ordinary chance to prevent a blow. Last Wall can make the hit nonlethal before the intervention is considered. Overlapping lethal hits are settled in arrival order, with eligibility checked again after the first.
- Ready is the existing reaction system. The separate Prepared Actions proposal and time project are still pending designer review. The trial has no permanent entries in the skill database or generated review.
- A saved exploratory run retains points and choices. A fresh Arena fight starts whole. The Arena draft preference is session-local. A networked fight uses the encounter’s original file identity even when the host seeds a copy. The trial uses the existing move owner, replay and decision channels.
- The authored orchard was left untouched. Headless checks do not establish controller comfort, artwork, whether the encounter as placed offers the intended opportunity, or an actual two-player trial playthrough.

## Implementation and evidence

- Rules and state live in `combat/EnfinaTrial.gd`, `combat/Combat.gd`, `campaign/Campaign.gd`, `control/CController.gd` and `multiplayer/Net.gd`.
- UI lives in `ui/technique_picker.gd`, `ui/level_select.gd`, `ui/pause_ui.gd` and `ui/combat_ui.gd`. The sheet, rest panels and portraits use the shared trial state. The reaction prompt is shared with ordinary fights. Both trial scripts have their Godot UIDs.
- `tests/enfinatrial_test_driver.gd` is registered in `tests/suites.txt`. Save coverage also lives in `tests/saves_test_driver.gd`. Use `tests/run.sh enfinatrial` to repeat the focused checks. The action-related drivers in this checkout include `skills`, `reaction` and `enfina`. There is no standalone `actions` driver.

### Headless observations

The Arena test opens the real menu, changes Keep Fighting to Overexertion and presses Begin trial. It reaches the level 18 fight with that substitution. The test also checks the pause picker is drawn above the pause layer. With the fixture’s 27-point belly the break returned the drained health and contributed 20.25 Stagger. Destructive Strike cost the host 22 HP once. Coordinating Cyrus’s shot also broke the belly. A three-hit sequence entering Famished absorbed one temporary HP, then recorded 16, 17 and 17 HP lost. A separate break stopped the sequence. These are fixture observations, not balance targets.

The ordinary network suite played two Godot processes. In addition the trial tests cover the seeded encounter identity, state transfer, remote move validation and replay, and the decision paths with scripted answers. They do not constitute a live network trial. The lack of a separate general on-hit pass for reactions is documented in `prepared_actions.md`. The trial’s coordinated hit calls the normal landing hook once. Other kinds of reactions retain their existing handling.

Before the technique UI pass, the trial driver passed all 141 checks on 19 December 2026. Other passing results include `enfina`, `reaction`, `lethal`, `felled`, `damage`, `condur`, `dot`, `paths`, `spellstwo`, `illusions`, `erysichthon`, `glutton`, `rottenfruit`, `saves`, `restcycle`, `restuses`, `coop` and `net`. See [the reliability pass](evergrove_pass.md) for the interrupted run, corrections and combined coverage. The updated Arena test in `tests/encounter_test_driver.gd` verifies every ordinary card by name and order as well as the new entry.

## Technique UI comparison, 19 December 2026

**Can a player plan a turn using familiar action categories, remember the shared pool and discover the value of holding a Point through play?**

The designer suggested adding techniques to the skills panel or giving them their own tab. Codex proposed grouping by action, previews, replacement and the comparison exercise. The designer chose integration, removed the proposed extra subdivision and extended reaction previews to every reaction skill. The designer explicitly wanted players to discover the consequences of spending through play. The final interaction is collaborative. Copy, colours and diagram details remain Codex proposals.

| Prior interaction, recorded from code | Current interaction | What to watch |
| --- | --- | --- |
| Main attacks and a separate Techniques button. Choose a technique, then a row containing a target and sometimes an ally. | Main and Secondary contain the prepared actions. Pick directly on the board. A second choice selects the ally where required. | Does a new player open Main first? Can they recover from a wrong ally without losing the chosen enemy? |
| One scrolling checklist, descriptions on every row. At five, remove something before adding. | Available, Equipped, Details. Select a sixth choice and replace one slot. Back cancels the proposed swap. | Does a player who wants to try one new move know which five will actually start the fight? |
| A number on the separate button. Different slots and points were easy to confuse. | A five-slot draft and a three-Point reserve. The reserve previews expenditure on focus and while aiming. | Can players say how many actions they have equipped and how many Points would remain? |
| Reaction prompts always spoke of a single spent reaction. | The prompt identifies the trigger, acting character, target, forecast and actual cost. Each option changes its own preview. | Can players tell a free reaction from a paid one, and explain what Skip will do? |

The table is a reconstruction of the earlier controls and the new behaviour. It is not a report of player performance. It preserves the interaction sequence without reproducing the artist’s work. A separate tab remains an alternative to test on paper if a crowded panel proves hard to scan. A tab reduces the number of visible actions but asks players to remember which abilities belong to another screen.

Keeping the same action locations takes advantage of recognition. Showing the expected balance next to the current balance lets the player check a plan at the moment of choice. Withholding strategy warnings leaves room for learning. A reversible draft makes experimentation less costly. The trade-off is that more actions share a single panel and a second target can add a step.

### Proposed playtest

Use the same encounter, starting positions and five choices. Alternate which version people see first if testing the old flow on paper. Give goals without pointing to the controls. Record the first control tried, wrong selections, recoveries, time to commit, and what the player expected. Ask for explanations after the turn so the questions themselves do not teach a strategy.

1. Replace one prepared technique while keeping the other four. Return to the original five without leaving preparation.
2. Find Destructive Strike and predict what will happen to the host and belly. Ask how many Points would remain.
3. Choose an enemy for a paired action. Change your mind about the target and finish the turn.
4. Predict the next turn after Take the Initiative. After moving out of the attack line, check whether Stand Behind Me still applies.
5. Compare a free and a paid reaction. On a later attempt, let the player spend freely and ask what influenced their choice.

### Interpreting the result

A wrong prediction about the remaining pool suggests the preview needs attention. Correct predictions followed by spending the last Point are a valid choice. Investigate discoverability if people repeatedly look outside the action panels. Investigate target feedback if they find the action quickly but commit on the wrong body part. Track controller and mouse observations separately. Record a finding only after observing it.

| Input and task | First attempt | Expected result | Observed result | Recovery | Designer’s next decision |
| --- | --- | --- | --- | --- | --- |
| Pending playtest | | | | | |

## Verification of the interface

On 19 December 2026, `tests/run.sh` completed all 195 registered suites on a disposable Godot 4.7.2 console copy with zero failed assertions or reported script errors. This included the encounter sweep, everycast and the network check. The full copy preceded the last layout, preview and test refinements.

A second disposable run checked all 20 affected suites against the final UI scripts. All passed, including 182 assertions in `enfinatrial` and 31 in `reaction`. The suite command for that run was

```sh
tests/run.sh enfinatrial reaction preparespells sheet restcycle restuses pad faceaim hudlook hud hitpreview shelves icons triggers hover enfina skills coop pause encounter
```

The trial checks include real Arena launch, mounting the rest and sheet interfaces, preset operations, replacing and undoing a choice, large-text tabs, changing targets, confirming a paired strike through the ally portrait, selecting the belly, forecasting Stagger and rechecking protection after movement. At the 1280 × 720 test viewport the draft measured 1024 × 619.2 with margins of 128 and 50.4. The reaction checks include changing focus between options with different targets and triggers. Previewing leaves the combat random sequence intact.

These are automated checks. The network suite does not play the full trial between two people. A human pass is still needed for readability over the battlefield, controller comfort, player discovery and clarity of the diagrams. The existing engine cleanup warnings remain a separate task.

## Follow-up from the designer’s Arena playtest

The designer reported two failures on 19 December. Both were invisible to the original checks. Codex reproduced them and implemented the fixes. The designer requested consistency with ordinary skills. The presentation details remain proposals for review.

| What the player saw | What the original test missed | What now happens |
| --- | --- | --- |
| The Arena dimmed and only Escape worked. | The harness imported its copy first. On the designer’s machine, Godot’s saved script list predated the trial. A missing class name prevented the spellbook style helper from loading, after the shade had appeared. | Sheet and rest entry points load the new scripts by path. A mouse test using a copy of that saved script list reproduced the dim screen before the fix. Afterward it opened twelve choices, returned with Escape, reopened and launched the level 18 fight. |
| The targeting prompt ran vertically, one letter per line. | The assertion found the expected words even though the separate wrapping label had no usable width. | The ordinary skill preview shows action type, Points before and after, target and damage, technique details, and the current Back control. The preview follows the cursor. The separate Points display returns when aiming ends. |

The useful UX check is whether the information can be read **at the moment of choice**. Checking the string alone misses a broken layout. The regression checks measure the rendered controls after layout, including line count, available width and screen bounds. In the first corrected run “Choose a target” and the host HP forecast each occupied one line at every supported HUD size. The paired strike showed the enemy and selected ally together. This is layout evidence from the engine. A player’s judgment of comfort and readability is still valuable.

After both follow-up fixes, all 11 suites in `tests/run.sh enfinatrial hitpreview faceaim pad hudlook hud aimind hover reaction enfina encounter` passed. The trial suite passed 222 checks. The shared preview stayed inside the viewport and away from the controller cursor at all four corners at the largest HUD size. The eight checks at the suite level for Arena launch and rest integration were `enfinatrial encounter sheet preparespells restcycle restuses pause enfina`. These follow-up runs were focused. The earlier 195-suite result predates the two fixes.
