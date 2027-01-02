extends Node3D
## The script. Each chapter is one function that waits for the player.
var W: Node
var P: Node
var hush: Node3D
var crowd: Node3D
var rafter: Node3D
var flock: Node3D
var upright: Node3D
var herd: Node3D
var coat: Node3D
var dread: Node3D
var check: Callable
var dying := false
var ruth: Node3D
func setup() -> void:
	W = Game.world; P = Game.player; W.story = self
	hush = load("res://scripts/hush.gd").new(); add_child(hush); crowd = load("res://scripts/crowd.gd").new(); add_child(crowd); rafter = load("res://scripts/rafter.gd").new(); add_child(rafter); flock = load("res://scripts/flock.gd").new(); add_child(flock); upright = load("res://scripts/upright.gd").new(); add_child(upright); herd = load("res://scripts/herd.gd").new(); add_child(herd); coat = load("res://scripts/coat.gd").new(); add_child(coat); dread = load("res://scripts/dread.gd").new(); add_child(dread); dread.setup(self)
	hush.caught.connect(die.bind("hush")); crowd.caught.connect(die.bind("crowd")); rafter.caught.connect(die.bind("rafter")); herd.caught.connect(die.bind("upright")); coat.caught.connect(die.bind("coat")); _doe()
func wait(s: float) -> void: await get_tree().create_timer(0.02 if Game.test else s, false).timeout
var goal_n := 0
## What to do next. If nothing has come of it after a while, it says the same thing more plainly.
func goal(t: String, later := "", after := 60.0) -> void:
	goal_n += 1; var k := goal_n; Game.objective.emit(t); if later == "" or Game.hard: return
	await get_tree().create_timer(after, false).timeout; if k == goal_n: Game.objective.emit(later)
func near(p: Vector3, r: float) -> void:
	while P.global_position.distance_to(p) > r: await get_tree().physics_frame
func face(from: Vector3, to: Vector3) -> float: return rad_to_deg(atan2(from.x - to.x, from.z - to.z))   # the yaw that looks from one place at another
func looking(p: Vector3, r := 0.9) -> bool: return (-P.cam.global_basis.z).dot((p - P.cam.global_position).normalized()) > r
func begin(ch: int) -> void:
	Game.chapter = ch; Game.save_game()
	match ch:
		1: await chapter1(); await begin(2)
		2: await chapter2(); await begin(3)
		3: await chapter3(); await begin(4)
		4: await chapter4(); await begin(5)
		5: await chapter5(); await begin(6)
		6: await chapter6(); await begin(7)
		7: await chapter7()
func state(ch: int) -> void:   # put the farm in the right condition when starting partway in
	hush.mercy = 0; Snd.hush_goal = 0.0; Snd.still = false; Snd.wind_max = 1.0; hush.stop(); crowd.off(); rafter.stop(); flock.off(); upright.stop(); herd.clear(); coat.stop(); dread.stop(); W.woods.light_fire(0.0, true); W.woods.turn_chairs(ch >= 2); W.rear_mode = {1: "bolt", 2: "held", 3: "bolt", 4: "open", 5: "open", 6: "open", 7: "open"}[ch]; P.freeze = false; P.hidden = false; Game.hud.hide_view(false)
	W.things.suv.visible = true; if W.doors.rear.is_open and ch in [2, 3]: W.doors.rear.toggle(true, true, true)
	if ch >= 2:
		for f in ["pot", "housekey", "got_light", "messages", "fusebox", "toolbox", "fuse_in", "hat", "tv_off", "tape1_done", "said_f01", "photo_0", "photo_1", "power"]: Game.flags[f] = true
		for i in ["flashlight", "tape1", "hat"]: if not Game.has(i): Game.inv.append(i)
		W.pull(W.things.torch); W.pull(W.things.key); W.pull(W.things.player1); W.doors.front.lock = ""; W.homestead.buzz._sit("house"); W.set_photo(1); W.set_tod("night"); W.set_power(true); P.charge = maxf(P.charge, 0.8); Game.batteries = maxi(Game.batteries, 1)
	if ch >= 3:
		for f in ["clock", "cellarkey", "tally", "aim", "receiver", "play_tape2", "play_tape3", "phone_up", "listened"]: Game.flags[f] = true
		for i in ["tape2", "tape3"]: if not Game.has(i): Game.inv.append(i)
		W.set_power(false); W.doors.cellar.lock = ""; W.unbolt(); W.set_photo(2); W.homestead.buzz._sit("porch")
	if ch >= 4:
		for f in ["hatch", "gate", "gate_ok", "crank", "play_t41", "bar", "counted"]: Game.flags[f] = true
		if not Game.has("crank"): Game.inv.append("crank")
		W.homestead.buzz._sit("path")
	if ch >= 5: P.hidden = false; crowd.off(); W.woods.set_lantern(false)
	if ch >= 7: Game.inv.erase("flashlight"); P.light_on = false; if not Game.has("crystal"): Game.inv.append("crystal")
# ---------------------------------------------------------------- Chapter 1
func chapter1() -> void:
	state(1); W.set_tod("dusk"); W.set_power(false); W.set_photo(0); P.put(W.start_at(), -25.0); flock.set_ring(W.on(-2.6, 13.4), 2.1); Snd.set_space("yard", true); checkpoint(func(): P.put(W.start_at(), -25.0))
	Game.hud.show_game(true); Game.cine = false; await Game.hud.fade(0.0, 2.5); Game.hud.title("The Ninth Day", "Chapter One", 2.4); await wait(1.2); await Snd.say("n102"); goal("Go up to the house")
	dread.start(); _lantern(); _cottage(); _porch(); W.doors.front.tried.connect(_front_tried)
	# none of these waits for any of the others. Do them in whatever order you come to them
	_tasks(1, _next1); _key(); _in(); _light(); _box(); _turkeys(); _toolbox(); _tape1(); _photo_talk(); _messages(); _switch()
	await Game.until("fuse_in"); Game.take("fuse"); await _power()
## Tells you what to do next, going by what has been done and not by what order it was done in.
func _tasks(ch: int, next: Callable) -> void:
	var was := ""
	while Game.chapter == ch and is_inside_tree():
		var t = next.call(); if t is String: t = [t, "", 0.0]
		if t != null and t[0] != was: was = t[0]; goal(t[0], t[1], t[2])
		await get_tree().create_timer(0.02 if Game.test else 0.25, false).timeout
func indoors() -> bool: var p: Vector3 = P.global_position; return W.zone_of(p + Vector3(0, 0.6, 0)) != "" and W.inside(p + Vector3(0, 0.6, 0)) and p.x > -6.4 and p.x < 8.8 and p.z > -10.2 and p.z < 5.7
func _next1() -> Variant:
	if Game.flag("quieted"): return ""
	if Game.flag("power"):
		if not Game.flag("tv_off"): return ["Turn that noise off", "Turn off the television, in the front room", 20.0]
		return "" if Game.flag("play_tape1") else "Your father left a tape on the kitchen table"
	if W.doors.front.lock != "" and not Game.flag("been_in"):
		if Game.has("housekey"): return "Unlock the front door"
		return ["Look under the geraniums", "The key is under a pot of geraniums, by the front door", 40.0] if Game.flag("at_porch") else ["Go up to the house", "Go to the red front door, up the brick steps", 75.0]
	if not Game.flag("been_in"): return "Go inside"
	if Game.has("fuse"): return "Put the fuse in the fuse box, in the kitchen"
	if Game.flag("fusebox"): return ["Find a spare fuse in the spring house", "The spring house is the brick shed by the lane. Search the toolbox", 50.0]
	return ["Find the fuse box", "The fuse box is on the kitchen wall", 45.0] if Game.flag("got_light") else ["Look for your father", "Take the flashlight from the table in the hall", 25.0]
## Waits for it, and says whether it is still the first chapter when it comes.
func yet(f: String) -> bool: await Game.until(f); return Game.chapter == 1
func _key() -> void: if await yet("housekey"): Snd.say("n104")
func _in() -> void:
	while W.doors.front.lock != "" and not indoors(): await get_tree().physics_frame
	checkpoint(func(): P.put(Vector3(-2.8, 0.47, 6.35), 0.0))
	while not indoors(): await get_tree().physics_frame
	Game.set_flag("been_in"); W.homestead.buzz.go("barn"); if await _hushed() < 6.0: Snd.say("n105")
	await wait(3.6); var late: float = await _hushed(); if Game.chapter != 1: return
	if late < 6.0 and not Game.flag("power"): Snd.say("n101")
	if not Game.flag("power"): W.set_tod("night", 260.0)
	_rocker()
## Waits for a real gap, and not for the breath between two lines of a tape. Says how long that took.
func _hushed() -> float:
	var t := 0.0; var q := 0.0
	while q < (0.9 if not Game.test else 0.0) or Snd.talking > 0.0:
		var d := get_physics_process_delta_time(); t += d; q = q + d if Snd.talking <= 0.0 else 0.0
		if q >= t and t > 0.05: return 0.0   # nobody was saying anything
		await get_tree().physics_frame
	return t
func _light() -> void: if await yet("got_light"): Game.give("flashlight"); W.pull(W.things.torch); Snd.ui("pickup", -4.0)
func _box() -> void:
	if not await yet("fusebox") or Game.has("fuse") or Game.flag("power"): return
	Snd.at("drawer", W.things.fusebox.global_position, -4.0)
	await _hushed(); if Game.has("fuse") or Game.flag("power"): return
	await Snd.say("n109"); if not Game.flag("toolbox"): await Snd.say("n110")
func _toolbox() -> void:
	if not await yet("toolbox"): return
	Snd.at("drop_metal_0", W.shed(Vector3(1.9, 0.4, 1.75)), -8.0); Game.give("fuse"); Game.give("battery"); W.set_photo(1); _photo_moved(); if await _hushed() < 3.0: Snd.say("n113")
	# three knocks, on a door you left open
	var d: Door = W.doors.shed; if W.space_at(P.global_position + Vector3(0, 0.6, 0)) != "shed": return
	if d.is_open: d.slam()
	await wait(2.2); for i in 3: Snd.at("knock", d.middle(), 4.0, 24.0, 0.8); await wait(0.62)
	if not W.lay.has("x"): W.things.gnome.position = Vector3(-1.15, 0.08, 0.26); W.things.gnome.rotation_degrees.y = 90
	checkpoint(func(): P.put(W.shed(Vector3(-1.1, 0.15, 1.4)), 0.0))
## The tape on the kitchen table runs on batteries. It will play whenever you press it.
func _tape1() -> void:
	if not await yet("play_tape1"): return
	await _hushed(); var t: Node3D = W.things.player1; t.set_meta("act", func(): pass); Snd.at("tape_click", t.global_position); await Snd.say("t11", t); if W.power: W.flicker("kitchen", 0.5)
	await Snd.say("t12", t); await Snd.say("t13", t); Game.give("tape1"); W.pull(t); Game.set_flag("tape1_done")
func _lantern() -> void:   # lit, over a cold fire, behind an empty house
	while Game.chapter == 1:
		var q: Vector3 = W.woods.lantern.position - Vector3(0, 1.7, 0); if W.woods.lit and P.global_position.distance_to(q) < 16.0 and looking(q, 0.9) and not Game.busy and Snd.talking <= 0.0: W.once("n131"); return
		await wait(0.5)
func _at_the_fire() -> void:   # seen from a window, once the lights are on
	W.woods.turn_chairs(true); W.woods.light_fire(0.75, true); var pit: Vector3 = W.woods.pit; var at_: Vector3 = W.on(pit.x - 0.5, pit.z + 2.1); dread._place(at_, "stand", "hold", Vector3(3.2, 0, -4.8), "farmer"); var seen := 0.0
	while Game.chapter == 1 and dread.man_mode == "hold":
		await wait(0.1); if P.global_position.distance_to(at_) < 16.0: break
		if looking(at_ + Vector3(0, 1.4, 0), 0.95) and W.inside(P.global_position + Vector3(0, 0.6, 0)) and not Game.busy: seen += 0.1 if not Game.test else 1.0
		if seen > 0.5 and not Game.flag("said_n140") and Snd.talking <= 0.0: W.once("n140")
		if seen > 2.4: dread.man_a.play("reach", 0.5); await wait(1.6); break
	if dread.man_mode == "hold": dread._dismiss()
	W.woods.light_fire(0.0, true); Snd.at("hiss", pit, 2.0, 60.0, 0.8)
## Walter in the deer stand. The tape can be played in any chapter.
func _doe() -> void:
	for q in [["play_tape4", "tape4"], ["play_tape5", "tape5"], ["play_tape6", "tape6"]]: _loose_tape(q[0], q[1])
	while true:   # the one in the barn
		await Game.until("play_t41"); if Game.chapter > 3: return
		await _hushed(); Snd.at("tape_click", W.things.barn_tape.global_position); await Snd.say("t41", W.things.barn_tape); await wait(1.0); Game.flags.erase("play_t41")
func _loose_tape(f: String, item: String) -> void:
	while true:
		await Game.until(f); await _tape(f, item, W.things[item]); while Game.flag(f): await wait(1.0)
func _cottage() -> void:   # its light has never been off
	while Game.chapter == 1:
		var q: Vector3 = W.homestead.lamp.position; if P.global_position.distance_to(q) < 27.0 and not Game.busy and Snd.talking <= 0.0 and P.cam.is_position_in_frustum(q): W.once("n120"); return
		await wait(0.5)
func _porch() -> void:
	await near(Vector3(-2.8, 0.2, 7.4), 3.2); if not Game.flag("housekey") and not Game.flag("pot"): await Snd.say("n103")
	Game.set_flag("at_porch")
func _front_tried() -> void: if not Game.has("housekey") and not Game.flag("said_f11") and W.doors.front.lock != "": W.once("f11")
func _switch() -> void: if await yet("switch_tried"): if not W.power: Snd.say("n106")
func _photo_talk() -> void: if await yet("photo_0"): await wait(0.6); await _hushed(); await Snd.say("n107"); await Snd.say("n108")
func _photo_moved() -> void: if await yet("photo_1"): await wait(0.5); await _hushed(); Snd.fear = 0.5; await Snd.say("n114")
func _messages() -> void:
	if not await yet("messages"): return
	var a: Node3D = W.things.answer; Snd.at("tape_click", a.global_position); await Snd.say("a1", a); Snd.at("beep", a.global_position, -6.0); await Snd.say("a2", a); Snd.at("beep", a.global_position, -6.0); await Snd.say("a3", a); Snd.at("beep", a.global_position, -6.0)
	var w := Snd.loop_at("wind_low", a, 2.0, 6.0); await wait(6.0); w.stream_paused = true; Snd.still = true; await wait(4.0); await Snd.say("a4", a); w.queue_free(); await wait(1.5); Snd.still = false; Snd.at("tape_click", a.global_position)
func _rocker() -> void:   # it is still moving when you find it
	await near(Vector3(-3.6, 0.5, 3.1), 2.5); W.rock(3.4); await wait(1.6); W.once("f13")
func _turkeys() -> void:
	var c: Vector3 = W.on(-2.6, 13.4); var hat: Node3D = W.prop("fishermans_hat", c + Vector3(0, 0.0, 0), 30, {"prompt": "Dad's hat", "act": func(): Game.set_flag("hat")}); flock.set_ring(c, 2.1); _hat(hat); if not await yet("fusebox"): return
	while P.global_position.distance_to(c) > 7.0 or W.inside(P.global_position + Vector3(0, 0.6, 0)):
		if Game.chapter != 1: return
		await get_tree().physics_frame
	await _hushed(); if Game.chapter != 1 or P.global_position.distance_to(c) > 12.0: return
	Snd.still = true; await Snd.say("n111"); var t := 0.0
	while P.global_position.distance_to(c) > 3.6 and t < 12.0: t += get_physics_process_delta_time(); await get_tree().physics_frame
	if t < 12.0: flock.mode = "face"; flock.face = P.global_position; Snd.at("turkey_putt", c, 0.0); await wait(2.2); flock.face = Vector3(W.lay.barn.x, 0, W.lay.barn.z); Snd.at("turkey_putt", c, 2.0, 30.0, 0.9); await wait(2.6); flock.wander(W.on(3.5, 12.6))
	Snd.still = false
func _hat(h: Node3D) -> void: if await yet("hat"): Game.give("hat"); W.pull(h); await Snd.say("n112")
func _power() -> void:
	W.homestead.buzz.go("house"); Game.flags["power"] = true; Snd.at("breaker", W.things.fusebox.global_position, 4.0, 30.0); await wait(0.35); for k in ["living", "hall", "back", "kitchen", "landing", "sewing", "nell", "porch", "study"]: W.lamps[k].on = true
	W.set_power(true); W.toggle_tv(true); Game.make_noise(W.things.tv.global_position, 40.0, "tv"); Snd.at("radio" if false else "swell", W.things.tv.global_position, -14.0); if await _hushed() < 3.0: await Snd.say("n115")
	await wait(1.0)
	await Game.until("tv_off"); W.set_tod("night", 20.0); W.set_photo(1); _at_the_fire(); await Game.until("tape1_done"); await wait(0.6); Game.set_flag("quieted")
	# the crickets stop
	Snd.still = true; Snd.hush_goal = 0.34; await wait(3.5); await Snd.say("n116"); await wait(2.0); Snd.hush_goal = 0.6; await Snd.say("n117"); await wait(1.0); for k in ["porch", "sewing", "nell", "landing"]: W.flicker(k, 1.2); Snd.at("switch", W.lamps[k].n.global_position, -2.0); await wait(0.8); W.lamps[k].on = false; W._lamp(k)
	Snd.still = false
# ---------------------------------------------------------------- Chapter 2
func chapter2() -> void:
	state(2); checkpoint(func(): P.put(Vector3(6.95, 0.2, -5.1), 95.0); hush.start(Vector3(-2.8, 0.42, 6.2), "house", hush.LISTEN)); if not W.inside(P.global_position + Vector3(0, 0.6, 0)): P.put(Vector3(6.95, 0.2, -5.1), 95.0)
	Game.hud.show_game(true); Game.cine = false; if Game.hud.black.color.a > 0.1: await Game.hud.fade(0.0, 1.5)
	Game.hud.title("Noise Floor", "Chapter Two", 2.0); var fd: Door = W.doors.front; if fd.is_open: fd.toggle(true, true)
	await wait(2.5); for k in ["hall", "living", "study", "back", "kitchen"]: W.flicker(k, 0.7); await wait(0.35); W.lamps[k].on = k == "living"; W._lamp(k)
	fd.lock = ""; fd.toggle(true); dread.start(1.5); hush.start(Vector3(-2.8, 0.42, 6.3), "house", hush.LISTEN); hush.t = 5.0; _clock_(); await wait(1.4); await Snd.say("n201"); goal("Hide. Make no sound"); await wait(1.0); await Snd.say("n203"); _hint()
	await wait(16.0); _tasks(2, _next2); _cellar_line()
	while W.doors.cellar.lock != "": await get_tree().physics_frame
	while P.global_position.y > -1.6: await get_tree().physics_frame
	checkpoint(func(): P.put(Vector3(-1.5, CELL, 2.2), 200.0); hush.start(Vector3(-0.45, 0.5, -0.4), "house")); await wait(1.2); await Snd.say("n206"); _jars()
	_tape("play_tape2", "tape2", W.things.nagra); _tape("play_tape3", "tape3", W.things.nagra2); await Game.until("tally"); while Game.busy: await get_tree().process_frame
	await Snd.say("n207"); await wait(0.8); await Snd.say("n208"); W.set_photo(2); await wait(5.0); while Snd.talking > 0.0: await wait(0.5)
	await _phone(); await _cellar_hunt(); await Snd.say("n212"); goal("Leave by the low door under the porch. Find the crank in the barn", "The low door is in the listening room. It comes out under the porch", 50.0); W.unbolt(); Snd.at("chain", Vector3(4.8, -1.0, 3.0), 0.0)
	while not Game.flag("hatch") and not (W.space_at(P.global_position + Vector3(0, 0.6, 0)) in ["yard", "field", "woods"] and P.global_position.distance_to(Vector3(0, 0, 1)) > 13.0): await get_tree().physics_frame   # by the low door, or by any other
const CELL := -2.08
func _hint() -> void:
	Game.toast.emit("Move when the wind is up. Hold your breath when it is close."); await wait(7.0); if not Game.flag("hid"): Game.toast.emit("Wardrobes, closets, the pantry. Anywhere with a door.")
func _cellar_line() -> void: await W.doors.cellar.tried; Game.set_flag("cellar_tried"); if W.doors.cellar.lock != "" and not Game.has("cellarkey"): await Snd.say("n204")
func _next2() -> Variant:
	if Game.flag("tally"): return null   # from here on the chapter says it itself
	if W.doors.cellar.lock == "" and P.global_position.y < -1.2: return ["Look round the listening room, at the end of the cellar", "Read the list on the wall of the listening room, beside the desk", 50.0]
	if W.doors.cellar.lock == "": return "Go down into the cellar"
	if Game.has("cellarkey"): return "Unlock the cellar. It heard the clock, so hide if it comes"
	if Game.flag("cellar_tried"): return ["Find the key. He'd have put it somewhere that ticks", "The key is in the grandfather clock, in the study", 45.0]
	return ["Find a way into the cellar, under the house", "The cellar door is in the hall, under the stairs", 20.0]
func _jars() -> void: await near(Vector3(-4.3, CEL_Y, -2.1), 1.7); W.once("f14")
const CEL_Y := -2.0
func _clock_() -> void: await Game.until("clock"); if Game.chapter == 2: await _clock()
func _clock() -> void:
	var p: Vector3 = W.things.clock.global_position + Vector3(0, 1.3, 0); Snd.at("door_open2", p, -6.0, 12.0, 1.2); await wait(0.7); Game.give("cellarkey"); Snd.ui("keys", -8.0); Snd.say("n205"); await wait(0.9); W.things.clock_tick.stream_paused = true; Snd.at("chime", p, 6.0, 50.0); for i in 4: Game.make_noise(p, 40.0, "alarm"); await wait(1.6)
	Game.toast.emit("It heard that.")
func _tape(f: String, item: String, n: Node3D) -> void:
	var ch: int = Game.chapter; await Game.until(f); if Game.chapter != ch: return   # left behind in another chapter
	while Snd.talking > 0.0: await wait(0.3)
	n.set_meta("act", func(): Game.toast.emit("Rewound. You have the tape.")); Snd.at("tape_click", n.global_position); W.reel_on = item == "tape2"; var h := Snd.loop_at("tape", n, 0.0, 6.0)
	for l in Game.TAPES[item]: await Snd.say(l, n); await wait(0.5)
	W.reel_on = false; h.queue_free(); Snd.at("tape_click", n.global_position); Game.give(item)
func _phone() -> void:
	goal("Answer the phone"); var ph: Node3D = W.things.phone; Game.flags.erase("phone_up"); hush.start(Vector3(-0.45, 0.5, -0.4), "house", hush.ROAM); var n := 0
	while not Game.flag("phone_up"):
		var r := Snd.at("phone", ph.global_position, 6.0, 40.0); Game.make_noise(ph.global_position, 12.0, "ring"); n += 1; if n == 2: Snd.at("creak_long", Vector3(-1, 0.5, 0), 0.0); Snd.hush_goal = 0.2
		if n == 3: Snd.at("creak_big", Vector3(-1.7, 0.4, -1.9), 3.0)
		for i in 38:
			if Game.flag("phone_up"): break
			await wait(0.1)
		if Game.flag("phone_up") and is_instance_valid(r): r.stop()
	Snd.at("receiver", ph.global_position); goal(""); await wait(0.6); await Snd.say("d1", ph, 2.0); await Snd.say("n209"); await Snd.say("d2", ph, 2.0); await Snd.say("n210"); await Snd.say("d3", ph, 2.0); await wait(1.2); await Snd.say("d4", ph, 1.0); await wait(1.4); await Snd.say("d5", ph, -1.0); Snd.still = true; await wait(2.6); await Snd.say("n211"); Game.set_flag("listened"); await wait(1.4); Snd.still = false
func _cellar_hunt() -> void:   # it has been on the stairs for some time
	checkpoint(func(): P.put(Vector3(2.9, CELL, -1.1), 0.0); hush.start(Vector3(-1.6, -2.1, 2.1), "cellar", hush.LISTEN)); goal("Get under the desk"); Snd.at("creak_long", Vector3(-1.7, -0.6, 0.0), 4.0); hush.start(Vector3(-1.68, 0.5, -2.35), "cellar", hush.SEEK); hush.heard = Vector3(3.6, -2.1, -0.6); hush.patience = 6.0; W.set_power(false); Snd.at("breaker", W.things.fusebox.global_position, -2.0); var t := 0.0
	while t < 24.0: await get_tree().physics_frame; t += 0.0166 if not Game.test else 5.0; if t > 17.0 and hush.st == hush.ROAM: break
	while hush.st == hush.HUNT or hush.st == hush.KILL or dying: await get_tree().physics_frame
	hush.zone = "house"; hush.st = hush.SEEK; hush.heard = Vector3(-3.1, 3.42, 3.2); hush.patience = 7.0; hush.path = []; Snd.at("drop_wood_0", Vector3(-3.1, 3.6, 3.2), 2.0, 40.0, 0.7); await wait(9.0); goal("")
# ---------------------------------------------------------------- Chapter 3
func chapter3() -> void:
	state(3); W.set_tod("deep", 0.0); W.unbolt(); checkpoint(func(): P.put(W.on(5.2, 7.5, 0.05), 180.0)); if indoors() or Game.hud.black.color.a > 0.5: P.put(W.on(5.2, 7.5, 0.05), 180.0)
	Game.hud.show_game(true); Game.cine = false; if Game.hud.black.color.a > 0.1: await Game.hud.fade(0.0, 2.0)
	Game.hud.title("Everybody", "Chapter Three", 2.2); Game.flags["gate_ok"] = true; dread.start(1.35); crowd.setup(); _place_field(); goal("Cross the field to the barn", "The gate into the field is by your car", 45.0); upright.show_at(W.on(-40.8, -8.0)); flock.set_ring(W.on(-12.9, 36.2), 1.9); flock.mode = "face"; flock.face = W.at(-10, 62)
	while not Game.flag("gate") and P.global_position.distance_to(W.barn(Vector3(-7.15, 0.1, 5.9))) > 9.0 and Vector2(P.global_position.x - W.at(-12, 60).x, P.global_position.z - W.at(-12, 60).z).length() > 24.0: await get_tree().physics_frame   # through the gate, or round it
	W.homestead.buzz.go("lane"); checkpoint(func(): P.put(W.at(18.9, 36.0, 0.05), 99.0); _place_field()); crowd.mode = "near"; crowd.min_d = 3.4; crowd.speed = 0.65; Snd.wind_max = 0.75; await wait(3.0); await _count()
	var sd: Vector3 = W.barn(Vector3(-7.15, 0.1, 5.9)); while P.global_position.distance_to(sd) > 5.0: await get_tree().physics_frame
	checkpoint(func(): P.put(W.barn(Vector3(-7.15, 0.1, 6.5)), W.lay.barn.yaw)); W.doors.stable.lock = ""; goal("The crank is up in the loft", "Go up the barn stairs and along the loft to the end wall nearest the house. It hangs on a white board. Keep the light off", 60.0); await _loft()
	await _back(); await _dishes(); await _signal()
func _place_field() -> void:
	crowd.visible = true; var spots := [[13, 44], [9, 48.5], [6.5, 43.5], [1, 51], [-3, 60], [-8, 56], [-14, 63.5], [-20, 70], [-21, 61], [-28, 62], [-24, 53], [-9, 66]]
	for i in 12: var q: Vector3 = W.at(spots[i][0], spots[i][1]); crowd.place(i, q.x, q.z, atan2(W.things.tree.x - q.x, W.things.tree.z - q.z) + PI * (1.0 if i in [3, 7] else 0.0))
	var dl: Vector3 = W.at(-6, 70); crowd.place(12, dl.x, dl.z, 0.0, Game.flag("counted")); crowd.min_d = 3.4
func _count() -> void:
	await Snd.say("n301"); var c: Vector3 = W.at(-12, 60)
	while Vector2(P.global_position.x - c.x, P.global_position.z - c.z).length() > 11.0 and P.global_position.distance_to(W.barn(Vector3(-7.15, 0.1, 5.9))) > 9.0: await get_tree().physics_frame
	# Dale, still holding the receiver
	var f: Vector3 = P.global_position + P.cam.global_basis.z * Vector3(1, 0, 1) * 5.0; crowd.place(12, f.x, f.z, atan2(P.global_position.x - f.x, P.global_position.z - f.z) + PI); Game.flags["counted"] = true; W.homestead.buzz.folk = crowd; W.homestead.buzz.go("folk"); Snd.at("beep" if false else "receiver", f + Vector3.UP, 0.0); await wait(1.2); Snd.at("corn_2", f, 2.0); var t := 0.0
	while not looking(crowd.people[12].p + Vector3(0, 1.5, 0), 0.86) and t < 12.0: await get_tree().physics_frame; t += 0.0166 if not Game.test else 4.0
	await Snd.say("n302"); await wait(0.6); await Snd.say("n303")
func _loft() -> void:
	crowd.mode = "still"; while P.global_position.y < W.lay.barn.y + 2.4: await get_tree().physics_frame
	rafter.start(); checkpoint(func(): P.light_on = false; P.put(W.barn(Vector3(-6.3, 2.85, -5.8)), W.lay.barn.yaw - 90.0); rafter.start()); W.env.ambient_light_energy *= 1.7; Snd.say("n304"); if P.light_on: Game.toast.emit("Turn the light off.")
	await Game.until("crank"); Game.give("crank"); W.pull(W.things.crank); Snd.at("chain", W.barn(Vector3(11.2, 4.1, 0)), -2.0); await Snd.say("n305"); await wait(0.8); Snd.at("rope", rafter.global_position, 4.0, 30.0, 0.7); await wait(1.0); rafter.visible = false; Snd.at("bone_1", rafter.global_position, 4.0, 30.0, 0.6); await wait(1.2); Snd.at("step_hay_2", W.barn(Vector3(3, 8, 0)), 2.0, 26.0, 0.6); await wait(1.0); rafter.visible = true; rafter.hang(3); goal("The big doors. Lift the bar", "The bar is across the big doors, in the middle of the loft", 40.0)
	_place_back(); await Game.until("bar"); while P.global_position.distance_to(W.barn(Vector3(-0.3, 2.8, -8.6))) > 2.6: await get_tree().physics_frame
	rafter.stop()
func _place_back() -> void:   # in rows, all the way down the hill, as if they were waiting for the doors
	crowd.mode = "off"; crowd.visible = true; for i in 13:
		var row: int = i / 4; var p: Vector3 = W.barn(Vector3(-4.3 + (i % 4) * 2.35 + (1.1 if row % 2 else 0.0) + 0.22 * sin(i * 2.7), 0, -12.3 - row * 2.7 + 0.35 * sin(i * 1.9)))
		var q: Vector3 = W.barn(Vector3(-0.3, 0, -6.4)); crowd.place(i, p.x, p.z, atan2(q.x - p.x, q.z - p.z)); crowd.pose(i, ["stand_b", "stare", "stand"][i % 3])
func _back() -> void:
	checkpoint(func(): P.put(W.barn(Vector3(-0.3, 2.85, -6.2)), W.lay.barn.yaw); _place_back(); _bold()); _bold(); goal("Keep the light on them. Get to the dishes", "The dishes are in front of the house, by the big tree", 60.0); Game.batteries += 1; Game.inv_changed.emit(); await wait(0.8); await Snd.say("n306")
	var d: Vector3 = W.things.dish[0].n.global_position; while P.global_position.distance_to(d) > 9.0: await get_tree().physics_frame
	crowd.min_d = 7.5; crowd.speed = 0.7
func _dishes() -> void:
	checkpoint(func(): P.put(W.on(7.6, 18.9, 0.05), 8.0); hush.start(W.on(-17.5, 13.0), "yard")); goal("Turn both dishes toward the tree. Do it in the gusts", "Stand close to a dish and hold Use until it stops turning. Then do the other one", 45.0); hush.start(W.on(-21.0, 3.5), "yard"); W.homestead.buzz.go("spring"); flock.wander(W.on(1.6, 14.2)); flock.mode = "face"; Snd.wind_max = 1.0; var sq := 0.0; var saidc := false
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
	dread.stop(); hush.stop(); Snd.hush_goal = 0.0; Snd.still = true; Snd.insects = 0.0; goal(""); var hum := [Snd.loop_at("hum_radio", W.things.dish[0].n, 0.0, 14.0), Snd.loop_at("hum_radio", W.things.dish[1].n, -3.0, 14.0)]; await wait(6.5); await Snd.say("n310"); goal("Go to the tree", "The big tree, beside the house", 40.0); var tr: Vector3 = W.things.tree; var th := Node3D.new(); W.add_child(th); th.position = tr + Vector3(0, 0.3, 0); var u := Snd.loop_at("hum_far", th, 6.0, 26.0, "Hush")
	crowd.min_d = 5.0; crowd.mode = "ring"; crowd.speed = 1.4; for i in 13: var a := PI * 1.52 + PI * 1.46 * i / 12.0; crowd.place(i, tr.x + sin(a) * 7.8, tr.z + cos(a) * 7.8, 0.0); crowd.pose(i, "stand")
	checkpoint(func(): P.put(W.on(13.4, 18.4, 0.05), face(Vector3(13.4, 0, 18.4), tr))); while Vector2(P.global_position.x - tr.x, P.global_position.z - tr.z).length() > 4.6: await get_tree().physics_frame
	for h in hum: h.queue_free()
	# she is standing on the far side of the trunk
	ruth = load("res://scripts/crowd.gd").make("ruth"); W.add_child(ruth); var an: AnimationPlayer = ruth.find_children("*", "AnimationPlayer", true, false)[0]; var bk: Vector3 = P.global_position + P.cam.global_basis.z * Vector3(1, 0, 1) * 6.5; ruth.position = W.on(bk.x, bk.z); an.play("stand_b"); u.reparent(ruth, false); await wait(1.6); await Snd.say("n311"); P.freeze = true; Game.cine = true; Game.hud.set_obj("")
	var to: Vector3 = ruth.position + Vector3(0, 1.45, 0) - P.cam.global_position; var y1 := rad_to_deg(atan2(-to.x, -to.z)); var y0: float = P.yaw; var tw := create_tween(); tw.tween_method(func(k): P.yaw = y0 + wrapf(y1 - y0, -180, 180) * k; P.pitch = lerpf(P.pitch, -3.0, k * 0.2); P._aim(), 0.0, 1.0, 0.05 if Game.test else 2.8).set_trans(Tween.TRANS_SINE); P.light_on = true; P.charge = maxf(P.charge, 0.3); await tw.finished
	var dir: Vector3 = P.global_position - ruth.position; dir.y = 0; ruth.rotation.y = atan2(dir.x, dir.z) + PI; await wait(1.8); var r0 := ruth.rotation.y; create_tween().tween_property(ruth, "rotation:y", r0 - PI, 3.2); await wait(3.4); u.stop(); an.play("walk"); an.speed_scale = 0.6; var goalp: Vector3 = P.global_position - dir.normalized() * 0.95; var w2 := create_tween(); w2.tween_property(ruth, "position", Vector3(goalp.x, W.ground(goalp.x, goalp.z), goalp.z), 0.05 if Game.test else 9.0); Snd.fear = 0.9; Snd.hush_goal = 0.42; await wait(4.0); await Snd.say("r1", ruth); while w2.is_valid() and w2.is_running(): await get_tree().process_frame
	an.play("stare", 0.6); await wait(1.6); await Snd.say("r2", ruth); await wait(0.6)
	# the ground opens
	Snd.hush_goal = 0.0; Snd.ui("collapse", 2.0, 1.0, "SFX"); P.shake = 1.0; await wait(1.1); P.shake = 1.0; Snd.ui("boom", 0.0, 0.7, "SFX"); var t2 := create_tween().set_parallel(true); P.cam.top_level = true; var cg: Transform3D = P.cam.global_transform; P.cam.global_transform = cg; t2.tween_property(P.cam, "global_position", cg.origin + Vector3(0, -3.4, 0), 0.8).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD); t2.tween_property(P.cam, "rotation_degrees:x", 62.0, 0.9); await wait(0.6); await Game.hud.fade(1.0, 0.25); await wait(2.6); Snd.ui("thud", 0.0, 0.7, "SFX")
	Snd.wind_max = 0.0; crowd.off(); await wait(2.4); ruth.queue_free(); P.cam.top_level = false; P.cam.transform = Transform3D(); P.put(W.woods.along(62.0, -1.2, 0.05), 0.0)
# ---------------------------------------------------------------- Chapter 4
const LINE_X := 62.0
var retry := false
func chapter4() -> void:
	state(4); W.set_tod("dawn"); W.set_power(true); for k in W.lamps: W.lamps[k].on = k in ["rear", "kitchen"]; W._lamp(k)
	if W.doors.rear.is_open == false: W.doors.rear.toggle(true, true, true)
	W.woods.set_lantern(true); Snd.set_space("woods", true); Snd.wind_max = 0.35; Snd.insects = 0.0; P.light_on = false; P.crouching = false; var wd: Node = W.woods
	# the line: everybody, shoulder to shoulder, looking the same way, and a place for one more
	var me: Vector3 = wd.along(LINE_X, -1.3); var tr: Vector3 = W.things.tree; var yw := atan2(tr.x - me.x, tr.z - me.z); var rt := Vector3(-cos(yw), 0, sin(yw)); crowd.setup(); crowd.visible = true; crowd.mode = "still"
	for i in 12: var k := i - 5 if i >= 6 else i - 6; var q: Vector3 = me + rt * (k * 0.92) + Vector3(0, 0, 0.06 * sin(i * 2.0)); crowd.place(i, q.x, q.z, yw); crowd.pose(i, ["stand", "stand_b", "stand_c"][i % 3])
	crowd.place(12, me.x, me.z, yw, false); Game.hud.black.color.a = 1.0; P.freeze = true; Game.cine = true; P.put(me + Vector3(0, 0.05, 0), face(me, tr), -2.0); Game.hud.show_game(false)
	var wake := func(): P.put(me + Vector3(0, 0.05, 0), face(me, tr), -2.0); P.freeze = false
	checkpoint(wake); await wait(2.4); await Snd.say("n401"); Snd.fear = 0.5; await Game.hud.fade(0.55, 1.6); await Game.hud.fade(1.0, 0.35); await wait(0.5); await Game.hud.fade(0.0, 2.6); await Snd.say("n402")
	var y0: float = P.yaw; crowd.pose(5, "stare"); await _turn(y0 + 74.0, 2.6); await wait(1.5); Snd.at("bone_3", me + rt * 0.9 + Vector3.UP * 1.5, 0.0, 12.0, 0.7)
	var nb: Vector3 = crowd.people[6].p; crowd.place(6, nb.x, nb.z, atan2(me.x - nb.x, me.z - nb.z)); crowd.pose(6, "stare"); await wait(0.5); await _turn(y0 - 76.0, 2.2); Snd.ui("hit_b", -6.0, 0.8, "SFX"); P.shake = 0.3; await wait(1.5); await Snd.say("n403"); await _turn(y0, 1.5); P.freeze = false; Game.cine = false; Game.hud.show_game(true); Game.hud.title("Uprights", "Chapter Four", 2.4); goal("Step out of the line")
	while _off(me) < 2.6: await get_tree().physics_frame
	crowd.mode = "watch"; herd.hunt = true; herd.clear(); var first: Dictionary = herd.add(wd.along(34.5, 0.2)); first.wake = 13.5; first.y = 1.2; while _off(me) < 7.0: await get_tree().physics_frame
	await Snd.say("n404"); goal("Follow the old track home"); crowd.min_d = 9.0; crowd.speed = 0.55; crowd.mode = "near"; await _first(first); dread.start(1.5); await _log(); await _fire(); await _door()
func _off(p: Vector3) -> float: return Vector2(P.global_position.x - p.x, P.global_position.z - p.z).length()
func _turn(y: float, s: float) -> void:
	var a: float = P.yaw; var tw := create_tween(); tw.tween_method(func(k): P.yaw = lerpf(a, y, k); P._aim(), 0.0, 1.0, 0.03 if Game.test else s).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT); await tw.finished
## One deer, grazing on the track, until you are close enough for it to see how you are standing.
func _first(q: Dictionary) -> void:
	var wd: Node = W.woods; var cp := func(): retry = true; P.put(wd.along(50.0, 0.0, 0.05), face(wd.along(50.0), wd.along(40.0))); herd.clear()
	checkpoint(cp)
	while true:
		retry = false; if herd.L.is_empty(): q = herd.add(wd.along(34.5, 0.2)); q.wake = 13.5
		while _off(q.p) > 20.0 and not retry: await get_tree().physics_frame
		if not retry and not Game.flag("said_n405"): W.once("n405")
		while q.st == herd.DEER and not retry: await get_tree().physics_frame
		if retry: continue
		Snd.still = true; await wait(1.4); if not Game.flag("said_n406"): W.once("n406")
		var t := 0.0; while q.st in [herd.RISE, herd.UP] and t < 3.2 and not retry: await get_tree().physics_frame; t += 0.0166 if not Game.test else 1.0
		if retry: Snd.still = false; continue
		if q.st == herd.UP: goal("Get down on the ground"); if not Game.flag("said_n407"): W.once("n407")
		while q.st in [herd.RISE, herd.UP] and not retry: await get_tree().physics_frame
		Snd.still = false; if retry: continue
		await wait(1.9); W.once("n408"); goal("Stay down"); t = 0.0; while t < 4.0 and not retry and q.st != herd.RISE: await get_tree().physics_frame; t += 0.0166 if not Game.test else 1.0
		if retry or q.st == herd.RISE: if not retry: goal("Get down on the ground"); while q.st in [herd.RISE, herd.UP] and not retry: await get_tree().physics_frame
		if retry: continue
		herd.send_off(); await wait(1.2); goal("Follow the old track home"); Game.toast.emit("They do what you do."); return
## Five of them, past the fallen tree. You have to crawl to get under it, so that is how they meet you.
func _log() -> void:
	var wd: Node = W.woods; var lx: float = wd.log_x; var cp := func(): retry = true; P.crouching = true; P.put(wd.along(lx + 4.6, 0.0, 0.05), face(wd.along(lx + 4.6), wd.along(lx - 4.0))); herd.clear()
	while P.global_position.x > lx + 15.0: await get_tree().physics_frame
	crowd.off(); checkpoint(cp); W.once("n136") if not Game.flag("said_n136") else null
	while true:
		retry = false; herd.clear(); for o in [[-5.4, -4.6], [-7.2, 3.4], [-9.6, -1.2], [-8.2, -6.8], [-4.6, 6.6]]: var q: Dictionary = herd.add(wd.along(lx + o[0], o[1])); q.wake = 0.0; q.s = 1.0
		while P.global_position.x > lx - 1.9 and not retry: await get_tree().physics_frame
		if retry: continue
		for q in herd.L: q.wake = 26.0
		goal("Get to the footpath"); var said := false; var gone := false
		while not retry:
			if herd.rising >= 3 and not said: said = true; Snd.ui("swell", -8.0); goal("Get down"); if not Game.flag("said_n409"): W.once("n409")
			if said and herd.rising == 0 and P.crouching: goal("Get to the footpath. Stay down")
			if P.global_position.distance_to(wd.along(-8.4, 0.0)) < 3.4 or wd.W.foot(P.global_position.x, P.global_position.z) < 1.2 and P.global_position.z > -56.5: gone = true; break
			await get_tree().physics_frame
		if retry: continue
		if gone: herd.send_off(); return
## The fire is lit, and there is a man in one of the chairs.
func _fire() -> void:
	var wd: Node = W.woods; var pit: Vector3 = wd.pit; wd.turn_chairs(false); wd.light_fire(0.9, true); var cp := func(): retry = true; P.crouching = false; P.put(W.on(-4.2, -44.0, 0.05), face(Vector3(-4.2, 0, -44.0), pit)); coat.stop()
	checkpoint(cp); goal("Follow the path to the house"); coat.goal = Vector3(2.7, 0.18, -4.8)
	while true:
		retry = false; coat.seat(wd.seat + Vector3(0, 0.02, 0), pit); wd.light_fire(0.9, true); Snd.still = false
		while _off(coat.position) > 15.0 and not retry: await get_tree().physics_frame
		if retry: continue
		herd.clear(); Snd.still = true; if not Game.flag("m1"): Game.flags["m1"] = true; await Snd.say("m401", coat, 4.0); await wait(0.5); await Snd.say("n410"); await wait(0.6)
		goal("Go to him"); while _off(coat.position) > 8.5 and not retry: await get_tree().physics_frame
		if retry: continue
		if not Game.flag("m2"): Game.flags["m2"] = true; await Snd.say("m402", coat, 2.0)
		while _off(coat.position) > 4.6 and not retry: await get_tree().physics_frame
		if retry: continue
		goal(""); if not Game.flag("m3"): Game.flags["m3"] = true; await Snd.say("n411"); await wait(0.5)
		dread.stop(); Snd.hush_goal = 0.45; coat.look(); await coat.turned; Snd.hush_goal = 0.0; Snd.ui("shock", -3.0, 0.9, "SFX"); P.shake = 0.5; Snd.say("m403", coat, 5.0); goal("The back door. Run"); while coat.st != coat.RUN and coat.st != coat.COPY and not retry: await get_tree().physics_frame
		if coat.st == coat.COPY: Snd.say("n412")
		while coat.st == coat.COPY and not retry: await get_tree().physics_frame
		Snd.ui("bellow", -2.0, 1.15, "SFX"); Snd.fear = 1.0
		while not retry and not (W.inside(P.global_position + Vector3(0, 0.6, 0)) and P.global_position.x > 3.7): await get_tree().physics_frame
		if not retry: return
## It can't do doors.
func _door() -> void:
	var d: Door = W.doors.rear; Game.cine = true; P.freeze = true; coat.stop(); herd.clear(); goal(""); if d.is_open: d.slam()
	P.put(Vector3(5.35, 0.2, -4.8), P.yaw, 0.0); P.shake = 0.9; Snd.at("unlock", d.middle(), 2.0); W.rear_mode = "bolt"; Snd.still = true; Snd.fear = 1.0; P.pant = 1.0; W.woods.light_fire(0.0, true); await _turn(P.yaw + wrapf(90.0 - P.yaw, -180.0, 180.0), 0.7); await wait(1.6); await Snd.say("n413"); await wait(1.8); Snd.hush_goal = 0.5
	coat.wait_at(Vector3(2.35, 0.12, -4.8), PI / 2); await wait(1.0); Snd.at("handle", d.middle(), 7.0, 20.0); await wait(2.9); Snd.hush_goal = 0.0; var out := Node3D.new(); W.add_child(out); out.position = d.middle() + Vector3(-0.5, 0.5, 0); await Snd.say("m404", out, 5.0); await wait(1.3)
	for i in 3: Snd.at("knock", d.middle(), 5.0, 24.0, 0.8); await wait(0.62)
	await wait(1.5); create_tween().tween_property(coat, "position:x", 2.93, 1.4); await Snd.say("m405", out, 5.0); await wait(0.9); await Snd.say("n414"); await wait(1.6); Snd.at("creak_big", Vector3(6.9, 0.3, -4.5), 5.0); await wait(1.1); Snd.ui("shock", 0.0, 0.8, "SFX"); P.shake = 1.0; Game.hud.black.color.a = 1.0; coat.stop(); out.queue_free()
	Snd.wind_max = 0.0; Snd.fear = 0.0; await wait(3.0); Snd.still = false; Game.set_flag("end"); Game.cine = false
# ---------------------------------------------------------------- Chapter 5
func chapter5() -> void:
	state(5); Game.hud.black.color = Color(0, 0, 0, 1); var nov: Node3D = load("res://scripts/november.gd").new(); nov.name = "November"; add_child(nov); await nov.run(); nov.queue_free(); Game.set_flag("end5")
func chapter6() -> void:
	state(6); Game.hud.black.color = Color(0, 0, 0, 1); var sk := Sink.new(); sk.name = "Sink"; add_child(sk); await sk.run(); sk.queue_free(); Game.set_flag("end6")
func chapter7() -> void:
	state(7); Game.hud.black.color = Color(0, 0, 0, 1); var a: Node3D = Answer.new(); a.name = "Answer"; add_child(a); await a.run(); a.queue_free(); Game.set_flag("end7"); Game.flags["finished"] = true; get_tree().current_scene.finish()
# ---------------------------------------------------------------- dying
func checkpoint(c: Callable) -> void: check = c; Game.flags["_inv"] = Game.inv.duplicate(); Game.flags["_bat"] = Game.batteries
var falls := 0   # how many times the people in the field have had you
func _bold() -> void:
	if Game.hard: falls = 0
	crowd.min_d = 0.8; crowd.speed = 1.2 - 0.12 * minf(falls, 4); crowd.tokens = 3 if falls < 2 else 2; crowd.mode = "turned"
func die(kind: String) -> void:
	if dying or Game.flag("god"): return
	dying = true; Game.cine = true; P.freeze = true; P.hidden = false; Game.hud.hide_view(false); Snd.shut_up(); Snd.hush = 0.0; var c: Camera3D = P.cam; P.light_on = true; P.lamp.visible = true; P.charge = maxf(P.charge, 0.2)
	if kind == "hush": hush.mercy += 1
	if kind == "crowd": falls += 1   # each time they are a little slower, and after the second only two come at once
	_room_for_it({"hush": hush, "coat": coat}.get(kind)); match kind:
		"hush": Snd.hush = 1.0; await wait(0.55); Snd.hush = 0.0; hush.pounce(c); Snd.ui("kill_hush", 4.0)
		"rafter": Snd.at("bone_2", c.global_position + Vector3.UP * 2, 6.0); await wait(0.25); rafter.drop_on(c); Snd.ui("kill_rafter", 4.0)
		"crowd": crowd.grab(c); Snd.ui("hit_a", 0.0); Snd.bed("murmur", 2.0)
		"upright": herd.grab(c); Snd.ui("kill_upright", 3.0)
		"coat": coat.grab(c); Snd.ui("kill_upright", 3.0, 0.85); Snd.ui("bellow", -6.0)
	P.shake = 1.0; Game.hud.hurt = 1.0; if P.pitch < -12 or P.pitch > 22: P.pitch = 4.0; P._aim()
	await wait(0.95 if kind != "crowd" else 1.7); P.shake = 0.7; await Game.hud.fade(1.0, 0.12); Snd.bed("murmur", -80); await wait(1.0)
	if Game.hushed: hush.tape = {}; await wait(1.2); respawn(); return
	await Game.hud.title({"hush": "Quiet", "rafter": "No lamp", "crowd": "Company", "upright": "On two legs", "coat": "Not him"}[kind], {"hush": "It goes by sound. Stop, hold your breath, and wait for the wind.", "rafter": "Light wakes it. Cross by moonlight.", "crowd": "They only move when you aren't looking. Keep the light on them.", "upright": "They do what you do. Get down on the ground, and they remember what they are.", "coat": "That one has finished learning. Run for the back door, and don't stop."}[kind], 2.4, 64)
	if kind == "hush" and not hush.tape.is_empty() and not Game.test and not Game.hard: await Game.hud.show_tape(hush.tape)
	hush.tape = {}; respawn()
## Whatever has you needs a clear metre and a half in front of your face. If you are up against a wall, you are turned round first.
func _room_for_it(who: Node3D) -> void:
	var c: Vector3 = P.global_position + Vector3(0, 1.2, 0); var sp: PhysicsDirectSpaceState3D = P.get_world_3d().direct_space_state; var y0: float = P.yaw; if who and who.visible and who.position.distance_to(P.global_position) < 4.0: y0 = face(P.global_position, who.position)
	for k in [0, 25, -25, 50, -50, 80, -80, 110, -110, 145, -145, 180]:
		var ok := true; for s in [-16, 0, 16]: var d := Basis(Vector3.UP, deg_to_rad(y0 + k + s)) * Vector3(0, 0, -1.45); var q := PhysicsRayQueryParameters3D.create(c, c + d, 1, [P.get_rid()]); if not sp.intersect_ray(q).is_empty(): ok = false; break
		if ok: P.yaw = y0 + k; P._aim(); return
func respawn() -> void:
	hush.stop(); if rafter.st == "kill": rafter.stop()
	herd.clear(); coat.stop()
	P.light_on = false; P.freeze = false; P.cam.top_level = false; P.cam.transform = Transform3D(); P.velocity = Vector3.ZERO; P.col.disabled = false; P.breath = 1.0; P.pant = 0.0; P.charge = maxf(P.charge, 0.45); Snd.fear = 0.0; Snd.hush = 0.0
	if check.is_valid(): check.call()
	Game.cine = false; dying = false; await Game.hud.fade(0.0, 1.2)
