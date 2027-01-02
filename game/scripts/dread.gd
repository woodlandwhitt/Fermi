extends Node3D
## Keeps the farm wrong. Watches where you are and what you are doing, and now and then uses it.
## Nothing here ever happens twice. What comes next, and when, is up to Nerves, a small neural network that learns what gets to you.
var W: Node
var P: Node
var S: Node
var on := false
var nerve := Nerves.new()
var tricks: Array = []   # everything it can do to you, once each
var next_t := 20.0       # until the next one
var hard_t := 60.0       # until something is allowed to show itself
var was_hold := false
var lift := 0.0
var walk_t := 0.0
var was := ""
# the one who walks when you walk
var crumbs: Array = []
var ghost := 0.0         # how far behind you, in metres
var g_wait := 0.0
var g_last := 0.0
var g_stops := 0
var moving := false
var still_t := 0.0
# somebody standing where nobody was
var man: Node3D
var man_a: AnimationPlayer
var man_kind := ""
var man_mode := ""
var man_t := 0.0
var man_seen := 0.0
var man_o := {}
var man_l: OmniLight3D
var man_n: Neck
# the loft
var ab_t := 0.0
var ab_cool := 0.0
var ab_pos := Vector3.ZERO
var dust: CPUParticles3D
# the spring house
const FACE_Y := -0.055
var face: Node3D
var face_n: Neck
var face_lit := 0.0
var face_seen := 0.0
var face_l: OmniLight3D
var face_t := -1.0
var face_cool := 0.0
# the deer stand
var sitter: Node3D
var sit_gone := 0.0
# the coats
const HOOK_A := Vector3(1.06, 0.07, -1.25)
const HOOK_B := Vector3(0.38, 0.07, 1.20)
const HOOK_YAW := PI / 2
var co_t := -1.0         # how long you have been in there with it
var co_k := 0.0
var co_at := HOOK_A
var co_moved := false
var co_man: Node3D
var co_left: MeshInstance3D
var co_n: Neck
var extras: Array = []
# the gap in the evergreens, from the chair on the upstairs porch
var bal := -1
var bal_t := 0.0
var sw := 0
var dog := 0
var dog_t := 0.0
var horn_i := 0
# the fire
var ring := false
var ring_t := 0.0
func setup(story: Node) -> void:
	S = story; W = Game.world; P = Game.player; dust = CPUParticles3D.new(); dust.amount = 26; dust.lifetime = 1.8; dust.one_shot = true; dust.emitting = false; dust.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX; dust.emission_box_extents = Vector3(0.35, 0.01, 0.35); dust.direction = Vector3.DOWN; dust.spread = 8.0; dust.gravity = Vector3(0, -1.6, 0); dust.initial_velocity_max = 0.2; var q := QuadMesh.new(); q.size = Vector2(0.012, 0.012); var dm := Mats.plain(Color(0.55, 0.48, 0.36), 1.0); dm.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED; q.material = dm; dust.mesh = q; add_child(dust); Nerves.born(); Mind.wake(); _tricks(); P.hid.connect(hid); S.hush.called.connect(func(): if "mimic" in Game.seen and once("mimic2") or once("mimic"): _mimic(P.global_position, S.hush.position + Vector3(0, 1.6, 0)))
	W.grey.S = S; Game.set_meta("hush", S.hush)
var calm := 1.0           # stretches the waits when something else is already after you
func start(c := 1.0) -> void: on = true; calm = c; next_t = randf_range(16.0, 28.0) * c; hard_t = randf_range(40.0, 70.0) * c; crumbs.clear(); ghost = 0.0; ab_cool = 0.0; face_cool = 0.0; sit_gone = 0.0; nerve.last = 0.35; nerve.idle = 30.0
func stop() -> void:
	on = false; _dismiss(); ring = false; if sitter: sitter.visible = false
	_hide_face(); if co_man: co_man.visible = false
	co_t = -1.0; co_k = 0.0; for m in extras: if is_instance_valid(m): m.queue_free()
	extras.clear(); bal = -1
func once(id: String) -> bool:   # true the first time, in this game, and never again
	if id in Game.seen: return false
	Game.seen.append(id); return true
func quiet() -> bool: return Game.busy or Game.cine or Snd.talking > 0.0 or P.freeze or S.dying or Snd.still or Snd.hush > 0.12
func dark() -> bool: return W.cur.day < 0.5
func view(p: Vector3) -> bool: return P.cam.is_position_in_frustum(p)
func sees(p: Vector3, r: float) -> bool: return (p - P.cam.global_position).normalized().dot(-P.cam.global_basis.z) > r
func clear_to(p: Vector3) -> bool: var c: Vector3 = P.cam.global_position; var d := p - c; return get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(c, c + d * 0.97, 1, [P.get_rid()])).is_empty()
func later(t: float) -> void: await get_tree().create_timer(t, false).timeout
func _process(dt: float) -> void:
	if P == null or Game.hud == null: return
	nerve.step(dt); if not on: return
	var pp: Vector3 = P.global_position; var sp: String = W.space_at(pp + Vector3(0, 0.6, 0)); _window(dt, pp); _sitter(dt, pp); _coats(dt, pp); _man(dt, pp); _ring(dt, pp); _balcony(dt, pp); _dog(dt, pp); _swings(dt, pp); ab_cool -= dt
	if sp != was: was = sp; walk_t = 0.0
	if was_hold and not P.holding and not P.freeze: _breath(pp)
	was_hold = P.holding
	if quiet() or not dark() or P.hidden: return
	next_t -= dt; hard_t -= dt; _follow(dt, pp, sp); _above(dt, pp, sp)
	if next_t < 0.0 and man_mode == "" and face_t < 0.0 and ab_t <= 0.0: _choose(pp, sp)
## Of everything it has left, which would get to you most, here, now?
func _choose(pp: Vector3, sp: String) -> void:
	var inn: bool = W.inside(pp + Vector3(0, 0.6, 0)); var L: Array = []; var best := -1.0
	for q in tricks: if q[2] == inn and not q[0] in Game.seen and (not q[3] or hard_t < 0.0) and q[4].call(pp, sp): L.append([q, nerve.guess(q[1]) + (0.10 if q[3] else 0.0)]); best = maxf(best, L[-1][1])
	if L.is_empty(): next_t = 9.0; return
	var tot := 0.0; for e in L: e[1] = exp((e[1] - best) / 0.09); tot += e[1]
	var r := randf() * tot; var pick: Array = L[-1][0]; for e in L: r -= e[1]; if r <= 0.0: pick = e[0]; break
	Game.seen.append(pick[0]); next_t = calm * randf_range(0.8, 1.25) * lerpf(17.0, 58.0, nerve.last) * (0.75 if nerve.idle > 80.0 else 1.0)   # the harder you took the last one, the longer it leaves you to wait for the next
	if pick[3]: hard_t = calm * randf_range(45.0, 80.0)
	print_verbose("dread: ", pick[0]); now_id = pick[0]; pick[5].call(pp)
func hit(c: String) -> void: nerve.watch(c)
# ---------------------------------------------------------------- what it can do. name, kind, indoors, whether it shows itself, when, what
const PORCH := [Vector3(2.05, 2.04, 3.20), Vector3(0, 0, 1)]   # the glass door. Only once the cat has gone in
const WIN := [[Vector3(-4.6, 2.04, 5.43), Vector3(0, 0, 1)], [Vector3(-0.6, 2.04, 5.43), Vector3(0, 0, 1)], [Vector3(-5.93, 2.04, -1.4), Vector3(-1, 0, 0)], [Vector3(-5.93, 2.04, 3.3), Vector3(-1, 0, 0)], [Vector3(-4.4, 2.04, -3.68), Vector3(0, 0, -1)], [Vector3(-0.85, 2.04, -3.68), Vector3(0, 0, -1)], [Vector3(4.45, 2.04, 3.08), Vector3(0, 0, 1)], [Vector3(2.05, 2.04, 3.20), Vector3(0, 0, 1)],
	[Vector3(3.32, 1.76, -7.5), Vector3(-1, 0, 0)], [Vector3(8.23, 1.76, -6.55), Vector3(1, 0, 0)], [Vector3(5.95, 1.76, -9.73), Vector3(0, 0, -1)],
	[Vector3(-4.6, 4.8, 5.43), Vector3(0, 0, 1)], [Vector3(-2.8, 4.8, 5.43), Vector3(0, 0, 1)], [Vector3(-0.6, 4.8, 5.43), Vector3(0, 0, 1)], [Vector3(-5.93, 4.8, -1.4), Vector3(-1, 0, 0)], [Vector3(-5.93, 4.8, 3.3), Vector3(-1, 0, 0)], [Vector3(-4.4, 4.8, -3.68), Vector3(0, 0, -1)], [Vector3(-0.85, 4.8, -3.68), Vector3(0, 0, -1)], [Vector3(2.2, 4.8, -3.68), Vector3(0, 0, -1)], [Vector3(4.55, 4.8, -3.68), Vector3(0, 0, -1)]]
func _tricks() -> void:
	var yes := func(_p, _s): return true
	var back := func() -> Vector3: return (P.cam.global_basis.z * Vector3(1, 0, 1)).normalized()
	var ground := func(p, _s): return p.y > -0.5 and p.y < 1.5
	var ups := func(p, _s): return p.y > 2.5 and p.y < 5.0
	var near_lamp := func(p, _s): return _lamp_by(p) != ""
	tricks = [
		["over_walk", "above", true, false, ground, func(p): hit("above"); _steps_over(p + Vector3(0, 2.9, 0))],
		["over_run", "above", true, false, ground, func(p): hit("above"); _steps_over(p + Vector3(0, 2.9, 0), 11, 0.19, 1.32)],
		["over_drag", "above", true, false, func(p, _s): return p.y < 1.5, func(p): hit("above"); for i in 3: Snd.at("scrape_%d" % i, p + Vector3(1.5 - i * 1.2, 2.9, 0.5), 3.0, 22.0, 0.55); await later(1.5)],
		["attic_walk", "above", true, false, ups, func(p): hit("above"); _steps_over(p + Vector3(0, 2.6, 0), 7, 0.95, 0.8)],
		["glass_tap", "behind", true, false, yes, func(p): hit("behind"); Snd.at("glass_tap", _window_by(p)[0], 2.0, 14.0)],
		["glass_tap2", "behind", true, false, ups, func(p): hit("behind"); var w: Array = _window_by(p); for i in 3: Snd.at("glass_tap", w[0], 3.0, 14.0, 0.8); await later(0.5)],
		["door_shut", "door", true, false, func(p, _s): return _door_by(p, true) != null, func(p): hit("door"); _door_by(p, true).toggle(true, false, true)],
		["door_slam", "door", true, true, func(p, _s): return _door_by(p, true) != null, func(p): _door_by(p, true).slam(); hit("door"); P.shake = 0.25],
		["door_open", "door", true, false, func(p, _s): return _door_by(p, false) != null, func(p): hit("door"); _door_by(p, false).toggle(true, false, true)],
		["in_the_wardrobe", "thing", true, false, func(p, _s): return _hide_by(p, "ward") != Vector3.ZERO, func(p): hit("thing"); var h := _hide_by(p, "ward"); for i in 3: Snd.at("knock_slow", h, 3.0, 14.0, 0.85); await later(0.1); break],
		["in_the_wall", "behind", true, false, yes, func(p): hit("behind"); var f: Vector3 = P.cam.global_basis.x; for i in 5: Snd.at("scrape_%d" % (i % 4), P.global_position + f * 1.6 + Vector3(0, 1.3 - 0.2 * i, 0), -2.0, 9.0, randf_range(1.5, 1.9)); await later(randf_range(0.5, 0.9))],
		["lamp", "light", true, true, near_lamp, _lamp_trick],
		["mimic", "voice", true, false, func(_p, _s): return Game.flag("said_n101") or Game.chapter > 1, func(p): _mimic(p)],
		["nelly_up", "voice", true, false, ground, func(_p): hit("voice"); Snd.at("voice/m406", Vector3(-1.2, 4.9, 2.2), 3.0, 30.0); await later(3.2); if on and Snd.talking <= 0.0: W.once("n158")],
		["nelly_down", "voice", true, false, ups, func(_p): hit("voice"); Snd.at("voice/m406", Vector3(-1.7, -0.9, 0.2), 4.0, 34.0, 0.97)],
		["mom_sewing", "voice", true, false, ground, func(_p): hit("voice"); Snd.at("voice/r3", Vector3(2.4, 4.9, -2.0), 1.0, 30.0)],
		["tap", "thing", true, false, func(p, _s): return p.y < 1.5 and p.y > -0.5 and W.zone_of(P.cam.global_position) != "kitchen" and not (W.tap_s and W.tap_s.playing), func(_p): hit("thing"); W.tap()],
		["chairs", "thing", true, false, func(p, _s): return p.distance_to(Vector3(5.7, 0.2, -6.6)) > 6.0 and not view(Vector3(5.7, 1.0, -6.6)), _chairs],
		["hedge_walk", "far", false, true, func(p, _s): return p.z < 19.4 and p.z > 10.5 and p.x > -4.0 and p.x < 2.6, _hedge_walk],
		["mound_hand", "near", false, true, func(p, _s): var d: float = Vector2(p.x - W.things.mound.origin.x, p.z - W.things.mound.origin.z).length(); return d > 3.4 and d < 7.5, _mound_hand],
		["wall_sitter", "far", false, true, func(p, _s): var d: float = Vector2(p.x + 9.2, p.z - 20.7).length(); return d > 9.0 and d < 24.0 and not view(W.on(-9.2, 20.7, 1.0)), func(_p): var y: float = W.ground(-9.2, 20.7) + 0.09; _place(Vector3(-9.2, y, 20.62), "sit", "far", Vector3(-9.2, 0, 30.0), "ruth", {"y": y, "near": 7.0, "glow": 0.5})],
		["birds_up", "thing", false, true, func(p, _s): var b: Buzzards = W.homestead.buzz; return b.visible and b.at in ["barn", "house", "spring", "lane", "porch", "path"] and b.flushed <= 0.0 and b.birds[0].n.visible and b.birds[0].n.position.distance_to(p) < 30.0, _birds_up],
		["window_g", "near", true, true, func(p, _s): return p.y < 1.5 and p.y > -0.5, func(p): _at_window(p, "boy")],
		["window_u", "near", true, true, ups, func(p): _at_window(p, "farmer")],
		["window_m", "near", true, true, yes, func(p): _at_window(p, "meter")],
		["peek_parents", "far", true, true, func(p, _s): return p.y > 3.0 and p.y < 5.0 and p.x > -2.1 and p.x < 0.6 and not view(Vector3(-2.2, 4.9, -2.9)), func(_p): _peek("parents", Vector3(-2.52, 3.42, -2.45), PI / 2, Vector3(0, 0, 0.7), "ruth")],
		["peek_nell", "far", true, true, func(p, _s): return p.y > 3.0 and p.y < 5.0 and p.x > -2.1 and p.x < 0.6 and not view(Vector3(-2.2, 4.9, 2.6)), func(_p): _peek("nell", Vector3(-2.52, 3.42, 3.34), PI / 2, Vector3(0, 0, 0.7), "boy")],
		["peek_den", "far", true, true, func(p, _s): return p.z < -5.0 and not view(Vector3(5.2, 1.8, -3.5)), func(_p): _peek("", Vector3(5.83, 0.5, -3.28), PI, Vector3(0.7, 0, 0), "farmer")],
		["peek_hall", "far", true, true, func(p, _s): return p.y > 0.0 and p.y < 1.5 and p.z > 2.0 and p.x < 0.5 and not view(Vector3(-0.4, 2.0, 1.2)), func(_p): _peek("", Vector3(-0.98, 0.5, 0.86), 0.0, Vector3(-0.1, 0, -0.9), "ruth")],
		["top_of_stairs", "far", true, true, func(p, _s): return p.y > 0.0 and p.y < 1.2 and p.z > 1.3 and p.x < 0.5 and not view(Vector3(-1.68, 5.0, -2.7)), func(_p): _place(Vector3(-1.68, 3.42, -2.78), "stand_c", "wait", Vector3(-1.68, 0, 3.0), "ruth", {"y": 3.42, "hold": 1.0, "glow": 0.8, "go": Vector3(1.3, 0, 0), "cat": "far", "after": "over", "wait": 50.0, "low": true})],
		["flash_in", "near", true, true, func(_p, _s): return P.light_on, func(p): _flash(p, -P.cam.global_basis.z * Vector3(1, 0, 1))],
		["feet", "far", true, true, func(p, _s): return p.y < -1.5 and p.x > 0.6 and not view(Vector3(3.0, -1.6, 2.2)) and p.distance_to(Vector3(3, -2.1, 2.3)) > 2.2, func(_p): _place(Vector3(3.05, -2.1, 2.56), "stand", "wait", Vector3(3.05, 0, 0.0), "ruth", {"y": -2.1, "hold": 2.6, "glow": 0.35, "cat": "far", "close": 1.5, "sting": "", "snd": "cloth"})],
		# ---- outdoors
		["lull", "behind", false, false, func(_p, _s): return S.hush.st == S.hush.OFF, func(p): hit("behind"); _lull(p, back.call())],
		["twig", "behind", false, false, yes, func(p): hit("behind"); var b: Vector3 = back.call(); Snd.at("twig_%d" % (randi() % 4), W.on(p.x + b.x * 3.6, p.z + b.z * 3.6, 0.1), 5.0, 24.0, 0.85)],
		["two_steps", "behind", false, false, yes, func(p): hit("behind"); var b: Vector3 = back.call(); Snd.at("step_leaves_2", W.on(p.x + b.x * 5.0, p.z + b.z * 5.0), 1.0, 20.0, 0.7); await later(0.55); Snd.at("step_leaves_4", W.on(p.x + b.x * 4.1, p.z + b.z * 4.1), 2.0, 20.0, 0.7)],
		["woods_dad", "voice", false, false, yes, func(p): hit("voice"); Snd.at("voice/m406", p + (Vector3(8, 0, -60) - p).normalized() * 24.0 + Vector3(0, 1.5, 0), 3.0, 46.0)],
		["woods_mom", "voice", false, false, yes, func(p): hit("voice"); Snd.at("voice/r4", p + (Vector3(-20, 0, -60) - p).normalized() * 20.0 + Vector3(0, 1.5, 0), 2.0, 46.0)],
		["mimic_out", "voice", false, false, func(_p, _s): return Game.flag("said_n101"), func(p): hit("voice"); var b: Vector3 = back.call(); Snd.at("voice/n101", W.on(p.x + b.x * 17.0, p.z + b.z * 17.0, 1.5), 4.0, 50.0, 0.99)],
		["howl", "voice", false, false, yes, func(p): hit("voice"); Snd.at("howl_far", p + Vector3(randf_range(-30, 30), 4, -70), 2.0, 130.0)],
		["snort", "behind", false, false, yes, func(p): hit("behind"); var b: Vector3 = back.call(); Snd.at("snort", W.on(p.x + b.x * 9.0, p.z + b.z * 9.0, 1.0), 5.0, 50.0)],
		["far_a", "far", false, true, yes, func(p): _far(p, "farmer")], ["far_b", "far", false, true, yes, func(p): _far(p, "hunter")], ["far_c", "far", false, true, yes, func(p): _far(p, "boy")], ["far_d", "far", false, true, yes, func(p): _far(p, "meter")],
		["crawler", "far", false, true, func(_p, s): return s in ["yard", "woods", "field"], _crawler],
		["balcony", "far", false, true, func(p, _s): return p.z > 9.0 and p.z < 30.0 and absf(p.x) < 16.0 and not view(Vector3(3.4, 5.0, 4.9)), func(_p): _place(Vector3(3.4, 3.42, 4.95), "stare", "far", P.global_position, "ruth", {"y": 3.42, "glow": 0.5, "near": 6.0})],
		["headlights", "near", false, true, func(p, _s): return p.z > 8.0 and p.z < 26.0 and p.x > -14.0 and p.x < 6.0 and W.things.suv.visible and Game.chapter in [1, 2], _headlights],
		["flash_out", "near", false, true, func(_p, _s): return P.light_on, func(p): _flash(p, -P.cam.global_basis.z * Vector3(1, 0, 1))]]
func _lamp_by(p: Vector3) -> String:
	for k in W.lamps: if W.power and W.lamps[k].on and W.lamps[k].n.global_position.distance_to(p + Vector3(0, 1.6, 0)) < 4.6 and absf(W.lamps[k].n.global_position.y - p.y - 2.0) < 1.6 and not k in ["rear", "porch", "side", "dog"]: return k
	return ""
func _door_by(p: Vector3, open: bool) -> Door:   # one you can't see from here
	var best: Door = null; var bd := 9.0
	for k in W.doors: var d: Door = W.doors[k]; if d.is_open == open and d.lock == "" and not k in ["front", "rear", "side", "den", "balcony", "crawl", "back"] and absf(d.global_position.y - p.y) < 1.2 and not view(d.middle()): var q := d.middle().distance_to(p); if q > 1.8 and q < bd: bd = q; best = d
	return best
func _hide_by(p: Vector3, kind: String) -> Vector3:
	for h in W.hides: if kind in h[0] and h[1].distance_to(p + Vector3(0, 1.4, 0)) < 5.0 and h[1].distance_to(p) > 1.5: return h[1]
	return Vector3.ZERO
func _window_by(p: Vector3) -> Array:
	var b: Array = WIN[0]; for w in WIN: if (w[0] as Vector3).distance_to(p + Vector3(0, 1.4, 0)) < (b[0] as Vector3).distance_to(p + Vector3(0, 1.4, 0)): b = w
	return b
func _lull(_pp: Vector3, back: Vector3) -> void:   # every insect stops at once, for no reason you can find
	Snd.still = true; Snd.insects = 0.0; await later(randf_range(4.0, 6.5)); if on: var q: Vector3 = P.global_position + back * 3.0; Snd.at("twig_%d" % (randi() % 4), W.on(q.x, q.z, 0.1), 7.0, 24.0, 0.75); hit("behind"); await later(2.2)
	if on: Snd.still = false; Snd.insects = W.cur.ins
func _steps_over(to: Vector3, n := 6, gap := 0.72, pit := 0.94) -> void:
	var a := randf() * TAU; var st := to + Vector3(cos(a) * 5.0, 0, sin(a) * 5.0)
	for i in n:
		if not on: return
		Snd.at("above_%d" % (randi() % 4), st.lerp(to, float(i) / (n - 1)), -2.0, 24.0, pit * randf_range(0.94, 1.06)); await later(gap)
## Somebody is calling for your father, in your voice, the way you did when you came in.
func _mimic(p: Vector3, from := Vector3.ZERO) -> void:
	var at := from; if at == Vector3.ZERO: at = Vector3(-3.4, 4.9, 0.2) if p.y < 2.0 else Vector3(-3.0, 1.9, 3.8)
	hit("voice"); Snd.at("voice/n101", at, 5.0, 34.0, 0.985); await later(2.6); if on and Snd.talking <= 0.0: W.once("n160")
func _lamp_trick(p: Vector3) -> void:
	var k := _lamp_by(p); if k == "": return
	var l: Vector3 = W.lamps[k].n.global_position; var lit_: bool = P.light_on; Snd.at("switch", l - Vector3(0, 1.0, 0), 0.0); W.lamps[k].on = false; W._lamp(k); if lit_: P.flick = 2.6
	await later(1.9); if not on: W.lamps[k].on = true; W._lamp(k); return
	var f: Vector3 = (-P.cam.global_basis.z * Vector3(1, 0, 1)).normalized(); var c := P.global_position as Vector3; var hit_ := get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(c + Vector3(0, 1.2, 0), c + Vector3(0, 1.2, 0) + f * 4.0, 1)); var d := clampf((c.distance_to(hit_.position) if not hit_.is_empty() else 4.0) - 0.55, 0.9, 3.4)
	_place(c + f * d, "stand", "close", c + f * 30.0, "hunter", {"y": c.y}); Snd.at("switch", l - Vector3(0, 1.0, 0), 2.0); W.lamps[k].on = true; W._lamp(k); hit("near"); Snd.ui("hit_b", -3.0, 0.7, "SFX"); man_o.len = 0.75; await later(0.75); Snd.at("switch", l - Vector3(0, 1.0, 0), 0.0); W.lamps[k].on = false; W._lamp(k); _dismiss(); await later(0.9); W.lamps[k].on = true; W._lamp(k)
func _chairs(_p: Vector3) -> void:   # all four of them, turned to face the walls
	for i in 4: var c: Node3D = W.things.kchairs[i]; c.position += Vector3(-0.42 if i < 2 else 0.42, 0, 0); c.rotation_degrees.y += 180.0 + randf_range(-4, 4)
	while on and not (P.global_position.distance_to(Vector3(5.7, 0.2, -6.6)) < 4.6 and view(Vector3(5.7, 0.8, -6.6))): await later(0.2)
	if on: hit("thing"); Snd.at("creak_1", Vector3(5.7, 0.3, -7.0), -2.0, 12.0, 0.7)
func _at_window(p: Vector3, kind: String) -> void:
	var L: Array = []; for w in WIN: var d := (w[0] as Vector3).distance_to(p + Vector3(0, 1.4, 0)); if d < 8.0 and d > 1.6 and absf(w[0].y - p.y - 1.45) < 0.9 and not view(w[0]) and not str(w[0]) in Game.seen and not (w == PORCH and (W.doors.den.is_open or W.grey.mode != "in" or W.grey.busy)): L.append([d, w])
	if L.is_empty(): next_t = 4.0; Game.seen.erase(Game.seen[-1]); return
	L.sort_custom(func(a, b): return a[0] < b[0]); var w: Array = L[0][1]; Game.seen.append(str(w[0])); var at: Vector3 = w[0] + w[1] * 0.50; _place(at, "press", "wait", w[0] - w[1] * 9.0, kind, {"y": w[0].y - 1.50, "hold": 0.95, "glow": 0.9, "sting": "shock", "snd": "glass_tap", "cat": "near", "wait": 22.0, "win": true})
func _peek(door: String, at: Vector3, yaw: float, go: Vector3, kind: String) -> void:
	if door != "" and not W.doors[door].is_open: W.doors[door].toggle(true, true, true)
	_place(at, "peek", "wait", at + Vector3(sin(yaw), 0, cos(yaw)) * 5.0, kind, {"y": at.y, "hold": 0.85, "glow": 0.55, "go": go, "cat": "far", "sting": "hit_b", "wait": 45.0})
func _far(pp: Vector3, kind: String) -> void:   # somewhere at the edge of what the fog lets you see
	var f: Vector3 = (-P.cam.global_basis.z * Vector3(1, 0, 1)).normalized(); var r := f.cross(Vector3.UP)
	for i in 14:
		var a := randf_range(-0.62, 0.62); var d := randf_range(17.0, 25.0) * (0.75 if W.tod == "deep" else 1.0); var p: Vector3 = pp + (f * cos(a) + r * sin(a)) * d
		if W.space_at(p + Vector3(0, 0.8, 0)) in ["yard", "woods", "field"] and not W.paved(p.x, p.z): _place(p, ["stand", "stand_c", "stare", "stand_b"].pick_random(), "far", pp if randf() < 0.6 else p + (p - pp), kind); return
	next_t = 5.0; Game.seen.pop_back()
## Somebody on the far side of the hedge, keeping level with you. All there is to see is the head and the shoulders. It stops when you stop.
func _hedge_walk(p: Vector3) -> void:
	var z := 21.75; var x := clampf(p.x + (2.6 if p.x < -1.0 else -2.6), -4.2, 2.0); _place(W.on(x, z), "walk", "hold", Vector3(p.x, 0, z), "farmer", {"glow": 0.45, "y": W.ground(x, z) - 0.02}); var t := 0.0; var told := false; var go := 0.0; var st := 0.0; var got := false
	while t < 16.0 and man_mode == "hold" and not S.dying:
		var dt := get_process_delta_time(); t += dt; var pp: Vector3 = P.global_position; var want := clampf(pp.x, -4.4, 2.2) - man.position.x; go = lerpf(go, clampf(want * 1.6, -1.5, 1.5) if absf(P.velocity.x) > 0.3 else 0.0, 1.0 - exp(-dt * 5.0))
		man.position.x += go * dt; man.position.y = W.ground(man.position.x, z) - 0.02; man_l.global_position = man.position + Vector3(0, 1.75, -0.8); st += absf(go) * dt; if st > 0.72: st = 0.0; _tread(man.position)
		var mv := absf(go) > 0.15; man.rotation.y = lerp_angle(man.rotation.y, signf(go) * PI / 2 if mv else atan2(pp.x - man.position.x, pp.z - z), 1.0 - exp(-dt * (6.0 if mv else 2.2))); var an := "walk" if mv else "stare"
		if man_a.current_animation != an: man_a.play(an, 0.3)
		if man_seen > 0.3 and not told: told = true; hit("far"); Snd.ui("hit_b", -9.0, 0.7, "SFX")
		if man_seen > 3.4 or pp.z > 18.7 and man_seen > 0.4: got = true; break
		await get_tree().process_frame
	if man_mode != "hold": return
	if got:   # it goes down behind the hedge, straight down, and then the hedge moves, nearer
		for i in 12: man.position.y -= 0.13; await get_tree().process_frame
		for i in 4: Snd.at("step_leaves_%d" % i, W.on(lerpf(man.position.x, clampf(P.global_position.x, -4.4, 2.2), (i + 1) / 4.0), 20.7, 0.6), 3.0, 18.0, 0.7); await later(0.16)
		P.shake = 0.12
	_dismiss()
## The big round yew is hollow, like they all are. There is room in it for somebody.
func _mound_hand(p: Vector3) -> void:
	var c: Vector3 = W.things.mound.origin; var d := (p - c) * Vector3(1, 0, 1); d = d.normalized(); var q := c + d * 1.25; _place(Vector3(q.x, W.ground(q.x, q.z) - 0.12, q.z), "reach", "wait", p, "ruth", {"y": W.ground(q.x, q.z) - 0.12, "hold": 1.25, "close": 2.3, "glow": 0.5, "go": d * -1.3, "snd": "step_leaves_2", "sting": "hit_b", "wait": 40.0})
## They all go up, and then you hear what put them up. It is running, and it goes round behind you.
func _birds_up(p: Vector3) -> void:
	hit("thing"); W.homestead.buzz.flush("it"); await later(1.9); var b: Vector3 = P.cam.global_basis.z * Vector3(1, 0, 1); var r := b.cross(Vector3.UP)
	for i in 9: _tread(P.global_position + b.normalized() * (5.5 - 0.15 * i) + r.normalized() * (i - 4) * 1.5); await later(0.19)
## On its hands and knees, across in front of you, much too fast.
func _crawler(pp: Vector3) -> void:
	var f: Vector3 = (-P.cam.global_basis.z * Vector3(1, 0, 1)).normalized(); var r := f.cross(Vector3.UP) * (1.0 if randf() < 0.5 else -1.0); var a := pp + f * 11.0 - r * 9.0; var b := pp + f * 9.0 + r * 11.0
	for k in 6: var m := a.lerp(b, k / 5.0); if not W.space_at(W.on(m.x, m.z, 0.8)) in ["yard", "woods", "field"]: next_t = 6.0; Game.seen.pop_back(); return
	_place(a, "crawl", "hold", b, "hunter", {"glow": 0.25}); man_a.speed_scale = 2.4; var t := 0.0; var T := a.distance_to(b) / 5.4; var st := 0.0; hit("far"); Snd.at("step_leaves_1", a, 2.0, 26.0, 1.2)
	while on and t < T and man_mode == "hold": var dt := get_process_delta_time(); await get_tree().process_frame; t += dt; st -= dt; var q: Vector3 = a.lerp(b, t / T); q = W.woods.clear_of(q, 0.3); man.position = W.on(q.x, q.z, -0.02); if st < 0.0: st = 0.16; Snd.at("step_leaves_%d" % (randi() % 7), man.position, 0.0, 26.0, randf_range(1.1, 1.4))
	_dismiss()
## Your own car puts its lights on.
func _headlights(pp: Vector3) -> void:
	var c: Node3D = W.things.suv; var o: Vector3 = c.global_position + Vector3(0, 0.85, 0); var to := pp - o; to.y = 0.0; var d := to.normalized(); var n := Node3D.new(); W.add_child(n); extras.append(n); n.global_position = o + d * 2.3; var sd := d.cross(Vector3.UP)
	S.crowd.setup(); S.crowd.visible = true; S.crowd.mode = "off"; for i in 7: var q: Vector3 = o + d * minf(6.0, to.length() * 0.45) + sd * (i - 3) * 0.95; S.crowd.place(i, q.x, q.z, atan2(pp.x - q.x, pp.z - q.z)); S.crowd.pose(i, ["stand", "stand_b", "stand_c", "stare"][i % 4])
	while on and not sees(o, 0.78): await later(0.1); if P.global_position.distance_to(o) < 7.0 or not W.space_at(P.global_position + Vector3(0, 0.6, 0)) in ["yard", "porch"]: S.crowd.off(); n.queue_free(); return
	for s in [-0.72, 0.72]:
		var l := SpotLight3D.new(); l.light_color = Color(1.0, 0.94, 0.82); l.light_energy = 16.0; l.spot_range = 46.0; l.spot_angle = 30.0; l.spot_attenuation = 0.7; l.shadow_enabled = s > 0.0; n.add_child(l); l.position = sd * s; l.look_at(pp + Vector3(0, 1.2, 0)); var g := MeshInstance3D.new(); var sp := SphereMesh.new(); sp.radius = 0.10; sp.height = 0.2; g.mesh = sp; g.material_override = Mats.glow(Color(1, 0.94, 0.8), 14.0); n.add_child(g); g.position = sd * s
	Snd.at("switch", o, 6.0, 50.0, 0.7); hit("near"); Snd.ui("shock", -5.0, 0.85, "SFX"); await later(1.25); n.visible = false; Snd.at("switch", o, 4.0, 50.0, 0.65); S.crowd.off(); await later(1.6); n.queue_free()
func _breath(pp: Vector3) -> void:   # you let yours go. Something else had been holding its own
	if not dark() or quiet() or not W.inside(pp + Vector3(0, 0.6, 0)) and not P.hidden or not once("breath"): return
	await later(0.85); var b: Vector3 = P.cam.global_position + P.cam.global_basis.z * 0.55 + P.cam.global_basis.x * 0.2; Snd.at("breath_out", b, 2.0, 5.0, 0.72); hit("behind"); Snd.fear = 0.9; await later(3.0); if on and Snd.hush < 0.1: Snd.fear = 0.0
# ---------------------------------------------------------------- footsteps that are not yours
func _follow(dt: float, pp: Vector3, sp: String) -> void:
	if sp != "woods": crumbs.clear(); ghost = 0.0; g_stops = 0; return
	var v: float = Vector2(P.velocity.x, P.velocity.z).length()
	if crumbs.is_empty() or crumbs[-1].distance_to(pp) > 0.4: crumbs.append(pp); if crumbs.size() > 60: crumbs.pop_front()
	if v > 0.6: walk_t += dt; still_t = 0.0
	else: still_t += dt
	if ghost <= 0.0:
		if walk_t > 9.0 and crumbs.size() > 24: ghost = 8.5; g_stops = 0
	else:
		var i := maxi(0, crumbs.size() - 1 - int(ghost / 0.4)); var gp: Vector3 = crumbs[i]; g_last -= dt
		if v > 0.6:
			moving = true; if g_last < 0.0: g_last = clampf(1.5 / v, 0.30, 0.72) * randf_range(0.95, 1.1); _tread(gp)
		elif moving:   # you stop. It takes one more
			moving = false; g_wait = randf_range(0.45, 0.8); g_stops += 1; ghost = maxf(2.6, ghost - 1.7)
		if g_wait > 0.0: g_wait -= dt; if g_wait <= 0.0: _tread(gp); if randf() < 0.5: Snd.at("twig_%d" % (randi() % 4), gp, 2.0, 18.0, 0.9)
		if g_stops == 2 and still_t > 1.4: W.once("n132")
		if ghost < 4.6 and sees(gp + Vector3(0, 1.4, 0), 0.8) and hard_t < 45.0 and man_mode == "":   # you look
			ghost = 0.0; walk_t = -40.0; var far: Vector3 = crumbs[maxi(0, i - 18)]; _place(far, "stand_c", "blink", pp); hard_t = randf_range(60.0, 100.0)
func _tread(p: Vector3) -> void: Snd.at("step_leaves_%d" % (randi() % 7), W.on(p.x, p.z, 0.05), 1.0, 20.0, randf_range(0.72, 0.84))
# ---------------------------------------------------------------- over your head in the barn
func _above(dt: float, pp: Vector3, _sp: String) -> void:
	var b: Vector3 = W.barn_x.affine_inverse() * pp
	if absf(b.x) > 11.0 or b.z < -6.0 or b.z > 9.5 or b.y > 2.0 or S.rafter.st == "kill": ab_t = 0.0; return
	if ab_t <= 0.0:
		if ab_cool > 0.0: return
		ab_t = 1.6; ab_pos = Vector3(-9.5 if b.x > 0.0 else 9.5, 2.85, clampf(b.z, -5.0, 4.0)); ab_cool = 9999.0; return
	ab_t -= dt; if ab_t > 0.0: return
	var to := Vector3(b.x, 2.85, clampf(b.z, -5.4, 6.0)); var d := Vector2(to.x - ab_pos.x, to.z - ab_pos.z).length()
	if d > 0.7:
		ab_t = 0.62; ab_pos = ab_pos.move_toward(to, 0.95); var q: Vector3 = W.barn(ab_pos); Snd.at("above_%d" % (randi() % 4), q, 3.0, 30.0, randf_range(0.86, 0.98)); dust.global_position = q - Vector3(0, 0.24, 0); dust.restart()
	else:
		ab_t = 9999.0; var q2: Vector3 = W.barn(ab_pos); await get_tree().create_timer(1.5).timeout; if not on: return
		Snd.at("creak_big", q2, 4.0, 26.0, 0.8); W.once("n134"); await get_tree().create_timer(3.0).timeout; ab_t = 1.2 if randf() < 0.75 else 0.0; if ab_t == 0.0: ab_cool = 150.0
# ---------------------------------------------------------------- the spring house window. Somebody is standing in there with their back to you
func face_at(fwd := 0.0) -> Transform3D: return W.shed_x * Transform3D(Basis(Vector3.UP, -PI / 2), Vector3(3.47 + fwd, FACE_Y, 0.0))
func make_face() -> void:
	if face: return
	face = load("res://scripts/crowd.gd").make("hunter"); add_child(face); face_n = Neck.new(face); for o: MeshInstance3D in face.find_children("*", "MeshInstance3D", true, false): o.layers = 1 | 1 << 9
	face_l = OmniLight3D.new(); face_l.light_cull_mask = 1 << 9; face_l.light_color = Color(0.66, 0.76, 0.95); face_l.omni_range = 0.62; face_l.omni_attenuation = 0.5; face_l.light_specular = 0.0; add_child(face_l)
func show_face(t: float) -> void:   # the whole thing, from the first crack of the neck
	var k := [smoothstep(0.0, 0.10, t), smoothstep(0.62, 0.73, t), smoothstep(1.28, 1.42, t), smoothstep(1.86, 1.95, t)]
	face.global_transform = face_at(0.11 * k[3]); face_n.turn(0.60 * k[0] + 0.95 * k[1] + 1.59 * k[2], 0.10 - 0.04 * k[2], 0.10 * k[1] + 0.24 * k[3], 0.48 * k[3]); face_l.global_position = W.shed(Vector3(3.655, 1.47, 0.13)); face_l.light_energy = face_lit * (1.0 + 0.7 * k[2] + 1.1 * k[3])
func _hide_face() -> void: face_t = -1.0; face_seen = 0.0; if face: face.visible = false; face_l.visible = false
func _window(dt: float, pp: Vector3) -> void:
	var g: Vector3 = W.shed(Vector3(3.7, 1.69, 0.0)); var l: Vector3 = W.shed_x.affine_inverse() * pp; var d := pp.distance_to(g); face_cool -= dt
	if face_t < 0.0:
		if face_cool > 0.0 or l.x < 4.0 or d > 11.0 or d < 4.2 or quiet() or not dark(): return
		make_face(); face.visible = true; face_l.visible = true; face_lit = 0.0; face_seen = 0.0; face_t = 0.0; show_face(0.0); face.reset_physics_interpolation(); return
	if d > 14.0 or l.x < 3.0: _hide_face(); face_cool = 8.0; return
	face_lit = 1.0 * smoothstep(9.5, 3.6, d)
	if face_t == 0.0:
		show_face(0.0); if d < 3.5 and sees(g, 0.86) and not quiet(): face_seen += dt
		if face_seen > 0.7: face_t = 0.001; Snd.at("bone_0", g, 7.0, 16.0, 0.75); Snd.fear = 1.0; Snd.still = true; Snd.insects = 0.0
		return
	var w := face_t; face_t += dt; show_face(face_t)
	if w < 0.62 and face_t >= 0.62: Snd.at("bone_3", g, 7.0, 16.0, 0.7)
	if w < 1.28 and face_t >= 1.28: Snd.at("bone_5", g, 8.0, 16.0, 0.62)
	if w < 1.86 and face_t >= 1.86: Snd.ui("shock", -3.0, 0.92, "SFX"); Snd.at("glass_tap", g, 9.0, 18.0, 0.8); P.shake = 0.6
	if face_t > 2.75: _hide_face(); face_cool = 320.0; hard_t = maxf(hard_t, 45.0); Snd.fear = 0.0; Snd.still = false; Snd.insects = W.cur.ins; Snd.at("drop_metal_0", W.shed(Vector3(1.0, 0.5, 0.5)), -6.0); W.once("n133")
# ---------------------------------------------------------------- somebody
func _place(p: Vector3, pose: String, mode: String, look_at_: Vector3, kind := "farmer", o := {}) -> void:
	if man == null or man_kind != kind or not is_instance_valid(man): if man: man.queue_free()
	if man == null or man_kind != kind or not is_instance_valid(man) or man.is_queued_for_deletion(): man = load("res://scripts/crowd.gd").make(kind); add_child(man); man_a = man.find_children("*", "AnimationPlayer", true, false)[0]; man_kind = kind; for m: MeshInstance3D in man.find_children("*", "MeshInstance3D", true, false): m.layers = 1 | 1 << 10
	if man_l == null: man_l = OmniLight3D.new(); man_l.light_cull_mask = 1 << 10; man_l.light_color = Color(0.62, 0.72, 0.92); man_l.omni_range = 2.6; man_l.light_specular = 0.0; add_child(man_l)
	man_o = o; man_id = now_id; now_id = ""; man.visible = true; var q: Vector3 = p if o.has("y") else W.woods.clear_of(p, 0.3); if not o.has("y"): q = W.unstick(W.on(q.x, q.z), 0.24)
	man.position = Vector3(p.x, o.y, p.z) if o.has("y") else W.on(q.x, q.z, -0.02); man.rotation.y = atan2(look_at_.x - q.x, look_at_.z - q.z); man_a.speed_scale = 1.0; man_a.play(pose, 0.0); man_a.seek(0.03 if pose in ["press", "peek", "sit", "lie", "fours"] else 0.5, true); man.reset_physics_interpolation(); man_mode = mode; man_t = 0.0; man_seen = 0.0
	man_l.visible = o.has("glow"); man_l.light_energy = o.get("glow", 0.0); man_l.global_position = man.position + man.basis.z * 0.9 + Vector3(0, 1.75, 0)
func _dismiss() -> void:
	man_mode = ""; if man: man.visible = false
	if man_l: man_l.visible = false
var now_id := ""          # what it is in the middle of doing
var man_id := ""
var man_s: Skeleton3D
var man_h := -1
func _eyes() -> Vector3:   # where the face is, whatever the rest of it is doing
	if man_s == null or not is_instance_valid(man_s) or not man.is_ancestor_of(man_s): man_s = man.find_children("*", "Skeleton3D", true, false)[0]; man_h = man_s.find_bone("head")
	return man_s.global_transform * (man_s.get_bone_global_pose(man_h).origin + Vector3(0, 0.07, 0))
func _man(dt: float, pp: Vector3) -> void:
	if man_mode == "" or man == null: return
	man_t += dt; var c := _eyes(); var d := pp.distance_to(man.position); var v := sees(c, 0.62) and view(c)
	if not v and man_o.has("low"): c = man.position + Vector3(0, 0.95, 0); v = sees(c, 0.62) and view(c)   # only the legs, from down here
	if v and (not man_o.has("y") or clear_to(c + man.basis.z * (0.46 if man_o.has("win") else 0.12))): man_seen += dt
	match man_mode:
		"far":   # stands there as long as you don't come closer, and isn't there when you look again
			if man_seen > 0.0 and man_seen - dt <= 0.0: hit("far")
			if d < man_o.get("near", 10.0) or man_seen > 0.8 and not v or man_t > 40.0 and not v: _dismiss()
		"wait":   # not there until you look; not there for long
			if man_seen > 0.12 and man_seen - dt <= 0.12: hit(man_o.get("cat", "near")); var sn: String = man_o.get("sting", "hit_b"); if sn != "": Snd.ui(sn, -5.0, 0.92, "SFX")
			if man_seen > 0.12 and man_seen - dt <= 0.12 and man_o.has("snd"): Snd.at(man_o.snd, c, 4.0, 14.0, 0.85)
			if man_seen > man_o.get("hold", 0.9) or d < man_o.get("close", 0.9): _leave()
			elif man_t > man_o.get("wait", 26.0) and man_seen <= 0.0: _dismiss(); Game.seen.erase(man_id); next_t = minf(next_t, 9.0)   # you never looked. It will keep
		"leave":
			man.position = man.position.lerp(man_o.to, 1.0 - exp(-dt * 7.0)); if man_t > 0.55: _dismiss(); if man_o.get("after", "") == "over": _steps_over(P.global_position + Vector3(0, 2.9, 0), 5, 0.5)
		"blink":
			if man_seen > 0.5 and man_seen - dt <= 0.5: Snd.ui("hit_b", -4.0, 0.8, "SFX"); P.flick = 0.35; hit("near")
			if man_seen > 0.82 or man_t > 3.0: _dismiss()
		"hold": pass
		"close": if man_t > man_o.get("len", 0.20): _dismiss()
func _leave() -> void:
	if man_o.has("go"): man_mode = "leave"; man_t = 0.0; man_o.to = man.position + man_o.go; Snd.at("step_wood_%d" % (randi() % 7), man.position, -4.0, 14.0, 0.8); return
	P.flick = 0.3; var k := _lamp_by(P.global_position); if k != "": W.flicker(k, 0.3)
	_dismiss()
func _flash(pp: Vector3, f: Vector3) -> void:   # the light stutters, and for one stutter you are not alone
	var hit := get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(pp + Vector3(0, 1.3, 0), pp + Vector3(0, 1.3, 0) + f * 3.4, 1)); if not hit.is_empty(): next_t = 6.0; Game.seen.pop_back(); return
	f = f.normalized(); P.flick = 0.16; Snd.ui("click", -8.0, 0.7); await get_tree().create_timer(0.55).timeout; if not on or not P.light_on or quiet(): return
	P.flick = 0.2; await get_tree().create_timer(0.2).timeout; var q: Vector3 = P.global_position + f * 2.3; if W.inside(pp + Vector3(0, 0.6, 0)): _place(q, "stare", "close", P.global_position); man.position.y = P.global_position.y; man.reset_physics_interpolation()
	else: _place(q, "stare", "close", P.global_position)
	Snd.ui("shock", -5.0, randf_range(0.95, 1.05), "SFX"); hit("near"); P.shake = 0.5; await get_tree().create_timer(0.2).timeout; P.flick = 0.45; _dismiss(); await get_tree().create_timer(1.4).timeout; Snd.fear = 0.8
# ---------------------------------------------------------------- the one in the deer stand
func _sitter(dt: float, pp: Vector3) -> void:
	sit_gone -= dt; var st: Vector3 = W.woods.seat_up; if st == Vector3.ZERO: return
	var d := pp.distance_to(st); if d > 60.0 or sit_gone > 0.0: if sitter and sitter.visible and sit_gone <= 0.0: sitter.visible = false
	if d > 60.0 or sit_gone > 0.0: return
	if sitter == null: sitter = load("res://scripts/crowd.gd").make("hunter"); add_child(sitter); var a: AnimationPlayer = sitter.find_children("*", "AnimationPlayer", true, false)[0]; a.play("sit" if a.has_animation("sit") else "stand", 0.0)
	if not sitter.visible: sitter.visible = true; sitter.position = st; sitter.rotation.y = W.woods.stand_yaw; sitter.reset_physics_interpolation(); man_seen = 0.0; sitter.set_meta("seen", 0.0)
	var c := st + Vector3(0, 0.7, 0); if sees(c, 0.8) and d < 30.0: sitter.set_meta("seen", float(sitter.get_meta("seen", 0.0)) + dt)
	if float(sitter.get_meta("seen", 0.0)) > 1.0 and (d < 7.5 or not view(c)):
		sitter.visible = false; sit_gone = 400.0; Snd.at("rope", st, 4.0, 30.0, 0.8); if d < 14.0: await get_tree().create_timer(1.0).timeout; W.once("n135")
# ---------------------------------------------------------------- the coats. One of them has somebody in it
func hang(p: Vector3, yaw: float) -> void:   # a hat and a coat on a hook, until you look at the floor
	if co_man == null:
		co_man = load("res://scripts/crowd.gd").make("farmer"); add_child(co_man); co_n = Neck.new(co_man); co_n.arms_down(); var cloth: StandardMaterial3D = W.fabric("denim_fabric", Color(0.17, 0.165, 0.15), 1.6); cloth.cull_mode = BaseMaterial3D.CULL_DISABLED
		var on_him := MeshInstance3D.new(); on_him.mesh = W.things.pm.hung_coat; on_him.material_override = cloth; co_man.add_child(on_him); on_him.position = Vector3(0, 1.58, 0.015); on_him.scale = Vector3(1.10, 1.06, 2.2)
		co_left = MeshInstance3D.new(); co_left.mesh = on_him.mesh; co_left.material_override = cloth; co_left.visible = false; add_child(co_left)
	co_man.transform = W.woods.smoke_x * Transform3D(Basis(Vector3.UP, yaw), p); co_n.turn(0.0, 0.98, 0.10, 0.0); co_man.visible = true; co_man.reset_physics_interpolation()
func _coats(dt: float, pp: Vector3) -> void:
	var w: Node = W.woods; var q: Vector3 = w.smoke_x.affine_inverse() * pp; var near: bool = absf(q.x) < 5.0 and absf(q.z) < 4.0
	if co_t < 0.0:
		if near and not w.in_smoke(pp + Vector3(0, 0.5, 0)) and dark() and not Game.flag("coats_done"): hang(HOOK_A, -PI / 2 + 0.16); co_at = HOOK_A; co_t = 0.0; co_k = 0.0; co_moved = false
		return
	if not near: co_t = -1.0; co_k = 0.0; co_man.visible = false; return
	var c := co_man.global_position + Vector3(0, 1.45, 0); var d := Vector2(pp.x - c.x, pp.z - c.z).length()
	if co_k > 0.0:
		var was_k := co_k; co_k += dt; var up := smoothstep(0.0, 0.85, co_k); var jaw := smoothstep(1.0, 1.08, co_k); var to: Vector3 = co_man.global_transform.affine_inverse() * pp; co_n.turn(clampf(atan2(to.x, to.z), -1.9, 1.9) * up, 0.98 * (1.0 - up) - 0.06 * up, 0.10 + 0.22 * jaw, 0.5 * jaw)
		if was_k < 0.45 and co_k >= 0.45: Snd.at("bone_4", c, 5.0, 12.0, 0.7)
		if was_k < 1.0 and co_k >= 1.0: Snd.ui("shock", -2.0, 1.0, "SFX"); P.shake = 0.7; Snd.fear = 1.0
		if was_k < 1.45 and co_k >= 1.45: P.flick = 0.7; w.things_l.visible = false
		if was_k < 1.6 and co_k >= 1.6: co_man.visible = false; co_left.visible = true; co_left.global_transform = w.smoke_x * Transform3D(Basis(Vector3.UP, HOOK_YAW), Vector3(co_at.x, 1.95, co_at.z)); Snd.at("cloth", c, 3.0, 12.0, 0.7)
		if co_k > 1.6: co_left.rotation.x = 0.42 * exp(-(co_k - 1.6) * 0.55) * cos((co_k - 1.6) * 3.4)
		if was_k < 2.6 and co_k >= 2.6: w.things_l.visible = true; Snd.fear = 0.0; hard_t = 90.0
		if co_k > 10.0: co_t = -1.0; co_k = 0.0; Game.flags["coats_done"] = true
		return
	if not w.in_smoke(pp + Vector3(0, 0.5, 0)): return
	co_t += dt; if not quiet(): W.once("n139")
	if not co_moved and co_t > 3.0 and q.x > 0.85 and not view(c) and not view(w.smoke_x * (HOOK_B + Vector3(0, 1.2, 0))): hang(HOOK_B, PI + 0.3); co_at = HOOK_B; co_moved = true; Snd.at("cloth", w.smoke_x * (HOOK_B + Vector3(0, 1.0, 0)), -4.0, 9.0, 0.8)   # it was over there a moment ago
	if (d < 1.7 and sees(c, 0.74) or co_t > 18.0 and sees(c, 0.86)) and not quiet(): co_k = 0.001
# ---------------------------------------------------------------- lighting the fire
func light_ring() -> void:
	if ring: return
	ring = true; ring_t = 0.0; W.woods.light_fire(1.0); Snd.at("hiss", W.woods.pit, -4.0, 20.0, 0.6)
func _ring(dt: float, pp: Vector3) -> void:
	if not ring: return
	ring_t += dt; var c: Node = S.crowd; var pit: Vector3 = W.woods.pit
	if ring_t > 5.0 and ring_t - dt <= 5.0:   # the light reaches as far as the trees. They are standing in it
		Snd.still = true; Snd.insects = 0.0; c.setup(); c.visible = true; c.mode = "off"; for i in 13: var a := PI * 0.62 + TAU * 0.76 * i / 12.0; var r := 5.9 + (i * 5 % 4) * 0.4; var q: Vector3 = W.woods.clear_of(pit + Vector3(sin(a) * r, 0, cos(a) * r), 0.3); c.place(i, q.x, q.z, atan2(q.x - pit.x, q.z - pit.z)); c.pose(i, ["stand", "stand_b", "stand_c"][i % 3])
	if ring_t > 11.0 and ring_t - dt <= 11.0: Snd.at("bone_1", pit + Vector3(0, 1.5, -8), 4.0, 30.0, 0.6); for i in 13: var q: Dictionary = c.people[i]; c.place(i, q.p.x, q.p.z, atan2(pp.x - q.p.x, pp.z - q.p.z)); c.pose(i, "stare")
	if ring_t > 13.5: ring = false; W.woods.light_fire(0.0, true); Snd.at("hiss", pit, 4.0, 30.0, 0.8); Snd.ui("shock", -8.0, 0.8, "SFX"); P.shake = 0.5; c.off(); Snd.still = false; Snd.insects = W.cur.ins; hard_t = 90.0; await get_tree().create_timer(2.5).timeout; W.once("n141")
# ---------------------------------------------------------------- from his chair on the upstairs porch: count what is standing in the gap
func _gap(n: int) -> void: for i in 13: if i < n: S.crowd.place(i, 0.5 + ((i % 4) - 1.5) * 0.66 * (1.0 if n > 1 else 0.0) + 0.06 * sin(i * 3.0), 29.4 + (i / 4) * 0.95, atan2(4.0 - 0.5, 4.0 - 30.0)); S.crowd.pose(i, ["stand", "stand_b", "stand_c"][i % 3])
func _balcony(dt: float, pp: Vector3) -> void:
	var up: bool = pp.y > 3.2 and pp.y < 4.6 and pp.x > 0.7 and pp.z > 3.2 and pp.z < 5.8
	if bal < 0:
		if up and dark() and not quiet() and S.crowd.mode == "off" and not S.crowd.visible and once("gap"): S.crowd.setup(); S.crowd.visible = true; bal = 0; bal_t = 0.0; _gap(1)
		return
	if not up or P.freeze: S.crowd.off(); bal = -1; return
	var g: Vector3 = W.on(0.5, 30.0, 1.4); var v := sees(g, 0.9) and view(g)
	if bal < 4:
		if v: bal_t += dt
		elif bal_t > 0.6:
			bal += 1; bal_t = 0.0; _gap([1, 3, 7, 12, 0][bal]); if bal == 1: hit("far")
			if bal == 4: S.crowd.off(); S.crowd.visible = true
	elif bal == 4:
		if v: bal_t += dt
		if bal_t > 1.1:
			bal = 5; bal_t = 0.0; Snd.still = true; for i in 12: var x := 1.0 + (i % 6) * 1.05 + 0.2 * sin(i * 2.0); var z := 6.9 + (i / 6) * 1.1 + 0.2 * cos(i * 3.0); S.crowd.place(i, x, z, atan2(pp.x - x, pp.z - z)); S.crowd.pose(i, "stare")
			await later(1.6); Snd.at("step_grass_2", W.on(pp.x, pp.z + 3.0), 6.0, 20.0, 0.8); Snd.bed("murmur", -22.0)
	elif bal == 5:
		bal_t += dt; var q: Vector3 = W.on(pp.x, pp.z + 3.2, 1.4); if sees(q, 0.72) and view(q): bal = 6; bal_t = 0.0; hit("near"); Snd.ui("shock", -3.0, 0.85, "SFX"); Snd.fear = 1.0; P.shake = 0.3
		elif bal_t > 16.0: bal = 6; bal_t = 1.2
	elif bal == 6:
		bal_t += dt; if bal_t > 1.5: S.crowd.off(); Snd.still = false; Snd.fear = 0.0; bal = -1; Snd.bed("murmur", -80.0)
# ---------------------------------------------------------------- the swings
func _swings(_dt: float, pp: Vector3) -> void:
	if not W.things.has("swings"): return
	var a: Dictionary = W.things.swings[0]; var c: Vector3 = a.n.global_position - Vector3(0, 1.6, 0); var d := pp.distance_to(c)
	match sw:
		0: if d < 26.0 and d > 11.0 and dark() and not quiet() and once("swing"): sw = 1; a.v = 1.9
		1:
			if absf(a.a) < 0.05 and absf(a.v) < 1.5: a.v = 1.9 * (1.0 if a.v >= 0.0 else -1.0)   # nobody is pushing it
			if d > 34.0: sw = 0; Game.seen.erase("swing"); return
			if d < 10.0 and sees(c, 0.88): sw = 2; a.v = 0.0; a.a = 0.0; a.n.basis = a.b; Snd.at("chain", c, 2.0, 20.0, 1.2); hit("thing"); Snd.still = true; await later(2.6); var b: Dictionary = W.things.swings[1]; Snd.at("creak_big", b.n.global_position, 3.0, 20.0, 1.2); create_tween().tween_property(b.n, "position:y", b.n.position.y - 0.075, 0.5).set_trans(Tween.TRANS_BACK); await later(2.5); Snd.still = false   # somebody has sat down on the other one
# ---------------------------------------------------------------- the dog's run
func _dog(dt: float, pp: Vector3) -> void:
	var H: Node = W.homestead; var d := pp.distance_to(H.hole); dog_t -= dt
	if dog == 0 and d < 15.0 and dark() and not quiet() and once("bark"): dog = 1; dog_t = 0.4; hit("voice")
	elif dog > 0 and dog < 6 and dog_t < 0.0:
		dog += 1; dog_t = 1.62; Snd.at("bark", H.hole, 6.0, 46.0); create_tween().tween_method(H.pull_chain, 0.0, 0.22, 0.08); create_tween().tween_method(H.pull_chain, 0.22, 0.0, 0.5).set_delay(0.1); if dog == 6: dog_t = 1.4   # the same bark, every time, to the breath
	elif dog == 6 and dog_t < 0.0: dog = 7; W.once("n153")
	elif dog == 7 and d < 5.0 and not quiet() and once("taut"): dog = 8; hit("thing"); Snd.at("chain", H.stake, 6.0, 26.0, 0.8); create_tween().tween_method(H.pull_chain, 0.0, 1.0, 0.12); await later(2.6); Snd.at("chain", H.hole, 0.0, 20.0, 0.9); create_tween().tween_method(H.pull_chain, 1.0, 0.0, 0.9).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
func doghouse() -> void:
	var H: Node = W.homestead; var D: Transform3D = W.things.doghouse.transform; if Game.cine: return
	if not dark() or not once("doghouse"): Snd.at("chain", H.hole, -8.0, 10.0); Game.toast.emit("Straw, and her blanket. It's been turned round and round, the way a dog does it." if dark() else "Straw. Her blanket. The collar is buckled shut, with nothing in it."); return
	Game.cine = true; var a: Transform3D = P.cam.global_transform; P.cam.top_level = true; P.cam.global_transform = a; var eye_: Vector3 = D * Vector3(0.10, 0.46, 1.62); var b := Transform3D(Basis(), eye_).looking_at(D * Vector3(0, 0.40, 0.2)); Snd.ui("cloth", -8.0, 1.0, "SFX"); Snd.still = true; await create_tween().tween_property(P.cam, "global_transform", b, 1.2).set_trans(Tween.TRANS_SINE).finished
	_place(D * Vector3(0, 0.0, -1.35), "fours", "hold", eye_, "farmer", {"y": D.origin.y + 0.02}); man_n = Neck.new(man, "fours"); man_l.visible = true; man_l.global_position = D * Vector3(0.15, 0.62, 0.95); man_l.light_energy = 0.0; var z0: Vector3 = man.position; await later(1.3); Snd.at("chain", H.hole, 0.0, 12.0, 0.9); await later(0.9)
	var t := 0.0; var barks := [1.5, 2.55, 3.35]; var k := 0; var jaw := 0.0
	while t < 4.1:
		var dt := get_process_delta_time(); await get_tree().process_frame; t += dt; man.position = z0 + D.basis.z * 0.62 * smoothstep(0.0, 1.5, t); man_l.light_energy = 0.75 * smoothstep(0.2, 1.5, t); if k < 3 and t > barks[k]: k += 1; jaw = 1.0; Snd.at("bark", H.hole, 8.0, 46.0); P.shake = 0.12; if k == 1: Snd.ui("hit_b", -4.0, 0.7, "SFX"); hit("near")
		jaw = maxf(0.0, jaw - dt * 3.6); man_n.nod(-0.22 * jaw, 0.25 + 0.75 * jaw)
	Snd.ui("shock", -2.0, 0.9, "SFX"); P.shake = 0.5; Game.hud.black.color.a = 1.0; _dismiss(); await later(0.5); P.cam.global_transform = a; Game.hud.black.color.a = 0.0; P.cam.top_level = false; P.cam.transform = Transform3D(); Game.cine = false; Snd.still = false; await later(1.2); W.once("n154")
# ---------------------------------------------------------------- the cupboard under the sink, and the horn in the attic
func under_sink(d: Drawer) -> void:
	if not dark(): return
	await later(0.85); if not d.open: return
	d.move(false, 0.09); Snd.at("door_close", d.global_position, 5.0, 14.0, 1.5); hit("thing"); P.shake = 0.15; d.set_meta("act", func(): Snd.at("locked", d.global_position, -4.0, 10.0, 1.4); Game.toast.emit("Something small is holding it shut.")); await later(8.0); d.set_meta("act", d.use); d.set_meta("first", func(_q): Game.toast.emit("Pipes. A saucer of milk, licked clean.")); d.fresh = true
const ROOMS_ := [["The kitchen.", Vector3(5.7, 1.0, -6.6)], ["The front room.", Vector3(-3.5, 1.0, 3.4)], ["Her sewing room.", Vector3(2.2, 4.2, -2.0)], ["Your bedroom.", Vector3(-4.0, 4.2, 3.4)], ["The stairs.", Vector3(-1.7, 2.0, -0.6)], ["Here.", Vector3(-2.65, 6.2, 1.9)]]
func horn() -> void:
	if Game.cine or P.freeze: return
	P.freeze = true; var i := horn_i % 6; horn_i += 1; var R: Array = ROOMS_[i]; var h: Node3D = W.things.horn; var to: Vector3 = (R[1] - h.global_position); var tl := Vector3(clampf(to.z * 3.0, -14, 14), 0, clampf(-to.x * 3.0, -14, 14)); create_tween().tween_property(h, "rotation_degrees", tl, 0.9).set_trans(Tween.TRANS_SINE); Snd.at("creak_1", h.global_position + Vector3(0, 1.6, 0), -8.0, 9.0, 1.3); Snd.still = true; Snd.set_space("closet"); await later(1.1); Game.subtitle.emit("", "(" + R[0] + ")", 2.2); await later(1.0); var at: Vector3 = P.cam.global_position + P.cam.global_basis.x * 0.25
	match i:
		0: for k in 3: Snd.at("breath_out", at, 0.0, 4.0, 0.62); await later(1.5)
		1: for k in 4: Snd.at("creak_1", at, -2.0, 4.0, 0.8 if k % 2 else 0.9); await later(0.9)
		2: Snd.at("voice/n309", at, -60.0, 1.0); var hu := Snd.loop_at("hum_far", h, 8.0, 7.0); await later(4.2); hu.queue_free()
		3: Snd.at("voice/m406", at, 2.0, 4.0, 0.95); await later(2.0); hit("voice")
		4: for k in 6: Snd.at("step_wood_%d" % k, at, 1.0 + k, 4.0, 0.7); await later(0.62)
		5: for k in 2: Snd.at("breath_out", at, -2.0, 4.0, 1.2); await later(0.5); Snd.at("breath_out", at - P.cam.global_basis.x * 0.5, -3.0, 4.0, 1.19); await later(1.3)
	if i == 5: Snd.at("step_wood_3", Vector3(0.03, 5.9, 1.6), 6.0, 20.0, 0.75); hit("behind"); W.once("n152") if not Game.flag("said_n152") else null
	elif i == 0: W.once("n151")
	Snd.still = false; Snd.set_space("attic"); P.freeze = false
# ---------------------------------------------------------------- hiding places. Each of them was somebody's before it was yours
func _gone(n: String) -> bool: return not P.hidden or P.hide_n != n or S.dying
func _blink() -> void: Game.hud.black.color.a = 1.0; await later(0.13); Game.hud.black.color.a = 0.0
func hid(n: String) -> void:
	if not on or not dark() or "hid_" + n in Game.seen: return
	if S.hush.st != S.hush.OFF and S.hush.position.distance_to(P.global_position) < 8.0: return
	var e: Vector3 = P.cam.global_position; var ear: Vector3 = e + P.cam.global_basis.z * 0.35; await later(2.6); if _gone(n) or Game.cine or not once("hid_" + n): return
	match n:
		"their bed": await _she()
		"your bed": await _sat_down()
		"kitchen table": await _company()
		"wardrobe": await later(1.2); await _blink(); _place(Vector3(-3.02, 3.42, 2.12), "press", "hold", Vector3(-3.02, 0, 1.0), "ruth", {"y": 3.42, "glow": 0.7}); hit("near"); Snd.at("voice/r5", e + Vector3(0, 0, 0.4), 2.0, 6.0); await later(1.5); await _blink(); _dismiss()
		"their wardrobe":
			await later(0.6); await _blink(); _place(Vector3(-4.35, 3.42, -1.02), "sit", "hold", Vector3(-4.35, 0, -6.0), "walt", {"y": 3.42, "glow": 0.5}); Snd.at("creak_big", Vector3(-4.4, 3.8, -0.9), 0.0, 12.0); hit("far"); await later(3.4); if not _gone(n): Snd.at("voice/m407", man.position + Vector3(0, 1.1, 0), 3.0, 12.0); await later(2.4)
			await _blink(); _dismiss()
		"closet under the attic stairs":
			hit("above"); for k in 8: Snd.at("above_%d" % (k % 4), Vector3(0.03, 3.9 + 0.32 * k, 4.2 - 0.36 * k), 3.0, 12.0, 0.95); await later(0.62)
			await later(1.6); for k in 3: Snd.at("above_%d" % k, Vector3(0.03, 5.9 - 0.32 * k, 1.9 + 0.36 * k), 5.0, 12.0, 0.9); await later(0.9)
			if not _gone(n): Snd.at("handle", Vector3(0.03, 4.3, 1.35), 6.0, 10.0); hit("door")
		"pantry": Snd.at("voice/m406", ear, -2.0, 3.0, 0.96); hit("voice")
		"bath": await _blink(); _place(Vector3(1.90, 3.42, 1.62), "fours", "hold", Vector3(9.0, 0, 1.55), "ruth", {"y": 3.42, "glow": 0.6}); hit("near"); Snd.ui("hit_b", -5.0, 0.8, "SFX"); await later(2.2); await _blink(); _dismiss()
		"eaves":
			for k in 3: Snd.at("knock", ear, 4.0, 6.0, 0.7); await later(0.55)
			hit("behind")
		"behind the coats": Snd.at("cloth", ear, 2.0, 5.0, 0.7); await later(0.8); Snd.at("breath_out", ear, 2.0, 4.0, 0.66); hit("behind")
		"under the desk": for b in W.find_children("painted_wooden_chair_02*", "", true, false): if b.global_position.distance_to(Vector3(3.7, -2.1, -2.02)) < 0.8: Snd.at("chair", b.global_position, 3.0, 14.0, 0.8); create_tween().tween_property(b, "global_position", b.global_position + Vector3(0.15, 0, -0.30), 1.1); hit("thing")
		"sewing wardrobe": for b in W.find_children("wheelchair_01*", "", true, false): if b.global_position.distance_to(Vector3(1.38, 3.42, -0.88)) < 1.0: Snd.at("creak_long", b.global_position, 2.0, 14.0, 1.4); create_tween().tween_property(b, "global_position", b.global_position + Vector3(0.95, 0, -0.35), 3.4).set_trans(Tween.TRANS_SINE); hit("thing")
		"spare wardrobe": if W.things.has("spare_trunk"): W.things.spare_trunk.move(true, 1.6, true); hit("thing"); await later(3.6); W.things.spare_trunk.move(false, 0.1); Snd.at("drop_wood_0", W.things.spare_trunk.global_position, 2.0, 16.0)
		"his bed": Snd.at("squeal", e + Vector3(-0.5, 0, 0.1), -4.0, 8.0); Game.make_noise(e, 7.0, "squeal"); hit("thing"); await later(1.4); Game.toast.emit("A hearing aid, switched on. It can hear itself.")
		"behind the blankets": Snd.at("cloth", e + Vector3(0.9, -0.4, 0), 2.0, 6.0, 0.8); await later(1.3); Snd.at("gasp_b", e + Vector3(0.7, 0, 0.1), -4.0, 5.0, 1.1); hit("behind")
func _she() -> void:   # there is somebody under here already. She is hiding from it too
	var e: Vector3 = P.cam.global_position; Snd.at("breath_out", e + Vector3(0.2, 0, 0.5), -6.0, 5.0, 1.4); await later(1.9); if _gone("their bed"): Game.seen.erase("hid_their bed"); return
	_place(Vector3(-4.84, 3.425, 0.02), "lie", "hold", Vector3(-9.0, 0, 0.02), "ruth", {"y": 3.425, "glow": 0.0}); man.rotation.y = -PI / 2; man_n = Neck.new(man, "lie"); man_l.visible = true; man_l.global_position = e + Vector3(0.0, 0.08, 0.18); man_l.light_energy = 0.0; Game.cine = true
	var y0: float = P.yaw; var head_: Vector3 = Vector3(-4.17, 3.56, 0.02); var y1 := rad_to_deg(atan2(e.x - head_.x, e.z - head_.z)); var t := 0.0; Snd.still = true
	while t < 6.2:
		var dt := get_process_delta_time(); await get_tree().process_frame; t += dt; var k := smoothstep(0.2, 1.7, t); P.yaw = y0 + wrapf(y1 - y0, -180.0, 180.0) * k; P.pitch = lerpf(P.pitch, -2.0, dt * 2.0); P._aim(); man_l.light_energy = 0.34 * smoothstep(1.0, 2.2, t)
		man_n.roll(1.15 * smoothstep(1.5, 2.6, t) + 0.20 * sin(t * 3.4) * smoothstep(3.0, 3.6, t) * (1.0 - smoothstep(5.2, 5.6, t)))   # she shakes her head. Don't
		if t > 2.0 and t - dt <= 2.0: hit("near"); Snd.ui("swell", -14.0, 1.2, "SFX")
	Game.hud.black.color.a = 1.0; _dismiss(); P.yaw = y0; P._aim(); await later(0.5); Game.hud.black.color.a = 0.0; Game.cine = false; Snd.still = false; await later(1.0); W.once("n161")
func _sat_down() -> void:   # somebody comes in, and sits down on the bed
	_place(Vector3(-2.5, 3.42, 2.65), "walk", "hold", Vector3(-4.2, 0, 3.5), "ruth", {"y": 3.42, "glow": 0.35}); man_a.speed_scale = 0.8; var t := 0.0; var st := 0.0; var a := Vector3(-2.5, 3.42, 2.65); var b := Vector3(-4.38, 3.42, 3.42); hit("far")
	while t < 3.6 and not _gone("your bed"):
		var dt := get_process_delta_time(); await get_tree().process_frame; t += dt; st -= dt; man.position = a.lerp(b, t / 3.6); if st < 0.0: st = 0.66; Snd.at("step_wood_%d" % (randi() % 7), man.position, -6.0, 12.0, 1.25)
	if not _gone("your bed"): man_a.play("stand_c", 0.3); man.rotation.y = PI; await later(1.8)
	if not _gone("your bed"): await _blink(); man.rotation.y = 0.0; man.position = Vector3(-4.42, 3.42, 2.90); man_a.play("sit", 0.0); Snd.at("creak_big", Vector3(-4.4, 3.9, 2.6), 5.0, 12.0, 0.85); P.shake = 0.12; await later(3.2); hit("near")
	await _blink(); _dismiss()
func _company() -> void:   # all four chairs are taken
	var L: Array = []; await _blink(); var ks := ["farmer", "meter", "boy", "ruth"]
	for i in 4: var c: Node3D = W.things.kchairs[i]; var m: Node3D = load("res://scripts/crowd.gd").make(ks[i]); add_child(m); extras.append(m); L.append(m); m.position = c.global_position + Vector3(-0.02 if i < 2 else 0.02, 0, 0); m.rotation.y = PI / 2 if i < 2 else -PI / 2; var a: AnimationPlayer = m.find_children("*", "AnimationPlayer", true, false)[0]; a.play("sit", 0.0); a.seek(0.03, true); m.reset_physics_interpolation()
	for i in 4: Snd.at("chair", L[i].position, -6.0, 8.0, 0.9) if i == 0 else null
	hit("near"); await later(2.4)
	for k in 7:
		if _gone("kitchen table"): break
		Snd.at("drop_wood_1", L[2].position, -12.0, 8.0, 1.8); await later(0.42)
	await later(1.0); await _blink(); for m in L: if is_instance_valid(m): m.queue_free()
	extras.clear()
