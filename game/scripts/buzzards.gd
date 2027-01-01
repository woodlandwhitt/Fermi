class_name Buzzards
extends Node3D
## They have no voice. They can't so much as croak, so they are the only birds it has left alone.
## They always look at whatever is nearest and worst. You never see them move. They are only ever closer.
var W: Node
var birds: Array = []
var sets := {}
var at := ""             # where they are now
var goal := ""           # where they will be the next time you aren't looking
var gifts := {}
var folk: Node3D         # the people in the field, when they are sitting on them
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
		var v: Node3D = W.prop("vulture", Vector3.ZERO, randf() * 360.0, {"dead": 1, "s": randf_range(0.98, 1.1)}); v.collision_layer = 0; birds.append({"n": v, "t": randf() * 2.0, "y": v.rotation_degrees.y})
		for m in v.find_children("*", "MeshInstance3D", true, false): m.visibility_range_end = 150.0; W.tiny[m] = 150.0
	_sit("tree")
func go(where: String) -> void: if at != where: goal = where
func _sit(where: String) -> void:
	at = where; goal = ""
	if where == "folk": return
	var L: Array = sets[where]; for i in birds.size(): var n: Node3D = birds[i].n; n.visible = i < L.size(); if n.visible: n.position = L[i] - Vector3(0, 0.10 if where == "tree" else 0.03, 0); n.reset_physics_interpolation()
	gift(where)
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
	if W == null: return
	tick -= dt; if tick < 0.0:
		tick = 0.35; _noticed(); if goal != "" and not seen(): _sit(goal)
	var c := get_viewport().get_camera_3d(); if c == null or birds.is_empty() or c.global_position.distance_to(birds[0].n.global_position) > 140.0 or W.inside(c.global_position) and c.global_position.distance_to(birds[0].n.global_position) > 26.0: return
	var h := threat(); var tgt: Vector3 = h.global_position if h else (Game.player.global_position if Game.player else c.global_position)
	if at == "folk" and folk: for i in birds.size(): var q: Dictionary = folk.people[[0, 2, 3, 5, 6, 8, 9, 10][i]]; var n: Node3D = birds[i].n; n.visible = q.act and folk.visible; if n.visible: n.position = q.n.global_transform * Vector3(0.19 if i % 2 else -0.19, 1.46, -0.02)
	for v in birds:
		v.t -= dt; var d: float = v.n.global_position.distance_to(tgt)
		if v.t < 0.0:
			v.t = randf_range(0.25, 0.9) if h or d < 24.0 else randf_range(1.5, 6.0); var q: Vector3 = tgt - v.n.global_position; var a: float = rad_to_deg(atan2(q.x, q.z)) if h or d < 45.0 else v.y + randf_range(-50, 50); v.y = v.n.rotation_degrees.y + clampf(wrapf(a - v.n.rotation_degrees.y, -180, 180), -42, 42)
		v.n.rotation_degrees.y = lerpf(v.n.rotation_degrees.y, v.y, 1.0 - exp(-dt * 16.0))
