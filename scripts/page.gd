extends Node2D
## Act I: the level IS the manga page. Six panels, left to right, and the
## gutters between them are gaps you have to clear. Everything is ink on paper.

const GROUND_Y := 300.0
const WORLD_W := 7400.0
const INK := Color(0.05, 0.05, 0.06, 1)
const RED := Color(0.78, 0.16, 0.12, 1)
const PAPER := Color(0.98, 0.976, 0.96, 1)

## x, w, top, slant, ice, name, caption
const PANELS := [
	{"x": 0.0, "w": 1200.0, "top": 30.0, "slant": 24.0, "ice": false,
	 "name": "THE ROAD",
	 "cap": "THE VILLAGE ENDS HERE. HE HAS NO TEACHER, AND NO BOW WORTH THE NAME."},
	{"x": 1240.0, "w": 1200.0, "top": 64.0, "slant": -28.0, "ice": true,
	 "name": "SNOW LINE",
	 "cap": "SNOW. HIS FEET SLIP, SO HE LEARNS TO LAND EARLY."},
	{"x": 2480.0, "w": 1200.0, "top": 24.0, "slant": 30.0, "ice": false,
	 "name": "THE GALLERY",
	 "cap": "THE GALLERY. SOMETHING IS WATCHING FROM THE LEDGES."},
	{"x": 3720.0, "w": 1200.0, "top": 58.0, "slant": -22.0, "ice": true,
	 "name": "THE CLIMB",
	 "cap": "BACK INTO THE SNOW, HIGHER THIS TIME. KICK OFF THE WALLS."},
	{"x": 4960.0, "w": 1200.0, "top": 28.0, "slant": 26.0, "ice": false,
	 "name": "THE CHEST",
	 "cap": "SOMETHING WAS LEFT UP HERE. OPEN IT."},
	{"x": 6200.0, "w": 1200.0, "top": 60.0, "slant": -26.0, "ice": false,
	 "name": "THE BOW",
	 "cap": "THE LAST WALL. THE BOW IS AT THE TOP."},
]

## 13 ledge heights per panel; every step is <= 48 px, so a plain jump clears it
const LEDGE_Y := [
	[246.0, 198.0, 158.0, 198.0, 246.0, 246.0, 198.0, 158.0, 198.0, 246.0, 246.0, 198.0, 158.0],
	[246.0, 198.0, 198.0, 246.0, 246.0, 198.0, 158.0, 198.0, 246.0, 246.0, 198.0, 198.0, 246.0],
	[246.0, 198.0, 158.0, 198.0, 246.0, 246.0, 198.0, 158.0, 158.0, 198.0, 246.0, 246.0, 198.0],
	[246.0, 198.0, 158.0, 118.0, 158.0, 198.0, 246.0, 246.0, 198.0, 158.0, 118.0, 158.0, 198.0],
	[246.0, 246.0, 198.0, 158.0, 198.0, 246.0, 246.0, 198.0, 158.0, 198.0, 246.0, 246.0, 198.0],
	[246.0, 198.0, 158.0, 118.0, 158.0, 198.0, 246.0, 198.0, 158.0, 118.0, 158.0, 198.0, 246.0],
]

## ledges that are tall pillars: their sides can be wall-jumped
const PILLARS := [
	[], [3, 9], [4, 8], [3, 10], [5, 11], [2, 6, 10],
]

var player: CharacterBody2D
var camera: Camera2D
var font: Font
var hud: Label
var visited: Array = []
var _music: AudioStreamPlayer
var _sfx: AudioStreamPlayer
var _snd_panel: AudioStream
var rotate_hint: Label
var _t := 0.0
var _cap_lines: Array = []
var enemies: Array = []
var ice_zones: Array = []
var has_bow := false
var chest_opened := false
var bow_item: Node2D
var chest_item: Node2D
var fps_label: Label
var respawn_x := 90.0
var fade: ColorRect
var _fps_t := 0.0
var _hint: Label
var _hint_t := 0.0
var _map: Control
var fx: Node2D
var _cur_panel := 0
var _ledges: Array = []      # [{x, y, w, tall, panel}]
var _dust_t := 0.0


func _ready() -> void:
	font = load("res://assets/fonts/PixelOperator8-Bold.ttf")
	_snd_panel = load("res://assets/sounds/coin.wav")
	_sfx = AudioStreamPlayer.new()
	add_child(_sfx)
	visited.resize(PANELS.size())
	visited.fill(false)

	for p in PANELS:
		_cap_lines.append(_wrap(p["cap"], float(p["w"]) - 90.0, 9))

	_build_geometry()

	fx = Node2D.new()
	fx.set_script(load("res://scripts/fx.gd"))
	fx.z_index = 5
	add_child(fx)

	_build_player()
	_build_camera()
	_build_hud()
	_build_touch()
	_build_audio()

	var map_layer := CanvasLayer.new()
	map_layer.layer = 8
	add_child(map_layer)
	_map = Control.new()
	_map.set_script(load("res://scripts/map_screen.gd"))
	_map.set("page", self)
	_map.process_mode = Node.PROCESS_MODE_ALWAYS
	map_layer.add_child(_map)

	fade = ColorRect.new()
	fade.set_anchors_preset(Control.PRESET_FULL_RECT)
	fade.color = Color(0.949, 0.937, 0.91, 0)
	fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var fl := CanvasLayer.new()
	fl.layer = 9
	add_child(fl)
	fl.add_child(fade)


func _ledge_positions(panel_i: int) -> Array:
	var p: Dictionary = PANELS[panel_i]
	var out: Array = []
	var left := float(p["x"]) + 60.0
	var usable := float(p["w"]) - 120.0
	var step := usable / float(LEDGE_Y[panel_i].size() - 1)
	for i in LEDGE_Y[panel_i].size():
		out.append([left + step * float(i), float(LEDGE_Y[panel_i][i]), 52.0,
			PILLARS[panel_i].has(i)])
	return out


func _build_geometry() -> void:
	# one long floor under the whole page
	var ground := StaticBody2D.new()
	ground.position = Vector2(WORLD_W * 0.5, GROUND_Y + 20.0)
	var gshape := CollisionShape2D.new()
	var grect := RectangleShape2D.new()
	grect.size = Vector2(WORLD_W, 40.0)
	gshape.shape = grect
	ground.add_child(gshape)
	add_child(ground)

	for i in PANELS.size():
		var p: Dictionary = PANELS[i]
		if bool(p["ice"]):
			ice_zones.append(Rect2(float(p["x"]), GROUND_Y - 70.0, float(p["w"]), 90.0))

		for plat in _ledge_positions(i):
			var tall: bool = plat[3]
			var body := StaticBody2D.new()
			body.position = Vector2(plat[0], plat[1])
			body.add_to_group("platform")
			body.set_meta("w", plat[2])
			var cs := CollisionShape2D.new()
			var rect := RectangleShape2D.new()
			var h := 220.0 if tall else 14.0
			rect.size = Vector2(plat[2], h)
			cs.shape = rect
			cs.position = Vector2(0, h * 0.5)
			body.add_child(cs)
			add_child(body)
			_ledges.append({"x": plat[0], "y": plat[1], "w": plat[2], "tall": tall, "panel": i})

	var l4: Array = _ledge_positions(4)[4]
	chest_item = _make_pickup("chest", Vector2(l4[0], l4[1] - 20.0))
	var l6: Array = _ledge_positions(5)[3]
	bow_item = _make_pickup("bow", Vector2(l6[0], l6[1] - 22.0))

	# ink blots sit on ledges, never on the walking path
	for e in [[1500.0, 194.0, 1460.0, 1580.0], [2900.0, 194.0, 2860.0, 2980.0],
			[4300.0, 194.0, 4260.0, 4380.0], [6600.0, 194.0, 6560.0, 6680.0]]:
		var en := Area2D.new()
		en.set_script(load("res://scripts/enemy.gd"))
		en.setup(e[0], e[1], e[2], e[3])
		add_child(en)
		enemies.append(en)


func _make_pickup(kind: String, pos: Vector2) -> Area2D:
	var a := Area2D.new()
	a.collision_layer = 0
	a.collision_mask = 1
	a.position = pos
	var cs := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(56, 56)
	cs.shape = rect
	a.add_child(cs)
	var art := Node2D.new()
	art.set_script(load("res://scripts/pickup_art.gd"))
	art.set("kind", kind)
	a.add_child(art)
	a.body_entered.connect(_on_pickup.bind(kind))
	add_child(a)
	return a


func _on_pickup(body: Node, kind: String) -> void:
	if not body.has_method("hit"):
		return
	if kind == "chest":
		if chest_opened:
			return
		chest_opened = true
		_sfx.stream = _snd_panel
		_sfx.play()
		if chest_item:
			fx.burst(chest_item.global_position, RED)
			chest_item.queue_free()
		return
	if kind == "bow":
		if has_bow:
			return
		has_bow = true
		_sfx.stream = _snd_panel
		_sfx.play()
		if bow_item:
			fx.burst(bow_item.global_position, RED)
			bow_item.queue_free()
		hud.text = "PANELS READ  %d / 6   -   BOW TAKEN" % _read_count()
		_hint.text = "X / SHOOT  -  THE BOW IS YOURS"
		_hint_t = 4.0


func _build_player() -> void:
	player = CharacterBody2D.new()
	player.set_script(load("res://scripts/player.gd"))
	player.position = Vector2(90, GROUND_Y - 24)
	player.shot_fired.connect(_on_shot)
	player.hurt.connect(_knock_back)
	player.dashed.connect(_on_dash)
	add_child(player)


func _build_camera() -> void:
	camera = Camera2D.new()
	camera.limit_left = 0
	camera.limit_right = int(WORLD_W)
	camera.limit_top = 0
	camera.limit_bottom = 360
	camera.position_smoothing_enabled = true
	camera.position_smoothing_speed = 8.0
	camera.offset = Vector2(0, -30)
	player.add_child(camera)
	camera.make_current()


func _build_hud() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	hud = Label.new()
	hud.position = Vector2(8, 6)
	hud.add_theme_font_override("font", font)
	hud.add_theme_font_size_override("font_size", 10)
	hud.add_theme_color_override("font_color", Color(0.06, 0.06, 0.07, 1))
	hud.text = "PANELS READ  0 / 6   -   NO BOW"

	fps_label = Label.new()
	fps_label.position = Vector2(8, 20)
	fps_label.add_theme_font_override("font", font)
	fps_label.add_theme_font_size_override("font_size", 8)
	fps_label.add_theme_color_override("font_color", Color(0.45, 0.45, 0.48, 1))
	layer.add_child(fps_label)
	layer.add_child(hud)

	_hint = Label.new()
	_hint.position = Vector2(8, 336)
	_hint.add_theme_font_override("font", font)
	_hint.add_theme_font_size_override("font_size", 8)
	_hint.add_theme_color_override("font_color", Color(0.3, 0.3, 0.33, 1))
	_hint.text = "ARROWS / A-D  MOVE   -   SPACE  JUMP   -   SHIFT  DASH   -   DOWN  SLIDE   -   M  MAP"
	_hint_t = 12.0
	layer.add_child(_hint)

	rotate_hint = Label.new()
	rotate_hint.text = "BEST IN LANDSCAPE - ROTATE YOUR PHONE"
	rotate_hint.position = Vector2(0, 330)
	rotate_hint.size = Vector2(640, 14)
	rotate_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	rotate_hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rotate_hint.add_theme_font_override("font", font)
	rotate_hint.add_theme_font_size_override("font_size", 14)
	rotate_hint.add_theme_color_override("font_color", Color(0.06, 0.06, 0.07, 1))
	rotate_hint.visible = false
	layer.add_child(rotate_hint)


func _build_touch() -> void:
	var layer := CanvasLayer.new()
	layer.layer = 2
	add_child(layer)

	var left := _touch_button("<", Vector2(14, 306), layer)
	left.button_down.connect(func(): player.touch_left = true)
	left.button_up.connect(func(): player.touch_left = false)

	var right := _touch_button(">", Vector2(66, 306), layer)
	right.button_down.connect(func(): player.touch_right = true)
	right.button_up.connect(func(): player.touch_right = false)

	var dash := _touch_button("DASH", Vector2(430, 300), layer)
	dash.custom_minimum_size = Vector2(56, 44)
	dash.size = Vector2(56, 44)
	dash.pressed.connect(func(): player.start_dash())

	var shoot_btn := _touch_button("SHOOT", Vector2(490, 300), layer)
	shoot_btn.custom_minimum_size = Vector2(60, 44)
	shoot_btn.size = Vector2(60, 44)
	shoot_btn.pressed.connect(func():
		if has_bow:
			player.shoot())

	var jump := _touch_button("JUMP", Vector2(554, 300), layer)
	jump.custom_minimum_size = Vector2(72, 44)
	jump.size = Vector2(72, 44)
	jump.button_down.connect(func(): player.set_jump_held(true))
	jump.button_up.connect(func(): player.set_jump_held(false))

	var mapb := _touch_button("MAP", Vector2(14, 262), layer)
	mapb.custom_minimum_size = Vector2(50, 30)
	mapb.size = Vector2(50, 30)
	mapb.pressed.connect(_toggle_map)


func _touch_button(text: String, pos: Vector2, parent: Node) -> Button:
	var b := Button.new()
	b.text = text
	b.position = pos
	b.size = Vector2(46, 44)
	b.custom_minimum_size = Vector2(46, 44)
	b.add_theme_font_override("font", font)
	b.add_theme_font_size_override("font_size", 12)
	b.focus_mode = Control.FOCUS_NONE
	b.action_mode = BaseButton.ACTION_MODE_BUTTON_PRESS
	b.modulate = Color(1, 1, 1, 0.5)
	parent.add_child(b)
	return b


func _build_audio() -> void:
	_music = AudioStreamPlayer.new()
	var stream := load("res://assets/music/time_for_adventure.mp3")
	if stream is AudioStreamMP3:
		stream.loop = true
	_music.stream = stream
	_music.volume_db = -12.0
	add_child(_music)
	_music.play()


func _toggle_map() -> void:
	if _map == null:
		return
	if _map.visible:
		_map.visible = false
		get_tree().paused = false
	else:
		_map.open(visited, _cur_panel)
		get_tree().paused = true


func _process(delta: float) -> void:
	if _map and _map.visible:
		return
	_t += delta
	_fps_t += delta
	if _hint_t > 0.0:
		_hint_t -= delta
		if _hint_t <= 0.0:
			_hint.text = ""
	if fps_label and _fps_t > 0.5:
		_fps_t = 0.0
		fps_label.text = "%d FPS" % Engine.get_frames_per_second()
	if rotate_hint:
		var win := DisplayServer.window_get_size()
		rotate_hint.visible = win.y > win.x and _t < 8.0

	if player:
		player.on_ice = false
		for z in ice_zones:
			if z.has_point(player.global_position + Vector2(0, -4)):
				player.on_ice = true
				break
		if player.state == "dash":
			_dust_t -= delta
			if _dust_t <= 0.0:
				_dust_t = 0.02
				fx.streak(player.global_position, player.facing)
		if player.state == "slide":
			_dust_t -= delta
			if _dust_t <= 0.0:
				_dust_t = 0.05
				fx.dust(player.global_position, -player.facing)

	# fell off the page
	if player and player.global_position.y > 420.0:
		_respawn()
		return

	# which panel is he standing in?
	if player:
		var px := player.global_position.x
		for i in PANELS.size():
			var p: Dictionary = PANELS[i]
			if px >= float(p["x"]) and px <= float(p["x"]) + float(p["w"]):
				if not visited[i]:
					visited[i] = true
					_cur_panel = i
					respawn_x = float(p["x"]) + 60.0
					hud.text = "PANELS READ  %d / 6   -   %s" % [_read_count(), "BOW" if has_bow else "NO BOW"]
					_sfx.stream = _snd_panel
					_sfx.play()
					queue_redraw()


func _read_count() -> int:
	var n := 0
	for v in visited:
		if v:
			n += 1
	return n


func _on_dash() -> void:
	if fx:
		fx.dust(player.global_position, -player.facing)


func _on_shot(from: Vector2, dir: int) -> void:
	if fx:
		fx.arrow(from, dir)
	var best: Node = null
	var best_d := 340.0
	for e in enemies:
		if not is_instance_valid(e) or not e.alive:
			continue
		var dx: float = e.global_position.x - from.x
		if signf(dx) != float(dir):
			continue
		if absf(e.global_position.y - from.y) > 70.0:
			continue
		if absf(dx) < best_d:
			best_d = absf(dx)
			best = e
	if best:
		if fx:
			fx.burst(best.global_position + Vector2(0, -14), RED)
		best.die()


func _knock_back() -> void:
	if player == null:
		return
	player.velocity = Vector2(-120.0 * float(player.facing), -190.0)
	if fx:
		fx.burst(player.global_position + Vector2(0, -20), RED)


func _respawn() -> void:
	if fade == null:
		return
	fade.color.a = 1.0
	player.global_position = Vector2(respawn_x, GROUND_Y - 40)
	player.velocity = Vector2.ZERO
	player.state = "normal"
	create_tween().tween_property(fade, "color:a", 0.0, 0.35)


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_M:
			_toggle_map()
			return
		if _map and _map.visible and event.keycode == KEY_ESCAPE:
			_toggle_map()
			return
		if event.keycode == KEY_ESCAPE:
			get_tree().paused = false
			get_tree().change_scene_to_file("res://scenes/MainMenu.tscn")
			return
		if event.keycode == KEY_X and has_bow:
			player.shoot()
			return
		if event.keycode == KEY_SHIFT or event.keycode == KEY_C:
			player.start_dash()
			return


# ------------------------------------------------------------------ drawing

func _draw() -> void:
	# paper
	draw_rect(Rect2(-200, -200, WORLD_W + 400, 900), Color(0.949, 0.937, 0.91, 1), true)

	# ground band
	draw_rect(Rect2(0, GROUND_Y, WORLD_W, 220), Color(0.906, 0.894, 0.867, 1), true)
	# ground ink line + a brush texture of short strokes
	draw_line(Vector2(0, GROUND_Y), Vector2(WORLD_W, GROUND_Y), INK, 3.0)
	for i in range(0, int(WORLD_W), 26):
		var h := 4.0 + fmod(float(i) * 7.31, 9.0)
		draw_line(Vector2(float(i), GROUND_Y + 6.0), Vector2(float(i) + 9.0, GROUND_Y + 6.0 + h),
			Color(0.05, 0.05, 0.06, 0.18), 1.4)

	for i in PANELS.size():
		_draw_panel(i)

	_draw_ledges()

	# sound effect bursting out of panel 3's frame
	if font:
		draw_set_transform(Vector2(1560, 150), -0.18, Vector2(1, 1))
		draw_string(font, Vector2(-120, 0), "THAK", HORIZONTAL_ALIGNMENT_LEFT, -1, 54, INK)
		draw_string(font, Vector2(-116, -3), "THAK", HORIZONTAL_ALIGNMENT_LEFT, -1, 54, PAPER)
		draw_set_transform(Vector2(0, 0), 0.0, Vector2(1, 1))

	# gutters between panels
	for i in range(1, PANELS.size()):
		var left_end := float(PANELS[i - 1]["x"]) + float(PANELS[i - 1]["w"])
		var right_start := float(PANELS[i]["x"])
		var mid := (left_end + right_start) * 0.5
		draw_line(Vector2(mid - 3, 30), Vector2(mid - 3, GROUND_Y), Color(0.04, 0.04, 0.05, 0.25), 1.0)
		draw_line(Vector2(mid + 3, 30), Vector2(mid + 3, GROUND_Y), Color(0.04, 0.04, 0.05, 0.25), 1.0)


func _draw_panel(i: int) -> void:
	var p: Dictionary = PANELS[i]
	var x := float(p["x"])
	var w := float(p["w"])
	var top := float(p["top"])
	var slant := float(p["slant"])

	var quad := PackedVector2Array([
		Vector2(x, top), Vector2(x + w, top + slant),
		Vector2(x + w, GROUND_Y), Vector2(x, GROUND_Y),
	])
	draw_colored_polygon(quad, PAPER)

	# sky wash and far hills, kept faint so the platforming reads
	_hill(x + w * 0.28, GROUND_Y - 10.0, w * 0.42, 120.0, Color(0.05, 0.05, 0.06, 0.07))
	_hill(x + w * 0.72, GROUND_Y - 10.0, w * 0.46, 150.0, Color(0.05, 0.05, 0.06, 0.05))

	# halftone band under the top edge
	var band_top := top + 26.0
	for gy in range(int(band_top), int(band_top + 84), 18):
		for gx in range(int(x) + 14, int(x + w) - 14, 18):
			var d := clampf(float(gy - band_top) / 96.0, 0.0, 1.0)
			draw_circle(Vector2(gx, gy + (gx - x) / w * slant), 0.6 + d * 1.5, Color(0.1, 0.1, 0.12, 0.13))

	# a few ink trees standing on the ground line
	var tx := x + 90.0
	var k := 0
	while tx < x + w - 60.0:
		if k % 2 == 0:
			_tree(tx, GROUND_Y, 46.0 + fmod(tx * 0.37, 22.0))
		tx += 148.0
		k += 1

	# border
	var outline := quad.duplicate()
	outline.append(quad[0])
	draw_polyline(outline, Color(0.04, 0.04, 0.05, 1), 5.0, true)

	# panel tab
	draw_rect(Rect2(x + 12, top + 8, 74, 15), INK, true)
	if font:
		draw_string(font, Vector2(x + 20, top + 19), "PANEL %d" % (i + 1),
			HORIZONTAL_ALIGNMENT_LEFT, -1, 9, Color(0.95, 0.94, 0.91, 1))

		# caption box
		var lines: Array = _cap_lines[i]
		var bx := x + 20.0
		var by := top + 36.0
		var bw := 0.0
		for line in lines:
			bw = maxf(bw, font.get_string_size(line, HORIZONTAL_ALIGNMENT_LEFT, -1, 9).x)
		bw += 26.0
		var bh := float(lines.size()) * 12.0 + 16.0
		draw_rect(Rect2(bx, by, bw, bh), Color(1, 1, 1, 1), true)
		draw_rect(Rect2(bx, by, bw, bh), INK, false, 2.5)
		draw_colored_polygon(PackedVector2Array([
			Vector2(bx + 26, by + bh), Vector2(bx + 44, by + bh), Vector2(bx + 18, by + bh + 14)]),
			Color(1, 1, 1, 1))
		draw_line(Vector2(bx + 26, by + bh), Vector2(bx + 18, by + bh + 14), INK, 2.5)
		draw_line(Vector2(bx + 44, by + bh), Vector2(bx + 18, by + bh + 14), INK, 2.5)
		var y := by + 18.0
		for line in lines:
			draw_string(font, Vector2(bx + 13, y), line, HORIZONTAL_ALIGNMENT_LEFT, -1, 9,
				Color(0.06, 0.06, 0.07, 1))
			y += 12.0


func _hill(cx: float, base_y: float, w: float, h: float, col: Color) -> void:
	var pts := PackedVector2Array()
	pts.append(Vector2(cx - w * 0.5, base_y))
	for i in 13:
		var t := float(i) / 12.0
		var px := cx - w * 0.5 + w * t
		var py := base_y - h * sin(t * PI) * (0.72 + 0.28 * sin(t * 9.0))
		pts.append(Vector2(px, py))
	pts.append(Vector2(cx + w * 0.5, base_y))
	draw_colored_polygon(pts, col)


func _tree(x: float, base_y: float, h: float) -> void:
	# a sumi-e tree: one trunk stroke, two canopy washes
	draw_line(Vector2(x, base_y), Vector2(x + 2.0, base_y - h * 0.62), Color(0.05, 0.05, 0.06, 0.22), 4.0, true)
	draw_circle(Vector2(x + 2.0, base_y - h * 0.78), h * 0.26, Color(0.05, 0.05, 0.06, 0.10))
	draw_circle(Vector2(x - h * 0.16, base_y - h * 0.66), h * 0.18, Color(0.05, 0.05, 0.06, 0.08))
	draw_circle(Vector2(x + h * 0.20, base_y - h * 0.62), h * 0.16, Color(0.05, 0.05, 0.06, 0.08))


func _draw_ledges() -> void:
	for l in _ledges:
		var x: float = l["x"]
		var y: float = l["y"]
		var w: float = l["w"]
		var tall: bool = l["tall"]
		if tall:
			# a pillar: black slab, white top edge, ink wash down the side
			draw_rect(Rect2(x - w * 0.5, y, w, GROUND_Y - y), INK, true)
			draw_rect(Rect2(x - w * 0.5, y, w, 5.0), PAPER, true)
			draw_line(Vector2(x - w * 0.5 + 6, y + 10), Vector2(x - w * 0.5 + 6, GROUND_Y - 6),
				Color(0.98, 0.976, 0.96, 0.16), 1.4)
		else:
			# a floating ledge: a brush stroke with a wet underside
			draw_rect(Rect2(x - w * 0.5, y, w, 12.0), INK, true)
			draw_rect(Rect2(x - w * 0.5 + 2, y, w - 4.0, 3.0), PAPER, true)
			for k in 5:
				var px := x - w * 0.5 + 6.0 + float(k) * (w - 12.0) / 4.0
				var dh := 4.0 + fmod(px * 3.7, 7.0)
				draw_line(Vector2(px, y + 12.0), Vector2(px + 1.0, y + 12.0 + dh), INK, 1.6, true)


func _wrap(text: String, max_w: float, size: int) -> Array:
	var words := text.split(" ")
	var lines: Array = []
	var line := ""
	for word in words:
		var test := word if line == "" else line + " " + word
		if font.get_string_size(test, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x > max_w and line != "":
			lines.append(line)
			line = word
		else:
			line = test
	if line != "":
		lines.append(line)
	return lines
