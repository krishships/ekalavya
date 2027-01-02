extends Node2D
## Layered parallax painting: sky shader, far ridges, landmarks, mid trees,
## mist bands, foreground silhouettes and drifting particles. Each layer is
## painted once per panel; only its position moves after that.

const Kit := preload("res://scripts/art/kit.gd")
const Pal := preload("res://scripts/art/pal.gd")

class Layer extends Node2D:
	var painter: Callable
	var par := 0.0
	var seed_n := 0
	func _draw() -> void:
		var rng := RandomNumberGenerator.new()
		rng.seed = seed_n
		painter.call(self, rng)

class Drift extends Node2D:
	var kind := "petal"
	var col := Color.WHITE
	var parts: Array = []
	var t := 0.0
	func _ready() -> void:
		for i in 46:
			parts.append([Vector2(randf() * 660.0, randf() * 360.0), randf() * TAU, randf_range(0.6, 1.4)])
	func _process(delta: float) -> void:
		t += delta
		for p in parts:
			var v := Vector2.ZERO
			match kind:
				"petal": v = Vector2(22.0 + sin(t + p[1]) * 10.0, 16.0)
				"snow": v = Vector2(-8.0 + sin(t * 1.3 + p[1]) * 16.0, 30.0)
				"firefly": v = Vector2(sin(t * 0.9 + p[1]) * 14.0, cos(t * 1.4 + p[1] * 2.0) * 11.0)
				"ember": v = Vector2(sin(t * 2.0 + p[1]) * 12.0, -22.0)
				"drip": v = Vector2(0.0, 90.0)
			p[0] += v * p[2] * delta
			p[0] = Vector2(wrapf(p[0].x, -10.0, 650.0), wrapf(p[0].y, -10.0, 365.0))
		queue_redraw()
	func _draw() -> void:
		for i in parts.size():
			var p: Array = parts[i]
			var s: float = p[2]
			match kind:
				"petal":
					var a: float = p[1] + t * 2.0
					draw_colored_polygon(Kit.ellipse(p[0], 2.8 * s, 1.4 * s, 8, a), Color(col, 0.8))
				"snow":
					draw_circle(p[0], 1.2 * s, Color(1, 1, 1, 0.75))
				"firefly":
					if i < 28:
						var b := 0.5 + 0.5 * sin(t * 2.5 + p[1] * 3.0)
						draw_circle(p[0], 3.5 * s, Color(col, 0.12 * b))
						draw_circle(p[0], 1.1 * s, Color(col, 0.35 + 0.6 * b))
				"ember":
					draw_circle(p[0], 1.1 * s, Color(col, 0.75))
				"drip":
					if i < 20:
						draw_line(p[0], p[0] + Vector2(0, 6.0 * s), Color(col, 0.4), 1.0)

var pal: Dictionary
var layers: Array = []
var _px := 320.0
var _py := 250.0


func build(key: String, seed_n: int) -> void:
	for c in get_children():
		c.queue_free()
	layers.clear()
	pal = Pal.get_pal(key)
	z_index = -50

	var sky := ColorRect.new()
	sky.size = Vector2(640, 360)
	sky.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var m := ShaderMaterial.new()
	m.shader = preload("res://shaders/sky.gdshader")
	for k in ["top", "mid", "low", "disc", "disc_pos", "disc_r", "stars"]:
		m.set_shader_parameter(k, pal[k])
	sky.material = m
	add_child(sky)

	var theme: String = pal["theme"]
	var haze: Color = pal["low"]
	_layer(0.012, seed_n + 1, func(ci, r): _ridge(ci, r, 235.0, 70.0, (pal["far"] as Color).lerp(haze, 0.45), haze))
	_layer(0.028, seed_n + 2, func(ci, r): _landmarks(ci, r, theme, pal["far"], haze))
	_mist(150.0, 170.0, 0.018, 0.55)
	_layer(0.055, seed_n + 3, func(ci, r): _mid(ci, r, theme, (pal["far"] as Color).lerp(pal["near"], 0.55), pal["far"]))
	_mist(236.0, 110.0, -0.03, 0.42)

	var fg := _layer(0.13, seed_n + 4, func(ci, r): _fore(ci, r, theme, pal["near"]))
	fg.z_as_relative = false
	fg.z_index = 30

	var d := Drift.new()
	d.kind = pal["particle"]
	d.col = pal["accent"]
	d.z_as_relative = false
	d.z_index = 25
	d.material = Kit.additive() if d.kind in ["firefly", "ember"] else null
	add_child(d)


func follow(target: Vector2, delta: float) -> void:
	var k := 1.0 - exp(-delta * 4.0)
	_px = lerpf(_px, target.x, k)
	_py = lerpf(_py, target.y, k)
	for l in layers:
		l.position = Vector2(-(_px - 320.0) * l.par, -(_py - 250.0) * l.par * 0.4)


func _layer(par: float, seed_n: int, painter: Callable) -> Layer:
	var l := Layer.new()
	l.par = par
	l.seed_n = seed_n
	l.painter = painter
	add_child(l)
	layers.append(l)
	return l


func _mist(y: float, h: float, speed: float, density: float) -> void:
	var r := ColorRect.new()
	r.position = Vector2(-40, y)
	r.size = Vector2(720, h)
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var m := ShaderMaterial.new()
	m.shader = preload("res://shaders/mist.gdshader")
	m.set_shader_parameter("tint", pal["mist"])
	m.set_shader_parameter("speed", speed * 6.0)
	m.set_shader_parameter("density", density)
	r.material = m
	add_child(r)


func _ridge(ci: CanvasItem, r: RandomNumberGenerator, y: float, amp: float, col: Color, fade: Color) -> void:
	var pts := PackedVector2Array([Vector2(-80, 400)])
	var x := -80.0
	while x <= 720.0:
		pts.append(Vector2(x, y - r.randf_range(0.0, amp)))
		x += r.randf_range(36.0, 70.0)
	pts.append(Vector2(maxf(x, 721.0), y))
	pts.append(Vector2(maxf(x, 721.0), 400))
	Kit.vgrad(ci, pts, col, fade, y - amp, y + 60.0)


func _landmarks(ci: CanvasItem, r: RandomNumberGenerator, theme: String, col: Color, haze: Color) -> void:
	var c := col.lerp(haze, 0.18)
	match theme:
		"city":
			# Hastinapura: walls, domes and shikhara spires against the dusk
			Kit.vgrad(ci, PackedVector2Array([Vector2(-60, 250), Vector2(420, 244), Vector2(420, 400), Vector2(-60, 400)]), c, haze, 240, 330)
			var x := -20.0
			while x < 410.0:
				var w := r.randf_range(22.0, 44.0)
				var h := r.randf_range(24.0, 74.0)
				_spire(ci, Vector2(x, 248), w, h, c, r.randf() < 0.5)
				x += w + r.randf_range(6.0, 20.0)
			for i in 18:
				var wx := r.randf_range(-20.0, 400.0)
				ci.draw_rect(Rect2(wx, r.randf_range(256.0, 286.0), 2.5, 4.0), Color(pal["accent"], 0.7))
			_ridge(ci, r, 300.0, 34.0, c.darkened(0.12), haze)
		"peaks":
			for i in 4:
				var x := -40.0 + i * 190.0 + r.randf_range(-40.0, 40.0)
				var h := r.randf_range(120.0, 200.0)
				var w := r.randf_range(120.0, 190.0)
				var top := Vector2(x, 300.0 - h)
				Kit.vgrad(ci, PackedVector2Array([Vector2(x - w, 400), Vector2(x - w, 300), top, Vector2(x + w, 300), Vector2(x + w, 400)]), c, haze, top.y, 320)
				ci.draw_colored_polygon(PackedVector2Array([
					top, top + Vector2(w * 0.28, h * 0.28), top + Vector2(w * 0.12, h * 0.22),
					top + Vector2(w * 0.02, h * 0.34), top + Vector2(-w * 0.12, h * 0.22), top + Vector2(-w * 0.28, h * 0.28)]),
					Color(1, 1, 1, 0.55))
		"temple":
			for i in 3:
				var x := 60.0 + i * 250.0 + r.randf_range(-40.0, 40.0)
				_spire(ci, Vector2(x, 280), r.randf_range(60.0, 96.0), r.randf_range(100.0, 170.0), c, false)
				ci.draw_rect(Rect2(x - 55, 278, 110, 120), c)
				# dark doorway arch with a lamp inside
				Kit.oval(ci, Vector2(x, 282), 11, 16, c.darkened(0.45))
				ci.draw_circle(Vector2(x, 286), 3.0, Color(pal["accent"], 0.9))
			_ridge(ci, r, 310.0, 22.0, c.darkened(0.1), haze)
		"forest":
			for i in 11:
				var x := -40.0 + i * 70.0 + r.randf_range(-24.0, 24.0)
				_tree(ci, r, Vector2(x, 330), r.randf_range(150.0, 250.0), c, 0.7)
		"cave":
			for i in 14:
				var x := -60.0 + i * 55.0 + r.randf_range(-20.0, 20.0)
				var h := r.randf_range(30.0, 130.0)
				ci.draw_colored_polygon(PackedVector2Array([Vector2(x - 22, -40), Vector2(x + 24, -40), Vector2(x + r.randf_range(-6.0, 6.0), h)]), c)
				var h2 := r.randf_range(30.0, 120.0)
				ci.draw_colored_polygon(PackedVector2Array([Vector2(x - 30, 400), Vector2(x + r.randf_range(-8.0, 8.0), 330.0 - h2), Vector2(x + 30, 400)]), c)
			for i in 14:
				var p := Vector2(r.randf_range(0, 640), r.randf_range(150, 310))
				ci.draw_circle(p, 5.0, Color(pal["accent"], 0.10))
				ci.draw_circle(p, 1.6, Color(pal["accent"], 0.65))


func _mid(ci: CanvasItem, r: RandomNumberGenerator, theme: String, col: Color, haze: Color) -> void:
	_ridge(ci, r, 330.0, 38.0, col, col.darkened(0.25))
	match theme:
		"temple", "city":
			for i in 5:
				var x := 20.0 + i * 150.0 + r.randf_range(-40.0, 40.0)
				var h := r.randf_range(60.0, 140.0)
				_pillar(ci, Vector2(x, 340), h, col)
		"cave":
			for i in 6:
				var x := r.randf_range(-20.0, 660.0)
				var h := r.randf_range(40.0, 90.0)
				ci.draw_colored_polygon(PackedVector2Array([Vector2(x - 26, 360), Vector2(x - 8, 320.0 - h), Vector2(x + 6, 332.0 - h * 0.6), Vector2(x + 28, 360)]), col)
		_:
			for i in 6:
				var x := -20.0 + i * 135.0 + r.randf_range(-36.0, 36.0)
				_tree(ci, r, Vector2(x, 345), r.randf_range(90.0, 170.0), col, 1.0)
	# grass fringe along the middle distance
	var x := -60.0
	while x < 700.0:
		var h := r.randf_range(6.0, 18.0)
		ci.draw_colored_polygon(PackedVector2Array([Vector2(x - 2.5, 332), Vector2(x + r.randf_range(-5.0, 5.0), 320.0 - h), Vector2(x + 2.5, 332)]), col)
		x += r.randf_range(4.0, 11.0)


func _fore(ci: CanvasItem, r: RandomNumberGenerator, theme: String, col: Color) -> void:
	var c := Color(col.darkened(0.25), 0.96)
	# hanging fronds from the top corners: they frame the panel, never the play
	for side in [0.0, 640.0]:
		var sgn := 1.0 if side == 0.0 else -1.0
		for i in 5:
			var start := Vector2(side + sgn * r.randf_range(-40.0, 50.0), r.randf_range(-40.0, -8.0))
			var end := start + Vector2(sgn * r.randf_range(10.0, 80.0), r.randf_range(40.0, 100.0))
			var ctrl := start.lerp(end, 0.5) + Vector2(sgn * 30.0, -14.0)
			var prev := start
			for s in range(1, 11):
				var k := s / 10.0
				var p := start.lerp(ctrl, k).lerp(ctrl.lerp(end, k), k)
				ci.draw_line(prev, p, c, 2.4 * (1.0 - k) + 0.8, true)
				if theme != "cave":
					Kit.oval(ci, p + Vector2(-5, 4), 8.0 * (1.1 - k * 0.5), 2.8, c, 2.2 + k)
					Kit.oval(ci, p + Vector2(6, 3), 8.0 * (1.1 - k * 0.5), 2.8, c, 0.8 - k)
				prev = p
	var x := -60.0
	while x < 700.0:
		if x < 90.0 or x > 550.0 or r.randf() < 0.25:
			var base := Vector2(x, 366)
			for i in 5:
				var tip := base + Vector2(r.randf_range(-14.0, 14.0), -r.randf_range(12.0, 32.0))
				ci.draw_colored_polygon(PackedVector2Array([base + Vector2(-3, 0), tip, base + Vector2(3, 0)]), c)
		x += r.randf_range(22.0, 44.0)


func _spire(ci: CanvasItem, base: Vector2, w: float, h: float, col: Color, dome: bool) -> void:
	if dome:
		ci.draw_rect(Rect2(base.x - w * 0.5, base.y - h * 0.6, w, h * 0.6 + 4), col)
		Kit.oval(ci, base + Vector2(0, -h * 0.6), w * 0.55, h * 0.3, col)
		ci.draw_line(base + Vector2(0, -h * 0.85), base + Vector2(0, -h * 1.12), col, 2.0)
		return
	var tiers := 6
	for i in tiers:
		var k := i / float(tiers)
		var tw := w * (1.0 - k * 0.72)
		ci.draw_rect(Rect2(base.x - tw * 0.5, base.y - h * (k + 1.0 / tiers), tw, h / tiers - 1.5), col)
		ci.draw_rect(Rect2(base.x - tw * 0.34, base.y - h * (k + 1.0 / tiers) - 2.0, tw * 0.68, 3.0), col)
	Kit.oval(ci, base + Vector2(0, -h - 5), w * 0.13, 5.0, col)
	ci.draw_line(base + Vector2(0, -h - 8), base + Vector2(0, -h - 20), col, 1.6)


func _pillar(ci: CanvasItem, base: Vector2, h: float, col: Color) -> void:
	ci.draw_rect(Rect2(base.x - 8, base.y - h, 16, h), col)
	for y in [base.y - h, base.y - h * 0.55, base.y - 16.0]:
		ci.draw_rect(Rect2(base.x - 12, y - 4, 24, 7), col)
	ci.draw_rect(Rect2(base.x - 15, base.y - h - 10, 30, 7), col)


func _tree(ci: CanvasItem, r: RandomNumberGenerator, base: Vector2, h: float, col: Color, leaf: float) -> void:
	var lean := r.randf_range(-18.0, 18.0)
	var top := base + Vector2(lean, -h)
	var mid := base + Vector2(-lean * 0.4, -h * 0.5)
	Kit.capsule(ci, base, mid, h * 0.075, h * 0.05, col)
	Kit.capsule(ci, mid, top, h * 0.05, h * 0.02, col)
	for i in 4:
		var from := mid.lerp(top, i / 4.0)
		var to := from + Vector2((1.0 if i % 2 == 0 else -1.0) * r.randf_range(20.0, h * 0.3), -r.randf_range(8.0, 30.0))
		Kit.capsule(ci, from, to, h * 0.022, 1.5, col)
		for k in 5:
			Kit.oval(ci, to + Vector2(r.randf_range(-16, 16), r.randf_range(-12, 8)),
				r.randf_range(9.0, 20.0) * leaf, r.randf_range(6.0, 12.0) * leaf, col)
	for k in 7:
		Kit.oval(ci, top + Vector2(r.randf_range(-26, 26), r.randf_range(-16, 12)),
			r.randf_range(12.0, 26.0) * leaf, r.randf_range(8.0, 15.0) * leaf, col)
