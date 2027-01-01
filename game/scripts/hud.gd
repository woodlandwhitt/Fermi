extends CanvasLayer
## Everything drawn over the game: subtitles, prompts, the bag, notes, touch controls and the pause screen.
signal closed
var ui: Theme
var root: Control
var post: ColorRect
var black: ColorRect
var hidev: ColorRect
var dot: Panel
var ptxt: Label
var sub: Label
var obj: Label
var tst: Label
var card: Label
var card2: Label
var meter: Control
var bagp: Control
var noted: Control
var photo: Control
var pausep: Control
var touchc: Control
var stick := Vector2.ZERO
var run_on := false
var breath_on := false
var stick_id := -1
var look_id := -1
var stick_o := Vector2.ZERO
var stick_c := Vector2.ZERO
var btns := {}
var fade_t: Tween
var sub_t := 0.0
var tst_t := 0.0
var preview: SubViewport
var pv_node: Node3D
var hurt := 0.0
var game_on := false
var bat: Label
func _ready() -> void:
	Game.hud = self; layer = 5; process_mode = Node.PROCESS_MODE_ALWAYS; ui = Theme.new(); ui.default_font = load("res://assets/fonts/ui.ttf"); ui.default_font_size = 22
	for s in ["normal", "hover", "pressed", "focus", "disabled"]: ui.set_stylebox(s, "Button", _btn(s))
	ui.set_color("font_color", "Button", Color("cfc8b8")); ui.set_color("font_hover_color", "Button", Color.WHITE); ui.set_color("font_focus_color", "Button", Color.WHITE); ui.set_color("font_disabled_color", "Button", Color("6a665e"))
	post = ColorRect.new(); var m := ShaderMaterial.new(); m.shader = load("res://shaders/post.gdshader"); post.material = m; _full(post, self)
	hidev = ColorRect.new(); var hm := ShaderMaterial.new(); hm.shader = Shader.new(); hm.shader.code = "shader_type canvas_item; void fragment(){ float s=abs(fract(UV.y*13.0)-0.5)*2.0; float gap=smoothstep(0.30,0.18,s)*step(0.12,UV.x)*step(UV.x,0.88)*step(0.1,UV.y)*step(UV.y,0.9); COLOR=vec4(vec3(0.012,0.010,0.008)*(1.0+s), 1.0-gap*0.96); }"; hidev.material = hm; hidev.visible = false; _full(hidev, self)
	root = Control.new(); root.theme = ui; root.mouse_filter = Control.MOUSE_FILTER_IGNORE; _full(root, self)
	dot = Panel.new(); dot.add_theme_stylebox_override("panel", _round(Color(1, 1, 1, 0.55), 3)); dot.size = Vector2(5, 5); dot.mouse_filter = Control.MOUSE_FILTER_IGNORE; root.add_child(dot); _at(dot, 0.5, 0.5, -2.5, -2.5)
	ptxt = _label(24, "uib"); _wide(ptxt, 0.5, 34.0, 40); sub = _label(27, "ui"); _wide(sub, 1.0, -150.0, 110); sub.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM; tst = _label(23, "ui"); _wide(tst, 0.70, 0.0, 60); tst.modulate = Color("e5dcc6")
	obj = _label(22, "ui"); obj.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT; obj.position = Vector2(44, 34); obj.size = Vector2(620, 60); obj.modulate = Color(0.92, 0.88, 0.78, 0.0)
	meter = load("res://scripts/meter.gd").new(); meter.custom_minimum_size = Vector2(178, 104); meter.size = Vector2(178, 104); meter.scale = Vector2.ONE * 1.3; meter.pivot_offset = Vector2(0, 104) if not Game.touch else Vector2(89, 0); meter.mouse_filter = Control.MOUSE_FILTER_IGNORE; root.add_child(meter); _at(meter, 0.0, 1.0, 34, -138) if not Game.touch else _at(meter, 0.5, 0.0, -89, 18)
	bat = _label(17, "ui"); bat.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT; bat.size = Vector2(300, 24); _at(bat, 0.0, 1.0, 284, -62) if not Game.touch else _at(bat, 0.5, 0.0, 128, 100); bat.modulate.a = 0.6
	if Game.touch: _touch()
	black = ColorRect.new(); black.color = Color.BLACK; _full(black, self)
	card = _label(78, "title", self); _wide(card, 0.5, -70.0, 110); card.modulate.a = 0; card2 = _label(25, "ui", self); _wide(card2, 0.5, 44.0, 60); card2.modulate.a = 0
	Game.subtitle.connect(func(w, t, s): sub.text = "" if not Game.sets.subs else ((w + ":  " if w != "" and w != "Nell" else "") + t); sub_t = s)
	Game.toast.connect(func(t): tst.text = t; tst_t = 1.4 + t.length() * 0.055); Game.objective.connect(set_obj); show_game(false)
func _full(c: Control, p: Node) -> void: c.set_anchors_preset(Control.PRESET_FULL_RECT); c.mouse_filter = Control.MOUSE_FILTER_IGNORE; p.add_child(c)
func _at(c: Control, ax: float, ay: float, x: float, y: float) -> void: c.anchor_left = ax; c.anchor_right = ax; c.anchor_top = ay; c.anchor_bottom = ay; var s := c.size; c.offset_left = x; c.offset_top = y; c.offset_right = x + s.x; c.offset_bottom = y + s.y
func _wide(l: Control, ay: float, y: float, h: float) -> void: l.anchor_left = 0.5; l.anchor_right = 0.5; l.anchor_top = ay; l.anchor_bottom = ay; l.offset_left = -520; l.offset_right = 520; l.offset_top = y; l.offset_bottom = y + h
func _label(sz: int, f: String, p: Node = null) -> Label:
	var l := Label.new(); l.add_theme_font_override("font", load("res://assets/fonts/%s.ttf" % f)); l.add_theme_font_size_override("font_size", sz); l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; l.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.85)); l.add_theme_constant_override("shadow_offset_y", 2); l.add_theme_constant_override("shadow_outline_size", 5); l.mouse_filter = Control.MOUSE_FILTER_IGNORE; (p if p else root).add_child(l); return l
func _round(c: Color, r: int) -> StyleBoxFlat: var b := StyleBoxFlat.new(); b.bg_color = c; b.set_corner_radius_all(r); return b
func _btn(s: String) -> StyleBoxFlat:
	var b := StyleBoxFlat.new(); b.bg_color = {"normal": Color(1, 1, 1, 0.0), "hover": Color(1, 1, 1, 0.07), "pressed": Color(1, 1, 1, 0.13), "focus": Color(1, 1, 1, 0.07), "disabled": Color(1, 1, 1, 0.0)}[s]; b.content_margin_left = 18; b.content_margin_right = 18; b.content_margin_top = 10; b.content_margin_bottom = 10; b.border_width_left = 2 if s in ["hover", "focus", "pressed"] else 0; b.border_color = Color("c9b27c"); return b
func show_game(v: bool) -> void:
	game_on = v
	for c in [dot, ptxt, meter, obj, tst, bat]: c.visible = v
	if touchc: touchc.visible = v
func fade(to: float, t: float) -> void:
	if Game.test: t = 0.01
	if fade_t: fade_t.kill()
	fade_t = create_tween(); fade_t.tween_property(black, "color:a", to, t); await fade_t.finished
func title(a: String, b: String, hold := 3.0, big := 78) -> void:
	if Game.test: hold = 0.02
	card.text = a; card2.text = b; card.add_theme_font_size_override("font_size", big); var t := create_tween(); t.tween_property(card, "modulate:a", 1.0, 0.02 if Game.test else 1.1); t.parallel().tween_property(card2, "modulate:a", 0.8, 0.02 if Game.test else 1.8); t.tween_interval(hold); t.tween_property(card, "modulate:a", 0.0, 0.02 if Game.test else 1.2); t.parallel().tween_property(card2, "modulate:a", 0.0, 0.02 if Game.test else 0.9); await t.finished
func set_obj(t: String) -> void:
	if t == "": create_tween().tween_property(obj, "modulate:a", 0.0, 0.5); return
	obj.text = t; var w := create_tween(); w.tween_property(obj, "modulate:a", 0.0, 0.2); w.tween_property(obj, "modulate:a", 0.95, 0.9); w.tween_interval(6.0); w.tween_property(obj, "modulate:a", 0.42, 2.0)
func needle_kick(r: float) -> void: meter.level = maxf(meter.level, clampf(r / 17.0, 0.0, 1.1))
func hide_view(v: bool) -> void: hidev.visible = v
func _process(dt: float) -> void:
	var pm: ShaderMaterial = post.material; pm.set_shader_parameter("t", fmod(Time.get_ticks_msec() * 0.001, 1000.0)); pm.set_shader_parameter("hush", Snd.hush); pm.set_shader_parameter("vig", lerpf(0.66, 0.38, Snd.day)); hurt = move_toward(hurt, 0.0, dt * 0.6); pm.set_shader_parameter("hurt", hurt)
	sub_t -= dt; if sub_t < 0.0: sub.text = ""
	tst_t -= dt; tst.modulate.a = clampf(tst_t * 2.0, 0, 1)
	var p := Game.player; if p and game_on:
		ptxt.text = p.prompt; ptxt.modulate.a = 0.95 if p.prompt != "" else 0.0; dot.modulate.a = 1.0 if p.prompt != "" else 0.4; bat.visible = Game.has("flashlight"); bat.text = "Light %d%%   Batteries %d" % [roundi(p.charge * 100), Game.batteries]; bat.modulate = Color(1, 0.45, 0.35, 0.9) if p.charge < 0.12 else Color(1, 1, 1, 0.5)
		for c in [dot, ptxt, meter, bat]: c.visible = not (Game.cine or Game.busy) and (c != bat or Game.has("flashlight"))
		if touchc: touchc.visible = not (Game.cine or Game.busy)
	if pv_node: pv_node.rotation.y += dt * 0.7
func _unhandled_input(e: InputEvent) -> void:
	if not game_on: return
	if e.is_action_pressed("pause"): get_viewport().set_input_as_handled(); (close_all() if Game.busy and pausep == null else pause())
	elif e.is_action_pressed("bag") and not Game.cine: get_viewport().set_input_as_handled(); (close_all() if bagp else bag())
	elif Game.busy and pausep == null and e.is_action_pressed("use") and bagp == null: get_viewport().set_input_as_handled(); close_all()
# ---- overlays
func _panel(w: float, h: float, col := Color(0.03, 0.028, 0.026, 0.95)) -> Array:
	var bg := ColorRect.new(); bg.color = Color(0, 0, 0, 0.62); _full(bg, root); bg.mouse_filter = Control.MOUSE_FILTER_STOP; var p := Panel.new(); p.add_theme_stylebox_override("panel", _round(col, 6)); p.size = Vector2(w, h); bg.add_child(p); p.set_anchors_preset(Control.PRESET_CENTER); p.offset_left = -w / 2; p.offset_right = w / 2; p.offset_top = -h / 2; p.offset_bottom = h / 2; return [bg, p]
func _open(v := true) -> void:
	Game.busy = v; stick = Vector2.ZERO; if not Game.touch and not Game.test: Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if v else Input.MOUSE_MODE_CAPTURED
func close_all() -> void:
	for c in [bagp, noted, photo, pausep]: if is_instance_valid(c): c.queue_free()
	bagp = null; noted = null; photo = null; pausep = null; pv_node = null; get_tree().paused = false; _open(false); closed.emit()
func _tapclose(c: Control) -> void: c.gui_input.connect(func(e): if (e is InputEventScreenTouch or e is InputEventMouseButton) and e.pressed: close_all())
func read(t: String, body: String) -> void:
	if noted: return
	var a := _panel(600, 740, Color("b3a886")); noted = a[0]; _open(); var l := Label.new(); l.text = t + "\n\n" + body; l.add_theme_font_override("font", load("res://assets/fonts/hand.ttf")); l.add_theme_font_size_override("font_size", 40 if body.length() < 260 else 34); l.add_theme_color_override("font_color", Color("1d1a17")); l.autowrap_mode = TextServer.AUTOWRAP_WORD; l.position = Vector2(48, 40); l.size = Vector2(510, 660); a[1].add_child(l); a[1].rotation_degrees = randf_range(-1.6, 1.6); a[1].pivot_offset = Vector2(300, 370); a[1].mouse_filter = Control.MOUSE_FILTER_IGNORE; _tapclose(a[0])
func show_photo(t: Texture2D) -> void:
	if photo: return
	var a := _panel(1120, 760, Color("1b2f27")); photo = a[0]; _open(); var i := TextureRect.new(); i.texture = t; i.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; i.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED; i.position = Vector2(70, 60); i.size = Vector2(980, 640); i.clip_contents = true; a[1].add_child(i); a[1].mouse_filter = Control.MOUSE_FILTER_IGNORE; i.mouse_filter = Control.MOUSE_FILTER_IGNORE; _tapclose(a[0])
func bag() -> void:
	if bagp: return
	var a := _panel(1080, 660); bagp = a[0]; _open(); Snd.ui("cloth", -14.0); var p: Panel = a[1]; var h := _label(34, "title", p); h.text = "What you're carrying"; h.position = Vector2(40, 24); h.size = Vector2(700, 50); h.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	var sv := SubViewportContainer.new(); sv.stretch = true; sv.position = Vector2(480, 96); sv.size = Vector2(560, 360); p.add_child(sv); preview = SubViewport.new(); preview.own_world_3d = true; preview.transparent_bg = true; preview.msaa_3d = Viewport.MSAA_4X if Game.sets.quality >= 2 else Viewport.MSAA_DISABLED; sv.add_child(preview); var c := Camera3D.new(); c.fov = 32; preview.add_child(c); c.position = Vector3(0, 0.12, 1.0); c.look_at_from_position(Vector3(0, 0.16, 1.0), Vector3.ZERO); var e := Environment.new(); e.background_mode = Environment.BG_COLOR; e.background_color = Color(0, 0, 0, 0); e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; e.ambient_light_color = Color(0.5, 0.55, 0.65); e.ambient_light_energy = 0.5; c.environment = e
	for q in [[Vector3(0.7, 0.9, 0.9), Color(1, 0.86, 0.66), 2.6], [Vector3(-1, 0.3, -0.6), Color(0.5, 0.65, 1), 1.6]]: var o := OmniLight3D.new(); o.position = q[0]; o.light_color = q[1]; o.light_energy = q[2]; o.omni_range = 4; preview.add_child(o)
	var d := _label(23, "ui", p); d.position = Vector2(490, 470); d.size = Vector2(540, 90); d.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT; d.vertical_alignment = VERTICAL_ALIGNMENT_TOP; var u := Button.new(); u.position = Vector2(490, 575); u.size = Vector2(260, 52); p.add_child(u); var cl := Button.new(); cl.text = "Close"; cl.position = Vector2(860, 575); cl.size = Vector2(180, 52); p.add_child(cl); cl.pressed.connect(close_all)
	var sc := ScrollContainer.new(); sc.position = Vector2(30, 92); sc.size = Vector2(420, 530); p.add_child(sc); var v := VBoxContainer.new(); v.custom_minimum_size.x = 400; sc.add_child(v); var ids: Array = Game.inv.duplicate(); if Game.batteries > 0: ids.append("battery")
	var pick := func(id: String):
		var it: Array = Game.ITEMS[id]; d.text = it[1]; for n in preview.get_children(): if n.has_meta("pv"): n.queue_free()
		pv_node = _model(it[2]); pv_node.set_meta("pv", 1); preview.add_child(pv_node); var act := ""; if id in Game.TAPES: act = "Play"
		elif id == "battery" and Game.has("flashlight"): act = "Load into flashlight"
		elif id == "clock": act = "Wind it and set it down"
		u.visible = act != ""; u.text = act
		for k in u.pressed.get_connections(): u.pressed.disconnect(k.callable)
		u.pressed.connect(func(): use_item(id))
	for id in ids: var b := Button.new(); b.text = Game.ITEMS[id][0] + ("  x%d" % Game.batteries if id == "battery" else ""); b.alignment = HORIZONTAL_ALIGNMENT_LEFT; v.add_child(b); b.pressed.connect(pick.bind(id)); b.focus_entered.connect(pick.bind(id))
	if ids.is_empty(): d.text = "Nothing yet."; u.visible = false
	else: v.get_child(0).grab_focus(); pick.call(ids[0])
func _model(n: String) -> Node3D:
	var h := Node3D.new(); var o: Node3D
	if n == "key": o = Game.world._key(); o.scale = Vector3.ONE * 5.0
	elif n == "crank": o = Game.world._crank(); o.scale = Vector3.ONE * 0.9
	elif n in ["battery", "fuse", "tape"]:
		o = Node3D.new(); var mk := func(r: float, l: float, y: float, mat: Material): var m := MeshInstance3D.new(); var c := CylinderMesh.new(); c.top_radius = r; c.bottom_radius = r; c.height = l; m.mesh = c; m.position.y = y; m.material_override = mat; o.add_child(m)
		if n == "tape": Game.world.boxm(Vector3(0.36, 0.23, 0.035), Vector3.ZERO, Mats.plain(Color("2a2826"), 0.4), o); Game.world.boxm(Vector3(0.31, 0.13, 0.038), Vector3(0, 0.025, 0), Mats.plain(Color("b9ae8c"), 0.9), o); Game.world.boxm(Vector3(0.15, 0.05, 0.040), Vector3(0, 0.02, 0), Mats.plain(Color("0c0b0a"), 0.3), o)
		elif n == "battery": mk.call(0.075, 0.27, 0.0, Mats.plain(Color("5b1f14"), 0.35, 0.3)); mk.call(0.075, 0.06, 0.12, Mats.plain(Color("b08a3a"), 0.3, 0.8)); mk.call(0.025, 0.03, 0.165, Mats.plain(Color("b8b8b0"), 0.3, 0.9))
		else: mk.call(0.055, 0.22, 0.0, Mats.plain(Color("7d6a4c"), 0.8)); mk.call(0.06, 0.07, 0.12, Mats.plain(Color("a8783a"), 0.3, 0.9)); mk.call(0.06, 0.07, -0.12, Mats.plain(Color("a8783a"), 0.3, 0.9))
	else:
		o = load("res://assets/props/%s.glb" % n).instantiate(); Game.world.steel(o); var d: Array = Game.world.dims[n]; var k: float = 0.36 / maxf(d[0], maxf(d[1], d[2])); o.scale = Vector3.ONE * k; o.position.y = -d[1] * k / 2
	h.add_child(o); return h
func use_item(id: String) -> void:
	close_all()
	if id in Game.TAPES: _play_tape(Game.TAPES[id])
	elif id == "battery" and Game.batteries > 0: Game.batteries -= 1; Game.player.charge = 1.0; Snd.ui("receiver", -4.0, 1.2, "SFX"); Game.make_noise(Game.player.global_position, 3.0, "battery"); Game.inv_changed.emit()
	elif id == "clock": Game.take("clock"); _set_clock()
func _play_tape(l: Array) -> void:
	Snd.ui("tape_click", -4.0, 1.0, "SFX"); for i in l: await Snd.say(i, Game.player.head, -6.0)
	Snd.ui("tape_click", -4.0, 0.9, "SFX")
func _set_clock() -> void:
	var p: Vector3 = Game.player.global_position - Game.player.cam.global_basis.z * Vector3(1, 0, 1) * 0.6; var n: RigidBody3D = Game.world.prop("alarm_clock_01", p + Vector3(0, 0.3, 0), 0); n.freeze = false; Snd.ui("wind_key", -10.0, 1.0, "SFX"); var t := Snd.loop_at("clock", n, 6.0, 6.0); await get_tree().create_timer(8.0, false).timeout
	if not is_instance_valid(n): return
	t.queue_free(); Snd.at("alarm", n.global_position, 6.0, 45.0)
	for i in 9: if is_instance_valid(n): Game.make_noise(n.global_position, 42.0, "alarm"); await get_tree().create_timer(1.0, false).timeout
	if is_instance_valid(n): Game.world.act_on(n, "Take the alarm clock", func(): Game.give("clock"); n.queue_free()); n.set_meta("grab", false)
func pause() -> void:
	if pausep: close_all(); return
	var a := _panel(560, 640); pausep = a[0]; _open(); get_tree().paused = true; var v := VBoxContainer.new(); v.position = Vector2(50, 40); v.size = Vector2(460, 560); v.add_theme_constant_override("separation", 6); a[1].add_child(v); _menu(v)
func _menu(v: VBoxContainer) -> void:
	for c in v.get_children(): c.queue_free()
	var h := _label(44, "title", v); h.text = "Holding still"; var l := [["Resume", close_all], ["Settings", func(): settings(v, func(): _menu(v))], ["Restart from checkpoint", func(): close_all(); get_tree().current_scene.retry()], ["Quit to title", func(): close_all(); get_tree().current_scene.to_title()]]
	if get_tree().current_scene.free_roam: l.insert(1, ["Time of day and fog", func(): roam(v)])
	for q in l: var b := Button.new(); b.text = q[0]; b.pressed.connect(q[1]); v.add_child(b); if q == l[0]: b.grab_focus.call_deferred()
func roam(v: VBoxContainer) -> void:
	for c in v.get_children(): c.queue_free()
	var W := Game.world; var h := _label(38, "title", v); h.text = "The farm"
	for q in [["Clear afternoon", "clear"], ["First light", "dawn"], ["Foggy morning", "day"], ["Dusk", "dusk"], ["Night", "night"], ["Deep night", "deep"]]: var b := Button.new(); b.text = q[0]; v.add_child(b); b.pressed.connect(func(): W.set_tod(q[1], 0.0))
	_slider(v, "Fog", 0.0, 3.0, W.fog_mul, func(x): W.fog_mul = x; W._apply()); var c := CheckButton.new(); c.text = "Entities"; c.button_pressed = get_tree().current_scene.roam_entities; c.toggled.connect(func(x): get_tree().current_scene.set_roam_entities(x)); v.add_child(c); var pw := CheckButton.new(); pw.text = "House power"; pw.button_pressed = W.power; pw.toggled.connect(W.set_power); v.add_child(pw); var b := Button.new(); b.text = "Back"; v.add_child(b); b.pressed.connect(func(): _menu(v))
func _slider(v: Node, t: String, a: float, b: float, x: float, f: Callable) -> void:
	var h := HBoxContainer.new(); v.add_child(h); var l := Label.new(); l.text = t; l.custom_minimum_size.x = 190; h.add_child(l); var s := HSlider.new(); s.min_value = a; s.max_value = b; s.step = 0.01; s.value = x; s.custom_minimum_size = Vector2(240, 40); s.size_flags_horizontal = Control.SIZE_EXPAND_FILL; h.add_child(s); s.value_changed.connect(f)
func settings(v: VBoxContainer, back: Callable) -> void:
	for c in v.get_children(): c.queue_free()
	var S: Dictionary = Game.sets; var h := _label(38, "title", v); h.text = "Settings"; var o := HBoxContainer.new(); v.add_child(o); var l := Label.new(); l.text = "Graphics"; l.custom_minimum_size.x = 190; o.add_child(l); var q := Button.new(); var nm := ["Low", "Medium", "High", "Ultra"]; q.text = nm[S.quality]; o.add_child(q); q.pressed.connect(func(): S.quality = (S.quality + 1) % 4; q.text = nm[S.quality]; if Game.world: Game.world.quality())
	for k in [["Look speed", "sens", 0.2, 3.0], ["Volume", "master", 0.0, 1.0], ["Voices", "voice", 0.0, 1.5], ["Brightness", "bright", 0.6, 1.9], ["Field of view", "fov", 60.0, 95.0]]: _slider(v, k[0], k[2], k[3], S[k[1]], func(x): S[k[1]] = x; if k[1] == "bright" and Game.world: Game.world.quality())
	for k in [["Subtitles", "subs"], ["Head movement", "bob"], ["Screen shake", "shake"], ["Invert look", "invert"]]: var c := CheckButton.new(); c.text = k[0]; c.button_pressed = S[k[1]]; c.toggled.connect(func(x): S[k[1]] = x); v.add_child(c)
	var b := Button.new(); b.text = "Back"; v.add_child(b); b.pressed.connect(func(): Game.save_settings(); back.call())
# ---- touch
func _touch() -> void:
	touchc = Control.new(); _full(touchc, root); touchc.draw.connect(func():
		var b := stick_o if stick_id >= 0 else Vector2(190, touchc.size.y - 190); touchc.draw_arc(b, 92, 0, TAU, 48, Color(1, 1, 1, 0.16), 2.0, true); touchc.draw_circle(b + (stick * 70.0 if stick_id >= 0 else Vector2.ZERO), 36, Color(1, 1, 1, 0.12))
		for k in btns: var q: Dictionary = btns[k]; var on_: bool = (k == "run" and run_on) or (k == "breath" and breath_on) or (k == "crouch" and Game.player and Game.player.crouching) or (k == "light" and Game.player and Game.player.light_on); touchc.draw_circle(q.p, q.r, Color(1, 1, 1, 0.22 if on_ else 0.09)); touchc.draw_arc(q.p, q.r, 0, TAU, 40, Color(1, 1, 1, 0.3), 1.6, true); var f: Font = load("res://assets/fonts/uib.ttf"); var w := f.get_string_size(q.t, HORIZONTAL_ALIGNMENT_LEFT, -1, 18).x; touchc.draw_string(f, q.p + Vector2(-w / 2, 6), q.t, HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color(1, 1, 1, 0.75)))
	get_viewport().size_changed.connect(_layout); _layout.call_deferred()
func _layout() -> void:
	var s := root.size; btns = {"use": {"p": Vector2(s.x - 150, s.y - 200), "r": 62.0, "t": "Use"}, "breath": {"p": Vector2(s.x - 300, s.y - 110), "r": 54.0, "t": "Breath"}, "light": {"p": Vector2(s.x - 100, s.y - 350), "r": 44.0, "t": "Light"}, "crouch": {"p": Vector2(s.x - 300, s.y - 245), "r": 42.0, "t": "Crouch"}, "run": {"p": Vector2(360, s.y - 110), "r": 42.0, "t": "Run"}, "throw": {"p": Vector2(s.x - 220, s.y - 350), "r": 40.0, "t": "Throw"}, "bag": {"p": Vector2(s.x - 160, 60), "r": 38.0, "t": "Bag"}, "pause": {"p": Vector2(s.x - 66, 60), "r": 34.0, "t": "II"}}
func _input(e: InputEvent) -> void:
	if not Game.touch or not game_on or Game.busy or Game.cine or touchc == null: return
	if e is InputEventScreenTouch:
		var p: Vector2 = root.get_global_transform_with_canvas().affine_inverse() * e.position
		if e.pressed:
			for k in btns: if p.distance_to(btns[k].p) < btns[k].r * 1.2: _press(k, e.index); get_viewport().set_input_as_handled(); return
			if p.x < root.size.x * 0.42 and stick_id < 0: stick_id = e.index; stick_o = p; stick = Vector2.ZERO
			elif look_id < 0: look_id = e.index
		else:
			if e.index == stick_id: stick_id = -1; stick = Vector2.ZERO
			if e.index == look_id: look_id = -1
			if btns.breath.get("id", -1) == e.index: breath_on = false; btns.breath.id = -1
			if btns.use.get("id", -1) == e.index: Game.player.use_held = false; btns.use.id = -1
		touchc.queue_redraw()
	elif e is InputEventScreenDrag:
		if e.index == stick_id: var p: Vector2 = root.get_global_transform_with_canvas().affine_inverse() * e.position; stick = ((p - stick_o) / 82.0).limit_length(1.0); touchc.queue_redraw()
		else: Game.player.look_by(e.relative * 0.20)
func _press(k: String, i: int) -> void:
	btns[k].id = i; Input.vibrate_handheld(12)
	match k:
		"use": Game.player.use_held = true; Game.player.use()
		"breath": breath_on = true
		"light": Game.player.toggle_light()
		"crouch": Game.player.crouching = not Game.player.crouching
		"run": run_on = not run_on
		"throw": Game.player.drop(true)
		"bag": bag()
		"pause": pause()
	touchc.queue_redraw()
