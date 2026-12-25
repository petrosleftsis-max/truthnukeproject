extends "res://StealthHarness.gd"

const Grove = preload("res://campaign/Evergrove.gd")

func suite() -> String:
	return "grovetime"

func run_sections():
	var m = await open_map()
	Campaign.set_party(["alithia"], 18)
	await settle()
	var watch = await watch_it(m, m.post)
	ok(Campaign.evergrove.version == 2 and not Campaign.evergrove.ready and Grove.records().is_empty(), "ordinary run has shared effects without preparation")
	var before: int = Campaign.gates_left_outside("alithia")[1]
	ok(OutsideMoves.use(m.scene, "alithia", "detect_magic"), "casts through World")
	ok(watch.detect_magic_left == 1800.0 and Campaign.gates_left_outside("alithia")[1] == before - 1, "thirty minutes, one payment")
	var item := Grove.find("detect_magic")
	Grove.advance(0.75)
	Campaign.tick_clock(100.0)
	ok(item.seconds == 1799.25, "walking calendar is independent")
	Campaign.advance_clock(0.5)
	ok(item.seconds == 0.0 and Grove.records().is_empty(), "time jump expires detection")
	Grove.begin("detect_magic", "alithia", 8.25)
	var state := Campaign.net_state()
	Campaign.evergrove = {}
	state.evergrove.merge({"version":1,"a":false,"b":false},true)
	Campaign.apply(state)
	ok(not Campaign.evergrove.has("a") and not Campaign.evergrove.has("b") and Campaign.evergrove.version == 2, "obsolete trial flags cannot change the rules")
	ok(Grove.find("detect_magic").seconds == 8.25, "host state restores fractions")
	await map_trial(m)
	await close_map(m)
	Campaign.reset()
	Campaign.set_party(["enfina","cyrus","prometheus","alithia"], 18)
	Campaign.current_map = MAP
	Campaign.return_to_position = true
	Campaign.current_encounter = load("res://data/encounters/encounter_03_watcher.tres")
	Campaign.evergrove = state.evergrove.duplicate(true)
	var game = load("res://scenes/game.tscn").instantiate()
	get_tree().root.add_child(game)
	await settle(6)
	var battle: Combat = game.get_node("VisualCombat")
	ok(battle.party_sees_magic(), "carried to the real fight")
	var caster: Dictionary = battle.combatants.filter(func(c): return c.get("combatant_key") == "alithia")[0]
	battle.end_of_turn_effects(caster)
	battle.end_of_turn_effects(caster)
	ok(Grove.find("detect_magic").seconds == 8.25, "no bearer deduction")
	Grove.close_round(battle, true)
	Grove.close_round(battle, true)
	ok(Grove.find("detect_magic").seconds == 2.25, "settle partial round once")
	caster.status_effects.clear()
	Grove.enter(battle)
	ok(battle.party_sees_magic(), "last partial count survives entry")
	Grove.close_round(battle)
	ok(not battle.party_sees_magic() and Grove.records().is_empty(), "expires at round close")
	var ward := Grove.map_bar("elemental_ward","alithia","enfina")
	ward.entry = {"stat": Damage.resistance_key(Damage.Type.FIRE),"op":"add","amount":50,"duration":Combat.HELD_BY_TETHER,"held_by_tether":true}
	Grove.advance(12)
	Grove.enter(battle)
	var hero := Grove.member(battle,"enfina")
	ok(caster.tether.bar == 48 and battle.resistance_of(hero,Damage.Type.FIRE) > battle.resistance_of(hero,Damage.Type.PLASMA), "ward protects Fire alone")
	Grove.close_round(battle,true)
	Grove.close_round(battle,true)
	ok(Grove.records().size() == 1 and Grove.find("elemental_ward").bar == 42,"partial round wears ward once")
	var pending := Grove.map_bar("sleep","late","missing")
	Grove.enter(battle)
	Grove.close_round(battle,true)
	ok(pending.clock == "map" and pending.bar == 54,"absent holder still owes elapsed round")
	Grove.records().clear()
	battle.snap_tether(caster, "test")
	await transition(battle)
	await overtime(battle,hero,caster)
	await bars(battle, caster)
	await preparation(battle)
	game.queue_free()
	await settle()

# Explicit approvals independent of the resources used by the game.
const REVIEWED := {
	"kindled_hound":[60,60], "restorative_aura":[60,30], "shared_burden":[60,36],
	"bewilder":[48,30], "dread_visage":[72,36], "ecstasy":[36,30],
	"mesmerise":[60,60], "sleep":[60,60], "silence":[72,60], "light_void":[60,300],
	"daylight":[60,0], "shrink":[60,0], "wall_of_stone":[60,600], "blight":[72,60],
	"terror":[60,36], "elemental_ward":[60,60]
}

func bars(battle: Combat, caster: Dictionary):
	var book := SkillDatabase.skills
	ok(book.sleep.uses_stat_contest and book.sleep.contest_stat == Stats.Type.MINDFULNESS and book.mesmerise.contest_stat == Stats.Type.INTELLECT, "separate contests")
	ok(book.calm.targets_ally and not book.calm.affects_both_sides and not book.calm.tethered and book.calm.effects.size() == 1, "Calm only helps allies")
	var hero: Dictionary = battle.combatants.filter(func(c): return c.get("combatant_key") == "enfina")[0]
	for body in [hero, caster]:
		body.max_hp = 3000
		body.hp = 3000
		body.status_effects.clear()
		body.temp_hp = 0
	var fire: SkillDefinition = book.wildfire
	var nade := ItemDatabase.item("wildfire_gate_nade")
	ok(is_equal_approx(fire.ability_modifier, 2.6) and fire.effects.is_empty() and fire.damage_type == Damage.Type.FIRE and fire.spell_slot_level == 3, "Wildfire is a single direct Fire hit through Pandora")
	ok(fire.min_range == 1 and fire.max_range == 15 and fire.aoe_radius == 3 and fire.respects_blocking, "Wildfire retains reach, area and cover")
	for move: SkillDefinition in [fire, nade]:
		battle.tie_tether(hero, "restorative_aura", book.restorative_aura)
		var prediction := battle.predict_hit(caster, hero, move)
		ok(prediction.contested and prediction.their_stat_name == "Physical" and prediction.also.is_empty(), "%s previews the Physical contest without Burn" % move.name)
		ok(prediction.get("tether_loss", 0) == 18 and prediction.get("tether_left", 0) == 42, "%s previews 18 tether damage" % move.name)
		battle.do_damage(caster, hero, move.damage_effect(), move)
		ok(hero.tether.bar == 42, "%s removes the predicted 18 points" % move.name)
		battle.snap_tether(hero, "test")
		hero.hp = hero.max_hp
	for key in REVIEWED:
		var t := Grove.bar(key, book[key], 1)
		ok(t.max == REVIEWED[key][0] and (is_equal_approx(Grove.remaining(t), float(REVIEWED[key][1])) if not t.rest else t.per_turn == 0), key)
	battle.tie_tether(hero,"restorative_aura",book.restorative_aura)
	for i in 5:
		battle.lose_hp(hero, i + 1)
		ok(not hero.has("tether") if i == 4 else hero.tether.bar == 60 - 12 * (i + 1), "ordinary hit %d" % (i + 1))
	battle.tie_tether(hero,"restorative_aura",book.restorative_aura)
	for i in 3:
		battle.round_number += 1
		battle._tether_turn(hero)
		battle._tether_turn(hero)
		battle.lose_hp(hero, 1)
		ok(not hero.has("tether") if i == 2 else hero.tether.bar == 60 - 24 * (i + 1), "one hit and one counted turn")
	for key in ["bewilder", "dread_visage"]:
		battle.tie_tether(hero,key,book[key])
		for i in 2:
			battle.round_number += 1
			battle._tether_turn(hero)
			battle.lose_hp(hero, 27)
		ok(is_equal_approx(hero.tether.bar, 4.8 if key == "bewilder" else 24.0), key + " two hits, two counts")
	battle.tie_tether(hero, "light_void", book.light_void)
	Grove.spend(hero.tether, 120)
	ok(hero.tether.bar == 36, "two minutes in darkness")
	for i in 4:
		battle.round_number += 1
		battle._tether_turn(hero)
	for i in 2:
		battle.lose_hp(hero, 1)
	ok(is_equal_approx(Grove.remaining(hero.tether), 36), "36 seconds left")
	var strike: SkillDefinition = book.burning_shot
	battle.tie_tether(hero,"daylight",book.daylight)
	for landed in [true,false,true]:
		if landed:
			battle.lose_hp(hero,2,-1,{},"",Grove.impact(strike))
	ok(hero.tether.bar == 48,"missed component costs nothing")
	for shield in [0,1]:
		battle.tie_tether(hero, "daylight", book.daylight)
		hero.temp_hp = shield
		for i in 3:
			battle.lose_hp(hero, 9, -1, {}, "", 6)
		ok(hero.tether.bar == (42 if shield == 0 else 48), "three components with shield %d" % shield)
	battle.tie_tether(hero,"kindled_hound",book.kindled_hound)
	for i in 6:
		battle.round_number += 1
		battle._tether_turn(hero)
	ok(hero.tether.bar == 24 and Grove.remaining(hero.tether) == 24, "hound unmodified")
	battle.lose_hp(hero, 2)
	battle.lose_hp(hero, 24)
	ok(not hero.has("tether"), "two hits end hound")
	battle.tie_tether(hero,"daylight",book.daylight)
	var uid := battle.tie_tether(caster, "shared_burden", book.shared_burden)
	hero.status_effects.append({"stat":"condition","duration":999,"source_id":caster.id,"condition":book.shared_burden.effects[0].condition,"tether_of":uid})
	var before: int = caster.hp
	var damage := battle._burden_share(hero, 11, Damage.Type.PHYSICAL, {})
	battle.lose_hp(hero, damage)
	ok(hero.tether.bar == 54 and caster.tether.bar == 60 and before - caster.hp == 6 and damage == 5, "transfer splits HP and tether separately", str([hero.tether.bar, caster.tether.bar, before - caster.hp, damage]))
	battle.lose_hp(caster, 9)
	ok(caster.tether.bar == 48, "direct blow still wears the caster down")
	var bar := Grove.bar("sleep",book.sleep,0)
	Grove.spend(bar, 15)
	Grove.extend(bar,2)
	ok(bar.bar == 45 and Grove.remaining(bar) == 90, "extension slows decay")
	Grove.strengthen(bar,2)
	ok(bar.bar == 90 and bar.max == 120 and Grove.remaining(bar) == 90, "strength preserves fraction")
	ok(not battle.breaks_wall(hero,book.rapier) and battle.breaks_wall(hero,book.greatsword_attack) and battle.breaks_wall(hero,book.wind_shot), "per-move reinforcement")
	var weapon: SkillDefinition = book.greatsword_attack
	# The designer, 2026-12-24: every move by all of its attribute, a spell's and an enemy's as a hero's weapon's.
	var foe_here: Dictionary = battle.combatants.filter(func(body): return body.side == 1 and body.alive)[0]
	for asked in [[hero,weapon],[caster,book.wind_shot],[foe_here,weapon],[foe_here,book.wind_shot]]:
		var whole: float = asked[0].get("weapon_base",Stats.WEAPON_BASE) + battle.stat_of(asked[0],battle.scaling_stat_of(asked[0],asked[1]))
		ok(is_equal_approx(battle.power_behind(asked[0],asked[1]),whole),"%s's %s by the whole attribute" % [asked[0].name,asked[1].name],"%.1f, wanted %.1f" % [battle.power_behind(asked[0],asked[1]),whole])
	ok(Combat.modifier_of({"level":64,"combatant_key":"barbarian"},weapon) == 1.5 and Combat.modifier_of({"level":64,"combatant_key":"enfina"},weapon) == 3.0,"Titanfall stays with Enfina")
	for who in ["prometheus","cyrus","alithia","enfina"]:
		for cat in 4:
			var piece := EquipmentDefinition.new()
			piece.slot = EquipmentDefinition.Slot.ARMOUR
			piece.armour_category = cat
			ok(Campaign.can_use(who,piece) == ([3,0,2,1].find(cat) <= ["prometheus","cyrus","alithia","enfina"].find(who)),who + " " + piece.kind())
	Campaign.evergrove = {}
	ok(not book.calm.tethered and book.sleep.uses_stat_contest and book.kindled_hound.tether_strength == 60 and Grove.records().is_empty(), "fresh run keeps the rules and clears effects")

func map_trial(m):
	var actions = load("res://exploration/GroveMap.gd")
	var scene = m.scene
	ok(actions.suspicious(Light.Level.BRIGHT,false) and actions.suspicious(Light.Level.DIM,true) and not actions.suspicious(Light.Level.DIM,false) and not actions.suspicious(Light.Level.DARK,true),"underlying lighting")
	Campaign.set_party(["alithia","prometheus","enfina"],18)
	await settle()
	var tile: Vector2i = OutsideMoves.member_tile(scene,"alithia")
	var eye := load(OutsideMoves.ARCANE_EYE_FORM)
	ok(eye.description != "" and SkillDatabase.skills.arcane_eye.description == eye.description,"same Arcane Eye text")
	var keeper = scene.familiar_keeper
	var watch = scene.stealth
	keeper.summon("alithia",eye)
	var sensor := Guard.new()
	sensor.kind = Guard.Kind.DOG
	ok(not watch.feels_familiar(sensor,tile,0.0),"hound cannot find Arcane Eye")
	sensor.kind = Guard.Kind.SENSOR
	ok(watch.feels_familiar(sensor,tile,0.0),"sensor finds Arcane Eye")
	sensor.free()
	keeper.perch()
	Grove.advance(1.25)
	ok(Grove.find("arcane_eye").seconds == 598.75,"perching does not reset the clock")
	keeper.dismiss()
	ok(Grove.find("arcane_eye").is_empty(),"dismissal ends the eye")
	var aura := Grove.map_bar("restorative_aura","alithia","alithia")
	Campaign.party_state["alithia"] = {"hp":10,"max_hp":86,"alive":true}
	Grove.pulse(scene,5.75)
	ok(Campaign.party_state.alithia.hp == 10 and aura.pulse == 5.75,"no early pulse")
	Grove.pulse(scene,0.25)
	ok(Campaign.party_state.alithia.hp > 10 and aura.pulse == 0,"six active seconds heal")
	Grove.release("alithia")
	var void_zone := Grove.map_bar("light_void","prometheus")
	void_zone.centre = tile
	void_zone.tiles = Grove.diamond(tile,3)
	actions.refresh(scene)
	ok(scene.light.level_at(tile) == Light.Level.DARK,"map darkness")
	var sun := Grove.map_bar("daylight","alithia","alithia")
	actions.refresh(scene)
	ok(scene.light.level_at(tile) == Light.Level.BRIGHT,"Daylight wins")
	Grove.release("alithia")
	actions.refresh(scene)
	ok(scene.light.level_at(tile) == Light.Level.DARK,"darkness returns")
	var wall := Grove.map_bar("wall_of_stone","prometheus")
	var at_tile: Vector2i = m.post + Vector2i.RIGHT
	wall.parts = [{"tile":at_tile,"hp":72}]
	wall.tiles = [at_tile]
	actions.refresh(scene)
	ok(scene.map_sight().stops_sight(at_tile) and not scene.is_walkable(scene._middle_of(at_tile)),"section blocks sight and movement")
	var blocker := Guard.new()
	blocker.level = 18
	blocker.combatant_key = "barbarian"
	actions.guard_strike(scene,blocker,at_tile,5.75)
	ok(wall.parts[0].hp == 72,"blocked guard does not break instantly")
	actions.guard_strike(scene,blocker,at_tile,0.25)
	ok(wall.parts[0].hp in range(1,72),"blocked guard uses eligible attack",str(wall.parts[0].hp))
	blocker.free()
	wall.parts[0].hp = 72
	var other := at_tile + Vector2i.RIGHT
	wall.parts.append({"tile":other,"hp":1})
	wall.tiles.append(other)
	actions.refresh(scene)
	ok(actions.hit_stone(scene,"enfina",SkillDatabase.skills.rapier,[other]) == 0,"light thrust refused")
	ok(actions.hit_stone(scene,"prometheus",SkillDatabase.skills.wind_shot,[other]) == 1,"spell opens a single gap")
	ok(scene.grove_walls.get(at_tile) == 72 and not scene.grove_walls.has(other),"adjacent wall intact")
	var snapshot := Campaign.net_state()
	Campaign.apply(snapshot)
	ok(Grove.find("wall_of_stone").parts == [{"tile":at_tile,"hp":72}],"partial wall survives state sync")
	Grove.release("prometheus")
	actions.refresh(scene)
	ok(not scene.grove_walls.has(at_tile),"expired wall removed")
	var pet := Grove.map_bar("kindled_hound","prometheus","prometheus")
	pet.parts = [{"tile":at_tile,"hp":13}]
	actions.companion(scene)
	ok(Campaign.living_party().has("kindled_hound") and not Campaign.battle_party().has("kindled_hound") and Campaign.party_state.kindled_hound.hp == 13,"wounded summon joins once")
	Campaign.set_wind_trial(true)
	Campaign.set_wind_trial(false)
	ok(Campaign.evergrove.get("walking_hound",false) and Grove.find("kindled_hound").uid == pet.uid,"toggle preparation preserves the current summon")
	Campaign.set_leader("kindled_hound")
	Grove.release("prometheus")
	actions.companion(scene)
	ok(not Campaign.party_order.has("kindled_hound") and Campaign.leader() != "kindled_hound", "selected summon expires safely")
	var began := Campaign.calendar_minutes
	Grove.map_bar("daylight","alithia")
	Campaign.short_rest()
	ok(Campaign.calendar_minutes - began == 60 and Grove.find("daylight").is_empty(),"short rest ends Daylight")
	Campaign.free_familiar_used = true
	Campaign.long_rest()
	ok(Campaign.calendar_minutes - began == 540 and not Campaign.free_familiar_used,"eight hours once, first cast restored")

func preparation(battle: Combat):
	Campaign.set_wind_trial(true)
	var owner := Grove.member(battle,"prometheus")
	var saved: int = battle.current_combatant
	battle.current_combatant = battle.combatants.find(owner)
	var aim: Vector2i = owner.position + Vector2i.RIGHT
	if not battle.wind_legal(owner,aim):
		for tile in Grove.diamond(owner.position,4):
			if battle.wind_legal(owner,tile):
				aim = tile
				break
	owner.spell_slots[1] = 3
	owner.skill_used_this_turn = false
	owner.reaction_used = false
	var centre: Vector2i = owner.position
	ok(battle.wind_area(centre,0).size() == 1 and battle.wind_area(centre,1).size() == 5,"trigger sizes")
	var held: bool = await battle.prepare_wind(owner,aim,centre,0)
	ok(held and battle.prepared(owner),"Wind Shot held",str([aim,centre,battle.wind_legal(owner,aim)]))
	if held and battle.prepared(owner):
		ok(owner.readied.aim == aim and owner.readied.area == [centre] and owner.spell_slots[1] == 2 and not owner.reaction_used and owner.skill_used_this_turn,"one casting, no reaction yet")
		ok(not await battle.prepare_wind(owner,aim,centre,1),"one preparation")
		owner.readied.area = [centre]
		await battle.check_prepared()
		ok(battle.prepared(owner),"ally does not trigger")
		var foe: Dictionary = battle.combatants.filter(func(body): return body.side == 1 and not body.has("object"))[0]
		var old = foe.position
		foe.position = centre
		ok(battle.wind_witness(owner,[centre]),"visible enemy")
		await battle.check_prepared()
		ok(not battle.prepared(owner) and owner.reaction_used and owner.spell_slots[1] == 2,"executes once at the paid tile")
		foe.position = old
		owner.reaction_used = false
		owner.reactions_spent = 0
		owner.skill_used_this_turn = false
		owner.spell_slots[1] = 3
		await battle.prepare_wind(owner,aim,centre,0)
		ok(battle.reserved_by(owner,[foe]),"last paid response would sacrifice preparation")
		owner.reactions_per_round = 2
		ok(not battle.reserved_by(owner,[foe]),"spare reaction preserves it")
		owner.reactions_per_round = 1
		battle.controller.action_locked = false
		ok(battle.cancel_wind(owner) and owner.spell_slots[1] == 2,"cancel with no refund")
		owner.skill_used_this_turn = false
		await battle.prepare_wind(owner,aim,centre,0)
		foe.position = centre
		owner["cast_cancelled"] = true
		await battle.check_prepared()
		ok(owner.skill_used_this_turn and owner.reaction_used and owner.spell_slots[1] == 2 and not battle.prepared(owner),"interruption refunds just the paid World slot")
		await battle.check_prepared()
		ok(owner.spell_slots[1] == 2,"refund once")
		foe.position = old
		var reader := Grove.member(battle,"enfina")
		var ability := PassiveDefinition.new()
		ability.reads_the_form = true
		reader.passives = [ability]
		reader.reaction_used = true
		reader.erase("free_reaction_spent")
		foe.studied = true
		ok(battle._can_react(reader,foe) and battle.free_against(reader,[owner,foe]) == foe,"studied in area permits response after paid one")
		ok(battle.free_against(reader,[owner]).is_empty(),"trigger-only enemy does not qualify")
		battle._spend_the_reaction(reader,foe)
		ok(reader.get("free_reaction_spent",false) and not battle._can_react(reader,foe),"free response spent once")
		var barrier := battle.board_fingerprint(reader)
		reader.erase("free_reaction_spent")
		ok(barrier != battle.board_fingerprint(reader),"even a free response prevents undo")
	battle.current_combatant = saved
	Campaign.evergrove = {}

func overtime(battle: Combat, hero: Dictionary, caster: Dictionary):
	var book := SkillDatabase.skills
	var foe: Dictionary = battle.combatants.filter(func(body): return body.side == 1 and not body.has("object"))[0]
	var burn := load("res://data/conditions/burn.tres")
	var poison := load("res://data/conditions/poisoned.tres")
	hero.max_hp = 3000
	hero.hp = 3000
	hero.temp_hp = 0
	hero.status_effects.clear()
	for delayed in [false,true]:
		var ticks := 0
		for n in 10:
			if n % 2 == 0:
				battle.round_number += 1
			if n == (1 if delayed else 0):
				hero.status_effects.append({"stat":"condition","condition":burn,"duration":5,"dot_base":9.0})
			var before: int = hero.hp
			await battle.start_of_turn_effects(hero)
			if hero.hp < before:
				ticks += 1
			battle.end_of_turn_effects(hero)
		ok(ticks == (8 if delayed else 9),"two turns each round and first eligible count",str(ticks))
	for key in ["poison_dart","burning_shot"]:
		battle.tie_tether(hero,"daylight",book.daylight)
		battle.lose_hp(hero,2,-1,{},"",Grove.impact(book[key]))
		for i in 3:
			battle.tick_condition_damage(hero,poison if key == "poison_dart" else burn,9.0,1.0,foe,null,Grove.tick(book[key]))
		ok(hero.tether.bar == 36,key+" impact and three ticks",str(hero.tether.bar))
	for shield in [0,1]:
		battle.tie_tether(hero,"daylight",book.daylight)
		hero.temp_hp = shield
		hero.status_effects = [
			{"stat":"condition","condition":poison,"duration":2,"full_duration":5,"source_id":foe.id,"dot_base":9.0},
			{"stat":"condition","condition":burn,"duration":3,"full_duration":5,"source_id":foe.id,"dot_base":9.0}]
		var index: int = battle.current_combatant
		battle.current_combatant = battle.combatants.find(foe)
		battle.catalyst(foe,book.catalyst.effects[0])
		battle.current_combatant = index
		ok(hero.tether.bar == (30 if shield == 0 else 42) and hero.status_effects[0].duration == 5,"Catalyst resolves protections independently",str(hero.tether.bar))
	hero.status_effects.clear()
	battle.tie_tether(hero,"restorative_aura",book.restorative_aura)
	var calm: ConditionDefinition = book.calm.effects[0].condition
	var composure := ConditionDefinition.new()
	composure.keeps_tether_when_hurt = true
	hero.status_effects.append({"stat":"condition","condition":composure,"duration":3})
	battle.lose_hp(hero,12)
	battle._tether_turn(hero)
	ok(hero.tether.bar == 48,"Composure keeps natural wear")
	hero.status_effects.clear()
	var blight := ConditionDefinition.new()
	blight.healing_taken_change = -0.5
	hero.status_effects.append({"stat":"condition","condition":blight,"duration":2})
	hero.hp = hero.max_hp - 4
	ok(battle._mend_by(hero,12) == 4,"Blight before cap")
	hero.hp -= 80
	ok(battle._mend_by(hero,12) == 6,"Blight below cap")
	hero.status_effects.clear()
	hero.temp_hp = 0
	battle.snap_tether(hero,"test")
	var other := Grove.member(battle,"cyrus")
	var held := battle.tie_tether(caster,"sleep",book.sleep)
	for victim in [hero,other]:
		victim.status_effects.append({"stat":"condition","condition":book.sleep.effects[0].condition,"tether_of":held,"duration":Combat.HELD_BY_TETHER,"held_by_tether":true,"ends_when_hit":true})
	battle.tick_condition_damage(hero,burn,9.0)
	ok(hero.status_effects.is_empty() and not other.status_effects.is_empty() and caster.has("tether"),"DoT wakes one, not the group")
	battle.snap_tether(caster,"test")
	ok(other.status_effects.is_empty(),"tether frees remaining sleeper")
	battle.tie_tether(caster,"daylight",book.daylight)
	await battle.apply_effect(caster,hero,book.calm.effects[0],book.calm)
	ok(caster.has("tether") and calm.immune_to_conditions.all(func(c): return battle.immune_to_condition(hero,c)),"Calm leaves tether intact and grants both immunities")
	battle.snap_tether(caster,"test")

func transition(battle: Combat):
	var p := Grove.member(battle,"prometheus")
	var origin: Vector2i = p.position
	var animal := Grove.map_bar("kindled_hound","prometheus","prometheus")
	animal.parts = [{"tile":origin,"hp":8}]
	var veil := Grove.begin("invisibility","cyrus",17.25)
	Grove.enter(battle)
	var who := Grove.member(battle,"cyrus")
	var pet := Grove.member(battle,"kindled_hound")
	ok(pet.get("hp") == 8 and battle.is_invisible(who),"single wounded Hound and concealed ally enter")
	if not pet.is_empty():
		pet.status_effects.append({"stat":"condition","condition":load("res://data/conditions/poisoned.tres"),"duration":2})
	Grove.close_round(battle,true)
	var kept := Grove.find("kindled_hound")
	ok(kept.get("bar") == 54 and kept.parts.size() == 1 and kept.parts[0].hp == 8 and kept.parts[0].conditions.size() == 1,"same Hound and condition return")
	ok(veil.seconds == 11.25,"invisibility pays one partial round")
	battle.snap_tether(p,"test")
	battle.set_hidden(who,false)
	Grove.records().clear()
	var patch := Grove.map_bar("light_void","prometheus")
	patch.map = "res://maps/another.tscn"
	patch.centre = origin
	patch.tiles = Grove.diamond(origin,3)
	Grove.enter(battle)
	ok(p.tether.get("off_map",false) and battle.zones.is_empty(),"no darkness on the wrong map")
	Grove.close_round(battle,true)
	ok(is_equal_approx(Grove.find("light_void").bar,58.8),"unloaded zone pays for the same round")
	battle.snap_tether(p,"test")
	Grove.records().clear()
