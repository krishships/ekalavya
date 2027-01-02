extends Node2D
## The shot line: a sparse dotted guide in lime and soft red that shows exactly
## where the arrow will go while the bow is drawn. Very low density, fades out.

const LIME := Color(0.72, 0.94, 0.42)
const RED := Color(0.92, 0.42, 0.34)

var player: CharacterBody2D
var page: Node
var t := 0.0


func _process(delta: float) -> void:
	t += delta
	queue_redraw()


func _draw() -> void:
	# the arrow quiver: one icon per arrow left, top-left corner
	if page != null:
		var n: int = int(page.ammo)
		var font: Font = load("res://assets/fonts/PixelOperator8-Bold.ttf")
		for i in n:
			var x: float = 22.0 + float(i) * 11.0
			draw_line(Vector2(x, 34), Vector2(x, 22), Color("ffe8c2"), 1.6)
			draw_colored_polygon(PackedVector2Array([Vector2(x, 18), Vector2(x - 3, 24), Vector2(x + 3, 24)]), Color("f0a04b"))
		draw_string(font, Vector2(22, 48), "x%d" % n, HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color("c6b4ad"))
	if player == null or not player.drawing:
		return
	var from: Vector2 = player.global_position + Vector2(0, -40)
	var d: Vector2 = player.aim_dir()
	if d.length() < 0.01:
		return
	# sparse dots: 14 px apart, starting 26 px out, drifting with time
	var step := 14.0
	var n := 34
	for i in n:
		var dist: float = 26.0 + float(i) * step
		var p: Vector2 = from + d * dist
		if p.x < 4.0 or p.x > 636.0 or p.y < 4.0 or p.y > 356.0:
			break
		var k: float = float(i) / float(n)
		var a: float = (0.34 - k * 0.30) * (0.75 + 0.25 * sin(t * 6.0 + float(i) * 0.4))
		var col: Color = LIME.lerp(RED, k)
		col.a = maxf(a, 0.0)
		draw_circle(p, 1.5, col)
	# a tiny mark at the muzzle
	draw_circle(from + d * 18.0, 2.0, Color(LIME, 0.5))
