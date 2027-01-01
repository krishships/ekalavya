extends Node2D
## Wind: leaves and ink flecks drifting across the panel. Cheap, drawn in code,
## so the page never looks like a still photograph.

const LEAF_COL := Color(0.05, 0.05, 0.06, 0.45)
const RED_COL := Color(0.78, 0.16, 0.12, 0.55)

var leaves: Array = []
var t := 0.0
var wind := 26.0


func _ready() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 4242
	for i in 26:
		leaves.append({
			"p": Vector2(rng.randf_range(0.0, 640.0), rng.randf_range(-10.0, 360.0)),
			"v": Vector2(rng.randf_range(14.0, 40.0), rng.randf_range(-8.0, 12.0)),
			"r": rng.randf_range(0.0, TAU),
			"spin": rng.randf_range(-2.0, 2.0),
			"s": rng.randf_range(2.0, 4.5),
			"red": rng.randf() < 0.18,
		})


func _process(delta: float) -> void:
	t += delta
	# a slow gust, so the whole page breathes
	var gust := 1.0 + sin(t * 0.6) * 0.6
	for l in leaves:
		l["p"] += l["v"] * gust * delta
		l["r"] += l["spin"] * delta
		l["p"].y += sin(t * 2.0 + l["r"]) * 6.0 * delta
		if l["p"].x > 660.0:
			l["p"].x = -20.0
			l["p"].y = randf_range(-10.0, 340.0)
		if l["p"].y > 370.0:
			l["p"].y = -10.0
	queue_redraw()


func _draw() -> void:
	for l in leaves:
		var s: float = l["s"]
		var r: float = l["r"]
		var c: Color = RED_COL if l["red"] else LEAF_COL
		# a leaf is two tapered strokes, so it flutters as it turns
		var a := Vector2(cos(r), sin(r)) * s
		draw_line(l["p"] - a, l["p"] + a, c, 1.4, true)
		draw_line(l["p"] - a * 0.4 + Vector2(0, 0.8), l["p"] + a * 0.4, c, 1.0, true)
