# Every move by all of its attribute

24 December 2026, answered on the 25th. The rule, your six tether numbers and **the enemies' 28 numbers are in**. Every enemy does what it did before the rule, within 7%, in the fights of the story and of Arena Mode's ordinary cards.

All 64 levels are in [attribute_scaling_levels.md](attribute_scaling_levels.md), written by the probe `tests/probes/scalingreport_test_driver.gd` from the game's own functions.

## What you decided (25 December)

1. **The enemies' numbers are in**, all 28 below.
2. **They are kept on the move itself.** A move the party has too got a second number, **Enemy Modifier**, right under its Ability Modifier in the Inspector. Only the other side uses it. 0 means the same as the party's. You see the result on the enemy's sheet. A move only enemies have simply has a new Ability Modifier. When you review a move, clear or change that one number.
3. **The Mimic is corrected too**, by one number on its Mimicry: **Copies At Share**, ×0.77. It counts for the moves that have no Enemy Modifier. The others use theirs.
4. **Throwing a rider off** is ×0.40.

## For you to decide

1. **The acid inside Erysichthon** was not on the list of 28, and I should have put it there. It is a condition, not a move, and it rose with the rest: 16.5 a turn before Defense, now 21 (+27%). ×0.39 in place of ×0.50 would give it back. Shall I?
2. **The Ogre's Ground Pound** is 8% over what it was at level 54 and 9% at 64, in the throwing trial's two late fights only. Those are later than any Ogre I had counted. Leave it, or give it a number of its own there?
3. **The Mimic copying Sass Club** hits about 15% harder than it did. That number (×1.30) is right for the Rat and the Imp, who are poor at it, and the Mimic is not. Worth an exception?

## What changed

- **All of it goes by 100% of the attribute now**: attacks, spells, summons, reactions, readied moves, burns and other conditions that hurt, ground that hurts, and heals that go by a dial (Grace, Purification). It was 70% for everything but the four heroes' moves that take no gate.
- **How much more:** +23% at level 1, +33% at 18, +39% at 64, with the basic weapon. Less with a better one: +16% at 64 with a weapon base of 100.
- **What stayed as it was:** Item Power (bombs, Gate Nades), the heals that say their own share (Light Heal, Heal, Communion, Restoration, Restorative Aura, False Life, Cauterise, Mend the Bound), shares of somebody's health, contests, Wall of Stone's health, and what each hit takes off a tether, but for your six.
- **Lightning and a place's own fire** used the same sum with nobody's attribute behind it, only the level of whoever they catch. They are nobody's move, so they keep the damage they had (`Stats.HAZARD_SCALING`).
- **What the heroes' weapon attacks and Prometheus's cantrips do is unchanged.** Batch A had them at 100% already.

## What the enemies do now

The party standing still, played out by the enemies' own AI. "Health lost" is the share of the whole party's in the first three rounds; it can pass 100%, since the last blow counts whole. The middle number is the rule without the 28 numbers, which is how it was for a day.

|Fight|Rounds until it is over, before → without the numbers → now|Health lost in three rounds, before → without them → now|
|---|---|---|
|Sewer Intro Fight|8 → 8 → 8|37% → 45% → 37%|
|Lab Fight|3 → 3 → 3|34% → 44% → 34%|
|The Bound Golem|6 → **4** → 6|78% → 100% → 76%|
|City Fight|3 → 3 → 3|114% → 122% → 113%|
|The Alchemist|2 → 2 → 2|109% → 110% → 109%|
|Big and Small|4 → **3** → 4|99% → 111% → 94%|
|Hired Blades|4 → 4 → 4|70% → 85% → 66%|
|Two Floors|6 → **5** → 6|65% → 77% → 65%|
|**Erysichthon**|12 → **9** → 12|26% → 40% → 26%|
|The Colossus|21 → 20 → 21|6% → 8% → 6%|
|The Summoner|7 → 7 → 7|35% → 45% → 36%|
|Sixty-Four|3 → **2** → 3|109% → 132% → 111%|

One clean hit that downs somebody from full health, by the level it starts at (basic weapon, their usual armour):

|Blow|Who|Before|Without the numbers|Now|
|---|---|---|---|---|
|Greatsword Attack|Prometheus|51|**24**|46|
|Ground Pound|Prometheus|24|**4**|20|
|Burner|Prometheus|37|**12**|33|
|Nail Projectile|Prometheus|never|**30**|58|
|Savage Bite|Prometheus|never|**30**|never|
|Chomp|Prometheus|never|**41**|never|
|Wildfire|Cyrus, Alithia|never|**44**|never|
|Feast|Alithia|never|**51**|never|
|Self Destruct|Cyrus, Alithia|63|**33**|56|

### Erysichthon at 18

His weapon base is 12 and he goes by Self, 30, so the exact number is the old one × 33 ÷ 42.

|Move|Old|Exact|Yours, and now|Prometheus takes: before → without it → now|Alithia|Enfina|
|---|---|---|---|---|---|---|
|Claw|×0.80|×0.6286|**×0.63**|17 → 21 → 17|16 → 20 → 16|13 → 16 → 13|
|Chomp|×1.20|×0.9429|**×0.95**|25 → 32 → 25|23 → 30 → 23|19 → 24 → 19|
|Feast|×2.40|×1.8857|**×1.90**|50 → 63 → 50|47 → 59 → 47|38 → 48 → 38|

Your cleaner values come to the same damage as the exact ones, to the point. Cyrus takes what Alithia does, but half of Feast while he can give up a Rotten Meal. Claw's healing at a Sacred Tree goes by its damage, so it comes back into line too.

## The enemies' numbers

One number has to do for every level and weapon an enemy is met with, and the exact one moves with both (×0.81 of the old at level 1, ×0.74 at 64, basic weapon). These are the middle, rounded as you rounded his. In brackets, how far off they are in the fights there are.

**Moves only enemies have** (the Ability Modifier itself changed)

|Move|Whose|Old|New|
|---|---|---|---|
|Claw|Erysichthon|×0.80|**×0.63** (0%)|
|Chomp|Erysichthon|×1.20|**×0.95** (+1%)|
|Feast|Erysichthon|×2.40|**×1.90** (+1%)|
|Savage Bite|Bound Beast|×1.35|**×1.00** (0 to +3%)|
|Ravenous Bite|Gnawer|×0.40|**×0.30** (−2%)|
|Ground Pound|Behemoth, Colossus, Ogre|×2.00|**×1.60** (−1 to +3%)|
|Rockfall|Behemoth, Colossus, Stone Golem|×1.60|**×1.25** (−3 to 0%)|
|Self Destruct|Bomber|×3.00|**×2.30** (−1 to +2%)|
|Nail Projectile|Hired Bow, Ranger|×1.35|**×1.05** (−4 to +6%)|
|Venomous Shot, and its Poisoned|Hired Bow, Ranger|×0.80, ×0.40|**×0.62, ×0.31** (−5 to +5%)|
|Flammable Limb, and its Burn|Ranger|×1.00, ×0.50|**×0.75, ×0.375** (−1 to +2%)|

**Moves the party has too** (the party's number stays; this is the Enemy Modifier, and what the move leaves burning or on the ground follows by the same share)

|Move|Whose|Old|New|
|---|---|---|---|
|Greatsword Attack, from level 8|Barbarian, Behemoth, Stone Golem, Ogre, Pit Champion, Sellsword|×1.50|**×1.15** (−5 to +7%)|
|Follow Up Attack|Barbarian, Pit Champion|×1.50|**×1.10** (−3 to +2%)|
|Sweep Strike|Barbarian|×1.40|**×1.05** (−3 to +4%)|
|Hurl|Barbarian, Pit Champion, Sellsword|×1.00|**×0.75** (−5 to +4%)|
|Rapier|Alchemist, Priest|×1.50|**×1.20** (−4 to +5%)|
|Sass Club|Imp, Rat|×1.50|**×1.30** (0%)|
|Water Spike|Priest, Summoner|×0.70|**×0.55** (−3 to +7%)|
|River Flow, and its Frozen|Priest|×1.40, ×0.20|**×1.05, ×0.15** (−3 to +2%)|
|Fire Burst|Imp, Sorcerer|×0.70|**×0.55** (−3 to +7%)|
|Fire Blast, Rock Throw, Wind Shot|Sorcerer|×1.20|**×0.93** (−5 to +5%)|
|Burner, its Burn and its ground|Sorcerer|×1.70, ×0.25, ×0.50|**×1.30, ×0.19, ×0.38** (−4 to +4%)|
|Gust Blast, and its Windswept|Sorcerer|×1.20, ×0.10|**×0.90, ×0.075** (−5 to +2%)|
|Crystalise and Wind Swoon, and what they leave|Sorcerer|×1.00, ×0.10|**×0.75, ×0.075** (−5 to +2%)|
|Wildfire|Sorcerer|×2.60|**×1.95** (−1 to +2%)|

Greatsword Attack is ×1 before level 8; an enemy that young has the same share of it, ×0.77. The Rat's, the Imp's and the Alchemist's melee attacks go by an attribute they are not built round, always 10, so theirs hardly move with level. The levels report has the same sum enemy by enemy.

**The Mimic's copies** of a move with no Enemy Modifier: the exact share would be ×0.81 at level 1, ×0.77 at 8 and ×0.75 at 14 and 16, so ×0.77 is 5% under at 1, right at 8 and 3% over from 14 on.

## What to watch

- **Spells have caught up with weapons.** Batch A had put Enfina's and Cyrus's attacks a good third ahead of where they stood against spells. At 18, Enfina's Greatsword Attack was 1.7 times a Wind Shot and is 1.3 times one again, as before Batch A.
- **The top of the ladder.** At 64 the party's spells do 39% more and the enemies do what they did. Sixty-Four was already easy for the party.
- **Burns with no dial of their own.** Flame Edge's Burn and Weird's Dread go by the condition's ×1.00, where Burner's Burn is ×0.25. At 64 that is 91 a turn before Defense, up from 66. If that was never meant, it matters more now.
- **What an item does is nobody's.** A Gate Nade carries a whole spell in it, its Enemy Modifier too, but goes by its Item Power on both sides.
- **Being devoured costs more.** Each point of Intellect Erysichthon eats now takes a whole point out of a spell's sum, not 0.7.
- **Things break sooner.** The heroes' weapon blows on barrels, doors and walls count the whole attribute too, and so do Caltrops (8 → 11 a step at 18).
- **Called-up allies** always have the basic weapon, so they gain the most: the Kindled Hound's bite 30 → 40 at 18, the Illusory Dragon's breath 105 → 146 at 64.

## Prometheus

Before anybody's Defense, basic weapon.

|Level|Cantrip (Fire Burst, Zephyr Dart, Caucasus Shard)|World spell (Fire Blast, Wind Shot, Rock Throw)|World ÷ cantrip|Wildfire|Its Gate Nade|
|---|---|---|---|---|---|
|1|11|16 → 19|1.45 → 1.73||104|
|8|17|22 → 29|1.29 → 1.71||104|
|14|22|28 → 37|1.27 → 1.68|61 → 81|104|
|18|25|32 → 43|1.28 → 1.72|70 → 94|104|
|28|34|42 → 58|1.24 → 1.71|92 → 125|104|
|41|45|56 → 77|1.24 → 1.71|121 → 166|104|
|54|55|69 → 95|1.25 → 1.73|148 → 205|104|
|64|64|79 → 109|1.23 → 1.70|170 → 237|104|

- **A gate is worth paying for at every level.** A World spell is always 1.7 times a cantrip now. It had slipped to less than a quarter more.
- **His own Wildfire passes the Nade at 22, where it was 34** (at 19, where it was 26, with your ten sample weapons). The Nade does 104 in anybody's hands, so it is worth throwing early and is mostly for the others later on.
- On an enemy of his level, two Wildfires fell the average and the tough where three did, and four World spells where five or six did.

## The six tether numbers

Fire Burst, Zephyr Dart and Caucasus Shard take 6 off a tether; Fire Blast, Wind Shot and Rock Throw 10. All six took the ordinary 12.

Who else has them, and so wears a tether more slowly too:

- **Fire Burst:** Enfina, the Imp, the Sorcerer, and Prometheus's part of Coordinated Strike in the techniques trial.
- **Fire Blast, Wind Shot, Rock Throw:** the Sorcerer. Wind Shot is also the Prepared Wind Shot.
- **The Mimic**, whichever it copies.

So the Imp's and the Sorcerer's fire now lets the party hold a tether twice as long. Zephyr Dart and Caucasus Shard are Prometheus's alone, and no Gate Nade copies any of the six.

## How it was checked

- The "before" numbers were compared with a copy still running the old code: 9,000 numbers, every one the same.
- The suite `scaling` plays real blows, a burn, burning ground, a summon's bite, a reaction and a heal, from both sides, and holds each to the whole attribute, to what the aim prompt promised and to what the sheet says on a map. The AI reckons with the same function as the prompt.
- The suite also holds every one of the 28, the Mimic's share and the rider's ×0.40 to what the enemy's blow, its aim prompt and its sheet say, and the party's version of each shared move to what it was.
- The twelve fights were played once each: with nobody of the party acting they come out the same from any seed.
- All 199 registered suites pass on this change. One needed its setup changed: `archetypes` sets a level 14 Sorcerer on three level 8 heroes with every stat at 1, and one Wildfire now fells all three before the turn it checks has ended. They are given more health; what it checks is the same.
