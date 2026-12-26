# Who wrote the game's words

**21 December 2026 · Wildfire.** The designer supplied the live description and corrected the spelling of “explosion”. The damage, contest, tether, Burn removal and Gate Nade settings are also the designer’s. No earlier wording file was edited.

The record of who wrote every word a player reads, whether the designer has approved it, and whether it is in the game (the
designer's request of 2026-12-18). It changes nothing: the words stay as they are, in the game and in the wording documents, which
keep the designer's answers as they gave them. What looks wrong is flagged here, beside the words, for the designer to decide.

## How it is kept (the designer, 2026-12-18)

- **Four kinds of authorship.**
  1. **The designer's**: their exact original wording, kept as they wrote it, punctuation included.
  2. **AI-written, designer-approved**: Claude's or Codex's text, approved by the designer as text (an "As is" on its Yours line).
  3. **AI-written, pending review**: everything else Claude or Codex wrote, including what is already in the game as a placeholder.
  4. **Unknown authorship**: whatever cannot be told.
- **A prompt is not proof of authorship.** A message the designer sends may have been composed with ChatGPT, so its wording is not
  theirs unless they say so.
- **A decision is not approval of its words.** Approving a design decision does not approve the text that comes with it.
- **Three things, kept apart.** Who wrote it, whether it is approved and whether it is in the game.
- **No silent rewrites.** The designer's words are never reworded without their yes, not even for a typo. Grammar,
  inconsistencies and what has gone out of date are flagged here.
- **Where new words go.** Each new line goes into the newest wording document (`wording_2026-12-10.md`) as it is written, ending
  "Yours:", even once built, and into the handoff of the round that wrote it.

## Where the words are

| Document | What it holds | Whose |
|---|---|---|
| [wording_2026-12-04.md](wording_2026-12-04.md) | Lines of 2026-12-04 to 12-06, with the designer's answers on each Yours line | The lines Claude's; the answers the designer's (section 2) |
| [wording_everything_2026-12-05.md](wording_everything_2026-12-05.md) | Descriptions of moves, items, gear, passives, conditions, paths, creatures, fights, clues, hacks, the card game | A to K Claude's (1480); N unsure (127); O recorded as the designer's (68, section 3) |
| [wording_interface_2026-12-05.md](wording_interface_2026-12-05.md) | The interface, from the HUD to the menus | M Claude's (943); 28 unsure |
| [wording_2026-12-10.md](wording_2026-12-10.md) | Everything since 2026-12-10, a section a round | Claude's but 13 to 17 (Codex's, section 5) and 24.1 (the designer's) |
| [wording_the_rest_2026-12-18.md](wording_the_rest_2026-12-18.md) | Everything else the player reads: the conversations, the words placed on maps and pictures, what the code writes (the log, refusals, prompts, tooltips, notes), and what no other document lists | 2795 rows: 2122 Claude's, 158 Codex's, 256 unsure, 233 recorded as the designer's, 22 the designer's or approved by them, 4 not committed |
| [wording_conditions_2026-12-25.md](wording_conditions_2026-12-25.md) | Every condition's definition with the rule beside it, their names, the words that fly up and the lines they share, and Overcharge | 26 definitions the designer's (25 December, below). The rest Claude's, pending review |

## 1. The designer's own words, confirmed by them (2026-12-18)

Their exact words, never to be reworded. Approved, as their own.

| Words, verbatim | For | In the game | Recorded in |
|---|---|---|---|
| `The area where an attack is possible by an enemy. This does not include consumables.` | The danger view's legend, its first line | Yes, word for word (`combat_ui.DANGER_SAID`; the `danger` suite checks it) | wording_2026-12-10.md 24.1 |
| `The party manages to spend some time together and rest.` | A short rest | Not yet: proposed | time_and_durations.md section 3 |
| `The party makes it to yet another day` | A long rest (no full stop, as written) | Not yet: proposed | time_and_durations.md section 3 |
| `How long a skill persists if its tether remains unharmed. 1 round = 6 seconds` | The glossary's Duration, a term still to be added | Not yet: proposed (the glossary has no Duration now) | time_and_durations.md section 4 |
| `You can easily take this one out.` | Alithia's read of a takedown: an ordinary target | Not yet: nothing of her read is built | stealth_design.md |
| `Don't even try it, cat thief.` | The same: a clearly resistant target | Not yet | stealth_design.md |
| `I... am not sure. Be careful approaching this one.` | The same: an uncertain target | Not yet | stealth_design.md |

## 2. Their answers in the wording documents

Typed into the documents by the designer: none of them is in any message sent to Claude, so they are theirs. There are 59 answers
in their own words in wording_2026-12-04.md and 5 in wording_interface_2026-12-05.md. Their 98 "As is" answers approved Claude's
text as it then stood (kind 2). All of them stay in those documents as the designer wrote them.

**What became of their own wording**, 64 pieces in all:
- **44 are in the game word for word.** The game fills in names and numbers where they wrote one, as in 4.4.
- **1 is built from their wording, with more of Claude's for cases it did not cover** (4.7, a zone's line: `Starting a turn in it,
  <anybody / the other side>: take <n> <element> damage before Defense, and get inflicted with <conditions it leaves>`). The game
  adds ` or stepping onto it`, `At each step onto it`, ` not flying` and ` - unless their <attribute> wins the contest` where they
  apply (`Combat.zone_lines`).
- **2 have "Enfina" made whoever does it** (2.2, 16.2; section 2.2).
- **1 was replaced by another line of theirs** (9.3; section 2.2).
- **16 were changed when they were put in** (2.1). These are the silent rewrites the rule now forbids. Flagged here, not changed
  back.

### 2.1 Changed when they were put in

| # | Where | As they wrote it | As the game has it |
|---|---|---|---|
| 4.15 | A zone's lines (`Combat.zone_lines`) | `... are pushed to the edge of the zone` | `... is pushed to the edge of the zone` |
| 9.1 | Wall of Stone (`data/objects/wall_of_stone.tres`) | `Each tile has <hp> hit points and <n> physical requirement ...` | `Each tile has 400 hit points and 48 Physical requirement ...` (the numbers written in; "physical" capitalised) |
| 12.1 | Glossary: Accuracy | `percet` | `percent` |
| 12.2 | Glossary: Actions | `..., loses them, ...` | `..., they lose them, ...` |
| 12.3 | Glossary: Area | `casted on` | `cast on` |
| 12.4 | Glossary: Attributes | `Mindfullness` (twice); `gain insight in`; `being present`; `such us` | `Mindfulness`; `gain insight into`; `be present`; `such as` |
| 12.5 | Glossary: Contest | `Some moves instead of using accuracy, they work only ...`; `Soul Stats` (twice), `Soul Stat`; `grab`; `physical` | `Some moves, instead of using accuracy, work only ...`; `Soul stats`, `Soul stat`; `Grab`; `Physical` |
| 12.8 | Glossary: Element | `There difference`; `but manner it is used` | `The difference`; `but in the manner it is used` |
| 12.9 | Glossary: Graze | `succeeds a contest but still take half` | `succeeds in a contest but still takes half` |
| 12.13 | Glossary: Melee | `unnaffected` | `unaffected` |
| 12.14 | Glossary: Output Efficiency | `deals 100 damage to instead deal 130` | `deals 100 damage instead deal 130` |
| 12.15 | Glossary: Reaction | `a trigger which when is satisfied`; `A creature only can use`; `Bosses tend to have three actions.` | `a trigger: when it is satisfied`; `A creature can only use`; `Bosses tend to have three reactions.` (**a word of meaning changed**) |
| 12.17 | Glossary: Rests | `It only recovers some Character Resources and hp back.` | `They only recover some Character Resources and hp.` |
| 12.18 | Glossary: Spell | `casted` | `cast` |
| 16.1 | Burn Through (`data/passives/burn_through.tres`) | `Nothing can stand on her way.` | `Nothing can stand in her way.` |
| 17.1 | Soaked (`data/conditions/soaked.tres`) | `Frozen and Glaciated holds double` | `Frozen and Glaciated hold double` (wording_2026-12-10.md 1.7 calls the line "Yours already") |

The 12.x lines are in `data/glossary/glossary_book.tres`.

### 2.2 Their words, used otherwise

- **"Enfina" made whoever does it.** In 2.2 (`<Enemy> is too strong to be pushed aside, <Enfina>'s charge ends here.`) and 16.2
  (`<Enfina> will not be stopped by it.`), the game fills in whoever does it. While only Enfina has those moves, they read as
  written.
- **A wall's refusal (9.3).** It uses their 16.7 line, `Only a blow powerful enough can damage this.`, not 9.3's `Only a strong
  enough blow can damage this object.` (2026-12-10: the two answers name the same message, and the later one was used).
- **The Cracked Wall's page.** It reads `A cracked wall. Only a blow powerful enough can damage this.`: their 9.2 and 16.7 answers,
  joined.
- **Instructions, not wording.** Answers that told Claude what to do are not counted as wording: 1.3's note, 2.3 "Same as is
  2.2", 8.1 "I don't really care about the inspector", 9.3's "just take it out".

### 2.3 Approved as is, then changed by Claude

Each of these is pending review again, as changed.
- **17.3, 17.7, 17.8 and 17.10.** "Lightning" became "Plasma" on 2026-12-10, when lightning became plasma's and Damage.Type 9 became
  Pressure: `The plasma runs through the water.`, `Plasma on anybody in it runs through all of it`, `Plasma through the water: <n>
  more in it take <50>%`.
- **16.5, Gate Devour.** `... below its own Physical ...` became `... below its own Self ...`, following the designer's answer to
  16.5 (his main stat is Self).
- **12.46, Foresight.** The approved lines are as they were. What was added since is in wording_2026-12-10.md 8.12, pending:
  `- and it would swallow <Cyrus> whole`, and a turn of several blows.
- **16.4, Erysichthon.** The approval quoted `what you carry`, as his codex has it. His glossary page says `the things you carry`.
  Both have been so since 2026-11-28.

The other approved lines are in the game word for word, or differ only in a number or name the game fills in.

## 3. Authorship unknown

**Words that came in the designer's messages.** A prompt may have been composed with ChatGPT, so these are unknown until the designer
says which are theirs. They are in the game word for word, from the messages still on this computer (September, and December from
the 3rd):

| Words | Sent | Where in the game |
|---|---|---|
| `Not this time` | 2026-09-09 | `data/characters/alithia.tres` |
| The title screen's four stage descriptions: `An introduction to the world and a tutorial stage.`, `Narrative and gameplay team dynamics with an intermediate stage.`, `Narrative snippet of mid to end game.`, `A difficult stage.` | 2026-09-11 | `ui/main_menu.gd` (wording_interface_2026-12-05.md: "read like yours") |
| `Messengers of Truth` | 2026-09-11 | The title (`ui/main_menu.gd`, `multiplayer/Net.gd`) |
| `joined the party` | 2026-09-11 | `exploration/ExplorationScene.gd`, `multiplayer/Net.gd` |
| The Gates page's eight sentences, from `The following shows the level of each gate.` to `There will be more gates on later versions of the game.` | 2026-09-12 | `data/glossary/glossary_book.tres` |
| The gates' names: `Gates of World`, `Gates of Hermes`, `Gates of Yaldabaoth` | 2026-09-20 | `combat/Stats.gd` and the places that name them |

Three more are only quoted in code comments, never shown to a player: `The item it drops depends on the stage`, `aimed at [body
part]`, and `Allow creatures to remain in advantageous positions.`

**The Duration line for a move with no tether.** `How long a skill's effects persist.` is not in the game; it is proposed. It came
in the brief of 2026-12-17, which marked the tethered line as the designer's and not this one. The ledger had called both theirs,
corrected on 2026-12-18.

**Recorded as the designer's before this rule.** These come from messages no longer on this computer (October and November):
wording_everything_2026-12-05.md section O, 68 lines.
- The speech bubbles' lines of 2026-11-13, for all four.
- Enfina's lines for Studies, Trailblaze, Share the Fire and Step In.
- The sheet-changed lines.
- Alithia's lines when she changes the future.
- Minor Forcefield's description.

Two more were recorded as the designer's in the same way:
- the story's conversations (the church after the reveal, the sewer, Cyrus's introduction), which the earlier documents called
  hand-made by the designer: 166 lines, wording_the_rest_2026-12-18.md R1;
- the music and sound credits on the Credits page (`ui/credits_notices.gd`, `TRACKS` and `SOUNDS`), recorded as the designer's
  own, from the game's page (2026-12-07).

They are unknown until the designer says. CLAUDE.md and the docs that call them "the designer's own" were written before this rule.

**There by 2026-09-27.** 256 rows of wording_the_rest_2026-12-18.md are marked "can't tell": they were in the game by then, when its
content was mostly the designer's.

**Unsure from the start.** wording_everything_2026-12-05.md section N (127 lines) and the last section of
wording_interface_2026-12-05.md (28 lines), as those sections say.

## 4. Claude's words, pending review

Everything listed as Claude's in the wording documents, but for what the designer approved "As is" (less section 2.3). That covers
what is already in the game as a placeholder:
- wording_everything_2026-12-05.md A to K;
- wording_interface_2026-12-05.md M;
- wording_2026-12-04.md's lines with no answer;
- wording_2026-12-10.md sections 1 to 12 and 18 to 25, but for 24.1 (the designer's). The newest are 24.2 (the danger legend's
  `Deeper red: more of them`) and 25.1 (Feast's line in the danger legend, `Red over everything: <Erysichthon>'s <Feast> reaches
  everyone, wherever they stand`);
- wording_the_rest_2026-12-18.md's 2122 rows marked "mine": the log, refusals and rules lines the code writes, the test stages'
  conversations and signs, the card game's screens and the rest.

## 5. Codex's words, pending review

- **wording_2026-12-10.md section 13.** Built by Codex and integrated by Claude in `0d846b6` (2026-12-12). The designer's "Do all",
  "I want to try all of these" and "I like these do them as well" of that day approved the work, not its words.
- **Sections 14 and 15.** Codex's, in `718a269` (2026-12-13).
- **Section 16.** The Truth Studio editor, in `d198e06`; editor only.
- **Section 17.** The artist-protection tools, in `18daac9`; tools only.
- **What those commits brought that no document listed.** `718a269` also wrote words into the interface, the log, the map and the
  card game. They are in wording_the_rest_2026-12-18.md: 158 rows marked "Codex's", 5 of them not committed and 100 in R10. Among them are
  `Reading size`, the reading-size example (`Alithia ◆◇ Devotion` / `Heal and Dread Visage share these castings.` / `A spell can
  be prepared even when its Gate has been spent.`), `Skipped`, `World paused`, `Menu open · world running`, the save list's `Write
  over this save?` and the fight record's headings.
- **In the working copy now, not committed (Codex's ui work).** Five strings, in the same listing as "Codex's, not committed":
  - `Inspect with <inspect>. Back returns to the same selection.` and `Preview reading size · <inspect>` (the Comfort dials);
  - `· <inspect> for all` (spell preparation);
  - `Rest · <inspect> for recovery` (the rest panel);
  - `· <inspect> to compare` (the path picker).

  The target picker's lines that Codex's uncommitted work touches (`<…> - which one?`, `Escape: back to aiming`, `Escape: leave it
  there`) are Claude's, of 2026-12-06 and 2026-12-11, and already recorded.
- **Not committed, and not Claude's or Codex's as far as can be told.** `exploration/TeachingPoint.gd`, a new file nobody has
  committed: `Read more`, `Read more · `, `Dismiss`, `Esc`.

## 6. ChatGPT

- **The narrative context.** `docs/chatgpt_narrative_context.md` is written for ChatGPT to read, by Claude, from the game's own text
  and the designer's words. It adds nothing to the game.
- **The December briefs.** These may have been composed with ChatGPT. None of their words is in the game, except:
  - the danger line, which the designer has since confirmed as theirs;
  - a sentence quoted in a code comment.

## 7. What could not be checked

- **October and November.** The designer's messages of those months are no longer on this computer: the transcripts here start on
  2026-12-03, with September's in the old folder. Anything recorded as the designer's from those months rests on what was written
  down then (section 3).
- **The answers typed into the documents.** They are taken as the designer's. If any was composed with ChatGPT, the designer says
  so.
- **The designer's own edits inside Claude's commits.** Git cannot tell them apart: nearly every commit has Claude as co-author,
  and the designer's edits went into the same commits. "Mine" in the listings means the words came after 2026-09-27 in a commit
  of Claude's; any of them that is the designer's, they say so.
- **Strings found by reading the files.** wording_the_rest_2026-12-18.md was gathered by a script reading the code, the scenes and
  the data. A string never shown may have slipped in, and one built in an unusual way may be missing.

## 8. For the designer to decide (nothing has been changed)

1. **Glossary: Reaction.** `Bosses tend to have three actions.` became `three reactions.` Which do you mean?
2. **The rest of section 2.1.** Keep each correction, or have your own words back? Line by line, or all at once.
3. **The Gates page.** Two sentences there read oddly: `The skill's description mention what they cost.` and `There will be more
   gates on later versions of the game.` Are they yours (section 3)? Keep them?
4. **The danger key's hint.** `(hold): see where enemies could strike` (Claude's, `combat_ui.keys_hint`) says less than your
   danger line.
5. **The wall's refusal (9.3).** Your 16.7 line, as now, or your 9.3 line?
6. **Erysichthon.** `what you carry` (his codex) or `the things you carry` (his glossary page)?
7. **Duration for a move with no tether.** `How long a skill's effects persist.`, or your own words?
8. **Section 3's lines.** Which are yours: the September lines, section O, the story's conversations and the credits?
9. **wording_the_rest_2026-12-18.md.** Its 256 "can't tell" rows: which are yours?

## 19 December 2026 addition

Enfina’s trial is opt-in. Section 26 in `docs/wording_2026-12-10.md` tracks proposed names and action labels from the brief separately from Codex’s descriptions, buttons, forecasts, reasons, invitations and log lines. The mechanics are the designer’s trial decisions. Authorship of the brief’s proposed wording is unconfirmed. All trial wording awaits review.

Section 27 records the Inventory selection hint. The designer chose how Back behaves. The displayed wording is Codex’s and awaits review.

Section 28 records the new technique and reaction interface copy by Codex. The designer proposed integrating techniques into the skills panel and chose the interaction rules, implicit trade-offs and coverage of all reaction skills. The alternatives, previews and playtest plan were developed in discussion. Diagram colours and placeholder labels are provisional. The artist’s direction is still open.

Section 29 records Codex’s revised preview labels. The designer identified the vertical text and requested the existing interface conventions. The shared hit preview supplies the established damage and reaction messages.

## 20 December · Evergrove

Designer’s approved wording from the implementation brief, used verbatim in B. Historical sources are left intact. The approved Calm correction is “confusion” and the approved Mesmerise contest is “Intellect”. On adoption, the live resources took the reviewed spell descriptions. Git retains the previous versions. Section 31 records the proposed character sheet explanation. Section 30 of [wording](wording_2026-12-10.md) records the separate Codex proposals including Shrink, targeting and result formatting. The existing controls and damage vocabulary are reused.

|Where|Designer’s approved text|
|---|---|
|Damage Transfer, spell and condition, shared_burden|The caster shares the burden of a chosen ally, transferring half of any damage to their HP and tether they take onto her. This damage does not fray the caster's tether.|
|Calm, spell|The caster comforts the targets, cleansing fear and confusion from them.|
|Calmed, condition|No fear or confusion can take place in their mind.|
|Arcane Eye, spell and familiar form|An immaterial and invisible sensor appears, which can be moved and perceived through. No physical detection works on it, but it's still magical.|
|Sleep, spell|Bring out the fatigue of several creatures in an area. Contesting their Mindfulness, make them stunned as they fall asleep while standing. When one of them receives damage, that one wakes up.|
|Mesmerise, spell|Distract enemies in an area, making them stunned if their Intellect fails the contest. When one of them receives damage, that one wakes up.|
|Short Rest, results|The party manages to spend some time together and rest.|
|Long Rest, results|The party makes it to yet another day|
|Duration, inspection|How long a skill persists if its tether remains unharmed. 1 round = 6 seconds|
|Danger view, existing legend|The area where an attack is possible by an enemy. This does not include consumables.|

## 25 December · Conditions

The designer wrote 26 conditions' definitions in chat on 25 December, each by its number in [the document](wording_conditions_2026-12-25.md): 1 to 24, 28 and 29. They are the designer's own, approved, and in the game since the same day, word for word (`data/conditions/`, held by the suite `cond`). They replace Claude's, which the document keeps beside them. Among those replaced are lines 1.1 to 1.6, 1.8 and 33.1 of [the wording round](wording_2026-12-10.md).

- **The brackets in Compelled** ("[insert caster's option for next turn]") are filled by the game with the order given. The four orders' names, `Come to me`, `Go away`, `Fall prone` and `Do nothing`, are Claude's, pending review.
- **Saved for later by the designer:** Overcharge ("I might change it"), and 25 to 27, Disarmed, Forgotten and Off Guard. These stay Claude's, pending review, as are 30 to 67.
- **Flagged then, and corrected at their word the day after** (below): "Shakened" (7), "distiniguish" (15), no full stop (16), "Erysichton" (22), "supresses" and "to be casted" (24).
- **Where the words and the rule said different things** (1, 3, 7, 11, 18, 29), and "speed" beside the game's "movement": answered the day after (below).

## 26 December · Speed, and their texts corrected

The designer answered in chat, by number. Everything here is approved and in the game.

- **Their own texts, corrected at their word.** They remain theirs. The spelling ("Yes thank you"): `Shaken` (7, was `Shakened`), `distinguish` (15, was `distiniguish`), `Erysichthon's` (22, was `Erysichton's`; they asked that the right spelling be checked, and [this is it](https://www.theoi.com/Heros/Erysikhthon.html)), `suppresses` and `to be cast` (24, were `supresses` and `to be casted`), and 16's full stop, asked in the same question. The words: `powerful` (1, was `strong`: "Change it to powerful") and `+100%` (29, was `100%`: "Yes thank you").
- **"Speed" for "movement"** ("Yes, change it to speed"), wherever a player reads how far somebody can walk. Code and data files keep `movement`, and `Stats.word_for` gives the word to show.
  - **Lines typed by the designer:** M1.5 (Undo), M1.8 (Go Prone), M1.11 and M1.12 (landing and taking off) of [the interface's words](wording_interface_2026-12-05.md).
  - **Lines that read like theirs:** Cyrus's page (N5.2) and Run (N1.4) of [the second list](wording_everything_2026-12-05.md).
  - **Everything else is Claude's or Codex's, still pending review:** A1.19, A2.4, D1.3, D2.2, D5.9, D5.11, F1.13, F1.15, F2.2, F3.11 and F4.22 there, M1.9, M1.176, M1.255 and the glossary's two of the interface's, R3.56, R3.668, R3.713, R3.727, R3.755, R3.757, R3.762, R3.765, R3.802, R10.46, R10.97 and R11.162 of [the third list](wording_the_rest_2026-12-18.md), the sheet's `Speed`, the codex's line, two lines about ground that costs double, and Endure's.
  - **Left as they are:** M1.6, `Can only undo movement until the last time an action was used, or somebody's state changed.` (the walk itself), `Movement type` on the sheet and `having their movement changed` (walking or flying), and the sheet's Movement filter (moves that get somebody about).
- **New words of Claude's:** section 37 of [the wording document](wording_2026-12-10.md), pending review.
- **The three lists of 5 and 18 December keep each text as it stood,** so a row there may still say "movement".
