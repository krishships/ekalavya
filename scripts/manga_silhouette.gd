extends Control
class_name MangaSilhouette
## Primitive ink drawings used as placeholder art.
## Every figure is a silhouette so the game can ship panels before the
## character art exists, and so the "glimpse" style stays consistent.
##
## Each figure declares its own bounding box, and _draw fits that box inside
## the panel, so no figure ever spills over a panel border.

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
	var box: Vector2 = _bbox(figure)
	var sc: float = minf(sz.x * 0.56 / box.x, sz.y * 0.70 / box.y)
	match figure:
		Figure.BOY_WITH_BOW:
			_draw_boy(sz, sc)
		Figure.BOW_ONLY:
			_draw_bow(sz, sc)
		Figure.BIRD_ON_BOULDER:
			_draw_bird(sz, sc)
		Figure.HAND:
			_draw_hand(sz, sc)
		Figure.GATE:
			_draw_gate(sz, sc)
		Figure.CROWD:
			_draw_crowd(sz, sc)


func _bbox(f: Figure) -> Vector2:
	match f:
		Figure.BOY_WITH_BOW:
			return Vector2(234, 213)
		Figure.BOW_ONLY:
			return Vector2(126, 170)
		Figure.BIRD_ON_BOULDER:
			return Vector2(300, 196)
		Figure.HAND:
			return Vector2(88, 186)
		Figure.GATE:
			return Vector2(460, 360)
		Figure.CROWD:
			return Vector2(332, 202)
	return Vector2(300, 300)


func _draw_boy(sz: Vector2, sc: float) -> void:
	# figure spans x -36..198 and y -63..150 around its own origin
	var o: Vector2 = sz * 0.5 + Vector2(-81, -44) * sc
	var shoulder: Vector2 = o + Vector2(0, -70) * sc
	var hip: Vector2 = o + Vector2(0, 20) * sc
	draw_line(hip, o + Vector2(-30, 150) * sc, ink, 17 * sc, true)
	draw_line(hip, o + Vector2(28, 150) * sc, ink, 17 * sc, true)
	draw_colored_polygon(PackedVector2Array([
		shoulder + Vector2(-36, 0) * sc,
		shoulder + Vector2(36, 0) * sc,
		hip + Vector2(21, 0) * sc,
		hip + Vector2(-21, 0) * sc,
	]), ink)
	draw_circle(shoulder + Vector2(0, -36) * sc, 27 * sc, ink)
	var hand: Vector2 = shoulder + Vector2(72, 6) * sc
	draw_line(shoulder + Vector2(22, 2) * sc, hand, ink, 13 * sc, true)
	_draw_bow_shape(hand + Vector2(34, 0) * sc, sc * 0.95)


func _draw_bow(sz: Vector2, sc: float) -> void:
	_draw_bow_shape(sz * 0.5 + Vector2(29, 0) * sc, sc)


func _draw_bow_shape(centre: Vector2, sc: float) -> void:
	var radius: float = 92.0 * sc
	var a0: float = -PI * 0.62
	var a1: float = PI * 0.62
	draw_arc(centre, radius, a0, a1, 40, ink, 7 * sc, true)
	var top: Vector2 = centre + Vector2(cos(a0), sin(a0)) * radius
	var bottom: Vector2 = centre + Vector2(cos(a1), sin(a1)) * radius
	draw_line(top, bottom, ink, 2.5 * sc, true)


func _draw_bird(sz: Vector2, sc: float) -> void:
	var o: Vector2 = sz * 0.5 + Vector2(0, -12) * sc
	draw_colored_polygon(PackedVector2Array([
		o + Vector2(-150, 110) * sc,
		o + Vector2(-60, -10) * sc,
		o + Vector2(40, -6) * sc,
		o + Vector2(150, 110) * sc,
	]), ink)
	var bird: Vector2 = o + Vector2(0, -70) * sc
	draw_circle(bird, 16 * sc, ink)
	draw_colored_polygon(PackedVector2Array([
		bird + Vector2(-6, -8) * sc,
		bird + Vector2(34, -2) * sc,
		bird + Vector2(-6, 6) * sc,
	]), ink)
	draw_line(bird + Vector2(-8, 6) * sc, bird + Vector2(-26, 26) * sc, ink, 5 * sc, true)
	draw_line(bird + Vector2(8, 6) * sc, bird + Vector2(24, 26) * sc, ink, 5 * sc, true)


func _draw_hand(sz: Vector2, sc: float) -> void:
	var o: Vector2 = sz * 0.5 + Vector2(-2, -9) * sc
	# palm
	draw_colored_polygon(PackedVector2Array([
		o + Vector2(-42, 66) * sc,
		o + Vector2(-36, -18) * sc,
		o + Vector2(36, -18) * sc,
		o + Vector2(42, 66) * sc,
	]), ink)
	# four fingers, with gaps between them
	for i in 4:
		var x: float = (-27.0 + i * 18.0) * sc
		var finger: float = (68.0 - absf(i - 1.5) * 9.0) * sc
		draw_line(o + Vector2(x, -16) * sc, o + Vector2(x, -16) * sc - Vector2(0, finger), ink, 13 * sc, true)
	# wrist
	draw_rect(Rect2(o + Vector2(-28, 58) * sc, Vector2(56, 44) * sc), ink)
	# the thumb is gone: a flat cut on the right edge of the palm
	draw_line(o + Vector2(30, 4) * sc, o + Vector2(46, 0) * sc, Color(1, 1, 1, 1), 5 * sc, true)


func _draw_gate(sz: Vector2, sc: float) -> void:
	var o: Vector2 = sz * 0.5 + Vector2(0, -10) * sc
	draw_rect(Rect2(o + Vector2(-170, -140) * sc, Vector2(340, 300) * sc), ink)
	draw_rect(Rect2(o + Vector2(-92, -60) * sc, Vector2(184, 220) * sc), Color(1, 1, 1, 1))
	draw_rect(Rect2(o + Vector2(-230, -170) * sc, Vector2(460, 34) * sc), ink)


func _draw_crowd(sz: Vector2, sc: float) -> void:
	var o: Vector2 = sz * 0.5 + Vector2(0, -33) * sc
	for i in 6:
		var x: float = (-150.0 + i * 60.0) * sc
		var h: float = (70.0 + (i % 3) * 14.0) * sc
		draw_circle(o + Vector2(x, 30) * sc - Vector2(0, h), 15 * sc, ink)
		draw_rect(Rect2(o + Vector2(x - 16, 34) * sc - Vector2(0, h), Vector2(32, h)), ink)
