extends Node
## Does any tree by the tree house run through anything? Measures the real meshes against each other.
func pts(mesh: Mesh, t: Transform3D) -> PackedVector3Array:
	var o := PackedVector3Array()
	for i in mesh.get_surface_count():
		var v: PackedVector3Array = mesh.surface_get_arrays(i)[Mesh.ARRAY_VERTEX]
		for p in v: o.append(t * p)
	return o
func away(q: Vector3, b: AABB) -> float:
	var e := b.end; var a := b.position
	return Vector3(maxf(maxf(a.x - q.x, q.x - e.x), 0.0), maxf(maxf(a.y - q.y, q.y - e.y), 0.0), maxf(maxf(a.z - q.z, q.z - e.z), 0.0)).length()
func _ready() -> void:
	Game.test = true; Snd.mute = true; Game.set_meta("fast", true); var m = load("res://main.tscn").instantiate(); add_child(m)
	while m.S == null or m.load_l.visible: await get_tree().process_frame
	var W = m.W; var ms: Dictionary = W.things.pm; var L: Dictionary = {}; var boxes := []
	L["leaning spruce"] = pts(ms.spruce, W.things.spruce_x); L["pine"] = pts(ms.pine, Transform3D(Basis.IDENTITY, W.on(-13.55, -2.95))); L["pear"] = pts(ms.pear, W.things.pear_x)   # headless, a MultiMesh forgets its transforms
	for t in W.lay.trees:
		if t[3] == "cedar" and t[0] > -19.0 and t[0] < -8.0 and t[2] > -18.0 and t[2] < 4.0: L["straight %.1f,%.1f" % [t[0], t[2]]] = pts(ms.cedar, Transform3D(Basis(Vector3.UP, t[5]).scaled(Vector3.ONE * t[4]), Vector3(t[0], t[1], t[2])))
	var T: Transform3D = W.things.treehouse.transform
	boxes.append(["tree house", T, AABB(Vector3(-1.95, 0.0, -1.75), Vector3(3.9, 4.9, 3.5))]); boxes.append(["swing frame", T, AABB(Vector3(-0.95, 0.0, 1.9), Vector3(2.2, 2.5, 3.95))])
	for k in ["truck", "suv", "car"]:
		if not W.things.has(k) or not (W.things[k] is Node3D): continue
		var n: Node3D = W.things[k]; var b := AABB(); var f := true
		for q in n.find_children("*", "MeshInstance3D", true, false):
			var a: AABB = n.global_transform.affine_inverse() * q.global_transform * q.get_aabb(); b = a if f else b.merge(a); f = false
		boxes.append([k, n.global_transform, b])
	var B: Node3D = null
	for n in W.get_children(): if n is Node3D and n.transform == W.barn_x: B = n
	var bq := {}   # the barn, in quarter-metre cells
	for q in B.find_children("*", "MeshInstance3D", true, false):
		var bp := pts(q.mesh, q.global_transform)
		for i in range(0, bp.size() - 2, 3):
			for u in 9: for v in 9 - u: bq[Vector3i(((bp[i] + (bp[i + 1] - bp[i]) * u / 8.0 + (bp[i + 2] - bp[i]) * v / 8.0) * 2.0).floor())] = true
	for p in L["leaning spruce"]: if bq.has(Vector3i((p * 2.0).floor())): L["leaning spruce"].size(); bq["n"] = bq.get("n", 0) + 1
	print("CLEAR leaning spruce touches the barn at ", bq.get("n", 0), " points")
	for k in L:
		var lo := Vector3.INF; var hi := -Vector3.INF
		for p in L[k]:
			lo = lo.min(p); hi = hi.max(p)
		print("CLEAR ", k, " from ", lo.snapped(Vector3.ONE * 0.1), " to ", hi.snapped(Vector3.ONE * 0.1))
		for b in boxes:
			var inv: Transform3D = b[1].affine_inverse(); var n := 0; var near := 99.0
			for p in L[k]:
				var d := away(inv * p, b[2]); near = minf(near, d); n += int(d <= 0.0)
				if d <= 0.0 and n % 9 == 1: print("        in at ", (inv * p).snapped(Vector3.ONE * 0.01))
			print("    ", b[0], ": ", n, " points inside, nearest ", snappedf(near, 0.01))
	var wires := []; var P0: Vector3 = W.on(-15.0, -15.6)
	for e in [Vector3(-6.12, 6.35, -0.5), W.on(-20.5, -50.0) + Vector3(0, 8.7, 0)]:
		for i in 41: wires.append((P0 + Vector3(0, 7.2, 0)).lerp(e, i / 40.0) - Vector3(0, sin(PI * i / 40.0) * 0.5, 0))
	for k in L:
		var near := 99.0; var at := Vector3.ZERO
		for p in L[k]:
			for w in wires:
				if p.distance_to(w) < near: near = p.distance_to(w); at = w
		print("CLEAR ", k, " is ", snappedf(near, 0.01), " from a wire, at ", at.snapped(Vector3.ONE * 0.1))
	var ks := L.keys()
	for i in ks.size():
		var g := {}
		for p in L[ks[i]]: g[Vector3i((p * 2.0).floor())] = true
		for j in range(i + 1, ks.size()):
			var n := 0
			for p in L[ks[j]]: n += int(g.has(Vector3i((p * 2.0).floor())))
			print("CLEAR ", ks[i], " and ", ks[j], " share ", n, " of ", L[ks[j]].size())
	get_tree().quit()
