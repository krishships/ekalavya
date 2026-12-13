extends Control
## Radial manga speed lines. Seeded, so the burst is identical on every run.
## Lines start outside an ellipse around the focus point, so the centre of
## the screen stays clean and the title stays readable.

@export var line_count: int = 110
@export var clear_ratio: Vector2 = Vector2(0.52, 0.40)
@export var max_width: float = 7.0
@export var focus: Vector2 = Vector2(0.5, 0.40)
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
	var a: float = sz.x * clear_ratio.x
	var b: float = sz.y * clear_ratio.y
	var diag: float = sz.length()
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	for i in line_count:
		var ang: float = rng.randf() * TAU
		var dir := Vector2(cos(ang), sin(ang))
		# distance from the focus to the ellipse edge in this direction
		var denom: float = sqrt(pow(dir.x / a, 2.0) + pow(dir.y / b, 2.0))
		var edge: float = 1.0 / maxf(denom, 0.0001)
		var inner: float = edge * rng.randf_range(1.02, 1.5)
		var outer: float = diag * rng.randf_range(0.78, 1.2)
		if outer <= inner:
			continue
		var taper: float = clampf(edge / (diag * 0.35), 0.25, 1.0)
		var w: float = clampf(rng.randf_range(0.6, max_width) * taper, 0.6, max_width)
		draw_line(centre + dir * inner, centre + dir * outer, ink, w, true)
