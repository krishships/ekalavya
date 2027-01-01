extends StaticBody2D
## An ink wall: a black slab that blocks the way until an arrow hits it.

const INK := Color(0.05, 0.05, 0.06, 1)
const RED := Color(0.78, 0.16, 0.12, 1)

var alive := true
var _t := 0.0
var w := 28.0
var h := 90.0


func setup(pos: Vector2, size: Vector2) -> void:
	position = pos
	w = size.x
	h = size.y
	var cs := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = size
	cs.shape = rect
	cs.position = Vector2(0, -size.y * 0.5)
	add_child(cs)


func _process(delta: float) -> void:
	_t += delta
	if not alive:
		modulate.a = maxf(0.0, modulate.a - delta * 4.0)
		if modulate.a <= 0.0:
			queue_free()
	queue_redraw()


func _draw() -> void:
	var wob := sin(_t * 3.0) * 1.5
	# a slab of wet ink with a red seal in the middle
	draw_rect(Rect2(-w * 0.5 + wob, -h, w, h), INK, true)
	for i in 5:
		var yy := -h + 10.0 + float(i) * (h - 20.0) / 4.0
		draw_line(Vector2(-w * 0.5 + wob + 4, yy), Vector2(w * 0.5 + wob - 4, yy + 3),
			Color(0.98, 0.976, 0.96, 0.16), 1.4)
	draw_rect(Rect2(-6 + wob, -h * 0.55, 12, 12), RED, true)


func die() -> void:
	if not alive:
		return
	alive = false
	collision_layer = 0
