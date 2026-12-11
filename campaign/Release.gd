extends RefCounted
class_name Release
## Whether this is the build for the public itch page: the export presets' "public_build" feature, which only the "... Release"
## presets carry (tools/release.sh --release; the designer, 2026-11-19, docs/itch_release_proposals.md).
##
## Named "public_build", not "release": Godot gives every export made from a release template a "release" feature of its own, so
## asking for that one hid Arena Mode, the demos and the Card Game from the playtest build too (the designer, 2026-11-27: "i cant
## find access to arena, dungeon and card mode").
##
## In the public build (the designer, 2026-11-27: "only the Play section and the first stages of arena and anything else i tell
## you", "No art or sound you have generated"): the title screen has Play, the saves, Arena Mode with its first stages only
## (PUBLIC_ARENA_STAGES), Options and Exit (MainMenu, LevelSelect); every stand-in sound is silent (PlaceholderSounds); and
## no minigame but the stealth and the quick times is there - no point-and-click picture, hack or card game (plays_minigames;
## 2026-12-07). The playtest build, the editor and the tests have everything.

## How many of Arena Mode's stages the public build offers, from the top of its list.
const PUBLIC_ARENA_STAGES := 3

## Stand-in sounds still heard in the public build, by PlaceholderSounds' names. Empty: every one of them is silent (the
## designer, 2026-11-27: "No art or sound you have generated"; until then the stand-in footsteps were kept).
const STAND_INS_KEPT: Array[String] = []

## Picture files I made as stand-ins (the designer, 2026-11-27: "No art or sound you have generated (except for the simple
## placeholder for the slots that are unfilled)"): in the public build each shows the plain stand-in picture in its place
## (picture). Add one here whenever a stand-in is a file rather than drawn in code. The Sacred Tree's and the Rotten Fruit's are
## the designer's own (2026-12-11), so they are not here.
const GENERATED_PICTURES: Array[String] = [
	"res://art/objects/door_icon.png",
	"res://art/objects/door_sheet.png",
	"res://art/objects/gate_nade_ground_sheet.png",
	"res://art/objects/lying_item_sheet.png",
]
## The plain stand-in picture: a grey checker (docs/itch_release_proposals.md, 4).
const STAND_IN_PICTURE := "res://art/placeholders/stand_in.png"

## For a suite: behave as the public build would, in the editor or the harness.
static var pretend := false


## Whether this is the public build.
static func on() -> bool:
	return pretend or OS.has_feature("public_build")


## Whether the stand-in sound `event` is silent here: in the public build, all but those kept.
static func silences(event: String) -> bool:
	return on() and not STAND_INS_KEPT.has(event)


## `texture` as this build shows it: in the public build, one of my stand-in picture files (GENERATED_PICTURES) is the plain
## stand-in picture instead; anything else is itself.
static func picture(texture: Texture2D) -> Texture2D:
	if texture == null or not on() or not GENERATED_PICTURES.has(texture.resource_path):
		return texture
	return load(STAND_IN_PICTURE)


## Of Arena Mode's `encounters`, those this build offers: every one, or the public build's first few.
static func arena_stages(encounters: Array) -> Array:
	var offered := encounters.filter(func(encounter): return encounter != null)
	return offered.slice(0, PUBLIC_ARENA_STAGES) if on() else offered


## Whether this build has the minigames: not the public build, which keeps only the stealth and the quick times (the designer,
## 2026-12-07: "For the public release we are not going to include the point and click stuff since no art for them yet", then
## "don't include any of the minigames (except stealth) into the public release yet either", then "The quick time event one
## should be fine actually"). There:
## - the point-and-click pictures' scenes are left out by the presets' Exclude Filter (pictures/*.tscn);
## - whatever on a map is there only to be looked at closely or hacked is taken off it (take_minigames_off): a
##   PictureInteractable, and any Interactable with a hack;
## - a hack is nobody's move (keeps_skill: Prometheus's Hack), and Hacking.run walks away at once if anything still asks - the
##   card game, the main hacking minigame, with it (it was off the title screen already).
static func plays_minigames() -> bool:
	return not on()


## Whether `skill` is in anybody's kit in this build: every one, but in the public build not a hack (EffectType.HACK), which
## is a minigame. Asked wherever a kit is read: Combat.fighting_skills, OutsideMoves.moves_of, the character sheet, the glossary.
static func keeps_skill(skill: SkillDefinition) -> bool:
	if skill == null or plays_minigames():
		return true
	return not skill.effects.any(func(effect): return effect != null and effect.type == EffectDefinition.EffectType.HACK)


## Of skill `keys`, those this build keeps (keeps_skill); a key that names no skill is kept, for whoever reads it to judge.
static func kept_skills(keys: Array) -> Array:
	return keys.filter(func(key): return keeps_skill(SkillDatabase.skills.get(key)))


## In the public build, everything on `map` that is only a minigame taken off it before it enters the tree, so nothing
## gathers or offers it (ExplorationScene._build_map, beside OnlyWithFlag.apply_in): a PictureInteractable (the laboratory's
## Workbench) and any Interactable with a hack (the laboratory's Warded Archive, Vault Terminal and the rest). The names of
## those that went.
static func take_minigames_off(map: Node) -> Array:
	var going: Array[Node] = []
	if not plays_minigames():
		_gather_minigames(map, going)
	var names := []
	for node in going:
		names.append(String(node.name))
		var parent := node.get_parent()
		if parent != null:
			parent.remove_child(node)
		node.free()
	return names


static func _gather_minigames(node: Node, going: Array[Node]):
	for child in node.get_children():
		if child is PictureInteractable or (child is Interactable and child.hack != null):
			going.append(child)
		else:
			_gather_minigames(child, going)
