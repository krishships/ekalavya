extends Control
## Screentone: a halftone dot grid that grows towards the edges of the screen.
## Drawn once and redrawn only when the node is resized.

@export var dot_spacing: float = 15.0
@export var min_dot: float = 0.5
@export var max_dot: float = 4.4
@export var fade_radius: float = 1.25
@export var ink: Color = Color(0.05, 0.05, 0.06, 1.0)


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	resized.connect(queue_redraw)
	queue_redraw()


func _draw() -> void:
	var sz: Vector2 = size
	if sz.x < 4.0 or sz.y < 4.0:
		return
	var centre: Vector2 = sz * 0.5
	var reach: float = maxf(sz.length() * 0.5 * fade_radius, 1.0)
	var y: float = dot_spacing * 0.5
	while y < sz.y:
		var x: float = dot_spacing * 0.5
		while x < sz.x:
			var d: float = clampf(Vector2(x, y).distance_to(centre) / reach, 0.0, 1.0)
			var r: float = lerpf(min_dot, max_dot, pow(d, 1.7))
			if r > 0.4:
				draw_circle(Vector2(x, y), r, ink)
			x += dot_spacing
		y += dot_spacing
