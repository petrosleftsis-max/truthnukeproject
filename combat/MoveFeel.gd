extends Node2D
class_name MoveFeel
## How a move is felt beyond its number (docs/move_feel_proposals.md; the
## designer, 2026-10-30: everything suggested, but moves coming down from above
## or up from below): the flash at its user as it leaves them, the burst where
## it lands in its element's own way, what it looks like on whoever it lands on
## (a swing's arc, a column of light, stars over a stunned head), a mark left on
## the ground, and the fight's own moments - a readied move going off, a
## reaction, a declared move coming due, a part struck, a boss staggered. Each
## move's own looks are its Hand Look, Impact Look and Ground Mark
## (SkillDefinition, "Projectile"), worked out from the move when Automatic; its
## three sounds are its slots, and an empty one plays a stand-in
## (PlaceholderSounds). Every look here is a placeholder drawn in code: the
## designer makes the real art and sound.
##
## Purely to look at, like Projectile: nothing in it rolls on Combat.rng, waits
## on anything but its own clock or changes the fight, so a fight played on two
## machines (Net) comes out the same with it. What scatters - embers, shards,
## drops - comes from a generator of its own seeded from where it is, the same
## every time. Headless nothing is made (unless plays_headless), nor while a
## fight joined under way is being caught up with.

## Set by a test that wants to see them made with nobody watching.
static var plays_headless := false

## How long each lasts, in seconds - PROPOSAL values, like the projectile's.
const SECONDS := {
	&"burst": 0.6, &"muzzle": 0.45, &"glyph": 0.5, &"swish": 0.25, &"roar": 0.55, &"puff": 0.55,
	&"swoosh": 0.32, &"heavy_swoosh": 0.42, &"half_circle": 0.4, &"thrust": 0.42, &"claw": 0.4,
	&"low_slash": 0.35, &"stake": 0.45, &"shield_stars": 1.4, &"shockwave": 0.6, &"white_out": 0.6,
	&"flash": 0.45, &"ripples": 0.8, &"bonk": 0.7, &"seal": 0.8, &"column": 0.9, &"wash": 0.7,
	&"rise": 1.0, &"shards_gather": 0.6, &"dome": 1.0, &"glyph_circle": 1.2, &"storm": 1.0,
	&"fire_ring": 0.5, &"cut_ring": 0.7, &"code_scatter": 0.6, &"lift": 0.8, &"speed_lines": 0.5,
	&"shimmer": 0.8, &"eye": 1.0, &"stream": 0.8, &"ice_spread": 1.0, &"rays": 0.8, &"wing": 0.7,
	&"disarm": 0.9, &"settle": 1.0, &"spark_beside": 0.45, &"rock_break": 0.6, &"edge": 0.4,
	&"wildfire": 0.9, &"whiff": 0.35, &"shatter": 0.55, &"motes": 0.9, &"line": 0.35,
	&"exclaim": 0.85, &"outline": 0.5, &"dust": 0.5, &"item": 0.5, &"gather": 0.5, &"glance": 0.4,
	&"glow": 0.5, &"grit": 1.3, &"board_out": 1.0, &"rake": 0.45, &"jaws": 0.55, &"thread": 0.9, &"essence": 0.75,
	&"devoured": 1.1, &"gulp": 0.55, &"belly_burst": 0.85,
}
## How a mark on the ground lasts: gone this many rounds after it was left.
const MARK_ROUNDS := 2
## A greatsword's swing (Heavy Swoosh) stops the world this much more.
const HEAVY_SWING_STOP := 0.06
## Its strength as it is left, faded from there round by round.
const MARK_ALPHA := 0.55
## A zone laid spreads out from where it landed, a tile this long after the one
## before (Combat.zone_tiles).
const SPREAD_SECONDS_A_TILE := 0.07
## The face of somebody reacting, at the side of the screen: how long, how big.
const FACE_SECONDS := 1.1
const FACE_SIZE := 96.0
## A condition's mark flying into its strip on the HUD.
const MARK_POP_SECONDS := 0.22
const MARK_HOLD_SECONDS := 0.18
const MARK_FLY_SECONDS := 0.45
const MARK_SIZE := 34.0
## Where the screen's own flashes and faces go: over the board and the HUD,
## under any conversation or menu.
const OVERLAY_LAYER := 20

## What it is - one of SECONDS' keys - and how long it lasts.
var kind: StringName = &""
var seconds := 0.5
## Its colour, and a second one for what has two (a twin tracer, a seal's rim).
var colour := Color.WHITE
var colour_b := Color.WHITE
## The element it bursts in (Damage.Type), for a burst.
var element := -1
## Which way the blow came - from its user to here - for whatever leans that way.
var toward := Vector2.RIGHT
## A size in pixels: an area's reach, a ring's furthest.
var reach := 0.0
## Below 1 for a graze: fewer, fainter, smaller.
var strength := 1.0
## Points it draws on, from where it is: an area's tile middles, a line's end.
var points: Array = []
## Who it is on, followed if they move - and where their middle is off their sprite.
var on: Dictionary = {}
var on_offset := Vector2.ZERO
var texture: Texture2D = null
## The part of `texture` to draw, when not all of it (a figure's frame, gulped).
var region := Rect2()
var art_scale := Vector2.ONE
var text := ""
## The fight, for what lasts by its rounds or its marks (a mark on the ground,
## a declared move's glyphs, a zone spreading).
var combat: Combat = null

var _clock := 0.0
var _rng := RandomNumberGenerator.new()
## What it scatters, worked out as it is made: [{p, v, g, r, life, spin, a}].
var _bits: Array = []
## A mark on the ground: the round it was left in.
var _born_round := 0


static func shown() -> bool:
	if DisplayServer.get_name() == "headless" and not plays_headless:
		return false
	return not Net.catching_up()


## Makes one on `combat`'s board at `at`, with `settings` set on it - or null,
## when nothing is to be shown.
static func spawn(combat: Combat, kind: StringName, at: Vector2, settings: Dictionary = {}) -> MoveFeel:
	if not shown() or combat == null or not is_instance_valid(combat) or not combat.is_inside_tree():
		return null
	var feel := MoveFeel.new()
	feel.kind = kind
	feel.seconds = SECONDS.get(kind, 0.5)
	feel.combat = combat
	feel.position = at
	for key in settings:
		feel.set(key, settings[key])
	feel.z_as_relative = false
	feel.z_index = 905
	combat.combatant_layer().add_child(feel)
	return feel


## The middle of `comb` as drawn, on the board.
static func middle_of(combat: Combat, comb: Dictionary) -> Vector2:
	if comb.is_empty() or not comb.has("position"):
		return Vector2.ZERO
	return combat.sprite_point(comb) + combat.drawing_offset(comb)


## Over `comb`'s head.
static func head_of(combat: Combat, comb: Dictionary) -> Vector2:
	var sprite = comb.get("sprite")
	var above := Grid.TILE_SIZE * 0.45
	if sprite != null and is_instance_valid(sprite):
		above = maxf(above, sprite.head_height() + Grid.TILE_SIZE * 0.1)
	return middle_of(combat, comb) + Vector2(0.0, -above)


## A pitch for a stand-in sound, worked out from what both machines share - the
## round and who it is - never rolled.
static func pitch_for(combat: Combat, who: Dictionary) -> float:
	return 1.0 + 0.06 * sin(float(combat.round_number) * 1.7 + float(who.get("id", 0)) * 0.9)


## Plays `stream`, or the stand-in `called` when it is empty.
static func sound(combat: Combat, stream: AudioStream, called: String, who: Dictionary = {}, volume_db: float = 0.0, place: Vector2 = Vector2.INF):
	if combat == null or not is_instance_valid(combat):
		return
	# Heard from whoever it is about, when it is about somebody (SoundFollows "Sound with a place").
	var at := place if place.is_finite() else (middle_of(combat, who) if who.has("position") else Vector2.INF)
	if stream != null:
		combat.play_stream(stream, volume_db, 1.0, at)
	elif called != "":
		combat.play_stream(PlaceholderSounds.make(called), volume_db - 4.0, pitch_for(combat, who), at)


## --- A move leaving its user ---


## How `skill`, used by `user` aimed at `aim`, leaves them: its Hand Look, or
## worked out - a glyph for a spell, a swish for something thrown, a flash for
## any other shot, nothing for a blow.
static func hand_look_of(combat: Combat, user: Dictionary, skill: SkillDefinition, aim: Vector2i) -> int:
	if skill.hand_look != SkillDefinition.HandLook.AUTOMATIC:
		return skill.hand_look
	if Combat.is_spell(skill):
		return SkillDefinition.HandLook.GLYPH
	if Combat.is_melee(skill):
		return SkillDefinition.HandLook.NONE
	var style := Projectile.style_for(combat, user, skill, aim)
	if style == SkillDefinition.ProjectileStyle.NONE:
		return SkillDefinition.HandLook.NONE
	if skill is ItemDefinition or style == SkillDefinition.ProjectileStyle.ARC:
		return SkillDefinition.HandLook.SWISH
	return SkillDefinition.HandLook.MUZZLE


## `skill` leaving `user` towards `aim`: the flash at them, and its sound - the
## move's own, played already as the animation ended, or the stand-in for one.
static func hand(combat: Combat, user: Dictionary, skill: SkillDefinition, aim: Vector2i):
	var look := hand_look_of(combat, user, skill, aim)
	if look == SkillDefinition.HandLook.NONE:
		return
	if skill.sound == null:
		var called: String = {SkillDefinition.HandLook.MUZZLE: "launch_shot", SkillDefinition.HandLook.GLYPH: "launch_spell",
			SkillDefinition.HandLook.SWISH: "launch_throw", SkillDefinition.HandLook.ROAR: "launch_roar",
			SkillDefinition.HandLook.PUFF: "launch_puff"}.get(look, "")
		sound(combat, null, called, user)
	var from := middle_of(combat, user)
	var there := combat.sprite_point({}, aim)
	var heading := (there - from).normalized() if there.distance_to(from) > 1.0 else Vector2.RIGHT
	var kind: StringName = StringName(SkillDefinition.HandLook.keys()[look].to_lower())
	var element := _element_of(combat, user, skill)
	var feel := spawn(combat, kind, from + heading * Grid.TILE_SIZE * 0.3, {"toward": heading,
		"colour": Projectile.colour_for(skill, element), "on": user, "on_offset": combat.drawing_offset(user) + heading * Grid.TILE_SIZE * 0.3,
		"text": "casing" if skill.projectile_look == SkillDefinition.ProjectileLook.TRACER else ""})
	if feel != null and look == SkillDefinition.HandLook.ROAR:
		screen_flash(combat, Color(1, 1, 1, 0.12), 0.3)


## The element `skill` lands as for `user`: raised, for a cast an upgrade was
## spent on.
static func _element_of(combat: Combat, user: Dictionary, skill: SkillDefinition) -> int:
	var element := int(skill.damage_type)
	var thrown: Array = combat.elements_of(skill)
	if not thrown.is_empty():
		element = int(thrown[0])
	return combat.effective_damage_type(user, element)


## --- A blow, from the side of whoever throws it ---
##
## The proposals of 2026-11-16, section 6 (the designer, 2026-11-17: "do all. Some of these are experimental because the
## characters already have attack animations"). As a move is played (Combat._play_the_move):
##
## - **Facing**: its user turns to face where it is aimed, and whoever a blow from the other side lands on turns to whoever
##   threw it (Combat.flash_target). `faces`.
## - **Wind-up, follow-through and stepping in**: CombatantSprite.strike, for somebody with no animation of their own for the
##   move, whom it also gives a moment to land the blow in. None of it over an animation of their own, which already shows the
##   blow (the designer, 2026-11-21: "because there is already an attack animation, it looks weird. Whatever motion already has
##   an animation looks a bit weird basically, anything else is completely fine"; it was half of it). `strikes`.
## - **The caster's light**: a spell lights its caster in its own colour as it gathers, brighter the deeper its gate
##   (`gather`). `gathers`.
## - **Resisted and vulnerable, felt**: a blow resisted lands dull, with a pale arc glancing off; one they are vulnerable to
##   rings, with a bright ring in its colour (Combat.show_damage). `tells`.
##
## Each has its switch here, since they are experiments. Only to look at: nothing is rolled, and the fight waits no longer for
## somebody with an animation than it did. PROPOSAL.

static var faces := true
static var strikes := true
static var gathers := true
static var tells := true
## How many of each there were, for a suite.
static var felt := {}


## `user` begins `skill` aimed at `aim`: they face it, wind up and go into it, and a spell gathers its light about them.
## Returns how long until the blow lands for somebody with no animation of their own, in seconds (0: no waiting).
static func strike(combat: Combat, user: Dictionary, skill: SkillDefinition, aim: Vector2i) -> float:
	var sprite = user.get("sprite")
	if not shown() or sprite == null or not is_instance_valid(sprite) or not sprite is CombatantSprite or not user.has("position"):
		return 0.0
	var from := middle_of(combat, user)
	var there := combat.sprite_point({}, aim)
	var toward := there - from
	var at_somebody_else := toward.length() > 1.0
	if faces and at_somebody_else and absf(toward.x) > Grid.TILE_SIZE * 0.25 and not sprite.laid:
		sprite.set_facing(toward.x < 0.0)
		felt[&"faced"] = int(felt.get(&"faced", 0)) + 1
	if gathers and skill.spell_slot_level > 0:
		var element := _element_of(combat, user, skill)
		spawn(combat, &"gather", from, {"colour": Projectile.colour_for(skill, element), "on": user, "on_offset": combat.drawing_offset(user),
			"strength": clampf(0.55 + 0.15 * float(skill.spell_slot_level), 0.0, 1.6)})
		felt[&"gathered"] = int(felt.get(&"gathered", 0)) + 1
	# An effort as they throw it (Voices in a fight).
	if at_somebody_else and (skill.deals_damage or skill.melee):
		voice(combat, user, &"effort")
	# A picture that lives a little leans into what it throws, its own animation or not (CombatantSprite "A body that lives a
	# little").
	if at_somebody_else and sprite.placeholder_life and (skill.deals_damage or skill.melee):
		sprite.lean_into(toward)
		felt[&"leaned"] = int(felt.get(&"leaned", 0)) + 1
	if not strikes or not at_somebody_else or not (skill.deals_damage or skill.melee):
		return 0.0
	# Their own animation shows the blow alone: nothing stepped back and forth on top of it.
	if sprite.has_skill_animation(skill.animation):
		return 0.0
	var lands: float = sprite.strike(toward, skill.melee)
	if lands > 0.0:
		felt[&"struck"] = int(felt.get(&"struck", 0)) + 1
	return lands


## A blow `target` resisted: dull, a pale arc glancing off them.
static func resisted(combat: Combat, target: Dictionary):
	if not tells or not shown():
		return
	felt[&"resisted"] = int(felt.get(&"resisted", 0)) + 1
	sound(combat, null, "impact_dull", target, -3.0)
	spawn(combat, &"glance", middle_of(combat, target), {"colour": Color(0.8, 0.84, 0.9), "on": target, "on_offset": combat.drawing_offset(target)})


## A blow of `type` that `target` is vulnerable to: it rings, a bright ring in its colour.
static func vulnerable(combat: Combat, target: Dictionary, type: int):
	if not tells or not shown():
		return
	felt[&"vulnerable"] = int(felt.get(&"vulnerable", 0)) + 1
	sound(combat, null, "impact_ring", target, -2.0)
	spawn(combat, &"shockwave", middle_of(combat, target), {"colour": Damage.type_colour(type), "reach": Grid.TILE_SIZE * 0.75, "strength": 1.0})


## --- Where a move lands ---


## What `skill` looks like where it lands on somebody: its Impact Look, or
## worked out - a column of light for a mend, a wash for a cleanse, a rising
## light for bringing somebody back, a swing's arc for a blow.
static func impact_look_of(skill: SkillDefinition) -> int:
	if skill.impact_look != SkillDefinition.ImpactLook.AUTOMATIC:
		return skill.impact_look
	for effect in skill.all_effects():
		# What it does to its own user (Light Swing's mend) is no look on who it lands on.
		if effect == null or effect.applies_to_caster:
			continue
		match effect.type:
			EffectDefinition.EffectType.HEAL:
				return SkillDefinition.ImpactLook.COLUMN
			EffectDefinition.EffectType.DISPEL:
				return SkillDefinition.ImpactLook.WASH
			EffectDefinition.EffectType.REVIVE:
				return SkillDefinition.ImpactLook.RISE
	if Combat.is_melee(skill) and skill.deals_damage:
		return SkillDefinition.ImpactLook.SWOOSH
	return SkillDefinition.ImpactLook.NONE


## `skill`, used by `attacker`, landing on `target`: how it looks there - and,
## for a move that flew nothing (a blow), the burst its element makes and the
## sound of it landing, which a projectile makes for itself.
static func impact(combat: Combat, attacker: Dictionary, target: Dictionary, skill: SkillDefinition, flown: bool, grazed: bool):
	var at := middle_of(combat, target)
	var element := _element_of(combat, attacker, skill)
	var from := middle_of(combat, attacker)
	var heading := (at - from).normalized() if at.distance_to(from) > 1.0 else Vector2.RIGHT
	if not flown:
		if skill.deals_damage:
			burst(combat, at, element, 0.6 if grazed else 1.0)
			# A bolt's light where it lands; an area has its own, once (over_area).
			if combat.aoe_radius_of(attacker, skill) <= 0:
				blast_light(combat, at, element, skill, false)
		sound(combat, skill.impact_sound, _impact_sound_of(skill, element, grazed), target)
	# A blow that lands on somebody standing in water throws some up.
	if skill.deals_damage and target.get("sprite") != null and is_instance_valid(target.sprite) and target.sprite is CombatantSprite:
		LightView.land_in_water(LightView.feet_of(target.sprite), 0.3 if grazed else 0.55)
	var look := impact_look_of(skill)
	if look == SkillDefinition.ImpactLook.NONE:
		return
	var kind: StringName = StringName(SkillDefinition.ImpactLook.keys()[look].to_lower())
	var tint := Projectile.colour_for(skill, element)
	var settings := {"toward": heading, "colour": tint, "on": target, "on_offset": combat.drawing_offset(target),
		"strength": 0.6 if grazed else 1.0, "reach": Grid.TILE_SIZE * (0.5 + combat.aoe_radius_of(attacker, skill))}
	match look:
		SkillDefinition.ImpactLook.SHIELD_STARS, SkillDefinition.ImpactLook.BONK, SkillDefinition.ImpactLook.EYE:
			settings["points"] = [head_of(combat, target) - at]
		SkillDefinition.ImpactLook.DISARM:
			settings["colour"] = Color("cfd6dd")
		SkillDefinition.ImpactLook.SEAL:
			settings["colour"] = Color("ffd166")
			settings["colour_b"] = Color("fff1c2")
		SkillDefinition.ImpactLook.WHITE_OUT:
			screen_flash(combat, Color(1, 1, 1, 0.9), 0.5)
			kind = &"shockwave"
			settings["reach"] = Grid.TILE_SIZE * (1.0 + combat.aoe_radius_of(attacker, skill))
		SkillDefinition.ImpactLook.SHOCKWAVE:
			combat.shake_camera(18.0)
		SkillDefinition.ImpactLook.RAKE:
			# Back the other way each time the same one rakes (Erysichthon's Claw, two a turn).
			var raker: int = int(attacker.get("id", -1))
			_raked[raker] = not bool(_raked.get(raker, false))
			settings["text"] = "mirrored" if _raked[raker] else ""
			felt[&"raked"] = int(felt.get(&"raked", 0)) + 1
		SkillDefinition.ImpactLook.JAWS:
			felt[&"bitten"] = int(felt.get(&"bitten", 0)) + 1
			# A picture that lives a little squashes as it bites.
			var biter = attacker.get("sprite")
			if shown() and biter != null and is_instance_valid(biter) and biter is CombatantSprite and biter.placeholder_life:
				biter.squash(heading)
	spawn(combat, kind, at, settings)
	match look:
		SkillDefinition.ImpactLook.RIPPLES:
			_wobble(target)
		SkillDefinition.ImpactLook.LOW_SLASH:
			_dip(target)
		SkillDefinition.ImpactLook.LIFT:
			_lift(target)
		SkillDefinition.ImpactLook.HEAVY_SWOOSH:
			# A greatsword's weight: a beat more than its share of health alone gives.
			if shown():
				combat.hit_stop(HEAVY_SWING_STOP)
		SkillDefinition.ImpactLook.SPARK_BESIDE:
			# Down beside them, not on them: they flinch away from it.
			var sprite = target.get("sprite")
			if shown() and sprite != null and is_instance_valid(sprite):
				sprite.recoil(Vector2(-1.0, -0.4))


## The same move over an area: its look once, over the whole of it, from
## `centre` - a dome settling, a storm turning, a stream running, ice spreading,
## a wing sweeping, a great glyph drawn round its user.
static func over_area(combat: Combat, attacker: Dictionary, skill: SkillDefinition, centre: Vector2i, tiles: Array):
	# A blast over water throws it up, where its middle is and at a few of its tiles (LightView "Water, the next steps").
	if skill.deals_damage and shown():
		var thrown := 0
		for tile in [centre] + tiles:
			if typeof(tile) == TYPE_VECTOR2I and thrown < 4 and LightView.land_in_water(combat.sprite_point({}, tile), 0.7 if thrown == 0 else 0.35):
				thrown += 1
		# The grass and the banners about it bend away from it (MapLife, the proposals of 2026-11-16, section 11); trees and the
		# things that stand shake, lights swing, it lights what is about it and dust comes down indoors (The world shaken by a fight).
		var blast_at := combat.sprite_point({}, centre)
		MapLife.blast_at(combat.get_tree(), blast_at, sqrt(float(maxi(tiles.size(), 1))) * 0.6)
		blast_light(combat, blast_at, _element_of(combat, attacker, skill), skill, true)
		dust_from_above(combat, blast_at, 1.0)
	var look := impact_look_of(skill)
	var area_looks := [SkillDefinition.ImpactLook.DOME, SkillDefinition.ImpactLook.STORM, SkillDefinition.ImpactLook.STREAM,
		SkillDefinition.ImpactLook.ICE_SPREAD, SkillDefinition.ImpactLook.WING, SkillDefinition.ImpactLook.GLYPH_CIRCLE,
		SkillDefinition.ImpactLook.WILDFIRE, SkillDefinition.ImpactLook.FIRE_RING, SkillDefinition.ImpactLook.CUT_RING]
	if not look in area_looks:
		return
	var at := combat.sprite_point({}, centre) if look != SkillDefinition.ImpactLook.GLYPH_CIRCLE else middle_of(combat, attacker)
	var element := _element_of(combat, attacker, skill)
	var from := middle_of(combat, attacker)
	var heading := (at - from).normalized() if at.distance_to(from) > 1.0 else Vector2.RIGHT
	var relative := []
	for tile in tiles:
		if typeof(tile) == TYPE_VECTOR2I:
			relative.append(combat.sprite_point({}, tile) - at)
	# Out from where it starts: a stream from its user's side, the rest from the middle.
	var start := (from - at) if look == SkillDefinition.ImpactLook.STREAM else Vector2.ZERO
	relative.sort_custom(func(a, b): return a.distance_to(start) < b.distance_to(start))
	var kind: StringName = StringName(SkillDefinition.ImpactLook.keys()[look].to_lower())
	spawn(combat, kind, at, {"toward": heading, "colour": Projectile.colour_for(skill, element), "points": relative,
		"reach": Grid.TILE_SIZE * (0.6 + maxf(combat.aoe_radius_of(attacker, skill), 1.0)), "element": element})


## Whether `skill`'s look is drawn once over its area (over_area) rather than
## on each it lands on.
static func looks_over_area(skill: SkillDefinition) -> bool:
	return impact_look_of(skill) in [SkillDefinition.ImpactLook.DOME, SkillDefinition.ImpactLook.STORM,
		SkillDefinition.ImpactLook.STREAM, SkillDefinition.ImpactLook.ICE_SPREAD, SkillDefinition.ImpactLook.WING,
		SkillDefinition.ImpactLook.GLYPH_CIRCLE, SkillDefinition.ImpactLook.WILDFIRE, SkillDefinition.ImpactLook.FIRE_RING,
		SkillDefinition.ImpactLook.CUT_RING]


## The stand-in sound of `skill` landing: by its element, or a mend's, or a graze.
static func _impact_sound_of(skill: SkillDefinition, element: int, grazed: bool) -> String:
	if grazed:
		return "impact_graze"
	for effect in skill.all_effects():
		if effect != null and effect.type == EffectDefinition.EffectType.HEAL and not effect.applies_to_caster:
			return "impact_mend"
	if not skill.deals_damage:
		return "impact_psychic" if Combat.is_spell(skill) else ""
	return "impact_" + Damage.type_name(element).to_lower()


## The burst `element` makes where something lands - embers rising for fire,
## droplets for water, swirling lines for wind, grit for earth, bubbles for
## poison, ripples for the mind, a white-hot core for plasma, shards for ice,
## forks for lightning, sparks for metal, hissing drips for acid, gold motes for
## the Idol, a white star for a plain blow. `mend` for a heal's green motes.
static func burst(combat: Combat, at: Vector2, element: int, strength: float = 1.0, mend: bool = false):
	spawn(combat, &"burst", at, {"element": -2 if mend else element, "strength": strength,
		"colour": Projectile.MEND if mend else Damage.type_colour(element), "reach": Grid.TILE_SIZE * 0.5})


## A blow that missed `target`: a whiff of air where it passed them by.
static func missed(combat: Combat, attacker: Dictionary, target: Dictionary, skill: SkillDefinition):
	var at := middle_of(combat, target)
	var from := middle_of(combat, attacker)
	var heading := (at - from).normalized() if at.distance_to(from) > 1.0 else Vector2.RIGHT
	sound(combat, null, "impact_miss", target)
	spawn(combat, &"whiff", at, {"toward": heading, "colour": Color(0.92, 0.94, 1.0)})


## An image going to pieces at `at` - a copy taking a blow, an image broken.
static func shatter(combat: Combat, at: Vector2):
	sound(combat, null, "impact_shatter", {}, 0.0, at)
	spawn(combat, &"shatter", at, {"colour": Color(0.8, 0.92, 1.0)})


## `comb` falls (Combat._falls): the blow's flash and a push in, the sprite knocked back and
## collapsing, and what it leaves by what hurt them last - ash for fire, shards for ice and
## metal, a wash for water, a green rot for poison and acid, sparks for lightning, dust for
## the rest. A SpriteFrames animation "dead_<element>" fills the slot.
static func falls(combat: Combat, comb: Dictionary):
	var sprite = comb.get("sprite")
	if sprite == null or not is_instance_valid(sprite):
		return
	# The music gives way for the blow that felled them (SoundFollows).
	SoundFollows.give_way(SoundFollows.FALL_SECONDS)
	var at: Vector2 = middle_of(combat, comb)
	var hurt: Dictionary = comb.get("last_hurt", {})
	var element: int = hurt.get("element", -1)
	var away := Vector2.ZERO
	if hurt.get("from") is Vector2i:
		away = Vector2(comb.position - hurt.from).normalized()
	screen_flash(combat, Color(1.0, 0.95, 0.85, 0.28), 0.16)
	if combat.camera != null and is_instance_valid(combat.camera) and combat.camera.has_method("punch_in"):
		combat.camera.punch_in()
	sound(combat, null, "impact_thud", {}, 0.0, at)
	sprite.fall(away, element)
	# A body down in water: a splash (LightView "Water, the next steps").
	LightView.land_in_water(LightView.feet_of(sprite), 1.0)
	match element:
		Damage.Type.FIRE, Damage.Type.PLASMA:
			spawn(combat, &"motes", at, {"colour": Color(0.32, 0.3, 0.28), "on": comb, "on_offset": combat.drawing_offset(comb)})
			spawn(combat, &"dust", at, {"colour": Color(0.25, 0.24, 0.22), "strength": 1.6})
		Damage.Type.ICE, Damage.Type.METAL:
			shatter(combat, at)
		Damage.Type.WATER:
			spawn(combat, &"dust", at, {"colour": Color(0.5, 0.72, 0.95), "strength": 1.4})
		Damage.Type.POISON, Damage.Type.ACID:
			spawn(combat, &"motes", at, {"colour": Color(0.55, 0.85, 0.3), "on": comb, "on_offset": combat.drawing_offset(comb)})
		Damage.Type.PRESSURE, Damage.Type.WIND:
			spawn(combat, &"shockwave", at, {"colour": Color(0.75, 0.88, 1.0), "reach": Grid.TILE_SIZE * 0.9, "strength": 0.7})
		_:
			spawn(combat, &"dust", at, {"colour": Color(0.78, 0.7, 0.58), "strength": 1.3})


## `comb` goes through the ice into deep water (Combat._drowns): no blow to throw them, so they go under where they stand, the ice
## in pieces round them, with rings where they were.
static func sinks(combat: Combat, comb: Dictionary):
	var sprite = comb.get("sprite")
	if sprite == null or not is_instance_valid(sprite):
		return
	SoundFollows.give_way(SoundFollows.FALL_SECONDS)
	if combat.camera != null and is_instance_valid(combat.camera) and combat.camera.has_method("punch_in"):
		combat.camera.punch_in()
	_into_water(combat, comb, 1.0)
	sprite.sink()
	var feet := LightView.feet_of(sprite)
	for i in 3:
		combat.get_tree().create_timer(0.55 + 0.6 * i).timeout.connect(func():
			if is_instance_valid(combat):
				spawn(combat, &"ripples", feet, {"colour": Color(0.86, 0.94, 1.0)}))


## `comb` goes through the ice into the shallows: a drop and a splash.
static func drops_in(combat: Combat, comb: Dictionary):
	if not shown():
		return
	var sprite = comb.get("sprite")
	if sprite == null or not is_instance_valid(sprite):
		return
	_into_water(combat, comb, 0.6)
	sprite.drop_in()


static func _into_water(combat: Combat, comb: Dictionary, strength: float):
	var feet := LightView.feet_of(comb.sprite)
	MapFeel.sound(&"ice_breaks", lerpf(-10.0, -4.0, strength), 1.0, feet)
	spawn(combat, &"shatter", feet, {"colour": Color(0.84, 0.94, 1.0)})
	spawn(combat, &"ripples", feet, {"colour": Color(0.86, 0.94, 1.0)})
	LightView.land_in_water(feet, strength)


## Mended: motes rising off `target`.
static func mended(combat: Combat, target: Dictionary):
	spawn(combat, &"motes", middle_of(combat, target), {"colour": Projectile.MEND, "on": target,
		"on_offset": combat.drawing_offset(target)})


## --- Into a fight ---
##
## The proposals of 2026-11-17, section 7. Only the picture. PROPOSAL.
## - **The board drawn out** (board_out): come from the map the fight is fought on (Combat "The map becomes the board"), the board's
##   lines draw themselves outward from the party over the ground about them, and go.
## - **Placed with a thump** (placed): placing the party before a fight, whoever is put on a tile hops onto it and lands with a
##   puff; whoever made way for them slides past to the tile they left (CController._swap_deployed).
const BOARD_OUT_TILES := 7.0
## Slower with the rest of a fight's opening (the designer, 2026-11-21; it was 1.0).
const BOARD_OUT_SECONDS := 1.5
const PLACED_SECONDS := 0.28
const PLACED_HOP_TILES := 0.35
const MADE_WAY_SECONDS := 0.24


## The board's lines drawn out from the party, over the floor about them.
static func board_out(combat: Combat):
	felt[&"board_out"] = int(felt.get(&"board_out", 0)) + 1
	var tile_map: TileMap = combat.controller.tile_map if combat.controller != null else null
	if tile_map == null:
		return
	var middle := Vector2.ZERO
	var counted := 0
	for comb in combat.combatants:
		if comb.get("side", -1) == Combat.Group.PLAYERS and comb.get("alive", false) and comb.has("position"):
			middle += combat.sprite_point(comb)
			counted += 1
	if counted == 0:
		return
	middle /= float(counted)
	var centre := tile_map.local_to_map(tile_map.to_local(middle))
	var reach := ceili(BOARD_OUT_TILES)
	var squares := []
	for dx in range(-reach, reach + 1):
		for dy in range(-reach, reach + 1):
			var tile := centre + Vector2i(dx, dy)
			if Vector2(dx, dy).length() > BOARD_OUT_TILES or Depth.kind_at(tile_map, tile) != Depth.Kind.FLOOR:
				continue
			squares.append(combat.sprite_point({}, tile) - middle)
	var feel := spawn(combat, &"board_out", middle, {"points": squares, "reach": Grid.TILE_SIZE * BOARD_OUT_TILES, "seconds": BOARD_OUT_SECONDS})
	# On the floor with the board's own lines, under everybody (CController draws them).
	if feel != null and combat.controller is Node2D:
		feel.get_parent().remove_child(feel)
		combat.controller.add_child(feel)
		feel.z_as_relative = true
		feel.z_index = 0


## `comb` put on `to_tile` from `from_tile` while the party is placed; `made_way`, whoever stood there, to `from_tile`.
static func placed(combat: Combat, comb: Dictionary, from_tile: Vector2i, to_tile: Vector2i, made_way: Dictionary = {}):
	if not shown():
		return
	felt[&"placed"] = int(felt.get(&"placed", 0)) + 1
	var gap: Vector2 = combat.sprite_point({}, from_tile) - combat.sprite_point({}, to_tile)
	var sprite = comb.get("sprite")
	if sprite != null and is_instance_valid(sprite) and sprite is CombatantSprite:
		sprite.fly_in(gap, PLACED_SECONDS, Grid.TILE_SIZE * PLACED_HOP_TILES)
		var puff_at := middle_of(combat, comb) + Vector2(0.0, Grid.TILE_SIZE * 0.3)
		combat.create_tween().tween_callback(func(): dust(combat, puff_at, 1.0)).set_delay(PLACED_SECONDS)
	var other = made_way.get("sprite")
	if not made_way.is_empty() and other != null and is_instance_valid(other) and other is CombatantSprite:
		other.fly_in(-gap, MADE_WAY_SECONDS, 0.0)


## --- The world shaken by a fight ---
##
## The proposals of 2026-11-17, section 6 (the designer: "From section 4 and on do all"). Only the picture: the light the rules read
## (Light) and the ground are untouched. PROPOSAL.
## - **A blast's light** (blast_light): fire, plasma, lightning and an Idol's light light the walls and the figures about where they
##   land, in their colour, for a moment - a glow over the dark, wider for an area; as strong as the Flashes dial lets it (Comfort).
## - **Dust from above** (dust_from_above): under a roof or underground, a blast, or a blow of GRIT_FROM_SHARE of somebody's health
##   or more, shakes dust and grit down about where it lands.
## - **Trees and things that stand, shaken**: MapLife.blast_at shakes them (DepthPiece.shake) and swings the lights about it
##   (LightView.swing_lights).
## Falling away from the blow was already there (falls, since 2026-11-05).
const GLOW_ELEMENTS := [Damage.Type.FIRE, Damage.Type.PLASMA, Damage.Type.IDOL]
const GLOW_TILES := 1.6
const GLOW_AREA_TILES := 2.6
const GRIT_FROM_SHARE := 1.0 / 3.0
const GRIT_BITS := 16
var _grit: Array = []


## `skill`'s blow of `element` landing at `at`: its light, if it is one that gives light. `area`: over an area, wider.
static func blast_light(combat: Combat, at: Vector2, element: int, skill: SkillDefinition, area: bool):
	if skill == null or not skill.deals_damage or not element in GLOW_ELEMENTS:
		return
	var strength := Comfort.share(Comfort.FLASHES)
	if strength <= 0.0:
		return
	felt[&"glowed"] = int(felt.get(&"glowed", 0)) + 1
	spawn(combat, &"glow", at, {"colour": Projectile.colour_for(skill, element), "strength": strength,
		"reach": Grid.TILE_SIZE * (GLOW_AREA_TILES if area else GLOW_TILES)})


## A blast or a heavy blow at `at`: under a roof or underground, dust and grit come down.
static func dust_from_above(combat: Combat, at: Vector2, strength: float = 1.0):
	var view: LightView = LightView.showing
	if view == null or not is_instance_valid(view) or view.light == null or view._tile_map == null:
		return
	# A fight indoors or underground is covered everywhere; out of doors, wherever a roof is (an ambient area of its own).
	var covered: bool = combat._light_ambient == Light.Ambient.INTERIOR or combat._light_ambient == Light.Ambient.UNDERGROUND
	if not covered and view.light.under_the_sky(view._tile_map.local_to_map(view._tile_map.to_local(at))):
		return
	felt[&"grit"] = int(felt.get(&"grit", 0)) + 1
	var feel := spawn(combat, &"grit", at, {"strength": clampf(strength, 0.3, 1.0), "reach": Grid.TILE_SIZE * 1.2})
	if feel == null:
		return
	for i in GRIT_BITS:
		feel._grit.append({"x": feel._rng.randf_range(-1.0, 1.0) * Grid.TILE_SIZE * 1.1, "late": feel._rng.randf() * 0.4,
			"size": feel._rng.randf_range(0.6, 1.5)})


## --- Voices in a fight ---
##
## The proposals of 2026-11-17, section 4: an effort with a blow they throw (strike), a cry when they are hurt by more than a
## scratch (VOICE_HURT_FROM of their health: Combat.show_damage), a breath when they are healed (heal_answered). A creature's own
## voice (CombatantDefinition's Voice) as it is; else, for one of the party, the sound bank's Voices in a fight, pitched for who it
## is as their voice ticks are (SoundFollows.voice_pitch). Silent until filled. Heard from them (SoundFollows "Sound with a place").
## PROPOSAL.
const VOICE_HURT_FROM := 0.04
const VOICE_DB := -6.0
const VOICE_SLOTS := {&"effort": &"voice_effort", &"hurt": &"voice_hurt", &"healed": &"voice_healed"}
## How many of each were heard, for a suite.
static var voiced := {}


static func voice(combat: Combat, comb: Dictionary, kind: StringName):
	if not shown() or comb.has("object") or comb.get("illusion", false) or not comb.has("position"):
		return
	var definition: CombatantDefinition = CombatantDatabase.combatants.get(comb.get("combatant_key", ""))
	var stream: AudioStream = definition.get("voice_" + String(kind)) if definition != null else null
	var pitch := 1.0
	if stream == null:
		if comb.get("side", -1) != Combat.Group.PLAYERS:
			return
		stream = GameSounds.stream(VOICE_SLOTS.get(kind, &""))
		pitch = SoundFollows.voice_pitch(String(comb.get("name", "")))
	if stream == null:
		return
	voiced[kind] = int(voiced.get(kind, 0)) + 1
	combat.play_stream(stream, VOICE_DB, pitch, middle_of(combat, comb))


## --- The party, as a party ---
##
## The proposals of 2026-11-17, section 3 (the designer: "Do all except A hard Blow. "Breathing slower" have it be their idle
## animation slowing down for a bit"). Only the picture, none of it headless or while catching up (shown):
## - **A friend falls**: a beat after one of the party goes down, the others of the party standing turn to them for a moment, and
##   the nearest takes half a step towards them (Combat._falls).
## - **A heal answered**: whoever is mended settles, their idle slower a while (CombatantSprite.settle), and when somebody else
##   mended them, healer and healed turn to each other a moment; either side (Combat.do_heal).
## - **Won, together**: as a fight is won, the party standing turn to one another and settle, before the words come up
##   (Combat._after_the_fight).
## PROPOSAL.

const FRIEND_AFTER_SECONDS := 0.35
const FRIEND_GLANCE_SECONDS := 1.6
const FRIEND_STEP_TILES := 0.18
const FRIEND_STEP_SECONDS := 0.7
const HEAL_SETTLE_SECONDS := 2.4
const HEAL_GLANCE_SECONDS := 1.2
const WON_SETTLE_SECONDS := 3.0
const WON_GLANCE_SECONDS := 2.6


## Whoever of the party could look: standing, a figure of their own, neither a thing nor an image.
static func _party_figures(combat: Combat, but: Dictionary = {}) -> Array:
	var found := []
	for comb in combat.combatants:
		if comb == but or comb.get("side", -1) != Combat.Group.PLAYERS or not comb.get("alive", false) or comb.has("object") \
				or comb.get("illusion", false) or not comb.has("position"):
			continue
		var sprite = comb.get("sprite")
		if sprite != null and is_instance_valid(sprite) and sprite is CombatantSprite:
			found.append(comb)
	return found


## `fallen` of the party has gone down: the rest turn to them, and the nearest goes half a step their way.
static func friend_falls(combat: Combat, fallen: Dictionary):
	if not shown() or fallen.get("side", -1) != Combat.Group.PLAYERS or not fallen.has("position") or fallen.has("object") \
			or fallen.get("illusion", false):
		return
	var others := _party_figures(combat, fallen)
	if others.is_empty():
		return
	felt[&"friend_fell"] = int(felt.get(&"friend_fell", 0)) + 1
	var at := middle_of(combat, fallen)
	await combat.get_tree().create_timer(FRIEND_AFTER_SECONDS, true, false, true).timeout
	if not is_instance_valid(combat) or not combat.is_inside_tree():
		return
	var nearest = null
	var nearest_gap := INF
	for comb in others:
		var gap := middle_of(combat, comb).distance_to(at)
		if comb.get("alive", false) and gap < nearest_gap:
			nearest_gap = gap
			nearest = comb
	for comb in others:
		var sprite = comb.get("sprite")
		if sprite == null or not is_instance_valid(sprite) or not comb.get("alive", false):
			continue
		var toward := at - middle_of(combat, comb)
		if absf(toward.x) > Grid.TILE_SIZE * 0.25:
			sprite.glance(toward.x < 0.0, FRIEND_GLANCE_SECONDS)
		if comb == nearest:
			sprite.step_towards(toward, FRIEND_STEP_TILES, FRIEND_STEP_SECONDS)


## `healer` mended `healed`: they settle, and the two turn to each other when they are two.
static func heal_answered(combat: Combat, healer: Dictionary, healed: Dictionary):
	if not shown() or not healed.get("alive", false):
		return
	var sprite = healed.get("sprite")
	if sprite == null or not is_instance_valid(sprite) or not sprite is CombatantSprite:
		return
	felt[&"heal_answered"] = int(felt.get(&"heal_answered", 0)) + 1
	sprite.settle(HEAL_SETTLE_SECONDS)
	voice(combat, healed, &"healed")
	if is_same(healer, healed) or not healer.has("position") or not healed.has("position"):
		return
	var between := middle_of(combat, healer) - middle_of(combat, healed)
	if absf(between.x) <= Grid.TILE_SIZE * 0.25:
		return
	sprite.glance(between.x < 0.0, HEAL_GLANCE_SECONDS)
	var by = healer.get("sprite")
	if by != null and is_instance_valid(by) and by is CombatantSprite and healer.get("alive", false):
		by.glance(between.x > 0.0, HEAL_GLANCE_SECONDS)


## The fight is won: the party standing turn to one another, towards the middle of them, and settle.
static func won_together(combat: Combat):
	if not shown():
		return
	var standing := _party_figures(combat)
	if standing.is_empty():
		return
	felt[&"won_together"] = int(felt.get(&"won_together", 0)) + 1
	var middle := Vector2.ZERO
	for comb in standing:
		middle += middle_of(combat, comb)
	middle /= float(standing.size())
	for comb in standing:
		var sprite = comb.sprite
		sprite.settle(WON_SETTLE_SECONDS)
		var toward := middle - middle_of(combat, comb)
		if standing.size() > 1 and absf(toward.x) > Grid.TILE_SIZE * 0.1:
			sprite.glance(toward.x < 0.0, WON_GLANCE_SECONDS)


## --- Marks on the ground ---


## The mark `skill` leaves on `tiles` - scorched, frosted, a puddle, a smoking
## pit: its Ground Mark, or by the element it hurt with. Fades over MARK_ROUNDS
## rounds; purely to look at.
static func mark_ground(combat: Combat, attacker: Dictionary, skill: SkillDefinition, tiles: Array):
	var mark := skill.ground_mark
	if mark == SkillDefinition.GroundMark.AUTOMATIC:
		if not skill.deals_damage:
			return
		match _element_of(combat, attacker, skill):
			Damage.Type.FIRE, Damage.Type.PLASMA:
				mark = SkillDefinition.GroundMark.SCORCH
			Damage.Type.ICE:
				mark = SkillDefinition.GroundMark.FROST
			Damage.Type.WATER:
				mark = SkillDefinition.GroundMark.PUDDLE
			Damage.Type.ACID:
				mark = SkillDefinition.GroundMark.PIT
			_:
				return
	if mark == SkillDefinition.GroundMark.NONE or tiles.is_empty() or not shown():
		return
	var first: Vector2 = combat.sprite_point({}, tiles[0])
	var relative := []
	for tile in tiles:
		if typeof(tile) == TYPE_VECTOR2I:
			relative.append(combat.sprite_point({}, tile) - first)
	var feel := spawn(combat, &"mark", first, {"points": relative, "element": mark, "seconds": INF})
	if feel != null:
		feel._born_round = combat.round_number
		feel.on_the_ground()


## --- The fight's own moments ---


## A readied move going off: a quick line from whoever readied it to whoever
## set it off, just before it fires.
static func readied_line(combat: Combat, reactor: Dictionary, setter: Dictionary):
	if setter.is_empty() or reactor.is_empty():
		return
	var from := middle_of(combat, reactor)
	spawn(combat, &"line", from, {"points": [middle_of(combat, setter) - from], "colour": Color("b48cff")})


## `reactor` reacting: a "!" over them, and their face at the side of the screen
## for a moment.
static func exclaim(combat: Combat, reactor: Dictionary):
	if reactor.is_empty() or not shown():
		return
	spawn(combat, &"exclaim", head_of(combat, reactor), {"colour": Color("ffd166"), "on": reactor,
		"on_offset": head_of(combat, reactor) - combat.sprite_point(reactor)})
	var face: Texture2D = reactor.get("icon")
	var layer := _overlay(combat)
	if layer == null or face == null:
		return
	var card := _FaceCard.new()
	card.face = face
	card.words = str(reactor.get("name", ""))
	card.hostile = reactor.get("side", 0) != 0
	layer.add_child(card)


## `comb` has declared a move: a glyph on each tile it will land on, turning
## faster as its landing comes - drawn until it lands or is dropped.
static func declared(combat: Combat, comb: Dictionary):
	if not comb.has("declared") or not shown():
		return
	var tiles: Array = comb.declared.get("tiles", [])
	if tiles.is_empty():
		return
	var first: Vector2 = combat.sprite_point({}, tiles[0])
	var relative := []
	for tile in tiles:
		if typeof(tile) == TYPE_VECTOR2I:
			relative.append(combat.sprite_point({}, tile) - first)
	var feel := spawn(combat, &"declared", first, {"points": relative, "on": comb, "seconds": INF,
		"colour": Color("ff9a3c") if comb.get("side", 0) != 0 else Color("ffd166")})
	if feel != null:
		feel.on_the_ground()


## A part of `target` struck: its outline flashing, over `tiles`.
static func part_struck(combat: Combat, tiles: Array, tint: Color):
	if tiles.is_empty():
		return
	var first: Vector2 = combat.sprite_point({}, tiles[0])
	var relative := []
	for tile in tiles:
		relative.append(combat.sprite_point({}, tile) - first)
	spawn(combat, &"outline", first, {"points": relative, "colour": tint})


## A zone just laid (Combat.lay_zone): it spreads out from `from` rather than
## appearing all at once - Combat.zone_tiles hands the board what has spread so
## far, and this keeps the board drawing until it has all.
static func zone_spreads(combat: Combat, zone_id: int, from: Vector2i, tiles: Array):
	if not shown() or tiles.is_empty():
		return
	var furthest := 0
	for tile in tiles:
		furthest = maxi(furthest, absi(tile.x - from.x) + absi(tile.y - from.y))
	combat.spreading_zones[zone_id] = {"from": from, "since": Time.get_ticks_msec()}
	var feel := spawn(combat, &"spread", combat.sprite_point({}, from), {"seconds": SPREAD_SECONDS_A_TILE * (furthest + 1) + 0.05,
		"element": zone_id})


## Somebody shoved across `at`: dust kicked up.
static func dust(combat: Combat, at: Vector2, strength: float = 1.0):
	spawn(combat, &"dust", at, {"colour": Color(0.78, 0.7, 0.58), "strength": strength})


## --- A rush that stops ---
##
## The proposals of 2026-11-17, section 2 (the designer: "Do a rush that stop"). Somebody shoved or dragged slides from where they
## were to where they end up, slowing as they skid, the dust kicked up at each tile as they pass it and a puff thrown up in front of
## them as they stop (Combat.apply_knockback); somebody who runs CHARGE_TILES or more and stops beside somebody of the other side
## skids the last of it, a little past the tile and back, with the same puff (CController, a walk's end). Leading Charge counts a
## charge the same way. Only the picture: where they stand is the rules' at once (CombatantSprite.skid). PROPOSAL.
const CHARGE_TILES := 3
const SKID_PUFF := 1.5


## `target` shoved or dragged from `from` to `to` (the middle of them, before and after), over `tiles` tiles.
static func shoved_skid(combat: Combat, target: Dictionary, from: Vector2, to: Vector2, tiles: int):
	var sprite = target.get("sprite")
	var feet := Vector2(0.0, Grid.TILE_SIZE * 0.3)
	if not shown() or sprite == null or not is_instance_valid(sprite) or not sprite is CombatantSprite or from == to:
		for i in tiles + 1:
			dust(combat, from.lerp(to, float(i) / float(maxi(tiles, 1))) + feet, 0.8)
		return
	felt[&"skidded"] = int(felt.get(&"skidded", 0)) + 1
	var way := to - from
	var seconds := CombatantSprite.skid_seconds(tiles)
	sprite.skid(way, from - to, seconds)
	# Each tile's dust as they pass it: the slide slows as 1 - (1 - t)², so tile i of n is passed at 1 - √(1 - i / n) of it. On a
	# tween of the fight's, so nothing is left to go off once it is gone.
	var timing := combat.create_tween().set_parallel(true)
	for i in tiles + 1:
		var share := float(i) / float(maxi(tiles, 1))
		var at := from.lerp(to, share) + feet
		timing.tween_callback(func(): dust(combat, at, 0.8)).set_delay(seconds * (1.0 - sqrt(maxf(1.0 - share, 0.0))))
	var ahead := to + feet + way.normalized() * Grid.TILE_SIZE * 0.3
	timing.tween_callback(func(): dust(combat, ahead, SKID_PUFF)).set_delay(seconds * 0.85)


## `mover` has run `tiles` tiles, the last of them along `way`, and stopped: beside somebody of the other side, a skid.
static func charge_stops(combat: Combat, mover: Dictionary, tiles: int, way: Vector2):
	if not shown() or tiles < CHARGE_TILES or way == Vector2.ZERO or not mover.get("alive", false) or mover.has("object"):
		return
	var sprite = mover.get("sprite")
	if sprite == null or not is_instance_valid(sprite) or not sprite is CombatantSprite:
		return
	var against := false
	for comb in combat.combatants:
		if comb.get("alive", false) and comb.get("side", -1) != mover.get("side", -2) and not comb.has("object") and combat._beside(mover, comb):
			against = true
			break
	if not against:
		return
	felt[&"charge_stopped"] = int(felt.get(&"charge_stopped", 0)) + 1
	sprite.skid(way)
	dust(combat, middle_of(combat, mover) + Vector2(0.0, Grid.TILE_SIZE * 0.3) + way.normalized() * Grid.TILE_SIZE * 0.3, SKID_PUFF)


## Somebody thrown or shoved into something solid at `at`: a thud, a ring of
## dust, and the view shaken.
static func thud(combat: Combat, at: Vector2):
	sound(combat, null, "impact_thud", {}, 0.0, at)
	combat.shake_camera(10.0)
	spawn(combat, &"dust", at, {"colour": Color(0.78, 0.7, 0.58), "strength": 1.6})
	spawn(combat, &"shockwave", at, {"colour": Color(0.85, 0.78, 0.65), "reach": Grid.TILE_SIZE * 0.8, "strength": 0.6})


## A puff of smoke at `at` - somebody vanishing, or arriving.
static func puff(combat: Combat, at: Vector2, tint: Color = Color(0.86, 0.86, 0.92)):
	spawn(combat, &"puff", at, {"colour": tint})


## `item_key` taken off `from` and carried to `to` - a steal, a loot: its icon
## flying across - into their belly, `belly` (MoveFeel.belly_of: devoured).
static func item_flies(combat: Combat, from: Dictionary, to: Dictionary, item_key: String, belly: bool = false):
	if not shown() or from.is_empty() or to.is_empty():
		return
	var icon: Texture2D = null
	if ItemDatabase.is_item(item_key):
		var item: ItemDefinition = ItemDatabase.item(item_key)
		icon = item.icon if item != null else null
	var start := middle_of(combat, from)
	var end := belly_of(combat, to) if belly else middle_of(combat, to)
	spawn(combat, &"item", start, {"points": [end - start], "texture": icon, "colour": Color("ffd166")})


## A summon bounding out of whoever called it, onto its tile.
static func bound_out(combat: Combat, caster: Dictionary, summoned: Dictionary):
	var sprite = summoned.get("sprite")
	if not shown() or sprite == null or not is_instance_valid(sprite) or caster.is_empty():
		return
	sprite.fly_in(middle_of(combat, caster) - middle_of(combat, summoned), 0.4, Grid.TILE_SIZE * 0.6)
	puff(combat, middle_of(combat, summoned), Color(1.0, 0.75, 0.5))


## Somebody thrown (Hurl): their drawing goes over on an arc from `from`, its
## shadow under it, and lands with a thud and a ring of dust.
static func thrown(combat: Combat, body: Dictionary, from: Vector2):
	var sprite = body.get("sprite")
	if not shown() or sprite == null or not is_instance_valid(sprite):
		return
	var at := middle_of(combat, body)
	var flight := 0.45
	sprite.fly_in(from - at, flight, Grid.TILE_SIZE * 0.9)
	spawn(combat, &"lift", at, {"seconds": flight, "reach": Grid.TILE_SIZE * 0.35, "text": "shadow"})
	await combat.get_tree().create_timer(flight).timeout
	if is_instance_valid(combat):
		thud(combat, at)


## A shudder through `target`'s drawing - a mind struck.
static func _wobble(target: Dictionary):
	var sprite = target.get("sprite")
	if sprite != null and is_instance_valid(sprite):
		sprite.wobble(0.6)


## `target`'s drawing dipping - their legs cut.
static func _dip(target: Dictionary):
	var sprite = target.get("sprite")
	if sprite != null and is_instance_valid(sprite):
		sprite.dip(0.4)


## `target`'s drawing lifting off the ground a moment, its shadow under it.
static func _lift(target: Dictionary):
	var sprite = target.get("sprite")
	if sprite != null and is_instance_valid(sprite):
		sprite.fly_in(Vector2(0.0, -Grid.TILE_SIZE * 0.3), 0.6, Grid.TILE_SIZE * 0.25)


## --- Erysichthon, until he is drawn ---
##
## Placeholders for his moves until his artist draws and animates him (the designer, 2026-12-05: "Sure let's try all of this",
## of the proposals that day, the Feast as they pictured it - "the screen can grow dark as shadows of it spread towards each
## player slowly, before damaging them all at once"). Claw rakes four lines across, the other way each time (ImpactLook RAKE);
## Chomp's jaws snap shut (JAWS); Feast drains the light and sends a shadow crawling to everybody, which bite all at once, the
## world slowed a beat, and bring what they took back along themselves (feast, from Projectile.fly for ProjectileStyle SHADOWS:
## the bite waits on them); Gate Devour's tongue lashes out to the caster (ProjectileLook TONGUE) and the spell cracks into
## shards in its gate's colour, dragged into his belly (spell_devoured); health he drains comes in along a thin red thread, the
## devoured end of their bar flashing, a stat as a mote of light, an item flying in (drained, item_flies); whoever he swallows
## shrinks into him with a gulp (gulped) and comes heaving back out (heaved); a phase dims the screen and lights his eyes
## (phase_begins, CombatantSprite.set_eyes_glow), and Reeling tilts and wobbles him (CombatantSprite.set_reeling). Only to look
## at, nothing rolled; every number PROPOSAL.

## Feast: how long the shadows crawl before they bite, the bite, and their going home with what they took (seconds); how dark the
## board grows; the beat the world is slowed as they bite, and the shake.
const FEAST_CRAWL_SECONDS := 1.5
const FEAST_BITE_SECONDS := 0.3
const FEAST_BACK_SECONDS := 1.0
const FEAST_DARK := 0.55
const FEAST_SLOW_SECONDS := 0.35
const FEAST_SHAKE := 16.0
## A phase beginning: how dark the screen goes, and how long it takes to come back.
const PHASE_DIM := 0.5
const PHASE_DIM_SECONDS := 1.4
## The red of what is devoured, and the shadows' own colour.
const DEVOURED_RED := Color(0.85, 0.08, 0.1)
const SHADOW_COLOUR := Color(0.05, 0.02, 0.07)
## How long a swallowed body takes to come heaving back out, and how high it goes.
const HEAVE_SECONDS := 0.5
const HEAVE_TILES := 1.1
## His belly torn open (belly_torn; the designer, 2026-12-11, B1 of that day's suggestions): the green of what bursts out of it, the
## beat the world is slowed and the shake; then what it held flies home (given_back), the first this long after the burst and each
## of the rest this much after the one before, over GIVEN_BACK_SECONDS.
const BELLY_GREEN := Color(0.55, 0.78, 0.22)
const BELLY_SLOW_SECONDS := 0.45
const BELLY_SHAKE := 20.0
const GIVEN_BACK_LEAD := 0.3
const GIVEN_BACK_EACH := 0.12
const GIVEN_BACK_SECONDS := 0.85
## Fed from a tree (eaten_from; T3 of the same day): how long the green thread from the tree to him lasts.
const EATEN_THREAD_SECONDS := 1.0

## Whether each raker's last rake went the other way (by id), so the next goes back across.
static var _raked := {}

## --- His pictures, when they come ---
##
## A slot each (the designer, 2026-12-06: "yes make the picture slots"): a picture saved at one of these paths is drawn in place of
## what the code draws for it, and nothing else changes - when it plays, where, how long, how it fades. Drawn at its own size, a
## tile being 256 pixels across (as the figures are), unless said otherwise. Framed (the claw, the jaws, the mote, the shard, the
## eye): a picture exactly a whole number of times as wide as it is tall, two or more, is a strip of square frames, played once
## through over the look (the eye's round and round, once a second); anything else is a still. Laid along (the tongue, the
## shadow, the thread): one picture stretched along the line from its left end (where it comes from) to its right (its tip), its
## own height across, bending as the line sways. Draw in white what is tinted: the mote (gold) and the shard (its gate's colour).
## The release check lists every one still empty (release_report.md, "Pictures still to draw"). Every size and rule PROPOSAL.
## Claw (ImpactLook RAKE): the marks raking down to the right; turned over left to right when he rakes back the other way.
const RAKE_PICTURE := "res://art/fx/erysichthon/claw_rake.png"
## Chomp (JAWS), and the jaws at each Feast shadow's tip: the upper jaw, teeth pointing down, their tips along its bottom edge; the
## lower jaw is the same turned upside down. A Feast's are drawn at 0.6 of its size.
const JAWS_PICTURE := "res://art/fx/erysichthon/chomp_jaws.png"
## Gate Devour (ProjectileLook TONGUE): laid along from his mouth to the caster, its tip at the right.
const TONGUE_PICTURE := "res://art/fx/erysichthon/tongue.png"
## Feast (ProjectileStyle SHADOWS): one shadow, laid along from him to each it crawls to, its jaws at the right.
const FEAST_SHADOW_PICTURE := "res://art/fx/erysichthon/feast_shadow.png"
## Health drained (Vitality Devour, Chomp): the thread, laid along from them (left) to his belly (right).
const THREAD_PICTURE := "res://art/fx/erysichthon/drain_thread.png"
## A mote: a stat drained flying into him, with its trail (at its own size); what runs along the thread (0.3 of it); what a
## Feast's shadows bring home (0.6). Tinted.
const MOTE_PICTURE := "res://art/fx/erysichthon/drain_mote.png"
## A spell devoured (Gate Devour): each of its shards, drawn the size of the shard and turning as it flies. Tinted.
const SHARD_PICTURE := "res://art/fx/erysichthon/devoured_shard.png"
## His glowing eyes (CombatantSprite._Eyes, from his first phase): one, its middle on each eye, its light added (black is nothing),
## at its own size in his picture's pixels, a little bigger and steadier with each phase.
const EYE_PICTURE := "res://art/fx/erysichthon/eye_glow.png"
## His belly torn open (belly_torn): the burst out of it, its middle on the belly's, at its own size (a tile 256 pixels across).
## Framed. Beside it, a "belly_torn" animation in his own frames, if he has one, is him doubling over (CombatantSprite.double_over).
const BELLY_BURST_PICTURE := "res://art/fx/erysichthon/belly_burst.png"

## The slots' pictures read so far (path -> Texture2D, or null while there is none). A suite may put one in.
static var pictures := {}
## How many times each slot's picture was drawn (by path), for a suite.
static var pictured := {}


## The picture saved in slot `path`, or null while there is none (the code draws its own meanwhile).
static func picture(path: String) -> Texture2D:
	if not pictures.has(path):
		pictures[path] = load(path) if ResourceLoader.exists(path) else null
	return pictures[path]


## The part of `drawing` to show `t` (0 to 1) of the way through: a frame of a strip of square frames, or the whole of a still.
static func frame_of(drawing: Texture2D, t: float) -> Rect2:
	var size := drawing.get_size()
	var frames := roundi(size.x / maxf(size.y, 1.0))
	if frames < 2 or absf(size.x - size.y * float(frames)) > 0.5:
		return Rect2(Vector2.ZERO, size)
	var index := clampi(int(t * float(frames)), 0, frames - 1)
	return Rect2(Vector2(size.y * float(index), 0.0), Vector2(size.y, size.y))


## Slot `path`'s picture drawn on `on` with its middle at `at`, turned `angle`, `size` times its own size (its frame at `t`),
## `tint` over it; `flip` turns it over left to right, `upside` top to bottom. False, drawing nothing, while the slot is empty.
static func draw_picture(on: CanvasItem, path: String, at: Vector2, angle: float, size: float, tint: Color, t: float,
		flip := false, upside := false) -> bool:
	var drawing := picture(path)
	if drawing == null:
		return false
	var part := frame_of(drawing, t)
	on.draw_set_transform(at, angle, Vector2(-size if flip else size, -size if upside else size))
	on.draw_texture_rect_region(drawing, Rect2(-part.size / 2.0, part.size), part, tint)
	on.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	pictured[path] = int(pictured.get(path, 0)) + 1
	return true


## Slot `path`'s picture laid along `line` on `on`: its left end at the line's first point and its right at its last, its own
## height across (`thick` times it), bending with the line, `tint` over it. False, drawing nothing, while the slot is empty.
static func draw_along(on: CanvasItem, path: String, line: PackedVector2Array, tint: Color, thick := 1.0) -> bool:
	var drawing := picture(path)
	if drawing == null:
		return false
	if line.size() < 2:
		return true
	var half := drawing.get_size().y * thick * 0.5
	var lengths := [0.0]
	for i in range(1, line.size()):
		lengths.append(float(lengths[i - 1]) + line[i - 1].distance_to(line[i]))
	var total: float = lengths[lengths.size() - 1]
	if total < 1.0:
		return true
	for i in line.size() - 1:
		var up_a := _across(line, i) * half
		var up_b := _across(line, i + 1) * half
		var u0: float = float(lengths[i]) / total
		var u1: float = float(lengths[i + 1]) / total
		on.draw_polygon(PackedVector2Array([line[i] + up_a, line[i + 1] + up_b, line[i + 1] - up_b, line[i] - up_a]),
			PackedColorArray([tint]), PackedVector2Array([Vector2(u0, 0.0), Vector2(u1, 0.0), Vector2(u1, 1.0), Vector2(u0, 1.0)]), drawing)
	pictured[path] = int(pictured.get(path, 0)) + 1
	return true


## Which way is up from `line` at its `i`th point, a length of one: square to the line there (to its left, going along it),
## halfway between its two ways at a bend.
static func _across(line: PackedVector2Array, i: int) -> Vector2:
	var before := line[i] - line[maxi(i - 1, 0)]
	var after := line[mini(i + 1, line.size() - 1)] - line[i]
	var way := before.normalized() + after.normalized()
	if way.length() < 0.001:
		way = after if after.length() > 0.001 else before
	return way.normalized().orthogonal()


## Where `comb`'s belly is on the board - the middle of its part, or of them while it has none.
static func belly_of(combat: Combat, comb: Dictionary) -> Vector2:
	if comb.is_empty() or not comb.has("position"):
		return Vector2.ZERO
	if not comb.has("belly") or not comb.has("parts"):
		return middle_of(combat, comb)
	var index: int = int(comb.belly.get("index", -1))
	if index < 0 or index >= comb.parts.size() or comb.parts[index] == null:
		return middle_of(combat, comb)
	var sum := Vector2.ZERO
	var count := 0
	for cell in comb.parts[index].tiles:
		sum += combat.sprite_point({}, comb.position + Combat._folded(comb, cell))
		count += 1
	return sum / float(count) if count > 0 else middle_of(combat, comb)


## Feast: the board grows dark and a shadow crawls from `user` to each of `reaching`, jaws opening at its tip, for
## FEAST_CRAWL_SECONDS; then they bite, all at once, the world slowed a beat - which is when this returns, so the blows land
## then - and they go home with what they took as the light comes back.
static func feast(combat: Combat, user: Dictionary, skill: SkillDefinition, reaching: Array) -> void:
	if not shown() or user.is_empty() or not user.has("position"):
		return
	var from := middle_of(combat, user)
	var ends := []
	for target in reaching:
		if typeof(target) == TYPE_DICTIONARY and target.has("position"):
			ends.append(middle_of(combat, target) - from)
	var shadows := spawn(combat, &"feast", from, {"points": ends, "colour": DEVOURED_RED,
		"seconds": FEAST_CRAWL_SECONDS + FEAST_BITE_SECONDS + FEAST_BACK_SECONDS})
	if shadows == null:
		return
	felt[&"feasted"] = int(felt.get(&"feasted", 0)) + 1
	var sprite = user.get("sprite")
	if sprite != null and is_instance_valid(sprite) and sprite is CombatantSprite:
		sprite.eyes_over(true)
	SoundFollows.give_way(FEAST_CRAWL_SECONDS)
	sound(combat, skill.travel_sound, "travel_spray", user, -4.0)
	# On the fight's own clock, as the shadows are: slower in slow motion, held while the game is.
	await combat.get_tree().create_timer(FEAST_CRAWL_SECONDS, false).timeout
	if not is_instance_valid(combat) or not combat.is_inside_tree():
		return
	sound(combat, skill.impact_sound, "impact_physical", user)
	combat.shake_camera(FEAST_SHAKE)
	combat.slow_motion(FEAST_SLOW_SECONDS, Combat.HIT_STOP_SLOW)
	if sprite != null and is_instance_valid(sprite) and sprite is CombatantSprite:
		sprite.squash(Vector2.DOWN)
		combat.get_tree().create_timer(FEAST_BITE_SECONDS + FEAST_BACK_SECONDS, false).timeout.connect(func(): _eyes_back(sprite))


## `sprite`'s eyes back among the figures, once a Feast's dark has gone.
static func _eyes_back(sprite):
	if sprite != null and is_instance_valid(sprite) and sprite is CombatantSprite:
		sprite.eyes_over(false)


## `devourer` drains `what` of `target` (&"health" or &"stat"): health pulled in along a thin red thread, the devoured end of
## their bar flashing (CController.flash_devoured); a stat as a mote of light flying into the belly.
static func drained(combat: Combat, devourer: Dictionary, target: Dictionary, what: StringName):
	if not shown() or devourer.is_empty() or target.is_empty() or not target.has("position"):
		return
	var at := middle_of(combat, target)
	var into := belly_of(combat, devourer) - at
	if what == &"health":
		felt[&"threaded"] = int(felt.get(&"threaded", 0)) + 1
		spawn(combat, &"thread", at, {"points": [into], "colour": DEVOURED_RED})
		if combat.controller != null and combat.controller.has_method("flash_devoured"):
			combat.controller.flash_devoured(target)
		return
	felt[&"essence"] = int(felt.get(&"essence", 0)) + 1
	spawn(combat, &"essence", at, {"points": [into], "colour": Color("ffd166")})


## The spell `caster` was casting, devoured by `devourer` (Gate Devour): its glyph cracks over them and goes to shards in its
## gate's colour, dragged into the belly.
static func spell_devoured(combat: Combat, devourer: Dictionary, caster: Dictionary, spell: SkillDefinition):
	if not shown() or caster.is_empty() or not caster.has("position") or devourer.is_empty():
		return
	felt[&"spell_devoured"] = int(felt.get(&"spell_devoured", 0)) + 1
	var at := head_of(combat, caster)
	spawn(combat, &"devoured", at, {"points": [belly_of(combat, devourer) - at],
		"colour": Stats.gate_colour(spell.spell_slot_level if spell != null else 1)})
	sound(combat, null, "impact_shatter", caster, -4.0)


## `eater` snapping something thrown out of the air and swallowing it (a Rotten Fruit, Combat "Thrown to be eaten"): it
## squashes down on it, and gulps.
static func snapped_up(combat: Combat, eater: Dictionary):
	if not shown() or eater.is_empty():
		return
	felt[&"snapped_up"] = int(felt.get(&"snapped_up", 0)) + 1
	var big = eater.get("sprite")
	if big != null and is_instance_valid(big) and big is CombatantSprite:
		big.squash(Vector2.DOWN)
	sound(combat, null, "impact_earth", eater, -3.0)


## `swallowed` taken into `swallower`: their picture shrinks into its belly and is gone, and it gulps.
static func gulped(combat: Combat, swallower: Dictionary, swallowed: Dictionary):
	if not shown() or swallowed.is_empty() or not swallowed.has("position") or swallower.is_empty():
		return
	felt[&"gulped"] = int(felt.get(&"gulped", 0)) + 1
	var sprite = swallowed.get("sprite")
	var frame: Dictionary = sprite.current_frame() if sprite != null and is_instance_valid(sprite) and sprite is CombatantSprite else {}
	var size := absf(sprite.scale.x) if sprite != null and is_instance_valid(sprite) else 1.0
	var calibration: Vector2 = frame.get("art_scale", Vector2.ONE)
	var at := middle_of(combat, swallowed) + Vector2(frame.get("offset", Vector2.ZERO)) * size * calibration
	spawn(combat, &"gulp", at, {"points": [belly_of(combat, swallower) - at], "texture": frame.get("texture"),
		"region": frame.get("region", Rect2()), "art_scale": calibration, "text": "flip" if frame.get("flip", false) else "", "strength": size,
		"colour": swallowed.get("tint", Color.WHITE)})
	var big = swallower.get("sprite")
	if big != null and is_instance_valid(big) and big is CombatantSprite:
		big.squash(Vector2.DOWN)
	sound(combat, null, "impact_earth", swallower, -3.0)


## `devourer`'s belly torn open (Combat._break_part; the designer, 2026-12-11, B1): a burst of green out of it and a rip
## (SoundBank belly_torn, a stand-in while empty), the world slowed a beat and shaken, and him doubling over.
static func belly_torn(combat: Combat, devourer: Dictionary):
	if not shown() or devourer.is_empty() or not devourer.has("position"):
		return
	felt[&"belly_torn"] = int(felt.get(&"belly_torn", 0)) + 1
	var at := belly_of(combat, devourer)
	# As big as the belly: Erysichthon's, two tiles a side, bursts twice as wide as a tile's would.
	var index: int = int(devourer.get("belly", {}).get("index", -1))
	var tiles: int = devourer.parts[index].tiles.size() if devourer.has("parts") and index >= 0 and index < devourer.parts.size() else 1
	spawn(combat, &"belly_burst", at, {"colour": BELLY_GREEN, "strength": sqrt(float(maxi(tiles, 1)))})
	puff(combat, at, BELLY_GREEN)
	sound(combat, GameSounds.stream(&"belly_torn"), "belly_torn", devourer)
	combat.shake_camera(BELLY_SHAKE)
	combat.slow_motion(BELLY_SLOW_SECONDS, Combat.HIT_STOP_SLOW)
	var sprite = devourer.get("sprite")
	if sprite != null and is_instance_valid(sprite) and sprite is CombatantSprite:
		sprite.double_over()


## What `record` held of `owner`'s, seen going home out of `devourer`'s belly (Combat.give_back_all; B2): maximum health as red
## motes into them, an attribute as a gold one, a spell as shards in its gate's colour coming together over them, an item flying
## back. The `order`th thing to go, so they go one after another. Nothing for a meal or anybody swallowed (they fall out).
static func given_back(combat: Combat, devourer: Dictionary, owner: Dictionary, record: Dictionary, order: int):
	if not shown() or devourer.is_empty() or owner.is_empty() or not owner.has("position") or not devourer.has("position"):
		return
	var kind: String = record.get("kind", "")
	if not kind in ["max_hp", "stat", "spell", "item"]:
		return
	felt[&"given_back"] = int(felt.get(&"given_back", 0)) + 1
	var from := belly_of(combat, devourer)
	await combat.get_tree().create_timer(GIVEN_BACK_LEAD + GIVEN_BACK_EACH * float(order), false).timeout
	if not is_instance_valid(combat) or not combat.is_inside_tree() or not owner.has("position"):
		return
	var to := middle_of(combat, owner)
	match kind:
		"max_hp":
			spawn(combat, &"essence", from, {"points": [to - from], "colour": DEVOURED_RED, "seconds": GIVEN_BACK_SECONDS})
		"stat":
			spawn(combat, &"essence", from, {"points": [to - from], "colour": Color("ffd166"), "seconds": GIVEN_BACK_SECONDS})
		"spell":
			var spell: SkillDefinition = SkillDatabase.skills.get(String(record.get("key", "")))
			var over := head_of(combat, owner)
			spawn(combat, &"devoured", from, {"points": [over - from], "text": "back", "seconds": GIVEN_BACK_SECONDS + 0.3,
				"colour": Stats.gate_colour(spell.spell_slot_level if spell != null else 1)})
		"item":
			var icon: Texture2D = null
			if ItemDatabase.is_item(String(record.get("key", ""))):
				var item: ItemDefinition = ItemDatabase.item(String(record.key))
				icon = item.icon if item != null else null
			spawn(combat, &"item", from, {"points": [to - from], "texture": icon, "colour": Color("ffd166"), "seconds": GIVEN_BACK_SECONDS})


## `eater` fed from `thing` (Combat._eat_from; the designer, 2026-12-11, T3): a green thread from it to him, pulled in, motes off
## him and a mend's sound; and, `healed` (what it gave him) above nothing, his bars lit green a moment (CController.flash_healed,
## combat_ui.flash_boss_health).
static func eaten_from(combat: Combat, eater: Dictionary, thing: Dictionary, healed: int):
	if not shown() or eater.is_empty() or thing.is_empty() or not thing.has("position") or not eater.has("position"):
		return
	felt[&"eaten_from"] = int(felt.get(&"eaten_from", 0)) + 1
	var from := middle_of(combat, thing)
	spawn(combat, &"thread", from, {"points": [belly_of(combat, eater) - from], "colour": Projectile.MEND, "text": "mend",
		"seconds": EATEN_THREAD_SECONDS})
	spawn(combat, &"motes", middle_of(combat, eater), {"colour": Projectile.MEND, "on": eater, "on_offset": combat.drawing_offset(eater)})
	sound(combat, null, "impact_mend", eater, -2.0)
	if healed <= 0:
		return
	if combat.controller != null and combat.controller.has_method("flash_healed"):
		combat.controller.flash_healed(eater)
	if combat.game_ui != null and combat.game_ui.has_method("flash_boss_health"):
		combat.game_ui.flash_boss_health(eater, Projectile.MEND)


## `rider` let out of `swallower` (heaved up, torn out, or a body that died in there): they come out of its belly in an arc and
## land with a thud - a body lying where it lands.
static func heaved(combat: Combat, rider: Dictionary, swallower: Dictionary):
	var sprite = rider.get("sprite")
	if not shown() or sprite == null or not is_instance_valid(sprite) or swallower.is_empty() or not rider.has("position"):
		return
	felt[&"heaved"] = int(felt.get(&"heaved", 0)) + 1
	var from := belly_of(combat, swallower)
	var at := middle_of(combat, rider)
	sprite.fly_in(from - at, HEAVE_SECONDS, Grid.TILE_SIZE * HEAVE_TILES, not rider.get("alive", true))
	puff(combat, from, Color(0.55, 0.68, 0.35))
	var big = swallower.get("sprite")
	if big != null and is_instance_valid(big) and big is CombatantSprite:
		big.squash(Vector2.UP)
	await combat.get_tree().create_timer(HEAVE_SECONDS, false).timeout
	if is_instance_valid(combat) and combat.is_inside_tree():
		thud(combat, at)


## A phase of `comb`'s begins (Combat._begin_phase): the screen dims a moment, and its eyes glow, brighter with each phase.
## The eyes whatever is shown, so a fight caught up with has them too.
static func phase_begins(combat: Combat, comb: Dictionary):
	var sprite = comb.get("sprite")
	if sprite != null and is_instance_valid(sprite) and sprite is CombatantSprite:
		sprite.set_eyes_glow(int(comb.get("phase", 1)))
	var layer := _overlay(combat)
	if layer == null:
		return
	felt[&"phase"] = int(felt.get(&"phase", 0)) + 1
	var dim := ColorRect.new()
	dim.color = Color(0.03, 0.0, 0.02, 0.0)
	dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	layer.add_child(dim)
	var fade := dim.create_tween()
	fade.tween_property(dim, "color:a", PHASE_DIM, 0.25).set_ease(Tween.EASE_OUT)
	fade.tween_interval(0.45)
	fade.tween_property(dim, "color:a", 0.0, PHASE_DIM_SECONDS).set_ease(Tween.EASE_IN_OUT)
	fade.tween_callback(dim.queue_free)


## --- Over the whole screen ---


## The layer the screen's own flashes and faces go on - made on the fight the
## first time it is wanted.
static func _overlay(combat: Combat) -> CanvasLayer:
	if not shown() or combat == null or not is_instance_valid(combat) or not combat.is_inside_tree():
		return null
	var layer: CanvasLayer = combat.get_node_or_null("MoveFeelOverlay")
	if layer == null:
		layer = CanvasLayer.new()
		layer.name = "MoveFeelOverlay"
		layer.layer = OVERLAY_LAYER
		combat.add_child(layer)
	return layer


## The whole screen flashing `tint` and fading over `seconds` - a white-out, a
## roar's pulse.
static func screen_flash(combat: Combat, tint: Color, seconds: float):
	var layer := _overlay(combat)
	# As bright as the player wants (Comfort, Options): at nothing, no flash at all.
	tint.a *= Comfort.share(Comfort.FLASHES)
	if layer == null or tint.a <= 0.004:
		return
	var flash := ColorRect.new()
	flash.color = tint
	flash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	flash.set_anchors_preset(Control.PRESET_FULL_RECT)
	layer.add_child(flash)
	var fade := flash.create_tween()
	fade.tween_property(flash, "modulate:a", 0.0, seconds).set_ease(Tween.EASE_IN)
	fade.tween_callback(flash.queue_free)


## `condition` just put on `target`: its mark pops up over them and flies into
## their condition strip on the HUD (combat_ui.condition_point) - or, with no
## strip up for them, only pops and fades.
static func condition_put(combat: Combat, target: Dictionary, condition: ConditionDefinition, helpful: bool):
	var layer := _overlay(combat)
	if layer == null or condition == null or target.is_empty():
		return
	var board := combat.combatant_layer()
	var from: Vector2 = board.get_global_transform_with_canvas() * head_of(combat, target)
	var to = null
	if combat.game_ui != null and combat.game_ui.has_method("condition_point"):
		to = combat.game_ui.condition_point(target)
	var mark := _ConditionMark.new()
	mark.tint = ConditionStrip.HELPFUL if helpful else ConditionStrip.HARMFUL
	mark.letters = ConditionStrip.tag_of(condition)
	mark.position = from
	mark.scale = Vector2.ZERO
	layer.add_child(mark)
	var flight := mark.create_tween()
	flight.tween_property(mark, "scale", Vector2.ONE * 1.3, MARK_POP_SECONDS * 0.6).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	flight.tween_property(mark, "scale", Vector2.ONE, MARK_POP_SECONDS * 0.4)
	flight.tween_interval(MARK_HOLD_SECONDS)
	if to is Vector2:
		flight.tween_property(mark, "position", to, MARK_FLY_SECONDS).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN_OUT)
		flight.parallel().tween_property(mark, "scale", Vector2.ONE * 0.55, MARK_FLY_SECONDS)
		flight.tween_property(mark, "modulate:a", 0.0, 0.12)
	else:
		flight.tween_property(mark, "position:y", from.y - 40.0, MARK_FLY_SECONDS)
		flight.parallel().tween_property(mark, "modulate:a", 0.0, MARK_FLY_SECONDS)
	flight.tween_callback(mark.queue_free)


## A boss staggered: a crack across its stagger bar on the HUD.
static func staggered(combat: Combat, comb: Dictionary):
	if not shown() or combat.game_ui == null or not combat.game_ui.has_method("crack_stagger_bar"):
		return
	combat.game_ui.crack_stagger_bar(comb)


## --- Drawn ---


## Moved down onto the ground: over the map's tiles, under everybody standing
## on them and the board's own marks - first among the map's children.
func on_the_ground():
	var map := get_parent().get_parent() if get_parent() != null else null
	if map == null:
		return
	reparent(map)
	map.move_child(self, 0)
	z_as_relative = true
	z_index = 0


func _ready():
	_rng.seed = hash([kind, position.round(), element, text])
	match kind:
		&"glow":
			# Light on whatever is about it, over the dark: added, never shaded.
			var add := CanvasItemMaterial.new()
			add.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
			add.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
			material = add
		&"burst":
			_build_burst()
		&"puff", &"dust":
			_scatter(int(8 * strength) + 4, Grid.TILE_SIZE * 0.12, 30.0, 110.0, -30.0, Vector2(0.18, 0.32))
		&"shatter":
			_scatter(14, Grid.TILE_SIZE * 0.1, 260.0, 520.0, 500.0, Vector2(0.05, 0.12), true)
		&"rock_break":
			_scatter(10, Grid.TILE_SIZE * 0.08, 180.0, 420.0, 900.0, Vector2(0.05, 0.1), true)
		&"spark_beside":
			_scatter(12, Grid.TILE_SIZE * 0.05, 250.0, 520.0, 1100.0, Vector2(0.02, 0.04))
			for bit in _bits:
				bit.v.y = -absf(bit.v.y)
		&"code_scatter":
			_scatter(12, Grid.TILE_SIZE * 0.1, 120.0, 300.0, 0.0, Vector2(0.06, 0.09))
		&"motes", &"column", &"rise":
			_rise(12, Grid.TILE_SIZE * 0.3)
		&"fire_ring", &"wildfire":
			_scatter(18, Grid.TILE_SIZE * 0.2, 40.0, 120.0, -260.0, Vector2(0.03, 0.06))
		&"storm":
			_forks(5, reach * 0.9)
		&"shards_gather":
			for i in 10:
				var angle := TAU * float(i) / 10.0 + _rng.randf_range(-0.2, 0.2)
				_bits.append({"p": Vector2.from_angle(angle) * Grid.TILE_SIZE * _rng.randf_range(0.8, 1.3), "a": _rng.randf_range(0.0, TAU),
					"r": Grid.TILE_SIZE * _rng.randf_range(0.06, 0.11)})
		&"cut_ring":
			for i in 6:
				var angle := TAU * float(i) / 6.0
				_bits.append({"p": Vector2.from_angle(angle) * reach * _rng.randf_range(0.35, 0.8), "a": angle})
		&"item":
			pass
		&"belly_burst":
			# Bile flung out of the tear, falling as it goes.
			_scatter(int(18 * strength), Grid.TILE_SIZE * 0.1 * strength, 180.0 * strength, 560.0 * strength, 900.0, Vector2(0.03, 0.07) * sqrt(strength))
		&"devoured":
			for i in 9:
				var angle := TAU * float(i) / 9.0 + _rng.randf_range(-0.25, 0.25)
				_bits.append({"p": Vector2.from_angle(angle) * Grid.TILE_SIZE * _rng.randf_range(0.08, 0.34), "a": _rng.randf_range(0.0, TAU),
					"r": Grid.TILE_SIZE * _rng.randf_range(0.05, 0.09), "delay": _rng.randf_range(0.0, 0.18), "spin": _rng.randf_range(-7.0, 7.0)})


## Its bits flung out from the middle: `count` of them, from within `spread`, at
## `slow` to `fast` pixels a second, pulled down at `pull`, sized within `sizes`
## (shares of a tile) - turning, for shards.
func _scatter(count: int, spread: float, slow: float, fast: float, pull: float, sizes: Vector2, turning: bool = false):
	for i in count:
		var angle := _rng.randf_range(0.0, TAU)
		_bits.append({"p": Vector2.from_angle(angle) * _rng.randf_range(0.0, spread),
			"v": Vector2.from_angle(angle) * _rng.randf_range(slow, fast), "g": pull,
			"r": Grid.TILE_SIZE * _rng.randf_range(sizes.x, sizes.y), "life": _rng.randf_range(0.6, 1.0),
			"spin": _rng.randf_range(-9.0, 9.0) if turning else 0.0, "a": _rng.randf_range(0.0, TAU)})


## Motes rising off somebody, from across `width`.
func _rise(count: int, width: float):
	for i in count:
		_bits.append({"p": Vector2(_rng.randf_range(-width, width) * 0.5, _rng.randf_range(-Grid.TILE_SIZE * 0.1, Grid.TILE_SIZE * 0.3)),
			"v": Vector2(_rng.randf_range(-12.0, 12.0), -_rng.randf_range(90.0, 190.0)), "g": 0.0,
			"r": Grid.TILE_SIZE * _rng.randf_range(0.015, 0.035), "life": _rng.randf_range(0.6, 1.0), "spin": 0.0,
			"a": _rng.randf_range(0.0, TAU)})


## Jagged forks out from the middle, for lightning and a storm.
func _forks(count: int, length: float):
	for i in count:
		var angle := TAU * float(i) / float(count) + _rng.randf_range(-0.4, 0.4)
		var line := PackedVector2Array([Vector2.ZERO])
		var steps := 5
		for step in range(1, steps + 1):
			var along := Vector2.from_angle(angle) * length * float(step) / float(steps)
			line.append(along + Vector2.from_angle(angle + PI / 2.0) * _rng.randf_range(-length * 0.12, length * 0.12))
		_bits.append({"line": line, "flicker": _rng.randf_range(0.0, 1.0)})


func _build_burst():
	var tile := float(Grid.TILE_SIZE)
	var many := maxi(int(16.0 * strength), 6)
	match element:
		Damage.Type.FIRE:
			_scatter(many, tile * 0.14, 30.0, 90.0, -320.0, Vector2(0.025, 0.05))
		Damage.Type.WATER:
			_scatter(many, tile * 0.08, 200.0, 380.0, 1200.0, Vector2(0.02, 0.035))
			for bit in _bits:
				bit.v.y -= 260.0
		Damage.Type.EARTH:
			_scatter(many, tile * 0.08, 160.0, 360.0, 1100.0, Vector2(0.025, 0.05), true)
			for bit in _bits:
				bit.v.y -= 220.0
		Damage.Type.POISON:
			_scatter(many / 2 + 3, tile * 0.18, 10.0, 40.0, -140.0, Vector2(0.03, 0.06))
		Damage.Type.ICE:
			_scatter(many, tile * 0.05, 260.0, 480.0, 0.0, Vector2(0.05, 0.1), true)
			for bit in _bits:
				bit.a = bit.v.angle()
		Damage.Type.PRESSURE:
			_scatter(many / 2 + 2, tile * 0.42, 120.0, 220.0, 0.0, Vector2(0.03, 0.05))
			# Drawn in, not thrown out: what is crushed goes to the middle.
			for bit in _bits:
				bit.v = -bit.v
		Damage.Type.METAL:
			_scatter(many, tile * 0.05, 380.0, 680.0, 1400.0, Vector2(0.01, 0.02))
			for bit in _bits:
				bit.v.y -= 200.0
		Damage.Type.ACID:
			_scatter(many / 2 + 4, tile * 0.16, 20.0, 90.0, 700.0, Vector2(0.02, 0.035))
			_rise(6, tile * 0.4)
		Damage.Type.IDOL, -2:
			_rise(many, tile * 0.5)
		Damage.Type.PLASMA:
			# Lightning is plasma: its forks, round a bright heart.
			_forks(5, tile * 0.55)
		_:
			pass


func _process(delta: float):
	_clock += delta
	if not on.is_empty():
		var sprite = on.get("sprite")
		if sprite != null and is_instance_valid(sprite):
			position = sprite.position + on_offset
	match kind:
		&"mark":
			# Gone over its rounds, faded round by round.
			if combat == null or not is_instance_valid(combat) or combat.round_number - _born_round >= MARK_ROUNDS:
				queue_free()
				return
		&"declared":
			# Until it lands, or is dropped.
			if combat == null or not is_instance_valid(combat) or not on.get("alive", false) or not on.has("declared"):
				queue_free()
				return
		&"thread":
			# The devoured end of their bar flashing meanwhile (CController.flash_devoured).
			if combat != null and is_instance_valid(combat) and combat.controller != null:
				combat.controller.queue_redraw()
		&"spread":
			if combat != null and is_instance_valid(combat) and combat.controller != null:
				combat.controller.queue_redraw()
			if _clock >= seconds:
				if combat != null and is_instance_valid(combat):
					combat.spreading_zones.erase(element)
					if combat.controller != null:
						combat.controller.queue_redraw()
				queue_free()
			return
	if _clock >= seconds:
		queue_free()
		return
	queue_redraw()


## Where `bit` is, `s` seconds in.
static func _at(bit: Dictionary, s: float) -> Vector2:
	return bit.p + bit.v * s + Vector2(0.0, 0.5 * bit.g * s * s)


func _draw():
	var t := clampf(_clock / seconds, 0.0, 1.0) if seconds < INF else 0.0
	var tile := float(Grid.TILE_SIZE)
	match kind:
		&"burst":
			_draw_burst(t)
		&"muzzle":
			_draw_muzzle(t)
		&"glyph":
			_draw_glyph(Vector2.ZERO, tile * (0.32 + 0.22 * t), t * 4.0, Color(colour, 1.0 - t), 2.0 + 3.0 * (1.0 - t))
		&"swish":
			var angle := toward.angle()
			var reached := minf(t / 0.5, 1.0)
			_draw_band(Vector2.ZERO - toward * tile * 0.3, tile * 0.42, angle - 1.0, angle - 1.0 + 2.0 * reached, 10.0 * (1.0 - t), 1.0,
				Color(1, 1, 1, 0.7 * (1.0 - t)))
		&"roar":
			for i in 3:
				var own := clampf((t - 0.12 * i) / 0.75, 0.0, 1.0)
				if own <= 0.0 or own >= 1.0:
					continue
				var angle := toward.angle()
				draw_arc(Vector2.ZERO, tile * (0.3 + 1.6 * own), angle - 0.7, angle + 0.7, 24, Color(colour.lerp(Color.WHITE, 0.5), 0.8 * (1.0 - own)),
					10.0 * (1.0 - own) + 2.0)
		&"puff", &"dust":
			for bit in _bits:
				var s := _clock
				var own: float = clampf(t / bit.life, 0.0, 1.0)
				draw_circle(_at(bit, s), bit.r * (0.6 + 0.9 * own) * strength, Color(colour, 0.55 * (1.0 - own)))
		&"swoosh", &"heavy_swoosh", &"edge":
			var heavy := kind == &"heavy_swoosh"
			var angle := toward.angle() + PI / 2.0
			var sweep := minf(t / 0.35, 1.0)
			var radius := tile * (0.62 if heavy else 0.5)
			var start := angle - 1.3
			var tint := colour.lerp(Color.WHITE, 0.25 if kind == &"edge" else 0.6)
			if kind == &"edge":
				draw_circle(Vector2.ZERO, tile * 0.3 * (1.0 - t), Color(colour, 0.35 * (1.0 - t)))
			_draw_band(-toward * tile * 0.15, radius, start, start + 2.6 * sweep, (26.0 if heavy else 15.0) * strength * (1.0 - t * 0.6), 2.0,
				Color(tint, 0.9 * (1.0 - t)))
		&"half_circle":
			var angle := toward.angle()
			var sweep := minf(t / 0.4, 1.0)
			_draw_band(Vector2.ZERO, tile * 0.85, angle - PI / 2.0, angle - PI / 2.0 + PI * sweep, 16.0 * (1.0 - t * 0.6), 2.0,
				Color(colour.lerp(Color.WHITE, 0.6), 0.85 * (1.0 - t)))
		&"thrust":
			var reach_now := minf(t / 0.2, 1.0)
			var back := -toward * tile * 0.8
			draw_line(back, back.lerp(toward * tile * 0.25, reach_now), Color(1, 1, 1, 0.95 * (1.0 - t * t)), 9.0 * (1.0 - t) + 2.0)
			if t > 0.15:
				var flare := clampf((t - 0.15) / 0.5, 0.0, 1.0)
				draw_colored_polygon(_star(Vector2.ZERO, 4, tile * 0.2 * (1.0 - flare), tile * 0.04, 0.3), Color(1, 1, 1, 1.0 - flare))
		&"rake":
			_draw_rake(t, tile)
		&"jaws":
			_draw_jaws(t, tile)
		&"feast":
			_draw_feast(tile)
		&"thread":
			_draw_thread(t, tile)
		&"essence":
			_draw_essence(t, tile)
		&"devoured":
			_draw_devoured(t, tile)
		&"gulp":
			_draw_gulp(t, tile)
		&"belly_burst":
			_draw_belly_burst(t, tile)
		&"claw":
			var across := Vector2.from_angle(-PI / 3.0)
			var sideways := across.orthogonal()
			for i in 3:
				var own := clampf((t - 0.06 * i) / 0.3, 0.0, 1.0)
				var middle := sideways * tile * 0.13 * float(i - 1)
				var half := across * tile * 0.38
				_draw_slash(middle - half, middle - half + half * 2.0 * minf(own * 2.5, 1.0), 9.0, Color(1.0, 0.18, 0.15, 1.0 - t))
		&"low_slash":
			var reached := minf(t / 0.25, 1.0)
			var low := Vector2(0.0, tile * 0.32)
			_draw_slash(low + Vector2(-tile * 0.45, 0), low + Vector2(-tile * 0.45 + tile * 0.9 * reached, -tile * 0.06), 8.0,
				Color(colour.lerp(Color.WHITE, 0.5), 1.0 - t))
		&"stake":
			var punch := clampf(t / 0.2, 0.0, 1.0)
			var foot := Vector2(tile * 0.18, tile * 0.38)
			var length := tile * 0.42 * (0.4 + 0.6 * punch)
			draw_colored_polygon(PackedVector2Array([foot, foot + Vector2(-tile * 0.06, -length), foot + Vector2(tile * 0.06, -length)]),
				Color(0.75, 0.62, 0.45, 1.0 - t * 0.7))
			if punch >= 1.0:
				var ring := clampf((t - 0.2) / 0.5, 0.0, 1.0)
				_draw_ellipse_ring(foot, tile * 0.35 * ring, tile * 0.12 * ring, Color(0.85, 0.78, 0.65, 0.8 * (1.0 - ring)), 3.0)
		&"shield_stars":
			if t < 0.3:
				var own := t / 0.3
				draw_colored_polygon(_shield(Vector2.ZERO, tile * (0.28 + 0.12 * own)), Color(0.75, 0.9, 1.0, 0.8 * (1.0 - own)))
			var head: Vector2 = points[0] if not points.is_empty() else Vector2(0, -tile * 0.5)
			for i in 3:
				var angle := _clock * 5.0 + TAU * float(i) / 3.0
				var spot := head + Vector2(cos(angle) * tile * 0.22, sin(angle) * tile * 0.07)
				draw_colored_polygon(_star(spot, 5, tile * 0.07, tile * 0.03, angle), Color(1.0, 0.92, 0.4, minf(1.0, (1.0 - t) * 3.0)))
		&"gather":
			# A spell's light about its caster as it gathers: rings closing in on them, and a glow that swells and goes.
			var swell := sin(t * PI)
			for i in 4:
				draw_circle(Vector2(0, tile * 0.1), tile * (0.5 - 0.09 * float(i)) * (0.7 + 0.3 * swell), Color(colour.r, colour.g, colour.b, 0.07 * swell * strength))
			for i in 2:
				var own := clampf(t * 1.3 - 0.3 * float(i), 0.0, 1.0)
				if own > 0.0 and own < 1.0:
					_draw_ellipse_ring(Vector2(0, tile * 0.3), tile * 0.75 * (1.0 - own * 0.8), tile * 0.3 * (1.0 - own * 0.8), Color(colour.lerp(Color.WHITE, 0.4), 0.6 * own * (1.0 - own) * 2.0 * strength), 4.0)
		&"board_out":
			# The board's lines drawn out from the party: a front going out over the floor, the lines behind it fading as it goes.
			var front := reach * (1.0 - (1.0 - t) * (1.0 - t))
			var half := tile * 0.5
			for square in points:
				var gap: float = square.length()
				if gap > front:
					continue
				var behind := clampf(1.0 - (front - gap) / (tile * 2.5), 0.0, 1.0)
				var line := 0.45 * behind * (1.0 - t * t)
				if line > 0.01:
					draw_rect(Rect2(square - Vector2(half, half), Vector2(tile, tile)), Color(1.0, 1.0, 1.0, line), false, 2.0)
		&"glow":
			# A blast's light on everything about it, up at once and dying away; flattened as the ground is seen.
			var light := (1.0 - t) * (1.0 - t) * strength
			var r := reach if reach > 0.0 else tile * GLOW_TILES
			draw_texture_rect(LightView.light_picture(), Rect2(Vector2(-r, -r * 0.75), Vector2(r * 2.0, r * 1.5)), false,
				Color(colour.r, colour.g, colour.b, 0.85 * light))
		&"grit":
			# Dust and grit shaken down from above, falling faster as it goes, and a haze where it comes down.
			for bit in _grit:
				var s := clampf((t - bit.late) / 0.6, 0.0, 1.0)
				if s <= 0.0 or s >= 1.0:
					continue
				var fall: float = -tile * 1.7 + tile * 1.9 * s * s
				draw_circle(Vector2(bit.x + sin(s * 6.0 + bit.x) * tile * 0.03, fall), tile * 0.012 * bit.size,
					Color(0.62, 0.58, 0.52, 0.8 * (1.0 - s * 0.6) * strength))
			var haze := sin(clampf(t * 1.4, 0.0, 1.0) * PI) * 0.16 * strength
			if haze > 0.0:
				draw_set_transform(Vector2(0.0, tile * 0.15), 0.0, Vector2(1.0, 0.45))
				draw_circle(Vector2.ZERO, reach if reach > 0.0 else tile, Color(0.7, 0.66, 0.6, haze))
				draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		&"glance":
			# A blow resisted: a pale arc before them, sliding off.
			var off := 1.0 - t
			draw_arc(Vector2(0, tile * 0.05), tile * (0.36 + 0.06 * t), -PI * 0.8, -PI * 0.2, 14, Color(colour.r, colour.g, colour.b, 0.75 * off), 6.0 * off + 1.0, true)
			draw_arc(Vector2(0, tile * 0.05), tile * (0.3 + 0.04 * t), -PI * 0.7, -PI * 0.3, 10, Color(1, 1, 1, 0.5 * off), 2.0, true)
		&"shockwave":
			for i in 2:
				var own := clampf((t - 0.15 * i) / 0.75, 0.0, 1.0)
				if own <= 0.0 or own >= 1.0:
					continue
				var radius := (reach if reach > 0.0 else tile) * (0.2 + 0.8 * own)
				_draw_ellipse_ring(Vector2(0, tile * 0.25), radius, radius * 0.4, Color(colour.lerp(Color.WHITE, 0.5), 0.9 * (1.0 - own) * strength),
					12.0 * (1.0 - own) + 2.0)
		&"flash":
			draw_circle(Vector2.ZERO, tile * (0.4 + 0.5 * t), Color(1, 1, 1, 0.85 * (1.0 - t)))
			for i in 8:
				var angle := TAU * float(i) / 8.0
				draw_line(Vector2.from_angle(angle) * tile * 0.3, Vector2.from_angle(angle) * tile * (0.5 + 0.6 * t), Color(1, 1, 1, 0.8 * (1.0 - t)), 3.0)
		&"ripples":
			for i in 3:
				var own := clampf((t - 0.15 * i) / 0.7, 0.0, 1.0)
				if own <= 0.0 or own >= 1.0:
					continue
				_draw_wobbly_ring(Vector2.ZERO, tile * (0.15 + 0.55 * own), 4.0 * (1.0 - own), Color(colour, 0.85 * (1.0 - own)), 3.0)
		&"bonk":
			var head: Vector2 = points[0] if not points.is_empty() else Vector2(0, -tile * 0.5)
			var pop := minf(t / 0.15, 1.0)
			var size := tile * 0.2 * (pop * 1.2 if pop < 1.0 else 1.2 - 0.2 * minf((t - 0.15) / 0.1, 1.0))
			draw_colored_polygon(_star(head, 6, size, size * 0.45, 0.2), Color(1.0, 0.85, 0.2, 1.0 - maxf(t - 0.6, 0.0) / 0.4))
			for i in 4:
				var angle := -PI / 2.0 + (float(i) - 1.5) * 0.5
				var from := head + Vector2.from_angle(angle) * size * 1.3
				draw_line(from, from + Vector2.from_angle(angle) * tile * 0.12, Color(1, 1, 1, 1.0 - t), 3.0)
		&"seal":
			var stamp := minf(t / 0.18, 1.0)
			var radius := tile * 0.3 * (2.2 - 1.2 * stamp)
			var fade := 1.0 - maxf(t - 0.6, 0.0) / 0.4
			draw_circle(Vector2.ZERO, radius, Color(colour, 0.25 * fade))
			draw_arc(Vector2.ZERO, radius, 0.0, TAU, 40, Color(colour, 0.95 * fade), 5.0)
			draw_arc(Vector2.ZERO, radius * 0.72, 0.0, TAU, 32, Color(colour_b, 0.8 * fade), 3.0)
			draw_line(Vector2(-radius * 0.4, 0), Vector2(radius * 0.4, 0), Color(colour_b, 0.9 * fade), 4.0)
			draw_line(Vector2(0, -radius * 0.4), Vector2(0, radius * 0.4), Color(colour_b, 0.9 * fade), 4.0)
		&"column", &"rise":
			var grow := minf(t / 0.25, 1.0)
			var fade := 1.0 - maxf(t - 0.5, 0.0) / 0.5
			var width := tile * 0.36
			for i in 4:
				var share := 1.0 - float(i) / 4.0
				draw_rect(Rect2(Vector2(-width * share * 0.5, -tile * 1.1 * grow), Vector2(width * share, tile * 1.1 * grow + tile * 0.4)),
					Color(colour, 0.12 * fade))
			_draw_motes(t, colour)
		&"motes":
			_draw_motes(t, colour)
		&"wash":
			var band := lerpf(-tile * 0.6, tile * 0.5, t)
			draw_rect(Rect2(Vector2(-tile * 0.4, band - tile * 0.08), Vector2(tile * 0.8, tile * 0.16)), Color(1, 1, 1, 0.4 * (1.0 - t)))
			for i in 3:
				var at := Vector2((float(i) - 1.0) * tile * 0.22, -tile * 0.3)
				var gone := clampf((t - 0.2 * i) / 0.5, 0.0, 1.0)
				var size := tile * 0.09 * (1.0 - gone)
				draw_rect(Rect2(at - Vector2.ONE * size, Vector2.ONE * size * 2.0), Color(1.0, 0.45, 0.4, 0.9 * (1.0 - gone)))
				for j in 4:
					var drift := Vector2.from_angle(TAU * j / 4.0 + i) * tile * 0.15 * gone
					draw_circle(at + drift + Vector2(0, -tile * 0.1 * gone), 3.0, Color(1, 1, 1, 0.8 * (1.0 - gone)))
		&"shards_gather":
			var come := minf(t / 0.6, 1.0)
			for bit in _bits:
				var at: Vector2 = bit.p * (1.0 - come)
				draw_colored_polygon(_shard(at, bit.r, bit.a + come * 3.0), Color(0.82, 0.92, 1.0, 0.85 * (1.0 - maxf(come - 0.85, 0.0) / 0.15)))
			if come >= 1.0:
				draw_circle(Vector2.ZERO, tile * 0.35 * (t - 0.6) / 0.4 + 4.0, Color(1, 1, 1, 0.6 * (1.0 - (t - 0.6) / 0.4)))
		&"dome":
			var settle := minf(t / 0.4, 1.0)
			var fade := 1.0 - maxf(t - 0.6, 0.0) / 0.4
			var radius := reach * (1.35 - 0.35 * settle)
			var arc := _ellipse_points(Vector2.ZERO, radius, radius * 0.75, 40, PI, TAU)
			arc.append(Vector2(radius, 0))
			draw_colored_polygon(arc, Color(colour.lerp(Color.WHITE, 0.5), 0.12 * fade))
			draw_polyline(arc, Color(colour.lerp(Color.WHITE, 0.6), 0.85 * fade), 4.0)
			_draw_ellipse_ring(Vector2.ZERO, radius, radius * 0.3, Color(colour, 0.6 * fade), 3.0)
		&"glyph_circle":
			var drawn := minf(t / 0.6, 1.0)
			var fade := 1.0 - maxf(t - 0.7, 0.0) / 0.3
			draw_arc(Vector2.ZERO, reach, -PI / 2.0, -PI / 2.0 + TAU * drawn, 64, Color(colour, 0.9 * fade), 5.0)
			draw_arc(Vector2.ZERO, reach * 0.85, PI / 2.0, PI / 2.0 + TAU * drawn, 56, Color(colour, 0.6 * fade), 3.0)
			for i in int(16 * drawn):
				var angle := -PI / 2.0 + TAU * float(i) / 16.0
				draw_line(Vector2.from_angle(angle) * reach * 0.86, Vector2.from_angle(angle) * reach * 0.98, Color(colour, fade), 3.0)
			if drawn >= 1.0:
				_draw_glyph(Vector2.ZERO, reach * 0.6, _clock, Color(colour, 0.8 * fade), 3.0)
		&"storm":
			var fade := minf(t / 0.15, 1.0) * (1.0 - maxf(t - 0.7, 0.0) / 0.3)
			for i in 4:
				var angle := _clock * (3.0 + i) + float(i) * 1.3
				draw_arc(Vector2.ZERO, reach * (0.3 + 0.17 * i), angle, angle + 2.2, 24, Color(colour, 0.6 * fade), 4.0)
			for bit in _bits:
				if fmod(_clock * 10.0 + bit.flicker * 3.0, 2.0) < 0.7:
					draw_polyline(bit.line, Color(colour.lerp(Color.WHITE, 0.6), 0.9 * fade), 3.0)
		&"fire_ring":
			var ring := minf(t / 0.6, 1.0)
			var radius := (reach if reach > 0.0 else tile * 0.8) * (0.2 + 0.8 * ring)
			_draw_ellipse_ring(Vector2(0, tile * 0.15), radius, radius * 0.45, Color(colour.lerp(Color(1, 0.9, 0.5), 0.3), 0.9 * (1.0 - t)), 10.0 * (1.0 - t) + 2.0)
			_draw_embers(t)
		&"wildfire":
			for i in points.size():
				var own := clampf((t - float(i) * 0.06) / 0.45, 0.0, 1.0)
				if own <= 0.0 or own >= 1.0:
					continue
				var square := Rect2(points[i] - Vector2.ONE * tile * 0.5, Vector2.ONE * tile)
				draw_rect(square, Color(colour, 0.35 * (1.0 - own)))
				for j in 3:
					var flame: Vector2 = points[i] + Vector2((float(j) - 1.0) * tile * 0.2, tile * 0.2 - own * tile * 0.5)
					draw_circle(flame, tile * 0.07 * (1.0 - own), Color(1.0, 0.8 - 0.5 * own, 0.3, 0.9 * (1.0 - own)))
		&"cut_ring":
			var ring := minf(t / 0.7, 1.0)
			var radius := reach * ring
			draw_arc(Vector2.ZERO, radius, 0.0, TAU, 48, Color(1, 1, 1, 0.9 * (1.0 - t)), 5.0)
			for bit in _bits:
				var far: float = bit.p.length()
				var cut := clampf((radius - far) / (tile * 0.3), 0.0, 1.0)
				var split := Vector2.from_angle(bit.a + PI / 2.0) * tile * 0.12 * cut
				var alpha := 0.9 * (1.0 - cut)
				draw_arc(bit.p + split, tile * 0.09, bit.a, bit.a + PI, 10, Color(colour, alpha), 3.0)
				draw_arc(bit.p - split, tile * 0.09, bit.a + PI, bit.a + TAU, 10, Color(colour, alpha), 3.0)
		&"code_scatter":
			for bit in _bits:
				var at := _at(bit, _clock)
				var own: float = clampf(t / bit.life, 0.0, 1.0)
				var glyph_colour := Color(0.35, 1.0, 0.5, 1.0 - own)
				if int(bit.a * 10.0) % 2 == 0:
					draw_rect(Rect2(at - Vector2(bit.r * 0.25, bit.r * 0.5), Vector2(bit.r * 0.5, bit.r)), glyph_colour, false, 3.0)
				else:
					draw_line(at - Vector2(0, bit.r * 0.5), at + Vector2(0, bit.r * 0.5), glyph_colour, 3.0)
		&"lift":
			var squeeze := 1.0 - 0.4 * sin(PI * t)
			_draw_ellipse_fill(Vector2(0, tile * 0.38), (reach if reach > 0.0 else tile * 0.3) * squeeze, tile * 0.08 * squeeze, Color(0, 0, 0, 0.3))
		&"speed_lines":
			for i in 6:
				var y := (float(i) - 2.5) * tile * 0.12
				var x := lerpf(tile * 0.7, -tile * 0.9, fmod(t * 1.6 + float(i) * 0.17, 1.0))
				draw_line(Vector2(x, y), Vector2(x + tile * 0.35, y), Color(colour.lerp(Color.WHITE, 0.5), 0.8 * (1.0 - t)), 3.0)
		&"shimmer":
			for i in 5:
				var x := (float(i) - 2.0) * tile * 0.12
				var line := PackedVector2Array()
				for step in 9:
					var y := -tile * 0.5 + tile * 0.12 * step
					line.append(Vector2(x + sin(_clock * 14.0 + step + i) * 5.0, y))
				draw_polyline(line, Color(colour.lerp(Color.WHITE, 0.6), 0.6 * sin(PI * t)), 2.0)
		&"eye":
			var head: Vector2 = points[0] if not points.is_empty() else Vector2(0, -tile * 0.55)
			var open := minf(t / 0.3, 1.0)
			var fade := 1.0 - maxf(t - 0.7, 0.0) / 0.3
			var width := tile * 0.28
			var lid := _ellipse_points(head, width, tile * 0.13 * open, 24, 0.0, TAU)
			draw_colored_polygon(lid, Color(1, 1, 1, 0.75 * fade))
			draw_polyline(lid, Color(colour, fade), 3.0)
			draw_circle(head, tile * 0.07 * open, Color(colour.darkened(0.3), fade))
		&"stream":
			for i in points.size():
				var own := clampf((t - float(i) * 0.05) / 0.45, 0.0, 1.0)
				if own <= 0.0 or own >= 1.0:
					continue
				var middle: Vector2 = points[i]
				for j in 3:
					var line := PackedVector2Array()
					for step in 7:
						var x := -tile * 0.4 + tile * 0.8 * step / 6.0
						line.append(middle + Vector2(x, (float(j) - 1.0) * tile * 0.15 + sin(x * 0.05 + _clock * 10.0) * 6.0).rotated(toward.angle()))
					draw_polyline(line, Color(colour.lerp(Color.WHITE, 0.3), 0.75 * sin(PI * own)), 3.0)
		&"ice_spread":
			for i in points.size():
				var own := clampf((t - float(i) * 0.06) / 0.5, 0.0, 1.0)
				if own <= 0.0:
					continue
				var middle: Vector2 = points[i]
				var fade := 1.0 - maxf(t - 0.7, 0.0) / 0.3
				draw_rect(Rect2(middle - Vector2.ONE * tile * 0.5, Vector2.ONE * tile), Color(0.75, 0.92, 1.0, 0.18 * fade))
				for j in 6:
					var angle := TAU * float(j) / 6.0 + float(i)
					draw_line(middle, middle + Vector2.from_angle(angle) * tile * 0.35 * own, Color(0.9, 0.97, 1.0, 0.8 * fade), 3.0)
		&"rays":
			var top := Vector2(0, -tile * 0.9)
			var fade := sin(PI * t)
			for i in 7:
				var angle := PI / 2.0 + (float(i) - 3.0) * 0.16
				draw_line(top, top + Vector2.from_angle(angle) * tile * 1.3, Color(colour.lerp(Color.WHITE, 0.5), 0.5 * fade), 6.0)
		&"wing":
			var sweep := lerpf(-1.0, 1.0, t)
			var fade := sin(PI * t)
			var span := reach
			var centre := toward.orthogonal() * span * 0.2 + toward * span * sweep * 0.6
			var wing := PackedVector2Array([centre])
			for i in 9:
				var share := float(i) / 8.0
				var along := toward.orthogonal() * span * (share - 0.5) * 1.6
				wing.append(centre + along - toward * span * (0.35 + 0.15 * sin(share * PI * 4.0)) * sin(share * PI))
			draw_colored_polygon(wing, Color(colour.lerp(Color.WHITE, 0.5), 0.25 * fade))
			draw_polyline(wing, Color(colour.lerp(Color.WHITE, 0.6), 0.55 * fade), 3.0)
		&"disarm":
			var up := Vector2(tile * 0.35 * t, -tile * 0.6 * sin(PI * minf(t * 1.1, 1.0)) + tile * 0.3 * t)
			var angle := t * TAU * 1.5
			var blade := Vector2.from_angle(angle) * tile * 0.22
			draw_line(up - blade, up + blade, Color(colour, 1.0 - maxf(t - 0.7, 0.0) / 0.3), 6.0)
			var guard := Vector2.from_angle(angle + PI / 2.0) * tile * 0.07
			draw_line(up - blade * 0.6 - guard, up - blade * 0.6 + guard, Color(0.7, 0.55, 0.3, 1.0 - maxf(t - 0.7, 0.0) / 0.3), 5.0)
		&"settle":
			var click := minf(t / 0.2, 1.0)
			_draw_ellipse_ring(Vector2(0, tile * 0.2), tile * 0.3 * click, tile * 0.1 * click, Color(1, 1, 1, 0.7 * (1.0 - click)), 3.0)
			var glint := sin(PI * clampf((t - 0.25) / 0.75, 0.0, 1.0))
			draw_colored_polygon(_star(Vector2(tile * 0.08, tile * 0.12), 4, tile * 0.12 * glint, tile * 0.025, 0.0), Color(1, 1, 0.9, 0.9 * glint))
		&"spark_beside", &"rock_break", &"shatter":
			for bit in _bits:
				var own: float = clampf(t / bit.life, 0.0, 1.0)
				var at := _at(bit, _clock)
				match kind:
					&"spark_beside":
						draw_line(at, at - bit.v.normalized() * 14.0, Color(1.0, 0.85, 0.5, 1.0 - own), 3.0)
					&"rock_break":
						draw_colored_polygon(_shard(at, bit.r, bit.a + bit.spin * _clock), Color(0.55, 0.42, 0.3, 1.0 - own))
					&"shatter":
						draw_colored_polygon(_shard(at, bit.r, bit.a + bit.spin * _clock), Color(colour, 0.9 * (1.0 - own)))
		&"whiff":
			var past := toward * tile * (0.2 + 0.6 * t)
			for i in 3:
				var offset := toward.orthogonal() * (float(i) - 1.0) * tile * 0.12
				draw_line(offset + past - toward * tile * 0.4, offset + past, Color(colour, 0.6 * (1.0 - t)), 3.0)
		&"line":
			var end: Vector2 = points[0] if not points.is_empty() else Vector2.ZERO
			var drawn := minf(t / 0.35, 1.0)
			var fade := 1.0 - maxf(t - 0.6, 0.0) / 0.4
			draw_line(Vector2.ZERO, end * drawn, Color(colour, 0.9 * fade), 6.0)
			draw_line(Vector2.ZERO, end * drawn, Color(1, 1, 1, 0.7 * fade), 2.0)
			draw_arc(Vector2.ZERO, tile * 0.2, 0.0, TAU, 24, Color(colour, fade), 3.0)
			if drawn >= 1.0:
				draw_arc(end, tile * 0.25, 0.0, TAU, 24, Color(colour, fade), 4.0)
		&"exclaim":
			var pop := minf(t / 0.15, 1.0)
			var size := int(tile * 0.45 * (0.6 + 0.4 * pop))
			var font := ThemeDB.fallback_font
			var fade := 1.0 - maxf(t - 0.7, 0.0) / 0.3
			var at := Vector2(-size * 0.15, 0.0)
			draw_string_outline(font, at, "!", HORIZONTAL_ALIGNMENT_LEFT, -1, size, int(size * 0.25), Color(0, 0, 0, 0.85 * fade))
			draw_string(font, at, "!", HORIZONTAL_ALIGNMENT_LEFT, -1, size, Color(colour, fade))
		&"outline":
			var half := Vector2.ONE * tile * 0.5
			for point in points:
				draw_rect(Rect2(point - half, half * 2.0), Color(colour.lerp(Color.WHITE, 0.4), 0.9 * (1.0 - t)), false, 8.0 * (1.0 - t) + 2.0)
		&"item":
			var end: Vector2 = points[0] if not points.is_empty() else Vector2.ZERO
			var at := Vector2.ZERO.lerp(end, t) + Vector2(0.0, -tile * 0.5 * sin(PI * t))
			if texture != null:
				var size := Vector2.ONE * tile * 0.32
				draw_texture_rect(texture, Rect2(at - size / 2.0, size), false)
			else:
				draw_circle(at, tile * 0.12, Color(colour, 0.9))
				draw_arc(at, tile * 0.12, 0.0, TAU, 20, Color(1, 1, 1, 0.9), 3.0)
		&"mark":
			_draw_mark()
		&"declared":
			_draw_declared()


## Its bits as its element's burst.
func _draw_burst(t: float):
	var tile := float(Grid.TILE_SIZE)
	var fade := 1.0 - t
	# The landing itself: a white-hot flash, brief.
	if t < 0.25:
		var flash := 1.0 - t / 0.25
		draw_circle(Vector2.ZERO, tile * 0.22 * flash * strength + 2.0, Color(1, 1, 1, 0.85 * flash))
	match element:
		Damage.Type.FIRE:
			for bit in _bits:
				var own: float = clampf(t / bit.life, 0.0, 1.0)
				var hot := Color(1.0, 0.92, 0.55).lerp(colour, minf(own * 2.0, 1.0)).lerp(Color(0.5, 0.08, 0.02), maxf(own - 0.5, 0.0) * 2.0)
				draw_circle(_at(bit, _clock) + Vector2(sin(_clock * 9.0 + bit.a) * 6.0, 0.0), bit.r * (1.0 - own * 0.7), Color(hot, 1.0 - own))
		Damage.Type.WATER:
			_draw_ellipse_ring(Vector2(0, tile * 0.1), tile * (0.15 + 0.35 * t), tile * (0.05 + 0.12 * t), Color(colour, 0.7 * fade), 4.0)
			for bit in _bits:
				var own: float = clampf(t / bit.life, 0.0, 1.0)
				var at := _at(bit, _clock)
				var going: Vector2 = bit.v + Vector2(0.0, bit.g * _clock)
				draw_set_transform(at, going.angle(), Vector2(1.6, 1.0))
				draw_circle(Vector2.ZERO, bit.r, Color(colour.lerp(Color.WHITE, 0.3), 1.0 - own))
				draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		Damage.Type.WIND:
			for i in 4:
				var start := t * 7.0 + TAU * float(i) / 4.0
				draw_arc(Vector2.ZERO, tile * (0.12 + 0.38 * t + 0.03 * i), start, start + 1.3, 16, Color(colour.lerp(Color.WHITE, 0.4), 0.85 * fade),
					4.0 * fade + 1.0)
		Damage.Type.EARTH:
			_draw_ellipse_fill(Vector2(0, tile * 0.15), tile * (0.2 + 0.3 * t), tile * (0.07 + 0.1 * t), Color(colour.darkened(0.2), 0.35 * fade))
			for bit in _bits:
				var own: float = clampf(t / bit.life, 0.0, 1.0)
				draw_colored_polygon(_shard(_at(bit, _clock), bit.r, bit.a + bit.spin * _clock), Color(colour.darkened(0.15 * float(int(bit.a) % 3)), 1.0 - own))
		Damage.Type.POISON:
			for bit in _bits:
				var own: float = clampf(t / bit.life, 0.0, 1.0)
				var at := _at(bit, _clock) + Vector2(sin(_clock * 6.0 + bit.a) * 5.0, 0.0)
				var pop := own > 0.85
				draw_arc(at, bit.r * (0.6 + 0.6 * own) * (1.4 if pop else 1.0), 0.0, TAU, 14, Color(colour, (1.0 - own) * (0.4 if pop else 1.0)), 3.0)
				draw_circle(at + Vector2(-bit.r * 0.25, -bit.r * 0.25), bit.r * 0.18, Color(1, 1, 1, 0.6 * (1.0 - own)))
		Damage.Type.PSYCHIC:
			for i in 3:
				var own := clampf((t - 0.15 * i) / 0.7, 0.0, 1.0)
				if own > 0.0 and own < 1.0:
					_draw_wobbly_ring(Vector2.ZERO, tile * (0.1 + 0.45 * own), 4.0 * (1.0 - own), Color(colour, 0.9 * (1.0 - own)), 3.0)
		Damage.Type.PLASMA:
			draw_circle(Vector2.ZERO, tile * 0.3 * (1.0 - t) * strength, Color(colour, 0.5 * fade))
			draw_circle(Vector2.ZERO, tile * 0.18 * (1.0 - t) * strength, Color(1, 1, 1, 0.95 * fade))
			for bit in _bits:
				if fmod(_clock * 14.0 + bit.flicker * 4.0, 2.0) < 1.1:
					draw_polyline(bit.line, Color(colour.lerp(Color.WHITE, 0.55), fade), 4.0 * fade + 1.0)
		Damage.Type.ICE:
			for bit in _bits:
				var own: float = clampf(t / bit.life, 0.0, 1.0)
				draw_colored_polygon(_shard(_at(bit, _clock), bit.r, bit.a + bit.spin * _clock * 0.3), Color(colour.lerp(Color.WHITE, 0.4), 1.0 - own))
		Damage.Type.PRESSURE:
			# Rings closing on it, and what they press in with them.
			for i in 3:
				var own := clampf((t - 0.12 * i) / 0.7, 0.0, 1.0)
				if own > 0.0 and own < 1.0:
					draw_arc(Vector2.ZERO, tile * 0.5 * (1.0 - own) * strength, 0.0, TAU, 28, Color(colour.lerp(Color.WHITE, 0.35), 0.9 * own), 2.0 + 4.0 * own)
			for bit in _bits:
				draw_circle(_at(bit, _clock), bit.r * fade, Color(colour.lerp(Color.WHITE, 0.5), fade))
		Damage.Type.METAL:
			for bit in _bits:
				var own: float = clampf(t / bit.life, 0.0, 1.0)
				var at := _at(bit, _clock)
				var going: Vector2 = (bit.v + Vector2(0.0, bit.g * _clock)).normalized()
				draw_line(at, at - going * 16.0, Color(Color(1.0, 0.95, 0.7).lerp(colour, own), 1.0 - own), 3.0)
		Damage.Type.ACID:
			for bit in _bits:
				var own: float = clampf(t / bit.life, 0.0, 1.0)
				var at := _at(bit, _clock)
				if bit.g > 0.0:
					draw_circle(at, bit.r * (1.0 - own * 0.5), Color(colour, 1.0 - own))
				else:
					draw_circle(at, bit.r * (1.0 + 1.5 * own), Color(0.8, 0.85, 0.75, 0.35 * (1.0 - own)))
		Damage.Type.IDOL, -2:
			draw_arc(Vector2.ZERO, tile * (0.15 + 0.3 * t), 0.0, TAU, 32, Color(colour, 0.6 * fade), 3.0)
			_draw_motes(t, colour)
		_:
			for i in 8:
				var angle := TAU * float(i) / 8.0 + 0.2
				draw_line(Vector2.from_angle(angle) * tile * (0.1 + 0.15 * t), Vector2.from_angle(angle) * tile * (0.22 + 0.25 * t),
					Color(1, 1, 1, 0.9 * fade), 4.0 * fade + 1.0)
			draw_arc(Vector2.ZERO, tile * (0.15 + 0.25 * t), 0.0, TAU, 28, Color(colour, 0.6 * fade), 3.0)


## A muzzle's flash, towards where it was aimed, and the smoke after it - and,
## for a shot, its casing flicking out.
func _draw_muzzle(t: float):
	var tile := float(Grid.TILE_SIZE)
	var angle := toward.angle()
	if t < 0.3:
		var flash := 1.0 - t / 0.3
		var spikes := PackedVector2Array()
		for i in 12:
			var spike_angle := TAU * float(i) / 12.0
			var long := 1.0 + 1.6 * maxf(cos(spike_angle), 0.0)
			var radius := tile * (0.16 * long if i % 2 == 0 else 0.06) * flash
			spikes.append(Vector2.from_angle(angle + spike_angle) * radius)
		draw_colored_polygon(spikes, Color(1.0, 0.9, 0.55, 0.95 * flash))
		draw_circle(Vector2.ZERO, tile * 0.06 * flash, Color(1, 1, 1, flash))
	for i in 3:
		var drift := toward * tile * (0.1 + 0.25 * t) * float(i + 1) * 0.6 + Vector2(0, -tile * 0.15 * t)
		draw_circle(drift, tile * (0.05 + 0.08 * t), Color(0.8, 0.8, 0.82, 0.4 * (1.0 - t)))
	if text == "casing":
		var out := toward.orthogonal() * (1.0 if toward.x >= 0.0 else -1.0)
		var at := -toward * tile * 0.15 + out * tile * 0.5 * t + Vector2(0.0, -tile * 0.6 * t + tile * 1.4 * t * t)
		draw_set_transform(at, t * 18.0, Vector2.ONE)
		draw_rect(Rect2(Vector2(-5, -2.5), Vector2(10, 5)), Color(0.85, 0.66, 0.25, 1.0 - t))
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


## Motes rising, in `tint`, each twinkling.
func _draw_motes(t: float, tint: Color):
	for bit in _bits:
		var own: float = clampf(t / bit.life, 0.0, 1.0)
		var twinkle: float = 0.6 + 0.4 * sin(_clock * 16.0 + bit.a * 5.0)
		draw_circle(_at(bit, _clock), bit.r * twinkle, Color(tint.lerp(Color.WHITE, 0.35), (1.0 - own) * 0.95))


## Embers rising, for a ring of fire.
func _draw_embers(t: float):
	for bit in _bits:
		var own: float = clampf(t / bit.life, 0.0, 1.0)
		var at: Vector2 = _at(bit, _clock) * Vector2(1.0 + 2.0 * t, 1.0)
		draw_circle(at, bit.r * (1.0 - own * 0.6), Color(Color(1.0, 0.85, 0.4).lerp(colour, own), 1.0 - own))


## A mark on the ground, its kind in `element` (SkillDefinition.GroundMark),
## fading round by round.
func _draw_mark():
	var tile := float(Grid.TILE_SIZE)
	var rounds := float(combat.round_number - _born_round) if combat != null and is_instance_valid(combat) else 0.0
	var alpha := MARK_ALPHA * (1.0 - rounds / float(MARK_ROUNDS)) * minf(_clock / 0.3, 1.0)
	for i in points.size():
		var at: Vector2 = points[i]
		var wobble := sin(float(i) * 2.7) * tile * 0.05
		match element:
			SkillDefinition.GroundMark.SCORCH:
				_draw_ellipse_fill(at, tile * 0.38 + wobble, tile * 0.3, Color(0.08, 0.05, 0.03, alpha))
				_draw_ellipse_fill(at + Vector2(tile * 0.06, -tile * 0.02), tile * 0.2, tile * 0.14, Color(0.35, 0.12, 0.02, alpha * 0.6))
			SkillDefinition.GroundMark.FROST:
				_draw_ellipse_fill(at, tile * 0.4 + wobble, tile * 0.32, Color(0.82, 0.94, 1.0, alpha * 0.7))
				for j in 6:
					var angle := TAU * float(j) / 6.0 + float(i)
					draw_line(at, at + Vector2.from_angle(angle) * tile * 0.3, Color(1, 1, 1, alpha), 2.0)
			SkillDefinition.GroundMark.PUDDLE:
				_draw_ellipse_fill(at, tile * 0.36 + wobble, tile * 0.22, Color(0.25, 0.5, 0.85, alpha * 0.8))
				_draw_ellipse_ring(at + Vector2(-tile * 0.08, -tile * 0.04), tile * 0.12, tile * 0.05, Color(1, 1, 1, alpha * 0.6), 2.0)
			SkillDefinition.GroundMark.PIT:
				_draw_ellipse_fill(at, tile * 0.32 + wobble, tile * 0.24, Color(0.2, 0.25, 0.05, alpha))
				_draw_ellipse_fill(at, tile * 0.2, tile * 0.14, Color(0.55, 0.75, 0.1, alpha * 0.8))
				var smoke := fmod(_clock * 0.6 + float(i) * 0.3, 1.0)
				draw_circle(at + Vector2(sin(_clock + i) * 8.0, -tile * 0.4 * smoke), tile * 0.06 * (1.0 + smoke), Color(0.85, 0.9, 0.75, alpha * 0.5 * (1.0 - smoke)))
	queue_redraw()


## A declared move's glyphs on its tiles, turning faster the fewer of the other
## side are still to have a turn before it lands.
func _draw_declared():
	var tile := float(Grid.TILE_SIZE)
	var waiting: int = on.get("declared", {}).get("waiting", []).size() if on.has("declared") else 0
	var pace := 1.0 + 3.0 / float(waiting + 1)
	var pulse := 0.55 + 0.45 * sin(_clock * TAU * pace * 0.5)
	for point in points:
		_draw_glyph(point, tile * 0.3, _clock * pace, Color(colour, 0.35 + 0.4 * pulse), 2.0 + 2.0 * pulse)
	queue_redraw()


## --- Shapes ---


## A spell's glyph: a ring of marks round two triangles turning against it.
func _draw_glyph(at: Vector2, radius: float, turn: float, tint: Color, width: float):
	draw_arc(at, radius, 0.0, TAU, 40, tint, width)
	for i in 12:
		var angle := turn + TAU * float(i) / 12.0
		draw_line(at + Vector2.from_angle(angle) * radius * 0.82, at + Vector2.from_angle(angle) * radius * (0.92 if i % 3 else 1.0), tint, width)
	for k in 2:
		var tri := PackedVector2Array()
		for i in 4:
			tri.append(at + Vector2.from_angle(-turn * 1.3 + PI * k + TAU * float(i) / 3.0) * radius * 0.62)
		draw_polyline(tri, tint, width)


## A curved band along a circle round `centre`, `from` to `to` (radians),
## `thick` at its leading end narrowing to `thin` at its tail.
func _draw_band(centre: Vector2, radius: float, from: float, to: float, thick: float, thin: float, tint: Color):
	if absf(to - from) < 0.02:
		return
	var steps := 18
	var outer := PackedVector2Array()
	var inner := PackedVector2Array()
	for i in steps + 1:
		var share := float(i) / float(steps)
		var angle := lerpf(from, to, share)
		var width := lerpf(thin, thick, share)
		outer.append(centre + Vector2.from_angle(angle) * (radius + width * 0.5))
		inner.append(centre + Vector2.from_angle(angle) * (radius - width * 0.5))
	inner.reverse()
	outer.append_array(inner)
	draw_colored_polygon(outer, tint)


## A slash: a line thick in the middle, pointed at both ends.
## Claw: four claws torn across them, one after another - down to the right, or to the left when `text` is "mirrored".
func _draw_rake(t: float, tile: float):
	var across := Vector2.from_angle(PI * 2.0 / 3.0 if text == "mirrored" else PI / 3.0)
	var sideways := across.orthogonal()
	var fade := 1.0 - clampf((t - 0.35) / 0.65, 0.0, 1.0)
	# The slot's picture, grown into in the first fifth (RAKE_PICTURE).
	if draw_picture(self, RAKE_PICTURE, Vector2.ZERO, 0.0, strength * lerpf(0.85, 1.0, minf(t / 0.2, 1.0)), Color(1, 1, 1, fade), t,
			text == "mirrored"):
		return
	for i in 4:
		var own := clampf((t - 0.05 * float(i)) / 0.28, 0.0, 1.0)
		if own <= 0.0:
			continue
		var middle := sideways * tile * 0.17 * (float(i) - 1.5)
		var half := across * tile * 0.62 * strength
		var start := middle - half
		var reached := start + half * 2.0 * minf(own * 2.2, 1.0)
		_draw_slash(start, reached, 13.0 * strength, Color(0.45, 0.02, 0.04, 0.85 * fade))
		_draw_slash(start, reached, 6.0 * strength, Color(1.0, 0.55, 0.5, fade))


## Chomp: two jaws closing on them, faster and faster, snapping shut with a flash, and gone.
func _draw_jaws(t: float, tile: float):
	var bite := minf(t / 0.35, 1.0)
	var gap := tile * 0.7 * (1.0 - bite * bite) + tile * 0.02
	var wide := tile * 0.5 * strength
	var fade := 1.0 - clampf((t - 0.55) / 0.45, 0.0, 1.0)
	_draw_jaw(Vector2(0.0, -gap), wide, 1.0, fade, t)
	_draw_jaw(Vector2(0.0, gap), wide, -1.0, fade, t)
	if t >= 0.35:
		var flash := clampf((t - 0.35) / 0.3, 0.0, 1.0)
		draw_colored_polygon(_star(Vector2.ZERO, 6, tile * 0.42 * (1.0 - flash * 0.3), tile * 0.07, 0.2), Color(1.0, 0.86, 0.8, 0.9 * (1.0 - flash)))


## A jaw at `at`, `wide` either side, its teeth pointing `way` (1 down, -1 up), `alpha` strong: a gum curling away at its ends,
## and a row of teeth - or JAWS_PICTURE's, its teeth's tips where these reach, `t` of the way through its frames.
func _draw_jaw(at: Vector2, wide: float, way: float, alpha: float, t: float = 0.0):
	if wide < 2.0 or alpha <= 0.0:
		return
	var jaw := picture(JAWS_PICTURE)
	if jaw != null:
		var size := wide / (Grid.TILE_SIZE * 0.5)
		var high := frame_of(jaw, t).size.y * size
		draw_picture(self, JAWS_PICTURE, Vector2(at.x, at.y + way * (wide * 0.38 - high * 0.5)), 0.0, size, Color(1, 1, 1, alpha), t,
			false, way < 0.0)
		return
	var edge := PackedVector2Array()
	var back := PackedVector2Array()
	for i in 9:
		var x := lerpf(-wide, wide, float(i) / 8.0)
		var y := at.y - way * (x / wide) * (x / wide) * wide * 0.35
		edge.append(Vector2(at.x + x, y))
		back.append(Vector2(at.x + x, y - way * wide * 0.32))
	var gum := edge.duplicate()
	for i in range(back.size() - 1, -1, -1):
		gum.append(back[i])
	draw_colored_polygon(gum, Color(0.32, 0.04, 0.07, alpha))
	var teeth := 6
	for k in teeth:
		var x0 := lerpf(-wide, wide, float(k) / float(teeth))
		var x1 := lerpf(-wide, wide, float(k + 1) / float(teeth))
		var mid := (x0 + x1) * 0.5
		var y0 := at.y - way * (x0 / wide) * (x0 / wide) * wide * 0.35
		var y1 := at.y - way * (x1 / wide) * (x1 / wide) * wide * 0.35
		var ym := at.y - way * (mid / wide) * (mid / wide) * wide * 0.35
		draw_colored_polygon(PackedVector2Array([Vector2(at.x + x0, y0), Vector2(at.x + x1, y1), Vector2(at.x + mid, ym + way * wide * 0.38)]),
			Color(0.96, 0.93, 0.84, alpha))


## Feast: the board dark, a shadow out to each in `points`, swaying as it creeps, jaws opening at its tip, biting, and drawn
## home with motes of what it took running back along it.
func _draw_feast(tile: float):
	var crawl := clampf(_clock / FEAST_CRAWL_SECONDS, 0.0, 1.0)
	var after := maxf(_clock - FEAST_CRAWL_SECONDS, 0.0)
	var back := clampf((after - FEAST_BITE_SECONDS) / FEAST_BACK_SECONDS, 0.0, 1.0)
	var dark := FEAST_DARK * minf(_clock / 0.6, 1.0) * (1.0 - back)
	var far := tile * 120.0
	draw_rect(Rect2(-far, -far, far * 2.0, far * 2.0), Color(0.02, 0.0, 0.04, dark))
	var out := crawl * crawl * (3.0 - 2.0 * crawl)
	if after > 0.0:
		out = 1.0 - back * back
	for i in points.size():
		var end: Vector2 = points[i]
		var length := end.length()
		if length < 1.0:
			continue
		var line := _feast_line(end, length * out, float(i))
		var steps := line.size() - 1
		if not draw_along(self, FEAST_SHADOW_PICTURE, line, Color.WHITE):
			for s in steps:
				var share := float(s) / float(steps)
				draw_line(line[s], line[s + 1], Color(SHADOW_COLOUR, 0.35), lerpf(tile * 0.42, tile * 0.12, share))
			for s in steps:
				var share := float(s) / float(steps)
				draw_line(line[s], line[s + 1], Color(SHADOW_COLOUR, 0.92), lerpf(tile * 0.22, tile * 0.05, share))
		var tip: Vector2 = line[steps]
		# Jaws at the tip, opening as it nears them, shut as it bites, gone as it goes home.
		var gap := tile * 0.3 * clampf((crawl - 0.4) / 0.5, 0.0, 1.0) * (1.0 - clampf(after / 0.08, 0.0, 1.0)) + tile * 0.02
		var jaws := 1.0 - back
		_draw_jaw(tip + Vector2(0.0, -gap), tile * 0.3, 1.0, jaws, crawl)
		_draw_jaw(tip + Vector2(0.0, gap), tile * 0.3, -1.0, jaws, crawl)
		if after > 0.0 and after < 0.35:
			var flash := after / 0.35
			draw_colored_polygon(_star(tip, 6, tile * 0.45 * (1.0 - flash * 0.3), tile * 0.07, 0.2), Color(colour.lerp(Color.WHITE, 0.4), 0.9 * (1.0 - flash)))
		# What it took, running home along it.
		for k in 3:
			var home := clampf((back - 0.15 * float(k)) / 0.7, 0.0, 1.0)
			if home <= 0.0 or home >= 1.0:
				continue
			var mote := _feast_line(end, length * (1.0 - home), float(i))
			if draw_picture(self, MOTE_PICTURE, mote[mote.size() - 1], 0.0, 0.6, Color(1.0, 0.85, 0.5, 0.95), home):
				continue
			draw_circle(mote[mote.size() - 1], tile * 0.07, Color(colour, 0.5))
			draw_circle(mote[mote.size() - 1], tile * 0.035, Color(1.0, 0.85, 0.5, 0.95))


## A Feast shadow's line towards `end`, `reach` of the way along it, swaying - the `index`th, so they sway apart.
func _feast_line(end: Vector2, reach: float, index: float) -> PackedVector2Array:
	var length := maxf(end.length(), 1.0)
	var along := end / length
	var side := along.orthogonal()
	var line := PackedVector2Array()
	var steps := 20
	for s in steps + 1:
		var share := float(s) / float(steps)
		var sway := sin(share * 7.0 - _clock * 5.0 + index * 1.7) * Grid.TILE_SIZE * 0.12 * share * (1.0 - share * 0.4)
		line.append(along * reach * share + side * sway * clampf(reach / Grid.TILE_SIZE, 0.0, 1.0))
	return line


## Health drained: a thin red thread from them to the belly, motes running along it, reeled in from their end.
func _draw_thread(t: float, tile: float):
	var end: Vector2 = points[0] if not points.is_empty() else Vector2.ZERO
	var reached := minf(t / 0.2, 1.0)
	var pulled := clampf((t - 0.45) / 0.55, 0.0, 1.0)
	var start := end * pulled * pulled
	var tip := end * reached
	if start.distance_to(tip) < 1.0:
		return
	var side := (tip - start).orthogonal().normalized()
	var line := PackedVector2Array()
	for s in 13:
		var share := float(s) / 12.0
		line.append(start.lerp(tip, share) + side * sin(share * PI * 3.0 - _clock * 14.0) * tile * 0.04 * sin(share * PI))
	# A mend's (fed from a tree, eaten_from) is its own colour through and thicker, and never the drain's picture.
	var mend := text == "mend"
	if mend or not draw_along(self, THREAD_PICTURE, line, Color(1, 1, 1, 1.0 - pulled * 0.3)):
		draw_polyline(line, Color(colour, 0.9 * (1.0 - pulled * 0.3)), 5.0 if mend else 3.0)
		draw_polyline(line, Color(colour.lerp(Color.WHITE, 0.55), 0.7) if mend else Color(1.0, 0.65, 0.6, 0.55), 2.0 if mend else 1.0)
	for k in 3:
		var along := fmod(_clock * 1.6 + float(k) / 3.0, 1.0)
		var at := line[mini(int(along * 12.0), 12)]
		if draw_picture(self, MOTE_PICTURE, at, 0.0, 0.3, Color(colour.lerp(Color.WHITE, 0.3), 0.9), along):
			continue
		draw_circle(at, 3.5, Color(colour.lerp(Color.WHITE, 0.3), 0.9))
	draw_circle(start, tile * 0.05 * (1.0 - pulled), Color(colour, 0.8))


## A stat drained: a mote of light leaving them and arcing into the belly, a flash as it goes in.
func _draw_essence(t: float, tile: float):
	var end: Vector2 = points[0] if not points.is_empty() else Vector2.ZERO
	var flight := clampf((t - 0.1) / 0.75, 0.0, 1.0)
	var grown := minf(t / 0.1, 1.0)
	for trail in 4:
		var behind := maxf(flight - 0.06 * float(trail), 0.0)
		var at := end * behind * behind + Vector2(0.0, -tile * 0.6 * 4.0 * behind * (1.0 - behind))
		if draw_picture(self, MOTE_PICTURE, at, 0.0, grown * (1.0 - 0.5 * behind) * (1.0 - 0.22 * float(trail)),
				Color(colour, 0.95 * (1.0 - 0.25 * float(trail))), t):
			continue
		var size := tile * 0.09 * grown * (1.0 - 0.5 * behind) * (1.0 - 0.22 * float(trail))
		draw_circle(at, size * 1.8, Color(colour, 0.25 * (1.0 - 0.25 * float(trail))))
		draw_circle(at, size, Color(colour.lerp(Color.WHITE, 0.5), 0.95 * (1.0 - 0.25 * float(trail))))
	if flight >= 1.0:
		var gone := clampf((t - 0.85) / 0.15, 0.0, 1.0)
		draw_colored_polygon(_star(end, 5, tile * 0.25 * (1.0 - gone), tile * 0.05, 0.4), Color(colour, 1.0 - gone))


## A spell devoured: its glyph cracking over its caster, then its shards dragged off into the belly.
func _draw_devoured(t: float, tile: float):
	var end: Vector2 = points[0] if not points.is_empty() else Vector2.ZERO
	if text == "back":
		_draw_spell_back(t, tile, end)
		return
	var crack := 0.25
	if t < crack:
		var c := t / crack
		_draw_glyph(Vector2.ZERO, tile * 0.34, t * 6.0, Color(colour, 1.0), 3.0)
		for i in 4:
			var angle := 0.4 + TAU * float(i) / 4.0
			draw_line(Vector2.ZERO, Vector2.from_angle(angle) * tile * 0.36 * c, Color(1, 1, 1, 0.9), 2.0)
		return
	if t < crack + 0.12:
		var flash := (t - crack) / 0.12
		draw_colored_polygon(_star(Vector2.ZERO, 8, tile * 0.5 * (0.6 + flash * 0.4), tile * 0.08, 0.1), Color(colour.lerp(Color.WHITE, 0.6), 1.0 - flash))
	var shard := picture(SHARD_PICTURE)
	for bit in _bits:
		var own := clampf((t - crack - float(bit.delay)) / 0.55, 0.0, 1.0)
		var at: Vector2 = Vector2(bit.p).lerp(end, own * own)
		if shard != null:
			var longest := maxf(frame_of(shard, own).size.x, frame_of(shard, own).size.y)
			draw_picture(self, SHARD_PICTURE, at, float(bit.a) + float(bit.spin) * own, 2.0 * float(bit.r) * (1.0 - 0.6 * own) / maxf(longest, 1.0),
				Color(colour, 1.0 - own * 0.5), own)
			continue
		draw_colored_polygon(_shard(at, float(bit.r) * (1.0 - 0.6 * own), float(bit.a) + float(bit.spin) * own), Color(colour, 1.0 - own * 0.5))


## A spell given back (given_back): its shards flying out of the belly to over its caster, coming together there into its glyph,
## whole again, and gone.
func _draw_spell_back(t: float, tile: float, end: Vector2):
	var gather := 0.7
	var shard := picture(SHARD_PICTURE)
	if t < gather:
		for bit in _bits:
			var own := clampf((t - float(bit.delay)) / (gather - 0.2), 0.0, 1.0)
			var eased := 1.0 - (1.0 - own) * (1.0 - own)
			var at: Vector2 = Vector2(bit.p).lerp(end + Vector2(bit.p) * 0.6, eased)
			var size := float(bit.r) * (0.5 + 0.5 * own)
			if shard != null:
				var longest := maxf(frame_of(shard, own).size.x, frame_of(shard, own).size.y)
				draw_picture(self, SHARD_PICTURE, at, float(bit.a) + float(bit.spin) * (1.0 - own), 2.0 * size / maxf(longest, 1.0), Color(colour, 0.95), own)
				continue
			draw_colored_polygon(_shard(at, size, float(bit.a) + float(bit.spin) * (1.0 - own)), Color(colour, 0.95))
		return
	var whole := (t - gather) / (1.0 - gather)
	if whole < 0.25:
		draw_colored_polygon(_star(end, 8, tile * 0.5 * (0.5 + whole * 2.0), tile * 0.08, 0.1), Color(colour.lerp(Color.WHITE, 0.6), 1.0 - whole * 4.0))
	_draw_glyph(end, tile * 0.34, t * 3.0, Color(colour, 1.0 - whole), 3.0)


## His belly torn open (belly_torn): a ring of green going out, the tear's jagged rays and the bile flung out of it, falling - or
## BELLY_BURST_PICTURE's, played through.
func _draw_belly_burst(t: float, tile: float):
	var fade := 1.0 - clampf((t - 0.4) / 0.6, 0.0, 1.0)
	if draw_picture(self, BELLY_BURST_PICTURE, Vector2.ZERO, 0.0, 1.0, Color(1, 1, 1, fade), t):
		return
	var big := tile * strength
	if t < 0.2:
		var flash := 1.0 - t / 0.2
		draw_circle(Vector2.ZERO, big * 0.35 * flash + 2.0, Color(colour.lerp(Color.WHITE, 0.6), 0.9 * flash))
	_draw_ellipse_ring(Vector2.ZERO, big * (0.2 + 0.9 * t), big * (0.12 + 0.5 * t), Color(colour, 0.8 * fade), 6.0 * fade + 1.0)
	for i in 7:
		var angle := TAU * float(i) / 7.0 + 0.3
		var reach := big * (0.25 + 0.55 * minf(t / 0.25, 1.0))
		var ray := PackedVector2Array([Vector2.ZERO, Vector2.from_angle(angle - 0.08) * reach * 0.55 + Vector2.from_angle(angle + 1.4) * tile * 0.05,
			Vector2.from_angle(angle) * reach])
		draw_polyline(ray, Color(colour.darkened(0.35), 0.9 * fade), 5.0 * fade + 1.0)
	for bit in _bits:
		var own: float = clampf(t / bit.life, 0.0, 1.0)
		draw_circle(_at(bit, _clock), bit.r * (1.0 - own * 0.5), Color(colour.lerp(Color(0.32, 0.4, 0.08), own), 1.0 - own))


## Swallowed: their picture drawn shrinking into the belly, faster as it goes, fading.
func _draw_gulp(t: float, tile: float):
	var end: Vector2 = points[0] if not points.is_empty() else Vector2.ZERO
	var own := t * t
	var at := end * own
	var size := lerpf(strength, strength * 0.08, own)
	var shade := Color(colour, 1.0 - own * 0.7)
	if texture == null:
		draw_circle(at, tile * 0.3 * size, shade)
		return
	var part := region if region.size.x > 0.0 else Rect2(Vector2.ZERO, texture.get_size())
	draw_set_transform(at, 0.0, art_scale * Vector2(-size if text == "flip" else size, size))
	draw_texture_rect_region(texture, Rect2(-part.size / 2.0, part.size), part, shade)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _draw_slash(from: Vector2, to: Vector2, thick: float, tint: Color):
	if from.distance_to(to) < 1.0:
		return
	var side := (to - from).orthogonal().normalized() * thick * 0.5
	var middle := from.lerp(to, 0.5)
	draw_colored_polygon(PackedVector2Array([from, middle + side, to, middle - side]), tint)


## A ring drawn as an ellipse, `rx` across and `ry` down.
func _draw_ellipse_ring(at: Vector2, rx: float, ry: float, tint: Color, width: float):
	if rx < 1.0:
		return
	var ring := _ellipse_points(at, rx, ry, 32, 0.0, TAU)
	ring.append(ring[0])
	draw_polyline(ring, tint, width)


func _draw_ellipse_fill(at: Vector2, rx: float, ry: float, tint: Color):
	if rx < 1.0 or ry < 0.5:
		return
	draw_colored_polygon(_ellipse_points(at, rx, ry, 28, 0.0, TAU), tint)


func _ellipse_points(at: Vector2, rx: float, ry: float, steps: int, from: float, to: float) -> PackedVector2Array:
	var found := PackedVector2Array()
	for i in steps:
		var angle := lerpf(from, to, float(i) / float(steps - 1 if to - from < TAU else steps))
		found.append(at + Vector2(cos(angle) * rx, sin(angle) * ry))
	return found


## A ring that wobbles as it goes, for the mind.
func _draw_wobbly_ring(at: Vector2, radius: float, wobble: float, tint: Color, width: float):
	var ring := PackedVector2Array()
	for i in 33:
		var angle := TAU * float(i) / 32.0
		ring.append(at + Vector2.from_angle(angle) * (radius + sin(angle * 5.0 + _clock * 12.0) * wobble))
	draw_polyline(ring, tint, width)


## A star of `points` points round `at`.
static func _star(at: Vector2, count: int, outer: float, inner: float, turn: float) -> PackedVector2Array:
	var found := PackedVector2Array()
	for i in count * 2:
		found.append(at + Vector2.from_angle(turn + PI * float(i) / float(count)) * (outer if i % 2 == 0 else inner))
	return found


## A sliver of something broken, turned `turn`.
static func _shard(at: Vector2, size: float, turn: float) -> PackedVector2Array:
	return PackedVector2Array([at + Vector2.from_angle(turn) * size, at + Vector2.from_angle(turn + 2.4) * size * 0.45,
		at + Vector2.from_angle(turn + 3.6) * size * 0.6])


## A shield's shape, flat-topped and pointed below.
static func _shield(at: Vector2, size: float) -> PackedVector2Array:
	return PackedVector2Array([at + Vector2(-size * 0.7, -size * 0.8), at + Vector2(size * 0.7, -size * 0.8),
		at + Vector2(size * 0.7, size * 0.1), at + Vector2(0.0, size * 0.9), at + Vector2(-size * 0.7, size * 0.1)])


## A condition's mark on its way to the HUD: the strip's own picture, tinted,
## its letters on it.
class _ConditionMark extends Node2D:
	var tint := Color.WHITE
	var letters := ""

	func _draw():
		var size := MoveFeel.MARK_SIZE
		draw_texture_rect(ConditionStrip.MARK, Rect2(-Vector2.ONE * size / 2.0, Vector2.ONE * size), false, tint)
		if letters != "":
			var font := ThemeDB.fallback_font
			var font_size := int(size * 0.5)
			var width := font.get_string_size(letters, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
			var at := Vector2(-width / 2.0, font_size * 0.35)
			draw_string_outline(font, at, letters, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, 4, Color(0, 0, 0, 0.9))
			draw_string(font, at, letters, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, Color.WHITE)


## The face of somebody reacting, slid in at the side of the screen - the
## party's on the left, the other side's on the right - and out again.
class _FaceCard extends Control:
	var face: Texture2D = null
	var words := ""
	var hostile := false
	var _clock := 0.0

	func _ready():
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		set_anchors_preset(Control.PRESET_FULL_RECT)

	func _process(delta: float):
		_clock += delta
		if _clock >= MoveFeel.FACE_SECONDS:
			queue_free()
			return
		queue_redraw()

	func _draw():
		var t := _clock / MoveFeel.FACE_SECONDS
		var slide := minf(t / 0.15, 1.0) * minf((1.0 - t) / 0.15, 1.0)
		var box := Vector2(MoveFeel.FACE_SIZE + 140.0, MoveFeel.FACE_SIZE + 16.0)
		var screen := get_viewport_rect().size
		var y := screen.y * 0.36
		var x := lerpf(-box.x, 16.0, slide) if not hostile else lerpf(screen.x, screen.x - box.x - 16.0, slide)
		var edge := Color("ff6b5e") if hostile else Color("6fb7ff")
		draw_rect(Rect2(Vector2(x, y), box), Color(0.05, 0.06, 0.09, 0.85))
		draw_rect(Rect2(Vector2(x, y), box), edge, false, 3.0)
		if face != null:
			draw_texture_rect(face, Rect2(Vector2(x + 8.0, y + 8.0), Vector2.ONE * MoveFeel.FACE_SIZE), false)
		var font := ThemeDB.fallback_font
		draw_string(font, Vector2(x + MoveFeel.FACE_SIZE + 18.0, y + box.y * 0.45), words, HORIZONTAL_ALIGNMENT_LEFT, 120.0, 18, Color.WHITE)
		draw_string(font, Vector2(x + MoveFeel.FACE_SIZE + 18.0, y + box.y * 0.45 + 30.0), "Reacts!", HORIZONTAL_ALIGNMENT_LEFT, 120.0, 22,
			Color("ffd166"))
