# Erysichthon, started over (2026-11-27)

The designer's redesign: "Remove anything else it already has, we are starting over with Erysichthon", then two rounds of answers
the same day. Everything here is built. His file is still `data/enemies/glutton.tres` (key `glutton`), so everything that names him
finds him. Suite: `erysichthon`.

**Experimental, 2026-12-10.** The designer's balance changes of that day (his health, what feeds his belly, his stagger and what it does),
"approved for playtesting, not necessarily final values", are in below, each marked 2026-12-10; "The balance of 2026-12-10" at the end has
them side by side with what was, and the two ideas kept for later.

**Experimental too, 2026-12-11: the trees and the Rotten Fruit** ("The trees, and the fruit they drop"): the designer's specification
"Rotten Fruit and Environmental Counterplay", approved for trying out. Its numbers are theirs; mine are marked PROPOSAL.

**Approved for now** (2026-12-05). After playing him, the designer changed a handful of numbers (below, each marked 2026-12-05) and
approved the rest: "Every other pick seems good for now, but of course everything is always subject to change with playtesting etc.
but the values of Erysichton.md with the changes i just mentioned are approved for now". So every value on this page is an approved
trial (APPROVED_TRIAL in the ledger), my earlier picks included, but for the two items that fall out of his belly on each stage,
which are new picks of mine: **PROPOSAL**.

## What he is

- Enormous, 4 x 4. Health 285 at level 1, 2010 at 64, so **750 at 18** (the designer, 2026-12-10: "approximately 750 HP at level 18";
  it was 225 and 1575, 589 at 18, from 2026-12-06, and 300 and 2100, 786 at 18, before). Movement 8, initiative 7 (6 in the turn order, as
  every enemy is one lower so the party goes first on a tie; it was 6 until 2026-12-05).
- Built around **Self** (the designer, 2026-12-10: "let's have Erysichton's main stat be Self, instead of Physical"), Physical second
  (PROPOSAL; it was Mindfulness): 30 and 15 at 18. Claw, Chomp and Feast answer to his Self, so they hit exactly as hard as they did.
  What changes is the contests he is weighed in: a move that weighs the target's Physical meets 15 where it met 30, and one that
  weighs their Self meets 30 where it met the least there is.
- Immune to fire and earth (resistance 100), weak to poison (-50; it was -25 until 2026-12-05).
- Passives: **Hollow Frame** (kept: he folds to fit gaps), **Vitality Devour**, **Boss Immunities**, **Starving**.
- Skills: **Claw**, **Chomp**, **Gate Devour**; **Feast** from half health.
- Three reactions a round (`CombatantDefinition.reactions_per_round`, anybody can have it).
- A stagger bar that costs him no turn and that only his belly torn open fills (below), and one part: the belly.
- Kept from before: name, look and tint, the title card "The Hunger That Ate Itself", his reveal and phase sounds, his AI's mind
  (Cunning, never keeps from hazards).
- Gone: Ravenous Bite, Grab, Devour, Catch the Scent, Rending Claws, Rib Maws; the Jaws, Belly Hole, Hind Legs, Second Head; meals,
  Gorged, Bile; the Gorge and The Hollow phases; `ai_glutton`. The systems stay in the game (the `glutton` suite tries them on his
  old self in `tests/fixtures/`); his old skills stay in `data/skills/enemies/`, used by nobody. Bile-Soaked, applied by nothing
  now, moved to `tests/fixtures/` with him.

## Boss Immunities (`data/passives/boss_immunities.tres`)

A passive for bosses to share. Cannot be Prone, Stunned, Hesitating, Confused, Deceived, Compelled, Frightened (Fear), Blind,
Deafened or Off Guard. It also carries his old non-condition immunities - never breaks and flees, cannot be taken alive, cannot be
thrown - so a boss never runs from the fight. He is the only boss in the game now (below).

## Vitality Devour (passive)

Every hit of his that lands drains 10 of the target's maximum health for the fight and heals him as much. It stacks, never below a
quarter of what they had; one hit may take them straight to that floor ("If a single hit reaches an ally to the quarter floor, then
that's fine"). Their health drops to the new maximum if it is above it. What it drains goes into his belly. The health bars on the
board show what has been drained as a dark end no heal reaches. Somebody drained and felled is Resuscitated on a share of what is
left (2026-12-17; it was of the whole, over their most). **The floor wins after a weakening** (the designer, 2026-12-18: "the drain
floors take precedence after weakening while preserving the recorded drain"): the whole drain stays on record, to come back as it was
taken, and only what is above a quarter of the weakened figure counts, so Cyrus (86) drained to 22 stands up on 20, 18, 16 and 14 after
one to four Resuscitates. Feast's attribute drain the same, at its own floor (10, or a quarter). A drain is measured on the figure
itself, not on a lift passing over it, so the floor holds once a lift ends. Given back, the log says what each figure rose by. Rules:
`PassiveDefinition.devours_health`, `Combat._vitality_devour`, `drain_health`, `drain_stat`, `drained_of` (what counts),
`drain_recorded` (what was taken), `comb.drain_floors`.

## Starving (passive)

Each round he devours nothing - counted at the start of his turn, from his second - his blows gain +30% Output Efficiency, up to
+100% (2026-12-05; it was +10% up to +30%): +30, +60, +90, then +100 from his fifth turn. The next thing he devours ends
it - and every hit of his that lands devours health (Vitality Devour), so it builds only over rounds in which nothing he does
devours anything. Rules: `PassiveDefinition.starving_step` and `starving_most`, `Combat._starving_turn_begins`, `starving_bonus` (in
`damage_dealt_multiplier`), `_fed`.

## Claw, Chomp and his turn

- **His numbers since 25 December 2026**: every move uses all of its attribute now, so his were lowered to do what they did: Claw x0.63
  (from x0.8), Chomp x0.95 (from x1.2) and Feast x1.9 (from x2.4). The acid inside him was not, and burns 27% more than it did
  ([the question](attribute_scaling.md#for-you-to-decide)).
- **Claw**: one target within 2 tiles, x0.63 (it was Rending Claws' x0.8). A reaction too (the designer, 2026-12-05: "make claw
  reactive"): whoever walks out of its two tiles is clawed as they go (Leaves Reach, as the party's own melee weapons do). It
  comes out of his three reactions a round, the same three Gate Devour uses, so walking away from him spends what would swallow a
  spell. On his own turn it is still one of his blows.
- **Chomp**: one target within 2 tiles, x0.95 (it was Ravenous Bite's x1.2), and 5 off their main stat for the fight - never below 10 or a
  quarter of what it was, whichever is more.
- **A turn** (`AttackSet`, `ai_attack_sets`): a Claw and a Chomp, one after the other, at one target (2026-12-05: "Make only one
  claw attack with one set, instead of two"; it was two Claws and a Chomp). From half health a second
  set at somebody else within 6 tiles - he lunges at them first, landing as near as there is room (`Combat.lunge_at`). With nobody
  else to go for, there is no second set. If a set's target falls, the rest of its blows go at whoever else is in reach. The danger
  view reaches the second set's 6 tiles too, from wherever he could walk to (`_reach_in_a_set`; 2026-12-17, it showed only Claw's
  and Chomp's 2). Feast, which reaches everybody, it shows as a red wash over the whole field (below, under Feast).

## Gate Devour (reaction)

InstaHack renamed and reaching 20 tiles: a spell cast in his sight within 20 tiles is torn apart as it is cast, and swallowed. It
goes into his belly, and its caster cannot cast it while it is there: an X on its slot and "Devoured by Erysichthon" in its
tooltip. He holds two; a third pushes the first back out to its caster. Not a spell out of a Gate Nade or any item. It costs him
no gate (he has none); the caster keeps the gate and loses the action, as with InstaHack.

**The contest** (a trial: "Let's try contest for now"): he only swallows a spell from a caster whose casting stat is below his
Self (his main stat, whichever it is; it was Physical until 2026-12-10). At the same level they are equal (30 each at 18, 35 each at 22), so spells get through until Chomp and Feast wear the caster down;
breaking the belly gives the stat back. Otherwise he does not react at all, so no reaction is spent (`Combat.out_devours`,
`EffectDefinition.devour_spell_contested`).

## The belly

Not there until he devours something; then a 2 x 2 part where the Belly Hole was. Everything he devours grows its health and
maximum health: 1 a point of maximum health, **half a point** a point of main stat (2026-12-10; it was 3), 25 a spell, **nothing** an item
(2026-12-10; it was 15 - it is still kept in there and given back), 1 a point eaten off a tree, and the health left in somebody swallowed.
Halves are kept to the half (`Combat.belly_fed`) and its health shown rounded up, so two Chomps make 25 of it, not 26. A Feast on the
whole party fills it by 140 (122.5 with a Rotten Meal taken), where it was 300. Nothing but an item in it, and there is no belly to
aim at: the item comes back with the next thing that grows it, or when he falls. Hits on it come off his own health too. Torn open, it lets out whoever is inside,
alive, and gives everything back to whoever it came from - maximum health, main stat, spells, items (not the Rotten Meal, which he
ate) - and he does not lose a turn. The first time, something an earlier victim carried falls out, and what it
is depends on the stage (2026-12-05: "The item it drops depends on the stage"; it was one of a Potent Cure Potion, a Big Bomb or a
Wildfire Gate Nade, at random): each encounter names it under What Falls Out (`EncounterDefinition.belly_prize`; one at random if
it names several, the creature's own Belly Prize if it names none, and he has none). A **Wildfire Gate
Nade** in Arena Mode's stage, onto the ground (2026-12-11, "What falls out of the belly"; it was a Big Bomb for whoever broke it), a **Potent
Cure Potion** in the laboratory's Stage C, for whoever broke it (**PROPOSAL**). The next thing he devours grows it again. Everything
also comes back when he falls and when the fight ends. Its icons show what is inside over it, and he swells as he eats.

## What falls out of the belly (2026-12-11, experimental; Arena Mode's stage)

The designer: a guaranteed Wildfire Gate Nade for the first torn belly, so that a party that came with nothing for the trees has an answer to
them; then, of how it is had: "have the player character be able to interact with it with Use (so cyrus can do it with a secondary action).
when they do, give them the option to either use it immediately or store it in their ready consumables for later. if the ready consumable
slots are maxed out, give them the option to drop down another consumable". Suite: `pickup`.

- **It falls out once a fight**, the first time the belly is torn by anything (a blow, a Rotten Fruit), onto the nearest free tile to where the
  belly was that the party can walk up to. It lies there until somebody has used it or taken it: no blast, Gnawer or Feast touches it.
- **Use, from beside it**, asks what to do with it. Either answer is the one action Use costs: Cyrus's secondary one, the others' main one.
  - *Throw it now*: it is aimed at once, as any Gate Nade is, at the Wildfire Gate Nade's own numbers (15 tiles, 3 round where it lands, a clear
    line needed; 158 on a tree, which has 100). Only by whoever could throw one out of a bag: Cyrus, and Prometheus (the designer, the same
    day: "to throw or otherwise use an item, they should still meet the prerequisite. So only Prometheus and Cyrus should be able to throw
    the wildfire gate nade"). For anybody else that answer is greyed, saying why. No slot has to be free.
  - *Keep it ready for later*, with a slot free: it goes on their baldric and is thrown on another turn as any Gate Nade is. Anybody may keep
    it, but it is still only Cyrus's or Prometheus's to throw.
  - *Keep it ready, and put down ...*, with none free, one line for each thing they have ready: that lies on the ground where the Gate Nade did
    (two bombs out of one slot, side by side), for anybody to pick up the same way.
- **Nothing is spent until it is thrown or taken.** Escape or a right click, at the question or while aiming, leaves it where it was. So does being
  stopped or having it torn apart as it is thrown.
- **It is shown as its own icon**, half a tile big, as anything lying on the ground is (the designer, the same day: "just use the item icon of the
  consumables as placeholder"; `Combat._icon_on_the_ground`).
- **Gate Devour cannot answer it**, thrown off the ground or out of a bag: no Gate Nade is a spell to him. One *kept* ready can be eaten by a
  Feast like anything else somebody has ready, and comes back when the belly is next torn.
- **After the fight** what the party put down is back in the bags it came from, and a Gate Nade nobody used is there for "Search the fallen".

Any encounter can do the same: What Falls Out Lies There, under its Belly Prize (`EncounterDefinition.belly_prize_lies_there`). Rules: Combat "Lying
on the ground".

## Swallowed whole

A Chomp or a Feast landing on somebody under a quarter of their maximum health swallows them instead of hitting them ("I like the
new swallowing suggestion, do it. It also works for Feast"). The old Swallowing does the rest: they are inside him, Swallowed,
able only to strike at him - at his belly - and digested in two of his turns unless they get out. Out they come alive when the
belly is torn open, when he is staggered, or when he falls. A Feast passes over whoever is inside. Rules:
`EffectDefinition.devour_swallows_under`, `Combat._swallowing_effect`, `swallow_whole`, `_take_inside`.

**A Feast that would fell them fells them** (2026-12-11; the designer, with a recording: "Feast would not kill Enfina, even though it
should have. She had 14 hp, feast reduced it to 7 only and jiust consumed her"). She was under a quarter, so she was swallowed in place
of the blow, and the 7 was the acid inside him. Now Feast swallows only somebody it would leave standing (`devour_fells_first`, on
Feast alone). At 18 it does 38 to 50, and a quarter of their health is 9 to 36, so a Feast hardly ever swallows anybody there: it
fells them, and they lie where they stood, to be Resuscitated. Chomp swallows as it did.

**Who dies inside him stays inside** (2026-12-05; the designer: "When someone gets swallowed and dies, they disappear from the
fight. I'd like it if when the belly tore, their body still fell on the field, so that the player can still resuciate them").
Digested or worn down in there, the body stays inside him, out of reach - no body to aim a Resuscitate at - until he lets out what
he holds: the belly torn open, heaved up as he reels, or him falling. Then each body falls on the party's side of him, where it is
seen, a tile each (only the last body on a tile can be aimed at), lying where it lands; Resuscitate stands it up as any other.
`Combat.bodies_inside`, `_let_out_the_bodies` (from `_free_the_swallowed` and `_drop_riders`), `_tile_for_a_body`; `fallen_at`
passes over a body still inside.

## Feast

From the first time he drops to half health (phase **Famished**), once; from a quarter (phase **Insatiable**), every turn, and
nothing else. It takes his whole turn and is not telegraphed. It hits everybody of the party, anywhere on the field: twice a
Chomp's damage (x1.9 now, with Chomp's x0.95; it was x2.4; 2026-12-05: "Halve the modifier of feast"; before that x4.8), 10 off their main stat, 30 off their maximum health
(only the quarter floor holds it back), and the first item they have ready. He uses it as soon as he has it. Study shows Feast
only once he has it.

**In the danger view** (2026-12-18, the designer: "Feast availability receives the translucent red background, while Intuition remains
a prediction"): while he would Feast as his next turn begins - asked as his AI asks it (`_ai_whole_turn_move`: in his kit, a use left,
nothing ruling it out), and not while he is stunned or hidden - holding the danger key washes all the open ground red, under every
other colour on the board, so the stripes still show where Claw, Chomp and his second set reach as well (`Combat.threat_map`'s
`everywhere`, `CController._danger_wash`, `DANGER_WASH`, 0.12 of the danger red, PROPOSAL), and the legend says Feast is why (my words,
waiting on review). None before Famished, none in Famished once his one Feast is used, every turn in Insatiable. An Intuition read of
his turn is unchanged: the prediction of what he will do.

**His numbers below are from before 24 December 2026.** Every move uses all of its attribute since, so his blows do about a quarter
more: Claw 21 / 20 / 20 / 16, Chomp 32 / 30 / 30 / 24 and Feast 63 / 30 / 59 / 48 on Prometheus, Cyrus (his meal taken), Alithia and
Enfina. The numbers proposed in [attribute scaling](attribute_scaling.md) (Claw ×0.63, Chomp ×0.95, Feast ×1.90) make the tables right
again; they wait on the designer.

At 18, the end of Chapter I, where his fight is set (the designer, 2026-12-06: "it'll be the final fight of that chapter"), in the
armour a party of that level wears (the best of the level-17 tier each may: there is no better cloth than Prometheus's own):

| | Health | Armour | Defense | Feast | Starving the most (+100%) | Their Rotten Meal taken |
|---|---|---|---|---|---|---|
| Enfina | 146 | Plate Harness | 36 | **38** (Iron Hide takes 10% off) | 75 | about 19 |
| Cyrus | 86 | Hardened Leather | 28 | **47** | 93 | 23 |
| Alithia | 86 | Scale Coat | 32 | **44** | 88 | about 22 |
| Prometheus | 38 | Basic Cloth Armour | 24 | **50** | 99 | about 25 |

Damage = (weapon base 12 + 0.7 x his Self 30, all of it since 24 December) x 2.4 x 40 / (40 + Defense), times 2 at the most Starving and a half for whoever
it takes a Rotten Meal from; the `erysichthon` suite measures each in the game and logs it (Cyrus's 23 with his meal taken among
them; the others' "about" are worked out, not measured). From full health only Prometheus goes down to a Feast; starving the most,
Cyrus, Alithia and Prometheus do, and Enfina keeps 71 of 146. It also takes 30 of their maximum health (15 with their meal taken),
which is no damage but lowers what they can be healed back to, and 10 of their main stat, 30 at 18 (5 with their meal).

At 22, before the fight was set at 18: his health 900 and Physical 35, theirs 150 / 88 / 88 / 39, and Feast 41 / 52 / 49 / 55.

**The rest of it at 18** (all measured by the `erysichthon` suite, which logs it):

| | Claw | Chomp | Claw and Chomp, one turn | Their best blow on him, at will | Through a gate |
|---|---|---|---|---|---|
| Enfina | 13 | 19 | 32 | 33 (Greatsword Attack) | - |
| Cyrus | 16 | 23 | 39 | 33 (Rapier) | - |
| Alithia | 15 | 22 | 37 | 23 (Sass Club) | 40 (Frozen River, Pandora) |
| Prometheus | 17 | 25 | **42** (more than his 38) | 15 (Zephyr Dart) | 26 (Wind Shot, World) |

Him at 18: health 750 (589 before 2026-12-10), Physical 30, Defense 20, weapon base 12, stagger bar 150. One blow each at will is
about 104 a round, so about eight rounds to bring him down (six at 589) before what he eats back; the Rotten Meal does 38 to him. The Gate Devour contest is a tie at 30, so
spells get through until he wears a caster's stat down. A turn of Claw and Chomp on Prometheus downs him from full.

## Staggered

His bar: 150, and **only his belly torn open fills it** (2026-12-10; it was 0.6 a point of damage and 15 for each condition he shrugs
off): by **0.75 of the most health the belly had** right before it was torn, whatever was left of it and however hard the last blow was -
20 gives 15, 40 gives 30, 100 gives 75, 140 gives 105, 200 gives 150. Once each time it is torn; nothing when he falls, when the blow that
tears it fells him, or when he heaves somebody up. So the belly is torn early for what is in it, or left to grow for the stagger.
Since 2026-12-11 a **Rotten Fruit** fills it too, by 50, belly or no belly (below) - so he can be staggered with his belly whole, and
then he keeps it and all it holds: only whoever he swallowed alive is heaved up. The +50% is on a blow at his belly as at the rest of him.
+50% Output Efficiency against him while it lasts, and **he cannot react** (2026-12-10): no Claw at whoever walks off, no Gate Devour. The
reactions he has left that round are his again once it is over. Full, he is **Reeling** and keeps his turn: hit harder until the start of the next turn of whoever's
turn he was staggered in, and his bar cannot fill until then (the designer: "keep the damage vulnerability until the start of the
turn of the creature in whose turn the boss got staggered. When the damage vulnerability leaves, its stagger bar can increase
again. For Erysichthon lets have it like this for now"). Staggered, he heaves up whoever he has swallowed. Rules:
`StaggerDefinition.harder_until` (THE_STAGGERERS_NEXT_TURN), `per_belly`, `stops_reactions` (asked by `Combat.has_restriction`),
`Combat.belly_stagger` (from `_break_part`), `Combat.REELING` (`data/conditions/reeling.tres`), `stagger`, `_reeling_ends_for`.

**Every boss its own rule** (the designer, 2026-12-05: "Every boss will have their own unique stagger rule"). Erysichthon's is the
one above; each boss to come is given its own as it is made, so there is no rule for bosses in general to settle. Meanwhile the
bar's Harder Until keeps its default, Its Lost Turns (staggered, a boss loses its turns), for the test bosses in `tests/fixtures/`.

## The Rotten Meal (`data/items/rotten_meal.tres`)

A consumable that does 25 poison damage to whoever eats it, through any armour. Its description says nothing of him. Devoured by
Feast, it does the same to him - 38, since he is weak to poison (-50) - and is gone. 1 gold (2026-12-05; it was 30), sold by the
Travelling Merchant, first in Cyrus's belt on the arena stage.

**It spares whoever it is taken from** (2026-12-05: "alongside the damage it inflicts to Erysichton, it shold also halve the damage
taken and stats stolen by the one whose rotten meal got stolen (so if cyrus and alithia have one and it gets devoured, they take
half the damage, while enfina who might have it, but isn't eaten by erysichton, takes normal damage)"). When Feast's blow at somebody
is the one that takes their Rotten Meal - it is the first thing they have ready - they take half its damage, and it drains half as
much: 5 of their main stat and 15 of their maximum health. Anybody else, carrying one or not, takes all of it. The aim prompt's
arithmetic knows it too. Rules: `ItemDefinition.halves_its_devouring`, `Combat.meal_share` (`MEAL_SPARES`, 0.5), read in
`damage_dealt_multiplier` (`_devouring_halved`) and in `_devour` before the item goes.

## The trees, and the fruit they drop (2026-12-11, experimental)

The designer, after playing him: when things went as they should, "the party would lose very easily and there wouldn't be many ways to
interact with mechanics". Their specification makes the trees both a danger (he eats from them, Gnawers crawl out of them) and
something to use. Suite: `rottenfruit`.

**How many trees.** Two as the fight begins, at (56, -20) and (49, -15) (it was four). **Six more** the moment he reaches half his health,
before his first Feast, once, in two groups of three (the designer's next iteration, the same day; it was four, far apart):
- to the south, by where the party starts: (48, -4), (50, -4) and (49, -6);
- to the north, for somebody quick: (46, -25), (48, -25) and (47, -23).

One Wildfire, the spell or the Gate Nade, destroys all three of a group, from 105 of the 281 open tiles for the southern one and 98 for the
northern, and none reaches both. He can come beside every one of them to eat from it. A tile somebody is standing on, or walking over just
then, is passed over for the nearest free one. The log says so. The places are mine (PROPOSAL), for this map only: the real arena is still to be made.
The trees themselves are as they were, below, and so are the Gnawers' rules: one a tree, so with all eight standing he calls eight a turn (it was
six), though none out of a tree on the first of his turns it stands (below). The laboratory's Stage C keeps the four of before: (43, -23), (51, -24), (43, -5) and (53, -5).

**Rotten Fruit** (`data/objects/rotten_fruit.tres`). Every tree destroyed drops one where it stood, whoever destroys it and however: a
blow, a fire, a fall of anything, him eating it down. It lies there until it is thrown or the fight is over. It is no item: it goes in
no bag, and none is left after the fight.

- **Throwing it** is Use, from beside it: Cyrus's secondary action, through his Quick Hands, and a main action for the other three.
  Picking it up and throwing it is the one action. The first click is the fruit and spends nothing, the second is him; Escape or a
  right click puts it back. It goes 16 tiles (the designer, 2026-12-11: "double the range that the fruits can be thrown"; it was 8), over whatever is in the
  way, and never misses. It is no spell, so Gate Devour
  does not answer it, nor does any other reaction of his.
- **What it does**, whoever throws it:

| | | |
|---|---|---|
| Poison | 25, by his resistance | **38** (he is weak to poison); 57 while he is Reeling |
| To his belly, if he has one | 50, straight off it | none of it comes off his health |
| Stagger | 50 | belly or no belly |

  The belly and the stagger were 30 each until the designer's further playtest of 2026-12-11 ("delaying Gnawer spawning made a
  meaningful improvement, but the party still struggles to recover after Feast"): 50 each since, the poison and the range as they were.
  All three numbers are experimental, pending further playtesting.

  It grows no belly, heals him nothing and is not kept inside him.
- **A fruit that tears his belly open**, in order:
  1. The poison. If it fells him, nothing more happens.
  2. The belly. It tears as under any blow: whoever is inside falls out, everything comes back, and his bar takes 0.75 of the most
     the belly had.
  3. The fruit's own 50, on the same bar.

  Both count in full, so a belly of 100 torn by a fruit gives 75 + 50 = 125. Whichever of the two fills the bar staggers him, once.
  Nothing is added while he is already Reeling, and what is past a full bar is lost, as it always was.
  Each is said on its own line (2026-12-12; the designer found a fruit's stagger "more than double the normal amount" in his last
  phase, where a tear was worth 136 and was said nowhere): `Tearing its belly open staggers Erysichthon by 136 (136 of 150).`, then
  `The Rotten Fruit staggers Erysichthon by 50 - that fills the bar.`; over him, `Belly broken! +136 stagger`. A belly torn by
  anything else says its share the same way (`Combat._stagger_said`, `stagger_from`).
- **What says so**: pointing at a tree says it drops a fruit; pointing at a fruit, or aiming it, gives its numbers on him as he is at
  that moment, and whether it tears the belly or staggers him; the log says each step; the glossary has a page for each. Nothing
  is written under his stagger bar (the designer, 2026-12-11: "Remove the explanation under the stagger bar. The player should be able to learn
  that intuitively anyways").

Anything on a map can do the same: **Drops** on what breaks, and **Thrown As** with the **Swallowed** numbers on what is thrown
(`BattleObjectDefinition`), at anybody with **Eats What Is Thrown** (`CombatantDefinition`). Rules: Combat "Thrown to be eaten".

**What to watch while playing it.** The fight writes a file of its own into `docs/lab_runs/` each time it is played in Arena Mode (not in
the public build): trees that came, were destroyed and by whom; fruit dropped, thrown and left lying; what each did; how often he was
staggered, and how often with his belly whole. Since the Gate Nade: when it fell out; who picked it up and whether they threw or kept it; for
every Gate Nade thrown, off the ground or out of a bag, who threw it, with which action, and how many trees it caught and destroyed; and for
every tree destroyed, whether it had come up during the fight and how many rounds and seconds it was after his last Feast and the last
time his belly was torn.

Pictures: the tree and the fruit are the designer's own (2026-12-11).

## Demeter's grove (`data/objects/sacred_tree.tres`)

Sacred trees on the field. A Claw can go at one in reach instead of anybody: what it tears off the tree, he eats - healed by as
much, and into the belly. He does that when nobody is in that Claw's reach, or once a set when he is under half health. The trees
burn: weak to fire, -50. Health 100 at every level (2026-12-05: "Make the trees have 100 hp"; it was 40 at 1 to 400 at 64),
Defense 0. A character bursting through one needs 39 Physical, so Enfina cannot at 18.

## The Gnawers, out of the grove (2026-12-06)

The designer: "change the gnawers' damage modifier to 0.4, have 1 appear every erysichton's turn from each sacred tree when
erysichton reaches 75% of its hp". From the turn he begins at three quarters of his health or under, a Gnawer crawls out of every
sacred tree still standing as each of his turns begins - one a tree (two trees at first, eight once he is at half), none out of a tree felled or burnt, and
none out of one on the first of his turns it stands (2026-12-11: "Make it so that the turn the trees appear, the gnawers don't spawn. they start
spawning from the second turn a tree exists"; `calls_from_turn`, 2; a tree that comes up in the middle of his turn has that turn for its first). They
come at his level (18), weapon base 8 as the waves had, on the free tile nearest their tree, seen coming as anybody arriving late
is, and the log says "Gnawer crawls out of the Sacred Tree". Their Ravenous Bite is x0.4 (it was x1.2); nobody else has it. A bite on Enfina in her stage armour: 5 (about 15 before). The
waves that came before are gone from both stages (I took them out, reading "from each tree" as how they come now; they are three
spawns each to put back if not). So the trees are worth burning for a second reason. Rules: `CombatantDefinition` "Called out of
things" (`calls_creature`, `calls_out_of`, `calls_below_health`, `calls_each`, `calls_weapon_base`), Combat "Called out of the
grove" (`_called_out_of_things`, from the turn's start after `_starving_turn_begins`; `calls_now`, `things_called_from`,
`thing_key`). Anybody can have it. Numbers past the designer's: PROPOSAL.

## Finding his way (2026-12-11)

The designer, of a recording: "erysichton stopped trrying to go to cyrus after a while". Two things did it. Each Gnawer was a wall to him, and
they had closed him in; and with nobody in reach he made for the tile nearest Cyrus in a straight line, which was a dead end beside the drain.
Now he passes over the small ones of his own side, and stands over them, as he does over barrels: they stay where they are (the designer, the
same day: "instead of Erysichton pushing them out of their way, I was thinking he could just pass over them, similar to how he does for the
barrels"). He is drawn over them and seen through where they are. On their own turns they run out between his feet, or through to the other
side, but do not stop under him. A blow aimed at a tile he shares with them asks which, and an area catches them all. A shove carries him over
them too, and Gnawers frozen round him no longer hold him in (Combat "Over the small ones"; anybody Large or bigger, over Tiny or Small ones of
its own side two sizes smaller). And whoever closes in goes by the way there is, round walls and water, not by the straight line ("The way
round"). Both are for every creature, not only him. Suite `erysichthon`, on the recording's own board: he strikes in each of four turns.

## Breaking through a Wall of Stone (2026-12-25)

The designer, asked whether his Claw and Chomp should break one: "Yes". Both are marked Breaks Reinforced Objects. He still goes round
when he can, and while somebody is in reach, a tree can be eaten from or Feast is ready, the wall waits. With no way in, he strikes the
section that opens the shortest one, with every blow he has that turn. A section has 400 health. At level 18 a Claw takes 18 off it and a
Chomp 27, so a section falls in 9 turns. He needs a gap two tiles wide, so a long wall takes him two sections: about 18 turns, or 9 once
he is Famished and has two sets. Suite `breach`.

## His last lunge (2026-12-07)

The designer: "When it reaches 10% hp, it lunges onto the closest ally, and that ally has to do a quick time event. If failed,
Erysichton hits them twice with Chomp. If succeeded, Erysichton deals no damage. In addition, if Enfina was the one doing the quick
time event and she succeeds, she does two greatsword attacks on Erysichton. If it was Cyrus, he does one rapier attack and quickly
jumps away from Erysichton five tiles. If there is a wall before the fifth tile, his movement should stop there. Barrels shouldn't
stop this movement and if there is a barrel on the fifth tile, he stands on it."

How it is built (Combat "A last lunge"; suite `erysichthon`):
- **When.** Once a fight, the moment a loss of health leaves him at a tenth of his most or under - and once whatever did it is
  done: the end of that move, or between turns (a burn at his turn's start). Not if the blow fells him.
- **His tell** (the designer, 2026-12-07: "for erysichton for now play the growl sfx before it lunges forward"): his own growl (`last_lunge_sound`), heard from where he stands 0.6 s before he springs (PROPOSAL). Then the view frames the two of them, and the quick time winds up as every quick time does now (QuickTime "The wind-up": the world slowed, the view leaning in, the edges darkening, a sting, the panel beside whoever he lunges at).
- **Onto whom.** The nearest of the party he can see (one hidden from him is passed over; nearest by tiles between them, then
  whoever came first). He springs right beside them, as his lunge in a turn does, provoking nothing; already beside them, he
  hops a tile back and springs in again where he stands (the designer, 2026-12-07: "have him jump back and then forth again,
  without provoking any reactions" - only a look, his tile never changes, so nothing is provoked; a little hop where there is no
  room behind him; the hop's numbers PROPOSAL); with no room beside them, as near as Chomp reaches (two tiles); with none of that, he gathers himself
  and finds no room, and the lunge is spent.
- **The quick time**, theirs to play (over a network, on their player's machine): "Dodge the jaws!", four keys in one second
  (`data/quick_times/erysichthon_lunge.tres`; the designer, 2026-12-07: "Make Erysichton's quick time have half the duration" - it
  was two seconds; the sequence is a placeholder of mine).
- **Failed:** two Chomps that land without a roll. Each is a whole Chomp - its damage and the five of their main stat it takes -
  and somebody under a quarter of their health is swallowed whole by it, as by any Chomp, which ends the biting.
- **Done:** nothing lands. Enfina then swings her Greatsword Attack twice at him, and Cyrus thrusts his Rapier once, each rolled
  as any blow, from wherever he lunged at them (the jaws were on them). Then Cyrus leaps five tiles straight away from him, the
  nearest of the eight ways: over barrels, raised ground, water and anybody; a wall stops him on the tile before it (so does the
  map's edge, a wall standing in the fight - a Wall of Stone, a door - and, on a diagonal, two walls corner to corner); he lands on
  the furthest of those tiles there is room on, up on a barrel at the fifth. A leap leaves anybody up on a barrel whether or not
  they climb (he has Cat Burglar only from 24), and they step down off it anywhere, as anybody up there does.
- **Who answers how** is on each character (`CombatantDefinition` "Answering A Lunge": `answers_lunge_with`,
  `answers_lunge_times`, `answers_lunge_leap_tiles`), and the lunge on the creature ("A last lunge": `last_lunge_below` 0.1,
  `last_lunge_quick_time`, `last_lunge_skill` chomp, `last_lunge_bites` 2), so anybody can be given either. Alithia and Prometheus
  have no answer: theirs only slips the jaws (the designer, 2026-12-07: "Alithia and Prometheus simply don't take any damage").

## The balance of 2026-12-10, side by side

| | Before | Now |
|---|---|---|
| Health at 1 / 18 / 64 | 225 / 589 / 1575 | 285 / **750** / 2010 |
| Belly, a point of maximum health devoured | 1 | 1 |
| Belly, a point of a main stat devoured | 3 | **0.5** |
| Belly, an item devoured | 15 | **0** |
| Belly, a spell devoured | 25 | 25 |
| Belly, a point eaten off a tree | 1 | 1 |
| Belly, somebody swallowed | the health they had left | the same |
| Belly, one Claw landing / one Chomp landing | 10 / 25 | 10 / 12.5 |
| Belly, a Feast on all four, no Rotten Meal | 300 | 140 |
| Stagger, a point of damage | 0.6 | **0** |
| Stagger, a condition shrugged off | 15 | **0** |
| Stagger, the belly torn open | 0 | **0.75 of the most health it had** |
| Stagger bar | 150 | 150 |
| Reeling | +50% against him, heaves up whoever is inside | the same, and **no reactions** |
| Main stat / second | Physical / Mindfulness | **Self** / Physical |

His phases are where they were (half and a quarter: 375 and 187 of 750), and so are Feast, Claw, Chomp, Starving, Gate Devour's contest, the
trees, the Gnawers, the Rotten Meal and his last lunge. The laboratory's summary (`tools/lab_metrics.gd`) has, for him: each time his belly
was torn open - the most health it had, what was left before that blow, the stagger it gave, his phase and health, and the rounds, turns and
seconds since his last Feast - the round, phase and health of every stagger, how many there were, and how many spells he devoured.

**Ideas kept for later, not built (PROPOSAL; the designer, 2026-12-10):**
- **Devouring staggers him, in Insatiable only.** His hunger makes him stronger most of the fight and turns on him at the end. Before that,
  a Feast should not punish him by itself: the party has to go for the weakness.

## A reading of him is his whole turn (2026-12-11)

The designer, with recordings: "There were times that although he could hit someone, he would hit nothing"; "At one point he moved to try
hit alithia but still was too far and didn't hit anything"; "in one of the foresights, it said it would only feast enfina, but it actually
feasted everyone".

The first two were one mistake, and not a plan to kill Alithia a turn later. Once Alithia read him, his whole turn became a single blow
at the marked tile: he left out the rest of his blows, swung at a tile nobody stood on any more, or stopped too far away. Now:
- what is read is his turn as he would play it - "Claw and Chomp on Enfina, then Claw and Chomp on Cyrus" - and all of it is played;
- if nobody stands on the marks any more, or the turn has become another (Feast come in between), he plans afresh and the future is
  changed, as with anybody;
- Feast is shown on everybody it will land on, where they stand now, with whoever it would finish or swallow.

Every other enemy is still held to the blow that was read. So the fight is harder than the recorded ones whenever Alithia reads him.
Rules: `Combat._plan_attack_sets`, `intent_tiles`, `_foreseen_end`, `_blows_said`. He also judges what he would reach from a tile in the shape
he would fold to there (`shape_at`); before, folded, he could walk up to somebody and open out past them.

## What Study does not show

Study's sheet reads only what he has now. The boss health bar has no marks where a phase begins (`ui/boss_bars.gd`), and a boss's
codex second page lists only the phases that had begun the furthest time it was studied (`Campaign.codex_phases_seen`,
`CodexPage.second_page`); the journal no longer says the second page waits on "its first phase".

**But the party hears of a change** (2026-12-05; the designer chose hints 3, 5 and 6 of the suggestions that day; placeholder
looks). Each study notes what it read on him (`Combat` "What a study read": his moves, his passives, how far into his phases he
was).
- **A companion says so** as a phase begins, when he has been studied in this fight or the codex has a page of him that has not seen
  this phase: Prometheus, "I need to study this further...", or Enfina, "Be careful, I don't recognise this new stance!" - the
  designer's lines, one of the two (`CombatLines.sheet_changed`, `Combat._say_the_sheet_changed`).
- **His sheet** shows what has come since the last study as "???" - a move on a shelf of its own, Not yet read, with nothing of what
  it is, nor its uses among his castings; the phase itself on the Sheet page - and once he is studied again, marks what that study
  read for the first time New, in gold, with a shorter reveal naming it ("Studied again: Erysichthon - new: Famished, Feast"), once
  a reading (`CharacterSheet` "What has changed since they were studied", "Studied again, and something new").
- **The journal**: while anything in the codex is unread, a gold dot on its Enemy Codex button and a mark beside the enemy's name;
  on his page, what is new since it was last read, in gold over its words - a whole page, or only the phases since
  (`Campaign.codex_unread`, `read_codex`, flags `codex_read:` and `codex_phases_read:`; `Journal` "What is new in the codex").

## The stages

- **Arena Mode: Erysichthon** (`data/encounters/boss_erysichthon.tres`, in place of `boss_glutton.tres`): the party and he at 18,
  the end of Chapter I (the designer, 2026-12-06; it was 22), two sacred trees and six more at half his health (above), the
  Rotten Meal first in Cyrus's belt, and the Gnawers out of the trees (below). The six that came in waves - two on round 3, two
  when his belly first broke, two once three of his side had fallen - are gone from the stage (the designer, 2026-12-07:
  "nope, gnawers work as anticipated"). The supporting enemy is still the designer's to choose.
- **The laboratory's Stage C** (`data/encounters/lab/lab_c_erysichthon.tres`): a copy of the arena stage, all of it at 18, as it was before the
  iteration of 2026-12-11: "Do not change ... other encounters". Its four later trees and its Potent Cure Potion stay until the Arena's are
  settled.

## How he looks, until he is drawn (2026-12-05)

His artist is to draw and animate him; meanwhile he is the designer's own drawing (2026-12-11, before that the barbarian's frames,
tinted green): `art/enemies/erysichthon/erysichthon.png`, and `erysichthon_belly.png`, swollen, while his belly holds something to
tear (`CombatantDefinition.belly_frames`, put on and off by `Combat._swell`), each 256 x 256 drawn four times as big; the drawing at
768 is his boss reveal's portrait (`BossDefinition.reveal_portrait`). A still, so these placeholders stand in
(the designer: "Sure let's try all of this", of the proposals that day; Feast as the designer pictured it). All of it is only to look
at - nothing rolled, nothing in a fight changed, none of it headless or while a network fight is caught up on - and its numbers are
approved for now with the rest (`MoveFeel` "Erysichthon, until he is drawn", `CombatantSprite` "A body that lives a little"):

- **His body**: a slow breath while nothing else is done to him (3.4 s, 2.2% bigger at its deepest), a lean into each blow he throws.
  His eye (`glowing_eyes` on his definition, one point on the picture, 0.511 across and 0.171 down) lights up as a phase begins: a glow in
  Famished, brighter in Insatiable.
- **Claw**: four rake lines across whoever it lands on, the other way each time (ImpactLook RAKE).
- **Chomp**: jaws snap shut on them, and he squashes along the bite (ImpactLook JAWS).
- **Vitality Devour**: health he drains comes in along a thin red thread, and the devoured end of their bar flashes red; a stat comes
  as a mote of gold light into his belly. An item he eats flies into his belly.
- **Swallowed whole**: a copy of their figure shrinks and fades into him while he swells with a gulp. Heaved up, they are thrown out of
  his belly with a green puff and land with a thud.
- **Gate Devour**: a tongue lashes out to the caster (ProjectileLook TONGUE), and the spell's glyph cracks into shards in its gate's
  colour, dragged into his belly.
- **Feast** (ProjectileStyle SHADOWS): the light drains, and a shadow crawls from him to each of the party over 1.5 s, jaws at its
  tip. They bite together - the world slowed a beat, a shake, every number at once - and stream what they took back along themselves
  as the light returns. The damage waits on the bite, as any blow waits on what flies.
- **A phase beginning**: the screen dims to half and comes back over 1.4 s, and his eyes light.
- **Reeling**: he tilts and wobbles until it ends, and heaves up whoever he has swallowed.

Another creature can have the breath, the lean and the eyes: tick `placeholder_life` and give it `glowing_eyes`. The looks of the
moves are on the skills (`impact_look`, `projectile_look`, `projectile_style`), so the artist's work replaces them one by one.

### Picture slots (2026-12-06)

The designer: "yes make the picture slots". Each drawn look has a file it is drawn from once there is a picture there, in
`art/fx/erysichthon/`: save a PNG under the name and it is drawn in place of the code's drawing the next time the game starts. When
it plays, where, for how long and how it fades stay as they are. Nothing else is needed, and an empty slot keeps the code's drawing
(`MoveFeel` "His pictures, when they come"; the release check lists every slot still empty in `release_report.md`, "Pictures still
to draw"; suite `erysichthon`, "his picture slots").

| File | What it is | How it is drawn |
|---|---|---|
| `claw_rake.png` | Claw's marks | **yours** (2026-12-11, from Piskel, put in three times as big, pixel for pixel: 288 x 288, about a tile); over whoever or whatever is hit, a Sacred Tree too; turned over left to right when he rakes back |
| `chomp_jaws.png` | Chomp's jaws, and the jaws at each Feast shadow's tip | **yours** (2026-12-11, from Piskel: its empty edges trimmed so the tips are on the bottom edge, then three times as big, pixel for pixel: 270 x 138); the upper jaw, teeth pointing down along its bottom edge; the lower jaw is the same picture upside down; a Feast's at 0.6 of its size |
| `tongue.png` | Gate Devour's tongue | **yours** (2026-12-11, drawn upright, turned a quarter round clockwise to lie from left to right, trimmed, twice as big: 192 x 72); laid along from his mouth (left end) to the caster (right end, its tip), bending as it lashes |
| `feast_shadow.png` | each Feast shadow | **yours** (2026-12-11, drawn upright, turned as the tongue, one and a half times as big: 140 x 112, as thick as the code's); laid along from him (left) to whoever it crawls to (right) |
| `drain_thread.png` | the red thread health is drained along | laid along from them (left) to his belly (right) |
| `drain_mote.png` | a mote of light: a stat drained, what runs along the thread (0.3 of its size), what Feast's shadows bring back (0.6) | tinted gold, so draw it in white |
| `devoured_shard.png` | each shard of a spell he devours | drawn at the size of each shard and turning as it flies; tinted the gate's colour, so draw it in white |
| `eye_glow.png` | one glowing eye, drawn on each of his eye points | its light added (black shows nothing), at its own size in his picture's pixels, from his first phase |
| `belly_burst.png` | his belly torn open | its middle on the belly's, played once through over 0.85 seconds (2026-12-11) |

And one in his own frames: a **`belly_torn`** animation in his Sprite Frames, if there is one, is him doubling over as his belly is
torn open, played once and back to standing; with none he squashes down as from a blow (`CombatantSprite.double_over`). It should not
loop. It plays though his swollen frames are on him as the belly tears (he is drawn as himself at once), and if the blow that tears it
fells him, he falls by his death and stays down (2026-12-17).

The rules for every slot:
- **Size**: a picture is drawn at its own size, a tile being 256 pixels across, as the figures are (the eye: in his picture's pixels).
- **Frames**: the claw, the jaws, the mote, the shard and the eye can be a strip of square frames side by side, exactly a whole
  number of times as wide as it is tall (two or more). The strip plays once through over the look's life (the eye loops once a
  second). Any other shape is a single picture.
- **Laid along**: the tongue, the shadow and the thread are one picture stretched from end to end, keeping their own height across.
- What stays the code's: the board darkening for Feast and for a phase, the flash as jaws shut, the spell's glyph cracking, the
  breath, the lean, the squash, the wobble while Reeling, and the swallowed and heaved figures (those are their own pictures).

## His belly torn, and his trees eaten, made plain (2026-12-11)

The designer, of the suggestions that day: "Do B1, B2, B4, T3 and similar to how it uses claw marks on the allies, have it also show
them at the trees, as if he is attacking them". Only to look at and to read; nothing in a fight changes. Every number and word PROPOSAL.
- **B1, the burst** (`MoveFeel.belly_torn`, from `Combat._break_part`): green bursts out of the belly with a ring and a spray falling,
  the world slows a beat (0.45 seconds) and shakes, a rip sounds (SoundBank `belly_torn`, a stand-in until a sound goes there), and he
  doubles over (above). Its picture is `belly_burst.png`. It is as big as the belly: his, two tiles a side, bursts twice as wide as a
  belly of one tile would (the square root of the tiles it covers).
- **B2, what comes out goes home** (`MoveFeel.given_back`, from `Combat.give_back_all`, torn open or fallen, never as the fight ends):
  one thing after another, 0.3 seconds after the burst and 0.12 apart, each flying for 0.85: maximum health as a red mote into
  whoever it was taken from, an attribute as a gold one, a spell as its shards in its gate's colour, coming together over its caster
  into its glyph, an item as its icon. Nothing for a tree's meal; somebody swallowed falls out, as before. A spell he heaves back up
  because his belly holds no more is seen going home the same way. An item put back in the bags says nothing of its own ("Enfina
  receives..."): the line below says it, and something with no room in their bags is not said to be given back.
- **B4, said person by person** (`_note_given_back`, `_given_back_line`): after "Erysichthon heaves - everything it devoured comes
  back out.", a line each: "Cyrus gets back 10 maximum health, 5 Self and the spell InstaHack." / "Enfina gets back a Smoke Bomb."
- **T3, the heal stands out** (`Combat._eat_from`, `MoveFeel.eaten_from`): "+26 eaten" over him, as big as a number gets; a green
  thread from the tree to his belly, pulled in; motes off him and a mend's sound; his bar on the board and his boss bar lit green,
  pulsing (`CController.flash_healed`, `BossBars.flash_health`); and the log adds "Erysichthon heals 26 from the Sacred Tree 3." What it
  heals is what he had room for: whole already, nothing is said or lit.
- **Your teeth** went in the same day as Chomp's jaws (`chomp_jaws.png`), above.
- **His claws at a tree**: the marks were already drawn on a tree he clawed (half a second, a tile across), but a tree is of his
  side, so it took the blow as an ally takes help, with a green flicker and a nudge. Now a tree he feeds on (`Combat._fed_on_by`) is
  struck as anybody of the other side is: it flashes red and flinches from the blow, squashing, with your claw marks across it.

## The Ash Warden and the Bellkeeper, gone (2026-11-27)

"Remove ash warden and bell keeper from the game." Their files, their aura and the bell are test fixtures now (`tests/fixtures/`,
for the `bosses` suite, which tries boss systems on them); the laboratory's Ash Warden variant and its two demo scenes are set aside
in `docs/set_aside/`; their stages are off Arena Mode.
- **The card game's Ash Warden and Bellkeeper elites went too** (2026-12-05: "Yes the two elites of the card game go too"): their
  enemies and fights are in `docs/set_aside/card_enemies/` and `card_encounters/`, and `tools/build_card_ai_content.gd` no longer
  makes them. The elites left are the Bound Beast, the Golem and the Ogre. Toll and Overtime, their traits, stay in the card game,
  on no enemy for now (the `cards` suite still tries both).
- **Choking Ash is gone** (the designer, 2026-12-07: "Remove choking ash"). Only the Ash Warden inflicted it, and Alithia's
  Unbowed VI (from 46) guarded only against it. The condition is a test fixture now (`tests/fixtures/choking_ash.tres`, for the
  `bosses` suite's Ash Warden and falling ash), and Unbowed is six ranks: the old VII, Stunned at 56, is Unbowed VI, and 46 is
  no longer one of its levels.

## Still open

1. The supporting enemy of his stages (The stages).
2. Everything here, as playtesting goes on.

Settled 2026-12-07: Unbowed VI (Choking Ash removed, above); the lunge's quick time, four keys in one second, half what it was
("Make Erysichton's quick time have half the duration"); Alithia and Prometheus have no answer ("Alithia and Prometheus simply
don't take any damage"); the Gnawer waves stay gone ("nope, gnawers work as anticipated").
