extends Node2D
## Short-lived effects: dust, dash streaks, sparks, rings and floating words.

const Kit := preload("res://scripts/art/kit.gd")

var parts: Array = []
var _font: Font


func _ready() -> void:
	z_index = 8
	_font = load("res://assets/fonts/YatraOne-Regular.ttf")


func _add(kind: String, p: Vector2, v: Vector2, life: float, col: Color, w: float, txt := "") -> void:
	parts.append({"k": kind, "p": p, "v": v, "t": 0.0, "max": life, "col": col, "w": w, "txt": txt})


func dust(pos: Vector2, dir: int = 0) -> void:
	for i in 6:
		_add("puff", pos + Vector2(randf_range(-7, 7), randf_range(-3, 1)),
			Vector2(dir * randf_range(10, 40) + randf_range(-26, 26), randf_range(-30, -8)),
			randf_range(0.25, 0.5), Color(1, 0.93, 0.82, 0.5), randf_range(1.4, 3.2))


func streak(pos: Vector2, dir: int) -> void:
	_add("line", pos + Vector2(randf_range(-8, 8), randf_range(-44, -6)), Vector2(-dir * randf_range(120, 220), 0),
		0.2, Color(1, 0.9, 0.7, 0.6), randf_range(1.0, 2.2))


func burst(pos: Vector2, col: Color = Color.WHITE, n := 12) -> void:
	for i in n:
		var a := randf() * TAU
		_add("line", pos, Vector2.from_angle(a) * randf_range(60, 210), randf_range(0.18, 0.42), col, randf_range(1.4, 3.0))
	_add("flash", pos, Vector2.ZERO, 0.12, col, 14.0)


func ring(pos: Vector2, col: Color, radius: float) -> void:
	_add("ring", pos, Vector2.ZERO, 0.35, col, radius)


func word(pos: Vector2, txt: String, col: Color, size := 14) -> void:
	_add("word", pos, Vector2(0, -26), 0.9, col, size, txt)


func _process(delta: float) -> void:
	for i in range(parts.size() - 1, -1, -1):
		var q: Dictionary = parts[i]
		q["t"] += delta
		q["p"] += q["v"] * delta
		if q["k"] != "word":
			q["v"] *= 1.0 - 3.0 * delta
		if q["t"] >= q["max"]:
			parts.remove_at(i)
	queue_redraw()


func _draw() -> void:
	for q in parts:
		var k: float = 1.0 - q["t"] / q["max"]
		var c: Color = q["col"]
		c.a *= k
		var p: Vector2 = q["p"]
		match q["k"]:
			"puff": draw_circle(p, q["w"] * (1.6 - k), Color(c, c.a * 0.7))
			"line": draw_line(p, p - q["v"] * 0.05, c, q["w"] * k, true)
			"ring": draw_arc(p, q["w"] * (1.0 - k * k) + 2.0, 0, TAU, 32, c, 2.5 * k + 0.5, true)
			"flash":
				for a in 4:
					var d: Vector2 = Vector2.from_angle(a * PI * 0.5 + 0.4) * q["w"] * (1.5 - k)
					draw_colored_polygon(PackedVector2Array([p + d, p + d.orthogonal() * 0.18, p - d.orthogonal() * 0.18]), Color(1, 1, 1, k))
			"word":
				var pos := p + Vector2(-60, 0)
				draw_string_outline(_font, pos, q["txt"], HORIZONTAL_ALIGNMENT_CENTER, 120, int(q["w"]), 4, Color(0.05, 0.02, 0.06, minf(1.0, k * 2.0)))
				draw_string(_font, pos, q["txt"], HORIZONTAL_ALIGNMENT_CENTER, 120, int(q["w"]), Color(q["col"], minf(1.0, k * 2.0)))
