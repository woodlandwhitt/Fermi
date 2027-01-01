class_name Neck extends RefCounted
## Turns somebody's head by hand, further round than a neck goes.
const BONES := ["neck01", "neck02", "neck03", "head"]
var s: Skeleton3D
var a: AnimationPlayer
var ids: Array[int] = []
var rest: Array[Basis] = []    # how the neck and head sit before anyone touches them
var base: Basis
var jaw_id := -1
var jaw0: Quaternion
func _init(m: Node3D, pose := "stand") -> void:
	s = m.find_children("*", "Skeleton3D", true, false)[0]; a = m.find_children("*", "AnimationPlayer", true, false)[0]; hold(pose)
func hold(pose: String) -> void:
	a.play(pose, 0.0); a.advance(0.02); a.stop(true); ids.clear(); rest.clear()
	for n in BONES: var i := s.find_bone(n); ids.append(i); rest.append(s.get_bone_global_pose(i).basis.orthonormalized())
	base = s.get_bone_global_pose(s.get_bone_parent(ids[0])).basis.orthonormalized(); jaw_id = s.find_bone("jaw"); jaw0 = s.get_bone_pose_rotation(jaw_id)
func turn(yaw: float, nod := 0.0, roll := 0.0, jaw := 0.0) -> void:
	var prev := base
	for i in ids.size():
		var f := (i + 1.0) / ids.size(); var t := Basis(Vector3.UP, yaw * f) * Basis(Vector3.RIGHT, nod * f) * Basis(Vector3.BACK, roll * f) * rest[i]
		s.set_bone_pose_rotation(ids[i], (prev.inverse() * t).get_rotation_quaternion()); prev = t
	if jaw_id >= 0: s.set_bone_pose_rotation(jaw_id, jaw0 * Quaternion(Vector3.RIGHT, jaw))
func roll(a_: float, jaw := 0.0) -> void:   # for somebody lying down: the head rolls over to look at you
	var ax := (rest[0].y + rest[3].y).normalized(); var prev := base
	for i in ids.size(): var t := Basis(ax, a_ * (i + 1.0) / ids.size()) * rest[i]; s.set_bone_pose_rotation(ids[i], (prev.inverse() * t).get_rotation_quaternion()); prev = t
	if jaw_id >= 0: s.set_bone_pose_rotation(jaw_id, jaw0 * Quaternion(Vector3.RIGHT, jaw))
func nod(a_: float, jaw := 0.0) -> void: turn(0.0, a_, 0.0, jaw)
func point(bone: String, dir: Vector3) -> void:   # aims one bone, in the person's own space
	var b := s.find_bone(bone); var p := s.get_bone_global_pose(s.get_bone_parent(b)).basis.orthonormalized(); var g := s.get_bone_global_pose(b).basis.orthonormalized()
	s.set_bone_pose_rotation(b, (p.inverse() * Basis(Quaternion(g.y, dir.normalized())) * g).get_rotation_quaternion())
func arms_down() -> void:
	for e in [["L", 1.0], ["R", -1.0]]: point("upperarm01." + e[0], Vector3(0.20 * e[1], -1, -0.03)); point("lowerarm01." + e[0], Vector3(0.11 * e[1], -1, 0.06)); point("wrist." + e[0], Vector3(0.04 * e[1], -1, 0.08))
