extends Node2D
## Ekalavya, drawn in ink: a solid silhouette built from brush shapes, posed
## from the player's state. No sprite sheet, no pixel art.

const INK := Color(0.05, 0.05, 0.06, 1)
const RED := Color(0.78, 0.16, 0.12, 1)

var p: CharacterBody2D
var _tex: Texture2D
var _grain: Texture2D
var _tex_ready := false
var t := 0.0


func _tex_poly(pts: PackedVector2Array) -> void:
	if _grain == null:
		draw_colored_polygon(pts, INK)
		return
	var uvs := PackedVector2Array()
	var cols := PackedColorArray()
	for q in pts:
		uvs.append(Vector2(q.x + 40.0, q.y + 70.0) / 64.0)
		cols.append(INK)
	draw_polygon(pts, cols, uvs, _grain)


func _process(delta: float) -> void:
	t += delta
	if not _tex_ready:
		_tex_ready = true
		if ResourceLoader.exists("res://assets/textures/brush_stroke_01.png"):
			_tex = load("res://assets/textures/brush_stroke_01.png")
		if ResourceLoader.exists("res://assets/textures/paper_grain.png"):
			_grain = load("res://assets/textures/paper_grain.png")
	queue_redraw()


func _draw() -> void:
	if p == null:
		return
	var st: String = p.art_state
	var ph: float = p.art_phase
	# landing squash: wider and shorter for a moment after a heavy landing
	var sq: float = p.squash
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(float(p.facing) * (1.0 + sq * 0.6), 1.0 - sq))

	if st == "slide":
		_slide()
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		return
	if st == "dash":
		_dash()
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		return

	# default standing pose
	var hip := Vector2(0, -24)
	var neck := Vector2(1, -40)
	var head := Vector2(3, -48)
	var knee_a := Vector2(-5, -13)
	var knee_b := Vector2(5, -13)
	var foot_a := Vector2(-6, 0)
	var foot_b := Vector2(7, 0)
	var elbow_f := Vector2(5, -35)
	var hand_f := Vector2(8, -30)
	var elbow_b := Vector2(-3, -35)
	var hand_b := Vector2(-6, -31)
	var bow := true
	var lean := 0.0

	match st:
		"idle":
			var b := sin(t * 2.2) * 1.1
			head += Vector2(0, b)
			neck += Vector2(0, b * 0.8)
			hip += Vector2(0, b * 0.4)
			hand_f += Vector2(0, b)
		"run":
			var s := sin(ph)
			var c := cos(ph)
			var b := absf(s) * 1.8
			lean = 0.12
			hip = Vector2(0, -24 - b)
			neck = Vector2(2, -40 - b)
			head = Vector2(4, -48 - b)
			foot_a = Vector2(-10 * s, -maxf(0.0, c) * 6.0)
			foot_b = Vector2(10 * s, -maxf(0.0, -c) * 6.0)
			knee_a = Vector2(-5 * s - 2, -13 - b)
			knee_b = Vector2(5 * s + 2, -13 - b)
			elbow_f = Vector2(4 + 3 * s, -35 - b)
			hand_f = Vector2(8 + 5 * s, -30 - b)
			elbow_b = Vector2(-3 - 3 * s, -35 - b)
			hand_b = Vector2(-6 - 5 * s, -30 - b)
		"jump":
			hip = Vector2(0, -25)
			neck = Vector2(2, -41)
			head = Vector2(4, -49)
			knee_a = Vector2(-7, -16)
			foot_a = Vector2(-4, -5)
			knee_b = Vector2(7, -18)
			foot_b = Vector2(9, -8)
			elbow_f = Vector2(6, -37)
			hand_f = Vector2(9, -44)
			elbow_b = Vector2(-4, -36)
			hand_b = Vector2(-7, -42)
		"fall":
			hip = Vector2(0, -24)
			neck = Vector2(1, -40)
			head = Vector2(2, -48)
			knee_a = Vector2(-8, -15)
			foot_a = Vector2(-11, -3)
			knee_b = Vector2(8, -16)
			foot_b = Vector2(11, -4)
			elbow_f = Vector2(7, -35)
			hand_f = Vector2(11, -33)
			elbow_b = Vector2(-6, -35)
			hand_b = Vector2(-10, -33)
		"wall":
			hip = Vector2(-2, -24)
			neck = Vector2(-1, -40)
			head = Vector2(1, -48)
			knee_a = Vector2(-6, -14)
			foot_a = Vector2(-3, -4)
			knee_b = Vector2(4, -15)
			foot_b = Vector2(3, -5)
			elbow_f = Vector2(8, -40)
			hand_f = Vector2(13, -46)
			elbow_b = Vector2(-5, -36)
			hand_b = Vector2(-6, -30)
		"shoot":
			hand_b = Vector2(-9, -37)
			elbow_b = Vector2(-4, -38)

	# ground shadow
	draw_colored_polygon(Ink.ellipse(Vector2(0, -1), 12.0, 2.5), Color(0.05, 0.05, 0.06, 0.16))

	# far arm, then legs, torso, near arm, head
	Ink.limb(self, neck, elbow_b, hand_b, 5.0, 4.0, Color(0.05, 0.05, 0.06, 0.58))
	Ink.limb(self, hip, knee_a, foot_a, 8.0, 5.0)
	Ink.limb(self, hip, knee_b, foot_b, 8.0, 5.0, Color(0.05, 0.05, 0.06, 0.58))
	# torso: chest to hip, plus the dhoti skirt — filled with the paper grain
	# so the ink has texture inside it, not a flat black shape
	Ink.stroke(self, neck, hip, 13.0, 11.0)
	_tex_poly(PackedVector2Array([
		hip + Vector2(-6, -1), hip + Vector2(6, -1),
		hip + Vector2(9, 9), hip + Vector2(-9, 9)]))
	Ink.limb(self, neck, elbow_f, hand_f, 5.0, 4.0)
	# head + topknot
	_tex_poly(Ink.ellipse(head, 6.8, 7.4))
	draw_circle(head + Vector2(-1.5, -8.5), 3.0, INK)
	# a thin paper-white rim light on the leading edge, so the black shape reads
	draw_arc(head, 6.2, -2.3, -0.4, 10, Color(0.98, 0.976, 0.96, 0.85), 1.6, true)
	draw_line(neck + Vector2(4.5, 2), hip + Vector2(3.5, 0), Color(0.98, 0.976, 0.96, 0.35), 1.4, true)

	# red sash at the waist
	draw_line(hip + Vector2(-6, 1), hip + Vector2(6, 1), RED, 2.4, true)
	if lean > 0.0:
		draw_line(hip + Vector2(-7, 2), hip + Vector2(-12, 9), RED, 2.0, true)

	if bow:
		Ink.bow(self, hand_f + Vector2(2, 0), 11.0)

	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _dash() -> void:
	# a stretched smear: the body flat, trailing ink
	Ink.stroke(self, Vector2(-16, -16), Vector2(10, -20), 11.0, 9.0)
	draw_colored_polygon(Ink.ellipse(Vector2(15, -22), 7.0, 6.4), INK)
	draw_circle(Vector2(13, -30), 3.0, INK)
	Ink.stroke(self, Vector2(-8, -12), Vector2(-20, -8), 6.0, 4.0)
	Ink.stroke(self, Vector2(2, -13), Vector2(-12, -6), 6.0, 4.0)
	Ink.stroke(self, Vector2(10, -26), Vector2(20, -30), 5.0, 3.0)
	draw_line(Vector2(-12, -20), Vector2(-2, -21), RED, 2.2, true)
	for i in 4:
		var a := 0.30 - float(i) * 0.06
		draw_line(Vector2(-22 - i * 6, -18 - i * 2), Vector2(-34 - i * 6, -18 - i * 2),
			Color(0.05, 0.05, 0.06, a), 1.6, true)


func _slide() -> void:
	Ink.stroke(self, Vector2(-16, -9), Vector2(8, -10), 11.0, 9.0)
	draw_colored_polygon(Ink.ellipse(Vector2(15, -12), 7.0, 6.4), INK)
	draw_circle(Vector2(13, -20), 3.0, INK)
	Ink.stroke(self, Vector2(-4, -7), Vector2(-18, -2), 5.0, 3.0)
	Ink.stroke(self, Vector2(2, -7), Vector2(-8, -1), 5.0, 3.0)
	Ink.stroke(self, Vector2(10, -14), Vector2(20, -20), 4.0, 3.0)
	draw_line(Vector2(-13, -13), Vector2(-2, -14), RED, 2.2, true)
	for i in 3:
		var a := 0.30 - float(i) * 0.08
		draw_line(Vector2(-20 - i * 5, -4 - i * 2), Vector2(-28 - i * 5, -8 - i * 3),
			Color(0.05, 0.05, 0.06, a), 1.5, true)
