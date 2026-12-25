extends "res://FieldHarness.gd"
## Enfina's Grab and Hurl on her own side (Combat "Enfina", meant_for_a_friend; the designer, 2026-12-25: "Allow Enfina to use hurl and
## grab on allies. She always succeeds against allies"). Let go with the player's own controls - a click on the board, on a face, with a
## pad - at every level, however strong the friend, and nobody hurt by it. The click was refused ("Grab is only for enemies") while
## everything under it worked, and Hurl on a friend was only from level 8.

const LEVELS := [1, 7, 8, 18, 64]
const FRIENDS := ["cyrus", "prometheus", "alithia"]


func suite() -> String:
	return "onfriends"


func time_limit() -> float:
	return 240.0


func run_sections():
	for i in LEVELS.size():
		await at_level(LEVELS[i], i)
	await open_fight(18)
	lay_the_field()
	how_it_is_aimed()
	await from_their_faces()
	await caught_and_thrown()
	await what_still_refuses()
	await the_other_side_still_fights_it()
	await close_fight()


## Everybody off the field, `friend` beside her on it, her turn begun: one who would win any contest of strength against her.
func beside_her(friend: Dictionary) -> Dictionary:
	bench()
	var enfina := who("enfina")
	turn_for(enfina, spot(5, 3))
	put(friend, spot(6, 3))
	friend.stats["physical"] = 400
	friend.skill_used_this_turn = false
	was_asked.clear()
	return enfina


## One of them both ways by hand, the others asked after; all three both ways at the first level and the last.
func at_level(level: int, turn: int):
	log_line("======== level %d ========" % level)
	await open_fight(level)
	if not lay_the_field():
		ok(false, "open ground for it")
		await close_fight()
		return
	var enfina := who("enfina")
	ok(enfina.level == level and enfina.skill_list.has("grab") and enfina.skill_list.has("hurl"), "Enfina at level %d has Grab and Hurl" % level)
	for i in FRIENDS.size():
		var friend := who(FRIENDS[i])
		if level == LEVELS[0] or level == LEVELS[-1] or i == turn % FRIENDS.size():
			await by_hand(friend)
			continue
		beside_her(friend)
		for key in ["grab", "hurl"]:
			controller.set_selected_skill(key, key == "grab")
			controller.begin_target_selection()
			var said: String = controller.refusal_at(friend.position, friend)
			ok(said == "" and controller.is_valid_skill_target(friend), "%s can be clicked at %s" % [SkillDatabase.skills[key].name, friend.name], said)
			controller.cancel_skill_selection(true)
	await close_fight()


func by_hand(friend: Dictionary):
	var enfina := beside_her(friend)
	var his: int = friend.hp
	var said: String = await click_with("grab", friend.position, true)
	ok(said == "" and combat.holder_of(friend).get("id", -1) == enfina.id, "Grab, clicked at %s, takes hold of them, Physical %d to her %d" % [friend.name,
		combat.stat_of(friend, Stats.Type.PHYSICAL), combat.stat_of(enfina, Stats.Type.PHYSICAL)], said)
	ok(friend.hp == his and enfina.secondary_used_this_turn and not enfina.skill_used_this_turn, "  unhurt, for her secondary action")
	ok(combat.drag_cost(enfina) == 1, "  and carried along for nothing")
	said = await click_with("hurl", friend.position, false, spot(5, 1))
	ok(said == "" and friend.position == spot(5, 1), "Hurl, clicked at %s and then at a tile, lands them on it" % friend.name, "%s; at %s" % [said, friend.position - origin])
	ok(friend.hp == his and not friend.skill_used_this_turn and enfina.skill_used_this_turn and not combat.is_held(friend),
		"  unhurt, set down ready to act, for her main action")
	ok(was_asked.is_empty(), "  and nothing asked of them, no quick time", str(was_asked))


func how_it_is_aimed():
	log_line("======== how it is aimed ========")
	var friend := who("cyrus")
	var enfina := beside_her(friend)
	var foe: Dictionary = foes()[0]
	put(foe, spot(5, 4))
	for key in ["grab", "hurl"]:
		controller.set_selected_skill(key, key == "grab")
		controller.begin_target_selection()
		var name: String = SkillDatabase.skills[key].name
		var pad: Array = controller._work_out_pad_tiles()
		ok(pad.has(friend.position) and pad.has(foe.position), "a pad goes to him with %s, as to an enemy" % name, str(pad.map(func(tile): return tile - origin)))
		ok(controller.aim_refusal(friend) == "", "his face takes it", controller.aim_refusal(friend))
		controller.preview_aim_at_combatant(friend)
		var middle: Vector2 = controller.tile_map.map_to_local(friend.position)
		ok(controller._ally_target_position == middle and controller._attack_target_position == null and controller._blocked_target_position == null,
			"marked as a friend is, not as an enemy")
		controller.preview_aim_at_combatant(foe)
		ok(controller._attack_target_position == controller.tile_map.map_to_local(foe.position) and controller._ally_target_position == null, "and an enemy as an enemy is")
		controller.cancel_skill_selection(true)
	log_line("-- what the prompt says of Grab")
	controller.set_selected_skill("grab", true)
	controller.begin_target_selection()
	controller.preview_aim_at_combatant(friend)
	var said := prompt_reads()
	ok(said.contains(friend.name) and said.contains("+ Grappled"), "at him: held", said)
	ok(not said.contains("vs your") and not said.contains("shrugged"), "with no word of a contest")
	controller.preview_aim_at_combatant(foe)
	said = prompt_reads()
	ok(said.contains(foe.name) and said.contains("vs your"), "at an enemy, the contest as ever", said)
	controller.cancel_skill_selection(true)
	ok(combat.wins_contest(enfina, friend, SkillDatabase.skills.grab), "and no contest is lost to him")


func from_their_faces():
	log_line("======== from their faces ========")
	var friend := who("prometheus")
	var enfina := beside_her(friend)
	controller.set_selected_skill("grab", true)
	controller.begin_target_selection()
	var went: bool = controller.aim_at_combatant(friend)
	await board_waits()
	ok(went and combat.holder_of(friend).get("id", -1) == enfina.id, "Grab, clicked at his face, takes hold of him")
	controller.set_selected_skill("hurl")
	controller.begin_target_selection()
	went = controller.aim_at_combatant(friend)
	ok(went and controller.waiting_for_destination(), "Hurl, clicked at his face, asks where to")
	ok(controller._range_preview_positions.has(spot(3, 2)), "with the tiles he could be thrown to marked")
	went = controller.aim_click(spot(3, 2))
	await board_waits()
	ok(went and friend.position == spot(3, 2), "and there he goes", str(friend.position - origin))


## Held by one of the other side, and by herself; and as far as he goes.
func caught_and_thrown():
	log_line("======== out of an enemy's grip, and how far ========")
	var friend := who("alithia")
	var enfina := beside_her(friend)
	var foe: Dictionary = foes()[0]
	put(foe, spot(7, 3))
	combat.apply_effect(foe, friend, SkillDatabase.skills.grab.effects[0], SkillDatabase.skills.grab, false)
	ok(combat.holder_of(friend).get("id", -1) == foe.id, "an enemy has hold of her")
	controller.set_selected_skill("hurl")
	controller.begin_target_selection()
	controller.aim_click(friend.position)
	ok(controller.refusal_at(spot(9, 3), {}) == "Too far to throw them", "no further than three tiles", controller.refusal_at(spot(9, 3), {}))
	ok(controller._range_preview_positions.all(func(tile): return combat.get_position_distance(tile, enfina.position) <= Combat.FRIEND_THROWN_TILES),
		"every tile marked is within them")
	controller.cancel_skill_selection(true)
	var said: String = await click_with("hurl", friend.position, false, spot(5, 6) if combat.can_land_on(friend, spot(5, 6)) else spot(4, 5))
	ok(said == "" and not combat.is_held(friend) and friend.hp == 900, "thrown, she is out of its grip, unhurt", said)


func what_still_refuses():
	log_line("======== what still refuses ========")
	var hurl: SkillDefinition = SkillDatabase.skills.hurl
	var friend := who("cyrus")
	var enfina := beside_her(friend)
	var foe: Dictionary = foes()[0]
	var other := who("prometheus")
	put(foe, spot(5, 4))
	put(other, spot(4, 3))
	controller.set_selected_skill("hurl")
	controller.begin_target_selection()
	ok(controller.refusal_at(enfina.position, enfina) != "", "not herself", controller.refusal_at(enfina.position, enfina))
	friend.size = enfina.size + 2
	ok(controller.refusal_at(friend.position, friend).contains("too big"), "not somebody two sizes bigger", controller.refusal_at(friend.position, friend))
	friend.size = friend.get("base_size", enfina.size)
	friend["riding"] = foe.id
	# Nobody up on somebody is found on a tile, so no click reaches him: asked under it.
	ok(combat._grip_refusal(enfina, hurl, friend).contains("up on somebody else"), "nor one who is up on somebody", combat._grip_refusal(enfina, hurl, friend))
	friend.erase("riding")
	friend["illusion"] = true
	ok(controller.refusal_at(friend.position, friend) != "", "nor an image", controller.refusal_at(friend.position, friend))
	friend["illusion"] = false
	ok(controller.refusal_at(friend.position, friend) == "", "and himself again, he can be", controller.refusal_at(friend.position, friend))
	controller.cancel_skill_selection(true)
	log_line("-- somebody with Hurl and no Throw a Friend")
	turn_for(friend, friend.position)
	friend.skill_list.append("hurl")
	controller.set_selected_skill("hurl")
	controller.begin_target_selection()
	ok(controller.refusal_at(enfina.position, enfina) == "Hurl is only for enemies", "is told as ever who it is for", controller.refusal_at(enfina.position, enfina))
	ok(not combat.meant_for_a_friend(friend, enfina, hurl) and combat.targets_if_aimed(friend, hurl, enfina.position).is_empty(), "and it would catch nobody of theirs")
	controller.cancel_skill_selection(true)
	friend.skill_list.erase("hurl")


func the_other_side_still_fights_it():
	log_line("======== the other side ========")
	var enfina := beside_her(who("cyrus"))
	var foe: Dictionary = foes()[0]
	put(foe, spot(5, 4))
	foe.stats["physical"] = 400
	var said: String = await click_with("grab", foe.position, true)
	ok(said == "" and not combat.is_held(foe), "an enemy stronger than her twists out of Grab", said)
	turn_for(enfina, spot(5, 3))
	foe.stats["physical"] = 1
	said = await click_with("grab", foe.position, true)
	ok(said == "" and combat.is_held(foe), "and a weaker one does not", said)
