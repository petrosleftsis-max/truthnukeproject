extends CanvasLayer
class_name ReactionPrompt
## Asks the player whether to spend a combatant’s reaction when it
## triggers, instead of it firing automatically.
##
## A reaction is a scarce resource, usually one between turns,
## so spending it on the first enemy to walk past is rarely the right call.
## This hands that judgement to the player.
##
## Only for the player's own combatants. Enemies still react on their first
## opportunity, so the AI needs no decision-making for it.
##
## Combat awaits ask(), which parks the mover mid-step until an answer comes
## back - the same await that already lets a reaction's animation play out
## before movement continues.


## True if the player chose to use it, false if they passed. Not a signal,
## because the caller wants the answer inline rather than as an event.
var _answer := false
var _waiting := false
## Which of choose()'s skills was picked, or -1.
var _choice := -1
## Who answers, in co-op: the player who steers the one reacting, or whoever
## has the board (Coop.ANYONE).
var _decider := -1
## Over a network: waiting for the other machine's player to answer (Net).
var _asking_afar := false


func _ready():
	$Panel.visible = false
	$Panel/VBox/Buttons/UseButton.pressed.connect(func(): _answer_with(true))
	$Panel/VBox/Buttons/SkipButton.pressed.connect(func(): _answer_with(false))
	FocusLoop.link([$Panel/VBox/Buttons/UseButton, $Panel/VBox/Buttons/SkipButton])


## Puts the question up and waits for an answer. Returns true to use the
## reaction, false to pass on it.
##
## Passing is only "not this time": the reaction stays unspent, so the next
## enemy to break away this round asks again.
var battle: Combat


# PROPOSAL wording. A readied spell was paid for as it was readied, and what is left to pay is the reaction. Free or not is asked of
# whoever `skill` would land on, a readied move's too, as the reaction itself asks it (Combat.free_against: Reads the Form).
static func cost_line(fight: Combat, actor: Dictionary, target: Dictionary, ready := false, skill: SkillDefinition = null) -> String:
	if not is_instance_valid(fight):
		return "Reaction"
	var left := maxi(0, int(actor.get("reactions_per_round", 1)) - int(actor.get("reactions_spent", 0)))
	if actor.get("reaction_used", false):
		left = 0
	var lands_on: Array = [target]
	if skill != null and target.has("position"):
		lands_on = fight._readied_landing(actor, skill, target).victims if ready else fight.reaction_targets(actor, target, skill, target.position)
	if not fight.free_against(actor, lands_on).is_empty():
		return "Reads the Form · Free reaction · %d left" % left
	return "Reactions %d → %d · Return next turn" % [left, maxi(0, left - 1)]


static func health(who: Dictionary) -> String:
	var name_text: String = who.get("name", "")
	if who.has("hp"):
		name_text += " · %d HP" % who.hp
		if who.get("temp_hp", 0) > 0:
			name_text += " + %d temporary" % who.temp_hp
	return name_text


static func forecast(fight: Combat, actor: Dictionary, target: Dictionary, skill: SkillDefinition) -> String:
	if not is_instance_valid(fight) or not actor.has("position") or not target.has("position"):
		return ""
	# Out of turn, as it will land: some of what is behind it is for that alone (Drills III), and nothing of a cast of theirs that
	# may be under way, or about to be amplified, goes into it.
	var kept := fight._put_by()
	actor["reacting"] = true
	var hit := fight.predict_hit(actor, target, skill)
	fight._take_up_again(kept)
	if hit.heal > 0:
		return "+%d HP" % hit.heal
	if hit.deals_damage:
		if hit.contested:
			return "%d damage · Contest %d vs %d" % [hit.damage, hit.our_stat, hit.their_stat]
		return "%d damage · %d%%" % [hit.damage, hit.hit_chance]
	return skill.description


func detail_for(reactor: Dictionary, target: Dictionary, skill: SkillDefinition, happening: String, label: String, option: Dictionary = {}) -> String:
	var ready: bool = option.get("readied", false)
	var why: String = option.get("why", happening)
	why = "%s is leaving range" % target.name if why == "" else why[0].to_upper() + why.substr(1)
	var lines := [why]
	var incoming: SkillDefinition = option.get("incoming")
	var victim: Dictionary = option.get("protected", {})
	if is_instance_valid(battle) and incoming != null and incoming.deals_damage and not victim.is_empty() and option.has("source"):
		var estimate := battle.predict_hit(option.source, victim, incoming)
		if estimate.deals_damage:
			lines.append("%s · About %d incoming on hit" % [health(victim), roundi(estimate.damage * option.get("power", 1.0))])
	var using := label if label != "" else skill.name
	lines.append("%s · %s → %s" % [health(reactor), using, health(target) if not is_same(target, reactor) else "Self"])
	var charge := cost_line(battle, reactor, target, ready, skill)
	var blocked := ready and skill.spell_slot_level > 0 and is_instance_valid(battle) and battle.cannot_cast_here(reactor)
	var preview := "Casting blocked" if blocked else forecast(battle, reactor, target, skill)
	if preview != "":
		lines.append(preview)
	# Reactive attacks use spend_slot_for directly. Only normal casts check spare castings first.
	if not ready and not skill.steps_in and skill.spell_slot_level > 0 and is_instance_valid(battle):
		if not battle.casts_without_gates(reactor):
			var gate := battle.slot_available_for(reactor, skill.spell_slot_level)
			if gate > 0:
				charge += " · " + Stats.gate_name(gate)
	if skill.tethered and Combat.holds_tether(reactor):
		charge += "\nIt lets go of %s." % reactor.tether.name
	lines.append(charge)
	return "\n".join(lines)


func ask(reactor: Dictionary, target: Dictionary, skill: SkillDefinition, happening: String = "", label: String = "", option: Dictionary = {}) -> bool:
	return await ask_about("%s can react" % reactor.name, detail_for(reactor, target, skill, happening, label, option), reactor)


## Whose question it is about `comb`: whoever plays them, and what somebody called up is asked of whoever plays its summoner
## (Combat.player_of). Never whoever has the focus: that is each machine's own - a menu open on one of two - and each would take the
## question for its own to answer.
func _asked_of(comb: Dictionary) -> int:
	if comb.is_empty():
		return Coop.ANYONE
	return battle.player_of(comb) if is_instance_valid(battle) else Coop.controller_of(comb.get("combatant_key", ""))


func _show_detail(words: String):
	$Panel/VBox/Detail.text = words


## Which of `skills` to use on `target` as they leave `reactor`'s reach - a
## swing or a grab (Combat "Holding on") - one button each, then Skip. The
## index of the one chosen, or -1 to let them go.
func choose(reactor: Dictionary, target: Dictionary, skills: Array, happening: String = "", labels: Array = [], options: Array = []) -> int:
	var row := $Panel/VBox/Buttons
	var use_button: Button = $Panel/VBox/Buttons/UseButton
	var skip_button: Button = $Panel/VBox/Buttons/SkipButton
	use_button.visible = false
	var made: Array = []
	var details := []
	for i in skills.size():
		var button := Button.new()
		button.custom_minimum_size = use_button.custom_minimum_size
		button.text = labels[i] if i < labels.size() else skills[i].name
		var option: Dictionary = options[i] if i < options.size() else {}
		var words := detail_for(reactor, option.get("target", target), skills[i], happening, button.text, option)
		details.append(words)
		button.focus_entered.connect(_show_detail.bind(words))
		button.mouse_entered.connect(_show_detail.bind(words))
		button.pressed.connect(func(): _choose(i))
		row.add_child(button)
		row.move_child(button, skip_button.get_index())
		made.append(button)
	FocusLoop.link(made + [skip_button])
	_choice = -1
	_decider = _asked_of(reactor)
	var detail: String = details[0] if not details.is_empty() else happening
	var used := await _put_up("%s can react" % reactor.name, detail, made[0] if not made.is_empty() else skip_button)
	for button in made:
		button.queue_free()
	use_button.visible = true
	FocusLoop.link([use_button, skip_button])
	return _choice if used else -1


## One of `labels`, a button each - which of somebody's containers a Steal
## empties (Combat._choose_container), say. The index picked; Escape takes the
## first, since something has to be chosen. `whose` choice it is, and so whom to ask.
func pick(title: String, detail: String, labels: Array, whose: Dictionary = {}) -> int:
	var row := $Panel/VBox/Buttons
	var use_button: Button = $Panel/VBox/Buttons/UseButton
	var skip_button: Button = $Panel/VBox/Buttons/SkipButton
	use_button.visible = false
	skip_button.visible = false
	var made: Array = []
	for i in labels.size():
		var button := Button.new()
		button.custom_minimum_size = Vector2(maxf(use_button.custom_minimum_size.x, 150), use_button.custom_minimum_size.y)
		button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		button.text = labels[i]
		button.pressed.connect(func(): _choose(i))
		row.add_child(button)
		made.append(button)
	FocusLoop.link(made)
	_choice = -1
	_decider = _asked_of(whose)
	var chose := await _put_up(title, detail, made[0] if not made.is_empty() else use_button)
	for button in made:
		button.queue_free()
	use_button.visible = true
	skip_button.visible = true
	FocusLoop.link([use_button, skip_button])
	return _choice if chose else 0


## The same question in other words - a ward (Combat._offer_ward) rather than a
## swing at somebody leaving. `whose` it is, and so whom to ask.
func ask_about(title: String, detail: String, whose: Dictionary = {}) -> bool:
	_decider = _asked_of(whose)
	return await _put_up(title, detail, $Panel/VBox/Buttons/UseButton)


## Shows the question with `first` lit, and waits for the answer. Over a
## network it is put up only on the machine of whoever decides - the other
## waits for what they chose (Net.decided), counted as asking all the while. In
## any fight the answer goes through Net, which keeps it for a player who joins
## the fight later and plays it through.
func _put_up(title: String, detail: String, first: Control) -> bool:
	var decider := _decider
	_decider = Coop.ANYONE
	var net = get_node_or_null("/root/Net")
	if net == null or not net.in_a_fight():
		return await _ask_here(decider, title, detail, first)
	# Nobody named: whoever plays the one whose turn it is, which both machines know alike.
	var who := decider if decider != Coop.ANYONE else (_asked_of(battle.get_current_combatant()) if is_instance_valid(battle) else 0)
	_asking_afar = true
	var answer = await net.decided(who, func(): return [await _ask_here(decider, title, detail, first), _choice])
	_asking_afar = false
	if not answer is Array or answer.size() < 2:
		answer = [false, -1]
	_choice = int(answer[1])
	_answer = bool(answer[0])
	return _answer


## The question put up here, and the answer waited for.
func _ask_here(decider: int, title: String, detail: String, first: Control) -> bool:
	# In co-op, theirs to answer alone (Coop.focus) while it is up.
	if decider != Coop.ANYONE:
		Coop.take_focus(decider, self)
		if Coop.on():
			title = "%s - %s" % [title, Coop.name_of(decider)]
	$Panel/VBox/Title.text = ("P%d   ·   " % (decider + 1) if Coop.on() and decider >= 0 else "") + title
	$Panel/VBox/Detail.text = detail
	$Panel.visible = true
	first.grab_focus()
	_waiting = true
	while _waiting:
		await get_tree().process_frame
	$Panel.visible = false
	# Hand focus back, or the camera stays frozen thinking a menu is open.
	var focused = get_viewport().gui_get_focus_owner()
	if focused != null:
		focused.release_focus()
	Coop.let_go(self)
	return _answer


## Whether a question is up and waiting for an answer right now. CController
## reads this to pause its movement timeouts, rather than being told to, so
## there is no state to be left behind if ask() is interrupted.
func is_asking() -> bool:
	return _waiting or _asking_afar


func _answer_with(use_it: bool):
	if not _waiting:
		return
	_answer = use_it
	_waiting = false


## One of choose()'s buttons.
func _choose(index: int):
	if not _waiting:
		return
	_choice = index
	_answer_with(true)


func _unhandled_input(event):
	if not _waiting or not event.is_pressed() or event.is_echo():
		return
	# Escape passes, matching every other "get me out of here" in the game.
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		_answer_with(false)
