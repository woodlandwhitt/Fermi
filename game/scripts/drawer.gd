class_name Drawer
extends AnimatableBody3D
## A drawer, a cupboard door, a lid or a fridge door. It is a real box on real runners: pull it and look inside.
var open := false
var axis := "z"          # z: slides out. y: swings. x: lifts
var amount := 0.3
var inside: Node3D
var fresh := true
var tw: Tween
var home := Vector3.ZERO
var kind := "drawer"
signal used(d: Drawer)
func setup(mesh: Mesh, size: Vector3, mid: Vector3, ax: String, amt: float, flip := false) -> void:
	axis = ax; amount = amt; sync_to_physics = false; collision_layer = 2; collision_mask = 0; home = position
	var m := MeshInstance3D.new(); m.mesh = mesh; m.scale.x = -1.0 if flip else 1.0; add_child(m); m.visibility_range_end = 16.0
	for i in mesh.get_surface_count(): m.set_surface_override_material(i, Mats.surface(mesh.surface_get_material(i).resource_name))
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; set_meta("mesh", m)
	var c := CollisionShape3D.new(); var s := BoxShape3D.new(); s.size = size; c.shape = s; c.position = mid * Vector3(-1.0 if flip else 1.0, 1, 1); add_child(c)
	set_meta("prompt", func(): return "Close" if open else "Open"); set_meta("act", use)
func fill(mesh: Mesh) -> void:
	inside = MeshInstance3D.new(); inside.mesh = mesh; add_child(inside); inside.visible = false; inside.visibility_range_end = 6.0; inside.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for i in mesh.get_surface_count(): inside.set_surface_override_material(i, Mats.surface(mesh.surface_get_material(i).resource_name))
func use() -> void:
	var slow: bool = Game.player != null and Game.player.crouching; move(not open, 0.75 if slow else 0.42, slow); used.emit(self)
func move(v: bool, t := 0.42, soft := false) -> void:
	open = v; if inside and v: inside.visible = true
	if tw: tw.kill()
	tw = create_tween(); tw.set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	match axis:
		"z": tw.tween_property(self, "position", home + (basis.z * amount if v else Vector3.ZERO), t).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		"y": tw.tween_property(self, "rotation_degrees:y", amount if v else 0.0, t * 1.3).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		"x": tw.tween_property(self, "rotation_degrees:x", amount if v else 0.0, t * 2.0).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	if inside and not v: tw.tween_callback(func(): inside.visible = false)
	var at := global_position; Snd.at("drawer" if axis == "z" else "door_open2", at, (-13.0 if soft else -5.0) - (4.0 if axis != "z" else 0.0), 14.0, randf_range(0.92, 1.12) * (1.0 if axis == "z" else 1.5)); Game.make_noise(at, 1.6 if soft else 3.5, "drawer")
