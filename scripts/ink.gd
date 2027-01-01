class_name Ink
## Shared ink-drawing helpers. Every figure in the game is a filled brush shape,
## never a line drawing, so the style holds at any size.

const INK := Color(0.05, 0.05, 0.06, 1)
const RED := Color(0.78, 0.16, 0.12, 1)
const PAPER := Color(0.98, 0.976, 0.96, 1)


## A tapered brush stroke from a to b: wide at a, narrow at b.
static func taper(a: Vector2, b: Vector2, wa: float, wb: float) -> PackedVector2Array:
	var d := b - a
	if d.length() < 0.001:
		d = Vector2(0.001, 0)
	var n := Vector2(-d.y, d.x).normalized()
	return PackedVector2Array([
		a + n * wa * 0.5, b + n * wb * 0.5, b - n * wb * 0.5, a - n * wa * 0.5])


## A filled ellipse.
static func ellipse(c: Vector2, rx: float, ry: float, seg: int = 18) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for i in seg:
		var a := TAU * float(i) / float(seg)
		pts.append(c + Vector2(cos(a) * rx, sin(a) * ry))
	return pts


## A rounded brush stroke drawn straight onto a canvas item.
static func stroke(ci: CanvasItem, a: Vector2, b: Vector2, wa: float, wb: float, col: Color = INK) -> void:
	ci.draw_colored_polygon(taper(a, b, wa, wb), col)
	ci.draw_circle(a, wa * 0.5, col)
	ci.draw_circle(b, wb * 0.5, col)


## A limb: two tapered strokes with a joint.
static func limb(ci: CanvasItem, a: Vector2, b: Vector2, c: Vector2, w0: float, w1: float, col: Color = INK) -> void:
	stroke(ci, a, b, w0, w1, col)
	stroke(ci, b, c, w1, w1 * 0.8, col)
	ci.draw_circle(b, w1 * 0.5, col)


## The bow: a recurve arc plus its string. `s` is the size.
static func bow(ci: CanvasItem, at: Vector2, s: float, col: Color = INK) -> void:
	ci.draw_arc(at, s, -1.15, 1.15, 16, col, maxf(2.0, s * 0.20), true)
	ci.draw_line(at + Vector2(s * 0.92, -s * 0.92), at + Vector2(s * 0.92, s * 0.92),
		Color(col.r, col.g, col.b, 0.75), maxf(1.0, s * 0.10), true)


## A standing person made of brush shapes: head, topknot, torso, dhoti, limbs.
## `h` is the full height, `cx`/`base` the feet centre.
static func person(ci: CanvasItem, cx: float, base: float, h: float, col: Color = INK,
		arm_up: bool = false, bow_hand: bool = false) -> void:
	var head_r := h * 0.095
	var head := Vector2(cx, base - h * 0.86)
	var neck := Vector2(cx, base - h * 0.74)
	var hip := Vector2(cx, base - h * 0.46)
	# torso
	ci.draw_colored_polygon(taper(neck, hip, h * 0.17, h * 0.13), col)
	# dhoti
	ci.draw_colored_polygon(PackedVector2Array([
		hip + Vector2(-h * 0.09, -h * 0.02), hip + Vector2(h * 0.09, -h * 0.02),
		hip + Vector2(h * 0.13, h * 0.14), hip + Vector2(-h * 0.13, h * 0.14)]), col)
	# legs
	stroke(ci, hip + Vector2(-h * 0.04, h * 0.08), Vector2(cx - h * 0.07, base), h * 0.075, h * 0.05, col)
	stroke(ci, hip + Vector2(h * 0.04, h * 0.08), Vector2(cx + h * 0.07, base), h * 0.075, h * 0.05, col)
	# arms
	stroke(ci, neck + Vector2(-h * 0.06, h * 0.02), Vector2(cx - h * 0.15, base - h * 0.50), h * 0.055, h * 0.04, col)
	if arm_up:
		stroke(ci, neck + Vector2(h * 0.06, h * 0.02), Vector2(cx + h * 0.20, base - h * 0.90), h * 0.055, h * 0.04, col)
	else:
		stroke(ci, neck + Vector2(h * 0.06, h * 0.02), Vector2(cx + h * 0.15, base - h * 0.50), h * 0.055, h * 0.04, col)
	# head and topknot
	ci.draw_colored_polygon(ellipse(head, head_r, head_r * 1.08), col)
	ci.draw_circle(head + Vector2(-head_r * 0.15, -head_r * 1.25), head_r * 0.42, col)
	if bow_hand:
		bow(ci, Vector2(cx + h * 0.22, base - h * 0.62), h * 0.13, col)


## A sumi-e tree: one trunk stroke and two canopy washes.
static func tree(ci: CanvasItem, x: float, base_y: float, h: float, a: float = 0.12) -> void:
	ci.draw_line(Vector2(x, base_y), Vector2(x + 2.0, base_y - h * 0.62), Color(0.05, 0.05, 0.06, a * 1.6), h * 0.075, true)
	ci.draw_colored_polygon(ellipse(Vector2(x + 2.0, base_y - h * 0.78), h * 0.26, h * 0.20), Color(0.05, 0.05, 0.06, a))
	ci.draw_colored_polygon(ellipse(Vector2(x - h * 0.17, base_y - h * 0.64), h * 0.18, h * 0.14), Color(0.05, 0.05, 0.06, a * 0.8))
	ci.draw_colored_polygon(ellipse(Vector2(x + h * 0.21, base_y - h * 0.60), h * 0.16, h * 0.12), Color(0.05, 0.05, 0.06, a * 0.8))


## A hill: a soft wash dome.
static func hill(ci: CanvasItem, cx: float, base_y: float, w: float, h: float, col: Color) -> void:
	var pts := PackedVector2Array()
	pts.append(Vector2(cx - w * 0.5, base_y))
	for i in 13:
		var t := float(i) / 12.0
		var px := cx - w * 0.5 + w * t
		var py := base_y - h * sin(t * PI) * (0.72 + 0.28 * sin(t * 9.0))
		pts.append(Vector2(px, py))
	pts.append(Vector2(cx + w * 0.5, base_y))
	ci.draw_colored_polygon(pts, col)


## Halftone: one tiled texture instead of thousands of circles.
static var _ht: ImageTexture

static func halftone() -> Texture2D:
	if _ht == null:
		var s := 14
		var img := Image.create(s, s, false, Image.FORMAT_RGBA8)
		img.fill(Color(0, 0, 0, 0))
		var c := float(s) * 0.5
		for y in s:
			for x in s:
				var d := Vector2(float(x) + 0.5 - c, float(y) + 0.5 - c).length()
				if d <= 1.9:
					img.set_pixel(x, y, Color(0.06, 0.06, 0.08, 0.16))
		_ht = ImageTexture.create_from_image(img)
	return _ht
