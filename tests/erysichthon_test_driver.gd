extends Node
## Erysichthon, started over by the designer on 2026-11-27 (docs/erysichthon.md), on his new stage
## (data/encounters/boss_erysichthon.tres): his numbers and immunities (Boss Immunities), Vitality Devour, Chomp, Gate Devour
## and its three reactions a round, the belly growing with what he devours and giving it all back when torn open (with its
## prize), Feast at half health and every turn at a quarter, the Rotten Meal, Demeter's sacred trees and the Gnawers out of them,
## a turn of his blows (Combat "Devouring", "A turn of several blows") and his last lunge (Combat "A last lunge"); and how he
## looks until he is drawn (MoveFeel).

var LOG_PATH := HarnessLog.path_for("erysichthon")
var _log: FileAccess
var _fail = 0
var combat = null
var said: Array = []


func log_line(t): _log.store_line(t); _log.flush()

func ok(condition: bool, label: String, detail: String = ""):
	if condition:
		log_line("  PASS  %s %s" % [label, detail])
	else:
		_fail += 1
		log_line("  FAIL  %s %s" % [label, detail])


func _ready():
	_log = FileAccess.open(LOG_PATH, FileAccess.WRITE)
	get_tree().create_timer(300.0, true, false, true).timeout.connect(func():
		log_line("DID NOT FINISH"); get_tree().quit(2))
	await get_tree().process_frame
	await run_test()
	log_line("FAILURES: %d" % _fail)
	get_tree().quit(0 if _fail == 0 else 1)


func settle(frames: int = 3):
	for i in frames:
		await get_tree().process_frame


func who(key: String) -> Dictionary:
	for comb in combat.combatants:
		if comb.get("combatant_key", "") == key and comb.alive:
			return comb
	return {}


func all_of(key: String) -> Array:
	return combat.combatants.filter(func(comb): return comb.get("combatant_key", "") == key and comb.alive)


func put(comb: Dictionary, tile: Vector2i):
	var from: Vector2i = comb.position
	comb.position = tile
	combat.controller.reposition_combatant(from, tile)
	var sprite = comb.get("sprite")
	if sprite != null and is_instance_valid(sprite):
		sprite.position = combat.sprite_point(comb)


## A free tile `gap` tiles out from `boss` (1: right beside it) that `comb` has room on.
func near(boss: Dictionary, comb: Dictionary, gap: int = 1) -> Vector2i:
	var rect: Rect2i = combat.rect_of(boss)
	for y in range(rect.position.y - gap, rect.end.y + gap):
		for x in range(rect.position.x - gap, rect.end.x + gap):
			var tile := Vector2i(x, y)
			if combat.rect_gap(rect, Rect2i(tile, Vector2i.ONE)) != gap:
				continue
			if combat.room_for(comb, tile) and combat.get_combatant_at(tile).is_empty():
				return tile
	return Vector2i(-99999, -99999)


## As near, but two to four tiles out and where `boss` sees it.
func seen_near(boss: Dictionary, comb: Dictionary) -> Vector2i:
	var rect: Rect2i = combat.rect_of(boss)
	for gap in [3, 2, 4]:
		for y in range(rect.position.y - gap, rect.end.y + gap):
			for x in range(rect.position.x - gap, rect.end.x + gap):
				var tile := Vector2i(x, y)
				if combat.rect_gap(rect, Rect2i(tile, Vector2i.ONE)) == gap and combat.room_for(comb, tile) \
						and combat.get_combatant_at(tile).is_empty() and combat.sees_tile(boss, tile):
					return tile
	return comb.position


func heard(words: String) -> bool:
	return said.any(func(line): return words in line)


func open_fresh() -> Node:
	Campaign.reset()
	Campaign.current_encounter = load("res://data/encounters/boss_erysichthon.tres")
	var game = load("res://scenes/game.tscn").instantiate()
	get_tree().root.add_child(game)
	await settle(8)
	combat = game.get_node("VisualCombat")
	if combat.deployment_active:
		combat.finish_deployment()
		await settle(1)
	combat.reaction_prompt = null
	said.clear()
	combat.update_information.connect(func(line): said.append(line))
	return game


func run_test():
	await the_stage()
	await draining()
	await claw_reacts()
	await gate_devour()
	await the_belly()
	await feast()
	await swallowing()
	await bodies_inside()
	await sheet_changes()
	await starving()
	await staggered()
	await torn_to_stagger()
	await hidden_phases()
	await the_trees()
	await the_grove()
	await his_turn()
	await past_his_own()
	await readings()
	await feast_fells()
	await not_the_wall()
	await last_lunge()
	await torn_as_he_falls()
	await danger_of_his_second_set()
	await heal_said()
	await his_looks()
	await his_picture_slots()


## A heal says what it mends, not the whole heal as worked out (2026-12-18: the log once said "healed Cyrus for 1099" as his health,
## drained down by Erysichthon, rose from 7 to 14). A fight of its own, so nothing the heal does besides reaches the other checks.
func heal_said():
	log_line("======== a heal says what it mends ========")
	var game = await open_fresh()
	var cyrus := who("cyrus")
	var alithia := who("alithia")
	if cyrus.is_empty() or alithia.is_empty():
		ok(false, "Cyrus and Alithia in the fight")
		game.queue_free()
		await settle()
		return
	var skill: SkillDefinition = SkillDatabase.skills["heal"]
	var effect: EffectDefinition = null
	for one in skill.all_effects():
		if one != null and one.type == EffectDefinition.EffectType.HEAL:
			effect = one
	var most: int = combat.get_effective_stat(cyrus, "max_hp")
	cyrus.hp = most - 3
	var would: int = combat.heal_amount(alithia, skill, effect)
	ok(would > 3, "Alithia's Heal would mend more than the 3 Cyrus is short of", "%d" % would)
	said.clear()
	combat.do_heal(alithia, cyrus, effect, skill)
	await settle()
	ok(cyrus.hp == most, "  it fills him up", "%d / %d" % [cyrus.hp, most])
	ok(heard("healed [color=lightgreen]%s[/color] for [color=lightgreen]3[/color]." % cyrus.name),
		"  and the log says the 3 it mended, not the %d it would have" % would, "%s" % [said])
	said.clear()
	combat.do_heal(alithia, cyrus, effect, skill, true)
	await settle()
	ok(cyrus.hp == most and heard("healing [color=lightgreen]0[/color]."), "  at his most already, it mends nothing and says so", "%s" % [said])
	game.queue_free()
	await settle()


## His picture slots (MoveFeel "His pictures, when they come"; the designer, 2026-12-06: "yes make the picture slots"): a picture
## in a slot is drawn in place of the code's drawing, a strip of square frames played through; with none, the code draws its own.
func his_picture_slots():
	log_line("======== his picture slots ========")
	var slots := [MoveFeel.RAKE_PICTURE, MoveFeel.JAWS_PICTURE, MoveFeel.TONGUE_PICTURE, MoveFeel.FEAST_SHADOW_PICTURE,
		MoveFeel.THREAD_PICTURE, MoveFeel.MOTE_PICTURE, MoveFeel.SHARD_PICTURE, MoveFeel.EYE_PICTURE, MoveFeel.BELLY_BURST_PICTURE]
	var everywhere := true
	for path in slots:
		everywhere = everywhere and path.begins_with("res://art/fx/erysichthon/")
		MoveFeel.pictures.erase(path)
		everywhere = everywhere and (MoveFeel.picture(path) != null) == ResourceLoader.exists(path)
	ok(everywhere, "nine slots in art/fx/erysichthon/, each read only when there is a picture there")
	var strip := ImageTexture.create_from_image(Image.create(64, 16, false, Image.FORMAT_RGBA8))
	var still := ImageTexture.create_from_image(Image.create(40, 16, false, Image.FORMAT_RGBA8))
	ok(MoveFeel.frame_of(strip, 0.0) == Rect2(0, 0, 16, 16) and MoveFeel.frame_of(strip, 0.6) == Rect2(32, 0, 16, 16)
		and MoveFeel.frame_of(strip, 1.0) == Rect2(48, 0, 16, 16), "a strip of four square frames plays through")
	ok(MoveFeel.frame_of(still, 0.5) == Rect2(0, 0, 40, 16), "anything else is a still, shown whole")
	for path in slots:
		var laid: bool = path in [MoveFeel.TONGUE_PICTURE, MoveFeel.FEAST_SHADOW_PICTURE, MoveFeel.THREAD_PICTURE]
		MoveFeel.pictures[path] = still if laid else strip
	MoveFeel.pictured.clear()
	MoveFeel.plays_headless = true
	Projectile.plays_headless = true
	var game = await open_fresh()
	var boss := who("glutton")
	var cyrus := who("cyrus")
	put(cyrus, near(boss, cyrus, 3))
	var at := MoveFeel.middle_of(combat, cyrus)
	var into := MoveFeel.middle_of(combat, boss) - at
	MoveFeel.spawn(combat, &"rake", at, {"text": "mirrored"})
	MoveFeel.spawn(combat, &"jaws", at)
	MoveFeel.spawn(combat, &"thread", at, {"points": [into], "colour": MoveFeel.DEVOURED_RED})
	MoveFeel.spawn(combat, &"essence", at, {"points": [into], "colour": Color("ffd166")})
	MoveFeel.spawn(combat, &"devoured", at, {"points": [into], "colour": Stats.gate_colour(2)})
	MoveFeel.spawn(combat, &"feast", at - into, {"points": [into], "colour": MoveFeel.DEVOURED_RED, "seconds": 3.0})
	MoveFeel.spawn(combat, &"belly_burst", at, {"colour": MoveFeel.BELLY_GREEN})
	boss.sprite.set_eyes_glow(1)
	await Projectile.fly(combat, boss, SkillDatabase.skills["gate_devour"], cyrus.position)
	await real_wait(0.5)
	var unseen := []
	for path in slots:
		if int(MoveFeel.pictured.get(path, 0)) == 0:
			unseen.append(path.get_file())
	ok(unseen.is_empty(), "each drawn in place of the code's: the claw, the jaws, the tongue, the shadow, the thread, the mote, the shard, the eyes, the burst",
		"never drawn: %s" % [unseen])
	# Empty again: the code draws its own, and no picture is drawn.
	for path in slots:
		MoveFeel.pictures[path] = null
	MoveFeel.pictured.clear()
	MoveFeel.spawn(combat, &"rake", at)
	MoveFeel.spawn(combat, &"thread", at, {"points": [into], "colour": MoveFeel.DEVOURED_RED})
	await real_wait(0.3)
	ok(MoveFeel.pictured.is_empty(), "an empty slot draws nothing of its own", "%s" % [MoveFeel.pictured])
	for path in slots:
		MoveFeel.pictures.erase(path)
	MoveFeel.plays_headless = false
	Projectile.plays_headless = false
	game.queue_free()
	await settle()
	log_line("")


## The designer, 2026-12-04: "even when it could hit a player character, Erysichton would still try hit the wall from stone wall".
## A thing on the map is nothing to aim at for itself (Combat.ai_worth_table): with Cyrus in reach and a Wall of Stone of the
## party's right beside him, he goes for Cyrus.
func not_the_wall():
	log_line("======== not the Wall of Stone ========")
	var game = await open_fresh()
	var boss := who("glutton")
	var cyrus := who("cyrus")
	for comb in combat.combatants:
		comb.reaction_used = true
		if comb.side == 0:
			comb.max_hp = maxi(comb.max_hp, 400)
			comb.hp = comb.max_hp
	put(cyrus, near(boss, cyrus, 2))
	var wall: Dictionary = combat.create_combatant(load("res://data/objects/wall_of_stone.tres"), "wall_of_stone")
	combat.add_combatant(wall, 0, near(boss, cyrus, 1))
	await settle()
	ok(wall.get("alive", false) and Combat.is_wall(wall), "a Wall of Stone of the party's beside him", "%s" % wall.get("position"))
	var table: Dictionary = combat.ai_worth_table(boss, SkillDatabase.skills.get("claw") if SkillDatabase.skills.has("claw") else SkillDatabase.skills.chomp)
	ok(not table.has(wall.get("id", -1)), "  worth nothing to aim at for itself")
	combat.current_combatant = combat.combatants.find(boss)
	combat.controller.set_controlled_combatant(boss)
	boss.skill_used_this_turn = false
	boss.secondary_used_this_turn = false
	combat.controller.movement = 0
	var cyrus_hp: int = cyrus.hp
	var wall_hp: int = wall.hp
	await combat.ai_attack_sets(boss)
	await settle(4)
	ok(cyrus.hp < cyrus_hp, "he goes for Cyrus, not the wall (which a blow of his that spreads may still catch)",
		"Cyrus %d -> %d, the wall %d -> %d" % [cyrus_hp, cyrus.hp, wall_hp, wall.hp])
	game.queue_free()
	await settle()
	log_line("")


func swallowing():
	log_line("======== swallowed whole ========")
	var game = await open_fresh()
	var boss := who("glutton")
	var cyrus := who("cyrus")
	var alithia := who("alithia")
	var enfina := who("enfina")
	for comb in combat.combatants:
		comb.reaction_used = true
	put(cyrus, near(boss, cyrus, 2))
	var most: int = combat.get_effective_stat(cyrus, "max_hp")
	cyrus.hp = maxi(int(most * 0.2), 1)
	var left: int = cyrus.hp
	await combat.use_skill("chomp", boss, cyrus.position, false)
	await settle()
	ok(combat.is_inside(cyrus) and cyrus.alive and cyrus.hp == left, "a Chomp on Cyrus under a quarter of his health: swallowed, not bitten",
		"%d / %d" % [cyrus.hp, most])
	ok(combat.belly_open(boss) and int(boss.belly.most) == left, "into the belly, which grows by what he has left", "%d" % int(boss.belly.most))
	# Feast swallows the badly hurt too, and lands on nobody already inside.
	var most_hp: int = combat.get_effective_stat(boss, "max_hp")
	boss.hp = roundi(most_hp * 0.55)
	combat.lose_hp(boss, roundi(most_hp * 0.06))
	# Under a quarter, and with more left than the blow would take: what it would finish, it finishes (feast_fells).
	alithia.max_hp = maxi(alithia.max_hp, 400)
	alithia.hp = maxi(int(combat.get_effective_stat(alithia, "max_hp") * 0.2), 1)
	enfina.max_hp = maxi(enfina.max_hp, 400)
	enfina.hp = enfina.max_hp
	var enfina_was: int = enfina.hp
	var cyrus_was: int = cyrus.hp
	combat.current_combatant = combat.combatants.find(boss)
	combat.controller.set_controlled_combatant(boss)
	boss.skill_used_this_turn = false
	boss.secondary_used_this_turn = false
	await combat.use_skill("feast", boss, boss.position, false)
	await settle(3)
	ok(combat.is_inside(alithia) and enfina.hp < enfina_was and cyrus.hp == cyrus_was,
		"a Feast: Alithia, badly hurt, swallowed; Enfina hit; Cyrus, inside, untouched")
	# Torn open, it lets them out alive.
	combat._aimed_tile = boss.position + Vector2i(0, 2)
	combat._hit_part(boss, boss.parts_hp[boss.belly.index], enfina)
	combat._aimed_tile = null
	ok(not combat.is_inside(cyrus) and not combat.is_inside(alithia) and cyrus.alive and alithia.alive and heard("falls out of the torn belly"),
		"the belly torn open: out they fall, alive")
	# Left inside, they are digested in two of his turns.
	cyrus.hp = maxi(int(combat.get_effective_stat(cyrus, "max_hp") * 0.2), 1)
	put(cyrus, near(boss, cyrus, 2))
	boss.skill_used_this_turn = false
	await combat.use_skill("chomp", boss, cyrus.position, false)
	await settle()
	ok(combat.is_inside(cyrus) and cyrus.digest_left == 2, "swallowed again: two of his turns to get out", "%s" % cyrus.get("digest_left", 0))
	combat._digest(boss)
	ok(cyrus.alive and combat.is_inside(cyrus), "one of his turns: still inside")
	combat._digest(boss)
	ok(not cyrus.alive and combat.is_inside(cyrus), "two: digested, and what is left stays inside")
	game.queue_free()
	await settle()
	log_line("")


## The designer, 2026-12-05: "When someone gets swallowed and dies, they disappear from the fight. I'd like it if when the belly
## tore, their body still fell on the field, so that the player can still resuciate them" (Combat.bodies_inside,
## _let_out_the_bodies).
func bodies_inside():
	log_line("======== a body inside, let out ========")
	var game = await open_fresh()
	var boss := who("glutton")
	var cyrus := who("cyrus")
	var alithia := who("alithia")
	var enfina := who("enfina")
	var chomp: SkillDefinition = SkillDatabase.skills["chomp"]
	# Cyrus worn down in there, Alithia digested.
	cyrus.hp = 5
	combat.swallow_whole(boss, cyrus, chomp.effects[0], chomp)
	combat.lose_hp(cyrus, 999, 0)
	combat.combatant_die(cyrus)
	ok(not cyrus.alive and combat.is_inside(cyrus), "killed inside him: the body stays in there")
	ok(combat.fallen_at(cyrus.position, Combat.Group.PLAYERS).is_empty() and combat.fallen_at(boss.position, Combat.Group.PLAYERS).is_empty(),
		"  out of reach: no body to aim at, on his tile or anywhere")
	alithia.hp = 5
	combat.swallow_whole(boss, alithia, chomp.effects[0], chomp)
	combat._digest(boss)
	combat._digest(boss)
	ok(not alithia.alive and combat.is_inside(alithia) and heard("stays inside"), "digested: the same")
	ok(combat.bodies_inside(boss).size() == 2, "two bodies inside him", "%d" % combat.bodies_inside(boss).size())
	# The belly torn open: out they fall, on the party's side of him, a tile each, where they can be seen.
	combat._break_part(boss, int(boss.belly.index), enfina)
	await settle()
	var rect: Rect2i = combat.rect_of(boss)
	for body in [cyrus, alithia]:
		var sprite = body.get("sprite")
		ok(not combat.is_inside(body) and not rect.has_point(body.position) and not combat.fallen_at(body.position, Combat.Group.PLAYERS).is_empty()
			and sprite != null and is_instance_valid(sprite) and sprite.visible,
			"the belly torn: %s's body falls out, beside him, seen and in reach" % body.name, "%s" % [body.position])
	ok(cyrus.position != alithia.position and heard("falls out of"), "  on a tile each", "%s %s" % [cyrus.position, alithia.position])
	var resuscitate: SkillDefinition = SkillDatabase.skills["resuscitate"]
	var reviving: EffectDefinition = null
	for effect in resuscitate.effects:
		if effect.type == EffectDefinition.EffectType.REVIVE:
			reviving = effect
	combat.revive(enfina, cyrus, reviving, resuscitate)
	ok(cyrus.alive and cyrus.hp > 0, "and Resuscitate stands him back up")
	# Heaved up as he reels: the body comes with it.
	cyrus.hp = 5
	combat.swallow_whole(boss, cyrus, chomp.effects[0], chomp)
	combat.lose_hp(cyrus, 999, 0)
	combat.combatant_die(cyrus)
	combat.current_combatant = combat.combatants.find(enfina)
	combat.add_stagger(boss, 500.0, "a test")
	ok(not combat.is_inside(cyrus) and not combat.fallen_at(cyrus.position, Combat.Group.PLAYERS).is_empty(), "staggered, he heaves the body up too")
	combat.revive(enfina, cyrus, reviving, resuscitate)
	# And when he falls, everything in him comes out.
	cyrus.hp = 5
	combat.swallow_whole(boss, cyrus, chomp.effects[0], chomp)
	combat.lose_hp(cyrus, 999, 0)
	combat.combatant_die(cyrus)
	boss.hp = 0
	combat.combatant_die(boss)
	await settle()
	ok(not combat.is_inside(cyrus) and not combat.fallen_at(cyrus.position, Combat.Group.PLAYERS).is_empty(), "felled, he lets the body out")
	game.queue_free()
	await settle()
	log_line("")


## The designer's hints 3, 5 and 6 of 2026-12-05 ("As the phases progress, new stuff are added to its sheet which needs to be
## discovered again"): a companion says so as a phase begins, the sheet shows what came since as "???" and what a study read anew
## as New, with a shorter reveal, and the journal's codex has a dot and marks what is new on his page.
func sheet_changes():
	log_line("======== his sheet, out of date ========")
	var game = await open_fresh()
	var boss := who("glutton")
	var enfina := who("enfina")
	var sheet = game.get_node("CharacterSheet")
	SpeechBubbles.plays_headless = true
	SpeechBubbles.always = true
	SpeechBubbles.said.clear()
	combat.study(enfina, boss, true)
	ok(boss.get("readings", 0) == 1 and boss.read_as.phase == 0 and combat.unread_of(boss).is_empty() and combat.newly_read_of(boss).is_empty(),
		"studied: what there was is read, nothing new on a first reading")
	# Past half: Famished, with Feast.
	var most: int = combat.get_effective_stat(boss, "max_hp")
	boss.hp = roundi(most * 0.55)
	combat.lose_hp(boss, roundi(most * 0.06))
	ok(int(boss.phase) == 1, "past half his health: his second phase", "%d" % int(boss.phase))
	var unread: Dictionary = combat.unread_of(boss)
	ok(unread.get("skills", []).has("feast") and unread.get("phase", false), "Feast and the phase are unread", "%s" % [unread])
	var spoken: Array = SpeechBubbles.said.filter(func(entry): return entry.event == &"sheet_changed")
	ok(spoken.size() == 1 and (spoken[0].who == "prometheus" and spoken[0].line == "I need to study this further..." \
		or spoken[0].who == "enfina" and spoken[0].line == "Be careful, I don't recognise this new stance!"),
		"Prometheus or Enfina says so (hint 3)", "%s" % [spoken])
	# The sheet: "???" for Feast, on its own shelf, and for the phase.
	sheet.open_on(boss.name)
	await settle(1)
	sheet._page = 1
	sheet._show_entry()
	ok(sheet._stat_rows.get_node_or_null("Unread_feast") != null and sheet._stat_rows.get_node_or_null("Move_feast") == null,
		"his sheet's Moves: Feast as \"???\", nothing of what it is (hint 5)")
	sheet._page = 0
	sheet._show_entry()
	ok(not sheet._stat_rows.find_children("Unread", "", true, false).is_empty(), "  and his phase as \"???\" on the Sheet")
	ok(not sheet._pools_of(sheet._entries[sheet._index]).any(func(pool): return pool.name == "Feast"), "  nor Feast's uses among his castings")
	sheet.close()
	await settle(1)
	# Studied again: Feast and Famished read, marked New, and the short reveal plays once.
	combat.study(enfina, boss, true)
	var newly: Dictionary = combat.newly_read_of(boss)
	ok(boss.readings == 2 and combat.unread_of(boss).is_empty() and newly.get("skills", []).has("feast") and newly.get("phase", false),
		"studied again: all read, Feast and the phase new", "%s" % [newly])
	CharacterSheet.reveals_headless = true
	sheet.open_on(boss.name)
	await settle(3)
	var words = sheet._root.find_child("RevealWords", true, false)
	ok(sheet.is_revealing() and words != null and "Studied again" in words.text and "Feast" in words.text and "Famished" in words.text,
		"the sheet plays the short reveal, naming what is new", words.text if words != null else "")
	sheet._finish_reveal()
	sheet._page = 1
	sheet._show_entry()
	var row = sheet._stat_rows.get_node_or_null("Move_feast")
	ok(row != null and row.has_meta("new") and sheet._stat_rows.get_node_or_null("Unread_feast") == null, "  Feast read, and marked New")
	ok(not sheet.is_revealing(), "  the reveal only the once")
	sheet._page = 0
	sheet.close()
	await settle(1)
	CharacterSheet.reveals_headless = false
	combat.study(enfina, boss, true)
	ok(boss.readings == 2 and combat.newly_read_of(boss).get("skills", []).has("feast"), "studied with nothing new: the New marks stay")
	# The codex (hint 6): a dot on its button, his name marked, and what is new on his page.
	ok(Campaign.codex_pages("glutton") == 2 and Campaign.codex_phases_seen("glutton") == 1 and Campaign.codex_unread("glutton"),
		"his codex: two pages written, unread")
	Journal.open()
	await settle(2)
	ok(Journal.codex_dot_showing(), "a dot on the journal's Enemy Codex button")
	Journal.toggle_codex()
	await settle(1)
	var listed = Journal._list.get_node_or_null("glutton")
	ok(listed != null and listed.get_meta("unread", false) and listed.text.begins_with(Journal.UNREAD_MARK), "  and on his name", listed.text if listed != null else "")
	Journal.show_codex("glutton")
	await settle(1)
	ok("New" in Journal.codex_new_text() and Journal._page_button.text.ends_with(Journal.UNREAD_MARK), "  his first page new, and his second marked on its button",
		Journal._page_button.text)
	Journal.turn_page()
	await settle(1)
	ok("New" in Journal.codex_new_text() and not Campaign.codex_unread("glutton"), "  his second too, and now both are read")
	Journal.close()
	await settle(1)
	Journal.open()
	await settle(2)
	ok(not Journal.codex_dot_showing(), "  the dot gone")
	Journal.close()
	await settle(1)
	# His third phase, studied: the codex marks only what is new on his second page.
	boss.hp = roundi(most * 0.3)
	combat.lose_hp(boss, roundi(most * 0.06))
	ok(int(boss.phase) == 2 and SpeechBubbles.said.filter(func(entry): return entry.event == &"sheet_changed").size() == 2, "Insatiable, said again")
	combat.study(enfina, boss, true)
	Journal.open()
	await settle(2)
	Journal.toggle_codex()
	Journal.show_codex("glutton")
	Journal.turn_page()
	await settle(1)
	ok("Insatiable" in Journal.codex_new_text() and not "Famished" in Journal.codex_new_text(), "  his second page marks Insatiable alone",
		Journal.codex_new_text().replace("\n", " | "))
	Journal.close()
	await settle(1)
	# Never studied, and nothing in the codex: nobody says a word.
	Campaign.reset()
	game.queue_free()
	await settle()
	game = await open_fresh()
	boss = who("glutton")
	SpeechBubbles.said.clear()
	most = combat.get_effective_stat(boss, "max_hp")
	boss.hp = roundi(most * 0.55)
	combat.lose_hp(boss, roundi(most * 0.06))
	ok(int(boss.phase) == 1 and SpeechBubbles.said.filter(func(entry): return entry.event == &"sheet_changed").is_empty(),
		"never studied and no page of him: no word of it")
	SpeechBubbles.plays_headless = false
	SpeechBubbles.always = false
	game.queue_free()
	await settle()
	log_line("")


func starving():
	log_line("======== Starving ========")
	var game = await open_fresh()
	var boss := who("glutton")
	var cyrus := who("cyrus")
	var claw: SkillDefinition = SkillDatabase.skills["claw"]
	var fed_damage: int = combat.skill_damage(boss, cyrus, claw)
	combat._starving_turn_begins(boss)
	ok(is_zero_approx(combat.starving_bonus(boss)), "his first turn: no round behind it yet")
	combat._starving_turn_begins(boss)
	# The designer, 2026-12-05: "he gains 30% instead of 10% and his max is 100% instead of 30%".
	ok(is_equal_approx(combat.starving_bonus(boss), 0.3) and heard("is starving"), "a round devouring nothing: +30% Output Efficiency")
	combat._starving_turn_begins(boss)
	ok(is_equal_approx(combat.starving_bonus(boss), 0.6), "two rounds: +60%", "%s" % combat.starving_bonus(boss))
	combat._starving_turn_begins(boss)
	combat._starving_turn_begins(boss)
	combat._starving_turn_begins(boss)
	ok(is_equal_approx(combat.starving_bonus(boss), 1.0), "up to +100%, no more", "%s" % combat.starving_bonus(boss))
	var hungry_damage: int = combat.skill_damage(boss, cyrus, claw)
	ok(absi(hungry_damage - roundi(fed_damage * 2.0)) <= 1, "his Claw lands that much harder", "%d -> %d" % [fed_damage, hungry_damage])
	combat.drain_health(boss, cyrus, 10, 0.25)
	ok(is_zero_approx(combat.starving_bonus(boss)) and heard("its starving is over"), "the next thing he devours ends it")
	combat._starving_turn_begins(boss)
	ok(is_zero_approx(combat.starving_bonus(boss)), "and a round in which he devoured something starves him no more")
	game.queue_free()
	await settle()
	log_line("")


func staggered():
	log_line("======== staggered, his turn kept ========")
	var game = await open_fresh()
	var boss := who("glutton")
	var cyrus := who("cyrus")
	var alithia := who("alithia")
	combat.current_combatant = combat.combatants.find(cyrus)
	combat.add_stagger(boss, 200.0, "a test")
	ok(combat.is_staggered(boss) and boss.get("reeling_until", -1) == cyrus.id, "staggered in Cyrus's turn: Reeling until his next one")
	ok(not combat.has_restriction(boss, "skips_turn"), "his own turn not lost")
	ok(is_equal_approx(combat.damage_taken_multiplier(boss), 1.5), "hit harder meanwhile: +50%", "%s" % combat.damage_taken_multiplier(boss))
	combat.add_stagger(boss, 40.0, "a test")
	ok(is_zero_approx(boss.stagger), "his bar does not fill while he reels", "%s" % boss.stagger)
	combat._reeling_ends_for(alithia)
	ok(combat.is_staggered(boss), "Alithia's turn: still reeling")
	combat._reeling_ends_for(boss)
	ok(combat.is_staggered(boss), "his own: still reeling")
	combat._reeling_ends_for(cyrus)
	ok(not combat.is_staggered(boss) and heard("steadies itself"), "Cyrus's next turn: he steadies")
	combat.add_stagger(boss, 40.0, "a test")
	ok(is_equal_approx(boss.stagger, 40.0), "and his bar fills again", "%s" % boss.stagger)
	# Staggered in his own turn, he reels until his next.
	combat.current_combatant = combat.combatants.find(boss)
	combat.add_stagger(boss, 500.0, "a test")
	ok(boss.get("reeling_until", -1) == boss.id, "staggered in his own turn: until his next")
	combat._reeling_ends_for(boss)
	ok(not combat.is_staggered(boss), "which ends it")
	game.queue_free()
	await settle()
	log_line("")


## The designer, 2026-12-10 (docs/erysichthon.md "Staggered"): only his belly torn open fills his bar, by 0.75 of the most health it
## had, and Reeling he cannot react, his reactions kept for after.
func torn_to_stagger():
	log_line("======== staggered by his belly alone ========")
	var game = await open_fresh()
	var boss := who("glutton")
	var cyrus := who("cyrus")
	var alithia := who("alithia")
	var enfina := who("enfina")
	var bar: StaggerDefinition = boss.stagger_def
	ok(is_zero_approx(bar.per_damage) and is_zero_approx(bar.per_hit) and is_zero_approx(bar.per_blocked_condition) and bar.from_skills.is_empty()
		and is_equal_approx(bar.per_belly, 0.75) and is_equal_approx(bar.max_value, 150.0) and bar.stops_reactions, "0.75 a point of belly, and nothing else",
		bar.describe().replace("\n", " | "))
	for comb in combat.combatants:
		comb.reaction_used = comb != boss
	combat.lose_hp(boss, 50, Damage.Type.PHYSICAL, cyrus)
	combat.shrug_off(boss, "stunned", true)
	combat._stagger_from_hit(boss, SkillDatabase.skills["claw"])
	ok(is_zero_approx(boss.stagger), "damage, hits and what he shrugs off fill none of it", "%s" % boss.stagger)
	# The designer's table.
	combat.current_combatant = combat.combatants.find(cyrus)
	for row in [[20, 15.0], [40, 30.0], [100, 75.0], [140, 105.0]]:
		boss.stagger = 0.0
		combat._feed_belly(boss, row[0], {"kind": "meal"})
		combat._break_part(boss, int(boss.belly.index), cyrus)
		ok(is_equal_approx(boss.stagger, row[1]) and not combat.is_staggered(boss), "a belly of %d: %d" % [row[0], int(row[1])], "%s" % boss.stagger)
	# A blow that fells him as it tears it.
	boss.stagger = 0.0
	combat._feed_belly(boss, 100, {"kind": "meal"})
	var his_hp: int = boss.hp
	boss.hp = 0
	combat._break_part(boss, int(boss.belly.index), cyrus)
	ok(is_zero_approx(boss.stagger), "the blow that fells him: none", "%s" % boss.stagger)
	boss.hp = his_hp
	# One reaction spent, then a belly of 200 with Alithia in it torn open: full at once, and she falls out once.
	boss["reactions_spent"] = 1
	var chomp: SkillDefinition = SkillDatabase.skills["chomp"]
	alithia.hp = 10
	combat.swallow_whole(boss, alithia, chomp.effects[0], chomp)
	ok(is_equal_approx(combat.belly_fed(boss), 10.0), "Alithia swallowed: the 10 health she had left, as before", "%s" % combat.belly_fed(boss))
	combat._feed_belly(boss, 190, {"kind": "meal"})
	ok(combat._can_react(boss), "he can react, two of his three left")
	said.clear()
	combat._break_part(boss, int(boss.belly.index), cyrus)
	await settle()
	ok(combat.is_staggered(boss) and boss.get("reeling_until", -1) == cyrus.id and is_zero_approx(boss.stagger), "a belly of 200: staggered at once",
		"%s" % boss.stagger)
	ok(not combat.is_inside(alithia) and alithia.alive and said.filter(func(line): return "alive" in line).size() == 1, "  and Alithia out of it, once")
	ok(not combat.has_restriction(boss, "skips_turn") and is_equal_approx(combat.damage_taken_multiplier(boss), 1.5), "  his turn kept, hit +50% harder")
	ok(not combat._can_react(boss) and heard("cannot react"), "  and he cannot react")
	# Neither of his reactions: Claw at somebody walking off, Gate Devour at a spell he would win the contest for.
	var inside := near(boss, cyrus, 2)
	var outside := near(boss, cyrus, 3)
	put(cyrus, inside)
	var had: int = cyrus.hp
	put(cyrus, outside)
	await combat.check_reactive_skills(cyrus, inside, outside)
	ok(cyrus.hp == had and combat.find_triggering_reactions_along_path(cyrus, [inside, outside]).all(func(entry): return entry.reactor != boss),
		"  no Claw at Cyrus walking out of its reach, nor any warning of one")
	var prometheus := who("prometheus")
	var spell := ""
	for key in combat.spell_skills_of(prometheus):
		if Combat.is_spell(SkillDatabase.skills[key]) and not ItemDatabase.is_item(key):
			spell = key
			break
	put(prometheus, seen_near(boss, prometheus))
	combat.drain_stat(boss, prometheus, 10, 1, 0.1)
	ok(spell != "" and not await combat._react_to_casting(prometheus, spell, SkillDatabase.skills[spell]) and combat.devoured_by(prometheus, SkillDatabase.skills[spell]).is_empty(),
		"  no Gate Devour at Prometheus's %s" % spell)
	# The belly grows and can be torn again meanwhile, and fills nothing.
	combat._feed_belly(boss, 100, {"kind": "meal"})
	combat._break_part(boss, int(boss.belly.index), enfina)
	ok(is_zero_approx(boss.stagger) and boss.staggers == 1, "  torn open again as he reels: no more stagger", "%s" % boss.stagger)
	combat._reeling_ends_for(cyrus)
	ok(not combat.is_staggered(boss) and combat._can_react(boss) and int(boss.get("reactions_spent", 0)) == 1 and not boss.reaction_used,
		"Cyrus's next turn: he steadies and can react again, the two he had left still his", "%s spent" % boss.get("reactions_spent", 0))
	put(prometheus, seen_near(boss, prometheus))
	combat.drain_stat(boss, prometheus, 10, 1, 0.1)
	ok(await combat._react_to_casting(prometheus, spell, SkillDatabase.skills[spell]), "  and swallows the next spell", "%s: contest %s, sees %s, distance %d" % [spell, combat.out_devours(boss, prometheus, SkillDatabase.skills["gate_devour"], SkillDatabase.skills[spell]),
		combat.sees_tile(boss, prometheus.position, prometheus), combat.get_distance(boss, prometheus)])
	# Staggered some other way, what he lets out is no torn belly.
	combat._free_the_swallowed(boss, false, "is heaved back up, alive")
	ok(is_zero_approx(boss.stagger), "heaving somebody up fills nothing", "%s" % boss.stagger)
	# Nobody else's bar knows of it: the defaults are what they were.
	var plain := StaggerDefinition.new()
	ok(is_equal_approx(plain.per_damage, 1.0) and is_zero_approx(plain.per_belly) and not plain.stops_reactions, "any other boss's bar as it was")
	game.queue_free()
	await settle()
	log_line("")


func hidden_phases():
	log_line("======== what Study does not show ========")
	var game = await open_fresh()
	var boss := who("glutton")
	var definition: CombatantDefinition = CombatantDatabase.combatants["glutton"]
	var bars = combat.game_ui.get("_boss_bars")
	var row = bars.row_for(boss.id) if bars != null else null
	if row != null:
		ok(row.get_node("HealthBar").marks.is_empty(), "no marks on his health bar where a phase begins")
	var seen_one := CodexPage.second_page(definition, 1)
	ok(seen_one.contains("Famished") and not seen_one.contains("Insatiable"), "studied in his first phase past half: the codex tells of that one only")
	ok(not CodexPage.second_page(definition, 0).contains("Famished"), "studied before any: of none")
	Campaign.note_codex_phases("glutton", 1)
	Campaign.note_codex_phases("glutton", 0)
	ok(Campaign.codex_phases_seen("glutton") == 1, "the furthest he was studied in is kept")
	game.queue_free()
	await settle()
	log_line("")


func the_stage():
	log_line("======== the stage ========")
	var game = await open_fresh()
	var boss := who("glutton")
	var cyrus := who("cyrus")
	ok(not boss.is_empty() and boss.name == "Erysichthon" and combat.is_boss(boss), "Erysichthon is here, a boss")
	ok(boss.get("size", 0) == Sizes.Size.ENORMOUS and boss.span == 4 and boss.level == 18 and cyrus.level == 18,
		"four tiles a side, and the fight at level 18, the end of Chapter I (the designer, 2026-12-06)", "%d" % boss.get("level", 0))
	# The other side takes its place one lower in the order (Combat.add_combatant), so the party goes first on a tie.
	var his: CombatantDefinition = CombatantDatabase.combatants["glutton"]
	ok(his.movement == 8 and his.initiative == 7 and boss.movement == 8 and boss.initiative == 6, "movement 8, initiative 7",
		"%d / %d (%d in the order)" % [his.movement, his.initiative, boss.initiative])
	ok(combat.resistance_of(boss, Damage.Type.FIRE) == 100 and combat.resistance_of(boss, Damage.Type.EARTH) == 100
		and combat.resistance_of(boss, Damage.Type.POISON) == -50, "immune to fire and earth, weak to poison (-50)",
		"%d %d %d" % [combat.resistance_of(boss, Damage.Type.FIRE), combat.resistance_of(boss, Damage.Type.EARTH), combat.resistance_of(boss, Damage.Type.POISON)])
	# Built around Self (the designer, 2026-12-10), and as hard a hitter for it.
	ok(boss.main_stat == Stats.Type.SELF and combat.stat_of(boss, Stats.Type.SELF) == Stats.main_stat_at(18)
		and combat.stat_of(boss, Stats.Type.PHYSICAL) == Stats.secondary_stat_at(18), "his main stat is Self, Physical second",
		"Self %d, Physical %d" % [combat.stat_of(boss, Stats.Type.SELF), combat.stat_of(boss, Stats.Type.PHYSICAL)])
	ok(["claw", "chomp", "feast"].all(func(key): return combat.scaling_stat_of(boss, SkillDatabase.skills[key]) == Stats.Type.SELF),
		"Claw, Chomp and Feast answer to it")
	var names: Array = boss.passives.map(func(passive): return passive.name)
	ok(names.has("Hollow Frame") and names.has("Vitality Devour") and names.has("Boss Immunities") and names.has("Starving"), "his passives",
		"%s" % [names])
	var shrugged := []
	for key in ["prone", "stunned", "hesitating", "confused", "deceived", "compelled", "fear", "blind", "deafened", "off_guard"]:
		if not combat.immune_to_condition(boss, load("res://data/conditions/%s.tres" % key)):
			shrugged.append(key)
	ok(shrugged.is_empty() and combat.immune_to(boss, Immunity.Kind.BREAKING),
		"Boss Immunities: Prone, Stunned, Hesitating, Confused, Deceived, Compelled, Fear, Blind, Deafened, Off Guard; never breaking",
		"not immune to %s" % [shrugged])
	# So never one who runs when broken, with nowhere to run (EncounterDefinition.runs_when_broken, which the fight and the encounter
	# editor warn by): it read only his own immunities, not his passives', and both his stages warned at every start that he could
	# never get away, telling the designer to give him ways out (the Evergrove pass, 2026-12-17). A fight of those who do run still warns.
	var stages: Array = ["res://data/encounters/boss_erysichthon.tres", "res://data/encounters/lab/lab_c_erysichthon.tres"].map(func(path): return load(path))
	var warned: Array = stages.map(func(stage): return stage.runners_with_nowhere_to_run(CombatantDatabase.combatants))
	ok(not EncounterDefinition.runs_when_broken(his) and warned.all(func(names): return names.is_empty()),
		"  so neither of his stages warns that he has nowhere to run", "%s" % [warned])
	# On a copy with no ways out: the editor suite, before this one in a full run, saves one into the harness's copy of the file.
	var sewer: EncounterDefinition = load("res://data/encounters/encounter_01_ambush.tres").duplicate()
	sewer.escape_points = [] as Array[Vector2i]
	var runners: Array[String] = sewer.runners_with_nowhere_to_run(CombatantDatabase.combatants)
	ok(runners.has("Priest") and runners.has("Sorcerer"), "  while one of those who do run still does", "%s" % [runners])
	ok(boss.skill_list.has("claw") and boss.skill_list.has("chomp") and boss.skill_list.has("gate_devour")
		and not boss.skill_list.has("feast") and boss.skill_list.size() == 3, "Claw, Chomp and Gate Devour - Feast not yet", "%s" % [boss.skill_list])
	ok(boss.get("reactions_per_round", 1) == 3 and boss.ai_function == "ai_attack_sets" and boss.attack_sets.size() == 1,
		"three reactions a round; one set of blows a turn")
	# The designer, 2026-12-05: "Make only one claw attack with one set, instead of two".
	var sets: Array = boss.attack_sets + his.boss.phases[0].attack_sets_added
	ok(sets.size() == 2 and sets.all(func(each): return Array(each.skills) == ["claw", "chomp"]), "each set a Claw and a Chomp",
		"%s" % [sets.map(func(each): return each.skills)])
	ok(boss.has("belly") and not combat.belly_open(boss) and combat.part_marks().is_empty()
		and combat.part_index_at(boss, boss.position + Vector2i(0, 2)) == -1, "no belly yet: nothing to aim at")
	var bar: StaggerDefinition = boss.get("stagger_def")
	ok(boss.max_hp == 750 and boss.hp == 750, "750 health at 18 (the designer, 2026-12-10)", "%d" % boss.max_hp)
	ok(bar != null and bar.harder_until == StaggerDefinition.HarderUntil.THE_STAGGERERS_NEXT_TURN and is_equal_approx(bar.max_value, 150.0),
		"a stagger bar of 150 that costs him no turn")
	var trees := all_of("sacred_tree")
	# Two since 2026-12-11, and four more at half his health: the rottenfruit suite has the rest of that.
	ok(trees.size() == 2, "two sacred trees as it begins", "%d" % trees.size())
	# Where the encounter editor lets a spawn stand (tools/encounter_editor.gd, placement_problem): on the map's painted area,
	# on a painted tile, on ground a walker can enter.
	var tile_map: TileMap = combat.controller.tile_map
	var stands := func(tile: Vector2i) -> bool:
		return tile_map.get_used_rect().has_point(tile) and tile_map.get_cell_tile_data(0, tile) != null \
			and not combat.controller.is_tile_blocking(tile, 0)
	for tree in trees:
		var open: bool = stands.call(tree.position)
		var nearby := []
		if not open:
			for dy in range(-3, 4):
				for dx in range(-3, 4):
					var tile: Vector2i = tree.position + Vector2i(dx, dy)
					if stands.call(tile) and combat.get_combatant_at(tile).is_empty():
						nearby.append(tile)
		ok(open, "  a tree where the editor lets it stand", "%s%s" % [tree.position, "" if open else " - open near it: %s" % [nearby]])
	ok(trees.all(func(tree): return combat.resistance_of(tree, Damage.Type.FIRE) < 0), "  and weak to fire")
	ok(trees.all(func(tree): return tree.max_hp == 100 and tree.hp == 100), "  100 health each, at any level (the designer, 2026-12-05)",
		"%s" % [trees.map(func(tree): return tree.max_hp)])
	ok(combat.items_of(cyrus).size() > 0 and combat.items_of(cyrus)[0] == "rotten_meal", "Cyrus has a Rotten Meal ready, first",
		"%s" % [combat.items_of(cyrus)])
	var waiting: Array = combat.arriving().map(func(spawn): return spawn.combatant_key)
	ok(waiting.size() == 6 and waiting.all(func(key): return key == "sacred_tree"), "only trees are waiting to come: the Gnawers come out of them now", "%s" % [waiting])
	# What the party can do to him at the stage's level, for docs/erysichthon.md (the designer, 2026-12-06: "recalculate the damages
	# and numbers for that level"): each one's best blow at will (no gate) and through a gate, after his Defense and resistances and
	# times its chance to land, and how many rounds of one blow each at will his health is.
	var at_will_a_round := 0
	for member in combat.combatants.filter(func(comb): return comb.alive and comb.side == 0 and not comb.has("summoner")):
		var best := {"free": [0, "-"], "gated": [0, "-"]}
		for key in member.skill_list:
			var skill: SkillDefinition = SkillDatabase.skills.get(key)
			if skill == null or not skill.deals_damage or skill.reaction_only or skill.targets_ally or not combat.meets_level_for(member, skill):
				continue
			var hit: Dictionary = combat.predict_hit(member, boss, skill)
			var worth: int = roundi(float(hit.damage) * (100.0 if hit.contested else float(hit.hit_chance)) / 100.0)
			var which: String = "gated" if skill.spell_slot_level > 0 else "free"
			if worth > int(best[which][0]):
				best[which] = [worth, "%s, %s" % [skill.name, Stats.short_gate_name(skill.spell_slot_level)] if which == "gated" else skill.name]
		at_will_a_round += int(best.free[0])
		log_line("    %s at %d on him: at will %d (%s); through a gate %d (%s)" % [member.name, member.level, best.free[0], best.free[1],
			best.gated[0], best.gated[1]])
	log_line("    the party, one blow each at will: %d a round, %d rounds for his %d health" % [at_will_a_round,
		ceili(float(boss.max_hp) / maxf(at_will_a_round, 1.0)), boss.max_hp])
	game.queue_free()
	await settle()
	log_line("")


## The designer, 2026-12-05: "make claw reactive. Also make claw and chomp have a range of 2 tiles if they don't already". Whoever
## walks out of its two tiles is clawed as they go (Leaves Reach), out of his three reactions a round; on his own turn it is still
## one of his blows. Both already reached two.
func claw_reacts():
	log_line("======== Claw, at whoever walks away ========")
	var game = await open_fresh()
	var boss := who("glutton")
	var cyrus := who("cyrus")
	for comb in combat.combatants:
		comb.reaction_used = comb != boss
	boss.erase("reactions_spent")
	var claw: SkillDefinition = SkillDatabase.skills["claw"]
	var chomp: SkillDefinition = SkillDatabase.skills["chomp"]
	ok(claw.reacts_to(SkillDefinition.Trigger.LEAVES_REACH) and not claw.reaction_only,
		"Claw goes off as somebody leaves its reach, and is still a blow of his own turn")
	ok(effective_reach(boss, claw) == 2 and effective_reach(boss, chomp) == 2, "Claw and Chomp both reach two tiles",
		"%d / %d" % [effective_reach(boss, claw), effective_reach(boss, chomp)])
	var inside := near(boss, cyrus, 2)
	put(cyrus, inside)
	var rect: Rect2i = combat.rect_of(boss)
	var outside := Vector2i(-99999, -99999)
	for way in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN, Vector2i(1, 1), Vector2i(-1, 1), Vector2i(1, -1), Vector2i(-1, -1)]:
		var tile: Vector2i = inside + way
		if combat.rect_gap(rect, Rect2i(tile, Vector2i.ONE)) == 3 and combat.room_for(cyrus, tile) and combat.get_combatant_at(tile).is_empty():
			outside = tile
			break
	ok(outside.x > -99999, "a step from two tiles out to three", "%s -> %s" % [inside, outside])
	combat.current_combatant = combat.combatants.find(cyrus)
	var had: int = cyrus.hp
	var most: int = combat.get_effective_stat(cyrus, "max_hp")
	said.clear()
	put(cyrus, outside)
	await combat.check_reactive_skills(cyrus, inside, outside)
	await settle()
	ok(cyrus.hp < had and heard("Claw"), "Cyrus walks out of it and is clawed as he goes", "%d -> %d" % [had, cyrus.hp])
	# Vitality Devour takes its 10 with that Claw as with any other: every qualifying hit, reactions too (the designer, 2026-12-24).
	ok(combat.get_effective_stat(cyrus, "max_hp") == most - 10, "and 10 of his maximum health drained with it, once",
		"%d -> %d" % [most, combat.get_effective_stat(cyrus, "max_hp")])
	ok(int(boss.get("reactions_spent", 0)) == 1 and not boss.reaction_used, "one of his three reactions spent; two left for Gate Devour",
		"%d spent" % int(boss.get("reactions_spent", 0)))
	# Walking about within reach sets nothing off.
	put(cyrus, inside)
	var near_tile := near(boss, cyrus, 1)
	had = cyrus.hp
	put(cyrus, near_tile)
	await combat.check_reactive_skills(cyrus, inside, near_tile)
	await settle()
	ok(cyrus.hp == had and int(boss.get("reactions_spent", 0)) == 1, "a step closer, still in reach: no swing")
	game.queue_free()
	await settle()
	log_line("")


func effective_reach(boss: Dictionary, skill: SkillDefinition) -> int:
	return combat.effective_max_range(boss, skill)


func draining():
	log_line("======== Vitality Devour and Chomp ========")
	var game = await open_fresh()
	var boss := who("glutton")
	var cyrus := who("cyrus")
	for comb in combat.combatants:
		comb.reaction_used = true
	put(cyrus, near(boss, cyrus, 2))
	var most: int = combat.get_effective_stat(cyrus, "max_hp")
	# Hurt already, below where the drain leaves his maximum: only the blow's damage comes off what he has (the designer,
	# 2026-12-05: "have the attack's damage be applied first and then just reduce the max hp").
	var had_hp: int = most - 30
	cyrus.hp = had_hp
	boss.hp = 300
	var claw: SkillDefinition = SkillDatabase.skills["claw"]
	ok(combat.effective_max_range(boss, claw) == 2 and combat.reach_gap(boss, cyrus, claw) == 2, "a Claw reaches two tiles")
	var dealt := [0]
	var tally = func(event: String, data: Dictionary):
		if event == "damage" and is_same(data.get("target"), cyrus):
			dealt[0] += int(data.get("amount", 0))
	combat.metric.connect(tally)
	await combat.use_skill("claw", boss, cyrus.position, false)
	await settle()
	combat.metric.disconnect(tally)
	ok(combat.get_effective_stat(cyrus, "max_hp") == most - 10, "a Claw lands: 10 of Cyrus's maximum health drained",
		"%d -> %d" % [most, combat.get_effective_stat(cyrus, "max_hp")])
	ok(dealt[0] > 0 and cyrus.hp == had_hp - dealt[0], "and his health is down by the blow's damage alone, not the drain's 10 on top",
		"%d - %d = %d" % [had_hp, dealt[0], cyrus.hp])
	# The sheet says it (the designer, 2026-12-05: "have an indication for the reduced max hp too").
	var sheet = game.get_node_or_null("CharacterSheet")
	if sheet != null:
		combat.current_combatant = combat.combatants.find(cyrus)
		sheet.open()
		var at := -1
		for i in sheet._entries.size():
			if is_same(sheet._entries[i].get("combatant"), cyrus):
				at = i
		if at >= 0:
			sheet._on_member_pressed(at)
		var note = sheet._stat_rows.find_child("DevouredNote", true, false)
		var gone = sheet._stat_rows.find_child("Devoured", true, false)
		var health_bar = sheet._stat_rows.find_child("HealthBar", true, false)
		ok(note != null and note.text.contains("10 devoured") and gone != null and health_bar != null and int(health_bar.max_value) == most,
			"his sheet: the bar as long as his health usually is, the devoured end marked, and \"10 devoured\"",
			note.text if note != null else "no note")
		sheet.close()
		await settle()
	# And on his portrait and his face in the turn queue (the designer, 2026-12-06: "show the reduced max hp on the hp bars of the
	# portraits as well"): the bar as long as his health usually is, the devoured end marked from where his most is now.
	var ui = combat.game_ui
	ui.update_combatants(combat.combatants)
	var portrait = ui._icon_for(ui.get_node("Status"), cyrus)
	var bar = portrait.get_node_or_null("Layout/Health") if portrait != null else null
	var gone_bar = bar.get_node_or_null("Devoured") if bar != null else null
	ok(bar != null and int(bar.max_value) == most and gone_bar != null and is_equal_approx(gone_bar.anchor_left, float(most - 10) / float(most)),
		"his portrait's bar: as long as his health usually is, the devoured end marked",
		"%s, %s" % [bar.max_value if bar != null else -1, gone_bar.anchor_left if gone_bar != null else -1.0])
	var big = ui.get_node_or_null("Actions/StatusIcon")
	combat.current_combatant = combat.combatants.find(cyrus)
	ui.update_combatants(combat.combatants)
	if big != null and ui.shown_combatant() == cyrus:
		ok(big.get_node("Layout/Health").get_node_or_null("Devoured") != null, "  the big portrait beside the action bar too")
	var faces: Array = ui._queue_faces_for(cyrus)
	var faces_marked := not faces.is_empty()
	for face in faces:
		if int(face.get_node("Health").max_value) != most or face.get_node("Health").get_node_or_null("Devoured") == null:
			faces_marked = false
	ok(faces_marked, "  and his face in the turn queue")
	ok(Combat.drained_of(boss, "max_hp") == 0 and ui._queue_faces_for(boss).all(func(face): return face.get_node("Health").get_node_or_null("Devoured") == null),
		"  nobody else's has the mark")
	ok(boss.hp > 300, "and Erysichthon healed by it", "%d" % boss.hp)
	ok(combat.belly_open(boss) and int(boss.belly.most) == 10 and boss.parts_hp[boss.belly.index] == 10,
		"his belly swells into being: 10 for 10 drained", "%d" % int(boss.belly.most))
	ok(combat.part_index_at(boss, boss.position + Vector2i(0, 2)) == boss.belly.index, "and can be aimed at")
	# What the belly is, in the previews and not on the map (the designer, 2026-12-10): pointed at with no move chosen, and aimed at.
	var on_it: Vector2i = boss.position + Vector2i(0, 2)
	var told: Array = combat.ground_said(on_it).filter(func(one): return one.title == "Erysichthon's parts")
	ok(told.size() == 1 and told[0].lines.size() == 1 and told[0].lines[0].begins_with("Here: Belly - 10 / 10 to break") and "staggers it by 8" in told[0].lines[0],
		"pointed at, the preview says what the belly is", "%s" % [told])
	ok(combat.parts_said(boss, boss.position)[0].at == false and not combat.ground_said(boss.position).is_empty(), "  and pointed at elsewhere, that he has one")
	ui.combat = combat
	combat.controller.set_controlled_combatant(cyrus)
	var aimed_at := on_it
	var aimed_way := Vector2i.ZERO
	for mark in combat.part_marks().filter(func(one): return one.id == boss.id):
		for tile in mark.tiles:
			for way in [Vector2i.LEFT, Vector2i.DOWN, Vector2i.RIGHT, Vector2i.UP]:
				if combat.get_combatant_at(tile + way).is_empty() and combat.room_for(cyrus, tile + way):
					put(cyrus, tile + way)
					aimed_at = tile
					aimed_way = way
	ui.show_hit_preview("rapier", aimed_at)
	var prompt := ""
	for label in ui._hit_rows.find_children("*", "Label", true, false):
		prompt += label.text + " | "
	ok("Aimed at the Belly - 10 / 10 to break" in prompt and "this breaks it" in prompt, "  aimed at, the aim prompt does, and that this blow breaks it", prompt)
	ui.hide_hit_preview()
	# Only the part a move strikes is said to be aimed at (the designer, 2026-12-12): not by a charge, a throw, an area or a move
	# that does no damage, which leave his parts be.
	ok(combat.part_struck_by(cyrus, boss, SkillDatabase.skills["rapier"], aimed_at) == boss.belly.index, "  a blow at one tile strikes the part it is aimed at")
	for key in ["breakthrough", "hurl", "sweep_strike", "study"]:
		ok(combat.part_struck_by(cyrus, boss, SkillDatabase.skills[key], aimed_at) == -1, "  %s strikes no part, so none is said to be aimed at" % key)
	var enfina := who("enfina")
	if enfina.is_empty():
		ok(false, "  Enfina in the fight, to charge him")
	else:
		put(cyrus, near(boss, cyrus, 6))
		# Where her charge at that tile reaches him (Combat.charge_outcome), a few tiles out along the way Cyrus stood.
		var breakthrough: SkillDefinition = SkillDatabase.skills["breakthrough"]
		var reaches := false
		var walk := {}
		for tiles_out in [2, 3, 4, 5]:
			var from: Vector2i = aimed_at + aimed_way * tiles_out
			if not combat.get_combatant_at(from).is_empty() or not combat.room_for(enfina, from):
				continue
			put(enfina, from)
			walk = combat.charge_outcome(enfina, breakthrough, aimed_at)
			if is_same(walk.get("held", {}), boss) or is_same(walk.get("stopper", {}), boss) or walk.get("aside", []).has(boss):
				reaches = true
				break
		ok(reaches, "  Enfina where a Breakthrough at his belly reaches him", "%s" % [walk.keys()])
		combat.controller.set_controlled_combatant(enfina)
		combat.controller._aim_caster = enfina   # her aim, though the turn is Cyrus's (aiming_caster)
		ui.show_hit_preview("breakthrough", aimed_at)
		prompt = ""
		for label in ui._hit_rows.find_children("*", "Label", true, false):
			prompt += label.text + " | "
		ok("Belly - 10 / 10 to break" in prompt and not "Aimed at" in prompt, "  a Breakthrough at his belly lists his parts and aims at none", prompt)
		ui.hide_hit_preview()
		combat.controller._aim_caster = {}
		combat.controller.set_controlled_combatant(cyrus)
	put(cyrus, near(boss, cyrus, 2))
	var main: int = cyrus.main_stat
	var had: int = combat.stat_of(cyrus, main)
	await combat.use_skill("chomp", boss, cyrus.position, false)
	await settle()
	ok(combat.stat_of(cyrus, main) == had - 5, "a Chomp: 5 of his %s gone" % Stats.stat_name(main), "%d -> %d" % [had, combat.stat_of(cyrus, main)])
	# The designer, 2026-12-10: half a point for each point of a stat, so a Chomp's five are 2.5, and nothing lost to rounding.
	ok(is_equal_approx(combat.belly_fed(boss), 22.5) and int(boss.belly.most) == 23 and boss.parts_hp[boss.belly.index] == 23,
		"the belly: 10 more for the bite, 2.5 for the stat, shown rounded up", "%s, %d" % [combat.belly_fed(boss), int(boss.belly.most)])
	cyrus.hp = combat.get_effective_stat(cyrus, "max_hp")
	boss.skill_used_this_turn = false
	boss.secondary_used_this_turn = false
	await combat.use_skill("chomp", boss, cyrus.position, false)
	await settle()
	ok(is_equal_approx(combat.belly_fed(boss), 35.0) and int(boss.belly.most) == 35 and boss.parts_hp[boss.belly.index] == 35,
		"  and a second Chomp makes 35 of it, not 36", "%s, %d" % [combat.belly_fed(boss), int(boss.belly.most)])
	for i in 20:
		combat.drain_stat(boss, cyrus, 5, 10, 0.25)
	var floor_at: int = maxi(10, ceili(int(cyrus.stats[Stats.stat_key(main)]) * 0.25))
	ok(combat.stat_of(cyrus, main) == floor_at, "never below 10 or a quarter of it", "%d" % combat.stat_of(cyrus, main))
	for i in 40:
		combat.drain_health(boss, cyrus, 10, 0.25)
	ok(combat.get_effective_stat(cyrus, "max_hp") == ceili(most * 0.25), "nor his health below a quarter of what he had",
		"%d of %d" % [combat.get_effective_stat(cyrus, "max_hp"), most])
	ok(cyrus.hp <= combat.get_effective_stat(cyrus, "max_hp"), "his health no more than what is left of it")
	# Badly hurt (a line of his, SpeechBubbles) under a third of what is left of his health, not of the whole of it: drained below a
	# third of it, he never said so (the Evergrove pass, 2026-12-17). Lines made here, since nobody has any for it yet.
	var cyrus_definition: CombatantDefinition = CombatantDatabase.combatants["cyrus"]
	var lines_were: CombatLines = cyrus_definition.lines
	var hurt_lines := CombatLines.new()
	hurt_lines.badly_hurt = ["a line for being badly hurt"] as Array[String]
	cyrus_definition.lines = hurt_lines
	SpeechBubbles.plays_headless = true
	SpeechBubbles.always = true
	SpeechBubbles.said.clear()
	var left: int = combat.get_effective_stat(cyrus, "max_hp")
	cyrus.hp = left
	combat.lose_hp(cyrus, left - maxi(int(left / 3.0) - 1, 1), 0)
	ok(SpeechBubbles.said.any(func(entry): return entry.event == &"badly_hurt" and entry.who == "cyrus"),
		"under a third of what is left of his health, he says he is badly hurt", "%d of %d" % [cyrus.hp, left])
	SpeechBubbles.plays_headless = false
	SpeechBubbles.always = false
	SpeechBubbles.forget()
	cyrus_definition.lines = lines_were
	# Felled and brought back while drained (the Evergrove pass, 2026-12-17): on his feet with a share of what is left of his
	# health, never more than it - a Resuscitate once stood him up on half of the whole of it, over his most - and, brought back
	# again and again, each one's weakening on top of the drain, never with nothing to his name.
	var resuscitate: SkillDefinition = SkillDatabase.skills["resuscitate"]
	var reviving: EffectDefinition = null
	for effect in resuscitate.effects:
		if effect.type == EffectDefinition.EffectType.REVIVE:
			reviving = effect
	var alithia := who("alithia")
	# The drain floors take precedence after weakening, the recorded drain kept (the designer, 2026-12-18): each Resuscitate
	# weakens him, and what is left of his health and his attribute is held at the floor of the weakened figure, a quarter (and
	# never under 10 for the attribute), while the whole of what was drained stays on record to be given back.
	var key := Stats.stat_key(main)
	var recorded: int = Combat.drain_recorded(cyrus, "max_hp")
	var stat_recorded: int = Combat.drain_recorded(cyrus, key)
	ok(recorded > 0 and stat_recorded > 0 and Combat.drained_of(cyrus, "max_hp") == recorded,
		"drained to the floor: all of it counts until he is weakened", "%d health, %d %s" % [recorded, stat_recorded, key])
	for time in 4:
		combat.lose_hp(cyrus, 999, 0)
		combat.combatant_die(cyrus)
		combat.revive(alithia, cyrus, reviving, resuscitate)
		var most_now: int = combat.get_effective_stat(cyrus, "max_hp")
		var wanted: int = clampi(roundi(most_now * reviving.revive_health), 1, most_now)
		ok(cyrus.alive and most_now >= 1 and cyrus.hp == wanted,
			"brought back drained (%d): %d of what is left of his health, %d" % [time + 1, wanted, most_now],
			"%d of %d, %d drained" % [cyrus.hp, most_now, Combat.drained_of(cyrus, "max_hp")])
		var floor_now: int = ceili(int(cyrus.max_hp) * 0.25)
		ok(most_now == floor_now and Combat.drain_recorded(cyrus, "max_hp") == recorded,
			"  held at a quarter of his weakened %d, %d, the whole %d drained kept on record" % [cyrus.max_hp, floor_now, recorded],
			"%d, %d on record" % [most_now, Combat.drain_recorded(cyrus, "max_hp")])
		var weakened_stat: int = int(cyrus.stats[key])
		var stat_floor: int = mini(maxi(10, ceili(weakened_stat * 0.25)), weakened_stat)
		ok(combat.stat_of(cyrus, main) == stat_floor and Combat.drain_recorded(cyrus, key) == stat_recorded,
			"  his %s held at %d, the floor of his weakened %d, and its drain kept too" % [Stats.stat_name(main), stat_floor, weakened_stat],
			"%d, %d on record" % [combat.stat_of(cyrus, main), Combat.drain_recorded(cyrus, key)])
		# Nothing more is taken while he is held at the floor.
		ok(combat.drain_health(boss, cyrus, 10, 0.25) == 0 and combat.drain_stat(boss, cyrus, 5, 10, 0.25) == 0,
			"  and no more drained from him there")
	var healed_to: int = combat.get_effective_stat(cyrus, "max_hp")
	# A mend of 999 with no skill behind it (do_heal takes the effect's own flat range then).
	var mend := EffectDefinition.new()
	mend.type = EffectDefinition.EffectType.HEAL
	mend.min_amount = 999
	mend.max_amount = 999
	combat.do_heal(alithia, cyrus, mend)
	ok(cyrus.alive and cyrus.hp == healed_to, "  and a heal fills him to it, no further and not to nothing", "%d of %d" % [cyrus.hp, healed_to])
	# Torn open, the belly gives it all back: his most to his weakened figure, his attribute to its own, his health as it was, and
	# the log says what he has back - what they rose by, less than was taken, since the floor held the rest.
	ok(combat.belly_open(boss) and boss.belly.inside.any(func(record): return int(record.get("from", -1)) == cyrus.id),
		"his belly holding what was taken from Cyrus")
	var hp_before: int = cyrus.hp
	var most_before: int = combat.get_effective_stat(cyrus, "max_hp")
	var stat_before: int = combat.stat_of(cyrus, main)
	combat.give_back_all(boss, "is torn open")
	var most_back: int = combat.get_effective_stat(cyrus, "max_hp")
	ok(most_back == int(cyrus.max_hp) and cyrus.hp == hp_before and Combat.drain_recorded(cyrus, "max_hp") == 0 \
			and not cyrus.get("drain_floors", {}).has("max_hp"),
		"torn open: his most back to his weakened %d, his health as it was" % cyrus.max_hp, "%d of %d" % [cyrus.hp, most_back])
	ok(combat.stat_of(cyrus, main) == int(cyrus.stats[key]) and Combat.drain_recorded(cyrus, key) == 0,
		"  his %s back to its weakened %d" % [Stats.stat_name(main), int(cyrus.stats[key])], "%d" % combat.stat_of(cyrus, main))
	var back_line := "[color=yellow]Cyrus[/color] gets back %d maximum health" % (most_back - most_before)
	var stat_back := "%d %s" % [combat.stat_of(cyrus, main) - stat_before, Stats.stat_name(main)]
	ok(most_back - most_before < recorded and said.any(func(line): return line.begins_with(back_line) and stat_back in line),
		"  \"Cyrus gets back %d maximum health ... %s\": what he has back, not the %d on record" % [most_back - most_before, stat_back, recorded],
		"%s" % [said.slice(-3)])
	game.queue_free()
	await settle()
	log_line("")


func gate_devour():
	log_line("======== Gate Devour ========")
	var game = await open_fresh()
	var boss := who("glutton")
	for comb in combat.combatants:
		comb.reaction_used = comb != boss
	var caster := {}
	var spells: Array = []
	for key in ["prometheus", "alithia", "enfina", "cyrus"]:
		var them := who(key)
		var theirs: Array = combat.spell_skills_of(them).filter(func(spell_key): return Combat.is_spell(SkillDatabase.skills[spell_key]) \
			and not ItemDatabase.is_item(spell_key))
		if theirs.size() >= 3:
			caster = them
			spells = theirs
			break
	ok(not caster.is_empty(), "somebody with three spells to cast", "%s" % caster.get("name", "nobody"))
	if caster.is_empty():
		game.queue_free()
		await settle()
		return
	put(caster, near(boss, caster, 3))
	var first: SkillDefinition = SkillDatabase.skills[spells[0]]
	# The contest (a trial, 2026-11-27): the caster's casting stat under his Self. At the same level they are equal.
	var casting_stat: int = combat.scaling_stat_of(caster, first)
	var theirs_now: int = combat.stat_of(caster, casting_stat)
	var his_now: int = combat.stat_of(boss, boss.main_stat)
	ok(not await combat._react_to_casting(caster, spells[0], first) and not boss.reaction_used and combat.devoured_by(caster, first).is_empty(),
		"%s's %s %d against his Self %d: not swallowed, and no reaction spent" % [caster.name, Stats.stat_name(casting_stat), theirs_now, his_now])
	combat.drain_stat(boss, caster, 5, 10, 0.25)
	ok(combat.stat_of(caster, casting_stat) < his_now, "a Chomp's worth taken off it", "%d" % combat.stat_of(caster, casting_stat))
	boss.belly.inside.clear()
	boss.belly.most = 0
	boss.parts_hp[boss.belly.index] = 0
	var torn: bool = await combat._react_to_casting(caster, spells[0], first)
	ok(torn and heard("swallows"), "%s casts %s in his sight: torn apart and swallowed" % [caster.name, first.name], "%s" % [said.slice(-3)])
	ok(not combat.can_afford_skill(caster, first) and combat.wasted_on(caster, first) == "Devoured by Erysichthon.",
		"theirs to cast no more: \"Devoured by Erysichthon\"", combat.wasted_on(caster, first))
	ok(int(boss.belly.most) == 25 and not boss.reaction_used, "the belly: 25 for a spell; two reactions left", "%d" % int(boss.belly.most))
	var second: SkillDefinition = SkillDatabase.skills[spells[1]]
	await combat._react_to_casting(caster, spells[1], second)
	ok(not combat.devoured_by(caster, second).is_empty() and not boss.reaction_used, "a second: devoured too, one reaction left")
	var third: SkillDefinition = SkillDatabase.skills[spells[2]]
	await combat._react_to_casting(caster, spells[2], third)
	ok(not combat.devoured_by(caster, third).is_empty() and combat.devoured_by(caster, first).is_empty()
		and combat.can_afford_skill(caster, first), "a third pushes the first back out: %s is theirs again" % first.name)
	ok(boss.reaction_used, "three a round, and that was the third")
	boss.reaction_used = false
	boss.erase("reactions_spent")
	var nade: SkillDefinition = SkillDatabase.skills.get("heal_gate_nade")
	if nade != null:
		ok(not await combat._react_to_casting(caster, "heal_gate_nade", nade), "a spell out of a Gate Nade: left alone")
	put(caster, Vector2i(boss.position.x + 30, boss.position.y))
	if combat.controller.is_in_bounds(caster.position) and not combat.controller.is_tile_blocking(caster.position, 0):
		ok(not await combat._react_to_casting(caster, spells[0], first), "beyond 20 tiles: not reached")
	game.queue_free()
	await settle()
	log_line("")


func the_belly():
	log_line("======== the belly torn open ========")
	var game = await open_fresh()
	var boss := who("glutton")
	var cyrus := who("cyrus")
	var enfina := who("enfina")
	for comb in combat.combatants:
		comb.reaction_used = true
	var most: int = combat.get_effective_stat(cyrus, "max_hp")
	var main: int = cyrus.main_stat
	var had: int = combat.stat_of(cyrus, main)
	combat.drain_health(boss, cyrus, 10, 0.25)
	combat.drain_stat(boss, cyrus, 5, 10, 0.25)
	cyrus["casting"] = "instahack"
	cyrus["cast_cancelled"] = true
	combat.devour_spell(boss, cyrus)
	cyrus.erase("casting")
	cyrus.erase("cast_cancelled")
	var bag_before: int = Campaign.count_of("enfina", combat.items_of(enfina)[0]) if not combat.items_of(enfina).is_empty() else 0
	var item: String = combat.devour_item(boss, enfina)
	ok(item != "" and combat.belly_open(boss) and boss.belly.inside.size() == 4, "maximum health, a stat, a spell and an item inside",
		"%d inside" % boss.belly.inside.size())
	ok(combat.belly_marks().size() == 1 and combat.belly_marks()[0].icons.size() >= 1, "what it holds shown over it")
	ok(boss.get("belly_frames") != null and boss.sprite.showing() == boss.belly_frames, "  and he is drawn swollen (the designer's drawing)")
	var expected: int = 38
	ok(is_equal_approx(combat.belly_fed(boss), 10.0 + 2.5 + 25.0) and int(boss.belly.most) == expected,
		"its health: 10 + 2.5 + 25, and nothing for the item (the designer, 2026-12-10)", "%s, %d" % [combat.belly_fed(boss), int(boss.belly.most)])
	# What falls out is the stage's (the designer, 2026-12-05: "The item it drops depends on the stage"): a Wildfire Gate Nade
	# here, onto the ground (2026-12-11; suite `pickup`), a Potent Cure Potion in the laboratory's Stage C; he has none of his own.
	var lab: EncounterDefinition = load("res://data/encounters/lab/lab_c_erysichthon.tres")
	ok(Array(boss.belly.prize) == ["wildfire_gate_nade"] and lab != null and Array(lab.belly_prize) == ["potent_cure_potion"]
		and CombatantDatabase.combatants["glutton"].belly_prize.is_empty(), "the stage says what falls out: a Wildfire Gate Nade here, a Potent Cure Potion in the lab",
		"%s / %s" % [boss.belly.prize, lab.belly_prize if lab != null else []])
	var boss_hp: int = boss.hp
	combat._aimed_tile = boss.position + Vector2i(0, 2)
	# Worn down first, then torn: his bar fills by three quarters of the most it had, not by what was left of it nor the last blow.
	combat._hit_part(boss, 30, cyrus)
	ok(combat.belly_open(boss) and is_zero_approx(boss.stagger), "struck for most of it: still whole, and his bar empty", "%s" % boss.stagger)
	# Seen to burst, and what it held seen going home (the designer, 2026-12-11, B1 and B2).
	MoveFeel.plays_headless = true
	MoveFeel.felt.erase(&"belly_torn")
	MoveFeel.felt.erase(&"given_back")
	var doubled: int = boss.sprite.doubled_over
	combat._hit_part(boss, 99, cyrus)
	await real_wait(0.2)
	MoveFeel.plays_headless = false
	ok(not combat.belly_open(boss) and heard("torn open"), "struck for the rest: torn open")
	ok(int(MoveFeel.felt.get(&"belly_torn", 0)) == 1 and boss.sprite.doubled_over == doubled + 1, "  a burst out of it, and he doubles over")
	ok(boss.sprite.showing() != null and boss.sprite.showing() != boss.belly_frames, "  drawn as himself again, the belly empty")
	ok(int(MoveFeel.felt.get(&"given_back", 0)) == 4, "  each of the four things inside seen going home", "%s" % MoveFeel.felt.get(&"given_back", 0))
	# Said person by person (B4): Cyrus's three, Enfina's item.
	var stat_called := Stats.stat_name(main)
	var spell_called: String = SkillDatabase.skills["instahack"].name
	ok(heard("[color=yellow]Cyrus[/color] gets back 10 maximum health, 5 %s and the spell %s." % [stat_called, spell_called]),
		"  \"Cyrus gets back 10 maximum health, 5 %s and the spell %s.\"" % [stat_called, spell_called], "%s" % [said.slice(-6)])
	var item_called: String = ItemDatabase.item(item).name if item != "" else ""
	ok(item == "" or heard("[color=yellow]Enfina[/color] gets back %s %s." % ["an" if "AEIOU".contains(item_called[0]) else "a", item_called]),
		"  \"Enfina gets back a(n) %s.\"" % item_called)
	ok(is_equal_approx(boss.stagger, 0.75 * 37.5), "his stagger bar fills by 0.75 of the 37.5 it had at the most", "%s" % boss.stagger)
	combat._hit_part(boss, 99, cyrus)
	combat._break_part(boss, int(boss.belly.index), cyrus)
	ok(is_equal_approx(boss.stagger, 0.75 * 37.5), "  once: a blow where it was does nothing more", "%s" % boss.stagger)
	combat._aimed_tile = null
	ok(combat.get_effective_stat(cyrus, "max_hp") == most and combat.stat_of(cyrus, main) == had,
		"Cyrus's maximum health and %s back" % Stats.stat_name(main))
	ok(cyrus.get("devoured_spells", {}).is_empty(), "his spell back")
	ok(item == "" or Campaign.count_of("enfina", item) == bag_before, "Enfina's %s back in her belt" % item)
	var on_the_ground: Array = combat.lying_about().map(func(thing): return thing.object.lying_item)
	ok(on_the_ground == ["wildfire_gate_nade"] and heard("Out of the torn belly falls") and Campaign.count_of("cyrus", "wildfire_gate_nade") == 0,
		"and something an earlier victim carried falls out, onto the ground", "%s" % [on_the_ground])
	combat.drain_health(boss, cyrus, 10, 0.25)
	ok(combat.belly_open(boss) and int(boss.belly.most) == 10, "the next bite grows it again, from nothing")
	var bar_was: float = boss.stagger
	boss.hp = 1
	combat.lose_hp(boss, 5)
	combat.combatant_die(boss)
	ok(combat.get_effective_stat(cyrus, "max_hp") == most, "he falls: all of it comes back")
	ok(is_equal_approx(boss.stagger, bar_was), "  and that fills no bar", "%s" % boss.stagger)
	game.queue_free()
	await settle()
	log_line("")


func feast():
	log_line("======== Feast ========")
	var game = await open_fresh()
	var boss := who("glutton")
	var cyrus := who("cyrus")
	for comb in combat.combatants:
		comb.reaction_used = true
	var most_hp: int = combat.get_effective_stat(boss, "max_hp")
	log_line("    Erysichthon at %d: health %d, Self %d, Defense %d, weapon base %d, stagger bar %d" % [boss.level, most_hp,
		combat.stat_of(boss, Stats.Type.SELF), combat.stat_of(boss, Stats.Type.DEFENSE), boss.weapon_base, int(boss.get("stagger_max", 0))])
	boss.hp = roundi(most_hp * 0.55)
	combat.lose_hp(boss, roundi(most_hp * 0.06))
	ok(boss.phase_name == "Famished" and boss.skill_list.has("feast") and boss.attack_sets.size() == 2, "below half: Feast, and a second set",
		boss.phase_name)
	# The designer, 2026-12-05: a Rotten Meal that Feast devours spares whoever it was taken from half of the blow - its damage and
	# what it drains - while somebody else carrying one that it did not take (Enfina here, hers not first ready) is hit in full.
	var enfina := who("enfina")
	Campaign.give_item("enfina", "rotten_meal")
	ok(combat.items_of(enfina).has("rotten_meal") and combat.items_of(enfina)[0] != "rotten_meal", "Enfina carries a Rotten Meal too, not first ready",
		"%s" % [combat.items_of(enfina)])
	var party: Array = combat.combatants.filter(func(comb): return comb.alive and comb.side == 0)
	var before := {}
	# The armour a party of 18 wears, the best each may (the level-17 tier; Prometheus has no cloth past his own): what the
	# designer asked the damage at (2026-11-27), at the end of Chapter I since 2026-12-06.
	var worn := {"cyrus": "hardened_leather", "alithia": "scale_coat", "prometheus": "basic_cloth_armour", "enfina": "plate_harness"}
	for member in party:
		var piece := EquipmentDefinition.named(worn.get(member.combatant_key, ""))
		if piece != null:
			member.stats["defense"] = piece.defense_at(member.level)
		# His other blows at the stage's level, for docs/erysichthon.md (the designer, 2026-12-06: "recalculate the damages and numbers
		# for that level").
		var claw: Dictionary = combat.predict_hit(boss, member, SkillDatabase.skills["claw"])
		var chomp: Dictionary = combat.predict_hit(boss, member, SkillDatabase.skills["chomp"])
		log_line("    %s at %d: health %d, Defense %d, %s %d; Claw %d (%d%%), Chomp %d (%d%%)" % [member.name, member.level, member.max_hp,
			combat.stat_of(member, Stats.Type.DEFENSE), Stats.stat_name(member.main_stat), combat.stat_of(member, member.main_stat),
			int(claw.damage), int(claw.hit_chance), int(chomp.damage), int(chomp.hit_chance)])
		member.max_hp = maxi(member.max_hp, 300)
		member.hp = member.max_hp
		before[member.id] = {"hp": member.hp, "most": combat.get_effective_stat(member, "max_hp"), "stat": combat.stat_of(member, member.main_stat),
			"first": combat.items_of(member)[0] if not combat.items_of(member).is_empty() else ""}
	# What Feast does to each, for docs/erysichthon.md's table (the designer, 2026-12-05: "Halve the modifier of feast and show me the new
	# damages"): as it lands, with nothing ready that spares them, and with him starving the most (+100%).
	var feast_skill: SkillDefinition = SkillDatabase.skills["feast"]
	ok(is_equal_approx(feast_skill.ability_modifier, 1.9) and is_equal_approx(SkillDatabase.skills.chomp.ability_modifier, 0.95) \
		and is_equal_approx(SkillDatabase.skills.claw.ability_modifier, 0.63), "Feast x1.9, twice a Chomp, and a Claw x0.63 (the designer, 2026-12-25)", "%s" % feast_skill.ability_modifier)
	var plain: SkillDefinition = feast_skill.duplicate(true)
	for effect in plain.effects:
		effect.devour_item = false
	var full := {}
	var starved := {}
	for member in party:
		full[member.id] = int(combat.predict_hit(boss, member, plain).damage)
	boss["starving"] = 1.0
	for member in party:
		starved[member.id] = int(combat.predict_hit(boss, member, plain).damage)
	boss["starving"] = 0.0
	for member in party:
		log_line("    Feast on %s (Defense %d): %d; %d starving the most; %d as it is about to land" % [member.name,
			combat.stat_of(member, Stats.Type.DEFENSE),
			full[member.id], starved[member.id], int(combat.predict_hit(boss, member, feast_skill).damage)])
	var cyrus_whole: int = full[cyrus.id]
	ok(int(combat.predict_hit(boss, cyrus, feast_skill).damage) < cyrus_whole, "Cyrus's Rotten Meal first: the prompt's arithmetic halves it too")
	var boss_before: int = boss.hp
	combat.current_combatant = combat.combatants.find(boss)
	combat.controller.set_controlled_combatant(boss)
	boss.skill_used_this_turn = false
	boss.secondary_used_this_turn = false
	# What Feast's blow itself took off each of them: their health is down by that alone, the 30 of their most it devours taking none
	# of what they have now on top (the designer, 2026-12-05: "chomp and feast should also do damage, I just meant for the target to
	# not in addition have their current hp reduced by how their max hp is reduced").
	var taken := {}
	var tally = func(event: String, data: Dictionary):
		if event == "damage" and data.get("target") is Dictionary and data.target.get("side", -1) == 0:
			taken[data.target.id] = int(taken.get(data.target.id, 0)) + int(data.get("amount", 0))
	combat.metric.connect(tally)
	await combat.use_skill("feast", boss, boss.position, false)
	await settle(4)
	combat.metric.disconnect(tally)
	var hit_all := true
	var only_the_blow := true
	for member in party:
		var was: Dictionary = before[member.id]
		var lost: int = was.hp - member.hp
		log_line("    %s: %d damage (Defense %d), maximum health %d -> %d, %s %d -> %d, %s" % [member.name, lost,
			combat.stat_of(member, Stats.Type.DEFENSE), was.most, combat.get_effective_stat(member, "max_hp"), Stats.stat_name(member.main_stat),
			was.stat, combat.stat_of(member, member.main_stat), ("devoured: " + was.first) if was.first != "" else "nothing ready"])
		# Half of it all for whoever the meal was taken from (Cyrus): 15 and 5.
		var spared: bool = was.first == "rotten_meal"
		hit_all = hit_all and lost > 0 and combat.get_effective_stat(member, "max_hp") == was.most - (15 if spared else 30) \
			and combat.stat_of(member, member.main_stat) == was.stat - (5 if spared else 10)
		only_the_blow = only_the_blow and lost == int(taken.get(member.id, -1))
	ok(hit_all, "the whole party, wherever they stand: hurt, 30 maximum health and 10 of the main stat devoured (Cyrus, his meal taken: 15 and 5)")
	var cyrus_lost: int = before[cyrus.id].hp - cyrus.hp
	ok(absi(cyrus_lost - roundi(cyrus_whole * 0.5)) <= 1, "Cyrus, his Rotten Meal devoured: half the damage", "%d of %d" % [cyrus_lost, cyrus_whole])
	var enfina_lost: int = before[enfina.id].hp - enfina.hp
	ok(enfina_lost == int(full[enfina.id]) and combat.items_of(enfina).has("rotten_meal"),
		"Enfina, hers not the one taken: the whole of it, and she still has it", "%d of %d" % [enfina_lost, int(full[enfina.id])])
	ok(only_the_blow, "each down by Feast's damage alone: the maximum health it devours takes nothing more off what they have",
		"%s" % [party.map(func(member): return "%s lost %d, dealt %d" % [member.name, before[member.id].hp - member.hp, int(taken.get(member.id, -1))])])
	ok(boss.skill_used_this_turn and boss.secondary_used_this_turn, "his whole turn")
	# 30 and half of 10 off each of three, half of both off Cyrus; the items nothing.
	ok(is_equal_approx(combat.belly_fed(boss), 3 * 35.0 + 17.5), "his belly: 122.5 (140 from four with no Rotten Meal among them)", "%s" % combat.belly_fed(boss))
	ok(boss.belly.inside.any(func(record): return record.kind == "item"), "  with the items in it all the same")
	ok(heard("Rotten Meal - and it does not sit well") and not boss.belly.inside.any(func(record): return record.get("key", "") == "rotten_meal"),
		"Cyrus's Rotten Meal eaten - not kept")
	ok(heard("The [color=orange]Rotten Meal[/color] deals") and not said.any(func(line): return " dealt " in line and line.count("Erysichthon") >= 2),
		"  and the log says the meal hurt him, not that he hit himself", "%s" % [said.filter(func(line): return "Rotten Meal" in line)])
	log_line("    Erysichthon: %d -> %d (healed by what he drained, less the meal)" % [boss_before, boss.hp])
	# Three drains of 30 and Cyrus's 15 heal him 105; the Rotten Meal is poison, and he is weak to it (-50): 25 lands as 38.
	var poisoned: int = combat.resisted_damage(boss, Damage.Type.POISON, 25)
	ok(poisoned == 38 and boss.hp == boss_before + 3 * 30 + 15 - poisoned, "the Rotten Meal's 25 poison lands on him as 38",
		"%d -> %d, poison %d" % [boss_before, boss.hp, poisoned])
	ok(combat.uses_left(boss, SkillDatabase.skills["feast"]) == 0, "once, at half")
	boss.hp = roundi(most_hp * 0.3)
	combat.lose_hp(boss, roundi(most_hp * 0.06))
	ok(boss.phase_name == "Insatiable" and combat.uses_left(boss, SkillDatabase.skills["feast"]) == -1, "under a quarter: every turn", boss.phase_name)
	var meal: ItemDefinition = ItemDatabase.item("rotten_meal")
	ok(meal != null and meal.devoured_like_eaten and not meal.description.contains("Erysichthon"), "the Rotten Meal says nothing of him")
	ok(meal != null and meal.price == 1 and meal.halves_its_devouring, "1 gold, and it spares whoever it is taken from", "%d" % (meal.price if meal != null else -1))
	game.queue_free()
	await settle()
	log_line("")


## Out of the grove (the designer, 2026-12-06): from three quarters of his health, a Gnawer out of every standing sacred tree as each
## of his turns begins, its bite at 0.3 (0.4 before every move went by its whole attribute); none before, none out of a fallen tree,
## none waiting on the stage any more.
func the_grove():
	log_line("======== the Gnawers, out of the grove ========")
	var game = await open_fresh()
	var boss := who("glutton")
	var definition: CombatantDefinition = CombatantDatabase.combatants["glutton"]
	ok(definition.calls_creature == "gnawer" and definition.calls_out_of == "sacred_tree" and is_equal_approx(definition.calls_below_health, 0.75),
		"he calls Gnawers out of the sacred trees from three quarters of his health")
	ok(is_equal_approx(SkillDatabase.skills.ravenous_bite.ability_modifier, 0.3), "  their Ravenous Bite at 0.3",
		"%.2f" % SkillDatabase.skills.ravenous_bite.ability_modifier)
	var most: int = combat.get_effective_stat(boss, "max_hp")
	var trees: Array = all_of("sacred_tree")
	ok(definition.calls_from_turn == 2 and trees.all(func(tree): return int(tree.get("turns_stood", 0)) == 0), "  from the second turn a tree is there")
	boss.hp = int(floor(most * 0.75))
	combat._called_out_of_things(boss)
	ok(all_of("gnawer").is_empty(), "his first turn with them up: nobody, hurt as he is", "%d of %d" % [boss.hp, most])
	boss.hp = int(floor(most * 0.75)) + 1
	combat._called_out_of_things(boss)
	ok(all_of("gnawer").is_empty(), "above three quarters: nobody", "%d of %d" % [boss.hp, most])
	boss.hp = int(floor(most * 0.75))
	said.clear()
	combat._called_out_of_things(boss)
	var gnawers: Array = all_of("gnawer")
	ok(gnawers.size() == trees.size(), "at three quarters: one out of each tree", "%d Gnawers, %d trees" % [gnawers.size(), trees.size()])
	ok(gnawers.all(func(gnawer): return trees.any(func(tree): return combat.get_position_distance(gnawer.position, tree.position) <= 2)),
		"  each beside its tree", "%s" % [gnawers.map(func(gnawer): return gnawer.position)])
	ok(gnawers.all(func(gnawer): return gnawer.side == boss.side and gnawer.level == boss.level and gnawer.weapon_base == 8),
		"  on his side, at his level, weapon base 8", "%s" % [gnawers.map(func(gnawer): return [gnawer.side, gnawer.level, gnawer.weapon_base])])
	ok(said.filter(func(line): return "crawls out of the Sacred Tree" in line).size() == trees.size(), "  and the log says so")
	var victim := who("enfina")
	var bite: int = combat.predict_hit(gnawers[0], victim, SkillDatabase.skills.ravenous_bite).damage
	log_line("    a Gnawer's bite on Enfina: %d (her Defense %d)" % [bite, combat.get_effective_stat(victim, "defense")])
	# A tree felled calls nobody.
	var felled: Dictionary = trees[0]
	felled.hp = 0
	combat.combatant_die(felled)
	await settle(2)
	combat._called_out_of_things(boss)
	ok(all_of("gnawer").size() == gnawers.size() + trees.size() - 1, "the next turn, one out of each tree still standing",
		"%d" % all_of("gnawer").size())
	# A tree that comes up in the middle of his turn has stood that one.
	for already in [false, true]:
		var spawn := SpawnDefinition.new()
		spawn.combatant_key = "sacred_tree"
		spawn.side = 1
		spawn.level = 8
		var tree: Dictionary = combat.create_combatant(CombatantDatabase.combatants["sacred_tree"], "sacred_tree", "", spawn)
		tree["side"] = 1
		boss.erase("has_called")
		if already:
			boss["has_called"] = true
		combat.current_combatant = combat.combatants.find(boss)
		combat.add_mid_round(tree, 1, combat._free_tile_for(tree, felled.position))
		ok(int(combat.combatants.back().get("turns_stood", 0)) == (1 if already else 0),
			"a tree up %s: that turn %s" % [["before he has called, as his turn begins", "later in his turn"][int(already)], ["is still to count", "is counted"][int(already)]],
			"%d" % int(combat.combatants.back().get("turns_stood", 0)))
	game.queue_free()
	await settle()
	# And as his turn begins, played.
	game = await open_fresh()
	boss = who("glutton")
	most = combat.get_effective_stat(boss, "max_hp")
	boss.hp = int(floor(most * 0.7))
	var player := who("cyrus")
	for comb in combat.combatants:
		comb.reaction_used = true
		if comb.side == 0:
			comb.max_hp = maxi(comb.max_hp, 400)
			comb.hp = comb.max_hp
	var standing: int = all_of("sacred_tree").size()
	await play_his_turn(boss, player)
	ok(all_of("gnawer").is_empty() and not heard("crawls out of"), "his first turn played: none yet", "%d" % all_of("gnawer").size())
	standing = all_of("sacred_tree").size()
	said.clear()
	await play_his_turn(boss, player)
	ok(all_of("gnawer").size() + said.filter(func(line): return "Gnawer" in line and "knocked out" in line).size() >= standing,
		"his second: they come as it begins", "%d Gnawers for %d trees" % [all_of("gnawer").size(), standing])
	game.queue_free()
	await settle()
	log_line("")


func the_trees():
	log_line("======== Demeter's trees ========")
	var game = await open_fresh()
	var boss := who("glutton")
	for comb in combat.combatants:
		comb.reaction_used = true
	var tree: Dictionary = all_of("sacred_tree")[0]
	var spot := Vector2i(-99999, -99999)
	for y in range(tree.position.y - 6, tree.position.y + 3):
		for x in range(tree.position.x - 6, tree.position.x + 3):
			var anchor := Vector2i(x, y)
			if combat.room_for(boss, anchor) and combat.rect_gap(Rect2i(anchor, Vector2i(4, 4)), combat.rect_of(tree)) == 1:
				spot = anchor
	ok(spot.x != -99999, "room for him beside a tree", "%s" % spot)
	if spot.x == -99999:
		game.queue_free()
		await settle()
		return
	put(boss, spot)
	boss.hp = 200
	var tree_hp: int = tree.hp
	var claw: SkillDefinition = SkillDatabase.skills["claw"]
	ok(combat._ai_tree_in_reach(boss, claw).get("id", -1) == tree.id, "a tree in his Claw's reach")
	combat._ai_shooting_thing = tree.id
	await combat.use_skill("claw", boss, tree.position, false)
	combat._ai_shooting_thing = -1
	await settle()
	var eaten: int = tree_hp - tree.hp
	ok(eaten > 0 and boss.hp == 200 + eaten and heard("and eats it"), "a Claw at the tree: %d torn off and eaten" % eaten, "%d" % boss.hp)
	ok(combat.belly_open(boss) and int(boss.belly.most) == eaten, "into his belly")
	# Made plain (the designer, 2026-12-11, T3): the heal said; and the tree struck as anybody of the other side is.
	ok(heard("[color=red]Erysichthon[/color] heals [color=lightgreen]%d[/color] from the [color=orange]%s[/color]." % [eaten, tree.name]),
		"  \"Erysichthon heals %d from the %s.\"" % [eaten, tree.name])
	ok(combat._fed_on_by(boss, tree) and not combat._fed_on_by(who("cyrus"), tree), "  the tree flinches from his blow as an enemy would, his claw marks on it")
	# Seen: a green thread, his bar lit green; and at full health, eating heals nothing and says nothing of it.
	MoveFeel.plays_headless = true
	MoveFeel.felt.erase(&"eaten_from")
	combat.controller._healed_flash.clear()
	boss.hp = 150
	combat._eat_from(boss, tree, claw, 10)
	ok(int(MoveFeel.felt.get(&"eaten_from", 0)) == 1 and combat.controller._healed_flash.has(boss.id), "  a green thread from the tree, his bar lit green")
	boss.hp = combat.get_effective_stat(boss, "max_hp")
	combat.controller._healed_flash.clear()
	var lines: int = said.size()
	combat._eat_from(boss, tree, claw, 10)
	MoveFeel.plays_headless = false
	ok(not combat.controller._healed_flash.has(boss.id) and not said.slice(lines).any(func(line): return "heals" in line),
		"  whole already, nothing healed and nothing said of it")
	game.queue_free()
	await settle()
	log_line("")


func his_turn():
	log_line("======== his turn ========")
	var game = await open_fresh()
	var boss := who("glutton")
	var cyrus := who("cyrus")
	var enfina := who("enfina")
	for comb in combat.combatants:
		comb.reaction_used = true
		if comb.side == 0:
			comb.max_hp = maxi(comb.max_hp, 400)
			comb.hp = comb.max_hp
	put(cyrus, near(boss, cyrus, 2))
	combat.current_combatant = combat.combatants.find(boss)
	combat.controller.set_controlled_combatant(boss)
	boss.skill_used_this_turn = false
	boss.secondary_used_this_turn = false
	# Where he stands: no walk to somebody worth more, so whom he goes for is known.
	combat.controller.movement = 0
	said.clear()
	await combat.ai_attack_sets(boss)
	await settle(4)
	var claws := said.filter(func(line): return "Claw" in line and "Erysichthon" in line).size()
	var chomps := said.filter(func(line): return "Chomp" in line and "Erysichthon" in line).size()
	log_line("    what he did: %s" % [said.filter(func(line): return "Erysichthon" in line and ("Claw" in line or "Chomp" in line))])
	ok(claws == 1 and chomps == 1, "one Claw and a Chomp", "%d / %d" % [claws, chomps])
	# Below half: a second set, at somebody else, springing at them from up to 6 tiles.
	game.queue_free()
	await settle()
	game = await open_fresh()
	boss = who("glutton")
	cyrus = who("cyrus")
	enfina = who("enfina")
	for comb in combat.combatants:
		comb.reaction_used = true
		if comb.side == 0:
			comb.max_hp = maxi(comb.max_hp, 400)
			comb.hp = comb.max_hp
	var most_hp: int = combat.get_effective_stat(boss, "max_hp")
	boss.hp = roundi(most_hp * 0.55)
	combat.lose_hp(boss, roundi(most_hp * 0.06))
	boss["uses"] = {"feast": 1}
	put(cyrus, near(boss, cyrus, 2))
	put(enfina, near(boss, enfina, 5))
	var from: Vector2i = boss.position
	combat.current_combatant = combat.combatants.find(boss)
	combat.controller.set_controlled_combatant(boss)
	boss.skill_used_this_turn = false
	boss.secondary_used_this_turn = false
	var cyrus_hp: int = cyrus.hp
	combat.controller.movement = 0
	var enfina_hp: int = enfina.hp
	said.clear()
	await combat.ai_attack_sets(boss)
	await settle(4)
	ok(cyrus.hp < cyrus_hp and enfina.hp < enfina_hp, "a set at each of two", "%d -> %d, %d -> %d" % [cyrus_hp, cyrus.hp, enfina_hp, enfina.hp])
	ok(heard("lunges at") or boss.position == from, "springing at the far one when there is room", "%s -> %s" % [from, boss.position])
	ok(not boss.has("set_reach") or int(boss.set_reach) == 0, "and the long reach gone again with the turn")
	game.queue_free()
	await settle()
	log_line("")


## In the designer's recording of 2026-12-11 he stood two turns still in the gap by the drain with his own Gnawers round his feet and
## Cyrus in plain sight ("erysichton stopped trrying to go to cyrus after a while"). The board as it was then: they are no wall to him
## (Combat "Over the small ones"), and he goes by the way there is, not into the dead end nearest Cyrus ("The way round").
func past_his_own():
	log_line("======== past his own Gnawers, and round to somebody ========")
	var game = await open_fresh()
	var boss := who("glutton")
	var cyrus := who("cyrus")
	for key in ["enfina", "alithia", "prometheus"]:
		var other := who(key)
		other.hp = 0
		combat.combatant_die(other)
	for tree in all_of("sacred_tree"):
		tree.alive = false
	await settle()
	boss.skill_list = ["claw", "chomp", "gate_devour"]
	boss.hp = 258
	combat.controller.move_speed = 4000.0
	for tile in [Vector2i(45, -16), Vector2i(48, -13), Vector2i(49, -11)]:
		for i in 2:
			var spawn := SpawnDefinition.new()
			spawn.combatant_key = "gnawer"
			spawn.side = 1
			spawn.level = 8
			var arrival: Dictionary = combat.create_combatant(CombatantDatabase.combatants["gnawer"], "gnawer", "", spawn)
			arrival["side"] = 1
			combat.add_mid_round(arrival, 1, tile)
	var gnawers := all_of("gnawer")
	ok(gnawers.size() == 6, "six Gnawers about him", "%s" % [gnawers.map(func(gnawer): return gnawer.position)])
	# The gap by the drain, as he stood in it.
	put(boss, Vector2i(46, -14))
	put(cyrus, Vector2i(54, -21))
	combat.controller.refresh_occupancy()
	var gnawer: Dictionary = gnawers[0]
	ok(combat.stands_over(boss, gnawer) and not combat.stands_over(gnawer, boss) and not combat.stands_over(boss, cyrus)
		and not combat.stands_over(cyrus, gnawer), "a Gnawer is no wall to him; he is to it, and Cyrus is to him")
	combat.put_condition(gnawer, load("res://data/conditions/crystallised.tres"), 3, "")
	ok(combat.stands_over(boss, gnawer), "nor is one that cannot move")
	gnawer.status_effects.clear()
	var way: Dictionary = combat._ai_way_to(boss, cyrus)
	ok(way.get(Vector2i(46, -14), 0) > 0 and way.values().has(0), "there is a way from there to Cyrus", "%d to walk" % way.get(Vector2i(46, -14), -1))
	# Played: wherever Cyrus goes, he comes, over them and not through them: each stays where it stood.
	var plays := 0
	var stood_over := 0
	var moved := 0
	var struck := 0
	var still := 0
	for spot in [Vector2i(54, -21), Vector2i(48, -23), Vector2i(43, -25), Vector2i(57, -14)]:
		cyrus.max_hp = 9000
		cyrus.hp = 9000
		cyrus.erase("drained")
		put(cyrus, combat._free_tile_for(cyrus, spot))
		var from: Vector2i = boss.position
		var gap: int = combat.rect_gap(combat.rect_of(boss), combat.rect_of(cyrus))
		var before: int = cyrus.hp
		var stand := {}
		for other in all_of("gnawer"):
			stand[other.id] = other.position
		await play_his_turn(boss, cyrus)
		moved += all_of("gnawer").filter(func(other): return stand.has(other.id) and stand[other.id] != other.position).size()
		stood_over += all_of("gnawer").filter(func(other): return combat.covers(boss, other.position)).size()
		var now: int = combat.rect_gap(combat.rect_of(boss), combat.rect_of(cyrus))
		plays += 1
		struck += int(cyrus.hp < before)
		still += int(cyrus.hp >= before and now >= gap)
		log_line("    Cyrus at %s: %s -> %s, %d tiles off, %d lost" % [cyrus.position, from, boss.position, now, before - cyrus.hp])
	ok(moved == 0, "and no Gnawer is moved by it", "%d moved, %d stood over" % [moved, stood_over])
	ok(still == 0 and struck >= 3, "he never stands and does nothing", "struck in %d of %d turns, %d with nothing done" % [struck, plays, still])
	await under_his_feet(boss, cyrus)
	game.queue_free()
	await settle()
	log_line("")


## Standing over them (the designer, 2026-12-11: "I was thinking he could just pass over them, similar to how he does for the barrels").
func under_his_feet(boss: Dictionary, cyrus: Dictionary):
	var gnawers := all_of("gnawer")
	var spot := Vector2i(-99999, -99999)
	for y in range(boss.position.y - 8, boss.position.y + 9):
		for x in range(boss.position.x - 8, boss.position.x + 9):
			var rect := Rect2i(Vector2i(x, y), Vector2i(4, 4))
			if spot.x == -99999 and combat.room_for(boss, rect.position) and combat.room_for(boss, rect.position + Vector2i(1, 0)) and not rect.grow(2).has_point(cyrus.position):
				var floor_under := true
				for tile in combat.tiles_of(boss, rect.position):
					floor_under = floor_under and not combat.controller.is_tile_blocking(tile, 0)
				if floor_under:
					spot = rect.position
	ok(spot.x != -99999, "open floor to stand on", "%s" % spot)
	if spot.x == -99999:
		return
	for i in gnawers.size():
		put(gnawers[i], spot + Vector2i(-6 - i, 12))
	var edge: Dictionary = gnawers[0]
	var deep: Dictionary = gnawers[1]
	put(boss, spot + Vector2i(0, 0))
	edge.position = spot
	deep.position = spot + Vector2i(1, 2)
	combat.controller.refresh_occupancy()
	ok(combat.room_for(boss, spot) and combat.room_for(boss, spot + Vector2i(1, 0)), "he stands over two of them, and can go on over them")
	combat.sync_zones()
	ok(edge.position == spot and deep.position == spot + Vector2i(1, 2), "  and they stay there")
	ok(is_same(combat.get_combatant_at(spot), boss) and combat.combatants_at(spot).size() == 2, "on their tile it is him first")
	# Aimed at: one of the two, or both.
	var gun: SkillDefinition = SkillDatabase.skills["gun"]
	var choices: Array = []
	for way in [Vector2i(-3, 0), Vector2i(0, -3), Vector2i(-3, -3), Vector2i(-4, 0), Vector2i(0, -4), Vector2i(-2, 0), Vector2i(0, -2)]:
		if choices.is_empty() and combat.room_for(cyrus, spot + way):
			put(cyrus, spot + way)
			choices = combat.choices_at(cyrus, gun, spot)
	ok(choices.size() == 2, "a shot at that tile asks which of them", "%s" % [choices.map(func(choice): return choice.name)])
	var caught: Array = combat.get_targets_in_tiles([spot + Vector2i(1, 2)], cyrus, false)
	ok(caught.size() == 2, "and a blast on one's tile catches both", "%s" % [caught.map(func(one): return one.name)])
	# Their own walk: out from under him, or through, never to stop there.
	put(cyrus, spot + Vector2i(6, 1))
	combat.current_combatant = combat.combatants.find(deep)
	combat.controller.set_controlled_combatant(deep)
	var reach: Dictionary = combat.controller.get_reachable_tiles(deep.position, deep.movement_class, 7, deep)
	ok(reach.keys().any(func(tile): return not combat.covers(boss, tile)), "from under his middle it walks out", "%d tiles" % reach.size())
	ok(reach.keys().all(func(tile): return tile == deep.position or not combat.covers(boss, tile)), "  and stops nowhere else under him")
	var outside: Vector2i = spot + Vector2i(-1, 1)
	put(edge, outside)
	var across: Dictionary = combat.controller.get_reachable_tiles(outside, edge.movement_class, 5, edge)
	ok(across.has(spot + Vector2i(4, 1)), "one beside him runs through between his feet to the other side", "%s" % [across.keys().filter(func(tile): return tile.y == outside.y)])
	ok(not combat.room_for(edge, spot + Vector2i(0, 1)), "and is never put down under him")
	# Shoved: he goes over them, and one of them under him comes out of it on its own.
	put(edge, spot + Vector2i(4, 1))
	var shoved: Dictionary = combat._shoved_to(boss, Vector2i(1, 0), 1)
	ok(shoved.to == spot + Vector2i(1, 0) and shoved.into.is_empty(), "a shove carries him over them", "%s" % [shoved])
	# Come to be on the other side while under him, it can still get out.
	deep.side = 0
	ok(combat.controller.get_reachable_tiles(deep.position, deep.movement_class, 7, deep).size() > 1, "one that changes sides under him can still get out")
	deep.side = 1


## Plays his turn after `player`'s.
func play_his_turn(boss: Dictionary, player: Dictionary):
	var p: int = combat.combatants.find(player)
	combat.turn_queue = [p, combat.combatants.find(boss), p]
	combat.turn = 0
	combat.current_combatant = p
	await combat.advance_turn()
	await settle(4)


## A fresh fight with nobody able to react and the party sturdy, none of it near him.
func ready_to_read() -> Array:
	var game = await open_fresh()
	var boss := who("glutton")
	for comb in combat.combatants:
		comb.reaction_used = true
		if comb.side == 0:
			comb.max_hp = maxi(comb.max_hp, 400)
			comb.hp = comb.max_hp
	return [game, boss, who("cyrus"), who("enfina"), who("alithia"), who("prometheus")]


## Reading him (Combat "A turn of several blows, read"; the designer's recordings of 2026-12-10): what Alithia reads is the turn he
## will play, all his blows of it or a Feast on everybody; he is held to it while somebody stands where it lands, and goes for whoever
## he can reach once nobody does - never again at empty ground with two of them beside him.
func readings():
	log_line("======== reading him ========")
	var set_up := await ready_to_read()
	var game = set_up[0]
	var boss: Dictionary = set_up[1]
	var cyrus: Dictionary = set_up[2]
	var enfina: Dictionary = set_up[3]
	var alithia: Dictionary = set_up[4]
	var prometheus: Dictionary = set_up[5]
	var most: int = combat.get_effective_stat(boss, "max_hp")
	# One of them beside him, and it happens as read.
	for other in [cyrus, enfina, prometheus]:
		put(other, far_from(boss, other))
	put(alithia, near(boss, alithia, 1))
	combat.read_intent(alithia, boss)
	var text: String = combat.intent_text(boss)
	log_line("    read: %s" % text)
	ok(text.begins_with("Claw and Chomp on Alithia"), "both his blows are read, and whom they go at", text)
	var alithia_hp: int = alithia.hp
	said.clear()
	await play_his_turn(boss, cyrus)
	ok(blows_at("Claw", "Alithia") == 1 and blows_at("Chomp", "Alithia") == 1 and alithia.hp < alithia_hp, "and both land on her", "%s" % [his_lines()])
	ok(not heard("change the future") and not heard("hit nothing"), "  nothing changed", "%s" % [his_lines()])
	ok(not boss.has("intent") and not boss.has("reading") and not boss.has("acting_foreseen"), "  and the reading is spent")
	# She steps away, and Cyrus and Enfina are beside him: he goes for them, not for where she was.
	put(alithia, near(boss, alithia, 1))
	combat.read_intent(alithia, boss)
	var marks: Array = boss.intent.tiles.duplicate()
	put(cyrus, near(boss, cyrus, 1))
	put(enfina, near(boss, enfina, 1))
	var left: Vector2i = alithia.position
	put(alithia, far_from(boss, alithia))
	ok(marks.has(left) and combat.foreseen_victims(boss).is_empty(), "she steps off the marks, with Cyrus and Enfina beside him")
	var from: Vector2i = boss.position
	var hp := [cyrus.hp, enfina.hp, alithia.hp]
	said.clear()
	await play_his_turn(boss, prometheus)
	ok(heard("change the future") and heard("and [color=red]Erysichthon[/color] is forced"), "the future is changed, and he is named alone",
		"%s" % [said.filter(func(line): return "future" in line)])
	ok(cyrus.hp < hp[0] or enfina.hp < hp[1] or alithia.hp < hp[2], "and he hits somebody he can reach", "%s" % [his_lines()])
	ok(not heard("hit nothing") and not heard("too far"), "  not the ground where she was", "%s" % [his_lines()])
	log_line("    stood at %s, now %s: %s" % [from, boss.position, his_lines()])
	# Read as walking somewhere, and by then that tile is one he would be standing over.
	game.queue_free()
	await settle()
	set_up = await ready_to_read()
	game = set_up[0]
	boss = set_up[1]
	cyrus = set_up[2]
	enfina = set_up[3]
	alithia = set_up[4]
	prometheus = set_up[5]
	put(enfina, near(boss, enfina, 1))
	put(cyrus, far_from(boss, cyrus))
	boss["intent"] = {"skill": "claw", "tile": boss.position, "aim": boss.position + Vector2i(1, 1), "tiles": [boss.position + Vector2i(1, 1)],
		"target": alithia.id, "read_by": "Alithia", "reader_id": alithia.id,
		"blows": [{"key": "claw", "aim": boss.position + Vector2i(1, 1), "target": alithia.id, "set": 0},
			{"key": "chomp", "aim": boss.position + Vector2i(1, 1), "target": alithia.id, "set": 0}]}
	put(alithia, far_from(boss, alithia))
	said.clear()
	var enfina_hp: int = enfina.hp
	var others := [cyrus.hp, alithia.hp, prometheus.hp]
	await play_his_turn(boss, cyrus)
	ok(not heard("too far") and not heard("hit nothing") and (enfina.hp < enfina_hp or cyrus.hp < others[0] or alithia.hp < others[1] or prometheus.hp < others[2]),
		"a mark he is standing over by then is no blow at nothing either", "%s" % [his_lines()])
	# Nobody in reach when read, and somebody beside him by his turn: he does not walk away from them.
	for comb in [cyrus, enfina, alithia, prometheus]:
		put(comb, far_from(boss, comb))
	boss.status_effects.clear()
	var intent := {"skill": "", "tile": boss.position, "aim": boss.position, "tiles": [], "target": cyrus.id, "read_by": "Alithia", "reader_id": alithia.id}
	boss["intent"] = intent
	put(enfina, near(boss, enfina, 1))
	enfina_hp = enfina.hp
	said.clear()
	await play_his_turn(boss, cyrus)
	ok(said.any(func(line): return "Claw" in line) and heard("change the future"), "read as closing in, with somebody beside him by then: he hits them",
		"%s" % [his_lines()])
	# Famished: Feast, and everybody it will catch said and marked.
	most = combat.get_effective_stat(boss, "max_hp")
	boss.hp = roundi(most * 0.55)
	combat.lose_hp(boss, roundi(most * 0.06))
	ok(boss.phase_name == "Famished", "Famished")
	combat.read_intent(alithia, boss)
	text = combat.intent_text(boss)
	log_line("    read: %s" % text)
	ok(text.begins_with("Feast on") and ["Cyrus", "Enfina", "Alithia", "Prometheus"].all(func(name): return name in text) and text.ends_with("from where they stand"),
		"a Feast is read on all four of them, from where he stands", text)
	ok(combat.foreseen_victims(boss).size() == 4 and combat.intent_marks()[0].tiles.size() == 4, "  all four marked",
		"%d, %s" % [combat.foreseen_victims(boss).size(), combat.intent_marks()[0].tiles])
	put(cyrus, far_from(boss, cyrus, 12))
	ok(combat.intent_marks()[0].tiles.has(cyrus.position), "  wherever they have gone since", "%s" % [cyrus.position])
	var before := [cyrus.hp, enfina.hp, alithia.hp, prometheus.hp]
	said.clear()
	await play_his_turn(boss, cyrus)
	ok(cyrus.hp < before[0] and enfina.hp < before[1] and alithia.hp < before[2] and prometheus.hp < before[3], "and it lands on all four", "%s" % [his_lines()])
	ok(not heard("change the future"), "  as it was read")
	# Feast spent: two sets, and whom each goes at.
	put(cyrus, near(boss, cyrus, 2))
	put(enfina, near(boss, enfina, 5))
	for tree in all_of("sacred_tree"):
		tree.alive = false
	combat.read_intent(alithia, boss)
	text = combat.intent_text(boss)
	log_line("    read: %s" % text)
	ok(text.count("Claw and Chomp on") == 2 and ", then " in text, "past it, both his sets and whom each goes at", text)
	# Read as blows, and by his turn there is Feast to be had.
	boss.erase("intent")
	boss["uses"] = {}
	var reading := {"skill": "claw", "tile": boss.position, "aim": cyrus.position, "tiles": [cyrus.position], "target": cyrus.id, "read_by": "Alithia",
		"reader_id": alithia.id, "blows": [{"key": "claw", "aim": cyrus.position, "target": cyrus.id, "set": 0}]}
	boss["intent"] = reading
	said.clear()
	await play_his_turn(boss, cyrus)
	ok(heard("change the future") and said.any(func(line): return "Feast" in line), "read as blows, and Famished by his turn: the future changed, and he Feasts",
		"%s" % [his_lines()])
	# His turn on the HUD is his: the face beside his moves.
	combat.game_ui.show_combatant_status_main(boss)
	ok(combat.game_ui.get_node("Actions/StatusIcon/Layout/Name").text == boss.name, "on his turn the face beside his moves is his",
		combat.game_ui.get_node("Actions/StatusIcon/Layout/Name").text)
	game.queue_free()
	await settle()
	log_line("")


func his_lines() -> Array:
	return said.filter(func(line): return "Erysichthon" in line)


func blows_at(move: String, whom: String) -> int:
	return said.filter(func(line): return "used %s on" % move in line and whom in line).size()


## Open ground at least `gap` tiles from `boss` with room for `comb`, as far as there is.
func far_from(boss: Dictionary, comb: Dictionary, gap: int = 14) -> Vector2i:
	var rect: Rect2i = combat.rect_of(boss)
	var best := comb.position as Vector2i
	var most := -1
	for y in range(rect.position.y - 25, rect.end.y + 25):
		for x in range(rect.position.x - 25, rect.end.x + 25):
			var tile := Vector2i(x, y)
			var away: int = combat.rect_gap(rect, Rect2i(tile, Vector2i.ONE))
			if away <= most or away > gap + 10 or not combat.room_for(comb, tile) or not combat.get_combatant_at(tile).is_empty():
				continue
			most = away
			best = tile
	return best


## Feast on somebody badly hurt (the designer, 2026-12-10: "She had 14 hp, feast reduced it to 7 only and just consumed her"): a blow
## that would fell them fells them; only whoever it would leave standing is swallowed. Chomp as it was. And it breaks no barrel.
func feast_fells():
	log_line("======== Feast on somebody badly hurt ========")
	var set_up := await ready_to_read()
	var game = set_up[0]
	var boss: Dictionary = set_up[1]
	var enfina: Dictionary = set_up[3]
	var alithia: Dictionary = set_up[4]
	var feast_skill: SkillDefinition = SkillDatabase.skills["feast"]
	var chomp: SkillDefinition = SkillDatabase.skills["chomp"]
	enfina.max_hp = 146
	enfina.hp = 14
	ok(combat._swallowing_effect(boss, enfina, feast_skill) == null, "Enfina at 14 of 146: Feast would finish her, so it does not swallow her",
		"%d damage" % int(combat.predict_hit(boss, enfina, feast_skill).damage))
	ok(combat._swallowing_effect(boss, enfina, chomp) != null, "  a Chomp still does")
	alithia.max_hp = 1000
	alithia.hp = 200
	ok(combat._swallowing_effect(boss, alithia, feast_skill) != null, "somebody under a quarter it would leave standing is swallowed")
	# Over barrels, if the map has any he can stand over.
	var barrels: Array = combat.breakable_tiles().keys()
	var over := Vector2i(-99999, -99999)
	for barrel in barrels:
		over = barrel
		break
	var health: int = combat.tile_health_of(over) if over.x != -99999 else 0
	if over.x != -99999:
		put(boss, over)
	boss.skill_list.append("feast")
	combat.current_combatant = combat.combatants.find(boss)
	combat.controller.set_controlled_combatant(boss)
	boss.skill_used_this_turn = false
	said.clear()
	await combat.use_skill("feast", boss, boss.position, false)
	await settle(4)
	ok(not enfina.alive and not combat.is_inside(enfina) and not heard("opens wide for [color=yellow]Enfina"), "and she falls, where she stood",
		"%d, %s" % [enfina.hp, said.filter(func(line): return "Enfina" in line)])
	ok(combat.is_inside(alithia) and alithia.alive, "Alithia swallowed, alive")
	ok(over.x == -99999 or (combat.is_breakable_tile(over) and combat.tile_health_of(over) == health), "the barrel under him untouched",
		"%s %d" % [over, health])
	ok(not heard("on [color=red]Barrel"), "  and not in the log")
	# Immune to fire: no line each turn about 0 damage from it.
	said.clear()
	combat.tick_condition_damage(boss, load("res://data/conditions/burn.tres"), 20.0)
	ok(not heard("took"), "a Burn that does him nothing is not in the log every turn", "%s" % [said])
	game.queue_free()
	await settle()
	log_line("")


## His last lunge (Combat "A last lunge"; the designer, 2026-12-07: "When it reaches 10% hp, it lunges onto the closest ally, and
## that ally has to do a quick time event"): once, at a tenth of his health, right beside the nearest of the party; the quick time
## failed, two Chomps that land; done, nothing lands, Enfina answers with two Greatsword Attacks, Cyrus with a Rapier and a leap of
## five tiles away from him - stopped by a wall, over a barrel, up on a barrel at the fifth, short of somebody standing there.
func last_lunge():
	log_line("======== his last lunge ========")
	var quick = get_node("/root/QuickTime")
	# Failed: bitten twice.
	var game = await open_fresh()
	var boss := ready_for_a_lunge("alithia")
	var alithia := who("alithia")
	ok(combat.lunge_target(boss) == alithia, "Alithia nearest him", "%s" % combat.lunge_target(boss).get("name", "nobody"))
	quick.answer = 0
	var alithia_hp: int = alithia.hp
	combat.lose_hp(boss, 20)
	ok(boss.get("lunge_due", false), "a tenth of his health: his last lunge is due", "%d / %d" % [boss.hp, boss.max_hp])
	await combat._lunge_if_due()
	await settle()
	var lunge: Dictionary = combat.last_lunge
	ok(lunge.get("on", -1) == alithia.id and not lunge.get("dodged", true) and heard("lunges at"), "onto her, and the quick time failed",
		"%s" % lunge)
	# The designer, 2026-12-07: "for erysichton for now play the growl sfx before it lunges forward".
	var growl: AudioStream = CombatantDatabase.combatants.glutton.last_lunge_sound
	ok(lunge.get("sounded", false) and growl != null and growl.resource_path.ends_with("erysichthon_growl.wav"),
		"  he growls before he springs", "%s" % [growl.resource_path if growl != null else "no sound"])
	var about: Array = combat.quick_time_focus(alithia, [boss])
	ok(about.size() == 2 and about[0] == combat.sprite_point(alithia) + combat.drawing_offset(alithia),
		"  and the quick time is told who it is about, her first", "%s" % [about])
	ok(combat.rect_gap(combat.rect_of(boss), combat.rect_of(alithia)) == 1 and not lunge.has("sprang_back"), "  he springs right beside her",
		"%s, %s" % [boss.position, alithia.position])
	var bites: Array = lunge.get("blows", []).filter(func(blow): return blow.skill == "chomp" and blow.by == boss.id and blow.on == alithia.id)
	ok(bites.size() == 2 and lunge.get("blows", []).size() == 2 and alithia.hp < alithia_hp and heard("The hunger is unavoidable"),
		"  two Chomps, and they land", "%d -> %d, %s" % [alithia_hp, alithia.hp, lunge.get("blows", [])])
	boss.hp = 2000
	combat.lose_hp(boss, 1700)
	ok(not boss.has("lunge_due"), "  once a fight: low again, no second lunge")
	game.queue_free()
	await settle()

	# Already beside her: he springs back and in again where he stands, provoking nothing (the designer, 2026-12-07: "when he does
	# his last ditch lunge and is already next to his target, have him jump back and then forth again, without provoking any
	# reactions").
	game = await open_fresh()
	boss = ready_for_a_lunge("alithia")
	alithia = who("alithia")
	put(alithia, near(boss, alithia, 1))
	var standing: Vector2i = boss.position
	# Seen, so the hop itself is played.
	MoveFeel.plays_headless = true
	for comb in combat.combatants:
		comb.reaction_used = false
	quick.answer = 1
	combat.lose_hp(boss, 20)
	await combat._lunge_if_due()
	await settle()
	MoveFeel.plays_headless = false
	lunge = combat.last_lunge
	ok(lunge.get("on", -1) == alithia.id and float(lunge.get("sprang_back", 0.0)) > 0.0 and heard("lunges at"),
		"already beside her: he springs back and in again", "%s" % lunge)
	ok(boss.position == standing and combat.rect_gap(combat.rect_of(boss), combat.rect_of(alithia)) == 1,
		"  where he stood, still beside her", "%s, was %s" % [boss.position, standing])
	ok(boss.sprite.position.is_equal_approx(combat.sprite_point(boss)), "  and drawn back where he stands", "%s, %s" % [boss.sprite.position,
		combat.sprite_point(boss)])
	var reacted: Array = combat.combatants.filter(func(comb): return comb.get("side", 1) == 0 and comb.get("reaction_used", false))
	ok(reacted.is_empty() and lunge.get("blows", []).is_empty(), "  provoking nothing: nobody's reaction spent, no blow",
		"%s" % [reacted.map(func(comb): return comb.name)])
	game.queue_free()
	await settle()

	# Done, by Enfina: nothing lands, and two Greatsword Attacks back.
	game = await open_fresh()
	boss = ready_for_a_lunge("enfina")
	var enfina := who("enfina")
	quick.answer = 1
	var enfina_hp: int = enfina.hp
	combat.lose_hp(boss, 20)
	await combat._lunge_if_due()
	await settle()
	lunge = combat.last_lunge
	var swings: Array = lunge.get("blows", []).filter(func(blow): return blow.skill == "greatsword_attack" and blow.by == enfina.id and blow.on == boss.id)
	ok(lunge.get("on", -1) == enfina.id and lunge.get("dodged", false) and heard("slips the jaws"), "onto Enfina, and the quick time done",
		"%s" % lunge)
	ok(enfina.hp == enfina_hp and swings.size() == 2 and lunge.get("blows", []).size() == 2, "  nothing lands on her, and she swings twice",
		"%d -> %d, %s" % [enfina_hp, enfina.hp, lunge.get("blows", [])])
	ok(not lunge.has("leapt_to"), "  and stays where she is")
	game.queue_free()
	await settle()

	# Done, by Cyrus: a Rapier back, and a leap of five tiles away from him.
	game = await open_fresh()
	boss = ready_for_a_lunge("cyrus")
	var cyrus := who("cyrus")
	quick.answer = 1
	var cyrus_hp: int = cyrus.hp
	combat.lose_hp(boss, 20)
	await combat._lunge_if_due()
	await settle()
	lunge = combat.last_lunge
	var thrusts: Array = lunge.get("blows", []).filter(func(blow): return blow.skill == "rapier" and blow.by == cyrus.id and blow.on == boss.id)
	ok(lunge.get("on", -1) == cyrus.id and lunge.get("dodged", false) and cyrus.hp == cyrus_hp and thrusts.size() == 1
		and lunge.get("blows", []).size() == 1, "onto Cyrus, the quick time done: nothing lands, one Rapier back", "%s" % lunge)
	var gap: int = combat.rect_gap(combat.rect_of(boss), combat.rect_of(cyrus))
	ok(heard("manages to riposte and leap out of danger!"), "  and the log says so")
	ok(lunge.has("leapt_to") and cyrus.position == lunge.get("leapt_to") and gap > 1 and gap <= 1 + 5 * 2, "  and he leaps clear",
		"%s, %d tiles from him" % [cyrus.position, gap])
	# The leap's own rules, on ground painted for it.
	var lane := leap_lane(boss, cyrus)
	ok(not lane.is_empty(), "  room beside him for a lane of five", "%s" % [lane])
	if not lane.is_empty():
		var from: Vector2i = lane[0]
		var way: Vector2i = lane[1]
		for i in 6:
			paint(from + way * i, StagePainter.FLOOR_ODD)
		combat.controller.update_points_weight()
		var landed: Vector2i = await leap_from(cyrus, boss, from)
		ok(landed == from + way * 5 and not cyrus.get("up", false), "  open ground: all five tiles", "%s" % cyrus.position)
		paint(from + way * 3, StagePainter.WALL)
		combat.controller.update_points_weight()
		landed = await leap_from(cyrus, boss, from)
		ok(landed == from + way * 2, "  a wall at the third: he stops before it", "%s" % cyrus.position)
		paint(from + way * 3, StagePainter.FLOOR_ODD)
		paint(from + way * 2, StagePainter.BARREL)
		combat.controller.update_points_weight()
		landed = await leap_from(cyrus, boss, from)
		ok(combat.is_high(from + way * 2) and landed == from + way * 5 and not cyrus.get("up", false),
			"  a barrel at the second: over it, all five", "%s" % cyrus.position)
		paint(from + way * 5, StagePainter.BARREL)
		combat.controller.update_points_weight()
		landed = await leap_from(cyrus, boss, from)
		ok(landed == from + way * 5 and cyrus.get("up", false), "  a barrel at the fifth: he stands on it",
			"%s, up %s" % [cyrus.position, cyrus.get("up", false)])
		ok(combat.controller._height_pathing(0, cyrus), "    and walks off it as anybody up there does (the heights rules)")
		combat.controller.refresh_occupancy()
		ok(cyrus.get("up", false), "    kept up by the board", "climbs anywhere: %s" % combat.climbs_anywhere(cyrus))
		paint(from + way * 5, StagePainter.FLOOR_ODD)
		combat.controller.update_points_weight()
		var alithia_too := who("alithia")
		put(alithia_too, from + way * 5)
		landed = await leap_from(cyrus, boss, from)
		ok(landed == from + way * 4, "  somebody at the fifth: he comes down at the fourth", "%s" % cyrus.position)
	quick.answer = -1
	game.queue_free()
	await settle()
	log_line("")


## A fight ready for his last lunge: the party hale and out of his reach, `nearest_key` three tiles from him and everybody else
## further; his health a little over a tenth of a most big enough that no answer fells him. Him.
func ready_for_a_lunge(nearest_key: String) -> Dictionary:
	var boss := who("glutton")
	for comb in combat.combatants:
		comb.reaction_used = true
		if comb.get("side", 1) == 0 and not comb.has("object"):
			comb.max_hp = maxi(comb.max_hp, 400)
			comb.hp = comb.max_hp
	var nearest := who(nearest_key)
	put(nearest, near(boss, nearest, 3))
	var gap := 7
	for comb in combat.combatants.duplicate():
		if comb.get("side", 1) != 0 or comb.has("object") or not comb.alive or comb == nearest:
			continue
		var tile := near(boss, comb, gap)
		if tile.x != -99999:
			put(comb, tile)
		gap += 1
	boss.max_hp = 5000
	boss.hp = 510
	said.clear()
	return boss


## A way out of `boss` with `cyrus` beside it and five tiles past him on the map, nobody on them: [beside, way], or [].
func leap_lane(boss: Dictionary, cyrus: Dictionary) -> Array:
	var rect: Rect2i = combat.rect_of(boss)
	var starts := {
		Vector2i.RIGHT: Vector2i(rect.end.x, rect.position.y),
		Vector2i.LEFT: Vector2i(rect.position.x - 1, rect.position.y),
		Vector2i.DOWN: Vector2i(rect.position.x, rect.end.y),
		Vector2i.UP: Vector2i(rect.position.x, rect.position.y - 1),
	}
	for way in starts:
		var from: Vector2i = starts[way]
		var fine := true
		for i in 6:
			var tile: Vector2i = from + way * i
			var there: Dictionary = combat.get_combatant_at(tile)
			if not combat.controller.is_in_bounds(tile) or not (there.is_empty() or there == cyrus):
				fine = false
				break
		if fine:
			return [from, way]
	return []


## Cyrus put back on `from`, down on the ground, and leaping clear of `boss`: where he landed.
func leap_from(cyrus: Dictionary, boss: Dictionary, from: Vector2i) -> Vector2i:
	cyrus["up"] = false
	put(cyrus, from)
	await combat.leap_clear(cyrus, boss, 5)
	return cyrus.position


## `tile` painted with the TileSet's `atlas` (StagePainter), read as the map reads it.
func paint(tile: Vector2i, atlas: Vector2i):
	combat.controller.tile_map.set_cell(0, tile, 0, atlas)
	combat.controller.retile(tile)
	combat._breakables_read = false


func real_wait(seconds: float):
	await get_tree().create_timer(seconds, true, false, true).timeout


## His placeholders until his artist draws him (the designer, 2026-12-05: "Sure let's try all of this"; MoveFeel "Erysichthon,
## until he is drawn", CombatantSprite "A body that lives a little"). Only to look at: here, that each is made when it should be.
func his_looks():
	log_line("======== how he looks, until he is drawn ========")
	ok(SkillDatabase.skills["claw"].impact_look == SkillDefinition.ImpactLook.RAKE
		and SkillDatabase.skills["chomp"].impact_look == SkillDefinition.ImpactLook.JAWS
		and SkillDatabase.skills["feast"].projectile_style == SkillDefinition.ProjectileStyle.SHADOWS
		and SkillDatabase.skills["gate_devour"].projectile_look == SkillDefinition.ProjectileLook.TONGUE,
		"Claw rakes, Chomp's jaws, Feast's shadows, Gate Devour's tongue")
	MoveFeel.plays_headless = true
	Projectile.plays_headless = true
	MoveFeel.felt.clear()
	var game = await open_fresh()
	var boss := who("glutton")
	var cyrus := who("cyrus")
	var sprite: CombatantSprite = boss.sprite
	for comb in combat.combatants:
		comb.reaction_used = true
	ok(sprite.placeholder_life and not sprite.glowing_eyes.is_empty() and sprite.eyes_glow() == 0, "a body that lives a little, its eyes dark")
	var drawn: Node2D = sprite._drawn()
	await real_wait(0.6)
	ok(not drawn.scale.is_equal_approx(sprite._rest_scale), "he breathes", "%s against %s" % [drawn.scale, sprite._rest_scale])
	# Claw, twice: the second rakes back the other way, and each leans into it and draws its thread.
	put(cyrus, near(boss, cyrus, 2))
	cyrus.max_hp = maxi(cyrus.max_hp, 400)
	cyrus.hp = cyrus.max_hp
	await combat.use_skill("claw", boss, cyrus.position, false)
	await settle()
	var first_way: bool = MoveFeel._raked.get(boss.id, false)
	boss.skill_used_this_turn = false
	await combat.use_skill("claw", boss, cyrus.position, false)
	await settle()
	ok(int(MoveFeel.felt.get(&"raked", 0)) == 2 and MoveFeel._raked.get(boss.id, false) != first_way, "two rakes, the second the other way")
	ok(int(MoveFeel.felt.get(&"leaned", 0)) >= 2, "leaning into each", "%d" % int(MoveFeel.felt.get(&"leaned", 0)))
	ok(int(MoveFeel.felt.get(&"threaded", 0)) >= 2 and combat.controller._devoured_flash.has(cyrus.id),
		"what Vitality Devour takes comes in on a thread, the end of his bar flashing", "%d" % int(MoveFeel.felt.get(&"threaded", 0)))
	boss.skill_used_this_turn = false
	await combat.use_skill("chomp", boss, cyrus.position, false)
	await settle()
	ok(int(MoveFeel.felt.get(&"bitten", 0)) == 1 and int(MoveFeel.felt.get(&"essence", 0)) == 1, "Chomp: jaws, and his main stat flying in")
	# Swallowed whole: gulped, he swells; a squash after it springs back to his swollen size. Staggered: heaved up, reeling.
	cyrus.hp = maxi(int(combat.get_effective_stat(cyrus, "max_hp") * 0.2), 1)
	boss.skill_used_this_turn = false
	await combat.use_skill("chomp", boss, cyrus.position, false)
	await settle()
	ok(combat.is_inside(cyrus) and int(MoveFeel.felt.get(&"gulped", 0)) == 1, "swallowed: gulped")
	sprite.squash(Vector2.DOWN)
	await real_wait(0.6)
	ok(sprite._rest_scale.x > 1.0 and drawn.scale.x > 1.0 + (sprite._rest_scale.x - 1.0) * 0.5,
		"a squash springs back to his swollen size, not his own", "%s, resting at %s" % [drawn.scale, sprite._rest_scale])
	combat.current_combatant = combat.combatants.find(who("alithia"))
	combat.add_stagger(boss, 500.0, "a test")
	await settle()
	ok(not combat.is_inside(cyrus) and int(MoveFeel.felt.get(&"heaved", 0)) == 1, "staggered: heaved back up")
	ok(sprite.reeling, "reeling, he tilts and wobbles")
	await real_wait(0.6)
	ok(not is_zero_approx(drawn.rotation), "tilted", "%s" % drawn.rotation)
	combat._reeling_ends_for(who("alithia"))
	await settle()
	ok(not sprite.reeling, "steadied, he stops")
	# Gate Devour: the tongue, and the spell's shards.
	var caster := who("prometheus")
	var spell_key := ""
	for key in combat.spell_skills_of(caster):
		if Combat.is_spell(SkillDatabase.skills[key]) and not ItemDatabase.is_item(key):
			spell_key = key
			break
	if spell_key != "":
		put(caster, near(boss, caster, 3))
		boss.reaction_used = false
		boss.erase("reactions_spent")
		caster.stats[Stats.stat_key(combat.scaling_stat_of(caster, SkillDatabase.skills[spell_key]))] = 1
		await combat._react_to_casting(caster, spell_key, SkillDatabase.skills[spell_key])
		await settle()
		ok(int(MoveFeel.felt.get(&"spell_devoured", 0)) == 1, "Gate Devour: the spell cracks and goes into him")
	# Phases: the screen dims and his eyes glow, brighter at the second.
	var most_hp: int = combat.get_effective_stat(boss, "max_hp")
	boss.hp = roundi(most_hp * 0.55)
	combat.lose_hp(boss, roundi(most_hp * 0.06))
	ok(boss.phase_name == "Famished" and sprite.eyes_glow() == 1 and int(MoveFeel.felt.get(&"phase", 0)) == 1, "Famished: the screen dims, his eyes glow")
	# Feast: the shadows crawl first, and only then does it land - all of it at once, the world slowed as it does.
	var party: Array = combat.combatants.filter(func(comb): return comb.alive and comb.side == 0 and not combat.is_inside(comb))
	for member in party:
		member.max_hp = maxi(member.max_hp, 400)
		member.hp = member.max_hp
	combat.current_combatant = combat.combatants.find(boss)
	combat.controller.set_controlled_combatant(boss)
	boss.skill_used_this_turn = false
	boss.secondary_used_this_turn = false
	var began := Time.get_ticks_msec()
	var landed := []
	var slowed := [false]
	var tally = func(event: String, data: Dictionary):
		if event == "damage" and data.get("target") is Dictionary and data.target.get("side", -1) == 0:
			landed.append(Time.get_ticks_msec() - began)
			slowed[0] = slowed[0] or combat._slowed > 0
	combat.metric.connect(tally)
	await combat.use_skill("feast", boss, boss.position, false)
	await settle()
	combat.metric.disconnect(tally)
	ok(int(MoveFeel.felt.get(&"feasted", 0)) == 1, "Feast: shadows crawl to them")
	ok(not landed.is_empty() and landed.min() >= int(MoveFeel.FEAST_CRAWL_SECONDS * 1000.0 * 0.9),
		"nothing lands until they arrive", "%s ms" % [landed])
	ok(not landed.is_empty() and landed.max() - landed.min() < 200, "then on everybody at once", "%s ms" % [landed])
	ok(slowed[0], "the world slowed a beat as they bite")
	boss.hp = roundi(most_hp * 0.3)
	combat.lose_hp(boss, roundi(most_hp * 0.06))
	ok(boss.phase_name == "Insatiable" and sprite.eyes_glow() == 2, "Insatiable: brighter still", "%d" % sprite.eyes_glow())
	MoveFeel.plays_headless = false
	Projectile.plays_headless = false
	game.queue_free()
	await settle()
	log_line("")


## Torn open by the blow that fells him (the Evergrove pass, 2026-12-17). His belly_torn animation (CombatantSprite.double_over; its
## slot is in his own frames) plays though his swollen frames are on him as it tears - it was looked for in those alone - and once he
## is down nothing stands him back up: doubling over left him to be stood up and idle at the end of whatever animation came next, and
## the one he fell by, a death of his own or "dead", was that. Frames made here stand in for the artist's.
func torn_as_he_falls():
	log_line("======== torn open by the blow that fells him ========")
	var game = await open_fresh()
	var boss := who("glutton")
	var cyrus := who("cyrus")
	for comb in combat.combatants:
		comb.reaction_used = true
	var sprite: CombatantSprite = boss.sprite
	var animated: AnimatedSprite2D = sprite._animated
	if animated == null:
		ok(false, "his figure is animated")
		game.queue_free()
		await settle()
		log_line("")
		return
	var own := _made_frames([["idle", true, 2], ["belly_torn", false, 5], ["devoured_whole", false, 5], ["dead", false, 3]])
	var swollen := _made_frames([["idle", true, 2]])
	animated.sprite_frames = own
	sprite._own_frames = own
	animated.play(&"idle")
	boss["belly_frames"] = swollen
	var definition: CombatantDefinition = CombatantDatabase.combatants["glutton"]
	var death_was: String = definition.death_animation
	definition.death_animation = "devoured_whole"
	MoveFeel.plays_headless = true
	combat.drain_health(boss, cyrus, 10, 0.25)
	ok(combat.belly_open(boss) and animated.sprite_frames == swollen, "something in his belly: drawn swollen")
	# Where his belly is, to aim the blow at.
	combat._aimed_tile = boss.position + Vector2i(0, 2)
	for mark in combat.part_marks():
		if mark.id == boss.id and mark.name == boss.parts[int(boss.belly.index)].name and not mark.tiles.is_empty():
			combat._aimed_tile = mark.tiles[0]
	# The felling blow tears it, in do_damage's order: his health, then the part it was aimed at, then his fall.
	var doubled: int = sprite.doubled_over
	boss.hp = 0
	combat._hit_part(boss, 99, cyrus)
	combat._aimed_tile = null
	ok(not combat.belly_open(boss) and sprite.doubled_over == doubled + 1, "the blow that fells him tears his belly open")
	ok(animated.sprite_frames == own and animated.animation == &"belly_torn",
		"  and he doubles over in his own frames' belly_torn, though the swollen ones were on him", "%s" % animated.animation)
	combat.combatant_die(boss)
	ok(sprite.pose_playing() and animated.animation == &"devoured_whole", "he falls by his own death at once", "%s" % animated.animation)
	ok(not animated.animation_finished.is_connected(sprite.play_idle), "  nothing left waiting to stand him up as it ends")
	var waited := 0.0
	while (sprite.pose_playing() or sprite.modulate.a >= 0.5) and waited < 8.0:
		await real_wait(0.1)
		waited += 0.1
	ok(animated.animation == &"devoured_whole" and not animated.is_playing() and animated.frame == own.get_frame_count(&"devoured_whole") - 1,
		"  and stays down on its last frame, not stood up and idle", "%s, frame %d, playing %s" % [animated.animation, animated.frame, animated.is_playing()])
	ok(sprite.modulate.a < 0.5, "  dimmed as the fallen are", "%s" % sprite.modulate.a)
	# Up again (as a guard is woken), doubled over, and felled in the middle of it by a "dead" of his own: down he stays.
	sprite.set_alive()
	sprite.double_over()
	ok(animated.animation == &"belly_torn", "stood up and doubled over again")
	sprite.set_dead()
	waited = 0.0
	while animated.is_playing() and waited < 4.0:
		await real_wait(0.1)
		waited += 0.1
	await real_wait(0.2)
	ok(animated.animation == &"dead" and not animated.is_playing(), "  felled by \"dead\" as he doubles over, he stays down",
		"%s, playing %s" % [animated.animation, animated.is_playing()])
	definition.death_animation = death_was
	MoveFeel.plays_headless = false
	game.queue_free()
	await settle()
	# Whatever slowed the world for the tear is over by now; put it back all the same, for the sections after.
	Engine.time_scale = 1.0
	log_line("")


## The danger view (Combat.threat_map, the danger key) and his second set of blows (the Evergrove pass, 2026-12-17). From Famished
## it springs up to six tiles at another of the party, from wherever his first set left him (_plan_attack_sets), and the view left it
## out, showing ground he reaches as safe. Compared with and without that set, since Famished brings Feast too.
func danger_of_his_second_set():
	log_line("======== the danger view, and his second set ========")
	var game = await open_fresh()
	var boss := who("glutton")
	for comb in combat.combatants:
		comb.reaction_used = true
	# No Feast yet, so nothing over the whole field.
	ok(combat.threat_map().get("everywhere", []).is_empty(), "before Famished, no Feast in the danger view")
	var most_hp: int = combat.get_effective_stat(boss, "max_hp")
	boss.hp = roundi(most_hp * 0.55)
	combat.lose_hp(boss, roundi(most_hp * 0.06))
	var sets: Array = boss.get("attack_sets", [])
	ok(boss.phase_name == "Famished" and sets.size() == 2 and sets[1].reach == 6 and sets[1].lunges,
		"Famished: a second set of blows, springing six tiles", "%s, %d sets" % [boss.phase_name, sets.size()])
	var with_it: Dictionary = combat.threat_map().threat
	boss["attack_sets"] = [sets[0]]
	var without: Dictionary = combat.threat_map().threat
	boss["attack_sets"] = sets
	var further: Array = with_it.keys().filter(func(tile): return not without.has(tile))
	ok(not further.is_empty() and without.keys().all(func(tile): return with_it.has(tile)),
		"the danger view reaches further for it", "%d tiles more than %d" % [further.size(), without.size()])
	# Every tile of it within the set's reach of somewhere he could stand as it begins, as his turn would find it, in the shape he would
	# take there (Combat.shape_at): folded where only a fold fits (Hollow Frame), as his own planning has it.
	var standing: Array = combat.controller.get_reachable_tiles(boss.position, boss.movement_class, combat.movement_budget_of(boss), boss).keys()
	if not standing.has(boss.position):
		standing.append(boss.position)
	var shapes := {}
	for at in standing:
		shapes[at] = combat.shape_at(boss, at)
	var past := further.filter(func(tile): return not standing.any(func(at): return Combat.rect_gap(Rect2i(at, shapes[at]), Rect2i(tile, Vector2i.ONE)) <= 6))
	ok(not further.is_empty() and past.is_empty(), "  and no further than six tiles from where he could stand, as he would stand there",
		"%s" % [past.slice(0, 4)])
	# Found 2026-12-18: spread from his whole square where he would stand only folded, thirteen striped tiles lay past the board's east
	# edge.
	var off_board: Array = with_it.keys().filter(func(tile): return not combat.controller.is_in_bounds(tile))
	ok(off_board.is_empty() and standing.any(func(at): return shapes[at] != Combat.footprint(boss)),
		"  nothing of it past the board's edge, where he could stand only folded", "%d off the board: %s" % [off_board.size(), off_board.slice(0, 4)])
	ok(not boss.has("set_reach"), "  his turn's own reach left as it was")
	# Feast reaches everybody wherever they stand, so it has no ground of its own: while he can Feast the view washes the whole
	# field red, under the stripes, and the legend says why (the designer, 2026-12-18: "Feast availability receives the
	# translucent red background, while Intuition remains a prediction").
	var seen: Dictionary = combat.threat_map()
	var feasting: Array = seen.get("everywhere", [])
	ok(feasting.size() == 1 and feasting[0].id == boss.id and feasting[0].move == "Feast", "Famished: the danger view knows he can Feast",
		"%s" % [feasting])
	var controller = combat.controller
	var ui = combat.game_ui
	controller.set_danger_view(true)
	var wash: Array = controller.danger_wash()
	var walls: Array = wash.filter(func(tile): return controller._blocking_lookup[0].has(tile))
	# Every striped tile of open ground is washed too (none of them past the board's edge, above).
	var off_the_board: Array = seen.threat.keys().filter(func(tile): return not controller.is_in_bounds(tile))
	var left: Array = seen.threat.keys().filter(func(tile): return controller.is_in_bounds(tile) and not controller._blocking_lookup[0].has(tile) \
		and not wash.has(tile))
	ok(wash.size() > seen.threat.size() and walls.is_empty() and left.is_empty(),
		"  a red wash over all the open ground, under the stripes", "%d tiles washed, %d striped (%d of them off the board), %d walls washed, %d left out: %s" % [
			wash.size(), seen.threat.size(), off_the_board.size(), walls.size(), left.size(), left.slice(0, 4)])
	var legend: String = (ui._danger_legend.get_child(0) as Label).text
	ok(legend.begins_with(ui.DANGER_SAID + "\n") and legend.ends_with("\nRed over everything: Erysichthon's Feast reaches everyone, wherever they stand"),
		"  and the legend says why", legend)
	controller.set_danger_view(false)
	# Gone when he cannot Feast: with it out of his kit, and while he is stunned and would lose the turn.
	boss.skill_list.erase("feast")
	controller.set_danger_view(true)
	legend = (ui._danger_legend.get_child(0) as Label).text
	ok(combat.threat_map().get("everywhere", []).is_empty() and controller.danger_wash().is_empty() and not "Feast" in legend,
		"  none once he cannot Feast", legend)
	controller.set_danger_view(false)
	boss.skill_list.append("feast")
	var stunned := {"stat": "condition", "condition": load("res://data/conditions/stunned.tres"), "turns": 2, "source_id": -1}
	boss.status_effects.append(stunned)
	ok(combat.threat_map().get("everywhere", []).is_empty(), "  nor while he is stunned, the turn lost")
	boss.status_effects.erase(stunned)
	# Hidden from the party, the view gives nothing of him away, as it never does of anybody hidden (threat_map).
	boss.hidden = true
	ok(combat.threat_map().get("everywhere", []).is_empty(), "  nor while he is hidden from the party")
	boss.hidden = false
	# One Feast in Famished: once it is used, none until Insatiable, where it is as often as he likes (BossPhase.unlimited_skills).
	var feast: SkillDefinition = SkillDatabase.skills["feast"]
	ok(combat.uses_left(boss, feast) == 1, "  one Feast in Famished", "%d" % combat.uses_left(boss, feast))
	boss["uses"] = {"feast": 1}
	ok(combat.threat_map().get("everywhere", []).is_empty(), "  none once that one is used")
	boss["unlimited"] = ["feast"]
	ok(combat.threat_map().get("everywhere", []).size() == 1, "  and back while it is as often as he likes")
	boss.erase("unlimited")
	boss["uses"] = {}
	# His last turn behind him: a Feast he took in it does not hide the next (as his own planning asks it, _plan_attack_sets).
	boss.skill_used_this_turn = true
	boss.secondary_used_this_turn = true
	ok(combat.threat_map().get("everywhere", []).size() == 1 and boss.skill_used_this_turn and boss.secondary_used_this_turn,
		"  judged as his next turn will find him, his last one left as it was")
	boss.skill_used_this_turn = false
	boss.secondary_used_this_turn = false
	game.queue_free()
	await settle()
	log_line("")


## SpriteFrames made here: each of `wanted` is [name, loops, frames], twenty a second.
func _made_frames(wanted: Array) -> SpriteFrames:
	var frames := SpriteFrames.new()
	var picture := Image.create(16, 24, false, Image.FORMAT_RGBA8)
	picture.fill(Color(0.45, 0.6, 0.35, 1.0))
	var texture := ImageTexture.create_from_image(picture)
	for one in wanted:
		var animation: StringName = one[0]
		if not frames.has_animation(animation):
			frames.add_animation(animation)
		frames.set_animation_loop(animation, one[1])
		frames.set_animation_speed(animation, 20.0)
		for i in int(one[2]):
			frames.add_frame(animation, texture)
	return frames
