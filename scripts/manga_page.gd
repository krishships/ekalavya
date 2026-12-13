extends Control
## The first manga page. Panels are built from PANELS below and revealed
## one per input, so the page reads the way a manga reads.
## Edit PANELS to rewrite the page; nothing else needs to change.

const ARENA := "res://scenes/ArenaStub.tscn"
const MENU := "res://scenes/MainMenu.tscn"

const INK := Color(0.04, 0.04, 0.05, 1.0)

const PANELS: Array = [
	{
		"caption": "HASTINAPURA. THE GATE IS TALLER THAN THE SKY.",
		"figure": MangaSilhouette.Figure.GATE,
		"side": "left",
		"weight": 1.1,
	},
	{
		"caption": "ELEVEN DAYS OF WALKING, TO ASK ONE QUESTION.",
		"figure": MangaSilhouette.Figure.BOY_WITH_BOW,
		"side": "right",
		"weight": 1.5,
	},
	{
		"caption": "\"WE DO NOT TEACH NISHADAS.\"",
		"figure": MangaSilhouette.Figure.CROWD,
		"side": "left",
		"weight": 1.3,
	},
	{
		"caption": "",
		"figure": MangaSilhouette.Figure.HAND,
		"side": "none",
		"weight": 1.6,
	},
	{
		"caption": "THAT WAS THE DAY HE STOPPED ASKING.",
		"figure": MangaSilhouette.Figure.BOW_ONLY,
		"side": "right",
		"weight": 1.5,
	},
]

@onready var panels_box: VBoxContainer = $Page/Panels
@onready var hint: Label = $Hint

var _revealed: int = 0
var _panels: Array[Control] = []


func _ready() -> void:
	# The root must ignore the mouse, or clicks are eaten by the GUI layer
	# and never reach _unhandled_input.
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_build_panels()
	_reveal_next()
	_update_hint()


func _build_panels() -> void:
	for data in PANELS:
		var panel := Panel.new()
		panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
		panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		panel.custom_minimum_size = Vector2(0, 60)
		panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
		panel.size_flags_stretch_ratio = float(data["weight"])
		var style := StyleBoxFlat.new()
		style.bg_color = Color(1, 1, 1, 1)
		style.border_color = INK
		style.set_border_width_all(5)
		panel.add_theme_stylebox_override("panel", style)

		var art := MangaSilhouette.new()
		art.figure = data["figure"]
		art.set_anchors_preset(Control.PRESET_FULL_RECT)
		art.offset_left = 8
		art.offset_top = 8
		art.offset_right = -8
		art.offset_bottom = -8
		panel.add_child(art)

		var caption: String = str(data["caption"])
		if caption != "":
			panel.add_child(_make_caption(caption, str(data["side"])))

		panel.modulate = Color(1, 1, 1, 0)
		panels_box.add_child(panel)
		_panels.append(panel)


func _make_caption(text: String, side: String) -> Panel:
	var box := Panel.new()
	var style := StyleBoxFlat.new()
	style.bg_color = Color(1, 1, 1, 1)
	style.border_color = INK
	style.set_border_width_all(3)
	style.content_margin_left = 12
	style.content_margin_right = 12
	style.content_margin_top = 6
	style.content_margin_bottom = 6
	box.add_theme_stylebox_override("panel", style)
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE

	box.anchor_top = 0.06
	box.anchor_bottom = 0.06
	box.offset_top = 0
	box.offset_bottom = 52
	if side == "right":
		box.anchor_left = 0.36
		box.anchor_right = 0.97
	else:
		box.anchor_left = 0.03
		box.anchor_right = 0.64

	var label := Label.new()
	label.text = text
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", 18)
	label.add_theme_color_override("font_color", INK)
	label.set_anchors_preset(Control.PRESET_FULL_RECT)
	box.add_child(label)
	return box


func _reveal_next() -> void:
	if _revealed >= _panels.size():
		return
	var panel: Control = _panels[_revealed]
	_revealed += 1
	var tween := create_tween()
	tween.tween_property(panel, "modulate:a", 1.0, 0.22)


func _update_hint() -> void:
	if _revealed >= _panels.size():
		hint.text = "PRESS AGAIN TO BEGIN ACT I"
	else:
		hint.text = "CLICK / SPACE  -  %d / %d" % [_revealed, _panels.size()]


func _advance() -> void:
	if _revealed < _panels.size():
		_reveal_next()
		_update_hint()
	else:
		get_tree().change_scene_to_file(ARENA)


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		_advance()
		get_viewport().set_input_as_handled()
	elif event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_ESCAPE:
			get_tree().change_scene_to_file(MENU)
		elif event.keycode in [KEY_SPACE, KEY_ENTER, KEY_KP_ENTER, KEY_RIGHT]:
			_advance()
			get_viewport().set_input_as_handled()
