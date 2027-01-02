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
	# the map IS a manga page: paper, black gutters, one panel per screen
	var PAPER := Color("1b1230")
	var INK := Color("ffe8c2")
	var RED := Color("ff8a5c")
	var GOLD := Color("f0a04b")

	draw_rect(Rect2(0, 0, 640, 360), Color(0.03, 0.02, 0.04, 0.90), true)
	var page := Rect2(26, 18, 588, 324)
	draw_rect(page, PAPER, true)
	draw_rect(page, INK, false, 3.0)

	draw_string(font, Vector2(page.position.x + 16, page.position.y + 24),
		"EKALAVYA - ACT I   PAGE %d / 2" % (page_cur() / 6 + 1), HORIZONTAL_ALIGNMENT_LEFT, -1, 14, INK)
	draw_string(font, Vector2(page.position.x + 16, page.position.y + 38),
		"READ RIGHT TO LEFT, TOP TO BOTTOM", HORIZONTAL_ALIGNMENT_LEFT, -1, 8, GOLD)

	if page_node() == null:
		return

	var base: int = (page_cur() / 6) * 6
	var names: Array = page_node().PANELS
	var cols := 2
	var rows := 3
	var gw := 8.0
	var x0 := page.position.x + 16.0
	var y0 := page.position.y + 52.0
	var cw := (page.size.x - 32.0 - gw) / float(cols)
	var ch := (page.size.y - 52.0 - 44.0 - gw * float(rows - 1)) / float(rows)
	for k in 6:
		var col := k % cols
		var row := k / cols
		# right to left inside a row
		var rx := x0 + float(cols - 1 - col) * (cw + gw)
		var r := Rect2(rx, y0 + float(row) * (ch + gw), cw, ch)
		var idx := base + k
		var done: bool = idx < visited.size() and bool(visited[idx])
		var here: bool = idx == current
		draw_rect(r, Color("2a1b3d") if not done else Color("f0a04b"), true)
		draw_rect(r, INK, false, 2.5)
		# the number, big in the corner
		draw_string(font, Vector2(r.position.x + 8, r.position.y + 20), str(k + 1), HORIZONTAL_ALIGNMENT_LEFT, -1, 18, INK if not done else Color("1b1230"))
		if here:
			var g := 1.0 + sin(t * 4.0) * 1.2
			draw_rect(r.grow(g), RED, false, 2.5)
		var nm: String = "?"
		if idx < names.size():
			nm = String(names[idx]["name"])
		draw_string(font, Vector2(r.position.x + 8, r.position.y + r.size.y - 12), nm, HORIZONTAL_ALIGNMENT_LEFT, -1, 9, INK if not done else Color("1b1230"))
		if done:
			draw_string(font, Vector2(r.position.x + r.size.x - 30, r.position.y + 20), "READ", HORIZONTAL_ALIGNMENT_LEFT, -1, 8, GOLD)

	draw_string(font, Vector2(page.position.x + 16, page.position.y + page.size.y - 12),
		"M / ESC - BACK TO THE PAGE", HORIZONTAL_ALIGNMENT_LEFT, -1, 8, GOLD)


func page_node() -> Node:
	return page


func page_cur() -> int:
	return page.cur_panel
