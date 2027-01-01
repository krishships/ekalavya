extends Control
## The settings card: volume, screen shake, fullscreen. Saved to user://settings.cfg
## and read by the page and the menu.

const INK := Color(0.05, 0.05, 0.06, 1)
const RED := Color(0.78, 0.16, 0.12, 1)
const PAPER := Color(0.98, 0.976, 0.96, 1)
const CFG := "user://settings.cfg"

var font: Font
var volume := 80
var shake := true
var fullscreen := false
var on_close: Callable


func _ready() -> void:
	size = Vector2(640, 360)
	process_mode = Node.PROCESS_MODE_ALWAYS
	font = load("res://assets/fonts/PixelOperator8-Bold.ttf")
	load_cfg()
	_build()


static func read_cfg() -> Dictionary:
	var c := ConfigFile.new()
	if c.load(CFG) != OK:
		return {"volume": 80, "shake": true, "fullscreen": false}
	return {
		"volume": int(c.get_value("video", "volume", 80)),
		"shake": bool(c.get_value("video", "shake", true)),
		"fullscreen": bool(c.get_value("video", "fullscreen", false)),
	}


func load_cfg() -> void:
	var d := read_cfg()
	volume = int(d["volume"])
	shake = bool(d["shake"])
	fullscreen = bool(d["fullscreen"])


func save_cfg() -> void:
	var c := ConfigFile.new()
	c.set_value("video", "volume", volume)
	c.set_value("video", "shake", shake)
	c.set_value("video", "fullscreen", fullscreen)
	c.save(CFG)


func _build() -> void:
	var bg := ColorRect.new()
	bg.color = Color(0.949, 0.937, 0.91, 0.96)
	bg.size = Vector2(640, 360)
	add_child(bg)

	var card := Panel.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = PAPER
	sb.border_color = INK
	sb.set_border_width_all(3)
	card.add_theme_stylebox_override("panel", sb)
	card.position = Vector2(150, 46)
	card.size = Vector2(340, 268)
	add_child(card)

	var title := Label.new()
	title.text = "SETTINGS"
	title.position = Vector2(0, 16)
	title.size = Vector2(340, 24)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_override("font", font)
	title.add_theme_font_size_override("font_size", 20)
	title.add_theme_color_override("font_color", INK)
	card.add_child(title)

	var vol_l := Label.new()
	vol_l.text = "VOLUME  %d%%" % volume
	vol_l.position = Vector2(24, 62)
	vol_l.add_theme_font_override("font", font)
	vol_l.add_theme_font_size_override("font_size", 10)
	vol_l.add_theme_color_override("font_color", INK)
	card.add_child(vol_l)

	var slider := HSlider.new()
	slider.min_value = 0
	slider.max_value = 100
	slider.step = 5
	slider.value = volume
	slider.position = Vector2(24, 80)
	slider.size = Vector2(292, 16)
	slider.value_changed.connect(func(v: float):
		volume = int(v)
		vol_l.text = "VOLUME  %d%%" % volume
		save_cfg())
	card.add_child(slider)

	var shake_btn := _row_button("SCREEN SHAKE: %s" % ("ON" if shake else "OFF"), 112)
	shake_btn.pressed.connect(func():
		shake = not shake
		shake_btn.text = "SCREEN SHAKE: %s" % ("ON" if shake else "OFF")
		save_cfg())
	card.add_child(shake_btn)

	var full_btn := _row_button("FULLSCREEN: %s" % ("ON" if fullscreen else "OFF"), 160)
	full_btn.pressed.connect(func():
		fullscreen = not fullscreen
		full_btn.text = "FULLSCREEN: %s" % ("ON" if fullscreen else "OFF")
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if fullscreen else DisplayServer.WINDOW_MODE_WINDOWED)
		save_cfg())
	card.add_child(full_btn)

	var back := _row_button("BACK", 210)
	back.pressed.connect(func():
		save_cfg()
		if on_close.is_valid():
			on_close.call()
		queue_free())
	card.add_child(back)


func _row_button(text: String, y: float) -> Button:
	var b := Button.new()
	b.text = text
	b.position = Vector2(24, y)
	b.size = Vector2(292, 36)
	b.add_theme_font_override("font", font)
	b.add_theme_font_size_override("font_size", 11)
	b.focus_mode = Control.FOCUS_ALL
	var normal := StyleBoxFlat.new()
	normal.bg_color = Color(1, 1, 1, 1)
	normal.border_color = INK
	normal.set_border_width_all(2)
	var hover := StyleBoxFlat.new()
	hover.bg_color = INK
	hover.border_color = INK
	hover.set_border_width_all(2)
	b.add_theme_stylebox_override("normal", normal)
	b.add_theme_stylebox_override("hover", hover)
	b.add_theme_stylebox_override("pressed", hover)
	b.add_theme_stylebox_override("focus", hover)
	b.add_theme_color_override("font_color", INK)
	b.add_theme_color_override("font_hover_color", PAPER)
	b.add_theme_color_override("font_focus_color", PAPER)
	b.add_theme_color_override("font_pressed_color", PAPER)
	return b
