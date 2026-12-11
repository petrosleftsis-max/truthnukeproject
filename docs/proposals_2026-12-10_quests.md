# A quest system - proposals, 2026-12-10

The designer: "suggest ways we can have a quest system as well". The names of quests in the examples are made up, to show the shape; the
story is the designer's. **Built the same day, and Q6 and Q11 the day after** ("Id like to try out Q6 and Q11"), as the designer picked (below); how to make one is in
[quests.md](quests.md). Every number is a PROPOSAL.

## The designer's answers, 2026-12-10

| | Answer | Now |
| --- | --- | --- |
| Q1 to Q3 | "def do" | Built |
| Q4, questions | "I'd like to try it out" | Built, an option of each quest (Asks) |
| Q5, the Journal can be wrong | "I like this but ofc make it optional as it shall depend on the quest" | Built, an option |
| Q6, written by somebody | "this is moreso dependent on me, what were you planning to build for this?" | Then, 2026-12-11, "Id like to try out Q6 and Q11": built as below, an option |
| Q7, several ways out | "Yes. Not every quest will be like this, but I would like this option for some" | Built, an option |
| Q8, a word given | "Also optional but I like it, some quests can have this, it's basically sub quests" | Built, an option |
| Q9, it goes on without you | "I also like this, again optional depending on the quest" | Built, an option |
| Q10, rumours | "I like this, although we'll see if I'll actually utilise it" | Built |
| Q11, one for each of the four | "Elaborate a bit more on this" | Then the same: built as below, with one made-up quest for Cyrus to try it on |
| Q12, work for pay | "Yes I'd like to have these kinds of quests as well" | Built |
| The map | "As for A-C, I'd frankly like to test all three" | All three, a switch in Options and on the map screen; B as it comes |
| Levels | "Only the main story quests will give levels and it'll be milestone, not exp" | So: an ending's Party Reaches Level, for the Story kind alone |
| Whose they are | "The quests are the party's" | So; over a network each player follows their own |
| The name | "I like the classic rpg style of just calling them quests" | Quests |

### Q6, written by somebody: what I would build (built 2026-12-11)

The writing is all yours; what I would build is the room for it. Three things on a quest, each doing nothing while it is empty:

- **Written By**: one of the four. Their name stands at the foot of the page, with their own ink colour and a slot for a handwriting font.
- **Margin notes** on any step or ending: who, what they say, and the flag that makes it appear. That is where Prometheus's footnotes would go,
  or Cyrus writing "not what happened" beside Enfina's account.
- **Left out**: a line the writer kept back, which shows once a flag is set. It works as the Journal's truths do now.

About a session's work, since the page and the truths are there already. I would use it for the story's quests and the personal ones only: a
notice about rats does not need an author.

### Q11, one for each of the four: more of it (built 2026-12-11)

A quest about one of them, which the whole party goes on. How one would go:

1. **It starts at a rest.** The rest menu gets a line, "Enfina has something to say", once its chapter and any flag you name allow it. It can
   be put off, and stays until the chapter ends.
2. **It is an ordinary quest** of the kind Personal, so everything built now works in it: a question, a promise, a lie in the Journal, several ways out.
3. **Who is there matters.** The last conversation can ask who is leading, and who else is standing there. With two players that is always at
   least two characters, so the second player's always has lines too.
4. **It gives something only theirs**: a move or spell that cannot be had otherwise, a piece of gear made for them, or a change in how they look.

An example, made up: somebody is selling, in a town you pass through, things Cyrus stole years ago and gave away. He wants to know who was
robbed the second time. Settled with him leading, he does it his way; with Enfina leading, she asks him why he never said.

**There already:** the kind Personal, gear, flags, clues, endings. **To build:** the line at a rest, an ending that opens a move or a look, and
the question of who is leading for a conversation.

**To decide, still:** one a chapter for each (twenty, a lot of writing), or one each for the whole game (four; my suggestion to begin with)? And can one
be missed for good? As built that is a tick on each quest (Waits Past Its Chapter), and left alone it is missed for good.

What follows is the proposal as it was.

## What is there already

More than half of one, with nothing tying it together:

| There now | What it would be in a quest |
| --- | --- |
| Flags (`do Campaign.set_flag(...)`): set by conversations, levers, fights won, puzzles, clues | How a quest knows what has happened |
| `OnlyWithFlag` nodes, and spawns that come only with a flag | What a quest changes later ("Threads") |
| The Journal: clues, two of them connected into a deduction, a clue shown to somebody | Where a quest is read, and half of how one is solved |
| `StealthObjective`: the list under the stealth bar, ticked off | The same thing for one map only |
| The map's pins and the arrow at the screen's edge | Where to go |
| Prisoners questioned, factions, leverage, parley | Ways to finish one without a fight |
| The calendar and the clock | Something happening by a certain night |
| Visits counted, and lines that remember (`remembered_line`) | People who know what was done for them |

So the smallest useful quest system is one file a quest, read off the flags, and a page to show it on. Everything below builds
on that.

## The one to build first

**Q1. A quest is a file.** `data/quests/<key>.tres`, made in the Inspector like a clue:

- a **title**, who it is **for or from**, its **kind** (the story's, one of the four's own, a side one), its chapter;
- **what begins it**: a flag, a clue, or a conversation (`do Campaign.begin_quest("the_bell")`);
- its **steps**, in order or not, each with a line of text, the flag (or clue, item, fight won) that finishes it, whether it is
  optional, and the map and tile it happens at;
- its **endings**, as many as you like: the flag each waits on, what the Journal says of it afterwards, and what it gives
  (gold, an item, a piece of gear, a clue, a level reached).

It keeps no state of its own: everything is worked out from the flags. So it is in every save, crosses the network, and works
for things the party did *before* being asked ("You mean the bell? We cut it down on Tuesday").

**Q2. A page in the Journal.** Under Way, Settled and Come to Nothing. The one being followed is at the top; each shows its
steps done and still open, and the clues that belong to it. A line slides in at the corner when one begins, moves or ends, with a
sound slot, as a clue's does now. At the start of a day the page is dated by the calendar.

**Q3. A check that nothing is stuck.** A suite that reads every quest and every conversation, map and encounter, and fails on a
step waiting for a flag that nothing in the game ever sets, or an ending nobody can reach. Misspelt flags are the classic way a
quest breaks, and no playtester finds all of them.

## What would make it this game's own

Pick any; each stands by itself on top of Q1 to Q3.

**Q4. Questions, not errands.** A quest is written as something the party wants to *know* ("Who pays the sellswords?") rather than a
list of things to do, and its steps are what they have found out so far. Clues pin themselves under the question they bear on, and
the last step can be a deduction made in the Journal. The game is called Messengers of Truth and already has the deductions; this
is the one I would most like to see.

**Q5. The Journal can be wrong.** A quest's entry says what the party *believes*. Somebody lied, and the line stays, struck
through, with the true one under it once it is found out (struck-out text is already in the Journal). An ending can be reached on
the lie too, and the world goes on accordingly.

**Q6. Written by somebody.** Each quest is one of the four's to write down, in their own words, and what they leave out is a
character moment. Prometheus footnotes; Enfina gives every quest the same title.

**Q7. Several ways out, and an account at the end.** Every ending counts as an ending, including walking away. At each chapter's
end one page says what came of it all: who was let go, what was promised and whether it was kept, what nobody ever found out.

**Q8. A word given.** In a conversation the party can promise something. A promise is a small quest with a person at the other
end: kept, broken or forgotten is a flag on them, and they say so when next met.

**Q9. It goes on without you.** Some quests have a date. The execution is at dawn on the fourth day whether the party is there or
not, and what happens if they are not is an ending too. Only for a few, and always said clearly ("by dawn on the 4th"), because a
hidden clock is the thing players forgive least.

**Q10. Rumours.** Overheard by standing near people who chat, read on a wall, dreamt. A rumour is a quest with no first step: it
says only where it was heard, and may be false. Good for a hub town and cheap to write.

**Q11. One for each of the four.** A personal quest a chapter, begun by camp talk at a rest, that can open a path's move, a piece of
gear or a look. Whoever leads when it is settled changes the last conversation.

**Q12. Work for pay.** A board in a town: a name, a sum, a place. The plainest kind, and the one that puts the gold economy and Arena
Mode's fights to use between the story's. Payment can be more for bringing somebody in alive, which the fights already know.

## How much to show on the map

The choice that changes most how exploring feels:

- **A. Nothing.** The Journal's words say where; the player puts their own pin. Suits Q4 and the wandering already built.
- **B. The neighbourhood (my suggestion).** The map screen shades the part of the map a step is in, and says which map it is on;
  no arrow in the world. Nobody is lost, and there is still something to find.
- **C. The spot.** A mark on the map and the arrow at the screen's edge. Easiest to follow, and the player follows the arrow
  instead of looking.

It can be an Options switch with B as it comes.

## What I would do

Q1, Q2 and Q3, with **Q4** and **Q7**, and **B** for the map: a session's work without the writing. Then Q5 and Q8 once there are
people to lie and to be promised things, Q11 with each chapter, and Q12 when there is a hub. Q9 and Q10 last, if at all.

The dungeon demo is a good first user: its threads (the alarm, the sellswords, the bell) are already three small quests with no
page to show them on.

## Questions

1. Which of Q4 to Q12, and the map A, B or C?
2. Does a quest ever give **levels**, or only the chapters?
3. Are quests the party's, or one character's? Over a network, may each player follow a different one?
4. What is it called in the game? "Quest" is a game's word; "Inquiry", "Matter" or "Errand" might suit the Journal better.
