extends Node2D
## Short-lived ink effects: dash streaks, landing dust, arrows, hit bursts.
## Drawn on top of the page and redrawn every frame, so the page itself can
## stay static and cheap.

const INK := Color(0.05, 0.05, 0.06, 1)
const RED := Color(0.78, 0.16, 0.12, 1)

var aim_on := false
var aim_from := Vector2.ZERO
var aim_dir := 1.0
var aim_angle := 0.0
var parts: Array = []     # {p, v, life, max, col, w, kind}
var arrows: Array = []    # {p, v, life}


func dust(pos: Vector2, dir: int = 0) -> void:
	for i in 4:
		parts.append({
			"p": pos + Vector2(randf_range(-6, 6), randf_range(-3, 1)),
			"v": Vector2(dir * randf_range(10, 40) + randf_range(-14, 14), randf_range(-34, -10)),
			"life": 0.0, "max": randf_range(0.25, 0.5),
			"col": Color(0.05, 0.05, 0.06, 0.55), "w": randf_range(1.0, 2.2), "kind": 0,
		})


func streak(pos: Vector2, dir: int) -> void:
	parts.append({
		"p": pos + Vector2(randf_range(-8, 8), randf_range(-34, -4)),
		"v": Vector2(-dir * randf_range(40, 90), randf_range(-6, 6)),
		"life": 0.0, "max": 0.22,
		"col": Color(0.05, 0.05, 0.06, 0.45), "w": randf_range(1.0, 2.0), "kind": 1,
	})


func burst(pos: Vector2, col: Color = INK) -> void:
	for i in 10:
		var a := randf() * TAU
		parts.append({
			"p": pos,
			"v": Vector2(cos(a), sin(a)) * randf_range(40, 130),
			"life": 0.0, "max": randf_range(0.2, 0.42),
			"col": col, "w": randf_range(1.5, 3.0), "kind": 0,
		})


func arrow(pos: Vector2, dir: int) -> void:
	arrows.append({"p": pos, "v": Vector2(dir * 620.0, 0.0), "life": 0.0})


func _process(delta: float) -> void:
	for i in range(parts.size() - 1, -1, -1):
		var q: Dictionary = parts[i]
		q["life"] += delta
		q["p"] += q["v"] * delta
		q["v"].y += 240.0 * delta
		if q["life"] >= q["max"]:
			parts.remove_at(i)
	for i in range(arrows.size() - 1, -1, -1):
		var a: Dictionary = arrows[i]
		a["life"] += delta
		a["p"] += a["v"] * delta
		if a["life"] > 0.55:
			arrows.remove_at(i)
	queue_redraw()


func _draw() -> void:
	if aim_on:
		# the shot line: 12 dots that fade with distance
		for i in 12:
			var dv := Vector2(aim_dir * cos(aim_angle), sin(aim_angle))
			var p: Vector2 = aim_from + dv * (30.0 + float(i) * 26.0)
			if p.x < 6.0 or p.x > 634.0 or p.y < 6.0 or p.y > 354.0:
				break
			draw_circle(p, 2.0, Color(0.05, 0.05, 0.06, 0.55 - float(i) * 0.035))
		draw_circle(aim_from + Vector2(aim_dir * cos(aim_angle), sin(aim_angle)) * 30.0, 3.0, RED)

	for a in arrows:
		var p: Vector2 = a["p"]
		var d := signf(a["v"].x)
		var k: float = clampf(1.0 - float(a["life"]) / 0.55, 0.0, 1.0)
		# the trail fades out behind the shaft
		for i in 5:
			var seg := 34.0 + float(i) * 16.0
			draw_line(p - Vector2(d * seg, 0), p - Vector2(d * (seg + 14.0), 0),
				Color(0.05, 0.05, 0.06, 0.16 * k * (1.0 - float(i) / 6.0)), 1.4, true)
		# shaft, head, and two fletching strokes
		draw_line(p, p - Vector2(d * 24.0, 0), INK, 2.2, true)
		draw_colored_polygon(PackedVector2Array([
			p + Vector2(d * 6.0, 0), p - Vector2(d * 5.0, -4.5), p - Vector2(d * 5.0, 4.5)]), INK)
		draw_line(p - Vector2(d * 18.0, 0), p - Vector2(d * 24.0, -4.0), INK, 1.8, true)
		draw_line(p - Vector2(d * 18.0, 0), p - Vector2(d * 24.0, 4.0), INK, 1.8, true)
		# a red fletching tick, the one accent colour on the arrow
		draw_line(p - Vector2(d * 14.0, 0), p - Vector2(d * 18.0, -3.0), RED, 1.8, true)
	for q in parts:
		var k: float = 1.0 - float(q["life"]) / float(q["max"])
		var c: Color = q["col"]
		c.a *= k
		if int(q["kind"]) == 1:
			draw_line(q["p"], q["p"] + q["v"] * 0.05, c, q["w"], true)
		else:
			draw_circle(q["p"], q["w"] * k, c)
