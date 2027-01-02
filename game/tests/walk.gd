extends Node
## Walks the farm on foot, with the real controls, and says where it gets stuck.
var m
func hit() -> String:
	var o := ""; var P = m.P
	for i in P.get_slide_collision_count(): var c = P.get_slide_collision(i); var n: Node = c.get_collider(); for k in c.get_collision_count(): o += "[%s/%s at %s n %s d %.3f] " % [n.get_parent().name, n.name, c.get_position(k).snapped(Vector3.ONE * 0.001), c.get_normal(k).snapped(Vector3.ONE * 0.01), c.get_depth()]
	return o + " vel %s floor %s wall %s ceil %s" % [P.velocity.snapped(Vector3.ONE * 0.01), P.is_on_floor(), P.is_on_wall(), P.is_on_ceiling()]
func f(n: int) -> void: for i in n: await get_tree().physics_frame
func leg(n: String, pts: Array, run := false) -> bool:
	var P = m.P; P.put(pts[0] + Vector3(0, 0.05, 0), 0); await f(12); var ok := true; m.hud.run_on = run
	for i in range(1, pts.size()):
		var t := 0; var q: Vector3 = pts[i]; var last := P.global_position as Vector3; var still := 0
		while Vector2(P.global_position.x - q.x, P.global_position.z - q.z).length() > 0.28:
			var d: Vector3 = q - P.global_position; P.yaw = rad_to_deg(atan2(-d.x, -d.z)); P._aim(); m.hud.stick = Vector2(0, -1); await f(1); t += 1
			if t % 45 == 0:
				if P.global_position.distance_to(last) < 0.12: still += 1
				last = P.global_position
			if still > 2 or t > 3000: ok = false; break
		if absf(P.global_position.y - q.y) > 0.75 and ok: ok = false; print("  wrong level at ", i, " y ", snapped(P.global_position.y, 0.01), " want ", snapped(q.y, 0.01))
		if not ok: print("STUCK ", n, " leg ", i, " at ", P.global_position.snapped(Vector3.ONE * 0.01), " going to ", q.snapped(Vector3.ONE * 0.01), " by ", hit()); break
	m.hud.stick = Vector2.ZERO; if ok: print("OK ", n, " ended ", P.global_position.snapped(Vector3.ONE * 0.01))
	return ok
func _ready() -> void:
	Game.test = true; Snd.mute = true; m = load("res://main.tscn").instantiate(); add_child(m); while m.S == null or m.load_l.visible: await get_tree().process_frame
	var W = m.W; m.hud.show_game(true); m.hud.black.color.a = 0; Game.cine = false; m.P.freeze = false; m.P.cam.current = true; W.unbolt()
	for k in W.doors: W.doors[k].lock = ""; if not k in ["porch", "back", "kennel"]: W.doors[k].toggle(false, true, true)
	W.doors.back.toggle(false, true, true); W.doors.kennel.toggle(false, true, true)
	if is_instance_valid(W.things.bar): W.things.bar.queue_free()
	W.things.gate.rotation_degrees.y -= 100.0; await f(130); var G := 0.5; var C := -2.1; var U := 3.42; var A := 6.07; var KF := 0.18
	await leg("lane to the front door", [W.on(-14.2, 30.5), W.on(-9.2, 23.0), W.on(-5.9, 21.9), W.on(-5.9, 19.2), W.on(-3.4, 11.0), W.on(-2.8, 8.9), Vector3(-2.8, 0.42, 6.4), Vector3(-2.8, G, 4.4), Vector3(-1.4, G, 2.7)])
	await leg("down the front steps", [Vector3(-2.8, 0.42, 6.2), W.on(-2.8, 9.6)]); await leg("porch steps up", [W.on(1.4, 8.8), Vector3(1.4, G, 4.6), Vector3(5.6, G, 4.4)]); await leg("porch steps down", [Vector3(5.6, G, 4.4), Vector3(1.4, G, 4.6), W.on(1.4, 8.8)])
	await leg("round the ground floor", [Vector3(-1.3, G, 2.5), Vector3(-0.38, G, 1.5), Vector3(-0.45, G, -0.4), Vector3(-0.6, G, -2.95), Vector3(-2.2, G, -2.98), Vector3(-3.2, G, -2.7), Vector3(-3.35, G, -0.6), Vector3(-3.35, G, 0.5), Vector3(-4.05, G, 0.85), Vector3(-4.15, G, 2.0), Vector3(-2.9, G, 3.5), Vector3(-0.9, G, 2.3), Vector3(0.6, G, 2.1), Vector3(1.7, G, 1.9), Vector3(2.2, G, -0.4), Vector3(2.3, G, -2.2), Vector3(0.6, G, -2.3), Vector3(-0.5, G, -2.3)])
	await leg("kitchen and entry", [Vector3(4.6, G, -2.4), Vector3(5.0, KF, -4.5), Vector3(7.1, KF, -5.1), Vector3(7.1, KF, -7.7), Vector3(6.1, KF, -7.9), Vector3(4.4, KF, -7.9), Vector3(4.42, KF, -6.4), Vector3(4.5, KF, -5.0), Vector3(3.3, KF, -4.8), W.on(1.2, -4.9)]); await leg("patio to the kitchen", [W.on(0.8, -7.0), W.on(1.8, -4.8), Vector3(4.2, KF, -4.8), Vector3(5.0, KF, -4.4), Vector3(5.0, G, -3.0)])
	await leg("side door and its steps", [Vector3(7.2, KF, -4.6), Vector3(7.62, KF, -3.77), Vector3(7.6, KF, -2.2), Vector3(7.62, KF, -0.95), W.on(7.7, 1.4), W.on(8.9, 3.0)]); await leg("up the side steps", [W.on(8.8, 2.4), W.on(7.7, 1.2), Vector3(7.62, KF, -0.95), Vector3(7.6, KF, -2.6)])
	await leg("UP THE STAIRS", [Vector3(-1.68, G, 2.2), Vector3(-1.68, G, 1.3), Vector3(-1.68, U, -2.7), Vector3(-0.6, U, -2.6)]); await leg("down the stairs", [Vector3(-0.6, U, -2.6), Vector3(-1.68, U, -2.85), Vector3(-1.68, G, 1.6), Vector3(-1.3, G, 2.6)])
	await leg("upstairs rooms", [Vector3(-0.6, U, -2.62), Vector3(-2.2, U, -2.98), Vector3(-3.2, U, -2.5), Vector3(-3.1, U, -0.3), Vector3(-3.2, U, -2.5), Vector3(-2.2, U, -2.98), Vector3(-0.6, U, -2.62), Vector3(0.6, U, -2.6), Vector3(1.5, U, -1.9), Vector3(3.0, U, -1.75), Vector3(3.7, U, -2.56), Vector3(4.7, U, -2.0), Vector3(4.75, U, 1.0), Vector3(4.95, U, 3.1), Vector3(4.7, U, 4.4), Vector3(2.4, U, 4.3)])
	await leg("Nell's room and the bath", [Vector3(-0.6, U, -0.5), Vector3(-0.78, U, 1.25), Vector3(-1.2, U, 2.3), Vector3(-2.2, U, 2.6), Vector3(-3.1, U, 3.2)]); await leg("bath", [Vector3(-0.6, U, 0.35), Vector3(0.6, U, 0.35), Vector3(1.3, U, 1.1), Vector3(2.3, U, 1.9)])
	await leg("UP TO THE ATTIC", [Vector3(-1.3, U, 4.2), Vector3(-0.9, U, 4.92), Vector3(0.03, U, 4.95), Vector3(0.03, A, 1.2), Vector3(0.03, A, 0.6), Vector3(3.2, A, 0.6), Vector3(0.0, A, 0.2), Vector3(-1.5, A, 0.1), Vector3(-3.9, A, 0.2)]); await leg("down from the attic", [Vector3(0.03, A, 0.6), Vector3(0.03, U, 4.9), Vector3(-1.2, U, 4.6)])
	await leg("DOWN TO THE CELLAR", [Vector3(-0.6, G, -2.95), Vector3(-1.68, G, -2.9), Vector3(-1.68, C, 1.4), Vector3(-1.6, C, 2.1), Vector3(-0.6, C, 2.0), Vector3(-0.55, C, -2.5), Vector3(-0.6, C, 2.0), Vector3(-2.9, C, 3.3), Vector3(-3.6, C, -0.6)]); await leg("up from the cellar", [Vector3(-1.6, C, 2.1), Vector3(-1.68, C, 1.4), Vector3(-1.68, G, -2.7), Vector3(-0.7, G, -2.95)])
	await leg("OUT UNDER THE PORCH", [Vector3(-0.55, C, -2.5), Vector3(0.6, C, -2.5), Vector3(1.8, C, -2.2), Vector3(2.6, C, -1.0), Vector3(4.6, C, -0.6), Vector3(4.6, C, 1.4), Vector3(4.8, C, 2.6), Vector3(4.8, C, 3.1), Vector3(4.8, -1.6, 4.1), Vector3(5.2, -1.6, 5.3), W.on(5.2, 7.4)]); await leg("back in by the low door", [W.on(5.2, 7.6), Vector3(5.2, -1.6, 5.3), Vector3(4.8, -1.6, 4.1), Vector3(4.8, C, 2.6), Vector3(4.6, C, 1.0)])
	await leg("spring house", [W.on(-2.8, 9.6), W.on(-5.6, 13.0), W.shed(Vector3(-1.2, 0.08, 3.6)), W.shed(Vector3(-1.2, 0.08, 1.2)), W.shed(Vector3(-0.95, 0.08, 0.26)), W.shed(Vector3(0.5, 0.08, 0.26)), W.shed(Vector3(1.6, 0.08, 0.9))])
	var pa := [W.at(18.6, 34.2)]; for q in W.lay.path: pa.append(W.on(q[0], q[1]))
	pa.append(W.barn(Vector3(-7.15, 0.05, 7.6))); pa.append(W.barn(Vector3(-7.15, 0.05, 5.6))); pa.append(W.barn(Vector3(-7.15, 0.05, 4.2))); await leg("gate, corn, stable", pa, true)
	await leg("UP TO THE LOFT", [W.barn(Vector3(-7.15, 0.05, 4.2)), W.barn(Vector3(-7.0, 0.05, 1.8)), W.barn(Vector3(-9.9, 0.05, 0.2)) if false else W.barn(Vector3(-4.0, 0.05, 1.6)), W.barn(Vector3(-3.3, 0.05, -3.2)), W.barn(Vector3(-10.7, 0.05, -3.4)), W.barn(Vector3(-10.6, 0.05, -5.9)), W.barn(Vector3(-6.4, 2.75, -5.87)), W.barn(Vector3(-4.0, 2.75, -2.0)), W.barn(Vector3(10.0, 2.75, 0.2)), W.barn(Vector3(-0.3, 2.75, -5.0)), W.barn(Vector3(-0.3, 2.72, -8.4))]); await leg("down from the loft", [W.barn(Vector3(-6.2, 2.75, -5.87)), W.barn(Vector3(-10.7, 0.05, -5.87)), W.barn(Vector3(-10.7, 0.05, -3.6))])
	var bk: Vector3 = W.barn(Vector3(-0.3, 0, -8.4)); await leg("down the hill to the dishes", [bk, W.on(bk.x, -14.6), W.on(-24.0, -15.6), W.on(-20.6, -12.0), W.on(-20.0, 6.0), W.on(-11.0, 10.0), W.on(-4.0, 9.6), W.on(3.4, 14.6), W.on(4.0, 18.4), W.on(10.6, 18.8), W.on(14.4, 13.4)], true)
	await leg("to the cottage", [W.on(-19.6, 5.0), W.on(-20.6, -7.2), W.on(-20.4, -14.0), W.on(-20.6, -17.8), W.homestead.c(1.9, 0.0, 5.1), W.homestead.c(1.9, 0.0, 3.2)], true); var ws := func(x: float, y: float, z: float) -> Vector3: return W.wagon_x * Vector3(x, y, z)
	await leg("the white shed's steps", [W.on(12.0, 20.0), W.on(19.0, 24.0), ws.call(-2.2, 0.3, 4.6) if false else ws.call(0.45, 0.3, 4.9), ws.call(0.45, 0.0, 3.2), ws.call(0.45, 0.0, 0.6), ws.call(-2.4, 0.0, 1.4)], true); await leg("into the dog's run", [W.on(16.0, 10.0), W.on(18.6, 11.8), W.on(21.6, 11.6), W.on(23.2, 9.4), W.on(22.4, 15.4)])
	await leg("behind the house", [W.on(-8.2, 8.6), W.on(-7.3, 2.0), W.on(-7.6, -4.6), W.on(-8.0, -11.0), W.on(3.0, -11.6), W.on(9.4, -11.0), W.on(9.7, -3.0), W.on(9.2, 3.4), W.on(8.0, 7.2)], true); await leg("under the shelter", [W.on(17.6, -7.2), W.on(14.8, -7.0), W.on(13.1, -5.6), W.on(12.6, -2.0)])
	var wd = W.woods; await leg("back door to the fire", [Vector3(4.6, KF, -4.8), W.on(1.8, -4.8), W.on(0.6, -7.4), W.on(0.4, -11.0), W.on(0.2, -20.0), W.on(0.4, -26.8)], true)
	var fo := [W.on(0.4, -26.8), W.on(-0.9, -29.8), W.on(-0.4, -32.6)]; for q in range(4, W.lay.foot.size(), 3): fo.append(W.on(W.lay.foot[q][0], W.lay.foot[q][2]))
	fo.append(wd.along(-9.0)); await leg("footpath to the track", fo, true); var tw := []; for x in [-9.0, -16.0, -24.0, -32.0, -40.0, -48.0, -56.0, -64.0]: tw.append(wd.along(x))
	await leg("track west", tw, true); var te := []; for x in [-8.0, -3.0]: te.append(wd.along(x))
	await leg("track east to the log", te, true); m.P.crouching = true; await leg("under the fallen tree", [wd.along(-1.0), wd.along(3.0), wd.along(8.0)]); m.P.crouching = false; var t2 := []; for x in [8.0, 16.0, 24.0, 32.0, 40.0, 50.0, 60.0, 70.0]: t2.append(wd.along(x, 1.2 if x == 32.0 or x == 24.0 else 0.0))
	await leg("track east", t2, true); await leg("the deer stand", [wd.along(22.0), W.on(20.2, -63.0), W.on(20.8, -58.2)]); await leg("up through the field edge", [W.on(26.0, -33.5), W.on(19.0, -31.5), W.on(6.0, -26.0)], true); await leg("the shed with the hooks", [W.on(17.0, 4.0), W.on(19.0, 3.8), wd.smoke_x * Vector3(-2.15, 0.06, 0.35), wd.smoke_x * Vector3(-0.4, 0.06, 0.62)])
	var T: Transform3D = W.things.treehouse.transform; m.P.put(T * Vector3(3.9, 0.1, 0.0), 0.0); await m.P.climb(T * Vector3(3.55, 0.05, 0.0), T * Vector3(2.75, 1.55, 0.0), T * Vector3(1.75, 2.43, 0.0), W.lay.thouse.yaw + 90.0); await f(20); print("OK " if absf(m.P.global_position.y - (T * Vector3(0, 2.4, 0)).y) < 0.2 else "STUCK ", "UP THE CLIMBING WALL ", m.P.global_position); await leg("tree house", [T * Vector3(1.75, 2.43, 0.0), T * Vector3(0.3, 2.43, 0.0), T * Vector3(-0.6, 2.43, 0.5)])
	print("ROCKER ", W.things.rocker.global_position, " ", W.dims.Rockingchair_01); print("WALKED"); get_tree().quit()
