extends Node2D
## A chest or a bow lying in the world, drawn in ink with a little float.

const INK := Color(0.05, 0.05, 0.06, 1)
const RED := Color(0.78, 0.16, 0.12, 1)
const PAPER := Color(0.98, 0.976, 0.96, 1)

@export var kind := "chest"
var _t := 0.0


func _process(delta: float) -> void:
	_t += delta
	queue_redraw()


func _draw() -> void:
	var bob := sin(_t * 2.4) * 2.0
	# a ring of ink dots so the pickup reads from across the panel
	for i in 8:
		var a := _t * 0.9 + TAU * float(i) / 8.0
		var p := Vector2(cos(a) * 26.0, sin(a) * 12.0 - 12.0 + bob)
		draw_circle(p, 1.4, Color(0.78, 0.16, 0.12, 0.55))

	if kind == "chest":
		# a wooden box, ink outline, a red band
		draw_rect(Rect2(-18, -8 + bob, 36, 20), PAPER, true)
		draw_rect(Rect2(-18, -8 + bob, 36, 20), INK, false, 2.5)
		draw_rect(Rect2(-18, -16 + bob, 36, 9), INK, true)
		draw_line(Vector2(-18, -6 + bob), Vector2(18, -6 + bob), RED, 3.0)
		draw_rect(Rect2(-3, -6 + bob, 6, 8), RED, true)
		draw_line(Vector2(-18, -16 + bob), Vector2(18, -16 + bob), INK, 2.5)
	else:
		# the bow: a long recurve arc and its string, upright
		draw_arc(Vector2(2, 0 + bob), 20.0, -1.45, 1.45, 22, INK, 3.2, true)
		draw_line(Vector2(5, -19 + bob), Vector2(5, 19 + bob), Color(0.1, 0.1, 0.12, 0.9), 1.4)
		draw_line(Vector2(1, -6 + bob), Vector2(1, 6 + bob), RED, 3.0)
		# an arrow standing beside it
		draw_line(Vector2(-14, 12 + bob), Vector2(-14, -14 + bob), INK, 2.0)
		draw_colored_polygon(PackedVector2Array([
			Vector2(-14, -20 + bob), Vector2(-18, -12 + bob), Vector2(-10, -12 + bob)]), INK)
