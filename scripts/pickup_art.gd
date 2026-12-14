extends Node2D
## Draws a chest or a bow lying in the world.

@export var kind := "chest"


func _ready() -> void:
	queue_redraw()


func _draw() -> void:
	if kind == "chest":
		draw_rect(Rect2(-18, -10, 36, 22), Color(0.45, 0.3, 0.16, 1), true)
		draw_rect(Rect2(-18, -10, 36, 22), Color(0.1, 0.08, 0.06, 1), false, 2.0)
		draw_rect(Rect2(-18, -18, 36, 10), Color(0.55, 0.38, 0.2, 1), true)
		draw_rect(Rect2(-18, -18, 36, 10), Color(0.1, 0.08, 0.06, 1), false, 2.0)
		draw_rect(Rect2(-3, -8, 6, 8), Color(0.92, 0.72, 0.2, 1), true)
	else:
		# a bow standing on its lower tip
		draw_arc(Vector2(0, 0), 18.0, -1.5, 1.5, 20, Color(0.48, 0.29, 0.16, 1), 3.0)
		draw_line(Vector2(1, -17), Vector2(1, 17), Color(0.9, 0.9, 0.85, 1), 1.0)
		draw_line(Vector2(-1, -17), Vector2(-1, 17), Color(0.1, 0.08, 0.06, 1), 1.0)
