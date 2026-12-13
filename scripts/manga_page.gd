extends Control
## The first manga page. Panels are built from PAGE_ROWS and revealed one
## per input, so the page reads the way a manga reads.
## Edit PAGE_ROWS to rewrite the page; nothing else needs to change.

const ARENA := "res://scenes/ArenaStub.tscn"
const MENU := "res://scenes/MainMenu.tscn"

const INK := Color(0.04, 0.04, 0.05, 1.0)

## Rows are stacked top to bottom. Each row holds one or two panels side by
## side, so the page staggers like a real manga page instead of five strips.
const PAGE_ROWS: Array = [
	{
		"weight": 1.0,
		"panels": [
			{
				"caption": "HASTINAPURA. THE GATE IS TALLER THAN THE SKY.",
				"figure": MangaSilhouette.Figure.GATE,
				"side": "left",
				"weight": 1.4,
			},
			{
				"caption": "ELEVEN DAYS OF WALKING, TO ASK ONE QUESTION.",
				"figure": MangaSilhouette.Figure.BOY_WITH_BOW,
				"side": "left",
				"weight": 1.0,
			},
		],
	},
	{
		"weight": 1.15,
		"panels": [
			{
				"caption": "\"WE DO NOT TEACH NISHADAS.\"",
				"figure": MangaSilhouette.Figure.CROWD,
				"side": "left",
				"weight": 1.0,
			},
			{
				"caption": "",
				"figure": MangaSilhouette.Figure.HAND,
				"side": "none",
				"weight": 1.0,
			},
		],
	},
	{
		"weight": 0.85,
		"panels": [
			{
				"caption": "THAT WAS THE DAY HE STOPPED ASKING.",
				"figure": MangaSilhouette.Figure.BOW_ONLY,
				"side": "right",
				"weight": 1.0,
			},
		],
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
	_build_page()
	_reveal_next()
	_update_hint()


func _build_page() -> void:
	for row_data in PAGE_ROWS:
		var row := HBoxContainer.new()
		row.size_flags_vertical = Control.SIZE_EXPAND_FILL
		row.size_flags_stretch_ratio = float(row_data["weight"])
		row.add_theme_constant_override("separation", 12)
		panels_box.add_child(row)
		for panel_data in row_data["panels"]:
			row.add_child(_make_panel(panel_data))


func _make_panel(data: Dictionary) -> Panel:
	var panel := Panel.new()
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	panel.size_flags_stretch_ratio = float(data["weight"])
	panel.custom_minimum_size = Vector2(80, 60)
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var style := StyleBoxFlat.new()
	style.bg_color = Color(1, 1, 1, 1)
	style.border_color = INK
	style.set_border_width_all(5)
	panel.add_theme_stylebox_override("panel", style)

	var art := MangaSilhouette.new()
	art.figure = data["figure"]
	art.set_anchors_preset(Control.PRESET_FULL_RECT)
	art.offset_left = 10
	art.offset_top = 10
	art.offset_right = -10
	art.offset_bottom = -10
	panel.add_child(art)

	var caption: String = str(data["caption"])
	if caption != "":
		panel.add_child(_make_caption(caption, str(data["side"])))

	panel.modulate = Color(1, 1, 1, 0)
	_panels.append(panel)
	return panel


func _make_caption(text: String, side: String) -> Panel:
	var box := Panel.new()
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var style := StyleBoxFlat.new()
	style.bg_color = Color(1, 1, 1, 1)
	style.border_color = INK
	style.set_border_width_all(3)
	box.add_theme_stylebox_override("panel", style)

	box.anchor_top = 0.05
	box.anchor_bottom = 0.05
	box.offset_top = 0
	box.offset_bottom = 56
	if side == "right":
		box.anchor_left = 0.34
		box.anchor_right = 0.97
	else:
		box.anchor_left = 0.03
		box.anchor_right = 0.66

	var label := Label.new()
	label.text = text
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", 17)
	label.add_theme_color_override("font_color", INK)
	label.set_anchors_preset(Control.PRESET_FULL_RECT)
	# respect the box border: text was touching the frame line before
	label.offset_left = 10
	label.offset_top = 4
	label.offset_right = -10
	label.offset_bottom = -4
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
