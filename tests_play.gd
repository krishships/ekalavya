extends SceneTree
## Headless playtest: a bot walks every panel in reading order and checks that
## the page turns each time.
##   godot --headless --path . --script tests_play.gd

var page: Node
var player: CharacterBody2D
var frames := 0
var dir := -1.0
var last_panel := -1
var jump_cd := 0.0
var stuck := 0
var last_x := 0.0
var done := false


func _initialize() -> void:
	DirAccess.remove_absolute("user://ekalavya.save")
	page = load("res://scenes/Page.tscn").instantiate()
	root.add_child(page)


func _process(delta: float) -> bool:
	frames += 1
	if done:
		return true
	if frames < 8:
		return false
	player = page.get("player")
	if player == null:
		return false

	var cur: int = page.get("cur_panel")
	if cur != last_panel:
		last_panel = cur
		var p: Dictionary = page.PANELS[cur]
		print("frame %5d  panel %d  %-14s  exit=%-5s  pos=%s" % [frames, cur + 1, p["name"], p["exit"], player.global_position])
		dir = -1.0 if String(p["exit"]) in ["left", "down"] and cur == 1 else 1.0
		if String(p["exit"]) == "left":
			dir = -1.0
		elif String(p["exit"]) == "right":
			dir = 1.0
		elif String(p["exit"]) == "down":
			# walk toward the gap in the floor
			var drop: Rect2 = p["drop"]
			dir = -1.0 if drop.position.x < 320.0 else 1.0
		if cur >= 5:
			print("REACHED THE LAST PANEL in %d frames" % frames)
			done = true
			return true

	if dir < 0.0:
		Input.action_press("ui_left")
		Input.action_release("ui_right")
	else:
		Input.action_press("ui_right")
		Input.action_release("ui_left")

	# hop when something blocks the way
	jump_cd = maxf(0.0, jump_cd - delta)
	if player.is_on_floor() and absf(player.velocity.x) < 4.0 and jump_cd <= 0.0:
		Input.action_press("ui_accept")
		jump_cd = 0.5
	Input.action_release("ui_accept")

	if absf(player.global_position.x - last_x) < 0.4:
		stuck += 1
	else:
		stuck = 0
		last_x = player.global_position.x

	if frames > 6000 or stuck > 400:
		print("STUCK in panel %d at %s after %d frames" % [cur + 1, player.global_position, frames])
		done = true
		return true
	return false
