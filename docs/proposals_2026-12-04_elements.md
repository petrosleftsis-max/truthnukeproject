# Elements, conditions and weather - proposals, 2026-12-04

The designer asked for every rule there is on elements, conditions and the weather, and what is missing; these are the gaps written
up to choose from, water first (the cistern, map 2 of `docs/dungeon_demo_beat_chart.md`). **All of it is answered: 1.1, 1.2, 1.5 and 1.6 were
built on 2026-12-07, and the rest of what the designer picked on 2026-12-10 (below).** The proposals are kept as they were written.

## The designer's answers of 2026-12-10, and what was built

First, above the numbers: "Since lightning is plasma, then move the properties of lightning onto plasma. Wind's upgrade element shall be
Pressure. Each upgraded element now has their own conditions as well. Their damage is of their element... They cannot be stacked with
their previous versions." Built (Combat "The upgraded conditions", suite `upgraded`):

| Base | Upgraded | Condition | What it does |
|---|---|---|---|
| Fire, Burn | Plasma | Ionized | A stronger DOT, and their movement is doubled |
| Water, Frozen | Ice | Glaciated | As Frozen; pushed or pulled, they slide until something stops them and take shoving damage from it |
| Wind, Windswept | Pressure | Buffeted | Whoever inflicts it picks one of eight ways; they are moved 5 tiles that way at the start of each of their turns, and what stops them hurts them |
| Earth, Crystallised | Metal | Sealed | As Crystallised, and their range is 1 tile |
| Poison, Poisoned | Acid | Corroded | As Poisoned, and less Defense |

- 1.4 built: "Soaked increases ice damage taken by 25% and doubles the duration of any frozen and glaciated applied to a soaked target".
- 1.7 built ("Correct"). 1.8 built ("Sounds cool"): a Sluice node, its water seen going down. 2.1, 2.2, 2.3 and 5.5: no.
- 2.4 built, changed: a wind or pressure attack touching fire sets its whole area burning; fire goes the way a strong wind blows; out of a
  fight it spreads every 10 seconds, and Water Spike puts it out with the flames joined to it within 3 tiles.
- 2.5 built ("Sure"): the TileSet's Burns. 2.6: Corroded's numbers, picked on 2026-12-11 (below).
- 3.1 built, changed: Element Up is a secondary action of Prometheus's through the Gate of Hermes, and there is a potion of it. 3.3: metal moves
  suggested in chat. 3.4: when a whole chapter is finished.
- 4.1 and 3.2 are the conditions above. 4.2 and 5.1: Chapter III or later. 5.2: if an eclipse comes up in the story.
- 5.3 (half duration), 5.4 ("Double the tiles") and 5.6 built. Section 6, all of it, and section 7 built (suites `fire`, `mapelements`; the try-it
  stage "The Elements" on the title screen).

### Corroded's numbers (2.6), picked, and the metal moves (3.3), one picked

The designer, 2026-12-11: "I like the new suggested corroded values, go ahead. do caltrops too, they can co exist with other zones like
elemental ones". So Corroded takes a quarter of their Defense off and Deeply Corroded two fifths, and Cyrus has Caltrops (below). The other
four metal moves are still suggestions of mine; none of them is in the game.

**Corroded.** Damage is taken times 40 / (40 + Defense), so less Defense does less than it sounds:

| Defense taken off | At Defense 15 | At 26 | At 36 |
|---|---|---|---|
| 10% (Corroded before) | +3% damage | +4% | +5% |
| 20% (Deeply Corroded before) | +6% | +9% | +10% |
| **25% (Corroded now)** | +7% | +11% | +13% |
| **40% (Deeply Corroded now)** | +12% | +19% | +23% |

It ticks for as much as Poisoned (0.2 to 0.25 of the user's power), three turns from an ordinary move and five from Corrosive Round,
so the Defense is what sets it apart from Poisoned and the party wants to hit hard while it lasts.

**Caltrops** (`data/skills/cyrus/caltrops.tres`; suites `caltrops` and `aimed`). Cyrus's, a secondary action, from level 8: strewn on a tile up to
five away and the four round it, for three of his turns. Each step onto them is metal damage at 0.3 of his, to friend and foe, but nobody
flying; standing on them does nothing, and being shoved over them neither. One patch at a time: a second takes up the first. They lie beside
fire, grease and whatever else is there, and each does its own. Everything here but that they exist and sit beside other zones is mine.

- **Wherever somebody can stand** (the designer, the same day: "any walkable area should be able to have caltrops on it"): raised ground and
  the tops of barrels too, never walls or deep water. A barrel still has to be climbed ("you still need to somehow climb the barrels").
- **What breaks takes them with it** ("if for example there are caltrops on a barrel and then enfina breaks it, then in this example she takes
  the damage but then destroys the caltrops on the same tile as the barrel she just destroyed"). The rest of the patch stays. Going through it,
  on foot or charging, she treads on them first; breaking it from beside it or from afar, nobody is hurt by them (that last is my reading).
  A Breakthrough over caltrops on the floor treads on them as well, and its prompt says how much.
- **Outside a fight** ("Allow cyrus to pick up his caltrops outside of combat"): strewn from the moves panel as a trap is aimed, they lie
  there until he picks them up with the interact key, near them, or leaves the map. He has the one lot: until then the move is greyed. A
  guard who walks onto them stops for 8 seconds to pull them out, seeing nothing, and his cry turns whoever is within 4 tiles; he does it
  once. A fight on that map's own ground has them lying there, and what still lies when it is won is there to be picked up. All but the picking up is mine.

**Metal moves still to pick** (Sealed: they cannot move or, since 25 December, be moved, and their range is 1):

- **Shackle**, Enfina's: a thrown chain, a Physical contest, Sealed for a turn.
- **Scrap Shot**, Cyrus's: a cone three tiles long, close to; metal damage, Sealed on a failed contest.
- **Lodestone**, Prometheus's, through Pandora: everybody within three tiles of a point is pulled two tiles to it, whoever wears metal further.
- **Quicksilver**, Prometheus's: a patch dear to cross; whoever ends a turn in it is Sealed.

### The drain, further: picked and built

The designer, 2026-12-10: "ways to take the drain further: i like all, but make 1, 2, 8 and 9 a choice, rather than something every water being
drained does". All nine are built (suite `sluice`; every number PROPOSAL). The four choices are on the Sluice node, under **The Drain, Further**:

| | What | Where to set it |
| --- | --- | --- |
| D1, a choice | **What the water hid.** Whatever can be used and stands under the water is out of sight and reach until the water leaves its tile | Hides What Is Under |
| D2, a choice | **The water goes somewhere.** Another Sluice floods as this one empties, and the other way round. Fires there go out; a guard posted there stands on the nearest dry ground | Flows Into, leading to the other Sluice, which needs no flag |
| D3 | **The lever in a fight**, on the map's own ground: Pull Lever, a secondary action for whoever of the party is beside it. Half the water goes at the top of each of the next two rounds, and whoever is wading is drawn a tile towards the drain. Let in again, it carries whoever stands where it is deep to dry ground, soaked | Nothing: every lever on the map |
| D4 | **Guards hear it**, eight tiles off, and a pool gone dry is out of place: one comes to look | Nothing |
| D5 | **The view goes there** when the water is out of sight, for four seconds, then to where it comes up again; any press comes back | Nothing |
| D6 | **The floor is wet** for a minute (three rounds in a fight): wet prints, fire half as long, and ice freezes it, with nothing under it to fall into | Nothing |
| D7 | **A line on the walls**, with weed, as high as the water stood | Nothing |
| D8, a choice | **Things carried along**: leaves and planks to the drain, the last of it in a whirl, fish left flapping | Things Afloat, Fish Left |
| D9, a choice | **A grate** at the deepest place, with a gurgle and a drip | Grate |

A lever that can be pulled back has **Toggles Flag** ticked, on the lever. Pictures go in `art/fx/sluice/` (`grate.png`, `leaf.png`, `plank.png`,
`fish.png`, and `lever.png` for a fight's lever: two drawings side by side, up and down) and `art/terrain/depth/waterline.png`. Sounds are the
sound bank's Sluice, Lever, Gurgle and Drip. To try it: the Elements stage's cistern has all four ticked, and a second fight, by the lever.

## What there is now, in short

- **Thirteen kinds of damage:** five base elements (Fire, Water, Wind, Earth, Poison), each with an upgraded form that is an element
  of its own (Plasma, Ice, Lightning, Metal, Acid), and three that are nobody's (Physical, Psychic, Idol). A creature's resistance
  to each is a percentage; that is the one rule all of them share.
- **Where elements meet:** fire sets Grease alight; rain puts fire on the ground out twice as fast; the Soaked take 25% more from
  ice and lightning. Nothing else: no thawing, no putting out, no spreading.
- **The base elements' conditions:** Burn (fire), Frozen (water, ticking as water), Windswept, Crystallised, Poisoned, and Corroded
  for acid. The upgraded ones have none, and nothing raises an element any more (Element Up is in `data/skills/unused/`).
- **Metal:** no move deals it, nothing resists it. **Psychic and Idol:** nobody resists either or is weak to either.
- **The weather** (out of doors only; indoors and underground have none): rain soaks, a strong wind carries shots and blows fliers,
  deep snow doubles a step, a thunderstorm's lightning strikes high ground and metal, heat lengthens Burn, cold lengthens Frozen,
  thick weather hides. Ash, haze, overcast, aurora, rainbow and eclipse are only looked at. On a map it only changes how guards
  hear, see and follow prints.
- **Water:** in a fight a tile seen over and not walked on, like a railing; on a map, wading is drawn and does nothing.

## 1. Water

**The designer's answers, 2026-12-07** (built the same day, Combat "Water", suite `water`; every number still PROPOSAL):
- 1.1 built: "Do, we'll look into swimming after the first playable dungeon is done". The TileSet's Water is layer 8; the old water tiles are deep, and
  a paler placeholder (the water tile's alternative 1) is shallow. A WaterPatch in a fight's terrain is water too (shallow, or deep when it
  says so), iced over for the fight when the season has it frozen.
- 1.2 built, changed: "Soak somebody the moment they come in contact, not just start or end their turn there" - after every step,
  move and turn start, as well as at a turn's start and end.
- 1.3 not to be built: "Don't let them soak".
- 1.4 set aside: "ignore 1.4 for now" (an earlier answer had Soaked doubling Frozen's movement loss and damage instead).
- 1.5 built, changed: "Yes but instead it affects the entire body of water" - every water tile joined side by side, not 3 tiles.
- 1.6 built: "Yes this is good too".
- 1.7 and 1.8, and sections 2 to 7: answered on 2026-12-10, above.

1.1 **Shallow and deep water.** A TileSet custom data, **Water** (0 none, 1 shallow, 2 deep). Shallow is walked through at two
movement a step (as deep snow is; a flier pays one). Deep is as water is now: not walked on, seen over, swum by nobody yet.
1.2 **Wading soaks.** Whoever starts or ends a turn in shallow water is Soaked, indoors too - the rain's rule, from the ground.
1.3 **Water soaks.** Alithia's water moves (River Flow, Glacial Tide, Frozen River, Water Spike) put Soaked on whoever they hit.
1.4 **Soaked keeps fire off.** Fire does 25% less to the Soaked, and Burn put on them lasts half as long (rounded up).
1.5 **Lightning runs through water.** A lightning blow on somebody standing in water hits everybody else in the same stretch of water
within 3 tiles for 50% of it, whichever side - the reason to drain the cistern, or to lure the gnawers into it.
1.6 **Ice freezes water.** An ice move (or one putting on Frozen) landing on water freezes those tiles for 3 rounds: walked on at
one a step, deep water too; whoever wades there when it freezes is Frozen. Thawed by fire at once.
1.7 **Fire goes out on water.** Fire on the ground is never laid on water tiles, and a Grease on water does not catch.
1.8 **The sluice** (the cistern's choice): a lever object that drains water tiles to floor by a flag, on the map and in its fight
(needs the map-changes-with-a-flag piece, built 2026-12-04, below).

## 2. When elements meet

2.1 **Fire thaws.** Fire on the Frozen ends Frozen, for everybody (today only Enfina's own Burn thaws her).
2.2 **Water and ice put out fire.** Water or ice on the Burning ends Burn.
2.3 **Never Burning and Frozen at once.** Whichever comes second takes the other off.
2.4 **Wind fans fire.** A wind move over fire on the ground spreads it one tile on, away from the caster; in a strong wind, fire on
the ground creeps one tile down the wind each round.
2.5 **Fire spreads to what burns.** A TileSet custom data **Burns** (grass, dry wood, the sacred trees' ground): fire on the ground
spreads onto touching tiles that burn, once a round, and leaves them burnt out (they do not burn twice).
2.6 **Acid eats armour.** Corroded takes twice the Defence from whoever wears heavy armour.

## 3. The upgraded elements

3.1 **Raising comes back.** Element Up back in Prometheus's kit (where it was), or Overcharge raising the element as one of its
choices. Without one of them, the upgraded elements exist only on the moves written with them.
3.2 **A condition each** (the base ones stay as they are, but Frozen moves - see 4.1):

| Upgraded | Condition | What it does |
|---|---|---|
| Ice | Frozen | As Frozen is now, ticking as ice (so the Soaked take more of it) |
| Lightning | Shocked | No reactions until their next turn; Soaked, they lose that turn instead |
| Plasma | Seared | Burn's tick and -10% Defence; water does not put it out |
| Metal | Lacerated | A physical tick of 2-4, and 25% less healing, 3 turns |
| Acid | Corroded | As now |

3.3 **Metal is dealt.** Prometheus's Earth spells raised (3.1), Stone Edge raised, and one Chapter I enemy with a metal blow (a
golem's, or a sellsword's flail).
3.4 **Everybody has something.** A pass over the 23 enemies so each element has at least one creature that resists it and one weak
to it in Chapter I: mindless things (the golem, the bound beast) resist Psychic; the Bound and illusions are weak to Idol.

## 4. Conditions

4.1 **Frozen is Ice's.** Frozen ticks as ice and is put on by ice moves; water puts on **Chilled** (-1 movement, 2 turns; Chilled
again, or Soaked, it becomes Frozen). So water slows, and water then ice freezes.
4.2 **Choking Ash comes back.** Put on by falling ash (5.1), and by an ash creature's breath when there is one. Unbowed VI already
guards against it.

## 5. The weather

5.1 **Ash falling.** Whoever starts a turn under heavy ash is Choking Ash (-15 accuracy, a turn).
5.2 **An eclipse darkens.** While it is darkest, around noon, open ground counts as Dim for the light's rules (hiding, Kindled Faith,
Silhouette).
5.3 **Wet ground.** After rain, fire on open ground lasts a round less even when it has stopped raining.
5.4 **Frost underfoot.** On frosty or frozen ground a shove goes one tile further.
5.5 **Heat and cold both ways.** Heat makes Frozen a turn shorter as well as Burn longer; cold makes Burn a turn shorter as well as
Frozen longer.
5.6 **Weather indoors.** A place says what it is like (MapSetup and AmbientArea: **Climate** - None, Hot, Cold, Damp): a furnace
is Hot, an ice cave Cold, a cistern Damp (Soaked lasts longer, fire on the ground a round less). Indoors there is no sky, but the
heat and cold rules work there too.

## 6. On a map

6.1 **Elements at things.** Fire at an unlit lamp lights it; water at a lit one puts it out (a guard relights it, as a snuffed torch);
ice at a WaterPatch freezes it to walk on (the frozen pond's way, `set_tile_opened`); lightning at a Sensor switches it off a while.
6.2 **Wading leaves wet prints**, as mud does, for guards to follow.
6.3 **Deep snow slows the party** on a map (to 70%), as it slows a step in a fight.

## 7. Showing it

7.1 A glossary page for the elements: what each is, who resists it, and what it does when it meets another.
7.2 The aim preview already names the weather that changes a move (built 2026-12-04); each rule chosen here would add its line.

## Questions for the designer

1. Which of the above, by number?
2. 4.1 (Frozen to Ice, Chilled for water) changes Alithia's water spells: keep her spells freezing as they do, or slowing first?
3. 3.1: Element Up back as a skill, or folded into Overcharge?
