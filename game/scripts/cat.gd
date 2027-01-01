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
var st := "rest"         # rest, go, back
var way := Vector3.ZERO
var via := Vector3.ZERO
var threw := false
var set_t := 0.0
var out_t := 0.0
var slid := false
var coat := "cat_d.jpg"
var iris := "mix(vec3(0.10,0.24,0.42),vec3(0.05,0.10,0.18),r)"
var glare := 1.0
var eye_on := Vector3.INF   # something to stare at, other than you
var tall := 0.0             # metres more of her than there should be
var spine: Array = []
var under: MeshInstance3D
const UNDER := {"sit": Vector3(0.27, 0.40, 0.07), "crouch": Vector3(0.31, 0.66, 0.13), "idle": Vector3(0.24, 0.52, 0.11), "walk": Vector3(0.24, 0.52, 0.11), "paw": Vector3(0.24, 0.27, -0.01)}   # width, length, how far forward
func setup(p: Vector3, y: float, pose: String) -> void:
	var m: Node3D = load("res://assets/creatures/cat.glb").instantiate(); add_child(m); home = p; position = p; yaw = y; rotation_degrees.y = y; process_priority = 5
	an = m.find_children("*", "AnimationPlayer", true, false)[0]; sk = m.find_children("*", "Skeleton3D", true, false)[0]; hb = sk.find_bone("head"); nb = sk.find_bone("neck")
	for n in ["b2", "b3", "neck"]: if sk.find_bone(n) >= 0: spine.append(sk.find_bone(n))
	for a in an.get_animation_list(): an.get_animation(a).loop_mode = Animation.LOOP_LINEAR
	an.play(pose); an.speed_scale = 0.7; var c := ShaderMaterial.new(); c.shader = load("res://shaders/fur.gdshader"); c.set_shader_parameter("coat", load("res://assets/creatures/tex/" + coat))
	eye = ShaderMaterial.new(); eye.shader = Shader.new(); eye.shader.code = "shader_type spatial; uniform float shine = 0.0; void fragment(){ vec2 q=(UV-0.5)*2.0; float r=length(q); float pu=smoothstep(0.62,0.52,length(q*vec2(1.5,1.0))); vec3 iris=" + iris + "; ALBEDO=mix(iris,vec3(0.005),pu); ROUGHNESS=0.06; SPECULAR=0.7; float f=pow(clamp(dot(NORMAL,VIEW),0.0,1.0),4.0); EMISSION=vec3(1.0,0.36,0.22)*shine*pu*f*3.0; }"
	for o in m.find_children("*", "MeshInstance3D", true, false):
		for i in o.mesh.get_surface_count():
			var n: String = o.mesh.surface_get_material(i).resource_name if o.mesh.surface_get_material(i) else ""; var w := Mats.plain(Color(0.8, 0.79, 0.75), 0.5); w.cull_mode = BaseMaterial3D.CULL_DISABLED
			o.set_surface_override_material(i, eye if n == "cat_eye" else (w if n == "cat_whisker" else c))
		o.visibility_range_end = 60.0
	under = MeshInstance3D.new(); under.mesh = PlaneMesh.new(); under.mesh.size = Vector2.ONE; under.material_override = Mats.touch(); under.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; under.visibility_range_end = 14.0; add_child(under); var us: Vector3 = UNDER[pose]; under.scale = Vector3(us.x, 1, us.y); under.position = Vector3(0, 0.0006, us.z)
	var b := StaticBody3D.new(); add_child(b); var cs := CollisionShape3D.new(); var s := BoxShape3D.new(); s.size = Vector3(0.22, 0.34, 0.46); cs.shape = s; cs.position = Vector3(0, 0.17, 0.02); b.add_child(cs); b.collision_layer = 2; b.set_meta("prompt", "The cat"); b.set_meta("act", pet)
## Throw her feather and she fetches it. Throw it out into the dark and she won't go.
const ROOM := Rect2(0.78, -3.5, 5.65, 6.4)
func in_room(p: Vector3) -> bool: return ROOM.has_point(Vector2(p.x, p.z)) and p.y > 0.3 and p.y < 3.0
func _go(p: Vector3, s: String) -> void: st = s; way = Vector3(clampf(p.x, 1.2, 5.6), home.y, clampf(p.z, -2.6, 2.3)); via = Vector3(2.5, home.y, 0.9) if (way.x > 3.0 and way.z < -0.1) != (position.x > 3.0 and position.z < -0.1) else way; an.play("walk", 0.25); an.speed_scale = 1.9
func _rest(pose: String) -> void: st = "rest"; an.play(pose, 0.35); an.speed_scale = 0.7
func _fetch(dt: float, danger: bool) -> void:
	var toy: RigidBody3D = Game.world.things.get("toy"); if grey or not is_instance_valid(toy) or Game.player == null: return
	if st == "rest":
		if Game.player.held == toy: threw = true; set_t = 0.0; out_t = 0.0; return
		if not threw or danger: return
		if toy.linear_velocity.length() < 0.3 or toy.global_position.y < -0.5: set_t += dt
		if set_t < 0.45: return
		var p := toy.global_position
		if in_room(p):
			threw = false
			if p.distance_to(Game.player.global_position) > 1.1: _go(p, "go")
		elif not slid and in_room(Game.player.global_position) and p.distance_to(home) > 2.2:
			out_t += dt
			if out_t > 8.0: _slide(toy)
		return
	if danger: _drop(toy); _rest("crouch"); return
	var to := via if via != way else way; var d := to - position; d.y = 0.0
	if d.length() < 0.10:
		if via != way: via = way
		elif st == "go": toy.freeze = true; toy.collision_layer = 0; Snd.at("cloth", global_position, -20.0, 8.0, 1.5); var q: Vector3 = Game.player.global_position; var b := position - q; b.y = 0.0; _go(q + b.normalized() * 0.8 if in_room(q) else home, "back")
		else: _drop(toy); _rest("sit"); if not Game.flag("said_n123") and Snd.talking <= 0.0: Game.world.once("n123")
	else: position += d.normalized() * minf(d.length(), dt * 0.72); rotation.y = lerp_angle(rotation.y, atan2(d.x, d.z), 1.0 - exp(-dt * 7.0))
	if st == "back": toy.global_position = global_transform * Vector3(0.0, 0.215, 0.33); toy.rotation = rotation
func _drop(toy: RigidBody3D) -> void:
	if st == "back": toy.global_position = global_transform * Vector3(0.0, 0.05, 0.42); toy.collision_layer = 4 | 2; toy.freeze = false; toy.linear_velocity = Vector3.ZERO
func _slide(toy: RigidBody3D) -> void:   # it comes back anyway
	slid = true; threw = false; _rest("crouch"); toy.freeze = true; toy.linear_velocity = Vector3.ZERO; toy.global_position = Vector3(-0.6, home.y + 0.03, 1.72); toy.rotation = Vector3(0, 0.4, 0); Snd.still = true; Game.world.flicker("back", 0.8); Snd.at("scrape_1", Vector3(0.6, 0.6, 2.1), 0.0, 14.0, 1.25)
	var t := create_tween(); t.tween_property(toy, "global_position", Vector3(2.3, home.y + 0.03, 1.55), 1.25).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT); await t.finished; Snd.fear = 0.8; Game.set_flag("slid"); await get_tree().create_timer(0.9, false).timeout; Game.world.once("f15"); await get_tree().create_timer(4.0, false).timeout; Snd.still = false; Snd.fear = 0.0
func pet() -> void:
	if gone or st != "rest": return
	if Snd.hush > 0.15: Snd.at("hiss", global_position + Vector3.UP * 0.2, -10.0, 8.0, 1.5); Game.toast.emit("Every hair on her is up. She isn't looking at you."); return
	Snd.at("cloth", global_position, -16.0); if pur == null: pur = Snd.loop_at("purr", self, 2.0, 5.0)
	pur.stream_paused = false; t = 7.0; Game.toast.emit("Warm. She leans into your hand and watches the wall.")
func _process(dt: float) -> void:
	if sk == null or not is_visible_in_tree() and not gone: return
	var h: Node3D = Game.get_meta("hush") if Game.has_meta("hush") and is_instance_valid(Game.get_meta("hush")) and get_parent() == Game.world else null
	var danger: bool = h != null and h.visible; var tgt: Vector3 = h.global_position + Vector3.UP * 1.4 if danger else (Game.player.global_position + Vector3.UP * 1.5 if Game.player else Vector3.ZERO)
	if eye_on != Vector3.INF: tgt = eye_on
	var d: float = global_position.distance_to(tgt)
	if gone:
		if not danger and Game.player and Game.player.global_position.distance_to(home) > 14.0: gone = false; visible = true
		return
	if danger and d < 4.5 or grey and Game.player and Game.player.global_position.distance_to(home) < 6.5:   # she is not there any more
		gone = true; visible = false; if pur: pur.stream_paused = true
		Snd.at("step_wood_1" if ResourceLoader.exists("res://assets/audio/sfx/step_wood_1.ogg") else "cloth", global_position, -14.0, 12.0, 1.7); return
	_fetch(dt, danger); var us: Vector3 = UNDER.get(an.current_animation, UNDER.sit); under.scale = under.scale.lerp(Vector3(us.x, 1, us.y), 1.0 - exp(-dt * 7.0)); under.position.z = lerpf(under.position.z, us.z, 1.0 - exp(-dt * 7.0))
	if pur: t -= dt; pur.stream_paused = t < 0.0 or danger
	var l := (global_transform.affine_inverse() * tgt) - Vector3(0, 0.3 + tall, 0.15); var y := clampf(rad_to_deg(atan2(l.x, l.z)), -95, 95); var p := clampf(rad_to_deg(atan2(l.y, Vector2(l.x, l.z).length())), -25, 40); if absf(rad_to_deg(atan2(l.x, l.z))) > 140.0 or (d > 11.0 and not danger): y = 14.0 * sin(Time.get_ticks_msec() * 0.0003); p = 0.0
	look = look.lerp(Vector2(y, p), 1.0 - exp(-dt * (6.0 if danger else 2.2)))
	for q in [[nb, 0.4], [hb, 0.6]]:
		var pr := sk.get_bone_parent(q[0]); var g := sk.get_bone_global_pose(q[0]); var r := Basis(Vector3.UP, deg_to_rad(look.x * q[1])) * Basis(Vector3.RIGHT, deg_to_rad(-look.y * q[1])); sk.set_bone_pose_rotation(q[0], (sk.get_bone_global_pose(pr).basis.orthonormalized().inverse() * r * g.basis.orthonormalized()).get_rotation_quaternion())
	if tall > 0.0:
		var n := 0.0; for b in spine: n += sk.get_bone_rest(b).origin.length() * global_basis.y.length()
		for b in spine: sk.set_bone_pose_position(b, sk.get_bone_rest(b).origin * (1.0 + tall / maxf(n, 0.01)))
	eye.set_shader_parameter("shine", glare * (1.0 if Game.player and Game.player.light_on else 0.12))
