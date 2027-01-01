extends "res://scripts/cat.gd"
## The grey one. She isn't theirs. She waits on the porch and comes to the glass when she sees you, and if you let her in she sleeps by the fire.
## After that there is sometimes another one at the glass.
const F := 0.512
const MAT := Vector3(2.02, F, 3.74)        # the blue mat outside the porch door
const BED := Vector3(4.78, F, 1.15)        # as near to the fire as she can get
const PLACES := [[Vector3(2.02, F, 3.86), 190.0, "sit"], [Vector3(3.16, F, 4.98), 8.0, "idle"], [Vector3(4.50, F, 4.45), -75.0, "crouch"], [Vector3(1.46, F, 5.02), 25.0, "sit"]]
var mode := "out"        # out on the porch, ask at the glass, in by the fire
var path: Array = []
var pose := "crouch"
var turn := -75.0
var rest := 9.0
var call_t := 1.5
var left_t := 0.0
var in_t := 0.0
var two: Node3D          # there are two of them
var busy := false
var smear: MeshInstance3D
var S: Node              # the story
func _init() -> void: coat = "cat_grey_d.jpg"; iris = "mix(vec3(0.36,0.37,0.11),vec3(0.13,0.14,0.04),r)"
func _fetch(_dt: float, _danger: bool) -> void: pass
func door() -> Door: return Game.world.doors.den
func go(pts: Array, p: String, y: float) -> void: path = pts.duplicate(); pose = p; turn = y; st = "go"; an.play("walk", 0.25); an.speed_scale = 1.9
func later(t: float) -> void: await get_tree().create_timer(t, false).timeout
func _step(dt: float) -> void:
	if path.is_empty():
		rotation.y = lerp_angle(rotation.y, deg_to_rad(turn), 1.0 - exp(-dt * 5.0)); return
	var n: Vector3 = path[0]; var d := n - position; d.y = 0.0
	if not door().is_open and (position.z > 3.25) != (n.z > 3.25):   # shut in her face
		if position.z > 3.25: mode = "out"; go([MAT], "sit", 180.0)
		else: go([BED], "sit", -90.0)
		return
	if d.length() < 0.08:
		path.pop_front()
		if path.is_empty(): st = "rest"; an.play(pose, 0.35); an.speed_scale = 1.0 if pose == "paw" else 0.75
		return
	position += d.normalized() * minf(d.length(), dt * 0.72); rotation.y = lerp_angle(rotation.y, atan2(d.x, d.z), 1.0 - exp(-dt * 7.0))
func _process(dt: float) -> void:
	super(dt)
	if gone or Game.player == null or sk == null: return
	_step(dt); var p: Vector3 = Game.player.global_position; var dn := door(); var by := in_room(p) and p.distance_to(MAT) < 4.6
	match mode:
		"out":
			if Game.flag("grey_in"):   # she was let in before you last stopped playing
				mode = "in"; path = []; st = "rest"; position = BED; turn = -90.0; rotation.y = -PI / 2; pose = "crouch"; an.play("crouch"); an.speed_scale = 0.6; return
			rest -= dt
			if dn.is_open and p.distance_to(MAT) < 7.0: _come_in()
			elif by and Snd.hush < 0.1 and not Game.cine: mode = "ask"; left_t = 0.0; call_t = 1.4; go([MAT + Vector3(0, 0, -0.18)], "paw", 180.0)
			elif rest < 0.0 and st == "rest": rest = randf_range(14.0, 30.0); var q: Array = PLACES.pick_random(); go([q[0]], q[2], q[1])
		"ask":
			left_t = 0.0 if by else left_t + dt
			if dn.is_open: _come_in()
			elif left_t > 7.0: mode = "out"; rest = 1.0
			elif st == "rest": _ask(dt, p)
		"in":
			in_t += dt
			if st == "rest" and pose == "sit" and in_t > 16.0 and not busy: pose = "crouch"; an.play("crouch", 0.5); an.speed_scale = 0.6
			if in_t > 50.0 and not busy and st == "rest" and by and not dn.is_open and not "cat_two" in Game.seen and _still(): _second()
func _ask(dt: float, p: Vector3) -> void:
	call_t -= dt
	if call_t < 0.0:
		call_t = randf_range(2.4, 4.6); var g := MAT + Vector3(0, 0.3, -0.5)
		if pose == "paw": Snd.at("scratch_%d" % (randi() % 3), g, -9.0, 12.0, randf_range(0.94, 1.08))
		if randf() < 0.6: Snd.at("meow_%d" % (randi() % 3), g + Vector3(0, 0, 0.3), -9.0, 13.0, randf_range(0.97, 1.05))
		if randf() < 0.35: pose = "sit" if pose == "paw" else "paw"; an.play(pose, 0.35); an.speed_scale = 1.0
	if p.distance_to(MAT) < 3.4 and Snd.talking <= 0.0 and Game.player.cam.is_position_in_frustum(global_position): Game.world.once("n180")
func _come_in() -> void:
	mode = "in"; in_t = 0.0; Game.set_flag("grey_in"); if Snd.talking <= 0.0: Game.world.once("n181")
	go([MAT + Vector3(0.03, 0, 0), Vector3(2.05, F, 3.0), Vector3(2.15, F, 2.25), Vector3(3.35, F, 1.72), Vector3(4.3, F, 1.5), BED], "sit", -90.0)
func _still() -> bool:
	return S != null and Game.chapter in [1, 2] and not S.hush.visible and S.dread.man_mode == "" and not S.dread.quiet()
# ---------------------------------------------------------------- the other one
func _second() -> void:
	busy = true; var W: Node = Game.world; var P: Node = Game.player; var D: Node = S.dread; var dn := door(); var g := MAT + Vector3(0, 0.3, -0.5)
	two = load("res://scripts/cat.gd").new(); two.coat = coat; two.iris = iris; two.glare = 2.4; W.add_child(two); two.setup(MAT + Vector3(0, 0, -0.18), 180.0, "paw"); two.an.speed_scale = 1.0
	var l := OmniLight3D.new(); l.light_color = Color(0.62, 0.72, 0.92); l.light_energy = 0.5; l.omni_range = 2.3; l.light_specular = 0.2; two.add_child(l); l.position = Vector3(0.25, 1.35, 0.15)
	Snd.at("scratch_0", g, -5.0, 14.0); await later(0.9); Snd.at("meow_0", g, -5.0, 14.0); await later(0.5)
	eye_on = two.position + Vector3(0, 0.5, 0); pose = "crouch"; turn = rad_to_deg(atan2(two.position.x - position.x, two.position.z - position.z)); an.play("crouch", 0.25); an.speed_scale = 1.3; Snd.at("growl", position + Vector3(0, 0.2, 0), -6.0, 10.0)
	var seen := 0.0; var wait := 0.0; var say_t := 3.4
	while wait < 50.0 and seen < 1.0:
		await get_tree().physics_frame; var dt := get_physics_process_delta_time(); wait += dt; say_t -= dt; var c: Vector3 = two.position + Vector3(0, 0.45, 0)
		if dn.is_open: await _nothing(); return
		if say_t < 0.0: say_t = randf_range(3.0, 4.5); Snd.at(["scratch_1", "meow_0", "scratch_2", "meow_2"].pick_random(), g, -6.0, 14.0); if randf() < 0.5: Snd.at("growl", position + Vector3(0, 0.2, 0), -8.0, 10.0, randf_range(0.95, 1.05))
		if P.global_position.distance_to(c) < 6.5 and D.view(c) and D.sees(c, 0.80) and D.clear_to(Vector3(c.x, c.y, 3.05)): seen += dt   # as far as the glass
	if seen < 1.0: _put_back(); in_t = -40.0; return   # you never looked. It will try again
	Game.seen.append("cat_two"); D.hit("near"); D.next_t = maxf(D.next_t, 40.0); await later(0.3); W.once("n182"); await later(2.4); two.an.speed_scale = 0.0
	var t := 0.0
	while t < 7.0 and P.global_position.distance_to(MAT) > 2.2:
		await get_tree().physics_frame; t += get_physics_process_delta_time()
		if dn.is_open: await _nothing(); return
	Snd.still = true; Snd.at("meow_wrong", g, 1.0, 16.0); await later(2.4); Snd.at("voice/r3", g + Vector3(0, 0.3, 0), 5.0, 16.0); await later(1.5)
	if dn.is_open: await _nothing(); return
	# and then it stands up, and goes on standing up
	var k := 0.0; var n := 0
	while k < 1.0 and not dn.is_open:
		await get_tree().physics_frame; k += get_physics_process_delta_time() / 2.5; var e := k * k * (3.0 - 2.0 * k); two.tall = 1.02 * e; two.rotation.x = -0.34 * e; l.position.y = 1.35 + 0.5 * e; Snd.fear = k
		if k > n * 0.19: Snd.at("bone_%d" % (n % 6), two.position + Vector3(0, 0.5 + e, 0), 4.0, 16.0, randf_range(0.7, 0.95)); n += 1
	await later(0.45); Snd.ui("shock", -3.0, 0.9, "SFX"); P.shake = 0.7; P.flick = 0.5; Game.hud.black.color.a = 1.0; if smear: smear.visible = true
	_put_back(); await later(0.24); Game.hud.black.color.a = 0.0; Snd.at("hiss", position + Vector3(0, 0.2, 0), -4.0, 10.0, 1.4); await later(3.0); Snd.still = false; Snd.fear = 0.0; Game.set_flag("cat_two")
func _put_back() -> void:
	if two: two.queue_free()
	two = null; eye_on = Vector3.INF; busy = false; pose = "sit"; turn = -90.0; an.play("sit", 0.5); an.speed_scale = 0.75; in_t = 1.0
## You opened the door to it. There is nothing on the mat.
func _nothing() -> void:
	var W: Node = Game.world; var P: Node = Game.player; var dn := door(); _put_back(); busy = true; if not "cat_two" in Game.seen: Game.seen.append("cat_two")
	Snd.still = true; Snd.at("hiss", position + Vector3(0, 0.2, 0), -3.0, 10.0, 1.4); await later(1.6)
	for k in W.lamps: if W.lamps[k].on and W.lamps[k].n.global_position.distance_to(dn.middle()) < 9.0: W.flicker(k, 2.2)
	dn.slam(); P.shake = 0.5; await later(0.7); Snd.at("unlock", dn.middle(), -1.0, 16.0, 0.7); await later(2.6)
	var b: Vector3 = P.cam.global_position + P.cam.global_basis.z * 0.9; Snd.at("voice/r5", b, 3.0, 9.0); Snd.fear = 1.0; P.flick = 0.6; await later(2.2); Snd.fear = 0.0; Snd.still = false; busy = false; Game.set_flag("cat_two")
