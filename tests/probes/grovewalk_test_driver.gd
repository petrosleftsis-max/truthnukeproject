extends "res://StealthHarness.gd"
## Runs the designer's layout as it is in the disposable harness. No scene
## or setup is added to it. The launch, equipment and gate calls are real.
const Trial = preload("res://combat/EnfinaTrial.gd")
const Picker = preload("res://ui/technique_picker.gd")
const Grove = preload("res://campaign/Evergrove.gd")

func suite() -> String:
	return "grovewalk"

func run_sections():
	Campaign.reset()
	Campaign.current_map = "res://maps/evergrove.tscn"
	Campaign.set_party(["enfina","cyrus","prometheus","alithia"],18)
	var scene = load("res://scenes/exploration.tscn").instantiate()
	get_tree().root.add_child(scene)
	await settle(8)
	scene.end_blocking_interaction()
	ok(scene._tile_map != null and Trial.in_grove(),"actual orchard map loaded")
	ok(Campaign.choose_techniques(Trial.DEFAULTS),"real Evergrove trial condition")
	var pause = load("res://ui/pause_ui.tscn").instantiate()
	add_child(pause)
	var picker = Picker.open(pause,"")
	picker.edit(Trial.DEFAULTS,false)
	await settle()
	var switches: Array = picker.find_children("*","CheckBox",true,false)
	ok(switches.size() == 1 and switches[0].text == "Prepared Wind Shot" and not switches[0].button_pressed,"only preparation is optional")
	var frame = picker._title.get_parent().get_parent()
	for button in switches:
		ok(frame.get_global_rect().encloses(button.get_global_rect()),"checkbox inside panel",button.text)
	picker._footer.pressed.emit()
	await settle()
	ok(not Campaign.evergrove.ready and SkillDatabase.skills.kindled_hound.tether_strength == 60,"standard effects without preparation")
	pause.queue_free()
	await settle()
	Campaign.knows_every_spell_here = true
	Campaign.set_prepared("alithia",["elemental_ward","daylight","detect_magic"],[])
	Campaign.set_prepared("prometheus",["light_void","wall_of_stone","wind_shot"],[])
	var actions = load("res://exploration/GroveMap.gd")
	var actions_before := Campaign.gates_spent_outside.duplicate(true)
	var warded: bool = actions.party_cast(scene,"alithia","elemental_ward","enfina",Damage.Type.FIRE)
	ok(warded,"pre-cast Fire ward",OutsideMoves.refusal(scene,"alithia","elemental_ward"))
	if warded:
		ok(actions_before != Campaign.gates_spent_outside,"paid for the ward")
		var active := Grove.find("elemental_ward")
		Grove.advance(12)
		var event := Campaign.snapshot(Campaign.current_map,scene.party_position())
		var copy = bytes_to_var(var_to_bytes(event))
		ok(copy.evergrove.effects.any(func(record): return record.uid == active.uid and is_equal_approx(record.bar,48.0)),"plain save record, exact wear")
	var details: String = load("res://ui/combat_ui.gd").details_of(SkillDatabase.skills.elemental_ward,OutsideMoves._entry_of("alithia"))
	ok(details.contains("60 s · 10 rounds") and details.contains("1 round = 6 seconds"),"inspection uses time first outside combat")
	var where := OutsideMoves.member_tile(scene,"prometheus")
	var placed := false
	for tile in Grove.diamond(where,4):
		if scene.is_walkable(scene._middle_of(tile)) and actions.place(scene,"prometheus","light_void",tile,tile):
			placed = true
			break
	ok(placed,"Light Void on the actual map",OutsideMoves.refusal(scene,"prometheus","light_void"))
	if placed:
		var patch := Grove.find("light_void")
		ok(scene.light.level_at(patch.centre) == Light.Level.DARK,"local darkness is applied")
		var initial: float = patch.bar
		scene.begin_blocking_interaction()
		await settle(3)
		ok(patch.bar == initial,"menu hold freezes the clock")
		scene.end_blocking_interaction()
		await settle(3)
		ok(patch.bar < initial,"clock resumes")
	scene.queue_free()
	await settle()
	Campaign.reset()
