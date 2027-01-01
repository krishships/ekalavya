extends Control
## The map of Act I: the page itself, in miniature. Six panels, read right to
## left and top to bottom, stamped as you read them.

const INK := Color(0.05, 0.05, 0.06, 1)
const RED := Color(0.78, 0.16, 0.12, 1)
const PAPER := Color(0.976, 0.965, 0.937, 1)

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
	draw_rect(Rect2(0, 0, 640, 360), Color(0.949, 0.937, 0.91, 0.95), true)

	var card := Rect2(20, 22, 600, 316)
	draw_rect(card, PAPER, true)
	draw_rect(card, INK, false, 3.0)
	draw_rect(card.grow(-6), Color(0.05, 0.05, 0.06, 0.30), false, 1.0)

	draw_string(font, Vector2(card.position.x + 18, card.position.y + 26),
		"THE PAGE - ACT I  ( PAGE %d / 2 )" % (page.cur_panel / 6 + 1), HORIZONTAL_ALIGNMENT_LEFT, -1, 15, INK)
	draw_string(font, Vector2(card.position.x + 18, card.position.y + 42),
		"READ RIGHT TO LEFT, TOP TO BOTTOM", HORIZONTAL_ALIGNMENT_LEFT, -1, 8,
		Color(0.35, 0.35, 0.38, 1))

	if page == null:
		return

	# the page, in miniature: six panels, read right to left then down
	var rects: Array = page.map_rects()
	var base: int = (page.cur_panel / 6) * 6
	var s := 0.52
	var ox := card.position.x + 22.0
	var oy := card.position.y + 58.0
	for i in rects.size():
		var r: Rect2 = rects[i]
		var mr := Rect2(ox + (r.position.x - 110.0) * s, oy + (r.position.y - 12.0) * s,
			r.size.x * s, r.size.y * s)
		var done: bool = (base + i) < visited.size() and bool(visited[base + i])
		var here: bool = (base + i) == current
		draw_rect(mr, INK if done else Color(0.98, 0.976, 0.96, 1), true)
		draw_rect(mr, INK, false, 1.5)
		if here:
			var grow := 1.0 + sin(t * 4.0) * 0.6
			draw_rect(mr.grow(grow), RED, false, 2.0)
		draw_string(font, Vector2(mr.position.x + mr.size.x * 0.5 - 4, mr.position.y + mr.size.y * 0.5 + 5),
			str(i + 1), HORIZONTAL_ALIGNMENT_LEFT, -1, 14, PAPER if done else INK)

	# legend
	var lx := card.position.x + 402.0
	var ly := card.position.y + 70.0
	draw_rect(Rect2(lx, ly, 12, 12), INK, true)
	draw_string(font, Vector2(lx + 18, ly + 10), "READ", HORIZONTAL_ALIGNMENT_LEFT, -1, 8, INK)
	draw_rect(Rect2(lx, ly + 20, 12, 12), Color(0.98, 0.976, 0.96, 1), true)
	draw_rect(Rect2(lx, ly + 20, 12, 12), INK, false, 1.5)
	draw_string(font, Vector2(lx + 18, ly + 30), "TO READ", HORIZONTAL_ALIGNMENT_LEFT, -1, 8, INK)
	draw_rect(Rect2(lx, ly + 40, 12, 12), RED, false, 2.0)
	draw_string(font, Vector2(lx + 18, ly + 50), "YOU ARE HERE", HORIZONTAL_ALIGNMENT_LEFT, -1, 8, INK)

	# the seal
	var seal := Rect2(card.position.x + 528, card.position.y + 250, 46, 46)
	draw_rect(seal, RED, true)
	draw_string(font, Vector2(seal.position.x + 6, seal.position.y + 18), "EKA", HORIZONTAL_ALIGNMENT_LEFT, -1, 9, PAPER)
	draw_string(font, Vector2(seal.position.x + 6, seal.position.y + 30), "LAV", HORIZONTAL_ALIGNMENT_LEFT, -1, 9, PAPER)
	draw_string(font, Vector2(seal.position.x + 6, seal.position.y + 41), "YA", HORIZONTAL_ALIGNMENT_LEFT, -1, 9, PAPER)

	draw_string(font, Vector2(card.position.x + 18, card.position.y + 306),
		"M / ESC  -  BACK TO THE PAGE", HORIZONTAL_ALIGNMENT_LEFT, -1, 8,
		Color(0.35, 0.35, 0.38, 1))
