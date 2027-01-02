extends Node3D
## Chapter Five. The cottage, and then fifty-one minutes of an afternoon ten years ago, as Ruth.
## Nothing is ever seen. The sounds of the day go out one at a time, and she hums.
var S: Node
var W: Node
var P: Node
var Q: QuietRooms
var hum: AudioStreamPlayer       # hers, under her breath, the whole time
var hums := false
var echo: AudioStreamPlayer3D    # the other one
var echo_on := false
var bark_t := 4.0
var barks := false
var hidden_: Array = []
var held: Node3D
var job_b: StaticBody3D          # what there is to do next. The test presses this
var n := 0
var kept := []
var cellar_said := false
var nell_done := false
var over := false
var suns: Array = []     # what comes in at the windows
const PIE := Vector3(5.40, 0.18 + 0.715, -6.95)
func wait(s: float) -> void: await S.wait(s)
func goal(t: String) -> void: Game.objective.emit(t)
func yaw(a: Vector3, b: Vector3) -> float: return S.face(a, b)
func out(f: float, t: float) -> void: await Game.hud.fade(f, t)
## One thing to do with your hands. Waits until it has been done.
func job(p: Vector3, s: Vector3, prompt: String, y := 0.0) -> void:
	n += 1; var f := "job_%d" % n; Game.flags.erase(f); job_b = W.box_body(p, s); job_b.rotation.y = y; job_b.collision_layer = 6; job_b.set_meta("ruth", 1); W.act_on(job_b, prompt, func(): Game.set_flag(f)); await Game.until(f); if is_instance_valid(job_b): job_b.queue_free()
	job_b = null
func carry(node: Node3D, p: Vector3, r := Vector3.ZERO) -> void:
	if held: held.queue_free()
	held = node; if node == null: return
	P.cam.add_child(node); node.position = p; node.rotation_degrees = r
	for m in node.find_children("*", "MeshInstance3D", true, false): m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
func run() -> void:
	S = get_parent(); W = S.W; P = S.P; W.homestead.buzz.visible = false
	Q = QuietRooms.new(); W.add_child(Q); Q.build(W)
	await _lane(); await _inside(); await _light(); await _sink(); await _line(); await _house(); await _last(); await _back(); await _below()
# ---------------------------------------------------------------- the only light in the valley
func _lane() -> void:
	var hs: Node = W.homestead; W.set_tod("dawn"); W.set_power(false); Snd.set_space("yard", true); Snd.wind_max = 0.25; Snd.insects = 0.0; var p: Vector3 = hs.lawn(-1.9, 11.5, 0.05); var d: Vector3 = hs.c(-0.28, 1.2, 2.2); var cp := func(): P.put(p, yaw(p, d), 2.0)
	S.checkpoint(cp); cp.call(); P.freeze = false; P.light_on = false; Game.cine = false; Game.hud.show_game(true); await wait(0.8); await Snd.say("n501"); await out(0.0, 3.0); Game.hud.title("November 8", "Chapter Five", 2.6); await wait(2.4); await Snd.say("n502"); goal("Go to the light")
	while P.global_position.distance_to(d) > 3.4: await get_tree().physics_frame
	Snd.still = true; for i in 3: Snd.at("knock", d, 2.0, 20.0, 0.78); await wait(0.62)   # before you have touched it
	await wait(1.6); Snd.at("unlock", d, 2.0, 16.0, 0.8); await wait(0.7); Snd.at("door_open2", d, 0.0, 16.0, 0.7); await wait(0.6); await Snd.say("n503"); goal("Go in"); await job(d + Vector3(0, -0.2, 0) + (hs.cot.basis.z * 0.14), Vector3(1.0, 2.0, 0.2), "Push the door", hs.cot.basis.get_euler().y)
	Snd.at("door_open2", d, 0.0, 16.0, 0.8); Game.cine = true; await out(1.0, 0.7); await wait(0.9); Snd.at("door_close", d, 0.0, 16.0, 0.7); await wait(1.0)
# ---------------------------------------------------------------- a room with no sound in it
func _inside() -> void:
	var p := Q.at(0.0, 0.03, 2.1); var cp := func(): P.put(p, 0.0, 0.0); Snd.set_space("padded", true)
	S.checkpoint(cp); cp.call(); W.set_tod("deep"); Snd.still = true; Snd.gone.wind = 1.0; Snd.fear = 0.42; P.light_on = true; P.charge = maxf(P.charge, 0.5); P.freeze = false; Game.cine = false; await out(0.0, 2.2); await wait(2.6); await Snd.say("n504"); goal("Find out what he was doing in here"); _dents()
	while Q.to_local(P.global_position).z > -6.4: await get_tree().physics_frame
	S.checkpoint(func(): P.put(Q.at(0.0, 0.03, -6.6), 0.0); Snd.set_space("padded", true)); goal("Look at the pictures"); await wait(0.8); await Snd.say("n506"); var said := false
	while _farms() < 3: await wait(0.15)
	while Game.busy: await get_tree().process_frame
	await wait(0.5); if not said: said = true; await Snd.say("n507")
	await _between(); goal("There is one on the light box")
func _dents() -> void: await Game.until("dents"); await Snd.say("n505")
func _farms() -> int: return range(6).filter(func(i): return Game.flag("farm_%d" % i)).size()
## The red light goes, twice. The second time there is one more thing hanging on the line.
func _between() -> void:
	var f: Vector3 = -P.cam.global_basis.z; f.y = 0.0; var q: Vector3 = Q.to_local(P.global_position); var to := Vector3(0.0, 0, -6.9) if q.z < -8.3 else Vector3(0.0, 0, -9.35); var g: Node3D = load("res://scripts/crowd.gd").make("hunter"); Q.add_child(g); g.position = QuietRooms.O + to; var dv := q - to; g.rotation.y = atan2(dv.x, dv.z); g.visible = false; g.find_children("*", "AnimationPlayer", true, false)[0].play("stare", 0.0); g.reset_physics_interpolation(); f = f.normalized()
	var was: bool = P.light_on; P.light_on = false; Snd.at("switch", Q.safe.position, 0.0); Q.safe.visible = false; await wait(0.7); Q.safe.visible = true; await wait(1.3); Snd.at("switch", Q.safe.position, 0.0); Q.safe.visible = false; await wait(0.9); g.visible = true; Q.safe.visible = true; Snd.ui("hit_b", -5.0, 0.7, "SFX"); P.shake = 0.35; Snd.fear = 1.0; var t := 0.0
	while t < 2.4 and not (t > 0.9 and S.looking(g.global_position + Vector3(0, 1.5, 0), 0.9)): await get_tree().physics_frame; t += 0.0166 if not Game.test else 1.0
	await wait(0.35); Snd.at("switch", Q.safe.position, 0.0); Q.safe.visible = false; await wait(0.5); g.queue_free(); Q.safe.visible = true; P.light_on = was; await wait(0.8); Snd.fear = 0.42
# ---------------------------------------------------------------- the negative, and the day it was taken
var card: ColorRect
var im: TextureRect
func _card(neg: float) -> void:
	var hud: Node = Game.hud; card = ColorRect.new(); card.color = Color("0a0908"); hud._full(card, hud); hud.move_child(card, 1); im = TextureRect.new(); im.texture = W.ptex[0] if W.ptex.size() else null; im.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; im.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED; var s: Vector2 = hud.root.size; var h := s.y * 0.86; im.size = Vector2(h * 1.54, h); im.position = (s - im.size) / 2; im.pivot_offset = im.size * Vector2(W.things.get("first_uv", Vector2(0.7, 0.4)))
	var m := ShaderMaterial.new(); m.shader = Shader.new(); m.shader.code = "shader_type canvas_item; uniform float neg = 1.0; uniform float burn = 0.0; void fragment(){ vec3 c = texture(TEXTURE, UV).rgb; vec3 n = vec3(1.0-dot(c,vec3(0.3,0.55,0.15))*1.05)*vec3(1.0,0.80,0.62); COLOR = vec4(mix(c,n,neg)+vec3(1.0,0.95,0.85)*burn, 1.0); }"; im.material = m; m.set_shader_parameter("neg", neg); card.add_child(im)
func _uni(k: String, a: float, b: float, t: float) -> void: var tw := create_tween(); tw.tween_method(func(x): if is_instance_valid(im): im.material.set_shader_parameter(k, x), a, b, 0.02 if Game.test else t); await tw.finished
func _light() -> void:
	await job(Q.at(0.95, 0.90, -9.95), Vector3(0.56, 0.24, 0.5), "Look at the negative"); goal(""); Game.cine = true; P.freeze = true; Snd.fear = 0.0; await out(1.0, 0.4); _card(1.0); await out(0.0, 0.9); await wait(0.9); await Snd.say("n508"); await wait(0.7); hums = false; var far := Snd.ui("plane", -22.0, 1.0, "SFX"); _uni("neg", 1.0, 0.0, 3.0); await wait(2.4); _uni("burn", 0.0, 1.0, 2.2); await wait(2.3); if is_instance_valid(far): create_tween().tween_property(far, "volume_db", -70.0, 1.0)
	Game.hud.black.color = Color(1.0, 0.97, 0.9, 1.0); card.queue_free(); _then()
## Ten years earlier: nothing of his on the walls, and everything still makes a noise.
func _then() -> void:
	Game.ruth = true; kept = Game.inv.duplicate(); Game.inv.clear(); Game.inv_changed.emit(); P.light_on = false; hidden_.clear(); var away := [W.things.suv, W.things.photo, W.grey, W.homestead.buzz, W.things.sheets_line]
	for b in W.find_children("*", "StaticBody3D", true, false): if b.has_meta("prompt") and b.get_meta("prompt") is String and b.get_meta("prompt") == "Read": away.append(b)
	for x in away: if is_instance_valid(x): hidden_.append([x, x.visible]); x.visible = false
	W.things.sheets_line.collision_layer = 0
	W.grey.set_process(false); W.homestead.buzz.set_process(false); W.set_tod("clear"); W.cur.dir = Vector3(-0.25, 0.95, 0.75).rotated(Vector3.UP, deg_to_rad(48.0)); W.cur.le = 2.3; W._apply(); W.set_power(false); for k in W.lamps: W.lamps[k].on = false; W._lamp(k)
	for q in W.sheets: q.visible = false
	for k in Snd.gone: Snd.gone[k] = 0.0
	W.env.fog_height_density = 0.0
	for q in [[Vector3(5.95, 1.75, -8.3), 1.5, 5.5], [Vector3(4.6, 1.7, -5.2), 0.9, 5.0], [Vector3(-0.9, 2.1, -1.6), 0.8, 5.0], [Vector3(-1.3, 5.0, 1.6), 0.8, 5.0], [Vector3(3.6, 1.9, -1.0), 0.8, 5.0]]: var l := OmniLight3D.new(); l.light_color = Color(1.0, 0.84, 0.60); l.light_energy = q[1]; l.omni_range = q[2]; l.light_specular = 0.15; l.omni_attenuation = 0.8; W.add_child(l); l.position = q[0]; suns.append(l)
	Snd.still = false; Snd.wind_max = 0.55; Snd.hush_goal = 0.0; Snd.fear = 0.0; W.rear_mode = "open"; Game.hud.post.material.set_shader_parameter("drain", 0.0); if W.doors.cellar.is_open: W.doors.cellar.toggle(true, true, true)
	if W.doors.nell.is_open: W.doors.nell.toggle(true, true, true)
	W.doors.cellar.hook = _cellar; W.doors.nell.hook = _nell
	hum = AudioStreamPlayer.new(); hum.stream = Snd._load("loop/hum", true); hum.bus = "Hush"; hum.volume_db = -60.0; add_child(hum); if not Snd.mute: hum.play()
func _now() -> void:   # and back
	Game.ruth = false; Game.inv = kept; Game.inv_changed.emit(); for q in hidden_: if is_instance_valid(q[0]): q[0].visible = q[1]
	W.things.sheets_line.collision_layer = 2; W.grey.set_process(true); W.homestead.buzz.set_process(true); W.doors.cellar.hook = Callable(); W.doors.nell.hook = Callable(); for q in W.sheets: q.visible = true; q.position.y = q.get_meta("y0", q.position.y)
	W.env.fog_height_density = 0.035; for l in suns: l.queue_free()
	suns.clear(); W.wind_hold = -1.0; for k in Snd.gone: Snd.gone[k] = 0.0
	Game.hud.post.material.set_shader_parameter("drain", 0.22); hums = false; barks = false; if is_instance_valid(hum): hum.queue_free()
	if is_instance_valid(echo): echo.queue_free()
	carry(null, Vector3.ZERO); W.set_tod("deep")
func _process(dt: float) -> void:
	if not Game.ruth: return
	if is_instance_valid(hum): hum.volume_db = lerpf(hum.volume_db, -9.0 if hums and not P.holding and Snd.talking <= 0.0 else -60.0, 1.0 - exp(-dt * 6.0))
	if is_instance_valid(echo): echo.volume_db = lerpf(echo.volume_db, 7.0 if echo_on else -60.0, 1.0 - exp(-dt * 4.0))
	if barks:
		bark_t -= dt; if bark_t < 0.0: bark_t = randf_range(4.0, 8.0); Snd.at("bark", W.homestead.hole, 8.0, 90.0, 1.0)
# ---------------------------------------------------------------- 1:23
func _pie() -> Node3D:
	var r := Node3D.new(); var cyl := func(a: float, b: float, h: float, y: float, c: Color, ro: float, me := 0.0): var m := MeshInstance3D.new(); var g := CylinderMesh.new(); g.top_radius = a; g.bottom_radius = b; g.height = h; g.radial_segments = 28; m.mesh = g; m.material_override = Mats.plain(c, ro, me); r.add_child(m); m.position.y = y
	cyl.call(0.135, 0.10, 0.04, 0.02, Color(0.62, 0.63, 0.64), 0.35, 0.7); cyl.call(0.120, 0.120, 0.012, 0.040, Color(0.36, 0.07, 0.05), 0.35); for i in 5: for s in 2: var l := 2.0 * sqrt(maxf(0.0, 0.0144 - pow((i - 2) * 0.046, 2))); W.boxm(Vector3(l, 0.007, 0.022), Vector3(0, 0.050 + 0.004 * s, (i - 2) * 0.046) if s == 0 else Vector3((i - 2) * 0.046, 0.054, 0), Mats.plain(Color(0.80, 0.62, 0.38), 0.8), r, Vector3(0, 90.0 * s, 0))
	for i in 26: var a := TAU * i / 26.0; W.boxm(Vector3(0.026, 0.016, 0.020), Vector3(cos(a) * 0.126, 0.047, sin(a) * 0.126), Mats.plain(Color(0.80, 0.61, 0.37), 0.8), r, Vector3(0, -rad_to_deg(a), 0))
	return r
func _sink() -> void:
	var at_ := Vector3(5.95, 0.2, -8.28); var cp := func(): P.put(at_, 0.0, -6.0)
	S.checkpoint(cp); cp.call(); var pie := _pie(); W.add_child(pie); pie.position = PIE; var rad: Node3D = W.prop("vintage_radio_transceiver", Vector3(7.62, 0.18 + 0.918, -6.62), -78.0, {"s": 0.55, "dead": 1}); var mic := _mic(); hidden_.append([rad, false]); hidden_.append([mic, false]); var rl := Snd.loop_at("radio", rad, -16.0, 9.0); var fl := Snd.loop_at("fridge", W.things.fridge, -14.0, 7.0)
	P.freeze = false; Game.cine = false; barks = true; hums = true; Game.hud.show_game(true); Snd.set_space("room", true); await out(0.0, 2.6); Game.hud.black.color = Color(0, 0, 0, 0); Game.hud.title("November 8, 2016", "1:23 in the afternoon", 2.4, 60); await wait(3.4); await Snd.say("u01"); goal("1:23   Put the pie in the oven")
	await job(PIE + Vector3(0, 0.05, 0), Vector3(0.34, 0.18, 0.34), "Pick up the pie"); Snd.ui("pickup", -6.0, 1.0, "SFX"); pie.get_parent().remove_child(pie); carry(pie, Vector3(0.0, -0.30, -0.50), Vector3(14, 0, 0))
	await job(Vector3(4.84, 0.68, -8.74), Vector3(0.56, 1.0, 0.72), "Put it in"); carry(null, Vector3.ZERO); Snd.at("drawer", Vector3(4.84, 0.6, -8.6), 0.0, 14.0, 0.7); await wait(1.0); Snd.at("click", Vector3(4.84, 1.0, -8.6), 2.0)
	# he can hear her through the floor
	var d: Vector3 = W.doors.cellar.middle(); var th := Node3D.new(); W.add_child(th); th.position = Vector3(5.9, 0.25, -8.9); await wait(1.2); await Snd.say("w01", th, 7.0); await wait(0.4); await Snd.say("u02"); await wait(0.3); await Snd.say("w02", th, 7.0); await wait(0.4); await Snd.say("u03"); th.queue_free(); goal("1:31   Take the washing out to the line. The basket is by the back door"); var unused := d
	S.checkpoint(func(): P.put(Vector3(5.2, 0.2, -5.0), 90.0)); var bk: Node3D = load("res://assets/props/wicker_basket_01.glb").instantiate(); W.add_child(bk); bk.position = Vector3(3.72, 0.19, -5.35) if unused else Vector3.ZERO; bk.scale = Vector3.ONE * 1.35; _linen(bk)
	# the radio is in the middle of a sentence
	var say_ := Snd.at("voice/x01", rad.global_position + Vector3.UP * 0.1, 6.0, 14.0); Game.subtitle.emit("Radio", Game.lines.x01[1], 7.0); var ends := get_tree().create_timer(say_.stream.get_length() if say_ and not Game.test else 0.02, false)
	rl.volume_db = -60.0; await job(Vector3(3.72, 0.34, -5.35), Vector3(0.62, 0.42, 0.52), "Pick up the basket"); Snd.ui("cloth", -6.0, 1.0, "SFX"); bk.get_parent().remove_child(bk); carry(bk, Vector3(0.0, -0.47, -0.52), Vector3(8, 0, 0)); while ends.time_left > 0.0: await get_tree().process_frame
	rl.stop(); fl.stop(); Snd.at("click", rad.global_position, -2.0); await wait(1.4); await Snd.say("u04")
func _linen(b: Node3D) -> void: for i in 3: W.boxm(Vector3(0.30 - i * 0.03, 0.035, 0.22 - i * 0.02), Vector3(0.01 * i, 0.09 + i * 0.033, 0), W.fabric("hessian_230", [Color(0.90, 0.89, 0.85), Color(0.74, 0.80, 0.86), Color(0.92, 0.90, 0.84)][i], 2.0), b, Vector3(2 * i - 2, 5 * i, 3 - 2 * i))
func _mic() -> Node3D:   # on the windowsill over the sink, with a wire going down behind the curtain
	var b: StaticBody3D = W.box_body(Vector3(6.34, 1.34, -9.50), Vector3(0.14, 0.28, 0.16)); b.set_meta("ruth", 1); var m := MeshInstance3D.new(); var c := CylinderMesh.new(); c.top_radius = 0.021; c.bottom_radius = 0.015; c.height = 0.13; m.mesh = c; m.material_override = Mats.plain(Color(0.45, 0.46, 0.46), 0.3, 0.8); b.add_child(m); m.position = Vector3(0, -0.03, 0); m.rotation_degrees.x = 24.0; W.boxm(Vector3(0.07, 0.014, 0.07), Vector3(0, -0.118, 0), Mats.plain(Color(0.05, 0.05, 0.05), 0.5), b); W.boxm(Vector3(0.006, 0.5, 0.006), Vector3(0.05, -0.36, -0.02), Mats.plain(Color(0.03, 0.03, 0.03), 0.5), b)
	var l := MeshInstance3D.new(); var s := SphereMesh.new(); s.radius = 0.005; s.height = 0.010; l.mesh = s; l.material_override = Mats.glow(Color(1, 0.05, 0.02), 5.0); b.add_child(l); l.position = Vector3(0, -0.108, 0.036); W.act_on(b, "Microphone", func(): Game.set_flag("mic"); Game.toast.emit("One of Walt's. The little red light is on.")); return b
# ---------------------------------------------------------------- 1:31 to 1:52. Each thing she hangs up, something stops
func spot(i: int) -> Vector3: var q: Node3D = W.sheets[i]; return Vector3(q.position.x, q.get_meta("y0", q.position.y), q.position.z)
func hang(i: int) -> void:
	var q: Node3D = W.sheets[i]; if not q.has_meta("y0"): q.set_meta("y0", q.position.y)
	await job(spot(i) + Vector3(0, 0.25, 0), Vector3(1.1, 1.3, 0.7), "Hang a sheet", q.rotation.y); Snd.at("cloth", spot(i), 3.0, 14.0, 0.8); q.visible = true; q.position.y = spot(i).y + 0.5; var tw := create_tween(); tw.tween_property(q, "position:y", spot(i).y, 0.02 if Game.test else 0.6).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT); await tw.finished
func _line() -> void:
	goal("1:36   Hang the washing"); await hang(0)
	# the birds
	Snd.gone.day = 1.0; await wait(3.0); await Snd.say("u08"); bark_t = 0.3; S.checkpoint(func(): P.put(W.on(8.6, -17.6, 0.05), 180.0)); await wait(1.6); bark_t = 0.0; await wait(1.1); await Snd.say("u05"); barks = false; goal("1:42   Hang the washing"); await hang(1); await wait(1.6)
	await Snd.say("u06"); goal("1:46   See what's the matter with the dog"); var h: Vector3 = W.homestead.hole; var pen: Vector3 = W.homestead.stake
	while P.global_position.distance_to(pen) > 7.5: await get_tree().physics_frame
	Snd.at("chain", pen, 4.0, 30.0, 0.8); var tw := create_tween(); tw.tween_method(W.homestead.pull_chain, 0.0, 1.0, 0.03 if Game.test else 1.5).set_trans(Tween.TRANS_SINE); await tw.finished; await wait(1.3); await Snd.say("u07"); await wait(1.0)
	for i in 5: W.homestead.pull_chain(1.0 - 0.06 * float(i % 2)); Snd.at("chain", h, -4.0, 22.0, 1.2); await wait(0.28)
	await wait(1.5); var t2 := create_tween(); t2.tween_method(W.homestead.pull_chain, 1.0, 0.0, 0.03 if Game.test else 0.22); Snd.at("chain", pen, 2.0, 30.0, 1.1); await t2.finished; await wait(1.4); hums = false
	goal("1:52   Finish the washing"); S.checkpoint(func(): P.put(W.on(8.6, -17.6, 0.05), 180.0)); await hang(2); hums = true
	# and the wind. It doesn't die down. It stops
	Snd.still = true; Snd.gone.wind = 1.0; var s0: float = Snd.wind; var t3 := create_tween(); t3.tween_method(func(x): W.wind_hold = x, s0, 0.0, 0.03 if Game.test else 0.5); await t3.finished; await wait(2.2); await _shadow()
## The sun is behind the sheets. Yours is not the only shadow on them.
func _tall(i: int, off: float) -> Node3D:
	var q: Node3D = W.sheets[i]; var g: Node3D = load("res://scripts/crowd.gd").make("ruth"); W.add_child(g); var s := Vector3(W.sun.global_basis.z.x, 0, W.sun.global_basis.z.z).normalized(); g.position = W.on(q.position.x, q.position.z) + s * off; g.position.y = W.ground(q.position.x, q.position.z); g.rotation.y = atan2(-s.x, -s.z); g.scale = Vector3(1.0, 1.52, 1.0); g.find_children("*", "AnimationPlayer", true, false)[0].play("stand", 0.0); for m in g.find_children("*", "MeshInstance3D", true, false): m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
	g.reset_physics_interpolation(); return g
func _shadow() -> void:
	var g := _tall(1, 1.0); var b: Vector3 = W.sheets[1].position; var t := 0.0
	while not S.looking(b, 0.86) and t < 9.0: await get_tree().physics_frame; t += 0.0166 if not Game.test else 3.0
	await wait(0.9); await Snd.say("u09"); hums = false; await wait(1.5); var x0 := g.position; var tw := create_tween(); tw.tween_property(g, "position", x0 + W.sheets[1].global_basis.x.normalized() * 3.4, 0.03 if Game.test else 2.3); await tw.finished; g.queue_free(); await wait(0.9); goal("1:57   Go in and see where Nell is")
# ---------------------------------------------------------------- 1:57. The house
func _cellar() -> bool:
	if not Game.ruth: return false
	if not Game.flag("to_house") or cellar_said: Game.toast.emit("He's working."); return true
	_answering(); return true
func _answering() -> void:
	if cellar_said: return
	cellar_said = true; var d: Vector3 = W.doors.cellar.middle(); await wait(0.5); await Snd.say("u10"); await wait(1.2); if is_instance_valid(echo): echo_on = false
	var th := Node3D.new(); W.add_child(th); th.position = d + Vector3(0, -0.4, -0.5); await wait(1.0); Snd.at("creak_1", d, 0.0); await wait(0.8); await Snd.say("w03", th, 7.0); th.queue_free(); await wait(1.0); await Snd.say("u11"); await wait(3.0); Game.set_flag("answered")
func _nell() -> bool:
	if not Game.ruth: return false
	if nell_done or not Game.flag("answered"): Game.toast.emit("Her door's shut. Music, very small, on the other side."); return true
	nell_done = true; _at_her_door(); return true
func _at_her_door() -> void:
	var d: Vector3 = W.doors.nell.middle(); for i in 2: Snd.at("knock", d, -4.0, 14.0, 1.15); await wait(0.4)
	await wait(0.6); await Snd.say("u12"); await wait(2.6); await Snd.say("u13"); await wait(0.8); Game.set_flag("at_nell")
func _house() -> void:
	Game.set_flag("to_house"); S.checkpoint(func(): P.put(W.on(2.2, -6.0, 0.05), -90.0)); W.things.clock_tick.stream_paused = true; var d: Vector3 = W.doors.cellar.middle(); var dn: Node3D = Node3D.new(); W.add_child(dn); dn.position = d + Vector3(0, -0.5, -0.4); echo = Snd.loop_at("hum_radio", dn, -40.0, 9.0, "Hush"); echo_on = true; var tiny := Node3D.new(); W.add_child(tiny); tiny.position = W.doors.nell.middle(); var mus := Snd.loop_at("radio", tiny, -19.0, 3.0); mus.pitch_scale = 1.35
	while not (W.inside(P.global_position + Vector3(0, 0.6, 0)) and P.global_position.distance_to(d) < 3.3): await get_tree().physics_frame
	goal("1:59   That's you, humming. In the cellar"); var t := 0.0
	while not cellar_said: await get_tree().physics_frame; t += 0.0166; if P.global_position.distance_to(d) < 1.5 or Game.test and t > 0.5: _answering()
	await Game.until("answered"); goal("2:04   Nell's door"); S.checkpoint(func(): P.put(Vector3(-1.3, 0.52, -0.9), 180.0)); await Game.until("at_nell"); mus.stop(); tiny.queue_free(); if is_instance_valid(echo): echo.queue_free()
	dn.queue_free(); goal("2:08   One sheet left")
# ---------------------------------------------------------------- 2:08 to 2:14
func _last() -> void:
	S.checkpoint(func(): P.put(W.on(8.6, -17.6, 0.05), 180.0)); while P.global_position.y > 1.2: await get_tree().physics_frame
	Snd.gone.all = 1.0; await wait(2.2); await Snd.say("u14"); hums = true   # everything but her
	await hang(3); goal("2:12"); await wait(2.5); Game.toast.emit("Hold your breath."); var th := Node3D.new(); W.add_child(th); th.position = W.things.tree + Vector3(0, 1.4, 0); echo = Snd.loop_at("hum", th, -60.0, 60.0, "Hush"); echo.pitch_scale = 0.97; var k := 0.0; var late := 0.0
	while k < 1.5 and late < 26.0: await get_tree().physics_frame; var dt := get_physics_process_delta_time() * (40.0 if Game.test else 1.0); late += dt; echo_on = P.holding; k = k + dt if P.holding or Game.test else k
	hums = false; echo_on = true; await wait(1.6); await Snd.say("u15"); await wait(1.2); goal("")
	# it comes across the yard, and it only comes when she isn't looking at it
	for s in [W.on(2.0, 4.0 - 14.0, 1.4), W.on(4.4, -12.2, 1.4)]: await _unseen(th.position, 5.0); th.position = s; await wait(2.6)
	await Snd.say("p07"); var pl := Snd.ui("plane", -26.0, 1.0, "Hush"); if pl: create_tween().tween_property(pl, "volume_db", -3.0, 7.0)
	await _unseen(th.position, 4.0); th.reparent(P, false); th.position = Vector3(0, 1.5, 0.75); echo.unit_size = 1.4; await wait(3.4); var g := _tall(2, 0.9); var g2 := _tall(0, 0.9); await wait(2.4)
	# the shadow of the wing goes over, and there is only the washing
	Game.cine = true; P.freeze = true; Game.hud.show_game(false); await out(1.0, 0.10); echo_on = false; echo.stop(); g.queue_free(); g2.queue_free(); th.queue_free(); carry(null, Vector3.ZERO); var mid: Vector3 = (spot(1) + spot(2)) / 2.0; var ax: Vector3 = W.sheets[1].global_basis.x.normalized(); var nz := Vector3(-ax.z, 0, ax.x); if nz.z > 0.0: nz = -nz
	var bk: Node3D = load("res://assets/props/wicker_basket_01.glb").instantiate(); W.add_child(bk); bk.scale = Vector3.ONE * 1.35; bk.position = W.on(mid.x + nz.x * 1.5, mid.z + nz.z * 1.5, 0.0) + ax * 0.5; hidden_.append([bk, false]); var cam: Camera3D = S.get_parent().cam; cam.fov = 46.0; cam.look_at_from_position(W.on(mid.x + nz.x * 6.2, mid.z + nz.z * 6.2, 1.25) + ax * 0.9, mid + Vector3(0, -0.15, 0)); cam.current = true; await wait(0.5)
	Snd.gone.wind = 0.0; Snd.gone.all = 0.0; Snd.still = false; Snd.wind_max = 0.9; W.wind_hold = -1.0; await out(0.0, 0.10); await wait(4.2); Snd.ui("shutter", 2.0); if pl and is_instance_valid(pl): create_tween().tween_property(pl, "volume_db", -60.0, 0.6)
# ---------------------------------------------------------------- what was on it
func _back() -> void:
	_card(0.0); _uni("burn", 0.9, 0.0, 0.6); _now(); P.cam.current = true; Snd.gone.wind = 1.0; Snd.still = true; await wait(1.4); var tw := create_tween(); tw.tween_property(im, "scale", Vector2.ONE * 7.0, 0.05 if Game.test else 5.0).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT); await tw.finished; await Snd.say("n512"); _uni("neg", 0.0, 1.0, 1.2); await wait(1.4); await out(1.0, 0.5); card.queue_free()
	var p := Q.at(0.95, 0.03, -9.25); var cp := func(): P.put(p, 0.0, -24.0); Snd.set_space("padded", true)
	S.checkpoint(cp); cp.call(); P.light_on = true; await wait(0.8); await out(0.0, 1.8); await Snd.say("n509"); await wait(1.4); await Snd.say("n510"); await wait(1.8)
# ---------------------------------------------------------------- who was answering
func _below() -> void:
	var d := Q.at(0.0, 1.3, 3.8); Q.sit(true); Q.bulb.visible = true; Snd.fear = 0.6; for i in 3: Snd.at("knock", d, 9.0, 40.0, 0.8); await wait(0.62)
	await _turn_to(Q.at(0.0, 1.3, -5.0)); P.freeze = false; Game.cine = false; Game.hud.show_game(true); goal("Somebody is at the door")
	while Q.to_local(P.global_position).z < -5.2: await get_tree().physics_frame
	await wait(1.4); for i in 3: Snd.at("knock", d, 9.0, 40.0, 0.8); await wait(0.62)
	while Q.to_local(P.global_position).z < -2.2: await get_tree().physics_frame
	await wait(0.5); await Snd.say("n101"); await wait(1.5); Snd.at("switch", Q.bulb.position, 0.0); Q.bulb.visible = false; var was: bool = P.light_on; P.light_on = false; await wait(0.9); Q.sit(false); P.light_on = was; Q.bulb.visible = true; Snd.ui("hit_b", -9.0, 0.6, "SFX"); Snd.at("chair", Q.at(0, 0.4, 3.0), 2.0); await wait(2.6)
	for i in 3: Snd.at("knock", Q.at(-1.6, -1.6, -3.2), 8.0, 30.0, 0.62); await wait(0.7)
	await wait(0.9); await Snd.say("n511"); await wait(0.8); Q.open_down(); await wait(2.0); var th := Node3D.new(); Q.add_child(th); th.position = Q.at(-3.6, -2.0, -3.17); var u := Snd.loop_at("hum_far", th, 7.0, 16.0, "Hush"); goal("Go down"); S.checkpoint(func(): P.put(Q.at(0.0, 0.03, -1.6), 0.0))
	while P.global_position.y > QuietRooms.O.y - 1.15: await get_tree().physics_frame
	goal(""); Game.cine = true; P.freeze = true; await out(1.0, 1.6); await wait(2.4); u.stop(); th.queue_free(); Snd.gone.wind = 0.0; Snd.still = false; Snd.fear = 0.0; Q.queue_free(); over = true
func _turn_to(p: Vector3) -> void: var y := yaw(P.global_position, p); await S._turn(P.yaw + wrapf(y - P.yaw, -180.0, 180.0), 1.0)
func _unseen(p: Vector3, most: float) -> void:
	var t := 0.0; while S.looking(p, 0.75) and t < most: await get_tree().physics_frame; t += 0.0166 if not Game.test else 1.0
