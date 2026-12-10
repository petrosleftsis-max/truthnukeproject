extends CheckButton
## Whether a fight's grid lines stay up (GameSettings.grid_always), for anybody who likes to count tiles: on the title screen's Options
## and the pause menu's, saved between runs (the designer, 2026-12-10: "just put the grid button in the settings instead" - it was a
## button by the top of the fight's screen). Preloaded where it is used, so no class_name.


func _init():
	name = "GridToggle"
	text = "Grid lines always shown"
	tooltip_text = "In a fight, the grid's lines stay up. Off, they show only near the pointer while moving or aiming"
	button_pressed = GameSettings.grid_always()
	toggled.connect(func(on: bool): GameSettings.set_grid_always(on))
