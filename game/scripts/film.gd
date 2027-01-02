class_name Film
extends Node
## The opening. All of it is the real farm, filmed inside the game while you watch.
var M: Node              # main.gd: owns the camera and the skip button
var W: Node
var S: Node
var cam: Camera3D
var hud: Node
var bars: Array = []
var junk: Array = []     # everything built for the film, cleared away afterwards
var step := 0.0          # the test sets this, to play it in even steps
var lens: CameraAttributesPractical
func _init(m: Node) -> void:
	M = m; W = m.W; S = m.S; cam = m.cam; hud = m.hud; cam.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
func dt() -> float: return step if step > 0.0 else (99.0 if Game.test else get_process_delta_time())
func secs(id: String) -> float:   # how long a line takes to say
	var p := "res://assets/audio/voice/%s.ogg" % id; return load(p).get_length() if ResourceLoader.exists(p) else 3.0
func say(id: String, at: Node3D = null, db := 0.0) -> void:
	if not M.skip: Snd.say(id, at, db)
func hold(t: float) -> void:
	var k := 0.0
	while k < t and not M.skip: await get_tree().process_frame; k += dt()
func person(kind: String, pose: String, p: Vector3, yaw: float, alive := false) -> Node3D:
	var n: Node3D = load("res://scripts/crowd.gd").make(kind); W.add_child(n); n.position = p; n.rotation.y = yaw; var a: AnimationPlayer = n.find_children("*", "AnimationPlayer", true, false)[0]; a.play(pose, 0.0); junk.append(n); n.reset_physics_interpolation()
	if alive: load("res://scripts/crowd.gd").wake(n, kind)   # these are the ones it hasn't got to yet
	return n
func act(n: Node3D, pose: String, blend := 0.4) -> void: n.find_children("*", "AnimationPlayer", true, false)[0].play(pose, blend)
func lamp(p: Vector3, c: Color, e: float, r: float, shadow := false) -> OmniLight3D:
	var l := OmniLight3D.new(); W.add_child(l); l.position = p; l.light_color = c; l.light_energy = e; l.omni_range = r; l.shadow_enabled = shadow and Game.sets.quality > 0; junk.append(l); return l
## One camera move. a to b is where it goes, la to lb is what it looks at.
func shot(a: Vector3, b: Vector3, la: Vector3, lb: Vector3, t_len: float, o := {}) -> void:
	var t := 0.0; var f0: float = o.get("fov", 40.0); var f1: float = o.get("fov2", f0); var sway: float = o.get("sway", 0.4); var each: Callable = o.get("each", Callable()); var ease_: String = o.get("ease", "soft"); var roll: float = o.get("roll", 0.0)
	cam.current = true; focus(o.get("near", 0.0), o.get("far", 0.0), o.get("blur", 0.08))
	while t < t_len and not M.skip:
		t += dt(); var k := clampf(t / t_len, 0.0, 1.0)
		match ease_:
			"soft": k = k * k * (3.0 - 2.0 * k) * 0.5 + k * 0.5
			"out": k = 1.0 - pow(1.0 - k, 2.2)
			"in": k = k * k
		var s := Vector3(sin(t * 0.83) + 0.4 * sin(t * 2.1), sin(t * 0.61 + 1.0) + 0.3 * sin(t * 1.9), 0.0) * 0.012 * sway
		cam.fov = lerpf(f0, f1, k); cam.look_at_from_position(a.lerp(b, k) + s, la.lerp(lb, k) - s * 0.6); cam.rotation.z += roll * (1.0 - k) + 0.003 * sin(t * 0.47) * sway
		if each.is_valid(): each.call(t, k)
		await get_tree().process_frame
## What is sharp: everything between near and far. 0 is off.
func focus(near: float, far: float, blur: float) -> void:
	if lens == null: lens = CameraAttributesPractical.new()
	cam.attributes = lens if Game.sets.quality > 0 and (near > 0.0 or far > 0.0) else null
	lens.dof_blur_near_enabled = near > 0.0; lens.dof_blur_near_distance = near; lens.dof_blur_near_transition = near * 0.5; lens.dof_blur_far_enabled = far > 0.0; lens.dof_blur_far_distance = far; lens.dof_blur_far_transition = far * 0.9; lens.dof_blur_amount = blur
func letterbox() -> void:
	for i in 2: var r := ColorRect.new(); r.color = Color.BLACK; r.mouse_filter = Control.MOUSE_FILTER_IGNORE; hud.root.add_child(r); hud.root.move_child(r, 0); r.anchor_right = 1.0; r.anchor_top = float(i); r.anchor_bottom = float(i); var h: float = maxf(0.0, (hud.root.size.y - hud.root.size.x / 2.39) * 0.5); r.offset_top = -h if i == 1 else 0.0; r.offset_bottom = 0.0 if i == 1 else h; bars.append(r)
func sky(k: String, v: Variant) -> void: W.sky.set_shader_parameter(k, v)
func lights(on: Array) -> void:
	for k in W.lamps: W.lamps[k].on = k in on; W._lamp(k)
func clear_() -> void:
	for n in junk: if is_instance_valid(n): n.queue_free()
	junk.clear()
# ----------------------------------------------------------------
func play() -> void:
	W.homestead.buzz.visible = false; Game.chapter = 0; Game.cine = true; hud.black.color.a = 1.0; Snd.insects = 0.0; Snd.wind_max = 0.0; hud.tst.visible = true; hud.sub.visible = true; letterbox()
	await hold(0.8)
	if not M.skip: await _listening()
	if not M.skip: await _years()
	if not M.skip: await _wash()
	if not M.skip: await _picture()
	if not M.skip: await _home()
	# put everything back where it was
	clear_(); var B: Buzzards = W.homestead.buzz; B.plan_t = 1.0; B.tick = 0.0; B.flushed = 0.0; B._sit("tree"); B.visible = true; for b in bars: b.queue_free()
	bars.clear(); cam.attributes = null; Snd.shut_up(); sky("patch_r", 0.0); W.things.suv.visible = true; W.fog_mul = 1.0; W.wind_hold = -1.0; W.set_power(false); lights([]); W.quality_photo(false); hud.post.material.set_shader_parameter("drain", 0.22)
	if M.skip: hud.fade(1.0, 0.2); await get_tree().create_timer(0.3).timeout
	Snd.wind_max = 1.0; Snd.insects = 0.85; W.things.terrain.set_shader_parameter("tint", Color.WHITE)
# ---------------------------------------------------------------- an old man, a tape recorder, and a cellar
func _listening() -> void:
	var C := -2.1; W.set_tod("deep"); W.set_power(true); lights(["listen"]); Snd.set_space("closet", true); Snd.bed("tape", -27.0); var base: float = W.lamps.listen.e; W.lamps.listen.e = 1.55
	var rec0: Node3D = W.things.nagra; var desk := lamp(Vector3(4.28, C + 1.16, -2.78), Color(1.0, 0.66, 0.36), 1.7, 2.9, true); var dial := lamp(Vector3(4.34, C + 0.98, -2.86), Color(0.72, 0.86, 0.60), 0.25, 0.7); var key := lamp(rec0.to_global(Vector3(-0.30, 0.34, -0.10)), Color(1.0, 0.72, 0.42), 1.1, 1.05)
	var walt := person("walt", "sit", Vector3(3.7, C, -1.99), PI, true); _headphones(walt); var nk := Neck.new(walt, "sit"); nk.turn(0.05, 0.16)
	var rec: Node3D = W.things.nagra; W.reel_on = true; Snd.ui("tape_click", -6.0); await hold(0.9); hud.fade(0.0, 2.6)
	var a := secs("p01"); say("p01")
	await shot(rec.to_global(Vector3(-0.27, 0.27, 0.34)), rec.to_global(Vector3(-0.17, 0.21, 0.30)), rec.to_global(Vector3(-0.06, 0.08, -0.01)), rec.to_global(Vector3(0.02, 0.08, -0.01)), a * 0.52, {"fov": 30.0, "near": 0.28, "far": 0.50, "blur": 0.12, "sway": 0.12}); key.visible = false
	await shot(Vector3(2.05, C + 1.18, -0.10), Vector3(2.62, C + 1.30, -0.62), Vector3(3.66, C + 1.02, -2.3), Vector3(3.72, C + 1.06, -2.3), a * 0.48 + 0.5, {"fov": 40.0, "sway": 0.3, "each": func(t, _k): nk.turn(0.05 + 0.02 * sin(t * 0.7), 0.16 + 0.02 * sin(t * 1.1))})
	# from the far side of the desk. There is nobody behind him
	var b := secs("p02"); say("p02"); var her := person("ruth", "stare", Vector3(3.34, C, 0.62), PI); var cold := lamp(Vector3(3.5, C + 0.5, -0.2), Color(0.60, 0.74, 0.90), 0.0, 1.9); her.visible = false; var L: Dictionary = W.lamps.listen
	await shot(Vector3(4.36, C + 1.20, -3.34), Vector3(4.20, C + 1.24, -3.30), Vector3(3.52, C + 1.16, -1.6), Vector3(3.56, C + 1.18, -1.6), b + 1.0, {"fov": 46.0, "fov2": 41.0, "sway": 0.2, "each": func(t, _k): nk.turn(0.03 * sin(t * 0.5), 0.10 + 0.02 * sin(t * 1.1))})
	say("p03"); var t0 := secs("p03") + 1.9; var hit_ := [false]; var close := [-1]
	await shot(Vector3(4.20, C + 1.24, -3.30), Vector3(4.17, C + 1.25, -3.29), Vector3(3.56, C + 1.18, -1.6), Vector3(3.55, C + 1.19, -1.6), t0, {"fov": 41.0, "fov2": 39.5, "sway": 0.1, "each": func(t, _k):
		var w: bool = t > secs("p03") * 0.35 and t < t0 - 0.75; L.e = 1.55 * (1.0 if not w else (0.08 if fposmod(t, 0.37) < 0.16 else 1.1)); her.visible = w; desk.light_energy = 1.7 if not w else 0.4; cold.light_energy = 1.3 if w else 0.0
		var nr := clampi(int((t - secs("p03") * 0.35) / 0.55), 0, 2) if w else -1   # each time the lamp comes back she has crossed more of the room
		if nr >= 0 and nr != close[0]: close[0] = nr; her.position = [Vector3(3.05, C, 0.95), Vector3(3.16, C, -0.35), Vector3(3.34, C, -1.20)][nr]; cold.position = her.position + Vector3(0.25, 1.35, -0.75); act(her, ["stare", "stand_b", "reach"][nr], 0.0); her.reset_physics_interpolation(); Snd.ui("switch", -10.0, 0.7, "SFX")
		if w and not hit_[0]: hit_[0] = true; Snd.ui("hit_b", -13.0, 0.6, "SFX"); Snd.hush_goal = 0.25
		nk.turn(0.03 * sin(t * 0.5) - 0.34 * smoothstep(t0 - 0.9, t0 - 0.2, t), 0.10)})
	Snd.ui("switch", -4.0); hud.black.color.a = 1.0; Snd.hush_goal = 0.0; W.lamps.listen.e = base; W.reel_on = false; clear_(); dial = null; await hold(0.9)
func _headphones(n: Node3D) -> void: cans(W, n)
static func cans(W: Node, n: Node3D) -> Node3D:
	var sk: Skeleton3D = n.find_children("*", "Skeleton3D", true, false)[0]; var b := sk.find_bone("head"); var at := BoneAttachment3D.new(); at.bone_name = "head"; sk.add_child(at); var h := Node3D.new(); at.add_child(h); var blk := Mats.plain(Color("131212"), 0.45); var met := Mats.plain(Color("8d8a84"), 0.3, 0.8)
	n.find_children("*", "AnimationPlayer", true, false)[0].advance(0.02); var bone := sk.global_transform * sk.get_bone_global_pose(b); var me := n.global_basis.orthonormalized(); var tip := me.y   # upright on his head, whichever way the bone lies
	var z := (me.z - tip * me.z.dot(tip)).normalized(); h.transform = bone.affine_inverse() * Transform3D(Basis(tip.cross(z), tip, z), bone.origin + tip * 0.078 + z * 0.016)
	for i in 13: var a := PI * i / 12.0; W.boxm(Vector3(0.030, 0.007, 0.020), Vector3(cos(a) * 0.092, 0.010 + sin(a) * 0.112, -0.004), met if i in [0, 1, 11, 12] else blk, h, Vector3(0, 0, rad_to_deg(a) - 90.0))
	for s in [-1.0, 1.0]: var c := MeshInstance3D.new(); var m := CylinderMesh.new(); m.top_radius = 0.036; m.bottom_radius = 0.041; m.height = 0.034; m.radial_segments = 20; c.mesh = m; c.material_override = blk; h.add_child(c); c.position = Vector3(s * 0.088, 0.0, 0.0); c.rotation_degrees.z = -90.0 * s
	return h
# ---------------------------------------------------------------- thirty-one years, from one place
func _years() -> void:
	W.set_tod("night"); W.set_power(true); lights(["living", "hall", "back", "kitchen", "landing", "sewing", "nell", "parents", "spare", "porch", "study", "side"]); Snd.set_space("yard", true); Snd.bed("tape", -30.0); Snd.wind_max = 0.45; Snd.insects = 1.0; W.fog_mul = 0.5; W._apply(); var d: Node3D = W.things.dish[0].n; var dp: Vector3 = d.global_position
	hud.fade(0.0, 1.6); var a := secs("p04"); say("p04")   # up, past the dish and over the roof, until there is nothing but stars
	await shot(W.on(dp.x + 3.0, dp.z + 2.6, 0.45), W.on(dp.x - 5.6, dp.z + 13.0, 11.5), Vector3(0.4, 3.0, 2.0), Vector3(-0.4, 12.5, -12.0), a + 0.6, {"fov": 52.0, "fov2": 60.0, "sway": 0.3, "ease": "soft"})
	# the same corner of the yard, over and over. Count the people
	var b := secs("p05"); say("p05"); var eye: Vector3 = W.on(dp.x + 4.4, dp.z + 2.5, 1.15); var to := Vector3(1.6, 2.5, 3.0); var n := b / 4.6; var front: Vector3 = W.on(4.1, 12.6)
	var he := person("walt", "reach", W.on(dp.x + 0.75, dp.z + 0.75), 2.7, true); var she := person("ruth", "stand", W.on(1.9, 9.4), 0.9, true); var kid := person("boy", "stand_b", front, 0.9, true); kid.scale = Vector3.ONE * 0.66
	var who := [[he, she, kid], [he, she], [he], []]; var when := ["clear", "dusk", "day", "dawn"]
	for i in 4:
		for p in [he, she, kid]: p.visible = p in who[i]
		if i == 1: she.position = Vector3(3.6, 0.46, 4.9); act(she, "stand_b", 0.0)
		if i == 2: he.position = W.on(dp.x + 0.2, dp.z + 1.7); act(he, "stand", 0.0)
		W.set_tod(when[i]); W.fog_mul = [0.3, 0.7, 2.2, 2.6][i]; W._apply(); lights([] if i != 1 else ["living", "kitchen", "porch"]); W.turn_look(0, 0.25 * i); Snd.insects = 0.0; Snd.ui("switch", -12.0, 0.7)
		await shot(eye, eye + Vector3(0.05, 0.02, 0), to, to, n * [1.1, 1.0, 1.1, 1.4][i], {"fov": 47.0, "sway": 0.15, "ease": "lin"})
		if M.skip: return
	clear_()
	# and then it stops
	W.set_tod("night"); W.fog_mul = 0.45; W._apply(); var all := ["side", "spare", "parents", "study", "kitchen", "back", "sewing", "landing", "hall", "living", "porch", "nell"]; lights(all); Snd.insects = 1.0; W.turn_look(0, 0.0); var c := secs("p06"); var T := c + 5.4; say("p06"); var off := [0]
	sky("patch_dir", Vector3(-0.25, 0.62, -0.74)); await shot(W.on(5.3, 28.0, 1.5), W.on(4.7, 22.6, 1.6), Vector3(-0.3, 6.4, 0), Vector3(-0.2, 5.6, 0), T, {"fov": 50.0, "fov2": 44.0, "sway": 0.25, "each": func(t, _k):
		sky("patch_r", 1.9 * pow(clampf((t - c * 0.55) / 4.2, 0.0, 1.0), 1.6)); Snd.insects = 1.0 - smoothstep(c * 0.5, c * 0.9, t); Snd.wind_max = 0.45 * (1.0 - smoothstep(c * 0.7, c + 1.0, t))
		var want := clampi(int((t - c * 0.72) / 0.26), 0, 12); if want == 12 and t < T - 1.5: want = 11
		while off[0] < want: W.lamps[all[off[0]]].on = false; W._lamp(all[off[0]]); Snd.ui("switch", -9.0 - off[0] * 0.5, 0.8, "SFX"); off[0] += 1
		if want >= 11: Snd.hush_goal = 0.35})
	Snd.hush_goal = 0.0; Snd.hush = 0.0; Snd.bed("tape", -80.0); if not M.skip: Snd.ui("tape_click", -2.0)
	hud.black.color.a = 1.0; sky("patch_r", 0.0); await hold(1.1)
# ---------------------------------------------------------------- a quarter past two on a bright afternoon
func _wash() -> void:
	W.set_tod("clear"); W.set_power(false); lights([]); W.fog_mul = 1.0; W._apply(); W.quality_photo(true); Snd.set_space("yard", true); Snd.wind_max = 0.5; Snd.insects = 0.0; hud.post.material.set_shader_parameter("drain", 0.0); W.wind_hold = 0.34
	var l: Node3D = W.sheets[1]; var g: float = W.ground(l.position.x, l.position.z); var side := l.global_basis.z.normalized(); var away := -side if side.z > 0.0 else side; var ax := l.global_basis.x.normalized(); var mid := Vector3(l.position.x, g, l.position.z)
	var her := person("ruth", "reach", mid - away * 0.74 - ax * 0.20, atan2(away.x, away.z), true); var hum := Snd.loop_at("hum", her, 5.0, 26.0); var far_ := Node3D.new(); W.add_child(far_); far_.position = W.things.tree + Vector3(0, 1.0, 0); junk.append(far_); var echo: AudioStreamPlayer3D = null
	W.sun.look_at_from_position(Vector3(-0.36, 0.42, 0.84) * 50.0, Vector3.ZERO); W.sun.light_energy = 2.6; W.env.ambient_light_energy *= 0.6; var dark: Array = [];
	for o in W.get_node("house").find_children("*", "GeometryInstance3D", true, false): dark.append([o, o.cast_shadow, o.visible]); o.visible = o.visible and o.cast_shadow != GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY; o.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF   # the low sun would never get past the house
	hud.title("November 8, 2016", "2:14 in the afternoon", 2.2, 44); await hold(2.9); hud.fade(0.0, 1.6); var pl := Snd.ui("plane", -9.0, 1.0, "SFX"); var eye := mid + away * 4.3 + ax * 1.5 + Vector3(0, 1.02, 0); var aim := mid + Vector3(0, 1.28, 0) + ax * 0.1; var st := {"e": false, "w": false, "gone": false, "dead": false, "gust": false}; var plane := _plane_shadow(); var z0 := mid + Vector3(0, 13.0, 0)
	await shot(eye, eye - away * 1.5 - ax * 0.55, aim, aim + Vector3(0, -0.1, 0), 14.6, {"fov": 36.0, "fov2": 31.0, "sway": 0.5, "each": func(t, _k):
		if t > 5.2 and not st.dead: st.dead = true; if is_instance_valid(hum): hum.stop()
		if t > 5.2 and t < 5.6: act(her, "stand", 0.5)
		if t > 5.9 and not st.e: st.e = true   # she has stopped humming
		if t > 6.1 and echo == null: echo = Snd.loop_at("hum", far_, 3.0, 60.0); echo.pitch_scale = 0.97   # and the humming hasn't
		if t > 8.4 and not st.w: st.w = true; say("p07", her, 2.0)
		W.wind_hold = 0.34 * (1.0 - smoothstep(6.0, 8.2, t)) + 1.15 * smoothstep(12.0, 12.35, t) * (1.0 - smoothstep(13.3, 14.6, t)); Snd.wind_max = 0.5 * (1.0 - smoothstep(6.0, 8.0, t))
		var q: float = (t - 10.55) / 0.62; plane.visible = q > -0.4 and q < 1.4; plane.position = z0 + ax * lerpf(-13.0, 13.0, q) - W.sun.global_basis.z * -1.0 * 0.0
		if q > 0.5 and not st.gone: st.gone = true; her.visible = false; if echo: echo.stop()
		if t > 12.0 and not st.gust: st.gust = true; Snd.ui("cloth", -4.0, 0.7, "SFX")})
	for q in dark: q[0].cast_shadow = q[1]; q[0].visible = q[2]
	W.wind_hold = -1.0; if is_instance_valid(pl): create_tween().tween_property(pl, "volume_db", -60.0, 0.3)
	clear_()
func _plane_shadow() -> Node3D:   # you only ever see its shadow
	var n := Node3D.new(); W.add_child(n); junk.append(n); for q in [[Vector3(1.0, 0.5, 7.4), Vector3.ZERO], [Vector3(1.5, 0.15, 10.6), Vector3(0, 0, 0)], [Vector3(0.8, 0.15, 3.2), Vector3(-3.4, 0, 0)]]: var m := MeshInstance3D.new(); var b := BoxMesh.new(); b.size = Vector3(q[0].z, q[0].y, q[0].x) if q == [Vector3(1.0, 0.5, 7.4), Vector3.ZERO] else q[0]; m.mesh = b; m.position = q[1]; m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY; n.add_child(m)
	n.visible = false; return n
# ---------------------------------------------------------------- what he took from the air
func _picture() -> void:
	Snd.ui("shutter", 2.0); hud.post.material.set_shader_parameter("bleach", 0.9); create_tween().tween_method(func(x): hud.post.material.set_shader_parameter("bleach", x), 0.9, 0.0, 0.5); Snd.wind_max = 0.0
	var bg := ColorRect.new(); bg.color = Color("0a0908"); hud._full(bg, hud); hud.move_child(bg, 1); var im := TextureRect.new(); im.texture = W.ptex[0] if W.ptex.size() else null; im.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; im.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED; var s: Vector2 = hud.root.size; var h := s.y * 0.86; im.size = Vector2(h * 1.54, h); im.position = (s - im.size) / 2; im.pivot_offset = im.size * M.first_uv; bg.add_child(im)
	var t := 0.0; var T := 7.4; var sw := false
	while t < T and not M.skip:
		t += dt(); var k := clampf((t - 0.9) / (T - 1.2), 0.0, 1.0); k = k * k * k * (k * (6.0 * k - 15.0) + 10.0); im.scale = Vector2.ONE * lerpf(1.0, 7.5, k); if t > 3.6 and not sw: sw = true; Snd.hush_goal = 0.7; Snd.ui("swell", -4.0)
		await get_tree().process_frame
	Snd.hush_goal = 0.0; Snd.hush = 0.0; hud.black.color.a = 1.0; W.quality_photo(false); hud.post.material.set_shader_parameter("drain", 0.22); bg.queue_free(); await hold(1.3)
# ---------------------------------------------------------------- ten years later
func _home() -> void:
	W.set_tod("dusk"); W.fog_mul = 2.7; W._apply(); Snd.set_space("yard", true); Snd.wind_max = 0.8; Snd.insects = 0.3; W.things.suv.visible = false; var car := _car(); var hum := Snd.loop_at("car", car, 0.0, 16.0)
	var cv := Curve3D.new(); var ln: Array = W.lay.lane.duplicate(); ln.reverse(); for q in ln: if q[1] > 36.0 and q[1] < 172.0: cv.add_point(W.on(q[0], q[1], 0.02))   # down the real lane, as far as where you find it parked
	var L := cv.get_baked_length(); var drive := func(m: float) -> void:
		var p := cv.sample_baked(clampf(m, 0.0, L)); var q := cv.sample_baked(clampf(m + 1.5, 0.0, L)); car.position = p; if p.distance_to(q) > 0.1: car.look_at(q)
		car.reset_physics_interpolation()
	var total := secs("p08"); var tail := func(t: float) -> void: cam.fov = 50.0; cam.look_at_from_position(car.to_global(Vector3(1.9, 1.5, 7.2)) + Vector3(0, 0.03 * sin(t * 9.0), 0), car.to_global(Vector3(-0.3, 0.9, -6.0)))
	drive.call(6.0); cam.current = true; tail.call(0.0); hud.title("Ten years later", "", 1.6, 40); hud.fade(0.0, 2.4); await hold(0.2); say("p08", null, -2.0)
	# behind her, down the lane
	var t1 := total * 0.34; var v := 8.2; await shot(cam.position, cam.position, car.position, car.position, t1, {"fov": 50.0, "each": func(t, _k): drive.call(6.0 + v * t); tail.call(t)})
	if M.skip: return
	# from in among them
	var mid := cv.sample_baked(L * 0.60); var cr: Node3D = S.crowd; cr.setup(); cr.visible = true; cr.mode = "off"; var nrm := (cv.sample_baked(L * 0.62) - cv.sample_baked(L * 0.58)).normalized(); var out := Vector3(nrm.z, 0, -nrm.x); if out.x > 0.0: out = -out
	for i in 11: var q: Vector3 = mid + out * (7.0 + 2.1 * (i % 3) + 0.5 * sin(i * 3.1)) + nrm * ((i - 5) * 1.25 + 0.4 * sin(i * 1.7)); cr.place(i, q.x, q.z, atan2(-out.x, -out.z)); cr.pose(i, ["stand", "stand_b", "stand_c"][i % 3])
	var e2 := mid + out * 15.5; var t2 := total * 0.33; await shot(W.on(e2.x, e2.z, 1.25), W.on(e2.x, e2.z, 1.25) + nrm * 0.5, mid + Vector3(0, 1.1, 0) + nrm * -3.0, mid + Vector3(0, 1.1, 0) + nrm * 3.0, t2, {"fov": 44.0, "sway": 0.3, "ease": "lin", "each": func(t, _k): drive.call(L * 0.60 - 13.0 + 26.0 * t / t2)})
	cr.off(); if M.skip: return
	# from her old bedroom. Somebody is at the window, and watches her come
	var sh := person("ruth", "stand", Vector3(-3.98, 3.42, 4.62), 0.0); var t3 := maxf(3.6, total * 0.33 + 0.4); var end: Vector3 = cv.sample_baked(L)
	await shot(Vector3(-4.36, 4.74, 2.05), Vector3(-4.46, 4.72, 2.85), Vector3(-4.50, 4.50, 5.43), Vector3(-4.58, 4.52, 5.43), t3, {"fov": 52.0, "fov2": 40.0, "sway": 0.2, "each": func(_t, k): drive.call(L - lerpf(96.0, 47.0, k))})   # far off up the lane, over the spring house roof
	if M.skip: return
	# by the lane, near the house. They were here first
	await _supper(cv, L, drive, sh); if M.skip: return
	# the same view as all those years ago. The engine stops, and the lights go off. The power has been out for nine days
	W.fog_mul = 1.25; W._apply(); sh.position = Vector3(-4.92, 0.5, 4.62); act(sh, "stand_b", 0.0); drive.call(L); var b := lamp(Vector3(-4.75, 1.55, 2.1), Color(1.0, 0.72, 0.42), 2.4, 7.0, true); b.visible = false; var c := lamp(Vector3(-4.62, 1.75, 5.24), Color(0.78, 0.80, 0.86), 0.9, 1.7); c.visible = false; c.light_specular = 0.0; c.light_cull_mask = 1 << 10; for o in sh.find_children("*", "MeshInstance3D", true, false): o.layers = 1 | 1 << 10   # lights her and nothing else
	c.light_energy = 1.9; var st := [false, false, false]
	await shot(W.on(5.2, 27.0, 1.5), W.on(4.5, 21.9, 1.8), Vector3(-1.6, 3.6, 5.4), Vector3(-4.58, 2.12, 5.4), 7.4, {"fov": 38.0, "fov2": 9.0, "sway": 0.25, "each": func(t, _k):
		if t > 2.0 and not st[0]: st[0] = true; if is_instance_valid(hum): hum.stop()
		if st[0] and car.visible: Snd.at("switch", end, 0.0); car.visible = false; Snd.wind_max = 0.2
		if t > 4.3 and not st[1]: st[1] = true; Snd.at("switch", sh.position, 2.0, 60.0)
		if t > 5.9 and not st[2]: st[2] = true; sh.position = Vector3(-4.78, 0.5, 5.02); act(sh, "press", 0.0)   # while it was dark she came up to the glass
		b.visible = t > 4.3 and t < 5.7 or t > 6.3 and t < 6.9; c.visible = b.visible; c.position.z = 5.24 if t < 6.0 else 5.36; b.light_energy = 2.4 * (0.8 + 0.2 * sin(t * 31.0) * sin(t * 13.0))})
	Snd.at("car_door", end, 0.0, 60.0); hud.black.color.a = 1.0; await hold(1.5); if M.skip: return
	Snd.ui("boom", -2.0, 0.6); await hud.title("FERMI", "Where is everybody?", 3.2, 150)
## The birds have found something. Her headlights put them up, and she goes by without seeing what it is. Then the brake lights go over it.
func _supper(cv: Curve3D, L: float, drive: Callable, sh: Node3D) -> void:
	var B: Buzzards = W.homestead.buzz; var p: Vector3 = B.meal; sh.visible = false; B.visible = true; B.set_process(true); B.plan_t = 999.0; B.tick = 999.0; B.flushed = 0.0; B.dead.visible = true; B.dead.get_meta("stain").visible = true; var gone := [false, false]; var s0 := L - 46.0
	for v in B.birds: var a: float = v.i * 2.4; v.st = Buzzards.FEED if v.i < 6 else Buzzards.PERCH; v.f.visible = false; v.n.visible = v.i < 6; v.ph = v.i * 1.1; v.t = 2.0; v.n.position = W.on(p.x + cos(a) * (0.85 + 0.12 * v.i), p.z + sin(a) * (0.85 + 0.12 * v.i)); v.n.rotation_degrees.y = rad_to_deg(atan2(p.x - v.n.position.x, p.z - v.n.position.z)); v.n.reset_physics_interpolation()
	await shot(W.on(p.x + 0.9, p.z - 3.9, 0.42), W.on(p.x + 0.6, p.z - 3.3, 0.40), W.on(p.x - 0.2, p.z + 1.0, 0.5), W.on(p.x - 1.0, p.z + 3.0, 0.9), 4.6, {"fov": 46.0, "fov2": 50.0, "sway": 0.25, "each": func(t, _k):
		drive.call(s0 + 9.6 * t)
		if t > 2.3 and not gone[0]: gone[0] = true; B.flush("it"); for v in B.birds: v.air *= 0.5; v.v = Vector3(randf_range(-1.5, 1.5), 1.5, -2.2)})
	if M.skip: return
	var an_: AnimationPlayer = B.dead.find_children("*", "AnimationPlayer", true, false)[0]; var red := lamp(p + Vector3(-1.4, 0.9, -1.6), Color(1.0, 0.10, 0.05), 0.0, 4.6)
	await shot(W.on(p.x + 1.3, p.z + 3.1, 0.55), W.on(p.x + 1.0, p.z + 2.5, 0.50), W.on(p.x - 0.4, p.z - 0.8, 0.45), W.on(p.x - 0.1, p.z - 0.3, 0.35), 4.4, {"fov": 44.0, "fov2": 36.0, "sway": 0.2, "each": func(t, _k):
		drive.call(minf(L, L - 2.5 + 2.5 * minf(1.0, t))); red.light_energy = 2.6 * smoothstep(0.0, 0.5, t)
		if t > 2.3 and not gone[1]: gone[1] = true; an_.play("rise", 0.0); an_.speed_scale = 0.42; Snd.at("bone_3", p, 4.0, 30.0, 0.6); Snd.hush_goal = 0.3})
	an_.play("four", 0.0); an_.seek(0.4, true); an_.pause(); red.queue_free(); Snd.hush_goal = 0.0; for v in B.birds: v.st = Buzzards.PERCH
	B._sit("tree"); B.visible = false; sh.visible = true
func _car() -> Node3D:
	var car := Node3D.new(); W.add_child(car); junk.append(car); var ls := []
	for x in [-0.72, 0.72]:
		var l := SpotLight3D.new(); l.light_color = Color(1.0, 0.94, 0.82); l.light_energy = 12.0; l.spot_range = 42; l.spot_angle = 24; l.spot_attenuation = 0.8; l.light_volumetric_fog_energy = 3.0; l.shadow_enabled = x > 0 and Game.sets.quality > 0; l.position = Vector3(x, 0.72, -1.9); l.rotation_degrees.x = -4; car.add_child(l); ls.append(l)
		for q in [[-1.9, Color(1, 0.94, 0.8), 14.0, 0.085], [2.28, Color(1.0, 0.05, 0.02), 7.0, 0.06]]: var g := MeshInstance3D.new(); var sp := SphereMesh.new(); sp.radius = q[3]; sp.height = q[3] * 2.0; sp.radial_segments = 12; sp.rings = 6; g.mesh = sp; g.material_override = Mats.glow(q[1], q[2]); g.position = Vector3(x, 0.72 if q[0] < 0.0 else 0.92, q[0]); car.add_child(g); ls.append(g)
	var r := OmniLight3D.new(); r.light_color = Color(1.0, 0.10, 0.05); r.light_energy = 1.6; r.omni_range = 5.0; r.position = Vector3(0, 0.9, 2.7); car.add_child(r); ls.append(r)
	# the beams, where the fog catches them
	for x in [-0.72, 0.72]: var b := MeshInstance3D.new(); var c := CylinderMesh.new(); c.top_radius = 0.10; c.bottom_radius = 2.3; c.height = 12.0; c.radial_segments = 20; c.rings = 1; c.cap_top = false; c.cap_bottom = false; b.mesh = c; var sm := ShaderMaterial.new(); sm.shader = Shader.new(); sm.shader.code = "shader_type spatial; render_mode unshaded, blend_add, depth_draw_never, cull_disabled, fog_disabled, shadows_disabled; void fragment(){ float e=pow(abs(dot(normalize(NORMAL),normalize(VIEW))),2.2); ALBEDO=vec3(1.0,0.93,0.80)*0.085*e*pow(1.0-UV.y*2.0,1.6); if(UV.y>0.5) ALBEDO=vec3(0.0); }"; b.material_override = sm; b.position = Vector3(x, 0.50, -7.8); b.rotation_degrees.x = 90.0; car.add_child(b); ls.append(b)
	# and the glare, when they are pointing at you
	for x in [-0.72, 0.72]: var g := MeshInstance3D.new(); var q := QuadMesh.new(); q.size = Vector2(5.0, 5.0); g.mesh = q; var gm := ShaderMaterial.new(); gm.shader = Shader.new(); gm.shader.code = "shader_type spatial; render_mode unshaded, blend_add, depth_draw_never, cull_disabled, fog_disabled, shadows_disabled; varying float f; void vertex(){ vec3 v=normalize(CAMERA_POSITION_WORLD-MODEL_MATRIX[3].xyz); f=pow(clamp(dot(v,normalize((MODEL_MATRIX*vec4(0.0,0.0,-1.0,0.0)).xyz)),0.0,1.0),8.0); MODELVIEW_MATRIX=VIEW_MATRIX*mat4(INV_VIEW_MATRIX[0],INV_VIEW_MATRIX[1],INV_VIEW_MATRIX[2],MODEL_MATRIX[3]); } void fragment(){ float r=max(0.0,1.0-length(UV-0.5)*2.0); ALBEDO=vec3(1.0,0.92,0.78)*f*(0.34*pow(r,3.0)+2.2*pow(r,22.0)); }"; g.material_override = gm; g.position = Vector3(x, 0.72, -2.1); g.extra_cull_margin = 6.0; g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; car.add_child(g); ls.append(g)
	var body: Node3D = load("res://assets/props/suv.glb").instantiate(); car.add_child(body); body.rotation_degrees.y = M.SUV_YAW; car.set_meta("lights", ls); return car
