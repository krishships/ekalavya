extends Node2D
## Animates Ekalavya: blends joint poses from the player's state, simulates the
## sash and hair, draws the bow along the aim, and leaves dash afterimages.

const Fig := preload("res://scripts/art/figure.gd")

var p: CharacterBody2D
var look: Dictionary = Fig.look()
var j: Dictionary = Fig.stand()
var t := 0.0
var _sash: Array = []
var _hair: Array = []
var _ghosts: Array = []
var _ghost_t := 0.0
var _last_pos := Vector2.ZERO


func _ready() -> void:
	light_mask = 2


func reset() -> void:
	_sash.clear()
	_hair.clear()
	_ghosts.clear()


func _target() -> Dictionary:
	var g := Fig.stand()
	var st: String = p.art_state
	var ph: float = p.art_phase
	match st:
		"idle":
			var b := sin(t * 2.4)
			g["chest"] += Vector2(0, b * 0.8)
			g["head"] += Vector2(0, b * 1.1)
			g["ha_f"] += Vector2(0, b * 0.9)
			g["ha_b"] += Vector2(0, b * 0.5)
		"run":
			var bob := -absf(sin(ph)) * 2.2
			g["hip"] = Vector2(0, -25 + bob)
			g["chest"] = Vector2(4, -37 + bob)
			g["head"] = Vector2(8, -47 + bob)
			g["ft_f"] = Vector2(cos(ph) * 12.0 + 1.0, -maxf(0.0, -sin(ph)) * 11.0)
			g["ft_b"] = Vector2(cos(ph + PI) * 12.0 - 1.0, -maxf(0.0, -sin(ph + PI)) * 11.0)
			g["ha_f"] = Vector2(11.0 + cos(ph) * -3.0, -28 + bob)
			g["ha_b"] = Vector2(-3.0 + cos(ph) * 12.0, -29 + bob - absf(cos(ph)) * 3.0)
		"jump":
			g.merge({"hip": Vector2(0, -27), "chest": Vector2(3, -39), "head": Vector2(6, -50),
				"ft_f": Vector2(8, -12), "ft_b": Vector2(-7, -5), "ha_f": Vector2(13, -33), "ha_b": Vector2(-9, -43)}, true)
		"fall":
			var f := sin(t * 14.0)
			g.merge({"hip": Vector2(0, -26), "chest": Vector2(0, -39), "head": Vector2(3, -50),
				"ft_f": Vector2(9, -5), "ft_b": Vector2(-10, -9), "ha_f": Vector2(15, -40 + f), "ha_b": Vector2(-13, -38 - f)}, true)
		"wall":
			g.merge({"hip": Vector2(-1, -26), "chest": Vector2(1, -39), "head": Vector2(-1, -50),
				"ft_f": Vector2(8, -8), "ft_b": Vector2(4, -18), "ha_f": Vector2(11, -50), "ha_b": Vector2(9, -31)}, true)
		"dash":
			g.merge({"hip": Vector2(-5, -21), "chest": Vector2(7, -28), "head": Vector2(18, -33),
				"ft_f": Vector2(-18, -10), "ft_b": Vector2(-22, -22), "ha_f": Vector2(21, -24), "ha_b": Vector2(-10, -30)}, true)
		"slide":
			g.merge({"hip": Vector2(-3, -8), "chest": Vector2(-9, -18), "head": Vector2(-9, -29),
				"ft_f": Vector2(19, -2), "ft_b": Vector2(8, -5), "ha_f": Vector2(8, -16), "ha_b": Vector2(-18, -3)}, true)
		"hurt":
			g.merge({"hip": Vector2(-1, -24), "chest": Vector2(-6, -36), "head": Vector2(-9, -46),
				"ft_f": Vector2(10, -6), "ft_b": Vector2(-3, -2), "ha_f": Vector2(8, -46), "ha_b": Vector2(-18, -40)}, true)
		"dead":
			g.merge({"hip": Vector2(-2, -11), "chest": Vector2(3, -21), "head": Vector2(10, -25),
				"ft_f": Vector2(9, -1), "ft_b": Vector2(-14, -1), "ha_f": Vector2(15, -5), "ha_b": Vector2(6, -3)}, true)
		"kneel":
			g.merge({"hip": Vector2(-2, -15), "chest": Vector2(0, -28), "head": Vector2(3, -39),
				"ft_f": Vector2(11, 0), "ft_b": Vector2(-15, -1), "ha_f": Vector2(13, -19), "ha_b": Vector2(-2, -14)}, true)
	if p.squash > 0.02 and st in ["idle", "run"]:
		var k: float = minf(1.0, p.squash * 3.5)
		g["hip"] += Vector2(0, 7.0 * k)
		g["chest"] += Vector2(2.0 * k, 9.0 * k)
		g["head"] += Vector2(3.0 * k, 10.0 * k)
	return g


func _process(delta: float) -> void:
	if p == null:
		return
	t += delta
	var g := _target()
	var aiming: bool = p.drawing or p.release_t > 0.0
	if aiming and p.art_state not in ["dash", "slide", "hurt", "dead"]:
		var d := Vector2.RIGHT.rotated(p.aim)
		var sh: Vector2 = g["chest"] + Vector2(1, -3)
		g["chest"] += Vector2(-d.x * 1.5, 0)
		g["ha_f"] = sh + d * 18.0
		if p.drawing:
			g["ha_b"] = sh + d * (13.0 - 14.0 * p.charge())
		else:
			# follow-through: the string hand snaps back past the ear
			g["ha_b"] = sh - d * 7.0 + Vector2(0, -3)
		g["head"] += Vector2(d.x * 0.5, d.y * 1.5)
	var k := 1.0 - exp(-delta * (34.0 if p.art_state in ["run", "dash", "slide"] or aiming else 18.0))
	for key in ["hip", "chest", "head", "ha_f", "ha_b", "ft_f", "ft_b"]:
		j[key] = (j[key] as Vector2).lerp(g[key], k)
	Fig.solve(j)

	var flip := Vector2(p.facing, 1)
	var anchor: Vector2 = global_position + (j["hip"] as Vector2) * flip + Vector2(-p.facing * 5.0, -2)
	var knot: Vector2 = global_position + (j["head"] as Vector2) * flip + Vector2(-p.facing * 7.0, -3)
	if global_position.distance_to(_last_pos) > 80.0:
		reset()
	_last_pos = global_position
	_chain(_sash, anchor, 7, 4.2, delta, Vector2(-p.facing * 120.0, 190.0))
	_chain(_hair, knot, 4, 3.0, delta, Vector2(-p.facing * 140.0, 260.0))

	_ghost_t -= delta
	if p.state == "dash" and _ghost_t <= 0.0:
		_ghost_t = 0.03
		_ghosts.append([global_position, j.duplicate(), p.facing, 0.24])
	for gh in _ghosts:
		gh[3] -= delta
	_ghosts = _ghosts.filter(func(gh): return gh[3] > 0.0)
	queue_redraw()


## Verlet ribbon in world space, so it trails behind real movement.
func _chain(c: Array, anchor: Vector2, n: int, seg: float, delta: float, force: Vector2) -> void:
	if c.size() != n:
		c.clear()
		for i in n:
			c.append([anchor + Vector2(0, i * seg), anchor + Vector2(0, i * seg)])
	c[0][0] = anchor
	for i in range(1, n):
		var cur: Vector2 = c[i][0]
		var vel: Vector2 = (cur - c[i][1]) * 0.9
		var wave := Vector2(0, sin(t * 7.0 - i * 0.9) * 60.0)
		c[i][1] = cur
		c[i][0] = cur + vel + (force + wave) * delta * delta
		var d: Vector2 = c[i][0] - c[i - 1][0]
		c[i][0] = c[i - 1][0] + d.normalized() * seg


func _ribbon(c: Array, w: float, col: Color) -> void:
	for i in range(1, c.size()):
		var a: Vector2 = c[i - 1][0] - global_position
		var b: Vector2 = c[i][0] - global_position
		var k := 1.0 - float(i) / c.size()
		draw_line(a, b, Fig.LINE, w * (0.4 + k) + 2.0, true)
		draw_line(a, b, col, w * (0.4 + k), true)


func _draw() -> void:
	if p == null:
		return
	for gh in _ghosts:
		var flat := Color(look["rim"], gh[3] * 1.6)
		var ghost := Fig.look({"skin": flat, "skin2": flat, "cloth": flat, "cloth2": flat, "hair": flat,
			"sash": flat, "line": Color(0, 0, 0, 0), "rim": flat, "eye": flat, "quiver": false, "feather": false})
		draw_set_transform(gh[0] - global_position, 0.0, Vector2(gh[2], 1))
		Fig.draw_back(self, gh[1], ghost)
		Fig.draw_front(self, gh[1], ghost)
	draw_set_transform(Vector2.ZERO)
	if p.is_on_floor():
		draw_colored_polygon(PackedVector2Array([Vector2(-13, 0), Vector2(0, -2.5), Vector2(13, 0), Vector2(0, 2.5)]), Color(0, 0, 0, 0.28))
	# blink while invulnerable after a hit
	if p.invuln > 0.0 and p.state != "dead" and int(t * 18.0) % 2 == 0:
		modulate = Color(1.6, 1.2, 1.2, 0.5)
	else:
		modulate = Color.WHITE
	_ribbon(_sash, 2.6, look["sash"])
	_ribbon(_hair, 2.2, look["hair"])

	var sq: float = p.squash
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(p.facing * (1.0 + sq * 0.35), 1.0 - sq * 0.4))
	Fig.draw_back(self, j, look)
	if p.has_bow and p.state != "dead":
		if p.drawing:
			var c: float = p.charge()
			var grip: Vector2 = j["ha_f"]
			var nock: Vector2 = j["ha_b"]
			Fig.draw_bow(self, grip, p.aim, clampf((grip - nock).length(), 5.0, 18.0), true, look, c if c >= 1.0 else 0.0)
		elif p.release_t > 0.0:
			Fig.draw_bow(self, j["ha_f"], p.aim + sin(p.release_t * 80.0) * 0.12, 0.0, false, look)
		elif p.state == "slide" or p.state == "dash":
			Fig.draw_bow(self, j["ha_f"], 0.25, 0.0, false, look)
		else:
			Fig.draw_bow(self, j["ha_f"], 0.35, 0.0, false, look)
	Fig.draw_front(self, j, look)
	draw_set_transform(Vector2.ZERO)
