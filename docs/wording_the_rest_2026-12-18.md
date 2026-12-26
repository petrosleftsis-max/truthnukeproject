# Everything else the player reads, 2026-12-18

**Since 26 December the game says "speed" where a row here says "movement"** for how far somebody can walk. The rows are as they stood
then; [the register](wording_authorship.md#26-december--speed-and-their-texts-corrected) names the ones that changed.

The third companion to [wording_2026-12-04.md](wording_2026-12-04.md), after
[wording_everything_2026-12-05.md](wording_everything_2026-12-05.md) (the data) and
[wording_interface_2026-12-05.md](wording_interface_2026-12-05.md) (the interface). Those two left out what section P of the first
counts: the conversations, the words placed on maps and pictures, and what the game's code writes itself. The designer asked on
2026-12-18 for a record of everything a player reads, so this lists it, with what has come since 2026-12-05 that
[wording_2026-12-10.md](wording_2026-12-10.md) does not have. [wording_authorship.md](wording_authorship.md) says who wrote
what across all of them.

Nothing here has been changed. It is the game's text as it stands.

How to use it, as in the wording docs:
- Under each file's table is one **Yours:** line. Write a row's number and your wording, or "mine" for a row that is yours.
  A row you leave out stays as it is.
- `<…>` marks a word, a name or a whole line the game fills in, `<number>` a number, and `<name>` a key or a value named so
  in the code. `↵` is a line break. The colour marks of the log are left out.
- A string used in several places in one file is one row, with every line it is on. Many are pieces the game puts together
  with others; the Where column says where to look.
- **Build** says whether a row is in the public download too. "playtest" means its file is left out of the public build (the test
  stages, demos, pictures and try-it content). The card game, hacking and the pictures are switched off in the public build as
  well, though their code is in it.

What is left out: names of nodes, keys, file paths, shaders and debug messages, which the player never reads; the editor's own
words (Truth Studio, the inspector, warnings in the editor); the Dialogue Manager's examples, never shown in play; the placeholders
in two scenes that the game writes over (`ui/dialogue_balloon.tscn`, `ui/reaction_prompt.tscn`); and the licence notices on the
Credits page (`ui/credits_notices.gd`), which are other people's, kept word for word. I found the strings by reading the files,
so one that is never shown may have slipped in, and one built in an unusual way may be missing.

## Who wrote them

Git cannot say: nearly every commit has me (Claude) as co-author, and the designer's own edits went into the same commits. So, as
in the earlier docs:
- **can't tell (there by 2026-09-27)**: the words were in the game by then, when its content was mostly the designer's and my
  work mostly code.
- **mine**: they came later, in a commit of mine.
- **Codex's**: they came in one of the three commits made without me (2026-12-13 and 14), and not as a move of older words.
  "Codex's, not committed" is in the working copy now, part of the work not yet committed.
- **not committed, not mine**: in a file nobody has committed yet (`exploration/TeachingPoint.gd`).
- **recorded as yours, to confirm**: written down as yours before 2026-12-18, from messages no longer on this computer. The
  story's conversations (hand-made, so the earlier docs said) and the lines of section O. Write "mine" to confirm.
- **yours (<number>)**: your answer of that number in a wording doc, as the game has it now. It was changed when it was
  put in, or used in another place. [wording_authorship.md](wording_authorship.md) section 2 says how.
- **approved as is (<number>)**: my text, which you approved in a wording doc; "changed since" if it has been changed after.

Everything marked mine or Codex's is AI-written and waiting on your review, even though it is in the game.

## How many

| Section | Rows | Mine | Codex's | Can't tell | Recorded as yours | Yours, or approved by you |
|---|---|---|---|---|---|---|
| R1. Conversations | 423 | 199 | 0 | 58 | 166 | 0 |
| R2. Words placed on maps, pictures and scenes | 258 | 229 | 1 | 28 | 0 | 0 |
| R3. What the fight's code writes | 834 | 717 | 15 | 94 | 0 | 8 |
| R4. What the map's code writes | 371 | 313 | 15 | 39 | 0 | 0 |
| R5. The card game's own screens | 322 | 308 | 14 | 0 | 0 | 0 |
| R6. Rests, chapters, saves, quests and the clock | 75 | 72 | 1 | 2 | 0 | 0 |
| R7. Hacking boards and quick times | 66 | 63 | 3 | 0 | 0 | 0 |
| R8. Playing together | 36 | 36 | 0 | 0 | 0 | 0 |
| R9. Keys and pads | 45 | 25 | 7 | 13 | 0 | 0 |
| R10. The interface: what no document lists | 196 | 73 | 100 | 22 | 0 | 1 |
| R11. The data: what no document lists | 169 | 87 | 2 | 0 | 67 | 13 |
| **All** | **2795** | **2122** | **158** | **256** | **233** | **22** |

And 4 not committed, not mine.

## R1. Conversations

`dialogue/`: what is said in them and the answers offered.

### `dialogue/church_after_reveal_alithia_intro.dialogue`

| # | Now | Where | Who | Build |
|---|---|---|---|---|
| R1.1 | `From behind the door a voice can be heard.` | dialogue/church_after_reveal_alithia_intro.dialogue:3 | recorded as yours (hand-made), to confirm | both |
| R1.2 | `Alithia Undersen: Mister Asker...` | dialogue/church_after_reveal_alithia_intro.dialogue:5 | recorded as yours (hand-made), to confirm | both |
| R1.3 | `Aleksander Asker: I’ve heard... What you tried to do.` | dialogue/church_after_reveal_alithia_intro.dialogue:6 | recorded as yours (hand-made), to confirm | both |
| R1.4 | `Aleksander Asker: How's your neck? I hope the fish scales are unharmed?` | dialogue/church_after_reveal_alithia_intro.dialogue:8 | recorded as yours (hand-made), to confirm | both |
| R1.5 | `Aleksander Asker: You’ve been so lost in thought ever since you came back. It isn’t the first time, mind you, I am starting to think it’s a hobby of yours.` | dialogue/church_after_reveal_alithia_intro.dialogue:10 | recorded as yours (hand-made), to confirm | both |
| R1.6 | `Aleksander Asker: But I can tell something is weighing your mind even more than you would like to.` | dialogue/church_after_reveal_alithia_intro.dialogue:11 | recorded as yours (hand-made), to confirm | both |
| R1.7 | `Alithia Undersen: Hah. Having a personal confessor is a very scary thing. You really can read me like a book, can't you?` | dialogue/church_after_reveal_alithia_intro.dialogue:12 | recorded as yours (hand-made), to confirm | both |
| R1.8 | `Aleksander Asker: Sarcasm won't get you anywhere, Alithia.` | dialogue/church_after_reveal_alithia_intro.dialogue:13 | recorded as yours (hand-made), to confirm | both |
| R1.9 | `Alithia Undersen: Like anything else would?! Like any of these even matter?!` | dialogue/church_after_reveal_alithia_intro.dialogue:14 | recorded as yours (hand-made), to confirm | both |
| R1.10 | `Alithia Undersen: We are misguided, mislead, deceived even and yet in a very sickening way it never was a lie!!! They never explicitly told us what the truth is!` | dialogue/church_after_reveal_alithia_intro.dialogue:15 | recorded as yours (hand-made), to confirm | both |
| R1.11 | `Alithia Undersen: And yet we are supposed to preach? Preach what? Empty realities and promises that we don't even understand what they entail?!` | dialogue/church_after_reveal_alithia_intro.dialogue:16 | recorded as yours (hand-made), to confirm | both |
| R1.12 | `Aleksander Asker: ... You’ve always been really meticulous and never let even the smallest of sin escape from you.` | dialogue/church_after_reveal_alithia_intro.dialogue:17 | recorded as yours (hand-made), to confirm | both |
| R1.13 | `Aleksander Asker: Times you lied as a child. Times your anger overtook you and you broke something. Times when you couldn’t apologise to someone because of your pride. Even times you’ve thought of telling someone something slightly mean.` | dialogue/church_after_reveal_alithia_intro.dialogue:18 | recorded as yours (hand-made), to confirm | both |
| R1.14 | `Alithia Undersen: But here I am! I saw everything, but I can't believe everything! What am I supposed to do with myself?! I saw the Divine and I still--` | dialogue/church_after_reveal_alithia_intro.dialogue:19 | recorded as yours (hand-made), to confirm | both |
| R1.15 | `Aleksander Asker: You’re a bright girl, Alithia. No matter what it is that has happened, I will always be here for you.` | dialogue/church_after_reveal_alithia_intro.dialogue:22 | recorded as yours (hand-made), to confirm | both |
| R1.16 | `Alithia Undersen: Even if my selfishness endangers the whole entire Dome?!` | dialogue/church_after_reveal_alithia_intro.dialogue:23 | recorded as yours (hand-made), to confirm | both |
| R1.17 | `Aleksander Asker: Just what did you see, Alithia...?` | dialogue/church_after_reveal_alithia_intro.dialogue:25 | recorded as yours (hand-made), to confirm | both |
| R1.18 | `Alithia Undersen: ... I can't tell you. I am forced onto an implied oath of silence.` | dialogue/church_after_reveal_alithia_intro.dialogue:26 | recorded as yours (hand-made), to confirm | both |
| R1.19 | `Aleksander Asker: What is it that you struggle with then? What is the question burning in your mind?` | dialogue/church_after_reveal_alithia_intro.dialogue:28 | recorded as yours (hand-made), to confirm | both |
| R1.20 | `Alithia Undersen: What does it mean for one to be divine?` | dialogue/church_after_reveal_alithia_intro.dialogue:30 | recorded as yours (hand-made), to confirm | both |
| R1.21 | `Alithia Undersen: Such a stupid question. And yet here is one who grew up with clergy unable to answer it herself.` | dialogue/church_after_reveal_alithia_intro.dialogue:31 | recorded as yours (hand-made), to confirm | both |
| R1.22 | `Aleksander Asker: I see. Hahaha.` | dialogue/church_after_reveal_alithia_intro.dialogue:32 | recorded as yours (hand-made), to confirm | both |
| R1.23 | `Alithia Undersen: Why are you laughing...?` | dialogue/church_after_reveal_alithia_intro.dialogue:33 | recorded as yours (hand-made), to confirm | both |
| R1.24 | `Aleksander Asker: As much as I praise you at all times and to everyone, you do have one flaw.` | dialogue/church_after_reveal_alithia_intro.dialogue:34 | recorded as yours (hand-made), to confirm | both |
| R1.25 | `Aleksander Asker: You try to comprehend and see the entire future. And not even of just yourself. But of everyone.` | dialogue/church_after_reveal_alithia_intro.dialogue:35 | recorded as yours (hand-made), to confirm | both |
| R1.26 | `Aleksander Asker: Such a foolish task not even a great computer can manage.` | dialogue/church_after_reveal_alithia_intro.dialogue:36 | recorded as yours (hand-made), to confirm | both |
| R1.27 | `Alithia Undersen: ... Then what am I supposed to do?` | dialogue/church_after_reveal_alithia_intro.dialogue:38 | recorded as yours (hand-made), to confirm | both |
| R1.28 | `Aleksander Asker: Alithia. If there is one thing life has taught me, it's this.` | dialogue/church_after_reveal_alithia_intro.dialogue:39 | recorded as yours (hand-made), to confirm | both |
| R1.29 | `Aleksander Asker: To live is to suffer.` | dialogue/church_after_reveal_alithia_intro.dialogue:41 | recorded as yours (hand-made), to confirm | both |
| R1.30 | `Alithia Undersen: Ugh.` | dialogue/church_after_reveal_alithia_intro.dialogue:42 | recorded as yours (hand-made), to confirm | both |
| R1.31 | `Aleksander Asker: To walk is to feel the weight of every step. To see is to struggle to comprehend what you perceive. To breathe is to move muscles against their own will.` | dialogue/church_after_reveal_alithia_intro.dialogue:43 | recorded as yours (hand-made), to confirm | both |
| R1.32 | `Aleksander Asker: And this goes beyond such small sufferings. You've faced them before. The way life is makes it impossible for us to evade certain feelings.` | dialogue/church_after_reveal_alithia_intro.dialogue:44 | recorded as yours (hand-made), to confirm | both |
| R1.33 | `Aleksander Asker: To lose family to time. To face unacceptance. To see each and every passing moment pass forever, whether sad or happy.` | dialogue/church_after_reveal_alithia_intro.dialogue:45 | recorded as yours (hand-made), to confirm | both |
| R1.34 | `Aleksander Asker: Trying to live a better life comes with even more torment. To train your body, your muscles ache. To study, your brain struggles. To speak, you reveal your flaws.` | dialogue/church_after_reveal_alithia_intro.dialogue:46 | recorded as yours (hand-made), to confirm | both |
| R1.35 | `Alithia Undersen: Then why...? Why live...? Why did you stop me...? Why didn't you let me end my suffering?` | dialogue/church_after_reveal_alithia_intro.dialogue:47 | recorded as yours (hand-made), to confirm | both |
| R1.36 | `Alithia Undersen: I don't know. I don't know anything. Everything I do is the wrong actions. And apparently the whole Dome is suffering the consequences.` | dialogue/church_after_reveal_alithia_intro.dialogue:48 | recorded as yours (hand-made), to confirm | both |
| R1.37 | `Alithia Undersen: Mister Asker. To allow me to live, you also suffer.` | dialogue/church_after_reveal_alithia_intro.dialogue:49 | recorded as yours (hand-made), to confirm | both |
| R1.38 | `Aleksander Asker: Because I love you as my daughter. It's the very same reason that I choose to live. In the same way that me living is causing you to suffer.` | dialogue/church_after_reveal_alithia_intro.dialogue:50 | recorded as yours (hand-made), to confirm | both |
| R1.39 | `Alithia Undersen: Sniff...` | dialogue/church_after_reveal_alithia_intro.dialogue:51 | recorded as yours (hand-made), to confirm | both |
| R1.40 | `Aleksander Asker: You've always looked at others. You were always able to perceive all that they did. That they said. That they felt.` | dialogue/church_after_reveal_alithia_intro.dialogue:52 | recorded as yours (hand-made), to confirm | both |
| R1.41 | `Aleksander Asker: But that makes it so easy for you to forget. That you are also with us right now.` | dialogue/church_after_reveal_alithia_intro.dialogue:53 | recorded as yours (hand-made), to confirm | both |
| R1.42 | `Aleksander Asker: Alithia. If there is one thing I can guarantee you, is that you will never be alone.` | dialogue/church_after_reveal_alithia_intro.dialogue:54 | recorded as yours (hand-made), to confirm | both |
| R1.43 | `Aleksander Asker: Even if the Dome is about to be destroyed. Even if you would cause the end of the world. Even if you turn into the most despicable human being.` | dialogue/church_after_reveal_alithia_intro.dialogue:55 | recorded as yours (hand-made), to confirm | both |
| R1.44 | `Aleksander Asker: I'll always always love you. And it's when I realised this love, not just for you, but for others as well that I realised.` | dialogue/church_after_reveal_alithia_intro.dialogue:56 | recorded as yours (hand-made), to confirm | both |
| R1.45 | `Aleksander Asker: It is because of love that mankind has continued to live. To suffer.` | dialogue/church_after_reveal_alithia_intro.dialogue:57 | recorded as yours (hand-made), to confirm | both |
| R1.46 | `Aleksander Asker: And it is the very same thing that makes it all worth it. All bareable. And you hold the greatest power I've ever seen. You love the entirety of mankind.` | dialogue/church_after_reveal_alithia_intro.dialogue:58 | recorded as yours (hand-made), to confirm | both |
| R1.47 | `Aleksander Asker: Never mistake love's ache for bad. It is but to make us realise its importance and more importantly, to lend us its strength.` | dialogue/church_after_reveal_alithia_intro.dialogue:59 | recorded as yours (hand-made), to confirm | both |
| R1.48 | `Alithia Undersen: I'm... I'm sorry... I'm sorry, mister Asker...` | dialogue/church_after_reveal_alithia_intro.dialogue:60 | recorded as yours (hand-made), to confirm | both |
| R1.49 | `Aleksander Asker: Next time you feel the urge, just come to me instead, alright? I cannot truly stop you of course. And I'll always respect your decisions, no matter what they are.` | dialogue/church_after_reveal_alithia_intro.dialogue:61 | recorded as yours (hand-made), to confirm | both |
| R1.50 | `Aleksander Asker: But allow me... To at least try to be there for you.` | dialogue/church_after_reveal_alithia_intro.dialogue:62 | recorded as yours (hand-made), to confirm | both |
| R1.51 | `Alithia starts bawling. It all suddenly flashes by her eyes.` | dialogue/church_after_reveal_alithia_intro.dialogue:63 | recorded as yours (hand-made), to confirm | both |
| R1.52 | `The people she meant along the way. The people she would like to meet.` | dialogue/church_after_reveal_alithia_intro.dialogue:64 | recorded as yours (hand-made), to confirm | both |
| R1.53 | `And them. Prometheus. Enfina. Cyrus...` | dialogue/church_after_reveal_alithia_intro.dialogue:65 | recorded as yours (hand-made), to confirm | both |
| R1.54 | `She doesn't want to just let go. She doesn't want to just go. No matter how much that might hurt her and them...` | dialogue/church_after_reveal_alithia_intro.dialogue:66 | recorded as yours (hand-made), to confirm | both |
| R1.55 | `She wants to live.` | dialogue/church_after_reveal_alithia_intro.dialogue:67 | recorded as yours (hand-made), to confirm | both |
| R1.56 | `After she starts calming down, Aleksander continues.` | dialogue/church_after_reveal_alithia_intro.dialogue:68 | recorded as yours (hand-made), to confirm | both |
| R1.57 | `Aleksander Asker: As for your question... Instead of asking me, I'd like to revert it.` | dialogue/church_after_reveal_alithia_intro.dialogue:69 | recorded as yours (hand-made), to confirm | both |
| R1.58 | `Aleksander Asker: What does it mean for one to be Divine? Is seeing alone truly believing?` | dialogue/church_after_reveal_alithia_intro.dialogue:70 | recorded as yours (hand-made), to confirm | both |
| R1.59 | `Alithia Undersen: Are you possibly implying...?` | dialogue/church_after_reveal_alithia_intro.dialogue:72 | recorded as yours (hand-made), to confirm | both |
| R1.60 | `Aleksander Asker: I'm a believer. I believe that no matter how childish it sounds, It exists. After whoever created the world, created love.` | dialogue/church_after_reveal_alithia_intro.dialogue:73 | recorded as yours (hand-made), to confirm | both |
| R1.61 | `Aleksander Asker: To believe such a being doesn't believe in love, is to not understand the importance and power of it.` | dialogue/church_after_reveal_alithia_intro.dialogue:74 | recorded as yours (hand-made), to confirm | both |
| R1.62 | `Aleksander Asker: I wonder what your answer is going to be. You've always come up with some really sophisticated answer.` | dialogue/church_after_reveal_alithia_intro.dialogue:75 | recorded as yours (hand-made), to confirm | both |
| R1.63 | `Alithia Undersen: ... Thank you, mister Asker.` | dialogue/church_after_reveal_alithia_intro.dialogue:76 | recorded as yours (hand-made), to confirm | both |
| R1.64 | `Aleksander Asker: I'll be going now. You know how to find me if you need me, don't you?` | dialogue/church_after_reveal_alithia_intro.dialogue:77 | recorded as yours (hand-made), to confirm | both |
| R1.65 | `Alithia Undersen: Yes. Don't worry. Thank you.` | dialogue/church_after_reveal_alithia_intro.dialogue:78 | recorded as yours (hand-made), to confirm | both |
| R1.66 | `Aleksander Asker: I just want the best for you. And I'll do my everything for you.` | dialogue/church_after_reveal_alithia_intro.dialogue:79 | recorded as yours (hand-made), to confirm | both |
| R1.67 | `Alithia Undersen: ... I should leave the room too.` | dialogue/church_after_reveal_alithia_intro.dialogue:80 | recorded as yours (hand-made), to confirm | both |

Yours:

### `dialogue/church_after_reveal_clown.dialogue`

| # | Now | Where | Who | Build |
|---|---|---|---|---|
| R1.68 | `The Clown: You do your best to bring peace and resolution into people’s hearts! I do my best to bring peace and resolution into people’s hearts!` | dialogue/church_after_reveal_clown.dialogue:2 | recorded as yours (hand-made), to confirm | both |
| R1.69 | `The Clown: In the end, what is it that makes us so different, Cleric?` | dialogue/church_after_reveal_clown.dialogue:3 | recorded as yours (hand-made), to confirm | both |
| R1.70 | `Alithia Undersen: I wish I could properly express how much I despise you and your irritating high pitched voice.` | dialogue/church_after_reveal_clown.dialogue:5 | recorded as yours (hand-made), to confirm | both |
| R1.71 | `Alithia Undersen: ... Why are you the one who makes me realise what I must do next?!` | dialogue/church_after_reveal_clown.dialogue:6 | recorded as yours (hand-made), to confirm | both |

Yours:

### `dialogue/church_after_reveal_cyrus.dialogue`

| # | Now | Where | Who | Build |
|---|---|---|---|---|
| R1.72 | `Cyrus Rowe: A hero never backs down from saving one more person! No matter what! I will never leave you behind!` | dialogue/church_after_reveal_cyrus.dialogue:2 | recorded as yours (hand-made), to confirm | both |
| R1.73 | `Cyrus Rowe: If my demise can end all suffering. Then I... Why can I not do it...?!` | dialogue/church_after_reveal_cyrus.dialogue:3 | recorded as yours (hand-made), to confirm | both |
| R1.74 | `Alithia Undersen: Hngh...` | dialogue/church_after_reveal_cyrus.dialogue:4 | recorded as yours (hand-made), to confirm | both |
| R1.75 | `Alithia Undersen: No... You’re a hero no matter what they say. Don’t let them...` | dialogue/church_after_reveal_cyrus.dialogue:5 | recorded as yours (hand-made), to confirm | both |

Yours:

### `dialogue/church_after_reveal_door_blocked.dialogue`

| # | Now | Where | Who | Build |
|---|---|---|---|---|
| R1.76 | `Alithia Undersen: To live... is to suffer.` | dialogue/church_after_reveal_door_blocked.dialogue:3 | recorded as yours (hand-made), to confirm | both |
| R1.77 | `Alithia Undersen: Hah. You've always been overdramatic. I wouldn't be able to bare it if you and Cyrus ever met.` | dialogue/church_after_reveal_door_blocked.dialogue:4 | recorded as yours (hand-made), to confirm | both |
| R1.78 | `Alithia Undersen: You’re right, mister Asker. This is an answer only I can give to myself.` | dialogue/church_after_reveal_door_blocked.dialogue:5 | recorded as yours (hand-made), to confirm | both |
| R1.79 | `Alithia Undersen: We’ve... lost too many. Our very goals have been shattered.` | dialogue/church_after_reveal_door_blocked.dialogue:6 | recorded as yours (hand-made), to confirm | both |
| R1.80 | `Alithia Undersen: This is the end. The messengers have already found the truth.` | dialogue/church_after_reveal_door_blocked.dialogue:7 | recorded as yours (hand-made), to confirm | both |
| R1.81 | `Alithia Undersen: And I’ll be the one to finish it after all has been done. Holding the truth, only I can uphold the final act to my standards.` | dialogue/church_after_reveal_door_blocked.dialogue:8 | recorded as yours (hand-made), to confirm | both |
| R1.82 | `Alithia Undersen: Everyone is gathered around the small village. I walk on the village center, up the elevated platform that exists there.` | dialogue/church_after_reveal_door_blocked.dialogue:9 | recorded as yours (hand-made), to confirm | both |
| R1.83 | `prometheus: “I cannot refute any of these...”` | dialogue/church_after_reveal_door_blocked.dialogue:10 | recorded as yours (hand-made), to confirm | both |
| R1.84 | `Alithia Undersen: Everyone’s attention is slowly drawn onto me.` | dialogue/church_after_reveal_door_blocked.dialogue:11 | recorded as yours (hand-made), to confirm | both |
| R1.85 | `enfina: “I just want you all to be okay...”` | dialogue/church_after_reveal_door_blocked.dialogue:12 | recorded as yours (hand-made), to confirm | both |
| R1.86 | `Alithia Undersen: I raise my hand as some of the monks start getting wary and discussing if they should take me off the stage.` | dialogue/church_after_reveal_door_blocked.dialogue:13 | recorded as yours (hand-made), to confirm | both |
| R1.87 | `Cyrus Rowe: “You are so very petty, do you know that?”` | dialogue/church_after_reveal_door_blocked.dialogue:14 | recorded as yours (hand-made), to confirm | both |
| R1.88 | `Alithia Undersen: I release my other hand. The wooden platform responds with several thuds as it rolls onto it before stopping. The only object that can bring an ending to all of this.` | dialogue/church_after_reveal_door_blocked.dialogue:15 | recorded as yours (hand-made), to confirm | both |
| R1.89 | `Alithia Undersen: The die is cast.` | dialogue/church_after_reveal_door_blocked.dialogue:16 | recorded as yours (hand-made), to confirm | both |
| R1.90 | `Alithia Undersen: The cloud is still in my way.` | dialogue/church_after_reveal_door_blocked.dialogue:19 | recorded as yours (hand-made), to confirm | both |
| R1.91 | `elif:` | dialogue/church_after_reveal_door_blocked.dialogue:20 | recorded as yours (hand-made), to confirm | both |
| R1.92 | `Alithia Undersen: There it is again. That cloud that makes me unable to take a single step.` | dialogue/church_after_reveal_door_blocked.dialogue:22 | recorded as yours (hand-made), to confirm | both |
| R1.93 | `Alithia Undersen: I'll just need to find a way to clear it up. Somehow.` | dialogue/church_after_reveal_door_blocked.dialogue:23 | recorded as yours (hand-made), to confirm | both |

Yours:

### `dialogue/church_after_reveal_enfina.dialogue`

| # | Now | Where | Who | Build |
|---|---|---|---|---|
| R1.94 | `enfina: I'm sorry for only listening. I do not know what to say. But I can stay here and listen. If that helps you.` | dialogue/church_after_reveal_enfina.dialogue:2 | recorded as yours (hand-made), to confirm | both |
| R1.95 | `enfina: There is no use trying to count the value of anyone’s soul. And yet these hands have taken lives. In the end there are some situations that do not have an answer and still demand for one. I believe you can never be wrong no matter which answer you choose.` | dialogue/church_after_reveal_enfina.dialogue:3 | recorded as yours (hand-made), to confirm | both |
| R1.96 | `Alithia Undersen: It isn’t as simple as that... It is not enough to just not be in the wrong.` | dialogue/church_after_reveal_enfina.dialogue:4 | recorded as yours (hand-made), to confirm | both |
| R1.97 | `Alithia Undersen: Thank you though. Still, how do you manage to hang around Cyrus so much and still not pick up how to talk more?` | dialogue/church_after_reveal_enfina.dialogue:5 | recorded as yours (hand-made), to confirm | both |

Yours:

### `dialogue/church_after_reveal_finale.dialogue`

| # | Now | Where | Who | Build |
|---|---|---|---|---|
| R1.98 | `Alithia Undersen: You’re right, mister Asker. This is an answer only I can give to myself.` | dialogue/church_after_reveal_finale.dialogue:2 | recorded as yours (hand-made), to confirm | both |
| R1.99 | `Alithia Undersen: We’ve... lost too many. Our very goals have been shattered.` | dialogue/church_after_reveal_finale.dialogue:3 | recorded as yours (hand-made), to confirm | both |
| R1.100 | `Alithia Undersen: This is the end. The messengers have already found the truth.` | dialogue/church_after_reveal_finale.dialogue:4 | recorded as yours (hand-made), to confirm | both |
| R1.101 | `Alithia Undersen: And I’ll be the one to finish it after all has been done. Holding the truth, only I can uphold the final act to my standards.` | dialogue/church_after_reveal_finale.dialogue:5 | recorded as yours (hand-made), to confirm | both |
| R1.102 | `Alithia Undersen: Everyone is gathered around the small village. I walk on the village center, up the elevated platform that exists there.` | dialogue/church_after_reveal_finale.dialogue:6 | recorded as yours (hand-made), to confirm | both |
| R1.103 | `prometheus: “I cannot refute any of these...”` | dialogue/church_after_reveal_finale.dialogue:7 | recorded as yours (hand-made), to confirm | both |
| R1.104 | `Alithia Undersen: Everyone’s attention is slowly drawn onto me.` | dialogue/church_after_reveal_finale.dialogue:8 | recorded as yours (hand-made), to confirm | both |
| R1.105 | `enfina: “I just want you all to be okay...”` | dialogue/church_after_reveal_finale.dialogue:9 | recorded as yours (hand-made), to confirm | both |
| R1.106 | `Alithia Undersen: I raise my hand as some of the monks start getting wary and discussing if they should take me off the stage.` | dialogue/church_after_reveal_finale.dialogue:10 | recorded as yours (hand-made), to confirm | both |
| R1.107 | `Cyrus Rowe: “You are so very petty, do you know that?”` | dialogue/church_after_reveal_finale.dialogue:11 | recorded as yours (hand-made), to confirm | both |
| R1.108 | `Alithia Undersen: I release my other hand. The wooden platform responds with several thuds as it rolls onto it before stopping. The only object that can bring an ending to all of this.` | dialogue/church_after_reveal_finale.dialogue:12 | recorded as yours (hand-made), to confirm | both |
| R1.109 | `Alithia Undersen: The die is cast.` | dialogue/church_after_reveal_finale.dialogue:13 | recorded as yours (hand-made), to confirm | both |

Yours:

### `dialogue/church_after_reveal_prometheus.dialogue`

| # | Now | Where | Who | Build |
|---|---|---|---|---|
| R1.110 | `Prometheus Iliopoulos: Well, I can't exactly come up with a wise idiom that would pick you up from the slumps, but I definetely can share a drink with you. Haha, this is only half an excuse to drink.` | dialogue/church_after_reveal_prometheus.dialogue:2 | recorded as yours (hand-made), to confirm | both |
| R1.111 | `Prometheus Iliopoulos: No, there is no doubting it... This truly is the Divine. Their conclusions and reasonings... are so flawless.` | dialogue/church_after_reveal_prometheus.dialogue:3 | recorded as yours (hand-made), to confirm | both |
| R1.112 | `Alithia Undersen: You damn alcoholic. You can't even move on from the past.` | dialogue/church_after_reveal_prometheus.dialogue:4 | recorded as yours (hand-made), to confirm | both |
| R1.113 | `Alithia Undersen: And yet... you found beauty in remembering. You accepted the pain and allowed yourself to hold onto it.` | dialogue/church_after_reveal_prometheus.dialogue:5 | recorded as yours (hand-made), to confirm | both |

Yours:

### `dialogue/clues_demo.dialogue`

| # | Now | Where | Who | Build |
|---|---|---|---|---|
| R1.114 | `Captain Vell: You have what you came for. Now get out of my office.` | dialogue/clues_demo.dialogue:3 | mine | playtest |
| R1.115 | `Captain Vell: The quartermaster's office is closed. What do you want?` | dialogue/clues_demo.dialogue:5 | mine | playtest |
| R1.116 | `(an answer) Ask about the lamp oil` | dialogue/clues_demo.dialogue:6 | mine | playtest |
| R1.117 | `Captain Vell: Thirty crates came in this month. Same as every month.` | dialogue/clues_demo.dialogue:7 | mine | playtest |
| R1.118 | `(an answer) Show him something` | dialogue/clues_demo.dialogue:10 | mine | playtest |
| R1.119 | `Captain Vell: ...Where did you get that?` | dialogue/clues_demo.dialogue:13 | mine | playtest |
| R1.120 | `Captain Vell: Fine. Ten crates. They go out by the ditch, and they buy a great deal of silence. Keep yours, and I'll keep mine.` | dialogue/clues_demo.dialogue:14 | mine | playtest |
| R1.121 | `Captain Vell: That's my seal. That's - you can't prove I put it there.` | dialogue/clues_demo.dialogue:17 | mine | playtest |
| R1.122 | `Cyrus Rowe: I don't have to. Everyone in this camp knows your seal.` | dialogue/clues_demo.dialogue:18 | mine | playtest |
| R1.123 | `Captain Vell: ...Ten crates. By the ditch. Now put that away.` | dialogue/clues_demo.dialogue:19 | mine | playtest |
| R1.124 | `Captain Vell: Well? I haven't got all day.` | dialogue/clues_demo.dialogue:22 | mine | playtest |
| R1.125 | `Captain Vell: And what is that supposed to prove?` | dialogue/clues_demo.dialogue:24 | mine | playtest |

Yours:

### `dialogue/cyrus_intro.dialogue`

| # | Now | Where | Who | Build |
|---|---|---|---|---|
| R1.126 | `Cyrus Rowe: Ah... The bells are ringing. I guess it’s about time for the Accolade.` | dialogue/cyrus_intro.dialogue:3 | recorded as yours (hand-made), to confirm | both |
| R1.127 | `Cyrus Rowe: It appears it’s a tale beyond time. Even the eldest don’t remember when the Dome came to be. Only that the sky used to look more beautiful, more... detailed.` | dialogue/cyrus_intro.dialogue:4 | recorded as yours (hand-made), to confirm | both |
| R1.128 | `Cyrus Rowe: It’s been around 30 years that the sky has become pixelated. And of course the governments don’t exactly give us a clear answer. Thankfully the Divine does a better job at it.` | dialogue/cyrus_intro.dialogue:5 | recorded as yours (hand-made), to confirm | both |
| R1.129 | `Cyrus Rowe: “The world is in danger. The Dome is there to protect you. But you will not need its protection forever. The Great Propagation will happen.”` | dialogue/cyrus_intro.dialogue:6 | recorded as yours (hand-made), to confirm | both |
| R1.130 | `Cyrus Rowe: Or at least that’s what a prophet said. Was it several?` | dialogue/cyrus_intro.dialogue:7 | recorded as yours (hand-made), to confirm | both |
| R1.131 | `Cyrus Rowe: Right, the Prophecy Miracle, when several prophets said the same words at the exact same time throughout the entire Dome.` | dialogue/cyrus_intro.dialogue:8 | recorded as yours (hand-made), to confirm | both |
| R1.132 | `Cyrus Rowe: Its name does it justice. They all replied with the exact same answers to everyone who would ask them. Questions asked in the north would be answered by prophets from all across the dome at the same time.` | dialogue/cyrus_intro.dialogue:9 | recorded as yours (hand-made), to confirm | both |
| R1.133 | `Cyrus Rowe: And thus, even if the Divine sometimes guides in ways that oppose the governments, they can’t stop It, as the people trust It.` | dialogue/cyrus_intro.dialogue:10 | recorded as yours (hand-made), to confirm | both |
| R1.134 | `Cyrus Rowe: So, what? You may ask. There is a giant entity that just hovers everyone’s heads and controls the world?` | dialogue/cyrus_intro.dialogue:11 | recorded as yours (hand-made), to confirm | both |
| R1.135 | `Cyrus Rowe: The answer is, not exactly. And that’s why those bells ring right now.` | dialogue/cyrus_intro.dialogue:12 | recorded as yours (hand-made), to confirm | both |
| R1.136 | `Cyrus Rowe: The Hero has been declared. A young pure man of virtue, ready to lead his party under the direct guidance of the Divine.` | dialogue/cyrus_intro.dialogue:13 | recorded as yours (hand-made), to confirm | both |
| R1.137 | `Cyrus Rowe: That’s for who the Accolade is. Pretty big and important as you can guess. Almost everyone from around the Dome is here to observe it.` | dialogue/cyrus_intro.dialogue:14 | recorded as yours (hand-made), to confirm | both |
| R1.138 | `Cyrus Rowe: ... Almost everyone.` | dialogue/cyrus_intro.dialogue:15 | recorded as yours (hand-made), to confirm | both |
| R1.139 | `Cyrus Rowe: Some others instead... even though they could be basking in the glory of the moment... Have to run through the sewage...!` | dialogue/cyrus_intro.dialogue:17 | recorded as yours (hand-made), to confirm | both |
| R1.140 | `Cyrus Rowe: It appears she lost me for now. I should have time to proceed carefully instead of continuing rushign on.` | dialogue/cyrus_intro.dialogue:18 | recorded as yours (hand-made), to confirm | both |
| R1.141 | `Cyrus Rowe: ... This place is much quieter than usual.` | dialogue/cyrus_intro.dialogue:19 | recorded as yours (hand-made), to confirm | both |

Yours:

### `dialogue/demo_stealth.dialogue`

| # | Now | Where | Who | Build |
|---|---|---|---|---|
| R1.142 | `Cyrus Rowe: A guard's locker, left open. Careless of them.` | dialogue/demo_stealth.dialogue:2 | can't tell (there by 2026-09-27) | playtest |
| R1.143 | `Cyrus Rowe: Priest robes... and something that goes bang. Both could come in handy.` | dialogue/demo_stealth.dialogue:6 | can't tell (there by 2026-09-27) | playtest |
| R1.144 | `Cyrus Rowe: The Priest on the north corridor will know his own robes, though. Best keep these for the others.` | dialogue/demo_stealth.dialogue:7 | can't tell (there by 2026-09-27) | playtest |
| R1.145 | `Cyrus Rowe: And the captain's missing signet, tucked under a boot. Somebody is in trouble... or could be.` | dialogue/demo_stealth.dialogue:8 | mine | playtest |
| R1.146 | `Cyrus Rowe: The far end of the lab, and not a single alarm. That's how it's done.` | dialogue/demo_stealth.dialogue:12 | can't tell (there by 2026-09-27) | playtest |
| R1.147 | `Cyrus Rowe: A few coins, and a cure potion. They won't miss it.` | dialogue/demo_stealth.dialogue:16 | can't tell (there by 2026-09-27) | playtest |
| R1.148 | `Barbarian: Father. Bit late for a blessing, isn't it?` | dialogue/demo_stealth.dialogue:21 | mine | playtest |
| R1.149 | `(an answer) "The captain wants you on the north corridor. Now."` | dialogue/demo_stealth.dialogue:22 | mine | playtest |
| R1.150 | `Barbarian: Again? Fine. Keep an eye on things here, would you?` | dialogue/demo_stealth.dialogue:23 | mine | playtest |
| R1.151 | `(an answer) "Remind me - who walks the long hall tonight?"` | dialogue/demo_stealth.dialogue:25 | mine | playtest |
| R1.152 | `Barbarian: Same as always. West end to the east end and back, slow as you like.` | dialogue/demo_stealth.dialogue:26 | mine | playtest |
| R1.153 | `(an answer) "I was sent for your keys."` | dialogue/demo_stealth.dialogue:28 | mine | playtest |
| R1.154 | `Barbarian: Again? Bring them back this time.` | dialogue/demo_stealth.dialogue:29 | mine | playtest |
| R1.155 | `(an answer) "Carry on, my son."` | dialogue/demo_stealth.dialogue:31 | mine | playtest |

Yours:

### `dialogue/intro_sewer_after_encounter.dialogue`

| # | Now | Where | Who | Build |
|---|---|---|---|---|
| R1.156 | `Cyrus Rowe: Evacuate them! Now that you have the chance!` | dialogue/intro_sewer_after_encounter.dialogue:2 | recorded as yours (hand-made), to confirm | both |
| R1.157 | `Enfina Moonwish: Watch out!` | dialogue/intro_sewer_after_encounter.dialogue:3 | recorded as yours (hand-made), to confirm | both |
| R1.158 | `Cyrus Rowe: (I've heard about it a lot. I knew of its existence. I also knew it was contained.)` | dialogue/intro_sewer_after_encounter.dialogue:5 | recorded as yours (hand-made), to confirm | both |
| R1.159 | `Cyrus Rowe: (So why is it here now? It who hungers endlessly. It which corrupts everything in its path.)` | dialogue/intro_sewer_after_encounter.dialogue:6 | recorded as yours (hand-made), to confirm | both |
| R1.160 | `Cyrus Rowe: (The Wolf.)` | dialogue/intro_sewer_after_encounter.dialogue:7 | recorded as yours (hand-made), to confirm | both |

Yours:

### `dialogue/intro_sewer_before_encounter.dialogue`

| # | Now | Where | Who | Build |
|---|---|---|---|---|
| R1.161 | `Cyrus Rowe: It isn't just quiet. There is no echo.` | dialogue/intro_sewer_before_encounter.dialogue:4 | recorded as yours (hand-made), to confirm | both |
| R1.162 | `Cyrus Rowe: How is this...? Wait, but I hear some people-` | dialogue/intro_sewer_before_encounter.dialogue:5 | recorded as yours (hand-made), to confirm | both |
| R1.163 | `Cyrus Rowe: D-didn't expect to meet you here!` | dialogue/intro_sewer_before_encounter.dialogue:8 | recorded as yours (hand-made), to confirm | both |
| R1.164 | `Enfina Moonwish: You mongrel! Return the relic you stole!` | dialogue/intro_sewer_before_encounter.dialogue:10 | recorded as yours (hand-made), to confirm | both |
| R1.165 | `Cyrus Rowe: Now, that'd just kill the fun, don't you think?` | dialogue/intro_sewer_before_encounter.dialogue:11 | recorded as yours (hand-made), to confirm | both |
| R1.166 | `Enfina Moonwish: You... Ugh. I don't have time for this.` | dialogue/intro_sewer_before_encounter.dialogue:12 | recorded as yours (hand-made), to confirm | both |
| R1.167 | `Cyrus Rowe: What was that sound...?` | dialogue/intro_sewer_before_encounter.dialogue:13 | recorded as yours (hand-made), to confirm | both |
| R1.168 | `Enfina Moonwish: Just get out of my way, Cyrus. I don't have time for this.` | dialogue/intro_sewer_before_encounter.dialogue:14 | recorded as yours (hand-made), to confirm | both |
| R1.169 | `Cyrus Rowe: You're protecting the sewer residents, aren't you?` | dialogue/intro_sewer_before_encounter.dialogue:16 | recorded as yours (hand-made), to confirm | both |
| R1.170 | `Enfina Moonwish: Try anything funny and you'll lose more than just an arm.` | dialogue/intro_sewer_before_encounter.dialogue:17 | recorded as yours (hand-made), to confirm | both |
| R1.171 | `Cyrus Rowe: What are those things?!` | dialogue/intro_sewer_before_encounter.dialogue:18 | recorded as yours (hand-made), to confirm | both |
| R1.172 | `Cyrus Rowe: Wait, those... body parts. Those mangled faces. The bloodied skin as fractured bone goes through the skin...` | dialogue/intro_sewer_before_encounter.dialogue:19 | recorded as yours (hand-made), to confirm | both |
| R1.173 | `Enfina Moonwish: You don't need to narrate it!` | dialogue/intro_sewer_before_encounter.dialogue:20 | recorded as yours (hand-made), to confirm | both |
| R1.174 | `Cyrus Rowe: I-I recognise those faces... That's... Ah...` | dialogue/intro_sewer_before_encounter.dialogue:21 | recorded as yours (hand-made), to confirm | both |
| R1.175 | `Cyrus Rowe: This isn't the Wolf's work. Whose is it then?!` | dialogue/intro_sewer_before_encounter.dialogue:22 | recorded as yours (hand-made), to confirm | both |
| R1.176 | `Enfina Moonwish: Why are you still standing here?` | dialogue/intro_sewer_before_encounter.dialogue:23 | recorded as yours (hand-made), to confirm | both |
| R1.177 | `Enfina Moonwish: ... This won't help your case, you know.` | dialogue/intro_sewer_before_encounter.dialogue:25 | recorded as yours (hand-made), to confirm | both |
| R1.178 | `Cyrus Rowe: Never counted on it.` | dialogue/intro_sewer_before_encounter.dialogue:26 | recorded as yours (hand-made), to confirm | both |

Yours:

### `dialogue/intro_sewer_guard_loot.dialogue`

| # | Now | Where | Who | Build |
|---|---|---|---|---|
| R1.179 | `Cyrus Rowe: Hm?` | dialogue/intro_sewer_guard_loot.dialogue:2 | recorded as yours (hand-made), to confirm | both |
| R1.180 | `Cyrus Rowe: Guards have gone through here. They seem to have been rampaging through their belongings for something. Assuming from the blood in the area, someone got hurt.` | dialogue/intro_sewer_guard_loot.dialogue:3 | recorded as yours (hand-made), to confirm | both |
| R1.181 | `Cyrus Rowe: What kind of thug did they come across that was able to wound them? The others should be located elsewhere right now for a different mission.` | dialogue/intro_sewer_guard_loot.dialogue:4 | recorded as yours (hand-made), to confirm | both |
| R1.182 | `Cyrus Rowe: ... Hm? These fools haven’t even used some of these!` | dialogue/intro_sewer_guard_loot.dialogue:5 | recorded as yours (hand-made), to confirm | both |
| R1.183 | `Cyrus Rowe: Now, how could I ever leave something so useful just laying around like that? It would be such a huge waste~.` | dialogue/intro_sewer_guard_loot.dialogue:6 | recorded as yours (hand-made), to confirm | both |

Yours:

### `dialogue/intro_sewer_homeless_beds.dialogue`

| # | Now | Where | Who | Build |
|---|---|---|---|---|
| R1.184 | `Cyrus Rowe: ... To have to make your homes here. Abandoned by society and family, whether by choice or not.` | dialogue/intro_sewer_homeless_beds.dialogue:2 | recorded as yours (hand-made), to confirm | both |
| R1.185 | `Cyrus Rowe: I guess even the Divine is too busy handling other matters to assist these people. Well they should count their lucky stars that I happen to pass by.` | dialogue/intro_sewer_homeless_beds.dialogue:3 | recorded as yours (hand-made), to confirm | both |
| R1.186 | `Cyrus Rowe: Here. That should keep you fed for a few more days.` | dialogue/intro_sewer_homeless_beds.dialogue:4 | recorded as yours (hand-made), to confirm | both |
| R1.187 | `Cyrus Rowe: ... Wherever you may be.` | dialogue/intro_sewer_homeless_beds.dialogue:5 | recorded as yours (hand-made), to confirm | both |
| R1.188 | `Cyrus Rowe: They can't be the reason the guards are wounded... But I can't hear them nearby. They wouldn't just walk away during the heightened security due to the accolade.` | dialogue/intro_sewer_homeless_beds.dialogue:6 | recorded as yours (hand-made), to confirm | both |

Yours:

### `dialogue/intro_sewer_idol_accident.dialogue`

| # | Now | Where | Who | Build |
|---|---|---|---|---|
| R1.189 | `Cyrus Rowe: Hah, I remember this. It’s when that old man Carl attempted to utilise his Idol by learning from a book he stole off a scholar.` | dialogue/intro_sewer_idol_accident.dialogue:2 | recorded as yours (hand-made), to confirm | both |
| R1.190 | `Cyrus Rowe: That stuff is way too hard and need proper equipment to safely wield. Gotta give it to him though, not everyone has an Idol to use in the first place. And it’s very difficult to just learn.` | dialogue/intro_sewer_idol_accident.dialogue:3 | recorded as yours (hand-made), to confirm | both |
| R1.191 | `Cyrus Rowe: Idols... Such an intriguing mystery. Stories talk about when Yaldabaoth descended from the skies way before the Dome and bestowed upon us Their Gift.` | dialogue/intro_sewer_idol_accident.dialogue:4 | recorded as yours (hand-made), to confirm | both |
| R1.192 | `Cyrus Rowe: A whole new science derived by them, Idology. Hah, apparently people used to think quantum physics are enough to make one go insane. Must have been good times.` | dialogue/intro_sewer_idol_accident.dialogue:5 | recorded as yours (hand-made), to confirm | both |

Yours:

### `dialogue/lab_hired_blades_after.dialogue`

| # | Now | Where | Who | Build |
|---|---|---|---|---|
| R1.193 | `Cyrus Rowe: Nobody left to ask, and somebody ran to tell their friends. Let's not be here when they come.` | dialogue/lab_hired_blades_after.dialogue:4 | mine | both |
| R1.194 | `Enfina Moonwish: Nobody left to ask. Let's keep moving.` | dialogue/lab_hired_blades_after.dialogue:6 | mine | both |
| R1.195 | `Enfina Moonwish: <Campaign.taken_alive()> of them still breathing. Well?` | dialogue/lab_hired_blades_after.dialogue:8 | mine | both |
| R1.196 | `Cyrus Rowe: And one of the archers got clean away. They'll be back, and not alone.` | dialogue/lab_hired_blades_after.dialogue:10 | mine | both |
| R1.197 | `(an answer) Ask a sellsword who paid them` | dialogue/lab_hired_blades_after.dialogue:14 | mine | both |
| R1.198 | `Sellsword: All right, all right! It's all in the contract. Paid in advance.` | dialogue/lab_hired_blades_after.dialogue:15 | mine | both |
| R1.199 | `(an answer) Ask an archer where they stashed their pay` | dialogue/lab_hired_blades_after.dialogue:18 | mine | both |
| R1.200 | `Hired Bow: Under the loose stone by the stair. Take it - it's no good to me now.` | dialogue/lab_hired_blades_after.dialogue:19 | mine | both |
| R1.201 | `(an answer) Ask the champion what it was fighting for` | dialogue/lab_hired_blades_after.dialogue:22 | mine | both |
| R1.202 | `Pit Champion: The principle of it. I told you.` | dialogue/lab_hired_blades_after.dialogue:23 | mine | both |
| R1.203 | `(an answer) Let them all go` | dialogue/lab_hired_blades_after.dialogue:26 | mine | both |
| R1.204 | `Alithia Undersen: Go home. Find honest work.` | dialogue/lab_hired_blades_after.dialogue:27 | mine | both |
| R1.205 | `(an answer) Hand them all to the watch` | dialogue/lab_hired_blades_after.dialogue:29 | mine | both |
| R1.206 | `Prometheus Iliopoulos: The watch can have them.` | dialogue/lab_hired_blades_after.dialogue:30 | mine | both |
| R1.207 | `(an answer) Let the sellswords go, and hand the rest over` | dialogue/lab_hired_blades_after.dialogue:32 | mine | both |
| R1.208 | `Alithia Undersen: You were only paid. Go.` | dialogue/lab_hired_blades_after.dialogue:33 | mine | both |
| R1.209 | `Prometheus Iliopoulos: The rest of you, with us.` | dialogue/lab_hired_blades_after.dialogue:35 | mine | both |

Yours:

### `dialogue/lab_hired_blades_parley.dialogue`

| # | Now | Where | Who | Build |
|---|---|---|---|---|
| R1.210 | `Pit Champion: That's far enough. Nobody walks past me.` | dialogue/lab_hired_blades_parley.dialogue:2 | mine | both |
| R1.211 | `Enfina Moonwish: We have no quarrel with sellswords.` | dialogue/lab_hired_blades_parley.dialogue:3 | mine | both |
| R1.212 | `Pit Champion: You do now. We've been paid.` | dialogue/lab_hired_blades_parley.dialogue:4 | mine | both |
| R1.213 | `(an answer) "Paid to die. Read your own contract."` | dialogue/lab_hired_blades_parley.dialogue:5 | mine | both |
| R1.214 | `Cyrus Rowe: Your paymaster wrote in the margin that he isn't expecting any of you back.` | dialogue/lab_hired_blades_parley.dialogue:6 | mine | both |
| R1.215 | `Pit Champion: ... Show me.` | dialogue/lab_hired_blades_parley.dialogue:7 | mine | both |
| R1.216 | `Pit Champion: Fine. Anyone who wants to live, go. I'm staying. It's the principle of it.` | dialogue/lab_hired_blades_parley.dialogue:8 | mine | both |
| R1.217 | `(an answer) "Here is more than he would ever pay you. Go home."` | dialogue/lab_hired_blades_parley.dialogue:12 | mine | both |
| R1.218 | `Pit Champion: More than he'd pay, and nobody dies for it. That's the first sensible thing anyone's said all week.` | dialogue/lab_hired_blades_parley.dialogue:13 | mine | both |
| R1.219 | `(an answer) Pay the archers to look the other way` | dialogue/lab_hired_blades_parley.dialogue:16 | mine | both |
| R1.220 | `Cyrus Rowe: You, with the bow. How much for you to be somewhere else?` | dialogue/lab_hired_blades_parley.dialogue:17 | mine | both |
| R1.221 | `Pit Champion: Cowards. Fine - there's more for the rest of us.` | dialogue/lab_hired_blades_parley.dialogue:19 | mine | both |
| R1.222 | `(an answer) Pay a sellsword to change sides` | dialogue/lab_hired_blades_parley.dialogue:21 | mine | both |
| R1.223 | `Cyrus Rowe: Double what you're getting, for the one who swings at him instead.` | dialogue/lab_hired_blades_parley.dialogue:22 | mine | both |
| R1.224 | `Pit Champion: Traitor! You'll go first.` | dialogue/lab_hired_blades_parley.dialogue:24 | mine | both |
| R1.225 | `(an answer) Keep him talking while Cyrus circles round` | dialogue/lab_hired_blades_parley.dialogue:26 | mine | both |
| R1.226 | `Enfina Moonwish: Tell me about this contract of yours, then.` | dialogue/lab_hired_blades_parley.dialogue:27 | mine | both |
| R1.227 | `Pit Champion: What's to tell? We were - wait, where's the other one-` | dialogue/lab_hired_blades_parley.dialogue:28 | mine | both |
| R1.228 | `(an answer) "Then we fight."` | dialogue/lab_hired_blades_parley.dialogue:31 | mine | both |
| R1.229 | `(an answer) Back away for now` | dialogue/lab_hired_blades_parley.dialogue:33 | mine | both |

Yours:

### `dialogue/lab_prometheus_encounter.dialogue`

| # | Now | Where | Who | Build |
|---|---|---|---|---|
| R1.230 | `Alithia Undersen: ... Hold on.` | dialogue/lab_prometheus_encounter.dialogue:3 | can't tell | both |
| R1.231 | `Cyrus Rowe: Something the matter?` | dialogue/lab_prometheus_encounter.dialogue:4 | can't tell | both |
| R1.232 | `Alithia Undersen: I can hear creatures hiding ahead. If we are to proceed, we should proceed with caution.` | dialogue/lab_prometheus_encounter.dialogue:5 | can't tell | both |
| R1.233 | `Alithia Undersen: So, do we?` | dialogue/lab_prometheus_encounter.dialogue:6 | can't tell | both |
| R1.234 | `(an answer) We're ready` | dialogue/lab_prometheus_encounter.dialogue:7 | can't tell | both |
| R1.235 | `Prometheus Iliopoulos: I'm personally ready.` | dialogue/lab_prometheus_encounter.dialogue:8 | can't tell | both |
| R1.236 | `Enfina Moonwish: Allow me to take the lead. If needed, I'll carve a path ahead.` | dialogue/lab_prometheus_encounter.dialogue:9 | can't tell | both |
| R1.237 | `(an answer) Let's check the previous area a bit more first` | dialogue/lab_prometheus_encounter.dialogue:11 | can't tell | both |
| R1.238 | `Prometheus Iliopoulos: Let's make sure we didn't miss anything behind us first. If we alert the place, we cannot be sure we can head back.` | dialogue/lab_prometheus_encounter.dialogue:12 | can't tell | both |
| R1.239 | `Alithia Moonwish: Good thinking.` | dialogue/lab_prometheus_encounter.dialogue:13 | can't tell | both |

Yours:

### `dialogue/lab_prometheus_lore.dialogue`

| # | Now | Where | Who | Build |
|---|---|---|---|---|
| R1.240 | `Prometheus Iliopoulos: Oh... That’s an interesting book.` | dialogue/lab_prometheus_lore.dialogue:2 | can't tell | both |
| R1.241 | `Alithia Undersen: Oh? What is it about?` | dialogue/lab_prometheus_lore.dialogue:4 | can't tell | both |
| R1.242 | `Prometheus Iliopoulos: It’s on Idology, specifically the interconnection between gates, their names and the results.` | dialogue/lab_prometheus_lore.dialogue:6 | can't tell | both |
| R1.243 | `Prometheus Iliopoulos: You see, Yaldabaoth is a very ancient entity. And there are no actual records within the Dome that can point to its existence. Yet if we name Yaldabaoth whoever gave us the Gift of Idolatry, it definetely exist.` | dialogue/lab_prometheus_lore.dialogue:8 | can't tell | both |
| R1.244 | `Prometheus Iliopoulos: However, the sequences and Idology parameters differ a lot between idols that use the Gate of Yaldabaoth, from the Gift itself.` | dialogue/lab_prometheus_lore.dialogue:10 | can't tell | both |
| R1.245 | `Prometheus Iliopoulos: The gift itself i-` | dialogue/lab_prometheus_lore.dialogue:12 | can't tell | both |
| R1.246 | `Cyrus Rowe: Bah, they’ll figure us out by the time you finish and I wouldn’t have understood anything! Human language please!` | dialogue/lab_prometheus_lore.dialogue:14 | can't tell | both |
| R1.247 | `Prometheus Iliopoulos: ... Is good book.` | dialogue/lab_prometheus_lore.dialogue:16 | can't tell | both |
| R1.248 | `Cyrus Rowe: Ohhh.` | dialogue/lab_prometheus_lore.dialogue:18 | can't tell | both |
| R1.249 | `Alithia Undersen: He really only understands caveman language.` | dialogue/lab_prometheus_lore.dialogue:20 | can't tell | both |

Yours:

### `dialogue/lab_prometheus_pain.dialogue`

| # | Now | Where | Who | Build |
|---|---|---|---|---|
| R1.250 | `Alithia Undersen: Are you alright?` | dialogue/lab_prometheus_pain.dialogue:4 | can't tell | both |
| R1.251 | `Prometheus Iliopoulos: I... Yeah. It’s nothing.` | dialogue/lab_prometheus_pain.dialogue:6 | can't tell | both |
| R1.252 | `Cyrus Rowe: But you seem to remember what is the thing in the barrel.` | dialogue/lab_prometheus_pain.dialogue:8 | can't tell | both |
| R1.253 | `Prometheus Iliopoulos: I, well, uh...` | dialogue/lab_prometheus_pain.dialogue:10 | can't tell | both |
| R1.254 | `Alithia Undersen: Well, if Prometheus says it’s of no importance, then it’s of no importance.` | dialogue/lab_prometheus_pain.dialogue:12 | can't tell | both |
| R1.255 | `Cyrus Rowe: Ah, sorry.` | dialogue/lab_prometheus_pain.dialogue:14 | can't tell | both |
| R1.256 | `Prometheus Iliopoulos: Haha, thank you. Don’t worry, I just remembered I need to restock on some drinks on the way back.` | dialogue/lab_prometheus_pain.dialogue:16 | can't tell | both |

Yours:

### `dialogue/lab_prometheus_sell.dialogue`

| # | Now | Where | Who | Build |
|---|---|---|---|---|
| R1.257 | `Cyrus Rowe: Woah, that looks complicated. Hey, Prometheus, is there some part of it we can take and sell for a lot?` | dialogue/lab_prometheus_sell.dialogue:2 | can't tell | both |
| R1.258 | `Prometheus Iliopoulos: Are you crazy? Now you’re just being ridiculous, Cyrus.` | dialogue/lab_prometheus_sell.dialogue:4 | can't tell | both |
| R1.259 | `Alithia Undersen: Thank you!` | dialogue/lab_prometheus_sell.dialogue:5 | can't tell | both |
| R1.260 | `Prometheus Iliopoulos: Almost half of those small parts over there would obviously sell for a fortune.` | dialogue/lab_prometheus_sell.dialogue:7 | can't tell | both |
| R1.261 | `Alithia Undersen: Wha- Are you both for real right now?! This isn’t the reason we are here!` | dialogue/lab_prometheus_sell.dialogue:9 | can't tell | both |
| R1.262 | `Enfina Moownish: Yeah.` | dialogue/lab_prometheus_sell.dialogue:11 | can't tell | both |
| R1.263 | `Enfina Moonwish: We could come back later.` | dialogue/lab_prometheus_sell.dialogue:13 | can't tell | both |
| R1.264 | `Alithia Undersen: Aren’t you a city guard?!` | dialogue/lab_prometheus_sell.dialogue:15 | can't tell | both |
| R1.265 | `Enfina Moonwish: Eh, no law really protects the unlawful.` | dialogue/lab_prometheus_sell.dialogue:17 | can't tell | both |
| R1.266 | `Cyrus Rowe: As you guys were talking, I found supplies! Here, have some.` | dialogue/lab_prometheus_sell.dialogue:21 | can't tell | both |
| R1.267 | `Prometheus Iliopoulos: Efficient as ever.` | dialogue/lab_prometheus_sell.dialogue:23 | can't tell | both |

Yours:

### `dialogue/lab_sellsword_contract.dialogue`

| # | Now | Where | Who | Build |
|---|---|---|---|---|
| R1.268 | `Cyrus Rowe: Papers on a crate. A contract... for hired swords. Paid in advance.` | dialogue/lab_sellsword_contract.dialogue:2 | mine | both |
| R1.269 | `Cyrus Rowe: Hang on - there's a wire on the lid-` | dialogue/lab_sellsword_contract.dialogue:3 | mine | both |
| R1.270 | `Cyrus Rowe: Ha! Missed me. Whoever set that was expecting company.` | dialogue/lab_sellsword_contract.dialogue:6 | mine | both |
| R1.271 | `Cyrus Rowe: Ow. That one found me.` | dialogue/lab_sellsword_contract.dialogue:8 | mine | both |
| R1.272 | `Prometheus Iliopoulos: Read the note in the margin. "Do not expect any of them back."` | dialogue/lab_sellsword_contract.dialogue:10 | mine | both |
| R1.273 | `Cyrus Rowe: Whoever paid them means them to die here. I wonder if they know.` | dialogue/lab_sellsword_contract.dialogue:11 | mine | both |
| R1.274 | `Cyrus Rowe: And a purse beside it - their advance, not collected yet. They will not be needing it.` | dialogue/lab_sellsword_contract.dialogue:13 | mine | both |

Yours:

### `dialogue/light_stage.dialogue`

| # | Now | Where | Who | Build |
|---|---|---|---|---|
| R1.275 | `Sundial: <Campaign.clock_text()> on day <Campaign.day_number()>. <Campaign.date_text()>. The weather: <Campaign.weather_today()>.` | dialogue/light_stage.dialogue:2 | mine | playtest |
| R1.276 | `(an answer) Look at the calendar (the days, their weather, the moon)` | dialogue/light_stage.dialogue:3 | mine | playtest |
| R1.277 | `(an answer) Have a weather now (every one there is)` | dialogue/light_stage.dialogue:5 | mine | playtest |
| R1.278 | `(an answer) Go round every weather, four seconds each` | dialogue/light_stage.dialogue:7 | mine | playtest |
| R1.279 | `(an answer) Watch a whole day go round (twelve seconds)` | dialogue/light_stage.dialogue:11 | mine | playtest |
| R1.280 | `(an answer) Watch eight hours go by (five seconds)` | dialogue/light_stage.dialogue:13 | mine | playtest |
| R1.281 | `(an answer) Watch three days go by (nine seconds)` | dialogue/light_stage.dialogue:15 | mine | playtest |
| R1.282 | `(an answer) Cut to a time of day` | dialogue/light_stage.dialogue:17 | mine | playtest |
| R1.283 | `(an answer) Cut three days on` | dialogue/light_stage.dialogue:19 | mine | playtest |
| R1.284 | `(an answer) The night has no moon, or has one again` | dialogue/light_stage.dialogue:21 | mine | playtest |
| R1.285 | `(an answer) The shade with a dithered edge, or not` | dialogue/light_stage.dialogue:23 | mine | playtest |
| R1.286 | `(an answer) Leave it` | dialogue/light_stage.dialogue:25,38 | mine | playtest |
| R1.287 | `Sundial: <Campaign.clock_text()>. Which hour?` | dialogue/light_stage.dialogue:29 | mine | playtest |
| R1.288 | `(an answer) Noon` | dialogue/light_stage.dialogue:30 | mine | playtest |
| R1.289 | `(an answer) Dusk` | dialogue/light_stage.dialogue:32 | mine | playtest |
| R1.290 | `(an answer) Night` | dialogue/light_stage.dialogue:34 | mine | playtest |
| R1.291 | `(an answer) Dawn` | dialogue/light_stage.dialogue:36 | mine | playtest |

Yours:

### `dialogue/oddities.dialogue`

| # | Now | Where | Who | Build |
|---|---|---|---|---|
| R1.292 | `(an answer) What are you?` | dialogue/oddities.dialogue:3 | mine | playtest |
| R1.293 | `Statue: A critic. Someone has to be. I was carved for it.` | dialogue/oddities.dialogue:4 | mine | playtest |
| R1.294 | `(an answer) Any advice?` | dialogue/oddities.dialogue:5 | mine | playtest |
| R1.295 | `Statue: Stand still. It has worked for me for three hundred years.` | dialogue/oddities.dialogue:6 | mine | playtest |
| R1.296 | `Bin: You brought me something shiny once. I think about it daily.` | dialogue/oddities.dialogue:12 | mine | playtest |
| R1.297 | `Bin: Is that... a button? A shiny one? Give it here.` | dialogue/oddities.dialogue:15 | mine | playtest |
| R1.298 | `(an answer) Give the button` | dialogue/oddities.dialogue:16 | mine | playtest |
| R1.299 | `Bin: Marvellous. Take this, then. I found it. I find a lot of things. That is the job.` | dialogue/oddities.dialogue:20 | mine | playtest |
| R1.300 | `Bin: Fine. I will remember this. I remember everything. It is all in here.` | dialogue/oddities.dialogue:22 | mine | playtest |
| R1.301 | `Bin: People put things in me without asking. Rude.` | dialogue/oddities.dialogue:24 | mine | playtest |
| R1.302 | `(an answer) What do you want?` | dialogue/oddities.dialogue:25 | mine | playtest |
| R1.303 | `Bin: Something shiny. A button, a coin. There was one by the well, if the rain has not had it.` | dialogue/oddities.dialogue:26 | mine | playtest |
| R1.304 | `(an answer) Sorry.` | dialogue/oddities.dialogue:27 | mine | playtest |
| R1.305 | `Bin: You are forgiven. Partly.` | dialogue/oddities.dialogue:28 | mine | playtest |

Yours:

### `dialogue/quests_stage.dialogue`

| # | Now | Where | Who | Build |
|---|---|---|---|---|
| R1.306 | `Oda: Ten crates, and I counted every one of them. Thank you for believing the ledger.` | dialogue/quests_stage.dialogue:3 | mine | playtest |
| R1.307 | `Oda: The lamps still go out early. I have stopped asking why.` | dialogue/quests_stage.dialogue:6 | mine | playtest |
| R1.308 | `Oda: Well? Where does it go?` | dialogue/quests_stage.dialogue:9 | mine | playtest |
| R1.309 | `(an answer) Out by the ditch after the bell, and Vell sends it.` | dialogue/quests_stage.dialogue:10 | mine | playtest |
| R1.310 | `Oda: Vell. I sign for forty, and he tells everyone it was thirty. Wait until the colonel reads this.` | dialogue/quests_stage.dialogue:11 | mine | playtest |
| R1.311 | `(an answer) We are still asking.` | dialogue/quests_stage.dialogue:13 | mine | playtest |
| R1.312 | `Oda: My ledger is on the table. Then ask the captain how many he counts.` | dialogue/quests_stage.dialogue:14 | mine | playtest |
| R1.313 | `Oda: Forty crates of lamp oil a month, and the lamps go out an hour early. I sign for every crate. So where does the oil go?` | dialogue/quests_stage.dialogue:16 | mine | playtest |
| R1.314 | `(an answer) We will find out.` | dialogue/quests_stage.dialogue:17 | mine | playtest |
| R1.315 | `Oda: Start with my ledger, there on the table. Then ask the captain how many he counts.` | dialogue/quests_stage.dialogue:19 | mine | playtest |
| R1.316 | `(an answer) That is not our concern.` | dialogue/quests_stage.dialogue:20 | mine | playtest |
| R1.317 | `Oda: No. It never is anybody's.` | dialogue/quests_stage.dialogue:21 | mine | playtest |
| R1.318 | `The quartermaster's ledger lies open at this month: forty crates of lamp oil, signed for.` | dialogue/quests_stage.dialogue:25 | mine | playtest |
| R1.319 | `A letter, torn across, trodden into the mud: the rest goes out by the ditch after the bell.` | dialogue/quests_stage.dialogue:30 | mine | playtest |
| R1.320 | `The night roster: somebody on the gate, somebody on the north wall, and nobody at all on the ditch.` | dialogue/quests_stage.dialogue:35 | mine | playtest |
| R1.321 | `Captain Vell: I have nothing to say to you.` | dialogue/quests_stage.dialogue:41 | mine | playtest |
| R1.322 | `Captain Vell: What do you want?` | dialogue/quests_stage.dialogue:43 | mine | playtest |
| R1.323 | `(an answer) How much lamp oil came in this month?` | dialogue/quests_stage.dialogue:44 | mine | playtest |
| R1.324 | `Captain Vell: Thirty crates. The same as every month. The quartermaster is getting old.` | dialogue/quests_stage.dialogue:45 | mine | playtest |
| R1.325 | `(an answer) Ten crates are missing, captain.` | dialogue/quests_stage.dialogue:48 | mine | playtest |
| R1.326 | `Captain Vell: Then I will tell you what I tell everybody who can count. Sixty gold, and the quartermaster is getting old.` | dialogue/quests_stage.dialogue:49 | mine | playtest |
| R1.327 | `(an answer) Take the sixty gold` | dialogue/quests_stage.dialogue:50 | mine | playtest |
| R1.328 | `Captain Vell: Sensible. Shut the door after you.` | dialogue/quests_stage.dialogue:52 | mine | playtest |
| R1.329 | `Captain Vell: Then bring me more than sums.` | dialogue/quests_stage.dialogue:54 | mine | playtest |
| R1.330 | `Ilse: The lantern burned until morning. I will not forget it.` | dialogue/quests_stage.dialogue:61 | mine | playtest |
| R1.331 | `Ilse: You told me to my face, at least.` | dialogue/quests_stage.dialogue:64 | mine | playtest |
| R1.332 | `Ilse: You said a day. I walked the wall in the dark, and I had time to think about it.` | dialogue/quests_stage.dialogue:67 | mine | playtest |
| R1.333 | `Ilse: Have you got it?` | dialogue/quests_stage.dialogue:70 | mine | playtest |
| R1.334 | `(an answer) Here it is.` | dialogue/quests_stage.dialogue:71 | mine | playtest |
| R1.335 | `Ilse: Bless you. I can see my own feet.` | dialogue/quests_stage.dialogue:74 | mine | playtest |
| R1.336 | `(an answer) We can't help you after all.` | dialogue/quests_stage.dialogue:75 | mine | playtest |
| R1.337 | `Ilse: Right. Thank you for saying so.` | dialogue/quests_stage.dialogue:77 | mine | playtest |
| R1.338 | `(an answer) Not yet.` | dialogue/quests_stage.dialogue:78,160,173 | mine | playtest |
| R1.339 | `Ilse: No oil, so no lantern, and I have the wall tonight. Could you find me one? I need it within the day.` | dialogue/quests_stage.dialogue:80 | mine | playtest |
| R1.340 | `(an answer) You have our word.` | dialogue/quests_stage.dialogue:81 | mine | playtest |
| R1.341 | `Ilse: Within the day, then. There was one by the far wall of the yard.` | dialogue/quests_stage.dialogue:83 | mine | playtest |
| R1.342 | `(an answer) We can't promise that.` | dialogue/quests_stage.dialogue:84 | mine | playtest |
| R1.343 | `Ilse: No. Better to say so.` | dialogue/quests_stage.dialogue:85 | mine | playtest |
| R1.344 | `Washerwoman: Hush a moment. Listen.` | dialogue/quests_stage.dialogue:89 | mine | playtest |
| R1.345 | `Carter: It's rats. It's always rats.` | dialogue/quests_stage.dialogue:93 | mine | playtest |
| R1.346 | `Clerk: Everything that happens here, I write down. What do you want to see?` | dialogue/quests_stage.dialogue:97 | mine | playtest |
| R1.347 | `(an answer) What came of it all (the chapter's account)` | dialogue/quests_stage.dialogue:98 | mine | playtest |
| R1.348 | `(an answer) Nothing today.` | dialogue/quests_stage.dialogue:100 | mine | playtest |
| R1.349 | `Sundial: <Campaign.clock_text()> on day <Campaign.day_number()>. <Campaign.date_text()>.` | dialogue/quests_stage.dialogue:104 | mine | playtest |
| R1.350 | `(an answer) Let six hours go by` | dialogue/quests_stage.dialogue:105 | mine | playtest |
| R1.351 | `(an answer) Let a day go by` | dialogue/quests_stage.dialogue:107 | mine | playtest |
| R1.352 | `(an answer) Leave it` | dialogue/quests_stage.dialogue:109 | mine | playtest |
| R1.353 | `Enfina Moonwish: Rook is past taking anywhere. The board only pays half for that.` | dialogue/quests_stage.dialogue:114 | mine | playtest |
| R1.354 | `Rook: All right. All right! You have me.` | dialogue/quests_stage.dialogue:116 | mine | playtest |
| R1.355 | `(an answer) Bring him in` | dialogue/quests_stage.dialogue:117 | mine | playtest |
| R1.356 | `Cyrus Rowe: Alive pays better. You're welcome.` | dialogue/quests_stage.dialogue:119 | mine | playtest |
| R1.357 | `(an answer) Let him go` | dialogue/quests_stage.dialogue:120 | mine | playtest |
| R1.358 | `Alithia Undersen: Go. And take up something quieter.` | dialogue/quests_stage.dialogue:123 | mine | playtest |
| R1.359 | `Cyrus Rowe: There's a pedlar in the stores. He's got a cup on his blanket that I know.` | dialogue/quests_stage.dialogue:127 | mine | playtest |
| R1.360 | `(an answer) Whose cup is it?` | dialogue/quests_stage.dialogue:128 | mine | playtest |
| R1.361 | `Cyrus Rowe: That's what I want to find out. Not his.` | dialogue/quests_stage.dialogue:130 | mine | playtest |
| R1.362 | `Enfina Moonwish: Since when do you know cups?` | dialogue/quests_stage.dialogue:132 | mine | playtest |
| R1.363 | `Cyrus Rowe: Since that one.` | dialogue/quests_stage.dialogue:133 | mine | playtest |
| R1.364 | `(an answer) Tell us another night.` | dialogue/quests_stage.dialogue:134 | mine | playtest |
| R1.365 | `Cyrus Rowe: It'll keep. It has so far.` | dialogue/quests_stage.dialogue:135 | mine | playtest |
| R1.366 | `Pedlar: Nothing left but the blanket. No, you can't have the blanket.` | dialogue/quests_stage.dialogue:140 | mine | playtest |
| R1.367 | `Pedlar: A cup, a comb, a bell. Honest goods, and all of it dry.` | dialogue/quests_stage.dialogue:143 | mine | playtest |
| R1.368 | `Pedlar: A tin cup, a blue comb, a silver bell. The bell doesn't ring. I've priced that in.` | dialogue/quests_stage.dialogue:147 | mine | playtest |
| R1.369 | `Pedlar: I had them off a man, who had them off a man. Ask along the ditch, if it matters to you.` | dialogue/quests_stage.dialogue:148 | mine | playtest |
| R1.370 | `Pedlar: Still for sale, and I still don't know whose they were.` | dialogue/quests_stage.dialogue:151 | mine | playtest |
| R1.371 | `Pedlar: You again. Are you buying, this time?` | dialogue/quests_stage.dialogue:154 | mine | playtest |
| R1.372 | `(an answer) Just looking. Sleep well. (Come back for them tonight)` | dialogue/quests_stage.dialogue:155 | mine | playtest |
| R1.373 | `Pedlar: I always do.` | dialogue/quests_stage.dialogue:157 | mine | playtest |
| R1.374 | `Enfina Moonwish: I didn't hear that.` | dialogue/quests_stage.dialogue:159 | mine | playtest |
| R1.375 | `Enfina Moonwish: How much for all three?` | dialogue/quests_stage.dialogue:163 | mine | playtest |
| R1.376 | `Pedlar: Thirty. Twenty-five, to see the back of you.` | dialogue/quests_stage.dialogue:164 | mine | playtest |
| R1.377 | `(an answer) Pay him, and ask Cyrus about it` | dialogue/quests_stage.dialogue:165 | mine | playtest |
| R1.378 | `Enfina Moonwish: You stole these.` | dialogue/quests_stage.dialogue:167 | mine | playtest |
| R1.379 | `Cyrus Rowe: Once. Then I gave them to somebody who needed them, and I thought that was the end of it.` | dialogue/quests_stage.dialogue:168 | mine | playtest |
| R1.380 | `Enfina Moonwish: Why did you never say?` | dialogue/quests_stage.dialogue:169 | mine | playtest |
| R1.381 | `Cyrus Rowe: You never asked what I did before.` | dialogue/quests_stage.dialogue:170 | mine | playtest |
| R1.382 | `Enfina Moonwish: I'm asking now.` | dialogue/quests_stage.dialogue:171 | mine | playtest |
| R1.383 | `Pedlar: I'll deal with the one in the scarf, or the one with the sword and him beside her. Not with all of you at once.` | dialogue/quests_stage.dialogue:175 | mine | playtest |
| R1.384 | `Bera: They're back in the box. I count them in the morning.` | dialogue/quests_stage.dialogue:180 | mine | playtest |
| R1.385 | `Bera: Mind your step. It's deeper than it looks.` | dialogue/quests_stage.dialogue:183 | mine | playtest |
| R1.386 | `Bera: A cup, a comb and a bell? I had them in a box under the bed, until the spring.` | dialogue/quests_stage.dialogue:186 | mine | playtest |
| R1.387 | `Bera: A boy left them on my step, six winters ago. He wouldn't say where they came from. He had a red scarf on.` | dialogue/quests_stage.dialogue:187 | mine | playtest |
| R1.388 | `Cyrus Rowe: Did he.` | dialogue/quests_stage.dialogue:190 | mine | playtest |
| R1.389 | `Bera: He did. He's got taller.` | dialogue/quests_stage.dialogue:191 | mine | playtest |
| R1.390 | `Bera: I'd like the comb back. The rest is only things.` | dialogue/quests_stage.dialogue:194 | mine | playtest |

Yours:

### `dialogue/stealth_stages.dialogue`

| # | Now | Where | Who | Build |
|---|---|---|---|---|
| R1.391 | `Cyrus Rowe: The vault. And not a soul the wiser.` | dialogue/stealth_stages.dialogue:2 | can't tell (there by 2026-09-27) | playtest |
| R1.392 | `Cyrus Rowe: Past the statue, past the hound, past the captain himself. Not bad.` | dialogue/stealth_stages.dialogue:6 | can't tell (there by 2026-09-27) | playtest |
| R1.393 | `Enfina Moonwish: You came back for me.` | dialogue/stealth_stages.dialogue:10 | can't tell (there by 2026-09-27) | playtest |
| R1.394 | `Cyrus Rowe: Stay close, and stay behind me. Where I hide, you hide.` | dialogue/stealth_stages.dialogue:11 | can't tell (there by 2026-09-27) | playtest |
| R1.395 | `Enfina Moonwish: We're out. I owe you one.` | dialogue/stealth_stages.dialogue:15 | can't tell (there by 2026-09-27) | playtest |
| R1.396 | `Cyrus Rowe: You owe me several. Let's go.` | dialogue/stealth_stages.dialogue:16 | can't tell (there by 2026-09-27) | playtest |
| R1.397 | `Cyrus Rowe: A priest's spare robes. Nobody looks twice at a priest.` | dialogue/stealth_stages.dialogue:20 | can't tell (there by 2026-09-27) | playtest |
| R1.398 | `Cyrus Rowe: Well - nobody but another priest.` | dialogue/stealth_stages.dialogue:22 | can't tell (there by 2026-09-27) | playtest |
| R1.399 | `Priest: Halt, brother. I don't know your face. Which chapel do you serve?` | dialogue/stealth_stages.dialogue:26 | can't tell (there by 2026-09-27) | playtest |
| R1.400 | `(an answer) The chapel of the Morning Bell.` | dialogue/stealth_stages.dialogue:27 | can't tell (there by 2026-09-27) | playtest |
| R1.401 | `Priest: ...The Morning Bell. Of course. Go on, then.` | dialogue/stealth_stages.dialogue:29 | can't tell (there by 2026-09-27) | playtest |
| R1.402 | `(an answer) The big one. With the... roof.` | dialogue/stealth_stages.dialogue:30 | can't tell (there by 2026-09-27) | playtest |
| R1.403 | `Priest: The big one with the roof. Guards!` | dialogue/stealth_stages.dialogue:31 | can't tell (there by 2026-09-27) | playtest |
| R1.404 | `(an answer) Does it matter?` | dialogue/stealth_stages.dialogue:32 | mine | playtest |
| R1.405 | `Priest: It matters a great deal to me. Guards!` | dialogue/stealth_stages.dialogue:33 | can't tell (there by 2026-09-27) | playtest |
| R1.406 | `Cyrus Rowe: Robes off, and out the back. Just another quiet night.` | dialogue/stealth_stages.dialogue:37 | can't tell (there by 2026-09-27) | playtest |
| R1.407 | `Cyrus Rowe: Out the window, and into the dark. They can keep their lamps.` | dialogue/stealth_stages.dialogue:41 | mine | playtest |
| R1.408 | `Cyrus Rowe: One letter on the captain's desk, one sore stomach, and a supper he'll not forget.` | dialogue/stealth_stages.dialogue:45 | mine | playtest |
| R1.409 | `Cyrus Rowe: The whole camp's jumpy tonight. Somebody in a priest's robes could calm them down - a word here, a word there.` | dialogue/stealth_stages.dialogue:49 | mine | playtest |
| R1.410 | `Cyrus Rowe: Not the chaplain, though. A priest knows a priest.` | dialogue/stealth_stages.dialogue:50 | mine | playtest |
| R1.411 | `Cyrus Rowe: Through the checkpoint, and the camp none the wiser. Or at least none the calmer.` | dialogue/stealth_stages.dialogue:54 | mine | playtest |
| R1.412 | `Alithia Undersen: The archive, and nobody the wiser - but the rat.` | dialogue/stealth_stages.dialogue:58 | mine | playtest |
| R1.413 | `Cyrus Rowe: The rat won't talk. Let's go.` | dialogue/stealth_stages.dialogue:59 | mine | playtest |
| R1.414 | `That is everything light can do, for now.` | dialogue/stealth_stages.dialogue:63 | mine | playtest |
| R1.415 | `That is everything the elements do, for now.` | dialogue/stealth_stages.dialogue:67 | mine | playtest |

Yours:

### `dialogue/wander.dialogue`

| # | Now | Where | Who | Build |
|---|---|---|---|---|
| R1.416 | `Neighbour: You again. Good. People come and go so quickly here.` | dialogue/wander.dialogue:3 | mine | playtest |
| R1.417 | `Neighbour: Hello, strangers. Have we met? No... I would remember a face like yours. I think.` | dialogue/wander.dialogue:5 | mine | playtest |
| R1.418 | `Shopkeeper: Open from dawn till the lamps go out. After that you will find me at home, and the shutters down.` | dialogue/wander.dialogue:10 | mine | playtest |
| R1.419 | `Townsman: By day I am out here. By night I am by my own door. Some of us keep hours.` | dialogue/wander.dialogue:14 | mine | playtest |
| R1.420 | `Cyrus: This place again. The dark here sees me back.` | dialogue/wander.dialogue:18 | mine | playtest |
| R1.421 | `Enfina: I dream of fire and wake up warm. I prefer the other way round.` | dialogue/wander.dialogue:22 | mine | playtest |
| R1.422 | `Alithia: The futures are loud here. Three lamps. Light them in their order.` | dialogue/wander.dialogue:26 | mine | playtest |
| R1.423 | `Prometheus: Everything in a dream is a rehearsal. Light the lamps, and we can practise.` | dialogue/wander.dialogue:30 | mine | playtest |

Yours:

## R2. Words placed on maps, pictures and scenes

Signs, notes, labels, objectives and hotspot words in `.tscn` files, and the name a tile carries.

### `demos/stealth_demo.tscn`

| # | Now | Where | Who | Build |
|---|---|---|---|---|
| R2.1 | `Caught in the lab` | demos/stealth_demo.tscn:31 | mine | playtest |
| R2.2 | `Search the locker` | demos/stealth_demo.tscn:39 | mine | playtest |
| R2.3 | `Slip out` | demos/stealth_demo.tscn:55 | mine | playtest |
| R2.4 | `a ring of keys` | demos/stealth_demo.tscn:110 | mine | playtest |
| R2.5 | `Hall Sentry` | demos/stealth_demo.tscn:119 | mine | playtest |

Yours:

### `maps/TownDemo.tscn`

| # | Now | Where | Who | Build |
|---|---|---|---|---|
| R2.6 | `Go through` | maps/TownDemo.tscn:72 | mine | both |

Yours:

### `maps/crossroads_explore.tscn`

| # | Now | Where | Who | Build |
|---|---|---|---|---|
| R2.7 | `Who even leaves so many barrels around?` | maps/crossroads_explore.tscn:28 | can't tell (there by 2026-09-27) | both |
| R2.8 | `Signpost` | maps/crossroads_explore.tscn:29 | mine | both |
| R2.9 | `I still am surprised the city guards haven't taken these planks away. Is it mercy on the homeless of the sewers or just laziness?` | maps/crossroads_explore.tscn:36 | can't tell (there by 2026-09-27) | both |

Yours:

### `maps/laboratory_explore.tscn`

| # | Now | Where | Who | Build |
|---|---|---|---|---|
| R2.10 | `The ward turns on its makers and lets him by. The archive is open.` | maps/laboratory_explore.tscn:108 | mine | both |
| R2.11 | `Hack the ward` | maps/laboratory_explore.tscn:110 | mine | both |
| R2.12 | `ACCESS GRANTED. The vault's lock clicks open.` | maps/laboratory_explore.tscn:119 | mine | both |
| R2.13 | `Hack the terminal` | maps/laboratory_explore.tscn:121 | mine | both |
| R2.14 | `The seal hums along with him, and falls silent. Behind it, a cupboard of notes.` | maps/laboratory_explore.tscn:130 | mine | both |
| R2.15 | `Tune the seal` | maps/laboratory_explore.tscn:132 | mine | both |
| R2.16 | `Look at the workbench` | maps/laboratory_explore.tscn:142 | mine | both |
| R2.17 | `The circle's light turns inward on its own glyphs. It will not bind anybody of his again.` | maps/laboratory_explore.tscn:149 | mine | both |
| R2.18 | `Hack the circle` | maps/laboratory_explore.tscn:151 | mine | both |
| R2.19 | `The forge-spirit settles into a sullen glow. Asleep, for now.` | maps/laboratory_explore.tscn:160 | mine | both |
| R2.20 | `Hack the furnace seal (8 steps)` | maps/laboratory_explore.tscn:162 | mine | both |
| R2.21 | `The hymn comes out right, and the door sighs open.` | maps/laboratory_explore.tscn:171 | mine | both |
| R2.22 | `Hack the choir lock (10 steps)` | maps/laboratory_explore.tscn:173 | mine | both |
| R2.23 | `The engine shudders and drains. The lower vault is dry.` | maps/laboratory_explore.tscn:182 | mine | both |
| R2.24 | `Hack the sluice engine (11 steps)` | maps/laboratory_explore.tscn:184 | mine | both |
| R2.25 | `Every mirror turns its face to the wall.` | maps/laboratory_explore.tscn:193 | mine | both |
| R2.26 | `Hack the mirror ward (13 steps)` | maps/laboratory_explore.tscn:195 | mine | both |
| R2.27 | `The last gear catches, and the door swings open on its own weight.` | maps/laboratory_explore.tscn:204 | mine | both |
| R2.28 | `Hack the clockwork door (14 steps)` | maps/laboratory_explore.tscn:206 | mine | both |

Yours:

### `maps/stealth_stages/dream.tscn`

| # | Now | Where | Who | Build |
|---|---|---|---|---|
| R2.29 | `The Dream` | maps/stealth_stages/dream.tscn:33 | mine | playtest |
| R2.30 | `Light` | maps/stealth_stages/dream.tscn:60,67,74 | Codex's (2026-12-13) | playtest |
| R2.31 | `Rehearse` | maps/stealth_stages/dream.tscn:81 | mine | playtest |
| R2.32 | `A doorway of light, closed. The lamps, perhaps.` | maps/stealth_stages/dream.tscn:84 | mine | playtest |
| R2.33 | `Wake` | maps/stealth_stages/dream.tscn:90 | mine | playtest |

Yours:

### `maps/stealth_stages/elements.tscn`

| # | Now | Where | Who | Build |
|---|---|---|---|---|
| R2.34 | `Caught among the elements` | maps/stealth_stages/elements.tscn:45 | mine | playtest |
| R2.35 | `Look at the sundial` | maps/stealth_stages/elements.tscn:52 | mine | playtest |
| R2.36 | `FIRE. The strip south of here is dry ground (a tile whose Burns is ticked in the TileSet). Aim a move of fire at it from the panel, Prometheus's Burner say, and it catches. Every ten seconds it goes on to what burns beside it, and what has burned for twenty is burnt out. It hurts whoever stands in it and lights up what is round it. In a fight it goes a tile a round.` | maps/stealth_stages/elements.tscn:59 | mine | playtest |
| R2.37 | `A FIRE ALREADY BURNING (a BurningGround node), one that feeds itself. Water, Alithia's Water Spike say, puts it out, with every flame joined to it within three tiles. A wind with an area over it, Prometheus's Wind Swoon, sets that whole area burning. Ask the sundial for a windy day and watch it go the way the wind blows.` | maps/stealth_stages/elements.tscn:67 | mine | playtest |
| R2.38 | `LAMPS. Fire lights the one gone out. Water puts out the lit one, and a guard who notices comes to light it again.` | maps/stealth_stages/elements.tscn:75 | mine | playtest |
| R2.39 | `Put out` | maps/stealth_stages/elements.tscn:85,92 | mine | playtest |
| R2.40 | `WATER AND ICE. The pond's near edge is shallow: it is waded, and whoever comes out of it leaves wet prints for a while, which guards follow. The rest is deep. A move of ice, such as the Frost Bottle everybody has, freezes it for a minute to walk over. In a fight, shallow water costs twice the steps and soaks whoever is in it, plasma runs through it to everybody else there, and ice holds three rounds. Be off it before it goes: it cracks first, and whoever is on it falls in, guards too. The shallows only soak them; nobody swims out of the deep.` | maps/stealth_stages/elements.tscn:98 | mine | playtest |
| R2.41 | `THE KEEPER has his back to the yard, and looks round it every ten seconds or so; the walls hide you from him. He sees to what is out of place: a lamp gone out, a fire (he beats it out, unless it is one that feeds itself), wet prints on dry ground. He will see you as well: caught, the fight is on this same ground, with whatever is burning or frozen.` | maps/stealth_stages/elements.tscn:106 | mine | playtest |
| R2.42 | `The Keeper` | maps/stealth_stages/elements.tscn:115 | mine | playtest |
| R2.43 | `A Sensor` | maps/stealth_stages/elements.tscn:132 | mine | playtest |
| R2.44 | `PLASMA. The sensor feels magic near it: somebody Invisible, or the familiar. A move of plasma at it, Prometheus's Storm Cloud say, stills it for twenty seconds.` | maps/stealth_stages/elements.tscn:141 | mine | playtest |
| R2.45 | `Start a fight in the yard` | maps/stealth_stages/elements.tscn:150 | mine | playtest |
| R2.46 | `A FIGHT on this very ground: it is in the yard, by the pond, and whatever you have set burning or frozen there is burning or frozen in it. Prometheus's Element Up, a secondary action, raises his next move to its upgraded element: Burner to plasma, which leaves Ionized.` | maps/stealth_stages/elements.tscn:157 | mine | playtest |
| R2.47 | `A COLD PLACE (an AmbientArea's Climate, or a whole map's MapSetup): Frozen and Glaciated last a turn longer here. Hot and Damp places have their own.` | maps/stealth_stages/elements.tscn:165 | mine | playtest |
| R2.48 | `The lever goes over with a groan.` | maps/stealth_stages/elements.tscn:173 | mine | playtest |
| R2.49 | `A SLUICE (a Sluice node, over the water it empties). Pull the lever and the cistern drains; pull it again and it fills. Every drain is heard eight tiles off, leaves the floor wet for a minute (wet prints, short fires, floor to freeze) and a dark line on the walls. This one has all four of the choices on its node ticked: something was hidden under the water, the water comes up again in the low room under the yard, leaves and planks float on it with fish left behind, and there is a grate.` | maps/stealth_stages/elements.tscn:183 | mine | playtest |
| R2.50 | `An iron box, wedged in here since before the water. Whatever was written on the paper in it, the water has read.` | maps/stealth_stages/elements.tscn:191 | mine | playtest |
| R2.51 | `Look in the box` | maps/stealth_stages/elements.tscn:192 | mine | playtest |
| R2.52 | `WHERE THE WATER GOES (the cistern's Flows Into). Drain the cistern and this room floods: the fire goes out, and the watchman finds somewhere dry to stand. Fill the cistern and it is dry again.` | maps/stealth_stages/elements.tscn:199 | mine | playtest |
| R2.53 | `The Watchman` | maps/stealth_stages/elements.tscn:209 | mine | playtest |
| R2.54 | `Start a fight by the lever` | maps/stealth_stages/elements.tscn:216 | mine | playtest |
| R2.55 | `A FIGHT WITH A LEVER IN IT. The cistern lies between the two sides. Whoever stands beside the lever has Pull Lever, a secondary action: the water goes over two rounds, the edges first, and draws whoever is wading a tile towards the drain each time. What changes next round is marked on the board. Pulled again, it comes back, and carries off whoever is standing in the middle.` | maps/stealth_stages/elements.tscn:223 | mine | playtest |
| R2.56 | `Slip out` | maps/stealth_stages/elements.tscn:238 | mine | playtest |

Yours:

### `maps/stealth_stages/quests.tscn`

| # | Now | Where | Who | Build |
|---|---|---|---|---|
| R2.57 | `The Barracks Yard` | maps/stealth_stages/quests.tscn:38 | mine | playtest |
| R2.58 | `Look at the sundial` | maps/stealth_stages/quests.tscn:45 | mine | playtest |
| R2.59 | `QUESTS. The Journal (J) has a page for them: what is under way, rumours, what was settled and what came to nothing. A line in the corner says when one begins, moves on or ends. One is followed, and the map (N) shows as much of it as its button says: nothing, the neighbourhood, or the spot. docs/quests.md says how to make one.` | maps/stealth_stages/quests.tscn:52 | mine | playtest |
| R2.60 | `A QUESTION (try_oil). Talk to Oda in the stores. The page shows only what has been found out, with its clues under it to connect. The captain's word is written down as if it were true, until it is found out. It ends by telling Oda, by taking the captain's gold, or by letting it go in the Journal. Telling Oda takes the party to level 11, as a quest of the story may.` | maps/stealth_stages/quests.tscn:60 | mine | playtest |
| R2.61 | `Read the ledger` | maps/stealth_stages/quests.tscn:79 | mine | playtest |
| R2.62 | `Read the roster` | maps/stealth_stages/quests.tscn:97 | mine | playtest |
| R2.63 | `Pick up the letter` | maps/stealth_stages/quests.tscn:106 | mine | playtest |
| R2.64 | `A WORD GIVEN (try_lantern), with a day to keep it. Promise Ilse a lantern: one lies by the east wall of the yard. The Journal says by when, and the corner says when hours are left. The sundial lets time go by. She remembers whether it was kept, broken to her face, or forgotten.` | maps/stealth_stages/quests.tscn:113 | mine | playtest |
| R2.65 | `A RUMOUR (try_hum_rumour). Stand by the well and listen to the end. It goes under Rumours. Look at the hatch at the far end of the ditch, and it becomes a quest (try_hum), whose last step is on another map.` | maps/stealth_stages/quests.tscn:138 | mine | playtest |
| R2.66 | `There's a hum under the ditch. My teeth ache with it.` | maps/stealth_stages/quests.tscn:165 | mine | playtest |
| R2.67 | `That's the rats.` | maps/stealth_stages/quests.tscn:165 | mine | playtest |
| R2.68 | `Rats don't hum in tune.` | maps/stealth_stages/quests.tscn:165 | mine | playtest |
| R2.69 | `Then leave it be, and keep off the hatch.` | maps/stealth_stages/quests.tscn:165 | mine | playtest |
| R2.70 | `The hatch is warm, and it hums.` | maps/stealth_stages/quests.tscn:171 | mine | playtest |
| R2.71 | `Listen at the hatch` | maps/stealth_stages/quests.tscn:172 | mine | playtest |
| R2.72 | `Go down` | maps/stealth_stages/quests.tscn:182 | mine | playtest |
| R2.73 | `WORK FOR PAY. Notices off the board: rats in the cellar under the ditch, and the sellsword Rook, west along it, who pays more brought in alive. The pay is had here.` | maps/stealth_stages/quests.tscn:189 | mine | playtest |
| R2.74 | `Work at the barracks` | maps/stealth_stages/quests.tscn:198 | mine | playtest |
| R2.75 | `Fight Rook` | maps/stealth_stages/quests.tscn:207 | mine | playtest |
| R2.76 | `ONE OF THE FOUR'S OWN (try_cup). Rest at the fire: Cyrus has something to say. Put him off, and he says it again at the next rest. Then the pedlar in the stores, and Bera along the ditch. How the pedlar takes it goes by who leads (Tab): Cyrus, or Enfina with Cyrus beside her. One ending gives Cyrus a move, the other a charm and a look of his own (a colour over him, until it is drawn).` | maps/stealth_stages/quests.tscn:214 | mine | playtest |
| R2.77 | `WRITTEN BY SOMEBODY. Cyrus wrote that quest down himself, and Enfina the question about the oil: each page is in their ink, with their name at its foot. The others write in the margin, and Cyrus leaves something out, until Bera says it for him. Handwriting is a font of each one's own, once there is one.` | maps/stealth_stages/quests.tscn:222 | mine | playtest |
| R2.78 | `The Yard Fire` | maps/stealth_stages/quests.tscn:230 | mine | playtest |
| R2.79 | `THE ACCOUNT. The clerk shows what came of it: how each quest marked In The Account ended, what became of the word given, and what nobody ever found out. Try it having taken the captain's gold, and having told Oda.` | maps/stealth_stages/quests.tscn:255 | mine | playtest |
| R2.80 | `The Yard` | maps/stealth_stages/quests.tscn:272 | mine | playtest |
| R2.81 | `The Stores` | maps/stealth_stages/quests.tscn:277 | mine | playtest |
| R2.82 | `The Ditch` | maps/stealth_stages/quests.tscn:282 | mine | playtest |

Yours:

### `maps/stealth_stages/quests_cellar.tscn`

| # | Now | Where | Who | Build |
|---|---|---|---|---|
| R2.83 | `The Cellar Under the Ditch` | maps/stealth_stages/quests_cellar.tscn:26 | mine | playtest |
| R2.84 | `Climb back up` | maps/stealth_stages/quests_cellar.tscn:33 | mine | playtest |
| R2.85 | `Fight the rats` | maps/stealth_stages/quests_cellar.tscn:42 | mine | playtest |
| R2.86 | `An old pump, still turning over with nothing left to pump. Somebody oils it.` | maps/stealth_stages/quests_cellar.tscn:49 | mine | playtest |
| R2.87 | `Look at what hums` | maps/stealth_stages/quests_cellar.tscn:50 | mine | playtest |

Yours:

### `maps/stealth_stages/stealth_1.tscn`

| # | Now | Where | Who | Build |
|---|---|---|---|---|
| R2.88 | `Caught in the storerooms` | maps/stealth_stages/stealth_1.tscn:55 | can't tell (there by 2026-09-27) | playtest |
| R2.89 | `Key Holder` | maps/stealth_stages/stealth_1.tscn:102 | mine | playtest |
| R2.90 | `a ring of keys` | maps/stealth_stages/stealth_1.tscn:107 | mine | playtest |
| R2.91 | `Hall Patrol` | maps/stealth_stages/stealth_1.tscn:137 | mine | playtest |
| R2.92 | `Slip out` | maps/stealth_stages/stealth_1.tscn:152 | mine | playtest |
| R2.93 | `The vault is locked. The corridor guard jingled as he walked - he has the keys.` | maps/stealth_stages/stealth_1.tscn:156 | can't tell (there by 2026-09-27) | playtest |

Yours:

### `maps/stealth_stages/stealth_2.tscn`

| # | Now | Where | Who | Build |
|---|---|---|---|---|
| R2.94 | `Caught by the watch` | maps/stealth_stages/stealth_2.tscn:33 | mine | playtest |
| R2.95 | `Watchful Statue` | maps/stealth_stages/stealth_2.tscn:43 | mine | playtest |
| R2.96 | `Hound` | maps/stealth_stages/stealth_2.tscn:64 | mine | playtest |
| R2.97 | `Captain` | maps/stealth_stages/stealth_2.tscn:83 | mine | playtest |
| R2.98 | `Barracks Patrol` | maps/stealth_stages/stealth_2.tscn:104 | mine | playtest |
| R2.99 | `Slip out` | maps/stealth_stages/stealth_2.tscn:118 | mine | playtest |

Yours:

### `maps/stealth_stages/stealth_3.tscn`

| # | Now | Where | Who | Build |
|---|---|---|---|---|
| R2.100 | `Caught with the prisoner` | maps/stealth_stages/stealth_3.tscn:59 | can't tell (there by 2026-09-27) | playtest |
| R2.101 | `Warden` | maps/stealth_stages/stealth_3.tscn:122 | mine | playtest |
| R2.102 | `Door Guard` | maps/stealth_stages/stealth_3.tscn:133 | mine | playtest |
| R2.103 | `Slip out` | maps/stealth_stages/stealth_3.tscn:148 | mine | playtest |

Yours:

### `maps/stealth_stages/stealth_4.tscn`

| # | Now | Where | Who | Build |
|---|---|---|---|---|
| R2.104 | `Caught in the chapter house` | maps/stealth_stages/stealth_4.tscn:39 | can't tell (there by 2026-09-27) | playtest |
| R2.105 | `Search the locker` | maps/stealth_stages/stealth_4.tscn:48 | mine | playtest |
| R2.106 | `Checkpoint Priest` | maps/stealth_stages/stealth_4.tscn:63 | mine | playtest |
| R2.107 | `Hall Guard` | maps/stealth_stages/stealth_4.tscn:85 | mine | playtest |
| R2.108 | `Door Guard` | maps/stealth_stages/stealth_4.tscn:94 | mine | playtest |
| R2.109 | `Slip out` | maps/stealth_stages/stealth_4.tscn:110 | mine | playtest |

Yours:

### `maps/stealth_stages/stealth_5.tscn`

| # | Now | Where | Who | Build |
|---|---|---|---|---|
| R2.110 | `Caught in the archive` | maps/stealth_stages/stealth_5.tscn:61 | mine | playtest |
| R2.111 | `Locked. The night porter keeps the archive key - he was snoring in the guardroom.` | maps/stealth_stages/stealth_5.tscn:79 | mine | playtest |
| R2.112 | `Put out` | maps/stealth_stages/stealth_5.tscn:85,92,99 | mine | playtest |
| R2.113 | `The duty roster. Yard watch: round the walls, corner to corner. Archivist: round the stacks. Porter: the door, and not to sleep on it.` | maps/stealth_stages/stealth_5.tscn:152 | mine | playtest |
| R2.114 | `Yard Watch` | maps/stealth_stages/stealth_5.tscn:202 | mine | playtest |
| R2.115 | `Night Porter` | maps/stealth_stages/stealth_5.tscn:210 | mine | playtest |
| R2.116 | `the archive key` | maps/stealth_stages/stealth_5.tscn:216 | mine | playtest |
| R2.117 | `Archivist` | maps/stealth_stages/stealth_5.tscn:223 | mine | playtest |
| R2.118 | `Clerk` | maps/stealth_stages/stealth_5.tscn:232 | mine | playtest |
| R2.119 | `Take` | maps/stealth_stages/stealth_5.tscn:243 | mine | playtest |
| R2.120 | `Steal the archive ledger` | maps/stealth_stages/stealth_5.tscn:249 | mine | playtest |
| R2.121 | `Never let them grow Alarmed` | maps/stealth_stages/stealth_5.tscn:255 | mine | playtest |
| R2.122 | `Slip out` | maps/stealth_stages/stealth_5.tscn:267 | mine | playtest |

Yours:

### `maps/stealth_stages/stealth_6.tscn`

| # | Now | Where | Who | Build |
|---|---|---|---|---|
| R2.123 | `Caught in the manor` | maps/stealth_stages/stealth_6.tscn:69 | mine | playtest |
| R2.124 | `Cook` | maps/stealth_stages/stealth_6.tscn:177 | mine | playtest |
| R2.125 | `Hall Guard` | maps/stealth_stages/stealth_6.tscn:186 | mine | playtest |
| R2.126 | `Hall Sergeant` | maps/stealth_stages/stealth_6.tscn:194 | mine | playtest |
| R2.127 | `The captain's been writing letters again.` | maps/stealth_stages/stealth_6.tscn:207 | mine | playtest |
| R2.128 | `To whom? He hasn't a friend in the world.` | maps/stealth_stages/stealth_6.tscn:207 | mine | playtest |
| R2.129 | `To the Magistrate. About us - who takes what, and from where.` | maps/stealth_stages/stealth_6.tscn:207 | mine | playtest |
| R2.130 | `Then somebody had better lose that letter before morning.` | maps/stealth_stages/stealth_6.tscn:207 | mine | playtest |
| R2.131 | `Captain's Aide` | maps/stealth_stages/stealth_6.tscn:215 | mine | playtest |
| R2.132 | `Poison it` | maps/stealth_stages/stealth_6.tscn:224 | mine | playtest |
| R2.133 | `Leave it here` | maps/stealth_stages/stealth_6.tscn:236 | mine | playtest |
| R2.134 | `Yard Guard` | maps/stealth_stages/stealth_6.tscn:243 | mine | playtest |
| R2.135 | `Leave the forged letter on the captain's desk` | maps/stealth_stages/stealth_6.tscn:254 | mine | playtest |
| R2.136 | `Knock nobody out - a sick stomach is fine` | maps/stealth_stages/stealth_6.tscn:260 | mine | playtest |
| R2.137 | `Slip out` | maps/stealth_stages/stealth_6.tscn:272 | mine | playtest |

Yours:

### `maps/stealth_stages/stealth_7.tscn`

| # | Now | Where | Who | Build |
|---|---|---|---|---|
| R2.138 | `Caught at the checkpoint` | maps/stealth_stages/stealth_7.tscn:66 | mine | playtest |
| R2.139 | `Sergeant` | maps/stealth_stages/stealth_7.tscn:182 | mine | playtest |
| R2.140 | `Camp Chaplain` | maps/stealth_stages/stealth_7.tscn:193 | mine | playtest |
| R2.141 | `Gate Guard` | maps/stealth_stages/stealth_7.tscn:201,213 | mine | playtest |
| R2.142 | `Ditch Watch` | maps/stealth_stages/stealth_7.tscn:225 | mine | playtest |
| R2.143 | `Leave the camp Calm` | maps/stealth_stages/stealth_7.tscn:232 | mine | playtest |
| R2.144 | `Slip out` | maps/stealth_stages/stealth_7.tscn:250 | mine | playtest |

Yours:

### `maps/stealth_stages/stealth_8.tscn`

| # | Now | Where | Who | Build |
|---|---|---|---|---|
| R2.145 | `Caught in the archive` | maps/stealth_stages/stealth_8.tscn:59 | mine | playtest |
| R2.146 | `Hall Watch` | maps/stealth_stages/stealth_8.tscn:126 | mine | playtest |
| R2.147 | `Arcane Ward` | maps/stealth_stages/stealth_8.tscn:135 | mine | playtest |
| R2.148 | `Archivist` | maps/stealth_stages/stealth_8.tscn:146 | mine | playtest |
| R2.149 | `Slip out` | maps/stealth_stages/stealth_8.tscn:160 | mine | playtest |

Yours:

### `maps/stealth_stages/stealth_9.tscn`

| # | Now | Where | Who | Build |
|---|---|---|---|---|
| R2.150 | `A fight on the Light stage` | maps/stealth_stages/stealth_9.tscn:47 | mine | playtest |
| R2.151 | `Look at the sundial` | maps/stealth_stages/stealth_9.tscn:54 | mine | playtest |
| R2.152 | `THE SUN. A map's MapSetup says what it is by itself: its Ambient (Outdoors, Interior, Underground) and, for Outdoors, its Time Of Day and No Moon. By day everything is a Bright Area; at dusk and dawn a Dim Area; at night a Dim Area under a moon and a Dark Area without one. The colour of the whole picture goes round with the clock: gold at dusk, blue at night, grey at dawn. Watch the shadows under the party lean as it does. The sundial runs the clock.` | maps/stealth_stages/stealth_9.tscn:61 | mine | playtest |
| R2.153 | `A LAMP (a Lamp node on a watched map): it can be put out, with E beside it, and guards notice that. Its Light Tiles are how far it reaches. Best seen after dark: ask the sundial for night.` | maps/stealth_stages/stealth_9.tscn:69 | mine | playtest |
| R2.154 | `Put out` | maps/stealth_stages/stealth_9.tscn:78 | mine | playtest |
| R2.155 | `LIGHT SOURCES (a LightSource node): Bright Tiles and Dim Tiles, a Colour, Flickers or steady, and whether it is lit to begin with. Each is a real light with real shadows: these two, after dark, either side of a post. Walls and barrels stop them, because a tile's Blocks says so.` | maps/stealth_stages/stealth_9.tscn:84 | mine | playtest |
| R2.156 | `A ROOF (an AmbientArea node): part of a map with an Ambient of its own. Its corner is where the node stands, and it reaches Size Tiles right and down. This one is Interior: a Dim Area, whatever the hour, unless something lights it.` | maps/stealth_stages/stealth_9.tscn:92 | mine | playtest |
| R2.157 | `WINDOWS (a LightSource with Opening ticked): it lets in only what the sun gives. All of it by day, only enough for a Dim Area at dusk and dawn, nothing at night. Shafts of light slant in from it, leaning with the hour. Ask the sundial for a day going round from in here.` | maps/stealth_stages/stealth_9.tscn:100 | mine | playtest |
| R2.158 | `A FLAME: it flickers, embers go up from it, and dust hangs in other light. Stand the party round it and each figure's shadow points away from it. The barrels throw shadows across the floor, and any light eases on and off rather than snapping.` | maps/stealth_stages/stealth_9.tscn:108 | mine | playtest |
| R2.159 | `THE DARK (an AmbientArea, or a whole map, set Underground). Colours drain away, fog drifts, and whoever stands in it has only a faint rim. Anybody in it is invisible to whoever cannot see in the dark, unless right beside them. Tab to Cyrus, who has Cat Eyes: he sees the dark as a grey half-light, and whoever stands in it.` | maps/stealth_stages/stealth_9.tscn:116 | mine | playtest |
| R2.160 | `Take` | maps/stealth_stages/stealth_9.tscn:126 | mine | playtest |
| R2.161 | `A LANTERN, on the floor here: whoever has one in their Baldric lights the way as they go, and is seen coming. It is no item to use in a fight, and it lights up a fight just the same.` | maps/stealth_stages/stealth_9.tscn:132 | mine | playtest |
| R2.162 | `Two more colours among the pillars, to show how the shadows cross: one steady, one flickering.` | maps/stealth_stages/stealth_9.tscn:140 | mine | playtest |
| R2.163 | `WATER, WIND AND THE REST. The pond is a WaterPatch: it ripples the way the wind blows, foams at its edges, rings in the rain, and the sun glints on it on the side where the sun stands. It is only to look at; what can be walked on is the tiles' Blocks, as ever. The banner and the washing are WindBanners and the hall's chimney a ChimneySmoke: they stream and lean with the wind, and a flame out here smokes the same way. Ask the sundial for the rest: blossom or leaves on the wind in spring and autumn, birds' shadows by day, lamps mirrored in the wet after rain and glowing after dark, low mist by the pond at night, far lightning on a close summer night before a storm, and at dawn or dusk, now and then, the light stepping into pixels for a moment.` | maps/stealth_stages/stealth_9.tscn:148 | mine | playtest |
| R2.164 | `DEPTH. High ground (a tile whose Blocks stops a walker and not a flier, like this terrace) is drawn raised, with a face under its edge and a shadow off it that leans with the sun; walls stand taller still. A barrel is high ground too, but a thing standing on the floor (its tile's Stands, in the TileSet): it is drawn bigger where it stands, not lifted. Whoever stands behind something raised is seen through it, in a round patch. In a fight, whoever climbs up is drawn up there: Cyrus climbs anywhere. A tile's Lift, in the TileSet, says how high one kind of tile is drawn, or below 0 that it never is. Nothing of it changes who can see, reach or walk where.` | maps/stealth_stages/stealth_9.tscn:156 | mine | playtest |
| R2.165 | `LAYERS (a DepthPiece node, placed on a tile). In Front, it is drawn over everybody, as high as its Height says: the tree here, the balcony on the hall's wall, the arch over the gate south of where you came in, and the hall's roof. Whoever you can see under one is seen through it, in a round patch; a Roof fades away whole when one of the party is under it or within two tiles, so a room reads as indoors until you walk in. Behind, with Everywhere ticked, it is drawn wherever nothing is painted, all round the map and with no end: the town far below. Walk about and watch the tree's crown and the town move against the ground (Moves). Each has a Picture slot for the artist; these are placeholders. The doors are real doors: E opens and shuts them. The store's, north of the yard, faces you; the hall's and the cellar's are in walls you look along, so each is seen edge on shut, and open lies back against the side of its way. Nothing of the layers changes who can see, reach or walk where.` | maps/stealth_stages/stealth_9.tscn:182 | mine | playtest |
| R2.166 | `Torch Bearer` | maps/stealth_stages/stealth_9.tscn:211 | mine | playtest |
| R2.167 | `Another round, another night.` | maps/stealth_stages/stealth_9.tscn:223 | mine | playtest |
| R2.168 | `Who keeps leaving that door open?` | maps/stealth_stages/stealth_9.tscn:223 | mine | playtest |
| R2.169 | `Cold down by the cellar.` | maps/stealth_stages/stealth_9.tscn:223 | mine | playtest |
| R2.170 | `Quiet. Too quiet.` | maps/stealth_stages/stealth_9.tscn:223 | mine | playtest |
| R2.171 | `A GUARD WITH A TORCH (a Guard's Carries Light Tiles): it lights the ground round him as he walks, and the light glides after him. This one is set to Minds His Own Business, so he can be looked at; knock an ordinary one out and it goes out.` | maps/stealth_stages/stealth_9.tscn:229 | mine | playtest |
| R2.172 | `A Ward` | maps/stealth_stages/stealth_9.tscn:239 | mine | playtest |
| R2.173 | `A Sensor` | maps/stealth_stages/stealth_9.tscn:250 | mine | playtest |
| R2.174 | `Alithia's DETECT MAGIC, from the panel (Spells): for five minutes every ward, magic sensor and magical trap on the map has a ring round it, wherever it is. Her ARCANE EYE, through the Gates of Mnemosyne, is an eye to steer that nothing notices. Mind the glyph: it fires.` | maps/stealth_stages/stealth_9.tscn:265 | mine | playtest |
| R2.175 | `Start the fight in the dark` | maps/stealth_stages/stealth_9.tscn:274 | mine | playtest |
| R2.176 | `A FIGHT, Underground, for what only happens in one. Fire and lightning light the way as they fly, and flare where they land. Somebody burning gives light, as does burning ground. Prometheus's Light Void and Alithia's Phantom Wall take it away: a Phantom Wall stops light as a wall does. His Illusory Dragon gives light, though it is not there. Break the brazier and watch its light ease out. Rats will not walk beside fire. Prometheus knows every spell here, and Alithia has the Illusory Shepherd's. Right click what a tether holds to end it.` | maps/stealth_stages/stealth_9.tscn:281 | mine | playtest |
| R2.177 | `SHIFTS (an Hours under a Guard). Two guards keep the post by the north wall over there, one by day and one by night. At dusk and at dawn the one going off walks to the cellar door - his Hours' Elsewhere, where the shift changes - and is gone, and the other comes up from it to the post. Off his shift a guard is not on the map at all. Run the sundial on to dusk or dawn, and watch.` | maps/stealth_stages/stealth_9.tscn:319 | mine | playtest |
| R2.178 | `Slip out` | maps/stealth_stages/stealth_9.tscn:334 | mine | playtest |

Yours:

### `maps/stealth_stages/wander.tscn`

| # | Now | Where | Who | Build |
|---|---|---|---|---|
| R2.179 | `Yard fire` | maps/stealth_stages/wander.tscn:51 | mine | playtest |
| R2.180 | `Archive bench` | maps/stealth_stages/wander.tscn:59 | mine | playtest |
| R2.181 | `Whoever reads this: the archive's corridor only ends when you notice the note that does not belong.` | maps/stealth_stages/wander.tscn:66 | mine | playtest |
| R2.182 | `Look up.` | maps/stealth_stages/wander.tscn:102 | mine | playtest |
| R2.183 | `Put out` | maps/stealth_stages/wander.tscn:174 | mine | playtest |
| R2.184 | `Iris was here.` | maps/stealth_stages/wander.tscn:181 | mine | playtest |
| R2.185 | `Hm.` | maps/stealth_stages/wander.tscn:186 | mine | playtest |
| R2.186 | `Your stance is poor.` | maps/stealth_stages/wander.tscn:186 | mine | playtest |
| R2.187 | `I have seen worse. Once.` | maps/stealth_stages/wander.tscn:186 | mine | playtest |
| R2.188 | `Something shiny would be nice.` | maps/stealth_stages/wander.tscn:196 | mine | playtest |
| R2.189 | `Mind where you step.` | maps/stealth_stages/wander.tscn:196 | mine | playtest |
| R2.190 | `I know you.` | maps/stealth_stages/wander.tscn:206 | mine | playtest |
| R2.191 | `Evening. Or is it?` | maps/stealth_stages/wander.tscn:206 | mine | playtest |
| R2.192 | `This note is upside down. So, you realise, is the corridor.` | maps/stealth_stages/wander.tscn:253 | mine | playtest |
| R2.193 | `The Yard` | maps/stealth_stages/wander.tscn:269 | mine | playtest |
| R2.194 | `The East Field` | maps/stealth_stages/wander.tscn:274 | mine | playtest |
| R2.195 | `The Archive` | maps/stealth_stages/wander.tscn:279 | mine | playtest |
| R2.196 | `The Lane` | maps/stealth_stages/wander.tscn:285 | mine | playtest |

Yours:

### `pictures/clues_bin.tscn`

| # | Now | Where | Who | Build |
|---|---|---|---|---|
| R2.197 | `The Waste Bin` | pictures/clues_bin.tscn:14 | mine | playtest |
| R2.198 | `Torn letter` | pictures/clues_bin.tscn:38 | mine | playtest |
| R2.199 | `The pieces fit together. A note - and it's signed with a V.` | pictures/clues_bin.tscn:40 | mine | playtest |
| R2.200 | `Scrap of a letter` | pictures/clues_bin.tscn:86,98,110,122 | mine | playtest |

Yours:

### `pictures/clues_cabinet.tscn`

| # | Now | Where | Who | Build |
|---|---|---|---|---|
| R2.201 | `The Cabinet` | pictures/clues_cabinet.tscn:15 | mine | playtest |
| R2.202 | `REQUISITION↵↵Lamp oil - 10 crates↵↵Seal: ______` | pictures/clues_cabinet.tscn:117 | mine | playtest |
| R2.203 | `Combination lock` | pictures/clues_cabinet.tscn:156 | mine | playtest |
| R2.204 | `The tumblers fall into place with a clunk, and the cabinet swings open.` | pictures/clues_cabinet.tscn:158 | mine | playtest |
| R2.205 | `First dial` | pictures/clues_cabinet.tscn:175 | mine | playtest |
| R2.206 | `Second dial` | pictures/clues_cabinet.tscn:185 | mine | playtest |
| R2.207 | `Third dial` | pictures/clues_cabinet.tscn:195 | mine | playtest |
| R2.208 | `Cabinet doors` | pictures/clues_cabinet.tscn:205 | mine | playtest |
| R2.209 | `Iron doors and a three-dial lock. Whatever's in here, the captain doesn't want it found.` | pictures/clues_cabinet.tscn:206 | mine | playtest |
| R2.210 | `Seal` | pictures/clues_cabinet.tscn:216 | mine | playtest |
| R2.211 | `The captain's own seal. He keeps it locked away - for a reason, it seems.` | pictures/clues_cabinet.tscn:217 | mine | playtest |
| R2.212 | `Requisition` | pictures/clues_cabinet.tscn:230 | mine | playtest |
| R2.213 | `A requisition for ten crates of lamp oil, filled in but never sealed.` | pictures/clues_cabinet.tscn:231 | mine | playtest |

Yours:

### `pictures/clues_desk.tscn`

| # | Now | Where | Who | Build |
|---|---|---|---|---|
| R2.214 | `The Desk` | pictures/clues_desk.tscn:13 | mine | playtest |
| R2.215 | `LEDGER - this month↵↵Lamp oil ....... 40 crates↵Rope ........... 12 coils↵Candles ......... 6 boxes↵Salt pork ...... 18 barrels` | pictures/clues_desk.tscn:40 | mine | playtest |
| R2.216 | `Ledger` | pictures/clues_desk.tscn:116 | mine | playtest |
| R2.217 | `The month's ledger, in the quartermaster's neat hand. Lamp oil: forty crates in, signed for.` | pictures/clues_desk.tscn:117 | mine | playtest |
| R2.218 | `Blotter` | pictures/clues_desk.tscn:127 | mine | playtest |
| R2.219 | `A blotter, blotted half to death. Something was written hard on a page above it - but the marks are too faint to make out by eye.` | pictures/clues_desk.tscn:128 | mine | playtest |
| R2.220 | `Pressed numbers` | pictures/clues_desk.tscn:137 | mine | playtest |
| R2.221 | `Under the glass: 4 - 1 - 7, pressed through from a page above. A combination, if ever there was one.` | pictures/clues_desk.tscn:138 | mine | playtest |
| R2.222 | `A magnifying glass. That could come in useful.` | pictures/clues_desk.tscn:150 | mine | playtest |

Yours:

### `pictures/clues_office.tscn`

| # | Now | Where | Who | Build |
|---|---|---|---|---|
| R2.223 | `The Quartermaster's Office` | pictures/clues_office.tscn:13 | mine | playtest |
| R2.224 | `NIGHT ROSTER↵↵Gate - Barbarians↵North wall - Ranger↵Ditch -↵↵keep them off the fire!` | pictures/clues_office.tscn:56 | mine | playtest |
| R2.225 | `DESK` | pictures/clues_office.tscn:109 | mine | playtest |
| R2.226 | `BIN` | pictures/clues_office.tscn:128 | mine | playtest |
| R2.227 | `CABINET` | pictures/clues_office.tscn:147 | mine | playtest |
| R2.228 | `The night roster. Barbarians on the gate, a Ranger on the north wall - and nobody at all on the ditch.` | pictures/clues_office.tscn:158 | mine | playtest |
| R2.229 | `The desk` | pictures/clues_office.tscn:179 | mine | playtest |
| R2.230 | `Waste bin` | pictures/clues_office.tscn:189 | mine | playtest |
| R2.231 | `Cabinet` | pictures/clues_office.tscn:199 | mine | playtest |

Yours:

### `pictures/demo_map_scrap.tscn`

| # | Now | Where | Who | Build |
|---|---|---|---|---|
| R2.232 | `A Scrap of Map` | pictures/demo_map_scrap.tscn:12 | can't tell (there by 2026-09-27) | playtest |
| R2.233 | `west room` | pictures/demo_map_scrap.tscn:38 | can't tell (there by 2026-09-27) | playtest |
| R2.234 | `\| north corridor` | pictures/demo_map_scrap.tscn:48 | can't tell (there by 2026-09-27) | playtest |
| R2.235 | `=========== main hall ===========` | pictures/demo_map_scrap.tscn:58 | can't tell (there by 2026-09-27) | playtest |
| R2.236 | `east room` | pictures/demo_map_scrap.tscn:68 | can't tell (there by 2026-09-27) | playtest |
| R2.237 | `The X` | pictures/demo_map_scrap.tscn:88 | can't tell (there by 2026-09-27) | playtest |
| R2.238 | `Someone marked the far corner of the east room - past the watch. That's where I'm headed.` | pictures/demo_map_scrap.tscn:89 | can't tell (there by 2026-09-27) | playtest |

Yours:

### `pictures/demo_notice_board.tscn`

| # | Now | Where | Who | Build |
|---|---|---|---|---|
| R2.239 | `The Guard Room` | pictures/demo_notice_board.tscn:14 | can't tell (there by 2026-09-27) | playtest |
| R2.240 | `WANTED↵↵A cat-eared thief↵in a red scarf.↵↵Reward:↵50 gold` | pictures/demo_notice_board.tscn:49 | can't tell (there by 2026-09-27) | playtest |
| R2.241 | `DUTY ROSTER↵↵North corridor - Priest↵Main hall - Barbarian↵East room - Barbarian` | pictures/demo_notice_board.tscn:75 | can't tell (there by 2026-09-27) | playtest |
| R2.242 | `(a scrap of map)` | pictures/demo_notice_board.tscn:99 | can't tell (there by 2026-09-27) | playtest |
| R2.243 | `STRONGBOX` | pictures/demo_notice_board.tscn:119 | can't tell (there by 2026-09-27) | playtest |
| R2.244 | `(blown open)` | pictures/demo_notice_board.tscn:146 | can't tell (there by 2026-09-27) | playtest |
| R2.245 | `Wanted poster` | pictures/demo_notice_board.tscn:156 | can't tell (there by 2026-09-27) | playtest |
| R2.246 | `WANTED: a cat-eared thief in a red scarf. A good likeness, sadly.` | pictures/demo_notice_board.tscn:157 | can't tell (there by 2026-09-27) | playtest |
| R2.247 | `Duty roster` | pictures/demo_notice_board.tscn:166 | can't tell (there by 2026-09-27) | playtest |
| R2.248 | `A Priest on the north corridor, a Barbarian in the main hall, another in the east room. Good to know.` | pictures/demo_notice_board.tscn:167 | can't tell (there by 2026-09-27) | playtest |
| R2.249 | `Scrap of map` | pictures/demo_notice_board.tscn:176 | can't tell (there by 2026-09-27) | playtest |
| R2.250 | `Strongbox` | pictures/demo_notice_board.tscn:186 | can't tell (there by 2026-09-27) | playtest |
| R2.251 | `Locked tight. It would take something with a bit of a bang.` | pictures/demo_notice_board.tscn:187 | can't tell (there by 2026-09-27) | playtest |
| R2.252 | `The lock gives with a bang. Something rattles inside.` | pictures/demo_notice_board.tscn:190 | can't tell (there by 2026-09-27) | playtest |
| R2.253 | `That won't open it.` | pictures/demo_notice_board.tscn:191 | can't tell (there by 2026-09-27) | playtest |

Yours:

### `pictures/lab_workbench.tscn`

| # | Now | Where | Who | Build |
|---|---|---|---|---|
| R2.254 | `Prometheus's Workbench` | pictures/lab_workbench.tscn:14 | mine | playtest |
| R2.255 | `Notes` | pictures/lab_workbench.tscn:83 | mine | playtest |
| R2.256 | `Pages of his own handwriting, most of it crossed out. One line underlined three times: 'The seal remembers how you hum, not who you are.'` | pictures/lab_workbench.tscn:84 | mine | playtest |
| R2.257 | `Strongbox` | pictures/lab_workbench.tscn:93 | mine | playtest |
| R2.258 | `It opens with a sigh. Inside, wrapped in cloth: a Wildfire Gate Nade he made and forgot.` | pictures/lab_workbench.tscn:94 | mine | playtest |

Yours:

## R3. What the fight's code writes

`combat/`: the log, why a move is refused, the prompt's and the tooltips' rules lines, what is said over a figure.

### `combat/Combat.gd`

| # | Now | Where | Who | Build |
|---|---|---|---|---|
| R3.1 | `<…> has been paid to fight for the party.` | combat/Combat.gd:252 | mine | both |
| R3.2 | `<…> opens with <…>!` | combat/Combat.gd:522 | mine | both |
| R3.3 | `<…>'s <…> falls short.` | combat/Combat.gd:530 | mine | both |
| R3.4 | `<…> is <…> and loses their turn.` | combat/Combat.gd:597,6860 | mine | both |
| R3.5 | `<…> slips into the order right after <…>.` | combat/Combat.gd:1045 | mine | both |
| R3.6 | `spare castings` | combat/Combat.gd:1462 | mine | both |
| R3.7 | `IX` | combat/Combat.gd:1521 | mine | both |
| R3.8 | `VIII` | combat/Combat.gd:1521 | mine | both |
| R3.9 | `VII` | combat/Combat.gd:1521 | mine | both |
| R3.10 | `VI` | combat/Combat.gd:1521 | Codex's (2026-12-14) | both |
| R3.11 | `IV` | combat/Combat.gd:1521 | Codex's (2026-12-13) | both |
| R3.12 | `III` | combat/Combat.gd:1521 | mine | both |
| R3.13 | `II` | combat/Combat.gd:1521 | mine | both |
| R3.14 | `<…> has not learned <…> yet.` | combat/Combat.gd:2235 | can't tell (there by 2026-09-27) | both |
| R3.15 | `<…> cannot cast <…> here.` | combat/Combat.gd:2242 | mine | both |
| R3.16 | `<…> has no <…> left for <…>.` | combat/Combat.gd:2244 | can't tell (there by 2026-09-27) | both |
| R3.17 | `There is nothing there for <…> to use.` | combat/Combat.gd:2259,11105 | mine | both |
| R3.18 | `<…> jumps down.` | combat/Combat.gd:2380 | mine | both |
| R3.19 | `<…> is stopped before <…> lands.` | combat/Combat.gd:2476 | mine | both |
| R3.20 | `<…> missed <…>.` | combat/Combat.gd:2563 | can't tell (there by 2026-09-27) | both |
| R3.21 | `{0} hit nothing.` | combat/Combat.gd:2698 | can't tell (there by 2026-09-27) | both |
| R3.22 | `{0} is consumed by its own {1}!` | combat/Combat.gd:2758 | can't tell (there by 2026-09-27) | both |
| R3.23 | `<…> steps away.` | combat/Combat.gd:2774 | mine | both |
| R3.24 | `<…> steps in after them.` | combat/Combat.gd:2780 | mine | both |
| R3.25 | `<…> has their action back.` | combat/Combat.gd:2799 | mine | both |
| R3.26 | `<…> moves unseen - nothing can react to them this turn.` | combat/Combat.gd:2824 | can't tell (there by 2026-09-27) | both |
| R3.27 | `Target too far to attack.` | combat/Combat.gd:2852 | can't tell (there by 2026-09-27) | both |
| R3.28 | `<…> spends one of <…> (<number> left).` | combat/Combat.gd:2878 | mine | both |
| R3.29 | `<…> spends <…>.` | combat/Combat.gd:2895,3032,24702 | can't tell (there by 2026-09-27) | both |
| R3.30 | `<…> holds their reaction.` | combat/Combat.gd:2998,18202,24374,24378 | can't tell (there by 2026-09-27) | both |
| R3.31 | `<…> steps in front of <…>!` | combat/Combat.gd:3023 | mine | both |
| R3.32 | `{0} reacts as {1} leaves range!` | combat/Combat.gd:3036 | can't tell (there by 2026-09-27) | both |
| R3.33 | `<…> reacts with <…> - <…>!` | combat/Combat.gd:3041 | mine | both |
| R3.34 | `{0} missed.` | combat/Combat.gd:3148 | can't tell (there by 2026-09-27) | both |
| R3.35 | `It passes through <…> as if nothing were there.` | combat/Combat.gd:3595 | mine | both |
| R3.36 | `Untouched` | combat/Combat.gd:3596 | mine | both |
| R3.37 | `a lingering wound` | combat/Combat.gd:3683,5255,6263 | can't tell (there by 2026-09-27) | both |
| R3.38 | `<…> stays up: <…>.` | combat/Combat.gd:3706 | mine | both |
| R3.39 | `held fast, they could not make it` | combat/Combat.gd:3782 | mine | both |
| R3.40 | `their next element raised` | combat/Combat.gd:3802 | can't tell (there by 2026-09-27) | both |
| R3.41 | `+<number>% Output Efficiency for <…> against them` | combat/Combat.gd:3843 | mine | both |
| R3.42 | `<…> is the last one standing - there is nobody else to slip behind.` | combat/Combat.gd:3862 | can't tell (there by 2026-09-27) | both |
| R3.43 | `<…> is the last of their side in sight - there is nobody else to draw the eye.` | combat/Combat.gd:3865,4402 | mine | both |
| R3.44 | `<…> is marked, and cannot slip away.` | combat/Combat.gd:3868 | mine | both |
| R3.45 | `<…> cannot slip away while they are being watched.` | combat/Combat.gd:3872 | can't tell (there by 2026-09-27) | both |
| R3.46 | `<…> arrests <…>, who throws down their weapons.` | combat/Combat.gd:3900 | mine | both |
| R3.47 | `Arrested!` | combat/Combat.gd:3901 | mine | both |
| R3.48 | `They` | combat/Combat.gd:3961,4021,4025,4527,4529,4533,7152,7230,9731,10365,12659,12673,12688,20699,20726,20728,22746,24646,26090 | can't tell (there by 2026-09-27) | both |
| R3.49 | `<…> is already down` | combat/Combat.gd:3963 | mine | both |
| R3.50 | `<…> cannot lie down` | combat/Combat.gd:3965 | mine | both |
| R3.51 | `<…> is not on the ground` | combat/Combat.gd:3967 | mine | both |
| R3.52 | `Nowhere for <…> to lie down` | combat/Combat.gd:3969 | mine | both |
| R3.53 | `<…> drops prone.` | combat/Combat.gd:3978 | mine | both |
| R3.54 | `<…> is on their feet` | combat/Combat.gd:4021 | mine | both |
| R3.55 | `<…> cannot get up while <…>` | combat/Combat.gd:4025 | mine | both |
| R3.56 | `Getting up takes <number> movement, and <…> has <number> left` | combat/Combat.gd:4027 | mine | both |
| R3.57 | `<…> gets up.` | combat/Combat.gd:4040 | mine | both |
| R3.58 | `Prone: no cover from this` | combat/Combat.gd:4096 | mine | both |
| R3.59 | `Prone: takes x<…>` | combat/Combat.gd:4097 | mine | both |
| R3.60 | `<…>'s last image is gone, and <…> is in plain sight again.` | combat/Combat.gd:4259 | mine | both |
| R3.61 | `<…> is the last one standing, and can hide no longer.` | combat/Combat.gd:4318 | can't tell (there by 2026-09-27) | both |
| R3.62 | `<…> can hide no longer - nobody on their side is left in sight.` | combat/Combat.gd:4330 | mine | both |
| R3.63 | `<…> is spotted!` | combat/Combat.gd:4339 | can't tell (there by 2026-09-27) | both |
| R3.64 | `<…> is marked, and cannot go unseen` | combat/Combat.gd:4382 | mine | both |
| R3.65 | `<…> is invisible already` | combat/Combat.gd:4384 | mine | both |
| R3.66 | `<…> is the last of their side in sight - there is nobody else to draw the eye` | combat/Combat.gd:4389 | mine | both |
| R3.67 | `<…> is marked, and cannot go unseen.` | combat/Combat.gd:4397 | mine | both |
| R3.68 | `<…> acts against the enemy, and flickers back into sight.` | combat/Combat.gd:4417 | mine | both |
| R3.69 | `<…> gives themselves away.` | combat/Combat.gd:4434 | mine | both |
| R3.70 | `goes down, and looks dead to the other side` | combat/Combat.gd:4480 | mine | both |
| R3.71 | `<…> no longer looks dead.` | combat/Combat.gd:4497 | mine | both |
| R3.72 | `<…> has no way of passing for somebody else here` | combat/Combat.gd:4527 | mine | both |
| R3.73 | `<…> is in disguise already` | combat/Combat.gd:4529 | mine | both |
| R3.74 | `<…> carries nothing that would pass here` | combat/Combat.gd:4533 | mine | both |
| R3.75 | `<…> slips into the <…>, and walks out as one of them.` | combat/Combat.gd:4548 | mine | both |
| R3.76 | `<…> calls up <…> into the fight.` | combat/Combat.gd:4573 | mine | both |
| R3.77 | `<…> sends their double away.` | combat/Combat.gd:4722 | mine | both |
| R3.78 | `<…> turns aside, to see what that was.` | combat/Combat.gd:4754 | mine | both |
| R3.79 | `<…> is <…>.` | combat/Combat.gd:4766,11039 | mine | both |
| R3.80 | `<…> stands on the false ground, unharmed.` | combat/Combat.gd:4826 | mine | both |
| R3.81 | `is seen for what it is` | combat/Combat.gd:4827 | mine | both |
| R3.82 | `<…> used <…> on <…>, inflicting <…>.` | combat/Combat.gd:5099 | can't tell (there by 2026-09-27) | both |
| R3.83 | `<…> inflicted <…> on <…>.` | combat/Combat.gd:5102 | can't tell (there by 2026-09-27) | both |
| R3.84 | `{0} cleansed {1} effect(s) from {2}` | combat/Combat.gd:5181 | can't tell (there by 2026-09-27) | both |
| R3.85 | `Which of what is on <…> comes off?<…>` | combat/Combat.gd:5237 | mine | both |
| R3.86 | `<…> (<number> turn<…> left)` | combat/Combat.gd:5267 | mine | both |
| R3.87 | `<…> cannot shift <…> from on top of it.` | combat/Combat.gd:5726 | mine | both |
| R3.88 | `<…> holds the line, and does not give ground.` | combat/Combat.gd:5735 | mine | both |
| R3.89 | `Held` | combat/Combat.gd:5736 | mine | both |
| R3.90 | `{0} {1} {2} {3} tile(s)` | combat/Combat.gd:5758 | can't tell (there by 2026-09-27) | both |
| R3.91 | `slammed into an obstacle` | combat/Combat.gd:5791 | can't tell (there by 2026-09-27) | both |
| R3.92 | `slammed into <…>` | combat/Combat.gd:5797 | can't tell (there by 2026-09-27) | both |
| R3.93 | `was slammed into by <…>` | combat/Combat.gd:5801 | can't tell (there by 2026-09-27) | both |
| R3.94 | `cannot be shifted from on top of it` | combat/Combat.gd:6016 | mine | both |
| R3.95 | `nowhere to shove them from` | combat/Combat.gd:6018 | mine | both |
| R3.96 | `immune to being shoved` | combat/Combat.gd:6020 | mine | both |
| R3.97 | `holds the line` | combat/Combat.gd:6022 | mine | both |
| R3.98 | `{0} {1}, taking {2} damage` | combat/Combat.gd:6063 | can't tell (there by 2026-09-27) | both |
| R3.99 | `<…> stops believing in the <…>.` | combat/Combat.gd:6155 | mine | both |
| R3.100 | `<…> took <number> <…> damage<…> from <…>.` | combat/Combat.gd:6248 | can't tell (there by 2026-09-27) | both |
| R3.101 | `<…> took <number> <…> damage<…> from a lingering effect (<…>).` | combat/Combat.gd:6266 | can't tell (there by 2026-09-27) | both |
| R3.102 | `<…> joins the fight.` | combat/Combat.gd:6539 | can't tell (there by 2026-09-27) | both |
| R3.103 | `the moment passed` | combat/Combat.gd:6820 | mine | both |
| R3.104 | `<…> is blown <number> tile(s) off course.` | combat/Combat.gd:7057 | can't tell (there by 2026-09-27) | both |
| R3.105 | `Deadly` | combat/Combat.gd:7090 | Codex's (2026-12-14) | both |
| R3.106 | `Down and right` | combat/Combat.gd:7094 | mine | both |
| R3.107 | `Down` | combat/Combat.gd:7094 | mine | both |
| R3.108 | `Down and left` | combat/Combat.gd:7094 | mine | both |
| R3.109 | `Up and left` | combat/Combat.gd:7094 | mine | both |
| R3.110 | `Defeat! <…>.` | combat/Combat.gd:7353 | mine | both |
| R3.111 | `Draw - both sides have fallen.` | combat/Combat.gd:7355 | can't tell (there by 2026-09-27) | both |
| R3.112 | `Victory! All enemies have been defeated.` | combat/Combat.gd:7357 | can't tell (there by 2026-09-27) | both |
| R3.113 | `Defeat! Your party has fallen.` | combat/Combat.gd:7359 | can't tell (there by 2026-09-27) | both |
| R3.114 | `<…> finishes on a wounded foe, and mends with +100% Output Efficiency.` | combat/Combat.gd:8197 | mine | both |
| R3.115 | `<…> finds no way to change those two over.` | combat/Combat.gd:8240 | mine | both |
| R3.116 | `<…> holds on to where they are.` | combat/Combat.gd:8247 | mine | both |
| R3.117 | `<…> and <…> have changed places.` | combat/Combat.gd:8263 | mine | both |
| R3.118 | `The <…> goes up!` | combat/Combat.gd:8287 | mine | both |
| R3.119 | `<…>'s Burn is over.` | combat/Combat.gd:8386 | mine | both |
| R3.120 | `<…> knows this one, and it costs her nothing.` | combat/Combat.gd:8423 | mine | both |
| R3.121 | `its power` | combat/Combat.gd:8579 | can't tell (there by 2026-09-27) | both |
| R3.122 | `the heal` | combat/Combat.gd:8601 | can't tell (there by 2026-09-27) | both |
| R3.123 | `the rest` | combat/Combat.gd:8612 | can't tell (there by 2026-09-27) | both |
| R3.124 | `The <…> takes no harm.` | combat/Combat.gd:8631 | mine | both |
| R3.125 | `The <…> holds. <…>` | combat/Combat.gd:8635 | mine | both |
| R3.126 | `<…> is caught, and their cover is blown!` | combat/Combat.gd:8660 | can't tell (there by 2026-09-27) | both |
| R3.127 | `<…> used <…> on <…>, healing <number>.` | combat/Combat.gd:8739 | can't tell (there by 2026-09-27) | both |
| R3.128 | `<…> healed <…> for <number>.` | combat/Combat.gd:8743 | can't tell (there by 2026-09-27) | both |
| R3.129 | `<…> recovers <number> as well.` | combat/Combat.gd:8756 | mine | both |
| R3.130 | `falls, and is gone` | combat/Combat.gd:8824 | mine | both |
| R3.131 | `{0} died.` | combat/Combat.gd:8851 | can't tell (there by 2026-09-27) | both |
| R3.132 | `<…> used <…>: <…> is back on their feet with <number> health - and <number>% weaker until a long rest.` | combat/Combat.gd:8995 | mine | both |
| R3.133 | `What it fights with` | combat/Combat.gd:9077 | mine | both |
| R3.134 | `What it carries` | combat/Combat.gd:9079 | mine | both |
| R3.135 | `<…> steals` | combat/Combat.gd:9128 | mine | both |
| R3.136 | `Which of <…>'s things does <…> take?` | combat/Combat.gd:9129 | mine | both |
| R3.137 | `<…> has nothing on them to steal.` | combat/Combat.gd:9163 | mine | both |
| R3.138 | `<…> has no room for anything <…> is carrying.` | combat/Combat.gd:9179 | mine | both |
| R3.139 | `Stolen` | combat/Combat.gd:9182 | mine | both |
| R3.140 | `<…> used <…>: empties <…>'s <…> - <…>.` | combat/Combat.gd:9186 | mine | both |
| R3.141 | `<…> has no free hand for <…> - packed away, for after the fight.` | combat/Combat.gd:9189 | mine | both |
| R3.142 | `<…> has no room for <…>, so <…> keeps it.` | combat/Combat.gd:9192 | mine | both |
| R3.143 | `<…> has what it came for, and runs for it!` | combat/Combat.gd:9196 | mine | both |
| R3.144 | `<…> is shaken out of it.` | combat/Combat.gd:9322 | mine | both |
| R3.145 | `<…> is overhealed by <number>, from <…>.` | combat/Combat.gd:9335 | mine | both |
| R3.146 | `<…> takes <number> of the blow meant for <…>.` | combat/Combat.gd:9384 | mine | both |
| R3.147 | `<…> can ward` | combat/Combat.gd:9416 | mine | both |
| R3.148 | `<…> is about to be hit by <…>. Ward them, for <number>% Damage Mitigation against it?↵This spends <…>'s one reaction until their next turn.` | combat/Combat.gd:9417 | mine | both |
| R3.149 | `<…> wards <…>.` | combat/Combat.gd:9423 | mine | both |
| R3.150 | `Spurred on` | combat/Combat.gd:9474 | mine | both |
| R3.151 | `The shock of it spreads from <…>.` | combat/Combat.gd:9527 | mine | both |
| R3.152 | `<…> is cast through the deepest gate already, and cannot be amplified.` | combat/Combat.gd:9672 | mine | both |
| R3.153 | `<…> amplifies <…> without opening a deeper gate.` | combat/Combat.gd:9677 | mine | both |
| R3.154 | `<…> has no deeper gate to amplify <…> with.` | combat/Combat.gd:9682 | mine | both |
| R3.155 | `Come to me` | combat/Combat.gd:9704 | mine | both |
| R3.156 | `Go away` | combat/Combat.gd:9704 | mine | both |
| R3.157 | `Fall prone` | combat/Combat.gd:9704 | mine | both |
| R3.158 | `Do nothing` | combat/Combat.gd:9704 | mine | both |
| R3.159 | `comes towards` | combat/Combat.gd:9706 | mine | both |
| R3.160 | `goes away from` | combat/Combat.gd:9706 | mine | both |
| R3.161 | `falls prone before` | combat/Combat.gd:9706 | mine | both |
| R3.162 | `stands idle before` | combat/Combat.gd:9706 | mine | both |
| R3.163 | `<…> is theirs to command. On their next turn they do this, and nothing else.` | combat/Combat.gd:9731 | mine | both |
| R3.164 | `<…> <…> <…>, as ordered.` | combat/Combat.gd:9761 | mine | both |
| R3.165 | `whoever ordered it` | combat/Combat.gd:9762 | mine | both |
| R3.166 | `<…> is confused, and lashes out at whoever is nearest.` | combat/Combat.gd:9793 | mine | both |
| R3.167 | `<…> looks round for the traitor, and finds nobody.` | combat/Combat.gd:9802 | mine | both |
| R3.168 | `<…> has been deceived, and turns on <…>.` | combat/Combat.gd:9804 | mine | both |
| R3.169 | `<…> <…> through the <…>.` | combat/Combat.gd:10062 | mine | both |
| R3.170 | `There is no room beside <…> for an image.` | combat/Combat.gd:10105 | mine | both |
| R3.171 | `There is no room there for an image of <…>.` | combat/Combat.gd:10108 | mine | both |
| R3.172 | `<…> (image)` | combat/Combat.gd:10114 | mine | both |
| R3.173 | `<…> used <…>: an image of <…> stands <…>.` | combat/Combat.gd:10145 | mine | both |
| R3.174 | `beside them` | combat/Combat.gd:10146 | can't tell (there by 2026-09-27) | both |
| R3.175 | `where it was put` | combat/Combat.gd:10146 | mine | both |
| R3.176 | `<…> used <…>.` | combat/Combat.gd:10149 | mine | both |
| R3.177 | `an illusion` | combat/Combat.gd:10149 | mine | both |
| R3.178 | `The image of <…> shatters.` | combat/Combat.gd:10168 | mine | both |
| R3.179 | `<…> is already readying <…>.` | combat/Combat.gd:10197 | mine | both |
| R3.180 | `<…> readies <…> - it lands at the start of their next turn.` | combat/Combat.gd:10216 | mine | both |
| R3.181 | `<…> calls <…>` | combat/Combat.gd:10227 | mine | both |
| R3.182 | `<…>'s <…> comes down!` | combat/Combat.gd:10262 | mine | both |
| R3.183 | `<…>'s <…> comes to nothing - <…>.` | combat/Combat.gd:10274 | mine | both |
| R3.184 | `<…> sets <…> down` | combat/Combat.gd:10312 | mine | both |
| R3.185 | `Somebody` | combat/Combat.gd:10312,21901 | can't tell (there by 2026-09-27) | both |
| R3.186 | `<…> shakes it off.` | combat/Combat.gd:10365 | mine | both |
| R3.187 | `Immune` | combat/Combat.gd:10386 | mine | both |
| R3.188 | `blocked condition` | combat/Combat.gd:10389 | mine | both |
| R3.189 | `<…> has forgotten <…>.` | combat/Combat.gd:10429 | mine | both |
| R3.190 | `<…><…> stands against you.` | combat/Combat.gd:10497 | mine | both |
| R3.191 | `<…> grows <…>.` | combat/Combat.gd:10552 | mine | both |
| R3.192 | `There is no room for anybody <…> calls.` | combat/Combat.gd:10626 | mine | both |
| R3.193 | `<…> calls <…> to its side.` | combat/Combat.gd:10629 | mine | both |
| R3.194 | `<…> <…> by <number><…>.` | combat/Combat.gd:10711 | mine | both |
| R3.195 | `is heaved back up, alive` | combat/Combat.gd:10749 | mine | both |
| R3.196 | `<…> is staggered! Every blow on it has +<number>% Output Efficiency<…> until <…> next turn.` | combat/Combat.gd:10757 | mine | both |
| R3.197 | `the next` | combat/Combat.gd:10758 | can't tell (there by 2026-09-27) | both |
| R3.198 | `<…> is staggered! It loses <…>, and every blow on it has +<number>% Output Efficiency until then.` | combat/Combat.gd:10760 | mine | both |
| R3.199 | `its next <number> turns` | combat/Combat.gd:10761 | mine | both |
| R3.200 | `<…> steadies itself - its stagger bar fills again.` | combat/Combat.gd:10779 | mine | both |
| R3.201 | `a hit` | combat/Combat.gd:10816 | can't tell (there by 2026-09-27) | both |
| R3.202 | `<…> - it comes down at the top of the next round. Get clear!` | combat/Combat.gd:10909 | mine | both |
| R3.203 | `<…> - from the next round, whoever starts a turn there is caught.` | combat/Combat.gd:10913 | mine | both |
| R3.204 | `<…> comes down!` | combat/Combat.gd:10955 | mine | both |
| R3.205 | `the arena` | combat/Combat.gd:11041 | mine | both |
| R3.206 | `is spent` | combat/Combat.gd:11115,11339 | can't tell (there by 2026-09-27) | both |
| R3.207 | `<…> turns the <…> into the <…>.` | combat/Combat.gd:11133 | mine | both |
| R3.208 | `The <…> goes off in <…>'s hands!` | combat/Combat.gd:11144 | mine | both |
| R3.209 | `<…> sets off the <…>.` | combat/Combat.gd:11148 | mine | both |
| R3.210 | `a thing on the map` | combat/Combat.gd:11151 | mine | both |
| R3.211 | `Only somebody who can hack can do that - <…> can't.` | combat/Combat.gd:11272 | mine | both |
| R3.212 | `Nobody there is winding anything up to hack.` | combat/Combat.gd:11285 | mine | both |
| R3.213 | `<…>'s spells are locked against hacking now.` | combat/Combat.gd:11288,24472 | mine | both |
| R3.214 | `hacked apart by <…>` | combat/Combat.gd:11306 | mine | both |
| R3.215 | `a hack` | combat/Combat.gd:11308 | mine | both |
| R3.216 | `<…>'s <…> goes off early!` | combat/Combat.gd:11313 | mine | both |
| R3.217 | `The <…> is locked against hacking now.` | combat/Combat.gd:11323 | mine | both |
| R3.218 | `The <…> <…>.` | combat/Combat.gd:11382,19968 | mine | both |
| R3.219 | `<…> takes <…>.` | combat/Combat.gd:11646 | mine | both |
| R3.220 | `Blocks` | combat/Combat.gd:11699 | Codex's (2026-12-14) | both |
| R3.221 | `<…> bursts through the <…>!` | combat/Combat.gd:11773 | mine | both |
| R3.222 | `<…> shoulders <…> aside!` | combat/Combat.gd:11832 | mine | both |
| R3.223 | `<…> runs to <…>!` | combat/Combat.gd:11922 | mine | both |
| R3.224 | `<…> can only charge in a straight line.` | combat/Combat.gd:12017 | mine | both |
| R3.225 | `<…> charges!` | combat/Combat.gd:12030 | mine | both |
| R3.226 | `<…> drives <…> aside!` | combat/Combat.gd:12071 | mine | both |
| R3.227 | `<…> smashes through the <…>!` | combat/Combat.gd:12079 | mine | both |
| R3.228 | `<…> stops the charge, and takes the whole of it!` | combat/Combat.gd:12103 | mine | both |
| R3.229 | `<…>'s guard is broken!` | combat/Combat.gd:12138 | mine | both |
| R3.230 | `<…> has forgotten <…> for now (Lethe).` | combat/Combat.gd:12659 | mine | both |
| R3.231 | `<…> takes a whole turn.` | combat/Combat.gd:12665 | mine | both |
| R3.232 | `Only while <…> burns` | combat/Combat.gd:12667 | mine | both |
| R3.233 | `<…> only goes off as a reaction - when <…>.` | combat/Combat.gd:12669 | mine | both |
| R3.234 | `<…> only goes from a Dim or Dark Area.` | combat/Combat.gd:12671 | mine | both |
| R3.235 | `<…> cannot cast spells here.` | combat/Combat.gd:12673 | mine | both |
| R3.236 | `Only somebody who knows <…>, or could learn it, can use this - <…> can't.` | combat/Combat.gd:12675 | mine | both |
| R3.237 | `Nobody on <…>'s side has fallen, so <…> would do nothing.` | combat/Combat.gd:12678 | mine | both |
| R3.238 | `Nobody against <…> is carrying anything, so <…> would do nothing.` | combat/Combat.gd:12680 | mine | both |
| R3.239 | `<…> can't move while <…>, so <…> would do nothing.` | combat/Combat.gd:12687 | can't tell (there by 2026-09-27) | both |
| R3.240 | `<…> drinks a <…>.` | combat/Combat.gd:13698 | mine | both |
| R3.241 | `<…> already has <…> measured.` | combat/Combat.gd:14663 | can't tell (there by 2026-09-27) | both |
| R3.242 | `<…> takes the measure of <…> with the blow - press C to read them.` | combat/Combat.gd:14665 | mine | both |
| R3.243 | `<…> studies <…>, and can read them in full - press C.` | combat/Combat.gd:14667 | can't tell (there by 2026-09-27) | both |
| R3.244 | `<…> twists out of <…>'s grab.` | combat/Combat.gd:14703 | mine | both |
| R3.245 | `<…> used their last <…>.` | combat/Combat.gd:15118 | can't tell (there by 2026-09-27) | both |
| R3.246 | `<…> has <number> <…> left.` | combat/Combat.gd:15120 | can't tell (there by 2026-09-27) | both |
| R3.247 | `<…> is somewhere else.` | combat/Combat.gd:15146 | can't tell (there by 2026-09-27) | both |
| R3.248 | `changing sides` | combat/Combat.gd:15292,15293 | mine | both |
| R3.249 | `<…> remembers who they answer to, and turns back.` | combat/Combat.gd:15318 | mine | both |
| R3.250 | `With nobody left to fight for, <…> turns back.` | combat/Combat.gd:15334 | mine | both |
| R3.251 | `There is nothing to read there.` | combat/Combat.gd:15427 | mine | both |
| R3.252 | `<…> reads <…>: all they mean to do is bring down their <…>.` | combat/Combat.gd:15433 | mine | both |
| R3.253 | `<…> reads <…>: <…>.` | combat/Combat.gd:15446 | mine | both |
| R3.254 | `, then` | combat/Combat.gd:15581 | can't tell (there by 2026-09-27) | both |
| R3.255 | `The party managed to change the future that <…> foresaw and <…><…> is forced to adapt.` | combat/Combat.gd:15664 | mine | both |
| R3.256 | `the` | combat/Combat.gd:15665 | can't tell (there by 2026-09-27) | both |
| R3.257 | `Future changed!` | combat/Combat.gd:15677 | mine | both |
| R3.258 | `<…> turned from <…>, and is <…>.` | combat/Combat.gd:15747 | mine | both |
| R3.259 | `<…> gets off that ground.` | combat/Combat.gd:16252 | mine | both |
| R3.260 | `<…> slaps <…> awake.` | combat/Combat.gd:16266 | mine | both |
| R3.261 | `<…> goes looking.` | combat/Combat.gd:16396 | mine | both |
| R3.262 | `<…> makes for the light.` | combat/Combat.gd:16428 | mine | both |
| R3.263 | `<…> looks round for its orders, and nobody gives any.` | combat/Combat.gd:16497 | mine | both |
| R3.264 | `<…> picks out <…>.` | combat/Combat.gd:16527 | mine | both |
| R3.265 | `Marked` | combat/Combat.gd:16528 | mine | both |
| R3.266 | `<…> throws themselves in front of <…>!` | combat/Combat.gd:16565 | mine | both |
| R3.267 | `<…> hangs back, waiting for the others.` | combat/Combat.gd:16623 | mine | both |
| R3.268 | `<…> goes back to <…>.` | combat/Combat.gd:16644 | mine | both |
| R3.269 | `<…> has seen it for what it is, and its side will not be fooled again.` | combat/Combat.gd:16711 | mine | both |
| R3.270 | `<…> turns to undo the dark.` | combat/Combat.gd:17115 | mine | both |
| R3.271 | `<…> turns to undo the magic on <…>.` | combat/Combat.gd:17117 | mine | both |
| R3.272 | `<…> only goes off as a reaction` | combat/Combat.gd:17136 | mine | both |
| R3.273 | `<…> only while <…> burns` | combat/Combat.gd:17141 | mine | both |
| R3.274 | `<…> goes only in a straight line` | combat/Combat.gd:17143 | mine | both |
| R3.275 | `<…> cannot be talked down` | combat/Combat.gd:17148 | mine | both |
| R3.276 | `<…>'s nerve still holds` | combat/Combat.gd:17150 | mine | both |
| R3.277 | `<…> only goes from a Dim or Dark Area` | combat/Combat.gd:17157 | mine | both |
| R3.278 | `<…> only goes to a Dim or Dark Area` | combat/Combat.gd:17159 | mine | both |
| R3.279 | `That is a wall` | combat/Combat.gd:17167 | mine | both |
| R3.280 | `<…> is spent until a short rest` | combat/Combat.gd:17173 | mine | both |
| R3.281 | `Only on somebody <…> has read` | combat/Combat.gd:17178 | mine | both |
| R3.282 | `A trap needs bare ground` | combat/Combat.gd:17181 | mine | both |
| R3.283 | `No spell's work on the ground there to undo` | combat/Combat.gd:17185 | mine | both |
| R3.284 | `Nothing to take there` | combat/Combat.gd:17188 | mine | both |
| R3.285 | `Only a summon of <…>'s can be commanded` | combat/Combat.gd:17203 | mine | both |
| R3.286 | `<…> has had its moment this turn` | combat/Combat.gd:17205 | mine | both |
| R3.287 | `One summon at a time` | combat/Combat.gd:17207 | mine | both |
| R3.288 | `Inside <…>, there is only <…> to hit` | combat/Combat.gd:17213 | mine | both |
| R3.289 | `<…> reaches along one floor only` | combat/Combat.gd:17219 | mine | both |
| R3.290 | `The floor is in the way` | combat/Combat.gd:17221,24677 | mine | both |
| R3.291 | `<…> has to have hold of them first` | combat/Combat.gd:17226 | mine | both |
| R3.292 | `Nobody there to talk to` | combat/Combat.gd:17235 | mine | both |
| R3.293 | `<…> cannot be talked round` | combat/Combat.gd:17237 | mine | both |
| R3.294 | `The party has nothing on <…> to use - learn something about them first` | combat/Combat.gd:17239 | mine | both |
| R3.295 | `<…>'s <…> can't be hacked` | combat/Combat.gd:17246 | mine | both |
| R3.296 | `their leader is down` | combat/Combat.gd:17366 | mine | both |
| R3.297 | `half their side is down` | combat/Combat.gd:17368 | mine | both |
| R3.298 | `badly hurt` | combat/Combat.gd:17371 | mine | both |
| R3.299 | `Broken!` | combat/Combat.gd:17399 | mine | both |
| R3.300 | `<…> breaks - <…> - and throws down their weapons.` | combat/Combat.gd:17401 | mine | both |
| R3.301 | `<…> breaks - <…> - and looks for a way out. There is none.` | combat/Combat.gd:17404 | mine | both |
| R3.302 | `<…> breaks - <…> - and runs for it!` | combat/Combat.gd:17408 | mine | both |
| R3.303 | `<…> shakes <…>'s nerve (<number> of <number>).` | combat/Combat.gd:17424 | mine | both |
| R3.304 | `<…> flees the field.` | combat/Combat.gd:17478 | mine | both |
| R3.305 | `<…> surrenders, and is taken.` | combat/Combat.gd:17480 | mine | both |
| R3.306 | `<…> is knocked out - taken alive.` | combat/Combat.gd:17482 | mine | both |
| R3.307 | `Nobody there to pay` | combat/Combat.gd:17544 | mine | both |
| R3.308 | `<…> cannot be bought` | combat/Combat.gd:17547 | mine | both |
| R3.309 | `<…> wants <number> gold - the party has <number>` | combat/Combat.gd:17549 | mine | both |
| R3.310 | `<…> pays <…> <number> gold to walk away.` | combat/Combat.gd:17561 | mine | both |
| R3.311 | `Nobody there to get hold of` | combat/Combat.gd:17607 | mine | both |
| R3.312 | `Nothing there to get hold of` | combat/Combat.gd:17611 | mine | both |
| R3.313 | `<…> is up on somebody else` | combat/Combat.gd:17613 | mine | both |
| R3.314 | `Nobody to throw there` | combat/Combat.gd:17615 | mine | both |
| R3.315 | `<…> is too big for <…> to <…>` | combat/Combat.gd:17621 | mine | both |
| R3.316 | `get hold of` | combat/Combat.gd:17621 | mine | both |
| R3.317 | `<…> cannot be held` | combat/Combat.gd:17624 | mine | both |
| R3.318 | `<…> is not big enough to climb - <…> or bigger` | combat/Combat.gd:17626 | mine | both |
| R3.319 | `<…> cannot be climbed` | combat/Combat.gd:17628 | mine | both |
| R3.320 | `<…> is already up on somebody` | combat/Combat.gd:17630 | mine | both |
| R3.321 | `<…> cannot throw anybody there.` | combat/Combat.gd:17737 | mine | both |
| R3.322 | `<…> throws <…>, who lands ready.` | combat/Combat.gd:17769 | mine | both |
| R3.323 | `<…> hurls <…>!` | combat/Combat.gd:17774 | mine | both |
| R3.324 | `<…> hurls <…> into <…>!` | combat/Combat.gd:17776 | mine | both |
| R3.325 | `There is nothing to climb` | combat/Combat.gd:17796 | mine | both |
| R3.326 | `<…> climbs up onto <…>!` | combat/Combat.gd:17813 | mine | both |
| R3.327 | `<…> bucks and thrashes to throw <…> off!` | combat/Combat.gd:17892 | mine | both |
| R3.328 | `<…> holds on.` | combat/Combat.gd:17899 | mine | both |
| R3.329 | `<…> claws their way out of <…>.` | combat/Combat.gd:17946 | mine | both |
| R3.330 | `<…> jumps clear of <…>.` | combat/Combat.gd:17948 | mine | both |
| R3.331 | `<…> lets go of <…>` | combat/Combat.gd:18040 | mine | both |
| R3.332 | `<…> is torn free of <…>'s grip` | combat/Combat.gd:18065 | mine | both |
| R3.333 | `<…> loses hold of <…>` | combat/Combat.gd:18067 | mine | both |
| R3.334 | `<…> is no longer held` | combat/Combat.gd:18079 | mine | both |
| R3.335 | `<…> is not held by <…>.` | combat/Combat.gd:18085 | mine | both |
| R3.336 | `<…> breaks free of <…>'s grip` | combat/Combat.gd:18091 | mine | both |
| R3.337 | `<…> strains against <…>'s grip, and cannot break it.` | combat/Combat.gd:18093 | mine | both |
| R3.338 | `<…> drags <…> back.` | combat/Combat.gd:18105 | mine | both |
| R3.339 | `<…> drags <…> along.` | combat/Combat.gd:18152 | mine | both |
| R3.340 | `the floor <…>` | combat/Combat.gd:18518 | mine | both |
| R3.341 | `climbs up` | combat/Combat.gd:18520,18522 | mine | both |
| R3.342 | `drops down` | combat/Combat.gd:18520 | mine | both |
| R3.343 | `steps down` | combat/Combat.gd:18522 | mine | both |
| R3.344 | `Bigger!` | combat/Combat.gd:18647 | mine | both |
| R3.345 | `Smaller` | combat/Combat.gd:18647 | mine | both |
| R3.346 | `shrinks back` | combat/Combat.gd:18649 | mine | both |
| R3.347 | `<…> can grow no bigger.` | combat/Combat.gd:18685 | mine | both |
| R3.348 | `<…> can get no smaller.` | combat/Combat.gd:18688 | mine | both |
| R3.349 | `There is no room for <…> to grow.` | combat/Combat.gd:18701 | mine | both |
| R3.350 | `<…>'s heal lifts <…> from <…>.` | combat/Combat.gd:18908 | mine | both |
| R3.351 | `Guided` | combat/Combat.gd:18921 | mine | both |
| R3.352 | `<…> mends <number>.` | combat/Combat.gd:18945 | mine | both |
| R3.353 | `<…> mends <number> in the light.` | combat/Combat.gd:18964 | mine | both |
| R3.354 | `<…> is not done yet: <…> falls, and she goes on.` | combat/Combat.gd:19127 | mine | both |
| R3.355 | `<…> is gone again before anybody can find him.` | combat/Combat.gd:19143 | mine | both |
| R3.356 | `<…> is <…> by the impact.` | combat/Combat.gd:19168 | mine | both |
| R3.357 | `<…>'s guard covers <…> too.` | combat/Combat.gd:19189 | mine | both |
| R3.358 | `<…> throws herself in the way: <number> of the blow that would have felled <…> is hers.` | combat/Combat.gd:19224 | mine | both |
| R3.359 | `<…>'s <…> would fell <…>` | combat/Combat.gd:19269 | mine | both |
| R3.360 | `<…>'s blow finds only an illusion of <…>.` | combat/Combat.gd:19285 | mine | both |
| R3.361 | `<…> strikes <…>'s phantom, and it passes through nothing.` | combat/Combat.gd:19292 | mine | both |
| R3.362 | `<…> strikes a reflection of <…>, and it shatters (<number> left).` | combat/Combat.gd:19302 | mine | both |
| R3.363 | `<…> strikes an afterimage - <…> was never there.` | combat/Combat.gd:19307 | mine | both |
| R3.364 | `<…> strikes a copy of <…>, and misses.` | combat/Combat.gd:19313 | mine | both |
| R3.365 | `<…>'s shot sets the <…> off.` | combat/Combat.gd:19329 | mine | both |
| R3.366 | `<…>'s blade carries a spell with it.` | combat/Combat.gd:19339 | mine | both |
| R3.367 | `The <…> leaps to <…>.` | combat/Combat.gd:19403 | mine | both |
| R3.368 | `<…>'s <…> comes through the gate twice.` | combat/Combat.gd:19427 | mine | both |
| R3.369 | `Righteous: <…> is mended for <number>.` | combat/Combat.gd:19469 | mine | both |
| R3.370 | `<…>'s shield of light fades.` | combat/Combat.gd:19528 | mine | both |
| R3.371 | `fades - it was never there` | combat/Combat.gd:19533 | mine | both |
| R3.372 | `The <…> spreads from <…> to <…>.` | combat/Combat.gd:19559 | mine | both |
| R3.373 | `Nothing of <…>'s is lingering on anybody.` | combat/Combat.gd:19592 | mine | both |
| R3.374 | `<…> sets <…>.` | combat/Combat.gd:19660 | mine | both |
| R3.375 | `a trap` | combat/Combat.gd:19660,19690 | mine | both |
| R3.376 | `<number> traps` | combat/Combat.gd:19660 | mine | both |
| R3.377 | `There is no room for a trap there.` | combat/Combat.gd:19662 | mine | both |
| R3.378 | `<…> walks into a trap!` | combat/Combat.gd:19691 | mine | both |
| R3.379 | `<…> taken up` | combat/Combat.gd:19752 | mine | both |
| R3.380 | `<…> carries it on their weapon.` | combat/Combat.gd:19780 | mine | both |
| R3.381 | `<…> steps out of it, and can be seen again.` | combat/Combat.gd:19920 | mine | both |
| R3.382 | `fades from the ground` | combat/Combat.gd:19965 | mine | both |
| R3.383 | `what it held is gone` | combat/Combat.gd:19975 | mine | both |
| R3.384 | `The fire` | combat/Combat.gd:20054 | mine | both |
| R3.385 | `<…> destroyed` | combat/Combat.gd:20140 | mine | both |
| R3.386 | `The <…> on it <…> destroyed.` | combat/Combat.gd:20142 | mine | both |
| R3.387 | `The <…> throws <…> out.` | combat/Combat.gd:20246 | mine | both |
| R3.388 | `<…> moves the <…>.` | combat/Combat.gd:20312 | mine | both |
| R3.389 | `<…> lays bare <…>: <…> no longer.` | combat/Combat.gd:20484 | mine | both |
| R3.390 | `Something` | combat/Combat.gd:20484 | can't tell (there by 2026-09-27) | both |
| R3.391 | `Revealed` | combat/Combat.gd:20485 | mine | both |
| R3.392 | `the dark` | combat/Combat.gd:20498 | mine | both |
| R3.393 | `<…> is blown a tile down the wind.` | combat/Combat.gd:20682 | mine | both |
| R3.394 | `<…> cannot land` | combat/Combat.gd:20701 | mine | both |
| R3.395 | `<…> is not in the air` | combat/Combat.gd:20703 | mine | both |
| R3.396 | `Nowhere to land: <…> is over ground nobody can stand on` | combat/Combat.gd:20706 | mine | both |
| R3.397 | `<…> lands.` | combat/Combat.gd:20716 | mine | both |
| R3.398 | `Landed` | combat/Combat.gd:20717 | mine | both |
| R3.399 | `<…> is not on the ground to take off from` | combat/Combat.gd:20726 | mine | both |
| R3.400 | `<…> cannot get off the ground` | combat/Combat.gd:20728 | mine | both |
| R3.401 | `<…> takes to the air.` | combat/Combat.gd:20738 | mine | both |
| R3.402 | `Flying` | combat/Combat.gd:20739 | mine | both |
| R3.403 | `the rain` | combat/Combat.gd:20762 | mine | both |
| R3.404 | `<…> is soaked through.` | combat/Combat.gd:20763 | mine | both |
| R3.405 | `Water` | combat/Combat.gd:20820 | Codex's (2026-12-14) | both |
| R3.406 | `The plasma runs through the water.` | combat/Combat.gd:21078 | approved as is (17.3), changed since | both |
| R3.407 | `the ice` | combat/Combat.gd:21140 | mine | both |
| R3.408 | `Melts in <number> round<…>, or at once under fire` | combat/Combat.gd:21269 | approved as is (17.9) | both |
| R3.409 | `Wet floor under it` | combat/Combat.gd:21275 | mine | both |
| R3.410 | `Plasma on anybody in it runs through all of it` | combat/Combat.gd:21280,21284 | approved as is (17.7), changed since | both |
| R3.411 | `Nobody wades in it, or can swim` | combat/Combat.gd:21283 | mine | both |
| R3.412 | `Plasma through the water: <number> more in it take <number>%` | combat/Combat.gd:21296 | approved as is (17.10), changed since | both |
| R3.413 | `Freezes the wet floor for <number> rounds` | combat/Combat.gd:21303 | mine | both |
| R3.414 | `Burns` | combat/Combat.gd:21327 | can't tell (there by 2026-09-27) | both |
| R3.415 | `has nothing left to burn` | combat/Combat.gd:21496 | mine | both |
| R3.416 | `Fire` | combat/Combat.gd:21611 | can't tell (there by 2026-09-27) | both |
| R3.417 | `<…>, <…>: <…> lasts <…>` | combat/Combat.gd:21785 | mine | both |
| R3.418 | `x<…> as long` | combat/Combat.gd:21786 | mine | both |
| R3.419 | `The heat: <…> lasts <number> turn<…> longer` | combat/Combat.gd:21824 | approved as is (3.6) | both |
| R3.420 | `The cold: <…> lasts <number> turn<…> longer` | combat/Combat.gd:21827 | approved as is (3.7) | both |
| R3.421 | `Burning, <…> bursts through it with Physical <number> or more (has <number>)` | combat/Combat.gd:21884 | mine | both |
| R3.422 | `<…> - <number> more <…>` | combat/Combat.gd:21910 | mine | both |
| R3.423 | `turns of theirs` | combat/Combat.gd:21910 | mine | both |
| R3.424 | `not flying` | combat/Combat.gd:21926 | mine | both |
| R3.425 | `take fire damage by their own level` | combat/Combat.gd:21930 | mine | both |
| R3.426 | `Anyone who gets hit by a melee attack is pushed to the edge of the zone` | combat/Combat.gd:21960 | yours (4.15), changed when put in | both |
| R3.427 | `<…> shoots out the light.` | combat/Combat.gd:22271 | mine | both |
| R3.428 | `<…> has nowhere to hide from <…>.` | combat/Combat.gd:22302 | mine | both |
| R3.429 | `<…> takes <number> of what was meant for <…>.` | combat/Combat.gd:22460 | mine | both |
| R3.430 | `Which element is <…> to be warded against?` | combat/Combat.gd:22484 | mine | both |
| R3.431 | `<…> runs from <…> in terror.` | combat/Combat.gd:22509 | mine | both |
| R3.432 | `<…> (<number> left)` | combat/Combat.gd:22624 | mine | both |
| R3.433 | `<…> casts <…>` | combat/Combat.gd:22625,24457 | mine | both |
| R3.434 | `Through which gate? It undoes what came through that gate or a shallower one.` | combat/Combat.gd:22626 | mine | both |
| R3.435 | `<…> undoes the magic on <…>: <…>.` | combat/Combat.gd:22676 | mine | both |
| R3.436 | `Cast through <…>, it cannot reach what came through a deeper gate: <…>.` | combat/Combat.gd:22678 | mine | both |
| R3.437 | `There is nothing of a spell's on <…> to undo.` | combat/Combat.gd:22680 | mine | both |
| R3.438 | `The <…> came through a deeper gate than <…> - it holds.` | combat/Combat.gd:22693 | mine | both |
| R3.439 | `is dispelled by <…>` | combat/Combat.gd:22695 | mine | both |
| R3.440 | `There is no magic on the ground there to undo.` | combat/Combat.gd:22697 | mine | both |
| R3.441 | `<…> wears no pouch` | combat/Combat.gd:22746 | mine | both |
| R3.442 | `Nothing in <…>'s pouch to fight with` | combat/Combat.gd:22748 | mine | both |
| R3.443 | `No room on <…>'s baldric` | combat/Combat.gd:22750 | mine | both |
| R3.444 | `<…> rummages` | combat/Combat.gd:22761 | mine | both |
| R3.445 | `What does <…> take out of the pouch?` | combat/Combat.gd:22761 | mine | both |
| R3.446 | `<…> takes <…> out of the pouch and onto the baldric.` | combat/Combat.gd:22774 | mine | both |
| R3.447 | `<…> has no room for anything <…> carried.` | combat/Combat.gd:22846 | mine | both |
| R3.448 | `<…> loots <…>: <…>.` | combat/Combat.gd:22848 | mine | both |
| R3.449 | `There is no room for <…> to call <…>.` | combat/Combat.gd:23021 | mine | both |
| R3.450 | `calls up` | combat/Combat.gd:23048 | mine | both |
| R3.451 | `with them` | combat/Combat.gd:23048 | can't tell (there by 2026-09-27) | both |
| R3.452 | `<…> stands firm against <…>'s presence.` | combat/Combat.gd:23068 | mine | both |
| R3.453 | `<…>'s aura` | combat/Combat.gd:23070 | mine | both |
| R3.454 | `<…> is <…> by <…>'s presence.` | combat/Combat.gd:23071 | mine | both |
| R3.455 | `<…> is out of the fight` | combat/Combat.gd:23122 | mine | both |
| R3.456 | `fades as <…> goes` | combat/Combat.gd:23124 | mine | both |
| R3.457 | `<…> commands <…>.` | combat/Combat.gd:23141 | mine | both |
| R3.458 | `<…> turns to <…>` | combat/Combat.gd:23397 | mine | both |
| R3.459 | `torn by the pain` | combat/Combat.gd:23430 | mine | both |
| R3.460 | `there is nothing left for it to hold` | combat/Combat.gd:23440 | mine | both |
| R3.461 | `<…>'s tether to <…> snaps - <…>.` | combat/Combat.gd:23463 | mine | both |
| R3.462 | `is gone with the tether that held it` | combat/Combat.gd:23477 | mine | both |
| R3.463 | `The <…> fades with it.` | combat/Combat.gd:23483 | mine | both |
| R3.464 | `Ask <…> to end <…>` | combat/Combat.gd:23538 | mine | both |
| R3.465 | `End <…>` | combat/Combat.gd:23538 | mine | both |
| R3.466 | `<…> asks <…> to end <…>.` | combat/Combat.gd:23552 | mine | both |
| R3.467 | `<…> agrees to end <…>.` | combat/Combat.gd:23574 | mine | both |
| R3.468 | `<…> keeps <…> up.` | combat/Combat.gd:23574 | mine | both |
| R3.469 | `<…> folds itself <number> by <number> to fit.` | combat/Combat.gd:23730 | mine | both |
| R3.470 | `<…> is not in <…>'s grip - there is nothing to swallow.` | combat/Combat.gd:23787 | mine | both |
| R3.471 | `<…> is too big for <…> to swallow.` | combat/Combat.gd:23790 | mine | both |
| R3.472 | `<…> swallows <…> whole! They have <…> to get out.` | combat/Combat.gd:23838 | mine | both |
| R3.473 | `<…> is being digested - <…> left to get out.` | combat/Combat.gd:23939 | mine | both |
| R3.474 | `one more of its turns` | combat/Combat.gd:23940 | mine | both |
| R3.475 | `<…> devours what is left of <…>.` | combat/Combat.gd:24028 | mine | both |
| R3.476 | `<…> devours the <…>.` | combat/Combat.gd:24032 | mine | both |
| R3.477 | `<…> is fed - it heals <number>.` | combat/Combat.gd:24065 | mine | both |
| R3.478 | `<…> finds nothing left to eat - and tears into itself (<number>).` | combat/Combat.gd:24082 | mine | both |
| R3.479 | `<…>'s <…> grow<…> back!` | combat/Combat.gd:24133 | mine | both |
| R3.480 | `<…> regrown` | combat/Combat.gd:24134 | mine | both |
| R3.481 | `<…> steps into reach` | combat/Combat.gd:24395 | mine | both |
| R3.482 | `<…> steps into the watched cone` | combat/Combat.gd:24405 | mine | both |
| R3.483 | `<…> is casting nothing to cancel.` | combat/Combat.gd:24469 | mine | both |
| R3.484 | `<…> cancels <…>'s <…> - it comes to nothing!` | combat/Combat.gd:24475 | mine | both |
| R3.485 | `<…> keeps the gate it would have come through.` | combat/Combat.gd:24487 | mine | both |
| R3.486 | `<…> still has the <…> - it never went off.` | combat/Combat.gd:24491 | mine | both |
| R3.487 | `the blow that was foreseen comes` | combat/Combat.gd:24524 | mine | both |
| R3.488 | `<…> is about to hit <…>` | combat/Combat.gd:24529,24533 | mine | both |
| R3.489 | `<…> hits <…>` | combat/Combat.gd:24578 | mine | both |
| R3.490 | `<…> does not know that` | combat/Combat.gd:24646 | mine | both |
| R3.491 | `<…> already has <…> readied` | combat/Combat.gd:24648 | mine | both |
| R3.492 | `<…> has already used their main action` | combat/Combat.gd:24650 | mine | both |
| R3.493 | `<…> can't be readied` | combat/Combat.gd:24652 | mine | both |
| R3.494 | `<…> goes off by itself - it can't be readied` | combat/Combat.gd:24654 | mine | both |
| R3.495 | `<…> has not learned <…> yet` | combat/Combat.gd:24656 | mine | both |
| R3.496 | `<…> cannot cast spells here` | combat/Combat.gd:24658 | mine | both |
| R3.497 | `<…> has no <…> left for <…>` | combat/Combat.gd:24660 | mine | both |
| R3.498 | `Choose what it waits for` | combat/Combat.gd:24662 | mine | both |
| R3.499 | `Only something ranged that hurts can watch an area for enemies, or something for allies watch it for them` | combat/Combat.gd:24669 | mine | both |
| R3.500 | `Choose where the area goes` | combat/Combat.gd:24671 | mine | both |
| R3.501 | `Point it away from <…>` | combat/Combat.gd:24674 | mine | both |
| R3.502 | `<…> can't see anything that way` | combat/Combat.gd:24679 | mine | both |
| R3.503 | `Choose who to watch` | combat/Combat.gd:24682 | mine | both |
| R3.504 | `<…> can't see <…>` | combat/Combat.gd:24684 | mine | both |
| R3.505 | `<…> readies <…> - for when <…>.` | combat/Combat.gd:24711 | mine | both |
| R3.506 | `<…>'s readied <…> comes to nothing - <…>.` | combat/Combat.gd:24764 | mine | both |
| R3.507 | `<…>'s readied <…> comes to nothing: no spell can be cast there.` | combat/Combat.gd:24793 | mine | both |
| R3.508 | `<…>'s readied <…> goes off - <…>!` | combat/Combat.gd:24797 | mine | both |
| R3.509 | `<…> has nothing in reach from where they are held.` | combat/Combat.gd:25182 | mine | both |
| R3.510 | `<…> - broken` | combat/Combat.gd:25374 | mine | both |
| R3.511 | `<…> - <number> / <number> to break: <…><…>` | combat/Combat.gd:25378 | mine | both |
| R3.512 | `<…> - <number> to break: <…>` | combat/Combat.gd:25380 | mine | both |
| R3.513 | `<…>'s <…> is torn open!` | combat/Combat.gd:25434 | mine | both |
| R3.514 | `<…> broken!<…>` | combat/Combat.gd:25439 | mine | both |
| R3.515 | `+<number> stagger` | combat/Combat.gd:25439 | mine | both |
| R3.516 | `falls out of the torn belly, alive` | combat/Combat.gd:25445 | mine | both |
| R3.517 | `Tearing its <…> open staggers` | combat/Combat.gd:25448 | mine | both |
| R3.518 | `<…>'s <…> break<…> - <…>!` | combat/Combat.gd:25454 | mine | both |
| R3.519 | `<…> broken!` | combat/Combat.gd:25456 | mine | both |
| R3.520 | `a broken part` | combat/Combat.gd:25465 | mine | both |
| R3.521 | `its weapon is gone` | combat/Combat.gd:25470 | mine | both |
| R3.522 | `falls out through the hole, alive` | combat/Combat.gd:25478 | mine | both |
| R3.523 | `<…>'s <…> swells into being.` | combat/Combat.gd:25685 | mine | both |
| R3.524 | `<…> is starving: its blows have +<number>% Output Efficiency.` | combat/Combat.gd:25716 | mine | both |
| R3.525 | `Starving +<number>%` | combat/Combat.gd:25717 | mine | both |
| R3.526 | `<number> of <number>` | combat/Combat.gd:25812 | mine | both |
| R3.527 | `There is nobody there to eat the <…>.` | combat/Combat.gd:25879 | mine | both |
| R3.528 | `The <…> deals <number> <…> damage<…> to <…>.` | combat/Combat.gd:25933 | mine | both |
| R3.529 | `It burns <…>'s <…> from the inside: <number> damage to it (<number> of <number> left).` | combat/Combat.gd:25941 | mine | both |
| R3.530 | `Nobody here` | combat/Combat.gd:26236 | mine | both |
| R3.531 | `<…> has fed - its starving is over.` | combat/Combat.gd:26810 | mine | both |
| R3.532 | `<…> devours <number> of <…>'s maximum health.` | combat/Combat.gd:26842 | mine | both |
| R3.533 | `<…> devours <number> of <…>'s <…>.` | combat/Combat.gd:26866 | mine | both |
| R3.534 | `<…> devours <…>'s <…> - and it does not sit well.` | combat/Combat.gd:26902 | mine | both |
| R3.535 | `<…> devours <…>'s <…>.` | combat/Combat.gd:26910 | mine | both |
| R3.536 | `<…> devoured` | combat/Combat.gd:26911,26931 | mine | both |
| R3.537 | `<…> swallows <…>'s <…> whole - it is gone into its belly.` | combat/Combat.gd:26930 | mine | both |
| R3.538 | `<…> heaves <…> back up - <…> can cast it again.` | combat/Combat.gd:26945 | mine | both |
| R3.539 | `its caster` | combat/Combat.gd:26946 | can't tell (there by 2026-09-27) | both |
| R3.540 | `eaten` | combat/Combat.gd:26971 | mine | both |
| R3.541 | `the spell <…>` | combat/Combat.gd:27065 | mine | both |
| R3.542 | `an` | combat/Combat.gd:27074 | can't tell (there by 2026-09-27) | both |
| R3.543 | `<…> gets back <…>.` | combat/Combat.gd:27077 | mine | both |
| R3.544 | `Out of the torn belly falls <…>, from somebody it ate long ago - <…> takes it.` | combat/Combat.gd:27122 | mine | both |
| R3.545 | `<…> opens wide for <…>, too hurt to get away.` | combat/Combat.gd:27195 | mine | both |
| R3.546 | `<…>'s binding is locked against hacking now.` | combat/Combat.gd:27677 | mine | both |
| R3.547 | `<…> rewrites <…>'s binding - it answers to him now<…>.` | combat/Combat.gd:27685 | mine | both |
| R3.548 | `, for <number> of its turns` | combat/Combat.gd:27686 | mine | both |
| R3.549 | `<…> will be back<…>.` | combat/Combat.gd:27978 | mine | both |
| R3.550 | `<…> got away` | combat/Combat.gd:27981 | mine | both |
| R3.551 | `<…> got away - and that is the fight lost.` | combat/Combat.gd:27982 | mine | both |
| R3.552 | `<…> is back!` | combat/Combat.gd:28014 | mine | both |

Yours:

### `combat/CombatantSprite.gd`

| # | Now | Where | Who | Build |
|---|---|---|---|---|
| R3.553 | `Drips` | combat/CombatantSprite.gd:736 | mine | both |
| R3.554 | `Steam` | combat/CombatantSprite.gd:756 | mine | both |
| R3.555 | `Breath` | combat/CombatantSprite.gd:784 | mine | both |

Yours:

### `combat/Damage.gd`

| # | Now | Where | Who | Build |
|---|---|---|---|---|
| R3.556 | `Fire` | combat/Damage.gd:121 | can't tell (there by 2026-09-27) | both |
| R3.557 | `Water` | combat/Damage.gd:121 | can't tell (there by 2026-09-27) | both |
| R3.558 | `Wind` | combat/Damage.gd:121 | can't tell (there by 2026-09-27) | both |
| R3.559 | `Earth` | combat/Damage.gd:121 | can't tell (there by 2026-09-27) | both |
| R3.560 | `Psychic` | combat/Damage.gd:121 | can't tell (there by 2026-09-27) | both |
| R3.561 | `Metal` | combat/Damage.gd:122 | can't tell (there by 2026-09-27) | both |
| R3.562 | `Acid` | combat/Damage.gd:122 | can't tell (there by 2026-09-27) | both |
| R3.563 | `Idol` | combat/Damage.gd:122 | can't tell (there by 2026-09-27) | both |
| R3.564 | `Unknown` | combat/Damage.gd:160 | can't tell (there by 2026-09-27) | both |
| R3.565 | `(resisted)` | combat/Damage.gd:178 | can't tell (there by 2026-09-27) | both |

Yours:

### `combat/Depth.gd`

| # | Now | Where | Who | Build |
|---|---|---|---|---|
| R3.566 | `Lift` | combat/Depth.gd:28 | Codex's (2026-12-14) | both |
| R3.567 | `Stands` | combat/Depth.gd:32 | Codex's (2026-12-14) | both |
| R3.568 | `Blocks` | combat/Depth.gd:173,175 | Codex's (2026-12-14) | both |

Yours:

### `combat/DepthView.gd`

| # | Now | Where | Who | Build |
|---|---|---|---|---|
| R3.569 | `Tops` | combat/DepthView.gd:351 | mine | both |
| R3.570 | `Faces` | combat/DepthView.gd:351 | mine | both |
| R3.571 | `Things` | combat/DepthView.gd:351 | mine | both |
| R3.572 | `Sluice` | combat/DepthView.gd:636 | mine | both |

Yours:

### `combat/FightCards.gd`

| # | Now | Where | Who | Build |
|---|---|---|---|---|
| R3.573 | `Conflict Endless` | combat/FightCards.gd:25 | mine | both |
| R3.574 | `Will Subdued` | combat/FightCards.gd:26 | mine | both |
| R3.575 | `Will Broken` | combat/FightCards.gd:27 | mine | both |
| R3.576 | `They Got Away` | combat/FightCards.gd:28 | mine | both |
| R3.577 | `Nobody Stands` | combat/FightCards.gd:29 | mine | both |
| R3.578 | `<…> has fallen` | combat/FightCards.gd:590 | mine | both |

Yours:

### `combat/FightSluices.gd`

| # | Now | Where | Who | Build |
|---|---|---|---|---|
| R3.579 | `Sluice` | combat/FightSluices.gd:54,132 | mine | both |
| R3.580 | `comes up` | combat/FightSluices.gd:152 | mine | both |
| R3.581 | `goes down` | combat/FightSluices.gd:152 | mine | both |
| R3.582 | `come back` | combat/FightSluices.gd:155 | mine | both |
| R3.583 | `drain away` | combat/FightSluices.gd:155 | mine | both |
| R3.584 | `the deepest place first` | combat/FightSluices.gd:155 | mine | both |
| R3.585 | `the edges first, and draw whoever is in it towards the drain` | combat/FightSluices.gd:155 | mine | both |
| R3.586 | `back in` | combat/FightSluices.gd:421 | mine | both |

Yours:

### `combat/GateVoice.gd`

| # | Now | Where | Who | Build |
|---|---|---|---|---|
| R3.587 | `ENTRY RECORDED.  <name>.  PROCEED.` | combat/GateVoice.gd:10 | mine | both |
| R3.588 | `<name>.  YOUR PASSAGE IS NOTED.` | combat/GateVoice.gd:11 | mine | both |
| R3.589 | `<name>.  WHAT IS OPENED IS ACCOUNTED FOR.` | combat/GateVoice.gd:12 | mine | both |
| R3.590 | `<name>.  THE FERRY KEEPS A LEDGER.` | combat/GateVoice.gd:13 | mine | both |
| R3.591 | `<name>.  BELOW IS ALSO A PLACE.` | combat/GateVoice.gd:14 | mine | both |
| R3.592 | `<name>.  THE BALANCE IS INFORMED.` | combat/GateVoice.gd:15 | mine | both |
| R3.593 | `<name>.  WISDOM IS ON FILE.` | combat/GateVoice.gd:16 | mine | both |
| R3.594 | `<name>.  THE EIGHTH SPHERE ACKNOWLEDGES YOU.` | combat/GateVoice.gd:17 | mine | both |
| R3.595 | `<name>.  KNOWING IS NOT PERMITTED.  NOTED.` | combat/GateVoice.gd:18 | mine | both |
| R3.596 | `<name>.  YOU ARE EXPECTED.` | combat/GateVoice.gd:19 | mine | both |

Yours:

### `combat/Immunity.gd`

| # | Now | Where | Who | Build |
|---|---|---|---|---|
| R3.597 | `being shoved` | combat/Immunity.gd:29 | mine | both |
| R3.598 | `being teleported` | combat/Immunity.gd:30 | mine | both |
| R3.599 | `being stolen from` | combat/Immunity.gd:31 | mine | both |
| R3.600 | `being weakened` | combat/Immunity.gd:32 | mine | both |
| R3.601 | `lingering wounds` | combat/Immunity.gd:33 | mine | both |
| R3.602 | `being studied` | combat/Immunity.gd:34 | mine | both |
| R3.603 | `having their movement changed` | combat/Immunity.gd:35 | mine | both |
| R3.604 | `having their boons dispelled` | combat/Immunity.gd:36 | mine | both |
| R3.605 | `having their intent read` | combat/Immunity.gd:37 | mine | both |
| R3.606 | `being taken alive` | combat/Immunity.gd:39 | mine | both |
| R3.607 | `being talked round` | combat/Immunity.gd:40 | mine | both |
| R3.608 | `being thrown` | combat/Immunity.gd:41 | mine | both |
| R3.609 | `being climbed` | combat/Immunity.gd:42 | mine | both |

Yours:

### `combat/Light.gd`

| # | Now | Where | Who | Build |
|---|---|---|---|---|
| R3.610 | `Dark` | combat/Light.gd:23 | mine | both |
| R3.611 | `Dim` | combat/Light.gd:23 | Codex's (2026-12-14) | both |
| R3.612 | `Bright` | combat/Light.gd:23 | mine | both |
| R3.613 | `new moon` | combat/Light.gd:252 | mine | both |
| R3.614 | `full moon` | combat/Light.gd:254 | mine | both |
| R3.615 | `waxing moon` | combat/Light.gd:255 | mine | both |
| R3.616 | `waning moon` | combat/Light.gd:255 | mine | both |

Yours:

### `combat/LightView.gd`

| # | Now | Where | Who | Build |
|---|---|---|---|---|
| R3.617 | `Mist` | combat/LightView.gd:461 | mine | both |
| R3.618 | `Clouds` | combat/LightView.gd:465 | mine | both |
| R3.619 | `Aurora` | combat/LightView.gd:468 | mine | both |
| R3.620 | `Ground` | combat/LightView.gd:1289 | Codex's (2026-12-14) | both |
| R3.621 | `Water` | combat/LightView.gd:1292 | Codex's (2026-12-14) | both |
| R3.622 | `Rain` | combat/LightView.gd:1517 | mine | both |
| R3.623 | `Life` | combat/LightView.gd:1669 | mine | both |
| R3.624 | `Fireflies` | combat/LightView.gd:2008 | mine | both |
| R3.625 | `Leaves` | combat/LightView.gd:2597 | mine | both |

Yours:

### `combat/MoveFeel.gd`

| # | Now | Where | Who | Build |
|---|---|---|---|---|
| R3.626 | `Reacts!` | combat/MoveFeel.gd:2670 | mine | both |

Yours:

### `combat/Sizes.gd`

| # | Now | Where | Who | Build |
|---|---|---|---|---|
| R3.627 | `Tiny` | combat/Sizes.gd:18 | mine | both |
| R3.628 | `Small` | combat/Sizes.gd:18 | mine | both |
| R3.629 | `Human` | combat/Sizes.gd:18 | mine | both |
| R3.630 | `Large` | combat/Sizes.gd:18 | Codex's (2026-12-13) | both |
| R3.631 | `Enormous` | combat/Sizes.gd:18 | mine | both |
| R3.632 | `Monstrous` | combat/Sizes.gd:18 | mine | both |
| R3.633 | `Gigantic` | combat/Sizes.gd:18 | mine | both |

Yours:

### `combat/Stats.gd`

| # | Now | Where | Who | Build |
|---|---|---|---|---|
| R3.634 | `Mindfulness` | combat/Stats.gd:18 | can't tell (there by 2026-09-27) | both |
| R3.635 | `Intellect` | combat/Stats.gd:18 | can't tell (there by 2026-09-27) | both |
| R3.636 | `Self` | combat/Stats.gd:18 | can't tell (there by 2026-09-27) | both |
| R3.637 | `Unknown` | combat/Stats.gd:104 | can't tell (there by 2026-09-27) | both |
| R3.638 | `Gates of World` | combat/Stats.gd:146 | can't tell (there by 2026-09-27) | both |
| R3.639 | `Gates of Hermes` | combat/Stats.gd:146 | can't tell (there by 2026-09-27) | both |
| R3.640 | `Gates of Charon` | combat/Stats.gd:147 | mine | both |
| R3.641 | `Gates of Tartarus` | combat/Stats.gd:147 | mine | both |
| R3.642 | `Gates of Nemesis` | combat/Stats.gd:147 | mine | both |
| R3.643 | `Gates of Sophia` | combat/Stats.gd:147 | mine | both |
| R3.644 | `Gates of Ogdoad` | combat/Stats.gd:148 | mine | both |
| R3.645 | `Gates of Gnosis` | combat/Stats.gd:148 | mine | both |
| R3.646 | `Gates of Yaldabaoth` | combat/Stats.gd:148 | can't tell (there by 2026-09-27) | both |
| R3.647 | `Ground` | combat/Stats.gd:153,158 | can't tell (there by 2026-09-27) | both |
| R3.648 | `Flying` | combat/Stats.gd:153 | can't tell (there by 2026-09-27) | both |
| R3.649 | `Mounted` | combat/Stats.gd:153 | can't tell (there by 2026-09-27) | both |
| R3.650 | `Gate <number>` | combat/Stats.gd:174 | can't tell (there by 2026-09-27) | both |
| R3.651 | `Gates of Mnemosyne` | combat/Stats.gd:222 | mine | both |

Yours:

### `combat/resources/AttackSet.gd`

| # | Now | Where | Who | Build |
|---|---|---|---|---|
| R3.652 | `, at another target` | combat/resources/AttackSet.gd:30 | mine | both |
| R3.653 | `, at one target` | combat/resources/AttackSet.gd:30 | mine | both |
| R3.654 | `, springing at them from up to <number> tiles` | combat/resources/AttackSet.gd:32 | mine | both |
| R3.655 | `, from up to <number> tiles` | combat/resources/AttackSet.gd:32 | mine | both |

Yours:

### `combat/resources/BodyPartDefinition.gd`

| # | Now | Where | Who | Build |
|---|---|---|---|---|
| R3.656 | `<number>% Damage Mitigation against its hits` | combat/resources/BodyPartDefinition.gd:58 | mine | both |
| R3.657 | `+<number>% Output Efficiency against it` | combat/resources/BodyPartDefinition.gd:60 | mine | both |
| R3.658 | `loses a weapon` | combat/resources/BodyPartDefinition.gd:64 | mine | both |
| R3.659 | `gives back all it devoured` | combat/resources/BodyPartDefinition.gd:66 | mine | both |

Yours:

### `combat/resources/ConditionDefinition.gd`

| # | Now | Where | Who | Build |
|---|---|---|---|---|
| R3.660 | `Weak` | combat/resources/ConditionDefinition.gd:25 | can't tell (there by 2026-09-27) | both |
| R3.661 | `Medium` | combat/resources/ConditionDefinition.gd:26 | can't tell (there by 2026-09-27) | both |
| R3.662 | `Strong` | combat/resources/ConditionDefinition.gd:27 | can't tell (there by 2026-09-27) | both |
| R3.663 | `Powerful` | combat/resources/ConditionDefinition.gd:28 | can't tell (there by 2026-09-27) | both |
| R3.664 | `Extreme` | combat/resources/ConditionDefinition.gd:29 | mine | both |
| R3.665 | `skill range capped at <number>` | combat/resources/ConditionDefinition.gd:314 | can't tell (there by 2026-09-27) | both |
| R3.666 | `moved <number> tiles a chosen way as each of their turns starts` | combat/resources/ConditionDefinition.gd:320 | mine | both |
| R3.667 | `pushed or pulled, they slide until something stops them` | combat/resources/ConditionDefinition.gd:322 | mine | both |
| R3.668 | `getting up takes <number>% of their movement` | combat/resources/ConditionDefinition.gd:328 | mine | both |
| R3.669 | `+<number>% Output Efficiency for melee against them` | combat/resources/ConditionDefinition.gd:334 | mine | both |
| R3.670 | `cannot advance on enemies` | combat/resources/ConditionDefinition.gd:336 | can't tell (there by 2026-09-27) | both |
| R3.671 | `the next <number> single blows strike an image instead` | combat/resources/ConditionDefinition.gd:344 | mine | both |
| R3.672 | `seen by everybody on the other side, whatever hides them` | combat/resources/ConditionDefinition.gd:350 | mine | both |
| R3.673 | `sees the invisible and the hidden` | combat/resources/ConditionDefinition.gd:354 | mine | both |
| R3.674 | `climbs anywhere` | combat/resources/ConditionDefinition.gd:356 | mine | both |
| R3.675 | `damage frays no tether of theirs` | combat/resources/ConditionDefinition.gd:358 | mine | both |
| R3.676 | `whoever put this on them takes <number>% of what they would take` | combat/resources/ConditionDefinition.gd:360 | mine | both |
| R3.677 | `their next turn goes as they were ordered` | combat/resources/ConditionDefinition.gd:362 | mine | both |
| R3.678 | `their weapon attacks` | combat/resources/ConditionDefinition.gd:367 | mine | both |
| R3.679 | `+<number>% Output Efficiency on <…>` | combat/resources/ConditionDefinition.gd:371 | mine | both |
| R3.680 | `blown <number> tiles each turn` | combat/resources/ConditionDefinition.gd:373 | can't tell (there by 2026-09-27) | both |
| R3.681 | `No effect` | combat/resources/ConditionDefinition.gd:375 | can't tell (there by 2026-09-27) | both |

Yours:

### `combat/resources/EquipmentDefinition.gd`

| # | Now | Where | Who | Build |
|---|---|---|---|---|
| R3.682 | `Weapon` | combat/resources/EquipmentDefinition.gd:33 | Codex's (2026-12-13) | both |
| R3.683 | `Armour` | combat/resources/EquipmentDefinition.gd:33 | mine | both |
| R3.684 | `Charm` | combat/resources/EquipmentDefinition.gd:33 | mine | both |
| R3.685 | `Baldric` | combat/resources/EquipmentDefinition.gd:33 | mine | both |
| R3.686 | `Pouch` | combat/resources/EquipmentDefinition.gd:33 | mine | both |
| R3.687 | `Backpack` | combat/resources/EquipmentDefinition.gd:33 | mine | both |
| R3.688 | `Light` | combat/resources/EquipmentDefinition.gd:37 | Codex's (2026-12-13) | both |
| R3.689 | `Heavy` | combat/resources/EquipmentDefinition.gd:37 | mine | both |
| R3.690 | `Medium` | combat/resources/EquipmentDefinition.gd:37 | mine | both |
| R3.691 | `Cloth` | combat/resources/EquipmentDefinition.gd:37 | mine | both |
| R3.692 | `<…> armour` | combat/resources/EquipmentDefinition.gd:124 | mine | both |
| R3.693 | `Weapon - weapon base <number>` | combat/resources/EquipmentDefinition.gd:171 | mine | both |
| R3.694 | `<…> armour - defence <…>` | combat/resources/EquipmentDefinition.gd:174 | mine | both |
| R3.695 | `<…> armour - defence <number>` | combat/resources/EquipmentDefinition.gd:175 | mine | both |
| R3.696 | `Charm - <…>` | combat/resources/EquipmentDefinition.gd:177 | mine | both |
| R3.697 | `does nothing yet` | combat/resources/EquipmentDefinition.gd:177 | mine | both |
| R3.698 | `<…> - <number> slot<…>` | combat/resources/EquipmentDefinition.gd:178 | mine | both |
| R3.699 | `, what is in it comes into a fight` | combat/resources/EquipmentDefinition.gd:180 | mine | both |
| R3.700 | `, bombs <number> to a slot` | combat/resources/EquipmentDefinition.gd:182 | mine | both |

Yours:

### `combat/resources/PassiveDefinition.gd`

| # | Now | Where | Who | Build |
|---|---|---|---|---|
| R3.701 | `Always active` | combat/resources/PassiveDefinition.gd:459 | can't tell (there by 2026-09-27) | both |
| R3.702 | `Active at half health or below` | combat/resources/PassiveDefinition.gd:462 | can't tell (there by 2026-09-27) | both |
| R3.703 | `Casts without opening a gate, however deep a gate the spell calls for.` | combat/resources/PassiveDefinition.gd:473 | can't tell (there by 2026-09-27) | both |
| R3.704 | `Uses whatever it copies, whatever level it is learned at.` | combat/resources/PassiveDefinition.gd:475 | mine | both |
| R3.705 | `Can use <…> as a secondary action as well as a main one.` | combat/resources/PassiveDefinition.gd:477 | can't tell (there by 2026-09-27) | both |
| R3.706 | `Can use items as a secondary action as well as a main one.` | combat/resources/PassiveDefinition.gd:479 | can't tell (there by 2026-09-27) | both |
| R3.707 | `Can throw Gate Nades as a secondary action as well as a main one.` | combat/resources/PassiveDefinition.gd:481 | mine | both |
| R3.708 | `Can throw any Gate Nade, whatever spell is in it.` | combat/resources/PassiveDefinition.gd:483 | mine | both |
| R3.709 | `Can hack wards, machines and the spells others are winding up - more tries, and cheaper ones, the higher their Intellect.` | combat/resources/PassiveDefinition.gd:485 | mine | both |
| R3.710 | `Every hit studies whoever it lands on, as Study does.` | combat/resources/PassiveDefinition.gd:487 | mine | both |
| R3.711 | `Every skill scales with <…>, whatever stat the skill itself names.` | combat/resources/PassiveDefinition.gd:489 | can't tell (there by 2026-09-27) | both |
| R3.712 | `Climbs onto high ground from anywhere, and up a wall or pillar to the floor above it.` | combat/resources/PassiveDefinition.gd:496 | mine | both |
| R3.713 | `Folds itself a size narrower or shorter, or both, to fit where it is too big, at twice the movement a step.` | combat/resources/PassiveDefinition.gd:498 | mine | both |
| R3.714 | `<…> reaches <number> tiles.` | combat/resources/PassiveDefinition.gd:500 | mine | both |
| R3.715 | `Has a <…> to hand, free, once a short rest.` | combat/resources/PassiveDefinition.gd:502 | mine | both |
| R3.716 | `<number> castings of their own for <…>, in place of a gate - <…> back at a short rest, all at a long rest.` | combat/resources/PassiveDefinition.gd:504 | mine | both |
| R3.717 | `Meditates at a short rest, once until the next long rest: brings back spent castings, a point every six levels, each costing its gate's depth.` | combat/resources/PassiveDefinition.gd:508 | mine | both |
| R3.718 | `After <…>, can step up to <number> tiles away in a straight line, provoking nothing.` | combat/resources/PassiveDefinition.gd:510 | mine | both |
| R3.719 | `Can amplify a spell, casting it through a higher gate for +<number>% Output Efficiency a gate.` | combat/resources/PassiveDefinition.gd:512 | mine | both |
| R3.720 | `Amplifies for free once a short rest from level <…>.` | combat/resources/PassiveDefinition.gd:514 | mine | both |
| R3.721 | `, once more from level` | combat/resources/PassiveDefinition.gd:514 | mine | both |
| R3.722 | `A spell on an ally leaves them overhealed - extra health, taken first, gone by the fight's end.` | combat/resources/PassiveDefinition.gd:516 | mine | both |
| R3.723 | `Reaction: when an ally within <number> tiles is hit, gives them <number>% Damage Mitigation against it.` | combat/resources/PassiveDefinition.gd:518 | mine | both |
| R3.724 | `Takes <number>% of any hit on an ally within <number> tiles.` | combat/resources/PassiveDefinition.gd:520 | mine | both |
| R3.725 | `Their heals have +<number>% Output Efficiency.` | combat/resources/PassiveDefinition.gd:522 | mine | both |
| R3.726 | `<number>% of what a heal mends on somebody else comes back to them.` | combat/resources/PassiveDefinition.gd:524 | mine | both |
| R3.727 | `A spell on an ally gives them <number> movement for a turn.` | combat/resources/PassiveDefinition.gd:526 | mine | both |
| R3.728 | `While <…>: +<number>% Output Efficiency` | combat/resources/PassiveDefinition.gd:528 | mine | both |
| R3.729 | `, and every hit spreads it.` | combat/resources/PassiveDefinition.gd:529 | mine | both |
| R3.730 | `, unless their <…> beats its <…>` | combat/resources/PassiveDefinition.gd:532 | mine | both |
| R3.731 | `Aura: the other side within <number> tiles are <…><…>.` | combat/resources/PassiveDefinition.gd:534 | mine | both |
| R3.732 | `Aura: their own side within <number> tiles are <…><…>.` | combat/resources/PassiveDefinition.gd:536 | mine | both |
| R3.733 | `Reading an enemy's next turn also does something to them: <…>.` | combat/resources/PassiveDefinition.gd:538 | mine | both |
| R3.734 | `Whoever a read blow is aimed at is forewarned: <…>.` | combat/resources/PassiveDefinition.gd:540 | mine | both |
| R3.735 | `+<number>% Output Efficiency against an enemy whose foreseen turn the party changed, until its next turn.` | combat/resources/PassiveDefinition.gd:542 | mine | both |
| R3.736 | `Heals lift <…> harmful condition<…> too.` | combat/resources/PassiveDefinition.gd:544 | mine | both |
| R3.737 | `Whoever they heal is <…>.` | combat/resources/PassiveDefinition.gd:546 | mine | both |
| R3.738 | `Whoever they heal moves <number> tiles further until the end of their next turn.` | combat/resources/PassiveDefinition.gd:548 | mine | both |
| R3.739 | `Their heals leave a shield of <number>% of health<…>.` | combat/resources/PassiveDefinition.gd:550 | mine | both |
| R3.740 | `for <number> turns` | combat/resources/PassiveDefinition.gd:550 | mine | both |
| R3.741 | `<number>% Damage Mitigation in cover.` | combat/resources/PassiveDefinition.gd:554 | mine | both |
| R3.742 | `While they stand, their side has <number>% Damage Mitigation.` | combat/resources/PassiveDefinition.gd:556 | mine | both |
| R3.743 | `+<number>% Output Efficiency on a turn they have not walked.` | combat/resources/PassiveDefinition.gd:558 | mine | both |
| R3.744 | `+<number>% Output Efficiency on anybody weak to the hit's element.` | combat/resources/PassiveDefinition.gd:560 | mine | both |
| R3.745 | `+<number>% Output Efficiency on anybody taking lingering damage.` | combat/resources/PassiveDefinition.gd:562 | mine | both |
| R3.746 | `Their side has +<number>% Output Efficiency against anybody carrying a harmful condition.` | combat/resources/PassiveDefinition.gd:564 | mine | both |
| R3.747 | `And +<number>% more against anybody carrying one of theirs.` | combat/resources/PassiveDefinition.gd:566 | mine | both |
| R3.748 | `Each spell they cast in a fight gives the ones after it +<number>% Output Efficiency, up to +<number>%.` | combat/resources/PassiveDefinition.gd:568 | mine | both |
| R3.749 | `Kindling builds up to +<number>% Output Efficiency further.` | combat/resources/PassiveDefinition.gd:570 | mine | both |
| R3.750 | `Their lingering damage has +<number>% Output Efficiency.` | combat/resources/PassiveDefinition.gd:572 | mine | both |
| R3.751 | `Their lingering damage lasts <number> turn<…> longer.` | combat/resources/PassiveDefinition.gd:574 | mine | both |
| R3.752 | `+<number> to their stat in a stat contest.` | combat/resources/PassiveDefinition.gd:576 | mine | both |
| R3.753 | `+<number> more in a contest with anybody carrying a harmful condition.` | combat/resources/PassiveDefinition.gd:578 | mine | both |
| R3.754 | `<number> more casting<…> through the deepest gate open to them.` | combat/resources/PassiveDefinition.gd:580 | mine | both |
| R3.755 | `<number> movement on a turn they start in cover.` | combat/resources/PassiveDefinition.gd:582 | mine | both |
| R3.756 | `Stepping into cover sets off nothing.` | combat/resources/PassiveDefinition.gd:584 | mine | both |
| R3.757 | `Tiles within <number> of them cost the other side twice the movement.` | combat/resources/PassiveDefinition.gd:586 | mine | both |
| R3.758 | `Anybody of the other side ending a turn within <number> of them without hurting them is <…>.` | combat/resources/PassiveDefinition.gd:588 | mine | both |
| R3.759 | `Every hit drains <number> maximum health from whoever it lands on and heals them as much - never below <number>% of what they had.` | combat/resources/PassiveDefinition.gd:590 | mine | both |
| R3.760 | `Each round they devour nothing, +<number>% Output Efficiency, up to +<number>%; the next thing they devour ends it.` | combat/resources/PassiveDefinition.gd:593 | mine | both |
| R3.761 | `Cannot be <…>.` | combat/resources/PassiveDefinition.gd:606 | mine | both |
| R3.762 | `Nothing lowers their movement or roots them.` | combat/resources/PassiveDefinition.gd:608 | mine | both |
| R3.763 | `Having walked <number> tiles or more in a turn, their next hit has +<number>% Output Efficiency.` | combat/resources/PassiveDefinition.gd:610 | mine | both |
| R3.764 | `Felling somebody on their turn gives their main action back<…>.` | combat/resources/PassiveDefinition.gd:612 | mine | both |
| R3.765 | `and <number> more movement` | combat/resources/PassiveDefinition.gd:612 | mine | both |
| R3.766 | `Their hits also hit everybody beside the target for <number>%, shoving them all a tile<…>.` | combat/resources/PassiveDefinition.gd:614 | mine | both |
| R3.767 | `After such a hit, they step a tile after whoever they hit, free.` | combat/resources/PassiveDefinition.gd:617 | mine | both |
| R3.768 | `Their Guard covers allies within <number> too.` | combat/resources/PassiveDefinition.gd:619 | mine | both |
| R3.769 | `Allies inside their aura cannot be shoved or pulled.` | combat/resources/PassiveDefinition.gd:621 | mine | both |
| R3.770 | `While they stand, a blow cannot fell an ally within <number>: it stops at 1 health, and the rest lands on them.` | combat/resources/PassiveDefinition.gd:623 | mine | both |
| R3.771 | `<…> +<number>% Output Efficiency on anybody standing beside one of their allies.` | combat/resources/PassiveDefinition.gd:625 | mine | both |
| R3.772 | `Their hits have` | combat/resources/PassiveDefinition.gd:626 | mine | both |
| R3.773 | `<…> has` | combat/resources/PassiveDefinition.gd:626 | mine | both |
| R3.774 | `Their first hit on each enemy in a fight has +<number>% Output Efficiency.` | combat/resources/PassiveDefinition.gd:628 | mine | both |
| R3.775 | `In cover, the first attack at them each round misses.` | combat/resources/PassiveDefinition.gd:630 | mine | both |
| R3.776 | `Each <…> after the first in a turn has +<number>% Output Efficiency.` | combat/resources/PassiveDefinition.gd:632 | mine | both |
| R3.777 | `A Gun hit makes each of their lingering conditions on the target tick once more, at once.` | combat/resources/PassiveDefinition.gd:634 | mine | both |
| R3.778 | `Their conditions spread to everybody beside whoever has them, as each of their turns starts.` | combat/resources/PassiveDefinition.gd:636 | mine | both |
| R3.779 | `<number> more trap<…> set at once.` | combat/resources/PassiveDefinition.gd:638 | mine | both |
| R3.780 | `+<number>% Output Efficiency against anybody held by their traps.` | combat/resources/PassiveDefinition.gd:640 | mine | both |
| R3.781 | `<…> that lands strikes again with its element, x<…>, free.` | combat/resources/PassiveDefinition.gd:642 | mine | both |
| R3.782 | `<number>% Damage Mitigation against the element they last used.` | combat/resources/PassiveDefinition.gd:644 | mine | both |
| R3.783 | `<…> has +<number>% Output Efficiency.` | combat/resources/PassiveDefinition.gd:646 | mine | both |
| R3.784 | `Their roots and slows last <number> turn<…> longer.` | combat/resources/PassiveDefinition.gd:648 | mine | both |
| R3.785 | `Their shoves go <number> tile<…> further.` | combat/resources/PassiveDefinition.gd:650 | mine | both |
| R3.786 | `Can Ward <number> times a round.` | combat/resources/PassiveDefinition.gd:652 | mine | both |
| R3.787 | `Their <…> spells leap to one more within <number>, at <number>%.` | combat/resources/PassiveDefinition.gd:654 | mine | both |
| R3.788 | `A spell of another element than their last has +<number>% Output Efficiency.` | combat/resources/PassiveDefinition.gd:657 | mine | both |
| R3.789 | `Their ranged moves from a Dark Area at somebody in a Bright Area: +<number>% Output Efficiency.` | combat/resources/PassiveDefinition.gd:659 | mine | both |
| R3.790 | `Felling somebody from hiding, they slip out of sight again, even while watched: once a turn.` | combat/resources/PassiveDefinition.gd:661 | mine | both |
| R3.791 | `On somebody in a Bright Area, their heals and their Idol damage have +<number>% Output Efficiency.` | combat/resources/PassiveDefinition.gd:663 | mine | both |
| R3.792 | `Standing in a Bright Area as their turn starts, they mend <…><…>.` | combat/resources/PassiveDefinition.gd:665 | mine | both |
| R3.793 | `and <number>% of their spellcasting attribute` | combat/resources/PassiveDefinition.gd:666 | mine | both |
| R3.794 | `Nobody of the other side in a Bright Area within <number> tiles can hide, and they are Exposed if they try.` | combat/resources/PassiveDefinition.gd:668 | mine | both |
| R3.795 | `Once a short rest, a spell through their deepest gate is cast twice.` | combat/resources/PassiveDefinition.gd:670 | mine | both |
| R3.796 | `Their damaging spells heal the most hurt ally within <number> for <number>% of the damage.` | combat/resources/PassiveDefinition.gd:672 | mine | both |
| R3.797 | `Allies within <number> of them have +<number>% Output Efficiency.` | combat/resources/PassiveDefinition.gd:674 | mine | both |
| R3.798 | `While they stand, each ally's first blow taken in a fight misses.` | combat/resources/PassiveDefinition.gd:676 | mine | both |
| R3.799 | `Their hits have +<number>% Output Efficiency on anybody they have read.` | combat/resources/PassiveDefinition.gd:678 | mine | both |
| R3.800 | `<…> goes through all defence on anybody they have read.` | combat/resources/PassiveDefinition.gd:680 | mine | both |
| R3.801 | `A foe lying prone gets no cover from their ranged moves.` | combat/resources/PassiveDefinition.gd:682 | mine | both |
| R3.802 | `Getting up from prone takes none of their movement.` | combat/resources/PassiveDefinition.gd:684 | mine | both |
| R3.803 | `Any blow of theirs breaks whatever can be broken at once, however much health it has.` | combat/resources/PassiveDefinition.gd:687 | mine | both |
| R3.804 | `Their blows do <…> the damage to whatever can be broken.` | combat/resources/PassiveDefinition.gd:689 | approved as is (6.3) | both |
| R3.805 | `Burning, they walk straight through whatever can be broken that their Physical is enough for, and it breaks as they come to it.` | combat/resources/PassiveDefinition.gd:691 | mine | both |
| R3.806 | `Burning, they walk through anybody smaller of the other side, shoving each aside for <number>% of their blow, each once a turn.` | combat/resources/PassiveDefinition.gd:693 | mine | both |
| R3.807 | `<…>, their Step In reaches an ally <number> tiles away<…>.` | combat/resources/PassiveDefinition.gd:696 | mine | both |
| R3.808 | `Burning` | combat/resources/PassiveDefinition.gd:696 | mine | both |
| R3.809 | `, for a tile of their next walk` | combat/resources/PassiveDefinition.gd:697 | mine | both |
| R3.810 | `Running to an ally to take a blow costs them none of their next walk.` | combat/resources/PassiveDefinition.gd:699 | mine | both |
| R3.811 | `Whoever their charge drives aside catches fire.` | combat/resources/PassiveDefinition.gd:701 | mine | both |
| R3.812 | `They see what breaks, and what goes off, marked on the board on their turn.` | combat/resources/PassiveDefinition.gd:703 | mine | both |
| R3.813 | `nothing yet` | combat/resources/PassiveDefinition.gd:730 | mine | both |

Yours:

### `combat/resources/SkillDefinition.gd`

| # | Now | Where | Who | Build |
|---|---|---|---|---|
| R3.814 | `Foreseen Blow` | combat/resources/SkillDefinition.gd:94 | mine | both |
| R3.815 | `Would Fall:1024` | combat/resources/SkillDefinition.gd:94 | mine | both |
| R3.816 | `an enemy is about to hit them` | combat/resources/SkillDefinition.gd:149 | mine | both |
| R3.817 | `an enemy hits them` | combat/resources/SkillDefinition.gd:150 | mine | both |
| R3.818 | `an enemy is about to hit an ally` | combat/resources/SkillDefinition.gd:151 | mine | both |
| R3.819 | `<…> calls a declared move` | combat/resources/SkillDefinition.gd:153 | mine | both |
| R3.820 | `the blow Intuition foresaw comes` | combat/resources/SkillDefinition.gd:154 | mine | both |
| R3.821 | `<…> steps into the watched cone` | combat/resources/SkillDefinition.gd:155 | mine | both |
| R3.822 | `the one they watch is hit` | combat/resources/SkillDefinition.gd:156 | mine | both |
| R3.823 | `an enemy` | combat/resources/SkillDefinition.gd:159 | mine | both |
| R3.824 | `an ally` | combat/resources/SkillDefinition.gd:159 | mine | both |
| R3.825 | `combined:<…>+<…>` | combat/resources/SkillDefinition.gd:663 | mine | both |
| R3.826 | `<…> and <…> in one shot: <…>'s hit, and what <…> does with it.` | combat/resources/SkillDefinition.gd:674 | mine | both |

Yours:

### `combat/resources/StaggerDefinition.gd`

| # | Now | Where | Who | Build |
|---|---|---|---|---|
| R3.827 | `every hit` | combat/resources/StaggerDefinition.gd:81 | mine | both |
| R3.828 | `tearing its belly open - <number>% of the most health the belly had` | combat/resources/StaggerDefinition.gd:88 | mine | both |
| R3.829 | `Filled by <…>.` | combat/resources/StaggerDefinition.gd:90 | mine | both |
| R3.830 | `Fills faster while it is readying something.` | combat/resources/StaggerDefinition.gd:92 | mine | both |
| R3.831 | `Drains by <number> each round.` | combat/resources/StaggerDefinition.gd:94 | mine | both |
| R3.832 | `Full, it is staggered: every blow on it has +<number>% Output Efficiency<…> until whoever staggered it acts again, and its turn is its own.` | combat/resources/StaggerDefinition.gd:96 | mine | both |
| R3.833 | `Full, it is staggered: <…> lost, and every blow on it has +<number>% Output Efficiency until then.` | combat/resources/StaggerDefinition.gd:99 | mine | both |
| R3.834 | `a turn` | combat/resources/StaggerDefinition.gd:100 | Codex's (2026-12-13) | both |

Yours:

## R4. What the map's code writes

`exploration/`: stealth, the moves panel, traps, the map's prompts and notes.

### `demos/try_stealth_stages.gd`

| # | Now | Where | Who | Build |
|---|---|---|---|---|
| R4.1 | `The lab demo` | demos/try_stealth_stages.gd:9 | mine | playtest |
| R4.2 | `The first demo: three guards, a disguise and a notice board.` | demos/try_stealth_stages.gd:11 | can't tell (there by 2026-09-27) | playtest |

Yours:

### `exploration/BreakableWall.gd`

| # | Now | Where | Who | Build |
|---|---|---|---|---|
| R4.3 | `Blocks` | exploration/BreakableWall.gd:96 | Codex's (2026-12-14) | both |
| R4.4 | `Breakable` | exploration/BreakableWall.gd:227 | mine | both |

Yours:

### `exploration/BurningGround.gd`

| # | Now | Where | Who | Build |
|---|---|---|---|---|
| R4.5 | `Fire` | exploration/BurningGround.gd:39 | Codex's (2026-12-13) | both |

Yours:

### `exploration/DepthPiece.gd`

| # | Now | Where | Who | Build |
|---|---|---|---|---|
| R4.6 | `Shadow` | exploration/DepthPiece.gd:950 | mine | both |

Yours:

### `exploration/DreamLamp.gd`

| # | Now | Where | Who | Build |
|---|---|---|---|---|
| R4.7 | `Light` | exploration/DreamLamp.gd:17 | Codex's (2026-12-13) | both |
| R4.8 | `The lamps go out, every one.` | exploration/DreamLamp.gd:37 | mine | both |
| R4.9 | `Every lamp is lit. Somewhere in the dream, something opens.` | exploration/DreamLamp.gd:44 | mine | both |

Yours:

### `exploration/DreamWake.gd`

| # | Now | Where | Who | Build |
|---|---|---|---|---|
| R4.10 | `Wake` | exploration/DreamWake.gd:12 | mine | both |

Yours:

### `exploration/DreamZone.gd`

| # | Now | Where | Who | Build |
|---|---|---|---|---|
| R4.11 | `Dream zone x<number>` | exploration/DreamZone.gd:28 | mine | both |

Yours:

### `exploration/Edible.gd`

| # | Now | Where | Who | Build |
|---|---|---|---|---|
| R4.12 | `Poison it` | exploration/Edible.gd:30 | mine | both |
| R4.13 | `Stir <…> into the <…>` | exploration/Edible.gd:54 | mine | both |
| R4.14 | `Nobody's` | exploration/Edible.gd:85 | mine | both |

Yours:

### `exploration/ExplorationScene.gd`

| # | Now | Where | Who | Build |
|---|---|---|---|---|
| R4.15 | `Blocks` | exploration/ExplorationScene.gd:582 | can't tell (there by 2026-09-27) | both |
| R4.16 | `<…> climbs up alone; <…> <…> below.` | exploration/ExplorationScene.gd:714 | mine | both |
| R4.17 | `Ladder` | exploration/ExplorationScene.gd:725 | Codex's (2026-12-14) | both |
| R4.18 | `Press <…> to <…><…>` | exploration/ExplorationScene.gd:1195 | Codex's (2026-12-13) | both |
| R4.19 | `<…> takes the lead.` | exploration/ExplorationScene.gd:1311 | can't tell (there by 2026-09-27) | both |
| R4.20 | `The party's hurry wears off.` | exploration/ExplorationScene.gd:1800 | mine | both |
| R4.21 | `<…>: Press <…> to <…>` | exploration/ExplorationScene.gd:2067 | mine | both |
| R4.22 | `<…> has nobody left to steer. Share the party out again - or Done to leave it as it is.` | exploration/ExplorationScene.gd:2099 | mine | both |
| R4.23 | `<…> joins the party. Who steers them?` | exploration/ExplorationScene.gd:2120 | mine | both |
| R4.24 | `Nobody else to lead - <…> keeps the lead.` | exploration/ExplorationScene.gd:2211 | mine | both |
| R4.25 | `<…> stays where they are; <…> leads.` | exploration/ExplorationScene.gd:2220 | mine | both |
| R4.26 | `The ice gave way under the whole party.` | exploration/ExplorationScene.gd:2302 | mine | both |
| R4.27 | `<…> falls in behind.` | exploration/ExplorationScene.gd:2345,2599 | mine | both |
| R4.28 | `Roamer` | exploration/ExplorationScene.gd:2415 | mine | both |
| R4.29 | `Nobody waiting can reach <…> by a way they know.` | exploration/ExplorationScene.gd:2575 | mine | both |
| R4.30 | `<…> <…> over to <…>.` | exploration/ExplorationScene.gd:2578 | mine | both |
| R4.31 | `The familiar is out already` | exploration/ExplorationScene.gd:2668 | mine | both |
| R4.32 | `Nobody here knows a spell to call a familiar` | exploration/ExplorationScene.gd:2671 | mine | both |
| R4.33 | `Not now` | exploration/ExplorationScene.gd:2673 | mine | both |
| R4.34 | `<…> casts <…><…>: a <…> answers, and she sees through its eyes.` | exploration/ExplorationScene.gd:2693 | mine | both |
| R4.35 | `The party will come down once over open ground.` | exploration/ExplorationScene.gd:2790 | mine | both |
| R4.36 | `The party comes down.` | exploration/ExplorationScene.gd:2794 | mine | both |
| R4.37 | `A glyph flares under <…> - a laser is being cast! <…> reaches for <…>...` | exploration/ExplorationScene.gd:2875 | mine | both |
| R4.38 | `<…> hacks the casting apart<…>. The glyph goes dark.` | exploration/ExplorationScene.gd:2887 | mine | both |
| R4.39 | `A laser lances out of the glyph: <…> loses <number> health.` | exploration/ExplorationScene.gd:2904 | mine | both |
| R4.40 | `broken_thing:<…>:<number>,<number>` | exploration/ExplorationScene.gd:3177 | mine | both |
| R4.41 | `<…> strikes first<…>!` | exploration/ExplorationScene.gd:3438 | mine | both |
| R4.42 | `with` | exploration/ExplorationScene.gd:3438 | can't tell (there by 2026-09-27) | both |

Yours:

### `exploration/FamiliarKeeper.gd`

| # | Now | Where | Who | Build |
|---|---|---|---|---|
| R4.43 | `- free, the first since a long rest` | exploration/FamiliarKeeper.gd:84 | mine | both |
| R4.44 | `The <…> is on <…>'s shoulder - nobody else can take it from there.` | exploration/FamiliarKeeper.gd:188 | mine | both |
| R4.45 | `<…> hands the <…> to <…>.` | exploration/FamiliarKeeper.gd:220 | mine | both |
| R4.46 | `<…> keeps the <…>.` | exploration/FamiliarKeeper.gd:222 | mine | both |
| R4.47 | `The <…> is back on <…>'s shoulder.` | exploration/FamiliarKeeper.gd:255 | mine | both |
| R4.48 | `<…> lets the <…> go.` | exploration/FamiliarKeeper.gd:285 | mine | both |

Yours:

### `exploration/FloodPatch.gd`

| # | Now | Where | Who | Build |
|---|---|---|---|---|
| R4.49 | `Floods` | exploration/FloodPatch.gd:72 | mine | both |

Yours:

### `exploration/HiddenPlaces.gd`

| # | Now | Where | Who | Build |
|---|---|---|---|---|
| R4.50 | `#define MEMORY` | exploration/HiddenPlaces.gd:381 | mine | both |

Yours:

### `exploration/Hotspot.gd`

| # | Now | Where | Who | Build |
|---|---|---|---|---|
| R4.51 | `(hidden)` | exploration/Hotspot.gd:257 | mine | both |

Yours:

### `exploration/Lamp.gd`

| # | Now | Where | Who | Build |
|---|---|---|---|---|
| R4.52 | `Put out` | exploration/Lamp.gd:32 | mine | both |

Yours:

### `exploration/Ledge.gd`

| # | Now | Where | Who | Build |
|---|---|---|---|---|
| R4.53 | `Ledge` | exploration/Ledge.gd:44 | mine | both |

Yours:

### `exploration/LoopingCorridor.gd`

| # | Now | Where | Who | Build |
|---|---|---|---|---|
| R4.54 | `Loops back (<number>)` | exploration/LoopingCorridor.gd:75 | mine | both |

Yours:

### `exploration/MagicTrap.gd`

| # | Now | Where | Who | Build |
|---|---|---|---|---|
| R4.55 | `Magic trap (concealed)` | exploration/MagicTrap.gd:72 | mine | both |
| R4.56 | `Magic trap` | exploration/MagicTrap.gd:72 | mine | both |

Yours:

### `exploration/MapAim.gd`

| # | Now | Where | Who | Build |
|---|---|---|---|---|
| R4.57 | `<…>: <…> where it goes, <…> to put it away.` | exploration/MapAim.gd:43 | mine | both |
| R4.58 | `Click` | exploration/MapAim.gd:43 | Codex's (2026-12-13) | both |

Yours:

### `exploration/MapChange.gd`

| # | Now | Where | Who | Build |
|---|---|---|---|---|
| R4.59 | `clue` | exploration/MapChange.gd:679 | Codex's (2026-12-13) | both |
| R4.60 | `quest` | exploration/MapChange.gd:680 | Codex's (2026-12-13) | both |
| R4.61 | `cue` | exploration/MapChange.gd:680 | mine | both |
| R4.62 | `nothing yet` | exploration/MapChange.gd:680 | mine | both |

Yours:

### `exploration/MapChangeCheck.gd`

| # | Now | Where | Who | Build |
|---|---|---|---|---|
| R4.63 | `as the flags are` | exploration/MapChangeCheck.gd:29 | mine | both |
| R4.64 | `<…> the other way round` | exploration/MapChangeCheck.gd:31 | mine | both |
| R4.65 | `every change come about` | exploration/MapChangeCheck.gd:38 | mine | both |
| R4.66 | `no change come about` | exploration/MapChangeCheck.gd:39 | mine | both |

Yours:

### `exploration/MapElements.gd`

| # | Now | Where | Who | Build |
|---|---|---|---|---|
| R4.67 | `Lamp` | exploration/MapElements.gd:615 | mine | both |

Yours:

### `exploration/MapLabel.gd`

| # | Now | Where | Who | Build |
|---|---|---|---|---|
| R4.68 | `Label:` | exploration/MapLabel.gd:55 | mine | both |

Yours:

### `exploration/Memento.gd`

| # | Now | Where | Who | Build |
|---|---|---|---|---|
| R4.69 | `Roamer` | exploration/Memento.gd:37 | mine | both |
| R4.70 | `<…> winds the stopped clock back a breath: <…>.` | exploration/Memento.gd:42 | mine | both |
| R4.71 | `for a moment nothing near moves` | exploration/Memento.gd:43 | mine | both |
| R4.72 | `nothing near to hold` | exploration/Memento.gd:43 | mine | both |
| R4.73 | `<…> looks through the lighthouse lens: the room as it was shows a while.` | exploration/Memento.gd:48 | mine | both |
| R4.74 | `<…> holds the child's shoe: it knows no way to go - put a pin on the map.` | exploration/Memento.gd:52 | mine | both |
| R4.75 | `<…> sets the child's shoe down: small prints glow, leading the way.` | exploration/Memento.gd:62 | mine | both |

Yours:

### `exploration/OutsideMoves.gd`

| # | Now | Where | Who | Build |
|---|---|---|---|---|
| R4.76 | `Only in a fight` | exploration/OutsideMoves.gd:39,377 | mine | both |
| R4.77 | `Mends a wound` | exploration/OutsideMoves.gd:40 | mine | both |
| R4.78 | `Brings somebody back` | exploration/OutsideMoves.gd:41 | mine | both |
| R4.79 | `Quickens the party's pace` | exploration/OutsideMoves.gd:42 | mine | both |
| R4.80 | `Hides the party` | exploration/OutsideMoves.gd:43 | mine | both |
| R4.81 | `Calls a familiar, or sends it back to her shoulder` | exploration/OutsideMoves.gd:44 | mine | both |
| R4.82 | `Strikes a guard blind` | exploration/OutsideMoves.gd:45 | mine | both |
| R4.83 | `Scares a guard off` | exploration/OutsideMoves.gd:46 | mine | both |
| R4.84 | `Bewilders a guard` | exploration/OutsideMoves.gd:47 | mine | both |
| R4.85 | `Learns a guard's round` | exploration/OutsideMoves.gd:48 | mine | both |
| R4.86 | `Stills a ward or a magic sensor` | exploration/OutsideMoves.gd:49 | mine | both |
| R4.87 | `Aimed: a hit starts a fight, and whoever it hit takes it first. Or it breaks a wall` | exploration/OutsideMoves.gd:50 | mine | both |
| R4.88 | `Steps the party ahead, over anything` | exploration/OutsideMoves.gd:51 | mine | both |
| R4.89 | `Lifts the party over low things` | exploration/OutsideMoves.gd:52 | mine | both |
| R4.90 | `Leaves a lure for the guards` | exploration/OutsideMoves.gd:53 | mine | both |
| R4.91 | `Makes somewhere to hide` | exploration/OutsideMoves.gd:54 | mine | both |
| R4.92 | `Aimed: lays a trap there` | exploration/OutsideMoves.gd:55 | mine | both |
| R4.93 | `Hacks a magical trap's casting apart as it goes off` | exploration/OutsideMoves.gd:56 | mine | both |
| R4.94 | `Hides everybody but Cyrus, who all follow him` | exploration/OutsideMoves.gd:57 | mine | both |
| R4.95 | `Makes the party look like the guards here` | exploration/OutsideMoves.gd:58 | mine | both |
| R4.96 | `Hides them, and sends a double off for the guards to chase` | exploration/OutsideMoves.gd:59 | mine | both |
| R4.97 | `Sends a guard off on an errand` | exploration/OutsideMoves.gd:60 | mine | both |
| R4.98 | `Shows every ward, magic sensor and magical trap` | exploration/OutsideMoves.gd:61 | mine | both |
| R4.99 | `An eye to steer that nothing notices` | exploration/OutsideMoves.gd:62 | mine | both |
| R4.100 | `Goes up ahead of him: lights the ground, and every guard hears it` | exploration/OutsideMoves.gd:63 | mine | both |
| R4.101 | `Whoever leads gets small enough for grates and small gaps` | exploration/OutsideMoves.gd:64 | mine | both |
| R4.102 | `A light leads a guard off, his eyes on nothing else` | exploration/OutsideMoves.gd:65 | mine | both |
| R4.103 | `Holds whoever is near still a moment` | exploration/OutsideMoves.gd:66 | mine | both |
| R4.104 | `Shows the marks of how a place was` | exploration/OutsideMoves.gd:67 | mine | both |
| R4.105 | `Glowing prints lead the way to a pin` | exploration/OutsideMoves.gd:68 | mine | both |
| R4.106 | `Silent` | exploration/OutsideMoves.gd:219 | mine | both |
| R4.107 | `Quiet: <…> tiles` | exploration/OutsideMoves.gd:221 | mine | both |
| R4.108 | `Loud: <…> tiles` | exploration/OutsideMoves.gd:223 | mine | both |
| R4.109 | `Noise unmarked` | exploration/OutsideMoves.gd:224 | mine | both |
| R4.110 | `through the <…>` | exploration/OutsideMoves.gd:297,299 | mine | both |
| R4.111 | `<…> has no castings of <…><…> left` | exploration/OutsideMoves.gd:307,323 | mine | both |
| R4.112 | `or deeper` | exploration/OutsideMoves.gd:308,324 | mine | both |
| R4.113 | `<…> has none left` | exploration/OutsideMoves.gd:374 | mine | both |
| R4.114 | `Only as a magical trap goes off` | exploration/OutsideMoves.gd:379 | mine | both |
| R4.115 | `On <…>'s shoulder already` | exploration/OutsideMoves.gd:387 | mine | both |
| R4.116 | `Only on a watched map` | exploration/OutsideMoves.gd:391 | mine | both |
| R4.117 | `A familiar is out already` | exploration/OutsideMoves.gd:400 | mine | both |
| R4.118 | `<…> is down` | exploration/OutsideMoves.gd:402 | mine | both |
| R4.119 | `Not now` | exploration/OutsideMoves.gd:404 | mine | both |
| R4.120 | `Too late for that` | exploration/OutsideMoves.gd:406 | mine | both |
| R4.121 | `Nobody is hurt` | exploration/OutsideMoves.gd:411 | mine | both |
| R4.122 | `Nobody has fallen` | exploration/OutsideMoves.gd:414 | mine | both |
| R4.123 | `Already hurrying` | exploration/OutsideMoves.gd:417 | mine | both |
| R4.124 | `Nobody in reach it could take hold of` | exploration/OutsideMoves.gd:422 | mine | both |
| R4.125 | `Nobody in reach with a round still to learn` | exploration/OutsideMoves.gd:430 | mine | both |
| R4.126 | `No ward or magic sensor in reach` | exploration/OutsideMoves.gd:435 | mine | both |
| R4.127 | `Nothing on this map to strike` | exploration/OutsideMoves.gd:446 | mine | both |
| R4.128 | `Not while standing still for something` | exploration/OutsideMoves.gd:455 | mine | both |
| R4.129 | `Already flying` | exploration/OutsideMoves.gd:457 | mine | both |
| R4.130 | `Hidden already` | exploration/OutsideMoves.gd:468 | mine | both |
| R4.131 | `<…> casts <…><…>: <…> health back.` | exploration/OutsideMoves.gd:526 | mine | both |
| R4.132 | `<…> casts <…><…>: <…> is back up, with <number> health - and <number>% weaker until a long rest.` | exploration/OutsideMoves.gd:538 | mine | both |
| R4.133 | `<…> uses <…><…>: the party hurries on for <number> seconds.` | exploration/OutsideMoves.gd:546 | mine | both |
| R4.134 | `<…> casts <…><…>: for <number> seconds every ward, sensor and magical trap here shows.` | exploration/OutsideMoves.gd:558 | mine | both |
| R4.135 | `<…> casts <…><…>: she sees through it, and nothing sees it.` | exploration/OutsideMoves.gd:564 | mine | both |
| R4.136 | `<…> uses <…><…>, and the party is through.` | exploration/OutsideMoves.gd:572 | mine | both |
| R4.137 | `<…> uses <…><…>: the party rises over low things for <number> seconds.` | exploration/OutsideMoves.gd:579 | mine | both |
| R4.138 | `<…> casts <…><…>: for <number> seconds whoever leads fits through grates and small gaps.` | exploration/OutsideMoves.gd:588 | mine | both |
| R4.139 | `<…> casts <…><…>: it hangs over the ground ahead for <number> seconds, and everybody hears it.` | exploration/OutsideMoves.gd:601 | mine | both |
| R4.140 | `<…> uses <…><…>: something stirs ahead, and the guards near it go to look.` | exploration/OutsideMoves.gd:619 | mine | both |
| R4.141 | `<…> casts <…><…>: for <number> seconds the party looks like the guards here.` | exploration/OutsideMoves.gd:626 | mine | both |
| R4.142 | `<…> casts <…><…>: unseen for <number> seconds, and a double of them goes on ahead.` | exploration/OutsideMoves.gd:642 | mine | both |
| R4.143 | `<…> uses <…><…>: cover, where there was none, for <number> seconds.` | exploration/OutsideMoves.gd:649 | mine | both |
| R4.144 | `<…> casts <…><…>: for <number> seconds everybody but Cyrus is unseen, and follows him.` | exploration/OutsideMoves.gd:656 | mine | both |
| R4.145 | `Not there` | exploration/OutsideMoves.gd:810,812 | mine | both |
| R4.146 | `Nobody there to hit` | exploration/OutsideMoves.gd:824 | mine | both |
| R4.147 | `Lamp` | exploration/OutsideMoves.gd:843 | mine | both |
| R4.148 | `<…> puts out <…>'s light with <…>, from afar.` | exploration/OutsideMoves.gd:898 | mine | both |
| R4.149 | `<…> shoots out the light.` | exploration/OutsideMoves.gd:926 | mine | both |
| R4.150 | `<…> uses <…><…>, and it lands on nobody.` | exploration/OutsideMoves.gd:942 | mine | both |
| R4.151 | `<…> uses <…><…>: the wall comes down.` | exploration/OutsideMoves.gd:944 | mine | both |
| R4.152 | `<…> uses <…><…>, and smashes it to pieces.` | exploration/OutsideMoves.gd:944 | mine | both |
| R4.153 | `<…> lays <…><…>.` | exploration/OutsideMoves.gd:977 | mine | both |
| R4.154 | `<…> strews <…> over the ground.` | exploration/OutsideMoves.gd:997 | mine | both |
| R4.155 | `<…> uses <…><…> on <…>: <…> for <number> seconds.` | exploration/OutsideMoves.gd:1032 | mine | both |
| R4.156 | `struck blind` | exploration/OutsideMoves.gd:1033 | mine | both |
| R4.157 | `he runs` | exploration/OutsideMoves.gd:1033 | mine | both |
| R4.158 | `<…> uses <…><…>: <…>'s round is known.` | exploration/OutsideMoves.gd:1036 | mine | both |
| R4.159 | `<…> casts <…><…>: a light beckons <…> away, for <number> seconds.` | exploration/OutsideMoves.gd:1040 | mine | both |
| R4.160 | `<…> casts <…><…> on <…>: off he goes on some errand, for <number> seconds.` | exploration/OutsideMoves.gd:1044 | mine | both |
| R4.161 | `<…> casts <…><…>: <…> is still for <number> seconds.` | exploration/OutsideMoves.gd:1048 | mine | both |
| R4.162 | `<…>'s readied <…> comes to nothing - <…>.` | exploration/OutsideMoves.gd:1099 | mine | both |
| R4.163 | `<…>'s readied <…> goes off!` | exploration/OutsideMoves.gd:1102 | mine | both |

Yours:

### `exploration/Picture.gd`

| # | Now | Where | Who | Build |
|---|---|---|---|---|
| R4.164 | `Hotspot` | exploration/Picture.gd:62 | can't tell (there by 2026-09-27) | both |
| R4.165 | `Puzzle` | exploration/Picture.gd:67 | Codex's (2026-12-13) | both |

Yours:

### `exploration/PictureInteractable.gd`

| # | Now | Where | Who | Build |
|---|---|---|---|---|
| R4.166 | `Look closer` | exploration/PictureInteractable.gd:14 | can't tell (there by 2026-09-27) | both |

Yours:

### `exploration/Pictures.gd`

| # | Now | Where | Who | Build |
|---|---|---|---|---|
| R4.167 | `Those don't go together.` | exploration/Pictures.gd:44 | mine | both |
| R4.168 | `There's no room left to carry that.` | exploration/Pictures.gd:333 | mine | both |
| R4.169 | `Use <…> on <…>` | exploration/Pictures.gd:713,1170 | can't tell (there by 2026-09-27) | both |
| R4.170 | `<…> in hand` | exploration/Pictures.gd:714 | mine | both |
| R4.171 | `(seen)` | exploration/Pictures.gd:716,1173 | mine | both |
| R4.172 | `Use <…> on...` | exploration/Pictures.gd:1157,1166 | can't tell (there by 2026-09-27) | both |
| R4.173 | `Noticed <number> of <number>` | exploration/Pictures.gd:1191 | mine | both |
| R4.174 | `Hold it over the picture to look closer` | exploration/Pictures.gd:1236 | mine | both |
| R4.175 | `Put <…> and this together` | exploration/Pictures.gd:1238 | mine | both |
| R4.176 | `Pick it up to use on something, or to put with something else` | exploration/Pictures.gd:1240 | mine | both |
| R4.177 | `Back to journal  ·  Drag to pan, scroll to zoom` | exploration/Pictures.gd:1323 | Codex's (2026-12-13) | both |

Yours:

### `exploration/PlantSpot.gd`

| # | Now | Where | Who | Build |
|---|---|---|---|---|
| R4.178 | `Leave it here` | exploration/PlantSpot.gd:19 | mine | both |
| R4.179 | `Leave the <…> here` | exploration/PlantSpot.gd:35 | mine | both |
| R4.180 | `You leave the <…> where it will be found.` | exploration/PlantSpot.gd:47 | mine | both |
| R4.181 | `Plant <…>` | exploration/PlantSpot.gd:60 | mine | both |

Yours:

### `exploration/Rehearsal.gd`

| # | Now | Where | Who | Build |
|---|---|---|---|---|
| R4.182 | `Rehearse` | exploration/Rehearsal.gd:29 | mine | both |
| R4.183 | `The dream gives you the <…> for this run.` | exploration/Rehearsal.gd:40 | mine | both |

Yours:

### `exploration/RestSpot.gd`

| # | Now | Where | Who | Build |
|---|---|---|---|---|
| R4.184 | `The party rests a while by the <…>.` | exploration/RestSpot.gd:96 | mine | both |
| R4.185 | `Rest an hour` | exploration/RestSpot.gd:203 | mine | both |
| R4.186 | `Rested here today` | exploration/RestSpot.gd:205 | mine | both |
| R4.187 | `A rest spot gives one short rest a day.` | exploration/RestSpot.gd:207 | mine | both |
| R4.188 | `Travel by Iris's rainbow` | exploration/RestSpot.gd:225 | mine | both |
| R4.189 | `Sleep, and dream` | exploration/RestSpot.gd:231 | mine | both |

Yours:

### `exploration/RetchSpot.gd`

| # | Now | Where | Who | Build |
|---|---|---|---|---|
| R4.190 | `Retch here` | exploration/RetchSpot.gd:28 | mine | both |

Yours:

### `exploration/Routine.gd`

| # | Now | Where | Who | Build |
|---|---|---|---|---|
| R4.191 | `(when <…>)` | exploration/Routine.gd:621 | mine | both |

Yours:

### `exploration/RoutineStep.gd`

| # | Now | Where | Who | Build |
|---|---|---|---|---|
| R4.192 | `(meets <…>)` | exploration/RoutineStep.gd:107 | mine | both |
| R4.193 | `(waits: <…>)` | exploration/RoutineStep.gd:109 | mine | both |

Yours:

### `exploration/ShiftingRoom.gd`

| # | Now | Where | Who | Build |
|---|---|---|---|---|
| R4.194 | `Shifting room (<number> layouts)` | exploration/ShiftingRoom.gd:108 | mine | both |

Yours:

### `exploration/Sluice.gd`

| # | Now | Where | Who | Build |
|---|---|---|---|---|
| R4.195 | `Sluice` | exploration/Sluice.gd:241,315 | mine | both |
| R4.196 | `Floods` | exploration/Sluice.gd:328 | mine | both |
| R4.197 | `Drains` | exploration/Sluice.gd:328 | mine | both |
| R4.198 | `no flag` | exploration/Sluice.gd:328 | mine | both |
| R4.199 | `Floods from another` | exploration/Sluice.gd:330 | mine | both |

Yours:

### `exploration/SluiceKeeper.gd`

| # | Now | Where | Who | Build |
|---|---|---|---|---|
| R4.200 | `Sluice` | exploration/SluiceKeeper.gd:69 | mine | both |
| R4.201 | `Interactable` | exploration/SluiceKeeper.gd:72,235,320 | Codex's (2026-12-13) | both |

Yours:

### `exploration/SmallGap.gd`

| # | Now | Where | Who | Build |
|---|---|---|---|---|
| R4.202 | `Small gap` | exploration/SmallGap.gd:30 | mine | both |

Yours:

### `exploration/SoundArea.gd`

| # | Now | Where | Who | Build |
|---|---|---|---|---|
| R4.203 | `Sound: <…> / <…>` | exploration/SoundArea.gd:101 | mine | both |

Yours:

### `exploration/Stash.gd`

| # | Now | Where | Who | Build |
|---|---|---|---|---|
| R4.204 | `Found <…>.` | exploration/Stash.gd:44 | mine | both |
| R4.205 | `nothing after all` | exploration/Stash.gd:44 | mine | both |

Yours:

### `exploration/StealthDoor.gd`

| # | Now | Where | Who | Build |
|---|---|---|---|---|
| R4.206 | `Go through` | exploration/StealthDoor.gd:49 | mine | both |
| R4.207 | `It doesn't open - not yet.` | exploration/StealthDoor.gd:323 | mine | both |
| R4.208 | `It's barred from the other side.` | exploration/StealthDoor.gd:331 | mine | both |
| R4.209 | `Door (open)` | exploration/StealthDoor.gd:379 | mine | both |

Yours:

### `exploration/StealthGoal.gd`

| # | Now | Where | Who | Build |
|---|---|---|---|---|
| R4.210 | `Slip out` | exploration/StealthGoal.gd:38 | can't tell (there by 2026-09-27) | both |
| R4.211 | `Ghost - nobody so much as noticed.` | exploration/StealthGoal.gd:55 | can't tell (there by 2026-09-27) | both |
| R4.212 | `Made it out.` | exploration/StealthGoal.gd:56,76 | can't tell (there by 2026-09-27) | both |
| R4.213 | `<number> of <number> done.` | exploration/StealthGoal.gd:81 | mine | both |

Yours:

### `exploration/StealthPickup.gd`

| # | Now | Where | Who | Build |
|---|---|---|---|---|
| R4.214 | `Take` | exploration/StealthPickup.gd:22 | mine | both |
| R4.215 | `Take the <…>` | exploration/StealthPickup.gd:36 | mine | both |

Yours:

### `exploration/StealthSight.gd`

| # | Now | Where | Who | Build |
|---|---|---|---|---|
| R4.216 | `Blocks` | exploration/StealthSight.gd:60 | can't tell (there by 2026-09-27) | both |

Yours:

### `exploration/StealthWatch.gd`

| # | Now | Where | Who | Build |
|---|---|---|---|---|
| R4.217 | `Wary` | exploration/StealthWatch.gd:159 | can't tell (there by 2026-09-27) | both |
| R4.218 | `Alarmed` | exploration/StealthWatch.gd:159 | can't tell (there by 2026-09-27) | both |
| R4.219 | `Heartbeat` | exploration/StealthWatch.gd:353 | can't tell (there by 2026-09-27) | both |
| R4.220 | `Sting` | exploration/StealthWatch.gd:354 | can't tell (there by 2026-09-27) | both |
| R4.221 | `<…> looks like themselves again.` | exploration/StealthWatch.gd:569 | mine | both |
| R4.222 | `Too late for that` | exploration/StealthWatch.gd:605,1429,1775,1991,3031,4734,5863 | can't tell (there by 2026-09-27) | both |
| R4.223 | `Already changing` | exploration/StealthWatch.gd:607 | can't tell (there by 2026-09-27) | both |
| R4.224 | `Not while dragging a body` | exploration/StealthWatch.gd:609,1993,2020,3037,5865 | can't tell (there by 2026-09-27) | both |
| R4.225 | `Not while talking` | exploration/StealthWatch.gd:611,3039 | mine | both |
| R4.226 | `Not while poisoning` | exploration/StealthWatch.gd:613,1997,2024,5869 | mine | both |
| R4.227 | `Already out of sight` | exploration/StealthWatch.gd:694 | can't tell (there by 2026-09-27) | both |
| R4.228 | `Can't hide while <…> can see him` | exploration/StealthWatch.gd:701 | can't tell (there by 2026-09-27) | both |
| R4.229 | `Nobody here knows a spell to hide the party` | exploration/StealthWatch.gd:769 | mine | both |
| R4.230 | `Everybody is invisible already` | exploration/StealthWatch.gd:771 | mine | both |
| R4.231 | `<…> is invisible already` | exploration/StealthWatch.gd:774 | mine | both |
| R4.232 | `<…> needs <number> castings of <…> - one for each of them - and has <number>` | exploration/StealthWatch.gd:778 | mine | both |
| R4.233 | `<…> casts <…> through the <…>, and <…> fade<…> from sight.` | exploration/StealthWatch.gd:803 | mine | both |
| R4.234 | `<…>'s invisibility wears off.` | exploration/StealthWatch.gd:832 | mine | both |
| R4.235 | `<…> lets go of <…> for <…>.` | exploration/StealthWatch.gd:856 | mine | both |
| R4.236 | `Ask <…> to end <…>` | exploration/StealthWatch.gd:896 | mine | both |
| R4.237 | `End <…>` | exploration/StealthWatch.gd:896 | mine | both |
| R4.238 | `<…> agrees to end <…>.` | exploration/StealthWatch.gd:926 | mine | both |
| R4.239 | `<…> keeps <…> up.` | exploration/StealthWatch.gd:926 | mine | both |
| R4.240 | `<…> lets go of <…>.` | exploration/StealthWatch.gd:941 | mine | both |
| R4.241 | `<…>'s tether to <…> wears through.` | exploration/StealthWatch.gd:955 | mine | both |
| R4.242 | `It holds already` | exploration/StealthWatch.gd:989 | mine | both |
| R4.243 | `They need Cyrus to follow` | exploration/StealthWatch.gd:991 | mine | both |
| R4.244 | `The company goes its own ways again, and the guards' eyes clear.` | exploration/StealthWatch.gd:1040 | mine | both |
| R4.245 | `<…> flickers back into sight.` | exploration/StealthWatch.gd:1052 | mine | both |
| R4.246 | `<…> walks on to <…>!` | exploration/StealthWatch.gd:1329 | mine | both |
| R4.247 | `The illusory cover fades.` | exploration/StealthWatch.gd:1354 | mine | both |
| R4.248 | `<…> walks into the trap, and is down.` | exploration/StealthWatch.gd:1401 | mine | both |
| R4.249 | `Only a move that lands on a guard can be readied out here` | exploration/StealthWatch.gd:1425 | mine | both |
| R4.250 | `<…> has <…> readied already` | exploration/StealthWatch.gd:1427 | mine | both |
| R4.251 | `Choose what it waits for` | exploration/StealthWatch.gd:1431 | mine | both |
| R4.252 | `<…> is not here` | exploration/StealthWatch.gd:1435 | mine | both |
| R4.253 | `Choose where the area goes` | exploration/StealthWatch.gd:1439 | mine | both |
| R4.254 | `Point it away from <…>` | exploration/StealthWatch.gd:1441 | mine | both |
| R4.255 | `<…> can't see there` | exploration/StealthWatch.gd:1443 | mine | both |
| R4.256 | `Choose who to watch` | exploration/StealthWatch.gd:1446 | mine | both |
| R4.257 | `<…> can't see <…>` | exploration/StealthWatch.gd:1448 | mine | both |
| R4.258 | `a guard steps into the cone` | exploration/StealthWatch.gd:1478 | mine | both |
| R4.259 | `<…> readies <…><…> - for when <…>.` | exploration/StealthWatch.gd:1481 | mine | both |
| R4.260 | `<…>'s readied <…> comes to nothing - <…>.` | exploration/StealthWatch.gd:1514 | mine | both |
| R4.261 | `they are gone` | exploration/StealthWatch.gd:1554 | mine | both |
| R4.262 | `the marked area is out of sight` | exploration/StealthWatch.gd:1560 | mine | both |
| R4.263 | `<…> is out of sight` | exploration/StealthWatch.gd:1575 | mine | both |
| R4.264 | `the one watched` | exploration/StealthWatch.gd:1575 | mine | both |
| R4.265 | `The familiar is out already` | exploration/StealthWatch.gd:1770 | mine | both |
| R4.266 | `Nobody here knows a spell to call a familiar` | exploration/StealthWatch.gd:1773 | mine | both |
| R4.267 | `Not now` | exploration/StealthWatch.gd:1777,4738 | mine | both |
| R4.268 | `Not in the middle of something` | exploration/StealthWatch.gd:1779 | mine | both |
| R4.269 | `<…> casts <…><…>: a <…> answers, and she sees through its eyes.` | exploration/StealthWatch.gd:1801 | mine | both |
| R4.270 | `<…> flares: there is magic about. The <…> comes apart - and the map is <…>.` | exploration/StealthWatch.gd:1904 | mine | both |
| R4.271 | `<…> <…> the <…> - and goes to see what it was about.` | exploration/StealthWatch.gd:1909 | mine | both |
| R4.272 | `chases off` | exploration/StealthWatch.gd:1910 | mine | both |
| R4.273 | `kicks out at` | exploration/StealthWatch.gd:1910 | mine | both |
| R4.274 | `Blocks` | exploration/StealthWatch.gd:1953,6215 | can't tell (there by 2026-09-27) | both |
| R4.275 | `Not while changing` | exploration/StealthWatch.gd:1995,2022,3035,5867 | can't tell (there by 2026-09-27) | both |
| R4.276 | `Already moving` | exploration/StealthWatch.gd:2000 | can't tell (there by 2026-09-27) | both |
| R4.277 | `Lamp` | exploration/StealthWatch.gd:2146 | mine | both |
| R4.278 | `<…>'s light goes out.` | exploration/StealthWatch.gd:2245 | mine | both |
| R4.279 | `<…> lights his torch again.` | exploration/StealthWatch.gd:2256 | mine | both |
| R4.280 | `Somebody is in the way.` | exploration/StealthWatch.gd:2322 | mine | both |
| R4.281 | `The lamp goes out.` | exploration/StealthWatch.gd:2385 | mine | both |
| R4.282 | `You pinch out the lamp.` | exploration/StealthWatch.gd:2385 | mine | both |
| R4.283 | `No room to carry it.` | exploration/StealthWatch.gd:2395 | mine | both |
| R4.284 | `notices a door left open` | exploration/StealthWatch.gd:2552 | mine | both |
| R4.285 | `notices a lamp gone out` | exploration/StealthWatch.gd:2553 | mine | both |
| R4.286 | `notices something gone` | exploration/StealthWatch.gd:2554 | mine | both |
| R4.287 | `notices fresh prints, and follows them` | exploration/StealthWatch.gd:2555 | mine | both |
| R4.288 | `notices something odd about a hiding spot` | exploration/StealthWatch.gd:2556 | mine | both |
| R4.289 | `notices something` | exploration/StealthWatch.gd:2558 | mine | both |
| R4.290 | `<…> lights the lamp again.` | exploration/StealthWatch.gd:2582 | mine | both |
| R4.291 | `<…> shuts the door.` | exploration/StealthWatch.gd:2587 | mine | both |
| R4.292 | `You heard every word of it.` | exploration/StealthWatch.gd:2718 | mine | both |
| R4.293 | `<…> waits for <…>, who does not come - and goes looking.` | exploration/StealthWatch.gd:2783 | mine | both |
| R4.294 | `<…> runs to tell somebody!` | exploration/StealthWatch.gd:2816 | mine | both |
| R4.295 | `<…> tells <…> what they saw - he goes to look.` | exploration/StealthWatch.gd:2855 | mine | both |
| R4.296 | `Nobody so much as noticed.` | exploration/StealthWatch.gd:2886 | mine | both |
| R4.297 | `Noticed, but never caught.` | exploration/StealthWatch.gd:2887 | mine | both |
| R4.298 | `It came to blows.` | exploration/StealthWatch.gd:2888 | mine | both |
| R4.299 | `Ghost` | exploration/StealthWatch.gd:2938 | mine | both |
| R4.300 | `Shadow` | exploration/StealthWatch.gd:2940 | mine | both |
| R4.301 | `Brawler` | exploration/StealthWatch.gd:2941 | mine | both |
| R4.302 | `Edible` | exploration/StealthWatch.gd:3002 | mine | both |
| R4.303 | `Already at it` | exploration/StealthWatch.gd:3033 | mine | both |
| R4.304 | `You stir the <…> into the <…>.` | exploration/StealthWatch.gd:3066 | mine | both |
| R4.305 | `<…> has his <…>.` | exploration/StealthWatch.gd:3125 | mine | both |
| R4.306 | `clutches his stomach and hurries off` | exploration/StealthWatch.gd:3166 | mine | both |
| R4.307 | `slumps where he stands, out cold` | exploration/StealthWatch.gd:3172 | mine | both |
| R4.308 | `sways, and sinks down, too ill to stand` | exploration/StealthWatch.gd:3175 | mine | both |
| R4.309 | `The dart finds <…>.` | exploration/StealthWatch.gd:3641 | mine | both |
| R4.310 | `The dart misses, and is lost.` | exploration/StealthWatch.gd:3642 | mine | both |
| R4.311 | `<…> lands with a clatter.` | exploration/StealthWatch.gd:3659 | can't tell (there by 2026-09-27) | both |
| R4.312 | `<…> saw that thrown.` | exploration/StealthWatch.gd:3832 | mine | both |
| R4.313 | `<…> is out cold.` | exploration/StealthWatch.gd:4298 | can't tell (there by 2026-09-27) | both |
| R4.314 | `Hide the body here` | exploration/StealthWatch.gd:4325 | can't tell (there by 2026-09-27) | both |
| R4.315 | `Put the body down` | exploration/StealthWatch.gd:4325 | can't tell (there by 2026-09-27) | both |
| R4.316 | `Drag the body` | exploration/StealthWatch.gd:4336 | can't tell (there by 2026-09-27) | both |
| R4.317 | `Can't be taken down` | exploration/StealthWatch.gd:4341 | can't tell (there by 2026-09-27) | both |
| R4.318 | `Pick <…>'s pocket` | exploration/StealthWatch.gd:4345 | can't tell (there by 2026-09-27) | both |
| R4.319 | `Plant evidence` | exploration/StealthWatch.gd:4352 | mine | both |
| R4.320 | `Plant evidence on <…>` | exploration/StealthWatch.gd:4352 | mine | both |
| R4.321 | `Have a word` | exploration/StealthWatch.gd:4367 | mine | both |
| R4.322 | `Vault over` | exploration/StealthWatch.gd:4372 | can't tell (there by 2026-09-27) | both |
| R4.323 | `<…> is stuffed out of sight.` | exploration/StealthWatch.gd:4471 | mine | both |
| R4.324 | `Lifted from <…>: <…>.` | exploration/StealthWatch.gd:4555 | can't tell (there by 2026-09-27) | both |
| R4.325 | `<…> <…> <…><…> - the alert goes up, and will not come down below <…>!` | exploration/StealthWatch.gd:4606 | mine | both |
| R4.326 | `screams: they have found` | exploration/StealthWatch.gd:4607 | mine | both |
| R4.327 | `has found` | exploration/StealthWatch.gd:4607 | can't tell (there by 2026-09-27) | both |
| R4.328 | `, hidden away` | exploration/StealthWatch.gd:4608 | can't tell (there by 2026-09-27) | both |
| R4.329 | `<…> brings <…> round.` | exploration/StealthWatch.gd:4666 | mine | both |
| R4.330 | `All quiet out back.` | exploration/StealthWatch.gd:4698 | mine | both |
| R4.331 | `Been round the stores - nothing there.` | exploration/StealthWatch.gd:4698 | mine | both |
| R4.332 | `Rats, that's all it was.` | exploration/StealthWatch.gd:4698 | mine | both |
| R4.333 | `Nothing to worry about out there.` | exploration/StealthWatch.gd:4699 | mine | both |
| R4.334 | `Good. I'll pass it on.` | exploration/StealthWatch.gd:4700 | mine | both |
| R4.335 | `Thank the gods for that.` | exploration/StealthWatch.gd:4700 | mine | both |
| R4.336 | `Right. Back to it, then.` | exploration/StealthWatch.gd:4700 | mine | both |
| R4.337 | `Glad to hear it.` | exploration/StealthWatch.gd:4701 | mine | both |
| R4.338 | `Already talking` | exploration/StealthWatch.gd:4736 | mine | both |
| R4.339 | `Nothing to settle` | exploration/StealthWatch.gd:4744 | mine | both |
| R4.340 | `They won't settle - a body was found` | exploration/StealthWatch.gd:4746 | mine | both |
| R4.341 | `<…> passes it on` | exploration/StealthWatch.gd:4805 | mine | both |
| R4.342 | `<…> - the guards settle. <…>.` | exploration/StealthWatch.gd:4819 | mine | both |
| R4.343 | `Word goes round` | exploration/StealthWatch.gd:4820 | mine | both |
| R4.344 | `The guards will not settle below <…> - a body was found.` | exploration/StealthWatch.gd:4822 | mine | both |
| R4.345 | `<…> stops you.` | exploration/StealthWatch.gd:4873 | can't tell (there by 2026-09-27) | both |
| R4.346 | `<…> waves you on.` | exploration/StealthWatch.gd:4897 | can't tell (there by 2026-09-27) | both |
| R4.347 | `<…>'s familiar slips away.` | exploration/StealthWatch.gd:5705 | mine | both |
| R4.348 | `You spring on <…>!` | exploration/StealthWatch.gd:5757 | mine | both |
| R4.349 | `<…> has spotted you!` | exploration/StealthWatch.gd:5759 | can't tell (there by 2026-09-27) | both |
| R4.350 | `<…> gives the alarm, and nobody is left to answer it.` | exploration/StealthWatch.gd:5805 | mine | both |
| R4.351 | `<…> shouts for the others!` | exploration/StealthWatch.gd:5895 | can't tell (there by 2026-09-27) | both |
| R4.352 | `Slipped the <…> into <…>'s pocket. Now somebody only has to find it.` | exploration/StealthWatch.gd:6626 | mine | both |
| R4.353 | `<…> finds the evidence on <…> - and marches him off to answer for it!` | exploration/StealthWatch.gd:6665 | mine | both |
| R4.354 | `<…> is gone - marched off, and not coming back.` | exploration/StealthWatch.gd:6701 | mine | both |
| R4.355 | `<…> goes off where he was sent.` | exploration/StealthWatch.gd:6762 | mine | both |
| R4.356 | `<…> tells you <…> round.` | exploration/StealthWatch.gd:6785 | mine | both |
| R4.357 | `<…> hands over <…>.` | exploration/StealthWatch.gd:6806 | mine | both |

Yours:

### `exploration/StoreInteractable.gd`

| # | Now | Where | Who | Build |
|---|---|---|---|---|
| R4.358 | `Browse` | exploration/StoreInteractable.gd:13 | mine | both |

Yours:

### `exploration/StrewnPatch.gd`

| # | Now | Where | Who | Build |
|---|---|---|---|---|
| R4.359 | `Pick up the <…>` | exploration/StrewnPatch.gd:29 | mine | both |

Yours:

### `exploration/TeachingPoint.gd`

| # | Now | Where | Who | Build |
|---|---|---|---|---|
| R4.360 | `Read more` | exploration/TeachingPoint.gd:80 | not committed, not mine | both |
| R4.361 | `Read more ·` | exploration/TeachingPoint.gd:91 | not committed, not mine | both |
| R4.362 | `Dismiss` | exploration/TeachingPoint.gd:92 | not committed, not mine | both |
| R4.363 | `Esc` | exploration/TeachingPoint.gd:92 | not committed, not mine | both |

Yours:

### `exploration/TerraceEdge.gd`

| # | Now | Where | Who | Build |
|---|---|---|---|---|
| R4.364 | `Blocks` | exploration/TerraceEdge.gd:43 | Codex's (2026-12-14) | both |

Yours:

### `exploration/WaterPatch.gd`

| # | Now | Where | Who | Build |
|---|---|---|---|---|
| R4.365 | `Water` | exploration/WaterPatch.gd:169 | Codex's (2026-12-14) | both |

Yours:

### `exploration/scout_tools.gd`

| # | Now | Where | Who | Build |
|---|---|---|---|---|
| R4.366 | `Gold · known route↵Red · watched ground↵Press again to confirm.` | exploration/scout_tools.gd:187 | Codex's (2026-12-13) | both |
| R4.367 | `Caution` | exploration/scout_tools.gd:325 | Codex's (2026-12-13) | both |

Yours:

### `maps/stealth_stages/elements_cellar_fight.tres`

| # | Now | Where | Who | Build |
|---|---|---|---|---|
| R4.368 | `A Fight Across the Cistern` | maps/stealth_stages/elements_cellar_fight.tres:63 | mine | playtest |

Yours:

### `maps/stealth_stages/elements_fight.tres`

| # | Now | Where | Who | Build |
|---|---|---|---|---|
| R4.369 | `A Fight Among the Elements` | maps/stealth_stages/elements_fight.tres:63 | mine | playtest |

Yours:

### `maps/stealth_stages/quests_rats.tres`

| # | Now | Where | Who | Build |
|---|---|---|---|---|
| R4.370 | `Rats in the Cellar` | maps/stealth_stages/quests_rats.tres:56 | mine | playtest |

Yours:

### `maps/stealth_stages/quests_rook.tres`

| # | Now | Where | Who | Build |
|---|---|---|---|---|
| R4.371 | `Rook and a Friend` | maps/stealth_stages/quests_rook.tres:50 | mine | playtest |

Yours:

## R5. The card game's own screens

`cards/`.

### `cards/CardBattle.gd`

| # | Now | Where | Who | Build |
|---|---|---|---|---|
| R5.1 | `You` | cards/CardBattle.gd:193 | Codex's (2026-12-14) | both |
| R5.2 | `Partner` | cards/CardBattle.gd:223 | mine | both |
| R5.3 | `You are down for this fight.` | cards/CardBattle.gd:430 | mine | both |
| R5.4 | `No such card.` | cards/CardBattle.gd:432 | mine | both |
| R5.5 | `An unknown card.` | cards/CardBattle.gd:436 | mine | both |
| R5.6 | `It cannot be played.` | cards/CardBattle.gd:438 | mine | both |
| R5.7 | `Entangled: no Attacks this turn.` | cards/CardBattle.gd:440 | mine | both |
| R5.8 | `Not enough energy.` | cards/CardBattle.gd:442 | mine | both |
| R5.9 | `Choose an enemy.` | cards/CardBattle.gd:444 | mine | both |
| R5.10 | `Your Tethers are all held: let one go first.` | cards/CardBattle.gd:448 | mine | both |
| R5.11 | `Overtime: <…> turn is over.` | cards/CardBattle.gd:574 | mine | both |
| R5.12 | `<…> is down!` | cards/CardBattle.gd:757 | mine | both |
| R5.13 | `<…> falls<…>.` | cards/CardBattle.gd:787 | mine | both |
| R5.14 | `- for now` | cards/CardBattle.gd:787 | mine | both |
| R5.15 | `<…> lets go of what it took.` | cards/CardBattle.gd:803 | mine | both |
| R5.16 | `<…> loses <number> to poison.` | cards/CardBattle.gd:888 | mine | both |
| R5.17 | `<…> burn<…> for <number>.` | cards/CardBattle.gd:958 | mine | both |
| R5.18 | `<…> sleeps.` | cards/CardBattle.gd:1023 | mine | both |
| R5.19 | `shakes off its sleep` | cards/CardBattle.gd:1033 | mine | both |
| R5.20 | `<…> stays curled up.` | cards/CardBattle.gd:1038 | mine | both |
| R5.21 | `<…> winds up: <…> in <number>.` | cards/CardBattle.gd:1048 | mine | both |
| R5.22 | `<…> wakes!` | cards/CardBattle.gd:1392 | mine | both |
| R5.23 | `<…> curls up!` | cards/CardBattle.gd:1407 | mine | both |
| R5.24 | `<…> uncurls.` | cards/CardBattle.gd:1427 | mine | both |
| R5.25 | `A card falls out of <…>.` | cards/CardBattle.gd:1441 | mine | both |
| R5.26 | `<…> calls a <…>.` | cards/CardBattle.gd:1523 | mine | both |
| R5.27 | `<…> rises again.` | cards/CardBattle.gd:1571 | mine | both |
| R5.28 | `<…> gives <…> <number> <…>.` | cards/CardBattle.gd:1599 | mine | both |
| R5.29 | `<…> takes <number> of <…> cards.` | cards/CardBattle.gd:1623 | mine | both |
| R5.30 | `<…> chokes on it, and spits everything out!` | cards/CardBattle.gd:1632 | mine | both |
| R5.31 | `<…> ties <…> to <…>.` | cards/CardBattle.gd:1816,1840 | mine | both |
| R5.32 | `<…> lets go of <…>.` | cards/CardBattle.gd:1855 | mine | both |
| R5.33 | `A Tether is cut.` | cards/CardBattle.gd:1990 | mine | both |

Yours:

### `cards/CardDefinition.gd`

| # | Now | Where | Who | Build |
|---|---|---|---|---|
| R5.34 | `Attack` | cards/CardDefinition.gd:86 | mine | both |
| R5.35 | `Skill` | cards/CardDefinition.gd:86 | Codex's (2026-12-14) | both |
| R5.36 | `Power` | cards/CardDefinition.gd:86 | mine | both |
| R5.37 | `Status` | cards/CardDefinition.gd:86 | Codex's (2026-12-13) | both |
| R5.38 | `every enemy` | cards/CardDefinition.gd:116,173 | mine | both |
| R5.39 | `the enemy` | cards/CardDefinition.gd:116,173,218 | mine | both |
| R5.40 | `The truth spoken: every word twice.` | cards/CardDefinition.gd:146 | mine | both |
| R5.41 | `Never removed or rewritten.` | cards/CardDefinition.gd:147 | mine | both |
| R5.42 | `Lasts the whole fight.` | cards/CardDefinition.gd:149 | mine | both |
| R5.43 | `Cannot be played.` | cards/CardDefinition.gd:151 | mine | both |
| R5.44 | `In your hand as your turn ends: lose <number> health.` | cards/CardDefinition.gd:153 | mine | both |
| R5.45 | `Ethereal: in your hand as your turn ends, it is exhausted.` | cards/CardDefinition.gd:155 | mine | both |
| R5.46 | `Exhaust.` | cards/CardDefinition.gd:157,244 | mine | both |
| R5.47 | `Deal <…><…><…>.` | cards/CardDefinition.gd:188 | mine | both |
| R5.48 | `<number> times` | cards/CardDefinition.gd:188,253 | mine | both |
| R5.49 | `to every enemy` | cards/CardDefinition.gd:188 | mine | both |
| R5.50 | `Gain <…> Block.` | cards/CardDefinition.gd:193 | mine | both |
| R5.51 | `Draw <number> card<…>.` | cards/CardDefinition.gd:195 | mine | both |
| R5.52 | `Gain <number> energy.` | cards/CardDefinition.gd:197 | mine | both |
| R5.53 | `Give <…> <number> <…>.` | cards/CardDefinition.gd:199,256 | mine | both |
| R5.54 | `Gain <number> <…>.` | cards/CardDefinition.gd:201 | mine | both |
| R5.55 | `Mend <number> health.` | cards/CardDefinition.gd:203 | mine | both |
| R5.56 | `Lose <number> health.` | cards/CardDefinition.gd:205 | mine | both |
| R5.57 | `Gain <number> most health.` | cards/CardDefinition.gd:207 | mine | both |
| R5.58 | `Gain <number> gold.` | cards/CardDefinition.gd:209 | mine | both |
| R5.59 | `Drain <number> health from <…>.` | cards/CardDefinition.gd:211,260 | mine | both |
| R5.60 | `your partner` | cards/CardDefinition.gd:222 | mine | both |
| R5.61 | `At the end of each of your turns:` | cards/CardDefinition.gd:233 | mine | both |
| R5.62 | `As it snaps:` | cards/CardDefinition.gd:238 | mine | both |
| R5.63 | `Every <number> health its holder loses cuts a strand.` | cards/CardDefinition.gd:240 | mine | both |
| R5.64 | `Frays by 1 each turn. Press it to let go early.` | cards/CardDefinition.gd:242 | mine | both |
| R5.65 | `You lose <number><…>.` | cards/CardDefinition.gd:253 | mine | both |
| R5.66 | `It drains <number> of your health.` | cards/CardDefinition.gd:259 | mine | both |
| R5.67 | `Your partner gains <number> Block.` | cards/CardDefinition.gd:287 | mine | both |
| R5.68 | `Your partner mends <number> health.` | cards/CardDefinition.gd:289 | mine | both |
| R5.69 | `Your partner draws <number> card<…>.` | cards/CardDefinition.gd:291 | mine | both |
| R5.70 | `Your partner gains <number> energy.` | cards/CardDefinition.gd:293 | mine | both |
| R5.71 | `Your partner gains <number> <…>.` | cards/CardDefinition.gd:295 | mine | both |

Yours:

### `cards/CardEnemyMove.gd`

| # | Now | Where | Who | Build |
|---|---|---|---|---|
| R5.72 | `its first move` | cards/CardEnemyMove.gd:120 | mine | both |
| R5.73 | `only when a rule says so` | cards/CardEnemyMove.gd:122 | mine | both |
| R5.74 | `never twice running` | cards/CardEnemyMove.gd:124 | mine | both |
| R5.75 | `at most <number> time<…> a fight` | cards/CardEnemyMove.gd:126 | mine | both |
| R5.76 | `not before its turn <number>` | cards/CardEnemyMove.gd:128 | mine | both |
| R5.77 | `then <number> turn<…> before again` | cards/CardEnemyMove.gd:130 | mine | both |
| R5.78 | `lands <number> turns after it is shown` | cards/CardEnemyMove.gd:132 | mine | both |

Yours:

### `cards/CardEnemyRule.gd`

| # | Now | Where | Who | Build |
|---|---|---|---|---|
| R5.79 | `Always` | cards/CardEnemyRule.gd:67 | mine | both |
| R5.80 | `Under <number>% health` | cards/CardEnemyRule.gd:69 | mine | both |
| R5.81 | `While you have <number> Block or more` | cards/CardEnemyRule.gd:71 | mine | both |
| R5.82 | `While you are under <number>% health` | cards/CardEnemyRule.gd:73 | mine | both |
| R5.83 | `While you have <…>` | cards/CardEnemyRule.gd:75 | mine | both |
| R5.84 | `While you have no <…>` | cards/CardEnemyRule.gd:77 | mine | both |
| R5.85 | `While it has <…>` | cards/CardEnemyRule.gd:79 | mine | both |
| R5.86 | `While it has no <…>` | cards/CardEnemyRule.gd:81 | mine | both |
| R5.87 | `While an ally is under <number>% health` | cards/CardEnemyRule.gd:83 | mine | both |
| R5.88 | `Once an ally has fallen` | cards/CardEnemyRule.gd:85 | mine | both |
| R5.89 | `When it is alone` | cards/CardEnemyRule.gd:87 | mine | both |
| R5.90 | `From its turn <number>` | cards/CardEnemyRule.gd:89 | mine | both |
| R5.91 | `Every <number> turns` | cards/CardEnemyRule.gd:91 | mine | both |

Yours:

### `cards/CardFighter.gd`

| # | Now | Where | Who | Build |
|---|---|---|---|---|
| R5.92 | `Block: soaks up damage before health. Gone at the start of its next turn.` | cards/CardFighter.gd:153 | mine | both |
| R5.93 | `Rises in <number>` | cards/CardFighter.gd:545 | mine | both |

Yours:

### `cards/CardGame.gd`

| # | Now | Where | Who | Build |
|---|---|---|---|---|
| R5.94 | `The trace: how much the system has noticed you. Every fight raises it, an elite more, a long fight and a loud card more again; Cover Tracks at a rest lowers it. From 25 and from 50 its programs hit harder, from 50 they are tougher too, at 75 a Glitch goes into every deck, and at 100 you are traced: the hack fails.` | cards/CardGame.gd:80 | mine | both |
| R5.95 | `How hard the run is, chosen before its first room. 0: as the fights are made. 1: enemies choose as in a harder fight. 2: and have a tenth more health. 3: and start each fight with 1 Might.` | cards/CardGame.gd:109 | mine | both |
| R5.96 | `The Card Game, Together` | cards/CardGame.gd:188 | mine | both |
| R5.97 | `A Blessing` | cards/CardGame.gd:235 | mine | both |
| R5.98 | `Given in a dream, for this run. Choose one, whatever your gate.` | cards/CardGame.gd:237 | mine | both |
| R5.99 | `Take it` | cards/CardGame.gd:259 | mine | both |
| R5.100 | `None` | cards/CardGame.gd:263 | mine | both |
| R5.101 | `Who Hacks?` | cards/CardGame.gd:317 | mine | both |
| R5.102 | `Player <number>: Who Hacks?` | cards/CardGame.gd:317 | mine | both |
| R5.103 | `Each gate is a deck of its own, as strong as the others and played its own way. A locked gate opens as its code fragments are found: a layer's boss, a Memento, a hack in the world.` | cards/CardGame.gd:318 | mine | both |
| R5.104 | `You` | cards/CardGame.gd:326 | Codex's (2026-12-14) | both |
| R5.105 | `Your partner` | cards/CardGame.gd:326 | mine | both |
| R5.106 | `Played together over the network.` | cards/CardGame.gd:327 | mine | both |
| R5.107 | `One player` | cards/CardGame.gd:338 | mine | both |
| R5.108 | `Two players, one screen` | cards/CardGame.gd:338 | mine | both |
| R5.109 | `Practice: every gate open` | cards/CardGame.gd:345 | mine | both |
| R5.110 | `Both hands at once` | cards/CardGame.gd:357 | mine | both |
| R5.111 | `Each player's hand on their own half of the screen, played at the same time; else one hand at a time, with Swap (Tab).` | cards/CardGame.gd:359 | mine | both |
| R5.112 | `Rooms together` | cards/CardGame.gd:364 | mine | both |
| R5.113 | `Rewards, rests, shops, events and chests for both at once, each on their half of the screen; else one after the other.` | cards/CardGame.gd:366 | mine | both |
| R5.114 | `Player 1: the keyboard and mouse<…>. Player 2: <…>.` | cards/CardGame.gd:370 | mine | both |
| R5.115 | `, and a pad` | cards/CardGame.gd:370 | mine | both |
| R5.116 | `the keyboard and mouse too (connect a pad to play on your own)` | cards/CardGame.gd:371 | mine | both |
| R5.117 | `Each player on their own device, as in the game.` | cards/CardGame.gd:373 | mine | both |
| R5.118 | `Locked: <number> of its <number> code fragments found.` | cards/CardGame.gd:405 | mine | both |
| R5.119 | `Gate <number>` | cards/CardGame.gd:431 | mine | both |
| R5.120 | `Locked.↵<number> of <number> code fragments found.` | cards/CardGame.gd:447 | mine | both |
| R5.121 | `Player <number>'s` | cards/CardGame.gd:456 | mine | both |
| R5.122 | `Done. Waiting for <…>.` | cards/CardGame.gd:658 | mine | both |
| R5.123 | `<…> is choosing, on their own screen.` | cards/CardGame.gd:712 | mine | both |
| R5.124 | `<…> chooses.` | cards/CardGame.gd:737 | mine | both |
| R5.125 | `takes a Blessing.` | cards/CardGame.gd:912 | mine | both |
| R5.126 | `takes no Blessing.` | cards/CardGame.gd:912 | mine | both |
| R5.127 | `takes <…>.` | cards/CardGame.gd:916 | mine | both |
| R5.128 | `takes nothing.` | cards/CardGame.gd:918 | mine | both |
| R5.129 | `patches up.` | cards/CardGame.gd:921 | mine | both |
| R5.130 | `covers their tracks.` | cards/CardGame.gd:924 | mine | both |
| R5.131 | `mends you.` | cards/CardGame.gd:927 | mine | both |
| R5.132 | `makes a card better.` | cards/CardGame.gd:930 | mine | both |
| R5.133 | `takes a card out.` | cards/CardGame.gd:933 | mine | both |
| R5.134 | `has a card rewritten.` | cards/CardGame.gd:936 | mine | both |
| R5.135 | `buys something.` | cards/CardGame.gd:945 | mine | both |
| R5.136 | `chooses: <…>` | cards/CardGame.gd:951 | mine | both |
| R5.137 | `gives the Message a word.` | cards/CardGame.gd:954 | mine | both |
| R5.138 | `lets the Message be.` | cards/CardGame.gd:954 | mine | both |
| R5.139 | `is done.` | cards/CardGame.gd:956 | mine | both |
| R5.140 | `By lot: <…>` | cards/CardGame.gd:1091,1894 | mine | both |
| R5.141 | `The other player has gone: both are yours to play now.` | cards/CardGame.gd:1109 | mine | both |
| R5.142 | `Compare your deck · close to resume this choice` | cards/CardGame.gd:1162 | Codex's (2026-12-13) | both |
| R5.143 | `Leave the card game. The run is lost.` | cards/CardGame.gd:1168 | mine | both |
| R5.144 | `Layer <number> of <number>` | cards/CardGame.gd:1279,2444 | mine | both |
| R5.145 | `Floor <number> of <number>` | cards/CardGame.gd:1280 | mine | both |
| R5.146 | `Trace <number>` | cards/CardGame.gd:1282 | mine | both |
| R5.147 | `Challenge <number>` | cards/CardGame.gd:1284 | mine | both |
| R5.148 | `Deck (<number>)` | cards/CardGame.gd:1287 | mine | both |
| R5.149 | `Choose where to go next.` | cards/CardGame.gd:1720 | mine | both |
| R5.150 | `<…> votes where to go next (agreeing goes there; else one of the two, by lot).` | cards/CardGame.gd:1722 | mine | both |
| R5.151 | `Layer <number> of <number>.` | cards/CardGame.gd:1727 | mine | both |
| R5.152 | `Elite` | cards/CardGame.gd:1766 | mine | both |
| R5.153 | `Shop` | cards/CardGame.gd:1766 | mine | both |
| R5.154 | `Chest` | cards/CardGame.gd:1766 | mine | both |
| R5.155 | `Then the long rest, and down to layer <number>.` | cards/CardGame.gd:2113 | mine | both |
| R5.156 | `A relic: <…>. <…>` | cards/CardGame.gd:2119,2770 | mine | both |
| R5.157 | `Choose a card to add to your deck.` | cards/CardGame.gd:2125,2742 | mine | both |
| R5.158 | `Choose a card to upgrade.` | cards/CardGame.gd:2297,2425,2749 | mine | both |
| R5.159 | `Take` | cards/CardGame.gd:2318 | mine | both |
| R5.160 | `Take · ×<number>` | cards/CardGame.gd:2318 | Codex's (2026-12-13) | both |
| R5.161 | `<number> owned → <number>` | cards/CardGame.gd:2319 | Codex's (2026-12-13) | both |
| R5.162 | `A Place to Rest` | cards/CardGame.gd:2338 | mine | both |
| R5.163 | `A short rest: mend, study one of your cards to make it better, or cover your tracks.` | cards/CardGame.gd:2347 | mine | both |
| R5.164 | `Or mend your partner.` | cards/CardGame.gd:2347 | mine | both |
| R5.165 | `Patch (mend <number>)` | cards/CardGame.gd:2349 | mine | both |
| R5.166 | `Study (upgrade a card)` | cards/CardGame.gd:2350 | mine | both |
| R5.167 | `Cover Tracks (trace -<number>)` | cards/CardGame.gd:2351 | mine | both |
| R5.168 | `Mend <…> (<number>)` | cards/CardGame.gd:2354 | mine | both |
| R5.169 | `The Long Rest` | cards/CardGame.gd:2414 | mine | both |
| R5.170 | `Everybody is mended fully. Reshape your deck before going deeper: take a card out (forgotten, until the last layer brings it back) or make one better.` | cards/CardGame.gd:2422 | mine | both |
| R5.171 | `Take a card out` | cards/CardGame.gd:2423 | mine | both |
| R5.172 | `Choose a card to take out.` | cards/CardGame.gd:2423 | mine | both |
| R5.173 | `Rest only` | cards/CardGame.gd:2427 | mine | both |
| R5.174 | `Deeper in, its programs are stronger, and about <number> in a hundred are encrypted: Scan one to see what it will do.` | cards/CardGame.gd:2446 | mine | both |
| R5.175 | `<…>What was forgotten comes back, changed: <…>.` | cards/CardGame.gd:2452 | mine | both |
| R5.176 | `A code fragment of <…>'s deck. It is open: <…> can be played now!` | cards/CardGame.gd:2466 | mine | both |
| R5.177 | `A code fragment of <…>'s deck (<number> of <number>).` | cards/CardGame.gd:2467 | mine | both |
| R5.178 | `A Merchant's Table` | cards/CardGame.gd:2502 | mine | both |
| R5.179 | `You have <number> gold.` | cards/CardGame.gd:2504 | mine | both |
| R5.180 | `Sold` | cards/CardGame.gd:2521,2546 | mine | both |
| R5.181 | `Buy` | cards/CardGame.gd:2535 | Codex's (2026-12-13) | both |
| R5.182 | `<…> - <…> (<number> gold)` | cards/CardGame.gd:2546 | mine | both |
| R5.183 | `Remove a card (<number> gold)` | cards/CardGame.gd:2553 | mine | both |
| R5.184 | `Choose a card to remove.` | cards/CardGame.gd:2566,2746 | mine | both |
| R5.185 | `Not enough gold.` | cards/CardGame.gd:2594 | mine | both |
| R5.186 | `Choose a card for the room to rewrite.` | cards/CardGame.gd:2752 | mine | both |
| R5.187 | `Every half-read card in your deck can be read now.` | cards/CardGame.gd:2760 | mine | both |
| R5.188 | `Trace <…><number> (now <number>).` | cards/CardGame.gd:2762 | mine | both |
| R5.189 | `<…> goes into your deck.` | cards/CardGame.gd:2767 | mine | both |
| R5.190 | `Choose how it grows.` | cards/CardGame.gd:2833 | mine | both |
| R5.191 | `There is nothing more it can take now.` | cards/CardGame.gd:2833 | mine | both |
| R5.192 | `Let it be` | cards/CardGame.gd:2839 | mine | both |
| R5.193 | `A word.` | cards/CardGame.gd:2858 | mine | both |
| R5.194 | `A new word: "<…>" (<…>)` | cards/CardGame.gd:2859 | mine | both |
| R5.195 | `Deepen "<…>": <…> becomes <…>` | cards/CardGame.gd:2864 | mine | both |
| R5.196 | `Deepen a word.` | cards/CardGame.gd:2866 | mine | both |
| R5.197 | `Spoken lighter: it costs <number>` | cards/CardGame.gd:2868 | mine | both |
| R5.198 | `A Chest` | cards/CardGame.gd:2908 | mine | both |
| R5.199 | `Empty.` | cards/CardGame.gd:2920 | mine | both |
| R5.200 | `A relic: <…>.` | cards/CardGame.gd:2923 | mine | both |
| R5.201 | `There is nothing to choose.` | cards/CardGame.gd:3020 | mine | both |
| R5.202 | `<…>'s Deck (<number>)` | cards/CardGame.gd:3047 | mine | both |
| R5.203 | `Your Deck (<number>)` | cards/CardGame.gd:3052 | mine | both |
| R5.204 | `The Run Is Won` | cards/CardGame.gd:3132 | mine | both |
| R5.205 | `Traced` | cards/CardGame.gd:3132 | mine | both |
| R5.206 | `Defeated` | cards/CardGame.gd:3132 | mine | both |
| R5.207 | `Hacked` | cards/CardGame.gd:3134 | mine | both |
| R5.208 | `Traced: the Hack Fails` | cards/CardGame.gd:3134 | mine | both |
| R5.209 | `The Hack Fails` | cards/CardGame.gd:3134 | mine | both |
| R5.210 | `The system noticed you: the trace reached <number>.` | cards/CardGame.gd:3137 | mine | both |
| R5.211 | `Floor <number> of <number>.` | cards/CardGame.gd:3138 | mine | both |
| R5.212 | `Layer <number> of <number>, floor <number> of <number>.` | cards/CardGame.gd:3140 | mine | both |
| R5.213 | `<…> Fights won: <number>. Cards in the deck: <number>. Trace: <number>.` | cards/CardGame.gd:3141 | mine | both |
| R5.214 | `A New Run` | cards/CardGame.gd:3147 | mine | both |

Yours:

### `cards/CardHack.gd`

| # | Now | Where | Who | Build |
|---|---|---|---|---|
| R5.215 | `One fight` | cards/CardHack.gd:56 | mine | both |
| R5.216 | `A short layer` | cards/CardHack.gd:56 | mine | both |
| R5.217 | `A layer` | cards/CardHack.gd:56 | mine | both |
| R5.218 | `The whole system` | cards/CardHack.gd:56 | mine | both |

Yours:

### `cards/CardOrb.gd`

| # | Now | Where | Who | Build |
|---|---|---|---|---|
| R5.219 | `Energy: what playing a card costs. It fills again at the start of each turn.` | cards/CardOrb.gd:21 | mine | both |

Yours:

### `cards/CardRelicDefinition.gd`

| # | Now | Where | Who | Build |
|---|---|---|---|---|
| R5.220 | `Hold <number> more Tether<…> at once.` | cards/CardRelicDefinition.gd:47 | mine | both |
| R5.221 | `In every fight, see what each enemy means to do after its next move.` | cards/CardRelicDefinition.gd:49 | mine | both |
| R5.222 | `When picked up` | cards/CardRelicDefinition.gd:52 | mine | both |
| R5.223 | `At the start of each fight` | cards/CardRelicDefinition.gd:52 | mine | both |
| R5.224 | `On the first turn of each fight` | cards/CardRelicDefinition.gd:52 | mine | both |
| R5.225 | `Whenever a fight is won` | cards/CardRelicDefinition.gd:53 | mine | both |
| R5.226 | `Whenever an enemy falls` | cards/CardRelicDefinition.gd:53 | mine | both |
| R5.227 | `gain <number> Block` | cards/CardRelicDefinition.gd:58 | mine | both |
| R5.228 | `draw <number> more card<…>` | cards/CardRelicDefinition.gd:60 | mine | both |
| R5.229 | `gain <number> energy` | cards/CardRelicDefinition.gd:62 | mine | both |
| R5.230 | `give every enemy <number> <…>` | cards/CardRelicDefinition.gd:64 | mine | both |
| R5.231 | `gain <number> <…>` | cards/CardRelicDefinition.gd:66 | mine | both |
| R5.232 | `mend <number> health` | cards/CardRelicDefinition.gd:68 | mine | both |
| R5.233 | `gain <number> most health` | cards/CardRelicDefinition.gd:70 | mine | both |
| R5.234 | `gain <number> gold` | cards/CardRelicDefinition.gd:72 | mine | both |
| R5.235 | `deal <number> damage to every enemy` | cards/CardRelicDefinition.gd:74 | mine | both |

Yours:

### `cards/CardRun.gd`

| # | Now | Where | Who | Build |
|---|---|---|---|---|
| R5.236 | `You` | cards/CardRun.gd:171,187 | Codex's (2026-12-14) | both |
| R5.237 | `Elite` | cards/CardRun.gd:389 | mine | both |
| R5.238 | `Shop` | cards/CardRun.gd:389 | mine | both |
| R5.239 | `Event` | cards/CardRun.gd:389 | Codex's (2026-12-13) | both |
| R5.240 | `Treasure` | cards/CardRun.gd:389 | mine | both |
| R5.241 | `Boss` | cards/CardRun.gd:389 | Codex's (2026-12-14) | both |
| R5.242 | `Patch` | cards/CardRun.gd:678 | mine | both |
| R5.243 | `Cover Tracks` | cards/CardRun.gd:678 | mine | both |
| R5.244 | `Listen: a word of the truth for the Message` | cards/CardRun.gd:908 | mine | both |
| R5.245 | `Under the noise of the place, something true is being said.` | cards/CardRun.gd:909 | mine | both |

Yours:

### `cards/CardStage.gd`

| # | Now | Where | Who | Build |
|---|---|---|---|---|
| R5.246 | `Log` | cards/CardStage.gd:331 | mine | both |
| R5.247 | `What happened, line by line.` | cards/CardStage.gd:336 | mine | both |
| R5.248 | `The draw pile: shuffled in from the discard pile when it runs out. Press to see what is in it.` | cards/CardStage.gd:422 | mine | both |
| R5.249 | `Discard` | cards/CardStage.gd:426 | mine | both |
| R5.250 | `The discard pile: what was played and what was left in the hand. Press to see it.` | cards/CardStage.gd:426 | mine | both |
| R5.251 | `Exhausted` | cards/CardStage.gd:430 | mine | both |
| R5.252 | `Gone for the rest of the fight. Press to see them.` | cards/CardStage.gd:430 | mine | both |
| R5.253 | `End your turn: the hand goes to the discard pile and the enemies act (Space, Triangle).` | cards/CardStage.gd:458 | mine | both |
| R5.254 | `The truth, spoken whole` | cards/CardStage.gd:537 | mine | both |
| R5.255 | `Not Ready` | cards/CardStage.gd:788,803 | mine | both |
| R5.256 | `<…> is down` | cards/CardStage.gd:788,799 | mine | both |
| R5.257 | `Take back <…>'s Ready, to play on.` | cards/CardStage.gd:790 | mine | both |
| R5.258 | `<…> is done this turn; once both are Ready the enemies act. Playing a card takes it back.` | cards/CardStage.gd:790 | mine | both |
| R5.259 | `<…>'s hand` | cards/CardStage.gd:799 | mine | both |
| R5.260 | `Show <…>'s hand, to play it (Tab).` | cards/CardStage.gd:801 | mine | both |
| R5.261 | `Take back <…>'s Ready, to play on (Space, Triangle).` | cards/CardStage.gd:804 | mine | both |
| R5.262 | `<…> is done this turn; once both are Ready the enemies act (Space, Triangle). Playing a card takes it back.` | cards/CardStage.gd:805 | mine | both |
| R5.263 | `Not ready` | cards/CardStage.gd:867 | mine | both |
| R5.264 | `Down!` | cards/CardStage.gd:880 | mine | both |
| R5.265 | `<…> snaps` | cards/CardStage.gd:912 | mine | both |
| R5.266 | `<…> is cut` | cards/CardStage.gd:912 | mine | both |
| R5.267 | `<…> goes loose` | cards/CardStage.gd:912 | mine | both |
| R5.268 | `Not yours to let go.` | cards/CardStage.gd:937 | mine | both |
| R5.269 | `Not now.` | cards/CardStage.gd:937 | mine | both |
| R5.270 | `Code read: <…>` | cards/CardStage.gd:956 | mine | both |
| R5.271 | `You read the rest of <…>.` | cards/CardStage.gd:957 | mine | both |
| R5.272 | `Shuffled` | cards/CardStage.gd:977 | mine | both |
| R5.273 | `Your Turn` | cards/CardStage.gd:1006 | mine | both |
| R5.274 | `Enemy Turn` | cards/CardStage.gd:1014 | mine | both |
| R5.275 | `> exec <…><…>` | cards/CardStage.gd:1113 | mine | both |
| R5.276 | `Blocked` | cards/CardStage.gd:1238 | Codex's (2026-12-14) | both |
| R5.277 | `Zz` | cards/CardStage.gd:1517 | mine | both |
| R5.278 | `Awake!` | cards/CardStage.gd:1520 | mine | both |
| R5.279 | `Curls up!` | cards/CardStage.gd:1530 | mine | both |
| R5.280 | `Uncurls` | cards/CardStage.gd:1534 | mine | both |
| R5.281 | `Chokes!` | cards/CardStage.gd:1537 | mine | both |
| R5.282 | `Defeated` | cards/CardStage.gd:1761 | mine | both |
| R5.283 | `Cost <number>   →   <…>   ·   <number> damage` | cards/CardStage.gd:1974 | Codex's (2026-12-13) | both |
| R5.284 | `Target` | cards/CardStage.gd:1974 | Codex's (2026-12-13) | both |
| R5.285 | `Choose an enemy for it (or press it again to put it back).` | cards/CardStage.gd:1976 | mine | both |
| R5.286 | `Press it again to play it.` | cards/CardStage.gd:1978 | mine | both |
| R5.287 | `The Draw Pile (<number>)` | cards/CardStage.gd:2424 | mine | both |
| R5.288 | `The Discard Pile (<number>)` | cards/CardStage.gd:2427 | mine | both |
| R5.289 | `Exhausted (<number>)` | cards/CardStage.gd:2430 | mine | both |
| R5.290 | `You cannot tell what it will do.` | cards/CardStage.gd:2532 | mine | both |
| R5.291 | `Asleep: it does nothing this turn.` | cards/CardStage.gd:2534 | mine | both |
| R5.292 | `for its worst hurt ally` | cards/CardStage.gd:2539 | mine | both |
| R5.293 | `for its whole side` | cards/CardStage.gd:2539 | mine | both |
| R5.294 | `attack for <number><…>` | cards/CardStage.gd:2541 | mine | both |
| R5.295 | `<number> times` | cards/CardStage.gd:2541 | mine | both |
| R5.296 | `curl up behind Block` | cards/CardStage.gd:2543 | mine | both |
| R5.297 | `gain Block` | cards/CardStage.gd:2543 | mine | both |
| R5.298 | `give you <…>` | cards/CardStage.gd:2548 | mine | both |
| R5.299 | `grow stronger (<…>)` | cards/CardStage.gd:2551 | mine | both |
| R5.300 | `give <…><…>` | cards/CardStage.gd:2551 | mine | both |
| R5.301 | `put <…> in your deck` | cards/CardStage.gd:2555 | mine | both |
| R5.302 | `take <number> of your cards` | cards/CardStage.gd:2557 | mine | both |
| R5.303 | `call for help` | cards/CardStage.gd:2559 | mine | both |
| R5.304 | `tie its <…> to you (hit it to break it)` | cards/CardStage.gd:2563 | mine | both |
| R5.305 | `cut <number> of your Tethers` | cards/CardStage.gd:2565 | mine | both |
| R5.306 | `Nothing known.` | cards/CardStage.gd:2569 | mine | both |
| R5.307 | `It lands in <number> turn<…>.` | cards/CardStage.gd:2576 | mine | both |
| R5.308 | `↵Then, unless the fight changes its mind: <…>` | cards/CardStage.gd:2579 | mine | both |

Yours:

### `cards/CardView.gd`

| # | Now | Where | Who | Build |
|---|---|---|---|---|
| R5.309 | `An unknown card.` | cards/CardView.gd:237 | mine | both |
| R5.310 | `Starter` | cards/CardView.gd:247 | mine | both |
| R5.311 | `Common` | cards/CardView.gd:247 | mine | both |
| R5.312 | `Uncommon` | cards/CardView.gd:247 | mine | both |
| R5.313 | `Rare` | cards/CardView.gd:247 | mine | both |
| R5.314 | `Exhaust: gone for the rest of the fight once played.` | cards/CardView.gd:302 | mine | both |
| R5.315 | `Status: an enemy put it in your deck. It is gone once the fight is.` | cards/CardView.gd:304 | mine | both |
| R5.316 | `Ethereal: still in your hand as your turn ends, it is exhausted.` | cards/CardView.gd:306 | mine | both |
| R5.317 | `Power: stays in effect for the whole fight once played.` | cards/CardView.gd:308 | mine | both |
| R5.318 | `Tether: stays on the table holding what it was played on. At the end of each of your turns it does its thing and frays by 1; at 0 it snaps and does its snap. Press it to let go early. The same card played onto the same again renews it. You hold <number> at once.` | cards/CardView.gd:310 | mine | both |
| R5.319 | `An enemy's Tether: at the end of each of its holder's turns it does its thing to you, and frays. Hurt its holder to break it.` | cards/CardView.gd:312 | mine | both |
| R5.320 | `Drain: the one drained loses that much health, Block or not, and the drainer mends as much.` | cards/CardView.gd:315 | mine | both |
| R5.321 | `The Message: in every deck, never taken out or rewritten. Events add its words; how it grows is yours to choose. At the system's last boss it says every word twice.` | cards/CardView.gd:317 | mine | both |
| R5.322 | `Hits every enemy.` | cards/CardView.gd:319 | mine | both |

Yours:

## R6. Rests, chapters, saves, quests and the clock

`campaign/`.

### `campaign/CalendarDefinition.gd`

| # | Now | Where | Who | Build |
|---|---|---|---|---|
| R6.1 | `Seventh Month` | campaign/CalendarDefinition.gd:10 | mine | both |
| R6.2 | `Eighth Month` | campaign/CalendarDefinition.gd:10 | mine | both |
| R6.3 | `Ninth Month` | campaign/CalendarDefinition.gd:10 | mine | both |
| R6.4 | `Tenth Month` | campaign/CalendarDefinition.gd:10 | mine | both |
| R6.5 | `Eleventh Month` | campaign/CalendarDefinition.gd:10 | mine | both |
| R6.6 | `Twelfth Month` | campaign/CalendarDefinition.gd:10 | mine | both |
| R6.7 | `<…>, <number> of <…>, year <number>` | campaign/CalendarDefinition.gd:40 | mine | both |

Yours:

### `campaign/Campaign.gd`

| # | Now | Where | Who | Build |
|---|---|---|---|---|
| R6.8 | `The party reaches level <number>.` | campaign/Campaign.gd:102 | mine | both |
| R6.9 | `Chapter <…> begins.` | campaign/Campaign.gd:149 | mine | both |
| R6.10 | `There is no such spell` | campaign/Campaign.gd:228 | mine | both |
| R6.11 | `<…> learns spells by growing into them, not from books` | campaign/Campaign.gd:230 | mine | both |
| R6.12 | `<…> is not a spell <…> can learn` | campaign/Campaign.gd:232 | mine | both |
| R6.13 | `<…> already knows <…>` | campaign/Campaign.gd:234 | mine | both |
| R6.14 | `Nothing in the party's bags teaches <…>` | campaign/Campaign.gd:271 | mine | both |
| R6.15 | `<…> (the <…>'s)` | campaign/Campaign.gd:696 | mine | both |
| R6.16 | `the <number> spells of the <…>'s path` | campaign/Campaign.gd:698 | mine | both |
| R6.17 | `<…> takes the path of the <…>.` | campaign/Campaign.gd:918 | mine | both |
| R6.18 | `<…> turns to the path of the <…>.` | campaign/Campaign.gd:939 | mine | both |
| R6.19 | `<…> joins the party.` | campaign/Campaign.gd:1083 | can't tell (there by 2026-09-27) | both |
| R6.20 | `<…> leaves the party.` | campaign/Campaign.gd:1098 | can't tell (there by 2026-09-27) | both |
| R6.21 | `You have not fought since I was put here. I have been here some time.` | campaign/Campaign.gd:1965 | mine | both |
| R6.22 | `<number> of them walked away from you. I would not have allowed it. I would also not have moved.` | campaign/Campaign.gd:1969 | mine | both |
| R6.23 | `<number> down. Untidy, but thorough. I approve of thorough.` | campaign/Campaign.gd:1971 | mine | both |
| R6.24 | `Nobody fell. Either you are merciful, or you are slow. I suspect slow.` | campaign/Campaign.gd:1973 | mine | both |
| R6.25 | `Adequate. I have seen better. I have also seen pigeons.` | campaign/Campaign.gd:1974 | mine | both |
| R6.26 | `Oh. Hello. Nobody talks to lamp posts.` | campaign/Campaign.gd:1989 | mine | both |
| R6.27 | `You again. I remember you. The tall one, and the others.` | campaign/Campaign.gd:1991 | mine | both |
| R6.28 | `That is <number> times now. I keep count. Nobody else does.` | campaign/Campaign.gd:1992 | mine | both |
| R6.29 | `Rested: paths can be changed from the character sheet until the next fight.` | campaign/Campaign.gd:2614 | mine | both |
| R6.30 | `<…> casts Resuscitate: <…> is back up and rested, with <number> health - and <number>% weaker until a long rest.` | campaign/Campaign.gd:2691 | mine | both |
| R6.31 | `<…> meditates, and has back what they spent.` | campaign/Campaign.gd:2786 | mine | both |
| R6.32 | `<…> receives <…>.` | campaign/Campaign.gd:2996 | mine | both |
| R6.33 | `That is nothing to carry things in` | campaign/Campaign.gd:3403 | mine | both |
| R6.34 | `<…> is not in the stash` | campaign/Campaign.gd:3405 | mine | both |
| R6.35 | `<…> is not for <…>` | campaign/Campaign.gd:3407 | mine | both |
| R6.36 | `<…> will not hold everything in <…>'s <…>` | campaign/Campaign.gd:3414 | mine | both |
| R6.37 | `Everybody keeps a backpack - change it for another instead` | campaign/Campaign.gd:3430 | mine | both |
| R6.38 | `<…> wears no <…>` | campaign/Campaign.gd:3433 | mine | both |
| R6.39 | `There is no room elsewhere for what is in <…>'s <…>` | campaign/Campaign.gd:3451 | mine | both |
| R6.40 | `Neither of them wears a <…>` | campaign/Campaign.gd:3465 | mine | both |
| R6.41 | `Everybody keeps a backpack` | campaign/Campaign.gd:3467 | mine | both |
| R6.42 | `The party receives <…>.` | campaign/Campaign.gd:3505 | mine | both |
| R6.43 | `The party receives <number> gold.` | campaign/Campaign.gd:3590 | mine | both |
| R6.44 | `Not sold here` | campaign/Campaign.gd:3636 | mine | both |
| R6.45 | `Not for sale` | campaign/Campaign.gd:3639 | mine | both |
| R6.46 | `Not enough gold` | campaign/Campaign.gd:3641 | mine | both |
| R6.47 | `Nobody has room for it` | campaign/Campaign.gd:3643 | mine | both |
| R6.48 | `<…> buys <…>.` | campaign/Campaign.gd:3659 | mine | both |
| R6.49 | `The party buys <…>.` | campaign/Campaign.gd:3663 | mine | both |
| R6.50 | `<…> makes <…>.` | campaign/Campaign.gd:3868 | mine | both |
| R6.51 | `The party pays <number> gold.` | campaign/Campaign.gd:3962 | mine | both |
| R6.52 | `A clue: <…>` | campaign/Campaign.gd:4001 | mine | both |
| R6.53 | `Who they answer to: <…>` | campaign/Campaign.gd:4005 | mine | both |
| R6.54 | `Where they stashed their pay: <number> gold` | campaign/Campaign.gd:4009 | mine | both |
| R6.55 | `Enough about their kind to use against the next of them` | campaign/Campaign.gd:4012 | mine | both |
| R6.56 | `The codex: <…><…>.` | campaign/Campaign.gd:4230 | mine | both |
| R6.57 | `written up` | campaign/Campaign.gd:4230 | mine | both |

Yours:

### `campaign/QuestLog.gd`

| # | Now | Where | Who | Build |
|---|---|---|---|---|
| R6.58 | `!late` | campaign/QuestLog.gd:42 | mine | both |
| R6.59 | `!let_go` | campaign/QuestLog.gd:43 | mine | both |
| R6.60 | `!chapter` | campaign/QuestLog.gd:44 | mine | both |
| R6.61 | `!ended` | campaign/QuestLog.gd:45 | mine | both |
| R6.62 | `!forgotten` | campaign/QuestLog.gd:46 | mine | both |
| R6.63 | `!became` | campaign/QuestLog.gd:47 | mine | both |
| R6.64 | `!paid` | campaign/QuestLog.gd:48 | mine | both |
| R6.65 | `By <number>:<number>, <number> of <…> - <…> left` | campaign/QuestLog.gd:624 | mine | both |
| R6.66 | `<number> hour<…>` | campaign/QuestLog.gd:635 | mine | both |
| R6.67 | `<number> minute<…>` | campaign/QuestLog.gd:637 | mine | both |

Yours:

### `campaign/SaveGame.gd`

| # | Now | Where | Who | Build |
|---|---|---|---|---|
| R6.68 | `The game can only be saved on a map, not in a fight.` | campaign/SaveGame.gd:32 | mine | both |
| R6.69 | `The game cannot be saved while sneaking.` | campaign/SaveGame.gd:34 | mine | both |
| R6.70 | `Finish what is going on first.` | campaign/SaveGame.gd:36 | mine | both |
| R6.71 | `Wait until the scene has changed.` | campaign/SaveGame.gd:38 | mine | both |
| R6.72 | `Autosave <…>` | campaign/SaveGame.gd:157 | mine | both |
| R6.73 | `Slot <…>` | campaign/SaveGame.gd:157 | mine | both |
| R6.74 | `<…> - empty` | campaign/SaveGame.gd:160 | mine | both |
| R6.75 | `Before` | campaign/SaveGame.gd:165 | Codex's (2026-12-13) | both |

Yours:

## R7. Hacking boards and quick times

`hacking/`, `quicktime/`.

### `hacking/HackDefinition.gd`

| # | Now | Where | Who | Build |
|---|---|---|---|---|
| R7.1 | `Rewrite the Rule` | hacking/HackDefinition.gd:123 | mine | both |
| R7.2 | `Node Infiltration` | hacking/HackDefinition.gd:123 | mine | both |
| R7.3 | `Tuning the Resonance` | hacking/HackDefinition.gd:123 | mine | both |

Yours:

### `hacking/HackLine.gd`

| # | Now | Where | Who | Build |
|---|---|---|---|---|
| R7.4 | `at most <…>` | hacking/HackLine.gd:74 | mine | both |
| R7.5 | `at least <…>` | hacking/HackLine.gd:76 | mine | both |

Yours:

### `hacking/Hacking.gd`

| # | Now | Where | Who | Build |
|---|---|---|---|---|
| R7.6 | `It is locked out for good.` | hacking/Hacking.gd:131 | mine | both |
| R7.7 | `Nobody here knows how to hack this.` | hacking/Hacking.gd:137 | mine | both |
| R7.8 | `The last fragment of <…>'s code: the gate's deck can be played now.` | hacking/Hacking.gd:238 | mine | both |
| R7.9 | `A fragment of <…>'s code (<number> of <number>).` | hacking/Hacking.gd:240 | mine | both |
| R7.10 | `Access granted.` | hacking/Hacking.gd:350 | mine | both |
| R7.11 | `It answers to him now.` | hacking/Hacking.gd:350 | mine | both |
| R7.12 | `Out of tries.` | hacking/Hacking.gd:364 | mine | both |
| R7.13 | `<…>  Again - <…>.` | hacking/Hacking.gd:369 | mine | both |
| R7.14 | `<number> health of <…>'s` | hacking/Hacking.gd:400 | mine | both |
| R7.15 | `the guards <number>% more on edge` | hacking/Hacking.gd:402 | mine | both |
| R7.16 | `Nothing new to show - make a move first.` | hacking/Hacking.gd:413,514,701 | mine | both |
| R7.17 | `There is no way through from here any more - this try is lost.` | hacking/Hacking.gd:422 | mine | both |
| R7.18 | `A gate opens a crack - look.` | hacking/Hacking.gd:430 | mine | both |
| R7.19 | `There is nothing more to show.` | hacking/Hacking.gd:430 | mine | both |
| R7.20 | `A gate opens - it is simpler now.` | hacking/Hacking.gd:442 | mine | both |
| R7.21 | `He walks away from it - it knows he was there.` | hacking/Hacking.gd:456 | mine | both |
| R7.22 | `<…> hacks <…>.` | hacking/Hacking.gd:479 | mine | both |
| R7.23 | `Out of time.` | hacking/Hacking.gd:527 | mine | both |
| R7.24 | `Consolas` | hacking/Hacking.gd:573 | mine | both |
| R7.25 | `Courier New` | hacking/Hacking.gd:573 | mine | both |
| R7.26 | `Walk away` | hacking/Hacking.gd:680 | mine | both |
| R7.27 | `<…>   Intellect <number>   Tries <…>` | hacking/Hacking.gd:689 | mine | both |
| R7.28 | `A retry costs <…>` | hacking/Hacking.gd:691 | mine | both |
| R7.29 | `<number> seconds a try` | hacking/Hacking.gd:693 | mine | both |
| R7.30 | `Hint - <…>` | hacking/Hacking.gd:697 | mine | both |
| R7.31 | `Simplify - <…>` | hacking/Hacking.gd:703 | mine | both |
| R7.32 | `Counts as failing, now a try has failed.` | hacking/Hacking.gd:706 | mine | both |
| R7.33 | `Nothing lost yet.` | hacking/Hacking.gd:706 | mine | both |
| R7.34 | `Gates` | hacking/Hacking.gd:754 | Codex's (2026-12-13) | both |

Yours:

### `hacking/infiltrate_board.gd`

| # | Now | Where | Who | Build |
|---|---|---|---|---|
| R7.35 | `A sentinel caught him.` | hacking/infiltrate_board.gd:210 | mine | both |
| R7.36 | `Out of moves - the trace found him.` | hacking/infiltrate_board.gd:220 | mine | both |
| R7.37 | `Moves <number> / <number>      <…>` | hacking/infiltrate_board.gd:286 | mine | both |
| R7.38 | `Reach the core on the right.` | hacking/infiltrate_board.gd:286 | mine | both |

Yours:

### `hacking/resonance_board.gd`

| # | Now | Where | Who | Build |
|---|---|---|---|---|
| R7.39 | `Amplitude` | hacking/resonance_board.gd:16 | mine | both |
| R7.40 | `Frequency` | hacking/resonance_board.gd:16 | mine | both |
| R7.41 | `Lock the resonance` | hacking/resonance_board.gd:78 | mine | both |
| R7.42 | `The <…> was off - it shook loose.` | hacking/resonance_board.gd:117 | mine | both |
| R7.43 | `mark at <number>` | hacking/resonance_board.gd:146 | mine | both |

Yours:

### `hacking/rewrite_board.gd`

| # | Now | Where | Who | Build |
|---|---|---|---|---|
| R7.44 | `<…> is not <…>.` | hacking/rewrite_board.gd:169 | mine | both |
| R7.45 | `The sum moved from <number> to <number> - it noticed.` | hacking/rewrite_board.gd:172 | mine | both |
| R7.46 | `There is no way through from here - start over.` | hacking/rewrite_board.gd:228 | mine | both |
| R7.47 | `next: <…> it` | hacking/rewrite_board.gd:232 | mine | both |
| R7.48 | `hint: <…>` | hacking/rewrite_board.gd:244 | mine | both |
| R7.49 | `Start over` | hacking/rewrite_board.gd:387 | mine | both |
| R7.50 | `Commit the change` | hacking/rewrite_board.gd:390 | mine | both |
| R7.51 | `Write it` | hacking/rewrite_board.gd:390 | mine | both |
| R7.52 | `must be <…>` | hacking/rewrite_board.gd:406 | mine | both |
| R7.53 | `each + moves <…>` | hacking/rewrite_board.gd:411 | mine | both |
| R7.54 | `locked until <…> moves` | hacking/rewrite_board.gd:415 | mine | both |
| R7.55 | `Edits <…> <number> / <number>` | hacking/rewrite_board.gd:419 | mine | both |
| R7.56 | `Sum <number>, must stay <number>` | hacking/rewrite_board.gd:421 | mine | both |
| R7.57 | `every step costs - Start Over gives them back` | hacking/rewrite_board.gd:423 | mine | both |

Yours:

### `quicktime/QuickTime.gd`

| # | Now | Where | Who | Build |
|---|---|---|---|---|
| R7.58 | `Done!` | quicktime/QuickTime.gd:292 | mine | both |
| R7.59 | `Too late!` | quicktime/QuickTime.gd:292 | mine | both |
| R7.60 | `Missed!` | quicktime/QuickTime.gd:292 | mine | both |
| R7.61 | `Keep pressing!` | quicktime/QuickTime.gd:617 | mine | both |
| R7.62 | `Now!` | quicktime/QuickTime.gd:619 | mine | both |
| R7.63 | `Quick!` | quicktime/QuickTime.gd:620 | mine | both |
| R7.64 | `Tap <…> × <number> · release between presses` | quicktime/QuickTime.gd:628 | Codex's (2026-12-13) | both |
| R7.65 | `Press <…> as the marker crosses ◆` | quicktime/QuickTime.gd:630 | Codex's (2026-12-13) | both |
| R7.66 | `Press it` | quicktime/QuickTime.gd:631 | mine | both |

Yours:

## R8. Playing together

`multiplayer/`.

### `multiplayer/Net.gd`

| # | Now | Where | Who | Build |
|---|---|---|---|---|
| R8.1 | `Could not host on port <number>: <…>.` | multiplayer/Net.gd:306 | mine | both |
| R8.2 | `Type the address of the machine hosting the game.` | multiplayer/Net.gd:428 | mine | both |
| R8.3 | `Could not join <…>: <…>.` | multiplayer/Net.gd:433 | mine | both |
| R8.4 | `You have left the game.` | multiplayer/Net.gd:460 | mine | both |
| R8.5 | `The host sent you out of the game.` | multiplayer/Net.gd:470 | mine | both |
| R8.6 | `The other player was sent out of the game. Their characters are yours.` | multiplayer/Net.gd:575 | mine | both |
| R8.7 | `The other player has left. Their characters are yours.` | multiplayer/Net.gd:576 | mine | both |
| R8.8 | `Could not reach <…>.` | multiplayer/Net.gd:607 | mine | both |
| R8.9 | `The host has left the game.` | multiplayer/Net.gd:613,616 | mine | both |
| R8.10 | `<…> has joined over the network.` | multiplayer/Net.gd:648 | mine | both |
| R8.11 | `<…> has joined over the network, and is choosing whom to play.` | multiplayer/Net.gd:649 | mine | both |
| R8.12 | `That game is another version of Messengers of Truth.` | multiplayer/Net.gd:660 | mine | both |
| R8.13 | `That game could not tell what you play with.` | multiplayer/Net.gd:663 | mine | both |
| R8.14 | `That game is full.` | multiplayer/Net.gd:665 | mine | both |
| R8.15 | `<…> plays <…>.` | multiplayer/Net.gd:812 | mine | both |
| R8.16 | `<…> watches for now.` | multiplayer/Net.gd:813 | mine | both |
| R8.17 | `You ask <…> - <…> to <…>.` | multiplayer/Net.gd:855 | mine | both |
| R8.18 | `<…> agrees - <…> to <…><…>.` | multiplayer/Net.gd:914 | mine | both |
| R8.19 | `<…> would rather not - <…> stays with <…>.` | multiplayer/Net.gd:917 | mine | both |
| R8.20 | `<…> is <…>'s now` | multiplayer/Net.gd:1014 | mine | both |
| R8.21 | `The host decides where everybody goes.` | multiplayer/Net.gd:1063 | mine | both |
| R8.22 | `The host is finishing a fight. You come in once it is done.` | multiplayer/Net.gd:1116 | mine | both |
| R8.23 | `The host is in a fight. You come in once it is over.` | multiplayer/Net.gd:1118 | mine | both |
| R8.24 | `The host is in a fight - you come into it.` | multiplayer/Net.gd:1178 | mine | both |
| R8.25 | `<…> agrees to end <…>.` | multiplayer/Net.gd:1586 | mine | both |
| R8.26 | `<…> keeps <…> up.` | multiplayer/Net.gd:1586 | mine | both |
| R8.27 | `They have none of it left to sell.` | multiplayer/Net.gd:2120 | mine | both |
| R8.28 | `Caught up with the fight.` | multiplayer/Net.gd:2289,2290 | mine | both |
| R8.29 | `Catching up with the fight - turn <number> of <number>...` | multiplayer/Net.gd:2293 | mine | both |
| R8.30 | `<…> has chosen.` | multiplayer/Net.gd:2406,2408 | mine | both |
| R8.31 | `<…> chose "<…>"` | multiplayer/Net.gd:2418 | mine | both |
| R8.32 | `<…> - choose again, the same answer.` | multiplayer/Net.gd:2419 | mine | both |
| R8.33 | `<…> got there first.` | multiplayer/Net.gd:2799 | mine | both |
| R8.34 | `No answer from <…>.` | multiplayer/Net.gd:3699 | mine | both |
| R8.35 | `A game` | multiplayer/Net.gd:3739 | mine | both |

Yours:

### `multiplayer/Pings.gd`

| # | Now | Where | Who | Build |
|---|---|---|---|---|
| R8.36 | `<…> pings <…>.` | multiplayer/Pings.gd:109 | mine | both |

Yours:

## R9. Keys and pads

`control/`.

### `control/CController.gd`

| # | Now | Where | Who | Build |
|---|---|---|---|---|
| R9.1 | `Cost` | control/CController.gd:990,3535 | can't tell (there by 2026-09-27) | both |
| R9.2 | `Blocks` | control/CController.gd:1625,1691 | can't tell (there by 2026-09-27) | both |
| R9.3 | `walks back` | control/CController.gd:1932 | can't tell (there by 2026-09-27) | both |
| R9.4 | `takes that back` | control/CController.gd:1932 | mine | both |
| R9.5 | `No clear line to` | control/CController.gd:3242 | can't tell (there by 2026-09-27) | both |
| R9.6 | `Nothing is being aimed` | control/CController.gd:3247,3380 | can't tell (there by 2026-09-27) | both |
| R9.7 | `<…> goes in a straight line, up to <number> tiles` | control/CController.gd:3252 | mine | both |
| R9.8 | `<…> would not eat that` | control/CController.gd:3258 | mine | both |
| R9.9 | `That` | control/CController.gd:3258 | can't tell (there by 2026-09-27) | both |
| R9.10 | `<…> needs somebody else there, of the same size` | control/CController.gd:3264 | mine | both |
| R9.11 | `<…> needs open ground in reach for its light` | control/CController.gd:3266 | mine | both |
| R9.12 | `Too far to throw them` | control/CController.gd:3268 | mine | both |
| R9.13 | `<…> needs an empty tile in reach to stand on` | control/CController.gd:3270 | mine | both |
| R9.14 | `<…> needs an empty tile to land on` | control/CController.gd:3271 | can't tell (there by 2026-09-27) | both |
| R9.15 | `<…> is only for allies` | control/CController.gd:3283,3294,3335 | can't tell (there by 2026-09-27) | both |
| R9.16 | `<…> is not somebody to make an image of` | control/CController.gd:3285 | mine | both |
| R9.17 | `Nobody fallen there` | control/CController.gd:3290 | mine | both |
| R9.18 | `<…> is still standing` | control/CController.gd:3292 | mine | both |
| R9.19 | `<…> can only be used on <…>` | control/CController.gd:3332 | can't tell (there by 2026-09-27) | both |
| R9.20 | `<…> is only for enemies` | control/CController.gd:3337 | can't tell (there by 2026-09-27) | both |
| R9.21 | `<…> has nothing on them to steal` | control/CController.gd:3339 | mine | both |
| R9.22 | `<…> has fallen` | control/CController.gd:3382 | can't tell (there by 2026-09-27) | both |
| R9.23 | `They` | control/CController.gd:3382 | can't tell (there by 2026-09-27) | both |
| R9.24 | `Enter ·` | control/CController.gd:4381,4382 | Codex's (2026-12-13) | both |
| R9.25 | `<…> can step away: pick a marked tile, or press <…> to stay.` | control/CController.gd:4929 | mine | both |
| R9.26 | `Escape` | control/CController.gd:4930 | can't tell (there by 2026-09-27) | both |

Yours:

### `control/Pad.gd`

| # | Now | Where | Who | Build |
|---|---|---|---|---|
| R9.27 | `View` | control/Pad.gd:96 | Codex's (2026-12-13) | both |
| R9.28 | `Guide` | control/Pad.gd:96 | Codex's (2026-12-13) | both |
| R9.29 | `Menu` | control/Pad.gd:96 | Codex's (2026-12-13) | both |
| R9.30 | `Share` | control/Pad.gd:96 | Codex's (2026-12-13) | both |
| R9.31 | `Touchpad` | control/Pad.gd:96,103,110 | mine | both |
| R9.32 | `Cross` | control/Pad.gd:102 | mine | both |
| R9.33 | `Circle` | control/Pad.gd:102 | mine | both |
| R9.34 | `Square` | control/Pad.gd:102 | mine | both |
| R9.35 | `Triangle` | control/Pad.gd:102 | mine | both |
| R9.36 | `Create` | control/Pad.gd:103 | Codex's (2026-12-14) | both |
| R9.37 | `Mic` | control/Pad.gd:103 | mine | both |
| R9.38 | `Capture` | control/Pad.gd:110 | mine | both |
| R9.39 | `Down` | control/Pad.gd:117 | mine | both |
| R9.40 | `Esc` | control/Pad.gd:121 | Codex's (2026-12-13) | both |
| R9.41 | `D-pad` | control/Pad.gd:244 | mine | both |
| R9.42 | `Button <number>` | control/Pad.gd:245 | mine | both |
| R9.43 | `Left stick` | control/Pad.gd:253 | mine | both |
| R9.44 | `Right stick` | control/Pad.gd:255 | mine | both |

Yours:

### `control/TetherThreads.gd`

| # | Now | Where | Who | Build |
|---|---|---|---|---|
| R9.45 | `Sparks` | control/TetherThreads.gd:172 | mine | both |

Yours:

## R10. The interface: what no document lists

`ui/`: half of it came on 2026-12-13, with Codex's work; the rest is older words the list of 2026-12-05 missed, or words changed since.

### `ui/boss_bars.gd`

| # | Now | Where | Who | Build |
|---|---|---|---|---|
| R10.1 | `Word` | ui/boss_bars.gd:175 | Codex's (2026-12-14) | both |

Yours:

### `ui/calendar_panel.gd`

| # | Now | Where | Who | Build |
|---|---|---|---|---|
| R10.2 | `Go forward <number> day(s) · <…> today` | ui/calendar_panel.gd:323 | Codex's (2026-12-13) | both |

Yours:

### `ui/character_sheet.gd`

| # | Now | Where | Who | Build |
|---|---|---|---|---|
| R10.3 | `Sheet` | ui/character_sheet.gd:61 | can't tell (there by 2026-09-27) | both |
| R10.4 | `Levels` | ui/character_sheet.gd:61 | mine | both |
| R10.5 | `<number> / <number> HP` | ui/character_sheet.gd:607 | can't tell (there by 2026-09-27) | both |
| R10.6 | `Read codex` | ui/character_sheet.gd:932 | Codex's (2026-12-13) | both |
| R10.7 | `Health <number> / <number>↵<number> usually: <number> of it devoured by the hunger. It only comes back when it is taken back.` | ui/character_sheet.gd:1115 | mine | both |
| R10.8 | `↵Base <number>   ·   Current effects <number>` | ui/character_sheet.gd:1147 | Codex's (2026-12-13) | both |
| R10.9 | `↵Every hit on them is multiplied by <number> / (<number> + Defense): this is <number>% Damage Mitigation, before resistances.` | ui/character_sheet.gd:1166 | mine | both |
| R10.10 | `<…>: +<number>% Output Efficiency against them` | ui/character_sheet.gd:1390 | mine | both |
| R10.11 | `Source ·` | ui/character_sheet.gd:1446 | Codex's (2026-12-13) | both |
| R10.12 | `Conditional` | ui/character_sheet.gd:1622 | can't tell (there by 2026-09-27) | both |
| R10.13 | `Support` | ui/character_sheet.gd:2037 | mine | both |
| R10.14 | `Declared` | ui/character_sheet.gd:2096 | mine | both |
| R10.15 | `Cone` | ui/character_sheet.gd:2114 | mine | both |
| R10.16 | `mends <number>% of <…> health` | ui/character_sheet.gd:2128 | mine | both |
| R10.17 | `+ <number>% of <…> health` | ui/character_sheet.gd:2130 | mine | both |
| R10.18 | `x<…> <…> a step` | ui/character_sheet.gd:2143 | mine | both |
| R10.19 | `mends <number>% of health` | ui/character_sheet.gd:2812 | mine | both |
| R10.20 | `Spent` | ui/character_sheet.gd:3102 | Codex's (2026-12-13) | both |
| R10.21 | `Requires a bright target` | ui/character_sheet.gd:3104 | Codex's (2026-12-13) | both |
| R10.22 | `Requires bright ground` | ui/character_sheet.gd:3107 | Codex's (2026-12-13) | both |
| R10.23 | `Keep on the overview` | ui/character_sheet.gd:3147 | Codex's (2026-12-13) | both |

Yours:

### `ui/clock_face.gd`

| # | Now | Where | Who | Build |
|---|---|---|---|---|
| R10.24 | `Weather` | ui/clock_face.gd:40 | Codex's (2026-12-13) | both |

Yours:

### `ui/codex_page.gd`

| # | Now | Where | Who | Build |
|---|---|---|---|---|
| R10.25 | `At <number>% health: <…>.` | ui/codex_page.gd:106 | mine | both |

Yours:

### `ui/combat_ui.gd`

| # | Now | Where | Who | Build |
|---|---|---|---|---|
| R10.26 | `Hotkey` | ui/combat_ui.gd:503 | can't tell (there by 2026-09-27) | both |
| R10.27 | `↵Deeper red: more of them↵Orange edge: stepping out of here sets off an enemy's reaction` | ui/combat_ui.gd:641 | mine | both |
| R10.28 | `Cast the next spell through a deeper gate: +<number>% Output Efficiency for each gate deeper.↵<number> free until a short rest.` | ui/combat_ui.gd:1301 | mine | both |
| R10.29 | `Information` | ui/combat_ui.gd:1534 | can't tell (there by 2026-09-27) | both |
| R10.30 | `◆ Round <number>   ·   <…>   ·   <…>   #<number>` | ui/combat_ui.gd:2190 | Codex's (2026-12-13) | both |
| R10.31 | `Shares` | ui/combat_ui.gd:2216 | Codex's (2026-12-13) | both |
| R10.32 | `Another turn` | ui/combat_ui.gd:2406 | Codex's (2026-12-13) | both |
| R10.33 | `Action resolving` | ui/combat_ui.gd:2406 | Codex's (2026-12-13) | both |
| R10.34 | `Action spent` | ui/combat_ui.gd:2406 | Codex's (2026-12-13) | both |
| R10.35 | `Hit chance: <number>%` | ui/combat_ui.gd:2784 | can't tell (there by 2026-09-27) | both |
| R10.36 | `Ignores <number>% of the target's Defense` | ui/combat_ui.gd:2802 | mine | both |
| R10.37 | `, and <…> for every 1% of their health they lose` | ui/combat_ui.gd:2843 | mine | both |
| R10.38 | `<number> of their main stat (never below <number>, or <number>% of it)` | ui/combat_ui.gd:2925 | mine | both |
| R10.39 | `<number> of their maximum health (never below <number>% of it)` | ui/combat_ui.gd:2928 | mine | both |
| R10.40 | `<number>% of <…> health` | ui/combat_ui.gd:2967 | mine | both |
| R10.41 | `+<number>% Output Efficiency for <…> against them <…>` | ui/combat_ui.gd:2993 | mine | both |
| R10.42 | `Pulls the lever beside you: its water goes, or comes back, over two rounds` | ui/combat_ui.gd:3102 | mine | both |
| R10.43 | `<…> x<…> <…> damage at each step onto it<…>` | ui/combat_ui.gd:3123 | mine | both |
| R10.44 | `, but not fliers` | ui/combat_ui.gd:3124 | mine | both |
| R10.45 | `Every lingering condition of yours, on every enemy, goes off at once - all it had left, with +<number>% Output Efficiency - then starts again` | ui/combat_ui.gd:3154 | mine | both |
| R10.46 | `Brings back a fallen ally with <number>% of their health - everything about them but their movement <number>% lower until a long rest, and lower again each time` | ui/combat_ui.gd:3162 | mine | both |
| R10.47 | `Climbs onto them, to fight from on top: every blow on them lands, with +<number>% Output Efficiency, until they shake you off` | ui/combat_ui.gd:3181 | mine | both |
| R10.48 | `Dragged` | ui/combat_ui.gd:3992 | mine | both |
| R10.49 | `<number>% to hit` | ui/combat_ui.gd:4035 | can't tell (there by 2026-09-27) | both |
| R10.50 | `<…> is too strong to be pushed aside, <…>'s charge ends here.` | ui/combat_ui.gd:4123 | yours (2.2), used otherwise | both |

Yours:

### `ui/comfort.gd`

| # | Now | Where | Who | Build |
|---|---|---|---|---|
| R10.51 | `Flashes` | ui/comfort.gd:21 | mine | both |
| R10.52 | `Rumble` | ui/comfort.gd:23 | mine | both |

Yours:

### `ui/comfort_dials.gd`

| # | Now | Where | Who | Build |
|---|---|---|---|---|
| R10.53 | `High contrast` | ui/comfort_dials.gd:38 | Codex's (2026-12-13) | both |
| R10.54 | `Still menus` | ui/comfort_dials.gd:38 | Codex's (2026-12-13) | both |
| R10.55 | `Steady camera` | ui/comfort_dials.gd:38 | Codex's (2026-12-13) | both |
| R10.56 | `Inspect with <inspect>. Back returns to the same selection.` | ui/comfort_dials.gd:42 | Codex's, not committed | both |
| R10.57 | `Preview reading size   ·   <inspect>` | ui/comfort_dials.gd:46 | Codex's, not committed | both |
| R10.58 | `Alithia   ◆◇   Devotion↵↵Heal and Dread Visage share these castings.↵↵A spell can be prepared even when its Gate has been spent.` | ui/comfort_dials.gd:47 | Codex's (2026-12-13) | both |
| R10.59 | `Reading size` | ui/comfort_dials.gd:48 | Codex's (2026-12-13) | both |
| R10.60 | `Restore comfort defaults` | ui/comfort_dials.gd:51 | Codex's (2026-12-13) | both |

Yours:

### `ui/condition_strip.gd`

| # | Now | Where | Who | Build |
|---|---|---|---|---|
| R10.61 | `Element raised↵Their next damaging spell lands as the upgraded form of its element.↵<…>` | ui/condition_strip.gd:208 | mine | both |
| R10.62 | `driven <number> tiles <…> as each turn starts` | ui/condition_strip.gd:251 | mine | both |
| R10.63 | `pushed or pulled, slides until something stops them` | ui/condition_strip.gd:253 | mine | both |
| R10.64 | `<number>% to hit` | ui/condition_strip.gd:255 | can't tell (there by 2026-09-27) | both |
| R10.65 | `Held by <…> until they break free - their main action, <number>% a try - or are let go` | ui/condition_strip.gd:284 | mine | both |

Yours:

### `ui/familiar_request.gd`

| # | Now | Where | Who | Build |
|---|---|---|---|---|
| R10.66 | `Control · P<number> → P<number>   ·   Same caster` | ui/familiar_request.gd:38 | Codex's (2026-12-13) | both |

Yours:

### `ui/field_guide.gd`

| # | Now | Where | Who | Build |
|---|---|---|---|---|
| R10.67 | `Esc` | ui/field_guide.gd:132 | Codex's (2026-12-13) | both |
| R10.68 | `Aim` | ui/field_guide.gd:203 | Codex's (2026-12-13) | both |
| R10.69 | `Combat log` | ui/field_guide.gd:211 | Codex's (2026-12-13) | both |
| R10.70 | `Reserve` | ui/field_guide.gd:350 | Codex's (2026-12-13) | both |
| R10.71 | `<number> slots` | ui/field_guide.gd:409 | Codex's (2026-12-13) | both |
| R10.72 | `Basic` | ui/field_guide.gd:410 | Codex's (2026-12-13) | both |
| R10.73 | `Combat` | ui/field_guide.gd:415 | Codex's (2026-12-13) | both |
| R10.74 | `Bag` | ui/field_guide.gd:415 | Codex's (2026-12-13) | both |
| R10.75 | `Swap` | ui/field_guide.gd:425 | Codex's (2026-12-13) | both |
| R10.76 | `Combine →` | ui/field_guide.gd:427 | Codex's (2026-12-13) | both |
| R10.77 | `Stack` | ui/field_guide.gd:429 | Codex's (2026-12-13) | both |
| R10.78 | `Empty` | ui/field_guide.gd:432,432 | Codex's (2026-12-13) | both |
| R10.79 | `Long rest   ·   Prepare spells and review Paths` | ui/field_guide.gd:444 | Codex's (2026-12-13) | both |
| R10.80 | `Short rest   ·   Prepared spells and Paths stay` | ui/field_guide.gd:444 | Codex's (2026-12-13) | both |
| R10.81 | `<…>   HP <number> → <number>` | ui/field_guide.gd:451 | Codex's (2026-12-13) | both |
| R10.82 | `full` | ui/field_guide.gd:454 | Codex's (2026-12-13) | both |
| R10.83 | `restored` | ui/field_guide.gd:463 | Codex's (2026-12-13) | both |

Yours:

### `ui/game_settings.gd`

| # | Now | Where | Who | Build |
|---|---|---|---|---|
| R10.84 | `Slow` | ui/game_settings.gd:14 | can't tell (there by 2026-09-27) | both |
| R10.85 | `Normal` | ui/game_settings.gd:14,52 | can't tell (there by 2026-09-27) | both |
| R10.86 | `Fast` | ui/game_settings.gd:14 | can't tell (there by 2026-09-27) | both |
| R10.87 | `Small` | ui/game_settings.gd:52 | mine | both |
| R10.88 | `Large` | ui/game_settings.gd:52 | Codex's (2026-12-13) | both |
| R10.89 | `Largest` | ui/game_settings.gd:52 | mine | both |
| R10.90 | `Fullscreen` | ui/game_settings.gd:219 | can't tell (there by 2026-09-27) | both |
| R10.91 | `Windowed` | ui/game_settings.gd:219 | can't tell (there by 2026-09-27) | both |

Yours:

### `ui/glossary_panel.gd`

| # | Now | Where | Who | Build |
|---|---|---|---|---|
| R10.92 | `Gates` | ui/glossary_panel.gd:260 | can't tell (there by 2026-09-27) | both |
| R10.93 | `Elements` | ui/glossary_panel.gd:261 | mine | both |
| R10.94 | `Terms` | ui/glossary_panel.gd:264,421 | mine | both |
| R10.95 | `Each element, and what it becomes` | ui/glossary_panel.gd:325 | mine | both |
| R10.96 | `Water` | ui/glossary_panel.gd:336 | mine | both |
| R10.97 | `Wading makes somebody <…>, and so does rain. Shallow water costs twice the movement; deep water is not walked into.` | ui/glossary_panel.gd:338 | mine | both |
| R10.98 | `<…>: <number>% more damage from <…>, and Frozen and Glaciated last twice as long.` | ui/glossary_panel.gd:339 | mine | both |
| R10.99 | `<…> on somebody in water reaches everybody else in that water at <number>%, friends as well.` | ui/glossary_panel.gd:341 | mine | both |
| R10.100 | `In the heat <…> and <…> last longer; in the cold, <…> and <…>.` | ui/glossary_panel.gd:352 | mine | both |
| R10.101 | `Their moves    Their passive skills` | ui/glossary_panel.gd:453 | mine | both |
| R10.102 | `Defense <number>%, for as long as it lasts.` | ui/glossary_panel.gd:478 | mine | both |
| R10.103 | `Hits <number>% of the time.` | ui/glossary_panel.gd:572 | can't tell (there by 2026-09-27) | both |
| R10.104 | `Goes straight through <number>% of the target's Defense.` | ui/glossary_panel.gd:574 | mine | both |
| R10.105 | `mends <number>` | ui/glossary_panel.gd:662 | mine | both |
| R10.106 | `In <…>'s hands: <…>.` | ui/glossary_panel.gd:666 | mine | both |
| R10.107 | `Anybody` | ui/glossary_panel.gd:1006 | mine | both |
| R10.108 | `Enemy` | ui/glossary_panel.gd:1010 | Codex's (2026-12-14) | both |
| R10.109 | `Skill` | ui/glossary_panel.gd:1035 | can't tell (there by 2026-09-27) | both |
| R10.110 | `Condition` | ui/glossary_panel.gd:1039 | can't tell (there by 2026-09-27) | both |
| R10.111 | `Codex` | ui/glossary_panel.gd:1050 | Codex's (2026-12-13) | both |
| R10.112 | `Who` | ui/glossary_panel.gd:1360,1390 | can't tell (there by 2026-09-27) | both |
| R10.113 | `Kind` | ui/glossary_panel.gd:1363 | Codex's (2026-12-14) | both |
| R10.114 | `Gate` | ui/glossary_panel.gd:1371 | can't tell (there by 2026-09-27) | both |
| R10.115 | `Role` | ui/glossary_panel.gd:1374 | mine | both |
| R10.116 | `Order` | ui/glossary_panel.gd:1384,1392 | mine | both |
| R10.117 | `[url=` | ui/glossary_panel.gd:1490 | mine | both |

Yours:

### `ui/grid_toggle.gd`

| # | Now | Where | Who | Build |
|---|---|---|---|---|
| R10.118 | `Grid lines always shown` | ui/grid_toggle.gd:9 | mine | both |
| R10.119 | `In a fight, the grid's lines stay up. Off, they show only near the pointer while moving or aiming` | ui/grid_toggle.gd:10 | mine | both |

Yours:

### `ui/health_bar_marks.gd`

| # | Now | Where | Who | Build |
|---|---|---|---|---|
| R10.120 | `Preview` | ui/health_bar_marks.gd:32 | can't tell (there by 2026-09-27) | both |
| R10.121 | `Drain` | ui/health_bar_marks.gd:59 | can't tell (there by 2026-09-27) | both |
| R10.122 | `Fill` | ui/health_bar_marks.gd:78 | mine | both |

Yours:

### `ui/interrogation_panel.gd`

| # | Now | Where | Who | Build |
|---|---|---|---|---|
| R10.123 | `Ask questions without deciding their fate.` | ui/interrogation_panel.gd:99 | Codex's (2026-12-13) | both |
| R10.124 | `Final decision` | ui/interrogation_panel.gd:102 | Codex's (2026-12-13) | both |

Yours:

### `ui/inventory_ui.gd`

| # | Now | Where | Who | Build |
|---|---|---|---|---|
| R10.125 | `Preview` | ui/inventory_ui.gd:384 | Codex's (2026-12-13) | both |

Yours:

### `ui/journal.gd`

| # | Now | Where | Who | Build |
|---|---|---|---|---|
| R10.126 | `Plain text` | ui/journal.gd:350 | Codex's (2026-12-13) | both |
| R10.127 | `View tracked objective` | ui/journal.gd:353 | Codex's (2026-12-13) | both |
| R10.128 | `Revisit picture` | ui/journal.gd:356 | Codex's (2026-12-13) | both |
| R10.129 | `<…> left: %s` | ui/journal.gd:801 | mine | both |
| R10.130 | `<…> owns up to something: %s` | ui/journal.gd:803 | mine | both |
| R10.131 | `<…> wrote in the margin: %s` | ui/journal.gd:803 | mine | both |
| R10.132 | `Your word <…>: %s` | ui/journal.gd:824 | mine | both |

Yours:

### `ui/level_select.gd`

| # | Now | Where | Who | Build |
|---|---|---|---|---|
| R10.133 | `↵Arena ·` | ui/level_select.gd:109 | Codex's (2026-12-13) | both |
| R10.134 | `↵Each stage starts fresh.` | ui/level_select.gd:109 | Codex's (2026-12-13) | both |

Yours:

### `ui/main_menu.gd`

| # | Now | Where | Who | Build |
|---|---|---|---|---|
| R10.135 | `Escort` | ui/main_menu.gd:111 | can't tell (there by 2026-09-27) | both |
| R10.136 | `Light` | ui/main_menu.gd:141 | Codex's (2026-12-13) | both |
| R10.137 | `Not a puzzle: what fire, water, wind, ice and plasma do to the ground, to walk round and try. Dry ground to set alight, a fire to put out, a pond to freeze, lamps, a sensor, a cistern with its lever, and a fight on the same ground. Signs say what each is and how it is made.` | ui/main_menu.gd:153 | mine | both |
| R10.138 | `One quest of every kind, to try: a question with a lie in it and three ways out, a word given with a day to keep it, talk by a well that grows into something, a board with two jobs, and the chapter's account. The Journal (J) keeps them, the map (N) shows as much as you let it, and signs say how each is made.` | ui/main_menu.gd:158 | mine | both |
| R10.139 | `Cinzel` | ui/main_menu.gd:186 | mine | both |
| R10.140 | `Find a credit or notice` | ui/main_menu.gd:503 | Codex's (2026-12-13) | both |

Yours:

### `ui/map_screen.gd`

| # | Now | Where | Who | Build |
|---|---|---|---|---|
| R10.141 | `Follow quest again` | ui/map_screen.gd:176 | Codex's (2026-12-13) | both |
| R10.142 | `Remove route pins and return to quest guidance` | ui/map_screen.gd:177 | Codex's (2026-12-13) | both |
| R10.143 | `Route ·` | ui/map_screen.gd:212 | Codex's (2026-12-13) | both |
| R10.144 | `Latest pin` | ui/map_screen.gd:212 | Codex's (2026-12-13) | both |
| R10.145 | `· Following` | ui/map_screen.gd:214 | Codex's (2026-12-13) | both |
| R10.146 | `Lift` | ui/map_screen.gd:281 | Codex's (2026-12-14) | both |

Yours:

### `ui/net_panel.gd`

| # | Now | Where | Who | Build |
|---|---|---|---|---|
| R10.147 | `Status` | ui/net_panel.gd:37 | Codex's (2026-12-13) | both |
| R10.148 | `P1 · Hosting` | ui/net_panel.gd:197 | Codex's (2026-12-13) | both |
| R10.149 | `P1 · Waiting for a player` | ui/net_panel.gd:197 | Codex's (2026-12-13) | both |
| R10.150 | `P<number> · Joined the game at <…>. The host decides where everybody is.` | ui/net_panel.gd:201 | Codex's (2026-12-13) | both |

Yours:

### `ui/pause_ui.gd`

| # | Now | Where | Who | Build |
|---|---|---|---|---|
| R10.151 | `World paused` | ui/pause_ui.gd:220 | Codex's (2026-12-13) | both |
| R10.152 | `Menu open · world running` | ui/pause_ui.gd:220 | Codex's (2026-12-13) | both |

Yours:

### `ui/players_panel.gd`

| # | Now | Where | Who | Build |
|---|---|---|---|---|
| R10.153 | `P<number> · <…> steers <…>` | ui/players_panel.gd:351 | Codex's (2026-12-13) | both |

Yours:

### `ui/prepare_spells.gd`

| # | Now | Where | Who | Build |
|---|---|---|---|---|
| R10.154 | `Always` | ui/prepare_spells.gd:263 | mine | both |
| R10.155 | `Select` | ui/prepare_spells.gd:288 | Codex's (2026-12-13) | both |
| R10.156 | `Details` | ui/prepare_spells.gd:296 | Codex's (2026-12-13) | both |
| R10.157 | `Pane` | ui/prepare_spells.gd:298 | mine | both |
| R10.158 | `Clear` | ui/prepare_spells.gd:320 | Codex's (2026-12-13) | both |
| R10.159 | `Shared castings. Spent before a Gate. Both spells stay prepared at zero.` | ui/prepare_spells.gd:433 | Codex's (2026-12-13) | both |
| R10.160 | `A locked spell stays prepared through the next long rest.` | ui/prepare_spells.gd:612 | Codex's (2026-12-13) | both |
| R10.161 | `Skipped` | ui/prepare_spells.gd:860 | Codex's (2026-12-13) | both |
| R10.162 | `·   <inspect> for all` | ui/prepare_spells.gd:860 | Codex's, not committed | both |

Yours:

### `ui/quest_page.gd`

| # | Now | Where | Who | Build |
|---|---|---|---|---|
| R10.163 | `Followed: the one the map shows` | ui/quest_page.gd:91 | mine | both |
| R10.164 | `(if you like)` | ui/quest_page.gd:180 | mine | both |
| R10.165 | `Pays <number> gold<…>` | ui/quest_page.gd:232 | mine | both |

Yours:

### `ui/reaction_prompt.gd`

| # | Now | Where | Who | Build |
|---|---|---|---|---|
| R10.166 | `<…> → <…>↵Reaction · back next turn↵<…>` | ui/reaction_prompt.gd:71 | Codex's (2026-12-13) | both |

Yours:

### `ui/rest_panel.gd`

| # | Now | Where | Who | Build |
|---|---|---|---|---|
| R10.167 | `Rest   ·   <inspect> for recovery` | ui/rest_panel.gd:82 | Codex's, not committed | both |
| R10.168 | `A short rest: everybody standing gets back <number>% of what they lost. Nobody fallen gets up by themselves, and no gates come back. Whatever was not used, they still carry.` | ui/rest_panel.gd:174 | mine | both |
| R10.169 | `<…> can bring one back with Resuscitate, for a casting through <…> (gates: <…>). Up with <number>% of their health and rested like everybody else - and <number>% weaker until a long rest.` | ui/rest_panel.gd:223 | mine | both |

Yours:

### `ui/result_ui.gd`

| # | Now | Where | Who | Build |
|---|---|---|---|---|
| R10.170 | `Review fight` | ui/result_ui.gd:145 | Codex's (2026-12-13) | both |
| R10.171 | `<…>   HP <number>   <…>` | ui/result_ui.gd:150 | Codex's (2026-12-13) | both |
| R10.172 | `Gates remaining` | ui/result_ui.gd:152 | Codex's (2026-12-13) | both |
| R10.173 | `Gold +<number>` | ui/result_ui.gd:155 | Codex's (2026-12-13) | both |
| R10.174 | `Fight record` | ui/result_ui.gd:158 | Codex's (2026-12-13) | both |

Yours:

### `ui/save_load_panel.gd`

| # | Now | Where | Who | Build |
|---|---|---|---|---|
| R10.175 | `Automatic · before combat` | ui/save_load_panel.gd:89 | Codex's (2026-12-13) | both |
| R10.176 | `Manual saves` | ui/save_load_panel.gd:89 | Codex's (2026-12-13) | both |
| R10.177 | `Write over this save?↵Saved · <…> · <…> · <…>↵Now · <…> · <…> · <…>` | ui/save_load_panel.gd:119 | Codex's (2026-12-13) | both |

Yours:

### `ui/stealth_scorecard.gd`

| # | Now | Where | Who | Build |
|---|---|---|---|---|
| R10.178 | `Time` | ui/stealth_scorecard.gd:61 | Codex's (2026-12-13) | both |
| R10.179 | `Fights` | ui/stealth_scorecard.gd:63 | mine | both |
| R10.180 | `Takedowns` | ui/stealth_scorecard.gd:64 | mine | both |
| R10.181 | `Review incidents` | ui/stealth_scorecard.gd:73 | Codex's (2026-12-13) | both |
| R10.182 | `Incidents` | ui/stealth_scorecard.gd:74 | Codex's (2026-12-13) | both |
| R10.183 | `not done` | ui/stealth_scorecard.gd:80 | mine | both |

Yours:

### `ui/store_screen.gd`

| # | Now | Where | Who | Build |
|---|---|---|---|---|
| R10.184 | `Buy` | ui/store_screen.gd:83,177 | Codex's (2026-12-13) | both |
| R10.185 | `Sell` | ui/store_screen.gd:85,182 | mine | both |
| R10.186 | `List` | ui/store_screen.gd:136 | Codex's (2026-12-14) | both |

Yours:

### `ui/subclass_picker.gd`

| # | Now | Where | Who | Build |
|---|---|---|---|---|
| R10.187 | `Lose` | ui/subclass_picker.gd:162 | Codex's (2026-12-13) | both |
| R10.188 | `↵Gain` | ui/subclass_picker.gd:162 | Codex's (2026-12-13) | both |
| R10.189 | `·   <inspect> to compare` | ui/subclass_picker.gd:164 | Codex's, not committed | both |

Yours:

### `ui/target_picker.gd`

| # | Now | Where | Who | Build |
|---|---|---|---|---|
| R10.190 | `Esc` | ui/target_picker.gd:88 | Codex's (2026-12-13) | both |

Yours:

### `ui/tether_request.gd`

| # | Now | Where | Who | Build |
|---|---|---|---|---|
| R10.191 | `P<number> asks   ·   P<number> decides   ·   Spell ends` | ui/tether_request.gd:48 | Codex's (2026-12-13) | both |

Yours:

### `ui/volume_sliders.gd`

| # | Now | Where | Who | Build |
|---|---|---|---|---|
| R10.192 | `Restore volume` | ui/volume_sliders.gd:38 | Codex's (2026-12-13) | both |

Yours:

### `ui/work_board.gd`

| # | Now | Where | Who | Build |
|---|---|---|---|---|
| R10.193 | `Pay to collect` | ui/work_board.gd:93 | Codex's (2026-12-13) | both |
| R10.194 | `In progress` | ui/work_board.gd:93 | Codex's (2026-12-13) | both |
| R10.195 | `Offered` | ui/work_board.gd:93 | Codex's (2026-12-13) | both |
| R10.196 | `Finished` | ui/work_board.gd:93 | Codex's (2026-12-13) | both |

Yours:

## R11. The data: what no document lists

`data/`: the try-it content, the lines recorded as yours (section O of wording_everything_2026-12-05.md), and words added or changed since 2026-12-05.

### `data/characters/alithia.tres`

| # | Now | Where | Who | Build |
|---|---|---|---|---|
| R11.1 | `Didn't expect to let you do that, did you now?` | data/characters/alithia.tres:62 | recorded as yours (O), to confirm | both |
| R11.2 | `Not this time.` | data/characters/alithia.tres:62 | recorded as yours (O), to confirm | both |
| R11.3 | `Our actions shape our future!` | data/characters/alithia.tres:62 | recorded as yours (O), to confirm | both |
| R11.4 | `So very obvious of you.` | data/characters/alithia.tres:62 | recorded as yours (O), to confirm | both |

Yours:

### `data/encounters/boss_erysichthon.tres`

| # | Now | Where | Who | Build |
|---|---|---|---|---|
| R11.5 | `A boss: Erysichthon, the hunger that ate itself. Whatever it bites it drains, and what it devours - your main attribute, spells, the first thing you have ready - goes into its belly; tear the belly open and all of it comes back. It eats from Demeter's sacred trees to heal: they burn easily, and each one destroyed drops a Rotten Fruit to throw at it, which poisons it, tears at its belly and staggers it. From three quarters of its health, a Gnawer crawls out of every sacred tree still standing at each of its turns; at half, six more come up, three to the south and three to the north, each three near enough together for one Wildfire. The first time its belly is torn open, a Wildfire Gate Nade falls out and lies there: Use it to throw it there and then, if you are somebody who can, or to keep it ready.` | data/encounters/boss_erysichthon.tres:114 | mine | both |

Yours:

### `data/encounters/lab/lab_c_erysichthon.tres`

| # | Now | Where | Who | Build |
|---|---|---|---|---|
| R11.6 | `TEST HARNESS, not story content - the laboratory sequence's boss, its primary variant: Erysichthon at 18, two of Demeter's sacred trees and four more at half his health, the Gnawers that crawl out of them and the Rotten Fruit they drop, and what is left from the first two.` | data/encounters/lab/lab_c_erysichthon.tres:99 | mine | playtest |

Yours:

### `data/encounters/two_floors.tres`

| # | Now | Where | Who | Build |
|---|---|---|---|---|
| R11.7 | `Ground` | data/encounters/two_floors.tres:10 | Codex's (2026-12-14) | both |
| R11.8 | `Gallery` | data/encounters/two_floors.tres:15 | mine | both |

Yours:

### `data/enemies/barbarian.tres`

| # | Now | Where | Who | Build |
|---|---|---|---|---|
| R11.9 | `Barbarian` | data/enemies/barbarian.tres:12 | mine | both |

Yours:

### `data/enemies/gnawer.tres`

| # | Now | Where | Who | Build |
|---|---|---|---|---|
| R11.10 | `A sewer rat that died and kept eating. Once the glutton has lost a quarter of its health, one crawls out of each of Demeter's trees still standing at every one of its turns, but not at the first since the tree came up - and it eats them too, when they fall.` | data/enemies/gnawer.tres:10 | mine | both |

Yours:

### `data/equipment/try_quiet_bell.tres`

| # | Now | Where | Who | Build |
|---|---|---|---|---|
| R11.11 | `Quiet Bell` | data/equipment/try_quiet_bell.tres:8 | mine | playtest |
| R11.12 | `Bell With No Clapper` | data/equipment/try_quiet_bell.tres:13 | mine | playtest |
| R11.13 | `It has never rung for anybody. Bera says to keep it.` | data/equipment/try_quiet_bell.tres:14 | mine | playtest |

Yours:

### `data/glossary/glossary_book.tres`

| # | Now | Where | Who | Build |
|---|---|---|---|---|
| R11.14 | `The chance of an attack to hit in percent. Under normal circumstances this will be 100%.` | data/glossary/glossary_book.tres:14 | yours (12.1), changed when put in | both |
| R11.15 | `Each character has a number of actions it can take per turn. During one's turn, they can use one Main Action and one Secondary Action. A character can use these through Skills, each requiring either a Main or a Secondary action. If a character ends their turn before using one or any of these actions, they lose them, until the next turn where they can again only use one Main and one Secondary. Learning to use the most out of them is the key to overcoming any encounter.` | data/glossary/glossary_book.tres:15 | yours (12.2), changed when put in | both |
| R11.16 | `The number of tiles a move might affect. When a move has an area, it means it can influence more than one creature within the tiles it is cast on.` | data/glossary/glossary_book.tres:16 | yours (12.3), changed when put in | both |
| R11.17 | `Each character has two sets of attributes: Soul stats and Gear stats. Soul stats consist of Physical, Self, Mindfulness and Intellect. These affect the strength of moves used by a creature and each creature has different values of them. A move's power is its user's Weapon Base plus 0.7 times the attribute it answers to. Physical expresses how physically capable one is, whether that is in strength, athletics, flexibility or balance. Self shows how attuned one is with their own self, which results in the ability to deceive, persuade, impersonate, hide or otherwise influence other sentient creatures. Mindfulness indicates how attuned one is with their environment, allowing them to spot hidden spots, gain insight into other people and be present in the moment. Intellect is the value that shows the creature's ability to comprehend and solve problems and also the capabilities of the brain such as memorization. The Gear attributes consist of Defense and Weapon Base. Defense reduces the damage a creature takes, while Weapon Base increases the damage dealt by a creature, or their healing capabilities.` | data/glossary/glossary_book.tres:17 | yours (12.4), changed when put in | both |
| R11.18 | `Some moves, instead of using accuracy, work only when the user wins a specific contest. Each of these moves compares one of the user's Soul stats to one of the enemy's Soul stats. For example, Grab only works when the user's Physical is bigger than the target's. Spells always use the user's main Soul stat for any contest. An item uses its own Power for any contest, independent of the user.` | data/glossary/glossary_book.tres:19 | yours (12.5), changed when put in | both |
| R11.19 | `Each damage takes the form of either a Minor Element, Upgraded Element, or Special Element. The difference between each element doesn't lie in its mechanics but in the manner it is used. Minor Elements are: Fire, Water, Wind, Earth, Poison. These elements tend to deal less damage and be more frequently resisted. Upgraded Elements are: Plasma, Ice, Pressure, Metal and Acid. These are more rare elements, that are rarely resisted and can appear when a minor element is upgraded. Fire can upgrade to Plasma, Water to Ice, Wind to Pressure, Earth to Metal and Poison to Acid. Special Elements are: Physical, Psychic and Idol. These elements are almost never resisted. Resistance to an element is a percentage that affects how much damage that element deals: at 100 they are immune, but below 0 they are weak to it - at -50 they take half as much again.` | data/glossary/glossary_book.tres:22 | yours (12.8), changed when put in | both |
| R11.20 | `Graze is when a target succeeds in a contest but still takes half the damage that they normally would if they failed.` | data/glossary/glossary_book.tres:23 | yours (12.9), changed when put in | both |
| R11.21 | `An attack that didn't need to shoot a projectile to hit and is therefore unaffected by wind and other effects that affect ranged attacks.` | data/glossary/glossary_book.tres:27 | yours (12.13), changed when put in | both |
| R11.22 | `How much damage or healing a user will cause in comparison to their normal base damage or healing. For example +30% would make a move that deals 100 damage instead deal 130, while -20% would make the same move instead deal 80 damage.` | data/glossary/glossary_book.tres:28 | yours (12.14), changed when put in | both |
| R11.23 | `A type of action that can be taken outside of a creature's own turn. These moves usually have a trigger: when it is satisfied, the move can be used. A creature can only use one reaction move, which they only take back at the start of their turn. Bosses tend to have three reactions.` | data/glossary/glossary_book.tres:29 | yours (12.15), changed when put in | both |
| R11.24 | `There are two kinds of rest: Short and Long. Short rests can be taken on specific parts of the map. They only recover some Character Resources and hp. Long rests take place at different parts of the story, returning all the Character Resources of a character back.` | data/glossary/glossary_book.tres:31 | yours (12.17), changed when put in | both |

Yours:

### `data/lines/alithia.tres`

| # | Now | Where | Who | Build |
|---|---|---|---|---|
| R11.25 | `I can no longer protect you. Do not squander the chance I gave you!` | data/lines/alithia.tres:7 | recorded as yours (O), to confirm | both |
| R11.26 | `What, surprised?` | data/lines/alithia.tres:8 | recorded as yours (O), to confirm | both |
| R11.27 | `You bore me.` | data/lines/alithia.tres:8 | recorded as yours (O), to confirm | both |
| R11.28 | `Fall to the divine light of justice!` | data/lines/alithia.tres:8 | recorded as yours (O), to confirm | both |
| R11.29 | `Keep your hands off me!` | data/lines/alithia.tres:9 | recorded as yours (O), to confirm | both |
| R11.30 | `Oh no, you don't!` | data/lines/alithia.tres:9 | recorded as yours (O), to confirm | both |
| R11.31 | `Scum like you don't deserve the honour of felling me!` | data/lines/alithia.tres:9 | recorded as yours (O), to confirm | both |
| R11.32 | `This is so embarrassing.` | data/lines/alithia.tres:10 | recorded as yours (O), to confirm | both |
| R11.33 | `I shall not be hindered by their like.` | data/lines/alithia.tres:11 | recorded as yours (O), to confirm | both |
| R11.34 | `Don't just stand there, they're leaving!` | data/lines/alithia.tres:12 | recorded as yours (O), to confirm | both |
| R11.35 | `Finally making yourself useful?` | data/lines/alithia.tres:14 | recorded as yours (O), to confirm | both |
| R11.36 | `They never stood a chance against you.` | data/lines/alithia.tres:15 | recorded as yours (O), to confirm | both |
| R11.37 | `Your fire will always be glorious.` | data/lines/alithia.tres:16 | recorded as yours (O), to confirm | both |

Yours:

### `data/lines/cyrus.tres`

| # | Now | Where | Who | Build |
|---|---|---|---|---|
| R11.38 | `Haha, bet you didn't see that coming!` | data/lines/cyrus.tres:7 | recorded as yours (O), to confirm | both |
| R11.39 | `You were standing there wide open for me to take advantage of!` | data/lines/cyrus.tres:7 | recorded as yours (O), to confirm | both |
| R11.40 | `Hahaha, the shadows always retaliate!` | data/lines/cyrus.tres:7 | recorded as yours (O), to confirm | both |
| R11.41 | `Ugh, you'll never catch me!` | data/lines/cyrus.tres:8 | recorded as yours (O), to confirm | both |
| R11.42 | `That won't be slowing me down!` | data/lines/cyrus.tres:8 | recorded as yours (O), to confirm | both |
| R11.43 | `Haha, this is almost bad!` | data/lines/cyrus.tres:8 | recorded as yours (O), to confirm | both |
| R11.44 | `I've got 9 more where that came from! Wait, but 9 was the total... Forget it, I'm back baby!` | data/lines/cyrus.tres:9 | recorded as yours (O), to confirm | both |
| R11.45 | `How refreshing, you have my gratitude!` | data/lines/cyrus.tres:10 | recorded as yours (O), to confirm | both |
| R11.46 | `You can't escape from the escapist!` | data/lines/cyrus.tres:11 | recorded as yours (O), to confirm | both |
| R11.47 | `Great hit, didn't know you had it in you! Wait don't look at me like that...` | data/lines/cyrus.tres:13 | recorded as yours (O), to confirm | both |
| R11.48 | `This time, you carved your own path, Enfina!` | data/lines/cyrus.tres:14 | recorded as yours (O), to confirm | both |
| R11.49 | `Burn them to the ground, bud!` | data/lines/cyrus.tres:15 | recorded as yours (O), to confirm | both |

Yours:

### `data/lines/enfina.tres`

| # | Now | Where | Who | Build |
|---|---|---|---|---|
| R11.50 | `Be careful, I don't recognise this new stance!` | data/lines/enfina.tres:7 | recorded as yours (O), to confirm | both |
| R11.51 | `So that's how you fight.` | data/lines/enfina.tres:8 | recorded as yours (O), to confirm | both |
| R11.52 | `Watch the feet.` | data/lines/enfina.tres:8 | recorded as yours (O), to confirm | both |
| R11.53 | `Seen that before.` | data/lines/enfina.tres:8 | recorded as yours (O), to confirm | both |
| R11.54 | `You are not getting away.` | data/lines/enfina.tres:10 | recorded as yours (O), to confirm | both |
| R11.55 | `It's only fire.` | data/lines/enfina.tres:10 | recorded as yours (O), to confirm | both |
| R11.56 | `I'll carve the path ahead.` | data/lines/enfina.tres:10 | recorded as yours (O), to confirm | both |
| R11.57 | `Go. I've got it.` | data/lines/enfina.tres:11 | recorded as yours (O), to confirm | both |
| R11.58 | `I'm right here.` | data/lines/enfina.tres:12 | recorded as yours (O), to confirm | both |
| R11.59 | `You can't escape me.` | data/lines/enfina.tres:12,14 | recorded as yours (O), to confirm | both |
| R11.60 | `Can you really afford to be distracted?` | data/lines/enfina.tres:12 | recorded as yours (O), to confirm | both |
| R11.61 | `I've only just begun.` | data/lines/enfina.tres:15 | recorded as yours (O), to confirm | both |
| R11.62 | `You are nothing more than my next step.` | data/lines/enfina.tres:15 | recorded as yours (O), to confirm | both |
| R11.63 | `Out of my way.` | data/lines/enfina.tres:15 | recorded as yours (O), to confirm | both |
| R11.64 | `Is that all...?` | data/lines/enfina.tres:16 | recorded as yours (O), to confirm | both |
| R11.65 | `This much is nothing....` | data/lines/enfina.tres:16 | recorded as yours (O), to confirm | both |
| R11.66 | `Bring it on.` | data/lines/enfina.tres:16 | recorded as yours (O), to confirm | both |
| R11.67 | `You will never... keep me down.` | data/lines/enfina.tres:17 | recorded as yours (O), to confirm | both |
| R11.68 | `I'm fine, but thank you.` | data/lines/enfina.tres:18 | recorded as yours (O), to confirm | both |
| R11.69 | `You aren't going anywhere. I'll get you.` | data/lines/enfina.tres:19 | recorded as yours (O), to confirm | both |
| R11.70 | `They don't stand a chance against your holy relics.` | data/lines/enfina.tres:21 | recorded as yours (O), to confirm | both |
| R11.71 | `Keep looking over my back, will you?` | data/lines/enfina.tres:22 | recorded as yours (O), to confirm | both |
| R11.72 | `That should keep them down.` | data/lines/enfina.tres:23 | recorded as yours (O), to confirm | both |

Yours:

### `data/lines/prometheus.tres`

| # | Now | Where | Who | Build |
|---|---|---|---|---|
| R11.73 | `I need to study this further...` | data/lines/prometheus.tres:7 | recorded as yours (O), to confirm | both |
| R11.74 | `My system is out of power, I leave the rest to you.` | data/lines/prometheus.tres:8 | recorded as yours (O), to confirm | both |
| R11.75 | `This should keep them under control.` | data/lines/prometheus.tres:9 | recorded as yours (O), to confirm | both |
| R11.76 | `Can't handle the heat?` | data/lines/prometheus.tres:9 | recorded as yours (O), to confirm | both |
| R11.77 | `Perish!` | data/lines/prometheus.tres:9 | recorded as yours (O), to confirm | both |
| R11.78 | `They're on me...!` | data/lines/prometheus.tres:10 | recorded as yours (O), to confirm | both |
| R11.79 | `Shit!` | data/lines/prometheus.tres:10 | recorded as yours (O), to confirm | both |
| R11.80 | `I'm... alright.` | data/lines/prometheus.tres:10 | recorded as yours (O), to confirm | both |
| R11.81 | `Don't worry, I'm back.` | data/lines/prometheus.tres:11 | recorded as yours (O), to confirm | both |
| R11.82 | `Thanks, I needed that.` | data/lines/prometheus.tres:12 | recorded as yours (O), to confirm | both |
| R11.83 | `I won't let them run off.` | data/lines/prometheus.tres:13 | recorded as yours (O), to confirm | both |
| R11.84 | `The Divine's light is not to be easily trifled with.` | data/lines/prometheus.tres:15 | recorded as yours (O), to confirm | both |
| R11.85 | `Never run out of tricks, friend.` | data/lines/prometheus.tres:16 | recorded as yours (O), to confirm | both |
| R11.86 | `Heh, bet they'll remember that hurt.` | data/lines/prometheus.tres:17 | recorded as yours (O), to confirm | both |

Yours:

### `data/looks/try_mended_scarf.tres`

| # | Now | Where | Who | Build |
|---|---|---|---|---|
| R11.87 | `The Mended Scarf` | data/looks/try_mended_scarf.tres:7 | mine | playtest |

Yours:

### `data/objects/bait_keg.tres`

| # | Now | Where | Who | Build |
|---|---|---|---|---|
| R11.88 | `Belly Hole` | data/objects/bait_keg.tres:25 | mine | both |

Yours:

### `data/objects/breakable_wall.tres`

| # | Now | Where | Who | Build |
|---|---|---|---|---|
| R11.89 | `A cracked wall. Only a blow powerful enough can damage this.` | data/objects/breakable_wall.tres:22 | yours (9.3), used otherwise | both |

Yours:

### `data/objects/lying_item.tres`

| # | Now | Where | Who | Build |
|---|---|---|---|---|
| R11.90 | `Something on the ground` | data/objects/lying_item.tres:9 | mine | both |

Yours:

### `data/objects/rotten_fruit.tres`

| # | Now | Where | Who | Build |
|---|---|---|---|---|
| R11.91 | `Thrown to be eaten.` | data/objects/rotten_fruit.tres:17 | mine | both |

Yours:

### `data/objects/sacred_tree.tres`

| # | Now | Where | Who | Build |
|---|---|---|---|---|
| R11.92 | `One of Demeter's trees, still standing in what was her grove. Erysichthon eats from them when he can - a Claw at a tree instead of anybody - healing by what he tears off and filling his belly with it. They burn easily. The hunger is no longer a match for her. Once he has lost a quarter of his health, a Gnawer crawls out of each one still standing at every one of his turns, but not at the first since the tree came up. Destroyed, by anybody, a tree drops a Rotten Fruit to throw at him.` | data/objects/sacred_tree.tres:16 | mine | both |

Yours:

### `data/passives/burn_through.tres`

| # | Now | Where | Who | Build |
|---|---|---|---|---|
| R11.93 | `Nothing can stand in her way. While Enfina is burning or ionized, she can walk through any destructible object, completely destroying them in the process, as long as she meets the object's Physical requirement.` | data/passives/burn_through.tres:8 | yours (16.1), changed when put in | both |

Yours:

### `data/quests/try_cup.tres`

| # | Now | Where | Who | Build |
|---|---|---|---|---|
| R11.94 | `You could have led with that.` | data/quests/try_cup.tres:12 | mine | playtest |
| R11.95 | `1. The bell is pewter. The pedlar believes it is silver, and has priced it so.` | data/quests/try_cup.tres:18 | mine | playtest |
| R11.96 | `"Somebody" was wearing a red scarf.` | data/quests/try_cup.tres:23 | mine | playtest |
| R11.97 | `He was not asleep.` | data/quests/try_cup.tres:29 | mine | playtest |
| R11.98 | `You have one now. It is at the top of this page.` | data/quests/try_cup.tres:34 | mine | playtest |
| R11.99 | `See what the pedlar has on his blanket.` | data/quests/try_cup.tres:39 | mine | playtest |
| R11.100 | `The cup, the comb and the bell. I knew all three. The comb still has the tooth missing.` | data/quests/try_cup.tres:40 | mine | playtest |
| R11.101 | `the stores` | data/quests/try_cup.tres:41 | mine | playtest |
| R11.102 | `Find out who had them last. The pedlar says to ask along the ditch.` | data/quests/try_cup.tres:50 | mine | playtest |
| R11.103 | `Bera had them, in a box under her bed. Somebody left them on her step six winters ago and wouldn't say where they came from.` | data/quests/try_cup.tres:51 | mine | playtest |
| R11.104 | `the ditch` | data/quests/try_cup.tres:52 | mine | playtest |
| R11.105 | `The pedlar woke up with a lighter blanket, and Bera with a box on her step. I was asleep the whole time.` | data/quests/try_cup.tres:61 | mine | playtest |
| R11.106 | `Enfina paid for the lot and carried it back herself. Then she asked me why I never said. I've had six years to think of an answer, and I didn't have one.` | data/quests/try_cup.tres:68 | mine | playtest |
| R11.107 | `The second time` | data/quests/try_cup.tres:75 | mine | playtest |
| R11.108 | `There's a pedlar in the stores selling a tin cup, a blue comb and a bell that doesn't ring. They aren't his to sell. I want to know who was robbed.` | data/quests/try_cup.tres:79 | mine | playtest |
| R11.109 | `The second time, I mean. The first time it was me.` | data/quests/try_cup.tres:80 | mine | playtest |

Yours:

### `data/quests/try_hum.tres`

| # | Now | Where | Who | Build |
|---|---|---|---|---|
| R11.110 | `Go down, and find what hums.` | data/quests/try_hum.tres:10 | mine | playtest |
| R11.111 | `An old pump, still turning over with nothing left to pump. Somebody oils it.` | data/quests/try_hum.tres:11 | mine | playtest |
| R11.112 | `the cellar under the ditch` | data/quests/try_hum.tres:13 | mine | playtest |
| R11.113 | `It was only a pump. Whoever oils it uses good lamp oil.` | data/quests/try_hum.tres:21 | mine | playtest |
| R11.114 | `What hums under the ditch` | data/quests/try_hum.tres:27 | mine | playtest |
| R11.115 | `The hatch at the end of the ditch is warm, and it hums.` | data/quests/try_hum.tres:29 | mine | playtest |

Yours:

### `data/quests/try_hum_rumour.tres`

| # | Now | Where | Who | Build |
|---|---|---|---|---|
| R11.116 | `The hum under the ditch` | data/quests/try_hum_rumour.tres:7 | mine | playtest |
| R11.117 | `Something under the ditch hums, and not like rats.` | data/quests/try_hum_rumour.tres:9 | mine | playtest |

Yours:

### `data/quests/try_lantern.tres`

| # | Now | Where | Who | Build |
|---|---|---|---|---|
| R11.118 | `Find a lantern.` | data/quests/try_lantern.tres:10 | mine | playtest |
| R11.119 | `A lantern, with a little oil still in it.` | data/quests/try_lantern.tres:11 | mine | playtest |
| R11.120 | `the yard` | data/quests/try_lantern.tres:13 | mine | playtest |
| R11.121 | `Ilse had her lantern in time.` | data/quests/try_lantern.tres:21 | mine | playtest |
| R11.122 | `We told Ilse she would have to do without.` | data/quests/try_lantern.tres:28 | mine | playtest |
| R11.123 | `The night came and went. Ilse walked the wall in the dark.` | data/quests/try_lantern.tres:35 | mine | playtest |
| R11.124 | `A lantern for the wall` | data/quests/try_lantern.tres:41 | mine | playtest |
| R11.125 | `Ilse` | data/quests/try_lantern.tres:43 | mine | playtest |
| R11.126 | `Ilse has the wall tonight, and no lantern. We said we would find her one within the day.` | data/quests/try_lantern.tres:44 | mine | playtest |

Yours:

### `data/quests/try_oil.tres`

| # | Now | Where | Who | Build |
|---|---|---|---|---|
| R11.127 | `1. Thirty crates would keep every lamp in this yard lit until morning. I counted the lamps.` | data/quests/try_oil.tres:11 | mine | playtest |
| R11.128 | `Not what happened. She handed it to me like it was wet.` | data/quests/try_oil.tres:16 | mine | playtest |
| R11.129 | `The quartermaster's ledger has forty crates in this month, signed for.` | data/quests/try_oil.tres:21 | mine | playtest |
| R11.130 | `Read the quartermaster's ledger.` | data/quests/try_oil.tres:23 | mine | playtest |
| R11.131 | `the stores` | data/quests/try_oil.tres:24,39 | mine | playtest |
| R11.132 | `Ask the captain how many crates came in.` | data/quests/try_oil.tres:32 | mine | playtest |
| R11.133 | `Captain Vell says thirty crates came in, the same as every month, and that the quartermaster is getting old.` | data/quests/try_oil.tres:33 | mine | playtest |
| R11.134 | `Forty came in. Vell said thirty to our faces.` | data/quests/try_oil.tres:36 | mine | playtest |
| R11.135 | `Forty crates came in. Captain Vell only ever owned to thirty, and nobody asked him again.` | data/quests/try_oil.tres:37 | mine | playtest |
| R11.136 | `Set what the ledger says beside what the captain says.` | data/quests/try_oil.tres:47 | mine | playtest |
| R11.137 | `Ten crates a month go missing between the ledger and the captain's count.` | data/quests/try_oil.tres:48 | mine | playtest |
| R11.138 | `Find out which way the missing crates go.` | data/quests/try_oil.tres:54 | mine | playtest |
| R11.139 | `They go out by the ditch after the bell, on the nights nobody is set to watch it.` | data/quests/try_oil.tres:55 | mine | playtest |
| R11.140 | `the ditch` | data/quests/try_oil.tres:57 | mine | playtest |
| R11.141 | `We told Oda. The ledger goes to the colonel with Captain Vell's name in it.` | data/quests/try_oil.tres:64 | mine | playtest |
| R11.142 | `Captain Vell answers to the colonel now, and the lamps in the yard burn until morning.` | data/quests/try_oil.tres:67 | mine | playtest |
| R11.143 | `We took the captain's sixty gold, and told nobody.` | data/quests/try_oil.tres:72 | mine | playtest |
| R11.144 | `You took sixty gold from Captain Vell. The lamps went on going out early, and Oda stopped asking.` | data/quests/try_oil.tres:75 | mine | playtest |
| R11.145 | `We let it go. Somebody is selling that oil, and it isn't us it is stolen from.` | data/quests/try_oil.tres:81 | mine | playtest |
| R11.146 | `The quartermaster's oil` | data/quests/try_oil.tres:86 | mine | playtest |
| R11.147 | `Oda` | data/quests/try_oil.tres:88 | Codex's (2026-12-14) | playtest |
| R11.148 | `Forty crates of lamp oil a month, and the lamps go out an hour early.` | data/quests/try_oil.tres:89 | mine | playtest |
| R11.149 | `Where does the oil go?` | data/quests/try_oil.tres:94 | mine | playtest |

Yours:

### `data/quests/try_rats.tres`

| # | Now | Where | Who | Build |
|---|---|---|---|---|
| R11.150 | `Clear the rats out of the cellar.` | data/quests/try_rats.tres:9 | mine | playtest |
| R11.151 | `The cellar is quiet.` | data/quests/try_rats.tres:10 | mine | playtest |
| R11.152 | `the cellar under the ditch` | data/quests/try_rats.tres:12,25 | mine | playtest |
| R11.153 | `Rats in the cellar` | data/quests/try_rats.tres:19 | mine | playtest |
| R11.154 | `The barracks cook` | data/quests/try_rats.tres:21 | mine | playtest |
| R11.155 | `Three, the size of dogs. They have had the cheese. They are not to have the hams.` | data/quests/try_rats.tres:22 | mine | playtest |

Yours:

### `data/quests/try_rook.tres`

| # | Now | Where | Who | Build |
|---|---|---|---|---|
| R11.156 | `We let Rook go, and the notice came down unpaid.` | data/quests/try_rook.tres:10 | mine | playtest |
| R11.157 | `Wanted: Rook` | data/quests/try_rook.tres:15 | mine | playtest |
| R11.158 | `The night watch` | data/quests/try_rook.tres:17 | mine | playtest |
| R11.159 | `Took a week's wages to guard the gate, and then the gate. Keeps to the west end of the ditch.` | data/quests/try_rook.tres:18 | mine | playtest |
| R11.160 | `the sellsword Rook` | data/quests/try_rook.tres:21 | mine | playtest |
| R11.161 | `the west end of the ditch` | data/quests/try_rook.tres:22 | mine | playtest |

Yours:

### `data/skills/common/study.tres`

| # | Now | Where | Who | Build |
|---|---|---|---|---|
| R11.162 | `Take the measure of an enemy: their health, attributes, movement, what they resist, what they are weak to, and everything they can do. Study can also read battlefield objects and breakable props. Read it all on the character sheet, under C. What is learned lasts the battle.` | data/skills/common/study.tres:18 | mine | both |

Yours:

### `data/skills/cyrus/given/loose_knot.tres`

| # | Now | Where | Who | Build |
|---|---|---|---|---|
| R11.163 | `Loose Knot` | data/skills/cyrus/given/loose_knot.tres:16 | mine | playtest |
| R11.164 | `A knotted cord round an ankle, and a pull. Whoever it was comes nearer than they meant to.` | data/skills/cyrus/given/loose_knot.tres:17 | mine | playtest |

Yours:

### `data/skills/enemies/empower_the_bound.tres`

| # | Now | Where | Who | Build |
|---|---|---|---|---|
| R11.165 | `Hardened` | data/skills/enemies/empower_the_bound.tres:18 | mine | both |

Yours:

### `data/skills/enemies/erysichthon/feast.tres`

| # | Now | Where | Who | Build |
|---|---|---|---|---|
| R11.166 | `Its whole turn: it falls on everybody of the party, wherever they are on the field - each hit twice as hard as a Chomp, devouring 10 of their main stat and 30 of their maximum health, and the first item they have ready. Anybody under a quarter of their health whom that would not finish, it swallows whole instead.` | data/skills/enemies/erysichthon/feast.tres:28 | mine | both |

Yours:

### `data/skills/enemies/erysichthon/gate_devour.tres`

| # | Now | Where | Who | Build |
|---|---|---|---|---|
| R11.167 | `A spell cast within 20 tiles, in its sight, by somebody whose casting stat is below its own Self, it tears apart as it is cast and swallows: into its belly, where its caster cannot cast it again until the belly is torn open. It holds two; a third pushes the first back out. Not a spell out of a Gate Nade or any other item. Only ever a reaction - and it has three a round.` | data/skills/enemies/erysichthon/gate_devour.tres:22 | mine | both |

Yours:

### `data/skills/prometheus/spells/minor_forcefield.tres`

| # | Now | Where | Who | Build |
|---|---|---|---|---|
| R11.168 | `Allow the system to briefly automatically protect the user from one instance of minor elemental and physical damage.` | data/skills/prometheus/spells/minor_forcefield.tres:17 | recorded as yours (O), to confirm | both |

Yours:

### `data/subclasses/elemental_conductor.tres`

| # | Now | Where | Who | Build |
|---|---|---|---|---|
| R11.169 | `His fire and plasma spells leap from whoever they hit to one more of the other side within two tiles, for 50% of the damage.` | data/subclasses/elemental_conductor.tres:20 | mine | both |

Yours:
