extends Node2D
# Ekalavya grey-box: one dark arena, one boulder, one bird, hidden enemies.
# Mouse = aim. LMB shoot | Q whistle bait | E stone bait | V ripple cue | T manga tone | R reset

const SHOUTS := ["We are invisible, fool!", "He can't see us! Stay down!", "Ha! Shoot the dark, boy!"]
var player_pos := Vector2(150, 610)
var boulder_rect := Rect2(820, 170, 100, 80)
var boulder_drop := Vector2(870, 440)
var bird_pos := Vector2(870, 150)
var boulder_fallen := false
var cleared := false
var ripple_on := false
var enemies: Array = []
var ripples: Array = []
var arrows: Array = []
var puffs: Array = []
var cache := {}
var ov: Node2D
var caption: Label
var flash_rect: ColorRect
var manga_rect: ColorRect
var bird_timer := 2.0
var puff_timer := 2.0

func _ready() -> void:
	randomize()
	var cam := Camera2D.new()
	cam.position = Vector2(640, 360)
	add_child(cam)
	var cm := CanvasModulate.new()
	cm.color = Color(0.04, 0.04, 0.07)
	add_child(cm)
	add_light(Vector2(880, 270), 2.2, Color(0.75, 0.85, 1.0), 1.1)   # moon on the ledge
	add_light(Vector2(150, 600), 1.0, Color(1.0, 0.7, 0.4), 0.9)     # small fire at the player
	var ol := CanvasLayer.new()
	ol.layer = 2
	add_child(ol)
	ov = Node2D.new()
	ov.draw.connect(_draw_ov)
	ol.add_child(ov)
	var ml := CanvasLayer.new()
	ml.layer = 5
	add_child(ml)
	manga_rect = ColorRect.new()
	manga_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	manga_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var mat := ShaderMaterial.new()
	mat.shader = load("res://shaders/manga_tone.gdshader")
	manga_rect.material = mat
	manga_rect.visible = false
	ml.add_child(manga_rect)
	var fl := CanvasLayer.new()
	fl.layer = 6
	add_child(fl)
	flash_rect = ColorRect.new()
	flash_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	flash_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	flash_rect.color = Color(1, 1, 1, 0)
	fl.add_child(flash_rect)
	var hl := CanvasLayer.new()
	hl.layer = 10
	add_child(hl)
	var hud := Label.new()
	hud.position = Vector2(16, 12)
	hud.text = "LMB shoot   Q whistle bait   E stone bait   V ripple cue   T manga tone   R reset\nListen. Shoot the voice, not the dark."
	hl.add_child(hud)
	caption = Label.new()
	# No anchors here: the parent is a CanvasLayer, not a Control, so an anchor
	# preset would offset the position off-screen and hide every caption.
	caption.position = Vector2(340, 640)
	caption.size = Vector2(600, 40)
	caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	caption.add_theme_font_size_override("font_size", 24)
	caption.modulate.a = 0.0
	hl.add_child(caption)
	enemies = [
		{"pos": Vector2(480, 430), "state": "hidden", "talk": true, "tricked": {"whistle": 0, "stone": 0}},
		{"pos": Vector2(660, 540), "state": "hidden", "talk": true, "tricked": {"whistle": 0, "stone": 0}},
		{"pos": Vector2(870, 440), "state": "hidden", "talk": true, "tricked": {"whistle": 0, "stone": 0}},
		{"pos": Vector2(1010, 470), "state": "hidden", "talk": false, "tricked": {"whistle": 0, "stone": 0}},
	]

func add_light(pos: Vector2, sc: float, col: Color, energy: float) -> void:
	var g := Gradient.new()
	g.offsets = PackedFloat32Array([0.0, 1.0])
	g.colors = PackedColorArray([Color(1, 1, 1, 1), Color(1, 1, 1, 0)])
	var t := GradientTexture2D.new()
	t.gradient = g
	t.width = 256
	t.height = 256
	t.fill = GradientTexture2D.FILL_RADIAL
	t.fill_from = Vector2(0.5, 0.5)
	t.fill_to = Vector2(1.0, 0.5)
	var l := PointLight2D.new()
	l.texture = t
	l.texture_scale = sc
	l.color = col
	l.energy = energy
	l.position = pos
	add_child(l)

func snd(sound_name: String, pos: Vector2, vol_db: float = 0.0) -> void:
	if not cache.has(sound_name):
		cache[sound_name] = load("res://audio/%s.wav" % sound_name)
	var p := AudioStreamPlayer2D.new()
	p.stream = cache[sound_name]
	p.position = pos
	p.volume_db = vol_db
	p.max_distance = 4000.0
	p.attenuation = 0.6
	add_child(p)
	p.play()
	p.finished.connect(p.queue_free)

func say(text: String) -> void:
	caption.text = text
	caption.modulate.a = 1.0
	var tw := create_tween()
	tw.tween_interval(1.6)
	tw.tween_property(caption, "modulate:a", 0.0, 0.8)

func add_ripple(pos: Vector2, radius: float, col: Color, optional: bool) -> void:
	ripples.append({"pos": pos, "t": 0.0, "max": radius, "c": col, "opt": optional})

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		shoot(get_global_mouse_position())
	elif event is InputEventKey and event.pressed and not event.echo:
		match event.keycode:
			KEY_Q: bait("whistle", get_global_mouse_position())
			KEY_E: bait("stone", get_global_mouse_position())
			KEY_V: ripple_on = not ripple_on
			KEY_T: manga_rect.visible = not manga_rect.visible
			KEY_R: get_tree().reload_current_scene()

func bait(kind: String, pos: Vector2) -> void:
	if cleared:
		return
	snd("whistle" if kind == "whistle" else "clatter", pos, -2.0)
	add_ripple(pos, 70.0, Color(1.0, 0.9, 0.5, 0.9), false)
	for e in enemies:
		if e.state != "hidden" or not e.talk:
			continue
		if e.pos.distance_to(pos) > 460.0:
			continue
		e.tricked[kind] += 1
		if e.tricked[kind] <= 2:
			shout(e)

func shout(e: Dictionary) -> void:
	await get_tree().create_timer(0.6).timeout
	if e.state != "hidden":
		return
	snd("shout", e.pos, 4.0)
	add_ripple(e.pos, 90.0, Color(1.0, 0.4, 0.3, 0.9), true)
	say("\"%s\"" % SHOUTS[randi() % SHOUTS.size()])

func shoot(pos: Vector2) -> void:
	if cleared:
		return
	snd("shot", player_pos, -6.0)
	arrows.append({"to": pos, "t": 0.15})
	if not boulder_fallen and boulder_rect.grow(14.0).has_point(pos):
		drop_boulder()
		return
	for e in enemies:
		if e.state == "hidden" and pos.distance_to(e.pos) < 36.0:
			blind(e)
			return
	snd("thud", pos, -8.0)
	add_ripple(pos, 40.0, Color(1, 1, 1, 0.5), false)

func blind(e: Dictionary) -> void:
	e.state = "blinded"
	snd("hit", e.pos, 2.0)
	flash_rect.color.a = 0.9
	create_tween().tween_property(flash_rect, "color:a", 0.0, 0.18)
	say("Blinded. Not killed.")
	check_clear()

func drop_boulder() -> void:
	boulder_fallen = true
	snd("rumble", boulder_drop, 4.0)
	await get_tree().create_timer(0.8).timeout
	snd("hit", boulder_drop, 4.0)
	var caught := 0
	for e in enemies:
		if e.state == "hidden" and e.pos.distance_to(boulder_drop) < 110.0:
			e.state = "buried"
			caught += 1
	say("The boulder falls." if caught > 0 else "The boulder falls on nothing.")
	check_clear()

func check_clear() -> void:
	for e in enemies:
		if e.state == "hidden":
			return
	cleared = true
	say("Grey-box cleared. Press R to reset.")

func _process(delta: float) -> void:
	for r in ripples:
		r.t += delta
	ripples = ripples.filter(func(r): return r.t < 0.9)
	for a in arrows:
		a.t -= delta
	arrows = arrows.filter(func(a): return a.t > 0.0)
	for p in puffs:
		p.t += delta
	puffs = puffs.filter(func(p): return p.t < 2.0)
	bird_timer -= delta
	if bird_timer <= 0.0 and not boulder_fallen:
		bird_timer = randf_range(3.0, 5.0)
		snd("chirp", bird_pos, -2.0)
		add_ripple(bird_pos, 50.0, Color(0.6, 0.9, 1.0, 0.8), true)
	puff_timer -= delta
	if puff_timer <= 0.0:
		puff_timer = 2.5
		for e in enemies:
			if e.state == "hidden" and not e.talk:
				puffs.append({"pos": e.pos + Vector2(randf_range(-40, 40), randf_range(30, 50)), "t": 0.0})
	queue_redraw()
	ov.queue_redraw()

func _draw() -> void:
	draw_rect(Rect2(0, 0, 1280, 720), Color(0.26, 0.23, 0.21))
	draw_rect(Rect2(770, 240, 220, 24), Color(0.38, 0.33, 0.3))
	if not boulder_fallen:
		draw_circle(boulder_rect.get_center(), 44.0, Color(0.55, 0.52, 0.5))
		draw_circle(bird_pos, 10.0, Color(0.85, 0.8, 0.7))
		draw_colored_polygon(PackedVector2Array([bird_pos + Vector2(8, -3), bird_pos + Vector2(20, 1), bird_pos + Vector2(8, 4)]), Color(0.9, 0.6, 0.2))
	else:
		for i in 5:
			draw_circle(boulder_drop + Vector2(i * 16 - 32, (i % 2) * 8), 18.0 - i, Color(0.5, 0.47, 0.45))
	var c := Color(0.8, 0.75, 0.68)
	draw_circle(player_pos + Vector2(0, -34), 10.0, c)
	draw_rect(Rect2(player_pos + Vector2(-9, -24), Vector2(18, 40)), c)
	draw_arc(player_pos + Vector2(16, -10), 26.0, -1.2, 1.2, 16, c, 3.0)

func _draw_ov() -> void:
	for a in arrows:
		ov.draw_line(player_pos + Vector2(16, -10), a.to, Color(1, 1, 1, a.t / 0.15), 2.0)
	for r in ripples:
		if r.opt and not ripple_on:
			continue
		var k: float = r.t / 0.9
		ov.draw_arc(r.pos, r.max * k, 0.0, TAU, 48, Color(r.c.r, r.c.g, r.c.b, r.c.a * (1.0 - k)), 2.0)
	for p in puffs:
		ov.draw_circle(p.pos, 6.0 + p.t * 10.0, Color(0.8, 0.75, 0.65, 0.35 * (1.0 - p.t / 2.0)))
	for e in enemies:
		if e.state == "hidden":
			continue
		var col := Color(0.95, 0.95, 0.95) if e.state == "blinded" else Color(0.45, 0.4, 0.38)
		ov.draw_circle(e.pos + Vector2(0, -34), 10.0, col)
		ov.draw_rect(Rect2(e.pos + Vector2(-9, -24), Vector2(18, 40)), col)
		if e.state == "blinded":
			for i in 6:
				var ang := i * TAU / 6.0
				ov.draw_line(e.pos + Vector2(0, -34) + Vector2(cos(ang), sin(ang)) * 14.0, e.pos + Vector2(0, -34) + Vector2(cos(ang), sin(ang)) * 26.0, Color.WHITE, 2.0)
