extends Control
## Manga paper menu. Big touch targets, pixel type, halftone behind.

const PAGE := "res://scenes/Intro.tscn"
const BUILD := "build 1.0 - 2027-01-01"

var font: Font
var _sfx: AudioStreamPlayer
var _tap: AudioStream
var rotate: Label
var rotate_bg: ColorRect


func _ready() -> void:
	font = load("res://assets/fonts/PixelOperator8-Bold.ttf")
	_tap = load("res://assets/sounds/tap.wav")
	_sfx = AudioStreamPlayer.new()
	add_child(_sfx)

	var ink := Control.new()
	ink.set_anchors_preset(Control.PRESET_FULL_RECT)
	ink.set_script(load("res://scripts/ink_bg.gd"))
	ink.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(ink)

	var burst := Control.new()
	burst.set_anchors_preset(Control.PRESET_FULL_RECT)
	burst.set_script(load("res://scripts/speed_burst.gd"))
	burst.mouse_filter = Control.MOUSE_FILTER_IGNORE
	burst.z_index = -1
	add_child(burst)

	var title := Label.new()
	title.text = "EKALAVYA"
	title.position = Vector2(0, 54)
	title.size = Vector2(640, 60)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_override("font", font)
	title.add_theme_font_size_override("font_size", 52)
	title.add_theme_color_override("font_color", Color(0.04, 0.04, 0.05, 1))
	add_child(title)

	var sub := Label.new()
	sub.text = "ACT I  -  THE FOREST EDGE"
	sub.position = Vector2(0, 116)
	sub.size = Vector2(640, 20)
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sub.add_theme_font_override("font", font)
	sub.add_theme_font_size_override("font_size", 11)
	sub.add_theme_color_override("font_color", Color(0.4, 0.4, 0.43, 1))
	add_child(sub)

	var play := _big_button("PLAY", Vector2(220, 168))
	play.pressed.connect(_on_play)
	add_child(play)

	var credits := _big_button("CREDITS", Vector2(220, 226))
	credits.pressed.connect(_on_credits)
	add_child(credits)

	if OS.has_feature("web"):
		var rot := _big_button("ROTATE", Vector2(430, 284))
		rot.size = Vector2(180, 48)
		rot.pressed.connect(_on_rotate)
		add_child(rot)

	var settings := _big_button("SETTINGS", Vector2(220, 284))
	settings.pressed.connect(_on_settings)
	add_child(settings)

	var foot := Label.new()
	foot.text = BUILD + "   -   ARROWS / A-D  MOVE   SPACE  JUMP   SHIFT  DASH   DOWN  SLIDE"
	foot.position = Vector2(0, 342)
	foot.size = Vector2(640, 16)
	foot.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	foot.add_theme_font_override("font", font)
	foot.add_theme_font_size_override("font_size", 8)
	foot.add_theme_color_override("font_color", Color(0.5, 0.5, 0.53, 1))
	add_child(foot)

	play.grab_focus()

	_ready_auto_rotate()
	rotate_bg = ColorRect.new()
	rotate_bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	rotate_bg.color = Color(0.949, 0.937, 0.91, 1)
	rotate_bg.visible = false
	rotate_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rotate_bg.z_index = 50
	add_child(rotate_bg)

	rotate = Label.new()
	rotate.text = "ROTATE YOUR PHONE"
	rotate.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rotate.z_index = 51
	rotate.set_anchors_preset(Control.PRESET_FULL_RECT)
	rotate.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	rotate.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	rotate.add_theme_font_override("font", font)
	rotate.add_theme_font_size_override("font_size", 16)
	rotate.add_theme_color_override("font_color", Color(0.06, 0.06, 0.07, 1))
	rotate.visible = false
	add_child(rotate)


func _big_button(text: String, pos: Vector2) -> Button:
	var b := Button.new()
	b.text = text
	b.position = pos
	b.size = Vector2(200, 48)
	b.add_theme_font_override("font", font)
	b.add_theme_font_size_override("font_size", 16)
	var normal := StyleBoxFlat.new()
	normal.bg_color = Color(1, 1, 1, 1)
	normal.border_color = Color(0.04, 0.04, 0.05, 1)
	normal.set_border_width_all(3)
	var hover := StyleBoxFlat.new()
	hover.bg_color = Color(0.04, 0.04, 0.05, 1)
	hover.border_color = Color(0.04, 0.04, 0.05, 1)
	hover.set_border_width_all(3)
	b.add_theme_stylebox_override("normal", normal)
	b.add_theme_stylebox_override("hover", hover)
	b.add_theme_stylebox_override("pressed", hover)
	b.add_theme_stylebox_override("focus", hover)
	b.add_theme_color_override("font_color", Color(0.04, 0.04, 0.05, 1))
	b.add_theme_color_override("font_hover_color", Color(0.95, 0.94, 0.91, 1))
	b.add_theme_color_override("font_focus_color", Color(0.95, 0.94, 0.91, 1))
	b.add_theme_color_override("font_pressed_color", Color(0.95, 0.94, 0.91, 1))
	return b


func _process(_delta: float) -> void:
	if rotate:
		var win := DisplayServer.window_get_size()
		# on the web the canvas turns itself, so the blocking overlay stays off
		var portrait := win.y > win.x and not OS.has_feature("web")
		rotate.visible = portrait
		rotate_bg.visible = portrait


func _on_rotate() -> void:
	_sfx.stream = _tap
	_sfx.play()
	preload("res://scripts/web_rotate.gd").toggle()


func _ready_auto_rotate() -> void:
	if OS.has_feature("web") and DisplayServer.window_get_size().y > DisplayServer.window_get_size().x:
		preload("res://scripts/web_rotate.gd").auto_landscape()


func _on_play() -> void:
	_sfx.stream = _tap
	_sfx.play()
	preload("res://scripts/web_rotate.gd").auto_landscape()
	get_tree().change_scene_to_file(PAGE)


func _on_settings() -> void:
	_sfx.stream = _tap
	_sfx.play()
	var sc := Control.new()
	sc.set_script(load("res://scripts/settings.gd"))
	sc.set("on_close", func(): pass)
	add_child(sc)


func _on_credits() -> void:
	_sfx.stream = _tap
	_sfx.play()
	var dlg := AcceptDialog.new()
	dlg.title = "CREDITS"
	dlg.dialog_text = "Art: all ink drawn in code (scripts/player_art.gd, page.gd, intro.gd)\nSounds and music: Brackeys platformer pack, CC0\n\nEkalavya story: Mahabharata, Adi Parva 1.123 (Drona, the clay teacher, the dog, the thumb)\nLater life: Sabha Parva 2.49, Udyoga Parva 5.47, Harivamsha"
	add_child(dlg)
	dlg.popup_centered()
