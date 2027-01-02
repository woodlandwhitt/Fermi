extends Node3D
## Wild turkeys. When they all look the same way, look the other way.
var b: Array = []
var ring := Vector3.ZERO
var mode := "off"        # ring, wander, face
var face := Vector3.ZERO
var call_t := 3.0
func _ready() -> void:
	for i in 11:
		var n: Node3D = load("res://assets/creatures/turkey.glb").instantiate(); add_child(n); var m := StandardMaterial3D.new(); m.albedo_texture = load("res://assets/creatures/tex/turkey_d.jpg"); m.albedo_color = Color(0.40, 0.34, 0.30); m.roughness = 0.6; m.metallic = 0.12
		for o in n.find_children("*", "MeshInstance3D", true, false): for s in o.mesh.get_surface_count(): o.set_surface_override_material(s, Mats.plain(Color(0.30, 0.17, 0.13), 0.7) if o.mesh.surface_get_material(s).resource_name == "legs" else m)
		var a: AnimationPlayer = n.find_children("*", "AnimationPlayer", true, false)[0]; for k in a.get_animation_list(): a.get_animation(k).loop_mode = Animation.LOOP_LINEAR
		a.playback_default_blend_time = 0.25; n.scale = Vector3.ONE * randf_range(0.95, 1.2); b.append({"n": n, "a": a, "p": Vector3.ZERO, "to": Vector3.ZERO, "y": 0.0, "t": randf() * 4.0})
	visible = false
func set_ring(c: Vector3, r := 2.3) -> void:
	ring = c; mode = "ring"; visible = true
	for i in b.size(): var a := TAU * i / b.size(); var q: Dictionary = b[i]; q.p = Game.world.on(c.x + cos(a) * r, c.z + sin(a) * r); q.y = atan2(c.x - q.p.x, c.z - q.p.z); q.a.play("stare"); q.n.position = q.p; q.n.rotation.y = q.y; q.n.reset_physics_interpolation()
func wander(c: Vector3) -> void: ring = c; mode = "wander"; visible = true
func scatter(c: Vector3) -> void:
	for q in b: if q.p == Vector3.ZERO: q.p = Game.world.on(c.x + randf_range(-6, 6), c.z + randf_range(-6, 6))
	wander(c)
func off() -> void: mode = "off"; visible = false
func _physics_process(dt: float) -> void:
	if mode == "off": return
	call_t -= dt; if call_t < 0.0 and mode == "wander": call_t = randf_range(5, 15); if Snd.hush < 0.2: Snd.at(["turkey_putt", "turkey_putt", "turkey"].pick_random(), b.pick_random().n.position, -9.0, 26.0, randf_range(0.9, 1.1))
	for q in b:
		var g: float = q.y; q.t -= dt
		if mode == "face": g = atan2(face.x - q.p.x, face.z - q.p.z); q.a.play("stare")
		elif mode == "wander":
			var v: Vector3 = q.to - q.p; v.y = 0; var l := v.length(); var pl: Vector3 = Game.player.global_position if Game.player else Vector3(999, 0, 0); var pd := Vector2(q.p.x - pl.x, q.p.z - pl.z)
			if pd.length() < 2.4: q.to = q.p + Vector3(pd.x, 0, pd.y).normalized() * 5.0; q.t = 3.0
			if l > 0.3 and q.t > 0.0: var s := 1.7 if pd.length() < 4.0 else 0.7; q.p = Game.world.squeeze(q.p, q.p + v / l * s * dt, 0.22); q.p.y = Game.world.ground(q.p.x, q.p.z); g = atan2(v.x, v.z); q.a.play("walk")
			elif q.t < 0.0: q.t = randf_range(2.5, 7.0); q.to = Game.world.on(ring.x + randf_range(-6, 6), ring.z + randf_range(-6, 6)) if randf() < 0.45 else q.p; q.a.play(["peck", "idle", "peck"].pick_random())
		q.y = lerp_angle(q.y, g, 1.0 - exp(-dt * (9.0 if mode == "face" else 3.5))); q.n.position = q.p; q.n.rotation.y = q.y
