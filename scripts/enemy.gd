extends Area2D
## A slime that patrols a stretch of floor. Touch it and you get knocked back;
## shoot it and it pops.

var left_x := 0.0
var right_x := 100.0
var dir := 1.0
var speed := 26.0
var alive := true
var sprite: Sprite2D
var _t := 0.0


func setup(x: float, y: float, l: float, r: float) -> void:
	position = Vector2(x, y)
	left_x = l
	right_x = r


func _ready() -> void:
	collision_layer = 0
	collision_mask = 1
	sprite = Sprite2D.new()
	sprite.texture = load("res://assets/sprites/slime_green.png")
	sprite.region_enabled = true
	sprite.region_rect = Rect2(0, 0, 24, 24)
	sprite.position = Vector2(0, -15)
	sprite.scale = Vector2(2.5, 2.5)
	add_child(sprite)

	var cs := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(40, 36)
	cs.shape = rect
	cs.position = Vector2(0, -18)
	add_child(cs)

	body_entered.connect(_on_body_entered)


func _physics_process(delta: float) -> void:
	if not alive:
		return
	position.x += dir * speed * delta
	if position.x <= left_x:
		dir = 1.0
	elif position.x >= right_x:
		dir = -1.0
	sprite.flip_h = dir < 0.0
	_t += delta
	# row 0 idle squash, row 1 hop, row 2 hurt
	var row := 0 if absf(dir) < 0.01 else 1
	sprite.region_rect = Rect2(int(_t * 6.0) % 4 * 24, row * 24, 24, 24)


func die() -> void:
	if not alive:
		return
	alive = false
	# play the hurt row of the sheet, then fade
	var i := 0
	for f in [0, 1, 2, 3]:
		sprite.region_rect = Rect2(f * 24, 48, 24, 24)
		await get_tree().create_timer(0.07).timeout
	var tw := create_tween()
	tw.tween_property(sprite, "modulate:a", 0.0, 0.2)
	tw.tween_callback(queue_free)


func _on_body_entered(body: Node) -> void:
	if alive and body.has_method("hit"):
		body.hit()
