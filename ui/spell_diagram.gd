extends Control
## A spell on open ground, aimed east at full reach. PROPOSAL colours and dimensions.
const ORIGIN := Vector2i.ZERO
var reach := []
var affected := []


func show_spell(skill: SkillDefinition):
	reach.clear()
	affected.clear()
	visible = not skill.outside_only()
	if not visible:
		return
	var distance := skill.max_range
	var aim := Vector2i.RIGHT * distance
	for tile in Combat.get_diamond_tiles(ORIGIN, distance):
		if absi(tile.x) + absi(tile.y) >= skill.min_range:
			reach.append(tile)
	match skill.aoe_shape:
		SkillDefinition.AoEShape.LINE:
			affected = Combat.get_line_tiles(ORIGIN, aim, skill.aoe_radius, skill.aoe_width)
		SkillDefinition.AoEShape.CONE:
			affected = Combat.get_cone_tiles(ORIGIN, aim, skill.aoe_radius)
		_:
			affected = Combat.get_diamond_tiles(aim, skill.aoe_radius)
	queue_redraw()


func _draw():
	var bounds := Rect2i(ORIGIN, Vector2i.ONE)
	for tile in reach + affected:
		bounds = bounds.merge(Rect2i(tile, Vector2i.ONE))
	var step := minf(19.0, minf(size.x / bounds.size.x, size.y / bounds.size.y))
	var start := (size - Vector2(bounds.size) * step) * 0.5 - Vector2(bounds.position) * step
	var square := Vector2.ONE * step
	for tile in reach:
		draw_rect(Rect2(start + Vector2(tile) * step, square * 0.88), Color("437496"))
	for tile in affected:
		draw_rect(Rect2(start + Vector2(tile) * step, square * 0.91), Color("efb85c"))
	draw_circle(start + square * 0.44, step * 0.35, Color.WHITE)
	# PROPOSAL magnify a distant impact in the spare margin.
	if step < 7 and affected.size() > 1 and affected.size() <= 41 and size.x > 320:
		var centre := Vector2.ZERO
		for tile in affected:
			centre += Vector2(tile)
		centre /= affected.size()
		for tile in affected:
			var point := Vector2(size.x - 56, size.y * 0.5) + (Vector2(tile) - centre) * 10
			draw_rect(Rect2(point, Vector2(9, 9)), Color("efb85c"))
