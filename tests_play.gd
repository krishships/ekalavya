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
		if String(p["exit"]) == "none":
			# the page only turns when the panel is cleared: go for the enemies
			pass
		if cur >= 11:
			print("REACHED THE LAST PANEL in %d frames" % frames)
			done = true
			return true

	if dir < 0.0:
		Input.action_press("ui_left")
		Input.action_release("ui_right")
	else:
		Input.action_press("ui_right")
		Input.action_release("ui_left")

	# on a clear-the-panel screen, walk to the nearest enemy and shoot it
	var page_enemies: Array = page.get("enemies")
	var target := 99999.0
	var tx := 0.0
	var clearing: bool = String(page.PANELS[cur]["exit"]) == "none"
	var target_y := 999.0
	if clearing:
		for e in page_enemies:
			if is_instance_valid(e) and e.alive:
				var d: float = e.global_position.x - player.global_position.x
				if absf(d) < absf(target):
					target = d
					tx = e.global_position.x
					target_y = e.global_position.y
	if clearing and absf(target) < 99998.0:
		dir = 1.0 if target > 0.0 else -1.0
		if absf(target) < 300.0 and page.get("has_bow"):
			player.facing = 1 if target > 0.0 else -1
			if target_y < player.global_position.y - 40.0:
				Input.action_press("ui_up")
			page._start_aim()
			page._fire_aim()
			Input.action_release("ui_up")

	# hop when something blocks the way
	jump_cd = maxf(0.0, jump_cd - delta)
	if player.is_on_floor() and absf(player.velocity.x) < 4.0 and jump_cd <= 0.0:
		Input.action_press("ui_accept")
		jump_cd = 0.5
		if page.get("has_bow"):
			page._start_aim()
			page._fire_aim()
	Input.action_release("ui_accept")

	if absf(player.global_position.x - last_x) < 0.4:
		stuck += 1
	else:
		stuck = 0
		last_x = player.global_position.x

	if frames > 14000 or stuck > 400:
		var al := 0
		for e in page.get("enemies"):
			if is_instance_valid(e) and e.alive:
				al += 1
		var bars := 0
		for b in page.get("barriers"):
			if is_instance_valid(b) and b.alive:
				bars += 1
		print("STUCK in panel %d at %s after %d frames  state=%s vel=%s ts=%.2f busy=%s enemies=%d barriers=%d bow=%s" % [cur + 1, player.global_position, frames, player.state, player.velocity, Engine.time_scale, page.get("_busy"), al, bars, page.get("has_bow")])
		done = true
		return true
	return false
