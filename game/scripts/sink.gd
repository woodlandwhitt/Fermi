class_name Sink
extends Node3D
## Chapter Six. Under the cottonwood. There are no words in it: nobody speaks, nothing is written down, and the screen says nothing either.
## The only light is the lamp in Nell's recorder, and it is as bright as what the recorder hears. To see, you have to be heard.
var S: Node
var W: Node
var P: Node
var C: Cave
var D: Deck
var bpm := 0.0
var calm := 0.0          # how hard her heart is going, 0 to 1
var beat_t := 0.0
var extra := 0.0         # fright the story adds
var hearts := true
var stage := 0
var clock := 0.0
var told := {}
var dark_t := 0.0
var walt: Node3D
var neck: Neck
var cans: Node3D
var gem: Node3D
var job_b: StaticBody3D  # what there is to press next. The test presses this
var n := 0
var cam: Camera3D
var big: Array = []      # what the whole place looks like when something is loud enough
var flash := 0.0
var flash_l: OmniLight3D
var day_l: SpotLight3D
var hum: AudioStreamPlayer3D
var tape_s: AudioStreamPlayer3D
var other_t := 2.0
var env_was: Array = []
var k := 0.0             # how far up the roots she is
var kh := -99.0          # and how far up it is
func wait(s: float) -> void: await S.wait(s)
func fr() -> void: await get_tree().physics_frame
func pz() -> float: return P.global_position.z - Cave.O.z
func out(f: float, t: float) -> void: await Game.hud.fade(f, t)
func job(p: Vector3, s: Vector3) -> void:
	n += 1; var f := "deep_%d" % n; Game.flags.erase(f); job_b = W.box_body(p, s); job_b.collision_layer = 6; W.act_on(job_b, " ", func(): Game.set_flag(f)); await Game.until(f); if is_instance_valid(job_b): job_b.queue_free()
	job_b = null
func run() -> void:
	S = get_parent(); W = S.W; P = S.P; P.freeze = true; W.set_tod("deep"); W.homestead.buzz.visible = false; C = Cave.new(); W.add_child(C); C.build(W); C.stones(); W.cave = C; W.indoor = 1.0; W._amb()
	env_was = [W.env.reflected_light_source, W.env.fog_height_density, W.env.volumetric_fog_enabled]; W.env.reflected_light_source = Environment.REFLECTION_SOURCE_DISABLED; W.env.fog_height_density = 0.0; W.env.fog_light_color = Color.BLACK; W.env.fog_density = 0.012; W.env.volumetric_fog_enabled = false
	Game.hushed = true; Snd.still = true; Snd.own_heart = true; Snd.fear = 0.0; Snd.hush_goal = 0.0; P.cam.far = 70.0; D = Deck.new(); P.cam.add_child(D); P.deck = D; D.worn = false; Game.noise.connect(_noise); _him()
	await _cleft(); await _well(); await _throat(); await _ears(); await _room(); await _squeeze(); await _sink(); await _listen(); await _loud(); await _climb(); await _out()
func _exit_tree() -> void:
	if P and is_instance_valid(P): P.deck = null
	Game.hushed = false; Snd.own_heart = false; Snd.own_still = false; Snd.shelter = 0.0; Snd.still = false
# ---------------------------------------------------------------- her heart, and what hears it
func _process(dt: float) -> void:
	clock += dt; if C == null or not is_instance_valid(C) or D == null or not is_instance_valid(D): return
	var p: Vector3 = P.global_position; var sh := C.shelter(p); Snd.shelter = sh; var m = Game.hud.meter; if sh > 0.0: m.level = maxf(m.level, sh * (0.30 + 0.10 * sin(clock * 11.0) * sin(clock * 7.3)))
	var want := clampf(maxf(maxf(P.pant * 0.9, Snd.fear * 0.85), extra), 0.0, 1.0) * (0.35 if P.holding else 1.0); calm = move_toward(calm, want, dt * (0.55 if want > calm else 0.20)); extra = move_toward(extra, 0.0, dt * 0.10)
	if hearts and D.on and not Game.busy:
		beat_t += dt * lerpf(56.0, 138.0, calm) / 60.0
		if beat_t >= 1.0: beat_t -= 1.0; _beat(p)
	if stage == 3: _other(dt)
	flash = maxf(0.0, flash - dt * (0.9 + flash * 1.6)); if flash_l: flash_l.light_energy = 6.0 * flash; flash_l.visible = flash > 0.01
	_turning(dt)
func _beat(p: Vector3) -> void:
	Snd.ui("beat", lerpf(-15.0, -2.0, calm), lerpf(0.96, 1.05, calm), "Hush"); Game.hud.meter.level = maxf(Game.hud.meter.level, (0.13 + 0.30 * calm) * (1.0 - Snd.hush)); Game.make_noise(p, 0.8 + 1.9 * calm, "heart")
	if stage >= 3: var v := Vector2(p.x - Cave.O.x - 13.0, p.z - Cave.O.z + 78.0); v = v.normalized() * 4.1; C.ring(C.at(13.0 + v.x, 0, -78.0 + v.y), 0.30 + 0.6 * calm)
func _other(dt: float) -> void:   # something in the water has one too. It is slower than hers
	other_t -= dt; if other_t > 0.0: return
	other_t = 3.1; C.ring(C.at(13.0, 0, -78.0), 0.85); Snd.at("beat", C.at(13.0, Cave.SINK, -78.0), 4.0, 26.0, 0.55, "Hush")
func _noise(p: Vector3, reach: float, what: String) -> void:
	if C == null or not is_instance_valid(C) or not Cave.holds(p): return
	if what == "heart": C.heard(p, 0.10 + 0.22 * calm); return
	C.heard(p, clampf(reach / 8.0, 0.0, 1.0)); if C.wet(p) and what == "step": C.ring(p, 0.7)
	if reach < 2.3 or what == "breath": return
	var i := C.rooted(p); if i < 0 or clock - float(told.get(i, -9.0)) < 1.7: return
	var q: Array = C.J.patches[i]; told[i] = clock; Snd.at("ears_%d" % (randi() % 3), C.at(q[0], q[1] + 1.5, q[2]), 0.0, 16.0, randf_range(0.85, 1.1)); S.hush.tell(p)
## The stone ones are facing the other way until you have been in the dark for a moment.
func _turning(dt: float) -> void:
	if stage < 2 or stage > 3: return
	var c: Camera3D = P.cam; dark_t = dark_t + dt if D.glow < 0.17 else 0.0
	for q in (C.people if stage == 2 else C.ranks):
		var v: Vector3 = P.global_position - q.global_position; var d := Vector2(v.x, v.z).length(); if d > 15.0 or d < 1.3: continue
		if D.glow > 0.05 + d * 0.016 and dark_t < 0.25 and c.is_position_in_frustum(q.global_position + Vector3(0, 1.4, 0)): continue
		var y := atan2(v.x, v.z); var o := wrapf(y - q.rotation.y, -PI, PI); if absf(o) < 0.06: continue
		if absf(o) > 0.6 and randf() < dt * 0.5: Snd.at("scrape_%d" % (randi() % 4), q.global_position + Vector3.UP, -16.0, 12.0, 0.55)
		q.rotation.y += clampf(o, -dt * 1.1, dt * 1.1)
# ---------------------------------------------------------------- down
var low: Node3D
func _cleft() -> void:
	if not Game.has("flashlight"): Game.inv.append("flashlight")
	var cp := func(): P.put(C.at(0.05, 0.10, 0.45), 0.0, -8.0); Snd.set_space("cave", true); P.light_on = true
	S.checkpoint(cp); cp.call(); low = Node3D.new(); C.add_child(low); low.position = Vector3(0, -7.0, -12.0); var u := Snd.loop_at("hum_far", low, 8.0, 18.0, "Hush"); P.freeze = false; Game.cine = false; Game.hud.show_game(true); await out(0.0, 2.6); Game.hud.title("The Sink", "Chapter Six", 2.2)
	while pz() > -9.4: await fr()
	u.stop(); Snd.own_still = true   # it stops when she is standing over it
func _well() -> void:
	var z := -9.9; while pz() > -12.3:
		await fr(); if pz() < z: z -= 0.75; Snd.at("creak_%d" % (randi() % 6), P.global_position, -2.0, 16.0, 0.8); P.shake = 0.03
	if P.held: P.drop(false)
	P.freeze = true; Game.cine = true; Snd.ui("plank", 3.0, 1.0, "SFX"); P.shake = 0.12; await wait(0.50); P.shake = 0.5; var at_: Vector3 = P.global_position; var t := create_tween().set_parallel(true); t.tween_property(P, "global_position:y", at_.y - 1.5, 0.05 if Game.test else 0.36).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	for i in 3: t.tween_property(C.planks[i], "rotation_degrees", Vector3([16.0, -11.0, 20.0][i], [8.0, -14.0, 3.0][i], [-24.0, 30.0, 12.0][i]), 0.36); t.tween_property(C.planks[i], "position:y", -3.4 - 0.5 * i, 0.4)
	await wait(0.34); Game.hud.black.color.a = 1.0; P.light_on = false; Game.take("flashlight"); Snd.ui("splash", 4.0, 1.0, "SFX"); Snd.bed("under", -3.0); await wait(2.3)
	# the far side. Her light is still on, and still going down
	for q in C.planks + C.span: q.queue_free()
	C.planks.clear(); C.span.clear(); C.rail.queue_free(); var sunk := _drowned(); var tor := Node3D.new(); C.add_child(tor); tor.position = Vector3(0.1, Cave.WELL - 0.3, -12.9); var f: Node3D = load("res://assets/props/flashlight.glb").instantiate(); W.steel(f); tor.add_child(f); f.rotation_degrees.x = 180
	var sp := SpotLight3D.new(); sp.light_color = Color(1.0, 0.93, 0.78); sp.light_energy = 16.0; sp.spot_range = 13.0; sp.spot_angle = 34.0; sp.light_projector = Mats.tex("lens.png"); tor.add_child(sp); var om := OmniLight3D.new(); om.light_color = Color(0.86, 0.95, 0.80); om.light_energy = 2.3; om.omni_range = 4.6; tor.add_child(om)
	var me := C.at(0.10, -2.62, -15.72); P.crouching = true; P.eye = 0.92;   # hanging over the edge of it
	P.put(me, 180.0, -36.0); Snd.bed("under", -80.0); Snd.ui("gasp_b", -3.0, 1.0, "SFX"); out(0.0, 0.8)
	var s := 0.0; var T := 0.2 if Game.test else 11.5; var seen := [false, false, false]
	while s < T:
		var dt := get_process_delta_time(); s += dt; var u := s / T; tor.position = Vector3(0.1 + 0.45 * sin(u * 5.0), lerpf(Cave.WELL - 0.3, -18.5, pow(u, 1.25)), -12.9 + 0.5 * sin(u * 3.4 + 1.0)); tor.rotation = Vector3(-1.25 + 0.75 * sin(u * 6.0), u * 9.0, 0.3 * sin(u * 8.0)); var e := smoothstep(1.0, 0.90, u) * (1.0 if u < 0.82 or randf() > 0.35 else 0.15); sp.light_energy = 16.0 * e; om.light_energy = 2.3 * e
		P.pitch = lerpf(-36.0, -60.0, smoothstep(0.0, 0.75, u)); P.yaw = 180.0 + 1.5 * sin(s * 0.6); P._aim(); C.ring(tor.global_position, 0.0) if randf() < 0.0 else null
		for i in 3: if not seen[i] and tor.position.y < sunk[i].position.y + 1.5: seen[i] = true; Snd.ui(["hit_b", "boom", "hit_b"][i], [-13.0, -9.0, -6.0][i], [0.6, 0.8, 0.5][i], "SFX"); extra = 0.5 + 0.2 * i
		await get_tree().process_frame
	tor.queue_free(); C.get_node("edge").process_mode = Node.PROCESS_MODE_INHERIT; await wait(2.2); for q in sunk: q.queue_free()
	# and then there is only this
	var cp := func(): Game.inv.erase("flashlight"); D.on = true; D.worn = true; P.crouching = false; var a := C.at(-0.25, 0.0, -17.0); a.y = C.ground(a.x, a.z) + 0.05; P.put(a, 12.0, -4.0); Snd.set_space("cave", true)
	S.checkpoint(cp); cp.call(); Snd.ui("switch", -8.0, 1.3); D.worn = true; D.on = true; beat_t = 0.7; await wait(2.4); Game.cine = false; P.freeze = false; stage = 1
## They are all looking up.
func _drowned() -> Array:
	var L: Array = []
	for q in [["meter", 0.85, -5.5, -13.5, -0.6], ["hunter", -1.0, -8.4, -12.9, 0.9], ["boy", 0.7, -11.6, -12.0, -2.2]]:
		var m: Node3D = load("res://scripts/crowd.gd").make(q[0]); C.add_child(m); m.position = Vector3(q[1], q[2] - 1.5, q[3]); m.rotation.y = q[4]; var nk := Neck.new(m, "stand"); nk.turn(0.0, -0.95); m.reset_physics_interpolation(); L.append(m)
	return L
func _throat() -> void:
	while pz() > -22.6: await fr()
	Snd.own_still = false; Snd.at("splash", C.at(0.0, Cave.WELL, -12.0), 1.0, 46.0, 0.72); extra = 0.75; await wait(1.9); for i in 3: Snd.at("step_water_%d" % i, C.at(-0.3, -2.6, -16.5), 3.0, 30.0, 0.6); await wait(0.85)
	while pz() > -26.7: await fr()
func _ears() -> void:
	C.heard(P.global_position, 1.0); Snd.at("ears_1", C.at(0.9, -3.0, -28.9), 3.0, 16.0); extra = 0.5
	var b: StaticBody3D = W.box_body(C.at(0.9, -3.1, -28.9), Vector3(1.5, 1.9, 1.5)); W.act_on(b, " ", func(): C.heard(C.at(0.9, -3.0, -28.9), 1.6); Snd.at("ears_2", C.at(0.9, -3.0, -28.9), 5.0, 18.0, 0.8); Game.make_noise(P.global_position, 6.0, "touch"); P.shake = 0.1; extra = 0.8)
	while pz() > -31.4: await fr()
# ---------------------------------------------------------------- the big room
func _room() -> void:
	var cp := func(): D.on = true; P.crouching = false; var a := C.at(-0.1, 0.0, -31.8); a.y = C.ground(a.x, a.z) + 0.05; P.put(a, 0.0); S.hush.stop(); S.hush.start(C.at(8.6, -5.4, -50.0), "cave"); told.clear()
	S.checkpoint(cp); stage = 2; S.hush.start(C.at(8.6, -5.4, -50.0), "cave"); Snd.at("bone_3", C.at(7.0, -3.0, -46.0), 5.0, 50.0, 0.5); var half := false
	while pz() > -57.9:
		await fr(); if not half and pz() < -47.6 and S.hush.position.distance_to(P.global_position) > 7.0 and not S.dying:
			half = true; var at_: Vector3 = P.global_position; S.checkpoint(func(): D.on = true; P.crouching = false; P.put(at_ + Vector3(0, 0.03, 0), 180.0 if at_.x > 9.0 else 210.0); S.hush.stop(); S.hush.start(C.at(-2.0, -5.3, -37.0), "cave"); told.clear())
	S.hush.stop(); stage = 1
# ---------------------------------------------------------------- the tight place. Something else is using it
func _squeeze() -> void:
	S.checkpoint(func(): S.hush.stop(); S.hush.visible = false; D.full = 0.0; D.on = true; Snd.hush_goal = 0.0; P.crouching = false; var a := C.at(12.15, 0.0, -58.3); a.y = C.ground(a.x, a.z) + 0.05; P.put(a, 2.0))
	while true:
		while pz() > -61.35 or S.dying: await fr()
		if await _face(): break
		while S.dying or pz() < -60.5: await fr()
func _face() -> bool:
	var H: Hush = S.hush; if P.held: P.drop(false)
	P.freeze = true; Snd.hush_goal = 1.0; extra = 0.6; Snd.at("bone_1", C.at(14.6, -4.0, -61.3), -2.0, 10.0, 0.6); await wait(1.9); var t := create_tween(); var y0: float = P.yaw; var p0: float = P.pitch
	t.tween_method(func(q: float): P.yaw = y0 + wrapf(-90.0 - y0, -180.0, 180.0) * q; P.pitch = lerpf(p0, 7.0, q); P._aim(), 0.0, 1.0, 0.05 if Game.test else 1.1).set_trans(Tween.TRANS_SINE); await t.finished
	H.visible = true; H.heed.active = true; H.heed.want = 0.0; H.heed.tilt = 0.0; H.an.play("listen", 0.0); H.an.speed_scale = 0.35; H.an.advance(0.1); var gap := 0.92; _near(H, gap, 0.0); D.back = 1.0; H.reset_physics_interpolation(); H.breath.stream_paused = false; await wait(0.9); P.breath = 1.0
	create_tween().tween_property(D, "full", 0.20, 0.05 if Game.test else 2.6).set_trans(Tween.TRANS_SINE); await wait(1.5); Snd.ui("gasp_b", -16.0, 1.25, "Hush"); Game.hud.urge = true
	var held := 0.0; var bad := 0.0; var s := 0.0; var ok := false
	while true:   # it is listening for one thing
		var dt := get_physics_process_delta_time(); s += dt; if P.holding: held += dt
		elif s > 2.4: bad += dt
		gap = lerpf(gap, 0.40 if P.holding or held > 0.0 else 0.58, 1.0 - exp(-dt * 0.9)); H.heed.tilt = 0.42 * sin(s * 0.8); _near(H, gap, s); extra = 0.75; if held > 4.6: ok = true; break
		if bad > 1.0 or S.dying: break
		await fr()
	Game.hud.urge = false; if not ok: D.full = 0.0; D.back = 0.0; H.breath.stream_paused = true; S.die("hush"); return false
	t = create_tween(); t.tween_property(D, "full", 0.0, 1.4); for i in 24: gap += 0.07; _near(H, gap, s + i * 0.05); await wait(0.06)
	H.visible = false; D.back = 0.0; H.breath.stream_paused = true; for i in 5: Snd.at("bone_%d" % i, C.at(14.8, -4.5 + i * 1.6, -61.2), -3.0 - i * 2.0, 24.0, 0.6); await wait(0.30)
	Snd.hush_goal = 0.0; P.freeze = false; await wait(0.8); return true
func _near(H: Node3D, gap: float, s: float) -> void:   # its head, this far in front of her eyes
	var c: Vector3 = P.cam.global_position; var f := Vector3(1, 0, 0); H.yaw = atan2(-f.x, -f.z); H.rotation.y = H.yaw; var sk: Skeleton3D = H.find_children("*", "Skeleton3D", true, false)[0]; var hp: Vector3 = sk.global_transform * sk.get_bone_global_pose(sk.find_bone("head")).origin; H.position += c + f * gap + Vector3(0, 0.02 + 0.03 * sin(s * 1.1), 0.05 * sin(s * 0.7)) - hp
# ---------------------------------------------------------------- where he went
const HIM := Vector3(13.0, 0.0, -86.7)
func _him() -> void:
	var y := C.ground(Cave.O.x + HIM.x, Cave.O.z + HIM.z) - Cave.O.y; walt = load("res://scripts/crowd.gd").make("walt"); C.add_child(walt); walt.position = Vector3(HIM.x, y, HIM.z); walt.rotation.y = PI; neck = Neck.new(walt, "sit"); neck.turn(0.0, 0.16); cans = Film.cans(W, walt); var inv := (walt.global_transform.affine_inverse() * neck.s.global_transform).affine_inverse(); for e in [[".L", 1.0], [".R", -1.0]]: QuietRooms.hand_to(neck.s, e[0], inv * Vector3(0.27 * e[1], 0.80, 0.50)); neck.point("wrist" + e[0], Vector3(-0.15 * e[1], -0.22, 1.0))
	for q in walt.find_children("*", "MeshInstance3D", true, false): for i in q.mesh.get_surface_count(): var mt = q.get_surface_override_material(i); if mt is ShaderMaterial and mt.shader == Mats.hair(): mt.set_shader_parameter("grey", 0.28)
	walt.reset_physics_interpolation()
	var on_ := func(nm: String, p: Vector3, yaw: float, s := 1.0) -> Node3D: var v: Node3D = W.prop(nm, Cave.O + p, yaw, {"dead": 1, "loose": false, "fix": 1, "par": C, "s": s}); v.position = p; return v
	on_.call("wooden_stool_01", Vector3(HIM.x, y, HIM.z + 0.06), 20.0); on_.call("wooden_crate_01", Vector3(HIM.x + 0.03, y, HIM.z - 0.72), 0.0); on_.call("wooden_crate_01", Vector3(HIM.x - 0.02, y + 0.35, HIM.z - 0.74), 180.0); on_.call("nagra", Vector3(HIM.x - 0.06, y + 0.70, HIM.z - 0.76), 0.0); on_.call("modified_thermos", Vector3(HIM.x - 0.62, y, HIM.z - 0.35), 30.0)
	tape_s = Snd.loop_at("tape", walt, 2.0, 7.0); tape_s.position = Vector3(0, 0.9, 0.8); gem = crystal(); C.add_child(gem); gem.position = Vector3(HIM.x + 0.28, y + 0.715, HIM.z - 0.60); gem.rotation_degrees.y = 35.0; gem.visible = false
	neck.s.force_update_all_bone_transforms(); _grown_later(); flash_l = OmniLight3D.new(); flash_l.light_color = Color(1.0, 0.78, 0.48); flash_l.omni_range = 17.0; flash_l.omni_attenuation = 0.7; flash_l.shadow_enabled = true; flash_l.visible = false; C.add_child(flash_l); flash_l.position = Vector3(HIM.x + 0.55, y + 1.75, HIM.z - 1.35)
	for i in 4: var l := OmniLight3D.new(); l.light_color = Color(1.0, 0.76, 0.46); l.omni_range = 13.0; l.omni_attenuation = 0.6; l.light_energy = 0.0; l.visible = false; C.add_child(l); var a := TAU * i / 4.0 + 0.6; l.position = Vector3(13.0 + cos(a) * 5.0, -2.6, -78.0 + sin(a) * 5.0); big.append(l)
	day_l = SpotLight3D.new(); day_l.light_color = Color(0.58, 0.72, 0.90); day_l.light_energy = 0.0; day_l.spot_range = 26.0; day_l.spot_angle = 7.5; day_l.spot_attenuation = 0.5; C.add_child(day_l); day_l.position = Vector3(20.4, 10.0, -81.5); day_l.rotation_degrees = Vector3(-88, 0, 0); var sky := MeshInstance3D.new(); var sq := CylinderMesh.new(); sq.top_radius = 1.9; sq.bottom_radius = 1.9; sq.height = 0.02; sky.mesh = sq; var sm := Mats.plain(Color(0.30, 0.39, 0.50)); sm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; sm.disable_fog = true; sky.material_override = sm; sky.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; C.add_child(sky); sky.position = Vector3(20.4, 9.05, -81.6)   # the morning, a long way up
## He has been sitting here long enough for them to find him.
func _grown_later() -> void:
	for i in 3: await get_tree().process_frame
	if is_instance_valid(walt): _grown()
func _grown() -> void:
	var m: MeshInstance3D = null; for q in walt.find_children("*", "MeshInstance3D", true, false): if m == null or q.mesh.get_surface_count() > m.mesh.get_surface_count(): m = q
	if m == null or m.skin == null or DisplayServer.get_name() == "headless": return
	var b: ArrayMesh = m.bake_mesh_from_current_skeleton_pose(); if b == null or b.get_surface_count() == 0: return
	var V: PackedVector3Array = []; var N: PackedVector3Array = []; for i in mini(2, b.get_surface_count()): V.append_array(b.surface_get_arrays(i)[Mesh.ARRAY_VERTEX]); N.append_array(b.surface_get_arrays(i)[Mesh.ARRAY_NORMAL])
	var R := RandomNumberGenerator.new(); R.seed = 5; var X: Array = []; var T: Transform3D = C.global_transform.affine_inverse() * m.global_transform
	for i in 900:
		var j := R.randi() % V.size(); var p := T * V[j]; var o := (T.basis * N[j]).normalized(); var h := p.y - walt.position.y; if h < 0.72 or h > 1.33 or o.z < 0.25 or o.y < -0.3: continue
		var near := false; for q: Transform3D in X: near = near or q.origin.distance_to(p) < 0.052
		if near: continue
		var up := (Vector3.UP + Vector3(R.randfn(0, 0.5), 0, 0)).normalized(); up = (up - o * up.dot(o)).normalized(); var s := R.randf_range(0.7, 1.25); X.append(Transform3D(Basis(up.cross(o) * s, up * s, o * s), p - o * 0.004)); if X.size() > 34: break
	if X.size(): C.many(load("res://assets/world/cave_ear.glb").instantiate().find_children("*", "MeshInstance3D", true, false)[0].mesh, X, C.ear_m, 12.0)
static func crystal() -> Node3D:   # a thumb of clear quartz in a steel clip
	var h := Node3D.new(); var q := MeshInstance3D.new(); var c := CylinderMesh.new(); c.top_radius = 0.0085; c.bottom_radius = 0.0085; c.height = 0.030; c.radial_segments = 6; c.rings = 1; q.mesh = c; var m := StandardMaterial3D.new(); m.albedo_color = Color(0.80, 0.88, 0.92, 0.55); m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; m.roughness = 0.03; m.metallic_specular = 1.0; m.emission_enabled = true; m.emission = Color(0.22, 0.30, 0.34); m.emission_energy_multiplier = 0.25; q.material_override = m; h.add_child(q); q.rotation_degrees.z = 90.0; q.position.y = 0.009
	for x in [-0.012, 0.012]: var r := MeshInstance3D.new(); var t := CylinderMesh.new(); t.top_radius = 0.0098; t.bottom_radius = 0.0098; t.height = 0.005; t.radial_segments = 12; r.mesh = t; r.material_override = Mats.plain(Color(0.55, 0.55, 0.52), 0.3, 0.9); h.add_child(r); r.rotation_degrees.z = 90.0; r.position = Vector3(x, 0.009, 0)
	return h
func _sink() -> void:
	S.checkpoint(func(): D.on = true; D.full = 0.0; Snd.hush_goal = 0.0; P.crouching = false; var a := C.at(13.0, 0.0, -69.0); a.y = C.ground(a.x, a.z) + 0.05; P.put(a, 0.0))
	while pz() > -68.2: await fr()
	stage = 3; Snd.own_still = true; extra = 0.3; var y := C.ground(Cave.O.x + HIM.x, Cave.O.z + HIM.z); await job(Vector3(Cave.O.x + HIM.x, y + 0.95, Cave.O.z + HIM.z + 0.05), Vector3(0.75, 1.1, 0.7))
func _light(i: float) -> void: flash = maxf(flash, i)
## He has been recording the whole time. This is what you sound like from down here.
func _listen() -> void:
	Game.cine = true; P.freeze = true; stage = 4; if P.held: P.drop(false)
	var v: Vector3 = P.cam.global_position - walt.global_position; var a := clampf(wrapf(atan2(v.x, v.z) - PI, -PI, PI), -1.45, 1.45); Snd.at("bone_0", walt.global_position + Vector3(0, 1.3, 0), -4.0, 10.0, 0.6); var t := create_tween(); t.set_parallel(true); t.tween_method(func(q: float): neck.turn(a * q, lerpf(0.16, -0.12, q)), 0.0, 1.0, 0.05 if Game.test else 3.2).set_trans(Tween.TRANS_SINE); t.tween_property(D, "full", 0.30, 1.6); await t.finished; await wait(1.3)
	await out(1.0, 0.7); D.full = 0.0; hearts = false; Snd.ui("cloth", -6.0, 1.0, "SFX"); cans.visible = false; await wait(0.9); Snd.ui("tape_click", -2.0, 1.0, "SFX"); Snd.bed("tape", -14.0); neck.turn(0.0, -0.42); D.on = false
	var y: float = walt.global_position.y; cam = Camera3D.new(); W.add_child(cam); cam.fov = 47.0; cam.near = 0.05; cam.far = 60.0; cam.cull_mask = 0xFFFFD; var A := C.at(HIM.x + 0.44, 0, HIM.z - 1.22); A.y = y + 1.30; var B := C.at(HIM.x + 0.34, 0, HIM.z - 1.05); B.y = y + 1.27; var L := C.at(HIM.x + 0.30, 0, HIM.z + 4.0); L.y = y + 1.22; cam.look_at_from_position(A, L); cam.current = true; cam.reset_physics_interpolation(); Game.hud.black.color.a = 0.0
	var H: Hush = S.hush; H.visible = false; H.heed.active = true; H.heed.want = 0.0
	# when, what, how loud, how high, how bright, and where it is standing when the light comes
	var E := [[0.9, "car_door", 0, 1.0, 0.45, 0], [2.1, "step_gravel_1", 0, 1.0, 0.16, 0], [2.7, "step_gravel_3", 0, 1.0, 0.18, 0], [3.3, "step_gravel_5", 0, 1.0, 0.16, 0], [4.5, "knock", 2, 1.0, 0.5, 0], [6.0, "unlock", 2, 1.0, 0.22, 0], [6.5, "door_open", 0, 1.0, 0.30, 0], [8.1, "breaker", 2, 1.0, 0.75, 0], [9.6, "phone", -4, 1.0, 0.35, 0], [11.2, "step_leaves_2", 2, 1.1, 0.22, 1], [11.5, "step_leaves_4", 2, 1.1, 0.24, 1], [11.8, "step_leaves_1", 2, 1.15, 0.26, 1], [12.1, "gasp_a", -2, 1.0, 0.34, 1],
		[13.6, "crank", -2, 1.0, 0.42, 1], [15.3, "chair", 2, 1.0, 0.40, 2], [16.6, "shutter", 4, 1.0, 0.9, 2], [18.2, "plank", 2, 1.0, 0.65, 2], [18.9, "splash", 2, 1.0, 0.8, 2], [21.0, "pat", 2, 1.0, 0.50, 3], [22.1, "pat", 3, 1.0, 0.55, 3], [23.2, "step_stone_2", 3, 1.0, 0.26, 3], [23.9, "step_stone_4", 3, 1.0, 0.28, 3], [25.0, "beat", 2, 1.0, 0.30, 4], [26.0, "beat", 3, 1.0, 0.36, 4], [26.9, "beat", 4, 1.0, 0.42, 4], [27.7, "beat", 5, 1.0, 0.50, 4], [28.4, "beat", 6, 1.05, 0.60, 4]]
	var spot := [Vector3.ZERO, Vector3(14.6, 0, -69.6), Vector3(13.9, Cave.SINK, -77.0), Vector3(14.5, 0, -83.4), Vector3(13.55, 0, -85.75)]; var s := 0.0; var i := 0; var was := -1; var T := 30.2 if not Game.test else 0.5
	while s < T:
		s += get_process_delta_time(); var q := s if not Game.test else s * 60.0; while i < E.size() and q >= E[i][0]:
			var e: Array = E[i]; Snd.ui(e[1], e[2], e[3], "SFX"); _light(e[4]); i += 1
			if e[5] != was:
				was = e[5]; H.visible = was > 0; if was > 0: var g: Vector3 = Cave.O + spot[was]; if was != 2: g.y = C.ground(g.x, g.z)
				if was > 0: var g2: Vector3 = Cave.O + spot[was]; g2.y = Cave.O.y + Cave.SINK if was == 2 else C.ground(g2.x, g2.z); H.position = g2; var w: Vector3 = walt.global_position - g2; H.yaw = atan2(w.x, w.z); H.rotation.y = H.yaw; H.an.play("idle_out" if was < 4 else "listen", 0.0); H.heed.tilt = 0.0 if was < 4 else 0.35; H.reset_physics_interpolation()
		var z := smoothstep(0.0, 30.0, q); cam.global_position = A.lerp(B, z) + Vector3(0.006 * sin(s * 0.7), 0.005 * sin(s * 0.9), 0); await get_tree().process_frame
	Snd.bed("tape", -80.0); flash = 0.0; await wait(1.5); Snd.ui("breath_out", 2.0, 0.55, "SFX"); await wait(1.9); H.visible = false; Game.hud.black.color.a = 1.0; Snd.ui("tape_click", -2.0, 0.9, "SFX"); cam.queue_free(); cam = null; await wait(0.8); P.cam.current = true
# ---------------------------------------------------------------- he makes a noise
func _loud() -> void:
	var y := C.ground(Cave.O.x + HIM.x, Cave.O.z + HIM.z)
	var cp := func(): _dim(); S.hush.stop(); S.hush.visible = false; gem.visible = true; Game.inv.erase("crystal"); walt.visible = true; neck.turn(-0.5, -0.05); D.on = true; hearts = true; P.crouching = false; var a := C.at(HIM.x + 0.72, 0, HIM.z + 0.35); a.y = C.ground(a.x, a.z) + 0.05; P.put(a, 22.0, -24.0); Snd.set_space("cave", true)
	S.checkpoint(cp); cp.call(); extra = 0.9; await out(0.0, 1.4); Game.cine = false; P.freeze = false
	while true:
		await job(Vector3(Cave.O.x + HIM.x + 0.28, y + 0.76, Cave.O.z + HIM.z - 0.60), Vector3(0.34, 0.20, 0.34)); gem.visible = false; Snd.ui("glass_tap", -8.0, 1.2, "SFX"); Game.give("crystal"); if await _roar(): return
		while S.dying: await fr()
func _dim() -> void:
	for l in big: l.light_energy = 0.0; l.visible = false
	D.full = 0.0; Snd.bed("roar", -80.0); Snd.hush_goal = 0.0; day_l.light_energy = 0.0; if is_instance_valid(hum): hum.queue_free()
func _roar() -> bool:
	await wait(1.1); neck.turn(0.0, 0.2); Snd.ui("tape_click", 0.0, 0.8, "SFX"); await wait(0.5); P.freeze = true; var H: Hush = S.hush; var y: float = walt.global_position.y
	hum = Snd.loop_at("hum", walt, 16.0, 60.0, "SFX"); Snd.ui("jack", 2.0, 1.0, "SFX"); Snd.bed("roar", -9.0); P.shake = 0.4; day_l.light_energy = 7.0; for l in big: l.visible = true
	var t := create_tween().set_parallel(true); t.tween_property(D, "full", 1.25, 0.12); for l in big: t.tween_property(l, "light_energy", 2.6, 0.5)
	for q in C.ranks: var v: Vector3 = walt.global_position - q.global_position; q.rotation.y = atan2(v.x, v.z)
	H.visible = true; H.an.play("idle_out", 0.0); H.an.speed_scale = 1.0; H.heed.active = true; H.heed.want = 0.0; H.heed.tilt = 0.0; var h := C.at(13.0, Cave.SINK - 3.1, -78.0); H.position = h; H.yaw = PI; H.rotation.y = PI; H.reset_physics_interpolation()
	var y0: float = P.yaw; var want := S.face(P.global_position, h) as float; var t2 := create_tween(); t2.tween_method(func(q: float): P.yaw = y0 + wrapf(want - y0, -180.0, 180.0) * q; P.pitch = lerpf(-20.0, 3.0, q); P._aim(), 0.0, 1.0, 0.05 if Game.test else 1.3).set_trans(Tween.TRANS_SINE)
	var s := 0.0; var quiet := false; var up := false; var rt := C.at(Cave.ROOT.x, 0, Cave.ROOT.z); rt.y = C.ground(rt.x, rt.z); job_b = W.box_body(rt + Vector3(0.1, 1.3, -0.5), Vector3(1.9, 2.6, 1.5)); job_b.collision_layer = 6; Game.flags.erase("climb"); W.act_on(job_b, " ", func(): Game.set_flag("climb"))
	while not Game.flag("climb"):
		var dt := get_physics_process_delta_time(); s += dt * (8.0 if Game.test else 1.0); if s > 1.6 and P.freeze and not S.dying: P.freeze = false
		if not quiet: C.heard(walt.global_position + Vector3(0, 1.2, 0), 1.3); Snd.fear = 0.7; flash = 0.9; for q in 2: if randf() < dt * 3.0: C.ring(C.at(13.0 + randf_range(-3, 3), 0, -78.0 + randf_range(-3, 3)), 0.8)
		if s < 3.4: H.position.y = lerpf(Cave.O.y + Cave.SINK - 3.1, Cave.O.y + Cave.SINK, smoothstep(0.0, 3.2, s))
		elif not quiet:
			H._play("walk_out", 0.9); H.position.z -= dt * 1.35 * (8.0 if Game.test else 1.0); var f := C.ground(H.position.x, H.position.z); H.position.y = lerpf(H.position.y, maxf(f, Cave.O.y + Cave.SINK), 1.0 - exp(-dt * 6.0))
			if H.position.z < walt.global_position.z + 1.15: quiet = true; _stop(); s = 100.0
		elif s > 102.2:   # now there is only one thing left making a sound
			var v: Vector3 = P.global_position - H.position; v.y = 0.0; H._play("charge", 1.2); H.yaw = lerp_angle(H.yaw, atan2(v.x, v.z), 1.0 - exp(-dt * 7.0)); H.rotation.y = H.yaw; H.position += v.normalized() * 3.4 * dt; var f := C.ground(H.position.x, H.position.z); H.position.y = lerpf(H.position.y, maxf(f, Cave.O.y + Cave.SINK), 1.0 - exp(-dt * 8.0)); Snd.hush_goal = smoothstep(9.0, 2.0, v.length())
			if v.length() < 1.3 and not S.dying: job_b.queue_free(); job_b = null; S.die("hush"); return false
		await fr()
	up = true; if is_instance_valid(job_b): job_b.queue_free()
	job_b = null; if not quiet: _stop_later(H); return up
	return up
func _stop() -> void:   # it puts its hand over him, and the sound of her stops
	if is_instance_valid(hum): hum.queue_free()
	Snd.bed("roar", -80.0); Snd.ui("hit_a", -4.0, 0.6, "SFX"); D.full = 0.0; flash = 0.0; for l in big: l.light_energy = 0.0; l.visible = false
	walt.visible = false; tape_s.stop(); Snd.hush = 1.0; Snd.hush_goal = 0.0; extra = 1.0
func _stop_later(H: Hush) -> void:
	var s := 0.0; while s < 6.0 and is_instance_valid(H) and H.position.z > walt.global_position.z + 1.15:
		var dt := get_physics_process_delta_time(); s += dt; H._play("walk_out", 1.0); H.position.z -= dt * 1.6; await fr()
	if is_instance_valid(C): _stop()
# ---------------------------------------------------------------- up
func _climb() -> void:
	var c := Curve3D.new()
	for i in Cave.UPWARD.size():
		var d := Vector3.ZERO
		if i > 0 and i < Cave.UPWARD.size() - 1: d = (Cave.UPWARD[i + 1] - Cave.UPWARD[i - 1]) / 6.0
		c.add_point(Cave.UPWARD[i], -d, d)
	var L := c.get_baked_length(); var H: Hush = S.hush; var g := 0.0; var t := 0.0; stage = 5; P.freeze = true; P.col.disabled = true; P.crouching = false; if P.held: P.drop(false)
	var cp := func(): k = 0.6; kh = -7.0; P.freeze = true; P.col.disabled = true; D.on = true; H.visible = false; day_l.light_energy = 7.0; P.put(Cave.O + c.sample_baked(k), 180.0, 40.0)
	S.checkpoint(cp); k = 0.0; kh = -99.0; var from: Vector3 = P.global_position
	while k < L - 0.9:
		var dt := get_physics_process_delta_time(); t += dt; if S.dying: await fr(); continue
		if P.col.disabled == false: P.freeze = true; P.col.disabled = true   # back from the dead
		if not Game.busy: P.freeze = false; P.look_hold = true
		var v := Input.get_vector("left", "right", "fwd", "back"); if Game.hud.stick.length() > 0.05: v = Game.hud.stick
		var go := maxf(0.0, -v.y) if not (Game.busy or Game.cine) else 0.0; if P.use_held or Input.is_action_pressed("use"): go = maxf(go, 1.0)
		if Game.test: go = 6.0
		k += go * dt * (1.28 if Input.is_action_pressed("run") or Game.hud.run_on else 0.98); g += go * dt; if g > 0.66:
			g = 0.0; Snd.at(["rope", "step_wood_%d" % (randi() % 7), "creak_%d" % (randi() % 6)].pick_random(), P.global_position + Vector3(0, 1.4, 0), -3.0, 16.0, randf_range(0.7, 0.95)); Game.make_noise(P.global_position, 7.5, "climb"); P.shake = 0.06; P.pant = minf(1.0, P.pant + 0.07)
			if randf() < 0.4: Snd.at("drop_%d" % (randi() % 3), P.global_position - Vector3(0, 6, 0), -6.0, 30.0)
		P.pos_hold = (from.lerp(Cave.O + c.sample_baked(0.6), clampf(k / 0.6, 0.0, 1.0)) if k < 0.6 else Cave.O + c.sample_baked(k)) + Vector3(0.05 * sin(k * 4.7), 0.05 * absf(sin(k * 4.7)) - 0.9 * smoothstep(0.6, 2.0, k), 0)
		if kh < -50.0 and (not walt.visible or t > 9.0): kh = -7.5; Snd.at("scrape_1", Cave.O + Cave.ROOT, 4.0, 40.0, 0.6)
		if kh > -50.0:   # it is coming up after her, and it doesn't get tired
			kh += dt * (0.86 if kh < k - 2.6 else 0.70) * (1.0 - 0.10 * minf(S.hush.mercy, 4)); H.visible = kh > -2.0; var q := Cave.O + c.sample_baked(maxf(kh, 0.0)); H.position = q + Vector3(0, minf(kh, 0.0) - 2.9, 0) + Vector3(0.10 * sin(t * 3.1), 0, 0); H.yaw = sin(t * 0.5) * 0.5 + 1.0; H.rotation.y = H.yaw; H._play("charge", 0.75); Snd.hush_goal = 0.72 * smoothstep(7.0, 1.6, k - kh); Snd.fear = 0.9; extra = 0.9
			if fmod(t, 0.8) < dt: Snd.at("bone_%d" % (randi() % 6), H.position + Vector3(0, 2.4, 0), -3.0, 18.0, 0.6)
			if k - kh < 1.0 and not Game.test: P.pos_hold = Vector3.INF; S.die("hush"); while S.dying: await fr()
		await fr()
	P.pos_hold = Vector3.INF; P.look_hold = false; Game.cine = true; P.freeze = true; H.visible = false; Snd.hush_goal = 0.0; await out(1.0, 0.35); Snd.hush = 0.0
# ---------------------------------------------------------------- and out
func _out() -> void:
	hearts = false; stage = 6; S.hush.stop(); D.queue_free(); D = null; P.deck = null; W.cave = null; C.queue_free(); C = null; Snd.own_heart = false; Snd.own_still = false; Snd.shelter = 0.0; Snd.fear = 0.0; Snd.still = false; P.cam.far = 420.0; W.env.reflected_light_source = env_was[0]; W.env.fog_height_density = env_was[1]; W.env.volumetric_fog_enabled = env_was[2]; W.set_tod("dawn"); W._amb(); Snd.wind_max = 0.45; Snd.insects = 0.0; Snd.set_space("yard", true); P.col.disabled = false
	var T: Vector3 = W.things.tree; var me: Vector3 = W.on(T.x - 2.1, T.z + 2.3, 0.05); P.put(me, 90.0); var K: Node = S.crowd; K.setup(); K.visible = true; K.mode = "off"; var away: Vector3 = Vector3(-2.0, 0, 4.0); var i := 0
	for q in [[3.4, 15.6, 11], [-0.6, 12.0, 0], [-2.6, 16.4, 1], [1.4, 18.8, 2], [-5.4, 13.0, 3], [-6.4, 18.0, 4], [-1.6, 21.4, 5], [-9.6, 15.0, 6], [-10.6, 20.0, 7], [4.6, 21.6, 8], [-5.2, 23.4, 9], [-13.0, 17.6, 10], [-3.8, 10.4, 12]]: K.place(q[2], q[0], q[1], atan2(away.x - q[0], away.z - q[1])); K.pose(q[2], ["stand", "stand_b", "stand_c"][i % 3]); i += 1
	var her: Node3D = load("res://scripts/crowd.gd").make("ruth"); W.add_child(her); her.position = W.on(4.5, 14.7); her.rotation.y = atan2(away.x - 4.5, away.z - 14.7); her.find_children("*", "AnimationPlayer", true, false)[0].play("stand", 0.0); her.reset_physics_interpolation()
	cam = Camera3D.new(); W.add_child(cam); cam.fov = 58.0; cam.near = 0.05; cam.far = 420.0; cam.current = true; var a: Vector3 = me + Vector3(0, 0.22, 0); var b: Vector3 = me + Vector3(-0.5, 1.42, 0.1); var l0: Vector3 = W.on(6.5, 14.4, 0.1); var l1: Vector3 = W.on(1.0, 15.6, 1.35); await wait(0.6); Snd.ui("gasp_b", -6.0, 1.0, "SFX"); var h2 := Snd.loop_at("hum", her, 2.0, 16.0); out(0.0, 2.2)
	var s := 0.0; var D_ := 8.6 if not Game.test else 0.2
	while s < D_: s += get_process_delta_time(); var q := smoothstep(0.25, 0.85, s / D_); cam.look_at_from_position(a.lerp(b, q) + Vector3(0.01 * sin(s * 1.9), 0.012 * sin(s * 2.6), 0), l0.lerp(l1, q)); await get_tree().process_frame
	h2.stop(); await wait(1.5); for q in K.people: var v: Vector3 = cam.global_position - q.n.position; q.n.rotation.y = atan2(v.x, v.z); q.a.play("stare", 0.0); q.n.reset_physics_interpolation()
	var w: Vector3 = cam.global_position - her.position; her.rotation.y = atan2(w.x, w.z); her.find_children("*", "AnimationPlayer", true, false)[0].play("stare", 0.0); her.reset_physics_interpolation(); Snd.ui("hit_a", 0.0, 0.8, "SFX"); await wait(1.15); Game.hud.black.color.a = 1.0; her.queue_free(); K.off(); await wait(1.4); Game.hushed = false; over()
var done := false
func over() -> void: done = true
