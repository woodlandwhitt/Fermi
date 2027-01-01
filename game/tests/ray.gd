extends Node
## Which trees stand near a line on the map?  -- x0,z0 x1,z1 metres
func _ready() -> void:
	Game.test = true; Snd.mute = true; Game.set_meta("fast", true); var m = load("res://main.tscn").instantiate(); add_child(m); while m.S == null or m.load_l.visible: await get_tree().process_frame
	var W = m.W; var A := OS.get_cmdline_user_args(); var a := A[0].split_floats(","); var b := A[1].split_floats(","); var r := float(A[2]); var p0 := Vector2(a[0], a[1]); var p1 := Vector2(b[0], b[1]); var seen := {}
	for o in W.find_children("*", "MultiMeshInstance3D", true, false):
		var mm: MultiMesh = o.multimesh; if mm == null or mm.instance_count > 3000 or mm.mesh.get_aabb().size.y < 1.2: continue
		for i in mm.instance_count: var q: Vector3 = (o.global_transform * mm.get_instance_transform(i)).origin; var v := Vector2(q.x, q.z); var c := Geometry2D.get_closest_point_to_segment(v, p0, p1); var k := "%.1f,%.1f" % [v.x, v.y]; if v.distance_to(c) < r and not seen.has(k): seen[k] = 1; print("TREE ", k, " height ", snappedf(mm.mesh.get_aabb().size.y * mm.get_instance_transform(i).basis.get_scale().y, 0.1), " ", mm.mesh.resource_name, " ", snappedf(v.distance_to(c), 0.1), " m off the line")
	get_tree().quit()
