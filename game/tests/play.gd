extends Node
## A robot that plays the story from the first line to the last, and complains if it gets stuck.
var m
var last := ""
var T := 0.0
var now := ""
func step(n: String) -> void: last = n; T = 0.0; print("STEP ", n)
func _process(dt: float) -> void:
	T += dt; if m and m.hud: if (m.hud.urge and not deaf) != Input.is_action_pressed("breath"): Input.action_press("breath") if m.hud.urge and not deaf else Input.action_release("breath")
	if T > (150.0 if not "doom" in OS.get_cmdline_user_args() and not "slow" in OS.get_cmdline_user_args() else 400.0): print("STUCK after ", last, " flags ", Game.flags.keys()); get_tree().quit(1)
func f(n: int) -> void: for i in n: await get_tree().physics_frame
func act(b) -> void: var a = b.get_meta("act"); await a.call()
func go(p: Vector3, y := 0.0) -> void: m.P.put(p, y); await f(6)
func shut() -> void: if Game.busy: m.hud.close_all(); await f(3)
func _ready() -> void:
	Game.test = true; Snd.mute = true; Game.objective.connect(func(x): now = x; print("   goal: ", x)); Game.subtitle.connect(func(a, b, c): if b != "": print("   say: ", b.left(60))); m = load("res://main.tscn").instantiate(); add_child(m); while m.S == null or m.load_l.visible: await get_tree().process_frame
	step("built"); var W = m.W; var S = m.S
	if "crash" in OS.get_cmdline_user_args(): await deaths(); return
	if "five" in OS.get_cmdline_user_args(): await m.to_menu(); await f(10); m.start(5); Game.test = not "slow" in OS.get_cmdline_user_args(); await five(); print("PLAYED FIVE"); get_tree().quit(); return
	if "seven" in OS.get_cmdline_user_args():   # every ending, one after another
		await m.to_menu(); await f(10); m.start(7); Game.test = not "slow" in OS.get_cmdline_user_args(); var all := ["answer", "silence", "stand", "listen"].filter(func(k): return k in OS.get_cmdline_user_args()); if all.is_empty(): all = ["answer", "silence", "stand", "listen"]
		for k in all:
			if k != all[0]: Game.flags.clear(); Game.chapter = 0; m.S.begin(7)
			await seven(k); print("ENDING ", k, " seen: ", Game.ends)
		print("PLAYED SEVEN"); get_tree().quit(); return
	for k in ["rush", "fusefirst", "tapefirst", "wander", "dark"]: if k in OS.get_cmdline_user_args(): await m.to_menu(); await f(10); m.start(1); Game.test = false; await odd(k); print("ODD OK ", k); get_tree().quit(); return
	if "fall" in OS.get_cmdline_user_args(): await m.to_menu(); await f(10); m.start(7); Game.test = false; await fall(); print("FELL OK"); get_tree().quit(); return
	if "doom" in OS.get_cmdline_user_args(): await m.to_menu(); await f(10); m.start(6); Game.test = false; await doom(); print("DOOMED OK"); get_tree().quit(); return
	if "six" in OS.get_cmdline_user_args(): await m.to_menu(); await f(10); m.start(6); Game.test = not "slow" in OS.get_cmdline_user_args(); await six(); print("PLAYED SIX"); get_tree().quit(); return
	if "four" in OS.get_cmdline_user_args(): await m.to_menu(); await f(10); m.start(4); Game.flags["god"] = true; while Game.chapter != 4: await f(1)
	if "four" in OS.get_cmdline_user_args(): Game.flags["god"] = true; await four(); step("end"); print("PLAYED FOUR"); get_tree().quit(); return
	step("menu"); await m.to_menu(); await f(10); step("intro"); m.start(0); while Game.chapter != 1 or Game.cine: await f(1)
	step("ch1 start"); Game.flags["god"] = true; await f(40); await go(Vector3(-2.8, 0.45, 6.4)); await W.doors.front.use(); await f(20); W.pot(0); W.pot(1); await f(20); Game.give("housekey"); Game.set_flag("housekey"); step("key"); await f(30); W.doors.front.use(); await f(10); W.doors.front.use(); await f(60); step("inside"); await go(Vector3(-1.6, 0.55, 2.9)); W.flip("hall"); await f(60)
	await act(W.things.photo); await f(30); await shut(); await act(W.things.answer); await f(200); await act(W.things.torch); await f(30); assert(Game.has("flashlight")); m.P.toggle_light(); step("light"); await go(Vector3(-3.4, 0.55, 3.2)); await f(120)
	m.hud.bag(); await f(5); await shut(); await go(Vector3(6.2, 0.25, -4.9)); await act(W.things.fusebox); await f(60); step("fusebox"); await go(W.on(-2.6, 19.0)); await f(60); await go(W.on(-2.6, 16.2)); await f(260); step("turkeys")
	for b in W.find_children("fishermans_hat*", "StaticBody3D", true, false): await act(b)
	await f(30); print("hat ", Game.has("hat")); W.doors.shed.use(); await f(60); await go(W.shed(Vector3(1.5, 0.2, 0.8))); Game.set_flag("toolbox"); await f(260); print("fuse ", Game.has("fuse")); W.doors.shed.use(); await f(30); step("shed"); await go(Vector3(-0.6, 0.55, 0.4)); await act(W.things.photo); await f(20); await shut(); await go(Vector3(6.2, 0.25, -4.9)); await act(W.things.fusebox); await f(60); step("power"); print("tv ", W.tv_on); await f(60); W.toggle_tv(); await f(30); await act(W.things.player1); await f(200); while Game.chapter != 2: await f(1)
	step("ch2"); await f(300); await S.wait(1); W.clock_open(); step("clock"); await f(300); print("cellarkey ", Game.has("cellarkey")); W.doors.cellar.use(); await f(5); W.doors.cellar.use(); await f(60); await go(Vector3(-1.5, -2.05, 2.2)); step("cellar"); await f(60); await go(Vector3(-4.2, -2.05, -2.0)); await go(Vector3(3.0, -2.05, -1.9)); await act(W.things.nagra); await f(120); await act(W.things.nagra2); await f(120)
	Game.set_flag("tally"); await f(400); step("phone"); while W.doors.crawl.lock != "": Game.set_flag("phone_up"); await f(5)
	step("hatch ok"); W.doors.crawl.use(); while Game.chapter != 3: await f(1)
	step("ch3"); await f(60); await go(W.at(18.9, 35.0)); W.use_gate(); await f(60); step("gate"); m.P.toggle_light() if not m.P.light_on else null; await go(W.at(-10, 60)); await f(300); step("counted"); await go(W.barn(Vector3(-7.15, 0.15, 6.2))); await f(20); W.doors.stable.use(); await f(20); await act(W.things.barn_tape); await f(30); m.P.light_on = false; await go(W.barn(Vector3(-6.2, 2.85, -5.8))); await f(60); step("loft"); await go(W.barn(Vector3(10, 2.85, 0))); await act(W.things.crank); await f(200); print("crank ", Game.has("crank")); W.lift_bar(); await f(60); await go(W.barn(Vector3(-0.3, 2.9, -8.8))); step("bar"); await f(60); await go(W.on(7.4, 14.2)); step("dishes"); await f(500); step("signal"); await f(300); await go(W.on(14.0, 12.0)); while Game.chapter != 4: await f(1)
	await four()
	await five(); await six(); await seven("answer"); step("end"); await f(60); print("PLAYED THROUGH. rafter ", S.rafter.st, " hush ", S.hush.st); get_tree().quit()
## Chapter Four on its own, with real controls where it matters.
func four() -> void:
	var W = m.W; var S = m.S; var P = m.P; var wd = W.woods; step("ch4"); while Game.cine or P.freeze: await f(1)
	step("awake in the line"); await go(wd.along(58.0, 2.5, 0.05)); await f(60); await go(wd.along(52.0, 1.0, 0.05)); await f(120); step("first deer"); await go(wd.along(45.0, 0.0, 0.05), 90.0); P.crouching = false; var t := 0
	while S.herd.rising == 0 and t < 1500: await f(1); t += 1
	print("   it stood after ", t, " frames, deer ", S.herd.L.size()); await f(260); P.crouching = true; t = 0
	while S.herd.rising > 0 and t < 1500: await f(1); t += 1
	print("   it got down after ", t); await f(420); P.crouching = false; step("log"); await go(wd.along(16.0, 0.0, 0.05), 90.0); await f(60); P.crouching = true; await go(wd.along(wd.log_x - 3.2, 0.0, 0.05), 90.0); await f(40); print("   deer ", S.herd.L.size(), " standing ", S.herd.rising); P.crouching = false; await f(200); print("   standing ", S.herd.rising); P.crouching = true; await f(200); print("   standing ", S.herd.rising)
	await go(wd.along(-8.4, -1.0, 0.05), 180.0); await f(60); P.crouching = false; step("footpath"); await go(W.on(-4.0, -46.0, 0.05), 180.0); await f(120); await go(W.on(-2.4, -38.0, 0.05), 180.0); await f(200); await go(W.on(-0.9, -34.9, 0.05), 180.0); step("by the fire"); t = 0
	while S.coat.st != S.coat.RUN and t < 2500: await f(1); t += 1
	print("   it runs after ", t, " at ", S.coat.position.snapped(Vector3.ONE * 0.1)); await f(90); print("   then ", S.coat.position.snapped(Vector3.ONE * 0.1)); await go(Vector3(5.2, 0.25, -5.0)); step("door"); while not Game.flag("end"): await f(1)
## Chapter Five. Goes where Ruth would go, and presses whatever there is to press.
func five() -> void:
	while m.S.get_node_or_null("November") == null: await f(1)
	var W = m.W; var P = m.P; var nov = m.S.get_node("November"); step("ch5"); await f(30); var hs = W.homestead; await go(hs.c(-0.28, 0.05, 4.2), rad_to_deg(hs.cot.basis.get_euler().y)); await press(nov, "door"); while W.space_at(P.global_position + Vector3.UP) != "padded": await f(1)
	step("in the cottage"); await f(60); await walls(nov); await go(nov.Q.at(0, 0.03, -3.0)); await f(20); await go(nov.Q.at(0, 0.03, -7.6)); await f(30); for b in nov.Q.prints.slice(0, 3): await act(b); await f(10); await shut()
	step("pictures"); await press(nov, "negative"); while not Game.ruth: await f(1)
	step("she is Ruth"); await f(30); print("   bag ", Game.inv, " in the ", W.space_at(P.global_position + Vector3.UP)); await press(nov, "pie"); await press(nov, "oven"); await go(Vector3(4.6, 0.25, -5.2)); await press(nov, "basket"); step("washing"); await go(W.on(8.6, -17.6, 0.05), 180.0); await press(nov, "sheet 1"); await press(nov, "sheet 2")
	step("dog"); while not now.begins_with("1:46"): await f(1)
	await go(W.on(19.0, 11.5, 0.05), -90.0); while not now.begins_with("1:52"): await f(1)
	await go(W.on(8.6, -17.6, 0.05), 180.0); await press(nov, "sheet 3"); while not Game.flag("to_house"): await f(1)
	step("house"); await go(Vector3(-1.4, 0.55, -1.2)); await W.doors.cellar.use(); while not Game.flag("answered"): await f(1)
	await go(Vector3(-1.5, 3.47, 2.6)); await f(10); await W.doors.nell.use(); while not Game.flag("at_nell"): await f(1)
	step("last sheet"); while not now.begins_with("2:08"): await f(1)
	await go(W.on(8.6, -17.6, 0.05), 180.0); await press(nov, "sheet 4"); while Game.ruth: await f(1)
	step("back"); print("   bag ", Game.inv, " sheets ", W.sheets.map(func(q): return q.visible)); while Game.cine or P.freeze: await f(1)
	await go(nov.Q.at(0, 0.03, -4.4)); await f(30); await go(nov.Q.at(0, 0.03, -1.4)); while nov.Q.down.get_meta("leaf").rotation_degrees.y > -90.0: await f(1)
	step("down"); await go(nov.Q.at(-1.1, -0.1, -3.17), 90.0); for i in 400: P.velocity = Vector3(-1.5, P.velocity.y, 0); P.move_and_slide(); await f(1); if Game.flag("end5"): break
	print("   went down to ", P.global_position.y - 80.0); while not Game.flag("end5"): await f(1)
func press(nov, n: String) -> void:
	while nov.job_b == null or not is_instance_valid(nov.job_b): await f(1)
	var b: Node3D = nov.job_b; var o: Vector3 = m.P.global_position; var best := ""; var at: Vector3 = b.global_position; m.P.velocity = Vector3.ZERO
	for k in 12:   # somewhere round it, standing on the ground, there has to be a place where you can aim at it
		var q: Vector3 = at + Vector3(sin(k * TAU / 12.0), 0, cos(k * TAU / 12.0)) * 1.15; var in_: bool = at.y > 60.0 or m.W.inside(at); q.y = (80.02 if at.y > 60.0 else (0.22 if in_ else m.W.ground(q.x, q.z) + 0.05)); if n == "door": q.y = at.y - 1.0
		var d: Vector3 = at - (q + Vector3(0, 1.6, 0)); m.P.put(q, rad_to_deg(atan2(-d.x, -d.z)), rad_to_deg(atan2(d.y, Vector2(d.x, d.z).length()))); await f(5); if m.P.target == b and m.P.global_position.distance_to(q) < 0.25: best = str(q.snapped(Vector3.ONE * 0.1)); break
	print("   press ", n, ": ", b.get_meta("prompt"), " aimed from ", best) if best != "" else print("FAIL cannot aim at ", n); m.P.global_position = o; await act(b); await f(4)
## Chapter Six, on her own feet: along the cable, from the steps to his chair, and then up the roots.
func toward(p: Vector3, r := 0.45) -> void:
	var P = m.P; var t := 0.0; var best := 1e9
	while true:
		var d := Vector2(p.x - P.global_position.x, p.z - P.global_position.z); if d.length() < r: break
		if P.freeze or Game.cine or m.S.dying:
			m.hud.stick = Vector2.ZERO; t = 0.0; best = 1e9; await f(1)
			if P.global_position.z < p.z - 0.3: break
		else:
			P.yaw = rad_to_deg(atan2(-d.x, -d.y)); P._aim(); m.hud.stick = Vector2(0, -1); t += 0.0166; if d.length() < best - 0.05: best = d.length(); t = 0.0
			if t > 3.0: print("FAIL stopped at ", (P.global_position - Cave.O).snapped(Vector3.ONE * 0.1), " on the way to ", (p - Cave.O).snapped(Vector3.ONE * 0.1)); await go(p + Vector3(0, 0.1, 0)); break
			await f(1)
	m.hud.stick = Vector2.ZERO
func press6(sk, n: String) -> void:
	while sk.job_b == null or not is_instance_valid(sk.job_b) or m.P.freeze: await f(1)
	var b: Node3D = sk.job_b; var at: Vector3 = b.global_position; var best := ""
	for k in 16:
		var q: Vector3 = at + Vector3(sin(k * TAU / 16.0), 0, cos(k * TAU / 16.0)) * 1.25; q.y = sk.C.ground(q.x, q.z) + 0.04; var d: Vector3 = at - (q + Vector3(0, 1.6, 0)); m.P.put(q, rad_to_deg(atan2(-d.x, -d.z)), rad_to_deg(atan2(d.y, Vector2(d.x, d.z).length()))); await f(5)
		if m.P.target == b and m.P.global_position.distance_to(q) < 0.3: best = str((q - Cave.O).snapped(Vector3.ONE * 0.1)); break
	print("   press ", n, " aimed from ", best) if best != "" else print("FAIL cannot aim at ", n); await act(b); await f(4)
func six() -> void:
	while m.S.get_node_or_null("Sink") == null: await f(1)
	var sk = m.S.get_node("Sink"); var P = m.P; step("ch6"); while sk.low == null or P.freeze: await f(1)
	Game.flags["god"] = true; var L: PackedVector3Array = sk.C.line; var i := 0; while L[i].z > -0.6: i += 1
	var walked := 0; while i < L.size() and L[i].z > -84.6:
		var p: Vector3 = Cave.O + L[i]; if p.z < P.global_position.z + 0.4 or L[i].z < -69.0: P.crouching = L[i].z < -20.2 and L[i].z > -25.6; await toward(p)
		walked += 1; i += 6
		if walked % 12 == 0: print("   at ", (P.global_position - Cave.O).snapped(Vector3.ONE * 0.1), " light ", snappedf(sk.D.glow, 0.01), " heart ", snappedf(sk.calm, 0.01), " stage ", sk.stage, " it is ", snappedf(m.S.hush.position.distance_to(P.global_position), 0.1), " away, ", m.S.hush.st)
	step("him"); await press6(sk, "him"); step("listening"); while sk.stage != 4 or Game.cine: await f(1)
	step("the crystal"); await press6(sk, "crystal"); print("   have it: ", Game.has("crystal")); await f(40); step("the roots"); await press6(sk, "roots"); step("climb"); m.hud.stick = Vector2(0, -1); while sk.stage != 6: await f(1)
	m.hud.stick = Vector2.ZERO; print("   climbed to ", snappedf(sk.k, 0.1)); step("out"); while not Game.flag("end6"): await f(1)
	print("   hushed ", Game.hushed, " deck ", P.deck, " heart ", Snd.own_heart, " far ", P.cam.far); if Game.hushed or P.deck or Snd.own_heart: print("FAIL left something behind")
## Every way to be caught down there, and whether she gets up again in the right place.
func doom() -> void:
	while m.S.get_node_or_null("Sink") == null: await f(1)
	var sk = m.S.get_node("Sink"); var P = m.P; var S = m.S; while sk.low == null or P.freeze: await f(1)
	var died := func(what: String, z: float):
		var t := 0; while not S.dying and t < 9000: await f(1); t += 1
		if not S.dying: print("FAIL nothing caught her: ", what); return
		while S.dying: await f(1)
		await f(60); var q: Vector3 = P.global_position - Cave.O; print("   caught: ", what, " after ", t, " frames. Back at ", q.snapped(Vector3.ONE * 0.1), " light on ", sk.D.on, " cine ", Game.cine, " frozen ", P.freeze); if absf(q.z - z) > 2.5: print("FAIL wrong place, wanted z ", z)
	await go(Cave.O + Vector3(0, -2.3, -11.0)); while sk.stage != 1 or P.freeze: await toward(Cave.O + Vector3(0, -2.4, -13.0)); await f(1)
	await go(sk.C.at(-0.3, -4.4, -31.9)); while sk.stage != 2: await f(1)
	step("noise"); await go(sk.C.at(0.5, -5.2, -45.0)); var tick := [0]; var n0: Callable = func(): if not S.dying: P.pat()
	var tm := Timer.new(); add_child(tm); tm.wait_time = 0.6; tm.timeout.connect(n0); tm.start(); await died.call("knocking on the recorder in the big room", -31.8); tm.stop()
	step("face, and she breathes"); deaf = true; await go(sk.C.at(12.2, -5.8, -58.3)); while sk.stage != 1: await f(1)
	await go(sk.C.at(12.85, -6.05, -61.5)); await died.call("breathing in its face", -58.3); deaf = false; await go(sk.C.at(12.85, -6.05, -61.5)); while sk.D.full < 0.1: await f(1)
	while P.freeze: await f(1)
	print("   and then she held it"); for p in [[12.3, -63.6], [12.8, -65.6], [13.0, -68.6], [14.6, -70.6]]: await toward(sk.C.at(p[0], 0, p[1]))
	step("him"); await press6(sk, "him"); while sk.stage != 4 or Game.cine: await f(1)
	step("she stays to watch"); await press6(sk, "crystal"); await go(sk.C.at(14.6, -6.9, -84.6)); await died.call("standing still when the sound stops", -86.3)
	step("again"); await press6(sk, "crystal"); await f(150); await press6(sk, "roots"); while sk.stage != 5: await f(1)
	step("she stops climbing"); await died.call("stopping half way", -80.0); print("   at ", snappedf(sk.k, 0.1)); m.hud.stick = Vector2(0, -1); while sk.stage != 6: await f(1)
	m.hud.stick = Vector2.ZERO; while not Game.flag("end6"): await f(1)
var deaf := false
## Chapters One and Two at real speed, done in the wrong order, by somebody in a hurry.
func want(t: String, secs := 9.0) -> void:
	var k := 0; while not t in now and k < secs * 60: await f(1); k += 1
	if not t in now: print("FAIL it says \"", now, "\" and it should say \"", t, "\"")
var waited := 0
func bagged(id: String) -> void: m.hud.bag(); await f(3); m.hud.use_item(id); await f(3)
func odd(k: String) -> void:
	var W = m.W; var P = m.P; var S = m.S; while Game.chapter != 1 or m.hud.black.color.a > 0.0: await f(1)
	Game.flags["god"] = true; step("odd " + k); await want("Go up to the house", 20.0); var kit := Vector3(6.2, 0.25, -5.0)
	if k == "wander": await go(W.barn(Vector3(10, 2.85, 0))); await act(W.things.crank); await act(W.things.barn_tape); await f(600); print("   crank ", Game.has("crank"), " flag ", Game.flag("crank")); await act(W.things.fusebox); W.clock_open(); await f(60); if Game.flag("clock") or Game.has("crank"): print("FAIL took something it shouldn't have yet")
	if k == "fusefirst": await go(W.shed(Vector3(1.5, 0.2, 0.8))); Game.set_flag("toolbox"); await f(30); await go(W.on(0, 11)); print("   fuse ", Game.has("fuse")); await bagged("fuse")
	await go(Vector3(-2.8, 0.45, 6.4)); W.pot(0); W.pot(1); await f(20)
	for b in W.find_children("*", "StaticBody3D", true, false): if b.has_meta("prompt") and b.get_meta("prompt") is String and b.get_meta("prompt") == "Take the key": await act(b)
	# unlocked and through the door while she is still saying the last thing
	if k == "dark": await bagged("housekey")
	else: W.doors.front.use()
	await f(2); W.doors.front.use(); await f(40); await go(Vector3(-2.9, 0.55, 3.4)); step("through the door")
	if k == "fusefirst": await want("Put the fuse in the fuse box")
	else: await want("Look for your father" if k != "wander" else "Find a spare fuse")
	if k == "tapefirst": await go(Vector3(5.0, 0.25, -6.0)); await act(W.things.player1); step("the tape, before anything else"); while not Game.flag("tape1_done"): await f(1)
	if k != "dark": await go(Vector3(-0.3, 0.55, -1.2)); await act(W.things.torch); await f(20); if not Game.has("flashlight"): print("FAIL no flashlight")
	if k in ["rush", "tapefirst"]: await want("Find the fuse box"); await go(kit); await act(W.things.fusebox); await want("Find a spare fuse")
	if k != "fusefirst": await go(W.shed(Vector3(1.5, 0.2, 0.8))); Game.set_flag("toolbox"); await f(8); print("   fuse ", Game.has("fuse")); await go(W.on(0, 11)); await want("Put the fuse in the fuse box")   # out before the door can shut behind her, and nowhere near the turkeys
	await bagged("fuse"); await f(5); if Game.flag("fuse_in"): print("FAIL put the fuse in from the yard")
	await go(kit); if k in ["tapefirst", "dark", "wander"]: await bagged("fuse")
	else: await act(W.things.fusebox)
	step("power"); while not W.tv_on: await f(1)
	await want("Turn that noise off"); if k == "rush": W.toggle_tv(); await want("Your father left a tape")
	if k != "tapefirst": await go(Vector3(5.0, 0.25, -6.0)); await act(W.things.player1); await f(30)
	if k != "rush": W.toggle_tv()
	step("quiet"); while Game.chapter != 2: await f(1)
	print("   flashlight ", Game.has("flashlight"), " tape ", Game.has("tape1"), " bag ", Game.inv); if not Game.has("tape1"): print("FAIL no tape")
	step("ch2"); await f(200); if k == "rush": W.clock_open(); await f(400); await go(Vector3(-1.6, 0.55, -3.0)); await bagged("cellarkey"); await f(3); W.doors.cellar.use(); await f(60)
	else: await want("Find a way into the cellar", 60.0); await go(Vector3(-1.6, 0.55, -3.0)); await W.doors.cellar.use(); await want("somewhere that ticks"); var w0 := now; while now == w0 and waited < 4000: await f(1); waited += 1
	if k != "rush": print("   after ", waited / 60, " s it says: ", now); W.clock_open(); await want("Unlock the cellar"); await W.doors.cellar.use(); await f(5); await want("Go down"); W.doors.cellar.use(); await f(60)
	await go(Vector3(-1.5, -2.05, 2.2)); await want("listening room", 20.0); await go(Vector3(2.4, -2.05, -2.0)); Game.set_flag("tally"); step("phone"); while not "Answer" in now: await f(1)
	await act(W.things.phone); while not "low door" in now: await f(1)
	if k in ["rush", "dark"]: step("out of the front door instead"); await go(W.on(-6.0, 22.0, 0.05))
	else: W.doors.crawl.use()
	while Game.chapter != 3: await f(1)
	print("   in Chapter Three at ", P.global_position.snapped(Vector3.ONE * 0.1)); await want("Cross the field"); step("the barn"); if k == "rush": await go(W.barn(Vector3(-7.15, 0.15, 6.2)))   # round the field and not through it
	else: await go(W.at(18.9, 35.0)); W.use_gate(); await f(120); await go(W.at(-10, 60))
	if k != "rush": while not Game.flag("counted"): await f(1)
	await go(W.barn(Vector3(-7.15, 0.15, 6.2))); await want("The crank is up in the loft", 40.0)
## Stands wherever there is floor round a thing, and finds somewhere you can really point at it from.
func aim(b: Node3D, n: String) -> bool:
	var P = m.P; var at: Vector3 = b.global_position; var sp: PhysicsDirectSpaceState3D = m.W.get_world_3d().direct_space_state; P.velocity = Vector3.ZERO
	for r in [1.15, 1.5, 0.9]:
		for k in 16:
			var q: Vector3 = at + Vector3(sin(k * TAU / 16.0), 0, cos(k * TAU / 16.0)) * r; var ry := PhysicsRayQueryParameters3D.create(q + Vector3(0, 0.35, 0), q - Vector3(0, 3.0, 0), 1); var hit := sp.intersect_ray(ry); if hit.is_empty(): continue
			q.y = hit.position.y + 0.03; var d: Vector3 = at - (q + Vector3(0, P.eye, 0)); P.put(q, rad_to_deg(atan2(-d.x, -d.z)), rad_to_deg(atan2(d.y, Vector2(d.x, d.z).length()))); await f(6); if P.target == b and P.global_position.distance_to(q) < 0.3: print("   aimed at ", n, " (", P.prompt, ") from ", q.snapped(Vector3.ONE * 0.1)); return true
	print("FAIL cannot aim at ", n, " at ", at.snapped(Vector3.ONE * 0.1)); return false
## Chapter Seven, as far as one of its endings.
func seven(k: String) -> void:
	while m.S.get_node_or_null("Answer") == null: await f(1)
	var a = m.S.get_node("Answer"); var P = m.P; var W = m.W; step("ch7 " + k); Game.flags["god"] = true; Game.tilts = 0 if k == "listen" else 1
	while a.stage != "yard": await f(1)
	step("down"); await f(30); await toward(W.on(6.3, 9.9)); await toward(W.on(5.2, 7.9)); await toward(Vector3(5.2, 0, 5.3)); var cr = W.doors.crawl; if not cr.is_open: cr.use(); await f(70)
	await toward(Vector3(4.85, 0, 3.8)); await toward(Vector3(4.85, 0, 1.6)); print("   in the room at ", P.global_position.snapped(Vector3.ONE * 0.1), " it is ", m.S.hush.st); while a.stage != "tape": await f(1)
	await aim(W.things.nagra2, "the tape"); P.use(); while a.stage != "choose": await f(1)
	step("choose"); print("   has ", Game.inv); await f(20); if k == "listen": await go(W.on(5.2, 8.4, 0.05)); await f(10)
	var b = a.picks[k]; await aim(b, k); print("   picks ", a.picks.keys(), " among ", P.among, " hush ", m.S.hush.st); P.use(); await f(4)
	match k:
		"answer":
			step("dishes"); if not Game.test: await careful(a)
			while a.up[1] < 1.0: await f(1)
			print("   dishes up ", W.things.dish.map(func(d): return d.h.rotation_degrees.snapped(Vector3.ONE))); await go(Vector3(4.7, -2.05, 0.9)); while a.job_b == null: await f(1)
			step("talk"); await aim(a.job_b, "the microphone"); P.use(); if not Game.test: await f(60); P.use_held = true
			while a.stage != "after": await f(1)
			P.use_held = false
			step("morning"); while P.freeze: await f(1)
			await f(20); await toward(W.on(3.0, 11.6))
		"silence":
			for i in 6:
				step("blow %d" % i); while a.job_b == null or not is_instance_valid(a.job_b) or a.busy_: await f(1)
				await f(2); await aim(a.job_b, "a dish"); var h: int = a.hits[0] + a.hits[1]; P.use(); while a.hits[0] + a.hits[1] == h: await f(1)
			print("   hits ", a.hits); step("crystal"); while a.job_b == null or not "crystal" in now: await f(1)
			await f(4); await aim(a.job_b, "the crystal"); P.use(); while a.stage != "house" or P.freeze: await f(1)
			step("house"); while a.todo.size(): var q: Dictionary = a.todo[0]; await f(8 if Game.test else 420); await aim(q.b, q.t); P.use(); await f(40); print("   left ", a.todo.size(), " it is at ", m.S.hush.position.snapped(Vector3.ONE * 0.1))
			while a.job_b == null or not "more" in now: await f(1)
			await aim(a.job_b, "the recorder"); P.use()
	while not Game.flag("end7"): await f(1)
	if P.idle or P.among or P.stiff != 0.0 or P.deck or P.pos_hold != Vector3.INF or W.sky.get_shader_parameter("lid"): print("FAIL left something behind: ", [P.idle, P.among, P.stiff, P.deck, P.pos_hold])
## The ways it can have you in Chapter Seven, and where you get up again.
func fall() -> void:
	while m.S.get_node_or_null("Answer") == null: await f(1)
	var a = m.S.get_node("Answer"); var P = m.P; var W = m.W; var S = m.S; Game.tilts = 1
	var died := func(what: String, p: Vector3):
		var t := 0; while not S.dying and t < 6000: await f(1); t += 1
		if not S.dying: print("FAIL nothing caught her: ", what); return
		while S.dying: await f(1)
		await f(30); print("   caught: ", what, " after ", t, ". Back at ", P.global_position.snapped(Vector3.ONE * 0.1), " cine ", Game.cine, " frozen ", P.freeze); if P.global_position.distance_to(p) > 2.0: print("FAIL wrong place, wanted ", p)
	step("she breathes"); deaf = true; await died.call("breathing beside it", a.start_at()); deaf = false; step("she holds it"); while a.stage != "yard": await f(1)
	await f(60); step("running about in the yard"); var tm := Timer.new(); add_child(tm); tm.wait_time = 0.5; tm.timeout.connect(func(): if not S.dying: Game.make_noise(P.global_position, 14.0, "step")); tm.start(); await go(W.on(1.0, 9.0, 0.05)); await died.call("running", a.start_at()); tm.stop()
	step("standing with them"); S.hush.start(W.on(-6.0, 12.5), "yard"); var q: Dictionary = a.K.people[9]; P.put(q.p + Vector3(0.9, 0.05, 0.2), 90.0); var hits := 0; var nearest := 99.0
	for i in 2400:
		await f(1); nearest = minf(nearest, S.hush.position.distance_to(P.global_position)); if i % 300 == 200: S.hush.heard = P.global_position; S.hush.reflex = 2.6; S.hush.st = S.hush.HUNT; S.hush.path = []
		if S.dying: hits += 1; break
	print("   among ", P.among, ", nearest it came ", snappedf(nearest, 0.01), ", caught ", hits); if hits: print("FAIL it can tell you from them")
	step("the dishes"); await go(Vector3(4.7, -2.05, 0.9)); while a.stage != "tape": await f(1)
	Game.test = true; await aim(W.things.nagra2, "the tape"); P.use(); while a.stage != "choose": await f(1)
	await f(10); await aim(a.picks.answer, "answer"); P.use(); Game.test = false; while a.up[0] + a.up[1] > 0.0 or not "Turn" in now: await f(1)
	await f(30); await aim(W.things.dish[0].box, "dish"); P.use_held = true; await died.call("cranking without stopping", a.ROOM); P.use_held = false; await careful(a)
## Turns both dishes the way a player has to: stop when the needle drops.
func careful(a) -> void:
	var P = m.P; var W = m.W; while not "Turn" in now: await f(1)
	await go(W.on(a.mid.x, a.mid.z, 0.05)); var t := 0
	for i in 2:
		await aim(W.things.dish[i].box, "dish %d" % i); while a.up[i] < 1.0 and t < 9000: P.use_held = a.heat < 0.6 and (P.use_held or a.heat < 0.15); await f(1); t += 1; if m.S.dying: print("FAIL died while being careful"); return
	P.use_held = false; print("   both dishes, carefully, in ", t / 60, " s")
func walls(nov) -> void:   # lean on every wall of the cottage for two seconds
	var bad := 0
	var P = m.P
	P.set_physics_process(false)
	for r in [Vector3(0.9, 0.03, 1.8), Vector3(0, 0.03, -1.5), Vector3(0, 0.03, -5.0), Vector3(-1.2, 0.03, -8.3), Vector3(1.6, 0.03, -7.5)]:
		for k in 16:
			P.put(nov.Q.at(r.x, r.y, r.z), 0.0)
			for i in 100:
				P.velocity = Vector3(sin(k * TAU / 16.0) * 4.0, -3.0, cos(k * TAU / 16.0) * 4.0)
				P.move_and_slide()
				if i % 20 == 0: await f(1)
			var l: Vector3 = nov.Q.to_local(P.global_position) - Vector3(0, 80, 0)
			if absf(l.x) > 2.3 or l.z > 3.95 or l.z < -10.6 or absf(l.y) > 0.3:
				bad += 1
				print("FAIL out through the wall at ", l.snapped(Vector3.ONE * 0.1))
	P.put(nov.Q.at(0, 0.03, 1.0), 0.0)
	for i in 500:
		P.velocity = Vector3(0, -3, -2.3)
		P.move_and_slide()
		if i % 40 == 0: await f(1)
	print("   walls ", bad, " bad, and straight down the passage gets to ", snapped(nov.Q.to_local(P.global_position).z, 0.1))
	P.set_physics_process(true)
func deaths() -> void:
	step("deaths"); m.start(2); while Game.chapter != 2: await f(1)
	await f(200)
	for k in ["hush", "crowd", "rafter", "upright", "coat"]:
		m.S.crowd.setup(); m.S.dying = false; if k == "upright": m.S.herd.add(m.P.global_position + Vector3(3, 0, 3), true)
		if k == "coat": m.S.coat.seat(m.P.global_position + Vector3(3, 0, 3), Vector3.ZERO)
		var n0: Transform3D = m.P.global_transform; print("die ", k); m.S.die(k); await f(400); print("  back: cine ", Game.cine, " dying ", m.S.dying, " pos ", m.P.global_position.snapped(Vector3.ONE * 0.1))
	# does it hear? does it open doors? can you hold your breath?
	var h = m.S.hush; m.S.dying = false; Game.cine = false; Game.flags["god"] = true; h.start(Vector3(-2.8, 0.42, 6.0), "house"); m.P.put(Vector3(4.8, 3.45, 0.6), 0); m.P.holding = true; Game.make_noise(Vector3(4.8, 3.45, 0.6), 40.0, "alarm"); var d0: float = h.position.distance_to(m.P.global_position); for i in 1500:
		await f(1)
		if i % 100 == 0: print("   ", i, " st ", h.st, " ", h.position.snapped(Vector3.ONE * 0.1), " path ", h.path.size(), " pat ", snapped(h.patience, 0.1), " hush ", snapped(Snd.hush, 0.01))
		if h.st == h.KILL: break
	print("hush went from ", snapped(d0, 0.1), " to ", snapped(h.position.distance_to(m.P.global_position), 0.1), " state ", h.st, " pos ", h.position.snapped(Vector3.ONE * 0.1)); get_tree().quit()
func finish() -> void: print("   the end")   # the story calls this on whatever scene is running
