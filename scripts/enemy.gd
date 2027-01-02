extends Area2D
## A forest spirit: an ink blot that patrols a stretch of ledge.
## Touch it and you are knocked back; an arrow pops it.

const INK := Color(0.05, 0.05, 0.06, 1)
const RED := Color(0.78, 0.16, 0.12, 1)

var dead: bool:
	get:
		return not alive
var is_boss: bool:
	get:
		return boss
var max_hp := 1
var title := ""
var left_x := 0.0
var right_x := 100.0
var dir := 1.0
var speed := 26.0
var alive := true
var kind := "patrol"   # patrol | hopper | boss
var hp := 1
var boss := false
var _hop_t := 0.0
var _base_y := 0.0
var _t := 0.0
var _hurt_t := 0.0
var _dead_t := 0.0
var _grain: Texture2D
var _base_scale := Vector2.ONE
var _damage_scale_t := 0.0


func setup(x: float, y: float, l: float, r: float, k: String = "patrol") -> void:
	position = Vector2(x, y)
	_base_y = y
	left_x = l
	right_x = r
	kind = k
	speed = 26.0
	hp = 1
	boss = false
	_base_scale = Vector2.ONE
	if kind == "hopper":
		speed = 46.0
	elif kind == "boss":
		speed = 34.0
		hp = 3
		boss = true
		_base_scale = Vector2(2.1, 2.1)
	scale = _base_scale
	max_hp = hp


func hurt_shapes() -> Array:
	return [{"c": global_position + Vector2(0, -15.0 * scale.y), "r": 16.0 * scale.x, "weak": false}]


func receive(arrow: Node2D, _shape: Dictionary) -> String:
	die()
	if alive and arrow.full:
		die()
	return "hit"


func _ready() -> void:
	if ResourceLoader.exists("res://assets/textures/paper_grain.png"):
		_grain = load("res://assets/textures/paper_grain.png")
	collision_layer = 0
	collision_mask = 1
	var cs := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(34, 30)
	cs.shape = rect
	cs.position = Vector2(0, -15)
	add_child(cs)
	body_entered.connect(_on_body_entered)


func _process(delta: float) -> void:
	if not alive:
		_dead_t += delta
		modulate.a = maxf(0.0, 1.0 - _dead_t * 4.0)
		scale = _base_scale * (1.0 + _dead_t * 1.6)
		if _dead_t > 0.3:
			queue_free()
		queue_redraw()
		return
	_t += delta
	_hurt_t = maxf(0.0, _hurt_t - delta)
	_damage_scale_t = maxf(0.0, _damage_scale_t - delta)
	# a short damage reaction, never a permanent shrink
	scale = _base_scale * (0.92 if _damage_scale_t > 0.0 else 1.0)
	queue_redraw()


func _physics_process(delta: float) -> void:
	if not alive:
		return
	position.x += dir * speed * delta
	if kind == "hopper":
		# crouch, then hop: the crouch is the tell so the hop can be read
		_hop_t += delta
		var cyc := fmod(_hop_t, 1.3)
		if cyc < 0.30:
			position.y = _base_y + 2.0
		elif cyc < 0.85:
			var k := (cyc - 0.30) / 0.55
			position.y = _base_y - sin(k * PI) * 30.0
		else:
			position.y = _base_y
	if position.x <= left_x:
		position.x = left_x
		dir = 1.0
	elif position.x >= right_x:
		position.x = right_x
		dir = -1.0


func _draw() -> void:
	var squash := 1.0 + sin(_t * 5.0) * 0.10
	var w := 17.0 * squash
	var h := 15.0 / squash
	var c := Vector2(0, -h)
	var col := Color("160a18")
	draw_circle(Vector2(0, -15), 22.0, Color(1.0, 0.3, 0.35, 0.12))
	if _hurt_t > 0.0:
		col = RED

	# body: a blot with a wobbling rim
	var pts := PackedVector2Array()
	for i in 18:
		var a := TAU * float(i) / 18.0
		var r := 1.0 + 0.10 * sin(a * 3.0 + _t * 3.0)
		pts.append(c + Vector2(cos(a) * w * r, sin(a) * h * r))
	if false:
		var uvs := PackedVector2Array()
		var cols := PackedColorArray()
		for q in pts:
			uvs.append((q + Vector2(30, 30)) / 48.0)
			cols.append(col)
		draw_polygon(pts, cols, uvs, _grain)
	else:
		draw_colored_polygon(pts, col)

	# two white eyes, looking where it walks
	if kind == "hopper":
		# a horn and a wider mouth so the two kinds read apart at a glance
		draw_colored_polygon(PackedVector2Array([
			Vector2(-6.0 * dir, -h * 1.8), Vector2(6.0 * dir, -h * 1.8), Vector2(0.0, -h * 2.6)]), col)
	var eye := Vector2(4.0 * dir, -h - 1.0)
	draw_circle(eye + Vector2(-4, 0), 2.6, Color(0.98, 0.976, 0.96, 1))
	draw_circle(eye + Vector2(4, 0), 2.6, Color(0.98, 0.976, 0.96, 1))
	draw_circle(eye + Vector2(-4 + dir, 0), 1.2, INK)
	draw_circle(eye + Vector2(4 + dir, 0), 1.2, INK)

	# drips under it, like wet ink
	draw_line(Vector2(-8, -2), Vector2(-8, 2), col, 1.6, true)
	draw_line(Vector2(3, -2), Vector2(3, 3), col, 1.6, true)


func die() -> void:
	if not alive:
		return
	if hp > 1:
		hp -= 1
		_hurt_t = 0.25
		_damage_scale_t = 0.12
		queue_redraw()
		return
	alive = false
	_hurt_t = 0.2
	_dead_t = 0.0


func _on_body_entered(body: Node) -> void:
	if alive and body.has_method("take_hit"):
		body.take_hit(global_position)
		_hurt_t = 0.2
