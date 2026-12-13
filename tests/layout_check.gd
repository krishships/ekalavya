extends SceneTree
## Headless checks for the menu and the first manga page.
##   godot --headless --path . --script tests/layout_check.gd
## Verifies: every control has a real rect inside 1280x720, the page builds
## all panels, and a real mouse click advances the page.

var _frame: int = 0
var _menu: Node = null
var _intro: Node = null
var _arena: Node = null
var _fails: int = 0


func _initialize() -> void:
	root.size = Vector2i(1280, 720)
	_menu = load("res://scenes/MainMenu.tscn").instantiate()
	root.add_child(_menu)


func _process(_delta: float) -> bool:
	_frame += 1
	match _frame:
		3:
			print("=== MAIN MENU ===")
			_check_rects(_menu)
			for name in ["NewGame", "Continue", "Settings", "Quit"]:
				var b := _menu.get_node_or_null("Menu/" + name) as Button
				_expect(b != null, "button %s exists" % name)
			_expect(_menu.get_node("Build").text.begins_with("build"), "build stamp shown")
		4:
			_intro = load("res://scenes/MangaIntro.tscn").instantiate()
			root.add_child(_intro)
		6:
			print("=== MANGA INTRO ===")
			_check_rects(_intro)
			var panels: Node = _intro.get_node("Page/Panels")
			_expect(_count_panels(panels) == 5, "5 panels built")
			_expect(int(_intro.get("_revealed")) == 1, "only panel 1 visible at start")
			_click(Vector2(640, 400))
		8:
			_expect(int(_intro.get("_revealed")) == 2, "mouse click revealed panel 2")
			_key(KEY_SPACE)
		10:
			_expect(int(_intro.get("_revealed")) == 3, "space revealed panel 3")
			_arena = load("res://scenes/ArenaStub.tscn").instantiate()
			root.add_child(_arena)
		12:
			print("=== ARENA STUB ===")
			_check_rects(_arena)
			print("=== RESULT: %d failure(s) ===" % _fails)
			return true
	return false


func _count_panels(box: Node) -> int:
	var n := 0
	for row in box.get_children():
		n += row.get_child_count()
	return n


func _click(pos: Vector2) -> void:
	var ev := InputEventMouseButton.new()
	ev.button_index = MOUSE_BUTTON_LEFT
	ev.pressed = true
	ev.position = pos
	ev.global_position = pos
	root.push_input(ev)


func _key(code: Key) -> void:
	var down := InputEventKey.new()
	down.keycode = code
	down.pressed = true
	root.push_input(down)


func _expect(cond: bool, what: String) -> void:
	if cond:
		print("  ok   %s" % what)
	else:
		_fails += 1
		print("  FAIL %s" % what)


func _check_rects(node: Node) -> void:
	for child in node.get_children():
		if child is Control:
			var c := child as Control
			var r := Rect2(c.global_position, c.size)
			var inside := r.position.x >= -1 and r.position.y >= -1 and r.end.x <= 1281 and r.end.y <= 721
			if c.size.x < 1.0 or c.size.y < 1.0:
				_fails += 1
				print("  FAIL %s has empty rect %s" % [c.name, r])
			elif not inside:
				_fails += 1
				print("  FAIL %s outside 1280x720: %s" % [c.name, r])
		_check_rects(child)
