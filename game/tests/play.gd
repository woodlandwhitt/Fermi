extends Node
## A robot that plays the story from the first line to the last, and complains if it gets stuck.
var m
var last := ""
var T := 0.0
func step(n: String) -> void: last = n; T = 0.0; print("STEP ", n)
func _process(dt: float) -> void:
	T += dt
	if T > 150.0: print("STUCK after ", last, " flags ", Game.flags.keys()); get_tree().quit(1)
func f(n: int) -> void: for i in n: await get_tree().physics_frame
func act(b) -> void: var a = b.get_meta("act"); await a.call()
func go(p: Vector3, y := 0.0) -> void: m.P.put(p, y); await f(6)
func shut() -> void: if Game.busy: m.hud.close_all(); await f(3)
func _ready() -> void:
	Game.test = true; Game.objective.connect(func(x): print("   goal: ", x)); Game.subtitle.connect(func(a, b, c): if b != "": print("   say: ", b.left(60))); m = load("res://main.tscn").instantiate(); add_child(m); while m.S == null or m.load_l.visible: await get_tree().process_frame
	step("built"); var W = m.W; var S = m.S
	if "crash" in OS.get_cmdline_user_args(): await deaths(); return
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
	step("end"); await f(60); print("PLAYED THROUGH. rafter ", S.rafter.st, " hush ", S.hush.st); get_tree().quit()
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
