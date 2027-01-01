extends Node3D
## Keeps the farm wrong. Watches where you are and what you are doing, and now and then uses it.
## Hard frights are rationed; the small things are not.
var W: Node
var P: Node
var S: Node
var on := false
var soft_t := 24.0       # until the next small wrongness
var hard_t := 70.0       # until something is allowed to show itself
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
# the fire
var ring := false
var ring_t := 0.0
func setup(story: Node) -> void:
	S = story; W = Game.world; P = Game.player; dust = CPUParticles3D.new(); dust.amount = 26; dust.lifetime = 1.8; dust.one_shot = true; dust.emitting = false; dust.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX; dust.emission_box_extents = Vector3(0.35, 0.01, 0.35); dust.direction = Vector3.DOWN; dust.spread = 8.0; dust.gravity = Vector3(0, -1.6, 0); dust.initial_velocity_max = 0.2; var q := QuadMesh.new(); q.size = Vector2(0.012, 0.012); var dm := Mats.plain(Color(0.55, 0.48, 0.36), 1.0); dm.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED; q.material = dm; dust.mesh = q; add_child(dust)
func start() -> void: on = true; soft_t = randf_range(14.0, 26.0); hard_t = randf_range(50.0, 80.0); crumbs.clear(); ghost = 0.0; ab_cool = 0.0; face_cool = 0.0; sit_gone = 0.0
func stop() -> void:
	on = false; _dismiss(); ring = false; if sitter: sitter.visible = false
	_hide_face(); if co_man: co_man.visible = false
	co_t = -1.0; co_k = 0.0
func quiet() -> bool: return Game.busy or Game.cine or Snd.talking > 0.0 or P.freeze or S.dying or Snd.still or Snd.hush > 0.12
func dark() -> bool: return W.cur.day < 0.5
func view(p: Vector3) -> bool: return P.cam.is_position_in_frustum(p)
func sees(p: Vector3, r: float) -> bool: return (p - P.cam.global_position).normalized().dot(-P.cam.global_basis.z) > r
func _process(dt: float) -> void:
	if not on or P == null or Game.hud == null: return
	var pp: Vector3 = P.global_position; var sp: String = W.space_at(pp + Vector3(0, 0.6, 0)); _window(dt, pp); _sitter(dt, pp); _coats(dt, pp); _man(dt, pp); _ring(dt, pp); ab_cool -= dt
	if sp != was: was = sp; walk_t = 0.0
	if quiet() or not dark(): return
	soft_t -= dt; hard_t -= dt
	_follow(dt, pp, sp); _above(dt, pp, sp)
	if soft_t < 0.0: soft_t = randf_range(20.0, 44.0); _small(pp, sp)
	if hard_t < 0.0 and man_mode == "" and face_t < 0.0 and ab_t <= 0.0: _hard(pp, sp)
# ---------------------------------------------------------------- small things
func _small(pp: Vector3, sp: String) -> void:
	var back: Vector3 = P.cam.global_basis.z * Vector3(1, 0, 1); var side: Vector3 = P.cam.global_basis.x * (1.0 if randf() < 0.5 else -1.0); var n := randi() % 6
	if W.inside(pp + Vector3(0, 0.6, 0)):
		match n:
			0, 1: _steps_over(pp + Vector3(0, 2.9, 0))
			2: _shut_a_door(pp)
			3: for k in W.lamps: if W.lamps[k].on and W.power and W.lamps[k].n.global_position.distance_to(pp) < 5.0: W.flicker(k, 1.3)
			4: Snd.at("glass_tap", pp + side * 3.0 + Vector3(0, 1.4, 0), -4.0, 12.0)
			_: Snd.at("knock_slow", pp + back.normalized() * 6.0 + Vector3(0, 1.0, 0), -8.0, 20.0, 0.8)
		return
	match n:
		0: _lull(pp, back)
		1: Snd.at("twig_%d" % (randi() % 4), W.on(pp.x + back.x * 4.0 + side.x, pp.z + back.z * 4.0 + side.z, 0.1), 4.0, 24.0, randf_range(0.8, 1.0))
		2: var d: Vector3 = (Vector3(8, 0, -60) - pp).normalized() * 24.0 + side * 6.0; Snd.at("voice/" + ["m406", "r3", "r4", "m406"].pick_random(), pp + d + Vector3(0, 1.5, 0), 2.0, 46.0)
		3: Snd.at("howl_far", pp + Vector3(randf_range(-30, 30), 4, -70), 2.0, 130.0)
		4: Snd.at("snort", W.on(pp.x + side.x * 15.0, pp.z - 12.0, 1.0), 3.0, 50.0)
		_: Snd.at("step_leaves_%d" % (randi() % 7), W.on(pp.x + back.x * 5.0, pp.z + back.z * 5.0), 0.0, 20.0, 0.7); await get_tree().create_timer(0.55).timeout; Snd.at("step_leaves_%d" % (randi() % 7), W.on(pp.x + back.x * 4.2, pp.z + back.z * 4.2), 0.0, 20.0, 0.7)
func _lull(pp: Vector3, back: Vector3) -> void:   # every insect stops at once, for no reason you can find
	if S.hush.st != S.hush.OFF: return
	Snd.still = true; Snd.insects = 0.0; await get_tree().create_timer(randf_range(4.0, 6.5)).timeout; if on: Snd.at("twig_%d" % (randi() % 4), W.on(pp.x + back.x * 3.0, pp.z + back.z * 3.0, 0.1), 7.0, 24.0, 0.75); await get_tree().create_timer(2.2).timeout
	if on: Snd.still = false; Snd.insects = W.cur.ins
func _steps_over(to: Vector3, n := 6) -> void:
	var a := randf() * TAU; var st := to + Vector3(cos(a) * 5.0, 0, sin(a) * 5.0)
	for i in n:
		if not on: return
		Snd.at("above_%d" % (randi() % 4), st.lerp(to, float(i) / (n - 1)), -2.0, 24.0, randf_range(0.88, 1.0)); await get_tree().create_timer(0.72).timeout
func _shut_a_door(pp: Vector3) -> void:
	for k in W.doors: var d: Door = W.doors[k]; if d.is_open and d.lock == "" and absf(d.global_position.y - pp.y) < 1.5 and d.middle().distance_to(pp) < 9.0 and d.middle().distance_to(pp) > 1.8 and not view(d.middle()): d.toggle(true, false, true); return
	Snd.at("creak_long", pp + Vector3(randf_range(-4, 4), 0.2, randf_range(-4, 4)), 0.0, 18.0, 0.8)
# ---------------------------------------------------------------- footsteps that are not yours
func _follow(dt: float, pp: Vector3, sp: String) -> void:
	if sp != "woods": crumbs.clear(); ghost = 0.0; g_stops = 0; return
	var v: float = Vector2(P.velocity.x, P.velocity.z).length()
	if crumbs.is_empty() or crumbs[-1].distance_to(pp) > 0.4: crumbs.append(pp); if crumbs.size() > 60: crumbs.pop_front()
	if v > 0.6: walk_t += dt; still_t = 0.0
	else: still_t += dt
	if ghost <= 0.0: if walk_t > 9.0 and crumbs.size() > 24: ghost = 8.5; g_stops = 0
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
func _place(p: Vector3, pose: String, mode: String, look_at_: Vector3, kind := "farmer") -> void:
	if man == null or man_kind != kind: if man: man.queue_free()
	if man == null or man_kind != kind or not is_instance_valid(man): man = load("res://scripts/crowd.gd").make(kind); add_child(man); man_a = man.find_children("*", "AnimationPlayer", true, false)[0]; man_kind = kind
	man.visible = true; var q: Vector3 = W.woods.clear_of(p, 0.3); man.position = W.on(q.x, q.z, -0.02); man.rotation.y = atan2(look_at_.x - q.x, look_at_.z - q.z); man_a.play(pose, 0.0); man_a.seek(0.5, true); man.reset_physics_interpolation(); man_mode = mode; man_t = 0.0; man_seen = 0.0
func _dismiss() -> void: man_mode = ""; if man: man.visible = false
func _man(dt: float, pp: Vector3) -> void:
	if man_mode == "" or man == null: return
	man_t += dt; var c := man.position + Vector3(0, 1.4, 0); var d := pp.distance_to(man.position); var v := sees(c, 0.62) and view(c)
	if v: man_seen += dt
	match man_mode:
		"far":   # stands there as long as you don't come closer, and isn't there when you look again
			if d < 10.0 or man_seen > 0.8 and not v or man_t > 40.0 and not v: _dismiss(); hard_t = randf_range(38.0, 70.0)
		"blink":
			if man_seen > 0.5 and man_seen - dt <= 0.5: Snd.ui("hit_b", -4.0, 0.8, "SFX"); P.flick = 0.35
			if man_seen > 0.82 or man_t > 3.0: _dismiss()
		"hold": pass
		"close": if man_t > 0.20: _dismiss()
func _hard(pp: Vector3, sp: String) -> void:
	hard_t = randf_range(38.0, 64.0); var f: Vector3 = -P.cam.global_basis.z * Vector3(1, 0, 1); f = f.normalized(); var r := f.cross(Vector3.UP)
	if W.inside(pp + Vector3(0, 0.6, 0)):
		if P.light_on and randf() < 0.45: _flash(pp, f)
		else: _small(pp, sp)
		return
	if P.light_on and randf() < 0.4: _flash(pp, f); return
	for i in 14:   # somewhere at the edge of what the fog lets you see
		var a := randf_range(-0.62, 0.62); var d := randf_range(17.0, 25.0) * (0.75 if W.tod == "deep" else 1.0); var p: Vector3 = pp + (f * cos(a) + r * sin(a)) * d
		if W.space_at(p + Vector3(0, 0.8, 0)) in ["yard", "woods", "field"] and not W.paved(p.x, p.z): _place(p, ["stand", "stand_c", "stare", "stand_b"].pick_random(), "far", pp if randf() < 0.6 else p + (p - pp), ["farmer", "hunter", "meter", "boy"].pick_random()); return
func _flash(pp: Vector3, f: Vector3) -> void:   # the light stutters, and for one stutter you are not alone
	var hit := get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(pp + Vector3(0, 1.3, 0), pp + Vector3(0, 1.3, 0) + f * 3.4, 1)); if not hit.is_empty(): hard_t = 12.0; return
	hard_t = randf_range(110.0, 170.0); P.flick = 0.16; Snd.ui("click", -8.0, 0.7); await get_tree().create_timer(0.55).timeout; if not on or not P.light_on or quiet(): return
	P.flick = 0.2; await get_tree().create_timer(0.2).timeout; var q: Vector3 = P.global_position + f * 2.3; if W.inside(pp + Vector3(0, 0.6, 0)): _place(q, "stare", "close", P.global_position); man.position.y = P.global_position.y; man.reset_physics_interpolation()
	else: _place(q, "stare", "close", P.global_position)
	Snd.ui("shock", -5.0, randf_range(0.95, 1.05), "SFX"); P.shake = 0.5; await get_tree().create_timer(0.2).timeout; P.flick = 0.45; _dismiss(); await get_tree().create_timer(1.4).timeout; Snd.fear = 0.8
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
