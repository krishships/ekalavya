extends Node2D
## The opening cutscene: the camera travels across a manga page, panel by panel,
## while the captions type themselves out. Six beats from Adi Parva 1.123 -
## the gate, the refusal, the clay teacher, the dog, the thumb, the bow.

const PAGE := "res://scenes/Page.tscn"
const PW := 600.0
const PH := 300.0
const INK := Color(0.05, 0.05, 0.06, 1)
const RED := Color(0.78, 0.16, 0.12, 1)
const PAPER := Color(0.98, 0.976, 0.96, 1)

const PANELS := [
	{"x": 0.0, "art": "gate", "hold": 2.2, "snap": 0.20,
	 "cap": "Son of Hiranyadhanus, king of the Nishadas. Dark of skin, matted hair, rags and a bow. Eleven days from the forest hills to Hastinapura."},
	{"x": 640.0, "art": "refusal", "hold": 2.0, "snap": 0.20,
	 "cap": "\"I cannot take a Nishada as a pupil. He might in time excel all my high-born sons.\" Drona does not look up. The way you shoo a dog off a step."},
	{"x": 1280.0, "art": "clay", "hold": 2.4, "snap": 0.18,
	 "cap": "So he builds his own teacher out of clay in the forest, and bows to it every morning before dawn, and shoots before it until his fingers know the way."},
	{"x": 1920.0, "art": "dog", "hold": 1.6, "snap": 0.15,
	 "cap": "The Pandavas' hound finds him and barks. Seven arrows are in its mouth before it can shut it. Not one drop of blood. Not one."},
	{"x": 2560.0, "art": "thumb", "hold": 2.1, "snap": 0.22,
	 "cap": "Arjuna complains. Drona comes for his fee: \"Give me your right thumb.\" With a cheerful face, without a word, he cuts it off and gives it."},
	{"x": 3200.0, "art": "bow", "hold": 2.8, "snap": 0.25,
	 "cap": "He is still the best archer in the forest. He learns to shoot with the fingers that are left. He is still a king. He is still the one they feared."},
]

var font: Font
var camera: Camera2D
var cap: Label
var hint: Label
var idx := 0
var typed := 0.0
var hold := 0.0
var _done := false
var _t := 0.0
var _reveal: Array = []


func _ready() -> void:
	font = load("res://assets/fonts/PixelOperator8-Bold.ttf")
	_reveal.resize(PANELS.size())
	_reveal.fill(0.0)

	var bd := preload("res://scripts/art/backdrop.gd").new()
	add_child(bd)
	bd.build("dusk", 3)

	camera = Camera2D.new()
	camera.position = Vector2(PW * 0.5, PH * 0.5)
	add_child(camera)
	camera.make_current()

	var layer := CanvasLayer.new()
	layer.layer = 5
	add_child(layer)

	var box := Panel.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color("1b1230")
	sb.border_color = Color("f0a04b")
	sb.set_border_width_all(3)
	box.add_theme_stylebox_override("panel", sb)
	box.position = Vector2(30, 280)
	box.size = Vector2(580, 58)
	layer.add_child(box)

	cap = Label.new()
	cap.position = Vector2(12, 8)
	cap.size = Vector2(556, 46)
	cap.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	cap.add_theme_font_override("font", font)
	cap.add_theme_font_size_override("font_size", 10)
	cap.add_theme_color_override("font_color", Color("ffe8c2"))
	cap.text = ""
	box.add_child(cap)

	hint = Label.new()
	hint.text = "TAP / SPACE - NEXT      ESC - SKIP"
	hint.position = Vector2(30, 344)
	hint.add_theme_font_override("font", font)
	hint.add_theme_color_override("font_color", Color("d9a066"))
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
	# staggered beats: a quick snap in, then a long hold with a slow drift
	tw.tween_property(camera, "position", target, float(PANELS[i]["snap"])).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tw.tween_property(camera, "position", target + Vector2(6.0, 0.0), float(PANELS[i]["hold"]))


func _advance() -> void:
	if _done:
		return
	if typed < float(cap.text.length()):
		typed = float(cap.text.length())
		return
	if idx + 1 >= PANELS.size():
		_done = true
		get_tree().change_scene_to_file(PAGE)
		return
	_show_panel(idx + 1)


func _process(delta: float) -> void:
	_t += delta
	for i in PANELS.size():
		if i <= idx:
			_reveal[i] = minf(1.0, _reveal[i] + delta * 3.0)
	if cap.text.length() > 0 and typed < float(cap.text.length()):
		typed += delta * 46.0
		cap.visible_characters = int(typed)
		hold = 0.0
	else:
		hold += delta
		if hold > float(PANELS[idx]["hold"]) + 2.0:
			_advance()
	queue_redraw()


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_ESCAPE:
			_done = true
			get_tree().change_scene_to_file(PAGE)
			return
		_advance()
		get_viewport().set_input_as_handled()
	elif event is InputEventMouseButton and event.pressed:
		_advance()
		get_viewport().set_input_as_handled()


func _draw() -> void:
	draw_rect(Rect2(-200, -200, 4200, 900), Color(0.07, 0.045, 0.094, 0.55), true)

	for i in PANELS.size():
		var x := float(PANELS[i]["x"])
		var r := Rect2(x, 0, PW, PH)
		# a panel slides in from the right as the camera reaches it
		var k: float = _reveal[i]
		draw_set_transform(Vector2(0, 0), 0.0, Vector2.ONE)
		draw_rect(r, Color(0.09, 0.06, 0.13, 0.72), true)

		draw_texture_rect(Ink.halftone(), Rect2(x + 8, 8, PW - 16, 96), true)

		match String(PANELS[i]["art"]):
			"gate": _gate(r)
			"refusal": _refusal(r)
			"clay": _clay(r)
			"dog": _dog(r)
			"thumb": _thumb(r)
			"bow": _bow(r)

		# the ink border lands with the panel
		draw_rect(r, INK, false, 5.0 * k)
		draw_rect(Rect2(r.position.x + 12, 12, 74, 15), INK, true)
		if font:
			draw_string(font, Vector2(r.position.x + 20, 23), "PANEL %d" % (i + 1),
				HORIZONTAL_ALIGNMENT_LEFT, -1, 9, Color(0.95, 0.94, 0.91, 1))


# ------------------------------------------------------------------ the art

func _gate(r: Rect2) -> void:
	var cx := r.position.x + PW * 0.5
	var base := r.position.y + PH - 30.0
	# the city wall and its gate
	draw_rect(Rect2(r.position.x, base - 120, PW, 120), Color(0.05, 0.05, 0.06, 0.08), true)
	draw_rect(Rect2(cx - 150, base - 170, 40, 170), INK, true)
	draw_rect(Rect2(cx + 110, base - 170, 40, 170), INK, true)
	draw_rect(Rect2(cx - 180, base - 205, 360, 42), INK, true)
	# banners on the gate
	draw_colored_polygon(PackedVector2Array([
		Vector2(cx - 120, base - 160), Vector2(cx - 90, base - 160), Vector2(cx - 90, base - 100)]), RED)
	draw_line(Vector2(r.position.x, base), Vector2(r.position.x + PW, base), INK, 2.0)
	# the boy, small against it
	Ink.person(self, cx - 10, base, 78.0, INK)
	# his bamboo bow
	draw_arc(Vector2(cx + 14, base - 46), 16.0, -1.3, 1.3, 12, INK, 2.2, true)
	if font:
		draw_string(font, Vector2(r.position.x + 26, base - 150), "HASTINAPURA",
			HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color(0.05, 0.05, 0.06, 0.5))


func _refusal(r: Rect2) -> void:
	var base := r.position.y + PH - 30.0
	var cx := r.position.x + PW * 0.5
	# the teacher, tall on a step, turning away
	draw_rect(Rect2(cx + 40, base - 26, 150, 26), Color(0.05, 0.05, 0.06, 0.15), true)
	Ink.person(self, cx + 112, base - 26, 150.0, INK)
	# the boy below, bow lowered
	Ink.person(self, cx - 140, base, 78.0, INK)
	draw_arc(Vector2(cx - 118, base - 40), 16.0, 0.6, 2.6, 12, INK, 2.2, true)
	draw_line(Vector2(r.position.x, base), Vector2(r.position.x + PW, base), INK, 2.0)

	# the speech balloon
	var bx := r.position.x + 40.0
	var by := r.position.y + 42.0
	draw_rect(Rect2(bx, by, 336, 42), Color(1, 1, 1, 1), true)
	draw_rect(Rect2(bx, by, 336, 42), INK, false, 2.5)
	draw_colored_polygon(PackedVector2Array([
		Vector2(bx + 232, by + 42), Vector2(bx + 262, by + 42), Vector2(bx + 290, by + 66)]),
		Color(1, 1, 1, 1))
	draw_line(Vector2(bx + 232, by + 42), Vector2(bx + 290, by + 66), INK, 2.5)
	draw_line(Vector2(bx + 262, by + 42), Vector2(bx + 290, by + 66), INK, 2.5)
	if font:
		draw_string(font, Vector2(bx + 14, by + 27), "\"WE DO NOT TEACH NISHADAS.\"",
			HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color(0.06, 0.06, 0.07, 1))


func _clay(r: Rect2) -> void:
	var base := r.position.y + PH - 30.0
	var cx := r.position.x + PW * 0.5
	# forest behind
	draw_circle(Vector2(r.position.x + 120, base - 150), 60, Color(0.05, 0.05, 0.06, 0.07))
	draw_circle(Vector2(r.position.x + 500, base - 130), 70, Color(0.05, 0.05, 0.06, 0.06))
	# the clay teacher: a lump with shoulders, no face
	draw_rect(Rect2(cx + 40, base - 130, 66, 130), Color(0.70, 0.68, 0.63, 1), true)
	draw_rect(Rect2(cx + 40, base - 130, 66, 130), INK, false, 2.0)
	draw_circle(Vector2(cx + 73, base - 148), 24, Color(0.70, 0.68, 0.63, 1))
	draw_arc(Vector2(cx + 73, base - 148), 24, 0, TAU, 24, INK, 2.0, true)
	# the boy, drawing his bow at it
	Ink.person(self, cx - 130, base, 96.0, INK, true)
	draw_arc(Vector2(cx - 104, base - 78), 18.0, -1.2, 1.2, 12, INK, 2.4, true)
	draw_line(Vector2(cx - 100, base - 94), Vector2(cx - 100, base - 62), Color(0.1, 0.1, 0.12, 0.8), 1.2)
	# speed lines behind the shot
	for i in 8:
		var y := r.position.y + 70.0 + float(i) * 22.0
		draw_line(Vector2(cx - 240, y), Vector2(cx - 160, y + 8), Color(0.1, 0.1, 0.12, 0.25), 1.0)
	draw_line(Vector2(r.position.x, base), Vector2(r.position.x + PW, base), INK, 2.0)


func _ellipse(c: Vector2, rx: float, ry: float, col: Color) -> void:
	var pts := PackedVector2Array()
	for i in 24:
		var a := TAU * float(i) / 24.0
		pts.append(c + Vector2(cos(a) * rx, sin(a) * ry))
	draw_colored_polygon(pts, col)


func _dog(r: Rect2) -> void:
	var base := r.position.y + PH - 30.0
	var cx := r.position.x + PW * 0.5 - 30.0
	# ground line
	draw_line(Vector2(r.position.x, base), Vector2(r.position.x + PW, base), INK, 2.0)
	# tail
	draw_line(Vector2(cx - 30, base - 66), Vector2(cx - 58, base - 96), INK, 7.0, true)
	draw_line(Vector2(cx - 58, base - 96), Vector2(cx - 52, base - 116), INK, 5.0, true)
	# body, sitting
	_ellipse(Vector2(cx, base - 56), 46, 34, INK)
	# back legs
	draw_line(Vector2(cx - 22, base - 30), Vector2(cx - 22, base), INK, 9.0, true)
	# front legs
	draw_line(Vector2(cx + 26, base - 30), Vector2(cx + 26, base), INK, 9.0, true)
	# neck and head
	draw_line(Vector2(cx + 22, base - 78), Vector2(cx + 44, base - 96), INK, 18.0, true)
	_ellipse(Vector2(cx + 52, base - 102), 24, 20, INK)
	# ear
	draw_colored_polygon(PackedVector2Array([
		Vector2(cx + 34, base - 114), Vector2(cx + 44, base - 134), Vector2(cx + 54, base - 114)]), INK)
	# snout, open
	draw_colored_polygon(PackedVector2Array([
		Vector2(cx + 66, base - 110), Vector2(cx + 92, base - 100), Vector2(cx + 68, base - 92)]), INK)
	# the seven arrows: one per tooth, the shafts fanned out in front of the muzzle
	var mouth := Vector2(cx + 92, base - 100)
	for i in 7:
		var a := -0.85 + float(i) * 0.28
		var near := mouth + Vector2(cos(a) * 12.0, sin(a) * 12.0)
		var far := mouth + Vector2(cos(a) * 96.0, sin(a) * 96.0)
		draw_line(near, far, INK, 2.2, true)
		draw_colored_polygon(PackedVector2Array([
			near + Vector2(-3, -4), near + Vector2(-3, 4), near + Vector2(-11, 0)]), INK)
		# fletching
		draw_line(far, far + Vector2(-6, -4), INK, 1.6, true)
		draw_line(far, far + Vector2(-6, 4), INK, 1.6, true)
	# the boy on the left, bow still raised
	Ink.person(self, cx - 190, base, 100.0, INK, true)
	draw_arc(Vector2(cx - 160, base - 82), 18.0, -1.2, 1.2, 12, INK, 2.4, true)
	if font:
		draw_string(font, Vector2(r.position.x + 40, r.position.y + 74), "THAK THAK THAK",
			HORIZONTAL_ALIGNMENT_LEFT, -1, 26, Color(0.05, 0.05, 0.06, 0.75))


func _thumb(r: Rect2) -> void:
	draw_rect(r.grow(-5), Color(0.06, 0.06, 0.08, 1), true)
	var base := r.position.y + PH - 30.0
	var cx := r.position.x + PW * 0.5
	# a white hand, the thumb gone
	draw_rect(Rect2(cx - 34, base - 96, 68, 76), Color(0.9, 0.89, 0.86, 1), true)
	for i in 4:
		draw_rect(Rect2(cx - 30 + i * 16, base - 140, 11, 48), Color(0.9, 0.89, 0.86, 1), true)
	draw_line(Vector2(cx - 46, base - 70), Vector2(cx - 62, base - 60), Color(0.9, 0.89, 0.86, 1), 12.0, true)
	# the cut
	draw_line(Vector2(cx - 44, base - 76), Vector2(cx - 58, base - 66), RED, 4.0, true)
	draw_circle(Vector2(cx - 66, base - 54), 3.0, RED)
	draw_circle(Vector2(cx - 74, base - 44), 2.0, RED)
	# the teacher above, a shape in the dark
	draw_line(Vector2(cx + 150, base), Vector2(cx + 150, base - 170), Color(0.3, 0.3, 0.33, 1), 14.0, true)
	draw_circle(Vector2(cx + 150, base - 186), 22, Color(0.3, 0.3, 0.33, 1))
	if font:
		draw_string(font, Vector2(r.position.x + 40, r.position.y + 92), "THAK",
			HORIZONTAL_ALIGNMENT_LEFT, -1, 40, Color(0.92, 0.91, 0.88, 1))
		draw_string(font, Vector2(r.position.x + 44, r.position.y + 150), "\"YOUR RIGHT THUMB.\"",
			HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color(0.92, 0.91, 0.88, 0.85))


func _bow(r: Rect2) -> void:
	var base := r.position.y + PH - 30.0
	var cx := r.position.x + PW * 0.5
	# night forest
	draw_rect(Rect2(r.position.x, r.position.y, PW, PH), Color(0.06, 0.06, 0.08, 0.92), true)
	for i in 6:
		var tx := r.position.x + 60.0 + float(i) * 96.0
		draw_line(Vector2(tx, base), Vector2(tx, base - 130), Color(0.12, 0.12, 0.14, 1), 8.0, true)
		draw_circle(Vector2(tx, base - 150), 34, Color(0.12, 0.12, 0.14, 1))
	# the boy, silhouette, bow in the left hand now
	Ink.person(self, cx, base, 110.0, Color(0.92, 0.91, 0.88, 1), false, true)
	draw_arc(Vector2(cx + 26, base - 80), 22.0, -1.3, 1.3, 14, Color(0.92, 0.91, 0.88, 1), 3.0, true)
	draw_line(Vector2(cx + 32, base - 100), Vector2(cx + 32, base - 60), Color(0.92, 0.91, 0.88, 0.7), 1.4)
	# the seal
	draw_rect(Rect2(r.position.x + PW - 60, r.position.y + 26, 34, 34), RED, true)
	if font:
		draw_string(font, Vector2(r.position.x + PW - 55, r.position.y + 48), "EKA",
			HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color(0.98, 0.976, 0.96, 1))
