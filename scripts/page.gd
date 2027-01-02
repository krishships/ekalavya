extends Node2D
## Act I. One painted panel at a time; the page turns when you leave it.
## This script owns the level, the combat referee and the flow between panels.

const Kit := preload("res://scripts/art/kit.gd")
const Pal := preload("res://scripts/art/pal.gd")

const PANEL_W := 640.0
const PANEL_H := 360.0
const FLOOR_Y := 320.0
const SAVE := "user://ekalavya.save"
const SOUNDS := {"jump": ["jump", 1.0], "step": ["tap", 1.0], "dash": ["power_up", 1.35], "slide": ["coin", 0.75],
	"hurt": ["hurt", 1.0], "bow_draw": ["tap", 0.6], "bow_loose": ["power_up", 1.5], "ready": ["coin", 1.6],
	"hit": ["explosion", 1.3], "block": ["tap", 1.8], "panel": ["coin", 1.0], "stick": ["tap", 0.8]}

## One screen per panel. floor = [x0, x1]; ledges = [x, y, w]; drop = the hole in
## the floor you fall through; enemies = [type, x, y, left, right].
const PANELS := [
	{"pal": "dusk", "line": "Eleven days of road. The gate is taller than the sky.",
	 "name": "THE ROAD", "ice": false, "exit": "left", "entry": Vector2(566, 290),
	 "floor": [0.0, 640.0],
	 "ledges": [[120, 280, 64], [240, 240, 64], [360, 280, 64], [480, 240, 64]],
	 "pillars": [], "drop": Rect2(), "wall": false, "enemies": []},

	{"pal": "snow", "line": "My father's bow waits in the snow.",
	 "name": "SNOW LINE + BOW", "ice": true, "exit": "down", "entry": Vector2(566, 290),
	 "floor": [120.0, 640.0],
	 "ledges": [[200, 280, 64], [320, 240, 64], [440, 280, 64], [540, 240, 64]],
	 "pillars": [], "drop": Rect2(-60, 336, 180, 120), "wall": false, "enemies": []},

	{"pal": "grove", "line": "The forest is not empty. Something watches back.",
	 "name": "THE GALLERY", "ice": false, "exit": "right", "entry": Vector2(40, -50),
	 "floor": [0.0, 640.0],
	 "ledges": [[90, 280, 64], [210, 240, 64], [330, 200, 64], [450, 240, 64], [560, 280, 64]],
	 "pillars": [], "drop": Rect2(), "wall": false, "enemies": [["preta", 210, 240, 150, 270], ["leaper", 450, 240, 390, 510]]},

	{"pal": "ice", "line": "No teacher. Only the cold, and the count of my breaths.",
	 "name": "THE CLIMB", "ice": true, "exit": "down", "entry": Vector2(60, 290),
	 "floor": [0.0, 520.0],
	 "ledges": [[90, 280, 64], [210, 240, 64], [330, 200, 64], [450, 240, 64]],
	 "pillars": [2], "drop": Rect2(520, 336, 140, 120), "wall": false, "enemies": []},

	{"pal": "temple", "line": "Lamps for a god who never looked at me.",
	 "name": "THE LAST CLIMB", "ice": false, "exit": "left", "entry": Vector2(40, -50),
	 "floor": [0.0, 640.0],
	 "ledges": [[110, 280, 64], [230, 240, 64], [350, 200, 64], [470, 240, 64], [560, 280, 64]],
	 "pillars": [], "drop": Rect2(), "wall": false, "enemies": []},

	{"pal": "blood", "line": "The barking. It will not stop.",
	 "name": "THE LAST PANEL", "ice": false, "exit": "none", "entry": Vector2(566, 290),
	 "floor": [0.0, 640.0],
	 "ledges": [[90, 280, 64], [210, 240, 64], [330, 200, 64], [450, 240, 64], [330, 150, 64]],
	 "pillars": [2], "drop": Rect2(), "wall": false, "enemies": [["hound", 330, 320, 120, 520], ["leaper", 210, 240, 150, 270], ["preta", 450, 240, 390, 510]]},
	{"pal": "dawn", "line": "Again before dawn. Again.",
	 "name": "II - THE RIDGE", "ice": false, "exit": "left", "entry": Vector2(566, 290),
	 "floor": [0.0, 640.0],
	 "ledges": [[110, 280, 64], [230, 240, 64], [350, 200, 64], [470, 240, 64], [560, 280, 64]],
	 "pillars": [], "drop": Rect2(), "wall": false, "enemies": [["leaper", 350, 200, 250, 450]]},

	{"pal": "deep", "line": "Where there is no light, I shoot at sound.",
	 "name": "II - THE LONG DROP", "ice": true, "exit": "down", "entry": Vector2(566, 290),
	 "floor": [120.0, 640.0],
	 "ledges": [[220, 280, 64], [340, 240, 64], [460, 200, 64], [560, 240, 64]],
	 "pillars": [], "drop": Rect2(-60, 336, 180, 120), "wall": false, "enemies": []},

	{"pal": "banyan", "line": "He would not teach me. So the forest did.",
	 "name": "II - THE WATCHERS", "ice": false, "exit": "right", "entry": Vector2(40, -50),
	 "floor": [0.0, 640.0],
	 "ledges": [[90, 280, 64], [210, 240, 64], [330, 200, 64], [450, 240, 64], [560, 280, 64]],
	 "pillars": [], "drop": Rect2(), "wall": false, "enemies": [["leaper", 210, 240, 150, 270], ["leaper", 450, 240, 390, 510]]},

	{"pal": "fungus", "line": "My arm aches. Good.",
	 "name": "II - THE SHAFT", "ice": false, "exit": "down", "entry": Vector2(60, 290),
	 "floor": [0.0, 520.0],
	 "ledges": [[90, 280, 64], [210, 240, 64], [330, 200, 64], [450, 240, 64]],
	 "pillars": [2], "drop": Rect2(520, 336, 140, 120), "wall": true, "enemies": []},

	{"pal": "ruins", "line": "Clay remembers the shape of my hands.",
	 "name": "II - THE SEALS", "ice": false, "exit": "left", "entry": Vector2(40, -50),
	 "floor": [0.0, 640.0],
	 "ledges": [[110, 280, 64], [230, 240, 64], [350, 200, 64], [470, 240, 64], [560, 280, 64]],
	 "pillars": [], "drop": Rect2(), "wall": false, "enemies": [["preta", 350, 200, 250, 450]]},

	{"pal": "storm", "line": "Master. Look at me now.",
	 "name": "II - THE LAST WALL", "ice": false, "exit": "none", "entry": Vector2(566, 290),
	 "floor": [0.0, 640.0],
	 "ledges": [[90, 280, 64], [210, 240, 64], [330, 200, 64], [450, 240, 64], [330, 150, 64]],
	 "pillars": [2], "drop": Rect2(), "wall": false, "enemies": [["guru", 330, 320, 120, 520], ["leaper", 210, 240, 150, 270]]},
]

## where the map draws each panel: the same page, two columns, read right to left
const MAP_RECTS := [
	Rect2(430, 12, 300, 120), Rect2(110, 12, 300, 120),
	Rect2(110, 144, 300, 120), Rect2(430, 144, 300, 120),
	Rect2(430, 276, 300, 120), Rect2(110, 276, 300, 120),
]

var cur_panel := 0
var visited: Array = []
var player: CharacterBody2D
var camera: Camera2D
var backdrop: Node2D
var terrain: Node2D
var fx: Node2D
var hud: CanvasLayer
var enemies: Array = []
var hazards: Array = []
var arrows: Array = []
var barriers: Array = []
var solids: Array = []
var boss: Node = null
var has_bow := false
var score := 0
var chain := 0
var deaths := 0
var shots := 0
var ammo := 6
var _last_alive := 0
var hits := 0
var play_time := 0.0

var _pool: Array = []
var _bodies: Array = []
var _chest: Node2D
var _busy := false
var _cleared := false
var _ended := false
var _shake := 0.0
var _hurt_fx := 0.0
var _focus_fx := 0.0
var _hitstop := 0.0
var _chain_t := 0.0
var _trail_t := 0.0
var _shake_on := true
var _volume := 80
var _post: ShaderMaterial
var _ambient: CanvasModulate
var _voices: Array = []
var _voice := 0
var _streams: Dictionary = {}
var _map: Control
var _music: AudioStreamPlayer


static func setup_input() -> void:
	var keys := {"move_left": [KEY_A, KEY_LEFT], "move_right": [KEY_D, KEY_RIGHT], "aim_up": [KEY_W, KEY_UP],
		"aim_down": [KEY_S, KEY_DOWN], "jump": [KEY_SPACE, KEY_Z], "dash": [KEY_SHIFT, KEY_C, KEY_K], "bow": [KEY_X, KEY_J]}
	var pad := {"move_left": JOY_BUTTON_DPAD_LEFT, "move_right": JOY_BUTTON_DPAD_RIGHT, "aim_up": JOY_BUTTON_DPAD_UP,
		"aim_down": JOY_BUTTON_DPAD_DOWN, "jump": JOY_BUTTON_A, "dash": JOY_BUTTON_B, "bow": JOY_BUTTON_X}
	var axes := {"move_left": [JOY_AXIS_LEFT_X, -1.0], "move_right": [JOY_AXIS_LEFT_X, 1.0],
		"aim_up": [JOY_AXIS_LEFT_Y, -1.0], "aim_down": [JOY_AXIS_LEFT_Y, 1.0]}
	for action in keys:
		if InputMap.has_action(action):
			continue
		InputMap.add_action(action, 0.4)
		for k in keys[action]:
			var e := InputEventKey.new()
			e.physical_keycode = k
			InputMap.action_add_event(action, e)
		var b := InputEventJoypadButton.new()
		b.button_index = pad[action]
		InputMap.action_add_event(action, b)
		if axes.has(action):
			var m := InputEventJoypadMotion.new()
			m.axis = axes[action][0]
			m.axis_value = axes[action][1]
			InputMap.action_add_event(action, m)


func _ready() -> void:
	setup_input()
	var cfg := preload("res://scripts/settings.gd").read_cfg()
	_shake_on = bool(cfg["shake"])
	_volume = int(cfg["volume"])
	visited.resize(PANELS.size())
	visited.fill(false)

	for s in SOUNDS:
		_streams[s] = load("res://assets/sounds/%s.wav" % SOUNDS[s][0])
	for i in 8:
		var a := AudioStreamPlayer.new()
		add_child(a)
		_voices.append(a)

	backdrop = preload("res://scripts/art/backdrop.gd").new()
	add_child(backdrop)
	_ambient = CanvasModulate.new()
	add_child(_ambient)
	terrain = preload("res://scripts/art/terrain.gd").new()
	add_child(terrain)
	for i in 12:
		var body := StaticBody2D.new()
		var cs := CollisionShape2D.new()
		cs.shape = RectangleShape2D.new()
		cs.disabled = true
		body.add_child(cs)
		add_child(body)
		_pool.append([body, cs])

	player = preload("res://scripts/player.gd").new()
	add_child(player)
	var aim := preload("res://scripts/aim_line.gd").new()
	aim.player = player
	aim.page = self
	aim.z_index = 4
	add_child(aim)
	Kit.light(player, Vector2(0, -30), 120.0, Color(1.0, 0.88, 0.7), 0.5)
	player.loosed.connect(_on_loosed)
	player.hurt.connect(_on_hurt)
	player.died.connect(_on_died)
	player.dodged.connect(_on_dodged)
	player.landed.connect(func(): fx.dust(player.global_position); _shake = maxf(_shake, 1.2))
	player.dashed.connect(func(): fx.ring(player.global_position + Vector2(0, -26), Color(1, 0.85, 0.6, 0.7), 22.0))
	player.sound.connect(play)

	fx = preload("res://scripts/fx.gd").new()
	add_child(fx)

	camera = Camera2D.new()
	camera.position = Vector2(PANEL_W, PANEL_H) * 0.5
	add_child(camera)
	camera.make_current()

	var post_layer := CanvasLayer.new()
	post_layer.layer = 3
	add_child(post_layer)
	var rect := ColorRect.new()
	rect.size = Vector2(PANEL_W, PANEL_H)
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_post = ShaderMaterial.new()
	_post.shader = preload("res://shaders/post.gdshader")
	rect.material = _post
	post_layer.add_child(rect)

	hud = preload("res://scripts/hud.gd").new()
	hud.page = self
	add_child(hud)

	var map_layer := CanvasLayer.new()
	map_layer.layer = 8
	add_child(map_layer)
	_map = Control.new()
	_map.set_script(load("res://scripts/map_screen.gd"))
	_map.set("page", self)
	map_layer.add_child(_map)

	_music = AudioStreamPlayer.new()
	var stream: AudioStream = load("res://assets/music/time_for_adventure.mp3")
	if stream is AudioStreamMP3:
		stream.loop = true
	_music.stream = stream
	_music.volume_db = -26.0 + _volume * 0.14
	add_child(_music)
	_music.play()

	var sv := _load_save()
	if sv.has("panel"):
		visited = sv.get("visited", visited)
		has_bow = bool(sv.get("bow", false))
		_load_panel(clampi(int(sv["panel"]), 0, PANELS.size() - 1))
	else:
		_load_panel(0)
	hud.hint("A/D move  -  SPACE jump  -  SHIFT dash  -  S slide  -  hold X or mouse to draw, release to loose  -  M map", 10.0)


func play(id: String, vol := -8.0, pitch := 1.0) -> void:
	var a: AudioStreamPlayer = _voices[_voice]
	_voice = (_voice + 1) % _voices.size()
	a.stream = _streams.get(id)
	a.volume_db = vol + linear_to_db(maxf(0.01, _volume / 80.0))
	a.pitch_scale = pitch * float(SOUNDS[id][1])
	a.play()


# ------------------------------------------------------------------ panels

func _load_panel(i: int, full_heal := false) -> void:
	for b in _bodies:
		if is_instance_valid(b):
			b.queue_free()
	for a in arrows:
		if is_instance_valid(a):
			a.kill()
	_bodies.clear()
	arrows.clear()
	enemies.clear()
	hazards.clear()
	barriers.clear()
	boss = null
	_chest = null
	_cleared = false
	cur_panel = i
	var p: Dictionary = PANELS[i]
	if i > 1:
		has_bow = true                      # never strand a save without the bow
	player.has_bow = has_bow

	solids.clear()
	var fl: Array = p["floor"]
	solids.append({"rect": Rect2(fl[0], FLOOR_Y, fl[1] - fl[0], 28.0), "one_way": false})
	for k in p["ledges"].size():
		var l: Array = p["ledges"][k]
		if p["pillars"].has(k):
			solids.append({"rect": Rect2(l[0] - l[2] * 0.5, l[1], l[2], FLOOR_Y - 70.0 - l[1]), "one_way": false})
		else:
			solids.append({"rect": Rect2(l[0] - l[2] * 0.5, l[1] - 6.0, l[2], 12.0), "one_way": true})
	if i == 1 and not has_bow:
		# the way down stays sealed until the bow is taken
		solids.append({"rect": Rect2(-60, FLOOR_Y, 180, 28), "one_way": false, "seal": true})
	_apply_solids()

	var pal := Pal.get_pal(p["pal"])
	backdrop.build(p["pal"], 100 + i * 17)
	_ambient.color = Color.WHITE.lerp(pal["mid"], 0.16)
	terrain.build(pal, solids, p["ice"], p["exit"], p["drop"], i)
	terrain.markers.sealed = i == 1 and not has_bow

	for e in p["enemies"]:
		_spawn_foe(e)
	if p["wall"]:
		var bar := StaticBody2D.new()
		bar.set_script(load("res://scripts/barrier.gd"))
		bar.setup(Vector2(330, FLOOR_Y), Vector2(26, 86))
		bar.light_mask = 2
		add_child(bar)
		barriers.append(bar)
		_bodies.append(bar)
	if i == 1 and not has_bow:
		var cl: Array = p["ledges"][2]
		_chest = Node2D.new()
		_chest.set_script(load("res://scripts/pickup_art.gd"))
		_chest.set("kind", "bow")
		_chest.position = Vector2(cl[0], cl[1] - 28.0)
		add_child(_chest)
		_bodies.append(_chest)
		Kit.glow(_chest, Vector2.ZERO, 44.0, Color(1.0, 0.8, 0.4, 0.6))

	player.reset(p["entry"], -1 if p["exit"] == "left" else 1, full_heal or boss != null)
	if not visited[i]:
		visited[i] = true
		player.hp = mini(player.HP_MAX, player.hp + 1)
		play("panel", -12.0)
	hud.title(p["name"], p["line"])
	_save()


func _apply_solids() -> void:
	for q in _pool:
		q[1].disabled = true
	for s in solids.size():
		var r: Rect2 = solids[s]["rect"]
		var body: StaticBody2D = _pool[s][0]
		var cs: CollisionShape2D = _pool[s][1]
		body.position = r.get_center()
		(cs.shape as RectangleShape2D).size = r.size
		cs.one_way_collision = solids[s]["one_way"]
		cs.one_way_collision_margin = 6.0
		cs.disabled = false
		if solids[s]["one_way"]:
			body.set_meta("one_way", true)
		elif body.has_meta("one_way"):
			body.remove_meta("one_way")


func _spawn_foe(e: Array) -> void:
	var kinds := {"preta": "patrol", "leaper": "hopper", "hound": "boss", "guru": "boss"}
	var en := Area2D.new()
	en.set_script(load("res://scripts/enemy.gd"))
	en.setup(e[1], e[2] - 2.0, e[3], e[4], kinds[e[0]])
	en.light_mask = 2
	add_child(en)
	enemies.append(en)
	_bodies.append(en)
	if en.is_boss:
		boss = en
		en.title = "SHVANA, THE HOUND" if e[0] == "hound" else "THE CLAY GURU"


func _goto_panel(i: int, full_heal := false) -> void:
	if _busy or i < 0 or i >= PANELS.size():
		return
	_busy = true
	player.locked = true
	await _wipe(0.0, 1.0, 0.25)
	_load_panel(i, full_heal)
	await _wipe(1.0, 0.0, 0.35)
	player.locked = false
	_busy = false


func _wipe(from: float, to: float, time: float) -> void:
	var tw := create_tween().set_ignore_time_scale(true)
	tw.tween_method(func(v: float): _post.set_shader_parameter("wipe", v), from, to, time)
	await tw.finished


# ------------------------------------------------------------------ combat

func _on_loosed(from: Vector2, vel: Vector2, grav: float, full: bool) -> void:
	if ammo <= 0:
		return
	ammo -= 1
	shots += 1
	spawn_arrow(from, vel, grav, 0, full)
	fx.ring(from, Color(1, 0.85, 0.5, 0.8), 18.0 if full else 9.0)
	if full:
		_shake = maxf(_shake, 2.0)


func spawn_arrow(from: Vector2, vel: Vector2, grav: float, team: int, full := false) -> void:
	var a := preload("res://scripts/arrow.gd").new()
	add_child(a)
	a.setup(self, from, vel, grav, team, full)
	arrows.append(a)


func arrow_vs_foes(arrow: Node2D, a: Vector2, b: Vector2) -> void:
	for other in arrows:
		if is_instance_valid(other) and other.team == 1 and not other.stuck and not other.dead and Kit.seg_circle(a, b, other.position, 9.0):
			fx.burst(other.position, Color("ffd98a"))
			play("block", -6.0)
			other.kill()
			player.focus = minf(1.0, player.focus + 0.15)
	for bar in barriers:
		if is_instance_valid(bar) and bar.alive and Rect2(bar.position + Vector2(-16, -bar.h), Vector2(32, bar.h)).has_point(b):
			fx.burst(b, Color("ffd98a"), 20)
			bar.die()
			_shake = 3.0
			arrow.kill()
			return
	for foe in enemies + hazards:
		if not is_instance_valid(foe) or foe.dead or arrow.hit_ids.has(foe.get_instance_id()):
			continue
		var best: Dictionary = {}
		for s in foe.hurt_shapes():
			if Kit.seg_circle(a, b, s["c"], s["r"] + 1.5) and (best.is_empty() or s["weak"]):
				best = s
		if best.is_empty():
			continue
		arrow.hit_ids[foe.get_instance_id()] = true
		if foe.receive(arrow, best) == "block":
			fx.burst(b, Color("ffe6a0"), 8)
			play("block", -4.0)
			arrow.kill()
			return
		_score_hit(b, best["weak"])
		if not arrow.full:
			arrow.kill()
			return


func arrow_vs_player(arrow: Node2D, a: Vector2, b: Vector2) -> void:
	var r: Rect2 = player.hurt_rect().grow(1.0)
	if (r.has_point(b) or r.has_point(a.lerp(b, 0.5))) and player.take_hit(a):
		arrow.kill()


## Where a flying arrow meets stone, or null. Ledges only catch it from above.
func terrain_hit(a: Vector2, b: Vector2) -> Variant:
	for s in solids:
		var r: Rect2 = s["rect"]
		if s["one_way"]:
			if a.y <= r.position.y and b.y >= r.position.y and b.y > a.y:
				var x := lerpf(a.x, b.x, (r.position.y - a.y) / (b.y - a.y))
				if x >= r.position.x and x <= r.end.x:
					return Vector2(x, r.position.y)
		elif r.has_point(b):
			return a.lerp(b, 0.7)
	return null


func arrow_stuck(arrow: Node2D) -> void:
	fx.dust(arrow.position)
	play("stick", -16.0)


func _score_hit(at: Vector2, weak: bool) -> void:
	hits += 1
	chain = chain + 1 if _chain_t > 0.0 else 1
	_chain_t = 2.0
	score += 100 * chain * (2 if weak else 1)
	player.focus = minf(1.0, player.focus + 0.1)
	fx.burst(at, Color("ffd98a") if weak else Color("fff2e0"), 16 if weak else 10)
	if weak:
		fx.word(at + Vector2(0, -12), "TRUE SHOT", Color("ffd98a"), 13)
	elif chain >= 2:
		fx.word(at + Vector2(0, -12), "CHAIN x%d" % chain, Color("ff9a7a"), 14)
	play("hit", -10.0, 1.0 + chain * 0.06)
	_hitstop = 0.07 if weak else 0.045
	_shake = maxf(_shake, 3.0 if weak else 2.0)


func _on_hurt() -> void:
	_hurt_fx = 1.0
	_shake = 5.0
	_hitstop = 0.09
	fx.burst(player.global_position + Vector2(0, -28), Color("ff5a4a"), 16)


func _on_dodged() -> void:
	fx.word(player.global_position + Vector2(0, -60), "PERFECT DODGE", Color("6fe6ff"), 13)
	fx.ring(player.global_position + Vector2(0, -26), Color("6fe6ff"), 40.0)
	play("ready", -8.0)
	_hitstop = 0.08


func _on_died() -> void:
	deaths += 1
	_busy = true
	await get_tree().create_timer(1.4, false, false, true).timeout
	await _wipe(0.0, 1.0, 0.4)
	_load_panel(cur_panel, true)
	await _wipe(1.0, 0.0, 0.4)
	_busy = false


# ------------------------------------------------------------------ frame

func _physics_process(delta: float) -> void:
	var real := delta / maxf(0.05, Engine.time_scale)
	_hitstop = maxf(0.0, _hitstop - real)
	var slow: bool = player.wants_slow()
	if slow:
		player.focus = maxf(0.0, player.focus - real * 0.42)
	else:
		player.focus = minf(1.0, player.focus + real * 0.07)
	Engine.time_scale = 0.06 if _hitstop > 0.0 else (0.42 if slow else 1.0)
	_chain_t -= delta
	play_time += real
	arrows = arrows.filter(func(a): return is_instance_valid(a) and not a.dead)
	player.on_ice = PANELS[cur_panel]["ice"] and player.global_position.y > FLOOR_Y - 8.0
	# no auto-aim: the shot goes exactly where the aim line points
	player.assist_target = Vector2.INF

	if _chest and player.global_position.distance_to(_chest.position + Vector2(0, 28)) < 36.0:
		_take_bow()
	if _busy or _ended or player.state == "dead":
		return

	var p: Dictionary = PANELS[cur_panel]
	var pos := player.global_position
	if p["exit"] == "none" and not _cleared:
		if enemies.filter(func(e): return is_instance_valid(e) and not e.dead).is_empty():
			_cleared = true
			_clear_panel()
	if pos.x < -20.0 or pos.x > PANEL_W + 20.0:
		if (pos.x < 0.0 and p["exit"] == "left") or (pos.x > 0.0 and p["exit"] == "right"):
			_goto_panel(cur_panel + 1)
		else:
			_fell()
	elif pos.y > PANEL_H + 30.0:
		var drop: Rect2 = p["drop"]
		if p["exit"] == "down" and pos.x >= drop.position.x and pos.x <= drop.end.x:
			_goto_panel(cur_panel + 1)
		else:
			_fell()


## Touch aiming: lean the shot toward the nearest enemy he is facing.
func _assist() -> Vector2:
	var from := player.global_position + Vector2(0, -40)
	var best := Vector2.INF
	for f in enemies:
		if is_instance_valid(f) and not f.dead:
			var c: Vector2 = f.hurt_shapes()[0]["c"]
			if signf(c.x - from.x) == player.facing and from.distance_to(c) < from.distance_to(best):
				best = c
	return best


func _take_bow() -> void:
	has_bow = true
	player.has_bow = true
	fx.burst(_chest.position, Color("ffd98a"), 30)
	fx.ring(_chest.position, Color("ffd98a"), 70.0)
	_chest.queue_free()
	_chest = null
	solids = solids.filter(func(s): return not s.get("seal", false))
	_apply_solids.call_deferred()
	terrain.markers.sealed = false
	play("ready", -4.0, 0.7)
	hud.title("THE BAMBOO BOW", "Hold to draw. Release to loose. A full draw breaks shields.")
	_save()


func _clear_panel() -> void:
	await get_tree().create_timer(1.4, false).timeout
	if cur_panel < PANELS.size() - 1:
		_goto_panel(cur_panel + 1)
	else:
		_ended = true
		player.locked = true
		var acc := 0 if shots == 0 else mini(100, int(100.0 * hits / shots))
		hud.show_end("Time %d:%02d    Falls %d    Accuracy %d%%    Score %d" % [int(play_time) / 60, int(play_time) % 60, deaths, acc, score])


func _fell() -> void:
	player.hp -= 1
	if player.hp <= 0:
		player.state = "dead"
		_on_died()
		return
	_hurt_fx = 1.0
	player.reset(PANELS[cur_panel]["entry"], player.facing, false)


func _process(delta: float) -> void:
	var alive_now := 0
	for f in enemies:
		if is_instance_valid(f) and not f.dead:
			alive_now += 1
	if alive_now < _last_alive:
		ammo = mini(ammo + 2, 12)   # a downed enemy returns two arrows
	_last_alive = alive_now
	var real := delta / maxf(0.05, Engine.time_scale)
	_shake = maxf(0.0, _shake - real * 14.0)
	_hurt_fx = maxf(0.0, _hurt_fx - real * 2.0)
	_focus_fx = move_toward(_focus_fx, 1.0 if player.wants_slow() else 0.0, real * 6.0)
	camera.offset = Vector2(randf_range(-1, 1), randf_range(-1, 1)) * _shake if _shake_on else Vector2.ZERO
	_post.set_shader_parameter("hurt", _hurt_fx)
	_post.set_shader_parameter("focus", _focus_fx)
	_post.set_shader_parameter("low_hp", 1.0 if player.hp == 1 else 0.0)
	backdrop.follow(player.global_position, delta)
	_trail_t -= delta
	if _trail_t <= 0.0:
		_trail_t = 0.03
		if player.state == "dash":
			fx.streak(player.global_position, player.facing)
		elif player.state == "slide":
			fx.dust(player.global_position, -player.facing)


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if not DisplayServer.is_touchscreen_available():
			player.mouse_draw = event.pressed
	elif event is InputEventKey and event.pressed and not event.echo:
		match event.keycode:
			KEY_M: _toggle_map()
			KEY_ESCAPE: to_menu()
			KEY_R:
				if not _busy and not _ended:
					_goto_panel(cur_panel, true)


func to_menu() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file("res://scenes/MainMenu.tscn")


func _exit_tree() -> void:
	Engine.time_scale = 1.0
	hud.release_all()


func _toggle_map() -> void:
	if _map.visible:
		_map.visible = false
		get_tree().paused = false
	else:
		_map.open(visited, cur_panel)
		Engine.time_scale = 1.0
		player.mouse_draw = false
		hud.release_all()
		get_tree().paused = true


func map_rects() -> Array:
	return MAP_RECTS


func _save() -> void:
	var f := FileAccess.open(SAVE, FileAccess.WRITE)
	if f:
		f.store_var({"panel": cur_panel, "visited": visited, "bow": has_bow})


func _load_save() -> Dictionary:
	if not FileAccess.file_exists(SAVE):
		return {}
	var f := FileAccess.open(SAVE, FileAccess.READ)
	var v = f.get_var() if f else {}
	return v if v is Dictionary else {}
