extends Node2D
## Opening cutscene: the camera travels across a manga page, panel by panel,
## while the captions type themselves out. Nine Sols style - the story is
## shown in framed images, not dumped in a text box.

const PAGE := "res://scenes/Page.tscn"
const PW := 600.0
const PH := 300.0
const GAP := 40.0

const PANELS := [
	{"x": 0.0, "art": "gate",
	 "cap": "Eleven days on the road. The gate of Hastinapura is taller than the sky."},
	{"x": 640.0, "art": "refusal",
	 "cap": "\"We do not teach Nishadas.\" He said it without looking up."},
	{"x": 1280.0, "art": "clay",
	 "cap": "So he made a teacher out of clay, and taught himself in the dark."},
	{"x": 1920.0, "art": "night",
	 "cap": "They took his father's bow. He can hear which of them is breathing."},
]

var font: Font
var tex: Texture2D
var camera: Camera2D
var cap: Label
var hint: Label
var idx := 0
var typed := 0.0
var hold := 0.0
var _done := false


func _ready() -> void:
	font = load("res://assets/fonts/PixelOperator8-Bold.ttf")
	tex = load("res://assets/sprites/knight.png")

	camera = Camera2D.new()
	camera.position = Vector2(PW * 0.5, PH * 0.5)
	add_child(camera)
	camera.make_current()

	var layer := CanvasLayer.new()
	layer.layer = 5
	add_child(layer)

	var box := Panel.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.97, 0.96, 0.94, 1)
	sb.border_color = Color(0.04, 0.04, 0.05, 1)
	sb.set_border_width_all(3)
	box.add_theme_stylebox_override("panel", sb)
	box.position = Vector2(30, 300)
	box.size = Vector2(580, 40)
	layer.add_child(box)

	cap = Label.new()
	cap.position = Vector2(12, 8)
	cap.size = Vector2(556, 28)
	cap.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	cap.add_theme_font_override("font", font)
	cap.add_theme_font_size_override("font_size", 11)
	cap.add_theme_color_override("font_color", Color(0.06, 0.06, 0.07, 1))
	cap.text = ""
	box.add_child(cap)

	hint = Label.new()
	hint.text = "TAP / ANY KEY - NEXT      ESC - SKIP"
	hint.position = Vector2(30, 348)
	hint.add_theme_font_override("font", font)
	hint.add_theme_font_size_override("font_size", 8)
	hint.add_theme_color_override("font_color", Color(0.45, 0.45, 0.48, 1))
	layer.add_child(hint)

	_show_panel(0)


func _show_panel(i: int) -> void:
	idx = i
	typed = 0.0
	hold = 0.0
	cap.text = PANELS[i]["cap"]
	cap.visible_characters = 0
	var target := Vector2(float(PANELS[i]["x"]) + PW * 0.5, PH * 0.5)
	var tw := create_tween()
	tw.tween_property(camera, "position", target, 0.8).set_trans(Tween.TRANS_SINE)


func _advance() -> void:
	if _done:
		return
	if typed < float(cap.text.length()):
		typed = float(cap.text.length())   # finish the line first
		return
	if idx + 1 >= PANELS.size():
		_done = true
		get_tree().change_scene_to_file(PAGE)
		return
	_show_panel(idx + 1)


func _process(delta: float) -> void:
	if cap.text.length() > 0 and typed < float(cap.text.length()):
		typed += delta * 42.0
		cap.visible_characters = int(typed)
		hold = 0.0
	else:
		hold += delta
		if hold > 4.5:
			_advance()
	queue_redraw()


func _unhandled_input(event: InputEvent) -> void:
	if (event is InputEventKey and event.pressed and not event.echo):
		if event.keycode == KEY_ESCAPE:
			_done = true
			get_tree().change_scene_to_file(PAGE)
			return
		_advance()
		get_viewport().set_input_as_handled()
	elif event is InputEventMouseButton and event.pressed:
		_advance()
		get_viewport().set_input_as_handled()


func _frame(i: int) -> Rect2:
	return Rect2(float(PANELS[i]["x"]), 0, PW, PH)


func _draw() -> void:
	# paper behind everything
	draw_rect(Rect2(-200, -200, 3200, 900), Color(0.949, 0.937, 0.91, 1), true)

	for i in PANELS.size():
		var r := _frame(i)
		draw_rect(r, Color(0.98, 0.976, 0.96, 1), true)
		# halftone
		for gy in range(14, int(PH) - 60, 18):
			for gx in range(int(r.position.x) + 14, int(r.position.x + PW) - 14, 18):
				var d := clampf(float(gy) / 220.0, 0.0, 1.0)
				draw_circle(Vector2(gx, gy), 0.6 + d * 1.4, Color(0.1, 0.1, 0.12, 0.12))
		draw_rect(r, Color(0.04, 0.04, 0.05, 1), false, 5.0)
		# tab
		draw_rect(Rect2(r.position.x + 12, 12, 74, 15), Color(0.04, 0.04, 0.05, 1), true)
		if font:
			draw_string(font, Vector2(r.position.x + 20, 23), "PANEL %d" % (i + 1),
				HORIZONTAL_ALIGNMENT_LEFT, -1, 9, Color(0.95, 0.94, 0.91, 1))

		match String(PANELS[i]["art"]):
			"gate":
				_gate(r)
			"refusal":
				_refusal(r)
			"clay":
				_clay(r)
			"night":
				_night(r)


func _knight(px: float, py: float, scale: float, frame: int, row: int, flip: bool) -> void:
	if tex == null:
		return
	var src := Rect2(frame * 32, row * 32, 32, 32)
	var size := Vector2(32, 32) * scale
	var pos := Vector2(px - size.x * 0.5, py - size.y)
	if flip:
		draw_texture_rect_region(tex, Rect2(pos + Vector2(size.x, 0), Vector2(-size.x, size.y)), src)
	else:
		draw_texture_rect_region(tex, Rect2(pos, size), src)


func _gate(r: Rect2) -> void:
	var cx := r.position.x + PW * 0.5
	var base := r.position.y + PH - 30
	draw_rect(Rect2(cx - 120, base - 150, 34, 150), Color(0.04, 0.04, 0.05, 1), true)
	draw_rect(Rect2(cx + 86, base - 150, 34, 150), Color(0.04, 0.04, 0.05, 1), true)
	draw_rect(Rect2(cx - 150, base - 186, 300, 40), Color(0.04, 0.04, 0.05, 1), true)
	draw_line(Vector2(r.position.x, base), Vector2(r.position.x + PW, base), Color(0.04, 0.04, 0.05, 1), 2.0)
	_knight(cx - 6, base, 2.4, 0, 0, false)


func _refusal(r: Rect2) -> void:
	var base := r.position.y + PH - 30
	var cx := r.position.x + PW * 0.5
	for i in 3:
		var x := cx + 40.0 + i * 54.0
		draw_rect(Rect2(x - 14, base - 96, 28, 96), Color(0.12, 0.12, 0.14, 1), true)
		draw_circle(Vector2(x, base - 108), 14, Color(0.12, 0.12, 0.14, 1))
	draw_line(Vector2(r.position.x, base), Vector2(r.position.x + PW, base), Color(0.04, 0.04, 0.05, 1), 2.0)
	_knight(cx - 130, base, 2.0, 0, 0, false)
	# shout bubble
	var bx := r.position.x + 34
	var by := r.position.y + 34
	draw_rect(Rect2(bx, by, 320, 40), Color(1, 1, 1, 1), true)
	draw_rect(Rect2(bx, by, 320, 40), Color(0.04, 0.04, 0.05, 1), false, 2.5)
	draw_colored_polygon(PackedVector2Array([
		Vector2(bx + 210, by + 40), Vector2(bx + 236, by + 40), Vector2(bx + 256, by + 58)]),
		Color(1, 1, 1, 1))
	draw_line(Vector2(bx + 210, by + 40), Vector2(bx + 256, by + 58), Color(0.04, 0.04, 0.05, 1), 2.5)
	draw_line(Vector2(bx + 236, by + 40), Vector2(bx + 256, by + 58), Color(0.04, 0.04, 0.05, 1), 2.5)
	if font:
		draw_string(font, Vector2(bx + 14, by + 25), "\"WE DO NOT TEACH NISHADAS.\"",
			HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color(0.06, 0.06, 0.07, 1))


func _clay(r: Rect2) -> void:
	var base := r.position.y + PH - 30
	var cx := r.position.x + PW * 0.5
	# clay teacher: a lump with shoulders, no face
	draw_rect(Rect2(cx + 30, base - 120, 60, 120), Color(0.72, 0.7, 0.66, 1), true)
	draw_circle(Vector2(cx + 60, base - 134), 22, Color(0.72, 0.7, 0.66, 1))
	draw_line(Vector2(r.position.x, base), Vector2(r.position.x + PW, base), Color(0.04, 0.04, 0.05, 1), 2.0)
	_knight(cx - 110, base, 2.0, 3, 2, false)
	# speed lines behind him
	for i in 10:
		var y := r.position.y + 40 + i * 22
		draw_line(Vector2(cx - 210, y), Vector2(cx - 120, y + 8), Color(0.1, 0.1, 0.12, 0.25), 1.0)


func _night(r: Rect2) -> void:
	draw_rect(r.grow(-5), Color(0.06, 0.06, 0.08, 1), true)
	var cx := r.position.x + PW * 0.5
	var base := r.position.y + PH - 30
	# a white hand shape: the thumb gone
	draw_rect(Rect2(cx - 30, base - 90, 60, 70), Color(0.9, 0.89, 0.86, 1), true)
	for i in 4:
		draw_rect(Rect2(cx - 26 + i * 14, base - 130, 9, 44), Color(0.9, 0.89, 0.86, 1), true)
	draw_line(Vector2(cx + 26, base - 66), Vector2(cx + 44, base - 70), Color(0.06, 0.06, 0.08, 1), 4.0)
	if font:
		draw_string(font, Vector2(r.position.x + 40, r.position.y + 90), "THAK",
			HORIZONTAL_ALIGNMENT_LEFT, -1, 40, Color(0.92, 0.91, 0.88, 1))
