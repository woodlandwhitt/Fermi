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
	step("menu"); await m.to_menu(); await f(10); step("intro"); m.start(0); while Game.chapter != 1 or Game.cine: await f(1)
	step("ch1 start"); Game.flags["god"] = true; await f(40); await go(Vector3(-0.9, 0.5, 6.0)); await W.doors.front.use(); await f(20); W.pot(0); W.pot(1); await f(20); Game.give("housekey"); Game.set_flag("housekey"); step("key"); await f(30); W.doors.front.use(); await f(10); W.doors.front.use(); await f(60); step("inside"); await go(Vector3(-0.8, 0.55, 2.6)); W.flip("hall"); await f(60)
	await act(W.things.photo); await f(30); await shut(); await act(W.things.answer); await f(200); await act(W.things.torch); await f(30); assert(Game.has("flashlight")); m.P.toggle_light(); step("light"); await go(Vector3(-2.9, 0.55, 2.2)); await f(120)
	m.hud.bag(); await f(5); await shut(); await go(Vector3(4.0, 0.55, -1.4)); await act(W.things.fusebox); await f(60); step("fusebox"); await go(W.on(-2.6, 18.4)); await f(60); await go(W.on(-2.6, 15.8)); await f(260); step("turkeys")
	for b in W.find_children("fishermans_hat*", "StaticBody3D", true, false): await act(b)
	await f(30); print("hat ", Game.has("hat")); W.doors.shed.use(); await f(60); await go(W.shed(Vector3(1.5, 0.2, 0.8))); Game.set_flag("toolbox"); await f(260); print("fuse ", Game.has("fuse")); W.doors.shed.use(); await f(30); step("shed"); await go(Vector3(-0.8, 0.55, 1.0)); await act(W.things.photo); await f(20); await shut(); await go(Vector3(4.0, 0.55, -1.4)); await act(W.things.fusebox); await f(60); step("power"); print("tv ", W.tv_on); await f(60); W.toggle_tv(); await f(30); await act(W.things.player1); await f(200); while Game.chapter != 2: await f(1)
	step("ch2"); await f(300); await S.wait(1); W.clock_open(); step("clock"); await f(300); print("cellarkey ", Game.has("cellarkey")); W.doors.cellar.use(); await f(5); W.doors.cellar.use(); await f(60); await go(Vector3(-1.48, -2.05, 3.0)); step("cellar"); await f(60); await go(Vector3(-3.4, -2.05, -2.4)); await go(Vector3(2.6, -2.05, -2.0)); await act(W.things.nagra); await f(120); await act(W.things.nagra2); await f(120)
	Game.set_flag("tally"); await f(400); step("phone"); while W.doors.crawl.lock != "": Game.set_flag("phone_up"); await f(5)
	step("hatch ok"); W.doors.crawl.use(); while Game.chapter != 3: await f(1)
	step("ch3"); await f(60); await go(W.at(18.9, 35.0)); W.use_gate(); await f(60); step("gate"); m.P.toggle_light() if not m.P.light_on else null; await go(W.at(-10, 60)); await f(300); step("counted"); await go(W.barn(Vector3(-6, 0.15, 5.0))); await f(20); W.doors.stable.use(); await f(20); await act(W.things.barn_tape); await f(30); m.P.light_on = false; await go(W.barn(Vector3(-6.0, 2.85, -5.3))); await f(60); step("loft"); await go(W.barn(Vector3(10, 2.85, 0))); await act(W.things.crank); await f(200); print("crank ", Game.has("crank")); W.lift_bar(); await f(60); await go(W.barn(Vector3(0, 2.9, -8.8))); step("bar"); await f(60); await go(W.on(12.8, 12.0)); step("dishes"); await f(500); step("signal"); await f(300); await go(W.on(13.2, 10.6)); while not Game.flag("end"): await f(1)
	step("end"); await f(60); print("PLAYED THROUGH. rafter ", S.rafter.st, " hush ", S.hush.st); get_tree().quit()
func deaths() -> void:
	step("deaths"); m.start(2); while Game.chapter != 2: await f(1)
	await f(200)
	for k in ["hush", "crowd", "rafter"]:
		m.S.crowd.setup(); m.S.dying = false; var n0: Transform3D = m.P.global_transform; print("die ", k); m.S.die(k); await f(400); print("  back: cine ", Game.cine, " dying ", m.S.dying, " pos ", m.P.global_position.snapped(Vector3.ONE * 0.1))
	# does it hear? does it open doors? can you hold your breath?
	var h = m.S.hush; m.S.dying = false; Game.cine = false; Game.flags["god"] = true; h.start(Vector3(-0.9, 0.5, 5.0), "house"); m.P.put(Vector3(4.2, 3.45, -0.3), 0); m.P.holding = true; Game.make_noise(Vector3(4.2, 3.45, -0.3), 40.0, "alarm"); var d0: float = h.position.distance_to(m.P.global_position); for i in 1500:
		await f(1)
		if i % 100 == 0: print("   ", i, " st ", h.st, " ", h.position.snapped(Vector3.ONE * 0.1), " path ", h.path.size(), " pat ", snapped(h.patience, 0.1), " hush ", snapped(Snd.hush, 0.01))
		if h.st == h.KILL: break
	print("hush went from ", snapped(d0, 0.1), " to ", snapped(h.position.distance_to(m.P.global_position), 0.1), " state ", h.st, " pos ", h.position.snapped(Vector3.ONE * 0.1)); get_tree().quit()
