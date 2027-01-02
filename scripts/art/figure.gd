extends RefCounted
## A jointed, hand-drawn human. Used by the hero, the shadow archers and the
## cutscenes: only the "look" changes. Joints are local, facing right, feet at 0.

const Kit := preload("res://scripts/art/kit.gd")

const LINE := Color("120a12")

static func look(over: Dictionary = {}) -> Dictionary:
	var d := {
		"skin": Color("8a5236"), "skin2": Color("643623"), "cloth": Color("c07a2c"),
		"cloth2": Color("6b3a22"), "hair": Color("140c10"), "sash": Color("d8321f"),
		"rim": Color("ffc27a"), "line": LINE, "beard": Color(0, 0, 0, 0),
		"quiver": true, "hood": false, "robe": false, "feather": true, "eye": Color("fff6e0"),
	}
	d.merge(over, true)
	return d


## A neutral standing pose, used as the base for every animation.
static func stand() -> Dictionary:
	return {
		"hip": Vector2(0, -26), "chest": Vector2(1, -39), "head": Vector2(3, -50),
		"el_f": Vector2(7, -31), "ha_f": Vector2(11, -24),
		"el_b": Vector2(-5, -31), "ha_b": Vector2(-5, -22),
		"kn_f": Vector2(5, -13), "ft_f": Vector2(7, 0),
		"kn_b": Vector2(-3, -13), "ft_b": Vector2(-6, 0),
	}


## Solve knees and elbows from hip, chest, hands and feet.
static func solve(j: Dictionary) -> void:
	var sh: Vector2 = j["chest"] + Vector2(0, -2)
	for s in ["f", "b"]:
		var leg := Kit.ik(j["hip"], j["ft_" + s], 13.5, 13.5, -1.0)
		j["kn_" + s] = leg[0]
		j["ft_" + s] = leg[1]
		var arm := Kit.ik(sh + Vector2(2.0 if s == "f" else -2.0, 0), j["ha_" + s], 10.0, 10.5, 1.0)
		j["el_" + s] = arm[0]
		j["ha_" + s] = arm[1]


## Everything behind the bow: far limbs, quiver, torso, near leg and head.
static func draw_back(ci: CanvasItem, j: Dictionary, l: Dictionary) -> void:
	var line: Color = l["line"]
	var hip: Vector2 = j["hip"]
	var chest: Vector2 = j["chest"]
	var head: Vector2 = j["head"]
	var up := (chest - hip).normalized()
	var side := Vector2(-up.y, up.x)
	var sh := chest + Vector2(0, -2)
	var skin: Color = l["skin"]
	var skin2: Color = l["skin2"]

	Kit.limb(ci, sh + Vector2(-2, 0), j["el_b"], j["ha_b"], 5.0, 4.0, 3.2, skin2, line)
	Kit.limb(ci, hip + Vector2(-2, 0), j["kn_b"], j["ft_b"], 7.5, 5.2, 3.6, skin2, line)
	Kit.capsule(ci, j["ft_b"] + Vector2(0, -1), j["ft_b"] + Vector2(4, -1), 3.4, 3.0, line)

	if l["quiver"]:
		var qa := chest + Vector2(-9, 7)
		var qb := chest + Vector2(-4, -9)
		var d := (qb - qa).normalized()
		for i in 3:
			var tip := qb + d * (7.0 + i * 1.5) + Vector2(-2.5 + i * 2.5, 0)
			ci.draw_line(qb, tip, Color("caa56a"), 1.2, true)
			ci.draw_line(tip, tip - d * 5.0 + Vector2(-2.4, 0), Color("f2e8d8"), 1.5, true)
			ci.draw_line(tip, tip - d * 5.0 + Vector2(2.4, 0), l["sash"], 1.5, true)
		Kit.capsule(ci, qa, qb, 8.4, 9.4, line)
		Kit.capsule(ci, qa, qb, 6.4, 7.4, l["cloth2"])
		ci.draw_line(qa.lerp(qb, 0.6) - d.orthogonal() * 3.2, qa.lerp(qb, 0.6) + d.orthogonal() * 3.2, l["rim"], 1.2)

	# torso: a broad chest narrowing to the waist
	var torso := PackedVector2Array([
		hip - side * 4.6, hip + up * 6.0 - side * 4.4, chest - side * 7.4, chest + up * 4.0 - side * 5.0,
		chest + up * 4.6 + side * 3.6, chest + side * 6.6, hip + up * 6.0 + side * 3.8, hip + side * 4.6])
	Kit.shape(ci, torso, skin, line)
	if l["robe"]:
		Kit.shape(ci, torso, l["cloth"], line, 1.0)
		ci.draw_line(chest + up * 4.0 + side * 2.0, hip - side * 3.0, l["sash"], 2.0, true)
	else:
		# quiver strap and a bead necklace
		ci.draw_line(chest + up * 3.0 - side * 5.0, hip + up * 4.0 + side * 3.8, l["cloth2"], 2.4, true)
		for i in 5:
			var k := i / 4.0
			ci.draw_circle(chest + up * (3.2 - sin(k * PI) * 3.0) + side * lerpf(-3.4, 3.4, k), 0.85, l["sash"] if i == 2 else Color("f2e8d8"))

	Kit.limb(ci, hip + Vector2(2, 0), j["kn_f"], j["ft_f"], 8.0, 5.6, 3.8, skin, line)
	Kit.capsule(ci, j["ft_f"] + Vector2(0, -1), j["ft_f"] + Vector2(4.5, -1), 3.8, 3.2, line)
	ci.draw_line(j["ft_f"] + Vector2(-1.5, -4), j["ft_f"] + Vector2(1.5, -4), l["cloth2"], 1.6)

	# dhoti: pleated cloth that follows both thighs
	var kf: Vector2 = hip.lerp(j["kn_f"], 0.82 if not l["robe"] else 1.7)
	var kb: Vector2 = hip.lerp(j["kn_b"], 0.82 if not l["robe"] else 1.7)
	var low := (kf + kb) * 0.5 + Vector2(0, -2)
	var left := kb if kb.x < kf.x else kf
	var right := kf if kb.x < kf.x else kb
	var skirt := Geometry2D.convex_hull(PackedVector2Array([
		hip + Vector2(-5.6, -2), hip + Vector2(5.6, -2), right + Vector2(4.6, 0), low + Vector2(0, 1.5), left + Vector2(-4.6, 0)]))
	skirt.remove_at(skirt.size() - 1)
	Kit.shape(ci, skirt, l["cloth"], line)
	for s in [-2.5, 1.0, 4.0]:
		ci.draw_line(hip + Vector2(s * 0.6, 1), low + Vector2(s * 1.7, -1), l["cloth2"], 1.1, true)
	ci.draw_line(hip + Vector2(-5.6, -2), hip + Vector2(5.6, -2), line, 5.0, true)
	ci.draw_line(hip + Vector2(-5.6, -2), hip + Vector2(5.6, -2), l["sash"], 3.0, true)

	_head(ci, chest, head, l)
	# light catching the leading edge
	var rim: Color = l["rim"]
	ci.draw_polyline(PackedVector2Array([chest + up * 3.0 + side * 4.4, chest + side * 5.8, hip + up * 6.0 + side * 3.2]), Color(rim, 0.85), 1.1, true)


static func _head(ci: CanvasItem, chest: Vector2, head: Vector2, l: Dictionary) -> void:
	var line: Color = l["line"]
	var hair: Color = l["hair"]
	Kit.capsule(ci, chest + Vector2(1, -4), head + Vector2(0, 3), 5.6, 5.0, line)
	Kit.capsule(ci, chest + Vector2(1, -4), head + Vector2(0, 3), 3.8, 3.2, l["skin2"])
	# matted hair mass behind the face
	Kit.oval(ci, head + Vector2(-2.6, -0.5), 7.4, 8.0, line)
	Kit.oval(ci, head + Vector2(-2.6, -0.5), 6.4, 7.0, hair)
	for i in 4:
		var a := head + Vector2(-6.0 + i * 0.6, -2.0 + i * 2.4)
		ci.draw_line(a, a + Vector2(-4.5 + i * 0.5, 3.0 + i), hair, 2.0, true)
	var face := PackedVector2Array([
		head + Vector2(-3.4, -5), head + Vector2(2.4, -5.6), head + Vector2(5.0, -2.4),
		head + Vector2(5.2, -0.4), head + Vector2(7.0, 1.6), head + Vector2(5.0, 2.4),
		head + Vector2(4.6, 5.0), head + Vector2(1.4, 6.6), head + Vector2(-2.6, 4.2)])
	Kit.shape(ci, face, l["skin"], line, 1.6)
	ci.draw_line(head + Vector2(1.4, -2.0), head + Vector2(4.8, -1.6), line, 1.2, true)
	ci.draw_circle(head + Vector2(3.4, -0.2), 1.0, l["eye"])
	ci.draw_circle(head + Vector2(3.7, -0.2), 0.55, line)
	ci.draw_line(head + Vector2(3.0, 3.6), head + Vector2(5.0, 3.5), line, 0.8, true)
	if (l["beard"] as Color).a > 0.0:
		var b := PackedVector2Array([head + Vector2(-2, 2), head + Vector2(5.2, 2.8), head + Vector2(6.0, 9), head + Vector2(3.0, 16), head + Vector2(-1.5, 9)])
		Kit.shape(ci, b, l["beard"], line, 1.4)
		ci.draw_line(head + Vector2(2.6, 3.4), head + Vector2(6.4, 4.6), l["beard"], 1.8, true)
	# fringe, topknot and headband
	ci.draw_colored_polygon(PackedVector2Array([head + Vector2(-5, -3), head + Vector2(-2, -8), head + Vector2(4, -6.6), head + Vector2(5.6, -3.2), head + Vector2(1, -4.4)]), hair)
	Kit.oval(ci, head + Vector2(-2.5, -9.2), 4.4, 3.8, line)
	Kit.oval(ci, head + Vector2(-2.5, -9.2), 3.4, 2.8, hair)
	if l["hood"]:
		var h := PackedVector2Array([head + Vector2(-9, 8), head + Vector2(-9.5, -5), head + Vector2(-2, -11), head + Vector2(6, -6), head + Vector2(2, -4), head + Vector2(-2, 1), head + Vector2(-1, 9)])
		Kit.shape(ci, h, l["cloth"], line, 1.6)
		return
	ci.draw_line(head + Vector2(-6.4, -3.2), head + Vector2(4.6, -4.4), l["sash"], 2.0, true)
	if l["feather"]:
		var base := head + Vector2(-5.0, -4.0)
		var tip := base + Vector2(-9, -9)
		ci.draw_line(base, tip, line, 3.6, true)
		ci.draw_line(base, tip, Color("f2e8d8"), 2.2, true)
		ci.draw_circle(tip, 1.6, l["sash"])
	ci.draw_arc(head + Vector2(-1, -1), 7.2, -2.4, -1.0, 8, Color(l["rim"], 0.9), 1.0, true)


## The near arm, drawn after the bow so the fist closes over the grip.
static func draw_front(ci: CanvasItem, j: Dictionary, l: Dictionary) -> void:
	var sh: Vector2 = j["chest"] + Vector2(2, -2)
	Kit.limb(ci, sh, j["el_f"], j["ha_f"], 5.6, 4.4, 3.6, l["skin"], l["line"])
	ci.draw_circle(j["ha_f"], 2.4, l["skin"])
	var wrist: Vector2 = (j["el_f"] as Vector2).lerp(j["ha_f"], 0.7)
	var d: Vector2 = (j["ha_f"] - j["el_f"]).normalized().orthogonal() * 2.6
	ci.draw_line(wrist - d, wrist + d, l["cloth2"], 2.4)


## A bamboo bow held at `grip`, pointing along `ang`, with the string drawn back
## `pull` pixels. `nocked` shows an arrow on it.
static func draw_bow(ci: CanvasItem, grip: Vector2, ang: float, pull: float, nocked: bool, l: Dictionary, glow := 0.0) -> void:
	var dir := Vector2.RIGHT.rotated(ang)
	var per := dir.orthogonal()
	var bend := pull * 0.32
	var tips: Array = []
	var line: Color = l["line"]
	for s in [1.0, -1.0]:
		var a := grip
		var b: Vector2 = grip + per * s * 10.0 + dir * 1.6
		var c: Vector2 = grip + per * s * (18.0 - bend * 0.4) - dir * (3.0 + bend)
		var e: Vector2 = c + per * s * 2.6 + dir * 2.0
		var pts := PackedVector2Array([a, b, c, e])
		ci.draw_polyline(pts, line, 4.4, true)
		ci.draw_polyline(pts, Color("b9813f"), 2.4, true)
		ci.draw_circle(b, 1.5, l["sash"])
		tips.append(c)
	ci.draw_line(grip - per * 3.0, grip + per * 3.0, l["sash"], 4.2)
	var nock := grip - dir * maxf(3.0 + bend, pull)
	ci.draw_polyline(PackedVector2Array([tips[0], nock, tips[1]]), Color(1, 0.96, 0.86, 0.85), 1.0, true)
	if nocked:
		var head := nock + dir * 27.0
		ci.draw_line(nock, head, line, 3.0, true)
		ci.draw_line(nock, head, Color("e0c28a"), 1.4, true)
		ci.draw_colored_polygon(PackedVector2Array([head + dir * 6.0, head + per * 3.0, head - per * 3.0]), Color("e8eef4"))
		for s in [1.0, -1.0]:
			ci.draw_line(nock + dir * 2.0, nock - dir * 2.5 + per * s * 3.4, l["sash"], 1.4, true)
		if glow > 0.0:
			ci.draw_circle(head + dir * 3.0, 7.0 * glow, Color(1.0, 0.85, 0.45, 0.3))
			ci.draw_circle(head + dir * 3.0, 3.0 * glow, Color(1.0, 0.97, 0.8, 0.9))
