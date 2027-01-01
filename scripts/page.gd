extends Node2D
## Act I: the level IS a manga page. Six panels on one sheet, read right to left
## and top to bottom, and the gutters between them are gaps you fall through.
## Everything is ink on paper, drawn in code.

const INK := Color(0.05, 0.05, 0.06, 1)
const RED := Color(0.78, 0.16, 0.12, 1)
const PAPER := Color(0.98, 0.976, 0.96, 1)
const PAPER_BG := Color(0.949, 0.937, 0.91, 1)

const PANEL_W := 900.0
const PANEL_H := 380.0
const GUTTER := 44.0
const MARGIN := 44.0
const FLOOR_OFF := 340.0        # floor surface, from the panel top
const PAGE_W := MARGIN * 2.0 + PANEL_W * 2.0 + GUTTER
const PAGE_H := MARGIN * 2.0 + PANEL_H * 3.0 + GUTTER * 2.0

## Read order is the manga order: right to left, top to bottom.
## exit: "left" and "right" are gutter jumps, "down_left"/"down_right" are drops
## through a gap in the floor into the panel below.
const PANELS := [
	{"col": 1, "row": 0, "name": "I  THE ROAD", "ice": false, "exit": "left",
	 "cap": "THE VILLAGE ENDS HERE. HE HAS NO TEACHER, AND NO BOW WORTH THE NAME."},
	{"col": 0, "row": 0, "name": "II  SNOW LINE", "ice": true, "exit": "down_left",
	 "cap": "SNOW. HIS FEET SLIP, SO HE LEARNS TO LAND EARLY. THE FLOOR ENDS ON THE LEFT."},
	{"col": 0, "row": 1, "name": "III  THE GALLERY", "ice": false, "exit": "right",
	 "cap": "THE GALLERY. SOMETHING IS WATCHING FROM THE LEDGES."},
	{"col": 1, "row": 1, "name": "IV  THE CLIMB", "ice": true, "exit": "down_right",
	 "cap": "BACK INTO THE SNOW, HIGHER THIS TIME. KICK OFF THE WALLS."},
	{"col": 1, "row": 2, "name": "V  THE CHEST", "ice": false, "exit": "left",
	 "cap": "SOMETHING WAS LEFT UP HERE. OPEN IT."},
	{"col": 0, "row": 2, "name": "VI  THE BOW", "ice": false, "exit": "none",
	 "cap": "THE LAST PANEL. THE BOW IS AT THE TOP OF IT."},
]

## nine ledge heights per panel, from the panel top; every step is <= 48 px
const LEDGE_OFF := [
	[300.0, 256.0, 212.0, 256.0, 300.0, 300.0, 256.0, 212.0, 256.0],
	[300.0, 256.0, 256.0, 300.0, 300.0, 256.0, 212.0, 256.0, 300.0],
	[300.0, 256.0, 212.0, 256.0, 300.0, 300.0, 256.0, 212.0, 256.0],
	[300.0, 256.0, 212.0, 168.0, 212.0, 256.0, 300.0, 256.0, 212.0],
	[300.0, 300.0, 256.0, 212.0, 256.0, 300.0, 300.0, 256.0, 212.0],
	[300.0, 256.0, 212.0, 168.0, 212.0, 256.0, 300.0, 256.0, 212.0],
]

## ledges that are tall pillars: their sides can be wall-jumped
const PILLARS := [[3, 7], [4], [2, 6], [3, 7], [4], [2, 6]]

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
var respawn := Vector2(90, 100)
var fade: ColorRect
var _fps_t := 0.0
var _hint: Label
var _hint_t := 0.0
var _map: Control
var fx: Node2D
var _cur_panel := 0
var _ledges: Array = []
var _floors: Array = []
var _dust_t := 0.0
var _end_layer: CanvasLayer


func panel_rect(i: int) -> Rect2:
	var p: Dictionary = PANELS[i]
	var x := MARGIN + float(p["col"]) * (PANEL_W + GUTTER)
	var y := MARGIN + float(p["row"]) * (PANEL_H + GUTTER)
	return Rect2(x, y, PANEL_W, PANEL_H)


func _ready() -> void:
	font = load("res://assets/fonts/PixelOperator8-Bold.ttf")
	_snd_panel = load("res://assets/sounds/coin.wav")
	_sfx = AudioStreamPlayer.new()
	add_child(_sfx)
	visited.resize(PANELS.size())
	visited.fill(false)

	for i in PANELS.size():
		_cap_lines.append(_wrap(PANELS[i]["cap"], PANEL_W - 120.0, 9))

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


func _ledge_rects(i: int) -> Array:
	var r := panel_rect(i)
	var out: Array = []
	var left := r.position.x + 50.0
	var step := (PANEL_W - 100.0) / float(LEDGE_OFF[i].size() - 1)
	for k in LEDGE_OFF[i].size():
		out.append([left + step * float(k), r.position.y + float(LEDGE_OFF[i][k]),
			PANEL_W / 16.0, PILLARS[i].has(k)])
	return out


func _build_geometry() -> void:
	for i in PANELS.size():
		var r := panel_rect(i)
		var exit_kind: String = PANELS[i]["exit"]
		var floor_y := r.position.y + FLOOR_OFF

		# the floor of the panel; the exit side can have a gap to drop through
		var fx0 := r.position.x
		var fx1 := r.position.x + PANEL_W
		if exit_kind == "down_left":
			fx0 += 76.0
		elif exit_kind == "down_right":
			fx1 -= 76.0
		var fw := fx1 - fx0
		var floor_body := StaticBody2D.new()
		floor_body.position = Vector2((fx0 + fx1) * 0.5, floor_y + 14.0)
		floor_body.add_to_group("platform")
		floor_body.set_meta("w", fw)
		var fcs := CollisionShape2D.new()
		var frect := RectangleShape2D.new()
		frect.size = Vector2(fw, 28.0)
		fcs.shape = frect
		floor_body.add_child(fcs)
		add_child(floor_body)
		_floors.append({"x0": fx0, "x1": fx1, "y": floor_y, "panel": i})

		if bool(PANELS[i]["ice"]):
			ice_zones.append(Rect2(r.position.x, floor_y - 70.0, PANEL_W, 90.0))

		for plat in _ledge_rects(i):
			var tall: bool = plat[3]
			var body := StaticBody2D.new()
			body.position = Vector2(plat[0], plat[1])
			body.add_to_group("platform")
			body.set_meta("w", plat[2])
			var cs := CollisionShape2D.new()
			var rect := RectangleShape2D.new()
			var h := 200.0 if tall else 14.0
			rect.size = Vector2(plat[2], h)
			cs.shape = rect
			cs.position = Vector2(0, h * 0.5)
			body.add_child(cs)
			add_child(body)
			_ledges.append({"x": plat[0], "y": plat[1], "w": plat[2], "tall": tall, "panel": i})

	# the chest in panel 5, the bow in panel 6
	var c: Array = _ledge_rects(4)[4]
	chest_item = _make_pickup("chest", Vector2(c[0], c[1] - 20.0))
	var b: Array = _ledge_rects(5)[3]
	bow_item = _make_pickup("bow", Vector2(b[0], b[1] - 22.0))

	# ink blots on the ledges of the gallery and the climb
	for i in [2, 3, 5]:
		var r2 := panel_rect(i)
		var l: Array = _ledge_rects(i)[4]
		var en := Area2D.new()
		en.set_script(load("res://scripts/enemy.gd"))
		en.setup(l[0], l[1] - 2.0, l[0] - 70.0, l[0] + 70.0)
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
		hud.text = "PAGE 1   -   PANELS READ %d / 6   -   BOW TAKEN" % _read_count()
		_show_end()


func _build_player() -> void:
	player = CharacterBody2D.new()
	player.set_script(load("res://scripts/player.gd"))
	var r := panel_rect(0)
	player.position = Vector2(r.position.x + PANEL_W - 110.0, r.position.y + FLOOR_OFF - 26.0)
	respawn = player.position
	player.shot_fired.connect(_on_shot)
	player.hurt.connect(_knock_back)
	player.dashed.connect(_on_dash)
	add_child(player)


func _build_camera() -> void:
	camera = Camera2D.new()
	camera.limit_left = 0
	camera.limit_right = int(PAGE_W)
	camera.limit_top = 0
	camera.limit_bottom = int(PAGE_H)
	camera.position_smoothing_enabled = true
	camera.position_smoothing_speed = 7.0
	player.add_child(camera)
	camera.make_current()


func _build_hud() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	hud = Label.new()
	hud.position = Vector2(10, 8)
	hud.add_theme_font_override("font", font)
	hud.add_theme_font_size_override("font_size", 10)
	hud.add_theme_color_override("font_color", Color(0.06, 0.06, 0.07, 1))
	hud.text = "PAGE 1   -   PANELS READ 0 / 6   -   NO BOW"

	fps_label = Label.new()
	fps_label.position = Vector2(10, 22)
	fps_label.add_theme_font_override("font", font)
	fps_label.add_theme_font_size_override("font_size", 8)
	fps_label.add_theme_color_override("font_color", Color(0.55, 0.55, 0.58, 1))
	layer.add_child(fps_label)
	layer.add_child(hud)

	_hint = Label.new()
	_hint.position = Vector2(10, 340)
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
	if not DisplayServer.is_touchscreen_available():
		return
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
	b.modulate = Color(1, 1, 1, 0.55)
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


func _show_end() -> void:
	if _end_layer != null:
		return
	await get_tree().create_timer(1.2).timeout
	_end_layer = CanvasLayer.new()
	_end_layer.layer = 10
	_end_layer.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(_end_layer)
	var back := ColorRect.new()
	back.set_anchors_preset(Control.PRESET_FULL_RECT)
	back.color = Color(0.06, 0.06, 0.08, 0.88)
	_end_layer.add_child(back)

	var t1 := Label.new()
	t1.text = "END OF ACT I"
	t1.position = Vector2(0, 120)
	t1.size = Vector2(640, 40)
	t1.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	t1.add_theme_font_override("font", font)
	t1.add_theme_font_size_override("font_size", 34)
	t1.add_theme_color_override("font_color", Color(0.98, 0.976, 0.96, 1))
	_end_layer.add_child(t1)

	var t2 := Label.new()
	t2.text = "The bow is his. The thumb is already gone.\nAct II - the clay teacher - is next."
	t2.position = Vector2(0, 176)
	t2.size = Vector2(640, 50)
	t2.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	t2.add_theme_font_override("font", font)
	t2.add_theme_font_size_override("font_size", 12)
	t2.add_theme_color_override("font_color", Color(0.80, 0.80, 0.78, 1))
	_end_layer.add_child(t2)

	var again := Button.new()
	again.text = "BACK TO THE MENU"
	again.position = Vector2(220, 250)
	again.size = Vector2(200, 40)
	again.add_theme_font_override("font", font)
	again.add_theme_font_size_override("font_size", 12)
	again.pressed.connect(func():
		get_tree().paused = false
		get_tree().change_scene_to_file("res://scenes/MainMenu.tscn"))
	_end_layer.add_child(again)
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
		elif player.state == "slide":
			_dust_t -= delta
			if _dust_t <= 0.0:
				_dust_t = 0.05
				fx.dust(player.global_position, -player.facing)

	# fell off the page
	if player and (player.global_position.y > PAGE_H + 60.0 or player.global_position.x < -40.0
			or player.global_position.x > PAGE_W + 40.0):
		_respawn()
		return

	# which panel is he standing in?
	if player:
		for i in PANELS.size():
			var r := panel_rect(i)
			if r.has_point(player.global_position):
				if not visited[i]:
					visited[i] = true
					_cur_panel = i
					respawn = _entry_point(i)
					hud.text = "PAGE 1   -   PANELS READ %d / 6   -   %s" % [_read_count(), "BOW" if has_bow else "NO BOW"]
					_sfx.stream = _snd_panel
					_sfx.play()
					queue_redraw()
				break


func _entry_point(i: int) -> Vector2:
	# where you land when you fall into a panel from above
	var r := panel_rect(i)
	var exit_kind: String = PANELS[i]["exit"]
	if exit_kind == "down_left":
		return Vector2(r.position.x + 120.0, r.position.y + FLOOR_OFF - 30.0)
	if exit_kind == "down_right":
		return Vector2(r.position.x + PANEL_W - 120.0, r.position.y + FLOOR_OFF - 30.0)
	return Vector2(r.position.x + PANEL_W - 120.0, r.position.y + FLOOR_OFF - 30.0)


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
	player.global_position = respawn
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
	# the sheet
	draw_rect(Rect2(-200, -200, PAGE_W + 400, PAGE_H + 400), PAPER_BG, true)

	for i in PANELS.size():
		_draw_panel(i)

	_draw_floors()
	_draw_ledges()

	# sound effect bursting out of the gallery panel
	if font:
		var g := panel_rect(2)
		draw_set_transform(Vector2(g.position.x + 420, g.position.y + 150), -0.18, Vector2(1, 1))
		draw_string(font, Vector2(-120, 0), "THAK", HORIZONTAL_ALIGNMENT_LEFT, -1, 54, INK)
		draw_string(font, Vector2(-116, -3), "THAK", HORIZONTAL_ALIGNMENT_LEFT, -1, 54, PAPER)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _draw_panel(i: int) -> void:
	var r := panel_rect(i)
	var x := r.position.x
	var y := r.position.y

	draw_rect(r, PAPER, true)

	# far hills and trees, faint
	Ink.hill(self, x + PANEL_W * 0.30, y + FLOOR_OFF, PANEL_W * 0.5, 150.0, Color(0.05, 0.05, 0.06, 0.07))
	Ink.hill(self, x + PANEL_W * 0.74, y + FLOOR_OFF, PANEL_W * 0.52, 190.0, Color(0.05, 0.05, 0.06, 0.05))
	var tx := x + 110.0
	var k := 0
	while tx < x + PANEL_W - 90.0:
		if k % 2 == 0:
			Ink.tree(self, tx, y + FLOOR_OFF, 62.0 + fmod(tx * 0.37, 26.0), 0.11)
		tx += 170.0
		k += 1

	# halftone band under the top edge: one tiled texture, not thousands of dots
	var band := Rect2(x + 8.0, y + 8.0, PANEL_W - 16.0, 84.0)
	draw_texture_rect(Ink.halftone(), band, true)

	draw_rect(r, INK, false, 5.0)

	# panel tab
	draw_rect(Rect2(x + 14, y + 12, 84, 16), INK, true)
	if font:
		draw_string(font, Vector2(x + 22, y + 24), "PANEL %d" % (i + 1),
			HORIZONTAL_ALIGNMENT_LEFT, -1, 9, Color(0.95, 0.94, 0.91, 1))

		# caption box
		var lines: Array = _cap_lines[i]
		var bx := x + 14.0
		var by := y + 38.0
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
		var ty := by + 18.0
		for line in lines:
			draw_string(font, Vector2(bx + 13, ty), line, HORIZONTAL_ALIGNMENT_LEFT, -1, 9,
				Color(0.06, 0.06, 0.07, 1))
			ty += 12.0


func _draw_floors() -> void:
	for f in _floors:
		var x0: float = f["x0"]
		var x1: float = f["x1"]
		var y: float = f["y"]
		# the floor of a panel is a thick ink slab with a white top edge
		draw_rect(Rect2(x0, y, x1 - x0, 40.0), INK, true)
		draw_rect(Rect2(x0, y, x1 - x0, 4.0), PAPER, true)
		# brush texture under the slab
		var px := x0 + 8.0
		while px < x1 - 10.0:
			var h := 4.0 + fmod(px * 7.31, 9.0)
			draw_line(Vector2(px, y + 40.0), Vector2(px + 9.0, y + 40.0 + h),
				Color(0.05, 0.05, 0.06, 0.22), 1.4)
			px += 22.0


func _draw_ledges() -> void:
	for l in _ledges:
		var x: float = l["x"]
		var y: float = l["y"]
		var w: float = l["w"]
		var tall: bool = l["tall"]
		if tall:
			# a pillar: black slab, white top edge, a brush highlight down the side
			var bottom := _floor_y_for_panel(l["panel"])
			draw_rect(Rect2(x - w * 0.5, y, w, bottom - y), INK, true)
			draw_rect(Rect2(x - w * 0.5, y, w, 5.0), PAPER, true)
			draw_line(Vector2(x - w * 0.5 + 7, y + 12), Vector2(x - w * 0.5 + 7, bottom - 8),
				Color(0.98, 0.976, 0.96, 0.14), 1.4)
		else:
			draw_rect(Rect2(x - w * 0.5, y, w, 12.0), INK, true)
			draw_rect(Rect2(x - w * 0.5 + 2, y, w - 4.0, 3.0), PAPER, true)
			for k in 4:
				var px := x - w * 0.5 + 6.0 + float(k) * (w - 12.0) / 3.0
				var dh := 4.0 + fmod(px * 3.7, 7.0)
				draw_line(Vector2(px, y + 12.0), Vector2(px + 1.0, y + 12.0 + dh), INK, 1.6, true)


func _floor_y_for_panel(i: int) -> float:
	return panel_rect(i).position.y + FLOOR_OFF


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
