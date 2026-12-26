@icon("res://art/editor_icons/skill.svg")
extends Resource
class_name SkillRank
## A skill grown stronger with its user's level (SkillDefinition.ranks): from
## Level on, the figures set here stand in for the skill's own. A stronger
## version of a move is the move itself - Greatsword Attack at 1.0 from level 1
## and 1.5 from level 8 - not a second move beside it that differs by a number.
##
## A figure left at 0 keeps whatever the skill (or the rank before) says.

## The user's level this rank comes in at.
@export_range(1, 64) var level: int = 8
## What the move is called from here, if it is known by another name - "" keeps
## the skill's. Said on the Levels page.
@export var title: String = ""
## The skill's Ability Modifier from here.
@export_range(0.0, 10.0, 0.01, "or_greater") var ability_modifier: float = 0.0
## And its Enemy Modifier from here. Left at 0, an enemy's keeps the share of
## the party's number it had before this rank.
@export_range(0.0, 10.0, 0.01, "or_greater") var enemy_modifier: float = 0.0
## How hard the conditions it inflicts burn from here (EffectDefinition's
## Condition Dot Modifier).
@export_range(0.0, 5.0, 0.05, "or_greater") var condition_dot_modifier: float = 0.0
## How long the conditions it inflicts last from here, in turns.
@export_range(0, 20) var condition_duration: int = 0
## The condition it inflicts from here, in place of the effect's - a stronger
## one, which replaces the weaker rather than stacking with it (Corrosive
## Round's Deep Corrosion: Deeply Corroded for Corroded). Empty keeps the effect's.
@export var condition: ConditionDefinition
## The share of its user's health its heal mends from here (EffectDefinition's
## Heal Share Of Health) - Light Swing's 5 / 7 / 9 / 12 / 15%.
@export_range(0.0, 1.0, 0.01) var heal_share_of_health: float = 0.0

@export_group("Splash")
## From here a hit that lands also catches everybody of the other side within
## this many tiles of whoever it landed on (Combat._splash) - Titanfall. 0 is
## none.
@export_range(0, 6) var splash_radius: int = 0
## What it hits them for, as an Ability Modifier.
@export_range(0.0, 10.0, 0.05, "or_greater") var splash_modifier: float = 0.0
## And how many tiles it shoves them, away from the one who struck.
@export_range(0, 6) var splash_shove: int = 0

## Breaks Reinforced Objects from this rank onward.
@export var breaks_reinforced_objects := false
