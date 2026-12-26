extends GridContainer
class_name ConditionStrip
## The little marks saying what is currently on a combatant - poisoned, slowed,
## hasted, burning - hung beside a party portrait or under a turn-queue icon.
##
## A grid rather than a row, so a lot of them wrap onto another line instead of
## running on sideways: under a face in the turn queue a row that long ran
## beneath the next face along, and nobody could tell whose marks they were.
##
## Everything a status effect does was previously only in the combat log, which
## scrolls away: two turns later there is nothing on screen saying why somebody
## is moving three tiles instead of five. This is that, permanently, where the
## portraits already are.
##
## One mark per effect, and the reading is in the tooltip - a strip of icons
## says "something is on them", and hovering says what, how long, and how much
## it is costing per turn.

## Everything uses the same mark for now. When conditions get art of their own
## this is where it comes from, and nothing else changes.
const MARK := preload("res://art/icons/fire_icon.png")

const MARK_SIZE := Vector2(22, 22)
## Tinted by what the effect does to you rather than by what kind it is: red
## for anything working against you, green for anything helping. Which of the
## two it is, is the thing worth seeing at a glance.
const HARMFUL := Color(1.0, 0.45, 0.4)
const HELPFUL := Color(0.55, 0.85, 0.55)

var _combat: Combat = null

## How big each mark is drawn. A face in the turn queue is small, so the marks
## under it are too.
var mark_size := MARK_SIZE


func _init():
	columns = 4
	add_theme_constant_override("h_separation", 2)
	add_theme_constant_override("v_separation", 2)


## Rebuilds the strip for `comb`. Safe to call every time anything changes;
## there are never more than a handful of marks.
func show_for(comb: Dictionary, combat: Combat):
	for child in get_children():
		remove_child(child)
		child.queue_free()
	var ordered := states_of(comb, combat)
	ordered.sort_custom(func(a, b): return (a.turns if a.turns else 999) < (b.turns if b.turns else 999))
	var summary := "\n\n".join(ordered.map(func(entry): return entry.text))
	for state in ordered:
		var mark := _mark(state.text, state.helpful, state.get("tag", ""), state.get("turns", 0), state.get("picture"), state.get("subject", ""))
		if ordered.size() > 1:
			mark.set_meta("inspection", summary)
		add_child(mark)


## How many of their turns `effect` has left, for the number on its mark: 0 for one with no count of its own (on a tether, until they
## get up, until the last image is gone).
func turns_left(comb: Dictionary, effect: Dictionary) -> int:
	if effect.get("held_by_tether", false) or effect.has("zone_id"):
		return 0
	var condition = effect.get("condition") if effect.get("stat", "") == "condition" else null
	if condition != null and (condition.getting_up_share > 0.0 or condition.evades_hits > 0):
		return 0
	var left: int = effect.get("duration", 0)
	return left if left > 0 and left < 90 else 0


## What is on `comb`, each as the words its mark's tooltip shows and whether it
## helps them. The character sheet reads its State section from here too, so
## the two places that say what is on somebody say it the same way.
func states_of(comb: Dictionary, combat: Combat) -> Array:
	_combat = combat
	var found := []
	for effect in comb.get("status_effects", []):
		var described = describe(comb, effect)
		if described == "":
			continue
		var state := {"text": described, "helpful": _is_helpful(effect)}
		var condition = effect.get("condition") if effect.get("stat", "") == "condition" else null
		if condition is ConditionDefinition:
			state["tag"] = tag_of(condition)
			state["picture"] = condition.mark_picture
			# What the glossary opens on it (GlossaryPanel.SUBJECT_META; the designer, 2026-12-06).
			state["subject"] = "condition:" + condition.resource_path
		state["turns"] = turns_left(comb, effect)
		found.append(state)
	return found


func _mark(tooltip: String, helpful: bool, tag: String = "", turns: int = 0, picture = null, subject: String = "") -> TextureRect:
	var icon = TextureRect.new()
	if subject != "":
		icon.set_meta(GlossaryPanel.SUBJECT_META, subject)
	icon.texture = picture if picture != null else MARK
	icon.custom_minimum_size = mark_size
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	# Only the mark itself takes the colour; the letter on it stays white.
	icon.self_modulate = Color.WHITE if picture != null else (HELPFUL if helpful else HARMFUL)
	# Without this the mouse passes straight through and there is no tooltip.
	icon.mouse_filter = Control.MOUSE_FILTER_STOP
	icon.tooltip_text = TooltipText.wrap(tooltip)
	# Every mark is the same picture, so each carries the start of what it is
	# - Bu, Bl, Po, Ph - to tell two of them apart unhovered.
	var letter := tag if tag != "" else tag_for(tooltip)
	if letter != "":
		var badge := SkillLook.letter_badge(icon, letter, maxi(8, int(mark_size.y * 0.5)))
		badge.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		badge.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		badge.offset_right = 0
		badge.offset_bottom = 0
		if mark_size.y < MARK_SIZE.y:
			badge.add_theme_constant_override("outline_size", 3)
	# Turns left in the corner, where there is room for it to be read.
	if turns > 0 and mark_size.y >= MARK_SIZE.y:
		var count := Label.new()
		count.name = "TurnsLeft"
		count.text = str(turns)
		count.mouse_filter = Control.MOUSE_FILTER_IGNORE
		count.add_theme_font_size_override("font_size", maxi(9, int(mark_size.y * 0.42)))
		count.add_theme_color_override("font_color", Color("fff3c4"))
		count.add_theme_color_override("font_outline_color", Color.BLACK)
		count.add_theme_constant_override("outline_size", 4)
		count.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
		count.grow_horizontal = Control.GROW_DIRECTION_BEGIN
		count.grow_vertical = Control.GROW_DIRECTION_BEGIN
		count.offset_left = -int(mark_size.y * 0.42)
		count.offset_top = -int(mark_size.y * 0.5)
		count.offset_right = 2
		count.offset_bottom = 3
		count.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		icon.add_child(count)
	return icon


## The two letters a mark carries: the first two of what the effect is called.
## One letter was not enough - Burn and Blind were both B, Fear and Frozen both
## F - and two still fit on the small marks under the turn queue.
static func tag_for(text: String) -> String:
	var name := text.strip_edges()
	if name == "":
		return ""
	return name.left(1).to_upper() + name.substr(1, 1).to_lower()


## The two letters `condition`'s mark carries: its own Tag, or else the first
## two of its name.
static func tag_of(condition: ConditionDefinition) -> String:
	return condition.tag if condition.tag != "" else tag_for(condition.display_name)


## Whether this is something the combatant wants. A buff is a raised stat; a
## condition is judged by its own effects, since "Blessed" and "Blinded" are
## stored identically.
## Whether `condition` is one somebody wants on them - judged by what it does.
static func condition_helps(condition: ConditionDefinition) -> bool:
	if condition == null:
		return false
	if condition.dot_modifier > 0.0 or condition.dot_max > 0:
		return false
	if condition.skips_turn or condition.prevents_movement or condition.prevents_secondary or condition.prevents_spells or condition.obeys_order \
			or condition.pushed_tiles > 0 or condition.slides_when_shoved:
		return false
	return condition.movement_change > 0 or condition.accuracy_change > 0 or not condition.immune_to_conditions.is_empty() \
		or condition.is_darkness or condition.makes_invisible or condition.evades_hits > 0 or condition.sees_in_darkness \
		or condition.sees_the_unseen or condition.climbs_anywhere or condition.keeps_tether_when_hurt or condition.source_takes_share > 0.0 \
		or condition.damage_taken_change < 0.0


func _is_helpful(effect: Dictionary) -> bool:
	match effect.get("stat", ""):
		"dot":
			return false
		"condition":
			return condition_helps(effect.get("condition"))
		"element_up":
			return true
		"movement_class":
			# Being lifted off the ground opens tiles rather than closing them.
			# Being put back on it is the only unwelcome direction, and nothing
			# in the game does that yet.
			return effect.get("amount", 0) != 0
	if effect.get("op", "add") == "mul":
		return effect.get("multiplier", 1.0) > 1.0
	return effect.get("amount", 0) > 0


## What one effect is doing, in the words the tooltip shows. Empty for anything
## with nothing worth saying.
func describe(comb: Dictionary, effect: Dictionary) -> String:
	match effect.get("stat", ""):
		"dot":
			var per_turn = _tick(comb, effect.get("dot_base", 0.0), effect.get("damage_type", 0),
				effect.get("min_amount", 0), effect.get("max_amount", 0))
			var name = effect.get("source_name", "")
			var opening = "Lingering wound" if name == "" else "Lingering wound from %s" % name
			var ticks = _ticks_left(comb, effect)
			return "%s\n%d %s damage a turn for %s (%d in all)\n%s" % [
				opening, per_turn, Damage.type_name(effect.get("damage_type", 0)).to_lower(),
				_turns(ticks), per_turn * ticks, _wears_off(comb, effect)
			]
		"condition":
			return _describe_condition(comb, effect)
		"element_up":
			return "Element raised
Their next damaging spell lands as the upgraded form of its element.
%s" % _wears_off(comb, effect)
		"movement_class":
			var moving_as = Stats.movement_class_name(effect.get("amount", 0))
			var lines := ["Moving as %s" % moving_as.to_lower()]
			if effect.get("amount", 0) == 1:
				lines.append("Crosses what stops a walker, and ignores rough ground.")
			lines.append(_wears_off(comb, effect))
			return "
".join(lines)
	return _describe_stat_change(comb, effect)


func _describe_condition(comb: Dictionary, effect: Dictionary) -> String:
	var condition: ConditionDefinition = effect.get("condition")
	if condition == null:
		return ""
	var lines := [condition.display_name]
	if condition.description != "":
		lines.append(Combat.condition_said(condition, effect))
	var doing := []
	if condition.dot_modifier > 0.0 or condition.dot_max > 0:
		var turns = _ticks_left(comb, effect)
		var dot_base = effect.get("dot_base", 0.0)
		var flavour = Damage.type_name(condition.dot_type).to_lower()
		if dot_base > 0.0:
			var per_turn = _tick(comb, dot_base, condition.dot_type,
				condition.dot_min, condition.dot_max)
			doing.append("%d %s damage a turn (%d in all)" % [per_turn, flavour, per_turn * turns])
		else:
			# An item's version rolls fresh every turn, so what there is to show
			# is the spread. Rolling one number here would name a figure the
			# tooltip disagreed with the next time it was built.
			var low = _tick(comb, 0.0, condition.dot_type, condition.dot_min, condition.dot_min)
			var high = _tick(comb, 0.0, condition.dot_type, condition.dot_max, condition.dot_max)
			doing.append("%d-%d %s damage a turn (%d-%d in all)" % [
				low, high, flavour, low * turns, high * turns])
	if condition.movement_change != 0:
		doing.append("%+d speed" % condition.movement_change)
	if condition.movement_factor != 1.0:
		doing.append("speed x%s" % String.num(condition.movement_factor, 2))
	if condition.pushed_tiles > 0 and effect.has("way"):
		doing.append("driven %d tiles %s as each turn starts" % [condition.pushed_tiles, Combat.WAY_LABELS[maxi(Combat.WAYS.find(effect.way), 0)].to_lower()])
	if condition.slides_when_shoved:
		doing.append("pushed or pulled, slides until something stops them")
	if condition.accuracy_change != 0:
		doing.append("%+d%% to hit" % condition.accuracy_change)
	if condition.defense_change != 0.0:
		doing.append("%+d%% defense" % roundi(condition.defense_change * 100))
	if condition.max_range > 0:
		doing.append("cannot reach past %d tile(s)" % condition.max_range)
	if condition.skips_turn:
		doing.append("loses their turn")
	if condition.prevents_movement:
		doing.append("cannot move or be moved" if condition.cannot_be_moved else "cannot move")
	elif condition.cannot_be_moved:
		doing.append("cannot be moved")
	# Who frightened them, by name: that is whom they keep away from.
	var feared: Dictionary = _combat.fear_source_of(comb, effect) if _combat != null else {}
	if not feared.is_empty():
		doing.append("cannot approach %s" % feared.name)
	if condition.prevents_secondary:
		doing.append("no secondary action")
	if condition.prevents_reactions:
		doing.append("no reactions")
	if condition.takes_the_main_action:
		doing.append("no main action in their next turn")
	if condition.prevents_spells:
		doing.append("cannot cast spells")
	if condition.evades_hits > 0:
		doing.append("%d images left" % effect.get("images_left", condition.evades_hits))
	if condition.obeys_order and effect.has("order") and not condition.description.contains(Combat.ORDER_HERE):
		doing.append("ordered: %s" % Combat.ORDER_LABELS[clampi(effect.order, 0, Combat.ORDER_LABELS.size() - 1)].to_lower())
	if not doing.is_empty():
		lines.append(", ".join(doing))
	if condition.holds:
		# Held (Grab): it lasts as long as the grip, not a number of turns.
		var holder: Dictionary = _combat.holder_of(comb) if _combat != null else {}
		if holder.is_empty():
			lines.append("Until they break free - their main action - or are let go")
		else:
			lines.append("Held by %s until they break free - their main action, %d%% a try - or are let go" % [
				holder.name, _combat.break_free_chance(comb, holder)])
		return "\n".join(lines)
	lines.insert(1, _wears_off(comb, effect))
	return "\n".join(lines)


func _describe_stat_change(comb: Dictionary, effect: Dictionary) -> String:
	var stat = effect.get("stat", "")
	if stat == "":
		return ""
	var named = effect.get("source_name", "")
	var lines := []
	if effect.get("op", "add") == "mul":
		var multiplier = effect.get("multiplier", 1.0)
		lines.append("%s x%s" % [Stats.word_for(stat).capitalize(), multiplier])
	else:
		lines.append("%s %+d" % [Stats.word_for(stat).capitalize(), effect.get("amount", 0)])
	if named != "":
		lines.append("From %s" % named)
	lines.append(_wears_off(comb, effect))
	return "\n".join(lines)


## What a tick will actually take off this combatant: the same arithmetic the
## tick itself does, so the tooltip and the log can never disagree.
func _tick(comb: Dictionary, dot_base: float, damage_type: int, flat_min: int, flat_max: int) -> int:
	if _combat == null:
		return 0
	return _combat.resisted_damage(comb, damage_type, _combat.dot_tick(comb, dot_base, flat_min, flat_max))


func _turns(count: int) -> String:
	return "1 turn" if count == 1 else "%d turns" % count


## How many more ticks a lingering effect has in it - Combat.ticks_left, or its
## duration when there is no battle to ask.
func _ticks_left(comb: Dictionary, effect: Dictionary) -> int:
	if _combat == null:
		return effect.get("duration", 0)
	return _combat.ticks_left(comb, effect)


## When `effect` comes off `comb`, in the words a tooltip says it. Counted in
## their own turns, the one they are in the middle of included; which end of a
## turn it goes at is the effect's own (Combat.turns_stored) - and worth saying,
## since it decides whether it is still there when they next act.
func _wears_off(comb: Dictionary, effect: Dictionary) -> String:
	# No count of its own: until it is ended.
	if effect.get("held_by_tether", false) or (effect.has("zone_id") and effect.has("tether_of")):
		return "For as long as the tether holds"
	if effect.get("condition") != null and effect.condition.getting_up_share > 0.0:
		return "Until they get up"
	if effect.get("condition") != null and effect.condition.evades_hits > 0:
		return "Until the last image is gone"
	var acting = _combat != null and comb == _combat.get_current_combatant()
	# Their turns still to come that it covers whole.
	var ahead: int = effect.get("duration", 0) - (1 if acting else 0)
	if effect.get("ends_at_start", false):
		if ahead <= 0:
			return "Wears off as their next turn starts"
		return "Holds through their next %s, and wears off as the one after starts" % _turns(ahead)
	if ahead <= 0:
		return "Wears off at the end of this turn"
	if ahead == 1:
		return "Wears off at the end of their next turn"
	return "Holds through their next %s, and wears off as the last ends" % _turns(ahead)
