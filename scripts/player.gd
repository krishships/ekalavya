extends CharacterBody2D
## The knight. Walks, runs, jumps, and animates from the 8x8 sprite sheet.

const SPEED := 118.0
const ACCEL := 900.0
const JUMP_V := -318.0
const GRAVITY := 980.0
const CELL := 32

## row, frame count, frames per second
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
var _sfx: AudioStreamPlayer
var _jump_sound: AudioStream


func _ready() -> void:
	sprite = Sprite2D.new()
	sprite.texture = load("res://assets/sprites/knight.png")
	sprite.region_enabled = true
	sprite.region_rect = Rect2(0, 0, CELL, CELL)
	sprite.position = Vector2(0, -32)
	sprite.scale = Vector2(2, 2)
	# the knight art ends 4px above the bottom of its 32px frame
	sprite.offset = Vector2(0, 4)
	add_child(sprite)

	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(22, 36)
	shape.shape = rect
	shape.position = Vector2(0, -18)
	add_child(shape)

	_sfx = AudioStreamPlayer.new()
	add_child(_sfx)
	_jump_sound = load("res://assets/sounds/jump.wav")

	floor_snap_length = 6.0
	_play("idle")


func request_jump() -> void:
	_jump_queued = true


func _physics_process(delta: float) -> void:
	var dir := 0.0
	if Input.is_action_pressed("ui_right") or touch_right:
		dir += 1.0
	if Input.is_action_pressed("ui_left") or touch_left:
		dir -= 1.0
	if Input.is_key_pressed(KEY_D):
		dir += 1.0
	if Input.is_key_pressed(KEY_A):
		dir -= 1.0
	dir = clampf(dir, -1.0, 1.0)

	velocity.x = move_toward(velocity.x, dir * SPEED, ACCEL * delta)
	if dir != 0.0:
		facing = 1 if dir > 0.0 else -1
		sprite.flip_h = facing < 0

	velocity.y += GRAVITY * delta
	if is_on_floor():
		velocity.y = 0.0
		if _jump_queued:
			velocity.y = JUMP_V
			if _sfx and _jump_sound:
				_sfx.stream = _jump_sound
				_sfx.play()
	_jump_queued = false

	move_and_slide()

	# animation state
	var want := "idle"
	if not is_on_floor():
		want = "run"
	elif absf(velocity.x) > 8.0:
		want = "run"
	if want != anim:
		_play(want)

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
