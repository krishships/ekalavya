extends Control
## The map of Act I: a hand-drawn route across the forest edge, one stop per
## manga panel. Opened with M (or the MAP button); pauses the level while open.

const INK := Color(0.05, 0.05, 0.06, 1)
const RED := Color(0.78, 0.16, 0.12, 1)
const PAPER := Color(0.976, 0.965, 0.937, 1)

const STOPS := [
	{"name": "I  THE ROAD", "sub": "the village gate"},
	{"name": "II  SNOW LINE", "sub": "the first slip"},
	{"name": "III  THE GALLERY", "sub": "watchers on the ledges"},
	{"name": "IV  THE CLIMB", "sub": "snow, higher"},
	{"name": "V  THE CHEST", "sub": "what was left behind"},
	{"name": "VI  THE BOW", "sub": "the top of the last wall"},
]

# map positions of the six stops, in page space of the map card
const PTS := [
	Vector2(84, 250), Vector2(176, 196), Vector2(268, 232),
	Vector2(356, 160), Vector2(448, 214), Vector2(544, 120),
]

var page: Node
var font: Font
var t := 0.0
var visited: Array = []
var current := 0


func _ready() -> void:
	size = Vector2(640, 360)
	position = Vector2.ZERO
	process_mode = Node.PROCESS_MODE_ALWAYS
	mouse_filter = Control.MOUSE_FILTER_STOP
	font = load("res://assets/fonts/PixelOperator8-Bold.ttf")
	visible = false


func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_M or event.keycode == KEY_ESCAPE:
			page._toggle_map()
			get_viewport().set_input_as_handled()
	elif event is InputEventMouseButton and event.pressed:
		page._toggle_map()
		get_viewport().set_input_as_handled()


func open(vis: Array, cur: int) -> void:
	visited = vis
	current = cur
	visible = true
	t = 0.0
	queue_redraw()


func _process(delta: float) -> void:
	if visible:
		t += delta
		queue_redraw()


func _draw() -> void:
	# paper over the level
	draw_rect(Rect2(0, 0, 640, 360), Color(0.949, 0.937, 0.91, 0.94), true)

	# the map card
	var card := Rect2(28, 34, 584, 292)
	draw_rect(card, PAPER, true)
	draw_rect(card, INK, false, 3.0)
	# inner rule
	draw_rect(card.grow(-6), Color(0.05, 0.05, 0.06, 0.35), false, 1.0)

	# title
	draw_string(font, Vector2(card.position.x + 16, card.position.y + 24),
		"THE FOREST EDGE", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, INK)
	draw_string(font, Vector2(card.position.x + 16, card.position.y + 40),
		"ACT I  -  ROUTE OF THE SIX PANELS", HORIZONTAL_ALIGNMENT_LEFT, -1, 8,
		Color(0.35, 0.35, 0.38, 1))

	# river: a lazy wash behind the route
	var river := PackedVector2Array()
	for i in 30:
		var x := card.position.x + 10.0 + float(i) * 19.0
		river.append(Vector2(x, 300.0 + sin(float(i) * 0.7) * 9.0))
	for i in range(29, -1, -1):
		var x2 := card.position.x + 10.0 + float(i) * 19.0
		river.append(Vector2(x2, 316.0 + sin(float(i) * 0.7) * 9.0))
	draw_colored_polygon(river, Color(0.16, 0.28, 0.36, 0.10))

	# the route: a dashed brush line through the stops
	for i in STOPS.size() - 1:
		_dash(PTS[i] + Vector2(0, 0), PTS[i + 1], Color(0.05, 0.05, 0.06, 0.55), 2.0, 9.0, 6.0)

	# stops
	for i in STOPS.size():
		var p: Vector2 = PTS[i]
		var done: bool = i < visited.size() and bool(visited[i])
		var here: bool = i == current
		if here:
			var r := 13.0 + sin(t * 4.0) * 2.0
			draw_arc(p, r, 0, TAU, 24, RED, 2.0, true)
		draw_circle(p, 7.0, INK if done else PAPER)
		draw_arc(p, 7.0, 0, TAU, 20, INK, 2.0, true)
		if done:
			draw_line(p + Vector2(-3, 0), p + Vector2(-1, 3), PAPER, 1.6, true)
			draw_line(p + Vector2(-1, 3), p + Vector2(4, -4), PAPER, 1.6, true)
		# label
		var ly := p.y - 16.0
		draw_string(font, Vector2(p.x - 44, ly), STOPS[i]["name"],
			HORIZONTAL_ALIGNMENT_LEFT, -1, 8, INK)
		draw_string(font, Vector2(p.x - 44, ly + 11), STOPS[i]["sub"],
			HORIZONTAL_ALIGNMENT_LEFT, -1, 7, Color(0.4, 0.4, 0.43, 1))

	# compass
	var cx := Vector2(card.position.x + 548, card.position.y + 46)
	draw_arc(cx, 16.0, 0, TAU, 24, INK, 1.6, true)
	draw_colored_polygon(PackedVector2Array([cx + Vector2(0, -14), cx + Vector2(4, 0), cx + Vector2(-4, 0)]), RED)
	draw_colored_polygon(PackedVector2Array([cx + Vector2(0, 14), cx + Vector2(4, 0), cx + Vector2(-4, 0)]), INK)
	draw_string(font, Vector2(cx.x - 3, cx.y - 20), "N", HORIZONTAL_ALIGNMENT_LEFT, -1, 8, INK)

	# red seal
	var seal := Rect2(card.position.x + 512, card.position.y + 236, 44, 44)
	draw_rect(seal, RED, true)
	draw_string(font, Vector2(seal.position.x + 5, seal.position.y + 18), "EKA", HORIZONTAL_ALIGNMENT_LEFT, -1, 9, PAPER)
	draw_string(font, Vector2(seal.position.x + 5, seal.position.y + 30), "LAV", HORIZONTAL_ALIGNMENT_LEFT, -1, 9, PAPER)
	draw_string(font, Vector2(seal.position.x + 5, seal.position.y + 40), "YA", HORIZONTAL_ALIGNMENT_LEFT, -1, 9, PAPER)

	# footer
	draw_string(font, Vector2(card.position.x + 16, card.position.y + 274),
		"M / ESC  -  BACK TO THE PAGE", HORIZONTAL_ALIGNMENT_LEFT, -1, 8,
		Color(0.35, 0.35, 0.38, 1))


func _dash(a: Vector2, b: Vector2, col: Color, w: float, on: float, off: float) -> void:
	var d := b - a
	var n := int(d.length() / (on + off))
	if n <= 0:
		return
	for i in n:
		var t0 := float(i) * (on + off) / d.length()
		var t1 := minf(1.0, t0 + on / d.length())
		draw_line(a + d * t0, a + d * t1, col, w, true)
