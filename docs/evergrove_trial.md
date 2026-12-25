# Evergrove · standard rules and the level 18 playtest

20 December 2026. The designer adopted A and B together after comparing them. The numerical settings remain open to tuning. [Checkpoint and test record](evergrove_checkpoint.md) · [Growth report](evergrove_growth.md) · [Skill review](skill_review.md) · [Wording ownership](wording_authorship.md)

From 21 December, Prometheus no longer has Kindling. When comparing repeated casts, keep the target, resistances and other passives fixed. His previous spell count now contributes no damage. Wildfire deals ×2.6 and contests Physical with Intellect. Its Gate Nade uses Item Power 40. Compare one hit on a target holding 60 tether points with no shield or transfer. Expect 42 remaining and no direct Burn. Check flammable ground and ice separately from the target’s conditions.

## Tune the rules

- **Damage.** Since 24 December every move uses all of its attribute, on both sides: STAT_SCALING in combat/Stats.gd is 1.0 and HERO_WEAPON_SCALING is gone ([attribute scaling](attribute_scaling.md)). Set armour permissions in the character’s Armour Kinds. The [growth table](evergrove_growth.md) includes hypothetical curves for comparison only.
- **Spell time.** Open a skill in data/skills in the Godot Inspector. Tether Strength sets capacity. Tether Seconds gives time from full with no hits. Tether Until Rest removes natural loss. For other timed map abilities use Outside Seconds. A skill with no explicit tether duration uses Tether Per Turn. The old percentage field is ignored. The carry list is in campaign/Evergrove.gd.
- **Hits.** Tether Damage and Tether Tick Damage override the shared values in campaign/Evergrove.gd. Zero selects the fallback. Change the reviewed expectations in tests/grovetime_test_driver.gd only when the designer changes a value. Run grovetime and regenerate the reports after tuning.
- **Existing saves.** Loading discards the old A/B switches and retains active effect records, their next ID and the preparation choice. Use the same version on both ends of a co-op session.

## Playtest

1. In the restricted build, open **Arena Mode → Erysichthon · Enfina trial · Level 18**. Keep the same five techniques, spawns and equipment. Both sets of rules apply automatically to this and ordinary fights.
2. Under **Equipped**, first leave **Prepared Wind Shot** clear. Then repeat with it enabled. Cancelling the draft discards edits. The regular Erysichthon card does not require the trial setup.
3. For a local map test, the host can use **Enfina trial** in Pause on the designer’s Evergrove map. The orchard remains local and has no authored guard encounter. Use the same party, loadout and spells when comparing runs.
4. For a map trial give Alithia Elemental Ward and Prometheus Light Void using the existing preparation controls. Select Ward, a nearby ally and Fire. Cast Light Void away from the party. Stop in a menu, compare the remainder and resume. Replace Light Void with Wall of Stone by pointing to both ends. Try a Rapier, then a damaging spell. Re-enter on the same map with the wall wounded. Check the same gap from both sides. A stationary Daylight stays at its tile. A Daylight aimed at a party member travels with them.
5. For preparation, use **Prepare Wind Shot** on Prometheus’s turn. Select one or five trigger tiles. Click the fixed impact tile, then a visible trigger centre, which can be elsewhere. A visible enemy already in the trigger asks for immediate confirmation. Try a gap between the two areas. The enemy can trigger an empty blast. Check a voluntary step and permitted undo, a decline at the reaction prompt, and a cast interrupted at release. The casting is paid up front. Only an interrupted release returns the casting. The action and reaction stay spent.
6. For co-op use the same build on both machines (protocol 13). Host chooses the setup. Joiner takes Prometheus and host takes Alithia. Compare each screen after a ward, a map wall, a change of map and entering combat. Have the joiner prepare Wind Shot. Confirm only its controller is asked, then compare the affected creatures, gate balance, reaction and interruption. Reconnect and verify remainders against the host. This is a manual script. A local network harness does not certify a two-machine session.

## What to compare

- **B** uses one shared pool per caster. At full strength the time loss is S × elapsed / D. The remaining time follows the remaining bar. Unharmed rest-bound tethers have no natural drain. Detection starts at 1,800 seconds. Arcane Eye and Invisibility start at 600. Display rounds round up. Acquiring a skill on a map is separate from continuing an existing effect.
- **Timing** uses active exploration seconds and forward story jumps. Walking calendar acceleration adds no wear. A map effect counts six seconds at round end, once on an incomplete last round too. New combat effects use the first eligible holder, caster or bearer turn per round. Extra turns still trigger effects. Existing tactical effects stay tactical. The combat fixture checks two turns per round with Burn 5, including an application between turns.
- **Conditions** use the designer’s individual Sleep and Mesmerise contests. Wake one by HP loss. Break the tether and check the rest. Calm preserves the existing spell, removes Fear and Confused on allies and grants three counted turns of immunity. Fire ward leaves Plasma unprotected. Blight applies before capping HP recovery. The HP split in Damage Transfer keeps existing rounding.
- **Hound and familiar** use the party and familiar controls. Select the Hound, leave another member behind and regroup. Its own noisy steps still count. Check that dismissal or expiry while selected returns control safely. Arcane Eye uses the existing magic sensor path. Detection raises the existing alert, sends the investigation to the familiar and dismisses it. Nothing new points to the caster. Perching does not restart the timer.
- **Rests** use Campaign.watch_rest(false) and Campaign.watch_rest(true) for narrative presentation. Short rest takes one game hour over five seconds and long rest takes eight over ten when time presentation is enabled. Automatic dungeon breaks still go to their normal results. Existing content has no new narrative long-rest scene. The two optional result streams are Short Rest Result and Long Rest Result in the sound bank. Until supplied, both use the established rest fallback.
- **A** changes ordinary player weapon power (since 24 December every move’s, [attribute scaling](attribute_scaling.md)). Keep HP, gear and Defense fixed for the initial comparison. Only then change armour. Prometheus, Cyrus, Alithia and Enfina can respectively wear up to Cloth, Light, Medium and Heavy. No medium piece is handed out. The level 64 curve, alternative Average HP and ×1 Rapier are probe data. Savage Bite uses the old live attribute coefficient and original base. The [growth table](evergrove_growth.md) separates experiments from the actual level 18 loadout. Ordinary hit counts cannot predict a complete fight. Compare two Claws plus Chomp separately from drains, belly, phases, positioning and reactions.
- **Previously built** includes Caught Off Guard, weakening and drain floors, Feast’s red danger background, its legend and the Enfina, regroup, Inventory and movement work. Their owners’ local edits were retained. Opening a danger display is a prediction. Try legal secondary consumables separately. Keep the Studio, resource cleanup and deferred content reviews separate.

## Hit accounting and open judgments

|Source|Treatment in B|
|---|---|
|Skill damage, reactions, spells, items, prepared landings|Ordinary 12, or the configured move amount. Multi-component damage shares 18 by default. Per hit, before natural loss.|
|Wildfire and its Gate Nade|18 on a damaging hit. No direct Burn. Fire on the ground keeps its own rules.|
|Poison Dart and Burning Shot|6 impact and 6 per damaging pulse. Catalyst uses the remaining tick count once per condition for tether damage. HP still uses its existing double.|
|Lingering wounds, environmental damage and damaging zones|PROPOSAL fallback 6 for comparable recurring events. Rechecked on each damaging occurrence, regardless of owner.|
|Collision, falls, incidental hits and other direct HP losses routed through lose_hp|Ordinary fallback 12 when HP is actually lost. Review exceptional self-costs, fully absorbed non-temporary zero damage and unusual multi-hit skills individually.|
|Transfer, shields, immunity and protection|The ally owes half. The redirected part costs the receiving caster zero. Any temporary HP at impact protects that entire hit. Composure does not stop natural wear. No separate aggregate hit.|
|Extension and strengthening|Slow the rate without replenishing, or change capacity preserving the fraction remaining. Healing does not repair a tether.|

For environmental configuration use **Reinforced** on a battle object and **Breaks Reinforced Objects** on a move or rank. Blocking movement and sight remain separate. Existing wall objects require qualification. Damaging spells and consumables qualify automatically. Qualifying physical moves are marked on their skill resources. Claw and Chomp are unresolved and receive no blanket monster exception. Ordinary wood and living trees do not acquire a reinforcement flag. Psychic immunity applies to nonliving structures. Check the authored object’s other resistances independently.

## Designer review

- PROPOSAL defaults are a six-second healing pulse in active exploration, recurring hazard fallback of 6, even distribution across comparable damage components, and a blocked guard trying its existing qualifying melee strike after six seconds spent trying to cross. Trained AI considers a blocked route. Cunning and above compare whole blows and movement. A reachable character remains the priority. Test large footprints, staggered sections and interrupted routes.
- PROPOSAL presentation includes the preparation checkbox, two-step area selection, separate outline colours, timing lines, reservation warning and preview/log wording. Review [sections 30–31](wording_2026-12-10.md). Ask a player to point at what will be hit and what will trigger it before confirming. Count wrong predictions and accidental cancellations. For B ask them to predict which spell survives the next round and explain why. Repeat with temporary HP and a transferred hit.
- Deferred ideas are Cyrus’s later multiplier and hidden origin, Alithia’s tether protection, the tether-dependent boss, wider preparation triggers, renewal, full chains and later Intuition. No unapproved unlocks, boss attacks, artwork, gear placement or level curves were introduced.

## Reproduce the tests

Use Godot 4.7.2 console through tests/run.sh. The harness imports a disposable copy with its own save directory. Never run a project-wide import against the working project. Use separate MOT_TEST_WORK and MOT_TEST_USER_DIR per concurrent run and only one net suite. The probes write into their test log directories.

- tests/run.sh grovetime grovewalk grovebalance skillreview
- tests/run.sh groveready for a controller walk, Undo, silence, Gate Devour, reactive passives and simultaneous Wind Shots
- tests/run.sh clock saves outside outsidespells rolls dot cond condur newspells prometheus enfina enfinatrial gear gear_wear ai ambush glutton erysichthon rottenfruit danger reaction wallcheck familiar invisibility restcycle
- tests/run.sh net
- tests/run.sh for every registered suite

See the checkpoint for results and outstanding checks. This document describes the intended review route. A step here is not evidence that a human has playtested it.
