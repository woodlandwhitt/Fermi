extends Node
## Plays the small moments: the drone, the cottage door, and fetch.
var m: Node
var ok := true
func say(n: String, v: bool, more := "") -> void: print("OK   " if v else "FAIL ", n, "  ", more); ok = ok and v
func secs(s: float) -> void: await get_tree().create_timer(s, false).timeout
func _ready() -> void:
	Game.test = true; m = load("res://main.tscn").instantiate(); add_child(m); while m.S == null or m.load_l.visible: await get_tree().process_frame
	var W = m.W; var P = m.P; var H = W.homestead; var S = m.S; Game.cine = false; Game.busy = false; Game.chapter = 1; P.freeze = false; P.cam.current = true; Game.toast.connect(func(t): print("     toast: ", t)); Game.subtitle.connect(func(w, t, _d): if t != "": print("     say: ", t))
	S.state(1); H.fly(); P.put(W.on(-9.5, 26.0, 0.1), -30.0); await secs(0.1); say("drone is up", H.flying and H.drone.position.y > 1.0, str(H.drone.position)); S._drone(); P.put(W.on(-6.8, 23.5, 0.1), 0.0); await secs(9.0); say("drone fell", not H.flying and H.drone.position.y < W.ground(-6.2, 21.2) + 0.1, str(H.drone.position)); say("sound came back", Snd.hush_goal == 0.0 and not Snd.still); H.look_drone(); await secs(1.5); say("footage", W.things.get("drone_tex") != null or DisplayServer.get_name() == "headless"); m.hud.close_all(); Game.busy = false
	P.put(H.c(-0.3, 0.05, 3.2), H.cy); await secs(0.5); P.cam.force_update_transform(); await get_tree().physics_frame; say("door prompt", P.prompt == "Knock", P.prompt)
	for i in 3: H.knock(0); await secs(1.0); say("busy %d" % i, H.knocking); var t := 0.0; while H.knocking and t < 25.0: await secs(0.1); t += 0.1
	say("three knocks played out", not H.knocking and H.knocks == 3 and Snd.still == false); H.window_show(1.0); await secs(1.4); say("blind goes dark", not H.pane.visible)
	var toy: RigidBody3D = W.things.toy; var cat = W.cat; W.set_power(true); P.put(Vector3(7.3, 0.55, 0.2), 0.0); await secs(0.3); P.grab(toy); await secs(0.4); P.pitch = -20.0; P._aim(); await get_tree().physics_frame; P.drop(true); var t2 := 0.0
	while cat.st == "rest" and t2 < 6.0: await secs(0.1); t2 += 0.1
	say("cat goes", cat.st == "go", "%s toy %s" % [cat.st, toy.global_position]); t2 = 0.0
	while cat.st != "rest" and t2 < 14.0: await secs(0.1); t2 += 0.1
	await secs(0.6); say("cat brought it back", toy.global_position.distance_to(P.global_position) < 1.6, "%.1fs  toy %s  cat %s" % [t2, toy.global_position, cat.position]); P.grab(toy); await secs(0.2); P.drop(false); toy.freeze = false; toy.global_position = Vector3(2.0, 0.7, -2.0); await secs(11.5); say("it came back anyway", cat.slid and toy.global_position.x > 6.0 and toy.global_position.x < 7.2, str(toy.global_position)); P.grab(toy); await secs(0.3); say("can be picked up again", P.held == toy and not toy.freeze)
	print("EXTRAS OK" if ok else "EXTRAS FAILED"); get_tree().quit()
