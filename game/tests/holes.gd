extends Node
## Looks in every direction from everywhere you can stand, and finds the places where a wall, a floor or a ceiling that ought to be there isn't being drawn.
var m
func ray(a: Vector3, b: Vector3, mask: int) -> Dictionary: var q := PhysicsRayQueryParameters3D.create(a, b, mask); q.hit_back_faces = true; return m.W.get_world_3d().direct_space_state.intersect_ray(q)
func _ready() -> void:
	Game.test = true; Snd.mute = true; m = load("res://main.tscn").instantiate(); add_child(m); while m.S == null or m.load_l.visible: await get_tree().process_frame
	var W = m.W; W.set_process(false); m.P.set_process(false); m.P.set_physics_process(false); Game.cine = true; var n := 0; var L := 1 << 24
	for z in W.zoned: for o in W.zoned[z]:
		if not o is MeshInstance3D or o.mesh == null or o.get_parent() is RigidBody3D: continue
		if o.mesh.get_aabb().size.length() * o.global_basis.get_scale().x < 1.2: continue   # a cup that is missing behind a door is nobody's business
		var b := StaticBody3D.new(); var c := CollisionShape3D.new(); c.shape = o.mesh.create_trimesh_shape(); if c.shape == null: continue
		b.add_child(c); b.collision_layer = L; b.collision_mask = 0; W.add_child(b); b.global_transform = o.global_transform; b.set_meta("v", o); b.set_meta("z", z); n += 1
	print("surfaces ", n); await get_tree().physics_frame; await get_tree().physics_frame
	var E: Array = []; var N: Dictionary = Hush.N; var q: PackedStringArray = Hush.E.split(" ")
	for j in range(0, q.size(), 2): var a := Vector3(N[q[j]][0], N[q[j]][1], N[q[j]][2]); var b := Vector3(N[q[j + 1]][0], N[q[j + 1]][1], N[q[j + 1]][2]); var k := maxi(1, int(a.distance_to(b) / 0.35)); for i in k + 1: E.append(a.lerp(b, float(i) / k))
	for a in 48: for r in [3.0, 6.5, 11.0]: var c := Vector3(0.35, 0, 0.9); var d := Vector3(cos(a * TAU / 48), 0, sin(a * TAU / 48)); var p: Vector3 = c + d * (5.5 + r); E.append(W.on(p.x, p.z))
	for i in range(-10, 11, 4): for j in [-5.5, -2.0, 2.0, 5.0]: E.append(W.barn(Vector3(i, 2.85, j))); E.append(W.barn(Vector3(i, 0.15, j)))
	E.append(W.shed(Vector3(0, 0.2, 0))); E.append(W.tree_x * Vector3(0, 2.4, 0)); E.append(W.tree_x * Vector3(1.8, 2.4, 0)); E.append(W.wagon_x * Vector3(0, 0.6, 0))
	var D: Array = []; for i in 260: var y := 1.0 - 2.0 * (i + 0.5) / 260.0; var r := sqrt(1.0 - y * y); D.append(Vector3(cos(i * 2.39996) * r, y, sin(i * 2.39996) * r))
	var bad := 0
	for open in [false, true]:
		for k in W.doors: var o = W.doors[k]; o.is_open = open; o.leaf.rotation_degrees.y = o.swing if open else 0.0
		await get_tree().physics_frame; await get_tree().physics_frame; var R := {}
		for e: Vector3 in E: for up in [1.6, 0.92]:
			var c := e + Vector3(0, up, 0); if c.y > 2.9 and e.y < 0.6 and false: continue
			if not ray(e + Vector3(0, 0.5, 0), c, 1).is_empty(): continue
			W._zones(c)
			for d: Vector3 in D:
				var h := ray(c, c + d * 30.0, L); if h.is_empty() or h.collider.get_meta("v").visible: continue
				var g := ray(c, h.position - d * 0.03, 1); if not g.is_empty(): continue   # something solid is in the way, and that is drawn
				var key := "%s (%s) -> %s %s" % [W.zone_of(c), "open" if open else "shut", h.collider.get_meta("z"), h.collider.get_meta("v").name]; if not R.has(key): R[key] = [0, c.snapped(Vector3.ONE * 0.1), h.position.snapped(Vector3.ONE * 0.1)]
				R[key][0] += 1
		for k in R: if R[k][0] > 2: bad += 1; print("HOLE ", k, "  ", R[k][0], " rays, from ", R[k][1], " at ", R[k][2])
	print("HOLES ", bad); get_tree().quit()
