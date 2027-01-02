extends Node
## Springs every fright in the game once, in a place where it can really happen, and checks that it ends and cleans up after itself.
var m: Node
var bad := 0
var D: Node
var P: Node
var W: Node
func say(n: String, v: bool, more := "") -> void:
	if not v: bad += 1
	print("OK   " if v else "FAIL ", n, "  ", more)
func secs(s: float) -> void: await get_tree().create_timer(s, false).timeout
func frames(n: int) -> void: for i in n: await get_tree().physics_frame
func look_round(t: float, done: Callable) -> float:   # turns slowly on the spot, the way anybody would
	var k := 0.0
	while k < t and not done.call(): await get_tree().physics_frame; k += get_physics_process_delta_time(); P.yaw += 95.0 * get_physics_process_delta_time(); P.pitch = 0.0; P._aim()
	return k
func _what(p: Vector3) -> String:
	var c: Vector3 = P.cam.global_position; var h: Dictionary = W.get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(c, c + (p - c) * 0.97, 1, [P.get_rid()])); return "-" if h.is_empty() else "%s at %s" % [h.collider.name, h.position.snapped(Vector3.ONE * 0.01)]
func tidy() -> void: D._dismiss(); D.face_t = -1.0; Snd.still = false; Game.cine = false; P.freeze = false; P.cam.top_level = false; P.cam.transform = Transform3D(); m.S.crowd.off(); Game.hud.black.color.a = 0.0; Snd.fear = 0.0; D.next_t = 9999.0; D.hard_t = -1.0
func _ready() -> void:
	Game.test = true; Snd.mute = true; Game.set_meta("fast", true); m = load("res://main.tscn").instantiate(); add_child(m); while m.S == null or m.load_l.visible: await get_tree().process_frame
	W = m.W; P = m.P; var S = m.S; D = S.dread; Game.cine = false; Game.busy = false; Game.chapter = 1; P.freeze = false; P.cam.current = true; Game.flags["god"] = true; S.state(1); W.set_tod("night"); W.set_power(true); for k in W.lamps: W.lamps[k].on = true; W._lamp(k)
	Game.give("flashlight"); P.charge = 1.0; P.light_on = true; Game.flags["said_n101"] = true; for k in W.doors: if W.doors[k].lock != "": W.doors[k].lock = ""
	D.start(); tidy(); var only := OS.get_cmdline_user_args(); var go := func(k: String) -> bool: return only.is_empty() or k in only
	var AT: Array = [Vector3(-2.9, 0.52, 3.4), Vector3(-1.2, 0.52, 2.6), Vector3(-0.5, 0.52, -0.4), Vector3(-3.3, 0.52, -0.8), Vector3(2.4, 0.52, 0.6), Vector3(4.8, 0.52, -2.3), Vector3(5.0, 0.2, -5.0), Vector3(7.1, 0.2, -8.0), Vector3(-0.6, 3.44, -0.5), Vector3(-0.7, 3.44, 1.3), Vector3(-1.3, 3.44, 4.0), Vector3(-3.1, 3.44, 2.4), Vector3(-3.1, 3.44, -0.4), Vector3(2.0, 3.44, -1.4), Vector3(4.6, 3.44, -1.0), Vector3(1.5, 3.44, 1.0), Vector3(0.03, 6.1, 0.6), Vector3(-0.6, -2.08, 2.0), Vector3(1.9, -2.08, -1.6), Vector3(4.6, -2.08, 0.6)]
	for q in [[-2.0, 12.0], [-4.0, 17.5], [3.0, 20.0], [-1.0, -14.0], [6.0, -19.0], [-20.0, 10.0], [-14.0, 24.0], [-1.0, 13.5], [-8.6, 11.0], [-2.0, 9.5]]: AT.append(W.on(q[0], q[1], 0.05))
	AT.append(W.woods.along(10.0, 0.0, 0.05)); AT.append(W.woods.along(-8.0, 0.0, 0.05))
	for k in ["nell", "parents", "sewing", "bath", "spare", "study", "pantry"]: if W.doors.has(k) and not W.doors[k].is_open: W.doors[k].toggle(true, true, true)
	# ---- can you really see somebody standing at each window, from inside the room?
	if go.call("windows"):
		for w in D.WIN: var o: Vector3 = w[0] - w[1] * 1.9; P.put(Vector3(o.x, w[0].y - 1.50, o.z), 0.0); await frames(2); P.yaw = S.face(P.global_position, w[0] + w[1]); P.pitch = 0.0; P._aim(); D._place(w[0] + w[1] * 0.5, "press", "hold", w[0] - w[1] * 9.0, "boy", {"y": w[0].y - 1.5}); await frames(4); var e: Vector3 = D._eyes(); say("window at %s" % str(w[0]), D.clear_to(e + D.man.basis.z * 0.46) and D.view(e), "face at %s  in view %s  clear %s  blocked by %s" % [e.snapped(Vector3.ONE * 0.01), D.view(e), D.clear_to(e + D.man.basis.z * 0.46), _what(e + D.man.basis.z * 0.46)]); tidy()
	if go.call("peeks"):
		for q in [["peek_parents", [Vector3(-0.6, 3.44, -2.6), Vector3(-0.6, 3.44, -0.5), Vector3(-0.7, 3.44, 1.3)]], ["peek_nell", [Vector3(-0.7, 3.44, 2.2), Vector3(-0.6, 3.44, -0.5), Vector3(-1.2, 3.44, 4.0)]], ["peek_den", [Vector3(5.0, 0.2, -6.4), Vector3(7.1, 0.2, -7.9), Vector3(5.0, 0.2, -4.8)]], ["peek_hall", [Vector3(-2.9, 0.52, 3.4), Vector3(-0.5, 0.52, 3.0), Vector3(-4.4, 0.52, 2.4)]], ["top_of_stairs", [Vector3(-1.68, 0.52, 2.3), Vector3(-1.68, 0.52, 1.6), Vector3(-1.68, 1.6, 0.2)]], ["feet", [Vector3(1.9, -2.08, -1.6), Vector3(4.6, -2.08, 0.6)]]]:
			for t in D.tricks: if t[0] == q[0]: t[5].call(P.global_position)
			await frames(20); var e: Vector3 = D._eyes()
			for p in q[1]: P.put(p, S.face(p, e)); P.pitch = rad_to_deg(atan2(e.y - p.y - 1.6, Vector2(e.x - p.x, e.z - p.z).length())); P._aim(); await frames(2); D.man_seen = 0.0; D.man_t = 0.0; print("     %s from %s: face %s  %s" % [q[0], p, e.snapped(Vector3.ONE * 0.01), _what(e + D.man.basis.z * 0.12)])
			tidy()
	for q in D.tricks:
		if not go.call(q[0]): continue
		if q[0] == "birds_up": W.homestead.buzz.flushed = 0.0; W.homestead.buzz._sit("spring"); W.homestead.buzz.plan_t = 999.0
		var ok := false
		for p in AT:
			if W.inside(p + Vector3(0, 0.6, 0)) != q[2]: continue
			for y in [0.0, 90.0, 180.0, 270.0]:
				P.put(p, y); await frames(2); if q[4].call(P.global_position, W.space_at(P.global_position + Vector3(0, 0.6, 0))): ok = true; break
			if ok: break
		if not ok: say(q[0], false, "nowhere it can happen"); continue
		var n0: int = Game.seen.size(); Game.seen.append(q[0]); var at: Vector3 = P.global_position; q[5].call(at); var ran: bool = true; await secs(0.15); var showed: bool = D.man_mode != ""; if q[0] in ["peek_parents", "top_of_stairs", "peek_den"]: P.put({"peek_parents": Vector3(-0.6, 3.44, -2.9), "top_of_stairs": Vector3(-1.68, 0.52, 1.6), "peek_den": Vector3(5.0, 0.2, -6.4)}[q[0]], 0.0)
		var t: float = await look_round(3.0, func(): return false)
		if q[0] == "chairs": P.put(Vector3(4.6, 0.2, -4.9), 200.0); await secs(1.0)
		t += await look_round(44.0, func(): return D.man_mode == "" and not Snd.still and not Game.cine)
		if Game.seen.size() == n0: ran = false
		say(q[0], D.man_mode == "" and not Snd.still and not Game.cine, "%s%.1fs  at %s%s" % ["somebody, " if showed else "", t, at.snapped(Vector3.ONE * 0.1), "" if ran else "   (thought better of it)"]); tidy(); await secs(0.4)
	# ---- what each hiding place has in it
	for h in W.hides:
		if not go.call("hide") and not go.call(h[0]): continue
		tidy(); P.put(h[2] + Vector3(0, 0.05, 0), 0.0); await frames(3); var e0: int = D.extras.size(); P.hide_in(h[1], h[3], h[2], h[4], h[0]); await secs(13.5); var t := 0.0; while (Game.cine or D.man_mode != "") and t < 12.0: await secs(0.25); t += 0.25
		say("hide: " + h[0], "hid_" + h[0] in Game.seen and not Game.cine and D.man_mode == "" and D.extras.size() <= e0 and P.hidden and Game.hud.black.color.a < 0.05, "%s cine %s mode '%s' hidden %s" % ["seen" if "hid_" + h[0] in Game.seen else "NOTHING HAPPENED", Game.cine, D.man_mode, P.hidden]); P.leave_hide(); await secs(1.2); say("   and out again", not P.hidden and not P.freeze)
	if go.call("special"):
		tidy(); P.put(W.things.doghouse.transform * Vector3(0.1, 0.1, 2.0), 0.0); await D.doghouse(); say("the dog's shed", not Game.cine and D.man_mode == "" and not P.cam.top_level)
		tidy(); P.put(Vector3(-2.3, 6.1, 1.6), 90.0); for i in 6: await D.horn(); say("horn %d" % i, not P.freeze and not Snd.still)
		tidy(); W.set_tod("deep"); P.put(Vector3(4.9, 3.45, 4.75), 180.0); await secs(0.6); var g: Vector3 = W.on(0.5, 30.0, 1.4); var t := 0.0
		while t < 40.0 and (D.bal >= 0 or t < 1.0):
			P.yaw = 180.0 if D.bal >= 5 else S.face(P.global_position, g if fposmod(t, 2.4) < 1.3 or D.bal == 4 else Vector3(4.0, 0, -9.0)); P.pitch = -3.0 if D.bal < 5 else -48.0; P._aim(); await get_tree().physics_frame; t += get_physics_process_delta_time()
		say("the gap from the balcony", D.bal == -1 and "gap" in Game.seen and not S.crowd.visible and not Snd.still, "%.1fs bal %d" % [t, D.bal])
		tidy(); var c: Vector3 = W.things.swings[0].n.global_position; P.put(W.on(c.x + 16.0, c.z + 4.0, 0.05), 0.0); await secs(1.0); var s1: int = D.sw; P.put(W.on(c.x + 7.0, c.z + 3.0, 0.05), S.face(W.on(c.x + 7.0, c.z + 3.0), c)); await secs(7.0); say("the swings", s1 == 1 and D.sw == 2 and not Snd.still, "%d then %d" % [s1, D.sw])
		tidy(); P.put(W.homestead.hole + Vector3(3.0, 0.3, 3.0), 0.0); for i in 22: await secs(1.0); print("     dog ", D.dog, " t %.2f" % D.dog_t, " on ", D.on, " d %.1f" % P.global_position.distance_to(W.homestead.hole))
		say("the same bark", D.dog >= 7, str(D.dog))
		tidy(); var dr: Drawer = null; for d in W.find_children("*", "", true, false): if d is Drawer and d.has_meta("first") and "sink" in str(d.get_meta("prompt", "")).to_lower(): dr = d
		if dr: P.put(Vector3(6.6, 0.2, -7.5), 0.0); dr.use(); await secs(11.0); say("under the sink", not Snd.still)
	if go.call("yard"):
		tidy(); D.stop(); W.set_tod("night"); var H = S.hush; H.start(W.on(-21.0, 3.5), "yard"); say("a mind for the yard", H.mind != null and H.mind.n > 30, "%d places" % H.mind.n); var t := 0.0; var moved := 0.0; var last: Vector3 = H.position; var near := 99.0; var into := 0; P.put(W.on(4.0, 17.5, 0.05), 0.0)
		while t < 60.0:
			await get_tree().physics_frame; var dt := get_physics_process_delta_time(); t += dt; moved += H.position.distance_to(last); last = H.position; near = minf(near, H.position.distance_to(P.global_position)); if W.inside(H.position + Vector3(0, 0.8, 0)) or W.space_at(H.position + Vector3(0, 0.8, 0)) in ["barn", "stable", "shed"]: into += 1
			if fmod(t, 0.5) < dt and t > 8.0: Game.make_noise(P.global_position, 7.0 + 6.0 * float(int(t) % 7 == 0), "step")
			if H.st in [H.OFF, H.KILL]: break
		say("it walks the yard", moved > 15.0 and into < 30, "%.0f m, nearest %.1f m, %d frames in a building, %.0fs" % [moved, near, into, t]); H.stop()
	if go.call("greycat"):   # she comes to the glass, she comes in, and then there is another one
		tidy(); D.stop(); D.on = false; S.hush.stop(); W.set_tod("night"); Game.chapter = 2; var C = W.grey; var dn: Door = W.doors.den; var near := func(p: Vector3, r: float) -> bool: return Vector2(C.position.x - p.x, C.position.z - p.z).length() < r
		P.put(Vector3(2.9, 0.52, 1.5), 0.0); P.yaw = S.face(P.global_position, C.MAT); P.pitch = -12.0; P._aim(); var t := 0.0; while t < 14.0 and not (C.mode == "ask" and C.st == "rest"): await secs(0.25); t += 0.25
		say("the grey cat comes to the glass", C.mode == "ask" and near.call(C.MAT, 0.4), "%.1fs  %s  facing %.0f" % [t, C.position, wrapf(rad_to_deg(C.rotation.y), -180, 180)]); await secs(5.0); dn.toggle(); t = 0.0; while t < 16.0 and not (C.mode == "in" and C.st == "rest"): await secs(0.25); t += 0.25
		say("she comes in to the fire", near.call(C.BED, 0.3), "%.1fs %s" % [t, C.position]); dn.toggle(); await secs(2.0); P.put(Vector3(2.6, 0.52, 0.7), 0.0); P.yaw = S.face(P.global_position, C.MAT); P.pitch = -12.0; P._aim(); C.in_t = 60.0; t = 0.0; var top := 0.0; var came := false
		while t < 40.0 and (not came or C.busy): await frames(2); t += 2.0 / 60.0; if C.two: came = true; top = maxf(top, (C.two.sk.global_transform * C.two.sk.get_bone_global_pose(C.two.hb)).origin.y - 0.5)
		await secs(4.0); say("the other one", came and C.two == null and not Snd.still and "cat_two" in Game.seen and C.smear.visible and Game.hud.black.color.a < 0.05 and top > 1.3, "%.1fs, her head got to %.2f m off the boards" % [t, top])
		Game.seen.erase("cat_two"); C.in_t = 60.0; C.pose = "sit"; t = 0.0; while t < 20.0 and C.two == null: await secs(0.1); t += 0.1
		await secs(1.0); dn.toggle(); t = 0.0; while t < 20.0 and (C.busy or C.two): await secs(0.25); t += 0.25
		await secs(1.0); say("open the door to it", C.two == null and not dn.is_open and not Snd.still and not C.busy, "%.1fs" % t)
	if go.call("lures"):   # throw something, make a step somewhere else, and see how long it goes on believing you
		tidy(); D.stop(); W.set_tod("night"); var H = S.hush; Hush.trust = {}; H.start(Vector3(-0.5, 0.5, -0.4), "house", H.ROAM); var was := []; var went := []
		for i in 5:
			var you: Vector3 = [Vector3(5.0, 0.5, 1.5), Vector3(-4.6, 0.5, 4.4), Vector3(7.1, 0.2, -8.0)][i % 3]; P.put(you, 0.0); await frames(2); was.append(snappedf(H.believe("drop"), 0.01)); var st0: int = H.st; Game.make_noise(Vector3(-3.3, 0.5, -2.4), 16.0, "drop"); went.append(H.st != H.LISTEN); await secs(2.0); Game.make_noise(you, 30.0, "creak"); await secs(1.0); H.st = H.ROAM; H.reflex = 0.0; H.position = Vector3(-0.5, 0.5, -0.4); H.path = []
		say("it stops falling for thrown things", was[0] > 0.7 and was[4] < 0.36 and not went[4], str(was) + str(went)); H.stop()
	print("TRICKS OK" if bad == 0 else "TRICKS FAILED %d" % bad); get_tree().quit()
