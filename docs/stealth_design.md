# Stealth: what is decided

The designer's decisions on ambushes and takedowns of 2026-12-17 ("Additional design decisions - Ambush and Stealth")
and of 2026-12-18 (their review of the trial), what of them is built, and what is only written down until they want it
built. Each has a row in
`docs/design_status_ledger.csv` (2026-12-17). How the stealth maps work is in `CLAUDE.md`, "Stealth maps".

## 1. Caught off guard (APPROVED_TRIAL, built 2026-12-17)

**The rule.** Whoever an ambush catches unaware (an F ambush, a move from the map that springs one, or a conversation's
agreement, `Campaign.parley_surprise`) is caught off guard:

- no reactions at all until their own first turn begins - not a Readied move, not one a passive makes free;
- as that turn begins they can react again, and that turn has no main action;
- their initiative, their walk and their secondary action stay theirs, and their turn's start and end go as any other
  turn's (what ticks as a turn begins, what wears off as it ends);
- who can be caught (`StealthWatch.build_fight`: unaware, there from the first round) and whoever is immune to the
  condition are as before.

Each creature's own first turn ends it, not the round. Anything else that stops reactions (Dazed, Poisoned, being swallowed
and the rest) goes on doing so by itself.

**What it replaced.** Being caught off guard used to cost the whole first turn. The designer's reasoning: losing a whole
turn is too strong, above all beside the larger Readying to come; holding back their initiative instead was turned down,
since it can hand somebody two turns in a row across the end of a round. It is a trial, to be played in Evergrove.

**Where it is.** `data/conditions/surprised.tres` (Prevents Reactions, and the new Takes The Main Action on
ConditionDefinition, worn off at the start of a turn); Combat "Caught off guard": `catch_off_guard` puts it on as the fight
is laid out, before an ambush's opening blow, and `_off_guard_passes` takes it off at the top of their first turn - the
fight's first (`start_first_turn`) or any other (`_advance_turn`). Every reaction asks `_can_react`, which reads Prevents
Reactions, so the Readied and the free ones are stopped there too. The suite is `ambush` ("caught off guard: no reactions,
then no main action").

**The designer's review, 2026-12-18:** "The reported trial matches the approved direction." Two of the points below that
were decided while building it are now theirs, and the AI's turn was reworked to their words.

- *Stunned through the first turn* (CONFIRMED): "A creature stunned through its first turn consumes its Caught off guard
  penalty normally." The stun takes that turn and the penalty goes with it; the turn after is whole.
- *The AI's turn* (reworked 2026-12-18 to the designer's direction): "Preserve ordinary AI positioning priorities while
  accounting for the unavailable main action. Do not universally force ranged creatures to approach the party. Allow
  creatures to remain in advantageous positions. Preserve appropriate movement and secondary-action usage." It used to be
  played as the turn a declared move lands in (everybody walked nearer); now each plays it as a turn of its own sort with
  no blow in it (Combat "Caught off guard, for the AI": `_ai_off_guard_turn`, `_ai_off_guard_place`):
  - broken, they run; held, they stay; the AI's mind has its say as on any turn (hanging back for the pack, back to a ward,
    after somebody in the dark, off bad ground, falling back), none of it ending in a blow;
  - a ranger or a caster uses its secondary from where it stands and then takes the safest tile from which it could still
    strike whoever it most wants next turn - where it stands, if nowhere is safer; it closes in only when that one is out
    of reach even of that, as on any turn with nothing in reach;
  - a healer cleanses with its secondary if it can and keeps the most of its side in reach of a heal; the Alchemist and a
    summoner play their own turn, which already went on without a main action;
  - a guard keeps its post; whoever fights close goes to where it would strike from this turn and strikes nothing there
    (with nothing in reach, it closes in as ever), then uses its secondary.
  Whatever needs the main action - breaking free, shaking off a climber, a declared move, a potion, a throw, a hazard set
  off, readying - waits for their next turn. The suite checks a ranger in reach takes no step closer (three tiles from the
  party, then six), a barbarian goes to his striking tile without a blow, a priest strikes nothing either, and a sorcerer
  stunned through his first turn spends the penalty.
- *Reactions* (CONFIRMED): "Preserve the prohibition on all reactions, including free reactions, until the creature's first
  turn begins."

Still the builder's choice, PROPOSAL for the designer:

- The danger view shows only what their secondary action could reach on that turn.
- Intuition (Alithia's reading) says there is no blow to read rather than foreseeing one.
- With no main action in that turn they cannot ready anything in it either, since readying costs the main action.

## 2. What takedowns are for (CONFIRMED)

Takedowns are mainly a way to make the fight to come easier and to shape it - fewer guards, a better place to begin, a
guard out of the way - which is what makes Cyrus Cyrus, without leaving the other three with nothing to do. An encounter
that can be won by takedowns alone should be a rare exception.

That balance comes from what the stealth maps already have: patrols, sightlines, where the enemies stand, and the hiding
spots. **Not to be added at this stage:** any cap on how many takedowns there may be, and any new way of being detected.

For whoever lays out a map (Evergrove first): a guard who can be taken down should not, as a rule, be the whole fight; who
watches whom, and from where, is what keeps a takedown a choice rather than the answer. Who cannot be taken down at all is
each guard's own switch (`Guard.can_be_taken_down`).

## 3. Contested takedowns (EXPERIMENTAL; written down only, nothing built)

Certain enemies, each marked so on their own, may notice Cyrus's takedown and resist it. A short quick time follows;
whoever wins strikes a free first blow, and the fight begins. How it would meet an ally's Readying is to be thought through
when it is built.

**Open, all of it:** which enemies can, and how one is marked; the quick time itself; accessibility; the blow's damage;
what it costs; reactions to it; how it meets being caught off guard.

Already in the game, for when it is built (not decisions): per-creature switches on a guard and on its creature
(`Guard.can_be_taken_down`, `CombatantDefinition`); the takedown (`StealthWatch.take_down`, `_can_take_down`,
`_takedown_lands`); quick times with their wind-up, played by whoever they are for over a network (`QuickTime.run`,
`Net.decided`); and an ambush's opening blow, one free blow landed before the first turn (Combat "An ambush's opening blow",
the encounter's "opener").

## 4. Alithia's read of a takedown (DESIGN DIRECTION; written down only, nothing built)

Alithia can judge how open an enemy is to a takedown by watching them, her familiar's scouting included. The risk is said
fairly plainly, with a surprise now and then.

Her lines, the designer's own, word for word:

- An ordinary target: "You can easily take this one out."
- Clearly resistant: "Don't even try it, cat thief."
- Unusual cases, contested takedowns among them: "I... am not sure. Be careful approaching this one."

**Open:** exactly what she has to see, and for how long, before she can say; and how it is shown.

Already in the game, for when it is built (not decisions): her familiar's eyes on a map (`FamiliarKeeper`, its sight
`_show_sight`); Study and the codex (`Combat.study`, `Campaign.codex_pages`); a line in a bubble over anybody
(`SpeechBubbles.say_over`, `say_line`).
