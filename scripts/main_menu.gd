extends Control
## Main menu. Manga paper, screentone, speed-line burst behind the title.

const BUILD := "build 0.2 - 2026-12-13"
const MANGA_INTRO := "res://scenes/MangaIntro.tscn"

@onready var title: Label = $Title
@onready var menu: VBoxContainer = $Menu
@onready var toast: Label = $Toast
@onready var build_label: Label = $Build

var _t: float = 0.0
var _toast_timer: float = 0.0


func _ready() -> void:
	# The default font is thin; embolden it so the title reads as a manga logo.
	var fat := FontVariation.new()
	fat.base_font = ThemeDB.fallback_font
	fat.variation_embolden = 1.1
	title.add_theme_font_override("font", fat)
	build_label.text = BUILD
	toast.text = ""
	for child in menu.get_children():
		if child is Button:
			child.pressed.connect(_on_menu_pressed.bind(child.name))
	var first := menu.get_child(0) as Button
	if first != null:
		first.grab_focus()


func _process(delta: float) -> void:
	_t += delta
	title.pivot_offset = title.size * 0.5
	var s: float = 1.0 + sin(_t * 1.4) * 0.006
	title.scale = Vector2(s, s)
	if _toast_timer > 0.0:
		_toast_timer -= delta
		if _toast_timer <= 0.0:
			toast.text = ""


func _on_menu_pressed(which: StringName) -> void:
	match which:
		&"NewGame":
			get_tree().change_scene_to_file(MANGA_INTRO)
		&"Continue":
			_show_toast("NO SAVE DATA - ACT I IS NOT WRITTEN YET")
		&"Settings":
			_show_toast("SETTINGS: NOT BUILT YET")
		&"Quit":
			get_tree().quit()
		_:
			_show_toast("NOT WIRED")


func _show_toast(msg: String) -> void:
	toast.text = msg
	_toast_timer = 2.5
