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
	P = load("res://scripts/player.gd").new(); add_child(P); P.cam.current = false; cam.current = true; P.put(W.start_at(), -25.0); P.freeze = true; S = load("res://scripts/story.gd").new(); add_child(S); S.setup()
	load_l.text = "Letting your eyes adjust"; if DisplayServer.get_name() != "headless": Snd.ready_all()
	await _warm(); load_l.text = "Developing the photograph"; await _photos(); load_l.visible = false; bar.visible = false
	if Game.test: return
	if OS.get_cmdline_user_args().size() > 0 and ResourceLoader.exists("res://tests/drive.gd"): add_child(load("res://tests/drive.gd").new()); return
	if again == "": await _logo()
	to_menu()
## Draws a little of everything once, behind the loading screen: every room, every kind of light, and everybody who is waiting out there.
## The phone prepares each one the first time it sees it, and it should be now and not while something is running at you.
func _warm() -> void:
	if DisplayServer.get_name() == "headless" or Game.has_meta("fast") or Game.has_meta("nowarm"): return
	var vp := get_viewport(); var sc := vp.scaling_3d_scale; vp.scaling_3d_scale = 0.4; var hb: float = hud.black.color.a; hud.black.color.a = 1.0; var fv := cam.fov; cam.fov = 82.0; S.crowd.setup(); S.coat._build(); var up: Dictionary = S.herd.add(Vector3.ZERO); var her: Node3D = load("res://scripts/crowd.gd").make("ruth"); W.add_child(her)
	var cast: Array = [S.hush, S.rafter, S.upright, S.coat, up.n, her]; for p in S.crowd.people: cast.append(p.n)
	var was: Array = cast.map(func(n): return [n.visible, n.position]); var cv: bool = S.crowd.visible; var hv: bool = S.herd.visible; S.crowd.visible = true; S.herd.visible = true; var lit := func(k: bool): for l in W.lamps: W.lamps[l].on = k; W._lamp(l)
	P.light_on = true; P.lamp.visible = true; var n := 0
	for v in [["night", true, W.on(2.0, 15.0, 1.6), Vector3(-1.0, 2.0, 2.0)], ["deep", false, Vector3(-4.9, 2.1, 4.9), Vector3(-1.0, 1.0, 1.6)], ["night", true, Vector3(1.2, 2.1, 2.6), Vector3(5.0, 1.0, -2.5)], ["dusk", true, Vector3(7.8, 1.8, -4.4), Vector3(4.2, 0.8, -8.5)], ["deep", false, Vector3(-0.2, 5.0, 4.8), Vector3(-1.2, 4.2, -2.5)], ["deep", true, Vector3(-5.2, -0.5, 4.6), Vector3(-0.5, -1.5, -1.0)], ["night", false, W.barn(Vector3(-6.0, 4.6, 5.5)), W.barn(Vector3(4.0, 3.2, -4.0))], ["deep", false, W.on(-4.0, -38.0, 1.6), W.on(3.0, -28.0, 1.0)], ["clear", false, W.on(-15.0, 22.0, 2.0), Vector3(0, 2, 0)]]:
		W.set_tod(v[0]); W.set_power(v[1]); lit.call(v[1]); cam.look_at_from_position(v[2], v[3]); var f := -cam.global_basis.z; var r := cam.global_basis.x
		for i in cast.size(): cast[i].visible = (i + n) % 3 == 0 or i < 6; cast[i].global_position = v[2] + f * (2.6 + 0.5 * (i % 4)) + r * ((i % 7) - 3) * 0.55 - Vector3(0, 1.5, 0); cast[i].reset_physics_interpolation()
		P.lamp.global_position = v[2]; n += 1; bar.offset_left = -200 * (1.0 - n / 9.0); bar.offset_right = 200 * (1.0 - n / 9.0)
		for k in 3: await get_tree().process_frame
	for k in 8: await get_tree().process_frame
	for i in cast.size(): cast[i].position = was[i][1]; cast[i].visible = was[i][0]; cast[i].reset_physics_interpolation()
	her.queue_free(); S.herd.clear(); S.herd.visible = hv; S.crowd.visible = cv; for p in S.crowd.people: p.n.visible = p.act
	S.coat.stop(); lit.call(false); W.set_power(false); P.light_on = false; P.lamp.visible = false; P.lamp.position = P.lamp.get_meta("home", P.lamp.position); cam.fov = fv; hud.black.color.a = hb; vp.scaling_3d_scale = sc; cam.position = Vector3(0, 300, 0)
## Four aerial pictures of the farm on a clear afternoon. The figure is nearer in each one.
func _photos() -> void:
	if DisplayServer.get_name() == "headless" or Game.has_meta("fast"):
		for i in 4: W.ptex.append(ImageTexture.create_from_image(Image.create(8, 8, false, Image.FORMAT_RGB8)))
		W.set_photo(0); return
	var sv := SubViewport.new(); sv.size = Vector2i(1280, 832) if Game.touch else Vector2i(1600, 1040); sv.render_target_update_mode = SubViewport.UPDATE_DISABLED; sv.msaa_3d = Viewport.MSAA_4X; add_child(sv); var c := Camera3D.new(); sv.add_child(c); sv.world_3d = get_world_3d(); c.fov = 17.3; c.near = 5.0; c.far = 900; c.look_at_from_position(PCAM, PLOOK); c.current = true
	var l := Label.new(); l.text = "November 8, 2016"; l.add_theme_font_override("font", load("res://assets/fonts/title.ttf")); l.add_theme_font_size_override("font_size", 38); l.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.8)); l.add_theme_constant_override("outline_size", 5); sv.add_child(l); l.position = Vector2(sv.size.x * 0.375, sv.size.y * 0.933); W.set_tod("clear"); var f: Node3D = load("res://scripts/crowd.gd").make("ruth"); W.add_child(f); var a: AnimationPlayer = f.find_children("*", "AnimationPlayer", true, false)[0]; var spots := [[W.at(44, 27), "stand"], [W.at(26, 18), "stand"], [W.on(3.0, 15.5), "stand_b"], [Vector3(-2.8, 0.43, 6.5), "stare"]]; W.fog.visible = false; W.quality_photo(true); for q in W.sheets: q.visible = true
	sv.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	for i in 14: await get_tree().process_frame
	for i in 4:
		f.position = spots[i][0]; f.rotation.y = atan2(PCAM.x - f.position.x, PCAM.z - f.position.z); a.play(spots[i][1]); if i == 0: first_uv = c.unproject_position(f.position + Vector3(0, 1.0, 0)) / Vector2(sv.size);
		f.reset_physics_interpolation(); sv.render_target_update_mode = SubViewport.UPDATE_ONCE; await get_tree().process_frame; await RenderingServer.frame_post_draw; await get_tree().process_frame; await RenderingServer.frame_post_draw
		var im := sv.get_texture().get_image(); if im: _age(im); im.generate_mipmaps(); W.ptex.append(ImageTexture.create_from_image(im))
	W.quality_photo(false); f.queue_free(); W.things.first_uv = first_uv
	sv.queue_free(); W.set_photo(0)
func _age(im: Image) -> void: im.convert(Image.FORMAT_RGB8); im.adjust_bcs(1.02, 1.18, 1.12)
func _logo() -> void:
	hud.black.color.a = 1.0; Snd.wind_max = 0.4; await hud.title("WhitCo Productions", "", 1.4, 46)
var tl: SpotLight3D
var tl_t := 7.0
var tl_i := 0
func _title_light(dt: float) -> void:   # somebody's flashlight, and somebody else
	if tl == null: tl = SpotLight3D.new(); W.add_child(tl); tl.light_color = Color(1.0, 0.92, 0.79); tl.spot_range = 34; tl.spot_angle = 30; tl.spot_angle_attenuation = 0.6; tl.light_projector = Mats.tex("lens.png"); tl.shadow_enabled = true
	tl_t -= dt; var q := cam_t; tl.look_at_from_position(Vector3(1.8, 0.8, 14.5), Vector3(-1.3 + sin(q * 0.23) * 1.7, 2.9 + sin(q * 0.31) * 0.6, 4)); tl.light_energy = 30.0 * (0.0 if tl_t < 0.0 and tl_t > -0.42 else (randf_range(0.1, 0.8) if tl_t < 0.5 else 1.0))
	if tl_t < -0.42: tl_t = randf_range(6.0, 13.0); tl_i = (tl_i + 1) % 6; var c: Node = S.crowd; var L: Array = [[2.6, 11.0, 0.15, "stand_b"], [1.0, 13.4, 0.1, "stand_c"], [-0.2, 16.2, 0.12, "stare"], [-3.0, 9.0, 0.0, "stand"], [1.7, 17.4, 0.05, "stare"], [40, 40, 0.0, "stand"]][tl_i]; c.place(0, L[0], L[1], L[2]); c.pose(0, L[3]); Snd.at("switch", Vector3(2, 1.4, 14), -10.0)
# ---------------------------------------------------------------- keeping it smooth
## An even 40 pictures a second looks smoother than 60 that keep turning into 45. So this measures how long the phone really takes over each
## picture, and holds to the fastest rate it can keep every time. It gives up a little sharpness before it gives up any speed, and never changes
## anything else: what is drawn stays what you asked for in Settings. It doesn't fidget, either, because every change costs a hitch of its own.
var rates: Array = []        # the speeds this screen can show evenly
var rate_i := 0
var win := PackedFloat32Array()
var calm_t := 0.0            # how long it has been keeping up
var settle := 3.0            # leave it alone for this long after a change
var tried := {}              # speeds that turned out to be too much, and how long ago
func _rates() -> void:
	var hz := DisplayServer.screen_get_refresh_rate(); if hz < 50.0: hz = 60.0
	hz = roundf(hz / 5.0) * 5.0; rates = []; var top: int = Game.sets.fps if Game.sets.fps > 0 else (60 if Game.touch else 240)
	for k in [1, 2, 3, 4, 5]: var r := int(hz / k); if r <= top + 1 and r >= 29: rates.append(r)
	if rates.is_empty(): rates = [30]
	rate_i = 0; tried.clear(); win.clear(); settle = 3.0; calm_t = 0.0; Engine.max_fps = rates[0] if Game.touch or Game.sets.fps > 0 else 0
	RenderingServer.viewport_set_measure_render_time(get_viewport().get_viewport_rid(), true)
func _pace(dt: float) -> void:
	if rates.is_empty(): _rates()
	if not Game.touch and Game.sets.fps == 0 or P == null or Game.busy or get_tree().paused: win.clear(); return
	settle -= dt; for k in tried: tried[k] += dt
	if settle > 0.0: win.clear(); return
	win.append(dt); if win.size() < rates[rate_i] * 2: return
	var vp := get_viewport(); var s := vp.scaling_3d_scale; var q: int = Game.sets.quality; var full: float = [0.55, 0.78, 0.9, 1.0][q] if not Game.touch else [0.72, 0.95, 1.0, 1.0][q]; var low: float = [0.45, 0.58, 0.66, 0.72][q]
	var goal: float = 1.0 / float(rates[rate_i]); var late := 0; var tot := 0.0; for x in win: late += int(x > goal * 1.4); tot += x
	var n := win.size(); var mean := tot / n; var gpu := RenderingServer.viewport_get_measured_render_time_gpu(vp.get_viewport_rid()) * 0.001; win.clear()
	if mean > goal * 1.06 or late > n * 0.10:
		calm_t = 0.0; var over: float = maxf(mean, gpu) / goal
		if s > low + 0.02 and over < 1.9: _res(maxf(low, s * clampf(1.0 / sqrt(over) - 0.02, 0.78, 0.95))); settle = 3.0
		elif rate_i < rates.size() - 1:
			tried[rates[rate_i]] = 0.0; rate_i += 1; Engine.max_fps = rates[rate_i]; settle = 2.5
			if over < 1.5: _res(minf(full, s * 1.12))
		elif s > low + 0.02: _res(low); settle = 4.0
		return
	calm_t += tot; if calm_t < 14.0: return
	# keeping up easily. Is there room for a sharper picture, or a faster one?
	if gpu > 0.0 and gpu < goal * 0.62 and s < full - 0.02: _res(minf(full, s * 1.10)); settle = 3.0; calm_t = 0.0
	elif rate_i > 0 and gpu > 0.0 and gpu < 0.72 / rates[rate_i - 1] and tried.get(rates[rate_i - 1], 999.0) > 90.0: rate_i -= 1; Engine.max_fps = rates[rate_i]; settle = 2.0; calm_t = 0.0
func _res(s: float) -> void: var vp := get_viewport(); vp.scaling_3d_scale = s; vp.texture_mipmap_bias = clampf(log(s) / log(2.0) * 0.8, -0.8, 0.0)
func _process(dt: float) -> void:
	if not Game.test: _pace(dt)
	if menu_cam: _title_light(dt)
	if menu_cam: cam_t += dt; var a := sin(cam_t * 0.05) * 1.3; cam.look_at_from_position(Vector3(2.2 + a, 0.95 + sin(cam_t * 0.09) * 0.2, 19.3), Vector3(-3.4 + a * 0.4, 3.7, 0)); cam.rotation.z = sin(cam_t * 0.21) * 0.004
var leaving := false
## Back to the title. Everything in here waits for the next frame somewhere, and a script that wakes up outside the tree has no next frame to
## wait for: in a release build it goes round for ever and the game hangs. So it all goes at once, at a point where nothing can wake.
func to_title() -> void:
	if leaving: return
	leaving = true; get_tree().paused = false; await get_tree().process_frame; _gone.call_deferred()
func _gone() -> void:
	again = "menu"; Snd.shut_up(); Snd.hush = 0; Snd.hush_goal = 0; Snd.fear = 0; Snd.still = false; Snd.bed("murmur", -80)
	for c in get_children(): c.free()
	Game.remove_meta("hush"); Game.ruth = false; Game.hushed = false; Game.hard = false; Snd.own_heart = false; Snd.own_still = false; Snd.shelter = 0.0; for k in Snd.gone: Snd.gone[k] = 0.0
	Game.flags.clear(); Game.inv.clear(); Game.batteries = 1; Game.busy = false; Game.cine = false; Game.player = null; get_tree().reload_current_scene()
func retry() -> void: await hud.fade(1.0, 0.4); S.respawn()
# ---------------------------------------------------------------- title screen
func to_menu() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE; hud.show_game(false); Game.cine = true; W.set_tod("night"); W.set_power(true); for k in W.lamps: W.lamps[k].on = k == "nell"; W._lamp(k)
	W.fog_mul = 0.8; W._apply(); S.crowd.setup(); S.crowd.visible = true; S.crowd.place(0, 2.6, 11.0, 0.15); S.crowd.pose(0, "stand_b"); cam.current = true; cam.fov = 50; menu_cam = true; Snd.wind_max = 0.7; Snd.set_space("yard", true); Snd.bed("drone_a", -20.0); hud.fade(0.0, 3.0)
	menu = Control.new(); menu.theme = hud.ui; hud._full(menu, ov); var g := TextureRect.new(); var gt := GradientTexture2D.new(); var gr := Gradient.new(); gr.set_color(0, Color(0, 0, 0, 0.82)); gr.set_color(1, Color(0, 0, 0, 0.0)); gt.gradient = gr; gt.fill_to = Vector2(0.62, 0); g.texture = gt; g.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; hud._full(g, menu)
	var t: Label = hud._label(128, "title", menu); t.text = "FERMI"; t.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT; t.position = Vector2(92, 80); t.size = Vector2(900, 150); var s: Label = hud._label(25, "ui", menu); s.text = "Where is everybody?" if Game.ends.is_empty() else {"answer": "They heard you.", "silence": "Nobody is here.", "stand": "There's somebody in the field.", "listen": "Shh."}[Game.ends[-1]]; s.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT; s.position = Vector2(100, 226); s.size = Vector2(700, 40); s.modulate.a = 0.7
	var v := VBoxContainer.new(); v.position = Vector2(84, 316); v.size = Vector2(380, 480); menu.add_child(v); _items(v); var h: Label = hud._label(17, "ui", menu); h.text = "%s   Best with headphones, in the dark." % Game.VERSION; h.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT; hud._at(h, 0.0, 1.0, 100, -54); h.offset_right = 700; h.offset_bottom = -24; h.modulate.a = 0.45
func _items(v: VBoxContainer) -> void:
	for c in v.get_children(): c.queue_free()
	var d := Game.load_game(); var L := []; if not d.is_empty(): L.append(["Continue", func(): start(int(d.chapter), d)])
	L.append(["New game", func(): start(0)]); if Game.ends.size(): L.append(["Noise Floor: no needle, no mercy", func(): start(0, {"hard": true})])
	L += [["Chapters", func(): _chapters(v)], ["Walk the farm", func(): _roam(v)], ["Settings", func(): hud.settings(v, func(): _items(v))], ["Credits", func(): _credits(v)]]; if not Game.touch: L.append(["Quit", func(): get_tree().quit()])
	for q in L: var b := Button.new(); b.text = q[0]; b.alignment = HORIZONTAL_ALIGNMENT_LEFT; b.add_theme_font_size_override("font_size", 27); b.pressed.connect(func(): Snd.ui("click", -8.0); q[1].call()); v.add_child(b); if q == L[0]: b.grab_focus.call_deferred()
func _chapters(v: VBoxContainer) -> void:
	for c in v.get_children(): c.queue_free()
	for q in [["Prologue: Where Is Everybody", 0], ["One: The Ninth Day", 1], ["Two: Noise Floor", 2], ["Three: Everybody", 3], ["Four: Uprights", 4], ["Five: November 8", 5], ["Six: The Sink", 6], ["Seven: Answer", 7]]: var b := Button.new(); b.text = q[0]; b.alignment = HORIZONTAL_ALIGNMENT_LEFT; v.add_child(b); b.pressed.connect(func(): start(q[1]))
	if Game.ends.size(): var l := Label.new(); l.text = _found(); l.autowrap_mode = TextServer.AUTOWRAP_WORD; l.custom_minimum_size.x = 420; l.add_theme_font_size_override("font_size", 17); l.modulate.a = 0.55; v.add_child(l)
	var k := Button.new(); k.text = "Back"; k.alignment = HORIZONTAL_ALIGNMENT_LEFT; v.add_child(k); k.pressed.connect(func(): _items(v)); v.get_child(-1).grab_focus.call_deferred()
func _found() -> String:
	var t := "Endings: " + ", ".join(Answer.ENDS.keys().filter(func(k): return k in Game.ends).map(func(k): return Answer.ENDS[k])) + "."; return t + (" There is one more, for somebody it never hears." if Game.ends.size() == 3 and not "listen" in Game.ends else "")
func _roam(v: VBoxContainer) -> void:
	for c in v.get_children(): c.queue_free()
	for q in [["Clear afternoon", "clear"], ["First light", "dawn"], ["Foggy morning", "day"], ["Dusk", "dusk"], ["Night", "night"], ["Deep night", "deep"]]: var b := Button.new(); b.text = q[0]; b.alignment = HORIZONTAL_ALIGNMENT_LEFT; v.add_child(b); b.pressed.connect(func(): walk(q[1]))
	var c := CheckButton.new(); c.text = "With entities"; c.button_pressed = roam_entities; c.toggled.connect(func(x): roam_entities = x); v.add_child(c); var k := Button.new(); k.text = "Back"; k.alignment = HORIZONTAL_ALIGNMENT_LEFT; v.add_child(k); k.pressed.connect(func(): _items(v))
func _credits(v: VBoxContainer) -> void:
	for c in v.get_children(): c.queue_free()
	var l := Label.new(); l.text = "A WhitCo Productions game.\n\nMade in Godot. Voices performed with ZONOS3-Mini and Kokoro from Hugging Face. People built on MakeHuman. Textures and props from Poly Haven. Field recordings from Freesound.\n\nWild turkey scan: Moore Laboratory of Zoology. Deer skull scan: RISD Nature Lab. The cat is built on Fripouille, by guillaume.bolis.\n\nOther models, CC BY 4.0: ABBAS14, adjective.george, cmp_innovation_studio, FrodoUndead, gozdemrl, hippostance, josebalta, Kenetics, OliverTriplett, sergeilihandristov, sixpence, TomasKiniulis, wolkoed, zachiar. Full list in CREDITS.md."; l.autowrap_mode = TextServer.AUTOWRAP_WORD; l.custom_minimum_size.x = 460; l.add_theme_font_size_override("font_size", 17); v.add_child(l); var k := Button.new(); k.text = "Back"; k.alignment = HORIZONTAL_ALIGNMENT_LEFT; v.add_child(k); k.pressed.connect(func(): _items(v)); k.grab_focus.call_deferred()
func _leave_menu() -> void:
	await hud.fade(1.0, 0.9); if menu: menu.queue_free(); menu = null
	menu_cam = false; if tl: tl.queue_free(); tl = null
	S.crowd.off(); W.fog_mul = 1.0; W._apply(); W.set_power(false); for k in W.lamps: W.lamps[k].on = false
	Snd.bed("drone_a", -80.0); Game.flags.clear(); Game.inv.clear(); Game.seen.clear(); Game.batteries = 1; Game.tilts = 0; if not Game.touch and not Game.test: Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
func start(ch: int, d := {}) -> void:
	await _leave_menu(); if d.has("inv"): for i in d.inv: if Game.ITEMS.has(i): Game.inv.append(i)
	if d.has("seen"): Game.seen = d.seen
	Game.tilts = int(d.get("tilts", 0)); Game.hard = d.get("hard", false)
	if ch == 0: await intro(); ch = 1
	P.cam.current = true; P.freeze = false; S.begin(ch)
func walk(t: String) -> void:
	await _leave_menu(); free_roam = true; W.set_tod(t); W.woods.set_lantern(t in ["dusk", "night", "deep", "dawn"]); W.set_power(true); for k in ["hall", "kitchen", "living", "landing"]: W.lamps[k].on = t in ["night", "deep", "dusk"]; W._lamp(k)
	for i in ["flashlight", "crank", "housekey", "cellarkey"]: Game.inv.append(i)
	for f in ["gate_ok", "said_f07"]: Game.flags[f] = true
	W.rear_mode = "open"; W.unbolt(); for k in W.doors: if W.doors[k].lock != "" and not k in ["porch", "stable2"]: W.doors[k].lock = ""
	Game.batteries = 6; P.cam.current = true; P.freeze = false; P.put(W.start_at(), -25.0); Game.cine = false; hud.show_game(true); S.checkpoint(func(): P.put(W.start_at(), -25.0); set_roam_entities(roam_entities)); set_roam_entities(roam_entities); if not roam_entities: S.flock.wander(W.on(4, 14))
	hud.fade(0.0, 2.0); Game.objective.emit("The farm. Pause to change the hour and the fog")
func set_roam_entities(v: bool) -> void:
	roam_entities = v; S.hush.stop(); S.crowd.off(); S.rafter.stop(); S.upright.stop(); S.herd.clear(); S.dread.stop()
	if v: S.crowd.setup(); S._place_field(); S.crowd.mode = "near"; S.crowd.min_d = 0.8; S.crowd.speed = 0.7; S.hush.start(W.on(-17.9, 9.6), "yard"); S.rafter.start(); S.upright.show_at(W.on(-40.8, -8.0)); S.herd.hunt = true; for q in [[30.0, -2.0], [-26.0, 1.0], [-34.0, 6.0]]: S.herd.add(W.woods.along(q[0], q[1]))
	if v: S.dread.start()
	S.flock.scatter(W.on(4, 14))
# ---------------------------------------------------------------- the opening film
func _unhandled_input(e: InputEvent) -> void:
	if (e.is_action_pressed("use") or e.is_action_pressed("pause") or (e is InputEventScreenTouch and e.pressed)) and Game.cine and menu == null and not skip and Game.chapter == 0: skip_ask()
var ask := 0.0
func skip_ask() -> void:
	if Time.get_ticks_msec() * 0.001 - ask < 2.5: skip = true; Snd.shut_up()
	else: ask = Time.get_ticks_msec() * 0.001; Game.toast.emit("Again to skip"); hud.tst.visible = true
func intro() -> void:
	skip = false; var f := Film.new(self); add_child(f); await f.play(); f.queue_free()
func finish() -> void:   # the save stays at the start of the last chapter, so that you can go back and do the other thing
	Game.cine = true; Snd.shut_up(); if Game.test: return
	to_title()
## The aerial picture, taken again, with somebody else standing in it.
func snap(at: Vector3) -> Array:
	if DisplayServer.get_name() == "headless" or Game.has_meta("fast"): return [W.ptex[0], first_uv]
	var sv := SubViewport.new(); sv.size = Vector2i(1280, 832) if Game.touch else Vector2i(1600, 1040); sv.render_target_update_mode = SubViewport.UPDATE_ALWAYS; sv.msaa_3d = Viewport.MSAA_4X; add_child(sv); var c := Camera3D.new(); sv.add_child(c); sv.world_3d = get_world_3d(); c.fov = 17.3; c.near = 5.0; c.far = 900; c.look_at_from_position(PCAM, PLOOK); c.current = true
	var l := Label.new(); l.text = "November 9, 2026"; l.add_theme_font_override("font", load("res://assets/fonts/title.ttf")); l.add_theme_font_size_override("font_size", 38); l.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.8)); l.add_theme_constant_override("outline_size", 5); sv.add_child(l); l.position = Vector2(sv.size.x * 0.375, sv.size.y * 0.933); W.set_tod("clear"); W.fog.visible = false; W.quality_photo(true)
	for i in 14: await get_tree().process_frame
	await RenderingServer.frame_post_draw; var uv := c.unproject_position(at + Vector3(0, 1.0, 0)) / Vector2(sv.size); var im := sv.get_texture().get_image(); _age(im); im.generate_mipmaps(); W.quality_photo(false); sv.queue_free(); return [ImageTexture.create_from_image(im), uv]
