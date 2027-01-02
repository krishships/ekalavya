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
	# painted restyle: deep violet page, cream type, torch-orange accent
	var DEEP := Color("1b1230")
	var CARD := Color("241436")
	var CREAM := Color("ffe8c2")
	var WARM := Color("d9a066")
	var TORCH := Color("f0a04b")
	var MIST := Color("8fd0c8")

	draw_rect(Rect2(0, 0, 640, 360), Color(DEEP, 0.94), true)

	var card := Rect2(20, 22, 600, 316)
	draw_rect(card, CARD, true)
	draw_rect(card, Color(TORCH, 0.85), false, 2.0)
	draw_rect(card.grow(-6), Color(MIST, 0.25), false, 1.0)

	draw_string(font, Vector2(card.position.x + 18, card.position.y + 26),
		"THE PAGE - ACT I  ( PAGE %d / 2 )" % (page.cur_panel / 6 + 1), HORIZONTAL_ALIGNMENT_LEFT, -1, 15, CREAM)
	draw_string(font, Vector2(card.position.x + 18, card.position.y + 42),
		"READ RIGHT TO LEFT, TOP TO BOTTOM", HORIZONTAL_ALIGNMENT_LEFT, -1, 8, WARM)

	if page == null:
		return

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
		draw_rect(mr, Color(TORCH, 0.85) if done else Color(CARD.lightened(0.06), 0.95), true)
		draw_rect(mr, Color(CREAM, 0.55), false, 1.5)
		if here:
			var grow := 1.0 + sin(t * 4.0) * 0.6
			draw_rect(mr.grow(grow), MIST, false, 2.0)
		draw_string(font, Vector2(mr.position.x + mr.size.x * 0.5 - 4, mr.position.y + mr.size.y * 0.5 + 5),
			str(i + 1), HORIZONTAL_ALIGNMENT_LEFT, -1, 14, DEEP if done else CREAM)

	var lx := card.position.x + 402.0
	var ly := card.position.y + 70.0
	draw_rect(Rect2(lx, ly, 12, 12), Color(TORCH, 0.85), true)
	draw_string(font, Vector2(lx + 18, ly + 10), "READ", HORIZONTAL_ALIGNMENT_LEFT, -1, 8, CREAM)
	draw_rect(Rect2(lx, ly + 20, 12, 12), Color(CARD.lightened(0.06), 0.95), true)
	draw_rect(Rect2(lx, ly + 20, 12, 12), Color(CREAM, 0.55), false, 1.5)
	draw_string(font, Vector2(lx + 18, ly + 30), "TO READ", HORIZONTAL_ALIGNMENT_LEFT, -1, 8, CREAM)
	draw_rect(Rect2(lx, ly + 40, 12, 12), MIST, false, 2.0)
	draw_string(font, Vector2(lx + 18, ly + 50), "YOU ARE HERE", HORIZONTAL_ALIGNMENT_LEFT, -1, 8, CREAM)

	var seal := Rect2(card.position.x + 528, card.position.y + 250, 46, 46)
	draw_rect(seal, Color(TORCH, 0.9), true)
	draw_string(font, Vector2(seal.position.x + 6, seal.position.y + 18), "EKA", HORIZONTAL_ALIGNMENT_LEFT, -1, 9, DEEP)
	draw_string(font, Vector2(seal.position.x + 6, seal.position.y + 30), "LAV", HORIZONTAL_ALIGNMENT_LEFT, -1, 9, DEEP)
	draw_string(font, Vector2(seal.position.x + 6, seal.position.y + 41), "YA", HORIZONTAL_ALIGNMENT_LEFT, -1, 9, DEEP)

	draw_string(font, Vector2(card.position.x + 18, card.position.y + 306),
		"M / ESC  -  BACK TO THE PAGE", HORIZONTAL_ALIGNMENT_LEFT, -1, 8, WARM)
