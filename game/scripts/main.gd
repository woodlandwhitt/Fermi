extends Node3D
## Boot, title screen, the opening film, free roam and credits.
var W: Node3D
var P: Node
var S: Node
var hud: CanvasLayer
var cam: Camera3D
var ov: CanvasLayer
var menu: Control
var free_roam := false
var roam_entities := false
const PCAM := Vector3(-145.0, 92.0, 177.0)   # where the plane was on November 8, worked out from the photograph
const SUV_YAW := -90.0
const PLOOK := Vector3(3.0, 0.0, 10.5)
var first_uv := Vector2(0.7, 0.4)
var load_l: Label
var bar: ColorRect
var skip := false
var cam_t := 0.0
var menu_cam := false
static var again := ""
func _ready() -> void:
	hud = load("res://scripts/hud.gd").new(); add_child(hud); ov = CanvasLayer.new(); ov.layer = 8; add_child(ov); cam = Camera3D.new(); add_child(cam); cam.current = true; cam.fov = 55; cam.far = 600; cam.position = Vector3(0, 300, 0)
	load_l = hud._label(26, "ui", ov); hud._wide(load_l, 0.5, 20.0, 40); bar = ColorRect.new(); bar.color = Color("c9b27c"); ov.add_child(bar); bar.anchor_left = 0.5; bar.anchor_right = 0.5; bar.anchor_top = 0.5; bar.anchor_bottom = 0.5; bar.offset_top = 0; bar.offset_bottom = 2
	await get_tree().process_frame
	W = load("res://scripts/world.gd").new(); add_child(W)
	await W.build(func(k: float, t: String): load_l.text = t; bar.offset_left = -200 * k; bar.offset_right = 200 * k; await get_tree().process_frame; await get_tree().process_frame)
	P = load("res://scripts/player.gd").new(); add_child(P); P.cam.current = false; cam.current = true; P.put(W.at(13.5, 29.5, 0.05), -22); P.freeze = true; S = load("res://scripts/story.gd").new(); add_child(S); S.setup()
	load_l.text = "Developing the photograph"; await _photos(); load_l.visible = false; bar.visible = false
	if Game.test: return
	if OS.get_cmdline_user_args().size() > 0 and ResourceLoader.exists("res://tests/drive.gd"): add_child(load("res://tests/drive.gd").new()); return
	if again == "": await _logo()
	to_menu()
## Four aerial pictures of the farm on a clear afternoon. The figure is nearer in each one.
func _photos() -> void:
	if DisplayServer.get_name() == "headless":
		for i in 4: W.ptex.append(ImageTexture.create_from_image(Image.create(8, 8, false, Image.FORMAT_RGB8)))
		W.set_photo(0); return
	var sv := SubViewport.new(); sv.size = Vector2i(1280, 832) if Game.touch else Vector2i(1600, 1040); sv.render_target_update_mode = SubViewport.UPDATE_DISABLED; sv.msaa_3d = Viewport.MSAA_4X; add_child(sv); var c := Camera3D.new(); sv.add_child(c); sv.world_3d = get_world_3d(); c.fov = 17.3; c.near = 5.0; c.far = 900; c.look_at_from_position(PCAM, PLOOK); c.current = true
	var l := Label.new(); l.text = "November 8, 2016"; l.add_theme_font_override("font", load("res://assets/fonts/title.ttf")); l.add_theme_font_size_override("font_size", 38); l.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.8)); l.add_theme_constant_override("outline_size", 5); sv.add_child(l); l.position = Vector2(sv.size.x * 0.375, sv.size.y * 0.933); W.set_tod("clear"); var f: Node3D = load("res://scripts/crowd.gd").make("ruth"); W.add_child(f); var a: AnimationPlayer = f.find_children("*", "AnimationPlayer", true, false)[0]; var spots := [[W.at(44, 27), "stand"], [W.at(26, 18), "stand"], [W.on(3.0, 15.5), "stand_b"], [Vector3(-0.9, 0.48, 5.1), "stare"]]; W.fog.visible = false; W.quality_photo(true); for q in W.sheets: q.visible = true
	sv.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	for i in 14: await get_tree().process_frame
	for i in 4:
		f.position = spots[i][0]; f.rotation.y = atan2(PCAM.x - f.position.x, PCAM.z - f.position.z); a.play(spots[i][1]); if i == 0: first_uv = c.unproject_position(f.position + Vector3(0, 1.0, 0)) / Vector2(sv.size);
		f.reset_physics_interpolation(); sv.render_target_update_mode = SubViewport.UPDATE_ONCE; await get_tree().process_frame; await RenderingServer.frame_post_draw; await get_tree().process_frame; await RenderingServer.frame_post_draw
		var im := sv.get_texture().get_image(); if im: _age(im); im.generate_mipmaps(); W.ptex.append(ImageTexture.create_from_image(im))
	W.quality_photo(false); f.queue_free()
	# and the last thing the drone saw
	var hv: Vector3 = W.homestead.hover; var hs: Node3D = S.hush; var hp: Vector3 = W.on(-9.3, 27.4); W.set_tod("dusk"); W.homestead.drone.visible = false; c.fov = 58; c.near = 0.1; c.look_at_from_position(hv, hp + Vector3(-0.5, 1.0, 0)); hs.visible = true; hs.position = hp; hs.rotation.y = atan2(hv.x - hp.x, hv.z - hp.z); hs.an.play("idle_out", 0.0); hs.an.seek(1.0, true); hs.reset_physics_interpolation(); l.text = "REC  17:41:08      ALT 2.7 m      NO SIGNAL"; l.add_theme_font_override("font", load("res://assets/fonts/ui.ttf")); l.add_theme_font_size_override("font_size", 30); l.position = Vector2(sv.size.x * 0.04, sv.size.y * 0.04)
	for i in 3: sv.render_target_update_mode = SubViewport.UPDATE_ONCE; await get_tree().process_frame; await RenderingServer.frame_post_draw
	var dg := sv.get_texture().get_image(); if dg: dg.convert(Image.FORMAT_RGB8); _signal_lost(dg); dg.generate_mipmaps(); W.things.drone_tex = ImageTexture.create_from_image(dg)
	hs.visible = false; W.homestead.drone.visible = true; sv.queue_free(); W.set_photo(0)
func _signal_lost(im: Image) -> void:   # a bad radio link: few pixels, little light, some of it in the wrong place
	var w := im.get_width(); var h := im.get_height(); im.adjust_bcs(1.12, 1.2, 0.25); im.resize(w / 4, h / 4, Image.INTERPOLATE_BILINEAR); var r := RandomNumberGenerator.new(); r.seed = 351; var src := im.duplicate() as Image; var W4 := im.get_width(); var H4 := im.get_height()
	for i in 9: var y := r.randi_range(int(H4 * 0.12), H4 - 9); var k := r.randi_range(2, 7); var sh := r.randi_range(3, 22); im.blit_rect(src, Rect2i(0, y, W4 - sh, k), Vector2i(sh, y))
	for y in range(0, H4, 2): for x in range(0, W4, 1): var c := im.get_pixel(x, y); im.set_pixel(x, y, c.darkened(0.16 + r.randf() * 0.14))
	im.resize(w, h, Image.INTERPOLATE_NEAREST)
func _age(im: Image) -> void: im.convert(Image.FORMAT_RGB8); im.adjust_bcs(1.02, 1.18, 1.12)
func _logo() -> void:
	hud.black.color.a = 1.0; Snd.wind_max = 0.4; await hud.title("WhitCo Productions", "", 1.4, 46)
var tl: SpotLight3D
var tl_t := 7.0
var tl_i := 0
func _title_light(dt: float) -> void:   # somebody's flashlight, and somebody else
	if tl == null: tl = SpotLight3D.new(); W.add_child(tl); tl.light_color = Color(1.0, 0.92, 0.79); tl.spot_range = 34; tl.spot_angle = 30; tl.spot_angle_attenuation = 0.6; tl.light_projector = Mats.tex("lens.png"); tl.shadow_enabled = true
	tl_t -= dt; var q := cam_t; tl.look_at_from_position(Vector3(1.8, 0.8, 14.5), Vector3(-1.3 + sin(q * 0.23) * 1.7, 2.9 + sin(q * 0.31) * 0.6, 4)); tl.light_energy = 30.0 * (0.0 if tl_t < 0.0 and tl_t > -0.42 else (randf_range(0.1, 0.8) if tl_t < 0.5 else 1.0))
	if tl_t < -0.42: tl_t = randf_range(6.0, 13.0); tl_i = (tl_i + 1) % 6; var c: Node = S.crowd; var L: Array = [[2.6, 11.0, 0.15, "stand_b"], [1.0, 13.4, 0.1, "stand_c"], [-0.2, 16.2, 0.12, "stare"], [-3.0, 9.0, 0.0, "stand"], [2.2, 18.6, 0.05, "stare"], [40, 40, 0.0, "stand"]][tl_i]; c.place(0, L[0], L[1], L[2]); c.pose(0, L[3]); Snd.at("switch", Vector3(2, 1.4, 14), -10.0)
var slow_t := 0.0
func _ease(dt: float) -> void:   # a phone that cannot keep up gets lighter graphics by itself
	if Game.cine or Game.busy or Game.player == null or P == null or P.freeze: slow_t = 0.0; return
	slow_t = slow_t + dt if Engine.get_frames_per_second() < 24.0 else maxf(0.0, slow_t - dt * 2.0)
	if slow_t > 6.0 and Game.sets.quality > 0: slow_t = -10.0; Game.sets.quality -= 1; W.quality(); Game.toast.emit("Graphics lowered to keep it smooth. You can change it in Settings.")
func _process(dt: float) -> void:
	if Game.touch and not Game.test: _ease(dt)
	if menu_cam: _title_light(dt)
	if menu_cam: cam_t += dt; var a := sin(cam_t * 0.05) * 1.3; cam.look_at_from_position(Vector3(2.2 + a, 0.95 + sin(cam_t * 0.09) * 0.2, 20.2), Vector3(-3.4 + a * 0.4, 3.7, 0)); cam.rotation.z = sin(cam_t * 0.21) * 0.004
func to_title() -> void: again = "menu"; get_tree().paused = false; Game.flags.clear(); Game.inv.clear(); Game.batteries = 1; Game.busy = false; Game.cine = false; Game.player = null; Snd.shut_up(); Snd.hush = 0; Snd.hush_goal = 0; Snd.fear = 0; Snd.still = false; Snd.bed("murmur", -80); get_tree().reload_current_scene()
func retry() -> void: await hud.fade(1.0, 0.4); S.respawn()
# ---------------------------------------------------------------- title screen
func to_menu() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE; hud.show_game(false); Game.cine = true; W.set_tod("night"); W.set_power(true); for k in W.lamps: W.lamps[k].on = k == "nell"; W._lamp(k)
	W.fog_mul = 0.8; W._apply(); S.crowd.setup(); S.crowd.visible = true; S.crowd.place(0, 2.6, 11.0, 0.15); S.crowd.pose(0, "stand_b"); cam.current = true; cam.fov = 50; menu_cam = true; Snd.wind_max = 0.7; Snd.set_space("yard", true); Snd.bed("drone_a", -20.0); hud.fade(0.0, 3.0)
	menu = Control.new(); menu.theme = hud.ui; hud._full(menu, ov); var g := TextureRect.new(); var gt := GradientTexture2D.new(); var gr := Gradient.new(); gr.set_color(0, Color(0, 0, 0, 0.82)); gr.set_color(1, Color(0, 0, 0, 0.0)); gt.gradient = gr; gt.fill_to = Vector2(0.62, 0); g.texture = gt; g.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; hud._full(g, menu)
	var t: Label = hud._label(128, "title", menu); t.text = "FERMI"; t.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT; t.position = Vector2(92, 80); t.size = Vector2(900, 150); var s: Label = hud._label(25, "ui", menu); s.text = "Where is everybody?"; s.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT; s.position = Vector2(100, 226); s.size = Vector2(700, 40); s.modulate.a = 0.7
	var v := VBoxContainer.new(); v.position = Vector2(84, 316); v.size = Vector2(380, 480); menu.add_child(v); _items(v); var h: Label = hud._label(17, "ui", menu); h.text = "%s   Best with headphones, in the dark." % Game.VERSION; h.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT; hud._at(h, 0.0, 1.0, 100, -54); h.offset_right = 700; h.offset_bottom = -24; h.modulate.a = 0.45
func _items(v: VBoxContainer) -> void:
	for c in v.get_children(): c.queue_free()
	var d := Game.load_game(); var L := []; if not d.is_empty(): L.append(["Continue", func(): start(int(d.chapter), d)])
	L += [["New game", func(): start(0)], ["Chapters", func(): _chapters(v)], ["Walk the farm", func(): _roam(v)], ["Settings", func(): hud.settings(v, func(): _items(v))], ["Credits", func(): _credits(v)]]; if not Game.touch: L.append(["Quit", func(): get_tree().quit()])
	for q in L: var b := Button.new(); b.text = q[0]; b.alignment = HORIZONTAL_ALIGNMENT_LEFT; b.add_theme_font_size_override("font_size", 27); b.pressed.connect(func(): Snd.ui("click", -8.0); q[1].call()); v.add_child(b); if q == L[0]: b.grab_focus.call_deferred()
func _chapters(v: VBoxContainer) -> void:
	for c in v.get_children(): c.queue_free()
	for q in [["Prologue: Where Is Everybody", 0], ["One: The Ninth Day", 1], ["Two: Noise Floor", 2], ["Three: Everybody", 3]]: var b := Button.new(); b.text = q[0]; b.alignment = HORIZONTAL_ALIGNMENT_LEFT; v.add_child(b); b.pressed.connect(func(): start(q[1]))
	var l := Label.new(); l.text = "Four to Seven are written.\nThey are not built yet."; l.modulate.a = 0.5; v.add_child(l); var k := Button.new(); k.text = "Back"; k.alignment = HORIZONTAL_ALIGNMENT_LEFT; v.add_child(k); k.pressed.connect(func(): _items(v)); v.get_child(-1).grab_focus.call_deferred()
func _roam(v: VBoxContainer) -> void:
	for c in v.get_children(): c.queue_free()
	for q in [["Clear afternoon", "clear"], ["Foggy morning", "day"], ["Dusk", "dusk"], ["Night", "night"], ["Deep night", "deep"]]: var b := Button.new(); b.text = q[0]; b.alignment = HORIZONTAL_ALIGNMENT_LEFT; v.add_child(b); b.pressed.connect(func(): walk(q[1]))
	var c := CheckButton.new(); c.text = "With entities"; c.button_pressed = roam_entities; c.toggled.connect(func(x): roam_entities = x); v.add_child(c); var k := Button.new(); k.text = "Back"; k.alignment = HORIZONTAL_ALIGNMENT_LEFT; v.add_child(k); k.pressed.connect(func(): _items(v))
func _credits(v: VBoxContainer) -> void:
	for c in v.get_children(): c.queue_free()
	var l := Label.new(); l.text = "A WhitCo Productions game.\n\nMade in Godot. Voices performed with Chatterbox and Kokoro from Hugging Face. People built on MakeHuman. Textures and props from Poly Haven. Field recordings from Freesound.\n\nWild turkey scan: Moore Laboratory of Zoology. Deer skull scan: RISD Nature Lab. The cat is built on Fripouille, by guillaume.bolis.\n\nOther models, CC BY 4.0: ABBAS14, adjective.george, cmp_innovation_studio, FrodoUndead, gozdemrl, hippostance, josebalta, Kenetics, OliverTriplett, sergeilihandristov, sixpence, TomasKiniulis, wolkoed, zachiar. Full list in CREDITS.md."; l.autowrap_mode = TextServer.AUTOWRAP_WORD; l.custom_minimum_size.x = 460; l.add_theme_font_size_override("font_size", 17); v.add_child(l); var k := Button.new(); k.text = "Back"; k.alignment = HORIZONTAL_ALIGNMENT_LEFT; v.add_child(k); k.pressed.connect(func(): _items(v)); k.grab_focus.call_deferred()
func _leave_menu() -> void:
	await hud.fade(1.0, 0.9); if menu: menu.queue_free(); menu = null
	menu_cam = false; if tl: tl.queue_free(); tl = null
	S.crowd.off(); W.fog_mul = 1.0; W._apply(); W.set_power(false); for k in W.lamps: W.lamps[k].on = false
	Snd.bed("drone_a", -80.0); Game.flags.clear(); Game.inv.clear(); Game.batteries = 1; Game.tilts = 0; if not Game.touch and not Game.test: Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
func start(ch: int, d := {}) -> void:
	await _leave_menu(); if d.has("inv"): for i in d.inv: if Game.ITEMS.has(i): Game.inv.append(i)
	if ch == 0: await intro(); ch = 1
	P.cam.current = true; P.freeze = false; S.begin(ch)
func walk(t: String) -> void:
	await _leave_menu(); free_roam = true; W.set_tod(t); W.set_power(true); for k in ["hall", "kitchen", "living", "landing"]: W.lamps[k].on = t in ["night", "deep", "dusk"]; W._lamp(k)
	for i in ["flashlight", "crank", "housekey", "cellarkey"]: Game.inv.append(i)
	for f in ["gate_ok", "said_f07"]: Game.flags[f] = true
	W.unbolt(); for k in W.doors: if W.doors[k].lock != "" and not k in ["porch", "stable2"]: W.doors[k].lock = ""
	Game.batteries = 6; P.cam.current = true; P.freeze = false; P.put(W.at(13.5, 29.5, 0.05), -22.0); Game.cine = false; hud.show_game(true); S.checkpoint(func(): P.put(W.at(13.5, 29.5, 0.05), -22.0); set_roam_entities(roam_entities)); set_roam_entities(roam_entities); if not roam_entities: S.flock.wander(W.on(4, 14))
	hud.fade(0.0, 2.0); Game.objective.emit("The farm. Pause to change the hour and the fog")
func set_roam_entities(v: bool) -> void:
	roam_entities = v; S.hush.stop(); S.crowd.off(); S.rafter.stop(); S.upright.stop()
	if v: S.crowd.setup(); S._place_field(); S.crowd.mode = "near"; S.crowd.min_d = 0.8; S.crowd.speed = 0.7; S.hush.start(W.at(-6, 21), "yard"); S.rafter.start(); S.upright.show_at(W.at(-33.5, 27))
	S.flock.scatter(W.on(4, 14))
# ---------------------------------------------------------------- the opening film
func _unhandled_input(e: InputEvent) -> void:
	if (e.is_action_pressed("use") or e.is_action_pressed("pause") or (e is InputEventScreenTouch and e.pressed)) and Game.cine and menu == null and not skip and Game.chapter == 0: skip_ask()
var ask := 0.0
func skip_ask() -> void:
	if Time.get_ticks_msec() * 0.001 - ask < 2.5: skip = true; Snd.shut_up()
	else: ask = Time.get_ticks_msec() * 0.001; Game.toast.emit("Again to skip"); hud.tst.visible = true
func _w(s: float) -> void:
	var t := 0.0; while t < s and not skip: await get_tree().process_frame; t += get_process_delta_time() if not Game.test else 99.0
func _line(id: String) -> void: if not skip: await Snd.say(id)
func intro() -> void:
	Game.chapter = 0; Game.cine = true; skip = false; hud.black.color.a = 1.0; Snd.wind_max = 0.0; Snd.insects = 0.0; Snd.set_space("closet", true); Snd.bed("tape", -26.0); var st := ColorRect.new(); var m := ShaderMaterial.new(); m.shader = load("res://shaders/stars.gdshader"); st.material = m; hud._full(st, hud); hud.move_child(st, 1); m.set_shader_parameter("aspect", hud.root.size.x / hud.root.size.y); var clock := {"t": 0.0}; var tk := create_tween().set_loops(); tk.tween_callback(func(): clock.t += 0.016; m.set_shader_parameter("t", clock.t)).set_delay(0.016)
	hud.tst.visible = true; hud.sub.visible = true; await _w(1.6); Snd.ui("tape_click", -6.0); await _w(1.0); hud.fade(0.0, 5.0); await _line("p01"); await _line("p02"); await _w(0.9); await _line("p03"); await _w(1.6); await _line("p04"); await _w(0.8)
	m.set_shader_parameter("rad", 0.001); var tw := create_tween().set_parallel(true); tw.tween_method(func(x): m.set_shader_parameter("rad", x), 0.001, 0.17, 5.0).set_trans(Tween.TRANS_SINE); tw.tween_method(func(x): m.set_shader_parameter("hole", x), Vector2(0.18, 0.36), Vector2(0.60, 0.52), 16.0).set_trans(Tween.TRANS_SINE); await _line("p05"); await _w(1.0); var t3 := create_tween(); t3.tween_interval(1.4); t3.tween_method(func(x): m.set_shader_parameter("rad", x), 0.17, 1.6, 5.2).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_IN); await _line("p06"); await _w(3.4); Snd.bed("tape", -80.0); Snd.ui("tape_click", -2.0); await hud.fade(1.0, 0.1); tk.kill(); st.queue_free()
	if not skip: await _plane()
	if not skip: await _lane()
	Snd.shut_up(); hud.fade(1.0, 0.2); if skip: await get_tree().create_timer(0.3).timeout
	Snd.wind_max = 1.0; Snd.insects = 0.85; W.things.terrain.set_shader_parameter("tint", Color.WHITE)
func _plane() -> void:   # a bright afternoon, ten years ago
	W.set_tod("clear"); W.fog_mul = 1.0; W._apply(); Snd.set_space("yard", true); Snd.wind_max = 0.45; cam.current = true; cam.fov = 22; W.quality_photo(true); hud.post.material.set_shader_parameter("drain", 0.0); var r: Node3D = load("res://scripts/crowd.gd").make("ruth"); W.add_child(r); r.position = W.on(14.0, -2.6); r.rotation.y = 2.6; var a: AnimationPlayer = r.find_children("*", "AnimationPlayer", true, false)[0]; a.play("reach"); var f: Node3D = load("res://scripts/crowd.gd").make("hunter"); W.add_child(f); f.position = W.at(30, 24); f.rotation.y = -2.0; f.find_children("*", "AnimationPlayer", true, false)[0].play("stand")
	await _w(0.8); hud.title("November 8, 2016", "2:14 in the afternoon", 2.6, 44); var pl := Snd.ui("plane", 0.0, 1.0, "SFX"); hud.fade(0.0, 1.8); var T := 13.0; var t := 0.0
	while t < T and not skip:
		t += get_process_delta_time() if not Game.test else 99.0; var k := t / T; var an := lerpf(0.62, -0.727, k); var rad := lerpf(300.0, 222.6, smoothstep(0, 1, k)); var p := PLOOK + Vector3(sin(an) * rad, lerpf(118.0, 92.0, k), cos(an) * rad); cam.look_at_from_position(p + Vector3(sin(t * 7.0), cos(t * 5.3), 0) * 0.08, PLOOK); cam.rotation.z += lerpf(-0.16, -0.02, k) + sin(t * 1.7) * 0.006; await get_tree().process_frame
	cam.fov = 17.3; Snd.ui("shutter", 2.0); hud.post.material.set_shader_parameter("bleach", 0.9); create_tween().tween_method(func(x): hud.post.material.set_shader_parameter("bleach", x), 0.9, 0.0, 0.5); if is_instance_valid(pl): create_tween().tween_property(pl, "volume_db", -60.0, 0.25)
	# the picture he took
	Snd.wind_max = 0.0; var bg := ColorRect.new(); bg.color = Color("0a0908"); hud._full(bg, hud); hud.move_child(bg, 1); var im := TextureRect.new(); im.texture = W.ptex[0] if W.ptex.size() else null; im.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; im.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED; var s: Vector2 = hud.root.size; var h := s.y * 0.86; im.size = Vector2(h * 1.54, h); im.position = (s - im.size) / 2; im.pivot_offset = im.size * first_uv; bg.add_child(im); create_tween().tween_property(im, "scale", Vector2.ONE * 6.0, 9.5).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN_OUT); await _w(6.0); Snd.hush_goal = 0.7; Snd.ui("swell", -4.0); await _w(3.6); Snd.hush_goal = 0.0; Snd.hush = 0.0; await hud.fade(1.0, 0.04); W.quality_photo(false); hud.post.material.set_shader_parameter("drain", 0.22); bg.queue_free(); r.queue_free(); f.queue_free()
func _lane() -> void:   # headlights, fog, a voicemail
	await _w(1.2); W.set_tod("dusk"); W.fog_mul = 2.6; W._apply(); Snd.wind_max = 0.8; Snd.bed("tape", -80); cam.fov = 46; var car := Node3D.new(); W.add_child(car); var ls := []
	for x in [-0.72, 0.72]: var l := SpotLight3D.new(); l.light_color = Color(1.0, 0.94, 0.82); l.light_energy = 12.0; l.spot_range = 42; l.spot_angle = 24; l.spot_attenuation = 0.8; l.light_volumetric_fog_energy = 3.0; l.shadow_enabled = x > 0; l.position = Vector3(x, 0.72, -1.9); l.rotation_degrees.x = -4; car.add_child(l); ls.append(l); var g := MeshInstance3D.new(); var sp := SphereMesh.new(); sp.radius = 0.085; sp.height = 0.17; g.mesh = sp; g.material_override = Mats.glow(Color(1, 0.94, 0.8), 14.0); g.position = Vector3(x, 0.72, -1.9); car.add_child(g); ls.append(g)
	W.things.suv.visible = false; var body: Node3D = load("res://assets/props/suv.glb").instantiate(); car.add_child(body); body.rotation_degrees.y = SUV_YAW; var hum := Snd.loop_at("car", car, 0.0, 16.0); var pts := [Vector2(128, 112), Vector2(104, 92), Vector2(60, 63.2), Vector2(36.5, 47.4)]; var cv := Curve3D.new(); for q in pts: cv.add_point(W.at(q.x, q.y, 0.02))
	cam.look_at_from_position(W.at(20.4, 34.4, 0.62), W.at(48, 55, 1.0)); cam.current = true; hud.fade(0.0, 3.0); var L := cv.get_baked_length(); var t := 0.0; var T := 15.5; var said := false; var ti := false
	while t < T and not skip:
		t += get_process_delta_time() if not Game.test else 99.0; var k := 1.0 - pow(1.0 - clampf(t / T, 0, 1), 1.7); var p := cv.sample_baked(k * L); var q := cv.sample_baked(minf(k * L + 1.5, L)); car.position = p; if p.distance_to(q) > 0.1: car.look_at(Vector3(q.x, q.y, q.z)); cam.look_at_from_position(W.at(20.4, 34.4, 0.62 + t * 0.03), W.at(48, 55, 1.0).lerp(car.position + Vector3(0, 0.8, 0), smoothstep(6.0, 14.0, t)))
		if t > 1.6 and not said: said = true; Snd.say("p08", null, -2.0)
		await get_tree().process_frame
	await _w(1.6); if is_instance_valid(hum): hum.stop()
	Snd.at("switch", car.position, 0.0); for l in ls: l.visible = false
	await _w(1.6); Snd.at("car_door", car.position, 0.0, 30.0); await _w(1.6); await hud.fade(1.0, 1.4); Snd.ui("boom", -2.0, 0.6); await hud.title("FERMI", "Where is everybody?", 3.2, 150); W.fog_mul = 1.0; W._apply(); car.queue_free()
func finish() -> void:
	Game.cine = true; Snd.shut_up(); await hud.title("To be continued", "Chapter Four: Uprights", 4.0, 60); await hud.title("Fermi", "A WhitCo Productions game", 3.0, 60)
	if Game.test: return
	var d := DirAccess.open("user://"); if d and d.file_exists("save.json"): d.remove("save.json")
	to_title()
