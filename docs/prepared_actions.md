# Prepared Actions · first slice and original proposal

## 24 December · two of these rules are standard play now

The designer asked for two rules of this proposal apart from the Wind Shot option. Both are built, for every game, whether Prepared
Wind Shot is on or off:

- **Reads the Form** (section 6). Her free reaction is apart from her ordinary one, is used first, and is still there after the
  ordinary one is spent. The same studied creature can draw both. It covers a readied move going off, judged by who stands where it
  lands, before the roll.
- **On-hit passives on every qualifying hit** (section 6a): ordinary reactions, opportunity attacks, readied moves and
  Erysichthon's last lunge, for both sides.

Three faults of the old Ready were found while testing this and are fixed. What a move does to its own user went to its target
(a readied Light Swing healed the enemy). A readied tethered spell left its condition on for good, with no tether. A readied spell
of the ground, or one that calls somebody up, spent its casting and left nothing. A readied move now does all that the same move
does on a turn, by the same functions (`Combat._sets_down`, `_done_to_its_user`, `_hold_reaction_on_tether`).

The suite `everyhit` plays all of it twice, with the option off and on. Renewal, more triggers, chains and the Intuition change are
not built. The sections below are the proposal as it was written on 18 December, with notes where the code now differs.

## 21 December · Kindling retired

The designer removed all three ranks. Earlier examples about counting spells no longer apply to either ordinary casts or prepared releases.

## 20 December · playable Wind Shot experiment

The designer authorised only the first playable slice described in the new handoff. The designer wants further tuning. Prepared Wind Shot starts off even though A and B now apply everywhere. Enable it under Equipped in the level 18 Enfina trial. The [trial guide](evergrove_trial.md) and [checkpoint](evergrove_checkpoint.md) give the current behaviour, evidence and limitations. The older approval status below is historical. Keep renewal, additional trigger builders, full chains, exploration preparation and later Intuition changes separate.

For the designer, against Preparation Spec v0.2 and its implementation brief (2026-12-17), revised to their answers of
2026-12-18, the addendum that came with them, and their answers to this proposal's five questions later that day. Compared
with the checkout at `158946c`. **Nothing here is built, and
nothing is to be until the designer approves it** ("Do not begin implementation yet"). Labels: **[Confirmed]** the spec's
baseline or the designer's answer; **[Trial]** an approved trial; **[Proposed]** my implementation choice, for them to accept
or change. No balance value, ability or wording of theirs changes. Spec references (PA-01, TR-03, T05...) are the spec's own.

## 0. What changed since the first version

- The target is a **fixed tile**, not a creature, and the trigger is something apart from where the move lands.
- The old Ready triggers are switched off for the player in slice 1, their code kept.
- **Reads the Form** also covers a prepared move going off (approved), with its own rules and tests (section 6).
- **Lapsing at the owner's next turn** is approved, for slice 1 only.
- Brought forward: the sacrifice question for a paid ordinary reaction, one initiative order for what a moment sets off, and
  the payment and execution audit (section 3).
- Intuition (stage 5): the original reading is kept apart from the refreshed forecast (section 13).
- **The designer's answers to the five questions** (2026-12-18, later), all mechanical decisions; new words stay theirs to
  review:
  - Reads the Form is judged by the creatures in the impact area as it goes off, before any roll to hit (section 6);
  - InstaHack and Gate Devour give back the casting paid at preparing (sections 3 and 7);
  - the player sizes the trigger area from one tile up to the move's whole area. Wind Shot's whole area is a cross of five
    tiles, not three by three as the earlier versions said (section 2);
  - her free reaction stands apart from her ordinary one (section 6);
  - on-hit passives act on every qualifying hit, reactions and opportunity attacks included, for both sides (section 6a).

## 1. The slice in one paragraph

Prometheus prepares **Wind Shot** on a tile he picks the way he aims it now, and marks a **trigger area** apart from it,
sized from one tile up to Wind Shot's own five-tile cross. He pays the main action and one World casting now, through the normal casting payment. From then on, the moment a creature of
the other side that his side can perceive stands in the trigger area, Wind Shot goes off by itself at the tile he picked, at
whoever stands there - perhaps nobody: its small blast and its chance to miss are intended. Going off costs his reaction and
nothing more, and if InstaHack or Gate Devour cuts it short then, his World casting comes back. While he cannot react, the tile is out of his reach or sight, or he is silenced, it waits, and it goes off
once all of that holds again with somebody still in the area. His own walking cancels it and Undo Move brings it back; he
can cancel it by hand; unused, it lapses as his next turn begins. In slice 1 the Ready picker offers only this kind.

## 2. The move, where it lands, what sets it off

- **Eligible in slice 1** [Proposed]: a main-action move aimed at the ground with an area round a tile (the Diamond shape),
  such as Wind Shot. Three kinds wait for stage 2, refused meanwhile with "not yet":
  - creature-targeted moves (a fixed creature, TR-03);
  - moves that go out from their user, a line or a cone (Sweep Strike, Battle Cry), which keep their direction relative to
    the user, and moves centred on the user (TR-03);
  - moves whose effects a readied move cannot carry out yet: zones, summons, movement, teleports, walls.

  None of Enfina's own moves is aimed at the ground without moving her, so her tests (section 15) lend her Wind Shot and a
  World casting.

  The technical obstacle: today a readied move lands through `_land_reaction`, which does a blow's damage and conditions and
  nothing else. Stage 2 routes execution through `use_skill`. Nothing in this slice needs that.
- **Where it lands** [Confirmed TR-03; the designer, 2026-12-18]: fixed tiles. The aim tile is chosen with the move's normal
  aiming, so it is in reach and, for a move that respects blocking, in clear sight as it is prepared. The move's own area lies
  round it. There is no search for a better place.
- **What sets it off** [Proposed; the designer: "the trigger subject or area is distinct from the impact location"]: "a
  creature of the other side, as his side perceives it, stands in the trigger area". This is an ongoing state (TR-01's
  occupancy, at least one).
  - The area is marked with a second click, anywhere he can see, and the player sizes it [Confirmed, 2026-12-18]: from the
    clicked tile alone up to the move's whole area round it. Wind Shot's whole area is a cross of five tiles (a Diamond of
    radius 1: the tile and the four beside it). The earlier versions said three by three, which was wrong.
  - The steps [Proposed]: a ring of the move's own shape at a time, so one tile or five for Wind Shot, and one, five or
    thirteen for a move of radius 2.
  - The impact tile and the trigger area are independent [Confirmed]. What lands is always the move's own area round the
    impact tile, whatever the trigger area's size or place. Marked round the impact tile at the whole size, the two are the
    same tiles, still two separate records.
  - The area stays where it is when he is moved (TR-03).
  - These do not count: allies; things on the board; images his side has seen through; anybody his side cannot perceive
    (hidden, invisible, unseen in the dark: TR-02). A blast that goes off still hits them as it would anybody.
- **Checked by itself as it goes off** (TR-01's inherent requirements):
  - the impact tile is in reach (`is_effectively_in_range`, the wind's reach included);
  - for a move that respects blocking, he has a clear line to it (`sees_tile`);
  - he can react (`_can_react`, but for its hidden test: MV-02);
  - he is not silenced, for a spell;
  - the move is still his and not devoured.
- **Stored** [Proposed]: in the existing `comb.readied`:
  - `skill`;
  - `trigger`, set to a new Combat constant `PREPARED_AREA`. It is outside `SkillDefinition.Trigger`, so no reactive skill
    can be given it in the inspector;
  - `aim` and `trigger_tiles`;
  - `paid_gate` (the casting gate) and `paid` (what was spent, for the badge and the sacrifice question).

## 3. What is paid when it is prepared, and what happens when it goes off

The spec separates the two (PA-01, PA-02). The table says, for each thing that happens around a cast, when it belongs, what
today's Ready does and what slice 1 does. Each happens once.

| What | Belongs | Today's Ready | Slice 1 [Proposed] |
|---|---|---|---|
| The main action | preparing | preparing | preparing |
| The gate: a spare casting first (Devotion), Cast Through, amplification, the Gate Voice, the "gate" and "spare" metrics | preparing | the gate alone (`spend_slot_for`): no spare casting, no Cast Through, no amplification, no Gate Voice | `_pay_for_cast`, as any cast, at preparing; the gate it was paid through kept and put back as `_casting_gate` when it goes off, so a dispel and an amplified spell see the right depth |
| Uses per rest, ammunition, an item | preparing | items cannot be readied; uses counted at readying since 25 December | preparing (Wind Shot has none; counted moves are tested in stage 2) |
| The reaction | going off | `use_up_a_reaction` | `_spend_the_reaction`, so Reads the Form is asked (section 6); once per execution |
| The casting itself: reactions to a cast (Counters Casters, InstaHack's Cancel Casting, Gate Devour), `comb.casting` | going off, before it lands | never: a readied spell is not seen being cast | `_react_to_casting` as it goes off, the one reaction pass a prepared move sets off in slice 1. Cut short there by InstaHack or Gate Devour [Confirmed, 2026-12-18]: the casting actually paid at preparing comes back, while the main action and the reaction stay spent and Gate Devour still devours the spell (section 7) |
| Kindling's count (`spells_cast`), the Mimic's `last_player_skill_used`, a bubble's "using" | going off | never | going off, once |
| Concealment: Seeming given away, invisibility ended, a hidden attacker revealed | going off (MV-02: preparing never breaks it) | the hidden never react at all | preparing keeps him hidden; going off follows the move's normal rules |
| To hit, damage, conditions | landing | at landing, with the attributes as they are then | the same: the attributes and modifiers of the moment (PA-02); nothing taken down at preparing but the gate paid |
| After-landing passives (Splash, Overload, Spellstrike, Vitality Devour, Burning Titanfall) | landing | never for a reaction | landing, on every qualifying hit: a prepared move's, an ordinary reaction's, an opportunity attack's, either side's [Confirmed, 2026-12-18; section 6a] |
| The metrics (`Combat.metric`) | both | "gate" at readying | "prepared" (with the gate) at preparing; "prepared_fired" and the blow's own at going off; never a second "action" for the cast |

## 4. When it is checked, and in what order

- **Checked** [Proposed] at three fixed points, alike on both machines:
  - after every step anybody takes (`_react_to_step`);
  - after every move is used (`_react_after`, run even when the move struck nobody);
  - as every turn begins, after its ticks.
- **One order: initiative** (part of stage 3, brought forward; the designer: "no automatic priority from function order").
  - At each point, a preparation whose trigger holds goes into the same pass as the ordinary reactions that moment sets off.
    That pass is `_react_all`, which already goes reactor by reactor by initiative with the existing tiebreaker.
  - Each entry is checked again just before it resolves (CH-02). One that no longer holds is skipped and kept.
  - So which goes first follows initiative, whoever's it is, never which function asks first.
  - One order by function remains until stage 3 joins everything in one chain: Leaves Reach is asked in
    `check_reactive_skills` before the step's other moments.
- **Not yet** (stage 3): nested chains, cooperative groups and their slots, and fallbacks. The only things a prepared move's
  own execution sets off in slice 1 are the casting reactions of section 3.
- **Goes off by itself** [Confirmed PA-02], with no question, unless it competes with an ordinary reaction for the same
  reaction (section 5).

## 5. Ordinary reactions beside a held preparation (PA-05, brought forward from stage 2)

- **With a reaction to spare**, an ordinary reaction uses it, and nothing is given up.
- **With none to spare**, the question for a paid ordinary reaction names what it would give up. The placeholder words are
  "Gives up the prepared Wind Shot - its World casting already spent".
  - Taking it cancels the preparation, with no refund, and spends the reaction.
  - Declining keeps the preparation.
- **A free ordinary reaction** (Reads the Form) never asks to give a preparation up (T22).
- **One reactor, one moment**: when a valid preparation and an ordinary reaction compete for the same reaction, the player
  chooses one. Declining both is not offered (PA-05).
- **Who is asked**: the question goes to whoever plays the character, on their machine (`ReactionPrompt._decider`,
  `Net.decided`), as reaction questions do now.
- **The AI**: an enemy's own readying keeps today's rules in slice 1.

## 6. Reads the Form (approved by the designer, 2026-12-18)

**The rule as approved**:
- It covers a prepared move going off as well as an ordinary reaction.
- Her first qualifying reaction against a creature she has studied costs her no reaction.
- A preparation still needs a reaction available when it is made; the passive gives no extra room for preparations.
- A free execution leaves her ordinary reaction, and the same studied creature may then set off a second reaction, which
  spends it. The other way round is as valid: a free ordinary reaction gives up no preparation.
- The usual trigger requirements stand, and one execution against several creatures uses the passive once at most.

**The designer's answers of later that day** [Confirmed]:
- *Who it is against* (the second version's question 1): the creatures within the actual impact area as it goes off, judged before any roll to
  hit. One she has studied there makes the whole execution free, once. A studied creature that only sets it off, from the
  trigger area, does not qualify it.
- *Her free reaction stands apart* (the second version's question 4): spending her ordinary reaction leaves her free one. Whenever a reaction
  would qualify, the free one is used first. Both can be used against the same studied creature. Every other restriction on
  reacting stands, and so does the room for preparations: the free one is never room.

**In the code** [Proposed]:
- `_fire_readied` spends through `_spend_the_reaction`, as `use_reactive_skill` does, in place of `use_up_a_reaction`.
- For a prepared move, `_spend_the_reaction` is given the creatures in the impact area as it goes off, before the roll to
  hit: free when she has studied any of them, once for the whole execution, whether or not the blow then lands.
- `_can_react` and `_can_react_as_they_leave` ask `reaction_used` first today, so her free reaction is lost with her
  ordinary one. Instead they let her through while her free one is unspent and the reaction would qualify: she has Reads
  the Form, and whoever it would land on is studied (`_reaction_target` is known before a reaction is offered). Every other
  test in them stays.
- Measured Eye studies with every blow that lands (`studies_on_hit`, in `do_damage`), a paid Riposte's included, so the next
  reaction against the same creature qualifies at once.
- Preparing needs `reaction_used` false and her reaction not already backing another preparation. Her unspent free reaction
  is never counted as room.
- A free execution leaves `reaction_used` false, so an ordinary reaction afterwards spends her reaction as usual, even against
  the same creature.

**"Once per round", looked into (nothing changed)**:
- `free_reaction_spent` is cleared with `reaction_used` and `reactions_spent` as each of her turns begins (`_advance_turn`).
  So the window runs from one of her turns to the next.
- Today that is once a round, because nobody in the party ever has a second turn in a round:
  - `turns_per_round` above 1 is set only by the tests' fixtures, the Ash Warden and the Bellkeeper, and can be raised by a
    boss's phase;
  - the Mimic's turn after one of the party's is moved there, not added.
- With a second turn in a round, she would have the free reaction back at each turn, and her ordinary one too: twice a round.

My recommendation is to leave it until somebody of the party can have more than one turn a round, and then decide both
together (per turn, as now, or per round). The time trial (B) keeps reactions and other turn processing per turn, which leans
towards per turn. The second version's question 4 is answered: with her reaction spent on somebody she has not studied, she still answers a
studied creature, free.

## 6a. On-hit passives on every qualifying hit (the designer, 2026-12-18)

**The rule** [Confirmed]: every applicable on-hit passive acts on every qualifying hit: a move on its user's own turn (as now),
an ordinary reaction, an opportunity attack, a prepared move. It holds for the party and the other side alike. A passive that
says it works only on its owner's turn keeps to that. Nothing acts twice for one hit, and nothing a passive does sets it off
again.

**What is there now** (looked into, 2026-12-18; built 2026-12-24, so this is how it was):
- The after-landing passives run in one place, `_after_landing`, called only from `_use_skill`'s loop over a move's targets.
  Reactions, opportunity attacks (Leaves Reach), readied moves and Erysichthon's last lunge land through `_land_reaction`,
  which never calls it.
- `_after_landing` holds: Burning Titanfall; the melee sweep of a zone (`_swept_along`, River Flow's); Titanfall's splash and
  Tremor's shove (`_splash`); Vitality Devour; Spreads It; Overload; Spellstrike; and, for a spell on an ally, Overheals
  Allies and Ally Spell Movement.
- Already on every hit, in `do_damage`: Measured Eye (`studies_on_hit`) and Rampage (`_after_felling`).

**In the code** [Proposed]:
- `_land_reaction` calls `_after_landing` for a blow that connected, once for each creature it landed on, as `_use_skill`
  does. That one call covers ordinary reactions, opportunity attacks, prepared and readied moves, and the last lunge's bites.
  The ally spells' passives follow on the same path.
- **Explicit restrictions kept**:
  - Rampage gives the action back only for a felling on its owner's own turn (`_after_felling`). A reaction's kill on
    somebody else's turn gives nothing.
  - Tremor notes whom it threw, for the step after, only on its owner's turn (`on_whoever_acts`). A reaction's Tremor shoves
    and steps nowhere.
  - Night Hunter slips away only after a felling begun from hiding on his own turn (`hidden_as_it_began`).
- **No double, no loop**:
  - `_after_landing` is called in one place on each path, never by both `_land_reaction` and its caller;
  - what a passive deals itself is never a hit that sets on-hit passives off. A splash, Overload's tick, Spellstrike's second
    strike and a shove's collision all land without `_after_landing`, as now;
  - Vitality Devour stays out of a move that devours health of its own (Chomp), so its bites are never drained twice;
  - a shove sets off no reaction (it is not a step). A preparation it pushes somebody into waits for the next checking point
    and goes off once, so a chain is bounded by the reactions there are;
  - `_after_landing` is not entered again for the same attacker while it runs.

**What it changes in play** (for the designer to watch; nothing decided here):
- Enfina's Riposte carries Tremor's shove, where she has it. (Corrected 2026-12-24: not Titanfall's splash. Titanfall is
  Greatsword Attack's rank at 64, so it comes with her opportunity attacks. Riposte has no ranks. Open for the designer.)
- Any other reaction, of either side, carries what its owner's passives do on a hit.
- Erysichthon: his Claw, when somebody walks out of its reach, now drains 10 of their most health as his Claw does on his own
  turn. (Corrected 2026-12-24: this said "nothing now", but Claw has been a reaction of his since 5 December.) His last lunge's
  bites are Chomps, which Vitality Devour leaves alone.

## 7. Cancelling, lapsing, revalidating

- **His own walk** [Confirmed PA-03; brought forward]: his own step cancels it, with no refund. Somebody else moving him (a
  shove, a pull, a teleport) only checks it again: it waits while the tile is out of his reach or sight.
- **Undo Move** [Confirmed MV-03; brought forward]:
  - `readied` is kept with the undo point (`CController._remember_turn_start`, `settle_undo_point`) and put back by
    `undo_move`. It is left out of `board_fingerprint`, so cancelling by walking never stands in the way.
  - The barriers already there still stand: anything `board_fingerprint` holds. That covers anybody hidden being found
    (`hidden` changing, newly discovered information), a reaction spent, health, conditions, what was seen through, a study.
    So a walk that found a hidden creature cannot be undone, and the preparation stays cancelled.
  - Discovering the other side's preparations is stage 5's barrier.
- **By hand** [Confirmed PA-03]: on his badge, by his player, on any turn of the party's, but not while a move resolves. It is
  sent as a fight move, "unready", from that player's machine. No refund.
- **Lapsing** [Trial, slice 1 only; the designer, 2026-12-18]: unused, it lapses as its owner's next turn begins, before that
  turn's checking point, so it cannot go off as his own turn opens. Nothing comes back. Renewal (stage 2) is unchanged, with its trial of renewing
  with a main action and no second payment.
- **Cut short as it goes off** [Confirmed, the designer, 2026-12-18]: InstaHack or Gate Devour cancelling it gives back the
  casting actually paid at preparing: the gate it was paid through (Cast Through's deeper one included), or the spare
  casting. [Proposed: any gate spent amplifying it too, as `_cast_cancelled` spends none of those now.] The main action and
  the reaction stay spent, and Gate Devour still devours the spell. The designer's reason: trading a Pandora casting for a
  Yaldabaoth one would be disproportionately powerful, and cutting a spell short and delaying it is valuable enough already.
- **No refund otherwise** [Confirmed]: cancelled by hand, by his own walk, lapsing, or going off and missing.
- **Lost for good**:
  - the move devoured or no longer his;
  - him felled or taken;
  - today's ways too: held fast for a climb, staggered, changing sides, breaking, swallowed.

  Poisoned and Corroded cancelling every preparation is the PA-03 trial, built in stage 2. In slice 1 they only stop
  reactions, so it waits.

## 8. On the screen (the existing HUD, little changed) [Proposed]

- **Preparing**: the Ready button opens `ReadyPicker` with the eligible moves.
  1. The impact tile is aimed as the move is aimed now.
  2. A second click marks the trigger area, its outline previewed in another pattern. Two new actions, each with a key and a
     pad button as every key has (`trigger_smaller`, `trigger_larger`), and - and + in the picker, size it from one tile to
     the move's whole area, the number of tiles said beside it.
  3. The picker's Prepare button shows the cost (the main action, the gate) and "a reaction when it goes off", and warns
     when it would go off at once.

  Escape leaves with nothing spent.
- **The old choices**: hidden for the player in slice 1 (section 11).
- **On the board**: the impact area and the trigger area are drawn apart (outline and pattern), in today's violet. The
  portrait's Ready badge says what is prepared and where, and why it waits when it does: "out of reach", "cannot react",
  "silenced". It has Cancel.
- **Cut short**: the log says the casting came back.
- **New words** (the size, the casting coming back, the badge's reasons, the giving-up question) are placeholders for the
  designer's review (`docs/wording_2026-12-10.md`).
- **Later**: the right-click way in (UX-01) is stage 4, and the chain timeline (CH-04) is stage 3.

## 9. Co-op and network [Proposed]

- The "ready" fight move carries the impact tile and the trigger area, and "unready" cancels. `Net.PROTOCOL` goes from 11 to
  12.
- **Deterministic**:
  - going off asks nobody, so both machines work it out alike from the fight's state at the same three points;
  - nothing is rolled outside `Combat.rng`;
  - the sacrifice question goes through `Net.decided`.
- **Ownership** is as now: whoever plays the character prepares, answers and cancels (`Coop.controller_of`).
- **A race**: cancelling by hand on another player's turn races that player's moves over a network. In slice 1 it is allowed
  on any party turn on one screen, and over a network only on turns played on the canceller's own machine. Stage 2 sends it
  through the host.

## 10. Brought forward from later stages

- **From stage 2**:
  - movement cancelling and Undo Move restoring;
  - the reaction backing a preparation (PA-01's room);
  - the sacrifice question for a paid ordinary reaction, with free ones exempt (PA-05, T22);
  - Reads the Form for a prepared move;
  - cancelling by hand.
- **From stage 3**, in part: one initiative order for what one moment sets off, each entry checked again before it resolves.
- **From stage 4**, in part: a trigger area apart from where the move lands; fixed impact tiles for a move aimed at the
  ground.
- **"Normal ability rules"** (PA-02): the moment of casting as it goes off - casting reactions, Kindling, Mimicry - and the
  after-landing passives.

## 11. The old Ready in slice 1

**Switched off for the player** [the designer, 2026-12-18: "Temporarily disable the Ready trigger choices that are absent from
the new brief"]: steps into reach, leaves reach, casts, the cone, and "X is hit".
- They are hidden behind one switch, with their code kept.
- The `triggers` suite turns the switch on for their sections, so they stay tested.
- Each is there to be reused in stage 4: entering or leaving an area, casting, being attacked.

**Kept as now**: the AI's own readying (`ai_readies`, its old triggers) and readying outside a fight (stage 5).

## 12. Against the current code

1. A readied move lands through `_land_reaction`. Slice 1 limits what can be prepared (section 2) and adds the casting moment
   and the after-landing passives for a prepared move alone.
2. The old triggers ask before going off. They are off for the player.
3. The hidden never react (`_can_react` asks `is_hidden`). The new kind skips that test (MV-02).
4. Silence: the old path spends the readied move and says it comes to nothing. The new kind waits (PA-02).
5. Items and Gate Nades cannot be readied (`ready_refusal` wants the move in `skill_list`): stage 2.
6. One readied move at a time: stage 2 (PA-01's several).
7. A cast cancelled spends no gate (the designer, 2026-11-12), but a prepared spell's gate was paid when it was prepared. It
   comes back when InstaHack or Gate Devour cuts it short (the designer, 2026-12-18), the main action and reaction staying
   spent.
8. `_land_reaction` never runs the after-landing passives: section 6a.
9. `_can_react` asks `reaction_used` first, so Reads the Form's free reaction is lost with the ordinary one: section 6.

## 13. Intuition, a prediction only (stage 5, not slice 1) [Proposed, revised]

- **The original reading** is kept as it was read, in `comb.intent`, and is never refreshed. Thwarted and Foreseen Blow are
  judged against it:
  - *Thwarted*: when the enemy's turn comes, the read move cannot be made as read, by the test `_ai_follow_intent` uses
    today, without acting on it.
  - *Foreseen Blow*: when the move it chooses freely is the one read, with the read target among those it lands on.
- **A forecast**, kept apart (`comb.forecast`), is worked out again after each of the party's moves, for display only.
- **The AI follows neither** (the designer: forecasting "must never constrain AI choices"). `_ai_follow_intent`,
  `comb.reading` and `_ai_keep_to_the_reading` go.
- **No change to the rolls** (the designer: forecasting must never "change gameplay randomness"):
  - the forecast is worked out with `rng`'s state saved and put back, so a fight rolls the same whether anybody reads intent
    or not;
  - it is never sent over the network: each machine works out its own for its own display.
- **Suites changed on purpose**, with the reason written in them: `enemies`, `erysichthon`, `paths`, `aimind`.

## 14. Risks

- Something going off in the middle of somebody else's walk or turn must not end their turn or leave the board locked.
  `_fire_readied` already does this for the old triggers. There are tests on an enemy's walk.
- Checking at every step costs a range test and a line per preparation: cheap for one or two, growing in stage 2.
- The casting reactions are a reaction to a reaction: a first, narrow nesting, kept to `_react_to_casting` until stage 3.
- The race of cancelling by hand over a network (section 9).

## 15. Acceptance tests

New sections of `triggers`, plus `undo`, `net`, `rolls`, `enfina`, `erysichthon`, `tremor` and `paths`. Prometheus at the
party's level unless said.

**Preparing**
1. **Preparing.** Wind Shot is prepared at tile T, with its trigger area A elsewhere.
   - Spent: the main action and one World casting through `_pay_for_cast` (a spare casting first when he has one; Cast
     Through honoured).
   - Not spent: his reaction.
   - Metrics: one "prepared" with its gate, and no cast. Kindling unchanged. Nothing goes off.
2. **The trigger area's size.** Marked at one tile and grown, it goes from that tile to Wind Shot's five-tile cross round it
   and no further.
   - Whatever its size, what lands at T is the five-tile cross round T.
   - Marked round T at the whole size, it is the same tiles, kept as a record of its own. Marked elsewhere, the impact and
     the trigger stay where each was put.
   - The fight move carries exactly the tiles marked.
3. **Refused**: Run (secondary only, T01); Riposte (reaction only); a move with movement or a summon ("not yet"); no World
   casting left; his reaction already spent; T out of reach or out of sight as it is aimed.

**Going off, and waiting**
4. **Goes off on a step.** The Ranger walks into A, and it goes off on that step at T, its blast round T.
   - Whoever stands there is rolled for as usual. With nobody there, it lands on empty ground and the reaction is still spent.
   - The reaction is spent once, with no second casting. Kindling counts one.
   - The other side's casting reactions have their one chance.
5. **Who counts.** Enfina walks through A: nothing. An invisible enemy walks into A: nothing. Revealed there, it goes off at
   the next checking point.
6. **Moved in by force.** Enfina shoves the Barbarian into A. It goes off after the shove and any collision (MV-01).
7. **Waiting while he cannot react.**
   - He is Dazed with the Barbarian standing in A: nothing. Dazed lifted with him still there: it goes off at the next
     checking point.
   - The Ranger crosses A while he is Dazed and leaves: nothing, then or later (T05's missed moment).
8. **Waiting while it cannot reach.** A Wall of Stone between him and T: it waits. The wall broken with somebody in A: it goes
   off (T05). Silenced: it waits. The silence gone: it goes off.
9. **Already true.** The Barbarian is in A as it is prepared. The picker warns, and confirmed, it goes off at once (TR-01).
10. **Concealment.**
    - Invisible, he prepares and stays invisible (MV-02). Going off ends it, as any attack does.
    - Hidden, he can still prepare and it can still go off. He is revealed as any attacker from hiding is.
11. **Moved by somebody else.** Shoved so far that T is out of reach: it waits and is not cancelled. A stays where it was
    (TR-03).

**Cancelling, lapsing, cutting short**
12. **Walking and Undo.** He steps: cancelled, with no refund. Undo Move brings it back with the casting not spent again, and
    the badge back. Shoved instead: not cancelled (T02's half).
13. **The undo barrier.** His walk reveals a hidden enemy. Undo Move is refused, as today, and the preparation stays
    cancelled.
14. **By hand.** His player cancels it on Enfina's turn: gone, with no refund. Refused while a move resolves.
15. **Lapsing.** Unused, it is gone as his next turn begins, before anything in that turn could set it off. Nothing comes back.
16. **A miss.** It goes off and misses whoever stands at T, or lands on nobody: the reaction and the World casting stay spent.
17. **Cut short by InstaHack.** As it goes off, the other side's InstaHack cancels it. The very casting he paid comes back (a
    spare casting, if that is what he paid with). His main action and his reaction stay spent, and nothing lands.
18. **Cut short by Gate Devour.** The same, by Gate Devour: the casting comes back, and Wind Shot is devoured all the same
    (`devoured_spells`).
19. **Paid deeper.** Prepared through a deeper gate by Cast Through, then cut short: that deeper casting comes back, not a
    World one.
20. **Lost.** Him felled or taken with it prepared: it is gone, and nothing comes back.

**Order, and ordinary reactions**
21. **Initiative.** One step of the Ranger's sets off his preparation and an ordinary reaction of Enfina's.
    - They resolve by initiative. Swapping the two initiatives swaps the order.
    - If the first fells the Ranger and nobody else is in A, the second is skipped and kept.
22. **Giving up, taken** (PA-05). Enfina holds a prepared Wind Shot, lent for the test, with her one reaction behind it. The
    Barbarian, not studied, sets off Riposte.
    - The question names the prepared Wind Shot.
    - Taken: the preparation is cancelled with no refund, and the reaction is spent.
23. **Giving up, declined.** The same, declined: no Riposte, the preparation held, and it can still go off.
24. **A reaction to spare.** A creature with two reactions a round holds one preparation. An ordinary reaction spends the
    other without asking.
25. **The same moment, the same reactor.** A valid preparation and an ordinary reaction meet her one reaction. She chooses
    one; "neither" is not offered.

**Reads the Form**
26. **Prepared first.** Enfina (Reads the Form) holds the lent Wind Shot. The Barbarian, whom she has studied, steps into A
    and the blow lands on him.
    - Free: `free_reaction_spent` set, `reaction_used` still false.
    - Then he attacks her and she Ripostes him: that spends her reaction.
    - Two reactions against the same studied creature.
27. **Ordinary first.** The Barbarian, studied, attacks her.
    - Riposte is free and asks nothing about the preparation.
    - Then he steps into A, and the preparation goes off, spending her reaction.
28. **Judged by the impact area, before the roll.** The Barbarian, studied, steps into A while somebody she has not studied
    stands at T: it goes off, and it is not free. The other way round, somebody not studied sets it off while the studied
    Barbarian stands at T: free, even when the blow then misses him.
29. **Two studied in one blow.** Free once. The next qualifying reaction that round spends her ordinary reaction.
30. **Not studied.** Her prepared blow at somebody she has not studied spends her reaction.
31. **No extra room.** With her reaction spent and the free one not, preparing is refused.
32. **Measured Eye, then the free one.** The Barbarian, not studied, attacks her. She Ripostes, paying her reaction, and
    Measured Eye studies him with the blow. He attacks her again, and she Ripostes free (Reads the Form) with her reaction
    already spent: two reactions against the same creature, the second free.
33. **The free one first.** With both her reactions left against somebody studied, the free one is used and her ordinary
    reaction kept.
34. **Other restrictions stand.** Dazed, or caught off guard, she has no reaction at all, the free one included.

**On-hit passives (section 6a)**
35. **Vitality Devour.** Erysichthon's Claw on his own turn drains as now. A damaging reaction lent to him, with no Devour of
    its own, drains the same, once a hit. Chomp, which devours of its own, adds no second drain however it lands, his last
    lunge's bites included.
36. **Rampage, on its owner's turn only.** Enfina (the Vanguard's Rampage) fells the Barbarian with a Riposte on his turn: no
    action back and no movement. Felling him on her own turn gives the action back, as now.
37. **Displacement on a reaction.** Enfina with Tremor Ripostes the Barbarian: he is shoved a tile, and she takes no step
    after. Her Titanfall splash catches whoever stands beside him. Struck on River Flow's sweeping ground, he is swept along.
38. **A shove into a trigger area.** Her Riposte's Tremor shoves the Barbarian into Prometheus's trigger area: the
    preparation goes off at the next checking point, once.
39. **Opportunity attacks, and the other side.** An enemy's Leaves Reach blow carries its own on-hit passive (lent for the
    test), and a prepared move's hit carries its owner's.
40. **No double, no loop.** A prepared Wind Shot that catches two runs each one's after-landing once. Spellstrike's second
    strike and Overload's tick set nothing off again.

**Two machines**
41. **Over a network.** The joiner prepares, it goes off on both machines on the same step, and the joiner cancels another
    by hand. `fight_state()` agrees turn by turn (`net`), and one seed played twice agrees (`rolls`).
42. **One screen.** The giving-up question goes to whoever plays Enfina (`ReactionPrompt._decider`).
43. **The old choices.** The picker offers only the new kind, and the `triggers` suite's old sections pass with the switch on.

**Intuition (stage 5, for later)**
44. **No commitment.** A read enemy takes a better move than the one read, so the reading changes nothing it chooses (T17).
45. **Against the original reading.** Thwarted is judged on the original reading after the forecast has changed, and so is
    Foreseen Blow when the chosen move matches it.
46. **The rolls.** One seed played with and without a forecast worked out each move ends with the same `fight_state()` and
    the same `rng` state.

## 16. Suites to run

The above, and `reaction`, `outside`, `heights`, `enchant`, `hudlook`, `aimind`, `ambush`, `invisibility`, `castcost`, `gate`,
`restuses`, `coop`, `pad`, `sanity`, `declared`, `enemies`, `enfina`, `erysichthon`, `shove`, `light`, `passive`, `tremor`,
`paths`, `glutton`, `dispel`. Then a full run before anything is committed.

## 17. Questions for the designer

The five of the second version are answered (the designer, 2026-12-18): sections 2, 3, 6, 6a and 7. What the answers leave
open:

1. **Rampage and a prepared move on its owner's own turn.** A preparation can go off during its owner's turn: somebody they
   shove into its trigger area. A kill by it then gives Rampage's action back, as the own-turn rule reads. Right? [Yes, as it
   reads.]
2. **Amplifying gates** when a casting is cut short: given back with the casting, as `_cast_cancelled` gives them back now?
   [Yes: they are part of the casting actually spent.]

## 18. Fitting with the other work

- **Caught off guard**: it stops reactions until the creature's first turn (`prevents_reactions`, which the new kind asks
  too). So a creature caught off guard can neither set a preparation off nor carry one out before then, and has no main
  action to prepare with on that turn.
- **Time and durations** (`docs/time_and_durations.md`): a preparation lasts by events, and in slice 1 lapses at its owner's
  next turn. Nothing of it is turned into seconds. Preparing outside a fight (PA-04) is stage 5.
