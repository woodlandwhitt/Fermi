extends CharacterBody3D
## Nell. Walks, listens, holds her breath.
var head: Node3D
var cam: Camera3D
var lamp: SpotLight3D
var fill: OmniLight3D
var hand: Node3D
var ray: RayCast3D
var col: CollisionShape3D
var crouching := false
var light_on := false
var charge := 1.0
var breath := 1.0
var holding := false
var hidden := false
var hide_look := 0.0
var hide_out := Vector3.ZERO
var held: RigidBody3D
var target: Node
var prompt := ""
var bob := 0.0
var stepd := 0.0
var yaw := 0.0
var pitch := 0.0
var shake := 0.0
var lamp_rot := Quaternion()
var breath_t := 0.0
var pant := 0.0
var flick := 0.0
var last_space := ""
var eye := 1.6
var freeze := false
var land := 0.0
var use_held := false
var probe: RayCast3D
var near_k := 1.0
var climbing := false
var loading := 0.0        # seconds left of changing the batteries
var hide_n := ""          # the name of the hiding place you are in
var deck: Deck            # Chapter Six: the recorder, and the lamp in it
var pat_t := 0.0
var pos_hold := Vector3.INF   # climbing: the story moves her, and she can look about
var look_hold := false
var among := false        # Chapter Seven: standing with the others, and as still as they are
var stiff := 0.0          # how hard it is to turn her head
var zoom := 1.0           # looking hard at something a long way off
var idle := false         # her hands are busy. The button does nothing else
signal hid(n: String)
signal left(n: String)
var bounce: OmniLight3D
func _ready() -> void:
	Game.player = self; collision_layer = 8; collision_mask = 1; floor_max_angle = deg_to_rad(60); floor_snap_length = 0.45; safe_margin = 0.02
	col = CollisionShape3D.new(); var c := CapsuleShape3D.new(); c.radius = 0.24; c.height = 1.62; col.shape = c; col.position.y = 0.82; add_child(col)
	head = Node3D.new(); add_child(head); head.position.y = eye; cam = Camera3D.new(); cam.fov = Game.sets.fov; cam.near = 0.04; cam.far = 420; head.add_child(cam); cam.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	ray = RayCast3D.new(); ray.target_position = Vector3(0, 0, -2.1); ray.collision_mask = 1 | 2 | 4; ray.collide_with_areas = false; ray.enabled = false; cam.add_child(ray); ray.add_exception(self)
	lamp = SpotLight3D.new(); lamp.top_level = true; lamp.light_color = Color(1.0, 0.93, 0.80); lamp.light_energy = 34.0; lamp.spot_range = 30.0; lamp.spot_angle = 32.0; lamp.spot_angle_attenuation = 0.6; lamp.spot_attenuation = 1.05; lamp.light_size = 0.02; lamp.shadow_enabled = true; lamp.shadow_blur = 1.2; lamp.light_projector = Mats.tex("lens.png"); lamp.light_volumetric_fog_energy = 1.6; lamp.light_cull_mask = 0xFFFFD; lamp.visible = false; lamp.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF; add_child(lamp)
	probe = RayCast3D.new(); probe.target_position = Vector3(0, 0, -14); probe.collision_mask = 1 | 4 | 16; probe.enabled = false; cam.add_child(probe); probe.add_exception(self)
	bounce = OmniLight3D.new(); bounce.light_color = Color(1.0, 0.88, 0.72); bounce.omni_range = 7.5; bounce.omni_attenuation = 1.1; bounce.light_specular = 0.0; bounce.light_volumetric_fog_energy = 0.0; bounce.visible = false; bounce.top_level = true; add_child(bounce)
	fill = OmniLight3D.new(); fill.light_color = Color(0.5, 0.6, 0.85); fill.light_energy = 0.045; fill.omni_range = 5.0; fill.light_specular = 0.0; cam.add_child(fill)
	hand = Node3D.new(); cam.add_child(hand); hand.visible = false
	if ResourceLoader.exists("res://assets/creatures/arm.glb"):
		var a: Node3D = load("res://assets/creatures/arm.glb").instantiate(); hand.add_child(a)
		for m in a.find_children("*", "MeshInstance3D", true, false):
			m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; m.layers = 2
			for i in m.mesh.get_surface_count():
				var n: String = m.mesh.surface_get_material(i).resource_name if m.mesh.surface_get_material(i) else ""
				if n == "arm_skin": var s := StandardMaterial3D.new(); s.albedo_texture = load("res://assets/creatures/tex/arm_skin_d.jpg"); s.roughness = 0.55; s.albedo_color = Color(0.86, 0.8, 0.78); m.set_surface_override_material(i, s)
				elif n == "sleeve": var f := StandardMaterial3D.new(); f.albedo_texture = Mats.tex("knitted_fleece_d.jpg"); f.normal_enabled = true; f.normal_texture = Mats.tex("knitted_fleece_n.jpg"); f.albedo_color = Color("3d4238"); f.uv1_scale = Vector3(5, 5, 5); f.roughness = 1.0; m.set_surface_override_material(i, f)
		if Game.world: Game.world.steel(a)
	hand.position = Vector3(0.23, -0.24, -0.42)
func put(p: Vector3, y: float, x := 0.0) -> void: global_position = p; yaw = y; pitch = x; velocity = Vector3.ZERO; _aim(); reset_physics_interpolation(); lamp_rot = cam.global_basis.get_rotation_quaternion()
func _aim() -> void: rotation_degrees.y = yaw; head.rotation_degrees.x = pitch
func look_by(d: Vector2) -> void:
	if freeze or Game.busy or Game.cine: return
	d *= 1.0 - stiff; yaw -= d.x * Game.sets.sens; pitch = clampf(pitch - d.y * Game.sets.sens * (-1.0 if Game.sets.invert else 1.0), -86, 86)
	if hidden: yaw = hide_look + clampf(wrapf(yaw - hide_look, -180, 180), -48, 48); pitch = clampf(pitch, -30, 25)
	_aim()
func _unhandled_input(e: InputEvent) -> void:
	if e is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED: look_by(e.relative * 0.11)
	if Game.busy or Game.cine: return
	if e.is_action_pressed("use"): use()
	elif e.is_action_pressed("light"): toggle_light()
	elif e.is_action_pressed("crouch"): crouching = not crouching
	elif e.is_action_pressed("reload"): reload()
	elif e.is_action_pressed("throw"): drop(true)
## Fresh batteries. It takes a second and a half in the dark, and it isn't silent.
func reload() -> void:
	if loading > 0.0 or hidden: return
	if not Game.has("flashlight"): Game.toast.emit("You haven't got a flashlight yet."); return
	if Game.batteries < 1: Game.toast.emit("No spare batteries."); return
	if charge > 0.97: Game.toast.emit("It's full."); return
	loading = 1.5; light_on = false; Snd.ui("receiver", -6.0, 1.3, "SFX"); Game.make_noise(global_position, 3.0, "battery"); await get_tree().create_timer(0.75, false).timeout; Snd.ui("receiver", -4.0, 1.1, "SFX"); await get_tree().create_timer(0.75, false).timeout
	loading = 0.0; Game.batteries = maxi(0, Game.batteries - 1); charge = 1.0; light_on = not hidden; Snd.ui("click", -2.0); Game.inv_changed.emit(); Game.toast.emit("Fresh batteries. %s" % ("None left." if Game.batteries == 0 else "%d more." % Game.batteries))
func toggle_light() -> void:
	if Game.ruth: return
	if deck and deck.on: pat(); return
	if not Game.has("flashlight"): Game.toast.emit("You haven't got a flashlight yet." if Game.chapter < 7 else "It's at the bottom of the sink."); return
	if loading > 0.0: return
	if charge <= 0.0 and not light_on and Game.batteries > 0: reload(); return
	if charge <= 0.0 and not light_on:   # shake it
		charge = 0.07; shake = 0.25; Snd.ui("drop_wood_1", -14.0, 1.6, "SFX"); Game.make_noise(global_position, 4.0, "shake"); Snd.ui("click", -4.0); light_on = true
		if not Game.flag("said_f12"): Game.world.once("f12")
	else: light_on = not light_on; Snd.ui("click", -2.0, 1.0 if light_on else 0.85)
	Game.make_noise(global_position, 1.0, "click")
## A knuckle on the case. The needle jumps, and for a moment you can see. So can anything that listens.
func pat() -> void:
	if pat_t > 0.0: return
	pat_t = 0.32; Snd.at("pat", global_position + Vector3(0, 1.3, 0), 1.0, 18.0, randf_range(0.94, 1.06)); Game.make_noise(global_position, 9.5, "pat"); shake = maxf(shake, 0.02)
func use() -> void:
	if idle: return
	if hidden: leave_hide(); return
	if held: drop(false); return
	if target == null or not is_instance_valid(target): return
	if target.get_meta("grab", false): grab(target); return
	var a = target.get_meta("act", null)
	if a is Callable: a.call()
func grab(b: RigidBody3D) -> void: held = b; b.freeze = false; b.gravity_scale = 0.0; b.add_collision_exception_with(self); Snd.ui("pickup", -8.0, 1.0, "SFX")
func drop(throw_it: bool) -> void:
	if not is_instance_valid(held): held = null; return
	held.gravity_scale = 1.0; held.linear_velocity = velocity * 0.6 + (-cam.global_basis.z * 9.5 + Vector3.UP * 1.5 if throw_it else Vector3.ZERO); held.remove_collision_exception_with(self); held = null
	if throw_it: Snd.ui("cloth", -12.0, 1.2, "SFX")
func hide_in(at: Vector3, look: float, out: Vector3, kind := "slats", n := "") -> void:
	if held: drop(false)
	hide_n = n; hidden = true; hide_look = look; hide_out = out; light_on = false; crouching = false; Snd.ui("door_open2", -12.0, 0.8, "SFX"); Game.make_noise(at, 3.0, "hide"); put(at - Vector3(0, eye, 0), look); col.disabled = true; Snd.set_space("closet"); Game.set_flag("hid")
	if Game.hud: Game.hud.hide_view(true, kind)
	hid.emit(n)
func leave_hide() -> void:
	hidden = false; col.disabled = false; Snd.ui("door_open2", -12.0, 0.9, "SFX"); Game.make_noise(global_position, 3.0, "hide"); put(hide_out + Vector3(0, 0.03, 0), hide_look); Game.hud.hide_view(false); left.emit(hide_n); hide_n = ""
## Hand over hand. Up the climbing wall, and down it again.
func climb(a: Vector3, b: Vector3, c: Vector3, y: float) -> void:
	if climbing or Game.cine or freeze: return
	climbing = true; freeze = true; crouching = false; col.disabled = true; velocity = Vector3.ZERO; if held: drop(false)
	var y0 := yaw; var p0 := pitch; var t := create_tween(); t.set_process_mode(Tween.TWEEN_PROCESS_PHYSICS); var up := c.y > a.y; Game.make_noise(a, 5.0, "climb")
	t.tween_property(self, "global_position", a, 0.4).set_trans(Tween.TRANS_SINE); t.parallel().tween_method(func(k): yaw = y0 + wrapf(y - y0, -180.0, 180.0) * k; pitch = lerpf(p0, 8.0 if up else -24.0, k); _aim(), 0.0, 1.0, 0.45)
	for i in 4: t.tween_callback(func(): Snd.at("step_wood_%d" % (randi() % 7), global_position + Vector3(0, 1.0, 0), -8.0, 14.0, randf_range(1.1, 1.3)); shake = 0.05); t.tween_property(self, "global_position", a.lerp(b, (i + 1) / 4.0), 0.42).set_trans(Tween.TRANS_BACK if up else Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	t.tween_callback(func(): Snd.at("creak_%d" % (randi() % 6), global_position, -6.0, 16.0, 0.9)); t.tween_property(self, "global_position", c, 0.75).set_trans(Tween.TRANS_SINE); await t.finished
	col.disabled = false; freeze = false; climbing = false; velocity = Vector3.ZERO; reset_physics_interpolation()
func peek_under(p: Vector3) -> void:
	if Game.cine: return
	Game.cine = true; var a := cam.global_transform; var t := create_tween(); var b := Transform3D(Basis(), p + (global_position - p).normalized() * 1.25 + Vector3(0, 0.22, 0)).looking_at(p + Vector3(0, 0.16, 0)); cam.top_level = true; cam.global_transform = a; Snd.ui("cloth", -8.0, 1.0, "SFX"); t.tween_property(cam, "global_transform", b, 0.9).set_trans(Tween.TRANS_SINE); t.tween_interval(1.5); t.tween_property(cam, "global_transform", a, 0.8).set_trans(Tween.TRANS_SINE); await t.finished; cam.top_level = false; cam.transform = Transform3D(); Game.cine = false; Game.toast.emit(["Dust, and the shape of someone who lay here a long time.", "Nothing. You were sure there'd be something.", "A hearing aid, switched on."].pick_random())
func _physics_process(dt: float) -> void:
	if pos_hold != Vector3.INF: velocity = Vector3.ZERO; global_position = pos_hold; return
	if freeze or hidden: velocity = Vector3.ZERO; return
	var v := Vector2.ZERO
	if not (Game.busy or Game.cine): v = Input.get_vector("left", "right", "fwd", "back"); if Game.hud and Game.hud.stick.length() > 0.05: v = Game.hud.stick
	var running: bool = v.length() > 0.3 and not crouching and (Input.is_action_pressed("run") or (Game.hud and Game.hud.run_on)) and not holding; var sp := 1.15 if crouching else (4.7 if running else 2.35)
	if holding: sp *= 0.6
	var d := (transform.basis * Vector3(v.x, 0, v.y)); d = d.limit_length(1.0); velocity.x = lerpf(velocity.x, d.x * sp, 1.0 - exp(-dt * 11.0)); velocity.z = lerpf(velocity.z, d.z * sp, 1.0 - exp(-dt * 11.0)); velocity.y = 0.0 if is_on_floor() else velocity.y - 14.0 * dt; move_and_slide()
	if Cave.holds(global_position) and global_position.y < Cave.O.y - 9.5: Game.world.story.respawn()
	if global_position.y < -14.0: global_position = Game.world.on(3, 12, 0.5)
	var hv := Vector2(velocity.x, velocity.z).length(); if is_on_floor() and hv > 0.4:
		stepd += hv * dt; bob += hv * dt * 2.6
		if stepd > (0.62 if crouching else (1.25 if running else 0.78)): stepd = 0.0; _step(running)
	pant = move_toward(pant, 1.0 if running else 0.0, dt * (0.14 if running else 0.09))
	var c: CapsuleShape3D = col.shape; var hh := 0.95 if crouching else 1.62; c.height = lerpf(c.height, hh, dt * 9.0); col.position.y = c.height / 2 + 0.01
func _step(run: bool) -> void:
	var s: String = Game.world.surface_at(global_position); var l := 0.22 if crouching else (1.0 if run else 0.55); var m: float = {"leaves": 1.45, "corn": 1.5, "gravel": 1.25, "foam": 0.2, "water": 1.9, "grass": 0.75, "wood": 1.0, "stone": 0.9, "hay": 1.1}[s]; Snd.step(s, global_position + Vector3(0, 0.05, 0), l); Game.make_noise(global_position, (1.7 if crouching else (13.0 if run else 5.2)) * m, "step")
	if s == "wood" and randf() < 0.09 and not crouching: Snd.at("creak_%d" % (randi() % 6), global_position, -5.0); Game.make_noise(global_position, 7.0, "creak")
func _process(dt: float) -> void:
	var sp: String = Game.world.space_at(global_position + Vector3(0, 0.6, 0)) if not hidden else "closet"
	if sp != last_space: last_space = sp; Snd.set_space(sp)
	# breathing
	var want: bool = (Input.is_action_pressed("breath") or (Game.hud and Game.hud.breath_on)) and not Game.busy
	if want and not holding and breath > 0.25: holding = true; Snd.ui("breath_out", -20.0, 1.3, "Hush")
	if holding:
		breath -= dt / 8.5
		if not want or breath <= 0.0:
			holding = false; var bad := breath < 0.12; Snd.ui("gasp_a" if bad else "breath_out", -4.0 if bad else -16.0, 1.0, "SFX"); Game.make_noise(global_position, 8.5 if bad else 1.6, "gasp")
	else: breath = minf(1.0, breath + dt / 7.0)
	breath_t -= dt; pat_t -= dt
	if breath_t < 0.0 and not holding and not freeze and not among: breath_t = 1.15; Game.make_noise(global_position, (0.55 if hidden else 1.15) + 2.6 * pant, "breath")
	Snd.bed("breath", -80.0 if holding or Game.cine else lerpf(-44.0, -13.0, clampf(maxf(pant, Snd.fear * 0.75), 0, 1)))
	# head
	var ey := 0.92 if crouching else 1.6; if hidden: ey = 1.6
	eye = lerpf(eye, ey, 1.0 - exp(-dt * 8.0)); shake = move_toward(shake, 0.0, dt * 0.7); var b: float = 1.0 if Game.sets.bob else 0.0; var hv := Vector2(velocity.x, velocity.z).length()
	head.position = Vector3(0, eye, 0)
	if not cam.top_level: cam.position = Vector3(sin(bob) * 0.016 * b * minf(hv, 2.4) / 2.0, absf(cos(bob)) * 0.028 * b * minf(hv, 3.0) / 2.0 + sin(Time.get_ticks_msec() * 0.0011) * 0.004, 0) + (Vector3(randf() - 0.5, randf() - 0.5, 0) * shake * 0.09 if Game.sets.shake else Vector3.ZERO); cam.rotation = Vector3(sin(Time.get_ticks_msec() * 0.0009) * 0.003, 0, sin(bob) * 0.004 * b * minf(hv, 3.0))
	cam.fov = lerpf(cam.fov, Game.sets.fov * zoom - (7.0 if holding else 0.0) + (4.0 if hv > 3.5 else 0.0), dt * 4.0)
	# flashlight: heavier than the eye, so it lags
	var q := cam.global_basis.get_rotation_quaternion(); lamp_rot = lamp_rot.slerp(q, 1.0 - exp(-dt * 13.0)); var g := Transform3D(Basis(lamp_rot), cam.global_position); lamp.global_transform = Transform3D(Basis(lamp_rot * Quaternion(Vector3.RIGHT, -0.015) * Quaternion(Vector3.UP, 0.02)), g * Vector3(0.20, -0.17, -0.1))
	if light_on and not Game.cine: charge = maxf(0.0, charge - dt / (330.0 if not Game.hard else 210.0))
	flick -= dt; var e := 34.0 * clampf(charge * 5.0 + 0.25, 0.0, 1.0); var danger := maxf(Snd.hush, 1.0 if charge < 0.1 else 0.0)
	if flick < -0.35 and randf() < dt * (0.12 + danger * 3.2): flick = randf_range(0.03, 0.16)
	if flick > 0.0: e *= randf_range(0.05, 0.6)
	if charge <= 0.0 and light_on: light_on = false; Snd.ui("click", -6.0, 0.7)
	probe.force_raycast_update(); var dd := probe.global_position.distance_to(probe.get_collision_point()) if probe.is_colliding() else 12.0; near_k = lerpf(near_k, clampf(0.085 + dd * 0.088, 0.12, 1.0), 1.0 - exp(-dt * 6.0)); e *= near_k
	lamp.visible = light_on and not hidden; lamp.light_energy = e; bounce.visible = lamp.visible; bounce.light_energy = e * 0.030 * clampf(1.6 - dd * 0.1, 0.35, 1.3); bounce.global_position = lamp.global_position - lamp.global_basis.z * clampf(dd - 0.6, 0.4, 3.6); hand.visible = Game.has("flashlight") and not hidden and not Game.busy and held == null and not Game.cine and hand.get_child_count() > 0
	if hand.visible: hand.position = hand.position.lerp(Vector3(0.23 + sin(bob) * 0.008, -0.25 - absf(cos(bob)) * 0.01 - (0.0 if light_on else 0.13), -0.42), dt * 8.0); hand.quaternion = hand.quaternion.slerp((q.inverse() * lamp_rot), dt * 14.0)
	fill.light_energy = lerpf(0.045, 0.0, Game.world.cur.get("day", 0.0)) * (0.35 if deck else 1.0)
	if is_instance_valid(held):
		var to := cam.global_position - cam.global_basis.z * 1.05 + Vector3(0, -0.12, 0); held.linear_velocity = (to - held.global_position) * 14.0; held.angular_velocity *= 0.85
		if to.distance_to(held.global_position) > 2.2: drop(false)
	# what is under your eyes
	target = null; prompt = ""
	if not (Game.busy or Game.cine or hidden) and held == null:
		ray.force_raycast_update(); if ray.is_colliding():
			var o := ray.get_collider(); if o and o.has_meta("act") and (o.get_meta("act") is Callable or o.get_meta("grab", false)) or o and o.get_meta("grab", false): if not Game.ruth or o.has_meta("ruth") or o.get_parent() is Door: target = o; var p = o.get_meta("prompt", "Use"); prompt = p.call() if p is Callable else p
	elif hidden: prompt = "Step out"
	elif held: prompt = "Put down"
