# Quests: how to make one

A quest is one file. Save it, and it is in the game: the Journal lists it, the corner says when it begins, moves on and ends, it is in
every save, and the other player has it over a network. Built 2026-12-10 from the picks in
`docs/proposals_2026-12-10_quests.md`. Every number in it is a PROPOSAL.

**To try it all:** title screen, Stealth Stages, **Quests**. It has a question with two ways out, a promise with a time limit, a rumour that
becomes a quest, and a board with two jobs. Its quests are `data/quests/try_*.tres`, to copy from. None of it is in the public build.

## A small one, start to finish

1. In the FileSystem dock, right-click `data/quests`, Create New, Resource, **QuestDefinition**. Name the file `the_bell`: that name is how
   everything else refers to it.
2. Fill in **Title**, **Kind**, **For Or From**, and **Text**: what the party knows as it begins.
3. Add a **Step**. Give it a short name under **Called** (`rope`), a **Text** (what to do) and a **Done Text** (what came of it). Under
   **Comes About By**, say what makes it done.
4. Add an **Ending**. Give it a **Called** (`down`) and a **Text**, and tick **Every Step Done**.
5. Have somebody give it, in a conversation: `do Campaign.begin_quest("the_bell")`.
6. Run `tests/run.sh quests`. It names anything in it that could never happen.

## What makes something happen

The quest itself, each step and each ending have the same group, **Comes About By**:

| Field | It is so once |
| --- | --- |
| By Flag | that flag is set, by a conversation, a lever, an Interactable's Sets Flag, anything |
| By Clue | that clue is known (a deduction made in the Journal counts) |
| By Item | somebody carries that item, or the party has that piece of gear |
| By Fight | that encounter has been won |
| By Quest | that quest is over; `the_bell:down` for one ending of it |

Fill in two and both have to be so. Leave all of it empty, and only a conversation brings it about.

Things done **before** the quest was given count: they are ticked off as it begins.

**Endings are tried from the top down**, and the first whose conditions hold is the one that happens. Put the more particular one
first. An ending can also come about by one of its ticks: Every Step Done, Let Go, Time Is Up, Chapter Ends, Paid.

**What an ending gives** is in its Gives group: gold, items, gear, clues, a flag for whatever it changes later, and **Party Reaches
Level**, which only a quest of the **Story** kind gives. With every bag full, the items wait until there is room, and the Journal says so.

## In a conversation

| Write | For |
| --- | --- |
| `do Campaign.begin_quest("the_bell")` | to begin it |
| `do Campaign.end_quest("the_bell", "down")` | to end it that way |
| `if Campaign.quest_under_way("the_bell")` | whether it is going on |
| `if Campaign.quest_step_done("the_bell", "rope")` | whether a step is done |
| `if Campaign.quest_over("the_bell")`, or `("the_bell", "down")` | whether it is over, or over that way |
| `do Campaign.give_word("ring")` | to make a promise |
| `do Campaign.keep_word("ring")`, `do Campaign.break_word("ring")` | to keep or break it |
| `if Campaign.word_kept("ilse")`, `word_broken`, `word_forgotten` | what became of the last word given to them |
| `do Campaign.hear_rumour("the_hum")` | to hear a rumour |
| `do Campaign.show_account()` | the chapter's account, at the chapter's end |

## The options

Each is a group in the Inspector and does nothing while it is left alone.

- **A Question.** Fill in **Asks** ("Where does the oil go?"). It heads the page instead of the title, and the steps show only what has been
  found out, never what to do next. **Clues** pins clues under it as they are learned, to be connected right there.
- **The Journal Can Be Wrong** (on the quest, a step or an ending). Write the lie as the Done Text. **Found Out By** is the flag that gives it
  away (`clue:skimming` for a clue). From then on the lie is struck through, and **The Truth** stands under it. **Never Found Out** is
  what the chapter's account says if that never happens.
- **Several Ways Out.** As many endings as you like. **Can Be Let Go** puts a Let It Go button in the Journal, and an ending with Let Go ticked
  is how walking away goes. **In The Account** names the quest on the chapter's page.
- **A Word Given.** Kind **Promise**. Set **Word** on its endings to Kept, Broken or Forgotten. **Part Of** lists it under a bigger quest. One
  still open when its chapter ends is forgotten.
- **It Goes On Without You.** **Days Given**, counted from when it begins, or **Due Day** and **Due Hour**. The Journal always shows by when
  (in red on the last day), and the corner says when a day is left and when six hours are. A rest spot says when its hour would be too long. Give it an ending with Time Is Up ticked.
- **A Rumour.** Kind **Rumour**, with **Heard At** and no steps. The quest that comes of it names it under **Grew From**: the rumour then
  leaves the list, and the new quest says how it began. To have it overheard, put an **Overheard** node on a map: its Rumour, its Lines, who
  Speaks them, and how near to stand. It is heard once the last line has been said.
- **Work For Pay.** Kind **Work**, with a **Board**, **Wanted**, **Where** and **Pay**. Put a **WorkBoard** node on a map with the same Board name. The
  pay is taken at the board once every step is done. **Bounty On** names an enemy to bring in, and **Pay Alive** pays more for them alive.
  Enemies who fall are knocked out, so a bounty is brought in alive unless they drown, kill themselves or are let go.

## On the map

A step can say where it is: **Place** (in words), **Map**, **Tile**, and **Reach Tiles** for how wide the shaded ground is. How much of it is
shown is the player's choice, in Options and on the map screen, "Quests on the map":

- **Nothing**: the Journal's words only.
- **The neighbourhood** (as it comes): the map screen shades the part of the map the step is in. The step is somewhere in the shading, not at
  its middle. For a step on another map, it names that map.
- **The spot**: a mark on the map screen. For a step on another map, the door that leads there.

Beside it, "Show the way" has two switches, each on or off by itself (your picks of 2026-12-11):

- **An arrow** (on as it comes) at the edge of the screen, while the place is off the screen.
- **A path on the ground** (off as it comes): dots from the party's feet, over ground the party has seen, through the doors it could open, and
  round the traps and guards it knows of. Where nobody has been yet, it goes as far as there is more to see, and on from there as more is seen.

Both lead to the newest pin, or with no pin to the quest followed: the nearest of what it has to do here, or the door to the map it is on. They give
away no more than the map does. With the neighbourhood shown they lead to the shaded ground and stop once the party is inside it; with nothing
shown, they don't lead to the quest at all. On a stealth map with no quest followed, they lead to its goal.

Only the quest being followed is shown. Over a network each player follows their own.

## What the check looks for

`tests/run.sh quests` reads every quest, conversation, map and encounter, and fails on:

- a quest nothing begins, a step nothing can finish, an ending nothing leads to, or a quest with no ending at all
- a flag nothing in the game sets, and a clue, item, fight, quest or board there is none of
- a clue there is, but nobody can learn
- an ending ticked Let Go on a quest that cannot be let go, Time Is Up on one with no time limit, or a level given by one not of the story
- a step's tile where there is no ground, and two steps or endings with the same name
- a conversation naming a quest, step or ending there is none of

It reads text, so it cannot tell whether a flag that is set somewhere can be *reached*. It finds the misspelt ones.

## Where the code is

`campaign/QuestLog.gd` (`Campaign.quests`) works out what has become of each quest and writes it down as flags. `campaign/QuestDefinition.gd`,
`QuestStep.gd`, `QuestEnding.gd` and `QuestPart.gd` are the file. `ui/quest_page.gd` is the Journal's page, `ui/work_board.gd` a board's,
`ui/chapter_account.gd` the account. `tools/quest_check.gd` is the check.

Not built, waiting on a yes: each quest written by one of the four (Q6), and a personal quest for each of them (Q11). The plans for both are in
`docs/proposals_2026-12-10_quests.md`.
