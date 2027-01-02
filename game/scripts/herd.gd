extends Node3D
## The Uprights. They do what you do. Stand and they stand, walk and they walk, run and they run faster.
## Get down on the ground and they get down too, and for a while they are only deer.
enum {DEER, RISE, UP, DROP, GONE, KILL}
var L: Array = []
var on := false
var low_t := 0.0         # how long you have been down
var high_t := 0.0        # how long you have been up
var hunt := true         # false: they only watch
var near_d := 99.0
var rising := 0          # how many are standing
var pack := Pack.new()
signal caught
signal stood
signal left
static func make() -> Node3D:
	var m: Node3D = load("res://assets/creatures/upright.glb").instantiate()
	for o in m.find_children("*", "MeshInstance3D", true, false): o.extra_cull_margin = 2.0; for i in o.mesh.get_surface_count(): o.set_surface_override_material(i, Mats.creature("skull_d.jpg", "skull_n.jpg", Color(0.95, 0.92, 0.86), 0.55, 0.2, 0.0, 8.0) if o.name.begins_with("Skull") else Mats.creature("upright_d.jpg", "upright_n.jpg", Color(0.9, 0.88, 0.85), 0.6, 0.45, 0.0, 9.0))
	var an: AnimationPlayer = m.find_children("*", "AnimationPlayer", true, false)[0]; for a in ["stand", "walk", "run", "four", "graze", "walk4"]: an.get_animation(a).loop_mode = Animation.LOOP_LINEAR
	an.playback_default_blend_time = 0.3; return m
func add(p: Vector3, standing := false, learned := false) -> Dictionary:
	var m := make(); add_child(m); var q := {"n": m, "a": m.find_children("*", "AnimationPlayer", true, false)[0], "p": Game.world.on(p.x, p.z), "y": randf() * TAU, "st": UP if standing else DEER, "t": randf_range(0.0, 2.0), "s": randf_range(0.92, 1.1), "learned": learned, "go": Vector3.ZERO, "step": 0.0, "spd": 0.0, "wake": 26.0}
	m.scale = Vector3.ONE * randf_range(0.97, 1.08); m.position = q.p; m.rotation.y = q.y; q.a.play("stand" if standing else "graze"); q.a.seek(randf() * 3.0, true); m.reset_physics_interpolation(); L.append(q); on = true; visible = true; return q
func clear() -> void:
	for q in L: q.n.queue_free()
	L.clear(); on = false; near_d = 99.0; rising = 0
func count_near(r: float) -> int:
	var k := 0; for q in L: if q.st != GONE and q.p.distance_to(Game.player.global_position) < r: k += 1
	return k
func play(q: Dictionary, a: String, s := 1.0) -> void:
	if q.a.current_animation != a: q.a.play(a)
	q.a.speed_scale = s
func send_off() -> void:   # they lose interest and go
	for q in L: if q.st in [DEER, DROP]: _leave(q, randf_range(0.0, 1.6))
func _leave(q: Dictionary, wait := 0.0) -> void:
	q.st = GONE; q.t = -wait; var d: Vector3 = q.p - Game.player.global_position; d.y = 0; q.go = d.normalized().rotated(Vector3.UP, randf_range(-0.5, 0.5))
func _physics_process(dt: float) -> void:
	if not on or L.is_empty(): return
	var P: Node = Game.player; var pp: Vector3 = P.global_position; var v: float = Vector2(P.velocity.x, P.velocity.z).length(); var low: bool = P.crouching or P.hidden; low_t = low_t + dt if low else 0.0; high_t = high_t + dt if not low else 0.0; near_d = 99.0; rising = 0; var w: Node = Game.world
	pack.study(dt); var at: PackedVector3Array = []; var who: Array = []; for q in L: if q.st in [RISE, UP]: at.append(q.p); who.append(q)
	for q in L.duplicate():
		var to: Vector3 = pp - q.p; to.y = 0; var d := to.length(); var face := atan2(to.x, to.z); q.t += dt
		if q.st != GONE: near_d = minf(near_d, d)
		match q.st:
			DEER:
				if q.t > 2.5 and randf() < dt * 0.3: q.t = 0.0; play(q, ["graze", "four", "graze"].pick_random())
				if d < q.wake and high_t > (0.55 if d < 14.0 else 1.4) + fmod(q.s * 7.0, 0.35): q.st = RISE; q.t = 0.0; play(q, "rise"); Snd.at("bone_%d" % (randi() % 6), q.p + Vector3.UP, 1.0, 34.0, randf_range(0.5, 0.7)); stood.emit()
				elif low_t > 9.0 and d > 5.0 and randf() < dt * 0.25: _leave(q)
				if d < 9.0 and q.a.current_animation == "four": q.y = lerp_angle(q.y, face, dt * 0.8)
			RISE:
				q.y = lerp_angle(q.y, face, dt * 1.6); rising += 1
				if q.t > 1.0 and q.t - dt <= 1.0: Snd.at("bone_%d" % (randi() % 6), q.p + Vector3.UP * 1.5, 3.0, 34.0, 0.55)
				if q.t > 2.2: q.st = UP; q.t = 0.0; play(q, "stand")
			UP:
				rising += 1; q.y = lerp_angle(q.y, face, dt * 3.0)
				if low_t > 0.5 + fmod(q.s * 5.0, 0.5) and not q.learned: q.st = DROP; q.t = 0.0; play(q, "drop"); Snd.at("step_leaves_%d" % (randi() % 7), q.p, 0.0, 22.0, 0.6); continue
				var sp := 0.0
				if hunt and not low: sp = v * (1.5 if v > 3.4 else 1.08) * q.s if v > 0.35 else 0.0
				q.spd = lerpf(q.spd, sp, dt * 4.0)
				if q.spd > 0.25: play(q, "run" if q.spd > 3.2 else "walk", clampf(q.spd / (5.2 if q.spd > 3.2 else 1.35), 0.5, 1.5)); q.p = _go(q.p, _way(q, at, who, pp, to / maxf(d, 0.01), d, dt) * q.spd * dt); _tread(q, dt)
				else: play(q, "tilt" if d < 7.0 and q.t > 4.0 and fmod(q.t, 7.0) > 4.0 else "stand")
				if d < 1.5 and not low: q.st = KILL; caught.emit(); return
			DROP:
				if q.t > 1.5: q.st = DEER; q.t = 0.0; play(q, "graze")
			GONE:
				if q.t < 0.0: play(q, "four"); continue
				q.y = lerp_angle(q.y, atan2(q.go.x, q.go.z), dt * 5.0); play(q, "walk4", 2.3); q.p = _go(q.p, q.go * 5.2 * dt); _tread(q, dt, 1.5)
				if d > 40.0 or q.t > 9.0: q.n.queue_free(); L.erase(q); left.emit(); continue
		q.p.y = w.ground(q.p.x, q.p.z); q.n.position = q.p; q.n.rotation.y = q.y
	if Snd.hush_goal < 0.05: Snd.fear = maxf(Snd.fear - dt * 0.2, smoothstep(13.0, 3.0, near_d) * (1.0 if rising > 0 else 0.35))
## When there are a few of them they don't all come straight at you. Some of them go where you are going to be.
func _way(q: Dictionary, at: PackedVector3Array, who: Array, pp: Vector3, straight: Vector3, d: float, dt: float) -> Vector3:
	if who.size() < 3 or d < 2.6: return straight
	q.th = q.get("th", 0.0) - dt; if q.th <= 0.0: q.th = 0.25; var i := who.find(q); q.mv = pack.step(at, i, pp, 3.0, q.s, true) if i >= 0 else straight
	var m: Vector3 = q.get("mv", straight); return m.normalized() if m.length() > 0.2 else straight
func _go(p: Vector3, v: Vector3) -> Vector3: return Game.world.squeeze(p, Game.world.woods.clear_of(p + v, 0.35), 0.3)
func _tread(q: Dictionary, dt: float, every := 0.95) -> void:
	q.step += q.spd * dt if q.st != GONE else 5.2 * dt
	if q.step > every: q.step = 0.0; Snd.at("step_leaves_%d" % (randi() % 7), q.p, 1.0, 26.0, randf_range(0.6, 0.8))
func grab(cam: Camera3D) -> void:
	var b: Dictionary = L[0]; for q in L: if q.p.distance_to(cam.global_position) < b.p.distance_to(cam.global_position): b = q
	var f := -cam.global_basis.z; f.y = 0; f = f.normalized(); b.n.position = Game.player.global_position + f * 1.02 + Vector3(0, -0.28, 0); b.n.rotation.y = atan2(-f.x, -f.z); b.a.play("grab", 0.0); b.a.speed_scale = 1.25; b.n.reset_physics_interpolation(); on = false
