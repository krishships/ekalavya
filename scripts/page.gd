extends Node2D
## The page as a place: walk right, enter panels, no tapping to move.

const WORLD_W := 2600.0
const GROUND_Y := 300.0
const PANEL_TEXT := [
	"HASTINAPURA. THE GATE IS TALLER THAN THE SKY.",
	"\"WE DO NOT TEACH NISHADAS.\"",
	"ELEVEN DAYS OF WALKING, TO ASK ONE QUESTION.",
	"THE FOREST EDGE. THREE MEN, AND NO LIGHT.",
]

var player: CharacterBody2D
var camera: Camera2D
var font: Font
var panels: Array = []
var hud: Label
var overlay: Control
var overlay_label: Label
var opened_count := 0
var _music: AudioStreamPlayer
var _sfx: AudioStreamPlayer
var _tap: AudioStream
var _coin: AudioStream
var _frozen := false
var rotate_hint: Label
var rotate_bg: ColorRect


func _ready() -> void:
	font = load("res://assets/fonts/PixelOperator8-Bold.ttf")
	_tap = load("res://assets/sounds/tap.wav")
	_coin = load("res://assets/sounds/coin.wav")

	_build_world()
	_build_player()
	_build_camera()
	_build_hud()
	_build_touch()
	_build_overlay()
	_build_audio()



func _build_world() -> void:
	# ground
	var ground := StaticBody2D.new()
	ground.position = Vector2(WORLD_W * 0.5, GROUND_Y + 20)
	var gshape := CollisionShape2D.new()
	var grect := RectangleShape2D.new()
	grect.size = Vector2(WORLD_W, 40)
	gshape.shape = grect
	ground.add_child(gshape)
	add_child(ground)

	# a couple of low platforms to break the walk
	for p in [Vector2(760, 244), Vector2(1340, 232), Vector2(1900, 250)]:
		var plat := StaticBody2D.new()
		plat.position = p
		var pshape := CollisionShape2D.new()
		var prect := RectangleShape2D.new()
		prect.size = Vector2(96, 12)
		pshape.shape = prect
		plat.add_child(pshape)
		var art := Sprite2D.new()
		art.texture = load("res://assets/sprites/platforms.png")
		art.region_enabled = true
		art.region_rect = Rect2(0, 0, 32, 8)
		art.scale = Vector2(3, 1.5)
		plat.add_child(art)
		add_child(plat)

	# panels standing in the world
	var xs := [420.0, 1000.0, 1580.0, 2140.0]
	for i in xs.size():
		var panel := Area2D.new()
		panel.set_script(load("res://scripts/panel.gd"))
		panel.setup(i, PANEL_TEXT[i], Vector2(xs[i], GROUND_Y), font)
		add_child(panel)
		panels.append(panel)

	# slimes as scenery
	for sx in [640.0, 1500.0]:
		var s := Sprite2D.new()
		s.texture = load("res://assets/sprites/slime_green.png")
		s.region_enabled = true
		s.region_rect = Rect2(0, 0, 24, 24)
		s.position = Vector2(sx, GROUND_Y - 12)
		add_child(s)


func _build_player() -> void:
	player = CharacterBody2D.new()
	player.set_script(load("res://scripts/player.gd"))
	player.position = Vector2(90, GROUND_Y - 24)
	add_child(player)


func _build_camera() -> void:
	# Godot's own Camera2D. The Phantom Camera addon is installed in addons/ but
	# its runtime activation kept erroring in a code-built scene, so it is not
	# driving the camera yet.
	camera = Camera2D.new()
	camera.limit_left = 0
	camera.limit_right = int(WORLD_W)
	camera.limit_top = 0
	camera.limit_bottom = 360
	camera.position_smoothing_enabled = true
	camera.position_smoothing_speed = 6.0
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
	hud.text = "OBJECTIVE: READ THE FOUR PANELS   0 / 4"
	layer.add_child(hud)

	rotate_bg = ColorRect.new()
	rotate_bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	rotate_bg.color = Color(0.949, 0.937, 0.91, 1)
	rotate_bg.visible = false
	layer.add_child(rotate_bg)

	rotate_hint = Label.new()
	rotate_hint.text = "ROTATE YOUR PHONE"
	rotate_hint.set_anchors_preset(Control.PRESET_FULL_RECT)
	rotate_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	rotate_hint.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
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

	var jump := _touch_button("JUMP", Vector2(556, 300), layer)
	jump.custom_minimum_size = Vector2(70, 44)
	jump.size = Vector2(70, 44)
	jump.pressed.connect(func(): player.request_jump())


func _touch_button(text: String, pos: Vector2, parent: Node) -> Button:
	var b := Button.new()
	b.text = text
	b.position = pos
	b.size = Vector2(46, 44)
	b.custom_minimum_size = Vector2(46, 44)
	b.add_theme_font_override("font", font)
	b.add_theme_font_size_override("font_size", 12)
	b.focus_mode = Control.FOCUS_NONE
	b.modulate = Color(1, 1, 1, 0.55)
	parent.add_child(b)
	return b


func _build_overlay() -> void:
	var layer := CanvasLayer.new()
	layer.layer = 5
	add_child(layer)

	overlay = Control.new()
	overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.visible = false
	layer.add_child(overlay)

	var dim := ColorRect.new()
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.color = Color(0.03, 0.03, 0.04, 0.88)
	overlay.add_child(dim)

	var frame := Panel.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.97, 0.96, 0.94, 1)
	sb.border_color = Color(0.04, 0.04, 0.05, 1)
	sb.set_border_width_all(4)
	frame.add_theme_stylebox_override("panel", sb)
	frame.position = Vector2(80, 70)
	frame.size = Vector2(480, 200)
	overlay.add_child(frame)

	overlay_label = Label.new()
	overlay_label.position = Vector2(18, 18)
	overlay_label.size = Vector2(444, 130)
	overlay_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	overlay_label.add_theme_font_override("font", font)
	overlay_label.add_theme_font_size_override("font_size", 13)
	overlay_label.add_theme_color_override("font_color", Color(0.06, 0.06, 0.07, 1))
	frame.add_child(overlay_label)

	var hint := Label.new()
	hint.text = "PRESS ANY KEY / TAP TO CONTINUE"
	hint.position = Vector2(18, 160)
	hint.add_theme_font_override("font", font)
	hint.add_theme_font_size_override("font_size", 9)
	hint.add_theme_color_override("font_color", Color(0.45, 0.45, 0.48, 1))
	frame.add_child(hint)


func _build_audio() -> void:
	_sfx = AudioStreamPlayer.new()
	add_child(_sfx)
	_music = AudioStreamPlayer.new()
	var stream := load("res://assets/music/time_for_adventure.mp3")
	if stream is AudioStreamMP3:
		stream.loop = true
	_music.stream = stream
	_music.volume_db = -16.0
	add_child(_music)
	_music.play()


func open_panel(index: int, caption: String) -> void:
	if _frozen:
		return
	_frozen = true
	player.touch_left = false
	player.touch_right = false
	opened_count += 1
	hud.text = "OBJECTIVE: READ THE FOUR PANELS   %d / 4" % opened_count
	# Dialogue Manager addon supplies the line; the panel script supplies a fallback
	var text := caption
	var resource := load("res://dialogue/act1.dialogue")
	if resource and resource is DialogueResource:
		var line = await DialogueManager.get_next_dialogue_line(resource, "panel_%d" % (index + 1))
		if line and line.text != "":
			text = line.text
	overlay_label.text = "PANEL %d\n\n%s" % [index + 1, text]
	overlay.visible = true
	_sfx.stream = _tap
	_sfx.play()


func close_panel() -> void:
	if not overlay.visible:
		return
	overlay.visible = false
	_frozen = false
	_sfx.stream = _coin
	_sfx.play()


func _unhandled_input(event: InputEvent) -> void:
	if overlay and overlay.visible:
		if event is InputEventKey and event.pressed and not event.echo:
			close_panel()
			get_viewport().set_input_as_handled()
		elif event is InputEventMouseButton and event.pressed:
			close_panel()
			get_viewport().set_input_as_handled()
		return
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode in [KEY_SPACE, KEY_UP, KEY_W]:
			if player:
				player.request_jump()
			get_viewport().set_input_as_handled()
		elif event.keycode == KEY_ESCAPE:
			get_tree().change_scene_to_file("res://scenes/MainMenu.tscn")


func _process(_delta: float) -> void:
	if player:
		player.set_physics_process(not _frozen)
	if rotate_hint:
		var win := DisplayServer.window_get_size()
		rotate_hint.visible = win.y > win.x
		rotate_bg.visible = rotate_hint.visible


func _draw() -> void:
	# paper
	draw_rect(Rect2(-200, -200, WORLD_W + 400, 900), Color(0.949, 0.937, 0.91, 1), true)
	# halftone sky
	for y in range(6, 300, 18):
		for x in range(6, int(WORLD_W), 18):
			var d := clampf(float(y) / 300.0, 0.0, 1.0)
			var r := 0.5 + d * 1.6
			draw_circle(Vector2(x, y), r, Color(0.1, 0.1, 0.12, 0.18))
	# ground line
	draw_rect(Rect2(0, GROUND_Y, WORLD_W, 200), Color(0.906, 0.894, 0.867, 1), true)
	draw_line(Vector2(0, GROUND_Y), Vector2(WORLD_W, GROUND_Y), Color(0.04, 0.04, 0.05, 1), 2.0)
	for x in range(0, int(WORLD_W), 6):
		draw_line(Vector2(x, GROUND_Y + 2), Vector2(x - 3, GROUND_Y + 8), Color(0.1, 0.1, 0.12, 0.25), 1.0)
