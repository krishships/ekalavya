extends Node2D
## One doorway standing in the world. Walk into it to read the panel.

var caption := ""
var opened := false
var index := 0
var size := Vector2(180, 130)

var _font: Font
var _t := 0.0


func setup(idx: int, text: String, pos: Vector2, fnt: Font) -> void:
	index = idx
	caption = text
	position = pos
	_font = fnt


func _ready() -> void:
	var area := Area2D.new()
	area.collision_layer = 0
	area.collision_mask = 1
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(size.x, size.y)
	shape.shape = rect
	shape.position = Vector2(0, -size.y * 0.5)
	area.add_child(shape)
	area.body_entered.connect(_on_body_entered)
	add_child(area)


func _on_body_entered(body: Node) -> void:
	if body.has_method("request_jump") and not opened:
		opened = true
		var page := get_tree().current_scene
		if page and page.has_method("open_panel"):
			page.open_panel(index, caption)


func _process(delta: float) -> void:
	_t += delta
	queue_redraw()


func _draw() -> void:
	var w := size.x
	var h := size.y
	# paper panel
	draw_rect(Rect2(-w * 0.5, -h, w, h), Color(1, 1, 1, 1), true)
	draw_rect(Rect2(-w * 0.5, -h, w, h), Color(0.04, 0.04, 0.05, 1), false, 4.0)
	# halftone corner
	for i in 5:
		for j in 3:
			var r := 1.0 + float((i + j) % 3) * 0.6
			draw_circle(Vector2(-w * 0.5 + 12 + i * 9, -h + 12 + j * 9), r, Color(0.1, 0.1, 0.12, 0.55))
	# number tab
	draw_rect(Rect2(-w * 0.5, -h - 16, 70, 16), Color(0.04, 0.04, 0.05, 1), true)
	if _font:
		draw_string(_font, Vector2(-w * 0.5 + 8, -h - 4), "PANEL %d" % (index + 1),
			HORIZONTAL_ALIGNMENT_LEFT, -1, 9, Color(0.95, 0.94, 0.91, 1))
		# caption inside
		var wrapped := _wrap(caption, w - 20, 8)
		var y := -h + 26.0
		for line in wrapped:
			draw_string(_font, Vector2(-w * 0.5 + 10, y), line,
				HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color(0.06, 0.06, 0.07, 1))
			y += 11.0
	# doorway glow when it is the next one to enter
	if not opened:
		var pulse := 0.35 + 0.25 * sin(_t * 3.0)
		draw_line(Vector2(-w * 0.5, 0), Vector2(w * 0.5, 0), Color(0.78, 0.54, 0.18, pulse), 3.0)
	# a small ink sketch so each panel is not just text
	var ink := Color(0.06, 0.06, 0.07, 0.85)
	if index == 0:
		draw_rect(Rect2(-46, -58, 14, 52), ink, true)
		draw_rect(Rect2(32, -58, 14, 52), ink, true)
		draw_rect(Rect2(-58, -70, 116, 11), ink, true)
	elif index == 1:
		for i in 4:
			draw_circle(Vector2(-54 + i * 36, -56), 6, ink)
			draw_rect(Rect2(-60 + i * 36, -50, 11, 26), ink, true)
	elif index == 2:
		draw_line(Vector2(-60, -28), Vector2(60, -28), ink, 2.0)
		draw_circle(Vector2(-30, -44), 7, ink)
		draw_rect(Rect2(-36, -37, 11, 20), ink, true)
	else:
		draw_circle(Vector2(-40, -46), 13, ink)
		draw_circle(Vector2(0, -50), 13, ink)
		draw_circle(Vector2(40, -46), 13, ink)


func _wrap(text: String, max_w: float, font_size: int) -> Array:
	var words := text.split(" ")
	var lines: Array = []
	var line := ""
	for word in words:
		var test := word if line == "" else line + " " + word
		if _font.get_string_size(test, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x > max_w and line != "":
			lines.append(line)
			line = word
		else:
			line = test
	if line != "":
		lines.append(line)
	return lines
