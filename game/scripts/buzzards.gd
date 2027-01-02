class_name Buzzards
extends Node3D
## Turkey vultures, and they behave like it. By day they ride the warm air in slow circles over whatever is dead, or whatever is about to kill something.
## They come down to feed, they roost together at dusk, and at first light they sit with their wings open to dry them. They have no voice. They can hiss,
## and that is all, so they are the only birds it has left alone.
## What they are for: where they circle, something is wrong underneath. Where they all look, there it is. And if anything puts them up, whoever is
## listening hears eight pairs of wings. That can be you, running. It can be something you threw. Or it can be something that isn't you at all.
enum {PERCH, FLY, SOAR, FEED}
var W: Node
var birds: Array = []
var sets := {}
var at := ""             # where they roost now
var goal := ""           # where they will be going, when they are ready
var gifts := {}
var folk: Node3D         # the people in the field, when they are sitting on them
var dead: Node3D         # what they found by the lane
var meal := Vector3.ZERO
var flushed := 0.0       # how long ago something put them up
static var kit: Array = []
func setup(w: Node, snag: Array) -> void:
	W = w; sets.tree = snag; var B: Transform3D = W.barn_x
	sets.barn = []; for x in [-7.3, -5.9, -5.0, -2.6, 1.9, 3.1, 5.4, 7.9]: sets.barn.append(B * Vector3(x, 12.66, 0.0))
	sets.house = []; for x in [-5.2, -3.9, -3.2, -1.1, 0.4, 1.2, 3.4, 4.9]: sets.house.append(Vector3(x, 8.83, 0.9))
	var P := func(f: Array, i: int, up: float) -> Vector3: return W.on(f[i][0], f[i][1], up)
	sets.lane = [P.call(W.lay.rail[1], 0, 1.38), P.call(W.lay.rail[1], 1, 1.38), P.call(W.lay.rail[1], 2, 1.38), P.call(W.lay.rail[1], 3, 1.38), P.call(W.lay.rail[0], -1, 1.38), P.call(W.lay.rail[0], -2, 1.38), P.call(W.lay.rail[2], 0, 1.38), W.on(-9.25, 34.9, 1.2)]
	sets.porch = []; for x in [1.9, 2.55, 3.1, 4.3, 4.85, 5.5, 6.05]: sets.porch.append(Vector3(x, 1.435, 5.50))
	sets.spring = []; for x in [-2.9, -2.1, -1.5, -0.2, 0.9, 1.6, 2.7]: sets.spring.append(W.shed_x * Vector3(x, 3.02, 0.0))
	sets.path = []; for i in 8: var k := i / 7.0; var p := Vector2(0.6, -25.6).lerp(Vector2(1.4, -11.4), k); sets.path.append(W.on(p.x + (1.75 if i % 2 else -1.75), p.y, 0.0))
	for i in 8:
		var v: Node3D = W.prop("vulture", W.on(30.0, 30.0), randf() * 360.0, {"par": self, "dead": 1, "s": randf_range(0.98, 1.1)}); v.collision_layer = 0; birds.append({"n": v, "t": randf() * 2.0, "y": v.rotation_degrees.y, "f": make(), "st": PERCH, "p": Vector3.ZERO, "v": Vector3.ZERO, "to": Vector3.ZERO, "wait": 0.0, "ph": randf() * 9.0, "air": 0.0, "i": i, "hop": 0.0}); birds[-1].f.visible = false; add_child(birds[-1].f)
		for m in v.find_children("*", "MeshInstance3D", true, false): m.visibility_range_end = 150.0; W.tiny[m] = 150.0
	_carcass(); _sit("tree"); Game.noise.connect(_heard)
func go(where: String) -> void: if at != where: goal = where
func _sit(where: String) -> void:
	at = where; goal = ""
	if where == "folk": return
	for v in birds: _settle(v)
	gift(where)
const WING := [[0.0, 0.10, -0.20, 0.000], [0.14, 0.13, -0.24, 0.018], [0.28, 0.14, -0.26, 0.026], [0.42, 0.12, -0.25, 0.022]]   # out along the wing: where it starts, where it ends, and how high the front edge is
## One with its wings open: a body, and two joints in each wing.
static func make() -> Node3D:
	if kit.is_empty(): _model()
	var n := Node3D.new(); var b := MeshInstance3D.new(); b.mesh = kit[0]; n.add_child(b)
	for s in [-1.0, 1.0]:
		var w := Node3D.new(); w.name = "L" if s < 0.0 else "R"; n.add_child(w); w.position = Vector3(0.055 * s, 0.035, 0.06); var a := MeshInstance3D.new(); a.mesh = kit[1]; a.scale.x = s; w.add_child(a); var h := Node3D.new(); h.name = "H"; w.add_child(h); h.position = Vector3(0.42 * s, 0.022, 0); var t := MeshInstance3D.new(); t.mesh = kit[2]; t.scale.x = s; h.add_child(t)
	for m in n.find_children("*", "MeshInstance3D", true, false): m.visibility_range_end = 190.0
	n.scale = Vector3.ONE * 1.08; n.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF; return n
static func _model() -> void:
	var dark := Mats.plain(Color(0.050, 0.041, 0.035), 0.82); dark.cull_mode = BaseMaterial3D.CULL_DISABLED; var pale := Mats.plain(Color(0.30, 0.285, 0.27), 0.7); pale.cull_mode = BaseMaterial3D.CULL_DISABLED; var red := Mats.plain(Color(0.34, 0.085, 0.065), 0.55); var bone := Mats.plain(Color(0.72, 0.66, 0.55), 0.5)
	var body := ArrayMesh.new(); var t := SurfaceTool.new(); t.begin(Mesh.PRIMITIVE_TRIANGLES); var ring := [[-0.30, 0.02, 0.01], [-0.20, 0.055, 0.0], [-0.04, 0.092, -0.008], [0.10, 0.088, 0.0], [0.19, 0.060, 0.012], [0.235, 0.038, 0.014]]
	_tube(t, ring); for q in [[-0.10, -0.045], [-0.045, 0.045], [0.045, 0.10]]: var z0 := -0.24; for p in [Vector3(q[0] * 0.5, 0.005, z0), Vector3(q[1] * 0.5, 0.005, z0), Vector3(q[1], 0.0, z0 - 0.27), Vector3(q[0] * 0.5, 0.005, z0), Vector3(q[1], 0.0, z0 - 0.27), Vector3(q[0], 0.0, z0 - 0.27)]: t.add_vertex(p)
	t.generate_normals(); t.commit(body); body.surface_set_material(0, dark)
	t = SurfaceTool.new(); t.begin(Mesh.PRIMITIVE_TRIANGLES); _tube(t, [[0.23, 0.034, 0.014], [0.265, 0.036, 0.012], [0.30, 0.030, 0.006], [0.325, 0.016, -0.002]]); t.generate_normals(); t.commit(body); body.surface_set_material(1, red)
	t = SurfaceTool.new(); t.begin(Mesh.PRIMITIVE_TRIANGLES); _tube(t, [[0.318, 0.015, -0.001], [0.345, 0.010, -0.007], [0.358, 0.003, -0.020]]); t.generate_normals(); t.commit(body); body.surface_set_material(2, bone)
	var inner := ArrayMesh.new(); var outer := ArrayMesh.new()
	for k in 2:   # the dark lining above, and the silver flight feathers you only see from underneath
		t = SurfaceTool.new(); t.begin(Mesh.PRIMITIVE_TRIANGLES); var dy := -0.006 * k
		for i in WING.size() - 1:
			var a: Array = WING[i]; var b: Array = WING[i + 1]; var mid := 0.45 if k else 0.0; var p := Vector3(a[0], a[3] + dy - mid * 0.02, lerpf(a[1], a[2], mid)); var q := Vector3(b[0], b[3] + dy - mid * 0.02, lerpf(b[1], b[2], mid)); var r := Vector3(b[0], b[3] * 0.35 + dy, b[2]); var s := Vector3(a[0], a[3] * 0.35 + dy, a[2]); for v in [p, r, q, p, s, r]: t.add_vertex(v)
		t.generate_normals(); t.commit(inner); inner.surface_set_material(k, pale if k else dark)
		t = SurfaceTool.new(); t.begin(Mesh.PRIMITIVE_TRIANGLES)
		if k == 0: for v in [Vector3(0, 0, 0.12), Vector3(0.17, -0.004, -0.14), Vector3(0.20, 0.0, 0.08), Vector3(0, 0, 0.12), Vector3(0, -0.01, -0.25), Vector3(0.17, -0.004, -0.14)]: t.add_vertex(v)
		for f in 7:   # and seven fingers
			var u := f / 6.0; var root := Vector3(0.05 + 0.13 * (1.0 - u), dy, lerpf(0.07, -0.16, u)); var an := lerpf(0.10, -1.15, u); var d := Vector3(cos(an), 0.06 * (1.0 - u), sin(an)); var sd := Vector3(-d.z, 0, d.x).normalized() * 0.021; var L := lerpf(0.34, 0.20, u); var tip := root + d * L
			for v in [root - sd, tip - sd * 0.7, tip + sd * 0.7, root - sd, tip + sd * 0.7, root + sd * 1.2]: t.add_vertex(v)
		t.generate_normals(); t.commit(outer); outer.surface_set_material(k, pale if k else dark)
	kit = [body, inner, outer]
static func _tube(t: SurfaceTool, ring: Array) -> void:
	for i in ring.size() - 1:
		for k in 9:
			var q := []
			for e in [[i, k], [i, k + 1], [i + 1, k + 1], [i + 1, k]]: var r: Array = ring[e[0]]; var a: float = e[1] * TAU / 9.0; q.append(Vector3(cos(a) * r[1], sin(a) * r[1] * 0.92 + r[2], r[0]))
			for j in [0, 2, 1, 0, 3, 2]: t.add_vertex(q[j])
## up: how far the wings are raised. fold: how far the hand is bent back.
func _wings(f: Node3D, up: float, tip: float, fold := 0.0) -> void:
	for s in ["L", "R"]: var k := -1.0 if s == "L" else 1.0; var w: Node3D = f.get_node(s); w.rotation = Vector3(0, fold * 0.55 * k, up * k); w.get_node("H").rotation = Vector3(0, -fold * 1.1 * k, tip * k)
# ---- what they found
func _carcass() -> void:   # by the lane, where you leave the car
	meal = W.on(-10.9, 41.0); dead = load("res://scripts/herd.gd").make(); add_child(dead); var a: AnimationPlayer = dead.find_children("*", "AnimationPlayer", true, false)[0]; a.play("four", 0.0); a.seek(0.4, true); a.pause(); dead.transform = Transform3D(Basis(Vector3.UP, 1.1) * Basis(Vector3.BACK, 1.50), meal + Vector3(0, 0.20, 0)); dead.scale = Vector3.ONE * 0.94
	var m := MeshInstance3D.new(); var q := PlaneMesh.new(); q.size = Vector2(1.9, 1.5); m.mesh = q; var s := ShaderMaterial.new(); s.shader = Shader.new(); s.shader.code = "shader_type spatial; render_mode cull_disabled, shadows_disabled; void fragment(){ vec2 p=UV-0.5; float a=atan(p.y,p.x); float r=length(p)*2.0*(1.0+0.16*sin(a*3.0)+0.09*sin(a*7.0+1.0)); ALBEDO=vec3(0.050,0.012,0.009); ROUGHNESS=0.35; ALPHA=smoothstep(1.0,0.45,r)*0.86; }"; m.material_override = s; m.visibility_range_end = 40.0; add_child(m); m.position = meal + Vector3(0.1, 0.05, 0.15); dead.set_meta("stain", m)
	var b: StaticBody3D = W.box_body(meal + Vector3(0, 0.35, 0), Vector3(1.7, 0.9, 1.3)); dead.set_meta("b", b)
	W.act_on(b, func(): return "Dead deer" if dead.visible else "Flattened grass", func():
		if dead.visible: Snd.at("cloth", meal, -14.0); Game.toast.emit("Its ears are gone. Taken off clean, close to the skull. The birds have left the front legs alone. You look at why, and then you look at the lane instead." if Game.once_("deer1") else "You've seen its front feet. You don't look again.")
		else: Game.toast.emit("Something was lying here. Tracks lead away from it. Two feet, not four."))
func _meal_on() -> bool: return dead != null and dead.visible
# ---- and what they do about it
func _spot(v: Dictionary) -> Variant:   # its place at the roost, or nothing if there isn't room
	if at == "folk" or not sets.has(at) or v.i >= sets[at].size(): return null
	return sets[at][v.i] - Vector3(0, 0.10 if at == "tree" else 0.03, 0)
func _settle(v: Dictionary) -> void:
	var p = _spot(v); v.st = PERCH; v.air = 0.0; v.f.visible = false; v.n.visible = p != null; v.n.rotation_degrees.x = 0.0; if p != null: v.n.position = p; v.p = p; v.n.reset_physics_interpolation()
func _up(v: Dictionary, wait := 0.0) -> void:   # off the perch, by main force
	if v.st in [FLY, SOAR]: v.wait = 0.0; return
	v.wait = wait; v.st = FLY; v.air = -wait; v.p = v.n.position; var a := randf() * TAU; v.v = Vector3(cos(a), 1.2, sin(a)) * 1.6
## Everything that was sitting down goes up at once. why: "you", "it" or "thrown".
func flush(why: String) -> void:
	if flushed > 0.0 or not visible or birds.is_empty(): return
	flushed = 24.0; var c := Vector3.ZERO; var k := 0
	for v in birds: if v.n.visible and v.st in [PERCH, FEED]: c += v.n.position; k += 1
	if k == 0: return
	c /= k; for v in birds: _up(v, randf() * 0.7)
	Snd.at("wings", c, 6.0, 70.0, randf_range(0.94, 1.04)); get_tree().create_timer(0.9, false).timeout.connect(func(): Snd.at("wing_%d" % (randi() % 3), c + Vector3(0, 4, 0), 2.0, 60.0))
	if why != "it": Game.make_noise(c, 30.0, "wings")
	elif Game.once_("birds_it"): Game.toast.emit("Something put the birds up. It wasn't you.")
	if Game.player and c.distance_to(Game.player.global_position) < 12.0: Game.player.shake = 0.22
	if goal == "" and at != "folk" and at != "tree": goal = "tree" if at != "barn" and randf() < 0.5 else ("barn" if at != "barn" else "tree")
func _heard(p: Vector3, reach: float, what: String) -> void:
	if what == "wings" or not visible or flushed > 0.0 or at == "folk" or Game.cine or reach < 7.0: return
	for v in birds: if v.n.visible and v.st in [PERCH, FEED] and v.n.position.distance_to(p) < minf(reach * 0.75, 9.0): flush("you" if Game.player and p.distance_to(Game.player.global_position) < 2.0 else "thrown"); return
var center := Vector3.ZERO
var want := 0                # how many of them are up
var mood := 0.0
func _plan() -> void:   # once a second: who should be where
	var day: float = W.cur.get("day", 0.0); var h := threat(); var outside: bool = h != null and not W.inside(h.global_position + Vector3(0, 0.6, 0)); var S: Node = W.story
	if dead: var on_: bool = Game.chapter <= 1 and not (S and S.get_node_or_null("Film")) or Game.chapter == 0; if dead.visible != on_: dead.visible = on_; dead.get_meta("stain").visible = true
	want = 0 if day < 0.2 else (4 if day < 0.5 else 6); if at == "folk": want = 0
	var over: Vector3 = h.global_position if outside else (meal if _meal_on() else (W.woods.pit if W.woods else Vector3.ZERO)); center = center.lerp(Vector3(over.x, 0, over.z), 1.0 if center == Vector3.ZERO else 0.12)
	# something other than you, close underneath them
	if outside and flushed <= 0.0 and W.cur.get("day", 0.0) < 0.5: for v in birds: if v.n.visible and v.st == PERCH and v.n.position.distance_to(h.global_position) < 7.5: flush("it"); break
	# you, running at them, or a light in their eyes
	var P: Node = Game.player; if P and flushed <= 0.0 and not Game.cine and at != "folk":
		for v in birds:
			if not v.n.visible or not v.st in [PERCH, FEED]: continue
			var d: float = v.n.position.distance_to(P.global_position); var sp := Vector2(P.velocity.x, P.velocity.z).length()
			if d < (3.2 if sp < 1.4 else (5.0 if sp < 3.0 else 9.5)): flush("you"); break
			if P.light_on and d < 13.0 and (-P.lamp.global_basis.z).dot((v.n.position - P.lamp.global_position).normalized()) > 0.985: mood += 1.0; if mood > 3.0: mood = 0.0; flush("you"); break
	var up := 0; var fed := 0
	for v in birds: up += int(v.st in [FLY, SOAR]); fed += int(v.st == FEED or v.st == FLY and v.to.distance_to(meal) < 2.0)
	if flushed > 14.0: return
	for v in birds:
		if v.st == PERCH and v.n.visible and at != "folk": var s = _spot(v); if s == null or s.distance_to(v.n.position) > 0.4: _up(v); continue   # the others have moved on
		if v.st == PERCH and up < want and randf() < 0.35: _up(v); up += 1; Snd.at("wing_%d" % (randi() % 3), v.p, -6.0, 36.0)
		elif v.st == SOAR and _meal_on() and fed < 3 and day > 0.2 and randf() < 0.10: v.st = FLY; v.to = meal + Vector3(cos(v.i * 2.1), 0, sin(v.i * 2.1)) * randf_range(0.9, 1.5); v.to.y = W.ground(v.to.x, v.to.z); v.air = 9.0; fed += 1
		elif v.st == SOAR and up > want and randf() < 0.4: var s = _spot(v); if s != null: v.st = FLY; v.to = s; v.air = 9.0; up -= 1
func _fly(v: Dictionary, dt: float) -> void:
	v.air += dt; if v.air < 0.0: return   # not its turn yet
	if v.n.visible: v.n.visible = false; v.f.visible = true; v.f.position = v.p; v.f.rotation = Vector3(0, atan2(v.v.x, v.v.z), 0)
	var to: Vector3; var sp := 8.5; var land: bool = v.st == FLY and v.air > 8.5; var beat := 0.0
	if v.st == SOAR or not land:   # round and round, each at its own height, climbing out first
		var r: float = 9.0 + 1.7 * v.i; var q: Vector3 = v.p - center; var a := atan2(q.z, q.x) + 0.55; to = Vector3(center.x + cos(a) * r, W.ground(center.x, center.z) + (17.0 + 2.3 * v.i if W.cur.get("day", 0.0) > 0.2 else 11.0 + v.i), center.z + sin(a) * r); beat = clampf((to.y - v.p.y) * 0.16, 0.0, 1.0)
		if v.st == FLY and v.air > 7.0: v.st = SOAR; v.to = Vector3.ZERO
		if v.st == SOAR and W.cur.get("day", 0.0) < 0.2 and flushed < 12.0:
			var s = _spot(v); if s != null: v.st = FLY; v.to = s; v.air = 9.0
			elif v.air > 30.0: _settle(v)   # at night they only want to sit down again, and if there's no room they go somewhere else
	else:
		var d: Vector3 = v.to - v.p; var l := d.length(); var fl := Vector2(d.x, d.z).length(); to = v.to + Vector3(0, clampf(fl * 0.28, 0.0, 9.0), 0); sp = clampf(l * 0.9, 2.2, 9.0); beat = smoothstep(7.0, 2.0, l)
		if l < 0.45 or v.air > 40.0:
			v.p = v.to; v.f.visible = false; v.n.visible = true; v.n.position = v.to; v.n.rotation_degrees.y = rad_to_deg(atan2(v.v.x, v.v.z)); v.st = FEED if v.to.distance_to(meal) < 2.0 else PERCH; v.t = 0.6; v.n.reset_physics_interpolation(); return
	var dir: Vector3 = (to - v.p).normalized(); var was: Vector3 = v.v; v.v = v.v.lerp(dir * sp, 1.0 - exp(-dt * (1.1 if not land else 2.2))); v.p += v.v * dt; var g: float = W.ground(v.p.x, v.p.z) + 0.25; v.p.y = maxf(v.p.y, g)
	if v.p.y < 9.5 and not land and W.space_at(v.p) != "yard" and W.space_at(v.p) != "field" and W.space_at(v.p) != "woods": v.p.y += dt * 9.0   # over the roof, not through it
	var turn := wrapf(atan2(v.v.x, v.v.z) - atan2(was.x, was.z), -PI, PI) / maxf(dt, 0.001); var f: Node3D = v.f; f.position = v.p; f.rotation = Vector3(clampf(-v.v.y * 0.07, -0.5, 0.5) - (0.7 * beat if land else 0.0), atan2(v.v.x, v.v.z), lerp_angle(f.rotation.z, clampf(-turn * 0.55, -0.6, 0.6) + 0.07 * sin(v.ph * 1.7), 1.0 - exp(-dt * 3.0)))
	v.ph += dt * lerpf(1.0, 21.0, beat); var s := sin(v.ph); _wings(f, lerpf(0.24 + 0.03 * sin(v.ph), 0.18 + 0.72 * s, beat), lerpf(0.05, 0.55 * sin(v.ph - 0.9), beat))   # in a glide they hold them in a shallow V and rock a little
	if beat > 0.5 and s > 0.0 and sin(v.ph - dt * 21.0) <= 0.0 and v.p.distance_to(get_viewport().get_camera_3d().global_position) < 16.0 and randf() < 0.5: Snd.at("wing_%d" % (randi() % 3), v.p, -10.0, 24.0, 1.1)
func _feed(v: Dictionary, dt: float) -> void:   # pull, look up, hop, quarrel
	v.t -= dt; v.ph += dt; var n: Node3D = v.n; var q := meal - n.position; var a := rad_to_deg(atan2(q.x, q.z)); n.rotation_degrees.y = lerpf(n.rotation_degrees.y, n.rotation_degrees.y + wrapf(a - n.rotation_degrees.y, -180, 180), 1.0 - exp(-dt * 5.0))
	var eat: bool = fmod(v.ph + v.i * 1.3, 6.0) < 4.0; n.rotation_degrees.x = lerpf(n.rotation_degrees.x, (38.0 + 9.0 * sin(v.ph * 9.0)) if eat else 0.0, 1.0 - exp(-dt * 7.0))
	if v.t < 0.0: v.t = randf_range(2.5, 7.0); v.hop = 0.35; if randf() < 0.4 and Game.player and n.position.distance_to(Game.player.global_position) < 15.0: Snd.at("vulture", n.position, -8.0, 14.0, randf_range(0.9, 1.1))
	if v.hop > 0.0: v.hop -= dt; n.position += Vector3(-q.z, 0, q.x).normalized() * dt * (1.0 if v.i % 2 else -1.0) * 1.1; n.position.y = W.ground(n.position.x, n.position.z) + 0.16 * sin(PI * maxf(v.hop, 0.0) / 0.35)
	if not _meal_on(): _up(v)
## First light, and they hang their wings out to dry.
func _sun(v: Dictionary) -> void:
	var on_: bool = W.tod in ["dawn", "clear"] and v.i % 3 != 2 and flushed <= 0.0 and v.st == PERCH and v.n.visible or v.st == PERCH and v.f.visible and W.tod in ["dawn", "clear"]; if on_ == (v.st == PERCH and v.f.visible): return
	v.f.visible = on_; if not on_: v.n.visible = _spot(v) != null; return
	v.n.visible = false; var s: Vector3 = W.sun.global_basis.z; v.f.position = v.n.position + Vector3(0, 0.34, 0); v.f.rotation = Vector3(-1.15, atan2(s.x, s.z), 0); _wings(v.f, 0.16, -0.12, -0.1)
## Something shiny, set down neatly underneath them.
func gift(where: String) -> void:
	var p: Vector3 = {"barn": W.on(-26.2, 12.8), "house": Vector3(-2.35, 0.42, 6.55), "porch": Vector3(5.2, -1.585, 5.75), "lane": W.on(-18.0, 27.6), "spring": W.on(-4.6, 13.0), "path": W.on(0.9, -18.0)}.get(where, Vector3.ZERO); if p == Vector3.ZERO or gifts.has(where): return
	gifts[where] = true; var b: StaticBody3D = W.box_body(p + Vector3(0, 0.05, 0), Vector3(0.24, 0.16, 0.24)); var red := Mats.plain(Color("5b1f14"), 0.35, 0.3); var brass := Mats.plain(Color("b08a3a"), 0.3, 0.8)
	for k in 2: for q in [[0.017, 0.048, 0.0, red], [0.0172, 0.011, 0.022, brass]]: var m := MeshInstance3D.new(); var c := CylinderMesh.new(); c.top_radius = q[0]; c.bottom_radius = q[0]; c.height = q[1]; c.radial_segments = 14; m.mesh = c; m.material_override = q[3]; b.add_child(m); m.position = Vector3(-0.024 + 0.048 * k, -0.02 + q[2], 0.0); m.visibility_range_end = 18.0
	for k in 3: var f: MeshInstance3D = W.boxm(Vector3(0.018, 0.001, 0.16 + 0.03 * k), Vector3(0.05 * k - 0.07, -0.044 + 0.001 * k, 0.05 - 0.04 * k), Mats.plain(Color(0.03, 0.027, 0.025), 0.5), b, Vector3(0, 40 * k + 20, 0)); f.visibility_range_end = 14.0
	W.act_on(b, "Take the batteries", func(): Game.give("battery"); b.queue_free(); Game.toast.emit("Two batteries, stood side by side. Three black feathers, laid out to match."))
func seen() -> bool:
	var c := get_viewport().get_camera_3d(); if c == null or Game.player == null: return true
	if W.inside(c.global_position): return false
	for v in birds: if v.n.visible and v.n.global_position.distance_to(c.global_position) < 110.0 and c.is_position_in_frustum(v.n.global_position + Vector3(0, 0.3, 0)): return true
	if goal == "folk": return false
	for p in sets[goal]: if p.distance_to(c.global_position) < 110.0 and c.is_position_in_frustum(p): return true
	return false
func threat() -> Node3D:   # the nearest thing that means you harm
	var S: Node = W.story; if S == null or Game.player == null: return null
	var best: Node3D = null; var bd := 1e9; var pp: Vector3 = Game.player.global_position
	for n in [S.hush, S.coat, S.upright, S.dread.man]: if n and is_instance_valid(n) and n.visible and n.position.distance_to(pp) < bd: best = n; bd = n.position.distance_to(pp)
	if S.herd and S.herd.visible: for q in S.herd.L: if q.st != S.herd.DEER and q.p.distance_to(pp) < bd: best = q.n; bd = q.p.distance_to(pp)
	return best
var tick := 0.0
var look_t := 0.0
## The first time you notice that they are nearer than they were.
func _noticed() -> void:
	if Game.cine or Game.player == null or at in ["tree", ""]: return
	var c: Camera3D = Game.player.cam; var n: Node3D = birds[1].n; var d := n.global_position - c.global_position
	if d.length() < 46.0 and (-c.global_basis.z).dot(d.normalized()) > 0.965 and not W.inside(c.global_position): look_t += 0.35
	else: look_t = maxf(0.0, look_t - 0.35)
	if look_t > 0.9 and Snd.talking <= 0.0: look_t = -40.0; W.once("n156" if not Game.flag("said_n156") else ("n157" if Game.flag("birds") else ""))
func _process(dt: float) -> void:
	if W == null or not visible: return
	flushed = maxf(0.0, flushed - dt); tick -= dt; if tick < 0.0:
		tick = 0.35; _noticed(); if goal != "" and flushed <= 0.0: _move_roost()
	plan_t -= dt; if plan_t < 0.0: plan_t = 1.0; _plan(); for v in birds: _sun(v)
	var c := get_viewport().get_camera_3d(); if c == null or birds.is_empty(): return
	var h := threat(); var tgt: Vector3 = h.global_position if h else (Game.player.global_position if Game.player else c.global_position); var far_: bool = W.inside(c.global_position)
	if at == "folk" and folk: for i in birds.size(): var q: Dictionary = folk.people[[0, 2, 3, 5, 6, 8, 9, 10][i]]; var n: Node3D = birds[i].n; birds[i].f.visible = false; birds[i].st = PERCH; n.visible = q.act and folk.visible; if n.visible: n.position = q.n.global_transform * Vector3(0.19 if i % 2 else -0.19, 1.46, -0.02)
	for v in birds:
		if v.st in [FLY, SOAR]: _fly(v, minf(dt, 0.05)); continue
		if v.st == FEED: _feed(v, dt); continue
		if not v.n.visible or far_ and v.n.position.distance_to(c.global_position) > 26.0: continue
		v.t -= dt; var d: float = v.n.global_position.distance_to(tgt)
		if v.t < 0.0:
			v.t = randf_range(0.25, 0.9) if h or d < 24.0 else randf_range(1.5, 6.0); var q: Vector3 = tgt - v.n.global_position; var a: float = rad_to_deg(atan2(q.x, q.z)) if h or d < 45.0 else v.y + randf_range(-50, 50); v.y = v.n.rotation_degrees.y + clampf(wrapf(a - v.n.rotation_degrees.y, -180, 180), -42, 42)
		v.n.rotation_degrees.y = lerpf(v.n.rotation_degrees.y, v.y, 1.0 - exp(-dt * 16.0))
var plan_t := 0.5
## They used to be nearer without your ever seeing them move. They still are, if you aren't looking. If you are, you see them come.
func _move_roost() -> void:
	if not seen(): _sit(goal)
	elif goal != "folk" and sets.has(goal):
		at = goal; goal = ""; var k := 0
		for v in birds:
			if v.i >= sets[at].size(): continue
			if v.st in [PERCH, FEED]: _up(v, 0.5 * k); k += 1
		if k: Snd.at("wing_0", birds[0].p, 0.0, 60.0)
		for v in birds: if v.st == SOAR: v.st = FLY
		get_tree().create_timer(4.0, false).timeout.connect(func(): for v in birds: var s = _spot(v); if s != null and v.st in [FLY, SOAR]: v.st = FLY; v.to = s; v.air = 9.0)
		gift(at)
