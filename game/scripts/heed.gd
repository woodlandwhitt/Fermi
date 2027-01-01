class_name Heed
extends SkeletonModifier3D
## Turns its head towards whatever it is thinking about, over the top of whatever the rest of it is doing. Watch the head. The body follows.
var ids: Array[int] = []
var want := 0.0
var tilt := 0.0
var yaw := 0.0
var roll := 0.0
var jerk := 0.0
func setup(names: Array) -> void: for n in names: var i := get_skeleton().find_bone(n); if i >= 0: ids.append(i)
func _process_modification_with_delta(dt: float) -> void:
	var s := get_skeleton(); if s == null or ids.is_empty(): return
	jerk = maxf(0.0, jerk - dt * 2.0); yaw = lerpf(yaw, clampf(want, -1.5, 1.5), 1.0 - exp(-dt * (3.0 + 14.0 * jerk))); roll = lerpf(roll, tilt, 1.0 - exp(-dt * 4.0))
	for k in ids.size(): var f := 1.0 / ids.size(); var g := s.get_bone_global_pose(ids[k]); g.basis = Basis(Vector3.UP, yaw * f) * Basis(Vector3.BACK, roll * f) * g.basis; s.set_bone_global_pose(ids[k], g)
