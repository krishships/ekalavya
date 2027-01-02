extends CharacterBody2D
## Ekalavya: run, jump, wall-jump, dash (i-frames), slide, and the bow.
## Hold to draw, release to loose. A full draw flies flat, pierces and breaks
## shields. Dashing through an attack is a perfect dodge.

signal loosed(from: Vector2, vel: Vector2, grav: float, full: bool)
signal hurt
signal died
signal dashed
signal landed
signal dodged
signal sound(name: String, vol: float, pitch: float)

const SPEED := 138.0
const ACCEL := 1800.0
const BRAKE := 2200.0
const AIR_ACCEL := 760.0
const ACCEL_ICE := 240.0
const JUMP_V := -430.0
const GRAVITY := 1000.0
const MAX_FALL := 520.0
const WALL_SLIDE_V := 95.0
const WALL_JUMP_VX := 205.0
const WALL_JUMP_VY := -405.0
const WALL_STICK := 0.14
const DASH_SPEED := 430.0
const DASH_TIME := 0.17
const DASH_COOLDOWN := 0.50
const DASH_END_SPEED := 180.0
const SLIDE_SPEED := 225.0
const SLIDE_TIME := 0.44
const SLIDE_COOLDOWN := 0.30
const DRAW_FULL := 0.55
const HP_MAX := 5

var art_state := "idle"
var art_phase := 0.0
var facing := 1
var on_ice := false
var has_bow := false
var locked := false            # cutscenes
var state := "normal"          # normal | dash | slide | hurt | dead
var hp := HP_MAX
var focus := 1.0
var invuln := 0.0
var squash := 0.0

var drawing := false
var draw_t := 0.0
var aim := 0.0                 # radians, in facing space: negative is up
var release_t := 0.0
var bow_cd := 0.0
var instant_t := 0.0           # reward for a perfect dodge
var mouse_draw := false
var touch_draw := false
var assist_target := Vector2.INF   # set by the page for touch aiming

var _dash_t := 0.0
var _dash_cd := 0.0
var _dash_dir := 1.0
var _dodged := false
var _slide_t := 0.0
var _slide_cd := 0.0
var _hurt_t := 0.0
var _jump_buffer := 0.0
var _coyote := 0.0
var _wall_stick := 0.0
var _was_on_floor := true
var _fall_speed := 0.0
var _step_t := 0.0
var _was_full := false

var art: Node2D
var shape: CollisionShape2D


func _ready() -> void:
	shape = CollisionShape2D.new()
	shape.shape = ConvexPolygonShape2D.new()
	add_child(shape)
	_set_height(46.0)
	art = Node2D.new()
	art.set_script(preload("res://scripts/player_art.gd"))
	art.set("p", self)
	add_child(art)
	floor_snap_length = 8.0


## Chamfered feet: he never snags on a ledge corner.
func _set_height(h: float) -> void:
	(shape.shape as ConvexPolygonShape2D).points = PackedVector2Array([
		Vector2(-8, -h), Vector2(8, -h), Vector2(9, -h + 5), Vector2(9, -5),
		Vector2(5, 0), Vector2(-5, 0), Vector2(-9, -5), Vector2(-9, -h + 5)])


## What enemies can hit. Slightly smaller than the art, and low while sliding.
func hurt_rect() -> Rect2:
	if state == "slide":
		return Rect2(global_position + Vector2(-12, -17), Vector2(24, 16))
	return Rect2(global_position + Vector2(-7, -48), Vector2(14, 46))


func charge() -> float:
	return clampf(draw_t / DRAW_FULL, 0.0, 1.0)


func aim_dir() -> Vector2:
	return Vector2(facing * cos(aim), sin(aim))


func wants_slow() -> bool:
	return drawing and focus > 0.03 and (charge() >= 1.0 or not is_on_floor())


func reset(at: Vector2, face: int, full_heal: bool) -> void:
	global_position = at
	velocity = Vector2.ZERO
	facing = face
	state = "normal"
	drawing = false
	release_t = 0.0
	aim = 0.0
	invuln = 1.0
	_set_height(46.0)
	if full_heal:
		hp = HP_MAX
		focus = 1.0
	art.call("reset")


func take_hit(from: Vector2, dmg := 1) -> bool:
	if state == "dead" or locked:
		return false
	if state == "dash":
		if not _dodged:
			_dodged = true
			focus = minf(1.0, focus + 0.45)
			instant_t = 2.5
			dodged.emit()
		return false
	if invuln > 0.0:
		return false
	hp -= dmg
	invuln = 1.3
	drawing = false
	_set_height(46.0)
	var away := signf(global_position.x - from.x)
	if away == 0.0:
		away = -facing
	velocity = Vector2(away * 150.0, -210.0)
	if hp <= 0:
		hp = 0
		state = "dead"
		died.emit()
	else:
		state = "hurt"
		_hurt_t = 0.26
	sound.emit("hurt", -6.0, 1.0)
	hurt.emit()
	return true


func start_dash(dir: float) -> void:
	if _dash_cd > 0.0 or state == "dash":
		return
	if state == "slide":
		_set_height(46.0)
	_dash_dir = dir if dir != 0.0 else float(facing)
	facing = int(signf(_dash_dir))
	state = "dash"
	drawing = false
	_dodged = false
	_dash_t = DASH_TIME
	_dash_cd = DASH_COOLDOWN
	velocity = Vector2(_dash_dir * DASH_SPEED, 0.0)
	sound.emit("dash", -8.0, 1.0)
	dashed.emit()


func _jump(vy: float, pitch := 1.0) -> void:
	velocity.y = vy
	_jump_buffer = 0.0
	_coyote = 0.0
	sound.emit("jump", -9.0, pitch * randf_range(0.96, 1.05))


func _bow(delta: float, dir: float) -> void:
	var real := delta / maxf(0.05, Engine.time_scale)
	release_t = maxf(0.0, release_t - real)
	bow_cd = maxf(0.0, bow_cd - real)
	instant_t = maxf(0.0, instant_t - real)
	var held := Input.is_action_pressed("bow") or mouse_draw or touch_draw
	var pressed := Input.is_action_just_pressed("bow")
	if not drawing:
		if (held or pressed) and has_bow and state == "normal" and bow_cd <= 0.0:
			drawing = true
			draw_t = DRAW_FULL if instant_t > 0.0 else 0.0
			_was_full = false
			aim = 0.0
			sound.emit("bow_draw", -8.0, 1.0)
		return
	draw_t += real
	# --- aiming: mouse, touch assist, or up / down ---
	var target := 0.0
	var quick := 14.0
	if mouse_draw:
		var v := get_global_mouse_position() - (global_position + Vector2(0, -40))
		if absf(v.x) > 2.0:
			facing = int(signf(v.x))
		target = clampf(atan2(v.y, absf(v.x)), -1.5, 1.3)
		quick = 40.0
	elif touch_draw and assist_target != Vector2.INF:
		var v := assist_target - (global_position + Vector2(0, -40))
		target = clampf(atan2(v.y, absf(v.x)), -1.5, 1.1)
	else:
		if dir != 0.0:
			facing = int(signf(dir))
		if Input.is_action_pressed("aim_up"):
			target = -0.72 if dir != 0.0 else -1.42
		elif Input.is_action_pressed("aim_down"):
			target = 0.62 if dir != 0.0 else 1.0
	aim = lerpf(aim, target, 1.0 - exp(-real * quick))
	if charge() >= 1.0 and not _was_full:
		_was_full = true
		sound.emit("ready", -10.0, 1.0)
	if not held:
		loose()


func loose() -> void:
	if not drawing:
		return
	drawing = false
	var c := charge()
	var full := c >= 1.0
	var d := aim_dir()
	var speed := 860.0 if full else lerpf(440.0, 660.0, c)
	var grav := 60.0 if full else lerpf(380.0, 220.0, c)
	release_t = 0.16
	bow_cd = 0.2
	instant_t = 0.0
	if not is_on_floor():
		velocity.x -= d.x * 45.0
		velocity.y = minf(velocity.y, -60.0) if d.y > 0.5 else velocity.y
	loosed.emit(global_position + Vector2(0, -40) + d * 14.0, d * speed, grav, full)
	sound.emit("bow_loose", -4.0 if full else -8.0, 0.85 if full else 1.1)


func _physics_process(delta: float) -> void:
	invuln = maxf(0.0, invuln - delta)
	squash = maxf(0.0, squash - delta * 1.6)
	_dash_cd = maxf(0.0, _dash_cd - delta)
	_slide_cd = maxf(0.0, _slide_cd - delta)
	_wall_stick = maxf(0.0, _wall_stick - delta)

	if state == "dead" or locked:
		velocity.x = move_toward(velocity.x, 0.0, 500.0 * delta)
		velocity.y = minf(velocity.y + GRAVITY * delta, MAX_FALL)
		move_and_slide()
		drawing = false
		art_state = "dead" if state == "dead" else ("idle" if is_on_floor() else "fall")
		return

	var dir := Input.get_axis("move_left", "move_right")
	var jump_pressed := Input.is_action_just_pressed("jump") or (not drawing and Input.is_action_just_pressed("aim_up"))
	var jump_down := Input.is_action_pressed("jump") or (not drawing and Input.is_action_pressed("aim_up"))
	if jump_pressed:
		_jump_buffer = 0.13
	_jump_buffer = maxf(0.0, _jump_buffer - delta)

	if state == "hurt":
		_hurt_t -= delta
		velocity.y = minf(velocity.y + GRAVITY * delta, MAX_FALL)
		move_and_slide()
		art_state = "hurt"
		if _hurt_t <= 0.0:
			state = "normal"
		return

	if Input.is_action_just_pressed("dash"):
		start_dash(signf(dir))

	if state == "dash":
		_dash_t -= delta
		velocity = Vector2(_dash_dir * DASH_SPEED, 0.0)
		move_and_slide()
		art_state = "dash"
		if _dash_t <= 0.0:
			state = "normal"
			velocity = Vector2(_dash_dir * DASH_END_SPEED, -60.0)
		return

	if state == "slide":
		_slide_t -= delta
		velocity.x = move_toward(velocity.x, float(facing) * SLIDE_SPEED * 0.55, 260.0 * delta)
		velocity.y += GRAVITY * delta
		if _jump_buffer > 0.0 and _clear_above():
			_end_slide()
			_jump(JUMP_V)
		elif _slide_t <= 0.0 or not is_on_floor():
			_end_slide()
		move_and_slide()
		art_state = "slide"
		return

	_bow(delta, dir)

	var accel := ACCEL
	if on_ice:
		accel = ACCEL_ICE
	elif not is_on_floor():
		accel = AIR_ACCEL
	elif dir == 0.0:
		accel = BRAKE
	var move := 0.0 if _wall_stick > 0.0 else dir
	var top := SPEED * (0.4 if drawing and is_on_floor() else 1.0)
	velocity.x = move_toward(velocity.x, move * top, accel * delta)
	if move != 0.0 and not drawing:
		facing = 1 if move > 0.0 else -1

	var wall_sliding := false
	if not is_on_floor() and is_on_wall() and velocity.y > 0.0 and move != 0.0 and signf(move) == -signf(get_wall_normal().x):
		wall_sliding = true

	if is_on_floor():
		_coyote = 0.10
		if _jump_buffer > 0.0:
			_jump(JUMP_V)
	else:
		_coyote = maxf(0.0, _coyote - delta)
		var g := GRAVITY
		if velocity.y < -60.0 and not jump_down:
			g = GRAVITY * 1.9
		elif absf(velocity.y) < 50.0 and jump_down:
			g = GRAVITY * 0.72
		elif velocity.y > 0.0:
			g = GRAVITY * 1.45
		velocity.y = minf(velocity.y + g * delta, MAX_FALL)
		if drawing and focus > 0.03:
			velocity.y = minf(velocity.y, 70.0)    # hang in the air to take the shot
		if wall_sliding:
			velocity.y = minf(velocity.y, WALL_SLIDE_V)
			facing = int(-signf(get_wall_normal().x))
		if _jump_buffer > 0.0:
			if _coyote > 0.0:
				_jump(JUMP_V)
			elif is_on_wall():
				var n := get_wall_normal()
				velocity.x = signf(n.x) * WALL_JUMP_VX
				facing = int(signf(n.x))
				_wall_stick = WALL_STICK
				_jump(WALL_JUMP_VY, 1.12)

	move_and_slide()

	if is_on_floor() and not _was_on_floor and _fall_speed > 120.0:
		squash = clampf(_fall_speed / 1400.0, 0.12, 0.34)
		landed.emit()
	_was_on_floor = is_on_floor()
	_fall_speed = velocity.y

	if Input.is_action_pressed("aim_down") and not drawing and is_on_floor() and absf(velocity.x) > 60.0 and _slide_cd <= 0.0:
		state = "slide"
		_slide_t = SLIDE_TIME
		_slide_cd = SLIDE_COOLDOWN
		_set_height(20.0)
		velocity.x = signf(velocity.x) * maxf(absf(velocity.x), SLIDE_SPEED)
		facing = int(signf(velocity.x))
		sound.emit("slide", -14.0, 1.0)
		return

	if is_on_floor() and absf(velocity.x) > 30.0:
		_step_t -= delta
		if _step_t <= 0.0:
			_step_t = 0.27
			sound.emit("step", -24.0, randf_range(0.9, 1.15))

	if wall_sliding:
		art_state = "wall"
	elif not is_on_floor():
		art_state = "jump" if velocity.y < 0.0 else "fall"
	elif absf(velocity.x) > 8.0:
		art_state = "run"
		art_phase += delta * (5.0 + absf(velocity.x) * 0.055) * (1.0 if signf(velocity.x) == facing else -1.0)
	else:
		art_state = "idle"


func _clear_above() -> bool:
	var space := get_world_2d().direct_space_state
	for x in [-8.0, 8.0]:
		var q := PhysicsRayQueryParameters2D.create(global_position + Vector2(x, -18), global_position + Vector2(x, -47))
		q.exclude = [get_rid()]
		var h := space.intersect_ray(q)
		if not h.is_empty() and not (h["collider"] as Node).has_meta("one_way"):
			return false
	return true


func _end_slide() -> void:
	# stay low while there is stone overhead
	if not _clear_above():
		_slide_t = 0.08
		return
	state = "normal"
	_set_height(46.0)
