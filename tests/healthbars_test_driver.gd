extends "res://FieldHarness.gd"
## Health as it changes, on every bar that shows it (HealthBarMarks; the designer, 2026-12-24: "do h1, h2, h4, h6"): what a blow
## took stays on the bar a while before it shrinks (H1), on the board's bars and a boss's as on the portraits (H2), a boss's number
## counts instead of jumping (H4), and a bar shakes as it loses and glows as it gains (H6).
##
## What it looks like cannot be told from here; what is to be seen, and when, can.

const WARDEN_FIGHT := "res://test_fixtures/boss_ash_warden.tres"
## The boss of that fight and what it brings, out of the game since 2026-11-27 (the bosses suite).
const FIXTURES := {"ash_warden": "res://test_fixtures/ash_warden.tres", "bell": "res://test_fixtures/bell.tres"}
## Long enough for any one change to have been seen and gone.
const ALL_OF_IT := HealthBarMarks.DRAIN_HOLD + HealthBarMarks.DRAIN_TIME + 0.25


func suite() -> String:
	return "healthbars"


func time_limit() -> float:
	return 200.0


func run_sections():
	UiFeel.plays_headless = true
	the_stretch_lost()
	the_stretch_come_back()
	await the_shake_and_the_glow()
	await a_portrait_in_turn()
	await a_number_on_its_way()
	await the_boss()
	LightView.plays_headless = true
	await the_board()
	await close_fight()
	LightView.plays_headless = false
	UiFeel.plays_headless = false
	CombatantSprite.forget_the_light()


## `change` as it is `seconds` after the last thing that happened to it, however long the suite has taken since.
func after(change: HealthBarMarks.Change, seconds: float):
	var last := maxi(change.lost_at, maxi(change.back_at, change.blow_at))
	var by := last - (Time.get_ticks_msec() - roundi(seconds * 1000.0))
	change.lost_at -= by
	change.back_at -= by
	change.blow_at -= by


func about(a: float, b: float) -> bool:
	return absf(a - b) < 0.015


## The number `label` is showing, which "of 100" or "/ 1000" comes after.
func shown_on(label: Label) -> int:
	return int(label.text.get_slice(" ", 0))


func the_stretch_lost():
	log_line("======== what a blow took stays, then shrinks (H1) ========")
	var change := HealthBarMarks.Change.new()
	ok(not change.playing() and change.lost_now() == Vector2.ZERO and change.back_now() == Vector3.ZERO, "nothing has happened yet, and nothing is shown")
	change.goes(80, 60, 100)
	ok(change.lost_now().is_equal_approx(Vector2(0.6, 0.8)) and change.playing(), "80 of 100 down to 60: what is between them is left on the bar", "%s" % change.lost_now())
	ok(HealthBarMarks.DRAIN_HOLD >= 0.5, "for a good while longer than the quarter of a second it was", "%.2f s" % HealthBarMarks.DRAIN_HOLD)
	after(change, HealthBarMarks.DRAIN_HOLD - 0.05)
	ok(change.lost_now().is_equal_approx(Vector2(0.6, 0.8)), "  all of it, until then")
	after(change, HealthBarMarks.DRAIN_HOLD + HealthBarMarks.DRAIN_TIME * 0.5)
	var half := change.lost_now()
	ok(is_equal_approx(half.x, 0.6) and half.y > 0.62 and half.y < 0.79, "then it shrinks towards what is left", "%s" % half)
	after(change, HealthBarMarks.DRAIN_HOLD + HealthBarMarks.DRAIN_TIME + 0.01)
	ok(change.lost_now() == Vector2.ZERO and not change.playing(), "and is gone")

	change = HealthBarMarks.Change.new()
	change.goes(80, 60, 100)
	after(change, HealthBarMarks.DRAIN_HOLD - 0.1)
	change.goes(60, 50, 100)
	ok(change.lost_now().is_equal_approx(Vector2(0.5, 0.8)), "hit again before it has gone, the two are one stretch", "%s" % change.lost_now())
	after(change, HealthBarMarks.DRAIN_HOLD - 0.1)
	ok(change.lost_now().is_equal_approx(Vector2(0.5, 0.8)), "  and it waits again")
	after(change, HealthBarMarks.DRAIN_HOLD + HealthBarMarks.DRAIN_TIME * 0.7)
	var reached := change.lost_now().y
	change.goes(50, 45, 100)
	ok(reached < 0.79 and about(change.lost_now().y, reached) and is_equal_approx(change.lost_now().x, 0.45), "hit as it shrinks, it waits where it had got to",
		"%.3f, then %s" % [reached, change.lost_now()])
	change = HealthBarMarks.Change.new()
	change.goes(20, -35, 100)
	ok(change.lost_now().is_equal_approx(Vector2(0.0, 0.2)), "a blow past nothing takes what there was, and no more", "%s" % change.lost_now())
	change = HealthBarMarks.Change.new()
	change.goes(40, 40, 100)
	ok(not change.playing(), "and nothing lost, nothing shown")
	log_line("")


func the_stretch_come_back():
	log_line("======== what comes back fills in, and fades into the bar ========")
	var change := HealthBarMarks.Change.new()
	change.goes(20, 60, 100)
	var now := change.back_now()
	ok(is_equal_approx(now.x, 0.2) and now.y < 0.3 and is_equal_approx(now.z, 1.0), "20 of 100 up to 60: it begins where the bar was", "%s" % now)
	after(change, HealthBarMarks.FILL_TIME)
	ok(about(change.back_now().y, 0.6), "fills to where it is now", "%s" % change.back_now())
	after(change, HealthBarMarks.FILL_TIME * 1.5 + HealthBarMarks.FILL_HOLD)
	ok(change.back_now().z < 0.9 and change.back_now().z > 0.1, "  then fades", "%s" % change.back_now())
	after(change, HealthBarMarks.FILL_TIME * 2.0 + HealthBarMarks.FILL_HOLD + 0.01)
	ok(change.back_now().z == 0.0 and not change.playing(), "  and is gone")

	change = HealthBarMarks.Change.new()
	change.goes(20, 40, 100)
	after(change, HealthBarMarks.FILL_TIME * 0.4)
	var got := change.back_now().y
	change.goes(40, 60, 100)
	ok(about(change.back_now().y, got) and is_equal_approx(change.back_now().x, 0.2), "mended twice, it goes on filling from where it had got to", "%.3f, then %s" % [got, change.back_now()])
	after(change, HealthBarMarks.FILL_TIME)
	ok(about(change.back_now().y, 0.6), "  all the way")

	change = HealthBarMarks.Change.new()
	change.goes(80, 50, 100)
	change.goes(50, 60, 100)
	ok(change.lost_now().is_equal_approx(Vector2(0.6, 0.8)) and is_equal_approx(change.back_now().x, 0.5), "mended right after a blow, only what is still lost is left behind", "%s" % change.lost_now())
	change.goes(60, 95, 100)
	ok(change.lost_now() == Vector2.ZERO, "  and nothing once all of it is back")
	change = HealthBarMarks.Change.new()
	change.goes(50, 80, 100)
	after(change, HealthBarMarks.FILL_TIME)
	change.goes(80, 60, 100)
	ok(about(change.back_now().y, 0.6) and change.lost_now().is_equal_approx(Vector2(0.6, 0.8)), "struck right after a mend, what is gone again is not lit", "%s, %s" % [change.back_now(), change.lost_now()])
	change.goes(60, 40, 100)
	ok(change.back_now().z == 0.0, "  none of it, once all of it is gone")
	log_line("")


## A portrait as the HUD has them: in a column, which lays its bar out.
func portrait_in(holder: Control):
	var portrait = load("res://ui/status_icon.tscn").instantiate()
	holder.add_child(portrait)
	return portrait


## How far `bar` is shaken to a side over the next while, and that it is only drawn there.
func furthest(bar: Control) -> Dictionary:
	var most := 0.0
	var moved := false
	var at := bar.position
	var began := Time.get_ticks_msec()
	while Time.get_ticks_msec() - began < roundi((HealthBarMarks.SHAKE_SECONDS + 0.1) * 1000.0):
		await get_tree().process_frame
		if bar.offset_transform_enabled:
			most = maxf(most, absf(bar.offset_transform_position.x))
		moved = moved or bar.position != at
	return {"most": most, "moved": moved, "still": not bar.offset_transform_enabled}


func the_shake_and_the_glow():
	log_line("======== it shakes as it loses, and glows as it gains (H6) ========")
	var holder := VBoxContainer.new()
	add_child(holder)
	var portrait = portrait_in(holder)
	await settle(3)
	portrait.set_name_text("Cyrus")
	portrait.set_health(100, 100)
	await settle(2)
	var bar: ProgressBar = portrait.get_node("Layout/Health")
	ok(HealthBarMarks.change_on(bar) == null, "shown for the first time, nothing has changed")
	portrait.set_health(97, 100)
	var small: Dictionary = await furthest(bar)
	portrait.set_health(57, 100)
	var big: Dictionary = await furthest(bar)
	ok(small.most > 0.0 and big.most > small.most * 1.5, "a scratch shakes it a little, a heavy blow a lot", "%.2f and %.2f px" % [small.most, big.most])
	ok(big.most <= bar.size.y * HealthBarMarks.SHAKE_MOST, "  and never further than it may", "%.2f of a bar %.0f high" % [big.most, bar.size.y])
	ok(not big.moved and big.still, "  only drawn there: the column has it where it belongs, and it is still again after")
	var change := HealthBarMarks.change_on(bar)
	portrait.set_health(80, 100)
	await wait(0.12)
	var light := change.glow()
	ok(light > 0.3, "health coming back lights it", "%.2f" % light)
	Comfort.set_share(Comfort.FLASHES, 0.0)
	ok(change.glow() == 0.0 and change.back_now().z > 0.0, "  not with the Flashes dial down, though it still fills")
	Comfort.set_share(Comfort.FLASHES, 1.0)
	await wait(ALL_OF_IT)
	Comfort.set_share(Comfort.SHAKE, 0.0)
	portrait.set_health(40, 100)
	var none: Dictionary = await furthest(bar)
	ok(none.most == 0.0 and change.lost_now() != Vector2.ZERO, "  nor does it shake with the Screen shake dial down, though what was lost still stays")
	Comfort.set_share(Comfort.SHAKE, 1.0)
	UiFeel.plays_headless = false
	portrait.set_health(20, 100)
	var headless: Dictionary = await furthest(bar)
	ok(headless.most == 0.0 and change.lost_now() != Vector2.ZERO, "and where the interface holds still, it holds still")
	UiFeel.plays_headless = true
	# A fight played through to catch up.
	await wait(ALL_OF_IT)
	Net._caught_up = false
	portrait.set_health(90, 100)
	ok(not change.playing() and bar.value == 90.0, "catching up with a fight, the bar is right and shows nothing else")
	Net._caught_up = true
	# The turn queue's faces, and what has been devoured of somebody.
	var face = load("res://ui/tq_icon.tscn").instantiate()
	holder.add_child(face)
	await settle(2)
	face.set_max_hp(80, 20)
	face.set_hp(80)
	face.set_hp(50)
	var on_the_face := HealthBarMarks.change_on(face.get_node("Health"))
	ok(on_the_face != null and on_the_face.lost_now().is_equal_approx(Vector2(0.5, 0.8)), "a face in the queue shows it too")
	ok(face.get_node("Health/Change").get_index() < face.get_node("Health/Devoured").get_index(), "  under what has been devoured of them")
	holder.queue_free()
	await settle(2)
	log_line("")


func a_portrait_in_turn():
	log_line("======== a portrait that goes from one to the next ========")
	var holder := VBoxContainer.new()
	add_child(holder)
	var portrait = portrait_in(holder)
	await settle(3)
	var bar: ProgressBar = portrait.get_node("Layout/Health")
	var number: Label = portrait.get_node("Layout/HealthText")
	portrait.show_whose(1)
	portrait.set_name_text("Gnawer")
	portrait.set_health(90, 100)
	portrait.set_health(80, 100)
	await wait(0.1)
	portrait.show_whose(2)
	portrait.set_name_text("Gnawer")
	portrait.set_health(30, 100)
	ok(not HealthBarMarks.change_on(bar).playing() and number.text == "30/100", "the next one, of the same name: nothing the last one had is lost by them", number.text)
	portrait.show_whose(2)
	portrait.set_name_text("Gnawer")
	portrait.set_health(20, 100)
	ok(HealthBarMarks.change_on(bar).lost_now().is_equal_approx(Vector2(0.2, 0.3)), "but what they lose themselves is shown")
	portrait.set_name_text("Cyrus")
	portrait.set_health(70, 100)
	ok(not HealthBarMarks.change_on(bar).playing() and number.text == "70/100", "and on a map, by the name")
	portrait.set_health(0, 100)
	await wait(ALL_OF_IT)
	portrait.set_health(50, 100)
	var back := HealthBarMarks.change_on(bar).back_now()
	ok(back.z > 0.0 and back.x == 0.0, "stood back up, their bar fills from the start", "%s" % back)
	holder.queue_free()
	await settle(2)
	log_line("")


func a_number_on_its_way():
	log_line("======== a number that counts, told again ========")
	var label := Label.new()
	add_child(label)
	await settle(2)
	var plain := func(shown: int) -> String: return "%d" % shown
	var of_all := func(shown: int) -> String: return "%d of 100" % shown
	UiFeel.count_to(label, 100, plain)
	UiFeel.count_to(label, 40, plain)
	UiFeel.count_to(label, 40, plain)
	ok(shown_on(label) > 60, "told the same number twice at once, as a blow does, it does not jump there", label.text)
	await wait(UiFeel.COUNT_SECONDS * 0.3)
	var first := shown_on(label)
	UiFeel.count_to(label, 40, of_all)
	await settle(2)
	var second := shown_on(label)
	ok(first < 100 and first > 41 and second <= first and second > 40 and label.text.ends_with("of 100"), "nor told again on the way: it counts on, in the newest words", "%d, then %s" % [first, label.text])
	UiFeel.count_to(label, 10, of_all)
	await settle(1)
	var third := shown_on(label)
	ok(third <= second and third >= second - 12, "another number before it is there: on to that one, from where it is", "%d, then %d" % [second, third])
	await wait(UiFeel.COUNT_SECONDS + 0.1)
	ok(label.text == "10 of 100", "  and there", label.text)
	UiFeel.count_to(label, 80, of_all)
	UiFeel.forget_number(label)
	UiFeel.count_to(label, 5, of_all)
	ok(label.text == "5 of 100", "somebody else's number is written at once", label.text)
	await settle(3)
	ok(label.text == "5 of 100", "  and nothing goes on counting under it", label.text)
	label.queue_free()
	await settle(1)
	log_line("")


func open_the_wardens_fight():
	for key in FIXTURES:
		CombatantDatabase.combatants[key] = load(FIXTURES[key])
	Campaign.reset()
	Campaign.current_encounter = load(WARDEN_FIGHT)
	game = load("res://scenes/game.tscn").instantiate()
	get_tree().root.add_child(game)
	await settle(6)
	combat = game.get_node("VisualCombat")
	controller = game.get_node("Controller")
	if combat.deployment_active:
		combat.finish_deployment()
		await settle(3)


func the_boss():
	log_line("======== a boss's bar along the top (H2, H4) ========")
	await open_the_wardens_fight()
	var warden := who("ash_warden")
	warden.max_hp = 1000
	warden.hp = 1000
	combat.update_combatants.emit(combat.combatants)
	await wait(ALL_OF_IT)
	var bars: BossBars = combat.game_ui._boss_bars
	var row: Control = bars.row_for(warden.id)
	var number: Label = row.get_node("Top/Health")
	var bar: Control = row.get_node("HealthBar")
	ok(number.text == "1000 / 1000", "a boss with all its health", number.text)
	warden.hp = 700
	combat.update_combatants.emit(combat.combatants)
	var change := HealthBarMarks.change_on(bar)
	ok(is_equal_approx(bar.value, 0.7) and change != null and change.lost_now().is_equal_approx(Vector2(0.7, 1.0)), "hit, its bar is right at once and what it lost is left behind")
	var said := []
	var shaken := 0.0
	for i in 8:
		await wait(0.03)
		# As one blow does: the HUD is refreshed again and again while the number is on its way.
		combat.update_combatants.emit(combat.combatants)
		said.append(shown_on(number))
		shaken = maxf(shaken, absf(bar.offset_transform_position.x))
	var falling := true
	for i in range(1, said.size()):
		falling = falling and said[i] <= said[i - 1]
	ok(falling and said.any(func(one): return one > 700 and one < 1000), "its number counts down to it, whatever else refreshes the HUD", "%s" % [said])
	ok(shaken > 0.0, "and its bar shakes", "%.1f px" % shaken)
	await wait(0.4)
	ok(number.text == "700 / 1000", "  and gets there", number.text)
	warden.hp = 900
	combat.update_combatants.emit(combat.combatants)
	await wait(0.1)
	ok(change.back_now().z > 0.0 and change.glow() > 0.0 and shown_on(number) < 900 and shown_on(number) > 700, "mended, it fills, glows and counts up", number.text)
	await wait(ALL_OF_IT)
	ok(number.text == "900 / 1000" and not change.playing(), "  and is still again", number.text)
	# Felled.
	warden.hp = 0
	warden.alive = false
	combat.update_combatants.emit(combat.combatants)
	ok(bars.row_for(warden.id) == null and bars.visible and row.is_inside_tree() and bar.value == 0.0 and change.lost_now().is_equal_approx(Vector2(0.0, 0.9)),
		"felled, the last blow empties its bar before it goes", "%s" % change.lost_now())
	await wait(0.1)
	ok(shown_on(number) > 0 and shown_on(number) < 900, "  its number counting down to nothing", number.text)
	combat.update_combatants.emit(combat.combatants)
	await wait(ALL_OF_IT)
	ok(not is_instance_valid(row) and not bars.visible, "  and then the bar is gone")
	await close_fight()
	log_line("")


func bar_of(who_or_where):
	for bar in controller.health_bars():
		if typeof(bar.who) == typeof(who_or_where) and bar.who == who_or_where:
			return bar
	return null


## The board told that somebody's health has changed, and drawn.
func look():
	combat.update_combatants.emit(combat.combatants)
	await settle(2)


func the_board():
	log_line("======== the bars on the board (H2) ========")
	await open_fight()
	ok(lay_the_field(), "a field to stand on")
	var foe: Dictionary = foes()[0]
	var other: Dictionary = foes()[1]
	var hero := who("enfina")
	put(hero, spot(9, 3))
	put(foe, spot(5, 3))
	put(other, spot(13, 3))
	for comb in [foe, other, hero]:
		comb.max_hp = 100
		comb.hp = 100
	controller._hover_tile = controller.NO_HOVER
	await look()
	await wait(ALL_OF_IT)
	ok(bar_of(foe.id) == null and controller._bar_changes.is_empty(), "nobody hurt, no bar and nothing to show")
	foe.hp = 60
	await look()
	var change = controller._bar_changes.get(foe.id)
	ok(bar_of(foe.id) != null and change != null and change.lost_now().is_equal_approx(Vector2(0.6, 1.0)), "hurt, its bar comes with what it lost left behind",
		"%s" % (change.lost_now() if change != null else null))
	ok(not controller._bar_changes.has(other.id) and not controller._bar_changes.has(hero.id), "  and nobody else's")
	var drawn := [0]
	var count := func(): drawn[0] += 1
	controller.draw.connect(count)
	await settle(20)
	ok(drawn[0] >= 19, "the board is drawn every frame while there is something to see", "%d of 20" % drawn[0])
	await wait(ALL_OF_IT)
	drawn[0] = 0
	await settle(20)
	ok(drawn[0] <= 1 and controller._bar_changes.is_empty(), "  and only when it has to be after", "%d of 20" % drawn[0])
	controller.draw.disconnect(count)

	foe.hp = 100
	await look()
	var full = bar_of(foe.id)
	ok(full != null and full.share == 1.0 and controller._bar_changes[foe.id].back_now().z > 0.0, "mended to full, its bar stays while it fills")
	await wait(ALL_OF_IT)
	ok(bar_of(foe.id) == null, "  and is gone then, as the bar of anybody unhurt is")

	hero.hp = 30
	await look()
	ok(controller._bar_changes.has(hero.id) and controller._bar_changes[hero.id].lost_now().is_equal_approx(Vector2(0.3, 1.0)), "one of the party's the same")

	# Out of sight, nothing is given away, and nothing is said of it later.
	other["hidden"] = true
	ok(combat.unseen_by_party(other), "somebody none of the party can see")
	other.hp = 40
	await look()
	ok(not controller._bar_changes.has(other.id) and bar_of(other.id) == null, "  is hurt, and nothing shows it")
	other["hidden"] = false
	await look()
	ok(bar_of(other.id) != null and not controller._bar_changes.has(other.id), "  nor is it shown as lost when they are seen again")
	other.hp = 100

	# Felled.
	await wait(ALL_OF_IT)
	foe.hp = 25
	await look()
	await wait(ALL_OF_IT)
	foe.hp = 0
	foe.alive = false
	await look()
	var last = bar_of(foe.id)
	ok(last != null and last.share == 0.0 and controller._bar_changes[foe.id].lost_now().is_equal_approx(Vector2(0.0, 0.25)), "felled, the last blow empties its bar")
	ok(controller.health_bars()[-1].who == foe.id, "  the last of the bars to be placed, so the living keep theirs where they are")
	await wait(ALL_OF_IT)
	ok(bar_of(foe.id) == null, "  and then it is gone")

	# A barrel of the map, and a door.
	var barrel := spot(3, 1)
	controller.tile_map.set_cell(0, barrel, 0, Vector2i(5, 2))
	combat._breakables_read = false
	controller.retile(barrel)
	var most: int = combat.breakable_health(barrel)
	await look()
	ok(most > 0 and bar_of(barrel) == null, "a barrel nobody has touched", "%d health" % most)
	combat.hurt_tile(barrel, 50)
	await look()
	ok(bar_of(barrel) != null and controller._bar_changes.has(barrel)
		and controller._bar_changes[barrel].lost_now().is_equal_approx(Vector2(float(most - 50) / most, 1.0)), "struck, its bar says what it lost")
	combat.break_tile(barrel)
	await look()
	ok(bar_of(barrel) == null, "broken, there is nothing left to have a bar")
	var door: Dictionary = combat.create_combatant(load("res://data/objects/door.tres"), "door")
	combat.add_combatant(door, 1, spot(3, 5))
	await look()
	var whole: int = door.hp
	door.hp = whole - 10
	await look()
	ok(bar_of(door.id) != null and controller._bar_changes.has(door.id), "and a door's")
	door.hp = 0
	door.alive = false
	await look()
	ok(bar_of(door.id) == null, "  which goes at once with the door")

	# Caught up with: right, and nothing to see of how it came about.
	await wait(ALL_OF_IT)
	Net._caught_up = false
	hero.hp = 80
	await look()
	ok(not controller._bar_changes.has(hero.id) and is_equal_approx(bar_of(hero.id).share, 0.8), "catching up with a fight, the bars are right and show nothing else")
	Net._caught_up = true
	hero.hp = 70
	await look()
	ok(controller._bar_changes[hero.id].lost_now().is_equal_approx(Vector2(0.7, 0.8)), "  and once caught up, only what is lost from then on")
	log_line("")
