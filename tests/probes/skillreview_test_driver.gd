extends Node
## Probe: the individual skill review's reference table (the designer's Task C of 2026-12-17: every playable
## character's skills, spells and relevant passives by character and progression - unlock, what it does in a fight
## and on a map, what it spends, how long it lasts, its noise, what carries between a fight and a map today, and
## what is still the designer's to decide). Read from the game's own data and functions, never written by hand:
## CharacterSheet.level_entries_of for who has what when, OutsideMoves for what it does on a map, the ledger and
## docs/progression.csv for what has been decided. Nothing here changes anything.
## Writes skill_review.md beside the test logs (tests/run.sh skillreview); docs/skill_review.md is a copy.

const PARTY := ["enfina", "cyrus", "prometheus", "alithia"]
const LEDGER := "res://docs/design_status_ledger.csv"
const PROGRESSION := "res://docs/progression.csv"

## What the map does with each outside use, as it does it (OutsideMoves.use, StealthWatch): what lasts how long.
## The uses that count seconds down; every other is at once, until dismissed or until sprung.
const TIMED := [OutsideMoves.Use.SPEED, OutsideMoves.Use.INVISIBILITY, OutsideMoves.Use.BLIND, OutsideMoves.Use.SCARE,
	OutsideMoves.Use.CONFUSE, OutsideMoves.Use.SWITCH_OFF_MAGIC, OutsideMoves.Use.FLY, OutsideMoves.Use.LURE,
	OutsideMoves.Use.HIDING_SPOT, OutsideMoves.Use.COMPANY, OutsideMoves.Use.SEEMING, OutsideMoves.Use.MISLEAD,
	OutsideMoves.Use.DETECT_MAGIC, OutsideMoves.Use.FLARE, OutsideMoves.Use.SHRINK, OutsideMoves.Use.BECKON]
const UNTIMED := {
	OutsideMoves.Use.NONE: "-",
	OutsideMoves.Use.MEND: "at once",
	OutsideMoves.Use.REVIVE: "at once",
	OutsideMoves.Use.FAMILIAR: "until let go",
	OutsideMoves.Use.READ: "at once (the route stays known)",
	OutsideMoves.Use.AMBUSH: "at once (the fight it starts)",
	OutsideMoves.Use.BLINK: "at once",
	OutsideMoves.Use.TRAP: "until sprung or picked up",
	OutsideMoves.Use.COUNTER_TRAP: "at once",
	OutsideMoves.Use.SUGGEST: "the errand's length",
	OutsideMoves.Use.ARCANE_EYE: "until let go",
	OutsideMoves.Use.STOP_TIME: "a moment",
	OutsideMoves.Use.LOOK_BACK: "a moment",
	OutsideMoves.Use.FIND_THE_WAY: "until reached",
	OutsideMoves.Use.STREW: "until picked up",
}
## Passive switches the map's code reads (found by searching exploration/ and campaign/ for each export).
const ON_A_MAP := ["climbs_anywhere", "sees_in_darkness", "spare_castings", "spare_castings_a_short_rest", "meditates",
	"carries_at_full_pace", "sees_weak_points", "secondary_skills"]
## Passive switches that change how long something lasts.
const LENGTHENS := ["dot_extra_turns", "control_extra_turns"]

var ledger := []
var progression := []
var out: PackedStringArray = []
var counts := {}
## What is flagged for the designer's review by rule, and where in `out` the list of it goes (after the heading).
var review := []
var review_at := 0


func _ready():
	get_tree().create_timer(300.0, true, false, true).timeout.connect(func(): get_tree().quit(2))
	await get_tree().process_frame
	var booted = get_tree().current_scene
	if booted != null:
		booted.queue_free()
		for i in 3:
			await get_tree().process_frame
	Campaign.reset()
	ledger = _read_csv(LEDGER)
	progression = _read_csv(PROGRESSION)
	_heading()
	review_at = out.size()
	for key in PARTY:
		_character(key)
	_review()
	_legend()
	var path: String = HarnessLog.path_for("skillreview").get_base_dir().path_join("skill_review.md")
	var file := FileAccess.open(path, FileAccess.WRITE)
	file.store_string("\n".join(out) + "\n")
	file.close()
	var report := FileAccess.open(HarnessLog.path_for("skillreview"), FileAccess.WRITE)
	report.store_line("wrote %s: %s" % [path, JSON.stringify(counts)])
	report.store_line("FAILURES: 0")
	report.close()
	get_tree().quit(0)


func _read_csv(path: String) -> Array:
	var rows := []
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		return rows
	var header := file.get_csv_line()
	while not file.eof_reached():
		var line := file.get_csv_line()
		if line.size() < header.size():
			continue
		var row := {}
		for i in header.size():
			row[header[i]] = line[i]
		rows.append(row)
	return rows


func _heading():
	out.append("# The skill review: what each of the four has, in a fight and on a map")
	out.append("")
	out.append("For the designer's individual skill review (Task C, 2026-12-17). **Generated** by `tests/run.sh skillreview`")
	out.append("(`tests/probes/skillreview_test_driver.gd`) from the game's own data and functions on %s: run it again" % Time.get_date_string_from_system())
	out.append("after any change, rather than editing this file. Nothing in it is a new decision: where a value is a")
	out.append("PROPOSAL or a default nobody chose, it says so. The legend is at the end.")
	out.append("")
	out.append("**Shared time and tethers · standard rules**")
	out.append("")
	out.append("One round is six active seconds. A carried effect loses time at round end, including a partial final round. A new combat effect counts only the first eligible turn per round. Damage and healing still trigger on extra turns.")
	out.append("")
	out.append("A timed tether spends its starting strength evenly over its unharmed lifetime. An eligible ordinary hit costs 12 independently of HP damage. Temporary HP at impact protects the whole hit. Composure prevents hit loss. Damage Transfer halves loss for the ally, with no transfer of wear to the caster. Poison Dart and Burning Shot cost 6 on impact and 6 per damaging tick. Catalyst counts the remaining ticks once per condition.")
	out.append("")
	var fire: SkillDefinition = SkillDatabase.skills.wildfire
	var nade := ItemDatabase.item("wildfire_gate_nade")
	out.append("**Wildfire** uses ×%s damage and contests the target’s %s with the caster’s %s. Each damaging hit costs %s tether points. The Gate Nade has Item Power %d and opens no gate. Neither directly applies Burn. Fire still ignites flammable ground and melts ice." % [CharacterSheet._figure(fire.ability_modifier), Stats.stat_name(fire.contest_stat), Stats.stat_name(fire.scaling_stat), CharacterSheet._figure(Combat.Grove.impact(fire)), nade.item_power])
	out.append("")
	out.append("Every move uses all of its relevant attribute, on both sides (docs/attribute_scaling.md). Items, and the heals that say their own share, do not.")
	out.append("")


func _character(key: String):
	var definition: CombatantDefinition = CombatantDatabase.combatants.get(key)
	if definition == null:
		return
	out.append("## %s" % definition.name)
	out.append("")
	var facts := ["main attribute %s" % Stats.NAMES[definition.main_stat], "spells answer to %s" % Stats.NAMES[definition.spellcasting_stat]]
	if definition.learns_spells:
		facts.append("knows only the spells learned (Campaign \"Spellbooks\"): starting with %s" % ", ".join(definition.starting_spells.map(_name_of)))
	if definition.half_caster:
		facts.append("a half caster's gates")
	if not definition.subclasses.is_empty():
		facts.append("paths at %d: %s" % [Stats.SUBCLASS_LEVEL, ", ".join(definition.subclasses.map(_path_name))])
	var said := "; ".join(facts)
	out.append(said.left(1).to_upper() + said.substr(1) + ".")
	out.append("")
	var entries := CharacterSheet.level_entries_of(key)
	var levels := entries.keys()
	levels.sort()
	var skills := []
	var passives := []
	for level in levels:
		for entry in entries[level]:
			match entry.kind:
				"skill":
					skills.append({"level": level, "entry": entry})
				"passive", "path_passive":
					passives.append({"level": level, "entry": entry})
	out.append("### Skills and spells")
	out.append("")
	out.append("| Lv | Move | Kind and cost | In a fight | Lasts in a fight | On a map | Lasts on a map | Noise | Carries over | Decided | Open for the designer |")
	out.append("|---|---|---|---|---|---|---|---|---|---|---|")
	for item in skills:
		out.append(_skill_row(key, definition, item.level, item.entry))
	out.append("")
	out.append("### Passives")
	out.append("")
	out.append("| Lv | Passive | What it does | On a map | Lengthens | Decided |")
	out.append("|---|---|---|---|---|---|")
	for item in passives:
		out.append(_passive_row(definition, item.level, item.entry))
	out.append("")
	counts[key] = {"moves": skills.size(), "passives": passives.size()}


func _path_name(path_key) -> String:
	var path := SubclassDefinition.named(path_key)
	return path.name if path != null else String(path_key)


func _name_of(skill_key) -> String:
	var skill: SkillDefinition = SkillDatabase.skills.get(skill_key)
	return skill.name if skill != null else String(skill_key)


func _key_of(resource: Resource) -> String:
	return resource.resource_path.get_file().get_basename()


func _clean(text: String) -> String:
	var plain := text
	var tags := RegEx.create_from_string("\\[[^\\]]*\\]")
	plain = tags.sub(plain, "", true)
	plain = plain.replace("\n", " ").replace("|", "/").strip_edges()
	while plain.contains("  "):
		plain = plain.replace("  ", " ")
	return plain


func _skill_row(key: String, definition: CombatantDefinition, level: int, entry: Dictionary) -> String:
	var skill: SkillDefinition = entry.skill
	var path = entry.get("path")
	var name := "**%s**" % skill.name
	if path != null:
		name += " (%s)" % path.name
	if entry.get("learnable", false):
		name += " (from a book)"
	elif definition.learns_spells and Combat.is_spell(skill) and definition.starting_spells.has(_key_of(skill)):
		name += " (known from the start)"
	var cells := [str(level), name, _kind_and_cost(skill), _in_a_fight(skill), _lasts_in_a_fight(skill)]
	var use := OutsideMoves.use_of(skill)
	cells.append(_on_a_map(skill, use))
	cells.append(_lasts_on_a_map(skill, use))
	cells.append(OutsideMoves.noise_fact(skill) if use != OutsideMoves.Use.NONE or skill.outside_only() else "-")
	_flag_for_review(skill, use, definition)
	cells.append(_carries(skill, use))
	cells.append(_decided(skill.name, definition.name, _key_of(skill)))
	cells.append(_open(skill, use))
	return "| " + " | ".join(cells) + " |"


func _kind_and_cost(skill: SkillDefinition) -> String:
	var said := []
	if skill.outside_only():
		said.append("outside a fight only")
	elif skill.reaction_only:
		said.append("reaction only (%s)" % skill.describe_triggers())
	elif skill.is_secondary:
		said.append("secondary action")
	else:
		said.append("main action")
	if skill.is_reactive and not skill.reaction_only:
		said.append("also a reaction (%s)" % skill.describe_triggers())
	if Combat.is_spell(skill):
		said.append("spell, %s" % Stats.gate_name(skill.spell_slot_level))
		if skill.chooses_gate:
			said.append("through a deeper gate by choice")
	elif skill.spell_slot_level > 0:
		said.append(Stats.gate_name(skill.spell_slot_level))
	if skill.outside_gate > 0:
		said.append("on a map: %s" % Stats.outside_gate_name(skill.outside_gate))
	elif skill.out_of_combat and Combat.is_spell(skill):
		said.append("on a map: Iris first (out of combat)")
	if skill.uses_per_short_rest > 0:
		said.append("%d use%s a short rest" % [skill.uses_per_short_rest, "" if skill.uses_per_short_rest == 1 else "s"])
	if skill.declared:
		said.append("declared: lands at its user's next turn")
	if skill.whole_turn:
		said.append("the whole turn")
	return "; ".join(said)


func _in_a_fight(skill: SkillDefinition) -> String:
	if skill.outside_only():
		return "-"
	var text := _clean(skill.description)
	if text.length() > 220:
		text = text.left(217) + "..."
	return text if text != "" else "(no description)"


func _lasts_in_a_fight(skill: SkillDefinition) -> String:
	if Combat.skill_key_of(skill) in ["detect_magic","invisibility"]:
		return Combat.Grove.detail(skill,true)
	if skill.outside_only():
		return "-"
	var said := []
	var turns := func(count: int) -> String: return "%d turn%s" % [count, "" if count == 1 else "s"]
	for effect in skill.all_effects():
		if effect == null:
			continue
		var type: String = EffectDefinition.EffectType.keys()[effect.type]
		match effect.type:
			EffectDefinition.EffectType.CONDITION:
				if effect.condition == null:
					continue
				if effect.held_by_tether:
					said.append("%s while the tether holds" % effect.condition.display_name)
				else:
					var count: int = effect.condition_duration if effect.condition_duration > 0 else effect.condition.duration
					said.append("%s %s of theirs" % [effect.condition.display_name, turns.call(count)])
				for rank in skill.ranks:
					if rank != null and rank.condition_duration > 0:
						said.append("from level %d: %s" % [rank.level, turns.call(rank.condition_duration)])
			EffectDefinition.EffectType.STAT_MODIFIER, EffectDefinition.EffectType.STAT_MULTIPLIER, EffectDefinition.EffectType.DAMAGE_OVER_TIME:
				said.append("%s %s %s of theirs" % [type.to_lower().replace("_", " "), effect.stat, turns.call(effect.duration)])
			EffectDefinition.EffectType.ZONE:
				var what: String = effect.zone_condition.display_name if effect.zone_condition != null else "a zone"
				if skill.tethered:
					said.append("%s while the tether holds" % what)
				else:
					said.append("%s %s of the caster's (a round each once they are down)" % [what, turns.call(effect.zone_turns)])
			EffectDefinition.EffectType.INVISIBLE:
				said.append("invisible until they act or are the last of their side in sight")
			EffectDefinition.EffectType.SUMMON, EffectDefinition.EffectType.SUMMON_DECOY:
				said.append("%s: %s" % [type.to_lower().replace("_", " "), "while the tether holds" if skill.tethered else "until shattered, felled or the fight ends"])
			EffectDefinition.EffectType.GROW:
				said.append("a change of size: %s" % ("while the tether holds" if skill.tethered else
					(turns.call(effect.duration) + " of theirs" if effect.duration > 0 else "for the fight")))
			EffectDefinition.EffectType.MOVEMENT_CLASS, EffectDefinition.EffectType.RESISTANCE, EffectDefinition.EffectType.UPGRADE_ELEMENT:
				said.append("%s %s of theirs" % [type.to_lower().replace("_", " "), turns.call(effect.duration)])
			EffectDefinition.EffectType.HIDE:
				said.append("hidden until somebody of the other side sees them")
			EffectDefinition.EffectType.FAMILIAR:
				said.append("-")
	if skill.tethered:
		said.append(Combat.Grove.detail(skill,true))
	elif skill.deals_damage:
		said.append(Combat.Grove.detail(skill,true))
	if said.is_empty():
		return "at once"
	var unique := []
	for line in said:
		if not unique.has(line):
			unique.append(line)
	return "; ".join(unique)


func _on_a_map(skill: SkillDefinition, use: int) -> String:
	var said: String = OutsideMoves.use_label(use)
	if skill.outside_use > 0:
		said += " (set on the move)"
	elif use != OutsideMoves.Use.NONE:
		said += " (worked out from its effects)"
	if not Release.keeps_skill(skill):
		said += "; not in the public build"
	return said


func _lasts_on_a_map(skill: SkillDefinition, use: int) -> String:
	if skill.tethered and use != OutsideMoves.Use.NONE and Combat.Grove.CARRIED.has(Combat.skill_key_of(skill)):
		return Combat.Grove.detail(skill,false)
	if use == OutsideMoves.Use.ARCANE_EYE:
		return "%d s, including time perched" % skill.outside_seconds
	if use == OutsideMoves.Use.FAMILIAR:
		return "dismissal, detection or long rest"
	if use == OutsideMoves.Use.SPEED:
		var seconds := skill.outside_seconds if skill.outside_seconds > 0 else OutsideMoves.HURRY_SECONDS
		return "%d s%s" % [seconds, "" if skill.outside_seconds > 0 else " (default)"]
	if use == OutsideMoves.Use.INVISIBILITY:
		return "%d s" % skill.outside_seconds
	if use in TIMED:
		var seconds := OutsideMoves.seconds_of(skill, use)
		if skill.tethered:
			return "%d s (tether %d at %s a second)" % [seconds, skill.tether_strength, CharacterSheet._figure(OutsideMoves.TETHER_PER_SECOND)]
		return "%d s%s" % [seconds, "" if skill.outside_seconds > 0 else " (default)"]
	return UNTIMED.get(use, "-")


func _carries(skill: SkillDefinition, use: int) -> String:
	if use == OutsideMoves.Use.ARCANE_EYE:
		return "perched between maps, time continues until expiry or dismissal"
	if use == OutsideMoves.Use.FAMILIAR:
		return "same form until dismissal, detection or long rest"
	if Combat.skill_key_of(skill) in ["invisibility","detect_magic","elemental_ward","shrink","shared_burden","daylight","light_void","wall_of_stone","kindled_hound","restorative_aura","blight","silence"]:
		return "remaining time or strength where applicable, subject to early endings"
	match use:
		OutsideMoves.Use.INVISIBILITY:
			return "into a fight: invisible from the start, until they act (the seconds left are dropped)"
		OutsideMoves.Use.AMBUSH:
			var more := ""
			var elements := MapElements.elements_of(skill)
			if elements.has(Damage.Type.FIRE) or elements.has(Damage.Type.PLASMA):
				more = "; fire it starts on the map's ground burns on in a fight there, a map beat (%d s) a round" % roundi(MapElements.SPREAD_SECONDS)
			elif elements.has(Damage.Type.ICE):
				more = "; ice it leaves on the map's ground is ice in a fight there, a map beat (%d s) a round" % roundi(MapElements.SPREAD_SECONDS)
			return "into a fight: its opening blow, already paid for" + more
		OutsideMoves.Use.TRAP:
			return "into a fight: a trap that bursts opens it, paid for already"
		OutsideMoves.Use.STREW:
			return "both ways: strewn on the map's ground, in the fight there and back"
	return "none"


## What the ledger and the progression sheet say has been decided about `name`: the latest DecisionStatus of a ledger
## row about it - one whose Variable begins with its name, or whose Source names its file (`key`) - and whether the
## designer's progression sheet lists it.
func _decided(name: String, character: String, key: String) -> String:
	var said := []
	var latest := ""
	var pattern := RegEx.create_from_string("(?i)^%s\\b" % _escaped(name))
	var file := RegEx.create_from_string("[/\\\\]%s\\.tres" % _escaped(key))
	for row in ledger:
		if pattern.search(String(row.get("Variable", "")).strip_edges()) != null or file.search(String(row.get("Source", ""))) != null:
			latest = String(row.get("DecisionStatus", ""))
	if latest != "":
		said.append("ledger: %s" % latest)
	for row in progression:
		if String(row.get("Character", "")).to_lower() == character.to_lower() and String(row.get("FeatureName", "")).to_lower() == name.to_lower():
			var duration := String(row.get("Duration", ""))
			said.append("progression sheet, level %s%s" % [row.get("Level", "?"), (", duration %s" % duration) if duration != "" else ""])
			break
	return "; ".join(said) if not said.is_empty() else "not in the ledger or the sheet"


func _escaped(text: String) -> String:
	var special := "\\^$.|?*+()[]{}"
	var escaped := ""
	for ch in text:
		escaped += ("\\" + ch) if special.contains(ch) else ch
	return escaped


## What is still open about `skill` for the review, by rule: nothing here is decided for the designer.
func _open(skill: SkillDefinition, use: int) -> String:
	var open := []
	var lasts_in_a_fight := skill.all_effects().any(func(effect): return effect != null and effect.type in [
		EffectDefinition.EffectType.CONDITION, EffectDefinition.EffectType.STAT_MODIFIER, EffectDefinition.EffectType.STAT_MULTIPLIER,
		EffectDefinition.EffectType.DAMAGE_OVER_TIME, EffectDefinition.EffectType.ZONE, EffectDefinition.EffectType.GROW,
		EffectDefinition.EffectType.INVISIBLE, EffectDefinition.EffectType.MOVEMENT_CLASS, EffectDefinition.EffectType.RESISTANCE,
		EffectDefinition.EffectType.UPGRADE_ELEMENT, EffectDefinition.EffectType.HIDE])
	if use in TIMED and lasts_in_a_fight and not skill.outside_only():
		open.append("whether it carries between a fight and a map (time-based) or stays as it is")
	elif use in TIMED and not skill.outside_only():
		open.append("whether what it does on a map has a counterpart in a fight")
	if use in TIMED and skill.outside_seconds == 0 and not skill.tethered and use != OutsideMoves.Use.INVISIBILITY:
		open.append("its seconds on a map are the default table's, a PROPOSAL")
	if skill.tethered and use in TIMED and not Combat.Grove.CARRIED.has(Combat.skill_key_of(skill)):
		open.append("whether the tether's bar is what carries")
	if (use != OutsideMoves.Use.NONE or skill.outside_only()) and skill.noise == SkillDefinition.Loudness.UNMARKED:
		open.append("noise unmarked")
	return "; ".join(open) if not open.is_empty() else "-"


## A move flagged for the designer's review, by rule and never decided here: one marked as making a noise on a map that
## nobody is said to hear (no Noise Tiles). The designer, 2026-12-18: "Flag Wildfire's Loud designation with zero hearing
## range for review. Do not assign a radius."
func _flag_for_review(skill: SkillDefinition, use: int, definition: CombatantDefinition):
	if use == OutsideMoves.Use.NONE and not skill.outside_only():
		return
	if skill.noise in [SkillDefinition.Loudness.QUIET, SkillDefinition.Loudness.LOUD] and skill.noise_tiles <= 0:
		var line := "- **%s** (%s): marked %s, with no Noise Tiles, so nobody hears it on a map. No distance is given it here." % [
			skill.name, definition.name, "Loud" if skill.noise == SkillDefinition.Loudness.LOUD else "Quiet"]
		if not review.has(line):
			review.append(line)


## The list of what is flagged for review, put in after the heading.
func _review():
	var lines := ["## For review", "", "Flagged by rule for the designer's review; nothing in this list is decided.", ""]
	if review.is_empty():
		lines.append("- Nothing flagged.")
	lines.append_array(review)
	lines.append("")
	for i in lines.size():
		out.insert(review_at + i, lines[i])
	counts["for_review"] = review.size()


func _passive_row(definition: CombatantDefinition, level: int, entry: Dictionary) -> String:
	var passive: PassiveDefinition = entry.passive
	var path = entry.get("path")
	var name := "**%s**" % passive.name
	if path != null:
		name += " (%s)" % path.name
	var does := _clean(passive.description)
	if does == "":
		does = _clean(" ".join(passive.describe_effects()))
	if does.length() > 220:
		does = does.left(217) + "..."
	var on_a_map := []
	for property in ON_A_MAP:
		var value = passive.get(property)
		if value is bool and value or (value is int or value is float) and value > 0 or value is Array and not value.is_empty():
			on_a_map.append(property)
	var lengthens := []
	for property in LENGTHENS:
		var value = passive.get(property)
		if (value is int or value is float) and value > 0:
			lengthens.append("%s +%s" % [property, str(value)])
	return "| %d | %s | %s | %s | %s | %s |" % [level, name, does if does != "" else "(no description)",
		", ".join(on_a_map) if not on_a_map.is_empty() else "-", ", ".join(lengthens) if not lengthens.is_empty() else "-",
		_decided(passive.name, definition.name, _key_of(passive))]


func _legend():
	out.append("## Legend")
	out.append("")
	out.append("- **Lv**: the level it comes at - a skill's Required Level, a spell's gate opening (`CharacterSheet.comes_in`),")
	out.append("  a path's at %d at the soonest. As the character sheet's Levels page lists them." % Stats.SUBCLASS_LEVEL)
	out.append("- **Kind and cost**: main or secondary action, reaction, or outside a fight only; a spell's gate; a map's own")
	out.append("  gate (Iris, Mnemosyne); uses a short rest.")
	out.append("- **In a fight**: the move's own description, as the player reads it.")
	out.append("- **Lasts in a fight**: from its effects - a condition's turns are the bearer's own, a zone's the caster's.")
	out.append("- **On a map**: `OutsideMoves.use_of` - set on the move (its Outside Use), or worked out from its effects.")
	out.append("- **Lasts on a map**: `OutsideMoves.seconds_of`; \"(default)\" is `OutsideMoves.SECONDS` or `HURRY_SECONDS`,")
	out.append("  PROPOSAL test values. Reviewed tethers use one shared bar.")
	out.append("- **Noise**: `OutsideMoves.noise_fact`, only for what can be used on a map.")
	out.append("- **Carries over**: what of it crosses between a fight and a map today, beyond what is said at the top.")
	out.append("- **Decided**: the latest DecisionStatus of a ledger row naming it (`docs/design_status_ledger.csv`), and")
	out.append("  whether the designer's progression sheet (`docs/progression.csv`) lists it. Everything listed is")
	out.append("  implemented: it is in the data the game loads.")
	out.append("- **Open for the designer**: found by rule - a timed map use beside a lasting fight effect, a default's")
	out.append("  seconds, a tether, unmarked noise. Nothing in this table decides any of it.")
	out.append("- **For review** (the list after the heading): found by rule - a move marked Quiet or Loud with no Noise Tiles.")
