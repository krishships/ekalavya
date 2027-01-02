extends Node2D
## Act I. One manga panel at a time, full screen: the camera never scrolls, the
## page turns when you leave a panel. Everything is ink on paper, drawn in code.

const INK := Color(0.05, 0.05, 0.06, 1)
const RED := Color(0.78, 0.16, 0.12, 1)
const PAPER := Color(0.98, 0.976, 0.96, 1)
const PAPER_BG := Color(0.949, 0.937, 0.91, 1)

const PANEL_W := 640.0
const PANEL_H := 360.0
const FLOOR_Y := 320.0

## One screen per panel. floor = [x0, x1]; ledges = [x, y, w]; drop = the hole in
## the floor you fall through to reach the next panel.
const PANELS := [
	{"name": "THE ROAD", "ice": false, "exit": "left", "entry": Vector2(566, 290),
	 "floor": [0.0, 640.0],
	 "ledges": [[120, 280, 64], [240, 240, 64], [360, 280, 64], [480, 240, 64]],
	 "pillars": [], "drop": Rect2(), "enemies": []},

	{"name": "SNOW LINE + BOW", "ice": true, "exit": "down", "entry": Vector2(566, 290),
	 "floor": [120.0, 640.0],
	 "ledges": [[200, 280, 64], [320, 240, 64], [440, 280, 64], [540, 240, 64]],
	 "pillars": [], "drop": Rect2(-60, 336, 180, 120), "enemies": []},

	{"name": "THE GALLERY", "ice": false, "exit": "right", "entry": Vector2(40, -50),
	 "floor": [0.0, 640.0],
	 "ledges": [[90, 280, 64], [210, 240, 64], [330, 200, 64], [450, 240, 64], [560, 280, 64]],
	 "pillars": [], "drop": Rect2(), "enemies": [[210, 240, 150, 270, "patrol"], [450, 240, 390, 510, "hopper"]]},

	{"name": "THE CLIMB", "ice": true, "exit": "down", "entry": Vector2(60, 290),
	 "floor": [0.0, 520.0],
	 "ledges": [[90, 280, 64], [210, 240, 64], [330, 200, 64], [450, 240, 64]],
	 "pillars": [2], "drop": Rect2(520, 336, 140, 120), "enemies": []},

	{"name": "THE LAST CLIMB", "ice": false, "exit": "left", "entry": Vector2(40, -50),
	 "floor": [0.0, 640.0],
	 "ledges": [[110, 280, 64], [230, 240, 64], [350, 200, 64], [470, 240, 64], [560, 280, 64]],
	 "pillars": [], "drop": Rect2(), "enemies": []},

	{"name": "THE LAST PANEL", "ice": false, "exit": "none", "entry": Vector2(566, 290),
	 "floor": [0.0, 640.0],
	 "ledges": [[90, 280, 64], [210, 240, 64], [330, 200, 64], [450, 240, 64], [330, 150, 64]],
	 "pillars": [2], "drop": Rect2(), "enemies": [[330, 320, 120, 520, "boss"], [210, 240, 150, 270, "hopper"], [450, 240, 390, 510, "patrol"]]},
	{"name": "II - THE RIDGE", "ice": false, "exit": "left", "entry": Vector2(566, 290),
	 "floor": [0.0, 640.0],
	 "ledges": [[110, 280, 64], [230, 240, 64], [350, 200, 64], [470, 240, 64], [560, 280, 64]],
	 "pillars": [], "drop": Rect2(), "enemies": [[350, 200, 250, 450, "hopper"]]},

	{"name": "II - THE LONG DROP", "ice": true, "exit": "down", "entry": Vector2(566, 290),
	 "floor": [120.0, 640.0],
	 "ledges": [[220, 280, 64], [340, 240, 64], [460, 200, 64], [560, 240, 64]],
	 "pillars": [], "drop": Rect2(-60, 336, 180, 120), "enemies": []},

	{"name": "II - THE WATCHERS", "ice": false, "exit": "right", "entry": Vector2(40, -50),
	 "floor": [0.0, 640.0],
	 "ledges": [[90, 280, 64], [210, 240, 64], [330, 200, 64], [450, 240, 64], [560, 280, 64]],
	 "pillars": [], "drop": Rect2(), "enemies": [[210, 240, 150, 270, "hopper"], [450, 240, 390, 510, "hopper"]]},

	{"name": "II - THE SHAFT", "ice": false, "exit": "down", "entry": Vector2(60, 290),
	 "floor": [0.0, 520.0],
	 "ledges": [[90, 280, 64], [210, 240, 64], [330, 200, 64], [450, 240, 64]],
	 "pillars": [2], "drop": Rect2(520, 336, 140, 120), "enemies": []},

	{"name": "II - THE SEALS", "ice": false, "exit": "left", "entry": Vector2(40, -50),
	 "floor": [0.0, 640.0],
	 "ledges": [[110, 280, 64], [230, 240, 64], [350, 200, 64], [470, 240, 64], [560, 280, 64]],
	 "pillars": [], "drop": Rect2(), "enemies": [[350, 200, 250, 450, "patrol"]]},

	{"name": "II - THE LAST WALL", "ice": false, "exit": "none", "entry": Vector2(566, 290),
	 "floor": [0.0, 640.0],
	 "ledges": [[90, 280, 64], [210, 240, 64], [330, 200, 64], [450, 240, 64], [330, 150, 64]],
	 "pillars": [2], "drop": Rect2(), "enemies": [[330, 320, 120, 520, "boss"], [210, 240, 150, 270, "hopper"]]},
]

## where the map draws each panel: the same page, two columns, read right to left
const MAP_RECTS := [
	Rect2(430, 12, 300, 120), Rect2(110, 12, 300, 120),
	Rect2(110, 144, 300, 120), Rect2(430, 144, 300, 120),
	Rect2(430, 276, 300, 120), Rect2(110, 276, 300, 120),
]

var cur_panel := 0
var player: CharacterBody2D
var camera: Camera2D
var font: Font
var hud: Label
var visited: Array = []
var _music: AudioStreamPlayer
var _sfx: AudioStreamPlayer
var _snd_panel: AudioStream
var _snd_pop: AudioStream
var rotate_hint: Label
var _t := 0.0
var enemies: Array = []
var ice_zone := Rect2()
var has_bow := false
var chest_opened := false
var bow_item: Node2D
var chest_item: Node2D
var fps_label: Label
var fade: ColorRect
var _fps_t := 0.0
var _hint: Label
var _hint_t := 0.0
var _map: Control
var fx: Node2D
var _dust_t := 0.0
var _end_layer: CanvasLayer
var _bodies: Array = []
var barriers: Array = []
var _pool: Array = []
var _ledges_draw: Array = []
var _floor_draw := []
var _busy := false
var _vignette: TextureRect
var _shake := 0.0
var _hitstop := 0.0
var _jit_t := 0.0
var _jit_off := Vector2.ZERO
var _jit_on := false
var _fx_on := true
var _volume := 80
var aiming := false
var aim_angle := 0.0
var chain := 0
var chain_t := 0.0
var _chain_until_ms := 0
var _hitstop_until_ms := 0
var _chainslow_until_ms := 0
var score := 0
var _combo_text := ""
var _combo_t := 0.0
var _combo_label: Label


func _ready() -> void:
	font = load("res://assets/fonts/PixelOperator8-Bold.ttf")
	var cfg := preload("res://scripts/settings.gd").read_cfg()
	_fx_on = bool(cfg["shake"])
	_volume = int(cfg["volume"])
	_snd_panel = load("res://assets/sounds/coin.wav")
	_snd_pop = load("res://assets/sounds/explosion.wav")
	_sfx = AudioStreamPlayer.new()
	add_child(_sfx)
	visited.resize(PANELS.size())
	visited.fill(false)

	var wind := Node2D.new()
	wind.set_script(load("res://scripts/wind.gd"))
	wind.z_index = -1
	add_child(wind)

	fx = Node2D.new()
	fx.set_script(load("res://scripts/fx.gd"))
	fx.z_index = 5
	add_child(fx)

	_build_paper()
	_build_pool()
	_build_player()
	_build_camera()
	_build_hud()
	_build_touch()
	_build_audio()
	_build_vignette()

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

	var sv := _load_save()
	if sv.has("panel"):
		visited = sv.get("visited", visited)
		has_bow = bool(sv.get("bow", false))
		_load_panel(clampi(int(sv["panel"]), 0, PANELS.size() - 1))
	else:
		_load_panel(0)


# ------------------------------------------------------------------ the panel

func _load_panel(i: int) -> void:
	for b in _bodies:
		if is_instance_valid(b):
			b.queue_free()
	_bodies.clear()
	enemies.clear()
	bow_item = null
	chest_item = null

	cur_panel = i
	var p: Dictionary = PANELS[i]
	var fl: Array = p["floor"]
	var fx0: float = fl[0]
	var fx1: float = fl[1]
	_floor_draw = [[fx0, fx1]]

	# the solid bodies are reused, never rebuilt: no physics churn per panel
	for q in _pool:
		q["cs"].disabled = true
	var slot := 0
	if fx1 > fx0:
		_place(slot, Vector2((fx0 + fx1) * 0.5, FLOOR_Y + 14.0), Vector2(fx1 - fx0, 28.0), false)
		slot += 1

	_ledges_draw.clear()
	for k in p["ledges"].size():
		var l: Array = p["ledges"][k]
		var tall: bool = p["pillars"].has(k)
		var w: float = l[2]
		if tall:
			var h: float = FLOOR_Y - 70.0 - float(l[1])
			_place(slot, Vector2(l[0], float(l[1]) + h * 0.5), Vector2(w, h), false)
		else:
			_place(slot, Vector2(l[0], float(l[1])), Vector2(w, 12.0), true)
		slot += 1
		_ledges_draw.append({"x": l[0], "y": l[1], "w": w, "tall": tall})

	ice_zone = Rect2(0, FLOOR_Y - 70.0, PANEL_W, 90.0) if bool(p["ice"]) else Rect2()

	for e in p["enemies"]:
		var en := Area2D.new()
		en.set_script(load("res://scripts/enemy.gd"))
		en.setup(e[0], e[1] - 2.0, e[2], e[3], String(e[4]) if e.size() > 4 else "patrol")
		add_child(en)
		enemies.append(en)
		_bodies.append(en)

	# the finale: an ink wall across the floor, broken only by an arrow
	barriers.clear()
	if i == 5 or i == 9 or i == 11:
		var bar := StaticBody2D.new()
		bar.set_script(load("res://scripts/barrier.gd"))
		bar.setup(Vector2(330, FLOOR_Y), Vector2(26, 86))
		add_child(bar)
		barriers.append(bar)
		_bodies.append(bar)

	if i == 1:
		var cl: Array = p["ledges"][2]
		chest_item = _make_pickup("chest", Vector2(cl[0], cl[1] - 22.0))

	var entry: Vector2 = p["entry"]
	player.global_position = Vector2(entry.x, entry.y)
	player.velocity = Vector2.ZERO
	player.state = "normal"
	player.facing = -1 if String(p["exit"]) == "left" else 1
	camera.position = Vector2(PANEL_W * 0.5, PANEL_H * 0.5)
	camera.reset_smoothing()

	if not visited[i]:
		visited[i] = true
		_sfx.stream = _snd_panel
		_sfx.play()
	_update_hud()
	_save()
	queue_redraw()


func _build_pool() -> void:
	for i in 12:
		var body := StaticBody2D.new()
		var cs := CollisionShape2D.new()
		var rect := RectangleShape2D.new()
		cs.shape = rect
		body.add_child(cs)
		add_child(body)
		cs.disabled = true
		_pool.append({"body": body, "cs": cs, "rect": rect})


func _place(i: int, pos: Vector2, size: Vector2, one_way: bool) -> void:
	var q: Dictionary = _pool[i]
	q["body"].position = pos
	q["rect"].size = size
	q["cs"].one_way_collision = one_way
	q["cs"].one_way_collision_margin = 6.0
	q["cs"].disabled = false


func _solid(pos: Vector2, size: Vector2, one_way: bool) -> StaticBody2D:
	var body := StaticBody2D.new()
	body.position = pos
	var cs := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = size
	cs.shape = rect
	if one_way:
		cs.one_way_collision = true
		cs.one_way_collision_margin = 6.0
	body.add_child(cs)
	add_child(body)
	return body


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
	_bodies.append(a)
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
			chest_item = null
		has_bow = true
		_update_hud()
		_hint.text = "X / SHOOT  -  THE BOW IS YOURS"
		_hint_t = 5.0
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
			bow_item = null
		_update_hud()


func _save() -> void:
	var f := FileAccess.open("user://ekalavya.save", FileAccess.WRITE)
	if f:
		f.store_var({"panel": cur_panel, "visited": visited, "bow": has_bow})


func _load_save() -> Dictionary:
	if not FileAccess.file_exists("user://ekalavya.save"):
		return {}
	var f := FileAccess.open("user://ekalavya.save", FileAccess.READ)
	if f == null:
		return {}
	var v = f.get_var()
	return v if v is Dictionary else {}


func _restart() -> void:
	DirAccess.remove_absolute("user://ekalavya.save")
	visited.fill(false)
	has_bow = false
	chest_opened = false
	_goto_panel(0)


func map_rects() -> Array:
	var base := (cur_panel / 6) * 6
	var out: Array = []
	for k in 6:
		out.append(MAP_RECTS[k])
	return out


func _update_hud() -> void:
	var pg := cur_panel / 6 + 1
	var pn := cur_panel % 6 + 1
	hud.text = "PAGE %d   -   PANEL %d / 6   -   %s   -   %s   -   %d" % [pg, pn, PANELS[cur_panel]["name"], "BOW" if has_bow else "NO BOW", score]


func _goto_panel(i: int) -> void:
	if _busy or i < 0 or i >= PANELS.size():
		return
	_busy = true
	var tw := create_tween()
	tw.tween_property(fade, "color:a", 1.0, 0.16)
	await tw.finished
	_load_panel(i)
	var tw2 := create_tween()
	tw2.tween_property(fade, "color:a", 0.0, 0.22)
	await tw2.finished
	_busy = false


func _build_player() -> void:
	player = CharacterBody2D.new()
	player.set_script(load("res://scripts/player.gd"))
	player.hurt.connect(_knock_back)
	player.dashed.connect(_on_dash)
	player.landed.connect(_on_landed)
	add_child(player)


func _build_camera() -> void:
	camera = Camera2D.new()
	camera.position = Vector2(PANEL_W * 0.5, PANEL_H * 0.5)
	camera.limit_left = 0
	camera.limit_right = int(PANEL_W)
	camera.limit_top = 0
	camera.limit_bottom = int(PANEL_H)
	add_child(camera)
	camera.make_current()


func _build_paper() -> void:
	# the delivered paper grain tile, drawn once under the whole page
	if not ResourceLoader.exists("res://assets/textures/paper_grain.png"):
		return
	var t: Texture2D = load("res://assets/textures/paper_grain.png")
	if t == null:
		return
	var spr := TextureRect.new()
	spr.texture = t
	spr.stretch_mode = TextureRect.STRETCH_TILE
	spr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	spr.size = Vector2(PANEL_W, PANEL_H)
	spr.modulate = Color(1, 1, 1, 0.55)
	spr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	spr.z_index = -3
	add_child(spr)


func _build_vignette() -> void:
	# a soft dark edge, drawn once as a texture: it gives the page a lit centre
	var img := Image.create(64, 36, false, Image.FORMAT_RGBA8)
	for y in 36:
		for x in 64:
			var dx := (float(x) / 63.0 - 0.5) * 2.0
			var dy := (float(y) / 35.0 - 0.5) * 2.0
			var d := clampf(sqrt(dx * dx + dy * dy) - 0.55, 0.0, 1.0)
			img.set_pixel(x, y, Color(0.03, 0.03, 0.04, d * d * 0.55))
	var tex := ImageTexture.create_from_image(img)
	var layer := CanvasLayer.new()
	layer.layer = 3
	add_child(layer)
	_vignette = TextureRect.new()
	_vignette.texture = tex
	_vignette.set_anchors_preset(Control.PRESET_FULL_RECT)
	_vignette.stretch_mode = TextureRect.STRETCH_SCALE
	_vignette.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(_vignette)


func _build_hud() -> void:
	var layer := CanvasLayer.new()
	layer.layer = 4
	add_child(layer)
	hud = Label.new()
	hud.position = Vector2(10, 8)
	hud.add_theme_font_override("font", font)
	hud.add_theme_font_size_override("font_size", 10)
	hud.add_theme_color_override("font_color", Color(0.06, 0.06, 0.07, 1))
	hud.text = "PANEL 1 / 6"

	fps_label = Label.new()
	fps_label.position = Vector2(10, 22)
	fps_label.add_theme_font_override("font", font)
	fps_label.add_theme_font_size_override("font_size", 8)
	fps_label.add_theme_color_override("font_color", Color(0.55, 0.55, 0.58, 1))
	layer.add_child(fps_label)
	layer.add_child(hud)

	_combo_label = Label.new()
	_combo_label.position = Vector2(0, 60)
	_combo_label.size = Vector2(640, 30)
	_combo_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_combo_label.add_theme_font_override("font", font)
	_combo_label.add_theme_font_size_override("font_size", 26)
	_combo_label.add_theme_color_override("font_color", RED)
	_combo_label.text = ""
	layer.add_child(_combo_label)

	_hint = Label.new()
	_hint.position = Vector2(10, 342)
	_hint.add_theme_font_override("font", font)
	_hint.add_theme_font_size_override("font_size", 8)
	_hint.add_theme_color_override("font_color", Color(0.3, 0.3, 0.33, 1))
	_hint.text = "ARROWS / A-D  MOVE   -   SPACE  JUMP   -   SHIFT  DASH   -   DOWN  SLIDE   -   M  MAP"
	_hint_t = 10.0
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
	if OS.has_feature("web"):
		var rot := _touch_button("ROTATE", Vector2(PANEL_W - 118.0, 44.0), layer)
		rot.size = Vector2(108, 34)
		rot.pressed.connect(func(): preload("res://scripts/web_rotate.gd").toggle())

	shoot_btn.button_down.connect(func():
		if has_bow:
			_start_aim())
	shoot_btn.button_up.connect(_fire_aim)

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
	b.size = Vector2(58, 54)
	b.custom_minimum_size = Vector2(58, 54)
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
	_music.volume_db = -22.0 + float(_volume) * 0.14
	add_child(_music)
	_music.play()


func _toggle_map() -> void:
	if _map == null:
		return
	if _map.visible:
		_map.visible = false
		get_tree().paused = false
	else:
		_map.open(visited, cur_panel)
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
	back.color = Color(0.06, 0.06, 0.08, 0.9)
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
		rotate_hint.visible = win.y > win.x and _t < 8.0 and not OS.has_feature("web")

	if player == null or _busy:
		return

	# screen shake decays fast
	if not _fx_on:
		_shake = 0.0
		camera.offset = Vector2.ZERO
	if _shake > 0.0:
		_shake = maxf(0.0, _shake - delta * 6.0)
		camera.offset = Vector2(randf_range(-1, 1), randf_range(-1, 1)) * _shake
	else:
		camera.offset = Vector2.ZERO

	# the ink edge breathes: 0.4-1.2 px of hand jitter at 7 fps
	_jit_t += delta
	if _jit_t >= 0.14:
		_jit_t = 0.0
		_jit_off = Vector2(randf_range(-1.1, 1.1), randf_range(-1.1, 1.1))
		_jit_on = true
		queue_redraw()

	# hit stop: the frame freezes for a few ticks when an arrow lands
	if _hitstop > 0.0:
		_hitstop -= delta
		if _hitstop <= 0.0:
			Engine.time_scale = 1.0

	player.on_ice = ice_zone.has_point(player.global_position + Vector2(0, -4))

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

	_refresh_time_scale()
	if _chain_until_ms > 0 and Time.get_ticks_msec() > _chain_until_ms:
		_chain_until_ms = 0
		chain_t = 0.0
		chain = 0
	if aiming:
		# hold up or down while aiming to tilt the shot
		aim_angle = 0.0
		if Input.is_action_pressed("ui_up") or Input.is_key_pressed(KEY_W):
			aim_angle = -0.62
		elif Input.is_action_pressed("ui_down") or Input.is_key_pressed(KEY_S):
			aim_angle = 0.62
		if fx:
			fx.aim_from = player.global_position + Vector2(0, -30)
			fx.aim_dir = float(player.facing)
			fx.aim_angle = aim_angle

	if _combo_t > 0.0:
		_combo_t -= delta
		if _combo_t <= 0.0:
			_combo_text = ""
	if _combo_label:
		_combo_label.text = _combo_text
		_combo_label.visible = _combo_t > 0.0

	# a page is cleared when its last panel has no enemy left: turn the page
	if cur_panel % 6 == 5:
		var left := 0
		for e in enemies:
			if is_instance_valid(e) and e.alive:
				left += 1
		if left == 0:
			if cur_panel == PANELS.size() - 1:
				if _end_layer == null:
					_show_end()
			else:
				_goto_panel(cur_panel + 1)
			return

	var p: Dictionary = PANELS[cur_panel]
	var exit_kind: String = p["exit"]
	var pos := player.global_position

	# left or right: walk off the edge of the panel and the page turns
	if pos.x < -26.0:
		if exit_kind == "left":
			_goto_panel(cur_panel + 1)
		else:
			_respawn()
		return
	if pos.x > PANEL_W + 26.0:
		if exit_kind == "right":
			_goto_panel(cur_panel + 1)
		else:
			_respawn()
		return

	# down: fall through the hole in the floor into the next panel
	if pos.y > PANEL_H + 30.0:
		var drop: Rect2 = p["drop"]
		if exit_kind == "down" and drop.size.x > 0.0 and pos.x >= drop.position.x and pos.x <= drop.position.x + drop.size.x:
			_goto_panel(cur_panel + 1)
		else:
			_respawn()
		return


func _on_landed() -> void:
	if fx:
		fx.dust(player.global_position, 0)
	_shake = maxf(_shake, 1.2)


func _on_dash() -> void:
	if fx:
		fx.dust(player.global_position, -player.facing)


func _start_aim() -> void:
	if not has_bow or aiming or _busy:
		return
	aiming = true
	Engine.time_scale = 0.25          # the world slows while you aim
	if fx:
		fx.aim_on = true


func _fire_aim() -> void:
	if not aiming:
		return
	aiming = false
	Engine.time_scale = 1.0
	if fx:
		fx.aim_on = false
	var from := player.global_position + Vector2(0, -30)
	var dirv := Vector2(float(player.facing) * cos(aim_angle), sin(aim_angle)).normalized()
	var a := Node2D.new()
	a.set_script(load("res://scripts/arrow.gd"))
	a.set("page", self)
	a.set("vel", dirv * 620.0)
	a.position = from
	add_child(a)
	_sfx.stream = load("res://assets/sounds/power_up.wav")
	_sfx.volume_db = -8.0
	_sfx.pitch_scale = 1.5
	_sfx.play()


func _hit_barrier(b: Node) -> void:
	if fx:
		fx.burst(b.global_position + Vector2(0, -44), INK)
	b.die()
	_shake = 2.0
	_hit_stop(0.04)


var _chain_gen := 0
var _ts_gen := 0
var _chain_visited: Dictionary = {}


## One time-scale controller: hit stop and chain slow motion share it, and an
## older timer can never restore the scale over a newer effect.
func _refresh_time_scale() -> void:
	# wall-clock deadlines: hit stop always wins over chain slow motion,
	# and the scale can never be left below 1.0 when a timer has passed
	if get_tree().paused:
		Engine.time_scale = 1.0      # the map overlay must never freeze the clock
		return
	var now := Time.get_ticks_msec()
	if now < _hitstop_until_ms:
		Engine.time_scale = 0.05
	elif now < _chainslow_until_ms:
		Engine.time_scale = 0.35
	else:
		Engine.time_scale = 1.0


func _hit_stop(t: float = 0.05) -> void:
	_hitstop_until_ms = maxi(_hitstop_until_ms, Time.get_ticks_msec() + int(t * 1000.0))
	_refresh_time_scale()


func _chain_slow(duration: float) -> void:
	_chainslow_until_ms = maxi(_chainslow_until_ms, Time.get_ticks_msec() + int(duration * 1000.0))
	_refresh_time_scale()


func _hit_enemy(e: Node) -> void:
	if not is_instance_valid(e):
		return
	# a new chain starts when the old window has expired
	if _chain_until_ms == 0 or Time.get_ticks_msec() > _chain_until_ms:
		_chain_visited.clear()
	var eid := e.get_instance_id()
	if _chain_visited.has(eid):
		return                      # never hit the same blot twice in one chain
	_chain_visited[eid] = true

	if fx:
		fx.burst(e.global_position + Vector2(0, -14), RED)
		fx.burst(e.global_position + Vector2(0, -14), INK)
	e.die()

	_sfx.stream = _snd_pop
	_sfx.volume_db = -6.0
	_sfx.pitch_scale = 1.2 + 0.12 * float(chain)
	_sfx.play()
	_hit_stop()
	_shake = 3.0 + float(chain) * 1.5

	chain += 1
	chain_t = 0.8
	_chain_until_ms = Time.get_ticks_msec() + 800
	score += 100 * chain
	if chain >= 3:
		_combo_text = "INK CHAIN x%d!" % chain
		_combo_t = 1.6
		_chain_slow(1.1)
	else:
		_combo_text = "INK CHAIN x%d" % chain
		_combo_t = 0.9




func _knock_back() -> void:
	if player == null:
		return
	player.velocity = Vector2(-120.0 * float(player.facing), -190.0)
	_shake = 2.5
	if fx:
		fx.burst(player.global_position + Vector2(0, -20), RED)


func _respawn() -> void:
	if fade == null or _busy:
		return
	_busy = true
	fade.color.a = 1.0
	var entry: Vector2 = PANELS[cur_panel]["entry"]
	player.global_position = Vector2(entry.x, entry.y)
	player.velocity = Vector2.ZERO
	player.state = "normal"
	var tw := create_tween()
	tw.tween_property(fade, "color:a", 0.0, 0.3)
	await tw.finished
	_busy = false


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
			if event.pressed:
				_start_aim()
			else:
				_fire_aim()
			return
		if event.keycode == KEY_SHIFT or event.keycode == KEY_C:
			player.start_dash()
			return
		if event.keycode == KEY_R:
			_restart()
			return
		if event.keycode == KEY_T:
			_fx_on = not _fx_on
			_hint.text = "SHAKE AND JITTER: " + ("ON" if _fx_on else "OFF")
			_hint_t = 3.0
			return


# ------------------------------------------------------------------ drawing

func _draw_exit(p: Dictionary) -> void:
	var kind: String = p["exit"]
	if kind == "none":
		return
	var y := FLOOR_Y - 26.0
	if kind == "left":
		_arrow(Vector2(16, y), -1.0)
	elif kind == "right":
		_arrow(Vector2(PANEL_W - 16, y), 1.0)
	elif kind == "down":
		var drop: Rect2 = p["drop"]
		var cx := drop.position.x + drop.size.x * 0.5
		for i in 3:
			var yy := FLOOR_Y - 14.0 + float(i) * 9.0
			var a := 0.55 - float(i) * 0.16
			draw_colored_polygon(PackedVector2Array([
				Vector2(cx - 9, yy), Vector2(cx + 9, yy), Vector2(cx, yy + 9)]),
				Color(0.78, 0.16, 0.12, a))


func _arrow(at: Vector2, dir: float) -> void:
	var pulse := 2.0 + sin(_t * 4.0) * 2.0
	var x := at.x + dir * pulse
	var col := Color(0.78, 0.16, 0.12, 0.85)
	draw_colored_polygon(PackedVector2Array([
		Vector2(x + dir * 10.0, at.y), Vector2(x - dir * 6.0, at.y - 11.0), Vector2(x - dir * 6.0, at.y + 11.0)]), col)


func _draw() -> void:
	var p: Dictionary = PANELS[cur_panel]
	# the sheet
	draw_rect(Rect2(-80, -80, PANEL_W + 160, PANEL_H + 160), PAPER_BG, true)
	draw_rect(Rect2(0, 0, PANEL_W, PANEL_H), PAPER, true)

	# three flat washes of distance behind everything: sky, far ridge, mist
	draw_rect(Rect2(0, 0, PANEL_W, 120.0), Color(0.86, 0.74, 0.50, 0.22), true)
	draw_rect(Rect2(0, 120.0, PANEL_W, 70.0), Color(0.62, 0.33, 0.20, 0.12), true)
	draw_rect(Rect2(0, FLOOR_Y - 46.0, PANEL_W, 46.0), Color(0.98, 0.976, 0.96, 0.55), true)

	# far hills and trees, faint
	Ink.hill(self, 200.0, FLOOR_Y, 380.0, 150.0, Color(0.05, 0.05, 0.06, 0.07))
	Ink.hill(self, 480.0, FLOOR_Y, 400.0, 190.0, Color(0.05, 0.05, 0.06, 0.05))
	var tx := 120.0
	var k := 0
	while tx < PANEL_W - 70.0:
		if k % 2 == 0:
			Ink.tree(self, tx, FLOOR_Y, 62.0 + fmod(tx * 0.37, 26.0), 0.11)
		tx += 170.0
		k += 1

	# light: a few slanted rays from the top-left, very faint
	for i in 3:
		var x0 := 60.0 + float(i) * 150.0
		draw_colored_polygon(PackedVector2Array([
			Vector2(x0, 0), Vector2(x0 + 90.0, 0),
			Vector2(x0 + 230.0, FLOOR_Y), Vector2(x0 + 140.0, FLOOR_Y)]),
			Color(1.0, 0.98, 0.90, 0.16))

	# halftone band under the top edge: one tiled texture, not thousands of dots
	draw_texture_rect(Ink.halftone(), Rect2(0, 0, PANEL_W, 70.0), true)

	# floor slab
	for f in _floor_draw:
		var x0: float = f[0]
		var x1: float = f[1]
		draw_rect(Rect2(x0, FLOOR_Y, x1 - x0, 40.0), INK, true)
		draw_rect(Rect2(x0, FLOOR_Y, x1 - x0, 4.0), PAPER, true)
		var px := x0 + 8.0
		while px < x1 - 10.0:
			var h := 4.0 + fmod(px * 7.31, 9.0)
			draw_line(Vector2(px, FLOOR_Y + 40.0), Vector2(px + 9.0, FLOOR_Y + 40.0 + h),
				Color(0.05, 0.05, 0.06, 0.22), 1.4)
			px += 22.0

	# ledges with a soft shadow underneath
	for l in _ledges_draw:
		var x: float = l["x"]
		var y: float = l["y"]
		var w: float = l["w"]
		if bool(l["tall"]):
			draw_rect(Rect2(x - w * 0.5, y, w, FLOOR_Y - 70.0 - y), INK, true)
			draw_rect(Rect2(x - w * 0.5, y, w, 5.0), PAPER, true)
			draw_line(Vector2(x - w * 0.5 + 7, y + 12), Vector2(x - w * 0.5 + 7, FLOOR_Y - 78.0),
				Color(0.98, 0.976, 0.96, 0.14), 1.4)
		else:
			# shadow
			draw_colored_polygon(Ink.ellipse(Vector2(x, y + 22.0), w * 0.46, 7.0), Color(0.05, 0.05, 0.06, 0.10))
			draw_rect(Rect2(x - w * 0.5, y, w, 12.0), INK, true)
			draw_rect(Rect2(x - w * 0.5 + 2, y, w - 4.0, 3.0), PAPER, true)
			for q in 4:
				var px2 := x - w * 0.5 + 6.0 + float(q) * (w - 12.0) / 3.0
				var dh := 4.0 + fmod(px2 * 3.7, 7.0)
				draw_line(Vector2(px2, y + 12.0), Vector2(px2 + 1.0, y + 12.0 + dh), INK, 1.6, true)

	# ice sheen on the snow panels
	if bool(p["ice"]):
		for i in 5:
			var sx := 60.0 + float(i) * 120.0
			draw_line(Vector2(sx, FLOOR_Y - 2.0), Vector2(sx + 46.0, FLOOR_Y - 2.0), Color(0.55, 0.72, 0.92, 0.55), 2.0)

	# a few ink splatters, seeded by the panel so they stay put
	var rng := RandomNumberGenerator.new()
	rng.seed = 1000 + cur_panel * 7
	for i in 14:
		var sp := Vector2(rng.randf_range(20.0, PANEL_W - 20.0), rng.randf_range(20.0, FLOOR_Y - 30.0))
		var sr := rng.randf_range(0.8, 2.6)
		draw_circle(sp, sr, Color(0.05, 0.05, 0.06, 0.10))
		for q in 3:
			var a := rng.randf_range(0.0, TAU)
			var d := rng.randf_range(4.0, 14.0)
			draw_circle(sp + Vector2(cos(a), sin(a)) * d, sr * 0.5, Color(0.05, 0.05, 0.06, 0.07))

	# reeds along the floor line
	var rx := 14.0
	while rx < PANEL_W - 14.0:
		if fmod(rx * 1.7, 5.0) < 1.6:
			var rh := 7.0 + fmod(rx * 3.1, 9.0)
			draw_colored_polygon(PackedVector2Array([
				Vector2(rx, FLOOR_Y), Vector2(rx + 2.2, FLOOR_Y), Vector2(rx + 5.0, FLOOR_Y - rh)]),
				Color(0.05, 0.05, 0.06, 0.55))
		rx += 9.0

	# the way out of this panel, drawn so it is never a guess
	_draw_exit(p)

	# the panel frame, right at the screen edge, with a breath of hand jitter
	var j := (_jit_off if (_jit_on and _fx_on) else Vector2.ZERO)
	draw_rect(Rect2(j.x, j.y, PANEL_W, PANEL_H), INK, false, 6.0)
