extends Node
## Finds things that aren't resting on, or fixed to, anything.
var m
func _ready() -> void:
	Game.test = true; Snd.mute = true; m = load("res://main.tscn").instantiate(); add_child(m); while m.S == null or m.load_l.visible: await get_tree().process_frame
	var W = m.W; for i in 10: await get_tree().physics_frame
	var sp: PhysicsDirectSpaceState3D = W.get_world_3d().direct_space_state; var n := 0; var out := {}
	# a mesh can hold on to another mesh: everything big enough to hang something from goes on a layer of its own
	var L := 1 << 25; for o: MeshInstance3D in W.find_children("*", "MeshInstance3D", true, false):
		if o.mesh == null or not o.is_visible_in_tree() or o.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY: continue
		var s := o.mesh.create_trimesh_shape(); if s == null: continue
		var b := StaticBody3D.new(); var c := CollisionShape3D.new(); c.shape = s; b.add_child(c); b.collision_layer = L; b.collision_mask = 0; W.add_child(b); b.global_transform = o.global_transform; o.set_meta("probe", b.get_rid())
	await get_tree().physics_frame; await get_tree().physics_frame
	for o: MeshInstance3D in W.find_children("*", "MeshInstance3D", true, false):
		if not o.has_meta("probe"): continue
		var a: AABB = o.global_transform * o.mesh.get_aabb(); if a.size.length() > 30.0 or a.size.length() < 0.03: continue
		var q := PhysicsShapeQueryParameters3D.new(); var bx := BoxShape3D.new(); bx.size = a.size + Vector3.ONE * 0.05; q.shape = bx; q.transform = Transform3D(Basis(), a.get_center()); q.collision_mask = 1 | L; var ex: Array[RID] = [o.get_meta("probe")]; var p: Node = o
		while p and p != W:
			if p is CollisionObject3D: ex.append(p.get_rid())
			p = p.get_parent()
		q.exclude = ex; n += 1; if not sp.intersect_shape(q, 1).is_empty(): continue
		var g: float = a.position.y - W.ground(a.get_center().x, a.get_center().z); var k := "%s/%s" % [o.get_parent().name, o.name]; out[k] = [a.get_center().snapped(Vector3.ONE * 0.1), snappedf(g, 0.01), a.size.snapped(Vector3.ONE * 0.01)]
	print("looked at ", n); for k in out: print("LOOSE ", k.left(60), " at ", out[k][0], " above the ground ", out[k][1], " size ", out[k][2])
	# plants and anything else that comes in crowds
	for o: MultiMeshInstance3D in W.find_children("*", "MultiMeshInstance3D", true, false):
		var mm := o.multimesh; if mm == null or mm.mesh == null or not o.is_visible_in_tree(): continue
		var ab := mm.mesh.get_aabb(); var bad := 0; var worst := 0.0; var at_ := Vector3.ZERO
		for i in mm.instance_count:
			var t := o.global_transform * mm.get_instance_transform(i); var bb := t * ab; var c := bb.get_center(); var g: float = bb.position.y - W.ground(c.x, c.z)
			if g > 0.06:
				var r := PhysicsRayQueryParameters3D.create(c, Vector3(c.x, bb.position.y - 0.10, c.z), 1 | L); var near := PhysicsShapeQueryParameters3D.new(); var s2 := BoxShape3D.new(); s2.size = bb.size + Vector3.ONE * 0.06; near.shape = s2; near.transform = Transform3D(Basis(), c); near.collision_mask = 1 | L
				if sp.intersect_ray(r).is_empty() and sp.intersect_shape(near, 1).is_empty(): 
					bad += 1
					if g > worst: worst = g; at_ = c
		if bad: print("LOOSE crowd ", o.name, " ", mm.mesh.resource_name, " ", bad, " of ", mm.instance_count, " worst ", snappedf(worst, 0.01), " at ", at_.snapped(Vector3.ONE * 0.1), " size ", ab.size.snapped(Vector3.ONE * 0.01))
	print("FLOAT DONE"); get_tree().quit()
