extends Control
## Placeholder for the Act I grey-box arena. The dark listen-fight
## prototype gets built here next.

const MENU := "res://scenes/MainMenu.tscn"


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_ESCAPE:
		get_tree().change_scene_to_file(MENU)
	elif event is InputEventMouseButton and event.pressed:
		get_tree().change_scene_to_file(MENU)
