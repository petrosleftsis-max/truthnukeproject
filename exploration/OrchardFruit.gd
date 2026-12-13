@tool
extends Interactable
class_name OrchardFruit
## A curiosity on a map. Its reach comes from the same resource as in a fight.
## The player can leave it here and try it again. PROPOSAL prompt and wording.
const FRUIT: BattleObjectDefinition = preload("res://data/objects/rotten_fruit.tres")


func _init():
	prompt = "Use Rotten Fruit"
	var image := AtlasTexture.new()
	image.atlas = FRUIT.map_sprite
	image.region = Rect2(Vector2.ZERO, image.atlas.get_size() * Vector2(0.5, 1))
	texture = image


static func message() -> String:
	return "Nobody within %d tiles seems willing to eat this." % FRUIT.thrown_as.max_range


func interact(scene: Node):
	if scene != null and scene.has_method("log_message"):
		scene.log_message(message() + "\n")
