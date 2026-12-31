extends Node3D
## The script. Each chapter is one function that waits for the player.
var W: Node
var P: Node
var hush: Node3D
var crowd: Node3D
var rafter: Node3D
var flock: Node3D
var upright: Node3D
var check: Callable
var dying := false
var ruth: Node3D
func setup() -> void:
	W = Game.world; P = Game.player
	hush = load("res://scripts/hush.gd").new(); add_child(hush); crowd = load("res://scripts/crowd.gd").new(); add_child(crowd); rafter = load("res://scripts/rafter.gd").new(); add_child(rafter); flock = load("res://scripts/flock.gd").new(); add_child(flock); upright = load("res://scripts/upright.gd").new(); add_child(upright)
	hush.caught.connect(die.bind("hush")); crowd.caught.connect(die.bind("crowd")); rafter.caught.connect(die.bind("rafter"))
func wait(s: float) -> void: await get_tree().create_timer(0.02 if Game.test else s, false).timeout
func goal(t: String) -> void: Game.objective.emit(t)
func near(p: Vector3, r: float) -> void:
	while P.global_position.distance_to(p) > r: await get_tree().physics_frame
func looking(p: Vector3, r := 0.9) -> bool: return (-P.cam.global_basis.z).dot((p - P.cam.global_position).normalized()) > r
func begin(ch: int) -> void:
	Game.chapter = ch; Game.save_game()
	match ch:
		1: await chapter1(); await begin(2)
		2: await chapter2(); await begin(3)
		3: await chapter3()
func state(ch: int) -> void:   # put the farm in the right condition when starting partway in
	Snd.hush_goal = 0.0; Snd.still = false; Snd.wind_max = 1.0; hush.stop(); crowd.off(); rafter.stop(); flock.off(); upright.stop(); P.freeze = false; P.hidden = false; Game.hud.hide_view(false)
	W.homestead.grounded(); W.things.suv.visible = true
	if ch >= 2:
		for f in ["pot", "housekey", "got_light", "messages", "fusebox", "toolbox", "fuse_in", "hat", "tv_off", "tape1_done", "said_f01", "photo_0", "photo_1", "power"]: Game.flags[f] = true
		for i in ["flashlight", "tape1", "hat"]: if not Game.has(i): Game.inv.append(i)
		W.pull(W.things.torch); W.pull(W.things.key); W.pull(W.things.player1); W.doors.front.lock = ""; W.set_photo(1); W.set_tod("night"); W.set_power(true); P.charge = maxf(P.charge, 0.8); Game.batteries = maxi(Game.batteries, 1)
	if ch >= 3:
		for f in ["clock", "cellarkey", "tally", "aim", "receiver", "play_tape2", "play_tape3", "phone_up", "listened"]: Game.flags[f] = true
		for i in ["tape2", "tape3"]: if not Game.has(i): Game.inv.append(i)
		W.set_power(false); W.doors.cellar.lock = ""; W.unbolt(); W.set_photo(2)
# ---------------------------------------------------------------- Chapter 1
func chapter1() -> void:
	state(1); W.set_tod("dusk"); W.set_power(false); W.set_photo(0); P.put(W.at(13.5, 29.5, 0.05), -22.0); flock.set_ring(W.on(-2.6, 13.0), 2.1); Snd.set_space("yard", true); checkpoint(func(): P.put(W.at(13.5, 29.5, 0.05), -22.0))
	Game.hud.show_game(true); Game.cine = false; await Game.hud.fade(0.0, 2.5); Game.hud.title("The Ninth Day", "Chapter One", 2.4); await wait(1.2); await Snd.say("n102"); goal("Go up to the house")
	W.homestead.fly(); _drone(); _cottage(); _porch(); W.doors.front.tried.connect(_front_tried)
	await Game.until("housekey"); await Snd.say("n104"); goal("Unlock the front door")
	while W.doors.front.lock != "": await get_tree().physics_frame
	checkpoint(func(): P.put(Vector3(-0.9, 0.52, 5.0), 0.0)); await W.doors.front.opened; Snd.say("n105")
	_photo_talk(); _messages(); _switch()
	await near(Vector3(-0.8, 0.5, 2.6), 2.2); goal("Look for your father"); await wait(1.0); Snd.say("n101"); W.set_tod("night", 260.0)
	await Game.until("got_light"); Game.give("flashlight"); W.pull(W.things.torch); Snd.ui("pickup", -4.0); goal("Find the fuse box")
	_rocker()
	await Game.until("fusebox"); Snd.at("drawer", W.things.fusebox.global_position, -4.0); await Snd.say("n109"); await Snd.say("n110"); goal("Find a spare fuse in the brick shed")
	await _shed(); goal("Put the fuse in"); Game.flags.erase("fuse_in"); W.set_photo(1); _photo_moved()
	await Game.until("fuse_in"); Game.take("fuse"); await _power()
func _drone() -> void:   # hovering over the yard with nobody at the other end
	var D: Vector3 = W.homestead.hover; await near(D, 11.5); if not W.homestead.flying: return
	await Snd.say("n118"); var t := 0.0; while t < 14.0 and P.global_position.distance_to(D) > 6.4: await get_tree().physics_frame; t += 0.0166 if not Game.test else 4.0
	if not W.homestead.flying: return
	Snd.still = true; Snd.hush_goal = 0.62; Snd.fear = 0.5; await W.homestead.fall(); await wait(2.4); Snd.hush_goal = 0.0; Snd.still = false; Snd.fear = 0.0; await wait(1.2); if not Game.flag("said_n119"): W.once("n119")
func _cottage() -> void:   # its light has never been off
	while Game.chapter == 1:
		var q: Vector3 = W.homestead.lamp.position; if P.global_position.distance_to(q) < 27.0 and not Game.busy and Snd.talking <= 0.0 and P.cam.is_position_in_frustum(q): W.once("n120"); return
		await wait(0.5)
func _porch() -> void:
	await near(Vector3(-0.9, 0.3, 6.2), 3.4); if not Game.flag("housekey") and not Game.flag("pot"): await Snd.say("n103"); goal("Look under the geraniums")
func _front_tried() -> void: if not Game.has("housekey") and not Game.flag("said_f11") and W.doors.front.lock != "": W.once("f11")
func _switch() -> void: await Game.until("switch_tried"); if not W.power: Snd.say("n106")
func _photo_talk() -> void: await Game.until("photo_0"); await wait(0.6); await Snd.say("n107"); await Snd.say("n108")
func _photo_moved() -> void: await Game.until("photo_1"); await wait(0.5); Snd.fear = 0.5; await Snd.say("n114")
func _messages() -> void:
	await Game.until("messages"); var a: Node3D = W.things.answer; Snd.at("tape_click", a.global_position); await Snd.say("a1", a); Snd.at("beep", a.global_position, -6.0); await Snd.say("a2", a); Snd.at("beep", a.global_position, -6.0); await Snd.say("a3", a); Snd.at("beep", a.global_position, -6.0)
	var w := Snd.loop_at("wind_low", a, 2.0, 6.0); await wait(6.0); w.stream_paused = true; Snd.still = true; await wait(4.0); await Snd.say("a4", a); w.queue_free(); await wait(1.5); Snd.still = false; Snd.at("tape_click", a.global_position)
func _rocker() -> void:   # it is still moving when you find it
	await near(Vector3(-2.9, 0.5, 2.0), 2.6); W.rock(3.4); await wait(1.6); W.once("f13")
func _shed() -> void:
	var c: Vector3 = W.on(-2.6, 13.0); var hat: Node3D = W.prop("fishermans_hat", c + Vector3(0, 0.0, 0), 30, {"prompt": "Dad's hat", "act": func(): Game.set_flag("hat")}); flock.set_ring(c, 2.1)
	while P.global_position.distance_to(c) > 7.0 or W.inside(P.global_position + Vector3(0, 0.6, 0)): await get_tree().physics_frame
	Snd.still = true; await Snd.say("n111"); await near(c, 3.6); flock.mode = "face"; flock.face = P.global_position; Snd.at("turkey_putt", c, 0.0); await wait(2.2); flock.face = Vector3(W.lay.barn.x, 0, W.lay.barn.z); Snd.at("turkey_putt", c, 2.0, 30.0, 0.9); await wait(2.6); flock.wander(W.on(5, 15)); Snd.still = false
	_hat(hat)
	await Game.until("toolbox"); Snd.at("drop_metal_0", W.shed(Vector3(1.9, 0.4, 1.75)), -8.0); await wait(0.6); Game.give("fuse"); Game.give("battery"); Snd.say("n113")
	# three knocks, on a door you left open
	var d: Door = W.doors.shed; if d.is_open: d.slam()
	await wait(2.2); for i in 3: Snd.at("knock", d.middle(), 4.0, 24.0, 0.8); await wait(0.62)
	if not W.lay.has("x"): W.things.gnome.position = Vector3(-1.15, 0.08, 0.26); W.things.gnome.rotation_degrees.y = 90
	checkpoint(func(): P.put(W.shed(Vector3(-1.1, 0.15, 1.4)), 0.0)); await d.opened
func _hat(h: Node3D) -> void: await Game.until("hat"); Game.give("hat"); W.pull(h); await Snd.say("n112")
func _power() -> void:
	Game.flags["power"] = true; Snd.at("breaker", W.things.fusebox.global_position, 4.0, 30.0); await wait(0.35); for k in ["living", "hall", "kitchen", "landing", "sewing", "nell", "porch", "study"]: W.lamps[k].on = true
	W.set_power(true); W.toggle_tv(true); Game.make_noise(W.things.tv.global_position, 40.0, "tv"); Snd.at("radio" if false else "swell", W.things.tv.global_position, -14.0); await Snd.say("n115"); goal("Turn that noise off"); await wait(1.0)
	await Game.until("tv_off"); W.set_tod("night", 20.0); W.set_photo(1); goal("Your father left a tape on the kitchen table"); await Game.until("play_tape1"); var t: Node3D = W.things.player1; Snd.at("tape_click", t.global_position); await Snd.say("t11", t); W.flicker("kitchen", 0.5); await Snd.say("t12", t); await Snd.say("t13", t); Game.give("tape1"); Game.flags["tape1_done"] = true; W.pull(t); goal("")
	# the crickets stop
	Snd.still = true; Snd.hush_goal = 0.34; await wait(3.5); await Snd.say("n116"); await wait(2.0); Snd.hush_goal = 0.6; await Snd.say("n117"); await wait(1.0); for k in ["porch", "sewing", "nell", "landing"]: W.flicker(k, 1.2); Snd.at("buzz" if false else "switch", W.lamps[k].n.global_position, -2.0); await wait(0.8); W.lamps[k].on = false; W._lamp(k)
	Snd.still = false
# ---------------------------------------------------------------- Chapter 2
func chapter2() -> void:
	state(2); checkpoint(func(): P.put(Vector3(2.4, 0.52, 0.7), 100.0); hush.start(Vector3(-0.9, 0.5, 5.0), "house", hush.LISTEN)); if P.global_position.distance_to(Vector3(0, 0.5, 0)) > 7.0: P.put(Vector3(2.4, 0.52, 0.7), 100.0)
	Game.hud.show_game(true); Game.cine = false; if Game.hud.black.color.a > 0.1: await Game.hud.fade(0.0, 1.5)
	Game.hud.title("Noise Floor", "Chapter Two", 2.0); var fd: Door = W.doors.front; if fd.is_open: fd.toggle(true, true)
	await wait(2.5); for k in ["hall", "living", "study", "kitchen"]: W.flicker(k, 0.7); await wait(0.35); W.lamps[k].on = k == "living"; W._lamp(k)
	fd.lock = ""; fd.toggle(true); hush.start(Vector3(-0.9, 0.5, 5.6), "house", hush.LISTEN); hush.t = 5.0; await wait(1.4); await Snd.say("n201"); goal("Hide. Make no sound"); await wait(1.0); await Snd.say("n203"); _hint()
	await wait(16.0); goal("Find a way into the cellar"); _cellar_line()
	await Game.until("clock"); await _clock(); while W.doors.cellar.lock != "": await get_tree().physics_frame
	goal("Go down"); while P.global_position.y > -1.6: await get_tree().physics_frame
	checkpoint(func(): P.put(Vector3(-1.48, CELL, 3.0), 180.0); hush.start(Vector3(-0.5, 0.5, 1.0), "house")); await wait(1.2); await Snd.say("n206"); goal("Look around"); _jars()
	_tape("play_tape2", "tape2", W.things.nagra); _tape("play_tape3", "tape3", W.things.nagra2); await Game.until("tally"); while Game.busy: await get_tree().process_frame
	await Snd.say("n207"); await wait(0.8); await Snd.say("n208"); W.set_photo(2); await wait(5.0); while Snd.talking > 0.0: await wait(0.5)
	await _phone(); await _cellar_hunt(); await Snd.say("n212"); goal("Leave by the low door under the porch. Find the crank in the barn"); W.unbolt(); Snd.at("chain", Vector3(4.3, -1.0, 1.2), 0.0); await Game.until("hatch")
const CELL := -2.08
func _hint() -> void:
	Game.toast.emit("Move when the wind is up. Hold your breath when it is close."); await wait(7.0); if not Game.flag("hid"): Game.toast.emit("Wardrobes, closets, the pantry. Anywhere with a door.")
func _cellar_line() -> void: await W.doors.cellar.tried; if W.doors.cellar.lock != "": await Snd.say("n204"); goal("Find something that ticks")
func _jars() -> void: await near(Vector3(-3.4, CEL_Y, -2.9), 1.6); W.once("f14")
const CEL_Y := -2.0
func _clock() -> void:
	var p: Vector3 = W.things.clock.global_position + Vector3(0, 1.3, 0); Snd.at("door_open2", p, -6.0, 12.0, 1.2); await wait(0.7); Game.give("cellarkey"); Snd.ui("keys", -8.0); Snd.say("n205"); await wait(0.9); W.things.clock_tick.stream_paused = true; Snd.at("chime", p, 6.0, 50.0); for i in 4: Game.make_noise(p, 40.0, "alarm"); await wait(1.6)
	goal("It heard that. Hide, then get to the cellar")
func _tape(f: String, item: String, n: Node3D) -> void:
	await Game.until(f); while Snd.talking > 0.0: await wait(0.3)
	n.set_meta("act", func(): Game.toast.emit("Rewound. You have the tape.")); Snd.at("tape_click", n.global_position); var h := Snd.loop_at("tape", n, 0.0, 6.0)
	for l in Game.TAPES[item]: await Snd.say(l, n); await wait(0.5)
	h.queue_free(); Snd.at("tape_click", n.global_position); Game.give(item)
func _phone() -> void:
	goal("Answer the phone"); var ph: Node3D = W.things.phone; Game.flags.erase("phone_up"); hush.start(Vector3(-0.55, 0.5, 0.8), "house", hush.ROAM); var n := 0
	while not Game.flag("phone_up"):
		var r := Snd.at("phone", ph.global_position, 6.0, 40.0); Game.make_noise(ph.global_position, 12.0, "ring"); n += 1; if n == 2: Snd.at("creak_long", Vector3(-1, 0.5, 0), 0.0); Snd.hush_goal = 0.2
		if n == 3: Snd.at("creak_big", Vector3(-1.5, 0.4, -1.4), 3.0)
		for i in 38:
			if Game.flag("phone_up"): break
			await wait(0.1)
		if Game.flag("phone_up") and is_instance_valid(r): r.stop()
	Snd.at("receiver", ph.global_position); goal(""); await wait(0.6); await Snd.say("d1", ph, 2.0); await Snd.say("n209"); await Snd.say("d2", ph, 2.0); await Snd.say("n210"); await Snd.say("d3", ph, 2.0); await wait(1.2); await Snd.say("d4", ph, 1.0); await wait(1.4); await Snd.say("d5", ph, -1.0); Snd.still = true; await wait(2.6); await Snd.say("n211"); Game.set_flag("listened"); await wait(1.4); Snd.still = false
func _cellar_hunt() -> void:   # it has been on the stairs for some time
	checkpoint(func(): P.put(Vector3(3.3, CELL, -1.2), 0.0); hush.start(Vector3(-1.48, -2.1, 3.1), "cellar", hush.LISTEN)); goal("Get under the desk"); Snd.at("creak_long", Vector3(-1.5, -0.5, 0.0), 4.0); hush.start(Vector3(-1.48, 0.5, -1.7), "cellar", hush.SEEK); hush.heard = Vector3(3.6, -2.1, -0.6); hush.patience = 6.0; W.set_power(false); Snd.at("breaker", Vector3(5, 0.5, -1.3), -2.0); var t := 0.0
	while t < 24.0: await get_tree().physics_frame; t += 0.0166 if not Game.test else 5.0; if t > 17.0 and hush.st == hush.ROAM: break
	while hush.st == hush.HUNT or hush.st == hush.KILL or dying: await get_tree().physics_frame
	hush.zone = "house"; hush.st = hush.SEEK; hush.heard = Vector3(-3.3, 3.42, 2.4); hush.patience = 7.0; hush.path = []; Snd.at("drop_wood_0", Vector3(-3.3, 3.6, 2.4), 2.0, 40.0, 0.7); await wait(9.0); goal("")
# ---------------------------------------------------------------- Chapter 3
func chapter3() -> void:
	state(3); W.set_tod("deep", 0.0); W.unbolt(); checkpoint(func(): P.put(W.on(4.6, 6.6, 0.05), 180.0)); if P.global_position.y > 1.0 or not Game.flag("hatch"): P.put(W.on(4.6, 6.6, 0.05), 180.0)
	Game.hud.show_game(true); Game.cine = false; if Game.hud.black.color.a > 0.1: await Game.hud.fade(0.0, 2.0)
	Game.hud.title("Everybody", "Chapter Three", 2.2); Game.flags["gate_ok"] = true; crowd.setup(); _place_field(); goal("Cross the field to the barn"); upright.show_at(W.at(-33.5, 27)); flock.set_ring(W.at(25.5, 35.2), 2.0); flock.mode = "face"; flock.face = W.at(-10, 62)
	await Game.until("gate"); checkpoint(func(): P.put(W.at(18.9, 36.0, 0.05), 152.0); _place_field()); crowd.mode = "near"; crowd.min_d = 3.4; crowd.speed = 0.65; Snd.wind_max = 0.75; await wait(3.0); await _count()
	var sd: Vector3 = W.barn(Vector3(-6.0, 0.1, 5.0)); while P.global_position.distance_to(sd) > 5.0: await get_tree().physics_frame
	checkpoint(func(): P.put(W.barn(Vector3(-6.0, 0.1, 5.2)), W.lay.barn.yaw)); W.doors.stable.lock = ""; goal("The crank is up in the loft"); await _loft()
	await _back(); await _dishes(); await _signal()
func _place_field() -> void:
	crowd.visible = true; var spots := [[13, 44], [9, 48.5], [6.5, 43.5], [1, 51], [-3, 60], [-8, 56], [-14, 63.5], [-20, 70], [-21, 61], [-28, 62], [-24, 53], [-9, 66]]
	for i in 12: var q: Vector3 = W.at(spots[i][0], spots[i][1]); crowd.place(i, q.x, q.z, atan2(W.things.tree.x - q.x, W.things.tree.z - q.z) + PI * (1.0 if i in [3, 7] else 0.0))
	var dl: Vector3 = W.at(-6, 70); crowd.place(12, dl.x, dl.z, 0.0, Game.flag("counted")); crowd.min_d = 3.4
func _count() -> void:
	await Snd.say("n301"); var c: Vector3 = W.at(-12, 60)
	while Vector2(P.global_position.x - c.x, P.global_position.z - c.z).length() > 11.0: await get_tree().physics_frame
	# Dale, still holding the receiver
	var f: Vector3 = P.global_position + P.cam.global_basis.z * Vector3(1, 0, 1) * 5.0; crowd.place(12, f.x, f.z, atan2(P.global_position.x - f.x, P.global_position.z - f.z) + PI); Game.flags["counted"] = true; Snd.at("beep" if false else "receiver", f + Vector3.UP, 0.0); await wait(1.2); Snd.at("corn_2", f, 2.0); var t := 0.0
	while not looking(crowd.people[12].p + Vector3(0, 1.5, 0), 0.86) and t < 12.0: await get_tree().physics_frame; t += 0.0166 if not Game.test else 4.0
	await Snd.say("n302"); await wait(0.6); await Snd.say("n303")
func _loft() -> void:
	crowd.mode = "still"; var tp := func(): await Game.until("play_t41"); Snd.at("tape_click", W.things.barn_tape.global_position); await Snd.say("t41", W.things.barn_tape)
	tp.call(); while P.global_position.y < W.lay.barn.y + 2.4: await get_tree().physics_frame
	rafter.start(); checkpoint(func(): P.light_on = false; P.put(W.barn(Vector3(-6.0, 2.85, -5.3)), W.lay.barn.yaw - 90.0); rafter.start()); W.env.ambient_light_energy *= 1.7; Snd.say("n304"); if P.light_on: Game.toast.emit("Turn the light off.")
	await Game.until("crank"); Game.give("crank"); W.pull(W.things.crank); Snd.at("chain", W.barn(Vector3(10.6, 4.1, 0)), -2.0); await Snd.say("n305"); await wait(0.8); Snd.at("rope", rafter.global_position, 4.0, 30.0, 0.7); await wait(1.0); rafter.visible = false; Snd.at("bone_1", rafter.global_position, 4.0, 30.0, 0.6); await wait(1.2); Snd.at("step_hay_2", W.barn(Vector3(3, 8, 0)), 2.0, 26.0, 0.6); await wait(1.0); rafter.visible = true; rafter.hang(3); goal("The big doors. Lift the bar")
	_place_back(); await Game.until("bar"); while P.global_position.distance_to(W.barn(Vector3(0, 2.8, -8.6))) > 2.6: await get_tree().physics_frame
	rafter.stop()
func _place_back() -> void:
	crowd.mode = "off"; crowd.visible = true; for i in 13:
		var a := -0.95 + i * 0.158; var r := 9.5 + (i * 37 % 7) * 1.1; var p: Vector3 = W.barn(Vector3(sin(a) * r * 1.25, 0, -8.0 - cos(a) * r)); if W.inside(Vector3(p.x, 1.0, p.z)): p += Vector3(4, 0, 6)
		var q: Vector3 = W.barn(Vector3(0, 0, -6.4)); crowd.place(i, p.x, p.z, atan2(q.x - p.x, q.z - p.z)); crowd.pose(i, ["stand_b", "stare", "stand"][i % 3])
func _back() -> void:
	checkpoint(func(): P.put(W.barn(Vector3(0, 2.85, -7.4)), W.lay.barn.yaw); _place_back(); crowd.mode = "turned"); crowd.min_d = 0.8; crowd.speed = 1.05; crowd.mode = "turned"; goal("Keep the light on them. Get to the dishes"); Game.batteries += 1; Game.inv_changed.emit(); await wait(0.8); await Snd.say("n306")
	var d: Vector3 = W.things.dish[0].n.global_position; while P.global_position.distance_to(d) > 9.0: await get_tree().physics_frame
	crowd.min_d = 7.5; crowd.speed = 0.7
func _dishes() -> void:
	checkpoint(func(): P.put(W.on(8.6, 18.0, 0.05), -135.0); hush.start(W.at(-2, 24), "yard")); goal("Turn both dishes toward the tree. Do it in the gusts"); hush.start(W.at(-14, 21), "yard"); flock.wander(W.on(4, 17)); flock.mode = "face"; Snd.wind_max = 1.0; var sq := 0.0; var saidc := false
	while not (W.things.dish[0].done and W.things.dish[1].done):
		var dt := get_physics_process_delta_time() if not Game.test else 0.5; flock.face = hush.position
		for i in 2:
			var d: Dictionary = W.things.dish[i]; if d.done: continue
			var h: bool = P.use_held or Input.is_action_pressed("use") or Game.test; if h and P.global_position.distance_to(d.n.global_position) < 2.3 and P.target in [d.box, d.b] and not Game.busy or Game.test:
				sq -= dt; if sq <= 0.0: sq = 1.55; Snd.at(["crank", "crank_b"][i], d.n.global_position + Vector3.UP * 1.5, 0.0, 34.0, randf_range(0.9, 1.05)); Game.make_noise(d.n.global_position, 26.0, "crank")
				if W.turn_dish(i, dt): Snd.at("breaker", d.n.global_position + Vector3.UP * 1.6, -4.0, 20.0, 1.4); Snd.say("n307" if not (W.things.dish[0].done and W.things.dish[1].done) else "n309")
				elif d.t > 0.5 and not saidc and i == 1: saidc = true; Snd.say("n308")
		await get_tree().physics_frame
func _signal() -> void:
	hush.stop(); Snd.hush_goal = 0.0; Snd.still = true; Snd.insects = 0.0; goal(""); var hum := [Snd.loop_at("hum_radio", W.things.dish[0].n, 0.0, 14.0), Snd.loop_at("hum_radio", W.things.dish[1].n, -3.0, 14.0)]; await wait(6.5); await Snd.say("n310"); goal("Go to the tree"); var tr: Vector3 = W.things.tree; var th := Node3D.new(); W.add_child(th); th.position = tr + Vector3(0, 0.3, 0); var u := Snd.loop_at("hum_far", th, 6.0, 26.0, "Hush")
	crowd.min_d = 5.0; crowd.mode = "ring"; crowd.speed = 1.4; for i in 13: var a := TAU * i / 13.0 + 0.2; crowd.place(i, tr.x + cos(a) * 8.4, tr.z + sin(a) * 8.4, 0.0); crowd.pose(i, "stand")
	checkpoint(func(): P.put(W.on(13.4, 18.0, 0.05), -17.0)); while Vector2(P.global_position.x - tr.x, P.global_position.z - tr.z).length() > 4.6: await get_tree().physics_frame
	for h in hum: h.queue_free()
	# she is standing on the far side of the trunk
	ruth = load("res://scripts/crowd.gd").make("ruth"); W.add_child(ruth); var an: AnimationPlayer = ruth.find_children("*", "AnimationPlayer", true, false)[0]; var bk: Vector3 = P.global_position + P.cam.global_basis.z * Vector3(1, 0, 1) * 6.5; ruth.position = W.on(bk.x, bk.z); an.play("stand_b"); u.reparent(ruth, false); await wait(1.6); await Snd.say("n311"); P.freeze = true; Game.cine = true; Game.hud.set_obj("")
	var to: Vector3 = ruth.position + Vector3(0, 1.45, 0) - P.cam.global_position; var y1 := rad_to_deg(atan2(-to.x, -to.z)); var y0: float = P.yaw; var tw := create_tween(); tw.tween_method(func(k): P.yaw = y0 + wrapf(y1 - y0, -180, 180) * k; P.pitch = lerpf(P.pitch, -3.0, k * 0.2); P._aim(), 0.0, 1.0, 0.05 if Game.test else 2.8).set_trans(Tween.TRANS_SINE); P.light_on = true; P.charge = maxf(P.charge, 0.3); await tw.finished
	var dir: Vector3 = P.global_position - ruth.position; dir.y = 0; ruth.rotation.y = atan2(dir.x, dir.z) + PI; await wait(1.8); var r0 := ruth.rotation.y; create_tween().tween_property(ruth, "rotation:y", r0 - PI, 3.2); await wait(3.4); u.stop(); an.play("walk"); an.speed_scale = 0.6; var goalp: Vector3 = P.global_position - dir.normalized() * 0.95; var w2 := create_tween(); w2.tween_property(ruth, "position", Vector3(goalp.x, W.ground(goalp.x, goalp.z), goalp.z), 0.05 if Game.test else 9.0); Snd.fear = 0.9; Snd.hush_goal = 0.42; await wait(4.0); await Snd.say("r1", ruth); while w2.is_valid() and w2.is_running(): await get_tree().process_frame
	an.play("stare", 0.6); await wait(1.6); await Snd.say("r2", ruth); await wait(0.6)
	# the ground opens
	Snd.hush_goal = 0.0; Snd.ui("collapse", 2.0, 1.0, "SFX"); P.shake = 1.0; await wait(1.1); P.shake = 1.0; Snd.ui("boom", 0.0, 0.7, "SFX"); var t2 := create_tween().set_parallel(true); P.cam.top_level = true; var cg: Transform3D = P.cam.global_transform; P.cam.global_transform = cg; t2.tween_property(P.cam, "global_position", cg.origin + Vector3(0, -3.4, 0), 0.8).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD); t2.tween_property(P.cam, "rotation_degrees:x", 62.0, 0.9); await wait(0.6); await Game.hud.fade(1.0, 0.25); await wait(2.6); Snd.ui("thud", 0.0, 0.7, "SFX")
	Snd.wind_max = 0.0; crowd.off(); await wait(2.4); Game.set_flag("end"); Game.flags["finished"] = true; get_tree().current_scene.finish()
# ---------------------------------------------------------------- dying
func checkpoint(c: Callable) -> void: check = c; Game.flags["_inv"] = Game.inv.duplicate(); Game.flags["_bat"] = Game.batteries
func die(kind: String) -> void:
	if dying or Game.flag("god"): return
	dying = true; Game.cine = true; P.freeze = true; P.hidden = false; Game.hud.hide_view(false); Snd.shut_up(); Snd.hush = 0.0; var c: Camera3D = P.cam; P.light_on = true; P.lamp.visible = true; P.charge = maxf(P.charge, 0.2)
	match kind:
		"hush": Snd.hush = 1.0; await wait(0.55); Snd.hush = 0.0; hush.pounce(c); Snd.ui("kill_hush", 4.0)
		"rafter": Snd.at("bone_2", c.global_position + Vector3.UP * 2, 6.0); await wait(0.25); rafter.drop_on(c); Snd.ui("kill_rafter", 4.0)
		"crowd": crowd.grab(c); Snd.ui("hit_a", 0.0); Snd.bed("murmur", 2.0)
	P.shake = 1.0; Game.hud.hurt = 1.0; if P.pitch < -12 or P.pitch > 22: P.pitch = 4.0; P._aim()
	await wait(0.95 if kind != "crowd" else 1.7); P.shake = 0.7; await Game.hud.fade(1.0, 0.12); Snd.bed("murmur", -80); await wait(1.0); await Game.hud.title({"hush": "Quiet", "rafter": "No lamp", "crowd": "Company"}[kind], {"hush": "It goes by sound. Stop, hold your breath, and wait for the wind.", "rafter": "Light wakes it. Cross by moonlight.", "crowd": "They only move when you aren't looking. Keep the light on them."}[kind], 2.4, 64)
	respawn()
func respawn() -> void:
	hush.stop(); if rafter.st == "kill": rafter.stop()
	P.light_on = false; P.freeze = false; P.cam.top_level = false; P.cam.transform = Transform3D(); P.velocity = Vector3.ZERO; P.col.disabled = false; P.breath = 1.0; P.pant = 0.0; P.charge = maxf(P.charge, 0.45); Snd.fear = 0.0; Snd.hush = 0.0
	if check.is_valid(): check.call()
	Game.cine = false; dying = false; await Game.hud.fade(0.0, 1.2)
