extends Node3D
## Everybody. They only move when nobody is looking.
var nerve := 0.8          # look at one and it stops. When you look away, it takes about this long to dare
const KIND := ["hunter", "farmer", "meter", "boy", "hunter", "farmer", "meter", "boy", "hunter", "farmer", "boy", "walt", "dale"]
var people: Array = []
var mode := "off"        # still, near, turned, ring, off
var min_d := 4.5
var speed := 0.5
var on := false
var seen := 0
var whisper_t := 6.0
var pack := Pack.new()
var tokens := 3          # how many of them may come right up to you at once. The rest wait their turn, all round you
var first: Array = []
var first_t := 0.0
signal caught
func _ready() -> void: visible = false
static func make(k: String) -> Node3D:
	var m: Node3D = load("res://assets/creatures/p_%s.glb" % k).instantiate()
	for o in m.find_children("*", "MeshInstance3D", true, false):
		o.extra_cull_margin = 1.0
		for i in o.mesh.get_surface_count():
			var n: String = o.mesh.surface_get_material(i).resource_name; var mt: Material
			if n == "void": mt = Mats.plain(Color(0.004, 0.003, 0.003), 0.25)
			elif n.begins_with("hair"): var h := ShaderMaterial.new(); h.shader = Mats.hair(); h.set_shader_parameter("tex", load("res://assets/creatures/tex/%s_d.png" % n)); mt = h
			elif n.begins_with("skin"): mt = Mats.creature(n + "_d.jpg", "none", Color(0.45, 0.53, 0.57), 0.6, 0.35, 0.60, 5.0); mt.set_shader_parameter("hollow", 1.0)
			else: mt = Mats.creature(n + "_d.jpg", n + "_n.jpg", Color(0.46, 0.45, 0.41), 0.9, 0.25, 0.44, 7.0)
			o.set_surface_override_material(i, mt)
	return m
## Skin, hair and cloth the colour they were.
static func wake(n: Node3D, kind: String) -> void:
	for o in n.find_children("*", "MeshInstance3D", true, false):
		for i in o.mesh.get_surface_count():
			var q: Material = o.get_surface_override_material(i); if not q is ShaderMaterial: continue
			q = q.duplicate()
			if q.get_shader_parameter("hollow") != null: q.set_shader_parameter("hollow", 0.0); q.set_shader_parameter("clay_amt", 0.0); q.set_shader_parameter("wet", 0.12); q.set_shader_parameter("tint", Color(0.95, 0.80, 0.70))
			elif q.get_shader_parameter("tint") != null: q.set_shader_parameter("clay_amt", 0.06); q.set_shader_parameter("wet", 0.1); q.set_shader_parameter("tint", Color(0.84, 0.82, 0.78) if not kind.begins_with("nell") else Color(0.66, 0.72, 0.58))
			elif kind in ["walt", "nellold"]: q.set_shader_parameter("grey", 0.85)
			o.set_surface_override_material(i, q)
func setup() -> void:
	if not people.is_empty(): return
	for i in KIND.size(): var m := make(KIND[i]); add_child(m); var a: AnimationPlayer = m.find_children("*", "AnimationPlayer", true, false)[0]; a.play(["stand", "stand_b", "stand_c"][i % 3]); m.scale = Vector3.ONE * randf_range(0.96, 1.04); people.append({"n": m, "a": a, "p": Vector3.ZERO, "y": 0.0, "k": KIND[i], "act": true, "t": randf() * 3.0, "s": randf_range(0.8, 1.25), "mv": Vector3.ZERO, "since": 3.0, "th": randf() * 0.25})
func place(i: int, x: float, z: float, y: float, act := true) -> void: var q: Dictionary = people[i]; q.p = Game.world.unstick(Game.world.on(x, z), 0.24); q.y = y; q.act = act; q.n.position = q.p; q.n.rotation.y = y; q.n.visible = act; q.n.reset_physics_interpolation()
func pose(i: int, a: String) -> void: people[i].a.play(a, 0.0)
func lit(p: Vector3) -> bool:   # is this one being looked at?
	var c: Camera3D = get_viewport().get_camera_3d(); var d := c.global_position.distance_to(p); if d > 46.0: return true
	if not (c.is_position_in_frustum(p + Vector3(0, 1.5, 0)) or c.is_position_in_frustum(p + Vector3(0, 0.4, 0))): return false
	var pl: Node = Game.player; if Game.world.cur.day > 0.3: return true
	return pl.light_on and pl.flick <= 0.02 and d < 24.0 or d < 2.2
func count(within: float) -> int:
	var k := 0; var c: Vector3 = Game.player.global_position; for q in people: if q.act and q.p.distance_to(c) < within: k += 1
	return k
func _physics_process(dt: float) -> void:
	if mode == "off": return
	var pp: Vector3 = Game.player.global_position; var near := 99.0; seen = 0; whisper_t -= dt; pack.study(dt); var at: PackedVector3Array = []; var ix := {}; for i in people.size(): if people[i].act: ix[i] = at.size(); at.append(people[i].p)
	first_t -= dt; if first_t < 0.0:
		first_t = 0.5; var L: Array = range(people.size()).filter(func(k): return people[k].act and not k in first); L.sort_custom(func(a, b): return people[a].p.distance_squared_to(pp) < people[b].p.distance_squared_to(pp))
		first = first.filter(func(k): return people[k].act and people[k].p.distance_to(pp) < 7.0 and people[k].since > 0.0).slice(0, tokens)   # whoever you are looking at loses their turn to somebody you aren't
		for k in L: if first.size() < tokens and people[k].since > 0.0: first.append(k)
	for i in people.size():
		var q: Dictionary = people[i]; if not q.act: continue
		var was: Vector3 = q.p; var d: float = Vector2(pp.x - q.p.x, pp.z - q.p.z).length(); near = minf(near, d)
		if lit(q.p): seen += 1; q.since = 0.0; continue
		q.since += dt
		if d > 60.0: continue
		q.t -= dt
		if mode in ["near", "turned", "ring"] and q.since > nerve * (1.6 - 0.6 * q.s):
			q.th -= dt; if q.th < 0.0: q.th = 0.25; q.mv = pack.step(at, ix[i], pp, q.since, q.s, false)   # each of them thinks for itself
			var fwd := Vector3(pp.x - q.p.x, 0, pp.z - q.p.z) / maxf(d, 0.05); var mv: Vector3 = q.mv; var inw := mv.dot(fwd); var lim := min_d if i in first else maxf(min_d, 3.1); if lim > 1.0 and d < lim + 0.5 and inw > 0.0: mv -= fwd * inw * clampf((lim + 0.5 - d) / 0.5, 0.0, 1.0)   # as near as they are allowed. They can still go round you
			if mv.length() > 0.05: var np: Vector3 = q.p + mv * speed * q.s * dt * (2.0 if d > 16.0 else 1.0); if not Game.world.inside(np + Vector3(0, 0.8, 0)) and not Game.world.space_at(np + Vector3(0, 0.8, 0)) in ["stable", "shed", "barn"]: q.p = Game.world.on(np.x, np.z)
			for j in people.size(): if j != i and people[j].act: var o: Vector3 = q.p - people[j].p; o.y = 0; var l := o.length(); if l < 0.95 and l > 0.01: q.p += o / l * (0.95 - l) * 0.5
		if mode == "watch":
			if q.t < 0.0: q.y = atan2(pp.x - q.p.x, pp.z - q.p.z); q.a.play(["stare", "stare", "stand"].pick_random(), 0.0)
		elif mode in ["turned", "ring"] or (mode == "near" and d < 7.0 and q.t < 0.0 and randf() < 0.4): q.y = atan2(pp.x - q.p.x, pp.z - q.p.z) + (0.0 if mode != "near" else PI)
		if q.t < 0.0 and mode == "watch": q.t = randf_range(0.5, 1.6)
		elif q.t < 0.0:
			q.t = randf_range(0.7, 2.4); var a: String = ["stand", "stand_b", "stand_c"].pick_random()
			if mode == "near" and d < 9.0 and randf() < 0.35: a = "twist"
			elif mode in ["turned", "ring"]: a = ["stare", "stare", "stand_c", "lean", "reach"].pick_random() if d < 9.0 else ["stand_b", "stare", "stand"].pick_random()
			if d < 2.6 and mode != "ring": a = "reach"
			q.a.play(a, 0.0); if d < 14.0: Snd.at("corn_%d" % (randi() % 7) if Game.world.mask(q.p.x, q.p.z).g > 0.5 else "step_leaves_%d" % (randi() % 7), q.p, -8.0, 16.0, 0.8)
		if d < 34.0 and q.p.distance_squared_to(was) > 0.0000001: q.p = Game.world.squeeze(was, q.p, 0.25); q.p.y = Game.world.ground(q.p.x, q.p.z)
		q.n.position = q.p; q.n.rotation.y = q.y; q.n.reset_physics_interpolation()
		if d < 1.05 and q.since > 0.5 and mode != "ring" and min_d < 1.0: mode = "off"; Game.set_flag("crowd_got"); caught.emit(); return
	Snd.bed("murmur", lerpf(-52.0, -13.0, smoothstep(16.0, 2.5, near))); if Snd.hush_goal < 0.05: Snd.fear = smoothstep(7.0, 1.5, near)
func off() -> void: mode = "off"; visible = false; Snd.bed("murmur", -80.0); for q in people: q.act = false; q.n.visible = false
func grab(cam: Camera3D) -> void:   # hands and faces out of the dark
	var f := -cam.global_basis.z; f.y = 0; f = f.normalized(); var r := f.cross(Vector3.UP)
	for i in 5: var q: Dictionary = people[[12, 11, 2, 0, 1][i]]; q.n.visible = true; var o: Vector3 = [f * 0.82, f * 0.95 + r * 0.55, f * 0.95 - r * 0.55, f * 1.4 + r * 0.25, f * 1.45 - r * 0.3][i]; q.n.position = Game.player.global_position + o; q.n.rotation.y = atan2(-o.x, -o.z); q.a.play("stare" if i in [0, 3] else "reach", 0.0); q.n.reset_physics_interpolation()
