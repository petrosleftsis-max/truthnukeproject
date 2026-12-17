# Directing a scene

How the Evergrove arc's sequences are made with what the game has: what each tool does, which one serves which moment of the arc,
and what to watch for. Built in the designer's Evergrove pass (2026-12-17, brief section 4: "Determine whether existing systems can be
extended rather than creating unnecessary parallel systems. Do not write the final narrative or dialogue for me."). Nothing here
decides what happens in Evergrove or says a word of it: every example line below is a placeholder. Every timing is a PROPOSAL, in the
ledger.

## What a scene is made of

There is no separate cutscene system. A scene is a **conversation file** (`dialogue/*.dialogue`, Dialogue Manager), and the `do`
lines in it direct the world while the words are said. That was already how Actors walked people about; this pass added what a scene
also needs to the same place, so one file holds a whole sequence and the conversation's own Skip, saving and network handling cover
it:

- **Actors** moves people (it did already: `walk`, `enter`, `exit`, `place`, `face`, `perform`), and now also directs how the scene
  is seen: the screen, the view, poses, the artist's animations, sounds, and waiting for the story to move on.
- **Campaign** sets flags, begins and ends quests, passes time, travels, starts fights and ends the game (it did already).
- **A MapChange** is how the place itself changes (batch 2, `docs/map_changes.md`), and **a performance** is how the people who live
  there play something out together (batch 3, `docs/creatures.md`). A conversation can wait for either.
- **A fight** has its own moments for words (Said In The Fight) and lets somebody fall by an animation of their own (Death
  Animation), alongside what it had: the opening and boss reveal cards, last words, the victory and defeat conversations.

## The commands

All are `do Actors.<command>(...)` lines in a conversation. "Waits" means the conversation holds until it is done; the `_behind`
forms start it and carry on. Names are what Actors already finds: a party member by their key, a node on the map by its name, a
waypoint, or in a fight somebody by the name they fight under or their creature's key. Where a tile is wanted, `x, y` works as
everywhere in Actors.

| Command | What it does | Waits | In a fight |
| --- | --- | --- | --- |
| `fade_out(seconds = 1.0, colour = "black")` | Covers the screen with a colour, over the world and the interface and under the conversation's balloon, so a line can be read over it. Any colour Godot knows by name or as `"#rrggbb"`. | yes | yes |
| `fade_in(seconds = 1.0)` | Takes the cover away. | yes | yes |
| `flash(colour = "white", seconds = 0.35)` | A flash of colour, as strong as the player's Flashes dial allows (Options, Comfort). | yes | yes |
| `bars(on = true, seconds = 0.5)` | Bars at the top and bottom of the screen, or `bars(false)` to take them away. | yes | yes |
| `freeze(on = true)` | Freezes the picture as it is, drained of most of its colour; `freeze(false)` lets it go. The world under it goes on. | no | yes |
| `look_at(where, y, zoom)` | Takes the view to somebody (and follows them), a waypoint or a tile, the party held meanwhile. `zoom` 0 keeps the zoom. | while it travels | yes |
| `look_back()` | Gives the view back to the player (the conversation's end does too). | no | yes |
| `shake(strength = 8.0)` | Shakes the view, as much as the player's Shake dial allows. | no | yes |
| `pose(who, animation)` | Plays one of their animations once (a looping one once round), then they stand as they did. | yes | yes |
| `pose_behind(who, animation)` | The same, carrying on at once. | no | yes |
| `stance(who, animation)` | They stand in that animation in place of their idle (kneeling, slumped) until `stance(who)` stands them up. | no | yes |
| `animate(player, animation)` | Plays an animation of the artist's own AnimationPlayer, found by its node name on the map (or the fight's ground). A looping one is started and not waited for. | yes | yes |
| `animate_behind(player, animation)` | The same, carrying on at once. | no | yes |
| `sound(what)` | Plays a sound: a SoundBank slot by its name, or a sound file of the game's by its path (`res://...` `.wav`, `.ogg`, `.mp3`). | no | yes |
| `vanish(who)` | Takes somebody from sight: somebody brought in for the scene is gone, anybody else hidden. | no | no |
| `wait_for_flag(flag)` | Holds the conversation until a flag is set (by a performance, a routine, a lever pulled). | yes | yes |
| `change_place()` | Asks every MapChange on the map at once whether it comes about, and waits while the view is held to watch it. Put it right after the flag that brings the change. | yes | no |

Already there, and still the way to do these: `walk`, `walk_behind`, `enter`, `exit`, `place`, `face` (people moving),
`perform` / `perform_behind` (a performance by name), `Campaign.set_flag`, `Campaign.watch_time_pass`, `Music.play` and
`Music.fade_out`, `Campaign.say_bubble`, `Pictures.open`, `Journal.present`, `QuickTime.start`, `Campaign.accept_encounter` (a fight a
conversation leads into), `Campaign.travel_to_map(map, entry)` and `Campaign.to_main_menu(...)`. A line with no speaker shows no name;
`[#noportrait]` shows no portrait; `[#bars]` brings bars in for that line alone.

## In a fight: words at moments, and deaths of their own

**Said In The Fight** (EncounterDefinition): a **Fight Dialogue** (a conversation file) and **Said At**, which of its titles is said
at which moment:

- `start`: before the first turn, after the opening card and any reveal;
- `round:<n>`: as round n begins;
- any cue the fight raises: `phase:<a boss's phase>`, `fell:<somebody's name>`, `broke:<a part>`, `belly:<name>`,
  `staggered:<name>`, `lunged:<name>`, `ate:<name>`, `swallowed`, `digested` and the rest (Combat's `cue`; SpawnDefinition's Arrives
  On Cue lists them);
- `won` and `lost`: as it ends, before the closing card and the result.

Each is said once a fight, at the next moment nothing is under way (a move or a turn over), so it never cuts into a blow. The fight
waits for it with the board and the buttons held, and the commands above direct the fight's own view and figures meanwhile. Nothing in
the words changes the fight, so a fight played again from its seed comes out the same. Several due at once are said in the order they
came. A title the file does not have is warned about and skipped. The encounter's Victory and Defeat Dialogues, played as the result
waits, direct the fight's view and figures the same way.

**Death Animation** (CombatantDefinition, Visual): the name of an animation in their Sprite Frames that they fall by, in place of the
usual fall. It plays through, holds its last frame and dims as the fallen do, and the fight waits for it (at most 15 seconds) before
anything is said or the fight ends. Empty, or no animation of that name: they fall as everybody does. The animation is the artist's to
make; nothing here makes or changes one.

Since this batch "fell:<name>" is raised for an enemy knocked out too, which is how the party fells nearly everybody. Before, it came
only for a death proper, so a spawn waiting on "fell:" for an ordinary enemy never came.

## The arc, moment by moment

Which tools serve each moment the brief names. What happens in each is the designer's.

- **Arriving.** A conversation started as the map opens (a DialogueInteractable the party walks into, or the map's entry), with
  `bars`, `look_at` the place, `walk`/`enter` and `look_back`; or a performance the inhabitants play as the party arrives
  (`docs/creatures.md`).
- **Hostile encounters.** An Inhabitant with a fight (`docs/creatures.md`): it watches, comes for the party, or talks first and its
  answer starts the fight. A placed fight's opening card and boss reveal are the encounter's Title Cards.
- **The chapel's reveal.** A performance (several routines of one name, played together, the view on them) or a conversation that
  directs it step by step: `fade_out`, `place` people, `fade_in`, `pose`, `animate` the artist's set piece, `sound`, `wait_for_flag`.
- **Erysichthon's warning.** Words in his fight (`start`, or `phase:<name>` as his phase turns), or a conversation before it that ends
  in `Campaign.accept_encounter`.
- **The place transformed.** A MapChange waiting on the flag the scene sets, `do Campaign.set_flag("...")` then
  `do Actors.change_place()`, so it comes about while the words wait and the view goes to it (`docs/map_changes.md`).
- **Growing hunger.** No clock: each stage is a MapChange (or an inhabitant's routine) waiting on what the party did - a flag, a quest
  step, a fight won - so nobody is punished for taking their time.
- **The grove's fight.** Its encounter's Said At on his phases, parts and cues (`phase:Famished`, `broke:<part>`, `belly:<name>`), and
  on rounds where a reminder is wanted.
- **Animal hunger in the fight.** His own moves already raise `ate:`, `swallowed`, `digested`, `lunged:`; words can hang on any of
  them.
- **Consuming himself as he is beaten.** His Death Animation (the artist's), and words on `fell:<his name>`; then the Victory Dialogue.
- **The freeze, and voices nobody names.** In the Victory Dialogue or in the `won` words: `freeze()`, lines with no speaker or a
  speaker shown as you choose and `[#noportrait]`, `fade_out`, then `Campaign.to_main_menu(...)` or travel on.
- **Ending the demo.** The encounter's Victory Ends The Run (its result offers only the title screen), or `Campaign.to_main_menu`
  from the last conversation.

## What happens when

- **Skipping.** The balloon's Skip runs every `do` line to the end of the scene and stops at the next choice. While it does, nothing
  of this waits: fades and bars are there at once, walks arrive at once, a pose is not waited for, an animation is put at its end. So a
  skipped scene leaves the world as the whole scene would have.
- **Input.** While a conversation is up the party is held (and in co-op every group); in a fight the board and the buttons are held
  while its words are said. `look_at` holds the view until `look_back`, or until the conversation ends, whichever comes first, and
  lets go of only its own shot: a change of the place or a performance shown meanwhile keeps the view.
- **Changing scene.** Travelling, a fight starting or ending, or the title screen puts the screen's fade, bars and freeze away.
- **Saving and loading.** A conversation is not saved halfway; what it did is in the flags. Set a scene's "seen" flag where playing it
  again would be wrong (usually at its end), so a game loaded before that plays it again from the start and one loaded after does not.
  A fight's words are counted per fight and a fight restarts from its beginning after a load.
- **Played once, or again.** A DialogueInteractable's conditions, a performance's Done Flag (once ever), a MapChange by flag (comes
  about once and stays), a fight's moments (once a fight).
- **Over a network.** The host plays a conversation and the joiner reads it in its mirror. On a map everything a scene shows is done
  on the joiner's map too - the screen, the view (each machine's its own, let go when the conversation ends there), poses, animations,
  sounds - and `walk`, `perform` and the rest as before. In a fight the host says the words and its fight waits; the joiner's fight
  does not, so there only the screen and the sounds follow the host's words, never its figures or its view. Catching up says nothing.
  The encounter's closing words play on each machine, as they did, and each directs its own.

## Limits

- `walk`, `enter`, `exit`, `place`, `face`, `vanish` and `change_place` are for maps; a fight's figures move, fall and leave by the
  fight's own rules, and in a fight's words those commands are warned about and do nothing.
- The frozen picture is taken from what is on the screen, without the conversation's balloon: with no window (the tests) there is no
  picture and it does not wait for one.
- A sound of the artist's or the composer's that is not in the game's files cannot be played: it has to be in the project first.
- `scenes` (`tests/scenes_test_driver.gd`) covers every command, skipping, the network's part and a fight's words and deaths of their
  own; watching a real scene in a window is still a manual check.
