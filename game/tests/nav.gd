extends Node
## Two checks nobody has the patience for. Can the thing in the house get everywhere it thinks it can, and does any object sit inside another one.
var m
func _ready() -> void:
	Game.test = true; Snd.mute = true; m = load("res://main.tscn").instantiate(); add_child(m); while m.S == null or m.load_l.visible: await get_tree().process_frame
	var W = m.W; var sp: PhysicsDirectSpaceState3D = W.get_world_3d().direct_space_state; var H = m.S.hush; var a := OS.get_cmdline_user_args(); for i in 5: await get_tree().physics_frame
	if a.is_empty() or a[0] == "nav":
		var e: PackedStringArray = H.E.split(" "); var bad := 0; var ex: Array[RID] = []; for k in W.doors: ex.append(W.doors[k].leaf.get_rid())
		for j in range(0, e.size(), 2):
			var p := Vector3(H.N[e[j]][0], H.N[e[j]][1], H.N[e[j]][2]); var q := Vector3(H.N[e[j + 1]][0], H.N[e[j + 1]][1], H.N[e[j + 1]][2]); var c := CapsuleShape3D.new(); c.radius = 0.20; c.height = 1.45; var pr := PhysicsShapeQueryParameters3D.new(); pr.shape = c; pr.collision_mask = 1; pr.exclude = ex; var n := int(p.distance_to(q) / 0.1) + 1; var hit := {}
			for i in n + 1: pr.transform = Transform3D(Basis(), p.lerp(q, float(i) / n) + Vector3(0, 0.45 + 0.725, 0)); for h in sp.intersect_shape(pr, 4): hit[String(h.collider.get_parent().name) + "/" + h.collider.name] = pr.transform.origin.snapped(Vector3.ONE * 0.01)
			if hit.size(): bad += 1; print("BLOCKED ", e[j], " to ", e[j + 1], "  ", hit)
		for k in H.N: var p := Vector3(H.N[k][0], H.N[k][1], H.N[k][2]); var r := sp.intersect_ray(PhysicsRayQueryParameters3D.create(p + Vector3(0, 0.6, 0), p - Vector3(0, 1.2, 0), 1)); var y: float = r.position.y if not r.is_empty() else -99.0; if absf(y - p.y) > 0.14: print("FLOOR ", k, " at ", p, " floor is ", snapped(y, 0.01))
		print("NAV ", "OK" if bad == 0 else "%d blocked" % bad)
	if a.is_empty() or a[0] == "clip": clip(W, sp)
	get_tree().quit()
## Every placed object against every other, and against the walls, using its real shape where there is one.
func clip(W, sp: PhysicsDirectSpaceState3D) -> void:
	var seen := {}; var n := 0
	for b in W.find_children("*", "CollisionObject3D", true, false):
		if b.collision_layer & 5 == 0 or b is CharacterBody3D or b.get_child_count() == 0 or b.has_meta("noclip"): continue
		if b is Drawer or b.get_parent() is Door or String(b.name).begins_with("Limits"): continue
		for c in b.find_children("*", "CollisionShape3D", false, false):
			if not c.shape is BoxShape3D: continue
			var s: Vector3 = c.shape.size; if s.y > 2.9 and s.x > 3.0: continue
			n += 1; var q := BoxShape3D.new(); q.size = Vector3(maxf(0.01, s.x - 0.05), maxf(0.01, s.y - 0.05), maxf(0.01, s.z - 0.05)); var pr := PhysicsShapeQueryParameters3D.new(); pr.shape = q; pr.transform = c.global_transform.orthonormalized(); pr.collision_mask = 5; pr.exclude = [b.get_rid()]
			for h in sp.intersect_shape(pr, 8):
				var o: Node = h.collider; if o is CharacterBody3D or o.get_parent() is Door or o is Drawer or o.has_meta("noclip"): continue
				var k := [String(b.get_path()), String(o.get_path())]; k.sort(); if seen.has(k): continue
				seen[k] = 1; var on_ := "%s/%s" % [o.get_parent().name, o.name]; if on_.begins_with("T_"): continue
				print("CLIP ", b.name, " ", c.global_position.snapped(Vector3.ONE * 0.01), " ", s.snapped(Vector3.ONE * 0.01), "  in  ", on_, " ", o.global_position.snapped(Vector3.ONE * 0.01) if o is Node3D else "")
	print("LOOKED AT ", n)
