extends Control
## Radial manga speed lines. Seeded, so the burst is identical on every run.

@export var line_count: int = 150
@export var inner_ratio: float = 0.16
@export var max_width: float = 10.0
@export var focus: Vector2 = Vector2(0.5, 0.42)
@export var ink: Color = Color(0.04, 0.04, 0.05, 1.0)
@export var seed_value: int = 20261213


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	resized.connect(queue_redraw)
	queue_redraw()


func _draw() -> void:
	var sz: Vector2 = size
	if sz.x < 4.0 or sz.y < 4.0:
		return
	var centre: Vector2 = sz * focus
	var diag: float = sz.length()
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	for i in line_count:
		var ang: float = rng.randf() * TAU
		var dir := Vector2(cos(ang), sin(ang))
		var inner: float = diag * inner_ratio * rng.randf_range(0.55, 1.5)
		var outer: float = diag * rng.randf_range(0.72, 1.15)
		var taper: float = 1.0 - clampf(inner / (diag * 0.55), 0.0, 1.0)
		var w: float = clampf(rng.randf_range(0.7, max_width) * (0.35 + taper), 0.7, max_width)
		draw_line(centre + dir * inner, centre + dir * outer, ink, w, true)
