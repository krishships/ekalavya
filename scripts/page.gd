extends Node2D
## The level IS the manga page. Each panel is a room you walk and jump inside;
## the gutters between panels are gaps you have to clear.

const GROUND_Y := 300.0
const WORLD_W := 5560.0
## Act I level: six manga panels, left to right.
##   1 plain parkour   2 snow/ice parkour   3 gallery (slimes on ledges)
##   4 snow climb      5 chest             6 climb to the bow at the top
## The bow gates shooting: no bow, no arrow.

## x, width, caption, platforms as [x, y, width]
const PANELS := [
	{
		"x": 0.0, "w": 880.0, "top": 30.0, "slant": 24.0, "ice": false,
		"cap": "SIX WALLS BETWEEN HIM AND A BOW. THIS IS THE FIRST.",
		"plats": [[240.0, 246.0, 110.0], [450.0, 200.0, 90.0], [660.0, 244.0, 100.0]],
	},
	{
		"x": 920.0, "w": 880.0, "top": 64.0, "slant": -28.0, "ice": true,
		"cap": "SNOW. HIS FEET SLIP, SO HE LEARNS TO LAND EARLY.",
		"plats": [[1060.0, 244.0, 130.0], [1290.0, 198.0, 110.0], [1520.0, 242.0, 120.0]],
	},
	{
		"x": 1840.0, "w": 880.0, "top": 24.0, "slant": 30.0, "ice": false,
		"cap": "THE GALLERY. SHOOT THEM BEFORE THEY REACH YOU.",
		"plats": [[1980.0, 242.0, 110.0], [2200.0, 194.0, 100.0], [2420.0, 238.0, 110.0]],
	},
	{
		"x": 2760.0, "w": 880.0, "top": 58.0, "slant": -22.0, "ice": true,
		"cap": "BACK INTO THE SNOW, HIGHER THIS TIME.",
		"plats": [[2900.0, 244.0, 120.0], [3130.0, 196.0, 110.0], [3360.0, 240.0, 120.0]],
	},
	{
		"x": 3680.0, "w": 880.0, "top": 28.0, "slant": 26.0, "ice": false,
		"cap": "SOMETHING WAS LEFT UP HERE. OPEN IT.",
		"plats": [[3820.0, 244.0, 110.0], [4040.0, 194.0, 100.0], [4260.0, 238.0, 110.0]],
	},
	{
		"x": 4600.0, "w": 900.0, "top": 60.0, "slant": -26.0, "ice": false,
		"cap": "THE LAST WALL. THE BOW IS AT THE TOP.",
		"plats": [[4740.0, 246.0, 120.0], [4960.0, 200.0, 110.0],
				  [5180.0, 158.0, 110.0], [5400.0, 116.0, 130.0]],
	},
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

	_build_player()
	_build_camera()
	_build_hud()
	_build_touch()
	_build_audio()

	fade = ColorRect.new()
	fade.set_anchors_preset(Control.PRESET_FULL_RECT)
	fade.color = Color(0.949, 0.937, 0.91, 0)
	fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var fl := CanvasLayer.new()
	fl.layer = 9
	add_child(fl)
	fl.add_child(fade)


func _build_geometry() -> void:
	for p in PANELS:
		var floor_body := StaticBody2D.new()
		floor_body.position = Vector2(float(p["x"]) + float(p["w"]) * 0.5, GROUND_Y + 20.0)
		var fs := CollisionShape2D.new()
		var fr := RectangleShape2D.new()
		fr.size = Vector2(float(p["w"]), 40.0)
		fs.shape = fr
		floor_body.add_child(fs)
		add_child(floor_body)

		if bool(p["ice"]):
			ice_zones.append(Rect2(float(p["x"]), GROUND_Y - 70.0, float(p["w"]), 90.0))

		for plat in p["plats"]:
			var body := StaticBody2D.new()
			body.position = Vector2(plat[0], plat[1])
			var cs := CollisionShape2D.new()
			var rect := RectangleShape2D.new()
			rect.size = Vector2(plat[2], 12.0)
			cs.shape = rect
			body.add_child(cs)
			var art := Sprite2D.new()
			art.texture = load("res://assets/sprites/platforms.png")
			art.region_enabled = true
			art.region_rect = Rect2(0, 0, 32, 8)
			art.scale = Vector2(float(plat[2]) / 32.0, 1.5)
			if bool(p["ice"]):
				art.modulate = Color(0.78, 0.88, 1.0)
			body.add_child(art)
			add_child(body)

	chest_item = _make_pickup("chest", Vector2(4300, GROUND_Y - 22))
	bow_item = _make_pickup("bow", Vector2(5460, 116 - 24))

	# slimes that patrol their stretch of floor
	for e in [[1100.0, 194.0, 1065.0, 1175.0], [2210.0, 188.0, 2205.0, 2290.0],
			  [3150.0, 190.0, 3135.0, 3235.0], [4990.0, 188.0, 4965.0, 5060.0]]:
		var en := Area2D.new()
		en.set_script(load("res://scripts/enemy.gd"))
		en.setup(e[0], GROUND_Y, e[1], e[2])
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
			chest_item.queue_free()
		return
	if kind == "bow":
		if has_bow:
			return
		has_bow = true
		_sfx.stream = _snd_panel
		_sfx.play()
		if bow_item:
			bow_item.queue_free()
		hud.text = "PANELS READ  %d / 6   ·   BOW TAKEN" % _read_count()


func _build_player() -> void:
	player = CharacterBody2D.new()
	player.set_script(load("res://scripts/player.gd"))
	player.position = Vector2(90, GROUND_Y - 24)
	player.shot_fired.connect(_on_shot)
	player.hurt.connect(_knock_back)
	add_child(player)


func _build_camera() -> void:
	camera = Camera2D.new()
	camera.limit_left = 0
	camera.limit_right = int(WORLD_W)
	camera.limit_top = 0
	camera.limit_bottom = 360
	camera.position_smoothing_enabled = true
	camera.position_smoothing_speed = 8.0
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
	hud.text = "PANELS READ  0 / 6   ·   NO BOW"

	fps_label = Label.new()
	fps_label.position = Vector2(8, 20)
	fps_label.add_theme_font_override("font", font)
	fps_label.add_theme_font_size_override("font_size", 8)
	fps_label.add_theme_color_override("font_color", Color(0.45, 0.45, 0.48, 1))
	layer.add_child(fps_label)
	layer.add_child(hud)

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

	var shoot_btn := _touch_button("SHOOT", Vector2(484, 300), layer)
	shoot_btn.custom_minimum_size = Vector2(66, 44)
	shoot_btn.size = Vector2(66, 44)
	shoot_btn.action_mode = BaseButton.ACTION_MODE_BUTTON_PRESS
	shoot_btn.pressed.connect(func(): player.shoot())

	var jump := _touch_button("JUMP", Vector2(556, 300), layer)
	jump.custom_minimum_size = Vector2(70, 44)
	jump.size = Vector2(70, 44)
	jump.action_mode = BaseButton.ACTION_MODE_BUTTON_PRESS
	jump.button_down.connect(func(): player.set_jump_held(true))
	jump.button_up.connect(func(): player.set_jump_held(false))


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
	_music.volume_db = -10.0
	add_child(_music)
	_music.play()


func _process(delta: float) -> void:
	_t += delta
	_fps_t += delta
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

	# fell off the page
	if player and player.global_position.y > 420.0:
		_respawn()
		return

	# which panel is he standing in?
	if player:
		var px := player.global_position.x
		for i in PANELS.size():
			var p = PANELS[i]
			if px >= float(p["x"]) and px <= float(p["x"]) + float(p["w"]):
				if not visited[i]:
					visited[i] = true
					var n := 0
					for v in visited:
						if v:
							n += 1
					respawn_x = float(p["x"]) + 60.0
					hud.text = "PANELS READ  %d / 6   ·   %s" % [n, "BOW" if has_bow else "NO BOW"]
					_sfx.stream = _snd_panel
					_sfx.play()
					queue_redraw()


func _read_count() -> int:
	var n := 0
	for v in visited:
		if v:
			n += 1
	return n


func _on_shot(from: Vector2, dir: int) -> void:
	var best: Node = null
	var best_d := 340.0
	for e in enemies:
		if not is_instance_valid(e) or not e.alive:
			continue
		var dx: float = e.global_position.x - from.x
		if signf(dx) != float(dir):
			continue
		if absf(e.global_position.y - from.y) > 60.0:
			continue
		if absf(dx) < best_d:
			best_d = absf(dx)
			best = e
	if best:
		best.die()


func _knock_back() -> void:
	if player == null:
		return
	player.velocity = Vector2(-120.0 * float(player.facing), -190.0)


func _respawn() -> void:
	if fade == null:
		return
	fade.color.a = 1.0
	player.global_position = Vector2(respawn_x, GROUND_Y - 40)
	player.velocity = Vector2.ZERO
	create_tween().tween_property(fade, "color:a", 0.0, 0.35)


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_X:
		if player and has_bow:
			player.shoot()
		return
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_ESCAPE:
		get_tree().change_scene_to_file("res://scenes/MainMenu.tscn")


func _draw() -> void:
	draw_rect(Rect2(-200, -200, WORLD_W + 400, 900), Color(0.949, 0.937, 0.91, 1), true)
	draw_rect(Rect2(0, GROUND_Y, WORLD_W, 220), Color(0.906, 0.894, 0.867, 1), true)

	for i in PANELS.size():
		var p = PANELS[i]
		var x := float(p["x"])
		var w := float(p["w"])
		var top := float(p["top"])
		var slant := float(p["slant"])
		var cap: String = p["cap"]

		# frame is a slanted quad; the floor stays straight so jumps stay fair
		var quad := PackedVector2Array([
			Vector2(x, top),
			Vector2(x + w, top + slant),
			Vector2(x + w, GROUND_Y),
			Vector2(x, GROUND_Y),
		])
		draw_colored_polygon(quad, Color(0.98, 0.976, 0.96, 1))

		# halftone band inside the frame
		var band_top := top + 26.0
		for gy in range(int(band_top), int(band_top + 84), 18):
			for gx in range(int(x) + 14, int(x + w) - 14, 18):
				var d := clampf(float(gy - band_top) / 96.0, 0.0, 1.0)
				draw_circle(Vector2(gx, gy + (gx - x) / w * slant), 0.6 + d * 1.5,
					Color(0.1, 0.1, 0.12, 0.13))

		# border
		var outline := quad.duplicate()
		outline.append(quad[0])
		draw_polyline(outline, Color(0.04, 0.04, 0.05, 1), 5.0, true)

		# panel tab
		draw_rect(Rect2(x + 12, top + 8, 74, 15), Color(0.04, 0.04, 0.05, 1), true)
		if font:
			draw_string(font, Vector2(x + 20, top + 19), "PANEL %d" % (i + 1),
				HORIZONTAL_ALIGNMENT_LEFT, -1, 9, Color(0.95, 0.94, 0.91, 1))
			var lines: Array = _cap_lines[i]
			var bx := x + 20.0
			var by := top + 36.0
			var bw := 0.0
			for line in lines:
				bw = maxf(bw, font.get_string_size(line, HORIZONTAL_ALIGNMENT_LEFT, -1, 9).x)
			bw += 26.0
			var bh := float(lines.size()) * 12.0 + 16.0
			draw_rect(Rect2(bx, by, bw, bh), Color(1, 1, 1, 1), true)
			draw_rect(Rect2(bx, by, bw, bh), Color(0.04, 0.04, 0.05, 1), false, 2.5)
			# tail pointing down-left
			draw_colored_polygon(PackedVector2Array([
				Vector2(bx + 26, by + bh),
				Vector2(bx + 44, by + bh),
				Vector2(bx + 18, by + bh + 14),
			]), Color(1, 1, 1, 1))
			draw_line(Vector2(bx + 26, by + bh), Vector2(bx + 18, by + bh + 14), Color(0.04, 0.04, 0.05, 1), 2.5)
			draw_line(Vector2(bx + 44, by + bh), Vector2(bx + 18, by + bh + 14), Color(0.04, 0.04, 0.05, 1), 2.5)
			var y := by + 18.0
			for line in lines:
				draw_string(font, Vector2(bx + 13, y), line, HORIZONTAL_ALIGNMENT_LEFT, -1, 9,
					Color(0.06, 0.06, 0.07, 1))
				y += 12.0

	# sound effect bursting out of panel 3's frame
	if font:
		draw_set_transform(Vector2(1560, 150), -0.18, Vector2(1, 1))
		draw_string(font, Vector2(-120, 0), "THAK", HORIZONTAL_ALIGNMENT_LEFT, -1, 54,
			Color(0.04, 0.04, 0.05, 1))
		draw_string(font, Vector2(-116, -3), "THAK", HORIZONTAL_ALIGNMENT_LEFT, -1, 54,
			Color(0.98, 0.976, 0.96, 1))
		draw_set_transform(Vector2(0, 0), 0.0, Vector2(1, 1))

	# gutters between panels: a double rule, like a page gutter
	for i in range(1, PANELS.size()):
		var left_end := float(PANELS[i - 1]["x"]) + float(PANELS[i - 1]["w"])
		var right_start := float(PANELS[i]["x"])
		var mid := (left_end + right_start) * 0.5
		draw_line(Vector2(mid - 3, 30), Vector2(mid - 3, GROUND_Y), Color(0.04, 0.04, 0.05, 0.25), 1.0)
		draw_line(Vector2(mid + 3, 30), Vector2(mid + 3, GROUND_Y), Color(0.04, 0.04, 0.05, 0.25), 1.0)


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
