extends SceneTree
## Reachability audit for Act I.
##   godot --headless --path . --script tests_level.gd
## Simulates the jump envelope (JUMP_V 430, GRAVITY 1000, SPEED 132) and walks
## the ledge graph from the floor, so an unreachable ledge shows up here before
## it shows up in someone's hands.

const MAX_RISE := 86.0      # usable height of a jump
const MAX_GAP := 88.0       # horizontal gap that can be cleared between edges
const GROUND_Y := 300.0

var page: Node
var frames := 0


func _initialize() -> void:
	page = load("res://scenes/Page.tscn").instantiate()
	root.add_child(page)


func _process(_delta: float) -> bool:
	frames += 1
	if frames < 4:
		return false
	_audit()
	return true


func _audit() -> void:
	var plats: Array = []
	for n in get_nodes_in_group("platform"):
		plats.append({
			"pos": n.global_position,
			"w": float(n.get_meta("w", 64.0)),
		})
	print("platforms: ", plats.size())

	var reach: Array = []
	for p in plats:
		if GROUND_Y - p["pos"].y <= MAX_RISE:
			reach.append(p)

	var changed := true
	while changed:
		changed = false
		for p in plats:
			if p in reach:
				continue
			for r in reach:
				var gap: float = absf(p["pos"].x - r["pos"].x) - (p["w"] + r["w"]) * 0.5
				var rise: float = r["pos"].y - p["pos"].y
				if gap <= MAX_GAP and rise <= MAX_RISE:
					reach.append(p)
					changed = true
					break

	var unreachable: Array = []
	for p in plats:
		if not (p in reach):
			unreachable.append(p)

	print("reachable: ", reach.size(), "   unreachable: ", unreachable.size())
	for u in unreachable:
		print("  UNREACHABLE ledge at ", u["pos"])

	var panels: Array = page.get("PANELS")
	for i in panels.size():
		var pnl: Dictionary = panels[i]
		var x0 := float(pnl["x"])
		var x1 := x0 + float(pnl["w"])
		var total := 0
		var ok := 0
		for p in plats:
			if p["pos"].x >= x0 and p["pos"].x <= x1:
				total += 1
				if p in reach:
					ok += 1
		print("panel %d  %s  x %.0f-%.0f  ledges %d  reachable %d"
			% [i + 1, pnl["name"], x0, x1, total, ok])

	for kind in ["chest", "bow"]:
		var found := false
		for n in page.get_children():
			if n is Area2D:
				for c in n.get_children():
					var k = c.get("kind")
					if k != null and String(k) == kind:
						var p: Vector2 = n.global_position
						var best := 9999.0
						for rr in reach:
							best = minf(best, absf(p.x - rr["pos"].x) + absf(p.y - rr["pos"].y))
						print("%s at %s   nearest reachable ledge %.0f px away" % [kind, p, best])
						found = true
		if not found:
			print(kind, ": NOT FOUND")

	# the player and the map overlay must exist
	var has_player: bool = page.get("player") != null
	var has_map: bool = page.get("_map") != null
	print("player: ", has_player, "   map overlay: ", has_map)
	print("enemies: ", page.get("enemies").size())
