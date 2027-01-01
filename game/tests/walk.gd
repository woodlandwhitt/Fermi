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
	Game.test = true; m = load("res://main.tscn").instantiate(); add_child(m); while m.S == null or m.load_l.visible: await get_tree().process_frame
	var W = m.W; m.hud.show_game(true); m.hud.black.color.a = 0; Game.cine = false; m.P.freeze = false; m.P.cam.current = true; W.unbolt()
	for k in W.doors: W.doors[k].lock = ""; if k in ["front", "living", "study", "pantry", "cellar", "listen", "crawl", "back", "spare", "sewing", "nell", "parents", "bath", "shed", "stable", "loftL", "loftR", "rear", "smoke"]: W.doors[k].toggle(false, true, true)
	if is_instance_valid(W.things.bar): W.things.bar.queue_free()
	W.things.gate.rotation_degrees.y -= 100.0; await f(130); var G := 0.5; var C := -2.1; var U := 3.42
	await leg("lane to front door", [W.at(13.5, 29.5), W.on(-3.4, 20.0), W.on(-0.9, 8.6), Vector3(-0.9, 0.48, 5.0), Vector3(-0.9, G, 3.2), Vector3(-0.6, G, 0.5)])
	await leg("down the front steps", [Vector3(-0.9, 0.48, 5.0), W.on(-0.9, 8.6)]); await leg("porch steps", [W.on(2.9, 8.6), Vector3(2.9, G, 3.6), Vector3(8.0, G, 2.4), Vector3(2.9, G, 3.6), W.on(2.9, 8.6)])
	await leg("kitchen to back room", [Vector3(-0.6, G, 0.5), Vector3(-0.6, G, -2.6), Vector3(1.1, G, -2.5), Vector3(4.2, G, -2.3), Vector3(4.6, G, -0.55), Vector3(5.9, G, -0.55), Vector3(7.2, G, -1.8)])
	await leg("up the stairs", [Vector3(-0.6, G, 2.6), Vector3(-1.48, G, 2.62), Vector3(-1.48, U, -1.8), Vector3(-0.5, U, -2.6), Vector3(1.2, U, -2.5), Vector3(4.7, U, -2.45), Vector3(5.9, U, -2.6), Vector3(7.2, U, -1.0)])
	await leg("cellar and out", [Vector3(-0.6, G, -2.4), Vector3(-1.48, G, -2.0), Vector3(-1.48, C, 2.9), Vector3(-0.6, C, 2.4), Vector3(-0.6, C, -2.6), Vector3(1.2, C, -2.55), Vector3(2.6, C, -1.0), Vector3(3.6, C, 0.2), Vector3(4.3, C, 0.8), Vector3(4.3, C, 1.5), Vector3(4.3, -1.5, 3.0), Vector3(5.0, -1.5, 5.0), W.on(5.0, 8.4)])
	await leg("back in by the low door", [W.on(5.0, 8.4), Vector3(5.0, -1.5, 5.0), Vector3(4.3, -1.5, 3.0), Vector3(4.3, C, 0.6)])
	await leg("shed", [W.on(-5.4, 12.2), W.shed(Vector3(-1.2, 0.08, 3.4)), W.shed(Vector3(-1.2, 0.08, 1.2)), W.shed(Vector3(-0.95, 0.08, 0.26)), W.shed(Vector3(0.5, 0.08, 0.26)), W.shed(Vector3(1.6, 0.08, 0.9))])
	await leg("shed from the path", [W.on(2.4, 9.6), W.on(-5.2, 13.3), W.shed(Vector3(-3.1, 0.08, -0.2))]) if false else null
	var pa := [W.at(18.6, 34.2)]; for q in W.lay.path: pa.append(W.on(q[0], q[1]))
	pa.append(W.barn(Vector3(-5.2, 0.05, 7.4))); pa.append(W.barn(Vector3(-5.2, 0.05, 5.6))); pa.append(W.barn(Vector3(-6.0, 0.05, 5.0))); pa.append(W.barn(Vector3(-6.0, 0.05, 3.4))); await leg("gate, corn, stable", pa, true)
	await leg("loft", [W.barn(Vector3(-6.0, 0.05, 3.4)), W.barn(Vector3(-5.6, 0.05, -1.0)), W.barn(Vector3(-5.8, 0.05, -5.3)) if false else W.barn(Vector3(-10.0, 0.05, -4.2)), W.barn(Vector3(-9.95, 0.05, -5.3)), W.barn(Vector3(-6.2, 2.75, -5.3)), W.barn(Vector3(-2.0, 2.75, -2.0)), W.barn(Vector3(10.0, 2.75, 0.2)), W.barn(Vector3(0, 2.75, -5.4)), W.barn(Vector3(0, 2.72, -8.4))])
	var bk: Vector3 = W.barn(Vector3(0, 0, -8.4)); await leg("bank to the dishes", [bk, W.on(bk.x, bk.z - 12.0), W.at(-9, 13), W.at(-3, 13.2) if false else W.on(-14.5, 9.6), W.on(-4.0, 9.6), W.on(6.0, 17.0), W.on(10.6, 19.6), W.on(13.0, 13.4)], true)
	await leg("to the cottage", [W.on(-14.5, 5.0), W.on(-16.6, -7.2), W.on(-16.7, -13.0), W.on(-20.0, -17.4), W.homestead.c(1.9, 0.0, 4.9), W.homestead.c(1.9, 0.0, 3.2)], true); await leg("to the white shed", [W.on(8.0, 17.0), W.on(11.9, 23.4), W.on(18.0, 26.4), W.on(24.4, 27.15)], true); await leg("behind the house", [W.on(-9.0, 5.0), W.on(-9.0, -11.0), W.on(3.0, -12.0), W.on(11.0, -9.0), W.on(12.0, 3.0), W.on(12.0, 8.4)], true)
	var wd = W.woods; await leg("back door to the fire", [Vector3(-0.7, G, 0.5), Vector3(-0.9, G, -3.0), Vector3(-0.9, G, -4.9), W.on(-0.9, -8.6, 0.06), W.on(-0.9, -11.0), W.on(0.0, -20.0), W.on(0.4, -26.8)], true)
	var fo := [W.on(0.4, -26.8), W.on(-0.9, -29.8), W.on(-0.4, -32.6)]; for q in range(4, W.lay.foot.size(), 3): fo.append(W.on(W.lay.foot[q][0], W.lay.foot[q][2]))
	fo.append(wd.along(-9.0)); await leg("footpath to the track", fo, true); var tw := []; for x in [-9.0, -16.0, -24.0, -32.0, -40.0, -48.0, -56.0, -64.0]: tw.append(wd.along(x))
	await leg("track west", tw, true); var te := []; for x in [-8.0, -3.0]: te.append(wd.along(x))
	await leg("track east to the log", te, true); m.P.crouching = true; await leg("under the fallen tree", [wd.along(-1.0), wd.along(3.0), wd.along(8.0)]); m.P.crouching = false; var t2 := []; for x in [8.0, 16.0, 24.0, 32.0, 40.0, 50.0, 60.0, 70.0]: t2.append(wd.along(x, 1.2 if x == 32.0 or x == 24.0 else 0.0))
	await leg("track east", t2, true); await leg("the deer stand", [wd.along(22.0), W.on(20.2, -63.0), W.on(20.8, -58.2)]); await leg("up through the field edge", [W.on(26.0, -33.5), W.on(19.0, -31.5), W.on(6.0, -26.0)], true); await leg("the shed with the hooks", [W.on(17.0, 4.4), W.on(19.0, 4.1), wd.smoke_x * Vector3(-2.15, 0.06, 0.35), wd.smoke_x * Vector3(-0.4, 0.06, 0.62)])
	print("ROCKER ", W.things.rocker.global_position, " ", W.dims.Rockingchair_01); print("WALKED"); get_tree().quit()
