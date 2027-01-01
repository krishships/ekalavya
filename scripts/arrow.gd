extends Node2D
## A real arrow: it travels, and it only hurts what it touches.
## It pierces: every blot it passes through counts as a chain link.

const INK := Color(0.05, 0.05, 0.06, 1)
const RED := Color(0.78, 0.16, 0.12, 1)

var vel := Vector2.ZERO
var page: Node
var life := 1.1
var hits := 0


func _physics_process(delta: float) -> void:
	position += vel * delta
	life -= delta

	for e in page.enemies:
		if not is_instance_valid(e) or not e.alive:
			continue
		var c: Vector2 = e.global_position + Vector2(0, -14)
		if c.distance_to(position) < 22.0:
			page._hit_enemy(e)
			hits += 1
			# the same arrow keeps going: a second blot in its path is a chain

	for b in page.barriers:
		if is_instance_valid(b) and b.alive:
			if absf(b.global_position.x - position.x) < 20.0 and position.y > b.global_position.y - 96.0:
				page._hit_barrier(b)
				queue_free()
				return

	if life <= 0.0 or position.x < -24.0 or position.x > 664.0 or position.y < -24.0 or position.y > 384.0:
		queue_free()


func _draw() -> void:
	var d := signf(vel.x) if absf(vel.x) > 1.0 else 1.0
	var ang := vel.angle()
	var dir := Vector2(cos(ang), sin(ang))
	var perp := Vector2(-dir.y, dir.x)
	draw_line(-dir * 20.0, dir * 4.0, INK, 2.2, true)
	draw_colored_polygon(PackedVector2Array([
		dir * 8.0, dir * -2.0 + perp * 4.5, dir * -2.0 - perp * 4.5]), INK)
	draw_line(-dir * 14.0, -dir * 20.0 + perp * 4.0, INK, 1.8, true)
	draw_line(-dir * 14.0, -dir * 20.0 - perp * 4.0, INK, 1.8, true)
	draw_line(-dir * 12.0, -dir * 16.0 + perp * 3.0, RED, 1.8, true)
