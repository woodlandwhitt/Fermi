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
