extends Node
## Plays the small moments: the cottage door, fetch, and what waits in the yard, the barn and the woods.
var m: Node
var ok := true
func say(n: String, v: bool, more := "") -> void: print("OK   " if v else "FAIL ", n, "  ", more); ok = ok and v
func secs(s: float) -> void: await get_tree().create_timer(s, false).timeout
func _ready() -> void:
	Game.test = true; Snd.mute = true; Game.set_meta("fast", true); m = load("res://main.tscn").instantiate(); add_child(m); while m.S == null or m.load_l.visible: await get_tree().process_frame
	var W = m.W; var P = m.P; var H = W.homestead; var S = m.S; Game.cine = false; Game.busy = false; Game.chapter = 1; P.freeze = false; P.cam.current = true; Game.toast.connect(func(t): print("     toast: ", t)); Game.subtitle.connect(func(w, t, _d): if t != "": print("     say: ", t))
	S.state(1); var D = S.dread; var wd = W.woods; W.set_tod("dusk"); D.start(); D.next_t = 9999.0; D.hard_t = 9999.0
	P.put(W.shed(Vector3(10.0, 0.1, 0.0)), 0.0); await secs(0.3); say("face waits behind the glass", D.face != null and D.face.visible); var wy: float = S.face(W.shed(Vector3(6.2, 0.1, 0.0)), W.shed(Vector3(3.7, 1.7, 0.0))); P.put(W.shed(Vector3(6.2, 0.1, 0.0)), wy, 2.0); await secs(5.5); say("and goes when you look", not D.face.visible and D.face_cool > 100.0); await secs(3.0)
	P.put(W.barn(Vector3(2.0, 0.1, 7.6)), W.lay.barn.yaw); await secs(1.0); say("something is over you in the barn", D.ab_cool > 900.0); var a0: Vector3 = D.ab_pos; await secs(6.0); say("and it comes across the boards", D.ab_pos.distance_to(a0) > 3.0, str(D.ab_pos)); W.set_tod("night")
	var sm := func(v: Vector3) -> Vector3: return wd.smoke_x * v
	P.put(sm.call(Vector3(-4.0, 0.1, 0.7)), -90.0); await secs(0.4); say("somebody in one of the coats", D.co_man != null and D.co_man.visible); P.put(sm.call(Vector3(1.5, 0.1, 0.6)), S.face(sm.call(Vector3(1.5, 0.1, 0.6)), sm.call(Vector3(4.0, 0.1, 0.7)))); await secs(3.6); say("it has changed hooks behind you", D.co_moved, str(D.co_man.position)); P.put(sm.call(Vector3(1.5, 0.1, 0.5)), S.face(sm.call(Vector3(1.5, 0.1, 0.5)), sm.call(D.HOOK_B)), 2.0); await secs(1.2); say("it lifts its head", D.co_k > 0.0); await secs(3.0); say("and then it is only a coat", not D.co_man.visible and D.co_left.visible and wd.things_l.visible); await secs(8.5); say("once", Game.flag("coats_done") and D.co_t < 0.0)
	P.put(wd.along(33.0, 0.0, 0.05), S.face(wd.along(33.0), wd.stand)); await secs(0.5); say("somebody in the deer stand", D.sitter != null and D.sitter.visible, str(wd.seat_up)); await secs(2.0); P.put(wd.stand + Vector3(1.0, 0.1, 4.0), 0.0); await secs(0.6); say("nobody in the deer stand", not D.sitter.visible)
	P.put(wd.along(-12.0, 0.0, 0.05), 90.0); m.hud.stick = Vector2(0, -1); for i in 60: P.yaw = S.face(P.global_position, wd.along(-14.5 - i * 0.55)); P._aim(); await secs(0.25)
	m.hud.stick = Vector2.ZERO; say("footsteps behind you", D.ghost > 0.0 or D.g_stops > 0 or D.walk_t < 0.0, "behind by %.1f" % D.ghost)
	P.put(W.on(1.7, -26.0, 0.05), 0.0); wd.stir(); await secs(0.3); say("ash first", Game.flag("ash")); say("then it can be lit", wd.can_light()); wd.stir(); await secs(6.5); say("they are in the firelight", S.crowd.visible and wd.burning > 0.9); await secs(9.0); say("and the dark puts it out", wd.burning < 0.05 and not S.crowd.visible); await secs(3.0)
	D._place(W.on(0, -24), "stand", "blink", P.global_position); await secs(3.4); say("blink clears", D.man_mode == ""); D.stop(); Snd.still = false
	W.rear_mode = "bolt"; P.put(Vector3(1.9, 0.14, -4.78), -90.0); W.doors.rear.use(); say("back door bolted outside", not W.doors.rear.is_open); P.put(Vector3(4.6, 0.22, -4.78), 90.0); W.doors.rear.use(); W.doors.rear.use(); await secs(1.2); say("back door opens from inside", W.doors.rear.is_open); W.doors.rear.toggle(true, true, true)
	P.put(H.c(-0.3, 0.05, 3.2), H.cy); await secs(0.5); P.cam.force_update_transform(); await get_tree().physics_frame; say("door prompt", P.prompt == "Knock", P.prompt)
	for i in 6: H.knock(0); await secs(1.0); say("busy %d" % i, H.knocking or i == 5); var t := 0.0; while H.knocking and t < 25.0: await secs(0.1); t += 0.1
	say("six knocks played out, all different", not H.knocking and H.knocks == 6 and Snd.still == false); var k0 := 0; while H.window_show(0.5): k0 += 1; await secs(0.9)
	say("nobody is behind the blind twice", k0 == 3 and not H.pane.visible, str(k0))
	var toy: RigidBody3D = W.things.toy; var cat = W.cat; W.set_power(true); P.put(Vector3(4.2, 0.55, 1.9), 0.0); await secs(0.3); P.grab(toy); await secs(0.4); P.pitch = -20.0; P._aim(); await get_tree().physics_frame; P.drop(true); var t2 := 0.0
	while cat.st == "rest" and t2 < 6.0: await secs(0.1); t2 += 0.1
	say("cat goes", cat.st == "go", "%s toy %s" % [cat.st, toy.global_position]); t2 = 0.0
	while cat.st != "rest" and t2 < 14.0: await secs(0.1); t2 += 0.1
	await secs(0.6); say("cat brought it back", toy.global_position.distance_to(P.global_position) < 1.6, "%.1fs  toy %s  cat %s" % [t2, toy.global_position, cat.position]); P.grab(toy); await secs(0.2); P.drop(false); toy.freeze = false; toy.global_position = Vector3(-0.45, 0.7, -0.6); await secs(11.5); say("it came back anyway", cat.slid and toy.global_position.x > 2.0 and toy.global_position.x < 2.6, str(toy.global_position)); P.put(Vector3(3.0, 0.55, 1.6), 90.0); await secs(0.2); P.grab(toy); await secs(0.3); say("can be picked up again", P.held == toy and not toy.freeze)
	print("EXTRAS OK" if ok else "EXTRAS FAILED"); get_tree().quit()
