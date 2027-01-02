extends RefCounted
## Vector-painting helpers shared by every piece of art in the game.

static var _glow: GradientTexture2D
static var _add: CanvasItemMaterial


static func ellipse(c: Vector2, rx: float, ry: float, seg := 20, rot := 0.0) -> PackedVector2Array:
	var pts := PackedVector2Array()
	rx = maxf(rx, 0.4)
	ry = maxf(ry, 0.4)
	for i in seg:
		var a := TAU * float(i) / float(seg)
		pts.append(c + Vector2(cos(a) * rx, sin(a) * ry).rotated(rot))
	return pts


static func oval(ci: CanvasItem, c: Vector2, rx: float, ry: float, col: Color, rot := 0.0) -> void:
	ci.draw_colored_polygon(ellipse(c, rx, ry, 20, rot), col)


## A brush stroke: wide at a, narrow at b, rounded ends.
static func capsule(ci: CanvasItem, a: Vector2, b: Vector2, wa: float, wb: float, col: Color) -> void:
	var d := b - a
	if d.length() > 0.05:
		var n := Vector2(-d.y, d.x).normalized()
		ci.draw_colored_polygon(PackedVector2Array([
			a + n * wa * 0.5, b + n * wb * 0.5, b - n * wb * 0.5, a - n * wa * 0.5]), col)
	ci.draw_circle(a, wa * 0.5, col)
	ci.draw_circle(b, wb * 0.5, col)


## Two-bone limb with a single outline around both strokes.
static func limb(ci: CanvasItem, a: Vector2, b: Vector2, c: Vector2, wa: float, wb: float, wc: float, col: Color, line: Color) -> void:
	capsule(ci, a, b, wa + 2.2, wb + 2.2, line)
	capsule(ci, b, c, wb + 2.2, wc + 2.2, line)
	capsule(ci, a, b, wa, wb, col)
	capsule(ci, b, c, wb, wc, col)


## Filled shape with an outline.
static func shape(ci: CanvasItem, pts: PackedVector2Array, col: Color, line: Color, w := 2.2) -> void:
	var ring := pts.duplicate()
	ring.append(pts[0])
	ci.draw_polyline(ring, line, w, true)
	ci.draw_colored_polygon(pts, col)


## Vertical gradient polygon: the cheap "painted" look.
static func vgrad(ci: CanvasItem, pts: PackedVector2Array, top: Color, bottom: Color, y0 := 0.0, y1 := 360.0) -> void:
	var cols := PackedColorArray()
	for p in pts:
		cols.append(top.lerp(bottom, clampf((p.y - y0) / maxf(1.0, y1 - y0), 0.0, 1.0)))
	ci.draw_polygon(pts, cols)


## Two-bone IK. Returns the middle joint and the reachable end.
static func ik(root: Vector2, target: Vector2, l1: float, l2: float, bend: float) -> Array:
	var d := target - root
	var dist := clampf(d.length(), absf(l1 - l2) + 0.05, l1 + l2 - 0.05)
	var n := d.normalized() if d.length() > 0.001 else Vector2.DOWN
	var a := acos(clampf((l1 * l1 + dist * dist - l2 * l2) / (2.0 * l1 * dist), -1.0, 1.0))
	return [root + n.rotated(a * bend) * l1, root + n * dist]


static func circle_rect(c: Vector2, r: float, rect: Rect2) -> bool:
	return c.distance_squared_to(c.clamp(rect.position, rect.end)) <= r * r


static func seg_circle(a: Vector2, b: Vector2, c: Vector2, r: float) -> bool:
	return Geometry2D.get_closest_point_to_segment(c, a, b).distance_squared_to(c) <= r * r


static func glow_tex() -> Texture2D:
	if _glow == null:
		var g := Gradient.new()
		g.offsets = PackedFloat32Array([0.0, 0.35, 1.0])
		g.colors = PackedColorArray([Color(1, 1, 1, 1), Color(1, 1, 1, 0.35), Color(1, 1, 1, 0)])
		_glow = GradientTexture2D.new()
		_glow.gradient = g
		_glow.fill = GradientTexture2D.FILL_RADIAL
		_glow.fill_from = Vector2(0.5, 0.5)
		_glow.fill_to = Vector2(1.0, 0.5)
		_glow.width = 128
		_glow.height = 128
	return _glow


static func additive() -> CanvasItemMaterial:
	if _add == null:
		_add = CanvasItemMaterial.new()
		_add.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
		_add.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	return _add


static func glow(parent: Node, pos: Vector2, radius: float, col: Color) -> Sprite2D:
	var s := Sprite2D.new()
	s.texture = glow_tex()
	s.material = additive()
	s.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	s.position = pos
	s.scale = Vector2.ONE * (radius / 64.0)
	s.modulate = col
	parent.add_child(s)
	return s


## A real 2D light. Only gameplay items (light mask 2) are lit by it.
static func light(parent: Node, pos: Vector2, radius: float, col: Color, energy: float) -> PointLight2D:
	var l := PointLight2D.new()
	l.texture = glow_tex()
	l.position = pos
	l.texture_scale = radius / 64.0
	l.color = col
	l.energy = energy
	l.range_item_cull_mask = 2
	parent.add_child(l)
	return l
