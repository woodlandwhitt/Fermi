extends Node3D
## How far are the cats off the floor? Skins them by hand, in every pose, and looks for the floor underneath.
const Cat := preload("res://scripts/cat.gd")
var reach := -9.0
var topf := 0.0
func lowest(c: Node3D) -> Dictionary:
	var sk: Skeleton3D = c.sk; var best := {"all": 9.0, "tail": 9.0, "front": 9.0, "hind": 9.0}
	for o in c.find_children("*", "MeshInstance3D", true, false):
		if not String(o.name).begins_with("Cat") or String(o.name) != "Cat": continue
		var skin: Skin = o.skin; var a: Array = o.mesh.surface_get_arrays(0); var v: PackedVector3Array = a[Mesh.ARRAY_VERTEX]; var bi: PackedInt32Array = a[Mesh.ARRAY_BONES]; var bw: PackedFloat32Array = a[Mesh.ARRAY_WEIGHTS]; var per := bi.size() / v.size(); var tf: Array = []; var nm: Array = []
		for k in skin.get_bind_count():
			var b := skin.get_bind_bone(k); if b < 0: b = sk.find_bone(skin.get_bind_name(k))
			tf.append(sk.global_transform * sk.get_bone_global_pose(b) * skin.get_bind_pose(k)); nm.append(sk.get_bone_name(b))
		for i in v.size():
			var p := Vector3.ZERO; var top := 0; var tw := 0.0
			for j in per:
				var w := bw[i * per + j]
				if w > 0.0: p += (tf[bi[i * per + j]] * v[i]) * w
				if w > tw: tw = w; top = bi[i * per + j]
			var n: String = nm[top]; best["all"] = minf(best["all"], p.y)
			if n in ["b17", "b18", "b19", "b20", "b21", "tail_tip"]: best["tail"] = minf(best["tail"], p.y)
			if n in ["b9", "b10", "b14", "b15"]: best["front"] = minf(best["front"], p.y); reach = maxf(reach, (c.global_transform.affine_inverse() * p).z); topf = maxf(topf, p.y)
			if n in ["b26", "b27", "b31", "b32"]: best["hind"] = minf(best["hind"], p.y)
	return best
func _ready() -> void:
	var bad := 0
	for pose in ["sit", "crouch", "idle", "walk", "paw"]:
		var c: Node3D = Cat.new(); add_child(c); c.setup(Vector3(0, 0, 0), 30.0, pose); c.set_process(false); var line := "%-7s" % pose; reach = -9.0; topf = 0.0; var lo := 9.0; var hi := -9.0; var feet := -9.0
		for k in 9:
			c.an.seek(c.an.current_animation_length * k / 8.0, true); await get_tree().process_frame
			var r := lowest(c); lo = minf(lo, r["all"]); hi = maxf(hi, r["all"])
			if k == 0: for q in r: line += "  %s %.3f" % [q, r[q]]
			feet = maxf(feet, minf(r["front"] if pose != "paw" else 9.0, r["hind"]))
		line += "   lowest over the whole loop %.3f .. %.3f" % [lo, hi] + "   front paws reach %.3f forward, %.3f up" % [reach, topf]; print(line)
		if lo < -0.012 or hi > 0.012 or feet > 0.016: bad += 1; print("FAIL ", pose, " feet ", feet)
		c.queue_free()
	print("PAWS OK" if bad == 0 else "PAWS BAD"); get_tree().quit()
