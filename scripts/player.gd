extends CharacterBody2D

signal shot_fired(from: Vector2, dir: int)
signal hurt
## The knight. Walks, runs, jumps. Jump is polled in physics, with a small
## input buffer and coyote time so it never feels delayed.

const SPEED := 120.0
const ACCEL := 1100.0
const ACCEL_ICE := 260.0
const JUMP_V := -430.0
const GRAVITY := 1000.0
const CELL := 32

const ANIMS := {
	"idle": [0, 4, 8.0],
	"run": [2, 8, 15.0],
	"roll": [5, 8, 14.0],
	"hit": [6, 4, 10.0],
}

var sprite: Sprite2D
var anim := "idle"
var frame := 0
var frame_t := 0.0
var facing := 1
var touch_left := false
var touch_right := false
var _jump_queued := false
var _jump_buffer := 0.0
var _jump_held := false
var _coyote := 0.0
var _step_t := 0.0
var _sfx: AudioStreamPlayer
var _snd_jump: AudioStream
var _snd_step: AudioStream
var bow_over: Sprite2D
var knight_tex: Texture2D
var _shoot_t := 0.0
var _hurt_cd := 0.0
var on_ice := false


func _ready() -> void:
	sprite = Sprite2D.new()
	knight_tex = load("res://assets/sprites/knight.png")
	sprite.texture = knight_tex
	sprite.region_enabled = true
	sprite.region_rect = Rect2(0, 0, CELL, CELL)
	sprite.position = Vector2(0, -32)
	sprite.scale = Vector2(2, 2)
	sprite.offset = Vector2(0, 4)
	add_child(sprite)

	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(22, 36)
	shape.shape = rect
	shape.position = Vector2(0, -18)
	add_child(shape)

	bow_over = Sprite2D.new()
	bow_over.texture = load("res://assets/sprites/bow_overlay.png")
	bow_over.region_enabled = true
	bow_over.region_rect = Rect2(0, 0, CELL, CELL)
	bow_over.position = sprite.position
	bow_over.scale = sprite.scale
	bow_over.offset = sprite.offset
	bow_over.visible = false
	add_child(bow_over)

	_sfx = AudioStreamPlayer.new()
	add_child(_sfx)
	_snd_jump = load("res://assets/sounds/jump.wav")
	_snd_step = load("res://assets/sounds/tap.wav")

	floor_snap_length = 8.0
	_play("idle")


func shoot() -> void:
	if _shoot_t > 0.0:
		return
	_shoot_t = 0.4
	bow_over.visible = true
	bow_over.flip_h = sprite.flip_h
	shot_fired.emit(global_position, facing)


func hit() -> void:
	if _hurt_cd > 0.0:
		return
	_hurt_cd = 1.0
	hurt.emit()


func request_jump() -> void:
	_jump_buffer = 0.14


func set_jump_held(held: bool) -> void:
	_jump_held = held
	if held:
		_jump_buffer = 0.14


func _play_sound(stream: AudioStream, volume: float, pitch: float) -> void:
	if stream == null:
		return
	_sfx.stream = stream
	_sfx.volume_db = volume
	_sfx.pitch_scale = pitch
	_sfx.play()


func _physics_process(delta: float) -> void:
	_hurt_cd = maxf(0.0, _hurt_cd - delta)
	# polled here, not queued from _input, so the jump lands on the same tick
	# jump fires on press, and keeps firing while the key or button is held
	if Input.is_action_just_pressed("ui_accept") or Input.is_action_just_pressed("ui_up"):
		_jump_buffer = 0.14
	if _jump_held or Input.is_action_pressed("ui_accept") or Input.is_action_pressed("ui_up"):
		_jump_buffer = maxf(_jump_buffer, 0.10)
	_jump_buffer = maxf(0.0, _jump_buffer - delta)

	var dir := 0.0
	if Input.is_action_pressed("ui_right") or touch_right or Input.is_key_pressed(KEY_D):
		dir += 1.0
	if Input.is_action_pressed("ui_left") or touch_left or Input.is_key_pressed(KEY_A):
		dir -= 1.0
	dir = clampf(dir, -1.0, 1.0)

	velocity.x = move_toward(velocity.x, dir * SPEED, (ACCEL_ICE if on_ice else ACCEL) * delta)
	if dir != 0.0:
		facing = 1 if dir > 0.0 else -1
		sprite.flip_h = facing < 0
		bow_over.flip_h = facing < 0

	if is_on_floor():
		_coyote = 0.10
		velocity.y = 0.0
		if _jump_buffer > 0.0:
			velocity.y = JUMP_V
			_jump_buffer = 0.0
			_coyote = 0.0
			_play_sound(_snd_jump, -4.0, randf_range(0.96, 1.06))
	else:
		_coyote = maxf(0.0, _coyote - delta)
		velocity.y += GRAVITY * delta
		if _jump_buffer > 0.0 and _coyote > 0.0:
			velocity.y = JUMP_V
			_jump_buffer = 0.0
			_coyote = 0.0
			_play_sound(_snd_jump, -4.0, randf_range(0.96, 1.06))

	move_and_slide()

	# footsteps
	if is_on_floor() and absf(velocity.x) > 30.0:
		_step_t -= delta
		if _step_t <= 0.0:
			_step_t = 0.30
			_play_sound(_snd_step, -22.0, randf_range(0.9, 1.15))

	var want := "idle"
	if not is_on_floor() or absf(velocity.x) > 8.0:
		want = "run"
	if want != anim:
		_play(want)

	# bow animation overrides the walk cycle for 0.4s
	if _shoot_t > 0.0:
		_shoot_t = maxf(0.0, _shoot_t - delta)
		var f := clampi(int((0.4 - _shoot_t) / 0.1), 0, 3)
		bow_over.region_rect = Rect2(f * CELL, 0, CELL, CELL)
		if _shoot_t <= 0.0:
			bow_over.visible = false
			_play(anim)
		return

	frame_t += delta
	var data: Array = ANIMS[anim]
	if frame_t >= 1.0 / float(data[2]):
		frame_t = 0.0
		frame = (frame + 1) % int(data[1])
		sprite.region_rect = Rect2(frame * CELL, int(data[0]) * CELL, CELL, CELL)


func _play(name: String) -> void:
	anim = name
	frame = 0
	frame_t = 0.0
	var data: Array = ANIMS[name]
	sprite.region_rect = Rect2(0, int(data[0]) * CELL, CELL, CELL)
