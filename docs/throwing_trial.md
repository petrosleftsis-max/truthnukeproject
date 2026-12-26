# Throwing and moving things · the trial

25 December 2026, from the designer's brief of 24 December. Built as a trial: it works only in four fights made for it, and nothing
of it is saved, carried to a map or in the public build. The requirements, distances and doubling are the designer's. Every number
marked *mine* is a first guess to be judged by playing. Your answers of 25 December are in it: walls stop a throw now, and the cauldron
breaks.

[How to try it](#how-to-try-it) · [The rules](#the-rules) · [Who can throw what](#who-can-throw-what) · [What Prometheus can
move](#what-prometheus-can-move) · [The numbers that are mine](#the-numbers-that-are-mine) · [How I read the brief where it was
silent](#how-i-read-the-brief-where-it-was-silent) · [What you answered](#what-you-answered) · [Questions](#questions-for-you) · [Where it is](#where-it-is-in-the-project)

## How to try it

Title screen → **Arena Mode** → the last four cards:

| Card | Who can do what there | What to look at |
|---|---|---|
| Throwing Trial · Level 9 | Enfina can throw a Gale Urn. Prometheus can move one with Gust Blast or Wind Vacuum. | What it is like when almost everything is too heavy, and whether the game says so clearly |
| Throwing Trial · Level 18 | Enfina throws urns, kegs and barrels, with Anything Is a Weapon. Wind Shot reaches an urn's need, Gust Blast and Wind Vacuum a barrel's. | The main one: kegs beside kegs, barrels of the map, a cauldron too heavy for everybody |
| Throwing Trial · Level 54 | Enfina throws everything, Cyrus all but the cauldrons. | One enemy stands in a room behind a wall, and a throw no longer goes over it. Is there still a way to use the kegs on them? |
| Throwing Trial · Level 64 | As above, at the longest distances: 24 tiles for an urn. | Whether 24 tiles is fun or too much |

They use the ground of two stealth stages, by day, with the party and enemies placed already. Your Evergrove map is untouched.

To try it in another fight, tick **Things Trial** on its encounter in the Inspector. To take it out of one, clear it.

## The rules

**Things.** Each has its own Physical requirement, apart from its health, from what it takes to burst through it, from how hard it
lands and from whether it breaks. 0 means fixed. Nothing caps a requirement, so 100, 180 and 300 work as they are.

**Throw.** Everybody of the party has it while there is something on the field that can be thrown. It is a main action. Click the
thing beside you, then where it goes.

- Distance: 3 × Physical ÷ requirement, rounded down, never under 3 or over 12.
- Impact: Physical × the thing's own modifier, then whatever changes a Physical blow, then Defense. Nothing of the weapon is in it.
- Whatever blocks flying stops it, and nothing else does (yours, 25 December). So walls, a shut door and a Wall of Stone stop it, and it
  goes over people, barrels and raised ground. The tiles marked while aiming are the ones it can reach.
- It is not rolled, and it lands on a tile, on somebody or on another thing. A wall or a door can be thrown at.
- Then it breaks, and goes off there if it is a thing that does. A cauldron breaks too (yours, 25 December), and its tar stays on the
  ground where it broke for 3 rounds (*mine*).

**Anything Is a Weapon** (Enfina, 16). Twice the distance, so 6 to 24 tiles, and twice the impact. What goes off is no stronger. Her
Hurl throws things by these same rules. Hurl at somebody is as it always was.

**The winds.** They ask for the caster's main attribute, so Intellect for Prometheus.

| Move | Needs | Things go |
|---|---|---|
| Zephyr Dart | 2 × the requirement | 3 tiles away |
| Wind Shot | 1.5 × | 3 tiles away, everything in its five tiles |
| Gust Blast | 1 × | 9 tiles away |
| Wind Vacuum | 1 × | 9 tiles closer |

- The thing goes first. Then it takes the move's own damage, once. Then whatever stopped it hurts it, and it hurts that, each once.
  So a keg goes off where it has come to.
- Short of the attribute, it stays and takes the damage as ever. The battle log and the prompt say what was missing.
- Something in the way stops it. Nothing goes over a wall by magic.
- People go as far as they always did.

**Everything breaks, goes off and hurts once**, however many things a move sets off (the suite plays two kegs carried into two more:
four blasts). That needed a fault of the ordinary game mended first: [kegs side by
side](evergrove_pass.md#phase-2-what-lasts-moves-in-the-middle-of-others-tethers-walls-and-two-machines).

**What the game shows.** While aiming: what the thing takes and what you have, how far it goes, the impact, what the passive does to
it, whether it breaks, everybody it would hurt and by how much, the ground it goes off over, and every shove and collision that
follows. With no move chosen, the pointer on a thing says who of the party could throw it and how far. A studied thing's sheet has
its needs for each move. All of the words are mine and wait for you in [section 35](wording_2026-12-10.md).

## Who can throw what

In tiles, — for too heavy. Alithia and Prometheus have 10 Physical at every level, so they can throw nothing the game has yet.

| | Needs | Enfina 9 | 18 | 54 | 64 | Cyrus 18 | 54 | 64 |
|---|---|---|---|---|---|---|---|---|
| *Physical* | | *20* | *30* | *73* | *85* | *15* | *37* | *43* |
| Gale Urn | 20 | 3 | 8 | 20 | 24 | — | 5 | 6 |
| Powder Keg | 25 | — | 6 | 16 | 20 | — | 4 | 5 |
| Meat-Wrapped Keg | 25 *mine* | — | 6 | 16 | 20 | — | 4 | 5 |
| Wooden barrel | 30 | — | 6 | 14 | 16 | — | 3 | 4 |
| Tar Cauldron | 40 | — | — | 10 | 12 | — | — | 3 |

At level 1 nobody can throw any of them. The first level each comes within reach:

| | Gale Urn | Powder Keg | Barrel | Tar Cauldron |
|---|---|---|---|---|
| Enfina | 9 | 14 | 18 | 26 |
| Cyrus | 25 | 34 | 42 | 59 |

**The rest of your list is not in the game yet**, so nothing uses it. It works the same way, tried with things made up for the tests:

| | Needs | Enfina 18 | 54 | 64 | Cyrus 18 | 54 | 64 |
|---|---|---|---|---|---|---|---|
| Small debris | 5 | 24 | 24 | 24 | 9 | 12 | 12 |
| Small crate | 15 | 12 | 24 | 24 | 3 | 7 | 8 |
| Large crate | 50 | — | 8 | 10 | — | — | — |
| Small boulder | 65 | — | 6 | 6 | — | — | — |
| Large boulder | 100 | — | — | — | — | — | — |
| Stone statue | 180 | — | — | — | — | — | — |
| Massive stone pillar | 300 | — | — | — | — | — | — |

Small debris is the one thing Alithia, Prometheus and a level 1 party could throw: 6 tiles.

**How hard.** Before Defense:

| | Modifier *mine* | Enfina 18 | 54 | 64 | Cyrus 54 | 64 |
|---|---|---|---|---|---|---|
| Gale Urn | ×0.5 | 30 | 73 | 85 | 19 | 22 |
| Powder Keg | ×0.6 | 36 | 88 | 102 | 22 | 26 |
| Meat-Wrapped Keg | ×0.5 | 30 | 73 | 85 | 19 | 22 |
| Wooden barrel | ×0.8 | 48 | 117 | 136 | 30 | 34 |
| Tar Cauldron | ×1.0 | — | 146 | 170 | — | 43 |

A keg's blast is 40 Fire on top of that, at every level, on whoever it hits and everybody beside where it comes down. For comparison,
a ×1.0 blow of Enfina's own at 18, with the weapon she has in that fight, is 42. Her keg is 36 and then 40 on the one it hits, for the
same action, and it is not rolled for.

## What Prometheus can move

The first level his Intellect is enough:

| | Gust Blast, Wind Vacuum | Wind Shot | Zephyr Dart |
|---|---|---|---|
| Gale Urn | 9 | 18 | 26 |
| Powder Keg | 14 | 25 | 35 |
| Barrel | 18 | 30 | 43 |
| Tar Cauldron | 26 | 43 | 60 |

A need that is not a whole number is rounded up: Wind Shot asks 38 for a keg.

**What they move, they mostly break.** Zephyr Dart, Wind Shot and Gust Blast do enough to break a keg or a cauldron with the same cast
that moves it, and an urn too, but for the first few levels at which they can move one. So it goes off where it has come to, and a
cauldron's tar lies there for 3 rounds. A barrel (150 health) lasts two to four casts. Wind Vacuum does so little that what it draws in
arrives whole.

## The numbers that are mine

| What | Now | Why |
|---|---|---|
| Gale Urn's impact | ×0.5 | Thin clay. The wind in it is the point, so the pot itself does little |
| Powder Keg's impact | ×0.6 | Hollow, light wood, full of powder |
| Meat-Wrapped Keg's impact | ×0.5 | The same keg, padded with meat |
| Barrel's impact | ×0.8 | Heavy staves and iron hoops, and nothing goes off, so the blow is all there is |
| Tar Cauldron's impact | ×1.0 | A pot of iron, the heaviest here |
| Meat-Wrapped Keg's requirement | 25 | A powder keg's. The meat was not on your list |
| How long a broken cauldron's tar stays | 3 rounds | You said it breaks when it applies its effect. Broken, it had none left, so the tar stays a while: every step within 2 tiles of where it broke costs twice, as it did around the cauldron. It is so however the cauldron breaks, and only in the trial |
| How hard a thing on Zephyr Dart or Wind Shot runs into something | The whole of the spell's own strength | They shove nobody, so they had no number. It is what Gust Blast has |

To change one: open the thing in `data/objects` and look under **Moved (Trial)** in the Inspector, for Physical To Move, Throw Damage
Modifier and Survives Impact. The map's barrels are `wooden_barrel`. A move's own numbers are under **Things on the map (Trial)**.

## How I read the brief where it was silent

- **Wind Shot** sends everything in its five tiles straight away from Prometheus, not outwards from the middle of the blast.
- **A barrel painted on the map** becomes a thing the moment it is thrown or carried, and leaves plain floor behind. It keeps the
  health it had. After that a keg's blast can break it, which it never does to a painted one. A barrel with somebody standing on it,
  or with something solid right behind it, stays where it is.
- **A pull hurts nobody.** What is drawn in stops beside whatever is in the way, as people do.
- **Only the requirement decides whether a thing goes.** A contest, where the move has one, decides the damage. A move that has to
  hit can miss a thing, and then it stays.
- **Thrown at another thing.** Enfina's Breaker doubles what her throws do to it, as it does for all her blows. A Cracked Wall is
  broken by a keg going off or by Hurl, as before, and not by the impact of an ordinary Throw.
- **A throw is no weapon attack.** Disarmed does not weaken it, and stays on for the next weapon attack.
- **Distances are counted the way the game counts them**, along the rows and columns. Three steps on a slant are said as 6 tiles, as
  for people.
- **On a map nothing has changed.** The trial is for fights.
- **The Rotten Fruit** is thrown by using it, as before, and the trial leaves it alone. Doors, walls and the Sacred Tree are fixed.

## What you answered

On 25 December, in your words:

1. **Wind Shot's direction:** "Straight away from prometheus". It was so already.
2. **What stops a throw:** "Whatever blocks flying should block a throw, nothing else". Built.
3. **Who can throw at all:** "This is fine for now, we'll just add items later". Nothing changed.
4. **The Tar Cauldron:** "When it applies its effect it also breaks". Built, with its tar left where it broke.

## Questions for you

The numbers go on from the four above.

5. **A thing on Zephyr Dart or Wind Shot** hits as hard as the spell itself. Less?
6. **Brazier, Demolition Charge and the carrion** cannot be moved. Should any of them, and at what Physical?
7. **Enemies.** None of them throws things. The Sorcerer has Gust Blast and Wind Shot, so it does move them, by its own Intellect
   (there is one in the fights at 54 and 64). Keep both?
8. **A Gale Urn bursting** throws people and no things, as it does now. Should it send kegs flying as well?
9. **Gate Nades** of these four spells would move nothing. The game has none of the four today. Right?
10. **Doubling** is done after rounding down, so an urn goes 8 tiles at 18. Doubled before, it would go 9.
11. **No quick time** when Hurl throws a thing, though it has one at somebody. Keep it out?
12. **Frost and ice underfoot** double how far a wind takes a thing, as they do people.
13. **A readied or prepared wind** carries the things beside whoever it lands on, but leaves the map's painted barrels, which readied
    moves have never touched.
14. **One collision each.** A thing that runs into a wall and is then run into by another is hurt by the first only.
15. **Hurl at somebody** still goes over walls, as it always has, since your brief keeps it as it was. Should what stops a throw stop that too?
16. **The tar:** 3 rounds. Longer or shorter? And should it be so in every fight, or only here?

## Where it is in the project

- The rules and every word of it: `combat/ThingsTrial.gd`. `combat/Combat.gd` has it as `things_trial`, which is null in any fight
  without the switch, in the public build and everywhere else. With it null, every rule is what it was.
- The move: `data/skills/common/given/throw.tres`. The barrel: `data/objects/wooden_barrel.tres`. The fights:
  `data/encounters/trials`, left out of the public build.
- The suite `throwing` has the rules, the tables above and the prompts. It also lays out some 240 boards at random and checks that what
  happens to everybody and everything is what aiming had said. The suite `throwntwice` plays each of the four fights three times: by hand,
  again from its moves alone, and as a second player's computer hears it.

**To make it permanent,** once you say so: drop the switch, decide whether Throw is always in the bar, and put the numbers in the
ledger as yours. **To take it out:** delete the two suites, the four fights, the barrel, Throw and `ThingsTrial.gd`, and the lines
that name `things_trial`.
