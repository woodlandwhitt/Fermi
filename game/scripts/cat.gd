extends Node3D
## The house cat. She knows before you do: watch what she watches.
var an: AnimationPlayer
var sk: Skeleton3D
var hb := -1
var nb := -1
var yaw := 0.0
var look := Vector2.ZERO
var gone := false
var grey := false
var home := Vector3.ZERO
var t := 0.0
var pur: AudioStreamPlayer3D
var eye: ShaderMaterial
func setup(p: Vector3, y: float, pose: String) -> void:
	var m: Node3D = load("res://assets/creatures/cat.glb").instantiate(); add_child(m); home = p; position = p; yaw = y; rotation_degrees.y = y
	an = m.find_children("*", "AnimationPlayer", true, false)[0]; sk = m.find_children("*", "Skeleton3D", true, false)[0]; hb = sk.find_bone("head"); nb = sk.find_bone("neck")
	for a in an.get_animation_list(): an.get_animation(a).loop_mode = Animation.LOOP_LINEAR
	an.play(pose); an.speed_scale = 0.7; var c := StandardMaterial3D.new(); c.albedo_texture = load("res://assets/creatures/tex/cat_d.jpg"); c.roughness = 0.85; c.rim_enabled = true; c.rim = 0.25; c.rim_tint = 0.8
	eye = ShaderMaterial.new(); eye.shader = Shader.new(); eye.shader.code = "shader_type spatial; uniform float shine = 0.0; void fragment(){ vec2 q=(UV-0.5)*2.0; float r=length(q); float pu=smoothstep(0.62,0.52,length(q*vec2(1.5,1.0))); vec3 iris=mix(vec3(0.10,0.24,0.42),vec3(0.05,0.10,0.18),r); ALBEDO=mix(iris,vec3(0.005),pu); ROUGHNESS=0.06; SPECULAR=0.7; float f=pow(clamp(dot(NORMAL,VIEW),0.0,1.0),4.0); EMISSION=vec3(1.0,0.36,0.22)*shine*pu*f*3.0; }"
	for o in m.find_children("*", "MeshInstance3D", true, false):
		for i in o.mesh.get_surface_count():
			var n: String = o.mesh.surface_get_material(i).resource_name if o.mesh.surface_get_material(i) else ""; var w := Mats.plain(Color(0.8, 0.79, 0.75), 0.5); w.cull_mode = BaseMaterial3D.CULL_DISABLED
			o.set_surface_override_material(i, eye if n == "cat_eye" else (w if n == "cat_whisker" else c))
		o.visibility_range_end = 60.0
	var b := StaticBody3D.new(); add_child(b); var cs := CollisionShape3D.new(); var s := BoxShape3D.new(); s.size = Vector3(0.22, 0.34, 0.46); cs.shape = s; cs.position = Vector3(0, 0.17, 0.02); b.add_child(cs); b.collision_layer = 2; b.set_meta("prompt", "The cat"); b.set_meta("act", pet)
func pet() -> void:
	if gone: return
	if Snd.hush > 0.15: Snd.at("hiss", global_position + Vector3.UP * 0.2, -10.0, 8.0, 1.5); Game.toast.emit("Every hair on her is up. She isn't looking at you."); return
	Snd.at("cloth", global_position, -16.0); if pur == null: pur = Snd.loop_at("purr", self, 2.0, 5.0)
	pur.stream_paused = false; t = 7.0; Game.toast.emit("Warm. She leans into your hand and watches the wall.")
func _process(dt: float) -> void:
	if sk == null or not is_visible_in_tree() and not gone: return
	var h: Node3D = null; if Game.world and get_parent() == Game.world and get_tree().current_scene.get("S"): h = get_tree().current_scene.S.hush
	var danger: bool = h != null and h.visible; var tgt: Vector3 = h.global_position + Vector3.UP * 1.4 if danger else (Game.player.global_position + Vector3.UP * 1.5 if Game.player else Vector3.ZERO)
	var d: float = global_position.distance_to(tgt)
	if gone:
		if not danger and Game.player and Game.player.global_position.distance_to(home) > 14.0: gone = false; visible = true
		return
	if danger and d < 4.5 or home.x < -12.0 and Game.player and Game.player.global_position.distance_to(home) < 6.5:   # she is not there any more
		gone = true; visible = false; if pur: pur.stream_paused = true
		Snd.at("step_wood_1" if ResourceLoader.exists("res://assets/audio/sfx/step_wood_1.ogg") else "cloth", global_position, -14.0, 12.0, 1.7); return
	if pur: t -= dt; pur.stream_paused = t < 0.0 or danger
	var l := (global_transform.affine_inverse() * tgt) - Vector3(0, 0.3, 0.15); var y := clampf(rad_to_deg(atan2(l.x, l.z)), -95, 95); var p := clampf(rad_to_deg(atan2(l.y, Vector2(l.x, l.z).length())), -25, 40); if absf(rad_to_deg(atan2(l.x, l.z))) > 140.0 or (d > 11.0 and not danger): y = 14.0 * sin(Time.get_ticks_msec() * 0.0003); p = 0.0
	look = look.lerp(Vector2(y, p), 1.0 - exp(-dt * (6.0 if danger else 2.2)))
	for q in [[nb, 0.4], [hb, 0.6]]:
		var pr := sk.get_bone_parent(q[0]); var g := sk.get_bone_global_pose(q[0]); var r := Basis(Vector3.UP, deg_to_rad(look.x * q[1])) * Basis(Vector3.RIGHT, deg_to_rad(-look.y * q[1])); sk.set_bone_pose_rotation(q[0], (sk.get_bone_global_pose(pr).basis.orthonormalized().inverse() * r * g.basis.orthonormalized()).get_rotation_quaternion())
	eye.set_shader_parameter("shine", 1.0 if Game.player and Game.player.light_on else 0.12)
