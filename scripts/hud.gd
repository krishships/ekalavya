extends CanvasLayer
## Lotus health, focus bar, titles, captions, boss bar, multi-touch controls
## and the end card.

class Face extends Control:
	var hud: CanvasLayer
	func _draw() -> void:
		hud.paint(self)

var page: Node
var title_font: Font
var body_font: Font
var face: Face
var _title := ""
var _title_t := 0.0
var _cap := ""
var _cap_t := 0.0
var _hint := ""
var _hint_t := 0.0
var _touch := false
var _fingers: Dictionary = {}
var _ended := false

const BUTTONS := {
	"move_left": [Vector2(40, 316), 25.0, "<"], "move_right": [Vector2(100, 316), 25.0, ">"],
	"aim_up": [Vector2(70, 264), 20.0, "UP"], "aim_down": [Vector2(156, 332), 20.0, "SLIDE"],
	"jump": [Vector2(600, 314), 30.0, "JUMP"], "bow": [Vector2(532, 322), 28.0, "BOW"],
	"dash": [Vector2(590, 244), 23.0, "DASH"], "map": [Vector2(616, 48), 14.0, "MAP"],
	"menu": [Vector2(580, 48), 14.0, "II"],
}


func _ready() -> void:
	layer = 5
	title_font = load("res://assets/fonts/YatraOne-Regular.ttf")
	body_font = load("res://assets/fonts/Alegreya.ttf")
	_touch = DisplayServer.is_touchscreen_available()
	face = Face.new()
	face.hud = self
	face.size = Vector2(640, 360)
	face.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(face)


func title(t: String, cap: String) -> void:
	_title = t
	_title_t = 3.0
	_cap = cap
	_cap_t = 5.5 if cap != "" else 0.0


func hint(t: String, secs := 5.0) -> void:
	_hint = t
	_hint_t = secs


func _process(delta: float) -> void:
	var real := delta / maxf(0.05, Engine.time_scale)
	_title_t = maxf(0.0, _title_t - real)
	_cap_t = maxf(0.0, _cap_t - real)
	_hint_t = maxf(0.0, _hint_t - real)
	face.queue_redraw()


func _input(event: InputEvent) -> void:
	if not _touch or _ended:
		return
	if event is InputEventScreenTouch or event is InputEventScreenDrag:
		var id: int = event.index
		var now := ""
		if not (event is InputEventScreenTouch and not event.pressed):
			for name in BUTTONS:
				if event.position.distance_to(BUTTONS[name][0]) < BUTTONS[name][1] + 8.0:
					now = name
		var was: String = _fingers.get(id, "")
		if was == now:
			return
		if was != "" and InputMap.has_action(was):
			Input.action_release(was)
		_fingers[id] = now
		if now == "map":
			page._toggle_map()
		elif now == "menu":
			page.to_menu()
		elif now != "":
			if now == "bow":
				page.player.touch_draw = true
			Input.action_press(now)
		if was == "bow":
			page.player.touch_draw = false


func release_all() -> void:
	for id in _fingers:
		if _fingers[id] != "" and InputMap.has_action(_fingers[id]):
			Input.action_release(_fingers[id])
	_fingers.clear()


func _text(c: Control, f: Font, pos: Vector2, t: String, size: int, col: Color, w := -1.0, align := HORIZONTAL_ALIGNMENT_LEFT) -> void:
	c.draw_string_outline(f, pos, t, align, w, size, 4, Color(0.05, 0.02, 0.07, col.a * 0.85))
	c.draw_string(f, pos, t, align, w, size, col)


func _lotus(c: Control, p: Vector2, full: bool) -> void:
	var col := Color("ff5a4a") if full else Color(0.35, 0.28, 0.34, 0.8)
	for i in [-2, 2, -1, 1, 0]:
		var a: float = -PI / 2 + i * 0.52
		var tip := p + Vector2.from_angle(a) * (9.5 - absi(i))
		var side := Vector2.from_angle(a + PI / 2) * 3.0
		var mid := p.lerp(tip, 0.55)
		var pts := PackedVector2Array([p + Vector2(0, 2), mid + side, tip, mid - side])
		c.draw_polyline(pts + PackedVector2Array([pts[0]]), Color("14060c"), 2.0, true)
		c.draw_colored_polygon(pts, col.lightened(0.15 * (2 - absi(i))) if full else col)
	c.draw_line(p + Vector2(-6, 4), p + Vector2(6, 4), Color("ffcf6a"), 1.6, true)


func paint(c: Control) -> void:
	var pl = page.player
	var gold := Color("ffd98a")
	for i in pl.HP_MAX:
		_lotus(c, Vector2(20 + i * 19, 20), i < pl.hp)
	c.draw_rect(Rect2(11, 29, 94, 6), Color(0.05, 0.02, 0.08, 0.7))
	c.draw_rect(Rect2(12, 30, 92.0 * pl.focus, 4), Color("6fe6ff") if pl.instant_t <= 0.0 else gold)
	c.draw_rect(Rect2(11, 29, 94, 6), Color(gold, 0.6), false, 1.0)
	_text(c, body_font, Vector2(470, 20), "%d" % page.score, 13, gold, 158.0, HORIZONTAL_ALIGNMENT_RIGHT)

	var boss = page.boss
	if boss != null and is_instance_valid(boss) and not boss.dead:
		_text(c, title_font, Vector2(120, 22), boss.title, 13, Color("ffb49a"), 400.0, HORIZONTAL_ALIGNMENT_CENTER)
		var left: float = 7.0 * boss.hp / boss.max_hp
		for i in 7:
			var x := 320.0 - 84.0 + i * 28.0
			var col := gold if left > i else Color(0.3, 0.22, 0.28, 0.9)
			c.draw_line(Vector2(x - 10, 32), Vector2(x + 8, 32), col, 2.4, true)
			c.draw_colored_polygon(PackedVector2Array([Vector2(x + 13, 32), Vector2(x + 5, 28), Vector2(x + 5, 36)]), col)
			c.draw_line(Vector2(x - 6, 32), Vector2(x - 12, 28), col, 1.6, true)
			c.draw_line(Vector2(x - 6, 32), Vector2(x - 12, 36), col, 1.6, true)
	elif _title_t > 0.0:
		var a := minf(1.0, _title_t)
		_text(c, title_font, Vector2(120, 44), _title, 19, Color(gold, a), 400.0, HORIZONTAL_ALIGNMENT_CENTER)
		c.draw_line(Vector2(240, 52), Vector2(400, 52), Color(gold, a * 0.7), 1.0)
		c.draw_circle(Vector2(320, 52), 2.5, Color(gold, a))

	if _cap_t > 0.0:
		var a := minf(1.0, _cap_t)
		var y := 66.0
		c.draw_rect(Rect2(100, y - 12, 440, 18), Color(0.04, 0.02, 0.07, 0.5 * a))
		_text(c, body_font, Vector2(100, y + 1), _cap, 12, Color(1, 0.95, 0.88, a), 440.0, HORIZONTAL_ALIGNMENT_CENTER)
	if _hint_t > 0.0 and not _touch:
		_text(c, body_font, Vector2(0, 353), _hint, 11, Color(1, 0.93, 0.8, minf(1.0, _hint_t)), 640.0, HORIZONTAL_ALIGNMENT_CENTER)

	if _touch and not _ended:
		for name in BUTTONS:
			var b: Array = BUTTONS[name]
			var down := _fingers.values().has(name)
			c.draw_circle(b[0], b[1], Color(0.06, 0.03, 0.1, 0.6 if down else 0.32))
			c.draw_arc(b[0], b[1], 0, TAU, 32, Color(gold, 0.9 if down else 0.5), 1.6, true)
			_text(c, title_font, b[0] + Vector2(-30, 4), b[2], 10, Color(1, 0.93, 0.8, 0.85), 60.0, HORIZONTAL_ALIGNMENT_CENTER)


func show_end(stats: String) -> void:
	_ended = true
	release_all()
	var back := ColorRect.new()
	back.color = Color(0.04, 0.02, 0.07, 0.92)
	back.size = Vector2(640, 360)
	add_child(back)
	var y := 90.0
	for row in [["END OF ACT I", title_font, 36, Color("ffd98a")],
			["The idol is dust. The hands remember.", body_font, 14, Color("f5e9da")],
			[stats, body_font, 12, Color("c9b8c8")]]:
		var l := Label.new()
		l.text = row[0]
		l.position = Vector2(0, y)
		l.size = Vector2(640, 48)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.add_theme_font_override("font", row[1])
		l.add_theme_font_size_override("font_size", row[2])
		l.add_theme_color_override("font_color", row[3])
		back.add_child(l)
		y += 56.0
	var b := Button.new()
	b.text = "BACK TO THE MENU"
	b.position = Vector2(220, 270)
	b.size = Vector2(200, 40)
	b.add_theme_font_override("font", title_font)
	b.pressed.connect(func(): page.to_menu())
	back.add_child(b)
	b.grab_focus()
