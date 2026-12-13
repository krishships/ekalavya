extends Control
class_name MangaSilhouette
## Primitive ink drawings used as placeholder art.
## Every figure is a silhouette so the game can ship panels before the
## character art exists, and so the "glimpse" style stays consistent.

enum Figure { BOY_WITH_BOW, BOW_ONLY, BIRD_ON_BOULDER, HAND, GATE, CROWD }

@export var figure: Figure = Figure.BOY_WITH_BOW:
	set(value):
		figure = value
		queue_redraw()

@export var ink: Color = Color(0.04, 0.04, 0.05, 1.0)


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	resized.connect(queue_redraw)
	queue_redraw()


func _draw() -> void:
	var sz: Vector2 = size
	if sz.x < 8.0 or sz.y < 8.0:
		return
	match figure:
		Figure.BOY_WITH_BOW:
			_draw_boy(sz * Vector2(0.45, 0.5), sz.y / 400.0)
		Figure.BOW_ONLY:
			_draw_bow(sz * 0.5, sz.y / 400.0)
		Figure.BIRD_ON_BOULDER:
			_draw_bird(sz * 0.5, sz.y / 400.0)
		Figure.HAND:
			_draw_hand(sz * 0.5, sz.y / 400.0)
		Figure.GATE:
			_draw_gate(sz * 0.5, sz.y / 400.0)
		Figure.CROWD:
			_draw_crowd(sz * 0.5, sz.y / 400.0)


func _draw_boy(origin: Vector2, sc: float) -> void:
	var shoulder: Vector2 = origin + Vector2(0, -70) * sc
	var hip: Vector2 = origin + Vector2(0, 20) * sc
	draw_line(hip, origin + Vector2(-30, 150) * sc, ink, 17 * sc, true)
	draw_line(hip, origin + Vector2(28, 150) * sc, ink, 17 * sc, true)
	var torso := PackedVector2Array([
		shoulder + Vector2(-36, 0) * sc,
		shoulder + Vector2(36, 0) * sc,
		hip + Vector2(21, 0) * sc,
		hip + Vector2(-21, 0) * sc,
	])
	draw_colored_polygon(torso, ink)
	draw_circle(shoulder + Vector2(0, -36) * sc, 27 * sc, ink)
	var hand: Vector2 = shoulder + Vector2(72, 6) * sc
	draw_line(shoulder + Vector2(22, 2) * sc, hand, ink, 13 * sc, true)
	_draw_bow(hand + Vector2(34, 0) * sc, sc * 0.95)


func _draw_bow(centre: Vector2, sc: float) -> void:
	var radius: float = 92.0 * sc
	var a0: float = -PI * 0.62
	var a1: float = PI * 0.62
	draw_arc(centre, radius, a0, a1, 40, ink, 7 * sc, true)
	var top: Vector2 = centre + Vector2(cos(a0), sin(a0)) * radius
	var bottom: Vector2 = centre + Vector2(cos(a1), sin(a1)) * radius
	draw_line(top, bottom, ink, 2.5 * sc, true)


func _draw_bird(centre: Vector2, sc: float) -> void:
	var rock := PackedVector2Array([
		centre + Vector2(-150, 110) * sc,
		centre + Vector2(-60, -10) * sc,
		centre + Vector2(40, -6) * sc,
		centre + Vector2(150, 110) * sc,
	])
	draw_colored_polygon(rock, ink)
	var bird: Vector2 = centre + Vector2(0, -70) * sc
	draw_circle(bird, 16 * sc, ink)
	draw_colored_polygon(PackedVector2Array([
		bird + Vector2(-6, -8) * sc,
		bird + Vector2(34, -2) * sc,
		bird + Vector2(-6, 6) * sc,
	]), ink)
	draw_line(bird + Vector2(-8, 6) * sc, bird + Vector2(-26, 26) * sc, ink, 5 * sc, true)
	draw_line(bird + Vector2(8, 6) * sc, bird + Vector2(24, 26) * sc, ink, 5 * sc, true)


func _draw_hand(centre: Vector2, sc: float) -> void:
	draw_colored_polygon(PackedVector2Array([
		centre + Vector2(-46, 90) * sc,
		centre + Vector2(-30, -10) * sc,
		centre + Vector2(30, -10) * sc,
		centre + Vector2(46, 90) * sc,
	]), ink)
	for i in 4:
		var x: float = (-27.0 + i * 18.0) * sc
		draw_line(centre + Vector2(x, -10) * sc, centre + Vector2(x, -78) * sc, ink, 15 * sc, true)
	# the thumb: present, then missing. This figure is the missing one.
	draw_line(centre + Vector2(34, 6) * sc, centre + Vector2(66, -24) * sc, ink, 15 * sc, true)


func _draw_gate(centre: Vector2, sc: float) -> void:
	draw_rect(Rect2(centre + Vector2(-170, -140) * sc, Vector2(340, 300) * sc), ink)
	draw_rect(Rect2(centre + Vector2(-92, -60) * sc, Vector2(184, 220) * sc), Color(1, 1, 1, 1))
	draw_rect(Rect2(centre + Vector2(-230, -170) * sc, Vector2(460, 34) * sc), ink)


func _draw_crowd(centre: Vector2, sc: float) -> void:
	for i in 6:
		var x: float = (-150.0 + i * 60.0) * sc
		var h: float = (70.0 + (i % 3) * 14.0) * sc
		draw_circle(centre + Vector2(x, 30 - h) * sc, 15 * sc, ink)
		draw_rect(Rect2(centre + Vector2(x - 16, 34 - h) * sc, Vector2(32, h) * sc), ink)
