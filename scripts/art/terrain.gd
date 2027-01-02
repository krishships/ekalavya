extends Node2D
## The playable stone: floor, ledges, pillars, the bow seal, exit markers and
## oil lamps. Painted to match the exact collision rectangles.

const Kit := preload("res://scripts/art/kit.gd")

class Lamps extends Node2D:
	var spots: Array = []
	var glows: Array = []
	var col := Color.ORANGE
	var t := 0.0
	func build() -> void:
		for p in spots:
			glows.append([Kit.glow(self, p + Vector2(0, -8), 26.0, Color(col, 0.55)),
				Kit.light(self, p + Vector2(0, -8), 95.0, col, 0.7)])
	func _process(delta: float) -> void:
		t += delta
		for i in glows.size():
			var f := 1.0 + sin(t * 11.0 + i * 2.0) * 0.07 + sin(t * 27.0 + i) * 0.04
			glows[i][0].scale = Vector2.ONE * (26.0 / 64.0) * f
			glows[i][1].energy = 0.7 * f
		queue_redraw()
	func _draw() -> void:
		for i in spots.size():
			var p: Vector2 = spots[i]
			draw_colored_polygon(PackedVector2Array([p + Vector2(-6, -4), p + Vector2(6, -4), p + Vector2(3, 0), p + Vector2(-3, 0)]), Color("7a3b1e"))
			var s := sin(t * 13.0 + i) * 1.2
			draw_colored_polygon(PackedVector2Array([p + Vector2(-2.5, -5), p + Vector2(s, -13), p + Vector2(2.5, -5)]), col)
			draw_circle(p + Vector2(0, -6), 1.8, Color(1, 0.96, 0.8))

class Markers extends Node2D:
	var kind := "none"
	var drop := Rect2()
	var col := Color.ORANGE
	var t := 0.0
	var sealed := false
	func _process(delta: float) -> void:
		t += delta
		queue_redraw()
	func _draw() -> void:
		var pulse := sin(t * 4.0) * 3.0
		if sealed:
			for i in 5:
				var x := drop.position.x + 60.0 + i * 26.0
				draw_arc(Vector2(x, 322), 7.0, t + i, t + i + 4.5, 10, Color(col, 0.8), 1.6, true)
			return
		for i in 3:
			var a := 0.9 - i * 0.28
			var c := Color(col, a)
			var pts: PackedVector2Array
			if kind == "left":
				var x := 14.0 + i * 11.0 - pulse
				pts = PackedVector2Array([Vector2(x + 8, 284), Vector2(x, 294), Vector2(x + 8, 304)])
			elif kind == "right":
				var x := 626.0 - i * 11.0 + pulse
				pts = PackedVector2Array([Vector2(x - 8, 284), Vector2(x, 294), Vector2(x - 8, 304)])
			elif kind == "down":
				var x := clampf(drop.position.x + drop.size.x * 0.5, 40.0, 600.0)
				var y := 300.0 + i * 10.0 + pulse
				pts = PackedVector2Array([Vector2(x - 10, y), Vector2(x, y + 8), Vector2(x + 10, y)])
			else:
				return
			draw_polyline(pts, c, 2.6, true)

var pal: Dictionary
var solids: Array = []
var ice := false
var seed_n := 0
var markers: Markers


func build(p: Dictionary, solid_list: Array, is_ice: bool, exit_kind: String, drop: Rect2, s: int) -> void:
	pal = p
	solids = solid_list
	ice = is_ice
	seed_n = s
	light_mask = 2
	for c in get_children():
		c.queue_free()

	var lamps := Lamps.new()
	lamps.col = pal["accent"]
	var n := 0
	for so in solids:
		var r: Rect2 = so["rect"]
		if so["one_way"] and n % 2 == 0 and lamps.spots.size() < 3:
			lamps.spots.append(Vector2(r.position.x + 10.0, r.position.y))
		if so["one_way"]:
			n += 1
	lamps.build()
	lamps.light_mask = 2
	add_child(lamps)

	markers = Markers.new()
	markers.kind = exit_kind
	markers.drop = drop
	markers.col = pal["accent"]
	add_child(markers)
	queue_redraw()


func _draw() -> void:
	var r := RandomNumberGenerator.new()
	r.seed = seed_n * 31 + 5
	var stone: Color = (pal["near"] as Color).lerp(pal["far"], 0.22)
	var line: Color = (pal["near"] as Color).darkened(0.6)
	var rim: Color = pal["rim"]
	for so in solids:
		var rc: Rect2 = so["rect"]
		if so.get("seal", false):
			continue
		var x0 := rc.position.x
		var x1 := rc.end.x
		var y := rc.position.y
		var floor_piece: bool = rc.size.y >= 28.0 and y >= 319.0
		var depth := 60.0 if floor_piece else (rc.size.y if not so["one_way"] else 13.0)
		var pts := PackedVector2Array([Vector2(x0, y), Vector2(x1, y), Vector2(x1, y + depth)])
		if so["one_way"]:
			# ragged rock underside
			var x := x1 - 7.0
			while x > x0 + 7.0:
				pts.append(Vector2(x, y + depth + r.randf_range(0.0, 9.0)))
				x -= r.randf_range(7.0, 13.0)
		pts.append(Vector2(x0, y + depth))
		Kit.vgrad(self, pts, stone, line, y, y + depth + 8.0)
		draw_polyline(pts + PackedVector2Array([pts[0]]), line, 1.6, true)
		# carved blocks and a lotus band
		var bx := x0 + 14.0
		while bx < x1 - 6.0:
			draw_line(Vector2(bx, y + 5), Vector2(bx + r.randf_range(-2.0, 2.0), y + minf(depth, 26.0) - 2.0), Color(line, 0.8), 1.0)
			if not so["one_way"]:
				draw_arc(Vector2(bx + 12, y + 16), 4.0, PI, TAU, 8, Color(rim, 0.28), 1.0, true)
				draw_arc(Vector2(bx + 12, y + 16), 1.6, 0, TAU, 8, Color(rim, 0.28), 1.0, true)
			bx += r.randf_range(22.0, 34.0)
		# lit top edge, then grass or snow on it
		draw_rect(Rect2(x0, y, x1 - x0, 2.5), Color(0.85, 0.96, 1.0) if ice else rim)
		var gx := x0 + 3.0
		while gx < x1 - 3.0:
			if ice:
				Kit.oval(self, Vector2(gx, y + 1.0), r.randf_range(3.0, 7.0), 2.0, Color(0.92, 0.97, 1.0))
				gx += r.randf_range(6.0, 12.0)
			else:
				var h := r.randf_range(2.0, 7.0)
				draw_line(Vector2(gx, y + 1), Vector2(gx + r.randf_range(-3.0, 3.0), y - h), Color(rim.darkened(0.25), 0.9), 1.2, true)
				gx += r.randf_range(3.0, 9.0)
		if so["one_way"]:
			for i in 3:
				var vx := r.randf_range(x0 + 5.0, x1 - 5.0)
				var l := r.randf_range(8.0, 22.0)
				draw_line(Vector2(vx, y + depth), Vector2(vx + r.randf_range(-4.0, 4.0), y + depth + l), Color(line, 0.9), 1.2, true)
				draw_circle(Vector2(vx, y + depth + l), 1.4, Color(rim, 0.6))
