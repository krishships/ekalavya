extends CharacterBody2D
## Ekalavya. Runs, jumps, slides under, dashes through, and kicks off walls.
## The body is a 22x36 box; the art is drawn by player_art.gd in ink.

signal shot_fired(from: Vector2, dir: int)
signal hurt
signal dashed
signal landed

const SPEED := 132.0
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
const WALL_STICK := 0.14          # input lock after a wall jump, so he leaves the wall

const DASH_SPEED := 430.0
const DASH_TIME := 0.16
const DASH_COOLDOWN := 0.55
const DASH_END_SPEED := 180.0

const SLIDE_SPEED := 215.0
const SLIDE_TIME := 0.42
const SLIDE_COOLDOWN := 0.30

const BODY_H := 36.0
const SLIDE_H := 20.0

var art_state := "idle"
var art_phase := 0.0
var facing := 1
var touch_left := false
var touch_right := false
var on_ice := false

var state := "normal"          # normal | dash | slide
var _dash_t := 0.0
var _dash_cd := 0.0
var _dash_dir := 1.0
var _slide_t := 0.0
var _slide_cd := 0.0

var _jump_buffer := 0.0
var _jump_held := false
var _coyote := 0.0
var _wall_stick := 0.0
var _was_on_wall := false
var _was_on_floor := true
var _fall_speed := 0.0
var squash := 0.0
var _step_t := 0.0
var _shoot_t := 0.0
var _hurt_cd := 0.0

var art: Node2D
var shape: CollisionShape2D
var rect: RectangleShape2D
var _sfx: AudioStreamPlayer
var _snd_jump: AudioStream
var _snd_step: AudioStream
var _snd_dash: AudioStream
var _snd_slide: AudioStream


func _ready() -> void:
	shape = CollisionShape2D.new()
	rect = RectangleShape2D.new()
	rect.size = Vector2(22, BODY_H)
	shape.shape = rect
	shape.position = Vector2(0, -BODY_H * 0.5)
	add_child(shape)

	art = Node2D.new()
	art.set_script(load("res://scripts/player_art.gd"))
	art.set("p", self)
	add_child(art)

	_sfx = AudioStreamPlayer.new()
	add_child(_sfx)
	_snd_jump = _load_snd("res://assets/sounds/jump.wav")
	_snd_step = _load_snd("res://assets/sounds/tap.wav")
	_snd_dash = _load_snd("res://assets/sounds/power_up.wav")
	_snd_slide = _load_snd("res://assets/sounds/coin.wav")

	floor_snap_length = 8.0


func _load_snd(path: String) -> AudioStream:
	if ResourceLoader.exists(path):
		return load(path)
	return null


func _play_sound(stream: AudioStream, volume: float, pitch: float) -> void:
	if stream == null:
		return
	_sfx.stream = stream
	_sfx.volume_db = volume
	_sfx.pitch_scale = pitch
	_sfx.play()


func request_jump() -> void:
	_jump_buffer = 0.14


func set_jump_held(held: bool) -> void:
	_jump_held = held
	if held:
		_jump_buffer = 0.14


func shoot() -> void:
	if _shoot_t > 0.0:
		return
	_shoot_t = 0.30
	shot_fired.emit(global_position + Vector2(0, -30), facing)


func hit() -> void:
	if _hurt_cd > 0.0 or state == "dash":
		return
	_hurt_cd = 1.0
	hurt.emit()


func start_dash() -> void:
	if _dash_cd > 0.0 or state == "dash":
		return
	_dash_dir = float(facing)
	if touch_left:
		_dash_dir = -1.0
	elif touch_right:
		_dash_dir = 1.0
	state = "dash"
	_dash_t = DASH_TIME
	_dash_cd = DASH_COOLDOWN
	velocity = Vector2(_dash_dir * DASH_SPEED, 0.0)
	_play_sound(_snd_dash, -10.0, 1.35)
	dashed.emit()


func start_slide() -> void:
	if state != "normal" or _slide_cd > 0.0 or not is_on_floor():
		return
	if absf(velocity.x) < 40.0:
		return
	state = "slide"
	_slide_t = SLIDE_TIME
	_slide_cd = SLIDE_COOLDOWN
	_set_height(SLIDE_H)
	velocity.x = float(facing) * maxf(absf(velocity.x), SLIDE_SPEED)
	_play_sound(_snd_slide, -14.0, 0.75)


func _set_height(h: float) -> void:
	rect.size.y = h
	shape.position.y = -h * 0.5


func _physics_process(delta: float) -> void:
	_hurt_cd = maxf(0.0, _hurt_cd - delta)
	squash = maxf(0.0, squash - delta * 3.0)
	_dash_cd = maxf(0.0, _dash_cd - delta)
	_slide_cd = maxf(0.0, _slide_cd - delta)
	_shoot_t = maxf(0.0, _shoot_t - delta)
	_wall_stick = maxf(0.0, _wall_stick - delta)

	# --- input, polled in physics so the jump lands on the same tick ---
	var jump_pressed := Input.is_action_just_pressed("ui_accept") or Input.is_action_just_pressed("ui_up") or Input.is_key_pressed(KEY_Z)
	var jump_down := _jump_held or Input.is_action_pressed("ui_accept") or Input.is_action_pressed("ui_up") or Input.is_key_pressed(KEY_Z)
	if jump_pressed:
		_jump_buffer = 0.14
	if jump_down:
		_jump_buffer = maxf(_jump_buffer, 0.10)
	_jump_buffer = maxf(0.0, _jump_buffer - delta)

	var dir := 0.0
	if Input.is_action_pressed("ui_right") or touch_right or Input.is_key_pressed(KEY_D):
		dir += 1.0
	if Input.is_action_pressed("ui_left") or touch_left or Input.is_key_pressed(KEY_A):
		dir -= 1.0
	dir = clampf(dir, -1.0, 1.0)

	# --- dash: a straight line through the air, no gravity ---
	if state == "dash":
		_dash_t -= delta
		velocity = Vector2(_dash_dir * DASH_SPEED, 0.0)
		move_and_slide()
		art_state = "dash"
		if _dash_t <= 0.0:
			state = "normal"
			velocity.x = _dash_dir * DASH_END_SPEED
			velocity.y = -60.0
		return

	# --- slide: low and fast, ends in a jump if you press jump ---
	if state == "slide":
		_slide_t -= delta
		velocity.x = move_toward(velocity.x, float(facing) * SLIDE_SPEED * 0.55, 260.0 * delta)
		velocity.y += GRAVITY * delta
		if _jump_buffer > 0.0:
			_jump_buffer = 0.0
			_end_slide()
			velocity.y = JUMP_V
			_play_sound(_snd_jump, -4.0, randf_range(0.96, 1.06))
		elif _slide_t <= 0.0 or not is_on_floor():
			_end_slide()
		move_and_slide()
		art_state = "slide"
		return

	# --- normal movement ---
	var accel := ACCEL
	if on_ice:
		accel = ACCEL_ICE
	elif not is_on_floor():
		accel = AIR_ACCEL
	elif dir == 0.0:
		accel = BRAKE          # stop faster than you start, so it feels crisp
	if _wall_stick > 0.0:
		dir = 0.0
	velocity.x = move_toward(velocity.x, dir * SPEED, accel * delta)
	if dir != 0.0 and _wall_stick <= 0.0:
		facing = 1 if dir > 0.0 else -1

	var wall_dir := 0.0
	if is_on_wall():
		var n := get_wall_normal()
		wall_dir = -signf(n.x)          # +1 = wall on his right

	var wall_sliding := false
	if not is_on_floor() and is_on_wall() and velocity.y > 0.0:
		if dir != 0.0 and signf(dir) == wall_dir:
			wall_sliding = true

	if is_on_floor():
		_coyote = 0.10
		if _jump_buffer > 0.0:
			velocity.y = JUMP_V
			_jump_buffer = 0.0
			_coyote = 0.0
			_play_sound(_snd_jump, -4.0, randf_range(0.96, 1.06))
	else:
		_coyote = maxf(0.0, _coyote - delta)
		# variable jump: let go early and the hop is cut short
		var g := GRAVITY
		if velocity.y < -60.0 and not jump_down:
			g = GRAVITY * 1.9
		elif absf(velocity.y) < 50.0 and jump_down:
			g = GRAVITY * 0.72          # a crisp beat of hang time at the very top
		elif velocity.y > 0.0:
			g = GRAVITY * 1.45          # fall much faster than you rise: no moon jump
		velocity.y = minf(velocity.y + g * delta, MAX_FALL)
		if wall_sliding:
			velocity.y = minf(velocity.y, WALL_SLIDE_V)
			facing = int(wall_dir)
		if _jump_buffer > 0.0:
			if _coyote > 0.0:
				velocity.y = JUMP_V
				_jump_buffer = 0.0
				_coyote = 0.0
				_play_sound(_snd_jump, -4.0, randf_range(0.96, 1.06))
			elif is_on_wall():
				# wall jump: push off the wall, lock steering for a moment
				var n := get_wall_normal()
				velocity.x = signf(n.x) * WALL_JUMP_VX
				velocity.y = WALL_JUMP_VY
				facing = int(signf(n.x))
				_wall_stick = WALL_STICK
				_jump_buffer = 0.0
				_play_sound(_snd_jump, -3.0, randf_range(1.05, 1.15))

	move_and_slide()

	if is_on_floor() and not _was_on_floor and _fall_speed > 120.0:
		squash = clampf(_fall_speed / 1400.0, 0.12, 0.34)
		landed.emit()
	_was_on_floor = is_on_floor()
	_fall_speed = velocity.y

	# slide starts from a press of down while running on the ground
	if Input.is_action_pressed("ui_down") or Input.is_key_pressed(KEY_S):
		if is_on_floor() and absf(velocity.x) > 60.0 and _slide_cd <= 0.0:
			start_slide()
			return

	# footsteps
	if is_on_floor() and absf(velocity.x) > 30.0:
		_step_t -= delta
		if _step_t <= 0.0:
			_step_t = 0.26
			_play_sound(_snd_step, -24.0, randf_range(0.9, 1.15))

	# --- art state ---
	if _shoot_t > 0.0:
		art_state = "shoot"
	elif wall_sliding:
		art_state = "wall"
	elif not is_on_floor():
		art_state = "jump" if velocity.y < 0.0 else "fall"
	elif absf(velocity.x) > 8.0:
		art_state = "run"
	else:
		art_state = "idle"

	if art_state == "run":
		art_phase += delta * (6.0 + absf(velocity.x) * 0.10)
	_was_on_wall = is_on_wall()


func _end_slide() -> void:
	state = "normal"
	_set_height(BODY_H)
	# if there is a ceiling right above, stay low until clear
	var space := get_world_2d().direct_space_state
	var q := PhysicsRayQueryParameters2D.create(global_position + Vector2(0, -SLIDE_H), global_position + Vector2(0, -BODY_H - 2))
	q.exclude = [get_rid()]
	var hit := space.intersect_ray(q)
	if not hit.is_empty():
		_set_height(SLIDE_H)
