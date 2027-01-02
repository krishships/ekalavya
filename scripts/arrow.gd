extends Node2D
## A physical arrow: it arcs, turns with its velocity, drags a ribbon, sticks
## in stone and quivers there. team 0 is Ekalavya's, team 1 is the enemy's.

const Kit := preload("res://scripts/art/kit.gd")

var page: Node
var vel := Vector2.ZERO
var grav := 300.0
var team := 0
var dmg := 1
var full := false
var stuck := false
var hit_ids: Dictionary = {}
var age := 0.0
var _life := 2.6
var _stick_t := 0.0
var _ang := 0.0
var _trail: Array = []
var _glow: Sprite2D
var dead := false


func setup(pg: Node, from: Vector2, v: Vector2, g: float, who: int, is_full: bool) -> void:
	page = pg
	position = from
	vel = v
	grav = g
	team = who
	full = is_full
	dmg = 2 if full else 1
	_ang = v.angle()
	z_index = 6
	if full or team == 1:
		_glow = Kit.glow(self, Vector2.ZERO, 22.0 if full else 14.0, Color(1.0, 0.75, 0.3, 0.6) if team == 0 else Color(1.0, 0.2, 0.35, 0.7))


func kill() -> void:
	if not dead:
		dead = true
		queue_free()


func _physics_process(delta: float) -> void:
	if dead:
		return
	age += delta
	if stuck:
		_stick_t += delta
		_life -= delta
		modulate.a = clampf(_life / 0.6, 0.0, 1.0)
		if _life <= 0.0:
			kill()
		queue_redraw()
		return
	var a := position
	vel.y += grav * delta
	position += vel * delta
	_ang = vel.angle()
	_trail.push_front(a)
	if _trail.size() > (11 if full else 7):
		_trail.pop_back()
	if team == 0:
		page.arrow_vs_foes(self, a, position)
	else:
		page.arrow_vs_player(self, a, position)
	if dead:
		return
	var hit: Variant = page.terrain_hit(a, position)
	if hit != null:
		position = hit
		stuck = true
		_trail.clear()
		if _glow:
			_glow.queue_free()
			_glow = null
		page.arrow_stuck(self)
	if position.x < -30.0 or position.x > 670.0 or position.y < -160.0 or position.y > 400.0:
		kill()
	queue_redraw()


func _draw() -> void:
	var trail_col := Color(1.0, 0.86, 0.5) if full else Color(1, 0.96, 0.9)
	if team == 1:
		trail_col = Color(1.0, 0.25, 0.4)
	for i in range(1, _trail.size()):
		var k := 1.0 - float(i) / _trail.size()
		draw_line(_trail[i - 1] - position, _trail[i] - position, Color(trail_col, k * 0.6), (4.5 if full else 2.4) * k, true)
	var wob := sin(_stick_t * 55.0) * 0.16 * exp(-_stick_t * 6.0) if stuck else sin(age * 48.0) * 0.07 * exp(-age * 5.0)
	var d := Vector2.RIGHT.rotated(_ang + wob)
	var per := d.orthogonal()
	var tip := d * (2.0 if stuck else 7.0)
	var tail := tip - d * 27.0
	draw_line(tail, tip - d * 4.0, Color("120a12"), 3.4, true)
	draw_line(tail, tip - d * 4.0, Color("e0c28a") if team == 0 else Color("5a2030"), 1.6, true)
	if not stuck:
		draw_colored_polygon(PackedVector2Array([tip + d * 3.0, tip - d * 5.0 + per * 3.4, tip - d * 5.0 - per * 3.4]),
			Color("f0f6ff") if team == 0 else Color("ff4a66"))
	var fc := Color("d8321f") if team == 0 else Color("2a0a14")
	for s in [1.0, -1.0]:
		draw_colored_polygon(PackedVector2Array([tail + d * 8.0, tail + per * s * 4.2 - d * 1.0, tail + d * 1.0]), fc)
		draw_line(tail + d * 7.0, tail + per * s * 3.6, Color("f2e8d8"), 0.8, true)
