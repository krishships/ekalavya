extends SceneTree
## Reachability audit for Act I, now that the page is two dimensional.
##   godot --headless --path . --script tests_level.gd
## Walk the platform graph from the panel he starts in: a jump reaches up to
## 86 px higher and 88 px across, and a drop reaches anything below it.

const MAX_RISE := 86.0
const MAX_GAP := 88.0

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
		plats.append({"pos": n.global_position, "w": float(n.get_meta("w", 64.0))})
	print("platforms: ", plats.size())

	# start from the floor he spawns on
	var start: Dictionary = {}
	var sp: Vector2 = page.get("player").global_position
	var best := 9999.0
	for p in plats:
		var d: float = absf(p["pos"].x - sp.x) + absf(p["pos"].y - sp.y)
		if d < best:
			best = d
			start = p
	var reach: Array = [start]

	var changed := true
	while changed:
		changed = false
		for p in plats:
			if p in reach:
				continue
			for r in reach:
				var gap: float = absf(p["pos"].x - r["pos"].x) - (p["w"] + r["w"]) * 0.5
				var rise: float = r["pos"].y - p["pos"].y
				var jump: bool = gap <= MAX_GAP and rise <= MAX_RISE
				# a drop: the platform is below and the two overlap horizontally
				var overlap: float = (p["w"] + r["w"]) * 0.5 - absf(p["pos"].x - r["pos"].x)
				var drop: bool = p["pos"].y > r["pos"].y and overlap > 0.0
				if jump or drop:
					reach.append(p)
					changed = true
					break

	var unreachable: Array = []
	for p in plats:
		if not (p in reach):
			unreachable.append(p)
	print("reachable: ", reach.size(), "   unreachable: ", unreachable.size())
	for u in unreachable:
		print("  UNREACHABLE at ", u["pos"])

	for i in 6:
		var r: Rect2 = page.panel_rect(i)
		var total := 0
		var ok := 0
		for p in plats:
			if r.has_point(p["pos"]):
				total += 1
				if p in reach:
					ok += 1
		print("panel %d  %-18s  platforms %d  reachable %d" % [i + 1, page.PANELS[i]["name"], total, ok])

	for kind in ["chest", "bow"]:
		var found := false
		for n in page.get_children():
			if n is Area2D:
				for c in n.get_children():
					var k = c.get("kind")
					if k != null and String(k) == kind:
						var p: Vector2 = n.global_position
						var near := 9999.0
						for rr in reach:
							near = minf(near, absf(p.x - rr["pos"].x) + absf(p.y - rr["pos"].y))
						print("%s at %s   nearest reachable platform %.0f px away" % [kind, p, near])
						found = true
		if not found:
			print(kind, ": NOT FOUND")

	print("player: ", page.get("player") != null, "   map: ", page.get("_map") != null,
		"   enemies: ", page.get("enemies").size())
	print("page size: ", page.PAGE_W, " x ", page.PAGE_H)
