extends Node3D
## The one by the fire. It has his voice, his chair and the blanket from the back room. It has learned everything except the face.
enum {OFF, SIT, LOOK, TURN, RISE, UNWIND, COPY, RUN, WAIT, KILL}
var st := OFF
var t := 0.0
var an: AnimationPlayer
var m: Node3D
var yaw := 0.0
var goal := Vector3.ZERO     # the door you are running for
var step := 0.0
var spd := 0.0
var lx := 0.0
signal caught
signal turned
signal running
func _build() -> void:
	m = load("res://assets/creatures/p_coat.glb").instantiate(); add_child(m); an = m.find_children("*", "AnimationPlayer", true, false)[0]
	for o in m.find_children("*", "MeshInstance3D", true, false):
		o.extra_cull_margin = 1.5
		for i in o.mesh.get_surface_count():
			var n: String = o.mesh.surface_get_material(i).resource_name; var mt: Material
			if n == "blanket": var b := StandardMaterial3D.new(); b.albedo_texture = Mats.tex("serape_d.jpg"); b.albedo_color = Color(0.62, 0.58, 0.54); b.roughness = 1.0; b.metallic_specular = 0.0; b.cull_mode = BaseMaterial3D.CULL_DISABLED; b.normal_enabled = true; b.normal_texture = Mats.tex("knitted_fleece_n.jpg"); b.uv1_scale = Vector3(1, 1, 1); mt = b
			elif n.begins_with("skull"): mt = Mats.creature("skull_d.jpg", "skull_n.jpg", Color(1.0, 0.97, 0.92), 0.5, 0.25, 0.0, 8.0)
			elif n.begins_with("skin"): mt = Mats.creature(n + "_d.jpg", "none", Color(0.40, 0.39, 0.37), 0.6, 0.35, 0.35, 5.0)
			elif n == "void": mt = Mats.plain(Color(0.004, 0.003, 0.003), 0.25)
			else: mt = Mats.creature(n + "_d.jpg", n + "_n.jpg", Color(0.50, 0.47, 0.42), 0.9, 0.25, 0.35, 7.0)
			o.set_surface_override_material(i, mt)
	for a in ["sit", "looked", "stand", "walk", "run"]: an.get_animation(a).loop_mode = Animation.LOOP_LINEAR
	an.playback_default_blend_time = 0.15
func seat(p: Vector3, toward: Vector3) -> void:
	if m == null: _build()
	position = p; yaw = atan2(toward.x - p.x, toward.z - p.z); rotation.y = yaw; st = SIT; visible = true; an.play("sit", 0.0); reset_physics_interpolation()
func stop() -> void: st = OFF; visible = false
func look() -> void: st = LOOK; t = 0.0; an.play("look", 0.1)
func wait_at(p: Vector3, y: float) -> void:
	if m == null: _build()
	position = p; yaw = y; rotation.y = y; st = WAIT; visible = true; an.play("stand", 0.0); reset_physics_interpolation()
func _physics_process(dt: float) -> void:
	if st in [OFF, SIT, KILL, WAIT]: return
	t += dt; var P: Node = Game.player; var to: Vector3 = P.global_position - position; to.y = 0; var d := to.length(); var w: Node = Game.world
	match st:
		LOOK:
			for k in [0.45, 1.05, 1.75, 2.35]: if t >= k and t - dt < k: Snd.at("bone_%d" % (randi() % 6), position + Vector3.UP * 1.2, 4.0, 30.0, randf_range(0.5, 0.62))
			if t > 3.3: st = TURN; t = 0.0; an.play("looked", 0.1); turned.emit()
		TURN:
			if t > 1.5: st = RISE; t = 0.0; an.play("rise", 0.1); Snd.at("chair_wood", position, 3.0, 26.0, 0.8)
		RISE:
			if t > 1.7: st = UNWIND; t = 0.0; lx = yaw; an.play("unwind", 0.0); Snd.at("bone_2", position + Vector3.UP * 1.4, 5.0, 30.0, 0.5)
		UNWIND:   # the face stays where it is while the rest of it comes round underneath
			yaw = lx + PI * clampf(t / 0.8, 0.0, 1.0)
			if t > 0.85: yaw = lerp_angle(yaw, atan2(to.x, to.z), dt * 6.0); st = COPY if P.crouching and d > 2.6 else RUN; t = 0.0; if st == RUN: running.emit()
		COPY:   # you get down; it gets down, the way a man does, and looks at you
			yaw = lerp_angle(yaw, atan2(to.x, to.z), dt * 4.0); if an.current_animation != "squat": an.play("squat", 0.15); Snd.at("bone_4", position + Vector3.UP, 2.0, 26.0, 0.6)
			if t > 3.2 or not P.crouching and t > 0.9 or d < 2.0: st = RUN; t = 0.0; running.emit()
		RUN:
			if an.current_animation != "run": an.play("run", 0.12)
			var pv := Vector2(P.velocity.x, P.velocity.z).length(); var ahead: bool = P.global_position.distance_to(goal) < position.distance_to(goal) + 0.5
			var s := 6.1 if d > 7.0 else (4.95 if d > 3.4 else (4.45 if pv > 3.6 and ahead else 5.4)); spd = lerpf(spd, minf(s, 2.0 + t * 3.0), dt * 5.0); an.speed_scale = clampf(spd / 4.6, 0.6, 1.25)
			yaw = lerp_angle(yaw, atan2(to.x, to.z), dt * 8.0); position = w.squeeze(position, w.woods.clear_of(position + to / maxf(d, 0.01) * spd * dt, 0.35), 0.28); var pit: Vector3 = w.woods.pit; var fp := Vector2(position.x - pit.x, position.z - pit.z); if fp.length() < 1.25: fp = fp.normalized() * 1.25; position.x = pit.x + fp.x; position.z = pit.z + fp.y
			step += spd * dt; if step > 1.15: step = 0.0; Snd.at("step_leaves_%d" % (randi() % 7) if position.z < -19.0 else "step_grass_%d" % (randi() % 6), position, 4.0, 30.0, 0.7)
			if d < 1.25: st = KILL; caught.emit(); return
	position.y = w.ground(position.x, position.z); rotation.y = yaw
	if st in [RUN, COPY, UNWIND]: Snd.fear = maxf(Snd.fear, smoothstep(14.0, 2.0, d))
func grab(cam: Camera3D) -> void:
	var f := -cam.global_basis.z; f.y = 0; f = f.normalized(); position = Game.player.global_position + f * 0.92 + Vector3(0, 0.02, 0); yaw = atan2(-f.x, -f.z); rotation.y = yaw; visible = true; an.play("grab", 0.0); an.speed_scale = 1.2; reset_physics_interpolation()
