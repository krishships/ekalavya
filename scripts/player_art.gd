extends Node2D
## Ekalavya, drawn with ink: no sprite sheet, no pixel art.
## The figure is a skeleton of brush strokes posed from the player's state,
## so every frame is crisp at any zoom and the style matches the manga page.

const INK := Color(0.05, 0.05, 0.06, 1)
const RED := Color(0.78, 0.16, 0.12, 1)
const PAPER := Color(0.98, 0.976, 0.96, 1)

var p: CharacterBody2D
var t := 0.0


func _process(delta: float) -> void:
	t += delta
	queue_redraw()


func _draw() -> void:
	if p == null:
		return
	var st: String = p.art_state
	var phase: float = p.art_phase
	var f := float(p.facing)
	var bob := 0.0
	var lean := 0.0
	var hip := Vector2(0, -25)
	var neck := Vector2(1, -41)
	var head := Vector2(3, -49)
	var foot_a := Vector2(-6, 0)
	var foot_b := Vector2(7, 0)
	var knee_a := Vector2(-4, -13)
	var knee_b := Vector2(5, -13)
	var hand_f := Vector2(6, -30)
	var hand_b := Vector2(-4, -31)
	var elbow_f := Vector2(4, -35)
	var elbow_b := Vector2(-2, -35)
	var bow := false
	var slide := false

	match st:
		"idle":
			bob = sin(t * 2.2) * 1.2
			hand_f = Vector2(7, -29 + bob)
			hand_b = Vector2(-5, -30 + bob)
			bow = true
		"run":
			var s := sin(phase)
			var c := cos(phase)
			bob = absf(s) * 2.0
			lean = 0.10
			hip = Vector2(0, -25 - bob)
			neck = Vector2(2, -41 - bob)
			head = Vector2(4, -49 - bob)
			foot_a = Vector2(-9 * s, -maxf(0.0, c) * 6.0)
			foot_b = Vector2(9 * s, -maxf(0.0, -c) * 6.0)
			knee_a = Vector2(-5 * s - 2, -13 - bob)
			knee_b = Vector2(5 * s + 2, -13 - bob)
			elbow_f = Vector2(4 + 3 * s, -35 - bob)
			hand_f = Vector2(8 + 5 * s, -30 - bob)
			elbow_b = Vector2(-3 - 3 * s, -35 - bob)
			hand_b = Vector2(-6 - 5 * s, -30 - bob)
			bow = true
		"jump":
			hip = Vector2(0, -26)
			neck = Vector2(2, -42)
			head = Vector2(4, -50)
			knee_a = Vector2(-7, -16)
			foot_a = Vector2(-4, -6)
			knee_b = Vector2(7, -18)
			foot_b = Vector2(9, -9)
			elbow_f = Vector2(6, -37)
			hand_f = Vector2(9, -44)
			elbow_b = Vector2(-4, -36)
			hand_b = Vector2(-7, -42)
			bow = true
		"fall":
			hip = Vector2(0, -25)
			neck = Vector2(1, -41)
			head = Vector2(2, -49)
			knee_a = Vector2(-8, -15)
			foot_a = Vector2(-11, -3)
			knee_b = Vector2(8, -16)
			foot_b = Vector2(11, -4)
			elbow_f = Vector2(7, -35)
			hand_f = Vector2(11, -33)
			elbow_b = Vector2(-6, -35)
			hand_b = Vector2(-10, -33)
			bow = true
		"wall":
			hip = Vector2(-2, -25)
			neck = Vector2(-1, -41)
			head = Vector2(1, -49)
			knee_a = Vector2(-6, -14)
			foot_a = Vector2(-3, -4)
			knee_b = Vector2(4, -15)
			foot_b = Vector2(3, -5)
			elbow_f = Vector2(8, -40)
			hand_f = Vector2(13, -46)
			elbow_b = Vector2(-5, -36)
			hand_b = Vector2(-6, -30)
			bow = true
		"dash":
			lean = 0.5
			hip = Vector2(-1, -22)
			neck = Vector2(8, -33)
			head = Vector2(14, -38)
			knee_a = Vector2(-6, -14)
			foot_a = Vector2(-13, -7)
			knee_b = Vector2(4, -14)
			foot_b = Vector2(1, -6)
			elbow_f = Vector2(10, -28)
			hand_f = Vector2(16, -26)
			elbow_b = Vector2(2, -27)
			hand_b = Vector2(-6, -24)
		"slide":
			slide = true
		"shoot":
			bob = 0.0
			bow = true
			hand_b = Vector2(-8, -36)
			elbow_b = Vector2(-3, -37)

	# the figure is mirrored by scaling x
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(f, 1))

	if slide:
		_draw_slide()
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		return

	# ground shadow
	draw_arc(Vector2(0, 0), 11.0, PI, TAU, 12, Color(0.05, 0.05, 0.06, 0.18), 2.0)

	# legs
	_limb(hip, knee_a, foot_a, 5.0)
	_limb(hip, knee_b, foot_b, 5.0)
	# torso
	_limb(hip, neck, neck, 8.0)
	# arms
	_limb(neck, elbow_b, hand_b, 4.0)
	_limb(neck, elbow_f, hand_f, 4.0)
	# head
	draw_circle(head, 7.0, INK)
	# the topknot: a Nishada archer's hair
	draw_circle(head + Vector2(-1, -8), 3.0, INK)
	# red sash at the waist, the only colour on him
	draw_line(hip + Vector2(-6, 1), hip + Vector2(6, 1), RED, 2.5, true)
	if lean != 0.0:
		draw_line(hip + Vector2(-8, 2), hip + Vector2(-13, 8), RED, 2.0, true)

	if bow and not slide:
		_draw_bow(hand_f)

	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _limb(a: Vector2, b: Vector2, c: Vector2, w: float) -> void:
	draw_line(a, b, INK, w, true)
	draw_line(b, c, INK, w * 0.9, true)
	draw_circle(b, w * 0.5, INK)


func _draw_bow(at: Vector2) -> void:
	# a simple recurve: an arc, a string and the drawn arrow
	draw_arc(at + Vector2(4, 0), 11.0, -1.15, 1.15, 14, INK, 2.4, true)
	draw_line(at + Vector2(9, -10), at + Vector2(9, 10), Color(0.1, 0.1, 0.12, 0.85), 1.2, true)


func _draw_slide() -> void:
	# low, stretched body: a smear of ink along the floor
	draw_line(Vector2(-14, -8), Vector2(10, -9), INK, 9.0, true)
	draw_circle(Vector2(15, -11), 6.5, INK)
	draw_circle(Vector2(14, -18), 2.6, INK)
	draw_line(Vector2(-4, -6), Vector2(-16, -2), INK, 4.0, true)
	draw_line(Vector2(2, -6), Vector2(-8, -1), INK, 4.0, true)
	draw_line(Vector2(10, -13), Vector2(18, -18), INK, 3.5, true)
	draw_line(Vector2(-12, -12), Vector2(-2, -13), RED, 2.2, true)
	# dust kicked up behind the slide
	for i in 3:
		var a := 0.35 - float(i) * 0.09
		draw_line(Vector2(-18 - i * 5, -4 - i * 2), Vector2(-26 - i * 5, -8 - i * 3),
			Color(0.05, 0.05, 0.06, a), 1.5, true)
