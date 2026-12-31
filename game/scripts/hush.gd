extends Node3D
## The Hush. Blind. It goes by sound, and it brings the silence with it.
enum {OFF, ROAM, SEEK, LISTEN, HUNT, KILL}
var st := OFF
var an: AnimationPlayer
var g := AStar3D.new()
var names := {}
var path: PackedVector3Array = []
var heard := Vector3.ZERO
var t := 0.0
var speed := 0.0
var yaw := 0.0
var zone := "house"       # house, cellar, yard: where it is allowed to go
var indoors := true
var patience := 0.0
var bait := false
var vis: Array = []
var stepd := 0.0
var wait_door := 0.0
var breath: AudioStreamPlayer3D
signal caught
const N := {"porch": [-0.9, 0.5, 5.0], "hallF": [-0.55, 0.5, 3.25], "hallM": [-0.55, 0.5, 0.8], "hallB": [-0.6, 0.5, -2.6], "livD": [-2.0, 0.5, 3.25], "liv": [-2.75, 0.5, 2.75], "liv2": [-3.7, 0.5, 1.15], "stuD": [-2.0, 0.5, -2.6], "stu": [-3.2, 0.5, -2.2], "stu2": [-3.3, 0.5, -0.7], "kitD": [0.2, 0.5, -2.6], "kit": [1.1, 0.5, -2.45], "kit2": [4.1, 0.5, -2.35], "kit3": [4.25, 0.5, -0.4], "kit4": [2.6, 0.5, 0.85], "kitW": [1.2, 0.5, -0.9],
	"sB": [-1.48, 0.5, 2.85], "sB2": [-1.48, 0.5, 2.35], "sT2": [-1.48, 3.42, -1.36], "sT": [-1.48, 3.42, -1.9], "lanB": [-0.55, 3.42, -2.6], "lanM": [-0.4, 3.42, 0.4], "lanF": [-0.45, 3.42, 3.25], "nelD": [-2.0, 3.42, 3.25], "nel": [-3.3, 3.42, 2.5], "parD": [-2.0, 3.42, -2.6], "par": [-3.1, 3.42, -2.2], "sewD": [0.2, 3.42, -2.6], "sew": [2.0, 3.42, -2.0], "sew2": [4.0, 3.42, -0.3],
	"cT": [-1.48, 0.5, -1.9], "cT2": [-1.48, 0.5, -1.36], "cB2": [-1.48, -2.1, 2.3], "cB": [-1.48, -2.1, 3.1], "ce1": [-0.5, -2.1, 2.4], "ce2": [-0.6, -2.1, -2.6], "ce3": [-3.0, -2.1, 1.6], "ce4": [-2.9, -2.1, -2.3], "lisD": [0.2, -2.1, -2.6], "lis": [1.3, -2.1, -2.3], "lis2": [3.1, -2.1, -1.1], "lis3": [2.6, -2.1, 0.4], "hatB": [4.3, -2.1, 0.6], "hatB2": [4.3, -2.1, 1.45], "hatT": [4.3, -1.5, 3.2], "mudD": [5.5, 0.5, -0.55], "mud": [6.7, 0.5, -1.2], "spaD": [5.5, 3.42, -2.6], "spa": [7.0, 3.42, -1.6]}
const E := "porch hallF hallF hallM hallM hallB hallF livD livD liv liv liv2 hallB stuD stuD stu stu stu2 hallB kitD kitD kit kit kit2 kit2 kit3 kit3 kit4 kit4 kitW kitW kit hallF sB sB sB2 sB2 sT2 sT2 sT sT lanB lanB lanM lanM lanF lanF nelD nelD nel lanB parD parD par lanB sewD sewD sew sew sew2 hallB cT cT cT2 cT2 cB2 cB2 cB cB ce1 ce1 ce2 ce1 ce3 ce3 ce4 ce4 ce2 ce2 lisD lisD lis lis lis2 lis2 lis3 lis2 hatB hatB hatB2 hatB2 hatT kit3 mudD mudD mud sew spaD spaD spa"
func _ready() -> void:
	var m: Node3D = load("res://assets/creatures/hush.glb").instantiate(); add_child(m); an = m.find_children("*", "AnimationPlayer", true, false)[0]; var mt := Mats.creature("hush_d.jpg", "hush_n.jpg", Color(0.60, 0.60, 0.62), 0.36, 0.75, 0.0, 9.0)
	for o in m.find_children("*", "MeshInstance3D", true, false): o.material_override = mt; o.extra_cull_margin = 2.0; vis.append(o)
	var ga: Animation = an.get_animation("grab"); for i in ga.get_track_count(): if String(ga.track_get_path(i)).ends_with(":head") and ga.track_get_type(i) == Animation.TYPE_ROTATION_3D: ga.track_set_enabled(i, false)
	for a in an.get_animation_list(): if not a in ["grab"]: an.get_animation(a).loop_mode = Animation.LOOP_LINEAR
	an.playback_default_blend_time = 0.35; var i := 0
	for k in N: names[k] = i; g.add_point(i, Vector3(N[k][0], N[k][1], N[k][2])); i += 1
	var e := E.split(" "); for j in range(0, e.size(), 2): g.connect_points(names[e[j]], names[e[j + 1]])
	var bd := AnimatableBody3D.new(); bd.collision_layer = 16; bd.collision_mask = 0; bd.sync_to_physics = false; var cs := CollisionShape3D.new(); var cc := CapsuleShape3D.new(); cc.radius = 0.35; cc.height = 2.3; cs.shape = cc; cs.position.y = 1.2; bd.add_child(cs); add_child(bd)
	breath = Snd.loop_at("hush_breath", self, -4.0, 7.0, "Hush"); breath.position.y = 1.6; breath.stream_paused = true; visible = false; Game.noise.connect(_on_noise)
func start(at: Vector3, z: String, state := ROAM) -> void: position = at; zone = z; st = state; visible = true; path = []; patience = 0.0; breath.stream_paused = false; an.play("idle_in"); t = 1.5; reset_physics_interpolation()
func stop() -> void: st = OFF; visible = false; breath.stream_paused = true; Snd.hush_goal = 0.0; Snd.fear = 0.0
func allowed(p: Vector3) -> bool: return (p.y > 0.2 if zone == "house" else true)
func _on_noise(p: Vector3, reach: float, what: String) -> void:
	if st in [OFF, KILL]: return
	var d := position.distance_to(p); if absf(position.y - p.y) > 1.8: d += 3.5
	if d > reach: return
	if zone == "house" and p.y < 0.2: p = Vector3(-1.5, 0.5, -2.2)
	if what in ["step", "breath", "gasp"] and d < 2.4 or (what in ["gasp", "step"] and d < reach * 0.5) : 
		heard = p
		if st != HUNT:
			st = HUNT; path = []; Snd.at("scrape_%d" % (randi() % 4), global_position + Vector3.UP * 2, 2.0, 26.0, 0.7)
	elif st != HUNT or what == "alarm": heard = p; st = SEEK; path = []
	else: return
	bait = what in ["alarm", "drop"]; patience = 16.0 if st == SEEK else 7.0
func route(to: Vector3) -> void:
	if zone == "yard": path = PackedVector3Array([Vector3(to.x, Game.world.ground(to.x, to.z), to.z)]); return
	var a := g.get_closest_point(position); var b := g.get_closest_point(to); path = g.get_point_path(a, b)
	if path.size() > 1 and position.distance_to(path[1]) < path[0].distance_to(path[1]): path.remove_at(0)
	if absf(to.y - path[-1].y) < 0.6 and path[-1].distance_to(to) < 3.0: path.append(Vector3(to.x, path[-1].y, to.z))
func _physics_process(dt: float) -> void:
	if st == OFF: return
	var p: Node3D = Game.player; var pp := p.global_position; var d := position.distance_to(pp); var dv := d + (4.0 if absf(position.y - pp.y) > 1.8 else 0.0)
	Snd.hush_goal = smoothstep(17.0 if zone != "yard" else 24.0, 3.2, dv); Snd.fear = smoothstep(9.0, 2.0, dv)
	if st == KILL: return
	t -= dt; patience -= dt; indoors = Game.world.inside(position + Vector3(0, 0.6, 0)); var sp := 0.0
	match st:
		ROAM:
			sp = 1.05 if indoors else 1.5
			if path.is_empty() and t < 0.0:
				if randf() < 0.45: st = LISTEN; t = 4.2; _play("listen"); return
				if zone == "yard": var a := randf() * TAU; var c: Vector3 = pp if randf() < 0.55 else Game.world.at(12, 8); route(c + Vector3(cos(a), 0, sin(a)) * randf_range(7, 18))
				else:
					var opt := []; for k in N: if not k.ends_with("D") and not k.ends_with("2") and k != "porch" and k != "hatT" and allowed(Vector3(0, N[k][1], 0)): opt.append(k)
					opt.sort_custom(func(a, b): return Vector3(N[a][0], N[a][1], N[a][2]).distance_to(pp) < Vector3(N[b][0], N[b][1], N[b][2]).distance_to(pp)); var k: String = opt[randi() % 5] if randf() < 0.4 else opt.pick_random(); route(Vector3(N[k][0], N[k][1], N[k][2]))
				t = 2.0
		SEEK:
			sp = 1.9 if indoors else 2.7
			if path.is_empty():
				var there := Vector2(position.x - heard.x, position.z - heard.z).length() < 1.4 and absf(position.y - heard.y) < 1.5
				if not there and patience > 0.0: route(heard)
				if there or path.is_empty() or patience <= 0.0:
					st = LISTEN; t = 4.5; _play("listen"); return
		LISTEN:
			_play("listen"); if t < 0.0: st = ROAM; t = 0.5
		HUNT:
			sp = 4.3 if indoors else 5.6
			if path.is_empty():
				if Vector2(position.x - heard.x, position.z - heard.z).length() > 1.0 and patience > 0.0: route(heard)
				else:
					st = LISTEN; t = 5.0; return
			if patience < 0.0: st = LISTEN; t = 4.0
	if st == HUNT and d < 1.55 and absf(position.y - pp.y) < 1.3: kill(); return
	if d < 0.62 and absf(position.y - pp.y) < 1.2 and not p.hidden: kill(); return   # you let it walk into you
	if not path.is_empty() and sp > 0.0:
		var to := path[0]; var v := to - position; var h := Vector2(v.x, v.z).length()
		if wait_door > 0.0: wait_door -= dt; sp = 0.0
		else:
			for k in Game.world.doors: var o: Door = Game.world.doors[k]; if not o.is_open and o.visible and position.distance_to(o.global_position) < 2.2 and position.distance_to(o.middle()) < 1.6 and Vector2(to.x - o.middle().x, to.z - o.middle().z).length() < 0.75 and absf(o.global_position.y - position.y) < 1.0 and zone != "yard": if o.lock == "" or o.lock == "housekey": o.lock = ""; o.toggle(st != HUNT, false, true); wait_door = 0.35 if st == HUNT else 1.5
		speed = lerpf(speed, sp, dt * 3.0); if h < 0.12: position = Vector3(to.x, to.y, to.z); path.remove_at(0)
		else: var q := speed * dt / h; position += v * minf(q, 1.0); yaw = lerp_angle(yaw, atan2(v.x, v.z), 1.0 - exp(-dt * 5.0))
		if zone == "yard": position.y = Game.world.ground(position.x, position.z)
		stepd += speed * dt
		if stepd > (1.0 if indoors else 1.4):
			stepd = 0.0; Snd.at(["bone_%d" % (randi() % 6), "creak_%d" % (randi() % 6)].pick_random() if indoors else "step_leaves_%d" % (randi() % 7), position, -9.0 if st != HUNT else -1.0, 14.0, randf_range(0.5, 0.75), "Hush")
	else: speed = lerpf(speed, 0.0, dt * 5.0)
	rotation.y = yaw
	if st != LISTEN: _play(("charge" if st == HUNT else ("walk_in" if indoors or zone == "cellar" else "walk_out")) if speed > 0.25 else ("idle_in" if indoors else "idle_out"), clampf(speed / (1.25 if st != HUNT else 3.4), 0.55, 1.9) if speed > 0.25 else 1.0)
func _play(a: String, s := 1.0) -> void:
	if an.current_animation != a: an.play(a)
	an.speed_scale = s
func kill() -> void:
	st = KILL; path = []; an.speed_scale = 1.15; Snd.hush = 0.0; Snd.hush_goal = 0.0; caught.emit()
var prey: Camera3D
var reach := 0.0
func pounce(cam: Camera3D) -> void:   # fills the frame, ear first
	prey = cam; reach = 1.7; visible = true; an.play("grab", 0.0); an.seek(0.2, true); an.speed_scale = 1.25; _loom(0.0); reset_physics_interpolation()
func _loom(dt: float) -> void:   # hold the open side of its head right in front of the eye
	var f := -prey.global_basis.z; f.y = 0; f = f.normalized(); yaw = atan2(-f.x, -f.z); rotation.y = yaw; reach = lerpf(reach, 0.62, 1.0 - exp(-dt * 9.0)); var sk: Skeleton3D = find_children("*", "Skeleton3D", true, false)[0]; var hp: Vector3 = sk.global_transform * sk.get_bone_global_pose(sk.find_bone("head")).origin
	position += prey.global_position + f * reach + Vector3(0, -0.13, 0) - hp
	# the neck does whatever it has to; the ear faces you
	var bi := sk.find_bone("head"); var to := (prey.global_position - (hp + (prey.global_position + f * reach + Vector3(0, -0.13, 0) - hp) + Vector3(0, 0.08, 0))).normalized(); var x := Vector3.UP.cross(to).normalized(); var D := Basis(x, to.cross(x), to) * Basis(Vector3(0, 0, 1), sin(Time.get_ticks_msec() * 0.047) * 0.16) * Basis(Vector3(1, 0, 0), sin(Time.get_ticks_msec() * 0.031) * 0.10)
	var want := global_basis.inverse() * D * sk.get_bone_global_rest(bi).basis.orthonormalized(); sk.set_bone_pose_rotation(bi, (sk.get_bone_global_pose(sk.get_bone_parent(bi)).basis.orthonormalized().inverse() * want).get_rotation_quaternion()); reset_physics_interpolation()
func _process(dt: float) -> void:
	if prey and is_instance_valid(prey) and visible and an.current_animation == "grab": _loom(dt)
	elif prey: prey = null
