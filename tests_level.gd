extends SceneTree
## Reachability audit for Act I, panel by panel.
##   godot --headless --path . --script tests_level.gd
## Every ledge must be reachable from its panel's floor with the jump envelope
## (86 px up, 88 px across), or from another ledge that is.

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
	var bad := 0
	for i in page.PANELS.size():
		var p: Dictionary = page.PANELS[i]
		var fl: Array = p["floor"]
		var reach: Array = [{"x": (fl[0] + fl[1]) * 0.5, "y": page.FLOOR_Y, "w": fl[1] - fl[0]}]
		var plats: Array = []
		for l in p["ledges"]:
			plats.append({"x": float(l[0]), "y": float(l[1]), "w": float(l[2])})

		var changed := true
		while changed:
			changed = false
			for q in plats:
				if q in reach:
					continue
				for r in reach:
					var gap: float = absf(q["x"] - r["x"]) - (q["w"] + r["w"]) * 0.5
					var rise: float = r["y"] - q["y"]
					if gap <= MAX_GAP and rise <= MAX_RISE:
						reach.append(q)
						changed = true
						break

		var miss := plats.size() + 1 - reach.size()
		if miss > 0:
			bad += miss
		print("panel %d  %-14s  ledges %d  reachable %d  %s" % [
			i + 1, p["name"], plats.size(), reach.size() - 1,
			"OK" if miss == 0 else "UNREACHABLE x%d" % miss])
	print("TOTAL unreachable: ", bad)
	print("player: ", page.get("player") != null, "   map: ", page.get("_map") != null,
		"   enemies: ", page.get("enemies").size())
