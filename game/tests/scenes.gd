extends RefCounted
## Sets up moments from the story so they can be photographed.
static func look(m, from: Vector3, to: Vector3, pitch := 0.0) -> void: m.P.put(from, m.S.face(from, to), pitch)
static func line(m) -> void:
	var wd = m.W.woods; var S = m.S; var me: Vector3 = wd.along(62.0, -1.3); var tr: Vector3 = m.W.things.tree; var yw := atan2(tr.x - me.x, tr.z - me.z); var rt := Vector3(-cos(yw), 0, sin(yw)); S.crowd.setup(); S.crowd.visible = true
	for i in 12:
		var k: int = i - 5 if i >= 6 else i - 6; var q: Vector3 = me + rt * (k * 0.92) + Vector3(0, 0, 0.06 * sin(i * 2.0)); S.crowd.place(i, q.x, q.z, yw); S.crowd.pose(i, ["stand", "stand_b", "stand_c"][i % 3])
	var nb: Vector3 = S.crowd.people[6].p; S.crowd.place(6, nb.x, nb.z, atan2(me.x - nb.x, me.z - nb.z)); S.crowd.pose(6, "stare"); m.P.put(me + Vector3(0, 0.05, 0), S.face(me, tr) - 76.0, -2.0)
static func deer(m) -> void:
	var wd = m.W.woods; var H = m.S.herd; H.clear(); var eye: Vector3 = wd.along(32.5, 0.0, 0.05)
	for o in [[24.5, 1.0, "stand"], [22.0, -3.0, "four"], [21.0, 4.0, "graze"], [17.0, 0.0, "stand"], [26.5, 3.0, "four"]]:
		var q: Dictionary = H.add(wd.along(o[0], o[1])); q.y = atan2(eye.x - q.p.x, eye.z - q.p.z) + (1.2 if o[2] != "stand" else 0.0); q.n.rotation.y = q.y; q.a.play(o[2], 0.0); q.a.seek(0.5, true); q.n.reset_physics_interpolation()
	H.on = false; look(m, eye, wd.along(22.0))
static func log(m) -> void: var wd = m.W.woods; look(m, wd.along(11.0, 0.3, 0.05), wd.along(3.0), -3.0)
static func sit(m) -> void: var wd = m.W.woods; m.S.coat.seat(wd.seat + Vector3(0, 0.02, 0), wd.pit); wd.light_fire(0.9, true); look(m, m.W.on(-1.9, -36.4, 0.05), Vector3(1.2, 0, -30.5), -4.0)
static func looked(m) -> void: var wd = m.W.woods; m.S.coat.seat(wd.seat + Vector3(0, 0.02, 0), wd.pit); wd.light_fire(0.9, true); m.S.coat.an.play("looked", 0.0); m.S.coat.an.seek(0.9, true); look(m, m.W.on(0.0, -33.9, 0.05), m.S.coat.position, -12.0)
static func chase(m) -> void: m.S.coat.wait_at(m.W.on(-0.3, -17.4), 0.0); m.S.coat.an.play("run", 0.0); m.S.coat.an.seek(0.22, true); look(m, m.W.on(-0.9, -13.2, 0.05), Vector3(-0.3, 0, -17.4))
static func door(m) -> void: m.S.coat.wait_at(Vector3(-0.9, 0.48, -4.55), 0.0); m.P.put(Vector3(-0.9, 0.52, -2.0), 0.0, 1.0)
static func face(m) -> void: var D = m.S.dread; D.on = false; D.make_face(); D.face.visible = true; D.face_lit = 1.0; D.show_face(0.0); look(m, m.W.shed(Vector3(5.7, 0.08, 0.25)), m.W.shed(Vector3(3.7, 1.7, 0.0)), 1.0)
static func face2(m) -> void: var D = m.S.dread; D.on = false; D.make_face(); D.face.visible = true; D.face_lit = 1.0; D.show_face(2.4); look(m, m.W.shed(Vector3(4.95, 0.08, 0.15)), m.W.shed(Vector3(3.7, 1.7, 0.0)), 1.0)
static func stand(m) -> void:
	var wd = m.W.woods; var f: Node3D = load("res://scripts/crowd.gd").make("hunter"); m.W.add_child(f); f.position = wd.seat_up; f.rotation.y = wd.stand_yaw; f.find_children("*", "AnimationPlayer", true, false)[0].play("sit", 0.0); look(m, wd.along(28.0, 0.6, 0.05), wd.stand, 15.0)
static func ring(m) -> void:
	var W = m.W; var wd = W.woods; var c = m.S.crowd; c.setup(); c.visible = true; c.mode = "off"; wd.light_fire(1.0, true); var pit: Vector3 = wd.pit
	for i in 13: var a := PI * 0.62 + TAU * 0.76 * i / 12.0; var r := 5.9 + (i * 5 % 4) * 0.4; var q: Vector3 = wd.clear_of(pit + Vector3(sin(a) * r, 0, cos(a) * r), 0.3); c.place(i, q.x, q.z, atan2(pit.x - q.x, pit.z - q.z)); c.pose(i, "stare")
	look(m, W.on(2.6, -24.6, 0.05), pit, 1.0)
static func smoke(m) -> void: var wd = m.W.woods; look(m, m.W.on(14.6, 0.2, 0.05), wd.smoke_x * Vector3(0, 1.0, 0), 3.0)
static func coats(m) -> void: var wd = m.W.woods; var D = m.S.dread; D.on = false; D.hang(D.HOOK_A, -PI / 2 + 0.16); look(m, wd.smoke_x * Vector3(-1.4, 0.1, 0.45), wd.smoke_x * Vector3(1.06, 0.0, -1.0), -4.0)
static func coats2(m) -> void: var wd = m.W.woods; var D = m.S.dread; D.on = false; D.hang(D.HOOK_B, PI + 0.3); var p: Vector3 = wd.smoke_x * Vector3(1.55, 0.1, 0.35); var to: Vector3 = D.co_man.global_transform.affine_inverse() * p; D.co_n.turn(clampf(atan2(to.x, to.z), -1.9, 1.9), -0.06, 0.32, 0.5); look(m, p, wd.smoke_x * D.HOOK_B, 2.0)
static func seen(m) -> void:
	var W = m.W; var wd = W.woods; wd.turn_chairs(true); wd.light_fire(0.75, true); m.S.dread._place(W.on(wd.pit.x - 0.5, wd.pit.z + 2.1), "reach", "hold", Vector3(-0.9, 0, -4.0), "farmer"); m.P.put(Vector3(1.65, 0.52, -3.1), m.S.face(Vector3(1.65, 0, -3.1), wd.pit), 0.0)
static func t1(m) -> void: m.W.sun.light_energy = 0.62; m.W.sun.shadow_enabled = true
static func t2(m) -> void: m.W.sun.light_energy = 0.62; m.W.sun.shadow_enabled = false
static func t3(m) -> void: m.W.sun.light_energy = 0.0005; m.W.sun.shadow_enabled = true
static func t4(m) -> void: m.W.sun.visible = false; for k in m.W.lamps: m.W.lamps[k].l.shadow_enabled = false; m.W.set_process(false)
static func t5(m) -> void: m.P.lamp.shadow_enabled = false; m.P.set_process(false)
static func nop(_m) -> void: pass
static func drawers(m) -> void:
	for d in m.W.find_children("*", "AnimatableBody3D", true, false): if d is Drawer: d.move(true, 0.01)
static func shut(m) -> void:
	for d in m.W.find_children("*", "AnimatableBody3D", true, false): if d is Drawer: d.move(false, 0.01)
static func cat_ask(m: Node) -> void:
	var C = m.W.grey; C.position = C.MAT + Vector3(0, 0, -0.18); C.rotation.y = PI; C.mode = "x"; C.path = []; C.pose = "paw"; C.turn = 180.0; C.st = "rest"; C.an.play("paw"); C.an.seek(0.3, true); C.an.speed_scale = 0.0
static func cat_porch(m: Node) -> void:
	var C = m.W.grey; C.position = Vector3(3.16, C.F, 4.7); C.rotation.y = 2.4; C.mode = "x"; C.path = []; C.pose = "idle"; C.turn = 140.0; C.st = "rest"; C.an.play("idle")
static func cat_tall(m: Node) -> void:
	var W = m.W; var C = W.grey; C.position = C.BED; C.mode = "x"; C.path = []; C.pose = "crouch"; C.st = "rest"; C.turn = -60.0; C.an.play("crouch")
	var two = load("res://scripts/cat.gd").new(); two.coat = C.coat; two.iris = C.iris; two.glare = 2.4; W.add_child(two); two.setup(C.MAT + Vector3(0, 0, -0.18), 180.0, "paw"); two.an.seek(0.3, true); two.an.speed_scale = 0.0; two.tall = 1.02; two.rotation.x = -0.34
	var l := OmniLight3D.new(); l.light_color = Color(0.62, 0.72, 0.92); l.light_energy = 0.5; l.omni_range = 2.3; l.light_specular = 0.2; two.add_child(l); l.position = Vector3(0.25, 1.85, 0.15)
static func photo(m: Node) -> void: for i in m.W.ptex.size(): m.W.ptex[i].get_image().save_png("/tmp/shots/photo_%d.png" % i)
static func cat_room(m: Node) -> void:
	var C = m.W.grey; C.position = C.BED; C.rotation.y = -1.57; C.mode = "x"; C.path = []; C.pose = "sit"; C.turn = -90.0; C.st = "rest"; C.an.play("sit")
static func aerial(m: Node) -> void:
	m.W.quality_photo(true); m.P.set_process(false); m.P.set_physics_process(false); var c: Camera3D = m.P.cam; c.top_level = true; c.fov = 17.3; c.near = 5.0; c.far = 900.0; c.look_at_from_position(m.PCAM, m.PLOOK); m.hud.post.material.set_shader_parameter("vig", 0.0); m.hud.post.visible = false
static func cats(m: Node) -> void:
	cat_room(m); m.W.grey.position = Vector3(3.5, 0.512, 1.15); m.W.grey.home = Vector3(3.5, 0.512, 1.15); m.W.grey.turn = -150.0; m.W.grey.pose = "crouch"; m.W.grey.an.play("crouch")
static func hands(m) -> void:
	  # two of them, feeding, from where you would be crouching
	var wd = m.W.woods; var H = m.S.herd; H.clear(); H.set_physics_process(false); var eye: Vector3 = wd.along(32.5, 0.0, 0.05); m.P.crouching = true; look(m, eye, wd.along(36.0, 0.1, 0.0), -7.0)
	for o in [[36.3, 0.55, -0.5, "graze"], [38.6, -0.9, 0.7, "four"]]: var q: Dictionary = H.add(wd.along(o[0], o[1])); var d: Vector3 = eye - q.p; q.y = atan2(d.x, d.z) + o[2]; q.n.rotation.y = q.y; q.a.play(o[3], 0.0); q.a.seek(0.6, true); q.a.speed_scale = 0.0
static func cat_mat(m: Node) -> void:
	  # on the mat, looking up, the way she does
	var C = m.W.grey; C.position = C.MAT + Vector3(-0.02, 0, 0.16); C.rotation.y = PI; C.mode = "x"; C.path = []; C.pose = "idle"; C.turn = 180.0; C.st = "rest"; C.an.play("idle"); C.an.seek(0.6, true)
static func quiet(m: Node) -> QuietRooms:
	  # the inside of the cottage
	if m.has_meta("quiet"): return m.get_meta("quiet")
	m.W.things.first_uv = m.first_uv; var q := QuietRooms.new(); m.W.add_child(q); q.build(m.W); m.set_meta("quiet", q); return q
static func quiet_sit(m: Node) -> void: var q := quiet(m); q.sit(true); q.bulb.visible = true; q.open_down()
static func nov(m: Node) -> Node:
	  # the afternoon, without the story running
	if m.has_meta("nov"): return m.get_meta("nov")
	var n = load("res://scripts/november.gd").new(); n.S = m.S; n.W = m.W; n.P = m.P; m.W.things.first_uv = m.first_uv; m.S.add_child(n); m.set_meta("nov", n); n._then(); Game.hud.black.color = Color(0, 0, 0, 0); m.W.quality(); return n
static func nov_kitchen(m: Node) -> void:
	var n := nov(m); var pie: Node3D = n._pie(); m.W.add_child(pie); pie.position = n.PIE; n._mic(); m.W.prop("vintage_radio_transceiver", Vector3(7.62, 1.098, -6.62), -78.0, {"s": 0.55, "dead": 1}); var bk: Node3D = load("res://assets/props/wicker_basket_01.glb").instantiate(); m.W.add_child(bk); bk.position = Vector3(3.72, 0.19, -5.35); bk.scale = Vector3.ONE * 1.35; n._linen(bk)
static func nov_line(m: Node) -> void:
	var n := nov(m); for i in 4: m.W.sheets[i].visible = true
	m.W.wind_hold = 0.0; n._tall(1, 1.0)
static func neg_room(m: Node) -> void:
	  # with a real aerial picture, which this machine is too slow to take
	if m.W.ptex.size() and FileAccess.file_exists("/tmp/shots/aerial.png"): m.W.ptex[0] = ImageTexture.create_from_image(Image.load_from_file("/tmp/shots/aerial.png"))
	quiet(m)
static func neg_card(m: Node) -> void: var n := nov(m); n._card(1.0)
static func pos_card(m: Node) -> void: nov(m).im.material.set_shader_parameter("neg", 0.0)
static func last_shot(m: Node) -> void:
	var n := nov(m); n.card.queue_free(); var W = m.W; for q in W.sheets: q.visible = true
	var mid: Vector3 = (n.spot(1) + n.spot(2)) / 2.0; var ax: Vector3 = W.sheets[1].global_basis.x.normalized(); var nz := Vector3(-ax.z, 0, ax.x); if nz.z > 0.0: nz = -nz
	var bk: Node3D = load("res://assets/props/wicker_basket_01.glb").instantiate(); W.add_child(bk); bk.scale = Vector3.ONE * 1.35; bk.position = W.on(mid.x + nz.x * 1.5, mid.z + nz.z * 1.5, 0.0) + ax * 0.5; m.cam.fov = 46.0; m.cam.look_at_from_position(W.on(mid.x + nz.x * 6.2, mid.z + nz.z * 6.2, 1.25) + ax * 0.9, mid + Vector3(0, -0.15, 0)); m.cam.current = true
static func cave(m: Node) -> Sink:
	  # under the cottonwood, without the story running
	var old: Node = m.S.get_node_or_null("Sink"); if old: return old
	var k := Sink.new(); k.name = "Sink"; k.S = m.S; k.W = m.W; k.P = m.P; m.S.add_child(k); k.set_process(false); k.C = Cave.new(); m.W.add_child(k.C); k.C.build(m.W); k.C.stones(); m.W.cave = k.C; m.W.indoor = 1.0; m.W._amb(); m.W.env.reflected_light_source = Environment.REFLECTION_SOURCE_DISABLED; m.W.env.fog_light_color = Color.BLACK; m.W.env.fog_density = 0.012; m.W.env.fog_height_density = 0.0; m.W.env.volumetric_fog_enabled = false
	m.P.cam.far = 70.0; k.D = Deck.new(); m.P.cam.add_child(k.D); m.P.deck = k.D; k.D.on = true; k.D.full = 0.55; k._him(); return k
static func cave_dim(m: Node) -> void: cave(m).D.full = 0.22
static func cave_lit(m: Node) -> void: cave(m).D.full = 0.55
static func cave_loud(m: Node) -> void:
	var k := cave(m); k.D.full = 1.25; k.C.said = Vector4(0, 170, -80, 1.3); for l in k.big: l.visible = true; l.light_energy = 2.6
	k.day_l.light_energy = 7.0; var H = m.S.hush; H.visible = true; H.an.play("idle_out", 0.0); H.position = k.C.at(13, Cave.SINK, -78); H.rotation.y = PI; H.reset_physics_interpolation()
static func cave_torch(m: Node) -> void:
	  # the light going down
	var k := cave(m); k.D.worn = false; k.D.full = 0.0; k._drowned(); k.C.planks.map(func(q): q.visible = false); var sp := SpotLight3D.new(); k.C.add_child(sp); sp.light_energy = 16.0; sp.spot_range = 13.0; sp.spot_angle = 34.0; sp.position = Vector3(0.3, -6.9, -12.6); sp.rotation = Vector3(-1.4, 0.6, 0); var o := OmniLight3D.new(); k.C.add_child(o); o.position = sp.position; o.light_energy = 2.3; o.omni_range = 4.6; o.light_color = Color(0.86, 0.95, 0.8)
static func cave_ear(m: Node) -> void:
	  # one of them, close to
	var k := cave(m); k.D.worn = false; k.D.full = 0.5; var e: Mesh = load("res://assets/world/cave_ear.glb").instantiate().find_children("*", "MeshInstance3D", true, false)[0].mesh
	for i in 3: var n := MeshInstance3D.new(); n.mesh = e; n.material_override = k.C.ear_m; k.C.add_child(n); n.position = Vector3(-0.12 + 0.12 * i, 1.6, -0.9); n.rotation_degrees.y = [0.0, 50.0, 180.0][i]; n.scale = Vector3.ONE * 1.4
static func ruth_steps(m: Node) -> void: nov(m); m.W.doors.cellar.is_open = false; m.W.doors.cellar.leaf.rotation_degrees.y = 0.0
static func ruth(m: Node) -> void: if m.S.get_node_or_null("N") == null: nov(m)
static func cave_face(m: Node) -> void:
	var k := cave(m); k.D.full = 0.20; var H = m.S.hush; H.visible = true; H.heed.active = true; H.an.play("listen", 0.0); H.an.advance(0.1); m.P.put(k.C.at(12.9, k.C.ground(12.9, -61.6) - 170.0 + 0.03, -61.6), -90.0, 7.0); m.P.eye = 1.6; m.P.head.position.y = 1.6; k.D.back = 1.0; k._near(H, 0.42, 0.0); H.reset_physics_interpolation()
static func cave_tape(m: Node) -> void:
	  # the last thing on the recording
	var k := cave(m); k.D.on = false; k.D.worn = false; k.cans.visible = false; k.neck.turn(0.0, -0.42); var y: float = k.walt.global_position.y; var H = m.S.hush; H.visible = true; H.an.play("listen", 0.0); H.position = Vector3(13.55, k.C.ground(13.55, 170.0 * 0.0 - 85.75), -85.75); var w: Vector3 = k.walt.global_position - H.position; H.rotation.y = atan2(w.x, w.z); H.yaw = H.rotation.y; H.heed.tilt = 0.35; H.reset_physics_interpolation(); k.flash_l.visible = true; k.flash_l.light_energy = 6.0 * 0.5
	m.P.put(Vector3(13.34, y + 1.27 - 1.6, -87.75), 180.0); k.stage = 9
static func cave_climb(m: Node) -> void:
	var k := cave(m); k.D.on = true; k.D.full = 0.4; k.day_l.light_energy = 7.0; var H = m.S.hush; H.visible = true; H.an.play("charge", 0.0); H.an.seek(0.4, true); H.position = k.C.at(20.6, -4.6, -81.2); H.rotation.y = 1.0; H.reset_physics_interpolation()
static func yard_end(m: Node) -> void:
	var W = m.W; W.set_tod("dawn"); m.P.cam.far = 420.0; var K: Node = m.S.crowd; K.setup(); K.visible = true; K.mode = "off"; for q in [[3.4, 15.6, 11], [-0.6, 12.0, 0], [-2.6, 16.4, 1], [1.4, 18.8, 2], [-5.4, 13.0, 3], [-6.4, 18.0, 4], [-1.6, 21.4, 5], [-9.6, 15.0, 6], [-10.6, 20.0, 7], [4.6, 21.6, 8], [-5.2, 23.4, 9], [-13.0, 17.6, 10], [-3.8, 10.4, 12]]: K.place(q[2], q[0], q[1], atan2(-2.0 - q[0], 4.0 - q[1]))
	var her: Node3D = load("res://scripts/crowd.gd").make("ruth"); W.add_child(her); her.position = W.on(4.5, 14.7); her.rotation.y = atan2(-2.0 - 4.5, 4.0 - 14.7); her.reset_physics_interpolation()

# ---------------------------------------------------------------- Chapter Seven
static func a7(m) -> Answer:
	var q = m.S.get_node_or_null("A7"); if q: return q
	var a := Answer.new(); a.name = "A7"; m.S.add_child(a); a.set_up(); a.set_physics_process(false); a.stage = "film"; a.H.set_physics_process(false); return a
static func a7_it(a, p: Vector3, to: Vector3, pose: String, t := 0.5) -> void:
	var H = a.H; H.visible = true; H.position = p; H.yaw = atan2(to.x - p.x, to.z - p.z); H.rotation.y = H.yaw; H.an.play(pose, 0.0); H.an.seek(t, true); H.heed.active = true; H.heed.want = 0.0; H.reset_physics_interpolation()
static func a7_round(m) -> void: var a := a7(m); a._round("stare"); m.P.put(a.start_at(), 90.0, 2.0)
static func a7_hush(m) -> void: var a := a7(m); a._round("hush"); m.P.put(a.start_at(), 90.0, 2.0)
static func a7_past(m) -> void: var a := a7(m); a._round("hush"); var me: Vector3 = a.start_at(); a7_it(a, m.W.on(me.x - 0.55, me.z + 1.15), me, "listen"); m.P.put(me, 153.0, 14.0)
static func a7_hub(m) -> void: var a := a7(m); a._hub(); a7_it(a, m.W.on(-2.0, 12.5), a.start_at(), "walk_out"); m.P.put(a.start_at(), 90.0, 2.0)
static func a7_ring(m) -> void:
	var a := a7(m); a._close_round(); a.ang = PI * 0.5; for i in 2: m.W.aim_dish(i, 0.5)
	m.P.put(m.W.on(a.mid.x - 0.4, a.mid.z + 1.1, 0.05), -100.0, 12.0); a.H.position = m.W.on(a.mid.x + 3.55, a.mid.z); for i in 3: a._stuck(0.01, 0.9)
	a.H.an.play("charge", 0.0); a.H.an.seek(0.1, true)
static func a7_talk(m) -> void:
	var a := a7(m); a._mic(); m.W.doors.crawl.toggle(true, true, true); a7_it(a, Vector3(4.85, -2.1, 2.9), a.DESK, "walk_in", 0.3); m.W.lamps.listen.e = 0.9; m.P.put(a.DESK, 172.0, 0.0)
static func a7_desk(m) -> void:
	var a := a7(m); a._mic().get_meta("lamp").visible = true; var g := Sink.crystal(); m.W.add_child(g); g.position = Vector3(6.02, -2.1 + 0.634 + 0.26, -1.05); var l := OmniLight3D.new(); m.W.add_child(l); l.position = Vector3(5.72, -1.18, -1.05); l.light_color = Color(1.0, 0.52, 0.22); l.omni_range = 2.6; l.light_energy = 0.9; m.P.put(a.DESK, -90.0, -24.0)
static func a7_here(m) -> void:
	var a := a7(m); a.H.visible = true; a.H.an.play("idle_in", 0.0); a.H.an.seek(0.5, true); m.W.lamps.listen.e = 0.3; m.P.put(a.DESK, -90.0, -6.0); var e: Vector3 = a.DESK + Vector3(0, 1.6, 0); for i in 3: a.head_at(e + Vector3(0.50, 0.02, 0.40), e + Vector3(0.1, 0, 0))
static func a7_morning(m) -> void:
	var a := a7(m); m.W.set_tod("clear"); m.W.fog_mul = 0.3; m.W._apply(); var c = load("res://scripts/crowd.gd"); c.wake(a.her, "ruth"); for i in 13: c.wake(a.K.people[i].n, a.K.KIND[i])
	a._place_awake(); m.P.put(m.W.on(5.2, 7.9, 0.05), 150.0, 2.0); a.H.visible = false
static func a7_stars(m) -> void:
	a7_morning(m); var a := a7(m); var W = m.W; W.env.fog_sky_affect = 0.0; W.env.volumetric_fog_enabled = false; W.sky.set_shader_parameter("sun_glow", 0.12); W.sky.set_shader_parameter("stars", 5.0); W.sky.set_shader_parameter("clouds", 0.0); W.sky.set_shader_parameter("top", W.cur.top.lerp(Color(0.012, 0.03, 0.085), 0.9)); W.sky.set_shader_parameter("hor", W.cur.hor.lerp(Color(0.10, 0.15, 0.24), 0.9)); W.sun.light_energy *= 0.42; W.env.ambient_light_energy *= 0.55; for i in 13: a.K.pose(i, "hush")
	a.an(a.her).play("hush", 0.0); m.P.put(W.on(2.9, 11.3, 0.05), 155.0, 12.0)
static func a7_maul(m) -> void: var a := a7(m); a._hub(); m.W.aim_dish(0, 1.0); a.maul = a._maul(); m.W.add_child(a.maul); a.maul.position = m.W.on(5.75, 16.95, 0.0); a.maul.rotation_degrees = Vector3(0, 30, -13)
static func a7_held(m) -> void: var a := a7(m); a._hub(); a.maul = a._maul(); m.P.cam.add_child(a.maul); a.maul.scale = Vector3.ONE * 0.9; a.maul.transform = Transform3D(Basis.from_euler(Vector3(-0.5, 0.25, -0.22)), Vector3(0.33, -0.86, -0.50)); var h = m.W.things.dish[0].h; h.rotation_degrees += Vector3(38, -22, 30); m.P.put(m.W.on(5.4, 18.0, 0.05), 180.0 + 150.0, 4.0); a7_it(a, m.W.on(7.6, 14.0), Vector3(5.4, 0, 18.0), "listen")
static func a7_squat(m) -> void: var a := a7(m); var p: Vector3 = m.W.on(6.2, 18.4, 0.05); a7_it(a, m.W.on(6.2, 17.15), p, "squat"); m.P.put(p, 0.0, -12.0)
static func a7_house(m) -> void: var a := a7(m); m.W.set_tod("day"); a.K.off(); a.her.visible = false; a7_it(a, Vector3(-0.5, 0.5, -1.4), Vector3(-0.5, 0, 5.0), "idle_in"); a.H.heed.want = 1.2; m.P.put(Vector3(-0.9, 0.53, 2.1), -6.0, 2.0)
static func a7_shh(m) -> void: var a := a7(m); m.W.set_tod("day"); a.K.off(); a.her.visible = false; a7_it(a, Vector3(-0.45, 0.5, -1.0), Vector3(-0.5, 0, 5.0), "shh", 1.9); m.P.put(Vector3(-0.5, 0.53, 0.6), 0.0, 8.0)
static func a7_year(m, i: int) -> void:
	var a := a7(m); var W = m.W; a.K.off(); a.her.visible = false; W.set_power(false); m.cam.current = true; var d: Vector3 = W.things.dish[0].n.global_position; Snd.hush = 0.0; Snd.hush_goal = 0.0; for i_ in 2: W.things.dish[i_].h.position = Vector3(0.55 if i_ else -0.55, 0.24, 0.35); W.things.dish[i_].h.rotation_degrees = Vector3(78, 40 * i_ - 20, 14)
	m.cam.fov = 40.0; m.cam.look_at_from_position(W.on(d.x + 4.4, d.z + 3.7, 1.15), Vector3(1.6, 2.5, 3.0)); a._year(i)
static func a7_year0(m) -> void: a7_year(m, 0)
static func a7_year1(m) -> void: a7_year(m, 1)
static func a7_year2(m) -> void: a7_year(m, 2)
static func a7_year3(m) -> void: a7_year(m, 3)
static func a7_visit(m) -> void:
	var a := a7(m); var W = m.W; a.K.off(); a.her.visible = false; Snd.hush = 0.0; W.set_power(false); W.set_tod("dusk"); W.fog_mul = 1.9; W._apply(); W.things.suv.visible = false; a._beam(); W.doors.front.leaf.rotation_degrees.y = W.doors.front.swing
	a.F.person("nellold", "hush", Vector3(-2.75, 0.48, 5.22), atan2(1.9, 7.0), true); a7_it(a, Vector3(-2.98, 0.06, 4.30), Vector3(-0.75, 0, 12.4), "shh", 1.9); m.cam.current = true; m.cam.fov = 26.0; m.cam.look_at_from_position(W.on(-0.78, 12.2, 1.6), Vector3(-2.64, 2.1, 5.4))
static func a7_stand(m) -> void: var a := a7(m); a._hub(); m.P.put(m.W.on(5.2, 21.7, 0.05), m.S.face(Vector3(5.2, 0, 21.7), Vector3(-3.0, 0, 0)), 4.0); a7_it(a, m.W.on(4.65, 20.5), Vector3(5.2, 0, 21.7), "listen", 0.5)
static func a7_gap(m) -> void: var a := a7(m); a._hub(); a.H.visible = false; m.P.put(m.W.on(7.2, 19.0, 0.05), m.S.face(Vector3(7.2, 0, 19.0), Vector3(5.2, 0, 21.7)), -2.0)
static func a7_gone(m) -> void:
	var a := a7(m); m.W.set_tod("clear"); a.H.visible = false; for i in 13: if i != 11: a.K.people[i].n.visible = false
	a._pair(); load("res://scripts/crowd.gd").wake(a.her, "ruth"); a.her.position = Vector3(-2.8, 0.43, 7.0); a.her.rotation.y = atan2(5.4, 12.7); a.her.reset_physics_interpolation(); m.P.put(m.W.on(5.2, 21.7, 0.05), m.S.face(Vector3(5.2, 0, 21.7), Vector3(-3.0, 0, 0)), 4.0)
static func a7_listen(m) -> void: var a := a7(m); a._hub(); a._lean(); m.P.put(m.W.on(a.H.position.x - 1.2, a.H.position.z + 0.9, 0.05), m.S.face(Vector3(a.H.position.x - 1.2, 0, a.H.position.z + 0.9), a.H.position), 14.0)
static func a7_lid(m) -> void:
	var a := a7(m); var W = m.W; a._hub(); a._lean(); var me: Vector3 = W.on(a.H.position.x - 1.2, a.H.position.z + 0.9, 0.05); a7_it(a, a.H.position, me, "shh", 1.9); W.sky.set_shader_parameter("lid_dir", Vector3(0.55, 0.0, 0.84)); W.sky.set_shader_parameter("lid", 0.5); a7_thin(W); m.P.put(me, m.S.face(me, a.H.position), 18.0)
static func a7_lid2(m) -> void: var a := a7(m); var W = m.W; a._hub(); a._look_up(); a.H.visible = false; W.sky.set_shader_parameter("lid_dir", Vector3(0.55, 0.0, 0.84)); W.sky.set_shader_parameter("lid", 0.50); a7_thin(W); m.P.put(W.on(1.0, 9.6, 0.05), 200.0, 12.0)
static func a7_thin(W) -> void: W.env.volumetric_fog_enabled = false; W.env.fog_sky_affect = 0.0; W.env.fog_density *= 0.30; W.env.fog_height_density *= 0.3; W.env.ambient_light_energy *= 0.7
# ---------------------------------------------------------------- the birds
static func birds(m) -> void:
	var B = m.W.homestead.buzz; Game.chapter = 1; B.set_process(false); var c: Vector3 = m.W.on(3.0, 14.0); B.visible = true
	for v in B.birds:
		v.n.visible = false; v.f.visible = true; var a: float = v.i * 0.8; v.f.position = c + Vector3(cos(a) * (3.0 + v.i * 0.5), 5.0 + v.i * 0.7, sin(a) * (3.0 + v.i * 0.5)); v.f.rotation = Vector3(0, a + 1.5, 0.25); B._wings(v.f, [0.24, 0.9, -0.5, 0.24][v.i % 4], [0.05, 0.3, -0.3, 0.05][v.i % 4])
static func meal(m) -> void:
	var B = m.W.homestead.buzz; Game.chapter = 1; B.dead.visible = true; for i in 4: var v: Dictionary = B.birds[i]; v.st = 3; v.f.visible = false; v.n.visible = true; v.n.position = B.meal + Vector3(cos(i * 1.7), 0, sin(i * 1.7)) * 1.2; v.n.position.y = m.W.ground(v.n.position.x, v.n.position.z); v.n.reset_physics_interpolation()
