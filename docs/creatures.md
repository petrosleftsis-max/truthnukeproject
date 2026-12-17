# Who lives in a place: routines, inhabitants and performances

Built 2026-12-17 for the Evergrove pass (brief section 3). Every number, word and default here is a PROPOSAL. Nothing in it decides how
the Unordained behave or where anybody stands: it gives you the parts to say that yourself, in the editor. Suite: `routines`.

## What there is, and what to reach for

| You want | Use |
| --- | --- |
| Somebody who goes about the place: walks somewhere, stops, prays, sweeps, talks to themselves, goes in at a door | an **Inhabitant** with a **Routine** (new) |
| The same somebody to be friendly, wary or dangerous, and to change with the story | the Inhabitant's **Disposition**, Hostile With Flag, Peaceful With Flag (new) |
| A scene played out by several of them, once (the chapel's reenactment) | a **performance**: Routines sharing a Performance name (new) |
| A guard who keeps a routine rather than walking waypoints | a **Routine** under the Guard (new) |
| A fight that wanders and comes for the party | a **Roamer** (as before) |
| A fight that stands still until met | an **EncounterInteractable** (as before) |
| Somebody to talk to who never moves | a **DialogueInteractable** (as before) |
| Two people trading a rumour as the party passes | an **Overheard**, or a **GuardChat** on a watched map (as before) |
| Somebody here only by day, or at home after dark | an **Hours** under them (as before), or a routine's own Hours (new) |
| Birds, rats, a cat, grass, chatter | **MapLife** (as before) |
| A scripted walk in a conversation | `do Actors.walk(...)` and the rest (as before); an Inhabitant answers to its node's name, and afterwards goes back to its routine |
| Something said when looked at | a **TalkingThing** (as before) |
| A place that changes after the chapel | a **MapChange** (`docs/map_changes.md`) |

Everything new is built on what was there: an Inhabitant is a placed fight (EncounterInteractable), so beating it, asking first, an
ambush move from the map and the flags a won fight leaves all work as they do for a Roamer; it walks by the map's routes (`Actors.route`);
its lines are bubbles (`SpeechBubbles.say_over`); a performance takes the view with the camera shots a MapChange uses (`ViewShots`).

## 1. Placing somebody

Add an **Inhabitant** to the map (its icon is the character one). Its fields:

- **Combatant Key** - who they look like, from the combatant database. Empty: the first foe of its Encounter. With neither, a placeholder
  is drawn in code (a body and a head, blue when peaceful, grey when neutral, red when hostile) until there is art.
- **Disposition** - Peaceful, Neutral or Hostile.
- **Hostile With Flag** - hostile once this flag is set. **Peaceful With Flag** - peaceful once this one is, over everything else.
- **Struck Starts Fight** - on (as for any placed fight), a move from the map at them (an ambush, a spell aimed there) starts their fight
  whatever their disposition; off, only once they are hostile.
- **Encounter** (and the rest of the Fight group it shares with every placed fight) - the fight it is. **Dialogue** under "Asking First"
  is asked before it, as for any placed fight.
- **Talk**, **Talk Title** - the conversation the interact key starts while they are not hostile. A conversation can lead into the fight
  with `do Campaign.accept_encounter()`.
- **Noticing the party** - see section 5.
- **Walking** - Walk Speed and Run Speed, in tiles a second.

The interact key says **Talk** or **Fight**, by disposition: hostile with an encounter, Fight; otherwise Talk, if there is anything to
say. A peaceful one with nothing to say offers nothing. Beaten, they are gone for good, as any placed fight.

Their poses are animations in their own SpriteFrames: a step's Pose "pray" plays the animation "pray" if they have one, and idle if not.
So the artist can add a pose later and every step naming it starts using it.

## 2. Giving them a routine

Put a **Routine** under them, and **RoutineSteps** under the Routine, in order. Each step is a place (where the step stands) and what
is done there. In the editor the steps are numbered and the way between them drawn.

A step's fields:

- **Go Here** - walk to where the step stands first (off: do it wherever they are). **Pace** - how fast, as a share of their walking.
- **Face** - something placed they turn to (an altar, another inhabitant); **Faces The Party** - the party's leader instead.
- **Pose** - an animation held while they are here.
- **Says** - a line in a bubble as they arrive.
- **Sets Flag** - set as they arrive.
- **Uses** - a StealthDoor (opened or shut), a Lamp or LightSource (lit or put out), an AnimationPlayer (plays **Use Animation**), or
  anything with a `used_by_routine(who, on)` method. **Use As**: On, Off or Toggle.
- **Sound Slot** (a sound bank slot) or **Sound** - played where they stand.
- **Starts Fight** - their fight begins as they arrive, as if they had met the party (no asking first).
- **Out Of Sight Here** - out of sight while at this step (gone in at a door), back as they set off for the next.
- **Heard Flag**, **Heard Within Tiles** - see section 4.
- **Seconds** - how long they stay, once there and once anything they wait for has come about.
- **Waits For Flag**, **Meets** - see section 3.
- **Only With Flag**, **Only Without Flag** - the step is skipped unless (or once) the flag is set.

A Routine's own fields:

- **When**: By Flag, By Clue, By Fight, By Quest (all that are filled in), **Until Flag**, and **Hours** (the parts of the day it is
  followed in). Nothing filled in: always.
- **Loops** - round and round; off, once through, and they stay at the last step.
- **Performance**, **Holds The Party**, **Done Flag** - section 6.

**Several routines under one somebody:** the first whose When holds is followed. Put the story's later routines first: after the
chapel (By Flag "chapel_seen") above the everyday one (nothing filled in). The choice is asked four times a second, so the moment a flag
is set they turn to the routine waiting on it, from its first step. Nothing is saved but the flags: coming back to the map, they start
the routine the flags choose from its first step.

**Home at night:** a routine with only At Night ticked in its Hours, whose last step is at their door with Out Of Sight Here. (An Hours
node under them still works as before: away, they stand at its Elsewhere, or are not there at all, and their routines wait.)

## 3. Meeting, and waiting

- **Meets** - a meeting's name. At a step with one, they wait until everybody whose routine has a step of that name is at theirs, then
  all go on together. Three Unordained gathering at the altar from three corners of the village is three routines with a step each meeting
  "altar".
- **Waits For Flag** - they wait at the step, posed, until the flag is set (a bell rung, a door opened, a conversation over).

## 4. Overheard

A step's **Heard Flag** is set when its line is said with the party's leader within **Heard Within Tiles** of them (0: anywhere). Use it
for what the party learns by listening, and have a quest, a clue or a MapChange wait on it. For two people trading lines as the party
passes, Overheard and GuardChat are still there.

## 5. Noticing the party

**On Noticing** says what they do on seeing the party (within **Notices Tiles**, with no wall across the line):

| On Noticing | What they do |
| --- | --- |
| Automatic | by disposition: peaceful carries on, neutral watches, hostile with an encounter comes for them (without one, watches) |
| Nothing | carries on |
| Watches | stops, turns to them and watches until they have been out of sight **Gives Up Seconds** |
| Greets | says its **Noticing Line** and carries on |
| Flees | runs from them, and watches them from there |
| Comes For | runs at them; the fight begins as they reach the party (**Meets Within** tiles) |

**Noticing Line** is said once each time they notice the party. **Calls Others Tiles** - coming for the party, the others within this
many tiles who would come for them too are called. On a watched (stealth) map nobody but the guards comes for the party; an inhabitant
that would, watches.

## 6. Performances

A scene several of them play out once - the reenactment in the chapel - is a **performance**: give each performer a Routine with the same
**Performance** name and the steps of their part. It begins

- once its When holds (By Flag "chapel_entered", say), or
- from a conversation: `do Actors.perform("reenactment")`, which waits until it is over before the next line.

All its routines begin together, and come before any other routine of theirs while it plays. **Holds The Party** (on by default) holds the
party and everybody not in it, and the view goes to the performers and follows them, until it is over. When the last of them has ended, its
**Done Flag** is set ("performed:<name>" if left empty): it is never played again, and anything can wait on that flag. Meetings, flags
waited for, poses, lines, doors, lamps and sounds all work inside one. A step that Starts Fight ends it there and the fight begins
(Erysichthon's grove, say, after its last words). Somebody taken off the map in the middle of one (a MapChange) is not waited for; leaving
the map in the middle of one sets nothing, and it plays from the start next time.

What this does not do is direct a camera shot by shot, fade, letterbox or freeze: those are the cutscene tools still to come
(`docs/evergrove_pass.md`, batch 4), and a performance will be able to use them.

## 7. Guards with a routine

A Routine under a **Guard** is his beat in place of his patrol's waypoints. The watch's suspicions, searches and errands still take him
off it, and he comes back to the step he was at. His beat as the watch draws it and reads it (learning a route) is where his steps
stand. A guard in a performance plays it through whatever else is happening.

## 8. Placeholders and the artist

With no Combatant Key and no encounter, an inhabitant is drawn in code by disposition. With a key whose creature has no art yet, the
creature's own placeholder is drawn. Poses are animation names in the creature's SpriteFrames; a missing pose shows idle, so nothing
waits on art. Nothing here touches `art/`.

## 9. What it cannot do yet

- Over a network each machine walks its own inhabitants: the flags they set and the fights they begin are the host's, so the story
  agrees, but two players may see somebody at different points of their routine.
- A routine is walked on the map's routes for somebody one tile big: no climbing, no squeezing, nothing for big creatures.
- Inhabitants do not stop for the party standing in their way.
- Nothing is saved part way through a routine: a map come back to starts each routine from its first step.
- A guard's routine is followed only while he patrols, and a guard has no Out Of Sight Here or Starts Fight (the watch's catch begins
  his fights).
