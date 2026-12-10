@tool
@icon("res://art/editor_icons/work_board.svg")
extends Interactable
class_name WorkBoard
## A board with work for pay on it (docs/proposals_2026-12-10_quests.md, Q12). Every quest whose Kind is Work and whose Board is this one's
## hangs here as a notice - a name, a sum, a place - once what it waits for is so. A notice is taken here, and its pay had here once it is
## done. A placeholder board until it has a picture (Texture).

## Which board it is, as the quests' Board names it. Several may be the same one, in different towns.
@export var board: String = "board"
## What heads its notices.
@export var board_title: String = "Work"


func _init():
	prompt = "Read the board"


func interact(scene: Node):
	# Over a network, one read by the other machine's player opens there.
	var player := Net.player_now()
	if Net.plays_afar(player):
		Net.board_afar(player, board, board_title)
		return
	WorkBoardPanel.open_over(scene, board, board_title)


func _draw():
	super()
	if texture != null or sprite_frames != null:
		return
	var tile := float(Grid.TILE_SIZE)
	var face := Rect2(-tile * 0.42, -tile * 0.62, tile * 0.84, tile * 0.56)
	for x in [-0.32, 0.32]:
		draw_rect(Rect2(tile * x - 6, -tile * 0.1, 12, tile * 0.42), Color("4b3524"))
	draw_rect(face, Color("6f5136"))
	draw_rect(face, Color("3a281a"), false, 6.0)
	for note in [Rect2(-0.34, -0.54, 0.2, 0.26), Rect2(-0.08, -0.56, 0.18, 0.2), Rect2(0.15, -0.52, 0.2, 0.3), Rect2(-0.1, -0.3, 0.2, 0.18)]:
		var paper := Rect2(note.position * tile, note.size * tile)
		draw_rect(paper, Color("e8dcc0"))
		for i in 2:
			var y := paper.position.y + paper.size.y * (0.4 + 0.25 * i)
			draw_line(Vector2(paper.position.x + 5, y), Vector2(paper.end.x - 5, y), Color("5a4a36"), 2.0)
