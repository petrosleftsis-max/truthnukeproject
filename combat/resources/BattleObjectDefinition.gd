@tool
@icon("res://art/editor_icons/battle_object.svg")
extends CombatantDefinition
class_name BattleObjectDefinition
## Something on the battlefield that is not anybody: a bell to ring, a pillar to
## bring down on a boss, a chandelier to drop. Saved in res://data/objects/ and
## placed in a fight like any combatant, on any side - it belongs to nobody.
##
## It takes no turns and is not counted when deciding who has won. It stands in
## the way and blocks sight the way a body of its size does. The party can Use
## it from beside it (the Interact skill, offered to everybody while there is
## something to use), and can break it if it is Breakable. Either sets it off:
## what is under "Set off" happens - a boss's stagger bar filling, a blast around
## it - and once its uses are spent it is gone.
##
## Its Max Hp, Size, look (Visual) and Glossary Text are the ones above; the
## rest of what a combatant has means nothing to it.

@export_group("The object")
## The party can Use it from beside it.
@export var interactable: bool = true
## Times it can be Used before it is spent. 0 is as often as you like.
@export_range(0, 10, 1) var uses: int = 1
## Hits hurt it, and it is set off when it breaks. Otherwise they do nothing.
@export var breakable: bool = false
## The Physical somebody needs to burst straight through it by walking into it, as Enfina burning does (Burn Through), or by
## charging into it (Breakthrough, burning or not; Combat.physical_to_burst): a Sacred Tree's is her Physical at level 25 (the designer, 2026-12-07). 0
## for anybody. A barrel of the map has its own, the TileSet's Physical.
@export_range(0, 85, 1) var physical_to_burst: int = 0
## A breakable wall (BreakableWall, data/objects/breakable_wall.tres): only a
## spell, an item, or a move of somebody who Breaks Walls (Enfina) hurts it
## (Combat.breaks_wall). Broken in a fight on a map, it stays down there.
@export var wall: bool = false
## Independent of sight and collision. Existing walls retain their restriction.
@export var reinforced := false
## Using it turns it into this instead of setting it off - a carcass that a
## Use taints. Empty: Using it sets it off, as above.
@export var used_becomes: BattleObjectDefinition
## Called up by somebody (a SUMMON effect): it fades after this many of their
## turns, never having been there - Illusory Cover. 0 for for good.
@export_range(0, 20, 1) var lasts_turns: int = 0
## It is not there at all - an illusion, as an image is (Combat "Images"): to
## the other side's mind it blocks sight and is cover, and they plan around it;
## what actually happens goes straight through it, blasts and shots alike, and
## nothing hits it. Illusory Cover.
@export var illusion: bool = false

@export_group("Light")
## An illusion with Wall ticked stops light as a real wall does, for both sides (Phantom Wall).
@export var illusion_stops_light: bool = false

@export_group("Food")
## Eaten by whoever eats food on the map (CombatantDefinition.eats) once they
## are near enough: gone, and it does what is below to them.
@export var edible: bool = false
## A real meal: it heals them (their Meal Heals), grows back what grows back
## when they eat, and does their Fed Effects. Off for bait.
@export var nourishing: bool = true
## Hurts whoever eats it, before defence and resistance.
@export_range(0, 999, 1, "or_greater") var eaten_damage: int = 0
@export var eaten_damage_type: Damage.Type = Damage.Type.POISON
@export var eaten_condition: ConditionDefinition
## How many of their turns that lasts - 0 for the condition's own length.
## Tainted Carrion's Poisoned is held at 3, where it was before Poisoned's own
## went to 5 (the condition proposal of 2026-10-25 leaves enemy mechanics be).
@export_range(0, 20) var eaten_condition_turns: int = 0
## Added to their stagger bar, if they have one.
@export_range(0.0, 500.0, 1.0, "or_greater") var eaten_stagger: float = 0.0
## A part of theirs it breaks from the inside, by name ("Belly Hole").
@export var eaten_breaks: String = ""
## Fed on, a bite at a time: a blow of somebody who Feeds With that skill (CombatantDefinition.feeds_with) can go at it
## instead of anybody, and what the blow takes off it they eat - healed by as much, and into their belly (Combat
## "Devouring"). It needs Breakable, for the blow to take anything. Demeter's sacred trees, for Erysichthon.
@export var fed_on: bool = false

@export_group("Broken")
## What it leaves where it stood once it is broken, whoever breaks it and however: another thing on the map, by key - a Sacred
## Tree's Rotten Fruit (Combat "Thrown to be eaten"). Empty: nothing.
@export var drops: String = ""

@export_group("Coming late")
## Into the log as it comes into a fight under way (SpawnDefinition's Arrives On Cue and the rest), said once however many come
## together. Empty: that it joins the fight.
@export var arrives_line: String = ""

@export_group("Hack")
## Has to be hacked to be Used (Hacking) - by somebody who can hack. Failing,
## with Sets Off, it goes off on the party instead (Backfire Hits).
@export var hack: HackDefinition
@export var backfire_hits: HazardDefinition.Hits = HazardDefinition.Hits.THE_PARTY

@export_group("Thrown")
## Whether somebody who throws things can pick it up and hurl it (PassiveDefinition.throws_things).
@export var can_be_thrown: bool = false

@export_subgroup("Moved (Trial)")
## Only in a fight with Things Trial on (EncounterDefinition; combat/ThingsTrial.gd, docs/throwing_trial.md). The Physical it takes
## to pick this up and throw it, and what the winds that move things go by. Its own number: nothing to do with its health or with
## Physical To Burst, and there is no highest. 0: it is fixed where it stands.
@export_range(0, 1000, 1, "or_greater") var physical_to_move: int = 0
## Thrown into somebody, it hurts them by the thrower's Physical times this, with nothing of their weapon's: by what it is made of,
## its shape, its weight and what is dangerous on it. A heavy pillow little, a light spiked ball a lot.
@export_range(0.0, 10.0, 0.05, "or_greater") var throw_damage_modifier: float = 0.0
## Whole where it lands when it is thrown. Off: it breaks there, and what it does when it breaks happens there.
@export var survives_impact: bool = false
## Broken, by a throw or anything else, it leaves the ground within Costly Radius of it as dear to cross as it made it, for this many
## rounds (Tar Cauldron). 0: the ground is as it was.
@export_range(0, 20, 1) var spill_rounds: int = 0
## What a player reads lies there then: "Tar".
@export var spill_name: String = ""

@export_subgroup("Thrown To Be Eaten")
## Used, it is picked up and thrown, all for the one action Use costs, at somebody of the other side who Eats What Is Thrown
## (CombatantDefinition) - Erysichthon, who swallows it whole. This says how far it goes (Max Range), over what (Respects
## Blocking), and how it looks and sounds on the way; what it does to whoever eats it is below, whatever the thrower. It never
## misses, is no spell and no item, and is gone once it is eaten (Combat "Thrown to be eaten"). Empty: it is not thrown.
@export var thrown_as: SkillDefinition
## Off their health, before resistance. Their Defense is no help: it is inside them.
@export_range(0, 999, 1, "or_greater") var swallowed_damage: int = 0
@export var swallowed_damage_type: Damage.Type = Damage.Type.POISON
## Straight off the health of their belly, if it is holding anything (Combat "Devouring"), and none of it off theirs. Nothing
## softens it or adds to it.
@export_range(0, 999, 1, "or_greater") var swallowed_belly_damage: int = 0
## Added to their stagger bar, if they have one - with what a belly it tears open adds.
@export_range(0.0, 500.0, 1.0, "or_greater") var swallowed_stagger: float = 0.0

@export_group("Lying on the ground")
## An item lying there, by key (data/items/). Used, it is whoever picked it up's to use there and then or to keep ready for later,
## all for the one action (Combat "Lying on the ground"). One that a fight puts down itself (a belly's prize, something put down
## to make room) is made from data/objects/lying_item.tres, its name and picture the item's. Empty: this is not an item.
@export var lying_item: String = ""

@export_group("Set off")
## Into the log: "The bell tolls."
@export var set_off_line: String = ""
## Added to the stagger bar of every boss on the field.
@export_range(0.0, 500.0, 1.0, "or_greater") var stagger: float = 0.0
## Tiles out from it, as a diamond. 0 is no blast.
@export_range(0, 10, 1) var blast_radius: int = 0
## Before defence and resistance, the way an item's power is.
@export_range(0, 999, 1, "or_greater") var blast_damage: int = 0
@export var blast_damage_type: Damage.Type = Damage.Type.PHYSICAL
@export var blast_condition: ConditionDefinition
@export var blast_hits: HazardDefinition.Hits = HazardDefinition.Hits.EVERYONE
## Those it catches are thrown this many tiles straight away from it (Gale Urn). 0: stays
## where they are. Blast Radius is how far it catches them.
@export_range(0, 10, 1) var blast_push: int = 0
## What each of them takes if that throw ends against something solid or somebody -
## who takes it too - before defence and resistance, of Blast Damage Type.
@export_range(0, 999, 1, "or_greater") var blast_collision_damage: int = 0

@export_group("The ground around it")
## While it stands, every step within this many tiles of it costs twice (Tar Cauldron).
## 0: nothing. Break it, if it is Breakable, and the ground is as it was.
@export_range(0, 10, 1) var costly_radius: int = 0
## ...but not for anybody flying.
@export var costly_spares_fliers: bool = true
