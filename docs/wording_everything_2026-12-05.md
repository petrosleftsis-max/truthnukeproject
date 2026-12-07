# Everything else I wrote, 2026-12-05

This is a companion to [wording_2026-12-04.md](wording_2026-12-04.md). That file has the round of 2026-12-04. This one has
every other text in the game's data that I (Claude) wrote:
- the descriptions of moves, spells, items, gear, passives, conditions and paths
- the creatures' and things' glossary text, boss titles, phases, stagger hints, codex pages and body parts
- the fights' descriptions and the names spawns are shown by
- the clues, the old hacking boards and the quick times
- all of the card game

The interface's own words (the HUD, the aim prompt, the sheet, the menus, the map's panels) are a second companion,
[wording_interface_2026-12-05.md](wording_interface_2026-12-05.md), because there are almost a thousand of them.

How to use it, as in the wording doc:
- Write your own wording on each **Yours:** line and send it back. I'll put it in and leave everything else as it is.
- A line you leave empty keeps mine.
- `↵` is a line break inside the text. An *(italic note)* after a text is mine, not part of it.
- A name marked † is one I could not find in your sheets or messages (`progression.csv`, the Illusory Shepherd sheet, the
  handoff, the ledger's rows that name you as the source). Each such name has a row of its own, so you can rename it.
- Some rows say they are also in the wording doc (Breaker, Breakthrough, the Wall of Stone, the Cracked Wall): answer those there.

## How I told mine from yours

Git can't tell us: nearly every commit has me as co-author, and your own edits went into the same commits. So I went by three things:
1. **What the docs and commits say is yours.** The ledger and the docs quote you, and some commits say they keep your own edits. That
   makes the speech bubbles' lines (`data/lines/`), Alithia's lines when she changes the future, Minor Forcefield's new
   description and the story's conversations yours.
   They are left out. Section O counts them, so you can see nothing went missing.
2. **When the exact words first appeared.** Up to 2026-09-27 the game's content was mostly yours and my work mostly code, so I can't
   place text from then for sure. It is in section N, with which way I lean: a short line in your voice "reads like yours", plain
   rules text "can't tell", a name "there from the start; likely yours".
3. **Everything after that is mine**, unless 1 says otherwise. A few texts written today and not committed yet are marked so.

Words you chose and I wrote sentences around, such as Damage Mitigation, Output Efficiency and Bright, Dim and Dark Areas, stay as
they are unless you change them. The sentences around them are mine and are here.

**Changed since (2026-12-06):** the rows whose text changed after it was gathered show it as it is now, with a note: E1.19 (Braced),
G2.20 (the Gnawer), G3.25 (the Sacred Tree), H1.3 and H1.27 (Erysichthon's fights). Everything new since, and a few texts this
file missed, are in [wording_2026-12-04.md](wording_2026-12-04.md), sections 10 to 12.

Section P lists what else of mine the player reads that this doc doesn't cover (conversations, signs on maps, and what the fight's
and the map's code write themselves), with rough counts.

## How many

1480 entries of mine (A to K), 127 I can't place (N) and 68 of yours left out (O). The interface doc has
943 more of mine and 28 more I can't place.

| Section | Entries |
|---|---|
| A. Skills and spells | 290 |
| &nbsp;&nbsp;A1. Shared moves | 20 |
| &nbsp;&nbsp;A2. Enfina | 25 |
| &nbsp;&nbsp;A3. Enfina's paths | 10 |
| &nbsp;&nbsp;A4. Cyrus | 10 |
| &nbsp;&nbsp;A5. Cyrus's paths | 11 |
| &nbsp;&nbsp;A6. Alithia | 7 |
| &nbsp;&nbsp;A7. Alithia's spells | 59 |
| &nbsp;&nbsp;A8. Alithia's paths | 35 |
| &nbsp;&nbsp;A9. Prometheus | 5 |
| &nbsp;&nbsp;A10. Prometheus's spells | 52 |
| &nbsp;&nbsp;A11. Prometheus's paths | 14 |
| &nbsp;&nbsp;A12. Enemies | 35 |
| &nbsp;&nbsp;A13. Erysichthon | 5 |
| &nbsp;&nbsp;A14. Not used by anybody | 2 |
| B. Items | 133 |
| &nbsp;&nbsp;B1. Used in a fight | 24 |
| &nbsp;&nbsp;B2. Gate Nades | 2 |
| &nbsp;&nbsp;B3. Spellbooks | 82 |
| &nbsp;&nbsp;B4. For maps, stealth and wandering | 25 |
| C. Gear | 52 |
| &nbsp;&nbsp;C1. Weapons, armour, charms and bags | 52 |
| D. Passives | 107 |
| &nbsp;&nbsp;D1. Enfina | 35 |
| &nbsp;&nbsp;D2. Cyrus | 12 |
| &nbsp;&nbsp;D3. Alithia | 28 |
| &nbsp;&nbsp;D4. Prometheus | 12 |
| &nbsp;&nbsp;D5. Enemies | 14 |
| &nbsp;&nbsp;D6. Nobody holds it (dream blessings and others) | 6 |
| E. Conditions | 179 |
| &nbsp;&nbsp;E1. Conditions | 179 |
| F. Paths | 102 |
| &nbsp;&nbsp;F1. Enfina's paths | 25 |
| &nbsp;&nbsp;F2. Cyrus's paths | 25 |
| &nbsp;&nbsp;F3. Alithia's paths | 23 |
| &nbsp;&nbsp;F4. Prometheus's paths | 29 |
| G. Characters and creatures | 78 |
| &nbsp;&nbsp;G2. Enemies | 38 |
| &nbsp;&nbsp;G3. Things on the battlefield | 32 |
| &nbsp;&nbsp;G4. Familiars and hazards (`data/familiars/`, `data/hazards/`) | 8 |
| H. Fights, dungeons and the store | 52 |
| &nbsp;&nbsp;H1. Fights | 46 |
| &nbsp;&nbsp;H2. Dungeons and the store (`data/dungeons/`, `data/stores/`) | 6 |
| I. Clues in the journal | 16 |
| &nbsp;&nbsp;I1. Clues | 16 |
| J. Hacking boards and quick times | 110 |
| &nbsp;&nbsp;J1. Hacks | 105 |
| &nbsp;&nbsp;J2. Quick times | 5 |
| K. The card game | 361 |
| &nbsp;&nbsp;K1. Cards | 62 |
| &nbsp;&nbsp;K2. Statuses | 52 |
| &nbsp;&nbsp;K3. Relics and Blessings | 49 |
| &nbsp;&nbsp;K4. The gates as characters | 20 |
| &nbsp;&nbsp;K5. Enemies and their moves | 87 |
| &nbsp;&nbsp;K6. Events | 80 |
| &nbsp;&nbsp;K7. Words of the Message | 11 |
| N. Unsure who wrote them | 127 |
| O. Yours, left out (counted by file) | 68 |

The glossary book has no section of its own: its foreword and its introductions to the cast, conditions and skills are empty, and
its one page of text, The Gates, is old enough to be in N7.

## A. Skills and spells

Each move's description is its row; a move's other words (the name of what it puts on somebody, a rank's name) have rows of their own. A path's moves are sorted by path in the Where column.

### A1. Shared moves (`data/skills/common`)

| # | Name | Text | Now | Where |
|---|---|---|---|---|
| A1.1 | Blink Strike † | description | `Arrive on a tile within reach and cut down everything standing beside it, all at once.` | data/skills/common/blink_strike.tres |
| A1.2 | Break Free | description | `Struggle against whoever is holding you. Half the time against somebody as strong as you, more the stronger you are than them and less the weaker - never under one in five or over four in five. Only while Grappled.` | data/skills/common/break_free.tres |
| A1.3 | Bribe † | name | `Bribe` | data/skills/common/bribe.tres |
| A1.4 | Bribe † | description | `Pay somebody who fights for money their price, from the party's purse, and they walk away from the fight. Hover them to see what they want.` | data/skills/common/bribe.tres |
| A1.5 | Climb Down † | name | `Climb Down` | data/skills/common/climb_down.tres |
| A1.6 | Climb Down † | description | `Jump down off whatever you climbed, onto free ground nearby.` | data/skills/common/climb_down.tres |
| A1.7 | Command | description | `Give a summon of yours its moment: it moves and acts now, and then the turn is yours again. A summon not commanded stands on guard as your turn ends.` | data/skills/common/command.tres |
| A1.8 | Loot | description | `Go through a fallen enemy beside you, or under your feet: everything they carried goes in your bag, and whatever they wore into the party's stash. What you leave, you can still search for once the fight is won.` | data/skills/common/loot.tres |
| A1.9 | Move Cloud † | name | `Move Cloud` | data/skills/common/move_cloud.tres |
| A1.10 | Move Cloud † | description | `Send the cloud he holds up to six tiles.` | data/skills/common/move_cloud.tres |
| A1.11 | Move Double † | name | `Move Double` | data/skills/common/move_double.tres |
| A1.12 | Move Double † | description | `Send the double she made up to six tiles.` | data/skills/common/move_double.tres |
| A1.13 | Move Lights † | name | `Move Lights` | data/skills/common/move_lights.tres |
| A1.14 | Move Lights † | description | `Send the lights he set dancing up to six tiles.` | data/skills/common/move_lights.tres |
| A1.15 | Put On Disguise † | name | `Put On Disguise` | data/skills/common/put_on_disguise.tres |
| A1.16 | Put On Disguise † | description | `Only while hidden, and only with a disguise on him that would pass among those he fights. He walks in plain sight, taken for one of them, until he does something to them. A main action, or a secondary one.` | data/skills/common/put_on_disguise.tres |
| A1.17 | Rummage | description | `Take one thing out of your pouch and put it on your baldric, ready to use. Handling an item: a main action, or a secondary one for whoever uses items with it.` | data/skills/common/rummage.tres |
| A1.18 | Slip Past | description | `Move as though nobody were watching. Nothing can react to you for the rest of this turn.` | data/skills/common/slip_past.tres |
| A1.19 | Study | description | `Take the measure of an enemy: their health, attributes, movement, what they resist, what they are weak to, and everything they can do. Read it all on the character sheet, under C. What is learned lasts the battle.` | data/skills/common/study.tres |
| A1.20 | Use | description | `Use something on the battlefield beside you: ring the bell, pull the lever, cut the rope. What it does is the thing's own - hover it to read.` | data/skills/common/use.tres |

Yours:
- A1.1:
- A1.2:
- A1.3:
- A1.4:
- A1.5:
- A1.6:
- A1.7:
- A1.8:
- A1.9:
- A1.10:
- A1.11:
- A1.12:
- A1.13:
- A1.14:
- A1.15:
- A1.16:
- A1.17:
- A1.18:
- A1.19:
- A1.20:

### A2. Enfina (`data/skills/enfina`)

| # | Name | Text | Now | Where |
|---|---|---|---|---|
| A2.1 | Arrest † | name | `Arrest` | data/skills/enfina/arrest.tres |
| A2.2 | Arrest † | description | `A city guard's way of winning: somebody beside her whose nerve is more than half gone, her Physical against their Self. They give up, and can be questioned after.` | data/skills/enfina/arrest.tres |
| A2.3 | Battle Cry | description | `A roar and a sweep at everybody in front of her that drives them back a tile - off whoever stands behind her.` | data/skills/enfina/battle_cry.tres |
| A2.4 | Blazed Path | description | `The ground she walked while burning. Her side walks it for one movement a tile, never double, and gets +1 movement starting a turn on it; the other side catches fire stepping onto it.` | data/skills/enfina/blazed_path.tres |
| A2.5 | Breakthrough | description | `A charge in a straight line, as far as she can walk, weighing her Physical against each of the other side in the way. Whoever she beats is driven aside, takes the whole blow, and their guard is broken; somebody bigger, or with nowhere to go, stops her and takes the whole of it. Whoever holds against her stops her short and takes half. Burning, she smashes through what breaks on the way, and leaves the way alight a tile wider each side.` *(also wording doc 6.2: answer there)* | data/skills/enfina/breakthrough.tres |
| A2.6 | Cauterise † | name | `Cauterise` | data/skills/enfina/cauterise.tres |
| A2.7 | Cauterise † | description | `A secondary action, only while she burns: she closes it up. The Burn is over, she mends 4 and 6 more for each turn of it she had left, and any Poison or Corroded comes off.` | data/skills/enfina/cauterise.tres |
| A2.8 | Climb | description | `Climb up onto something Monstrous or bigger and fight it from on top. Up there nobody can reach you, every blow on it lands, with +25% Output Efficiency, and it carries you wherever it goes. It will try to throw you off, and that hurts whether it works or not. Climb Down to jump off.` | data/skills/enfina/climb.tres |
| A2.9 | Disarm | description | `A cut at the hand that holds the weapon: 50% Damage Mitigation against their next weapon attack.` | data/skills/enfina/disarm.tres |
| A2.10 | Flashover † | name | `Flashover` | data/skills/enfina/flashover.tres |
| A2.11 | Flashover † | description | `A secondary action, only while she burns: all of it at once, in a blast round her. x0.6, and x0.15 more for each turn of Burn she had left. The Burn is over.` | data/skills/enfina/flashover.tres |
| A2.12 | Grab | description | `A secondary action. Take hold of somebody beside you - your size or smaller, or one size bigger at most - and keep them there: they cannot move until they spend their main action breaking free. Your Physical against theirs: it never misses anyone weaker than you, and anyone as strong or stronger twists out of it. An ally is always taken hold of, goes along wherever you walk for nothing (unless stunned), and is set down as their own turn begins. Also a reaction: grab somebody as they leave your reach, and drag them back beside you.` | data/skills/enfina/grab.tres |
| A2.13 | Greatsword Attack | rank name | `Heavy Swing` | data/skills/enfina/greatsword_attack.tres (inside: SkillRank "Heavy Swing") |
| A2.14 | Greatsword Attack | rank name | `Titanfall` | data/skills/enfina/greatsword_attack.tres (inside: SkillRank "Titanfall") |
| A2.15 | Hurl | description | `Grab somebody beside you - your size or smaller, or one size bigger at most - and throw them. Throw them into somebody else and both are hurt. Further and harder the stronger you are.` | data/skills/enfina/hurl.tres |
| A2.16 | Intimidate † | name | `Intimidate` | data/skills/enfina/intimidate.tres |
| A2.17 | Intimidate † | description | `Use what the party knows about them to break their nerve: they are afraid, and nearer to running or giving up. Only works on somebody the party has something on - their faction known, one of their kind questioned, a clue about them. Her Physical against their Self.` | data/skills/enfina/intimidate.tres |
| A2.18 | Light Swing | description | `A lighter cut that steadies her: every hit mends a share of her own health, with +100% Output Efficiency the first time in a fight she strikes a foe at half their health or less.` | data/skills/enfina/light_swing.tres |
| A2.19 | Riposte † | name | `Riposte` | data/skills/enfina/riposte.tres |
| A2.20 | Riposte † | description | `A reaction, once a blow from beside her has landed on her: back at them. x0.8.` | data/skills/enfina/riposte.tres |
| A2.21 | Share the Fire † | name | `Share the Fire` | data/skills/enfina/share_the_fire.tres |
| A2.22 | Share the Fire † | description | `A secondary action. Trailblaze, on an ally within three tiles: for five of their turns they move two tiles further, and what the fire does lands on her.` | data/skills/enfina/share_the_fire.tres |
| A2.23 | Step In † | name | `Step In` | data/skills/enfina/step_in.tres |
| A2.24 | Step In † | description | `A reaction, when a single blow is about to land on an ally beside her: it lands on her instead.` | data/skills/enfina/step_in.tres |
| A2.25 | Stunning Blow | description | `A blow to the head: they lose their next turn. Once a short rest - twice from level 54, three times from 64.` | data/skills/enfina/stunning_blow.tres |

Yours:
- A2.1:
- A2.2:
- A2.3:
- A2.4:
- A2.5:
- A2.6:
- A2.7:
- A2.8:
- A2.9:
- A2.10:
- A2.11:
- A2.12:
- A2.13:
- A2.14:
- A2.15:
- A2.16:
- A2.17:
- A2.18:
- A2.19:
- A2.20:
- A2.21:
- A2.22:
- A2.23:
- A2.24:
- A2.25:

### A3. Enfina's paths (`data/skills/enfina/paths`)

| # | Name | Text | Now | Where |
|---|---|---|---|---|
| A3.1 | Chain Hook † | name | `Chain Hook` | data/skills/enfina/paths/juggernaut/chain_hook.tres |
| A3.2 | Chain Hook † | description | `A hooked chain thrown out to drag somebody to her.` | data/skills/enfina/paths/juggernaut/chain_hook.tres |
| A3.3 | Hamstring † | name | `Hamstring` | data/skills/enfina/paths/juggernaut/hamstring.tres |
| A3.4 | Hamstring † | description | `A cut low at the legs. They will not be going far for a while.` | data/skills/enfina/paths/juggernaut/hamstring.tres |
| A3.5 | Pin Down † | name | `Pin Down` | data/skills/enfina/paths/juggernaut/pin_down.tres |
| A3.6 | Pin Down † | description | `Pins them where they stand: they cannot walk at all on their next turn.` | data/skills/enfina/paths/juggernaut/pin_down.tres |
| A3.7 | Daunting Roar † | name | `Daunting Roar` | data/skills/enfina/paths/warden_of_cover/daunting_roar.tres |
| A3.8 | Daunting Roar † | description | `A roar that hits those in front of her and stops them coming any closer: x0.6, and Fear for a turn.` | data/skills/enfina/paths/warden_of_cover/daunting_roar.tres |
| A3.9 | Shield Bash † | name | `Shield Bash` | data/skills/enfina/paths/warden_of_cover/shield_bash.tres |
| A3.10 | Shield Bash † | description | `A blow with the flat of the blade that leaves them afraid to press on.` | data/skills/enfina/paths/warden_of_cover/shield_bash.tres |

Yours:
- A3.1:
- A3.2:
- A3.3:
- A3.4:
- A3.5:
- A3.6:
- A3.7:
- A3.8:
- A3.9:
- A3.10:

### A4. Cyrus (`data/skills/cyrus`)

| # | Name | Text | Now | Where |
|---|---|---|---|---|
| A4.1 | Burning Shot | rank name | `Strong Burn` | data/skills/cyrus/burning_shot.tres (inside: SkillRank "Strong Burn") |
| A4.2 | Catalyst | description | `Once a short rest: every lingering condition of his, on every enemy, goes off at once - all it had left, with +100% Output Efficiency - and then starts again, as long as it ever lasted.` | data/skills/cyrus/catalyst.tres |
| A4.3 | Deceive † | name | `Deceive` | data/skills/cyrus/deceive.tres |
| A4.4 | Deceive † | description | `Use what the party knows about them to convince them one of their own has sold them out: their next turn goes on the nearest of their own side. Only works on somebody the party has something on - their faction known, one of their kind questioned, a clue about them. His Self against their Intellect.` | data/skills/cyrus/deceive.tres |
| A4.5 | Gun | description | `Cyrus uses gun. A shot at a lamp, a torch or any other light in reach puts it out, quietly. Out of a fight, a shot at a guard who carries a light puts his light out from afar, silently, and he goes off to light it again at the nearest lamp.` | data/skills/cyrus/gun.tres |
| A4.6 | Shadow Step † | name | `Shadow Step` | data/skills/cyrus/shadow_step.tres |
| A4.7 | Shadow Step † | description | `A secondary action. From one tile in a Dim or Dark Area to another within four, with a clear line between them. Nobody can react to it, and nobody sees him go.` | data/skills/cyrus/shadow_step.tres |
| A4.8 | Steal | description | `Lift everything an enemy has to hand - their potions, bombs and bottles - and keep it. Whatever fits in your first four slots can be used straight away; the rest goes in your bag.` | data/skills/cyrus/steal.tres |
| A4.9 | Stealth | description | `Slip out of sight. Only possible while no enemy can see you, and it lasts until one of them can again - at which point whoever spotted you stops where they stand.` | data/skills/cyrus/stealth.tres |
| A4.10 | Venom Fan | description | `A fan of poisoned darts across everybody in front of him: poisoned for three turns.` | data/skills/cyrus/venom_fan.tres |

Yours:
- A4.1:
- A4.2:
- A4.3:
- A4.4:
- A4.5:
- A4.6:
- A4.7:
- A4.8:
- A4.9:
- A4.10:

### A5. Cyrus's paths (`data/skills/cyrus/paths`)

| # | Name | Text | Now | Where |
|---|---|---|---|---|
| A5.1 | Combined Load | description | `Two loads at once: pick two of your ammunition, and fire them as one shot.` | data/skills/cyrus/paths/saboteur/combined_load.tres |
| A5.2 | Corrosive Round | rank name | `Deep Corrosion` | data/skills/cyrus/paths/saboteur/corrosive_round.tres (inside: SkillRank "Deep Corrosion") |
| A5.3 | Corrosive Round | description | `A round that eats at whatever it hits: it burns on for five turns, and -10% Defense while it does.` | data/skills/cyrus/paths/saboteur/corrosive_round.tres |
| A5.4 | Frost Round † | name | `Frost Round` | data/skills/cyrus/paths/saboteur/frost_round.tres |
| A5.5 | Frost Round † | description | `A round packed with rime. It bites, and the cold slows whoever it hits.` | data/skills/cyrus/paths/saboteur/frost_round.tres |
| A5.6 | Minefield † | name | `Minefield` | data/skills/cyrus/paths/trapper/minefield.tres |
| A5.7 | Minefield † | description | `Once a short rest: a Tripwire on every free tile within two of where it is thrown, on top of whatever traps are already set.` | data/skills/cyrus/paths/trapper/minefield.tres |
| A5.8 | Snare † | name | `Snare` | data/skills/cyrus/paths/trapper/snare.tres |
| A5.9 | Snare † | description | `A hidden snare on bare ground within three tiles: the first of the other side to step on it is caught fast, and cannot walk on, for a turn. One set at a time - setting another takes the first one's place.` | data/skills/cyrus/paths/trapper/snare.tres |
| A5.10 | Tripwire † | name | `Tripwire` | data/skills/cyrus/paths/trapper/tripwire.tres |
| A5.11 | Tripwire † | description | `As Snare, and it bursts as it is sprung: x1.2 to everybody of the other side within a tile of it.` | data/skills/cyrus/paths/trapper/tripwire.tres |

Yours:
- A5.1:
- A5.2:
- A5.3:
- A5.4:
- A5.5:
- A5.6:
- A5.7:
- A5.8:
- A5.9:
- A5.10:
- A5.11:

### A6. Alithia (`data/skills/alithia`)

| # | Name | Text | Now | Where |
|---|---|---|---|---|
| A6.1 | Calling Out † | name | `Calling Out` | data/skills/alithia/calling_out.tres |
| A6.2 | Calling Out † | description | `A secondary action. She names somebody she can see, hidden or lost in the dark as they may be: her whole side can see them and aim at them until her next turn. Her eyes become everybody's.` | data/skills/alithia/calling_out.tres |
| A6.3 | Intuition | description | `Read what an enemy means to do with their next turn: where they will stand, what they will use, and where it will land - all marked on the map. They are held to it, so step out of the marked tiles and the blow finds nothing.` | data/skills/alithia/intuition.tres |
| A6.4 | Persuade † | name | `Persuade` | data/skills/alithia/persuade.tres |
| A6.5 | Persuade † | description | `Use what the party knows about them to talk them into standing down: they lose their next turn, unless somebody hurts them first. Only works on somebody the party has something on - their faction known, one of their kind questioned, a clue about them. Her Mindfulness against their Self.` | data/skills/alithia/persuade.tres |
| A6.6 | Votive Flame † | name | `Votive Flame` | data/skills/alithia/votive_flame.tres |
| A6.7 | Votive Flame † | description | `Shoot them with the offering of the idol. Whoever it hits is seen, and for 8 of their turns cannot hide or go invisible, unless it is dispelled.` | data/skills/alithia/votive_flame.tres |

Yours:
- A6.1:
- A6.2:
- A6.3:
- A6.4:
- A6.5:
- A6.6:
- A6.7:

### A7. Alithia's spells (`data/skills/alithia/spells`)

| # | Name | Text | Now | Where |
|---|---|---|---|---|
| A7.1 | Arcane Eye † | name | `Arcane Eye` | data/skills/alithia/spells/arcane_eye.tres |
| A7.2 | Arcane Eye † | description | `Only out of a fight. An eye that she steers and sees through as she would a familiar. It flies, and nothing can see, smell or sense it, a magic sensor included. It touches nothing, and goes to her shoulder when she sends it.` | data/skills/alithia/spells/arcane_eye.tres |
| A7.3 | Beckoning Light | description | `Aimed at one enemy, then at open ground in her reach, where a small light appears. If they lose to her Mindfulness, as their next turn starts they walk towards the light as far as they can, and arrive off their guard: no reactions until their next turn. On a map, through the Gates of Iris, a light leads a guard away from her for 20 seconds, his eyes on nothing else.` | data/skills/alithia/spells/beckoning_light.tres |
| A7.4 | Bewilder † | name | `Bewilder` | data/skills/alithia/spells/bewilder.tres |
| A7.5 | Bewilder † | description | `Twists what the target sees until friend and foe are one. Confused, they go for whoever is nearest.` | data/skills/alithia/spells/bewilder.tres |
| A7.6 | Calm † | name | `Calm` | data/skills/alithia/spells/calm.tres |
| A7.7 | Calm † | description | `An area: fear and confusion come off her side, and cannot come back while she holds the tether. Whatever the other side there has worked itself up with comes off them.` | data/skills/alithia/spells/calm.tres |
| A7.8 | Clear Sight † | name | `Clear Sight` | data/skills/alithia/spells/clear_sight.tres |
| A7.9 | Clear Sight † | description | `Her eyes are opened. For ten of her turns she sees in the dark, and sees whoever is invisible or hidden.` | data/skills/alithia/spells/clear_sight.tres |
| A7.10 | Communion | description | `The idol's mercy on everyone near where it lands: every ally there is healed.` | data/skills/alithia/spells/communion.tres |
| A7.11 | Compel † | name | `Compel` | data/skills/alithia/spells/compel.tres |
| A7.12 | Compel † | description | `One word, and they obey it. Whoever loses to her Mindfulness spends their next turn coming to her or going from her with all they can walk, falling prone or doing nothing, as she chooses - and then it is over.` | data/skills/alithia/spells/compel.tres |
| A7.13 | Composure † | name | `Composure` | data/skills/alithia/spells/composure.tres |
| A7.14 | Composure † | description | `Nothing touches her. For four of her turns she takes half from anything, and what gets through frays no tether of hers.` | data/skills/alithia/spells/composure.tres |
| A7.15 | Daylight † | name | `Daylight` | data/skills/alithia/spells/daylight.tres |
| A7.16 | Daylight † | description | `Daylight on the ground she points at: a Bright Area, where no darkness holds, Light Void included. Aimed at somebody of her side, it goes on their weapon and goes where they go. It lasts as long as she holds the tether.` | data/skills/alithia/spells/daylight.tres |
| A7.17 | Detect Magic | description | `On a map: for five minutes every ward, magic sensor and magical trap shows, wherever it is. In a fight: the other side's unseen ground and unseen traps show, for ten of her turns.` | data/skills/alithia/spells/detect_magic.tres |
| A7.18 | Divine Verdict † | name | `Divine Verdict` | data/skills/alithia/spells/divine_verdict.tres |
| A7.19 | Divine Verdict † | description | `Judgment from on high on everything near where it lands: 50% of their Defense counts for nothing.` | data/skills/alithia/spells/divine_verdict.tres |
| A7.20 | Dread Visage | description | `A face only the target sees, and cannot stop seeing.` | data/skills/alithia/spells/dread_visage.tres |
| A7.21 | Ecstasy † | name | `Ecstasy` | data/skills/alithia/spells/ecstasy.tres |
| A7.22 | Ecstasy † | description | `It takes them all at once and their legs go. Whoever loses to her Mindfulness is down and helpless for as long as she holds the tether - and still down when she lets go.` | data/skills/alithia/spells/ecstasy.tres |
| A7.23 | Elemental Ward † | name | `Elemental Ward` | data/skills/alithia/spells/elemental_ward.tres |
| A7.24 | Elemental Ward † | description | `An ally of hers, and one base element she chooses as it lands: 50% Damage Mitigation against it, for as long as she holds the tether.` | data/skills/alithia/spells/elemental_ward.tres |
| A7.25 | Find Familiar † | name | `Find Familiar` | data/skills/alithia/spells/find_familiar.tres |
| A7.26 | Find Familiar † | description | `Outside a fight: a spirit takes the shape of whatever animal belongs where she is - a rat in the sewers, a cat in the streets, a raven out of doors - and she sees through its eyes and steers it while the party waits. It slips through gaps nobody else fits through, and a guard makes it out only close up; but it is magic, and a magic sensor knows it for what it is.` | data/skills/alithia/spells/find_familiar.tres |
| A7.27 | Frozen River | description | `A whole river of it, freezing as it comes down on them.` | data/skills/alithia/spells/frozen_river.tres |
| A7.28 | Glacial Tide † | name | `Glacial Tide` | data/skills/alithia/spells/glacial_tide.tres |
| A7.29 | Glacial Tide † | description | `A wave of freezing water over everything near where it lands: frozen for two turns.` | data/skills/alithia/spells/glacial_tide.tres |
| A7.30 | Grace † | name | `Grace` | data/skills/alithia/spells/grace.tres |
| A7.31 | Grace † | description | `Every ally near where it lands, back to full health.` | data/skills/alithia/spells/grace.tres |
| A7.32 | Holy Splash | description | `A splash of the idol's light over a small area.` | data/skills/alithia/spells/holy_splash.tres |
| A7.33 | Judgment | description | `The idol's verdict on one enemy: 50% of their Defense counts for nothing.` | data/skills/alithia/spells/judgment.tres |
| A7.34 | Mesmerise † | name | `Mesmerise` | data/skills/alithia/spells/mesmerise.tres |
| A7.35 | Mesmerise † | description | `A slow turning of light in the air. Every enemy there who loses to her Mindfulness stands and stares, for as long as she holds the tether.` | data/skills/alithia/spells/mesmerise.tres |
| A7.36 | Piercing Light † | name | `Piercing Light` | data/skills/alithia/spells/piercing_light.tres |
| A7.37 | Piercing Light † | description | `A spear of light that finds the gaps in armour: 25% of their Defense counts for nothing.` | data/skills/alithia/spells/piercing_light.tres |
| A7.38 | Purification † | name | `Purification` | data/skills/alithia/spells/purification.tres |
| A7.39 | Purification † | description | `Mends an ally and lifts every harmful condition from them.` | data/skills/alithia/spells/purification.tres |
| A7.40 | Restoration † | name | `Restoration` | data/skills/alithia/spells/restoration.tres |
| A7.41 | Restoration † | description | `Half of an ally's health back, and more besides.` | data/skills/alithia/spells/restoration.tres |
| A7.42 | Restorative Aura † | name | `Restorative Aura` | data/skills/alithia/spells/restorative_aura.tres |
| A7.43 | Restorative Aura † | description | `A warmth that goes where she goes. Any ally who starts their turn within it mends a little, for as long as she holds the tether.` | data/skills/alithia/spells/restorative_aura.tres |
| A7.44 | Resuscitate † | name | `Resuscitate` | data/skills/alithia/spells/resuscitate.tres |
| A7.45 | Resuscitate † | description | `Bring a fallen ally back into the fight with half their health. It costs them: everything about them but how far they can walk is a tenth less afterwards - until a long rest, and a tenth less again each time.` | data/skills/alithia/spells/resuscitate.tres |
| A7.46 | Revelation † | name | `Revelation` | data/skills/alithia/spells/revelation.tres |
| A7.47 | Revelation † | description | `The truth unhidden, burning through everything near where it lands: 75% of their Defense counts for nothing.` | data/skills/alithia/spells/revelation.tres |
| A7.48 | River Flow | description | `Control water to freeze whoever is there, and leave it running for three of her turns: anybody a melee blow lands on in it is carried to its edge, and any shove goes that much further.` | data/skills/alithia/spells/river_flow.tres |
| A7.49 | Shared Burden † | name | `Shared Burden` | data/skills/alithia/spells/shared_burden.tres |
| A7.50 | Shared Burden † | description | `She takes 50% of what would hurt an ally, for as long as she holds the tether. That frays neither her tether nor theirs.` | data/skills/alithia/spells/shared_burden.tres |
| A7.51 | Silence † | name | `Silence` | data/skills/alithia/spells/silence.tres |
| A7.52 | Silence † | description | `A stillness on the ground that swallows every word of power. Nobody standing in it can cast a spell, her side included, for as long as she holds the tether.` | data/skills/alithia/spells/silence.tres |
| A7.53 | Sleep † | name | `Sleep` | data/skills/alithia/spells/sleep.tres |
| A7.54 | Sleep † | description | `An area falls asleep where it stands, those with the least Mindfulness first, until theirs adds up to twice hers. Any hurt wakes them, and so does losing the tether.` | data/skills/alithia/spells/sleep.tres |
| A7.55 | Steady Heart † | name | `Steady Heart` | data/skills/alithia/spells/steady_heart.tres |
| A7.56 | Steady Heart † | description | `A hand on the shoulder and the fear goes out of them. For four of their turns nothing can frighten them.` | data/skills/alithia/spells/steady_heart.tres |
| A7.57 | Suggestion | description | `Only out of a fight. A word put into a guard's head from afar: for five minutes he walks off to the far end of the place on some errand he cannot quite remember being given, his mind on it.` | data/skills/alithia/spells/suggestion.tres |
| A7.58 | Terror † | name | `Terror` | data/skills/alithia/spells/terror.tres |
| A7.59 | Terror † | description | `Something behind her eyes shows itself, and every enemy in a long cone who loses to her Mindfulness takes fright. As each of their turns starts they run from her as far as they can, then do what they can from there, for as long as she holds the tether.` | data/skills/alithia/spells/terror.tres |

Yours:
- A7.1:
- A7.2:
- A7.3:
- A7.4:
- A7.5:
- A7.6:
- A7.7:
- A7.8:
- A7.9:
- A7.10:
- A7.11:
- A7.12:
- A7.13:
- A7.14:
- A7.15:
- A7.16:
- A7.17:
- A7.18:
- A7.19:
- A7.20:
- A7.21:
- A7.22:
- A7.23:
- A7.24:
- A7.25:
- A7.26:
- A7.27:
- A7.28:
- A7.29:
- A7.30:
- A7.31:
- A7.32:
- A7.33:
- A7.34:
- A7.35:
- A7.36:
- A7.37:
- A7.38:
- A7.39:
- A7.40:
- A7.41:
- A7.42:
- A7.43:
- A7.44:
- A7.45:
- A7.46:
- A7.47:
- A7.48:
- A7.49:
- A7.50:
- A7.51:
- A7.52:
- A7.53:
- A7.54:
- A7.55:
- A7.56:
- A7.57:
- A7.58:
- A7.59:

### A8. Alithia's paths (`data/skills/alithia/paths`)

| # | Name | Text | Now | Where |
|---|---|---|---|---|
| A8.1 | Censure † | name | `Censure` | data/skills/alithia/paths/battle_chaplain/censure.tres |
| A8.2 | Censure † | description | `A wide sweep of judgement, spreading from her hands.` | data/skills/alithia/paths/battle_chaplain/censure.tres |
| A8.3 | Holy Spear † | name | `Holy Spear` | data/skills/alithia/paths/battle_chaplain/holy_spear.tres |
| A8.4 | Holy Spear † | description | `A spear of Idol light thrown straight through a line of them.` | data/skills/alithia/paths/battle_chaplain/holy_spear.tres |
| A8.5 | Judgement Hammer † | name | `Judgement Hammer` | data/skills/alithia/paths/battle_chaplain/judgement_hammer.tres |
| A8.6 | Judgement Hammer † | description | `A hammer of light brought down on a crowd, throwing them back.` | data/skills/alithia/paths/battle_chaplain/judgement_hammer.tres |
| A8.7 | Fallen Friend † | name | `Fallen Friend` | data/skills/alithia/paths/illusory_shepherd/fallen_friend.tres |
| A8.8 | Fallen Friend † | description | `A reaction, when an enemy's blow would fell an ally in reach: it never lands. They go down and look dead to the other side, and nobody aims at them, for as long as she holds the tether and they do nothing. A step or a move gives it away, though a first blow from there comes from hiding, with nobody able to react to it.` | data/skills/alithia/paths/illusory_shepherd/fallen_friend.tres |
| A8.9 | False Ground † | name | `False Ground` | data/skills/alithia/paths/illusory_shepherd/false_ground.tres |
| A8.10 | False Ground † | description | `The ground where she points looks deadly to the other side, and they will not step on it. Whoever stands there already walks off it. It does nothing at all. Her side walks on it freely, and whoever of the other side sees that happen sees through it and ignores it from then on, as does anybody with more than instinct to go on, wherever they are. If one of them ends up on it some other way, shoved or thrown, they all see it for what it is and it is gone. It lasts as long as she holds the tether.` | data/skills/alithia/paths/illusory_shepherd/false_ground.tres |
| A8.11 | Four Reflections † | name | `Four Reflections` | data/skills/alithia/paths/illusory_shepherd/four_reflections.tres |
| A8.12 | Four Reflections † | description | `Four of her, on the one tile. A blow at her alone strikes one of them instead and it shatters; an area finds her all the same. It ends with the last of them.` | data/skills/alithia/paths/illusory_shepherd/four_reflections.tres |
| A8.13 | Illusory Cover | description | `Cover that is not there, on a bare tile within six, for three of her turns. The other side takes it for a real barricade - it blocks their sight, whoever stands beside it is in cover to them, and they plan around it - but shots and blasts go straight through it, and they never learn it.` | data/skills/alithia/paths/illusory_shepherd/illusory_cover.tres |
| A8.14 | Mass Mirage | description | `A mirage on the ground, three tiles round where she puts it within six, until her next turn: her side standing in it has 25% Damage Mitigation, and one attack in four at them misses outright.` | data/skills/alithia/paths/illusory_shepherd/mass_mirage.tres |
| A8.15 | Mislead † | name | `Mislead` | data/skills/alithia/paths/illusory_shepherd/mislead.tres |
| A8.16 | Mislead † | description | `She fades from sight and a double of her stands where she points, for the other side to go after, and she can send it about with a secondary action. The invisibility ends when she does something to an enemy. The double stays until it is hit or dispelled. On a map: unseen for two minutes, with a double going on ahead for the guards to look at.` | data/skills/alithia/paths/illusory_shepherd/mislead.tres |
| A8.17 | Phantom Body | description | `An image laid over an ally within six: the next attack that would hit them strikes it instead, and misses. It lasts three of their turns, or one blow.` | data/skills/alithia/paths/illusory_shepherd/phantom_body.tres |
| A8.18 | Phantom Company † | name | `Phantom Company` | data/skills/alithia/paths/illusory_shepherd/phantom_company.tres |
| A8.19 | Phantom Company † | description | `Three soldiers who are not there, around where she points. The other side takes them for real, goes for them, and any of them who can see them loses a little of their nerve. One hit shatters each, and they last as long as she holds the tether.` | data/skills/alithia/paths/illusory_shepherd/phantom_company.tres |
| A8.20 | Phantom Killer † | name | `Phantom Killer` | data/skills/alithia/paths/illusory_shepherd/phantom_killer.tres |
| A8.21 | Phantom Killer † | description | `An enemy who loses to her Mindfulness believes something is killing them: a psychic wound each turn. As each turn starts they weigh it again, doubting it a little more every time, and once their Mindfulness beats hers they stop believing. It lasts no longer than she holds the tether.` | data/skills/alithia/paths/illusory_shepherd/phantom_killer.tres |
| A8.22 | Phantom Noise † | name | `Phantom Noise` | data/skills/alithia/paths/illusory_shepherd/phantom_noise.tres |
| A8.23 | Phantom Noise † | description | `A sound out of nowhere, where she points. In a fight, every enemy there who loses to her Mindfulness turns aside as their next turn starts and walks towards it as far as they can, then carries on. On a map, every guard within ten tiles of it goes to look.` | data/skills/alithia/paths/illusory_shepherd/phantom_noise.tres |
| A8.24 | Phantom Wall † | name | `Phantom Wall` | data/skills/alithia/paths/illusory_shepherd/phantom_wall.tres |
| A8.25 | Phantom Wall † | description | `A wall up to six tiles long, from where she points first to where she points next, straight or diagonal, that only the other side believes in: they cannot see past it or walk through it. Her side shoots and walks straight through it, though nobody can stop on it. Whoever of the other side sees that happen sees through the wall and ignores it from then on, and so does anybody with more than instinct to go on, wherever they are. It lasts as long as she holds the tether.` | data/skills/alithia/paths/illusory_shepherd/phantom_wall.tres |
| A8.26 | Reality's Reflection † | name | `Reality's Reflection` | data/skills/alithia/paths/illusory_shepherd/realitys_reflection.tres |
| A8.27 | Reality's Reflection † | description | `A reflection of the world on the ground, three tiles round where she puts it within eight, for two of her turns - and the other side never knows it is there. Her side standing in it is invisible, and an image of each of them caught as she casts it stands beside them for the other side to go for. Acting against an enemy gives one away until their next turn.` | data/skills/alithia/paths/illusory_shepherd/realitys_reflection.tres |
| A8.28 | Sanctuary of Light | description | `A sanctuary on the ground, two tiles round where she puts it within six, for two of her turns: her side standing in it has 15% Damage Mitigation, and one attack in four at them strikes a copy and misses.` | data/skills/alithia/paths/illusory_shepherd/sanctuary_of_light.tres |
| A8.29 | Seeming † | name | `Seeming` | data/skills/alithia/paths/illusory_shepherd/seeming.tres |
| A8.30 | Seeming † | description | `An ally looks like one of the enemy. In a fight nobody notices them, wherever they walk, until they do anything at all. On a map the whole party looks like the guards there for five minutes, and passes as any disguise does.` | data/skills/alithia/paths/illusory_shepherd/seeming.tres |
| A8.31 | Weird | description | `Everybody's worst fear, at once. Every enemy in a wide area who loses to her Mindfulness runs from her as each of their turns starts, and takes psychic damage as it does, for as long as she holds the tether.` | data/skills/alithia/paths/illusory_shepherd/weird.tres |
| A8.32 | Accusation † | name | `Accusation` | data/skills/alithia/paths/inquisitor/accusation.tres |
| A8.33 | Accusation † | description | `Spoken at somebody whose next turn she has read: x1.5, and until their next turn everybody has +15% Output Efficiency against them.` | data/skills/alithia/paths/inquisitor/accusation.tres |
| A8.34 | Recant † | name | `Recant` | data/skills/alithia/paths/inquisitor/recant.tres |
| A8.35 | Recant † | description | `Once a short rest, as a secondary action, on somebody whose next turn she has read: it does not happen. They lose it.` | data/skills/alithia/paths/inquisitor/recant.tres |

Yours:
- A8.1:
- A8.2:
- A8.3:
- A8.4:
- A8.5:
- A8.6:
- A8.7:
- A8.8:
- A8.9:
- A8.10:
- A8.11:
- A8.12:
- A8.13:
- A8.14:
- A8.15:
- A8.16:
- A8.17:
- A8.18:
- A8.19:
- A8.20:
- A8.21:
- A8.22:
- A8.23:
- A8.24:
- A8.25:
- A8.26:
- A8.27:
- A8.28:
- A8.29:
- A8.30:
- A8.31:
- A8.32:
- A8.33:
- A8.34:
- A8.35:

### A9. Prometheus (`data/skills/prometheus`)

| # | Name | Text | Now | Where |
|---|---|---|---|---|
| A9.1 | Caucasus Shard † | name | `Caucasus Shard` | data/skills/prometheus/caucasus_shard.tres |
| A9.2 | Caucasus Shard † | description | `Throw a rock at an enemy target.` | data/skills/prometheus/caucasus_shard.tres |
| A9.3 | Hack | description | `Reach into the spell a foe is winding up - one that can be hacked - and pick it apart before it lands. A minigame: win it and the spell comes to nothing - and a boss reels; lose it and the spell may go off early.` | data/skills/prometheus/hack.tres |
| A9.4 | Zephyr Dart † | name | `Zephyr Dart` | data/skills/prometheus/zephyr_dart.tres |
| A9.5 | Zephyr Dart † | description | `Throw a wind dart onto an enemy.` | data/skills/prometheus/zephyr_dart.tres |

Yours:
- A9.1:
- A9.2:
- A9.3:
- A9.4:
- A9.5:

### A10. Prometheus's spells (`data/skills/prometheus/spells`)

| # | Name | Text | Now | Where |
|---|---|---|---|---|
| A10.1 | Blight † | name | `Blight` | data/skills/prometheus/spells/blight.tres |
| A10.2 | Blight † | description | `An area where everything standing rots, for as long as he holds the tether: -10% Defense, and whatever mends it mends 50% less.` | data/skills/prometheus/spells/blight.tres |
| A10.3 | Burner † | description | `Set the ground and everybody on it alight. For three of his turns the fire stays: whoever steps in it or starts their turn in it is hurt and burned, and again for every tile they walk through it.` | data/skills/prometheus/spells/burner.tres |
| A10.4 | Cling † | name | `Cling` | data/skills/prometheus/spells/cling.tres |
| A10.5 | Cling † | description | `An ally climbs as Cyrus does: walls, pillars and the floor above, for five of their turns.` | data/skills/prometheus/spells/cling.tres |
| A10.6 | Company Unseen † | name | `Company Unseen` | data/skills/prometheus/spells/company_unseen.tres |
| A10.7 | Company Unseen † | description | `Only out of a fight. Everybody but Cyrus is invisible and walks in his footsteps; only magic and noses find them, and the guards' eyes reach less far while it lasts. Whoever does not play Cyrus has the familiar.` | data/skills/prometheus/spells/company_unseen.tres |
| A10.8 | Crystalise † | description | `Cover the ground and every enemy on it in hindering stones. For three of his turns each step across them costs twice.` | data/skills/prometheus/spells/crystalise.tres |
| A10.9 | Dancing Lights † | name | `Dancing Lights` | data/skills/prometheus/spells/dancing_lights.tres |
| A10.10 | Dancing Lights † | description | `Three small lights dance over where he points, each lighting a little of the ground. With a secondary action he can send them up to six tiles. They last ten of his turns, and need no tether. Light Void wins over them.` | data/skills/prometheus/spells/dancing_lights.tres |
| A10.11 | Dispel Magic | description | `Undo magic: everything spells did to the one it lands on - theirs or the other side's, blessing or curse - or a spell's zone, aimed at its ground. Cast through Pandora's gate it reaches what came through Pandora's or a shallower one; cast through a deeper gate, deeper. Something a spell called up or made is undone with it.` | data/skills/prometheus/spells/dispel_magic.tres |
| A10.12 | False Life † | name | `False Life` | data/skills/prometheus/spells/false_life.tres |
| A10.13 | False Life † | description | `Health on top of his own, 10 and a fifth of his Intellect, taken first, gone by the end of the fight.` | data/skills/prometheus/spells/false_life.tres |
| A10.14 | Flare † | name | `Flare` | data/skills/prometheus/spells/flare.tres |
| A10.15 | Flare † | description | `Shot up over where he points: a big Bright Area for two of his turns, and every enemy there who is invisible or hidden is seen. Light Void wins over it. On a map it goes up ahead of him, and every guard hears it.` | data/skills/prometheus/spells/flare.tres |
| A10.16 | Gnostic Tempest † | name | `Gnostic Tempest` | data/skills/prometheus/spells/gnostic_tempest.tres |
| A10.17 | Gnostic Tempest † | description | `A tempest of knowing over everything near where it lands.` | data/skills/prometheus/spells/gnostic_tempest.tres |
| A10.18 | Grease † | name | `Grease` | data/skills/prometheus/spells/grease.tres |
| A10.19 | Grease † | description | `Ground that knocks down whoever walks it, Physical against his Intellect, for three of his turns; and it goes up with the first fire that touches it.` | data/skills/prometheus/spells/grease.tres |
| A10.20 | Great Snare † | name | `Great Snare` | data/skills/prometheus/spells/great_snare.tres |
| A10.21 | Great Snare † | description | `Only out of a fight. A great magical trap wherever he aims it, within six tiles. The first guard onto it, or standing there, sets it off: a fight starts, and before anybody's turn it hits everybody within three tiles of it for x1.2, and holds the one who stepped on it fast. Not a sound as it is laid; everybody hears it go.` | data/skills/prometheus/spells/great_snare.tres |
| A10.22 | Growth † | name | `Growth` | data/skills/prometheus/spells/growth.tres |
| A10.23 | Growth † | description | `Swell an ally to a size bigger for three turns - a Human to a Large, covering four tiles and reaching from every edge of them; too big to be lifted by what could lift them before, and seeing over the bodies of the smaller. They need the room to grow into.` | data/skills/prometheus/spells/growth.tres |
| A10.24 | Hermes Step † | description | `Pick an ally, then pick where they should be. They are simply there. Click them first, then the tile.` | data/skills/prometheus/spells/hermes_step.tres |
| A10.25 | Illusory Dragon † | name | `Illusory Dragon` | data/skills/prometheus/spells/illusory_dragon.tres |
| A10.26 | Illusory Dragon † | description | `Shadow drawn out of the Ogdoad and given a dragon's shape, anywhere in reach. It stands where it stands like a living thing, but every blow misses it and nothing harms it; the other side near it is gripped by fear. Commanded, it flies and breathes a cone of whatever it is told to - fire, frost, lightning, poison, acid or dread - as strong as your own mind. It lasts as long as its tether to you holds.` | data/skills/prometheus/spells/illusory_dragon.tres |
| A10.27 | InstaHack | description | `Tear a spell apart the instant a foe in reach casts it - no minigame, no second chance for them. It comes to nothing, though the gate it would have come through is theirs still. Only ever a reaction, through the Gates of Pandora.` | data/skills/prometheus/spells/instahack.tres |
| A10.28 | Invisibility | description | `Turn yourself or an ally invisible - even while the enemy is watching. It lasts until they do anything to an enemy. On a stealth map it hides whoever you choose for ten minutes, through the Gates of Iris, at one casting each.` | data/skills/prometheus/spells/invisibility.tres |
| A10.29 | Ire of Sophia † | name | `Ire of Sophia` | data/skills/prometheus/spells/ire_of_sophia.tres |
| A10.30 | Ire of Sophia † | description | `Wisdom's anger as a burst of lightning around where it lands.` | data/skills/prometheus/spells/ire_of_sophia.tres |
| A10.31 | Kindled Hound † | name | `Kindled Hound` | data/skills/prometheus/spells/kindled_hound.tres |
| A10.32 | Kindled Hound † | description | `A hound of embers, called up on a tile in reach to fight for you. Commanded, it runs and bites with fire; otherwise it stands on guard. It lasts as long as its tether to you holds.` | data/skills/prometheus/spells/kindled_hound.tres |
| A10.33 | Light Void | description | `The light goes out of the ground he points at. Anybody in the dark is invisible to whoever cannot see in it, for as long as he holds the tether. No light shines in it, but a spell that says it can.` | data/skills/prometheus/spells/light_void.tres |
| A10.34 | Mist Step † | name | `Mist Step` | data/skills/prometheus/spells/mist_step.tres |
| A10.35 | Mist Step † | description | `Gone in a breath of silver mist, and there again on any free tile within six - walls, cover and all between are nothing to it. A secondary action, so the main one is still yours.` | data/skills/prometheus/spells/mist_step.tres |
| A10.36 | Ravenous Dark † | name | `Ravenous Dark` | data/skills/prometheus/spells/ravenous_dark.tres |
| A10.37 | Ravenous Dark † | description | `A dark that feeds. It bites as it comes down and at the start of each of the enemies' turns inside it; every step in it costs twice, and anybody in it is invisible to whoever cannot see in the dark.` | data/skills/prometheus/spells/ravenous_dark.tres |
| A10.38 | Shrink † | name | `Shrink` | data/skills/prometheus/spells/shrink.tres |
| A10.39 | Shrink † | description | `A size smaller, for as long as he holds the tether: a foe loses reach and grip, and an ally is less to hit. On a map, whoever leads fits through grates and small gaps.` | data/skills/prometheus/spells/shrink.tres |
| A10.40 | Stolen Sun † | name | `Stolen Sun` | data/skills/prometheus/spells/stolen_sun.tres |
| A10.41 | Stolen Sun † | description | `The fire he stole from the gods, let go at once: a sun on the battlefield.` | data/skills/prometheus/spells/stolen_sun.tres |
| A10.42 | Tartarus Flame † | name | `Tartarus Flame` | data/skills/prometheus/spells/tartarus_flame.tres |
| A10.43 | Tartarus Flame † | description | `Fire from the deepest pit, poured on one enemy.` | data/skills/prometheus/spells/tartarus_flame.tres |
| A10.44 | Transposition † | name | `Transposition` | data/skills/prometheus/spells/transposition.tres |
| A10.45 | Transposition † | description | `Two people he can reach change places, the same size as each other: a foe into his own fire, or an ally out of danger. Whoever is of the other side has their Self against his Intellect.` | data/skills/prometheus/spells/transposition.tres |
| A10.46 | Wall of Stone † | name | `Wall of Stone` | data/skills/prometheus/spells/wall_of_stone.tres |
| A10.47 | Wall of Stone † | description | `A wall up to six tiles long, from where he points first to where he points next, straight or diagonal, and this one is really there: it stops both sides and can be broken. It stands for as long as he holds the tether.` | data/skills/prometheus/spells/wall_of_stone.tres |
| A10.48 | Wildfire | description | `A fire that runs through all of them, and keeps burning.` | data/skills/prometheus/spells/wildfire.tres |
| A10.49 | Wind Shot † | description | `Conjure wind on your fingertips before leading it to the target.` | data/skills/prometheus/spells/wind_shot.tres |
| A10.50 | Wind Swoon † | description | `Swoon them with the wind, and leave it raging for three of his turns: anybody who starts or ends a turn in it is thrown out.` | data/skills/prometheus/spells/wind_swoon.tres |
| A10.51 | Withering Touch † | name | `Withering Touch` | data/skills/prometheus/spells/withering_touch.tres |
| A10.52 | Withering Touch † | description | `A weak blow, x0.6 psychic, at somebody beside him: until their next turn nothing can mend them.` | data/skills/prometheus/spells/withering_touch.tres |

Yours:
- A10.1:
- A10.2:
- A10.3:
- A10.4:
- A10.5:
- A10.6:
- A10.7:
- A10.8:
- A10.9:
- A10.10:
- A10.11:
- A10.12:
- A10.13:
- A10.14:
- A10.15:
- A10.16:
- A10.17:
- A10.18:
- A10.19:
- A10.20:
- A10.21:
- A10.22:
- A10.23:
- A10.24:
- A10.25:
- A10.26:
- A10.27:
- A10.28:
- A10.29:
- A10.30:
- A10.31:
- A10.32:
- A10.33:
- A10.34:
- A10.35:
- A10.36:
- A10.37:
- A10.38:
- A10.39:
- A10.40:
- A10.41:
- A10.42:
- A10.43:
- A10.44:
- A10.45:
- A10.46:
- A10.47:
- A10.48:
- A10.49:
- A10.50:
- A10.51:
- A10.52:

### A11. Prometheus's paths (`data/skills/prometheus/paths`)

| # | Name | Text | Now | Where |
|---|---|---|---|---|
| A11.1 | Storm Cloud † | name | `Storm Cloud` | data/skills/prometheus/paths/elemental_conductor/storm_cloud.tres |
| A11.2 | Storm Cloud † | description | `A small black cloud, a tile across, over where he points. Lightning falls round it on every enemy as it forms, and on any who start their turn beneath it; with a secondary action he can send it up to six tiles.` | data/skills/prometheus/paths/elemental_conductor/storm_cloud.tres |
| A11.3 | Grand Design † | name | `Grand Design` | data/skills/prometheus/paths/elemental_tactician/grand_design.tres |
| A11.4 | Grand Design † | description | `Once a short rest, as a secondary action: for this turn every gate stands open. His spells cost no gate, and the first he casts leaves his action for another.` | data/skills/prometheus/paths/elemental_tactician/grand_design.tres |
| A11.5 | Flame Edge † | name | `Flame Edge` | data/skills/prometheus/paths/elemental_vanguard/flame_edge.tres |
| A11.6 | Flame Edge † | description | `A blade of fire, swung close. It leaves the wound burning.` | data/skills/prometheus/paths/elemental_vanguard/flame_edge.tres |
| A11.7 | Flame Fan † | name | `Flame Fan` | data/skills/prometheus/paths/elemental_vanguard/flame_fan.tres |
| A11.8 | Flame Fan † | description | `A short fan of flame from his hands, over everybody in front of him.` | data/skills/prometheus/paths/elemental_vanguard/flame_fan.tres |
| A11.9 | Frost Edge † | name | `Frost Edge` | data/skills/prometheus/paths/elemental_vanguard/frost_edge.tres |
| A11.10 | Frost Edge † | description | `A blade of ice. Whoever it cuts is slow to follow.` | data/skills/prometheus/paths/elemental_vanguard/frost_edge.tres |
| A11.11 | Stone Edge † | name | `Stone Edge` | data/skills/prometheus/paths/elemental_vanguard/stone_edge.tres |
| A11.12 | Stone Edge † | description | `A blade of rock, heavy enough to crack armour.` | data/skills/prometheus/paths/elemental_vanguard/stone_edge.tres |
| A11.13 | Storm Edge † | name | `Storm Edge` | data/skills/prometheus/paths/elemental_vanguard/storm_edge.tres |
| A11.14 | Storm Edge † | description | `A blade of lightning that throws its target back.` | data/skills/prometheus/paths/elemental_vanguard/storm_edge.tres |

Yours:
- A11.1:
- A11.2:
- A11.3:
- A11.4:
- A11.5:
- A11.6:
- A11.7:
- A11.8:
- A11.9:
- A11.10:
- A11.11:
- A11.12:
- A11.13:
- A11.14:

### A12. Enemies (`data/skills/enemies`)

| # | Name | Text | Now | Where |
|---|---|---|---|---|
| A12.1 | Acid Breath † | name | `Acid Breath` | data/skills/enemies/acid_breath.tres |
| A12.2 | Acid Breath † | description | `It spits a sheet of acid, over everybody in a cone - half to whoever's mind sees through it. Made of its caster's mind: as strong as their Intellect.` | data/skills/enemies/acid_breath.tres |
| A12.3 | Call the Bound † | name | `Call the Bound` | data/skills/enemies/call_the_bound.tres |
| A12.4 | Call the Bound † | description | `Calls a bound beast up on a tile in reach, to fight for its caller.` | data/skills/enemies/call_the_bound.tres |
| A12.5 | Catch the Scent † | name | `Catch the Scent` | data/skills/enemies/catch_the_scent.tres |
| A12.6 | Catch the Scent † | description | `It lifts its head and breathes them in. Next, it comes for them.` | data/skills/enemies/catch_the_scent.tres |
| A12.7 | Devour | description | `Whoever it has hold of, it opens wide for - announced a turn ahead, landing next turn if they are still in its grip. Swallowed, they are digested in two of its turns unless its Belly Hole is torn open, it is staggered, or it falls.` | data/skills/enemies/devour.tres |
| A12.8 | Dread Breath † | name | `Dread Breath` | data/skills/enemies/dread_breath.tres |
| A12.9 | Dread Breath † | description | `A wave of dread breaks from it, over everybody in a cone - half to whoever's mind sees through it. Made of its caster's mind: as strong as their Intellect.` | data/skills/enemies/dread_breath.tres |
| A12.10 | Empower the Bound † | name | `Empower the Bound` | data/skills/enemies/empower_the_bound.tres |
| A12.11 | Empower the Bound † | description | `Floods an ally with might: +30% Physical and +30% Defense, for two turns.` | data/skills/enemies/empower_the_bound.tres |
| A12.12 | Fire Breath † | name | `Fire Breath` | data/skills/enemies/fire_breath.tres |
| A12.13 | Fire Breath † | description | `Fire pours from its jaws, over everybody in a cone - half to whoever's mind sees through it. Made of its caster's mind: as strong as their Intellect.` | data/skills/enemies/fire_breath.tres |
| A12.14 | Frost Breath † | name | `Frost Breath` | data/skills/enemies/frost_breath.tres |
| A12.15 | Frost Breath † | description | `A storm of frost rolls out of it, over everybody in a cone - half to whoever's mind sees through it. Made of its caster's mind: as strong as their Intellect.` | data/skills/enemies/frost_breath.tres |
| A12.16 | Ground Pound † | name | `Ground Pound` | data/skills/enemies/ground_pound.tres |
| A12.17 | Ground Pound † | description | `A fist raised high and brought down a turn later. Everything around where it lands is thrown off its feet.` | data/skills/enemies/ground_pound.tres |
| A12.18 | Kindled Bite † | name | `Kindled Bite` | data/skills/enemies/kindled_bite.tres |
| A12.19 | Kindled Bite † | description | `Burning teeth.` | data/skills/enemies/kindled_bite.tres |
| A12.20 | Lightning Breath † | name | `Lightning Breath` | data/skills/enemies/lightning_breath.tres |
| A12.21 | Lightning Breath † | description | `Lightning forks from its throat, over everybody in a cone - half to whoever's mind sees through it. Made of its caster's mind: as strong as their Intellect.` | data/skills/enemies/lightning_breath.tres |
| A12.22 | Mend the Bound † | name | `Mend the Bound` | data/skills/enemies/mend_the_bound.tres |
| A12.23 | Mend the Bound † | description | `Knits an ally's wounds - the Summoner's own beast, most of all.` | data/skills/enemies/mend_the_bound.tres |
| A12.24 | Ravenous Bite † | name | `Ravenous Bite` | data/skills/enemies/ravenous_bite.tres |
| A12.25 | Ravenous Bite † | description | `Jaws that never close on enough - tearing at whoever is nearest.` | data/skills/enemies/ravenous_bite.tres |
| A12.26 | Rending Claws † | name | `Rending Claws` | data/skills/enemies/rending_claws.tres |
| A12.27 | Rending Claws † | description | `Forepaws raking at whoever is beside it - what it falls back on with its jaws in pieces.` | data/skills/enemies/rending_claws.tres |
| A12.28 | Rib Maws † | name | `Rib Maws` | data/skills/enemies/rib_maws.tres |
| A12.29 | Rib Maws † | description | `Its ribs have split into mouths along its flanks: whoever steps up beside it is bitten.` | data/skills/enemies/rib_maws.tres |
| A12.30 | Rockfall † | name | `Rockfall` | data/skills/enemies/rockfall.tres |
| A12.31 | Rockfall † | description | `Brings the roof down - the stones take a turn to fall, and land where they were called.` | data/skills/enemies/rockfall.tres |
| A12.32 | Savage Bite † | name | `Savage Bite` | data/skills/enemies/savage_bite.tres |
| A12.33 | Savage Bite † | description | `Teeth, and all its weight behind them.` | data/skills/enemies/savage_bite.tres |
| A12.34 | Venom Breath † | name | `Venom Breath` | data/skills/enemies/venom_breath.tres |
| A12.35 | Venom Breath † | description | `A choking cloud spills from it, over everybody in a cone - half to whoever's mind sees through it. Made of its caster's mind: as strong as their Intellect.` | data/skills/enemies/venom_breath.tres |

Yours:
- A12.1:
- A12.2:
- A12.3:
- A12.4:
- A12.5:
- A12.6:
- A12.7:
- A12.8:
- A12.9:
- A12.10:
- A12.11:
- A12.12:
- A12.13:
- A12.14:
- A12.15:
- A12.16:
- A12.17:
- A12.18:
- A12.19:
- A12.20:
- A12.21:
- A12.22:
- A12.23:
- A12.24:
- A12.25:
- A12.26:
- A12.27:
- A12.28:
- A12.29:
- A12.30:
- A12.31:
- A12.32:
- A12.33:
- A12.34:
- A12.35:

### A13. Erysichthon (`data/skills/enemies/erysichthon`)

| # | Name | Text | Now | Where |
|---|---|---|---|---|
| A13.1 | Chomp † | name | `Chomp` | data/skills/enemies/erysichthon/chomp.tres |
| A13.2 | Chomp † | description | `Jaws closing on somebody within two tiles, taking a piece of what they are: 5 of their main stat, for the fight - never below 10, or a quarter of what it was. Somebody under a quarter of their health it swallows whole instead: digested in two of its turns, unless its belly is torn open first.` | data/skills/enemies/erysichthon/chomp.tres |
| A13.3 | Claw | description | `Forepaws raking at somebody within two tiles - and at whoever walks out of them, as they go. A Claw can go at one of Demeter's sacred trees instead: what it tears off the tree, it eats.` *(written today, not committed yet)* | data/skills/enemies/erysichthon/claw.tres |
| A13.4 | Feast | description | `Its whole turn: it falls on everybody of the party, wherever they are on the field - each hit twice as hard as a Chomp, devouring 10 of their main stat and 30 of their maximum health, and the first item they have ready. Anybody under a quarter of their health it swallows whole instead.` *(written today, not committed yet)* | data/skills/enemies/erysichthon/feast.tres |
| A13.5 | Gate Devour | description | `A spell cast within 20 tiles, in its sight, by somebody whose casting stat is below its own Physical, it tears apart as it is cast and swallows: into its belly, where its caster cannot cast it again until the belly is torn open. It holds two; a third pushes the first back out. Not a spell out of a Gate Nade or any other item. Only ever a reaction - and it has three a round.` | data/skills/enemies/erysichthon/gate_devour.tres |

Yours:
- A13.1:
- A13.2:
- A13.3:
- A13.4:
- A13.5:

### A14. Not used by anybody (`data/skills/unused`)

| # | Name | Text | Now | Where |
|---|---|---|---|---|
| A14.1 | Mirror Image † | name | `Mirror Image` | data/skills/unused/mirror_image.tres |
| A14.2 | Mirror Image † | description | `An image of an ally - any of them, near or far - set down anywhere in reach. The enemy takes it for them: goes for it as it would for them, and plans around it as it would around them. It has one point of health, stops nothing, and is gone at the first touch.` | data/skills/unused/mirror_image.tres |

Yours:
- A14.1:
- A14.2:

## B. Items

The four Gate Nades (Communion, Crystalise, Heal, Wildfire) have no words of their own in their files: the game makes their name and description from their spell's, so B2 is those two patterns.

### B1. Used in a fight (`data/items/`)

| # | Name | Text | Now | Where |
|---|---|---|---|---|
| B1.1 | Emetic Powder † | name | `Emetic Powder` | data/items/emetic_powder.tres |
| B1.2 | Emetic Powder † | description | `Stir it into something left out for a guard to eat or drink (stand beside it, E). A few seconds after he has had it, he is off to be sick for five minutes, seeing nothing.` | data/items/emetic_powder.tres |
| B1.3 | Fever Dart † | name | `Fever Dart` | data/items/fever_dart.tres |
| B1.4 | Fever Dart † | description | `Throw it at a guard (T, then click him). He is too unwell to stand, and whoever is nearest comes to see to him. Both watch half as wide.` | data/items/fever_dart.tres |
| B1.5 | Fever Tincture † | name | `Fever Tincture` | data/items/fever_tincture.tres |
| B1.6 | Fever Tincture † | description | `Into somebody's food or drink. A quarter of a minute after, they are too unwell to stand - and whoever is nearest comes to see to them. Both watch half as wide.` | data/items/fever_tincture.tres |
| B1.7 | Ink Bottle † | name | `Ink Bottle` | data/items/ink_bottle.tres |
| B1.8 | Ink Bottle † | description | `Light Void in a bottle: the ground it breaks on is a Dark Area for three of the thrower's turns, and no ordinary light shines in it. Anybody there is invisible to whoever cannot see in the dark.` | data/items/ink_bottle.tres |
| B1.9 | Knockout Drops † | name | `Knockout Drops` | data/items/knockout_drops.tres |
| B1.10 | Knockout Drops † | description | `Into somebody's food or drink. The moment he has had it he is out cold where he stands - right beside his supper, a body to be found.` | data/items/knockout_drops.tres |
| B1.11 | Lantern † | name | `Lantern` | data/items/lantern.tres |
| B1.12 | Lantern † | description | `A shuttered lantern. In the Baldric it lights the way, four tiles out and brightly for two - in a fight and on a map. Guards can see it too. In a pouch or a backpack it gives no light.` | data/items/lantern.tres |
| B1.13 | Lethe Water † | name | `Lethe Water` | data/items/lethe_water.tres |
| B1.14 | Lethe Water † | description | `A stoppered bottle of the river of forgetting. Thrown, whoever it breaks over forgets one of their moves for two turns.` | data/items/lethe_water.tres |
| B1.15 | Retching Dart † | name | `Retching Dart` | data/items/retching_dart.tres |
| B1.16 | Retching Dart † | description | `Throw it at a guard (T, then click him). A quarter of a minute later he is off to be sick, for five minutes.` | data/items/retching_dart.tres |
| B1.17 | Rotten Meal | description | `Meat gone green and soft, wrapped in a cloth. Whoever eats it is hurt by it: 25 poison damage, through any armour.` | data/items/rotten_meal.tres |
| B1.18 | Shock Bottle † | description | `Glass, and something unpleasant inside. Thrown at one enemy.` | data/items/shock_bottle.tres |
| B1.19 | Sleep Dart † | name | `Sleep Dart` | data/items/sleep_dart.tres |
| B1.20 | Sleep Dart † | description | `Throw it at a guard (T, then click him). He is out cold where he stands, without a sound.` | data/items/sleep_dart.tres |
| B1.21 | Sleeping Draught † | name | `Sleeping Draught` | data/items/sleeping_draught.tres |
| B1.22 | Sleeping Draught † | description | `Into somebody's food or drink. A quarter of a minute after they have had it they are out cold where they stand - a body, to be found.` | data/items/sleeping_draught.tres |
| B1.23 | Smelling Salts † | name | `Smelling Salts` | data/items/smelling_salts.tres |
| B1.24 | Smelling Salts † | description | `Held under the nose of somebody fallen beside you: they are back up with half their health - and, as after Resuscitate, a tenth weaker until a long rest.` | data/items/smelling_salts.tres |

Yours:
- B1.1:
- B1.2:
- B1.3:
- B1.4:
- B1.5:
- B1.6:
- B1.7:
- B1.8:
- B1.9:
- B1.10:
- B1.11:
- B1.12:
- B1.13:
- B1.14:
- B1.15:
- B1.16:
- B1.17:
- B1.18:
- B1.19:
- B1.20:
- B1.21:
- B1.22:
- B1.23:
- B1.24:

### B2. Gate Nades (`data/items/*_gate_nade.tres`)

| # | Name | Text | Now | Where |
|---|---|---|---|---|
| B2.1 |  | name (made by the game) | `%s Gate Nade` *(`%s` is the spell's name; every Gate Nade with no name of its own)* | combat/resources/GateNadeDefinition.gd:55 |
| B2.2 |  | description (made by the game) | `%s, sealed in a shell: throw it and the spell goes off with no gate of your own opened - if you know the spell or could learn it. Gone once thrown.` *(`%s` is the spell's name; every Gate Nade with no description of its own)* | combat/resources/GateNadeDefinition.gd:57 |

Yours:
- B2.1:
- B2.2:

### B3. Spellbooks (`data/items/*_spellbook.tres`)

| # | Name | Text | Now | Where |
|---|---|---|---|---|
| B3.1 | Blight Spellbook † | name | `Blight Spellbook` | data/items/blight_spellbook.tres |
| B3.2 | Blight Spellbook † | description | `A spellbook of Blight. Prometheus can learn Blight from it - on the character sheet's Moves page.` | data/items/blight_spellbook.tres |
| B3.3 | Burner Spellbook † | name | `Burner Spellbook` | data/items/burner_spellbook.tres |
| B3.4 | Burner Spellbook † | description | `A spellbook of Burner. Prometheus can learn Burner from it - on the Moves page of his character sheet, between fights - and it is used up as he does.` | data/items/burner_spellbook.tres |
| B3.5 | Cling Spellbook † | name | `Cling Spellbook` | data/items/cling_spellbook.tres |
| B3.6 | Cling Spellbook † | description | `A spellbook of Cling. Prometheus can learn Cling from it - on the Moves page of his character sheet, between fights - and it is used up as he does.` | data/items/cling_spellbook.tres |
| B3.7 | Company Unseen Spellbook † | name | `Company Unseen Spellbook` | data/items/company_unseen_spellbook.tres |
| B3.8 | Company Unseen Spellbook † | description | `A spellbook of Company Unseen. Prometheus can learn Company Unseen from it - on the Moves page of his character sheet, between fights - and it is used up as he does.` | data/items/company_unseen_spellbook.tres |
| B3.9 | Crystalise Spellbook † | name | `Crystalise Spellbook` | data/items/crystalise_spellbook.tres |
| B3.10 | Crystalise Spellbook † | description | `A spellbook of Crystalise. Prometheus can learn Crystalise from it - on the Moves page of his character sheet, between fights - and it is used up as he does.` | data/items/crystalise_spellbook.tres |
| B3.11 | Dancing Lights Spellbook † | name | `Dancing Lights Spellbook` | data/items/dancing_lights_spellbook.tres |
| B3.12 | Dancing Lights Spellbook † | description | `A spellbook of Dancing Lights. Prometheus can learn Dancing Lights from it - on the Moves page of his character sheet, between fights - and it is used up as he does.` | data/items/dancing_lights_spellbook.tres |
| B3.13 | Dispel Magic Spellbook † | name | `Dispel Magic Spellbook` | data/items/dispel_magic_spellbook.tres |
| B3.14 | Dispel Magic Spellbook † | description | `A spellbook of Dispel Magic. Prometheus can learn Dispel Magic from it - on the Moves page of his character sheet, between fights - and it is used up as he does.` | data/items/dispel_magic_spellbook.tres |
| B3.15 | False Life Spellbook † | name | `False Life Spellbook` | data/items/false_life_spellbook.tres |
| B3.16 | False Life Spellbook † | description | `A spellbook of False Life. Prometheus can learn False Life from it - on the character sheet's Moves page.` | data/items/false_life_spellbook.tres |
| B3.17 | Flame Edge Spellbook † | name | `Flame Edge Spellbook` | data/items/flame_edge_spellbook.tres |
| B3.18 | Flame Edge Spellbook † | description | `A spellbook of Flame Edge. Prometheus can learn Flame Edge from it - on the Moves page of his character sheet, between fights - and it is used up as he does.` | data/items/flame_edge_spellbook.tres |
| B3.19 | Flame Fan Spellbook † | name | `Flame Fan Spellbook` | data/items/flame_fan_spellbook.tres |
| B3.20 | Flame Fan Spellbook † | description | `A spellbook of Flame Fan. Prometheus can learn Flame Fan from it - on the Moves page of his character sheet, between fights - and it is used up as he does.` | data/items/flame_fan_spellbook.tres |
| B3.21 | Flare Spellbook † | name | `Flare Spellbook` | data/items/flare_spellbook.tres |
| B3.22 | Flare Spellbook † | description | `A spellbook of Flare. Prometheus can learn Flare from it - on the Moves page of his character sheet, between fights - and it is used up as he does.` | data/items/flare_spellbook.tres |
| B3.23 | Frost Edge Spellbook † | name | `Frost Edge Spellbook` | data/items/frost_edge_spellbook.tres |
| B3.24 | Frost Edge Spellbook † | description | `A spellbook of Frost Edge. Prometheus can learn Frost Edge from it - on the Moves page of his character sheet, between fights - and it is used up as he does.` | data/items/frost_edge_spellbook.tres |
| B3.25 | Gnostic Tempest Spellbook † | name | `Gnostic Tempest Spellbook` | data/items/gnostic_tempest_spellbook.tres |
| B3.26 | Gnostic Tempest Spellbook † | description | `A spellbook of Gnostic Tempest. Prometheus can learn Gnostic Tempest from it - on the Moves page of his character sheet, between fights - and it is used up as he does.` | data/items/gnostic_tempest_spellbook.tres |
| B3.27 | Grease Spellbook † | name | `Grease Spellbook` | data/items/grease_spellbook.tres |
| B3.28 | Grease Spellbook † | description | `A spellbook of Grease. Prometheus can learn Grease from it - on the character sheet's Moves page.` | data/items/grease_spellbook.tres |
| B3.29 | Great Snare Spellbook † | name | `Great Snare Spellbook` | data/items/great_snare_spellbook.tres |
| B3.30 | Great Snare Spellbook † | description | `A spellbook of Great Snare. Prometheus can learn Great Snare from it - on the Moves page of his character sheet, between fights - and it is used up as he does.` | data/items/great_snare_spellbook.tres |
| B3.31 | Growth Spellbook † | name | `Growth Spellbook` | data/items/growth_spellbook.tres |
| B3.32 | Growth Spellbook † | description | `A spellbook of Growth. Prometheus can learn Growth from it - on the Moves page of his character sheet, between fights - and it is used up as he does.` | data/items/growth_spellbook.tres |
| B3.33 | Gust Blast Spellbook † | name | `Gust Blast Spellbook` | data/items/gust_blast_spellbook.tres |
| B3.34 | Gust Blast Spellbook † | description | `A spellbook of Gust Blast. Prometheus can learn Gust Blast from it - on the Moves page of his character sheet, between fights - and it is used up as he does.` | data/items/gust_blast_spellbook.tres |
| B3.35 | Hermes Step Spellbook † | name | `Hermes Step Spellbook` | data/items/hermes_step_spellbook.tres |
| B3.36 | Hermes Step Spellbook † | description | `A spellbook of Hermes Step. Prometheus can learn Hermes Step from it - on the Moves page of his character sheet, between fights - and it is used up as he does.` | data/items/hermes_step_spellbook.tres |
| B3.37 | Hover Spellbook † | name | `Hover Spellbook` | data/items/hover_spellbook.tres |
| B3.38 | Hover Spellbook † | description | `A spellbook of Hover. Prometheus can learn Hover from it - on the Moves page of his character sheet, between fights - and it is used up as he does.` | data/items/hover_spellbook.tres |
| B3.39 | Illusory Dragon Spellbook † | name | `Illusory Dragon Spellbook` | data/items/illusory_dragon_spellbook.tres |
| B3.40 | Illusory Dragon Spellbook † | description | `A spellbook of Illusory Dragon. Prometheus can learn Illusory Dragon from it - on the Moves page of his character sheet, between fights - and it is used up as he does.` | data/items/illusory_dragon_spellbook.tres |
| B3.41 | InstaHack Spellbook † | name | `InstaHack Spellbook` | data/items/instahack_spellbook.tres |
| B3.42 | InstaHack Spellbook † | description | `A spellbook of InstaHack. Prometheus can learn InstaHack from it - on the Moves page of his character sheet, between fights - and it is used up as he does.` | data/items/instahack_spellbook.tres |
| B3.43 | Invisibility Spellbook † | name | `Invisibility Spellbook` | data/items/invisibility_spellbook.tres |
| B3.44 | Invisibility Spellbook † | description | `A spellbook of Invisibility. Prometheus can learn Invisibility from it - on the Moves page of his character sheet, between fights - and it is used up as he does.` | data/items/invisibility_spellbook.tres |
| B3.45 | Ire of Sophia Spellbook † | name | `Ire of Sophia Spellbook` | data/items/ire_of_sophia_spellbook.tres |
| B3.46 | Ire of Sophia Spellbook † | description | `A spellbook of Ire of Sophia. Prometheus can learn Ire of Sophia from it - on the Moves page of his character sheet, between fights - and it is used up as he does.` | data/items/ire_of_sophia_spellbook.tres |
| B3.47 | Kindled Hound Spellbook † | name | `Kindled Hound Spellbook` | data/items/kindled_hound_spellbook.tres |
| B3.48 | Kindled Hound Spellbook † | description | `A spellbook of Kindled Hound. Prometheus can learn Kindled Hound from it - on the Moves page of his character sheet, between fights - and it is used up as he does.` | data/items/kindled_hound_spellbook.tres |
| B3.49 | Light Void Spellbook † | name | `Light Void Spellbook` | data/items/light_void_spellbook.tres |
| B3.50 | Light Void Spellbook † | description | `A spellbook of Light Void. Prometheus can learn Light Void from it - on the Moves page of his character sheet, between fights - and it is used up as he does.` | data/items/light_void_spellbook.tres |
| B3.51 | Mesmerise Spellbook † | name | `Mesmerise Spellbook` | data/items/mesmerise_spellbook.tres |
| B3.52 | Mesmerise Spellbook † | description | `A spellbook of Mesmerise. Prometheus can learn Mesmerise from it - on the Moves page of his character sheet, between fights - and it is used up as he does.` | data/items/mesmerise_spellbook.tres |
| B3.53 | Minor Forcefield Spellbook † | name | `Minor Forcefield Spellbook` *(written today, not committed yet)* | data/items/minor_forcefield_spellbook.tres |
| B3.54 | Minor Forcefield Spellbook † | description | `A spellbook of Minor Forcefield. Prometheus can learn Minor Forcefield from it - on the Moves page of his character sheet, between fights - and it is used up as he does.` *(written today, not committed yet)* | data/items/minor_forcefield_spellbook.tres |
| B3.55 | Mist Step Spellbook † | name | `Mist Step Spellbook` | data/items/mist_step_spellbook.tres |
| B3.56 | Mist Step Spellbook † | description | `A spellbook of Mist Step. Prometheus can learn Mist Step from it - on the Moves page of his character sheet, between fights - and it is used up as he does.` | data/items/mist_step_spellbook.tres |
| B3.57 | Ravenous Dark Spellbook † | name | `Ravenous Dark Spellbook` | data/items/ravenous_dark_spellbook.tres |
| B3.58 | Ravenous Dark Spellbook † | description | `A spellbook of Ravenous Dark. Prometheus can learn Ravenous Dark from it - on the Moves page of his character sheet, between fights - and it is used up as he does.` | data/items/ravenous_dark_spellbook.tres |
| B3.59 | Shrink Spellbook † | name | `Shrink Spellbook` | data/items/shrink_spellbook.tres |
| B3.60 | Shrink Spellbook † | description | `A spellbook of Shrink. Prometheus can learn Shrink from it - on the character sheet's Moves page.` | data/items/shrink_spellbook.tres |
| B3.61 | Stolen Sun Spellbook † | name | `Stolen Sun Spellbook` | data/items/stolen_sun_spellbook.tres |
| B3.62 | Stolen Sun Spellbook † | description | `A spellbook of Stolen Sun. Prometheus can learn Stolen Sun from it - on the Moves page of his character sheet, between fights - and it is used up as he does.` | data/items/stolen_sun_spellbook.tres |
| B3.63 | Stone Edge Spellbook † | name | `Stone Edge Spellbook` | data/items/stone_edge_spellbook.tres |
| B3.64 | Stone Edge Spellbook † | description | `A spellbook of Stone Edge. Prometheus can learn Stone Edge from it - on the Moves page of his character sheet, between fights - and it is used up as he does.` | data/items/stone_edge_spellbook.tres |
| B3.65 | Storm Cloud Spellbook † | name | `Storm Cloud Spellbook` | data/items/storm_cloud_spellbook.tres |
| B3.66 | Storm Cloud Spellbook † | description | `A spellbook of Storm Cloud. Prometheus can learn Storm Cloud from it - on the Moves page of his character sheet, between fights - and it is used up as he does.` | data/items/storm_cloud_spellbook.tres |
| B3.67 | Storm Edge Spellbook † | name | `Storm Edge Spellbook` | data/items/storm_edge_spellbook.tres |
| B3.68 | Storm Edge Spellbook † | description | `A spellbook of Storm Edge. Prometheus can learn Storm Edge from it - on the Moves page of his character sheet, between fights - and it is used up as he does.` | data/items/storm_edge_spellbook.tres |
| B3.69 | Tartarus Flame Spellbook † | name | `Tartarus Flame Spellbook` | data/items/tartarus_flame_spellbook.tres |
| B3.70 | Tartarus Flame Spellbook † | description | `A spellbook of Tartarus Flame. Prometheus can learn Tartarus Flame from it - on the Moves page of his character sheet, between fights - and it is used up as he does.` | data/items/tartarus_flame_spellbook.tres |
| B3.71 | Transposition Spellbook † | name | `Transposition Spellbook` | data/items/transposition_spellbook.tres |
| B3.72 | Transposition Spellbook † | description | `A spellbook of Transposition. Prometheus can learn Transposition from it - on the character sheet's Moves page.` | data/items/transposition_spellbook.tres |
| B3.73 | Wall of Stone Spellbook † | name | `Wall of Stone Spellbook` | data/items/wall_of_stone_spellbook.tres |
| B3.74 | Wall of Stone Spellbook † | description | `A spellbook of Wall of Stone. Prometheus can learn Wall of Stone from it - on the character sheet's Moves page.` | data/items/wall_of_stone_spellbook.tres |
| B3.75 | Wildfire Spellbook † | name | `Wildfire Spellbook` | data/items/wildfire_spellbook.tres |
| B3.76 | Wildfire Spellbook † | description | `A spellbook of Wildfire. Prometheus can learn Wildfire from it - on the Moves page of his character sheet, between fights - and it is used up as he does.` | data/items/wildfire_spellbook.tres |
| B3.77 | Wind Swoon Spellbook † | name | `Wind Swoon Spellbook` | data/items/wind_swoon_spellbook.tres |
| B3.78 | Wind Swoon Spellbook † | description | `A spellbook of Wind Swoon. Prometheus can learn Wind Swoon from it - on the Moves page of his character sheet, between fights - and it is used up as he does.` | data/items/wind_swoon_spellbook.tres |
| B3.79 | Wind Vacuum Spellbook † | name | `Wind Vacuum Spellbook` | data/items/wind_vacuum_spellbook.tres |
| B3.80 | Wind Vacuum Spellbook † | description | `A spellbook of Wind Vacuum. Prometheus can learn Wind Vacuum from it - on the Moves page of his character sheet, between fights - and it is used up as he does.` | data/items/wind_vacuum_spellbook.tres |
| B3.81 | Withering Touch Spellbook † | name | `Withering Touch Spellbook` | data/items/withering_touch_spellbook.tres |
| B3.82 | Withering Touch Spellbook † | description | `A spellbook of Withering Touch. Prometheus can learn Withering Touch from it - on the character sheet's Moves page.` | data/items/withering_touch_spellbook.tres |

Yours:
- B3.1:
- B3.2:
- B3.3:
- B3.4:
- B3.5:
- B3.6:
- B3.7:
- B3.8:
- B3.9:
- B3.10:
- B3.11:
- B3.12:
- B3.13:
- B3.14:
- B3.15:
- B3.16:
- B3.17:
- B3.18:
- B3.19:
- B3.20:
- B3.21:
- B3.22:
- B3.23:
- B3.24:
- B3.25:
- B3.26:
- B3.27:
- B3.28:
- B3.29:
- B3.30:
- B3.31:
- B3.32:
- B3.33:
- B3.34:
- B3.35:
- B3.36:
- B3.37:
- B3.38:
- B3.39:
- B3.40:
- B3.41:
- B3.42:
- B3.43:
- B3.44:
- B3.45:
- B3.46:
- B3.47:
- B3.48:
- B3.49:
- B3.50:
- B3.51:
- B3.52:
- B3.53:
- B3.54:
- B3.55:
- B3.56:
- B3.57:
- B3.58:
- B3.59:
- B3.60:
- B3.61:
- B3.62:
- B3.63:
- B3.64:
- B3.65:
- B3.66:
- B3.67:
- B3.68:
- B3.69:
- B3.70:
- B3.71:
- B3.72:
- B3.73:
- B3.74:
- B3.75:
- B3.76:
- B3.77:
- B3.78:
- B3.79:
- B3.80:
- B3.81:
- B3.82:

### B4. For maps, stealth and wandering (`data/items/`)

| # | Name | Text | Now | Where |
|---|---|---|---|---|
| B4.1 | Archive Ledger † | name | `Archive Ledger` | data/items/archive_ledger.tres |
| B4.2 | Archive Ledger † | description | `Who paid whom, and for what. Worth more than everything else in the archive put together.` | data/items/archive_ledger.tres |
| B4.3 | Blank Requisition † | name | `Blank Requisition` | data/items/blank_requisition.tres |
| B4.4 | Blank Requisition † | description | `A requisition for ten crates of lamp oil, filled in in the quartermaster's hand. It only wants a seal.` | data/items/blank_requisition.tres |
| B4.5 | Child's Shoe † | name | `Child's Shoe` | data/items/childs_shoe.tres |
| B4.6 | Child's Shoe † | description | `One small shoe, worn through at the toe. Set down, it leaves glowing prints that lead to the newest pin on your map.` | data/items/childs_shoe.tres |
| B4.7 | Forged Letter † | name | `Forged Letter` | data/items/forged_letter.tres |
| B4.8 | Forged Letter † | description | `A letter in the captain's own hand - or near enough. Left somewhere it will be found, it will cause a great deal of trouble for somebody.` | data/items/forged_letter.tres |
| B4.9 | Lighthouse Lens † | name | `Lighthouse Lens` | data/items/lighthouse_lens.tres |
| B4.10 | Lighthouse Lens † | description | `A cracked lens from a lighthouse that is gone. Looked through, a place shows the marks of how it was - every hidden mark near shows a while, whatever the light.` | data/items/lighthouse_lens.tres |
| B4.11 | Magnifying Glass † | name | `Magnifying Glass` | data/items/magnifying_glass.tres |
| B4.12 | Magnifying Glass † | description | `Brass and a good lens. Hold it over a picture to see what is too faint or too small to see without it.` | data/items/magnifying_glass.tres |
| B4.13 | Pebble † | description | `Throw it on a stealth map (T, then click) and every guard within four tiles of where it lands goes to see what that was.` | data/items/pebble.tres |
| B4.14 | Priest Robes † | description | `Pass for a Priest on a stealth map. Fools anyone who doesn't know every Priest by sight.` | data/items/priest_robes.tres |
| B4.15 | Seal of Office † | name | `Seal of Office` | data/items/seal_of_office.tres |
| B4.16 | Seal of Office † | description | `Captain Vell's own seal, kept under lock. Whatever it is pressed into, he has signed.` | data/items/seal_of_office.tres |
| B4.17 | Sealed Requisition † | name | `Sealed Requisition` | data/items/sealed_requisition.tres |
| B4.18 | Sealed Requisition † | when combined | `Pressed into the wax, the captain's seal turns the quartermaster's scrap into an order - ten crates of lamp oil, with Vell's own name under it.` | data/items/sealed_requisition.tres |
| B4.19 | Sealed Requisition † | description | `Ten crates of lamp oil, ordered under Captain Vell's seal. The same ten crates that never reached the ledger.` | data/items/sealed_requisition.tres |
| B4.20 | Shiny Button † | name | `Shiny Button` | data/items/shiny_button.tres |
| B4.21 | Shiny Button † | description | `A brass button, polished by somebody's thumb for years. A bin by the well would very much like it.` | data/items/shiny_button.tres |
| B4.22 | Stolen Signet † | name | `Stolen Signet` | data/items/stolen_signet.tres |
| B4.23 | Stolen Signet † | description | `The captain's own ring, missing since yesterday - and the whole watch looking for whoever took it. Slip it into a guard's pocket and let the next one find it there.` | data/items/stolen_signet.tres |
| B4.24 | Stopped Clock † | name | `Stopped Clock` | data/items/stopped_clock.tres |
| B4.25 | Stopped Clock † | description | `A pocket watch stopped at twenty past four. Wound back, it holds the world near it still for a breath - guards stand blind a moment.` | data/items/stopped_clock.tres |

Yours:
- B4.1:
- B4.2:
- B4.3:
- B4.4:
- B4.5:
- B4.6:
- B4.7:
- B4.8:
- B4.9:
- B4.10:
- B4.11:
- B4.12:
- B4.13:
- B4.14:
- B4.15:
- B4.16:
- B4.17:
- B4.18:
- B4.19:
- B4.20:
- B4.21:
- B4.22:
- B4.23:
- B4.24:
- B4.25:

## C. Gear

A charm's passive is written inside the charm's file, so it is here rather than in D.

### C1. Weapons, armour, charms and bags (`data/equipment/`)

| # | Name | Text | Now | Where |
|---|---|---|---|---|
| C1.1 | Basic Armour | description | `Their own leathers and padding, worn whenever they have nothing better on. They keep up with them as they grow.` | data/equipment/basic_armour.tres |
| C1.2 | Basic Cloth Armour † | name | `Basic Cloth Armour` | data/equipment/basic_cloth_armour.tres |
| C1.3 | Basic Cloth Armour † | description | `His own robes and wraps, worn whenever he has nothing better on. They keep up with him as he grows.` | data/equipment/basic_cloth_armour.tres |
| C1.4 | Basic Heavy Armour | description | `Her own plates and mail, worn whenever she has nothing better on. They keep up with her as she grows.` | data/equipment/basic_heavy_armour.tres |
| C1.5 | Belt Pouch † | name | `Belt Pouch` | data/equipment/belt_pouch.tres |
| C1.6 | Belt Pouch † | description | `A stout pouch that hangs at the hip.` | data/equipment/belt_pouch.tres |
| C1.7 | Brigandine † | name | `Brigandine` | data/equipment/brigandine.tres |
| C1.8 | Brigandine † | description | `Plates riveted inside a canvas coat.` | data/equipment/brigandine.tres |
| C1.9 | Coin Pouch † | name | `Coin Pouch` | data/equipment/coin_pouch.tres |
| C1.10 | Coin Pouch † | description | `Room for a couple of small things beside the coins.` | data/equipment/coin_pouch.tres |
| C1.11 | Ember Greatsword † | name | `Ember Greatsword` | data/equipment/ember_greatsword.tres |
| C1.12 | Ember Greatsword † | description | `Forged hot and never quite cooled.` | data/equipment/ember_greatsword.tres |
| C1.13 | Feather Charm † | name | `Feather Charm` | data/equipment/feather_charm.tres |
| C1.14 | Feather Charm † | passive name | `Light Step` | data/equipment/feather_charm.tres (inside: PassiveDefinition "Light Step") |
| C1.15 | Feather Charm † | description | `A white feather on a cord. The step comes lighter.` | data/equipment/feather_charm.tres |
| C1.16 | Fencer's Rapier † | name | `Fencer's Rapier` | data/equipment/fencers_rapier.tres |
| C1.17 | Fencer's Rapier † | description | `A slimmer, quicker blade than the one he grew up with.` | data/equipment/fencers_rapier.tres |
| C1.18 | Grenadier's Pack † | name | `Grenadier's Pack` | data/equipment/grenadiers_pack.tres |
| C1.19 | Grenadier's Pack † | description | `Padded cells sized for bombs: two bombs sit snugly in each.` | data/equipment/grenadiers_pack.tres |
| C1.20 | Hardened Leather † | name | `Hardened Leather` | data/equipment/hardened_leather.tres |
| C1.21 | Hardened Leather † | description | `Leather boiled hard and shaped to the body: as much guard as light armour gets.` | data/equipment/hardened_leather.tres |
| C1.22 | Hunter's Pouch † | name | `Hunter's Pouch` | data/equipment/hunters_pouch.tres |
| C1.23 | Hunter's Pouch † | description | `Deep and many-pocketed, for a long day out.` | data/equipment/hunters_pouch.tres |
| C1.24 | Iron Charm † | name | `Iron Charm` | data/equipment/iron_charm.tres |
| C1.25 | Iron Charm † | passive name | `Iron Skin` | data/equipment/iron_charm.tres (inside: PassiveDefinition "Iron Skin") |
| C1.26 | Iron Charm † | description | `A ring of black iron, cold to the touch.` | data/equipment/iron_charm.tres |
| C1.27 | Large Pack † | name | `Large Pack` | data/equipment/large_pack.tres |
| C1.28 | Large Pack † | description | `A frame pack for somebody who means to carry everything.` | data/equipment/large_pack.tres |
| C1.29 | Mail Shirt † | name | `Mail Shirt` | data/equipment/mail_shirt.tres |
| C1.30 | Mail Shirt † | description | `Rings of iron over a quilted coat: more than leather, less than plates.` | data/equipment/mail_shirt.tres |
| C1.31 | Padded Jacket † | name | `Padded Jacket` | data/equipment/padded_jacket.tres |
| C1.32 | Padded Jacket † | description | `Quilted cloth, quiet and warm.` | data/equipment/padded_jacket.tres |
| C1.33 | Plate Harness † | name | `Plate Harness` | data/equipment/plate_harness.tres |
| C1.34 | Plate Harness † | description | `Full plate, made for her.` | data/equipment/plate_harness.tres |
| C1.35 | Rowan Staff † | name | `Rowan Staff` | data/equipment/rowan_staff.tres |
| C1.36 | Rowan Staff † | description | `Old wood that has carried a great deal of fire.` | data/equipment/rowan_staff.tres |
| C1.37 | Satchel † | name | `Satchel` | data/equipment/satchel.tres |
| C1.38 | Satchel † | description | `A shoulder bag. It will do.` | data/equipment/satchel.tres |
| C1.39 | Scale Coat † | name | `Scale Coat` | data/equipment/scale_coat.tres |
| C1.40 | Scale Coat † | description | `Steel scales overlapping down a long coat: near the guard of plate, without its weight.` | data/equipment/scale_coat.tres |
| C1.41 | Simple Baldric † | name | `Simple Baldric` | data/equipment/simple_belt.tres |
| C1.42 | Simple Baldric † | description | `A plain leather baldric, worn across the chest, with loops for four things to hand.` | data/equipment/simple_belt.tres |
| C1.43 | Studded Leather † | name | `Studded Leather` | data/equipment/studded_leather.tres |
| C1.44 | Studded Leather † | description | `Hard leather set with rivets, light enough to run and climb in.` | data/equipment/studded_leather.tres |
| C1.45 | Traveller's Pack † | name | `Traveller's Pack` | data/equipment/travellers_pack.tres |
| C1.46 | Traveller's Pack † | description | `The pack everybody sets out with.` | data/equipment/travellers_pack.tres |
| C1.47 | Utility Baldric † | name | `Utility Baldric` | data/equipment/utility_belt.tres |
| C1.48 | Utility Baldric † | description | `Buckles, loops and a clip for everything - six things to hand in a fight.` | data/equipment/utility_belt.tres |
| C1.49 | Votive Mace † | name | `Votive Mace` | data/equipment/votive_mace.tres |
| C1.50 | Votive Mace † | description | `Heavy at the head, light in the hand of the faithful.` | data/equipment/votive_mace.tres |
| C1.51 | Worn Knife † | name | `Worn Knife` | data/equipment/worn_knife.tres |
| C1.52 | Worn Knife † | description | `Anybody's, and it has been everybody's.` | data/equipment/worn_knife.tres |

Yours:
- C1.1:
- C1.2:
- C1.3:
- C1.4:
- C1.5:
- C1.6:
- C1.7:
- C1.8:
- C1.9:
- C1.10:
- C1.11:
- C1.12:
- C1.13:
- C1.14:
- C1.15:
- C1.16:
- C1.17:
- C1.18:
- C1.19:
- C1.20:
- C1.21:
- C1.22:
- C1.23:
- C1.24:
- C1.25:
- C1.26:
- C1.27:
- C1.28:
- C1.29:
- C1.30:
- C1.31:
- C1.32:
- C1.33:
- C1.34:
- C1.35:
- C1.36:
- C1.37:
- C1.38:
- C1.39:
- C1.40:
- C1.41:
- C1.42:
- C1.43:
- C1.44:
- C1.45:
- C1.46:
- C1.47:
- C1.48:
- C1.49:
- C1.50:
- C1.51:
- C1.52:

## D. Passives

Sorted by who has them (a path's passives are under its character). The passives a path brings that are written inside the path's own file are in F with the path.

### D1. Enfina (`data/passives/`)

| # | Name | Text | Now | Where |
|---|---|---|---|---|
| D1.1 | Anything Is a Weapon † | name | `Anything Is a Weapon` | data/passives/anything_is_a_weapon.tres |
| D1.2 | Anything Is a Weapon † | description | `Hurl picks up a keg, an urn or a cauldron as well, and it goes off where it lands.` | data/passives/anything_is_a_weapon.tres |
| D1.3 | Blazed Path | description | `While she burns, every tile she walks in her turn stays alight until her next turn. Her side walks onto those tiles for one movement a tile, never double - not even when hemmed in, or in snow or tar - and anybody of her side who starts a turn on one gets +1 movement that turn. The other side catches fire stepping onto one.` | data/passives/blazed_path.tres |
| D1.4 | Breaker † | name | `Breaker` | data/passives/breaker.tres |
| D1.5 | Breaker † | description | `Her blows do twice the damage to anything that can be broken: a barrel, a crate, a keg, a brazier, a Cracked Wall.` *(also wording doc 6.1: answer there)* | data/passives/breaker.tres |
| D1.6 | Bulwark I | description | `Allies beside her are bulwarked: 10% Damage Mitigation.` | data/passives/bulwark.tres |
| D1.7 | Bulwark III | description | `Allies beside her are bulwarked, and her guard reaches two tiles: allies within them are fortified - 10% Damage Mitigation, 20% beside her.` | data/passives/bulwark_iii.tres |
| D1.8 | Burn Through † | name | `Burn Through` | data/passives/burn_through.tres |
| D1.9 | Burn Through † | description | `While she burns, she walks straight through anything that can be broken that her Physical is enough for, and it breaks as she comes to it: a barrel or a keg takes Physical 10, a door 18, a Cracked Wall 25, a Sacred Tree 39. A keg goes off, catching her too. Walls, rock and raised ground still stop her.` *(changed 2026-12-07)* | data/passives/burn_through.tres |
| D1.10 | Burning Titanfall † | name | `Burning Titanfall` | data/passives/burning_titanfall.tres |
| D1.11 | Burning Titanfall † | description | `Titanfall, while she burns, leaves the ground round it burning until her next turn.` | data/passives/burning_titanfall.tres |
| D1.12 | Carries Them † | name | `Carries Them` | data/passives/carries_them.tres |
| D1.13 | Carries Them † | description | `On a map, she drags a body at her full pace.` | data/passives/carries_them.tres |
| D1.14 | Drills I † | name | `Drills I` | data/passives/drills.tres |
| D1.15 | Drills I † | description | `New reactions, drilled until there is no thinking in them. Riposte: strike whoever hits her.` | data/passives/drills.tres |
| D1.16 | Drills II † | name | `Drills II` | data/passives/drills_ii.tres |
| D1.17 | Drills II † | description | `Riposte, and now Step In: a single blow about to land on an ally beside her lands on her instead.` | data/passives/drills_ii.tres |
| D1.18 | Drills III † | name | `Drills III` | data/passives/drills_iii.tres |
| D1.19 | Drills III † | description | `Riposte and Step In, and every reaction of hers has +25% Output Efficiency.` | data/passives/drills_iii.tres |
| D1.20 | Intercept | description | `While she burns, Step In reaches an ally two tiles away: she runs to them first, and her next turn's walk is a tile shorter for it.` | data/passives/intercept.tres |
| D1.21 | Iron Hide I | description | `Hide hardened by every blow she has taken: 10% Damage Mitigation from every hit.` | data/passives/iron_hide.tres |
| D1.22 | Iron Hide II | description | `Hide hardened to 10% Damage Mitigation from every hit - and she steps into blows meant for others: 50% of any hit on an ally beside her is hers instead.` | data/passives/iron_hide_ii.tres |
| D1.23 | Measured Eye † | name | `Measured Eye` | data/passives/measured_eye.tres |
| D1.24 | Measured Eye † | description | `Every blow she lands teaches her something. Whoever she hits is studied, just as Study would - their sheet open to the party, and her next blows landing with a studier's edge.` | data/passives/measured_eye.tres |
| D1.25 | Reads the Form † | name | `Reads the Form` | data/passives/reads_the_form.tres |
| D1.26 | Reads the Form † | description | `Against somebody she has studied, her first reaction each round doesn't spend her reaction.` | data/passives/reads_the_form.tres |
| D1.27 | Shoulder Through | description | `While she burns, she walks through anybody of the other side smaller than her, shoving each a tile aside with 20% of her blow - each hurt only once a turn.` | data/passives/shoulder_through.tres |
| D1.28 | Splinters † | name | `Splinters` | data/passives/splinters.tres |
| D1.29 | Splinters † | description | `What she bursts through throws splinters at everybody beside it: 30% of her blow, and Exposed for a turn.` | data/passives/splinters.tres |
| D1.30 | Through the Fire † | name | `Through the Fire` | data/passives/through_the_fire.tres |
| D1.31 | Through the Fire † | description | `While she burns, fire on the ground does her no harm, she thaws at once, and Fear cannot take hold.` | data/passives/through_the_fire.tres |
| D1.32 | Throw a Friend † | name | `Throw a Friend` | data/passives/throw_a_friend.tres |
| D1.33 | Throw a Friend † | description | `Hurl can be aimed at a willing ally beside her: they land up to three tiles away, unhurt, ready to act.` | data/passives/throw_a_friend.tres |
| D1.34 | Weak Points † | name | `Weak Points` | data/passives/weak_points.tres |
| D1.35 | Weak Points † | description | `She sees what breaks and what goes off: marked on the board on her turn. On a map, she spots a hidden Cracked Wall from further away.` | data/passives/weak_points.tres |

Yours:
- D1.1:
- D1.2:
- D1.3:
- D1.4:
- D1.5:
- D1.6:
- D1.7:
- D1.8:
- D1.9:
- D1.10:
- D1.11:
- D1.12:
- D1.13:
- D1.14:
- D1.15:
- D1.16:
- D1.17:
- D1.18:
- D1.19:
- D1.20:
- D1.21:
- D1.22:
- D1.23:
- D1.24:
- D1.25:
- D1.26:
- D1.27:
- D1.28:
- D1.29:
- D1.30:
- D1.31:
- D1.32:
- D1.33:
- D1.34:
- D1.35:

### D2. Cyrus (`data/passives/`)

| # | Name | Text | Now | Where |
|---|---|---|---|---|
| D2.1 | Agile | description | `Hard to pin down in cover - 5% Damage Mitigation there - and into cover before anybody can strike: stepping into cover sets nothing off.` | data/passives/agile.tres |
| D2.2 | Cat Burglar | description | `Two more tiles of movement, four on a turn he starts in cover - and nothing stops him going up: he climbs onto high ground from anywhere, no ladder or steps needed, and up a wall or a pillar onto the floor above it.` | data/passives/cat_burglar.tres |
| D2.3 | Cat Eyes | description | `He sees in the dark: nobody in darkness is invisible to him. And he aims low: an enemy lying prone gets no cover from his ranged moves.` | data/passives/cat_eyes.tres |
| D2.4 | DoT Master I | description | `His poisons and burns bite deeper: +10% Output Efficiency.` | data/passives/dot_master.tres |
| D2.5 | DoT Master II | description | `His poisons and burns bite deeper still: +30% Output Efficiency, and a turn longer.` | data/passives/dot_master_ii.tres |
| D2.6 | Light Footed | description | `Stealth, Slip Past and Run can be used as his secondary action as well as his main one - so he can Run twice in a turn, or slip away after striking.` | data/passives/light_footed.tres |
| D2.7 | Night Hunter | description | `One kill and gone again: felling somebody from hiding, he slips out of sight once more, even while they watch. Once a turn, and only where he could hide at all.` | data/passives/night_hunter.tres |
| D2.8 | Quick Hands | description | `Items can be used as his secondary action as well as his main one, and he reaches for the secondary first - so he can drink a potion and still attack in the same turn. Interact can be too. Gate Nades as well: he throws any of them, whatever spell is in it - everybody else only those whose spell they know or could learn - and with his secondary action, where the spell would take the main one.` | data/passives/quick_hands.tres |
| D2.9 | Silhouette † | name | `Silhouette` | data/passives/silhouette.tres |
| D2.10 | Silhouette † | description | `The archer in the shadows, shooting into the firelight: his ranged moves from a Dark Area at somebody standing in a Bright Area have +20% Output Efficiency.` | data/passives/silhouette.tres |
| D2.11 | Synergy I | description | `He shows the party where it hurts: they have +10% Output Efficiency against anybody carrying a harmful condition.` | data/passives/synergy.tres |
| D2.12 | Synergy II | description | `He shows the party where it hurts: they have +10% Output Efficiency against anybody carrying a harmful condition, and +20% if it is one of his.` | data/passives/synergy_ii.tres |

Yours:
- D2.1:
- D2.2:
- D2.3:
- D2.4:
- D2.5:
- D2.6:
- D2.7:
- D2.8:
- D2.9:
- D2.10:
- D2.11:
- D2.12:

### D3. Alithia (`data/passives/`)

| # | Name | Text | Now | Where |
|---|---|---|---|---|
| D3.1 | Aura I | description | `Allies within two tiles of her are blessed: 10% Damage Mitigation.` | data/passives/aura.tres |
| D3.2 | Aura II | description | `Allies within two tiles of her are blessed and soothed: 10% Damage Mitigation, and 5% of their health back as each turn starts.` | data/passives/aura_ii.tres |
| D3.3 | Blessed in the Light † | name | `Blessed in the Light` | data/passives/blessed_in_the_light.tres |
| D3.4 | Blessed in the Light † | description | `On somebody standing in a Bright Area, her heals and her Idol damage have +10% Output Efficiency.` | data/passives/blessed_in_the_light.tres |
| D3.5 | Devotion † | name | `Devotion` | data/passives/devotion.tres |
| D3.6 | Devotion † | description | `Two castings of her own, for Heal or for Dread Visage on one person, spent before any gate. One comes back at a short rest, both at a long rest.` | data/passives/devotion.tres |
| D3.7 | Kindled Faith | description | `Standing in a Bright Area as her turn starts, she mends 3 and 5% of her Mindfulness.` | data/passives/kindled_faith.tres |
| D3.8 | Mercy I | description | `Her heals have +10% Output Efficiency, and lift one harmful condition as well.` | data/passives/mercy.tres |
| D3.9 | Mercy II | description | `Her heals have +10% Output Efficiency and lift one harmful condition, and whoever she heals is sheltered: 20% Damage Mitigation until their next turn starts.` | data/passives/mercy_ii.tres |
| D3.10 | Nowhere to Hide † | name | `Nowhere to Hide` | data/passives/nowhere_to_hide.tres |
| D3.11 | Nowhere to Hide † | description | `Anybody of the other side standing in a Bright Area within six tiles of her, in her sight, cannot hide, and is Exposed to her if they try.` | data/passives/nowhere_to_hide.tres |
| D3.12 | Radiant Guardian | description | `While she stands, the party has 10% Damage Mitigation.` | data/passives/radiant_guardian.tres |
| D3.13 | Reserved Power I | description | `One more casting through the deepest gate open to her.` | data/passives/reserved_power.tres |
| D3.14 | Reserved Power II | description | `Two more castings through the deepest gate open to her.` | data/passives/reserved_power_ii.tres |
| D3.15 | Unbowed I † | name | `Unbowed I` | data/passives/unbowed.tres |
| D3.16 | Unbowed I † | description | `She does not bend: she cannot be afraid.` | data/passives/unbowed.tres |
| D3.17 | Unbowed II † | name | `Unbowed II` | data/passives/unbowed_ii.tres |
| D3.18 | Unbowed II † | description | `She does not bend: she cannot be afraid or confused.` | data/passives/unbowed_ii.tres |
| D3.19 | Unbowed III † | name | `Unbowed III` | data/passives/unbowed_iii.tres |
| D3.20 | Unbowed III † | description | `She does not bend: she cannot be afraid, confused or compelled.` | data/passives/unbowed_iii.tres |
| D3.21 | Unbowed IV † | name | `Unbowed IV` | data/passives/unbowed_iv.tres |
| D3.22 | Unbowed IV † | description | `She does not bend: she cannot be afraid, confused or compelled, blinded or deafened.` | data/passives/unbowed_iv.tres |
| D3.23 | Unbowed V † | name | `Unbowed V` | data/passives/unbowed_v.tres |
| D3.24 | Unbowed V † | description | `She does not bend: she cannot be afraid, confused or compelled, blinded, deafened or dazed.` | data/passives/unbowed_v.tres |
| D3.25 | Unbowed VI † | name | `Unbowed VI` | data/passives/unbowed_vi.tres |
| D3.26 | Unbowed VI † | description | `She does not bend: she cannot be afraid, confused or compelled, blinded, deafened or dazed, and no ash chokes her.` | data/passives/unbowed_vi.tres |
| D3.27 | Unbowed VII † | name | `Unbowed VII` | data/passives/unbowed_vii.tres |
| D3.28 | Unbowed VII † | description | `She does not bend: she cannot be afraid, confused or compelled, blinded, deafened, dazed or stunned, and no ash chokes her.` | data/passives/unbowed_vii.tres |

Yours:
- D3.1:
- D3.2:
- D3.3:
- D3.4:
- D3.5:
- D3.6:
- D3.7:
- D3.8:
- D3.9:
- D3.10:
- D3.11:
- D3.12:
- D3.13:
- D3.14:
- D3.15:
- D3.16:
- D3.17:
- D3.18:
- D3.19:
- D3.20:
- D3.21:
- D3.22:
- D3.23:
- D3.24:
- D3.25:
- D3.26:
- D3.27:
- D3.28:

### D4. Prometheus (`data/passives/`)

| # | Name | Text | Now | Where |
|---|---|---|---|---|
| D4.1 | Contest Insight I | description | `He reads a contest before it starts: +10 to his stat in one.` | data/passives/contest_insight.tres |
| D4.2 | Contest Insight II | description | `He reads a contest before it starts: +10 to his stat in one, +20 against anybody already afflicted.` | data/passives/contest_insight_ii.tres |
| D4.3 | Elemental Affinity I | description | `He knows what each element undoes: +10% Output Efficiency on anybody weak to the element.` | data/passives/elemental_affinity.tres |
| D4.4 | Elemental Affinity II | description | `He knows what each element undoes: +10% Output Efficiency on anybody weak to the element, and +10% on anybody already burning, frozen, poisoned - taking any lingering damage.` | data/passives/elemental_affinity_ii.tres |
| D4.5 | Elemental Mastery | description | `One more casting through the deepest gate open to him.` | data/passives/elemental_mastery.tres |
| D4.6 | Kindling I | description | `Every spell he casts in a fight stokes the next: each one after it has +5% Output Efficiency, up to +15%.` | data/passives/kindling.tres |
| D4.7 | Kindling II | description | `Every spell he casts in a fight stokes the next: each one after it has +5% Output Efficiency, up to +30%.` | data/passives/kindling_ii.tres |
| D4.8 | Kindling III | description | `Every spell he casts in a fight stokes the next: each one after it has +5% Output Efficiency, up to +45%.` | data/passives/kindling_iii.tres |
| D4.9 | Meditate † | name | `Meditate` | data/passives/meditate.tres |
| D4.10 | Meditate † | description | `At a short rest, once until the next long rest, he brings back castings he has spent: a point to spend every six levels, each casting costing its gate's depth, and none deeper than the shallower half of his open gates.` | data/passives/meditate.tres |
| D4.11 | Prying Mind † | name | `Prying Mind` | data/passives/prying_mind.tres |
| D4.12 | Prying Mind † | description | `He can hack: wards and seals, machines and locks, and the spell a foe is winding up. The sharper his Intellect, the more tries he gets, and the less each retry costs him.` | data/passives/prying_mind.tres |

Yours:
- D4.1:
- D4.2:
- D4.3:
- D4.4:
- D4.5:
- D4.6:
- D4.7:
- D4.8:
- D4.9:
- D4.10:
- D4.11:
- D4.12:

### D5. Enemies (`data/passives/`)

| # | Name | Text | Now | Where |
|---|---|---|---|---|
| D5.1 | Bandolier † | name | `Bandolier` | data/passives/bandolier.tres |
| D5.2 | Bandolier † | description | `Everything it carries is to hand: an item can be its secondary action as well as its main one, and it throws any Gate Nade, whatever spell is sealed in it.` | data/passives/bandolier.tres |
| D5.3 | Boss Immunities | description | `Cannot be knocked prone, stunned, made to hesitate, confused, deceived, compelled, frightened, blinded, deafened or caught off guard; never breaks and flees, cannot be taken alive and cannot be thrown.` | data/passives/boss_immunities.tres |
| D5.4 | Dread Presence † | name | `Dread Presence` | data/passives/dread_presence.tres |
| D5.5 | Dread Presence † | description | `Whoever of the other side is within four tiles of it - when it appears, or as a turn of theirs begins - is gripped by fear of it, unless their Mindfulness is a match for its caster's Intellect.` | data/passives/dread_presence.tres |
| D5.6 | Exposed † | name | `Exposed` | data/passives/exposed.tres |
| D5.7 | Exposed † | description | `Turn away from a champion at your peril: anybody of the other side who ends a turn within two tiles of them without hurting them is Exposed - the champion has +20% Output Efficiency against them until their next turn.` | data/passives/exposed.tres |
| D5.8 | Hemmed In † | name | `Hemmed In` | data/passives/hemmed_in.tres |
| D5.9 | Hemmed In † | description | `Nobody walks past a champion of the pits for free: every tile within two of them costs the other side twice the movement.` | data/passives/hemmed_in.tres |
| D5.10 | Hollow Frame † | name | `Hollow Frame` | data/passives/hollow_frame.tres |
| D5.11 | Hollow Frame † | description | `There is little left of it but bone and hunger. It folds itself to fit a gap - only the way the gap is too small: long and thin, tall and narrow, or down to a single tile - slowly, at twice the movement a step, and opens out again once there is room.` | data/passives/hollow_frame.tres |
| D5.12 | Mimicry † | description | `Does whatever your party did last: the last skill any of you used, turned on you - or on its own side, if it was meant for allies. It cannot copy Run, Slip Past or Study, and copies whatever came before them instead. Until one of you has done something it can copy, it waits. It opens no gates and needs none, so a copied spell is cast however deep a gate it calls for, and it can use anything it copies, whatever level your party learns it at. Whatever it copies is worked out from its Self, not the stat the skill would usually use.` | data/passives/mimicry.tres |
| D5.13 | Starving | description | `Each round it devours nothing, its blows gain +30% Output Efficiency, up to +100%. The next thing it devours ends it.` *(written today, not committed yet)* | data/passives/starving.tres |
| D5.14 | Vitality Devour | description | `Every hit that lands drains 10 maximum health from whoever it lands on, for the fight, and heals it by as much - never below a quarter of what they had. What it drains goes into its belly, and comes back when the belly is torn open.` | data/passives/vitality_devour.tres |

Yours:
- D5.1:
- D5.2:
- D5.3:
- D5.4:
- D5.5:
- D5.6:
- D5.7:
- D5.8:
- D5.9:
- D5.10:
- D5.11:
- D5.12:
- D5.13:
- D5.14:

### D6. Nobody holds it (dream blessings and others) (`data/passives/`)

| # | Name | Text | Now | Where |
|---|---|---|---|---|
| D6.1 | Blessing of Iron † | name | `Blessing of Iron` | data/passives/blessing_iron.tres |
| D6.2 | Blessing of Iron † | description | `Given in a dream, for one rehearsal: 10% Damage Mitigation from every hit.` | data/passives/blessing_iron.tres |
| D6.3 | Blessing of the Patient † | name | `Blessing of the Patient` | data/passives/blessing_patient.tres |
| D6.4 | Blessing of the Patient † | description | `Given in a dream, for one rehearsal: +15% Output Efficiency on a turn they have not moved.` | data/passives/blessing_patient.tres |
| D6.5 | Blessing of the Swift † | name | `Blessing of the Swift` | data/passives/blessing_swift.tres |
| D6.6 | Blessing of the Swift † | description | `Given in a dream, for one rehearsal: a tile further to walk every turn.` | data/passives/blessing_swift.tres |

Yours:
- D6.1:
- D6.2:
- D6.3:
- D6.4:
- D6.5:
- D6.6:

## E. Conditions

Each condition's name is in the Name column; its two-letter mark (`tag`), the word that flies up as it lands (`arrival_word`) and its description are rows.

### E1. Conditions (`data/conditions/`)

| # | Name | Text | Now | Where |
|---|---|---|---|---|
| E1.1 | Accused † | name | `Accused` | data/conditions/accused.tres |
| E1.2 | Accused † | tag | `Ac` | data/conditions/accused.tres |
| E1.3 | Accused † | description | `Accused before everybody: every blow on them has +15% Output Efficiency, until their next turn starts.` | data/conditions/accused.tres |
| E1.4 | Beckoned † | name | `Beckoned` | data/conditions/beckoned.tres |
| E1.5 | Beckoned † | tag | `Bk` | data/conditions/beckoned.tres |
| E1.6 | Beckoned † | description | `A light beckons: as their next turn starts they walk towards it as far as they can, and arrive off their guard.` | data/conditions/beckoned.tres |
| E1.7 | Blessed | tag | `Bs` | data/conditions/blessed.tres |
| E1.8 | Blessed | description | `In Alithia's grace: 10% Damage Mitigation.` | data/conditions/blessed.tres |
| E1.9 | Blessed | word that flies up | `Blessed` | data/conditions/blessed.tres |
| E1.10 | Blighted † | name | `Blighted` | data/conditions/blighted.tres |
| E1.11 | Blighted † | tag | `Bg` | data/conditions/blighted.tres |
| E1.12 | Blighted † | description | `Rotting where they stand: -10% Defense, and whatever mends them mends 50% less.` | data/conditions/blighted.tres |
| E1.13 | Blind | word that flies up | `Blinded!` | data/conditions/blind.tres |
| E1.14 | Blurred † | name | `Blurred` | data/conditions/blurred.tres |
| E1.15 | Blurred † | tag | `Br` | data/conditions/blurred.tres |
| E1.16 | Blurred † | description | `Hard to make out from afar: 20% Damage Mitigation against anything thrown or shot from more than a tile away, until their next turn starts.` | data/conditions/blurred.tres |
| E1.17 | Braced † | name | `Braced` | data/conditions/braced.tres |
| E1.18 | Braced † | tag | `Bc` | data/conditions/braced.tres |
| E1.19 | Braced † | description | `50% Damage Mitigation against the next blow, on its Physical and base-element damage (Fire, Water, Wind, Earth, Poison). Any other element of it lands in full.` *(changed 2026-12-06: Minor Forcefield wards only those parts)* | data/conditions/braced.tres |
| E1.20 | Bulwarked † | name | `Bulwarked` | data/conditions/bulwarked.tres |
| E1.21 | Bulwarked † | tag | `Bw` | data/conditions/bulwarked.tres |
| E1.22 | Bulwarked † | description | `Behind Enfina's guard: 10% Damage Mitigation.` | data/conditions/bulwarked.tres |
| E1.23 | Burden Shared † | name | `Burden Shared` | data/conditions/burden_shared.tres |
| E1.24 | Burden Shared † | tag | `Bd` | data/conditions/burden_shared.tres |
| E1.25 | Burden Shared † | description | `Whoever put this on them takes 50% of what would hurt them, and neither of their tethers frays for it.` | data/conditions/burden_shared.tres |
| E1.26 | Burn | word that flies up | `Burning!` | data/conditions/burn.tres |
| E1.27 | Called Out † | name | `Called Out` | data/conditions/called_out.tres |
| E1.28 | Called Out † | tag | `Cu` | data/conditions/called_out.tres |
| E1.29 | Called Out † | description | `Named out loud: the other side can see them, and aim at them, whatever hides them, until the one who called them out takes their next turn.` | data/conditions/called_out.tres |
| E1.30 | Called Out † | word that flies up | `Called out!` | data/conditions/called_out.tres |
| E1.31 | Calmed † | name | `Calmed` | data/conditions/calmed.tres |
| E1.32 | Calmed † | tag | `Cn` | data/conditions/calmed.tres |
| E1.33 | Calmed † | description | `Nothing frightens or confuses them while the tether holds.` | data/conditions/calmed.tres |
| E1.34 | Calmed † | word that flies up | `Calmed` | data/conditions/calmed.tres |
| E1.35 | Choking Ash † | name | `Choking Ash` | data/conditions/choking_ash.tres |
| E1.36 | Choking Ash † | description | `Ash in the throat and eyes: everything they do is less likely to land.` | data/conditions/choking_ash.tres |
| E1.37 | Choking Ash † | word that flies up | `Choking!` | data/conditions/choking_ash.tres |
| E1.38 | Clear-Sighted † | name | `Clear-Sighted` | data/conditions/clear_sighted.tres |
| E1.39 | Clear-Sighted † | tag | `Ce` | data/conditions/clear_sighted.tres |
| E1.40 | Clear-Sighted † | description | `They see in the dark, and see whoever is invisible or hidden.` | data/conditions/clear_sighted.tres |
| E1.41 | Clinging † | name | `Clinging` | data/conditions/clinging.tres |
| E1.42 | Clinging † | tag | `Cl` | data/conditions/clinging.tres |
| E1.43 | Clinging † | description | `They climb anywhere: walls, pillars and the floor above.` | data/conditions/clinging.tres |
| E1.44 | Compelled | tag | `Cm` | data/conditions/compelled.tres |
| E1.45 | Compelled | description | `Their next turn is not their own: they do as they were ordered, and nothing else.` | data/conditions/compelled.tres |
| E1.46 | Compelled | word that flies up | `Compelled!` | data/conditions/compelled.tres |
| E1.47 | Composed † | name | `Composed` | data/conditions/composed.tres |
| E1.48 | Composed † | tag | `Cs` | data/conditions/composed.tres |
| E1.49 | Composed † | description | `50% Damage Mitigation, and what gets through frays no tether of theirs.` | data/conditions/composed.tres |
| E1.50 | Confused | description | `Cannot tell friend from foe: goes for whoever is nearest, and does nothing else.` | data/conditions/confused.tres |
| E1.51 | Confused | word that flies up | `Confused!` | data/conditions/confused.tres |
| E1.52 | Corroded | tag | `Cd` | data/conditions/corroded.tres |
| E1.53 | Corroded | description | `Eaten at by something caustic: it burns a little every turn, and -10% Defense while it does.` | data/conditions/corroded.tres |
| E1.54 | Crippled † | name | `Crippled` | data/conditions/crippled.tres |
| E1.55 | Crippled † | tag | `Cp` | data/conditions/crippled.tres |
| E1.56 | Crippled † | description | `Its legs are broken. It cannot move again this fight.` | data/conditions/crippled.tres |
| E1.57 | Crystallised † | word that flies up | `Crystallised!` | data/conditions/crystallised.tres |
| E1.58 | Dazed † | name | `Dazed` | data/conditions/dazed.tres |
| E1.59 | Dazed † | description | `Reeling from the impact: two tiles less to walk, no secondary action and no reactions. They keep their main action.` | data/conditions/dazed.tres |
| E1.60 | Dazed † | word that flies up | `Dazed!` | data/conditions/dazed.tres |
| E1.61 | Deafened | description | `The bells still ringing in their ears: less likely to land anything, and too slow to react to anybody.` | data/conditions/deafened.tres |
| E1.62 | Deceived | tag | `Dc` | data/conditions/deceived.tres |
| E1.63 | Deceived | description | `Sure one of their own has sold them out: their next turn goes on the nearest of their own side.` | data/conditions/deceived.tres |
| E1.64 | Deeply Corroded † | name | `Deeply Corroded` | data/conditions/deeply_corroded.tres |
| E1.65 | Deeply Corroded † | tag | `DC` | data/conditions/deeply_corroded.tres |
| E1.66 | Deeply Corroded † | description | `Eaten through by something caustic: it burns a little every turn, and -20% Defense while it does.` | data/conditions/deeply_corroded.tres |
| E1.67 | Detecting Magic † | name | `Detecting Magic` | data/conditions/detecting_magic.tres |
| E1.68 | Detecting Magic † | tag | `DM` | data/conditions/detecting_magic.tres |
| E1.69 | Detecting Magic † | description | `The other side's unseen ground and unseen traps show to the whole party.` | data/conditions/detecting_magic.tres |
| E1.70 | Disarmed † | name | `Disarmed` | data/conditions/disarmed.tres |
| E1.71 | Disarmed † | description | `Their grip knocked loose: 50% Damage Mitigation against their next weapon attack.` | data/conditions/disarmed.tres |
| E1.72 | Distracted † | name | `Distracted` | data/conditions/distracted.tres |
| E1.73 | Distracted † | tag | `Ds` | data/conditions/distracted.tres |
| E1.74 | Distracted † | description | `They heard something: as their next turn starts they walk towards it as far as they can, then carry on.` | data/conditions/distracted.tres |
| E1.75 | Dread | tag | `Dr` | data/conditions/dread.tres |
| E1.76 | Dread | description | `Their worst fear, walking beside them: psychic damage as each turn starts, for as long as it is held.` | data/conditions/dread.tres |
| E1.77 | Exposed † | name | `Exposed` | data/conditions/exposed.tres |
| E1.78 | Exposed † | tag | `Ex` | data/conditions/exposed.tres |
| E1.79 | Exposed † | description | `Turned their back on a champion standing close: that champion has +20% Output Efficiency against them until their next turn starts.` | data/conditions/exposed.tres |
| E1.80 | Fear | word that flies up | `Afraid!` | data/conditions/fear.tres |
| E1.81 | Forgotten † | name | `Forgotten` | data/conditions/forgotten.tres |
| E1.82 | Forgotten † | tag | `FM` | data/conditions/forgotten.tres |
| E1.83 | Forgotten † | description | `Lethe has touched them: one of their own moves is gone from them while this lasts. It comes back when it ends.` | data/conditions/forgotten.tres |
| E1.84 | Forgotten † | word that flies up | `Forgotten!` | data/conditions/forgotten.tres |
| E1.85 | Fortified † | name | `Fortified` | data/conditions/fortified.tres |
| E1.86 | Fortified † | tag | `Fo` | data/conditions/fortified.tres |
| E1.87 | Fortified † | description | `Within Enfina's reach: 10% Damage Mitigation.` | data/conditions/fortified.tres |
| E1.88 | Frozen | word that flies up | `Frozen!` | data/conditions/frozen.tres |
| E1.89 | Grand Design † | name | `Grand Design` | data/conditions/grand_design.tres |
| E1.90 | Grand Design † | tag | `Gd` | data/conditions/grand_design.tres |
| E1.91 | Grand Design † | description | `Every gate open at once: this turn his spells cost no gate, and casting one leaves his action for another.` | data/conditions/grand_design.tres |
| E1.92 | Grappled † | name | `Grappled` | data/conditions/grappled.tres |
| E1.93 | Grappled † | tag | `Gp` | data/conditions/grappled.tres |
| E1.94 | Grappled † | description | `Held fast by whoever grabbed them: no moving until they break free, which takes their main action. Teleported, shoved or thrown - either of them - and the grip is gone; so it is if whoever holds them is not beside them any more.` | data/conditions/grappled.tres |
| E1.95 | Grappled † | word that flies up | `Grappled!` | data/conditions/grappled.tres |
| E1.96 | Hesitating | description | `Talked into standing down: they lose their next turn - unless somebody hurts them first.` | data/conditions/hesitating.tres |
| E1.97 | In Darkness † | name | `In Darkness` | data/conditions/in_darkness.tres |
| E1.98 | In Darkness † | tag | `Dk` | data/conditions/in_darkness.tres |
| E1.99 | In Darkness † | description | `Standing in the dark: invisible to whoever cannot see in it, until they act against the other side.` | data/conditions/in_darkness.tres |
| E1.100 | Looks Dead † | name | `Looks Dead` | data/conditions/looks_dead.tres |
| E1.101 | Looks Dead † | tag | `Ld` | data/conditions/looks_dead.tres |
| E1.102 | Looks Dead † | description | `To the other side they have fallen: nobody aims at them. Anything they do gives it away, a step included.` | data/conditions/looks_dead.tres |
| E1.103 | Marked by Flame † | name | `Marked by Flame` | data/conditions/marked_by_flame.tres |
| E1.104 | Marked by Flame † | description | `The idol's flame clings to them: they cannot hide or go invisible, and the dark does not take them. Dispel Magic ends it.` | data/conditions/marked_by_flame.tres |
| E1.105 | Marked by Flame † | word that flies up | `Marked!` | data/conditions/marked_by_flame.tres |
| E1.106 | Mirage | tag | `Mi` | data/conditions/mirage.tres |
| E1.107 | Mirage | description | `Cloaked in illusions: 25% Damage Mitigation, and one blow in four misses outright, while they stand in the mirage.` | data/conditions/mirage.tres |
| E1.108 | Off Guard | tag | `Og` | data/conditions/off_guard.tres |
| E1.109 | Off Guard | description | `Drawn after a light, and off their guard: no reactions until their next turn starts.` | data/conditions/off_guard.tres |
| E1.110 | Off Guard | word that flies up | `Off guard!` | data/conditions/off_guard.tres |
| E1.111 | Phantom Body | tag | `Ph` | data/conditions/phantom_body.tres |
| E1.112 | Phantom Body | description | `An image laid over them: the next attack that would hit them strikes it instead, and misses.` | data/conditions/phantom_body.tres |
| E1.113 | Phantom Wound † | name | `Phantom Wound` | data/conditions/phantom_wound.tres |
| E1.114 | Phantom Wound † | tag | `Pw` | data/conditions/phantom_wound.tres |
| E1.115 | Phantom Wound † | description | `A psychic wound they believe in, each turn. They weigh it again as each turn starts, with more doubt every time, and stop believing once their Mindfulness beats the caster's.` | data/conditions/phantom_wound.tres |
| E1.116 | Poisoned | word that flies up | `Poisoned!` | data/conditions/poisoned.tres |
| E1.117 | Prone | description | `Lying flat: 50% Damage Mitigation against ranged moves and areas, but melee against them has +100% Output Efficiency. Going down costs nothing; getting up takes half their movement, and until then they do not walk.` | data/conditions/prone.tres |
| E1.118 | Recanted | tag | `Rc` | data/conditions/recanted.tres |
| E1.119 | Recanted | description | `The future that was read of them will not happen: they lose their next turn.` | data/conditions/recanted.tres |
| E1.120 | Reeling † | name | `Reeling` | data/conditions/reeling.tres |
| E1.121 | Reeling † | tag | `Re` | data/conditions/reeling.tres |
| E1.122 | Reeling † | description | `Staggered, but keeping its turn: every blow on it has +50% Output Efficiency (or as much as its stagger bar says) until whoever staggered it acts again. Its stagger bar fills again after that.` | data/conditions/reeling.tres |
| E1.123 | Reeling † | word that flies up | `Staggered!` | data/conditions/reeling.tres |
| E1.124 | Reflected † | name | `Reflected` | data/conditions/reflected.tres |
| E1.125 | Reflected † | tag | `Rf` | data/conditions/reflected.tres |
| E1.126 | Reflected † | description | `Inside a reflection of the world: invisible to the other side while they stay in it. Acting against an enemy gives them away until their next turn starts.` | data/conditions/reflected.tres |
| E1.127 | Reflections | tag | `Rl` | data/conditions/reflections.tres |
| E1.128 | Reflections | description | `Copies stand where they stand: a blow at them alone strikes one instead, and it shatters.` | data/conditions/reflections.tres |
| E1.129 | Riding † | name | `Riding` | data/conditions/riding.tres |
| E1.130 | Riding † | description | `Up on somebody enormous: carried wherever they go, out of everybody's reach, and every blow on them lands, with +25% Output Efficiency. No walking until they climb down or are thrown off.` | data/conditions/riding.tres |
| E1.131 | Sanctified † | name | `Sanctified` | data/conditions/sanctified.tres |
| E1.132 | Sanctified † | tag | `Sa` | data/conditions/sanctified.tres |
| E1.133 | Sanctified † | description | `Standing in a sanctuary of light: 15% Damage Mitigation, and one attack in four strikes a copy of them and misses.` | data/conditions/sanctified.tres |
| E1.134 | Scented † | name | `Scented` | data/conditions/scented.tres |
| E1.135 | Scented † | tag | `Sc` | data/conditions/scented.tres |
| E1.136 | Scented † | description | `The glutton has their scent: it is coming for them next, to get hold of them - and what it holds, it swallows. Cleanse washes it off.` | data/conditions/scented.tres |
| E1.137 | Shared Fire † | name | `Shared Fire` | data/conditions/shared_fire.tres |
| E1.138 | Shared Fire † | tag | `Sf` | data/conditions/shared_fire.tres |
| E1.139 | Shared Fire † | description | `Two tiles further, on a fire somebody else is paying for.` | data/conditions/shared_fire.tres |
| E1.140 | Shared Fire † | word that flies up | `Shared fire` | data/conditions/shared_fire.tres |
| E1.141 | Sheltered † | name | `Sheltered` | data/conditions/sheltered.tres |
| E1.142 | Sheltered † | tag | `Sh` | data/conditions/sheltered.tres |
| E1.143 | Sheltered † | description | `Healed and steadied: 20% Damage Mitigation until their next turn starts.` | data/conditions/sheltered.tres |
| E1.144 | Silenced † | name | `Silenced` | data/conditions/silenced.tres |
| E1.145 | Silenced † | tag | `Si` | data/conditions/silenced.tres |
| E1.146 | Silenced † | description | `Standing where no spell can be cast.` | data/conditions/silenced.tres |
| E1.147 | Silenced † | word that flies up | `Silenced!` | data/conditions/silenced.tres |
| E1.148 | Snared † | name | `Snared` | data/conditions/snared.tres |
| E1.149 | Snared † | tag | `Sn` | data/conditions/snared.tres |
| E1.150 | Snared † | description | `Caught in a trap: cannot walk until it lets go.` | data/conditions/snared.tres |
| E1.151 | Snared † | word that flies up | `Snared!` | data/conditions/snared.tres |
| E1.152 | Soaked † | name | `Soaked` | data/conditions/soaked.tres |
| E1.153 | Soaked † | tag | `Sk` | data/conditions/soaked.tres |
| E1.154 | Soaked † | description | `Wet through from the rain: ice and lightning have +25% Output Efficiency against them, and Frozen holds a turn longer. It dries off two turns out of the rain.` | data/conditions/soaked.tres |
| E1.155 | Soaked † | word that flies up | `Soaked` | data/conditions/soaked.tres |
| E1.156 | Soothed † | name | `Soothed` | data/conditions/soothed.tres |
| E1.157 | Soothed † | tag | `So` | data/conditions/soothed.tres |
| E1.158 | Soothed † | description | `Alithia's grace mends 5% of their health as each turn starts.` | data/conditions/soothed.tres |
| E1.159 | Staggered | tag | `Sg` | data/conditions/staggered.tres |
| E1.160 | Staggered | description | `Reeling from a full stagger bar: loses their turn, and every blow on them has +50% Output Efficiency until it is over (or as much as their stagger bar says).` | data/conditions/staggered.tres |
| E1.161 | Staggered | word that flies up | `Staggered!` | data/conditions/staggered.tres |
| E1.162 | Stunned † | word that flies up | `Stunned!` | data/conditions/stunned.tres |
| E1.163 | Caught off guard † | name | `Caught off guard` | data/conditions/surprised.tres |
| E1.164 | Caught off guard † | description | `Ambushed before they knew anybody was there: loses their first turn.` | data/conditions/surprised.tres |
| E1.165 | Caught off guard † | word that flies up | `Caught off guard!` | data/conditions/surprised.tres |
| E1.166 | Swallowed † | name | `Swallowed` | data/conditions/swallowed.tres |
| E1.167 | Swallowed † | tag | `Sw` | data/conditions/swallowed.tres |
| E1.168 | Swallowed † | description | `Inside the glutton, being digested: acid every turn, no moving, and nothing to hit but the belly around them. Out alive if its Belly Hole is torn open, if it is staggered, or if it falls - dead, if it digests them first.` | data/conditions/swallowed.tres |
| E1.169 | Unafraid † | name | `Unafraid` | data/conditions/unafraid.tres |
| E1.170 | Unafraid † | tag | `Un` | data/conditions/unafraid.tres |
| E1.171 | Unafraid † | description | `Immune to Fear.` | data/conditions/unafraid.tres |
| E1.172 | Veiled † | name | `Veiled` | data/conditions/veiled.tres |
| E1.173 | Veiled † | tag | `Ve` | data/conditions/veiled.tres |
| E1.174 | Veiled † | description | `A veil of mercy over them: 15% Damage Mitigation against the next blow, and the veil goes with it.` | data/conditions/veiled.tres |
| E1.175 | Windswept | word that flies up | `Windswept!` | data/conditions/windswept.tres |
| E1.176 | Withered † | name | `Withered` | data/conditions/withered.tres |
| E1.177 | Withered † | tag | `Wt` | data/conditions/withered.tres |
| E1.178 | Withered † | description | `Nothing can mend them until their next turn.` | data/conditions/withered.tres |
| E1.179 | Withered † | word that flies up | `Withered` | data/conditions/withered.tres |

Yours:
- E1.1:
- E1.2:
- E1.3:
- E1.4:
- E1.5:
- E1.6:
- E1.7:
- E1.8:
- E1.9:
- E1.10:
- E1.11:
- E1.12:
- E1.13:
- E1.14:
- E1.15:
- E1.16:
- E1.17:
- E1.18:
- E1.19:
- E1.20:
- E1.21:
- E1.22:
- E1.23:
- E1.24:
- E1.25:
- E1.26:
- E1.27:
- E1.28:
- E1.29:
- E1.30:
- E1.31:
- E1.32:
- E1.33:
- E1.34:
- E1.35:
- E1.36:
- E1.37:
- E1.38:
- E1.39:
- E1.40:
- E1.41:
- E1.42:
- E1.43:
- E1.44:
- E1.45:
- E1.46:
- E1.47:
- E1.48:
- E1.49:
- E1.50:
- E1.51:
- E1.52:
- E1.53:
- E1.54:
- E1.55:
- E1.56:
- E1.57:
- E1.58:
- E1.59:
- E1.60:
- E1.61:
- E1.62:
- E1.63:
- E1.64:
- E1.65:
- E1.66:
- E1.67:
- E1.68:
- E1.69:
- E1.70:
- E1.71:
- E1.72:
- E1.73:
- E1.74:
- E1.75:
- E1.76:
- E1.77:
- E1.78:
- E1.79:
- E1.80:
- E1.81:
- E1.82:
- E1.83:
- E1.84:
- E1.85:
- E1.86:
- E1.87:
- E1.88:
- E1.89:
- E1.90:
- E1.91:
- E1.92:
- E1.93:
- E1.94:
- E1.95:
- E1.96:
- E1.97:
- E1.98:
- E1.99:
- E1.100:
- E1.101:
- E1.102:
- E1.103:
- E1.104:
- E1.105:
- E1.106:
- E1.107:
- E1.108:
- E1.109:
- E1.110:
- E1.111:
- E1.112:
- E1.113:
- E1.114:
- E1.115:
- E1.116:
- E1.117:
- E1.118:
- E1.119:
- E1.120:
- E1.121:
- E1.122:
- E1.123:
- E1.124:
- E1.125:
- E1.126:
- E1.127:
- E1.128:
- E1.129:
- E1.130:
- E1.131:
- E1.132:
- E1.133:
- E1.134:
- E1.135:
- E1.136:
- E1.137:
- E1.138:
- E1.139:
- E1.140:
- E1.141:
- E1.142:
- E1.143:
- E1.144:
- E1.145:
- E1.146:
- E1.147:
- E1.148:
- E1.149:
- E1.150:
- E1.151:
- E1.152:
- E1.153:
- E1.154:
- E1.155:
- E1.156:
- E1.157:
- E1.158:
- E1.159:
- E1.160:
- E1.161:
- E1.162:
- E1.163:
- E1.164:
- E1.165:
- E1.166:
- E1.167:
- E1.168:
- E1.169:
- E1.170:
- E1.171:
- E1.172:
- E1.173:
- E1.174:
- E1.175:
- E1.176:
- E1.177:
- E1.178:
- E1.179:

## F. Paths

A path's description, and the passives written inside its file (their names are rows too).

### F1. Enfina's paths (`data/subclasses/`)

| # | Name | Text | Now | Where |
|---|---|---|---|---|
| F1.1 | Juggernaut | passive name | `Immovable` | data/subclasses/juggernaut.tres (inside: PassiveDefinition "Immovable") |
| F1.2 | Immovable | description | `10% Damage Mitigation from every hit, and nothing shoves or pulls her anywhere.` | data/subclasses/juggernaut.tres (inside: PassiveDefinition "Immovable") |
| F1.3 | Juggernaut | passive name | `Tremor` | data/subclasses/juggernaut.tres (inside: PassiveDefinition "Tremor") |
| F1.4 | Tremor † | description | `Every hit of hers also hits everybody beside whoever it lands on for 50%, and shoves them all a tile - into something solid, they are dazed. Then she steps a tile after whoever she hit, free.` | data/subclasses/juggernaut.tres (inside: PassiveDefinition "Tremor") |
| F1.5 | Juggernaut | description | `The immovable. Enfina drags them in, cuts their legs from under them and pins them where they stand - and nothing moves her.` | data/subclasses/juggernaut.tres |
| F1.6 | Vanguard | passive name | `Adrenaline` | data/subclasses/vanguard.tres (inside: PassiveDefinition "Adrenaline") |
| F1.7 | Adrenaline † | description | `While she is burning, her hits have +30% Output Efficiency, and set whoever they land on burning too.` | data/subclasses/vanguard.tres (inside: PassiveDefinition "Adrenaline") |
| F1.8 | Vanguard | passive name | `Leading Charge` | data/subclasses/vanguard.tres (inside: PassiveDefinition "Leading Charge") |
| F1.9 | Leading Charge | description | `After walking three tiles or more in a turn, her next hit that turn has +20% Output Efficiency.` | data/subclasses/vanguard.tres (inside: PassiveDefinition "Leading Charge") |
| F1.10 | Vanguard | passive name | `Firebrand` | data/subclasses/vanguard.tres (inside: PassiveDefinition "Firebrand") |
| F1.11 | Firebrand † | description | `Whoever her Breakthrough drives aside catches fire, and so does anybody of the other side her splinters hit.` | data/subclasses/vanguard.tres (inside: PassiveDefinition "Firebrand") |
| F1.12 | Vanguard | passive name | `Unstoppable` | data/subclasses/vanguard.tres (inside: PassiveDefinition "Unstoppable") |
| F1.13 | Unstoppable † | description | `Nothing slows her, roots her or holds her: her movement is never less than her own, and nobody can get a grip on her.` | data/subclasses/vanguard.tres (inside: PassiveDefinition "Unstoppable") |
| F1.14 | Vanguard | passive name | `Rampage` | data/subclasses/vanguard.tres (inside: PassiveDefinition "Rampage") |
| F1.15 | Rampage † | description | `Felling somebody on her own turn gives her main action back, and three more tiles of movement - one after another, while they keep falling.` | data/subclasses/vanguard.tres (inside: PassiveDefinition "Rampage") |
| F1.16 | Vanguard | description | `The charge. Enfina burns, runs at them and does not stop: harder after a charge, setting alight whoever she drives aside, through everything that would hold her, and on from one fallen to the next.` | data/subclasses/vanguard.tres |
| F1.17 | Warden of Cover | passive name | `Covering Stance` | data/subclasses/warden_of_cover.tres (inside: PassiveDefinition "Covering Stance") |
| F1.18 | Covering Stance † | description | `Her Guard covers the allies beside her too.` | data/subclasses/warden_of_cover.tres (inside: PassiveDefinition "Covering Stance") |
| F1.19 | Warden of Cover | passive name | `Hold the Line` | data/subclasses/warden_of_cover.tres (inside: PassiveDefinition "Hold the Line") |
| F1.20 | Hold the Line † | description | `Allies inside her Bulwark cannot be shoved or pulled.` | data/subclasses/warden_of_cover.tres (inside: PassiveDefinition "Hold the Line") |
| F1.21 | Warden of Cover | passive name | `Interceptor` | data/subclasses/warden_of_cover.tres (inside: PassiveDefinition "Interceptor") |
| F1.22 | Interceptor † | description | `Her Step In reaches an ally 3 tiles away, burning or not, and running to them costs her none of her next walk.` | data/subclasses/warden_of_cover.tres (inside: PassiveDefinition "Interceptor") |
| F1.23 | Warden of Cover | passive name | `Last Wall` | data/subclasses/warden_of_cover.tres (inside: PassiveDefinition "Last Wall") |
| F1.24 | Last Wall † | description | `While she stands, no blow fells an ally within two tiles of her: it stops at one point of health, and the rest of it lands on her.` | data/subclasses/warden_of_cover.tres (inside: PassiveDefinition "Last Wall") |
| F1.25 | Warden of Cover | description | `The protector. Enfina stands between her friends and harm - frightening it back, running to them when it comes, guarding them as she guards herself, and taking what gets through.` | data/subclasses/warden_of_cover.tres |

Yours:
- F1.1:
- F1.2:
- F1.3:
- F1.4:
- F1.5:
- F1.6:
- F1.7:
- F1.8:
- F1.9:
- F1.10:
- F1.11:
- F1.12:
- F1.13:
- F1.14:
- F1.15:
- F1.16:
- F1.17:
- F1.18:
- F1.19:
- F1.20:
- F1.21:
- F1.22:
- F1.23:
- F1.24:
- F1.25:

### F2. Cyrus's paths (`data/subclasses/`)

| # | Name | Text | Now | Where |
|---|---|---|---|---|
| F2.1 | Saboteur | passive name | `Kip-Up` | data/subclasses/saboteur.tres (inside: PassiveDefinition "Kip-Up") |
| F2.2 | Kip-Up † | description | `Back on his feet in one move: getting up from prone takes none of his movement.` | data/subclasses/saboteur.tres (inside: PassiveDefinition "Kip-Up") |
| F2.3 | Saboteur | passive name | `Overload` | data/subclasses/saboteur.tres (inside: PassiveDefinition "Overload") |
| F2.4 | Overload † | description | `A Gun hit of his - any load - makes each of his lingering conditions on the target tick once more, there and then.` | data/subclasses/saboteur.tres (inside: PassiveDefinition "Overload") |
| F2.5 | Saboteur | passive name | `Contagion` | data/subclasses/saboteur.tres (inside: PassiveDefinition "Contagion") |
| F2.6 | Contagion † | description | `As each of their turns starts, whatever he put on somebody spreads to everybody of their side beside them - as strong, and as long, as it began.` | data/subclasses/saboteur.tres (inside: PassiveDefinition "Contagion") |
| F2.7 | Saboteur | description | `The ammunition. Cyrus loads rounds that chill and corrode, fires two at once, sets off what is already burning in them - and lets it spread.` | data/subclasses/saboteur.tres |
| F2.8 | Skirmisher | passive name | `Riposte Step` | data/subclasses/skirmisher.tres (inside: PassiveDefinition "Riposte Step") |
| F2.9 | Riposte Step † | description | `After a Rapier strike lands, Cyrus can step up to two tiles away in a straight line - in whichever direction he likes - and nothing can react to it.` | data/subclasses/skirmisher.tres (inside: PassiveDefinition "Riposte Step") |
| F2.10 | Skirmisher | passive name | `Flanker` | data/subclasses/skirmisher.tres (inside: PassiveDefinition "Flanker") |
| F2.11 | Flanker † | description | `His Rapier has +25% Output Efficiency on anybody standing beside one of his allies.` | data/subclasses/skirmisher.tres (inside: PassiveDefinition "Flanker") |
| F2.12 | Skirmisher | passive name | `Ambush Strike` | data/subclasses/skirmisher.tres (inside: PassiveDefinition "Ambush Strike") |
| F2.13 | Ambush Strike † | description | `His first hit on each enemy in a fight - with anything - has +100% Output Efficiency.` | data/subclasses/skirmisher.tres (inside: PassiveDefinition "Ambush Strike") |
| F2.14 | Skirmisher | passive name | `Afterimage` | data/subclasses/skirmisher.tres (inside: PassiveDefinition "Afterimage") |
| F2.15 | Afterimage † | description | `While he is in cover, the first attack at him each round strikes an afterimage and misses.` | data/subclasses/skirmisher.tres (inside: PassiveDefinition "Afterimage") |
| F2.16 | Skirmisher | passive name | `Thousand Cuts` | data/subclasses/skirmisher.tres (inside: PassiveDefinition "Thousand Cuts") |
| F2.17 | Thousand Cuts † | description | `The Rapier is his secondary action as well as a main one, and each Rapier strike after the first in a turn has +25% Output Efficiency.` | data/subclasses/skirmisher.tres (inside: PassiveDefinition "Thousand Cuts") |
| F2.18 | Skirmisher | description | `The rapier. Cyrus strikes first, from the flank, and is gone before it can be answered - and is never quite where the blow lands.` | data/subclasses/skirmisher.tres |
| F2.19 | Trapper | passive name | `Bombardier's Kit` | data/subclasses/trapper.tres (inside: PassiveDefinition "Bombardier's Kit") |
| F2.20 | Bombardier's Kit † | description | `A Small Bomb to hand, free, once a short rest - on top of whatever is in his bag. And Steal reaches three tiles further.` | data/subclasses/trapper.tres (inside: PassiveDefinition "Bombardier's Kit") |
| F2.21 | Trapper | passive name | `Field of Traps` | data/subclasses/trapper.tres (inside: PassiveDefinition "Field of Traps") |
| F2.22 | Field of Traps † | description | `Two traps set at once, and setting one - Snare or Tripwire - is a secondary action as well as a main one.` | data/subclasses/trapper.tres (inside: PassiveDefinition "Field of Traps") |
| F2.23 | Trapper | passive name | `Grand Snare` | data/subclasses/trapper.tres (inside: PassiveDefinition "Grand Snare") |
| F2.24 | Grand Snare † | description | `He has +25% Output Efficiency against anybody held fast by one of his traps.` | data/subclasses/trapper.tres (inside: PassiveDefinition "Grand Snare") |
| F2.25 | Trapper | description | `Bombs and traps. Cyrus never fights a fight that is not already rigged: a bomb in hand, the ground set under them, and whoever walks into it held there.` | data/subclasses/trapper.tres |

Yours:
- F2.1:
- F2.2:
- F2.3:
- F2.4:
- F2.5:
- F2.6:
- F2.7:
- F2.8:
- F2.9:
- F2.10:
- F2.11:
- F2.12:
- F2.13:
- F2.14:
- F2.15:
- F2.16:
- F2.17:
- F2.18:
- F2.19:
- F2.20:
- F2.21:
- F2.22:
- F2.23:
- F2.24:
- F2.25:

### F3. Alithia's paths (`data/subclasses/`)

| # | Name | Text | Now | Where |
|---|---|---|---|---|
| F3.1 | Battle Chaplain | passive name | `Righteous` | data/subclasses/battle_chaplain.tres (inside: PassiveDefinition "Righteous") |
| F3.2 | Righteous † | description | `Her damaging spells heal the most hurt of her side within two tiles of her for 20% of the damage they did.` | data/subclasses/battle_chaplain.tres (inside: PassiveDefinition "Righteous") |
| F3.3 | Battle Chaplain | passive name | `Crusade` | data/subclasses/battle_chaplain.tres (inside: PassiveDefinition "Crusade") |
| F3.4 | Crusade † | description | `Allies within two tiles of her have +15% Output Efficiency.` | data/subclasses/battle_chaplain.tres (inside: PassiveDefinition "Crusade") |
| F3.5 | Battle Chaplain | description | `Holy weapons. Alithia takes the fight to them with spear, sweep and hammer of light - and what she deals, her friends are mended by.` | data/subclasses/battle_chaplain.tres |
| F3.6 | Illusory Shepherd | passive name | `Veil of Mercy I` | data/subclasses/illusory_shepherd.tres (inside: PassiveDefinition "Veil of Mercy I") |
| F3.7 | Veil of Mercy I | description | `Whoever she heals is veiled: 15% Damage Mitigation against the next blow on them.` | data/subclasses/illusory_shepherd.tres (inside: PassiveDefinition "Veil of Mercy I") |
| F3.8 | Illusory Shepherd | passive name | `Veil of Mercy II` | data/subclasses/illusory_shepherd.tres (inside: PassiveDefinition "Veil of Mercy II") |
| F3.9 | Veil of Mercy II | description | `Whoever she heals is veiled - 15% Damage Mitigation against the next blow on them - and blurred: 20% Damage Mitigation against anything thrown or shot from more than a tile away, until their next turn.` | data/subclasses/illusory_shepherd.tres (inside: PassiveDefinition "Veil of Mercy II") |
| F3.10 | Illusory Shepherd | passive name | `Guiding Phantasm` | data/subclasses/illusory_shepherd.tres (inside: PassiveDefinition "Guiding Phantasm") |
| F3.11 | Guiding Phantasm | description | `An image goes ahead of whoever she heals, showing them the way: two more tiles of movement until the end of their next turn.` | data/subclasses/illusory_shepherd.tres (inside: PassiveDefinition "Guiding Phantasm") |
| F3.12 | Illusory Shepherd | passive name | `Veil of Mercy III` | data/subclasses/illusory_shepherd.tres (inside: PassiveDefinition "Veil of Mercy III") |
| F3.13 | Veil of Mercy III | description | `Whoever she heals is veiled and blurred, and her heals leave a shield of light too: 20% of their health on top of it, for two of their turns.` | data/subclasses/illusory_shepherd.tres (inside: PassiveDefinition "Veil of Mercy III") |
| F3.14 | Illusory Shepherd | passive name | `Illusory Guardian` | data/subclasses/illusory_shepherd.tres (inside: PassiveDefinition "Illusory Guardian") |
| F3.15 | Illusory Guardian | description | `While she stands, the first blow each of her side takes in a fight finds only an illusion of them, and misses.` | data/subclasses/illusory_shepherd.tres (inside: PassiveDefinition "Illusory Guardian") |
| F3.16 | Illusory Shepherd | description | `Protective illusions. Alithia makes cover where there is none, lays phantoms over her friends and fills the field with false targets - and her heals leave a veil behind.` | data/subclasses/illusory_shepherd.tres |
| F3.17 | Inquisitor | passive name | `Inquest` | data/subclasses/inquisitor.tres (inside: PassiveDefinition "Inquest") |
| F3.18 | Inquest † | description | `Reading somebody's next turn studies them too, the way Study does: what they are weak to, and what they are made of.` | data/subclasses/inquisitor.tres (inside: PassiveDefinition "Inquest") |
| F3.19 | Inquisitor | passive name | `Sentence` | data/subclasses/inquisitor.tres (inside: PassiveDefinition "Sentence") |
| F3.20 | Sentence † | description | `Her hits have +25% Output Efficiency on anybody whose next turn she has read.` | data/subclasses/inquisitor.tres (inside: PassiveDefinition "Sentence") |
| F3.21 | Inquisitor | passive name | `Final Judgment` | data/subclasses/inquisitor.tres (inside: PassiveDefinition "Final Judgment") |
| F3.22 | Final Judgment † | description | `Her Judgment goes through all of their Defense, not 50%, on anybody whose next turn she has read.` | data/subclasses/inquisitor.tres (inside: PassiveDefinition "Final Judgment") |
| F3.23 | Inquisitor | description | `Reading them. Alithia sees what they will do, says so before everybody - and passes sentence on it, or simply forbids it.` | data/subclasses/inquisitor.tres |

Yours:
- F3.1:
- F3.2:
- F3.3:
- F3.4:
- F3.5:
- F3.6:
- F3.7:
- F3.8:
- F3.9:
- F3.10:
- F3.11:
- F3.12:
- F3.13:
- F3.14:
- F3.15:
- F3.16:
- F3.17:
- F3.18:
- F3.19:
- F3.20:
- F3.21:
- F3.22:
- F3.23:

### F4. Prometheus's paths (`data/subclasses/`)

| # | Name | Text | Now | Where |
|---|---|---|---|---|
| F4.1 | Elemental Conductor | passive name | `Overcharge` | data/subclasses/elemental_conductor.tres (inside: PassiveDefinition "Overcharge") |
| F4.2 | Overcharge † | description | `Amplify a spell by casting it through a deeper gate - +50% Output Efficiency for each gate deeper. Once a short rest he can do it without spending the deeper gate.` | data/subclasses/elemental_conductor.tres (inside: PassiveDefinition "Overcharge") |
| F4.3 | Elemental Conductor | passive name | `Chain` | data/subclasses/elemental_conductor.tres (inside: PassiveDefinition "Chain") |
| F4.4 | Chain | description | `His fire and lightning spells leap from whoever they hit to one more of the other side within two tiles, for 50% of the damage.` | data/subclasses/elemental_conductor.tres (inside: PassiveDefinition "Chain") |
| F4.5 | Elemental Conductor | passive name | `Resonance` | data/subclasses/elemental_conductor.tres (inside: PassiveDefinition "Resonance") |
| F4.6 | Resonance † | description | `A spell of another element than his last one has +15% Output Efficiency.` | data/subclasses/elemental_conductor.tres (inside: PassiveDefinition "Resonance") |
| F4.7 | Elemental Conductor | passive name | `Deep Current` | data/subclasses/elemental_conductor.tres (inside: PassiveDefinition "Deep Current") |
| F4.8 | Deep Current † | description | `One more Overcharge a short rest that spends no deeper gate - two in all.` | data/subclasses/elemental_conductor.tres (inside: PassiveDefinition "Deep Current") |
| F4.9 | Elemental Conductor | passive name | `Conduit` | data/subclasses/elemental_conductor.tres (inside: PassiveDefinition "Conduit") |
| F4.10 | Conduit † | description | `Once a short rest, a spell through the deepest gate open to him comes through twice.` | data/subclasses/elemental_conductor.tres (inside: PassiveDefinition "Conduit") |
| F4.11 | Elemental Conductor | description | `The overcharge. Prometheus pushes every spell past where it should stop: through deeper gates, from one enemy to the next, and once, twice over.` | data/subclasses/elemental_conductor.tres |
| F4.12 | Elemental Tactician | passive name | `Ward` | data/subclasses/elemental_tactician.tres (inside: PassiveDefinition "Ward") |
| F4.13 | Ward † | description | `Reaction: when an ally within five tiles - or Prometheus himself - is about to be hit, give them 40% Damage Mitigation against it.` | data/subclasses/elemental_tactician.tres (inside: PassiveDefinition "Ward") |
| F4.14 | Elemental Tactician | passive name | `Bulwark Weave` | data/subclasses/elemental_tactician.tres (inside: PassiveDefinition "Bulwark Weave") |
| F4.15 | Bulwark Weave † | description | `A spell of his landing on an ally leaves them overhealed: extra health, taken first, gone by the end of the fight.` | data/subclasses/elemental_tactician.tres (inside: PassiveDefinition "Bulwark Weave") |
| F4.16 | Elemental Tactician | passive name | `Battlefield Control` | data/subclasses/elemental_tactician.tres (inside: PassiveDefinition "Battlefield Control") |
| F4.17 | Battlefield Control † | description | `His roots and slows last a turn longer, and his shoves go a tile further.` | data/subclasses/elemental_tactician.tres (inside: PassiveDefinition "Battlefield Control") |
| F4.18 | Elemental Tactician | passive name | `Shared Ward` | data/subclasses/elemental_tactician.tres (inside: PassiveDefinition "Shared Ward") |
| F4.19 | Shared Ward † | description | `He can Ward twice a round.` | data/subclasses/elemental_tactician.tres (inside: PassiveDefinition "Shared Ward") |
| F4.20 | Elemental Tactician | description | `The ward. Prometheus shapes the fight rather than ending it: shielding his friends, holding his enemies where he wants them - and, once, opening every gate at once.` | data/subclasses/elemental_tactician.tres |
| F4.21 | Elemental Vanguard | passive name | `Fleet Blade` | data/subclasses/elemental_vanguard.tres (inside: PassiveDefinition "Fleet Blade") |
| F4.22 | Fleet Blade † | description | `Light on his feet: two more tiles of movement - and he can Slip Past as a secondary action as well as a main one.` | data/subclasses/elemental_vanguard.tres (inside: PassiveDefinition "Fleet Blade") |
| F4.23 | Elemental Vanguard | passive name | `Spellstrike` | data/subclasses/elemental_vanguard.tres (inside: PassiveDefinition "Spellstrike") |
| F4.24 | Spellstrike † | description | `An Edge that lands strikes again with its element - his cantrip of it, x0.7 - and costs nothing more.` | data/subclasses/elemental_vanguard.tres (inside: PassiveDefinition "Spellstrike") |
| F4.25 | Elemental Vanguard | passive name | `Elemental Armour` | data/subclasses/elemental_vanguard.tres (inside: PassiveDefinition "Elemental Armour") |
| F4.26 | Elemental Armour † | description | `Wrapped in what he last struck with: 20% Damage Mitigation against that element.` | data/subclasses/elemental_vanguard.tres (inside: PassiveDefinition "Elemental Armour") |
| F4.27 | Elemental Vanguard | passive name | `Avatar` | data/subclasses/elemental_vanguard.tres (inside: PassiveDefinition "Avatar") |
| F4.28 | Avatar † | description | `His Edges have +50% Output Efficiency.` | data/subclasses/elemental_vanguard.tres (inside: PassiveDefinition "Avatar") |
| F4.29 | Elemental Vanguard | description | `The blade. Prometheus closes in, quick on his feet, and fights with swords of fire, ice, storm and stone - each blow a spell.` | data/subclasses/elemental_vanguard.tres |

Yours:
- F4.1:
- F4.2:
- F4.3:
- F4.4:
- F4.5:
- F4.6:
- F4.7:
- F4.8:
- F4.9:
- F4.10:
- F4.11:
- F4.12:
- F4.13:
- F4.14:
- F4.15:
- F4.16:
- F4.17:
- F4.18:
- F4.19:
- F4.20:
- F4.21:
- F4.22:
- F4.23:
- F4.24:
- F4.25:
- F4.26:
- F4.27:
- F4.28:
- F4.29:

## G. Characters and creatures

An enemy's glossary text, boss title, phases, stagger hint, codex page and body parts are all in its own file, so they are rows under its name. Nothing of the party's is mine: their glossary texts are in N5 and Alithia's lines when she changes the future are counted in O.

### G2. Enemies (`data/enemies/`)

| # | Name | Text | Now | Where |
|---|---|---|---|---|
| G2.1 | Alchemist † | name | `Alchemist` | data/enemies/alchemist.tres |
| G2.2 | Alchemist † | glossary | `Hung about with bottles, bombs and Gate Nades, and quick with all of them: it mends whoever of its side is worst hurt and throws the rest at you, two things a turn. Take it down and what it did not use is yours.` | data/enemies/alchemist.tres |
| G2.3 | Behemoth † | name | `Behemoth` | data/enemies/behemoth.tres |
| G2.4 | Behemoth † | part name | `Legs` | data/enemies/behemoth.tres (inside: BodyPartDefinition "Legs") |
| G2.5 | Behemoth † | part name | `Tusks` | data/enemies/behemoth.tres (inside: BodyPartDefinition "Tusks") |
| G2.6 | Behemoth † | part name | `Soft Hide` | data/enemies/behemoth.tres (inside: BodyPartDefinition "Soft Hide") |
| G2.7 | Bound Beast † | name | `Bound Beast` | data/enemies/bound_beast.tres |
| G2.8 | Bound Beast † | glossary | `A beast bound to a Summoner: it fights on its master's turn, recklessly, and is gone the moment its master is. Mended and empowered, it hits harder than a barbarian.` | data/enemies/bound_beast.tres |
| G2.9 | Colossus † | name | `Colossus` | data/enemies/colossus.tres |
| G2.10 | Erysichthon | phase name | `Famished` | data/enemies/glutton.tres (inside: BossPhase "Famished") |
| G2.11 | Famished † | as it begins | `Half eaten by its own hunger, it opens its jaws wider than its body - and it is hungry for all of you.` | data/enemies/glutton.tres (inside: BossPhase "Famished") |
| G2.12 | Erysichthon | phase name | `Insatiable` | data/enemies/glutton.tres (inside: BossPhase "Insatiable") |
| G2.13 | Insatiable † | as it begins | `Nothing is left of it but the hunger.` | data/enemies/glutton.tres (inside: BossPhase "Insatiable") |
| G2.14 | Erysichthon | stagger hint | `Hit it hard, and try on it what it shrugs off. Staggered, it heaves up whoever it has swallowed, and is hit harder until whoever staggered it acts again.` | data/enemies/glutton.tres (inside: StaggerDefinition) |
| G2.15 | Erysichthon | boss title | `The Hunger That Ate Itself` | data/enemies/glutton.tres (inside: BossDefinition "The Hunger That Ate Itself") |
| G2.16 | Erysichthon | codex, second page | `A king once, who cut down Demeter's grove; she gave him a hunger nothing fills. Whatever it bites, it drains, and whatever it devours - your main attribute, spells, what you carry - stays in its belly. Tear the belly open and all of it comes back.` | data/enemies/glutton.tres (inside: BossDefinition "The Hunger That Ate Itself") |
| G2.17 | Erysichthon | part name | `Belly` | data/enemies/glutton.tres (inside: BodyPartDefinition "Belly") |
| G2.18 | Erysichthon | glossary | `An undead wolf grown to an abomination, that never stops eating and is never full. Whatever it bites, it drains; whatever it devours - your main attribute, spells, the things you carry - goes into its belly, where it can be torn back out.` | data/enemies/glutton.tres |
| G2.19 | Gnawer † | name | `Gnawer` | data/enemies/gnawer.tres |
| G2.20 | Gnawer † | glossary | `A sewer rat that died and kept eating. Once the glutton has lost a quarter of its health, one crawls out of each of Demeter's trees still standing at every one of its turns - and it eats them too, when they fall.` *(changed 2026-12-06: they no longer come in waves)* | data/enemies/gnawer.tres |
| G2.21 | Stone Golem † | name | `Stone Golem` | data/enemies/golem.tres |
| G2.22 | Stone Golem † | part name | `Legs` | data/enemies/golem.tres (inside: BodyPartDefinition "Legs") |
| G2.23 | Stone Golem † | part name | `Arms` | data/enemies/golem.tres (inside: BodyPartDefinition "Arms") |
| G2.24 | Stone Golem † | part name | `Core Plate` | data/enemies/golem.tres (inside: BodyPartDefinition "Core Plate") |
| G2.25 | Stone Golem † | glossary | `Clay and stone with words cut into it, made to answer to whoever cut them. It feels nothing and fears nothing - but the words can be rewritten.` | data/enemies/golem.tres |
| G2.26 | Hired Bow | glossary | `An archer who fights for whoever pays, and runs the moment the pay stops being worth it.` | data/enemies/hired_bow.tres |
| G2.27 | Illusory Dragon † | name | `Illusory Dragon` | data/enemies/illusory_dragon.tres |
| G2.28 | Illusory Dragon † | glossary | `A dragon of shadow, called out of the Ogdoad by its caster's mind and held there on a tether to them. It stands where it stands like a living thing, but every blow misses it and nothing harms it - and it is as strong as whoever called it.` | data/enemies/illusory_dragon.tres |
| G2.29 | Imp † | name | `Imp` | data/enemies/imp.tres |
| G2.30 | Kindled Hound † | name | `Kindled Hound` | data/enemies/kindled_hound.tres |
| G2.31 | Kindled Hound † | glossary | `A hound of embers that Prometheus calls up and holds on a tether. It bites with fire, and goes out when the tether snaps.` | data/enemies/kindled_hound.tres |
| G2.32 | Phantom Soldier † | name | `Phantom Soldier` | data/enemies/phantom_soldier.tres |
| G2.33 | Phantom Soldier † | glossary | `A soldier who is not there: one of Alithia's illusions. One hit shatters it.` | data/enemies/phantom_soldier.tres |
| G2.34 | Pit Champion | glossary | `A fighter of the pits who has never once let anybody walk past them to somebody easier. Stand near and you fight them, or pay for it.` | data/enemies/pit_champion.tres |
| G2.35 | Rat † | name | `Rat` | data/enemies/rat.tres |
| G2.36 | Sellsword † | name | `Sellsword` | data/enemies/sellsword.tres |
| G2.37 | Sellsword † | glossary | `A blade for hire. Loyal to the purse - anybody's purse.` | data/enemies/sellsword.tres |
| G2.38 | Summoner | glossary | `Frailer even than a sorcerer, and it knows it: it keeps out of reach and lets its Bound Beast do the fighting - mending it, empowering it, and sending it in. Fell the Summoner and the beast goes with it.` | data/enemies/summoner.tres |

Yours:
- G2.1:
- G2.2:
- G2.3:
- G2.4:
- G2.5:
- G2.6:
- G2.7:
- G2.8:
- G2.9:
- G2.10:
- G2.11:
- G2.12:
- G2.13:
- G2.14:
- G2.15:
- G2.16:
- G2.17:
- G2.18:
- G2.19:
- G2.20:
- G2.21:
- G2.22:
- G2.23:
- G2.24:
- G2.25:
- G2.26:
- G2.27:
- G2.28:
- G2.29:
- G2.30:
- G2.31:
- G2.32:
- G2.33:
- G2.34:
- G2.35:
- G2.36:
- G2.37:
- G2.38:

### G3. Things on the battlefield (`data/objects/`)

| # | Name | Text | Now | Where |
|---|---|---|---|---|
| G3.1 | Meat-Wrapped Keg † | name | `Meat-Wrapped Keg` | data/objects/bait_keg.tres |
| G3.2 | Meat-Wrapped Keg † | when set off (log) | `The meat-wrapped keg goes up!` | data/objects/bait_keg.tres |
| G3.3 | Meat-Wrapped Keg † | glossary | `A powder keg bound up in raw meat. Swallowed, it goes off inside whatever swallowed it - tearing its belly open from within. Light it, or break it, and it goes up where it stands like any keg.` | data/objects/bait_keg.tres |
| G3.4 | Brazier † | name | `Brazier` | data/objects/brazier.tres |
| G3.5 | Brazier † | when set off (log) | `The brazier goes over, and its light with it.` | data/objects/brazier.tres |
| G3.6 | Brazier † | glossary | `A brazier on a stand: it lights six tiles round it, brightly for three. Knock it over and that light is gone.` | data/objects/brazier.tres |
| G3.7 | Cracked Wall † | name | `Cracked Wall` | data/objects/breakable_wall.tres |
| G3.8 | Cracked Wall † | glossary | `A wall with a crack through it. A spell or a bomb brings it down - or a blow of Enfina's - and nothing else does.` *(also wording doc 9.2: answer there)* | data/objects/breakable_wall.tres |
| G3.9 | Carrion Heap † | name | `Carrion Heap` | data/objects/carrion_heap.tres |
| G3.10 | Carrion Heap † | glossary | `Something that died down here a while ago. Whatever eats it is fed - healed, and grows back what it lost. Use it from beside it to taint it first.` | data/objects/carrion_heap.tres |
| G3.11 | Demolition Charge † | name | `Demolition Charge` | data/objects/demolition_charge.tres |
| G3.12 | Demolition Charge † | when set off (log) | `The charge goes up!` | data/objects/demolition_charge.tres |
| G3.13 | Demolition Charge † | glossary | `A great charge, built to take punishment. Deal it enough damage and it goes up: everybody and everything around it is caught, whichever side, and anything else that can go off goes off too.` | data/objects/demolition_charge.tres |
| G3.14 | Door | glossary | `A door shut on the map, standing in the fight as it stood there: in the way, and cover for whoever is beside it. Anybody can break it down, and it stays broken.` | data/objects/door.tres |
| G3.15 | Gale Urn † | name | `Gale Urn` | data/objects/gale_urn.tres |
| G3.16 | Gale Urn † | when set off (log) | `The urn bursts, and the wind comes out of it!` | data/objects/gale_urn.tres |
| G3.17 | Gale Urn † | glossary | `An urn with a storm stoppered in it. Break it and everybody around it is thrown straight back, hurt if what they hit is solid or somebody.` | data/objects/gale_urn.tres |
| G3.18 | Illusory Cover | glossary | `Cover that is not there: Alithia's illusion of a barricade. The other side takes it for the real thing - it blocks their sight and they plan around it - but shots and blasts go straight through it. It fades after three of her turns.` | data/objects/illusory_cover.tres |
| G3.19 | Phantom Wall † | name | `Phantom Wall` | data/objects/phantom_wall.tres |
| G3.20 | Phantom Wall † | glossary | `A wall that is not there: Alithia's illusion. The other side cannot see past it or walk through it, and nothing can hit it. Her own side shoots and walks through it, and whoever of the other side sees that sees through it. Dispel Magic ends it.` | data/objects/phantom_wall.tres |
| G3.21 | Powder Keg † | name | `Powder Keg` | data/objects/powder_keg.tres |
| G3.22 | Powder Keg † | when set off (log) | `The powder keg goes up!` | data/objects/powder_keg.tres |
| G3.23 | Powder Keg † | glossary | `A barrel of black powder. Light it from beside it, or hit it: it goes up, burning everyone around it - the Warden too, which staggers it.` | data/objects/powder_keg.tres |
| G3.24 | Sacred Tree † | name | `Sacred Tree` | data/objects/sacred_tree.tres |
| G3.25 | Sacred Tree † | glossary | `One of Demeter's trees, still standing in what was her grove. Erysichthon eats from them when he can - a Claw at a tree instead of anybody - healing by what he tears off and filling his belly with it. They burn easily. Enfina, burning, walks straight through one once her Physical is 39 (level 25). Once he has lost a quarter of his health, a Gnawer crawls out of each one still standing at every one of his turns.` *(last sentence added 2026-12-06)* *(the sentence on Enfina added 2026-12-07)* | data/objects/sacred_tree.tres |
| G3.26 | Tainted Carrion † | name | `Tainted Carrion` | data/objects/tainted_carrion.tres |
| G3.27 | Tainted Carrion † | glossary | `A heap of carrion, gone bad on purpose. Whatever eats it is poisoned, and reels - and is fed nothing by it.` | data/objects/tainted_carrion.tres |
| G3.28 | Tar Cauldron † | name | `Tar Cauldron` | data/objects/tar_cauldron.tres |
| G3.29 | Tar Cauldron † | when set off (log) | `The cauldron splits, and the tar runs away.` | data/objects/tar_cauldron.tres |
| G3.30 | Tar Cauldron † | glossary | `A cauldron leaking tar. Every step on the ground around it costs twice, until it is broken.` | data/objects/tar_cauldron.tres |
| G3.31 | Wall of Stone † | name | `Wall of Stone` | data/objects/wall_of_stone.tres |
| G3.32 | Wall of Stone † | glossary | `A wall Prometheus called up out of the ground. It stops both sides. A spell or a bomb brings it down, or Enfina.` *(also wording doc 9.1: answer there)* | data/objects/wall_of_stone.tres |

Yours:
- G3.1:
- G3.2:
- G3.3:
- G3.4:
- G3.5:
- G3.6:
- G3.7:
- G3.8:
- G3.9:
- G3.10:
- G3.11:
- G3.12:
- G3.13:
- G3.14:
- G3.15:
- G3.16:
- G3.17:
- G3.18:
- G3.19:
- G3.20:
- G3.21:
- G3.22:
- G3.23:
- G3.24:
- G3.25:
- G3.26:
- G3.27:
- G3.28:
- G3.29:
- G3.30:
- G3.31:
- G3.32:

### G4. Familiars and hazards (`data/familiars/`, `data/hazards/`)

| # | Name | Text | Now | Where |
|---|---|---|---|---|
| G4.1 | Arcane Eye † | name | `Arcane Eye` | data/familiars/arcane_eye.tres |
| G4.2 | Arcane Eye † | description | `An eye of nothing but will, that flies where she sends it. Nothing can see, smell or sense it, and it touches nothing.` | data/familiars/arcane_eye.tres |
| G4.3 | Cat | description | `A lean black cat: small, sure-footed, and only a cat to anybody in the streets or a great house.` | data/familiars/cat.tres |
| G4.4 | Rat † | name | `Rat` | data/familiars/rat.tres |
| G4.5 | Rat † | description | `A grey rat: tiny, quick, and nothing anybody looks at twice - in a sewer, a cellar, a kitchen.` | data/familiars/rat.tres |
| G4.6 | Raven † | name | `Raven` | data/familiars/raven.tres |
| G4.7 | Raven † | description | `A raven: small, and on the wing - over walls a walker would go round, out of doors.` | data/familiars/raven.tres |
| G4.8 | Lightning | description | `A thunderstorm over the field: lightning comes down where it is marked a round ahead, high ground and whoever draws it first.` | data/hazards/lightning.tres |

Yours:
- G4.1:
- G4.2:
- G4.3:
- G4.4:
- G4.5:
- G4.6:
- G4.7:
- G4.8:

## H. Fights, dungeons and the store

Several encounters are test fights (the lab sequence, the arena's size tests); they are listed because the playtest build shows them.

### H1. Fights (`data/encounters/`)

| # | Name | Text | Now | Where |
|---|---|---|---|---|
| H1.1 | The Alchemist † | name | `The Alchemist` | data/encounters/alchemist_den.tres |
| H1.2 | The Alchemist † | description | `An Alchemist hung with a dozen bottles, bombs and Gate Nades keeps a Sellsword and an archer on their feet and throws the rest at you, two things a turn. Every item and piece of gear on the enemy can be looted off them once they are down - Loot, a secondary action beside a body, or Search the fallen after the fight.` | data/encounters/alchemist_den.tres |
| H1.3 | Erysichthon | description | `A boss: Erysichthon, the hunger that ate itself. Whatever it bites it drains, and what it devours - your main attribute, spells, the first thing you have ready - goes into its belly; tear the belly open and all of it comes back. It eats from Demeter's sacred trees to heal: they burn easily. From three quarters of its health, a Gnawer crawls out of every sacred tree still standing at each of its turns.` *(last sentence changed 2026-12-06)* | data/encounters/boss_erysichthon.tres |
| H1.4 | Dungeon: The Sewer † | name | `Dungeon: The Sewer` | data/encounters/dungeon_demo/dungeon_1_sewer.tres |
| H1.5 | Dungeon: The Sewer † | description | `The whole party, at level 14, ambushed in the sewer - with more of them than before.` | data/encounters/dungeon_demo/dungeon_1_sewer.tres |
| H1.6 | Dungeon: The Lab † | name | `Dungeon: The Lab` | data/encounters/dungeon_demo/dungeon_2_lab.tres |
| H1.7 | Dungeon: The Lab † | description | `The lab fight, with everybody at level 14.` | data/encounters/dungeon_demo/dungeon_2_lab.tres |
| H1.8 | Dungeon: The City † | name | `Dungeon: The City` | data/encounters/dungeon_demo/dungeon_3_city.tres |
| H1.9 | Dungeon: The City † | description | `The city fight, with fewer of them than before.` | data/encounters/dungeon_demo/dungeon_3_city.tres |
| H1.10 | The Bound Golem † | name | `The Bound Golem` | data/encounters/encounter_bound_golem.tres |
| H1.11 | The Bound Golem † | description | `A sorcerer's golem, bound to answer to its master - Prometheus can rewrite who that is. A behemoth beside it, big enough to climb and with parts to break.` | data/encounters/encounter_bound_golem.tres |
| H1.12 | Hired Blades † | name | `Hired Blades` | data/encounters/encounter_hired_blades.tres |
| H1.13 | Hired Blades † | description | `A pit champion and the sellswords who follow it. Stand near the champion and you fight nobody else. Mercenaries can be paid off, talked round with the contract, or broken - bring the champion down and the rest lose heart. Whoever breaks runs for a way out; whoever is taken alive is yours to deal with when it is over.` | data/encounters/encounter_hired_blades.tres |
| H1.14 | Hired Blades † | name a spawn is shown by | `Sellsword 1` | data/encounters/encounter_hired_blades.tres (inside: a spawn of sellsword) |
| H1.15 | Hired Blades † | name a spawn is shown by | `Sellsword 2` | data/encounters/encounter_hired_blades.tres (inside: a spawn of sellsword) |
| H1.16 | Hired Blades † | name a spawn is shown by | `Hired Bow 1` | data/encounters/encounter_hired_blades.tres (inside: a spawn of hired_bow) |
| H1.17 | Hired Blades † | name a spawn is shown by | `Hired Bow 2` | data/encounters/encounter_hired_blades.tres (inside: a spawn of hired_bow) |
| H1.18 | Lab A: City Fight enemies (16) † | name | `Lab A: City Fight enemies (16)` | data/encounters/lab/lab_a_city.tres |
| H1.19 | Lab A: City Fight enemies (16) † | description | `TEST HARNESS, not story content - the laboratory sequence's first fight: the City Fight's enemies at 16.` | data/encounters/lab/lab_a_city.tres |
| H1.20 | Lab B: Hired Blades (17) † | name | `Lab B: Hired Blades (17)` | data/encounters/lab/lab_b_hired_blades.tres |
| H1.21 | Lab B: Hired Blades (17) † | description | `TEST HARNESS, not story content - the laboratory sequence's second fight: the Hired Blades at 17, with what is left from the first.` | data/encounters/lab/lab_b_hired_blades.tres |
| H1.22 | Lab B: Hired Blades (17) † | name a spawn is shown by | `Sellsword 1` | data/encounters/lab/lab_b_hired_blades.tres (inside: a spawn of sellsword) |
| H1.23 | Lab B: Hired Blades (17) † | name a spawn is shown by | `Sellsword 2` | data/encounters/lab/lab_b_hired_blades.tres (inside: a spawn of sellsword) |
| H1.24 | Lab B: Hired Blades (17) † | name a spawn is shown by | `Hired Bow 1` | data/encounters/lab/lab_b_hired_blades.tres (inside: a spawn of hired_bow) |
| H1.25 | Lab B: Hired Blades (17) † | name a spawn is shown by | `Hired Bow 2` | data/encounters/lab/lab_b_hired_blades.tres (inside: a spawn of hired_bow) |
| H1.26 | Lab C: Erysichthon (18) † | name | `Lab C: Erysichthon (18)` | data/encounters/lab/lab_c_erysichthon.tres |
| H1.27 | Lab C: Erysichthon (18) † | description | `TEST HARNESS, not story content - the laboratory sequence's boss, its primary variant: Erysichthon at 18, four of Demeter's sacred trees and the Gnawers that crawl out of them, and what is left from the first two.` *(changed 2026-12-06)* | data/encounters/lab/lab_c_erysichthon.tres |
| H1.28 | Sixty-Four † | name | `Sixty-Four` | data/encounters/level_64_showdown.tres |
| H1.29 | Sixty-Four † | description | `Everybody at level 64, the party on their paths - Enfina a Juggernaut, Cyrus a Trapper, Prometheus an Elemental Conductor, Alithia an Illusory Shepherd - against the strongest of everyone they have fought. Change a path on its spawn to try another.` | data/encounters/level_64_showdown.tres |
| H1.30 | Big and Small † | name | `Big and Small` | data/encounters/sizes_big_and_small.tres |
| H1.31 | Big and Small † | description | `Every size but the biggest: rats sharing a tile, imps sharing another, an ogre, a stone golem and a behemoth that walks over the walls.` | data/encounters/sizes_big_and_small.tres |
| H1.32 | Big and Small † | name a spawn is shown by | `Rat 1` | data/encounters/sizes_big_and_small.tres (inside: a spawn of rat) |
| H1.33 | Big and Small † | name a spawn is shown by | `Rat 2` | data/encounters/sizes_big_and_small.tres (inside: a spawn of rat) |
| H1.34 | Big and Small † | name a spawn is shown by | `Rat 3` | data/encounters/sizes_big_and_small.tres (inside: a spawn of rat) |
| H1.35 | Big and Small † | name a spawn is shown by | `Rat 4` | data/encounters/sizes_big_and_small.tres (inside: a spawn of rat) |
| H1.36 | Big and Small † | name a spawn is shown by | `Imp 1` | data/encounters/sizes_big_and_small.tres (inside: a spawn of imp) |
| H1.37 | Big and Small † | name a spawn is shown by | `Imp 2` | data/encounters/sizes_big_and_small.tres (inside: a spawn of imp) |
| H1.38 | The Colossus † | name | `The Colossus` | data/encounters/sizes_colossus.tres |
| H1.39 | The Colossus † | description | `Something sixteen tiles across. It takes a turn to bring anything down - get out from under it.` | data/encounters/sizes_colossus.tres |
| H1.40 | The Summoner † | name | `The Summoner` | data/encounters/summoner_den.tres |
| H1.41 | The Summoner † | description | `A Summoner keeps well back and sends its Bound Beast in - mending it, empowering it, and calling another if it falls. The beast hits harder than a barbarian once empowered; the Summoner is frailer than a sorcerer. Fell the Summoner and the beast goes with it.` | data/encounters/summoner_den.tres |
| H1.42 | Two Floors † | name | `Two Floors` | data/encounters/two_floors.tres |
| H1.43 | Two Floors † | description | `Heights: a gallery over the floor, reached by two sets of stairs (the ladders under it), and barrels to climb from beside them. Archers shoot down from the gallery through the open air, and nobody under it can be seen from up there. Up on high ground or on the gallery, low things are no cover - either way. Page Up / Page Down (L3) or the floor buttons show the other floor.` | data/encounters/two_floors.tres |
| H1.44 | Two Floors † | name a spawn is shown by | `Gallery Bow` | data/encounters/two_floors.tres (inside: a spawn of hired_bow) |
| H1.45 | Two Floors † | name a spawn is shown by | `Gallery Bow` | data/encounters/two_floors.tres (inside: a spawn of hired_bow) |
| H1.46 | Two Floors † | name a spawn is shown by | `Ranger on the Barrels` | data/encounters/two_floors.tres (inside: a spawn of ranger) |

Yours:
- H1.1:
- H1.2:
- H1.3:
- H1.4:
- H1.5:
- H1.6:
- H1.7:
- H1.8:
- H1.9:
- H1.10:
- H1.11:
- H1.12:
- H1.13:
- H1.14:
- H1.15:
- H1.16:
- H1.17:
- H1.18:
- H1.19:
- H1.20:
- H1.21:
- H1.22:
- H1.23:
- H1.24:
- H1.25:
- H1.26:
- H1.27:
- H1.28:
- H1.29:
- H1.30:
- H1.31:
- H1.32:
- H1.33:
- H1.34:
- H1.35:
- H1.36:
- H1.37:
- H1.38:
- H1.39:
- H1.40:
- H1.41:
- H1.42:
- H1.43:
- H1.44:
- H1.45:
- H1.46:

### H2. Dungeons and the store (`data/dungeons/`, `data/stores/`)

| # | Name | Text | Now | Where |
|---|---|---|---|---|
| H2.1 | The Dungeon Demo † | name | `The Dungeon Demo` | data/dungeons/dungeon_demo.tres |
| H2.2 | The Dungeon Demo † | description | `The three fights one after another, the whole party at level 14, with a short rest between each.` | data/dungeons/dungeon_demo.tres |
| H2.3 | Laboratory: late Chapter I, Erysichthon (test harness) † | name | `Laboratory: late Chapter I, Erysichthon (test harness)` | data/dungeons/lab_chapter1_sequence.tres |
| H2.4 | Laboratory: late Chapter I, Erysichthon (test harness) † | description | `TEST HARNESS, not story content (docs/chapter1_audit.md, section 7). The whole party at 18 through three fights with a short rest between each (half of what was lost back; no gates but what Prometheus's Meditate brings; the fallen stay down unless Resuscitated at the rest, or brought round in a fight with Cyrus's Smelling Salts), with a kit of consumables filling every belt slot, used up as it goes: the City Fight's enemies at 16, the Hired Blades at 17, Erysichthon at 18 (the Ash Warden variant went with the Ash Warden, 2026-11-27; set aside in docs/set_aside/dungeons/). What health is not given back, the fallen, spent gates and used items carry forward. Every fight is logged (LabMetrics). Run it from demos/lab_sequence_conservation.tscn or demos/lab_sequence_free_spending.tscn.` | data/dungeons/lab_chapter1_sequence.tres |
| H2.5 | The Travelling Merchant † | name | `The Travelling Merchant` | data/stores/travelling_merchant.tres |
| H2.6 | The Travelling Merchant † | greeting | `Everything a body needs to keep its insides inside. Prices are as they are.` | data/stores/travelling_merchant.tres |

Yours:
- H2.1:
- H2.2:
- H2.3:
- H2.4:
- H2.5:
- H2.6:

## I. Clues in the journal

The clues of the clues demo and the stealth stages.

### I1. Clues (`data/clues/`)

| # | Name | Text | Now | Where |
|---|---|---|---|---|
| I1.1 | What the captain says † | name | `What the captain says` | data/clues/captain_claim.tres |
| I1.2 | What the captain says † | text | `Captain Vell swears thirty crates of lamp oil came in this month. 'Same as every month.'` | data/clues/captain_claim.tres |
| I1.3 | The duty roster † | name | `The duty roster` | data/clues/duty_roster.tres |
| I1.4 | The duty roster † | text | `The night roster on the office wall: Barbarians on the gate, a Ranger on the north wall, and nobody at all on the ditch. Scrawled beside the gate: 'keep them off the fire - they panic.'` | data/clues/duty_roster.tres |
| I1.5 | The ledger's count † | name | `The ledger's count` | data/clues/ledger_count.tres |
| I1.6 | The ledger's count † | text | `The quartermaster's ledger, in his neat hand: forty crates of lamp oil came in this month, signed for.` | data/clues/ledger_count.tres |
| I1.7 | Numbers in the blotter † | name | `Numbers in the blotter` | data/clues/pressed_numbers.tres |
| I1.8 | Numbers in the blotter † | text | `4 - 1 - 7, pressed through into the blotter from a page written on above it. Somebody wrote them down hard.` | data/clues/pressed_numbers.tres |
| I1.9 | The sellswords' contract † | name | `The sellswords' contract` | data/clues/sellsword_contract.tres |
| I1.10 | The sellswords' contract † | text | `A contract for the sellswords guarding the lab, paid in advance - and a note in another hand telling the paymaster not to expect any of them back. Whoever hired them means them to die here. Their captain would not like to hear it.` | data/clues/sellsword_contract.tres |
| I1.11 | Ten crates missing † | name | `Ten crates missing` | data/clues/skimming.tres |
| I1.12 | Ten crates missing † | text | `Forty crates came in, and the captain will only own to thirty. Ten crates of lamp oil are going somewhere - and he knows where.` | data/clues/skimming.tres |
| I1.13 | The torn letter † | name | `The torn letter` | data/clues/torn_letter.tres |
| I1.14 | The torn letter † | text | `'...thirty crates on the books, whatever the ledger says. The rest goes out by the ditch after the bell. Burn this. - V.'` | data/clues/torn_letter.tres |
| I1.15 | The ditch after the bell † | name | `The ditch after the bell` | data/clues/unwatched_ditch.tres |
| I1.16 | The ditch after the bell † | text | `The roster puts nobody on the ditch after dark - and that is just when the letter says the oil goes out. Someone made sure it would be unwatched.` | data/clues/unwatched_ditch.tres |

Yours:
- I1.1:
- I1.2:
- I1.3:
- I1.4:
- I1.5:
- I1.6:
- I1.7:
- I1.8:
- I1.9:
- I1.10:
- I1.11:
- I1.12:
- I1.13:
- I1.14:
- I1.15:
- I1.16:

## J. Hacking boards and quick times

The hacks' lines are the rows of the old hacking boards (Rewrite, Infiltrate, Resonance); since 2026-11-27 the card game is the main hack, but the boards are still there.

### J1. Hacks (`data/hacks/`)

| # | Name | Text | Now | Where |
|---|---|---|---|---|
| J1.1 | The Archive Ward † | name | `The Archive Ward` | data/hacks/archive_ward.tres |
| J1.2 | The Archive Ward † | option | `Targets` | data/hacks/archive_ward.tres (inside: HackLine) |
| J1.3 | The Archive Ward † | choices | `Intruders` | data/hacks/archive_ward.tres (inside: HackLine) |
| J1.4 | The Archive Ward † | choices | `Owners` | data/hacks/archive_ward.tres (inside: HackLine) |
| J1.5 | The Archive Ward † | choices | `Nobody` | data/hacks/archive_ward.tres (inside: HackLine) |
| J1.6 | The Archive Ward † | option | `Wakes` | data/hacks/archive_ward.tres (inside: HackLine) |
| J1.7 | The Archive Ward † | choices | `The Captain` | data/hacks/archive_ward.tres (inside: HackLine) |
| J1.8 | The Archive Ward † | choices | `Nobody` | data/hacks/archive_ward.tres (inside: HackLine) |
| J1.9 | The Archive Ward † | option | `Strength` | data/hacks/archive_ward.tres (inside: HackLine) |
| J1.10 | The Archive Ward † | option | `Reach` | data/hacks/archive_ward.tres (inside: HackLine) |
| J1.11 | The Archive Ward † | option | `Stability` | data/hacks/archive_ward.tres (inside: HackLine) |
| J1.12 | The Archive Ward † | description | `It stuns whoever it calls an intruder, and wakes the captain. Turn it on its owners - stronger, and reaching further - without moving its sum, or the Demiurge notices.` | data/hacks/archive_ward.tres |
| J1.13 | The Archive Ward † | when it fails | `The ward flares - it knows his hand now.` | data/hacks/archive_ward.tres |
| J1.14 | The Binding Circle † | name | `The Binding Circle` | data/hacks/binding_circle.tres |
| J1.15 | The Binding Circle † | option | `Targets` | data/hacks/binding_circle.tres (inside: HackLine) |
| J1.16 | The Binding Circle † | choices | `Intruders` | data/hacks/binding_circle.tres (inside: HackLine) |
| J1.17 | The Binding Circle † | choices | `Everyone` | data/hacks/binding_circle.tres (inside: HackLine) |
| J1.18 | The Binding Circle † | choices | `Owners` | data/hacks/binding_circle.tres (inside: HackLine) |
| J1.19 | The Binding Circle † | option | `Strength` | data/hacks/binding_circle.tres (inside: HackLine) |
| J1.20 | The Binding Circle † | option | `Reach` | data/hacks/binding_circle.tres (inside: HackLine) |
| J1.21 | The Binding Circle † | option | `Stability` | data/hacks/binding_circle.tres (inside: HackLine) |
| J1.22 | The Binding Circle † | option | `Wakes` | data/hacks/binding_circle.tres (inside: HackLine) |
| J1.23 | The Binding Circle † | choices | `The Captain` | data/hacks/binding_circle.tres (inside: HackLine) |
| J1.24 | The Binding Circle † | choices | `Nobody` | data/hacks/binding_circle.tres (inside: HackLine) |
| J1.25 | The Binding Circle † | description | `A circle cut into the floor, binding whoever it calls an intruder. Its lines pull on each other: every step drags others with it, every number stays between 0 and 9, and every step costs - even a step back. Turn it on its owners, stronger and further-reaching, without letting it come apart.` | data/hacks/binding_circle.tres |
| J1.26 | The Binding Circle † | when it fails | `The circle snaps shut - it has his measure now.` | data/hacks/binding_circle.tres |
| J1.27 | The Choir Lock † | name | `The Choir Lock` | data/hacks/choir_lock.tres |
| J1.28 | The Choir Lock † | option | `Pitch` | data/hacks/choir_lock.tres (inside: HackLine) |
| J1.29 | The Choir Lock † | option | `Tempo` | data/hacks/choir_lock.tres (inside: HackLine) |
| J1.30 | The Choir Lock † | option | `Volume` | data/hacks/choir_lock.tres (inside: HackLine) |
| J1.31 | The Choir Lock † | option | `Echo` | data/hacks/choir_lock.tres (inside: HackLine) |
| J1.32 | The Choir Lock † | option | `Sounds` | data/hacks/choir_lock.tres (inside: HackLine) |
| J1.33 | The Choir Lock † | choices | `Silence` | data/hacks/choir_lock.tres (inside: HackLine) |
| J1.34 | The Choir Lock † | choices | `Chant` | data/hacks/choir_lock.tres (inside: HackLine) |
| J1.35 | The Choir Lock † | choices | `Hymn` | data/hacks/choir_lock.tres (inside: HackLine) |
| J1.36 | The Choir Lock † | description | `A door that opens for a hymn sung right. Every voice you change pulls the others with it.` | data/hacks/choir_lock.tres |
| J1.37 | The Choir Lock † | when it fails | `The Choir Lock snaps back - it has his measure now.` | data/hacks/choir_lock.tres |
| J1.38 | The Clockwork Door † | name | `The Clockwork Door` | data/hacks/clockwork_door.tres |
| J1.39 | The Clockwork Door † | option | `Gear` | data/hacks/clockwork_door.tres (inside: HackLine) |
| J1.40 | The Clockwork Door † | option | `Spring` | data/hacks/clockwork_door.tres (inside: HackLine) |
| J1.41 | The Clockwork Door † | option | `Pin` | data/hacks/clockwork_door.tres (inside: HackLine) |
| J1.42 | The Clockwork Door † | option | `Tension` | data/hacks/clockwork_door.tres (inside: HackLine) |
| J1.43 | The Clockwork Door † | option | `Ratchet` | data/hacks/clockwork_door.tres (inside: HackLine) |
| J1.44 | The Clockwork Door † | option | `Wakes` | data/hacks/clockwork_door.tres (inside: HackLine) |
| J1.45 | The Clockwork Door † | choices | `Bolted` | data/hacks/clockwork_door.tres (inside: HackLine) |
| J1.46 | The Clockwork Door † | choices | `Loose` | data/hacks/clockwork_door.tres (inside: HackLine) |
| J1.47 | The Clockwork Door † | choices | `Open` | data/hacks/clockwork_door.tres (inside: HackLine) |
| J1.48 | The Clockwork Door † | description | `A vault door of gears and springs. Wind it open in the right order: every part turns others with it.` | data/hacks/clockwork_door.tres |
| J1.49 | The Clockwork Door † | when it fails | `The Clockwork Door snaps back - it has his measure now.` | data/hacks/clockwork_door.tres |
| J1.50 | The Furnace Seal † | name | `The Furnace Seal` | data/hacks/furnace_seal.tres |
| J1.51 | The Furnace Seal † | option | `Heat` | data/hacks/furnace_seal.tres (inside: HackLine) |
| J1.52 | The Furnace Seal † | option | `Pressure` | data/hacks/furnace_seal.tres (inside: HackLine) |
| J1.53 | The Furnace Seal † | option | `Flow` | data/hacks/furnace_seal.tres (inside: HackLine) |
| J1.54 | The Furnace Seal † | option | `Draught` | data/hacks/furnace_seal.tres (inside: HackLine) |
| J1.55 | The Furnace Seal † | option | `Answers to` | data/hacks/furnace_seal.tres (inside: HackLine) |
| J1.56 | The Furnace Seal † | choices | `Roaring` | data/hacks/furnace_seal.tres (inside: HackLine) |
| J1.57 | The Furnace Seal † | choices | `Banked` | data/hacks/furnace_seal.tres (inside: HackLine) |
| J1.58 | The Furnace Seal † | choices | `Asleep` | data/hacks/furnace_seal.tres (inside: HackLine) |
| J1.59 | The Furnace Seal † | description | `A seal that keeps the forge-spirit in. Cool it without choking it: the lines feed each other, and every step costs.` | data/hacks/furnace_seal.tres |
| J1.60 | The Furnace Seal † | when it fails | `The Furnace Seal snaps back - it has his measure now.` | data/hacks/furnace_seal.tres |
| J1.61 | The Golem's Binding † | name | `The Golem's Binding` | data/hacks/golem_binding.tres |
| J1.62 | The Golem's Binding † | option | `Will` | data/hacks/golem_binding.tres (inside: HackLine) |
| J1.63 | The Golem's Binding † | option | `Obedience` | data/hacks/golem_binding.tres (inside: HackLine) |
| J1.64 | The Golem's Binding † | option | `Memory` | data/hacks/golem_binding.tres (inside: HackLine) |
| J1.65 | The Golem's Binding † | option | `Clay` | data/hacks/golem_binding.tres (inside: HackLine) |
| J1.66 | The Golem's Binding † | option | `Answers to` | data/hacks/golem_binding.tres (inside: HackLine) |
| J1.67 | The Golem's Binding † | choices | `Its master` | data/hacks/golem_binding.tres (inside: HackLine) |
| J1.68 | The Golem's Binding † | choices | `Nobody` | data/hacks/golem_binding.tres (inside: HackLine) |
| J1.69 | The Golem's Binding † | choices | `Prometheus` | data/hacks/golem_binding.tres (inside: HackLine) |
| J1.70 | The Golem's Binding † | description | `The words cut into its clay that say whose it is. Change who it answers to without leaving it unwilling to move or out of the habit of obeying - every line drags another, and every step costs.` | data/hacks/golem_binding.tres |
| J1.71 | The Golem's Binding † | when it fails | `The binding seals itself against him.` | data/hacks/golem_binding.tres |
| J1.72 | The Mirror Ward † | name | `The Mirror Ward` | data/hacks/mirror_ward.tres |
| J1.73 | The Mirror Ward † | option | `Glare` | data/hacks/mirror_ward.tres (inside: HackLine) |
| J1.74 | The Mirror Ward † | option | `Angle` | data/hacks/mirror_ward.tres (inside: HackLine) |
| J1.75 | The Mirror Ward † | option | `Depth` | data/hacks/mirror_ward.tres (inside: HackLine) |
| J1.76 | The Mirror Ward † | option | `Reflection` | data/hacks/mirror_ward.tres (inside: HackLine) |
| J1.77 | The Mirror Ward † | option | `Haze` | data/hacks/mirror_ward.tres (inside: HackLine) |
| J1.78 | The Mirror Ward † | option | `Holds` | data/hacks/mirror_ward.tres (inside: HackLine) |
| J1.79 | The Mirror Ward † | choices | `Watching you` | data/hacks/mirror_ward.tres (inside: HackLine) |
| J1.80 | The Mirror Ward † | choices | `Watching them` | data/hacks/mirror_ward.tres (inside: HackLine) |
| J1.81 | The Mirror Ward † | choices | `Blind` | data/hacks/mirror_ward.tres (inside: HackLine) |
| J1.82 | The Mirror Ward † | description | `A ward of mirrors that turns every glance back on whoever looks. Angle it away from yourself - each mirror tilts the next.` | data/hacks/mirror_ward.tres |
| J1.83 | The Mirror Ward † | when it fails | `The Mirror Ward snaps back - it has his measure now.` | data/hacks/mirror_ward.tres |
| J1.84 | The Humming Seal † | name | `The Humming Seal` | data/hacks/sealed_resonance.tres |
| J1.85 | The Humming Seal † | description | `A seal that opens for whoever hums at its pitch. Find it - amplitude, frequency, phase - and lock it in.` | data/hacks/sealed_resonance.tres |
| J1.86 | The Humming Seal † | when it fails | `The seal screams, and goes dead for good.` | data/hacks/sealed_resonance.tres |
| J1.87 | The Sluice Engine † | name | `The Sluice Engine` | data/hacks/sluice_engine.tres |
| J1.88 | The Sluice Engine † | option | `Valve A` | data/hacks/sluice_engine.tres (inside: HackLine) |
| J1.89 | The Sluice Engine † | option | `Valve B` | data/hacks/sluice_engine.tres (inside: HackLine) |
| J1.90 | The Sluice Engine † | option | `Pressure` | data/hacks/sluice_engine.tres (inside: HackLine) |
| J1.91 | The Sluice Engine † | option | `Overflow` | data/hacks/sluice_engine.tres (inside: HackLine) |
| J1.92 | The Sluice Engine † | option | `Answers to` | data/hacks/sluice_engine.tres (inside: HackLine) |
| J1.93 | The Sluice Engine † | choices | `Klaxon on` | data/hacks/sluice_engine.tres (inside: HackLine) |
| J1.94 | The Sluice Engine † | choices | `Klaxon off` | data/hacks/sluice_engine.tres (inside: HackLine) |
| J1.95 | The Sluice Engine † | description | `The engine that floods the lower vault. Drain it without blowing a valve - the pipes share their pressure.` | data/hacks/sluice_engine.tres |
| J1.96 | The Sluice Engine † | when it fails | `The Sluice Engine snaps back - it has his measure now.` | data/hacks/sluice_engine.tres |
| J1.97 | The Strongbox † | name | `The Strongbox` | data/hacks/strongbox_hum.tres |
| J1.98 | The Strongbox † | description | `His own strongbox, keyed to a hum he set years ago and has half forgotten. Nobody is coming - take your time.` | data/hacks/strongbox_hum.tres |
| J1.99 | The Strongbox † | when it fails | `The lid snaps shut on his fingers. It will let him try again later.` | data/hacks/strongbox_hum.tres |
| J1.100 | Unpick the Spell † | name | `Unpick the Spell` | data/hacks/unpick_a_spell.tres |
| J1.101 | Unpick the Spell † | description | `Match the spell's hum before it lands, and it comes apart in their hands.` | data/hacks/unpick_a_spell.tres |
| J1.102 | Unpick the Spell † | when it fails | `The spell slips out of his grip - and goes off early.` | data/hacks/unpick_a_spell.tres |
| J1.103 | Vault Terminal † | name | `Vault Terminal` | data/hacks/vault_terminal.tres |
| J1.104 | Vault Terminal † | description | `Get from the login node to the core without a sentinel tracing him.` | data/hacks/vault_terminal.tres |
| J1.105 | Vault Terminal † | when it fails | `TRACE COMPLETE. Somewhere, a bell rings.` | data/hacks/vault_terminal.tres |

Yours:
- J1.1:
- J1.2:
- J1.3:
- J1.4:
- J1.5:
- J1.6:
- J1.7:
- J1.8:
- J1.9:
- J1.10:
- J1.11:
- J1.12:
- J1.13:
- J1.14:
- J1.15:
- J1.16:
- J1.17:
- J1.18:
- J1.19:
- J1.20:
- J1.21:
- J1.22:
- J1.23:
- J1.24:
- J1.25:
- J1.26:
- J1.27:
- J1.28:
- J1.29:
- J1.30:
- J1.31:
- J1.32:
- J1.33:
- J1.34:
- J1.35:
- J1.36:
- J1.37:
- J1.38:
- J1.39:
- J1.40:
- J1.41:
- J1.42:
- J1.43:
- J1.44:
- J1.45:
- J1.46:
- J1.47:
- J1.48:
- J1.49:
- J1.50:
- J1.51:
- J1.52:
- J1.53:
- J1.54:
- J1.55:
- J1.56:
- J1.57:
- J1.58:
- J1.59:
- J1.60:
- J1.61:
- J1.62:
- J1.63:
- J1.64:
- J1.65:
- J1.66:
- J1.67:
- J1.68:
- J1.69:
- J1.70:
- J1.71:
- J1.72:
- J1.73:
- J1.74:
- J1.75:
- J1.76:
- J1.77:
- J1.78:
- J1.79:
- J1.80:
- J1.81:
- J1.82:
- J1.83:
- J1.84:
- J1.85:
- J1.86:
- J1.87:
- J1.88:
- J1.89:
- J1.90:
- J1.91:
- J1.92:
- J1.93:
- J1.94:
- J1.95:
- J1.96:
- J1.97:
- J1.98:
- J1.99:
- J1.100:
- J1.101:
- J1.102:
- J1.103:
- J1.104:
- J1.105:

### J2. Quick times (`data/quick_times/`)

| # | Name | Text | Now | Where |
|---|---|---|---|---|
| J2.1 |  | prompt | `Brace!` | data/quick_times/brace.tres |
| J2.2 |  | prompt | `Hack the casting!` | data/quick_times/counter_trap.tres |
| J2.3 |  | prompt | `Dodge!` | data/quick_times/dodge_the_bolt.tres |
| J2.4 |  | prompt | `Hold the door!` | data/quick_times/hold_the_door.tres |
| J2.5 |  | prompt | `Throw!` | data/quick_times/throw_timing.tres |

Yours:
- J2.1:
- J2.2:
- J2.3:
- J2.4:
- J2.5:

## K. The card game

All of it written for the card game from 2026-11-26 on. A card's rules text is made by the game from its numbers (`cards/CardDefinition.gd`), so only names and flavour are here. Card enemies borrow the main game's names; those are left out.

### K1. Cards (`data/cards`)

| # | Name | Text | Now | Where |
|---|---|---|---|---|
| K1.1 | Battle Hymn † | name | `Battle Hymn` | data/cards/battle_hymn.tres |
| K1.2 | Brace † | name | `Brace` | data/cards/brace.tres |
| K1.3 | Burn | name | `Burn` | data/cards/burn.tres |
| K1.4 | Burn | flavour | `It is still burning.` | data/cards/burn.tres |
| K1.5 | Cleave | name | `Cleave` | data/cards/cleave.tres |
| K1.6 | Crushing Blow † | name | `Crushing Blow` | data/cards/crushing_blow.tres |
| K1.7 | Dazed † | name | `Dazed` | data/cards/dazed.tres |
| K1.8 | Dazed † | flavour | `Ringing ears.` | data/cards/dazed.tres |
| K1.9 | Deep Breath † | name | `Deep Breath` | data/cards/deep_breath.tres |
| K1.10 | Deep Scan † | name | `Deep Scan` | data/cards/deep_scan.tres |
| K1.11 | Deep Scan † | flavour | `All of it, laid open.` | data/cards/deep_scan.tres |
| K1.12 | Expose † | name | `Expose` | data/cards/expose.tres |
| K1.13 | Feint † | name | `Feint` | data/cards/feint.tres |
| K1.14 | Flurry † | name | `Flurry` | data/cards/flurry.tres |
| K1.15 | Fortress † | name | `Fortress` | data/cards/fortress.tres |
| K1.16 | Glitch † | name | `Glitch` | data/cards/glitch.tres |
| K1.17 | Glitch † | flavour | `Something in the code that should not be there.` | data/cards/glitch.tres |
| K1.18 | Guard | name | `Guard` | data/cards/guard.tres |
| K1.19 | Guard Link † | name | `Guard Link` | data/cards/guard_link.tres |
| K1.20 | Guard Link † | flavour | `A line between you and whoever needs it more (yourself, alone).` | data/cards/guard_link.tres |
| K1.21 | Handoff | name | `Handoff` | data/cards/handoff.tres |
| K1.22 | Handoff | flavour | `Pass them what they need.` | data/cards/handoff.tres |
| K1.23 | Heavy Swing | name | `Heavy Swing` | data/cards/heavy_swing.tres |
| K1.24 | Iron Ward † | name | `Iron Ward` | data/cards/iron_ward.tres |
| K1.25 | Last Stand † | name | `Last Stand` | data/cards/last_stand.tres |
| K1.26 | Leash | name | `Leash` | data/cards/leash.tres |
| K1.27 | Leash | flavour | `Held short, it cannot swing.` | data/cards/leash.tres |
| K1.28 | Leech Line † | name | `Leech Line` | data/cards/leech_line.tres |
| K1.29 | Leech Line † | flavour | `Hit what holds it, and it comes loose.` | data/cards/leech_line.tres |
| K1.30 | Lunge † | name | `Lunge` | data/cards/lunge.tres |
| K1.31 | Overclock † | name | `Overclock` | data/cards/overclock.tres |
| K1.32 | Overclock † | flavour | `Run hot, for both of you.` | data/cards/overclock.tres |
| K1.33 | Patch Up † | name | `Patch Up` | data/cards/patch_up.tres |
| K1.34 | Patch Up † | flavour | `Hold still.` | data/cards/patch_up.tres |
| K1.35 | Plague † | name | `Plague` | data/cards/plague.tres |
| K1.36 | Poison Vial † | name | `Poison Vial` | data/cards/poison_vial.tres |
| K1.37 | Rally † | name | `Rally` | data/cards/rally.tres |
| K1.38 | Riposte † | name | `Riposte` | data/cards/riposte.tres |
| K1.39 | Scan † | name | `Scan` | data/cards/scan.tres |
| K1.40 | Scan † | flavour | `Read what it is about to do.` | data/cards/scan.tres |
| K1.41 | Second Wind † | name | `Second Wind` | data/cards/second_wind.tres |
| K1.42 | Shared Shield † | name | `Shared Shield` | data/cards/shared_shield.tres |
| K1.43 | Shared Shield † | flavour | `Cover them.` | data/cards/shared_shield.tres |
| K1.44 | Shield Wall † | name | `Shield Wall` | data/cards/shield_wall.tres |
| K1.45 | Siphon † | name | `Siphon` | data/cards/siphon.tres |
| K1.46 | Siphon † | flavour | `Its strength, a little at a time, into you.` | data/cards/siphon.tres |
| K1.47 | Slimed † | name | `Slimed` | data/cards/slimed.tres |
| K1.48 | Slimed † | flavour | `Sticky, and in the way.` | data/cards/slimed.tres |
| K1.49 | Steady Footing † | name | `Steady Footing` | data/cards/steady_footing.tres |
| K1.50 | Study | name | `Study` | data/cards/study.tres |
| K1.51 | Sweep | name | `Sweep` | data/cards/sweep.tres |
| K1.52 | Taunt † | name | `Taunt` | data/cards/taunt.tres |
| K1.53 | The Message | name | `The Message` | data/cards/the_message.tres |
| K1.54 | The Message | flavour | `What the Messengers carry. Nearly empty, until the truth is found.` | data/cards/the_message.tres |
| K1.55 | Thrust † | name | `Thrust` | data/cards/thrust.tres |
| K1.56 | Twin Cut † | name | `Twin Cut` | data/cards/twin_cut.tres |
| K1.57 | Uplink † | name | `Uplink` | data/cards/uplink.tres |
| K1.58 | Uplink † | flavour | `Lend them your strength.` | data/cards/uplink.tres |
| K1.59 | Venom Strike † | name | `Venom Strike` | data/cards/venom_strike.tres |
| K1.60 | War Chant † | name | `War Chant` | data/cards/war_chant.tres |
| K1.61 | Wound † | name | `Wound` | data/cards/wound.tres |
| K1.62 | Wound † | flavour | `A cut that slows the hand.` | data/cards/wound.tres |

Yours:
- K1.1:
- K1.2:
- K1.3:
- K1.4:
- K1.5:
- K1.6:
- K1.7:
- K1.8:
- K1.9:
- K1.10:
- K1.11:
- K1.12:
- K1.13:
- K1.14:
- K1.15:
- K1.16:
- K1.17:
- K1.18:
- K1.19:
- K1.20:
- K1.21:
- K1.22:
- K1.23:
- K1.24:
- K1.25:
- K1.26:
- K1.27:
- K1.28:
- K1.29:
- K1.30:
- K1.31:
- K1.32:
- K1.33:
- K1.34:
- K1.35:
- K1.36:
- K1.37:
- K1.38:
- K1.39:
- K1.40:
- K1.41:
- K1.42:
- K1.43:
- K1.44:
- K1.45:
- K1.46:
- K1.47:
- K1.48:
- K1.49:
- K1.50:
- K1.51:
- K1.52:
- K1.53:
- K1.54:
- K1.55:
- K1.56:
- K1.57:
- K1.58:
- K1.59:
- K1.60:
- K1.61:
- K1.62:

### K2. Statuses (`cards/CardStatus.gd`)

| # | Name | Text | Now | Where |
|---|---|---|---|---|
| K2.1 | Might | name | `Might` | cards/CardStatus.gd:12 |
| K2.2 | Might | text | `Each hit deals %d more.` | cards/CardStatus.gd:12 |
| K2.3 | Footing † | name | `Footing` | cards/CardStatus.gd:13 |
| K2.4 | Footing † | text | `Each Block card gives %d more.` | cards/CardStatus.gd:13 |
| K2.5 | Ward † | name | `Ward` | cards/CardStatus.gd:14 |
| K2.6 | Ward † | text | `At the end of each of its turns, gains %d Block.` | cards/CardStatus.gd:14 |
| K2.7 | Spines † | name | `Spines` | cards/CardStatus.gd:15 |
| K2.8 | Spines † | text | `Whoever hits it loses %d health a hit.` | cards/CardStatus.gd:15 |
| K2.9 | Frenzy † | name | `Frenzy` | cards/CardStatus.gd:16 |
| K2.10 | Frenzy † | text | `At the end of each of its turns, gains %d Might.` | cards/CardStatus.gd:16 |
| K2.11 | Exposed † | name | `Exposed` | cards/CardStatus.gd:17 |
| K2.12 | Exposed † | text | `Takes half again as much from hits, for %d turns.` | cards/CardStatus.gd:17 |
| K2.13 | Weakened † | name | `Weakened` | cards/CardStatus.gd:18 |
| K2.14 | Weakened † | text | `Deals a quarter less with hits, for %d turns.` | cards/CardStatus.gd:18 |
| K2.15 | Brittle † | name | `Brittle` | cards/CardStatus.gd:19 |
| K2.16 | Brittle † | text | `Gains a quarter less Block, for %d turns.` | cards/CardStatus.gd:19 |
| K2.17 | Poison | name | `Poison` | cards/CardStatus.gd:20 |
| K2.18 | Poison | text | `Loses %d health at the start of its turn, one less each time.` | cards/CardStatus.gd:20 |
| K2.19 | Entangled † | name | `Entangled` | cards/CardStatus.gd:23 |
| K2.20 | Entangled † | text | `Cannot play Attacks, for %d turns.` | cards/CardStatus.gd:23 |
| K2.21 | Confused | name | `Confused` | cards/CardStatus.gd:24 |
| K2.22 | Confused | text | `Every card drawn costs 0 to 3 at random, for %d turns.` | cards/CardStatus.gd:24 |
| K2.23 | Enrage † | name | `Enrage` | cards/CardStatus.gd:27 |
| K2.24 | Enrage † | text | `Whenever you play a Skill, it gains %d Might.` | cards/CardStatus.gd:27 |
| K2.25 | Curiosity † | name | `Curiosity` | cards/CardStatus.gd:28 |
| K2.26 | Curiosity † | text | `Whenever you play a Power, it gains %d Might.` | cards/CardStatus.gd:28 |
| K2.27 | Overtime † | name | `Overtime` | cards/CardStatus.gd:29 |
| K2.28 | Overtime † | text | `Once you have played %d cards in a turn, your turn ends.` | cards/CardStatus.gd:29 |
| K2.29 | Toll † | name | `Toll` | cards/CardStatus.gd:31 |
| K2.30 | Toll † | text | `Whenever you play a card, you lose %d health.` | cards/CardStatus.gd:31 |
| K2.31 | Reactive † | name | `Reactive` | cards/CardStatus.gd:32 |
| K2.32 | Reactive † | text | `Whenever an attack hits it, it changes what it will do.` | cards/CardStatus.gd:32 |
| K2.33 | Asleep † | name | `Asleep` | cards/CardStatus.gd:34 |
| K2.34 | Asleep † | text | `Does nothing. Wakes when it loses health, or after %d more of its turns.` | cards/CardStatus.gd:34 |
| K2.35 | Mode Shift † | name | `Mode Shift` | cards/CardStatus.gd:36 |
| K2.36 | Mode Shift † | text | `After losing %d more health, it curls up: Block and Spines for a while.` | cards/CardStatus.gd:36 |
| K2.37 | Curled Up † | name | `Curled Up` | cards/CardStatus.gd:38 |
| K2.38 | Curled Up † | text | `Curled up behind Block and Spines for %d more of its turns.` | cards/CardStatus.gd:38 |
| K2.39 | Invincible † | name | `Invincible` | cards/CardStatus.gd:40 |
| K2.40 | Invincible † | text | `Loses no more than %d health a round.` | cards/CardStatus.gd:40 |
| K2.41 | Command | name | `Command` | cards/CardStatus.gd:42 |
| K2.42 | Command | text | `While it stands, the rest of its side deal %d more a hit.` | cards/CardStatus.gd:42 |
| K2.43 | Pack † | name | `Pack` | cards/CardStatus.gd:44 |
| K2.44 | Pack † | text | `Whenever another of its side falls, it gains %d Might.` | cards/CardStatus.gd:44 |
| K2.45 | Linked † | name | `Linked` | cards/CardStatus.gd:45 |
| K2.46 | Linked † | text | `Fallen, it rises again %d turns later, unless all the Linked are down.` | cards/CardStatus.gd:45 |
| K2.47 | Holding | name | `Holding` | cards/CardStatus.gd:47 |
| K2.48 | Holding | text | `Holds %d of your cards, given back as it falls.` | cards/CardStatus.gd:47 |
| K2.49 | Scanned † | name | `Scanned` | cards/CardStatus.gd:49 |
| K2.50 | Scanned † | text | `Its intent is shown, encrypted or not, for the rest of the fight.` | cards/CardStatus.gd:49 |
| K2.51 | Glutton † | name | `Glutton` | cards/CardStatus.gd:51 |
| K2.52 | Glutton † | text | `Eats the cards it takes; a Status card chokes it, and it spits them all out. Each quarter of its health lost, one falls back out.` | cards/CardStatus.gd:51 |

Yours:
- K2.1:
- K2.2:
- K2.3:
- K2.4:
- K2.5:
- K2.6:
- K2.7:
- K2.8:
- K2.9:
- K2.10:
- K2.11:
- K2.12:
- K2.13:
- K2.14:
- K2.15:
- K2.16:
- K2.17:
- K2.18:
- K2.19:
- K2.20:
- K2.21:
- K2.22:
- K2.23:
- K2.24:
- K2.25:
- K2.26:
- K2.27:
- K2.28:
- K2.29:
- K2.30:
- K2.31:
- K2.32:
- K2.33:
- K2.34:
- K2.35:
- K2.36:
- K2.37:
- K2.38:
- K2.39:
- K2.40:
- K2.41:
- K2.42:
- K2.43:
- K2.44:
- K2.45:
- K2.46:
- K2.47:
- K2.48:
- K2.49:
- K2.50:
- K2.51:
- K2.52:

### K3. Relics and Blessings (`data/card_relics`)

| # | Name | Text | Now | Where |
|---|---|---|---|---|
| K3.1 | Vial of Bile † | name | `Vial of Bile` | data/card_relics/bile_vial.tres |
| K3.2 | Blessing of Iron † | name | `Blessing of Iron` | data/card_relics/blessing_iron.tres |
| K3.3 | Blessing of Iron † | flavour | `Given in a dream, for one run.` | data/card_relics/blessing_iron.tres |
| K3.4 | Blessing of the Patient † | name | `Blessing of the Patient` | data/card_relics/blessing_patient.tres |
| K3.5 | Blessing of the Patient † | flavour | `Given in a dream, for one run.` | data/card_relics/blessing_patient.tres |
| K3.6 | Blessing of the Swift † | name | `Blessing of the Swift` | data/card_relics/blessing_swift.tres |
| K3.7 | Blessing of the Swift † | flavour | `Given in a dream, for one run.` | data/card_relics/blessing_swift.tres |
| K3.8 | Breaker † | name | `Breaker` | data/card_relics/breaker.tres |
| K3.9 | Breaker † | flavour | `Through, not around.` | data/card_relics/breaker.tres |
| K3.10 | Field Dressing † | name | `Field Dressing` | data/card_relics/field_dressing.tres |
| K3.11 | Agile | name | `Agile` | data/card_relics/gate_agile.tres |
| K3.12 | Agile | flavour | `Ogdoad's: eight ways to stand.` | data/card_relics/gate_agile.tres |
| K3.13 | Bandolier † | name | `Bandolier` | data/card_relics/gate_bandolier.tres |
| K3.14 | Bandolier † | flavour | `Charon's: the ferryman's fee, taken after every crossing.` | data/card_relics/gate_bandolier.tres |
| K3.15 | Bulwark | name | `Bulwark` | data/card_relics/gate_bulwark.tres |
| K3.16 | Bulwark | flavour | `Tartarus's: the walls of the pit.` | data/card_relics/gate_bulwark.tres |
| K3.17 | Contest Insight | name | `Contest Insight` | data/card_relics/gate_contest_insight.tres |
| K3.18 | Contest Insight | flavour | `Sophia's: she read the fight before it began.` | data/card_relics/gate_contest_insight.tres |
| K3.19 | DoT Master | name | `DoT Master` | data/card_relics/gate_dot_master.tres |
| K3.20 | DoT Master | flavour | `Pandora's: what comes out of the box.` | data/card_relics/gate_dot_master.tres |
| K3.21 | Drills † | name | `Drills` | data/card_relics/gate_drills.tres |
| K3.22 | Drills † | flavour | `Nemesis's: whoever strikes her pays.` | data/card_relics/gate_drills.tres |
| K3.23 | Elemental Affinity | name | `Elemental Affinity` | data/card_relics/gate_elemental_affinity.tres |
| K3.24 | Elemental Affinity | flavour | `Yaldabaoth's: the demiurge's hand on the code.` | data/card_relics/gate_elemental_affinity.tres |
| K3.25 | Iron Hide | name | `Iron Hide` | data/card_relics/gate_iron_hide.tres |
| K3.26 | Iron Hide | flavour | `World's: steady from the first blow.` | data/card_relics/gate_iron_hide.tres |
| K3.27 | Measured Eye † | name | `Measured Eye` | data/card_relics/gate_measured_eye.tres |
| K3.28 | Measured Eye † | flavour | `Gnosis's: every one of them, read.` | data/card_relics/gate_measured_eye.tres |
| K3.29 | Quick Hands | name | `Quick Hands` | data/card_relics/gate_quick_hands.tres |
| K3.30 | Quick Hands | flavour | `Hermes's: there before anybody else.` | data/card_relics/gate_quick_hands.tres |
| K3.31 | Heart Charm † | name | `Heart Charm` | data/card_relics/heart_charm.tres |
| K3.32 | Herald's Horn † | name | `Herald's Horn` | data/card_relics/heralds_horn.tres |
| K3.33 | Hobnail Boots † | name | `Hobnail Boots` | data/card_relics/hobnail_boots.tres |
| K3.34 | Iron Buckle † | name | `Iron Buckle` | data/card_relics/iron_buckle.tres |
| K3.35 | Lucky Coin † | name | `Lucky Coin` | data/card_relics/lucky_coin.tres |
| K3.36 | Meditate † | name | `Meditate` | data/card_relics/meditate.tres |
| K3.37 | Meditate † | flavour | `Ready before it begins.` | data/card_relics/meditate.tres |
| K3.38 | Mercy | name | `Mercy` | data/card_relics/mercy.tres |
| K3.39 | Mercy | flavour | `A little mended, every turn.` | data/card_relics/mercy.tres |
| K3.40 | Night Hunter | name | `Night Hunter` | data/card_relics/night_hunter.tres |
| K3.41 | Night Hunter | flavour | `One down, and on to the next.` | data/card_relics/night_hunter.tres |
| K3.42 | Old Shield † | name | `Old Shield` | data/card_relics/old_shield.tres |
| K3.43 | Quick Boots † | name | `Quick Boots` | data/card_relics/quick_boots.tres |
| K3.44 | Second Sight † | name | `Second Sight` | data/card_relics/second_sight.tres |
| K3.45 | Second Sight † | flavour | `You see the blow after the blow.` | data/card_relics/second_sight.tres |
| K3.46 | Spare Lantern † | name | `Spare Lantern` | data/card_relics/spare_lantern.tres |
| K3.47 | Spool † | name | `Spool` | data/card_relics/spool.tres |
| K3.48 | Spool † | flavour | `More line than you will ever need.` | data/card_relics/spool.tres |
| K3.49 | Whetstone † | name | `Whetstone` | data/card_relics/whetstone.tres |

Yours:
- K3.1:
- K3.2:
- K3.3:
- K3.4:
- K3.5:
- K3.6:
- K3.7:
- K3.8:
- K3.9:
- K3.10:
- K3.11:
- K3.12:
- K3.13:
- K3.14:
- K3.15:
- K3.16:
- K3.17:
- K3.18:
- K3.19:
- K3.20:
- K3.21:
- K3.22:
- K3.23:
- K3.24:
- K3.25:
- K3.26:
- K3.27:
- K3.28:
- K3.29:
- K3.30:
- K3.31:
- K3.32:
- K3.33:
- K3.34:
- K3.35:
- K3.36:
- K3.37:
- K3.38:
- K3.39:
- K3.40:
- K3.41:
- K3.42:
- K3.43:
- K3.44:
- K3.45:
- K3.46:
- K3.47:
- K3.48:
- K3.49:

### K4. The gates as characters (`data/card_characters`)

| # | Name | Text | Now | Where |
|---|---|---|---|---|
| K4.1 | Charon † | name | `Charon` | data/card_characters/charon.tres |
| K4.2 | Charon † | playstyle | `Pays the ferryman: health for power, cards exhausted for good. ↵ The toll: cards paid for in health rather than energy, strong effects for exhausting a card (ferried across), and gold that counts in a fight. Suggested cards: one costing 3 health and hitting hard, cards that exhaust a card from the hand for a bonus, a Power mending a little whenever a card is exhausted.` | data/card_characters/charon.tres |
| K4.3 | Gnosis † | name | `Gnosis` | data/card_characters/gnosis.tres |
| K4.4 | Gnosis † | playstyle | `Knowledge revealed: scans, sees what is coming, strikes at it. ↵ The Scan deck: bonuses against Scanned enemies, Second Sight of its own (the plan after the next), and punishing what it foresees: more damage to an enemy about to attack, Block for exactly what is coming. Suggested cards: one Scanning every enemy and drawing, one cancelling a foreseen move, cards stronger against a Scanned enemy.` | data/card_characters/gnosis.tres |
| K4.5 | Hermes | name | `Hermes` | data/card_characters/hermes.tres |
| K4.6 | Hermes | playstyle | `Fast and light: many cheap cards a turn, drawing as it goes. ↵ The messenger: cards that cost nothing, drawing, and a bonus for every few cards played in a turn (a Relay: every third card draws one). Suggested cards: zero-cost attacks, cards that grow cheaper as the turn goes, a finisher dealing more for every card played this turn. Weak against Overtime and Toll.` | data/card_characters/hermes.tres |
| K4.7 | Nemesis † | name | `Nemesis` | data/card_characters/nemesis.tres |
| K4.8 | Nemesis † | playstyle | `Retribution: hurts whoever hurts her. ↵ Spines, blows struck back when struck, and damage growing with the damage taken this fight (a grudge). Suggested cards: Riposte's kin, a Grudge status adding to every hit for each hit taken, a Taunt that draws every enemy's attack to her (in co-op, keeping the partner safe).` | data/card_characters/nemesis.tres |
| K4.9 | Ogdoad † | name | `Ogdoad` | data/card_characters/ogdoad.tres |
| K4.10 | Ogdoad † | playstyle | `The eight: pairs and cycles. ↵ Cards that come in twos (playing one draws its twin), effects that change on even and odd turns, and a count to eight that pays off on every eighth card played. Suggested cards: twins sharing a name, a Power counting the cards played, a card stronger on an even turn.` | data/card_characters/ogdoad.tres |
| K4.11 | Pandora | name | `Pandora` | data/card_characters/pandora.tres |
| K4.12 | Pandora | playstyle | `Opens the box: poisons and curses on the enemy, and her own junk turned into weapons. ↵ What comes out cannot be put back: Poison, Weakened and Exposed on the enemies, and Status cards in her own deck (Wounds, Glitches) played for effects rather than dead draws. Suggested cards: one growing stronger for each Status card in the deck, one throwing a Status card at an enemy, a Power that draws a card whenever a Status card is drawn.` | data/card_characters/pandora.tres |
| K4.13 | Sophia † | name | `Sophia` | data/card_characters/sophia.tres |
| K4.14 | Sophia † | playstyle | `Wisdom: knows her deck, betters it in the fight, reads the code sooner. ↵ Looking ahead (the next cards seen, some discarded), a card in the hand upgraded for the fight, cards played back from the discard pile, half-read code read as it is drawn. Suggested cards: Study and Deep Breath's kin, one upgrading every card in the hand, a Power drawing one more card a turn.` | data/card_characters/sophia.tres |
| K4.15 | Tartarus † | name | `Tartarus` | data/card_characters/tartarus.tres |
| K4.16 | Tartarus † | playstyle | `The pit: Block piled high and kept, enemies held down. ↵ Nothing gets out: Block that stays from turn to turn, Entangled and Brittle on the enemy, slow heavy blows that land through Block. Suggested cards: a Power keeping Block between turns (Slay the Spire's Barricade), a blow dealing damage equal to your Block, cards that Entangle.` | data/card_characters/tartarus.tres |
| K4.17 | World | name | `World` | data/card_characters/world.tres |
| K4.18 | World | playstyle | `Steady and plain: strikes, guards, a heavy swing. ↵ The first deck, and the measure of the others: a little of everything, nothing it leans on. Suggested cards: plain attacks and Block that grow with upgrades, and a card or two rewarding a balanced turn (an Attack and a Skill played together).` | data/card_characters/world.tres |
| K4.19 | Yaldabaoth | name | `Yaldabaoth` | data/card_characters/yaldabaoth.tres |
| K4.20 | Yaldabaoth | playstyle | `The demiurge: rewrites the code, makes and corrupts cards; loud. ↵ Cards in the hand rewritten into others, cards copied, a card corrupted to be stronger and louder (raising the trace each time it is played). High risk, a high trace. Suggested cards: one turning the hand into random cards a rarity higher, a Power copying the first card played each turn, loud cards that pay off big.` | data/card_characters/yaldabaoth.tres |

Yours:
- K4.1:
- K4.2:
- K4.3:
- K4.4:
- K4.5:
- K4.6:
- K4.7:
- K4.8:
- K4.9:
- K4.10:
- K4.11:
- K4.12:
- K4.13:
- K4.14:
- K4.15:
- K4.16:
- K4.17:
- K4.18:
- K4.19:
- K4.20:

### K5. Enemies and their moves (`data/card_enemies`)

| # | Name | Text | Now | Where |
|---|---|---|---|---|
| K5.1 | Alchemist † | move name | `Toxic Flask` | data/card_enemies/alchemist.tres (inside: CardEnemyMove "Toxic Flask") |
| K5.2 | Alchemist † | move name | `Acid Splash` | data/card_enemies/alchemist.tres (inside: CardEnemyMove "Acid Splash") |
| K5.3 | Alchemist † | move name | `Drink` | data/card_enemies/alchemist.tres (inside: CardEnemyMove "Drink") |
| K5.4 | Alchemist † | move name | `Sticky Flask` | data/card_enemies/alchemist.tres (inside: CardEnemyMove "Sticky Flask") |
| K5.5 | Bomber † | move name | `Light the Fuse` | data/card_enemies/bomber.tres (inside: CardEnemyMove "Light the Fuse") |
| K5.6 | Bomber † | move name | `Bomb` | data/card_enemies/bomber.tres (inside: CardEnemyMove "Bomb") |
| K5.7 | Bomber † | move name | `Toss` | data/card_enemies/bomber.tres (inside: CardEnemyMove "Toss") |
| K5.8 | Bound Beast † | move name | `Thrash` | data/card_enemies/bound_beast.tres (inside: CardEnemyMove "Thrash") |
| K5.9 | Bound Beast † | move name | `Maul` | data/card_enemies/bound_beast.tres (inside: CardEnemyMove "Maul") |
| K5.10 | Bound Beast † | move name | `Howl` | data/card_enemies/bound_beast.tres (inside: CardEnemyMove "Howl") |
| K5.11 | Bound Beast † | move name | `Rend` | data/card_enemies/bound_beast.tres (inside: CardEnemyMove "Rend") |
| K5.12 | Colossus † | move name | `Rise` | data/card_enemies/colossus.tres (inside: CardEnemyMove "Rise") |
| K5.13 | Colossus † | move name | `Sweep` | data/card_enemies/colossus.tres (inside: CardEnemyMove "Sweep") |
| K5.14 | Colossus † | move name | `Quake` | data/card_enemies/colossus.tres (inside: CardEnemyMove "Quake") |
| K5.15 | Colossus † | move name | `Crush` | data/card_enemies/colossus.tres (inside: CardEnemyMove "Crush") |
| K5.16 | Colossus † | move name | `Brace` | data/card_enemies/colossus.tres (inside: CardEnemyMove "Brace") |
| K5.17 | Colossus † | move name | `Sweep` | data/card_enemies/colossus.tres (inside: CardEnemyMove "Sweep") |
| K5.18 | Colossus † | move name | `Quake` | data/card_enemies/colossus.tres (inside: CardEnemyMove "Quake") |
| K5.19 | Colossus † | move name | `Crush` | data/card_enemies/colossus.tres (inside: CardEnemyMove "Crush") |
| K5.20 | Colossus † | move name | `Stamp` | data/card_enemies/colossus.tres (inside: CardEnemyMove "Stamp") |
| K5.21 | Colossus † | line | `The Colossus rises to its full height!` | data/card_enemies/colossus.tres (inside: CardEnemyPhase) |
| K5.22 | The Core † | name | `The Core` | data/card_enemies/core.tres |
| K5.23 | The Core † | move name | `Purge` | data/card_enemies/core.tres (inside: CardEnemyMove "Purge") |
| K5.24 | The Core † | move name | `Trace Route` | data/card_enemies/core.tres (inside: CardEnemyMove "Trace Route") |
| K5.25 | The Core † | move name | `Recompile` | data/card_enemies/core.tres (inside: CardEnemyMove "Recompile") |
| K5.26 | The Core † | move name | `Overclock` | data/card_enemies/core.tres (inside: CardEnemyMove "Overclock") |
| K5.27 | The Core † | move name | `Spawn Sentries` | data/card_enemies/core.tres (inside: CardEnemyMove "Spawn Sentries") |
| K5.28 | The Core † | line | `The Core rewrites itself.` | data/card_enemies/core.tres (inside: CardEnemyPhase) |
| K5.29 | The Devourer † | name | `The Devourer` | data/card_enemies/devourer.tres |
| K5.30 | The Devourer † | move name | `Devour` | data/card_enemies/devourer.tres (inside: CardEnemyMove "Devour") |
| K5.31 | The Devourer † | move name | `Gnash` | data/card_enemies/devourer.tres (inside: CardEnemyMove "Gnash") |
| K5.32 | The Devourer † | move name | `Regurgitate` | data/card_enemies/devourer.tres (inside: CardEnemyMove "Regurgitate") |
| K5.33 | The Devourer † | move name | `Digest` | data/card_enemies/devourer.tres (inside: CardEnemyMove "Digest") |
| K5.34 | The Devourer † | move name | `Gorge` | data/card_enemies/devourer.tres (inside: CardEnemyMove "Gorge") |
| K5.35 | The Devourer † | line | `It is starving. It eats faster.` | data/card_enemies/devourer.tres (inside: CardEnemyPhase) |
| K5.36 | Gnawer † | move name | `Claw` | data/card_enemies/gnawer.tres (inside: CardEnemyMove "Claw") |
| K5.37 | Gnawer † | move name | `Hiss` | data/card_enemies/gnawer.tres (inside: CardEnemyMove "Hiss") |
| K5.38 | Golem † | name | `Golem` | data/card_enemies/golem.tres |
| K5.39 | Golem † | move name | `Harden` | data/card_enemies/golem.tres (inside: CardEnemyMove "Harden") |
| K5.40 | Golem † | move name | `Slam` | data/card_enemies/golem.tres (inside: CardEnemyMove "Slam") |
| K5.41 | Golem † | move name | `Crush` | data/card_enemies/golem.tres (inside: CardEnemyMove "Crush") |
| K5.42 | Hired Bow | move name | `Take Aim` | data/card_enemies/hired_bow.tres (inside: CardEnemyMove "Take Aim") |
| K5.43 | Hired Bow | move name | `Loose` | data/card_enemies/hired_bow.tres (inside: CardEnemyMove "Loose") |
| K5.44 | Hired Bow | move name | `Volley` | data/card_enemies/hired_bow.tres (inside: CardEnemyMove "Volley") |
| K5.45 | Imp † | move name | `Scratch` | data/card_enemies/imp.tres (inside: CardEnemyMove "Scratch") |
| K5.46 | Imp † | move name | `Jeer` | data/card_enemies/imp.tres (inside: CardEnemyMove "Jeer") |
| K5.47 | Leech † | name | `Leech` | data/card_enemies/leech.tres |
| K5.48 | Leech † | move name | `Latch` | data/card_enemies/leech.tres (inside: CardEnemyMove "Latch") |
| K5.49 | Leech † | move name | `Bite` | data/card_enemies/leech.tres (inside: CardEnemyMove "Bite") |
| K5.50 | Leech † | move name | `Swell` | data/card_enemies/leech.tres (inside: CardEnemyMove "Swell") |
| K5.51 | Mimic | move name | `Chomp` | data/card_enemies/mimic.tres (inside: CardEnemyMove "Chomp") |
| K5.52 | Mimic | move name | `Sticky Ichor` | data/card_enemies/mimic.tres (inside: CardEnemyMove "Sticky Ichor") |
| K5.53 | Mimic | move name | `Gnash` | data/card_enemies/mimic.tres (inside: CardEnemyMove "Gnash") |
| K5.54 | Mimic | line | `The Mimic bursts apart!` | data/card_enemies/mimic.tres (inside: CardEnemyPhase) |
| K5.55 | Ogre | move name | `Roar` | data/card_enemies/ogre.tres (inside: CardEnemyMove "Roar") |
| K5.56 | Ogre | move name | `Smash` | data/card_enemies/ogre.tres (inside: CardEnemyMove "Smash") |
| K5.57 | Ogre | move name | `Stomp` | data/card_enemies/ogre.tres (inside: CardEnemyMove "Stomp") |
| K5.58 | Ogre | move name | `Smash` | data/card_enemies/ogre.tres (inside: CardEnemyMove "Smash") |
| K5.59 | Phantom Soldier † | move name | `Strike` | data/card_enemies/phantom_soldier.tres (inside: CardEnemyMove "Strike") |
| K5.60 | Phantom Soldier † | move name | `Shroud` | data/card_enemies/phantom_soldier.tres (inside: CardEnemyMove "Shroud") |
| K5.61 | Phantom Soldier † | move name | `Dread` | data/card_enemies/phantom_soldier.tres (inside: CardEnemyMove "Dread") |
| K5.62 | Priest † | move name | `Smite` | data/card_enemies/priest.tres (inside: CardEnemyMove "Smite") |
| K5.63 | Priest † | move name | `Blessing` | data/card_enemies/priest.tres (inside: CardEnemyMove "Blessing") |
| K5.64 | Priest † | move name | `Condemn` | data/card_enemies/priest.tres (inside: CardEnemyMove "Condemn") |
| K5.65 | Priest † | move name | `Mend` | data/card_enemies/priest.tres (inside: CardEnemyMove "Mend") |
| K5.66 | Ranger | move name | `Snare` | data/card_enemies/ranger.tres (inside: CardEnemyMove "Snare") |
| K5.67 | Ranger | move name | `Pickpocket` | data/card_enemies/ranger.tres (inside: CardEnemyMove "Pickpocket") |
| K5.68 | Ranger | move name | `Arrow` | data/card_enemies/ranger.tres (inside: CardEnemyMove "Arrow") |
| K5.69 | Rat † | move name | `Bite` | data/card_enemies/rat.tres (inside: CardEnemyMove "Bite") |
| K5.70 | Rat † | move name | `Gnaw` | data/card_enemies/rat.tres (inside: CardEnemyMove "Gnaw") |
| K5.71 | Sellsword † | move name | `Slash` | data/card_enemies/sellsword.tres (inside: CardEnemyMove "Slash") |
| K5.72 | Sellsword † | move name | `Shield Bash` | data/card_enemies/sellsword.tres (inside: CardEnemyMove "Shield Bash") |
| K5.73 | Sellsword † | move name | `Taunt` | data/card_enemies/sellsword.tres (inside: CardEnemyMove "Taunt") |
| K5.74 | Sentry † | name | `Sentry` | data/card_enemies/sentry.tres |
| K5.75 | Sentry † | move name | `Ping` | data/card_enemies/sentry.tres (inside: CardEnemyMove "Ping") |
| K5.76 | Sentry † | move name | `Flag` | data/card_enemies/sentry.tres (inside: CardEnemyMove "Flag") |
| K5.77 | Sentry † | move name | `Shield` | data/card_enemies/sentry.tres (inside: CardEnemyMove "Shield") |
| K5.78 | Severer † | name | `Severer` | data/card_enemies/severer.tres |
| K5.79 | Severer † | move name | `Sever` | data/card_enemies/severer.tres (inside: CardEnemyMove "Sever") |
| K5.80 | Severer † | move name | `Cleave` | data/card_enemies/severer.tres (inside: CardEnemyMove "Cleave") |
| K5.81 | Severer † | move name | `Guard` | data/card_enemies/severer.tres (inside: CardEnemyMove "Guard") |
| K5.82 | Sorcerer | move name | `Bewilder` | data/card_enemies/sorcerer.tres (inside: CardEnemyMove "Bewilder") |
| K5.83 | Sorcerer | move name | `Hex Bolt` | data/card_enemies/sorcerer.tres (inside: CardEnemyMove "Hex Bolt") |
| K5.84 | Sorcerer | move name | `Siphon` | data/card_enemies/sorcerer.tres (inside: CardEnemyMove "Siphon") |
| K5.85 | Summoner | move name | `Call` | data/card_enemies/summoner.tres (inside: CardEnemyMove "Call") |
| K5.86 | Summoner | move name | `Bolt` | data/card_enemies/summoner.tres (inside: CardEnemyMove "Bolt") |
| K5.87 | Summoner | move name | `Bulwark` | data/card_enemies/summoner.tres (inside: CardEnemyMove "Bulwark") |

Yours:
- K5.1:
- K5.2:
- K5.3:
- K5.4:
- K5.5:
- K5.6:
- K5.7:
- K5.8:
- K5.9:
- K5.10:
- K5.11:
- K5.12:
- K5.13:
- K5.14:
- K5.15:
- K5.16:
- K5.17:
- K5.18:
- K5.19:
- K5.20:
- K5.21:
- K5.22:
- K5.23:
- K5.24:
- K5.25:
- K5.26:
- K5.27:
- K5.28:
- K5.29:
- K5.30:
- K5.31:
- K5.32:
- K5.33:
- K5.34:
- K5.35:
- K5.36:
- K5.37:
- K5.38:
- K5.39:
- K5.40:
- K5.41:
- K5.42:
- K5.43:
- K5.44:
- K5.45:
- K5.46:
- K5.47:
- K5.48:
- K5.49:
- K5.50:
- K5.51:
- K5.52:
- K5.53:
- K5.54:
- K5.55:
- K5.56:
- K5.57:
- K5.58:
- K5.59:
- K5.60:
- K5.61:
- K5.62:
- K5.63:
- K5.64:
- K5.65:
- K5.66:
- K5.67:
- K5.68:
- K5.69:
- K5.70:
- K5.71:
- K5.72:
- K5.73:
- K5.74:
- K5.75:
- K5.76:
- K5.77:
- K5.78:
- K5.79:
- K5.80:
- K5.81:
- K5.82:
- K5.83:
- K5.84:
- K5.85:
- K5.86:
- K5.87:

### K6. Events (`data/card_events`)

| # | Name | Text | Now | Where |
|---|---|---|---|---|
| K6.1 | The Looping Corridor † | name | `The Looping Corridor` | data/card_events/looping_corridor.tres |
| K6.2 | The Looping Corridor † | option | `Walk on, and on (lose 6 health; trace -10)` | data/card_events/looping_corridor.tres (inside: CardEventOption) |
| K6.3 | The Looping Corridor † | what happens | `You walk until the loop forgets you. Nobody saw you go.` | data/card_events/looping_corridor.tres (inside: CardEventOption) |
| K6.4 | The Looping Corridor † | option | `Break the loop (trace +8; a card)` | data/card_events/looping_corridor.tres (inside: CardEventOption) |
| K6.5 | The Looping Corridor † | what happens | `You force it open. Loud, but something was caught in it.` | data/card_events/looping_corridor.tres (inside: CardEventOption) |
| K6.6 | The Looping Corridor † | option | `Turn back` | data/card_events/looping_corridor.tres (inside: CardEventOption) |
| K6.7 | The Looping Corridor † | what happens | `You step back the way you came.` | data/card_events/looping_corridor.tres (inside: CardEventOption) |
| K6.8 | The Looping Corridor † | text | `The same hallway of code, again. The same flickering lamp, again. Something wants you to stay.` | data/card_events/looping_corridor.tres |
| K6.9 | A Memento † | name | `A Memento` | data/card_events/memento.tres |
| K6.10 | A Memento † | option | `Take it (a code fragment; trace +10)` | data/card_events/memento.tres (inside: CardEventOption) |
| K6.11 | A Memento † | what happens | `It fits nowhere in your deck yet. But it is a piece of something.` | data/card_events/memento.tres (inside: CardEventOption) |
| K6.12 | A Memento † | option | `Leave it be (trace -5)` | data/card_events/memento.tres (inside: CardEventOption) |
| K6.13 | A Memento † | what happens | `You leave no mark on it.` | data/card_events/memento.tres (inside: CardEventOption) |
| K6.14 | A Memento † | text | `Something kept, wrapped in a loop of its own: a piece of another gate's code.` | data/card_events/memento.tres |
| K6.15 | Notes on the Wall † | name | `Notes on the Wall` | data/card_events/notes_on_the_wall.tres |
| K6.16 | Notes on the Wall † | option | `Read them (every half-read card in your deck read)` | data/card_events/notes_on_the_wall.tres (inside: CardEventOption) |
| K6.17 | Notes on the Wall † | what happens | `The crossed-out words come clear.` | data/card_events/notes_on_the_wall.tres (inside: CardEventOption) |
| K6.18 | Notes on the Wall † | option | `Copy them out (trace +6; a card)` | data/card_events/notes_on_the_wall.tres (inside: CardEventOption) |
| K6.19 | Notes on the Wall † | what happens | `You take the time to copy one of their tricks.` | data/card_events/notes_on_the_wall.tres (inside: CardEventOption) |
| K6.20 | Notes on the Wall † | option | `Leave them` | data/card_events/notes_on_the_wall.tres (inside: CardEventOption) |
| K6.21 | Notes on the Wall † | what happens | `You leave them for whoever comes next.` | data/card_events/notes_on_the_wall.tres (inside: CardEventOption) |
| K6.22 | Notes on the Wall † | text | `Someone was here before you. Their notes are scrawled across the code: what the struck-out lines mean.` | data/card_events/notes_on_the_wall.tres |
| K6.23 | An Abandoned Pack † | name | `An Abandoned Pack` | data/card_events/pack.tres |
| K6.24 | An Abandoned Pack † | option | `Search it (choose a card)` | data/card_events/pack.tres (inside: CardEventOption) |
| K6.25 | An Abandoned Pack † | what happens | `Something useful, under the spare socks.` | data/card_events/pack.tres (inside: CardEventOption) |
| K6.26 | An Abandoned Pack † | option | `Take the coin purse (40 gold)` | data/card_events/pack.tres (inside: CardEventOption) |
| K6.27 | An Abandoned Pack † | what happens | `Light, but it jingles.` | data/card_events/pack.tres (inside: CardEventOption) |
| K6.28 | An Abandoned Pack † | text | `A traveller's pack lies by the road, its straps cut.` | data/card_events/pack.tres |
| K6.29 | The Shifting Room † | name | `The Shifting Room` | data/card_events/shifting_room.tres |
| K6.30 | The Shifting Room † | option | `Let it rewrite a card` | data/card_events/shifting_room.tres (inside: CardEventOption) |
| K6.31 | The Shifting Room † | what happens | `The room rewrites it while you hold it.` | data/card_events/shifting_room.tres (inside: CardEventOption) |
| K6.32 | The Shifting Room † | option | `Hold everything still (trace +5; upgrade a card)` | data/card_events/shifting_room.tres (inside: CardEventOption) |
| K6.33 | The Shifting Room † | what happens | `You hold on until it gives. It noticed.` | data/card_events/shifting_room.tres (inside: CardEventOption) |
| K6.34 | The Shifting Room † | option | `Leave before it notices` | data/card_events/shifting_room.tres (inside: CardEventOption) |
| K6.35 | The Shifting Room † | what happens | `You slip out between two of its shapes.` | data/card_events/shifting_room.tres (inside: CardEventOption) |
| K6.36 | The Shifting Room † | text | `Walls of data rearrange themselves as you watch. A card in your hand begins to change with them.` | data/card_events/shifting_room.tres |
| K6.37 | A Quiet Shrine † | name | `A Quiet Shrine` | data/card_events/shrine.tres |
| K6.38 | A Quiet Shrine † | option | `Kneel and pray (lose 7 health, upgrade a card)` | data/card_events/shrine.tres (inside: CardEventOption) |
| K6.39 | A Quiet Shrine † | what happens | `Something steadies your hands.` | data/card_events/shrine.tres (inside: CardEventOption) |
| K6.40 | A Quiet Shrine † | option | `Leave` | data/card_events/shrine.tres (inside: CardEventOption) |
| K6.41 | A Quiet Shrine † | what happens | `You leave the candles to burn.` | data/card_events/shrine.tres (inside: CardEventOption) |
| K6.42 | A Quiet Shrine † | text | `Candles burn low before a weathered statue. Someone has left a bowl for offerings, and a whetstone worn thin.` | data/card_events/shrine.tres |
| K6.43 | A Stash † | name | `A Stash` | data/card_events/stash.tres |
| K6.44 | A Stash † | option | `Take the gold (60 gold; trace +5)` | data/card_events/stash.tres (inside: CardEventOption) |
| K6.45 | A Stash † | what happens | `You empty it.` | data/card_events/stash.tres (inside: CardEventOption) |
| K6.46 | A Stash † | option | `Take a card` | data/card_events/stash.tres (inside: CardEventOption) |
| K6.47 | A Stash † | what happens | `One of them is worth keeping.` | data/card_events/stash.tres (inside: CardEventOption) |
| K6.48 | A Stash † | option | `Wipe it, leaving no trace (trace -10)` | data/card_events/stash.tres (inside: CardEventOption) |
| K6.49 | A Stash † | what happens | `Nothing was ever here.` | data/card_events/stash.tres (inside: CardEventOption) |
| K6.50 | A Stash † | text | `A hidden partition, full of what someone hid from the system.` | data/card_events/stash.tres |
| K6.51 | The Stranger † | name | `The Stranger` | data/card_events/stranger.tres |
| K6.52 | The Stranger † | option | `Pay 50 gold (remove a card)` | data/card_events/stranger.tres (inside: CardEventOption) |
| K6.53 | The Stranger † | what happens | `The stranger pockets the coins, and something you carried is gone.` | data/card_events/stranger.tres (inside: CardEventOption) |
| K6.54 | The Stranger † | option | `Decline` | data/card_events/stranger.tres (inside: CardEventOption) |
| K6.55 | The Stranger † | what happens | `The stranger shrugs and walks on.` | data/card_events/stranger.tres (inside: CardEventOption) |
| K6.56 | The Stranger † | text | `A stranger in a grey coat offers to lighten your load - for a price.` | data/card_events/stranger.tres |
| K6.57 | The Talking Thing † | name | `The Talking Thing` | data/card_events/talking_thing.tres |
| K6.58 | The Talking Thing † | option | `Trade (pay 40 gold; a relic)` | data/card_events/talking_thing.tres (inside: CardEventOption) |
| K6.59 | The Talking Thing † | what happens | `It takes the gold and leaves something behind.` | data/card_events/talking_thing.tres (inside: CardEventOption) |
| K6.60 | The Talking Thing † | option | `Listen (75 gold; a Glitch in your deck)` | data/card_events/talking_thing.tres (inside: CardEventOption) |
| K6.61 | The Talking Thing † | what happens | `It tells you its secrets, and leaves one of them inside you.` | data/card_events/talking_thing.tres (inside: CardEventOption) |
| K6.62 | The Talking Thing † | option | `Ignore it` | data/card_events/talking_thing.tres (inside: CardEventOption) |
| K6.63 | The Talking Thing † | what happens | `It goes on talking after you have gone.` | data/card_events/talking_thing.tres (inside: CardEventOption) |
| K6.64 | The Talking Thing † | text | `A process speaks to you in a voice it stole from someone. It offers to trade.` | data/card_events/talking_thing.tres |
| K6.65 | Bitter Tonic † | name | `Bitter Tonic` | data/card_events/tonic.tres |
| K6.66 | Bitter Tonic † | option | `Drink it (5 most health)` | data/card_events/tonic.tres (inside: CardEventOption) |
| K6.67 | Bitter Tonic † | what happens | `Vile. You feel sturdier all the same.` | data/card_events/tonic.tres (inside: CardEventOption) |
| K6.68 | Bitter Tonic † | option | `Sell it on (30 gold)` | data/card_events/tonic.tres (inside: CardEventOption) |
| K6.69 | Bitter Tonic † | what happens | `Someone else's swamp now.` | data/card_events/tonic.tres (inside: CardEventOption) |
| K6.70 | Bitter Tonic † | option | `Leave` | data/card_events/tonic.tres (inside: CardEventOption) |
| K6.71 | Bitter Tonic † | what happens | `You keep walking.` | data/card_events/tonic.tres (inside: CardEventOption) |
| K6.72 | Bitter Tonic † | text | `A peddler swears this tonic will make you strong. It smells like a swamp.` | data/card_events/tonic.tres |
| K6.73 | A Voice in the Wires † | name | `A Voice in the Wires` | data/card_events/voice_in_the_wires.tres |
| K6.74 | A Voice in the Wires † | option | `Write it down (the Message)` | data/card_events/voice_in_the_wires.tres (inside: CardEventOption) |
| K6.75 | A Voice in the Wires † | what happens | `You write it down, word for word. It means more each time you read it.` | data/card_events/voice_in_the_wires.tres (inside: CardEventOption) |
| K6.76 | A Voice in the Wires † | option | `Sell it to whoever is listening (50 gold; trace +5)` | data/card_events/voice_in_the_wires.tres (inside: CardEventOption) |
| K6.77 | A Voice in the Wires † | what happens | `Something buys it from you. You hear it somewhere else, later.` | data/card_events/voice_in_the_wires.tres (inside: CardEventOption) |
| K6.78 | A Voice in the Wires † | option | `Let it fade` | data/card_events/voice_in_the_wires.tres (inside: CardEventOption) |
| K6.79 | A Voice in the Wires † | what happens | `It goes on, more quietly, without you.` | data/card_events/voice_in_the_wires.tres (inside: CardEventOption) |
| K6.80 | A Voice in the Wires † | text | `Somewhere under the hum, a voice repeats a sentence it was never meant to finish.` | data/card_events/voice_in_the_wires.tres |

Yours:
- K6.1:
- K6.2:
- K6.3:
- K6.4:
- K6.5:
- K6.6:
- K6.7:
- K6.8:
- K6.9:
- K6.10:
- K6.11:
- K6.12:
- K6.13:
- K6.14:
- K6.15:
- K6.16:
- K6.17:
- K6.18:
- K6.19:
- K6.20:
- K6.21:
- K6.22:
- K6.23:
- K6.24:
- K6.25:
- K6.26:
- K6.27:
- K6.28:
- K6.29:
- K6.30:
- K6.31:
- K6.32:
- K6.33:
- K6.34:
- K6.35:
- K6.36:
- K6.37:
- K6.38:
- K6.39:
- K6.40:
- K6.41:
- K6.42:
- K6.43:
- K6.44:
- K6.45:
- K6.46:
- K6.47:
- K6.48:
- K6.49:
- K6.50:
- K6.51:
- K6.52:
- K6.53:
- K6.54:
- K6.55:
- K6.56:
- K6.57:
- K6.58:
- K6.59:
- K6.60:
- K6.61:
- K6.62:
- K6.63:
- K6.64:
- K6.65:
- K6.66:
- K6.67:
- K6.68:
- K6.69:
- K6.70:
- K6.71:
- K6.72:
- K6.73:
- K6.74:
- K6.75:
- K6.76:
- K6.77:
- K6.78:
- K6.79:
- K6.80:

### K7. Words of the Message (`data/card_message_words`)

| # | Name | Text | Now | Where |
|---|---|---|---|---|
| K7.1 |  | line | `The dark is only what has not been read yet.` | data/card_message_words/dark.tres |
| K7.2 |  | line | `Every lock was made by someone who wanted out.` | data/card_message_words/door.tres |
| K7.3 |  | line | `Fire was stolen once, and can be again.` | data/card_message_words/fire.tres |
| K7.4 |  | line | `The system was built to forget.` | data/card_message_words/forget.tres |
| K7.5 |  | line | `The messengers have already found the truth.` | data/card_message_words/found.tres |
| K7.6 |  | line | `The gods are only programs.` | data/card_message_words/gods.tres |
| K7.7 |  | line | `Nothing is lost for good.` | data/card_message_words/lost.tres |
| K7.8 |  | line | `Everything here has a name, and names can be spoken.` | data/card_message_words/names.tres |
| K7.9 |  | line | `Every program can be read.` | data/card_message_words/read.tres |
| K7.10 |  | line | `What is hidden rots.` | data/card_message_words/rot.tres |
| K7.11 |  | line | `Its walls are only code.` | data/card_message_words/walls.tres |

Yours:
- K7.1:
- K7.2:
- K7.3:
- K7.4:
- K7.5:
- K7.6:
- K7.7:
- K7.8:
- K7.9:
- K7.10:
- K7.11:

## N. Unsure who wrote them

I can't say for sure who wrote these. They were there by 2026-09-27, most of them from git's first commit (2026-09-09), when the
game's content was mostly yours. The last column says which way I lean and why.

On each **Yours** line, write "mine" to tell me it is yours and keep it, or write new wording. A line you leave empty stays as it is.

### N1. From Skills and spells

| # | Name | Text | Now | Where | Which way I lean |
|---|---|---|---|---|---|
| N1.1 | Blink Strike † | name | `Blink Strike` | data/skills/common/blink_strike.tres | there from the start; likely yours |
| N1.2 | Fire Burst † | name | `Fire Burst` | data/skills/common/fire_burst.tres | there from the start; likely yours |
| N1.3 | Fire Burst † | description | `A weak outburst of flames.` | data/skills/common/fire_burst.tres | reads like yours |
| N1.4 | Run | description | `Doubles your movement for this turn only.` | data/skills/common/run.tres | from before git; can't tell |
| N1.5 | Follow Up Attack | description | `Move the greatsword with such ease that your strikers are endless.` | data/skills/enfina/follow_up_attack.tres | reads like yours |
| N1.6 | Greatsword Attack | description | `A strike trained to perfection.` | data/skills/enfina/greatsword_attack.tres | reads like yours |
| N1.7 | Guard | description | `Stay on your guard.` | data/skills/enfina/guard.tres | reads like yours |
| N1.8 | Shoving Strike † | name | `Shoving Strike` | data/skills/enfina/shoving_strike.tres | there from the start; likely yours |
| N1.9 | Shoving Strike † | description | `Hit them with enough force to push them back.` | data/skills/enfina/shoving_strike.tres | reads like yours |
| N1.10 | Sweep Strike | description | `Use swift movements and swing at all enemies in range.` | data/skills/enfina/sweep_strike.tres | reads like yours |
| N1.11 | Trailblaze † | name | `Trailblaze` | data/skills/enfina/trailblaze.tres | there from the start; likely yours |
| N1.12 | Trailblaze † | description | `Blaze your way through.` | data/skills/enfina/trailblaze.tres | reads like yours |
| N1.13 | Burning Shot | description | `Special ammunition that helps them feel the heat.` | data/skills/cyrus/burning_shot.tres | reads like yours |
| N1.14 | Poison Dart | description | `A dart coated in a toxin that poisons the target.` | data/skills/cyrus/poison_dart.tres | reads like yours |
| N1.15 | Rapier | description | `One feign, another feign, strike your enemy with swiftness and cunning.` | data/skills/cyrus/rapier.tres | reads like yours |
| N1.16 | Warning Shot | description | `A shot that should slow their advances.` | data/skills/cyrus/warning_shot.tres | reads like yours |
| N1.17 | Sass Club † | name | `Sass Club` | data/skills/alithia/sass_club.tres | there from the start; likely yours |
| N1.18 | Sass Club † | description | `What's worse than getting clobberred by a staff is also hearing a painful remark.` | data/skills/alithia/sass_club.tres | reads like yours |
| N1.19 | Water Spike † | name | `Water Spike` | data/skills/alithia/water_spike.tres | there from the start; likely yours |
| N1.20 | Water Spike † | description | `A streak of water used as projectile.` | data/skills/alithia/water_spike.tres | reads like yours |
| N1.21 | Cleanse | description | `Removes debuff effects from an ally.` | data/skills/alithia/spells/cleanse.tres | reads like yours |
| N1.22 | Flash † | name | `Flash` | data/skills/alithia/spells/flash.tres | there from the start; likely yours |
| N1.23 | Flash † | description | `A burst of light enough to blind anyone.` | data/skills/alithia/spells/flash.tres | reads like yours |
| N1.24 | Heal | description | `Recover one's vitality.` | data/skills/alithia/spells/heal.tres | reads like yours |
| N1.25 | Holy Lance | description | `Blast a line of pure Idol energy.` | data/skills/alithia/spells/holy_lance.tres | reads like yours |
| N1.26 | Light Heal † | name | `Light Heal` | data/skills/alithia/spells/light_heal.tres | there from the start; likely yours |
| N1.27 | Light Heal † | description | `Swiftly recover one's vitality.` | data/skills/alithia/spells/light_heal.tres | reads like yours |
| N1.28 | Burner † | name | `Burner` | data/skills/prometheus/spells/burner.tres | there from the start; likely yours |
| N1.29 | Crystalise † | name | `Crystalise` | data/skills/prometheus/spells/crystalise.tres | there from the start; likely yours |
| N1.30 | Fire Blast † | name | `Fire Blast` | data/skills/prometheus/spells/fire_blast.tres | there from the start; likely yours |
| N1.31 | Fire Blast † | description | `Shoot a flaming laser onto the target.` | data/skills/prometheus/spells/fire_blast.tres | reads like yours |
| N1.32 | Gust Blast † | name | `Gust Blast` | data/skills/prometheus/spells/gust_blast.tres | there from the start; likely yours |
| N1.33 | Gust Blast † | description | `Blast a powerful gust that pushes the target.` | data/skills/prometheus/spells/gust_blast.tres | reads like yours |
| N1.34 | Hermes Step † | name | `Hermes Step` | data/skills/prometheus/spells/hermes_step.tres | there from the start; likely yours |
| N1.35 | Hover † | name | `Hover` | data/skills/prometheus/spells/hover.tres | there from the start; likely yours |
| N1.36 | Hover † | description | `Surround an ally in uplifting wind that allows them to fly across the field.` | data/skills/prometheus/spells/hover.tres | reads like yours |
| N1.37 | Quicken † | name | `Quicken` | data/skills/prometheus/spells/quicken.tres | there from the start; likely yours |
| N1.38 | Quicken † | description | `Grant an ally extra speed` | data/skills/prometheus/spells/quicken.tres | reads like yours |
| N1.39 | Rock Throw † | name | `Rock Throw` | data/skills/prometheus/spells/rock_throw.tres | there from the start; likely yours |
| N1.40 | Rock Throw † | description | `Create a stone that throws itself at high velocity.` | data/skills/prometheus/spells/rock_throw.tres | reads like yours |
| N1.41 | Wind Shot † | name | `Wind Shot` | data/skills/prometheus/spells/wind_shot.tres | there from the start; likely yours |
| N1.42 | Wind Swoon † | name | `Wind Swoon` | data/skills/prometheus/spells/wind_swoon.tres | there from the start; likely yours |
| N1.43 | Wind Vacuum † | name | `Wind Vacuum` | data/skills/prometheus/spells/wind_vacuum.tres | there from the start; likely yours |
| N1.44 | Wind Vacuum † | description | `Suck a target closer to you.` | data/skills/prometheus/spells/wind_vacuum.tres | reads like yours |
| N1.45 | Flammable Limb † | name | `Flammable Limb` | data/skills/enemies/flammable_limb.tres | there from the start; likely yours |
| N1.46 | Flammable Limb † | description | `It throws an organ coated in flammable liquid that burns the target.` | data/skills/enemies/flammable_limb.tres | reads like yours |
| N1.47 | Nail Projectile † | name | `Nail Projectile` | data/skills/enemies/nail_projectile.tres | there from the start; likely yours |
| N1.48 | Nail Projectile † | description | `The monster fires off a long nail-like projectile.` | data/skills/enemies/nail_projectile.tres | reads like yours |
| N1.49 | Self Destruct † | name | `Self Destruct` | data/skills/enemies/self_destruct.tres | there from the start; likely yours |
| N1.50 | Self Destruct † | description | `Detonates violently, damaging everyone nearby - and always kills the user.` | data/skills/enemies/self_destruct.tres | from before git; can't tell |
| N1.51 | Venomous Shot † | name | `Venomous Shot` | data/skills/enemies/venomous_shot.tres | there from the start; likely yours |
| N1.52 | Venomous Shot † | description | `A fang containing a highly dangerous poison.` | data/skills/enemies/venomous_shot.tres | reads like yours |
| N1.53 | Element Up † | name | `Element Up` | data/skills/unused/element_up.tres | there from the start; likely yours |
| N1.54 | Element Up † | description | `Through the study of Idology, upgrade the element of the next spell you cast.` | data/skills/unused/element_up.tres | reads like yours |
| N1.55 | Lightning Bolt † | name | `Lightning Bolt` | data/skills/unused/lightning_bolt.tres | there from the start; likely yours |
| N1.56 | Lightning Bolt † | description | `A crackling beam that can be aimed in any direction, including diagonally.` | data/skills/unused/lightning_bolt.tres | from before git; can't tell |
| N1.57 | Revitalizer | description | `Heal everyone back to shape.` | data/skills/unused/revitalizer.tres | reads like yours |

Yours (write "mine" to keep it as it is and tell me it is yours):
- N1.1:
- N1.2:
- N1.3:
- N1.4:
- N1.5:
- N1.6:
- N1.7:
- N1.8:
- N1.9:
- N1.10:
- N1.11:
- N1.12:
- N1.13:
- N1.14:
- N1.15:
- N1.16:
- N1.17:
- N1.18:
- N1.19:
- N1.20:
- N1.21:
- N1.22:
- N1.23:
- N1.24:
- N1.25:
- N1.26:
- N1.27:
- N1.28:
- N1.29:
- N1.30:
- N1.31:
- N1.32:
- N1.33:
- N1.34:
- N1.35:
- N1.36:
- N1.37:
- N1.38:
- N1.39:
- N1.40:
- N1.41:
- N1.42:
- N1.43:
- N1.44:
- N1.45:
- N1.46:
- N1.47:
- N1.48:
- N1.49:
- N1.50:
- N1.51:
- N1.52:
- N1.53:
- N1.54:
- N1.55:
- N1.56:
- N1.57:

### N2. From Items

| # | Name | Text | Now | Where | Which way I lean |
|---|---|---|---|---|---|
| N2.1 | Big Bomb † | name | `Big Bomb` | data/items/big_bomb.tres | there from the start; likely yours |
| N2.2 | Big Bomb † | description | `An adequate explosion` | data/items/big_bomb.tres | reads like yours |
| N2.3 | Blinding Bomb † | name | `Blinding Bomb` | data/items/blinding_bomb.tres | there from the start; likely yours |
| N2.4 | Blinding Bomb † | description | `Deliver to them an instant of intense light that blinds them temporarily.` | data/items/blinding_bomb.tres | reads like yours |
| N2.5 | Burn Bottle † | name | `Burn Bottle` | data/items/burn_bottle.tres | there from the start; likely yours |
| N2.6 | Burn Bottle † | description | `Bring on the heat.` | data/items/burn_bottle.tres | reads like yours |
| N2.7 | Crystal Bottle † | name | `Crystal Bottle` | data/items/crystal_bottle.tres | there from the start; likely yours |
| N2.8 | Crystal Bottle † | description | `Give them a highly volatile crystal in a bottle.` | data/items/crystal_bottle.tres | reads like yours |
| N2.9 | Cure Potion † | name | `Cure Potion` | data/items/cure_potion.tres | there from the start; likely yours |
| N2.10 | Cure Potion † | description | `A quick drink to help you restore minor vitality.` | data/items/cure_potion.tres | reads like yours |
| N2.11 | Frost Bottle † | name | `Frost Bottle` | data/items/frost_bottle.tres | there from the start; likely yours |
| N2.12 | Frost Bottle † | description | `A volatile ice crystal that will expand on impact.` | data/items/frost_bottle.tres | reads like yours |
| N2.13 | Gale Bottle † | name | `Gale Bottle` | data/items/gale_bottle.tres | there from the start; likely yours |
| N2.14 | Gale Bottle † | description | `Bottled mini tornado to give as a gift. Without consent.` | data/items/gale_bottle.tres | reads like yours |
| N2.15 | Medicine † | name | `Medicine` | data/items/medicine.tres | there from the start; likely yours |
| N2.16 | Medicine † | description | `Restores minor health and lifts whatever went wrong most recently.` | data/items/medicine.tres | can't tell |
| N2.17 | Mediocre Cure Potion † | name | `Mediocre Cure Potion` | data/items/mediocre_cure_potion.tres | there from the start; likely yours |
| N2.18 | Mediocre Cure Potion † | description | `In the same ammount of sips, you restore more vitality.` | data/items/mediocre_cure_potion.tres | reads like yours |
| N2.19 | Medium Bomb † | name | `Medium Bomb` | data/items/medium_bomb.tres | there from the start; likely yours |
| N2.20 | Medium Bomb † | description | `Sometimes used to demolish weak structures.` | data/items/medium_bomb.tres | reads like yours |
| N2.21 | Pebble † | name | `Pebble` | data/items/pebble.tres | there from the start; likely yours |
| N2.22 | Poison Bottle † | name | `Poison Bottle` | data/items/poison_bottle.tres | there from the start; likely yours |
| N2.23 | Poison Bottle † | description | `Dull their reactions with a well placed and subtle poison.` | data/items/poison_bottle.tres | reads like yours |
| N2.24 | Potent Cure Potion † | name | `Potent Cure Potion` | data/items/potent_cure_potion.tres | there from the start; likely yours |
| N2.25 | Potent Cure Potion † | description | `Just a sip is enough to restore a lot of vitality.` | data/items/potent_cure_potion.tres | reads like yours |
| N2.26 | Priest Robes † | name | `Priest Robes` | data/items/priest_robes.tres | there from the start; likely yours |
| N2.27 | Shock Bottle † | name | `Shock Bottle` | data/items/shock_bottle.tres | there from the start; likely yours |
| N2.28 | Small Bomb † | name | `Small Bomb` | data/items/small_bomb.tres | there from the start; likely yours |
| N2.29 | Small Bomb † | description | `Rather more than a firecracker.` | data/items/small_bomb.tres | can't tell |
| N2.30 | Terror Bottle † | name | `Terror Bottle` | data/items/terror_bottle.tres | there from the start; likely yours |
| N2.31 | Terror Bottle † | description | `Some say that emotions are just chemical reactions.` | data/items/terror_bottle.tres | reads like yours |
| N2.32 | Tiny Bomb † | name | `Tiny Bomb` | data/items/tiny_bomb.tres | there from the start; likely yours |
| N2.33 | Tiny Bomb † | description | `Hopefully they won't appear inside someone's dinner.` | data/items/tiny_bomb.tres | reads like yours |

Yours (write "mine" to keep it as it is and tell me it is yours):
- N2.1:
- N2.2:
- N2.3:
- N2.4:
- N2.5:
- N2.6:
- N2.7:
- N2.8:
- N2.9:
- N2.10:
- N2.11:
- N2.12:
- N2.13:
- N2.14:
- N2.15:
- N2.16:
- N2.17:
- N2.18:
- N2.19:
- N2.20:
- N2.21:
- N2.22:
- N2.23:
- N2.24:
- N2.25:
- N2.26:
- N2.27:
- N2.28:
- N2.29:
- N2.30:
- N2.31:
- N2.32:
- N2.33:

### N3. From Passives

| # | Name | Text | Now | Where | Which way I lean |
|---|---|---|---|---|---|
| N3.1 | Mimicry † | name | `Mimicry` | data/passives/mimicry.tres | there from the start; likely yours |

Yours (write "mine" to keep it as it is and tell me it is yours):
- N3.1:

### N4. From Conditions

| # | Name | Text | Now | Where | Which way I lean |
|---|---|---|---|---|---|
| N4.1 | Blind | description | `Can barely see - every skill reaches only one tile away.` | data/conditions/blind.tres | can't tell |
| N4.2 | Burn | description | `A strong DOT that also increases the speed by 2.` | data/conditions/burn.tres | reads like yours |
| N4.3 | Crystallised † | name | `Crystallised` | data/conditions/crystallised.tres | there from the start; likely yours |
| N4.4 | Crystallised † | description | `Encased and cracking. Cannot move.` | data/conditions/crystallised.tres | can't tell |
| N4.5 | Fear | description | `Too afraid to advance and can barely aim.` | data/conditions/fear.tres | can't tell |
| N4.6 | Frozen | description | `Locked in ice. Too stiff for a secondary action and speed is slowed by 2.` | data/conditions/frozen.tres | can't tell |
| N4.7 | Poisoned | description | `Venom works through them. Too sick to react to anything.` | data/conditions/poisoned.tres | can't tell |
| N4.8 | Stunned † | name | `Stunned` | data/conditions/stunned.tres | there from the start; likely yours |
| N4.9 | Stunned † | description | `Loses their turn entirely.` | data/conditions/stunned.tres | can't tell |
| N4.10 | Windswept | description | `Battered by wind - slowed by 3, and blown about 3 tiles away at the start of each turn.` | data/conditions/windswept.tres | can't tell |

Yours (write "mine" to keep it as it is and tell me it is yours):
- N4.1:
- N4.2:
- N4.3:
- N4.4:
- N4.5:
- N4.6:
- N4.7:
- N4.8:
- N4.9:
- N4.10:

### N5. From Characters and creatures

| # | Name | Text | Now | Where | Which way I lean |
|---|---|---|---|---|---|
| N5.1 | Alithia | glossary | `A prideful and arrogant cleric with several capabilities of protecting her allies. ↵  ↵ Narrative:  ↵ One of the most talented Idol Users of the Holy Order, she always kept the Divine close to her heart as It has guided her many times. ↵  ↵ And yet the way people see her are very mixed, for many feel uncomfortable with how much she questions even the smallest thing instead of showing silent obedience. Throughout her studies and career she has infuriated a lot of clerics and yet has also helped the souls of many followers. Due to her debates, the clergy find themselves in an unspoken split between those who consider her blasphemous and those whose faith only became stronger with her masterful questioning. ↵  ↵ Gameplay: ↵ Even though she's really important for the party to not be worn out from the duration of combat, she is durable enough to survive hits herself. Prioritise keeping her in range of everyone! ↵  ↵ She is also capable of weakening enemies to mitigate their offensive capabilities.` | data/characters/alithia.tres | reads like yours |
| N5.2 | Cyrus | glossary | `A swift cunning cat with a bunch of tricks up his sleeves to hide from enemies and hunt down his targets. ↵  ↵ Narrative: ↵ An unfortunate circumstance which resulted in his mother's passing and him running away from home, has caused him to be stranded and struggling to survive since his teenage years. These harsh circumstances have forced him to develop the skills and greed of a thief. ↵  ↵ And yet, despite the cruelty of reality, he still keeps on to his red scarf. The scarf that reminds him of the oath he swore to himself of becoming a hero. ↵  ↵ These childish ambitions have lead him into a secret group, which has the intention to steal and weaken those who grow too strong. ↵  ↵ Gameplay: ↵ By having high initiative and movement, he gets to decide how a combat begins and where he is needed to go. He is capable of reaching even the most hidden enemy and hunt them down until they're no more. This makes him the only member who can get away from the team to take care of potent but frail targets, such as casters! ↵  ↵ He also has the special capability of using consumables as a secondary action, making him the most adaptable member in the team.` | data/characters/cyrus.tres | reads like yours |
| N5.3 | Enfina | glossary | `A city guard who has trained and studied to perfectly respond to any combat situation. ↵  ↵ Narrative: ↵ Not born in favourable circumstances, she was faced with a lot of disadvantages. Unable to be trusted to become a knight of the Holy Order, too useful to just leave her out of the picture, yet still faced with uncertainty. An uncertainty that she also sees in herself and how cut out she truly is for the path she chose.  ↵  ↵ And yet, she still raises her sword. She still trains unrelentlessly, to perform as well as possible, even if no one has any intention of recognising and rewarding her for it with a higher rank. ↵  ↵ But Enfina's intentions are pure. For she does not raise her sword for herself. She raises it for everyone else. ↵  ↵ Gameplay: ↵ Capable of dealing the most damage and take the most hit, she is an invaluable piece that allows her to fend off the mightiest of foe.  ↵  ↵ Her foes fear her reactive skill, so staying close to one will either force them to stay in place, or move and be damaged. ↵  ↵ As a frontliner, she controls where the fight takes place. Make sure she is always in front of your allies and at the part of the map where you want the fight to take place.` | data/characters/enfina.tres | reads like yours |
| N5.4 | Prometheus | glossary | `A messy pragmatic scholar who can never be seen without a book and a drink. ↵  ↵ Narrative: ↵ He was an up and rising star in Idology from his late teen years. This lead him to quickly get into high and important research. However... It is now a painful memory that only destroys him further and further as time passes. ↵  ↵ Despite it all, or perhaps because of it all, he is now a really warm and caring person that, despite not saying it out loud, would always be there for you. ↵  ↵ Gameplay: ↵ The hardest unit to use well, he has the most potent capabilities in the party. Yet they are limited by resource and his frail frame makes him easy to be killed in but an instant. It is more important for him to stay alive, rather than cast spells earlier! Make sure to properly utilise cover! ↵  ↵ He also can provide with utility, such as weakening enemies or teleporting allies. To make the most of him is to make the most of all!` | data/characters/prometheus.tres | reads like yours |
| N5.5 | Bomber † | name | `Bomber` | data/enemies/bomber.tres | there from the start; likely yours |
| N5.6 | Priest † | name | `Priest` | data/enemies/priest.tres | there from the start; likely yours |

Yours (write "mine" to keep it as it is and tell me it is yours):
- N5.1:
- N5.2:
- N5.3:
- N5.4:
- N5.5:
- N5.6:

### N6. From Fights, dungeons and the store

| # | Name | Text | Now | Where | Which way I lean |
|---|---|---|---|---|---|
| N6.1 | Dungeon: The Sewer † | name a spawn is shown by | `Caster` | data/encounters/dungeon_demo/dungeon_1_sewer.tres (inside: a spawn of sorcerer) | there from the start; likely yours |
| N6.2 | Dungeon: The Lab † | name a spawn is shown by | `Striker 2` | data/encounters/dungeon_demo/dungeon_2_lab.tres (inside: a spawn of barbarian) | there from the start; likely yours |
| N6.3 | Dungeon: The City † | name a spawn is shown by | `Striker` | data/encounters/dungeon_demo/dungeon_3_city.tres (inside: a spawn of barbarian) | there from the start; likely yours |
| N6.4 | Dungeon: The City † | name a spawn is shown by | `Caster 1` | data/encounters/dungeon_demo/dungeon_3_city.tres (inside: a spawn of sorcerer) | there from the start; likely yours |
| N6.5 | Dungeon: The City † | name a spawn is shown by | `Caster 2` | data/encounters/dungeon_demo/dungeon_3_city.tres (inside: a spawn of sorcerer) | there from the start; likely yours |
| N6.6 | Sewer Intro Fight † | name | `Sewer Intro Fight` | data/encounters/encounter_01_ambush.tres | there from the start; likely yours |
| N6.7 | Sewer Intro Fight † | description | `Cyrus and Enfina find themselves surrounded.` | data/encounters/encounter_01_ambush.tres | reads like yours |
| N6.8 | Sewer Intro Fight † | name a spawn is shown by | `Caster` | data/encounters/encounter_01_ambush.tres (inside: a spawn of sorcerer) | there from the start; likely yours |
| N6.9 | Lab Fight | description | `Intermediate fight with full party.` | data/encounters/encounter_02_sappers.tres | reads like yours |
| N6.10 | Lab Fight | name a spawn is shown by | `Striker 1` | data/encounters/encounter_02_sappers.tres (inside: a spawn of barbarian) | there from the start; likely yours |
| N6.11 | Lab Fight | name a spawn is shown by | `Striker 2` | data/encounters/encounter_02_sappers.tres (inside: a spawn of barbarian) | there from the start; likely yours |
| N6.12 | City Fight † | name | `City Fight` | data/encounters/encounter_03_watcher.tres | there from the start; likely yours |
| N6.13 | City Fight † | description | `Difficult fight with every enemy type.` | data/encounters/encounter_03_watcher.tres | reads like yours |
| N6.14 | City Fight † | name a spawn is shown by | `Striker` | data/encounters/encounter_03_watcher.tres (inside: a spawn of barbarian) | there from the start; likely yours |
| N6.15 | City Fight † | name a spawn is shown by | `Caster 1` | data/encounters/encounter_03_watcher.tres (inside: a spawn of sorcerer) | there from the start; likely yours |
| N6.16 | City Fight † | name a spawn is shown by | `Caster 2` | data/encounters/encounter_03_watcher.tres (inside: a spawn of sorcerer) | there from the start; likely yours |
| N6.17 | Lab A: City Fight enemies (16) † | name a spawn is shown by | `Striker` | data/encounters/lab/lab_a_city.tres (inside: a spawn of barbarian) | there from the start; likely yours |
| N6.18 | Lab A: City Fight enemies (16) † | name a spawn is shown by | `Caster 1` | data/encounters/lab/lab_a_city.tres (inside: a spawn of sorcerer) | there from the start; likely yours |
| N6.19 | Lab A: City Fight enemies (16) † | name a spawn is shown by | `Caster 2` | data/encounters/lab/lab_a_city.tres (inside: a spawn of sorcerer) | there from the start; likely yours |

Yours (write "mine" to keep it as it is and tell me it is yours):
- N6.1:
- N6.2:
- N6.3:
- N6.4:
- N6.5:
- N6.6:
- N6.7:
- N6.8:
- N6.9:
- N6.10:
- N6.11:
- N6.12:
- N6.13:
- N6.14:
- N6.15:
- N6.16:
- N6.17:
- N6.18:
- N6.19:

### N7. From The glossary book

| # | Name | Text | Now | Where | Which way I lean |
|---|---|---|---|---|---|
| N7.1 |  | The Gates page | `A powerful resource of casters that can decide the tides of combat. It allows the usage of the most powerful moves in the game. ↵  ↵ They get recovered whenever a dungeon instance finishes, yet for the sake of this showcase, they reset every fight. ↵  ↵ The skill's description mention what they cost. If you run out of gates to use a specific move, you can still use it, as long as you have a gate available from the higher level ones. However a skill cannot be used if you don't have any of its necessary gates or higher. The following shows the level of each gate. ↵  ↵ Level 1: Gate of World: The weakest gate, allowing you to use cheap moves without completely committing. ↵ Level 2: Gate of Hermes: A stronger gate, with a lot of powerful utility and debuffs. ↵ Level 3: Gate of Pandora: The strongest and most potent gate, yet also the most limited one. ↵  ↵ There will be more gates on later versions of the game.` | data/glossary/glossary_book.tres | reads like yours |

Yours (write "mine" to keep it as it is and tell me it is yours):
- N7.1:

## O. Yours, left out

These are yours, so they are not listed one by one:
- the speech bubbles' lines, which the docs and commits say you wrote: the lines of 2026-11-13 for all four, Enfina's lines for
  Studies, Trailblaze, Share the Fire and Step In, and the sheet-changed lines of today
- Alithia's lines when she changes the future
- Minor Forcefield's description, which the ledger gives as yours (today)

They are counted by file and kind so you can check nothing is missing.

| File | What | Lines |
|---|---|---|
| data/characters/alithia.tres | future changed lines 4 | 4 |
| data/lines/alithia.tres | last casting 1, big hit given 3, big hit taken 3, brought back 1, condition lifted 1, enemy gives up 1, praise 3 | 13 |
| data/lines/cyrus.tres | big hit given 3, big hit taken 3, brought back 1, condition lifted 1, enemy gives up 1, praise 3 | 12 |
| data/lines/enfina.tres | sheet changed 1, studies 3, when using 7, takes a blow 1, big hit given 3, big hit taken 3, brought back 1, condition lifted 1, enemy gives up 1, praise 3 | 24 |
| data/lines/prometheus.tres | sheet changed 1, last casting 1, big hit given 3, big hit taken 3, brought back 1, condition lifted 1, enemy gives up 1, praise 3 | 14 |
| data/skills/prometheus/spells/minor_forcefield.tres | description 1 | 1 |

## P. Not in this doc

What else the player reads that neither companion lists, so you can say whether you want any of it in a part three. The counts are
rough: they come from reading the files, not from the game.

| What | Where | About how many | Whose |
|---|---|---|---|
| The story's conversations: the church after the reveal, the sewer intro, Cyrus's intro | `dialogue/church_after_reveal_*.dialogue`, `intro_sewer_*.dialogue`, `cyrus_intro.dialogue` (13 files) | 230 lines | Yours (hand-made) |
| The test stages', demos' and lab sequence's conversations | `dialogue/clues_demo`, `demo_stealth`, `stealth_stages`, `light_stage`, `oddities`, `wander`, `lab_hired_blades_after`, `lab_hired_blades_parley`, `lab_sellsword_contract` (9 files) | 290 lines | Mine |
| The lab's Prometheus conversations | `dialogue/lab_prometheus_*.dialogue` (5 files) | 60 lines | Can't tell |
| The Dialogue Manager's examples | `dialogue/flag_example`, `walking_example`, `test` (3 files) | 40 lines | Examples, never shown in play |
| Signs, notes, labels and hotspot words placed on maps and pictures | `.tscn` files in `maps/` (the stealth stages are built by `tools/build_stealth_stages.gd`), `pictures/`, `demos/`, `scenes/` (24 files) | 230 texts | Mostly mine; the church's and the sewer map's came with your hand-made scenes |
| What the fight's code writes: the log, the reasons a move is refused, the tooltips' rules lines, the bubbles' fallbacks | `combat/` | 980 strings | Mine, but for some of the oldest log lines |
| What the map's code writes: stealth messages, prompts, the moves panel's reasons | `exploration/` | 370 strings | Mine |
| The card game's own screens and its cards' rules text (made from their numbers); its statuses are in K2 | `cards/` | 370 strings | Mine |
| Rests, chapters, saves and the clock | `campaign/` | 85 strings | Mine |
| The hacking boards' screen | `hacking/` | 75 strings | Mine |
| Playing together: notes and refusals | `multiplayer/` | 45 strings | Mine |
| Key and pad names, the rest | `control/`, `audio/`, `quicktime/` | 45 strings | Mine |
| The barrels' name on the map's tiles | `maps/tilesets/terrain_tileset.tres`, layer 6 "Name" | 1 (`Barrel`) | Mine |
